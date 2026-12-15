extends Node3D
class_name GenesisPhysicsAssembly

# Compiles a GenesisMachineGraph into live Godot RigidBody3D clusters and real Joint3D constraints.
# Enforces Pi 4B Explorer physics budgets and finite-velocity anti-explosion clamping.

const CATALOG := preload("res://scripts/part_catalog.gd")
const GRAPH := preload("res://scripts/machine_graph.gd")

const MAX_LINEAR_SPEED := 40.0
const MAX_ANGULAR_SPEED := 30.0
const MAX_WORLD_POS := 2500.0

const BUDGETS := {
	"explorer": {"max_bodies": 24, "max_joints": 16, "max_parts": 120},
	"creator": {"max_bodies": 64, "max_joints": 48, "max_parts": 300},
	"ultra": {"max_bodies": 96, "max_joints": 64, "max_parts": 300},
}

var bodies: Array[RigidBody3D] = []
var joints: Array[Joint3D] = []
var node_to_body: Dictionary = {}
var last_compile_report: Dictionary = {}
var active_profile: String = "creator"
var sim_drive_dir: float = 1.0
var _hydraulic_drives: Array[Dictionary] = []
var _motor_drives: Array[Dictionary] = []

static func budget_for(profile: String) -> Dictionary:
	return BUDGETS.get(profile, BUDGETS["creator"]).duplicate(true)

static func _detail_box(parent: Node3D, sz: Vector3, at: Vector3, mat: Material, rot: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = sz
	bm.material = mat
	mi.mesh = bm
	mi.position = at
	mi.rotation = rot
	parent.add_child(mi)
	return mi

static func _detail_cyl(parent: Node3D, r: float, h: float, at: Vector3, mat: Material, rot: Vector3 = Vector3.ZERO, segs: int = 12) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = r
	cm.bottom_radius = r
	cm.height = h
	cm.radial_segments = segs
	cm.material = mat
	mi.mesh = cm
	mi.position = at
	mi.rotation = rot
	parent.add_child(mi)
	return mi

static func create_part_mesh(catalog_id: String, dims: Vector3, legacy_kind: int = -1, powered_lit: bool = false) -> MeshInstance3D:
	var spec := CATALOG.legacy_part_spec(legacy_kind) if legacy_kind >= 0 else CATALOG.get_part(catalog_id)
	if spec.is_empty():
		spec = CATALOG.get_part(catalog_id)
	var color_hex := str(spec.get("color_hex", "668aa5"))
	var mat_id := str(spec.get("material_id", "steel"))
	var shape_kind := str(spec.get("shape_kind", "box"))

	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(color_hex)
	mat.metallic = 0.60 if mat_id in ["steel", "copper"] else 0.0
	mat.roughness = 0.18 if mat_id == "glass" else (0.86 if mat_id in ["stone", "wood"] else 0.44)
	if mat_id == "glass":
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		mat.albedo_color.a = 0.56
	if catalog_id == "power.lamp" or legacy_kind == 5:
		mat.emission_enabled = true
		mat.emission = Color(color_hex)
		mat.emission_energy_multiplier = 1.6 if powered_lit else 0.85

	var iron_mat := StandardMaterial3D.new()
	iron_mat.albedo_color = Color("283842")
	iron_mat.metallic = 0.68
	iron_mat.roughness = 0.42

	var brass_mat := StandardMaterial3D.new()
	brass_mat.albedo_color = Color("e3b366")
	brass_mat.metallic = 0.78
	brass_mat.roughness = 0.28

	var root_mesh := MeshInstance3D.new()
	match shape_kind:
		"wheel":
			var rad: float = minf(dims.x, dims.y) * 0.5
			var cyl := CylinderMesh.new()
			cyl.top_radius = rad
			cyl.bottom_radius = rad
			cyl.height = dims.z
			cyl.radial_segments = 20
			cyl.material = mat
			root_mesh.mesh = cyl
			root_mesh.rotation.x = PI * 0.5
			# Copper hub + spoke crossbars + outer axle ring (rotated back into wheel local)
			var hub := _detail_cyl(root_mesh, rad * 0.48, dims.z + 0.03, Vector3.ZERO, brass_mat, Vector3.ZERO, 14)
			hub.name = "WheelCopperHub"
			for si in range(2):
				var spoke := _detail_box(root_mesh, Vector3(rad * 1.65, dims.z + 0.04, rad * 0.22), Vector3.ZERO, brass_mat)
				spoke.rotation.y = float(si) * PI * 0.5
		"rotor":
			var hub := CylinderMesh.new()
			hub.top_radius = 0.14
			hub.bottom_radius = 0.14
			hub.height = dims.z
			hub.radial_segments = 12
			hub.material = mat
			root_mesh.mesh = hub
			root_mesh.rotation.x = PI * 0.5
			var blade_mat := StandardMaterial3D.new()
			blade_mat.albedo_color = Color("d79a59")
			blade_mat.metallic = 0.55
			blade_mat.roughness = 0.34
			for angle in [0.0, PI * 0.5]:
				var blade := _detail_box(root_mesh, Vector3(1.6, 0.08, 0.20), Vector3.ZERO, blade_mat)
				blade.rotation.y = angle
			_detail_cyl(root_mesh, 0.20, dims.z + 0.04, Vector3.ZERO, brass_mat, Vector3.ZERO, 12)
		"gear":
			var gear_cyl := CylinderMesh.new()
			gear_cyl.top_radius = dims.x * 0.45
			gear_cyl.bottom_radius = dims.x * 0.45
			gear_cyl.height = dims.y
			gear_cyl.radial_segments = 14
			gear_cyl.material = mat
			root_mesh.mesh = gear_cyl
			for i in range(6):
				var t := _detail_box(root_mesh, Vector3(dims.x * 1.04, dims.y * 0.78, 0.09), Vector3.ZERO, brass_mat)
				t.rotation.y = float(i) * PI / 6.0
			_detail_cyl(root_mesh, dims.x * 0.16, dims.y + 0.04, Vector3.ZERO, iron_mat, Vector3.ZERO, 10)
		"motor":
			var mbox := BoxMesh.new()
			mbox.size = Vector3(dims.x * 0.92, dims.y * 0.92, dims.z * 0.92)
			mbox.material = mat
			root_mesh.mesh = mbox
			var cmat := StandardMaterial3D.new()
			cmat.albedo_color = Color("59f1d4")
			cmat.emission_enabled = true
			cmat.emission = Color("59f1d4")
			cmat.emission_energy_multiplier = 0.75 if powered_lit else 0.45
			_detail_cyl(root_mesh, dims.x * 0.29, dims.z + 0.09, Vector3.ZERO, cmat, Vector3(PI * 0.5, 0, 0), 12)
			for fy in [-dims.y * 0.28, 0.0, dims.y * 0.28]:
				_detail_box(root_mesh, Vector3(dims.x * 1.02, 0.05, dims.z * 0.74), Vector3(0, fy, 0), iron_mat)
		"hinge":
			var hbox := BoxMesh.new()
			hbox.size = Vector3(dims.x, dims.y * 0.72, dims.z)
			hbox.material = mat
			root_mesh.mesh = hbox
			_detail_cyl(root_mesh, dims.x * 0.24, dims.z + 0.09, Vector3.ZERO, brass_mat, Vector3(PI * 0.5, 0, 0), 12)
		"spring":
			var sbox := BoxMesh.new()
			sbox.size = Vector3(dims.x, dims.y * 0.16, dims.z)
			sbox.material = mat
			root_mesh.mesh = sbox
			for offset_y in [-dims.y * 0.38, -dims.y * 0.14, dims.y * 0.14, dims.y * 0.38]:
				_detail_cyl(root_mesh, dims.x * 0.46, 0.09, Vector3(0, offset_y, 0), brass_mat, Vector3.ZERO, 12)
			_detail_cyl(root_mesh, dims.x * 0.16, dims.y * 0.92, Vector3.ZERO, iron_mat, Vector3.ZERO, 10)
		"slider":
			var rail := BoxMesh.new()
			rail.size = Vector3(dims.x * 0.72, dims.y, dims.z * 0.72)
			rail.material = mat
			root_mesh.mesh = rail
			_detail_cyl(root_mesh, dims.x * 0.22, dims.y * 1.06, Vector3.ZERO, brass_mat, Vector3.ZERO, 10)
		_:
			var box := BoxMesh.new()
			box.size = dims
			box.material = mat
			root_mesh.mesh = box
			# Subtle crafted framing details on structural beams, foundations, and windows
			if mat_id == "wood" and dims.x >= 1.5:
				for sx in [-dims.x * 0.44, dims.x * 0.44]:
					_detail_box(root_mesh, Vector3(0.14, dims.y + 0.03, dims.z + 0.03), Vector3(sx, 0, 0), iron_mat)
			elif mat_id == "stone" and dims.y >= 0.6:
				_detail_box(root_mesh, Vector3(dims.x * 1.04, dims.y * 0.22, dims.z * 1.04), Vector3(0, -dims.y * 0.40, 0), iron_mat)
			elif mat_id == "glass":
				_detail_box(root_mesh, Vector3(dims.x + 0.04, 0.09, dims.z + 0.06), Vector3(0, dims.y * 0.48, 0), iron_mat)
				_detail_box(root_mesh, Vector3(dims.x + 0.04, 0.09, dims.z + 0.06), Vector3(0, -dims.y * 0.48, 0), iron_mat)
			elif catalog_id == "power.battery":
				_detail_box(root_mesh, Vector3(dims.x * 1.04, 0.09, dims.z * 1.04), Vector3(0, dims.y * 0.36, 0), brass_mat)
				_detail_cyl(root_mesh, 0.08, 0.14, Vector3(-dims.x * 0.22, dims.y * 0.52, 0), brass_mat, Vector3.ZERO, 8)
				_detail_cyl(root_mesh, 0.08, 0.14, Vector3(dims.x * 0.22, dims.y * 0.52, 0), iron_mat, Vector3.ZERO, 8)
	return root_mesh

static func create_collision_shape(catalog_id: String, dims: Vector3) -> CollisionShape3D:
	var col := CollisionShape3D.new()
	var spec := CATALOG.get_part(catalog_id)
	var shape_kind := str(spec.get("shape_kind", "box"))
	if shape_kind == "wheel":
		var cyl := CylinderShape3D.new()
		cyl.radius = minf(dims.x, dims.y) * 0.5
		cyl.height = dims.z
		col.shape = cyl
		col.rotation.x = PI * 0.5
	else:
		var box := BoxShape3D.new()
		box.size = dims
		col.shape = box
	return col

func set_drive_direction(dir_sign: float) -> void:
	sim_drive_dir = clampf(dir_sign, -1.0, 1.0)

func clear_simulation() -> void:
	for j in joints:
		if is_instance_valid(j):
			if j.get_parent() == self:
				remove_child(j)
			j.queue_free()
	joints.clear()
	for b in bodies:
		if is_instance_valid(b):
			if b.get_parent() == self:
				remove_child(b)
			b.queue_free()
	bodies.clear()
	node_to_body.clear()
	_hydraulic_drives.clear()
	_motor_drives.clear()
	sim_drive_dir = 1.0

func compile(graph: GenesisMachineGraph, profile: String = "creator") -> Dictionary:
	clear_simulation()
	active_profile = profile
	if graph == null or graph.node_count() == 0:
		last_compile_report = {"ok": false, "reason": "MachineGraph is empty", "bodies": 0, "joints": 0, "budget_exceeded": false}
		return last_compile_report

	var clusters := graph.rigid_clusters()
	var non_rigid_edges: Array[Dictionary] = []
	for e in graph.edges:
		var et := str(e.get("edge_type", "rigid"))
		if et != "rigid" and et != "electric":
			non_rigid_edges.append(e)

	var budget := budget_for(profile)
	if graph.node_count() > int(budget["max_parts"]) or clusters.size() > int(budget["max_bodies"]) or non_rigid_edges.size() > int(budget["max_joints"]):
		last_compile_report = {
			"ok": false,
			"budget_exceeded": true,
			"bodies": clusters.size(),
			"joints": non_rigid_edges.size(),
			"reason": "Physics budget exceeded for %s (%d/%d bodies, %d/%d joints, %d/%d parts)" % [
				profile.to_upper(),
				clusters.size(), int(budget["max_bodies"]),
				non_rigid_edges.size(), int(budget["max_joints"]),
				graph.node_count(), int(budget["max_parts"]),
			],
		}
		return last_compile_report

	var powered := graph.has_power_source()
	var wheel_phys := PhysicsMaterial.new()
	wheel_phys.friction = 1.35
	wheel_phys.bounce = 0.04
	var struct_phys := PhysicsMaterial.new()
	struct_phys.friction = 0.72
	struct_phys.bounce = 0.04

	# Spawn one RigidBody3D per rigid cluster, centered on exact mass-weighted cluster COM.
	for ci in range(clusters.size()):
		var comp: Array = clusters[ci]
		var total_mass := 0.0
		var weighted_pos := Vector3.ZERO
		var cluster_anchored := false
		var has_wheel := false
		for nid in comp:
			var n := graph.get_node(str(nid))
			var m := maxf(0.1, float(n.get("mass_kg", 1.0)))
			var xform := GRAPH.node_transform(n)
			total_mass += m
			weighted_pos += xform.origin * m
			if bool(n.get("anchored", false)):
				cluster_anchored = true
			if str(n.get("catalog_id", "")).begins_with("wheel."):
				has_wheel = true
		var com := (weighted_pos / total_mass) if total_mass > 0.0 else Vector3.ZERO

		var body := RigidBody3D.new()
		body.name = "SimCluster_%02d" % ci
		body.mass = clampf(total_mass, 0.2, 50000.0)
		body.center_of_mass_mode = RigidBody3D.CENTER_OF_MASS_MODE_CUSTOM
		body.center_of_mass = Vector3.ZERO
		body.physics_material_override = wheel_phys if has_wheel else struct_phys
		body.can_sleep = false
		body.linear_damp = 0.05
		body.angular_damp = 0.08
		body.collision_layer = 1
		body.collision_mask = 1
		if cluster_anchored:
			body.freeze_mode = RigidBody3D.FREEZE_MODE_STATIC
			body.freeze = true
		add_child(body)
		body.global_position = com

		for nid in comp:
			var n := graph.get_node(str(nid))
			var nx := GRAPH.node_transform(n)
			var dims := GRAPH.node_dimensions(n)
			var cid := str(n["catalog_id"])
			var lkind := int(n.get("legacy_kind", -1))

			var col := create_collision_shape(cid, dims)
			col.transform = Transform3D(nx.basis, nx.origin - com)
			body.add_child(col)

			var vis := create_part_mesh(cid, dims, lkind, powered)
			vis.transform = Transform3D(nx.basis, nx.origin - com)
			body.add_child(vis)

			node_to_body[str(nid)] = body
		bodies.append(body)

	# Spawn real Godot Joint3D constraints for non-rigid edges.
	for e in non_rigid_edges:
		var fn := str(e["from_node"])
		var tn := str(e["to_node"])
		var body_a: RigidBody3D = node_to_body.get(fn, null)
		var body_b: RigidBody3D = node_to_body.get(tn, null)
		if body_a == null or body_b == null or body_a == body_b:
			continue

		var na := graph.get_node(fn)
		var nb := graph.get_node(tn)
		var xa := GRAPH.node_transform(na)
		var xb := GRAPH.node_transform(nb)
		var sa := GRAPH.node_socket(na, str(e["from_socket"]))
		var sb := GRAPH.node_socket(nb, str(e["to_socket"]))

		var pos_a := xa.origin
		if not sa.is_empty():
			var pa: Array = sa.get("position_m", [0, 0, 0])
			pos_a = xa.origin + xa.basis * Vector3(float(pa[0]), float(pa[1]), float(pa[2]))
		var pos_b := xb.origin
		if not sb.is_empty():
			var pb: Array = sb.get("position_m", [0, 0, 0])
			pos_b = xb.origin + xb.basis * Vector3(float(pb[0]), float(pb[1]), float(pb[2]))
		var anchor_world := (pos_a + pos_b) * 0.5

		var ax_arr: Array = e.get("axis_local", [0, 0, 1])
		var axis_local := Vector3(float(ax_arr[0]), float(ax_arr[1]), float(ax_arr[2]))
		var axis_world := (xa.basis * axis_local).normalized()
		if axis_world.length_squared() < 0.001:
			axis_world = Vector3.BACK

		var et := str(e.get("edge_type", "hinge"))
		var joint := _build_joint(et, e, anchor_world, axis_world, body_a, body_b, powered)
		if joint != null:
			joints.append(joint)

	last_compile_report = {
		"ok": true,
		"budget_exceeded": false,
		"bodies": bodies.size(),
		"joints": joints.size(),
		"powered": powered,
		"reason": "Compiled %d rigid clusters and %d real constraints (%s)" % [bodies.size(), joints.size(), profile],
	}
	return last_compile_report

func _basis_with_z(z_dir: Vector3) -> Basis:
	var z := z_dir.normalized()
	var ref_up := Vector3.UP if absf(z.dot(Vector3.UP)) < 0.94 else Vector3.RIGHT
	var x := ref_up.cross(z).normalized()
	var y := z.cross(x).normalized()
	return Basis(x, y, z)

func _basis_with_y(y_dir: Vector3) -> Basis:
	var y := y_dir.normalized()
	var ref_fwd := Vector3.BACK if absf(y.dot(Vector3.BACK)) < 0.94 else Vector3.RIGHT
	var x := y.cross(ref_fwd).normalized()
	var z := x.cross(y).normalized()
	return Basis(x, y, z)

func _build_joint(
	edge_type: String,
	edge: Dictionary,
	anchor_world: Vector3,
	axis_world: Vector3,
	body_a: RigidBody3D,
	body_b: RigidBody3D,
	powered: bool
) -> Joint3D:
	match edge_type:
		"hinge", "axle", "gear", "belt":
			var hj := HingeJoint3D.new()
			hj.name = "Joint_%s_%s" % [edge_type, str(edge.get("id", "j"))]
			hj.transform = Transform3D(_basis_with_z(axis_world), anchor_world)
			hj.exclude_nodes_from_collision = true
			hj.set_flag(HingeJoint3D.FLAG_USE_LIMIT, false)
			if bool(edge.get("motor_enabled", false)):
				var boost := 1.0 if powered else 0.55
				var target_vel := float(edge.get("motor_target_vel", 6.0)) * boost
				var mass_scale := clampf((body_a.mass + body_b.mass) * 1.1, 35.0, 240.0)
				var max_imp := maxf(float(edge.get("motor_max_torque", 35.0)), mass_scale) * boost
				hj.set_flag(HingeJoint3D.FLAG_ENABLE_MOTOR, true)
				hj.set_param(HingeJoint3D.PARAM_MOTOR_TARGET_VELOCITY, target_vel * sim_drive_dir)
				hj.set_param(HingeJoint3D.PARAM_MOTOR_MAX_IMPULSE, max_imp)
				_motor_drives.append({"joint": hj, "target_vel": target_vel, "max_impulse": max_imp})
			add_child(hj)
			hj.node_a = hj.get_path_to(body_a)
			hj.node_b = hj.get_path_to(body_b)
			return hj
		"spring", "slider", "hydraulic":
			var gj := Generic6DOFJoint3D.new()
			gj.name = "Joint_%s_%s" % [edge_type, str(edge.get("id", "j"))]
			gj.transform = Transform3D(_basis_with_y(axis_world), anchor_world)
			gj.exclude_nodes_from_collision = true
			for axis_flag in [
				Generic6DOFJoint3D.FLAG_ENABLE_ANGULAR_LIMIT,
				Generic6DOFJoint3D.FLAG_ENABLE_LINEAR_LIMIT,
			]:
				gj.set_flag_x(axis_flag, true)
				gj.set_flag_y(axis_flag, true)
				gj.set_flag_z(axis_flag, true)
			gj.set_param_x(Generic6DOFJoint3D.PARAM_ANGULAR_LOWER_LIMIT, 0.0)
			gj.set_param_x(Generic6DOFJoint3D.PARAM_ANGULAR_UPPER_LIMIT, 0.0)
			gj.set_param_y(Generic6DOFJoint3D.PARAM_ANGULAR_LOWER_LIMIT, 0.0)
			gj.set_param_y(Generic6DOFJoint3D.PARAM_ANGULAR_UPPER_LIMIT, 0.0)
			gj.set_param_z(Generic6DOFJoint3D.PARAM_ANGULAR_LOWER_LIMIT, 0.0)
			gj.set_param_z(Generic6DOFJoint3D.PARAM_ANGULAR_UPPER_LIMIT, 0.0)
			gj.set_param_x(Generic6DOFJoint3D.PARAM_LINEAR_LOWER_LIMIT, 0.0)
			gj.set_param_x(Generic6DOFJoint3D.PARAM_LINEAR_UPPER_LIMIT, 0.0)
			gj.set_param_z(Generic6DOFJoint3D.PARAM_LINEAR_LOWER_LIMIT, 0.0)
			gj.set_param_z(Generic6DOFJoint3D.PARAM_LINEAR_UPPER_LIMIT, 0.0)
			if edge_type == "spring":
				gj.set_param_y(Generic6DOFJoint3D.PARAM_LINEAR_LOWER_LIMIT, -0.6)
				gj.set_param_y(Generic6DOFJoint3D.PARAM_LINEAR_UPPER_LIMIT, 0.3)
				gj.set_flag_y(Generic6DOFJoint3D.FLAG_ENABLE_LINEAR_SPRING, true)
				gj.set_param_y(Generic6DOFJoint3D.PARAM_LINEAR_SPRING_STIFFNESS, maxf(200.0, float(edge.get("stiffness", 1400.0))))
				gj.set_param_y(Generic6DOFJoint3D.PARAM_LINEAR_SPRING_DAMPING, maxf(10.0, float(edge.get("damping", 45.0))))
				gj.set_param_y(Generic6DOFJoint3D.PARAM_LINEAR_SPRING_EQUILIBRIUM_POINT, 0.0)
			else:
				gj.set_param_y(Generic6DOFJoint3D.PARAM_LINEAR_LOWER_LIMIT, -0.5)
				gj.set_param_y(Generic6DOFJoint3D.PARAM_LINEAR_UPPER_LIMIT, 1.0)
				gj.set_param_y(Generic6DOFJoint3D.PARAM_LINEAR_DAMPING, 4.0)
			add_child(gj)
			gj.node_a = gj.get_path_to(body_a)
			gj.node_b = gj.get_path_to(body_b)
			if edge_type == "hydraulic" and bool(edge.get("motor_enabled", false)):
				var hboost := 1.0 if powered else 0.55
				_hydraulic_drives.append({
					"joint": gj,
					"body_a": body_a,
					"body_b": body_b,
					"target_vel": 0.9 * hboost,
					"max_force": 850.0 * hboost,
				})
			return gj
		_:
			var pj := PinJoint3D.new()
			pj.name = "Joint_rope_%s" % str(edge.get("id", "j"))
			pj.position = anchor_world
			pj.exclude_nodes_from_collision = true
			add_child(pj)
			pj.node_a = pj.get_path_to(body_a)
			pj.node_b = pj.get_path_to(body_b)
			return pj

func _physics_process(_delta: float) -> void:
	for md in _motor_drives:
		var hj: HingeJoint3D = md.get("joint", null)
		if is_instance_valid(hj):
			hj.set_param(HingeJoint3D.PARAM_MOTOR_TARGET_VELOCITY, float(md.get("target_vel", 6.0)) * sim_drive_dir)
			hj.set_param(HingeJoint3D.PARAM_MOTOR_MAX_IMPULSE, float(md.get("max_impulse", 45.0)) if absf(sim_drive_dir) > 0.01 else 15.0)

	for hd in _hydraulic_drives:
		var j: Joint3D = hd.get("joint", null)
		var ba: RigidBody3D = hd.get("body_a", null)
		var bb: RigidBody3D = hd.get("body_b", null)
		if not is_instance_valid(j) or not is_instance_valid(ba) or not is_instance_valid(bb):
			continue
		var axis_w := j.global_transform.basis.y.normalized()
		var rel_vel := (bb.linear_velocity - ba.linear_velocity).dot(axis_w)
		var target_vel := float(hd.get("target_vel", 0.9)) * sim_drive_dir
		var max_f := float(hd.get("max_force", 850.0))
		var grav_mag := float(ProjectSettings.get_setting("physics/3d/default_gravity", 20.0))
		var grav_comp := maxf(0.0, axis_w.y) * bb.mass * grav_mag
		var force_mag := clampf(grav_comp + (target_vel - rel_vel) * bb.mass * 12.0, -max_f, max_f)
		var f_vec := axis_w * force_mag
		if not bb.freeze:
			bb.apply_central_force(f_vec)
		if not ba.freeze:
			ba.apply_central_force(-f_vec)

	for b in bodies:
		if not is_instance_valid(b) or b.freeze:
			continue
		if not b.linear_velocity.is_finite():
			b.linear_velocity = Vector3.ZERO
		elif b.linear_velocity.length() > MAX_LINEAR_SPEED:
			b.linear_velocity = b.linear_velocity.normalized() * MAX_LINEAR_SPEED
		if not b.angular_velocity.is_finite():
			b.angular_velocity = Vector3.ZERO
		elif b.angular_velocity.length() > MAX_ANGULAR_SPEED:
			b.angular_velocity = b.angular_velocity.normalized() * MAX_ANGULAR_SPEED
		if not b.global_position.is_finite() or b.global_position.length() > MAX_WORLD_POS:
			b.linear_velocity = Vector3.ZERO
			b.angular_velocity = Vector3.ZERO

func all_finite() -> bool:
	for b in bodies:
		if not is_instance_valid(b):
			continue
		if not b.global_position.is_finite() or not b.linear_velocity.is_finite() or not b.angular_velocity.is_finite():
			return false
	return true
