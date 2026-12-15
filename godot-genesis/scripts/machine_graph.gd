extends RefCounted
class_name GenesisMachineGraph

# Canonical persistent machine topology graph, strictly decoupled from scene-tree nodes.
# Acyclic forest of typed part nodes and typed mechanical/electrical edges.

const SCHEMA := "wonderforge.genesis.machine-graph.v1"
const MAX_PARTS := 300
const MAX_EDGES := 600
const BOUND_M := 3000.0
const VALID_EDGE_TYPES := [
	"rigid", "hinge", "axle", "spring", "slider",
	"hydraulic", "gear", "belt", "rope", "electric",
]

const CATALOG := preload("res://scripts/part_catalog.gd")

var nodes: Array[Dictionary] = []
var edges: Array[Dictionary] = []
var _next_seq: int = 1

func clear() -> void:
	nodes.clear()
	edges.clear()
	_next_seq = 1

func next_node_id(prefix: String = "part") -> String:
	var candidate := "%s_%04d" % [prefix, _next_seq]
	_next_seq += 1
	while get_node(candidate).size() > 0:
		candidate = "%s_%04d" % [prefix, _next_seq]
		_next_seq += 1
	return candidate

func next_edge_id() -> String:
	var idx := edges.size() + 1
	var candidate := "edge_%04d" % idx
	while _has_edge_id(candidate):
		idx += 1
		candidate = "edge_%04d" % idx
	return candidate

func _has_edge_id(eid: String) -> bool:
	for e in edges:
		if str(e.get("id", "")) == eid:
			return true
	return false

func get_node(node_id: String) -> Dictionary:
	for n in nodes:
		if str(n.get("id", "")) == node_id:
			return n
	return {}

func node_count() -> int:
	return nodes.size()

func edge_count() -> int:
	return edges.size()

static func _round_f(v: float) -> float:
	return snappedf(v, 0.0001)

static func _round_vec_arr(arr: Array) -> Array:
	return [_round_f(float(arr[0])), _round_f(float(arr[1])), _round_f(float(arr[2]))]

static func make_node_record(
	node_id: String,
	catalog_id: String,
	world_transform: Transform3D,
	dimensions: Vector3,
	mass_kg: float,
	material_id: String,
	sockets: Array,
	anchored: bool = false,
	legacy_kind: int = -1
) -> Dictionary:
	var euler := world_transform.basis.get_euler()
	var pos := world_transform.origin
	return {
		"id": node_id,
		"catalog_id": catalog_id,
		"legacy_kind": legacy_kind,
		"position": [_round_f(pos.x), _round_f(pos.y), _round_f(pos.z)],
		"rotation": [_round_f(euler.x), _round_f(euler.y), _round_f(euler.z)],
		"dimensions": [_round_f(dimensions.x), _round_f(dimensions.y), _round_f(dimensions.z)],
		"mass_kg": _round_f(mass_kg),
		"material_id": material_id,
		"anchored": anchored,
		"sockets": sockets.duplicate(true),
	}

static func node_transform(node: Dictionary) -> Transform3D:
	var p: Array = node.get("position", [0.0, 0.0, 0.0])
	var r: Array = node.get("rotation", [0.0, 0.0, 0.0])
	var basis := Basis.from_euler(Vector3(float(r[0]), float(r[1]), float(r[2])))
	return Transform3D(basis, Vector3(float(p[0]), float(p[1]), float(p[2])))

static func node_dimensions(node: Dictionary) -> Vector3:
	var d: Array = node.get("dimensions", [1.0, 0.5, 0.5])
	return Vector3(float(d[0]), float(d[1]), float(d[2]))

static func node_socket(node: Dictionary, socket_id: String) -> Dictionary:
	var socks: Variant = node.get("sockets", [])
	if socks is Array:
		for s in socks:
			if s is Dictionary and str(s.get("id", "")) == socket_id:
				return s
	return {}

func is_socket_occupied(node_id: String, socket_id: String) -> bool:
	for e in edges:
		if str(e.get("from_node", "")) == node_id and str(e.get("from_socket", "")) == socket_id:
			return true
		if str(e.get("to_node", "")) == node_id and str(e.get("to_socket", "")) == socket_id:
			return true
	return false

func add_node(node: Dictionary) -> bool:
	if nodes.size() >= MAX_PARTS:
		return false
	var nid := str(node.get("id", ""))
	if nid.is_empty() or not get_node(nid).is_empty():
		return false
	var cid := str(node.get("catalog_id", ""))
	if not CATALOG.has_part(cid):
		return false
	nodes.append(node.duplicate(true))
	return true

func remove_node(node_id: String) -> bool:
	var removed := false
	for i in range(nodes.size() - 1, -1, -1):
		if str(nodes[i].get("id", "")) == node_id:
			nodes.remove_at(i)
			removed = true
			break
	if not removed:
		return false
	for i in range(edges.size() - 1, -1, -1):
		var e: Dictionary = edges[i]
		if str(e.get("from_node", "")) == node_id or str(e.get("to_node", "")) == node_id:
			edges.remove_at(i)
	return true

func add_edge(edge: Dictionary) -> Dictionary:
	if edges.size() >= MAX_EDGES:
		return {"ok": false, "reason": "Edge budget exceeded"}
	var eid := str(edge.get("id", ""))
	if eid.is_empty():
		eid = next_edge_id()
	elif _has_edge_id(eid):
		return {"ok": false, "reason": "Duplicate edge ID: " + eid}

	var fn := str(edge.get("from_node", ""))
	var fs := str(edge.get("from_socket", ""))
	var tn := str(edge.get("to_node", ""))
	var ts := str(edge.get("to_socket", ""))
	var et := str(edge.get("edge_type", "rigid"))

	if fn == tn:
		return {"ok": false, "reason": "Self-loop edge rejected"}
	if not (et in VALID_EDGE_TYPES):
		return {"ok": false, "reason": "Invalid edge type: " + et}
	var na := get_node(fn)
	var nb := get_node(tn)
	if na.is_empty() or nb.is_empty():
		return {"ok": false, "reason": "Dangling edge endpoint"}
	var sa := node_socket(na, fs)
	var sb := node_socket(nb, ts)
	if sa.is_empty() or sb.is_empty():
		return {"ok": false, "reason": "Dangling socket reference"}
	if not CATALOG.socket_families_compatible(str(sa.get("family", "")), str(sb.get("family", ""))):
		return {"ok": false, "reason": "Incompatible socket families: %s vs %s" % [str(sa.get("family", "")), str(sb.get("family", ""))]}
	if is_socket_occupied(fn, fs) or is_socket_occupied(tn, ts):
		return {"ok": false, "reason": "Socket already occupied"}
	if _nodes_connected(fn, tn):
		return {"ok": false, "reason": "Cyclic edge rejected: endpoints already share a connected component"}

	var copy := edge.duplicate(true)
	copy["id"] = eid
	edges.append(copy)
	return {"ok": true, "reason": "OK", "edge": copy}

func _nodes_connected(start_id: String, target_id: String) -> bool:
	if start_id == target_id:
		return true
	var seen: Dictionary = {}
	var stack: Array[String] = [start_id]
	while not stack.is_empty():
		var cur: String = stack.pop_back()
		if cur == target_id:
			return true
		if seen.has(cur):
			continue
		seen[cur] = true
		for e in edges:
			var a := str(e.get("from_node", ""))
			var b := str(e.get("to_node", ""))
			if a == cur and not seen.has(b):
				stack.append(b)
			elif b == cur and not seen.has(a):
				stack.append(a)
	return false

func has_cycle() -> bool:
	var adj: Dictionary = {}
	for n in nodes:
		adj[str(n["id"])] = []
	for e in edges:
		var a := str(e.get("from_node", ""))
		var b := str(e.get("to_node", ""))
		if a == b:
			return true
		if adj.has(a) and adj.has(b):
			(adj[a] as Array).append(b)
			(adj[b] as Array).append(a)
	var visited: Dictionary = {}
	for start in adj.keys():
		if visited.has(start):
			continue
		var stack: Array = [[start, ""]]
		while not stack.is_empty():
			var pair: Array = stack.pop_back()
			var cur: String = pair[0]
			var parent: String = pair[1]
			if visited.has(cur):
				return true
			visited[cur] = true
			for nxt in adj[cur]:
				if nxt == parent:
					continue
				if visited.has(nxt):
					return true
				stack.append([nxt, cur])
	return false

func connected_components(edge_filter: Array[String] = []) -> Array[Array]:
	var adj: Dictionary = {}
	for n in nodes:
		adj[str(n["id"])] = []
	for e in edges:
		var et := str(e.get("edge_type", "rigid"))
		if not edge_filter.is_empty() and not (et in edge_filter):
			continue
		var a := str(e.get("from_node", ""))
		var b := str(e.get("to_node", ""))
		if adj.has(a) and adj.has(b):
			(adj[a] as Array).append(b)
			(adj[b] as Array).append(a)

	var seen: Dictionary = {}
	var groups: Array[Array] = []
	var sorted_ids: Array[String] = []
	for n in nodes:
		sorted_ids.append(str(n["id"]))
	sorted_ids.sort()

	for start in sorted_ids:
		if seen.has(start):
			continue
		var comp: Array[String] = []
		var stack: Array[String] = [start]
		while not stack.is_empty():
			var cur: String = stack.pop_back()
			if seen.has(cur):
				continue
			seen[cur] = true
			comp.append(cur)
			for nxt in adj[cur]:
				if not seen.has(nxt):
					stack.append(str(nxt))
		comp.sort()
		groups.append(comp)
	return groups

func rigid_clusters() -> Array[Array]:
	return connected_components(["rigid"])

func compute_mass_and_com() -> Dictionary:
	var total_mass := 0.0
	var weighted := Vector3.ZERO
	for n in nodes:
		var m := maxf(0.01, float(n.get("mass_kg", 1.0)))
		var p_arr: Array = n.get("position", [0.0, 0.0, 0.0])
		var p := Vector3(float(p_arr[0]), float(p_arr[1]), float(p_arr[2]))
		total_mass += m
		weighted += p * m
	var com := (weighted / total_mass) if total_mass > 0.0 else Vector3.ZERO
	return {
		"total_mass_kg": snappedf(total_mass, 0.01),
		"center_of_mass": com,
	}

func has_power_source() -> bool:
	for n in nodes:
		var part := CATALOG.get_part(str(n.get("catalog_id", "")))
		if bool(part.get("is_power_source", false)):
			return true
	return false

func summary() -> Dictionary:
	var comps := connected_components()
	var clusters := rigid_clusters()
	var mass_info := compute_mass_and_com()
	var joint_count := 0
	var motor_count := 0
	for e in edges:
		var et := str(e.get("edge_type", "rigid"))
		if et != "rigid" and et != "electric":
			joint_count += 1
		if bool(e.get("motor_enabled", false)):
			motor_count += 1
	return {
		"node_count": nodes.size(),
		"edge_count": edges.size(),
		"components": comps.size(),
		"rigid_clusters": clusters.size(),
		"joint_count": joint_count,
		"motor_count": motor_count,
		"has_power_source": has_power_source(),
		"total_mass_kg": mass_info["total_mass_kg"],
		"center_of_mass": mass_info["center_of_mass"],
		"canonical_hash": canonical_hash(),
		"valid": not has_cycle() and nodes.size() <= MAX_PARTS,
	}

func canonical_dict() -> Dictionary:
	var norm_nodes: Array[Dictionary] = []
	for n in nodes:
		var pos := _round_vec_arr(n.get("position", [0, 0, 0]))
		var rot := _round_vec_arr(n.get("rotation", [0, 0, 0]))
		var dims := _round_vec_arr(n.get("dimensions", [1, 0.5, 0.5]))
		var socks_in: Array = n.get("sockets", [])
		var norm_socks: Array[Dictionary] = []
		for s in socks_in:
			if not (s is Dictionary):
				continue
			norm_socks.append({
				"id": str(s.get("id", "")),
				"family": str(s.get("family", "")),
				"position_m": _round_vec_arr(s.get("position_m", [0, 0, 0])),
				"direction": _round_vec_arr(s.get("direction", [0, 0, 1])),
				"joint_role": str(s.get("joint_role", "rigid")),
				"joint_axis": _round_vec_arr(s.get("joint_axis", [0, 0, 1])),
			})
		norm_socks.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
			return str(a["id"]) < str(b["id"])
		)
		norm_nodes.append({
			"id": str(n.get("id", "")),
			"catalog_id": str(n.get("catalog_id", "")),
			"legacy_kind": int(n.get("legacy_kind", -1)),
			"position": pos,
			"rotation": rot,
			"dimensions": dims,
			"mass_kg": _round_f(float(n.get("mass_kg", 1.0))),
			"material_id": str(n.get("material_id", "steel")),
			"anchored": bool(n.get("anchored", false)),
			"sockets": norm_socks,
		})
	norm_nodes.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return str(a["id"]) < str(b["id"])
	)

	var norm_edges: Array[Dictionary] = []
	for e in edges:
		var fn := str(e.get("from_node", ""))
		var fs := str(e.get("from_socket", ""))
		var tn := str(e.get("to_node", ""))
		var ts := str(e.get("to_socket", ""))
		norm_edges.append({
			"id": str(e.get("id", "")),
			"from_node": fn,
			"from_socket": fs,
			"to_node": tn,
			"to_socket": ts,
			"edge_type": str(e.get("edge_type", "rigid")),
			"axis_local": _round_vec_arr(e.get("axis_local", [0, 0, 1])),
			"stiffness": _round_f(float(e.get("stiffness", 0.0))),
			"damping": _round_f(float(e.get("damping", 0.0))),
			"motor_enabled": bool(e.get("motor_enabled", false)),
			"motor_target_vel": _round_f(float(e.get("motor_target_vel", 0.0))),
			"motor_max_torque": _round_f(float(e.get("motor_max_torque", 0.0))),
		})
	norm_edges.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return str(a["id"]) < str(b["id"])
	)

	return {
		"schema": SCHEMA,
		"nodes": norm_nodes,
		"edges": norm_edges,
	}

func canonical_hash() -> String:
	var c := canonical_dict()
	var serialized := JSON.stringify(c, "", true)
	return serialized.sha256_text()

func to_dict() -> Dictionary:
	var out := canonical_dict()
	out["hash"] = canonical_hash()
	out["next_seq"] = _next_seq
	return out

func duplicate_graph() -> GenesisMachineGraph:
	var copy := GenesisMachineGraph.new()
	copy.nodes = nodes.duplicate(true)
	copy.edges = edges.duplicate(true)
	copy._next_seq = _next_seq
	return copy

static func _valid_vec3_array(arr: Variant, limit: float, positive_only: bool = false) -> bool:
	if not (arr is Array) or (arr as Array).size() != 3:
		return false
	for v in arr:
		if not (v is int or v is float):
			return false
		var fv := float(v)
		if not is_finite(fv) or absf(fv) > limit:
			return false
		if positive_only and fv <= 0.0:
			return false
	return true

static func validate_dict(data: Variant) -> Dictionary:
	if not (data is Dictionary):
		return {"ok": false, "reason": "MachineGraph payload must be a Dictionary"}
	var d: Dictionary = data
	if str(d.get("schema", "")) != SCHEMA:
		return {"ok": false, "reason": "Invalid MachineGraph schema"}
	var raw_nodes: Variant = d.get("nodes", null)
	var raw_edges: Variant = d.get("edges", null)
	if not (raw_nodes is Array) or not (raw_edges is Array):
		return {"ok": false, "reason": "Missing nodes or edges array"}
	var n_arr: Array = raw_nodes
	var e_arr: Array = raw_edges
	if n_arr.size() > MAX_PARTS:
		return {"ok": false, "reason": "Node count exceeds part budget (%d > %d)" % [n_arr.size(), MAX_PARTS]}
	if e_arr.size() > MAX_EDGES:
		return {"ok": false, "reason": "Edge count exceeds edge budget"}

	var node_map: Dictionary = {}
	for item in n_arr:
		if not (item is Dictionary):
			return {"ok": false, "reason": "Node entry must be a Dictionary"}
		var n: Dictionary = item
		var nid := str(n.get("id", ""))
		if nid.is_empty() or nid.length() > 80:
			return {"ok": false, "reason": "Invalid node ID"}
		if node_map.has(nid):
			return {"ok": false, "reason": "Duplicate node ID: " + nid}
		var cid := str(n.get("catalog_id", ""))
		if not CATALOG.has_part(cid):
			return {"ok": false, "reason": "Unknown catalog ID: " + cid}
		if not _valid_vec3_array(n.get("position", null), BOUND_M):
			return {"ok": false, "reason": "Non-finite or out-of-bounds node position"}
		if not _valid_vec3_array(n.get("rotation", null), 100.0):
			return {"ok": false, "reason": "Non-finite node rotation"}
		if not _valid_vec3_array(n.get("dimensions", null), 50.0, true):
			return {"ok": false, "reason": "Invalid node dimensions"}
		var mass_v: Variant = n.get("mass_kg", null)
		if not (mass_v is int or mass_v is float) or not is_finite(float(mass_v)) or float(mass_v) <= 0.0 or float(mass_v) > 50000.0:
			return {"ok": false, "reason": "Invalid node mass_kg"}
		var socks: Variant = n.get("sockets", null)
		if not (socks is Array) or (socks as Array).size() > 24:
			return {"ok": false, "reason": "Invalid sockets array on node " + nid}
		var sock_map: Dictionary = {}
		for s in socks:
			if not (s is Dictionary):
				return {"ok": false, "reason": "Socket must be a Dictionary"}
			var sid := str(s.get("id", ""))
			var sfam := str(s.get("family", ""))
			if sid.is_empty() or sock_map.has(sid):
				return {"ok": false, "reason": "Duplicate or empty socket ID on " + nid}
			if not (sfam in CATALOG.VALID_FAMILIES):
				return {"ok": false, "reason": "Unknown socket family: " + sfam}
			if not _valid_vec3_array(s.get("position_m", null), 50.0) or not _valid_vec3_array(s.get("direction", null), 2.0):
				return {"ok": false, "reason": "Invalid socket geometry on " + nid}
			sock_map[sid] = sfam
		node_map[nid] = sock_map

	var edge_ids: Dictionary = {}
	var used_sockets: Dictionary = {}
	var adj: Dictionary = {}
	for nid in node_map.keys():
		adj[nid] = []

	for item in e_arr:
		if not (item is Dictionary):
			return {"ok": false, "reason": "Edge entry must be a Dictionary"}
		var e: Dictionary = item
		var eid := str(e.get("id", ""))
		if eid.is_empty() or eid.length() > 80 or edge_ids.has(eid):
			return {"ok": false, "reason": "Duplicate or invalid edge ID: " + eid}
		edge_ids[eid] = true
		var fn := str(e.get("from_node", ""))
		var fs := str(e.get("from_socket", ""))
		var tn := str(e.get("to_node", ""))
		var ts := str(e.get("to_socket", ""))
		var et := str(e.get("edge_type", ""))
		if fn == tn:
			return {"ok": false, "reason": "Cyclic self-loop edge on " + fn}
		if not (et in VALID_EDGE_TYPES):
			return {"ok": false, "reason": "Unknown edge type: " + et}
		if not node_map.has(fn) or not node_map.has(tn):
			return {"ok": false, "reason": "Dangling edge endpoint"}
		var sm_a: Dictionary = node_map[fn]
		var sm_b: Dictionary = node_map[tn]
		if not sm_a.has(fs) or not sm_b.has(ts):
			return {"ok": false, "reason": "Dangling socket reference in edge " + eid}
		var fam_a := str(sm_a[fs])
		var fam_b := str(sm_b[ts])
		if not CATALOG.socket_families_compatible(fam_a, fam_b):
			return {"ok": false, "reason": "Incompatible socket classes in edge %s: %s vs %s" % [eid, fam_a, fam_b]}
		var key_a := fn + "::" + fs
		var key_b := tn + "::" + ts
		if used_sockets.has(key_a) or used_sockets.has(key_b):
			return {"ok": false, "reason": "Socket occupied by multiple edges"}
		used_sockets[key_a] = true
		used_sockets[key_b] = true
		if not _valid_vec3_array(e.get("axis_local", [0, 0, 1]), 2.0):
			return {"ok": false, "reason": "Invalid edge axis_local"}
		for num_k in ["stiffness", "damping", "motor_target_vel", "motor_max_torque"]:
			var nv: Variant = e.get(num_k, 0.0)
			if not (nv is int or nv is float) or not is_finite(float(nv)) or absf(float(nv)) > 100000.0:
				return {"ok": false, "reason": "Non-finite edge parameter: " + num_k}
		(adj[fn] as Array).append(tn)
		(adj[tn] as Array).append(fn)

	# Reject cyclic graphs
	var visited: Dictionary = {}
	for start in adj.keys():
		if visited.has(start):
			continue
		var stack: Array = [[start, ""]]
		while not stack.is_empty():
			var pair: Array = stack.pop_back()
			var cur: String = pair[0]
			var parent: String = pair[1]
			if visited.has(cur):
				return {"ok": false, "reason": "Cyclic graph detected at node " + cur}
			visited[cur] = true
			for nxt in adj[cur]:
				if nxt == parent:
					continue
				if visited.has(nxt):
					return {"ok": false, "reason": "Cyclic graph edge between %s and %s" % [cur, nxt]}
				stack.append([nxt, cur])

	if d.has("hash"):
		var temp := GenesisMachineGraph.new()
		for n in n_arr:
			temp.nodes.append((n as Dictionary).duplicate(true))
		for e in e_arr:
			temp.edges.append((e as Dictionary).duplicate(true))
		if str(d["hash"]) != temp.canonical_hash():
			return {"ok": false, "reason": "MachineGraph hash mismatch"}

	return {"ok": true, "reason": "OK"}

static func valid_serialized(data: Variant) -> bool:
	return bool(validate_dict(data).get("ok", false))

static func from_dict(data: Variant) -> GenesisMachineGraph:
	var check := validate_dict(data)
	if not bool(check.get("ok", false)):
		return null
	var d: Dictionary = data
	var g := GenesisMachineGraph.new()
	for n in d["nodes"]:
		g.nodes.append((n as Dictionary).duplicate(true))
	for e in d["edges"]:
		g.edges.append((e as Dictionary).duplicate(true))
	g._next_seq = maxi(g.nodes.size() + 1, int(d.get("next_seq", g.nodes.size() + 1)))
	return g

static func from_legacy_assembly(parts: Array) -> GenesisMachineGraph:
	var g := GenesisMachineGraph.new()
	for p_item in parts:
		if not (p_item is Dictionary):
			continue
		var kind := int(p_item.get("kind", 0))
		var spec := CATALOG.legacy_part_spec(kind)
		if spec.is_empty():
			continue
		var xyz: Array = p_item.get("p", [0.0, 0.0, 0.0])
		var rot := float(p_item.get("rot", 0.0))
		var pos := Vector3(float(xyz[0]), float(xyz[1]), float(xyz[2]))
		var xform := Transform3D(Basis(Vector3.UP, rot), pos)
		var dims: Vector3 = spec["dimensions"]
		var nid := g.next_node_id("legacy")
		var anchored := bool(spec.get("is_anchor_capable", false))
		var node := make_node_record(
			nid,
			str(spec["id"]),
			xform,
			dims,
			float(spec.get("mass_kg", 5.0)),
			str(spec.get("material_id", "wood")),
			spec.get("sockets", []),
			anchored,
			kind
		)
		g.add_node(node)
	return g
