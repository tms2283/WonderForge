# WonderForge Genesis + Impossible Almanac — Integration & Final QA Report (v0.5 / Gates A3 & P6)

**Date:** 2026-11-24 (UTC)
**Branch:** `integration/impossible-almanac`
**Engine Verified:** Godot `4.7.2.stable.official.ed1daf0bf` (`X:\Pi\tools\godot_win64\Godot_v4.7.2-stable_win64_console.exe`)
**Host / GPU:** Windows (AMD64) · NVIDIA GeForce RTX 4070 (`OpenGL API 3.3.0 NVIDIA 610.88 - Compatibility`)
**Rollback Reference SHAs:**
- Genesis P0–P4 core (`feature/genesis-polish-and-vertical-slice`): `5b9f6ec`
- Almanac Gate A2 additive install: `8656a30`
- Almanac Gate A2 review fixes: `f49db98`

---

## 1. Gate Summary Matrix (PASS / FAIL / NOT_RUN)

| Gate / Check | Status | Notes & Evidence |
|---|---|---|
| Genesis Static Contract (`godot-genesis/tools/validate_project.py`) | **PASS** | 50 GDScript files, 42 part specs, 24 quest briefs, 4 primary GLB + 6 hero prop GLB SHA-256 checksums verified. |
| Genesis Source Unit Tests (`godot-genesis/tests/test_project_contracts.py`) | **PASS** | 5/5 tests passed (`test_docs`, `test_parts_and_quests`, `test_quality`, `test_real_original_assets`, `test_sources`). |
| Almanac Content Validation (`validate_content.py`) | **PASS** | 36 quests, 17 NPCs, 24 parts, 36 secrets, 30 ambient encounters, 6 regions, 12 system features, 12 Maker Games, 18 honors, 36 experiment profiles; manifest SHA-256s valid. |
| Almanac GDScript Hygiene (`lint_gd_sources.py`) | **PASS** | 10/10 GDScript files clean (tabs-only indentation, no core-save writes, no `OS.execute`, valid `res://` paths). |
| Almanac Python Unit Tests (`tests/test_*.py`) | **PASS** | 30/30 tests passed (`test_content.py`, `test_install_candidate.py`, `test_playable_expansion.py`, `test_standalone_demo.py`). |
| Standalone Almanac Build (`create_standalone_demo.py` + `verify_in_godot.py`) | **PASS** | Temporary standalone project generated without Genesis repo and passed `engine_version`, `native_editor_import`, `full_36_quest_engine_contract`, and `almanac_3d_scene_60_frames`. |
| Integrated Almanac Verify (`verify_in_godot.py --project godot-genesis`) | **PASS** | Saved `.agent-reports/almanac-final-verify.json` — all 4 checks `PASS`. |
| Godot Engine Smoke: `tests/runtime_smoke.gd` | **PASS** | `WF ENGINE CONTRACT PASS` |
| Godot Engine Smoke: `tests/save_guard_smoke.gd` | **PASS** | `WF SAVE GUARD CONTRACT PASS` |
| Godot Engine Smoke: `tests/assembly_scan_smoke.gd` | **PASS** | `WF ASSEMBLY SCAN PASS` |
| Godot Engine Smoke: `tests/p0_contracts_smoke.gd` | **PASS** | `WF P0 CONTRACTS PASS` |
| Godot Engine Smoke: `tests/p1_scene_contracts_smoke.gd` | **PASS** | `WF P1 SCENE CONTRACTS PASS` |
| Godot Engine Smoke: `tests/p2_machine_contracts_smoke.gd` | **PASS** | `WF P2 MACHINE CONTRACTS PASS` |
| Godot Engine Smoke: `tests/p3_rover_ab_smoke.gd` | **PASS** | `WF P3 ROVER A/B PASS` (6-gate course completed in `9.97 s`, `58.3 km/h` peak). |
| Godot Engine Smoke: `tests/p4_adventure_contracts_smoke.gd` | **PASS** | `WF P4 ADVENTURE CONTRACTS PASS` |
| Godot Engine Smoke: `tests/almanac_portal_smoke.gd` | **PASS** | `ALMANAC PORTAL SMOKE PASS` (modal lock, portal + F3 entry, v2 sidecar, Genesis resume + F9 restore, rover/build-sim guards). |
| Godot Engine Smoke: `expansions/impossible_almanac/godot/almanac_godot_smoke.gd` | **PASS** | `ALMANAC ENGINE CONTRACT PASS` (all 36 quests, 7 3D contraption rig domains, primary + alternative kits, honor gating, 17 NPCs, 36 secrets, Maker Games, corrupt-save recovery; **0 ObjectDB exit leaks**). |
| Explorer 60-Frame Headless Runs (`Main.tscn` & `AlmanacMain.tscn`) | **PASS** | Both scenes ran 60 frames with `-- --quality=explorer` without script or runtime errors. |
| GUI Visual Inspection (720p & 1080p, Creator & Explorer) | **PASS** | 9 rendered screenshots captured in `.agent-reports/qa-final/` on RTX 4070 Compatibility renderer and visually inspected. |
| `tools/agent_preflight.py --full --strict` | **FAIL (Host-OS)** | 11 PASS, 1 NOT_RUN (Pi 4B hardware), 2 FAIL on Windows host only: `Root unit/security tests` (`os.getloadavg()` missing on Windows + WSL `/bin/bash` backslash stripping in legacy root scripts) and `Shell script syntax` (WSL `/bin/bash` receiving Windows backslashes). All Godot/Genesis checks inside preflight passed. |
| Desktop Export Execution (Windows / Linux binaries) | **NOT_RUN** | Godot 4.7.2 export templates are not installed in `%APPDATA%\Godot\export_templates` or `%LOCALAPPDATA%\Godot\export_templates` on this machine. No export binary was fabricated; `.github/workflows/genesis-export.yml` handles official CI template download & export. |
| Physical Raspberry Pi 4B 4GB Hardware Benchmark | **NOT_RUN** | No physical Raspberry Pi 4B hardware present (`Device model: unavailable; architecture: AMD64`). FPS, memory, and thermals on Pi 4B remain uncertified until run on real Pi 4B hardware. |
| Multi-user Human Usability & Controller Playtest | **NOT_RUN** | Automated GUI/physics contracts verified; 5-user uncoached playtest and physical gamepad ergonomic testing remain manual post-integration gates. |

---

## 2. Gate A3 Integration & Engineering Changes Verified

1. **Observed Godot 3D Scene Contraption Test Rigs (`almanac_contraption_rig.gd`, `almanac_world.gd`, `almanac_main.gd`):**
   - Added `AlmanacContraptionRig` mounted on the workshop test bench (`WorkingPrototypePreview`), mapping all 36 Almanac missions across 7 in-scene 3D rig domains:
     1. `beam_truss` (span abutments, flexible deck, `RigidBody3D` payload cart, `RayCast3D` deflection probe)
     2. `traction_ramp` (18-degree `StaticBody3D` incline ramp, `RigidBody3D` test rover, climb/slip solver)
     3. `pendulum_cable` (gantry pivot, cable rod, `RigidBody3D` gondola payload, swing & tension readout)
     4. `flow_rotor` (flume trough, 6-blade spinning rotor hub, dual channel floats)
     5. `optical_raycast` (emitter, rotatable `StaticBody3D` mirror, `PhysicsDirectSpaceState3D` / `RayCast3D` reflection probe, visible incoming/reflected 3D laser beams)
     6. `acoustic_delay` (echo pinger pod, cavern wall & adjustable baffle `StaticBody3D`s, `RayCast3D` path & TOF measurement, animated echo wave ring)
     7. `circuit_logic` (signal-weaver comparator panel with 4 live emissive channel LEDs & needle gauge)
   - Both `primary_kit` and `alternative_kit` remain solvable within their calibration windows; mismatched kits and out-of-window settings fail constructively.
   - All rig telemetry and UI labels explicitly state: **`SIMULATED 3D GAME-PHYSICS RIG — NOT CERTIFIED REAL-WORLD ENGINEERING`**.

2. **6-Region Visuals, Grounded NPCs, Explorer Scaling & Audio Leak Fix:**
   - Added biome-tuned `ProceduralSkyMaterial` + `DirectionalLight3D` + fog/ambient presets for all 6 regions (`Founders Valley`, `Sky Citadels`, `Copperwild`, `Crystal Deep`, `Verdant Circuit`, `Ember Frontier`) with `explorer | creator | ultra` scaling (`shadows`, `glow`, `resolution_scale`, `fps_cap`, peripheral landmark counts).
   - Upgraded all 17 NPCs to grounded articulated humanoid/automaton/courier silhouettes with idle animation, distinct station dioramas (`quest`, `deploy`, `secret`, `ambient`, `challenge`), biome hero landmarks, animated quest restorations, and an articulated walking player avatar (`AdventuringMaker`).
   - Fixed the 2-ObjectDB `AudioStreamWAV` / `AudioStreamPlaybackWAV` exit leak under Dummy headless audio by guarding `audio_player.play()` when `DisplayServer` is headless (matching `GenesisAudioDirector`), yielding **0 ObjectDB leaks** on `--verbose` exit.

3. **18-Honor Audit & Repair-Not-Replace Workflow (`almanac_quest_service.gd`, `almanac_ui.gd`, `almanac_main.gd`):**
   - Fixed `almanac.honor.repair_not_replace` (`repair_reused_tested_part`): previously unimplemented; now tracks `tested_parts`, exposes `REPAIR & RECALIBRATE USED PART` in the Maker Lab, marks salvaged parts visually on the 3D bench, and awards the honor only when a repaired used part is retested.
   - Fixed `almanac.honor.safety_route` (`verified_nonharm_alternative`): moved award from `record_test()` to quest completion (`deploy`) so incomplete trials cannot grant the honor.
   - Fixed `almanac.honor.curious_failure` (`museum_consent_failure_display`): now requires `museum_opt_in`, at least one failed trial + saved hypothesis, and actually opening the Museum modal.
   - Fixed `almanac.honor.friendship_forever` (`consented_team_forge_snapshot_comparison`): now requires importing a blueprint snapshot and testing/exporting a modified improvement rather than granting on raw import.
   - Added a `HONORS` modal button in `AlmanacUI` displaying all 18 honors and verified 720p/1080p right-panel reachability.

4. **CI Workflow (`.github/workflows/almanac-godot-engine.yml`):**
   - Added on `integration/impossible-almanac`, running Almanac content/hygiene/unit checks, Genesis static validation/unit checks, `verify_in_godot.py`, 60-frame Explorer launch on `AlmanacMain.tscn`, and `almanac_portal_smoke.gd`.

---

## 3. Asset Provenance & Rights Summary

- **Genesis Core 3D Models (`godot-genesis/assets/models/`):**
  - 4 primary GLB tiers (`founders_workshop_creator`, `founders_workshop_explorer`, `astral_observatory_creator`, `astral_observatory_explorer`) and 6 hero prop GLB tiers (`ribbon_bridge_*`, `waterwheel_mill_*`, `copperglass_foundry_*`), generated by `art_pipeline/generate_blender_assets.py` (Blender 5.3.0), license `original WonderForge MIT design meshes`, verified by SHA-256 in `validate_project.py`.
- **Genesis Audio (`godot-genesis/assets/audio/`):**
  - 6 original procedural 16-bit PCM WAV cues generated by `art_pipeline/generate_audio_cues.py`, paired with visual HUD captions.
- **Almanac Expansion (`godot-genesis/expansions/impossible_almanac/`):**
  - 100% original procedural 3D Godot geometry (`almanac_world.gd`, `almanac_contraption_rig.gd`), original authored JSON tables (`data/*.json` verified by `manifest.json` SHA-256s), and 4 original 22050 Hz 16-bit PCM mono WAV cues (`audio/*.wav`) generated by `tools/make_audio.py`.
  - No third-party meshes, copyrighted assets, remote APIs, telemetry, ads, or child-to-child leaderboards.

---

## 4. Captured Visual Evidence (`.agent-reports/qa-final/`)

- `01_genesis_valley_creator_720p.png` — Founders' Valley Almanac Portal & Genesis HUD (1280×720)
- `02_almanac_founders_valley_world_creator_720p.png` — Almanac Founders' Valley plaza, limestone hero arch, articulated NPCs, and 3D contraption rig (1280×720)
- `03_almanac_contraption_rig_optical_raycast_720p.png` — Live optical mirror raycast rig reflecting beam onto receiver (1280×720)
- `04_almanac_field_book_rig_test_720p.png` — Engineering Field Book with 3D rig displacement telemetry & Repair button (1280×720)
- `04b_almanac_field_book_lab_bottom_720p.png` — Scrolled right-hand Maker Lab showing Blueprint Relay, accessibility toggles, and Journal/Museum/Secrets/Honors/ORBIT buttons (1280×720)
- `05_almanac_honors_modal_720p.png` — Maker Honors modal showing earned/locked status (1280×720)
- `06_almanac_field_book_1080p.png` — Engineering Field Book scaled cleanly at 1920×1080
- `07_almanac_ember_frontier_1080p.png` — Ember Frontier biome sky/lighting, sandstone arch, and mesas (1920×1080)
- `08_almanac_explorer_720p.png` — Explorer profile (`--quality=explorer`, shadows off, reduced prop budget, 0.75 3D scale) preserving all interactables (1280×720)
