extends SceneTree

# Gate P2 Automated Godot Engine Contracts:
# 1. PartCatalog loads all 42 parts + legacy 0..5 mapping + socket compatibility rules
# 2. MachineGraph deterministic hash + strict validation (duplicate IDs, dangling edges, NaN/Inf, unknown catalog, incompatible sockets, cyclic, oversized)
# 3. 100-step undo/redo graph hash & resource conservation
# 4. SnapSolver oriented socket snap + "WHY NOT?" diagnostics
# 5. Real Godot 3D physics simulations:
#    - unsupported dynamic assembly falls under gravity
#    - hinged arm swings under gravity while constrained
#    - motorized axle/rotor spins under drive while staying bounded
#    - weighted spring platform compresses and settles without NaN/explosions
#    - Pi 4B Explorer joint budget enforcement & Simulate/Reset lifecycle
# 6. GenesisSaveGuard round-trip with v1 assembly + machine_graph & corrupt machine_graph rejection

const CATALOG := preload("res://scripts/part_catalog.gd")
const GRAPH := preload("res://scripts/machine_graph.gd")
const SNAP := preload("res://scripts/snap_solver.gd")
const PHYS := preload("res://scripts/physics_assembly.gd")
const BUILDER := preload("res://scripts/world_builder.gd")
const SAVE := preload("res://scripts/save_guard.gd")
const ROVER := preload("res://scripts/rover_blueprint.gd")
const MAIN_SCENE := preload("res://scenes/Main.tscn")

var errors: Array[String] = []

func _initialize() -> void:
	call_deferred("_run")

func _check(ok: bool, msg: String) -> void:
	if not ok:
		errors.append(msg)
		push_error("WF P2 CONTRACT FAIL: " + msg)

func _wait_frames(n: int) -> void:
	for _i in range(n):
		await process_frame

func _wait_physics(n: int) -> void:
	for _i in range(n):
		await physics_frame

func _run() -> void:
	# 1. PartCatalog checks
	CATALOG.reload()
	_check(CATALOG.count() == 42, "PartCatalog loads all 42 parts (got %d)" % CATALOG.count())
	for cat in ["structure", "motion", "vehicle", "power", "control", "cargo"]:
		_check(not CATALOG.ids_for_category(cat).is_empty(), "Category '%s' populated" % cat)
	for k in range(6):
		var lspec := CATALOG.legacy_part_spec(k)
		_check(not lspec.is_empty() and int(lspec.get("legacy_kind", -1)) == k, "Legacy kind %d mapped" % k)
	_check(CATALOG.socket_families_compatible("stud", "stud"), "stud-stud compatible")
	_check(CATALOG.socket_families_compatible("axle", "axle"), "axle-axle compatible")
	_check(not CATALOG.socket_families_compatible("axle", "stud"), "axle-stud strictly incompatible")
	_check(not CATALOG.socket_families_compatible("hinge", "electric_low"), "hinge-electric_low strictly incompatible")

	# 2. MachineGraph deterministic hash & strict validation
	var g1 := GRAPH.new()
	var f_spec := CATALOG.get_part("struct.foundation")
	var m_spec := CATALOG.get_part("power.motor")
	var r_spec := CATALOG.get_part("vehicle.rotor")
	g1.add_node(GRAPH.make_node_record("n_found", "struct.foundation", Transform3D(Basis.IDENTITY, Vector3(0, 0.5, 0)), f_spec["dimensions"], f_spec["mass_kg"], f_spec["material_id"], f_spec["sockets"], true))
	g1.add_node(GRAPH.make_node_record("n_motor", "power.motor", Transform3D(Basis.IDENTITY, Vector3(0, 0.9, 0)), m_spec["dimensions"], m_spec["mass_kg"], m_spec["material_id"], m_spec["sockets"], false))
	var e_res := g1.add_edge({
		"id": "e1", "from_node": "n_found", "from_socket": "Y_POS",
		"to_node": "n_motor", "to_socket": "MOUNT_BOTTOM", "edge_type": "rigid"
	})
	_check(bool(e_res.get("ok", false)), "Valid rigid stud edge added")

	var h1 := g1.canonical_hash()
	var serialized := g1.to_dict()
	var g2 := GRAPH.from_dict(serialized)
	_check(g2 != null and g2.canonical_hash() == h1, "MachineGraph round-trip preserves deterministic canonical hash")

	# Reverse node order in a duplicate graph -> canonical_hash MUST match!
	var g_rev := GRAPH.new()
	g_rev.add_node(g1.get_node("n_motor"))
	g_rev.add_node(g1.get_node("n_found"))
	g_rev.add_edge(g1.edges[0])
	_check(g_rev.canonical_hash() == h1, "Canonical hash is invariant to node insertion order")

	# Strict validation rejections
	var bad_dup := serialized.duplicate(true)
	(bad_dup["nodes"] as Array).append((bad_dup["nodes"][0] as Dictionary).duplicate(true))
	bad_dup.erase("hash")
	_check(not GRAPH.valid_serialized(bad_dup), "Rejects duplicate node ID")

	var bad_dangling := serialized.duplicate(true)
	(bad_dangling["edges"] as Array).append({"id": "e_bad", "from_node": "n_found", "from_socket": "X_POS", "to_node": "missing_node", "to_socket": "A", "edge_type": "rigid", "axis_local": [0, 0, 1]})
	bad_dangling.erase("hash")
	_check(not GRAPH.valid_serialized(bad_dangling), "Rejects dangling edge endpoint")

	var bad_nan := serialized.duplicate(true)
	(bad_nan["nodes"][0]["position"] as Array)[0] = NAN
	bad_nan.erase("hash")
	_check(not GRAPH.valid_serialized(bad_nan), "Rejects NaN coordinates")

	var bad_cat := serialized.duplicate(true)
	bad_cat["nodes"][0]["catalog_id"] = "fake.nonexistent.part"
	bad_cat.erase("hash")
	_check(not GRAPH.valid_serialized(bad_cat), "Rejects unknown catalog ID")

	var bad_compat := serialized.duplicate(true)
	var w_spec := CATALOG.get_part("wheel.small")
	(bad_compat["nodes"] as Array).append(GRAPH.make_node_record("n_wheel", "wheel.small", Transform3D(Basis.IDENTITY, Vector3(0, 1.4, 0)), w_spec["dimensions"], w_spec["mass_kg"], w_spec["material_id"], w_spec["sockets"], false))
	(bad_compat["edges"] as Array).append({"id": "e_incompat", "from_node": "n_found", "from_socket": "X_POS", "to_node": "n_wheel", "to_socket": "A", "edge_type": "axle", "axis_local": [0, 0, 1]})
	bad_compat.erase("hash")
	_check(not GRAPH.valid_serialized(bad_compat), "Rejects incompatible socket classes (stud vs axle)")

	var bad_cycle := GRAPH.new()
	var b_spec := CATALOG.get_part("struct.beam.wood")
	bad_cycle.add_node(GRAPH.make_node_record("c1", "struct.beam.wood", Transform3D.IDENTITY, b_spec["dimensions"], 3.6, "wood", b_spec["sockets"]))
	bad_cycle.add_node(GRAPH.make_node_record("c2", "struct.beam.wood", Transform3D(Basis.IDENTITY, Vector3(2, 0, 0)), b_spec["dimensions"], 3.6, "wood", b_spec["sockets"]))
	bad_cycle.add_node(GRAPH.make_node_record("c3", "struct.beam.wood", Transform3D(Basis.IDENTITY, Vector3(4, 0, 0)), b_spec["dimensions"], 3.6, "wood", b_spec["sockets"]))
	var cyc_dict := bad_cycle.to_dict()
	cyc_dict["edges"] = [
		{"id": "ce1", "from_node": "c1", "from_socket": "X_POS", "to_node": "c2", "to_socket": "X_NEG", "edge_type": "rigid", "axis_local": [0, 0, 1]},
		{"id": "ce2", "from_node": "c2", "from_socket": "X_POS", "to_node": "c3", "to_socket": "X_NEG", "edge_type": "rigid", "axis_local": [0, 0, 1]},
		{"id": "ce3", "from_node": "c3", "from_socket": "X_POS", "to_node": "c1", "to_socket": "X_NEG", "edge_type": "rigid", "axis_local": [0, 0, 1]},
	]
	cyc_dict.erase("hash")
	_check(not GRAPH.valid_serialized(cyc_dict), "Rejects cyclic graph")

	var bad_big := {"schema": GRAPH.SCHEMA, "nodes": [], "edges": []}
	for i in range(301):
		(bad_big["nodes"] as Array).append(GRAPH.make_node_record("big_%d" % i, "struct.beam.wood", Transform3D(Basis.IDENTITY, Vector3(i * 3.0, 0, 0)), b_spec["dimensions"], 3.6, "wood", b_spec["sockets"]))
	_check(not GRAPH.valid_serialized(bad_big), "Rejects oversized graph > MAX_PARTS (300)")

	# 3. SnapSolver & WHY NOT? diagnostics
	var inv := {"timber": 10, "stone": 10, "alloy": 10, "copper": 10, "rubber": 10, "glass": 10, "cloth": 10}
	var snap_bad_sock := SNAP.evaluate_ray_hit(
		w_spec, Basis.IDENTITY, Vector3(1.0, 0.5, 0.0), Vector3.RIGHT,
		"n_found", g1, inv, true, true
	)
	_check(not bool(snap_bad_sock["legal"]) and snap_bad_sock["reason_code"] == "INCOMPATIBLE_SOCKET", "SnapSolver rejects wheel (axle) onto foundation (stud)")
	_check(str(snap_bad_sock["why_not"]).contains("axle") and str(snap_bad_sock["why_not"]).contains("stud"), "WHY NOT diagnostic names axle and stud")

	var snap_ok_motor := SNAP.evaluate_ray_hit(
		r_spec, Basis.IDENTITY, Vector3(0.0, 0.9, 0.25), Vector3.BACK,
		"n_motor", g1, inv, true, true
	)
	_check(bool(snap_ok_motor["legal"]) and not (snap_ok_motor["matched_connections"] as Array).is_empty(), "SnapSolver snaps rotor (axle) onto motor shaft (axle)")
	if bool(snap_ok_motor["legal"]):
		var edge0: Dictionary = snap_ok_motor["matched_connections"][0]
		_check(edge0["edge_type"] == "axle" and bool(edge0["motor_enabled"]), "Motor-to-rotor snap creates motorized axle edge")

	var snap_occupied := SNAP.evaluate_ray_hit(
		m_spec, Basis.IDENTITY, Vector3(0.0, 0.65, 0.0), Vector3.UP,
		"n_found", g1, inv, true, true
	)
	_check(not bool(snap_occupied["legal"]) and snap_occupied["reason_code"] == "SOCKET_OCCUPIED", "SnapSolver rejects already occupied socket")

	var snap_no_res := SNAP.evaluate_ray_hit(
		m_spec, Basis.IDENTITY, Vector3(5.0, 0.0, 5.0), Vector3.UP,
		"", g1, {"copper": 0}, true, true
	)
	_check(not bool(snap_no_res["legal"]) and snap_no_res["reason_code"] == "OUT_OF_RESOURCES", "SnapSolver rejects placement when out of resources")

	# 3B. Multi-axis Q+T rotation snap & axis_local conversion check + free-placement (V)
	var rot_qt := Basis(Vector3.UP, PI * 0.5) * Basis(Vector3.RIGHT, -PI * 0.5)
	var spring_spec := CATALOG.get_part("motion.spring")
	var snap_qt := SNAP.evaluate_ray_hit(
		spring_spec, rot_qt, Vector3(1.0, 0.5, 0.0), Vector3.RIGHT,
		"n_found", g1, inv, true, true
	)
	_check(bool(snap_qt["legal"]) and not (snap_qt["matched_connections"] as Array).is_empty(), "SnapSolver snaps Q+T rotated spring onto foundation X_POS")
	if bool(snap_qt["legal"]):
		var se: Dictionary = snap_qt["matched_connections"][0]
		var ax_arr: Array = se["axis_local"]
		var ax_v := Vector3(float(ax_arr[0]), float(ax_arr[1]), float(ax_arr[2]))
		# Foundation is unrotated, spring MOUNT_HEAD is local +Y rotated by rot_qt -> points along -X
		_check(absf(ax_v.x) > 0.9 and absf(ax_v.y) < 0.1, "axis_local transformed from rotated to_node into from_node space (got %s)" % str(ax_v))

	var snap_free := SNAP.evaluate_ray_hit(
		m_spec, rot_qt, Vector3(0.6, 0.65, 0.0), Vector3.UP,
		"n_found", g1, inv, false, true
	)
	_check(bool(snap_free["legal"]) and not bool(snap_free["snapped"]) and (snap_free["matched_connections"] as Array).is_empty(), "Snap-off (V) allows free placement with zero graph edges (%s)" % str(snap_free.get("why_not", "")))

	# 4. WorldBuilder 100-step Undo/Redo conservation + Simulate/Reset lifecycle
	var arena := Node3D.new()
	arena.name = "P2PhysicsArena"
	root.add_child(arena)
	var floor_body := StaticBody3D.new()
	var floor_col := CollisionShape3D.new()
	var floor_box := BoxShape3D.new()
	floor_box.size = Vector3(200.0, 2.0, 200.0)
	floor_col.shape = floor_box
	floor_col.position = Vector3(0.0, -1.0, 0.0)
	floor_body.add_child(floor_col)
	arena.add_child(floor_body)

	var wb := BUILDER.new()
	arena.add_child(wb)
	await _wait_frames(2)
	wb.set_active(true)

	# Place 3 base parts, record hash, then 10 more catalog parts, undo 10, redo 10
	for i in range(3):
		wb.select(0)
		wb.ghost.global_position = Vector3(i * 4.0, 0.5, -20.0)
		wb.preview_legal = true
		_check(wb.place(), "Base part %d placed" % i)
	var base_hash := wb.graph.canonical_hash()
	var catalog_seq := ["motion.hinge", "power.motor", "wheel.small", "motion.spring", "power.battery", "control.switch", "motion.gear16", "cargo.container", "struct.beam.steel", "vehicle.rotor"]
	var sim_inv := 100
	for i in range(catalog_seq.size()):
		var cid: String = catalog_seq[i]
		_check(wb.select_catalog_part(cid), "Selected catalog part " + cid)
		wb.ghost.global_position = Vector3(i * 3.0, 0.5, -10.0)
		wb.preview_legal = true
		var cost := int(wb.current_part_cost()["cost"])
		_check(wb.place(), "Catalog part placed: " + cid)
		sim_inv -= cost
	var peak_hash := wb.graph.canonical_hash()
	var peak_inv := sim_inv

	for _u in range(catalog_seq.size()):
		var uk := wb.undo_last()
		_check(uk >= 0, "Undo step succeeds")
		sim_inv += int(wb.last_undo_cost()["cost"])
	_check(wb.graph.canonical_hash() == base_hash and sim_inv == 100, "Undo restores exact MachineGraph hash and resources")

	for _r in range(catalog_seq.size()):
		var rc := int(wb.next_redo_cost()["cost"])
		_check(wb.redo_last(), "Redo step succeeds")
		sim_inv -= rc
	_check(wb.graph.canonical_hash() == peak_hash and sim_inv == peak_inv, "Redo restores exact MachineGraph hash and resources")

	# Test 100-command undo cap
	wb.clear_parts()
	for i in range(106):
		wb.select_catalog_part("motion.axle")
		wb.ghost.global_position = Vector3((i % 20) * 2.0, 0.5 + int(i / 20) * 2.0, 10.0)
		wb.preview_legal = true
		wb.place()
	_check(wb.undo_stack.size() == 100, "Undo stack strictly capped at 100 commands (got %d)" % wb.undo_stack.size())

	# 106 disconnected bodies exceeds Creator 64-body physics budget cleanly
	var over_sim := wb.start_simulation("creator")
	_check(not bool(over_sim.get("ok", false)) and bool(over_sim.get("budget_exceeded", false)), "Creator profile refuses >64 disconnected bodies with budget warning")

	# Test Simulate -> Reset restores exact hash on an assembly within physics budget
	wb.clear_parts()
	for i in range(6):
		wb.select_catalog_part("struct.beam.wood")
		wb.ghost.global_position = Vector3(i * 3.0, 1.5, 10.0)
		wb.preview_legal = true
		wb.place()
	var before_sim_hash := wb.graph.canonical_hash()
	var sim_res := wb.start_simulation("creator")
	_check(bool(sim_res.get("ok", false)) and wb.simulating and not wb.parts_root.visible, "WorldBuilder enters live physics simulation")
	await _wait_physics(15)
	wb.stop_simulation()
	_check(not wb.simulating and wb.parts_root.visible and wb.graph.canonical_hash() == before_sim_hash, "Stopping simulation restores exact MachineGraph hash")
	wb.clear_parts()

	# 5A. Real Physics Test 1: Unsupported dynamic assembly falls under gravity
	var phys_fall := PHYS.new()
	arena.add_child(phys_fall)
	var g_fall := GRAPH.new()
	var st_spec := CATALOG.get_part("struct.beam.steel")
	g_fall.add_node(GRAPH.make_node_record("f1", "struct.beam.wood", Transform3D(Basis.IDENTITY, Vector3(-20.0, 8.0, 0.0)), b_spec["dimensions"], 3.6, "wood", b_spec["sockets"], false))
	g_fall.add_node(GRAPH.make_node_record("f2", "struct.beam.steel", Transform3D(Basis.IDENTITY, Vector3(-18.0, 8.0, 0.0)), st_spec["dimensions"], 15.0, "steel", st_spec["sockets"], false))
	g_fall.add_edge({"id": "fe1", "from_node": "f1", "from_socket": "X_POS", "to_node": "f2", "to_socket": "X_NEG", "edge_type": "rigid", "axis_local": [0, 0, 1]})
	var c_fall := phys_fall.compile(g_fall, "creator")
	_check(bool(c_fall.get("ok", false)) and phys_fall.bodies.size() == 1 and not phys_fall.bodies[0].freeze, "Unanchored welded cluster compiles to 1 dynamic RigidBody3D")
	var start_y := phys_fall.bodies[0].global_position.y
	await _wait_physics(40)
	var end_y := phys_fall.bodies[0].global_position.y
	_check(end_y < start_y - 2.0 and phys_fall.all_finite(), "Unsupported assembly falls under gravity (y: %.2f -> %.2f)" % [start_y, end_y])
	phys_fall.queue_free()

	# 5B. Real Physics Test 2: Hinged arm swings under gravity while staying bounded
	var phys_hinge := PHYS.new()
	arena.add_child(phys_hinge)
	var g_hinge := GRAPH.new()
	var h_spec := CATALOG.get_part("motion.hinge")
	g_hinge.add_node(GRAPH.make_node_record("hf", "struct.foundation", Transform3D(Basis.IDENTITY, Vector3(0.0, 3.0, 0.0)), f_spec["dimensions"], 38.0, "stone", f_spec["sockets"], true))
	g_hinge.add_node(GRAPH.make_node_record("hh", "motion.hinge", Transform3D(Basis.IDENTITY, Vector3(1.25, 3.0, 0.0)), h_spec["dimensions"], 2.5, "steel", h_spec["sockets"], false))
	g_hinge.add_node(GRAPH.make_node_record("hb", "struct.beam.wood", Transform3D(Basis.IDENTITY, Vector3(2.5, 3.0, 0.0)), b_spec["dimensions"], 3.6, "wood", b_spec["sockets"], false))
	g_hinge.add_edge({"id": "he1", "from_node": "hf", "from_socket": "X_POS", "to_node": "hh", "to_socket": "MOUNT_FIXED", "edge_type": "rigid", "axis_local": [0, 0, 1]})
	g_hinge.add_edge({"id": "he2", "from_node": "hh", "from_socket": "MOUNT_SWING", "to_node": "hb", "to_socket": "X_NEG", "edge_type": "hinge", "axis_local": [0, 0, 1]})
	var c_hinge := phys_hinge.compile(g_hinge, "creator")
	_check(bool(c_hinge.get("ok", false)) and phys_hinge.bodies.size() == 2 and phys_hinge.joints.size() == 1, "Hinged arm compiles to 2 clusters + 1 HingeJoint3D")
	var arm_body: RigidBody3D = phys_hinge.node_to_body["hb"]
	var arm_y0 := arm_body.global_position.y
	var arm_basis0 := arm_body.global_transform.basis
	await _wait_physics(45)
	var arm_y1 := arm_body.global_position.y
	_check(arm_y1 < arm_y0 - 0.15 and not arm_basis0.is_equal_approx(arm_body.global_transform.basis), "Hinged arm swings downward under gravity (y: %.2f -> %.2f)" % [arm_y0, arm_y1])
	_check(arm_body.global_position.distance_to(Vector3(1.5, 3.0, 0.0)) < 2.2 and phys_hinge.all_finite(), "Hinged arm stays constrained to hinge pivot and finite")
	phys_hinge.queue_free()

	# 5C. Real Physics Test 3: Motorized axle / rotor actually rotates under drive
	var phys_motor := PHYS.new()
	arena.add_child(phys_motor)
	var g_motor := GRAPH.new()
	var bat_spec := CATALOG.get_part("power.battery")
	g_motor.add_node(GRAPH.make_node_record("mf", "struct.foundation", Transform3D(Basis.IDENTITY, Vector3(12.0, 2.0, 0.0)), f_spec["dimensions"], 38.0, "stone", f_spec["sockets"], true))
	g_motor.add_node(GRAPH.make_node_record("mbat", "power.battery", Transform3D(Basis.IDENTITY, Vector3(11.0, 2.3, 0.0)), bat_spec["dimensions"], 29.0, "steel", bat_spec["sockets"], false))
	g_motor.add_node(GRAPH.make_node_record("mm", "power.motor", Transform3D(Basis.IDENTITY, Vector3(12.0, 2.4, 0.0)), m_spec["dimensions"], 21.0, "steel", m_spec["sockets"], false))
	g_motor.add_node(GRAPH.make_node_record("mr", "vehicle.rotor", Transform3D(Basis.IDENTITY, Vector3(12.0, 2.4, 0.5)), r_spec["dimensions"], 14.0, "steel", r_spec["sockets"], false))
	g_motor.add_edge({"id": "me1", "from_node": "mf", "from_socket": "Y_POS", "to_node": "mm", "to_socket": "MOUNT_BOTTOM", "edge_type": "rigid", "axis_local": [0, 0, 1]})
	g_motor.add_edge({"id": "me2", "from_node": "mf", "from_socket": "X_NEG", "to_node": "mbat", "to_socket": "MOUNT_BOTTOM", "edge_type": "rigid", "axis_local": [0, 0, 1]})
	g_motor.add_edge({"id": "me3", "from_node": "mm", "from_socket": "B", "to_node": "mr", "to_socket": "A", "edge_type": "axle", "axis_local": [0, 0, 1], "motor_enabled": true, "motor_target_vel": 6.0, "motor_max_torque": 45.0})
	var c_motor := phys_motor.compile(g_motor, "creator")
	_check(bool(c_motor.get("ok", false)) and phys_motor.joints.size() == 1, "Motorized rotor compiles cleanly")
	var rotor_body: RigidBody3D = phys_motor.node_to_body["mr"]
	var r_basis0 := rotor_body.global_transform.basis
	var r_pos0 := rotor_body.global_position
	await _wait_physics(45)
	_check(not r_basis0.is_equal_approx(rotor_body.global_transform.basis) and rotor_body.angular_velocity.length() > 0.5, "Motorized rotor spins under constraint drive (ang_vel=%.2f)" % rotor_body.angular_velocity.length())
	_check(rotor_body.global_position.distance_to(r_pos0) < 0.35 and phys_motor.all_finite(), "Motorized rotor stays bounded at axle shaft")
	phys_motor.queue_free()

	# 5D. Real Physics Test 4: Weighted spring platform compresses and settles without NaN/explosions
	var phys_spring := PHYS.new()
	arena.add_child(phys_spring)
	var g_spring := GRAPH.new()
	var sp_spec := CATALOG.get_part("motion.spring")
	var pan_spec := CATALOG.get_part("struct.panel.wood")
	var cr_spec := CATALOG.get_part("cargo.container")
	g_spring.add_node(GRAPH.make_node_record("sf", "struct.foundation", Transform3D(Basis.IDENTITY, Vector3(24.0, 0.5, 0.0)), f_spec["dimensions"], 38.0, "stone", f_spec["sockets"], true))
	g_spring.add_node(GRAPH.make_node_record("ss", "motion.spring", Transform3D(Basis.IDENTITY, Vector3(24.0, 1.15, 0.0)), sp_spec["dimensions"], 3.0, "steel", sp_spec["sockets"], false))
	g_spring.add_node(GRAPH.make_node_record("sp", "struct.panel.wood", Transform3D(Basis.IDENTITY, Vector3(24.0, 1.8, 0.0)), pan_spec["dimensions"], 4.0, "wood", pan_spec["sockets"], false))
	g_spring.add_node(GRAPH.make_node_record("sc", "cargo.container", Transform3D(Basis.IDENTITY, Vector3(24.0, 2.1, 0.0)), cr_spec["dimensions"], 25.0, "wood", cr_spec["sockets"], false))
	g_spring.add_edge({"id": "se1", "from_node": "sf", "from_socket": "Y_POS", "to_node": "ss", "to_socket": "MOUNT_BASE", "edge_type": "rigid", "axis_local": [0, 0, 1]})
	g_spring.add_edge({"id": "se2", "from_node": "ss", "from_socket": "MOUNT_HEAD", "to_node": "sp", "to_socket": "Y_NEG", "edge_type": "spring", "axis_local": [0, 1, 0], "stiffness": 1400.0, "damping": 55.0})
	g_spring.add_edge({"id": "se3", "from_node": "sp", "from_socket": "Y_POS", "to_node": "sc", "to_socket": "Y_NEG", "edge_type": "rigid", "axis_local": [0, 0, 1]})
	var c_spring := phys_spring.compile(g_spring, "explorer")
	_check(bool(c_spring.get("ok", false)) and phys_spring.joints.size() == 1, "Weighted spring platform compiles under Explorer budget")
	var plat_body: RigidBody3D = phys_spring.node_to_body["sp"]
	var py0 := plat_body.global_position.y
	await _wait_physics(70)
	var py1 := plat_body.global_position.y
	_check(py1 < py0 - 0.03 and py1 > py0 - 0.70, "Weighted spring platform compresses within travel limit (y: %.3f -> %.3f)" % [py0, py1])
	_check(plat_body.linear_velocity.length() < 1.5 and phys_spring.all_finite(), "Weighted spring platform settles without explosions (vel=%.3f)" % plat_body.linear_velocity.length())
	phys_spring.queue_free()

	# 5E. Explorer budget cap enforcement (17 joints > 16 max_joints in explorer)
	var g_over := GRAPH.new()
	g_over.add_node(GRAPH.make_node_record("of", "struct.foundation", Transform3D.IDENTITY, f_spec["dimensions"], 38.0, "stone", f_spec["sockets"], true))
	var prev_id := "of"
	for ji in range(17):
		var hid := "oh_%d" % ji
		g_over.add_node(GRAPH.make_node_record(hid, "motion.hinge", Transform3D(Basis.IDENTITY, Vector3((ji + 1) * 0.6, 0.0, 0.0)), h_spec["dimensions"], 2.5, "steel", h_spec["sockets"], false))
		var fsock := "X_POS" if ji == 0 else "MOUNT_SWING"
		g_over.add_edge({"id": "oe_%d" % ji, "from_node": prev_id, "from_socket": fsock, "to_node": hid, "to_socket": "MOUNT_FIXED", "edge_type": "hinge", "axis_local": [0, 0, 1]})
		prev_id = hid
	var phys_budget := PHYS.new()
	arena.add_child(phys_budget)
	var over_res := phys_budget.compile(g_over, "explorer")
	_check(not bool(over_res.get("ok", false)) and bool(over_res.get("budget_exceeded", false)), "Explorer profile rejects >16 joint assembly with explicit budget error")
	phys_budget.queue_free()

	# 5F. Hydraulic piston actuation & weighted cantilever beam test
	var phys_hyd := PHYS.new()
	arena.add_child(phys_hyd)
	var g_hyd := GRAPH.new()
	var pis_spec := CATALOG.get_part("motion.piston")
	g_hyd.add_node(GRAPH.make_node_record("hf1", "struct.foundation", Transform3D(Basis.IDENTITY, Vector3(-12.0, 0.5, 0.0)), f_spec["dimensions"], 38.0, "stone", f_spec["sockets"], true))
	g_hyd.add_node(GRAPH.make_node_record("hp1", "motion.piston", Transform3D(Basis.IDENTITY, Vector3(-12.0, 1.15, 0.0)), pis_spec["dimensions"], 12.0, "steel", pis_spec["sockets"], false))
	g_hyd.add_node(GRAPH.make_node_record("hbat", "power.battery", Transform3D(Basis.IDENTITY, Vector3(-13.0, 0.8, 0.0)), bat_spec["dimensions"], 29.0, "steel", bat_spec["sockets"], false))
	g_hyd.add_node(GRAPH.make_node_record("hdeck", "struct.panel.wood", Transform3D(Basis.IDENTITY, Vector3(-12.0, 1.8, 0.0)), pan_spec["dimensions"], 4.0, "wood", pan_spec["sockets"], false))
	g_hyd.add_edge({"id": "hye1", "from_node": "hf1", "from_socket": "Y_POS", "to_node": "hp1", "to_socket": "MOUNT_BASE", "edge_type": "rigid", "axis_local": [0, 0, 1]})
	g_hyd.add_edge({"id": "hye2", "from_node": "hf1", "from_socket": "X_NEG", "to_node": "hbat", "to_socket": "MOUNT_BOTTOM", "edge_type": "rigid", "axis_local": [0, 0, 1]})
	g_hyd.add_edge({"id": "hye3", "from_node": "hp1", "from_socket": "MOUNT_HEAD", "to_node": "hdeck", "to_socket": "Y_NEG", "edge_type": "hydraulic", "axis_local": [0, 1, 0], "motor_enabled": true})
	var c_hyd := phys_hyd.compile(g_hyd, "creator")
	_check(bool(c_hyd.get("ok", false)) and phys_hyd.joints.size() == 1, "Hydraulic piston compiles cleanly")
	var hyd_deck: RigidBody3D = phys_hyd.node_to_body["hdeck"]
	var hy0 := hyd_deck.global_position.y
	await _wait_physics(35)
	var hy1 := hyd_deck.global_position.y
	_check(hy1 > hy0 + 0.15 and phys_hyd.all_finite(), "Powered hydraulic piston lifts deck along Y axis (y: %.2f -> %.2f)" % [hy0, hy1])
	phys_hyd.queue_free()

	# 5G. Rotated hinge (Q = 90 deg) attached via role_b=hinge onto unrotated foundation swings around rotated X-axis
	var phys_rothinge := PHYS.new()
	arena.add_child(phys_rothinge)
	var g_rh := GRAPH.new()
	var rh_basis := Basis(Vector3.UP, PI * 0.5)
	g_rh.add_node(GRAPH.make_node_record("rf", "struct.foundation", Transform3D(Basis.IDENTITY, Vector3(-25.0, 4.0, 0.0)), f_spec["dimensions"], 38.0, "stone", f_spec["sockets"], true))
	g_rh.add_node(GRAPH.make_node_record("rh", "motion.hinge", Transform3D(rh_basis, Vector3(-25.0, 4.0, 0.45)), h_spec["dimensions"], 2.5, "steel", h_spec["sockets"], false))
	g_rh.add_node(GRAPH.make_node_record("rb", "struct.beam.wood", Transform3D(rh_basis, Vector3(-25.0, 4.0, 1.70)), b_spec["dimensions"], 3.6, "wood", b_spec["sockets"], false))
	var sock_f_b := GRAPH.node_socket(g_rh.get_node("rf"), "B")
	var sock_h_sw := GRAPH.node_socket(g_rh.get_node("rh"), "MOUNT_SWING")
	var rh_edge_spec := CATALOG.edge_type_for_sockets(f_spec, sock_f_b, h_spec, sock_h_sw, Basis.IDENTITY, rh_basis)
	g_rh.add_edge({
		"id": "rhe1", "from_node": "rf", "from_socket": "B", "to_node": "rh", "to_socket": "MOUNT_SWING",
		"edge_type": rh_edge_spec["edge_type"], "axis_local": rh_edge_spec["axis_local"],
	})
	g_rh.add_edge({"id": "rhe2", "from_node": "rh", "from_socket": "MOUNT_FIXED", "to_node": "rb", "to_socket": "X_NEG", "edge_type": "rigid", "axis_local": [0, 0, 1]})
	var c_rh := phys_rothinge.compile(g_rh, "creator")
	_check(bool(c_rh.get("ok", false)) and phys_rothinge.joints.size() == 1, "Rotated hinge (role_b) compiles cleanly")
	var rh_arm: RigidBody3D = phys_rothinge.node_to_body["rb"]
	var rh_y0 := rh_arm.global_position.y
	var rh_z0 := rh_arm.global_position.z
	await _wait_physics(40)
	_check(rh_arm.global_position.y < rh_y0 - 0.15 and absf(rh_arm.global_position.x - (-25.0)) < 0.08, "Rotated hinge swings in Y-Z plane around X-axis (dy=%.2f, dx=%.3f, dz=%.2f)" % [rh_arm.global_position.y - rh_y0, rh_arm.global_position.x + 25.0, rh_arm.global_position.z - rh_z0])
	phys_rothinge.queue_free()

	arena.queue_free()
	await _wait_frames(2)

	# 6. GenesisSaveGuard round-trip with v1 assembly + machine_graph & corrupt machine_graph rejection
	var save_path := "user://wf-p2-save-contract.json"
	for suffix in ["", ".bak", ".tmp"]:
		var p: String = save_path + str(suffix)
		if FileAccess.file_exists(p):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(p))

	var save_payload := {
		"schema": SAVE.SAVE_SCHEMA,
		"player": [1.5, 1.0, 16.5],
		"visited": {"The Founders' Workshop": true},
		"resources": {"timber": 16, "stone": 10, "alloy": 12, "copper": 10, "rubber": 8, "glass": 6, "cloth": 6, "energy": 0},
		"story": {"workshop": true, "beacon": false, "constructed": false, "rover": false},
		"assembly": {"schema": SAVE.ASSEMBLY_SCHEMA, "parts": [{"kind": 1, "p": [12.0, 2.0, 0.0], "rot": 0.0}]},
		"machine_graph": g_motor.to_dict(),
		"rover_blueprint": ROVER.DEFAULT.duplicate(true),
		"journal_version": "wonderforge.genesis.journal.v1",
	}
	_check(SAVE.valid_payload(save_payload), "SaveGuard accepts v1 save with valid machine_graph")
	_check(SAVE.write_atomic(save_payload, save_path), "SaveGuard atomically writes save with machine_graph")
	var loaded := SAVE.read_best(save_path)
	_check(bool(loaded.get("ok", false)), "SaveGuard reads back save with machine_graph")
	if bool(loaded.get("ok", false)):
		var rehydrated := GRAPH.from_dict(loaded["data"]["machine_graph"])
		_check(rehydrated != null and rehydrated.canonical_hash() == g_motor.canonical_hash(), "Reloaded machine_graph matches exact canonical hash")

	var corrupt_save := save_payload.duplicate(true)
	corrupt_save["machine_graph"] = bad_compat
	_check(not SAVE.valid_payload(corrupt_save) and not SAVE.write_atomic(corrupt_save, save_path), "SaveGuard rejects save with corrupt machine_graph (incompatible sockets)")

	var corrupt_hash := save_payload.duplicate(true)
	corrupt_hash["machine_graph"]["hash"] = "0000deadbeef"
	_check(not SAVE.valid_payload(corrupt_hash), "SaveGuard rejects machine_graph with tampered hash")

	for suffix in ["", ".bak", ".tmp"]:
		var p: String = save_path + str(suffix)
		if FileAccess.file_exists(p):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(p))

	# 7. Main.tscn 720p Build Mode catalog bar & diagnostic pill fit + ghost shapes + live F5/F9 save/load + WHY NOT
	root.size = Vector2i(1280, 720)
	var game := MAIN_SCENE.instantiate()
	root.add_child(game)
	await _wait_frames(4)
	game.hud.toggle_help()
	game.builder.set_active(true)
	game.builder.cycle_category(1)
	_check(game.builder.using_catalog_mode and game.builder.selected_category == "structure", "Category cycling enters catalog mode cleanly")
	game.builder.select_catalog_part("struct.beam.wood")
	game.builder.ghost.global_position = Vector3(3.0, game.landscape.height_at(3.0, 14.0) + 0.6, 14.0)
	game.builder.preview_legal = true
	_check(game.builder.place(), "Main.tscn places Timber Beam")
	await _wait_physics(2)
	game.builder.select_catalog_part("wheel.small")
	var wheel_ghost_mesh: MeshInstance3D = game.builder.ghost_shape.get_child(0) as MeshInstance3D
	_check(wheel_ghost_mesh != null and wheel_ghost_mesh.mesh is CylinderMesh, "Wheel ghost preview renders CylinderMesh shape instead of plain BoxMesh")
	game.follow.set_process(false)
	game.follow.camera.global_position = Vector3(3.0, game.landscape.height_at(3.0, 14.0) + 2.2, 16.0)
	game.follow.camera.look_at(Vector3(3.0, game.landscape.height_at(3.0, 14.0) + 0.6, 14.0), Vector3.UP)
	game._update_hud()
	await _wait_physics(3)
	await _wait_frames(2)
	var vp := game.get_viewport().get_visible_rect().size
	var cat_rect: Rect2 = game.hud.catalog_bar.get_global_rect()
	var pill_rect: Rect2 = game.hud.reticle_pill.get_global_rect()
	_check(game.hud.catalog_bar.visible and cat_rect.position.x >= 0.0 and cat_rect.end.x <= vp.x and cat_rect.end.y <= vp.y, "Catalog bar fits in 720p viewport (%s)" % str(cat_rect))
	_check(game.hud.reticle_pill.visible and pill_rect.position.x >= 0.0 and pill_rect.end.x <= vp.x, "Reticle diagnostic pill fits in 720p viewport (%s)" % str(pill_rect))
	_check(game.hud.reticle_status.text.contains("WHY NOT?") and game.hud.reticle_status.text.contains("axle"), "HUD renders real WHY NOT diagnostic text (got '%s')" % game.hud.reticle_status.text)

	# 8. Live game._save_game() / game._load_game() round-trip + legacy v1 fallback (with existing save backup)
	var live_save_path := "user://genesis_save_v1.json"
	var saved_backups := {}
	for suf in ["", ".bak", ".tmp"]:
		var sp: String = live_save_path + str(suf)
		if FileAccess.file_exists(sp):
			saved_backups[sp] = FileAccess.get_file_as_string(sp)
			DirAccess.remove_absolute(ProjectSettings.globalize_path(sp))

	var pre_save_hash: String = str(game.builder.graph.canonical_hash())
	game.resources["copper"] = 4
	game._save_game()
	_check(FileAccess.file_exists(live_save_path), "game._save_game() writes user://genesis_save_v1.json")
	game.builder.clear_parts()
	game.resources["copper"] = 99
	game._load_game()
	_check(game.builder.graph.canonical_hash() == pre_save_hash and int(game.resources["copper"]) == 4, "game._load_game() restores exact MachineGraph hash and inventory")

	# Now write a legacy v1 save (no machine_graph, no copper key) and verify game._load_game() resets copper to default (10)
	var legacy_v1 := {
		"schema": SAVE.SAVE_SCHEMA,
		"player": [2.0, 2.0, 15.0],
		"visited": {"The Founders' Workshop": true},
		"resources": {"timber": 22, "stone": 7, "alloy": 5, "energy": 0},
		"story": {"workshop": true, "beacon": false, "constructed": false, "rover": false},
		"assembly": {"schema": SAVE.ASSEMBLY_SCHEMA, "parts": [{"kind": 0, "p": [0.0, 1.0, 0.0], "rot": 0.0}]},
		"rover_blueprint": ROVER.DEFAULT.duplicate(true),
		"journal_version": "wonderforge.genesis.journal.v1",
	}
	_check(SAVE.write_atomic(legacy_v1, live_save_path), "Legacy v1 save written")
	game.resources["copper"] = 1
	game._load_game()
	_check(game.builder.graph.node_count() == 1 and int(game.resources["copper"]) == int(game.DEFAULT_RESOURCES["copper"]) and int(game.resources["timber"]) == 22, "game._load_game() migrates legacy v1 save and restores default new resources")

	for suf in ["", ".bak", ".tmp"]:
		var sp: String = live_save_path + str(suf)
		if saved_backups.has(sp):
			var fh := FileAccess.open(sp, FileAccess.WRITE)
			fh.store_string(str(saved_backups[sp]))
			fh.close()
		elif FileAccess.file_exists(sp):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(sp))

	game.queue_free()
	await _wait_frames(2)

	if errors.is_empty():
		print("WF P2 MACHINE CONTRACTS PASS: 42-part catalog, MachineGraph hash & validation, 100-step undo/redo, SnapSolver WHY NOT, real Godot 3D joints/motors/springs, SaveGuard machine_graph round-trip")
		quit(0)
	else:
		printerr("WF P2 MACHINE CONTRACTS FAIL: ", errors)
		quit(1)
