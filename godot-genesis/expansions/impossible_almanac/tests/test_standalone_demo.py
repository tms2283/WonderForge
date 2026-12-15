from pathlib import Path
import sys,tempfile,unittest
ROOT=Path(__file__).resolve().parents[1]
sys.path.insert(0,str(ROOT/'tools'))
from create_standalone_demo import create
from verify_in_godot import verify

class DemoTests(unittest.TestCase):
    def test_creates_complete_godot_project(self):
        with tempfile.TemporaryDirectory() as t:
            target=create(Path(t)/'Demo')
            self.assertIn('AlmanacMain.tscn',(target/'project.godot').read_text())
            self.assertTrue((target/'expansions/impossible_almanac/godot/almanac_main.gd').is_file())
            self.assertTrue((target/'expansions/impossible_almanac/data/experiment_profiles.json').is_file())
            self.assertTrue((target/'expansions/impossible_almanac/audio/success.wav').is_file())
            self.assertTrue((target/'expansions/impossible_almanac/godot/almanac_godot_smoke.gd').is_file())
            with self.assertRaises(FileExistsError):create(target)
    def test_no_engine_must_never_claim_pass(self):
        with tempfile.TemporaryDirectory() as t:
            target=create(Path(t)/'Demo')
            checked=verify(target,'/nonexistent/godot-4.7.2')
            self.assertEqual(checked['status'],'NOT_RUN')
            self.assertIn('not installed',checked['reason'])

if __name__=='__main__':unittest.main()
