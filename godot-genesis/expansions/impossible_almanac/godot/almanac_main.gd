extends Node3D
# Complete standalone playable side-adventure / opt-in Genesis expansion mode.
# Implements all 36 four-stage missions with real world interactions and a
# deterministic, explicitly simplified learning-game laboratory.
const CATALOG := preload("res://expansions/impossible_almanac/godot/almanac_catalog.gd")
const QUEST_SERVICE := preload("res://expansions/impossible_almanac/godot/almanac_quest_service.gd")
const EXPERIMENT := preload("res://expansions/impossible_almanac/godot/almanac_experiment.gd")
const WORLD := preload("res://expansions/impossible_almanac/godot/almanac_world.gd")
const UI := preload("res://expansions/impossible_almanac/godot/almanac_ui.gd")
const SAVE := preload("res://expansions/impossible_almanac/godot/almanac_save.gd")
const BLUEPRINT := preload("res://expansions/impossible_almanac/godot/almanac_blueprint.gd")
const WALK_SPEED := 10.5
var service
var world
var ui
var player: Node3D
var camera: Camera3D
var region: String = "Founders Valley"
var selected_quest: String = "almanac.quest.001"
var active_challenge: String = ""
var profiles: Dictionary = {}
var last_status: String = "Welcome, inventor. Simulated 3D game-physics rigs only — not real engineering certification."
var audio_player: AudioStreamPlayer
var sound_enabled: bool = true
var quality_name: String = "creator"
var camera_far_budget: float = 175.0
var sun_light: DirectionalLight3D
var sky_fill_light: DirectionalLight3D
var sky_material: ProceduralSkyMaterial
var world_environment: Environment
var _player_model: Node3D
var _player_torso: Node3D
var _player_head: Node3D
var _player_left_leg: Node3D
var _player_right_leg: Node3D
var _player_left_knee: Node3D
var _player_right_knee: Node3D
var _player_left_arm: Node3D
var _player_right_arm: Node3D
var _player_left_elbow: Node3D
var _player_right_elbow: Node3D
var _player_cloak: Node3D
var _player_cloak_mid: Node3D
var _player_cloak_tip: Node3D
var _walk_clock: float = 0.0
var _idle_clock: float = 0.0
var _cam_yaw: float = 0.0
var _cam_pitch: float = 0.44
var _cam_dist: float = 11.4
var _cam_dragging: bool = false

func _apply_quality_profile() -> void:
	if ResourceLoader.exists("res://scripts/quality_profiles.gd"):
		var qp: Variant = load("res://scripts/quality_profiles.gd")
		if qp != null:
			quality_name = str(qp.resolve_requested())
			var settings: Dictionary = qp.get_settings(quality_name)
			Engine.max_fps = int(settings.get("fps_cap", 60))
			if get_viewport() != null:
				get_viewport().scaling_3d_scale = clampf(float(settings.get("resolution_scale", 1.0)), 0.5, 1.0)
			camera_far_budget = minf(175.0, float(settings.get("camera_far", 175.0)))
			return
	var arch := Engine.get_architecture_name().to_lower()
	if OS.get_name() == "Linux" and (arch.contains("arm") or arch.contains("aarch64")):
		quality_name = "explorer"
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--quality="):
			var choice := arg.trim_prefix("--quality=").to_lower()
			if choice in ["explorer", "creator", "ultra"]:
				quality_name = choice
	if quality_name == "explorer":
		Engine.max_fps = 30
		if get_viewport() != null:
			get_viewport().scaling_3d_scale = 0.75
		camera_far_budget = 165.0

func _ready() -> void:
	_apply_quality_profile()
	profiles = EXPERIMENT.profile_index()
	service = QUEST_SERVICE.new()
	service.name = "AlmanacProgress"
	add_child(service)
	_load_progress(false)
	sound_enabled = service.sound_enabled
	_create_environment()
	_apply_region_atmosphere(region)
	world = WORLD.new()
	world.name = "AlmanacSixRegions"
	world.quality_profile = quality_name
	add_child(world)
	world.build_region(region,service.completed,service.secrets)
	if not service.quests.has(selected_quest) or service.quests[selected_quest]["region"] != region:
		for quest_id in service.quests:
			if service.quests[quest_id]["region"] == region:
				selected_quest = str(quest_id)
				if service.is_available(selected_quest): break
	_build_player()
	ui = UI.new()
	ui.name = "AlmanacFieldTablet"
	add_child(ui)
	ui.region_requested.connect(_travel)
	ui.quest_requested.connect(_choose_quest)
	ui.goto_requested.connect(_guide_to_site)
	ui.predict_requested.connect(_predict)
	ui.trial_requested.connect(_trial)
	ui.blueprint_export_requested.connect(_export_blueprint)
	ui.blueprint_import_requested.connect(_import_blueprint)
	ui.save_requested.connect(_save_progress)
	ui.load_requested.connect(func() -> void: _load_progress(true))
	ui.humor_changed.connect(_set_humor)
	ui.museum_changed.connect(_set_museum)
	ui.sound_changed.connect(_set_sound)
	ui.library_requested.connect(_library)
	ui.repair_requested.connect(_repair_used_part)
	ui.return_requested.connect(_return_to_genesis)
	ui.part_first.item_selected.connect(func(_index: int) -> void: _update_preview())
	ui.part_second.item_selected.connect(func(_index: int) -> void: _update_preview())
	ui.tuning.value_changed.connect(func(_amount: float) -> void: _remember_lab())
	ui.reset_part_selection(service.first_part,service.second_part,service.control_setting)
	service.quest_completed.connect(_completed_quest)
	service.honor_earned.connect(func(_id: String) -> void: _set_status("HONOR EARNED · A personal, private maker achievement!"))
	service.secret_found.connect(func(_id: String) -> void: _tone("secret"))
	audio_player = AudioStreamPlayer.new()
	add_child(audio_player)
	_set_status(last_status)
	_update_preview()
	_refresh()

func _exit_tree() -> void:
	if audio_player != null:
		audio_player.stop()
		audio_player.stream = null

func _create_environment() -> void:
	var is_explorer: bool = quality_name == "explorer"
	sun_light = DirectionalLight3D.new()
	sun_light.name = "FriendlyAerialSun"
	sun_light.rotation_degrees = Vector3(-32.0, -118.0, 0.0)
	sun_light.light_color = Color("ffe4b8")
	sun_light.light_energy = 1.08 if is_explorer else 1.18
	sun_light.shadow_enabled = not is_explorer
	sun_light.directional_shadow_max_distance = 160.0 if quality_name == "ultra" else 105.0
	sun_light.shadow_bias = 0.04
	sun_light.shadow_normal_bias = 1.2
	add_child(sun_light)
	if not is_explorer:
		sky_fill_light = DirectionalLight3D.new()
		sky_fill_light.name = "SkyCoolFill"
		sky_fill_light.rotation_degrees = Vector3(-40.0, 58.0, 0.0)
		sky_fill_light.light_color = Color("8fc4d6")
		sky_fill_light.light_energy = 0.34
		sky_fill_light.shadow_enabled = false
		add_child(sky_fill_light)
	sky_material = ProceduralSkyMaterial.new()
	sky_material.sky_top_color = Color("235275")
	sky_material.sky_horizon_color = Color("ebc78a")
	sky_material.sky_curve = 0.14
	sky_material.ground_bottom_color = Color("192b38")
	sky_material.ground_horizon_color = Color("9fb8ad")
	var sky := Sky.new()
	sky.sky_material = sky_material
	world_environment = Environment.new()
	world_environment.background_mode = Environment.BG_SKY
	world_environment.sky = sky
	world_environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	world_environment.ambient_light_color = Color("86b3bf")
	world_environment.ambient_light_energy = 0.48 if is_explorer else 0.36
	world_environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	world_environment.tonemap_exposure = 0.98
	world_environment.tonemap_white = 1.50
	world_environment.fog_enabled = true
	world_environment.fog_density = 0.0040 if is_explorer else 0.0032
	world_environment.fog_sky_affect = 0.22
	if not is_explorer:
		world_environment.glow_enabled = true
		world_environment.glow_intensity = 0.22
		world_environment.glow_bloom = 0.05
		world_environment.glow_hdr_threshold = 1.12
	var sky_node := WorldEnvironment.new()
	sky_node.environment = world_environment
	add_child(sky_node)

func _apply_region_atmosphere(target: String) -> void:
	if sky_material == null or world_environment == null or sun_light == null:
		return
	match target:
		"Founders Valley":
			sky_material.sky_top_color = Color("255375")
			sky_material.sky_horizon_color = Color("efc88a")
			sun_light.light_color = Color("ffe8c2")
			world_environment.ambient_light_color = Color("8cb5bd")
			world_environment.fog_light_color = Color("a7ccd0")
		"Sky Citadels":
			sky_material.sky_top_color = Color("1f427a")
			sky_material.sky_horizon_color = Color("cde2ff")
			sun_light.light_color = Color("fff2db")
			world_environment.ambient_light_color = Color("9ec0db")
			world_environment.fog_light_color = Color("bdd6ee")
		"Copperwild":
			sky_material.sky_top_color = Color("46374b")
			sky_material.sky_horizon_color = Color("e09d67")
			sun_light.light_color = Color("ffd1a3")
			world_environment.ambient_light_color = Color("b69784")
			world_environment.fog_light_color = Color("c99e82")
		"Crystal Deep":
			sky_material.sky_top_color = Color("131d2f")
			sky_material.sky_horizon_color = Color("3a5e78")
			sun_light.light_color = Color("b5e2f5")
			world_environment.ambient_light_color = Color("5a7e96")
			world_environment.fog_light_color = Color("446782")
		"Verdant Circuit":
			sky_material.sky_top_color = Color("265f64")
			sky_material.sky_horizon_color = Color("cbe8b5")
			sun_light.light_color = Color("f6f5d2")
			world_environment.ambient_light_color = Color("8ec4a2")
			world_environment.fog_light_color = Color("addbc0")
		"Ember Frontier":
			sky_material.sky_top_color = Color("513646")
			sky_material.sky_horizon_color = Color("f0b278")
			sun_light.light_color = Color("ffdaaa")
			world_environment.ambient_light_color = Color("c29c7d")
			world_environment.fog_light_color = Color("deb18b")

func _player_part(parent: Node3D, mesh_shape: Mesh, pos: Vector3, hex_color: String, metal: float = 0.0) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh_shape
	mi.position = pos
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(hex_color)
	mat.metallic = metal
	mat.roughness = 0.65
	mi.material_override = mat
	parent.add_child(mi)
	return mi

func _build_player() -> void:
	player = Node3D.new()
	player.name = "AdventuringMaker"
	player.position = Vector3(0, 0, 5)
	add_child(player)
	if ResourceLoader.exists("res://scripts/character_rig_builder.gd"):
		var rig_builder: Variant = load("res://scripts/character_rig_builder.gd")
		var rig: Dictionary = rig_builder.build_adventurer_rig({
			"coat": Color("c88a46"),
			"shirt": Color("e8dcc2"),
			"apron": Color("8d5738"),
			"trouser": Color("314650"),
			"leather": Color("4a3428"),
			"skin": Color("dfb48d"),
			"hair": Color("483024"),
			"brass": Color("d8a354"),
			"cape": Color("3b6f75"),
			"eye": Color("346368"),
			"goggle_lens": Color("6bd1c6"),
			"has_cape": true,
			"has_goggles": true,
		})
		_player_model = rig["root"]
		_player_model.name = "SculptedAlmanacCharacter"
		player.add_child(_player_model)
		_player_torso = rig.get("torso", null)
		_player_head = rig.get("head", null)
		_player_left_leg = rig.get("left_leg", null)
		_player_right_leg = rig.get("right_leg", null)
		_player_left_knee = rig.get("left_knee", null)
		_player_right_knee = rig.get("right_knee", null)
		_player_left_arm = rig.get("left_arm", null)
		_player_right_arm = rig.get("right_arm", null)
		_player_left_elbow = rig.get("left_elbow", null)
		_player_right_elbow = rig.get("right_elbow", null)
		_player_cloak = rig.get("cloak", null)
		_player_cloak_mid = rig.get("cloak_mid", null)
		_player_cloak_tip = rig.get("cloak_tip", null)
	else:
		_player_model = player
		for side in [-1.0, 1.0]:
			var leg_pivot := Node3D.new()
			leg_pivot.position = Vector3(side * 0.16, 0.78, 0.0)
			player.add_child(leg_pivot)
			var leg_cap := CapsuleMesh.new()
			leg_cap.radius = 0.12
			leg_cap.height = 0.7
			_player_part(leg_pivot, leg_cap, Vector3(0.0, -0.35, 0.0), "314650")
			var boot_box := BoxMesh.new()
			boot_box.size = Vector3(0.22, 0.2, 0.36)
			_player_part(leg_pivot, boot_box, Vector3(0.0, -0.68, -0.04), "4a3428")
			if side < 0.0:
				_player_left_leg = leg_pivot
			else:
				_player_right_leg = leg_pivot
		var coat := CapsuleMesh.new()
		coat.radius = 0.33
		coat.height = 0.92
		_player_part(player, coat, Vector3(0.0, 1.18, 0.0), "e6ad63")
		var head := SphereMesh.new()
		head.radius = 0.24
		head.height = 0.48
		_player_part(player, head, Vector3(0.0, 1.88, 0.0), "d9af84")
		for side in [-1.0, 1.0]:
			var arm_pivot := Node3D.new()
			arm_pivot.position = Vector3(side * 0.42, 1.44, 0.0)
			player.add_child(arm_pivot)
			var arm_cap := CapsuleMesh.new()
			arm_cap.radius = 0.1
			arm_cap.height = 0.56
			_player_part(arm_pivot, arm_cap, Vector3(0.0, -0.24, 0.0), "d69d55")
			if side < 0.0:
				_player_left_arm = arm_pivot
			else:
				_player_right_arm = arm_pivot
	var disc := QuadMesh.new()
	disc.size = Vector2(1.05, 1.05)
	disc.orientation = QuadMesh.FACE_Y
	var sh := Shader.new()
	sh.code = """
shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled;
void fragment() {
\tvec2 d = UV * 2.0 - 1.0;
\tfloat r = dot(d, d);
\tALBEDO = vec3(0.05, 0.08, 0.10);
\tALPHA = smoothstep(1.0, 0.08, r) * 0.42;
}
"""
	var sm := ShaderMaterial.new()
	sm.shader = sh
	var shadow_mi := MeshInstance3D.new()
	shadow_mi.name = "GroundContactShadow"
	shadow_mi.mesh = disc
	shadow_mi.material_override = sm
	shadow_mi.position = Vector3(0.0, 0.03, 0.0)
	player.add_child(shadow_mi)

	camera = Camera3D.new()
	camera.name = "FieldAdventureCamera"
	camera.fov = 58.0
	camera.current = true
	camera.far = camera_far_budget
	add_child(camera)
	_snap_camera()

func _snap_camera() -> void:
	if player == null or camera == null:
		return
	var pivot := player.global_position + Vector3(0.0, 1.35, 0.0)
	var offset := Vector3(
		sin(_cam_yaw) * cos(_cam_pitch) * _cam_dist,
		sin(_cam_pitch) * _cam_dist,
		cos(_cam_yaw) * cos(_cam_pitch) * _cam_dist
	)
	camera.global_position = pivot + offset
	camera.look_at(pivot)

func _resolve_active_objective() -> Dictionary:
	var qid := selected_quest
	if service != null and (qid.is_empty() or not service.quests.has(qid) or service.completed.has(qid)):
		for candidate in service.quests:
			if service.quests[candidate]["region"] == region and not service.completed.has(candidate) and service.is_available(candidate):
				qid = str(candidate)
				break
	if service == null or qid.is_empty() or not service.quests.has(qid):
		return {"name": "%s · Explore & Discover" % region, "pos": Vector3.ZERO, "show_pin": false, "show_dist": false}
	var q_title := str(service.quests[qid].get("title", "Mission"))
	var step := str(service.stage_name(qid))
	if step == "observe":
		var pos_q: Vector3 = world.station_position(qid, false)
		return {"name": "Observe: %s [E]" % q_title, "pos": pos_q, "show_pin": true, "show_dist": true}
	elif step == "predict" or step == "test":
		return {"name": "Press [F3] Field Book (%s): %s" % [step.to_upper(), q_title], "pos": world.contraption_rig.global_position if world.contraption_rig != null else Vector3.ZERO, "show_pin": false, "show_dist": false}
	elif step == "deploy":
		var pos_d: Vector3 = world.station_position(qid, true)
		return {"name": "Deploy: %s [E]" % q_title, "pos": pos_d, "show_pin": true, "show_dist": true}
	return {"name": "Region Complete · Explore Secrets", "pos": Vector3.ZERO, "show_pin": false, "show_dist": false}

func _physics_process(delta: float) -> void:
	if player == null or ui == null or camera == null: return
	_idle_clock += delta
	var moving := false
	if not ui.is_open():
		var move_in := Vector2.ZERO
		if Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP): move_in.y += 1.0
		if Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN): move_in.y -= 1.0
		if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT): move_in.x -= 1.0
		if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT): move_in.x += 1.0
		if move_in.length_squared() > 0.001:
			moving = true
			var cam_fwd := -camera.global_transform.basis.z
			cam_fwd.y = 0.0
			if cam_fwd.length_squared() < 0.001:
				cam_fwd = Vector3.FORWARD
			cam_fwd = cam_fwd.normalized()
			var cam_right := Vector3(-cam_fwd.z, 0.0, cam_fwd.x)
			var direction := (cam_right * move_in.x + cam_fwd * move_in.y).normalized()
			player.position += direction * WALK_SPEED * delta
			player.position.x = clampf(player.position.x, -53, 53)
			player.position.z = clampf(player.position.z, -53, 53)
			var target_yaw := atan2(-direction.x, -direction.z)
			player.rotation.y = lerp_angle(player.rotation.y, target_yaw, minf(1.0, delta * 12.0))
			_walk_clock += delta * 9.5
			var s := sin(_walk_clock)
			var c := cos(_walk_clock)
			var swing: float = s * 0.56
			if _player_left_leg != null: _player_left_leg.rotation.x = swing
			if _player_right_leg != null: _player_right_leg.rotation.x = -swing
			if _player_left_knee != null: _player_left_knee.rotation.x = -maxf(0.0, -c * 0.62 + 0.10)
			if _player_right_knee != null: _player_right_knee.rotation.x = -maxf(0.0, c * 0.62 + 0.10)
			if _player_left_arm != null: _player_left_arm.rotation.x = -swing * 0.72
			if _player_right_arm != null: _player_right_arm.rotation.x = swing * 0.72
			if _player_left_elbow != null: _player_left_elbow.rotation.x = 0.28 + maxf(0.0, -s) * 0.30
			if _player_right_elbow != null: _player_right_elbow.rotation.x = 0.28 + maxf(0.0, s) * 0.30
			if _player_torso != null: _player_torso.rotation.x = lerpf(_player_torso.rotation.x, -0.07, minf(1.0, delta * 10.0))
	if not moving:
		var breath := sin(_idle_clock * 1.8)
		if _player_left_leg != null: _player_left_leg.rotation.x = lerpf(_player_left_leg.rotation.x, 0.0, minf(1.0, delta * 10.0))
		if _player_right_leg != null: _player_right_leg.rotation.x = lerpf(_player_right_leg.rotation.x, 0.0, minf(1.0, delta * 10.0))
		if _player_left_knee != null: _player_left_knee.rotation.x = lerpf(_player_left_knee.rotation.x, 0.0, minf(1.0, delta * 10.0))
		if _player_right_knee != null: _player_right_knee.rotation.x = lerpf(_player_right_knee.rotation.x, 0.0, minf(1.0, delta * 10.0))
		if _player_left_arm != null: _player_left_arm.rotation.x = lerpf(_player_left_arm.rotation.x, 0.04 * breath, minf(1.0, delta * 10.0))
		if _player_right_arm != null: _player_right_arm.rotation.x = lerpf(_player_right_arm.rotation.x, -0.04 * breath, minf(1.0, delta * 10.0))
		if _player_left_elbow != null: _player_left_elbow.rotation.x = lerpf(_player_left_elbow.rotation.x, 0.14, minf(1.0, delta * 10.0))
		if _player_right_elbow != null: _player_right_elbow.rotation.x = lerpf(_player_right_elbow.rotation.x, 0.16, minf(1.0, delta * 10.0))
		if _player_torso != null: _player_torso.rotation.x = lerpf(_player_torso.rotation.x, 0.0, minf(1.0, delta * 10.0))
	if _player_cloak != null:
		var pace := 1.0 if moving else 0.0
		var wind := sin(_idle_clock * 2.6) * 0.05 + sin(_walk_clock * 0.65) * 0.06 * pace
		_player_cloak.rotation.x = lerpf(_player_cloak.rotation.x, -(0.08 + pace * 0.26 + wind), minf(1.0, delta * 10.0))
		if _player_cloak_mid != null:
			_player_cloak_mid.rotation.x = lerpf(_player_cloak_mid.rotation.x, -(0.05 + pace * 0.14), minf(1.0, delta * 10.0))
		if _player_cloak_tip != null:
			_player_cloak_tip.rotation.x = lerpf(_player_cloak_tip.rotation.x, -(0.04 + pace * 0.10), minf(1.0, delta * 10.0))
	var pivot := player.global_position + Vector3(0.0, 1.35, 0.0)
	var offset := Vector3(
		sin(_cam_yaw) * cos(_cam_pitch) * _cam_dist,
		sin(_cam_pitch) * _cam_dist,
		cos(_cam_yaw) * cos(_cam_pitch) * _cam_dist
	)
	var desired: Vector3 = pivot + offset
	camera.global_position = camera.global_position.lerp(desired, minf(1.0, delta * 4.0))
	camera.look_at(pivot)
	if world != null:
		world.update_viewer_distance(player.position)
		var obj := _resolve_active_objective()
		var obj_pos: Vector3 = obj.get("pos", Vector3.ZERO)
		world.set_wayfinder_target(obj_pos, bool(obj.get("show_pin", false)))
		var cam_fwd2 := -camera.global_transform.basis.z
		cam_fwd2.y = 0.0
		if cam_fwd2.length_squared() < 0.001:
			cam_fwd2 = Vector3.FORWARD
		cam_fwd2 = cam_fwd2.normalized()
		var heading_deg := rad_to_deg(atan2(cam_fwd2.x, -cam_fwd2.z))
		var to_obj := obj_pos - player.position
		to_obj.y = 0.0
		var dist_m := to_obj.length()
		var rel_angle := 0.0
		if dist_m > 0.5:
			var dir_n := to_obj / dist_m
			rel_angle = atan2(cam_fwd2.cross(dir_n).y, cam_fwd2.dot(dir_n))
		ui.set_wayfinder(heading_deg, str(obj.get("name", region)), dist_m, rel_angle, bool(obj.get("show_dist", true)))
	var nearest: Dictionary = world.nearest(player.position)
	if not ui.is_open():
		ui.show_context("E · %s     |     F3 FIELD BOOK · F5 SAVE · F9 LOAD" % str(nearest.get("title","Interact")) if not nearest.is_empty() else "WASD move · Right-Drag look · E interact · F3 field book · F5 save · F9 load")

func _unhandled_input(event: InputEvent) -> void:
	if ui != null and not ui.is_open() and not ui.is_modal_open():
		if event is InputEventMouseButton:
			if event.button_index == MOUSE_BUTTON_RIGHT:
				_cam_dragging = event.pressed
			elif event.pressed and event.button_index == MOUSE_BUTTON_WHEEL_UP:
				_cam_dist = maxf(6.5, _cam_dist - 1.0)
			elif event.pressed and event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
				_cam_dist = minf(22.0, _cam_dist + 1.0)
		elif event is InputEventMouseMotion and _cam_dragging:
			_cam_yaw -= event.relative.x * 0.006
			_cam_pitch = clampf(_cam_pitch + event.relative.y * 0.005, 0.14, 0.95)
	if not (event is InputEventKey): return
	var key_event: InputEventKey = event
	if not key_event.pressed or key_event.echo: return
	if ui != null and ui.is_modal_open():
		if key_event.keycode == KEY_ESCAPE:
			ui.modal.hide()
			get_viewport().set_input_as_handled()
		return
	var focus_owner: Control = get_viewport().gui_get_focus_owner() if get_viewport() != null else null
	var editing_text: bool = focus_owner is LineEdit or focus_owner is TextEdit
	match key_event.keycode:
		KEY_F3:
			ui.set_visible_tablet(not ui.is_open())
			_refresh()
			get_viewport().set_input_as_handled()
		KEY_TAB:
			if not editing_text:
				ui.set_visible_tablet(not ui.is_open())
				_refresh()
				get_viewport().set_input_as_handled()
		KEY_ESCAPE:
			if ui.is_open():
				ui.set_visible_tablet(false)
				get_viewport().set_input_as_handled()
		KEY_E:
			if not ui.is_open():
				_interact()
				get_viewport().set_input_as_handled()
		KEY_F5:
			_save_progress()
			get_viewport().set_input_as_handled()
		KEY_F9:
			_load_progress(true)
			get_viewport().set_input_as_handled()

func _interact() -> void:
	var site: Dictionary = world.nearest(player.position)
	if site.is_empty():
		_set_status("Nothing nearby. Follow a glowing marker or use the Field Book's guide button.")
		return
	var id_value: String = str(site["id"])
	match str(site["kind"]):
		"quest":
			active_challenge = ""
			selected_quest = id_value
			if service.completed.has(id_value):
				_set_status("RESTORED · " + str(service.quests[id_value]["persistent_world_change"]))
			elif not service.is_available(id_value):
				_set_status("The instrument is locked. Finish the previous expedition to open this chapter.")
			elif service.stage_name(id_value) == "observe":
				var result: Dictionary = service.engine_event(id_value)
				if result.get("status") == "advanced":
					_set_status("OBSERVATION RECORDED · Now explain your prediction in the Field Book. F3.")
					_tone("click")
					_save_progress(true)
			else:
				_set_status("SITE READ · Stage: %s. The Field Book (F3) has your next action." % service.stage_name(id_value))
			_refresh()
		"deploy":
			selected_quest = id_value
			active_challenge = ""
			if service.stage_name(id_value) == "deploy":
				var result: Dictionary = service.engine_event(id_value)
				if result.get("status") == "completed": _save_progress(true)
			else:
				_set_status("DEPLOYMENT STATION · You need a successful calibrated bench test first.")
			_refresh()
		"npc": _meet_npc(id_value)
		"secret": _find_secret(id_value)
		"ambient": _play_encounter(id_value)
		"challenge": _open_challenge(id_value)

func _meet_npc(id_value: String) -> void:
	for item in CATALOG.read_table("npcs").get("npcs",[]):
		if item.get("id", "") != id_value: continue
		var lines: Dictionary = item["dialogue"]
		var line: String = str(lines.get("greeting",""))
		var helped: bool = false
		for mission in service.quests.values():
			if mission["npc_id"] == id_value and service.completed.has(str(mission["id"])):
				helped = true
				break
		if helped:
			line = str(lines.get("completion",line))
		elif service.completed.size() > 0:
			line = str(lines.get("subtle_hint",line))
		_set_status("%s: %s" % [item["name"],line])
		return

func _find_secret(id_value: String) -> void:
	if not service.discover_secret(id_value):
		_set_status("Already documented in your Almanac. Every secret is optional.")
		return
	for secret in CATALOG.read_table("secrets").get("secrets",[]):
		if secret.get("id", "") != id_value: continue
		_set_status("SECRET · %s! %s" % [str(secret["name"]),str(secret["line"] if service.humor_on else secret["discovery"])])
		break
	world.build_region(region,service.completed,service.secrets)
	_update_preview()
	_save_progress(true)
	_refresh()

func _play_encounter(id_value: String) -> void:
	for event in CATALOG.read_table("ambient_encounters").get("encounters",[]):
		if event.get("id", "") != id_value: continue
		if service.claim_encounter(id_value,int(event["repeat_cooldown_game_days"])):
			_set_status("FIELD ENCOUNTER · %s. %s" % [str(event["name"]),str(event["playful_response"] if service.humor_on else event["observation_goal"])])
			_save_progress(true)
		else:
			_set_status("This field encounter can be observed again after its natural cooldown.")
		return

func _open_challenge(challenge_id: String) -> void:
	active_challenge = challenge_id
	var association: Dictionary = {
		"almanac.challenge.valley_bridge_lab":"almanac.quest.001",
		"almanac.challenge.gentle_delivery":"almanac.quest.003",
		"almanac.challenge.sky_kite_cup":"almanac.quest.010",
		"almanac.challenge.sky_lift_efficiency":"almanac.quest.007",
		"almanac.challenge.copper_clock_trial":"almanac.quest.013",
		"almanac.challenge.copper_sorting":"almanac.quest.005",
		"almanac.challenge.crystal_echo_map":"almanac.quest.019",
		"almanac.challenge.crystal_gravity_cart":"almanac.quest.020",
		"almanac.challenge.verdant_water_share":"almanac.quest.027",
		"almanac.challenge.verdant_bee_route":"almanac.quest.026",
		"almanac.challenge.ember_slow_race":"almanac.quest.036",
		"almanac.challenge.ember_storm_warning":"almanac.quest.032"
	}
	selected_quest = str(association.get(challenge_id,"almanac.quest.001"))
	_refresh()
	ui.set_visible_tablet(true)
	_set_status("MAKER GAME · Optional, replayable, private personal best. No currency farming.")

func _travel(target: String) -> void:
	if not WORLD.REGION_NAMES.has(target): return
	active_challenge = ""
	if target != region: service.advance_world_day()
	region = target
	service.last_region = target
	_apply_region_atmosphere(region)
	world.build_region(region,service.completed,service.secrets)
	player.position = Vector3(0,0,6)
	_snap_camera()
	selected_quest = ""
	for quest_id in service.quests:
		if service.quests[quest_id]["region"] == region and service.is_available(quest_id):
			selected_quest = str(quest_id)
			break
	if selected_quest.is_empty():
		for quest_id in service.quests:
			if service.quests[quest_id]["region"] == region:
				selected_quest = str(quest_id)
				break
	_set_status("TRAVELED TO %s · New sights, independent observations, and a new Almanac page." % region.to_upper())
	_update_preview()
	_save_progress(true)
	_refresh()

func _choose_quest(quest_id: String) -> void:
	if not service.quests.has(quest_id): return
	selected_quest = quest_id
	active_challenge = ""
	_refresh()

func _guide_to_site() -> void:
	if not service.is_available(selected_quest):
		_set_status("You can inspect this site after meeting the preceding quest requirements.")
		return
	var deploy: bool = service.stage_name(selected_quest) == "deploy"
	var loc: Vector3 = world.station_position(selected_quest,deploy)
	player.position = loc + Vector3(4.2,0,0)
	ui.set_visible_tablet(false)
	_set_status("GUIDANCE COMPLETE · Walk the final steps and press E. The world interaction is still yours.")

func _predict(text_value: String) -> void:
	var result: Dictionary = service.save_prediction(selected_quest,text_value)
	if result.get("status") == "advanced":
		_set_status("HYPOTHESIS RECORDED · Test the proposed machine, compare evidence, then deploy it in the world.")
		_tone("click")
		_save_progress(true)
	else:
		_set_status("Please write at least 12 characters about what you expect and why.")
	_refresh()

func _trial(first: String, second: String, setting: int) -> void:
	if first == second:
		_set_status("The maker lab needs two different parts before a test can begin.")
		return
	var profile: Dictionary = profiles.get(selected_quest,{})
	if profile.is_empty():
		_set_status("The field lab has no calibration profile for this chapter.")
		return
	service.first_part = first
	service.second_part = second
	service.control_setting = setting
	var result: Dictionary = world.run_contraption_trial(profile,first,second,float(setting),service.repaired_parts,service.tested_parts) if world != null else EXPERIMENT.evaluate(profile,first,second,float(setting))
	if not result.get("valid",false):
		_set_status(str(result.get("reason","Invalid machine.")))
		return
	var achievement: Dictionary = {}
	if not active_challenge.is_empty():
		var game: Dictionary = {}
		for item in CATALOG.read_table("replay_challenges").get("challenges",[]):
			if item["id"] == active_challenge:
				game = item
				break
		if not game.is_empty():
			var passed_trial: bool = bool(result.get("passed",false))
			if passed_trial:
				service.register_kit(selected_quest,str(result.get("kit","")))
			# Normalize to a clearly fictional game score in the challenge's published units.
			# Both lower_is_better and higher_is_better scale monotonically with result["value"].
			var score: float = float(result["value"])/maxf(0.001,float(result["target"])) * 50.0
			score = snappedf(clampf(score,0,100000),0.01)
			if passed_trial:
				var improved: bool = service.submit_challenge(active_challenge,score,str(game["score_goal"]))
				_set_status("MAKER GAME · %s: %.2f %s. %s" % [str(game["title"]),score,str(game["unit"]),"NEW PERSONAL BEST!" if improved else "Try changing one variable."])
				ui.set_lab_result("CHALLENGE MODEL SCORE · %.2f %s\n%s" % [score,str(game["unit"]),str(result["explanation"])])
				_tone("success")
			else:
				_set_status("MAKER GAME · %s: %.2f %s (calibration threshold not met yet). Adjust parts or tuning." % [str(game["title"]),score,str(game["unit"])])
				ui.set_lab_result("CHALLENGE ATTEMPT · %.2f %s (not recorded as best)\n%s" % [score,str(game["unit"]),str(result["explanation"])])
				_tone("failure")
			_save_progress(true)
		return
	achievement = service.record_test(selected_quest,result,first,second)
	var measurement: String = "%.3f %s (target %.3f %s)" % [float(result["value"]),str(result["unit"]),float(result["target"]),str(result["unit"])]
	if achievement.get("status") == "advanced":
		_set_status("TEST PASSED · %s. Deliver the invention at the separate world deployment marker. E." % measurement)
		_tone("success")
		_save_progress(true)
	else:
		_set_status("EXPERIMENT RECORDED · %s. That is useful evidence! Adjust one variable and retest." % measurement)
		_tone("failure")
		_save_progress(true)
	ui.set_lab_result("RESULT · %s\n%s" % [measurement,str(result["explanation"])])
	_refresh()

func _remember_lab() -> void:
	if ui == null or service == null: return
	service.control_setting = int(ui.tuning.value)

func _update_preview() -> void:
	if ui == null or world == null or ui.parts.is_empty(): return
	var a: int = ui.part_first.selected
	var b: int = ui.part_second.selected
	if a < 0 or b < 0 or a >= ui.parts.size() or b >= ui.parts.size(): return
	var proposed_a: String = str(ui.parts[a]["id"])
	var proposed_b: String = str(ui.parts[b]["id"])
	if proposed_a == proposed_b:
		_set_status("Choose two different equipment parts.")
		return
	service.first_part = proposed_a
	service.second_part = proposed_b
	world.show_kit_preview(service.first_part,service.second_part,service.repaired_parts,service.tested_parts)

func _repair_used_part() -> void:
	if service == null or ui == null: return
	var target_part: String = ""
	if service.tested_parts.has(service.first_part) and not service.repaired_parts.has(service.first_part):
		target_part = service.first_part
	elif service.tested_parts.has(service.second_part) and not service.repaired_parts.has(service.second_part):
		target_part = service.second_part
	elif service.tested_parts.has(service.first_part):
		target_part = service.first_part
	elif service.tested_parts.has(service.second_part):
		target_part = service.second_part
	if target_part.is_empty():
		_set_status("Run a 3D rig test first so a used part can be inspected and repaired.")
		return
	service.repair_used_part(target_part)
	_update_preview()
	_tone("click")
	_set_status("PART REPAIRED · %s salvaged and recalibrated! Retest it on the 3D rig instead of replacing it." % target_part)
	_save_progress(true)
	_refresh()

func _export_blueprint() -> void:
	_update_preview()
	service.check_blueprint_improvement(service.first_part,service.second_part,int(ui.tuning.value))
	var code: String = BLUEPRINT.export_code(service.first_part,service.second_part,int(ui.tuning.value))
	ui.set_relay_code(code)
	_set_status("OFFLINE BLUEPRINT · Copy this code to share a safe machine recipe with a family member.")

func _import_blueprint(code: String) -> void:
	var parts_index: Dictionary = {}
	for row in ui.parts: parts_index[str(row["id"])] = true
	var result: Dictionary = BLUEPRINT.parse_code(code,parts_index)
	if not result.get("valid",false):
		_set_status("BLUEPRINT REFUSED · This code is invalid, oversized or uses unknown parts.")
		return
	ui.reset_part_selection(result["first"],result["second"],result["setting"])
	service.record_blueprint_import(result["first"],result["second"],result["setting"])
	_update_preview()
	_set_status("BLUEPRINT IMPORTED · Adjust and test or export an improved setup to compare designs!")
	_save_progress(true)

func _set_humor(enabled: bool) -> void:
	service.humor_on = enabled
	if not enabled: service._earn_tag("player_requested_quiet_humor")
	_set_status("Humor %s. Story and all science gameplay remain available." % ("on" if enabled else "off"))
	_save_progress(true)

func _set_museum(enabled: bool) -> void:
	service.museum_opt_in = enabled
	_set_status("Museum of Glorious Mistakes %s. Experiments still remain in your private journal." % ("enabled" if enabled else "disabled"))
	_save_progress(true)

func _completed_quest(id_value: String, _award: int) -> void:
	service._earn_tag("almanac.world."+id_value.right(3))
	if not sound_enabled: service._earn_tag("accessible_visual_route_completed")
	_set_status("QUEST COMPLETE · %s · +%d guild favor · %s" % [
		str(service.quests[id_value]["title"]),int(service.quests[id_value]["rewards"]["guild_reputation"]),
		str(service.quests[id_value]["persistent_world_change"])])
	world.build_region(region,service.completed,service.secrets)
	_update_preview()
	_tone("success")
	var reveals: Dictionary = {
		"almanac.quest.004":"THE COMPASS WAKES\nThe lighthouse turns toward a new horizon. Far above the valley, skyward routes flicker into view. The Almanac's first error was a warning, not a prophecy.",
		"almanac.quest.010":"THE ORCHARD BREATHES\nThe hanging trees sway more gently. A hidden sky observatory unfurls its copper petals; engineers everywhere realize a measurement can be questioned.",
		"almanac.quest.016":"THE CLOCKS AGREE\nA thousand little bells strike together at last, and an entire workshop city resumes its evening shift.",
		"almanac.quest.022":"THE CAVERN ANSWERS\nReflections trace a forgotten calibration laboratory. The echo was never a monster—only an instrument telling the truth badly.",
		"almanac.quest.028":"THE GREEN CIRCUIT GROWS\nA once-overgrown water network opens, and the forest starts sharing resources rather than competing for them.",
		"almanac.quest.034":"THE LAST IMPOSSIBLE PAGE\nThe Almanac Engine was trained on faulty observations. Its predictions were confident, and wrong. Your final invention doesn't claim perfection: it shows an uncertainty range and invites the next experiment."
	}
	if reveals.has(id_value): ui.show_modal("CHAPTER REVEAL · THE IMPOSSIBLE ALMANAC",str(reveals[id_value]))
	_refresh()

func _refresh() -> void:
	if ui != null: ui.refresh(service,region,selected_quest,profiles,active_challenge)

func _save_progress(silent: bool = false) -> void:
	service.last_region = region
	var saved: bool = SAVE.write_atomic(service.export_state())
	if not silent:
		_set_status("ALMANAC SAVED · Separate private progress + backup." if saved else "Unable to save Almanac progress. Previous save remains unchanged.")

func _load_progress(rebuild: bool) -> void:
	var available: Dictionary = SAVE.read_best()
	if not bool(available.get("ok",false)):
		if rebuild: _set_status("No valid Almanac progress or backup found; nothing changed.")
		return
	if not service.import_state(available.get("data",{})):
		if rebuild: _set_status("Saved Almanac data rejected; live progress preserved.")
		return
	region = service.last_region
	sound_enabled = service.sound_enabled
	if rebuild:
		active_challenge = ""
		selected_quest = ""
		for quest_id in service.quests:
			if service.quests[quest_id]["region"] == region:
				selected_quest = str(quest_id)
				break
		world.build_region(region,service.completed,service.secrets)
		_apply_region_atmosphere(region)
		player.position = Vector3(0,0,6)
		_snap_camera()
		ui.reset_part_selection(service.first_part,service.second_part,service.control_setting)
		_update_preview()
		_refresh()
		_set_status("ALMANAC RESTORED · %s" % ("Recovered backup." if available.get("source") == "backup" else "Local progress loaded."))

func _set_sound(enabled: bool) -> void:
	sound_enabled = enabled
	service.sound_enabled = enabled
	_set_status("Sound cues %s. All interactive feedback has readable text." % ("on" if enabled else "off"))
	_save_progress(true)

func _library(kind: String) -> void:
	var content: String = ""
	var title_value: String = "FIELD JOURNAL"
	match kind:
		"journal":
			title_value = "LAB JOURNAL · MACHINE MEMORY"
			content = "Your last experiments are kept only in your local save. Change one variable at a time.\n\n"
			var count: int = 0
			for i in range(service.trial_log.size()-1,-1,-1):
				var row: Dictionary = service.trial_log[i]
				content += "%s | %s | %.3f %s | kit %s / setting %d | %s\n" % [
					str(row["quest_id"]),str(row["metric"]),float(row["value"]),str(row["unit"]),
					str(row["kit"]),int(row["setting"]),"PASSED" if row["passed"] else "REVISION NEEDED"]
				count += 1
				if count >= 16: break
		"museum":
			title_value = "MUSEUM OF GLORIOUS MISTAKES"
			if not service.museum_opt_in:
				content = "Your mistakes are private. Opt into the Museum checkbox to display them here. Nothing is shared online."
			else:
				service.display_museum()
				content = "Failure is information wearing a funny hat.\n\n"
				var count: int = 0
				for i in range(service.trial_log.size()-1,-1,-1):
					var row: Dictionary = service.trial_log[i]
					if row["passed"]: continue
					content += "%s: %.3f %s · An inventor learns something new!\n" % [str(row["quest_id"]),float(row["value"]),str(row["unit"])]
					count += 1
					if count >= 16: break
				if count == 0: content += "No failed experiments yet. The museum proudly awaits its first exhibit."
		"secrets":
			title_value = "SECRET DISCOVERIES"
			content = "%d / 36 discovered. None are required to finish the adventure.\n\n" % service.secrets.size()
			for item in CATALOG.read_table("secrets").get("secrets",[]):
				if service.secrets.has(str(item["id"])):
					content += "★ %s · %s\n" % [str(item["name"]),str(item["discovery"])]
		"honors":
			title_value = "MAKER HONORS (%d / 18)" % service.honors.size()
			content = "Private personal milestones earned only through actual verified actions.\n\n"
			for item in CATALOG.read_table("honors").get("honors",[]):
				var hid: String = str(item["id"])
				var mark: String = "★ EARNED" if service.honors.has(hid) else "○ LOCKED"
				content += "%s · %s\n   %s\n\n" % [mark,str(item["title"]),str(item["earned_by"])]
		"mentor":
			title_value = "ORBIT · INVENTOR'S COLLEAGUE (OFFLINE)"
			var question: String = "What observation would disprove your prediction?"
			if service.quests.has(selected_quest):
				question = "Your current engineering concept is: %s.\n\nWhat could you hold constant in a second trial?\nWhat trade-off might your chosen parts introduce?\nCan you think of a repair rather than a replacement?" % str(service.quests[selected_quest]["learning_goal"])
			content = "No network or generative model is used in this adventure. ORBIT is a guided inquiry colleague, not an answer machine.\n\n" + question
	if content.is_empty(): content = "No entries yet. The best discoveries start with a question."
	ui.show_modal(title_value,content)

func _return_to_genesis() -> void:
	if not ResourceLoader.exists("res://scenes/Main.tscn"):
		_set_status("This is the standalone demo. Install into WonderForge Genesis to return to its main scene.")
		return
	_save_progress(true)
	Engine.set_meta("wf_resume_from_almanac", true)
	get_tree().change_scene_to_file("res://scenes/Main.tscn")

func _set_status(text_value: String) -> void:
	last_status = text_value
	if ui != null: ui.show_message(text_value)

func _tone(name: String) -> void:
	if not sound_enabled or audio_player == null: return
	if DisplayServer.get_name().to_lower().contains("headless"): return
	var path: String = "res://expansions/impossible_almanac/audio/" + name + ".wav"
	if ResourceLoader.exists(path):
		audio_player.stream = load(path)
		audio_player.volume_db = -9.0
		audio_player.play()
