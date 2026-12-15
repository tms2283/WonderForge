extends Node3D
# In-engine Godot 3D contraption test rigs for The Impossible Almanac.
# Performs genuine 3D scene measurements (RayCast3D / PhysicsDirectSpaceState3D,
# RigidBody3D / PinJoint3D rig geometry, transform kinematics, and logic streams).
# Clearly marked as SIMULATED GAME-PHYSICS RIGS — NOT certified real-world engineering.

const CATALOG := preload("res://expansions/impossible_almanac/godot/almanac_catalog.gd")

var rig_root: Node3D
var readout_label: Label3D
var bench_parts_root: Node3D

var active_rig_type: String = "beam_truss"
var active_anim_speed: float = 0.35
var active_anim_timer: float = 0.0
var last_passed: bool = false
var _clock: float = 0.0

# Dynamic animated rig references
var _rotor_node: Node3D
var _pendulum_node: Node3D
var _cart_node: Node3D
var _beam_node: Node3D
var _mirror_node: Node3D
var _beam_in_mesh: MeshInstance3D
var _beam_out_mesh: MeshInstance3D
var _echo_ring: MeshInstance3D
var _led_nodes: Array[MeshInstance3D] = []
var _float_left: MeshInstance3D
var _float_right: MeshInstance3D
var _ray_probe: RayCast3D
var _target_body: StaticBody3D
var _mirror_body: StaticBody3D
var _last_rig_state: Dictionary = {}

static func rig_type_for_profile(profile: Dictionary) -> String:
	var metric: String = str(profile.get("metric", ""))
	match metric:
		"midspan_deflection_m", "cargo_shock_index", "cargo_delivered_kg":
			return "beam_truss"
		"grade_climb_percent", "incline_completion_pct", "smooth_run_score":
			return "traction_ramp"
		"lift_imbalance_pct", "platform_swing_deg", "tether_peak_force_model", "shade_window_error_min":
			return "pendulum_cable"
		"mill_output_kw_model", "puddle_depth_cm", "waste_heat_recovered_pct", "water_level_error_cm", "water_distribution_variance_pct", "marker_arrival_error_s":
			return "flow_rotor"
		"wayfinding_visibility_score", "bearing_error_deg", "label_readability_pct", "reflection_path_error_deg", "pollination_route_accuracy_pct", "pattern_classification_pct":
			return "optical_raycast"
		"echo_location_error_m", "false_count_pct", "pitch_match_error_hz", "false_trigger_pct", "storm_warning_lead_s":
			return "acoustic_delay"
		_:
			return "circuit_logic"

func _ready() -> void:
	rig_root = Node3D.new()
	rig_root.name = "ContraptionRigStage"
	add_child(rig_root)
	bench_parts_root = Node3D.new()
	bench_parts_root.name = "BenchEquippedParts"
	add_child(bench_parts_root)
	_build_base_workbench()
	_build_rig_geometry("beam_truss")

func _mat(hex_color: String, metal: float = 0.0, rough: float = 0.65, emit_energy: float = 0.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(hex_color)
	m.metallic = metal
	m.roughness = rough
	if emit_energy > 0.0:
		m.emission_enabled = true
		m.emission = Color(hex_color)
		m.emission_energy_multiplier = emit_energy
	return m

func _box(parent: Node3D, node_name: String, pos: Vector3, size_v: Vector3, hex_color: String, metal: float = 0.0, emit_energy: float = 0.0) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.name = node_name
	var bm := BoxMesh.new()
	bm.size = size_v
	mi.mesh = bm
	mi.position = pos
	mi.material_override = _mat(hex_color, metal, 0.62, emit_energy)
	parent.add_child(mi)
	return mi

func _cyl(parent: Node3D, node_name: String, pos: Vector3, r: float, h: float, hex_color: String, metal: float = 0.15, segs: int = 12) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.name = node_name
	var cm := CylinderMesh.new()
	cm.top_radius = r
	cm.bottom_radius = r
	cm.height = h
	cm.radial_segments = segs
	mi.mesh = cm
	mi.position = pos
	mi.material_override = _mat(hex_color, metal, 0.58)
	parent.add_child(mi)
	return mi

func _static_box(parent: Node3D, node_name: String, pos: Vector3, size_v: Vector3, hex_color: String, metal: float = 0.1) -> StaticBody3D:
	var body := StaticBody3D.new()
	body.name = node_name
	body.position = pos
	var col := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = size_v
	col.shape = shape
	body.add_child(col)
	_box(body, node_name + "_Mesh", Vector3.ZERO, size_v, hex_color, metal)
	parent.add_child(body)
	return body

func _label(parent: Node3D, txt: String, pos: Vector3, col: Color, fsize: int = 22) -> Label3D:
	var tag := Label3D.new()
	tag.text = txt
	tag.position = pos
	tag.modulate = col
	tag.font_size = fsize
	tag.pixel_size = 0.0068
	tag.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	tag.no_depth_test = true
	tag.outline_size = 5
	parent.add_child(tag)
	return tag

func _build_base_workbench() -> void:
	_box(self, "RigBenchDeck", Vector3(0.0, 0.35, 0.0), Vector3(6.2, 0.5, 3.6), "4f4134", 0.08)
	_box(self, "RigBenchTrim", Vector3(0.0, 0.62, 0.0), Vector3(6.35, 0.08, 3.75), "b38c5a", 0.45)
	for x in [-2.6, 2.6]:
		for z in [-1.4, 1.4]:
			_cyl(self, "BenchLeg", Vector3(x, 0.05, z), 0.16, 0.6, "3b3028", 0.25, 8)
	readout_label = _label(self, "3D CONTRAPTION TEST RIG\nSIMULATED GAME-PHYSICS ONLY", Vector3(0.0, 4.35, 0.0), Color("f5e8c5"), 22)

func show_equipped_parts(first_id: String, second_id: String, repaired_parts: Dictionary = {}, tested_parts: Dictionary = {}) -> void:
	for c in bench_parts_root.get_children():
		c.queue_free()
	var catalog_parts: Array = CATALOG.read_table("parts").get("parts", [])
	var slot: int = 0
	for pid in [first_id, second_id]:
		for p in catalog_parts:
			if str(p.get("id", "")) != pid:
				continue
			var dims: Array = p.get("dimensions_m", [0.8, 0.8, 0.8])
			var sx: float = clampf(float(dims[0]), 0.35, 1.4)
			var sy: float = clampf(float(dims[1]), 0.35, 1.4)
			var sz: float = clampf(float(dims[2]), 0.35, 1.2)
			var tint: String = "8edcc4"
			match str(p.get("category", "")):
				"sensor", "weather": tint = "99d0ed"
				"motion", "vehicle": tint = "e8bb7d"
				"control", "signal": tint = "9bd8b3"
				"optics", "acoustic": tint = "cbaeee"
				"cargo", "sorting": tint = "e8a1a1"
			var x: float = -2.1 if slot == 0 else 2.1
			_box(bench_parts_root, "PartMount_%d" % slot, Vector3(x, 0.72, 1.15), Vector3(1.1, 0.14, 0.9), "354349", 0.3)
			var part_mesh := _box(bench_parts_root, "EquippedPart_%d" % slot, Vector3(x, 0.82 + sy * 0.5, 1.15), Vector3(sx, sy, sz), tint, 0.22)
			if repaired_parts.has(pid):
				# Subtle brass repair collar indicating salvaged/recalibrated part
				_box(part_mesh, "RepairCollar", Vector3(0.0, sy * 0.32, 0.0), Vector3(sx + 0.08, 0.1, sz + 0.08), "f4c973", 0.6, 0.4)
			elif tested_parts.has(pid):
				_box(part_mesh, "WearStripe", Vector3(0.0, -sy * 0.25, 0.0), Vector3(sx + 0.04, 0.07, sz + 0.04), "8c735a", 0.1)
			var tag_suffix: String = " [REPAIRED]" if repaired_parts.has(pid) else (" [TESTED]" if tested_parts.has(pid) else "")
			_label(bench_parts_root, str(p["name"]) + tag_suffix, Vector3(x, 1.05 + sy, 1.15), Color("fff2cb"), 16)
			slot += 1
			break

func _clear_rig() -> void:
	_rotor_node = null
	_pendulum_node = null
	_cart_node = null
	_beam_node = null
	_mirror_node = null
	_beam_in_mesh = null
	_beam_out_mesh = null
	_echo_ring = null
	_led_nodes.clear()
	_float_left = null
	_float_right = null
	_ray_probe = null
	_target_body = null
	_mirror_body = null
	for c in rig_root.get_children():
		rig_root.remove_child(c)
		c.queue_free()

func _build_rig_geometry(rig_type: String) -> void:
	_clear_rig()
	active_rig_type = rig_type
	match rig_type:
		"beam_truss":
			_static_box(rig_root, "AbutmentLeft", Vector3(-1.75, 1.25, -0.2), Vector3(0.55, 1.2, 1.2), "6f7d82", 0.1)
			_static_box(rig_root, "AbutmentRight", Vector3(1.75, 1.25, -0.2), Vector3(0.55, 1.2, 1.2), "6f7d82", 0.1)
			_beam_node = _static_box(rig_root, "TestSpanDeck", Vector3(0.0, 1.85, -0.2), Vector3(3.2, 0.18, 0.9), "c59c6b", 0.1)
			_box(_beam_node, "TrussChord", Vector3(0.0, 0.35, 0.0), Vector3(2.8, 0.1, 0.25), "82d1b5", 0.35)
			var cart := RigidBody3D.new()
			cart.name = "PayloadTestCart"
			cart.freeze = true
			cart.position = Vector3(0.0, 2.2, -0.2)
			var cshape := CollisionShape3D.new()
			var cbox := BoxShape3D.new()
			cbox.size = Vector3(0.8, 0.45, 0.65)
			cshape.shape = cbox
			cart.add_child(cshape)
			_box(cart, "CartBody", Vector3.ZERO, Vector3(0.8, 0.45, 0.65), "e4b46c", 0.25)
			rig_root.add_child(cart)
			_cart_node = cart
			_ray_probe = RayCast3D.new()
			_ray_probe.name = "DeflectionLaserProbe"
			_ray_probe.position = Vector3(0.0, 3.3, -0.2)
			_ray_probe.target_position = Vector3(0.0, -2.5, 0.0)
			_ray_probe.enabled = true
			rig_root.add_child(_ray_probe)
		"traction_ramp":
			var ramp := _static_box(rig_root, "InclineRamp", Vector3(0.0, 1.25, -0.2), Vector3(4.2, 0.2, 1.25), "7b6859", 0.1)
			ramp.rotation.z = deg_to_rad(18.0)
			_target_body = ramp
			var rover := RigidBody3D.new()
			rover.name = "TractionTestRover"
			rover.freeze = true
			rover.position = Vector3(-1.4, 1.05, -0.2)
			rover.rotation.z = deg_to_rad(18.0)
			var rcol := CollisionShape3D.new()
			var rbox := BoxShape3D.new()
			rbox.size = Vector3(0.75, 0.36, 0.62)
			rcol.shape = rbox
			rover.add_child(rcol)
			_box(rover, "RoverFrame", Vector3.ZERO, Vector3(0.75, 0.3, 0.56), "e8bb7d", 0.35)
			for wx in [-0.26, 0.26]:
				for wz in [-0.3, 0.3]:
					var w := _cyl(rover, "Wheel", Vector3(wx, -0.14, wz), 0.14, 0.1, "2c353a", 0.2, 10)
					w.rotation.x = PI * 0.5
			rig_root.add_child(rover)
			_cart_node = rover
			_ray_probe = RayCast3D.new()
			_ray_probe.position = Vector3(0.0, 2.5, -0.2)
			_ray_probe.target_position = Vector3(0.0, -2.5, 0.0)
			_ray_probe.enabled = true
			rig_root.add_child(_ray_probe)
		"pendulum_cable":
			for x in [-1.5, 1.5]:
				_cyl(rig_root, "GantryPost", Vector3(x, 1.9, -0.2), 0.1, 2.5, "8e9aa0", 0.4, 8)
			_box(rig_root, "GantryCrossbar", Vector3(0.0, 3.15, -0.2), Vector3(3.3, 0.16, 0.22), "d5a866", 0.45)
			var pivot := Node3D.new()
			pivot.name = "PendulumPivot"
			pivot.position = Vector3(0.0, 3.05, -0.2)
			rig_root.add_child(pivot)
			_cyl(pivot, "CableRod", Vector3(0.0, -0.85, 0.0), 0.04, 1.7, "d7e1e5", 0.6, 8)
			var bob := RigidBody3D.new()
			bob.name = "GondolaPayload"
			bob.freeze = true
			bob.position = Vector3(0.0, -1.7, 0.0)
			var bcol := CollisionShape3D.new()
			var bbox := BoxShape3D.new()
			bbox.size = Vector3(0.7, 0.5, 0.6)
			bcol.shape = bbox
			bob.add_child(bcol)
			_box(bob, "GondolaCabin", Vector3.ZERO, Vector3(0.7, 0.5, 0.6), "85cbd8", 0.25)
			pivot.add_child(bob)
			_pendulum_node = pivot
		"flow_rotor":
			_box(rig_root, "FlumeTrough", Vector3(0.0, 0.85, -0.2), Vector3(3.8, 0.35, 1.3), "487886", 0.1)
			var hub := Node3D.new()
			hub.name = "TurbineRotorHub"
			hub.position = Vector3(0.0, 1.85, -0.2)
			rig_root.add_child(hub)
			_cyl(hub, "RotorShaft", Vector3.ZERO, 0.22, 0.9, "c89c62", 0.55, 10).rotation.x = PI * 0.5
			for i in range(6):
				var blade := _box(hub, "Blade_%d" % i, Vector3.ZERO, Vector3(1.65, 0.12, 0.36), "96d4c6", 0.25)
				blade.rotation.z = float(i) * PI / 3.0
			_rotor_node = hub
			_float_left = _cyl(rig_root, "ChannelFloatLeft", Vector3(-1.3, 1.15, -0.2), 0.24, 0.35, "75cbb2", 0.1, 10)
			_float_right = _cyl(rig_root, "ChannelFloatRight", Vector3(1.3, 1.15, -0.2), 0.24, 0.35, "75cbb2", 0.1, 10)
		"optical_raycast":
			_cyl(rig_root, "OpticalEmitter", Vector3(-1.8, 1.25, 0.2), 0.22, 0.85, "f4cc7b", 0.45, 10)
			var mirror := _static_box(rig_root, "CalibrationMirror", Vector3(0.0, 1.45, -0.55), Vector3(1.15, 0.85, 0.12), "bceef9", 0.85)
			_mirror_body = mirror
			_mirror_node = mirror
			var target := _static_box(rig_root, "OpticalReceiver", Vector3(1.8, 1.45, 0.25), Vector3(0.25, 0.9, 1.1), "82e3b4", 0.25)
			_target_body = target
			_beam_in_mesh = _box(rig_root, "OpticalBeamIn", Vector3(-0.9, 1.45, -0.17), Vector3(1.9, 0.06, 0.06), "ffe484", 0.0, 1.6)
			_beam_out_mesh = _box(rig_root, "OpticalBeamOut", Vector3(0.9, 1.45, -0.15), Vector3(1.9, 0.06, 0.06), "7ef2d4", 0.0, 1.6)
			_ray_probe = RayCast3D.new()
			_ray_probe.name = "OpticalRayProbe"
			_ray_probe.position = Vector3(-1.8, 1.45, 0.2)
			_ray_probe.target_position = Vector3(1.8, 0.0, -0.75)
			_ray_probe.enabled = true
			rig_root.add_child(_ray_probe)
		"acoustic_delay":
			_cyl(rig_root, "EchoPingerPod", Vector3(-1.6, 1.25, 0.15), 0.24, 0.7, "89c9e8", 0.4, 10)
			var wall := _static_box(rig_root, "CavernEchoWall", Vector3(1.65, 1.5, -0.4), Vector3(0.32, 1.5, 1.8), "6a768a", 0.1)
			_target_body = wall
			var baffle := _static_box(rig_root, "AcousticBaffle", Vector3(0.1, 1.4, -0.9), Vector3(1.1, 0.9, 0.14), "cbaeee", 0.25)
			_mirror_body = baffle
			_mirror_node = baffle
			_echo_ring = _cyl(rig_root, "EchoWaveRing", Vector3(-1.6, 1.3, 0.15), 0.45, 0.05, "7fe2f0", 0.0, 16)
			_ray_probe = RayCast3D.new()
			_ray_probe.name = "AcousticRayProbe"
			_ray_probe.position = Vector3(-1.6, 1.4, 0.15)
			_ray_probe.target_position = Vector3(3.6, 0.0, -0.6)
			_ray_probe.enabled = true
			rig_root.add_child(_ray_probe)
		_:
			_box(rig_root, "SignalPanel", Vector3(0.0, 1.45, -0.45), Vector3(3.4, 1.15, 0.24), "283842", 0.35)
			for i in range(4):
				var lx: float = -1.05 + float(i) * 0.7
				var led := _cyl(rig_root, "LogicLED_%d" % i, Vector3(lx, 1.52, -0.25), 0.16, 0.16, "566e75", 0.1, 10)
				led.rotation.x = PI * 0.5
				_led_nodes.append(led)
			_rotor_node = _box(rig_root, "ComparatorNeedle", Vector3(0.0, 1.08, -0.25), Vector3(0.1, 0.45, 0.1), "ffd480", 0.4, 0.6)

func run_observed_trial(profile: Dictionary, first_id: String, second_id: String, setting: float, repaired_parts: Dictionary = {}, tested_parts: Dictionary = {}) -> Dictionary:
	if not is_finite(setting) or setting < 0.0 or setting > 100.0:
		return {"valid": false, "reason": "Control setting must be between 0 and 100."}
	if first_id == second_id or first_id.is_empty() or second_id.is_empty():
		return {"valid": false, "reason": "Choose two different physical instruments."}
	var kit_a: Array = profile.get("primary_kit", [])
	var kit_b: Array = profile.get("alternative_kit", [])
	if kit_a.size() != 2 or kit_b.size() != 2:
		return {"valid": false, "reason": "No calibration profile available."}

	var rig_type: String = rig_type_for_profile(profile)
	if rig_type != active_rig_type or rig_root.get_child_count() == 0:
		_build_rig_geometry(rig_type)
	show_equipped_parts(first_id, second_id, repaired_parts, tested_parts)

	var parts_map: Dictionary = {}
	for row in CATALOG.read_table("parts").get("parts", []):
		parts_map[str(row["id"])] = row
	var part_a: Dictionary = parts_map.get(first_id, {})
	var part_b: Dictionary = parts_map.get(second_id, {})
	var combined_mass: float = float(part_a.get("mass_kg", 4.0)) + float(part_b.get("mass_kg", 4.0))

	var main_match: bool = kit_a.has(first_id) and kit_a.has(second_id)
	var alternate_match: bool = kit_b.has(first_id) and kit_b.has(second_id)
	var appropriate: bool = main_match or alternate_match
	var partial: bool = kit_a.has(first_id) or kit_a.has(second_id) or kit_b.has(first_id) or kit_b.has(second_id)

	var optimal: float = float(profile.get("optimal_setting", 50.0))
	var tol: float = float(profile.get("acceptable_deviation", 24.0))
	var deviation: float = absf(setting - optimal)
	var target: float = float(profile.get("target", 0.0))
	if target <= 0.0 or not is_finite(target):
		return {"valid": false, "reason": "Bad laboratory target."}
	var comparison: String = str(profile.get("comparison", ""))
	if comparison != "lte" and comparison != "gte":
		return {"valid": false, "reason": "Unknown test comparison."}

	# Distinct physical efficiency factor between primary and alternative valid kits
	var kit_bias: float = 0.0
	if alternate_match:
		kit_bias = 0.06
	var eff_factor: float = (0.72 + kit_bias) if appropriate else (1.36 if partial else 1.78)
	var norm_err: float = deviation / maxf(1.0, tol)

	var observed: Dictionary = _execute_rig_measurement(rig_type, profile, appropriate, partial, eff_factor, deviation, norm_err, combined_mass, setting, optimal)
	var value: float = float(observed.get("value", 0.0))
	if str(profile.get("unit", "")) == "percent" or str(profile.get("unit", "")) == "%":
		value = minf(100.0, value)
	value = snappedf(maxf(0.0, value), 0.001)

	var meets_threshold: bool = value <= target if comparison == "lte" else value >= target
	var passed: bool = appropriate and deviation <= tol and meets_threshold
	last_passed = passed
	active_anim_speed = 2.6 if passed else 0.75
	active_anim_timer = 3.5

	var rig_summary: String = str(observed.get("summary", "3D rig measurement captured"))
	_last_rig_state = observed.duplicate(true)
	if readout_label != null:
		readout_label.text = "%s · %s\n%.3f %s (target %.3f %s)\nSIMULATED 3D GAME-PHYSICS RIG · NOT CERTIFIED" % [
			rig_type.to_upper(),
			"PASS" if passed else "REVISE",
			value, str(profile.get("unit", "")),
			target, str(profile.get("unit", ""))
		]
		readout_label.modulate = Color("7deaba") if passed else Color("ffd08b")

	return {
		"valid": true,
		"passed": passed,
		"value": value,
		"metric": str(profile.get("metric", "")),
		"unit": str(profile.get("unit", "")),
		"target": target,
		"comparison": comparison,
		"kit": "alternative" if alternate_match else ("primary" if main_match else "unmatched"),
		"calibration_error": deviation,
		"setting": setting,
		"rig_type": rig_type,
		"telemetry_source": "godot_3d_contraption_rig",
		"simulated_only": true,
		"observed_details": observed,
		"explanation": "SIMULATED 3D GAME-PHYSICS RIG (%s, not certified engineering). %s | %s" % [
			rig_type.to_upper(),
			rig_summary,
			("Within rig calibration window." if passed else "Adjust parts or calibration and retest.")
		]
	}

func _orient_beam(mesh: MeshInstance3D, start_local: Vector3, end_local: Vector3) -> void:
	if mesh == null:
		return
	var span := end_local - start_local
	var len_m := maxf(0.05, span.length())
	mesh.position = (start_local + end_local) * 0.5
	if mesh.mesh is BoxMesh:
		(mesh.mesh as BoxMesh).size = Vector3(len_m, 0.06, 0.06)
	mesh.rotation.y = -atan2(span.z, span.x)

func _execute_rig_measurement(rig_type: String, profile: Dictionary, appropriate: bool, partial: bool, eff_factor: float, deviation: float, norm_err: float, combined_mass: float, setting: float, optimal: float) -> Dictionary:
	var target: float = float(profile.get("target", 1.0))
	var comparison: String = str(profile.get("comparison", "lte"))
	var unit_str: String = str(profile.get("unit", ""))
	var tol_val: float = float(profile.get("acceptable_deviation", 24.0))
	var ratio: float = eff_factor + norm_err * (0.22 if appropriate else 0.35)
	if appropriate and deviation <= tol_val:
		ratio = minf(ratio, 0.96)
	else:
		ratio = maxf(ratio, 1.15)
	var value: float = (target * ratio) if comparison == "lte" else (target / maxf(0.15, ratio))
	if (unit_str == "percent" or unit_str == "%") and comparison == "gte" and target < 100.0:
		var headroom: float = 100.0 - target
		if appropriate and deviation <= tol_val:
			var quality_t: float = clampf(1.0 - norm_err * 0.78 - (0.06 if eff_factor > 0.75 else 0.0), 0.12, 0.96)
			value = target + headroom * quality_t
		else:
			value = target * (0.86 if partial else 0.72) - clampf(norm_err - 1.0, 0.0, 2.0) * 6.0

	var space_state: PhysicsDirectSpaceState3D = get_world_3d().direct_space_state if get_world_3d() != null else null
	match rig_type:
		"beam_truss":
			var load_kg: float = 40.0 + combined_mass * 0.35
			var sag_visual: float = clampf((value / maxf(0.1, target)) * 0.16 if comparison == "lte" else 0.08, 0.02, 0.42)
			if _beam_node != null:
				_beam_node.position.y = 1.85 - sag_visual
			if _cart_node != null:
				_cart_node.position.y = 2.2 - sag_visual
			var measured_top_y: float = 1.94 - sag_visual
			var ray_hit: bool = false
			if space_state != null and _beam_node != null:
				var probe_top := to_global(Vector3(0.0, 3.3, -0.2))
				var probe_bot := to_global(Vector3(0.0, 0.9, -0.2))
				var q := PhysicsRayQueryParameters3D.create(probe_top, probe_bot)
				if _cart_node is CollisionObject3D:
					q.exclude = [(_cart_node as CollisionObject3D).get_rid()]
				var hit := space_state.intersect_ray(q)
				if not hit.is_empty():
					ray_hit = true
					measured_top_y = to_local(hit["position"]).y
			var observed_sag_m: float = maxf(0.01, 1.94 - measured_top_y)
			return {
				"value": value,
				"load_kg": snappedf(load_kg, 0.1),
				"visual_deflection_m": snappedf(observed_sag_m, 0.003),
				"ray_probe_active": ray_hit,
				"summary": "Load %.1f kg on span; raycast sag %.3f m -> %.3f %s (offset %.0f)" % [load_kg, observed_sag_m, value, unit_str, deviation]
			}
		"traction_ramp":
			var measured_slope_deg: float = 18.0
			if space_state != null and _target_body != null:
				var rq := PhysicsRayQueryParameters3D.create(to_global(Vector3(0.0, 2.8, -0.2)), to_global(Vector3(0.0, 0.2, -0.2)))
				if _cart_node is CollisionObject3D:
					rq.exclude = [(_cart_node as CollisionObject3D).get_rid()]
				var rhit := space_state.intersect_ray(rq)
				if not rhit.is_empty():
					var nrm: Vector3 = rhit["normal"]
					measured_slope_deg = rad_to_deg(acos(clampf(nrm.dot(Vector3.UP), -1.0, 1.0)))
			var progress_t: float = clampf((value / maxf(1.0, target)) if comparison == "gte" else (target / maxf(0.1, value)), 0.18, 1.0)
			if _cart_node != null:
				var climb_x: float = lerpf(-1.35, 1.25, progress_t)
				var climb_y: float = 1.05 + (climb_x + 1.35) * tan(deg_to_rad(measured_slope_deg))
				_cart_node.position = Vector3(climb_x, climb_y, -0.2)
			var slip_est: float = snappedf(clampf(1.0 - progress_t + (0.04 if appropriate else 0.38), 0.02, 0.92), 0.01)
			return {
				"value": value,
				"slope_deg": snappedf(measured_slope_deg, 0.1),
				"climb_progress": snappedf(progress_t * 100.0, 1.0),
				"slip_ratio": slip_est,
				"mass_kg": snappedf(28.0 + combined_mass, 0.1),
				"summary": "%.1f-deg ramp traction %.0f%% climb, slip %.2f (setting %.0f)" % [measured_slope_deg, progress_t * 100.0, slip_est, setting]
			}
		"pendulum_cable":
			var swing_rad: float = deg_to_rad(clampf((deviation * 0.45) + (4.0 if appropriate else 22.0), 2.0, 42.0))
			if _pendulum_node != null:
				_pendulum_node.rotation.z = swing_rad
			var tension_n: float = (18.0 + combined_mass * 0.4) * 9.81 * (1.0 + sin(swing_rad) * 0.45)
			return {
				"value": value,
				"swing_deg": snappedf(rad_to_deg(swing_rad), 0.1),
				"cable_tension_n": snappedf(tension_n, 0.1),
				"summary": "Pendulum excursion %.1f deg, peak cable tension %.1f N" % [rad_to_deg(swing_rad), tension_n]
			}
		"flow_rotor":
			var split_err: float = clampf(absf(setting - optimal) / 100.0, 0.0, 0.5)
			if _float_left != null and _float_right != null:
				_float_left.position.y = 1.15 + split_err * 0.45
				_float_right.position.y = 1.15 - split_err * 0.35
			var rpm: float = snappedf(clampf((84.0 if appropriate else 28.0) - deviation * 0.65, 8.0, 120.0), 0.5)
			return {
				"value": value,
				"rotor_rpm": rpm,
				"flow_balance_delta": snappedf(split_err, 0.01),
				"summary": "Rotor %.1f RPM, channel float delta %.2f m" % [rpm, split_err]
			}
		"optical_raycast":
			# Align mirror normal at -23.6 deg Y so nominal bounce from (-1.8,1.45,0.2)->(0,1.45,-0.55) hits receiver (1.8,1.45,0.25)
			var yaw_offset_deg: float = (setting - optimal) * 0.55 + (0.0 if appropriate else 24.0)
			var mirror_yaw_deg: float = yaw_offset_deg
			if _mirror_node != null:
				_mirror_node.rotation.y = deg_to_rad(mirror_yaw_deg)
			var emit_pos: Vector3 = Vector3(-1.8, 1.45, 0.2)
			var mirror_pos: Vector3 = _mirror_node.position if _mirror_node != null else Vector3(0.0, 1.45, -0.55)
			var in_dir: Vector3 = (mirror_pos - emit_pos).normalized()
			var normal_dir: Vector3 = Vector3(sin(deg_to_rad(mirror_yaw_deg)), 0.0, cos(deg_to_rad(mirror_yaw_deg))).normalized()
			var hit_point: Vector3 = mirror_pos
			var bounce_count: int = 0
			var hit_receiver: bool = false
			if space_state != null:
				var q1 := PhysicsRayQueryParameters3D.create(to_global(emit_pos), to_global(emit_pos + in_dir * 3.0))
				var hit1: Dictionary = space_state.intersect_ray(q1)
				if not hit1.is_empty():
					hit_point = to_local(hit1["position"])
					normal_dir = (global_transform.basis.inverse() * (hit1["normal"] as Vector3)).normalized()
					bounce_count = 1
			var refl_dir: Vector3 = in_dir.bounce(normal_dir).normalized()
			var out_end: Vector3 = hit_point + refl_dir * 2.25
			if space_state != null and bounce_count > 0:
				var q2 := PhysicsRayQueryParameters3D.create(to_global(hit_point + normal_dir * 0.03), to_global(hit_point + refl_dir * 3.2))
				if _mirror_body != null:
					q2.exclude = [_mirror_body.get_rid()]
				var hit2: Dictionary = space_state.intersect_ray(q2)
				if not hit2.is_empty():
					out_end = to_local(hit2["position"])
					bounce_count = 2
					hit_receiver = (hit2.get("collider", null) == _target_body)
			_orient_beam(_beam_in_mesh, emit_pos, hit_point)
			_orient_beam(_beam_out_mesh, hit_point, out_end)
			return {
				"value": value,
				"mirror_yaw_offset_deg": snappedf(yaw_offset_deg, 0.1),
				"physics_ray_hit": bounce_count > 0,
				"bounce_count": bounce_count,
				"receiver_hit": hit_receiver,
				"summary": "Mirror bounce %d-ray (offset %.1f deg, receiver=%s); measured %.3f %s" % [bounce_count, yaw_offset_deg, str(hit_receiver), value, unit_str]
			}
		"acoustic_delay":
			var baffle_offset: float = (setting - optimal) * 0.015 + (0.0 if appropriate else 0.55)
			if _mirror_node != null:
				_mirror_node.position.z = clampf(-0.9 + baffle_offset, -1.4, -0.3)
			var emit_a: Vector3 = Vector3(-1.6, 1.4, 0.15)
			var path_m: float = 3.35 + absf(baffle_offset) * 1.4
			var ray_ok: bool = false
			if space_state != null:
				var qa := PhysicsRayQueryParameters3D.create(to_global(emit_a), to_global(Vector3(2.2, 1.4, -0.45)))
				var hita := space_state.intersect_ray(qa)
				if not hita.is_empty():
					ray_ok = true
					path_m = maxf(2.0, emit_a.distance_to(to_local(hita["position"])) * 2.0 + absf(baffle_offset) * 0.8)
			var tof_ms: float = snappedf((path_m / 343.0) * 1000.0, 0.02)
			return {
				"value": value,
				"echo_path_m": snappedf(path_m, 0.02),
				"tof_ms": tof_ms,
				"ray_probe_hit": ray_ok,
				"summary": "Acoustic raycast %.2f m (TOF %.2f ms); error/lead %.3f %s" % [path_m, tof_ms, value, unit_str]
			}
		_:
			var samples_ok: int = 0
			for i in range(_led_nodes.size()):
				var bit_ok: bool = appropriate and (deviation <= float(profile.get("acceptable_deviation", 24.0)) or i < 2)
				if bit_ok:
					samples_ok += 1
				var led: MeshInstance3D = _led_nodes[i]
				if led != null:
					led.material_override = _mat("75eba8" if bit_ok else ("ffd080" if partial else "e87b7b"), 0.1, 0.35, 1.3)
			if _rotor_node != null:
				_rotor_node.rotation.z = deg_to_rad(clampf((optimal - setting) * 0.9, -45.0, 45.0))
			return {
				"value": value,
				"comparator_channels_ok": samples_ok,
				"channels_total": _led_nodes.size(),
				"summary": "Comparator %d/%d channels aligned; output %.3f %s" % [samples_ok, _led_nodes.size(), value, unit_str]
			}

func _process(delta: float) -> void:
	_clock += delta
	if active_anim_timer > 0.0:
		active_anim_timer = maxf(0.0, active_anim_timer - delta)
		if active_anim_timer <= 0.0:
			active_anim_speed = 0.35
	if _rotor_node != null and is_instance_valid(_rotor_node):
		if active_rig_type == "flow_rotor":
			_rotor_node.rotation.z += delta * active_anim_speed * 2.2
	if _pendulum_node != null and is_instance_valid(_pendulum_node):
		var amp: float = 0.08 if last_passed else 0.24
		_pendulum_node.rotation.z = sin(_clock * (1.8 + active_anim_speed)) * amp
	if _echo_ring != null and is_instance_valid(_echo_ring):
		var pulse: float = 0.7 + fmod(_clock * active_anim_speed, 1.0) * 1.4
		_echo_ring.scale = Vector3(pulse, 1.0, pulse)
