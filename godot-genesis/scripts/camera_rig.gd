extends Node3D
class_name GenesisCamera

var target: Node3D
var camera: Camera3D
var orbit_yaw: float = 0.16
var orbit_pitch: float = -0.20
var distance: float = 9.2
var sensitivity: float = 0.0065
var smoothing: float = 10.0
var dragging: bool = false
var controls_enabled: bool = true
var build_mode: bool = false
var _snapped_initial: bool = false
var _manual_orbit_cooldown: float = 0.0
var _smooth_dist: float = 9.2
var _last_target: Node3D = null

func _ready() -> void:
	camera = Camera3D.new()
	camera.name = "AdventureCamera"
	camera.fov = 60.0
	camera.far = 420.0
	camera.current = true
	add_child(camera)
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_smooth_dist = distance

func align_behind_direction(forward_dir: Vector3, snap_now: bool = true) -> void:
	var flat := Vector3(forward_dir.x, 0.0, forward_dir.z)
	if flat.length_squared() < 0.0001:
		return
	flat = flat.normalized()
	var behind := -flat
	orbit_yaw = atan2(behind.x, behind.z)
	orbit_pitch = -0.20
	_manual_orbit_cooldown = 0.0
	if snap_now and target != null and is_instance_valid(target):
		var pivot := _pivot_for(target)
		var wanted := _resolve_collision(pivot, pivot + _offset_vector())
		camera.global_position = wanted
		camera.look_at(pivot, Vector3.UP)
		_smooth_dist = pivot.distance_to(wanted)
		_snapped_initial = true

func _pivot_for(node: Node3D) -> Vector3:
	if node is VehicleBody3D or node is RigidBody3D:
		return node.global_position + Vector3.UP * 2.05
	if build_mode:
		var cam_right := Vector3(cos(orbit_yaw), 0.0, -sin(orbit_yaw))
		return node.global_position + Vector3.UP * 1.85 + cam_right * 1.15
	return node.global_position + Vector3.UP * 1.55

func _offset_vector(dist_override: float = -1.0) -> Vector3:
	var d := dist_override if dist_override > 0.0 else distance
	return Vector3(
		sin(orbit_yaw) * cos(orbit_pitch) * d,
		-sin(orbit_pitch) * d,
		cos(orbit_yaw) * cos(orbit_pitch) * d
	)

func _resolve_collision(pivot: Vector3, wanted: Vector3) -> Vector3:
	var world := get_world_3d()
	if world == null or world.direct_space_state == null:
		return wanted
	var query := PhysicsRayQueryParameters3D.create(pivot, wanted)
	query.collide_with_areas = false
	if target is CollisionObject3D:
		query.exclude = [(target as CollisionObject3D).get_rid()]
	var hit := world.direct_space_state.intersect_ray(query)
	if hit.is_empty():
		return wanted
	var hit_pos: Vector3 = hit["position"]
	var to_cam := wanted - pivot
	var dist := to_cam.length()
	if dist < 0.001:
		return wanted
	var dir := to_cam / dist
	var hit_dist := pivot.distance_to(hit_pos)
	var safe_dist := maxf(0.45, hit_dist - 0.35)
	return pivot + dir * minf(dist, safe_dist)

func _unhandled_input(event: InputEvent) -> void:
	if not controls_enabled:
		dragging = false
		return
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_RIGHT:
			dragging = event.pressed
		if event.pressed and event.button_index == MOUSE_BUTTON_WHEEL_UP:
			distance = maxf(4.5, distance - 1.0)
		if event.pressed and event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			distance = minf(24.0, distance + 1.0)
	elif event is InputEventMouseMotion and dragging:
		orbit_yaw -= event.relative.x * sensitivity
		orbit_pitch = clampf(orbit_pitch - event.relative.y * sensitivity, -1.0, 0.14)
		_manual_orbit_cooldown = 1.8

func _process(delta: float) -> void:
	if target == null or not is_instance_valid(target):
		return
	if target != _last_target:
		_last_target = target
		_manual_orbit_cooldown = 0.0
	var dt := clampf(delta, 0.001, 0.05)

	if controls_enabled:
		var stick_yaw := Input.get_action_strength("wf_camera_left") - Input.get_action_strength("wf_camera_right")
		var stick_pitch := Input.get_action_strength("wf_camera_up") - Input.get_action_strength("wf_camera_down")
		if absf(stick_yaw) > 0.02 or absf(stick_pitch) > 0.02:
			orbit_yaw += stick_yaw * dt * 2.5
			orbit_pitch = clampf(orbit_pitch + stick_pitch * dt * 1.6, -1.0, 0.14)
			_manual_orbit_cooldown = 1.8
		else:
			_manual_orbit_cooldown = maxf(0.0, _manual_orbit_cooldown - dt)
	else:
		dragging = false

	# Smooth auto-follow behind ForgeRover heading while driving
	if target is RigidBody3D and _manual_orbit_cooldown <= 0.0 and not dragging:
		var rb := target as RigidBody3D
		var vel_flat := Vector3(rb.linear_velocity.x, 0.0, rb.linear_velocity.z)
		var fwd_flat := Vector3(rb.global_transform.basis.z.x, 0.0, rb.global_transform.basis.z.z)
		var follow_dir := Vector3.ZERO
		if vel_flat.length() > 2.2 and vel_flat.dot(fwd_flat) > 0.0:
			follow_dir = vel_flat.normalized()
		elif fwd_flat.length_squared() > 0.01 and vel_flat.length() > 0.8:
			follow_dir = fwd_flat.normalized()
		if follow_dir.length_squared() > 0.01:
			var behind := -follow_dir
			var desired_yaw := atan2(behind.x, behind.z)
			orbit_yaw = lerp_angle(orbit_yaw, desired_yaw, clampf(dt * 2.8, 0.0, 1.0))
			orbit_pitch = lerpf(orbit_pitch, -0.21, clampf(dt * 2.2, 0.0, 1.0))

	var pivot := _pivot_for(target)
	var target_dist := distance * (1.08 if target is RigidBody3D else (0.82 if build_mode else 1.0))
	var wanted_full := pivot + _offset_vector(target_dist)
	var resolved := _resolve_collision(pivot, wanted_full)
	var hit_dist := pivot.distance_to(resolved)
	if hit_dist < _smooth_dist:
		# Snap inward promptly so camera never clips through obstacles
		_smooth_dist = lerpf(_smooth_dist, hit_dist, clampf(dt * 24.0, 0.0, 1.0))
	else:
		# Ease back outward smoothly
		_smooth_dist = lerpf(_smooth_dist, hit_dist, clampf(dt * 6.0, 0.0, 1.0))

	var smoothed_pos := pivot + _offset_vector(_smooth_dist)
	if not _snapped_initial:
		camera.global_position = smoothed_pos
		_snapped_initial = true
	else:
		var lerp_rate := 14.0 if target is RigidBody3D else smoothing
		camera.global_position = camera.global_position.lerp(smoothed_pos, clampf(dt * lerp_rate, 0.0, 1.0))

	var wanted_fov := 60.0
	if target is RigidBody3D:
		var spd: float = (target as RigidBody3D).linear_velocity.length()
		wanted_fov = clampf(60.0 + spd * 0.34, 60.0, 71.0)
	elif build_mode:
		wanted_fov = 56.0
	camera.fov = lerpf(camera.fov, wanted_fov, clampf(dt * 5.0, 0.0, 1.0))
	camera.look_at(pivot, Vector3.UP)
