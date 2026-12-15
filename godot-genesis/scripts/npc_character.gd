extends Node3D
class_name GenesisNPCCharacter

const RIG_BUILDER := preload("res://scripts/character_rig_builder.gd")

var npc_id: String = "orrin"
var display_name: String = "Orrin"
var role_title: String = "Workshop Tinkerer"
var look_target: Node3D

var _body_pivot: Node3D
var _head_pivot: Node3D
var _right_arm: Node3D
var _left_arm: Node3D
var _right_elbow: Node3D
var _left_elbow: Node3D
var _badge: Label3D
var _clock: float = 0.0
var _base_yaw: float = 0.0

func _mat(tint: Color, metal: float = 0.0, rough: float = 0.78) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = tint
	m.metallic = metal
	m.roughness = rough
	return m

func _mesh(parent: Node3D, shape: Mesh, name_str: String, at: Vector3, tint: Color, metal: float = 0.0, rough: float = 0.78) -> MeshInstance3D:
	var n := MeshInstance3D.new()
	n.name = name_str
	n.mesh = shape
	n.position = at
	n.material_override = _mat(tint, metal, rough)
	parent.add_child(n)
	return n

func _box(parent: Node3D, name_str: String, at: Vector3, dims: Vector3, tint: Color, metal: float = 0.0) -> MeshInstance3D:
	var s := BoxMesh.new()
	s.size = dims
	return _mesh(parent, s, name_str, at, tint, metal)

func setup(id_str: String, full_name: String, role: String, yaw_rad: float = 0.0) -> void:
	npc_id = id_str
	display_name = full_name
	role_title = role
	_base_yaw = yaw_rad
	rotation.y = yaw_rad

func _ready() -> void:
	name = "NPC_" + npc_id.capitalize()
	var col_body := StaticBody3D.new()
	col_body.name = "NPCCollider"
	var col := CollisionShape3D.new()
	var shape := CylinderShape3D.new()
	shape.radius = 0.42
	shape.height = 1.85
	col.shape = shape
	col.position.y = 0.925
	col_body.add_child(col)
	add_child(col_body)

	var palette := _palette_for_npc(npc_id)
	var rig := RIG_BUILDER.build_adventurer_rig(palette)
	_body_pivot = rig["root"]
	_body_pivot.name = "CharacterRig"
	add_child(_body_pivot)
	_head_pivot = rig["head"]
	_right_arm = rig["right_arm"]
	_left_arm = rig["left_arm"]
	_right_elbow = rig["right_elbow"]
	_left_elbow = rig["left_elbow"]

	_equip_npc_props(npc_id)

	_badge = Label3D.new()
	_badge.name = "NPCNameTag"
	_badge.text = "%s\n%s" % [display_name.to_upper(), role_title]
	_badge.font_size = 20
	_badge.pixel_size = 0.0048
	_badge.outline_size = 5
	_badge.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_badge.modulate = Color("f1d59c")
	_badge.position = Vector3(0, 1.92, 0)
	_badge.visible = false
	add_child(_badge)

func _process(delta: float) -> void:
	_clock += delta
	if _body_pivot != null:
		_body_pivot.position.y = sin(_clock * 1.8) * 0.009
	if _right_arm != null:
		_right_arm.rotation.x = 0.18 + sin(_clock * 2.1) * 0.09
	if _left_arm != null:
		_left_arm.rotation.x = 0.10 - sin(_clock * 1.6) * 0.05
	if _right_elbow != null:
		_right_elbow.rotation.x = 0.38
	if _left_elbow != null:
		_left_elbow.rotation.x = 0.32
	if look_target != null and is_instance_valid(look_target):
		var d := global_position.distance_to(look_target.global_position)
		if _badge != null:
			_badge.visible = d < 10.0
		if _head_pivot != null and d < 9.0:
			var local_dir := global_transform.basis.inverse() * (look_target.global_position - global_position)
			var target_yaw := clampf(atan2(-local_dir.x, -local_dir.z), -0.65, 0.65)
			_head_pivot.rotation.y = lerpf(_head_pivot.rotation.y, target_yaw, clampf(delta * 5.0, 0.0, 1.0))
		elif _head_pivot != null:
			_head_pivot.rotation.y = lerpf(_head_pivot.rotation.y, 0.0, clampf(delta * 3.0, 0.0, 1.0))

func _palette_for_npc(id_str: String) -> Dictionary:
	match id_str:
		"maeve":
			return {
				"coat": Color("32616c"), "shirt": Color("e2d4bc"), "apron": Color("a65947"),
				"trouser": Color("2b3e48"), "leather": Color("473327"), "skin": Color("ddb58d"),
				"hair": Color("5b3326"), "brass": Color("d5a055"), "cape": Color("4d7b7e"),
				"eye": Color("3b645c"), "goggle_lens": Color("efc889"),
				"has_cape": true, "has_goggles": true, "lean": true,
			}
		"toma":
			return {
				"coat": Color("2d586e"), "shirt": Color("dce7e4"), "apron": Color("6d4934"),
				"trouser": Color("243640"), "leather": Color("3c2a21"), "skin": Color("d6a880"),
				"hair": Color("3a2b24"), "brass": Color("d5a055"), "cape": Color("3f7085"),
				"eye": Color("346670"), "goggle_lens": Color("7deaba"),
				"has_cape": false, "has_goggles": true, "lean": false,
			}
		"bram":
			return {
				"coat": Color("4f3c34"), "shirt": Color("cbb89c"), "apron": Color("b85d38"),
				"trouser": Color("2a2b30"), "leather": Color("3e261c"), "skin": Color("c7926a"),
				"hair": Color("3f3734"), "brass": Color("e09d4e"), "cape": Color("7d4129"),
				"eye": Color("4f3729"), "goggle_lens": Color("ffb454"),
				"has_cape": false, "has_goggles": true, "lean": false,
			}
		"suri":
			return {
				"coat": Color("3d6d4b"), "shirt": Color("e7ead6"), "apron": Color("86ab63"),
				"trouser": Color("334438"), "leather": Color("54402d"), "skin": Color("d3a378"),
				"hair": Color("2d2a24"), "brass": Color("d5b368"), "cape": Color("5a8d60"),
				"eye": Color("3b6e49"), "goggle_lens": Color("a6f2a2"),
				"has_cape": true, "has_goggles": true, "lean": true,
			}
		"iona":
			return {
				"coat": Color("373d6b"), "shirt": Color("e2dff0"), "apron": Color("745b8e"),
				"trouser": Color("232744"), "leather": Color("3c3048"), "skin": Color("dfc2a4"),
				"hair": Color("877d99"), "brass": Color("ecc278"), "cape": Color("4d538a"),
				"eye": Color("674f9e"), "goggle_lens": Color("cfa9ff"),
				"has_cape": true, "has_goggles": true, "lean": true,
			}
		_:
			return {
				"coat": Color("7b5a42"), "shirt": Color("d8c5a3"), "apron": Color("b47c4c"),
				"trouser": Color("2b3e48"), "leather": Color("473327"), "skin": Color("cfa177"),
				"hair": Color("6e7178"), "brass": Color("d5a055"), "cape": Color("9e6b46"),
				"eye": Color("4a5763"), "goggle_lens": Color("7ce89d"),
				"has_cape": false, "has_goggles": true, "lean": false,
			}

func _equip_npc_props(id_str: String) -> void:
	match id_str:
		"maeve":
			var board := _box(_left_elbow, "BridgeDiagramBoard", Vector3(-0.04, -0.22, -0.15), Vector3(0.24, 0.025, 0.30), Color("d7c8ab"))
			board.rotation.x = 0.25
			_box(_right_elbow, "StewardLanternCap", Vector3(0.0, -0.25, -0.09), Vector3(0.14, 0.035, 0.14), Color("473327"), 0.4)
			var lantern := _box(_right_elbow, "StewardLantern", Vector3(0.0, -0.32, -0.09), Vector3(0.11, 0.14, 0.11), Color("efc889"))
			var lmat := _mat(Color("efc889"), 0.1, 0.25)
			lmat.emission_enabled = true
			lmat.emission = Color("f6c978")
			lmat.emission_energy_multiplier = 1.4
			lantern.material_override = lmat
			_box(_right_elbow, "StewardLanternBase", Vector3(0.0, -0.40, -0.09), Vector3(0.13, 0.03, 0.13), Color("473327"), 0.4)
		"toma":
			_box(_left_elbow, "HydroSlate", Vector3(-0.04, -0.22, -0.14), Vector3(0.22, 0.03, 0.28), Color("67b9b3"))
			var ring := TorusMesh.new()
			ring.inner_radius = 0.08
			ring.outer_radius = 0.12
			var gear := _mesh(_right_elbow, ring, "CalibratorGear", Vector3(0.0, -0.27, -0.11), Color("d5a055"), 0.78, 0.28)
			gear.rotation.x = PI * 0.5
		"bram":
			_box(_right_elbow, "FoundryMalletHandle", Vector3(0.0, -0.25, -0.12), Vector3(0.035, 0.035, 0.36), Color("5b3a24"))
			_box(_right_elbow, "FoundryMalletHead", Vector3(0.0, -0.25, -0.29), Vector3(0.16, 0.10, 0.10), Color("889196"), 0.85)
		"suri":
			_box(_left_elbow, "BotanicalPad", Vector3(-0.03, -0.22, -0.14), Vector3(0.22, 0.025, 0.26), Color("b7c995"))
			var vial := _box(_right_elbow, "SeedglassVial", Vector3(0.0, -0.27, -0.10), Vector3(0.08, 0.16, 0.08), Color("88f0b2"))
			var vmat := _mat(Color("88f0b2"), 0.1, 0.2)
			vmat.emission_enabled = true
			vmat.emission = Color("7be6a2")
			vmat.emission_energy_multiplier = 1.25
			vial.material_override = vmat
		"iona":
			_box(_left_elbow, "StarChartFolio", Vector3(-0.04, -0.22, -0.14), Vector3(0.24, 0.025, 0.30), Color("c9b9e6"))
			var ring := TorusMesh.new()
			ring.inner_radius = 0.09
			ring.outer_radius = 0.13
			var sextant := _mesh(_right_elbow, ring, "AstralSextant", Vector3(0.0, -0.27, -0.12), Color("ecc278"), 0.85, 0.25)
			sextant.rotation.z = 0.45
		_:
			_box(_right_elbow, "TinkererWrench", Vector3(0.0, -0.25, -0.14), Vector3(0.04, 0.04, 0.32), Color("d5a055"), 0.78)
