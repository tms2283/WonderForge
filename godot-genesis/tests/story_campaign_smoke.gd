extends SceneTree

# Comprehensive end-to-end verification for WonderForge: Genesis
# "The Resonance of the Loom" 5-Act campaign, unlocks, Invention Pads,
# World Contraptions, Observatory Optical Raycasts, Vault Harmonics,
# Field Scanner, 10 Survey Relics, 4-Tab Codex Modal, and Save/Load round-trip.

const CAMPAIGN := preload("res://scripts/campaign_registry.gd")
const BLUEPRINTS := preload("res://scripts/invention_blueprints.gd")
const CATALOG := preload("res://scripts/part_catalog.gd")
const GRAPH := preload("res://scripts/machine_graph.gd")
const SNAP := preload("res://scripts/snap_solver.gd")
const ROVER_BP := preload("res://scripts/rover_blueprint.gd")
const SAVE_GUARD := preload("res://scripts/save_guard.gd")
const BACKUP_USER_PATHS := [
	"user://genesis_save_v1.json",
	"user://genesis_save_v1.json.bak",
	"user://genesis_engineering_journal_v1.json",
]

var _user_backups: Dictionary = {}

func _backup_user_files() -> void:
	_user_backups.clear()
	for p in BACKUP_USER_PATHS:
		if FileAccess.file_exists(p):
			_user_backups[p] = FileAccess.get_file_as_bytes(p)
		else:
			_user_backups[p] = null

func _restore_user_files() -> void:
	for p in BACKUP_USER_PATHS:
		var data: Variant = _user_backups.get(p, null)
		if data is PackedByteArray:
			var wf := FileAccess.open(p, FileAccess.WRITE)
			if wf != null:
				wf.store_buffer(data as PackedByteArray)
				wf.close()
		elif FileAccess.file_exists(p):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(p))

func _fail(msg: String) -> void:
	_restore_user_files()
	printerr("STORY_CAMPAIGN_FAIL: " + msg)
	quit(1)

func _check(cond: bool, msg: String) -> void:
	if not cond:
		_fail(msg)

func _init() -> void:
	_backup_user_files()
	call_deferred("_run")

func _make_node(id: String, cid: String, pos: Vector3, anchored: bool = false) -> Dictionary:
	var spec: Dictionary = CATALOG.get_part(cid)
	return GRAPH.make_node_record(
		id,
		cid,
		Transform3D(Basis.IDENTITY, pos),
		spec.get("dimensions", Vector3.ONE),
		float(spec.get("mass_kg", 1.0)),
		str(spec.get("material_id", "wood")),
		spec.get("sockets", []),
		anchored,
		-1
	)

func _run() -> void:
	# 1. Pure registry contract: starter -> all 8 missions unlocks 42/42 parts & 18/18 Garage options
	var sf: Dictionary = {}
	var vis: Dictionary = {}
	_check(CAMPAIGN.unlocked_parts(sf, vis).size() == 8, "Expected exactly 8 starter parts")
	_check(CATALOG.count() == 42, "Expected 42 catalog parts")
	sf["workshop"] = true
	sf["constructed"] = true
	for mid in ["m1_workshop_bench", "m2_rover_calibration", "m3_ribbon_gorge", "m4_millrace_gears", "m5_foundry_hoist", "m6_verdant_balance", "m7_astral_orrery", "m8_sunken_loom"]:
		vis["quest." + mid] = true
	_check(CAMPAIGN.unlocked_parts(sf, vis).size() == 42, "All 8 missions must unlock all 42 parts, got %d" % CAMPAIGN.unlocked_parts(sf, vis).size())
	var full_g := CAMPAIGN.unlocked_garage_options(sf, vis)
	for slot in ROVER_BP.SLOTS:
		var expected_n: int = (ROVER_BP.OPTIONS[slot] as Array).size()
		var got_n: int = (full_g.get(slot, []) as Array).size()
		_check(got_n == expected_n, "Garage slot %s should unlock %d/%d options, got %d" % [slot, expected_n, expected_n, got_n])
	_check(CAMPAIGN.unlocked_lessons(sf, vis).size() == 8, "Expected 8 lessons unlocked at completion")
	_check(str(CAMPAIGN.inventor_rank(sf, vis)["rank"]) == "Master Inventor", "Expected Master Inventor rank at 8/8")

	# 2. Boot real Main.tscn scene
	var main_scene := load("res://scenes/Main.tscn") as PackedScene
	_check(main_scene != null, "Failed to load res://scenes/Main.tscn")
	var game := main_scene.instantiate()
	root.add_child(game)
	for _i in range(6):
		await process_frame

	# Clean initial journal/save influence so state starts fresh even if user ran earlier trials
	game.engineering_journal.records.clear()
	game.engineering_journal.field_notes.clear()
	game.visited.clear()
	for k in game.story_flags.keys():
		game.story_flags[k] = false
	game._sync_campaign_unlocks()
	game._update_hud()
	if game.hud.splash != null and game.hud.splash.visible:
		game.hud.toggle_help()

	# Verify invariants preserved for startup compass & caches
	_check("ORRIN" in game.hud.compass_label.text, "Startup compass must target ORRIN, got: %s" % game.hud.compass_label.text)
	_check(game.landscape.field_caches.size() == 8, "Field caches count must remain 8")
	_check(game.builder.unlocked_parts_filter.size() == 8, "Starter builder filter must start at 8 parts")

	# Verify NPCs spawned dry for all 6 guild characters, Relics sit on dry ground, and Pads sit on flat terraces
	var wy: float = game.landscape.WATER_Y
	for npc_prop in ["orrin_npc", "maeve_npc", "toma_npc", "bram_npc", "suri_npc", "iona_npc"]:
		var npc_node: Node3D = game.quest.get(npc_prop)
		_check(npc_node != null, "Missing NPC: " + npc_prop)
		_check(npc_node.global_position.y > wy + 0.25, "NPC %s submerged at y=%.2f (water=%.2f)" % [npc_prop, npc_node.global_position.y, wy])
	for rel in CAMPAIGN.RELICS:
		var rp2: Vector2 = rel["pos"]
		var rh: float = game.landscape.height_at(rp2.x, rp2.y)
		_check(rh > wy + 0.25, "Relic %s underwater/flooded at h=%.2f (water=%.2f)" % [str(rel["id"]), rh, wy])
	for pad_id in ["workshop_pad", "mill_pad", "foundry_pad", "vault_pad"]:
		var pad_d: Dictionary = BLUEPRINTS.pad_by_id(pad_id)
		var pp2: Vector2 = pad_d["pos"]
		var hx: float = game.landscape.height_at(pp2.x + 1.0, pp2.y) - game.landscape.height_at(pp2.x - 1.0, pp2.y)
		var hz: float = game.landscape.height_at(pp2.x, pp2.y + 1.0) - game.landscape.height_at(pp2.x, pp2.y - 1.0)
		var slope_deg: float = rad_to_deg(atan(sqrt(hx * hx + hz * hz) * 0.5))
		_check(slope_deg < 3.5, "Invention Pad %s slope too steep: %.1f deg" % [pad_id, slope_deg])

	# Verify Hotbar gating: [3] Steel (struct.strut) locked before M3
	game.builder.set_active(true)
	_check(game.builder.select(0), "Starter Timber slot must select cleanly")
	_check(not game.builder.select(2), "Locked Steel slot [3] must be blocked before M3")
	_check(game.builder.selected == 0, "Blocked hotbar press must preserve Timber selection")

	# Verify Garage disables locked options (e.g. Climb gearbox locked in Act I)
	game._open_garage()
	await process_frame
	var gear_ob: OptionButton = game.garage.selectors["gearbox"]
	var climb_idx: int = (ROVER_BP.OPTIONS["gearbox"] as Array).find("climb")
	_check(climb_idx >= 0 and gear_ob.is_item_disabled(climb_idx), "Climb gearbox should be disabled before M4")
	game.garage.close_garage()
	await process_frame

	# Verify real SnapSolver step-by-step assembly & 1:1 blueprint alignment for bp_workshop_drive & bp_gear_reducer
	var snap_g := GRAPH.new()
	var s_res := {"timber": 50, "stone": 50, "alloy": 50, "copper": 50, "rubber": 50, "glass": 50, "energy": 50}
	var add_snap_edges := func(new_nid: String, ev: Dictionary) -> void:
		for mc in ev.get("matched_connections", []):
			snap_g.add_edge({
				"from_node": str(mc["target_node"]), "from_socket": str(mc["target_socket"]),
				"to_node": new_nid, "to_socket": str(mc["new_socket"]),
				"edge_type": str(mc["edge_type"]),
			})
	var ev_f := SNAP.evaluate_ray_hit(CATALOG.get_part("struct.foundation"), Basis.IDENTITY, Vector3(0, 0, 0), Vector3.UP, "", snap_g, s_res)
	_check(bool(ev_f["legal"]), "Foundation should snap to terrain: %s" % ev_f.get("why_not", ""))
	snap_g.add_node(GRAPH.make_node_record("sn_f", "struct.foundation", ev_f["transform"], CATALOG.get_part("struct.foundation")["dimensions"], 18.0, "stone", CATALOG.get_part("struct.foundation")["sockets"], true))
	var ev_b := SNAP.evaluate_ray_hit(CATALOG.get_part("power.battery"), Basis.IDENTITY, Vector3(-1.0, 0.15, 0.0), Vector3.LEFT, "sn_f", snap_g, s_res)
	_check(bool(ev_b["legal"]), "Battery must snap upright to Foundation -X stud: %s" % ev_b.get("why_not", ""))
	snap_g.add_node(GRAPH.make_node_record("sn_b", "power.battery", ev_b["transform"], CATALOG.get_part("power.battery")["dimensions"], 8.0, "steel", CATALOG.get_part("power.battery")["sockets"], false))
	add_snap_edges.call("sn_b", ev_b)
	var ev_m := SNAP.evaluate_ray_hit(CATALOG.get_part("power.motor"), Basis.IDENTITY, Vector3(0.0, 0.30, 0.0), Vector3.UP, "sn_f", snap_g, s_res)
	_check(bool(ev_m["legal"]), "Motor must snap to Foundation +Y stud: %s" % ev_m.get("why_not", ""))
	snap_g.add_node(GRAPH.make_node_record("sn_m", "power.motor", ev_m["transform"], CATALOG.get_part("power.motor")["dimensions"], 6.0, "steel", CATALOG.get_part("power.motor")["sockets"], false))
	add_snap_edges.call("sn_m", ev_m)
	var pitch_b := Basis(Vector3.RIGHT, PI * 0.5)
	var ev_g8 := SNAP.evaluate_ray_hit(CATALOG.get_part("motion.gear8"), pitch_b, Vector3(0.0, 0.55, 0.25), Vector3.BACK, "sn_m", snap_g, s_res)
	_check(bool(ev_g8["legal"]), "Pitched 8T gear must snap to Motor +Z axle: %s" % ev_g8.get("why_not", ""))
	var bp_gear: Dictionary = BLUEPRINTS.get_blueprint("bp_gear_reducer")
	var holo_g8_off: Array = (bp_gear["parts"][3] as Dictionary)["offset"]
	var g8_origin: Vector3 = (ev_g8["transform"] as Transform3D).origin
	_check(g8_origin.distance_to(Vector3(float(holo_g8_off[0]), float(holo_g8_off[1]), float(holo_g8_off[2]))) < 0.05, "Gear8 hologram must match SnapSolver origin: got %s vs holo %s" % [g8_origin, holo_g8_off])
	snap_g.add_node(GRAPH.make_node_record("sn_g8", "motion.gear8", ev_g8["transform"], CATALOG.get_part("motion.gear8")["dimensions"], 2.0, "steel", CATALOG.get_part("motion.gear8")["sockets"], false))
	add_snap_edges.call("sn_g8", ev_g8)
	var ev_g32 := SNAP.evaluate_ray_hit(CATALOG.get_part("motion.gear32"), pitch_b, Vector3(0.40, 0.55, 0.40), Vector3.RIGHT, "sn_g8", snap_g, s_res)
	_check(bool(ev_g32["legal"]), "Pitched 32T gear must mesh with 8T gear +X socket: %s" % ev_g32.get("why_not", ""))
	var holo_g32_off: Array = (bp_gear["parts"][4] as Dictionary)["offset"]
	var g32_origin: Vector3 = (ev_g32["transform"] as Transform3D).origin
	_check(g32_origin.distance_to(Vector3(float(holo_g32_off[0]), float(holo_g32_off[1]), float(holo_g32_off[2]))) < 0.05, "Gear32 hologram must match SnapSolver origin: got %s vs holo %s" % [g32_origin, holo_g32_off])

	# Save Act I baseline BEFORE M1+ completions to test F9 rollback & partial contraption state persistence later
	game.contraptions.mirror_steps[0] = 0 # simulate partial observatory adjustment before saving
	_check(game._save_game(), "Act I save with partial mirror dial must validate via SaveGuard")
	game.contraptions.import_state_from_visited({}, {})
	_check(game.contraptions.mirror_steps == ([-2, -3, -2] as Array[int]), "import_state_from_visited empty must reset mirror_steps to default")

	# M1: Talk to Orrin -> Workshop Crystal -> Workshop Pad Powered Axle Rig + [P]
	game.quest.open_orrin_dialogue()
	await process_frame
	_check(bool(game.story_flags["met_orrin"]), "Talking to Orrin should set met_orrin")
	game.dialogue.close_dialogue()
	game._update_hud()
	_check("WORKSHOP CRYSTAL" in game.hud.compass_label.text, "After met_orrin, compass should target WORKSHOP CRYSTAL")

	game.story_flags["workshop"] = true
	var ws_y: float = game.landscape.height_at(-1.5, 16.0)
	game.builder.graph.clear()
	game.builder.graph.add_node(_make_node("w1", "struct.foundation", Vector3(-1.5, ws_y + 0.15, 16.0), true))
	game.builder.graph.add_node(_make_node("w2", "power.battery", Vector3(-2.75, ws_y + 0.15, 16.0)))
	game.builder.graph.add_node(_make_node("w3", "power.motor", Vector3(-1.5, ws_y + 0.55, 16.0)))
	game.builder.graph.add_node(_make_node("w4", "wheel.small", Vector3(-1.5, ws_y + 0.55, 16.5)))
	var e1: Dictionary = game.builder.graph.add_edge({"from_node": "w1", "to_node": "w2", "from_socket": "X_NEG", "to_socket": "MOUNT_BOTTOM", "edge_type": "rigid"})
	var e2: Dictionary = game.builder.graph.add_edge({"from_node": "w1", "to_node": "w3", "from_socket": "Y_POS", "to_socket": "MOUNT_BOTTOM", "edge_type": "rigid"})
	var e3: Dictionary = game.builder.graph.add_edge({"from_node": "w3", "to_node": "w4", "from_socket": "B", "to_socket": "A", "edge_type": "axle"})
	_check(bool(e1.get("ok", false)) and bool(e2.get("ok", false)) and bool(e3.get("ok", false)), "Workshop edges must connect cleanly: %s %s %s" % [e1, e2, e3])
	var sim_res: Dictionary = game.builder.start_simulation("creator")
	_check(bool(sim_res.get("ok", false)), "Workshop Pad simulation should compile: %s" % str(sim_res))
	_check(game.builder.sim_verified, "start_simulation must mark sim_verified true")
	game._evaluate_nearby_invention_pads()
	game.builder.stop_simulation()
	# Verify mutating graph via place() invalidates sim_verified
	game.builder.set_active(true)
	game.builder.select(0)
	game.builder.ghost.global_transform = Transform3D(Basis.IDENTITY, Vector3(0.0, ws_y + 0.15, 19.5))
	game.builder.preview_legal = true
	_check(game.builder.place(), "Placing test beam should succeed")
	_check(not game.builder.sim_verified, "Mutating machine via place() must reset sim_verified to false")
	game.builder.undo_last()
	game.builder.set_active(false)
	game.builder.clear_parts()
	var done: Dictionary = CAMPAIGN.completed_map(game.story_flags, game.visited)
	_check(bool(done.get("m1_workshop_bench", false)), "M1 should complete after Powered Axle Rig sim + crystal")
	_check(game.builder.unlocked_parts_filter.size() == 12, "After M1, unlocked parts should be 12")

	# Field Scanner locked before M2, unlocks right after M2!
	game._toggle_field_scanner()
	_check(not game.field_scanner_active, "Field Scanner must stay locked before M2")

	# M2: First Proving Grounds trial
	game._on_trial_completed({
		"schema": "wonderforge.genesis.trial.v1",
		"status": "course_completed",
		"time_s": 24.5,
		"peak_speed_kmh": 48.0,
		"distance_m": 152.0,
		"charge_percent": 82.0,
		"blueprint": ROVER_BP.DEFAULT.duplicate(),
		"hypothesis": "Baseline run",
	})
	done = CAMPAIGN.completed_map(game.story_flags, game.visited)
	_check(bool(done.get("m2_rover_calibration", false)), "M2 should complete after baseline trial")
	game._toggle_field_scanner()
	await process_frame
	_check(game.field_scanner_active and game.hud.scanner_panel.visible, "Field Scanner should toggle ON after M2")
	_check("SURFACE:" in game.hud.scanner_body.text and "CONDUITS:" in game.hud.scanner_body.text and "RELICS:" in game.hud.scanner_body.text, "Scanner readout missing expected sections: %s" % game.hud.scanner_body.text)
	game._toggle_field_scanner()

	# M3: Bridge repaired -> opens Windward & unlocks Steel/Tower/Rope
	game.quest._pending_eval = {"connected_parts": 3, "span_x_m": 4.4}
	game.quest._finish_pass_test()
	done = CAMPAIGN.completed_map(game.story_flags, game.visited)
	_check(bool(done.get("m3_ribbon_gorge", false)), "M3 should complete when Ribbon Bridge passes")
	_check(bool(game.landscape.windward_gate_col_shape.disabled), "Windward Gate collider should be disabled")

	# M4: Millrace Sluice & Gear Ratio Rig (stall / 60%+16:16 stall / 30%+8:32 stall / cavitation / calibrated)
	var mill_init: Dictionary = game.contraptions.compute_mill_state()
	_check(not bool(mill_init["ok"]), "Initial Mill state must fail/stall")
	game.contraptions.mill_sluice_idx = 1 # 60% flow
	game.contraptions.mill_gear_idx = 1   # 16:16 Direct -> MUST still stall!
	_check(not bool(game.contraptions.compute_mill_state()["ok"]), "60% + 16:16 direct must fail (stall)")
	game.contraptions.mill_sluice_idx = 0 # 30% flow
	game.contraptions.mill_gear_idx = 2   # 8:32 -> MUST fail low flow!
	_check(not bool(game.contraptions.compute_mill_state()["ok"]), "30% + 8:32 must fail due to low headwater")
	game.contraptions.mill_sluice_idx = 3 # 100% flow -> cavitation
	game.contraptions.mill_gear_idx = 2   # 8:32
	_check(not bool(game.contraptions.compute_mill_state()["ok"]), "100% sluice must fail due to cavitation")
	game.contraptions.mill_sluice_idx = 1 # 60% -> set to 80% via cycle_mill_sluice
	game._handle_contraption_interaction({"kind": "mill_sluice"})
	done = CAMPAIGN.completed_map(game.story_flags, game.visited)
	_check(bool(done.get("m4_millrace_gears", false)), "M4 must complete at 80% flow + 8:32 torque gear")

	# M5: Foundry Counterweight Demo + Foundry Hydraulic Hoist Pad
	game.contraptions.foundry_cw_idx = 1 # 200 kg -> cycles to 240 kg (480 kg*m equilibrium)
	game._handle_contraption_interaction({"kind": "foundry_cw"})
	_check(bool(game.contraptions.compute_foundry_balance_state()["ok"]), "Foundry counterweight 240 kg @ 2.0 m must reach equilibrium")
	_check(bool(game.visited.get("contraption.foundry_balance", false)), "Foundry counterweight equilibrium must record discovery flag")
	var fd_y: float = game.landscape.height_at(52.0, -38.0)
	game.builder.graph.add_node(_make_node("f1", "struct.foundation", Vector3(52.0, fd_y + 0.15, -38.0), true))
	game.builder.graph.add_node(_make_node("f2", "power.battery", Vector3(50.75, fd_y + 0.15, -38.0)))
	game.builder.graph.add_node(_make_node("f3", "motion.piston", Vector3(52.0, fd_y + 0.65, -38.0)))
	game.builder.graph.add_node(_make_node("f4", "struct.beam.steel", Vector3(52.0, fd_y + 1.25, -38.0)))
	var fe1: Dictionary = game.builder.graph.add_edge({"from_node": "f1", "to_node": "f2", "from_socket": "X_NEG", "to_socket": "MOUNT_BOTTOM", "edge_type": "rigid"})
	var fe2: Dictionary = game.builder.graph.add_edge({"from_node": "f1", "to_node": "f3", "from_socket": "Y_POS", "to_socket": "MOUNT_BASE", "edge_type": "rigid"})
	var fe3: Dictionary = game.builder.graph.add_edge({"from_node": "f3", "to_node": "f4", "from_socket": "MOUNT_HEAD", "to_socket": "Y_NEG", "edge_type": "hydraulic"})
	_check(bool(fe1.get("ok", false)) and bool(fe2.get("ok", false)) and bool(fe3.get("ok", false)), "Foundry edges must connect cleanly: %s %s %s" % [fe1, fe2, fe3])
	var fd_sim: Dictionary = game.builder.start_simulation("creator")
	_check(bool(fd_sim.get("ok", false)), "Foundry Hoist sim should compile")
	game._evaluate_nearby_invention_pads()
	game.builder.stop_simulation()
	game.builder.clear_parts()
	done = CAMPAIGN.completed_map(game.story_flags, game.visited)
	_check(bool(done.get("m5_foundry_hoist", false)), "M5 must complete after Foundry Hoist sim")

	# M6: Verdant Solar-Hydro Controller
	_check(not bool(game.contraptions.compute_grove_state()["ok"]), "Initial Grove state must drain pond")
	game.contraptions.solar_tilt_idx = 3 # 65 deg (low solar yield)
	game.contraptions.pump_duty_idx = 1  # 60% Balanced Hysteresis -> must FAIL without reporting BALANCED!
	var bad_grove: Dictionary = game.contraptions.compute_grove_state()
	_check(not bool(bad_grove["ok"]), "Grove 65 deg + 60% duty must fail solar yield check")
	_check(not str(bad_grove["status"]).contains("BALANCED"), "Failing Grove state must never print BALANCED ECOLOGY!, got: %s" % str(bad_grove["status"]))
	game.contraptions.solar_tilt_idx = 0 # cycles -> 1 (25 deg)
	game.contraptions.pump_duty_idx = 1  # 60% Balanced
	game._handle_contraption_interaction({"kind": "grove_solar"})
	done = CAMPAIGN.completed_map(game.story_flags, game.visited)
	_check(bool(done.get("m6_verdant_balance", false)), "M6 must complete at 25 deg + 60% duty")
	_check(game.rover.solar_trickle_enabled, "M6 must enable solar_trickle_enabled on ForgeRover")

	# M7: Second comparative trial + Observatory 3-Mirror Triangulation
	game._on_trial_completed({
		"schema": "wonderforge.genesis.trial.v1",
		"status": "course_completed",
		"time_s": 21.8,
		"peak_speed_kmh": 55.0,
		"distance_m": 152.0,
		"charge_percent": 79.0,
		"blueprint": ROVER_BP.DEFAULT.duplicate(),
		"hypothesis": "2nd comparative run",
	})
	_check(game.engineering_journal.records.size() == 2, "Expected 2 comparative trials recorded")
	for mi in range(3):
		for _t in range(8):
			if int(game.contraptions.mirror_steps[mi]) == 0:
				break
			game._handle_contraption_interaction({"kind": "obs_mirror", "index": mi})
	_check(game.contraptions.mirror_steps == ([0, 0, 0] as Array[int]), "All 3 Observatory mirrors must align to 0 deg, got %s" % str(game.contraptions.mirror_steps))
	_check(game.contraptions.observatory_solved, "Observatory beams must lock once all 3 mirrors hit 0 deg")
	done = CAMPAIGN.completed_map(game.story_flags, game.visited)
	_check(bool(done.get("m7_astral_orrery", false)), "M7 should complete when Observatory solved + guilds + 2 trials")
	_check(game.contraptions.vault_unlocked and game.contraptions._vault_col_shape.disabled, "M7 must unseal Sunken Vault Gate")
	_check(game.builder.unlocked_parts_filter.size() == 42, "After M7, all 42/42 parts unlocked")

	# M8: Canyon Terrain + Resonance Pillars + Master Core
	var vault_h: float = game.landscape.height_at(18.0, -64.0)
	_check(absf(vault_h - 1.45) < 0.6, "Sunken Loom Vault floor should be carved around y=1.45, got %.2f" % vault_h)
	var target_freqs: Array[int] = [2, 0, 3]
	for pi in range(3):
		for _p in range(4):
			if int(game.contraptions.resonance_choices[pi]) == target_freqs[pi]:
				break
			game._handle_contraption_interaction({"kind": "vault_pillar", "index": pi})
	game._handle_contraption_interaction({"kind": "vault_core"})
	done = CAMPAIGN.completed_map(game.story_flags, game.visited)
	_check(bool(done.get("m8_sunken_loom", false)), "M8 must complete once 330/220/440 Hz pillars lock + Core calibrated")
	_check(game.rover.efficiency_multiplier < 0.9, "M8 must activate Master Overdrive efficiency multiplier on ForgeRover")

	# Relics: discover all 10
	for rel in CAMPAIGN.RELICS:
		game.quest.discover_relic(rel)
	_check(CAMPAIGN.discovered_relic_count(game.visited) == 10, "All 10 Survey Relics must be discoverable")

	# 720p layout non-overlap check: TopNavigation vs ToastPanel, QuestLogPanel, and AudioCaptionPanel vs BottomModeBar
	root.size = Vector2i(1280, 720)
	game.hud.notice("720p HUD BOUNDARY TEST")
	game.hud.show_audio_caption("♪ TEST CAPTION — 330 Hz Non-Overlap Check")
	await process_frame
	var top_nav: Control = game.hud.mission_label.get_parent().get_parent() as Control
	var quest_log: Control = game.hud.banner_label.get_parent().get_parent() as Control
	var bottom_bar: Control = game.hud.build_label.get_parent().get_parent() as Control
	var cap_panel: Control = game.hud.caption_panel
	_check(top_nav.get_global_rect().end.y <= quest_log.get_global_rect().position.y + 1.0, "TopNavigation must sit above QuestLogPanel")
	_check(top_nav.get_global_rect().end.x <= game.hud.toast_panel.get_global_rect().position.x, "TopNavigation right (%.1f) must clear ToastPanel left (%.1f) at 720p" % [top_nav.get_global_rect().end.x, game.hud.toast_panel.get_global_rect().position.x])
	_check(not cap_panel.get_global_rect().intersects(bottom_bar.get_global_rect()), "AudioCaptionPanel %s must not intersect BottomModeBar %s at 720p" % [cap_panel.get_global_rect(), bottom_bar.get_global_rect()])

	# Codex modal across tabs & blueprint projection
	game._toggle_codex()
	await process_frame
	_check(game.codex.active, "Codex modal should open cleanly")
	for tab_i in range(4):
		game.codex._select_tab(tab_i)
		await process_frame
		var tab_body: Control = game.codex._tab_bodies[tab_i]
		_check(game.codex._card.get_global_rect().encloses(tab_body.get_global_rect()), "Codex tab %d overflowed CodexCard at 720p" % tab_i)
	game.codex.blueprint_selected.emit("bp_hydraulic_crane")
	game.codex.close_codex()
	await process_frame
	_check(game.builder.active and game.builder.blueprint_guide_visible, "Blueprint project signal must open build guide hologram")
	game.builder.clear_blueprint_guide()
	game.builder.set_active(false)

	# Save & Load round-trip via SaveGuard (M8 restored) + F9 Rollback to Act I partial state
	_check(game._save_game(), "Campaign save must validate cleanly via SaveGuard")
	game.visited.clear()
	game._load_game()
	await process_frame
	var loaded_done: Dictionary = CAMPAIGN.completed_map(game.story_flags, game.visited)
	_check(bool(loaded_done.get("m8_sunken_loom", false)) and CAMPAIGN.discovered_relic_count(game.visited) == 10, "Load must restore M8 & 10 relics")
	_check(game.contraptions.vault_unlocked and game.contraptions.observatory_solved, "Load must restore unlocked Vault Gate & Observatory beams")

	var act1_save := {
		"schema": "wonderforge.genesis.save.v1",
		"player": [0.0, 0.5, 14.0],
		"visited": {"dial.m0_0": true, "dial.m1_-3": true, "dial.m2_-2": true},
		"resources": game.DEFAULT_RESOURCES.duplicate(),
		"story": {"workshop": false, "beacon": false, "constructed": false, "rover": false, "met_orrin": false, "met_maeve": false, "kit_granted": false, "bridge_repaired": false, "ford_detour_crossed": false},
		"assembly": {"schema": "wonderforge.genesis.assembly.v1", "parts": []},
		"machine_graph": GRAPH.new().to_dict(),
		"rover_blueprint": ROVER_BP.DEFAULT.duplicate(),
		"journal_version": "wonderforge.genesis.journal.v1",
	}
	_check(SAVE_GUARD.write_atomic(act1_save, game.SAVE_PATH), "Act I rollback test save must validate")
	game._load_game()
	await process_frame
	_check(not game.contraptions.mill_solved and not game.contraptions.observatory_solved, "Loading Act I save after M8 must reset solved contraption flags")
	_check(not game.contraptions.vault_unlocked and not game.contraptions._vault_col_shape.disabled, "Loading Act I save must re-seal Vault Gate")
	_check(game.contraptions.mirror_steps == ([0, -3, -2] as Array[int]), "Loading Act I partial save must restore partial mirror_steps [0, -3, -2], got %s" % str(game.contraptions.mirror_steps))

	# Clean exit without leaked dynamic nodes & restore user save files
	game.builder.clear_parts()
	root.remove_child(game)
	game.queue_free()
	await process_frame
	await process_frame
	_restore_user_files()
	print("STORY_CAMPAIGN_SMOKE_PASS")
	quit(0)
