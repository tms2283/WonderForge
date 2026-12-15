extends RefCounted
class_name GenesisCampaign

# Authoritative story campaign, capability/part/area unlocks, engineering lessons, and world relics
# for WonderForge: Genesis ("The Resonance of the Loom").

const RANKS: Array[Dictionary] = [
	{"min_missions": 0, "title": "Apprentice", "badge": "I"},
	{"min_missions": 2, "title": "Tinkerer", "badge": "II"},
	{"min_missions": 4, "title": "Mechanist", "badge": "III"},
	{"min_missions": 6, "title": "Architect", "badge": "IV"},
	{"min_missions": 7, "title": "Navigator", "badge": "V"},
	{"min_missions": 8, "title": "Master Inventor", "badge": "VI"},
]

const ACTS: Array[Dictionary] = [
	{
		"act": 1,
		"title": "ACT I · THE SILENT WORKSHOP",
		"summary": "Founders' Valley runs on the Loom of Makers—an older network of waterwheels, hoists, bridge sensors, and the Observatory Orrery. After years of drifting calibrations, its conduits have gone cold. Start at Orrin's workshop bench by proving a working transmission and baseline rover telemetry."
	},
	{
		"act": 2,
		"title": "ACT II · ACROSS THE TURQUOISE GORGE",
		"summary": "Steward Maeve has sealed the Windward Causeway until someone proves a 420 kg supply cart can cross the damaged Ribbon Bridge—or demonstrates a dependable alternate ford downstream."
	},
	{
		"act": 3,
		"title": "ACT III · REKINDLING THE THREE GUILDS",
		"summary": "With the valley road open, three stalled guilds need working inventions—not guesses: Toma's gear-starved Millrace, Bram's counterbalanced Foundry hoist, and Suri's solar-balanced Living Terraces. Solve them in any order to energize the three copper Loom Conduits."
	},
	{
		"act": 4,
		"title": "ACT IV · SIGHTLINES OF THE GREAT ORRERY",
		"summary": "Iona at the Astral Observatory discovered why the valley's old Almanac tables drifted: rockslides misaligned the three brass Heliostat Mirrors. Complete a comparative ForgeRover study and triangulate the optical beam back into the Orrery."
	},
	{
		"act": 5,
		"title": "ACT V · THE SUNKEN LOOM VAULT",
		"summary": "Beyond the unsealed basalt gate lies the Founders' Resonance Hollow. Tune its acoustic harmonics to real valley measurements and reconcile Genesis with The Impossible Almanac."
	},
]

const STARTER_PARTS: Array[String] = [
	"struct.beam.wood",
	"struct.panel.wood",
	"struct.foundation",
	"struct.window",
	"cargo.container",
	"power.battery",
	"power.motor",
	"wheel.small",
]

const STARTER_GARAGE: Dictionary = {
	"frame": ["utility", "scout"],
	"motor": ["economy", "balanced"],
	"tire": ["road", "trail"],
	"suspension": ["comfort", "allterrain"],
	"gearbox": ["balanced"],
	"battery": ["light", "standard"],
}

const STARTER_BLUEPRINTS: Array[String] = ["bp_workshop_drive"]

const CAPABILITIES: Array[Dictionary] = [
	{
		"id": "cap_workbench",
		"title": "Spatial Workbench & Contact Scan",
		"unlock_mission": "starter",
		"summary": "Snap structural and mechanical pieces cleanly ([B]) and audit MachineGraph connectivity & mass ([I])."
	},
	{
		"id": "cap_physics_sim",
		"title": "Live Physics Simulator & Blueprint Guide",
		"unlock_mission": "m1_workshop_bench",
		"summary": "Compile assemblies into real Godot RigidBody3D clusters and Joint3D motors ([P]), or project 3D Blueprint guides ([H])."
	},
	{
		"id": "cap_field_scanner",
		"title": "Engineering Field Scanner",
		"unlock_mission": "m2_rover_calibration",
		"summary": "Toggle your optical survey lens ([V] / [F4]) to inspect surface friction, slope grade, Loom conduit power, and nearby Founder Relics."
	},
	{
		"id": "cap_windward_pass",
		"title": "Windward Causeway Clearance",
		"unlock_mission": "m3_ribbon_gorge",
		"summary": "Cross the Ribbon Bridge or River Ford into the Windward highlands, unlocking steel truss fabrication and the Astral Observatory climb."
	},
	{
		"id": "cap_torque_drivetrain",
		"title": "Mechanist Gear & Torque Suite",
		"unlock_mission": "m4_millrace_gears",
		"summary": "Unlocks gear trains, pulleys, belts, water turbines, plus Climb gearing and Torque motors in the Rover Garage."
	},
	{
		"id": "cap_foundry_hydraulics",
		"title": "Hydraulic Hoist & Foundry Supercharge",
		"unlock_mission": "m5_foundry_hoist",
		"summary": "Unlocks hinges, pistons, springs, sliders, Mud tires, Sport suspension, and rapid Foundry charging."
	},
	{
		"id": "cap_solar_trickle",
		"title": "Solar Telemetry & Trickle-Charge",
		"unlock_mission": "m6_verdant_balance",
		"summary": "Unlocks solar arrays, logic switches, timers, proximity/speed sensors, Extended batteries, and passive sunlight recharge for ForgeRover."
	},
	{
		"id": "cap_vault_resonance",
		"title": "Loom Vault Access & Master Overdrive",
		"unlock_mission": "m7_astral_orrery",
		"summary": "Unseals the northern Basalt Resonance Hollow; completing Act V grants Master Overdrive efficiency (+15% range) and all 42 parts."
	},
]

const MISSIONS: Array[Dictionary] = [
	{
		"id": "m1_workshop_bench",
		"act": 1,
		"title": "01 · The Silent Workshop",
		"npc_id": "orrin",
		"npc_name": "Orrin",
		"landmark": "Founders' Workshop",
		"story_hook": "Orrin repaired the ForgeRover's frame, but the Workshop's crystal relay and test rig are dead. Prove a connected span or a live motorized axle assembly.",
		"objective": "Speak with Orrin ([E]), activate the Workshop Crystal, then either connect 3 beams into a 7 m span OR build & simulate ([P]) a Powered Axle Rig on the Workshop Pad.",
		"unlock_summary": "Unlocks Live Physics Simulator ([P]), Blueprint Guide ([H]), Strut/Axle/Bearing/Rotor parts, and Lesson 01.",
		"parts": ["struct.strut", "motion.axle", "motion.bearing", "vehicle.rotor"],
		"garage": {},
		"blueprints": ["bp_workshop_drive"],
		"lessons": ["lesson_load_and_drive"],
		"prereqs": [],
	},
	{
		"id": "m2_rover_calibration",
		"act": 1,
		"title": "02 · Measure Before You Drive",
		"npc_id": "orrin",
		"npc_name": "Orrin",
		"landmark": "Proving Grounds",
		"story_hook": "Orrin refuses to trust guesswork on the gorge road. Run a baseline trial in the Proving Grounds with a written hypothesis so you can measure traction and speed.",
		"objective": "Board ForgeRover ([E]), open the Garage ([G]), enter a hypothesis, and finish 1 Proving Grounds circuit.",
		"unlock_summary": "Unlocks Engineering Field Scanner ([V] / [F4]), Large Wheel, Seat & Hitch parts, and Lesson 02.",
		"parts": ["wheel.large", "vehicle.seat", "cargo.hitch"],
		"garage": {},
		"blueprints": [],
		"lessons": ["lesson_traction_variables"],
		"prereqs": ["m1_workshop_bench"],
	},
	{
		"id": "m3_ribbon_gorge",
		"act": 2,
		"title": "03 · Across the Turquoise Gorge",
		"npc_id": "maeve",
		"npc_name": "Maeve",
		"landmark": "The Ribbon Bridge",
		"story_hook": "A 4.5 m gap separates the village from the Windward Ascent. Steward Maeve demands empirical load proof for the 420 kg supply cart—or an alternative river crossing.",
		"objective": "Talk to Maeve ([E]), record a hypothesis, and pass the 420 kg Bridge Load Test (build connected beams in the gap) OR cross the stepped River Ford.",
		"unlock_summary": "Opens Windward Causeway, Steel Beams, Tower Supports, Ropes, Open Chassis, Bridge Blueprint, and Lesson 03.",
		"parts": ["struct.beam.steel", "struct.tower", "motion.rope", "struct.chassis"],
		"garage": {},
		"blueprints": ["bp_truss_span"],
		"lessons": ["lesson_bridge_loads"],
		"prereqs": ["m2_rover_calibration"],
	},
	{
		"id": "m4_millrace_gears",
		"act": 3,
		"title": "04 · The Stalled Millrace",
		"npc_id": "toma",
		"npc_name": "Toma",
		"landmark": "Waterwheel Mill",
		"story_hook": "Toma's grain hopper stalls under autumn river flow because its 1:1 drive belt lacks low-end torque. Match sluice flow and gear reduction to restore steady torque.",
		"objective": "Speak with Toma at the Waterwheel Mill, then calibrate the Millrace Sluice & Gearhouse Rig ([E]) to hit >= 180 N·m without stalling or flooding (or spin a geared rig on the Mill Pad).",
		"unlock_summary": "Unlocks Mechanist Rank, Gears (8T/16T/32T), Pulley, Belt, Turbine, Climb Gearbox & Torque Motor, Conduit #1, and Lesson 04.",
		"parts": ["motion.gear8", "motion.gear16", "motion.gear32", "motion.pulley", "motion.belt", "power.turbine"],
		"garage": {"motor": ["torque"], "gearbox": ["climb"]},
		"blueprints": ["bp_gear_reducer"],
		"lessons": ["lesson_gear_ratios"],
		"prereqs": ["m3_ribbon_gorge"],
	},
	{
		"id": "m5_foundry_hoist",
		"act": 3,
		"title": "05 · The Counterbalanced Hoist",
		"npc_id": "bram",
		"npc_name": "Bram",
		"landmark": "Copperglass Foundry",
		"story_hook": "Bram refuses to burn coal to force the Foundry flywheel. Help him prove an anchored hydraulic or hinged hoist rig capable of lifting crucibles cleanly.",
		"objective": "Speak with Bram at Copperglass Foundry, then build & simulate ([P]) an anchored Hydraulic/Hinged Lift Assembly on the Foundry Invention Pad.",
		"unlock_summary": "Unlocks Architect Rank, Hinge, Piston, Spring, Slider, Steering & Brake parts, Mud Tires, Sport Suspension, Conduit #2, and Lesson 05.",
		"parts": ["motion.hinge", "motion.piston", "motion.spring", "motion.slider", "vehicle.steering", "vehicle.brake"],
		"garage": {"tire": ["mud"], "suspension": ["sport"]},
		"blueprints": ["bp_hydraulic_crane"],
		"lessons": ["lesson_levers_hydraulics"],
		"prereqs": ["m3_ribbon_gorge"],
	},
	{
		"id": "m6_verdant_balance",
		"act": 3,
		"title": "06 · The Garden of Maybe",
		"npc_id": "suri",
		"npc_name": "Suri",
		"landmark": "Verdant Living Lab",
		"story_hook": "Continuous pumping drains the wetland pond while starved terraces wilt. Suri needs a solar-buffered duty controller that balances crop hydration with pond ecology.",
		"objective": "Talk to Suri at the Living Grove, then tune the Solar-Hydro Controller ([E]) so Terrace Hydration >= 80% while Pond Reserve stays >= 65%.",
		"unlock_summary": "Unlocks Systems Engineer Rank, Solar Panel, Work Light, Switches, Timers, Sensors, Float, Extended Battery, Solar Rover Charge, Conduit #3, and Lesson 06.",
		"parts": ["power.solar", "power.lamp", "control.switch", "control.timer", "control.sensor.speed", "control.sensor.proximity", "control.lever", "vehicle.float"],
		"garage": {"battery": ["extended"]},
		"blueprints": ["bp_solar_relay"],
		"lessons": ["lesson_solar_hysteresis"],
		"prereqs": ["m3_ribbon_gorge"],
	},
	{
		"id": "m7_astral_orrery",
		"act": 4,
		"title": "07 · Sightlines of the Great Orrery",
		"npc_id": "iona",
		"npc_name": "Iona",
		"landmark": "Astral Observatory",
		"story_hook": "Three guild conduits are rekindled, yet the Great Orrery still drifts. Realign the three Heliostat Mirrors around the Observatory and verify comparative rover telemetry.",
		"objective": "Speak with Iona, log >= 2 comparative Proving Grounds runs in [J], and rotate all 3 Observatory Mirrors ([E]) until the 3D optical beam strikes the Orrery core.",
		"unlock_summary": "Unlocks Navigator Rank, Offroad/Caster/Propeller parts (all 42!), Racer Frame, Speed Gearbox, Sunken Loom Vault Gate, and Lesson 07.",
		"parts": ["wheel.offroad", "wheel.caster", "vehicle.propeller"],
		"garage": {"frame": ["racer"], "gearbox": ["speed"]},
		"blueprints": [],
		"lessons": ["lesson_optics_triangulation"],
		"prereqs": ["m4_millrace_gears", "m5_foundry_hoist", "m6_verdant_balance"],
	},
	{
		"id": "m8_sunken_loom",
		"act": 5,
		"title": "08 · The Resonance of the Loom",
		"npc_id": "iona",
		"npc_name": "Founders' Charter",
		"landmark": "Sunken Loom Vault",
		"story_hook": "Enter the unsealed northern Basalt Hollow. Harmonize the three Resonance Pillars and calibrate the Master Loom Core to replace rigid Almanac guesses with living measurements.",
		"objective": "Walk/drive into the Sunken Loom Vault (18, -64), tune all 3 Resonance Pillars ([E]) to harmonic lock, and inspect the Founders' Master Core.",
		"unlock_summary": "Unlocks Master Inventor Rank, Master Loom Overdrive (+15% Rover efficiency), Final Blueprint, Lesson 08, and full Almanac Archive link.",
		"parts": [],
		"garage": {},
		"blueprints": ["bp_loom_beacon"],
		"lessons": ["lesson_uncertainty"],
		"prereqs": ["m7_astral_orrery"],
	},
]

const LESSONS: Array[Dictionary] = [
	{
		"id": "lesson_load_and_drive",
		"title": "01 · Load Paths & Motorized Joints",
		"concept": "Connectivity, Anchoring & Torque Transmission",
		"principle": "Force only travels through physical connections. A floating beam transfers zero load, and a motor bolted rigidly to a wheel cannot spin until an axle joint lets the shaft rotate relative to the housing.",
		"model_note": "Game model: MachineGraph welds 'stud' edges into rigid RigidBody3D clusters and converts 'axle' / 'hinge' edges into real Godot HingeJoint3D constraints.",
	},
	{
		"id": "lesson_traction_variables",
		"title": "02 · Friction Circles & Controlled Variables",
		"concept": "Tire Grip, Mass & Single-Variable Testing",
		"principle": "Changing motor, tires, and gearing all at once hides what actually improved lap time. Hold five variables constant and change one at a time—then compare wheel slip against acceleration.",
		"model_note": "Game model: Custom raycast suspension clamps total lateral + longitudinal force to normal_force * tire_grip * surface_multiplier.",
	},
	{
		"id": "lesson_bridge_loads",
		"title": "03 · Compression, Tension & Redundancy",
		"concept": "Span Continuity & Engineering Trade-offs",
		"principle": "A single short plank suspended mid-gap fails because gravity creates bending moment with no abutment reaction path. Reliable infrastructure also values alternate routes when primary spans close.",
		"model_note": "Game model: Ribbon Bridge evaluation checks both MachineGraph connectivity and abutment-to-abutment geometric span across the carriage lane.",
	},
	{
		"id": "lesson_gear_ratios",
		"title": "04 · Mechanical Advantage & Gear Ratios",
		"concept": "Torque vs. Angular Velocity Conservation",
		"principle": "Driving a large 32-tooth gear with a small 8-tooth pinion multiplies output torque by 4x while dividing shaft speed by 4x (minus friction losses). Power cannot be created from thin air.",
		"model_note": "Game model: Millrace output computes P = flow_power * eff and tau = P / omega, stalling if load torque exceeds geared shaft torque.",
	},
	{
		"id": "lesson_levers_hydraulics",
		"title": "05 · Moments, Counterweights & Hydraulics",
		"concept": "Static Equilibrium & Pascal Force Multiplication",
		"principle": "Torque equals force times lever arm (tau = r x F). Counterweighting a hoist shifts the combined center of mass inside the stone footing footprint so heavy loads lift without tipping.",
		"model_note": "Game model: Hydraulic piston joints apply force-clamped actuation along the cylinder axis with gravity compensation up to max_force.",
	},
	{
		"id": "lesson_solar_hysteresis",
		"title": "06 · Energy Budgets & Hysteresis",
		"concept": "Solar Incidence, Buffering & Ecological Equilibrium",
		"principle": "Peak solar power occurs only when collector normals face the sun. Pairing a battery buffer with duty-cycle hysteresis keeps irrigation steady without exhausting living reservoirs.",
		"model_note": "Game model: Collector output scales with cos(sun_elevation - panel_tilt) and integrates daily inflow vs pump draw.",
	},
	{
		"id": "lesson_optics_triangulation",
		"title": "07 · Law of Reflection & Triangulation",
		"concept": "Angle of Incidence = Angle of Reflection",
		"principle": "Rotating a mirror by theta rotates the reflected ray by 2*theta. Survey networks rely on physical sightlines—when an anchor shifts, every downstream bearing drifts until recalibrated.",
		"model_note": "Game model: Observatory mirrors reflect live PhysicsDirectSpaceState3D rays across plaza stations into the Orrery prism.",
	},
	{
		"id": "lesson_uncertainty",
		"title": "08 · Measurement Uncertainty vs. False Certainty",
		"concept": "Empirical Science & Living Models",
		"principle": "The Impossible Almanac failed not because physics changed, but because rigid constants ignored drift, wear, and error bars. Honest engineering publishes calibrated uncertainty and re-tests.",
		"model_note": "Continuing expedition: Enter The Impossible Almanac ([F3]) to reconcile all six external biomes with real field instruments.",
	},
]

const RELICS: Array[Dictionary] = [
	{
		"id": "relic_waterfall_plunge",
		"title": "Spillway Benchmark Cairn",
		"location": "Waterfall Plunge Ledge",
		"pos": Vector2(-34.5, -45.5),
		"lore": "Chiseled into the basalt shelf in Year 12: 'River flow drops 18% every August. Fixed sluice stops are a recipe for stalled wheels.'",
		"note": "Founder Survey Note: Early builders knew seasonal flow varied—later generations forgot to adjust the stops.",
		"reward": {"copper": 4, "stone": 4},
		"blueprint": "",
	},
	{
		"id": "relic_mirror_lake",
		"title": "Limnologist's Sighting Post",
		"location": "Reflecting Lake Shore",
		"pos": Vector2(-66.0, 54.0),
		"lore": "Brass tide rings mark seven decades of waterlines. Every drought year, the Living Grove terraces needed tighter pump hysteresis.",
		"note": "Survey Log: Healthy wetlands absorb flood surges and stabilize ground moisture across the entire south valley.",
		"reward": {"glass": 4, "timber": 5},
		"blueprint": "",
	},
	{
		"id": "relic_quarry_crest",
		"title": "Bridgewright's Load Ledger",
		"location": "East Quarry Overlook",
		"pos": Vector2(44.0, -5.0),
		"lore": "Maeve's grandmother signed this plate: 'Never approve a span by eye alone. Roll test mass onto the midspan and measure deflection.'",
		"note": "Structural Principle: Visual symmetry hides unanchored joints; physical testing exposes them.",
		"reward": {"alloy": 5, "stone": 5},
		"blueprint": "",
	},
	{
		"id": "relic_bridge_arch",
		"title": "Gorge Abutment Datum",
		"location": "Ribbon Bridge South Bank",
		"pos": Vector2(-18.5, -2.5),
		"lore": "A brass datum pin reads '4.50 m CLEAR SPAN · 420 kg CART RATING'. Before the failure, supply wagons crossed daily at dawn.",
		"note": "Datum Marker: Longitudinal span >= 3.8 m across both abutments restores safe carriage load paths.",
		"reward": {"timber": 6, "copper": 3},
		"blueprint": "",
	},
	{
		"id": "relic_mill_loft",
		"title": "Millwright's Tooth Gauge",
		"location": "Millrace Headgate Bank",
		"pos": Vector2(-14.0, -20.5),
		"lore": "Stamped brass template comparing 8-, 16-, and 32-tooth involute profiles: 'Speed wins races; reduction turns stone.'",
		"note": "Gear Principle: Multiply torque by driving a larger gear from a smaller pinion.",
		"reward": {"alloy": 4, "copper": 4},
		"blueprint": "",
	},
	{
		"id": "relic_foundry_ridge",
		"title": "Bram's Equilibrium Plaque",
		"location": "Foundry High Ridge",
		"pos": Vector2(76.0, -28.0),
		"lore": "Engraved with a crane moment diagram: 'Before you double the furnace fire, check whether a counterweight solves the lift for free.'",
		"note": "Equilibrium Principle: Balancing moments around the pivot cuts actuator strain dramatically.",
		"reward": {"alloy": 6, "rubber": 4},
		"blueprint": "",
	},
	{
		"id": "relic_grove_canopy",
		"title": "Botanical Conduit Marker",
		"location": "Verdant Terrace Overlook",
		"pos": Vector2(-32.5, 38.5),
		"lore": "Ceramic tablet wrapped in moss: 'Solar watts peak near noon; reed roots drink steady. Let storage bridge the gap.'",
		"note": "Ecology Principle: Buffer intermittent supply instead of oversizing extraction.",
		"reward": {"glass": 4, "energy": 3},
		"blueprint": "",
	},
	{
		"id": "relic_observatory_rim",
		"title": "Iona's Drift Almanac",
		"location": "Observatory West Rim",
		"pos": Vector2(-74.0, -45.0),
		"lore": "A weathered brass plate listing 19 years of solar bearing residuals—proving the Observatory hill settled 1.4 degrees after old tremors.",
		"note": "Calibration Principle: Even stone mountains move slowly; fixed tables go stale.",
		"reward": {"glass": 5, "energy": 4},
		"blueprint": "",
	},
	{
		"id": "relic_proving_crest",
		"title": "Canyon Traction Marker",
		"location": "Proving Grounds South Crest",
		"pos": Vector2(46.0, 76.0),
		"lore": "Skid-test notes from early ForgeRover prototypes: 'Soft mud tires climb limestone grades that spin slick road rubber dry.'",
		"note": "Vehicle Principle: Tire grip limits maximum usable motor torque before wheelspin.",
		"reward": {"rubber": 6, "alloy": 4},
		"blueprint": "",
	},
	{
		"id": "relic_vault_charter",
		"title": "The Founders' Loom Charter",
		"location": "Sunken Loom Vault",
		"pos": Vector2(18.0, -68.5),
		"lore": "Carved across the central basalt stele: 'Any machine may fail. Only an inventor who measures, revises, and records the margin keeps the valley safe.'",
		"note": "Core Philosophy: Measurement uncertainty is not weakness—it is how complex worlds stay trustworthy.",
		"reward": {"energy": 6, "alloy": 8, "copper": 8},
		"blueprint": "",
	},
]

static func completed_map(story_flags: Dictionary, visited: Dictionary) -> Dictionary:
	var done: Dictionary = {}
	var m1 := bool(story_flags.get("workshop", false)) and (
		bool(story_flags.get("constructed", false)) or bool(visited.get("quest.m1_workshop_bench", false))
	)
	if m1:
		done["m1_workshop_bench"] = true
	var m2 := bool(visited.get("quest.m2_rover_calibration", false))
	if m2:
		done["m2_rover_calibration"] = true
	var m3 := bool(story_flags.get("windward_unlocked", false)) or bool(story_flags.get("bridge_repaired", false)) or bool(story_flags.get("ford_detour_crossed", false)) or bool(visited.get("quest.m3_ribbon_gorge", false))
	if m3:
		done["m3_ribbon_gorge"] = true
	for mid in ["m4_millrace_gears", "m5_foundry_hoist", "m6_verdant_balance", "m7_astral_orrery", "m8_sunken_loom"]:
		if bool(visited.get("quest." + mid, false)) or bool(story_flags.get(mid, false)):
			done[mid] = true
	return done

static func completed_count(story_flags: Dictionary, visited: Dictionary) -> int:
	return completed_map(story_flags, visited).size()

static func inventor_rank(story_flags: Dictionary, visited: Dictionary) -> Dictionary:
	var n := completed_count(story_flags, visited)
	var chosen := RANKS[0]
	for r in RANKS:
		if n >= int(r["min_missions"]):
			chosen = r
	return {"rank": chosen["title"], "badge": chosen["badge"], "completed": n, "total": MISSIONS.size()}

static func current_act(story_flags: Dictionary, visited: Dictionary) -> Dictionary:
	var done := completed_map(story_flags, visited)
	if bool(done.get("m8_sunken_loom", false)) or bool(done.get("m7_astral_orrery", false)):
		return ACTS[4]
	if bool(done.get("m4_millrace_gears", false)) and bool(done.get("m5_foundry_hoist", false)) and bool(done.get("m6_verdant_balance", false)):
		return ACTS[3]
	if bool(done.get("m3_ribbon_gorge", false)):
		return ACTS[2]
	if bool(done.get("m2_rover_calibration", false)):
		return ACTS[1]
	return ACTS[0]

static func is_mission_unlocked(mission_id: String, story_flags: Dictionary, visited: Dictionary) -> bool:
	var done := completed_map(story_flags, visited)
	for m in MISSIONS:
		if str(m["id"]) == mission_id:
			for pre in m.get("prereqs", []):
				if not bool(done.get(str(pre), false)):
					return false
			return true
	return false

static func unlocked_parts(story_flags: Dictionary, visited: Dictionary) -> Dictionary:
	var done := completed_map(story_flags, visited)
	var out: Dictionary = {}
	for pid in STARTER_PARTS:
		out[pid] = true
	for m in MISSIONS:
		if bool(done.get(str(m["id"]), false)):
			for pid in m.get("parts", []):
				out[str(pid)] = true
	return out

static func unlock_reason_for_part(part_id: String) -> String:
	if part_id in STARTER_PARTS:
		return "Starter Apprentice Kit"
	for m in MISSIONS:
		if part_id in m.get("parts", []):
			return "Complete %s (%s)" % [str(m["title"]), str(m["landmark"])]
	return "Discover in Founders' Valley"

static func unlocked_garage_options(story_flags: Dictionary, visited: Dictionary) -> Dictionary:
	var done := completed_map(story_flags, visited)
	var out: Dictionary = {}
	for slot in STARTER_GARAGE.keys():
		out[slot] = (STARTER_GARAGE[slot] as Array).duplicate()
	for m in MISSIONS:
		if bool(done.get(str(m["id"]), false)):
			var g_map: Dictionary = m.get("garage", {})
			for slot in g_map.keys():
				var arr: Array = out.get(slot, [])
				for opt in g_map[slot]:
					if not arr.has(opt):
						arr.append(opt)
				out[slot] = arr
	return out

static func garage_unlock_hint(slot: String, opt: String) -> String:
	if opt in STARTER_GARAGE.get(slot, []):
		return ""
	for m in MISSIONS:
		var g_map: Dictionary = m.get("garage", {})
		if opt in g_map.get(slot, []):
			return str(m["title"])
	return "Story Progression"

static func unlocked_capabilities(story_flags: Dictionary, visited: Dictionary) -> Dictionary:
	var done := completed_map(story_flags, visited)
	var out: Dictionary = {"cap_workbench": true}
	for c in CAPABILITIES:
		var um := str(c.get("unlock_mission", ""))
		if um == "starter" or bool(done.get(um, false)):
			out[str(c["id"])] = true
	return out

static func unlocked_blueprints(story_flags: Dictionary, visited: Dictionary) -> Array[String]:
	var done := completed_map(story_flags, visited)
	var out: Array[String] = STARTER_BLUEPRINTS.duplicate()
	for m in MISSIONS:
		if bool(done.get(str(m["id"]), false)):
			for bp in m.get("blueprints", []):
				if not out.has(str(bp)):
					out.append(str(bp))
	return out

static func unlocked_lessons(story_flags: Dictionary, visited: Dictionary) -> Array[Dictionary]:
	var done := completed_map(story_flags, visited)
	var lesson_ids: Dictionary = {}
	for m in MISSIONS:
		if bool(done.get(str(m["id"]), false)):
			for lid in m.get("lessons", []):
				lesson_ids[str(lid)] = true
	var out: Array[Dictionary] = []
	for l in LESSONS:
		if bool(lesson_ids.get(str(l["id"]), false)):
			out.append(l)
	return out

static func relic_by_id(relic_id: String) -> Dictionary:
	for r in RELICS:
		if str(r["id"]) == relic_id:
			return r
	return {}

static func get_mission(mission_id: String) -> Dictionary:
	for m in MISSIONS:
		if str(m["id"]) == mission_id:
			return m
	return {}

static func discovered_relic_count(visited: Dictionary) -> int:
	var n := 0
	for r in RELICS:
		if bool(visited.get("relic." + str(r["id"]), false)):
			n += 1
	return n
