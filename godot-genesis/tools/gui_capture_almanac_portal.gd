extends SceneTree

# Gate A2 GUI capture: Founders' Valley Almanac Archive Portal + Integrated Almanac + Return to Genesis
var out_dir: String = ""

func _initialize() -> void:
	out_dir = ProjectSettings.globalize_path("res://../.agent-reports/qa-almanac-integrated")
	DirAccess.make_dir_recursive_absolute(out_dir)
	call_deferred("_run")

func _wait_frames(n: int) -> void:
	for _i in range(n):
		await process_frame

func _snap(filename: String) -> void:
	await RenderingServer.frame_post_draw
	var tex := root.get_texture()
	if tex == null:
		return
	var img := tex.get_image()
	if img == null:
		return
	var path := out_dir.path_join(filename)
	img.save_png(path)
	print("Captured: ", path)

func _run() -> void:
	var backups := {}
	for p in ["user://genesis_save_v1.json", "user://genesis_save_v1.json.bak", "user://impossible_almanac_progress_v2.json", "user://impossible_almanac_progress_v2.json.bak"]:
		var ex := FileAccess.file_exists(p)
		backups[p] = {"exists": ex, "data": FileAccess.get_file_as_string(p) if ex else ""}
		if ex:
			DirAccess.remove_absolute(ProjectSettings.globalize_path(p))

	DisplayServer.window_set_size(Vector2i(1280, 720))
	change_scene_to_file("res://scenes/Main.tscn")
	await _wait_frames(6)
	var genesis := current_scene
	genesis.hud.toggle_help()
	await _wait_frames(3)

	# 1. Stand near Almanac Field Archive Portal
	genesis.player.global_position = genesis.landscape.almanac_portal_pos + Vector3(0.0, 0.0, 2.4)
	genesis.follow.align_behind_direction(Vector3.FORWARD, true)
	await _wait_frames(6)
	await _snap("01_genesis_almanac_portal_720p.png")

	# 2. Enter Almanac via portal
	genesis._interact()
	await _wait_frames(6)
	var almanac := current_scene
	almanac.ui.set_visible_tablet(true)
	almanac._refresh()
	await _wait_frames(4)
	await _snap("02_integrated_almanac_field_book_720p.png")

	# 3. Return to Genesis cleanly
	almanac._return_to_genesis()
	await _wait_frames(8)
	await _snap("03_returned_to_genesis_resumed_720p.png")

	if current_scene != null:
		current_scene.queue_free()
	await _wait_frames(2)
	if Engine.has_meta("wf_resume_from_almanac"):
		Engine.remove_meta("wf_resume_from_almanac")
	for p in backups.keys():
		var info: Dictionary = backups[p]
		if bool(info["exists"]):
			var f := FileAccess.open(p, FileAccess.WRITE)
			if f != null:
				f.store_string(str(info["data"]))
				f.close()
		elif FileAccess.file_exists(p):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(p))
	print("WF A2 INTEGRATED GUI CAPTURE COMPLETE")
	quit(0)
