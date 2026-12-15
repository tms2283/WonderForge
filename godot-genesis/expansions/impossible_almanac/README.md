# WonderForge Genesis: The Impossible Almanac

**Original, offline-friendly Godot 4.7.2 source expansion · v0.5 integration candidate · 2026-11-24**

This project includes the **complete original expansion content**, a **self-contained, launchable Godot 3D game mode**, a collision-safe additive installer for WonderForge Genesis, an independent demo generator, and reproducible tests. It does not overwrite Genesis's current work or Hydrogen's active local checkout.

## What is actually playable in the source

- **36 authored missions** across six different procedurally constructed 3D field regions; each mission has a world observation, an original player prediction, two-part experimental test, and separate world deployment marker. One-time rewards restore visible world infrastructure. Six chapter-ending story reveals are included.
- **24 original instrument parts** visible in the workshop model preview, with per-mission equipment combinations and honest, *simplified* deterministic scientific-puzzle calculations. Both equipment solution families are programmatically proven solvable; the wrong kit or badly calibrated setting fails, with measurements journaled for revision. **Not real material/joint/sensor physics.**
- **17 NPCs**, **36 optional secrets**, **30 ambient encounters**, **12 replayable solo Maker Games** with locally stored personal bests, **18 defined honors** (several require deeper integration before they can be truthfully awarded), offline static mentor questions, family blueprint relay, optional private Museum of Glorious Mistakes, optional humor, captions and four original synthesized audio cues.
- **Separate, validated transactional progress** that leaves the base `genesis_save_v1.json` completely untouched. A schema-rejected save preserves the last good version; a corrupted primary can restore a valid backup.
- Original creative documentation, complete content JSON, engine smoke test source, validation, model reference tests, and an optional GitHub Actions workflow.

**Limitations:** The current playable mission loop is a **3D adventure blockout and learning-game model**, not 36 handcrafted AAA-quality levels or custom working physical contraptions. It still needs actual Godot 4.7.2 execution and fixing any engine errors, GUI playtests, Pi 4B hardware measurements, production art, physically verified mechanics, and polish. Python tests must not be presented as evidence of engine execution.

## Try as an independent Godot game

```bash
python3 tools/create_standalone_demo.py --output /path/to/AlmanacStandalone
# Open the new AlmanacStandalone/project.godot in Godot 4.7.2
python3 tools/verify_in_godot.py --project /path/to/AlmanacStandalone --godot /path/to/Godot-4.7.2
```

## Install into Hydrogen's finished WonderForge clone

```bash
# Dry-run first, no write
python3 tools/install_candidate.py --repo /path/to/WonderForge
# Add only one new isolated directory, fail on existing target
python3 tools/install_candidate.py --repo /path/to/WonderForge --apply
# Test actual engine after the merge
python3 tools/verify_in_godot.py --project /path/to/WonderForge/godot-genesis --godot /path/to/Godot-4.7.2
```

Open `res://expansions/impossible_almanac/scenes/AlmanacMain.tscn` with **Run Current Scene**. The optional F3 launch/return wiring is documented, not silently patched into the base game. The original content lives under `data/`, Godot source under `godot/`, and project scene under `scenes/`.

## Offline verification

```bash
python3 tools/validate_content.py
python3 tools/lint_gd_sources.py
python3 -m unittest discover -s tests -v
python3 tools/playable_model.py
```

These checks validate authored content, Python model, source paths and packaging—but do **not** compile or run GDScript. Only the separate Godot engine verifier can certify that.

**Read next:** `docs/PLAYABLE-GODOT-IMPLEMENTATION.md` (actual build and integration), `docs/COMPLETE-EXPANSION-BIBLE.md` (detailed creative production bible), `docs/INTEGRATION-CONTRACT.md` (original production-quality physics contract, still aspirational for advanced systems), and `GEMINI_HYDROGEN_EXPANSION_PROMPT.md` (agent handoff).

**Rights and safety:** All new story/code, drawings rendered with primitives and synth tones are original to this project. No external proprietary game assets, ad SDK, telemetry, cloud API, social competition, external scripts or network actions are required by the expansion.
