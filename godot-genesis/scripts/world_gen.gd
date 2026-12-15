extends Node3D
class_name GenesisLandscape

# Gate P1 Hero Environment — Founders' Valley.
# Combines Blender 5.3 PBR hero landmarks, sculpted terrain + river gorge,
# waterfall, Ribbon Bridge, animated workshop/mill/foundry machinery, and
# layered MultiMesh ecology scaled cleanly across Explorer / Creator / Ultra.

const EXTENT := 95.0
const WATER_Y := -0.85
const BRIDGE_CENTER := Vector2(-25.0, -9.15)
const BRIDGE_DECK_Y := 0.68
const RIVER_SPINE: Array[Vector2] = [
	Vector2(-28.0, -50.0),
	Vector2(-24.0, -28.0),
	Vector2(-25.0, -9.15),
	Vector2(-42.0, 14.0),
	Vector2(-55.0, 38.0),
]

var terrain_segments: int = 82
var tree_instances: int = 300
var grass_instances: int = 520
var art_profile: String = "creator"

var terrain_collision: StaticBody3D
var landmarks: Array[Dictionary] = []
var field_caches: Array[Dictionary] = []
var tree_positions: Array[Vector2] = []

var _spinners: Array[Dictionary] = []
var _banners: Array[Dictionary] = []
var _birds: Array[Dictionary] = []
var _clouds: Array[Dictionary] = []
var _water_mats: Array[ShaderMaterial] = []
var _grass_mats: Array[ShaderMaterial] = []
var _distance_signs: Array[Dictionary] = []
var _anim_clock: float = 0.0

# Gate P4 Ribbon Bridge & Windward Route world-state nodes
var _bridge_origin: Vector3 = Vector3(BRIDGE_CENTER.x, BRIDGE_DECK_Y, BRIDGE_CENTER.y)
var _bridge_yaw: float = 0.0
var _bridge_col_root: Node3D
var bridge_status_label: Label3D
var bridge_restored_deck: Node3D
var freight_cart: Node3D
var windward_gate_bar: Node3D
var windward_gate_collider: StaticBody3D
var windward_gate_col_shape: CollisionShape3D
var windward_gate_label: Label3D
var windward_gate_lanterns: Array[MeshInstance3D] = []
var bridge_lever_pos: Vector3 = Vector3.ZERO
var ford_far_landing: Vector3 = Vector3(-41.5, 0.0, -3.0)
var almanac_portal_pos: Vector3 = Vector3.ZERO

static func _dist_to_segment_2d(p: Vector2, a: Vector2, b: Vector2) -> float:
	var ab := b - a
	var len_sq := ab.length_squared()
	if len_sq < 0.0001:
		return p.distance_to(a)
	var t := clampf((p - a).dot(ab) / len_sq, 0.0, 1.0)
	return p.distance_to(a + ab * t)

static func _river_distance(x: float, z: float) -> float:
	var p := Vector2(x, z)
	var best := 999.0
	for i in range(RIVER_SPINE.size() - 1):
		best = minf(best, _dist_to_segment_2d(p, RIVER_SPINE[i], RIVER_SPINE[i + 1]))
	return best

static func _bridge_dir() -> Vector2:
	return Vector2(-66.0, -40.0).normalized()

static func _bridge_local(x: float, z: float) -> Vector2:
	var d := _bridge_dir()
	var perp := Vector2(-d.y, d.x)
	var rel := Vector2(x, z) - BRIDGE_CENTER
	return Vector2(rel.dot(d), rel.dot(perp))

func height_at(x: float, z: float) -> float:
	var base := sin(x * 0.055) * 1.6 + cos(z * 0.06) * 1.4
	base += sin((x + z) * 0.12) * cos((z - x) * 0.074) * 0.45
	var north_ridge := smoothstep(4.0, 40.0, -z) * 9.0 * absf(sin(x * 0.055))
	var east_highland := smoothstep(19.0, 75.0, x) * 5.5
	var meadow := 1.0 - smoothstep(14.0, 34.0, Vector2(x - 3.0, z - 8.0).length())
	var h := lerpf(base + north_ridge + east_highland, 0.0, meadow)

	# North-west stratified waterfall cliff rising behind the plunge pool (stepped crags, not a smooth dome)
	if z < -46.0:
		var z_rise := smoothstep(-46.0, -59.5, z)
		var dx := absf(x + 28.0)
		var notch := 1.0 - 0.16 * (1.0 - smoothstep(2.0, 5.2, dx))
		var crag := 1.0 + 0.12 * sin(x * 0.42) + 0.08 * cos(z * 0.35)
		var x_band := 1.0 - smoothstep(8.5, 25.0, dx)
		var cliff_h := z_rise * x_band * 18.2 * notch * crag
		# Subtle geological terrace shelves
		cliff_h = lerpf(cliff_h, floor(cliff_h / 3.2) * 3.2 + 1.2, 0.22)
		h += cliff_h

	# Sculpted turquoise river gorge + plunge pool
	var rd := _river_distance(x, z)
	if rd < 9.5:
		var gorge := 1.0 - smoothstep(2.6, 9.5, rd)
		var bed_y := -2.38
		var pool_d := Vector2(x + 27.5, z + 46.5).length()
		if pool_d < 8.0:
			bed_y = lerpf(bed_y, -2.65, 1.0 - smoothstep(3.0, 8.0, pool_d))
		h = lerpf(h, bed_y, gorge)

	# Smooth bridge approach ramps so stone abutments meet road seamlessly
	var bl := _bridge_local(x, z)
	var ax := absf(bl.x)
	var az := absf(bl.y)
	if ax >= 9.0 and ax <= 17.5 and az <= 5.5:
		var ramp_w := (1.0 - smoothstep(12.2, 17.5, ax)) * smoothstep(8.8, 10.6, ax) * (1.0 - smoothstep(2.8, 5.5, az))
		h = lerpf(h, BRIDGE_DECK_Y - 0.08, ramp_w)

	# Verdant Living Laboratory elevated garden terrace (keeps Suri, Solar, Pump & Grove clear above WATER_Y)
	var grove_d := Vector2(x + 36.0, z - 33.5).length()
	if grove_d < 13.5:
		var grove_mask := 1.0 - smoothstep(7.5, 13.5, grove_d)
		h = maxf(h, lerpf(h, 0.48, grove_mask))

	# Level Invention Pad & Contraption terraces (< 3 deg slope on pad disks)
	var mill_pad_d := Vector2(x + 9.0, z + 24.0).length()
	if mill_pad_d < 8.5:
		h = lerpf(h, 2.0, 1.0 - smoothstep(4.2, 8.5, mill_pad_d))
	var foundry_pad_d := Vector2(x - 52.0, z + 38.0).length()
	if foundry_pad_d < 9.2:
		h = lerpf(h, 5.6, 1.0 - smoothstep(4.6, 9.2, foundry_pad_d))

	# Northern Basalt Canyon pass & sunken amphitheater hollow at (18, -64)
	if z < -8.0:
		var p2 := Vector2(x, z)
		var d_canyon := _dist_to_segment_2d(p2, Vector2(16.5, -5.8), Vector2(18.0, -64.0))
		var hollow_d := p2.distance_to(Vector2(18.0, -64.0))
		var north_entry := smoothstep(8.5, 19.0, -z)
		var pass_mask := (1.0 - smoothstep(4.0, 11.0, d_canyon)) * north_entry
		var hollow_mask := 1.0 - smoothstep(11.5, 18.0, hollow_d)
		var canyon_mask := maxf(pass_mask, hollow_mask)
		var floor_y := lerpf(1.15, 1.45, smoothstep(14.0, 64.0, -z))
		h = lerpf(h, floor_y, canyon_mask)
		if z < -24.0:
			var rim_band := smoothstep(24.0, 44.0, -z) * smoothstep(4.2, 8.6, d_canyon) * (1.0 - smoothstep(11.5, 17.5, d_canyon)) * smoothstep(12.5, 18.0, hollow_d)
			h += rim_band * 3.6
		if z < -68.0 and hollow_d > 11.0 and hollow_d < 26.0:
			h += (1.0 - smoothstep(18.0, 26.0, hollow_d)) * smoothstep(11.0, 17.0, hollow_d) * 5.2

	return h

func _ready() -> void:
	_build_terrain()
	_build_valley_perimeter_rim()
	_build_lakes_and_river()
	_build_waterfall()
	_build_stone_roads()
	_build_courtyard_dressing()
	_build_landmarks()
	_build_field_caches()
	_build_forest_and_ecology()
	_build_ambient_wildlife()
	_build_cloud_islands()

func _process(delta: float) -> void:
	_anim_clock += delta
	for item in _spinners:
		var node: Node3D = item["node"]
		if is_instance_valid(node):
			var axis: Vector3 = item["axis"]
			var speed: float = item["speed"]
			node.rotate_object_local(axis, speed * delta)
	for b in _banners:
		var node: Node3D = b["node"]
		if is_instance_valid(node):
			var phase: float = b["phase"]
			node.rotation.z = sin(_anim_clock * 2.4 + phase) * 0.085
			node.rotation.x = cos(_anim_clock * 1.9 + phase) * 0.045
	for bird in _birds:
		var pivot: Node3D = bird["node"]
		if not is_instance_valid(pivot):
			continue
		var center: Vector3 = bird["center"]
		var rad: float = bird["radius"]
		var spd: float = bird["speed"]
		var ph: float = bird["phase"]
		var ang := _anim_clock * spd + ph
		var next_pos := center + Vector3(cos(ang) * rad, sin(_anim_clock * 1.1 + ph) * 1.1, sin(ang) * rad)
		pivot.position = next_pos
		pivot.rotation.y = -ang
		var lw: Node3D = bird.get("left_wing", null)
		var rw: Node3D = bird.get("right_wing", null)
		var flap := sin(_anim_clock * 7.2 + ph) * 0.42
		if lw != null:
			lw.rotation.z = flap
		if rw != null:
			rw.rotation.z = -flap
	for cl in _clouds:
		var cn: Node3D = cl["node"]
		if is_instance_valid(cn):
			cn.position.y = float(cl["base_y"]) + sin(_anim_clock * 0.35 + float(cl["phase"])) * 0.65
	for wm in _water_mats:
		wm.set_shader_parameter("time_s", _anim_clock)
	for gm in _grass_mats:
		gm.set_shader_parameter("time_s", _anim_clock)

func update_viewer_distance(viewer_pos: Vector3) -> void:
	for entry in _distance_signs:
		var lbl: Label3D = entry.get("label", null)
		if lbl == null or not is_instance_valid(lbl):
			continue
		var max_d: float = float(entry.get("max_dist", 26.0))
		var min_d: float = float(entry.get("min_dist", 0.0))
		var d: float = viewer_pos.distance_to(lbl.global_position)
		lbl.visible = d <= max_d and d >= min_d

func _road_mask_at(x: float, z: float) -> float:
	var p := Vector2(x, z)
	var d_wind := _dist_to_segment_2d(p, Vector2(0.0, 6.0), Vector2(-66.0, -34.0))
	var d_ridge := _dist_to_segment_2d(p, Vector2(0.0, 5.0), Vector2(66.0, -38.0))
	var d_canyon := _dist_to_segment_2d(p, Vector2(16.5, -5.8), Vector2(18.0, -61.0))
	var d_court := p.distance_to(Vector2(3.0, 10.5))
	var m_road := maxf(maxf(1.0 - smoothstep(1.8, 4.0, d_wind), 1.0 - smoothstep(1.8, 3.8, d_ridge)), 1.0 - smoothstep(1.6, 3.6, d_canyon))
	var m_court := 1.0 - smoothstep(10.0, 15.5, d_court)
	return clampf(maxf(m_road, m_court), 0.0, 1.0)

func _terrain_color(x: float, z: float, y: float, slope: float) -> Color:
	var limestone := Color("9a8d75")
	var cliff_slate := Color("556468")
	var bank_wet := Color("2e4b4d")
	var meadow := Color("4c7859")
	var fern := Color("3b624d")
	var sun_moss := Color("728456")
	var road_warm := Color("8b7c63")

	var blend := clampf((sin(x * 0.13) + cos(z * 0.16) + 2.0) * 0.24, 0.0, 1.0)
	var mottle := clampf(sin(x * 0.55) * cos(z * 0.55) * 0.5 + 0.5, 0.0, 1.0)
	var out := meadow.lerp(fern, blend).lerp(sun_moss, clampf((x + 18.0) / 170.0, 0.0, 0.40))
	out = out.lerp(Color("41694f"), mottle * 0.18)

	var rm := _road_mask_at(x, z)
	out = out.lerp(road_warm.lerp(Color("9d8f74"), mottle * 0.35), rm * 0.78)

	var rd := _river_distance(x, z)
	if rd < 8.5 or y < -0.55:
		var wet := clampf(maxf(1.0 - smoothstep(3.2, 8.5, rd), smoothstep(-0.35, -1.5, y)), 0.0, 1.0)
		out = out.lerp(bank_wet, wet * 0.85)

	if slope < 0.82 or y > 10.0:
		var cliff_t := clampf(maxf(smoothstep(0.84, 0.56, slope), smoothstep(9.5, 16.0, y)), 0.0, 1.0)
		var rock_mix := clampf(smoothstep(10.0, 22.0, y) * 0.45 + mottle * 0.25, 0.0, 0.75)
		out = out.lerp(limestone.lerp(cliff_slate, rock_mix), cliff_t)

	return out

func _build_terrain_material() -> Material:
	if art_profile == "explorer":
		var m := StandardMaterial3D.new()
		m.vertex_color_use_as_albedo = true
		m.roughness = 0.96
		return m

	var shader := Shader.new()
	shader.code = """
shader_type spatial;
render_mode cull_back;

varying vec3 v_world_pos;
varying vec3 v_world_nrm;

float hash21(vec2 p) {
	p = fract(p * vec2(123.34, 456.21));
	p += dot(p, p + 45.32);
	return fract(p.x * p.y);
}

float vnoise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	float a = hash21(i);
	float b = hash21(i + vec2(1.0, 0.0));
	float c = hash21(i + vec2(0.0, 1.0));
	float d = hash21(i + vec2(1.0, 1.0));
	return mix(mix(a, b, f.x), mix(c, d, f.x), f.y);
}

float fbm(vec2 p) {
	float v = 0.0;
	v += 0.55 * vnoise(p);
	v += 0.30 * vnoise(p * 2.13 + vec2(11.7, 5.2));
	v += 0.15 * vnoise(p * 4.41 + vec2(3.1, 17.4));
	return v;
}

void vertex() {
	v_world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	v_world_nrm = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
}

void fragment() {
	vec2 wp = v_world_pos.xz;
	float f1 = fbm(wp * 0.28);
	float f2 = fbm(wp * 1.65);
	float micro = vnoise(wp * 5.8);
	float cobble_cell = vnoise(wp * 2.65);
	float cobble_edge = abs(fract(wp.x * 1.15 + cobble_cell * 0.35) - 0.5) + abs(fract(wp.y * 1.15 + cobble_cell * 0.35) - 0.5);
	float mortar = smoothstep(0.66, 0.84, cobble_edge);
	float strata = sin(v_world_pos.y * 1.45 + f1 * 4.2 + v_world_pos.x * 0.22) * 0.5 + 0.5;

	vec3 base = COLOR.rgb;
	float slope = clamp(v_world_nrm.y, 0.0, 1.0);
	float cliff = smoothstep(0.84, 0.52, slope);

	vec3 grass_rich = base * (0.84 + 0.26 * f1) * (0.90 + 0.18 * f2) * (0.94 + 0.10 * micro);
	grass_rich = mix(grass_rich, grass_rich * vec3(1.06, 1.04, 0.86), smoothstep(0.62, 0.86, f1) * 0.35);

	float road_w = UV2.x;
	// Grounded linear-space flagstone palette (avoids white highlight blowout under golden sun)
	float tile_tint = vnoise(floor(wp * 1.15) + vec2(3.7, 8.2));
	vec3 stone_a = vec3(0.30, 0.25, 0.19) * (0.86 + 0.22 * cobble_cell) * (0.90 + 0.16 * tile_tint);
	vec3 stone_b = vec3(0.17, 0.15, 0.12);
	vec3 road_col = mix(stone_a, stone_b, mortar * 0.68);
	vec3 col = mix(grass_rich, road_col, road_w * 0.86);

	vec3 cliff_warm = vec3(0.32, 0.27, 0.21);
	vec3 cliff_cool = vec3(0.17, 0.21, 0.23);
	vec3 cliff_tint = mix(cliff_warm, cliff_cool, strata * 0.46 + f2 * 0.26);
	col = mix(col, cliff_tint * (0.86 + 0.22 * micro), cliff * 0.86);

	// Analytical procedural bump perturbation for crisp sunlit relief
	float h0 = fbm(wp * 2.2) + road_w * (1.0 - mortar) * 0.40 + cliff * strata * 0.45;
	float hx = fbm((wp + vec2(0.18, 0.0)) * 2.2) + road_w * 0.2 + cliff * strata * 0.45;
	float hz = fbm((wp + vec2(0.0, 0.18)) * 2.2) + road_w * 0.2 + cliff * strata * 0.45;
	vec3 bump_n = normalize(vec3((h0 - hx) * 1.25, 1.0, (h0 - hz) * 1.25));
	NORMAL = normalize((VIEW_MATRIX * vec4(normalize(mix(v_world_nrm, bump_n, 0.34)), 0.0)).xyz);

	ALBEDO = col;
	ROUGHNESS = mix(0.94, 0.78, UV2.y * 0.65 + road_w * 0.12);
	SPECULAR = mix(0.14, 0.36, UV2.y);
}
"""
	var sm := ShaderMaterial.new()
	sm.shader = shader
	return sm

func _build_terrain() -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var eps := 0.8
	for iz in range(terrain_segments):
		for ix in range(terrain_segments):
			var x0 := lerpf(-EXTENT, EXTENT, float(ix) / terrain_segments)
			var x1 := lerpf(-EXTENT, EXTENT, float(ix + 1) / terrain_segments)
			var z0 := lerpf(-EXTENT, EXTENT, float(iz) / terrain_segments)
			var z1 := lerpf(-EXTENT, EXTENT, float(iz + 1) / terrain_segments)
			var a := Vector3(x0, height_at(x0, z0), z0)
			var b := Vector3(x1, height_at(x1, z0), z0)
			var c := Vector3(x0, height_at(x0, z1), z1)
			var d := Vector3(x1, height_at(x1, z1), z1)
			for vert in [a, b, c, b, d, c]:
				var hx := height_at(vert.x + eps, vert.z) - height_at(vert.x - eps, vert.z)
				var hz := height_at(vert.x, vert.z + eps) - height_at(vert.x, vert.z - eps)
				var nrm := Vector3(-hx, 2.0 * eps, -hz).normalized()
				var rd := _river_distance(vert.x, vert.z)
				var wet := clampf(1.0 - smoothstep(2.8, 7.2, rd), 0.0, 1.0)
				st.set_color(_terrain_color(vert.x, vert.z, vert.y, nrm.y))
				st.set_uv(Vector2(vert.x * 0.15, vert.z * 0.15))
				st.set_uv2(Vector2(_road_mask_at(vert.x, vert.z), wet))
				st.add_vertex(vert)
	st.generate_normals()
	var mesh := st.commit()
	var visual := MeshInstance3D.new()
	visual.name = "Landscape_Main_Playable"
	visual.mesh = mesh
	visual.material_override = _build_terrain_material()
	add_child(visual)

	terrain_collision = StaticBody3D.new()
	terrain_collision.name = "TerrainCollision"
	var collision := CollisionShape3D.new()
	var trimesh := mesh.create_trimesh_shape()
	if trimesh is ConcavePolygonShape3D:
		(trimesh as ConcavePolygonShape3D).backface_collision = true
	collision.shape = trimesh
	terrain_collision.add_child(collision)
	add_child(terrain_collision)

func _material(color: Color, metallic: float = 0.0, rough: float = 0.82) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.metallic = metallic
	m.roughness = rough
	return m

func _water_material() -> Material:
	if art_profile == "explorer":
		var m := _material(Color("4fa8a5"), 0.18, 0.22)
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.albedo_color.a = 0.84
		return m
	var shader := Shader.new()
	shader.code = """
shader_type spatial;
render_mode cull_back, blend_mix;

uniform float time_s = 0.0;

void fragment() {
	float flow = UV.y * 8.0 - time_s * 1.65;
	float wave = sin(UV.x * 16.0 + flow) * cos(UV.y * 10.0 - time_s * 1.1);
	float edge = smoothstep(0.36, 0.50, abs(UV.x - 0.5));
	float crest = smoothstep(0.55, 0.92, wave * 0.5 + 0.5) * 0.22;
	vec3 deep = vec3(0.22, 0.62, 0.65);
	vec3 shallow = vec3(0.42, 0.78, 0.75);
	vec3 foam = vec3(0.86, 0.96, 0.95);
	vec3 col = mix(deep, shallow, 0.55 + 0.25 * wave);
	col = mix(col, foam, clamp(edge * 0.72 + crest, 0.0, 0.85));
	ALBEDO = col;
	ROUGHNESS = 0.14;
	METALLIC = 0.10;
	SPECULAR = 0.75;
	ALPHA = 0.88;
}
"""
	var sm := ShaderMaterial.new()
	sm.shader = shader
	_water_mats.append(sm)
	return sm

func _object(mesh: Mesh, at: Vector3, color: Color, label: String, parent: Node3D = self) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	node.mesh = mesh
	node.material_override = _material(color)
	node.position = at
	node.name = label
	parent.add_child(node)
	return node

func _box(at: Vector3, dims: Vector3, color: Color, label: String, parent: Node3D = self) -> MeshInstance3D:
	var box := BoxMesh.new()
	box.size = dims
	return _object(box, at, color, label, parent)

func _cylinder(at: Vector3, radius: float, height: float, color: Color, label: String, sides: int = 10, parent: Node3D = self) -> MeshInstance3D:
	var cylinder := CylinderMesh.new()
	cylinder.top_radius = radius
	cylinder.bottom_radius = radius
	cylinder.height = height
	cylinder.radial_segments = sides
	return _object(cylinder, at, color, label, parent)

func _build_lakes_and_river() -> void:
	var wmat := _water_material()

	# Reflecting Lake
	var lake := CylinderMesh.new()
	lake.top_radius = 18.0
	lake.bottom_radius = 18.0
	lake.height = 0.08
	lake.radial_segments = 24 if art_profile == "explorer" else 36
	var lake_body := _object(lake, Vector3(-54, WATER_Y, 44), Color("67b9b3"), "ReflectingLake")
	lake_body.material_override = wmat

	var pebble_mat := _material(Color.WHITE, 0.02, 0.94)
	pebble_mat.vertex_color_use_as_albedo = true
	for i in range(10):
		var angle := float(i) * TAU / 10.0
		var x := -54.0 + cos(angle) * 19.0
		var z := 44.0 + sin(angle) * 19.0
		var rock := _object(_build_boulder_mesh(), Vector3(x, height_at(x, z) + 0.08, z), Color("96a094"), "LakePebbleBank")
		rock.material_override = pebble_mat
		rock.rotation.y = -angle + float(i) * 0.45
		rock.scale = Vector3(1.45, 0.72, 1.15)

	# Continuous Turquoise River Ribbon along RIVER_SPINE
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var samples := 28 if art_profile == "explorer" else 48
	var spine_pts: Array[Vector2] = []
	for i in range(RIVER_SPINE.size() - 1):
		var a := RIVER_SPINE[i]
		var b := RIVER_SPINE[i + 1]
		var sub := maxi(4, samples / (RIVER_SPINE.size() - 1))
		for s in range(sub):
			spine_pts.append(a.lerp(b, float(s) / float(sub)))
	spine_pts.append(RIVER_SPINE[-1])

	var prev_l := Vector3.ZERO
	var prev_r := Vector3.ZERO
	var v_accum := 0.0
	for idx in range(spine_pts.size()):
		var cur := spine_pts[idx]
		var fwd := (spine_pts[mini(idx + 1, spine_pts.size() - 1)] - spine_pts[maxi(idx - 1, 0)]).normalized()
		var side := Vector2(-fwd.y, fwd.x)
		var width := 5.8 if idx < 4 else 5.2
		var p_l := Vector3(cur.x - side.x * width, WATER_Y, cur.y - side.y * width)
		var p_r := Vector3(cur.x + side.x * width, WATER_Y, cur.y + side.y * width)
		if idx > 0:
			var seg_len := cur.distance_to(spine_pts[idx - 1])
			var v0 := v_accum * 0.14
			v_accum += seg_len
			var v1 := v_accum * 0.14
			st.set_uv(Vector2(0.0, v0)); st.add_vertex(prev_l)
			st.set_uv(Vector2(1.0, v0)); st.add_vertex(prev_r)
			st.set_uv(Vector2(0.0, v1)); st.add_vertex(p_l)
			st.set_uv(Vector2(1.0, v0)); st.add_vertex(prev_r)
			st.set_uv(Vector2(1.0, v1)); st.add_vertex(p_r)
			st.set_uv(Vector2(0.0, v1)); st.add_vertex(p_l)
		prev_l = p_l
		prev_r = p_r
	st.generate_normals()
	var river_mesh := MeshInstance3D.new()
	river_mesh.name = "TurquoiseRiver"
	river_mesh.mesh = st.commit()
	river_mesh.material_override = wmat
	add_child(river_mesh)

	# Stepped boulder ford downstream near (-33.5, 3.0) as an alternate crossing
	for fi in range(-2, 3):
		var fx := -33.5 + float(fi) * 2.1
		var fz := 3.0 + float(fi) * 1.4
		var stone := _cylinder(Vector3(fx, WATER_Y + 0.12, fz), 1.35, 0.65, Color("b4aa93"), "RiverFordStone", 10)
		stone.scale = Vector3(1.25, 1.0, 1.05)
		_collision_box("RiverFordStoneCollider_%d" % (fi + 2), Vector3(fx, WATER_Y + 0.12, fz), Vector3(3.1, 0.68, 2.7))
	_sign("RIVER FORD DETOUR  /  ALTERNATE CROSSING", Vector3(-28.0, height_at(-28.0, 6.2) + 2.4, 6.2), Color("9ff3cf"))
	ford_far_landing = Vector3(-41.5, height_at(-41.5, -3.0), -3.0)
	_make_beacon(ford_far_landing.x, ford_far_landing.z, Color("83e8c7"))
	_sign("WINDWARD FORD LANDING", ford_far_landing + Vector3(0.0, 4.1, 0.0), Color("83e8c7"))

func _build_waterfall() -> void:
	# Multi-tier curved ribbon waterfall framed by stepped rocky cliff crags & spillway lip
	var wf_root := Node3D.new()
	wf_root.name = "FoundersCliffWaterfall"
	add_child(wf_root)

	# Stepped geological rock crags & ledges left & right of cascade (avoiding smooth silo cylinders)
	var crag_specs := [
		[-6.2, 4.2, -52.8, Vector3(5.6, 9.2, 4.8), 0.25, Color("8e8979")],
		[6.4, 4.4, -52.5, Vector3(5.8, 9.6, 5.0), -0.32, Color("918b7a")],
		[-5.4, 9.6, -55.2, Vector3(4.8, 7.6, 4.6), -0.18, Color("aba28f")],
		[5.6, 9.8, -55.0, Vector3(5.0, 7.8, 4.8), 0.22, Color("a69d8b")],
		[-4.1, 13.5, -57.0, Vector3(3.6, 4.0, 4.0), 0.14, Color("bfb5a0")],
		[4.2, 13.6, -56.9, Vector3(3.8, 4.2, 4.1), -0.15, Color("bbb19b")],
		[0.0, 14.3, -58.4, Vector3(6.8, 2.2, 2.8), 0.0, Color("7d8683")],
	]
	for spec in crag_specs:
		var pos := Vector3(-28.0 + float(spec[0]), float(spec[1]), float(spec[2]))
		var crag := _box(pos, spec[3], spec[5], "WaterfallRockCrag", wf_root)
		crag.rotation.y = float(spec[4])
		crag.rotation.z = float(spec[4]) * 0.18

	# Upper cliff turquoise spillway feed channel
	var lip := _box(Vector3(-28.0, 15.25, -58.2), Vector3(5.8, 0.35, 3.0), Color("67b9b3"), "WaterfallSpillway", wf_root)
	lip.material_override = _water_material()

	# Curved waterfall sheet from cliff lip (y=15.5, z=-57.5) down into plunge pool (y=WATER_Y, z=-49.0)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rows := 10
	var cols := 8
	for iz in range(rows):
		var t0 := float(iz) / float(rows)
		var t1 := float(iz + 1) / float(rows)
		var y0 := lerpf(15.2, WATER_Y - 0.15, t0 * t0 * 0.35 + t0 * 0.65)
		var y1 := lerpf(15.2, WATER_Y - 0.15, t1 * t1 * 0.35 + t1 * 0.65)
		var z0 := lerpf(-57.6, -49.2, pow(t0, 0.78))
		var z1 := lerpf(-57.6, -49.2, pow(t1, 0.78))
		for ix in range(cols):
			var u0 := float(ix) / float(cols)
			var u1 := float(ix + 1) / float(cols)
			var x0 := lerpf(-31.2, -24.8, u0)
			var x1 := lerpf(-31.2, -24.8, u1)
			var arch0 := sin(u0 * PI) * 0.7
			var arch1 := sin(u1 * PI) * 0.7
			var a := Vector3(x0, y0, z0 + arch0)
			var b := Vector3(x1, y0, z0 + arch1)
			var c := Vector3(x0, y1, z1 + arch0)
			var d := Vector3(x1, y1, z1 + arch1)
			st.set_uv(Vector2(u0, t0 * 2.5)); st.add_vertex(a)
			st.set_uv(Vector2(u1, t0 * 2.5)); st.add_vertex(b)
			st.set_uv(Vector2(u0, t1 * 2.5)); st.add_vertex(c)
			st.set_uv(Vector2(u1, t0 * 2.5)); st.add_vertex(b)
			st.set_uv(Vector2(u1, t1 * 2.5)); st.add_vertex(d)
			st.set_uv(Vector2(u0, t1 * 2.5)); st.add_vertex(c)
	st.generate_normals()
	var wf_mesh := MeshInstance3D.new()
	wf_mesh.name = "WaterfallCascade"
	wf_mesh.mesh = st.commit()
	if art_profile == "explorer":
		wf_mesh.material_override = _water_material()
	else:
		var wf_sh := Shader.new()
		wf_sh.code = """
shader_type spatial;
render_mode cull_disabled, blend_mix;
uniform float time_s = 0.0;
void fragment() {
	float v = UV.y - time_s * 1.45;
	float streaks = sin(UV.x * 28.0 + sin(v * 3.0) * 0.8) * 0.5 + 0.5;
	float foam = smoothstep(0.45, 0.92, streaks) * 0.65 + smoothstep(1.8, 2.5, UV.y) * 0.45;
	vec3 turq = vec3(0.40, 0.78, 0.76);
	vec3 white = vec3(0.90, 0.97, 0.96);
	ALBEDO = mix(turq, white, clamp(foam, 0.0, 0.92));
	ROUGHNESS = 0.25;
	ALPHA = 0.90;
}
"""
		var wf_mat := ShaderMaterial.new()
		wf_mat.shader = wf_sh
		_water_mats.append(wf_mat)
		wf_mesh.material_override = wf_mat
	wf_root.add_child(wf_mesh)

	# Frothy plunge ring at pool surface
	var foam := TorusMesh.new()
	foam.inner_radius = 2.6
	foam.outer_radius = 4.6
	var foam_node := _object(foam, Vector3(-28.0, WATER_Y + 0.08, -48.6), Color("dcf3f1"), "WaterfallPlungeFoam", wf_root)
	foam_node.scale = Vector3(1.25, 0.28, 1.15)
	var foam_mat := _material(Color("dff5f2"), 0.0, 0.65)
	foam_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	foam_mat.albedo_color.a = 0.72
	foam_node.material_override = foam_mat

	if art_profile != "explorer":
		var mist := CPUParticles3D.new()
		mist.name = "WaterfallMist"
		mist.position = Vector3(-28.0, WATER_Y + 0.9, -48.8)
		mist.amount = 28
		mist.lifetime = 2.2
		mist.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
		mist.emission_box_extents = Vector3(3.4, 0.6, 1.8)
		mist.direction = Vector3(0.0, 1.0, 0.35)
		mist.initial_velocity_min = 1.2
		mist.initial_velocity_max = 2.6
		mist.gravity = Vector3(0.0, -0.4, 0.0)
		mist.scale_amount_min = 0.9
		mist.scale_amount_max = 2.2
		var p_mesh := SphereMesh.new()
		p_mesh.radius = 0.45
		p_mesh.height = 0.9
		p_mesh.radial_segments = 6
		p_mesh.rings = 4
		var p_mat := _material(Color("dff4f2"), 0.0, 0.9)
		p_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		p_mat.albedo_color.a = 0.32
		p_mesh.material = p_mat
		mist.mesh = p_mesh
		wf_root.add_child(mist)

func _build_road_ribbon(p0: Vector2, p1: Vector2, half_w: float, t_min: float, t_max: float, label: String, color_a: Color, color_b: Color) -> void:
	var segs := 28 if art_profile == "explorer" else 48
	var dir := (p1 - p0).normalized()
	var side := Vector2(-dir.y, dir.x)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var prev_l := Vector3.ZERO
	var prev_r := Vector3.ZERO
	for i in range(segs + 1):
		var t := lerpf(t_min, t_max, float(i) / float(segs))
		var c := p0.lerp(p1, t)
		var pl := c - side * half_w
		var pr := c + side * half_w
		var vl := Vector3(pl.x, height_at(pl.x, pl.y) + 0.11, pl.y)
		var vr := Vector3(pr.x, height_at(pr.x, pr.y) + 0.11, pr.y)
		if i > 0:
			var col := color_a if i % 2 == 0 else color_b
			st.set_color(col); st.set_uv(Vector2(0.0, float(i - 1))); st.add_vertex(prev_l)
			st.set_color(col); st.set_uv(Vector2(0.0, float(i))); st.add_vertex(vl)
			st.set_color(col); st.set_uv(Vector2(1.0, float(i - 1))); st.add_vertex(prev_r)
			st.set_color(col); st.set_uv(Vector2(1.0, float(i - 1))); st.add_vertex(prev_r)
			st.set_color(col); st.set_uv(Vector2(0.0, float(i))); st.add_vertex(vl)
			st.set_color(col); st.set_uv(Vector2(1.0, float(i))); st.add_vertex(vr)
		prev_l = vl
		prev_r = vr
	st.generate_normals()
	var road_mesh := MeshInstance3D.new()
	road_mesh.name = label
	road_mesh.mesh = st.commit()
	var mat := _material(Color.WHITE, 0.02, 0.88)
	mat.vertex_color_use_as_albedo = true
	road_mesh.material_override = mat
	add_child(road_mesh)

func _build_stone_roads() -> void:
	# Windward cobblestone road: (0, 6) -> (-66, -34), stopping flush at Ribbon Bridge abutments (t in [0.192, 0.568])
	_build_road_ribbon(Vector2(0.0, 6.0), Vector2(-66.0, -34.0), 1.45, 0.02, 0.192, "StoneRoad_WindwardNear", Color("8e7e64"), Color("7c6d56"))
	_build_road_ribbon(Vector2(0.0, 6.0), Vector2(-66.0, -34.0), 1.45, 0.568, 0.96, "StoneRoad_WindwardFar", Color("8e7e64"), Color("7c6d56"))
	# Ridge cobblestone road: (0, 5) -> (66, -38)
	_build_road_ribbon(Vector2(0.0, 5.0), Vector2(66.0, -38.0), 1.35, 0.05, 0.94, "StoneRoad_Ridge", Color("86775f"), Color("756752"))
	# Northern Basalt Canyon Trail branching off Ridge Road toward the Sunken Loom Vault
	_build_road_ribbon(Vector2(16.5, -5.8), Vector2(18.0, -61.0), 1.25, 0.02, 0.94, "StoneRoad_CanyonPass", Color("7a7669"), Color("636058"))

func _make_lantern_post(at: Vector3, label: String, add_omni: bool = true) -> void:
	var post := Node3D.new()
	post.name = label
	post.position = at
	add_child(post)
	_cylinder(Vector3(0, 0.25, 0), 0.22, 0.5, Color("666963"), "LanternBase", 8, post)
	_cylinder(Vector3(0, 1.55, 0), 0.08, 2.4, Color("2e3f47"), "LanternPole", 8, post)
	_box(Vector3(0.24, 2.68, 0), Vector3(0.55, 0.08, 0.08), Color("2e3f47"), "LanternArm", post)
	var globe := _cylinder(Vector3(0.46, 2.42, 0), 0.15, 0.32, Color("efc889"), "LanternGlobe", 8, post)
	var gmat := _material(Color("efc889"), 0.0, 0.25)
	gmat.emission_enabled = true
	gmat.emission = Color("f6c978")
	gmat.emission_energy_multiplier = 2.0
	globe.material_override = gmat
	if add_omni and art_profile != "explorer":
		var light := OmniLight3D.new()
		light.position = Vector3(0.46, 2.35, 0)
		light.light_color = Color("ffd48e")
		light.light_energy = 1.15
		light.omni_range = 8.5
		light.shadow_enabled = false
		post.add_child(light)
	_collision_box(label + "_Collider", Vector3(0.0, 1.35, 0.0), Vector3(0.46, 2.7, 0.46), post)

func _make_banner(at: Vector3, yaw: float, fabric_color: Color, phase: float, label: String) -> void:
	var pole := Node3D.new()
	pole.name = label
	pole.position = at
	pole.rotation.y = yaw
	add_child(pole)
	_cylinder(Vector3(0, 2.1, 0), 0.07, 4.2, Color("ae7954"), "BannerPole", 8, pole)
	_box(Vector3(0.42, 3.95, 0), Vector3(0.95, 0.06, 0.06), Color("d39e51"), "BannerCrossbar", pole)
	var finial := SphereMesh.new()
	finial.radius = 0.10
	finial.height = 0.20
	_object(finial, Vector3(0.0, 4.25, 0.0), Color("e5b86f"), "BannerFinial", pole)
	var cloth_pivot := Node3D.new()
	cloth_pivot.position = Vector3(0.45, 3.92, 0)
	pole.add_child(cloth_pivot)
	# Tapered swallowtail guild pennant
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var tl := Vector3(-0.38, 0.0, 0.0)
	var tr := Vector3(0.38, 0.0, 0.0)
	var ml := Vector3(-0.34, -1.15, 0.03)
	var mr := Vector3(0.34, -1.15, 0.03)
	var bl := Vector3(-0.36, -1.85, 0.05)
	var notch := Vector3(0.0, -1.48, 0.04)
	var br := Vector3(0.36, -1.85, 0.05)
	for tri in [[tl, ml, tr], [tr, ml, mr], [ml, bl, notch], [ml, notch, mr], [mr, notch, br]]:
		st.add_vertex(tri[0]); st.add_vertex(tri[1]); st.add_vertex(tri[2])
	st.generate_normals()
	var cloth := _object(st.commit(), Vector3.ZERO, fabric_color, "BannerCloth", cloth_pivot)
	var cmat := _material(fabric_color, 0.0, 0.88)
	cmat.cull_mode = BaseMaterial3D.CULL_DISABLED
	cloth.material_override = cmat
	_banners.append({"node": cloth_pivot, "phase": phase})
	_collision_box(label + "_Collider", Vector3(0.0, 1.2, 0.0), Vector3(0.32, 2.4, 0.32), pole)

func _make_crafted_crate(parent: Node3D, at: Vector3, size_v: Vector3, wood_col: Color, trim_col: Color, label: String) -> void:
	var crate := Node3D.new()
	crate.name = label
	crate.position = at
	parent.add_child(crate)
	_box(Vector3.ZERO, size_v * Vector3(0.92, 0.94, 0.92), wood_col, label + "_Core", crate)
	# Corner posts & top/bottom frame rails so crate has crisp recessed plank panels
	var post_t := minf(size_v.x, size_v.z) * 0.14
	for sx in [-1.0, 1.0]:
		for sz in [-1.0, 1.0]:
			_box(Vector3(sx * (size_v.x * 0.5 - post_t * 0.5), 0.0, sz * (size_v.z * 0.5 - post_t * 0.5)), Vector3(post_t, size_v.y, post_t), trim_col, label + "_Post", crate)
	for sy in [-1.0, 1.0]:
		_box(Vector3(0.0, sy * (size_v.y * 0.5 - post_t * 0.45), 0.0), Vector3(size_v.x, post_t * 0.9, size_v.z), trim_col, label + "_Rim", crate)
	# Diagonal timber batten on front/back faces
	for sz in [-1.0, 1.0]:
		var batten := _box(Vector3(0.0, 0.0, sz * (size_v.z * 0.47)), Vector3(size_v.x * 0.78, post_t * 0.75, post_t * 0.6), trim_col.lightened(0.08), label + "_Brace", crate)
		batten.rotation.z = 0.62

func _build_courtyard_dressing() -> void:
	# Foreground framing prop cluster on left-front of player spawn (-4.6, 13.8)
	var fy := height_at(-4.6, 13.8)
	for pz in [-0.28, 0.0, 0.28]:
		_box(Vector3(-4.6, fy + 0.46, 13.8 + pz), Vector3(2.2, 0.08, 0.22), Color("9a6f42"), "CourtyardBenchPlank")
	for sx in [-0.88, 0.88]:
		_box(Vector3(-4.6 + sx, fy + 0.22, 13.8), Vector3(0.16, 0.44, 0.82), Color("4f3828"), "CourtyardBenchLeg")
		_box(Vector3(-4.6 + sx, fy + 0.43, 13.8), Vector3(0.20, 0.06, 0.88), Color("34464e"), "CourtyardBenchBracket")
	_box(Vector3(-4.6, fy + 0.20, 13.8), Vector3(1.76, 0.08, 0.14), Color("4f3828"), "CourtyardBenchStretcher")
	_make_crafted_crate(self, Vector3(-5.9, fy + 0.38, 13.3), Vector3(0.76, 0.76, 0.76), Color("845f40"), Color("5a402c"), "SupplyCrate")
	_box(Vector3(-5.9, fy + 0.38, 13.3), Vector3(0.80, 0.09, 0.80), Color("34464e"), "SupplyCrateStrap")
	_make_crafted_crate(self, Vector3(-5.4, fy + 0.26, 14.3), Vector3(0.56, 0.50, 0.54), Color("aa7046"), Color("6e472d"), "CopperToolBox")
	_box(Vector3(-5.4, fy + 0.54, 14.3), Vector3(0.24, 0.07, 0.10), Color("d9aa5f"), "CopperToolBoxLatch")
	_collision_box("CourtyardBenchCollider", Vector3(-4.6, fy + 0.30, 13.8), Vector3(2.25, 0.60, 1.0))
	_collision_box("CourtyardCrateCollider", Vector3(-5.7, fy + 0.40, 13.8), Vector3(1.25, 0.80, 1.65))

	# Warm lantern posts framing courtyard, road forks, and guild approaches
	_make_lantern_post(Vector3(-3.8, height_at(-3.8, 12.6), 12.6), "CourtyardLantern_Left", true)
	_make_lantern_post(Vector3(10.6, height_at(10.6, 11.4), 11.4), "CourtyardLantern_Right", true)
	_make_lantern_post(Vector3(-12.5, height_at(-12.5, -1.5), -1.5), "BridgeRoadLantern", false)
	_make_lantern_post(Vector3(19.5, height_at(19.5, 36.0), 36.0), "ProvingForkLantern", false)
	_make_lantern_post(Vector3(31.0, height_at(31.0, -14.0), -14.0), "FoundryForkLantern", false)
	_make_signpost(Vector2(-7.8, 5.2), 0.55, "← RIBBON BRIDGE\n   OBSERVATORY")
	_make_signpost(Vector2(13.8, 22.0), -0.35, "PROVING GROUNDS →\n   [G] ROVER GARAGE")

	# Fluttering guild banners
	_make_banner(Vector3(-6.4, height_at(-6.4, 10.6), 10.6), 0.25, Color("67b9b3"), 0.0, "WorkshopBanner_Teal")
	_make_banner(Vector3(10.0, height_at(10.0, 10.2), 10.2), -0.35, Color("ae5f46"), 1.7, "WorkshopBanner_Copper")
	_make_banner(Vector3(-14.2, height_at(-14.2, -2.5), -2.5), 0.65, Color("efc889"), 3.1, "BridgeApproachBanner")
	if ResourceLoader.exists("res://expansions/impossible_almanac/scenes/AlmanacMain.tscn"):
		_make_almanac_portal(Vector2(17.2, 16.0))

func _make_signpost(where: Vector2, yaw: float, text_val: String) -> void:
	var y := height_at(where.x, where.y)
	var post := Node3D.new()
	post.name = "ValleyRoadSignpost"
	post.position = Vector3(where.x, y, where.y)
	post.rotation.y = yaw
	add_child(post)
	_cylinder(Vector3(0.0, 0.95, 0.0), 0.075, 1.9, Color("614632"), "SignpostPole", 8, post)
	_box(Vector3(0.0, 1.65, 0.0), Vector3(1.45, 0.42, 0.09), Color("b98c57"), "SignpostBoard", post)
	_box(Vector3(0.0, 1.65, 0.0), Vector3(1.50, 0.46, 0.06), Color("4f3828"), "SignpostFrame", post)
	_sign(text_val, Vector3(where.x, y + 2.25, where.y), Color("f4e6c8"), 18.0)

func _make_almanac_portal(where: Vector2) -> void:
	var x := where.x
	var z := where.y
	var y := height_at(x, z)
	almanac_portal_pos = Vector3(x, y, z)
	var portal := Node3D.new()
	portal.name = "AlmanacArchivePortal"
	portal.position = almanac_portal_pos
	add_child(portal)
	_cylinder(Vector3(0.0, 0.14, 0.0), 1.45, 0.28, Color("72827f"), "PortalStoneBase", 12, portal)
	_cylinder(Vector3(0.0, 0.36, 0.0), 1.05, 0.20, Color("445c63"), "PortalSlateStep", 12, portal)
	_cylinder(Vector3(0.0, 0.96, 0.0), 0.34, 1.05, Color("ae7954"), "PortalBrassColumn", 10, portal)
	var lectern := _box(Vector3(0.0, 1.54, 0.0), Vector3(0.92, 0.12, 0.68), Color("2c4752"), "PortalLectern", portal)
	lectern.rotation.x = 0.34
	var folio := _box(Vector3(0.0, 1.63, 0.04), Vector3(0.76, 0.08, 0.52), Color("f2e4c4"), "PortalAlmanacFolio", portal)
	folio.rotation.x = 0.34
	var ring := TorusMesh.new()
	ring.inner_radius = 0.72
	ring.outer_radius = 0.84
	var astro := _object(ring, Vector3(0.0, 2.28, 0.0), Color("83e8c7"), "PortalAstrolabeRing", portal)
	astro.rotation.x = PI * 0.35
	var gmat := _material(Color("83e8c7"), 0.25, 0.22)
	gmat.emission_enabled = true
	gmat.emission = Color("7deaba")
	gmat.emission_energy_multiplier = 1.65
	astro.material_override = gmat
	_spinners.append({"node": astro, "axis": Vector3.UP, "speed": 0.65})
	if art_profile != "explorer":
		var beacon_light := OmniLight3D.new()
		beacon_light.name = "PortalArchiveGlow"
		beacon_light.position = Vector3(0.0, 2.35, 0.0)
		beacon_light.light_color = Color("9fe3ca")
		beacon_light.light_energy = 1.2
		beacon_light.omni_range = 7.5
		beacon_light.shadow_enabled = false
		portal.add_child(beacon_light)
	_collision_cylinder("AlmanacPortalCollider", Vector3(0.0, 0.9, 0.0), 1.15, 1.8, portal)
	_sign("IMPOSSIBLE ALMANAC  /  E OR F3: FIELD ARCHIVE", Vector3(x, y + 3.45, z), Color("9fe3ca"))

func _build_landmarks() -> void:
	_make_workshop(Vector2(3, 4))
	_make_ribbon_bridge()
	_make_waterwheel_mill(Vector2(-15.6, -27.2))
	_make_observatory(Vector2(-59, -41))
	_make_foundry(Vector2(64, -39))
	_make_engineering_arena(Vector2(28, 50))
	_make_grove(Vector2(-38, 36))
	_make_sunken_vault_hollow(Vector2(18.0, -64.0))

func _register(name_str: String, x: float, z: float, kind: String, description: String, reward: String) -> void:
	landmarks.append({"name": name_str, "position": Vector3(x, height_at(x, z) + 1.2, z), "kind": kind, "description": description, "reward": reward})

func _collision_box(name_str: String, at: Vector3, extent: Vector3, parent: Node3D = self, rot_euler: Vector3 = Vector3.ZERO) -> void:
	var static_body := StaticBody3D.new()
	static_body.name = name_str
	static_body.position = at
	static_body.rotation = rot_euler
	var c := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = extent
	c.shape = shape
	static_body.add_child(c)
	parent.add_child(static_body)

func _collision_cylinder(name_str: String, at: Vector3, radius: float, height: float, parent: Node3D = self) -> void:
	var static_body := StaticBody3D.new()
	static_body.name = name_str
	static_body.position = at
	var c := CollisionShape3D.new()
	var shape := CylinderShape3D.new()
	shape.radius = radius
	shape.height = height
	c.shape = shape
	static_body.add_child(c)
	parent.add_child(static_body)

func _register_animated_nodes(node: Node) -> void:
	var n := node.name
	if n.begins_with("AnimGear_Main"):
		_spinners.append({"node": node, "axis": Vector3.BACK, "speed": 0.85, "guild": "workshop"})
	elif n.begins_with("AnimGear_Pinion"):
		_spinners.append({"node": node, "axis": Vector3.BACK, "speed": -1.45, "guild": "workshop"})
	elif n.begins_with("AnimSigil_Wheel"):
		_spinners.append({"node": node, "axis": Vector3.BACK, "speed": 0.35, "guild": "workshop"})
	elif n.begins_with("AnimWaterwheel"):
		_spinners.append({"node": node, "axis": Vector3.RIGHT, "speed": 0.16, "guild": "mill"})
	elif n.begins_with("AnimFlywheel"):
		_spinners.append({"node": node, "axis": Vector3.BACK, "speed": 0.12, "guild": "foundry"})
	elif n.begins_with("AnimOrrery_Outer"):
		_spinners.append({"node": node, "axis": Vector3.UP, "speed": 0.08, "guild": "observatory_outer"})
	elif n.begins_with("AnimOrrery_Inner"):
		_spinners.append({"node": node, "axis": Vector3(0.4, 0.9, 0.0).normalized(), "speed": -0.10, "guild": "observatory_inner"})
	for child in node.get_children():
		_register_animated_nodes(child)

func set_guild_restored_visuals(mill_done: bool, foundry_done: bool, grove_done: bool, obs_done: bool) -> void:
	for item in _spinners:
		var g := str(item.get("guild", ""))
		match g:
			"mill":
				item["speed"] = 1.28 if mill_done else 0.16
			"foundry":
				item["speed"] = 1.15 if foundry_done else 0.12
			"observatory_outer":
				item["speed"] = 0.48 if obs_done else 0.08
			"observatory_inner":
				item["speed"] = -0.78 if obs_done else -0.10
	var grove_pad: Node3D = get_node_or_null("GroveSanctuary") as Node3D
	if grove_pad != null and grove_pad is MeshInstance3D:
		var gm := grove_pad as MeshInstance3D
		gm.material_override = _material(Color("74b87e") if grove_done else Color("b3ba87"), 0.05, 0.72)

func _place_original_model(stem: String, at: Vector3, yaw: float = 0.0) -> Node3D:
	var tier := "explorer" if art_profile == "explorer" else "creator"
	var path := "res://assets/models/%s_%s.glb" % [stem, tier]
	if not ResourceLoader.exists(path):
		return null
	var scene: PackedScene = load(path) as PackedScene
	if scene == null:
		return null
	var art: Node3D = scene.instantiate() as Node3D
	if art == null:
		return null
	art.name = "OriginalArt_%s_%s" % [stem, tier]
	art.position = at
	art.rotation.y = yaw
	add_child(art)
	_register_animated_nodes(art)
	return art

func _add_smoke_plume(at: Vector3, label: String) -> void:
	if art_profile == "explorer":
		return
	var smoke := CPUParticles3D.new()
	smoke.name = label
	smoke.position = at
	smoke.amount = 16
	smoke.lifetime = 3.2
	smoke.direction = Vector3(0.18, 1.0, 0.08)
	smoke.spread = 16.0
	smoke.initial_velocity_min = 0.9
	smoke.initial_velocity_max = 1.6
	smoke.gravity = Vector3(0.25, 0.15, 0.0)
	smoke.scale_amount_min = 0.45
	smoke.scale_amount_max = 1.45
	var s_mesh := SphereMesh.new()
	s_mesh.radius = 0.35
	s_mesh.height = 0.7
	s_mesh.radial_segments = 6
	s_mesh.rings = 4
	var s_mat := _material(Color("d8d5cc"), 0.0, 0.95)
	s_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	s_mat.albedo_color.a = 0.28
	s_mesh.material = s_mat
	smoke.mesh = s_mesh
	add_child(smoke)

func _sign(text_value: String, at: Vector3, color: Color, max_dist: float = 24.0, min_dist: float = 0.0) -> void:
	var label := Label3D.new()
	label.text = text_value
	label.font_size = 24
	label.pixel_size = 0.0065
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.modulate = color
	label.position = at
	add_child(label)
	_distance_signs.append({"label": label, "max_dist": max_dist, "min_dist": min_dist})

func _make_workshop(where: Vector2) -> void:
	var x := where.x; var z := where.y; var y := height_at(x, z)
	if _place_original_model("founders_workshop", Vector3(x, y, z)) == null:
		_box(Vector3(x, y + 0.28, z), Vector3(14, 0.6, 11), Color("aab0a2"), "WorkshopFallbackFoundation")
		_box(Vector3(x, y + 3.2, z - 4.6), Vector3(12, 6, 1.4), Color("d4c2a2"), "WorkshopFallbackWall")
	_collision_box("WorkshopFloorCollider", Vector3(x, y + 0.33, z), Vector3(13.1, 0.42, 11.1))
	_collision_box("WorkshopEntryLandingCollider", Vector3(x, y + 0.44, z + 5.75), Vector3(6.4, 0.22, 0.85))
	_collision_box("WorkshopEntryRampCollider", Vector3(x, y + 0.19, z + 6.80), Vector3(6.4, 0.20, 1.85), self, Vector3(0.337, 0.0, 0.0))
	_collision_box("WorkshopRearWallCollider", Vector3(x, y + 3.0, z - 5.1), Vector3(11.8, 5.9, 0.45))
	for wall_side in [-1, 1]:
		for wall_z in [-4.65, 0.0, 4.65]:
			_collision_box("WorkshopPillarCollider", Vector3(x + wall_side * 6.0, y + 3.0, z + wall_z), Vector3(0.85, 5.8, 0.85))
		_collision_box("WorkshopEntryPierCollider", Vector3(x + wall_side * 5.25, y + 2.6, z + 5.45), Vector3(1.05, 5.0, 0.95))
		_collision_box("WorkshopCraneColumnCollider", Vector3(x + wall_side * 2.9, y + 3.0, z + 3.1), Vector3(0.42, 5.4, 0.42))
	for az in [-1.5, 0.8, 3.1]:
		_collision_box("WorkshopAwningPostCollider", Vector3(x - 8.55, y + 1.85, z + az), Vector3(0.32, 3.2, 0.32))
	_collision_box("WorkshopWorkbenchCollider", Vector3(x - 3.1, y + 1.05, z - 1.5), Vector3(4.25, 1.35, 1.90))
	_collision_box("WorkshopLatheGearCollider", Vector3(x + 2.95, y + 1.55, z - 2.45), Vector3(3.75, 2.35, 1.95))
	_collision_cylinder("WorkshopBoilerCollider", Vector3(x + 4.15, y + 1.95, z + 0.85), 0.98, 3.4)
	_add_smoke_plume(Vector3(x + 4.15, y + 9.15, z + 0.85), "WorkshopChimneySmoke")
	if art_profile != "explorer":
		var interior_light := OmniLight3D.new()
		interior_light.name = "WorkshopWarmHearth"
		interior_light.position = Vector3(x, y + 3.6, z)
		interior_light.light_color = Color("ffd18b")
		interior_light.light_energy = 1.4
		interior_light.omni_range = 12.0
		interior_light.shadow_enabled = false
		add_child(interior_light)
	_sign("FOUNDERS' WORKSHOP  /  G: ENGINEER A ROVER", Vector3(x, y + 6.10, z + 6.1), Color("ebdbb0"), 20.0)
	_make_beacon(x - 7.5, z + 7.4, Color("ffcf7b"))
	_register("The Founders' Workshop", x - 7.5, z + 7.4, "workshop", "Design your first working bridge. Collect parts, test a prototype, and revise your design.", "Timber x12")

func _make_ribbon_bridge() -> void:
	var d := _bridge_dir()
	var yaw := atan2(-d.y, d.x)
	var origin := Vector3(BRIDGE_CENTER.x, BRIDGE_DECK_Y, BRIDGE_CENTER.y)
	_bridge_origin = origin
	_bridge_yaw = yaw
	if _place_original_model("ribbon_bridge", origin, yaw) == null:
		_box(origin, Vector3(26.0, 0.4, 4.6), Color("a97d4c"), "RibbonBridgeFallback")

	var col_root := Node3D.new()
	col_root.name = "RibbonBridgeColliders"
	col_root.position = origin
	col_root.rotation.y = yaw
	add_child(col_root)
	_bridge_col_root = col_root

	# Intact near deck (x: -13.0 .. -3.9) & far deck (x: +0.6 .. +13.0) + emergency catwalk across gap
	_collision_box("BridgeDeckNear", Vector3(6.8, -0.18, 0.0), Vector3(12.4, 0.36, 4.3), col_root)
	_collision_box("BridgeDeckFar", Vector3(-8.45, -0.18, 0.0), Vector3(9.1, 0.36, 4.3), col_root)
	_collision_box("BridgeEmergencyCatwalk", Vector3(-1.65, -0.18, 1.15), Vector3(4.7, 0.36, 1.85), col_root)
	_collision_box("BridgeApproachRampNear", Vector3(13.5, -0.26, 0.0), Vector3(2.1, 0.24, 4.3), col_root, Vector3(0.0, 0.0, -0.14))
	_collision_box("BridgeApproachRampFar", Vector3(-13.5, -0.26, 0.0), Vector3(2.1, 0.24, 4.3), col_root, Vector3(0.0, 0.0, 0.14))

	# Guardrail barriers, cable anchor blocks, and tower piers so players/rovers cannot clip piers or drop off edges
	for sx in [-8.6, 8.6]:
		for sz in [-2.25, 2.25]:
			_collision_box("BridgeTowerPier", Vector3(sx, 3.4, sz), Vector3(1.65, 8.8, 1.15), col_root)
	for sx in [-13.1, 13.1]:
		for sz in [-2.1, 2.1]:
			_collision_box("BridgeCableAnchorCollider", Vector3(sx, 0.75, sz), Vector3(1.35, 1.4, 1.0), col_root)
	_collision_box("BridgeRailNorthNear", Vector3(6.0, 0.55, -2.08), Vector3(10.6, 1.1, 0.24), col_root)
	_collision_box("BridgeRailSouthNear", Vector3(6.0, 0.55, 2.08), Vector3(10.6, 1.1, 0.24), col_root)
	_collision_box("BridgeRailNorthFar", Vector3(-7.7, 0.55, -2.08), Vector3(7.2, 1.1, 0.24), col_root)
	_collision_box("BridgeRailSouthFar", Vector3(-7.7, 0.55, 2.08), Vector3(7.2, 1.1, 0.24), col_root)
	_collision_box("BridgeCatwalkRail", Vector3(-1.65, 0.55, 2.05), Vector3(5.0, 1.1, 0.22), col_root)

	# Restored full-width bridge carriage deck across damaged gap (revealed after repair & load test)
	bridge_restored_deck = Node3D.new()
	bridge_restored_deck.name = "BridgeRestoredSpan"
	bridge_restored_deck.visible = false
	col_root.add_child(bridge_restored_deck)
	_box(Vector3(-1.65, -0.14, -0.75), Vector3(5.0, 0.28, 2.55), Color("b8834d"), "RestoredTimberDeck", bridge_restored_deck)
	for bx in [-3.4, -1.65, 0.1]:
		_box(Vector3(bx, -0.34, -0.75), Vector3(0.45, 0.22, 2.75), Color("ae7954"), "RestoredCopperCrossbeam", bridge_restored_deck)
	_box(Vector3(-1.65, 0.52, -2.05), Vector3(4.9, 0.14, 0.18), Color("d39e51"), "RestoredCopperHandrail", bridge_restored_deck)
	_collision_box("BridgeRestoredGapCollider", Vector3(-1.65, -0.18, -0.85), Vector3(4.9, 0.36, 2.45), bridge_restored_deck)
	set_bridge_repaired_visual(false)

	# Bridge Load Test Lever Rig on near courtyard approach
	var lever_local := Vector3(-11.8, 0.0, -2.1)
	var lever_rig := Node3D.new()
	lever_rig.name = "BridgeLoadTestRig"
	lever_rig.position = lever_local
	col_root.add_child(lever_rig)
	_box(Vector3(0.0, 0.55, 0.0), Vector3(0.75, 1.1, 0.65), Color("455e66"), "LeverPedestal", lever_rig)
	_box(Vector3(0.0, 1.25, 0.0), Vector3(0.14, 0.72, 0.14), Color("d39e51"), "LeverHandle", lever_rig).rotation.z = -0.35
	_collision_box("BridgeLeverCollider", Vector3(0.0, 0.65, 0.0), Vector3(0.85, 1.3, 0.75), lever_rig)
	bridge_lever_pos = bridge_local_to_world(lever_local)

	# Freight Cart (420 kg supply wagon used for real load test & post-repair world crossing)
	freight_cart = Node3D.new()
	freight_cart.name = "FreightSupplyCart"
	col_root.add_child(freight_cart)
	_box(Vector3(0.0, 0.48, 0.0), Vector3(2.4, 0.22, 1.55), Color("7a5333"), "CartBed", freight_cart)
	_box(Vector3(0.0, 0.58, 0.0), Vector3(2.46, 0.06, 1.62), Color("34464e"), "CartBedTrim", freight_cart)
	_make_crafted_crate(freight_cart, Vector3(-0.38, 0.92, 0.0), Vector3(0.95, 0.68, 0.95), Color("9d6a45"), Color("5a3b26"), "CartCopperCrate")
	_make_crafted_crate(freight_cart, Vector3(0.56, 0.86, 0.0), Vector3(0.75, 0.56, 0.88), Color("4f9490"), Color("2e565c"), "CartGuildCrate")
	for wx in [-0.82, 0.82]:
		for wz in [-0.82, 0.82]:
			var w_mesh := _cylinder(Vector3(wx, 0.30, wz), 0.30, 0.16, Color("2e3c43"), "CartWheel", 10, freight_cart)
			w_mesh.rotation.x = PI * 0.5
	set_freight_cart_local_x(-9.4, 0.0)

	# Windward Route Trade Gate at far (Observatory) exit of Ribbon Bridge
	var gate_w := bridge_local_to_world(Vector3(16.2, 0.0, 0.0))
	var gate_local_y := maxf(0.0, height_at(gate_w.x, gate_w.z) - BRIDGE_DECK_Y)
	var gate_root := Node3D.new()
	gate_root.name = "WindwardRouteGate"
	gate_root.position = Vector3(16.2, gate_local_y, 0.0)
	col_root.add_child(gate_root)
	for gz in [-2.2, 2.2]:
		_box(Vector3(0.0, 1.35, gz), Vector3(0.55, 2.7, 0.55), Color("c4b79e"), "GateStonePillar", gate_root)
		_collision_box("GateStonePillarCollider", Vector3(0.0, 1.35, gz), Vector3(0.60, 2.7, 0.60), gate_root)
		var lantern := _cylinder(Vector3(0.0, 2.85, gz), 0.22, 0.34, Color("53696f"), "GateLantern", 8, gate_root)
		windward_gate_lanterns.append(lantern)
	windward_gate_bar = Node3D.new()
	windward_gate_bar.name = "GateBarrierPivot"
	windward_gate_bar.position = Vector3(0.0, 1.25, -2.0)
	gate_root.add_child(windward_gate_bar)
	_box(Vector3(0.0, 0.0, 2.0), Vector3(0.18, 0.20, 4.1), Color("d36d5c"), "GateCrossbar", windward_gate_bar)
	windward_gate_collider = StaticBody3D.new()
	windward_gate_collider.name = "WindwardGateBarrierCollider"
	windward_gate_collider.position = Vector3(0.0, 1.35, 0.0)
	var gate_col := CollisionShape3D.new()
	var gate_box := BoxShape3D.new()
	gate_box.size = Vector3(0.35, 2.7, 4.0)
	gate_col.shape = gate_box
	windward_gate_col_shape = gate_col
	windward_gate_collider.add_child(gate_col)
	gate_root.add_child(windward_gate_collider)
	windward_gate_label = Label3D.new()
	windward_gate_label.name = "WindwardGateSign"
	windward_gate_label.text = "WINDWARD ROUTE  /  BLOCKED: REPAIR SPAN OR FORD RIVER"
	windward_gate_label.font_size = 24
	windward_gate_label.pixel_size = 0.006
	windward_gate_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	windward_gate_label.modulate = Color("f0c77e")
	windward_gate_label.position = Vector3(0.0, 3.85, 0.0)
	gate_root.add_child(windward_gate_label)
	set_windward_unlocked_visual(false)

	var status_sign := Label3D.new()
	status_sign.name = "BridgeStatusSign"
	status_sign.text = "RIBBON BRIDGE  /  SPAN DAMAGED"
	status_sign.font_size = 30
	status_sign.pixel_size = 0.008
	status_sign.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	status_sign.modulate = Color("efc889")
	status_sign.position = origin + Vector3(0.0, 7.6, 0.0)
	add_child(status_sign)
	bridge_status_label = status_sign

	var beacon_xy := BRIDGE_CENTER - d * 14.5 + Vector2(-d.y, d.x) * 3.2
	_make_beacon(beacon_xy.x, beacon_xy.y, Color("67b9b3"))
	_register("The Ribbon Bridge", beacon_xy.x, beacon_xy.y, "challenge", "Historic wrought-copper suspension span across the Turquoise Gorge. Far span awaits full structural repair.", "Stone x7")

func bridge_local_to_world(local_pt: Vector3) -> Vector3:
	return _bridge_origin + Basis(Vector3.UP, _bridge_yaw) * local_pt

func world_to_bridge_local(world_pt: Vector3) -> Vector3:
	return Basis(Vector3.UP, -_bridge_yaw) * (world_pt - _bridge_origin)

func set_bridge_repaired_visual(repaired: bool) -> void:
	if bridge_restored_deck != null:
		bridge_restored_deck.visible = repaired
		for c in bridge_restored_deck.get_children():
			if c is StaticBody3D:
				(c as StaticBody3D).collision_layer = 1 if repaired else 0
				(c as StaticBody3D).collision_mask = 1 if repaired else 0
	if bridge_status_label != null:
		bridge_status_label.text = "RIBBON BRIDGE  /  SPAN RESTORED" if repaired else "RIBBON BRIDGE  /  SPAN DAMAGED"
		bridge_status_label.modulate = Color("83e8c7") if repaired else Color("efc889")

func set_windward_unlocked_visual(unlocked: bool) -> void:
	if windward_gate_bar != null:
		windward_gate_bar.rotation.x = -1.25 if unlocked else 0.0
	if windward_gate_collider != null:
		windward_gate_collider.collision_layer = 0 if unlocked else 1
		windward_gate_collider.collision_mask = 0 if unlocked else 1
	if windward_gate_col_shape != null:
		windward_gate_col_shape.disabled = unlocked
	if windward_gate_label != null:
		windward_gate_label.text = "WINDWARD ROUTE  /  OPEN FOR TRADE" if unlocked else "WINDWARD ROUTE  /  REPAIR BRIDGE OR CROSS FORD"
		windward_gate_label.modulate = Color("83e8c7") if unlocked else Color("f0c77e")
	for l in windward_gate_lanterns:
		if is_instance_valid(l):
			var m := _material(Color("efc889") if unlocked else Color("53696f"), 0.1, 0.3)
			if unlocked:
				m.emission_enabled = true
				m.emission = Color("f6c978")
				m.emission_energy_multiplier = 2.0
			l.material_override = m

func set_freight_cart_local_x(x_local: float, tilt_rad: float = 0.0) -> void:
	if freight_cart != null:
		freight_cart.position = Vector3(x_local, 0.0, -0.72)
		freight_cart.rotation.z = tilt_rad

func _make_waterwheel_mill(where: Vector2) -> void:
	var x := where.x; var z := where.y; var y := height_at(x, z)
	if _place_original_model("waterwheel_mill", Vector3(x, y, z), 0.12) == null:
		_box(Vector3(x, y + 2.0, z), Vector3(6.0, 4.0, 5.0), Color("d8c9ad"), "WaterwheelMillFallback")
	_collision_box("WaterwheelMillCollider", Vector3(x, y + 2.4, z), Vector3(6.6, 4.8, 5.6))
	_collision_box("WaterwheelWheelCollider", Vector3(x - 3.8, y + 2.2, z), Vector3(1.5, 4.4, 4.4))
	_collision_box("WaterwheelSluiceCollider", Vector3(x - 4.2, y + 2.1, z - 0.4), Vector3(2.4, 4.4, 1.5))

func _make_observatory(where: Vector2) -> void:
	var x := where.x; var z := where.y; var y := height_at(x, z)
	if _place_original_model("astral_observatory", Vector3(x, y, z)) == null:
		_cylinder(Vector3(x, y + 2.0, z), 7.2, 4, Color("d6c9b0"), "AstralLibraryFallback", 24)
		var ring := TorusMesh.new()
		ring.inner_radius = 4.3
		ring.outer_radius = 4.9
		var portal := _object(ring, Vector3(x, y + 12, z), Color("efd19a"), "CelestialOrreryFallback")
		portal.rotation.x = PI * 0.52
	_collision_cylinder("ObservatoryOuterPlinthCollider", Vector3(x, y + 0.35, z), 6.75, 0.72)
	_collision_cylinder("ObservatoryInnerPlinthCollider", Vector3(x, y + 0.82, z), 5.90, 0.38)
	_collision_box("ObservatoryEntryRamp", Vector3(x, y + 0.41, z + 7.70), Vector3(3.8, 0.22, 3.28), self, Vector3(0.341, 0.0, 0.0))
	_collision_box("ObservatoryEntryLanding", Vector3(x, y + 0.90, z + 5.85), Vector3(3.8, 0.22, 1.00))
	_collision_cylinder("ObservatoryPedestalCollider", Vector3(x, y + 3.5, z), 0.60, 6.2)
	for i in range(8):
		var angle := TAU * (float(i) + 0.5) / 8.0
		_collision_box("AstralColumnCollider", Vector3(x + cos(angle) * 5.45, y + 3.2, z + sin(angle) * 5.45), Vector3(0.76, 5.3, 0.76))
	_sign("ASTRAL OBSERVATORY  /  LOOK UP", Vector3(x, y + 15.2, z), Color("d5c1f3"))
	_make_beacon(x + 8, z + 4, Color("c0a1ff"))
	_register("Celestial Observatory", x + 8, z + 4, "astronomy", "Map a star path. Use angles, observation, and logic to guide a skyship.", "Stardust x6")

func _make_foundry(where: Vector2) -> void:
	var x := where.x; var z := where.y; var y := height_at(x, z)
	if _place_original_model("copperglass_foundry", Vector3(x, y, z)) == null:
		for i in range(4):
			var xx := x - 6 + float(i) * 3.5
			_box(Vector3(xx, y + 2.7, z), Vector3(2.6, 5.5, 9.5), Color("6b7f84"), "IronFoundryVats")
			_cylinder(Vector3(xx, y + 6.3, z - 1.3), 0.8, 2.3, Color("bd895e"), "CopperExhaust")
	# Exterior copper pipework, furnace hearth glow grates & stone apron trim for close-up detail
	var copper_pipe_mat := _material(Color("b67a4e"), 0.72, 0.32)
	var slate_trim_mat := _material(Color("2b3d46"), 0.55, 0.48)
	var furnace_glow_mat := _material(Color("ffae52"), 0.1, 0.25)
	furnace_glow_mat.emission_enabled = true
	furnace_glow_mat.emission = Color("ff8e38")
	furnace_glow_mat.emission_energy_multiplier = 1.65
	for px in [-2.4, 2.4]:
		var pipe := _cylinder(Vector3(x + px, y + 3.2, z + 3.95), 0.22, 4.6, Color("b67a4e"), "FoundryExteriorPipe", 10)
		pipe.material_override = copper_pipe_mat
		var collar := _cylinder(Vector3(x + px, y + 1.4, z + 3.95), 0.30, 0.24, Color("2b3d46"), "FoundryPipeCollar", 10)
		collar.material_override = slate_trim_mat
	var header_pipe := _cylinder(Vector3(x, y + 5.2, z + 3.95), 0.24, 5.6, Color("b67a4e"), "FoundryManifoldPipe", 10)
	header_pipe.rotation.z = PI * 0.5
	header_pipe.material_override = copper_pipe_mat
	for gx in [-2.6, 2.6]:
		var hearth := _box(Vector3(x + gx, y + 1.55, z + 3.65), Vector3(1.85, 1.15, 0.22), Color("ffae52"), "FoundryFurnaceHearth")
		hearth.material_override = furnace_glow_mat
		for bi in range(-2, 3):
			_box(Vector3(x + gx + float(bi) * 0.36, y + 1.55, z + 3.78), Vector3(0.08, 1.18, 0.08), Color("24343c"), "FoundryHearthGrate").material_override = slate_trim_mat
	_box(Vector3(x, y + 0.16, z + 5.95), Vector3(8.4, 0.32, 2.1), Color("6e6759"), "FoundryLoadingApron")
	if art_profile != "explorer":
		var furnace_light := OmniLight3D.new()
		furnace_light.name = "FoundryHearthLight"
		furnace_light.position = Vector3(x, y + 2.2, z + 5.2)
		furnace_light.light_color = Color("ffa95c")
		furnace_light.light_energy = 1.35
		furnace_light.omni_range = 11.0
		furnace_light.shadow_enabled = false
		add_child(furnace_light)
	_collision_box("FoundryPlinthCollider", Vector3(x, y + 0.45, z), Vector3(14.4, 0.90, 11.6))
	_collision_box("FoundryMainCollider", Vector3(x, y + 3.0, z - 0.5), Vector3(11.6, 6.0, 8.2))
	for vz in [-1.5, 1.8]:
		_collision_cylinder("FoundryVatCollider", Vector3(x + 6.2, y + 2.5, z + vz), 1.10, 4.2)
	_collision_box("FoundryFlywheelCollider", Vector3(x - 5.9, y + 2.8, z + 3.8), Vector3(1.8, 5.4, 4.2))
	_add_smoke_plume(Vector3(x, y + 9.9, z - 1.6), "FoundryChimneySmoke")
	_make_beacon(x, z + 8, Color("f3ad5d"))
	_register("Copperglass Foundry", x, z + 8, "industry", "Experiment with force, mass, and machine efficiency.", "Alloy x8")

func _make_engineering_arena(where: Vector2) -> void:
	var x := where.x; var z := where.y; var y := height_at(x, z)
	# Grounded stone apron + dark slate-asphalt tarmac test pad (no white sunlight blowout!)
	_box(Vector3(x, y + 0.25, z), Vector3(24.0, 0.5, 19.0), Color("6e6658"), "TrialArena")
	var pad := _box(Vector3(x, y + 0.51, z), Vector3(23.2, 0.04, 18.2), Color("364249"), "TrialArenaSurface")
	pad.material_override = _material(Color("364249"), 0.02, 0.90)
	# Painted lane boundary stripes around tarmac deck
	var stripe_mat := _material(Color("d6b26f"), 0.0, 0.80)
	for sz in [-8.4, 8.4]:
		_box(Vector3(x, y + 0.535, z + sz), Vector3(22.0, 0.02, 0.24), Color("d6b26f"), "TrialLaneEdge").material_override = stripe_mat
	for sx in [-10.9, 10.9]:
		_box(Vector3(x + sx, y + 0.535, z), Vector3(0.24, 0.02, 16.8), Color("d6b26f"), "TrialLaneEdge").material_override = stripe_mat
	# Center rover start lane & checkered start/finish strip at (21, 46) leading toward Gate 1 (21, 62)
	for cz in range(-6, 8, 2):
		_box(Vector3(21.0, y + 0.536, 46.0 + float(cz) * 0.9), Vector3(0.28, 0.02, 1.05), Color("58b3a8"), "TrialCenterLine")
	for ci in range(-4, 5):
		var col_c := Color("e6dcc4") if absi(ci) % 2 == 0 else Color("1f2c33")
		_box(Vector3(21.0 + float(ci) * 0.58, y + 0.54, 46.0), Vector3(0.54, 0.025, 0.56), col_c, "TrialStartLine")
	_collision_box("TrialArenaCollider", Vector3(x, y + 0.25, z), Vector3(24, 0.5, 19))
	for side in [-1, 1]:
		for i in range(5):
			var xx := x - 9 + i * 4.5
			_box(Vector3(xx, y + 0.72, z + side * 8.8), Vector3(0.38, 0.95, 0.38), Color("b88b4e"), "TrialBoundaryPost")
	_make_beacon(x + 13, z, Color("77f0da"))
	_register("The Trial Grounds", x + 13, z, "challenge", "Build machines and race across terrain. More physics stages are specified in the production bible.", "Blueprint Token x1")

func _make_grove(where: Vector2) -> void:
	var x := where.x; var z := where.y
	_cylinder(Vector3(x, height_at(x, z) + 0.2, z), 9, 0.4, Color("b3ba87"), "GroveSanctuary")
	_make_beacon(x + 8, z - 3, Color("96f3b2"))
	_register("Verdant Living Laboratory", x + 8, z - 3, "ecology", "Create renewable machines and study living systems without harming them.", "Seedglass x8")

func _make_sunken_vault_hollow(where: Vector2) -> void:
	var x := where.x; var z := where.y
	var y := height_at(x, z)
	_cylinder(Vector3(x, y + 0.08, z), 9.2, 0.16, Color("3c494e"), "VaultBasaltFloor", 16)
	# Outer amphitheater stone ring & canyon approach markers (interior r < 8m left open for GenesisWorldContraptions vault pillars & core)
	for i in range(10):
		var a := float(i) * TAU / 10.0
		if absf(a - PI * 0.5) < 0.55:
			continue
		var px := x + cos(a) * 11.4
		var pz := z + sin(a) * 11.4
		var py := height_at(px, pz)
		_box(Vector3(px, py + 1.9, pz), Vector3(1.5, 4.2, 1.5), Color("4f5e62"), "VaultBasaltMonolith")
		_box(Vector3(px, py + 4.15, pz), Vector3(1.72, 0.42, 1.72), Color("798784"), "VaultMonolithCap")
	_make_signpost(Vector2(15.2, -16.0), 0.12, "BASALT CANYON ↑\n   SUNKEN LOOM VAULT")
	_make_beacon(x + 9.2, z + 6.5, Color("7ee9cb"))
	_register("Sunken Loom Vault", x + 9.2, z + 6.5, "mystery", "Deep beneath Founders' Valley rests the harmonic heart of the First Loom — sealed behind three resonant chambers.", "Master Conduit")
	# Register Waterwheel Mill landmark cleanly after existing landmarks
	var my := height_at(-15.6, -27.2)
	_sign("WINDWARD WATERWHEEL MILL  /  SLUICE & GEAR TRAIN", Vector3(-15.6, my + 6.4, -27.2), Color("cfe6f4"), 24.0)
	_register("Windward Mill", -15.6, -27.2, "hydraulics", "Regulate headwater flow and couple 1:4 mechanical advantage from waterwheel to Windward aqueduct pump.", "Timber x12 / Alloy x4")

func _make_beacon(x: float, z: float, color: Color) -> void:
	var y := height_at(x, z)
	_cylinder(Vector3(x, y + 0.22, z), 0.92, 0.44, Color("5a6a6e"), "QuestBeaconPlinth", 8)
	_cylinder(Vector3(x, y + 1.05, z), 0.56, 1.35, Color("445963"), "QuestBeaconPedestal", 8)
	var trim := _cylinder(Vector3(x, y + 1.75, z), 0.66, 0.16, Color("d8a354"), "QuestBeaconCollar", 8)
	trim.material_override = _material(Color("d8a354"), 0.72, 0.32)

	# Faceted octagonal crystal floating inside rotating brass gimbal ring
	var core := CylinderMesh.new()
	core.top_radius = 0.02
	core.bottom_radius = 0.42
	core.height = 0.65
	core.radial_segments = 6
	var crystal_pivot := Node3D.new()
	crystal_pivot.name = "QuestBeaconCrystalPivot"
	crystal_pivot.position = Vector3(x, y + 2.55, z)
	add_child(crystal_pivot)
	var mat := _material(color, 0.18, 0.20)
	mat.emission_enabled = true
	mat.emission = color
	mat.emission_energy_multiplier = 1.35
	var top_c := _object(core, Vector3(0, 0.32, 0), color, "QuestBeaconCrystal", crystal_pivot)
	top_c.material_override = mat
	var bot_c := _object(core, Vector3(0, -0.32, 0), color, "QuestBeaconCrystalBottom", crystal_pivot)
	bot_c.rotation.x = PI
	bot_c.material_override = mat
	_spinners.append({"node": crystal_pivot, "axis": Vector3.UP, "speed": 0.95})

	var gimbal := TorusMesh.new()
	gimbal.inner_radius = 0.56
	gimbal.outer_radius = 0.65
	gimbal.rings = 16
	gimbal.ring_segments = 6
	var g_node := _object(gimbal, Vector3(x, y + 2.55, z), Color("d8a354"), "QuestBeaconGimbal")
	g_node.material_override = _material(Color("d8a354"), 0.75, 0.30)
	g_node.rotation.x = 0.65
	_spinners.append({"node": g_node, "axis": Vector3(0.4, 0.9, 0.0).normalized(), "speed": -0.75})

static func is_tree_excluded(x: float, z: float) -> bool:
	var p := Vector2(x, z)
	# Central courtyard, workshop, player spawn, rover start
	if p.distance_to(Vector2(3.0, 8.0)) < 24.0: return true
	# Reflecting lake & landmarks
	if p.distance_to(Vector2(-54.0, 44.0)) < 23.0: return true
	if p.distance_to(Vector2(-59.0, -41.0)) < 16.0: return true
	if p.distance_to(Vector2(64.0, -39.0)) < 16.0: return true
	if p.distance_to(Vector2(28.0, 50.0)) < 22.0: return true
	if p.distance_to(Vector2(-38.0, 36.0)) < 15.0: return true
	if p.distance_to(Vector2(-15.6, -27.2)) < 11.0: return true
	if p.distance_to(BRIDGE_CENTER) < 16.5: return true
	if p.distance_to(Vector2(-28.0, -54.0)) < 18.0: return true
	# River gorge corridor
	if _river_distance(x, z) < 9.5: return true
	# Stone roads & Basalt Canyon Vault pass
	if _dist_to_segment_2d(p, Vector2(0.0, 6.0), Vector2(-66.0, -34.0)) < 7.0: return true
	if _dist_to_segment_2d(p, Vector2(0.0, 5.0), Vector2(66.0, -38.0)) < 7.0: return true
	if _dist_to_segment_2d(p, Vector2(16.5, -5.8), Vector2(18.0, -64.0)) < 7.8: return true
	if p.distance_to(Vector2(18.0, -64.0)) < 17.5: return true
	if p.distance_to(Vector2(18.0, -49.0)) < 10.5: return true
	# Proving grounds start & 6-gate circuit corridor
	if p.distance_to(Vector2(21.0, 46.0)) < 14.0: return true
	var track: Array[Vector2] = [
		Vector2(21.0, 46.0), Vector2(21.0, 62.0), Vector2(42.0, 70.0),
		Vector2(63.0, 57.0), Vector2(57.0, 39.0), Vector2(35.0, 32.0),
		Vector2(21.0, 46.0)
	]
	for i in range(track.size() - 1):
		if _dist_to_segment_2d(p, track[i], track[i + 1]) < 11.5:
			return true
	return false

func _build_valley_perimeter_rim() -> void:
	# Distant non-colliding mountain/foothill rim around the playable 190m valley square
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var segs := 36 if art_profile == "explorer" else 56
	var r_inner := EXTENT - 1.5
	var r_mid := EXTENT + 44.0
	var r_outer := EXTENT + 118.0
	var c_inner := Color("567d62")
	var c_mid := Color("628473")
	var c_outer := Color("7b9ba0")
	for i in range(segs):
		var a0 := float(i) * TAU / float(segs)
		var a1 := float(i + 1) * TAU / float(segs)
		var pts := []
		for a in [a0, a1]:
			var ca := cos(a)
			var sa := sin(a)
			# Map circle onto playable square edge seamlessly
			var scale_sq := 1.0 / maxf(absf(ca), absf(sa))
			var sx := ca * scale_sq * r_inner
			var sz := sa * scale_sq * r_inner
			var p_in := Vector3(sx, height_at(sx, sz) - 0.35, sz)
			var ridge_h := 9.0 + 8.5 * absf(sin(a * 3.0 + 0.4)) + 4.5 * cos(a * 7.0)
			var p_mid := Vector3(ca * r_mid * maxf(1.0, scale_sq * 0.78), p_in.y + ridge_h, sa * r_mid * maxf(1.0, scale_sq * 0.78))
			var peak_h := ridge_h + 10.0 + 9.0 * absf(cos(a * 5.0 - 0.7))
			var p_out := Vector3(ca * r_outer, p_in.y + peak_h, sa * r_outer)
			pts.append([p_in, p_mid, p_out])
		var q0: Array = pts[0]
		var q1: Array = pts[1]
		# Inner -> Mid band
		st.set_color(c_inner); st.add_vertex(q0[0])
		st.set_color(c_mid); st.add_vertex(q0[1])
		st.set_color(c_inner); st.add_vertex(q1[0])
		st.set_color(c_inner); st.add_vertex(q1[0])
		st.set_color(c_mid); st.add_vertex(q0[1])
		st.set_color(c_mid); st.add_vertex(q1[1])
		# Mid -> Outer peak band
		st.set_color(c_mid); st.add_vertex(q0[1])
		st.set_color(c_outer); st.add_vertex(q0[2])
		st.set_color(c_mid); st.add_vertex(q1[1])
		st.set_color(c_mid); st.add_vertex(q1[1])
		st.set_color(c_outer); st.add_vertex(q0[2])
		st.set_color(c_outer); st.add_vertex(q1[2])
	st.generate_normals()
	var rim := MeshInstance3D.new()
	rim.name = "DistantValleyMountainRim"
	rim.mesh = st.commit()
	var mat := _material(Color.WHITE, 0.0, 0.96)
	mat.vertex_color_use_as_albedo = true
	rim.material_override = mat
	add_child(rim)

func _build_canopy_mesh() -> ArrayMesh:
	# Smooth indexed multi-lobe broadleaf foliage cluster (zero blocky flat-faceted polygons!)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var lobes := [
		{"pos": Vector3(0.0, 0.12, 0.0), "rx": 1.80, "ry": 1.32, "rz": 1.76, "col": Color("d2e2ce")},
		{"pos": Vector3(0.88, 0.62, 0.48), "rx": 1.28, "ry": 1.05, "rz": 1.24, "col": Color("e2eed8")},
		{"pos": Vector3(-0.84, 0.78, -0.42), "rx": 1.22, "ry": 1.02, "rz": 1.18, "col": Color("e8f2de")},
		{"pos": Vector3(-0.45, 0.42, 0.85), "rx": 1.12, "ry": 0.94, "rz": 1.12, "col": Color("deead4")},
		{"pos": Vector3(0.55, 0.55, -0.78), "rx": 1.08, "ry": 0.90, "rz": 1.08, "col": Color("e6f0da")},
		{"pos": Vector3(0.06, 1.44, -0.06), "rx": 1.20, "ry": 1.02, "rz": 1.18, "col": Color("f6fae9")},
	]
	var sph := SphereMesh.new()
	sph.radius = 1.0
	sph.height = 2.0
	sph.radial_segments = 8 if art_profile == "explorer" else 12
	sph.rings = 5 if art_profile == "explorer" else 7
	var arrays := sph.get_mesh_arrays()
	var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var idxs: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
	var v_base := 0
	for lobe in lobes:
		var center: Vector3 = lobe["pos"]
		var rx: float = lobe["rx"]
		var ry: float = lobe["ry"]
		var rz: float = lobe["rz"]
		var col: Color = lobe["col"]
		for vi in range(verts.size()):
			var v := verts[vi]
			var warp := 1.0 + 0.11 * sin(v.x * 3.5 + v.z * 2.7 + center.x) + 0.06 * cos(v.y * 3.9)
			var pt := center + Vector3(v.x * rx * warp, v.y * ry * warp, v.z * rz * warp)
			var shade := col.darkened(clampf(-v.y * 0.24, 0.0, 0.26))
			st.set_color(shade)
			st.add_vertex(pt)
		for ii in range(idxs.size()):
			st.add_index(v_base + idxs[ii])
		v_base += verts.size()
	st.generate_normals()
	return st.commit()

func _build_trunk_mesh() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rings := [
		{"y": -1.55, "r": 0.56}, # Flared roots
		{"y": -1.05, "r": 0.34},
		{"y": 0.0, "r": 0.26},
		{"y": 1.15, "r": 0.20},
		{"y": 1.85, "r": 0.13},
	]
	var segs := 8 if art_profile == "explorer" else 10
	var ring_idxs: Array[Array] = []
	var v_idx := 0
	for r in rings:
		var idxs: Array[int] = []
		for i in range(segs):
			var a := float(i) * TAU / float(segs)
			var flare := 1.0 + (0.20 * sin(a * 3.0) if float(r["y"]) < -1.2 else 0.0)
			st.add_vertex(Vector3(cos(a) * float(r["r"]) * flare, float(r["y"]), sin(a) * float(r["r"]) * flare))
			idxs.append(v_idx)
			v_idx += 1
		ring_idxs.append(idxs)
	for ri in range(ring_idxs.size() - 1):
		var r0: Array = ring_idxs[ri]
		var r1: Array = ring_idxs[ri + 1]
		for i in range(segs):
			var ni := (i + 1) % segs
			st.add_index(r0[i]); st.add_index(r1[i]); st.add_index(r1[ni])
			st.add_index(r0[i]); st.add_index(r1[ni]); st.add_index(r0[ni])
	st.generate_normals()
	return st.commit()

func _build_meadow_grass_mesh() -> ArrayMesh:
	# Lush multi-blade curved meadow grass tuft (warm sunlit tips blending into meadow floor)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var blades := 10 if art_profile == "explorer" else 14
	for bi in range(blades):
		var ang := float(bi) * TAU / float(blades) + 0.18
		var dist_r := 0.14 + float(bi % 3) * 0.11
		var ox := cos(ang) * dist_r
		var oz := sin(ang) * dist_r
		var dx := -sin(ang) * 0.095
		var dz := cos(ang) * 0.095
		var h := 0.28 + float(bi % 4) * 0.075
		var lean_mid := 0.08
		var lean_tip := 0.20
		var b0 := Vector3(ox - dx, 0.0, oz - dz)
		var b1 := Vector3(ox + dx, 0.0, oz + dz)
		var m0 := Vector3(ox - dx * 0.55 + cos(ang) * lean_mid, h * 0.52, oz - dz * 0.55 + sin(ang) * lean_mid)
		var m1 := Vector3(ox + dx * 0.55 + cos(ang) * lean_mid, h * 0.52, oz + dz * 0.55 + sin(ang) * lean_mid)
		var tip := Vector3(ox + cos(ang) * lean_tip, h, oz + sin(ang) * lean_tip)
		var col_base := Color(0.82, 0.88, 0.78)
		var col_mid := Color(0.92, 0.96, 0.84)
		var col_tip := Color(1.0, 1.0, 0.90)
		st.set_normal(Vector3.UP); st.set_color(col_base); st.set_uv(Vector2(0.0, 0.0)); st.add_vertex(b0)
		st.set_normal(Vector3.UP); st.set_color(col_base); st.set_uv(Vector2(1.0, 0.0)); st.add_vertex(b1)
		st.set_normal(Vector3.UP); st.set_color(col_mid); st.set_uv(Vector2(0.0, 0.5)); st.add_vertex(m0)
		st.set_normal(Vector3.UP); st.set_color(col_base); st.set_uv(Vector2(1.0, 0.0)); st.add_vertex(b1)
		st.set_normal(Vector3.UP); st.set_color(col_mid); st.set_uv(Vector2(1.0, 0.5)); st.add_vertex(m1)
		st.set_normal(Vector3.UP); st.set_color(col_mid); st.set_uv(Vector2(0.0, 0.5)); st.add_vertex(m0)
		st.set_normal(Vector3.UP); st.set_color(col_mid); st.set_uv(Vector2(0.0, 0.5)); st.add_vertex(m0)
		st.set_normal(Vector3.UP); st.set_color(col_mid); st.set_uv(Vector2(1.0, 0.5)); st.add_vertex(m1)
		st.set_normal(Vector3.UP); st.set_color(col_tip); st.set_uv(Vector2(0.5, 1.0)); st.add_vertex(tip)
	return st.commit()

func _build_boulder_mesh() -> ArrayMesh:
	# Faceted stratified limestone/moss boulder (craggy rock planes, never smooth soap bars!)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var sph := SphereMesh.new()
	sph.radius = 1.0
	sph.height = 1.4
	sph.radial_segments = 6
	sph.rings = 3
	var arrays := sph.get_mesh_arrays()
	var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var idxs: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
	var moss := Color("698061")
	var stone := Color("8d8777")
	var dark := Color("595e5b")
	for i in range(0, idxs.size(), 3):
		var pts: Array[Vector3] = []
		for k in range(3):
			var v := verts[idxs[i + k]]
			var warp := 1.0 + 0.24 * sin(v.x * 4.2 + v.z * 3.1) + 0.14 * cos(v.y * 5.1 - v.x * 2.3)
			var py := v.y * 0.68
			if py < -0.2:
				py *= 0.72
			pts.append(Vector3(v.x * warp, py, v.z * warp))
		var fn := (pts[1] - pts[0]).cross(pts[2] - pts[0]).normalized()
		var up_w := clampf(absf(fn.y), 0.0, 1.0)
		var col := stone.lerp(moss, up_w * 0.45)
		if pts[0].y + pts[1].y + pts[2].y < -0.15:
			col = col.lerp(dark, 0.45)
		for pt in pts:
			st.set_color(col)
			st.add_vertex(pt)
	st.generate_normals()
	return st.commit()

func _build_reed_mesh() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for blade in [-0.24, 0.0, 0.24]:
		var b0 := Vector3(blade - 0.05, 0.0, 0.0)
		var b1 := Vector3(blade + 0.05, 0.0, 0.04)
		var tip := Vector3(blade * 1.4, 0.95 + absf(blade) * 0.4, 0.06)
		st.set_color(Color("3b6149")); st.add_vertex(b0)
		st.set_color(Color("3b6149")); st.add_vertex(b1)
		st.set_color(Color("7b9a66")); st.add_vertex(tip)
	st.generate_normals()
	return st.commit()

func _build_forest_and_ecology() -> void:
	var seeded := RandomNumberGenerator.new()
	seeded.seed = 20271123
	var trunk := _build_trunk_mesh()
	var crown := _build_canopy_mesh()

	var trunks := MultiMesh.new(); var crowns := MultiMesh.new()
	trunks.transform_format = MultiMesh.TRANSFORM_3D
	crowns.transform_format = MultiMesh.TRANSFORM_3D
	crowns.use_colors = true
	trunks.mesh = trunk; crowns.mesh = crown
	trunks.instance_count = tree_instances; crowns.instance_count = tree_instances
	var placed_trees := 0
	var attempts := 0
	tree_positions.clear()
	while placed_trees < tree_instances and attempts < tree_instances * 35:
		attempts += 1
		var x := seeded.randf_range(-88.0, 88.0)
		var z := seeded.randf_range(-88.0, 88.0)
		if is_tree_excluded(x, z):
			continue
		var y := height_at(x, z)
		var s := seeded.randf_range(0.80, 1.72)
		var yaw := seeded.randf_range(0.0, TAU)
		var basis := Basis(Vector3.UP, yaw).scaled(Vector3(s, s, s))
		trunks.set_instance_transform(placed_trees, Transform3D(basis, Vector3(x, y + 1.55 * s, z)))
		crowns.set_instance_transform(placed_trees, Transform3D(basis, Vector3(x, y + 3.45 * s, z)))
		var tint := Color("55835c").lerp(Color("7aa262"), seeded.randf())
		crowns.set_instance_color(placed_trees, tint)
		tree_positions.append(Vector2(x, z))
		placed_trees += 1
	while placed_trees < tree_instances:
		var angle := float(placed_trees) * 2.39996
		var x := cos(angle) * 84.0
		var z := sin(angle) * 84.0
		var y := height_at(x, z)
		trunks.set_instance_transform(placed_trees, Transform3D(Basis(), Vector3(x, y + 1.55, z)))
		crowns.set_instance_transform(placed_trees, Transform3D(Basis(), Vector3(x, y + 3.45, z)))
		crowns.set_instance_color(placed_trees, Color("55835c"))
		tree_positions.append(Vector2(x, z))
		placed_trees += 1
	var base := MultiMeshInstance3D.new(); base.name = "Instanced_Forest_Trunks"; base.multimesh = trunks; base.material_override = _material(Color("5d483b")); add_child(base)
	var leaves := MultiMeshInstance3D.new(); leaves.name = "Instanced_Forest_Canopies"; leaves.multimesh = crowns
	if art_profile == "explorer":
		var c_mat := _material(Color.WHITE, 0.0, 0.88)
		c_mat.vertex_color_use_as_albedo = true
		leaves.material_override = c_mat
	else:
		var sway_sh := Shader.new()
		sway_sh.code = """
shader_type spatial;
render_mode cull_back;
uniform float time_s = 0.0;
varying vec3 v_wnrm;
void vertex() {
	vec3 wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	v_wnrm = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
	float gust = sin(time_s * 1.45 + wp.x * 0.25 + wp.z * 0.22) * 0.09;
	VERTEX.x += gust * max(0.0, VERTEX.y + 0.5);
	VERTEX.z += cos(time_s * 1.15 + wp.z * 0.3) * 0.05 * max(0.0, VERTEX.y + 0.5);
}
void fragment() {
	float sun_wrap = clamp(dot(normalize(v_wnrm), normalize(vec3(-0.62, 0.55, -0.56))) * 0.5 + 0.5, 0.0, 1.0);
	ALBEDO = COLOR.rgb * mix(0.80, 1.16, sun_wrap);
	ROUGHNESS = 0.86;
}
"""
		var c_sm := ShaderMaterial.new()
		c_sm.shader = sway_sh
		_grass_mats.append(c_sm)
		leaves.material_override = c_sm
	add_child(leaves)

	# Layered Limestone Boulders along riverbanks & cliffs
	var boulder_count := 36 if art_profile == "explorer" else 110
	var boulders := MultiMesh.new()
	boulders.transform_format = MultiMesh.TRANSFORM_3D
	boulders.mesh = _build_boulder_mesh()
	boulders.instance_count = boulder_count
	var b_placed := 0
	var b_att := 0
	while b_placed < boulder_count and b_att < boulder_count * 25:
		b_att += 1
		var x := seeded.randf_range(-84.0, 84.0)
		var z := seeded.randf_range(-84.0, 84.0)
		var rd := _river_distance(x, z)
		if rd < 3.6 or rd > 11.5:
			continue
		if _dist_to_segment_2d(Vector2(x, z), Vector2(0, 6), Vector2(-66, -34)) < 5.5:
			continue
		var y := height_at(x, z)
		if y > 4.2:
			continue
		var eps := 0.7
		var nrm_y := Vector3(height_at(x - eps, z) - height_at(x + eps, z), 2.0 * eps, height_at(x, z - eps) - height_at(x, z + eps)).normalized().y
		if nrm_y < 0.78:
			continue
		var s := seeded.randf_range(0.55, 1.85)
		var basis := Basis(Vector3.UP, seeded.randf_range(0, TAU)).scaled(Vector3(s, s * 0.8, s * 1.15))
		boulders.set_instance_transform(b_placed, Transform3D(basis, Vector3(x, y + 0.15 * s, z)))
		b_placed += 1
	while b_placed < boulder_count:
		boulders.set_instance_transform(b_placed, Transform3D(Basis().scaled(Vector3.ONE * 0.8), Vector3(-27.0 + float(b_placed) * 0.1, WATER_Y + 0.1, -46.0)))
		b_placed += 1
	var b_inst := MultiMeshInstance3D.new(); b_inst.name = "Instanced_RiverBoulders"; b_inst.multimesh = boulders
	var b_mat := _material(Color.WHITE, 0.02, 0.94)
	b_mat.vertex_color_use_as_albedo = true
	b_inst.material_override = b_mat
	add_child(b_inst)

	# Shoreline Reeds & Meadow Grass Tufts
	var reed_count := 120 if art_profile == "explorer" else 420
	var reeds := MultiMesh.new()
	reeds.transform_format = MultiMesh.TRANSFORM_3D
	reeds.mesh = _build_reed_mesh()
	reeds.instance_count = reed_count
	var r_placed := 0
	var r_att := 0
	while r_placed < reed_count and r_att < reed_count * 20:
		r_att += 1
		var x := seeded.randf_range(-78.0, 78.0)
		var z := seeded.randf_range(-72.0, 72.0)
		var rd := _river_distance(x, z)
		var near_river := rd >= 4.0 and rd <= 9.2
		if not near_river:
			continue
		var y := height_at(x, z)
		if y < WATER_Y - 0.15:
			continue
		var s := seeded.randf_range(0.65, 1.35)
		var basis := Basis(Vector3.UP, seeded.randf_range(0, TAU)).scaled(Vector3(s, s, s))
		reeds.set_instance_transform(r_placed, Transform3D(basis, Vector3(x, y, z)))
		r_placed += 1
	while r_placed < reed_count:
		reeds.set_instance_transform(r_placed, Transform3D(Basis(), Vector3(-20.0, height_at(-20.0, 20.0), 20.0)))
		r_placed += 1
	var r_inst := MultiMeshInstance3D.new(); r_inst.name = "Instanced_ShorelineReeds"; r_inst.multimesh = reeds
	var r_mat := _material(Color.WHITE, 0.0, 0.86)
	r_mat.vertex_color_use_as_albedo = true
	r_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	r_inst.material_override = r_mat
	add_child(r_inst)

	# Meadow Grass Tufts across sunny valley slopes & courtyard perimeter (never on stone roads or arenas)
	var grass_count := grass_instances
	var grass_mm := MultiMesh.new()
	grass_mm.transform_format = MultiMesh.TRANSFORM_3D
	grass_mm.use_colors = true
	grass_mm.mesh = _build_meadow_grass_mesh()
	grass_mm.instance_count = grass_count
	var g_placed := 0
	var g_att := 0
	while g_placed < grass_count and g_att < grass_count * 22:
		g_att += 1
		# Bias 40% of grass tufts into the scenic inner valley ring (r=13.5..48m) around courtyard/river/roads
		var near_ring := (g_placed % 5) < 2
		var x := seeded.randf_range(-46.0, 46.0) if near_ring else seeded.randf_range(-78.0, 78.0)
		var z := seeded.randf_range(-42.0, 46.0) if near_ring else seeded.randf_range(-72.0, 72.0)
		if _road_mask_at(x, z) > 0.06 or _river_distance(x, z) < 5.4:
			continue
		if Vector2(x, z).distance_to(Vector2(3.0, 10.5)) < 13.8:
			continue
		if absf(x - 28.0) < 13.5 and absf(z - 50.0) < 11.0:
			continue
		if Vector2(x, z).distance_to(Vector2(-38.0, 36.0)) < 9.5:
			continue
		var y := height_at(x, z)
		if y < WATER_Y + 0.25 or y > 10.5:
			continue
		var gs := seeded.randf_range(0.85, 1.45)
		var gb := Basis(Vector3.UP, seeded.randf_range(0.0, TAU)).scaled(Vector3(gs, gs, gs))
		grass_mm.set_instance_transform(g_placed, Transform3D(gb, Vector3(x, y - 0.02, z)))
		grass_mm.set_instance_color(g_placed, Color("5a8652").lerp(Color("7ca35c"), seeded.randf()))
		g_placed += 1
	while g_placed < grass_count:
		grass_mm.set_instance_transform(g_placed, Transform3D(Basis(), Vector3(-22.0, height_at(-22.0, 22.0), 22.0)))
		grass_mm.set_instance_color(g_placed, Color("5a8652"))
		g_placed += 1
	var g_inst := MultiMeshInstance3D.new()
	g_inst.name = "Instanced_MeadowGrass"
	g_inst.multimesh = grass_mm
	if art_profile == "explorer":
		g_inst.material_override = r_mat
	else:
		var g_sh := Shader.new()
		g_sh.code = """
shader_type spatial;
render_mode cull_disabled;
uniform float time_s = 0.0;
void vertex() {
	vec3 wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	VERTEX.x += sin(time_s * 2.2 + wp.x * 0.4 + wp.z * 0.35) * 0.11 * UV.y;
}
void fragment() {
	ALBEDO = COLOR.rgb * mix(0.88, 1.14, UV.y);
	ROUGHNESS = 0.90;
}
"""
		var g_sm := ShaderMaterial.new()
		g_sm.shader = g_sh
		_grass_mats.append(g_sm)
		g_inst.material_override = g_sm
	add_child(g_inst)

	# Wildflower clusters & sculpted leafy shrubs for vivid botanical valley color
	var flower_count := 160 if art_profile == "explorer" else 440
	var flower_mm := MultiMesh.new()
	flower_mm.transform_format = MultiMesh.TRANSFORM_3D
	flower_mm.use_colors = true
	flower_mm.mesh = _build_wildflower_mesh()
	flower_mm.instance_count = flower_count
	var f_placed := 0
	var f_att := 0
	var f_palette := [Color("f5ce69"), Color("ec8f7a"), Color("b8a8ec"), Color("f3f0d5")]
	while f_placed < flower_count and f_att < flower_count * 22:
		f_att += 1
		var fx := seeded.randf_range(-74.0, 74.0)
		var fz := seeded.randf_range(-70.0, 70.0)
		if _road_mask_at(fx, fz) > 0.05 or _river_distance(fx, fz) < 5.6:
			continue
		if Vector2(fx, fz).distance_to(Vector2(3.0, 10.5)) < 13.5:
			continue
		if absf(fx - 28.0) < 13.5 and absf(fz - 50.0) < 11.0:
			continue
		var fy := height_at(fx, fz)
		if fy < WATER_Y + 0.30 or fy > 9.5:
			continue
		var fs := seeded.randf_range(0.8, 1.35)
		var fb := Basis(Vector3.UP, seeded.randf_range(0.0, TAU)).scaled(Vector3(fs, fs, fs))
		flower_mm.set_instance_transform(f_placed, Transform3D(fb, Vector3(fx, fy, fz)))
		flower_mm.set_instance_color(f_placed, f_palette[f_placed % f_palette.size()])
		f_placed += 1
	while f_placed < flower_count:
		flower_mm.set_instance_transform(f_placed, Transform3D(Basis(), Vector3(-36.0, height_at(-36.0, 34.0), 34.0)))
		flower_mm.set_instance_color(f_placed, f_palette[0])
		f_placed += 1
	var f_inst := MultiMeshInstance3D.new()
	f_inst.name = "Instanced_MeadowWildflowers"
	f_inst.multimesh = flower_mm
	f_inst.material_override = g_inst.material_override
	add_child(f_inst)

	var shrub_count := 75 if art_profile == "explorer" else 190
	var shrub_mm := MultiMesh.new()
	shrub_mm.transform_format = MultiMesh.TRANSFORM_3D
	shrub_mm.use_colors = true
	shrub_mm.mesh = _build_shrub_mesh()
	shrub_mm.instance_count = shrub_count
	var s_placed := 0
	var s_att := 0
	while s_placed < shrub_count and s_att < shrub_count * 25:
		s_att += 1
		var sx := seeded.randf_range(-82.0, 82.0)
		var sz := seeded.randf_range(-78.0, 78.0)
		if is_tree_excluded(sx, sz) and _river_distance(sx, sz) > 9.5:
			continue
		if _road_mask_at(sx, sz) > 0.04 or _river_distance(sx, sz) < 5.2:
			continue
		var sy := height_at(sx, sz)
		if sy < WATER_Y + 0.25 or sy > 11.0:
			continue
		var ss := seeded.randf_range(0.65, 1.25)
		var sb := Basis(Vector3.UP, seeded.randf_range(0.0, TAU)).scaled(Vector3(ss, ss * 0.85, ss))
		shrub_mm.set_instance_transform(s_placed, Transform3D(sb, Vector3(sx, sy + 0.22 * ss, sz)))
		shrub_mm.set_instance_color(s_placed, Color("4b7a53").lerp(Color("6d9a5b"), seeded.randf()))
		s_placed += 1
	while s_placed < shrub_count:
		shrub_mm.set_instance_transform(s_placed, Transform3D(Basis(), Vector3(-38.0, height_at(-38.0, 32.0) + 0.2, 32.0)))
		shrub_mm.set_instance_color(s_placed, Color("4b7a53"))
		s_placed += 1
	var s_inst := MultiMeshInstance3D.new()
	s_inst.name = "Instanced_ValleyShrubs"
	s_inst.multimesh = shrub_mm
	s_inst.material_override = leaves.material_override
	add_child(s_inst)

func _build_wildflower_mesh() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for fi in range(3):
		var ang := float(fi) * TAU / 3.0 + 0.3
		var ox := cos(ang) * 0.16
		var oz := sin(ang) * 0.16
		var h := 0.30 + float(fi % 2) * 0.08
		var sb0 := Vector3(ox - 0.02, 0.0, oz)
		var sb1 := Vector3(ox + 0.02, 0.0, oz)
		var stop := Vector3(ox, h, oz)
		st.set_normal(Vector3.UP); st.set_color(Color("5f9154")); st.set_uv(Vector2(0.0, 0.0)); st.add_vertex(sb0)
		st.set_normal(Vector3.UP); st.set_color(Color("5f9154")); st.set_uv(Vector2(1.0, 0.0)); st.add_vertex(sb1)
		st.set_normal(Vector3.UP); st.set_color(Color("7db062")); st.set_uv(Vector2(0.5, 0.7)); st.add_vertex(stop)
		for pi in range(4):
			var pa := float(pi) * PI * 0.5
			var px := cos(pa) * 0.085
			var pz := sin(pa) * 0.085
			var p_side := Vector3(-sin(pa) * 0.035, 0.0, cos(pa) * 0.035)
			st.set_normal(Vector3.UP); st.set_color(Color.WHITE); st.set_uv(Vector2(0.5, 1.0)); st.add_vertex(stop)
			st.set_normal(Vector3.UP); st.set_color(Color.WHITE); st.set_uv(Vector2(0.2, 1.0)); st.add_vertex(stop + Vector3(px, 0.025, pz) - p_side)
			st.set_normal(Vector3.UP); st.set_color(Color.WHITE); st.set_uv(Vector2(0.8, 1.0)); st.add_vertex(stop + Vector3(px, 0.025, pz) + p_side)
	return st.commit()

func _build_shrub_mesh() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var sph := SphereMesh.new()
	sph.radius = 0.55
	sph.height = 0.80
	sph.radial_segments = 6 if art_profile == "explorer" else 9
	sph.rings = 4 if art_profile == "explorer" else 5
	var arrays := sph.get_mesh_arrays()
	var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var idxs: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
	var offsets := [Vector3(0.0, 0.05, 0.0), Vector3(0.32, -0.05, 0.18), Vector3(-0.28, -0.04, -0.18)]
	var v_base := 0
	for off in offsets:
		for vi in range(verts.size()):
			var v := verts[vi]
			var warp := 1.0 + 0.14 * sin(v.x * 5.0 + v.z * 4.0)
			st.set_color(Color("eef4e4").darkened(clampf(-v.y * 0.28, 0.0, 0.28)))
			st.add_vertex(off + Vector3(v.x * warp, v.y * 0.85, v.z * warp))
		for ii in range(idxs.size()):
			st.add_index(v_base + idxs[ii])
		v_base += verts.size()
	st.generate_normals()
	return st.commit()

func _build_field_caches() -> void:
	field_caches.clear()
	var defs := [
		{"id": "waterfall_pool", "name": "Waterfall Survey Cache", "pos": Vector2(-21.5, -43.5), "reward": {"alloy": 4, "copper": 4}, "label": "+4 Alloy, +4 Copper"},
		{"id": "windward_bluff", "name": "Windward Bluff Cache", "pos": Vector2(-46.0, -24.0), "reward": {"timber": 6, "stone": 4}, "label": "+6 Timber, +4 Stone"},
		{"id": "lake_dock", "name": "Mirror Lake Cache", "pos": Vector2(-44.0, 42.0), "reward": {"glass": 4, "cloth": 4}, "label": "+4 Glass, +4 Cloth"},
		{"id": "grove_glade", "name": "Botanical Grove Cache", "pos": Vector2(-31.0, 29.0), "reward": {"timber": 6, "energy": 2}, "label": "+6 Timber, +2 Energy"},
		{"id": "foundry_ridge", "name": "Foundry Ridge Cache", "pos": Vector2(54.0, -27.0), "reward": {"alloy": 5, "copper": 4}, "label": "+5 Alloy, +4 Copper"},
		{"id": "proving_crest", "name": "Proving Crest Cache", "pos": Vector2(49.0, 62.0), "reward": {"rubber": 4, "energy": 3}, "label": "+4 Rubber, +3 Energy"},
		{"id": "observatory_pass", "name": "Astral Trail Cache", "pos": Vector2(-66.0, -28.0), "reward": {"energy": 4, "glass": 3}, "label": "+4 Energy, +3 Glass"},
		{"id": "mill_bend", "name": "Millrace Supply Cache", "pos": Vector2(-10.5, -21.0), "reward": {"stone": 5, "timber": 5}, "label": "+5 Stone, +5 Timber"},
	]
	for d in defs:
		var xz: Vector2 = d["pos"]
		var cy := maxf(WATER_Y + 0.15, height_at(xz.x, xz.y))
		var root := Node3D.new()
		root.name = "FieldCache_" + str(d["id"])
		root.position = Vector3(xz.x, cy, xz.y)
		add_child(root)
		_cylinder(Vector3(0.0, 0.10, 0.0), 0.72, 0.20, Color("3c4e56"), "CachePlinth", 8, root)
		var ring_mesh := TorusMesh.new()
		ring_mesh.inner_radius = 0.42
		ring_mesh.outer_radius = 0.50
		var ring_node := _object(ring_mesh, Vector3(0.0, 0.92, 0.0), Color("d8a354"), "CacheRing", root)
		ring_node.material_override = _material(Color("d8a354"), 0.76, 0.28)
		ring_node.rotation.x = 0.55
		var orb_mesh := CylinderMesh.new()
		orb_mesh.top_radius = 0.02
		orb_mesh.bottom_radius = 0.24
		orb_mesh.height = 0.34
		orb_mesh.radial_segments = 6
		var core_pivot := Node3D.new()
		core_pivot.position = Vector3(0.0, 0.92, 0.0)
		root.add_child(core_pivot)
		var glow_mat := _material(Color("83e8c7"), 0.18, 0.20)
		glow_mat.emission_enabled = true
		glow_mat.emission = Color("83e8c7")
		glow_mat.emission_energy_multiplier = 1.45
		var top_h := _object(orb_mesh, Vector3(0.0, 0.17, 0.0), Color("83e8c7"), "CacheCoreTop", core_pivot)
		top_h.material_override = glow_mat
		var bot_h := _object(orb_mesh, Vector3(0.0, -0.17, 0.0), Color("83e8c7"), "CacheCoreBot", core_pivot)
		bot_h.rotation.x = PI
		bot_h.material_override = glow_mat
		_spinners.append({"node": core_pivot, "axis": Vector3.UP, "speed": 1.35})
		_spinners.append({"node": ring_node, "axis": Vector3(0.4, 0.8, 0.0).normalized(), "speed": -0.9})
		var entry: Dictionary = (d as Dictionary).duplicate(true)
		entry["world_pos"] = root.position
		entry["node"] = root
		entry["collected"] = false
		field_caches.append(entry)

func set_field_cache_collected(cache_id: String, collected: bool = true) -> void:
	for entry in field_caches:
		if str(entry.get("id", "")) == cache_id:
			entry["collected"] = collected
			var n: Node3D = entry.get("node", null)
			if n != null and is_instance_valid(n):
				n.visible = not collected

func _build_ambient_wildlife() -> void:
	_birds.clear()
	var bird_mat := _material(Color("ece7d4"), 0.0, 0.72)
	var wing_mesh := BoxMesh.new()
	wing_mesh.size = Vector3(0.48, 0.03, 0.14)
	var body_mesh := CapsuleMesh.new()
	body_mesh.radius = 0.06
	body_mesh.height = 0.34
	var flock_centers := [Vector3(-24.0, 18.0, -14.0), Vector3(-52.0, 21.0, -34.0), Vector3(14.0, 20.0, -20.0)]
	var count := 3 if art_profile == "explorer" else 6
	for bi in range(count):
		var c: Vector3 = flock_centers[bi % flock_centers.size()]
		var bird := Node3D.new()
		bird.name = "ValleySwallow_%d" % bi
		add_child(bird)
		var b_body := _object(body_mesh, Vector3.ZERO, Color("485c6a"), "BirdBody", bird)
		b_body.rotation.x = PI * 0.5
		var lw := Node3D.new(); lw.position = Vector3(-0.04, 0.0, 0.0); bird.add_child(lw)
		var rw := Node3D.new(); rw.position = Vector3(0.04, 0.0, 0.0); bird.add_child(rw)
		_object(wing_mesh, Vector3(-0.22, 0.0, 0.0), Color("ece7d4"), "LeftWing", lw).material_override = bird_mat
		_object(wing_mesh, Vector3(0.22, 0.0, 0.0), Color("ece7d4"), "RightWing", rw).material_override = bird_mat
		_birds.append({"node": bird, "left_wing": lw, "right_wing": rw, "center": c, "radius": 11.0 + float(bi % 3) * 4.5, "speed": 0.34 + float(bi % 2) * 0.10, "phase": float(bi) * 1.15})

	if art_profile != "explorer":
		for loc in [Vector3(-36.0, height_at(-36.0, 34.0) + 1.4, 34.0), Vector3(-16.0, 2.2, 6.0)]:
			var motes := CPUParticles3D.new()
			motes.name = "ValleyFireflyMotes"
			motes.position = loc
			motes.amount = 18
			motes.lifetime = 4.2
			motes.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
			motes.emission_box_extents = Vector3(7.0, 1.5, 7.0)
			motes.direction = Vector3(0.0, 0.4, 0.0)
			motes.spread = 160.0
			motes.initial_velocity_min = 0.25
			motes.initial_velocity_max = 0.65
			motes.gravity = Vector3.ZERO
			motes.scale_amount_min = 0.06
			motes.scale_amount_max = 0.14
			var mm := SphereMesh.new()
			mm.radius = 0.45
			mm.height = 0.90
			mm.radial_segments = 5
			mm.rings = 3
			var mmat := _material(Color("ffe89a"), 0.0, 0.4)
			mmat.emission_enabled = true
			mmat.emission = Color("ffd976")
			mmat.emission_energy_multiplier = 1.6
			mm.material = mmat
			motes.mesh = mm
			add_child(motes)

func _build_cloud_islands() -> void:
	var cloud_mat := _material(Color("e2f0ef"), 0.0, 0.95)
	cloud_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	cloud_mat.albedo_color.a = 0.46
	var rock_a := Color("b4aa97")
	var rock_b := Color("7d8688")
	for i in range(6):
		var theta := -1.85 + float(i) * 0.62
		var dist := 78.0 + float(i % 2) * 10.0
		var x := cos(theta) * dist
		var z := sin(theta) * dist
		var y := 26.0 + float(i % 3) * 5.0
		var rad := 9.0 + float(i % 3) * 2.5

		# Stepped terraced limestone rock shelves (replaces pointy cone silhouettes)
		for tier in range(3):
			var tier_r := rad * (0.92 - float(tier) * 0.24)
			var tier_h := 2.4 + float(tier) * 0.4
			var tier_y := y - 1.1 - float(tier) * 2.1
			var shelf := CylinderMesh.new()
			shelf.top_radius = tier_r
			shelf.bottom_radius = tier_r * 0.78
			shelf.height = tier_h
			shelf.radial_segments = 7
			var sn := _object(shelf, Vector3(x + float(tier % 2) * 0.6, tier_y, z), rock_a.lerp(rock_b, float(tier) * 0.28), "SkyIslandSpire")
			sn.rotation.y = float(i) * 0.7 + float(tier) * 0.4

		var cap := CylinderMesh.new()
		cap.top_radius = rad * 1.02
		cap.bottom_radius = rad * 0.94
		cap.height = 0.85
		cap.radial_segments = 9
		_object(cap, Vector3(x, y + 0.35, z), Color("58825e"), "SkyIslandCanopy")

		# Distant Sky Citadel silhouette ring on the hero north-east island
		if i == 2:
			var ring := TorusMesh.new()
			ring.inner_radius = 3.6
			ring.outer_radius = 4.2
			var orrery := _object(ring, Vector3(x, y + 5.4, z), Color("efc889"), "SkyCitadelOrrery")
			orrery.rotation.x = 0.6

		# Layered soft cloud puffs beneath island
		for ci in range(3):
			var ca := float(ci) * TAU / 3.0 + float(i)
			var puff := SphereMesh.new()
			puff.radius = rad * 0.72
			puff.height = rad * 0.42
			puff.radial_segments = 10
			puff.rings = 5
			var cloud_node := _object(puff, Vector3(x + cos(ca) * rad * 0.55, y - 6.8 - float(ci) * 0.5, z + sin(ca) * rad * 0.55), Color("e2f0ef"), "SkyCloudLayer")
			cloud_node.material_override = cloud_mat
			_clouds.append({"node": cloud_node, "base_y": cloud_node.position.y, "phase": float(i) * 0.8 + float(ci)})
