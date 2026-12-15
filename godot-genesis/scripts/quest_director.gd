extends Node
class_name GenesisQuestDirector

signal quest_state_changed
signal dialogue_requested(speaker: String, title: String, body: String, choices: Array[Dictionary])
signal world_notice(text: String)

const SCAN := preload("res://scripts/assembly_scan.gd")
const GRAPH := preload("res://scripts/machine_graph.gd")
const NPC_SCRIPT := preload("res://scripts/npc_character.gd")
const CAMPAIGN := preload("res://scripts/campaign_registry.gd")

var orrin_npc: GenesisNPCCharacter
var maeve_npc: GenesisNPCCharacter
var toma_npc: GenesisNPCCharacter
var bram_npc: GenesisNPCCharacter
var suri_npc: GenesisNPCCharacter
var iona_npc: GenesisNPCCharacter

var bridge_hypothesis: String = "Continuous 2+ connected beams (>= 3.8 m) across the gap will carry the 420 kg supply cart."
var _cart_phase: String = "idle" # idle | testing_fail | testing_pass | shuttle
var _cart_clock: float = 0.0
var _shuttle_clock: float = 0.0
var _pending_fail_reason: String = ""
var _pending_eval: Dictionary = {}

var _landscape: GenesisLandscape
var _builder: GenesisWorldBuilder
var _journal: GenesisEngineeringJournal
var _audio: GenesisAudioDirector
var _contraptions: Node3D
var _story_flags: Dictionary = {}
var _resources: Dictionary = {}
var _visited: Dictionary = {}

func bind(
	landscape: GenesisLandscape,
	builder: GenesisWorldBuilder,
	journal: GenesisEngineeringJournal,
	audio: GenesisAudioDirector,
	story_flags: Dictionary,
	resources: Dictionary,
	visited: Dictionary = {},
	contraptions: Node3D = null
) -> void:
	_landscape = landscape
	_builder = builder
	_journal = journal
	_audio = audio
	_story_flags = story_flags
	_resources = resources
	_visited = visited
	_contraptions = contraptions

func spawn_npcs(parent: Node3D, player: Node3D) -> void:
	if _landscape == null:
		return
	orrin_npc = _spawn_one(parent, player, "orrin", "Orrin", "Workshop Tinkerer", Vector2(6.2, 11.4), -0.45)

	var d := GenesisLandscape._bridge_dir()
	var perp := Vector2(-d.y, d.x)
	var m_xy := GenesisLandscape.BRIDGE_CENTER - d * 15.8 - perp * 2.5
	maeve_npc = _spawn_one(parent, player, "maeve", "Maeve", "Bridge Steward", m_xy, atan2(-d.x, -d.y) + 0.35)

	toma_npc = _spawn_one(parent, player, "toma", "Toma", "Millrace Hydraulician", Vector2(-12.8, -20.5), 0.35)
	bram_npc = _spawn_one(parent, player, "bram", "Bram", "Forge Master", Vector2(57.5, -31.5), -0.45)
	suri_npc = _spawn_one(parent, player, "suri", "Suri", "Botanical Ecologist", Vector2(-32.8, 31.8), 2.45)
	iona_npc = _spawn_one(parent, player, "iona", "Iona", "Astral Cartographer", Vector2(-53.5, -31.8), 0.25)

func _spawn_one(parent: Node3D, player: Node3D, id_str: String, full_name: String, role: String, pos2: Vector2, yaw: float) -> GenesisNPCCharacter:
	var npc: GenesisNPCCharacter = NPC_SCRIPT.new()
	npc.setup(id_str, full_name, role, yaw)
	npc.position = Vector3(pos2.x, _landscape.height_at(pos2.x, pos2.y), pos2.y)
	npc.look_target = player
	parent.add_child(npc)
	return npc

func nearest_interaction(player_pos: Vector3) -> Dictionary:
	var best: Dictionary = {}
	var best_d := 999.0
	var candidates := [
		{"node": orrin_npc, "kind": "npc_orrin", "r": 6.0, "prompt": "E  /  TALK TO ORRIN (WORKSHOP TINKERER)"},
		{"node": maeve_npc, "kind": "npc_maeve", "r": 6.2, "prompt": "E  /  TALK TO MAEVE (BRIDGE STEWARD)"},
		{"node": toma_npc, "kind": "npc_toma", "r": 6.0, "prompt": "E  /  TALK TO TOMA (MILLRACE HYDRAULICIAN)"},
		{"node": bram_npc, "kind": "npc_bram", "r": 6.0, "prompt": "E  /  TALK TO BRAM (FORGE MASTER)"},
		{"node": suri_npc, "kind": "npc_suri", "r": 6.0, "prompt": "E  /  TALK TO SURI (BOTANICAL ECOLOGIST)"},
		{"node": iona_npc, "kind": "npc_iona", "r": 6.0, "prompt": "E  /  TALK TO IONA (ASTRAL CARTOGRAPHER)"},
	]
	for item in candidates:
		var npc: Node3D = item["node"] as Node3D
		if npc != null and is_instance_valid(npc):
			var d_n := player_pos.distance_to(npc.global_position)
			if d_n < float(item["r"]) and d_n < best_d:
				best_d = d_n
				best = {"kind": str(item["kind"]), "dist": d_n, "prompt": str(item["prompt"])}
	if _landscape != null and _landscape.bridge_lever_pos.length_squared() > 1.0:
		var d_l := player_pos.distance_to(_landscape.bridge_lever_pos)
		if d_l < 5.2 and d_l < best_d:
			best_d = d_l
			best = {"kind": "bridge_lever", "dist": d_l, "prompt": "E  /  RUN RIBBON BRIDGE LOAD TEST (420 kg CART)"}
	return best

func complete_mission(mission_id: String, detail_note: String = "") -> bool:
	if bool(_visited.get("quest." + mission_id, false)):
		return false
	_visited["quest." + mission_id] = true
	if mission_id == "m1_workshop_bench":
		_story_flags["constructed"] = true
	var m := CAMPAIGN.get_mission(mission_id)
	var reward_parts: Array = m.get("parts", [])
	_resources["alloy"] = int(_resources.get("alloy", 0)) + 4
	_resources["timber"] = int(_resources.get("timber", 0)) + 4
	_resources["copper"] = int(_resources.get("copper", 0)) + 2
	if _journal != null:
		var msg := detail_note if not detail_note.is_empty() else str(m.get("unlock_summary", "Mission milestone completed."))
		_journal.add_field_note(
			"mission_" + mission_id,
			"%s — %s" % [str(m.get("title", mission_id)), msg],
			str(m.get("objective", "")),
			true
		)
	if _contraptions != null:
		_contraptions.call("refresh_visuals", CAMPAIGN.completed_map(_story_flags, _visited))
	if _audio != null:
		_audio.play_cue("load_pass")
	var rank_info := CAMPAIGN.inventor_rank(_story_flags, _visited)
	world_notice.emit("MISSION COMPLETE: %s · %d Parts Unlocked · Rank: %s!" % [
		str(m.get("title", mission_id)),
		reward_parts.size(),
		str(rank_info.get("rank", "Inventor"))
	])
	quest_state_changed.emit()
	return true

func discover_relic(relic: Dictionary) -> bool:
	var rid := str(relic.get("id", ""))
	if rid.is_empty():
		return false
	var flag_key := "relic." + rid
	if bool(_visited.get(flag_key, false)):
		return false
	_visited[flag_key] = true
	var rew: Dictionary = relic.get("reward", {})
	for k in rew.keys():
		var rk := str(k)
		_resources[rk] = int(_resources.get(rk, 0)) + int(rew[k])
	if _journal != null:
		_journal.add_field_note(
			"relic_" + rid,
			"Survey Relic [%s]: %s" % [str(relic.get("title", rid)), str(relic.get("lore", ""))],
			str(relic.get("note", "")),
			true
		)
	if _contraptions != null:
		_contraptions.call("sync_relics_from_visited", _visited)
	if _audio != null:
		_audio.play_cue("quest_chime")
	var found_n := CAMPAIGN.discovered_relic_count(_visited)
	world_notice.emit("SURVEY RELIC DISCOVERED (%d / %d): %s — %s" % [
		found_n, CAMPAIGN.RELICS.size(), str(relic.get("title", rid)), str(relic.get("note", ""))
	])
	quest_state_changed.emit()
	return true

func open_orrin_dialogue() -> void:
	_story_flags["met_orrin"] = true
	if _audio != null:
		_audio.play_cue("ui_confirm")
	var done := CAMPAIGN.completed_map(_story_flags, _visited)
	var trial_count := _journal.records.size() if _journal != null else 0
	var repaired := bool(_story_flags.get("bridge_repaired", false))
	var rank_info := CAMPAIGN.inventor_rank(_story_flags, _visited)
	var body := ""
	if bool(done.get("m8_sunken_loom", false)):
		body = "You actually brought the whole Resonance Loom back into harmony, %s! Every conduit in Founders' Valley is singing in phase—not from blind guesswork, but from measurements you earned yourself.\n\nStep into the Impossible Almanac Archive ([F3]) anytime to see how our calibrated valley compares across the outer biomes." % str(rank_info["rank"])
	elif bool(done.get("m2_rover_calibration", false)) and not repaired:
		body = "Your baseline trial (%d run(s)) and Field Scanner calibration look crisp! Now the road north-west leads straight to Steward Maeve at the damaged Ribbon Bridge.\n\nPress [M] anytime to open your Inventor's Codex & Valley Atlas." % trial_count
	elif bool(done.get("m1_workshop_bench", false)):
		body = "Good work proving physical motion at the Workshop bench—your Live Physics Simulator ([P]) and 3D Blueprint Hologram ([H]) are online!\n\nBefore risking the gorge, climb into ForgeRover ([E]), open the Garage ([G]), enter a hypothesis, and complete 1 timed Proving Grounds circuit (%d logged so far)." % trial_count
	elif trial_count > 0:
		body = "I saw your ForgeRover clear the Proving Grounds (%d trial(s) logged)! Remember: changing ONE variable at a time proves what caused the difference.\n\nLight the Workshop Crystal next to the door, then try snapping a Stone Footing + Battery + Motor + Wheel on the glowing Workshop Pad and press [P]!" % trial_count
	else:
		body = "Good timing! The Loom Conduits across Founders' Valley have gone quiet after years of drifting calibrations. Let's start with real fundamentals here at the Workshop:\n\n1. Activate the Workshop Crystal ([E]).\n2. Build on the Workshop Invention Pad ([B], press [H] for 3D Blueprint Guide) with Battery + Motor + Wheel -> press [P] to simulate live torque (or span 3 beams >= 7 m)!"
	var choices: Array[Dictionary] = [
		{"id": "orrin_garage", "label": "Open Inventor's Garage (tune ForgeRover)", "highlight": true},
		{"id": "orrin_blueprint", "label": "Open Inventor's Codex & Blueprints ([M])"},
		{"id": "orrin_tip", "label": "Ask Orrin about bridge & transmission engineering"},
	]
	dialogue_requested.emit("Orrin · Workshop Tinkerer", "Founders' Workshop · %s" % str(rank_info["rank"]), body, choices)
	quest_state_changed.emit()

func open_maeve_dialogue() -> void:
	_story_flags["met_maeve"] = true
	if _audio != null:
		_audio.play_cue("ui_confirm")
	if not bool(_story_flags.get("kit_granted", false)):
		_story_flags["kit_granted"] = true
		_resources["timber"] = int(_resources.get("timber", 0)) + 6
		_resources["alloy"] = int(_resources.get("alloy", 0)) + 4
		world_notice.emit("BRIDGE REPAIR KIT RECEIVED · +6 Timber, +4 Alloy from Steward Maeve!")
	var eval := evaluate_bridge_span()
	var repaired := bool(_story_flags.get("bridge_repaired", false))
	var ford_done := bool(_story_flags.get("ford_detour_crossed", false))

	var title := "The Damaged Ribbon Bridge (4.5 m Gap)"
	var body := ""
	if repaired:
		title = "Ribbon Bridge Restored!"
		body = "Your span carried the 420 kg supply cart cleanly across the gorge! The Windward route to Toma's Mill, Bram's Foundry, Suri's Living Grove, and Iona's Observatory is open.\n\nCurrent hypothesis logged: \"%s\"" % bridge_hypothesis
	elif ford_done:
		title = "Windward Route Open via River Ford — Bridge Still Needs Span"
		body = "Clever work proving the downstream River Ford holds! The three outer guilds are reachable.\n\nIf you still want our heavy supply cart to cross directly, bridge the 4.5 m center gap (currently %d connected piece(s), %.1f m span) and pull the Load Test lever." % [int(eval["connected_parts"]), float(eval["span_x_m"])]
	else:
		body = "The center deck lost 4.5 meters of planking. The side catwalk holds a walker on foot, but our 420 kg supply cart needs a continuous connected span from the near deck to the far deck.\n\nGap scan: %d connected piece(s), %.1f m longitudinal span (need >= 2 connected pieces spanning >= 3.8 m).\nAlternate path: Cross the stepped River Ford downstream to the southwest." % [int(eval["connected_parts"]), float(eval["span_x_m"])]

	var choices: Array[Dictionary] = [
		{"id": "maeve_hyp_connected", "label": "Hypothesis: 2+ connected beams (>= 3.8 m) carry the 420 kg cart", "highlight": not repaired},
		{"id": "maeve_hyp_single", "label": "Hypothesis: One disconnected plank in the middle is enough"},
		{"id": "maeve_run_test", "label": "Run Load Test now with the 420 kg Freight Cart", "highlight": bool(eval["ok"]) and not repaired},
		{"id": "maeve_ford_hint", "label": "Ask about the downstream River Ford alternate route"},
	]
	dialogue_requested.emit("Maeve · Ribbon Bridge Steward", title, body, choices)
	quest_state_changed.emit()

func open_toma_dialogue() -> void:
	_visited["npc.met_toma"] = true
	if _audio != null:
		_audio.play_cue("ui_confirm")
	var done := CAMPAIGN.completed_map(_story_flags, _visited)
	var st: Dictionary = _contraptions.call("compute_mill_state") if _contraptions != null else {"flow_pct": 60, "gear_name": "32:8", "torque_nm": 120.0, "status": "Unknown"}
	var solved := bool(done.get("m4_millrace_gears", false))
	var body := ""
	if solved:
		body = "Listen to that turbine hum! Copper Conduit #1 is feeding steady hydraulic resonance all the way up to the Observatory ridge.\n\nTake those 8T/16T/32T gears, pulleys, belts, and Climb/Torque rover modules—and remember why: power stays constant, so gear reduction converts excess RPM into usable torque!"
	else:
		body = "Thank the Loom someone with a calibration wrench reached the Mill! Right now our sluice sits at %d%% and the drive shaft uses %s—delivering %.0f N·m (%s).\n\nIf you open the sluice to 100%%, flood cavitation wastes energy. Instead, pair steady 80%% flow with an 8:32 Torque gear reduction (4x mechanical advantage) on the rigs beside me—or spin a geared assembly on the Mill Pad!" % [
			int(st.get("flow_pct", 60)), str(st.get("gear_name", "32:8")), float(st.get("torque_nm", 0.0)), str(st.get("status", ""))
		]
	var choices: Array[Dictionary] = [
		{"id": "toma_hyp_torque", "label": "Hypothesis: 8:32 gear reduction + 80% flow hits >= 180 N·m cleanly", "highlight": not solved},
		{"id": "toma_hyp_speed", "label": "Hypothesis: Maximum 100% sluice + 32:8 speed gear overpowers stalls"},
		{"id": "toma_mill_hint", "label": "Ask Toma how torque and angular speed trade off"},
	]
	dialogue_requested.emit("Toma · Millrace Hydraulician", "Windward Waterwheel Mill", body, choices)
	quest_state_changed.emit()

func open_bram_dialogue() -> void:
	_visited["npc.met_bram"] = true
	if _audio != null:
		_audio.play_cue("ui_confirm")
	var done := CAMPAIGN.completed_map(_story_flags, _visited)
	var solved := bool(done.get("m5_foundry_hoist", false))
	var body := ""
	if solved:
		body = "Look at that copper flywheel spin now! Your anchored hydraulic hoist proved we don't need brute coal smoke to move crucibles safely.\n\nConduit #2 is energized toward the northern canyon, and we've cleared Foundry hydraulic pistons, hinges, Mud tires, and Sport suspension in your Garage!"
	else:
		body = "Welcome to Copperglass Foundry. My apprentices tried lifting iron crucibles on unanchored timber poles—bent every frame in sight. Test the Crucible Counterweight rig ([E]) just south of me to see why torque balance matters!\n\nThen step onto the Foundry Invention Pad just west of the apron, press [B] and [H] to inspect the Hydraulic Hoist blueprint: anchor a Stone Footing, snap a Battery Pack, connect a Hydraulic Piston or Hinge to a Beam boom, then run Live Physics ([P])!"
	var choices: Array[Dictionary] = [
		{"id": "bram_hyp_hoist", "label": "Hypothesis: Anchored footing + piston/hinge keeps hoist torque balanced", "highlight": not solved},
		{"id": "bram_blueprint", "label": "Open Codex & Hydraulic Crane Blueprint ([M])"},
		{"id": "bram_tip", "label": "Ask Bram why unanchored cranes tip forward"},
	]
	dialogue_requested.emit("Bram · Forge Master", "Copperglass Foundry", body, choices)
	quest_state_changed.emit()

func open_suri_dialogue() -> void:
	_visited["npc.met_suri"] = true
	if _audio != null:
		_audio.play_cue("ui_confirm")
	var done := CAMPAIGN.completed_map(_story_flags, _visited)
	var st: Dictionary = _contraptions.call("compute_grove_state") if _contraptions != null else {"tilt_deg": 65, "duty_name": "100%", "hydration_pct": 70.0, "pond_pct": 40.0}
	var solved := bool(done.get("m6_verdant_balance", false))
	var body := ""
	if solved:
		body = "Both the wetland pond (%.0f%% reserve) and terraced crops (%.0f%% hydration) are thriving in equilibrium! Conduit #3 is glowing across the plaza.\n\nKeep the solar collector logic kit, sensors, Extended batteries, and ForgeRover passive solar trickle-charge—real engineering preserves living systems!" % [
			float(st.get("pond_pct", 80.0)), float(st.get("hydration_pct", 90.0))
		]
	else:
		body = "Careful how fast we pump here! Running our pump at 100%% continuous draw drains the wetland pond down to %.0f%% while the steeply tilted panel (%d°) wastes afternoon sunlight.\n\nAdjust the Solar Collector toward golden-hour elevation (~25°) and switch the Pump Controller to 60%% Balanced Hysteresis so Terrace Hydration reaches >= 80%% with Pond Reserve >= 65%%." % [
			float(st.get("pond_pct", 40.0)), int(st.get("tilt_deg", 65))
		]
	var choices: Array[Dictionary] = [
		{"id": "suri_hyp_hysteresis", "label": "Hypothesis: ~25° solar tilt + 60% duty balances crops and pond reserve", "highlight": not solved},
		{"id": "suri_tip", "label": "Ask Suri about solar cosine incidence & buffering"},
	]
	dialogue_requested.emit("Suri · Botanical Ecologist", "Verdant Living Laboratory", body, choices)
	quest_state_changed.emit()

func open_iona_dialogue() -> void:
	_visited["npc.met_iona"] = true
	if _audio != null:
		_audio.play_cue("ui_confirm")
	var done := CAMPAIGN.completed_map(_story_flags, _visited)
	var guilds_done := bool(done.get("m4_millrace_gears", false)) and bool(done.get("m5_foundry_hoist", false)) and bool(done.get("m6_verdant_balance", false))
	var trials := _journal.records.size() if _journal != null else 0
	var aligned := 0
	if _contraptions != null:
		var m_steps: Array = _contraptions.get("mirror_steps")
		for s in m_steps:
			if int(s) == 0:
				aligned += 1
	var body := ""
	var title := "Astral Observatory · Sightlines & Vault"
	if bool(done.get("m8_sunken_loom", false)):
		title = "Founders' Charter Reconciled"
		body = "All three Resonant Conduits, the Heliostat Orrery, and the Sunken Loom Vault are calibrated! Nothing in the valley matches an old rigid Almanac page blindly anymore—everything carries measured error margins.\n\nPress [F3] or visit the Archive Portal anytime to tackle The Impossible Almanac's six outer expeditions."
	elif bool(done.get("m7_astral_orrery", false)):
		title = "Act V · The Sunken Loom Vault Unsealed"
		body = "Look north-east into the Basalt Canyon (18, -49)—the Vault seal opened as soon as the Orrery locked!\n\nHarmonic field notes I recovered:\n• Millrace 3:2 fifth -> 330 Hz\n• Foundry fundamental -> 220 Hz\n• Orrery octave -> 440 Hz\nTune all 3 Resonance Pillars inside the hollow, then calibrate the Master Loom Core!"
	elif not guilds_done:
		body = "I found the reason our valley instruments stopped matching the Impossible Almanac: three old rockslides shifted the observatory floor by 1.4°, breaking all three Heliostat mirror angles.\n\nBefore the Orrery has enough power to re-index, help Toma (Millrace), Bram (Foundry), and Suri (Living Grove) rekindle the three Guild Conduits first!"
	else:
		body = "All three Copper Loom Conduits are humming! Two steps remain to open the northern Sunken Loom Vault:\n1. Log >= 2 comparative ForgeRover trials in your Engineering Journal (%d / 2 logged).\n2. Rotate Heliostat Mirrors 1, 2, and 3 ([E]) around this terrace (%d / 3 aligned to 0° offset) until the beam hits the Orrery Prism!" % [trials, aligned]
	var choices: Array[Dictionary] = [
		{"id": "iona_hyp_optics", "label": "Hypothesis: Angle of reflection doubles mirror yaw rotation (2*theta)", "highlight": guilds_done and not bool(done.get("m7_astral_orrery", false))},
		{"id": "iona_vault_clue", "label": "Read Vault Harmonic Ratios (330 / 220 / 440 Hz)" if bool(done.get("m7_astral_orrery", false)) else "Ask why the Impossible Almanac tables drifted"},
		{"id": "iona_codex", "label": "Open Valley Atlas & Capabilities ([M])"},
	]
	dialogue_requested.emit("Iona · Astral Cartographer", title, body, choices)
	quest_state_changed.emit()

func handle_dialogue_choice(action_id: String, game_node: Node) -> String:
	match action_id:
		"orrin_garage":
			return "open_garage"
		"orrin_blueprint", "bram_blueprint", "iona_codex":
			return "open_codex"
		"orrin_tip":
			world_notice.emit("ORRIN · Connected beams carry compression/tension; Motors bolt via stud and drive Wheels/Rotors via axle sockets!")
			return "close"
		"maeve_hyp_connected":
			bridge_hypothesis = "Continuous 2+ connected beams (>= 3.8 m) across the gap will carry the 420 kg supply cart."
			if _journal != null:
				_journal.add_field_note("bridge_hypothesis", "Recorded hypothesis before Ribbon Bridge test.", bridge_hypothesis, true)
			world_notice.emit("HYPOTHESIS LOGGED · Press B to build in the gap, then press E at the lever to test!")
			return "close"
		"maeve_hyp_single":
			bridge_hypothesis = "A single short or disconnected plank can hold the 420 kg supply cart."
			if _journal != null:
				_journal.add_field_note("bridge_hypothesis", "Recorded test hypothesis (needs empirical check).", bridge_hypothesis, true)
			world_notice.emit("HYPOTHESIS LOGGED · Test it at the Load Test lever (E) and watch what the cart does!")
			return "close"
		"maeve_run_test":
			trigger_load_test()
			return "close"
		"maeve_ford_hint":
			bridge_hypothesis = "The downstream stepped River Ford (-33.5, 3.0) offers a valid crossing to Windward Landing."
			world_notice.emit("ALTERNATE ROUTE · Follow the river south-west to the boulder Ford (-33.5, 3.0) -> Windward Landing!")
			return "close"
		"toma_hyp_torque":
			if _journal != null:
				_journal.add_field_note("mill_hypothesis", "Recorded Millrace hypothesis: 8:32 reduction (4x torque) + 80% flow overcomes stall.", "P = tau * omega", true)
			world_notice.emit("TOMA · Turn Sluice to 80% [E] and swap Gearbox to 8:32 Torque [E] to check output!")
			return "close"
		"toma_hyp_speed":
			if _journal != null:
				_journal.add_field_note("mill_hypothesis", "Tested counter-hypothesis: 100% flow / 32:8 speed gear.", "Watch for cavitation!", true)
			world_notice.emit("TOMA · Try tuning the Sluice & Gearbox rigs [E] and watch both N·m and flood cavitation!")
			return "close"
		"toma_mill_hint":
			world_notice.emit("TORQUE EQUATION · P = tau * omega. Halving angular speed doubles shaft torque!")
			return "close"
		"bram_hyp_hoist":
			if _journal != null:
				_journal.add_field_note("foundry_hypothesis", "Recorded Foundry hypothesis: Anchored Stone Footing + Piston/Hinge + Beam balances lift moments.", "tau = r x F", true)
			world_notice.emit("BRAM · Step on the Foundry Pad, press [B] & [H] for the Hydraulic Hoist guide, then simulate [P]!")
			return "close"
		"bram_tip":
			world_notice.emit("BRAM · Without an anchored footing (stone base), lifting load creates an unbalanced overturning moment!")
			return "close"
		"suri_hyp_hysteresis":
			if _journal != null:
				_journal.add_field_note("grove_hypothesis", "Recorded Ecology hypothesis: 25° tilt maximizes sun cosine while 60% duty spares the wetland pond.", "Equilibrium loop", true)
			world_notice.emit("SURI · Tune Solar Tilt (~25°) and Pump Duty (60% Balanced) using [E] on the controllers!")
			return "close"
		"suri_tip":
			world_notice.emit("SURI · Peak collector power follows cos(sun_elevation - panel_tilt); hysteresis buffers dry spells!")
			return "close"
		"iona_hyp_optics":
			if _journal != null:
				_journal.add_field_note("optics_hypothesis", "Recorded Optics hypothesis: Mirror turn theta sweeps reflected ray by 2*theta onto the Orrery Prism.", "Law of Reflection", true)
			world_notice.emit("IONA · Turn Mirrors 1, 2, 3 ([E]) around the Observatory plaza toward 0° offset!")
			return "close"
		"iona_vault_clue":
			world_notice.emit("IONA · Harmonic Lock: Pillar 1 = 330 Hz (3:2) | Pillar 2 = 220 Hz (1:1) | Pillar 3 = 440 Hz (2:1). Rockslides shifted old Almanac data by 1.4°!")
			return "close"
		_:
			if game_node != null:
				pass
			return "close"

func evaluate_bridge_span() -> Dictionary:
	if _landscape == null or _builder == null:
		return {"ok": false, "reason": "Bridge world not ready.", "connected_parts": 0, "total_gap_parts": 0, "span_x_m": 0.0, "x_min": 0.0, "x_max": 0.0}

	var gap_sizes: Array[Vector3] = []
	var gap_locals: Array[Vector3] = []
	var gap_bases: Array[Basis] = []
	var id_to_gap_idx: Dictionary = {}

	var use_graph := _builder.graph != null and not _builder.graph.nodes.is_empty()
	if use_graph:
		for node in _builder.graph.nodes:
			var xf := GRAPH.node_transform(node)
			var lp := _landscape.world_to_bridge_local(xf.origin)
			if lp.x >= -6.2 and lp.x <= 3.0 and absf(lp.z) <= 2.7 and lp.y >= -0.65 and lp.y <= 0.85:
				var g_idx := gap_locals.size()
				gap_sizes.append(GRAPH.node_dimensions(node))
				gap_locals.append(lp)
				gap_bases.append(xf.basis)
				var nid := str(node.get("id", ""))
				if not nid.is_empty():
					id_to_gap_idx[nid] = g_idx
	else:
		for i in range(_builder.placed.size()):
			var rec: Dictionary = _builder.placed[i]
			var p_arr: Array = rec.get("p", [0.0, 0.0, 0.0])
			var wp := Vector3(float(p_arr[0]), float(p_arr[1]), float(p_arr[2]))
			var lp := _landscape.world_to_bridge_local(wp)
			if lp.x >= -6.2 and lp.x <= 3.0 and absf(lp.z) <= 2.7 and lp.y >= -0.65 and lp.y <= 0.85:
				gap_sizes.append(_builder._part_size(int(rec.get("kind", 0))))
				gap_locals.append(lp)
				gap_bases.append(Basis(Vector3.UP, float(rec.get("rot", 0.0))))

	if gap_locals.is_empty():
		return {
			"ok": false,
			"reason": "WHY NOT? The 4.5 m center gap is empty. Enter Build Mode (B) and place connected beams/panels from the near deck to the far deck.",
			"connected_parts": 0,
			"total_gap_parts": 0,
			"span_x_m": 0.0,
			"x_min": 0.0,
			"x_max": 0.0,
		}

	# Build adjacency using BOTH MachineGraph edges AND geometric contact scan
	var n := gap_locals.size()
	var adj: Array[Array] = []
	for _i in range(n):
		adj.append([])

	if _builder.graph != null:
		for edge in _builder.graph.edges:
			var fn := str(edge.get("from_node", ""))
			var tn := str(edge.get("to_node", ""))
			if id_to_gap_idx.has(fn) and id_to_gap_idx.has(tn):
				var a: int = int(id_to_gap_idx[fn])
				var b: int = int(id_to_gap_idx[tn])
				if not adj[a].has(b):
					adj[a].append(b)
				if not adj[b].has(a):
					adj[b].append(a)

	# Geometric proximity / contact check in gap (supports legacy hotbar parts & catalog parts alike)
	var b_rot := Basis(Vector3.UP, -_landscape._bridge_yaw)
	for i in range(n):
		for j in range(i + 1, n):
			var sz_i := _rotated_dims_basis(gap_sizes[i], b_rot * gap_bases[i])
			var sz_j := _rotated_dims_basis(gap_sizes[j], b_rot * gap_bases[j])
			var d_vec := (gap_locals[j] - gap_locals[i]).abs()
			var touch_x := d_vec.x <= (sz_i.x + sz_j.x) * 0.5 + 0.35
			var touch_y := d_vec.y <= (sz_i.y + sz_j.y) * 0.5 + 0.35
			var touch_z := d_vec.z <= (sz_i.z + sz_j.z) * 0.5 + 0.35
			if touch_x and touch_y and touch_z:
				if not adj[i].has(j): adj[i].append(j)
				if not adj[j].has(i): adj[j].append(i)

	var seen: Dictionary = {}
	var best_comp: Array[int] = []
	var best_span := 0.0
	var best_min := 0.0
	var best_max := 0.0
	var best_carriage_count := 0

	for start in range(n):
		if seen.has(start):
			continue
		var comp: Array[int] = []
		var q: Array[int] = [start]
		seen[start] = true
		while not q.is_empty():
			var cur: int = q.pop_front()
			comp.append(cur)
			for nxt in adj[cur]:
				if not seen.has(nxt):
					seen[nxt] = true
					q.append(nxt)
		var x_min := 999.0
		var x_max := -999.0
		var carriage_hits := 0
		for idx in comp:
			var sz := _rotated_dims_basis(gap_sizes[idx], b_rot * gap_bases[idx])
			var lx := gap_locals[idx].x
			var lz := gap_locals[idx].z
			x_min = minf(x_min, lx - sz.x * 0.5)
			x_max = maxf(x_max, lx + sz.x * 0.5)
			if (lz - sz.z * 0.5) <= 0.45:
				carriage_hits += 1
		var span := maxf(0.0, x_max - x_min)
		if comp.size() > best_comp.size() or (comp.size() == best_comp.size() and span > best_span):
			best_comp = comp
			best_span = span
			best_min = x_min
			best_max = x_max
			best_carriage_count = carriage_hits

	if best_comp.size() < 2:
		return {
			"ok": false,
			"reason": "LOAD TEST FAILED (UNDER-SUPPORTED): Only %d connected piece at deck level in the gap (span %.1f m). A single unsupported piece cannot transfer 420 kg to both abutments. Connect at least 2 parts across the 4.5 m gap!" % [best_comp.size(), best_span],
			"connected_parts": best_comp.size(),
			"total_gap_parts": n,
			"span_x_m": best_span,
			"x_min": best_min,
			"x_max": best_max,
		}
	if best_carriage_count == 0:
		return {
			"ok": false,
			"reason": "LOAD TEST FAILED (WRONG LANE): Connected parts only sit on the side pedestrian catwalk. Place your span in the damaged carriage lane (left/north side of the bridge) where the cart rolls!",
			"connected_parts": best_comp.size(),
			"total_gap_parts": n,
			"span_x_m": best_span,
			"x_min": best_min,
			"x_max": best_max,
		}
	if best_span < 3.8 or best_min > -3.35 or best_max < 0.05:
		return {
			"ok": false,
			"reason": "LOAD TEST FAILED (SPAN TOO SHORT): Connected group spans %.1f m ([%.1f .. %.1f]), leaving an unsupported gap before the deck abutments (-3.9 .. +0.6). Extend your connected span to bridge both edges!" % [best_span, best_min, best_max],
			"connected_parts": best_comp.size(),
			"total_gap_parts": n,
			"span_x_m": best_span,
			"x_min": best_min,
			"x_max": best_max,
		}
	return {
		"ok": true,
		"reason": "SPAN VALIDATED: %d connected pieces bridge %.1f m across the Ribbon Bridge gap!" % [best_comp.size(), best_span],
		"connected_parts": best_comp.size(),
		"total_gap_parts": n,
		"span_x_m": best_span,
		"x_min": best_min,
		"x_max": best_max,
	}

func _rotated_dims_basis(size: Vector3, b: Basis) -> Vector3:
	var half := size * 0.5
	var rx := absf(b.x.x) * half.x + absf(b.y.x) * half.y + absf(b.z.x) * half.z
	var ry := absf(b.x.y) * half.x + absf(b.y.y) * half.y + absf(b.z.y) * half.z
	var rz := absf(b.x.z) * half.x + absf(b.y.z) * half.y + absf(b.z.z) * half.z
	return Vector3(rx * 2.0, ry * 2.0, rz * 2.0)

func trigger_load_test(instant: bool = false) -> Dictionary:
	var eval := evaluate_bridge_span()
	_pending_eval = eval
	if not bool(eval.get("ok", false)):
		_pending_fail_reason = str(eval.get("reason", "Span under-supported."))
		if instant:
			_finish_fail_test()
		else:
			_cart_phase = "testing_fail"
			_cart_clock = 0.0
			world_notice.emit("TESTING SPAN · Rolling 420 kg Freight Cart toward the center gap...")
		return eval

	if instant:
		_finish_pass_test()
	else:
		_cart_phase = "testing_pass"
		_cart_clock = 0.0
		world_notice.emit("TESTING SPAN · Rolling 420 kg Freight Cart across your connected bridge...")
	return eval

func _finish_fail_test() -> void:
	_cart_phase = "idle"
	if _landscape != null:
		_landscape.set_freight_cart_local_x(-9.4, 0.0)
	if _audio != null:
		_audio.play_cue("bridge_creak")
	if _journal != null:
		_journal.add_field_note(
			"bridge_load_fail",
			_pending_fail_reason,
			bridge_hypothesis,
			false,
			{"connected_parts": int(_pending_eval.get("connected_parts", 0)), "span_x_m": snappedf(float(_pending_eval.get("span_x_m", 0.0)), 0.1)}
		)
	world_notice.emit(_pending_fail_reason)
	quest_state_changed.emit()

func _finish_pass_test() -> void:
	var first_time := not bool(_story_flags.get("bridge_repaired", false))
	_story_flags["bridge_repaired"] = true
	_story_flags["bridge_load_passed"] = true
	_story_flags["windward_unlocked"] = true
	var m3_first := not bool(_visited.get("quest.m3_ribbon_gorge", false))
	_visited["quest.m3_ribbon_gorge"] = true
	_cart_phase = "shuttle"
	_shuttle_clock = 0.0
	if _landscape != null:
		_landscape.set_bridge_repaired_visual(true)
		_landscape.set_windward_unlocked_visual(true)
		_landscape.set_freight_cart_local_x(9.8, 0.0)
	if _contraptions != null:
		_contraptions.call("refresh_visuals", CAMPAIGN.completed_map(_story_flags, _visited))
	if _audio != null:
		_audio.play_cue("load_pass")
	if first_time:
		_resources["alloy"] = int(_resources.get("alloy", 0)) + 8
		_resources["timber"] = int(_resources.get("timber", 0)) + 6
		if _journal != null:
			_journal.add_field_note(
				"bridge_load_pass",
				"Ribbon Bridge repaired (%d connected parts, %.1f m span). 420 kg Freight Cart crossed safely; Windward route opened." % [int(_pending_eval.get("connected_parts", 0)), float(_pending_eval.get("span_x_m", 0.0))],
				bridge_hypothesis,
				true,
				{"connected_parts": int(_pending_eval.get("connected_parts", 0)), "span_x_m": snappedf(float(_pending_eval.get("span_x_m", 0.0)), 0.1)}
			)
		if m3_first:
			world_notice.emit("ACT III UNLOCKED! Ribbon Bridge Restored · Windward Route OPEN · Steel Truss/Tower/Rope parts unlocked!")
		else:
			world_notice.emit("BRIDGE LOAD TEST PASSED! Ribbon Bridge Restored · +8 Alloy, +6 Timber!")
	else:
		world_notice.emit("BRIDGE LOAD TEST PASSED! Span verified steady under 420 kg Freight Cart.")
	quest_state_changed.emit()

func check_ford_detour(rover_or_player_pos: Vector3) -> void:
	if _landscape == null or bool(_story_flags.get("ford_detour_crossed", false)):
		return
	if rover_or_player_pos.distance_to(_landscape.ford_far_landing) < 6.5:
		_story_flags["ford_detour_crossed"] = true
		_story_flags["windward_unlocked"] = true
		_visited["quest.m3_ribbon_gorge"] = true
		_landscape.set_windward_unlocked_visual(true)
		if _contraptions != null:
			_contraptions.refresh_visuals(CAMPAIGN.completed_map(_story_flags, _visited))
		if _audio != null:
			_audio.play_cue("quest_chime", "♪ GUILD CHIME — River Ford route proven!")
		if _journal != null:
			_journal.add_field_note(
				"ford_detour",
				"Crossed the downstream stepped River Ford (-33.5, 3.0) to Windward Landing, proving an alternate supply path without contradicting bridge repair status.",
				bridge_hypothesis,
				true
			)
		world_notice.emit("ACT III UNLOCKED! Downstream River Ford proven — Windward Gate open & Steel parts unlocked!")
		quest_state_changed.emit()

func sync_world_from_flags() -> void:
	if _landscape == null:
		return
	var repaired := bool(_story_flags.get("bridge_repaired", false))
	var unlocked := bool(_story_flags.get("windward_unlocked", false)) or repaired or bool(_story_flags.get("ford_detour_crossed", false))
	_landscape.set_bridge_repaired_visual(repaired)
	_landscape.set_windward_unlocked_visual(unlocked)
	if _contraptions != null:
		_contraptions.call("refresh_visuals", CAMPAIGN.completed_map(_story_flags, _visited))
		_contraptions.call("sync_relics_from_visited", _visited)
	if repaired:
		_cart_phase = "shuttle"
	else:
		_cart_phase = "idle"
		_landscape.set_freight_cart_local_x(-9.4, 0.0)

func tick(delta: float, actor_pos: Vector3) -> void:
	check_ford_detour(actor_pos)
	if _landscape == null:
		return
	if _cart_phase == "testing_fail":
		_cart_clock += delta
		if _cart_clock < 1.1:
			var t := _cart_clock / 1.1
			_landscape.set_freight_cart_local_x(lerpf(-9.4, -4.3, t), 0.0)
		elif _cart_clock < 1.9:
			var wobble := sin((_cart_clock - 1.1) * 14.0) * 0.06
			_landscape.set_freight_cart_local_x(-4.3, -0.18 + wobble)
		else:
			_finish_fail_test()
	elif _cart_phase == "testing_pass":
		_cart_clock += delta
		var t := clampf(_cart_clock / 2.2, 0.0, 1.0)
		_landscape.set_freight_cart_local_x(lerpf(-9.4, 9.8, t), 0.0)
		if t >= 1.0:
			_finish_pass_test()
	elif _cart_phase == "shuttle":
		_shuttle_clock += delta
		var wave := (sin(_shuttle_clock * 0.35) * 0.5 + 0.5)
		_landscape.set_freight_cart_local_x(lerpf(-9.4, 9.4, wave), 0.0)
