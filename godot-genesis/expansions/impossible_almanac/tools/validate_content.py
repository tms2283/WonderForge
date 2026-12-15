#!/usr/bin/env python3
"""Structural/reference checker for standalone Almanac expansion content."""
from __future__ import annotations
import hashlib
import json
import math
from pathlib import Path
import sys

ROOT=Path(__file__).resolve().parents[1]
DATA=ROOT/'data'
EXPECTED={'quests':36,'npcs':17,'parts':24,'secrets':36,'ambient_encounters':30,'regions':6,'system_features':12,'replay_challenges':12,'honors':18,'experiment_profiles':36}
REGIONS={'Founders Valley','Sky Citadels','Copperwild','Crystal Deep','Verdant Circuit','Ember Frontier'}
FIELDS={'quests':'quests','npcs':'npcs','parts':'parts','secrets':'secrets',
        'ambient_encounters':'encounters','regions':'regions','system_features':'features', 'replay_challenges':'challenges','honors':'honors','experiment_profiles':'profiles'}


def valid_report() -> dict:
    errors=[]
    docs={}
    for stem,n in EXPECTED.items():
        try:
            obj=json.loads((DATA/(stem+'.json')).read_text(encoding='utf8'))
            rows=obj[FIELDS[stem]]
            if len(rows)!=n: errors.append(f'{stem}: expected {n}, got {len(rows)}')
            if not obj['schema'].startswith('wonderforge.expansion.'): errors.append(f'{stem}: schema')
            ids=[item.get('id',item.get('quest_id',item.get('name'))) for item in rows]
            if len(set(ids))!=len(ids): errors.append(f'{stem}: duplicate IDs/names')
            docs[stem]=rows
        except (ValueError,OSError,KeyError,TypeError) as e:
            errors.append(f'{stem}: {type(e).__name__}')
    if len(docs)!=len(EXPECTED):return {'passed':False,'errors':errors}
    id_quests={q['id'] for q in docs['quests']}
    id_npcs={n['id'] for n in docs['npcs']}
    seen_tags=set()
    for q in docs['quests']:
        qid=q['id']
        if q['region'] not in REGIONS: errors.append(qid+': invalid region')
        if q['npc_id'] not in id_npcs: errors.append(qid+': invalid NPC')
        if not all(p in id_quests and p!=qid for p in q['prerequisites']): errors.append(qid+': invalid prerequisite')
        if [s['stage_id'] for s in q['stages']]!=['observe','predict','test','deploy']:
            errors.append(qid+': stage order')
        if len(q['valid_solution_families'])<2:errors.append(qid+': lacks alternatives')
        if not q['failure_forward']: errors.append(qid+': lacks recovery')
        for s in q['stages']:
            event=s['event']
            tag=event['tag']
            if tag in seen_tags: errors.append(qid+': reused tag '+tag)
            seen_tags.add(tag)
            if s['stage_id']=='test':
                if event['comparison'] not in ('lte','gte'):errors.append(qid+': comparator')
                if not isinstance(event['target'],(int,float)) or not math.isfinite(event['target']):errors.append(qid+': nonfinite target')
                if not event.get('unit'):errors.append(qid+': missing unit')
                alternate=s.get('alternative_event',{})
                if alternate.get('source')!='world_objective' or alternate.get('type')!='alternate_solution_verified':
                    errors.append(qid+': missing trusted alternative')
        if q['implementation_status']!='CONTENT_SPEC_NOT_RUNTIME_CONNECTED': errors.append(qid+': invalid implementation claim')
    # The playable deterministic laboratory must have a distinct calibrated
    # engineering solution for every quest; original quest IDs cannot change.
    profiles={p['quest_id']:p for p in docs['experiment_profiles']}
    ids_parts={p['id'] for p in docs['parts']}
    if set(profiles)!=id_quests:errors.append('experiment profiles differ from authored quest IDs')
    for q in docs['quests']:
        p=profiles.get(q['id'])
        if p is None:continue
        trial=q['stages'][2]['event']
        for key in ('metric','unit','comparison','target'):
            if p.get(key)!=trial.get(key):errors.append(q['id']+': mismatched profile '+key)
        if not (0 <= p.get('optimal_setting',-1) <= 100):errors.append(q['id']+': invalid calibrator')
        if not (1 <= p.get('acceptable_deviation',0) <= 40):errors.append(q['id']+': invalid tolerance')
        for kit in ('primary_kit','alternative_kit'):
            items=p.get(kit,[])
            if len(items)!=2 or len(set(items))!=2 or not set(items).issubset(ids_parts):
                errors.append(q['id']+': broken equipment kit '+kit)
        if set(p.get('primary_kit',[]))==set(p.get('alternative_kit',[])):
            errors.append(q['id']+': not two alternate design paths')
    # Detect cycles and unreachable dependencies.
    def visit(k: str,stack: set,done: set):
        if k in stack: errors.append('dependency cycle at '+k);return
        if k in done:return
        stack.add(k)
        q=next(v for v in docs['quests'] if v['id']==k)
        for parent in q['prerequisites']:visit(parent,stack,done)
        stack.remove(k);done.add(k)
    done=set()
    for q in docs['quests']:visit(q['id'],set(),done)
    for p in docs['parts']:
        if not 0 < p['mass_kg'] < 1000: errors.append('invalid mass '+p['id'])
        if len(p['dimensions_m'])!=3 or not all(0<d<100 for d in p['dimensions_m']):errors.append('invalid dimensions '+p['id'])
        for socket in p['sockets']:
            if len(socket['direction'])!=3 or len(socket['position_m'])!=3:errors.append('invalid socket '+p['id'])
        if p['implementation_status']!='CONTENT_SPEC_NOT_RUNTIME_CONNECTED':errors.append('invalid part status '+p['id'])
    for s in docs['secrets']:
        if s['progression_required']:errors.append('secret blocks progress '+s['id'])
        if s['region'] not in REGIONS:errors.append('secret bad region '+s['id'])
    for event in docs['ambient_encounters']:
        if event['region'] not in REGIONS:errors.append('encounter bad region '+event['id'])
        if event['repeat_cooldown_game_days']<1:errors.append('encounter farming risk '+event['id'])
    for c in docs['replay_challenges']:
        if c['region'] not in REGIONS: errors.append('challenge unknown region '+c['id'])
        if c['score_goal'] not in ('lower_is_better','higher_is_better'): errors.append('challenge score sign '+c['id'])
    for h in docs['honors']:
        if h['repeat_grants_allowed'] or h['competitive_leaderboard_required']:errors.append('honor grind/leaderboard risk '+h['id'])
    for r in docs['regions']:
        if set(r['quest_ids']) != {q['id'] for q in docs['quests'] if q['region']==r['name']}:
            errors.append('region mission index mismatch '+r['name'])
    try:
        manifest=json.loads((DATA/'manifest.json').read_text(encoding='utf8'))
        for row in manifest['generated_files']:
            f=ROOT/row['file']
            if hashlib.sha256(f.read_bytes()).hexdigest()!=row['sha256']:
                errors.append('manifest mismatch '+row['file'])
        if len(manifest['generated_files'])!=len(EXPECTED): errors.append('manifest count')
    except (OSError,KeyError,ValueError) as e:
        errors.append('manifest invalid '+type(e).__name__)
    return {'passed':not errors,'errors':errors,'counts':{k:len(v) for k,v in docs.items()}}


def main():
    result=valid_report()
    print(json.dumps(result,indent=2))
    return 0 if result['passed'] else 1


if __name__=='__main__':sys.exit(main())
