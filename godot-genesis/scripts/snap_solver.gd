extends RefCounted
class_name GenesisSnapSolver

# Oriented socket snap solver, clearance checker, and user-facing "WHY NOT?" diagnostics.

const SNAP_GRID_M := 0.5
const SOCKET_TOLERANCE_M := 0.35
const OVERLAP_MARGIN_M := 0.035

const CATALOG := preload("res://scripts/part_catalog.gd")
const GRAPH := preload("res://scripts/machine_graph.gd")

static func world_box_size(dims: Vector3, basis: Basis) -> Vector3:
	var bx := basis.x.abs() * dims.x
	var by := basis.y.abs() * dims.y
	var bz := basis.z.abs() * dims.z
	return Vector3(
		bx.x + by.x + bz.x,
		bx.y + by.y + bz.y,
		bx.z + by.z + bz.z
	)

static func _socket_pos(sock: Dictionary) -> Vector3:
	var p: Array = sock.get("position_m", [0.0, 0.0, 0.0])
	return Vector3(float(p[0]), float(p[1]), float(p[2]))

static func _socket_dir(sock: Dictionary) -> Vector3:
	var d: Array = sock.get("direction", [0.0, 0.0, 1.0])
	var v := Vector3(float(d[0]), float(d[1]), float(d[2]))
	return v.normalized() if v.length_squared() > 0.0001 else Vector3.BACK

static func _check_overlap(pos: Vector3, dims: Vector3, basis: Basis, graph: GenesisMachineGraph) -> Dictionary:
	var rsize := world_box_size(dims, basis)
	var shrink := Vector3.ONE * OVERLAP_MARGIN_M
	var cand_aabb := AABB(pos - rsize * 0.5 + shrink, (rsize - shrink * 2.0).max(Vector3.ONE * 0.02))
	for node in graph.nodes:
		var nx := GRAPH.node_transform(node)
		var nd := GRAPH.node_dimensions(node)
		var nsize := world_box_size(nd, nx.basis)
		var other_aabb := AABB(nx.origin - nsize * 0.5 + shrink, (nsize - shrink * 2.0).max(Vector3.ONE * 0.02))
		if cand_aabb.intersects(other_aabb):
			var half_a := (dims * 0.5 - shrink).max(Vector3.ONE * 0.01)
			var half_b := (nd * 0.5 - shrink).max(Vector3.ONE * 0.01)
			if not _obb_intersects(pos, half_a, basis, nx.origin, half_b, nx.basis):
				continue
			var part_info := CATALOG.get_part(str(node.get("catalog_id", "")))
			var other_name := str(part_info.get("name", node.get("catalog_id", "part")))
			return {"overlaps": true, "with_id": str(node["id"]), "with_name": other_name}
	return {"overlaps": false}

static func _obb_intersects(ca: Vector3, ha: Vector3, ba: Basis, cb: Vector3, hb: Vector3, bb: Basis) -> bool:
	var t := cb - ca
	var axes_a := [ba.x.normalized(), ba.y.normalized(), ba.z.normalized()]
	var axes_b := [bb.x.normalized(), bb.y.normalized(), bb.z.normalized()]
	var test_axes: Array[Vector3] = []
	for a in axes_a:
		test_axes.append(a)
	for b in axes_b:
		test_axes.append(b)
	for a in axes_a:
		for b in axes_b:
			var cr: Vector3 = a.cross(b)
			if cr.length_squared() > 0.0001:
				test_axes.append(cr.normalized())
	for axis in test_axes:
		var ra := absf(axes_a[0].dot(axis)) * ha.x + absf(axes_a[1].dot(axis)) * ha.y + absf(axes_a[2].dot(axis)) * ha.z
		var rb := absf(axes_b[0].dot(axis)) * hb.x + absf(axes_b[1].dot(axis)) * hb.y + absf(axes_b[2].dot(axis)) * hb.z
		if absf(t.dot(axis)) >= ra + rb:
			return false
	return true

static func _check_resources(part_spec: Dictionary, resources: Dictionary, check_cost: bool) -> Dictionary:
	if not check_cost or resources.is_empty():
		return {"ok": true}
	var res_key := str(part_spec.get("legacy_resource", part_spec.get("resource", "alloy")))
	var cost := int(part_spec.get("cost_int", 1))
	var have := int(resources.get(res_key, 0))
	if have < cost:
		return {
			"ok": false,
			"resource": res_key,
			"need": cost,
			"have": have,
		}
	return {"ok": true}

static func _finite_transform(xform: Transform3D) -> bool:
	return (
		xform.origin.is_finite()
		and xform.basis.x.is_finite()
		and xform.basis.y.is_finite()
		and xform.basis.z.is_finite()
		and xform.origin.length() <= 3000.0
	)

static func evaluate_ray_hit(
	part_spec: Dictionary,
	candidate_basis: Basis,
	hit_pos: Vector3,
	hit_normal: Vector3,
	target_node_id: String,
	graph: GenesisMachineGraph,
	resources: Dictionary = {},
	snap_enabled: bool = true,
	check_cost: bool = true,
	max_parts: int = GRAPH.MAX_PARTS
) -> Dictionary:
	if part_spec.is_empty():
		return _fail("INVALID_PART", "WHY NOT? Unknown catalog part.", Transform3D.IDENTITY)
	if not hit_pos.is_finite() or not hit_normal.is_finite():
		return _fail("NO_SURFACE", "WHY NOT? Aim at terrain or an existing machine part.", Transform3D.IDENTITY)

	var dims: Vector3 = part_spec.get("dimensions", Vector3(1.0, 0.5, 0.5))
	var part_name := str(part_spec.get("name", part_spec.get("id", "Part")))
	var part_family := str(part_spec.get("connector_family", "stud"))

	if graph.node_count() >= max_parts:
		return _fail("MAX_PARTS", "WHY NOT? Part budget reached (%d / %d max parts)." % [graph.node_count(), max_parts], Transform3D(candidate_basis, hit_pos))

	var norm := hit_normal.normalized() if hit_normal.length_squared() > 0.0001 else Vector3.UP
	var snapped_pos := hit_pos
	var matched_edges: Array[Dictionary] = []
	var anchored := false

	if not target_node_id.is_empty() and snap_enabled:
		var target_node := graph.get_node(target_node_id)
		if not target_node.is_empty():
			var target_xform := GRAPH.node_transform(target_node)
			var target_part := CATALOG.get_part(str(target_node.get("catalog_id", "")))
			var target_name := str(target_part.get("name", target_node.get("catalog_id", "Part")))

			# Select the best free (or nearest) socket on target_node facing the hit normal.
			var target_sockets: Array = target_node.get("sockets", [])
			var best_sock: Dictionary = {}
			var best_score := -INF
			var best_occupied_sock: Dictionary = {}
			var best_occ_score := -INF

			for ts in target_sockets:
				if not (ts is Dictionary):
					continue
				var tdir_w := (target_xform.basis * _socket_dir(ts)).normalized()
				var facing_dot := tdir_w.dot(norm)
				if facing_dot < 0.35:
					continue
				var tpos_w := target_xform.origin + target_xform.basis * _socket_pos(ts)
				var dist := tpos_w.distance_to(hit_pos)
				var score := facing_dot * 2.0 - dist
				if graph.is_socket_occupied(target_node_id, str(ts["id"])):
					if score > best_occ_score:
						best_occ_score = score
						best_occupied_sock = ts
				else:
					if score > best_score:
						best_score = score
						best_sock = ts

			if best_sock.is_empty():
				if not best_occupied_sock.is_empty():
					return _fail(
						"SOCKET_OCCUPIED",
						"WHY NOT? Socket '%s' on %s is already occupied." % [str(best_occupied_sock["id"]), target_name],
						Transform3D(candidate_basis, hit_pos)
					)
				return _fail(
					"NO_SOCKET_ON_FACE",
					"WHY NOT? %s has no free socket facing this surface." % target_name,
					Transform3D(candidate_basis, hit_pos)
				)

			var target_fam := str(best_sock.get("family", ""))
			var target_dir_w := (target_xform.basis * _socket_dir(best_sock)).normalized()
			var target_pos_w := target_xform.origin + target_xform.basis * _socket_pos(best_sock)

			# Check family compatibility across all candidate sockets first.
			var compatible_socks: Array[Dictionary] = []
			for cs in part_spec.get("sockets", []):
				if cs is Dictionary and CATALOG.socket_families_compatible(str(cs.get("family", "")), target_fam):
					compatible_socks.append(cs)

			if compatible_socks.is_empty():
				return _fail(
					"INCOMPATIBLE_SOCKET",
					"WHY NOT? Incompatible socket families: %s (%s) cannot connect to %s (%s)." % [part_name, part_family, target_name, target_fam],
					Transform3D(candidate_basis, target_pos_w + target_dir_w * (world_box_size(dims, candidate_basis).length() * 0.25))
				)

			# Find a compatible candidate socket pointing opposite target_dir_w.
			var chosen_cs: Dictionary = {}
			var best_align := 1.0
			for cs in compatible_socks:
				var cdir_w := (candidate_basis * _socket_dir(cs)).normalized()
				var d := cdir_w.dot(target_dir_w)
				if d < -0.65 and d < best_align:
					best_align = d
					chosen_cs = cs

			if chosen_cs.is_empty():
				return _fail(
					"SOCKET_MISALIGNED",
					"WHY NOT? Socket orientation misaligned — press Q or T to rotate %s (%s) toward %s." % [part_name, target_fam, target_name],
					Transform3D(candidate_basis, target_pos_w + target_dir_w * 0.4)
				)

			var cpos_local := _socket_pos(chosen_cs)
			snapped_pos = target_pos_w - candidate_basis * cpos_local
			var edge_spec := CATALOG.edge_type_for_sockets(target_part, best_sock, part_spec, chosen_cs, target_xform.basis, candidate_basis)
			matched_edges.append({
				"new_socket": str(chosen_cs["id"]),
				"target_node": target_node_id,
				"target_socket": str(best_sock["id"]),
				"edge_type": str(edge_spec["edge_type"]),
				"axis_local": edge_spec["axis_local"],
				"stiffness": edge_spec["stiffness"],
				"damping": edge_spec["damping"],
				"motor_enabled": edge_spec["motor_enabled"],
				"motor_target_vel": edge_spec["motor_target_vel"],
				"motor_max_torque": edge_spec["motor_max_torque"],
				"distance_m": 0.0,
			})
	elif not target_node_id.is_empty() and not snap_enabled:
		var rsize := world_box_size(dims, candidate_basis)
		var ext := absf(norm.x) * rsize.x + absf(norm.y) * rsize.y + absf(norm.z) * rsize.z
		snapped_pos = hit_pos + norm * (ext * 0.5)
	else:
		# Terrain / world surface placement
		var rsize := world_box_size(dims, candidate_basis)
		if snap_enabled:
			snapped_pos = Vector3(
				roundf(hit_pos.x / SNAP_GRID_M) * SNAP_GRID_M,
				snappedf(hit_pos.y + rsize.y * 0.5, 0.025),
				roundf(hit_pos.z / SNAP_GRID_M) * SNAP_GRID_M
			)
		else:
			snapped_pos = hit_pos + norm * (rsize.y * 0.5)
		anchored = bool(part_spec.get("is_anchor_capable", false))

	var final_xform := Transform3D(candidate_basis, snapped_pos)
	return finalize_candidate(part_spec, final_xform, graph, matched_edges, anchored, resources, check_cost, max_parts)

static func finalize_candidate(
	part_spec: Dictionary,
	final_xform: Transform3D,
	graph: GenesisMachineGraph,
	matched_edges: Array,
	anchored: bool,
	resources: Dictionary = {},
	check_cost: bool = true,
	max_parts: int = GRAPH.MAX_PARTS
) -> Dictionary:
	if not _finite_transform(final_xform):
		return _fail("INVALID_TRANSFORM", "WHY NOT? Placement coordinates are out of bounds.", Transform3D.IDENTITY)
	if graph.node_count() >= max_parts:
		return _fail("MAX_PARTS", "WHY NOT? Part budget reached (%d / %d max parts)." % [graph.node_count(), max_parts], final_xform)

	var dims: Vector3 = part_spec.get("dimensions", Vector3(1.0, 0.5, 0.5))
	var overlap := _check_overlap(final_xform.origin, dims, final_xform.basis, graph)
	if bool(overlap.get("overlaps", false)):
		return _fail(
			"OVERLAP",
			"WHY NOT? Collides with %s — aim cleanly or press Q to rotate." % str(overlap.get("with_name", "part")),
			final_xform
		)

	var res_check := _check_resources(part_spec, resources, check_cost)
	if not bool(res_check.get("ok", false)):
		return _fail(
			"OUT_OF_RESOURCES",
			"WHY NOT? Need %d %s (have %d). Visit guild landmarks to restock." % [
				int(res_check["need"]), str(res_check["resource"]), int(res_check["have"])
			],
			final_xform
		)

	var snapped := not matched_edges.is_empty()
	var ok_note := "READY TO PLACE"
	if snapped:
		var first_edge: Dictionary = matched_edges[0]
		ok_note = "SNAPPED (%s) · %s joint" % [str(first_edge["new_socket"]), str(first_edge["edge_type"]).to_upper()]
	return {
		"legal": true,
		"reason_code": "READY",
		"snapped": snapped,
		"why_not": ok_note,
		"transform": final_xform,
		"matched_connections": matched_edges,
		"anchored": anchored,
	}

static func validate_socket_pair(part_a: Dictionary, sock_a_id: String, xform_a: Transform3D, part_b: Dictionary, sock_b_id: String, xform_b: Transform3D) -> Dictionary:
	var sa := _find_socket(part_a, sock_a_id)
	var sb := _find_socket(part_b, sock_b_id)
	if sa.is_empty() or sb.is_empty():
		return {"ok": false, "reason_code": "DANGLING_SOCKET", "why_not": "WHY NOT? Missing socket definition."}
	var fam_a := str(sa.get("family", ""))
	var fam_b := str(sb.get("family", ""))
	if not CATALOG.socket_families_compatible(fam_a, fam_b):
		return {
			"ok": false,
			"reason_code": "INCOMPATIBLE_SOCKET",
			"why_not": "WHY NOT? Incompatible socket families (%s vs %s)." % [fam_a, fam_b],
		}
	var pos_a := xform_a.origin + xform_a.basis * _socket_pos(sa)
	var pos_b := xform_b.origin + xform_b.basis * _socket_pos(sb)
	var dist := pos_a.distance_to(pos_b)
	if dist > SOCKET_TOLERANCE_M:
		return {
			"ok": false,
			"reason_code": "SOCKET_OUT_OF_RANGE",
			"why_not": "WHY NOT? Sockets are %.2fm apart (max %.2fm)." % [dist, SOCKET_TOLERANCE_M],
		}
	var dir_a := (xform_a.basis * _socket_dir(sa)).normalized()
	var dir_b := (xform_b.basis * _socket_dir(sb)).normalized()
	if dir_a.dot(dir_b) > -0.65:
		return {
			"ok": false,
			"reason_code": "SOCKET_MISALIGNED",
			"why_not": "WHY NOT? Socket directions must face each other (dot=%.2f)." % dir_a.dot(dir_b),
		}
	var edge_spec := CATALOG.edge_type_for_sockets(part_a, sa, part_b, sb, xform_a.basis, xform_b.basis)
	return {
		"ok": true,
		"reason_code": "COMPATIBLE",
		"why_not": "OK · %s (%s)" % [fam_a, str(edge_spec["edge_type"])],
		"edge_spec": edge_spec,
		"distance_m": dist,
	}

static func _find_socket(part: Dictionary, sid: String) -> Dictionary:
	for s in part.get("sockets", []):
		if s is Dictionary and str(s.get("id", "")) == sid:
			return s
	return {}

static func _fail(code: String, reason: String, xform: Transform3D) -> Dictionary:
	return {
		"legal": false,
		"reason_code": code,
		"why_not": reason,
		"transform": xform,
		"matched_connections": [],
		"anchored": false,
	}
