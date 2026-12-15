#!/usr/bin/env python3
"""Create a complete independent Godot demo project from this expansion.

No base repo, network, privileged operations, or placeholder dependency needed.
Collision-safe: refuses existing destination. It does NOT run Godot by itself.
"""
from __future__ import annotations
from pathlib import Path
import argparse,shutil,sys
ROOT=Path(__file__).resolve().parents[1]
PROJECT='''; WonderForge: The Impossible Almanac — optional standalone playable Godot mode.
; Godot 4.7.2; original procedural blockout art; GL Compatibility rendering.
config_version=5

[application]
config/name="The Impossible Almanac · WonderForge Genesis Expansion"
run/main_scene="res://expansions/impossible_almanac/scenes/AlmanacMain.tscn"
config/features=PackedStringArray("4.7", "GL Compatibility")

[display]
window/size/viewport_width=1440
window/size/viewport_height=900
window/stretch/mode="canvas_items"

[rendering]
renderer/rendering_method="gl_compatibility"
renderer/rendering_method.mobile="gl_compatibility"
textures/default_filters/use_nearest_mipmap_filter=false
anti_aliasing/quality/msaa_3d=2
'''

def create(target:Path) -> Path:
    target=target.expanduser().resolve()
    if target.exists() or target.is_symlink():raise FileExistsError('Will not overwrite '+str(target))
    if target==ROOT or target in ROOT.parents or ROOT in target.parents:
        raise ValueError('Standalone project must not overlap the source expansion')
    source=target/'expansions'/'impossible_almanac'
    source.parent.mkdir(parents=True)
    shutil.copytree(ROOT,source,ignore=shutil.ignore_patterns('__pycache__','*.pyc','.pytest_cache','SHA256SUMS.txt'))
    (target/'project.godot').write_text(PROJECT,encoding='utf8')
    return target

def main():
    cli=argparse.ArgumentParser(description=__doc__)
    cli.add_argument('--output',type=Path,required=True,help='New empty destination folder')
    opts=cli.parse_args()
    try:
        output=create(opts.output)
        print('CREATED GODOT DEMO:',output)
        print('Launch: godot --path',output)
    except (OSError,ValueError,FileExistsError) as e:
        print('REFUSED:',e,file=sys.stderr);return 2
    return 0
if __name__=='__main__':raise SystemExit(main())
