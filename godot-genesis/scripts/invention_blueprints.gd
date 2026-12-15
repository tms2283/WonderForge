extends RefCounted
class_name GenesisInventionBlueprints

# Authored Invention Pads and 3D Holographic Blueprint Schematics.
# Evaluates real MachineGraph topology & live PhysicsAssembly runs rather than decorative blocks.

const CATALOG := preload("res://scripts/part_catalog.gd")
const GRAPH := preload("res://scripts/machine_graph.gd")
const PHYS := preload("res://scripts/physics_assembly.gd")

const PADS: Array[Dictionary] = [
	{
		"id": "workshop_pad",
		"title": "WORKSHOP INVENTION PAD",
		"mission_id": "m1_workshop_bench",
		"default_blueprint": "bp_workshop_drive",
		"pos": Vector2(-1.5, 16.0),
		"radius": 6.5,
		"goal_text": "Snap Stone Footing + Battery + Motor + Wheel (or Rotor), then press [P] to test live rotation—OR connect 3 beams spanning >= 7 m.",
	},
	{
		"id": "bridge_pad",
		"title": "RIBBON BRIDGE SPAN",
		"mission_id": "m3_ribbon_gorge",
		"default_blueprint": "bp_truss_span",
		"pos": Vector2(-25.0, -9.15),
		"radius": 14.5,
		"goal_text": "Place >= 2 connected beams/decks in the 4.5 m carriage gap (span >= 3.8 m), then pull Maeve's Load Lever [E].",
	},
	{
		"id": "mill_pad",
		"title": "MILLRACE GEAR PAD",
		"mission_id": "m4_millrace_gears",
		"default_blueprint": "bp_gear_reducer",
		"pos": Vector2(-9.0, -24.0),
		"radius": 6.2,
		"goal_text": "Option A: Tune the Sluice & Gearhouse Rig [E] beside the mill. Option B: Snap & spin [P] a motorized Gear assembly on this Pad.",
	},
	{
		"id": "foundry_pad",
		"title": "FOUNDRY HYDRAULIC HOIST PAD",
		"mission_id": "m5_foundry_hoist",
		"default_blueprint": "bp_hydraulic_crane",
		"pos": Vector2(52.0, -38.0),
		"radius": 7.0,
		"goal_text": "Snap Stone Footing -> Hydraulic Piston or Hinge -> Steel/Wood Beam + Battery/Power, then press [P] to test lift actuation!",
	},
	{
		"id": "vault_pad",
		"title": "LOOM RESONATOR PAD",
		"mission_id": "m8_sunken_loom",
		"default_blueprint": "bp_loom_beacon",
		"pos": Vector2(13.0, -56.5),
		"radius": 5.5,
		"goal_text": "Optional Showcase: Assemble a Solar-Powered Rotating Loom Beacon (Solar/Battery + Motor + Rotor/Lamp) & run [P].",
	},
]

const BLUEPRINTS: Array[Dictionary] = [
	{
		"id": "bp_workshop_drive",
		"title": "Powered Axle Test Rig",
		"category": "Act I · Transmission",
		"pad_id": "workshop_pad",
		"concept": "Rigid housing mount + electrical battery supply + motorized axle output.",
		"assembly_steps": "1. Place Stone Footing on Pad.\n2. Snap Battery Pack to side stud (-X).\n3. Snap Electric Motor onto top stud (+Y).\n4. Snap Small Wheel (or Rotor) to Motor axle (+Z) -> Press [P]!",
		"parts": [
			{"id": "struct.foundation", "offset": [0.0, 0.15, 0.0], "rot": [0.0, 0.0, 0.0]},
			{"id": "power.battery", "offset": [-1.25, 0.15, 0.0], "rot": [0.0, 0.0, 0.0]},
			{"id": "power.motor", "offset": [0.0, 0.55, 0.0], "rot": [0.0, 0.0, 0.0]},
			{"id": "wheel.small", "offset": [0.0, 0.55, 0.50], "rot": [0.0, 0.0, 0.0]},
		],
	},
	{
		"id": "bp_truss_span",
		"title": "Ribbon Gorge Truss Span",
		"category": "Act II · Structures",
		"pad_id": "bridge_pad",
		"concept": "Continuous connected beams transfer 420 kg cart load across both abutments.",
		"assembly_steps": "1. Rotate Timber Beam with [Q] to match bridge deck.\n2. Place near deck edge & snap 2 more beams end-to-end across the 4.5 m gap.\n3. Pull Maeve's Load Test Lever [E].",
		"parts": [
			{"id": "struct.beam.wood", "offset": [-2.0, 0.15, 0.0], "rot": [0.0, 0.0, 0.0]},
			{"id": "struct.beam.wood", "offset": [0.0, 0.15, 0.0], "rot": [0.0, 0.0, 0.0]},
			{"id": "struct.beam.wood", "offset": [2.0, 0.15, 0.0], "rot": [0.0, 0.0, 0.0]},
		],
	},
	{
		"id": "bp_gear_reducer",
		"title": "Torque-Multiplying Gear Train",
		"category": "Act III · Millrace",
		"pad_id": "mill_pad",
		"concept": "Pinion-to-bull-gear engagement trades speed for high shaft torque.",
		"assembly_steps": "1. Anchor Stone Footing + Battery (-X) + Motor (+Y).\n2. Pitch 8T Gear 90° with [T], then snap onto Motor shaft (+Z).\n3. Snap pitched 32T Gear alongside (+X) -> Press [P]!",
		"parts": [
			{"id": "struct.foundation", "offset": [0.0, 0.15, 0.0], "rot": [0.0, 0.0, 0.0]},
			{"id": "power.battery", "offset": [-1.25, 0.15, 0.0], "rot": [0.0, 0.0, 0.0]},
			{"id": "power.motor", "offset": [0.0, 0.55, 0.0], "rot": [0.0, 0.0, 0.0]},
			{"id": "motion.gear8", "offset": [0.0, 0.55, 0.40], "rot": [1.5708, 0.0, 0.0]},
			{"id": "motion.gear32", "offset": [0.80, 0.55, 0.40], "rot": [1.5708, 0.0, 0.0]},
		],
	},
	{
		"id": "bp_hydraulic_crane",
		"title": "Counterbalanced Hydraulic Hoist",
		"category": "Act III · Foundry",
		"pad_id": "foundry_pad",
		"concept": "Anchored base + hydraulic piston actuator + boom elevates cargo without tipping.",
		"assembly_steps": "1. Place Stone Footing on Foundry Pad.\n2. Snap Battery Pack on side stud (-X).\n3. Snap Hydraulic Piston upright on Footing (+Y).\n4. Snap Steel/Timber Beam onto Piston top -> Press [P]!",
		"parts": [
			{"id": "struct.foundation", "offset": [0.0, 0.15, 0.0], "rot": [0.0, 0.0, 0.0]},
			{"id": "power.battery", "offset": [-1.25, 0.15, 0.0], "rot": [0.0, 0.0, 0.0]},
			{"id": "motion.piston", "offset": [0.0, 0.80, 0.0], "rot": [0.0, 0.0, 0.0]},
			{"id": "struct.beam.steel", "offset": [0.0, 1.45, 0.0], "rot": [0.0, 0.0, 0.0]},
		],
	},
	{
		"id": "bp_solar_relay",
		"title": "Solar-Timed Control Relay",
		"category": "Act III · Verdant Lab",
		"pad_id": "",
		"concept": "Solar harvesting + battery reserve + timed switch avoids pump depletion.",
		"assembly_steps": "1. Anchor Stone Footing.\n2. Snap Solar Panel + Battery Pack + Power Switch + Work Light.\n3. Inspect power network in [I] Scan.",
		"parts": [
			{"id": "struct.foundation", "offset": [0.0, 0.15, 0.0], "rot": [0.0, 0.0, 0.0]},
			{"id": "power.solar", "offset": [0.0, 0.45, 0.0], "rot": [0.0, 0.0, 0.0]},
			{"id": "power.battery", "offset": [-1.25, 0.15, 0.0], "rot": [0.0, 0.0, 0.0]},
			{"id": "control.switch", "offset": [1.25, 0.15, 0.0], "rot": [0.0, 0.0, 0.0]},
			{"id": "power.lamp", "offset": [0.0, 0.75, 0.0], "rot": [0.0, 0.0, 0.0]},
		],
	},
	{
		"id": "bp_loom_beacon",
		"title": "Master Harmonic Resonator",
		"category": "Act V · Sunken Vault",
		"pad_id": "vault_pad",
		"concept": "Integrated solar-powered mechanical beacon celebrating all six engineering domains.",
		"assembly_steps": "1. Place Tower Support.\n2. Snap Solar Panel & Battery.\n3. Snap Electric Motor + Rotor -> Press [P]!",
		"parts": [
			{"id": "struct.tower", "offset": [0.0, 0.15, 0.0], "rot": [0.0, 0.0, 0.0]},
			{"id": "power.solar", "offset": [-1.25, 0.15, 0.0], "rot": [0.0, 0.0, 0.0]},
			{"id": "power.motor", "offset": [0.0, 0.55, 0.0], "rot": [0.0, 0.0, 0.0]},
			{"id": "vehicle.rotor", "offset": [0.0, 0.55, 0.50], "rot": [0.0, 0.0, 0.0]},
		],
	},
]

static func get_blueprint(bp_id: String) -> Dictionary:
	for b in BLUEPRINTS:
		if str(b["id"]) == bp_id:
			return b
	return BLUEPRINTS[0]

static func nearest_pad(pos: Vector3) -> Dictionary:
	var best: Dictionary = {}
	var best_d := 999.0
	for p in PADS:
		var c: Vector2 = p["pos"]
		var d := Vector2(pos.x, pos.z).distance_to(c)
		if d <= float(p["radius"]) and d < best_d:
			best_d = d
			best = p.duplicate(true)
			best["dist"] = d
	return best

static func pad_by_id(pad_id: String) -> Dictionary:
	for p in PADS:
		if str(p["id"]) == pad_id:
			return p.duplicate(true)
	return {}

static func _nodes_near_pad(graph: GenesisMachineGraph, pad: Dictionary) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	if graph == null or pad.is_empty():
		return out
	var c: Vector2 = pad["pos"]
	var r := float(pad["radius"]) + 1.5
	for n in graph.nodes:
		var xf := GRAPH.node_transform(n)
		if Vector2(xf.origin.x, xf.origin.z).distance_to(c) <= r:
			out.append(n)
	return out

static func _connected_pair(graph: GenesisMachineGraph, id_a: String, id_b: String) -> bool:
	if id_a == id_b:
		return true
	var comps := graph.connected_components()
	for comp in comps:
		if comp.has(id_a) and comp.has(id_b):
			return true
	return false

static func evaluate_pad(pad_id: String, graph: GenesisMachineGraph, sim_verified: bool = false) -> Dictionary:
	var pad := pad_by_id(pad_id)
	if pad.is_empty() or graph == null:
		return {"ok": false, "reason": "No pad active.", "checklist": []}
	var local_nodes := _nodes_near_pad(graph, pad)
	var id_set: Dictionary = {}
	var has_anchor := false
	var has_power := false
	var has_motor := false
	var has_wheel_or_rotor := false
	var has_gear := false
	var has_lift_actuator := false
	var has_beam := false
	var motor_ids: Array[String] = []
	var drive_ids: Array[String] = []
	var anchor_ids: Array[String] = []
	var power_ids: Array[String] = []
	var lift_ids: Array[String] = []
	var beam_ids: Array[String] = []

	for n in local_nodes:
		var nid := str(n.get("id", ""))
		var cid := str(n.get("catalog_id", ""))
		id_set[nid] = true
		var spec := CATALOG.get_part(cid)
		if bool(n.get("anchored", false)) or bool(spec.get("is_anchor_capable", false)):
			has_anchor = true
			anchor_ids.append(nid)
		if bool(spec.get("is_power_source", false)):
			has_power = true
			power_ids.append(nid)
		if bool(spec.get("is_motor", false)):
			has_motor = true
			motor_ids.append(nid)
		if cid.begins_with("wheel.") or cid in ["vehicle.rotor", "vehicle.propeller"]:
			has_wheel_or_rotor = true
			drive_ids.append(nid)
		if cid.begins_with("motion.gear"):
			has_gear = true
			drive_ids.append(nid)
		if cid in ["motion.piston", "motion.hinge", "motion.slider"]:
			has_lift_actuator = true
			lift_ids.append(nid)
		if cid.begins_with("struct.beam") or cid.begins_with("struct.panel") or cid == "struct.strut":
			has_beam = true
			beam_ids.append(nid)

	var local_edges := 0
	var has_axle_joint := false
	var has_lift_joint := false
	for e in graph.edges:
		var fn := str(e.get("from_node", ""))
		var tn := str(e.get("to_node", ""))
		if id_set.has(fn) and id_set.has(tn):
			local_edges += 1
			var et := str(e.get("edge_type", "rigid"))
			if et in ["axle", "gear", "belt"]:
				has_axle_joint = true
			if et in ["hinge", "hydraulic", "slider"]:
				has_lift_joint = true

	var motor_coupled := false
	for mid in motor_ids:
		for did in drive_ids:
			if _connected_pair(graph, mid, did):
				motor_coupled = true
	var power_coupled := false
	for pid_n in power_ids:
		for mid in motor_ids:
			if _connected_pair(graph, pid_n, mid):
				power_coupled = true

	match pad_id:
		"workshop_pad":
			var checks: Array[String] = [
				"%s Power Source linked to Motor" % ("✓" if (has_power and power_coupled) else ("◐" if has_power else "○")),
				"%s Electric Motor" % ("✓" if has_motor else "○"),
				"%s Wheel/Rotor snapped to Axle (%s)" % ["✓" if (has_wheel_or_rotor and has_axle_joint and motor_coupled) else "○", "OK" if has_axle_joint else "snap to Motor axle"],
				"%s Tested in Live Physics [P]" % ("✓" if sim_verified else "○"),
			]
			var ok := has_power and has_motor and power_coupled and has_wheel_or_rotor and has_axle_joint and motor_coupled and sim_verified
			var reason := "Workshop Drive Rig verified!" if ok else "Build Footing + Battery + Motor + Wheel/Rotor snapped together, then press [P]."
			return {"ok": ok, "reason": reason, "checklist": checks, "parts_count": local_nodes.size(), "edges_count": local_edges}
		"bridge_pad":
			var span_beams := 0
			for bid in beam_ids:
				span_beams += 1
			var b_checks: Array[String] = [
				"%s Gap Beams / Decks placed (%d)" % ["✓" if span_beams >= 2 else "○", span_beams],
				"%s Connected Truss Edges (%d)" % ["✓" if local_edges >= 1 else "○", local_edges],
				"○ Pull Maeve's Load Lever [E] to test 420 kg cart",
			]
			return {"ok": false, "reason": "Connect >= 2 beams (>= 3.8 m) across the center gap, then pull Maeve's Load Lever [E].", "checklist": b_checks, "parts_count": local_nodes.size(), "edges_count": local_edges}
		"mill_pad":
			var checks: Array[String] = [
				"%s Power Source linked to Motor" % ("✓" if (has_power and power_coupled) else ("◐" if has_power else "○")),
				"%s Gear coupled to Motor (%s)" % ["✓" if (has_gear and has_axle_joint and motor_coupled) else "○", "OK" if (has_axle_joint and motor_coupled) else "pitch [T] + snap"],
				"%s Tested in Live Physics [P]" % ("✓" if sim_verified else "○"),
			]
			var ok := has_power and has_motor and power_coupled and has_gear and has_axle_joint and motor_coupled and sim_verified
			var reason := "Mill Gear Train verified!" if ok else "Mount Footing + Battery + Motor + Pitched Gear(s) with axle/gear snap & press [P]—or tune the Sluice Rig [E]!"
			return {"ok": ok, "reason": reason, "checklist": checks, "parts_count": local_nodes.size(), "edges_count": local_edges}
		"foundry_pad":
			var linked_lift := false
			for aid in anchor_ids:
				for lid in lift_ids:
					if _connected_pair(graph, aid, lid):
						linked_lift = true
			var linked_boom := false
			for lid in lift_ids:
				for bid in beam_ids:
					if _connected_pair(graph, lid, bid):
						linked_boom = true
			var linked_power := false
			for pid_n in power_ids:
				for lid in lift_ids:
					if _connected_pair(graph, pid_n, lid):
						linked_power = true
			var checks: Array[String] = [
				"%s Anchored Stone Footing" % ("✓" if has_anchor else "○"),
				"%s Battery linked to Hoist" % ("✓" if (has_power and linked_power) else ("◐" if has_power else "○")),
				"%s Piston or Hinge mounted to Footing" % ("✓" if (has_lift_actuator and linked_lift) else "○"),
				"%s Structural Beam on Lift Joint" % ("✓" if (has_beam and linked_boom and has_lift_joint) else "○"),
				"%s Tested Lift in Live Physics [P]" % ("✓" if sim_verified else "○"),
			]
			var ok := has_anchor and has_power and linked_power and has_lift_actuator and has_beam and linked_lift and linked_boom and has_lift_joint and sim_verified
			var reason := "Foundry Hydraulic Hoist verified!" if ok else "Snap Footing + Battery + Piston/Hinge + Beam, then press [P] to test the lift!"
			return {"ok": ok, "reason": reason, "checklist": checks, "parts_count": local_nodes.size(), "edges_count": local_edges}
		"vault_pad":
			var checks: Array[String] = [
				"%s Power Source linked to Motor" % ("✓" if (has_power and power_coupled) else ("◐" if has_power else "○")),
				"%s Motor + Rotor / Wheel coupled" % ("✓" if (has_motor and has_wheel_or_rotor and has_axle_joint and motor_coupled) else "○"),
				"%s Tested in Live Physics [P]" % ("✓" if sim_verified else "○"),
			]
			var ok := has_power and has_motor and power_coupled and has_wheel_or_rotor and has_axle_joint and motor_coupled and sim_verified
			return {"ok": ok, "reason": "Vault Resonator operational!" if ok else "Mount Tower + Power + Motor + Rotor and press [P].", "checklist": checks, "parts_count": local_nodes.size(), "edges_count": local_edges}
		_:
			return {"ok": false, "reason": pad.get("goal_text", ""), "checklist": [], "parts_count": local_nodes.size(), "edges_count": local_edges}

static func build_hologram_node(bp_id: String) -> Node3D:
	var bp := get_blueprint(bp_id)
	var root := Node3D.new()
	root.name = "BlueprintHologram_" + bp_id
	var holo_mat := StandardMaterial3D.new()
	holo_mat.albedo_color = Color(0.45, 0.94, 0.85, 0.30)
	holo_mat.emission_enabled = true
	holo_mat.emission = Color("67e8cf")
	holo_mat.emission_energy_multiplier = 0.85
	holo_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	holo_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED

	for row in bp.get("parts", []):
		var pid := str(row.get("id", "struct.beam.wood"))
		var spec := CATALOG.get_part(pid)
		if spec.is_empty():
			continue
		var dims: Vector3 = spec.get("dimensions", Vector3(1.0, 0.4, 0.4))
		var mesh := PHYS.create_part_mesh(pid, dims, -1, false)
		_apply_holo_mat_recursive(mesh, holo_mat)
		var off: Array = row.get("offset", [0.0, 0.0, 0.0])
		var rot: Array = row.get("rot", [0.0, 0.0, 0.0])
		mesh.position = Vector3(float(off[0]), float(off[1]), float(off[2]))
		mesh.rotation = Vector3(float(rot[0]), float(rot[1]), float(rot[2]))
		root.add_child(mesh)
	return root

static func _apply_holo_mat_recursive(node: Node, mat: Material) -> void:
	if node is MeshInstance3D:
		(node as MeshInstance3D).material_override = mat
	for c in node.get_children():
		_apply_holo_mat_recursive(c, mat)
