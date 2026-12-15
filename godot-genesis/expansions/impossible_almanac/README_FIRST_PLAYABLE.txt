THE IMPOSSIBLE ALMANAC · GODOT PLAYABLE SOURCE · v0.5 candidate
===========================================================
The previous pack was mostly authoring data. This update includes a launchable
Godot scene, a 3D world/field-book implementation and a deterministic playable
mission loop for all 36 quests, all original content, and engine test source.

Quick way to try independently of Hydrogen:
  python3 tools/create_standalone_demo.py --output ../AlmanacStandalone
  Open AlmanacStandalone/project.godot with Godot 4.7.2.

Integration with local WonderForge after Hydrogen finishes:
  python3 tools/install_candidate.py --repo /path/to/WonderForge
  python3 tools/install_candidate.py --repo /path/to/WonderForge --apply

IMPORTANT: The authoring environment had NO Godot binary. Python tests passed,
but there is no certified Godot run, native GUI playtest, physical Pi benchmark,
or real joint-physics implementation yet. Do not market this as production complete.
Run tools/verify_in_godot.py with installed Godot 4.7.2 and fix any errors.

READ FIRST: docs/PLAYABLE-GODOT-IMPLEMENTATION.md
LEAVE Hydrogen's active clone and its Genesis scripts unchanged.
