extends RefCounted
class_name GenesisPartCatalog

# Runtime loader and kinematics/socket enrichment for data/part_catalog.json.
# Does not alter part_catalog.json on disk (preserves static schema & status checks).

const CATALOG_PATH := "res://data/part_catalog.json"
const EXPECTED_SCHEMA := "wonderforge.genesis.part-catalog.v1"

const LEGACY_MAP: Array[Dictionary] = [
	{"kind": 0, "id": "struct.beam.wood", "label": "Timber", "dims": [3.5, 0.35, 1.0], "color": "ae8158", "resource": "timber"},
	{"kind": 1, "id": "struct.foundation", "label": "Stone", "dims": [2.0, 1.0, 2.0], "color": "9aa5a1", "resource": "stone"},
	{"kind": 2, "id": "struct.strut", "label": "Steel", "dims": [3.0, 0.35, 0.35], "color": "668aa5", "resource": "alloy"},
	{"kind": 3, "id": "struct.window", "label": "Glass", "dims": [2.0, 2.0, 0.2], "color": "bce8de", "resource": "timber"},
	{"kind": 4, "id": "power.battery", "label": "Copper", "dims": [0.8, 1.0, 0.8], "color": "d79a59", "resource": "alloy"},
	{"kind": 5, "id": "power.motor", "label": "Energy", "dims": [0.75, 0.75, 0.75], "color": "59f1d4", "resource": "alloy"},
]

const SOCKET_COLORS := {
	"stud": Color("efc889"),
	"axle": Color("67b9b3"),
	"hinge": Color("7ce89d"),
	"spring": Color("b58df0"),
	"slider": Color("6da6f2"),
	"hydraulic": Color("f08e52"),
	"gear": Color("edac52"),
	"belt": Color("d488c6"),
	"rope": Color("c7b38b"),
	"electric_low": Color("59f1d4"),
}

const VALID_FAMILIES := [
	"stud", "axle", "hinge", "spring", "slider",
	"hydraulic", "gear", "belt", "rope", "electric_low",
]

static var _cache: Dictionary = {}

static func reload() -> Dictionary:
	_cache.clear()
	return _ensure_loaded()

static func _ensure_loaded() -> Dictionary:
	if not _cache.is_empty():
		return _cache
	if not FileAccess.file_exists(CATALOG_PATH):
		push_error("GenesisPartCatalog: missing " + CATALOG_PATH)
		return {}
	var raw := FileAccess.get_file_as_string(CATALOG_PATH)
	var parsed: Variant = JSON.parse_string(raw)
	if not (parsed is Dictionary):
		push_error("GenesisPartCatalog: invalid JSON in " + CATALOG_PATH)
		return {}
	var data: Dictionary = parsed
	if str(data.get("schema", "")) != EXPECTED_SCHEMA:
		push_error("GenesisPartCatalog: unexpected schema " + str(data.get("schema", "")))
		return {}
	var raw_parts: Variant = data.get("parts", [])
	if not (raw_parts is Array):
		return {}

	var by_id: Dictionary = {}
	var ordered_ids: Array[String] = []
	var by_category: Dictionary = {}

	for entry in raw_parts:
		if not (entry is Dictionary):
			continue
		var part := _enrich_part(entry)
		var pid: String = part["id"]
		by_id[pid] = part
		ordered_ids.append(pid)
		var cat: String = part["category"]
		if not by_category.has(cat):
			by_category[cat] = []
		(by_category[cat] as Array).append(pid)

	_cache = {
		"schema": EXPECTED_SCHEMA,
		"by_id": by_id,
		"ordered_ids": ordered_ids,
		"by_category": by_category,
	}
	return _cache

static func _enrich_part(raw: Dictionary) -> Dictionary:
	var pid: String = str(raw.get("id", ""))
	var dims_arr: Array = raw.get("dimensions_m", [1.0, 0.5, 0.5])
	var dims := Vector3(float(dims_arr[0]), float(dims_arr[1]), float(dims_arr[2]))
	var category: String = str(raw.get("category", "structure"))
	var material_id: String = str(raw.get("material_id", "steel"))
	var family: String = str(raw.get("connector_family", "stud"))
	var resource_key: String = str(raw.get("resource", "alloy"))
	var cost_units: float = float(raw.get("cost_units", 1.0))
	var cost_int: int = maxi(1, int(ceil(cost_units)))

	var part: Dictionary = raw.duplicate(true)
	part["dimensions"] = dims
	part["cost_int"] = cost_int
	part["proxy_kind"] = _proxy_kind_for(pid, category, material_id)
	part["color_hex"] = _color_for(pid, material_id, family)
	part["shape_kind"] = _shape_for(pid, family)
	part["is_anchor_capable"] = pid in ["struct.foundation", "struct.tower"]
	part["is_power_source"] = pid in ["power.battery", "power.solar", "power.turbine"]
	part["is_motor"] = pid in ["power.motor", "power.turbine"]
	part["sockets"] = _build_sockets(raw.get("sockets", []), pid, dims, family)
	return part

static func _proxy_kind_for(pid: String, category: String, material_id: String) -> int:
	for row in LEGACY_MAP:
		if str(row["id"]) == pid:
			return int(row["kind"])
	if material_id == "stone":
		return 1
	if material_id == "glass":
		return 3
	if material_id == "wood" or category == "cargo":
		return 0
	if category == "power" or category == "control":
		return 5 if pid.begins_with("power.motor") or pid == "power.lamp" else 4
	return 2

static func _color_for(pid: String, material_id: String, family: String) -> String:
	if pid == "power.motor" or pid == "power.turbine":
		return "ae7954"
	if pid == "power.battery":
		return "d79a59"
	if pid == "power.lamp":
		return "efc889"
	if pid == "power.solar":
		return "457b9d"
	if pid == "control.switch" or pid == "control.timer" or pid.begins_with("control.sensor"):
		return "59f1d4"
	if pid == "motion.hinge" or pid == "control.lever":
		return "7ce89d"
	if pid == "motion.spring":
		return "b58df0"
	if pid == "motion.piston" or pid == "motion.slider":
		return "edac52"
	match material_id:
		"wood": return "ae8158"
		"stone": return "9aa5a1"
		"glass": return "bce8de"
		"rubber": return "2c3339"
		"copper": return "ae7954"
		"cloth": return "b9745c"
		_:
			if family == "axle":
				return "5d849e"
			return "668aa5"

static func _shape_for(pid: String, family: String) -> String:
	if pid.begins_with("wheel."):
		return "wheel"
	if pid.begins_with("motion.gear"):
		return "gear"
	if pid == "motion.axle" or pid == "motion.bearing" or pid == "motion.pulley":
		return "cylinder"
	if pid == "motion.spring":
		return "spring"
	if pid == "motion.piston" or pid == "motion.slider":
		return "slider"
	if pid == "motion.hinge" or pid == "vehicle.steering" or pid == "control.lever" or pid == "cargo.hitch":
		return "hinge"
	if pid == "power.motor" or pid == "power.turbine":
		return "motor"
	if pid == "vehicle.propeller" or pid == "vehicle.rotor":
		return "rotor"
	if pid == "power.lamp":
		return "lamp"
	if pid == "vehicle.seat":
		return "seat"
	if family == "rope":
		return "rope"
	return "box"

static func _make_socket(sid: String, family: String, pos: Vector3, dir: Vector3, joint_role: String = "rigid", joint_axis: Vector3 = Vector3.FORWARD) -> Dictionary:
	return {
		"id": sid,
		"family": family,
		"position_m": [pos.x, pos.y, pos.z],
		"direction": [dir.x, dir.y, dir.z],
		"joint_role": joint_role,
		"joint_axis": [joint_axis.x, joint_axis.y, joint_axis.z],
	}

static func _build_sockets(raw_sockets: Variant, pid: String, dims: Vector3, family: String) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var hx := dims.x * 0.5
	var hy := dims.y * 0.5
	var hz := dims.z * 0.5
	var default_role := _default_joint_role(pid, family)

	if raw_sockets is Array:
		for s in raw_sockets:
			if not (s is Dictionary):
				continue
			var pos_arr: Array = s.get("position_m", [0, 0, 0])
			var dir_arr: Array = s.get("direction", [0, 0, 1])
			var s_fam: String = str(s.get("family", family))
			var dir_v := Vector3(float(dir_arr[0]), float(dir_arr[1]), float(dir_arr[2])).normalized()
			var axis := Vector3(0, 0, 1)
			if s_fam == "hinge" or s_fam == "axle":
				axis = dir_v
			elif s_fam in ["spring", "slider", "hydraulic", "gear"]:
				axis = Vector3.UP
			out.append(_make_socket(
				str(s.get("id", "A")),
				s_fam,
				Vector3(float(pos_arr[0]), float(pos_arr[1]), float(pos_arr[2])),
				dir_v,
				default_role,
				axis
			))

	# Enrich parts with physically accurate mounting & multi-face sockets while keeping
	# incompatible-family tests honest (e.g. wheels/axles/rotors NEVER gain stud sockets).
	if family == "stud":
		out.append(_make_socket("X_NEG", "stud", Vector3(-hx, 0.0, 0.0), Vector3.LEFT, "rigid"))
		out.append(_make_socket("X_POS", "stud", Vector3(hx, 0.0, 0.0), Vector3.RIGHT, "rigid"))
		out.append(_make_socket("Y_NEG", "stud", Vector3(0.0, -hy, 0.0), Vector3.DOWN, "rigid"))
		out.append(_make_socket("Y_POS", "stud", Vector3(0.0, hy, 0.0), Vector3.UP, "rigid"))
	elif pid in ["motion.hinge", "vehicle.steering", "control.lever", "cargo.hitch"]:
		# Fixed leaf mounts rigidly onto studs; swinging leaf creates a real hinge joint.
		out.append(_make_socket("MOUNT_FIXED", "stud", Vector3(-hx, 0.0, 0.0), Vector3.LEFT, "rigid"))
		out.append(_make_socket("MOUNT_SWING", "stud", Vector3(hx, 0.0, 0.0), Vector3.RIGHT, "hinge", Vector3.BACK))
	elif pid in ["power.motor", "motion.bearing", "power.turbine"]:
		# Housing mounts rigidly to frames/footings via all 4 side studs; shaft A/B remain axle-only.
		out.append(_make_socket("MOUNT_BOTTOM", "stud", Vector3(0.0, -hy, 0.0), Vector3.DOWN, "rigid"))
		out.append(_make_socket("MOUNT_TOP", "stud", Vector3(0.0, hy, 0.0), Vector3.UP, "rigid"))
		out.append(_make_socket("MOUNT_X_NEG", "stud", Vector3(-hx, 0.0, 0.0), Vector3.LEFT, "rigid"))
		out.append(_make_socket("MOUNT_X_POS", "stud", Vector3(hx, 0.0, 0.0), Vector3.RIGHT, "rigid"))
	elif pid == "motion.spring":
		out.append(_make_socket("MOUNT_BASE", "stud", Vector3(0.0, -hy, 0.0), Vector3.DOWN, "rigid"))
		out.append(_make_socket("MOUNT_HEAD", "stud", Vector3(0.0, hy, 0.0), Vector3.UP, "spring", Vector3.UP))
	elif pid == "motion.slider":
		out.append(_make_socket("MOUNT_BASE", "stud", Vector3(0.0, -hy, 0.0), Vector3.DOWN, "rigid"))
		out.append(_make_socket("MOUNT_HEAD", "stud", Vector3(0.0, hy, 0.0), Vector3.UP, "slider", Vector3.UP))
	elif pid == "motion.piston":
		out.append(_make_socket("MOUNT_BASE", "stud", Vector3(0.0, -hy, 0.0), Vector3.DOWN, "rigid"))
		out.append(_make_socket("MOUNT_HEAD", "stud", Vector3(0.0, hy, 0.0), Vector3.UP, "hydraulic", Vector3.UP))
	elif pid.begins_with("motion.gear"):
		out.append(_make_socket("HUB_TOP", "axle", Vector3(0.0, hy, 0.0), Vector3.UP, "axle", Vector3.UP))
		out.append(_make_socket("HUB_BOTTOM", "axle", Vector3(0.0, -hy, 0.0), Vector3.DOWN, "axle", Vector3.UP))
		out.append(_make_socket("GEAR_X_NEG", "gear", Vector3(-hx, 0.0, 0.0), Vector3.LEFT, "gear", Vector3.UP))
		out.append(_make_socket("GEAR_X_POS", "gear", Vector3(hx, 0.0, 0.0), Vector3.RIGHT, "gear", Vector3.UP))
	elif family == "electric_low":
		out.append(_make_socket("MOUNT_BOTTOM", "stud", Vector3(0.0, -hy, 0.0), Vector3.DOWN, "rigid"))
		out.append(_make_socket("MOUNT_TOP", "stud", Vector3(0.0, hy, 0.0), Vector3.UP, "rigid"))
		out.append(_make_socket("MOUNT_X_NEG", "stud", Vector3(-hx, 0.0, 0.0), Vector3.LEFT, "rigid"))
		out.append(_make_socket("MOUNT_X_POS", "stud", Vector3(hx, 0.0, 0.0), Vector3.RIGHT, "rigid"))
	elif pid in ["motion.pulley", "motion.belt", "motion.rope"]:
		out.append(_make_socket("MOUNT_BOTTOM", "stud", Vector3(0.0, -hy, 0.0), Vector3.DOWN, "rigid"))

	return out

static func _default_joint_role(pid: String, family: String) -> String:
	match family:
		"axle": return "axle"
		"hinge": return "hinge"
		"spring": return "spring"
		"slider": return "slider"
		"hydraulic": return "hydraulic"
		"gear": return "gear"
		"belt": return "belt"
		"rope": return "rope"
		"electric_low": return "electric"
		_:
			if pid == "motion.hinge":
				return "hinge"
			return "rigid"

static func all_ids() -> Array[String]:
	var c := _ensure_loaded()
	var res: Array[String] = []
	for pid in c.get("ordered_ids", []):
		res.append(str(pid))
	return res

static func count() -> int:
	return all_ids().size()

static func has_part(pid: String) -> bool:
	var c := _ensure_loaded()
	return (c.get("by_id", {}) as Dictionary).has(pid)

static func get_part(pid: String) -> Dictionary:
	var c := _ensure_loaded()
	var by_id: Dictionary = c.get("by_id", {})
	if not by_id.has(pid):
		return {}
	return (by_id[pid] as Dictionary).duplicate(true)

static func categories() -> Array[String]:
	return ["all", "structure", "motion", "vehicle", "power", "control", "cargo"]

static func ids_for_category(category: String) -> Array[String]:
	if category == "all" or category.is_empty():
		return all_ids()
	var c := _ensure_loaded()
	var by_cat: Dictionary = c.get("by_category", {})
	var res: Array[String] = []
	for pid in by_cat.get(category, []):
		res.append(str(pid))
	return res

static func legacy_to_id(kind: int) -> String:
	if kind >= 0 and kind < LEGACY_MAP.size():
		return str(LEGACY_MAP[kind]["id"])
	return "struct.beam.wood"

static func legacy_part_spec(kind: int) -> Dictionary:
	var idx := clampi(kind, 0, LEGACY_MAP.size() - 1)
	var row: Dictionary = LEGACY_MAP[idx]
	var base := get_part(str(row["id"]))
	if base.is_empty():
		return {}
	var dims_arr: Array = row["dims"]
	var dims := Vector3(float(dims_arr[0]), float(dims_arr[1]), float(dims_arr[2]))
	base["dimensions_m"] = dims_arr.duplicate()
	base["dimensions"] = dims
	base["legacy_kind"] = idx
	base["legacy_label"] = str(row["label"])
	base["color_hex"] = str(row["color"])
	base["legacy_resource"] = str(row["resource"])
	base["cost_int"] = 1
	# Scale socket positions to match the legacy physical box extents.
	base["sockets"] = _rescale_sockets_for_dims(base.get("sockets", []), dims)
	return base

static func _rescale_sockets_for_dims(sockets: Array, dims: Vector3) -> Array[Dictionary]:
	var hx := dims.x * 0.5
	var hy := dims.y * 0.5
	var hz := dims.z * 0.5
	var out: Array[Dictionary] = []
	for s in sockets:
		if not (s is Dictionary):
			continue
		var copy: Dictionary = s.duplicate(true)
		var dir_arr: Array = copy.get("direction", [0, 0, 1])
		var d := Vector3(float(dir_arr[0]), float(dir_arr[1]), float(dir_arr[2]))
		copy["position_m"] = [d.x * hx, d.y * hy, d.z * hz]
		out.append(copy)
	return out

static func socket_families_compatible(fam_a: String, fam_b: String) -> bool:
	if fam_a.is_empty() or fam_b.is_empty():
		return false
	if not (fam_a in VALID_FAMILIES) or not (fam_b in VALID_FAMILIES):
		return false
	return fam_a == fam_b

static func socket_color(family: String) -> Color:
	return SOCKET_COLORS.get(family, Color("eff7f1"))

static func edge_type_for_sockets(
	part_a: Dictionary,
	sock_a: Dictionary,
	part_b: Dictionary,
	sock_b: Dictionary,
	basis_a: Basis = Basis.IDENTITY,
	basis_b: Basis = Basis.IDENTITY
) -> Dictionary:
	var role_a := str(sock_a.get("joint_role", "rigid"))
	var role_b := str(sock_b.get("joint_role", "rigid"))
	var edge_type := "rigid"
	var axis := Vector3.BACK
	var motor := false

	# Non-rigid kinematic roles take precedence over rigid stud mounts.
	# Always express axis_local in part_a (from_node) local space so PhysicsAssembly
	# derives the exact world axis via xa.basis * axis_local regardless of part_b rotation.
	if role_a != "rigid":
		edge_type = role_a
		var ax_a: Array = sock_a.get("joint_axis", [0, 0, 1])
		axis = Vector3(float(ax_a[0]), float(ax_a[1]), float(ax_a[2]))
	elif role_b != "rigid":
		edge_type = role_b
		var ax_b: Array = sock_b.get("joint_axis", [0, 0, 1])
		var axis_b_local := Vector3(float(ax_b[0]), float(ax_b[1]), float(ax_b[2]))
		axis = basis_a.inverse() * (basis_b * axis_b_local)

	if edge_type == "axle":
		if bool(part_a.get("is_motor", false)) or bool(part_b.get("is_motor", false)):
			motor = true
	elif edge_type == "hydraulic":
		motor = true

	if axis.length_squared() < 0.001:
		axis = Vector3.BACK
	axis = axis.normalized()

	var stiffness := 1400.0 if edge_type == "spring" else 0.0
	var damping := 45.0 if edge_type == "spring" else 0.0
	return {
		"edge_type": edge_type,
		"axis_local": [axis.x, axis.y, axis.z],
		"stiffness": stiffness,
		"damping": damping,
		"motor_enabled": motor,
		"motor_target_vel": 6.0 if motor else 0.0,
		"motor_max_torque": 35.0 if motor else 0.0,
	}
