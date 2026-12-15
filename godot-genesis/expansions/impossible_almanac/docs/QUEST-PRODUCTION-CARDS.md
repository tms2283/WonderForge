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

