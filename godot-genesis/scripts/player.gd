extends CharacterBody3D
class_name GenesisPlayer

# Sculpted articulated adventurer rig + responsive platforming & terrain movement.
const RIG_BUILDER := preload("res://scripts/character_rig_builder.gd")

const SPEED: float = 7.2
const SPRINT_SPEED: float = 11.4
const JUMP_SPEED: float = 9.4
const GRAVITY_UP: float = 22.0
const GRAVITY_DOWN: float = 34.0
const COYOTE_TIME_S: float = 0.14
const JUMP_BUFFER_S: float = 0.14

var camera_node: Camera3D
var model: Node3D
var facing: Vector3 = Vector3.FORWARD
var interaction_enabled: bool = true

var torso: Node3D
var head_pivot: Node3D
var left_leg: Node3D
var right_leg: Node3D
var left_knee: Node3D
var right_knee: Node3D
var left_arm: Node3D
var right_arm: Node3D
var left_elbow: Node3D
var right_elbow: Node3D
var cloak: Node3D
var cloak_mid: Node3D
var cloak_tip: Node3D
var shadow_disc: MeshInstance3D

var walking_phase: float = 0.0
var idle_clock: float = 0.0
var _coyote_timer: float = 0.0
var _jump_buffer: float = 0.0
var _was_on_floor: bool = true
var _land_squash: float = 0.0
var _prev_yaw: float = 0.0

func _build_contact_shadow() -> void:
	var disc := QuadMesh.new()
	disc.size = Vector2(1.1, 1.1)
	disc.orientation = QuadMesh.FACE_Y
	var sh := Shader.new()
	sh.code = """
shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled;
void fragment() {
	vec2 d = UV * 2.0 - 1.0;
	float r = dot(d, d);
	float alpha = smoothstep(1.0, 0.08, r) * 0.42;
	ALBEDO = vec3(0.05, 0.09, 0.11);
	ALPHA = alpha;
}
"""
	var sm := ShaderMaterial.new()
	sm.shader = sh
	shadow_disc = MeshInstance3D.new()
	shadow_disc.name = "GroundContactShadow"
	shadow_disc.mesh = disc
	shadow_disc.material_override = sm
	shadow_disc.position = Vector3(0.0, 0.04, 0.0)
	add_child(shadow_disc)

func _ready() -> void:
	name = "Inventor_Adventurer"
	floor_snap_length = 0.48
	floor_max_angle = deg_to_rad(52.0)
	floor_stop_on_slope = true
	floor_block_on_wall = true

	var shape := CapsuleShape3D.new()
	shape.radius = 0.36
	shape.height = 1.75
	var collider := CollisionShape3D.new()
	collider.shape = shape
	collider.position.y = 0.875
	add_child(collider)

	var rig := RIG_BUILDER.build_adventurer_rig({
		"coat": Color("3b6472"),
		"shirt": Color("e2d5bc"),
		"apron": Color("9b6444"),
		"trouser": Color("31434e"),
		"leather": Color("4e382b"),
		"skin": Color("dfb48d"),
		"hair": Color("483024"),
		"brass": Color("d8a354"),
		"cape": Color("b55842"),
		"eye": Color("346368"),
		"goggle_lens": Color("6bd1c6"),
		"has_cape": true,
		"has_goggles": true,
	})
	model = rig["root"]
	model.name = "SculptedInventorCharacter"
	add_child(model)
	torso = rig["torso"]
	head_pivot = rig["head"]
	left_leg = rig["left_leg"]
	right_leg = rig["right_leg"]
	left_knee = rig["left_knee"]
	right_knee = rig["right_knee"]
	left_arm = rig["left_arm"]
	right_arm = rig["right_arm"]
	left_elbow = rig["left_elbow"]
	right_elbow = rig["right_elbow"]
	cloak = rig["cloak"]
	cloak_mid = rig["cloak_mid"]
	cloak_tip = rig["cloak_tip"]

	_build_contact_shadow()

func _physics_process(delta: float) -> void:
	if not interaction_enabled:
		velocity.x = 0.0
		velocity.z = 0.0
		if not is_on_floor():
			velocity.y -= GRAVITY_DOWN * clampf(delta, 0.001, 0.05)
			move_and_slide()
		else:
			velocity.y = 0.0
		return
	var dt := clampf(delta, 0.001, 0.05)
	idle_clock += dt

	var on_floor := is_on_floor()
	if on_floor:
		if not _was_on_floor and velocity.y < -3.0:
			_land_squash = clampf(-velocity.y / 16.0, 0.08, 0.24)
		_coyote_timer = COYOTE_TIME_S
	else:
		_coyote_timer = maxf(0.0, _coyote_timer - dt)
	_was_on_floor = on_floor

	if Input.is_action_just_pressed("wf_jump"):
		_jump_buffer = JUMP_BUFFER_S
	else:
		_jump_buffer = maxf(0.0, _jump_buffer - dt)

	# Gravity & responsive jump-cut
	if not on_floor:
		var g := GRAVITY_UP if velocity.y > 0.0 else GRAVITY_DOWN
		velocity.y -= g * dt
		if velocity.y > 2.5 and Input.is_action_just_released("wf_jump"):
			velocity.y *= 0.56

	if _jump_buffer > 0.0 and _coyote_timer > 0.0:
		velocity.y = JUMP_SPEED
		_jump_buffer = 0.0
		_coyote_timer = 0.0
		_land_squash = -0.10
		floor_snap_length = 0.0
	elif on_floor:
		floor_snap_length = 0.48

	var move_axis := Input.get_vector("wf_left", "wf_right", "wf_backward", "wf_forward")
	var direction := Vector3.ZERO
	if camera_node != null:
		var forward := -camera_node.global_transform.basis.z
		forward.y = 0.0
		forward = forward.normalized()
		var right := camera_node.global_transform.basis.x
		right.y = 0.0
		right = right.normalized()
		direction = (right * move_axis.x + forward * move_axis.y)
		if direction.length_squared() > 1.0:
			direction = direction.normalized()
	else:
		direction = Vector3(move_axis.x, 0.0, -move_axis.y)
		if direction.length_squared() > 1.0:
			direction = direction.normalized()

	var sprinting := Input.is_action_pressed("wf_sprint")
	var wading := global_position.y < -0.78 and on_floor
	var water_drag := 0.82 if wading else 1.0
	var target_speed := (SPRINT_SPEED if sprinting else SPEED) * water_drag
	var target_vel := direction * target_speed
	var horiz_vel := Vector2(velocity.x, velocity.z)
	var target_horiz := Vector2(target_vel.x, target_vel.z)

	var accel := 36.0 if on_floor else 14.0
	if target_horiz.length_squared() < 0.01:
		accel = 32.0 if on_floor else 6.0
	elif horiz_vel.length_squared() > 0.2 and horiz_vel.normalized().dot(target_horiz.normalized()) < -0.1:
		accel = 46.0 if on_floor else 16.0

	velocity.x = move_toward(velocity.x, target_vel.x, accel * dt)
	velocity.z = move_toward(velocity.z, target_vel.z, accel * dt)

	var yaw_rate := 0.0
	if direction.length_squared() > 0.005:
		facing = direction.normalized()
		var target_yaw := atan2(-facing.x, -facing.z)
		var next_yaw := lerp_angle(model.rotation.y, target_yaw, clampf(14.0 * dt, 0.0, 1.0))
		yaw_rate = clampf(angle_difference(model.rotation.y, next_yaw) / dt, -6.0, 6.0)
		model.rotation.y = next_yaw

	_animate_character(dt, on_floor, sprinting, yaw_rate)
	move_and_slide()

	if shadow_disc != null:
		var floor_dist := 0.0
		var ground_y := global_position.y + 0.03
		if not is_on_floor():
			var world := get_world_3d()
			if world != null and world.direct_space_state != null:
				var q := PhysicsRayQueryParameters3D.create(global_position + Vector3(0.0, 0.55, 0.0), global_position - Vector3(0.0, 8.0, 0.0))
				q.exclude = [get_rid()]
				q.collide_with_areas = false
				var hit := world.direct_space_state.intersect_ray(q)
				if not hit.is_empty():
					ground_y = float(hit["position"].y) + 0.03
					floor_dist = clampf((global_position.y - float(hit["position"].y)) / 3.5, 0.0, 1.0)
				else:
					floor_dist = 1.0
		shadow_disc.global_position = Vector3(global_position.x, ground_y, global_position.z)
		shadow_disc.scale = Vector3.ONE * lerpf(1.0, 0.52, floor_dist)
		shadow_disc.visible = is_on_floor() or floor_dist < 0.92

func _animate_character(dt: float, on_floor: bool, sprinting: bool, yaw_rate: float) -> void:
	var h_speed := Vector2(velocity.x, velocity.z).length()
	var pace := clampf(h_speed / SPEED, 0.0, 1.65)
	_land_squash = move_toward(_land_squash, 0.0, dt * 1.4)

	if on_floor and pace > 0.05:
		walking_phase += dt * (6.8 + pace * 4.4)
		var s := sin(walking_phase)
		var c := cos(walking_phase)
		var stride := 0.56 * minf(pace, 1.35)

		left_leg.rotation.x = lerpf(left_leg.rotation.x, s * stride, clampf(15.0 * dt, 0.0, 1.0))
		right_leg.rotation.x = lerpf(right_leg.rotation.x, -s * stride, clampf(15.0 * dt, 0.0, 1.0))
		# Knee bends naturally on swing-through & push-off
		if left_knee != null:
			left_knee.rotation.x = lerpf(left_knee.rotation.x, -maxf(0.0, -c * 0.65 + 0.12) * minf(pace, 1.2), clampf(16.0 * dt, 0.0, 1.0))
		if right_knee != null:
			right_knee.rotation.x = lerpf(right_knee.rotation.x, -maxf(0.0, c * 0.65 + 0.12) * minf(pace, 1.2), clampf(16.0 * dt, 0.0, 1.0))

		left_arm.rotation.x = lerpf(left_arm.rotation.x, -s * stride * 0.72, clampf(13.0 * dt, 0.0, 1.0))
		right_arm.rotation.x = lerpf(right_arm.rotation.x, s * stride * 0.72, clampf(13.0 * dt, 0.0, 1.0))
		if left_elbow != null:
			left_elbow.rotation.x = lerpf(left_elbow.rotation.x, 0.28 + maxf(0.0, -s) * 0.35 * minf(pace, 1.2), clampf(12.0 * dt, 0.0, 1.0))
		if right_elbow != null:
			right_elbow.rotation.x = lerpf(right_elbow.rotation.x, 0.28 + maxf(0.0, s) * 0.35 * minf(pace, 1.2), clampf(12.0 * dt, 0.0, 1.0))

		if torso != null:
			torso.rotation.x = lerpf(torso.rotation.x, -0.14 if sprinting else -0.06 * pace, clampf(10.0 * dt, 0.0, 1.0))
			torso.rotation.y = lerpf(torso.rotation.y, -s * 0.06 * minf(pace, 1.2), clampf(12.0 * dt, 0.0, 1.0))
			torso.rotation.z = lerpf(torso.rotation.z, clampf(-yaw_rate * 0.03, -0.14, 0.14), clampf(10.0 * dt, 0.0, 1.0))
	elif not on_floor:
		# Airborne athletic jump pose
		left_leg.rotation.x = lerpf(left_leg.rotation.x, 0.32, clampf(10.0 * dt, 0.0, 1.0))
		right_leg.rotation.x = lerpf(right_leg.rotation.x, -0.24, clampf(10.0 * dt, 0.0, 1.0))
		if left_knee != null:
			left_knee.rotation.x = lerpf(left_knee.rotation.x, -0.55, clampf(10.0 * dt, 0.0, 1.0))
		if right_knee != null:
			right_knee.rotation.x = lerpf(right_knee.rotation.x, -0.25, clampf(10.0 * dt, 0.0, 1.0))
		left_arm.rotation.x = lerpf(left_arm.rotation.x, -0.45, clampf(10.0 * dt, 0.0, 1.0))
		right_arm.rotation.x = lerpf(right_arm.rotation.x, 0.35, clampf(10.0 * dt, 0.0, 1.0))
		if left_elbow != null:
			left_elbow.rotation.x = lerpf(left_elbow.rotation.x, 0.55, clampf(10.0 * dt, 0.0, 1.0))
		if right_elbow != null:
			right_elbow.rotation.x = lerpf(right_elbow.rotation.x, 0.45, clampf(10.0 * dt, 0.0, 1.0))
		if torso != null:
			torso.rotation.x = lerpf(torso.rotation.x, -0.08, clampf(8.0 * dt, 0.0, 1.0))
	else:
		# Relaxed breathing idle
		var breath := sin(idle_clock * 1.8)
		left_leg.rotation.x = lerpf(left_leg.rotation.x, 0.0, clampf(12.0 * dt, 0.0, 1.0))
		right_leg.rotation.x = lerpf(right_leg.rotation.x, 0.0, clampf(12.0 * dt, 0.0, 1.0))
		if left_knee != null:
			left_knee.rotation.x = lerpf(left_knee.rotation.x, 0.0, clampf(12.0 * dt, 0.0, 1.0))
		if right_knee != null:
			right_knee.rotation.x = lerpf(right_knee.rotation.x, 0.0, clampf(12.0 * dt, 0.0, 1.0))
		left_arm.rotation.x = lerpf(left_arm.rotation.x, 0.04 * breath, clampf(10.0 * dt, 0.0, 1.0))
		right_arm.rotation.x = lerpf(right_arm.rotation.x, -0.04 * breath, clampf(10.0 * dt, 0.0, 1.0))
		if left_elbow != null:
			left_elbow.rotation.x = lerpf(left_elbow.rotation.x, 0.14, clampf(10.0 * dt, 0.0, 1.0))
		if right_elbow != null:
			right_elbow.rotation.x = lerpf(right_elbow.rotation.x, 0.16, clampf(10.0 * dt, 0.0, 1.0))
		if torso != null:
			torso.rotation.x = lerpf(torso.rotation.x, 0.0, clampf(10.0 * dt, 0.0, 1.0))
			torso.rotation.y = lerpf(torso.rotation.y, 0.0, clampf(10.0 * dt, 0.0, 1.0))
			torso.rotation.z = lerpf(torso.rotation.z, 0.0, clampf(10.0 * dt, 0.0, 1.0))

	if head_pivot != null:
		head_pivot.rotation.y = sin(idle_clock * 0.7) * (0.04 if pace < 0.1 else 0.01)
		head_pivot.rotation.x = lerpf(head_pivot.rotation.x, clampf(velocity.y * 0.015, -0.14, 0.14), clampf(8.0 * dt, 0.0, 1.0))

	# Multi-segment waving half-cape (negative X rotation trails -Y cape backward toward +Z)
	if cloak != null:
		var air_lift := clampf(-velocity.y * 0.035, -0.10, 0.35) if not on_floor else 0.0
		var wind := sin(idle_clock * 2.8) * 0.05 + sin(walking_phase * 0.65) * 0.06 * minf(pace, 1.2)
		cloak.rotation.x = lerpf(cloak.rotation.x, -(0.08 + pace * 0.28 + air_lift + wind), clampf(10.0 * dt, 0.0, 1.0))
		if cloak_mid != null:
			cloak_mid.rotation.x = lerpf(cloak_mid.rotation.x, -(0.05 + pace * 0.16 + sin(idle_clock * 3.6 - 0.8) * (0.06 + 0.05 * pace)), clampf(10.0 * dt, 0.0, 1.0))
		if cloak_tip != null:
			cloak_tip.rotation.x = lerpf(cloak_tip.rotation.x, -(0.04 + pace * 0.12 + sin(idle_clock * 4.4 - 1.6) * (0.08 + 0.06 * pace)), clampf(10.0 * dt, 0.0, 1.0))

	# Bob + landing squash-stretch
	var bob := absf(sin(walking_phase)) * 0.038 * minf(pace, 1.2) if on_floor else 0.0
	model.position.y = bob + sin(idle_clock * 1.8) * 0.008 - _land_squash * 0.15
	model.scale = Vector3(1.0 + _land_squash * 0.25, 1.0 - _land_squash * 0.35, 1.0 + _land_squash * 0.25)

func set_driving(value: bool) -> void:
	interaction_enabled = not value
	visible = not value
	set_physics_process(not value)
	collision_layer = 0 if value else 1
	collision_mask = 0 if value else 1
