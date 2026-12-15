> **UPDATE v0.5 (2026-11-24):** This document describes the earlier content-only authoring phase. The current pack ALSO contains a standalone Godot 3D scene, a 36-quest simplified gameplay loop, world encounters and tests. Read `docs/PLAYABLE-GODOT-IMPLEMENTATION.md` first for the current, authoritative implementation status. The real 4.7.2 engine run is still NOT_RUN in this environment.

# Expansion validation evidence — 2026-11-24

## Actually executed in the authoring environment

- Python source generator built **36 quests, 17 NPCs, 24 proposed parts, 36 secrets, 30 ambient events, 12 system proposals, 12 replayable maker games and 18 honors**.
- The generated JSON catalogs passed the offline schema, uniqueness, region/reference, quest dependency, status and content-manifest checker. Report: `examples/validation-report.json`.
- All **21 Python unit/integration tests passed**. They cover stage ordering, valid/invalid engine-event envelopes, wrong units, nonfinite values, no duplicate rewards, tampered/malformed snapshots, full 36-quest synthetic progression, deterministic ambient choice, and a real copy/refusal test of the dry-run-first local installer. Full output: `examples/python-test-output.txt`.
- **All 36 quests** were exercised in the **synthetic Python campaign preview**, including 144 sequential event contracts. This uses test fixtures, not real physics. Output: `examples/synthetic-campaign-preview.txt`.
- Generator reproducibility: two consecutive rebuilds of the data JSON produced identical SHA-256 values for all data files.
- The self-contained HTML viewer's JavaScript passed `node --check` under Node.js 22. The viewer's generated data is embedded; it requires no network to load the catalog.

## NOT RUN / not claimed

- Actual Godot 4.7.2 editor import, native GDScript smoke, real gameplay or in-engine physics for this pack: **NOT RUN**. The GDScript files are isolated candidate adapters and may need API fixes.
- Real Raspberry Pi 4B/4GB graphics FPS, input latency, thermal/voltage and disk resilience: **NOT RUN**.
- Windows/Linux graphical gameplay, professional art/audio import, controller usability and child usability tests: **NOT RUN**.
- A complete integrated mission, working jointed bridge, loaded cart passage or any of the 12 real-world-mechanics experiments: **NOT IMPLEMENTED** here; they are part of the future local-agent build.

## Rules for future test reporting

Do not change NOT RUN to PASS without a reproducible command, engine/device version, captured logs and (for visual/playable changes) real in-game evidence. No model-generated claims, synthetic telemetry or standalone illustrations count as live game validation.
