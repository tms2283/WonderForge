"""Structural/data and deterministic quest-preview tests. No Godot claims."""
import copy
import json
from pathlib import Path
import sys
import unittest

ROOT=Path(__file__).resolve().parents[1]
sys.path.insert(0,str(ROOT/'tools'))
from campaign_runtime import Campaign, eligible_event, choose_ambient, load_quests
from validate_content import valid_report
from preview_campaign import example_event


class TestAlmanacContent(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.quests=load_quests()

    def test_valid_catalog_and_counts(self):
        report=valid_report()
        self.assertTrue(report['passed'],report['errors'])
        self.assertEqual(report['counts']['quests'],36)
        self.assertEqual(report['counts']['parts'],24)

    def test_npc_ids_and_prerequisite_graph(self):
        self.assertEqual(self.quests['almanac.quest.007']['prerequisites'],['almanac.quest.004'])
        self.assertEqual(self.quests['almanac.quest.034']['prerequisites'],['almanac.quest.033'])
        self.assertEqual(self.quests['almanac.quest.036']['kind'],'side')

    def test_must_observe_before_test(self):
        c=Campaign(self.quests)
        quest=self.quests['almanac.quest.001']
        e=example_event(quest,quest['stages'][2],2)
        self.assertEqual(c.submit(e)['status'],'rejected')
        self.assertEqual(c.reputation,0)

    def test_quest_completed_once_and_reward_idempotent(self):
        c=Campaign(self.quests)
        quest=self.quests['almanac.quest.001']
        events=[example_event(quest,stage,i) for i,stage in enumerate(quest['stages'])]
        for event in events[:-1]:
            self.assertEqual(c.submit(event)['status'],'advanced')
        self.assertEqual(c.submit(events[-1])['status'],'completed')
        self.assertEqual(c.reputation,12)
        self.assertEqual(c.submit(events[-1])['status'],'duplicate')
        self.assertEqual(c.reputation,12)
        self.assertIn('almanac.world.001',c.world_flags)

    def test_bad_units_fail_to_pass(self):
        q=self.quests['almanac.quest.001']
        stage=q['stages'][2]
        good=example_event(q,stage,2)
        bad=copy.deepcopy(good)
        bad['payload']['unit']='N'
        self.assertFalse(eligible_event(stage,bad))
        bad=copy.deepcopy(good)
        bad['payload']['value']=float('nan')
        self.assertFalse(eligible_event(stage,bad))
        bad=copy.deepcopy(good)
        bad['payload']['value']=True
        self.assertFalse(eligible_event(stage,bad))
        bad=copy.deepcopy(good)
        bad['payload']['value']=stage['event']['target']+1
        self.assertFalse(eligible_event(stage,bad))

    def test_minimum_hypothesis_length(self):
        q=self.quests['almanac.quest.001']
        stage=q['stages'][1]
        e=example_event(q,stage,1)
        e['payload']['text']='ok'
        self.assertFalse(eligible_event(stage,e))

    def test_alternative_path_allows_failure_forward(self):
        c=Campaign(self.quests)
        q=self.quests['almanac.quest.001']
        for idx in (0,1):c.submit(example_event(q,q['stages'][idx],idx))
        measured=example_event(q,q['stages'][2],2)
        measured['payload']['value']=999
        self.assertEqual(c.submit(measured)['status'],'rejected')
        alternate=example_event(q,q['stages'][2],2,alternative=True)
        self.assertEqual(c.submit(alternate)['status'],'advanced')
        self.assertEqual(c.submit(example_event(q,q['stages'][3],3))['status'],'completed')

    def test_stages_saved_restored_without_duplicate_reputation(self):
        c=Campaign(self.quests)
        q=self.quests['almanac.quest.001']
        for i,stage in enumerate(q['stages']):c.submit(example_event(q,stage,i))
        restored=Campaign.restore(json.loads(json.dumps(c.snapshot())),self.quests)
        self.assertEqual(restored.reputation,12)
        self.assertEqual(restored.submit(example_event(q,q['stages'][3],3))['status'],'duplicate')

    def test_untrusted_reward_in_snapshot_is_recomputed(self):
        c=Campaign(self.quests)
        state=c.snapshot()
        state['reputation']=99999999
        state['world_flags']=['almanac.world.all']
        restored=Campaign.restore(state,self.quests)
        self.assertEqual(restored.reputation,0)
        self.assertFalse(restored.world_flags)

    def test_invalid_save_schema_and_forged_quest_fail(self):
        c=Campaign(self.quests)
        state=c.snapshot()
        state['schema']='evil'
        with self.assertRaises(ValueError): Campaign.restore(state,self.quests)
        state=c.snapshot()
        state['completed']=['unknown.quest']
        with self.assertRaises(ValueError): Campaign.restore(state,self.quests)

    def test_tampered_completion_without_receipts_rejected(self):
        snapshot=Campaign(self.quests).snapshot()
        snapshot['completed']=['almanac.quest.001']
        with self.assertRaises(ValueError): Campaign.restore(snapshot,self.quests)

    def test_malformed_event_payload_is_rejected_not_crash(self):
        q=self.quests['almanac.quest.001']
        for idx in (1,2):
            event=example_event(q,q['stages'][idx],idx)
            event['payload']='malformed'
            self.assertFalse(eligible_event(q['stages'][idx],event))

    def test_full_campaign_all_thirty_six_contracts(self):
        c=Campaign(self.quests)
        for q in self.quests.values():
            self.assertTrue(c.available(q['id']),f"Quest impossible to unlock: {q['id']}")
            for idx,stage in enumerate(q['stages']):
                result=c.submit(example_event(q,stage,idx))
                self.assertEqual(result['status'],'completed' if idx==3 else 'advanced',
                                 (q['id'],stage['stage_id'],result))
        self.assertEqual(len(c.completed),36)
        self.assertEqual(len(c.world_flags),36)
        self.assertEqual(c.reputation,336)
        self.assertEqual(len(c.seen),144)
        recovered=Campaign.restore(json.loads(json.dumps(c.snapshot())),self.quests)
        self.assertEqual(recovered.completed,c.completed)
        self.assertEqual(recovered.reputation,336)

    def test_optional_honors_and_maker_games_are_not_competition_required(self):
        games=json.loads((ROOT/'data'/'replay_challenges.json').read_text())['challenges']
        honors=json.loads((ROOT/'data'/'honors.json').read_text())['honors']
        self.assertEqual(len(games),12)
        self.assertEqual(len(honors),18)
        self.assertTrue(all(not h['competitive_leaderboard_required'] for h in honors))
        self.assertTrue(all(not h['repeat_grants_allowed'] for h in honors))

    def test_no_cross_region_skip(self):
        c=Campaign(self.quests)
        q=self.quests['almanac.quest.007']
        self.assertFalse(c.available(q['id']))
        self.assertEqual(c.submit(example_event(q,q['stages'][0],0))['status'],'rejected')

    def test_all_secrets_are_optional(self):
        entries=json.loads((ROOT/'data'/'secrets.json').read_text())['secrets']
        self.assertEqual(len(entries),36)
        self.assertTrue(all(e['progression_required'] is False for e in entries))

    def test_ambient_seed_is_repeatable(self):
        entries=json.loads((ROOT/'data'/'ambient_encounters.json').read_text())['encounters']
        self.assertEqual(choose_ambient(2027,'Crystal Deep',11,entries),choose_ambient(2027,'Crystal Deep',11,entries))
        self.assertIsNone(choose_ambient(0,'imaginary region',1,entries))


if __name__=='__main__':unittest.main()
