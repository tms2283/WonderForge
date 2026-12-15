extends SceneTree

# Comprehensive verification for physics, character rig, camera auto-follow,
# machine simulation drive controls, HUD wayfinding, and quality profile parity.
# Run: godot --headless --path . --script res://tests/polish_overhaul_smoke.gd

const MAIN_SCENE := preload("res://scenes/Main.tscn")
const INPUTS := preload("res://scripts/input_actions.gd")
const ROVER := preload("res://scripts/vehicle.gd")
const MODEL := preload("res://scripts/rover_blueprint.gd")
const CATALOG := preload("res://scripts/part_catalog.gd")
const GRAPH := preload("res://scripts/machine_graph.gd")
const PHYS := preload("res://scripts/physics_assembly.gd")

var errors: Array[String] = []

func _initialize() -> void:
	call_deferred("_run")

func _check(ok: bool, msg: String) -> void:
	if not ok:
		errors.append(msg)
		push_error("WF OVERHAUL TEST FAIL: " + msg)

func _wait_frames(n: int) -> void:
	for _i in range(n):
		await process_frame

func _wait_physics(n: int) -> void:
	for _i in range(n):
		await physics_frame

func _run() -> void:
	INPUTS.install()
	root.size = Vector2i(1280, 720)

	var game := MAIN_SCENE.instantiate()
	root.add_child(game)
	await _wait_frames(6)
	await _wait_physics(4)
	game.hud.toggle_help()
	await _wait_frames(2)

	# 0. Round 2 HUD non-overlap & clean startup check
	_check(not game.hud.toast_panel.visible, "No redundant startup ToastPanel clutter on opening")
	var top_nav := game.hud.find_child("TopNavigation", true, false) as Control
	var quest_panel := game.hud.find_child("QuestLogPanel", true, false) as Control
	_check(top_nav != null and quest_panel != null, "TopNavigation and QuestLogPanel exist")
	if top_nav != null and quest_panel != null:
		_check(top_nav.global_position.y + top_nav.size.y <= quest_panel.global_position.y + 1.0, "TopNavigation never overlaps QuestLogPanel (top_bottom=%.1f <= quest_top=%.1f)" % [top_nav.global_position.y + top_nav.size.y, quest_panel.global_position.y])

	# 1. Sculpted Main Character, Sculpted Rover & Proving Grounds arch clearance verification
	var p: GenesisPlayer = game.player
	_check(p.model != null and p.model.name == "SculptedInventorCharacter", "Player uses sculpted rig")
	_check(game.rover.find_child("SculptedRoverBodyShell", true, false) != null, "ForgeRover uses sculpted body shell")
	_check(game.rover.find_child("FenderFlareFront_1", true, false) != null, "ForgeRover has sculpted fender flares")
	var gate6 := game.proving_grounds.find_child("CourseGate_06", true, false) as Node3D
	var gate6_arch := gate6.find_child("GateArch", true, false) as Node3D if gate6 != null else null
	_check(gate6_arch != null and gate6_arch.position.y >= 6.0, "Proving Grounds Finish Gate 6 arch elevated clear of start sightline")
	_check(p.left_knee != null and p.right_knee != null and p.left_elbow != null and p.right_elbow != null, "Player has articulated knees and elbows")
	_check(p.cloak_mid != null and p.cloak_tip != null, "Player has multi-segment cloth cape")
	_check(p.right_elbow.find_child("BrassWristCompass", true, false) != null, "BrassWristCompass attached to right forearm (not floating)")
	_check(p.head_pivot.find_child("ForeheadGoggles", true, false) != null, "Forehead goggles mounted on head pivot")
	_check(p.shadow_disc != null, "Player has grounded contact shadow disc")

	# 2. Player platforming physics (jump, coyote time, movement, trailing cape, grounded shadow)
	await _wait_physics(12)
	var y_before_jump: float = p.global_position.y
	Input.action_press("wf_jump")
	await _wait_physics(16)
	Input.action_release("wf_jump")
	_check(p.global_position.y > y_before_jump + 0.65, "Player jump launches cleanly (y %.2f -> %.2f)" % [y_before_jump, p.global_position.y])
	_check(p.shadow_disc.global_position.y < p.global_position.y - 0.3, "GroundContactShadow stays pinned near ground while airborne (shadow_y=%.2f < player_y=%.2f)" % [p.shadow_disc.global_position.y, p.global_position.y])
	await _wait_physics(45)

	# Verify cape trails BACKWARD (+Z -> negative cloak.rotation.x) when sprinting forward
	p.velocity = Vector3(0.0, 0.0, -11.0)
	for _k in range(18):
		p._animate_character(0.03, true, true, 0.0)
	_check(p.cloak.rotation.x < -0.15, "Half-cape trails backward (+Z) during sprint instead of clipping forward (rx=%.3f)" % p.cloak.rotation.x)
	p.velocity = Vector3.ZERO

	# Verify ToastPanel auto-dismisses after notice timeout
	game.hud.notice("Temporary test notice")
	_check(game.hud.toast_panel.visible, "ToastPanel visible immediately after notice()")
	game.hud._process(5.5)
	_check(not game.hud.toast_panel.visible, "ToastPanel auto-dismisses after 5s timeout")

	# Verify quality_profiles grass_instances & DistantValleyMountainRim
	_check(game.landscape.grass_instances == int(game.quality_settings["grass_instances"]), "Landscape uses quality_settings.grass_instances")
	_check(game.landscape.find_child("DistantValleyMountainRim", true, false) != null, "DistantValleyMountainRim surrounds playable valley")

	# 3. HUD Compass & Single Objective Wayfinder progression + Proving Grounds gate wayfinding
	_check(game.hud.compass_panel.visible and game.hud.compass_label.text.contains("ORRIN"), "Compass points to Orrin initially (got '%s')" % game.hud.compass_label.text)
	_check(game._wayfinder_marker.visible, "In-world objective diamond visible")
	var pos_orrin_marker: Vector3 = game._wayfinder_marker.position
	game.story_flags["met_orrin"] = true
	game._update_hud()
	await _wait_physics(2)
	_check(game.hud.compass_label.text.contains("WORKSHOP CRYSTAL"), "Compass advances to Workshop Crystal after meeting Orrin (got '%s')" % game.hud.compass_label.text)
	_check(game._wayfinder_marker.position.distance_to(pos_orrin_marker) > 3.0, "Wayfinder marker moves to new objective")
	game.story_flags["met_orrin"] = false
	game._update_hud()

	# Verify active Proving Grounds trial switches compass to Gate 1
	game._on_garage_trial(MODEL.DEFAULT, "Wayfinder Gate Check")
	await _wait_physics(2)
	_check(game.hud.compass_label.text.contains("PROVING GROUNDS GATE 1"), "Compass points to active Proving Grounds gate during trial (got '%s')" % game.hud.compass_label.text)
	game.proving_grounds.stop_trial()
	game.rover.driving = false
	game.player.set_driving(false)
	game._update_hud()

	# 4. Camera Auto-Follow while driving & Rover Suspension Drop + Slope Parking Hold
	var r: GenesisRover = game.rover
	r.apply_build(MODEL.DEFAULT)
	r.use_external_input = true
	r.external_throttle = 1.0
	r.external_steer = 0.85
	r.external_brake = false
	r.reset_trial(Vector3(21.0, game.landscape.height_at(21.0, 46.0) + 0.8, 46.0), Vector3(21.0, 0.0, 62.0))
	game.follow.target = r
	game.follow.align_behind_direction(Vector3.BACK, true)
	var yaw_start: float = game.follow.orbit_yaw
	await _wait_physics(50)
	var yaw_end: float = game.follow.orbit_yaw
	_check(absf(angle_difference(yaw_start, yaw_end)) > 0.12, "Camera auto-follows behind turning rover without manual drag (dyaw=%.3f)" % angle_difference(yaw_start, yaw_end))

	# Test parked hill-hold on 15-degree ramp
	var slope_arena := Node3D.new()
	root.add_child(slope_arena)
	var ramp := StaticBody3D.new()
	var rcol := CollisionShape3D.new()
	var rbox := BoxShape3D.new()
	rbox.size = Vector3(14.0, 1.0, 30.0)
	rcol.shape = rbox
	ramp.add_child(rcol)
	ramp.position = Vector3(-120.0, 4.0, 0.0)
	ramp.rotation.x = -deg_to_rad(14.0)
	slope_arena.add_child(ramp)
	await _wait_physics(3)

	r.use_external_input = true
	r.external_throttle = 0.0
	r.external_steer = 0.0
	r.external_brake = true
	r.reset_trial(Vector3(-120.0, 5.2, 0.0), Vector3(-120.0, 5.2, 20.0))
	r.driving = false # Parked!
	await _wait_physics(25)
	var parked_pos := r.global_position
	await _wait_physics(60)
	var drift_m := r.global_position.distance_to(parked_pos)
	_check(drift_m < 0.35, "Parked rover holds position on 14-deg slope without sliding downhill (drift=%.3fm)" % drift_m)

	# Drop rover from 3.5m above flat slab -> verify finite & no trampoline launch skyward
	r.reset_trial(Vector3(-120.0, 7.6, 0.0), Vector3(-120.0, 7.6, 20.0))
	r.driving = true
	await _wait_physics(55)
	_check(r.linear_velocity.is_finite() and absf(r.linear_velocity.y) < 3.5, "Rover absorbs 3.5m drop cleanly without pogo-bouncing (vy=%.2f)" % r.linear_velocity.y)

	slope_arena.queue_free()
	await _wait_physics(2)

	# 5. Built-Machine Physics: Custom COM, Rubber Friction, Live Motor Direction Reversal
	var phys := PHYS.new()
	root.add_child(phys)
	var g := GRAPH.new()
	var f_spec := CATALOG.get_part("struct.foundation")
	var m_spec := CATALOG.get_part("power.motor")
	var w_spec := CATALOG.get_part("wheel.small")
	var b_spec := CATALOG.get_part("power.battery")
	g.add_node(GRAPH.make_node_record("f", "struct.foundation", Transform3D(Basis.IDENTITY, Vector3(0, 2, 0)), f_spec["dimensions"], f_spec["mass_kg"], "stone", f_spec["sockets"], true))
	g.add_node(GRAPH.make_node_record("bat", "power.battery", Transform3D(Basis.IDENTITY, Vector3(-1.0, 2.3, 0)), b_spec["dimensions"], b_spec["mass_kg"], "steel", b_spec["sockets"], false))
	g.add_node(GRAPH.make_node_record("m", "power.motor", Transform3D(Basis.IDENTITY, Vector3(0, 2.4, 0)), m_spec["dimensions"], m_spec["mass_kg"], "steel", m_spec["sockets"], false))
	g.add_node(GRAPH.make_node_record("w", "wheel.small", Transform3D(Basis.IDENTITY, Vector3(0, 2.4, 0.5)), w_spec["dimensions"], w_spec["mass_kg"], "rubber", w_spec["sockets"], false))
	g.add_edge({"id": "e1", "from_node": "f", "from_socket": "Y_POS", "to_node": "m", "to_socket": "MOUNT_BOTTOM", "edge_type": "rigid", "axis_local": [0, 0, 1]})
	g.add_edge({"id": "e2", "from_node": "f", "from_socket": "X_NEG", "to_node": "bat", "to_socket": "MOUNT_BOTTOM", "edge_type": "rigid", "axis_local": [0, 0, 1]})
	g.add_edge({"id": "e3", "from_node": "m", "from_socket": "B", "to_node": "w", "to_socket": "A", "edge_type": "axle", "axis_local": [0, 0, 1], "motor_enabled": true, "motor_target_vel": 6.0, "motor_max_torque": 45.0})
	var rep := phys.compile(g, "creator")
	_check(bool(rep.get("ok", false)), "Machine compiles with wheel + motor")
	var wheel_body: RigidBody3D = phys.node_to_body["w"]
	_check(wheel_body.center_of_mass_mode == RigidBody3D.CENTER_OF_MASS_MODE_CUSTOM and wheel_body.center_of_mass.is_zero_approx(), "SimCluster uses mass-weighted custom COM")
	_check(wheel_body.physics_material_override != null and wheel_body.physics_material_override.friction >= 1.2, "Wheel cluster receives high-grip rubber PhysicsMaterial")
	await _wait_physics(20)
	var w_z_fwd := wheel_body.angular_velocity.z
	phys.set_drive_direction(-1.0)
	await _wait_physics(35)
	var w_z_rev := wheel_body.angular_velocity.z
	_check(w_z_fwd * w_z_rev < 0.0, "set_simulation_drive(-1.0) reverses live motor direction (fwd=%.2f, rev=%.2f)" % [w_z_fwd, w_z_rev])
	phys.queue_free()

	# 6. World Environment & Gameplay Expansion Checks (Wildflowers, Shrubs, Swallows, Caches, Ramp, Overdrive, ORBIT)
	_check(game.landscape.find_child("Instanced_MeadowWildflowers", true, false) != null, "Meadow wildflowers instanced")
	_check(game.landscape.find_child("Instanced_ValleyShrubs", true, false) != null, "Valley shrubs instanced")
	_check(game.landscape.find_child("ValleySwallow_0", true, false) != null, "Soaring valley swallows spawned")
	_check(game.proving_grounds.find_child("TrialJumpRamp", true, false) != null, "Proving Grounds stunt jump ramp built")
	_check(game.landscape.field_caches.size() == 8, "8 Field Supply Caches placed across FoundersValley")
	var alloy_before := int(game.resources.get("alloy", 0))
	var cache0_pos: Vector3 = game.landscape.field_caches[0]["world_pos"]
	game._check_field_caches(cache0_pos)
	_check(game._collected_cache_count() == 1 and int(game.resources.get("alloy", 0)) > alloy_before, "Field Supply Cache collection grants resources and tracks count")
	game.mentor.set_guidance_context("caches 1/8")
	var mentor_reply: String = game.mentor.offline_answer("How does Overdrive boost work?")
	_check(mentor_reply.contains("SHIFT") and mentor_reply.contains("caches 1/8"), "ORBIT offline mentor incorporates overdrive tips and live valley context")

	# Verify ForgeRover Overdrive boost activates on wf_sprint + forward
	r.use_external_input = false
	r.driving = true
	r.battery_remaining = 100.0
	Input.action_press("wf_forward")
	Input.action_press("wf_sprint")
	await _wait_physics(6)
	_check(r.boost_active, "ForgeRover engages Overdrive boost when wf_sprint + wf_forward held")
	Input.action_release("wf_sprint")
	Input.action_release("wf_forward")
	r.driving = false

	game.queue_free()
	await _wait_frames(3)

	if errors.is_empty():
		print("WF POLISH OVERHAUL PASS: sculpted character/NPCs, responsive jump, compass/wayfinder, camera auto-follow, rover hill-hold & drop, simulation COM/friction/drive")
		quit(0)
	else:
		printerr("WF POLISH OVERHAUL FAIL: ", errors)
		quit(1)
