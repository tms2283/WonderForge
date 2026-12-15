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
