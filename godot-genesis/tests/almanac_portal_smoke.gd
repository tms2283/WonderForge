extends SceneTree

# Gate A2 Integration Round-Trip Smoke Test:
# Genesis -> Almanac Portal / F3 (with modal lock check) -> Almanac play & sidecar save -> Return to Genesis resume + F9 restore.
# Run: godot --headless --path godot-genesis --script res://tests/almanac_portal_smoke.gd

const SAVE_GUARD := preload("res://scripts/save_guard.gd")
const ALMANAC_SAVE := preload("res://expansions/impossible_almanac/godot/almanac_save.gd")
const ALMANAC_EXP := preload("res://expansions/impossible_almanac/godot/almanac_experiment.gd")

var failures: Array[String] = []
var _backups: Dictionary = {}

func _initialize() -> void:
	call_deferred("_run")

func _check(cond: bool, desc: String) -> void:
	if not cond:
		failures.append(desc)
		push_error("ALMANAC PORTAL SMOKE FAIL: " + desc)

func _wait_frames(n: int) -> void:
	for _i in range(n):
		await process_frame

func _backup_files(paths: Array[String]) -> void:
	for p in paths:
		var exists := FileAccess.file_exists(p)
		_backups[p] = {"exists": exists, "data": FileAccess.get_file_as_string(p) if exists else ""}
		if exists:
			DirAccess.remove_absolute(ProjectSettings.globalize_path(p))

func _restore_files() -> void:
	for p in _backups.keys():
		var info: Dictionary = _backups[p]
		if bool(info["exists"]):
			var f := FileAccess.open(p, FileAccess.WRITE)
			if f != null:
				f.store_string(str(info["data"]))
				f.close()
		elif FileAccess.file_exists(p):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(p))

func _run() -> void:
	var tracked: Array[String] = [
		"user://genesis_save_v1.json",
		"user://genesis_save_v1.json.bak",
		"user://impossible_almanac_progress_v2.json",
		"user://impossible_almanac_progress_v2.json.bak",
	]
	_backup_files(tracked)
	if Engine.has_meta("wf_resume_from_almanac"):
		Engine.remove_meta("wf_resume_from_almanac")

	var err := change_scene_to_file("res://scenes/Main.tscn")
	_check(err == OK, "Main.tscn loads via change_scene_to_file")
	await _wait_frames(5)

	var genesis := current_scene
	_check(genesis != null and genesis.get("landscape") != null, "Genesis Main scene active")
	_check(genesis.landscape.almanac_portal_pos.length_squared() > 1.0, "Almanac Field Archive Portal spawned in Founders' Valley")

	# 1. Modal lock check: F3 must NOT leave Genesis while Welcome Splash is open
	_check(genesis.hud.splash.visible, "Welcome splash starts visible")
	var f3_ev := InputEventKey.new()
	f3_ev.keycode = KEY_F3
	f3_ev.pressed = true
	genesis._unhandled_input(f3_ev)
	await _wait_frames(2)
	_check(current_scene == genesis, "F3 respects splash modal lock")

	# 2. Dismiss splash and walk to Almanac portal
	genesis.hud.toggle_help()
	await _wait_frames(2)
	genesis.player.global_position = genesis.landscape.almanac_portal_pos + Vector3(0.0, 0.0, 2.2)
	await _wait_frames(2)
	var nearest: Dictionary = genesis._resolve_nearest_interactable()
	_check(str(nearest.get("category", "")) == "almanac_portal", "Portal interaction detected within radius")

	# Mutate Genesis state so we can verify persistence across scene swap & F9
	genesis.resources["timber"] = 42
	var saved_pos: Vector3 = genesis.player.global_position

	# 3. Enter Almanac via portal interaction (_interact -> _enter_almanac)
	genesis._interact()
	await _wait_frames(5)

	var almanac := current_scene
	_check(almanac != null and almanac.get("service") != null and almanac.get("world") != null, "Switched cleanly to AlmanacMain scene")
	var gen_save := SAVE_GUARD.read_best("user://genesis_save_v1.json")
	_check(bool(gen_save.get("ok", false)), "Genesis v1 save written before entering Almanac")

	# 4. Play inside Almanac: observe -> predict -> fail test -> pass test -> deploy -> find secret
	var qid := "almanac.quest.001"
	almanac.player.position = almanac.world.station_position(qid)
	almanac._interact()
	_check(almanac.service.stage_name(qid) == "predict", "Almanac quest 001 observed")
	almanac._predict("I predict triangular cross-bracing reduces midspan deflection.")
	_check(almanac.service.stage_name(qid) == "test", "Almanac quest 001 prediction recorded")

	var profiles := ALMANAC_EXP.profile_index()
	var prof: Dictionary = profiles[qid]
	# Wrong parts fail forward without blocking retry
	almanac._trial("almanac.part.01", "almanac.part.02", 0)
	_check(almanac.service.stage_name(qid) == "test", "Failed experiment keeps test stage open")
	# Passing kit
	var kit: Array = prof["primary_kit"]
	almanac._trial(str(kit[0]), str(kit[1]), int(prof["optimal_setting"]))
	_check(almanac.service.stage_name(qid) == "deploy", "Valid experiment advances to deploy")
	almanac.player.position = almanac.world.station_position(qid, true)
	almanac._interact()
	_check(almanac.service.completed.has(qid), "Quest 001 completed in integrated Almanac")

	# Discover one optional secret
	for obj in almanac.world.objects:
		if obj["kind"] == "secret":
			almanac.player.position = obj["pos"]
			almanac._interact()
			break
	_check(almanac.service.secrets.size() == 1, "Optional secret discovered in integrated Almanac")

	# 5. Return to Genesis
	almanac._return_to_genesis()
	await _wait_frames(6)

	var resumed := current_scene
	_check(resumed != null and resumed.get("landscape") != null, "Returned cleanly to Genesis Main scene")
	_check(not resumed.hud.splash.visible, "Returned Genesis auto-dismisses welcome splash on resume")
	_check(resumed.player.interaction_enabled and resumed.follow.controls_enabled, "Returned Genesis restores player & camera controls")
	_check(int(resumed.resources.get("timber", 0)) == 42, "Returned Genesis resumes saved timber=42")
	_check(resumed.player.global_position.distance_to(saved_pos) < 0.25, "Returned Genesis resumes player position at portal")

	# 6. Verify F9 restore and Almanac v2 sidecar integrity
	resumed.resources["timber"] = 99
	resumed._load_game()
	_check(int(resumed.resources.get("timber", 0)) == 42, "F9 restore reloads saved Genesis state")

	var alm_save := ALMANAC_SAVE.read_best("user://impossible_almanac_progress_v2.json")
	_check(bool(alm_save.get("ok", false)), "Almanac v2 sidecar save intact after return")
	var alm_completed: Array = alm_save.get("data", {}).get("completed", [])
	_check(alm_completed.has(qid), "Almanac v2 sidecar preserves completed quest 001")

	# 7. Verify F3 while driving ForgeRover stays in Genesis with helpful notice
	resumed.rover.driving = true
	resumed._unhandled_input(f3_ev)
	await _wait_frames(2)
	_check(current_scene == resumed, "F3 while driving ForgeRover stays in Genesis")
	_check(resumed.hud.toast_label.text.contains("Disembark ForgeRover"), "F3 while driving displays disembark notice")
	resumed.rover.driving = false

	# 8. Verify F3 from active + simulating build mode stops sim, saves MachineGraph, and restores on return
	resumed.builder.set_active(true)
	resumed.builder.ghost.global_position = Vector3(4.0, resumed.landscape.height_at(4.0, 14.0) + 0.5, 14.0)
	resumed.builder.preview_legal = true
	resumed._try_place_part()
	var placed_before: int = resumed.builder.placed.size()
	_check(placed_before >= 1, "Placed structural part before F3 simulation test")
	resumed._toggle_machine_simulation()
	_check(resumed.builder.simulating, "Machine simulation active before F3")
	resumed._unhandled_input(f3_ev)
	await _wait_frames(5)
	_check(current_scene != null and current_scene.get("service") != null, "F3 shortcut opens Almanac even from active simulating build mode")
	_check(current_scene.service.completed.has(qid), "Re-entering Almanac autoloads saved v2 sidecar")

	# 9. Return to Genesis again and verify MachineGraph persisted and build mode is reset
	current_scene._return_to_genesis()
	await _wait_frames(6)
	var resumed2 := current_scene
	_check(resumed2 != null and resumed2.get("builder") != null, "Returned second time to Genesis")
	_check(not resumed2.builder.active and not resumed2.builder.simulating, "Build & simulation mode cleanly reset on return")
	_check(resumed2.builder.placed.size() == placed_before, "MachineGraph placed parts preserved across simulating F3 transition")

	if current_scene != null:
		current_scene.queue_free()
	await _wait_frames(2)
	if Engine.has_meta("wf_resume_from_almanac"):
		Engine.remove_meta("wf_resume_from_almanac")
	_restore_files()

	if failures.is_empty():
		print("ALMANAC PORTAL SMOKE PASS: modal lock, portal & F3 entry, Almanac mission/secret, v2 sidecar, Genesis resume & F9 restore")
		quit(0)
	else:
		printerr("ALMANAC PORTAL SMOKE FAIL: ", failures)
		quit(1)
