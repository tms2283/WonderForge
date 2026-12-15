from pathlib import Path
import tempfile
import sys
import subprocess
import unittest
ROOT=Path(__file__).resolve().parents[1]
sys.path.insert(0,str(ROOT/'tools'))
from install_candidate import plan

class InstallTests(unittest.TestCase):
    def test_wrong_repo_is_rejected(self):
        with tempfile.TemporaryDirectory() as d:
            with self.assertRaises(ValueError):plan(Path(d))
    def test_valid_repo_dry_plan_no_write(self):
        with tempfile.TemporaryDirectory() as d:
            repo=Path(d)
            game=repo/'godot-genesis'
            (game/'scripts').mkdir(parents=True)
            (game/'project.godot').write_text('[application]')
            (game/'scripts'/'game.gd').write_text('extends Node3D')
            p=plan(repo)
            self.assertFalse(p['target'].exists())
            self.assertEqual(p['target'],game/'expansions'/'impossible_almanac')
    def test_apply_writes_only_new_expansion_and_blocks_second_install(self):
        with tempfile.TemporaryDirectory() as d:
            game=Path(d)/'godot-genesis'
            (game/'scripts').mkdir(parents=True)
            (game/'project.godot').write_text('[application]')
            original='extends Node3D\n# do not overwrite\n'
            (game/'scripts'/'game.gd').write_text(original)
            cmd=[sys.executable,str(ROOT/'tools'/'install_candidate.py'),'--repo',d]
            dry=subprocess.run(cmd,capture_output=True,text=True)
            self.assertEqual(dry.returncode,0,dry.stderr)
            self.assertFalse((game/'expansions').exists())
            real=subprocess.run(cmd+['--apply'],capture_output=True,text=True)
            self.assertEqual(real.returncode,0,real.stderr)
            self.assertTrue((game/'expansions'/'impossible_almanac'/'data'/'quests.json').exists())
            self.assertEqual((game/'scripts'/'game.gd').read_text(),original)
            second=subprocess.run(cmd+['--apply'],capture_output=True,text=True)
            self.assertEqual(second.returncode,2)

    def test_refuses_overwrite(self):
        with tempfile.TemporaryDirectory() as d:
            game=Path(d)/'godot-genesis'
            (game/'scripts').mkdir(parents=True)
            (game/'project.godot').write_text('[application]')
            (game/'scripts'/'game.gd').write_text('extends Node3D')
            (game/'expansions'/'impossible_almanac').mkdir(parents=True)
            with self.assertRaises(FileExistsError):plan(Path(d))

if __name__=='__main__':unittest.main()
