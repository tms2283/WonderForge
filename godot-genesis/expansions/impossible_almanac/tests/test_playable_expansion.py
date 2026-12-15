"""Regression checks for the entire *playable learning-model*, not Godot FPS."""
from pathlib import Path
import json, math, sys, unittest
ROOT=Path(__file__).resolve().parents[1]
sys.path.insert(0,str(ROOT/'tools'))
from playable_model import profiles, evaluate, metrics_of_all_solutions
from campaign_runtime import Campaign, eligible_event, load_quests

class PlayableExpansionTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.profiles=profiles()
        cls.quests=load_quests()
        cls.parts={p['id'] for p in json.loads((ROOT/'data'/'parts.json').read_text())['parts']}

    def test_all_thirty_six_quests_have_two_win_paths(self):
        self.assertEqual(len(self.profiles),36)
        self.assertEqual(set(self.profiles),set(self.quests))
        for id_,p in self.profiles.items():
            with self.subTest(id=id_):
                self.assertGreater(p['target'],0)
                self.assertEqual(p['metric'],self.quests[id_]['stages'][2]['event']['metric'])
                self.assertEqual(p['unit'],self.quests[id_]['stages'][2]['event']['unit'])
                self.assertEqual(p['comparison'],self.quests[id_]['stages'][2]['event']['comparison'])
                self.assertEqual(p['target'],self.quests[id_]['stages'][2]['event']['target'])
                for path in ('primary_kit','alternative_kit'):
                    self.assertEqual(len(set(p[path])),2)
                    self.assertTrue(set(p[path]) <= self.parts)
                    self.assertTrue(evaluate(p,*p[path],p['optimal_setting'])['passed'])
                self.assertNotEqual(set(p['primary_kit']),set(p['alternative_kit']))

    def test_incompatible_equipment_fails_all_missions(self):
        for id_,p in self.profiles.items():
            with self.subTest(id=id_):
                invalid=[part for part in sorted(self.parts) if part not in (p['primary_kit']+p['alternative_kit'])]
                self.assertFalse(evaluate(p,*invalid[:2],p['optimal_setting'])['passed'])

    def test_wrong_setting_fails_even_for_correct_parts(self):
        for id_,p in self.profiles.items():
            off=0 if p['optimal_setting']>=50 else 100
            self.assertFalse(evaluate(p,*p['primary_kit'],off)['passed'],id_)

    def test_inputs_reject_nan_infinity_duplicate_parts(self):
        p=next(iter(self.profiles.values()))
        for n in (float('nan'), float('inf'), -1,101):
            self.assertFalse(evaluate(p,*p['primary_kit'],n)['valid'])
        self.assertFalse(evaluate(p,p['primary_kit'][0],p['primary_kit'][0],50)['valid'])

    def test_full_campaign_with_actual_game_model_measurements(self):
        campaign=Campaign(self.quests)
        for i,(qid,q) in enumerate(self.quests.items()):
            p=self.profiles[qid]
            for stage in q['stages']:
                contract=stage['event']
                payload={}
                if stage['stage_id']=='predict':payload={'text':'I predict that the alternate test will meet the calibrated model threshold.'}
                if stage['stage_id']=='test':
                    result=evaluate(p,*p['primary_kit'],p['optimal_setting'])
                    payload={'metric':p['metric'],'unit':p['unit'],'value':result['value']}
                e={'event_id':qid+':'+stage['stage_id'],'quest_id':qid,'type':contract['type'],'source':contract['source'],'tag':contract['tag'],'payload':payload}
                ok=campaign.submit(e)
                self.assertIn(ok['status'],('advanced','completed'))
        self.assertEqual(len(campaign.completed),36)
        self.assertEqual(len(campaign.seen),144)
        self.assertEqual(len(Campaign.restore(campaign.snapshot(),self.quests).completed),36)
        self.assertEqual(campaign.reputation,sum(q['rewards']['guild_reputation'] for q in self.quests.values()))

    def test_original_wav_sound_is_safe_pcm_mono(self):
        import wave
        for sound in ('click','success','failure','secret'):
            with wave.open(str(ROOT/'audio'/(sound+'.wav')),'rb') as f:
                self.assertEqual(f.getnchannels(),1)
                self.assertEqual(f.getsampwidth(),2)
                self.assertEqual(f.getframerate(),22050)
                self.assertLess(f.getnframes(),8000)

    def test_godot_scene_is_isolated_from_genesis_saves(self):
        gd=(ROOT/'godot'/'almanac_main.gd').read_text()
        self.assertIn('res://scenes/Main.tscn',gd)
        self.assertIn('almanac_quest_service',gd)
        self.assertIn('almanac_world.gd',gd)
        self.assertIn('almanac_ui.gd',gd)
        self.assertNotIn('genesis_save_v1.json',gd)
        self.assertTrue((ROOT/'scenes'/'AlmanacMain.tscn').is_file())
        self.assertIn('impossible_almanac_progress_v2.json',(ROOT/'godot'/'almanac_save.gd').read_text())

if __name__=='__main__':unittest.main()
