extends SceneTree

# Gate P4 GUI visual capture: Orrin & Maeve NPCs, Dialogue Modal, Damaged vs Repaired Ribbon Bridge, Freight Cart Crossing, Journal Field Notes
# Run: godot --path . --script res://tools/gui_capture_p4.gd -- --out=../.agent-reports/qa-p4

var out_dir: String = ""

func _initialize() -> void:
	out_dir = ProjectSettings.globalize_path("res://../.agent-reports/qa-p4")
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--out="):
			out_dir = arg.trim_prefix("--out=")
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
	if tex == null: return
	var img := tex.get_image()
	if img == null: return
	var path := out_dir.path_join(filename)
	img.save_png(path)
	print("Captured: ", path)

func _run() -> void:
	var journal_path := "user://genesis_engineering_journal_v1.json"
	var had_journal := FileAccess.file_exists(journal_path)
	var j_backup := FileAccess.get_file_as_string(journal_path) if had_journal else ""
	if had_journal:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(journal_path))

	var scene: PackedScene = load("res://scenes/Main.tscn")
	var game := scene.instantiate()
	root.add_child(game)
	root.size = Vector2i(1280, 720)
	await _wait_frames(6)
	game.hud.toggle_help()
	await _wait_frames(3)

	# 1. Orrin at Founders' Workshop + Dialogue Modal
	game.player.global_position = game.quest.orrin_npc.global_position + Vector3(0.0, 0.1, 3.0)
	game.follow.align_behind_direction(Vector3.FORWARD, true)
	await _wait_frames(4)
	game.quest.open_orrin_dialogue()
	await _wait_frames(4)
	await _snap("01_orrin_workshop_dialogue_720p.png")
	game.dialogue.close_dialogue()
	await _wait_frames(3)

	# 2. Maeve at Damaged Ribbon Bridge + Freight Cart + Audio Caption
	game.player.global_position = game.quest.maeve_npc.global_position + Vector3(2.2, 0.2, 2.5)
	game.follow.set_process(false)
	game.follow.camera.global_position = game.landscape.bridge_local_to_world(Vector3(-18.5, 4.4, -7.2))
	game.follow.camera.look_at(game.landscape.bridge_local_to_world(Vector3(-2.5, 1.0, 0.0)), Vector3.UP)
	game.audio.play_cue("bridge_creak")
	await _wait_frames(5)
	await _snap("02_maeve_damaged_bridge_720p.png")

	# 3. Repaired Bridge Span + Freight Cart Crossing + Windward Gate OPEN
	game.builder.set_active(true)
	game.builder.select_catalog_part("struct.beam.wood")
	var beam_rot := Basis(Vector3.UP, game.landscape._bridge_yaw)
	for bx in [-3.65, -1.65, 0.35]:
		game.builder.ghost.global_transform = Transform3D(beam_rot, game.landscape.bridge_local_to_world(Vector3(bx, 0.0, -0.75)))
		game.builder.preview_legal = true
		game.builder.place()
	game.builder.set_active(false)
	game.quest.trigger_load_test(true)
	game.landscape.set_freight_cart_local_x(-1.4, 0.0)
	game.follow.camera.global_position = game.landscape.bridge_local_to_world(Vector3(7.5, 4.6, -9.2))
	game.follow.camera.look_at(game.landscape.bridge_local_to_world(Vector3(0.0, 1.0, 0.0)), Vector3.UP)
	await _wait_frames(6)
	await _snap("03_bridge_repaired_cart_crossing_720p.png")

	# 4. 1080p Maker Journal with Field Observations
	root.size = Vector2i(1920, 1080)
	await _wait_frames(4)
	game._show_trial_journal()
	await _wait_frames(4)
	await _snap("04_journal_field_notes_1080p.png")
	game.hud.close_journal()

	game.queue_free()
	await _wait_frames(2)
	if had_journal:
		var jf := FileAccess.open(journal_path, FileAccess.WRITE)
		jf.store_string(j_backup)
		jf.close()
	elif FileAccess.file_exists(journal_path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(journal_path))
	print("WF P4 GUI CAPTURE COMPLETE")
	quit(0)
