extends SceneTree

# Gate P0 automated Godot engine contracts:
# 1. 720p & 1080p UI fit (splash, garage buttons, journal modal, build hotbar)
# 2. Build mode reticle & hotbar sync
# 3. Rover forward drive direction matching front bumper (+Z & -Z), spawn wheel contact,
#    wheel parameter changes, rollover recovery, and finite-velocity safety
# 4. Checkpoint order enforcement (out-of-order rejected, ordered completes)
# 5. Proving grounds & road tree exclusion
# 6. Save v1 compatibility & corrupt journal resilience

const MAIN_SCENE := preload("res://scenes/Main.tscn")
const MODEL := preload("res://scripts/rover_blueprint.gd")
const ROVER := preload("res://scripts/vehicle.gd")
const COURSE := preload("res://scripts/trial_course.gd")
const JOURNAL := preload("res://scripts/engineering_journal.gd")
const SAVE := preload("res://scripts/save_guard.gd")
const WORLD := preload("res://scripts/world_gen.gd")
const INPUTS := preload("res://scripts/input_actions.gd")

var errors: Array[String] = []

func _initialize() -> void:
	call_deferred("_run")

func _check(ok: bool, message: String) -> void:
	if not ok:
		errors.append(message)
		push_error("WF P0 CONTRACT FAIL: " + message)

func _fits_in_viewport(ctrl: Control, vp_size: Vector2, label: String) -> void:
	var r := ctrl.get_global_rect()
	var margin := 2.0
	var ok := (
		r.position.x >= -margin
		and r.position.y >= -margin
		and r.end.x <= vp_size.x + margin
		and r.end.y <= vp_size.y + margin
		and r.size.x > 1.0
		and r.size.y > 1.0
	)
	_check(ok, "%s fits in %dx%d (rect=%s)" % [label, int(vp_size.x), int(vp_size.y), str(r)])

func _wait_frames(n: int) -> void:
	for _i in range(n):
		await process_frame

func _wait_physics(n: int) -> void:
	for _i in range(n):
		await physics_frame

func _run() -> void:
	INPUTS.install()

	# 1 & 2. UI fit at 720p & 1080p + Build Mode + Tree Exclusion
	root.size = Vector2i(1280, 720)
	var game := MAIN_SCENE.instantiate()
	root.add_child(game)
	await _wait_frames(5)

	var vp720 := game.get_viewport().get_visible_rect().size
	_fits_in_viewport(game.hud.splash_card, vp720, "Splash card 720p")
	_check(not game.player.interaction_enabled and not game.follow.controls_enabled, "Splash blocks player movement and camera orbit")
	_check(game.hud.splash_start_btn.has_focus(), "Splash start button receives initial focus")
	_check(game.hud.splash_start_btn.get_theme_color("font_focus_color") == Color("102f3c"), "Splash start button has readable dark focus text")
	_check(game.hud.journal_close_btn.get_theme_color("font_focus_color") == Color("102f3c"), "Journal close button has readable dark focus text")

	await _wait_physics(15)
	_check(int(game.rover.get_telemetry()["wheel_contact"]) == 4, "Initial parked rover settles with 4/4 wheels (got %d)" % int(game.rover.get_telemetry()["wheel_contact"]))

	game.hud.toggle_help()
	await _wait_frames(2)
	_check(game.player.interaction_enabled and game.follow.controls_enabled, "Dismissing splash enables player and camera")

	# Build mode reticle, hotbar, no context overlap, overlay restore across F1/J, and face-snap 7m assembly
	game.builder.set_active(true)
	game._update_hud()
	await _wait_frames(2)
	_check(game.hud.build_reticle.visible, "Build reticle visible in build mode")
	_check(game.hud.build_hotbar.visible and game.hud.hotbar_buttons.size() == 6, "Build 1-6 hotbar visible")
	_check(game.follow.build_mode, "Camera shifts to over-the-shoulder offset in build mode")
	game.hud.set_context("E / SHOULD STAY HIDDEN IN BUILD MODE")
	_check(not game.hud.context_hud.visible, "WorldInteractionPrompt suppressed in build mode so it never overlaps hotbar")
	game.hud.hotbar_part_selected.emit(4)
	_check(game.builder.selected == 4 and game.hud.build_label.text.contains("COPPER"), "Hotbar updates selected part")
	_fits_in_viewport(game.hud.build_hotbar, vp720, "Build hotbar 720p")
	# Toggling help or journal while in build mode must restore build overlays on close
	game.hud.toggle_help()
	_check(not game.hud.build_reticle.visible and not game.hud.build_hotbar.visible, "Splash hides build overlays while open")
	game.hud.toggle_help()
	_check(game.hud.build_reticle.visible and game.hud.build_hotbar.visible, "Closing splash restores build overlays")
	game._show_trial_journal()
	_check(not game.hud.build_reticle.visible, "Journal hides build overlays while open")
	game.hud.close_journal()
	_check(game.hud.build_reticle.visible and game.hud.build_hotbar.visible, "Closing journal restores build overlays")

	# Face-snap 3 Timber beams to verify 7m connected challenge works interactively
	game.builder.select(0)
	game.builder.ghost.global_position = Vector3(-10.0, game.landscape.height_at(-10.0, 20.0) + 0.175, 20.0)
	game.builder.preview_legal = true
	_check(game.builder.place(), "Place first beam for snap test")
	await _wait_physics(3)
	for _snap_idx in range(2):
		var last_node := game.builder.parts_root.get_child(game.builder.parts_root.get_child_count() - 1) as Node3D
		game.follow.camera.global_position = last_node.global_position + Vector3(5.0, 0.2, 0.0)
		game.follow.camera.look_at(last_node.global_position, Vector3.UP)
		game.builder.update_aim(game.get_viewport())
		_check(game.builder.aim_status == "READY" and game.builder.preview_legal, "Side-face snap is legal (status=%s)" % game.builder.aim_status)
		_check(game.builder.place(), "Placed snapped beam")
		await _wait_physics(3)
	var snap_report: Dictionary = game.builder.structure_report()
	_check(bool(snap_report.get("design_ready", false)) and int(snap_report.get("largest_connected", 0)) == 3, "Three face-snapped beams complete 7m connected milestone (%s)" % str(snap_report))
	game.builder.clear_parts()
	game.builder.set_active(false)
	game._update_hud()

	# Camera collision avoidance check (wall 1.4m behind pivot must keep camera in front of wall)
	var cam_wall := StaticBody3D.new()
	var cam_col := CollisionShape3D.new()
	var cam_box := BoxShape3D.new()
	cam_box.size = Vector3(20.0, 8.0, 1.0)
	cam_col.shape = cam_box
	cam_wall.add_child(cam_col)
	cam_wall.position = game.player.global_position + Vector3(0.0, 1.5, 1.9)
	game.add_child(cam_wall)
	await _wait_physics(3)
	game.follow.target = game.player
	game.follow.build_mode = false
	game.follow.orbit_yaw = 0.0
	game.follow.orbit_pitch = -0.1
	var cam_pivot: Vector3 = game.follow._pivot_for(game.player)
	var cam_wanted: Vector3 = cam_pivot + game.follow._offset_vector()
	var cam_resolved: Vector3 = game.follow._resolve_collision(cam_pivot, cam_wanted)
	_check(cam_resolved.z < cam_wall.position.z - 0.5, "Camera collision stays strictly in front of wall (resolved=%.2f < front=%.2f)" % [cam_resolved.z, cam_wall.position.z - 0.5])
	cam_wall.queue_free()
	await _wait_frames(1)

	# Garage fit at 720p
	game._open_garage()
	await _wait_frames(3)
	for child in game.garage.find_children("*", "Button", true, false):
		var btn := child as Button
		if btn.visible and not (btn is OptionButton):
			_fits_in_viewport(btn, vp720, "Garage button '%s' 720p" % btn.text)
	game.garage.close_garage()
	await _wait_frames(2)

	# Journal modal fit at 720p
	game._show_trial_journal()
	await _wait_frames(3)
	_check(game.hud.is_journal_open(), "Journal modal opens on J action")
	_fits_in_viewport(game.hud.journal_card, vp720, "Journal modal card 720p")
	_fits_in_viewport(game.hud.journal_close_btn, vp720, "Journal close button 720p")
	game.hud.close_journal()
	await _wait_frames(2)

	# 1080p resize check (including disabled stretch / raw viewport size check)
	root.size = Vector2i(1920, 1080)
	await _wait_frames(4)
	var vp1080 := game.get_viewport().get_visible_rect().size
	game.hud.toggle_help()
	await _wait_frames(2)
	_fits_in_viewport(game.hud.splash_card, vp1080, "Splash card 1080p")
	game.hud.toggle_help()
	game._open_garage()
	await _wait_frames(3)
	for child in game.garage.find_children("*", "Button", true, false):
		var btn := child as Button
		if btn.visible and not (btn is OptionButton):
			_fits_in_viewport(btn, vp1080, "Garage button '%s' 1080p" % btn.text)
	game.garage.close_garage()
	await _wait_frames(2)

	# Tree exclusion check on actual placed tree positions
	_check(game.landscape.tree_positions.size() == game.landscape.tree_instances, "All trees placed (%d/%d)" % [game.landscape.tree_positions.size(), game.landscape.tree_instances])
	var excluded_hits := 0
	for pos in game.landscape.tree_positions:
		if WORLD.is_tree_excluded(pos.x, pos.y):
			excluded_hits += 1
	_check(excluded_hits == 0, "Zero trees inside excluded roads/proving grounds/courtyard (found %d)" % excluded_hits)
	for g in COURSE.GATE_COORDS:
		_check(WORLD.is_tree_excluded(g.x, g.y), "Gate %s excluded from trees" % str(g))

	# Driving mode HUD label, frame switching (scout/utility/racer), and Gate 1 drive
	for fr in ["scout", "utility", "racer"]:
		var fcfg := MODEL.DEFAULT.duplicate(true)
		fcfg["frame"] = fr
		game.rover.apply_build(fcfg)
		var f_start: Vector3 = game.proving_grounds.start_trial(fcfg, "Frame " + fr)
		var f_dir: Vector3 = game.proving_grounds.start_direction()
		game.rover.reset_trial(f_start, f_dir)
		game._update_hud()
		await _wait_physics(25)
		var ftel: Dictionary = game.rover.get_telemetry()
		_check(int(ftel["wheel_contact"]) >= 4, "Frame '%s' settles on proving grounds with 4/4 wheels (got %d)" % [fr, int(ftel["wheel_contact"])])
		_check(float(ftel["speed_kmh"]) < 5.0, "Frame '%s' does not freefall on trial start (speed=%.1f km/h)" % [fr, float(ftel["speed_kmh"])])
		Input.action_press("wf_forward")
		await _wait_physics(35)
		Input.action_release("wf_forward")
		_check(float(game.rover.get_telemetry()["speed_kmh"]) > 1.5, "Frame '%s' accelerates after frame switch" % fr)
	_check(game.hud.build_label.text.contains("DRIVING MODE"), "Driving mode updates bottom mode bar")
	game.proving_grounds.stop_trial()
	game.rover.driving = false

	game.queue_free()
	await _wait_frames(3)

	# 3 & 4. Isolated physics world: Rover forward axis, wheel contact, wheel params, rollover, finite velocity
	var phys_root := Node3D.new()
	phys_root.name = "RoverPhysicsHarness"
	root.add_child(phys_root)
	var floor_body := StaticBody3D.new()
	var floor_col := CollisionShape3D.new()
	var floor_shape := BoxShape3D.new()
	floor_shape.size = Vector3(120.0, 2.0, 120.0)
	floor_col.shape = floor_shape
	floor_col.position = Vector3(0.0, -1.0, 0.0)
	floor_body.add_child(floor_col)
	phys_root.add_child(floor_body)

	var rover := ROVER.new()
	phys_root.add_child(rover)
	await _wait_frames(2)

	# Bumper & wheel alignment check
	_check(rover.bumper_front.position.z > 0.0, "Front bumper is on +Z (VehicleBody3D forward)")
	_check(rover.bumper_rear.position.z < 0.0, "Rear bumper is on -Z")
	var steer_ok := true
	var wheel_debug: Array[String] = []
	for w in rover.all_wheels:
		wheel_debug.append("%s(steer=%s,trac=%s,z=%.2f)" % [w.name, str(w.use_as_steering), str(w.use_as_traction), w.position.z])
		if w.use_as_steering and w.position.z <= 0.0: steer_ok = false
		if w.use_as_traction and w.position.z >= 0.0: steer_ok = false
	_check(steer_ok, "Steering wheels at +Z front axle, traction at -Z rear axle: " + ", ".join(wheel_debug))

	# Wheel parameter change check
	var road_cfg := MODEL.DEFAULT.duplicate(true)
	road_cfg["tire"] = "road"
	rover.apply_build(road_cfg)
	var r_road := rover.all_wheels[0].wheel_radius
	var g_road := rover.all_wheels[0].wheel_friction_slip
	var mud_cfg := MODEL.DEFAULT.duplicate(true)
	mud_cfg["tire"] = "mud"
	rover.apply_build(mud_cfg)
	_check(rover.all_wheels[0].wheel_radius > r_road and rover.all_wheels[0].wheel_friction_slip > g_road, "Mud tires increase wheel radius and grip")

	# Spawn & drive toward +Z
	rover.reset_trial(Vector3(0.0, 0.55, 0.0), Vector3(0.0, 0.55, 20.0))
	await _wait_physics(20)
	_check(int(rover.get_telemetry()["wheel_contact"]) == 4, "Rover spawns cleanly with 4/4 wheel contact (got %d)" % int(rover.get_telemetry()["wheel_contact"]))

	Input.action_press("wf_forward")
	await _wait_physics(120)
	Input.action_release("wf_forward")
	_check(rover.global_position.z > 1.0, "Pressing wf_forward drives toward +Z front bumper (z=%.2f)" % rover.global_position.z)
	_check(rover.linear_velocity.is_finite(), "Rover velocity stays finite during drive")

	# Spawn & drive toward -Z
	rover.reset_trial(Vector3(0.0, 0.55, 0.0), Vector3(0.0, 0.55, -20.0))
	await _wait_physics(20)
	Input.action_press("wf_forward")
	await _wait_physics(120)
	Input.action_release("wf_forward")
	_check(rover.global_position.z < -1.0, "Pressing wf_forward drives toward -Z when aimed at -Z (z=%.2f)" % rover.global_position.z)

	# Steering check: facing +Z, pressing wf_left (+steering) turns toward +X (left)
	rover.reset_trial(Vector3(0.0, 0.55, 0.0), Vector3(0.0, 0.55, 20.0))
	await _wait_physics(20)
	Input.action_press("wf_forward")
	Input.action_press("wf_left")
	await _wait_physics(90)
	Input.action_release("wf_left")
	Input.action_release("wf_forward")
	_check(rover.global_position.x > 0.2 and rover.global_position.z > 0.5, "Pressing wf_left steers toward left (+X) while driving +Z (pos=%s)" % str(rover.global_position))

	# Rollover recovery & finite-velocity safety
	rover.rotation = Vector3(0.0, 0.3, PI)
	await _wait_physics(120) # ~2.0s at 60Hz -> auto-recovers after 1.8s
	_check(rover.global_transform.basis.y.y > 0.7, "Rover auto-recovers upright from rollover")
	rover.linear_velocity = Vector3(NAN, INF, 500.0)
	await _wait_physics(2)
	_check(rover.linear_velocity.is_finite() and rover.linear_velocity.length() <= 80.5, "Non-finite/extreme velocity clamped safely")

	# 5. Checkpoint order enforcement
	var course := COURSE.new()
	phys_root.add_child(course)
	await _wait_frames(2)
	var completed: Array[Dictionary] = []
	course.run_completed.connect(func(res: Dictionary) -> void: completed.append(res))
	course.start_trial(MODEL.DEFAULT, "Order check")
	# Touch gate 2..6 out of order first -> must NOT advance
	for idx in range(1, COURSE.GATE_COORDS.size()):
		var g := COURSE.GATE_COORDS[idx]
		course.update_drive(Vector3(g.x, 0.0, g.y), {"peak_speed_kmh": 15.0, "distance_m": 10.0, "charge_percent": 90.0, "wheel_contact": 4}, 0.5)
	_check(course.next_gate == 0 and completed.is_empty(), "Out-of-order gates do not advance trial")
	for g in COURSE.GATE_COORDS:
		course.update_drive(Vector3(g.x, 0.0, g.y), {"peak_speed_kmh": 18.0, "distance_m": 140.0, "charge_percent": 75.0, "wheel_contact": 4}, 1.0)
	_check(not course.active and completed.size() == 1, "In-order gates complete trial")

	phys_root.queue_free()
	await _wait_frames(2)

	# 6. Save v1 compatibility & corrupt journal resilience
	var save_path := "user://wf-p0-compat-test.json"
	for suffix in ["", ".bak", ".tmp"]:
		var p: String = save_path + str(suffix)
		if FileAccess.file_exists(p):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(p))
	var v1_payload := {
		"schema": "wonderforge.genesis.save.v1",
		"player": [1.5, 1.0, 16.5],
		"visited": {"The Founders' Workshop": true},
		"resources": {"timber": 24, "stone": 8, "alloy": 4, "energy": 0},
		"story": {"workshop": true, "beacon": true, "constructed": false, "rover": false},
		"assembly": {"schema": "wonderforge.genesis.assembly.v1", "parts": [{"kind": 0, "p": [0.0, 0.5, 0.0], "rot": 0.0}]},
		"rover_blueprint": MODEL.DEFAULT.duplicate(true),
		"journal_version": "wonderforge.genesis.journal.v1",
	}
	_check(SAVE.write_atomic(v1_payload, save_path), "v1 save payload writes cleanly")
	var loaded := SAVE.read_best(save_path)
	_check(bool(loaded.get("ok", false)) and loaded["data"]["schema"] == "wonderforge.genesis.save.v1", "v1 save reloads intact")
	for suffix in ["", ".bak", ".tmp"]:
		var p: String = save_path + str(suffix)
		if FileAccess.file_exists(p):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(p))

	# Corrupt journal resilience (back up real user journal if present)
	var j_abs := ProjectSettings.globalize_path(JOURNAL.SAVE_FILE)
	var had_j := FileAccess.file_exists(JOURNAL.SAVE_FILE)
	var prev_j := FileAccess.get_file_as_string(JOURNAL.SAVE_FILE) if had_j else ""
	for corrupt_body in ["{broken json", "[]", "{\"schema\":\"wrong\",\"trials\":[123]}", "{\"schema\":\"wonderforge.genesis.journal.v1\",\"trials\":[{\"schema\":\"wonderforge.genesis.trial.v1\",\"status\":\"course_completed\",\"time_s\":-5,\"blueprint\":{}}]}"]:
		var f := FileAccess.open(JOURNAL.SAVE_FILE, FileAccess.WRITE)
		f.store_string(corrupt_body)
		f.close()
		var j := JOURNAL.new()
		j.load_records()
		_check(j.records.is_empty(), "Corrupt journal payload safely rejected without crash")
	if had_j:
		var restore := FileAccess.open(JOURNAL.SAVE_FILE, FileAccess.WRITE)
		restore.store_string(prev_j)
		restore.close()
	elif FileAccess.file_exists(JOURNAL.SAVE_FILE):
		DirAccess.remove_absolute(j_abs)

	if errors.is_empty():
		print("WF P0 CONTRACTS PASS: 720p/1080p UI fit, build reticle/hotbar, rover +Z/-Z drive & rollover, checkpoint order, tree exclusion, save v1 & corrupt journal resilience")
		quit(0)
	else:
		printerr("WF P0 CONTRACTS FAIL: ", errors)
		quit(1)
