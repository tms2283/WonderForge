extends RefCounted
class_name GenesisCharacterBuilder

# Procedural sculpted humanoid rig builder for WonderForge Genesis.
# Builds tapered multi-ring lofted anatomy, expressive faces, layered hair,
# forehead goggles, articulated elbows/knees, and segmented cloth capes
# with zero external texture dependencies (compatible with Explorer Pi 4B & Ultra).

static func make_mat(tint: Color, metal: float = 0.0, rough: float = 0.78, emit: Color = Color.BLACK, emit_energy: float = 0.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = tint
	m.metallic = metal
	m.roughness = rough
	if emit_energy > 0.0:
		m.emission_enabled = true
		m.emission = emit
		m.emission_energy_multiplier = emit_energy
	return m

# Loft a sequence of elliptical/shaped cross-section rings along Y into a smooth indexed ArrayMesh.
# Each ring is {"y": float, "rx": float, "rz": float, "ox": float, "oz": float, "pinch_front": float}
static func loft_rings(rings: Array[Dictionary], segs: int = 16, cap_bottom: bool = true, cap_top: bool = true, smooth_caps: bool = false) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var ring_verts: Array[Array] = []
	var ring_indices: Array[Array] = []
	var vert_counter := 0
	for r in rings:
		var ry: float = float(r.get("y", 0.0))
		var rx: float = float(r.get("rx", 0.1))
		var rz: float = float(r.get("rz", 0.1))
		var ox: float = float(r.get("ox", 0.0))
		var oz: float = float(r.get("oz", 0.0))
		var pinch_f: float = float(r.get("pinch_front", 0.0))
		var pts: Array[Vector3] = []
		var idxs: Array[int] = []
		for i in range(segs):
			var a := float(i) * TAU / float(segs)
			var ca := cos(a)
			var sa := sin(a)
			var sx := rx
			# Optional jaw/front taper on -Z side (sa < 0)
			if pinch_f != 0.0 and sa < 0.0:
				sx *= (1.0 - pinch_f * (-sa))
			var pt := Vector3(ox + ca * sx, ry, oz + sa * rz)
			pts.append(pt)
			st.set_uv(Vector2(float(i) / float(segs), ry))
			st.add_vertex(pt)
			idxs.append(vert_counter)
			vert_counter += 1
		ring_verts.append(pts)
		ring_indices.append(idxs)

	var going_up: bool = true
	if rings.size() >= 2:
		going_up = float(rings[rings.size() - 1].get("y", 0.0)) >= float(rings[0].get("y", 0.0))

	for ri in range(ring_indices.size() - 1):
		var r0: Array = ring_indices[ri]
		var r1: Array = ring_indices[ri + 1]
		for i in range(segs):
			var ni := (i + 1) % segs
			if going_up:
				st.add_index(r0[i])
				st.add_index(r0[ni])
				st.add_index(r1[ni])
				st.add_index(r0[i])
				st.add_index(r1[ni])
				st.add_index(r1[i])
			else:
				st.add_index(r0[i])
				st.add_index(r1[i])
				st.add_index(r1[ni])
				st.add_index(r0[i])
				st.add_index(r1[ni])
				st.add_index(r0[ni])

	if cap_bottom and ring_verts.size() > 0:
		var r_bot: Array = ring_verts[0]
		var c_bot := Vector3(float(rings[0].get("ox", 0.0)), float(rings[0].get("y", 0.0)), float(rings[0].get("oz", 0.0)))
		var c_idx := vert_counter
		st.set_uv(Vector2(0.5, 0.0))
		st.add_vertex(c_bot)
		vert_counter += 1
		var rim_idxs: Array[int] = []
		if smooth_caps:
			for i in range(segs):
				rim_idxs.append(int(ring_indices[0][i]))
		else:
			for i in range(segs):
				st.set_uv(Vector2(float(i) / float(segs), 0.0))
				st.add_vertex(r_bot[i])
				rim_idxs.append(vert_counter)
				vert_counter += 1
		for i in range(segs):
			var ni := (i + 1) % segs
			if going_up:
				st.add_index(c_idx)
				st.add_index(rim_idxs[ni])
				st.add_index(rim_idxs[i])
			else:
				st.add_index(c_idx)
				st.add_index(rim_idxs[i])
				st.add_index(rim_idxs[ni])

	if cap_top and ring_verts.size() > 0:
		var last := rings.size() - 1
		var r_top: Array = ring_verts[last]
		var c_top := Vector3(float(rings[last].get("ox", 0.0)), float(rings[last].get("y", 0.0)), float(rings[last].get("oz", 0.0)))
		var c_idx := vert_counter
		st.set_uv(Vector2(0.5, 1.0))
		st.add_vertex(c_top)
		vert_counter += 1
		var rim_idxs: Array[int] = []
		if smooth_caps:
			for i in range(segs):
				rim_idxs.append(int(ring_indices[last][i]))
		else:
			for i in range(segs):
				st.set_uv(Vector2(float(i) / float(segs), 1.0))
				st.add_vertex(r_top[i])
				rim_idxs.append(vert_counter)
				vert_counter += 1
		for i in range(segs):
			var ni := (i + 1) % segs
			if going_up:
				st.add_index(c_idx)
				st.add_index(rim_idxs[i])
				st.add_index(rim_idxs[ni])
			else:
				st.add_index(c_idx)
				st.add_index(rim_idxs[ni])
				st.add_index(rim_idxs[i])

	st.generate_normals()
	return st.commit()

static func _add_mesh(parent: Node3D, name_str: String, mesh: Mesh, pos: Vector3, mat: Material, rot: Vector3 = Vector3.ZERO, scl: Vector3 = Vector3.ONE) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.name = name_str
	mi.mesh = mesh
	mi.position = pos
	mi.rotation = rot
	mi.scale = scl
	mi.material_override = mat
	parent.add_child(mi)
	return mi

static func _make_hair_lock(length: float, width: float, thick: float, curve_z: float) -> ArrayMesh:
	var rings: Array[Dictionary] = [
		{"y": 0.0, "rx": width * 0.56, "rz": thick * 0.56, "ox": 0.0, "oz": 0.0},
		{"y": -length * 0.38, "rx": width * 0.52, "rz": thick * 0.50, "ox": 0.0, "oz": curve_z * 0.42},
		{"y": -length * 0.78, "rx": width * 0.34, "rz": thick * 0.34, "ox": 0.0, "oz": curve_z * 0.85},
		{"y": -length, "rx": 0.015, "rz": 0.013, "ox": 0.0, "oz": curve_z},
	]
	return loft_rings(rings, 12, false, true, true)

static func _make_boot_mesh(mat_leather: Material, mat_sole: Material, mat_trim: Material) -> Node3D:
	var boot := Node3D.new()
	boot.name = "SculptedBoot"
	# Sole & heel
	var sole_rings: Array[Dictionary] = [
		{"y": -0.025, "rx": 0.068, "rz": 0.135, "ox": 0.0, "oz": -0.035, "pinch_front": 0.12},
		{"y": 0.008, "rx": 0.070, "rz": 0.138, "ox": 0.0, "oz": -0.035, "pinch_front": 0.12},
	]
	_add_mesh(boot, "BootSole", loft_rings(sole_rings, 12), Vector3.ZERO, mat_sole)
	# Upper vamp & ankle shaft
	var upper_rings: Array[Dictionary] = [
		{"y": 0.006, "rx": 0.064, "rz": 0.128, "ox": 0.0, "oz": -0.032, "pinch_front": 0.18},
		{"y": 0.052, "rx": 0.060, "rz": 0.105, "ox": 0.0, "oz": -0.022, "pinch_front": 0.22},
		{"y": 0.095, "rx": 0.058, "rz": 0.068, "ox": 0.0, "oz": 0.002, "pinch_front": 0.05},
		{"y": 0.165, "rx": 0.062, "rz": 0.066, "ox": 0.0, "oz": 0.004, "pinch_front": 0.0},
	]
	_add_mesh(boot, "BootUpper", loft_rings(upper_rings, 12), Vector3.ZERO, mat_leather)
	# Rolled leather cuff
	var cuff := TorusMesh.new()
	cuff.inner_radius = 0.044
	cuff.outer_radius = 0.068
	cuff.rings = 10
	cuff.ring_segments = 8
	_add_mesh(boot, "BootCuff", cuff, Vector3(0.0, 0.162, 0.004), mat_trim)
	return boot

static func _make_hand_mesh(mat_glove: Material, mat_skin: Material) -> Node3D:
	var hand := Node3D.new()
	hand.name = "SculptedHand"
	var glove_rings: Array[Dictionary] = [
		{"y": 0.0, "rx": 0.032, "rz": 0.030},
		{"y": -0.048, "rx": 0.035, "rz": 0.023},
		{"y": -0.082, "rx": 0.030, "rz": 0.017},
	]
	_add_mesh(hand, "Palm", loft_rings(glove_rings, 10), Vector3.ZERO, mat_glove)
	# Four gently splayed fingers instead of a single flat paddle
	for fi in range(4):
		var fx := lerpf(-0.021, 0.021, float(fi) / 3.0)
		var f_len := 0.044 - absf(fx) * 0.35
		var finger := CapsuleMesh.new()
		finger.radius = 0.0068
		finger.height = f_len
		finger.radial_segments = 6
		_add_mesh(hand, "Finger_%d" % fi, finger, Vector3(fx, -0.095 - f_len * 0.25, -0.002), mat_skin, Vector3(0.12, 0.0, 0.0))
	var thumb := CapsuleMesh.new()
	thumb.radius = 0.011
	thumb.height = 0.040
	thumb.radial_segments = 8
	_add_mesh(hand, "Thumb", thumb, Vector3(0.0, -0.058, -0.028), mat_skin, Vector3(0.55, 0.0, 0.0))
	return hand

static func _make_cape_strip(width_top: float, width_bot: float, len_y: float, bend_z: float, mat: Material) -> MeshInstance3D:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var cols := 7
	var rows := 4
	var idx_grid: Array[Array] = []
	var v_idx := 0
	for r in range(rows + 1):
		var tv := float(r) / float(rows)
		var w := lerpf(width_top, width_bot, tv)
		var y := -tv * len_y
		var z_base := tv * bend_z
		var row_idxs: Array[int] = []
		for c in range(cols + 1):
			var tu := float(c) / float(cols) * 2.0 - 1.0 # -1 .. +1
			var x := tu * w * 0.5
			var arch := (1.0 - tu * tu) * 0.036 + sin(tu * PI * 1.5) * 0.010 * tv
			st.set_uv(Vector2(float(c) / float(cols), tv))
			st.add_vertex(Vector3(x, y, z_base + arch))
			row_idxs.append(v_idx)
			v_idx += 1
		idx_grid.append(row_idxs)
	for r in range(rows):
		for c in range(cols):
			var a: int = int(idx_grid[r][c])
			var b: int = int(idx_grid[r][c + 1])
			var c_pt: int = int(idx_grid[r + 1][c])
			var d: int = int(idx_grid[r + 1][c + 1])
			st.add_index(a); st.add_index(c_pt); st.add_index(b)
			st.add_index(b); st.add_index(c_pt); st.add_index(d)
	st.generate_normals()
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.material_override = mat
	return mi

static func _make_curved_tube(pts: Array[Vector3], radii: Array[float], segs: int = 8) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var ring_indices: Array[Array] = []
	var v_idx := 0
	for pi in range(pts.size()):
		var p := pts[pi]
		var tang := Vector3.RIGHT
		if pi == 0 and pts.size() > 1:
			tang = (pts[1] - pts[0]).normalized()
		elif pi == pts.size() - 1 and pts.size() > 1:
			tang = (pts[pi] - pts[pi - 1]).normalized()
		elif pts.size() > 2:
			tang = (pts[pi + 1] - pts[pi - 1]).normalized()
		var up_ref := Vector3.UP if absf(tang.dot(Vector3.UP)) < 0.92 else Vector3.FORWARD
		var b1 := tang.cross(up_ref).normalized()
		var b2 := tang.cross(b1).normalized()
		var rad := radii[pi]
		var idxs: Array[int] = []
		for si in range(segs):
			var a := float(si) * TAU / float(segs)
			var pt := p + (b1 * cos(a) + b2 * sin(a)) * rad
			st.add_vertex(pt)
			idxs.append(v_idx)
			v_idx += 1
		ring_indices.append(idxs)
	for ri in range(ring_indices.size() - 1):
		var r0: Array = ring_indices[ri]
		var r1: Array = ring_indices[ri + 1]
		for si in range(segs):
			var ni := (si + 1) % segs
			st.add_index(r0[si]); st.add_index(r0[ni]); st.add_index(r1[ni])
			st.add_index(r0[si]); st.add_index(r1[ni]); st.add_index(r1[si])
	# Smooth end caps
	if pts.size() >= 2:
		var bot_c := v_idx
		st.add_vertex(pts[0])
		v_idx += 1
		for si in range(segs):
			var ni := (si + 1) % segs
			st.add_index(bot_c); st.add_index(ring_indices[0][ni]); st.add_index(ring_indices[0][si])
		var top_c := v_idx
		st.add_vertex(pts[pts.size() - 1])
		v_idx += 1
		var last_r: Array = ring_indices[ring_indices.size() - 1]
		for si in range(segs):
			var ni := (si + 1) % segs
			st.add_index(top_c); st.add_index(last_r[si]); st.add_index(last_r[ni])
	st.generate_normals()
	return st.commit()

static func _make_smile_mesh() -> ArrayMesh:
	var pts: Array[Vector3] = []
	var rads: Array[float] = []
	var steps := 10
	for i in range(steps + 1):
		var u := float(i) / float(steps) * 2.0 - 1.0 # -1 .. +1
		var x := u * 0.024
		var y := 0.064 + 0.006 * (u * u)
		# Jaw surface at y=0.064 is z ~ -0.0975; place curve cleanly proud of surface
		var z := -0.0992 + 0.0055 * (u * u)
		pts.append(Vector3(x, y, z))
		rads.append(0.0044 * (1.0 - 0.45 * (u * u)))
	return _make_curved_tube(pts, rads, 8)

static func _make_eyelid_arch_mesh(rx: float, ry: float, rz: float, thickness: float) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var u_steps := 10
	var v_steps := 3
	var grid: Array[Array] = []
	var v_idx := 0
	for vi in range(v_steps + 1):
		var vt := float(vi) / float(v_steps) # 0 = upper lash rim, 1 = brow crease
		var phi := lerpf(0.48, 1.24, vt)
		var row: Array[int] = []
		for ui in range(u_steps + 1):
			var ut := float(ui) / float(u_steps) * 2.0 - 1.0 # -1 .. +1
			var theta := ut * 1.12
			var arch_lift := (1.0 - ut * ut) * 0.004
			var x := sin(theta) * cos(phi * 0.60) * rx
			var y := sin(phi) * ry + arch_lift
			var z := -cos(theta) * cos(phi * 0.60) * rz - thickness * (1.0 - vt * 0.65)
			st.add_vertex(Vector3(x, y, z))
			row.append(v_idx)
			v_idx += 1
		grid.append(row)
	for vi in range(v_steps):
		for ui in range(u_steps):
			var a: int = int(grid[vi][ui])
			var b: int = int(grid[vi][ui + 1])
			var c: int = int(grid[vi + 1][ui])
			var d: int = int(grid[vi + 1][ui + 1])
			st.add_index(a); st.add_index(c); st.add_index(d)
			st.add_index(a); st.add_index(d); st.add_index(b)
	st.generate_normals()
	return st.commit()

static func _make_draped_scarf_mesh(w_scale: float) -> ArrayMesh:
	# Snug rolled fabric cowl wrapping neatly around collar & upper shoulders (never a flaring lampshade)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var segs := 24
	var rows := 5
	var grid: Array[Array] = []
	var v_idx := 0
	for ri in range(rows + 1):
		var tv := float(ri) / float(rows) # 0 = top inner roll, 1 = tucked lower edge on chest/shoulders
		var profile_arc := sin(tv * PI)
		var row: Array[int] = []
		for si in range(segs):
			var ang := float(si) * TAU / float(segs)
			var ca := cos(ang)
			var sa := sin(ang)
			var front_w := clampf(-sa, 0.0, 1.0)
			var back_w := clampf(sa, 0.0, 1.0)
			var rx := lerpf(0.072, 0.138 * w_scale, pow(tv, 0.65)) + profile_arc * 0.016 * w_scale
			var rz := lerpf(0.072, 0.120, pow(tv, 0.65)) + profile_arc * 0.018
			var y_top := 1.356 - front_w * 0.014
			var y_bot := 1.264 - front_w * 0.028 - back_w * 0.012 + sin(ang * 2.0 + 0.4) * 0.004
			var y := lerpf(y_top, y_bot, tv) + profile_arc * 0.010
			var x := ca * rx
			var z := sa * rz + 0.005 - front_w * tv * 0.014
			st.set_uv(Vector2(float(si) / float(segs), tv))
			st.add_vertex(Vector3(x, y, z))
			row.append(v_idx)
			v_idx += 1
		grid.append(row)
	for ri in range(rows):
		var r0: Array = grid[ri]
		var r1: Array = grid[ri + 1]
		for si in range(segs):
			var ni := (si + 1) % segs
			st.add_index(r0[si]); st.add_index(r1[ni]); st.add_index(r0[ni])
			st.add_index(r0[si]); st.add_index(r1[si]); st.add_index(r1[ni])
	st.generate_normals()
	return st.commit()

static func _make_satchel_strap_mesh(jacket_rings: Array[Dictionary], vest_rings: Array[Dictionary]) -> ArrayMesh:
	# Contoured diagonal leather strap hugging outer envelope of jacket AND vest (zero chest clipping)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var steps := 30
	var ribbon_half_w := 0.019
	var margin := 0.022
	var left_idxs: Array[int] = []
	var right_idxs: Array[int] = []
	var v_idx := 0
	for i in range(steps):
		var t := float(i) / float(steps)
		var ang := t * TAU
		var ca := cos(ang)
		var sa := sin(ang)
		var y := lerpf(0.79, 1.265, 0.5 + 0.5 * ca)
		var rx := 0.18
		var rz := 0.12
		var ox := 0.0
		var oz := 0.0
		for ji in range(jacket_rings.size() - 1):
			var ja: Dictionary = jacket_rings[ji]
			var jb: Dictionary = jacket_rings[ji + 1]
			var ya := float(ja["y"])
			var yb := float(jb["y"])
			if y >= ya and y <= yb:
				var f := clampf((y - ya) / maxf(0.001, yb - ya), 0.0, 1.0)
				rx = lerpf(float(ja["rx"]), float(jb["rx"]), f)
				rz = lerpf(float(ja["rz"]), float(jb["rz"]), f)
				ox = lerpf(float(ja.get("ox", 0.0)), float(jb.get("ox", 0.0)), f)
				oz = lerpf(float(ja.get("oz", 0.0)), float(jb.get("oz", 0.0)), f)
				break
		var x_dir := clampf(ca * 0.90, -1.0, 1.0)
		var z_sign := -1.0 if sa >= 0.0 else 1.0
		var z_mag := sqrt(maxf(0.0, 1.0 - x_dir * x_dir))
		var px := ox + x_dir * (rx + margin)
		var pz := oz + z_sign * z_mag * (rz + margin)
		# Guarantee front strap clears protruding WorkshopVest center V-panel
		if z_sign < 0.0:
			for vi in range(vest_rings.size() - 1):
				var va: Dictionary = vest_rings[vi]
				var vb: Dictionary = vest_rings[vi + 1]
				var vya := float(va["y"])
				var vyb := float(vb["y"])
				if y >= vya and y <= vyb:
					var vf := clampf((y - vya) / maxf(0.001, vyb - vya), 0.0, 1.0)
					var vrx := lerpf(float(va["rx"]), float(vb["rx"]), vf)
					var vrz := lerpf(float(va["rz"]), float(vb["rz"]), vf)
					var voz := lerpf(float(va.get("oz", 0.0)), float(vb.get("oz", 0.0)), vf)
					if absf(px) < vrx + 0.03:
						var vx_ratio := clampf(absf(px) / maxf(0.01, vrx), 0.0, 1.0)
						var vest_front_z := voz - sqrt(maxf(0.0, 1.0 - vx_ratio * vx_ratio * 0.6)) * vrz - margin
						pz = minf(pz, vest_front_z)
					break
		var center := Vector3(px, y, pz)
		var width_dir := Vector3(0.0, 1.0, 0.0)
		st.add_vertex(center - width_dir * ribbon_half_w)
		left_idxs.append(v_idx); v_idx += 1
		st.add_vertex(center + width_dir * ribbon_half_w)
		right_idxs.append(v_idx); v_idx += 1
	for i in range(steps):
		var ni := (i + 1) % steps
		st.add_index(left_idxs[i]); st.add_index(left_idxs[ni]); st.add_index(right_idxs[ni])
		st.add_index(left_idxs[i]); st.add_index(right_idxs[ni]); st.add_index(right_idxs[i])
	st.generate_normals()
	return st.commit()

static func build_adventurer_rig(palette: Dictionary = {}) -> Dictionary:
	# Palette defaults match ART_BIBLE.md protagonist inventor look
	var coat_col: Color = palette.get("coat", Color("3b6472"))
	var shirt_col: Color = palette.get("shirt", Color("dfd2b8"))
	var apron_col: Color = palette.get("apron", Color("9a6544"))
	var trouser_col: Color = palette.get("trouser", Color("33444f"))
	var leather_col: Color = palette.get("leather", Color("4e382b"))
	var skin_col: Color = palette.get("skin", Color("dfb48d"))
	var hair_col: Color = palette.get("hair", Color("4a3326"))
	var brass_col: Color = palette.get("brass", Color("d8a354"))
	var cape_col: Color = palette.get("cape", Color("b25943"))
	var eye_col: Color = palette.get("eye", Color("3b5e63"))
	var goggle_lens_col: Color = palette.get("goggle_lens", Color("6bc8be"))
	var has_cape: bool = bool(palette.get("has_cape", true))
	var has_goggles: bool = bool(palette.get("has_goggles", true))
	var is_lean: bool = bool(palette.get("lean", false))

	var m_coat := make_mat(coat_col, 0.0, 0.84)
	var m_coat_dark := make_mat(coat_col.darkened(0.22), 0.0, 0.86)
	var m_shirt := make_mat(shirt_col, 0.0, 0.88)
	var m_apron := make_mat(apron_col, 0.0, 0.82)
	var m_trouser := make_mat(trouser_col, 0.0, 0.86)
	var m_leather := make_mat(leather_col, 0.04, 0.72)
	var m_sole := make_mat(Color("221c19"), 0.0, 0.94)
	var m_skin := make_mat(skin_col, 0.0, 0.68)
	var m_hair := make_mat(hair_col, 0.02, 0.76)
	var m_brass := make_mat(brass_col, 0.78, 0.30)
	var m_cape := make_mat(cape_col, 0.0, 0.86)
	m_cape.cull_mode = BaseMaterial3D.CULL_DISABLED
	var m_strap := make_mat(leather_col, 0.04, 0.72)
	m_strap.cull_mode = BaseMaterial3D.CULL_DISABLED
	var m_eyelid := make_mat(skin_col.darkened(0.14), 0.0, 0.70)
	m_eyelid.cull_mode = BaseMaterial3D.CULL_DISABLED
	var m_mouth := make_mat(skin_col.darkened(0.28).lerp(Color("b65d50"), 0.34), 0.0, 0.52)
	var m_eye_white := make_mat(Color("f4f6f2"), 0.0, 0.25)
	var m_iris := make_mat(eye_col, 0.05, 0.20)
	var m_pupil := make_mat(Color("161a1f"), 0.0, 0.15)
	var m_goggle_glass := make_mat(goggle_lens_col, 0.25, 0.14, goggle_lens_col, 0.18)

	var root := Node3D.new()
	root.name = "SculptedInventorRig"

	var torso := Node3D.new()
	torso.name = "TorsoPivot"
	root.add_child(torso)

	# 1. Sculpted fitted canvas explorer jacket (human-scale ~1.68m build, smooth shoulder yoke)
	var w_scale := 0.94 if is_lean else 1.0
	var jacket_rings: Array[Dictionary] = [
		{"y": 0.67, "rx": 0.205 * w_scale, "rz": 0.135, "ox": 0.0, "oz": 0.01}, # Coat tail hem
		{"y": 0.78, "rx": 0.175 * w_scale, "rz": 0.118, "ox": 0.0, "oz": 0.005}, # Hip
		{"y": 0.92, "rx": 0.155 * w_scale, "rz": 0.105, "ox": 0.0, "oz": 0.0},   # Tapered waist
		{"y": 1.12, "rx": 0.188 * w_scale, "rz": 0.125, "ox": 0.0, "oz": -0.005},# Ribcage / chest
		{"y": 1.22, "rx": 0.206 * w_scale, "rz": 0.120, "ox": 0.0, "oz": -0.002},# Upper chest / shoulder yoke
		{"y": 1.275, "rx": 0.184 * w_scale, "rz": 0.110, "ox": 0.0, "oz": 0.002},# Slope into shoulder
		{"y": 1.33, "rx": 0.116 * w_scale, "rz": 0.088, "ox": 0.0, "oz": 0.005}, # Collar base
	]
	_add_mesh(torso, "ExplorerCanvasJacket", loft_rings(jacket_rings, 18), Vector3.ZERO, m_coat)

	# Inner shirt front & smooth open-jacket V
	var vest_rings: Array[Dictionary] = [
		{"y": 0.90, "rx": 0.062 * w_scale, "rz": 0.100, "ox": 0.0, "oz": -0.014},
		{"y": 1.12, "rx": 0.090 * w_scale, "rz": 0.118, "ox": 0.0, "oz": -0.018},
		{"y": 1.24, "rx": 0.086 * w_scale, "rz": 0.112, "ox": 0.0, "oz": -0.014},
		{"y": 1.32, "rx": 0.068 * w_scale, "rz": 0.086, "ox": 0.0, "oz": -0.008},
	]
	_add_mesh(torso, "WorkshopVest", loft_rings(vest_rings, 14), Vector3.ZERO, m_shirt)

	# Upturned jacket collar (tucked cleanly when draped scarf cowl is worn)
	if not has_cape:
		var collar_rings: Array[Dictionary] = [
			{"y": 1.29, "rx": 0.104, "rz": 0.090, "ox": 0.0, "oz": 0.008},
			{"y": 1.350, "rx": 0.114, "rz": 0.100, "ox": 0.0, "oz": 0.012},
		]
		_add_mesh(torso, "JacketCollar", loft_rings(collar_rings, 16, true, true), Vector3.ZERO, m_coat_dark)

	# Belt, brass buckle, form-fitting diagonal satchel strap, hip tool satchel & wrench
	var belt_rings: Array[Dictionary] = [
		{"y": 0.855, "rx": 0.176 * w_scale, "rz": 0.126, "ox": 0.0, "oz": -0.004},
		{"y": 0.915, "rx": 0.172 * w_scale, "rz": 0.123, "ox": 0.0, "oz": -0.004},
	]
	_add_mesh(torso, "LeatherBelt", loft_rings(belt_rings, 16), Vector3.ZERO, m_leather)
	var buckle := BoxMesh.new()
	buckle.size = Vector3(0.068, 0.062, 0.028)
	_add_mesh(torso, "BrassBuckle", buckle, Vector3(0.0, 0.885, -0.128), m_brass)

	# Form-fitting diagonal leather satchel strap hugging jacket & vest surface (no chest clipping)
	_add_mesh(torso, "SatchelStrap", _make_satchel_strap_mesh(jacket_rings, vest_rings), Vector3.ZERO, m_strap)

	# Hip satchel pouch (left hip)
	var satchel := BoxMesh.new()
	satchel.size = Vector3(0.090, 0.17, 0.16)
	_add_mesh(torso, "FieldSatchel", satchel, Vector3(-0.200 * w_scale, 0.78, 0.02), m_apron, Vector3(0.08, 0.0, 0.12))
	var flap := BoxMesh.new()
	flap.size = Vector3(0.100, 0.075, 0.165)
	_add_mesh(torso, "SatchelFlap", flap, Vector3(-0.206 * w_scale, 0.83, 0.02), m_leather, Vector3(0.08, 0.0, 0.12))

	# Compact hip wrench (right hip)
	var wrench_shaft := BoxMesh.new()
	wrench_shaft.size = Vector3(0.026, 0.22, 0.032)
	_add_mesh(torso, "HipWrench", wrench_shaft, Vector3(0.185 * w_scale, 0.80, 0.04), m_brass, Vector3(0.22, 0.0, -0.10))
	var wrench_jaw := CylinderMesh.new()
	wrench_jaw.top_radius = 0.034
	wrench_jaw.bottom_radius = 0.034
	wrench_jaw.height = 0.028
	wrench_jaw.radial_segments = 10
	_add_mesh(torso, "HipWrenchJaw", wrench_jaw, Vector3(0.188 * w_scale, 0.70, 0.065), m_brass, Vector3(0.0, 0.0, PI * 0.5))

	# 2. Neck & Sculpted Expressive Head (smooth indexed geometry, clean chin-to-neck transition)
	var neck_rings: Array[Dictionary] = [
		{"y": 1.29, "rx": 0.062, "rz": 0.060, "ox": 0.0, "oz": 0.004},
		{"y": 1.385, "rx": 0.050, "rz": 0.052, "ox": 0.0, "oz": 0.006},
	]
	_add_mesh(torso, "Neck", loft_rings(neck_rings, 16), Vector3.ZERO, m_skin)

	var head_pivot := Node3D.new()
	head_pivot.name = "HeadPivot"
	head_pivot.position = Vector3(0.0, 1.355, 0.0)
	torso.add_child(head_pivot)

	# Sculpted cranium + rounded chin/jawline (height ~0.26m, 22-segment smooth shading)
	var head_rings: Array[Dictionary] = [
		{"y": 0.004, "rx": 0.036, "rz": 0.038, "ox": 0.0, "oz": -0.014, "pinch_front": 0.14}, # Chin base
		{"y": 0.024, "rx": 0.058, "rz": 0.062, "ox": 0.0, "oz": -0.018, "pinch_front": 0.18}, # Chin
		{"y": 0.060, "rx": 0.078, "rz": 0.086, "ox": 0.0, "oz": -0.011, "pinch_front": 0.12}, # Jawline
		{"y": 0.115, "rx": 0.092, "rz": 0.100, "ox": 0.0, "oz": -0.002, "pinch_front": 0.05}, # Cheeks
		{"y": 0.175, "rx": 0.094, "rz": 0.104, "ox": 0.0, "oz": 0.004, "pinch_front": 0.03},  # Brow
		{"y": 0.228, "rx": 0.078, "rz": 0.090, "ox": 0.0, "oz": 0.008, "pinch_front": 0.0},   # Upper skull
		{"y": 0.256, "rx": 0.032, "rz": 0.038, "ox": 0.0, "oz": 0.010, "pinch_front": 0.0},   # Crown
	]
	_add_mesh(head_pivot, "SculptedFace", loft_rings(head_rings, 22, true, true, true), Vector3.ZERO, m_skin)

	# Soft sculpted nose bridge & ears
	var nose_mesh := CapsuleMesh.new()
	nose_mesh.radius = 0.0105
	nose_mesh.height = 0.036
	nose_mesh.radial_segments = 10
	_add_mesh(head_pivot, "Nose", nose_mesh, Vector3(0.0, 0.108, -0.098), m_skin, Vector3(-0.30, 0.0, 0.0), Vector3(0.95, 1.0, 0.85))
	for side in [-1.0, 1.0]:
		var ear := SphereMesh.new()
		ear.radius = 0.022
		ear.height = 0.044
		ear.radial_segments = 10
		ear.rings = 5
		_add_mesh(head_pivot, "Ear", ear, Vector3(side * 0.090, 0.118, 0.006), m_skin, Vector3.ZERO, Vector3(0.45, 1.0, 0.72))

	# Expressive alert eyes (sclera + high upper eyelid arch + thin curved lash + clear iris + pupil + catchlight)
	var upper_lid_mesh := _make_eyelid_arch_mesh(0.020, 0.018, 0.012, 0.0018)
	for side in [-1.0, 1.0]:
		var s_f: float = float(side)
		var ex: float = s_f * 0.038
		var ey: float = 0.130
		var ez: float = -0.089
		var sclera := SphereMesh.new()
		sclera.radius = 0.0185
		sclera.height = 0.037
		sclera.radial_segments = 14
		sclera.rings = 8
		_add_mesh(head_pivot, "EyeSclera", sclera, Vector3(ex, ey, ez), m_eye_white, Vector3.ZERO, Vector3(1.0, 0.86, 0.52))
		_add_mesh(head_pivot, "EyeUpperLid", upper_lid_mesh, Vector3(ex, ey + 0.0045, ez - 0.001), m_eyelid)
		var lash := CapsuleMesh.new()
		lash.radius = 0.0018
		lash.height = 0.024
		lash.radial_segments = 6
		_add_mesh(head_pivot, "EyeLashRim", lash, Vector3(ex, ey + 0.0125, ez - 0.010), m_hair, Vector3(0.0, s_f * 0.22, PI * 0.5 + s_f * -0.10))
		var iris := SphereMesh.new()
		iris.radius = 0.0115
		iris.height = 0.023
		iris.radial_segments = 12
		iris.rings = 6
		_add_mesh(head_pivot, "EyeIris", iris, Vector3(ex, ey - 0.0005, ez - 0.0075), m_iris, Vector3.ZERO, Vector3(1.0, 1.0, 0.45))
		var pupil := SphereMesh.new()
		pupil.radius = 0.0064
		pupil.height = 0.0128
		pupil.radial_segments = 10
		pupil.rings = 5
		_add_mesh(head_pivot, "EyePupil", pupil, Vector3(ex, ey - 0.0005, ez - 0.0105), m_pupil, Vector3.ZERO, Vector3(1.0, 1.0, 0.45))
		var catchlight := SphereMesh.new()
		catchlight.radius = 0.0034
		catchlight.height = 0.0068
		_add_mesh(head_pivot, "EyeCatchlight", catchlight, Vector3(ex + 0.0040, ey + 0.0036, ez - 0.0126), m_eye_white)
		var brow := CapsuleMesh.new()
		brow.radius = 0.0040
		brow.height = 0.032
		brow.radial_segments = 6
		_add_mesh(head_pivot, "Eyebrow", brow, Vector3(ex, ey + 0.026, ez - 0.004), m_hair, Vector3(0.0, 0.0, PI * 0.5 + s_f * -0.12))

	# Warm curved smiling mouth sitting naturally on jaw surface
	_add_mesh(head_pivot, "Mouth", _make_smile_mesh(), Vector3.ZERO, m_mouth)

	# Sculpted layered hair (smooth skull coverage, clean bangs clear of goggles & eyes)
	var crown_rings: Array[Dictionary] = [
		{"y": 0.165, "rx": 0.100, "rz": 0.111, "ox": 0.0, "oz": 0.006},
		{"y": 0.205, "rx": 0.103, "rz": 0.114, "ox": 0.0, "oz": 0.009},
		{"y": 0.246, "rx": 0.085, "rz": 0.095, "ox": 0.0, "oz": 0.011},
		{"y": 0.268, "rx": 0.034, "rz": 0.042, "ox": 0.0, "oz": 0.012},
	]
	_add_mesh(head_pivot, "HairCrown", loft_rings(crown_rings, 18, true, true, true), Vector3.ZERO, m_hair)

	# Soft swept bangs emerging cleanly along front hairline (y >= 0.170, curved flush around brow)
	var bang_specs := [
		[-0.046, 0.208, -0.088, 0.046, 0.048, 0.020, Vector3(0.14, 0.32, -0.62)],
		[0.012, 0.212, -0.093, 0.048, 0.052, 0.020, Vector3(0.16, -0.14, 0.48)],
		[0.054, 0.206, -0.084, 0.044, 0.046, 0.020, Vector3(0.12, -0.42, 0.64)],
	]
	for b in bang_specs:
		_add_mesh(head_pivot, "HairBang", _make_hair_lock(b[3], b[4], b[5], -0.010), Vector3(b[0], b[1], b[2]), m_hair, b[6])

	# Side & back hair hugging skull nape smoothly
	for side in [-1.0, 1.0]:
		_add_mesh(head_pivot, "HairSideLock", _make_hair_lock(0.105, 0.050, 0.030, 0.006), Vector3(side * 0.089, 0.195, 0.008), m_hair, Vector3(0.05, 0.0, side * 0.06))
	for bi in [-0.046, 0.0, 0.046]:
		_add_mesh(head_pivot, "HairBackTuft", _make_hair_lock(0.118, 0.076, 0.040, 0.010), Vector3(bi, 0.190, 0.078), m_hair, Vector3(0.06, bi * 1.4, 0.0))

	# Sleek Low-Profile Brass Explorer Goggles (resting proudly above bangs & hairline without hair clipping)
	if has_goggles:
		var g_pivot := Node3D.new()
		g_pivot.name = "ForeheadGoggles"
		g_pivot.position = Vector3(0.0, 0.200, -0.014)
		g_pivot.rotation.x = -0.20
		head_pivot.add_child(g_pivot)
		var g_strap := TorusMesh.new()
		g_strap.inner_radius = 0.104
		g_strap.outer_radius = 0.116
		g_strap.rings = 18
		g_strap.ring_segments = 8
		_add_mesh(g_pivot, "GoggleStrap", g_strap, Vector3(0.0, 0.0, 0.022), m_leather, Vector3.ZERO, Vector3(1.02, 1.25, 1.12))
		var bridge := BoxMesh.new()
		bridge.size = Vector3(0.028, 0.012, 0.014)
		_add_mesh(g_pivot, "GoggleBridge", bridge, Vector3(0.0, 0.002, -0.104), m_leather)
		for side in [-1.0, 1.0]:
			var s_f: float = float(side)
			var frame := TorusMesh.new()
			frame.inner_radius = 0.017
			frame.outer_radius = 0.024
			frame.rings = 16
			frame.ring_segments = 8
			_add_mesh(g_pivot, "GoggleRim", frame, Vector3(s_f * 0.032, 0.0, -0.103), m_brass, Vector3(PI * 0.5, s_f * -0.22, 0.0))
			var cup := CylinderMesh.new()
			cup.top_radius = 0.021
			cup.bottom_radius = 0.022
			cup.height = 0.020
			cup.radial_segments = 16
			_add_mesh(g_pivot, "GoggleCup", cup, Vector3(s_f * 0.032, 0.0, -0.095), m_leather, Vector3(PI * 0.5, s_f * -0.22, 0.0))
			var lens := SphereMesh.new()
			lens.radius = 0.0185
			lens.height = 0.037
			lens.radial_segments = 14
			lens.rings = 6
			_add_mesh(g_pivot, "GoggleLens", lens, Vector3(s_f * 0.032, 0.0, -0.101), m_goggle_glass, Vector3(0.0, s_f * -0.22, 0.0), Vector3(1.0, 1.0, 0.24))

	# 3. Articulated Arms (seamless rounded deltoid sleeve -> rolled cuff -> elbow -> forearm -> hand)
	var arm_upper_mesh := loft_rings([
		{"y": 0.030, "rx": 0.048, "rz": 0.048},
		{"y": -0.015, "rx": 0.060, "rz": 0.060},
		{"y": -0.065, "rx": 0.056, "rz": 0.056},
		{"y": -0.22, "rx": 0.050, "rz": 0.050},
	], 14)
	var shoulder_cap := SphereMesh.new()
	shoulder_cap.radius = 0.064
	shoulder_cap.height = 0.118
	shoulder_cap.radial_segments = 12
	shoulder_cap.rings = 8
	var cuff_torus := TorusMesh.new()
	cuff_torus.inner_radius = 0.036
	cuff_torus.outer_radius = 0.056
	cuff_torus.rings = 12
	cuff_torus.ring_segments = 8
	var forearm_mesh := loft_rings([
		{"y": 0.0, "rx": 0.042, "rz": 0.042},
		{"y": -0.20, "rx": 0.034, "rz": 0.034},
	], 12)

	var left_arm := Node3D.new(); left_arm.name = "LeftArm"; left_arm.position = Vector3(-0.186 * w_scale, 1.225, 0.0); torso.add_child(left_arm)
	var right_arm := Node3D.new(); right_arm.name = "RightArm"; right_arm.position = Vector3(0.186 * w_scale, 1.225, 0.0); torso.add_child(right_arm)
	var left_elbow := Node3D.new(); left_elbow.name = "LeftElbow"; left_elbow.position = Vector3(0.0, -0.22, 0.0); left_arm.add_child(left_elbow)
	var right_elbow := Node3D.new(); right_elbow.name = "RightElbow"; right_elbow.position = Vector3(0.0, -0.22, 0.0); right_arm.add_child(right_elbow)

	for pair in [[left_arm, left_elbow, "Left", -1.0], [right_arm, right_elbow, "Right", 1.0]]:
		var sh: Node3D = pair[0]
		var el: Node3D = pair[1]
		var side_name: String = pair[2]
		var side_sgn: float = float(pair[3])
		_add_mesh(sh, side_name + "ShoulderCap", shoulder_cap, Vector3(-side_sgn * 0.008, -0.004, 0.0), m_coat)
		_add_mesh(sh, side_name + "UpperSleeve", arm_upper_mesh, Vector3.ZERO, m_coat)
		_add_mesh(sh, side_name + "RolledCuff", cuff_torus, Vector3(0.0, -0.215, 0.0), m_shirt)
		_add_mesh(el, side_name + "Forearm", forearm_mesh, Vector3.ZERO, m_skin)
		var hand := _make_hand_mesh(m_apron, m_skin)
		hand.position = Vector3(0.0, -0.20, 0.0)
		el.add_child(hand)

	# Attach Brass Wrist Compass directly to RightElbow forearm so it NEVER floats!
	var wrist_band := CylinderMesh.new()
	wrist_band.top_radius = 0.040
	wrist_band.bottom_radius = 0.040
	wrist_band.height = 0.045
	wrist_band.radial_segments = 12
	_add_mesh(right_elbow, "WristStrap", wrist_band, Vector3(0.0, -0.155, 0.0), m_leather)
	var dial := CylinderMesh.new()
	dial.top_radius = 0.026
	dial.bottom_radius = 0.026
	dial.height = 0.018
	dial.radial_segments = 12
	_add_mesh(right_elbow, "BrassWristCompass", dial, Vector3(0.036, -0.155, -0.012), m_brass, Vector3(0.0, 0.0, PI * 0.5))

	# 4. Articulated Legs (thigh -> knee -> shin + sculpted boot)
	var thigh_mesh := loft_rings([
		{"y": 0.0, "rx": 0.088, "rz": 0.092},
		{"y": -0.34, "rx": 0.068, "rz": 0.072},
	], 14)
	var shin_mesh := loft_rings([
		{"y": 0.0, "rx": 0.066, "rz": 0.068},
		{"y": -0.24, "rx": 0.056, "rz": 0.058},
	], 14)

	var left_leg := Node3D.new(); left_leg.name = "LeftLeg"; left_leg.position = Vector3(-0.102 * w_scale, 0.76, 0.0); root.add_child(left_leg)
	var right_leg := Node3D.new(); right_leg.name = "RightLeg"; right_leg.position = Vector3(0.102 * w_scale, 0.76, 0.0); root.add_child(right_leg)
	var left_knee := Node3D.new(); left_knee.name = "LeftKnee"; left_knee.position = Vector3(0.0, -0.34, 0.0); left_leg.add_child(left_knee)
	var right_knee := Node3D.new(); right_knee.name = "RightKnee"; right_knee.position = Vector3(0.0, -0.34, 0.0); right_leg.add_child(right_knee)

	for lpair in [[left_leg, left_knee, "Left"], [right_leg, right_knee, "Right"]]:
		var hip: Node3D = lpair[0]
		var knee: Node3D = lpair[1]
		var lname: String = lpair[2]
		_add_mesh(hip, lname + "Thigh", thigh_mesh, Vector3.ZERO, m_trouser)
		_add_mesh(knee, lname + "Shin", shin_mesh, Vector3.ZERO, m_trouser)
		var boot := _make_boot_mesh(m_leather, m_sole, m_apron)
		boot.position = Vector3(0.0, -0.395, 0.0)
		knee.add_child(boot)

	# 5. Articulated Multi-Segment Explorer Draped Scarf Cowl & Tailored Half-Cape
	var cloak := Node3D.new()
	cloak.name = "InventorHalfCape"
	cloak.position = Vector3(0.0, 1.28, 0.095)
	torso.add_child(cloak)
	var cloak_mid: Node3D = null
	var cloak_tip: Node3D = null
	if has_cape:
		# Sculpted draped cloth scarf cowl (snug around collar, zero lampshade flare)
		_add_mesh(torso, "ExplorerScarfWrap", _make_draped_scarf_mesh(w_scale), Vector3.ZERO, m_cape)

		var mantle := _make_cape_strip(0.22, 0.27, 0.21, 0.022, m_cape)
		mantle.name = "CapeUpper"
		cloak.add_child(mantle)
		cloak_mid = Node3D.new()
		cloak_mid.name = "CapeMidPivot"
		cloak_mid.position = Vector3(0.0, -0.20, 0.022)
		cloak.add_child(cloak_mid)
		var mid_mesh := _make_cape_strip(0.27, 0.29, 0.21, 0.022, m_cape)
		cloak_mid.add_child(mid_mesh)
		cloak_tip = Node3D.new()
		cloak_tip.name = "CapeTipPivot"
		cloak_tip.position = Vector3(0.0, -0.20, 0.022)
		cloak_mid.add_child(cloak_tip)
		var tip_mesh := _make_cape_strip(0.29, 0.16, 0.16, 0.018, m_cape)
		cloak_tip.add_child(tip_mesh)

	return {
		"root": root,
		"torso": torso,
		"head": head_pivot,
		"left_arm": left_arm,
		"right_arm": right_arm,
		"left_elbow": left_elbow,
		"right_elbow": right_elbow,
		"left_leg": left_leg,
		"right_leg": right_leg,
		"left_knee": left_knee,
		"right_knee": right_knee,
		"cloak": cloak,
		"cloak_mid": cloak_mid,
		"cloak_tip": cloak_tip,
	}
