#!/usr/bin/env python3
"""Deterministic authoring simulation, NOT an authoritative Godot quest runtime.

The real Godot adapter must derive event origin, trusted physics measurements and
world-objective completion from engine state. Passing 'source' here is only a
schema-contract simulation; a caller can fake it.
"""
from __future__ import annotations
import hashlib
import json
import math
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
SAVE_SCHEMA = 'wonderforge.expansion.campaign-preview.v1'
MAX_SEEN_EVENTS = 1024
STAGES = ('observe','predict','test','deploy')
EVENT_TYPES = {'site_examined','hypothesis_saved','trial_recorded',
               'alternate_solution_verified','world_action_verified'}


def load_quests(path: Path | None = None) -> dict:
    actual = path or ROOT / 'data' / 'quests.json'
    data = json.loads(actual.read_text(encoding='utf-8'))
    if data.get('schema') != 'wonderforge.expansion.quests.v1':
        raise ValueError('Invalid quest schema')
    return {q['id']: q for q in data['quests']}


def eligible_event(stage: dict, event: dict) -> bool:
    """Return whether an already-authorized event matches the content contract."""
    if not isinstance(event,dict): return False
    contracts = [stage['event']]
    if stage['stage_id'] == 'test' and 'alternative_event' in stage:
        contracts.append(stage['alternative_event'])
    for contract in contracts:
        if any(event.get(key) != contract.get(key) for key in ('type','source','tag')):
            continue
        if contract['type'] == 'hypothesis_saved':
            payload = event.get('payload')
            if not isinstance(payload,dict): return False
            text = payload.get('text')
            return isinstance(text,str) and contract['min_chars'] <= len(text.strip()) <= 320
        if contract['type'] == 'trial_recorded':
            payload = event.get('payload', {})
            if not isinstance(payload,dict): return False
            if payload.get('metric') != contract['metric'] or payload.get('unit') != contract['unit']:
                return False
            value = payload.get('value')
            if isinstance(value,bool) or not isinstance(value,(int,float)) or not math.isfinite(value) or value < 0:
                return False
            target = contract['target']
            return value >= target if contract['comparison']=='gte' else value <= target
        return True
    return False


class Campaign:
    def __init__(self, quests: dict | None = None) -> None:
        self.quests = quests if quests is not None else load_quests()
        self.current: dict[str,int] = {}
        self.completed: set[str] = set()
        self.seen: set[str] = set()
        self.reputation = 0
        self.world_flags: set[str] = set()
        self.evidence: dict[str,list] = {}
        self.last_result: dict = {'status':'idle'}

    def available(self, quest_id: str) -> bool:
        q = self.quests.get(quest_id)
        return q is not None and quest_id not in self.completed and all(
            prereq in self.completed for prereq in q['prerequisites'])

    def submit(self, event: dict) -> dict:
        # Duplicate and wrong-stage inputs never pay rewards.
        if not isinstance(event,dict): return {'status':'rejected','reason':'event_type'}
        id_ = event.get('event_id')
        quest_id = event.get('quest_id')
        if not isinstance(id_,str) or not (1 <= len(id_) <= 100):
            return {'status':'rejected','reason':'event_id'}
        if id_ in self.seen: return {'status':'duplicate'}
        if not isinstance(quest_id,str) or not self.available(quest_id):
            return {'status':'rejected','reason':'unavailable'}
        if event.get('type') not in EVENT_TYPES:
            return {'status':'rejected','reason':'unknown_event'}
        if len(self.seen) >= MAX_SEEN_EVENTS:
            return {'status':'rejected','reason':'event_limit'}
        q = self.quests[quest_id]
        stage_index = self.current.get(quest_id,0)
        stage = q['stages'][stage_index]
        if not eligible_event(stage,event):
            return {'status':'rejected','reason':'stage_mismatch_or_failed_measurement',
                    'expected_stage':stage['stage_id']}
        self.seen.add(id_)
        self.evidence.setdefault(quest_id,[]).append({
            'stage_id':stage['stage_id'],
            'type':event['type'],
            'tag':event['tag'],
            'event_id':id_,
            # Deliberately store minimal evidence; raw journal text stays with the journal.
        })
        stage_index += 1
        if stage_index < len(q['stages']):
            self.current[quest_id] = stage_index
            return {'status':'advanced','quest_id':quest_id,
                    'next_stage':q['stages'][stage_index]['stage_id']}
        self.current.pop(quest_id,None)
        self.completed.add(quest_id)
        self.reputation += q['rewards']['guild_reputation']
        self.world_flags.add('almanac.world.'+quest_id.rsplit('.',1)[-1])
        return {'status':'completed','quest_id':quest_id,
                'reputation_awarded':q['rewards']['guild_reputation'],
                'world_change':q['persistent_world_change']}

    def snapshot(self) -> dict:
        return {'schema':SAVE_SCHEMA,'current':dict(self.current),
                'completed':sorted(self.completed),'seen':sorted(self.seen),
                'evidence':self.evidence,'reputation':self.reputation,
                'world_flags':sorted(self.world_flags)}

    @classmethod
    def restore(cls, data: dict, quests: dict | None = None) -> 'Campaign':
        if not isinstance(data,dict) or data.get('schema') != SAVE_SCHEMA:
            raise ValueError('invalid campaign snapshot schema')
        inst=cls(quests)
        completed=data.get('completed',[])
        current=data.get('current',{})
        seen=data.get('seen',[])
        evidence=data.get('evidence',{})
        if not isinstance(completed,list) or not isinstance(current,dict) or not isinstance(seen,list) or not isinstance(evidence,dict):
            raise ValueError('invalid campaign snapshot types')
        if len(seen)>MAX_SEEN_EVENTS or len(completed)>len(inst.quests) or len(current)>len(inst.quests):
            raise ValueError('oversized campaign snapshot')
        if not all(isinstance(x,str) and x in inst.quests for x in completed):
            raise ValueError('unknown completed quests')
        if len(set(completed))!=len(completed) or len(set(seen))!=len(seen):
            raise ValueError('duplicate entries in campaign snapshot')
        if not all(isinstance(k,str) and k in inst.quests and k not in completed and
                   type(v) is int and 0 < v < len(inst.quests[k]['stages']) for k,v in current.items()):
            raise ValueError('invalid current stage')
        if not all(isinstance(s,str) and 1<=len(s)<=100 for s in seen):
            raise ValueError('invalid event IDs')
        if not all(isinstance(k,str) and k in inst.quests and isinstance(v,list) and len(v)<=4
                   for k,v in evidence.items()):
            raise ValueError('invalid evidence rows')
        if not all(isinstance(item,dict) and item.get('stage_id') in STAGES and
                   isinstance(item.get('event_id'),str) and item['event_id'] in seen
                   for rows in evidence.values() for item in rows):
            raise ValueError('invalid evidence entries')
        # Do not accept a claimed completed quest without its full staged receipts.
        # Receipts still require a trusted in-engine adapter; this is tamper detection,
        # not cryptographic authentication against an attacker editing local files.
        used_ids=[]
        for qid,rows in evidence.items():
            expected_count=4 if qid in completed else current.get(qid,0)
            if len(rows)!=expected_count or [x['stage_id'] for x in rows]!=list(STAGES[:expected_count]):
                raise ValueError('evidence does not match progress')
            used_ids.extend(item['event_id'] for item in rows)
        if set(evidence)!=set(completed)|set(current) or set(used_ids)!=set(seen) or len(used_ids)!=len(seen):
            raise ValueError('event history inconsistent with progress')
        # Recompute rewards and persistent world flags; never trust stored amounts.
        inst.completed=set(completed)
        inst.current=dict(current)
        inst.seen=set(seen)
        inst.evidence={k:list(v) for k,v in evidence.items()}
        inst.reputation=sum(inst.quests[q]['rewards']['guild_reputation'] for q in inst.completed)
        inst.world_flags={'almanac.world.'+q.rsplit('.',1)[-1] for q in inst.completed}
        return inst


def choose_ambient(seed: int, region: str, game_day: int, encounters: list) -> dict | None:
    """Deterministic authored ambient pick; call once per region/day, not every frame."""
    options=sorted((e for e in encounters if e['region']==region),key=lambda e:e['id'])
    if not options:return None
    digest=hashlib.sha256(f'{seed}:{region}:{game_day}'.encode('utf-8')).digest()
    return options[int.from_bytes(digest[:8],'little')%len(options)]
