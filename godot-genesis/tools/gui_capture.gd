extends SceneTree

# Real-renderer GUI verification & screenshot capture (run without --headless).
# Usage: godot --path . --script res://tools/gui_capture.gd -- --out=../.agent-reports/qa-baseline

var out_dir: String = ""

func _initialize() -> void:
	out_dir = ProjectSettings.globalize_path("res://../.agent-reports/qa-baseline")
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

func _run() -> void:
	var scene: PackedScene = load("res://scenes/Main.tscn")
	var game := scene.instantiate()
	root.add_child(game)
	await _wait_frames(6)
	await _snap("01_opening_splash_720p.png")

	# Dismiss splash
	game.hud.toggle_help()
	game._update_hud()
	await _wait_frames(6)
	await _snap("02_founders_valley_720p.png")

	# Open Garage
	game._open_garage()
	await _wait_frames(4)
	await _snap("03_garage_720p.png")
	game.garage.close_garage()
	await _wait_frames(3)

	# Build Mode
	game.builder.set_active(true)
	game._update_hud()
	await _wait_frames(20)
	await _snap("04_build_mode_720p.png")
	game.builder.set_active(false)
	game._update_hud()
	await _wait_frames(3)

	# ORBIT Mentor
	game._open_mentor()
	await _wait_frames(4)
	await _snap("05_orbit_720p.png")
	game.mentor.toggle()
	await _wait_frames(3)

	# Start Rover Proving Grounds trial
	var cfg: Dictionary = game.rover.blueprint.duplicate(true)
	game._on_garage_trial(cfg, "Baseline verification run")
	await _wait_frames(20)
	await _snap("06_rover_proving_grounds_720p.png")

	# Journal Modal (with sample comparison if empty, or real record)
	if game.engineering_journal.records.is_empty():
		game.hud.open_journal(game.engineering_journal.compare_last_two(), game.engineering_journal.records)
	else:
		game._show_trial_journal()
	await _wait_frames(4)
	await _snap("09_journal_720p.png")
	game.hud.close_journal()
	await _wait_frames(3)

	# Test 1920x1080 resize on Garage and HUD
	root.size = Vector2i(1920, 1080)
	await _wait_frames(4)
	await _snap("07_rover_1080p.png")
	game._open_garage()
	await _wait_frames(4)
	await _snap("08_garage_1080p.png")

	game.queue_free()
	await _wait_frames(2)
	print("WF GUI CAPTURE COMPLETE")
	quit(0)
