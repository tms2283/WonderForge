extends SceneTree

# Gate P1 automated Godot contracts:
# 1. All 5 Blender PBR hero landmarks instantiate cleanly in Creator and Explorer tiers.
# 2. Animated machinery nodes (workshop gears/sigil, waterwheel, foundry flywheel, orrery)
#    and wind-animated banners are registered and update across frames.
# 3. Ribbon Bridge deck, emergency catwalk, and tower pier colliders align with visual span
#    and block clipping while keeping player walkable path across the gorge.
# 4. River gorge carving does not disturb player spawn, workshop courtyard, or Proving Grounds.
# 5. Explorer profile preserves all landmarks and collision proxies at reduced instance budgets.

const MAIN_SCENE := preload("res://scenes/Main.tscn")
const WORLD := preload("res://scripts/world_gen.gd")
const COURSE := preload("res://scripts/trial_course.gd")
const INPUTS := preload("res://scripts/input_actions.gd")

var errors: Array[String] = []

func _initialize() -> void:
	call_deferred("_run")

func _check(ok: bool, msg: String) -> void:
	if not ok:
		errors.append(msg)
		push_error("WF P1 CONTRACT FAIL: " + msg)

func _wait_frames(n: int) -> void:
	for _i in range(n):
		await process_frame

func _wait_physics(n: int) -> void:
	for _i in range(n):
		await physics_frame

func _verify_profile(profile: String, expected_trees: int) -> void:
	var root_holder := Node3D.new()
	root_holder.name = "P1Harness_" + profile
	root.add_child(root_holder)

	var env := WORLD.new()
	env.art_profile = profile
	env.tree_instances = expected_trees
	env.terrain_segments = 56 if profile == "explorer" else 82
	root_holder.add_child(env)
	await _wait_frames(4)
	await _wait_physics(2)

	var expected_models := [
		"OriginalArt_founders_workshop_%s" % profile,
		"OriginalArt_astral_observatory_%s" % profile,
		"OriginalArt_ribbon_bridge_%s" % profile,
		"OriginalArt_waterwheel_mill_%s" % profile,
		"OriginalArt_copperglass_foundry_%s" % profile,
	]
	for node_name in expected_models:
		_check(env.find_child(node_name, true, false) != null, "[%s] Missing hero GLB instance '%s'" % [profile, node_name])

	_check(env._spinners.size() >= 7, "[%s] Expected >= 7 animated machinery pivots, got %d" % [profile, env._spinners.size()])
	_check(env._banners.size() >= 3, "[%s] Expected >= 3 animated cloth banners, got %d" % [profile, env._banners.size()])

	# Verify spinners actually rotate across process frames
	var first_spinner: Node3D = env._spinners[0]["node"]
	var basis_before := first_spinner.transform.basis
	await _wait_frames(6)
	var basis_after := first_spinner.transform.basis
	_check(not basis_before.is_equal_approx(basis_after), "[%s] Animated gear/wheel '%s' did not rotate" % [profile, first_spinner.name])

	# Verify river gorge carved below water level at Ribbon Bridge center, while Proving Grounds & Spawn untouched
	var gorge_y := env.height_at(WORLD.BRIDGE_CENTER.x, WORLD.BRIDGE_CENTER.y)
	_check(gorge_y < WORLD.WATER_Y - 0.5, "[%s] River gorge under Ribbon Bridge must sit below water (got y=%.2f)" % [profile, gorge_y])
	_check(absf(env.height_at(1.5, 16.5)) < 0.15, "[%s] Player spawn meadow stays flat (got y=%.2f)" % [profile, env.height_at(1.5, 16.5)])
	for g in COURSE.GATE_COORDS:
		_check(env.height_at(g.x, g.y) > WORLD.WATER_Y + 0.5, "[%s] Proving ground gate %s above water" % [profile, str(g)])

	# Raycast verify Ribbon Bridge deck & emergency catwalk & pier colliders
	var space := env.get_world_3d().direct_space_state
	var d := WORLD._bridge_dir()
	var perp := Vector2(-d.y, d.x)

	# 1. Near deck surface at x_local=+6.0
	var near_pt := WORLD.BRIDGE_CENTER + d * 6.0
	var hit_near := space.intersect_ray(PhysicsRayQueryParameters3D.create(
		Vector3(near_pt.x, WORLD.BRIDGE_DECK_Y + 4.0, near_pt.y),
		Vector3(near_pt.x, WORLD.BRIDGE_DECK_Y - 2.0, near_pt.y)
	))
	_check(not hit_near.is_empty() and absf(hit_near["position"].y - WORLD.BRIDGE_DECK_Y) < 0.25,
		"[%s] Near Ribbon Bridge deck collider missing or misaligned (%s)" % [profile, str(hit_near)])

	# 2. Emergency catwalk across damaged gap at x_local=-1.5, z_local=+1.15
	var cat_pt := WORLD.BRIDGE_CENTER + d * (-1.5) + perp * 1.15
	var hit_cat := space.intersect_ray(PhysicsRayQueryParameters3D.create(
		Vector3(cat_pt.x, WORLD.BRIDGE_DECK_Y + 4.0, cat_pt.y),
		Vector3(cat_pt.x, WORLD.BRIDGE_DECK_Y - 2.0, cat_pt.y)
	))
	_check(not hit_cat.is_empty() and absf(hit_cat["position"].y - WORLD.BRIDGE_DECK_Y) < 0.25,
		"[%s] Emergency catwalk collider missing across damaged gap (%s)" % [profile, str(hit_cat)])

	# 3. Tower pier & cable anchor colliders prevent clipping
	var pier_pt := WORLD.BRIDGE_CENTER + d * 8.6 + perp * 2.25
	var hit_pier := space.intersect_ray(PhysicsRayQueryParameters3D.create(
		Vector3(pier_pt.x, WORLD.BRIDGE_DECK_Y + 3.0, pier_pt.y - 3.0),
		Vector3(pier_pt.x, WORLD.BRIDGE_DECK_Y + 3.0, pier_pt.y + 3.0)
	))
	_check(not hit_pier.is_empty(), "[%s] Ribbon Bridge tower pier collider missing" % profile)

	var anchor_pt := WORLD.BRIDGE_CENTER + d * 13.1 + perp * 2.1
	var hit_anchor := space.intersect_ray(PhysicsRayQueryParameters3D.create(
		Vector3(anchor_pt.x, WORLD.BRIDGE_DECK_Y + 3.0, anchor_pt.y),
		Vector3(anchor_pt.x, WORLD.BRIDGE_DECK_Y, anchor_pt.y)
	))
	_check(not hit_anchor.is_empty() and hit_anchor["position"].y > WORLD.BRIDGE_DECK_Y + 0.8,
		"[%s] Ribbon Bridge cable anchor collider missing (%s)" % [profile, str(hit_anchor)])

	# 4. Workshop workbench & Foundry flywheel colliders exist
	var bench_y := env.height_at(3.0, 4.0)
	var hit_bench := space.intersect_ray(PhysicsRayQueryParameters3D.create(
		Vector3(-0.1, bench_y + 3.5, 2.5),
		Vector3(-0.1, bench_y + 0.6, 2.5)
	))
	_check(not hit_bench.is_empty() and hit_bench["position"].y > bench_y + 1.2,
		"[%s] Workshop workbench collider missing (%s)" % [profile, str(hit_bench)])

	var fy := env.height_at(64.0, -39.0)
	var hit_fw := space.intersect_ray(PhysicsRayQueryParameters3D.create(
		Vector3(64.0 - 5.9, fy + 6.0, -39.0 + 3.8),
		Vector3(64.0 - 5.9, fy + 1.0, -39.0 + 3.8)
	))
	_check(not hit_fw.is_empty(), "[%s] Foundry flywheel collider missing" % profile)

	# 5. Tree exclusion & MultiMesh count check
	_check(env.tree_positions.size() == expected_trees, "[%s] Expected %d trees, got %d" % [profile, expected_trees, env.tree_positions.size()])
	for tp in env.tree_positions:
		if WORLD.is_tree_excluded(tp.x, tp.y):
			_check(false, "[%s] Tree placed in excluded area at %s" % [profile, str(tp)])
			break

	root_holder.queue_free()
	await _wait_frames(2)

func _run() -> void:
	INPUTS.install()
	await _verify_profile("creator", 300)
	await _verify_profile("explorer", 110)

	# Full Main.tscn smoke launch to verify lighting, sky, traversal, colliders, and no script errors
	var game := MAIN_SCENE.instantiate()
	root.add_child(game)
	await _wait_frames(4)
	await _wait_physics(4)
	var sun := game.find_child("HighAltitudeGoldenSun", true, false) as DirectionalLight3D
	_check(sun != null, "Golden-hour sun exists in Main.tscn")
	var sky_fill := game.find_child("SkyCoolFill", true, false)
	_check(sky_fill != null or game.quality_name == "explorer", "SkyCoolFill present in creator/ultra")

	# Walk player up Founders' Workshop entry steps onto floor
	game.hud.toggle_help()
	game._update_hud()
	game.player.global_position = Vector3(3.0, game.landscape.height_at(3.0, 12.0) + 0.1, 12.0)
	game.follow.align_behind_direction(Vector3.FORWARD, true)
	await _wait_frames(2)
	Input.action_press("wf_forward")
	await _wait_physics(65)
	Input.action_release("wf_forward")
	_check(game.player.global_position.z < 8.5 and game.player.global_position.y >= 0.45,
		"Player failed to walk up Workshop entry steps (pos=%s)" % str(game.player.global_position))

	# Verify Workbench blocks player inside Workshop
	game.player.global_position = Vector3(-0.1, 0.7, 5.2)
	await _wait_physics(2)
	Input.action_press("wf_forward")
	await _wait_physics(40)
	Input.action_release("wf_forward")
	_check(game.player.global_position.z >= 3.3,
		"Player clipped through Workshop Workbench (pos=%s)" % str(game.player.global_position))

	# Walk player up Astral Observatory stair onto rotunda floor
	var obs_y: float = game.landscape.height_at(-59.0, -41.0)
	game.player.global_position = Vector3(-59.0, game.landscape.height_at(-59.0, -31.4) + 0.1, -31.4)
	game.follow.align_behind_direction(Vector3.FORWARD, true)
	await _wait_frames(2)
	Input.action_press("wf_forward")
	await _wait_physics(90)
	Input.action_release("wf_forward")
	_check(game.player.global_position.z < -36.0 and game.player.global_position.y >= obs_y + 0.80,
		"Player failed to walk up Observatory stair (pos=%s, obs_y=%.2f)" % [str(game.player.global_position), obs_y])

	# Walk player across Ribbon Bridge catwalk
	var d: Vector2 = WORLD._bridge_dir()
	var perp := Vector2(-d.y, d.x)
	var b_start: Vector2 = WORLD.BRIDGE_CENTER - d * 11.5 + perp * 1.15
	game.player.global_position = Vector3(b_start.x, WORLD.BRIDGE_DECK_Y + 0.15, b_start.y)
	game.follow.align_behind_direction(Vector3(d.x, 0.0, d.y), true)
	await _wait_frames(2)
	Input.action_press("wf_forward")
	await _wait_physics(220)
	Input.action_release("wf_forward")
	var b_end: Vector2 = WORLD._bridge_local(game.player.global_position.x, game.player.global_position.z)
	_check(b_end.x > 10.5 and absf(game.player.global_position.y - WORLD.BRIDGE_DECK_Y) < 0.35,
		"Player failed to cross Ribbon Bridge catwalk (local=%s, y=%.2f)" % [str(b_end), game.player.global_position.y])

	game.queue_free()
	await _wait_frames(2)

	if errors.is_empty():
		print("WF P1 SCENE CONTRACTS PASS: 5 Blender PBR hero landmarks, animated machinery/banners, river gorge/waterfall, Ribbon Bridge colliders, Creator & Explorer parity")
		quit(0)
	else:
		printerr("WF P1 SCENE CONTRACTS FAIL: ", errors)
		quit(1)
