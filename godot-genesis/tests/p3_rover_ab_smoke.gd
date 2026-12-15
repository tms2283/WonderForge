extends SceneTree

# Gate P3 automated controlled A/B vehicle physics & continuous 6-gate circuit test.
# Run: godot --headless --path . --script res://tests/p3_rover_ab_smoke.gd

const MAIN_SCENE := preload("res://scenes/Main.tscn")
const MODEL := preload("res://scripts/rover_blueprint.gd")
const ROVER := preload("res://scripts/vehicle.gd")
const COURSE := preload("res://scripts/trial_course.gd")
const INPUTS := preload("res://scripts/input_actions.gd")

var errors: Array[String] = []

func _initialize() -> void:
	call_deferred("_run")

func _check(ok: bool, msg: String) -> void:
	if not ok:
		errors.append(msg)
		push_error("WF P3 ROVER TEST FAIL: " + msg)

func _wait_physics(n: int) -> void:
	for _i in range(n):
		await physics_frame

func _make_flat_arena() -> Node3D:
	var root_n := Node3D.new()
	var body := StaticBody3D.new()
	body.name = "TrialArenaFloor"
	var col := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(260.0, 2.0, 420.0)
	col.shape = box
	col.position = Vector3(0.0, -1.0, 0.0)
	body.add_child(col)
	root_n.add_child(body)
	return root_n

func _drive_straight(rover: GenesisRover, cfg: Dictionary, frames: int, throttle: float = 1.0) -> Dictionary:
	rover.apply_build(cfg)
	rover.use_external_input = true
	rover.external_throttle = throttle
	rover.external_steer = 0.0
	rover.external_brake = false
	rover.reset_trial(Vector3(0.0, 0.55, 0.0), Vector3(0.0, 0.55, 40.0))
	await _wait_physics(15)
	rover.distance_m = 0.0
	rover.peak_speed_kmh = 0.0
	rover.restore_charge()
	var start_z := rover.global_position.z
	var start_charge := rover.battery_remaining
	for _i in range(frames):
		await physics_frame
	var tel := rover.get_telemetry()
	return {
		"dz": rover.global_position.z - start_z,
		"peak_kmh": float(tel["peak_speed_kmh"]),
		"end_kmh": float(tel["speed_kmh"]),
		"drain": start_charge - rover.battery_remaining,
		"charge_left": rover.battery_remaining,
		"comp": float(tel["suspension_compression_m"]),
		"slip": float(tel["wheel_slip"]),
		"contact": int(tel["wheel_contact"]),
	}

func _run() -> void:
	INPUTS.install()

	# Part A: Controlled A/B single-variable physics harness on flat arena
	var arena := _make_flat_arena()
	root.add_child(arena)
	var rover := ROVER.new()
	arena.add_child(rover)
	await _wait_physics(5)

	# 1. Motor A/B: economy vs torque
	var cfg_eco := MODEL.DEFAULT.duplicate(true)
	cfg_eco["motor"] = "economy"
	var cfg_trq := MODEL.DEFAULT.duplicate(true)
	cfg_trq["motor"] = "torque"
	var res_eco := await _drive_straight(rover, cfg_eco, 110)
	var res_trq := await _drive_straight(rover, cfg_trq, 110)
	_check(res_trq["dz"] > res_eco["dz"] + 2.0, "Torque motor out-accelerates economy (trq=%.2fm vs eco=%.2fm)" % [res_trq["dz"], res_eco["dz"]])
	_check(res_trq["drain"] > res_eco["drain"], "Torque motor consumes more charge than economy (%.2f vs %.2f)" % [res_trq["drain"], res_eco["drain"]])

	# 2. Gearbox A/B: climb vs speed (top speed over longer run)
	var cfg_climb := MODEL.DEFAULT.duplicate(true)
	cfg_climb["gearbox"] = "climb"
	var cfg_speed := MODEL.DEFAULT.duplicate(true)
	cfg_speed["gearbox"] = "speed"
	var res_climb_short := await _drive_straight(rover, cfg_climb, 45)
	var res_speed_short := await _drive_straight(rover, cfg_speed, 45)
	var res_climb_long := await _drive_straight(rover, cfg_climb, 480)
	var res_speed_long := await _drive_straight(rover, cfg_speed, 480)
	_check(res_climb_short["dz"] > res_speed_short["dz"], "Climb gearing launches harder early (%.2fm vs %.2fm)" % [res_climb_short["dz"], res_speed_short["dz"]])
	_check(res_speed_long["peak_kmh"] > res_climb_long["peak_kmh"] + 15.0, "Speed gearing reaches higher top speed (%.1f vs %.1f km/h)" % [res_speed_long["peak_kmh"], res_climb_long["peak_kmh"]])

	# 3. Frame A/B: racer vs utility
	var cfg_racer := MODEL.DEFAULT.duplicate(true)
	cfg_racer["frame"] = "racer"
	var cfg_util := MODEL.DEFAULT.duplicate(true)
	cfg_util["frame"] = "utility"
	var res_racer := await _drive_straight(rover, cfg_racer, 90)
	var res_util := await _drive_straight(rover, cfg_util, 90)
	_check(res_racer["dz"] > res_util["dz"] + 1.5, "Lighter racer frame accelerates faster than utility (%.2fm vs %.2fm)" % [res_racer["dz"], res_util["dz"]])

	# 4. Battery A/B: light vs extended
	var cfg_bat_l := MODEL.DEFAULT.duplicate(true)
	cfg_bat_l["battery"] = "light"
	var cfg_bat_e := MODEL.DEFAULT.duplicate(true)
	cfg_bat_e["battery"] = "extended"
	var res_bat_l := await _drive_straight(rover, cfg_bat_l, 90)
	var res_bat_e := await _drive_straight(rover, cfg_bat_e, 90)
	_check(res_bat_e["charge_left"] > res_bat_l["charge_left"] + 200.0, "Extended battery retains far more energy (%.1f vs %.1f)" % [res_bat_e["charge_left"], res_bat_l["charge_left"]])
	_check(res_bat_l["dz"] > res_bat_e["dz"], "Lighter battery gives slight acceleration edge (%.2fm vs %.2fm)" % [res_bat_l["dz"], res_bat_e["dz"]])

	# 5. Suspension A/B: comfort vs sport static sag
	var cfg_comf := MODEL.DEFAULT.duplicate(true)
	cfg_comf["suspension"] = "comfort"
	var cfg_sport := MODEL.DEFAULT.duplicate(true)
	cfg_sport["suspension"] = "sport"
	var res_comf := await _drive_straight(rover, cfg_comf, 40, 0.0)
	var res_sport := await _drive_straight(rover, cfg_sport, 40, 0.0)
	_check(res_comf["comp"] > res_sport["comp"] + 0.04, "Comfort suspension compresses deeper than sport (%.3fm vs %.3fm)" % [res_comf["comp"], res_sport["comp"]])

	# 6. Tire A/B on 16-degree inclined ramp: road vs mud traction/climb
	var ramp_body := StaticBody3D.new()
	ramp_body.name = "ValleySlopeRamp"
	var ramp_col := CollisionShape3D.new()
	var ramp_box := BoxShape3D.new()
	ramp_box.size = Vector3(14.0, 1.0, 50.0)
	ramp_col.shape = ramp_box
	ramp_body.add_child(ramp_col)
	ramp_body.position = Vector3(50.0, 5.2, 22.0)
	ramp_body.rotation.x = -deg_to_rad(15.0) # rises toward +Z
	arena.add_child(ramp_body)
	await _wait_physics(3)

	var cfg_road := MODEL.DEFAULT.duplicate(true)
	cfg_road["motor"] = "torque"
	cfg_road["gearbox"] = "climb"
	cfg_road["tire"] = "road"
	var cfg_mud := cfg_road.duplicate(true)
	cfg_mud["tire"] = "mud"

	var climb_results := {}
	for key in [["road", cfg_road], ["mud", cfg_mud]]:
		rover.apply_build(key[1])
		rover.use_external_input = true
		rover.external_throttle = 1.0
		rover.external_steer = 0.0
		rover.external_brake = false
		rover.reset_trial(Vector3(50.0, 0.9, 4.0), Vector3(50.0, 0.9, 40.0))
		await _wait_physics(15)
		var max_slip := 0.0
		for _f in range(130):
			await physics_frame
			max_slip = maxf(max_slip, float(rover.get_telemetry()["wheel_slip"]))
		climb_results[key[0]] = {"z": rover.global_position.z, "y": rover.global_position.y, "max_slip": max_slip}
	_check(climb_results["mud"]["z"] > climb_results["road"]["z"] + 0.4 or climb_results["road"]["max_slip"] > climb_results["mud"]["max_slip"] + 3.0,
		"Mud tires outperform road tires on slope (mud=%s vs road=%s)" % [str(climb_results["mud"]), str(climb_results["road"])])

	# 7. Reverse braking/torque when moving forward faster than reverse speed cap (climb gearbox)
	rover.apply_build(cfg_climb)
	rover.use_external_input = true
	rover.external_throttle = 1.0
	rover.external_steer = 0.0
	rover.external_brake = false
	rover.reset_trial(Vector3(0.0, 0.55, 0.0), Vector3(0.0, 0.55, 40.0))
	await _wait_physics(120)
	var pre_rev_speed := rover.linear_velocity.z
	rover.external_throttle = -0.55
	await _wait_physics(12)
	var rev_drive_n := float(rover.get_telemetry()["drive_force_n"])
	_check(pre_rev_speed > 8.0 and rev_drive_n < -1500.0, "Reverse throttle produces strong opposing force even above reverse speed cap (fwd=%.2f m/s, drive_n=%.1f)" % [pre_rev_speed, rev_drive_n])

	# 8. Force vector overlay toggle & rollover recovery
	rover.set_force_overlay(true)
	await _wait_physics(2)
	_check(rover.debug_root.visible and rover.force_overlay_enabled, "Force vector overlay toggles on")
	rover.rotation = Vector3(0.0, 0.0, PI)
	await _wait_physics(120)
	_check(rover.global_transform.basis.y.y > 0.75, "Rollover auto-recovery restores upright chassis")

	arena.queue_free()
	await _wait_physics(3)

	# Part B: Continuous 6-gate autonomous proving grounds completion on real FoundersValley
	var game := MAIN_SCENE.instantiate()
	root.add_child(game)
	await _wait_physics(6)
	game.hud.toggle_help()
	var trial_cfg := MODEL.DEFAULT.duplicate(true)
	trial_cfg["motor"] = "torque"
	trial_cfg["tire"] = "mud"
	game._on_garage_trial(trial_cfg, "Automated 6-gate terrain benchmark")
	var r: GenesisRover = game.rover
	r.use_external_input = true

	var max_frames := 2400 # up to 40s sim time at 60Hz
	for _step in range(max_frames):
		if not game.proving_grounds.active:
			break
		var next_idx: int = mini(game.proving_grounds.next_gate, COURSE.GATE_COORDS.size() - 1)
		var g2: Vector2 = COURSE.GATE_COORDS[next_idx]
		var target_dir := Vector3(g2.x - r.global_position.x, 0.0, g2.y - r.global_position.z).normalized()
		var fwd := Vector3(r.global_transform.basis.z.x, 0.0, r.global_transform.basis.z.z).normalized()
		var cross_y := fwd.cross(target_dir).y
		var dot_f := fwd.dot(target_dir)
		var steer_cmd := clampf(cross_y * 2.2, -1.0, 1.0)
		if dot_f < 0.0:
			steer_cmd = 1.0 if cross_y >= 0.0 else -1.0
		var speed_kmh: float = float(r.get_telemetry()["speed_kmh"])
		r.external_steer = steer_cmd
		r.external_throttle = 0.55 if (absf(steer_cmd) > 0.55 and speed_kmh > 26.0) else 0.95
		r.external_brake = false
		await physics_frame

	r.use_external_input = false
	_check(not game.proving_grounds.active and game.proving_grounds.records >= 1, "Autonomous rover completed all 6 gates on real FoundersValley (next_gate=%d, records=%d)" % [game.proving_grounds.next_gate, game.proving_grounds.records])
	_check(not game.last_trial.is_empty() and float(game.last_trial.get("time_s", 0.0)) > 1.0, "Trial completion persisted finite time to last_trial/journal")
	print("P3 6-GATE BENCHMARK RESULT:", game.last_trial)

	game.queue_free()
	await _wait_physics(3)

	if errors.is_empty():
		print("WF P3 ROVER A/B PASS: all 6 blueprint variables verified, slope slip, rollover recovery, force vectors, and continuous 6-gate FoundersValley completion")
		quit(0)
	else:
		printerr("WF P3 ROVER A/B FAIL: ", errors)
		quit(1)
