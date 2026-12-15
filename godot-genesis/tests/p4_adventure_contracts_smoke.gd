extends SceneTree

# Gate P4 Automated Godot Engine Contracts:
# 1. Grounded NPCs (Orrin at Workshop, Maeve at Ribbon Bridge) + context prompts + offline DialogueModal
# 2. Constructive Load Test failure (empty gap, single beam, disconnected beams) without wiping parts
# 3. Valid connected bridge span -> Freight Cart crosses -> world changes (SPAN RESTORED, Windward Gate OPEN)
# 4. Journal field_notes persistence + SaveGuard F5/F9 save/reload restoration
# 5. Alternate River Ford Detour colliders & non-contradictory flags (ford_detour_crossed=true, bridge_repaired=false)
# 6. Original AudioDirector WAV streams + HUD visual captions

const MAIN_SCENE := preload("res://scenes/Main.tscn")
const WORLD := preload("res://scripts/world_gen.gd")
const INPUTS := preload("res://scripts/input_actions.gd")

var errors: Array[String] = []

func _initialize() -> void:
	call_deferred("_run")

func _check(ok: bool, msg: String) -> void:
	if not ok:
		errors.append(msg)
		push_error("WF P4 CONTRACT FAIL: " + msg)

func _wait_frames(n: int) -> void:
	for _i in range(n):
		await process_frame

func _wait_physics(n: int) -> void:
	for _i in range(n):
		await physics_frame

func _run() -> void:
	INPUTS.install()

	# Back up user journal & save before testing so we leave user data untouched
	var journal_path := "user://genesis_engineering_journal_v1.json"
	var j_backup := ""
	var had_journal := FileAccess.file_exists(journal_path)
	if had_journal:
		j_backup = FileAccess.get_file_as_string(journal_path)
		DirAccess.remove_absolute(ProjectSettings.globalize_path(journal_path))

	var save_path := "user://genesis_save_v1.json"
	var save_backups := {}
	for suf in ["", ".bak", ".tmp"]:
		var sp := save_path + str(suf)
		if FileAccess.file_exists(sp):
			save_backups[sp] = FileAccess.get_file_as_string(sp)
			DirAccess.remove_absolute(ProjectSettings.globalize_path(sp))

	root.size = Vector2i(1280, 720)
	var game := MAIN_SCENE.instantiate()
	root.add_child(game)
	await _wait_frames(5)
	await _wait_physics(3)
	game.hud.toggle_help()
	await _wait_frames(2)

	# 1. AudioDirector WAV streams & visual captions
	_check(game.audio != null and game.audio._streams.size() == 6, "AudioDirector loaded all 6 procedural WAV cues (got %d)" % (game.audio._streams.size() if game.audio != null else 0))
	game.audio.play_cue("socket_click")
	await _wait_frames(2)
	_check(game.hud.caption_panel.visible and game.hud.caption_label.text.contains("SOCKET CLICK"), "Audio cue displays accessible HUD caption")

	# 2. Workshop & Ribbon Bridge crystal beacons discover cleanly (not hijacked by Orrin/Maeve)
	var ws_beacon_pos: Vector3 = game.landscape.landmarks[0]["position"]
	game.player.global_position = ws_beacon_pos + Vector3(0.0, 0.1, 1.2)
	await _wait_physics(2)
	_check(game.hud.context_hud.visible and game.hud.context_label.text.contains("WORKSHOP"), "Standing at Founders' Workshop crystal prompts Workshop discovery (got '%s')" % game.hud.context_label.text)
	game._interact()
	await _wait_frames(2)
	_check(bool(game.story_flags["workshop"]) and bool(game.story_flags["beacon"]), "Founders' Workshop beacon discovers cleanly at its crystal")

	var rb_beacon_pos: Vector3 = game.landscape.landmarks[1]["position"]
	game.player.global_position = rb_beacon_pos + Vector3(0.0, 0.1, 0.8)
	await _wait_physics(2)
	_check(game.hud.context_hud.visible and game.hud.context_label.text.contains("RIBBON BRIDGE"), "Standing at Ribbon Bridge crystal prompts Ribbon Bridge discovery instead of Maeve (got '%s')" % game.hud.context_label.text)
	game._interact()
	await _wait_frames(2)
	_check(bool(game.visited.get("The Ribbon Bridge", false)), "Ribbon Bridge crystal discovers cleanly")

	# 2B. NPC spawns, colliders, context prompts, and dialogue modal (Orrin & Maeve)
	_check(game.quest.orrin_npc != null and game.quest.maeve_npc != null, "Orrin and Maeve NPCs spawned in Founders' Valley")
	_check(game.quest.orrin_npc.find_child("NPCCollider", true, false) != null, "Orrin has grounded collider")
	_check(game.quest.maeve_npc.find_child("NPCCollider", true, false) != null, "Maeve has grounded collider")

	game.player.global_position = game.quest.orrin_npc.global_position + Vector3(0.0, 0.2, 2.2)
	await _wait_physics(2)
	_check(game.hud.context_hud.visible and game.hud.context_label.text.contains("ORRIN"), "Approaching Orrin displays Talk prompt")
	game._interact()
	await _wait_frames(2)
	_check(game.dialogue.active and not game.player.interaction_enabled, "Orrin dialogue opens and locks player movement")
	game._on_dialogue_choice("orrin_tip")
	await _wait_frames(2)
	_check(not game.dialogue.active and game.player.interaction_enabled, "Closing Orrin dialogue restores player movement")

	# Move to Maeve at Ribbon Bridge
	game.player.global_position = game.quest.maeve_npc.global_position + Vector3(0.0, 0.2, 2.0)
	await _wait_physics(2)
	_check(game.hud.context_hud.visible and game.hud.context_label.text.contains("MAEVE"), "Approaching Maeve displays Talk prompt")
	var pre_timber := int(game.resources["timber"])
	game._interact()
	await _wait_frames(2)
	_check(game.dialogue.active and bool(game.story_flags["met_maeve"]) and bool(game.story_flags["kit_granted"]), "Maeve dialogue opens and grants bridge repair kit")
	_check(int(game.resources["timber"]) == pre_timber + 6, "Maeve repair kit grants +6 Timber once")
	game._on_dialogue_choice("maeve_hyp_connected")
	await _wait_frames(2)
	_check(game.engineering_journal.field_notes.size() >= 1, "Hypothesis logged to Maker Journal field_notes")

	# Re-talking to Maeve must NOT duplicate kit reward
	game._interact()
	await _wait_frames(2)
	game._on_dialogue_choice("maeve_ford_hint")
	await _wait_frames(2)
	_check(int(game.resources["timber"]) == pre_timber + 6, "Re-talking to Maeve does not exploit kit reward")

	# 3. Constructive Load Test Failure checks (empty, single, disconnected, hole at abutment, airborne stack, catwalk-only)
	var eval_empty: Dictionary = game.quest.trigger_load_test(true)
	_check(not bool(eval_empty["ok"]) and not bool(game.story_flags["bridge_repaired"]), "Empty gap fails load test constructively")
	_check(game.hud.caption_label.text.contains("CREAK"), "Failed load test emits timber creak caption")

	# Place 1 single beam in gap -> must fail (under-supported) and NOT wipe the part
	game.builder.set_active(true)
	game.builder.select_catalog_part("struct.beam.wood")
	var beam_rot := Basis(Vector3.UP, game.landscape._bridge_yaw)
	game.builder.ghost.global_transform = Transform3D(beam_rot, game.landscape.bridge_local_to_world(Vector3(-1.65, 0.0, -0.75)))
	game.builder.preview_legal = true
	_check(game.builder.place(), "Placed single beam in gap")
	await _wait_physics(2)
	var eval_one: Dictionary = game.quest.trigger_load_test(true)
	_check(not bool(eval_one["ok"]) and str(eval_one["reason"]).contains("UNDER-SUPPORTED"), "Single beam rejected as under-supported (%s)" % str(eval_one["reason"]))
	_check(game.builder.placed.size() == 1, "Constructive failure preserves player assembly")

	# Shifted 2-beam group leaving 1.6m hole at near abutment [-3.9 .. -2.3] -> must fail
	game.builder.clear_parts()
	game.builder.select_catalog_part("struct.beam.wood")
	for bx in [-1.3, 0.7]:
		game.builder.ghost.global_transform = Transform3D(beam_rot, game.landscape.bridge_local_to_world(Vector3(bx, 0.0, -0.75)))
		game.builder.preview_legal = true
		game.builder.place()
	await _wait_physics(2)
	var eval_hole: Dictionary = game.quest.trigger_load_test(true)
	_check(not bool(eval_hole["ok"]) and str(eval_hole["reason"]).contains("SPAN TOO SHORT"), "Span leaving abutment hole fails constructively (%s)" % str(eval_hole["reason"]))

	# Catwalk-only span (z_local=+1.5) -> must fail
	game.builder.clear_parts()
	game.builder.select_catalog_part("struct.beam.wood")
	for bx in [-3.65, -1.65, 0.35]:
		game.builder.ghost.global_transform = Transform3D(beam_rot, game.landscape.bridge_local_to_world(Vector3(bx, 0.0, 1.5)))
		game.builder.preview_legal = true
		game.builder.place()
	await _wait_physics(2)
	var eval_catwalk: Dictionary = game.quest.trigger_load_test(true)
	_check(not bool(eval_catwalk["ok"]) and str(eval_catwalk["reason"]).contains("WRONG LANE"), "Catwalk-only span rejected constructively (%s)" % str(eval_catwalk["reason"]))

	# Airborne vertical stack (y_local=+1.2) -> must fail
	game.builder.clear_parts()
	game.builder.select_catalog_part("struct.beam.wood")
	for bx in [-3.65, -1.65, 0.35]:
		game.builder.ghost.global_transform = Transform3D(beam_rot, game.landscape.bridge_local_to_world(Vector3(bx, 1.2, -0.75)))
		game.builder.preview_legal = true
		game.builder.place()
	await _wait_physics(2)
	var eval_air: Dictionary = game.quest.trigger_load_test(true)
	_check(not bool(eval_air["ok"]), "Airborne span 1.2m above deck rejected constructively")

	# Replace with 2 disconnected beams (far apart in Z) -> must fail
	game.builder.clear_parts()
	game.builder.select_catalog_part("struct.beam.wood")
	game.builder.ghost.global_transform = Transform3D(beam_rot, game.landscape.bridge_local_to_world(Vector3(-3.4, 0.0, -1.6)))
	game.builder.preview_legal = true
	_check(game.builder.place(), "Placed disconnected beam A")
	game.builder.ghost.global_transform = Transform3D(beam_rot, game.landscape.bridge_local_to_world(Vector3(0.1, 0.0, 1.6)))
	game.builder.preview_legal = true
	_check(game.builder.place(), "Placed disconnected beam B")
	await _wait_physics(2)
	var eval_disc: Dictionary = game.quest.trigger_load_test(true)
	_check(not bool(eval_disc["ok"]) and not bool(game.story_flags["windward_unlocked"]), "Disconnected beams fail load test constructively")

	# 3B. Verify WindwardRouteGate physically blocks passage BEFORE repair/ford
	var gate_space: PhysicsDirectSpaceState3D = game.landscape.get_world_3d().direct_space_state
	var gate_y_off: float = game.landscape.windward_gate_bar.get_parent().position.y
	var gate_from: Vector3 = game.landscape.bridge_local_to_world(Vector3(14.5, gate_y_off + 1.2, 0.0))
	var gate_to: Vector3 = game.landscape.bridge_local_to_world(Vector3(18.0, gate_y_off + 1.2, 0.0))
	var gate_hit: Dictionary = gate_space.intersect_ray(PhysicsRayQueryParameters3D.create(gate_from, gate_to))
	_check(not gate_hit.is_empty() and (gate_hit["collider"] as Node).name == "WindwardGateBarrierCollider", "Locked WindwardRouteGate physically blocks passage via WindwardGateBarrierCollider (got %s)" % str(gate_hit))

	# 4. Interactive 15-deg Q rotation + update_aim() + socket snap across Ribbon Bridge gap
	game.builder.clear_parts()
	game.builder.select_catalog_part("struct.beam.wood")
	game.builder.yaw_steps = 0
	for _q in range(10):
		game.builder.rotate_ghost() # 10 * 15 deg = 150 deg (matches Ribbon Bridge +148.8 deg)
	game.follow.set_process(false)
	var deck_aim: Vector3 = game.landscape.bridge_local_to_world(Vector3(-4.2, 0.0, -0.75))
	game.follow.camera.global_position = deck_aim + Vector3(0.0, 3.0, 0.0)
	game.follow.camera.look_at(deck_aim, Vector3.FORWARD)
	game.builder.update_aim(game.get_viewport(), game.resources)
	_check(game.builder.preview_legal, "Interactive aim on near deck edge with 15-deg Q rotation is legal (%s)" % game.builder.why_not)
	_check(game.builder.place(), "Interactive aim placed beam 1 on near deck")
	await _wait_physics(2)
	for _snap_idx in range(3):
		var last_beam := game.builder.parts_root.get_child(game.builder.parts_root.get_child_count() - 1) as Node3D
		var b_fwd: Vector3 = game.landscape.bridge_local_to_world(Vector3(1.0, 0.0, 0.0)) - game.landscape.bridge_local_to_world(Vector3(0.0, 0.0, 0.0))
		var socket_pt := last_beam.global_position + last_beam.global_transform.basis * Vector3(1.0, 0.0, 0.0)
		if (last_beam.global_transform.basis * Vector3(1.0, 0.0, 0.0)).dot(b_fwd) < 0.0:
			socket_pt = last_beam.global_position + last_beam.global_transform.basis * Vector3(-1.0, 0.0, 0.0)
		game.follow.camera.global_position = socket_pt + b_fwd * 1.6 + Vector3(0.0, 0.25, 0.0)
		game.follow.camera.look_at(socket_pt, Vector3.UP)
		game.builder.update_aim(game.get_viewport(), game.resources)
		_check(game.builder.preview_legal and game.builder.why_not.contains("SNAPPED"), "Interactive aim snaps beam %d end-to-end across gap (%s)" % [_snap_idx + 2, game.builder.why_not])
		_check(game.builder.place(), "Interactive aim placed snapped beam %d" % (_snap_idx + 2))
		await _wait_physics(2)
	game.builder.set_active(false)
	game.follow.set_process(true)
	await _wait_physics(2)

	var pre_pass_alloy := int(game.resources["alloy"])
	var eval_pass: Dictionary = game.quest.trigger_load_test(false)
	_check(bool(eval_pass["ok"]), "Connected 2-beam span validates (%s)" % str(eval_pass["reason"]))
	# Step physics frames until animated Freight Cart finishes crossing (~2.5s -> ~160 frames at 60Hz)
	for _f in range(180):
		await _wait_physics(1)
		if bool(game.story_flags["bridge_repaired"]):
			break

	_check(bool(game.story_flags["bridge_repaired"]) and bool(game.story_flags["bridge_load_passed"]) and bool(game.story_flags["windward_unlocked"]),
		"Animated Freight Cart crossing completes bridge repair & Windward unlock")
	_check(int(game.resources["alloy"]) == pre_pass_alloy + 8, "Bridge repair grants +8 Alloy reward")
	_check(game.landscape.bridge_restored_deck.visible, "Restored bridge span mesh & collider became visible")
	_check(game.landscape.bridge_status_label.text.contains("RESTORED"), "Bridge sign updated to SPAN RESTORED")
	_check(game.landscape.windward_gate_label.text.contains("OPEN"), "Windward Gate sign updated to OPEN FOR TRADE")
	_check(game.landscape.windward_gate_bar.rotation.x < -0.5, "Windward Gate barrier bar lifted open")
	await _wait_physics(2)
	var gate_open_hit: Dictionary = gate_space.intersect_ray(PhysicsRayQueryParameters3D.create(gate_from, gate_to))
	_check(gate_open_hit.is_empty(), "Unlocked WindwardRouteGate disables barrier collider cleanly (hit=%s)" % str(gate_open_hit))
	_check(game.hud.caption_label.text.to_lower().contains("passed"), "Load test pass emitted accessible audio caption")

	# Journal modal includes field observations
	game._show_trial_journal()
	await _wait_frames(2)
	_check(game.hud.is_journal_open() and game.hud.journal_body.text.contains("FOUNDERS' VALLEY FIELD OBSERVATIONS"), "Maker Journal renders field observations")
	game.hud.close_journal()
	await _wait_frames(2)

	# 5. Save / Reload quest & world persistence via SaveGuard
	var saved_hash: String = str(game.builder.graph.canonical_hash())
	game._save_game()
	_check(FileAccess.file_exists(save_path), "Saved Gate P4 state via SaveGuard")
	game.builder.clear_parts()
	game.story_flags["bridge_repaired"] = false
	game.story_flags["windward_unlocked"] = false
	game.quest.sync_world_from_flags()
	_check(not game.landscape.bridge_restored_deck.visible, "World visuals reset before reload check")
	game._load_game()
	await _wait_frames(2)
	_check(bool(game.story_flags["bridge_repaired"]) and bool(game.story_flags["windward_unlocked"]), "Save/reload restored P4 quest flags")
	_check(game.landscape.bridge_restored_deck.visible and game.landscape.windward_gate_bar.rotation.x < -0.5, "Save/reload restored bridge deck & Windward Gate visuals")
	_check(game.builder.graph.canonical_hash() == saved_hash, "Save/reload preserved exact MachineGraph hash")

	game.queue_free()
	await _wait_frames(3)

	# 6. Alternate River Ford Detour path on fresh Main.tscn (no bridge repair -> non-contradictory flags)
	var game_ford := MAIN_SCENE.instantiate()
	root.add_child(game_ford)
	await _wait_frames(4)
	await _wait_physics(3)
	game_ford.hud.toggle_help()
	await _wait_frames(2)

	# Raycast check River Ford stepping stone collider exists
	var space: PhysicsDirectSpaceState3D = game_ford.landscape.get_world_3d().direct_space_state
	var ford_hit: Dictionary = space.intersect_ray(PhysicsRayQueryParameters3D.create(Vector3(-33.5, 4.0, 3.0), Vector3(-33.5, -3.0, 3.0)))
	_check(not ford_hit.is_empty() and ford_hit["position"].y > WORLD.WATER_Y + 0.1, "River Ford stepping stone collider sits above water (%s)" % str(ford_hit))

	# Move player across to Windward Ford Landing
	game_ford.player.global_position = game_ford.landscape.ford_far_landing + Vector3(0.0, 0.4, 0.0)
	await _wait_physics(4)
	_check(bool(game_ford.story_flags["ford_detour_crossed"]) and bool(game_ford.story_flags["windward_unlocked"]), "Reaching Windward Ford Landing unlocks Windward Route via alternate ford")
	_check(not bool(game_ford.story_flags["bridge_repaired"]), "Ford detour keeps bridge_repaired=false (no contradictory flags)")
	_check(game_ford.landscape.windward_gate_bar.rotation.x < -0.5, "Ford detour visually opens Windward Gate")

	game_ford.queue_free()
	await _wait_frames(2)

	# Restore backups cleanly
	if had_journal:
		var jf := FileAccess.open(journal_path, FileAccess.WRITE)
		jf.store_string(j_backup)
		jf.close()
	elif FileAccess.file_exists(journal_path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(journal_path))

	for suf in ["", ".bak", ".tmp"]:
		var sp := save_path + str(suf)
		if save_backups.has(sp):
			var fh := FileAccess.open(sp, FileAccess.WRITE)
			fh.store_string(str(save_backups[sp]))
			fh.close()
		elif FileAccess.file_exists(sp):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(sp))

	if errors.is_empty():
		print("WF P4 ADVENTURE CONTRACTS PASS: NPCs Orrin & Maeve, dialogue, constructive load fail, connected span crossing, Windward unlock, Ford detour, SaveGuard persistence, Journal notes, AudioDirector & captions")
		quit(0)
	else:
		printerr("WF P4 ADVENTURE CONTRACTS FAIL: ", errors)
		quit(1)
