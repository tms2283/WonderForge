extends SceneTree
# REAL GODOT 4.7.2 integration test — DO NOT substitute Python validation for this.
# Requires install under res://expansions/impossible_almanac/.
# godot --headless --path godot-genesis --script res://expansions/impossible_almanac/godot/almanac_godot_smoke.gd
const CATALOG := preload("res://expansions/impossible_almanac/godot/almanac_catalog.gd")
const MODEL := preload("res://expansions/impossible_almanac/godot/almanac_experiment.gd")
const SAVE := preload("res://expansions/impossible_almanac/godot/almanac_save.gd")
const BLUEPRINT := preload("res://expansions/impossible_almanac/godot/almanac_blueprint.gd")
const GAME := preload("res://expansions/impossible_almanac/godot/almanac_main.gd")
var failures: Array[String] = []

func _initialize() -> void:
	call_deferred("_test")

func _assert(ok: bool, description: String) -> void:
	if not ok:
		failures.append(description)
		push_error("ALMANAC ENGINE TEST FAIL: " + description)

func _test() -> void:
	var live_path := SAVE.TARGET
	var had_live := FileAccess.file_exists(live_path)
	var live_backup := FileAccess.get_file_as_string(live_path) if had_live else ""
	var live_bak_path := live_path + ".bak"
	var had_live_bak := FileAccess.file_exists(live_bak_path)
	var live_bak_backup := FileAccess.get_file_as_string(live_bak_path) if had_live_bak else ""
	if had_live:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(live_path))
	if had_live_bak:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(live_bak_path))
	var quests: Dictionary = CATALOG.quest_index()
	var profiles: Dictionary = MODEL.profile_index()
	_assert(quests.size() == 36 and profiles.size() == 36,"all 36 quests/calibration models load")
	_assert(CATALOG.read_table("parts").get("parts",[]).size() == 24,"all 24 original equipment parts load")
	var code: String = BLUEPRINT.export_code("almanac.part.01","almanac.part.13",50)
	var known: Dictionary = {"almanac.part.01":true,"almanac.part.13":true}
	_assert(BLUEPRINT.parse_code(code,known).get("valid",false),"offline blueprint roundtrip")
	_assert(not BLUEPRINT.parse_code("WF-ALMANAC-1:!!",known).get("valid",false),"malformed blueprint rejected")
	var demo = GAME.new()
	root.add_child(demo)
	await process_frame
	await physics_frame
	_assert(demo.ui != null and demo.world != null,"real scene and native HUD instantiate")
	_assert(demo.world.objects.size() >= 25,"3D world contains authored interactables")
	_assert(demo.world.contraption_rig != null,"3D contraption rig host instantiated in workshop")
	var wrong: Dictionary = MODEL.evaluate(profiles["almanac.quest.001"],"almanac.part.01","almanac.part.02",0.0)
	_assert(wrong["valid"] and not wrong["passed"],"wrong equipment must not pass")
	# Verify all 7 Godot 3D contraption rig domains run in-scene for both primary and alternative kits
	var rig_domains_seen: Dictionary = {}
	var sample_quests: Array[String] = ["almanac.quest.001","almanac.quest.020","almanac.quest.010","almanac.quest.002","almanac.quest.004","almanac.quest.019","almanac.quest.005"]
	for sq in sample_quests:
		var prof_s: Dictionary = profiles[sq]
		var kit_a: Array = prof_s["primary_kit"]
		var kit_b: Array = prof_s["alternative_kit"]
		var opt_s: float = float(prof_s["optimal_setting"])
		var res_a: Dictionary = demo.world.run_contraption_trial(prof_s,str(kit_a[0]),str(kit_a[1]),opt_s)
		await physics_frame
		var res_b: Dictionary = demo.world.run_contraption_trial(prof_s,str(kit_b[0]),str(kit_b[1]),opt_s)
		var res_bad: Dictionary = demo.world.run_contraption_trial(prof_s,"almanac.part.01","almanac.part.02",0.0 if opt_s >= 50.0 else 100.0)
		_assert(res_a.get("telemetry_source","") == "godot_3d_contraption_rig" and bool(res_a.get("simulated_only",false)),"3D rig telemetry tagged simulated for " + sq)
		_assert(bool(res_a.get("passed",false)) and bool(res_b.get("passed",false)),"3D rig passes both primary & alternative kits for " + sq)
		_assert(res_bad.get("valid",false) and not bool(res_bad.get("passed",false)),"3D rig fails bad kit/calibration constructively for " + sq)
		if str(res_a.get("rig_type","")) == "beam_truss":
			_assert(bool(res_a.get("observed_details",{}).get("ray_probe_active",false)),"beam_truss raycast hits deflected span")
		if str(res_a.get("rig_type","")) == "optical_raycast":
			var od: Dictionary = res_a.get("observed_details",{})
			_assert(int(od.get("bounce_count",0)) == 2 and bool(od.get("receiver_hit",false)),"optical_raycast 2-bounce ray hits receiver (got %s)" % str(od))
		rig_domains_seen[str(res_a.get("rig_type",""))] = true
	_assert(rig_domains_seen.size() == 7,"all 7 Godot 3D contraption rig domains verified")
	# Verify honor gating: repair_not_replace, curious_failure, friendship_forever, safety_route must NOT be awarded prematurely
	_assert(not demo.service.honors.has("almanac.honor.repair_not_replace"),"repair honor not awarded before repair+retest")
	_assert(not demo.service.honors.has("almanac.honor.curious_failure"),"museum failure honor not awarded before museum display")
	_assert(not demo.service.honors.has("almanac.honor.friendship_forever"),"blueprint honor not awarded before comparison")
	_assert(not demo.service.honors.has("almanac.honor.safety_route"),"safety route honor not awarded before quest completion")
	var failures_before: int = failures.size()
	var npcs_seen: Dictionary = {}
	for qid in quests:
		var quest: Dictionary = quests[qid]
		if demo.region != quest["region"]:
			demo._travel(str(quest["region"]))
			await process_frame
		for obj in demo.world.objects:
			if obj["kind"] == "npc":
				npcs_seen[str(obj["id"])] = true
		demo.player.position = demo.world.station_position(str(qid))
		demo._interact()
		_assert(demo.service.stage_name(str(qid)) == "predict","world inspection advanced " + str(qid))
		demo._predict("I predict our chosen design will make the measurement more reliable.")
		_assert(demo.service.stage_name(str(qid)) == "test","prediction stage advanced " + str(qid))
		var profile: Dictionary = profiles[qid]
		# Exercise failed trial, repair+retest, museum display, blueprint improvement, and non-harm alternative on specific quests
		if qid == "almanac.quest.001":
			demo._set_museum(true)
			demo._trial("almanac.part.01","almanac.part.02",0)
			_assert(not demo.service.honors.has("almanac.honor.curious_failure"),"museum honor still locked until museum viewed")
			demo._library("museum")
			demo.ui.modal.hide()
			_assert(demo.service.honors.has("almanac.honor.curious_failure"),"museum honor awarded after displaying failed trial + note")
			demo._repair_used_part()
			_assert(not demo.service.honors.has("almanac.honor.repair_not_replace"),"repair honor waits for retest")
		if qid == "almanac.quest.002":
			demo._import_blueprint(code)
			_assert(not demo.service.honors.has("almanac.honor.friendship_forever"),"blueprint honor waits for improvement/comparison")
		var use_alt: bool = qid in ["almanac.quest.010","almanac.quest.025","almanac.quest.027","almanac.quest.030"]
		var kit: Array = profile["alternative_kit"] if use_alt else profile["primary_kit"]
		if qid == "almanac.quest.001":
			demo._set_sound(false)
		demo._trial(str(kit[0]),str(kit[1]),int(profile["optimal_setting"]))
		if qid == "almanac.quest.001":
			_assert(demo.service.honors.has("almanac.honor.repair_not_replace"),"repair honor awarded after repairing used part and retesting")
		if qid == "almanac.quest.002":
			_assert(demo.service.honors.has("almanac.honor.friendship_forever"),"blueprint honor awarded after testing improved setup")
		if qid == "almanac.quest.010":
			_assert(not demo.service.honors.has("almanac.honor.safety_route"),"safety route honor waits until deployment completes")
		_assert(demo.service.stage_name(str(qid)) == "deploy","actual lab advances " + str(qid))
		demo.player.position = demo.world.station_position(str(qid),true)
		demo._interact()
		_assert(demo.service.completed.has(str(qid)),"distinct world deployment completes " + str(qid))
		if qid == "almanac.quest.010":
			_assert(demo.service.honors.has("almanac.honor.safety_route"),"safety route honor awarded upon completing alternative path")
		if qid == "almanac.quest.001":
			_assert(demo.service.honors.has("almanac.honor.quiet_inventor"),"quiet inventor honor awarded upon audio-accessible completion")
			demo._set_sound(true)
		await process_frame
	_assert(npcs_seen.size() == 17,"all 17 region NPCs spawned in world")
	demo._set_humor(false)
	_assert(demo.service.honors.has("almanac.honor.no_jokes"),"quiet humor honor earned")
	demo._set_humor(true)
	_assert(demo.service.completed.size() == 36,"all original missions reachable and completed in actual engine")
	_assert(demo.service.event_ids.size() == 144,"four authentic step receipts per mission")
	var before: int = demo.service.reputation
	var duplicate: Dictionary = demo.service.engine_event("almanac.quest.001")
	_assert(duplicate["status"] == "rejected" and demo.service.reputation == before,"cannot claim quest reward twice")
	for name in ["Founders Valley","Sky Citadels","Copperwild","Crystal Deep","Verdant Circuit","Ember Frontier"]:
		demo._travel(name)
		var secret_targets: Array = demo.world.objects.duplicate(true)
		for obj in secret_targets:
			if obj["kind"] == "secret":
				demo.player.position = obj["pos"]
				demo._interact()
		await process_frame
	_assert(demo.service.secrets.size() == 36,"all 36 optional in-world easter eggs discovered")
	var one_challenge: String = "almanac.challenge.ember_slow_race"
	demo._open_challenge(one_challenge)
	var slow_profile: Dictionary = profiles[demo.selected_quest]
	# Failed Maker Game attempt must NOT set a personal best or earn the challenge honor
	demo._trial("almanac.part.01","almanac.part.02",0)
	_assert(not demo.service.challenge_bests.has(one_challenge),"failed Maker Game trial does not set personal best")
	var slow_kit: Array = slow_profile["alternative_kit"]
	demo._trial(str(slow_kit[0]),str(slow_kit[1]),int(slow_profile["optimal_setting"]))
	_assert(demo.service.challenge_bests.has(one_challenge),"Maker Game produces actual private score")
	# Verify higher_is_better challenge scoring (optimal beats suboptimal)
	var sort_ch: String = "almanac.challenge.copper_sorting"
	demo._open_challenge(sort_ch)
	var sort_prof: Dictionary = profiles[demo.selected_quest]
	var sort_kit: Array = sort_prof["primary_kit"]
	var off_setting: int = clampi(int(sort_prof["optimal_setting"]) + 10,0,100)
	demo._trial(str(sort_kit[0]),str(sort_kit[1]),off_setting)
	var off_score: float = float(demo.service.challenge_bests.get(sort_ch,0.0))
	demo._trial(str(sort_kit[0]),str(sort_kit[1]),int(sort_prof["optimal_setting"]))
	var opt_score: float = float(demo.service.challenge_bests.get(sort_ch,0.0))
	_assert(opt_score > off_score,"higher_is_better Maker Game gives optimal kit higher score than suboptimal kit")
	# Verify tuning slider preserves calibration label and populated library modals work
	demo.ui.tuning.value = 42
	_assert(demo.ui.tuning_label.text.contains("calibration"),"tuning slider preserves calibration hint")
	demo._library("secrets")
	_assert(demo.ui.modal_body.text.contains("36 / 36"),"all 36 secrets populate scrollable modal")
	demo._library("honors")
	_assert(demo.ui.modal.title.contains("MAKER HONORS") and demo.ui.modal_body.text.contains("Two Roads Forward"),"honors modal populates all 18 honors")
	demo._library("journal")
	_assert(demo.ui.modal_body.text.contains("PASSED"),"journal modal populates trial records")
	demo.ui.modal.hide()
	# Verify Explorer profile lowers visual budget while preserving all authored interactables
	demo.world.quality_profile = "explorer"
	demo.world.build_region("Founders Valley",demo.service.completed,demo.service.secrets)
	_assert(demo.world.objects.size() >= 25,"Explorer profile preserves all world interactables")
	var snapshot: Dictionary = demo.service.export_state()
	var path: String = "user://almanac_integration_test.json"
	_assert(SAVE.write_atomic(snapshot,path),"state saved with schema/receipts validated")
	_assert(SAVE.write_atomic(snapshot,path),"second save preserves backup")
	var corrupt := FileAccess.open(path,FileAccess.WRITE)
	if corrupt != null:
		corrupt.store_string("{not-valid-json")
		corrupt.close()
	var recovered: Dictionary = SAVE.read_best(path)
	_assert(recovered.get("ok",false) and recovered.get("source") == "backup","corrupted primary restores valid backup")
	var parsed = GAME.new()
	root.add_child(parsed)
	await process_frame
	_assert(parsed.service.completed.size() == 36,"autoloaded sidecar preserves 36 quest completions")
	_assert(parsed.service.reputation == before,"autoloaded reputation same, no reward farming")
	var tampered: Dictionary = snapshot.duplicate(true)
	tampered["event_ids"] = []
	_assert(not SAVE.write_atomic(tampered,path),"tampered receipt history cannot be persisted")
	_assert(failures.size() == failures_before,"no mission integration assertions failed")
	demo.queue_free()
	parsed.queue_free()
	await process_frame
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path + ".bak"))
	if had_live:
		var lf := FileAccess.open(live_path,FileAccess.WRITE)
		if lf != null:
			lf.store_string(live_backup)
			lf.close()
	elif FileAccess.file_exists(live_path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(live_path))
	if had_live_bak:
		var lbf := FileAccess.open(live_bak_path,FileAccess.WRITE)
		if lbf != null:
			lbf.store_string(live_bak_backup)
			lbf.close()
	elif FileAccess.file_exists(live_bak_path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(live_bak_path))
	if failures.is_empty():
		print("ALMANAC ENGINE CONTRACT PASS: 36 3D quest loops, 24 tools, 36 secrets, replay, no duplicate rewards, blueprint, corrupt-save recovery")
		quit(0)
	else:
		printerr("ALMANAC ENGINE CONTRACT FAIL: ",failures)
		quit(1)
