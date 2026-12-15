extends Node3D
class_name GenesisWorldBuilder

signal part_placed(part_name: String)
signal simulation_changed(is_simulating: bool, summary: Dictionary)

const PARTS: Array[String] = ["Timber", "Stone", "Steel", "Glass", "Copper", "Energy"]
const COLORS: Array[Color] = [Color("ae8158"), Color("9aa5a1"), Color("668aa5"), Color("bce8de"), Color("d79a59"), Color("59f1d4")]
const MAX_PARTS := 300
const MAX_UNDO := 100
const SNAP_M := 0.5

const SCAN := preload("res://scripts/assembly_scan.gd")
const CATALOG := preload("res://scripts/part_catalog.gd")
const GRAPH := preload("res://scripts/machine_graph.gd")
const SNAP := preload("res://scripts/snap_solver.gd")
const PHYS := preload("res://scripts/physics_assembly.gd")
const BLUEPRINTS := preload("res://scripts/invention_blueprints.gd")

var active: bool = false
var selected: int = 0
var selected_catalog_id: String = "struct.beam.wood"
var using_catalog_mode: bool = false
var selected_category: String = "all"
var yaw_steps: int = 0
var pitch_steps: int = 0
var snap_enabled: bool = true
var simulating: bool = false
var quality_profile: String = "creator"
var unlocked_parts_filter: Dictionary = {}
var sim_verified: bool = false
var active_blueprint_id: String = "bp_workshop_drive"
var blueprint_guide_visible: bool = false
var _blueprint_guide_node: Node3D

var ghost: MeshInstance3D
var ghost_shape: Node3D
var ghost_sockets: Node3D
var _aim_grid_ring: MeshInstance3D
var _ghost_mat: StandardMaterial3D
var camera: Camera3D
var parts_root: Node3D
var physics_assembly: GenesisPhysicsAssembly

var placed: Array[Dictionary] = []
var graph: GenesisMachineGraph
var undo_stack: Array[Dictionary] = []
var redo_stack: Array[Dictionary] = []
var _last_undo_cost: Dictionary = {}

var preview_legal: bool = false
var aim_status: String = "NO_SURFACE"
var why_not: String = ""
var exclude_rids: Array[RID] = []

var _pending_edges: Array[Dictionary] = []
var _pending_anchored: bool = false
var _pending_xform: Transform3D = Transform3D.IDENTITY
var _has_aim_solution: bool = false
var _node_to_scene: Dictionary = {}
var _scene_to_node_id: Dictionary = {}

func _ready() -> void:
	graph = GRAPH.new()
	parts_root = Node3D.new()
	parts_root.name = "SavedMachineAssemblies"
	add_child(parts_root)

	physics_assembly = PHYS.new()
	physics_assembly.name = "SimulatedMachineAssembly"
	add_child(physics_assembly)

	ghost = MeshInstance3D.new()
	ghost.name = "BuildProjection"
	add_child(ghost)
	_ghost_mat = StandardMaterial3D.new()
	_ghost_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_ghost_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	ghost_shape = Node3D.new()
	ghost_shape.name = "GhostShapeVisual"
	ghost.add_child(ghost_shape)
	ghost_sockets = Node3D.new()
	ghost_sockets.name = "GhostSocketMarkers"
	ghost.add_child(ghost_sockets)

	_aim_grid_ring = MeshInstance3D.new()
	_aim_grid_ring.name = "BuildAimGridRing"
	var ring_quad := QuadMesh.new()
	ring_quad.size = Vector2(3.6, 3.6)
	ring_quad.orientation = QuadMesh.FACE_Y
	var grid_sh := Shader.new()
	grid_sh.code = """
shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled;
uniform vec4 grid_color : source_color = vec4(0.51, 0.91, 0.78, 0.85);
void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float r = length(p);
	float ring = smoothstep(0.96, 0.92, r) * smoothstep(0.84, 0.88, r);
	vec2 g = abs(fract(UV * 6.0 - 0.5) - 0.5) / 0.04;
	float grid = 1.0 - min(min(g.x, g.y), 1.0);
	float fade = smoothstep(0.95, 0.15, r);
	ALBEDO = grid_color.rgb;
	ALPHA = clamp((ring * 0.85 + grid * 0.25 * fade) * grid_color.a, 0.0, 0.9);
}
"""
	var grid_mat := ShaderMaterial.new()
	grid_mat.shader = grid_sh
	_aim_grid_ring.mesh = ring_quad
	_aim_grid_ring.material_override = grid_mat
	_aim_grid_ring.visible = false
	add_child(_aim_grid_ring)

	_update_ghost()
	ghost.visible = false

func current_part_spec() -> Dictionary:
	if using_catalog_mode:
		var spec := CATALOG.get_part(selected_catalog_id)
		if not spec.is_empty():
			return spec
	return CATALOG.legacy_part_spec(selected)

func current_part_label() -> String:
	if using_catalog_mode:
		var spec := CATALOG.get_part(selected_catalog_id)
		if not spec.is_empty():
			return str(spec["name"])
	return PARTS[selected]

func current_part_cost() -> Dictionary:
	var spec := current_part_spec()
	if using_catalog_mode:
		return {
			"resource": str(spec.get("resource", "alloy")),
			"cost": int(spec.get("cost_int", 1)),
		}
	return {
		"resource": str(spec.get("legacy_resource", "timber")),
		"cost": 1,
	}

func _part_size(kind: int = -1) -> Vector3:
	if kind == -1 and using_catalog_mode:
		var spec := CATALOG.get_part(selected_catalog_id)
		if not spec.is_empty():
			return spec["dimensions"]
	var index: int = selected if kind == -1 else kind
	match index:
		0: return Vector3(3.5, 0.35, 1.0)
		1: return Vector3(2.0, 1.0, 2.0)
		2: return Vector3(3.0, 0.35, 0.35)
		3: return Vector3(2.0, 2.0, 0.2)
		4: return Vector3(0.8, 1.0, 0.8)
		_: return Vector3(0.75, 0.75, 0.75)

func _candidate_basis() -> Basis:
	var yaw := yaw_steps * (PI / 12.0)
	var pitch := pitch_steps * PI * 0.5
	return Basis(Vector3.UP, yaw) * Basis(Vector3.RIGHT, pitch)

func _clear_children(node: Node) -> void:
	for c in node.get_children():
		node.remove_child(c)
		c.queue_free()

func _spawn_socket_markers(parent_node: Node3D, sockets: Array, is_ghost: bool = false) -> void:
	var marker_root := Node3D.new()
	marker_root.name = "SocketMarkers"
	for s in sockets:
		if not (s is Dictionary):
			continue
		var fam := str(s.get("family", "stud"))
		var p_arr: Array = s.get("position_m", [0, 0, 0])
		var d_arr: Array = s.get("direction", [0, 0, 1])
		var pos := Vector3(float(p_arr[0]), float(p_arr[1]), float(p_arr[2]))
		var dir := Vector3(float(d_arr[0]), float(d_arr[1]), float(d_arr[2])).normalized()

		var pin := MeshInstance3D.new()
		var jewel := SphereMesh.new()
		jewel.radius = 0.055 if not is_ghost else 0.062
		jewel.height = 0.11 if not is_ghost else 0.124
		jewel.radial_segments = 8
		jewel.rings = 4
		var mat := StandardMaterial3D.new()
		mat.albedo_color = CATALOG.socket_color(fam)
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		if is_ghost:
			mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			mat.albedo_color.a = 0.88
		jewel.material = mat
		pin.mesh = jewel
		pin.position = pos + dir * 0.035
		marker_root.add_child(pin)
	parent_node.add_child(marker_root)

func _apply_ghost_material(node: Node) -> void:
	if node is MeshInstance3D:
		(node as MeshInstance3D).material_override = _ghost_mat
	for c in node.get_children():
		_apply_ghost_material(c)

func _clear_aim_solution() -> void:
	_has_aim_solution = false
	_pending_edges.clear()

func _update_ghost() -> void:
	if ghost == null:
		return
	var spec := current_part_spec()
	var dims: Vector3 = spec.get("dimensions", _part_size())
	var color_hex := str(spec.get("color_hex", "ae8158"))
	if _ghost_mat != null:
		_ghost_mat.albedo_color = Color(color_hex)
		_ghost_mat.albedo_color.a = 0.56
	if ghost_shape != null:
		_clear_children(ghost_shape)
		var cid := str(spec.get("id", selected_catalog_id))
		var lkind := -1 if using_catalog_mode else selected
		var shape_vis := PHYS.create_part_mesh(cid, dims, lkind, false)
		_apply_ghost_material(shape_vis)
		ghost_shape.add_child(shape_vis)
	ghost.transform.basis = _candidate_basis()
	if ghost_sockets != null:
		_clear_children(ghost_sockets)
		_spawn_socket_markers(ghost_sockets, spec.get("sockets", []), true)
	_clear_aim_solution()

func _sync_placed_socket_visibility() -> void:
	var show_markers := active and not simulating
	for child in parts_root.get_children():
		var m := child.get_node_or_null("SocketMarkers")
		if m is Node3D:
			(m as Node3D).visible = show_markers

func set_active(value: bool) -> void:
	active = value
	if not value:
		preview_legal = false
		aim_status = "INACTIVE"
		why_not = ""
		_has_aim_solution = false
	else:
		aim_status = "AIMING"
		why_not = "Aim at ground or an existing part socket."
	if ghost != null:
		ghost.visible = value and preview_legal and not simulating
	if _aim_grid_ring != null:
		_aim_grid_ring.visible = value and preview_legal and not simulating
	if _blueprint_guide_node != null and is_instance_valid(_blueprint_guide_node):
		_blueprint_guide_node.visible = value and blueprint_guide_visible and not simulating
	_sync_placed_socket_visibility()

func set_simulation_drive(dir_sign: float) -> void:
	if physics_assembly != null:
		physics_assembly.set_drive_direction(dir_sign)

func choose(delta: int) -> void:
	if using_catalog_mode:
		choose_catalog(delta)
		return
	for _step in range(PARTS.size()):
		selected = posmod(selected + delta, PARTS.size())
		var cid := CATALOG.legacy_to_id(selected)
		if unlocked_parts_filter.is_empty() or bool(unlocked_parts_filter.get(cid, false)):
			selected_catalog_id = cid
			_update_ghost()
			return
	selected_catalog_id = CATALOG.legacy_to_id(selected)
	_update_ghost()

func select(index: int) -> bool:
	var idx := clampi(index, 0, PARTS.size() - 1)
	var cid := CATALOG.legacy_to_id(idx)
	if not unlocked_parts_filter.is_empty() and not bool(unlocked_parts_filter.get(cid, false)):
		return false
	selected = idx
	using_catalog_mode = false
	selected_catalog_id = cid
	_update_ghost()
	return true

func select_catalog_part(catalog_id: String) -> bool:
	var spec := CATALOG.get_part(catalog_id)
	if spec.is_empty():
		return false
	using_catalog_mode = true
	selected_catalog_id = catalog_id
	selected = clampi(int(spec.get("proxy_kind", 0)), 0, PARTS.size() - 1)
	_update_ghost()
	return true

func set_unlocked_parts_filter(unlocked: Dictionary) -> void:
	unlocked_parts_filter = unlocked.duplicate()
	if not unlocked_parts_filter.is_empty() and using_catalog_mode:
		if not bool(unlocked_parts_filter.get(selected_catalog_id, false)):
			var avail := _filtered_ids_for_category("all")
			if not avail.is_empty():
				select_catalog_part(avail[0])

func _filtered_ids_for_category(cat: String) -> Array[String]:
	var ids := CATALOG.ids_for_category(cat)
	if unlocked_parts_filter.is_empty():
		return ids
	var filtered: Array[String] = []
	for pid in ids:
		if bool(unlocked_parts_filter.get(pid, false)):
			filtered.append(pid)
	return filtered

func choose_catalog(delta: int) -> String:
	var ids := _filtered_ids_for_category(selected_category)
	if ids.is_empty():
		ids = _filtered_ids_for_category("all")
	if ids.is_empty():
		ids = CATALOG.all_ids()
	if ids.is_empty():
		return selected_catalog_id
	var idx := ids.find(selected_catalog_id)
	if idx < 0:
		idx = 0
	else:
		idx = posmod(idx + delta, ids.size())
	select_catalog_part(ids[idx])
	return selected_catalog_id

func cycle_category(delta: int = 1) -> String:
	var cats := CATALOG.categories()
	var idx := cats.find(selected_category)
	for _step in range(cats.size()):
		idx = posmod(idx + delta, cats.size())
		var candidate := cats[idx]
		var c_ids := _filtered_ids_for_category(candidate)
		if not c_ids.is_empty():
			selected_category = candidate
			if not (selected_catalog_id in c_ids):
				select_catalog_part(c_ids[0])
			elif not using_catalog_mode:
				select_catalog_part(selected_catalog_id)
			return selected_category
	return selected_category

func clear_blueprint_guide() -> void:
	blueprint_guide_visible = false
	if _blueprint_guide_node != null and is_instance_valid(_blueprint_guide_node):
		if _blueprint_guide_node.get_parent() == self:
			remove_child(_blueprint_guide_node)
		_blueprint_guide_node.queue_free()
	_blueprint_guide_node = null

func set_blueprint_guide(bp_id: String, show: bool, anchor_pos: Vector3, yaw: float = 0.0) -> bool:
	clear_blueprint_guide()
	active_blueprint_id = bp_id
	if not show:
		return false
	var holo := BLUEPRINTS.build_hologram_node(bp_id)
	if holo == null:
		return false
	holo.position = anchor_pos
	holo.rotation.y = yaw
	holo.visible = active and not simulating
	add_child(holo)
	_blueprint_guide_node = holo
	blueprint_guide_visible = true
	return true

func toggle_blueprint_guide(bp_id: String, anchor_pos: Vector3, yaw: float = 0.0) -> bool:
	if blueprint_guide_visible and active_blueprint_id == bp_id and _blueprint_guide_node != null and is_instance_valid(_blueprint_guide_node):
		clear_blueprint_guide()
		return false
	return set_blueprint_guide(bp_id, true, anchor_pos, yaw)

func toggle_snap() -> bool:
	snap_enabled = not snap_enabled
	_clear_aim_solution()
	return snap_enabled

func rotate_ghost() -> void:
	yaw_steps = (yaw_steps + 1) % 24
	_clear_aim_solution()
	if ghost != null:
		ghost.transform.basis = _candidate_basis()

func tilt_ghost() -> void:
	pitch_steps = (pitch_steps + 1) % 4
	_clear_aim_solution()
	if ghost != null:
		ghost.transform.basis = _candidate_basis()

func _dims_rotated(kind: int, radians: float) -> Vector3:
	var size: Vector3 = _part_size(kind)
	if absi(roundi(radians / (PI * 0.5))) % 2 == 1:
		return Vector3(size.z, size.y, size.x)
	return size

func update_aim(viewport: Viewport, resources: Dictionary = {}) -> void:
	if not active or simulating or camera == null:
		return
	var center := viewport.get_visible_rect().size * 0.5
	var origin := camera.project_ray_origin(center)
	var end := origin + camera.project_ray_normal(center) * 65.0
	var query := PhysicsRayQueryParameters3D.create(origin, end)
	query.collide_with_areas = false
	if not exclude_rids.is_empty():
		query.exclude = exclude_rids
	var hit: Dictionary = get_world_3d().direct_space_state.intersect_ray(query)
	if hit.is_empty():
		preview_legal = false
		aim_status = "NO_SURFACE"
		why_not = "WHY NOT? Aim at terrain or an existing machine part."
		_has_aim_solution = false
		ghost.visible = false
		if _aim_grid_ring != null:
			_aim_grid_ring.visible = false
		return

	var hit_pos: Vector3 = hit["position"]
	var hit_normal: Vector3 = hit.get("normal", Vector3.UP)
	var collider: Variant = hit.get("collider")
	var target_node_id := ""
	if collider is Node3D and (collider as Node3D).get_parent() == parts_root:
		target_node_id = str(_scene_to_node_id.get(collider, ""))

	var spec := current_part_spec()
	var eval := SNAP.evaluate_ray_hit(
		spec,
		_candidate_basis(),
		hit_pos,
		hit_normal,
		target_node_id,
		graph,
		resources,
		snap_enabled,
		not resources.is_empty(),
		MAX_PARTS
	)

	var xform: Transform3D = eval.get("transform", Transform3D(_candidate_basis(), hit_pos))
	ghost.global_transform = xform
	preview_legal = bool(eval.get("legal", false))
	aim_status = str(eval.get("reason_code", "NO_SURFACE"))
	why_not = str(eval.get("why_not", ""))
	_pending_edges.clear()
	for me in eval.get("matched_connections", []):
		if me is Dictionary:
			_pending_edges.append((me as Dictionary).duplicate(true))
	_pending_anchored = bool(eval.get("anchored", false))
	_pending_xform = xform
	_has_aim_solution = true
	ghost.visible = true

	if _ghost_mat != null:
		var spec_color := Color(str(spec.get("color_hex", "ae8158")))
		_ghost_mat.albedo_color = spec_color if preview_legal else Color("d36d5c")
		_ghost_mat.albedo_color.a = 0.58
	if _aim_grid_ring != null:
		_aim_grid_ring.visible = true
		_aim_grid_ring.global_position = hit_pos + hit_normal.normalized() * 0.04
		var gmat := _aim_grid_ring.material_override as ShaderMaterial
		if gmat != null:
			gmat.set_shader_parameter("grid_color", Color(0.51, 0.91, 0.78, 0.85) if preview_legal else Color(0.83, 0.43, 0.36, 0.85))

func place() -> bool:
	if not active or simulating or not preview_legal or placed.size() >= MAX_PARTS:
		return false
	var spec := current_part_spec()
	var xform := _pending_xform if (_has_aim_solution and _pending_xform.origin.is_equal_approx(ghost.global_position)) else ghost.global_transform
	var edges_to_add: Array[Dictionary] = []
	if _has_aim_solution and _pending_xform.origin.is_equal_approx(ghost.global_position):
		for pe in _pending_edges:
			edges_to_add.append(pe.duplicate(true))
	var anchored := _pending_anchored if _has_aim_solution else bool(spec.get("is_anchor_capable", false))

	# Re-validate overlap & budget even when tests set ghost.global_position & preview_legal directly.
	var check := SNAP.finalize_candidate(spec, xform, graph, edges_to_add, anchored, {}, false, MAX_PARTS)
	if not bool(check.get("legal", false)):
		aim_status = str(check.get("reason_code", "OVERLAP"))
		why_not = str(check.get("why_not", "WHY NOT? Invalid placement."))
		return false

	var legacy_kind := -1 if using_catalog_mode else selected
	var proxy_kind := int(spec.get("proxy_kind", selected))
	var dims: Vector3 = spec["dimensions"]
	var node_id := graph.next_node_id("part")
	var node_record := GRAPH.make_node_record(
		node_id,
		str(spec["id"]),
		xform,
		dims,
		float(spec.get("mass_kg", 5.0)),
		str(spec.get("material_id", "steel")),
		spec.get("sockets", []),
		anchored,
		legacy_kind
	)
	if not graph.add_node(node_record):
		return false

	var added_edges: Array[Dictionary] = []
	for me in edges_to_add:
		var edge_res := graph.add_edge({
			"from_node": str(me["target_node"]),
			"from_socket": str(me["target_socket"]),
			"to_node": node_id,
			"to_socket": str(me["new_socket"]),
			"edge_type": str(me["edge_type"]),
			"axis_local": me.get("axis_local", [0, 0, 1]),
			"stiffness": float(me.get("stiffness", 0.0)),
			"damping": float(me.get("damping", 0.0)),
			"motor_enabled": bool(me.get("motor_enabled", false)),
			"motor_target_vel": float(me.get("motor_target_vel", 0.0)),
			"motor_max_torque": float(me.get("motor_max_torque", 0.0)),
		})
		if bool(edge_res.get("ok", false)):
			added_edges.append(edge_res["edge"])

	var pos := xform.origin
	var yaw := xform.basis.get_euler().y
	var record := {"kind": proxy_kind, "p": [pos.x, pos.y, pos.z], "rot": yaw}
	placed.append(record)
	_spawn_part_from_node(node_record)

	var cost_info := current_part_cost()
	var cmd := {
		"placed_record": record.duplicate(true),
		"node": node_record.duplicate(true),
		"edges": added_edges.duplicate(true),
		"resource": str(cost_info["resource"]),
		"cost": int(cost_info["cost"]),
		"legacy_kind": proxy_kind,
		"catalog_id": str(spec["id"]),
	}
	undo_stack.append(cmd)
	if undo_stack.size() > MAX_UNDO:
		undo_stack.pop_front()
	redo_stack.clear()
	_has_aim_solution = false
	sim_verified = false
	part_placed.emit(current_part_label())
	return true

func _spawn_part_from_node(node: Dictionary) -> void:
	var cid := str(node["catalog_id"])
	var lkind := int(node.get("legacy_kind", -1))
	var dims := GRAPH.node_dimensions(node)
	var xform := GRAPH.node_transform(node)
	var nid := str(node["id"])

	var root := StaticBody3D.new()
	root.name = "StructuralPart_%s_%s" % [cid.replace(".", "_"), nid]
	root.transform = xform
	root.collision_layer = 1
	root.collision_mask = 1
	parts_root.add_child(root)

	var col := PHYS.create_collision_shape(cid, dims)
	root.add_child(col)
	var visual := PHYS.create_part_mesh(cid, dims, lkind, false)
	root.add_child(visual)

	_spawn_socket_markers(root, node.get("sockets", []), false)
	var sm := root.get_node_or_null("SocketMarkers")
	if sm is Node3D:
		(sm as Node3D).visible = active and not simulating

	_node_to_scene[nid] = root
	_scene_to_node_id[root] = nid

func _spawn_part(data: Dictionary) -> void:
	var kind := int(data.get("kind", 0))
	var spec := CATALOG.legacy_part_spec(kind)
	var p: Array = data["p"]
	var pos := Vector3(float(p[0]), float(p[1]), float(p[2]))
	var rot := float(data.get("rot", 0.0))
	var xform := Transform3D(Basis(Vector3.UP, rot), pos)
	var nid := graph.next_node_id("legacy")
	var node := GRAPH.make_node_record(
		nid,
		str(spec["id"]),
		xform,
		spec["dimensions"],
		float(spec.get("mass_kg", 5.0)),
		str(spec.get("material_id", "wood")),
		spec.get("sockets", []),
		bool(spec.get("is_anchor_capable", false)),
		kind
	)
	graph.add_node(node)
	_spawn_part_from_node(node)

func undo_last() -> int:
	if simulating or placed.is_empty():
		return -1
	sim_verified = false
	var removed: Dictionary = placed.pop_back()
	if not undo_stack.is_empty():
		var cmd: Dictionary = undo_stack.pop_back()
		redo_stack.append(cmd)
		if redo_stack.size() > MAX_UNDO:
			redo_stack.pop_front()
		var nid := str((cmd["node"] as Dictionary)["id"])
		graph.remove_node(nid)
		var scene_node: Node3D = _node_to_scene.get(nid, null)
		_node_to_scene.erase(nid)
		if scene_node != null and is_instance_valid(scene_node):
			_scene_to_node_id.erase(scene_node)
			parts_root.remove_child(scene_node)
			scene_node.queue_free()
		_last_undo_cost = {"resource": str(cmd["resource"]), "cost": int(cmd["cost"])}
		return int(cmd["legacy_kind"])
	else:
		# Fallback if placed was populated directly by external test
		var node: Node3D = parts_root.get_child(parts_root.get_child_count() - 1) if parts_root.get_child_count() > 0 else null
		if node != null:
			var nid := str(_scene_to_node_id.get(node, ""))
			if not nid.is_empty():
				graph.remove_node(nid)
				_node_to_scene.erase(nid)
			_scene_to_node_id.erase(node)
			parts_root.remove_child(node)
			node.queue_free()
		_last_undo_cost = {"resource": "timber", "cost": 1}
		return int(removed["kind"])

func last_undo_cost() -> Dictionary:
	return _last_undo_cost.duplicate()

func next_redo_kind() -> int:
	if redo_stack.is_empty():
		return -1
	return int(redo_stack[-1].get("legacy_kind", 0))

func next_redo_cost() -> Dictionary:
	if redo_stack.is_empty():
		return {}
	return {
		"resource": str(redo_stack[-1].get("resource", "timber")),
		"cost": int(redo_stack[-1].get("cost", 1)),
	}

func redo_last() -> bool:
	if simulating or redo_stack.is_empty() or placed.size() >= MAX_PARTS:
		return false
	sim_verified = false
	var cmd: Dictionary = redo_stack.pop_back()
	if cmd.has("node"):
		var node_rec: Dictionary = (cmd["node"] as Dictionary).duplicate(true)
		if not graph.add_node(node_rec):
			return false
		for e in cmd.get("edges", []):
			graph.add_edge((e as Dictionary).duplicate(true))
		placed.append((cmd["placed_record"] as Dictionary).duplicate(true))
		_spawn_part_from_node(node_rec)
		undo_stack.append(cmd)
		if undo_stack.size() > MAX_UNDO:
			undo_stack.pop_front()
		return true
	return false

func start_simulation(profile: String = "") -> Dictionary:
	if simulating:
		return physics_assembly.last_compile_report
	if graph.node_count() == 0:
		return {"ok": false, "reason": "Place parts before simulating."}
	var prof := profile if not profile.is_empty() else quality_profile
	var report := physics_assembly.compile(graph, prof)
	if not bool(report.get("ok", false)):
		return report
	simulating = true
	sim_verified = true
	# Disable static edit proxies while dynamic RigidBody3D clusters run
	parts_root.visible = false
	for child in parts_root.get_children():
		if child is CollisionObject3D:
			(child as CollisionObject3D).collision_layer = 0
			(child as CollisionObject3D).collision_mask = 0
	if ghost != null:
		ghost.visible = false
	if _aim_grid_ring != null:
		_aim_grid_ring.visible = false
	if _blueprint_guide_node != null and is_instance_valid(_blueprint_guide_node):
		_blueprint_guide_node.visible = false
	_sync_placed_socket_visibility()
	simulation_changed.emit(true, report)
	return report

func stop_simulation() -> void:
	if not simulating:
		return
	simulating = false
	physics_assembly.clear_simulation()
	parts_root.visible = true
	for child in parts_root.get_children():
		if child is CollisionObject3D:
			(child as CollisionObject3D).collision_layer = 1
			(child as CollisionObject3D).collision_mask = 1
	if ghost != null:
		ghost.visible = active and preview_legal
	if _aim_grid_ring != null:
		_aim_grid_ring.visible = active and preview_legal
	if _blueprint_guide_node != null and is_instance_valid(_blueprint_guide_node):
		_blueprint_guide_node.visible = active and blueprint_guide_visible
	_sync_placed_socket_visibility()
	simulation_changed.emit(false, {})

func toggle_simulation(profile: String = "") -> Dictionary:
	if simulating:
		stop_simulation()
		return {"ok": true, "simulating": false, "reason": "Stopped simulation — restored exact MachineGraph."}
	var rep := start_simulation(profile)
	rep["simulating"] = simulating
	return rep

func clear_parts() -> void:
	stop_simulation()
	sim_verified = false
	clear_blueprint_guide()
	for node in parts_root.get_children():
		parts_root.remove_child(node)
		node.queue_free()
	placed.clear()
	undo_stack.clear()
	redo_stack.clear()
	_node_to_scene.clear()
	_scene_to_node_id.clear()
	graph.clear()

func export_data() -> Dictionary:
	return {"schema": "wonderforge.genesis.assembly.v1", "parts": placed.duplicate(true)}

func export_graph_data() -> Dictionary:
	return graph.to_dict()

func import_data(data: Dictionary) -> bool:
	if str(data.get("schema", "")) != "wonderforge.genesis.assembly.v1":
		return false
	var parts: Variant = data.get("parts", [])
	if not (parts is Array) or parts.size() > MAX_PARTS:
		return false
	var cleaned: Array[Dictionary] = []
	for part in parts:
		if not (part is Dictionary):
			return false
		if not part.has("p") or not (part["p"] is Array) or part["p"].size() != 3:
			return false
		var xyz: Array = part["p"]
		for number in xyz:
			if not (number is int or number is float):
				return false
			if not is_finite(float(number)) or absf(float(number)) > 3000:
				return false
		var kind: int = int(part.get("kind", -1))
		if kind < 0 or kind >= PARTS.size():
			return false
		var rot: float = float(part.get("rot", 0))
		if not is_finite(rot) or absf(rot) > 7:
			return false
		cleaned.append({"kind": kind, "p": xyz.duplicate(), "rot": rot})
	clear_parts()
	for part in cleaned:
		placed.append(part)
		_spawn_part(part)
	return true

func import_graph_data(graph_data: Variant) -> bool:
	var loaded := GRAPH.from_dict(graph_data)
	if loaded == null:
		return false
	clear_parts()
	graph = loaded
	for node in graph.nodes:
		var cid := str(node["catalog_id"])
		var spec := CATALOG.get_part(cid)
		var lkind := int(node.get("legacy_kind", -1))
		var proxy_kind := lkind if lkind >= 0 else int(spec.get("proxy_kind", 0))
		var xform := GRAPH.node_transform(node)
		var p := xform.origin
		placed.append({"kind": proxy_kind, "p": [p.x, p.y, p.z], "rot": xform.basis.get_euler().y})
		_spawn_part_from_node(node)
	return true

func structure_report() -> Dictionary:
	var sizes: Array = []
	for index in range(PARTS.size()):
		sizes.append(_part_size(index))
	var scan := SCAN.summarize(placed, sizes)
	var g_summary := graph.summary()
	scan["graph_nodes"] = g_summary["node_count"]
	scan["graph_edges"] = g_summary["edge_count"]
	scan["graph_components"] = g_summary["components"]
	scan["rigid_clusters"] = g_summary["rigid_clusters"]
	scan["joint_count"] = g_summary["joint_count"]
	scan["motor_count"] = g_summary["motor_count"]
	scan["total_mass_kg"] = g_summary["total_mass_kg"]
	scan["graph_hash"] = g_summary["canonical_hash"]
	return scan
