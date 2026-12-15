> **UPDATE v0.5 (2026-11-24):** This document describes the earlier content-only authoring phase. The current pack ALSO contains a standalone Godot 3D scene, a 36-quest simplified gameplay loop, world encounters and tests. Read `docs/PLAYABLE-GODOT-IMPLEMENTATION.md` first for the current, authoritative implementation status. The real 4.7.2 engine run is still NOT_RUN in this environment.

# Gemini Hydrogen: integrate the optional Impossible Almanac pack

**Keep working on the established WonderForge Genesis core plan.** This pack is a **new original expansion proposal** with 36 step-by-step missions, 24 proposed machine components, 17 NPCs, 36 secrets, 30 ambient events, 12 feature systems, 12 replayable Maker Games and 18 optional honors. Do not replace or rewrite existing core scenes/save schemas to add them in a hurry.

## Read order

1. `README.md` and `docs/WORLD-AND-STORY-BIBLE.md` — creative premise, world continuity and tone.
2. `docs/QUEST-PRODUCTION-CARDS.md` — each mission's hook, four actual gameplay stages, test metric, two solutions, recovery, world transformation and joke.
3. `docs/INTEGRATION-CONTRACT.md` — engine event authority, save boundaries, schema and rollout.
4. `docs/FEATURE-DESIGN-BIBLE.md` and `docs/WOW-MOMENTS.md` — systemic play and signature scene direction.
5. `docs/PART-CATALOG-CARDS.md`, `docs/CHARACTER-AND-DIALOGUE.md`, `docs/EASTER-EGGS-CATALOG.md`, `docs/REPLAYABLE-MAKER-GAMES.md` and `docs/ART-AND-AUDIO-PRODUCTION-PROMPTS.md` — production assets.
6. `data/*.json`, `tools/`, `tests/`, and the isolated `godot/` module candidates.

## Verify before installation

From this expansion folder:

```bash
python3 tools/validate_content.py
python3 -m unittest discover -s tests -v
python3 tools/preview_campaign.py --all --seed 2027
```

These run **actual Python content and contract tests**, not Godot gameplay/physics tests. Preview is synthetic and labeled as such.

## Stage safely into existing WonderForge (dry-run default)

```bash
python3 tools/install_candidate.py --repo PATH_TO_YOUR_WONDERFORGE_CHECKOUT
```

Once you have reviewed the path and confirmed the pack won't conflict with current changes:

```bash
python3 tools/install_candidate.py --repo PATH_TO_YOUR_WONDERFORGE_CHECKOUT --apply
```

This adds only `godot-genesis/expansions/impossible_almanac/`, refuses to overwrite an existing destination and doesn't touch `game.gd`, `world_builder.gd`, OS installer, existing quests, save files or Git metadata. No privileged operations or downloads.

Then, if the matching Godot 4.7.2 binary is present, run:

```bash
cd PATH_TO_YOUR_WONDERFORGE_CHECKOUT/godot-genesis
godot --headless --path . --editor --quit
godot --headless --path . --script res://expansions/impossible_almanac/godot/almanac_godot_smoke.gd
```

**The Godot test has not been run in this authoring environment.** Fix any syntax/runtime issues in the candidate before integration; never report unexecuted checks as green.

## First playable deliverable — the Bridge That Apologized

Implement `almanac.quest.001` as one complete scene sequence: find Mira, inspect a bowed bridge, write a hypothesis, construct one of two functional supports, measure under an identical load, verify a cart actually crosses, update village traffic and save the new state. The bell's little apologies are an optional comic reward, not a fake substitute for engineering. An accessible detour remains possible. Capture a real player video and live Godot instrumentation. Then choose `almanac.quest.002` as the contrasting mechanical-power challenge.

## Never break

The base Godot 4.7.2 project and three graphics tiers, the current v1 save schema, tested engine contracts, family account boundaries, original asset licenses, child privacy, optional offline ORBIT fallback, and actual Pi performance honesty all remain authoritative. The expansion's `source` field is **not** security authentication. The UI and any model cannot directly grant missions, change progress or impersonate the simulation; the trusted gameplay adapter must derive events from real engine state.

**Completion means a real navigable mission, not a JSON entry.** Use verified in-engine measurements, two actual solutions, fail-forward, save/reload, real persistent world change, keyboard/controller accessibility, original art/audio provenance, regression tests and real GUI playtest evidence. Mark all unavailable hardware or visual tests `NOT_RUN`.
