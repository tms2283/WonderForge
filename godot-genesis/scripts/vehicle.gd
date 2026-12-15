extends RigidBody3D
class_name GenesisRover

# Deterministic custom raycast suspension & traction RigidBody3D rover solver.
# Preserves exact GenesisRoverBlueprint API, units, and honest game-model disclaimers.
const BLUEPRINT := preload("res://scripts/rover_blueprint.gd")

class WheelMount:
	extends Node3D
	var use_as_steering: bool = false
	var use_as_traction: bool = false
	var side: int = 1
	var axle: int = 1
	var hardpoint_local: Vector3 = Vector3.ZERO
	var wheel_radius: float = 0.56
	var wheel_rest_length: float = 0.29
	var suspension_stiffness: float = 31.0
	var damping_compression: float = 0.78
	var damping_relaxation: float = 0.89
	var wheel_friction_slip: float = 3.35
	var in_contact: bool = false
	var compression_m: float = 0.0
	var prev_compression_m: float = 0.0
	var normal_force_n: float = 0.0
	var drive_force_n: float = 0.0
	var lateral_force_n: float = 0.0
	var slip_ratio: float = 0.0
	var spin_angle: float = 0.0
	var steer_angle: float = 0.0
	var surface_kind: String = "valley"
	var visual_pivot: Node3D
	var tyre_mesh: CylinderMesh
	var arm_pivot: Node3D
	var coil_mesh: Node3D

	func is_in_contact() -> bool:
		return in_contact

var driving: bool = false
var blueprint: Dictionary = {}
var metrics: Dictionary = {}
var battery_remaining: float = 180.0
var distance_m: float = 0.0
var peak_speed_kmh: float = 0.0
var battery_start: float = 180.0
var traveled_time: float = 0.0
var all_wheels: Array[WheelMount] = []
var body_shell: Node3D
var _base_width_m: float = 2.24
var _base_length_m: float = 3.9
var chassis_mesh: MeshInstance3D
var cabin_mesh: MeshInstance3D
var hood_mesh: MeshInstance3D
var bumper_front: MeshInstance3D
var bumper_rear: MeshInstance3D
var running_lamp: OmniLight3D
var battery_strip_mesh: MeshInstance3D
var _dust_particles: CPUParticles3D
var boost_active: bool = false
var solar_trickle_enabled: bool = false
var efficiency_multiplier: float = 1.0
var last_position: Vector3
var last_safe_position: Vector3
var steering_input: float = 0.0
var inverted_time_s: float = 0.0
var chassis_collider: CollisionShape3D
var signal_lights: Array[Dictionary] = []

# Gate P3 telemetry & visual engineering overlay
var force_overlay_enabled: bool = false
var debug_root: Node3D
var com_marker: MeshInstance3D
var susp_arrows: Array[MeshInstance3D] = []
var trac_arrows: Array[MeshInstance3D] = []
var current_slip_ratio: float = 0.0
var avg_compression_m: float = 0.0
var last_drive_force_n: float = 0.0
var last_surface_kind: String = "valley"
var external_throttle: float = 0.0
var external_steer: float = 0.0
var external_brake: bool = false
var use_external_input: bool = false

func _mat(tint: Color, metal: float = 0.0, rough: float = 0.65, emit: Color = Color.BLACK, emit_e: float = 0.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = tint
	m.metallic = metal
	m.roughness = rough
	if emit_e > 0.0:
		m.emission_enabled = true
		m.emission = emit
		m.emission_energy_multiplier = emit_e
	return m

func _box(parent: Node3D, name_str: String, where: Vector3, size: Vector3, mat: Material, rot: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = size
	var visual := MeshInstance3D.new()
	visual.name = name_str
	visual.mesh = mesh
	visual.material_override = mat
	visual.position = where
	visual.rotation = rot
	parent.add_child(visual)
	return visual

func _tube(parent: Node3D, name_str: String, where: Vector3, radius: float, length: float, tint: Color, axis: String = "x") -> MeshInstance3D:
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.height = length
	mesh.radial_segments = 16
	var n := MeshInstance3D.new()
	n.name = name_str
	n.mesh = mesh
	n.position = where
	if axis == "x":
		n.rotation.z = PI * 0.5
	elif axis == "z":
		n.rotation.x = PI * 0.5
	n.material_override = _mat(tint, 0.52, 0.42)
	parent.add_child(n)
	return n

func _create_wheel(side: int, axle: int, width_m: float, length_m: float) -> WheelMount:
	var wheel := WheelMount.new()
	wheel.name = "Wheel_%s_%s" % [side, axle]
	wheel.side = side
	wheel.axle = axle
	wheel.use_as_steering = axle > 0
	wheel.use_as_traction = axle < 0
	wheel.hardpoint_local = Vector3(float(side) * (width_m * 0.52), 0.62, float(axle) * (length_m * 0.34))
	wheel.position = Vector3(wheel.hardpoint_local.x, 0.48, wheel.hardpoint_local.z)

	var pivot := Node3D.new()
	pivot.name = "VisualPivot"
	wheel.add_child(pivot)
	wheel.visual_pivot = pivot

	var spin_node := Node3D.new()
	spin_node.name = "SpinPivot"
	pivot.add_child(spin_node)

	var tyre := CylinderMesh.new()
	tyre.height = 0.28
	tyre.radial_segments = 24
	wheel.tyre_mesh = tyre
	var tyre_visual := MeshInstance3D.new()
	tyre_visual.name = "RubberTire"
	tyre_visual.mesh = tyre
	tyre_visual.rotation.z = PI / 2
	tyre_visual.material_override = _mat(Color("1e262c"), 0.02, 0.92)
	spin_node.add_child(tyre_visual)

	# Outer rim bead & visible copper spoke wheel face
	_tube(spin_node, "RimWall", Vector3(float(side) * 0.02, 0.0, 0.0), 0.32, 0.29, Color("314650"))
	_tube(spin_node, "CopperHub", Vector3(float(side) * 0.02, 0.0, 0.0), 0.21, 0.27, Color("cd965e"))
	_tube(spin_node, "AxlePivot", Vector3.ZERO, 0.095, 0.36, Color("e6ead8"))
	var spoke_mat := _mat(Color("e6c280"), 0.72, 0.32)
	for si in range(3):
		var sp := _box(spin_node, "WheelSpoke_%d" % si, Vector3(float(side) * 0.165, 0.0, 0.0), Vector3(0.032, 0.54, 0.055), spoke_mat)
		sp.rotation.x = float(si) * (PI / 3.0)

	# Articulated suspension A-arm attached on chassis side, pointing to wheel
	var arm_pivot := Node3D.new()
	arm_pivot.name = "SuspensionArm_%s_%s" % [side, axle]
	arm_pivot.position = Vector3(float(side) * (width_m * 0.31), 0.56, wheel.hardpoint_local.z)
	add_child(arm_pivot)
	var arm_mat := _mat(Color("2c3f48"), 0.65, 0.42)
	_box(arm_pivot, "WishboneArm", Vector3(float(side) * (width_m * 0.11), 0.0, 0.0), Vector3(width_m * 0.24, 0.065, 0.14), arm_mat)
	wheel.arm_pivot = arm_pivot

	var coil_root := Node3D.new()
	coil_root.name = "CoilSpring_%s_%s" % [side, axle]
	coil_root.position = Vector3(float(side) * (width_m * 0.43), 0.76, wheel.hardpoint_local.z)
	add_child(coil_root)
	var spring_mat := _mat(Color("e0a95b"), 0.65, 0.36)
	for ci in range(4):
		var ring := TorusMesh.new()
		ring.inner_radius = 0.042
		ring.outer_radius = 0.068
		ring.rings = 10
		ring.ring_segments = 6
		var r_m := MeshInstance3D.new()
		r_m.mesh = ring
		r_m.material_override = spring_mat
		r_m.position.y = -float(ci) * 0.075
		coil_root.add_child(r_m)
	wheel.coil_mesh = coil_root

	return wheel

func _build_debug_overlay() -> void:
	debug_root = Node3D.new()
	debug_root.name = "ForceVectorOverlay"
	debug_root.visible = false
	add_child(debug_root)

	var orb := SphereMesh.new()
	orb.radius = 0.22
	orb.height = 0.44
	com_marker = MeshInstance3D.new()
	com_marker.name = "CenterOfMassMarker"
	com_marker.mesh = orb
	var com_mat := StandardMaterial3D.new()
	com_mat.albedo_color = Color("f1c88e")
	com_mat.emission_enabled = true
	com_mat.emission = Color("f1c88e")
	com_mat.emission_energy_multiplier = 1.4
	com_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	com_marker.material_override = com_mat
	debug_root.add_child(com_marker)

	for i in range(4):
		var s_mesh := CylinderMesh.new()
		s_mesh.top_radius = 0.022
		s_mesh.bottom_radius = 0.042
		s_mesh.height = 1.0
		var s_arrow := MeshInstance3D.new()
		s_arrow.name = "SuspensionForce_%d" % i
		s_arrow.mesh = s_mesh
		var s_mat := StandardMaterial3D.new()
		s_mat.albedo_color = Color("83e8c7")
		s_mat.emission_enabled = true
		s_mat.emission = Color("83e8c7")
		s_mat.emission_energy_multiplier = 1.2
		s_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		s_arrow.material_override = s_mat
		debug_root.add_child(s_arrow)
		susp_arrows.append(s_arrow)

		var t_mesh := CylinderMesh.new()
		t_mesh.top_radius = 0.03
		t_mesh.bottom_radius = 0.05
		t_mesh.height = 1.0
		var t_arrow := MeshInstance3D.new()
		t_arrow.name = "TractionForce_%d" % i
		t_arrow.mesh = t_mesh
		var t_mat := StandardMaterial3D.new()
		t_mat.albedo_color = Color("edac52")
		t_mat.emission_enabled = true
		t_mat.emission = Color("edac52")
		t_mat.emission_energy_multiplier = 1.2
		t_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		t_arrow.material_override = t_mat
		debug_root.add_child(t_arrow)
		trac_arrows.append(t_arrow)

func set_force_overlay(enabled: bool) -> void:
	force_overlay_enabled = enabled
	if debug_root != null:
		debug_root.visible = enabled

# Smooth indexed chamfered-octagon Z-loft builder for sculpted rover chassis, hood & cabin
func _loft_z_octagons(slices: Array[Dictionary], cap_ends: bool = true) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var ring_idxs: Array[Array] = []
	var ring_pts: Array[Array] = []
	var v_idx := 0
	for s in slices:
		var z: float = float(s["z"])
		var yb: float = float(s["yb"])
		var yt: float = float(s["yt"])
		var wb: float = float(s["wb"]) * 0.5
		var wm: float = float(s.get("wm", float(s["wb"]))) * 0.5
		var wt: float = float(s["wt"]) * 0.5
		var ym_low: float = lerpf(yb, yt, float(s.get("b_low", 0.28)))
		var ym_high: float = lerpf(yb, yt, float(s.get("b_high", 0.76)))
		# 8-point symmetric rounded octagon around cross-section (CCW from +X viewed from +Z)
		var pts: Array[Vector3] = [
			Vector3(wm, ym_low, z),
			Vector3(wm, ym_high, z),
			Vector3(wt, yt, z),
			Vector3(-wt, yt, z),
			Vector3(-wm, ym_high, z),
			Vector3(-wm, ym_low, z),
			Vector3(-wb, yb, z),
			Vector3(wb, yb, z),
		]
		var idxs: Array[int] = []
		for pt in pts:
			st.add_vertex(pt)
			idxs.append(v_idx)
			v_idx += 1
		ring_pts.append(pts)
		ring_idxs.append(idxs)
	var segs := 8
	for ri in range(ring_idxs.size() - 1):
		var r0: Array = ring_idxs[ri]
		var r1: Array = ring_idxs[ri + 1]
		for i in range(segs):
			var ni := (i + 1) % segs
			st.add_index(r0[i]); st.add_index(r1[i]); st.add_index(r1[ni])
			st.add_index(r0[i]); st.add_index(r1[ni]); st.add_index(r0[ni])
	if cap_ends and slices.size() >= 2:
		# Rear cap (-Z)
		var r_first: Array = ring_pts[0]
		var s0: Dictionary = slices[0]
		var c0 := Vector3(0.0, lerpf(float(s0["yb"]), float(s0["yt"]), 0.5), float(s0["z"]))
		var c0_idx := v_idx
		st.add_vertex(c0); v_idx += 1
		var cap0: Array[int] = []
		for pt in r_first:
			st.add_vertex(pt); cap0.append(v_idx); v_idx += 1
		for i in range(segs):
			var ni := (i + 1) % segs
			st.add_index(c0_idx); st.add_index(cap0[ni]); st.add_index(cap0[i])
		# Front cap (+Z)
		var last := slices.size() - 1
		var r_last: Array = ring_pts[last]
		var sl: Dictionary = slices[last]
		var cl := Vector3(0.0, lerpf(float(sl["yb"]), float(sl["yt"]), 0.5), float(sl["z"]))
		var cl_idx := v_idx
		st.add_vertex(cl); v_idx += 1
		var capl: Array[int] = []
		for pt in r_last:
			st.add_vertex(pt); capl.append(v_idx); v_idx += 1
		for i in range(segs):
			var ni := (i + 1) % segs
			st.add_index(cl_idx); st.add_index(capl[i]); st.add_index(capl[ni])
	st.generate_normals()
	return st.commit()

func _make_fender_arch_mesh(arch_radius: float, outer_x: float, inner_x: float, lip_thick: float) -> ArrayMesh:
	# Tapered wheel-arch flare with inner wheel-well apron bridging seamlessly to the chassis tub
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var steps := 12
	var x_lo := minf(inner_x, outer_x)
	var x_hi := maxf(inner_x, outer_x)
	var is_right := outer_x > inner_x
	var inner_in: Array[int] = []
	var outer_in: Array[int] = []
	var outer_out: Array[int] = []
	var inner_out: Array[int] = []
	var v_idx := 0
	for i in range(steps + 1):
		var t := float(i) / float(steps)
		var ang := lerpf(deg_to_rad(18.0), deg_to_rad(162.0), t)
		var cz := cos(ang) * arch_radius
		var cy := sin(ang) * arch_radius
		var r_out := arch_radius + lip_thick
		var oz := cos(ang) * r_out
		var oy := sin(ang) * r_out
		# Slope inner apron slightly upward toward chassis tub so it merges cleanly
		var apron_lift := 0.08 * sin(t * PI)
		var y_in_lo := cy + (apron_lift if not is_right else 0.0)
		var y_out_lo := oy + (apron_lift if not is_right else 0.0)
		var y_in_hi := cy + (apron_lift if is_right else 0.0)
		var y_out_hi := oy + (apron_lift if is_right else 0.0)
		var pts := [
			Vector3(x_lo, y_in_lo, cz),
			Vector3(x_lo, y_out_lo, oz),
			Vector3(x_hi, y_out_hi, oz),
			Vector3(x_hi, y_in_hi, cz),
		]
		st.add_vertex(pts[0]); inner_in.append(v_idx); v_idx += 1
		st.add_vertex(pts[1]); outer_in.append(v_idx); v_idx += 1
		st.add_vertex(pts[2]); outer_out.append(v_idx); v_idx += 1
		st.add_vertex(pts[3]); inner_out.append(v_idx); v_idx += 1
	for i in range(steps):
		st.add_index(outer_in[i]); st.add_index(outer_in[i + 1]); st.add_index(outer_out[i + 1])
		st.add_index(outer_in[i]); st.add_index(outer_out[i + 1]); st.add_index(outer_out[i])
		st.add_index(inner_out[i]); st.add_index(outer_out[i]); st.add_index(outer_out[i + 1])
		st.add_index(inner_out[i]); st.add_index(outer_out[i + 1]); st.add_index(inner_out[i + 1])
		st.add_index(inner_in[i]); st.add_index(inner_in[i + 1]); st.add_index(outer_in[i + 1])
		st.add_index(inner_in[i]); st.add_index(outer_in[i + 1]); st.add_index(outer_in[i])
		st.add_index(inner_in[i]); st.add_index(inner_out[i + 1]); st.add_index(inner_in[i + 1])
		st.add_index(inner_in[i]); st.add_index(inner_out[i]); st.add_index(inner_out[i + 1])
	st.generate_normals()
	return st.commit()

func _add_mesh_node(parent: Node3D, name_str: String, mesh: Mesh, where: Vector3, mat: Material, rot: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var n := MeshInstance3D.new()
	n.name = name_str
	n.mesh = mesh
	n.position = where
	n.rotation = rot
	n.material_override = mat
	parent.add_child(n)
	return n

func _ready() -> void:
	name = "ForgeRover_ModularPrototype"
	continuous_cd = true
	can_sleep = false
	linear_damp = 0.015
	angular_damp = 0.42
	center_of_mass_mode = RigidBody3D.CENTER_OF_MASS_MODE_CUSTOM
	center_of_mass = Vector3(0.0, 0.38, 0.0)

	# Low-friction belly material prevents terrain crest snagging
	var belly_phys := PhysicsMaterial.new()
	belly_phys.friction = 0.08
	belly_phys.bounce = 0.0
	physics_material_override = belly_phys

	var defaults := BLUEPRINT.stats(BLUEPRINT.DEFAULT)
	_base_width_m = float(defaults["chassis_width_m"])
	_base_length_m = float(defaults["chassis_length_m"])

	chassis_collider = CollisionShape3D.new()
	var collision_mesh := BoxShape3D.new()
	collision_mesh.size = Vector3(_base_width_m, 0.50, _base_length_m)
	chassis_collider.shape = collision_mesh
	chassis_collider.position.y = 0.84
	add_child(chassis_collider)

	var copper_mat := _mat(Color("b67a4e"), 0.58, 0.36)
	var copper_trim_mat := _mat(Color("8f5b38"), 0.52, 0.42)
	var slate_mat := _mat(Color("1c2d38"), 0.62, 0.42)
	var steel_mat := _mat(Color("344a55"), 0.68, 0.36)
	var brass_mat := _mat(Color("d8a354"), 0.78, 0.30)
	var glass_mat := _mat(Color("2b5d69"), 0.42, 0.12)
	var teal_mat := _mat(Color("4da19a"), 0.30, 0.38)
	var fender_mat := _mat(Color("22323c"), 0.32, 0.55)
	fender_mat.cull_mode = BaseMaterial3D.CULL_DISABLED

	body_shell = Node3D.new()
	body_shell.name = "SculptedRoverBodyShell"
	add_child(body_shell)

	# 1. Sculpted Armored Tub with real wheel-well waist cutouts & front/rear skid tapers
	var tub_slices: Array[Dictionary] = [
		{"z": -1.92, "yb": 0.66, "yt": 0.90, "wb": 1.05, "wm": 1.24, "wt": 1.18},
		{"z": -1.68, "yb": 0.56, "yt": 0.98, "wb": 1.12, "wm": 1.32, "wt": 1.28},
		{"z": -1.32, "yb": 0.56, "yt": 0.98, "wb": 1.12, "wm": 1.30, "wt": 1.28},
		{"z": -0.78, "yb": 0.56, "yt": 1.02, "wb": 1.32, "wm": 1.88, "wt": 1.72},
		{"z": 0.00,  "yb": 0.56, "yt": 1.04, "wb": 1.48, "wm": 1.98, "wt": 1.80},
		{"z": 0.78,  "yb": 0.56, "yt": 1.02, "wb": 1.32, "wm": 1.88, "wt": 1.72},
		{"z": 1.32,  "yb": 0.56, "yt": 0.96, "wb": 1.12, "wm": 1.30, "wt": 1.28},
		{"z": 1.74,  "yb": 0.58, "yt": 0.92, "wb": 1.10, "wm": 1.32, "wt": 1.26},
		{"z": 1.94,  "yb": 0.68, "yt": 0.88, "wb": 1.04, "wm": 1.24, "wt": 1.16},
	]
	chassis_mesh = _add_mesh_node(body_shell, "RoundedChassis_ArtReplacement", _loft_z_octagons(tub_slices), Vector3.ZERO, copper_mat)

	# Lower dark armored belly skid frame
	var skid_slices: Array[Dictionary] = [
		{"z": -1.96, "yb": 0.58, "yt": 0.68, "wb": 0.98, "wm": 1.14, "wt": 1.10},
		{"z": -1.68, "yb": 0.48, "yt": 0.60, "wb": 1.06, "wm": 1.18, "wt": 1.16},
		{"z": 1.68,  "yb": 0.48, "yt": 0.60, "wb": 1.06, "wm": 1.18, "wt": 1.16},
		{"z": 1.96,  "yb": 0.58, "yt": 0.68, "wb": 0.98, "wm": 1.14, "wt": 1.10},
	]
	_add_mesh_node(body_shell, "ArmoredSkidFrame", _loft_z_octagons(skid_slices), Vector3.ZERO, slate_mat)

	# 2. Sculpted Sloped Hood with sculpted power dome & brass slatted radiator grille
	var hood_slices: Array[Dictionary] = [
		{"z": 0.50, "yb": 0.98, "yt": 1.12, "wb": 1.56, "wm": 1.60, "wt": 1.24},
		{"z": 1.18, "yb": 0.94, "yt": 1.06, "wb": 1.44, "wm": 1.48, "wt": 1.12},
		{"z": 1.82, "yb": 0.88, "yt": 0.97, "wb": 1.28, "wm": 1.32, "wt": 0.98},
	]
	hood_mesh = _add_mesh_node(body_shell, "SlopedFrontHood", _loft_z_octagons(hood_slices), Vector3.ZERO, copper_mat)
	var dome_slices: Array[Dictionary] = [
		{"z": 0.56, "yb": 1.08, "yt": 1.18, "wb": 0.78, "wm": 0.74, "wt": 0.52},
		{"z": 1.10, "yb": 1.03, "yt": 1.13, "wb": 0.72, "wm": 0.68, "wt": 0.46},
		{"z": 1.66, "yb": 0.95, "yt": 1.03, "wb": 0.60, "wm": 0.56, "wt": 0.36},
		{"z": 1.78, "yb": 0.92, "yt": 0.96, "wb": 0.50, "wm": 0.46, "wt": 0.30},
	]
	_add_mesh_node(body_shell, "HoodPowerDome", _loft_z_octagons(dome_slices), Vector3.ZERO, copper_trim_mat)
	_box(body_shell, "CopperFrontGrille", Vector3(0.0, 0.80, 1.94), Vector3(0.88, 0.24, 0.08), slate_mat)
	for gx in [-0.28, -0.14, 0.0, 0.14, 0.28]:
		_box(body_shell, "GrilleSlat", Vector3(gx, 0.80, 1.96), Vector3(0.045, 0.20, 0.06), brass_mat)

	# 3. Sculpted Raked Glasshouse Cabin + Framed Side Doors + Tubular Roll-Cage + Roof Rack
	var cabin_slices: Array[Dictionary] = [
		{"z": -0.92, "yb": 1.02, "yt": 1.08, "wb": 1.48, "wm": 1.48, "wt": 1.42},
		{"z": -0.68, "yb": 1.02, "yt": 1.50, "wb": 1.48, "wm": 1.46, "wt": 1.26},
		{"z": 0.16,  "yb": 1.02, "yt": 1.50, "wb": 1.52, "wm": 1.48, "wt": 1.28},
		{"z": 0.54,  "yb": 1.02, "yt": 1.08, "wb": 1.54, "wm": 1.52, "wt": 1.44},
	]
	cabin_mesh = _add_mesh_node(body_shell, "GlassCabin_ArtReplacement", _loft_z_octagons(cabin_slices), Vector3.ZERO, glass_mat)

	# Sculpted side door armor & window sills framing the glasshouse cleanly
	var door_slices: Array[Dictionary] = [
		{"z": -0.78, "yb": 0.64, "yt": 1.08, "wb": 1.52, "wm": 1.92, "wt": 1.62},
		{"z": -0.24, "yb": 0.64, "yt": 1.10, "wb": 1.56, "wm": 1.96, "wt": 1.64},
		{"z": 0.36,  "yb": 0.64, "yt": 1.08, "wb": 1.52, "wm": 1.92, "wt": 1.62},
	]
	_add_mesh_node(body_shell, "DoorArmorTrim", _loft_z_octagons(door_slices), Vector3.ZERO, copper_trim_mat)

	# Roof cap & expedition rack
	var roof_slices: Array[Dictionary] = [
		{"z": -0.76, "yb": 1.48, "yt": 1.53, "wb": 1.32, "wm": 1.34, "wt": 1.24},
		{"z": -0.66, "yb": 1.49, "yt": 1.56, "wb": 1.34, "wm": 1.36, "wt": 1.20},
		{"z": 0.12,  "yb": 1.49, "yt": 1.56, "wb": 1.34, "wm": 1.36, "wt": 1.20},
		{"z": 0.22,  "yb": 1.48, "yt": 1.53, "wb": 1.32, "wm": 1.34, "wt": 1.24},
	]
	_add_mesh_node(body_shell, "CabinRoofCap", _loft_z_octagons(roof_slices), Vector3.ZERO, slate_mat)
	for side in [-1.0, 1.0]:
		# Tubular A-pillar (front windshield frame), B-pillar, C-pillar (rear roll bar)
		var ap := _tube(body_shell, "RollCageA_%d" % int(side), Vector3(side * 0.70, 1.29, 0.36), 0.038, 0.58, Color("243742"), "y")
		ap.rotation = Vector3(-0.62, 0.0, side * 0.14)
		_tube(body_shell, "RollCageB_%d" % int(side), Vector3(side * 0.72, 1.27, -0.24), 0.036, 0.48, Color("243742"), "y")
		var cp := _tube(body_shell, "RollCageC_%d" % int(side), Vector3(side * 0.69, 1.29, -0.82), 0.040, 0.54, Color("243742"), "y")
		cp.rotation = Vector3(0.46, 0.0, side * 0.12)
		# Roof rack rails
		_tube(body_shell, "RoofRackRail_%d" % int(side), Vector3(side * 0.54, 1.59, -0.26), 0.026, 0.92, Color("d8a354"), "z")
	_tube(body_shell, "RoofFrontBar", Vector3(0.0, 1.59, 0.16), 0.026, 1.12, Color("243742"), "x")
	_tube(body_shell, "RoofRearBar", Vector3(0.0, 1.59, -0.68), 0.026, 1.12, Color("243742"), "x")

	# 4. Sculpted Rear Cargo Deck & Beveled Battery Module (multi-slice taper avoids normal creases)
	var deck_slices: Array[Dictionary] = [
		{"z": -1.86, "yb": 0.90, "yt": 0.98, "wb": 1.18, "wm": 1.22, "wt": 1.06},
		{"z": -1.68, "yb": 0.93, "yt": 1.05, "wb": 1.26, "wm": 1.30, "wt": 1.14},
		{"z": -1.00, "yb": 0.98, "yt": 1.11, "wb": 1.46, "wm": 1.50, "wt": 1.30},
		{"z": -0.88, "yb": 0.99, "yt": 1.12, "wb": 1.48, "wm": 1.52, "wt": 1.32},
	]
	_add_mesh_node(body_shell, "RearGearDeck", _loft_z_octagons(deck_slices), Vector3.ZERO, teal_mat)
	var bat_slices: Array[Dictionary] = [
		{"z": -1.66, "yb": 1.03, "yt": 1.17, "wb": 0.84, "wm": 0.86, "wt": 0.72},
		{"z": -1.54, "yb": 1.04, "yt": 1.24, "wb": 0.90, "wm": 0.92, "wt": 0.76},
		{"z": -1.08, "yb": 1.06, "yt": 1.26, "wb": 0.92, "wm": 0.94, "wt": 0.78},
		{"z": -0.96, "yb": 1.06, "yt": 1.20, "wb": 0.88, "wm": 0.90, "wt": 0.74},
	]
	_add_mesh_node(body_shell, "BatteryPackModule", _loft_z_octagons(bat_slices), Vector3.ZERO, steel_mat)
	var strip_slices: Array[Dictionary] = [
		{"z": -1.67, "yb": 1.09, "yt": 1.135, "wb": 0.52, "wm": 0.54, "wt": 0.48},
		{"z": -1.59, "yb": 1.09, "yt": 1.135, "wb": 0.54, "wm": 0.56, "wt": 0.50},
	]
	battery_strip_mesh = _add_mesh_node(body_shell, "BatteryChargeStrip", _loft_z_octagons(strip_slices), Vector3.ZERO, _mat(Color("78f2cf"), 0.1, 0.2, Color("78f2cf"), 0.85))
	_dust_particles = CPUParticles3D.new()
	_dust_particles.name = "RoverTireSpray"
	_dust_particles.position = Vector3(0.0, 0.28, -1.35)
	_dust_particles.amount = 14
	_dust_particles.lifetime = 0.65
	_dust_particles.emitting = false
	_dust_particles.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	_dust_particles.emission_box_extents = Vector3(0.95, 0.08, 0.35)
	_dust_particles.direction = Vector3(0.0, 0.55, -1.0)
	_dust_particles.spread = 28.0
	_dust_particles.initial_velocity_min = 1.4
	_dust_particles.initial_velocity_max = 3.2
	_dust_particles.gravity = Vector3(0.0, -3.5, 0.0)
	_dust_particles.scale_amount_min = 0.28
	_dust_particles.scale_amount_max = 0.68
	var dust_sph := SphereMesh.new()
	dust_sph.radius = 0.28
	dust_sph.height = 0.56
	dust_sph.radial_segments = 6
	dust_sph.rings = 4
	var dust_mat := _mat(Color("cfc4ac"), 0.0, 0.95)
	dust_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	dust_mat.albedo_color.a = 0.42
	dust_sph.material = dust_mat
	_dust_particles.mesh = dust_sph
	add_child(_dust_particles)

	# 5. Tubular Steel Bumpers (Front Bull-Bar & Rear Recovery Bumper)
	bumper_front = _tube(body_shell, "FrontBumper", Vector3(0.0, 0.68, 2.02), 0.075, 1.72, Color("223440"), "x")
	_tube(body_shell, "FrontBullBarTop", Vector3(0.0, 0.86, 2.00), 0.036, 1.12, Color("d8a354"), "x")
	bumper_rear = _tube(body_shell, "RearBumper", Vector3(0.0, 0.68, -2.02), 0.075, 1.72, Color("223440"), "x")
	_tube(body_shell, "RearBumperGuard", Vector3(0.0, 0.82, -2.00), 0.034, 1.28, Color("344a55"), "x")

	# 6. Connected Wheel-Arch Fender Flares (sleek buggy arches above tires & bridged cleanly to tub!) & Struts
	var arch_left := _make_fender_arch_mesh(0.66, -0.10, 0.48, 0.055)
	var arch_right := _make_fender_arch_mesh(0.66, 0.10, -0.48, 0.055)
	for side in [-1, 1]:
		var sx := float(side)
		var arch_mesh := arch_right if side > 0 else arch_left
		_add_mesh_node(body_shell, "FenderFlareFront_%d" % side, arch_mesh, Vector3(sx * 1.12, 0.58, _base_length_m * 0.34), fender_mat)
		_add_mesh_node(body_shell, "FenderFlareRear_%d" % side, arch_mesh, Vector3(sx * 1.12, 0.58, -_base_length_m * 0.34), fender_mat)
		_tube(body_shell, "FenderStrutFront_%d" % side, Vector3(sx * 0.84, 0.86, _base_length_m * 0.34 - 0.52), 0.030, 0.52, Color("2e414b"), "x")
		_tube(body_shell, "FenderStrutRear_%d" % side, Vector3(sx * 0.84, 0.86, -_base_length_m * 0.34 + 0.52), 0.030, 0.52, Color("2e414b"), "x")
		_tube(body_shell, "SideRockerGuard_%d" % side, Vector3(sx * 1.00, 0.62, 0.0), 0.045, 1.42, Color("d8a354"), "z")

	# 7. Wheels + Articulated Wishbone Suspension + Coil Springs (outside body_shell so tire radius/hardpoints stay exact)
	for side in [-1, 1]:
		for axle in [-1, 1]:
			var wheel := _create_wheel(side, axle, _base_width_m, _base_length_m)
			add_child(wheel)
			all_wheels.append(wheel)

	# 8. Sculpted Headlight Bezels & Recessed Taillight Pods (with live brake light emission)
	for side in [-1, 1]:
		var sx := float(side)
		# Front round brass-bezel headlights
		var h_bezel := _tube(body_shell, "HeadlightBezel_%d" % side, Vector3(sx * 0.56, 0.85, 1.88), 0.105, 0.10, Color("d8a354"), "z")
		h_bezel.material_override = brass_mat
		var h_lens := CylinderMesh.new()
		h_lens.top_radius = 0.078
		h_lens.bottom_radius = 0.078
		h_lens.height = 0.06
		h_lens.radial_segments = 14
		var h_col := Color("ffdfa0")
		var h_lamp := _add_mesh_node(body_shell, "HeadlightOrSignal", h_lens, Vector3(sx * 0.56, 0.85, 1.91), _mat(h_col, 0.1, 0.15, h_col, 0.85), Vector3(PI * 0.5, 0.0, 0.0))
		signal_lights.append({"node": h_lamp, "side": side, "front": 1})

		# Rear beveled taillight housing + glowing coral-red lens
		var bezel_slices: Array[Dictionary] = [
			{"z": -1.91, "yb": 0.81, "yt": 0.94, "wb": 0.28, "wm": 0.32, "wt": 0.26},
			{"z": -1.84, "yb": 0.81, "yt": 0.94, "wb": 0.30, "wm": 0.34, "wt": 0.28},
		]
		var r_bezel := _add_mesh_node(body_shell, "TaillightBezel_%d" % side, _loft_z_octagons(bezel_slices), Vector3(sx * 0.54, 0.0, 0.0), slate_mat)
		r_bezel.name = "TaillightBezel_%d" % side
		var r_col := Color("d65747")
		var lens_slices: Array[Dictionary] = [
			{"z": -1.93, "yb": 0.835, "yt": 0.915, "wb": 0.21, "wm": 0.24, "wt": 0.19},
			{"z": -1.88, "yb": 0.835, "yt": 0.915, "wb": 0.23, "wm": 0.26, "wt": 0.21},
		]
		var r_lamp := _add_mesh_node(body_shell, "HeadlightOrSignal", _loft_z_octagons(lens_slices), Vector3(sx * 0.54, 0.0, 0.0), _mat(r_col, 0.1, 0.18, r_col, 0.45))
		signal_lights.append({"node": r_lamp, "side": side, "front": -1})

	# Central high-mount rear brake strip integrated on rear roof bar
	var hmsl_col := Color("d65747")
	var hmsl := _tube(body_shell, "HighMountBrakeLight", Vector3(0.0, 1.54, -0.74), 0.028, 0.44, hmsl_col, "x")
	hmsl.material_override = _mat(hmsl_col, 0.1, 0.2, hmsl_col, 0.45)
	signal_lights.append({"node": hmsl, "side": 0, "front": -1})

	running_lamp = OmniLight3D.new()
	running_lamp.name = "WorkshopSignal_BatteryPresent"
	running_lamp.position = Vector3(0, 1.72, 0.2)
	running_lamp.light_color = Color("9ff6d5")
	running_lamp.light_energy = 0.26
	running_lamp.omni_range = 3.5
	add_child(running_lamp)

	_build_debug_overlay()
	apply_build(BLUEPRINT.DEFAULT)
	last_position = global_position
	last_safe_position = global_position

func apply_build(value: Variant) -> void:
	blueprint = BLUEPRINT.clean(value)
	metrics = BLUEPRINT.stats(blueprint)
	mass = float(metrics["mass_kg"])

	var com_z := -0.08
	if str(blueprint.get("battery", "standard")) == "extended":
		com_z = -0.20
	elif str(blueprint.get("battery", "standard")) == "light":
		com_z = 0.04
	if str(blueprint.get("frame", "utility")) == "racer":
		center_of_mass = Vector3(0.0, 0.34, com_z + 0.06)
	elif str(blueprint.get("frame", "utility")) == "scout":
		center_of_mass = Vector3(0.0, 0.38, com_z)
	else:
		center_of_mass = Vector3(0.0, 0.40, com_z)
	if com_marker != null:
		com_marker.position = center_of_mass

	var length_m: float = metrics["chassis_length_m"]
	var width_m: float = metrics["chassis_width_m"]
	var radius: float = metrics["wheel_radius_m"]
	if chassis_collider != null and chassis_collider.shape is BoxShape3D:
		(chassis_collider.shape as BoxShape3D).size = Vector3(width_m, 0.50, length_m)
	if body_shell != null:
		body_shell.scale = Vector3(width_m / maxf(0.5, _base_width_m), 1.0, length_m / maxf(0.5, _base_length_m))

	for idx in range(all_wheels.size()):
		var wheel: WheelMount = all_wheels[idx]
		var side: int = wheel.side
		var axle: int = wheel.axle
		var hp := Vector3(float(side) * (width_m * 0.52), 0.62, float(axle) * (length_m * 0.34))
		wheel.hardpoint_local = hp
		wheel.position = Vector3(hp.x, hp.y - float(metrics["suspension_rest_m"]) * 0.5, hp.z)
		wheel.wheel_radius = radius
		wheel.wheel_rest_length = float(metrics["suspension_rest_m"])
		wheel.suspension_stiffness = float(metrics["suspension_stiffness"])
		wheel.damping_compression = float(metrics["damping"])
		wheel.damping_relaxation = float(metrics["damping"]) * 1.45
		wheel.wheel_friction_slip = float(metrics["tire_grip"])
		if wheel.tyre_mesh != null:
			wheel.tyre_mesh.top_radius = radius
			wheel.tyre_mesh.bottom_radius = radius
		if wheel.arm_pivot != null:
			wheel.arm_pivot.position = Vector3(float(side) * (width_m * 0.31), 0.56, hp.z)
		if wheel.coil_mesh != null:
			wheel.coil_mesh.position = Vector3(float(side) * (width_m * 0.43), 0.76, hp.z)
	battery_remaining = minf(battery_remaining, float(metrics["battery_units"]))
	battery_start = float(metrics["battery_units"])

func restore_charge() -> void:
	battery_remaining = float(metrics.get("battery_units", 180.0))
	battery_start = battery_remaining

func reset_trial(at: Vector3, toward: Vector3) -> void:
	driving = false
	steering_input = 0.0
	linear_velocity = Vector3.ZERO
	angular_velocity = Vector3.ZERO
	var dir := Vector3(toward.x - at.x, 0.0, toward.z - at.z)
	if dir.length_squared() < 0.0001:
		dir = Vector3.BACK
	else:
		dir = dir.normalized()
	global_position = at
	rotation = Vector3(0.0, atan2(dir.x, dir.z), 0.0)
	if is_inside_tree():
		PhysicsServer3D.body_set_state(get_rid(), PhysicsServer3D.BODY_STATE_TRANSFORM, global_transform)
		PhysicsServer3D.body_set_state(get_rid(), PhysicsServer3D.BODY_STATE_LINEAR_VELOCITY, Vector3.ZERO)
		PhysicsServer3D.body_set_state(get_rid(), PhysicsServer3D.BODY_STATE_ANGULAR_VELOCITY, Vector3.ZERO)
	for w in all_wheels:
		var wheel: WheelMount = w
		wheel.in_contact = false
		wheel.compression_m = 0.0
		wheel.prev_compression_m = 0.0
		wheel.normal_force_n = 0.0
		wheel.drive_force_n = 0.0
		wheel.lateral_force_n = 0.0
		wheel.slip_ratio = 0.0
		wheel.steer_angle = 0.0
	restore_charge()
	distance_m = 0.0
	peak_speed_kmh = 0.0
	traveled_time = 0.0
	inverted_time_s = 0.0
	current_slip_ratio = 0.0
	avg_compression_m = 0.0
	last_drive_force_n = 0.0
	last_position = at
	last_safe_position = at
	driving = true

func recover_rollover() -> void:
	linear_velocity = Vector3.ZERO
	angular_velocity = Vector3.ZERO
	var yaw := rotation.y if is_finite(rotation.y) else 0.0
	if not global_position.is_finite() or global_position.y < -30.0:
		global_position = last_safe_position + Vector3(0.0, 0.85, 0.0)
	else:
		global_position += Vector3(0.0, 0.85, 0.0)
	rotation = Vector3(0.0, yaw, 0.0)
	if is_inside_tree():
		PhysicsServer3D.body_set_state(get_rid(), PhysicsServer3D.BODY_STATE_TRANSFORM, global_transform)
		PhysicsServer3D.body_set_state(get_rid(), PhysicsServer3D.BODY_STATE_LINEAR_VELOCITY, Vector3.ZERO)
		PhysicsServer3D.body_set_state(get_rid(), PhysicsServer3D.BODY_STATE_ANGULAR_VELOCITY, Vector3.ZERO)
	inverted_time_s = 0.0
	last_position = global_position

func get_telemetry() -> Dictionary:
	var euler := global_transform.basis.get_euler()
	return {
		"speed_kmh": linear_velocity.length() * 3.6,
		"peak_speed_kmh": peak_speed_kmh,
		"distance_m": distance_m,
		"charge_units": battery_remaining,
		"charge_percent": 100.0 * battery_remaining / maxf(1.0, float(metrics.get("battery_units", 180.0))),
		"mass_kg": mass,
		"time_s": traveled_time,
		"wheel_contact": _wheel_contact_count(),
		"wheel_slip": snappedf(current_slip_ratio * 100.0, 0.1),
		"suspension_compression_m": snappedf(avg_compression_m, 0.001),
		"pitch_deg": snappedf(rad_to_deg(euler.x), 0.1),
		"roll_deg": snappedf(rad_to_deg(euler.z), 0.1),
		"drive_force_n": snappedf(last_drive_force_n, 1.0),
		"surface_kind": last_surface_kind,
		"com_y_m": snappedf(center_of_mass.y, 0.02),
		"boost_active": boost_active,
	}

func _wheel_contact_count() -> int:
	var count := 0
	for wheel in all_wheels:
		if (wheel as WheelMount).is_in_contact():
			count += 1
	return count

func _enforce_finite_motion() -> void:
	if not global_position.is_finite() or global_position.y < -30.0:
		recover_rollover()
		return
	if not linear_velocity.is_finite():
		linear_velocity = Vector3.ZERO
	elif linear_velocity.length() > 80.0:
		linear_velocity = linear_velocity.normalized() * 80.0
	if not angular_velocity.is_finite():
		angular_velocity = Vector3.ZERO
	elif angular_velocity.length() > 10.0:
		angular_velocity = angular_velocity.normalized() * 10.0

func _classify_surface(collider: Variant, hit_pos: Vector3) -> Dictionary:
	var cname := ""
	if collider is Node:
		cname = (collider as Node).name
	if cname.contains("TrialArena") or cname.contains("Workshop") or cname.contains("Bridge") or cname.contains("Road"):
		return {"kind": "stone", "grip": 1.08, "drag": 0.011}
	if hit_pos.y < -0.55:
		return {"kind": "ford", "grip": 0.65, "drag": 0.046}
	return {"kind": "valley", "grip": 0.90, "drag": 0.022}

func _update_debug_visuals(steer_angle: float) -> void:
	if debug_root == null or not force_overlay_enabled:
		return
	if com_marker != null:
		com_marker.position = center_of_mass
	for idx in range(all_wheels.size()):
		var w: WheelMount = all_wheels[idx]
		var sa: MeshInstance3D = susp_arrows[idx]
		var ta: MeshInstance3D = trac_arrows[idx]
		if not w.in_contact:
			sa.visible = false
			ta.visible = false
			continue
		sa.visible = true
		var s_len := clampf(w.normal_force_n / 4500.0, 0.15, 2.2)
		sa.scale = Vector3(1.0, s_len, 1.0)
		sa.position = w.position + Vector3(float(w.side) * 0.24, s_len * 0.5 + 0.16, 0.0)

		var t_len := clampf(absf(w.drive_force_n) / 2600.0, 0.0, 2.0)
		if t_len < 0.06:
			ta.visible = false
		else:
			ta.visible = true
			ta.scale = Vector3(1.0, t_len, 1.0)
			var dir_sign := 1.0 if w.drive_force_n >= 0.0 else -1.0
			ta.rotation = Vector3(dir_sign * PI * 0.5, steer_angle if w.use_as_steering else 0.0, 0.0)
			ta.position = w.position + Vector3(float(w.side) * 0.26, 0.10, dir_sign * t_len * 0.5)
			var t_mat := ta.material_override as StandardMaterial3D
			if t_mat != null:
				var c := Color("d36d5c") if w.slip_ratio > 0.30 else Color("edac52")
				t_mat.albedo_color = c
				t_mat.emission = c

func _physics_process(delta: float) -> void:
	_enforce_finite_motion()
	var dt := clampf(delta, 0.001, 0.05)
	var world := get_world_3d()
	var space := world.direct_space_state if world != null else null
	if space == null:
		return

	var throttle := 0.0
	var turn := 0.0
	var braking := true
	var want_boost := false
	if driving:
		if use_external_input:
			throttle = clampf(external_throttle, -0.55, 1.0)
			turn = clampf(external_steer, -1.0, 1.0)
			braking = external_brake
		else:
			throttle = Input.get_action_strength("wf_forward") - Input.get_action_strength("wf_backward") * 0.55
			turn = Input.get_action_strength("wf_left") - Input.get_action_strength("wf_right")
			braking = Input.is_action_pressed("wf_brake")
			want_boost = Input.is_action_pressed("wf_sprint") and throttle > 0.15 and not braking

	boost_active = driving and want_boost and battery_remaining > 2.0

	var speed := linear_velocity.length()
	if driving:
		if global_transform.basis.y.y < 0.35:
			inverted_time_s += dt
			if inverted_time_s >= 1.8:
				recover_rollover()
		else:
			inverted_time_s = 0.0
			if _wheel_contact_count() >= 2 and global_position.is_finite():
				last_safe_position = global_position
		traveled_time += dt
		distance_m += (global_position - last_position).length()
		peak_speed_kmh = maxf(peak_speed_kmh, speed * 3.6)
	last_position = global_position

	# Brake light feedback
	for entry in signal_lights:
		if int(entry["front"]) < 0:
			var lamp: MeshInstance3D = entry["node"]
			var lmat := lamp.material_override as StandardMaterial3D
			if lmat != null:
				lmat.emission_energy_multiplier = 2.0 if (braking and driving) or throttle < -0.1 else 0.35

	var steer_rate := 4.4 if absf(turn) > 0.05 else 6.0
	steering_input = move_toward(steering_input, turn, dt * steer_rate)
	var speed_steer_curve := clampf(1.0 - speed / 34.0, 0.30, 1.0)
	var base_steer := steering_input * float(metrics["turn_limit_rad"]) * speed_steer_curve

	var up_dir := global_transform.basis.y.normalized()
	var fwd_dir := global_transform.basis.z.normalized()
	var forward_speed := linear_velocity.dot(fwd_dir)
	var boost_speed_mult := 1.14 if boost_active else 1.0
	var engine_cap: float = float(metrics.get("speed_cap_mps", 24.0)) * boost_speed_mult
	var active_cap := engine_cap if throttle >= 0.0 else engine_cap * 0.55
	var dir_sign := 1.0 if throttle >= 0.0 else -1.0
	var drive_speed := maxf(0.0, forward_speed * dir_sign)
	var plateau := active_cap * 0.30
	var gear_factor := clampf(1.0 - maxf(0.0, drive_speed - plateau) / maxf(2.0, active_cap - plateau), 0.0, 1.0)

	var total_drive_n := 0.0
	if driving and battery_remaining > 0.1 and not braking:
		var boost_torque_mult := 1.32 if boost_active else 1.0
		total_drive_n = throttle * float(metrics["engine_force"]) * 13.5 * gear_factor * boost_torque_mult

	var k_wheel := float(metrics["suspension_stiffness"]) * 950.0
	var corner_mass := maxf(80.0, mass * 0.25)
	var c_comp := float(metrics["damping"]) * 1.95 * sqrt(k_wheel * corner_mass)
	var c_reb := float(metrics["damping"]) * 2.85 * sqrt(k_wheel * corner_mass)
	var tire_grip_factor := float(metrics["tire_grip"]) / 3.35
	var tire_roll_penalty := 1.0 + (float(metrics["wheel_radius_m"]) - 0.56) * 1.4
	var com_world := global_position + global_transform.basis * center_of_mass

	var contact_sum := 0
	var comp_sum := 0.0
	var slip_sum := 0.0
	var drive_sum := 0.0
	var surface_sample := "valley"
	var self_rid := get_rid()

	for idx in range(all_wheels.size()):
		var w: WheelMount = all_wheels[idx]
		var mount_world := global_transform * w.hardpoint_local
		var ray_len := w.wheel_rest_length + w.wheel_radius
		var query := PhysicsRayQueryParameters3D.create(mount_world, mount_world - up_dir * ray_len)
		query.exclude = [self_rid]
		query.collide_with_areas = false
		var hit := space.intersect_ray(query)

		# Ackermann inner/outer steering differentiation
		var wheel_steer := 0.0
		if w.use_as_steering:
			if absf(base_steer) > 0.01:
				var is_inner := (base_steer > 0.0 and w.side > 0) or (base_steer < 0.0 and w.side < 0)
				wheel_steer = base_steer * (1.10 if is_inner else 0.90)
			else:
				wheel_steer = base_steer
		w.steer_angle = wheel_steer

		if hit.is_empty():
			w.in_contact = false
			w.prev_compression_m = w.compression_m
			w.compression_m = move_toward(w.compression_m, 0.0, dt * 2.4)
			w.normal_force_n = 0.0
			w.drive_force_n = 0.0
			w.lateral_force_n = 0.0
			w.slip_ratio = 0.0
			w.position = w.hardpoint_local - Vector3(0.0, w.wheel_rest_length, 0.0)
		else:
			w.in_contact = true
			contact_sum += 1
			var hit_pos: Vector3 = hit["position"]
			var dist := mount_world.distance_to(hit_pos)
			var spring_len := clampf(dist - w.wheel_radius, 0.025, w.wheel_rest_length)
			var compression := clampf(w.wheel_rest_length - spring_len, 0.0, w.wheel_rest_length)
			w.prev_compression_m = w.compression_m
			w.compression_m = compression
			comp_sum += compression
			w.position = w.hardpoint_local - Vector3(0.0, spring_len, 0.0)

			var r_offset := hit_pos - com_world
			var vel_at_wheel := linear_velocity + angular_velocity.cross(r_offset)
			var v_up := clampf(vel_at_wheel.dot(up_dir), -14.0, 14.0)
			# Progressive hydraulic bump-stop near full compression prevents trampoline launches
			var bump_ratio := maxf(0.0, (compression / maxf(0.05, w.wheel_rest_length)) - 0.72) / 0.28
			var spring_force := k_wheel * compression * (1.0 + bump_ratio * bump_ratio * 1.6)
			var damp_coeff := c_comp if v_up < 0.0 else c_reb
			var f_normal := clampf(spring_force - damp_coeff * v_up, 0.0, mass * 24.0)
			w.normal_force_n = f_normal

			var susp_offset := global_transform.basis * Vector3(w.hardpoint_local.x, center_of_mass.y, w.hardpoint_local.z)
			apply_force(up_dir * f_normal, susp_offset)

			var surf := _classify_surface(hit.get("collider", null), hit_pos)
			w.surface_kind = str(surf["kind"])
			surface_sample = w.surface_kind
			var surface_grip := float(surf["grip"])
			var rolling_drag := float(surf["drag"]) * tire_roll_penalty

			var wheel_basis := global_transform.basis * Basis(Vector3.UP, w.steer_angle)
			var w_fwd := wheel_basis.z
			w_fwd = (w_fwd - up_dir * w_fwd.dot(up_dir)).normalized()
			var w_right := w_fwd.cross(up_dir).normalized()

			var v_long := vel_at_wheel.dot(w_fwd)
			var v_lat := vel_at_wheel.dot(w_right)

			var f_long_req := 0.0
			if not driving or braking:
				# Strong static/low-speed braking prevents slope creep when parked
				f_long_req = -clampf(v_long * mass * 4.2, -mass * 22.0, mass * 22.0) * 0.25
			else:
				var share := 0.35 if w.use_as_traction else 0.15
				f_long_req = total_drive_n * share - v_long * f_normal * rolling_drag * 0.08

			var lat_stiff := 4.8 + tire_grip_factor * 2.6
			var f_lat_req := -v_lat * corner_mass * lat_stiff
			var f_max := f_normal * tire_grip_factor * surface_grip * 1.22
			var req_vec := Vector2(f_long_req, f_lat_req)
			var slip := 0.0
			if f_max > 1.0:
				var load_ratio := req_vec.length() / f_max
				if load_ratio > 1.0:
					req_vec = req_vec.normalized() * f_max
					slip = clampf((load_ratio - 1.0) * 0.65, 0.05, 1.0)
				else:
					slip = clampf(absf(v_lat) / maxf(4.0, absf(v_long) + 2.0) * 0.4, 0.0, 0.35)
			else:
				req_vec = Vector2.ZERO
				slip = 1.0 if absf(throttle) > 0.1 else 0.0

			w.drive_force_n = req_vec.x
			w.lateral_force_n = req_vec.y
			w.slip_ratio = slip
			slip_sum += slip
			drive_sum += req_vec.x

			var traction_offset := global_transform.basis * Vector3(w.hardpoint_local.x, center_of_mass.y - 0.18, w.hardpoint_local.z)
			apply_force(w_fwd * req_vec.x + w_right * req_vec.y, traction_offset)

		# Animate visual tire spin, steer, and articulated suspension A-arm + coil compression
		if w.visual_pivot != null:
			w.visual_pivot.rotation.y = w.steer_angle
			var visual_speed := forward_speed if w.in_contact else forward_speed * 0.4 + throttle * 4.0
			w.spin_angle = fmod(w.spin_angle + (visual_speed / maxf(0.25, w.wheel_radius)) * dt, TAU)
			var spin_node := w.visual_pivot.get_node_or_null("SpinPivot") as Node3D
			if spin_node != null:
				spin_node.rotation.x = w.spin_angle
		if w.arm_pivot != null:
			var arm_tilt := clampf((w.position.y - 0.56) * 1.6, -0.55, 0.45)
			w.arm_pivot.rotation.z = float(w.side) * arm_tilt
		if w.coil_mesh != null:
			var rest := maxf(0.08, w.wheel_rest_length)
			var comp_frac := clampf(w.compression_m / rest, 0.0, 0.95)
			w.coil_mesh.scale.y = lerpf(1.08, 0.58, comp_frac)

	# Per-axle anti-roll bar stabilization
	var antiroll_k := float(metrics["suspension_stiffness"]) * 380.0
	for pair in [[0, 2], [1, 3]]:
		var wl: WheelMount = all_wheels[pair[0]]
		var wr: WheelMount = all_wheels[pair[1]]
		if wl.in_contact or wr.in_contact:
			var diff := wl.compression_m - wr.compression_m
			var anti := diff * antiroll_k
			if wl.in_contact:
				apply_force(-up_dir * anti, global_transform.basis * Vector3(wl.hardpoint_local.x, center_of_mass.y, wl.hardpoint_local.z))
			if wr.in_contact:
				apply_force(up_dir * anti, global_transform.basis * Vector3(wr.hardpoint_local.x, center_of_mass.y, wr.hardpoint_local.z))

	# Clean static hill-hold when parked, braking, or coasted to a stop on slopes (honest to tire grip limit)
	var auto_hold := driving and absf(throttle) < 0.05 and not braking and speed < 0.55
	if (not driving or braking or auto_hold) and contact_sum >= 2 and speed < 1.2:
		var grav_mag := float(ProjectSettings.get_setting("physics/3d/default_gravity", 20.0))
		var grav_force := Vector3(0.0, -grav_mag * mass, 0.0)
		var plane_hold := -(grav_force - up_dir * grav_force.dot(up_dir))
		var damping_hold := -(linear_velocity - up_dir * linear_velocity.dot(up_dir)) * mass * 14.0
		var hold_req := plane_hold + damping_hold
		var total_normal := 0.0
		for w in all_wheels:
			total_normal += (w as WheelMount).normal_force_n
		var hold_cap := total_normal * tire_grip_factor * 1.1
		if hold_req.length() > hold_cap and hold_cap > 1.0:
			hold_req = hold_req.normalized() * hold_cap
		apply_central_force(hold_req)
		if speed < 0.25:
			angular_velocity *= 0.75

	avg_compression_m = comp_sum / float(maxi(1, contact_sum)) if contact_sum > 0 else 0.0
	current_slip_ratio = slip_sum / float(maxi(1, contact_sum)) if contact_sum > 0 else 0.0
	last_drive_force_n = drive_sum
	last_surface_kind = surface_sample

	if driving and absf(throttle) > 0.05 and battery_remaining > 0.0:
		var drain_mult := (1.65 if boost_active else 1.0) * efficiency_multiplier
		battery_remaining = maxf(0.0, battery_remaining - dt * float(metrics["drain_factor"]) * drain_mult * (0.35 + 1.2 * absf(throttle) + speed * 0.023))
	elif solar_trickle_enabled and battery_remaining < battery_start:
		battery_remaining = minf(battery_start, battery_remaining + dt * (2.6 if not driving else 0.9))
	if running_lamp != null:
		running_lamp.visible = battery_remaining > 0.1
	if battery_strip_mesh != null:
		var bmat := battery_strip_mesh.material_override as StandardMaterial3D
		if bmat != null:
			bmat.emission = Color("8ef7ff") if boost_active else Color("78f2cf")
			bmat.emission_energy_multiplier = 2.4 if boost_active else (0.85 if battery_remaining > 1.0 else 0.1)
	if _dust_particles != null:
		var spray_on := driving and contact_sum >= 1 and ((current_slip_ratio > 0.24 and speed > 2.2) or (last_surface_kind == "ford" and speed > 1.5) or boost_active)
		_dust_particles.emitting = spray_on
		var dmat := (_dust_particles.mesh as SphereMesh).material as StandardMaterial3D
		if dmat != null:
			dmat.albedo_color = Color("bfe9e4", 0.50) if last_surface_kind == "ford" else Color("cfc4ac", 0.40)

	_update_debug_visuals(base_steer)
	_enforce_finite_motion()
