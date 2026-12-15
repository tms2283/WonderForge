extends SceneTree

# Gate P3 GUI visual capture: Garage Torque Curve + Live Driving Force Vectors & Slip HUD
# Run: godot --path . --script res://tools/gui_capture_p3.gd -- --out=../.agent-reports/qa-p3

var out_dir: String = ""

func _initialize() -> void:
	out_dir = ProjectSettings.globalize_path("res://../.agent-reports/qa-p3")
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--out="):
			out_dir = arg.trim_prefix("--out=")
	DirAccess.make_dir_recursive_absolute(out_dir)
	call_deferred("_run")

func _wait_frames(n: int) -> void:
	for _i in range(n):
		await process_frame

func _snap(filename: String) -> void:
	await RenderingServer.frame_post_draw
	var tex := root.get_texture()
	if tex == null: return
	var img := tex.get_image()
	if img == null: return
	var path := out_dir.path_join(filename)
	img.save_png(path)
	print("Captured: ", path)

func _run() -> void:
	var scene: PackedScene = load("res://scenes/Main.tscn")
	var game := scene.instantiate()
	root.add_child(game)
	root.size = Vector2i(1280, 720)
	await _wait_frames(6)
	game.hud.toggle_help()
	await _wait_frames(3)

	# 1. Garage with Torque Curve preview (Torque + Climb selected)
	var cfg: Dictionary = game.rover.blueprint.duplicate(true)
	cfg["motor"] = "torque"
	cfg["gearbox"] = "climb"
	game.rover.apply_build(cfg)
	game._open_garage()
	await _wait_frames(5)
	await _snap("01_garage_torque_curve_720p.png")
	game.garage.close_garage()
	await _wait_frames(3)

	# 2. Proving grounds with Force Arrows & CoM overlay ON
	game._on_garage_trial(cfg, "Gate P3 Force Vector visual check")
	game.rover.set_force_overlay(true)
	game.rover.use_external_input = true
	game.rover.external_throttle = 1.0
	game.rover.external_steer = 0.25
	await _wait_frames(35)
	await _snap("02_rover_force_vectors_720p.png")

	# 3. 1080p Driving telemetry & Force Vectors
	root.size = Vector2i(1920, 1080)
	await _wait_frames(20)
	await _snap("03_rover_force_vectors_1080p.png")
	game.rover.use_external_input = false

	game.queue_free()
	await _wait_frames(2)
	print("WF P3 GUI CAPTURE COMPLETE")
	quit(0)
