extends SceneTree

# Gate P1 GUI Screenshot Capture (run without --headless).
# Usage:
#   godot --path . --script res://tools/gui_capture_p1.gd -- --out=../.agent-reports/qa-p1 --quality=creator
#   godot --path . --script res://tools/gui_capture_p1.gd -- --out=../.agent-reports/qa-p1 --quality=explorer

var out_dir: String = ""
var quality_tag: String = "creator"

func _initialize() -> void:
	out_dir = ProjectSettings.globalize_path("res://../.agent-reports/qa-p1")
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--out="):
			out_dir = arg.trim_prefix("--out=")
		elif arg.begins_with("--quality="):
			quality_tag = arg.trim_prefix("--quality=").to_lower()
	DirAccess.make_dir_recursive_absolute(out_dir)
	call_deferred("_run")

func _wait_frames(n: int) -> void:
	for _i in range(n):
		await process_frame

func _snap(filename: String) -> void:
	await RenderingServer.frame_post_draw
	var tex := root.get_texture()
	if tex == null:
		printerr("No viewport texture for ", filename)
		return
	var img := tex.get_image()
	if img == null:
		printerr("No image for ", filename)
		return
	var path := out_dir.path_join(filename)
	img.save_png(path)
	print("Captured: ", path, " (", img.get_width(), "x", img.get_height(), ")")

func _frame_vista(game: Node, cam_pos: Vector3, look_target: Vector3) -> void:
	game.follow.set_process(false)
	game.follow.camera.global_position = cam_pos
	game.follow.camera.look_at(look_target, Vector3.UP)

func _run() -> void:
	var scene: PackedScene = load("res://scenes/Main.tscn")
	var game := scene.instantiate()
	root.add_child(game)
	await _wait_frames(8)

	# Dismiss splash so we capture the live golden-hour Founders' Valley hero shot
	game.hud.toggle_help()
	game._update_hud()
	await _wait_frames(10)
	await _snap("01_opening_hero_%s_720p.png" % quality_tag)

	# Elevated 60m Founders' Valley overview (Workshop + Ribbon Bridge + Waterfall + Observatory)
	_frame_vista(game, Vector3(14.0, 14.5, 34.0), Vector3(-16.0, 2.0, -14.0))
	await _wait_frames(6)
	await _snap("02_valley_overview_%s_720p.png" % quality_tag)

	# Ribbon Bridge & Turquoise Gorge + Waterwheel Mill + Cliff Waterfall
	_frame_vista(game, Vector3(-13.5, 4.6, 4.2), Vector3(-26.0, 0.4, -14.0))
	await _wait_frames(6)
	await _snap("03_ribbon_bridge_gorge_%s_720p.png" % quality_tag)

	# Founders' Workshop interior gears, workbench & crane
	_frame_vista(game, Vector3(-1.8, 2.8, 12.2), Vector3(2.2, 2.5, -1.2))
	await _wait_frames(6)
	await _snap("04_workshop_interior_%s_720p.png" % quality_tag)

	if quality_tag != "explorer":
		# Astral Observatory & Orrery
		_frame_vista(game, Vector3(-44.0, 9.0, -25.0), Vector3(-59.0, 7.5, -41.0))
		await _wait_frames(6)
		await _snap("05_observatory_%s_720p.png" % quality_tag)

		# Copperglass Foundry
		_frame_vista(game, Vector3(48.0, 11.5, -21.0), Vector3(64.0, 5.5, -39.0))
		await _wait_frames(6)
		await _snap("06_foundry_%s_720p.png" % quality_tag)

		# 1080p Hero Shot (restore camera rig)
		root.size = Vector2i(1920, 1080)
		game.follow.set_process(true)
		await _wait_frames(8)
		await _snap("07_opening_hero_%s_1080p.png" % quality_tag)

		# Proving Grounds Rover 1080p
		var cfg: Dictionary = game.rover.blueprint.duplicate(true)
		game._on_garage_trial(cfg, "Gate P1 Proving Grounds Check")
		await _wait_frames(15)
		await _snap("08_proving_grounds_%s_1080p.png" % quality_tag)

	game.queue_free()
	await _wait_frames(2)
	print("WF P1 GUI CAPTURE COMPLETE (", quality_tag, ")")
	quit(0)
