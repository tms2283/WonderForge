extends SceneTree

# Gate P2 GUI Screenshot Capture (run without --headless).
# Usage:
#   godot --path . --script res://tools/gui_capture_p2.gd -- --out=../.agent-reports/qa-p2 --quality=creator

var out_dir: String = ""
var quality_tag: String = "creator"

func _initialize() -> void:
	out_dir = ProjectSettings.globalize_path("res://../.agent-reports/qa-p2")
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

func _wait_physics(n: int) -> void:
	for _i in range(n):
		await physics_frame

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

func _aim_camera_at(game: Node, cam_pos: Vector3, target: Vector3) -> void:
	game.follow.set_process(false)
	game.follow.camera.global_position = cam_pos
	game.follow.camera.look_at(target, Vector3.UP)

func _run() -> void:
	var scene: PackedScene = load("res://scenes/Main.tscn")
	var game := scene.instantiate()
	root.add_child(game)
	await _wait_frames(8)

	# Dismiss splash
	game.hud.toggle_help()
	game._update_hud()
	await _wait_frames(4)

	# Move player out of center courtyard view and open Build Mode
	game.player.global_position = Vector3(-4.0, game.landscape.height_at(-4.0, 18.0) + 0.2, 18.0)
	game.builder.set_active(true)
	game._update_hud()

	# Place a Stone Footing anchored in courtyard at (3.0, gy + 0.15, 14.0)
	var gy: float = game.landscape.height_at(3.0, 14.0)
	game.builder.select_catalog_part("struct.foundation")
	game.builder.ghost.global_position = Vector3(3.0, gy + 0.8, 14.0)
	game.builder.preview_legal = true
	game._try_place_part()
	await _wait_physics(3)

	# Aim at top socket of Stone Footing with Electric Motor to capture snap preview + socket markers
	game.builder.select_catalog_part("power.motor")
	_aim_camera_at(game, Vector3(5.6, gy + 2.3, 16.4), Vector3(3.0, gy + 0.92, 14.0))
	await _wait_frames(4)
	game.builder.update_aim(game.get_viewport(), game.resources)
	game.hud.set_build_feedback(game.builder.aim_status, game.builder.preview_legal, game.builder.why_not)
	game._update_hud()
	await _wait_frames(4)
	await _snap("01_build_mode_catalog_sockets_%s_720p.png" % quality_tag)

	# Place the Electric Motor on top of Stone Footing
	game._try_place_part()
	await _wait_physics(3)

	# Attach a Rotor onto Electric Motor's +Z axle socket
	game.builder.select_catalog_part("vehicle.rotor")
	_aim_camera_at(game, Vector3(3.1, gy + 1.4, 16.2), Vector3(3.0, gy + 1.2, 14.25))
	await _wait_frames(3)
	game.builder.update_aim(game.get_viewport(), game.resources)
	game._try_place_part()
	await _wait_physics(3)

	# Attach a Hinge on +X side of Stone Footing, and Timber Beam on Hinge's swinging leaf
	game.builder.select_catalog_part("motion.hinge")
	_aim_camera_at(game, Vector3(6.2, gy + 1.0, 14.0), Vector3(3.9, gy + 0.8, 14.0))
	await _wait_frames(3)
	game.builder.update_aim(game.get_viewport(), game.resources)
	game._try_place_part()
	await _wait_physics(3)

	game.builder.select_catalog_part("struct.beam.wood")
	_aim_camera_at(game, Vector3(6.8, gy + 1.0, 14.0), Vector3(4.5, gy + 0.8, 14.0))
	await _wait_frames(3)
	game.builder.update_aim(game.get_viewport(), game.resources)
	game._try_place_part()
	await _wait_physics(3)

	# Capture "WHY NOT?" incompatible socket diagnostic: aim wheel.small (axle) at Timber Beam (stud)
	game.builder.select_catalog_part("wheel.small")
	_aim_camera_at(game, Vector3(5.5, gy + 2.4, 15.8), Vector3(5.5, gy + 0.8, 14.0))
	await _wait_frames(4)
	game.builder.update_aim(game.get_viewport(), game.resources)
	game.hud.set_build_feedback(game.builder.aim_status, game.builder.preview_legal, game.builder.why_not)
	game._update_hud()
	await _wait_frames(4)
	await _snap("02_build_mode_why_not_%s_720p.png" % quality_tag)

	# Frame the complete built machine in Edit Mode before physics simulation
	game.builder.select_catalog_part("power.battery")
	_aim_camera_at(game, Vector3(6.8, gy + 2.8, 18.2), Vector3(4.1, gy + 0.9, 14.0))
	await _wait_frames(4)
	game.builder.update_aim(game.get_viewport(), game.resources)
	game.hud.set_build_feedback(game.builder.aim_status, game.builder.preview_legal, game.builder.why_not)
	game._update_hud()
	await _wait_frames(4)
	await _snap("03_machine_edit_before_sim_%s_720p.png" % quality_tag)

	# Press P / start real Godot physics simulation (rotor spins, hinged beam swings under gravity!)
	game._toggle_machine_simulation()
	await _wait_physics(32)
	await _wait_frames(4)
	await _snap("04_machine_live_sim_%s_720p.png" % quality_tag)

	# 1080p capture with MachineGraph inspection toast
	root.size = Vector2i(1920, 1080)
	game._show_assembly_scan()
	await _wait_physics(20)
	await _wait_frames(4)
	await _snap("05_machine_live_sim_%s_1080p.png" % quality_tag)

	game.queue_free()
	await _wait_frames(2)
	print("WF P2 GUI CAPTURE COMPLETE (", quality_tag, ")")
	quit(0)
