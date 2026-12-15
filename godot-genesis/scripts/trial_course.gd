extends Node3D
class_name GenesisTrialCourse

signal gate_cleared(index: int, count: int)
signal run_completed(result: Dictionary)
signal run_failed(reason: String)

const GATE_COORDS: Array[Vector2] = [
	Vector2(21, 62), Vector2(42, 70), Vector2(63, 57),
	Vector2(57, 39), Vector2(35, 32), Vector2(21, 46)
]
const LIMIT_SECONDS := 240.0
var terrain: GenesisLandscape
var active: bool = false
var elapsed: float = 0
var next_gate: int = 0
var gate_visuals: Array[Node3D] = []
var records: int = 0
var hypothesis: String = ""
var chosen_blueprint: Dictionary = {}
var best_time_s: float = -1.0
var guide: Label3D

func _ready() -> void:
	name = "FoundersProvingGrounds_01"
	var track_mat := StandardMaterial3D.new()
	track_mat.albedo_color = Color("d8c39b")
	track_mat.roughness = 0.85
	for i in range(GATE_COORDS.size()):
		var v := GATE_COORDS[i]
		var gate := Node3D.new()
		gate.name = "CourseGate_%02d" % (i + 1)
		gate.position = Vector3(v.x, _terrain_height(v.x, v.y), v.y)
		# Orient gate toward next checkpoint
		var next_v := GATE_COORDS[(i + 1) % GATE_COORDS.size()]
		gate.rotation.y = atan2(next_v.x - v.x, next_v.y - v.y)
		add_child(gate)
		gate_visuals.append(gate)
		_make_gate(gate, i)
		_make_surface_track(v, next_v, track_mat)
	_build_jump_ramp()
	guide = Label3D.new()
	guide.name = "TrialStart3DMarker"
	guide.text = "PROVING GROUNDS\n[G] TUNE ROVER  ·  [E] DRIVE"
	guide.font_size = 28
	guide.pixel_size = 0.0065
	guide.outline_size = 6
	guide.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	guide.position = Vector3(21, _terrain_height(21, 46) + 3.8, 46)
	add_child(guide)
	_update_markers()

func _terrain_height(x: float, z: float) -> float:
	return terrain.height_at(x, z) if is_instance_valid(terrain) else 0.0

func _make_gate(gate: Node3D, index: int) -> void:
	var is_start := index == 0
	var is_finish := index == GATE_COORDS.size() - 1
	var stone_mat := StandardMaterial3D.new()
	stone_mat.albedo_color = Color("7b7466")
	stone_mat.roughness = 0.88
	var trim_mat := StandardMaterial3D.new()
	trim_mat.albedo_color = Color("5cc9b6") if is_start else (Color("d8a354") if is_finish else Color("cf9858"))
	trim_mat.metallic = 0.45
	trim_mat.roughness = 0.36
	var beacon_mat := StandardMaterial3D.new()
	beacon_mat.albedo_color = Color("8ef5d4") if is_start else Color("f3cb85")
	beacon_mat.emission_enabled = true
	beacon_mat.emission = beacon_mat.albedo_color
	beacon_mat.emission_energy_multiplier = 1.05

	var post_h := 7.0 if is_finish else 4.7
	var crown_y := 7.25 if is_finish else 4.95
	var lamp_y := crown_y + 0.32

	for s in [-1, 1]:
		var sx := float(s) * 4.5
		# Stepped stone plinth
		var plinth := MeshInstance3D.new()
		var pb := BoxMesh.new()
		pb.size = Vector3(0.95, 0.7, 0.95)
		plinth.mesh = pb
		plinth.material_override = stone_mat
		plinth.position = Vector3(sx, 0.35, 0)
		gate.add_child(plinth)

		var post_mesh := CylinderMesh.new()
		post_mesh.height = post_h
		post_mesh.top_radius = 0.15
		post_mesh.bottom_radius = 0.21
		post_mesh.radial_segments = 12
		var post := MeshInstance3D.new()
		post.name = "GatePillar"
		post.mesh = post_mesh
		post.material_override = trim_mat
		post.position = Vector3(sx, 0.45 + post_h * 0.5, 0)
		gate.add_child(post)

		var cap := SphereMesh.new()
		cap.radius = 0.30
		cap.height = 0.60
		var sphere := MeshInstance3D.new()
		sphere.name = "GateLamp_%d" % s
		sphere.mesh = cap
		sphere.material_override = beacon_mat
		sphere.position = Vector3(sx, lamp_y, 0)
		gate.add_child(sphere)

	var crown_mesh := BoxMesh.new()
	crown_mesh.size = Vector3(9.6, 0.30, 0.38)
	var crown := MeshInstance3D.new()
	crown.name = "GateArch"
	crown.mesh = crown_mesh
	crown.material_override = trim_mat
	crown.position.y = crown_y
	gate.add_child(crown)

	# Dark slate crown nameplate inset on beam (hidden whenever gate label is suppressed)
	var plaque_mat := StandardMaterial3D.new()
	plaque_mat.albedo_color = Color("1b2c38")
	plaque_mat.roughness = 0.65
	var plaque := MeshInstance3D.new()
	plaque.name = "GatePlaque"
	var pm := BoxMesh.new()
	pm.size = Vector3(2.4, 0.36, 0.44)
	plaque.mesh = pm
	plaque.material_override = plaque_mat
	plaque.position = Vector3(0, crown_y, 0)
	gate.add_child(plaque)

	var indicator := Label3D.new()
	indicator.name = "GateNumber"
	indicator.text = "GATE %d / %d" % [index + 1, GATE_COORDS.size()]
	indicator.font_size = 34
	indicator.pixel_size = 0.0085
	indicator.outline_size = 6
	indicator.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	indicator.position = Vector3(0, crown_y + 1.15, 0)
	gate.add_child(indicator)

func _make_surface_track(start: Vector2, finish: Vector2, material: StandardMaterial3D) -> void:
	var length_m := start.distance_to(finish)
	var dir_ang := atan2(finish.x - start.x, finish.y - start.y)
	var curb_mat := StandardMaterial3D.new()
	curb_mat.albedo_color = Color("3c8e88")
	curb_mat.roughness = 0.80
	var shoulder_mat := StandardMaterial3D.new()
	shoulder_mat.albedo_color = Color("c5894b")
	shoulder_mat.roughness = 0.85
	var right_vec := Vector2(cos(dir_ang), -sin(dir_ang))
	for j in range(1, int(length_m / 2.6)):
		var v := start.lerp(finish, float(j) * 2.6 / length_m)
		var cube := BoxMesh.new()
		cube.size = Vector3(0.46, 0.05, 1.35)
		var p := MeshInstance3D.new()
		p.name = "TrailWayfinding"
		p.mesh = cube
		p.material_override = material if (j % 2 == 0) else curb_mat
		p.position = Vector3(v.x, _terrain_height(v.x, v.y) + 0.11, v.y)
		p.rotation.y = dir_ang
		add_child(p)
		if j % 2 == 1:
			for s_val in [-1.0, 1.0]:
				var s_f: float = float(s_val)
				var sv: Vector2 = v + right_vec * (s_f * 3.8)
				var post := MeshInstance3D.new()
				var pm := BoxMesh.new()
				pm.size = Vector3(0.24, 0.14, 0.95)
				post.mesh = pm
				post.material_override = shoulder_mat
				post.position = Vector3(sv.x, _terrain_height(sv.x, sv.y) + 0.08, sv.y)
				post.rotation.y = dir_ang
				add_child(post)

func _build_jump_ramp() -> void:
	var a := GATE_COORDS[1]
	var b := GATE_COORDS[2]
	var mid := a.lerp(b, 0.44)
	var yaw := atan2(b.x - a.x, b.y - a.y)
	var gy := _terrain_height(mid.x, mid.y)
	var ramp := StaticBody3D.new()
	ramp.name = "TrialJumpRamp"
	ramp.position = Vector3(mid.x, gy + 0.45, mid.y)
	ramp.rotation.y = yaw
	add_child(ramp)

	var col := CollisionShape3D.new()
	var cs := BoxShape3D.new()
	cs.size = Vector3(4.2, 0.35, 5.2)
	col.shape = cs
	col.rotation.x = -0.22
	ramp.add_child(col)

	var deck := MeshInstance3D.new()
	var dm := BoxMesh.new()
	dm.size = Vector3(4.2, 0.32, 5.2)
	deck.mesh = dm
	deck.rotation.x = -0.22
	var dmat := StandardMaterial3D.new()
	dmat.albedo_color = Color("b67a4e")
	dmat.roughness = 0.72
	deck.material_override = dmat
	ramp.add_child(deck)

	for sx in [-1.9, 1.9]:
		var rail := MeshInstance3D.new()
		var rm := BoxMesh.new()
		rm.size = Vector3(0.24, 0.42, 5.2)
		rail.mesh = rm
		rail.position = Vector3(sx, 0.14, 0.0)
		rail.rotation.x = -0.22
		var rmat := StandardMaterial3D.new()
		rmat.albedo_color = Color("f0c77e")
		rmat.roughness = 0.55
		rail.material_override = rmat
		ramp.add_child(rail)

func _surface_height(x: float, z: float) -> float:
	var h := _terrain_height(x, z)
	if absf(x - 28.0) <= 12.0 and absf(z - 50.0) <= 9.5:
		h = maxf(h, _terrain_height(28.0, 50.0) + 0.5)
	return h

func start_trial(blueprint: Dictionary, expected: String = "") -> Vector3:
	chosen_blueprint = blueprint.duplicate(true)
	hypothesis = expected.left(220)
	elapsed = 0.0
	next_gate = 0
	active = true
	_update_markers()
	var origin := Vector2(21.0, 47.4)
	return Vector3(origin.x, _surface_height(origin.x, origin.y) + 0.42, origin.y)

func start_direction() -> Vector3:
	var v := GATE_COORDS[0]
	return Vector3(v.x, _surface_height(v.x, v.y) + 0.42, v.y)

func stop_trial() -> void:
	active = false
	_update_markers()

func update_drive(pos: Vector3, telemetry: Dictionary, delta: float) -> void:
	if not active:
		return
	elapsed += delta
	if elapsed >= LIMIT_SECONDS:
		active = false
		run_failed.emit("Trial time limit reached. Change the design or restart with G.")
		_update_markers()
		return
	if next_gate >= GATE_COORDS.size():
		return
	var gate := GATE_COORDS[next_gate]
	if Vector2(pos.x, pos.z).distance_to(gate) <= 6.6:
		next_gate += 1
		gate_cleared.emit(next_gate, GATE_COORDS.size())
		_update_markers()
		if next_gate >= GATE_COORDS.size():
			active = false
			records += 1
			var is_new_record := best_time_s < 0.0 or elapsed < best_time_s
			if is_new_record:
				best_time_s = elapsed
			var result := {
				"schema": "wonderforge.genesis.trial.v1",
				"time_s": snappedf(elapsed, 0.01),
				"best_time_s": snappedf(best_time_s, 0.01),
				"is_record": is_new_record,
				"peak_speed_kmh": snappedf(float(telemetry.get("peak_speed_kmh", 0.0)), 0.1),
				"distance_m": snappedf(float(telemetry.get("distance_m", 0.0)), 0.1),
				"charge_percent": snappedf(float(telemetry.get("charge_percent", 0.0)), 0.1),
				"wheel_contact": int(telemetry.get("wheel_contact", 0)),
				"hypothesis": hypothesis,
				"blueprint": chosen_blueprint.duplicate(true),
				"status": "course_completed",
			}
			run_completed.emit(result)

func guidance(rover_pos: Vector3) -> String:
	if not active:
		if best_time_s > 0.0:
			return "BEST %.2f s  •  [G] Garage · [SHIFT] Overdrive" % best_time_s
		return "G  /  INVENTOR'S GARAGE   •   [SHIFT] Overdrive"
	var g: Vector2 = GATE_COORDS[mini(next_gate, GATE_COORDS.size() - 1)]
	var d: float = Vector2(rover_pos.x, rover_pos.z).distance_to(g)
	return "TRIAL  %d/%d  •  GATE %.0f m  •  %.1f s" % [next_gate + 1, GATE_COORDS.size(), d, elapsed]

func _update_markers() -> void:
	if guide != null:
		guide.visible = not active
	for index in range(gate_visuals.size()):
		var gate := gate_visuals[index]
		var marker := gate.get_node("GateNumber") as Label3D
		var plaque := gate.get_node_or_null("GatePlaque") as MeshInstance3D
		if active and index == next_gate:
			marker.visible = true
			marker.text = "▶  GATE %d / %d  ◀" % [index + 1, GATE_COORDS.size()]
			marker.font_size = 40
			marker.pixel_size = 0.010
			marker.modulate = Color("aaffda")
		elif active and index == GATE_COORDS.size() - 1 and next_gate < 3:
			marker.visible = false
		else:
			marker.visible = true
			marker.text = "FINISH (GATE 6)" if (active and index == GATE_COORDS.size() - 1) else "GATE %d" % (index + 1)
			marker.font_size = 32
			marker.pixel_size = 0.008
			marker.modulate = Color(0.89, 0.79, 0.62, 0.55 if active else 0.90)
		if plaque != null:
			plaque.visible = marker.visible
