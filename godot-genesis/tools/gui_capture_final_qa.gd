extends SceneTree

# Final Gate P6 / A3 GUI Capture: Genesis + Almanac (Creator & Explorer, 720p & 1080p).
var out_dir: String = ""

func _initialize() -> void:
	out_dir = ProjectSettings.globalize_path("res://../.agent-reports/qa-final")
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
	var is_explorer := false
	for arg in OS.get_cmdline_user_args():
		if arg == "--quality=explorer":
			is_explorer = true

	var backups := {}
	for p in ["user://genesis_save_v1.json", "user://genesis_save_v1.json.bak", "user://impossible_almanac_progress_v2.json", "user://impossible_almanac_progress_v2.json.bak"]:
		var ex := FileAccess.file_exists(p)
		backups[p] = {"exists": ex, "data": FileAccess.get_file_as_string(p) if ex else ""}
		if ex:
			DirAccess.remove_absolute(ProjectSettings.globalize_path(p))

	DisplayServer.window_set_size(Vector2i(1280, 720))

	if is_explorer:
		change_scene_to_file("res://expansions/impossible_almanac/scenes/AlmanacMain.tscn")
		await _wait_frames(8)
		var alm_exp := current_scene
		alm_exp.player.position = Vector3(-4.0, 0.0, 4.0)
		await _wait_frames(6)
		await _snap("08_almanac_explorer_720p.png")
		if current_scene != null:
			current_scene.queue_free()
		await _wait_frames(2)
	else:
		change_scene_to_file("res://scenes/Main.tscn")
		await _wait_frames(6)
		var genesis := current_scene
		genesis.hud.toggle_help()
		await _wait_frames(3)
		genesis.player.global_position = genesis.landscape.almanac_portal_pos + Vector3(0.0, 0.0, 2.4)
		genesis.follow.align_behind_direction(Vector3.FORWARD, true)
		await _wait_frames(6)
		await _snap("01_genesis_valley_creator_720p.png")

		genesis._interact()
		await _wait_frames(8)
		var almanac := current_scene
		almanac.player.position = Vector3(-4.5, 0.0, 3.5)
		await _wait_frames(6)
		await _snap("02_almanac_founders_valley_world_creator_720p.png")

		# Run optical raycast contraption test in Founders Valley (quest 004)
		almanac._choose_quest("almanac.quest.004")
		almanac.player.position = almanac.world.station_position("almanac.quest.004")
		var prof4: Dictionary = almanac.profiles["almanac.quest.004"]
		var kit4: Array = prof4["primary_kit"]
		almanac.ui.reset_part_selection(str(kit4[0]), str(kit4[1]), int(prof4["optimal_setting"]))
		almanac._update_preview()
		almanac.world.run_contraption_trial(prof4, str(kit4[0]), str(kit4[1]), float(prof4["optimal_setting"]), almanac.service.repaired_parts, almanac.service.tested_parts)
		almanac.player.position = almanac.world.contraption_rig.global_position + Vector3(0.0, 0.0, 3.2)
		almanac.camera.global_position = almanac.world.contraption_rig.global_position + Vector3(0.0, 5.4, 7.2)
		almanac.camera.look_at(almanac.world.contraption_rig.global_position + Vector3(0.0, 1.4, 0.0))
		await _wait_frames(4)
		await _snap("03_almanac_contraption_rig_optical_raycast_720p.png")

		# Open Field Book at 720p and test quest 001 + repair + trial output
		almanac._choose_quest("almanac.quest.001")
		almanac.player.position = almanac.world.station_position("almanac.quest.001")
		almanac._interact()
		almanac._predict("I predict triangular cross-bracing lowers midspan deflection under load.")
		var prof1: Dictionary = almanac.profiles["almanac.quest.001"]
		var kit1: Array = prof1["primary_kit"]
		almanac.ui.reset_part_selection(str(kit1[0]), str(kit1[1]), int(prof1["optimal_setting"]))
		almanac._trial(str(kit1[0]), str(kit1[1]), int(prof1["optimal_setting"]))
		almanac._repair_used_part()
		almanac.ui.set_visible_tablet(true)
		almanac._refresh()
		await _wait_frames(4)
		await _snap("04_almanac_field_book_rig_test_720p.png")

		var lab_scroll: ScrollContainer = almanac.ui.trial_button.get_parent().get_parent() as ScrollContainer
		if lab_scroll != null:
			lab_scroll.scroll_vertical = 9999
			await _wait_frames(3)
			await _snap("04b_almanac_field_book_lab_bottom_720p.png")
			lab_scroll.scroll_vertical = 0

		almanac._library("honors")
		await _wait_frames(4)
		await _snap("05_almanac_honors_modal_720p.png")
		almanac.ui.modal.hide()
		await _wait_frames(2)

		DisplayServer.window_set_size(Vector2i(1920, 1080))
		await _wait_frames(4)
		await _snap("06_almanac_field_book_1080p.png")

		almanac.ui.set_visible_tablet(false)
		almanac._travel("Ember Frontier")
		almanac.player.position = Vector3(-3.0, 0.0, 4.0)
		await _wait_frames(6)
		await _snap("07_almanac_ember_frontier_1080p.png")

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
	print("WF FINAL QA CAPTURE COMPLETE")
	quit(0)
