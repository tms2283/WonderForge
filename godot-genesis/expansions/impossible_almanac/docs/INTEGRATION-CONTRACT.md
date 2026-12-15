> **UPDATE v0.5 (2026-11-24):** This document describes the earlier content-only authoring phase. The current pack ALSO contains a standalone Godot 3D scene, a 36-quest simplified gameplay loop, world encounters and tests. Read `docs/PLAYABLE-GODOT-IMPLEMENTATION.md` first for the current, authoritative implementation status. The real 4.7.2 engine run is still NOT_RUN in this environment.

# The Impossible Almanac — integration contract for the existing Godot game

## 0. Status and actual compatibility

The source-of-truth Godot project is `godot-genesis/`, pinned to **Godot 4.7.2** by the current WonderForge build process. The existing base has 24 planned quest briefs (`genesis.quest.001`–`genesis.quest.024`) and 42 planned base parts, plus a working six-part static builder, rover garage, six-gate trial and experiment journal. This pack adds a *different content namespace*, `almanac.*`, and does not silently replace or overwrite any base system. It is strictly opt-in, and **none of these missions are yet fully playable in Godot.**

The supplied Python simulator is real, runnable code validating authoring rules. It is not security authority, a replacement physics engine, or proof of gameplay. The supplied `godot/` candidates are isolated example scripts that must pass **actual Godot import and runtime tests** on the recipient machine. This authoring environment does not contain a verified Godot 4.7.2 engine run for them.

## 1. Folder layout and safe install

Run `tools/install_candidate.py` from this pack. Default is dry-run; `--apply` adds exactly one new directory to the Godot project, `expansions/impossible_almanac/`, and fails if it already exists. All assets are text or JSON and can be inspected first. This is not a remote plugin, interpreter extension or executable mod loaded on startup.

Expected after copying:

```text
WonderForge/
  godot-genesis/
    expansions/
      impossible_almanac/
        data/                # JSON content, manifest
        docs/                # production and testing guidance
        godot/               # isolated sample Godot loader/runtime/test
        tools/               # stdlib authoring simulator and checker
        tests/               # Python regression tests
        README.md
```

No `game.gd`, `project.godot`, save schema, existing 42-part base catalog, CI or Linux installer changes are required merely to import the folder. Keep all module wiring in a separate feature branch if you choose to implement actual game content.

## 2. Data schemas and types

| Data file | Stable ID prefix | Main content | Runtime status |
|---|---|---|---|
| `quests.json` | `almanac.quest.` | 36 quests, prereqs, four stages and measured gates | SPEC ONLY |
| `parts.json` | `almanac.part.` | 24 proposed new connectors/gadgets with SI dimensions | SPEC ONLY |
| `npcs.json` | `almanac.npc.` | 17 original characters and context lines | SPEC ONLY |
| `secrets.json` | `almanac.secret.` | 36 optional discoveries and visual/cosmetic rewards | SPEC ONLY |
| `ambient_encounters.json` | `almanac.encounter.` | 30 optional local microevents, 3-day cooldown | SPEC ONLY |
| `regions.json` | region name | region chapter indexing, art and world state | SPEC ONLY |
| `system_features.json` | `almanac.feature.` | 12 system-scale feature proposals | PROPOSAL ONLY |

All JSON files have explicit `schema` strings and uppercase status values. The authoring generator is offline/deterministic. Never reinterpret asset or game content text as executable code, runtime shell commands or AI tool instructions. JSON payloads must be parsed under size and type caps.

## 3. Trusted gameplay event pipeline

**Do not accept JSON event payloads from the UI, a local model, remote player or web browser and call them “trusted” because `source` equals `simulation`.** In the Python authoring simulator, the `source` field demonstrates a contract, not authentication. In the Godot game, derive event type and values internally from actual game systems.

**Suggested Godot architecture**:

```text
Actual player action
  → World interactable with collision and accepted input
    → Core mechanic (builder/sensor/vehicle/physics/site inspector)
      → Trusted authoring adapter checks scenario + actual scene state
        → QuestDirector receives an event created INSIDE the engine
          → Data-driven stage gate rechecks type, tag, metric, unit, threshold
            → One-time quest reward transaction
              → Versioned persistence and world-change director
                → NPC visuals/lines/world-route update
```

No direct connection from model-generated text to `QuestDirector` or gameplay state. No evaluation of raw model code, OS commands, arbitrary filesystem access or GPIO. The debug console should not ship with a reward-completion shortcut.

### Standard event shape (illustrative)

```json
{
  "quest_id": "almanac.quest.001",
  "event_id": "internal-engine-event-uuid",
  "type": "trial_recorded",
  "source": "simulation",
  "tag": "trial_001",
  "payload": {
    "metric": "midspan_deflection_m",
    "unit": "m",
    "value": 0.25
  }
}
```

The actual builder must generate `value` from a controlled trial on a real Godot mechanism or explicitly documented deterministic toy-physics simulation; it must not write the target value from the quest JSON into the results. Unique event IDs are generated by trusted game code. Event replay is idempotently rejected. Hypothesis text belongs to the maker journal, not a model-operated data channel. On test failures, retain the data for comparison and offer a retry or valid alternate route.

### Four gates per mission

1. **Observe:** The player interacts with the actual scene feature; the world-side inspector emits a matching `site_examined` event. Looking at a mission journal entry is not enough.
2. **Predict:** The player records a short, original prediction in their journal. Empty/too-short values are rejected; the content isn't graded for truth.
3. **Test:** Actual game telemetry meets the prescribed unit/metric/comparison threshold. Alternatively an authored, legitimate `alternate_solution_verified` event is generated by a **separate trusted world-objective subsystem**, not by player-typed text. This is how accessible/manual fail-forward routes avoid dead ends.
4. **Deploy:** The physical/world objective occurs in the scene and emits `world_action_verified`; only then is reputation awarded and the persistent `almanac.world.###` flag set.

Rewards cannot be granted by calling generic `quest_complete()` based on a description string. The same mission cannot pay more than once, including after app restart, save corruption or repeated callback connections.

## 4. Save compatibility and rollback

Existing `genesis_save_v1.json` and `wonderforge.genesis.save.v1` remain authoritative for the base game. **Do not embed these optional mission statuses without a versioned migration plan.** Proposed strategy: add an optional, bounded nested `expansions` object with explicitly versioned per-pack progress, preserved on load/save even if the pack is currently absent. If that would break old validation, store a companion validated file and add versioned migration tests. The core file already has a save guard with staged writes/backup; reuse its resilience approach, never bypass it with an unvalidated direct write.

On removal, retain unknown expansion save records until the player explicitly chooses to archive them. Never delete personal journal notes, machine blueprints or imported Team Forge snapshots merely because a content folder is missing. Tests should verify roundtrip across all visual tiers and after adding/removing the pack. Collect immutable evidence receipts with bounded count, but raw hypothesis text stays in the user's private journal.

The Python simulator's `snapshot()` is not an authoritative save format. Although it checks schema, stage evidence and duplicates, editable local files are not cryptographically authenticated. Real game progress must rely on trusted in-engine events and validated persistence.

## 5. Part and socket integration

Proposed parts use the same general naming fields and SI conventions as the 42-part base spec but **are not automatically compatible** with the runtime six-block builder. The component IDs, dimensions, socket families (`stud`, `hinge`, `axle`, `slider`, `rope`, `electric_low`) and mass entries are starting content data. Socket placement is schematic, not final mechanical CAD. The local agent must:

1. Build and validate an expanded runtime catalog parser with unique IDs and type bounds.
2. Introduce visible connector slots, orientation alignment and collision-clearance previews.
3. Bind each family to an actual Godot joint, typed connection graph or explicit no-physics logic connector.
4. Require proof of forces, joints, energy, and failure behavior in a controlled test before calling any mechanical device functional.
5. Preserve existing saved part indices and migrate new runtime-part IDs without silently changing weight/stats.
6. Verify instrument outputs against physics scenarios, reject impossible nonfinite observations and document simplifying assumptions.

The expansion's `modeled_behavior` is deliberately `PROPOSED_NEEDS_ENGINE_PHYSICS_TEST`. Never call the proposed dimensions certified real-world build plans.

## 6. Quest order and difficulty

Six chapters have four main missions, then two optional diversions. Main chapters chain `004 → 007 → 010 → 013 → 016 → 019 → 022 → 025 → 028 → 031 → 034` across regions, and within-region missions chain in numeric order. The optional two in each region unlock after its first chapter mission; they are never prerequisites for ending. The ending itself follows the 34th authored mission. For a less linear game, alter this dependency graph in a migration with tests that preserve prior progress and replay unlock decisions.

Each major mission targets roughly 12–23 minutes in the design spec, but these are **pacing goals**, not measured completion times. Actual time-to-success must be recorded from first-time player tests. Difficulty mode must never change the scientific definition of the evidence; it can provide clearer hints, softer penalties and assisted interactions.

## 7. Rendering and on-device budgets

**Explorer/Pi:** Use constrained geometry, baked or simple shadows, short visible horizons, streamed audio, fixed small NPC groups, pooled one-shot particles, lightweight UI animations, event-driven state transitions and limited background world tick rates. Avoid real-time hundreds-of-piece dynamic contraptions and full-scene unsimplified echo physics. The project target is Pi 4B/4GB, but no honest FPS number can be asserted without the board.

**Creator/Ultra desktop:** Reuse the exact same quest/save/physics truth with high-resolution master art, authored texture maps, cinematic lighting, layered audio and distant world animation. No gameplay rewards are contingent on visual tier. A material shader difference is not a license to alter machine performance.

## 8. Checklist before calling one mission playable

- [ ] Correct original region scene and quest giver visible in the real engine.
- [ ] Independent observation and hypothesis possible with controller, keyboard and accessible text.
- [ ] At least two viable device designs or assisted route, both playtested.
- [ ] Actual metric generated by game mechanism; target tuned after measurement with valid units and limitations.
- [ ] Engine verifies deployment through actual traversal/action; no text-only completion.
- [ ] Save/load mid-mission, after completion, after failure, with backup corruption, on each graphics tier.
- [ ] World genuinely changes visually and mechanically, and changes persist/reapply once.
- [ ] Alternate/fail-forward path doesn't bypass fundamental story safety or require hidden collectibles.
- [ ] Original meshes/audio/animation rights tracked; no copyrighted borrowed game assets.
- [ ] Godot 4.7.2 headless import, engine regression, screenshots and first-time GUI user video supplied.
- [ ] Pi/ARM64 metrics remain NOT RUN until the physical system is tested.

## 9. Non-conflicting rollout plan

**Phase A (now):** validate JSON and tests; keep pack unmerged and optional. **Phase B:** isolated engine loader test; submit PR adding only new expansion paths. **Phase C:** implement The Bridge That Apologized as a playable mission behind a feature flag, with world visuals and real test rig. **Phase D:** add side quests, character encounters, optional jokes and museum. **Phase E:** scale to chapters only after game physics and workflow evidence support them. If Gemini's core build diverges, adapt to new APIs without overwriting the changed core files.
