# The Impossible Almanac — features that make engineering feel like an adventure

This is an implementation-minded catalog. The optional 12 feature records live in `data/system_features.json`. **No feature is automatically implemented merely because it has JSON or this document.** Integrate one vertical slice at a time and prove the resulting gameplay in Godot.

## 1. Machines with memory

A machine should feel like something the player has *made*, not a disposable stat block. Give every explicit machine blueprint a stable local UUID and an authored experiment history containing last three trials: the input configuration, one measurable observation, the player's hypothesis, and the one variable changed. Show subtle optional visual wear, a hand-painted nickname and a tiny engraved build number. Crucially, paint/wear has *no unannounced performance effect*. The rover's earlier test record can be viewed from its garage or journal. No online account, telemetry upload or generative model is required.

**Repro:** Build a utility rover, record a trial, change one tire, rerun, close, reload and compare. On Explorer Pi, only the nearby machine's cosmetic details need to render. **Failure conditions:** duplicate machine IDs, save corruption, attempts to create fake evidence via text fields, accidental cross-user sharing.

## 2. Rumor investigation instead of encyclopedic objective markers

Townsfolk offer fully authored rumors: “The windmill only works if nobody looks,” “Crystal Deep echoes the future,” “Copperwild loses Tuesdays.” Each rumor includes claims, observations, possible hypotheses, and a visible *not yet checked* state. Player field measurements change it to *supported*, *contradicted*, or *still uncertain*. The point is not to force children to identify the developer's secret correct answer; the quest pays attention to a fair experiment and a genuine world repair. When wrong, an NPC responds with curiosity, not ridicule.

**Repro:** Observe wrong clock, record two references, test, find drifting oscillator, correct rumor. **UI:** distinct icons for claim, evidence and simulation model; never imply a fantasy mechanic predicts the real weather.

## 3. Fail wonderfully, recover elegantly

A wobbling bridge makes the bridge apologize and displays a deflection trace. A loose wheel slowly tilts rather than exploding into a thousand physics bodies. A broken clock stutters with a comic chime. Each of six authored failure families gives immediate feedback, stable scene recovery and an optional “what changed?” diagnostic, then preserves the blueprint for iteration. The repair bench includes a **free diagnostic-only retry**, preventing resource traps. No high-stakes fail state deletes a player's first successful assembly.

**Tests:** Force detachment, overload, out-of-range sensor, no power, wrong connector and inverted orientation. Assert coherent logs, deterministic recovery, no NaNs, bounded debris entities and no save corruption. Do not fake a physical failure if the real solver did not produce one; use visually distinct authored tutorial demonstration scenes until physics is available.

## 4. Quiet echo cartography

In Crystal Deep, place two or three original echo pingers near survey markers. A short-lived ripple is drawn as a low-cost 2D/3D arc with subtitle “echo returned after 0.32 game seconds.” Players infer a hidden chamber from intersecting distance bands. They can move a station, measure again and narrow the uncertainty cone. A map scribble gradually becomes a reliable survey. On the Pi, precompute ray/geometry probes per authored site and show simple animation; on Creator/Ultra allow richer reverb and particles. Audio is never the sole way to solve it.

**Repro:** Intentionally place two collinear stations (uncertain position), then shift a third station (reduced error), test save/reload and subtitles. Mark distance formulas as idealized until validated against in-game geometry.

## 5. Signal Weaver — a living logic playground

A small, legible diagram lets players connect “sensor → comparator → debounce → relay → motor/lamp.” Start with four original nodes; later add timer, latch and manual override. Every node has an ordinary-language description and accessible keyboard/controller focus. The first use case is a greenhouse shutter that closes too often. The player can simulate daylight, inspect the sensor graph and alter a threshold. The world changes in seconds, while the journal records the actual before/after error rate.

**Engine contract:** bounded graph, maximum 64 active nodes per machine on Explorer; no cycles without explicitly declared delay/latch; strict type checking (`bool`, scalar, vector), max 1 evaluation per physics tick or lower; no `eval`, dynamic shell, filesystem access, GPIO or model-executed instructions. All scripts are developer-authored safe primitives. Save nodes by stable IDs and migrate with schema checks.

## 6. Repair, salvage and coexistence

A player who lacks alloy can choose a slower wooden cart, repair old parts, borrow a community tool or recover scrap without damaging habitat. A repair never requires extra grinding to “unlock” the right answer. Costs are visible, transactions are atomic, and retrying after failure consumes at most explicitly labeled consumables. Each quest has two candidate solution families plus a lower-complexity fail-forward route. Choice should matter: a cheap fix might be slower, a high-performance fix might need maintenance, and a visually elegant fix may be too heavy.

**Tests:** Zero-resource state still has a path, dropping and reloading a crafting result does not duplicate parts, selling/transferring a blueprint is never the same as moving the underlying components.

## 7. The book predicts ranges, not destiny

The central Almanac should be physically present: a folding, brass-framed book with dials that stutter, ink pages that redraw, and tiny glass windows showing model ranges. Predictions come from a deterministic, bounded synthetic forecast system built on game-world time/terrain/weather; they are never presented as real forecasts. An early instrument confidently predicts “wind 6.2”; a late upgraded instrument says “wind likely 4–7, based on three stations.” Players can test both and observe when each was wrong.

**Tests:** unchanged seed and station setup reproduce the same game forecast; incorrect/stale inputs widen uncertainty rather than silently improving quality; the final Almanac quest can complete through a transparent “unknown” report when there is no safe confident prediction.

## 8. World changes are the reward

A town should transform because a machine works. Fixing the bridge animates a handcart route; repairing a power line warms one bakery and makes its windows glow; restoring the cave's rail invites a family of surveyors to open a field-guide exhibit. After a rebuild/reload, the visible state persists, regardless of quality tier. **Do not spawn NPC populations based on player XP alone.** Instead, a known event gate selects a discrete, authored visual/world-logic state. Optimize with LOD, shared animation states and sound emitters.

**Tests:** Repeat the same trusted quest-completion event three times, inspect that there is only one persistent reward and no duplicate NPCs; compare screenshot before/after; verify collision and routes on Explorer.

## 9. The two-inventor relay

For a shared family Raspberry Pi, two independent Linux users can cooperate asynchronously: one deliberately exports a sanitized blueprint snapshot to the approved Team Forge folder, and another may import a *copy* for their own workshop, add a new hypothesis and run an independent test. This is a real collaboration experience without pretending to have split-screen multiplayer or sharing personal files automatically.

**Privacy gates:** No background synchronization, no hidden sharing, no cross-account journal reading. Import cannot overwrite existing personal work; ownership and originating license/source are displayed. A blueprint import contains safe schemas and bounded part data, not executable scripts. Provide an accessible “compare two builds” screen with side-by-side named differences.

## 10. Playful, authored machine personalities

Machines use deterministic emotes that follow their observed behavior. A damaged lift prints “PERSONAL DAY,” a well-calibrated compass gives an admiring little click, and a race-winning slow rover gets an extravagant snail fanfare. This is **not** AI-generated autonomous character behavior and should not claim sentience. The player can choose “minimal dialogue,” which leaves essential quest context unchanged. NPC chatter must not repeat every frame.

**Tests:** 60 seconds of silence with chatter off; no identical joke repeated within an authored cooldown; no machine personality changes mechanical behavior without explicit part settings.

## 11. Secrets with scientific payoffs

A hidden telescope framing a bakery, a stone tunnel's reflected kettle, a feathered courier's dramatic salute and a cactus's honorary promotion are all memorable because a player notices something. The 36 entries in `data/secrets.json` include region, trigger tag, reward and guardrail. They are **never critical progression** and do not grant scarce engineering power. Clues can be found in visual shapes, NPC dialogue, notes and optional map hints; disabled audio or physical dexterity cannot block completion.

**Tests:** Every secret is reachable with a normal non-debug playthrough, still optional, no hidden prerequisite that requires replaying an inaccessible timed event, and no cooldown spam. Avoid copying recognizable easter eggs from third-party games.

## 12. ORBIT as a curious colleague, not an answer vending machine

The existing game offers an authored offline mentor and optional localhost model. Keep it optional. For each mission, ORBIT asks a question: “What changed in your last test?” or “Which of those two readings is a direct observation?” A good response points to the game source/measurement, invites a specific one-variable experiment and states model uncertainty. The system never modifies saves, awards quests, launches programs, runs shell commands or touches physical sensors. Hypothesis text remains a player's work.

**Tests:** launch disconnected with no Ollama model, see full mission progression; attempt to submit model-generated `world_action_verified`, have it rejected by the trusted gameplay adapter; maintain child's private account boundary. Label the game physics as simulated and never present ORBIT as a child-safety guarantee.

## BONUS experiences beyond these 12 pillars

**The Miniature Machine Kingdom:** A secret tabletop scale-view of one player's actual build, letting them inspect moving connectors and force arrows. Same underlying data, not a second game. It is a diagnostic mode with amusing miniature bystanders; on Explorer simply present a low-resolution cutaway with no extra physics simulation.

**Museum of Glorious Mistakes:** After actual tests, players can voluntarily pin a failed prototype, note what it taught them and revisit it. No failure badges appear without player consent; the museum celebrates iteration, not incompetence. A gallery can hold the apologizing bridge, the half-geared trolley and a model's very first cargo cart.

**Blueprint postcards:** Original scenic diorama screenshots from the actual runtime, annotated with what worked and what surprised the player, can be exported locally. Never auto-share or auto-upload. A family collaborator can trade postcards without exposing private journal records.

**A festival of improbable engineering:** In-game competitions measure different goals: slowest reliable rover, most efficient lift, cleverest material reuse, quietest alarm with equal accessibility, most stable kite, or strongest bridge *within the validated game model*. Winning criteria are transparent; no arbitrary AI judging. Different solutions can receive distinct equal honors rather than rank children against each other.

**The public science cabinet:** A charming library of short, optional interactive experiments found by discovering real devices in the world. Every entry shows *what we modeled, what we measured, what we did not model, and one thing to test in a safe real classroom*. No unsafe live power, pressure, chemistry, cutting or heat instructions are supplied.
