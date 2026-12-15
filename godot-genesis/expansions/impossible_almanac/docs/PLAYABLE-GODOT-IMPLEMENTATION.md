# The Impossible Almanac — Playable Godot implementation and integration contract

**Revision:** 2026-11-24 · **Source package:** standalone, collision-safe game implementation · **Godot target:** 4.7.2 (Compatibility renderer). The original WonderForge Genesis core project and Hydrogen's own local clone remain authoritative.

## What now exists as real source, rather than just a proposed design

A launchable `scenes/AlmanacMain.tscn` scene and nine isolated GDScript files. The new runtime builds **six themed low-detail 3D regions** using original procedural geometry, with spatial navigation, named quest sites, distinct deployment beacons, 17 talking NPC markers, 36 individual secrets, 30 repeatable ambient encounters, and 12 Maker Game kiosks. It presents a native in-engine Field Book, two-part bench, original calibration profiles for every authored mission, private journal, optional museum, optional humor, audio captions and synth tones, basic offline mentoring, blueprint relay, six chapter reveal scenes, personal bests, optional honors, and private transactional saves.

The 36 original missions are arranged as authored prerequisites. A mission can only complete through four separate steps: approach/inspect its world marker; write a prediction; choose two compatible instruments and tune/test them; then approach/use its separate deployment marker. Failed tests are recorded and can be repeated without material loss. The 24 instruments have data-defined mass/dimensions/cost/capability intent and are displayed as procedurally colored objects on a visible lab bench. The world builds a corresponding restoration structure when a quest completes. **The model is consciously an original deterministic educational puzzle, NOT real joint physics, precision acoustics, or real engineering certification.** The player's choices affect the displayed modeled measurement and whether the test succeeds. Test conditions are disclosed in the Field Book; every quest has two different, proven-solvable equipment families.

## Exact status: do not oversell

| Subsystem | Actual code in this pack | Still required before calling the full production vision complete |
|---|---|---|
| Campaign progression | 36 authored four-stage objectives; eligibility; receipts; one-time reward and save | Actual GUI playtesting of readability, hints, fun, pacing |
| World | 6 navigable, procedurally blocked-out 3D regional dioramas with 17 visible NPC positions | Production 3D levels, handcrafted landmarks and animations, optimization on a real Pi |
| Engineering | 24 visibly selected parts; two alternative kits/quest, tuning, telemetry, private experiments | Real snap sockets, joints, load response, vehicles, wiring, water, acoustic/optical simulation |
| Side content | All 36 secrets and 30 ambient microencounter triggers, 12 scored Maker Games | Distinct bespoke 3D interactions for each encounter and physically measured challenge events |
| Story | NPC responses, mission hooks, stage objectives, restored site geometry, chapter reveals | Cinematic authoring, voice, animations, spatial audio, refined narrative branching |
| Save | Bounded, schema-validating staged sidecar + valid backup recovery | Test against true power loss and removable-storage failures on Pi |
| Family safety | Local/offline only; no model needed, ads, user profiling, social ranking or destructive actions | Accessibility and usability studies with the intended families |
| Quality verification | Python content/models tests and engine smoke test source | **Actual Godot 4.7.2 execution, screenshot/GUI tests, Pi 4B benchmarks** |

**This package is integration-ready source, not a claim of a fully certified/shipped game.** Engine CI must still run on a machine with Godot installed; this authoring environment had no Godot binary or outbound network. The `verify_in_godot.py` script deliberately reports `NOT_RUN` rather than a fictional PASS when Godot is unavailable.

## Play standalone now (no repo needed)

From the expanded ZIP directory containing this document:

```bash
python3 tools/create_standalone_demo.py --output /path/to/AlmanacStandalone
# In Godot 4.7.2, open /path/to/AlmanacStandalone/project.godot
# Or start the scene directly with:
Godot --path /path/to/AlmanacStandalone
```

The folder must not exist beforehand. Use the Godot executable's actual name/path (for example `godot` on some Linux systems, `Godot.exe` on Windows). Its project main scene is already set to `AlmanacMain.tscn`. No source repo or user account required. The **Return to Genesis** menu option only works inside a genuine WonderForge checkout with `res://scenes/Main.tscn`.

Run the real engine suite:

```bash
python3 tools/verify_in_godot.py \
  --project /path/to/AlmanacStandalone \
  --godot /path/to/Godot_v4.7.2-stable_linux.x86_64 \
  --report /path/to/AlmanacStandalone/almanac-engine-report.json
```

A **PASS** requires actual 4.7.2 version check, native script/scene import, the all-36-missions actual-Godot smoke test, and 60-frame 3D scene run. Never replace a failing engine job with a text grep or a simulated Python PASS.

## Install alongside Hydrogen's finished WonderForge clone

Perform this only *after* Hydrogen finishes its active branch, saves and commits its changes, and the original `godot-genesis` scene passes its own tests.

```bash
# Read-only dry-run. Replace paths with yours.
python3 tools/install_candidate.py --repo /path/to/WonderForge
# Opt-in additive install; refuses existing folder.
python3 tools/install_candidate.py --repo /path/to/WonderForge --apply
# Use 4.7.2 absolute path if not on PATH.
python3 tools/verify_in_godot.py --project /path/to/WonderForge/godot-genesis \
  --godot /path/to/Godot_4.7.2
```

Run base Godot smoke tests again, then test the expansion scene directly inside that project using the editor's FileSystem tab: `res://expansions/impossible_almanac/scenes/AlmanacMain.tscn` → **Run Current Scene (F6)**. No core script needs editing to run this scene or the tests.

**Optional link from Genesis main world** (manual, *after* checking Hydrogen's current input handling): reserve a context or new F3 action to (a) call the existing verified `_save_game()` first, and (b) use `get_tree().change_scene_to_file("res://expansions/impossible_almanac/scenes/AlmanacMain.tscn")`. On return to Genesis, use F9 to restore the base save unless Hydrogen implements a tested automatic resume. Do not silently modify base `project.godot`, `game.gd`, input action maps, base part indices, base quest IDs or `genesis_save_v1.json`. Do not attach the Almanac's editable user prediction text to a cloud model or to an unconsented shared profile.

### Independence and rollback

The additive installer creates only `godot-genesis/expansions/impossible_almanac/` and refuses a pre-existing target. Everything from this pack stays in that one directory. The Almanac writes to `user://impossible_almanac_progress_v2.json` and `.bak`; it **never modifies** the main `user://genesis_save_v1.json`. To temporarily disable the pack, remove or rename the expansion folder in the project *after disconnecting any opt-in launch/menu hook*. Preserve the local progress file if you want a later reinstallation. Existing Genesis save files and 24 core quest specifications are unaffected.

### Play controls

`WASD` or arrows to walk; `E` to interact; `F3`/`Tab` toggles the Field Book; `F5` save; `F9` load; `Esc` closes the book. In the Field Book: choose a region; select an available mission; navigate to its site; record a short prediction; choose **two different** physical instruments; adjust the control and run the clearly labelled game-model test; then physically visit the distinct deployment marker to finish. The 'guide me to site' action moves you *near* the marker but never automatically grants world evidence.

### Security, privacy, and accessibility

- No subprocesses, network calls, remote leaderboard, account creation, analytic tracking, voice recording, chat API or GPIO access are included.
- A prediction is local, bounded text, and is never auto-transmitted or graded for personal identity/beliefs. The optional offline blueprint code includes part IDs, control settings and an optional short note only; malformed codes are rejected.
- Every sound cue has equivalent readable feedback. Humor can be turned off. The optional Museum starts **off** and never publishes user failures.
- Makers do not lose construction materials for unsuccessful experiments. Honors and secrets do not gate the critical path. No competitive child-to-child ranking is needed.
- The Pi 4B/4 GB is a hardware *target*, not a measured result. Testing must record actual FPS/memory/thermals and correct accessibility shortcomings.

## Major limitations to address with Hydrogen

1. **Engine parse/runtime:** run the provided 4.7.2 real engine suite and fix any machine-specific errors before calling this build validated.
2. **Integrate with real devices:** replace the explicitly synthetic quest lab response with genuine in-engine telemetry from snap joints, rover chassis, electrical/optical/acoustic machinery and authored world interactions, with contract tests and units. Maintain authored alternative solutions.
3. **World authenticity:** turn six procedural dioramas into the full six-level navigable art-directed regions, handcrafted meaningful investigation and deployment actions, environmental animation, NPC schedules and dynamic town state.
4. **Narrative QA:** test each of the 36 missions for distinct player agency, challenge balance, and non-repeating dialog; iteratively refine model thresholds and cues from observed tests.
5. **Persistence/migration:** test backup recovery, profile ownership, save edits and sidecar compatibility as Hydrogen merges the base game.
6. **Pi certification:** benchmark actual Pi 4B/4 GB graphics, memory, thermal behavior, file safety and controller performance; include graceful fallback for Explorer mode.

This is a deliberately honest milestone: **complete source for an isolated, playable game-model expansion** plus objective engine acceptance tests, with no claim of production-grade physical simulation or final art.
