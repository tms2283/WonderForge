# WonderForge: The Impossible Almanac — Complete Expansion Production Bible

**Status:** authored content and tested Python simulation. No claim that the adventures are integrated into the native Godot game.

This consolidated volume contains every standalone production chapter. For machine-readable content and integration code, use the full ZIP.

## Table of Contents
1. The Impossible Almanac — world, story, jokes and wonder (`docs/WORLD-AND-STORY-BIBLE.md`)
2. The Impossible Almanac — features that make engineering feel like an adventure (`docs/FEATURE-DESIGN-BIBLE.md`)
3. Twelve designed “wow” moments — camera, gameplay and payoff beats (`docs/WOW-MOMENTS.md`)
4. The Impossible Almanac — 36 quest production cards (`docs/QUEST-PRODUCTION-CARDS.md`)
5. Expansion machine/part specifications (`docs/PART-CATALOG-CARDS.md`)
6. Character and dialogue direction (`docs/CHARACTER-AND-DIALOGUE.md`)
7. Secrets, hidden jokes and discovery affordances (`docs/EASTER-EGGS-CATALOG.md`)
8. Ambient encounters and curious world reactions (`docs/AMBIENT-EVENT-CARDS.md`)
9. Optional Maker Games: 12 fair replayable challenges (`docs/REPLAYABLE-MAKER-GAMES.md`)
10. Original asset production briefs — realistic cinematic WonderForge (`docs/ART-AND-AUDIO-PRODUCTION-PROMPTS.md`)
11. The Impossible Almanac — integration contract for the existing Godot game (`docs/INTEGRATION-CONTRACT.md`)
12. Production backlog for implementing the expansion without disrupting Gemini's current build (`docs/PRIORITIZED-CONTENT-BACKLOG.md`)
13. Content provenance and distribution boundaries (`docs/ASSET-PROVENANCE-AND-CONTENT-RIGHTS.md`)


---

# The Impossible Almanac — world, story, jokes and wonder

## Adventure premise

A glorious mechanical book once helped six inventor cultures share observations and predict how their machines, weather and trade routes might behave. The book's brass dial has recently begun making impossibly precise, often contradictory predictions. Bridges are terrified of their own deflection, the sky city's weather vanes disagree about which way north is, an industrial conveyor loses Tuesdays, and the desert warning towers can't agree when a storm is coming. People believe the Almanac knows the future. The player discovers that it actually tracks measurements from a network of aging instruments—and its most important lost feature was the ability to say *maybe*.

The world is funny but sincere. Machines can have theatrical little personalities while real players solve practical problems through measurement and redesign. Its final act is not a boss fight; repairing the Almanac and publishing an uncertainty range is the heroic achievement. The wonder comes from **player agency, visible mechanical behavior and a world that changes because something works**.

## Tone and original style

- Reality is tactile: limestone, aged copper, wet stone, leather, fabric, bearings, gears, cables and plausible human-scale places. The sky islands and animated book are clearly fantasy, but their mechanisms still have understandable parts and tradeoffs.
- People are generous, fallible and curious. They don't grade the player's intelligence; they respond to evidence. Failure leads to a better measurement, an alternative or a new clue rather than humiliation.
- Comedy is gentle, specific and optional: the bridge apologizes, a lift asks for a pension of washers, a pigeon demands ceremonial honors, a printer compliments itself and a tiny robot receives a very small hat. Jokes may never obscure essential instructions; allow a quiet mode.
- The user never needs a proprietary asset from an inspiration game. All characters and world landmarks have original names and design identity.

## Chapter 1 — Founders Valley / The First Wrong Prediction

A bridge over a jade river gives off an anxious little bell-ringing noise. The town mill is cold, a courier pigeon arrives with an “empty” fragile crate, and a lighthouse cannot see through fog. Introduce Mira Cross (gentle bridge engineer), Toma Crank (millwright), Admiral Rivet (pompous pigeon), Luma Glass (keeper of the lighthouse) and Biscuit 7 (washer-collecting repair robot). Palette: warm limestone, blue-green copper, worked wood and lively water.

**Mechanics:** bridge load tests, rover damping, rotor yaw and game-model optics. **Visual transformations:** busy bridge traffic, bakery ovens, restored market signals, evening boats and a first page in the archive. **Comedy:** a puddle classified as an inland sea, a missing-sock museum, an extravagant pigeon salute.

## Chapter 2 — Sky Citadels / Above the Measurement Line

Pale airborne stone terraces, linen pennants and amber telescopes float among cloud banks. An elevator has retired, four wind vanes argue about a fifth direction, and a stellar compass thinks the bakery is the North Star. Elio Winch is a patient lift mechanic, Fenn Cloud a skeptical meteorologist, Astra Vey an observatory archivist, and Pebble a drone convinced it is a bird. Palette: ivory stone, storm blue canvas, amber brass.

**Mechanics:** counterweights, braking, wind vector calibration, bearings, damped rescue platforms. **Transformation:** a safe glider corridor emerges and clouds reveal an unknown island. **Comedy:** the cloud mayor campaigns on more shade, and a kite requests shared custody.

## Chapter 3 — Copperwild / The Clockwork Misunderstanding

A rainy artisan city has red iron walkways, giant brass timepieces, a café steaming beneath factory windows and a conveyor depot full of wrongly delivered parcels. Gearhart Vale is a thoughtful retired watchmaker. Pip Copper is a charming inventor of deeply unreliable office machines. Palette: dark patinated brass, warm light, reflective cobblestone and copper-red iron.

**Mechanics:** reference clocks, period drift, feedback governors, belt slip, heat-recovery simulation, visual/alarm coverage. **Transformation:** clock tower synchronizes, café and factories operate safely and goods finally arrive on the right day. **Comedy:** the printer is extremely humble about its extreme excellence; the lost-bolt department owns too many filing cabinets.

## Chapter 4 — Crystal Deep / Where Echoes Keep Records

Cold basalt, shallow underground streams, rail carts and brass lantern reflections form a geological mystery without combat or horror. Professor Echo maps caves and Doro Slate supervises safe tunnel work. A missing passage can be located by multiple echo observations. A trolley hates hills, a water gauge misreads bouncing drops, and a supposed shadow creature is only a tea kettle's reflection. Palette: glancing gold, deep mineral blue, dark wet rock.

**Mechanics:** echo triangulation with subtitles, wheel torque, level sensing, noninvasive optical reflection. **Transformation:** the hidden archive opens, worksite lamps improve, the survey museum gets a new wing. **Comedy:** an echo politely takes meeting minutes.

## Chapter 5 — Verdant Circuit / The Garden of Maybe

Ceramic greenhouses, leafy canals and old sensor masts sit among wetlands where two wise talking trees disagree about irrigation. Syl Fern cares for the gardens, while BEE-3 the mechanical pollinator repeatedly insists it is not a bee. A moss-covered wall preserves ancient maintenance patterns. Palette: rich forest green, pale ceramic, aged brass and calm sunshine.

**Mechanics:** hysteresis controllers, sensor fusion, navigation, fair water distribution, pattern recognition. **Transformation:** greenhouse shutters behave, orchids bloom and an arch of branches links the grove. **Comedy:** a rubber duck becomes a certified amateur hydrologist; the pun robot gets a real off switch.

## Chapter 6 — Ember Frontier / Forecast, Not Fate

A russet canyon and long caravan routes lead to the observatory housing the great Almanac Engine. Rex Cartwright builds rugged caravans; Nari Sands maintains storm shelters. The player fixes hill hauling, integrates accessible storm warnings, improvises machines from salvage and finally reconciles the earlier regions' independent observations. Palette: terracotta rock, ivory dust, deep indigo cloth, warm brass rings.

**Mechanics:** traction, slow-speed handling, redundant instruments, false alarm rates, calibrated uncertainty. **Transformation:** warnings become coherent, trade paths open and distant towns use an honest forecast. **Comedy:** Torque the cactus gets promoted, a race celebrates the slowest safe finish, and an improbable spoon becomes an architectural ornament.

## Main cast emotional arcs

**Mira:** She begins believing a good bridge never fails. She learns a carefully documented limitation can protect more people than a boast. **Rivet:** He begins thinking punctuality is everything and learns a slow safe delivery can be a greater victory. **Astra:** She starts revering the Almanac's old predictions and ends with the courage to publish uncertainty. **Pip:** He loves elegant machines but learns repeatable tests, rather than dramatic speeches, make one useful. **BEE-3:** It doesn't become a real bee; it finds satisfaction in being a well-designed little robot.

## Major artistic reveals

The bridge's first safe crossing; a windmill bowing to imaginary applause; a floating island visible after calibration; every clockface in Copperwild synchronizing; a sound-mapped cave corridor lighting up; a dark monster resolving into a breakfast kettle; a pollinator receiving its tiny hat; the trees forming a verdant arch; an outrageous slow-motion snail-race ceremony; and the Almanac Engine rewriting its final page with explicit uncertainty.

Each reveal is a **goal for a true runtime state**. Avoid a flat pre-rendered scene pretending to be working physics. The viewport can briefly emphasize a moment without stealing control or hiding inaccessible gameplay.

## Chapter progression, privacy and physics honesty

The 24 core chapter missions form a progressive spine; the 12 side missions never block the main route. Every mission offers at least two documented machine routes and one fail-forward alternative. Story decisions may produce varied art responses but cannot erase previous player designs or recorded measurements. The Almanac's weather predictions are **fictional game-model outputs**, not forecasts for physical safety. The learner's own hypotheses and observations stay private to their Linux account unless explicitly shared as a sanitized blueprint snapshot.


---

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


---

# Twelve designed “wow” moments — camera, gameplay and payoff beats

These are **implementation targets**, not existing Godot scenes. A wow moment is earned through direct control, invention and meaningful change. Every moment should remain readable on Explorer, skip elaborate camera moves if requested, and preserve player control.

## 01. The bridge answers back

**Setup:** Start on an early-morning bridge with mist under the boards and a brass bell mounted at the center. A cart wheel rattles, and the bridge's bell timidly taps. Mira says, “This bridge has a very large conscience.”

**Player action:** Examine the midpoint, build a braced or arched span, and rerun a cart crossing with the same load. A simple anchored meter shows bending *within the game model*.

**Payoff:** The bridge holds, the bell rings one confident note, and real NPC carts begin using the shortcut. The camera briefly catches people crossing in the distance without hijacking movement.

**Needed:** stable physics or deterministic scene test, NPC path state, bridge before/after silhouette, two named routes, save flag. **Don't fake:** require a true traversal/collision event; contact graph alone isn't enough.

## 02. A windmill bows to the audience

**Setup:** The town windmill squeaks into position whenever players approach, then turns away. Its shiny copper vane is absurdly proud. Festival bakers look anxiously at a cold oven.

**Player action:** Mount a yaw hub, measure rotor output during gust sequences, or choose a fixed low-gear rotor for the prevailing wind.

**Payoff:** The windmill begins rotating smoothly. A gust gently tilts its ornate blades as if the mill were taking a theatrical bow. Bakery chimneys animate, people gather and a subtle music layer starts. **Don't fake:** motor/gear state must drive the scene and output trace.

## 03. The world's gentlest fragile delivery

**Setup:** Admiral Rivet hands over a crate that claims to contain “absolutely nothing.” It has the loudest fragile warning label in the valley.

**Player action:** Choose wheelbase, tires, damping and route; run two passes over a cobbled road while preserving a small cargo shock budget.

**Payoff:** A secret drawing slides from the crate after safe arrival: an Almanac page tucked between two folds. Rivet salutes with both wings, briefly falls over, then pretends he planned it. **Don't fake:** record actual peak acceleration or sampled proxy from the game's simulation.

## 04. The sky reveals a fifth island

**Setup:** Above the citadels, four huge wind vanes disagree, and clouds slowly conceal a distant impossible landmark.

**Player action:** Recalibrate sensors, compare readings and safely direct an exploration glider or ferry.

**Payoff:** As the fog bank slides away, a hidden island appears where three recorded bearings predicted it would. The reveal is a view angle and world streaming transition—not a prerecorded cutscene hiding missing geometry. **Explorer:** cloud sprite layers and LOD terrain; **Ultra:** volumetric-style mist where supported, with the same collision and routes.

## 05. The lift requests a pension

**Setup:** A stranded lift in the sky has pinned a paper notice to its own doors: “Retired effective immediately.” Its cable is visibly overbalanced.

**Player action:** Arrange counterweights and enable a sensible brake; choose one safe trip with low cargo or multiple staggered trips.

**Payoff:** The carriage gently rises to the last landing and ejects a postcard saying “Wish you were here.” A relieved older mechanic smiles. **Technical:** avoid teleporting the cabin when mechanisms claim to work; test constraints, bounded force and user rescue path.

## 06. All of Copperwild strikes the same hour

**Setup:** A panoramic shot shows hundreds of decorative clocks visibly out of sync. Factory bells, delivery schedules and shop shutters conflict.

**Player action:** Record two independent reference intervals, tune the main regulator and connect a synced event line.

**Payoff:** The city's clocks align in an audible cascade. In Explorer, only a few major hands animate while background textures update; in Ultra, more distant clock fronts visibly tick. The synchronized state persists across saves. **Don't fake:** a fixed timer must be connected to measured drift logic.

## 07. The Cave of the Polite Echo

**Setup:** A dark basalt cavern has no violent enemy; instead, sound comes back with a tiny delayed “nice to meet you.” A crumbling paper map omits one chamber.

**Player action:** Position bounded pingers at three positions, inspect visual echo rings, and triangulate the chamber. Optional subtitles are enough to solve it.

**Payoff:** A safe passage lights up along the measured intersection of range bands. Hidden mineral sketches and an old recording of the Almanac's uncertainty warnings appear. **Don't fake:** the geometry and the simulated echo observations must agree within declared tolerance.

## 08. The alleged cavern monster makes tea

**Setup:** Workers refuse a reflective tunnel after seeing an enormous moving silhouette. No jump scare. An old miner refuses to claim what they haven't measured.

**Player action:** Move a lamp and examine multiple light angles until the shadow's source becomes clear.

**Payoff:** The shadow resolves into the proud outline of an ordinary tea kettle. Someone puts the kettle on a museum pedestal; the cave workers return. **Accessibility:** high-contrast ray lines and textual explanation.

## 09. BEE-3 receives the world's smallest hat

**Setup:** In a flowering greenhouse, mechanical BEE-3 is lost between bright blossom clusters. It announces, “I AM DEFINITELY NOT A BEE.”

**Player action:** Measure route waypoints, adjust the robot's navigation or place gentle marker signs. Keep wildlife safe and avoid forced real-world electronics.

**Payoff:** The night orchids open. BEE-3's little hat arrives on a cushion. It carefully places the hat on its own aerial and announces its promotion.

## 10. The two trees vote unanimously

**Setup:** On opposite sides of a ravine stand two ancient talking trees who strongly disagree about irrigation. Their animated leaf canopies face away from each other like an argument.

**Player action:** Log soil conditions and design equitable channels or a low-flow timed network. The success metric compares distribution variance, not “maximum water consumed.”

**Payoff:** Both sides green, their branches form a quiet arch and they issue a joint declaration: “LEAVES WERE MISINTERPRETED.” **World-state design:** the arch is an optional scenic shortcut, not the only route.

## 11. The slowest race in the history of racing

**Setup:** Ember Frontier's grand canyon race arena is full of flags, cheering cardboard snails and an absurdly dramatic announcer. The objective isn't speed: it's smoothness, controlled braking and safe arrival.

**Player action:** Build a slow stable rover, sample speed variance and braking, finish three checkpoints with a consistent signal.

**Payoff:** On the final line, the crowd cheers in theatrical slow motion and the winner receives a snail trophy with tiny wheels. **Fairness:** clear measurable score, no hidden reflex penalty and an adaptive route.

## 12. The Almanac says “Maybe”

**Setup:** Deep in the desert observatory, a huge device woven from brass rings, glass plates, paper strips and rotating scale indicators tries to predict next week's weather. Every gauge contradicts the last.

**Player action:** Assemble a redundant calibration rig, consult earlier chapters' saved measurements, compare independent stations and publish a forecast with an uncertainty range. A conservative “cannot yet say” route is valid if evidence remains poor.

**Payoff:** Instead of a boss explosion, the room fills with slowly shifting projected maps. The Almanac rewrites its most famous page: “Tomorrow: probably tomorrow.” Outside, wind warnings become consistent, repaired trade routes become active, and the characters from every region contribute to an original closing celebration. The player retains free roam, every build and their journal. **Technical:** all six region flags are evaluated, but missing optional side quests never block the ending; the game never claims its model predicts real weather.

## Twelve things NOT to do while producing these

Do not substitute concept-art images for a navigable Godot scene; do not play a 15-second video while calling it physics; do not remove player control for spectacle; do not demand one exact blueprint or obscure menu sequence; do not punish failed experiments as moral failure; do not clone art/audio from popular construction games; do not mark fake engine measurements as actual tests; do not call a tiny optional local model an engineering oracle; do not spill children's private saves into Team Forge; do not make Pi graphics match PC screenshots at unsustainable cost; do not use blinding/flickering effects for accessibility; do not gate progress behind secret jokes.


---

# The Impossible Almanac — 36 quest production cards
These are **authored implementation briefs**, not completed playable scenes. Each measurement target is a game-design threshold pending calibrated engine tests.

## Founders Valley — The First Wrong Prediction

### almanac.quest.001 — The Bridge That Apologized (chapter)
The village bridge has installed a polite warning bell and refuses to support loaded carts.

**Quest giver:** Mira Cross. **Learning:** Load paths, beam stiffness and evidence under consistent test mass.
**Prerequisites:** regional entry.

#### Player-facing scenes
- **Investigate:** Inspect the bent midspan and compare the unloaded and loaded survey marks. *(trusted event: site_examined / site_001)*
- **State a prediction:** Write your own prediction and a reason before testing. *(trusted event: hypothesis_saved / hypothesis_001)*
- **Build and measure:** Build a cross-braced bridge segment or reinforce the old one. *(trusted event: trial_recorded / trial_001 / midspan_deflection_m lte 0.4 m)*
- **Use the invention:** Escort a loaded supply cart across the repaired crossing. *(trusted event: world_action_verified / world_001)*

**Solution routes:** Use a timber truss with triangular supports. **or** Use a lower arch of reclaimed stone with shorter span.
**Fail-forward:** Allow a lightweight delivery on the detour and offer free material recycling; no quest lockout.
**Persistent world change:** Daily villagers and delivery carts actually resume crossing; an old shortcut opens.
**Environmental comedy:** The bridge says sorry every time the player jumps on it.
**Acceptance:** Engine event gates must be emitted by the correct game subsystem, values actually measured, reward one-time only, reload stable, UI and alternative routes playtested.

### almanac.quest.002 — The Windmill With Stage Fright (chapter)
The Festival Windmill spins beautifully until someone watches; the bakehouse is cold.

**Quest giver:** Toma Crank. **Learning:** Energy conversion, gearing and variability.
**Prerequisites:** almanac.quest.001.

#### Player-facing scenes
- **Investigate:** Examine the yaw vane, bearing temperature model and wind direction flags. *(trusted event: site_examined / site_002)*
- **State a prediction:** Write your own prediction and a reason before testing. *(trusted event: hypothesis_saved / hypothesis_002)*
- **Build and measure:** Align a rotor and transmission so the flour mill operates in varying gusts. *(trusted event: trial_recorded / trial_002 / mill_output_kw_model gte 2.5 sim-kW)*
- **Use the invention:** Deliver a working batch of festival bread to the town square. *(trusted event: world_action_verified / world_002)*

**Solution routes:** Build a yaw-controlled hub that tracks the gusts. **or** Set a low-geared fixed rotor for the prevailing wind.
**Fail-forward:** Let the player rent a hand-crank while designing; a partial bread delivery still helps.
**Persistent world change:** The baker's ovens warm and the festival music gains a percussion layer.
**Environmental comedy:** A dramatic gust makes the windmill bow to imaginary applause.
**Acceptance:** Engine event gates must be emitted by the correct game subsystem, values actually measured, reward one-time only, reload stable, UI and alternative routes playtested.

### almanac.quest.003 — The Express Delivery of Absolutely Nothing (chapter)
A courier asks you to deliver a sealed crate that is apparently empty but extremely fragile.

**Quest giver:** Admiral Rivet. **Learning:** Acceleration, impulse, damping and controlled variables.
**Prerequisites:** almanac.quest.002.

#### Player-facing scenes
- **Investigate:** Compare crate scale readings before and after a short vibration test. *(trusted event: site_examined / site_003)*
- **State a prediction:** Write your own prediction and a reason before testing. *(trusted event: hypothesis_saved / hypothesis_003)*
- **Build and measure:** Tune a sprung cargo rover for a delicate trip over cobbles and ramps. *(trusted event: trial_recorded / trial_003 / cargo_shock_index lte 18.0 game-shock)*
- **Use the invention:** Deliver the crate intact to the inventor's archive and reveal its paper blueprint. *(trusted event: world_action_verified / world_003)*

**Solution routes:** Use low-speed gearing and soft suspension. **or** Use a wide low-center chassis with shock damping.
**Fail-forward:** Provide a pedestrian handcart shortcut with a longer timed route, not a fail state.
**Persistent world change:** The archive gains the first Almanac page and a blueprint comparison table.
**Environmental comedy:** The crate contains a diagram of a box labeled THIS SIDE UP, upside down.
**Acceptance:** Engine event gates must be emitted by the correct game subsystem, values actually measured, reward one-time only, reload stable, UI and alternative routes playtested.

### almanac.quest.004 — The Lighthouse That Could Not See (chapter)
A beacon tower shines behind a wall of fog and everyone blames the bulb.

**Quest giver:** Luma Glass. **Learning:** Optics, scatter, geometry and measurement.
**Prerequisites:** almanac.quest.003.

#### Player-facing scenes
- **Investigate:** Inspect condensation, lens tilt and line-of-sight targets on nearby hills. *(trusted event: site_examined / site_004)*
- **State a prediction:** Write your own prediction and a reason before testing. *(trusted event: hypothesis_saved / hypothesis_004)*
- **Build and measure:** Build a rotating mirror or elevated low-power signal array. *(trusted event: trial_recorded / trial_004 / wayfinding_visibility_score gte 70.0 game-score)*
- **Use the invention:** Guide a night barge through the markers without a collision. *(trusted event: world_action_verified / world_004)*

**Solution routes:** Lift a modest lamp above the densest fog. **or** Route a synchronized chain of low-energy guide lights.
**Fail-forward:** Allow daytime passage using flags and a slower barge route.
**Persistent world change:** Night boats return, docks animate and the Almanac signals its next region.
**Environmental comedy:** A pompous moth petitions to become an official navigation consultant.
**Acceptance:** Engine event gates must be emitted by the correct game subsystem, values actually measured, reward one-time only, reload stable, UI and alternative routes playtested.

### almanac.quest.005 — The Great Machine Sock Mystery (side)
The workshop's automatic sorter insists it is losing left socks to an alternate dimension.

**Quest giver:** Biscuit 7. **Learning:** Classification, false positives and robust sensor placement.
**Prerequisites:** almanac.quest.001.

#### Player-facing scenes
- **Investigate:** Check the sorting chute, loose conveyor and the actual count at each bin. *(trusted event: site_examined / site_005)*
- **State a prediction:** Write your own prediction and a reason before testing. *(trusted event: hypothesis_saved / hypothesis_005)*
- **Build and measure:** Build a color-sensing sorter with a reject chute for unknown items. *(trusted event: trial_recorded / trial_005 / sorting_accuracy_pct gte 90.0 percent)*
- **Use the invention:** Return sorted laundry to the workers and expose the missing belt flap. *(trusted event: world_action_verified / world_005)*

**Solution routes:** Use a camera-color filter in a light box. **or** Use a mechanical size-and-weight separator without electronics.
**Fail-forward:** Manual sorting completes delivery while the player earns a smaller badge.
**Persistent world change:** Workers stop wearing mismatched socks; hidden object enters the workshop.
**Environmental comedy:** One sock earns a certificate of independent exploration.
**Acceptance:** Engine event gates must be emitted by the correct game subsystem, values actually measured, reward one-time only, reload stable, UI and alternative routes playtested.

### almanac.quest.006 — The Municipal Puddle (side)
A tiny puddle has been declared an inland sea by the village planning committee.

**Quest giver:** Mira Cross. **Learning:** Hydrology, gradients and environmental tradeoffs.
**Prerequisites:** almanac.quest.001.

#### Player-facing scenes
- **Investigate:** Measure the slope and compare surface runoff on three stones. *(trusted event: site_examined / site_006)*
- **State a prediction:** Write your own prediction and a reason before testing. *(trusted event: hypothesis_saved / hypothesis_006)*
- **Build and measure:** Lay a shallow drainage path or water-diverting boardwalk. *(trusted event: trial_recorded / trial_006 / puddle_depth_cm lte 3.0 cm)*
- **Use the invention:** Open the path for travelers without draining the nearby frog pond. *(trusted event: world_action_verified / world_006)*

**Solution routes:** Use permeable gravel and a small weir. **or** Build a raised walkway that avoids the water entirely.
**Fail-forward:** Frog habitat protected even if the player opts for boardwalk instead of drainage.
**Persistent world change:** The path becomes clear and the frog pond stays lively.
**Environmental comedy:** The mayor unveils an enormous MINOR NAVIGABLE WATERWAY sign.
**Acceptance:** Engine event gates must be emitted by the correct game subsystem, values actually measured, reward one-time only, reload stable, UI and alternative routes playtested.

## Sky Citadels — Above the Measurement Line

### almanac.quest.007 — The Elevator That Retired (chapter)
The cliff lift stops one platform short and publishes a retirement notice.

**Quest giver:** Elio Winch. **Learning:** Counterweights, force balance and braking.
**Prerequisites:** almanac.quest.004.

#### Player-facing scenes
- **Investigate:** Survey cable lengths and record the unloaded counterweight travel. *(trusted event: site_examined / site_007)*
- **State a prediction:** Write your own prediction and a reason before testing. *(trusted event: hypothesis_saved / hypothesis_007)*
- **Build and measure:** Rebalance the lift with counterweights and a safety-brake mechanism. *(trusted event: trial_recorded / trial_007 / lift_imbalance_pct lte 8.0 percent)*
- **Use the invention:** Move the stranded astronomer and equipment to the upper terrace safely. *(trusted event: world_action_verified / world_007)*

**Solution routes:** Add a heavier counterweight with controlled braking. **or** Reduce carriage load and use two staged trips.
**Fail-forward:** Restore a footpath with a slow climbing scaffold if mechanical lift fails.
**Persistent world change:** Visitors reach the observatory, and a floating page appears in its telescope.
**Environmental comedy:** The elevator requests a pension of three polished washers.
**Acceptance:** Engine event gates must be emitted by the correct game subsystem, values actually measured, reward one-time only, reload stable, UI and alternative routes playtested.

### almanac.quest.008 — A Weather Vane's Fifth Opinion (chapter)
Four wind stations disagree about a gust that seems to come from below.

**Quest giver:** Fenn Cloud. **Learning:** Calibration, vector sampling and uncertainty.
**Prerequisites:** almanac.quest.007.

#### Player-facing scenes
- **Investigate:** Compare vane alignment across elevations and check the instrument zero. *(trusted event: site_examined / site_008)*
- **State a prediction:** Write your own prediction and a reason before testing. *(trusted event: hypothesis_saved / hypothesis_008)*
- **Build and measure:** Build a three-axis wind rig or deploy two independent anemometer rovers. *(trusted event: trial_recorded / trial_008 / wind_vector_error_deg lte 12.0 degrees)*
- **Use the invention:** Chart a safe glider corridor through the station archipelago. *(trusted event: world_action_verified / world_008)*

**Solution routes:** Calibrate a high-mounted vane with repeated samples. **or** Fuse two sensor readings and reject a bad outlier.
**Fail-forward:** A cautious ferry route remains available when flight data is uncertain.
**Persistent world change:** A wind corridor becomes traversable and clouds reveal a hidden island.
**Environmental comedy:** A weather vane votes for the fifth direction: diagonally impressive.
**Acceptance:** Engine event gates must be emitted by the correct game subsystem, values actually measured, reward one-time only, reload stable, UI and alternative routes playtested.

### almanac.quest.009 — The Constellation That Misplaced North (chapter)
The city's famous star compass points to the bakery instead of north.

**Quest giver:** Astra Vey. **Learning:** Triangulation, rotation and reference frames.
**Prerequisites:** almanac.quest.008.

#### Player-facing scenes
- **Investigate:** Study three landmarks and compare celestial bearings in the observatory. *(trusted event: site_examined / site_009)*
- **State a prediction:** Write your own prediction and a reason before testing. *(trusted event: hypothesis_saved / hypothesis_009)*
- **Build and measure:** Rebuild a stabilized gimbal mount with reference markers. *(trusted event: trial_recorded / trial_009 / bearing_error_deg lte 4.0 degrees)*
- **Use the invention:** Publish a corrected sky map and unlock the long-distance route. *(trusted event: world_action_verified / world_009)*

**Solution routes:** Use repeatable star-angle triangulation. **or** Use surveyed land beacons for a daytime calibration.
**Fail-forward:** Both routes earn credit if evidence is recorded; no forced astronomy quiz.
**Persistent world change:** The sky map redraws and expedition gliders receive corrected waypoint lamps.
**Environmental comedy:** The defective compass insists north is wherever pastries are.
**Acceptance:** Engine event gates must be emitted by the correct game subsystem, values actually measured, reward one-time only, reload stable, UI and alternative routes playtested.

### almanac.quest.010 — Rescue in the Hanging Orchard (chapter)
An orchard basket drifts above a ravine with harvest drones stuck inside.

**Quest giver:** Pebble. **Learning:** Oscillations, damping and motion constraints.
**Prerequisites:** almanac.quest.009.

#### Player-facing scenes
- **Investigate:** Observe cable oscillations and map the drone approach windows. *(trusted event: site_examined / site_010)*
- **State a prediction:** Write your own prediction and a reason before testing. *(trusted event: hypothesis_saved / hypothesis_010)*
- **Build and measure:** Build a damped rescue trolley or stabilized lift platform. *(trusted event: trial_recorded / trial_010 / platform_swing_deg lte 7.0 degrees)*
- **Use the invention:** Return the basket to the orchard without injuring the nesting birds. *(trusted event: world_action_verified / world_010)*

**Solution routes:** Attach a tunable spring-damper to the trolley. **or** Use two counter-tensioned guy lines and a slow winch.
**Fail-forward:** The player can recover drones one by one from a safer anchor point.
**Persistent world change:** The orchard reopens, fruit carts move and another Almanac signal is recorded.
**Environmental comedy:** The drones demand hazard pay in apples.
**Acceptance:** Engine event gates must be emitted by the correct game subsystem, values actually measured, reward one-time only, reload stable, UI and alternative routes playtested.

### almanac.quest.011 — The Mayor of Clouds (side)
A fluffy cloud has won an unofficial mayoral election and demands an official address.

**Quest giver:** Fenn Cloud. **Learning:** Prediction, advection and prediction error.
**Prerequisites:** almanac.quest.007.

#### Player-facing scenes
- **Investigate:** Measure the cloud's approximate drift in two time windows. *(trusted event: site_examined / site_011)*
- **State a prediction:** Write your own prediction and a reason before testing. *(trusted event: hypothesis_saved / hypothesis_011)*
- **Build and measure:** Design a lightweight weather station and floating sign anchor. *(trusted event: trial_recorded / trial_011 / drift_prediction_error_m lte 25.0 m)*
- **Use the invention:** Place the honorary sign where the cloud will be observed, not where it was. *(trusted event: world_action_verified / world_011)*

**Solution routes:** Use wind measurements and extrapolation. **or** Use a tethered balloon for direct observation.
**Fail-forward:** If prediction misses, the sign stays as a charming sky landmark anyway.
**Persistent world change:** An optional weather station and cloud-shaped emblem appear.
**Environmental comedy:** The cloud's campaign promises include more shade and fewer spreadsheets.
**Acceptance:** Engine event gates must be emitted by the correct game subsystem, values actually measured, reward one-time only, reload stable, UI and alternative routes playtested.

### almanac.quest.012 — The World's Most Diplomatic Kite (side)
Two guilds claim the same kite; it is currently stuck between their islands.

**Quest giver:** Elio Winch. **Learning:** Tension, compromise and fair optimization.
**Prerequisites:** almanac.quest.007.

#### Player-facing scenes
- **Investigate:** Inspect line tension from both anchor points. *(trusted event: site_examined / site_012)*
- **State a prediction:** Write your own prediction and a reason before testing. *(trusted event: hypothesis_saved / hypothesis_012)*
- **Build and measure:** Build a detachable bridle or neutral winch retrieval system. *(trusted event: trial_recorded / trial_012 / tether_peak_force_model lte 180.0 game-N)*
- **Use the invention:** Return the kite to a shared festival mast instead of choosing a side. *(trusted event: world_action_verified / world_012)*

**Solution routes:** Use a balanced pulley on the central spar. **or** Use a remote glider with low-tension retrieval.
**Fail-forward:** Both guilds keep a shared copy of the decorative blueprint.
**Persistent world change:** A two-color kite joins the sky festival decorations.
**Environmental comedy:** The kite files a petition for joint custody of itself.
**Acceptance:** Engine event gates must be emitted by the correct game subsystem, values actually measured, reward one-time only, reload stable, UI and alternative routes playtested.

## Copperwild — The Clockwork Misunderstanding

### almanac.quest.013 — The Clockwork Shift Change (chapter)
Every clock in the factory agrees it is late; the shift workers disagree.

**Quest giver:** Gearhart Vale. **Learning:** Periodicity, calibration and tolerances.
**Prerequisites:** almanac.quest.010.

#### Player-facing scenes
- **Investigate:** Compare a pendulum period with two independently marked reference intervals. *(trusted event: site_examined / site_013)*
- **State a prediction:** Write your own prediction and a reason before testing. *(trusted event: hypothesis_saved / hypothesis_013)*
- **Build and measure:** Build a regulated escapement or digital reference oscillator. *(trusted event: trial_recorded / trial_013 / time_drift_s_per_hour lte 8.0 s/hour)*
- **Use the invention:** Synchronize the foundry bell and preserve safe shift changes. *(trusted event: world_action_verified / world_013)*

**Solution routes:** Tune pendulum length and reduce friction. **or** Use an electronic oscillator with battery backup.
**Fail-forward:** A manual whistle schedule keeps workers safe until calibration is finished.
**Persistent world change:** The central clock tower ticks properly and the market shifts on time.
**Environmental comedy:** A clock declares Tuesday to be a rounding error.
**Acceptance:** Engine event gates must be emitted by the correct game subsystem, values actually measured, reward one-time only, reload stable, UI and alternative routes playtested.

### almanac.quest.014 — The Coffee-Powered Workshop (chapter)
The city's espresso boiler has hijacked the steam plant in an emergency.

**Quest giver:** Pip Copper. **Learning:** Heat recovery, efficiency and prioritization.
**Prerequisites:** almanac.quest.013.

#### Player-facing scenes
- **Investigate:** Inspect pressure indicators and compare two legitimate steam loads in the game simulation. *(trusted event: site_examined / site_014)*
- **State a prediction:** Write your own prediction and a reason before testing. *(trusted event: hypothesis_saved / hypothesis_014)*
- **Build and measure:** Build a safe game-scale heat-exchanger loop and load-priority valve. *(trusted event: trial_recorded / trial_014 / waste_heat_recovered_pct gte 30.0 percent)*
- **Use the invention:** Supply power to the morning machine line without stopping the café. *(trusted event: world_action_verified / world_014)*

**Solution routes:** Recover waste heat into the mill's water loop. **or** Shift noncritical factory loads to stored energy.
**Fail-forward:** Allow a manual morning production shift with no unsafe pressure experiment.
**Persistent world change:** The café and workshop lights illuminate together.
**Environmental comedy:** Coffee orders are displayed in units of mechanical torque.
**Acceptance:** Engine event gates must be emitted by the correct game subsystem, values actually measured, reward one-time only, reload stable, UI and alternative routes playtested.

### almanac.quest.015 — The Conveyor That Ate Tuesdays (chapter)
Conveyor parcels arrive yesterday or never; the sorting computer blames time travel.

**Quest giver:** Pip Copper. **Learning:** Feedback, slip, reliability and sensor validation.
**Prerequisites:** almanac.quest.014.

#### Player-facing scenes
- **Investigate:** Inspect speed sensor pulses and loose drive-belt slip. *(trusted event: site_examined / site_015)*
- **State a prediction:** Write your own prediction and a reason before testing. *(trusted event: hypothesis_saved / hypothesis_015)*
- **Build and measure:** Build a closed-loop belt governor and jam detector. *(trusted event: trial_recorded / trial_015 / package_miss_rate_pct lte 5.0 percent)*
- **Use the invention:** Route the archive packages through the restored depot. *(trusted event: world_action_verified / world_015)*

**Solution routes:** Add encoder feedback and adaptive torque. **or** Reduce belt speed and add a mechanical slipping clutch.
**Fail-forward:** Workers can complete a slow hand-sort and still advance the narrative.
**Persistent world change:** Deliveries resume, the town clock gains missing pages and a secret route unlocks.
**Environmental comedy:** The machine's error log contains only the sentence IT WAS TUESDAY.
**Acceptance:** Engine event gates must be emitted by the correct game subsystem, values actually measured, reward one-time only, reload stable, UI and alternative routes playtested.

### almanac.quest.016 — A Bell for the Forgotten Foundry (chapter)
An old foundry's warning bell rings too softly to be heard over the machinery.

**Quest giver:** Gearhart Vale. **Learning:** Resonance, accessible warnings and coverage.
**Prerequisites:** almanac.quest.015.

#### Player-facing scenes
- **Investigate:** Map sound levels at three game-world listening stations. *(trusted event: site_examined / site_016)*
- **State a prediction:** Write your own prediction and a reason before testing. *(trusted event: hypothesis_saved / hypothesis_016)*
- **Build and measure:** Build a resonant striker, mechanical bell crank or visual alarm array. *(trusted event: trial_recorded / trial_016 / warning_coverage_pct gte 95.0 percent)*
- **Use the invention:** Run a safe evacuation drill without forcing exposure to loud audio. *(trusted event: world_action_verified / world_016)*

**Solution routes:** Amplify mechanical impulse with a tuned striker. **or** Distribute visible light signals rather than make a louder bell.
**Fail-forward:** Accessibility routes get full credit; no audio-only mandatory solution.
**Persistent world change:** The foundry safely reopens and workers acknowledge the new alert system.
**Environmental comedy:** The bell is labeled DO NOT RING WITHOUT REASONABLE DRAMA.
**Acceptance:** Engine event gates must be emitted by the correct game subsystem, values actually measured, reward one-time only, reload stable, UI and alternative routes playtested.

### almanac.quest.017 — The Printer With an Opinion (side)
A label printer refuses to print anything except elaborate compliments about itself.

**Quest giver:** Pip Copper. **Learning:** Tolerance, alignment and accessibility.
**Prerequisites:** almanac.quest.013.

#### Player-facing scenes
- **Investigate:** Compare two bar-code test sheets and verify scanner tolerance. *(trusted event: site_examined / site_017)*
- **State a prediction:** Write your own prediction and a reason before testing. *(trusted event: hypothesis_saved / hypothesis_017)*
- **Build and measure:** Build a paper guide and align the printhead with a calibration jig. *(trusted event: trial_recorded / trial_017 / label_readability_pct gte 95.0 percent)*
- **Use the invention:** Ship correctly labeled crates to the station. *(trusted event: world_action_verified / world_017)*

**Solution routes:** Use a self-centering roller and optical check. **or** Install a mechanical stop and wider high-contrast print.
**Fail-forward:** A hand-written inventory list is a slower valid workaround.
**Persistent world change:** Crates gain legible labels and a secret printer dialogue option appears.
**Environmental comedy:** The printer's finest achievement is a label reading EXCEPTIONALLY HUMBLE PRINTER.
**Acceptance:** Engine event gates must be emitted by the correct game subsystem, values actually measured, reward one-time only, reload stable, UI and alternative routes playtested.

### almanac.quest.018 — The Department of Missing Nuts (side)
The municipal department for missing bolts employs fourteen filing cabinets and no magnets.

**Quest giver:** Gearhart Vale. **Learning:** Magnetic materials, classification and auditing.
**Prerequisites:** almanac.quest.013.

#### Player-facing scenes
- **Investigate:** Investigate which ferrous parts were actually lost versus miscounted. *(trusted event: site_examined / site_018)*
- **State a prediction:** Write your own prediction and a reason before testing. *(trusted event: hypothesis_saved / hypothesis_018)*
- **Build and measure:** Design a safe magnetic retrieval cart and inventory tally. *(trusted event: trial_recorded / trial_018 / recovered_part_pct gte 85.0 percent)*
- **Use the invention:** Return the missing fittings and publish a corrected inventory. *(trusted event: world_action_verified / world_018)*

**Solution routes:** Use a shielded magnetic cart for ferrous bolts. **or** Use trays and visual counting for nonmagnetic parts.
**Fail-forward:** A manual audit can complete the quest without magnetic machinery.
**Persistent world change:** The department replaces its cabinets with a useful small workshop.
**Environmental comedy:** The final filing cabinet contains a single paperclip and a thank-you note.
**Acceptance:** Engine event gates must be emitted by the correct game subsystem, values actually measured, reward one-time only, reload stable, UI and alternative routes playtested.

## Crystal Deep — Where Echoes Keep Records

### almanac.quest.019 — Echoes Have Addresses (chapter)
Cave maps show a corridor that appears only after a very particular echo.

**Quest giver:** Professor Echo. **Learning:** Time-of-flight, triangulation and error bounds.
**Prerequisites:** almanac.quest.016.

#### Player-facing scenes
- **Investigate:** Take time-of-flight observations from multiple safe fixed stations. *(trusted event: site_examined / site_019)*
- **State a prediction:** Write your own prediction and a reason before testing. *(trusted event: hypothesis_saved / hypothesis_019)*
- **Build and measure:** Arrange controlled acoustic reflectors to triangulate the hidden chamber. *(trusted event: trial_recorded / trial_019 / echo_location_error_m lte 2.5 m)*
- **Use the invention:** Open an illuminated survey path without disturbing fragile crystals. *(trusted event: world_action_verified / world_019)*

**Solution routes:** Use three timed echo sources and triangulation. **or** Use a moving source and a stable reflector reference.
**Fail-forward:** The cave guide can reveal a slower accessible walkaround.
**Persistent world change:** The hidden archive of geological sketches opens.
**Environmental comedy:** A cave echo begins replying with polite meeting minutes.
**Acceptance:** Engine event gates must be emitted by the correct game subsystem, values actually measured, reward one-time only, reload stable, UI and alternative routes playtested.

### almanac.quest.020 — The Underground Train That Hated Hills (chapter)
A mine trolley pulls beautifully downhill and refuses a tiny rise.

**Quest giver:** Doro Slate. **Learning:** Gravity, torque, traction and counterweight design.
**Prerequisites:** almanac.quest.019.

#### Player-facing scenes
- **Investigate:** Map incline, wheel mass and trailer load before selecting a solution. *(trusted event: site_examined / site_020)*
- **State a prediction:** Write your own prediction and a reason before testing. *(trusted event: hypothesis_saved / hypothesis_020)*
- **Build and measure:** Build a counterbalanced haulage trolley or improved low-speed drive. *(trusted event: trial_recorded / trial_020 / grade_climb_percent gte 10.0 percent)*
- **Use the invention:** Deliver emergency lantern parts to the next tunnel station. *(trusted event: world_action_verified / world_020)*

**Solution routes:** Reduce payload per trip with high-torque gearing. **or** Use a fixed winch or counterweight with a secured line.
**Fail-forward:** The guide offers a walkable supply route for small loads.
**Persistent world change:** The subterranean rail resumes and safer lamps illuminate the tunnel.
**Environmental comedy:** The trolley has framed the phrase GOING DOWNHILL IS A PERSONALITY.
**Acceptance:** Engine event gates must be emitted by the correct game subsystem, values actually measured, reward one-time only, reload stable, UI and alternative routes playtested.

### almanac.quest.021 — The Sleepy Aquifer (chapter)
The aquifer's water level changes every time the gauge's owner falls asleep.

**Quest giver:** Doro Slate. **Learning:** Sensor noise, sampling and uncertainty.
**Prerequisites:** almanac.quest.020.

#### Player-facing scenes
- **Investigate:** Compare float-gauge readings with a second independent sensor. *(trusted event: site_examined / site_021)*
- **State a prediction:** Write your own prediction and a reason before testing. *(trusted event: hypothesis_saved / hypothesis_021)*
- **Build and measure:** Build a slow-flow sampling rig or redundant level instrument. *(trusted event: trial_recorded / trial_021 / water_level_error_cm lte 4.0 cm)*
- **Use the invention:** Set a conservative overflow marker for the village canal. *(trusted event: world_action_verified / world_021)*

**Solution routes:** Use a float gauge with debounce and mechanical filter. **or** Use two different sensors and fuse results.
**Fail-forward:** The quest accepts cautious warnings when measurements disagree.
**Persistent world change:** Canal markers gain correct levels and a seasonal field-guide exhibit.
**Environmental comedy:** The gauge is officially promoted from Maybe to Probably.
**Acceptance:** Engine event gates must be emitted by the correct game subsystem, values actually measured, reward one-time only, reload stable, UI and alternative routes playtested.

### almanac.quest.022 — The Shadow That Was a Mirror (chapter)
Miners insist something moves in the cavern at night; the only witness is a lantern.

**Quest giver:** Professor Echo. **Learning:** Reflection, observation and avoiding premature conclusions.
**Prerequisites:** almanac.quest.021.

#### Player-facing scenes
- **Investigate:** Recreate the sightings and map mirrored sight lines without frightening wildlife. *(trusted event: site_examined / site_022)*
- **State a prediction:** Write your own prediction and a reason before testing. *(trusted event: hypothesis_saved / hypothesis_022)*
- **Build and measure:** Build a safe adjustable mirror and diffuse lamp inspection rig. *(trusted event: trial_recorded / trial_022 / reflection_path_error_deg lte 6.0 degrees)*
- **Use the invention:** Explain the phenomenon to the miners and install noninvasive lighting. *(trusted event: world_action_verified / world_022)*

**Solution routes:** Re-aim the existing lamp and test sight lines. **or** Add frosted diffusers and compare reflected intensity.
**Fail-forward:** A local guide can show the reflection by a daytime walk.
**Persistent world change:** Miners reopen the passage and a hidden playful wall drawing is revealed.
**Environmental comedy:** The supposed monster is an unusually heroic silhouette of a tea kettle.
**Acceptance:** Engine event gates must be emitted by the correct game subsystem, values actually measured, reward one-time only, reload stable, UI and alternative routes playtested.

### almanac.quest.023 — The Drip Count Detective (side)
An underground meter claims there were 400 raindrops in five seconds on a perfectly dry day.

**Quest giver:** Professor Echo. **Learning:** Signal processing, bounce, precision and false positives.
**Prerequisites:** almanac.quest.019.

#### Player-facing scenes
- **Investigate:** Watch a time window and distinguish real drips from rebound echoes. *(trusted event: site_examined / site_023)*
- **State a prediction:** Write your own prediction and a reason before testing. *(trusted event: hypothesis_saved / hypothesis_023)*
- **Build and measure:** Build a debounced drop counter with a reference reservoir. *(trusted event: trial_recorded / trial_023 / false_count_pct lte 4.0 percent)*
- **Use the invention:** Post a more honest rainfall tally in the cave museum. *(trusted event: world_action_verified / world_023)*

**Solution routes:** Use a mechanical baffle plus event debounce. **or** Use paired sound and optical detectors.
**Fail-forward:** Manual observation in a controlled interval counts as a valid solution.
**Persistent world change:** Museum displays an uncertainty range and a note about mistakes.
**Environmental comedy:** The old display is lovingly renamed Extremely Enthusiastic Rain.
**Acceptance:** Engine event gates must be emitted by the correct game subsystem, values actually measured, reward one-time only, reload stable, UI and alternative routes playtested.

### almanac.quest.024 — The Choir of Stalactites (side)
The cave produces a melody when wind passes through hollow stone pipes.

**Quest giver:** Doro Slate. **Learning:** Frequency, resonance and conservation.
**Prerequisites:** almanac.quest.019.

#### Player-facing scenes
- **Investigate:** Record pitch changes from fixed safe listening spots. *(trusted event: site_examined / site_024)*
- **State a prediction:** Write your own prediction and a reason before testing. *(trusted event: hypothesis_saved / hypothesis_024)*
- **Build and measure:** Construct a harmless adjustable resonance demonstrator separate from natural formations. *(trusted event: trial_recorded / trial_024 / pitch_match_error_hz lte 8.0 Hz)*
- **Use the invention:** Play a three-note original public-domain-free musical motif for visitors. *(trusted event: world_action_verified / world_024)*

**Solution routes:** Adjust the length of an artificial resonating tube. **or** Use tensioned strings to match the three target pitches.
**Fail-forward:** An accessible visual wavelength display provides the same scientific answer.
**Persistent world change:** A quiet educational sound gallery opens with a volume limiter.
**Environmental comedy:** The guide requests that no one attempt an encore from the ceiling.
**Acceptance:** Engine event gates must be emitted by the correct game subsystem, values actually measured, reward one-time only, reload stable, UI and alternative routes playtested.

## Verdant Circuit — The Garden of Maybe

### almanac.quest.025 — The Garden That Learned to Listen (chapter)
The greenhouse closes its shutters at noon because it thinks the sun is a storm.

**Quest giver:** Syl Fern. **Learning:** Feedback, sensor hysteresis and false alarms.
**Prerequisites:** almanac.quest.022.

#### Player-facing scenes
- **Investigate:** Log the light sensor and moisture sensor independently over simulated daylight. *(trusted event: site_examined / site_025)*
- **State a prediction:** Write your own prediction and a reason before testing. *(trusted event: hypothesis_saved / hypothesis_025)*
- **Build and measure:** Design a feedback controller with hysteresis and a manual override. *(trusted event: trial_recorded / trial_025 / shutter_error_rate_pct lte 8.0 percent)*
- **Use the invention:** Restore appropriate light to seedlings for a full simulated cycle. *(trusted event: world_action_verified / world_025)*

**Solution routes:** Use a threshold-and-hysteresis controller. **or** Use a moving-average sensor with a fault fallback.
**Fail-forward:** The caretaker can manually operate shutters until control is calibrated.
**Persistent world change:** Seedlings bloom and the garden opens a shaded route.
**Environmental comedy:** The greenhouse has written SUN SUSPICIOUS in its gardening diary.
**Acceptance:** Engine event gates must be emitted by the correct game subsystem, values actually measured, reward one-time only, reload stable, UI and alternative routes playtested.

### almanac.quest.026 — The Midnight Pollinator (chapter)
The night orchid blooms but its mechanical pollinator visits the wrong flowers.

**Quest giver:** BEE-3. **Learning:** Robotics, route planning and ecological tradeoffs.
**Prerequisites:** almanac.quest.025.

#### Player-facing scenes
- **Investigate:** Observe the route and identify the temperature-triggered blooming window. *(trusted event: site_examined / site_026)*
- **State a prediction:** Write your own prediction and a reason before testing. *(trusted event: hypothesis_saved / hypothesis_026)*
- **Build and measure:** Build a low-light navigation robot that avoids real creatures. *(trusted event: trial_recorded / trial_026 / pollination_route_accuracy_pct gte 92.0 percent)*
- **Use the invention:** Complete a respectful pollination run without disturbing sleeping birds. *(trusted event: world_action_verified / world_026)*

**Solution routes:** Use passive markers and low-power navigation. **or** Use accurate odometry and a short measured path.
**Fail-forward:** Caretaker-assisted hand pollination completes the story equally well.
**Persistent world change:** Night orchids bloom, attracting imaginary luminous insects in the game.
**Environmental comedy:** The mechanical bee refuses to work without a very small hat.
**Acceptance:** Engine event gates must be emitted by the correct game subsystem, values actually measured, reward one-time only, reload stable, UI and alternative routes playtested.

### almanac.quest.027 — The Trees Debate Everything (chapter)
Two ancient talking trees disagree about which side of the grove needs irrigation.

**Quest giver:** Syl Fern. **Learning:** Distribution, resource fairness and experimental design.
**Prerequisites:** almanac.quest.026.

#### Player-facing scenes
- **Investigate:** Record soil conditions across two slope faces with independent samples. *(trusted event: site_examined / site_027)*
- **State a prediction:** Write your own prediction and a reason before testing. *(trusted event: hypothesis_saved / hypothesis_027)*
- **Build and measure:** Build a water-sharing gravity channel or timed drip network. *(trusted event: trial_recorded / trial_027 / water_distribution_variance_pct lte 12.0 percent)*
- **Use the invention:** Water both sides fairly and invite the trees to inspect the measurements. *(trusted event: world_action_verified / world_027)*

**Solution routes:** Use linked shallow channels and equal reservoirs. **or** Use timed low-flow emitters with feedback.
**Fail-forward:** Rainwater collection offers a low-cost seasonal solution.
**Persistent world change:** Both grove paths reopen and the trees stop interrupting birds.
**Environmental comedy:** The trees issue a joint statement: LEAVES WERE MISINTERPRETED.
**Acceptance:** Engine event gates must be emitted by the correct game subsystem, values actually measured, reward one-time only, reload stable, UI and alternative routes playtested.

### almanac.quest.028 — The Moss Archive (chapter)
Living moss patterns on a stone wall seem to encode an old maintenance schedule.

**Quest giver:** BEE-3. **Learning:** Pattern recognition, data provenance and preservation.
**Prerequisites:** almanac.quest.027.

#### Player-facing scenes
- **Investigate:** Record pattern changes across light and humidity conditions. *(trusted event: site_examined / site_028)*
- **State a prediction:** Write your own prediction and a reason before testing. *(trusted event: hypothesis_saved / hypothesis_028)*
- **Build and measure:** Build a noninvasive time-lapse station that respects the habitat. *(trusted event: trial_recorded / trial_028 / pattern_classification_pct gte 88.0 percent)*
- **Use the invention:** Decode the maintenance route and preserve the moss wall intact. *(trusted event: world_action_verified / world_028)*

**Solution routes:** Use scheduled photos with a reference marker. **or** Use humidity readings plus manual sketch comparisons.
**Fail-forward:** Optional textual clue ledger allows players avoiding photography to proceed.
**Persistent world change:** The oldest Almanac maintenance map becomes available.
**Environmental comedy:** A moss sample is labeled SENIOR LIBRARIAN, NO QUESTIONS.
**Acceptance:** Engine event gates must be emitted by the correct game subsystem, values actually measured, reward one-time only, reload stable, UI and alternative routes playtested.

### almanac.quest.029 — Botany's Worst Puns (side)
A gardening automaton tells puns so bad the compost turns over itself.

**Quest giver:** Syl Fern. **Learning:** Human-centered controls, autonomy and debounce.
**Prerequisites:** almanac.quest.025.

#### Player-facing scenes
- **Investigate:** Observe the timing and frequency of pun events and their trigger sensor. *(trusted event: site_examined / site_029)*
- **State a prediction:** Write your own prediction and a reason before testing. *(trusted event: hypothesis_saved / hypothesis_029)*
- **Build and measure:** Rewire the automaton's visitor-trigger logic without silencing it entirely. *(trusted event: trial_recorded / trial_029 / false_trigger_pct lte 6.0 percent)*
- **Use the invention:** Restore a polite optional joke button that visitors can press. *(trusted event: world_action_verified / world_029)*

**Solution routes:** Build a clear manual interrupt switch. **or** Use a short cooldown and proximity detector.
**Fail-forward:** Opt-out from jokes is a complete valid player choice.
**Persistent world change:** An optional PUNS ON/OFF setting appears in the greenhouse.
**Environmental comedy:** The automaton claims it is outstanding in its field.
**Acceptance:** Engine event gates must be emitted by the correct game subsystem, values actually measured, reward one-time only, reload stable, UI and alternative routes playtested.

### almanac.quest.030 — The Rubber Duck Watershed (side)
A festival duck has escaped the fountain and is mapping the irrigation channels.

**Quest giver:** BEE-3. **Learning:** Fluid flow, travel-time observation and stewardship.
**Prerequisites:** almanac.quest.025.

#### Player-facing scenes
- **Investigate:** Trace a harmless floating marker through the wetland network. *(trusted event: site_examined / site_030)*
- **State a prediction:** Write your own prediction and a reason before testing. *(trusted event: hypothesis_saved / hypothesis_030)*
- **Build and measure:** Construct a simple flow diverter and biodegradable checkpoint flags. *(trusted event: trial_recorded / trial_030 / marker_arrival_error_s lte 12.0 s)*
- **Use the invention:** Return the duck to the festival pond without blocking wildlife. *(trusted event: world_action_verified / world_030)*

**Solution routes:** Use floating markers to calibrate surface speed. **or** Use fixed markers and timed observations from the banks.
**Fail-forward:** The duck can be collected on foot for a less technical outcome.
**Persistent world change:** Wetland water routing becomes legible on the player map.
**Environmental comedy:** A tiny life jacket reads CERTIFIED AMATEUR HYDROLOGIST.
**Acceptance:** Engine event gates must be emitted by the correct game subsystem, values actually measured, reward one-time only, reload stable, UI and alternative routes playtested.

## Ember Frontier — Forecast, Not Fate

### almanac.quest.031 — The Road That Runs Uphill (chapter)
A gravity-sled caravan reaches the canyon and insists the up-ramp is a personal insult.

**Quest giver:** Rex Cartwright. **Learning:** Grade, traction and conservative engineering.
**Prerequisites:** almanac.quest.028.

#### Player-facing scenes
- **Investigate:** Survey grade, cargo distribution and wheel slip on two short test ramps. *(trusted event: site_examined / site_031)*
- **State a prediction:** Write your own prediction and a reason before testing. *(trusted event: hypothesis_saved / hypothesis_031)*
- **Build and measure:** Build a low-geared traction hauler or a fixed anchor winch. *(trusted event: trial_recorded / trial_031 / incline_completion_pct gte 100.0 percent)*
- **Use the invention:** Carry medicine and supplies up the route with the load intact. *(trusted event: world_action_verified / world_031)*

**Solution routes:** Tune a wide-tire hauler for slow grade climbing. **or** Build a secured stationary winch to move the cargo.
**Fail-forward:** Split loads and take the switchback trail with local assistance.
**Persistent world change:** The road gains regular caravan traffic and the desert trade route opens.
**Environmental comedy:** The sled's complaint form has one field: UP.
**Acceptance:** Engine event gates must be emitted by the correct game subsystem, values actually measured, reward one-time only, reload stable, UI and alternative routes playtested.

### almanac.quest.032 — The Sandstorm Symphony (chapter)
The desert's warning towers all play different storm notes and cause confusion.

**Quest giver:** Nari Sands. **Learning:** Environmental sensing, latency and accessible alerts.
**Prerequisites:** almanac.quest.031.

#### Player-facing scenes
- **Investigate:** Compare wind readings and sound/flash delay from safe shelter. *(trusted event: site_examined / site_032)*
- **State a prediction:** Write your own prediction and a reason before testing. *(trusted event: hypothesis_saved / hypothesis_032)*
- **Build and measure:** Build a shared low-power warning network with visual indicators. *(trusted event: trial_recorded / trial_032 / storm_warning_lead_s gte 30.0 s)*
- **Use the invention:** Guide travelers to sheltered stations before the simulated gust arrives. *(trusted event: world_action_verified / world_032)*

**Solution routes:** Use short-range relay beacons and sensor fusion. **or** Use a mechanical wind flag with visible lantern code.
**Fail-forward:** Shelter is available without chasing any storm for optional players.
**Persistent world change:** Warning towers synchronize and travelers gather safely.
**Environmental comedy:** The old towers' notes form an accidental terrible love song.
**Acceptance:** Engine event gates must be emitted by the correct game subsystem, values actually measured, reward one-time only, reload stable, UI and alternative routes playtested.

### almanac.quest.033 — The Caravan of Unlikely Parts (chapter)
A merchant arrives with a wheel, a telescope, six spoons and a surprisingly confident blueprint.

**Quest giver:** Rex Cartwright. **Learning:** Constraints, prototyping and appropriate reuse.
**Prerequisites:** almanac.quest.032.

#### Player-facing scenes
- **Investigate:** Inspect each item's actual mechanical role and test compatibility. *(trusted event: site_examined / site_033)*
- **State a prediction:** Write your own prediction and a reason before testing. *(trusted event: hypothesis_saved / hypothesis_033)*
- **Build and measure:** Build an improvised machine from a limited salvage inventory. *(trusted event: trial_recorded / trial_033 / cargo_delivered_kg gte 40.0 kg)*
- **Use the invention:** Deliver a supply bundle to the border workshop. *(trusted event: world_action_verified / world_033)*

**Solution routes:** Construct a simple low-geared cart from salvage. **or** Build a careful hand-powered pulley sled.
**Fail-forward:** The trader lends a serviceable cart after a thoughtful failed attempt.
**Persistent world change:** The salvage fair begins and new original recipe blueprints appear.
**Environmental comedy:** One spoon is officially classified as structural optimism.
**Acceptance:** Engine event gates must be emitted by the correct game subsystem, values actually measured, reward one-time only, reload stable, UI and alternative routes playtested.

### almanac.quest.034 — The Almanac Engine (chapter)
The famous book has predicted contradictory weather; the source is a failing calibration loom.

**Quest giver:** Astra Vey. **Learning:** Metrology, uncertainty, evidence and responsible prediction.
**Prerequisites:** almanac.quest.033.

#### Player-facing scenes
- **Investigate:** Compare forecasts with independent sensors across all six regions. *(trusted event: site_examined / site_034)*
- **State a prediction:** Write your own prediction and a reason before testing. *(trusted event: hypothesis_saved / hypothesis_034)*
- **Build and measure:** Build a redundant calibration rig and an honest uncertainty display. *(trusted event: trial_recorded / trial_034 / forecast_calibration_error_pct lte 10.0 percent)*
- **Use the invention:** Publish corrected predictions with ranges and preserve the original pages as history. *(trusted event: world_action_verified / world_034)*

**Solution routes:** Use a multi-sensor consensus rig and reject outliers. **or** Calibrate one trustworthy instrument at a time and publish conservative bounds.
**Fail-forward:** If the model remains uncertain, a transparent manual warning still wins.
**Persistent world change:** The world reacts: travel signs update, towns coordinate and players see uncertainty rather than prophecy.
**Environmental comedy:** The final page reads TOMORROW: PROBABLY TOMORROW, CONFIDENCE 99%.
**Acceptance:** Engine event gates must be emitted by the correct game subsystem, values actually measured, reward one-time only, reload stable, UI and alternative routes playtested.

### almanac.quest.035 — A Cactus Named Torque (side)
A cactus has been fitted with a tiny brass gear and insists it is an engineer.

**Quest giver:** Nari Sands. **Learning:** Solar angles, conservation and thoughtful humor.
**Prerequisites:** almanac.quest.031.

#### Player-facing scenes
- **Investigate:** Observe how the makeshift wind spinner affects its shadow and moisture. *(trusted event: site_examined / site_035)*
- **State a prediction:** Write your own prediction and a reason before testing. *(trusted event: hypothesis_saved / hypothesis_035)*
- **Build and measure:** Create a noninvasive shade vane nearby, leaving the cactus untouched. *(trusted event: trial_recorded / trial_035 / shade_window_error_min lte 15.0 min)*
- **Use the invention:** Protect a delicate dune flower during afternoon sun. *(trusted event: world_action_verified / world_035)*

**Solution routes:** Build a small passive shadow-screen. **or** Build a timed folding shade with a visible manual override.
**Fail-forward:** Careful hand-placed shade cloth always remains valid.
**Persistent world change:** The flower blooms and the cactus receives an honorary guild pin.
**Environmental comedy:** Torque the cactus keeps asking for a promotion to senior prickly consultant.
**Acceptance:** Engine event gates must be emitted by the correct game subsystem, values actually measured, reward one-time only, reload stable, UI and alternative routes playtested.

### almanac.quest.036 — The World's Slowest Race (side)
The racetrack manager announces the championship will be won by the last safe arrival.

**Quest giver:** Rex Cartwright. **Learning:** Control, stability, precision and multiple definitions of success.
**Prerequisites:** almanac.quest.031.

#### Player-facing scenes
- **Investigate:** Inspect course hazards and understand the strange rules without exploiting timer bugs. *(trusted event: site_examined / site_036)*
- **State a prediction:** Write your own prediction and a reason before testing. *(trusted event: hypothesis_saved / hypothesis_036)*
- **Build and measure:** Design a slow stable rover with speed regulation and good braking. *(trusted event: trial_recorded / trial_036 / smooth_run_score gte 85.0 game-score)*
- **Use the invention:** Finish all three control stations safely without stopping the clock. *(trusted event: world_action_verified / world_036)*

**Solution routes:** Use low gearing and precise throttle control. **or** Use a stability-first chassis with gentle automatic braking.
**Fail-forward:** A walking pace adaptive route is available for accessibility.
**Persistent world change:** A ridiculous snail-shaped trophy appears on the podium.
**Environmental comedy:** The winning crowd cheers in slow motion for no technical reason.
**Acceptance:** Engine event gates must be emitted by the correct game subsystem, values actually measured, reward one-time only, reload stable, UI and alternative routes playtested.



---

# Expansion machine/part specifications
**Proposals only.** Distances and masses in SI, but functionality must be proven in engine. No real-world safety certification.

## almanac.part.01: Calibration Tripod
Type `sensor`, material resource `alloy`, mass 3.8 kg, dimensions [0.6, 1.1, 0.6] m, socket family `stud`.
Holds three independent sensor fixtures on a fixed surveyed baseline.
**Test limitation:** No precision claim without real calibration.
**Small joke:** Has a folding foot labeled MOSTLY LEVEL.

## almanac.part.02: Angle Surveyor
Type `sensor`, material resource `copper`, mass 1.4 kg, dimensions [0.4, 0.4, 0.4] m, socket family `electric_low`.
Reads the rotation of a placed reference arm in game degrees.
**Test limitation:** Not a real optical instrument.
**Small joke:** Its factory sticker says ASK AGAIN LATER.

## almanac.part.03: Acoustic Reflector
Type `acoustic`, material resource `alloy`, mass 12.0 kg, dimensions [1.4, 1.8, 0.2] m, socket family `stud`.
Reorients simulated echo rays without blasting loud sound.
**Test limitation:** Simplified time-of-flight model only.
**Small joke:** Plays a tiny polite boing if hit.

## almanac.part.04: Echo Pinger
Type `acoustic`, material resource `copper`, mass 2.3 kg, dimensions [0.3, 0.4, 0.3] m, socket family `electric_low`.
Emits bounded game echo pulses for triangulation puzzles.
**Test limitation:** No real ultrasonic sensor advice.
**Small joke:** Has a mute button shaped like a whisper.

## almanac.part.05: Counterweight Basket
Type `motion`, material resource `stone`, mass 45.0 kg, dimensions [0.8, 1.0, 0.8] m, socket family `rope`.
Accepts controllable cargo mass in the game lift solver.
**Test limitation:** Requires attachment and failure-safe physics verification.
**Small joke:** Stamped HANDLE WITH GRAVITY.

## almanac.part.06: Friction Clutch
Type `motion`, material resource `alloy`, mass 5.8 kg, dimensions [0.4, 0.4, 0.4] m, socket family `axle`.
Limits transmission coupling and gives a visible slip gauge.
**Test limitation:** Not a real industrial torque rating.
**Small joke:** A caution label reads EXPECT OPINIONS.

## almanac.part.07: Passive Wind Vane
Type `weather`, material resource `timber`, mass 1.8 kg, dimensions [0.5, 1.4, 0.5] m, socket family `stud`.
Tracks the dominant wind vector in a simplified sampling window.
**Test limitation:** Cannot foretell storms.
**Small joke:** Always points toward pastry when broken.

## almanac.part.08: Wind Log Module
Type `weather`, material resource `copper`, mass 0.7 kg, dimensions [0.3, 0.3, 0.3] m, socket family `electric_low`.
Stores a bounded history of gust readings.
**Test limitation:** Only a small in-memory circular buffer on Pi.
**Small joke:** Its first log is PHEW.

## almanac.part.09: Hysteresis Controller
Type `control`, material resource `copper`, mass 0.9 kg, dimensions [0.3, 0.2, 0.3] m, socket family `electric_low`.
Offers two thresholds and an explicit manual override for sensors.
**Test limitation:** Sandbox control logic; no real equipment control.
**Small joke:** Contains a switch labeled PANIC? NO.

## almanac.part.10: Debounce Gate
Type `control`, material resource `copper`, mass 0.4 kg, dimensions [0.3, 0.2, 0.3] m, socket family `electric_low`.
Suppresses repeated simulated count pulses inside a chosen time window.
**Test limitation:** False positives still possible.
**Small joke:** Claims to be a professional bouncer.

## almanac.part.11: Two-Sensor Comparator
Type `control`, material resource `copper`, mass 1.1 kg, dimensions [0.4, 0.3, 0.4] m, socket family `electric_low`.
Highlights disagreement instead of silently picking a winner.
**Test limitation:** Does not classify health or safety conditions.
**Small joke:** Painted with two eyebrows.

## almanac.part.12: Emergency Manual Override
Type `control`, material resource `alloy`, mass 1.6 kg, dimensions [0.4, 0.6, 0.3] m, socket family `stud`.
Requires explicit player interaction to bypass an automated control.
**Test limitation:** Never auto-activates powered hazards.
**Small joke:** Has an accessible large yellow handle.

## almanac.part.13: Damping Cartridge
Type `motion`, material resource `alloy`, mass 8.5 kg, dimensions [0.4, 0.8, 0.4] m, socket family `slider`.
Tunes game oscillation decay on carts or suspended platforms.
**Test limitation:** Gameplay damping not a verified shock absorber.
**Small joke:** Includes a label LESS DRAMA.

## almanac.part.14: Soft Cargo Cradle
Type `cargo`, material resource `timber`, mass 14.0 kg, dimensions [1.2, 0.5, 1.0] m, socket family `stud`.
Reduces cargo vibration in game testing at a trade-off in mass.
**Test limitation:** Must still be properly restrained in gameplay.
**Small joke:** A blanket reads FRAGILE EGO.

## almanac.part.15: Safe Flow Diverter
Type `water`, material resource `timber`, mass 7.0 kg, dimensions [1.0, 0.3, 0.8] m, socket family `stud`.
Routes small fictional water flow between paths and preserves habitat zones.
**Test limitation:** No real flood-control rating.
**Small joke:** Contains a tiny rubber duck glyph.

## almanac.part.16: Level Float
Type `water`, material resource `copper`, mass 1.2 kg, dimensions [0.3, 0.7, 0.3] m, socket family `slider`.
Creates noisy game-level telemetry used in sensor comparison.
**Test limitation:** No potable water/hardware advice.
**Small joke:** Insists it is having an uplifting day.

## almanac.part.17: Solar Shade Sail
Type `environment`, material resource `cloth`, mass 3.0 kg, dimensions [2.0, 0.2, 2.0] m, socket family `rope`.
Adjustable shade for heat-sensitive flora without harvesting it.
**Test limitation:** Simulated sun angle, not fabric safety cert.
**Small joke:** One corner bears an embroidered cactus.

## almanac.part.18: Wildlife-Safe Marker
Type `environment`, material resource `timber`, mass 0.3 kg, dimensions [0.3, 0.7, 0.3] m, socket family `stud`.
Low-intensity visual reference for robot paths near wildlife.
**Test limitation:** Must not disturb animals with light/audio.
**Small joke:** Stamped SMALL BUT SIGNIFICANT.

## almanac.part.19: Low-Ratio Gearbox
Type `vehicle`, material resource `alloy`, mass 24.0 kg, dimensions [0.7, 0.6, 0.7] m, socket family `axle`.
Provides slow high-torque gameplay configuration for hill missions.
**Test limitation:** Torque curves must be measured in engine.
**Small joke:** The gear teeth are labeled VERY DETERMINED.

## almanac.part.20: Stability Telemetry Mast
Type `sensor`, material resource `copper`, mass 3.5 kg, dimensions [0.4, 1.5, 0.4] m, socket family `electric_low`.
Displays real in-engine acceleration/tilt if wired to physics samples.
**Test limitation:** Readings are game observations.
**Small joke:** Has a pennant saying OPTIMISM OPTIONAL.

## almanac.part.21: Accessible Signal Lantern
Type `signal`, material resource `glass`, mass 2.6 kg, dimensions [0.4, 0.7, 0.4] m, socket family `electric_low`.
Shows clear low-frequency visual warning pattern as an audio alternative.
**Test limitation:** Configurable flashing limit; avoid seizure triggers.
**Small joke:** The lantern calls itself highly visible.

## almanac.part.22: Rotating Mirror Array
Type `optics`, material resource `glass`, mass 8.0 kg, dimensions [1.1, 1.2, 0.3] m, socket family `hinge`.
Re-aims simulated sightline rays in fog and cave puzzles.
**Test limitation:** Game light model cannot certify real navigation.
**Small joke:** Mirror frame includes a tiny moustache outline.

## almanac.part.23: Salvage Separator
Type `sorting`, material resource `alloy`, mass 18.0 kg, dimensions [1.4, 1.0, 1.0] m, socket family `stud`.
Sorts ferrous and nonferrous simulated items via safe abstract materials.
**Test limitation:** No real magnet risk statement.
**Small joke:** The reject bin is named HMM.

## almanac.part.24: Slow-Speed Governor
Type `control`, material resource `copper`, mass 2.0 kg, dimensions [0.6, 0.4, 0.5] m, socket family `electric_low`.
Regulates fictional vehicle velocity with brake assist.
**Test limitation:** Cannot substitute for a real vehicle controller.
**Small joke:** Its dial ends at RELAX.



---

# Character and dialogue direction
Every line is original writing. Localize using the stable NPC IDs, preserve optional silence mode.

## Mira Cross — Founders Valley
patient civil engineer and bridge steward
Voice: measured compassion.

- Arrival: “A bridge is a promise with paperwork.”
- Hint: “Could we compare the same cart load twice?”
- After repair: “You fixed the crossing. I can stop apologizing to the wheelbarrows.”

## Toma Crank — Founders Valley
friendly millwright and reluctant performer
Voice: practical joy.

- Arrival: “The mill responds better to wind than applause.”
- Hint: “What changes when you face the rotor into the wind?”
- After repair: “Look at that. The loaves and the data are both rising.”

## Admiral Rivet — Founders Valley
self-appointed mechanical pigeon courier
Voice: grandiose bird.

- Arrival: “I am Admiral Rivet, decorated for punctuality.”
- Hint: “Test the shock index. Not all bumps are equally heroic.”
- After repair: “Delivery complete. I request a medal made of crumbs.”

## Luma Glass — Founders Valley
quiet lighthouse keeper and optics expert
Voice: gentle precision.

- Arrival: “Fog is not persuaded by brighter shouting.”
- Hint: “Could a different viewing angle improve the marker?”
- After repair: “We can see our way home now.”

## Biscuit 7 — Founders Valley
pet-sized repair automaton who collects odd washers
Voice: earnest comic robot.

- Arrival: “Bip. I have discovered another very important screw.”
- Hint: “Start with the belt flap. And possibly a snack.”
- After repair: “I filed the lost sock under Adventure.”

## Elio Winch — Sky Citadels
older cable mechanic who remembers every lift
Voice: dry humor.

- Arrival: “You cannot hurry a counterweight by scolding it.”
- Hint: “Try the same load with a shorter stroke.”
- After repair: “She is moving again. Pension withdrawn.”

## Fenn Cloud — Sky Citadels
witty field meteorologist with a skeptical notebook
Voice: gentle skepticism.

- Arrival: “The wind is real. My map of it is not a promise.”
- Hint: “Which reading could be misaligned?”
- After repair: “A better forecast is not the one that is most certain.”

## Astra Vey — Sky Citadels
observatory archivist carrying ancient prediction pages
Voice: scholarly curiosity.

- Arrival: “Stars make wonderful reference points. They do not sign contracts.”
- Hint: “Compare bearings against a surveyed landmark.”
- After repair: “Our map is now a map, not a rumor.”

## Pebble — Sky Citadels
small orchard rescue drone that believes it is a bird
Voice: perceptive drone.

- Arrival: “Whirr chirp. I am a very unusual sparrow.”
- Hint: “Can we damp the swing without increasing tension?”
- After repair: “The apples are saved! I mean, the people.”

## Gearhart Vale — Copperwild
retired watchmaker and worksite safety advocate
Voice: venerable craftsman.

- Arrival: “Every machine has an opinion. Only some have instruments.”
- Hint: “Where is your independent reference measurement?”
- After repair: “At last, a bell that tells the truth.”

## Pip Copper — Copperwild
inventor of 37 unreliable office machines
Voice: lovable chaotic inventor.

- Arrival: “An elegant mechanism can still be spectacularly wrong.”
- Hint: “Does the sensor count what happened or what it expected?”
- After repair: “Great, the printer is now only moderately arrogant.”

## Professor Echo — Crystal Deep
cartographer who talks softly to caves
Voice: dry whisper.

- Arrival: “A cave is never silent. It is just waiting to answer.”
- Hint: “Two observations establish a line; a third checks it.”
- After repair: “The echo had an address after all.”

## Doro Slate — Crystal Deep
mine safety engineer and rail guide
Voice: steady practical guide.

- Arrival: “The mountain is older than our clever ideas.”
- Hint: “Start with the smaller load and a safe exit.”
- After repair: “Well done. The mine now works for us, not against us.”

## Syl Fern — Verdant Circuit
gardener who keeps sensor logs like poetry
Voice: calm scientific gardener.

- Arrival: “The seedlings will forgive an imperfect model.”
- Hint: “Check another sensor before adjusting the shutters.”
- After repair: “Now the plants can write their own sunshine diary.”

## BEE-3 — Verdant Circuit
delightful mechanical pollinator with limited battery
Voice: tiny robotics wit.

- Arrival: “HELLO. I AM NOT A BEE. BUZZ.”
- Hint: “Please remove one obstacle and recheck the path.”
- After repair: “Pollination successful. I deserve a tiny hat.”

## Rex Cartwright — Ember Frontier
caravan maker specializing in second attempts
Voice: hardy generous leader.

- Arrival: “A good design gets there. A great design gets home.”
- Hint: “Which load can we remove without losing what matters?”
- After repair: “She climbed it! The road has been thoroughly reasoned with.”

## Nari Sands — Ember Frontier
storm shelter engineer and desert storyteller
Voice: wise grounded humor.

- Arrival: “The canyon likes boldness. The weather prefers caution.”
- Hint: “Would two independent warning signals agree?”
- After repair: “Safe and early. That is my favorite kind of heroism.”



---

# Secrets, hidden jokes and discovery affordances
No secret is required for progression. Add hints and accessibility alternatives.

## almanac.secret.01: The Infinite Teaspoon
**Where:** Founders Valley. **Discover via:** `rotate_same_spoon_3`.
A spoon casts an enormous heroic shadow at exactly noon.
**Text:** “The spoon has a very inflated sense of self.” **Reward:** original cosmetic spoon display.
**Guardrail:** no progression dependence.

## almanac.secret.02: Pigeon Admiral Salute
**Where:** Founders Valley. **Discover via:** `help_rivet_delivery_twice`.
Admiral Rivet gives the player a dramatically oversized salute.
**Text:** “I WOULD SALUTE AGAIN, BUT I HAVE ONLY TWO WINGS.” **Reward:** feather-pinned scarf cosmetic.
**Guardrail:** requires completed normal delivery.

## almanac.secret.03: Bridge Apology Archive
**Where:** Founders Valley. **Discover via:** `inspect_bridge_after_repair`.
A hidden sign records every polite apology the bridge made.
**Text:** “THIS BRIDGE IS SORRY IT KEPT COUNT.” **Reward:** workshop plaque.
**Guardrail:** no currency.

## almanac.secret.04: The Big Little Puddle
**Where:** Founders Valley. **Discover via:** `leave_frog_pond_intact`.
The frog pond receives a miniature town hall.
**Text:** “Population: croak.” **Reward:** frog statue blueprint.
**Guardrail:** eco-friendly optional.

## almanac.secret.05: The Missing Sock Museum
**Where:** Founders Valley. **Discover via:** `recover_7_socks`.
A single mismatched sock becomes the permanent museum exhibit.
**Text:** “LEFT SOCK: EXPLORER EXTRAORDINAIRE.” **Reward:** sock flag cosmetic.
**Guardrail:** not random loot grind.

## almanac.secret.06: The Quiet Bell
**Where:** Founders Valley. **Discover via:** `wait_near_bell_at_dawn`.
A bell rings only when the wind is absent.
**Text:** “Even bells need a day off.” **Reward:** ambient memory.
**Guardrail:** audio transcript option.

## almanac.secret.07: Cloud Council Minutes
**Where:** Sky Citadels. **Discover via:** `visit_cloud_mayor_twice`.
A blank notice is presented as the cloud council minutes.
**Text:** “PRESENT: ONE CLOUD. ABSENT: EVERYTHING ELSE.” **Reward:** sky badge cosmetic.
**Guardrail:** optional.

## almanac.secret.08: The Elevator's Vacation
**Where:** Sky Citadels. **Discover via:** `activate_lift_without_passenger`.
The lift returns with a tiny postcard from a lower floor.
**Text:** “Wish you were here. Actually, never mind.” **Reward:** postcard gallery entry.
**Guardrail:** no safety issue.

## almanac.secret.09: A Sixth Direction
**Where:** Sky Citadels. **Discover via:** `sample_wind_from_6_angles`.
The wind compass points at an imaginary direction marked SNACKS.
**Text:** “Navigation calibrated for biscuits.” **Reward:** compass face cosmetic.
**Guardrail:** never affects real bearings.

## almanac.secret.10: The Telescope's Favorite Star
**Where:** Sky Citadels. **Discover via:** `focus_on_bakery_from_observatory`.
The observatory labels the village oven the brightest star.
**Text:** “Magnitude: delicious.” **Reward:** starmap doodle.
**Guardrail:** nonessential.

## almanac.secret.11: The Kite Union
**Where:** Sky Citadels. **Discover via:** `retrieve_kite_without_damage`.
All festival kites hold a very short union meeting.
**Text:** “We demand a little more slack.” **Reward:** wind-sock decoration.
**Guardrail:** no equipment reward.

## almanac.secret.12: Sky Orchard Bird Council
**Where:** Sky Citadels. **Discover via:** `rescue_orchard_without_scaring_birds`.
A flock briefly arranges itself like a checkmark.
**Text:** “Unanimously approved by sparrows.” **Reward:** bird silhouette sticker.
**Guardrail:** respect wildlife.

## almanac.secret.13: Wednesday Clock
**Where:** Copperwild. **Discover via:** `inspect_clock_on_wrong_day`.
One clock announces that the date is PATIENCE.
**Text:** “Time is a social construct; deadlines are not.” **Reward:** watchface cosmetic.
**Guardrail:** no gameplay time bypass.

## almanac.secret.14: The Shy Printer
**Where:** Copperwild. **Discover via:** `compliment_printer_once`.
The printer turns off its own fan in embarrassment.
**Text:** “I NEED A MOMENT TO FORMAT MY FEELINGS.” **Reward:** printed thank-you card.
**Guardrail:** optional consent prompt.

## almanac.secret.15: Paperclip of Destiny
**Where:** Copperwild. **Discover via:** `open_final_filing_cabinet`.
An engraved paperclip is found in an empty filing cabinet.
**Text:** “MADE OF THE FINEST ORDINARY STEEL.” **Reward:** paperclip pin.
**Guardrail:** no power boost.

## almanac.secret.16: Tuesday's Lost Package
**Where:** Copperwild. **Discover via:** `deliver_parcel_exactly_at_station`.
A parcel labeled TUESDAY is found to contain a calendar.
**Text:** “Handle chronologically.” **Reward:** warehouse sticker.
**Guardrail:** no item duping.

## almanac.secret.17: An Inconvenient Metronome
**Where:** Copperwild. **Discover via:** `sync_two_wrong_clocks`.
The city plays a two-note mechanical comedy jingle.
**Text:** “Please enjoy our symphony of nearly.” **Reward:** audio motif option.
**Guardrail:** volume safe.

## almanac.secret.18: Café Torque Menu
**Where:** Copperwild. **Discover via:** `compare_two_power_plans`.
The café unlocks a menu denominated in torque.
**Text:** “One espresso, six newton-meters of confidence.” **Reward:** menu wall poster.
**Guardrail:** not a real physical measure.

## almanac.secret.19: Echo Etiquette
**Where:** Crystal Deep. **Discover via:** `greet_three_echo_stations`.
An echo responds to HELLO with NICE TO MEET YOU.
**Text:** “Professional courtesy travels well.” **Reward:** quiet cave badge.
**Guardrail:** subtitle available.

## almanac.secret.20: Tea Kettle Monster
**Where:** Crystal Deep. **Discover via:** `solve_reflection_without_alarm`.
A tea kettle shadow reveals a tiny waving animation.
**Text:** “I AM NOT YOUR MONSTER. I AM YOUR BREAKFAST.” **Reward:** kettle desk ornament.
**Guardrail:** nonviolent mystery.

## almanac.secret.21: The Slowest Raindrop
**Where:** Crystal Deep. **Discover via:** `record_one_drip_correctly`.
A drop completes its journey and receives a little fanfare.
**Text:** “World record for arriving eventually.” **Reward:** water droplet sticker.
**Guardrail:** no timing pressure.

## almanac.secret.22: Rail Trolley Haiku
**Where:** Crystal Deep. **Discover via:** `push_trolley_without_power`.
A framed three-line poem appears by the rail.
**Text:** “Downhill we travel; uphill we contemplate; gears bring us back home.” **Reward:** journal poem.
**Guardrail:** no energy exploit.

## almanac.secret.23: Cave Museum Guestbook
**Where:** Crystal Deep. **Discover via:** `visit_cave_exhibit_three_times`.
A guestbook signs itself as SOMEONE WHO LISTENED.
**Text:** “Thank you for your silence.” **Reward:** gallery unlock.
**Guardrail:** no account data.

## almanac.secret.24: The Crystal's Bad Reflection
**Where:** Crystal Deep. **Discover via:** `inspect_same_crystal_four_times`.
The crystal reflects a miniature tea kettle.
**Text:** “Still not a monster.” **Reward:** mirror ornament.
**Guardrail:** game fantasy.

## almanac.secret.25: Senior Librarian Moss
**Where:** Verdant Circuit. **Discover via:** `read_moss_archive_twice`.
A moss wall slowly grows a tiny spectacles pattern.
**Text:** “Please whisper. The spores are studying.” **Reward:** moss bookmark.
**Guardrail:** no habitat destruction.

## almanac.secret.26: BEE-3 Hat Ceremony
**Where:** Verdant Circuit. **Discover via:** `finish_pollinator_route_safely`.
BEE-3 receives a hat the size of an acorn.
**Text:** “I HAVE BEEN PROMOTED TO BEE-4.” **Reward:** bee hat cosmetic.
**Guardrail:** no real animal attachment.

## almanac.secret.27: The Trees' Meeting
**Where:** Verdant Circuit. **Discover via:** `water_both_sides_equally`.
The trees hold a meeting consisting only of rustling leaves.
**Text:** “Motion carried unanimously.” **Reward:** leaf emblem.
**Guardrail:** no resource duplication.

## almanac.secret.28: Royal Rubber Duck
**Where:** Verdant Circuit. **Discover via:** `return_duck_to_pond`.
The rescued duck is given a tiny crown.
**Text:** “All hail her buoyant majesty.” **Reward:** duck trophy.
**Guardrail:** nonviolent.

## almanac.secret.29: The Pun-Off Switch
**Where:** Verdant Circuit. **Discover via:** `choose_no_puns`.
A kindly sign thanks the player for setting boundaries.
**Text:** “No jokes today. A perfectly valid choice.” **Reward:** comfort settings log.
**Guardrail:** humor never forced.

## almanac.secret.30: The Unlikely Flower
**Where:** Verdant Circuit. **Discover via:** `protect_flower_through_two_cycles`.
The flower grows petals in the shape of tiny gears.
**Text:** “Mechanically charming.” **Reward:** seed drawing.
**Guardrail:** not a real organism fact.

## almanac.secret.31: Cactus Promotion
**Where:** Ember Frontier. **Discover via:** `save_torque_cactus`.
Torque the cactus gets a tiny engraved nameplate.
**Text:** “Senior Prickly Consultant.” **Reward:** cactus desk figurine.
**Guardrail:** no harmful touching.

## almanac.secret.32: The Slow Race Replay
**Where:** Ember Frontier. **Discover via:** `finish_race_with_lowest_safe_speed`.
The podium replays the finish at one tenth speed.
**Text:** “We are cheering efficiently.” **Reward:** snail trophy style.
**Guardrail:** no grind.

## almanac.secret.33: Spoon Architecture
**Where:** Ember Frontier. **Discover via:** `use_spoon_as_noncritical_decoration`.
The merchant frames a spoon under a grand arch.
**Text:** “A triumph of structural optimism.” **Reward:** spoon pennant.
**Guardrail:** never safety-critical.

## almanac.secret.34: The Desert's Echo
**Where:** Ember Frontier. **Discover via:** `find_hidden_shade_station`.
A shelter includes a guestbook written by a tumbleweed.
**Text:** “I rolled in. I rolled out.” **Reward:** guestbook lore.
**Guardrail:** no location punishment.

## almanac.secret.35: The Forecast of Tomorrow
**Where:** Ember Frontier. **Discover via:** `finish_almanac_without_false_certainty`.
The forecast page predicts that tomorrow is probably tomorrow.
**Text:** “Confidence ninety-nine percent.” **Reward:** almanac cover variant.
**Guardrail:** completion cosmetic.

## almanac.secret.36: The Author's Tiny Workbench
**Where:** Ember Frontier. **Discover via:** `discover_hidden_founder_mark`.
An unusually small workbench has a sign: TEST IT, DON'T JUST TRUST IT.
**Text:** “Signed: an inventor from an earlier era.” **Reward:** makers sigil cosmetic.
**Guardrail:** no fourth wall account metadata.



---

# Ambient encounters and curious world reactions
These are event hook specifications; do not spawn uncontrolled physics on a Pi.

## Runaway Wheelbarrow — Founders Valley
At `clear_day`, player can emit `stabilize_with_wedge`.
**Learning:** Record the before/after slope angle.
**Response:** It rolls ten meters, then waits for applause.

## Visitor's Bent Ruler — Founders Valley
At `market_visit`, player can emit `compare_to_reference`.
**Learning:** Observe a 2cm reference disagreement.
**Response:** The ruler insists it feels taller.

## A Cat in the Gears — Founders Valley
At `sunset`, player can emit `pause_machine_and_redirect`.
**Learning:** Use a nonintrusive diversion.
**Response:** The cat has scheduled a maintenance window.

## Uncooperative Compass — Founders Valley
At `after_quest_003`, player can emit `identify_magnetic_bias`.
**Learning:** Compare readings away from the pan.
**Response:** The pan is apparently north now.

## Lantern Rehearsal — Founders Valley
At `night`, player can emit `repeat_pattern`.
**Learning:** Observe and reproduce the safe pattern.
**Response:** A moth volunteers as conductor.

## Stray Wind Sock — Sky Citadels
At `windy`, player can emit `lower_mast_for_repair`.
**Learning:** Compare its heading before and after.
**Response:** The windsock says it was doing interpretive dance.

## Dancing Cargo Crate — Sky Citadels
At `dock_visit`, player can emit `add_temporary_damping`.
**Learning:** Measure oscillation reduction.
**Response:** Even boxes need rhythm.

## Cloud Shadow Puzzle — Sky Citadels
At `daylight`, player can emit `predict_shadow_path`.
**Learning:** Check timing and direction.
**Response:** The cloud refuses to comment.

## Glider Route Riddle — Sky Citadels
At `calm`, player can emit `compare_energy_tradeoff`.
**Learning:** Record estimated travel effort.
**Response:** The routes agree to disagree.

## Wind Chime Calibration — Sky Citadels
At `dawn`, player can emit `calibrate_delay`.
**Learning:** Compare trigger times.
**Response:** Its conductor is a breeze.

## Lost Gear Tooth — Copperwild
At `shift_change`, player can emit `trace_catalog_id`.
**Learning:** Verify part inventory without opening machines.
**Response:** It has impeccable dental records.

## Factory Whistle Debate — Copperwild
At `noon`, player can emit `synchronize_signals`.
**Learning:** Check accessible visual alternative.
**Response:** The workers vote for sandwiches.

## Coffee Boiler Steam — Copperwild
At `morning`, player can emit `verify_reference`.
**Learning:** Use a safe virtual instrument.
**Response:** The espresso has very high expectations.

## Clockmaker's Challenge — Copperwild
At `evening`, player can emit `record_periods`.
**Learning:** Find the closest to a reference tick.
**Response:** Time to get measured.

## Conveyor Coincidence — Copperwild
At `warehouse`, player can emit `build_sort_rule`.
**Learning:** Check robustness against one unknown item.
**Response:** The conveyor discovers abstract art.

## Drip Echo Surprise — Crystal Deep
At `wet_tunnel`, player can emit `separate_events`.
**Learning:** Measure pulse spacing safely.
**Response:** A cave has a remarkable sense of timing.

## Lantern Reflection — Crystal Deep
At `night`, player can emit `map_ray_path`.
**Learning:** Draw one reflection segment.
**Response:** A kettle-shaped shadow waves.

## Rail Cart Rattle — Crystal Deep
At `rail_station`, player can emit `inspect_axle`.
**Learning:** Note the roughness location.
**Response:** It is not music, though it tries.

## Stone Layer Quiz — Crystal Deep
At `daylight`, player can emit `log_observation`.
**Learning:** Label differences without guessing composition.
**Response:** Rocks are introverts.

## Underground Postcard — Crystal Deep
At `archive_open`, player can emit `align_perspective`.
**Learning:** Match two distinctive cave features.
**Response:** Wish you were approximately here.

## Midday Shutter — Verdant Circuit
At `noon`, player can emit `compare_sensor`.
**Learning:** Measure difference over three samples.
**Response:** The greenhouse is cautious.

## Quiet Pollinator — Verdant Circuit
At `evening`, player can emit `route_review`.
**Learning:** Suggest a safe route ending.
**Response:** Its tiny hat remains on duty.

## Friendly Frog — Verdant Circuit
At `wetland`, player can emit `watch_and_log`.
**Learning:** Record the marker without touching wildlife.
**Response:** The frog files no complaints.

## Garden Sign Debate — Verdant Circuit
At `clear_day`, player can emit `compare_moisture`.
**Learning:** Recheck local conditions.
**Response:** The signs have rooted opinions.

## Leaf Pattern — Verdant Circuit
At `breeze`, player can emit `identify_period`.
**Learning:** Describe the period and variance.
**Response:** Wind conducts the orchestra.

## Dusty Thermometer — Ember Frontier
At `daylight`, player can emit `shade_and_remeasure`.
**Learning:** Compare protected and exposed readings.
**Response:** The thermometer is feeling dramatic.

## Caravan Loose Strap — Ember Frontier
At `caravan`, player can emit `secure_load`.
**Learning:** Measure safe virtual cargo motion.
**Response:** The crate feels held together emotionally.

## Low-Gear Visitor — Ember Frontier
At `camp`, player can emit `compare_hill_load`.
**Learning:** Try an actual safe slope test.
**Response:** The wall declines the invitation.

## Sand Shelter Map — Ember Frontier
At `windy`, player can emit `check_reference`.
**Learning:** Match two unchanged landmarks.
**Response:** Someone drew it facing the wrong way.

## Snail Race Coach — Ember Frontier
At `race_day`, player can emit `hold_constant_speed`.
**Learning:** Keep a steady speed for ten seconds.
**Response:** The snail approves very slowly.



---

# Optional Maker Games: 12 fair replayable challenges
All values and physics models are proposed. These events must be genuinely measured in Godot before scoring. Keep leaderboards local/off by default, with no child ranking pressure.

## Bridge Load Lab (Founders Valley)
Construct a short span, then compare two equal-mass controlled passes.
**Measured:** midspan_deflection_m (m); lower is better.
**Same conditions:** Same cart mass, same approach speed and same span.
**Exploit/failure guard:** No success without a real in-engine load response.

## Gentlest Delivery (Founders Valley)
Safely transport fragile cargo across a visibly rough road.
**Measured:** cargo_shock_index (game-shock); lower is better.
**Same conditions:** Fixed cargo mass and measured course length.
**Exploit/failure guard:** Cargo must arrive intact; simply driving slowly forever is not a valid completed run.

## Kite Calm Cup (Sky Citadels)
Build the most controlled kite flight through three gust windows.
**Measured:** platform_swing_deg (degrees); lower is better.
**Same conditions:** Same gust seed, line length and safe launch positions.
**Exploit/failure guard:** Any failed tether attachment aborts without leaderboard entry.

## Counterweight Challenge (Sky Citadels)
Move a fixed cargo load up a safe lift with minimal game-model energy.
**Measured:** energy_used_units (units); lower is better.
**Same conditions:** Equal cargo and start/end heights.
**Exploit/failure guard:** Avoid the dangerous trick of letting the load fall; brake and travel verified.

## Clockmaker Precision Trial (Copperwild)
Tune an oscillator using reference data, then compare elapsed drift.
**Measured:** time_drift_s_per_hour (s/hour); lower is better.
**Same conditions:** Same target interval and initial reference trace.
**Exploit/failure guard:** No manual rewrite of reported elapsed time.

## Conveyor Reliability Cup (Copperwild)
Sort a mixed shipment with a small stream of unknown items.
**Measured:** sorting_accuracy_pct (percent); higher is better.
**Same conditions:** Same shuffled seed and sample count, including decoys.
**Exploit/failure guard:** Rejects missing parcels and label-only assertions.

## Echo Cartographer (Crystal Deep)
Find a hidden resonant wall with three observation locations.
**Measured:** echo_location_error_m (m); lower is better.
**Same conditions:** Same cavern seed and measurement noise assumptions.
**Exploit/failure guard:** Visual subtitling and text route available.

## Cave Haulage (Crystal Deep)
Move a fixed cargo mass up a short track while protecting the mine crew.
**Measured:** cargo_delivered_kg (kg); higher is better.
**Same conditions:** Same input energy budget, grade and safe hauling route.
**Exploit/failure guard:** Overturned carts and uncontrolled drops score zero.

## Equal Water Challenge (Verdant Circuit)
Deliver water evenly to two flower beds without draining the frog pond.
**Measured:** water_distribution_variance_pct (percent); lower is better.
**Same conditions:** Equal input water budget and observation intervals.
**Exploit/failure guard:** Must satisfy a minimum ecological water reserve.

## Pollinator Precision (Verdant Circuit)
Navigate a robot to flowers with minimal wasted travel.
**Measured:** pollination_route_accuracy_pct (percent); higher is better.
**Same conditions:** Same route map, weather window and battery capacity.
**Exploit/failure guard:** Wildlife collision triggers a friendly retry, not a score.

## World Slow-Rover Championship (Ember Frontier)
Finish three gates with gentle controls, stable cargo and a strict moving-time window.
**Measured:** smooth_run_score (game-score); higher is better.
**Same conditions:** Same rough road, three checkpoints and no stopping timer.
**Exploit/failure guard:** AFK time or deliberately damaging the rover does not count.

## Early Warning Relay (Ember Frontier)
Create a robust accessible signal chain that warns settlements before a simulated gust.
**Measured:** storm_warning_lead_s (s); higher is better.
**Same conditions:** Same seeded storm path, sensor and signal latency budgets.
**Exploit/failure guard:** Cannot score by issuing nonstop false alarms; false-positive cap applies.

## Fairness and accessibility
Do not compare children against one another by default. Solo personal bests are optional, disclosed and editable. A failed test does not forfeit rare materials. Each challenge needs a real clock/route mechanism, explicit anti-AFK rules, tested alternate controls and no forced audio-only or reaction-timed prompts.


---

# Original asset production briefs — realistic cinematic WonderForge

**Important:** These are reference briefs for original 3D production. A generated image is concept art, **not** a finished Godot scene, collision mesh, rigged character, physics body or proof of usable gameplay. Avoid logos, trademarks, characters, art/UI layouts or location replicas from commercial construction and fantasy games. Track license and source of every Blender asset, texture, font, audio and reference. Art direction follows WonderForge's grounded, high-quality physical materials with occasional whimsical forms, not blocky low-poly caricatures.

## Global technical asset rules

- Human-scale architectural design; SI units and named metric reference props in the master Blender file.
- PBR roughness, normal, metallic and albedo separated; original high-resolution Creator/Ultra masters and generated derived Explorer LODs.
- Clear shape language and navigable silhouette even under very low materials/shadows, fog and texture budgets on Pi.
- Foliage, VFX and animated machinery remain controllable/pooled on Explorer; actual Pi budgets must be measured.
- Props requiring physics must have independently authored convex or simplified colliders. A pretty concept image is not a physics implementation.
- Character rig names and animation clips stable; dialogue lip sync optional on Pi. A clear silhouette and approachable expression matter more than realistic facial microdetails on minimum graphics tier.
- Every scene needs an unobstructed gameplay composition at player height, not only a distant cinematic camera angle.

## 1. Founders Valley — the apologizing bridge

**Concept prompt:** Cinematic realistic 3D environment concept of a temperate mountain valley at warm early morning, antique white limestone bridge reinforced with ingenious copper-and-oak mechanical brackets over a jade river, delicate cool mist below, workshop awnings and water mill in the distance, highly believable stone weathering and timber grain, accessible footpath to the right, tiny brass apology bell at the center of the bridge, thoughtful engineering adventure mood, environmental storytelling, grounded PBR materials, 16:9 game camera, detailed large and small shapes, no borrowed game assets, no characters dominating the vista.

**Builder layout:** 2.5m navigable bridge entry with flat safe testing platform, braced test supports, visible alternate detour. Produce separate `bridge_untested`, `bridge_reinforced`, `bridge_failed_safe`, `bridge_operational` states; geometry and collision must match actual gameplay state. **Audio:** wood creaks, subtle water noise, a tiny polite bell, busy cart wheels after restoration. **Perf:** same silhouettes across all tiers; static water shader fallback on Explorer.

## 2. Sky Citadels — fifth island reveal

**Concept prompt:** Cinematic photorealistic fantasy-engineering island outpost on pale cloud-carved stone floating among soft stratified clouds, giant rust-aged copper wind vanes, linen banners stretched between arches, astronomical brass telescopes and amber glass, approachable broad paths and safe rails, distant hidden island silhouette emerging between white-cloud layers, late afternoon low-angle light, physically plausible construction detail despite fantastical hovering land, subtle warm/cold color contrast, readable playable camera viewpoint, original environmental art, no game logos.

**Interaction props:** three independent wind-station gauges, cable lift with counterweight and brake, two visible observation positions. **Audio:** canvas movement, safe machinery hum, localized gusts; captions for essential signals. **Explorer:** precomputed cloud planes rather than true volumetric scattering.

## 3. Copperwild — clocks and conveyors

**Concept prompt:** Premium original 3D industrial artisan city at rainy dusk, red-brown iron canals, richly worn brass clockworks integrated into stone façades, warm lit factory windows, large authentic gear trains, interesting pedestrian scale bridges and cafés, articulated conveyor depot, dozens of differing clock faces, dramatic but navigable alley compositions, realistic PBR oxidation, wet cobblestone reflections and restrained amber lamplight, coherent original architecture, no steampunk clichés replacing practical engineering clarity, cinematic level-design key art.

**Interaction props:** primary reference pendulum, visible false clock, conveyor slip sensor, printer with personality. **World changes:** clock hands synchronize, shipping carts move, café and factory lights turn on. **Perf:** animate select important gears only, distant clocks via material states.

## 4. Crystal Deep — geometry of echoes

**Concept prompt:** Grounded realistic basalt cave and mineral archive with wet dark stone, shallow cold stream and safe antique survey lamps, beautifully complex rock strata, a narrow rail trolley, subtle reflected copper highlights, hidden chamber suggested by negative space, three distinct acoustic survey stations arranged at sensible navigable separation, mysterious but not threatening composition, quiet observatory-like workshop inside natural geology, authentic geological surface variation, readable walkway, game-ready spatial composition, no horror monsters, no borrowed fictional universe.

**Interaction props:** portable echo pinger with mute control, adjustable reflector, mine trolley, shiny mundane tea kettle (an intentional reflection gag). **Audio:** gentle cave reverb with captioned response; no excessively loud feedback. **Perf:** deterministic 2D echo wave rings on Explorer.

## 5. Verdant Circuit — garden of feedback

**Concept prompt:** Authentic luminous greenhouse and open wetland botanical research gardens, emerald and moss-green foliage, aged ivory ceramic domes with brass vent actuators, narrow irrigation channels and a low crossing arch formed by two mature trees, subtle old sensor masts and glass instrumentation, realistic sun-flecked leaves, kind nonintrusive small pollinator robot with an acorn-scale hat, serene contemplative landscape with legible maintained paths, physically convincing plants and low-voltage equipment, cinematic realism, no oversaturated cartoon styling, original architecture.

**Interaction props:** large manual override, visible shutter hinge and comparison sensor displays, water distribution junction, small robot landing marker. **Ecology:** do not require players to harm plants or animals. **Explorer:** repeated atlased foliage with reasonable alpha overdraw, animated only near player.

## 6. Ember Frontier — the Almanac Engine

**Concept prompt:** Original monumental engineering observatory built inside a russet desert canyon, vast but physically readable framework of rotating brass calibration hoops, glass lenses, paper prediction strips, age-weathered sandstone and indigo canvas shelters, evocative shafts of desert sunset, a 10-meter central instrument loom with many separate reference scales and a readable control catwalk, traveler road visible in the distance, mysterious archival technology without occult glyphs, mature realistic materials, premium narrative adventure scene, interactive player-scale walkways, distinctive original design with no media franchise similarities.

**Interaction props:** independent measurement nodes representing all six regions, three stable calibration wheels, error-range display, authorized forecast publication console. **World change:** nearby warning beacons and distant caravan route visually update when the truthful model is published. **Explorer:** simplified ring animation, no mandatory particle storm, same interactive logic.

## Additional focused prop briefs

**Admiral Rivet:** A realistic city pigeon with an original tiny messenger satchel and low-key brass rank badge. Personality in posture; preserve plausible animal movement. A highly expressive salute is brief and humorous, not a humanoid bird costume.

**Biscuit 7:** Compact hand-sized repair droid of worn copper, stainless rivets, soft ceramic eye lens and carefully modeled gripping claws; uses clever nonverbal motions to retrieve washers and sort tools. Avoid friendly robot design silhouettes strongly associated with existing media.

**BEE-3:** Original lightweight mechanical pollinator with a clear structural linkage between its battery pod, rotors and harmless marker sensors; gentle eye-like status lights but not sentient fiction presented as fact. Optional acorn-sized hat reward.

**Torque the cactus:** Natural small desert cactus with a separate tiny brass weather vane installed nearby, not attached in a way that harms the plant. An honorary nameplate is the joke.

**The Retired Lift:** Weathered engineering lift car with visible safety brake, mechanical pulleys, counterweight basket, personal retirement note, rounded rivets and honest collision geometry. The machinery should be visually understandable without reading a sign.

**The Very Humble Printer:** Slightly overdesigned office mechanical printer with a crowned paper feeder, clearly visible printhead guide rails, simple paper jams and self-important stickers. It remains a small prop, not a voiced protagonist during every visit.

## Consistent ComfyUI workflow (concept only)

Use original prompt + a consistent art bible paragraph + approved character/asset sheets + carefully documented seed. Produce multiple views (wide composition, player-height, material closeups, orthographic design reference) as **reference**, not an asset that can be automatically imported as collision-backed 3D. For characters, ask for turntable T-pose and emotion sheets with consistent model identity; then retopologize/rig in Blender-equivalent production pipeline. For every piece, preserve references, license notes and source files. AI-generated imagery should be reviewed for implausible geometry and accidental third-party likenesses. Final output is geometry, textures, animation, interaction and measured engine runtime, not only beautiful screenshots.

## Reproducible art acceptance

Take an actual Godot screenshot at the same camera transform for Explorer, Creator and Ultra. Record mesh count, draw calls, texture budget and frame timing on target devices when possible, and visually inspect collisions and wayfinding. A failed Pi image is a performance bug, not permission to reduce the game to a poorly colored placeholder. Keep fantasy grandeur and legibility with silhouette first.


---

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


---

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


---

# Content provenance and distribution boundaries

This content pack contains original authored story text, data manifests, gameplay proposals, Python authoring code and isolated GDScript candidate code created for the user's WonderForge project. It does not include third-party trademarks, copyrighted source-game meshes, character designs, music samples, voice performances, model weights or downloaded images.

The `ART-AND-AUDIO-PRODUCTION-PROMPTS.md` file contains original brief descriptions for producing future concepts/assets. Any later generated or commissioned meshes, textures, sounds, fonts or visual references require their own asset source and license inventory. A concept render does not automatically establish an editable licensed 3D master, material pipeline or runtime performance. The game may use actual actor recordings or original procedural sound but must preserve consent and all applicable rights.

Every machine mass, geometry envelope, mechanical effect, forecast score and threshold is an **unverified design placeholder** unless a future real Godot measurement says otherwise. This pack is not a real-world structural, electrical or weather safety guide. Avoid putting any child/player personal data into issue reports or version control. Keep journal/blueprint sharing opt-in and transparent.

There are no executable network calls, installations of dependencies, or changes to a player's operating system within this pack. The only provided installer is a dry-run-first copy of an entirely new expansion folder and refuses overwrites.
