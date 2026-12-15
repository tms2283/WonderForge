extends Node3D
# Six self-contained themed 3D field regions with grounded articulated NPCs,
# biome centerpieces, animated quest restorations, and in-engine 3D contraption rigs.
const CATALOG := preload("res://expansions/impossible_almanac/godot/almanac_catalog.gd")
const CONTRAPTION_RIG := preload("res://expansions/impossible_almanac/godot/almanac_contraption_rig.gd")
const REGION_NAMES := ["Founders Valley", "Sky Citadels", "Copperwild", "Crystal Deep", "Verdant Circuit", "Ember Frontier"]
const GROUND := ["3c6855", "4f647d", "5c483b", "2a3245", "3c684b", "9a6e46"]
const PLAZA := ["5c6c65", "6e7c8e", "54443b", "3c445a", "4f705b", "7d5d43"]
const HIGHLIGHT := ["d8a354", "a6c2ef", "e09b58", "6fc0db", "92d885", "e5b874"]
const BASE := ["3f5457", "3f466b", "473a33", "2b2f45", "365848", "6d4c35"]
const INTERACT_RADIUS := 4.5

var region: String = "Founders Valley"
var quality_profile: String = "creator"
var region_root: Node3D
var contraption_rig: Node3D
var objects: Array[Dictionary] = []
var station_nodes: Dictionary = {}
var secret_nodes: Dictionary = {}
var time: float = 0.0
var marker_bob: Array[Node3D] = []
var animated_spinners: Array[Dictionary] = []
var npc_rigs: Array[Dictionary] = []
var _distance_labels: Array[Dictionary] = []
var _wayfinder_marker: Node3D
var _wayfinder_diamond: MeshInstance3D
var _wayfinder_target_pos: Vector3 = Vector3.ZERO
var _wayfinder_visible: bool = false

func _ready() -> void:
	region_root = Node3D.new()
	region_root.name = "RegionalField"
	add_child(region_root)
	contraption_rig = CONTRAPTION_RIG.new()
	contraption_rig.name = "WorkingPrototypePreview"
	contraption_rig.position = Vector3(-8.5, 0.0, -5.5)
	add_child(contraption_rig)
	_build_wayfinder_marker()
	build_region(region, {})

func _build_wayfinder_marker() -> void:
	_wayfinder_marker = Node3D.new()
	_wayfinder_marker.name = "AlmanacObjectiveWayfinder"
	_wayfinder_marker.visible = false
	add_child(_wayfinder_marker)
	var diamond := CylinderMesh.new()
	diamond.top_radius = 0.0
	diamond.bottom_radius = 0.34
	diamond.height = 0.50
	diamond.radial_segments = 4
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color("ffd57e")
	mat.emission_enabled = true
	mat.emission = Color("ffd57e")
	mat.emission_energy_multiplier = 1.4
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_wayfinder_diamond = MeshInstance3D.new()
	_wayfinder_diamond.mesh = diamond
	_wayfinder_diamond.material_override = mat
	_wayfinder_marker.add_child(_wayfinder_diamond)
	var bot := MeshInstance3D.new()
	bot.mesh = diamond
	bot.rotation.x = PI
	bot.position.y = -0.50
	bot.material_override = mat
	_wayfinder_diamond.add_child(bot)

func set_wayfinder_target(target_pos: Vector3, visible_flag: bool) -> void:
	_wayfinder_target_pos = target_pos
	_wayfinder_visible = visible_flag
	if _wayfinder_marker != null:
		_wayfinder_marker.visible = visible_flag

func update_viewer_distance(viewer_pos: Vector3) -> void:
	for entry in _distance_labels:
		var lbl: Label3D = entry.get("label", null)
		if lbl == null or not is_instance_valid(lbl):
			continue
		var max_d: float = float(entry.get("max_dist", 26.0))
		lbl.visible = viewer_pos.distance_to(lbl.global_position) <= max_d

func _material(hex_color: String, metal: float = 0.0, rough: float = 0.68, emit_energy: float = 0.0) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(hex_color)
	mat.roughness = rough
	mat.metallic = metal
	if emit_energy > 0.0:
		mat.emission_enabled = true
		mat.emission = Color(hex_color)
		mat.emission_energy_multiplier = emit_energy
	return mat

func _box(parent: Node3D, node_name: String, position_3d: Vector3, size_3d: Vector3, color: String, metal: float = 0.0, emit_energy: float = 0.0) -> MeshInstance3D:
	var mesh_node := MeshInstance3D.new()
	mesh_node.name = node_name
	var mesh := BoxMesh.new()
	mesh.size = size_3d
	mesh_node.mesh = mesh
	mesh_node.position = position_3d
	mesh_node.material_override = _material(color, metal, 0.68, emit_energy)
	parent.add_child(mesh_node)
	return mesh_node

func _cylinder(parent: Node3D, node_name: String, p: Vector3, radius: float, height_m: float, color: String, metal: float = 0.12, emit_energy: float = 0.0) -> MeshInstance3D:
	var mesh_node := MeshInstance3D.new()
	mesh_node.name = node_name
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.height = height_m
	mesh.radial_segments = 6 if quality_profile == "explorer" else 10
	mesh_node.mesh = mesh
	mesh_node.position = p
	mesh_node.material_override = _material(color, metal, 0.65, emit_energy)
	parent.add_child(mesh_node)
	return mesh_node

func _sphere(parent: Node3D, node_name: String, p: Vector3, radius: float, color: String, metal: float = 0.0, emit_energy: float = 0.0) -> MeshInstance3D:
	var mesh_node := MeshInstance3D.new()
	mesh_node.name = node_name
	var mesh := SphereMesh.new()
	mesh.radius = radius
	mesh.height = radius * 2.0
	mesh.radial_segments = 8 if quality_profile == "explorer" else 12
	mesh.rings = 4 if quality_profile == "explorer" else 6
	mesh_node.mesh = mesh
	mesh_node.position = p
	mesh_node.material_override = _material(color, metal, 0.62, emit_energy)
	parent.add_child(mesh_node)
	return mesh_node

func _capsule(parent: Node3D, node_name: String, p: Vector3, radius: float, height_m: float, color: String) -> MeshInstance3D:
	var mesh_node := MeshInstance3D.new()
	mesh_node.name = node_name
	var mesh := CapsuleMesh.new()
	mesh.radius = radius
	mesh.height = height_m
	mesh.radial_segments = 6 if quality_profile == "explorer" else 10
	mesh_node.mesh = mesh
	mesh_node.position = p
	mesh_node.material_override = _material(color, 0.0, 0.72)
	parent.add_child(mesh_node)
	return mesh_node

func _label(parent: Node3D, label_text: String, p: Vector3, color: Color, size: int = 26, max_dist: float = -1.0) -> Label3D:
	var tag := Label3D.new()
	tag.text = label_text
	tag.position = p
	tag.modulate = color
	tag.font_size = size
	tag.pixel_size = 0.007
	tag.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	tag.no_depth_test = false
	tag.outline_size = 5
	parent.add_child(tag)
	if max_dist > 0.0:
		_distance_labels.append({"label": tag, "max_dist": max_dist})
	return tag

func _add_object(kind: String, id_value: String, p: Vector3, title: String, root_node: Node3D, completed: bool = false, idx: int = 0) -> void:
	objects.append({"kind": kind, "id": id_value, "pos": p, "title": title})
	var tint: String = "70d2a2" if completed else ("ffcd80" if kind == "quest" else "7bcadd")
	if kind == "secret":
		tint = "70d2a2" if completed else "ca9ae4"
	elif kind == "challenge":
		tint = "e2b7f8"
	elif kind == "deploy":
		tint = "86e5ad"
	elif kind == "ambient":
		tint = "88d3e3"

	var host := Node3D.new()
	host.name = "Station_%s_%s" % [kind, id_value.right(6)]
	host.position = p
	root_node.add_child(host)

	var primary_marker: Node3D = null
	match kind:
		"quest":
			_cylinder(host, "SurveyPlinth", Vector3(0, 0.22, 0), 1.2, 0.44, "5c6468", 0.15)
			_box(host, "FieldLectern", Vector3(0, 0.88, 0), Vector3(0.85, 0.9, 0.55), "7b5e46", 0.1)
			var crystal := _box(host, "QuestBeaconCrystal", Vector3(0, 1.78, 0), Vector3(0.55, 0.75, 0.55), tint, 0.25, 0.7)
			crystal.rotation_degrees = Vector3(15.0, 45.0, 15.0)
			marker_bob.append(crystal)
			primary_marker = crystal
		"deploy":
			_box(host, "DeployPad", Vector3(0, 0.12, 0), Vector3(2.4, 0.24, 2.4), "4e695c", 0.2)
			for gx in [-0.95, 0.95]:
				_cylinder(host, "GantryPost", Vector3(gx, 1.05, 0), 0.11, 2.0, "9aa7a5", 0.4)
			var beam := _box(host, "GantryTop", Vector3(0, 2.05, 0), Vector3(2.2, 0.2, 0.28), tint, 0.3, 0.45)
			marker_bob.append(beam)
			primary_marker = beam
		"secret":
			_cylinder(host, "CurioPedestal", Vector3(0, 0.3, 0), 0.75, 0.6, "4a445e", 0.15)
			var orb := _sphere(host, "SecretOrb", Vector3(0, 1.15, 0), 0.42, tint, 0.35, 0.85 if not completed else 0.2)
			marker_bob.append(orb)
			primary_marker = orb
		"ambient":
			_cylinder(host, "FieldPatch", Vector3(0, 0.1, 0), 1.3, 0.2, "5a6d62", 0.05)
			var prop := _box(host, "PhenomenonProp", Vector3(0, 0.65, 0), Vector3(0.95, 0.6, 0.7), tint, 0.15, 0.25)
			prop.rotation.y = float(idx) * 0.65
			_cylinder(host, "VaneMast", Vector3(0.4, 1.2, 0), 0.07, 1.3, "d8d0ba", 0.35)
			primary_marker = prop
		"challenge":
			_box(host, "KioskDeck", Vector3(0, 0.15, 0), Vector3(2.8, 0.3, 2.2), "49435f", 0.2)
			for kx in [-1.1, 1.1]:
				_cylinder(host, "KioskPillar", Vector3(kx, 1.25, 0), 0.15, 2.2, "d9c1f0", 0.3)
			var arch := _box(host, "KioskArch", Vector3(0, 2.4, 0), Vector3(2.5, 0.35, 0.38), tint, 0.25, 0.6)
			marker_bob.append(arch)
			primary_marker = arch
	_label(host, title, Vector3(0, 2.85, 0), Color("f8f4e6"), 22, 26.0)
	if kind == "quest":
		station_nodes[id_value] = primary_marker
	elif kind == "secret":
		secret_nodes[id_value] = primary_marker

func _add_contact_shadow(parent: Node3D) -> void:
	var disc := QuadMesh.new()
	disc.size = Vector2(1.0, 1.0)
	disc.orientation = QuadMesh.FACE_Y
	var sh := Shader.new()
	sh.code = """
shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled;
void fragment() {
\tvec2 d = UV * 2.0 - 1.0;
\tfloat r = dot(d, d);
\tALBEDO = vec3(0.05, 0.08, 0.10);
\tALPHA = smoothstep(1.0, 0.08, r) * 0.40;
}
"""
	var sm := ShaderMaterial.new()
	sm.shader = sh
	var mi := MeshInstance3D.new()
	mi.name = "GroundContactShadow"
	mi.mesh = disc
	mi.material_override = sm
	mi.position = Vector3(0.0, 0.03, 0.0)
	parent.add_child(mi)

func _build_npc_character(npc: Dictionary, p: Vector3, idx: int) -> void:
	var npc_id: String = str(npc.get("id", ""))
	var npc_name: String = str(npc.get("name", "Inventor"))
	var host := Node3D.new()
	host.name = "NPC_" + npc_id.get_slice(".", 2).capitalize()
	host.position = p
	# Face toward central plaza (since rig forward is -Z)
	host.rotation.y = atan2(p.x, p.z)
	region_root.add_child(host)

	var body_pivot := Node3D.new()
	host.add_child(body_pivot)
	_add_contact_shadow(host)

	var is_robot: bool = npc_id in ["almanac.npc.biscuit", "almanac.npc.bee", "almanac.npc.pebble"]
	var is_bird: bool = npc_id == "almanac.npc.rivet"
	var palette_coats: Array[String] = ["3b6973", "7c5b43", "596b88", "8f5e4d", "4d7863", "9c7448"]
	var palette_hair: Array[String] = ["483024", "6c422c", "2d2624", "7c6a5a", "5b3526", "3a2e28"]
	var palette_skin: Array[String] = ["dfb48d", "cfa177", "e4be9a", "c6946b", "d8ac82", "e0b58e"]
	var coat_hex: String = palette_coats[idx % palette_coats.size()]

	var right_arm: Node3D = null
	var left_arm: Node3D = null
	var head_node: Node3D = null
	if is_robot:
		var body_hex := "d4be94" if npc_id != "almanac.npc.bee" else "e5b64e"
		_cylinder(body_pivot, "ChassisBody", Vector3(0, 0.80, 0), 0.36, 0.66, body_hex, 0.45)
		_cylinder(body_pivot, "ChassisCollar", Vector3(0, 1.12, 0), 0.28, 0.14, "33464f", 0.55)
		for wx in [-0.32, 0.32]:
			var wh := _cylinder(body_pivot, "DriveWheel", Vector3(wx, 0.26, 0), 0.26, 0.14, "263238", 0.25)
			wh.rotation.z = PI * 0.5
		_cylinder(body_pivot, "AxleBar", Vector3(0, 0.26, 0), 0.08, 0.68, "c99858", 0.65).rotation.z = PI * 0.5
		_sphere(body_pivot, "HeadDome", Vector3(0, 1.36, 0), 0.24, body_hex, 0.45)
		_box(body_pivot, "VisorPanel", Vector3(0, 1.36, -0.19), Vector3(0.30, 0.11, 0.10), "1c2830", 0.3)
		for ex in [-0.08, 0.08]:
			_sphere(body_pivot, "VisorEye", Vector3(ex, 1.36, -0.24), 0.036, "8ef5da", 0.1, 0.85)
		_cylinder(body_pivot, "AntennaMast", Vector3(0, 1.66, 0), 0.025, 0.24, "d8a354", 0.7)
		_sphere(body_pivot, "AntennaBeacon", Vector3(0, 1.79, 0), 0.048, "8ef5da", 0.2, 0.8)
		right_arm = Node3D.new()
		right_arm.position = Vector3(0.42, 0.94, 0)
		body_pivot.add_child(right_arm)
		_cylinder(right_arm, "ArmStrut", Vector3(0, -0.20, 0), 0.06, 0.40, "8d9ba0", 0.55)
		_box(right_arm, "ClawGrip", Vector3(0, -0.42, -0.04), Vector3(0.12, 0.08, 0.16), "d8a354", 0.6)
	elif is_bird:
		for sx in [-0.11, 0.11]:
			_cylinder(body_pivot, "BirdLeg", Vector3(sx, 0.24, 0.0), 0.032, 0.48, "e6a448", 0.05)
			_box(body_pivot, "BirdFoot", Vector3(sx, 0.03, -0.05), Vector3(0.11, 0.05, 0.18), "e6a448")
		_capsule(body_pivot, "CourierBody", Vector3(0, 0.84, 0), 0.26, 0.88, "5c778f")
		_capsule(body_pivot, "CourierBreast", Vector3(0, 0.82, -0.08), 0.20, 0.62, "e2dfd3")
		_sphere(body_pivot, "CourierHead", Vector3(0, 1.44, -0.04), 0.21, "e7edf2")
		_cylinder(body_pivot, "AviatorScarf", Vector3(0, 1.24, -0.02), 0.22, 0.10, "b85c44", 0.0)
		_sphere(body_pivot, "AviatorCap", Vector3(0, 1.52, 0.01), 0.215, "6c462f")
		for ex in [-0.09, 0.09]:
			_sphere(body_pivot, "BirdEye", Vector3(ex, 1.47, -0.20), 0.036, "1b242a", 0.1)
		_cylinder(body_pivot, "Beak", Vector3(0, 1.42, -0.28), 0.06, 0.22, "f2b552", 0.1).rotation.x = PI * 0.5
		right_arm = Node3D.new()
		right_arm.position = Vector3(0.28, 1.02, 0)
		body_pivot.add_child(right_arm)
		_box(right_arm, "Wing", Vector3(0.04, -0.18, 0.04), Vector3(0.08, 0.48, 0.28), "6e89a2")
	elif ResourceLoader.exists("res://scripts/character_rig_builder.gd"):
		var builder_script: Variant = load("res://scripts/character_rig_builder.gd")
		var rig: Dictionary = builder_script.build_adventurer_rig({
			"coat": Color(coat_hex),
			"shirt": Color("e2d4bc"),
			"apron": Color("a66945"),
			"trouser": Color("2e3f4a"),
			"leather": Color("473327"),
			"skin": Color(palette_skin[idx % palette_skin.size()]),
			"hair": Color(palette_hair[idx % palette_hair.size()]),
			"brass": Color("d5a055"),
			"cape": Color(HIGHLIGHT[idx % HIGHLIGHT.size()]).darkened(0.25),
			"eye": Color("386066"),
			"goggle_lens": Color("7be8d0"),
			"has_cape": idx % 2 == 0,
			"has_goggles": true,
			"lean": idx % 2 == 1,
		})
		var rig_root: Node3D = rig["root"]
		body_pivot.add_child(rig_root)
		right_arm = rig.get("right_arm", null)
		left_arm = rig.get("left_arm", null)
		head_node = rig.get("head", null)
	else:
		for side in [-1.0, 1.0]:
			_capsule(body_pivot, "Leg", Vector3(side * 0.16, 0.44, 0), 0.12, 0.72, "314650")
			_box(body_pivot, "Boot", Vector3(side * 0.16, 0.12, -0.04), Vector3(0.22, 0.22, 0.36), "3c2f28")
		_capsule(body_pivot, "Coat", Vector3(0, 1.18, 0), 0.33, 0.92, coat_hex)
		_sphere(body_pivot, "Head", Vector3(0, 1.88, 0), 0.24, "d8ae84")
		right_arm = Node3D.new()
		right_arm.position = Vector3(0.41, 1.44, 0)
		body_pivot.add_child(right_arm)
		_capsule(right_arm, "RightArm", Vector3(0, -0.24, 0), 0.11, 0.56, coat_hex)

	_label(host, npc_name, Vector3(0, 2.25, 0), Color("f8e8cb"), 22, 22.0)
	objects.append({"kind": "npc", "id": npc_id, "pos": p, "title": npc_name})
	npc_rigs.append({"host": host, "body": body_pivot, "arm": right_arm, "left_arm": left_arm, "head": head_node, "phase": float(idx) * 0.9})

func _build_biome_centerpiece(idx: int) -> void:
	var arch_pos := Vector3(0.0, 0.0, -14.5)
	var hero := Node3D.new()
	hero.name = "BiomeHeroLandmark_%d" % idx
	hero.position = arch_pos
	region_root.add_child(hero)
	match idx:
		0: # Founders Valley: limestone arch & spinning waterwheel crest
			for x in [-3.4, 3.4]:
				_box(hero, "ArchPillar", Vector3(x, 3.2, 0), Vector3(1.5, 6.4, 1.6), "9ea99e")
			_box(hero, "ArchLintel", Vector3(0, 6.6, 0), Vector3(8.8, 1.2, 1.8), "8a9a91")
			var wheel := Node3D.new()
			wheel.position = Vector3(0, 5.2, 1.1)
			hero.add_child(wheel)
			_cylinder(wheel, "MillHub", Vector3.ZERO, 1.8, 0.4, "c99c62", 0.35).rotation.x = PI * 0.5
			animated_spinners.append({"node": wheel, "axis": Vector3(0, 0, 1), "speed": 0.45})
		1: # Sky Citadels: ivory windward gate & brass weather rings
			for x in [-3.2, 3.2]:
				_cylinder(hero, "SkyTower", Vector3(x, 4.0, 0), 0.9, 8.0, "e3dfc9", 0.1)
			_box(hero, "SkySpan", Vector3(0, 7.6, 0), Vector3(8.4, 0.9, 1.4), "7c92b0", 0.25)
			var vane := Node3D.new()
			vane.position = Vector3(0, 9.0, 0)
			hero.add_child(vane)
			_box(vane, "WindArm", Vector3.ZERO, Vector3(4.6, 0.25, 0.4), "ffd288", 0.45)
			animated_spinners.append({"node": vane, "axis": Vector3(0, 1, 0), "speed": 0.65})
		2: # Copperwild: foundry clocktower & brass gears
			_box(hero, "ClockTower", Vector3(0, 4.5, 0), Vector3(3.6, 9.0, 3.2), "825a46", 0.25)
			var gear := Node3D.new()
			gear.position = Vector3(0, 6.2, 1.8)
			hero.add_child(gear)
			_cylinder(gear, "ClockFace", Vector3.ZERO, 1.6, 0.25, "e5b878", 0.6).rotation.x = PI * 0.5
			_box(gear, "ClockHand", Vector3(0, 0.5, 0.2), Vector3(0.2, 1.2, 0.1), "2a3238")
			animated_spinners.append({"node": gear, "axis": Vector3(0, 0, 1), "speed": 0.35})
		3: # Crystal Deep: basalt cavern arch & glowing mineral spire
			for x in [-3.6, 3.6]:
				_box(hero, "BasaltCol", Vector3(x, 3.6, 0), Vector3(1.8, 7.2, 2.0), "3a4359")
			_box(hero, "CavernBridge", Vector3(0, 7.3, 0), Vector3(9.4, 1.3, 2.2), "2c3448")
			_cylinder(hero, "MineralCrystal", Vector3(0, 4.5, 0), 0.75, 4.2, "7fd5eb", 0.2, 0.85)
		4: # Verdant Circuit: botanical glasshouse arch & water crest
			for x in [-3.2, 3.2]:
				_box(hero, "IvoryRib", Vector3(x, 3.2, 0), Vector3(0.85, 6.4, 1.2), "dfe6d8")
			_box(hero, "ConservatoryRoof", Vector3(0, 6.6, 0), Vector3(8.0, 1.1, 2.4), "8ed8b0", 0.15)
			_cylinder(hero, "AqueductBasin", Vector3(0, 1.1, 1.8), 1.9, 0.7, "5eb8a8", 0.1)
		5: # Ember Frontier: sandstone canyon arch & solar beacon
			for x in [-3.5, 3.5]:
				_box(hero, "MesaPillar", Vector3(x, 3.5, 0), Vector3(2.2, 7.0, 2.2), "c48458")
			_box(hero, "SandstoneArch", Vector3(0, 7.2, 0), Vector3(9.2, 1.5, 2.4), "d3996b")
			var beacon := Node3D.new()
			beacon.position = Vector3(0, 8.6, 0)
			hero.add_child(beacon)
			_box(beacon, "SolarMirror", Vector3.ZERO, Vector3(2.2, 0.9, 0.2), "ffe19c", 0.6, 0.5)
			animated_spinners.append({"node": beacon, "axis": Vector3(0, 1, 0), "speed": 0.4})

func _build_almanac_canopy_mesh() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var lobes := [
		{"pos": Vector3(0.0, 0.0, 0.0), "rx": 1.95, "ry": 1.40, "rz": 1.90, "col": Color("cfe0ca")},
		{"pos": Vector3(0.95, 0.55, 0.52), "rx": 1.38, "ry": 1.12, "rz": 1.32, "col": Color("e0ecd6")},
		{"pos": Vector3(-0.90, 0.72, -0.45), "rx": 1.30, "ry": 1.06, "rz": 1.25, "col": Color("e8f2de")},
		{"pos": Vector3(0.08, 1.45, -0.05), "rx": 1.25, "ry": 1.05, "rz": 1.22, "col": Color("f6fae9")},
	]
	var sph := SphereMesh.new()
	sph.radius = 1.0
	sph.height = 2.0
	sph.radial_segments = 7 if quality_profile == "explorer" else 10
	sph.rings = 4 if quality_profile == "explorer" else 6
	var arrays := sph.get_mesh_arrays()
	var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var idxs: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
	var v_base := 0
	for lobe in lobes:
		var center: Vector3 = lobe["pos"]
		var rx: float = lobe["rx"]
		var ry: float = lobe["ry"]
		var rz: float = lobe["rz"]
		var col: Color = lobe["col"]
		for vi in range(verts.size()):
			var v := verts[vi]
			var warp := 1.0 + 0.10 * sin(v.x * 3.4 + v.z * 2.8 + center.x)
			var pt := center + Vector3(v.x * rx * warp, v.y * ry * warp, v.z * rz * warp)
			st.set_color(col.darkened(clampf(-v.y * 0.22, 0.0, 0.25)))
			st.add_vertex(pt)
		for ii in range(idxs.size()):
			st.add_index(v_base + idxs[ii])
		v_base += verts.size()
	st.generate_normals()
	return st.commit()

func _build_biome_terrain(idx: int) -> void:
	# Continuous radial landscape: flat level playable arena (r<=44m) transitioning to rolling hills & biome horizon rim (r=44..158m)
	var rings: Array[float] = [0.0, 14.0, 26.0, 36.0, 44.0, 56.0, 74.0, 98.0, 128.0, 158.0]
	var segs := 28 if quality_profile == "explorer" else 44
	var base_c := Color(GROUND[idx])
	var rim_c := Color(HIGHLIGHT[idx]).lerp(base_c, 0.65)
	var peak_c := Color("69878e") if idx in [0, 1, 4] else (Color("8b664f") if idx in [2, 5] else Color("3c5674"))
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var ring_idxs: Array[Array] = []
	var v_idx := 0
	for ri in range(rings.size()):
		var rad := rings[ri]
		var idxs: Array[int] = []
		for si in range(segs):
			var a := float(si) * TAU / float(segs)
			var x := cos(a) * rad
			var z := sin(a) * rad
			var y := -0.02
			var col := base_c
			if rad > 44.0:
				var t_outer := clampf((rad - 44.0) / 114.0, 0.0, 1.0)
				var hill := (sin(a * 3.0 + float(idx) * 0.9) * 0.5 + 0.5) * 8.5 + (cos(a * 5.0 - 0.6) * 0.5 + 0.5) * 6.5
				var cliff := 16.0 * pow(t_outer, 1.35) + hill * smoothstep(46.0, 118.0, rad)
				if idx == 5:
					cliff = floor(cliff / 3.2) * 3.2 + 1.8 * t_outer
				elif idx == 3:
					cliff *= 1.15
				y = -0.02 + cliff
				col = base_c.lerp(rim_c, smoothstep(44.0, 90.0, rad) * 0.45).lerp(peak_c, smoothstep(85.0, 155.0, rad) * 0.72)
			else:
				var mottle := (sin(x * 0.14) * cos(z * 0.14) * 0.5 + 0.5) * 0.14
				col = base_c.darkened(mottle)
			st.set_color(col)
			st.set_uv(Vector2(x * 0.12, z * 0.12))
			st.add_vertex(Vector3(x, y, z))
			idxs.append(v_idx)
			v_idx += 1
		ring_idxs.append(idxs)
	for ri in range(ring_idxs.size() - 1):
		var r0: Array = ring_idxs[ri]
		var r1: Array = ring_idxs[ri + 1]
		for si in range(segs):
			var ni := (si + 1) % segs
			st.add_index(r0[si]); st.add_index(r1[ni]); st.add_index(r0[ni])
			st.add_index(r0[si]); st.add_index(r1[si]); st.add_index(r1[ni])
	st.generate_normals()
	var mi := MeshInstance3D.new()
	mi.name = "RegionalGround"
	mi.mesh = st.commit()
	if quality_profile == "explorer":
		var mat := _material("ffffff", 0.0, 0.94)
		mat.vertex_color_use_as_albedo = true
		mi.material_override = mat
	else:
		var sh := Shader.new()
		sh.code = """
shader_type spatial;
render_mode cull_back;
varying vec3 v_wp;
varying vec3 v_wn;
float h21(vec2 p) {
\tp = fract(p * vec2(127.1, 311.7));
\tp += dot(p, p + 41.3);
\treturn fract(p.x * p.y);
}
float vn(vec2 p) {
\tvec2 i = floor(p);
\tvec2 f = fract(p);
\tf = f * f * (3.0 - 2.0 * f);
\treturn mix(mix(h21(i), h21(i + vec2(1.0, 0.0)), f.x), mix(h21(i + vec2(0.0, 1.0)), h21(i + vec2(1.0, 1.0)), f.x), f.y);
}
void vertex() {
\tv_wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
\tv_wn = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
}
void fragment() {
\tvec2 wp = v_wp.xz;
\tfloat f1 = vn(wp * 0.25) * 0.6 + vn(wp * 0.95) * 0.4;
\tfloat micro = vn(wp * 3.8);
\tfloat strata = sin(v_wp.y * 1.2 + f1 * 3.5) * 0.5 + 0.5;
\tfloat slope = clamp(v_wn.y, 0.0, 1.0);
\tvec3 col = COLOR.rgb * (0.84 + 0.26 * f1) * (0.93 + 0.12 * micro);
\tcol = mix(col, col * (0.78 + 0.30 * strata), smoothstep(0.88, 0.55, slope) * 0.65);
\tALBEDO = col;
\tROUGHNESS = 0.92;
\tSPECULAR = 0.16;
}
"""
		var sm := ShaderMaterial.new()
		sm.shader = sh
		mi.material_override = sm
	region_root.add_child(mi)

func _build_compass_plaza(idx: int) -> void:
	_cylinder(region_root, "OuterPlazaTerrace", Vector3(0, 0.04, 0), 15.5, 0.14, PLAZA[idx], 0.05)
	_box(region_root, "CentralWorkshop", Vector3(0, 0.14, 0), Vector3(19, 0.28, 19), BASE[idx])
	for px in [-9.2, 9.2]:
		for pz in [-9.2, 9.2]:
			_cylinder(region_root, "PlazaCornerBollard", Vector3(px, 0.65, pz), 0.34, 1.05, "5a6a6e", 0.25)
			_sphere(region_root, "PlazaBollardOrb", Vector3(px, 1.28, pz), 0.22, HIGHLIGHT[idx], 0.15, 0.65)
	# Ornate stone & brass astrolabe compass centerpiece (replaces plain flat yellow decagon)
	_cylinder(region_root, "CompassCurb", Vector3(0, 0.30, 0), 4.0, 0.22, "4a585c", 0.18)
	_cylinder(region_root, "AlmanacCompass", Vector3(0, 0.35, 0), 3.3, 0.20, HIGHLIGHT[idx], 0.32)
	_cylinder(region_root, "CompassInnerDisc", Vector3(0, 0.42, 0), 2.1, 0.14, BASE[idx], 0.22)
	for c_ang in [0.0, PI * 0.5]:
		var spoke := _box(region_root, "CompassCardinalSpoke", Vector3(0, 0.47, 0), Vector3(7.4, 0.08, 0.32), "d8a354", 0.7)
		spoke.rotation.y = c_ang
	var armillary := TorusMesh.new()
	armillary.inner_radius = 1.05
	armillary.outer_radius = 1.18
	armillary.rings = 18
	armillary.ring_segments = 8
	var ring_mi := MeshInstance3D.new()
	ring_mi.name = "CompassArmillaryRing"
	ring_mi.mesh = armillary
	ring_mi.position = Vector3(0, 1.55, 0)
	ring_mi.rotation.x = 0.55
	ring_mi.material_override = _material("e5b96e", 0.75, 0.28)
	region_root.add_child(ring_mi)
	animated_spinners.append({"node": ring_mi, "axis": Vector3.UP, "speed": 0.45})

func build_region(target: String, completed: Dictionary, found: Dictionary = {}) -> void:
	if not REGION_NAMES.has(target):
		return
	region = target
	objects.clear()
	station_nodes.clear()
	secret_nodes.clear()
	marker_bob.clear()
	animated_spinners.clear()
	npc_rigs.clear()
	_distance_labels.clear()
	if region_root != null:
		region_root.queue_free()
	region_root = Node3D.new()
	region_root.name = "RegionalField_" + str(REGION_NAMES.find(region))
	add_child(region_root)
	var idx: int = REGION_NAMES.find(region)
	_build_biome_terrain(idx)
	_build_compass_plaza(idx)
	_label(region_root, region.to_upper(), Vector3(0, 4.4, 0), Color("fff4da"), 44)
	_build_biome_centerpiece(idx)

	var quests: Array = CATALOG.read_table("quests").get("quests", [])
	var index: int = 0
	for q in quests:
		if q.get("region", "") != region:
			continue
		var angle: float = float(index) * TAU / 6.0 - PI * 0.5
		var position_3d := Vector3(cos(angle) * 24.0, 0.0, sin(angle) * 24.0)
		var done: bool = completed.has(str(q["id"]))
		_add_object("quest", str(q["id"]), position_3d, str(q["title"]), region_root, done, index)
		var departure := Vector3(cos(angle + 0.19) * 32.0, 0.0, sin(angle + 0.19) * 32.0)
		_add_object("deploy", str(q["id"]), departure, "DEPLOY · " + str(q["id"]).right(3), region_root, done, index)
		var road := _box(region_root, "Footpath", position_3d * 0.5 + Vector3(0, 0.03, 0), Vector3(3.4, 0.07, 24.0), "8d7f6a")
		road.rotation.y = -angle - PI / 2.0
		if done:
			_add_restored_infrastructure(position_3d, idx, index)
		index += 1

	var secrets: Array = CATALOG.read_table("secrets").get("secrets", [])
	index = 0
	for s in secrets:
		if s.get("region", "") != region:
			continue
		var angle: float = float(index) * TAU / 6.0 + 0.32
		var place := Vector3(cos(angle) * 42.0, 0.0, sin(angle) * 42.0)
		_add_object("secret", str(s["id"]), place, "FOUND" if found.has(str(s["id"])) else "???", region_root, found.has(str(s["id"])), index)
		index += 1

	index = 0
	for event in CATALOG.read_table("ambient_encounters").get("encounters", []):
		if event.get("region", "") != region:
			continue
		var angle: float = float(index) * TAU / 5.0 + 0.58
		_add_object("ambient", str(event["id"]), Vector3(cos(angle) * 35.0, 0.0, sin(angle) * 35.0), str(event["name"]), region_root, false, index)
		index += 1

	index = 0
	for c in CATALOG.read_table("replay_challenges").get("challenges", []):
		if c.get("region", "") != region:
			continue
		var angle: float = float(index) * TAU / 2.0 + PI * 0.25
		_add_object("challenge", str(c["id"]), Vector3(cos(angle) * 14.0, 0.0, sin(angle) * 14.0), str(c["title"]), region_root, false, index)
		index += 1

	index = 0
	for npc in CATALOG.read_table("npcs").get("npcs", []):
		if npc.get("region", "") != region:
			continue
		var angle: float = float(index) * TAU / 5.0 + 0.17
		var p := Vector3(cos(angle) * 10.5, 0.0, sin(angle) * 10.5)
		_build_npc_character(npc, p, index)
		index += 1

	var canopy_mesh := _build_almanac_canopy_mesh() if idx in [0, 4] else null
	var canopy_mat := _material("ffffff", 0.0, 0.88)
	canopy_mat.vertex_color_use_as_albedo = true
	var prop_budget: int = 18 if quality_profile == "explorer" else (48 if quality_profile == "ultra" else 36)
	var rng := RandomNumberGenerator.new()
	rng.seed = 202701 + idx * 389
	for j in range(prop_budget):
		var angle: float = rng.randf_range(0.0, TAU)
		var radius: float = rng.randf_range(47.0, 62.0)
		var p := Vector3(cos(angle) * radius, 0.0, sin(angle) * radius)
		var sc: float = rng.randf_range(0.85, 1.35)
		match idx:
			0, 4:
				var tr := _cylinder(region_root, "GroveTrunk" + str(j), p + Vector3(0, 1.8 * sc, 0), 0.34 * sc, 3.6 * sc, "5d4739")
				tr.mesh.top_radius = 0.20 * sc
				var cr := MeshInstance3D.new()
				cr.name = "GroveCrown" + str(j)
				cr.mesh = canopy_mesh
				cr.position = p + Vector3(0, 4.1 * sc, 0)
				cr.rotation.y = rng.randf_range(0.0, TAU)
				cr.scale = Vector3.ONE * sc
				cr.material_override = _material("5d8e5c" if idx == 0 else "7cb66b", 0.0, 0.88)
				region_root.add_child(cr)
			1:
				var col := _cylinder(region_root, "SkyPillar" + str(j), p + Vector3(0, 3.5 * sc, 0), 0.85 * sc, 7.0 * sc, "dcd3b8")
				col.mesh.top_radius = 0.65 * sc
				if quality_profile != "explorer":
					_box(region_root, "SkyCap" + str(j), p + Vector3(0, 7.2 * sc, 0), Vector3(2.1 * sc, 0.45, 2.1 * sc), "9ab4d4", 0.20)
			2:
				var stk := _cylinder(region_root, "CopperStack" + str(j), p + Vector3(0, 4.0 * sc, 0), 1.0 * sc, 8.0 * sc, "b0774c", 0.35)
				stk.mesh.top_radius = 0.72 * sc
				if quality_profile != "explorer":
					_cylinder(region_root, "StackRing" + str(j), p + Vector3(0, 7.2 * sc, 0), 1.15 * sc, 0.38, "e5b878", 0.55)
			3:
				var sp := _cylinder(region_root, "CrystalSpire" + str(j), p + Vector3(0, 3.0 * sc, 0), 1.05 * sc, 6.0 * sc, "6fa4b8", 0.25, 0.42 if quality_profile != "explorer" else 0.0)
				sp.mesh.top_radius = 0.12
				sp.rotation.z = rng.randf_range(-0.18, 0.18)
			5:
				_box(region_root, "SandstoneMesa" + str(j), p + Vector3(0, 2.2 * sc, 0), Vector3(3.8 * sc, 4.4 * sc, 3.2 * sc), "a86e48")
				if quality_profile != "explorer":
					_box(region_root, "MesaTier" + str(j), p + Vector3(0, 4.7 * sc, 0), Vector3(2.9 * sc, 1.4 * sc, 2.5 * sc), "be8257")
					_box(region_root, "MesaCap" + str(j), p + Vector3(0, 5.6 * sc, 0), Vector3(3.3 * sc, 0.45, 2.8 * sc), "d3996b")
	_build_biome_scatter(idx, rng)
	show_kit_preview("", "")

func _build_biome_scatter(idx: int, rng: RandomNumberGenerator) -> void:
	# MultiMesh meadow tufts in lush biomes, faceted mineral spires in rocky/crystal biomes
	var count := 65 if quality_profile == "explorer" else 180
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	if idx in [0, 1, 4]:
		var tuft := SphereMesh.new()
		tuft.radius = 0.34
		tuft.height = 0.28
		tuft.radial_segments = 6
		tuft.rings = 3
		mm.mesh = tuft
	else:
		var prism := CylinderMesh.new()
		prism.top_radius = 0.04
		prism.bottom_radius = 0.24
		prism.height = 0.44
		prism.radial_segments = 5
		mm.mesh = prism
	mm.instance_count = count
	var base_tint := Color("598957") if idx in [0, 4] else (Color("6f938e") if idx == 1 else Color(HIGHLIGHT[idx]).lerp(Color(GROUND[idx]), 0.40))
	for i in range(count):
		var a := rng.randf_range(0.0, TAU)
		var r := rng.randf_range(16.5, 42.5)
		var sc := rng.randf_range(0.7, 1.45)
		var b := Basis(Vector3.UP, rng.randf_range(0.0, TAU)).scaled(Vector3(sc, sc * (0.85 if idx in [0, 1, 4] else 1.0), sc))
		mm.set_instance_transform(i, Transform3D(b, Vector3(cos(a) * r, (0.06 if idx in [0, 1, 4] else 0.16) * sc, sin(a) * r)))
		mm.set_instance_color(i, base_tint.lightened(rng.randf_range(-0.10, 0.14)))
	var mi := MultiMeshInstance3D.new()
	mi.name = "BiomeFieldScatter"
	mi.multimesh = mm
	var mat := _material("ffffff", 0.12 if idx in [2, 3] else 0.0, 0.88)
	mat.vertex_color_use_as_albedo = true
	mi.material_override = mat
	region_root.add_child(mi)

func _add_restored_infrastructure(p: Vector3, realm_index: int, quest_index: int) -> void:
	var host := Node3D.new()
	host.name = "RestoredMachine_%d_%d" % [realm_index, quest_index]
	host.position = p + Vector3(4.0, 0.0, 3.0)
	region_root.add_child(host)
	match realm_index:
		0:
			_box(host, "BridgeDeck", Vector3(0, 1.1, 0), Vector3(4.0, 0.35, 1.2), "c6a278")
			for x in [-1.6, 1.6]:
				_box(host, "BridgeSupport", Vector3(x, 0.65, 0), Vector3(0.32, 1.3, 0.35), "7dd1ab")
			_cylinder(host, "BellTower", Vector3(0, 2.3, 0), 0.45, 1.6, "efcd91", 0.3)
		1:
			_cylinder(host, "SkyLiftPylon", Vector3(0, 2.5, 0), 0.33, 5.0, "e3dfc9")
			var lift := _box(host, "LiftDeck", Vector3(0, 2.2, 0), Vector3(3.0, 0.25, 2.0), "85cbd8")
			marker_bob.append(lift)
			_cylinder(host, "BeaconCap", Vector3(0, 5.4, 0), 0.7, 0.5, "ffd6a8", 0.3, 0.5)
		2:
			var rotor := _cylinder(host, "FactoryRotor", Vector3(0, 1.7, 0), 1.35, 0.5, "e0ad76", 0.5)
			rotor.rotation.x = PI * 0.5
			animated_spinners.append({"node": rotor, "axis": Vector3(0, 0, 1), "speed": 1.4})
			_box(host, "Conveyor", Vector3(0, 0.5, 0), Vector3(4.0, 0.6, 1.4), "86b8b8")
		3:
			_cylinder(host, "SurveyBase", Vector3(0, 0.4, 0), 1.0, 0.8, "7cb3c4")
			var refl := _box(host, "Reflector", Vector3(0, 2.2, 0), Vector3(0.18, 3.5, 1.4), "b4ecfa", 0.7, 0.4)
			animated_spinners.append({"node": refl, "axis": Vector3(0, 1, 0), "speed": 0.55})
		4:
			_cylinder(host, "FriendlyWaterTank", Vector3(0, 1.0, 0), 1.3, 2.0, "75cbb2")
			_box(host, "IrrigationChannel", Vector3(2.0, 0.35, 0), Vector3(4.0, 0.3, 0.6), "a2dfad")
		5:
			_box(host, "WellBalancedCart", Vector3(0, 1.4, 0), Vector3(3.0, 0.8, 1.5), "cdb08b")
			for z in [-0.9, 0.9]:
				var w := _cylinder(host, "StableWheel", Vector3(-0.65, 0.6, z), 0.58, 0.35, "82d1b5")
				w.rotation.x = PI * 0.5
	_cylinder(host, "RepairedSignal_%d" % quest_index, Vector3(1.6, 2.6, 0), 0.35, 1.25, "80e3af", 0.3, 0.6)

func nearest(position_3d: Vector3, radius: float = INTERACT_RADIUS) -> Dictionary:
	var result: Dictionary = {}
	var nearest_d: float = radius
	for item in objects:
		var d: float = position_3d.distance_to(item["pos"])
		if d < nearest_d:
			nearest_d = d
			result = item
	return result

func station_position(quest_id: String, deployment: bool = false) -> Vector3:
	for entry in objects:
		if entry["id"] == quest_id and entry["kind"] == ("deploy" if deployment else "quest"):
			return entry["pos"]
	return Vector3.ZERO

func show_kit_preview(first: String, second: String, repaired_parts: Dictionary = {}, tested_parts: Dictionary = {}) -> void:
	if contraption_rig != null:
		contraption_rig.show_equipped_parts(first, second, repaired_parts, tested_parts)

func run_contraption_trial(profile: Dictionary, first: String, second: String, setting: float, repaired_parts: Dictionary = {}, tested_parts: Dictionary = {}) -> Dictionary:
	if contraption_rig != null:
		return contraption_rig.run_observed_trial(profile, first, second, setting, repaired_parts, tested_parts)
	return {"valid": false, "reason": "Contraption rig unavailable."}

func show_test_result(result: Dictionary) -> void:
	if contraption_rig == null or contraption_rig.readout_label == null:
		return
	var passed: bool = bool(result.get("passed", false))
	var value: float = float(result.get("value", 0.0))
	contraption_rig.readout_label.text = "%s · %.3f %s\nSIMULATED 3D GAME-PHYSICS RIG · NOT CERTIFIED" % ["PASS" if passed else "REVISE", value, str(result.get("unit", ""))]
	contraption_rig.readout_label.modulate = Color("7deaba") if passed else Color("ffd08b")
	contraption_rig.active_anim_speed = 2.6 if passed else 0.75
	contraption_rig.active_anim_timer = 3.2

func _process(delta: float) -> void:
	time += delta
	for i in range(marker_bob.size()):
		var node: Node3D = marker_bob[i]
		if node != null and is_instance_valid(node):
			node.rotation.y += delta * 0.85
	for item in animated_spinners:
		var n: Node3D = item.get("node", null)
		if n != null and is_instance_valid(n):
			n.rotate_object_local(item["axis"], delta * float(item["speed"]))
	for rig in npc_rigs:
		var body: Node3D = rig.get("body", null)
		var arm: Node3D = rig.get("arm", null)
		var l_arm: Node3D = rig.get("left_arm", null)
		var head_n: Node3D = rig.get("head", null)
		var ph: float = float(rig.get("phase", 0.0))
		if body != null and is_instance_valid(body):
			body.position.y = sin(time * 1.9 + ph) * 0.012
		if arm != null and is_instance_valid(arm):
			arm.rotation.x = 0.14 + sin(time * 2.2 + ph) * 0.09
		if l_arm != null and is_instance_valid(l_arm):
			l_arm.rotation.x = 0.08 - sin(time * 1.7 + ph) * 0.05
		if head_n != null and is_instance_valid(head_n):
			head_n.rotation.y = sin(time * 0.8 + ph) * 0.14
	if _wayfinder_marker != null and _wayfinder_visible:
		_wayfinder_marker.position = _wayfinder_target_pos + Vector3(0.0, 2.85 + sin(time * 2.8) * 0.20, 0.0)
		if _wayfinder_diamond != null:
			_wayfinder_diamond.rotation.y = time * 1.8
