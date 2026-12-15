#!/usr/bin/env python3
"""Rebuild original Almanac content from intentionally authored source rows.

Deterministic, offline, stdlib-only. No writes outside the expansion directory.
"""
from __future__ import annotations
import json
from pathlib import Path
import hashlib

ROOT = Path(__file__).resolve().parents[1]
DATA = ROOT / 'data'
DOCS = ROOT / 'docs'

# id / title / region / NPC id / hook / investigation / construction action /
# telemetry metric / comparison / target / unit / deployment / alternative A /
# alternative B / failure-forward / world consequence / central concept / comedy beat
QUEST_LINES = r'''
001|The Bridge That Apologized|Founders Valley|mira|The village bridge has installed a polite warning bell and refuses to support loaded carts.|Inspect the bent midspan and compare the unloaded and loaded survey marks.|Build a cross-braced bridge segment or reinforce the old one.|midspan_deflection_m|lte|0.40|m|Escort a loaded supply cart across the repaired crossing.|Use a timber truss with triangular supports.|Use a lower arch of reclaimed stone with shorter span.|Allow a lightweight delivery on the detour and offer free material recycling; no quest lockout.|Daily villagers and delivery carts actually resume crossing; an old shortcut opens.|Load paths, beam stiffness and evidence under consistent test mass|The bridge says sorry every time the player jumps on it.
002|The Windmill With Stage Fright|Founders Valley|toma|The Festival Windmill spins beautifully until someone watches; the bakehouse is cold.|Examine the yaw vane, bearing temperature model and wind direction flags.|Align a rotor and transmission so the flour mill operates in varying gusts.|mill_output_kw_model|gte|2.5|sim-kW|Deliver a working batch of festival bread to the town square.|Build a yaw-controlled hub that tracks the gusts.|Set a low-geared fixed rotor for the prevailing wind.|Let the player rent a hand-crank while designing; a partial bread delivery still helps.|The baker's ovens warm and the festival music gains a percussion layer.|Energy conversion, gearing and variability|A dramatic gust makes the windmill bow to imaginary applause.
003|The Express Delivery of Absolutely Nothing|Founders Valley|rivet|A courier asks you to deliver a sealed crate that is apparently empty but extremely fragile.|Compare crate scale readings before and after a short vibration test.|Tune a sprung cargo rover for a delicate trip over cobbles and ramps.|cargo_shock_index|lte|18|game-shock|Deliver the crate intact to the inventor's archive and reveal its paper blueprint.|Use low-speed gearing and soft suspension.|Use a wide low-center chassis with shock damping.|Provide a pedestrian handcart shortcut with a longer timed route, not a fail state.|The archive gains the first Almanac page and a blueprint comparison table.|Acceleration, impulse, damping and controlled variables|The crate contains a diagram of a box labeled THIS SIDE UP, upside down.
004|The Lighthouse That Could Not See|Founders Valley|luma|A beacon tower shines behind a wall of fog and everyone blames the bulb.|Inspect condensation, lens tilt and line-of-sight targets on nearby hills.|Build a rotating mirror or elevated low-power signal array.|wayfinding_visibility_score|gte|70|game-score|Guide a night barge through the markers without a collision.|Lift a modest lamp above the densest fog.|Route a synchronized chain of low-energy guide lights.|Allow daytime passage using flags and a slower barge route.|Night boats return, docks animate and the Almanac signals its next region.|Optics, scatter, geometry and measurement|A pompous moth petitions to become an official navigation consultant.
005|The Great Machine Sock Mystery|Founders Valley|biscuit|The workshop's automatic sorter insists it is losing left socks to an alternate dimension.|Check the sorting chute, loose conveyor and the actual count at each bin.|Build a color-sensing sorter with a reject chute for unknown items.|sorting_accuracy_pct|gte|90|percent|Return sorted laundry to the workers and expose the missing belt flap.|Use a camera-color filter in a light box.|Use a mechanical size-and-weight separator without electronics.|Manual sorting completes delivery while the player earns a smaller badge.|Workers stop wearing mismatched socks; hidden object enters the workshop.|Classification, false positives and robust sensor placement|One sock earns a certificate of independent exploration.
006|The Municipal Puddle|Founders Valley|mira|A tiny puddle has been declared an inland sea by the village planning committee.|Measure the slope and compare surface runoff on three stones.|Lay a shallow drainage path or water-diverting boardwalk.|puddle_depth_cm|lte|3|cm|Open the path for travelers without draining the nearby frog pond.|Use permeable gravel and a small weir.|Build a raised walkway that avoids the water entirely.|Frog habitat protected even if the player opts for boardwalk instead of drainage.|The path becomes clear and the frog pond stays lively.|Hydrology, gradients and environmental tradeoffs|The mayor unveils an enormous MINOR NAVIGABLE WATERWAY sign.
007|The Elevator That Retired|Sky Citadels|elio|The cliff lift stops one platform short and publishes a retirement notice.|Survey cable lengths and record the unloaded counterweight travel.|Rebalance the lift with counterweights and a safety-brake mechanism.|lift_imbalance_pct|lte|8|percent|Move the stranded astronomer and equipment to the upper terrace safely.|Add a heavier counterweight with controlled braking.|Reduce carriage load and use two staged trips.|Restore a footpath with a slow climbing scaffold if mechanical lift fails.|Visitors reach the observatory, and a floating page appears in its telescope.|Counterweights, force balance and braking|The elevator requests a pension of three polished washers.
008|A Weather Vane's Fifth Opinion|Sky Citadels|fenn|Four wind stations disagree about a gust that seems to come from below.|Compare vane alignment across elevations and check the instrument zero.|Build a three-axis wind rig or deploy two independent anemometer rovers.|wind_vector_error_deg|lte|12|degrees|Chart a safe glider corridor through the station archipelago.|Calibrate a high-mounted vane with repeated samples.|Fuse two sensor readings and reject a bad outlier.|A cautious ferry route remains available when flight data is uncertain.|A wind corridor becomes traversable and clouds reveal a hidden island.|Calibration, vector sampling and uncertainty|A weather vane votes for the fifth direction: diagonally impressive.
009|The Constellation That Misplaced North|Sky Citadels|astra|The city's famous star compass points to the bakery instead of north.|Study three landmarks and compare celestial bearings in the observatory.|Rebuild a stabilized gimbal mount with reference markers.|bearing_error_deg|lte|4|degrees|Publish a corrected sky map and unlock the long-distance route.|Use repeatable star-angle triangulation.|Use surveyed land beacons for a daytime calibration.|Both routes earn credit if evidence is recorded; no forced astronomy quiz.|The sky map redraws and expedition gliders receive corrected waypoint lamps.|Triangulation, rotation and reference frames|The defective compass insists north is wherever pastries are.
010|Rescue in the Hanging Orchard|Sky Citadels|pebble|An orchard basket drifts above a ravine with harvest drones stuck inside.|Observe cable oscillations and map the drone approach windows.|Build a damped rescue trolley or stabilized lift platform.|platform_swing_deg|lte|7|degrees|Return the basket to the orchard without injuring the nesting birds.|Attach a tunable spring-damper to the trolley.|Use two counter-tensioned guy lines and a slow winch.|The player can recover drones one by one from a safer anchor point.|The orchard reopens, fruit carts move and another Almanac signal is recorded.|Oscillations, damping and motion constraints|The drones demand hazard pay in apples.
011|The Mayor of Clouds|Sky Citadels|fenn|A fluffy cloud has won an unofficial mayoral election and demands an official address.|Measure the cloud's approximate drift in two time windows.|Design a lightweight weather station and floating sign anchor.|drift_prediction_error_m|lte|25|m|Place the honorary sign where the cloud will be observed, not where it was.|Use wind measurements and extrapolation.|Use a tethered balloon for direct observation.|If prediction misses, the sign stays as a charming sky landmark anyway.|An optional weather station and cloud-shaped emblem appear.|Prediction, advection and prediction error|The cloud's campaign promises include more shade and fewer spreadsheets.
012|The World's Most Diplomatic Kite|Sky Citadels|elio|Two guilds claim the same kite; it is currently stuck between their islands.|Inspect line tension from both anchor points.|Build a detachable bridle or neutral winch retrieval system.|tether_peak_force_model|lte|180|game-N|Return the kite to a shared festival mast instead of choosing a side.|Use a balanced pulley on the central spar.|Use a remote glider with low-tension retrieval.|Both guilds keep a shared copy of the decorative blueprint.|A two-color kite joins the sky festival decorations.|Tension, compromise and fair optimization|The kite files a petition for joint custody of itself.
013|The Clockwork Shift Change|Copperwild|gearhart|Every clock in the factory agrees it is late; the shift workers disagree.|Compare a pendulum period with two independently marked reference intervals.|Build a regulated escapement or digital reference oscillator.|time_drift_s_per_hour|lte|8|s/hour|Synchronize the foundry bell and preserve safe shift changes.|Tune pendulum length and reduce friction.|Use an electronic oscillator with battery backup.|A manual whistle schedule keeps workers safe until calibration is finished.|The central clock tower ticks properly and the market shifts on time.|Periodicity, calibration and tolerances|A clock declares Tuesday to be a rounding error.
014|The Coffee-Powered Workshop|Copperwild|pip|The city's espresso boiler has hijacked the steam plant in an emergency.|Inspect pressure indicators and compare two legitimate steam loads in the game simulation.|Build a safe game-scale heat-exchanger loop and load-priority valve.|waste_heat_recovered_pct|gte|30|percent|Supply power to the morning machine line without stopping the café.|Recover waste heat into the mill's water loop.|Shift noncritical factory loads to stored energy.|Allow a manual morning production shift with no unsafe pressure experiment.|The café and workshop lights illuminate together.|Heat recovery, efficiency and prioritization|Coffee orders are displayed in units of mechanical torque.
015|The Conveyor That Ate Tuesdays|Copperwild|pip|Conveyor parcels arrive yesterday or never; the sorting computer blames time travel.|Inspect speed sensor pulses and loose drive-belt slip.|Build a closed-loop belt governor and jam detector.|package_miss_rate_pct|lte|5|percent|Route the archive packages through the restored depot.|Add encoder feedback and adaptive torque.|Reduce belt speed and add a mechanical slipping clutch.|Workers can complete a slow hand-sort and still advance the narrative.|Deliveries resume, the town clock gains missing pages and a secret route unlocks.|Feedback, slip, reliability and sensor validation|The machine's error log contains only the sentence IT WAS TUESDAY.
016|A Bell for the Forgotten Foundry|Copperwild|gearhart|An old foundry's warning bell rings too softly to be heard over the machinery.|Map sound levels at three game-world listening stations.|Build a resonant striker, mechanical bell crank or visual alarm array.|warning_coverage_pct|gte|95|percent|Run a safe evacuation drill without forcing exposure to loud audio.|Amplify mechanical impulse with a tuned striker.|Distribute visible light signals rather than make a louder bell.|Accessibility routes get full credit; no audio-only mandatory solution.|The foundry safely reopens and workers acknowledge the new alert system.|Resonance, accessible warnings and coverage|The bell is labeled DO NOT RING WITHOUT REASONABLE DRAMA.
017|The Printer With an Opinion|Copperwild|pip|A label printer refuses to print anything except elaborate compliments about itself.|Compare two bar-code test sheets and verify scanner tolerance.|Build a paper guide and align the printhead with a calibration jig.|label_readability_pct|gte|95|percent|Ship correctly labeled crates to the station.|Use a self-centering roller and optical check.|Install a mechanical stop and wider high-contrast print.|A hand-written inventory list is a slower valid workaround.|Crates gain legible labels and a secret printer dialogue option appears.|Tolerance, alignment and accessibility|The printer's finest achievement is a label reading EXCEPTIONALLY HUMBLE PRINTER.
018|The Department of Missing Nuts|Copperwild|gearhart|The municipal department for missing bolts employs fourteen filing cabinets and no magnets.|Investigate which ferrous parts were actually lost versus miscounted.|Design a safe magnetic retrieval cart and inventory tally.|recovered_part_pct|gte|85|percent|Return the missing fittings and publish a corrected inventory.|Use a shielded magnetic cart for ferrous bolts.|Use trays and visual counting for nonmagnetic parts.|A manual audit can complete the quest without magnetic machinery.|The department replaces its cabinets with a useful small workshop.|Magnetic materials, classification and auditing|The final filing cabinet contains a single paperclip and a thank-you note.
019|Echoes Have Addresses|Crystal Deep|echo|Cave maps show a corridor that appears only after a very particular echo.|Take time-of-flight observations from multiple safe fixed stations.|Arrange controlled acoustic reflectors to triangulate the hidden chamber.|echo_location_error_m|lte|2.5|m|Open an illuminated survey path without disturbing fragile crystals.|Use three timed echo sources and triangulation.|Use a moving source and a stable reflector reference.|The cave guide can reveal a slower accessible walkaround.|The hidden archive of geological sketches opens.|Time-of-flight, triangulation and error bounds|A cave echo begins replying with polite meeting minutes.
020|The Underground Train That Hated Hills|Crystal Deep|doro|A mine trolley pulls beautifully downhill and refuses a tiny rise.|Map incline, wheel mass and trailer load before selecting a solution.|Build a counterbalanced haulage trolley or improved low-speed drive.|grade_climb_percent|gte|10|percent|Deliver emergency lantern parts to the next tunnel station.|Reduce payload per trip with high-torque gearing.|Use a fixed winch or counterweight with a secured line.|The guide offers a walkable supply route for small loads.|The subterranean rail resumes and safer lamps illuminate the tunnel.|Gravity, torque, traction and counterweight design|The trolley has framed the phrase GOING DOWNHILL IS A PERSONALITY.
021|The Sleepy Aquifer|Crystal Deep|doro|The aquifer's water level changes every time the gauge's owner falls asleep.|Compare float-gauge readings with a second independent sensor.|Build a slow-flow sampling rig or redundant level instrument.|water_level_error_cm|lte|4|cm|Set a conservative overflow marker for the village canal.|Use a float gauge with debounce and mechanical filter.|Use two different sensors and fuse results.|The quest accepts cautious warnings when measurements disagree.|Canal markers gain correct levels and a seasonal field-guide exhibit.|Sensor noise, sampling and uncertainty|The gauge is officially promoted from Maybe to Probably.
022|The Shadow That Was a Mirror|Crystal Deep|echo|Miners insist something moves in the cavern at night; the only witness is a lantern.|Recreate the sightings and map mirrored sight lines without frightening wildlife.|Build a safe adjustable mirror and diffuse lamp inspection rig.|reflection_path_error_deg|lte|6|degrees|Explain the phenomenon to the miners and install noninvasive lighting.|Re-aim the existing lamp and test sight lines.|Add frosted diffusers and compare reflected intensity.|A local guide can show the reflection by a daytime walk.|Miners reopen the passage and a hidden playful wall drawing is revealed.|Reflection, observation and avoiding premature conclusions|The supposed monster is an unusually heroic silhouette of a tea kettle.
023|The Drip Count Detective|Crystal Deep|echo|An underground meter claims there were 400 raindrops in five seconds on a perfectly dry day.|Watch a time window and distinguish real drips from rebound echoes.|Build a debounced drop counter with a reference reservoir.|false_count_pct|lte|4|percent|Post a more honest rainfall tally in the cave museum.|Use a mechanical baffle plus event debounce.|Use paired sound and optical detectors.|Manual observation in a controlled interval counts as a valid solution.|Museum displays an uncertainty range and a note about mistakes.|Signal processing, bounce, precision and false positives|The old display is lovingly renamed Extremely Enthusiastic Rain.
024|The Choir of Stalactites|Crystal Deep|doro|The cave produces a melody when wind passes through hollow stone pipes.|Record pitch changes from fixed safe listening spots.|Construct a harmless adjustable resonance demonstrator separate from natural formations.|pitch_match_error_hz|lte|8|Hz|Play a three-note original public-domain-free musical motif for visitors.|Adjust the length of an artificial resonating tube.|Use tensioned strings to match the three target pitches.|An accessible visual wavelength display provides the same scientific answer.|A quiet educational sound gallery opens with a volume limiter.|Frequency, resonance and conservation|The guide requests that no one attempt an encore from the ceiling.
025|The Garden That Learned to Listen|Verdant Circuit|syl|The greenhouse closes its shutters at noon because it thinks the sun is a storm.|Log the light sensor and moisture sensor independently over simulated daylight.|Design a feedback controller with hysteresis and a manual override.|shutter_error_rate_pct|lte|8|percent|Restore appropriate light to seedlings for a full simulated cycle.|Use a threshold-and-hysteresis controller.|Use a moving-average sensor with a fault fallback.|The caretaker can manually operate shutters until control is calibrated.|Seedlings bloom and the garden opens a shaded route.|Feedback, sensor hysteresis and false alarms|The greenhouse has written SUN SUSPICIOUS in its gardening diary.
026|The Midnight Pollinator|Verdant Circuit|bee|The night orchid blooms but its mechanical pollinator visits the wrong flowers.|Observe the route and identify the temperature-triggered blooming window.|Build a low-light navigation robot that avoids real creatures.|pollination_route_accuracy_pct|gte|92|percent|Complete a respectful pollination run without disturbing sleeping birds.|Use passive markers and low-power navigation.|Use accurate odometry and a short measured path.|Caretaker-assisted hand pollination completes the story equally well.|Night orchids bloom, attracting imaginary luminous insects in the game.|Robotics, route planning and ecological tradeoffs|The mechanical bee refuses to work without a very small hat.
027|The Trees Debate Everything|Verdant Circuit|syl|Two ancient talking trees disagree about which side of the grove needs irrigation.|Record soil conditions across two slope faces with independent samples.|Build a water-sharing gravity channel or timed drip network.|water_distribution_variance_pct|lte|12|percent|Water both sides fairly and invite the trees to inspect the measurements.|Use linked shallow channels and equal reservoirs.|Use timed low-flow emitters with feedback.|Rainwater collection offers a low-cost seasonal solution.|Both grove paths reopen and the trees stop interrupting birds.|Distribution, resource fairness and experimental design|The trees issue a joint statement: LEAVES WERE MISINTERPRETED.
028|The Moss Archive|Verdant Circuit|bee|Living moss patterns on a stone wall seem to encode an old maintenance schedule.|Record pattern changes across light and humidity conditions.|Build a noninvasive time-lapse station that respects the habitat.|pattern_classification_pct|gte|88|percent|Decode the maintenance route and preserve the moss wall intact.|Use scheduled photos with a reference marker.|Use humidity readings plus manual sketch comparisons.|Optional textual clue ledger allows players avoiding photography to proceed.|The oldest Almanac maintenance map becomes available.|Pattern recognition, data provenance and preservation|A moss sample is labeled SENIOR LIBRARIAN, NO QUESTIONS.
029|Botany's Worst Puns|Verdant Circuit|syl|A gardening automaton tells puns so bad the compost turns over itself.|Observe the timing and frequency of pun events and their trigger sensor.|Rewire the automaton's visitor-trigger logic without silencing it entirely.|false_trigger_pct|lte|6|percent|Restore a polite optional joke button that visitors can press.|Build a clear manual interrupt switch.|Use a short cooldown and proximity detector.|Opt-out from jokes is a complete valid player choice.|An optional PUNS ON/OFF setting appears in the greenhouse.|Human-centered controls, autonomy and debounce|The automaton claims it is outstanding in its field.
030|The Rubber Duck Watershed|Verdant Circuit|bee|A festival duck has escaped the fountain and is mapping the irrigation channels.|Trace a harmless floating marker through the wetland network.|Construct a simple flow diverter and biodegradable checkpoint flags.|marker_arrival_error_s|lte|12|s|Return the duck to the festival pond without blocking wildlife.|Use floating markers to calibrate surface speed.|Use fixed markers and timed observations from the banks.|The duck can be collected on foot for a less technical outcome.|Wetland water routing becomes legible on the player map.|Fluid flow, travel-time observation and stewardship|A tiny life jacket reads CERTIFIED AMATEUR HYDROLOGIST.
031|The Road That Runs Uphill|Ember Frontier|rex|A gravity-sled caravan reaches the canyon and insists the up-ramp is a personal insult.|Survey grade, cargo distribution and wheel slip on two short test ramps.|Build a low-geared traction hauler or a fixed anchor winch.|incline_completion_pct|gte|100|percent|Carry medicine and supplies up the route with the load intact.|Tune a wide-tire hauler for slow grade climbing.|Build a secured stationary winch to move the cargo.|Split loads and take the switchback trail with local assistance.|The road gains regular caravan traffic and the desert trade route opens.|Grade, traction and conservative engineering|The sled's complaint form has one field: UP.
032|The Sandstorm Symphony|Ember Frontier|nari|The desert's warning towers all play different storm notes and cause confusion.|Compare wind readings and sound/flash delay from safe shelter.|Build a shared low-power warning network with visual indicators.|storm_warning_lead_s|gte|30|s|Guide travelers to sheltered stations before the simulated gust arrives.|Use short-range relay beacons and sensor fusion.|Use a mechanical wind flag with visible lantern code.|Shelter is available without chasing any storm for optional players.|Warning towers synchronize and travelers gather safely.|Environmental sensing, latency and accessible alerts|The old towers' notes form an accidental terrible love song.
033|The Caravan of Unlikely Parts|Ember Frontier|rex|A merchant arrives with a wheel, a telescope, six spoons and a surprisingly confident blueprint.|Inspect each item's actual mechanical role and test compatibility.|Build an improvised machine from a limited salvage inventory.|cargo_delivered_kg|gte|40|kg|Deliver a supply bundle to the border workshop.|Construct a simple low-geared cart from salvage.|Build a careful hand-powered pulley sled.|The trader lends a serviceable cart after a thoughtful failed attempt.|The salvage fair begins and new original recipe blueprints appear.|Constraints, prototyping and appropriate reuse|One spoon is officially classified as structural optimism.
034|The Almanac Engine|Ember Frontier|astra|The famous book has predicted contradictory weather; the source is a failing calibration loom.|Compare forecasts with independent sensors across all six regions.|Build a redundant calibration rig and an honest uncertainty display.|forecast_calibration_error_pct|lte|10|percent|Publish corrected predictions with ranges and preserve the original pages as history.|Use a multi-sensor consensus rig and reject outliers.|Calibrate one trustworthy instrument at a time and publish conservative bounds.|If the model remains uncertain, a transparent manual warning still wins.|The world reacts: travel signs update, towns coordinate and players see uncertainty rather than prophecy.|Metrology, uncertainty, evidence and responsible prediction|The final page reads TOMORROW: PROBABLY TOMORROW, CONFIDENCE 99%.
035|A Cactus Named Torque|Ember Frontier|nari|A cactus has been fitted with a tiny brass gear and insists it is an engineer.|Observe how the makeshift wind spinner affects its shadow and moisture.|Create a noninvasive shade vane nearby, leaving the cactus untouched.|shade_window_error_min|lte|15|min|Protect a delicate dune flower during afternoon sun.|Build a small passive shadow-screen.|Build a timed folding shade with a visible manual override.|Careful hand-placed shade cloth always remains valid.|The flower blooms and the cactus receives an honorary guild pin.|Solar angles, conservation and thoughtful humor|Torque the cactus keeps asking for a promotion to senior prickly consultant.
036|The World's Slowest Race|Ember Frontier|rex|The racetrack manager announces the championship will be won by the last safe arrival.|Inspect course hazards and understand the strange rules without exploiting timer bugs.|Design a slow stable rover with speed regulation and good braking.|smooth_run_score|gte|85|game-score|Finish all three control stations safely without stopping the clock.|Use low gearing and precise throttle control.|Use a stability-first chassis with gentle automatic braking.|A walking pace adaptive route is available for accessibility.|A ridiculous snail-shaped trophy appears on the podium.|Control, stability, precision and multiple definitions of success|The winning crowd cheers in slow motion for no technical reason.
'''.strip()

REGION_ARCS = {
'Founders Valley': ('The First Wrong Prediction','map page: the north-western valley bell reads next week instead of today','teal copper and soft limestone','bridges, rovers, waterwheels','courtyard bells begin to sound on the same hour'),
'Sky Citadels': ('Above the Measurement Line','a navigation vane points toward an impossible fifth wind','ivory stone, storm-blue cloth and amber glass','counterweights, gliders, wind vanes','night sky routes become accurate and safe'),
'Copperwild': ('The Clockwork Misunderstanding','every machine disagrees on what happened on Tuesday','dark brass, wet red iron and warm windows','gears, conveyors, sound alarms','workers synchronize shifts and deliveries'),
'Crystal Deep': ('Where Echoes Keep Records','echoes reveal a forgotten instrument calibration chamber','basalt, cold mineral water and glancing gold','echo rigs, rail carts, level gauges','the cave gets safe lamps and honest maps'),
'Verdant Circuit': ('The Garden of Maybe','nature reveals that a single sensor cannot tell the whole story','rich greens, ceramic ivory and low-voltage copper','sensor feedback, irrigation and robotic ecology','a fair-water system revives both sides of the grove'),
'Ember Frontier': ('Forecast, Not Fate','the Almanac machine is repaired but its certainty is questioned','russet canyon, sunlit sandstone and indigo shelter','traction, warning networks and redundant instruments','the final public forecast displays calibrated ranges')
}

NPCS = [
('mira','Mira Cross','Founders Valley','patient civil engineer and bridge steward','A bridge is a promise with paperwork.','Could we compare the same cart load twice?','You fixed the crossing. I can stop apologizing to the wheelbarrows.','measured compassion'),
('toma','Toma Crank','Founders Valley','friendly millwright and reluctant performer','The mill responds better to wind than applause.','What changes when you face the rotor into the wind?','Look at that. The loaves and the data are both rising.','practical joy'),
('rivet','Admiral Rivet','Founders Valley','self-appointed mechanical pigeon courier','I am Admiral Rivet, decorated for punctuality.','Test the shock index. Not all bumps are equally heroic.','Delivery complete. I request a medal made of crumbs.','grandiose bird'),
('luma','Luma Glass','Founders Valley','quiet lighthouse keeper and optics expert','Fog is not persuaded by brighter shouting.','Could a different viewing angle improve the marker?','We can see our way home now.','gentle precision'),
('biscuit','Biscuit 7','Founders Valley','pet-sized repair automaton who collects odd washers','Bip. I have discovered another very important screw.','Start with the belt flap. And possibly a snack.','I filed the lost sock under Adventure.','earnest comic robot'),
('elio','Elio Winch','Sky Citadels','older cable mechanic who remembers every lift','You cannot hurry a counterweight by scolding it.','Try the same load with a shorter stroke.','She is moving again. Pension withdrawn.','dry humor'),
('fenn','Fenn Cloud','Sky Citadels','witty field meteorologist with a skeptical notebook','The wind is real. My map of it is not a promise.','Which reading could be misaligned?','A better forecast is not the one that is most certain.','gentle skepticism'),
('astra','Astra Vey','Sky Citadels','observatory archivist carrying ancient prediction pages','Stars make wonderful reference points. They do not sign contracts.','Compare bearings against a surveyed landmark.','Our map is now a map, not a rumor.','scholarly curiosity'),
('pebble','Pebble','Sky Citadels','small orchard rescue drone that believes it is a bird','Whirr chirp. I am a very unusual sparrow.','Can we damp the swing without increasing tension?','The apples are saved! I mean, the people.','perceptive drone'),
('gearhart','Gearhart Vale','Copperwild','retired watchmaker and worksite safety advocate','Every machine has an opinion. Only some have instruments.','Where is your independent reference measurement?','At last, a bell that tells the truth.','venerable craftsman'),
('pip','Pip Copper','Copperwild','inventor of 37 unreliable office machines','An elegant mechanism can still be spectacularly wrong.','Does the sensor count what happened or what it expected?','Great, the printer is now only moderately arrogant.','lovable chaotic inventor'),
('echo','Professor Echo','Crystal Deep','cartographer who talks softly to caves','A cave is never silent. It is just waiting to answer.','Two observations establish a line; a third checks it.','The echo had an address after all.','dry whisper'),
('doro','Doro Slate','Crystal Deep','mine safety engineer and rail guide','The mountain is older than our clever ideas.','Start with the smaller load and a safe exit.','Well done. The mine now works for us, not against us.','steady practical guide'),
('syl','Syl Fern','Verdant Circuit','gardener who keeps sensor logs like poetry','The seedlings will forgive an imperfect model.','Check another sensor before adjusting the shutters.','Now the plants can write their own sunshine diary.','calm scientific gardener'),
('bee','BEE-3','Verdant Circuit','delightful mechanical pollinator with limited battery','HELLO. I AM NOT A BEE. BUZZ.','Please remove one obstacle and recheck the path.','Pollination successful. I deserve a tiny hat.','tiny robotics wit'),
('rex','Rex Cartwright','Ember Frontier','caravan maker specializing in second attempts','A good design gets there. A great design gets home.','Which load can we remove without losing what matters?','She climbed it! The road has been thoroughly reasoned with.','hardy generous leader'),
('nari','Nari Sands','Ember Frontier','storm shelter engineer and desert storyteller','The canyon likes boldness. The weather prefers caution.','Would two independent warning signals agree?','Safe and early. That is my favorite kind of heroism.','wise grounded humor')
]

# ID / name / category / resource / mass kg / dimensions comma-separated / family / mechanic / learning limit / comic detail
PART_LINES = r'''
01|Calibration Tripod|sensor|alloy|3.8|0.6,1.1,0.6|stud|Holds three independent sensor fixtures on a fixed surveyed baseline.|No precision claim without real calibration.|Has a folding foot labeled MOSTLY LEVEL.
02|Angle Surveyor|sensor|copper|1.4|0.4,0.4,0.4|electric_low|Reads the rotation of a placed reference arm in game degrees.|Not a real optical instrument.|Its factory sticker says ASK AGAIN LATER.
03|Acoustic Reflector|acoustic|alloy|12.0|1.4,1.8,0.2|stud|Reorients simulated echo rays without blasting loud sound.|Simplified time-of-flight model only.|Plays a tiny polite boing if hit.
04|Echo Pinger|acoustic|copper|2.3|0.3,0.4,0.3|electric_low|Emits bounded game echo pulses for triangulation puzzles.|No real ultrasonic sensor advice.|Has a mute button shaped like a whisper.
05|Counterweight Basket|motion|stone|45.0|0.8,1.0,0.8|rope|Accepts controllable cargo mass in the game lift solver.|Requires attachment and failure-safe physics verification.|Stamped HANDLE WITH GRAVITY.
06|Friction Clutch|motion|alloy|5.8|0.4,0.4,0.4|axle|Limits transmission coupling and gives a visible slip gauge.|Not a real industrial torque rating.|A caution label reads EXPECT OPINIONS.
07|Passive Wind Vane|weather|timber|1.8|0.5,1.4,0.5|stud|Tracks the dominant wind vector in a simplified sampling window.|Cannot foretell storms.|Always points toward pastry when broken.
08|Wind Log Module|weather|copper|0.7|0.3,0.3,0.3|electric_low|Stores a bounded history of gust readings.|Only a small in-memory circular buffer on Pi.|Its first log is PHEW.
09|Hysteresis Controller|control|copper|0.9|0.3,0.2,0.3|electric_low|Offers two thresholds and an explicit manual override for sensors.|Sandbox control logic; no real equipment control.|Contains a switch labeled PANIC? NO.
10|Debounce Gate|control|copper|0.4|0.3,0.2,0.3|electric_low|Suppresses repeated simulated count pulses inside a chosen time window.|False positives still possible.|Claims to be a professional bouncer.
11|Two-Sensor Comparator|control|copper|1.1|0.4,0.3,0.4|electric_low|Highlights disagreement instead of silently picking a winner.|Does not classify health or safety conditions.|Painted with two eyebrows.
12|Emergency Manual Override|control|alloy|1.6|0.4,0.6,0.3|stud|Requires explicit player interaction to bypass an automated control.|Never auto-activates powered hazards.|Has an accessible large yellow handle.
13|Damping Cartridge|motion|alloy|8.5|0.4,0.8,0.4|slider|Tunes game oscillation decay on carts or suspended platforms.|Gameplay damping not a verified shock absorber.|Includes a label LESS DRAMA.
14|Soft Cargo Cradle|cargo|timber|14.0|1.2,0.5,1.0|stud|Reduces cargo vibration in game testing at a trade-off in mass.|Must still be properly restrained in gameplay.|A blanket reads FRAGILE EGO.
15|Safe Flow Diverter|water|timber|7.0|1.0,0.3,0.8|stud|Routes small fictional water flow between paths and preserves habitat zones.|No real flood-control rating.|Contains a tiny rubber duck glyph.
16|Level Float|water|copper|1.2|0.3,0.7,0.3|slider|Creates noisy game-level telemetry used in sensor comparison.|No potable water/hardware advice.|Insists it is having an uplifting day.
17|Solar Shade Sail|environment|cloth|3.0|2.0,0.2,2.0|rope|Adjustable shade for heat-sensitive flora without harvesting it.|Simulated sun angle, not fabric safety cert.|One corner bears an embroidered cactus.
18|Wildlife-Safe Marker|environment|timber|0.3|0.3,0.7,0.3|stud|Low-intensity visual reference for robot paths near wildlife.|Must not disturb animals with light/audio.|Stamped SMALL BUT SIGNIFICANT.
19|Low-Ratio Gearbox|vehicle|alloy|24.0|0.7,0.6,0.7|axle|Provides slow high-torque gameplay configuration for hill missions.|Torque curves must be measured in engine.|The gear teeth are labeled VERY DETERMINED.
20|Stability Telemetry Mast|sensor|copper|3.5|0.4,1.5,0.4|electric_low|Displays real in-engine acceleration/tilt if wired to physics samples.|Readings are game observations.|Has a pennant saying OPTIMISM OPTIONAL.
21|Accessible Signal Lantern|signal|glass|2.6|0.4,0.7,0.4|electric_low|Shows clear low-frequency visual warning pattern as an audio alternative.|Configurable flashing limit; avoid seizure triggers.|The lantern calls itself highly visible.
22|Rotating Mirror Array|optics|glass|8.0|1.1,1.2,0.3|hinge|Re-aims simulated sightline rays in fog and cave puzzles.|Game light model cannot certify real navigation.|Mirror frame includes a tiny moustache outline.
23|Salvage Separator|sorting|alloy|18.0|1.4,1.0,1.0|stud|Sorts ferrous and nonferrous simulated items via safe abstract materials.|No real magnet risk statement.|The reject bin is named HMM.
24|Slow-Speed Governor|control|copper|2.0|0.6,0.4,0.5|electric_low|Regulates fictional vehicle velocity with brake assist.|Cannot substitute for a real vehicle controller.|Its dial ends at RELAX.
'''.strip()

# Trigger taxonomy: these are event contracts, not direct instructions to grant rewards.
EGG_LINES = r'''
01|The Infinite Teaspoon|Founders Valley|rotate_same_spoon_3|A spoon casts an enormous heroic shadow at exactly noon.|The spoon has a very inflated sense of self.|original cosmetic spoon display|no progression dependence
02|Pigeon Admiral Salute|Founders Valley|help_rivet_delivery_twice|Admiral Rivet gives the player a dramatically oversized salute.|I WOULD SALUTE AGAIN, BUT I HAVE ONLY TWO WINGS.|feather-pinned scarf cosmetic|requires completed normal delivery
03|Bridge Apology Archive|Founders Valley|inspect_bridge_after_repair|A hidden sign records every polite apology the bridge made.|THIS BRIDGE IS SORRY IT KEPT COUNT.|workshop plaque|no currency
04|The Big Little Puddle|Founders Valley|leave_frog_pond_intact|The frog pond receives a miniature town hall.|Population: croak.|frog statue blueprint|eco-friendly optional
05|The Missing Sock Museum|Founders Valley|recover_7_socks|A single mismatched sock becomes the permanent museum exhibit.|LEFT SOCK: EXPLORER EXTRAORDINAIRE.|sock flag cosmetic|not random loot grind
06|The Quiet Bell|Founders Valley|wait_near_bell_at_dawn|A bell rings only when the wind is absent.|Even bells need a day off.|ambient memory|audio transcript option
07|Cloud Council Minutes|Sky Citadels|visit_cloud_mayor_twice|A blank notice is presented as the cloud council minutes.|PRESENT: ONE CLOUD. ABSENT: EVERYTHING ELSE.|sky badge cosmetic|optional
08|The Elevator's Vacation|Sky Citadels|activate_lift_without_passenger|The lift returns with a tiny postcard from a lower floor.|Wish you were here. Actually, never mind.|postcard gallery entry|no safety issue
09|A Sixth Direction|Sky Citadels|sample_wind_from_6_angles|The wind compass points at an imaginary direction marked SNACKS.|Navigation calibrated for biscuits.|compass face cosmetic|never affects real bearings
10|The Telescope's Favorite Star|Sky Citadels|focus_on_bakery_from_observatory|The observatory labels the village oven the brightest star.|Magnitude: delicious.|starmap doodle|nonessential
11|The Kite Union|Sky Citadels|retrieve_kite_without_damage|All festival kites hold a very short union meeting.|We demand a little more slack.|wind-sock decoration|no equipment reward
12|Sky Orchard Bird Council|Sky Citadels|rescue_orchard_without_scaring_birds|A flock briefly arranges itself like a checkmark.|Unanimously approved by sparrows.|bird silhouette sticker|respect wildlife
13|Wednesday Clock|Copperwild|inspect_clock_on_wrong_day|One clock announces that the date is PATIENCE.|Time is a social construct; deadlines are not.|watchface cosmetic|no gameplay time bypass
14|The Shy Printer|Copperwild|compliment_printer_once|The printer turns off its own fan in embarrassment.|I NEED A MOMENT TO FORMAT MY FEELINGS.|printed thank-you card|optional consent prompt
15|Paperclip of Destiny|Copperwild|open_final_filing_cabinet|An engraved paperclip is found in an empty filing cabinet.|MADE OF THE FINEST ORDINARY STEEL.|paperclip pin|no power boost
16|Tuesday's Lost Package|Copperwild|deliver_parcel_exactly_at_station|A parcel labeled TUESDAY is found to contain a calendar.|Handle chronologically.|warehouse sticker|no item duping
17|An Inconvenient Metronome|Copperwild|sync_two_wrong_clocks|The city plays a two-note mechanical comedy jingle.|Please enjoy our symphony of nearly.|audio motif option|volume safe
18|Café Torque Menu|Copperwild|compare_two_power_plans|The café unlocks a menu denominated in torque.|One espresso, six newton-meters of confidence.|menu wall poster|not a real physical measure
19|Echo Etiquette|Crystal Deep|greet_three_echo_stations|An echo responds to HELLO with NICE TO MEET YOU.|Professional courtesy travels well.|quiet cave badge|subtitle available
20|Tea Kettle Monster|Crystal Deep|solve_reflection_without_alarm|A tea kettle shadow reveals a tiny waving animation.|I AM NOT YOUR MONSTER. I AM YOUR BREAKFAST.|kettle desk ornament|nonviolent mystery
21|The Slowest Raindrop|Crystal Deep|record_one_drip_correctly|A drop completes its journey and receives a little fanfare.|World record for arriving eventually.|water droplet sticker|no timing pressure
22|Rail Trolley Haiku|Crystal Deep|push_trolley_without_power|A framed three-line poem appears by the rail.|Downhill we travel; uphill we contemplate; gears bring us back home.|journal poem|no energy exploit
23|Cave Museum Guestbook|Crystal Deep|visit_cave_exhibit_three_times|A guestbook signs itself as SOMEONE WHO LISTENED.|Thank you for your silence.|gallery unlock|no account data
24|The Crystal's Bad Reflection|Crystal Deep|inspect_same_crystal_four_times|The crystal reflects a miniature tea kettle.|Still not a monster.|mirror ornament|game fantasy
25|Senior Librarian Moss|Verdant Circuit|read_moss_archive_twice|A moss wall slowly grows a tiny spectacles pattern.|Please whisper. The spores are studying.|moss bookmark|no habitat destruction
26|BEE-3 Hat Ceremony|Verdant Circuit|finish_pollinator_route_safely|BEE-3 receives a hat the size of an acorn.|I HAVE BEEN PROMOTED TO BEE-4.|bee hat cosmetic|no real animal attachment
27|The Trees' Meeting|Verdant Circuit|water_both_sides_equally|The trees hold a meeting consisting only of rustling leaves.|Motion carried unanimously.|leaf emblem|no resource duplication
28|Royal Rubber Duck|Verdant Circuit|return_duck_to_pond|The rescued duck is given a tiny crown.|All hail her buoyant majesty.|duck trophy|nonviolent
29|The Pun-Off Switch|Verdant Circuit|choose_no_puns|A kindly sign thanks the player for setting boundaries.|No jokes today. A perfectly valid choice.|comfort settings log|humor never forced
30|The Unlikely Flower|Verdant Circuit|protect_flower_through_two_cycles|The flower grows petals in the shape of tiny gears.|Mechanically charming.|seed drawing|not a real organism fact
31|Cactus Promotion|Ember Frontier|save_torque_cactus|Torque the cactus gets a tiny engraved nameplate.|Senior Prickly Consultant.|cactus desk figurine|no harmful touching
32|The Slow Race Replay|Ember Frontier|finish_race_with_lowest_safe_speed|The podium replays the finish at one tenth speed.|We are cheering efficiently.|snail trophy style|no grind
33|Spoon Architecture|Ember Frontier|use_spoon_as_noncritical_decoration|The merchant frames a spoon under a grand arch.|A triumph of structural optimism.|spoon pennant|never safety-critical
34|The Desert's Echo|Ember Frontier|find_hidden_shade_station|A shelter includes a guestbook written by a tumbleweed.|I rolled in. I rolled out.|guestbook lore|no location punishment
35|The Forecast of Tomorrow|Ember Frontier|finish_almanac_without_false_certainty|The forecast page predicts that tomorrow is probably tomorrow.|Confidence ninety-nine percent.|almanac cover variant|completion cosmetic
36|The Author's Tiny Workbench|Ember Frontier|discover_hidden_founder_mark|An unusually small workbench has a sign: TEST IT, DON'T JUST TRUST IT.|Signed: an inventor from an earlier era.|makers sigil cosmetic|no fourth wall account metadata
'''.strip()

# Unique ambient encounters, 5 per region; optional and no permanent punishments.
AMBIENT_LINES = r'''
FV01|Runaway Wheelbarrow|Founders Valley|clear_day|A wheelbarrow escapes a gentle slope.|stabilize_with_wedge|Record the before/after slope angle.|It rolls ten meters, then waits for applause.
FV02|Visitor's Bent Ruler|Founders Valley|market_visit|A visitor's ruler has been stretched by a curious machine.|compare_to_reference|Observe a 2cm reference disagreement.|The ruler insists it feels taller.
FV03|A Cat in the Gears|Founders Valley|sunset|The village cat naps safely beside the idle waterwheel.|pause_machine_and_redirect|Use a nonintrusive diversion.|The cat has scheduled a maintenance window.
FV04|Uncooperative Compass|Founders Valley|after_quest_003|A compass points toward a copper pan.|identify_magnetic_bias|Compare readings away from the pan.|The pan is apparently north now.
FV05|Lantern Rehearsal|Founders Valley|night|Students practice a lantern signal and mix up the order.|repeat_pattern|Observe and reproduce the safe pattern.|A moth volunteers as conductor.
SC01|Stray Wind Sock|Sky Citadels|windy|A windsock has tangled around its own mast.|lower_mast_for_repair|Compare its heading before and after.|The windsock says it was doing interpretive dance.
SC02|Dancing Cargo Crate|Sky Citadels|dock_visit|A light crate rocks on a cable platform.|add_temporary_damping|Measure oscillation reduction.|Even boxes need rhythm.
SC03|Cloud Shadow Puzzle|Sky Citadels|daylight|A shadow crosses three landing marks in reverse order.|predict_shadow_path|Check timing and direction.|The cloud refuses to comment.
SC04|Glider Route Riddle|Sky Citadels|calm|A trainee pilot has two equally safe routes.|compare_energy_tradeoff|Record estimated travel effort.|The routes agree to disagree.
SC05|Wind Chime Calibration|Sky Citadels|dawn|A wind chime seems to predict gusts one note late.|calibrate_delay|Compare trigger times.|Its conductor is a breeze.
CW01|Lost Gear Tooth|Copperwild|shift_change|A tooth-shaped tag appears at the wrong workstation.|trace_catalog_id|Verify part inventory without opening machines.|It has impeccable dental records.
CW02|Factory Whistle Debate|Copperwild|noon|Two whistles compete to announce the same lunch.|synchronize_signals|Check accessible visual alternative.|The workers vote for sandwiches.
CW03|Coffee Boiler Steam|Copperwild|morning|Café gauges disagree about their game-scale readings.|verify_reference|Use a safe virtual instrument.|The espresso has very high expectations.
CW04|Clockmaker's Challenge|Copperwild|evening|Three decorative clocks run at different speeds.|record_periods|Find the closest to a reference tick.|Time to get measured.
CW05|Conveyor Coincidence|Copperwild|warehouse|Packages line up in a funny sequence of shapes.|build_sort_rule|Check robustness against one unknown item.|The conveyor discovers abstract art.
CD01|Drip Echo Surprise|Crystal Deep|wet_tunnel|A dripping cave makes double echoes.|separate_events|Measure pulse spacing safely.|A cave has a remarkable sense of timing.
CD02|Lantern Reflection|Crystal Deep|night|An old lantern lights a distant mirror unexpectedly.|map_ray_path|Draw one reflection segment.|A kettle-shaped shadow waves.
CD03|Rail Cart Rattle|Crystal Deep|rail_station|A trolley rattles on one uneven segment.|inspect_axle|Note the roughness location.|It is not music, though it tries.
CD04|Stone Layer Quiz|Crystal Deep|daylight|An exposed seam shows two kinds of rock texture.|log_observation|Label differences without guessing composition.|Rocks are introverts.
CD05|Underground Postcard|Crystal Deep|archive_open|A postcard depicts the cavern as it looked long ago.|align_perspective|Match two distinctive cave features.|Wish you were approximately here.
VC01|Midday Shutter|Verdant Circuit|noon|The automatic shutters close one interval early.|compare_sensor|Measure difference over three samples.|The greenhouse is cautious.
VC02|Quiet Pollinator|Verdant Circuit|evening|BEE-3 forgets the last waypoint.|route_review|Suggest a safe route ending.|Its tiny hat remains on duty.
VC03|Friendly Frog|Verdant Circuit|wetland|A frog watches a handmade water level marker.|watch_and_log|Record the marker without touching wildlife.|The frog files no complaints.
VC04|Garden Sign Debate|Verdant Circuit|clear_day|Two garden signs disagree on the best watering time.|compare_moisture|Recheck local conditions.|The signs have rooted opinions.
VC05|Leaf Pattern|Verdant Circuit|breeze|Leaves reveal a repeating five-beat motion.|identify_period|Describe the period and variance.|Wind conducts the orchestra.
EF01|Dusty Thermometer|Ember Frontier|daylight|A dusty temperature display reads suspiciously high.|shade_and_remeasure|Compare protected and exposed readings.|The thermometer is feeling dramatic.
EF02|Caravan Loose Strap|Ember Frontier|caravan|A cargo strap is visibly loose before departure.|secure_load|Measure safe virtual cargo motion.|The crate feels held together emotionally.
EF03|Low-Gear Visitor|Ember Frontier|camp|A visitor brags that their rover can climb a wall.|compare_hill_load|Try an actual safe slope test.|The wall declines the invitation.
EF04|Sand Shelter Map|Ember Frontier|windy|An old shelter map is backwards.|check_reference|Match two unchanged landmarks.|Someone drew it facing the wrong way.
EF05|Snail Race Coach|Ember Frontier|race_day|A racing snail teaches smooth throttle control.|hold_constant_speed|Keep a steady speed for ten seconds.|The snail approves very slowly.
'''.strip()

FEATURES = [
('memory_of_machines','Machines remember experiments','Every tested machine retains a small summary: last alteration, measurement, two previous runs, and a subtle physical scar or patina.','record only explicit trusted trial events; preserve design ownership; sample bounded history','No invisible stat change; player sees exactly what was measured and which settings changed.','journal and blueprint persistence; 5-minute tests; opt-in patina; Pi cap 32 summaries'),
('rumor_engine','Rumors with evidence','NPCs talk about unverified phenomena until the player tests them. Rumors can be wrong, partially right or true, with a field guide correction.','region-scoped rumor state from authored hypotheses; source-identified claims only','The mystery is solved by observation, not by selecting the author-approved opinion.','authored false claims; distinct fact and fiction labels; no real-world misinformation'),
('friendly_fails','Interesting failures','A failed invention changes animation and NPC reactions rather than wiping resources. The next test is easier to read, not magically successful.','non-destructive attempt state; contextual reversible feedback','The player can fail repeatedly, laugh and improve without losing rare items.','six scripted error types; recovery; no dead-end progression'),
('acoustic_explorer','Quiet echo cartography','Survey caverns by placing bounded acoustic pingers and watching travel-time rings map safe routes.','prebaked or deterministic 2D ray probes on Pi','Players infer location from multiple measurements and see uncertainty cones.','subtitles and visual pulses; volume cap; no real sonar claims'),
('signal_weaver','Wires that tell stories','Visual logic nodes for timer, debounce, comparison, relay and manual override, feeding in-world machines.','compiled safe node graph; no code eval or GPIO','Changing a threshold has immediately observable consequences and visible feedback.','cycle detection, max nodes, hardware-safe only; Pi graph cap 64'),
('repair_not_replace','Repair economy','A broken machine can be fixed, salvaged or redesigned. No quest requires pointless resource extraction.','resource deltas ledger; part ownership; rollback','Players choose economical vs elegant vs accessible solutions with real tradeoffs.','no resource dupes; repeat/reload idempotency; save migrations'),
('forecast_with_uncertainty','Honest forecasts','Weather, machinery and trade predictions show model confidence and observable uncertainty ranges, not false prophecy.','bounded seeded world weather with visible input variables','Two models can disagree; correction raises understanding, not a hidden IQ stat.','never confuse simulated weather with real-world predictions'),
('storybook_horizons','World reacts with visible layers','Bridge traffic, bakery smoke, lantern lights, birds and garden growth appear after verified world events.','event-driven scene states; low-cost LOD replacements','Rewards feel tangible without spawning hundreds of independent NPC simulations.','idempotent state; visual validation; Explorer asset budgets'),
('two_inventors','Sequential family collaboration','A blueprint can be privately exported to the common Team Forge as a deliberate, reviewed snapshot with comments and alternatives.','explicit opt-in snapshot copy, no shared game account or cross-user reads','One sibling can improve a different hypothesis without overwriting the original.','audit trail, user-permission tests, no auto sharing'),
('rover_personality','Machines grow personality without AI dependency','Small authored reactions combine machine silhouette, paint scars and measured history. A slow safe rover feels proud, a twitchy racer sounds impatient.','deterministic cosmetic cues only; no model required','Character comes from physical behavior rather than intrusive canned narration.','disable chatter; no deceptive sentience claims'),
('secret_science','Hidden labs, not hidden paywalls','Exploration reveals optional short experiments, dioramas, weird tools and lore with readable clue chains.','authored rare triggers + discoverable hints + no opaque impossible conditions','Secrets reward attention, experimentation and humor; never block main quest.','accessible clue option; no mandatory timed reflex challenge'),
('mentor_as_colleague','ORBIT asks better questions','Optional offline guide helps form hypotheses, suggests one-variable tests and explains uncertainty without generating actions.','read-only local game context; fixed bounds; no shell/files/GPIO/network','Players feel like inventors, not quiz takers. The model never judges success.','offline scripted fallback, consent to local model, human review of all drafts')
]

def parse_table(table: str, expected: int) -> list[list[str]]:
    rows=[]
    for raw in table.splitlines():
        if not raw.strip() or raw.strip().startswith('#'): continue
        parts=[x.strip() for x in raw.split('|')]
        if len(parts)!=expected:
            raise ValueError(f'Expected {expected} pipe fields, got {len(parts)}: {raw[:100]}')
        rows.append(parts)
    return rows


def dump(name: str, value: dict) -> None:
    (DATA / name).write_text(json.dumps(value,indent=2,ensure_ascii=False)+'\n',encoding='utf-8')


def build() -> None:
    DATA.mkdir(exist_ok=True)
    DOCS.mkdir(exist_ok=True)
    npc_rows=[]
    for id_,name,region,role,greeting,hint,win,voice in NPCS:
        npc_rows.append({'id':'almanac.npc.'+id_, 'name':name,'region':region,'role':role,
            'voice_direction':voice,'dialogue':{'greeting':greeting,'subtle_hint':hint,'completion':win},
            'discovery_behavior':'approach with a world-visible reaction; no forced interruption',
            'implementation_status':'CONTENT_SPEC_NOT_RUNTIME_CONNECTED'})
    dump('npcs.json',{'schema':'wonderforge.expansion.npcs.v1','status':'CONTENT_SPEC_ONLY_NOT_RUNTIME_CONNECTED','npcs':npc_rows})
    npc_lookup={r['id'] for r in npc_rows}
    quests=[]
    region_ids={region:[] for region in REGION_ARCS}
    for row in parse_table(QUEST_LINES,18):
        (num,title,region,npc,hook,investigate,construct,metric,comparison,value,unit,deploy,alt_a,alt_b,fail,world,lesson,joke)=row
        id_='almanac.quest.'+num
        region_ids[region].append(id_)
        number=int(num)
        main=(number % 6 in (1,2,3,4))
        # All chapter story missions chain locally; optional missions unlock after mission 1.
        index=len(region_ids[region])-1
        if index==0:
            prereq=[] if region=='Founders Valley' else [list(region_ids.values())[list(region_ids.keys()).index(region)-1][3]]
        elif index<4: prereq=[region_ids[region][index-1]]
        else: prereq=[region_ids[region][0]]
        site_tag='site_'+num
        deploy_tag='world_'+num
        stages=[
          {'stage_id':'observe','title':'Investigate','objective':investigate,
           'event':{'type':'site_examined','source':'world_interaction','tag':site_tag},
           'feedback':'Record what you observed; claims need evidence.'},
          {'stage_id':'predict','title':'State a prediction','objective':'Write your own prediction and a reason before testing.',
           'event':{'type':'hypothesis_saved','source':'journal','tag':'hypothesis_'+num,'min_chars':12},
           'feedback':'Your prediction is a starting point, not a grade.'},
          {'stage_id':'test','title':'Build and measure','objective':construct,
           'event':{'type':'trial_recorded','source':'simulation','tag':'trial_'+num,
                     'metric':metric,'comparison':comparison,'target':float(value),'unit':unit},
           'alternative_event':{'type':'alternate_solution_verified','source':'world_objective','tag':'alternative_'+num},
           'feedback':'Record the raw measurement and what you changed.'},
          {'stage_id':'deploy','title':'Use the invention','objective':deploy,
           'event':{'type':'world_action_verified','source':'world_objective','tag':deploy_tag},
           'feedback':'The world changes after a verified interaction.'},
        ]
        quests.append({'id':id_,'title':title,'region':region,'kind':'chapter' if main else 'side',
            'chapter':REGION_ARCS[region][0],'npc_id':'almanac.npc.'+npc,
            'hook':hook,'mystery_thread':'The Impossible Almanac tracks an unreliable instrument network; evidence eventually reveals why.',
            'prerequisites':prereq,'recommended_player_min_minutes':12 if main else 6,
            'recommended_player_max_minutes':23 if main else 14,
            'learning_goal':lesson,'required_machine_task':construct,
            'valid_solution_families':[alt_a,alt_b],
            'stages':stages,'failure_forward':fail,
            'rewards':{'guild_reputation':12 if main else 4,'original_cosmetic_blueprint':'almanac.reward.blueprint.'+num,
                       'chapter_page':num in ('004','010','016','022','028','034'),'currency_items':[]},
            'persistent_world_change':world,
            'comedic_detail':joke,'accessibility':'Untimed learning; authored lower-mobility alternative; visible subtitles for audio.',
            'content_note':'All numerical target values are GAME DESIGN THRESHOLDS; verify and tune in Godot gameplay, not real-world ratings.',
            'implementation_status':'CONTENT_SPEC_NOT_RUNTIME_CONNECTED'})
    dump('quests.json',{'schema':'wonderforge.expansion.quests.v1','status':'CONTENT_SPEC_ONLY_NOT_RUNTIME_CONNECTED',
      'summary':{'quest_count':len(quests),'primary_chapters':6,'main_quests':24,'side_quests':12},'quests':quests})
    parts=[]
    for row in parse_table(PART_LINES,10):
        num,name,cat,res,mass,dims,family,mechanic,limit,humor=row
        dims=[float(v) for v in dims.split(',')]
        sockets=[{'id':'A','family':family,'position_m':[0,0,-dims[2]/2],'direction':[0,0,-1]},
                 {'id':'B','family':family,'position_m':[0,0,dims[2]/2],'direction':[0,0,1]}]
        parts.append({'id':'almanac.part.'+num,'name':name,'category':cat,'resource':res,'cost_units':max(1,round(float(mass)/5,1)),
            'mass_kg':float(mass),'dimensions_m':dims,'center_of_mass_local_m':[0,0,0],
            'sockets':sockets,'mechanic_intent':mechanic,'physics_caveat':limit,'humorous_detail':humor,
            'modeled_behavior':'PROPOSED_NEEDS_ENGINE_PHYSICS_TEST','license':'original-design-target',
            'implementation_status':'CONTENT_SPEC_NOT_RUNTIME_CONNECTED'})
    dump('parts.json',{'schema':'wonderforge.expansion.parts.v1','status':'CONTENT_SPEC_ONLY_NOT_RUNTIME_CONNECTED',
       'units':{'length':'m','mass':'kg'},'parts':parts})
    secrets=[]
    for row in parse_table(EGG_LINES,8):
        num,name,region,trigger,reveal,quote,cosmetic,guard=row
        secrets.append({'id':'almanac.secret.'+num,'name':name,'region':region,'hint_trigger_tag':trigger,
             'discovery':reveal,'line':quote,'optional_reward':cosmetic,'guardrail':guard,
             'progression_required':False,'completion_source':'verified_world_signal',
             'implementation_status':'CONTENT_SPEC_NOT_RUNTIME_CONNECTED'})
    dump('secrets.json',{'schema':'wonderforge.expansion.secrets.v1','status':'CONTENT_SPEC_ONLY_NOT_RUNTIME_CONNECTED','secrets':secrets})
    encounters=[]
    for row in parse_table(AMBIENT_LINES,8):
        num,name,region,condition,description,action,learning,quip=row
        encounters.append({'id':'almanac.encounter.'+num.lower(),'name':name,'region':region,
             'world_condition':condition,'scenario':description,'player_response_event':action,
             'observation_goal':learning,'playful_response':quip,
             'reward':'Small cosmetic feedback and journal story only; no grindable currency',
             'repeat_cooldown_game_days':3,'implementation_status':'CONTENT_SPEC_NOT_RUNTIME_CONNECTED'})
    dump('ambient_encounters.json',{'schema':'wonderforge.expansion.encounters.v1','status':'CONTENT_SPEC_ONLY_NOT_RUNTIME_CONNECTED','encounters':encounters})
    regions=[]
    for region,(chapter,mystery,palette,mechanics,change) in REGION_ARCS.items():
        regions.append({'name':region,'chapter_title':chapter,'mystery_hook':mystery,
          'art_direction':palette,'signature_mechanics':mechanics,
          'chapter_resolution_world_state':change,'quest_ids':region_ids[region],
          'implementation_status':'CONTENT_SPEC_NOT_RUNTIME_CONNECTED'})
    dump('regions.json',{'schema':'wonderforge.expansion.regions.v1','status':'CONTENT_SPEC_ONLY_NOT_RUNTIME_CONNECTED','regions':regions})
    features=[]
    for key,name,description,implementation,intent,acceptance in FEATURES:
        features.append({'id':'almanac.feature.'+key,'name':name,'pitch':description,
            'integration_approach':implementation,'player_experience':intent,
            'acceptance_gates':acceptance,
            'implementation_status':'FEATURE_PROPOSAL_NOT_RUNTIME_CONNECTED'})
    dump('system_features.json',{'schema':'wonderforge.expansion.system-features.v1','status':'FEATURE_PROPOSALS_NOT_RUNTIME_CONNECTED','features':features})
    # Story bible generated from authored content: full quests and unique stage design.
    mainlines=[f'# The Impossible Almanac — {len(quests)} quest production cards',
               'These are **authored implementation briefs**, not completed playable scenes. Each measurement target is a game-design threshold pending calibrated engine tests.','']
    for region,region_quests in region_ids.items():
        mainlines.extend([f'## {region} — {REGION_ARCS[region][0]}',''])
        for quest_id in region_quests:
            q=next(q for q in quests if q['id']==quest_id)
            mainlines.extend([f"### {q['id']} — {q['title']} ({q['kind']})",q['hook'],'',
              f"**Quest giver:** {next(n['name'] for n in npc_rows if n['id']==q['npc_id'])}. **Learning:** {q['learning_goal']}.",
              f"**Prerequisites:** {', '.join(q['prerequisites']) or 'regional entry'}.",'',
              '#### Player-facing scenes'])
            for stage in q['stages']:
                contract=stage['event']
                target=f" / {contract['metric']} {contract['comparison']} {contract['target']} {contract['unit']}" if stage['stage_id']=='test' else ''
                mainlines.append(f"- **{stage['title']}:** {stage['objective']} *(trusted event: {contract['type']} / {contract['tag']}{target})*")
            mainlines.extend(['','**Solution routes:** '+q['valid_solution_families'][0]+' **or** '+q['valid_solution_families'][1],
             '**Fail-forward:** '+q['failure_forward'],
             '**Persistent world change:** '+q['persistent_world_change'],
             '**Environmental comedy:** '+q['comedic_detail'],
             '**Acceptance:** Engine event gates must be emitted by the correct game subsystem, values actually measured, reward one-time only, reload stable, UI and alternative routes playtested.', ''])
    (DOCS/'QUEST-PRODUCTION-CARDS.md').write_text('\n'.join(mainlines)+'\n',encoding='utf-8')
    character_lines=['# Character and dialogue direction','Every line is original writing. Localize using the stable NPC IDs, preserve optional silence mode.','']
    for n in npc_rows:
        character_lines += [f"## {n['name']} — {n['region']}",n['role'],f"Voice: {n['voice_direction']}.",'',
          f"- Arrival: “{n['dialogue']['greeting']}”",
          f"- Hint: “{n['dialogue']['subtle_hint']}”",
          f"- After repair: “{n['dialogue']['completion']}”",'']
    (DOCS/'CHARACTER-AND-DIALOGUE.md').write_text('\n'.join(character_lines)+'\n',encoding='utf-8')
    secret_lines=['# Secrets, hidden jokes and discovery affordances','No secret is required for progression. Add hints and accessibility alternatives.','']
    for s in secrets:
        secret_lines += [f"## {s['id']}: {s['name']}",f"**Where:** {s['region']}. **Discover via:** `{s['hint_trigger_tag']}`.",s['discovery'],
          f"**Text:** “{s['line']}” **Reward:** {s['optional_reward']}.",f"**Guardrail:** {s['guardrail']}.",'']
    (DOCS/'EASTER-EGGS-CATALOG.md').write_text('\n'.join(secret_lines)+'\n',encoding='utf-8')
    part_lines=['# Expansion machine/part specifications','**Proposals only.** Distances and masses in SI, but functionality must be proven in engine. No real-world safety certification.','']
    for p in parts:
        part_lines += [f"## {p['id']}: {p['name']}",
             f"Type `{p['category']}`, material resource `{p['resource']}`, mass {p['mass_kg']} kg, dimensions {p['dimensions_m']} m, socket family `{p['sockets'][0]['family']}`.",
             p['mechanic_intent'],f"**Test limitation:** {p['physics_caveat']}",f"**Small joke:** {p['humorous_detail']}",'']
    (DOCS/'PART-CATALOG-CARDS.md').write_text('\n'.join(part_lines)+'\n',encoding='utf-8')
    challenge_lines=['# Ambient encounters and curious world reactions','These are event hook specifications; do not spawn uncontrolled physics on a Pi.','']
    for event in encounters:
        challenge_lines += [f"## {event['name']} — {event['region']}",
           f"At `{event['world_condition']}`, player can emit `{event['player_response_event']}`.",
           f"**Learning:** {event['observation_goal']}",f"**Response:** {event['playful_response']}",'']
    (DOCS/'AMBIENT-EVENT-CARDS.md').write_text('\n'.join(challenge_lines)+'\n',encoding='utf-8')
    from build_extras import build as build_extras
    build_extras()
    # Rebuild content manifest; excludes this manifest itself to avoid recursion.
    manifest=[]
    for path in sorted(DATA.glob('*.json')):
        if path.name == 'manifest.json': continue
        manifest.append({'file':str(path.relative_to(ROOT)), 'sha256':hashlib.sha256(path.read_bytes()).hexdigest(),
            'size_bytes':path.stat().st_size})
    (DATA/'manifest.json').write_text(json.dumps({'schema':'wonderforge.expansion.manifest.v1',
      'generated_files':manifest},indent=2)+'\n',encoding='utf-8')
    print(f'Generated {len(quests)} quests; {len(npc_rows)} NPCs; {len(parts)} parts; {len(secrets)} secrets; {len(encounters)} encounters; {len(features)} features.')

if __name__=='__main__': build()
