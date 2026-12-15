# Production backlog for implementing the expansion without disrupting Gemini's current build

## Release E0 — Proven content assets (package status: COMPLETE)

Content exists as original structured data and authored briefs. Validate that all catalogs parse, references resolve, quest graph is acyclic and optional content never gates the finale. Run `python3 tools/build_content.py`, `python3 tools/validate_content.py` and tests. Current test evidence is for this Python authoring environment only.

## Release E1 — Native Godot content loading (future work)

**Owner:** local coding agent. Copy the expansion into the existing Godot project; import in 4.7.2; execute `godot/almanac_godot_smoke.gd` and fix any parser, path or type errors. Add a test script to the existing CI **only after it passes**. Do not create another generic quest database while ignoring the core project APIs. **Acceptance:** machine-readable mission/NPC/part data queryable by stable IDs, deterministic file checks, clear errors on missing/oversized content, no changes to core saves or runtime until enabled.

## Release E2 — One true 20-minute mission: The Bridge That Apologized

Build the actual valley bridge segment, Mira NPC, workshop stockpile, two working structural solutions, measured cart crossing, meaningful save/reload, town traffic and apology-bell joke. Observe bridge deformation from real game physics or a visibly labeled validated toy simulation. An accessible detour may complete via trusted alternate objective. Capture 720p and 1080p real GUI play. **Acceptance:** uncoached player can finish and articulate why their design worked; world-state flag persists and reward cannot duplicate.

## Release E3 — Two contrasting inventions and a lively village

Implement the windmill with weather/gear feedback and the fragile cargo rover with acceleration telemetry. Add bakery transformation and Admiral Rivet, then implement 4–6 optional ambient events (not 30). **Acceptance:** three different physical/logic puzzles share consistent journal and world-change interfaces, replay/reload works, tests isolate values from target thresholds rather than hardcoding success.

## Release E4 — Parts and machine mechanics

Integrate Calibration Tripod, Friction Clutch, Damping Cartridge, Hysteresis Controller, Counterweight Basket and Angle Surveyor first. Only after they're actually functional should the other 18 prototypes become selectable. Build a stable socket graph and actual joint physics against the existing 42-part base contract. **Acceptance:** real in-engine measurements; no invisible power sources; joint break/recovery; no CPU spikes on target device.

## Release E5 — First region's secrets and playful behavior

Add six Founders Valley secrets with authored clue chains, one-time cosmetic rewards and silent/comedy-off modes, plus Biscuit 7 and four distinctive NPC barks. Build a little Museum of Glorious Mistakes only after trial evidence can be gathered without personal data leakage. **Acceptance:** hidden content is enjoyable without being essential, lives after a save/reload, has accessible routes and doesn't repeat every 10 seconds.

## Release E6 — One complete second chapter: Sky Citadels

Create a 60m vista, retired lift puzzle with real counterweights, multiple windy observation stations, safe glider/ferry travel and an interactive observatory. **Acceptance:** player can solve without precision mouse aiming, mechanics match performance/physics logs and chapter ends with a dramatic but fully navigable fifth-island reveal.

## Release E7 — Copperwild, Crystal Deep and Verdant Circuit

Implement the city clock sync, conveyor feedback, cave echo map and greenhouse logic as focused complete mechanics. Use shared calibrated sensors and author-specified metric records. Add lightweight region ambience/visual states only when core interaction budget holds on Explorer.

## Release E8 — Ember finale, replayability and release polish

The Almanac Engine finale references the five earlier chapters' validated instrument histories; it accepts uncertainty-aware prediction. Implement 12 repeatable Maker Games and 18 optional honors after their measurements exist. None can require external online leaderboards or compare children by default. Run actual Pi 4B and desktop QA, recovery tests, content provenance checks and publication acceptance.

## Recommended Git issue/PR discipline

- One feature or scene cluster per branch; no wholesale rewrite of the current agent's changes.
- For each PR: current core revision and Godot version, `IMPLEMENTED/SPEC/NOT RUN`, test commands and logs, real screenshots/video, hardware/quality tier, schema compatibility and rollback.
- Don't include generated image references as if they were finished licensed assets.
- Never alter existing physics/save semantics silently in pursuit of a cool-looking feature.
