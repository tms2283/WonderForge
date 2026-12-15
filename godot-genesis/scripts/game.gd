extends Node3D

# WonderForge: Genesis — procedural EXPLORABLE GAME-SYSTEM VERTICAL SLICE.
# No claim of professional final art, advanced construction physics or Pi certification.

const SAVE_PATH := "user://genesis_save_v1.json"
const PLAYER_SCRIPT := preload("res://scripts/player.gd")
const CAMERA_SCRIPT := preload("res://scripts/camera_rig.gd")
const WORLD_SCRIPT := preload("res://scripts/world_gen.gd")
const BUILDER_SCRIPT := preload("res://scripts/world_builder.gd")
const VEHICLE_SCRIPT := preload("res://scripts/vehicle.gd")
const HUD_SCRIPT := preload("res://scripts/hud.gd")
const QUALITY_SCRIPT := preload("res://scripts/quality_profiles.gd")
const GARAGE_SCRIPT := preload("res://scripts/rover_garage.gd")
const TRIAL_SCRIPT := preload("res://scripts/trial_course.gd")
const JOURNAL_SCRIPT := preload("res://scripts/engineering_journal.gd")
const BLUEPRINT_SCRIPT := preload("res://scripts/rover_blueprint.gd")
const SAVE_GUARD := preload("res://scripts/save_guard.gd")
const INPUT_SCRIPT := preload("res://scripts/input_actions.gd")
const MENTOR_SCRIPT := preload("res://scripts/orbit_mentor.gd")
const AUDIO_SCRIPT := preload("res://scripts/audio_director.gd")
const DIALOGUE_SCRIPT := preload("res://scripts/dialogue_modal.gd")
const QUEST_SCRIPT := preload("res://scripts/quest_director.gd")
const CAMPAIGN_SCRIPT := preload("res://scripts/campaign_registry.gd")
const BLUEPRINTS_SCRIPT := preload("res://scripts/invention_blueprints.gd")
const CONTRAPTIONS_SCRIPT := preload("res://scripts/world_contraptions.gd")
const CODEX_SCRIPT := preload("res://scripts/codex_modal.gd")
const ALMANAC_SCENE_PATH := "res://expansions/impossible_almanac/scenes/AlmanacMain.tscn"
const ALMANAC_SAVE_PATH := "user://impossible_almanac_save.json"

var player: GenesisPlayer
var follow: GenesisCamera
var landscape: GenesisLandscape
var builder: GenesisWorldBuilder
var rover: GenesisRover
var hud: GenesisHUD
const DEFAULT_RESOURCES := {"timber":22, "stone":16, "alloy":18, "copper":18, "rubber":12, "glass":12, "cloth":8, "energy":4}
var visited: Dictionary = {}
var resources: Dictionary = DEFAULT_RESOURCES.duplicate()
var active_mission: int = 0
var story_flags: Dictionary = {
	"workshop": false,
	"beacon": false,
	"constructed": false,
	"rover": false,
	"met_orrin": false,
	"met_maeve": false,
	"kit_granted": false,
	"bridge_repaired": false,
	"bridge_load_passed": false,
	"ford_detour_crossed": false,
	"windward_unlocked": false,
}
var ambient_clock: float = 0.0
var toast_timeout: float = 0.0
var quality_name: String = "creator"
var quality_settings: Dictionary = {}
var garage: GenesisRoverGarage
var proving_grounds: GenesisTrialCourse
var engineering_journal: GenesisEngineeringJournal
var last_trial: Dictionary = {}
var last_hypothesis: String = ""
var mentor: GenesisOrbitMentor
var audio: GenesisAudioDirector
var dialogue: GenesisDialogueModal
var quest: GenesisQuestDirector
var contraptions: Node3D
var codex: CanvasLayer
var field_scanner_active: bool = false
var _almanac_summary_cache: String = ""
var trial_notice_s: float = 0.0
var _was_wading: bool = false
var _recharge_notified: bool = false
var _wayfinder_marker: Node3D
var _wayfinder_diamond: MeshInstance3D
var _wayfinder_clock: float = 0.0

func _ready() -> void:
	INPUT_SCRIPT.install()
	quality_name = QUALITY_SCRIPT.resolve_requested()
	quality_settings = QUALITY_SCRIPT.get_settings(quality_name)
	Engine.max_fps = int(quality_settings["fps_cap"])
	if get_viewport() != null:
		get_viewport().scaling_3d_scale = clampf(float(quality_settings.get("resolution_scale", 1.0)), 0.5, 1.0)
	_create_lighting()
	landscape = WORLD_SCRIPT.new()
	landscape.terrain_segments = int(quality_settings["terrain_segments"])
	landscape.tree_instances = int(quality_settings["tree_instances"])
	landscape.grass_instances = int(quality_settings.get("grass_instances", 520))
	landscape.art_profile = quality_name
	landscape.name = "FoundersValley"
	add_child(landscape)
	contraptions = CONTRAPTIONS_SCRIPT.new()
	contraptions.setup(landscape, quality_name)
	add_child(contraptions)
	player = PLAYER_SCRIPT.new()
	player.position = Vector3(1.5, landscape.height_at(1.5, 16.5) + 0.02, 16.5)
	add_child(player)
	follow = CAMERA_SCRIPT.new()
	follow.name = "FollowCameraRig"
	add_child(follow)
	follow.target = player
	follow.camera.far = float(quality_settings["camera_far"])
	player.camera_node = follow.camera
	builder = BUILDER_SCRIPT.new()
	builder.name = "CreationWorkbench"
	builder.quality_profile = quality_name
	add_child(builder)
	builder.camera = follow.camera
	builder.exclude_rids = [player.get_rid()]
	builder.part_placed.connect(_on_part_placed)
	rover = VEHICLE_SCRIPT.new()
	rover.position = Vector3(14, landscape.height_at(14,9) + 0.45, 9)
	rover.rotation.y = 0.1
	add_child(rover)
	hud = HUD_SCRIPT.new()
	add_child(hud)
	hud.hotbar_part_selected.connect(_on_hotbar_part_selected)
	hud.journal_closed.connect(_on_journal_closed)
	hud.help_toggled.connect(_on_help_toggled)
	hud.catalog_prev_requested.connect(func() -> void:
		if builder.active and not builder.simulating:
			builder.choose_catalog(-1)
			_update_hud()
	)
	hud.catalog_next_requested.connect(func() -> void:
		if builder.active and not builder.simulating:
			builder.choose_catalog(1)
			_update_hud()
	)
	hud.catalog_category_requested.connect(func() -> void:
		if builder.active and not builder.simulating:
			builder.cycle_category(1)
			_update_hud()
	)
	hud.simulation_toggle_requested.connect(_toggle_machine_simulation)
	hud.blueprint_guide_requested.connect(_toggle_blueprint_guide)
	hud.codex_requested.connect(_toggle_codex)
	hud.sim_drive_requested.connect(func(dir_sign: float) -> void:
		if builder != null and builder.simulating:
			builder.set_simulation_drive(dir_sign)
			var mode_txt := "FORWARD" if dir_sign > 0.1 else ("REVERSE" if dir_sign < -0.1 else "STOPPED")
			hud.notice("SIMULATION MOTORS · %s" % mode_txt)
	)
	engineering_journal = JOURNAL_SCRIPT.new()
	engineering_journal.load_records()
	last_trial = engineering_journal.latest()
	proving_grounds = TRIAL_SCRIPT.new()
	proving_grounds.terrain = landscape
	add_child(proving_grounds)
	proving_grounds.gate_cleared.connect(_on_gate_cleared)
	proving_grounds.run_completed.connect(_on_trial_completed)
	proving_grounds.run_failed.connect(_on_trial_failed)
	garage = GARAGE_SCRIPT.new()
	add_child(garage)
	garage.build_applied.connect(_on_garage_applied)
	garage.trial_requested.connect(_on_garage_trial)
	garage.garage_closed.connect(_on_garage_closed)
	mentor = MENTOR_SCRIPT.new()
	add_child(mentor)
	mentor.mentor_closed.connect(_on_mentor_closed)
	audio = AUDIO_SCRIPT.new()
	add_child(audio)
	audio.caption_emitted.connect(hud.show_audio_caption)
	dialogue = DIALOGUE_SCRIPT.new()
	add_child(dialogue)
	dialogue.choice_selected.connect(_on_dialogue_choice)
	dialogue.dialogue_closed.connect(_on_dialogue_closed)
	quest = QUEST_SCRIPT.new()
	add_child(quest)
	quest.bind(landscape, builder, engineering_journal, audio, story_flags, resources, visited, contraptions)
	quest.spawn_npcs(landscape, player)
	quest.dialogue_requested.connect(_on_quest_dialogue_requested)
	quest.quest_state_changed.connect(_on_campaign_progress_changed)
	quest.world_notice.connect(hud.notice)
	codex = CODEX_SCRIPT.new()
	add_child(codex)
	codex.codex_closed.connect(_on_codex_closed)
	codex.blueprint_selected.connect(_on_codex_blueprint_selected)
	_build_wayfinder_marker()
	_refresh_almanac_summary()
	_sync_campaign_unlocks()
	_update_hud()
	_sync_modal_locks()
	if Engine.has_meta("wf_resume_from_almanac"):
		Engine.remove_meta("wf_resume_from_almanac")
		if FileAccess.file_exists(SAVE_PATH) or FileAccess.file_exists(SAVE_PATH + ".bak"):
			_load_game()
			if hud != null and hud.splash != null and hud.splash.visible:
				hud.toggle_help()
			hud.notice("RETURNED FROM ALMANAC · Genesis state resumed (F9 restores save anytime).")

func _create_lighting() -> void:
	var is_explorer := quality_name == "explorer"
	var sun := DirectionalLight3D.new()
	sun.name = "HighAltitudeGoldenSun"
	# 22 deg golden-hour elevation from North-West vista sky (-X, +Y, -Z)
	sun.rotation_degrees = Vector3(-22.0, -124.0, 0.0)
	sun.light_color = Color("ffe1b0")
	sun.light_energy = 1.08 if is_explorer else 1.24
	sun.shadow_enabled = bool(quality_settings["sun_shadows"])
	sun.directional_shadow_max_distance = float(quality_settings["shadow_distance"])
	sun.shadow_bias = 0.04
	sun.shadow_normal_bias = 1.4
	sun.directional_shadow_blend_splits = not is_explorer
	add_child(sun)

	if not is_explorer:
		var sky_fill := DirectionalLight3D.new()
		sky_fill.name = "SkyCoolFill"
		sky_fill.rotation_degrees = Vector3(-38.0, 56.0, 0.0)
		sky_fill.light_color = Color("8cc2d4")
		sky_fill.light_energy = 0.34
		sky_fill.shadow_enabled = false
		add_child(sky_fill)

	var sky := Sky.new()
	if is_explorer:
		var sky_mat := ProceduralSkyMaterial.new()
		sky_mat.sky_top_color = Color("235275")
		sky_mat.sky_horizon_color = Color("f0ca8c")
		sky_mat.sky_curve = 0.12
		sky_mat.ground_bottom_color = Color("192c3b")
		sky_mat.ground_horizon_color = Color("b7cbbd")
		sky_mat.sun_angle_max = 18.0
		sky_mat.sun_curve = 0.07
		sky.sky_material = sky_mat
	else:
		var sky_sh := Shader.new()
		sky_sh.code = """
shader_type sky;

float hash21(vec2 p) {
	p = fract(p * vec2(127.1, 311.7));
	p += dot(p, p + 34.5);
	return fract(p.x * p.y);
}
float vnoise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash21(i), hash21(i + vec2(1.0, 0.0)), f.x),
	           mix(hash21(i + vec2(0.0, 1.0)), hash21(i + vec2(1.0, 1.0)), f.x), f.y);
}
float fbm(vec2 p) {
	float v = 0.52 * vnoise(p);
	v += 0.28 * vnoise(p * 2.07 + vec2(4.3, 9.1));
	v += 0.14 * vnoise(p * 4.19 + vec2(1.7, 3.8));
	return v;
}

void sky() {
	vec3 dir = normalize(EYEDIR);
	float h = clamp(dir.y, 0.0, 1.0);
	vec3 zenith = vec3(0.11, 0.29, 0.45);
	vec3 mid_sky = vec3(0.32, 0.58, 0.68);
	vec3 horizon = vec3(0.95, 0.79, 0.54);
	vec3 ground_col = vec3(0.10, 0.17, 0.22);

	vec3 col = mix(horizon, mid_sky, pow(h, 0.42));
	col = mix(col, zenith, smoothstep(0.18, 0.85, h));

	// Golden-hour sun disc + atmospheric Mie halo
	vec3 sun_dir = normalize(LIGHT0_DIRECTION);
	float sun_dot = max(dot(dir, sun_dir), 0.0);
	col += vec3(1.0, 0.82, 0.52) * pow(sun_dot, 10.0) * 0.42;
	col += vec3(1.0, 0.94, 0.80) * smoothstep(0.9965, 0.9992, sun_dot) * 1.65;

	// Soft drifting cumulus cloud layers
	if (dir.y > 0.03) {
		vec2 cuv = dir.xz / (dir.y + 0.16) * 0.95 + vec2(TIME * 0.008, TIME * 0.003);
		float cl = fbm(cuv);
		float cloud_mask = smoothstep(0.46, 0.74, cl) * smoothstep(0.03, 0.24, dir.y);
		vec3 cloud_lit = mix(vec3(0.92, 0.95, 0.96), vec3(1.0, 0.88, 0.68), pow(sun_dot, 3.0) * 0.65);
		col = mix(col, cloud_lit, cloud_mask * 0.58);
	}

	if (dir.y < 0.0) {
		col = mix(horizon * 0.75, ground_col, smoothstep(0.0, -0.35, dir.y));
	}
	COLOR = col;
}
"""
		var sm := ShaderMaterial.new()
		sm.shader = sky_sh
		sky.sky_material = sm

	var world_env := WorldEnvironment.new()
	var environment := Environment.new()
	environment.background_mode = Environment.BG_SKY
	environment.sky = sky
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color("86b3bf")
	environment.ambient_light_energy = 0.46 if is_explorer else 0.36
	environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	environment.tonemap_exposure = 0.98
	environment.tonemap_white = 1.55
	environment.fog_enabled = true
	environment.fog_light_color = Color("b6d6d6")
	environment.fog_density = float(quality_settings["fog_density"])
	environment.fog_aerial_perspective = 0.35
	environment.fog_sky_affect = 0.14 if is_explorer else 0.18
	if not is_explorer:
		environment.glow_enabled = true
		environment.glow_intensity = 0.24
		environment.glow_bloom = 0.05
		environment.glow_hdr_threshold = 1.12
	if quality_name == "ultra":
		environment.ssao_enabled = true
		environment.ssao_radius = 1.15
		environment.ssao_intensity = 1.35
	world_env.environment = environment
	add_child(world_env)

func _unhandled_input(event: InputEvent) -> void:
	if garage != null and garage.active: return
	if dialogue != null and dialogue.active: return
	if codex != null and codex.active: return
	if mentor != null and mentor.active:
		if event is InputEventKey and event.pressed and event.keycode == KEY_F2:
			mentor.toggle()
		return
	if hud != null and hud.is_journal_open():
		if event is InputEventKey and event.pressed and not event.echo and (event.keycode == KEY_J or event.keycode == KEY_ESCAPE):
			hud.close_journal()
			get_viewport().set_input_as_handled()
		elif event is InputEventJoypadButton and event.pressed and (event.button_index == JOY_BUTTON_B or event.button_index == JOY_BUTTON_BACK):
			hud.close_journal()
			get_viewport().set_input_as_handled()
		return
	if hud != null and hud.splash != null and hud.splash.visible:
		if event is InputEventKey and event.pressed and not event.echo and (event.keycode == KEY_F1 or event.keycode == KEY_ESCAPE):
			hud.toggle_help()
			get_viewport().set_input_as_handled()
		elif event is InputEventJoypadButton and event.pressed and (event.button_index == JOY_BUTTON_START or event.button_index == JOY_BUTTON_B):
			hud.toggle_help()
			get_viewport().set_input_as_handled()
		return
	if event is InputEventKey and event.pressed and not event.echo:
		match event.keycode:
			KEY_F1: hud.toggle_help()
			KEY_F2: _open_mentor()
			KEY_F3:
				if get_viewport() != null:
					get_viewport().set_input_as_handled()
				_enter_almanac()
			KEY_F4: _toggle_field_scanner()
			KEY_F5: _save_game()
			KEY_F9: _load_game()
			KEY_M: _toggle_codex()
			KEY_J: _show_trial_journal()
			KEY_I:
				if builder.active: _show_assembly_scan()
			KEY_G: _open_garage()
			KEY_B:
				if not rover.driving:
					if builder.active and builder.simulating:
						builder.stop_simulation()
					builder.set_active(not builder.active)
					_update_hud()
			KEY_H:
				if builder.active and not builder.simulating:
					_toggle_blueprint_guide()
			KEY_ESCAPE:
				if builder.active:
					if builder.simulating:
						builder.stop_simulation()
					builder.set_active(false)
					_update_hud()
			KEY_P:
				if not rover.driving:
					_toggle_machine_simulation()
			KEY_E: _interact()
			KEY_Q:
				if builder.active and not builder.simulating: builder.rotate_ghost()
			KEY_T:
				if builder.active and not builder.simulating: builder.tilt_ghost()
			KEY_V:
				if builder.active and not builder.simulating:
					var snap_on := builder.toggle_snap()
					hud.notice("Socket Snap: %s" % ("ON" if snap_on else "FREE PLACEMENT"))
					_update_hud()
				elif not rover.driving:
					_toggle_field_scanner()
			KEY_C:
				if builder.active and not builder.simulating:
					builder.cycle_category(1)
					_update_hud()
			KEY_BRACKETLEFT:
				if builder.active and not builder.simulating:
					builder.choose_catalog(-1)
					_update_hud()
				elif builder.simulating:
					builder.set_simulation_drive(-1.0)
					hud.notice("SIMULATION MOTORS · REVERSE")
			KEY_BRACKETRIGHT, KEY_TAB:
				if builder.active and not builder.simulating:
					builder.choose_catalog(1)
					_update_hud()
				elif builder.simulating and event.keycode == KEY_BRACKETRIGHT:
					builder.set_simulation_drive(1.0)
					hud.notice("SIMULATION MOTORS · FORWARD")
				elif event.keycode == KEY_TAB and not builder.active and not rover.driving:
					_toggle_codex()
			KEY_0:
				if builder.simulating:
					builder.set_simulation_drive(0.0)
					hud.notice("SIMULATION MOTORS · STOPPED")
			KEY_Z:
				if builder.active and not builder.simulating:
					var last_kind: int = builder.undo_last()
					if last_kind >= 0:
						var refund := builder.last_undo_cost()
						var key := str(refund.get("resource", _cost_key(last_kind)))
						var amt := int(refund.get("cost", 1))
						resources[key] = int(resources.get(key, 0)) + amt
						_update_hud()
			KEY_X:
				if builder.active and not builder.simulating:
					var redo_kind: int = builder.next_redo_kind()
					var redo_cost := builder.next_redo_cost()
					if redo_kind >= 0 and _can_afford_cost(redo_cost) and builder.redo_last():
						_consume_cost(redo_cost)
						_update_hud()
			KEY_F:
				if rover != null and rover.driving:
					rover.set_force_overlay(not rover.force_overlay_enabled)
					hud.notice("FORCE VECTORS %s · Gold=CoM · Cyan=Suspension · Amber/Coral=Traction/Slip" % ("ON" if rover.force_overlay_enabled else "OFF"))
			KEY_R:
				if proving_grounds.active and rover.driving:
					var reset_start := proving_grounds.start_trial(rover.blueprint,last_hypothesis)
					var reset_dir := proving_grounds.start_direction()
					rover.reset_trial(reset_start, reset_dir)
					follow.target = rover
					follow.align_behind_direction(reset_dir - reset_start, true)
					hud.notice("TRIAL RESET · Same course, same design. Take another measurement.")
				elif rover != null and rover.driving:
					rover.recover_rollover()
					hud.notice("ROVER RIGHTED · Back on four wheels.")
			KEY_1, KEY_2, KEY_3, KEY_4, KEY_5, KEY_6:
				if builder.active and not builder.simulating:
					_select_hotbar_slot(event.keycode - KEY_1)
	if event is InputEventJoypadButton and event.pressed:
		match event.button_index:
			JOY_BUTTON_Y: _open_garage()
			JOY_BUTTON_X: _interact()
			JOY_BUTTON_B:
				if not rover.driving:
					if builder.active and builder.simulating:
						builder.stop_simulation()
					builder.set_active(not builder.active)
					_update_hud()
			JOY_BUTTON_RIGHT_SHOULDER:
				if builder.active and not builder.simulating: builder.choose(1); _update_hud()
			JOY_BUTTON_LEFT_SHOULDER:
				if builder.active and not builder.simulating: builder.choose(-1); _update_hud()
			JOY_BUTTON_A:
				if builder.active and not builder.simulating and not hud.splash.visible:
					_try_place_part()
			JOY_BUTTON_START: hud.toggle_help()
			JOY_BUTTON_BACK: _show_trial_journal()
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT and builder.active and not builder.simulating and not hud.splash.visible:
		_try_place_part()

func _build_wayfinder_marker() -> void:
	_wayfinder_marker = Node3D.new()
	_wayfinder_marker.name = "ObjectiveWayfinder"
	add_child(_wayfinder_marker)

	var diamond := CylinderMesh.new()
	diamond.top_radius = 0.0
	diamond.bottom_radius = 0.28
	diamond.height = 0.42
	diamond.radial_segments = 4
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color("ffd57e")
	mat.emission_enabled = true
	mat.emission = Color("ffd57e")
	mat.emission_energy_multiplier = 1.45
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED

	_wayfinder_diamond = MeshInstance3D.new()
	_wayfinder_diamond.mesh = diamond
	_wayfinder_diamond.material_override = mat
	_wayfinder_marker.add_child(_wayfinder_diamond)

	var bot := MeshInstance3D.new()
	bot.mesh = diamond
	bot.rotation.x = PI
	bot.position.y = -0.42
	bot.material_override = mat
	_wayfinder_diamond.add_child(bot)

func _resolve_active_objective() -> Dictionary:
	var done := CAMPAIGN_SCRIPT.completed_map(story_flags, visited)
	if proving_grounds != null and proving_grounds.active:
		var g_idx := mini(proving_grounds.next_gate, TRIAL_SCRIPT.GATE_COORDS.size() - 1)
		var g_xz: Vector2 = TRIAL_SCRIPT.GATE_COORDS[g_idx]
		var gy := landscape.height_at(g_xz.x, g_xz.y) if landscape != null else 0.0
		return {"name": "Proving Grounds Gate %d / %d" % [g_idx + 1, TRIAL_SCRIPT.GATE_COORDS.size()], "pos": Vector3(g_xz.x, gy + 3.0, g_xz.y), "show_pin": false}
	if not bool(story_flags.get("met_orrin", false)) and not bool(story_flags.get("workshop", false)) and quest != null and quest.orrin_npc != null:
		return {"name": "Talk to Orrin (Workshop)", "pos": quest.orrin_npc.global_position + Vector3(0, 2.55, 0), "show_pin": true}
	if not bool(story_flags.get("workshop", false)) and landscape != null and not landscape.landmarks.is_empty():
		var ws: Vector3 = landscape.landmarks[0]["position"]
		return {"name": "Workshop Crystal Beacon", "pos": ws + Vector3(0, 2.5, 0), "show_pin": true}
	if not bool(done.get("m1_workshop_bench", false)):
		var build_spot := Vector3(-1.5, (landscape.height_at(-1.5, 16.0) if landscape != null else 0.0) + 1.8, 16.0)
		return {"name": "M1: Workshop Pad [B/P] or 3 Beams", "pos": build_spot, "show_pin": not builder.active}
	if not bool(done.get("m2_rover_calibration", false)):
		if not bool(story_flags.get("rover", false)) and rover != null:
			return {"name": "M2: Board ForgeRover [E]", "pos": rover.global_position + Vector3(0, 2.4, 0), "show_pin": true}
		var pg := Vector3(21.0, (landscape.height_at(21.0, 46.0) if landscape != null else 0.0) + 3.2, 46.0)
		return {"name": "M2: Proving Grounds Trial [G]", "pos": pg, "show_pin": true}
	if not bool(done.get("m3_ribbon_gorge", false)):
		if not bool(story_flags.get("met_maeve", false)) and quest != null and quest.maeve_npc != null:
			return {"name": "M3: Maeve at Ribbon Bridge", "pos": quest.maeve_npc.global_position + Vector3(0, 2.55, 0), "show_pin": true}
		if landscape != null:
			return {"name": "M3: Ribbon Bridge Gap / Ford", "pos": landscape.bridge_local_to_world(Vector3(-1.65, 2.2, -0.75)), "show_pin": true}
	if not bool(done.get("m4_millrace_gears", false)):
		return {"name": "M4: Millrace Rig (Toma)", "pos": Vector3(-12.8, (landscape.height_at(-12.8, -23.5) if landscape != null else 0.0) + 3.0, -23.5), "show_pin": true}
	if not bool(done.get("m5_foundry_hoist", false)):
		return {"name": "M5: Foundry Hoist Pad (Bram)", "pos": Vector3(52.0, (landscape.height_at(52.0, -38.0) if landscape != null else 0.0) + 2.8, -38.0), "show_pin": true}
	if not bool(done.get("m6_verdant_balance", false)):
		return {"name": "M6: Verdant Solar Lab (Suri)", "pos": Vector3(-35.5, (landscape.height_at(-35.5, 29.0) if landscape != null else 0.0) + 3.0, 29.0), "show_pin": true}
	if not bool(done.get("m7_astral_orrery", false)):
		return {"name": "M7: Astral Mirrors (Iona)", "pos": Vector3(-59.0, (landscape.height_at(-59.0, -41.0) if landscape != null else 0.0) + 4.5, -41.0), "show_pin": true}
	if not bool(done.get("m8_sunken_loom", false)):
		return {"name": "M8: Sunken Loom Vault (18,-64)", "pos": Vector3(18.0, (landscape.height_at(18.0, -64.0) if landscape != null else 0.0) + 3.2, -64.0), "show_pin": true}
	if landscape != null and landscape.almanac_portal_pos.length_squared() > 1.0:
		return {"name": "Almanac Expedition [F3]", "pos": landscape.almanac_portal_pos + Vector3(0, 2.2, 0), "show_pin": false}
	var obs := Vector3(-59.0, (landscape.height_at(-59.0, -41.0) if landscape != null else 0.0) + 4.5, -41.0)
	return {"name": "Astral Observatory", "pos": obs, "show_pin": false}

func _update_wayfinder_hud(actor_pos: Vector3) -> void:
	"""Sync coordinates, 3D objective diamond, and HUD wayfinder compass from active mission state."""
	if player == null or hud == null:
		return
	hud.coords_label.text = "VALLEY  /  X %d  ·  Z %d" % [int(actor_pos.x), int(actor_pos.z)]
	var obj := _resolve_active_objective()
	var obj_pos: Vector3 = obj.get("pos", Vector3.ZERO)
	if _wayfinder_marker != null:
		_wayfinder_marker.visible = bool(obj.get("show_pin", false)) and not (builder.active or (rover.driving and proving_grounds.active))
		_wayfinder_marker.position = obj_pos + Vector3(0.0, sin(_wayfinder_clock * 2.8) * 0.20, 0.0)
		if _wayfinder_diamond != null:
			_wayfinder_diamond.rotation.y = _wayfinder_clock * 1.8
	if follow != null and follow.camera != null:
		var cam_fwd := -follow.camera.global_transform.basis.z
		cam_fwd.y = 0.0
		if cam_fwd.length_squared() < 0.001:
			cam_fwd = Vector3.FORWARD
		cam_fwd = cam_fwd.normalized()
		var heading_deg := rad_to_deg(atan2(cam_fwd.x, -cam_fwd.z))
		var to_obj := obj_pos - actor_pos
		to_obj.y = 0.0
		var dist_m := to_obj.length()
		var rel_angle := 0.0
		if dist_m > 0.5:
			var dir_n := to_obj / dist_m
			rel_angle = atan2(cam_fwd.cross(dir_n).y, cam_fwd.dot(dir_n))
		hud.set_wayfinder(heading_deg, str(obj.get("name", "Explore Valley")), dist_m, rel_angle)

func _physics_process(_delta: float) -> void:
	_wayfinder_clock += _delta
	var actor_pos := rover.global_position if (rover != null and rover.driving) else (player.global_position if player != null else Vector3.ZERO)
	if quest != null and rover != null and player != null:
		quest.tick(_delta, actor_pos)
	_check_field_caches(actor_pos)
	if rover != null and not rover.driving:
		_was_wading = player != null and player.global_position.y < -0.78
	elif player != null and not rover.driving:
		var now_wading := player.global_position.y < -0.78 and player.is_on_floor()
		if now_wading and not _was_wading:
			hud.notice("FORDING RIVER · Shallow boulder crossing slows foot speed slightly.")
		_was_wading = now_wading
	if rover != null and rover.driving:
		var near_charger := rover.global_position.distance_to(Vector3(3.0, 0.0, 4.0)) < 11.5 or rover.global_position.distance_to(Vector3(64.0, 0.0, -39.0)) < 13.0
		var max_bat := float(rover.metrics.get("battery_units", 180.0))
		if near_charger and rover.linear_velocity.length() < 1.5 and rover.battery_remaining < max_bat:
			rover.battery_remaining = minf(max_bat, rover.battery_remaining + _delta * 26.0)
			if not _recharge_notified:
				_recharge_notified = true
				hud.notice("SOLAR CHARGING · Station array topping up ForgeRover battery.")
		elif not near_charger:
			_recharge_notified = false
	if landscape != null:
		landscape.update_viewer_distance(actor_pos)
	if proving_grounds != null and rover != null:
		if proving_grounds.active and rover.driving:
			proving_grounds.update_drive(rover.global_position, rover.get_telemetry(), _delta)
		hud.set_rover_telemetry(rover.get_telemetry(), proving_grounds.guidance(rover.global_position), rover.driving, rover.force_overlay_enabled)
	if builder.active and not builder.simulating and not hud.splash.visible:
		builder.update_aim(get_viewport(), resources)
		hud.set_build_feedback(builder.aim_status, builder.preview_legal, builder.why_not)
	if hud != null:
		if builder.active and not rover.driving:
			var npad := BLUEPRINTS_SCRIPT.nearest_pad(player.global_position if player != null else Vector3.ZERO)
			if not npad.is_empty():
				var pad_eval := BLUEPRINTS_SCRIPT.evaluate_pad(str(npad["id"]), builder.graph, builder.sim_verified)
				var checks: Array = pad_eval.get("checklist", [])
				var check_str := "\n".join(checks) if not checks.is_empty() else str(npad.get("goal_text", ""))
				hud.set_pad_goal(true, "%s  ·  [H] BLUEPRINT" % str(npad["title"]), check_str + "\n\n" + str(pad_eval.get("reason", "")))
			else:
				hud.set_pad_goal(false)
		else:
			hud.set_pad_goal(false)
		if field_scanner_active and not builder.active and not rover.driving:
			hud.set_scanner_readout(true, _build_scanner_readout(actor_pos))
		else:
			hud.set_scanner_readout(false)
	if rover.driving:
		follow.target = rover
	else:
		follow.target = player
	if player != null and hud != null:
		_update_wayfinder_hud(actor_pos)

		var prompt := ""
		var modal_blocking: bool = (
			(garage != null and garage.active)
			or (dialogue != null and dialogue.active)
			or (mentor != null and mentor.active)
			or (codex != null and bool(codex.get("active")))
		)
		if not rover.driving and not modal_blocking:
			var target := _resolve_nearest_interactable()
			match str(target.get("category", "")):
				"quest", "contraption":
					prompt = str(target.get("prompt", ""))
				"rover":
					prompt = "E  /  DRIVE FORGEROVER      •      G  /  ENGINEERING GARAGE"
				"landmark":
					var lm: Dictionary = target["landmark"]
					var lm_done := visited.has(str(lm.get("name", "")))
					prompt = ("E  /  INSPECT %s" if lm_done else "E  /  DISCOVER %s") % str(lm["name"]).to_upper()
				"almanac_portal":
					prompt = "E  /  ENTER THE IMPOSSIBLE ALMANAC (SAVES GENESIS)"
				_:
					if player.global_position.distance_to(Vector3(3, landscape.height_at(3, 4), 4)) < 10.5:
						prompt = "G  /  OPEN THE INVENTOR'S GARAGE"
		hud.set_context(prompt)

func _try_place_part() -> void:
	var cost_info := builder.current_part_cost()
	if not _can_afford_cost(cost_info):
		if audio != null:
			audio.play_cue("part_reject")
		return
	if builder.place():
		_consume_cost(cost_info)
		if audio != null:
			audio.play_cue("socket_click")
		_update_hud()
	elif not builder.why_not.is_empty():
		if audio != null:
			audio.play_cue("part_reject")
		hud.notice(builder.why_not)

func _toggle_machine_simulation() -> void:
	var res := builder.toggle_simulation(quality_name)
	if not bool(res.get("ok", false)):
		hud.notice(str(res.get("reason", "Cannot simulate assembly.")))
		return
	if builder.simulating:
		hud.notice("MACHINE SIMULATION LIVE · %d bodies, %d joints (%s). Press P to stop & reset." % [
			int(res.get("bodies", 0)), int(res.get("joints", 0)), quality_name
		])
		_evaluate_nearby_invention_pads()
	else:
		hud.notice("SIMULATION STOPPED · Exact editable MachineGraph restored.")
	_update_hud()

func _can_afford_cost(cost_info: Dictionary) -> bool:
	var key := str(cost_info.get("resource", "alloy"))
	var need := int(cost_info.get("cost", 1))
	var have := int(resources.get(key, 0))
	if have < need:
		hud.notice("WHY NOT? Need %d %s (have %d). Find a guild landmark to restock." % [need, key, have])
		return false
	return true

func _consume_cost(cost_info: Dictionary) -> void:
	var key := str(cost_info.get("resource", "alloy"))
	var need := int(cost_info.get("cost", 1))
	resources[key] = maxi(0, int(resources.get(key, 0)) - need)

func _can_afford(part: int) -> bool:
	var key := _cost_key(part)
	if int(resources.get(key,0)) <= 0:
		hud.notice("Not enough %s. Find a workshop or guild beacon to restock." % key)
		return false
	return true

func _cost_key(part: int) -> String:
	match part:
		0, 3: return "timber"
		1: return "stone"
		_: return "alloy"

func _consume_resource(part: int) -> void:
	var key := _cost_key(part)
	resources[key] = maxi(0, int(resources.get(key,0)) - 1)

func _on_part_placed(_part: String) -> void:
	var report: Dictionary = builder.structure_report()
	if not story_flags.constructed and bool(report.get("design_ready", false)):
		story_flags.constructed = true
		hud.notice("STRUCTURE MILESTONE · Three connected pieces span %.1f m. +8 Timber!" % float(report["horizontal_span_m"]))
		resources.timber += 8
		if bool(story_flags.get("workshop", false)) and quest != null:
			quest.complete_mission("m1_workshop_bench", "Connected 3+ beams spanning %.1f m at the Founders' Workshop." % float(report["horizontal_span_m"]))
		_advance_story()
	elif not story_flags.constructed:
		var npad := BLUEPRINTS_SCRIPT.nearest_pad(player.global_position if player != null else Vector3.ZERO)
		if not npad.is_empty():
			hud.notice("%s · Snap required parts & press [P] to test physics!" % str(npad["title"]))
		else:
			hud.notice("BUILD CHALLENGE · Connect 3 pieces across 7 m ([I] inspect) or wire a Powered Axle Rig [P].")
	_evaluate_nearby_invention_pads()

func _resolve_nearest_interactable() -> Dictionary:
	var best: Dictionary = {}
	var best_dist := 999.0
	var q_near := quest.nearest_interaction(player.global_position) if quest != null else {}
	if not q_near.is_empty():
		var qd := float(q_near.get("dist", 999.0))
		if qd < best_dist:
			best_dist = qd
			best = {"category": "quest", "dist": qd, "kind": str(q_near.get("kind", "")), "prompt": str(q_near.get("prompt", ""))}
	var c_near: Dictionary = contraptions.call("nearest_interaction", player.global_position) if contraptions != null else {}
	if not c_near.is_empty():
		var cd := float(c_near.get("dist", 999.0))
		if cd < best_dist:
			best_dist = cd
			best = c_near.duplicate()
			best["category"] = "contraption"
	var rover_dist := player.global_position.distance_to(rover.global_position)
	if rover_dist < 7.0 and rover_dist < best_dist:
		best_dist = rover_dist
		best = {"category": "rover", "dist": rover_dist}
	for landmark in landscape.landmarks:
		var ldist: float = player.global_position.distance_to(landmark.position)
		var is_new := not visited.has(landmark.name)
		if ldist < 7.5 and ((is_new and ldist < best_dist) or (not is_new and best.is_empty())):
			best_dist = ldist
			best = {"category": "landmark", "dist": ldist, "landmark": landmark}
	if ResourceLoader.exists(ALMANAC_SCENE_PATH) and landscape != null and landscape.almanac_portal_pos.length_squared() > 1.0:
		var portal_dist := player.global_position.distance_to(landscape.almanac_portal_pos)
		if portal_dist < 4.5 and portal_dist < best_dist:
			best_dist = portal_dist
			best = {"category": "almanac_portal", "dist": portal_dist}
	return best

func _place_player_near_rover() -> void:
	var side_offset := rover.global_transform.basis.x.normalized() * 2.6
	if side_offset.length_squared() < 0.1:
		side_offset = Vector3(2.6, 0.0, 0.0)
	var dest := rover.global_position + side_offset
	var ground_y := landscape.height_at(dest.x, dest.z) if landscape != null else dest.y
	dest.y = maxf(ground_y + 0.12, rover.global_position.y - 0.15)
	player.global_position = dest

func _interact() -> void:
	if rover.driving:
		if proving_grounds.active: proving_grounds.stop_trial()
		rover.driving = false
		_place_player_near_rover()
		player.set_driving(false)
		follow.target = player
		_update_hud()
		hud.notice("Disembarked from ForgeRover")
		return
	var target := _resolve_nearest_interactable()
	match str(target.get("category", "")):
		"quest":
			match str(target.get("kind", "")):
				"npc_orrin":
					quest.open_orrin_dialogue()
					return
				"npc_maeve":
					quest.open_maeve_dialogue()
					return
				"npc_toma":
					quest.open_toma_dialogue()
					return
				"npc_bram":
					quest.open_bram_dialogue()
					return
				"npc_suri":
					quest.open_suri_dialogue()
					return
				"npc_iona":
					quest.open_iona_dialogue()
					return
				"bridge_lever":
					quest.trigger_load_test()
					return
		"contraption":
			_handle_contraption_interaction(target)
			return
		"rover":
			rover.driving = true
			player.set_driving(true)
			builder.set_active(false)
			story_flags.rover = true
			follow.target = rover
			follow.align_behind_direction(rover.global_transform.basis.z, true)
			if audio != null:
				audio.play_cue("ui_confirm")
			hud.notice("FORGEROVER ONLINE · WASD drive, SPACE brake, G tune, E disembark")
			_advance_story()
			return
		"landmark":
			var nearest: Dictionary = target["landmark"]
			var marker: String = nearest.name
			if not visited.has(marker):
				visited[marker] = true
				match nearest.kind:
					"workshop": resources.timber += 12; story_flags.workshop = true
					"industry": resources.alloy += 10
					"challenge": resources.stone += 7
					"astronomy": resources.energy += 4
					"ecology": resources.timber += 7
				story_flags.beacon = true
				if bool(story_flags.get("workshop", false)) and bool(story_flags.get("constructed", false)) and quest != null:
					quest.complete_mission("m1_workshop_bench", "Workshop relay lit alongside verified construction.")
				_advance_story()
				if audio != null:
					audio.play_cue("quest_chime")
				hud.notice("DISCOVERED · %s     REWARD: %s" % [marker, nearest.reward])
			else:
				hud.notice("%s · %s" % [marker, nearest.description])
			_update_hud()
			return
		"almanac_portal":
			_enter_almanac()
			return
	hud.notice("No nearby station. Follow the lanterns and explore the valley.")

func _enter_almanac() -> void:
	if not ResourceLoader.exists(ALMANAC_SCENE_PATH):
		hud.notice("The Impossible Almanac expansion is not installed in this build.")
		return
	if rover != null and rover.driving:
		hud.notice("Disembark ForgeRover (E) before entering the Almanac Archive.")
		return
	if builder != null:
		if builder.simulating:
			builder.stop_simulation()
		if builder.active:
			builder.set_active(false)
			_update_hud()
	if not _save_game():
		hud.notice("Cannot enter Almanac until Genesis save succeeds.")
		return
	Engine.set_meta("wf_resume_from_almanac", true)
	get_tree().change_scene_to_file(ALMANAC_SCENE_PATH)

func _advance_story() -> void:
	var completed := 0
	for key in ["workshop","beacon","constructed","rover"]:
		if story_flags.get(key,false): completed += 1
	active_mission = completed
	_update_hud()
	if completed == 4:
		hud.notice("ACT I COMPLETE · The Valley welcomes a new engineer!")

func _sync_modal_locks() -> void:
	var modal_open: bool = (
		(hud != null and hud.splash != null and hud.splash.visible)
		or (hud != null and hud.is_journal_open())
		or (garage != null and garage.active)
		or (mentor != null and mentor.active)
		or (dialogue != null and dialogue.active)
		or (codex != null and bool(codex.get("active")))
	)
	if player != null and not rover.driving:
		player.interaction_enabled = not modal_open
	if follow != null:
		follow.controls_enabled = not modal_open
		follow.build_mode = builder != null and builder.active and not rover.driving and not modal_open

func _on_help_toggled(_is_open: bool) -> void:
	_sync_modal_locks()

func _open_mentor() -> void:
	if garage.active: garage.close_garage()
	if rover.driving:
		if proving_grounds.active: proving_grounds.stop_trial()
		rover.driving = false
		_place_player_near_rover()
		player.set_driving(false)
	var cached_count := _collected_cache_count()
	mentor.set_guidance_context(
		"Mission: %s. Motor %s, tires %s, last trial %.1fs, caches %d/%d, bridge_repaired=%s, windward_open=%s." % [
			hud.mission_label.text if hud != null else "Act I",
			rover.blueprint.get("motor", "balanced"),
			rover.blueprint.get("tire", "trail"),
			float(last_trial.get("time_s", 0.0)),
			cached_count,
			landscape.field_caches.size() if landscape != null else 8,
			str(story_flags.get("bridge_repaired", false)),
			str(story_flags.get("windward_unlocked", false)),
		]
	)
	mentor.toggle()
	_sync_modal_locks()

func _on_mentor_closed() -> void:
	_sync_modal_locks()

func _on_quest_dialogue_requested(speaker: String, title: String, body: String, choices: Array[Dictionary]) -> void:
	if builder != null and builder.active:
		builder.set_active(false)
	dialogue.open_dialogue(speaker, title, body, choices)
	_sync_modal_locks()
	_update_hud()

func _on_dialogue_choice(action_id: String) -> void:
	var outcome := quest.handle_dialogue_choice(action_id, self) if quest != null else "close"
	dialogue.close_dialogue()
	if outcome == "open_garage":
		_open_garage()
	elif outcome == "open_codex":
		_toggle_codex()
	else:
		_update_hud()

func _on_dialogue_closed() -> void:
	_sync_modal_locks()
	_update_hud()

func _open_garage() -> void:
	if proving_grounds.active:
		proving_grounds.stop_trial()
		rover.driving = false
	if rover.driving:
		rover.driving = false
		_place_player_near_rover()
		player.set_driving(false)
	if builder.simulating:
		builder.stop_simulation()
	builder.set_active(false)
	var unlocked_g := CAMPAIGN_SCRIPT.unlocked_garage_options(story_flags, visited)
	garage.open_garage(rover.blueprint, last_trial, unlocked_g)
	_sync_modal_locks()
	hud.notice("INVENTOR'S GARAGE · Choose unlocked designs, write a prediction, run the proving grounds.")

func _on_garage_applied(config: Dictionary) -> void:
	rover.apply_build(config)
	hud.notice("NEW ROVER CONFIGURED · Changes now affect wheel geometry and driving physics.")

func _on_garage_trial(config: Dictionary, hypothesis: String) -> void:
	rover.apply_build(config)
	last_hypothesis = hypothesis
	var start: Vector3 = proving_grounds.start_trial(rover.blueprint,hypothesis)
	var toward: Vector3 = proving_grounds.start_direction()
	rover.reset_trial(start, toward)
	player.set_driving(true)
	follow.target = rover
	follow.align_behind_direction(toward - start, true)
	story_flags.rover = true
	_advance_story()
	hud.notice("TRIAL STARTED · Drive through SIX gates in order. R reset · E exit.")

func _on_garage_closed() -> void:
	_sync_modal_locks()
	_update_hud()

func _on_gate_cleared(index: int, count: int) -> void:
	_update_hud()
	hud.notice("CHECKPOINT %d / %d   •   Follow the next arch" % [index,count])

func _on_trial_failed(reason: String) -> void:
	hud.notice(reason)

func _on_trial_completed(result: Dictionary) -> void:
	if engineering_journal.add_result(result):
		last_trial = result.duplicate(true)
		var best: Dictionary = engineering_journal.best()
		if audio != null:
			audio.play_cue("quest_chime")
		var rec_tag := "NEW RECORD! " if bool(result.get("is_record", false)) else ""
		hud.notice("%sTRIAL COMPLETE · %.2f s, peak %.1f km/h! Best: %.2f s  ·  [J] Journal" % [rec_tag, float(result["time_s"]), float(result["peak_speed_kmh"]), float(best.get("time_s", result["time_s"]))])
		var done := CAMPAIGN_SCRIPT.completed_map(story_flags, visited)
		if bool(done.get("m1_workshop_bench", false)) and not bool(done.get("m2_rover_calibration", false)) and quest != null:
			quest.complete_mission("m2_rover_calibration", "Baseline Proving Grounds run logged (%.2f s, %.1f km/h)." % [float(result["time_s"]), float(result["peak_speed_kmh"])])
		_check_observatory_unlock()
	else:
		hud.notice("TRIAL COMPLETE, but journal write failed. Check local storage.")
	resources["alloy"] = mini(100000, int(resources.get("alloy", 0)) + 2)
	_update_hud()

func _collected_cache_count() -> int:
	if landscape == null:
		return 0
	var count := 0
	for c in landscape.field_caches:
		if visited.has("cache." + str(c.get("id", ""))):
			count += 1
	return count

func _sync_field_caches() -> void:
	if landscape == null:
		return
	for c in landscape.field_caches:
		var cid := str(c.get("id", ""))
		landscape.set_field_cache_collected(cid, visited.has("cache." + cid))

func _check_field_caches(actor_pos: Vector3) -> void:
	if landscape == null or landscape.field_caches.is_empty():
		return
	var pickup_r := 3.4 if (rover != null and rover.driving) else 2.2
	for c in landscape.field_caches:
		var cid := str(c.get("id", ""))
		var key := "cache." + cid
		if visited.has(key):
			continue
		var wpos: Vector3 = c.get("world_pos", Vector3.ZERO)
		if actor_pos.distance_to(wpos) <= pickup_r:
			visited[key] = true
			landscape.set_field_cache_collected(cid, true)
			var rw: Dictionary = c.get("reward", {})
			for rk in rw.keys():
				resources[str(rk)] = mini(100000, int(resources.get(str(rk), 0)) + int(rw[rk]))
			if audio != null:
				audio.play_cue("quest_chime")
			var found_n := _collected_cache_count()
			hud.notice("CACHE %d/%d · %s (%s)" % [found_n, landscape.field_caches.size(), str(c.get("name", "Supply Cache")), str(c.get("label", ""))])
			_update_hud()
			return

func _show_trial_journal() -> void:
	if hud.is_journal_open():
		hud.close_journal()
		return
	var lessons := CAMPAIGN_SCRIPT.unlocked_lessons(story_flags, visited)
	var uparts := CAMPAIGN_SCRIPT.unlocked_parts(story_flags, visited).size()
	var rcount := CAMPAIGN_SCRIPT.discovered_relic_count(visited)
	hud.open_journal(engineering_journal.compare_last_two(), engineering_journal.records, engineering_journal.field_notes, lessons, uparts, rcount, CAMPAIGN_SCRIPT.RELICS.size())
	_sync_modal_locks()

func _on_journal_closed() -> void:
	_sync_modal_locks()

func _select_hotbar_slot(index: int) -> void:
	if not builder.select(index):
		if audio != null:
			audio.play_cue("part_reject")
		hud.notice("PART LOCKED · Complete Ribbon Bridge / River Ford (M3) to unlock [3] Steel Strut — see [M] Codex.")
		return
	_update_hud()

func _on_hotbar_part_selected(index: int) -> void:
	if builder.active and not builder.simulating:
		_select_hotbar_slot(index)

func _show_assembly_scan() -> void:
	var report: Dictionary = builder.structure_report()
	var hash_short := str(report.get("graph_hash", "")).substr(0, 8)
	hud.notice("MACHINE GRAPH · %d parts, %d edges, %d joints, %.1f kg | scan span %.1f m | hash %s" % [
		int(report.get("graph_nodes", report["total_parts"])),
		int(report.get("graph_edges", 0)),
		int(report.get("joint_count", 0)),
		float(report.get("total_mass_kg", 0.0)),
		float(report["horizontal_span_m"]),
		hash_short,
	])

func _show_quest_help() -> void:
	_toggle_codex()

func _update_hud() -> void:
	if hud == null: return
	hud.set_resources(resources)
	var spec := builder.current_part_spec()
	var cost_info := builder.current_part_cost()
	hud.set_catalog_state(
		builder.selected_category,
		builder.current_part_label(),
		str(spec.get("connector_family", "stud")),
		float(spec.get("mass_kg", 1.0)),
		int(cost_info.get("cost", 1)),
		str(cost_info.get("resource", "timber")),
		builder.snap_enabled,
		builder.simulating
	)
	hud.set_mode(builder.active, builder.current_part_label(), builder.placed.size(), -1 if builder.using_catalog_mode else builder.selected, rover.driving, builder.simulating)
	_sync_modal_locks()

	var done := CAMPAIGN_SCRIPT.completed_map(story_flags, visited)
	var act := CAMPAIGN_SCRIPT.current_act(story_flags, visited)
	var rank_info := CAMPAIGN_SCRIPT.inventor_rank(story_flags, visited)
	var chapter := str(act.get("title", "ACT I  ·  THE SILENT WORKSHOP"))
	var act_num := int(act.get("act", 1))
	var rank_badge := "RANK %s · %s (%d/8)" % [str(rank_info["badge"]), str(rank_info["rank"]), int(rank_info["completed"])]

	var objective := "Walk forward to Orrin (gold ◆ marker) and press [E] to talk."
	if proving_grounds != null and proving_grounds.active:
		objective = "Drive ForgeRover through Gate %d / %d (R resets, E disembarks)." % [mini(proving_grounds.next_gate + 1, TRIAL_SCRIPT.GATE_COORDS.size()), TRIAL_SCRIPT.GATE_COORDS.size()]
	elif (story_flags.met_orrin or story_flags.workshop) and not story_flags.workshop:
		objective = "Activate the glowing gold crystal beside the Workshop ([E])."
	elif not bool(done.get("m1_workshop_bench", false)):
		objective = "Press [B] on Workshop Pad ([H] guide): build Powered Axle & run [P] (or 3 beams 7m)."
	elif not bool(done.get("m2_rover_calibration", false)):
		objective = "Board ForgeRover ([E]) -> Garage ([G]) -> finish 1 Proving Grounds trial."
	elif not bool(done.get("m3_ribbon_gorge", false)):
		objective = "Talk to Maeve at Ribbon Bridge (-25,-9): span the 4.5m gap [E] or cross River Ford."
	elif act_num == 3:
		objective = "Restore 3 Guilds in any order: Toma's Mill, Bram's Foundry Pad, Suri's Solar Grove ([M] Atlas)."
	elif act_num == 4:
		objective = "Log >= 2 trials in [J] & align 3 Observatory Mirrors [E] to unseal the Northern Vault."
	elif act_num == 5 and not bool(done.get("m8_sunken_loom", false)):
		objective = "Enter Basalt Canyon (18,-49): tune 3 Resonance Pillars & calibrate Master Core [E]."
	elif bool(done.get("m8_sunken_loom", false)):
		objective = "Valley Loom Harmonized! Open Codex ([M]), collect Relics (%d/10), or launch Almanac ([F3])." % CAMPAIGN_SCRIPT.discovered_relic_count(visited)

	var act_header := "%s · CHECKLIST ([M] CODEX)" % chapter.split(" · ")[0]
	var checklist_lines: PackedStringArray = []
	if act_num <= 2 and not bool(done.get("m2_rover_calibration", false)):
		var steps := [
			{"done": bool(story_flags.get("workshop", false)), "txt": "ACTIVATE WORKSHOP CRYSTAL [E]"},
			{"done": bool(done.get("m1_workshop_bench", false)), "txt": "WORKSHOP PAD [P] OR 3-BEAM SPAN"},
			{"done": bool(story_flags.get("rover", false)), "txt": "DRIVE FORGEROVER [E]"},
			{"done": bool(done.get("m2_rover_calibration", false)), "txt": "FINISH 1 PROVING GROUNDS TRIAL [G]"},
			{"done": bool(done.get("m3_ribbon_gorge", false)), "txt": "OPEN RIBBON BRIDGE OR RIVER FORD"},
		]
		var marked := false
		for si in range(steps.size()):
			var ok_s := bool(steps[si]["done"])
			var pref := "✓" if ok_s else ("▶" if not marked else "○")
			if not ok_s and not marked:
				marked = true
			checklist_lines.append("%s  0%d   %s" % [pref, si + 1, str(steps[si]["txt"])])
	elif act_num == 2:
		var m_hyp := bool(engineering_journal != null and not engineering_journal.field_notes.is_empty())
		var steps := [
			{"done": bool(story_flags.get("met_maeve", false)), "txt": "SPEAK WITH STEWARD MAEVE (-25, -9)"},
			{"done": m_hyp, "txt": "RECORD BRIDGE HYPOTHESIS"},
			{"done": bool(done.get("m3_ribbon_gorge", false)), "txt": "BRIDGE 4.5M GAP [E] OR RIVER FORD"},
			{"done": false, "txt": "UNLOCK WINDWARD GUILDS & STEEL TRUSS"},
		]
		var marked := false
		for si in range(steps.size()):
			var ok_s := bool(steps[si]["done"])
			var pref := "✓" if ok_s else ("▶" if not marked else "○")
			if not ok_s and not marked:
				marked = true
			checklist_lines.append("%s  0%d   %s" % [pref, si + 1, str(steps[si]["txt"])])
	elif act_num == 3:
		var steps := [
			{"done": bool(done.get("m4_millrace_gears", false)), "txt": "M4 · MILLRACE SLUICE & GEAR (TOMA)"},
			{"done": bool(done.get("m5_foundry_hoist", false)), "txt": "M5 · FOUNDRY HYDRAULIC PAD (BRAM)"},
			{"done": bool(done.get("m6_verdant_balance", false)), "txt": "M6 · VERDANT SOLAR-HYDRO (SURI)"},
			{"done": false, "txt": "REKINDLE ALL 3 COPPER CONDUITS"},
		]
		var marked := false
		for si in range(steps.size()):
			var ok_s := bool(steps[si]["done"])
			var pref := "✓" if ok_s else ("▶" if not marked else "○")
			if not ok_s and not marked:
				marked = true
			checklist_lines.append("%s  %s" % [pref, str(steps[si]["txt"])])
	elif act_num == 4:
		var trials_ok: bool = engineering_journal != null and engineering_journal.records.size() >= 2
		var mir_ok: bool = contraptions != null and bool(contraptions.get("observatory_solved"))
		var steps := [
			{"done": bool(visited.get("npc.met_iona", false)), "txt": "CONSULT IONA AT OBSERVATORY"},
			{"done": trials_ok, "txt": "LOG >= 2 COMPARATIVE TRIALS [J]"},
			{"done": mir_ok, "txt": "ALIGN ALL 3 HELIOSTAT MIRRORS [E]"},
			{"done": bool(done.get("m7_astral_orrery", false)), "txt": "UNSEAL SUNKEN VAULT GATE (18,-49)"},
		]
		var marked := false
		for si in range(steps.size()):
			var ok_s := bool(steps[si]["done"])
			var pref := "✓" if ok_s else ("▶" if not marked else "○")
			if not ok_s and not marked:
				marked = true
			checklist_lines.append("%s  %s" % [pref, str(steps[si]["txt"])])
	else:
		var tuned_all: bool = false
		if contraptions != null:
			var r_st: Dictionary = contraptions.call("_sync_resonance_readout")
			tuned_all = bool(r_st.get("ok", false))
		var steps := [
			{"done": bool(done.get("m7_astral_orrery", false)), "txt": "PASS NORTHERN VAULT GATE (18,-49)"},
			{"done": tuned_all or bool(done.get("m8_sunken_loom", false)), "txt": "TUNE 3 HARMONIC PILLARS (330/220/440)"},
			{"done": bool(done.get("m8_sunken_loom", false)), "txt": "CALIBRATE MASTER LOOM CORE [E]"},
			{"done": CAMPAIGN_SCRIPT.discovered_relic_count(visited) >= 10, "txt": "SURVEY RELICS (%d / 10)  ·  [F3] ALMANAC" % CAMPAIGN_SCRIPT.discovered_relic_count(visited)},
		]
		var marked := false
		for si in range(steps.size()):
			var ok_s := bool(steps[si]["done"])
			var pref := "✓" if ok_s else ("▶" if not marked else "○")
			if not ok_s and not marked:
				marked = true
			checklist_lines.append("%s  %s" % [pref, str(steps[si]["txt"])])

	hud.set_mission(chapter, objective, "\n".join(checklist_lines), act_header, rank_badge)
	var active_pos := rover.global_position if (rover != null and rover.driving) else (player.global_position if player != null else Vector3.ZERO)
	_update_wayfinder_hud(active_pos)

func _save_game() -> bool:
	if builder.simulating:
		builder.stop_simulation()
	if contraptions != null:
		contraptions.call("export_state_to_visited", visited)
	var save := {
		"schema":"wonderforge.genesis.save.v1",
		"player":[player.global_position.x,player.global_position.y,player.global_position.z],
		"visited":visited,
		"resources":resources,
		"story":story_flags,
		"assembly":builder.export_data(),
		"machine_graph":builder.export_graph_data(),
		"rover_blueprint":rover.blueprint.duplicate(true),
		"journal_version":"wonderforge.genesis.journal.v1"
	}
	if not SAVE_GUARD.write_atomic(save, SAVE_PATH):
		hud.notice("Save failed validation or disk write. Previous world preserved.")
		return false
	hud.notice("WORLD SAVED · Validated private save + MachineGraph + backup")
	return true

func _load_game() -> void:
	if builder.simulating:
		builder.stop_simulation()
	var checked: Dictionary = SAVE_GUARD.read_best(SAVE_PATH)
	if not bool(checked.get("ok", false)):
		hud.notice("No valid save or backup found. World has not been changed.")
		return
	var parsed: Dictionary = checked["data"]
	var pos: Variant = parsed.get("player",[])
	if not (pos is Array) or pos.size() != 3:
		hud.notice("Save rejected: invalid player position.")
		return
	for n in pos:
		if not (n is float or n is int) or not is_finite(float(n)) or absf(float(n)) > 2000:
			hud.notice("Save rejected: invalid coordinates.")
			return
	var inventory: Variant = parsed.get("resources",{})
	var narrative: Variant = parsed.get("story",{})
	var discoveries: Variant = parsed.get("visited",{})
	if not (inventory is Dictionary and narrative is Dictionary and discoveries is Dictionary):
		hud.notice("Save rejected: invalid progression.")
		return
	var previous_blueprint: Variant = parsed.get("rover_blueprint",BLUEPRINT_SCRIPT.DEFAULT)
	if not BLUEPRINT_SCRIPT.strict_valid(previous_blueprint):
		hud.notice("Save rejected: invalid rover blueprint.")
		return
	if parsed.has("machine_graph"):
		if not builder.import_graph_data(parsed["machine_graph"]):
			hud.notice("Save rejected: invalid MachineGraph data.")
			return
	elif not builder.import_data(parsed.get("assembly",{})):
		hud.notice("Save rejected: invalid assembly data.")
		return
	rover.apply_build(previous_blueprint)
	player.global_position = Vector3(float(pos[0]),float(pos[1]),float(pos[2]))
	for key in resources.keys():
		resources[key] = clampi(int(inventory.get(key, DEFAULT_RESOURCES.get(key, 0))), 0, 100000)
	for key in story_flags.keys():
		story_flags[key] = bool(narrative.get(key,false))
	visited.clear()
	for vk in discoveries.keys():
		visited[str(vk)] = bool(discoveries[vk])
	_sync_field_caches()
	_refresh_almanac_summary()
	if quest != null:
		quest.sync_world_from_flags()
	if contraptions != null:
		contraptions.call("import_state_from_visited", visited, CAMPAIGN_SCRIPT.completed_map(story_flags, visited))
	_sync_campaign_unlocks()
	_advance_story()
	if checked.get("source") == "backup":
		hud.notice("BACKUP RECOVERED · Previous valid world loaded. Review it before saving.")
	else:
		hud.notice("PREVIOUS WORLD LOADED · Welcome back, inventor!")

func _sync_campaign_unlocks() -> void:
	var done := CAMPAIGN_SCRIPT.completed_map(story_flags, visited)
	var uparts := CAMPAIGN_SCRIPT.unlocked_parts(story_flags, visited)
	if builder != null:
		builder.set_unlocked_parts_filter(uparts)
	if hud != null:
		var hmask: Array[bool] = []
		for hi in range(6):
			var hcid := GenesisPartCatalog.legacy_to_id(hi)
			hmask.append(bool(uparts.get(hcid, false)))
		hud.set_hotbar_unlock_mask(hmask)
	if rover != null:
		rover.solar_trickle_enabled = bool(done.get("m6_verdant_balance", false))
		rover.efficiency_multiplier = 0.85 if bool(done.get("m8_sunken_loom", false)) else 1.0
	if contraptions != null:
		contraptions.call("refresh_visuals", done)
		contraptions.call("sync_relics_from_visited", visited)

func _on_campaign_progress_changed() -> void:
	_sync_campaign_unlocks()
	var done := CAMPAIGN_SCRIPT.completed_map(story_flags, visited)
	if bool(done.get("m1_workshop_bench", false)) and not bool(done.get("m2_rover_calibration", false)):
		if engineering_journal != null and not engineering_journal.records.is_empty() and quest != null:
			quest.complete_mission("m2_rover_calibration", "Baseline Proving Grounds trial matched with Mission 01 completion.")
	_check_observatory_unlock()
	_update_hud()

func _toggle_codex() -> void:
	if codex == null:
		return
	if bool(codex.get("active")):
		codex.call("close_codex")
		return
	if hud != null and hud.splash != null and hud.splash.visible:
		hud.toggle_help()
	if hud != null and hud.is_journal_open():
		hud.close_journal()
	if mentor != null and mentor.active:
		mentor.toggle()
	if dialogue != null and dialogue.active:
		dialogue.close_dialogue()
	_refresh_almanac_summary()
	var actor_pos := rover.global_position if (rover != null and rover.driving) else (player.global_position if player != null else Vector3.ZERO)
	codex.call("open_codex", story_flags, visited, actor_pos, _almanac_summary_cache)
	_sync_modal_locks()

func _on_codex_closed() -> void:
	_sync_modal_locks()
	_update_hud()

func _on_codex_blueprint_selected(bp_id: String) -> void:
	var bp := BLUEPRINTS_SCRIPT.get_blueprint(bp_id)
	if bp.is_empty():
		return
	if rover != null and rover.driving:
		hud.notice("Disembark ForgeRover (E) before projecting a 3D blueprint guide.")
		return
	builder.set_active(true)
	var pad: Dictionary = BLUEPRINTS_SCRIPT.pad_by_id(str(bp.get("pad_id", "")))
	var px_ahead := roundf(player.global_position.x * 2.0) * 0.5
	var pz_ahead := roundf((player.global_position.z - 2.5) * 2.0) * 0.5
	var anchor := Vector3(px_ahead, landscape.height_at(px_ahead, pz_ahead) if landscape != null else player.global_position.y, pz_ahead)
	var yaw := 0.0
	if not pad.is_empty() and landscape != null:
		if str(pad["id"]) == "bridge_pad":
			anchor = landscape.bridge_local_to_world(Vector3(-1.65, 0.0, -0.75))
			yaw = landscape._bridge_yaw
		else:
			var p2: Vector2 = pad["pos"]
			anchor = Vector3(p2.x, landscape.height_at(p2.x, p2.y), p2.y)
	builder.set_blueprint_guide(bp_id, true, anchor, yaw)
	var bp_parts: Array = bp.get("parts", [])
	if not bp_parts.is_empty():
		builder.select_catalog_part(str(bp_parts[0].get("id", "struct.foundation")))
	_update_hud()
	hud.notice("3D BLUEPRINT PROJECTED: %s · Follow teal hologram ([H] toggles)." % str(bp["title"]))

func _toggle_blueprint_guide() -> void:
	if builder == null or not builder.active or builder.simulating:
		return
	var ppos := player.global_position if player != null else Vector3.ZERO
	var pad := BLUEPRINTS_SCRIPT.nearest_pad(ppos)
	var bp_id := str(pad.get("default_blueprint", builder.active_blueprint_id)) if not pad.is_empty() else builder.active_blueprint_id
	var unlocked := CAMPAIGN_SCRIPT.unlocked_blueprints(story_flags, visited)
	if not unlocked.has(bp_id):
		bp_id = unlocked[0] if not unlocked.is_empty() else "bp_workshop_drive"
	var ax := roundf(ppos.x * 2.0) * 0.5
	var az := roundf((ppos.z - 2.5) * 2.0) * 0.5
	var anchor := Vector3(ax, landscape.height_at(ax, az) if landscape != null else ppos.y, az)
	var yaw := 0.0
	if not pad.is_empty() and landscape != null:
		if str(pad["id"]) == "bridge_pad":
			anchor = landscape.bridge_local_to_world(Vector3(-1.65, 0.0, -0.75))
			yaw = landscape._bridge_yaw
		else:
			var p2: Vector2 = pad["pos"]
			anchor = Vector3(p2.x, landscape.height_at(p2.x, p2.y), p2.y)
	var shown := builder.toggle_blueprint_guide(bp_id, anchor, yaw)
	var bp := BLUEPRINTS_SCRIPT.get_blueprint(bp_id)
	if shown:
		var bp_parts: Array = bp.get("parts", [])
		var uparts := CAMPAIGN_SCRIPT.unlocked_parts(story_flags, visited)
		if not bp_parts.is_empty():
			var first_id := str(bp_parts[0].get("id", "struct.foundation"))
			if bool(uparts.get(first_id, false)):
				builder.select_catalog_part(first_id)
		_update_hud()
	hud.notice(("BLUEPRINT GUIDE ON: %s ([H] hides)" % str(bp.get("title", bp_id))) if shown else "Blueprint hologram hidden.")

func _toggle_field_scanner() -> void:
	var caps := CAMPAIGN_SCRIPT.unlocked_capabilities(story_flags, visited)
	if not bool(caps.get("cap_field_scanner", false)):
		hud.notice("FIELD SCANNER LOCKED · Finish Mission 02 (1 Proving Grounds trial in [G]) to unlock [V / F4].")
		return
	field_scanner_active = not field_scanner_active
	if audio != null:
		audio.play_cue("ui_confirm")
	hud.set_scanner_readout(field_scanner_active, _build_scanner_readout(player.global_position if player != null else Vector3.ZERO))
	hud.notice("FIELD SCANNER %s" % ("ACTIVE · Inspecting surface, slope, conduits & relics." if field_scanner_active else "OFF"))

func _build_scanner_readout(actor_pos: Vector3) -> String:
	var surf_name := "GRASSLAND"
	var grip_est := "~0.92x"
	var slope_deg := 0.0
	var world := get_world_3d()
	if world != null and world.direct_space_state != null:
		var q := PhysicsRayQueryParameters3D.create(actor_pos + Vector3.UP * 1.2, actor_pos + Vector3.DOWN * 4.5)
		q.collide_with_areas = false
		if player != null:
			q.exclude = [player.get_rid()]
		var hit := world.direct_space_state.intersect_ray(q)
		if not hit.is_empty():
			var nrm: Vector3 = hit.get("normal", Vector3.UP)
			slope_deg = rad_to_deg(acos(clampf(nrm.dot(Vector3.UP), -1.0, 1.0)))
			var col_obj: Variant = hit.get("collider", null)
			var cname: String = (col_obj as Node).name if col_obj is Node else ""
			if "Bridge" in cname or "Deck" in cname:
				surf_name = "TIMBER / STONE DECK"
				grip_est = "~1.05x"
			elif actor_pos.y < GenesisLandscape.WATER_Y + 0.15:
				surf_name = "SHALLOW WATER / FORD"
				grip_est = "~0.68x"
			elif landscape != null and landscape._road_mask_at(actor_pos.x, actor_pos.z) > 0.35:
				surf_name = "COBBLESTONE ROAD"
				grip_est = "~1.04x"
	var done := CAMPAIGN_SCRIPT.completed_map(story_flags, visited)
	var conduit_n := int(bool(done.get("m4_millrace_gears", false))) + int(bool(done.get("m5_foundry_hoist", false))) + int(bool(done.get("m6_verdant_balance", false)))
	var nearest_relic := "All 10 Survey Relics Found!"
	var best_d := 9999.0
	for rel in CAMPAIGN_SCRIPT.RELICS:
		if bool(visited.get("relic." + str(rel["id"]), false)):
			continue
		var rp2: Vector2 = rel["pos"]
		var d := Vector2(actor_pos.x, actor_pos.z).distance_to(rp2)
		if d < best_d:
			best_d = d
			nearest_relic = "%s (%.0f m)" % [str(rel["title"]), d]
	var target_line := ""
	if contraptions != null:
		var near_c: Dictionary = contraptions.call("nearest_interaction", actor_pos)
		if not near_c.is_empty():
			var ckind := str(near_c.get("kind", ""))
			match ckind:
				"mill_sluice", "mill_gear":
					var mst: Dictionary = contraptions.call("compute_mill_state")
					target_line = "RIG: Mill %d%% | %s | %.0f N·m" % [int(mst["flow_pct"]), str(mst["gear_name"]), float(mst["torque_nm"])]
				"foundry_cw":
					var fst: Dictionary = contraptions.call("compute_foundry_balance_state")
					target_line = "RIG: Moment %.0f vs %.0f kg·m" % [float(fst["cw_moment"]), float(fst["load_moment"])]
				"grove_solar", "grove_pump":
					var gst: Dictionary = contraptions.call("compute_grove_state")
					target_line = "RIG: %d° %.0fW | Hyd %.0f%% | Pond %.0f%%" % [int(gst["tilt_deg"]), float(gst["solar_watts"]), float(gst["hydration_pct"]), float(gst["pond_pct"])]
				"obs_mirror":
					var midx := int(near_c.get("index", 0))
					var msteps: Array = contraptions.get("mirror_steps")
					target_line = "RIG: Mirror %d offset %+d°" % [midx + 1, int(msteps[midx]) * 15]
				"vault_pillar", "vault_core":
					var vst: Dictionary = contraptions.call("_sync_resonance_readout")
					target_line = "RIG: Pillars %d / 3 harmonic lock" % int(vst["matched"])
				"founder_relic":
					var rdict: Dictionary = near_c.get("relic", {})
					target_line = "RELIC: %s" % str(rdict.get("title", "Founder Monument"))
	if target_line.is_empty():
		var npad := BLUEPRINTS_SCRIPT.nearest_pad(actor_pos)
		if not npad.is_empty():
			var peval := BLUEPRINTS_SCRIPT.evaluate_pad(str(npad["id"]), builder.graph, builder.sim_verified)
			target_line = "PAD: %s (%d parts)" % [str(npad["title"]), int(peval.get("parts_count", 0))]
		else:
			target_line = "RELIC: %s" % nearest_relic
	return "SURFACE: %s\nGRIP MODEL: %s  ·  SLOPE: %.1f°\nCONDUITS: %d/3 · RELICS: %d/10\n%s" % [
		surf_name, grip_est, slope_deg, conduit_n, CAMPAIGN_SCRIPT.discovered_relic_count(visited), target_line
	]

func _evaluate_nearby_invention_pads() -> void:
	if builder == null or quest == null:
		return
	var done := CAMPAIGN_SCRIPT.completed_map(story_flags, visited)
	# Workshop Pad -> Powered Axle Rig + Physics Sim
	if not bool(done.get("m1_workshop_bench", false)):
		var ws_eval := BLUEPRINTS_SCRIPT.evaluate_pad("workshop_pad", builder.graph, builder.sim_verified)
		if bool(ws_eval.get("ok", false)):
			story_flags["constructed"] = true
			if bool(story_flags.get("workshop", false)):
				quest.complete_mission("m1_workshop_bench", "Powered Axle Rig simulated cleanly on Workshop Invention Pad.")
			else:
				hud.notice("WORKSHOP RIG VERIFIED! Activate the Workshop Crystal [E] beside the door to finish Mission 01.")
	# Mill Pad alternate completion
	if bool(done.get("m3_ribbon_gorge", false)) and not bool(done.get("m4_millrace_gears", false)):
		var mill_eval := BLUEPRINTS_SCRIPT.evaluate_pad("mill_pad", builder.graph, builder.sim_verified)
		if bool(mill_eval.get("ok", false)):
			quest.complete_mission("m4_millrace_gears", "Simulated geared drive assembly on the Millrace Invention Pad.")
	# Foundry Hoist Pad
	if bool(done.get("m3_ribbon_gorge", false)) and not bool(done.get("m5_foundry_hoist", false)):
		var fd_eval := BLUEPRINTS_SCRIPT.evaluate_pad("foundry_pad", builder.graph, builder.sim_verified)
		if bool(fd_eval.get("ok", false)):
			quest.complete_mission("m5_foundry_hoist", "Anchored Hydraulic/Hinged Hoist simulated cleanly on Foundry Pad.")
	# Optional Vault Resonator Showcase
	if bool(done.get("m7_astral_orrery", false)) and not bool(visited.get("showcase.vault_pad", false)):
		var vp_eval := BLUEPRINTS_SCRIPT.evaluate_pad("vault_pad", builder.graph, builder.sim_verified)
		if bool(vp_eval.get("ok", false)):
			visited["showcase.vault_pad"] = true
			resources["energy"] = int(resources.get("energy", 0)) + 8
			resources["copper"] = int(resources.get("copper", 0)) + 8
			if audio != null:
				audio.play_cue("quest_chime")
			hud.notice("VAULT RESONATOR SHOWCASE VERIFIED! Bonus +8 Energy, +8 Copper!")

func _handle_contraption_interaction(target: Dictionary) -> void:
	if contraptions == null:
		return
	var done := CAMPAIGN_SCRIPT.completed_map(story_flags, visited)
	var kind := str(target.get("kind", ""))
	match kind:
		"mill_sluice", "mill_gear":
			var st: Dictionary = contraptions.call("cycle_mill_sluice") if kind == "mill_sluice" else contraptions.call("cycle_mill_gear")
			if audio != null:
				audio.play_cue("ui_confirm")
			hud.notice("MILLRACE · Sluice %d%% | %s · %.0f N·m (%s)" % [
				int(st.get("flow_pct", 0)), str(st.get("gear_name", "")), float(st.get("torque_nm", 0.0)), str(st.get("status", ""))
			])
			if bool(st.get("ok", false)) and quest != null:
				if bool(done.get("m3_ribbon_gorge", false)):
					quest.complete_mission("m4_millrace_gears", "Millrace calibrated to %d%% sluice & %s (%.0f N·m @ %.0f RPM)." % [
						int(st["flow_pct"]), str(st["gear_name"]), float(st["torque_nm"]), float(st["rpm"])
					])
				else:
					hud.notice("MILLRACE TUNED (%.0f N·m)! Prove Ribbon Bridge / River Ford (M3) first to energize Conduit #1." % float(st["torque_nm"]))
		"foundry_cw":
			var fst: Dictionary = contraptions.call("cycle_foundry_counterweight")
			if audio != null:
				audio.play_cue("load_pass" if bool(fst.get("ok", false)) else "ui_confirm")
			if bool(fst.get("ok", false)) and not bool(visited.get("contraption.foundry_balance", false)):
				visited["contraption.foundry_balance"] = true
				resources["alloy"] = mini(100000, int(resources.get("alloy", 0)) + 2)
				resources["copper"] = mini(100000, int(resources.get("copper", 0)) + 2)
				if engineering_journal != null:
					engineering_journal.add_field_note("foundry_balance", "Measured equilibrium: 240 kg at 2.0 m equals 320 kg crucible at 1.5 m (480 kg·m).", "tau = r x F", true)
				hud.notice("CRUCIBLE BALANCED (480 = 480 kg·m)! +2 Alloy, +2 Copper · Now build Hydraulic Hoist on Foundry Pad [B]!")
			else:
				hud.notice("COUNTERWEIGHT · %d kg @ 2.0 m (%.0f vs 480 kg·m) · %s" % [
					int(fst.get("cw_kg", 100)), float(fst.get("cw_moment", 200.0)), str(fst.get("status", ""))
				])
		"grove_solar", "grove_pump":
			var st: Dictionary = contraptions.call("cycle_solar_tilt") if kind == "grove_solar" else contraptions.call("cycle_pump_duty")
			if audio != null:
				audio.play_cue("ui_confirm")
			hud.notice("GROVE · Tilt %d° (%.0f W) | %s · Hyd %.0f%% | Pond %.0f%% · %s" % [
				int(st.get("tilt_deg", 0)), float(st.get("solar_watts", 0.0)), str(st.get("duty_name", "")),
				float(st.get("hydration_pct", 0.0)), float(st.get("pond_pct", 0.0)), str(st.get("status", ""))
			])
			if bool(st.get("ok", false)) and quest != null:
				if bool(done.get("m3_ribbon_gorge", false)):
					quest.complete_mission("m6_verdant_balance", "Living Grove equilibrium: %.0f%% hydration, %.0f%% pond reserve at %d° solar tilt." % [
						float(st["hydration_pct"]), float(st["pond_pct"]), int(st["tilt_deg"])
					])
				else:
					hud.notice("GROVE BALANCED! Open Windward Route (M3) first to energize Conduit #3.")
		"obs_mirror":
			var m_idx := int(target.get("index", 0))
			var st: Dictionary = contraptions.call("rotate_mirror", m_idx)
			var steps_arr: Array = contraptions.get("mirror_steps")
			var deg: int = int(steps_arr[m_idx]) * 15
			if audio != null:
				audio.play_cue("ui_confirm")
			hud.notice("HELIOSTAT MIRROR %d: %+d° offset (%d / 3 aligned)" % [m_idx + 1, deg, int(st.get("aligned_count", 0))])
			_check_observatory_unlock()
		"vault_pillar":
			var p_idx := int(target.get("index", 0))
			var st: Dictionary = contraptions.call("cycle_resonance_pillar", p_idx)
			var choices_arr: Array = contraptions.get("resonance_choices")
			var freqs_arr: Array = contraptions.get("RESONANCE_FREQS")
			var pitch_ratios: Array[float] = [1.0, 1.25, 1.5, 2.0]
			var freq_i: int = int(choices_arr[p_idx])
			var freq_str := str(freqs_arr[freq_i])
			if audio != null:
				audio.play_cue("quest_chime", "♪ HARMONIC RESONANCE — Pillar %d: %s" % [p_idx + 1, freq_str], pitch_ratios[clampi(freq_i, 0, 3)])
			hud.notice("RESONANCE PILLAR %d -> %s (%d / 3 harmonic locks)" % [
				p_idx + 1, freq_str, int(st.get("matched", 0))
			])
		"vault_core":
			var st: Dictionary = contraptions.call("_sync_resonance_readout")
			if bool(st.get("ok", false)) and bool(done.get("m7_astral_orrery", false)) and quest != null:
				quest.complete_mission("m8_sunken_loom", "Harmonized 330/220/440 Hz pillars and calibrated Founders' Master Loom Core.")
			else:
				hud.notice("MASTER CORE · %d / 3 Resonance Pillars locked. Consult Iona or Charter Stele (330 / 220 / 440 Hz)." % int(st.get("matched", 0)))
		"founder_relic":
			if quest != null and target.has("relic"):
				if not quest.discover_relic(target["relic"]):
					var rel: Dictionary = target["relic"]
					hud.notice("%s · %s" % [str(rel["title"]), str(rel["note"])])
				_sync_campaign_unlocks()
				_update_hud()

func _check_observatory_unlock() -> void:
	if contraptions == null or quest == null:
		return
	var done := CAMPAIGN_SCRIPT.completed_map(story_flags, visited)
	if bool(done.get("m7_astral_orrery", false)):
		return
	var guilds_done := bool(done.get("m4_millrace_gears", false)) and bool(done.get("m5_foundry_hoist", false)) and bool(done.get("m6_verdant_balance", false))
	var trials_ok := engineering_journal != null and engineering_journal.records.size() >= 2
	var obs_solved := bool(contraptions.get("observatory_solved"))
	if obs_solved and guilds_done and trials_ok:
		quest.complete_mission("m7_astral_orrery", "Triangulated 3 Heliostat Mirrors into Orrery Prism with >= 2 comparative trials logged; Sunken Vault Gate unsealed.")
	elif obs_solved:
		if not guilds_done:
			hud.notice("ORRERY BEAM LOCKED! Restore all 3 Act III Guild Conduits (Mill, Foundry, Grove) to power the Vault seal.")
		elif not trials_ok:
			hud.notice("ORRERY BEAM LOCKED! Finish at least 2 comparative Proving Grounds trials in [J] (%d / 2 logged)." % engineering_journal.records.size())

func _refresh_almanac_summary() -> void:
	_almanac_summary_cache = ""
	if not FileAccess.file_exists(ALMANAC_SAVE_PATH):
		_almanac_summary_cache = "Not yet opened ([F3] or Archive Portal at E 17, Z 16)."
		return
	var txt := FileAccess.get_file_as_string(ALMANAC_SAVE_PATH)
	var parsed: Variant = JSON.parse_string(txt)
	if not (parsed is Dictionary):
		return
	var qdict: Variant = parsed.get("quest_states", parsed.get("quests", {}))
	if qdict is Dictionary:
		var finished := 0
		for qk in qdict.keys():
			var row: Variant = qdict[qk]
			if (row is Dictionary and str(row.get("status", "")) == "completed") or (row is bool and bool(row)):
				finished += 1
		_almanac_summary_cache = "%d outer Almanac expeditions reconciled with measured field data." % finished
