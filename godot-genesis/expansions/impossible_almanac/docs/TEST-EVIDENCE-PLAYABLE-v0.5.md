# Impossible Almanac v0.5 — verification evidence

**Date:** November 24, 2026. These checks were executed against the actual source pack in this artifact-building environment.

| Check | Result | Supporting file |
|---|---|---|
| Machine-readable content validation for all 10 catalogs | **PASS** | `examples/validation-report.json` |
| Deterministic mathematical puzzle model; primary and alternate kits for all 36 missions | **PASS** | `examples/playable-model-36-quests-report.json` |
| Python test suite (original + new) | **30/30 PASS** | `examples/python-test-output-v0.5.txt` |
| GDScript text/source path hygiene | **PASS** | `examples/gd-source-hygiene-report.txt` |
| Standalone project generation and duplicate-location protection | **PASS** | Python `test_standalone_demo.py` |
| Actual native Godot 4.7.2 parser, scene imports, real 3D GUI | **NOT RUN** | `examples/godot-native-acceptance-status.json` |
| Actual Godot all-36-quest scene smoke, secret discovery, saving | **NOT RUN** | `godot/almanac_godot_smoke.gd` source ready to execute |
| Raspberry Pi 4B 4GB FPS / thermal / GPIO / joystick hardware | **NOT RUN** | Requires actual hardware |
| Production assets, all individual physical-machine joints and real-world calibrated solvers | **NOT IMPLEMENTED** | See `docs/PLAYABLE-GODOT-IMPLEMENTATION.md` |

The provided engine source test is substantial, but it is not evidence of success until Godot actually executes it. An installed Godot 4.7.2 binary and native tests are mandatory before integration is called validated. The original `examples/python-test-output.txt` is retained as historical v0.4 evidence only.
