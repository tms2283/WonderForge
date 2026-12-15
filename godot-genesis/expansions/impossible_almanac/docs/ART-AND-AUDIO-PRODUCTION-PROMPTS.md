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
