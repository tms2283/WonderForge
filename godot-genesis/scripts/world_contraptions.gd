extends Node3D
class_name GenesisWorldContraptions

# Builds and runs Founders' Valley interactive 3D engineering contraptions:
# - 5 Invention Pad floor plinths
# - Millrace Sluice & Gear Ratio Rig
# - Verdant Solar-Hydro Terrace Controller
# - Astral Observatory 3-Mirror Physics-Raycast Optical Triangulation Rig
# - Sunken Loom Vault Gate & 3-Pillar Harmonic Resonance Chamber
# - 3 Overhead Copper Loom Conduits (visually energized per completed guild)
# - 10 Discoverable Founder Survey Monuments (Lore Relics)

const CAMPAIGN := preload("res://scripts/campaign_registry.gd")
const BLUEPRINTS := preload("res://scripts/invention_blueprints.gd")

var landscape: GenesisLandscape
var art_profile: String = "creator"

# Millrace rig state
var mill_sluice_idx: int = 1 # [30, 60, 80, 100] -> starts at 60%
var mill_gear_idx: int = 0   # [0="32:8 Speed", 1="16:16 Direct", 2="8:32 Torque"] -> starts stalled 32:8
var mill_sluice_pos: Vector3 = Vector3.ZERO
var mill_gear_pos: Vector3 = Vector3.ZERO
var _mill_pinion: Node3D
var _mill_bull: Node3D
var _mill_valve_wheel: Node3D
var _mill_label: Label3D
var _mill_rpm: float = 0.0
var mill_solved: bool = false

# Verdant Solar-Hydro state
var solar_tilt_idx: int = 3  # [15, 25, 45, 65] -> starts steep 65 deg
var pump_duty_idx: int = 0   # [0=100% Continuous, 1=60% Balanced, 2=25% Trickle] -> starts draining pond
var solar_panel_pos: Vector3 = Vector3.ZERO
var pump_switch_pos: Vector3 = Vector3.ZERO
var _solar_tilt_pivot: Node3D
var _pump_lever: Node3D
var _pond_gauge_fill: MeshInstance3D
var _grove_rills: Array[MeshInstance3D] = []
var _grove_label: Label3D
var grove_solved: bool = false

# Foundry Counterweight Moment Balance Demo Rig
var foundry_cw_idx: int = 0 # [0=100 kg, 1=200 kg, 2=240 kg (balanced), 3=320 kg]
var foundry_cw_pos: Vector3 = Vector3.ZERO
var _foundry_beam: Node3D
var _foundry_cw_label: Label3D

# Observatory Optical Triangulation state (3 mirrors around (-59, -41))
# Exact required mirror yaw angles (deg) computed dynamically from geometry!
var mirror_positions: Array[Vector3] = []
var mirror_steps: Array[int] = [-2, -3, -2] # offsets in 15-deg steps from ideal (0 = aligned)
var _mirror_pivots: Array[Node3D] = []
var _mirror_colliders: Array[StaticBody3D] = []
var _mirror_labels: Array[Label3D] = []
var _emitter_pos: Vector3 = Vector3.ZERO
var _orrery_prism_pos: Vector3 = Vector3.ZERO
var _beam_nodes: Array[MeshInstance3D] = []
var _orrery_core_orb: MeshInstance3D
var observatory_solved: bool = false

# Sunken Loom Vault Gate & Harmonic Pillars
var vault_gate_pos: Vector3 = Vector3.ZERO
var _vault_door_left: Node3D
var _vault_door_right: Node3D
var _vault_collider: StaticBody3D
var _vault_col_shape: CollisionShape3D
var _vault_gate_label: Label3D
var vault_unlocked: bool = false

var resonance_positions: Array[Vector3] = []
var resonance_choices: Array[int] = [0, 1, 0] # Target indices: [2 (330Hz), 0 (220Hz), 3 (440Hz)]
const RESONANCE_TARGETS: Array[int] = [2, 0, 3]
const RESONANCE_FREQS: Array[String] = ["220 Hz (1:1)", "275 Hz (5:4)", "330 Hz (3:2)", "440 Hz (2:1)"]
var _res_rings: Array[MeshInstance3D] = []
var _res_labels: Array[Label3D] = []
var _vault_core_pos: Vector3 = Vector3.ZERO
var _vault_core_orb: Node3D
var _vault_core_label: Label3D
var vault_solved: bool = false

# Loom Conduits (mill, foundry, grove)
var _conduit_cables: Dictionary = {"mill": [], "foundry": [], "grove": []}
var _pad_rings: Dictionary = {}

# 10 Founder Survey Monuments (Relics)
var relics: Array[Dictionary] = []

var _clock: float = 0.0

func setup(world_ref: GenesisLandscape, profile: String) -> void:
	landscape = world_ref
	art_profile = profile

func _ready() -> void:
	name = "ValleyContraptionsAndRelics"
	if landscape == null:
		return
	_build_invention_pads()
	_build_millrace_rig()
	_build_foundry_counterweight_rig()
	_build_verdant_controller()
	_build_observatory_mirrors()
	_build_vault_gate_and_hollow()
	_build_loom_conduits()
	_build_founder_relics()
	refresh_visuals({})

func _mat(col: Color, metal: float = 0.0, rough: float = 0.72, emit: Color = Color.BLACK, emit_e: float = 0.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = col
	m.metallic = metal
	m.roughness = rough
	if emit_e > 0.0:
		m.emission_enabled = true
		m.emission = emit
		m.emission_energy_multiplier = emit_e
	return m

func _box(parent: Node3D, at: Vector3, sz: Vector3, mat: Material, lbl: String = "Box") -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.name = lbl
	var bm := BoxMesh.new()
	bm.size = sz
	mi.mesh = bm
	mi.position = at
	mi.material_override = mat
	parent.add_child(mi)
	return mi

func _cyl(parent: Node3D, at: Vector3, r: float, h: float, mat: Material, lbl: String = "Cyl", segs: int = 10) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.name = lbl
	var cm := CylinderMesh.new()
	cm.top_radius = r
	cm.bottom_radius = r
	cm.height = h
	cm.radial_segments = 8 if art_profile == "explorer" else segs
	mi.mesh = cm
	mi.position = at
	mi.material_override = mat
	parent.add_child(mi)
	return mi

func _col_box(parent: Node3D, at: Vector3, sz: Vector3, lbl: String) -> StaticBody3D:
	var sb := StaticBody3D.new()
	sb.name = lbl
	sb.position = at
	var cs := CollisionShape3D.new()
	var b := BoxShape3D.new()
	b.size = sz
	cs.shape = b
	sb.add_child(cs)
	parent.add_child(sb)
	return sb

func _label3d(parent: Node3D, txt: String, at: Vector3, col: Color, fsize: int = 20) -> Label3D:
	var l := Label3D.new()
	l.text = txt
	l.position = at
	l.modulate = col
	l.font_size = fsize
	l.pixel_size = 0.0056
	l.outline_size = 7
	l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	parent.add_child(l)
	return l

func _build_invention_pads() -> void:
	var brass_mat := _mat(Color("d8a354"), 0.72, 0.30)
	var slate_mat := _mat(Color("273943"), 0.35, 0.65)
	for pad in BLUEPRINTS.PADS:
		var pid := str(pad["id"])
		if pid == "bridge_pad":
			continue # Ribbon Bridge already has its own iconic bridge structure
		var p2: Vector2 = pad["pos"]
		var py := landscape.height_at(p2.x, p2.y)
		var root := Node3D.new()
		root.name = "InventionPad_" + pid
		root.position = Vector3(p2.x, py, p2.y)
		add_child(root)
		# Non-colliding flush visual framing corners so parts rest cleanly on terrain
		for sx in [-2.6, 2.6]:
			for sz in [-2.6, 2.6]:
				_cyl(root, Vector3(sx, 0.25, sz), 0.14, 0.50, slate_mat, "PadCorner", 8)
				_cyl(root, Vector3(sx, 0.54, sz), 0.17, 0.10, brass_mat, "PadCap", 8)
		var ring_m := TorusMesh.new()
		ring_m.inner_radius = 2.55
		ring_m.outer_radius = 2.68
		ring_m.rings = 20 if art_profile == "explorer" else 32
		ring_m.ring_segments = 6
		var ring := MeshInstance3D.new()
		ring.mesh = ring_m
		ring.position = Vector3(0.0, 0.10, 0.0)
		var rmat := _mat(Color("67b9b3"), 0.3, 0.3, Color("67b9b3"), 0.55)
		ring.material_override = rmat
		root.add_child(ring)
		_pad_rings[pid] = ring
		_label3d(root, "%s\n[B] BUILD  ·  [H] BLUEPRINT" % str(pad["title"]), Vector3(0.0, 2.35, 0.0), Color("9ff3cf"), 18)

func _build_millrace_rig() -> void:
	var stone_mat := _mat(Color("787467"), 0.05, 0.90)
	var copper_mat := _mat(Color("ae7954"), 0.65, 0.35)
	var brass_mat := _mat(Color("e0b264"), 0.78, 0.28)
	var slate_mat := _mat(Color("283b44"), 0.55, 0.45)

	# Sluice valve pedestal at (-12.8, -23.5)
	var sx := -12.8
	var sz := -23.5
	var sy := landscape.height_at(sx, sz)
	mill_sluice_pos = Vector3(sx, sy, sz)
	var sroot := Node3D.new()
	sroot.name = "MillraceSluiceRig"
	sroot.position = mill_sluice_pos
	add_child(sroot)
	_box(sroot, Vector3(0, 0.55, 0), Vector3(1.1, 1.1, 0.9), stone_mat, "SluicePlinth")
	_box(sroot, Vector3(0, 1.25, 0), Vector3(0.32, 0.55, 0.32), copper_mat, "SluiceStem")
	_mill_valve_wheel = Node3D.new()
	_mill_valve_wheel.position = Vector3(0, 1.56, 0)
	sroot.add_child(_mill_valve_wheel)
	var wheel_t := TorusMesh.new()
	wheel_t.inner_radius = 0.34
	wheel_t.outer_radius = 0.43
	var wmi := MeshInstance3D.new()
	wmi.mesh = wheel_t
	wmi.material_override = brass_mat
	_mill_valve_wheel.add_child(wmi)
	_box(_mill_valve_wheel, Vector3.ZERO, Vector3(0.82, 0.06, 0.08), slate_mat, "ValveSpoke")
	_col_box(sroot, Vector3(0, 0.7, 0), Vector3(1.15, 1.4, 0.95), "MillSluiceCollider")
	_label3d(sroot, "SLUICE VALVE [E]", Vector3(0, 2.25, 0), Color("f0c77e"), 19)

	# Gear ratio pedestal right next to Toma at (-10.2, -26.2)
	var gx := -10.2
	var gz := -26.2
	var gy := landscape.height_at(gx, gz)
	mill_gear_pos = Vector3(gx, gy, gz)
	var groot := Node3D.new()
	groot.name = "MillraceGearboxRig"
	groot.position = mill_gear_pos
	add_child(groot)
	_box(groot, Vector3(0, 0.5, 0), Vector3(1.6, 1.0, 1.1), slate_mat, "GearStand")
	_mill_pinion = Node3D.new()
	_mill_pinion.position = Vector3(-0.36, 1.28, 0.0)
	groot.add_child(_mill_pinion)
	_cyl(_mill_pinion, Vector3.ZERO, 0.24, 0.22, brass_mat, "PinionGear", 12).rotation.x = PI * 0.5
	_box(_mill_pinion, Vector3.ZERO, Vector3(0.56, 0.08, 0.18), copper_mat, "PinionTooth")
	_mill_bull = Node3D.new()
	_mill_bull.position = Vector3(0.36, 1.28, 0.0)
	groot.add_child(_mill_bull)
	_cyl(_mill_bull, Vector3.ZERO, 0.44, 0.20, copper_mat, "BullGear", 14).rotation.x = PI * 0.5
	_box(_mill_bull, Vector3.ZERO, Vector3(0.96, 0.09, 0.16), brass_mat, "BullTooth")
	_col_box(groot, Vector3(0, 0.7, 0), Vector3(1.65, 1.5, 1.15), "MillGearCollider")
	_mill_label = _label3d(groot, "MILL GEARBOX [E]", Vector3(0, 2.55, 0), Color("9ff3cf"), 19)
	_sync_mill_readout()

func compute_mill_state() -> Dictionary:
	var flows: Array[int] = [30, 60, 80, 100]
	var ratios: Array[Dictionary] = [
		{"name": "32:8 Speed (0.25x)", "mult": 0.25, "pinion_s": 1.35, "bull_s": 0.58},
		{"name": "16:16 Direct (1.0x)", "mult": 1.0, "pinion_s": 0.95, "bull_s": 0.95},
		{"name": "8:32 Torque (4.0x)", "mult": 4.0, "pinion_s": 0.58, "bull_s": 1.38},
	]
	var flow_pct: int = flows[clampi(mill_sluice_idx, 0, flows.size() - 1)]
	var gear: Dictionary = ratios[clampi(mill_gear_idx, 0, ratios.size() - 1)]
	var mult: float = float(gear["mult"])
	var cavitation := flow_pct >= 95
	# Dynamic turbine head scales nonlinearly with sluice volumetric flow (~Q^1.35);
	# flood cavitation above 95% disrupts blade lift and wastes hydraulic head.
	var input_rpm := 40.0 * (float(flow_pct) / 80.0)
	var output_rpm := input_rpm / mult
	var input_torque_nm := 56.0 * pow(float(flow_pct) / 80.0, 1.35) * (0.62 if cavitation else 1.0)
	var torque_nm := input_torque_nm * mult
	var stalled := torque_nm < 180.0
	var ok := (not stalled) and (not cavitation) and torque_nm >= 180.0
	var status_txt := "STEADY MILL POWER!"
	if cavitation:
		status_txt = "FLOOD CAVITATION — Lower sluice <= 80%"
	elif stalled and flow_pct < 75 and mult >= 3.5:
		status_txt = "HEADWATER LOW (< 180 N·m) — Open Sluice to 80%"
	elif stalled:
		status_txt = "STALLED (< 180 N·m) — Need higher gear reduction"
	return {
		"ok": ok,
		"flow_pct": flow_pct,
		"gear_name": str(gear["name"]),
		"torque_nm": snappedf(torque_nm, 1.0),
		"rpm": snappedf(output_rpm, 1.0),
		"pinion_s": float(gear["pinion_s"]),
		"bull_s": float(gear["bull_s"]),
		"status": status_txt,
	}

func cycle_mill_sluice() -> Dictionary:
	mill_sluice_idx = (mill_sluice_idx + 1) % 4
	if _mill_valve_wheel != null:
		_mill_valve_wheel.rotation.y += PI * 0.45
	return _sync_mill_readout()

func cycle_mill_gear() -> Dictionary:
	mill_gear_idx = (mill_gear_idx + 1) % 3
	return _sync_mill_readout()

func _sync_mill_readout() -> Dictionary:
	var st := compute_mill_state()
	_mill_rpm = 0.0 if str(st["status"]).begins_with("STALLED") or str(st["status"]).begins_with("HEADWATER") else float(st["rpm"])
	if _mill_pinion != null:
		_mill_pinion.scale = Vector3.ONE * float(st["pinion_s"])
	if _mill_bull != null:
		_mill_bull.scale = Vector3.ONE * float(st["bull_s"])
	if _mill_label != null:
		_mill_label.text = "MILLRACE · Sluice %d%% | %s\n%.0f N·m @ %.0f RPM · %s" % [
			int(st["flow_pct"]), str(st["gear_name"]), float(st["torque_nm"]), float(st["rpm"]), str(st["status"])
		]
		_mill_label.modulate = Color("83e8c7") if bool(st["ok"]) else Color("f0c77e")
	if bool(st["ok"]):
		mill_solved = true
	return st

func _build_foundry_counterweight_rig() -> void:
	var stone_mat := _mat(Color("686b66"), 0.05, 0.90)
	var copper_mat := _mat(Color("ae7954"), 0.68, 0.32)
	var brass_mat := _mat(Color("e0b264"), 0.78, 0.26)
	var fx := 55.2
	var fz := -33.2
	var fy := landscape.height_at(fx, fz)
	foundry_cw_pos = Vector3(fx, fy, fz)
	var root := Node3D.new()
	root.name = "FoundryCounterweightRig"
	root.position = foundry_cw_pos
	add_child(root)
	_cyl(root, Vector3(0, 0.7, 0), 0.34, 1.4, stone_mat, "BalanceFulcrum", 8)
	_foundry_beam = Node3D.new()
	_foundry_beam.position = Vector3(0, 1.45, 0)
	root.add_child(_foundry_beam)
	_box(_foundry_beam, Vector3(0, 0, 0), Vector3(3.6, 0.16, 0.24), brass_mat, "BalanceBeam")
	_box(_foundry_beam, Vector3(-1.5, -0.35, 0), Vector3(0.55, 0.55, 0.55), copper_mat, "CrucibleLoad320kg")
	_box(_foundry_beam, Vector3(1.75, 0.22, 0), Vector3(0.50, 0.42, 0.42), stone_mat, "CounterweightMass")
	_col_box(root, Vector3(0, 0.75, 0), Vector3(1.2, 1.5, 0.9), "FoundryCounterweightCol")
	_foundry_cw_label = _label3d(root, "CRUCIBLE BALANCE [E]", Vector3(0, 2.55, 0), Color("f0c77e"), 18)
	_sync_foundry_cw_readout()

func compute_foundry_balance_state() -> Dictionary:
	var masses: Array[int] = [100, 200, 240, 320]
	var cw_kg: int = masses[clampi(foundry_cw_idx, 0, masses.size() - 1)]
	var load_moment := 320.0 * 1.5 # 480 kg*m
	var cw_moment := float(cw_kg) * 2.0
	var diff := cw_moment - load_moment
	var balanced := absf(diff) < 1.0
	var note := "BALANCED MOMENT (tau_cw = 480 kg·m)!"
	if diff < -1.0:
		note = "TIPPING TOWARD CRUCIBLE (-%.0f kg·m) — Add counterweight!" % absf(diff)
	elif diff > 1.0:
		note = "OVERTIPPING BACKWARD (+%.0f kg·m) — Reduce counterweight!" % diff
	return {
		"ok": balanced,
		"cw_kg": cw_kg,
		"cw_moment": cw_moment,
		"load_moment": load_moment,
		"diff": diff,
		"status": note,
	}

func cycle_foundry_counterweight() -> Dictionary:
	foundry_cw_idx = (foundry_cw_idx + 1) % 4
	return _sync_foundry_cw_readout()

func _sync_foundry_cw_readout() -> Dictionary:
	var st := compute_foundry_balance_state()
	if _foundry_beam != null:
		var tilt := clampf(-float(st["diff"]) / 400.0, -0.32, 0.32)
		_foundry_beam.rotation.z = tilt
	if _foundry_cw_label != null:
		_foundry_cw_label.text = "CRUCIBLE BALANCE [E] · 320kg @ 1.5m vs %dkg @ 2.0m\n%s" % [int(st["cw_kg"]), str(st["status"])]
		_foundry_cw_label.modulate = Color("83e8c7") if bool(st["ok"]) else Color("f0c77e")
	return st

func _build_verdant_controller() -> void:
	var stone_mat := _mat(Color("7d8678"), 0.05, 0.88)
	var copper_mat := _mat(Color("ae7954"), 0.62, 0.35)
	var solar_mat := _mat(Color("244a6e"), 0.45, 0.22, Color("3c82b0"), 0.35)
	var brass_mat := _mat(Color("d8a354"), 0.72, 0.30)

	# Solar Array at (-35.5, 29.0)
	var sx := -35.5
	var sz := 29.0
	var sy := landscape.height_at(sx, sz)
	solar_panel_pos = Vector3(sx, sy, sz)
	var sol_root := Node3D.new()
	sol_root.name = "VerdantSolarArray"
	sol_root.position = solar_panel_pos
	add_child(sol_root)
	_cyl(sol_root, Vector3(0, 0.55, 0), 0.25, 1.1, stone_mat, "SolarPost", 8)
	_solar_tilt_pivot = Node3D.new()
	_solar_tilt_pivot.position = Vector3(0, 1.15, 0)
	sol_root.add_child(_solar_tilt_pivot)
	_box(_solar_tilt_pivot, Vector3(0, 0, 0), Vector3(1.85, 0.10, 1.35), copper_mat, "SolarFrame")
	_box(_solar_tilt_pivot, Vector3(0, 0.06, 0), Vector3(1.68, 0.05, 1.18), solar_mat, "SolarCells")
	_col_box(sol_root, Vector3(0, 0.75, 0), Vector3(1.8, 1.5, 1.4), "SolarArrayCollider")
	_label3d(sol_root, "SOLAR COLLECTOR TILT [E]", Vector3(0, 2.2, 0), Color("f0c77e"), 19)

	# Pump Duty & Sight-Glass Gauge at (-38.8, 29.2)
	var px := -38.8
	var pz := 29.2
	var py := landscape.height_at(px, pz)
	pump_switch_pos = Vector3(px, py, pz)
	var p_root := Node3D.new()
	p_root.name = "VerdantPumpController"
	p_root.position = pump_switch_pos
	add_child(p_root)
	_box(p_root, Vector3(0, 0.55, 0), Vector3(1.0, 1.1, 0.9), stone_mat, "ControllerBox")
	_pump_lever = Node3D.new()
	_pump_lever.position = Vector3(-0.25, 1.15, 0.0)
	p_root.add_child(_pump_lever)
	_box(_pump_lever, Vector3(0, 0.25, 0), Vector3(0.10, 0.52, 0.10), brass_mat, "DutyLever")
	# Glass sight tube showing Pond Reserve
	var glass_m := _mat(Color(0.75, 0.94, 0.92, 0.35), 0.1, 0.15)
	glass_m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_cyl(p_root, Vector3(0.26, 1.45, 0), 0.16, 1.0, glass_m, "PondSightGlass", 10)
	_pond_gauge_fill = _cyl(p_root, Vector3(0.26, 1.15, 0), 0.12, 0.85, _mat(Color("5fd4c2"), 0.1, 0.2, Color("5fd4c2"), 0.7), "PondLevelFill", 10)
	_col_box(p_root, Vector3(0, 0.8, 0), Vector3(1.1, 1.6, 1.0), "PumpControllerCollider")
	_grove_label = _label3d(p_root, "PUMP DUTY [E]", Vector3(0, 2.45, 0), Color("9ff3cf"), 19)

	# Restored terrace water rills around Grove Sanctuary (-38, 36)
	for ri in range(4):
		var ang := float(ri) * PI * 0.5 + 0.4
		var rx := -38.0 + cos(ang) * 7.2
		var rz := 36.0 + sin(ang) * 7.2
		var ry := landscape.height_at(rx, rz) + 0.22
		var rill := _box(self, Vector3(rx, ry, rz), Vector3(4.5, 0.12, 0.55), _mat(Color("456862")), "TerraceRill_%d" % ri)
		rill.rotation.y = -ang
		_grove_rills.append(rill)

	_sync_grove_readout()

func compute_grove_state() -> Dictionary:
	var tilts := [15, 25, 45, 65]
	var duties := [
		{"name": "100% Continuous", "draw": 92.0, "hyd_base": 96.0},
		{"name": "60% Balanced Hysteresis", "draw": 52.0, "hyd_base": 87.0},
		{"name": "25% Low Trickle", "draw": 22.0, "hyd_base": 46.0},
	]
	var tilt_deg: int = tilts[clampi(solar_tilt_idx, 0, tilts.size() - 1)]
	var duty: Dictionary = duties[clampi(pump_duty_idx, 0, duties.size() - 1)]
	# Golden hour sun is ~22 deg elevation -> panel normal perpendicular to sun at ~22..25 deg
	var incidence_deg := absf(float(tilt_deg) - 24.0)
	var solar_eff := clampf(cos(deg_to_rad(incidence_deg)), 0.35, 1.0)
	var solar_watts := snappedf(120.0 * solar_eff, 1.0)
	var hydration := clampf(float(duty["hyd_base"]) * (0.72 + 0.30 * solar_eff), 0.0, 100.0)
	var pond_reserve := clampf(108.0 - float(duty["draw"]) * (0.78 - 0.16 * solar_eff), 15.0, 100.0)
	var ok := hydration >= 80.0 and pond_reserve >= 65.0 and solar_eff >= 0.85
	var note := "BALANCED ECOLOGY!"
	if pond_reserve < 65.0:
		note = "POND DRAINING (< 65%) — Switch to Balanced Hysteresis!"
	elif solar_eff < 0.85:
		note = "LOW SOLAR YIELD — Tilt panel toward 22° sun!"
	elif hydration < 80.0:
		note = "TERRACES DRY (< 80%) — Increase Pump Duty!"
	return {
		"ok": ok,
		"tilt_deg": tilt_deg,
		"solar_watts": solar_watts,
		"duty_name": str(duty["name"]),
		"hydration_pct": snappedf(hydration, 1.0),
		"pond_pct": snappedf(pond_reserve, 1.0),
		"status": note,
	}

func cycle_solar_tilt() -> Dictionary:
	solar_tilt_idx = (solar_tilt_idx + 1) % 4
	return _sync_grove_readout()

func cycle_pump_duty() -> Dictionary:
	pump_duty_idx = (pump_duty_idx + 1) % 3
	return _sync_grove_readout()

func _sync_grove_readout() -> Dictionary:
	var st := compute_grove_state()
	if _solar_tilt_pivot != null:
		_solar_tilt_pivot.rotation.x = deg_to_rad(-float(st["tilt_deg"]))
	if _pump_lever != null:
		_pump_lever.rotation.z = lerpf(-0.45, 0.45, float(pump_duty_idx) / 2.0)
	if _pond_gauge_fill != null:
		var frac := clampf(float(st["pond_pct"]) / 100.0, 0.15, 1.0)
		_pond_gauge_fill.scale.y = frac
		_pond_gauge_fill.position.y = 1.0 + frac * 0.45
		var col := Color("5fd4c2") if float(st["pond_pct"]) >= 65.0 else Color("e0735a")
		_pond_gauge_fill.material_override = _mat(col, 0.1, 0.2, col, 0.75)
	if _grove_label != null:
		_grove_label.text = "SOLAR %d° (%.0f W) · %s\nHydration %.0f%% | Pond %.0f%%\n%s" % [
			int(st["tilt_deg"]), float(st["solar_watts"]), str(st["duty_name"]),
			float(st["hydration_pct"]), float(st["pond_pct"]), str(st["status"])
		]
		_grove_label.modulate = Color("83e8c7") if bool(st["ok"]) else Color("f0c77e")
	if bool(st["ok"]):
		grove_solved = true
	return st

func _build_observatory_mirrors() -> void:
	# Optical bounce chain around Astral Observatory (-59, -41), elevated clear of stair (-59, -31)
	var stone_mat := _mat(Color("c9bea8"), 0.05, 0.85)
	var brass_mat := _mat(Color("e0b264"), 0.78, 0.28)
	var mirror_mat := _mat(Color("b6f0f0"), 0.88, 0.08, Color("8ee6df"), 0.45)

	var pts_2d: Array[Vector2] = [
		Vector2(-50.0, -41.0), # M1 (East)
		Vector2(-59.0, -50.5), # M2 (North)
		Vector2(-68.0, -41.0), # M3 (West)
	]
	var em_x := -50.0
	var em_z := -32.5
	var em_y := landscape.height_at(em_x, em_z) + 2.2
	_emitter_pos = Vector3(em_x, em_y, em_z)
	var em_root := Node3D.new()
	em_root.name = "ObservatorySolarEmitter"
	em_root.position = Vector3(em_x, landscape.height_at(em_x, em_z), em_z)
	add_child(em_root)
	_cyl(em_root, Vector3(0, 1.05, 0), 0.36, 2.1, stone_mat, "EmitterPillar", 10)
	_box(em_root, Vector3(0, 2.20, 0), Vector3(0.55, 0.45, 0.55), brass_mat, "EmitterLens", )
	_col_box(em_root, Vector3(0, 1.1, 0), Vector3(0.85, 2.3, 0.85), "EmitterCollider")
	_label3d(em_root, "SOLAR SIGHTING EMITTER", Vector3(0, 2.9, 0), Color("ffd98c"), 18)

	var obs_y := landscape.height_at(-59.0, -41.0)
	_orrery_prism_pos = Vector3(-59.0, obs_y + 4.2, -41.0)
	var prism := SphereMesh.new()
	prism.radius = 0.55
	prism.height = 1.10
	_orrery_core_orb = MeshInstance3D.new()
	_orrery_core_orb.name = "OrreryFocalPrism"
	_orrery_core_orb.mesh = prism
	_orrery_core_orb.position = _orrery_prism_pos
	_orrery_core_orb.material_override = _mat(Color("8d83b7"), 0.3, 0.2, Color("8d83b7"), 0.55)
	add_child(_orrery_core_orb)

	mirror_positions.clear()
	_mirror_pivots.clear()
	_mirror_colliders.clear()
	_mirror_labels.clear()
	for i in range(pts_2d.size()):
		var p2 := pts_2d[i]
		var gy := landscape.height_at(p2.x, p2.y)
		var m_root := Node3D.new()
		m_root.name = "ObservatoryMirror_%d" % (i + 1)
		m_root.position = Vector3(p2.x, gy, p2.y)
		add_child(m_root)
		_cyl(m_root, Vector3(0, 1.0, 0), 0.38, 2.0, stone_mat, "MirrorPedestal", 10)
		_col_box(m_root, Vector3(0, 1.0, 0), Vector3(0.85, 2.1, 0.85), "MirrorPedestalCol_%d" % i)

		var pivot := Node3D.new()
		pivot.position = Vector3(0, 2.30, 0)
		m_root.add_child(pivot)
		_box(pivot, Vector3(0, 0, 0.08), Vector3(1.25, 1.05, 0.10), brass_mat, "MirrorBacking")
		_box(pivot, Vector3(0, 0, -0.02), Vector3(1.10, 0.92, 0.08), mirror_mat, "MirrorPlate")
		var m_col := _col_box(pivot, Vector3.ZERO, Vector3(1.3, 1.1, 0.25), "MirrorReflectorCollider_%d" % i)
		_mirror_pivots.append(pivot)
		_mirror_colliders.append(m_col)
		mirror_positions.append(Vector3(p2.x, gy + 2.30, p2.y))
		_mirror_labels.append(_label3d(m_root, "MIRROR %d [E]" % (i + 1), Vector3(0, 3.35, 0), Color("f0c77e"), 19))

	# Create up to 4 optical beam segments
	for bi in range(4):
		var bm := CylinderMesh.new()
		bm.top_radius = 0.075
		bm.bottom_radius = 0.075
		bm.height = 1.0
		bm.radial_segments = 6 if art_profile == "explorer" else 10
		var b_node := MeshInstance3D.new()
		b_node.name = "OpticalLightBeam_%d" % bi
		b_node.mesh = bm
		var bmat := _mat(Color("ffe28a"), 0.0, 0.2, Color("ffcf68"), 1.8)
		bmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		b_node.material_override = bmat
		b_node.visible = false
		add_child(b_node)
		_beam_nodes.append(b_node)

	evaluate_observatory_beams(false)

func _ideal_mirror_normal(idx: int) -> Vector3:
	var in_pts: Array[Vector3] = [_emitter_pos, mirror_positions[0], mirror_positions[1]]
	var out_pts: Array[Vector3] = [mirror_positions[1], mirror_positions[2], _orrery_prism_pos]
	var inc_dir: Vector3 = (mirror_positions[idx] - in_pts[idx]).normalized()
	var tgt_dir: Vector3 = (out_pts[idx] - mirror_positions[idx]).normalized()
	# Normal bisects -inc_dir and tgt_dir
	var n: Vector3 = ((-inc_dir) + tgt_dir).normalized()
	return n

func rotate_mirror(idx: int) -> Dictionary:
	if idx < 0 or idx >= mirror_steps.size():
		return {}
	# Wrap cleanly across [-4 .. +3] in 15-degree increments so 0 (aligned) is always <= 8 presses away
	mirror_steps[idx] = ((mirror_steps[idx] + 5) % 8) - 4
	return evaluate_observatory_beams(true)

func _orient_beam(idx: int, from_pt: Vector3, to_pt: Vector3, locked: bool) -> void:
	if idx >= _beam_nodes.size():
		return
	var b := _beam_nodes[idx]
	var diff := to_pt - from_pt
	var len_m := diff.length()
	if len_m < 0.05:
		b.visible = false
		return
	b.visible = true
	b.global_position = (from_pt + to_pt) * 0.5
	var dir := diff / len_m
	var ref_up := Vector3.UP if absf(dir.dot(Vector3.UP)) < 0.94 else Vector3.FORWARD
	var x := ref_up.cross(dir).normalized()
	var z := x.cross(dir).normalized()
	b.global_transform = Transform3D(Basis(x, dir, z), (from_pt + to_pt) * 0.5)
	b.scale = Vector3(1.0, len_m, 1.0)
	var bcol := Color("8ef5d4") if locked else Color("ffcf68")
	var mat := _mat(bcol, 0.0, 0.2, bcol, 1.8)
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	b.material_override = mat

func evaluate_observatory_beams(use_physics_ray: bool = true) -> Dictionary:
	if mirror_positions.size() < 3:
		return {"ok": false, "aligned_count": 0}
	var aligned := 0
	var space: PhysicsDirectSpaceState3D = get_world_3d().direct_space_state if (use_physics_ray and is_inside_tree() and get_world_3d() != null) else null

	for i in range(3):
		var ideal_n := _ideal_mirror_normal(i)
		var yaw_off := deg_to_rad(float(mirror_steps[i]) * 15.0)
		var actual_n := (Basis(Vector3.UP, yaw_off) * ideal_n).normalized()
		if i < _mirror_pivots.size() and is_instance_valid(_mirror_pivots[i]):
			var piv := _mirror_pivots[i]
			# Local -Z faces actual_n
			var z_ax := -actual_n
			var x_ax := Vector3.UP.cross(z_ax).normalized()
			var y_ax := z_ax.cross(x_ax).normalized()
			piv.global_transform = Transform3D(Basis(x_ax, y_ax, z_ax), mirror_positions[i])
		var is_aligned := mirror_steps[i] == 0
		if is_aligned:
			aligned += 1
		if i < _mirror_labels.size() and is_instance_valid(_mirror_labels[i]):
			var deg_off := mirror_steps[i] * 15
			var hint_str := "LOCKED ✓" if is_aligned else ("OFFSET %+d° [E] TURN" % deg_off)
			_mirror_labels[i].text = "HELIOSTAT MIRROR %d\n%s" % [i + 1, hint_str]
			_mirror_labels[i].modulate = Color("83e8c7") if is_aligned else Color("f0c77e")

	# Trace real rays & draw beams
	for b in _beam_nodes:
		b.visible = false
	var targets := [mirror_positions[0], mirror_positions[1], mirror_positions[2], _orrery_prism_pos]
	var ray_origin := _emitter_pos
	var ray_dir := (mirror_positions[0] - _emitter_pos).normalized()
	var chain_ok := true
	for step_i in range(4):
		var hit_pt := ray_origin + ray_dir * 26.0
		if step_i == 0:
			hit_pt = targets[0]
		else:
			var m_idx := step_i - 1
			var ideal_n := _ideal_mirror_normal(m_idx)
			var yaw_off := deg_to_rad(float(mirror_steps[m_idx]) * 15.0)
			var actual_n := (Basis(Vector3.UP, yaw_off) * ideal_n).normalized()
			ray_dir = ray_dir.bounce(actual_n).normalized()
			var next_target: Vector3 = targets[step_i]
			var dist_target := ray_origin.distance_to(next_target)
			if mirror_steps[m_idx] == 0:
				hit_pt = next_target
			else:
				hit_pt = ray_origin + ray_dir * dist_target
				chain_ok = false
			if space != null and mirror_steps[m_idx] == 0:
				var q := PhysicsRayQueryParameters3D.create(ray_origin + ray_dir * 0.85, next_target)
				q.collide_with_areas = false
				var phys_hit := space.intersect_ray(q)
				if not phys_hit.is_empty() and phys_hit.has("position"):
					var hp: Vector3 = phys_hit["position"]
					if hp.distance_to(next_target) < 1.2:
						hit_pt = hp
		_orient_beam(step_i, ray_origin, hit_pt, chain_ok and aligned == 3)
		if not chain_ok:
			break
		ray_origin = hit_pt

	observatory_solved = (aligned == 3 and chain_ok)
	if _orrery_core_orb != null:
		var oc := Color("8ef5d4") if observatory_solved else Color("8d83b7")
		_orrery_core_orb.material_override = _mat(oc, 0.4, 0.15, oc, 1.8 if observatory_solved else 0.5)
	return {"ok": observatory_solved, "aligned_count": aligned}

func _build_vault_gate_and_hollow() -> void:
	var basalt_mat := _mat(Color("3c4752"), 0.12, 0.82)
	var brass_mat := _mat(Color("d8a354"), 0.72, 0.30)
	var door_mat := _mat(Color("2b3c46"), 0.55, 0.44)

	# Vault Gate at (18.0, -49.0) guarding Basalt Resonance Hollow
	var gx := 18.0
	var gz := -49.0
	var gy := landscape.height_at(gx, gz)
	vault_gate_pos = Vector3(gx, gy, gz)
	var gate_root := Node3D.new()
	gate_root.name = "SunkenLoomVaultGate"
	gate_root.position = vault_gate_pos
	add_child(gate_root)

	for sx in [-4.4, 4.4]:
		_box(gate_root, Vector3(sx, 2.8, 0), Vector3(2.2, 5.6, 2.4), basalt_mat, "VaultPylon")
		_col_box(gate_root, Vector3(sx, 2.8, 0), Vector3(2.2, 5.6, 2.4), "VaultPylonCol")
	_box(gate_root, Vector3(0, 5.4, 0), Vector3(11.0, 1.3, 2.5), basalt_mat, "VaultLintel")
	_box(gate_root, Vector3(0, 4.75, 0), Vector3(7.0, 0.25, 2.7), brass_mat, "VaultLintelTrim")

	_vault_door_left = Node3D.new()
	_vault_door_left.position = Vector3(-1.65, 2.2, 0.0)
	gate_root.add_child(_vault_door_left)
	_box(_vault_door_left, Vector3.ZERO, Vector3(3.25, 4.4, 0.85), door_mat, "DoorLeft")
	_box(_vault_door_left, Vector3(1.2, 0.0, 0.0), Vector3(0.25, 4.2, 0.95), brass_mat, "DoorLeftTrim")

	_vault_door_right = Node3D.new()
	_vault_door_right.position = Vector3(1.65, 2.2, 0.0)
	gate_root.add_child(_vault_door_right)
	_box(_vault_door_right, Vector3.ZERO, Vector3(3.25, 4.4, 0.85), door_mat, "DoorRight")
	_box(_vault_door_right, Vector3(-1.2, 0.0, 0.0), Vector3(0.25, 4.2, 0.95), brass_mat, "DoorRightTrim")

	_vault_collider = _col_box(gate_root, Vector3(0, 2.2, 0), Vector3(6.6, 4.4, 1.0), "VaultSealCollider")
	if _vault_collider.get_child_count() > 0:
		_vault_col_shape = _vault_collider.get_child(0) as CollisionShape3D
	_vault_gate_label = _label3d(gate_root, "SUNKEN LOOM VAULT  /  SEALED (ALIGN OBSERVATORY)", Vector3(0, 6.8, 0), Color("f0c77e"), 24)

	# Basalt Amphitheater Columns & Resonance Pillars inside (18.0, -64.0)
	var hollow_y := landscape.height_at(18.0, -64.0)
	for ai in range(10):
		var a := float(ai) * TAU / 10.0
		var cx := 18.0 + cos(a) * 13.5
		var cz := -64.0 + sin(a) * 12.0
		if cz > -54.0 and absf(cx - 18.0) < 5.5:
			continue # keep gate entrance clear!
		var cy := landscape.height_at(cx, cz)
		var ch := 6.5 + float(ai % 3) * 2.2
		_cyl(self, Vector3(cx, cy + ch * 0.45, cz), 1.05, ch, basalt_mat, "BasaltHollowCol_%d" % ai, 6)

	# 3 Acoustic Resonance Pillars
	var pillar_coords: Array[Vector2] = [Vector2(12.2, -63.0), Vector2(18.0, -70.0), Vector2(23.8, -63.0)]
	var pillar_titles: Array[String] = ["MILLRACE HARMONIC", "FOUNDRY FUNDAMENTAL", "ORRERY OCTAVE"]
	resonance_positions.clear()
	_res_rings.clear()
	_res_labels.clear()
	for pi in range(3):
		var p2: Vector2 = pillar_coords[pi]
		var py := landscape.height_at(p2.x, p2.y)
		var pos := Vector3(p2.x, py, p2.y)
		resonance_positions.append(pos)
		var proot := Node3D.new()
		proot.name = "ResonancePillar_%d" % pi
		proot.position = pos
		add_child(proot)
		_cyl(proot, Vector3(0, 0.9, 0), 0.55, 1.8, basalt_mat, "ResBase", 6)
		_cyl(proot, Vector3(0, 2.25, 0), 0.18, 1.4, brass_mat, "TuningFork", 8)
		var rm := TorusMesh.new()
		rm.inner_radius = 0.65
		rm.outer_radius = 0.78
		var ring_mi := MeshInstance3D.new()
		ring_mi.mesh = rm
		ring_mi.position = Vector3(0, 2.4, 0)
		ring_mi.material_override = _mat(Color("83e8c7"), 0.2, 0.2, Color("83e8c7"), 0.8)
		proot.add_child(ring_mi)
		_res_rings.append(ring_mi)
		_col_box(proot, Vector3(0, 1.1, 0), Vector3(1.1, 2.2, 1.1), "ResPillarCol_%d" % pi)
		_res_labels.append(_label3d(proot, pillar_titles[pi], Vector3(0, 3.6, 0), Color("f0c77e"), 18))

	# Central Master Loom Core at (18.0, -64.0)
	_vault_core_pos = Vector3(18.0, hollow_y, -64.0)
	var croot := Node3D.new()
	croot.name = "MasterLoomCore"
	croot.position = _vault_core_pos
	add_child(croot)
	_cyl(croot, Vector3(0, 0.35, 0), 1.9, 0.7, basalt_mat, "CoreDais", 8)
	_cyl(croot, Vector3(0, 1.0, 0), 0.65, 0.9, brass_mat, "CorePedestal", 10)
	_vault_core_orb = Node3D.new()
	_vault_core_orb.position = Vector3(0, 2.35, 0)
	croot.add_child(_vault_core_orb)
	var orb_m := SphereMesh.new()
	orb_m.radius = 0.55
	orb_m.height = 1.1
	var omi := MeshInstance3D.new()
	omi.mesh = orb_m
	omi.material_override = _mat(Color("8d83b7"), 0.3, 0.2, Color("77f0da"), 0.8)
	_vault_core_orb.add_child(omi)
	var ring_a := TorusMesh.new()
	ring_a.inner_radius = 0.85
	ring_a.outer_radius = 0.96
	var rma := MeshInstance3D.new()
	rma.mesh = ring_a
	rma.rotation.x = 0.65
	rma.material_override = brass_mat
	_vault_core_orb.add_child(rma)
	_col_box(croot, Vector3(0, 1.1, 0), Vector3(1.8, 2.2, 1.8), "MasterCoreCollider")
	_vault_core_label = _label3d(croot, "MASTER LOOM CORE  /  ALIGN 3 RESONANCE PILLARS", Vector3(0, 3.85, 0), Color("9ff3cf"), 21)

	_sync_resonance_readout()

func cycle_resonance_pillar(idx: int) -> Dictionary:
	if idx < 0 or idx >= resonance_choices.size():
		return {}
	resonance_choices[idx] = (resonance_choices[idx] + 1) % RESONANCE_FREQS.size()
	return _sync_resonance_readout()

func _sync_resonance_readout() -> Dictionary:
	var titles := ["MILLRACE HARMONIC", "FOUNDRY FUNDAMENTAL", "ORRERY OCTAVE"]
	var matched := 0
	for i in range(3):
		var ok_i := resonance_choices[i] == RESONANCE_TARGETS[i]
		if ok_i:
			matched += 1
		if i < _res_labels.size() and is_instance_valid(_res_labels[i]):
			var tag := "LOCKED ✓" if ok_i else "[E] TUNE"
			_res_labels[i].text = "%s\n%s · %s" % [titles[i], RESONANCE_FREQS[resonance_choices[i]], tag]
			_res_labels[i].modulate = Color("83e8c7") if ok_i else Color("f0c77e")
		if i < _res_rings.size() and is_instance_valid(_res_rings[i]):
			var rc := Color("83e8c7") if ok_i else Color("f0c77e")
			_res_rings[i].material_override = _mat(rc, 0.2, 0.2, rc, 1.4 if ok_i else 0.45)
	var all_ok := matched == 3
	if _vault_core_label != null:
		_vault_core_label.text = "MASTER LOOM CORE · HARMONICS LOCKED! [E] CALIBRATE" if all_ok else "MASTER LOOM CORE · %d / 3 PILLARS TUNED" % matched
		_vault_core_label.modulate = Color("8ef5d4") if all_ok else Color("f0c77e")
	return {"ok": all_ok, "matched": matched}

func _build_loom_conduits() -> void:
	var chains := {
		"mill": [Vector2(-15.6, -27.2), Vector2(-36.0, -34.0), Vector2(-59.0, -41.0)],
		"foundry": [Vector2(64.0, -39.0), Vector2(40.0, -52.0), Vector2(18.0, -64.0)],
		"grove": [Vector2(-38.0, 36.0), Vector2(3.0, 4.0), Vector2(18.0, -49.0)],
	}
	var pylon_mat := _mat(Color("3c4e56"), 0.45, 0.55)
	var copper_dark := _mat(Color("6c5240"), 0.55, 0.45)
	for key in chains.keys():
		var pts: Array = chains[key]
		for i in range(pts.size() - 1):
			var a2: Vector2 = pts[i]
			var b2: Vector2 = pts[i + 1]
			var pa := Vector3(a2.x, landscape.height_at(a2.x, a2.y) + 8.5, a2.y)
			var pb := Vector3(b2.x, landscape.height_at(b2.x, b2.y) + 8.5, b2.y)
			if i == 1:
				var py_h := landscape.height_at(a2.x, a2.y)
				_cyl(self, Vector3(a2.x, py_h + 4.3, a2.y), 0.22, 8.6, pylon_mat, "LoomRelayPylon_%s" % key, 8)
			var diff := pb - pa
			var len_m := diff.length()
			var cable := CylinderMesh.new()
			cable.top_radius = 0.065
			cable.bottom_radius = 0.065
			cable.height = len_m
			cable.radial_segments = 6
			var mi := MeshInstance3D.new()
			mi.name = "LoomConduit_%s_%d" % [key, i]
			mi.mesh = cable
			var dir := diff / maxf(0.01, len_m)
			var ref_up := Vector3.UP if absf(dir.dot(Vector3.UP)) < 0.94 else Vector3.FORWARD
			var x := ref_up.cross(dir).normalized()
			var z := x.cross(dir).normalized()
			mi.transform = Transform3D(Basis(x, dir, z), (pa + pb) * 0.5)
			mi.material_override = copper_dark
			add_child(mi)
			(_conduit_cables[key] as Array).append(mi)

func _build_founder_relics() -> void:
	relics.clear()
	var plinth_mat := _mat(Color("455961"), 0.35, 0.65)
	var brass_mat := _mat(Color("d8a354"), 0.78, 0.28)
	for r in CAMPAIGN.RELICS:
		var rid := str(r["id"])
		var p2: Vector2 = r["pos"]
		var py := maxf(GenesisLandscape.WATER_Y + 0.15, landscape.height_at(p2.x, p2.y))
		var root := Node3D.new()
		root.name = "FounderRelic_" + rid
		root.position = Vector3(p2.x, py, p2.y)
		add_child(root)
		_cyl(root, Vector3(0, 0.35, 0), 0.55, 0.70, plinth_mat, "RelicPlinth", 8)
		var tablet := _box(root, Vector3(0, 0.92, 0), Vector3(0.75, 0.65, 0.18), brass_mat, "RelicTablet")
		tablet.rotation.x = -0.25
		var seal := _cyl(root, Vector3(0, 1.48, 0), 0.20, 0.32, _mat(Color("f0c77e"), 0.2, 0.2, Color("f0c77e"), 1.1), "RelicLantern", 6)
		var entry: Dictionary = (r as Dictionary).duplicate(true)
		entry["world_pos"] = root.position
		entry["node"] = root
		entry["seal"] = seal
		relics.append(entry)

func sync_relics_from_visited(visited: Dictionary) -> void:
	for r in relics:
		var found := bool(visited.get("relic." + str(r["id"]), false))
		var seal: MeshInstance3D = r.get("seal", null)
		if seal != null and is_instance_valid(seal):
			var c := Color("83e8c7") if found else Color("f0c77e")
			seal.material_override = _mat(c, 0.2, 0.2, c, 0.45 if found else 1.2)

func export_state_to_visited(visited: Dictionary) -> void:
	# Remove prior partial dial keys cleanly before writing current dials (stays within SaveGuard 256 bool limit)
	var rm_keys: Array[String] = []
	for vk in visited.keys():
		var s := str(vk)
		if s.begins_with("dial."):
			rm_keys.append(s)
	for rk in rm_keys:
		visited.erase(rk)
	visited["dial.ms_%d" % mill_sluice_idx] = true
	visited["dial.mg_%d" % mill_gear_idx] = true
	visited["dial.st_%d" % solar_tilt_idx] = true
	visited["dial.pd_%d" % pump_duty_idx] = true
	visited["dial.fcw_%d" % foundry_cw_idx] = true
	for mi in range(mini(3, mirror_steps.size())):
		visited["dial.m%d_%d" % [mi, int(mirror_steps[mi])]] = true
	for ri in range(mini(3, resonance_choices.size())):
		visited["dial.r%d_%d" % [ri, int(resonance_choices[ri])]] = true

func import_state_from_visited(visited: Dictionary, completed: Dictionary) -> void:
	mill_sluice_idx = 1
	mill_gear_idx = 0
	solar_tilt_idx = 3
	pump_duty_idx = 0
	foundry_cw_idx = 0
	mirror_steps = [-2, -3, -2]
	resonance_choices = [0, 1, 0]
	for i in range(4):
		if bool(visited.get("dial.ms_%d" % i, false)):
			mill_sluice_idx = i
		if bool(visited.get("dial.st_%d" % i, false)):
			solar_tilt_idx = i
		if bool(visited.get("dial.fcw_%d" % i, false)):
			foundry_cw_idx = i
	for i in range(3):
		if bool(visited.get("dial.mg_%d" % i, false)):
			mill_gear_idx = i
		if bool(visited.get("dial.pd_%d" % i, false)):
			pump_duty_idx = i
	for mi in range(3):
		for s in range(-4, 4):
			if bool(visited.get("dial.m%d_%d" % [mi, s], false)):
				mirror_steps[mi] = s
	for ri in range(3):
		for c in range(4):
			if bool(visited.get("dial.r%d_%d" % [ri, c], false)):
				resonance_choices[ri] = c
	refresh_visuals(completed, false)

func refresh_visuals(completed: Dictionary, reset_unsolved: bool = false) -> void:
	var mill_done := bool(completed.get("m4_millrace_gears", false))
	var foundry_done := bool(completed.get("m5_foundry_hoist", false))
	var grove_done := bool(completed.get("m6_verdant_balance", false))
	var obs_done := bool(completed.get("m7_astral_orrery", false))
	var vault_done := bool(completed.get("m8_sunken_loom", false))

	if mill_done and not bool(compute_mill_state().get("ok", false)):
		mill_sluice_idx = 2
		mill_gear_idx = 2
	elif reset_unsolved and not mill_done:
		mill_sluice_idx = 1
		mill_gear_idx = 0
	_sync_mill_readout()

	if foundry_done and foundry_cw_idx == 0:
		foundry_cw_idx = 2
	elif reset_unsolved and not foundry_done:
		foundry_cw_idx = 0
	_sync_foundry_cw_readout()

	if grove_done and not bool(compute_grove_state().get("ok", false)):
		solar_tilt_idx = 1
		pump_duty_idx = 1
	elif reset_unsolved and not grove_done:
		solar_tilt_idx = 3
		pump_duty_idx = 0
	_sync_grove_readout()

	if obs_done:
		mirror_steps = [0, 0, 0]
	elif reset_unsolved and not obs_done:
		mirror_steps = [-2, -3, -2]
	evaluate_observatory_beams(false)

	if vault_done:
		resonance_choices = RESONANCE_TARGETS.duplicate()
	elif reset_unsolved and not vault_done:
		resonance_choices = [0, 1, 0]
	_sync_resonance_readout()

	mill_solved = mill_done or bool(compute_mill_state().get("ok", false))
	grove_solved = grove_done or bool(compute_grove_state().get("ok", false))
	observatory_solved = obs_done or (mirror_steps.size() == 3 and mirror_steps[0] == 0 and mirror_steps[1] == 0 and mirror_steps[2] == 0)
	vault_solved = vault_done
	vault_unlocked = obs_done

	if landscape != null:
		landscape.set_guild_restored_visuals(mill_done, foundry_done, grove_done, obs_done or vault_done)

	# Conduit cables
	var active_mat := _mat(Color("78f2cf"), 0.2, 0.2, Color("67e8cf"), 1.65)
	var dormant_mat := _mat(Color("6c5240"), 0.55, 0.45)
	for pair in [["mill", mill_done], ["foundry", foundry_done], ["grove", grove_done]]:
		var k: String = str(pair[0])
		var lit: bool = bool(pair[1])
		for m in _conduit_cables.get(k, []):
			if is_instance_valid(m):
				(m as MeshInstance3D).material_override = active_mat if lit else dormant_mat

	# Grove water rills
	var rill_mat := _mat(Color("5fd4c2"), 0.15, 0.2, Color("5fd4c2"), 0.75) if grove_done else _mat(Color("456862"))
	for rm in _grove_rills:
		if is_instance_valid(rm):
			rm.material_override = rill_mat

	# Vault Gate
	if _vault_door_left != null and _vault_door_right != null:
		_vault_door_left.position.x = -4.2 if vault_unlocked else -1.65
		_vault_door_right.position.x = 4.2 if vault_unlocked else 1.65
	if _vault_collider != null:
		_vault_collider.collision_layer = 0 if vault_unlocked else 1
		_vault_collider.collision_mask = 0 if vault_unlocked else 1
	if _vault_col_shape != null:
		_vault_col_shape.disabled = vault_unlocked
	if _vault_gate_label != null:
		_vault_gate_label.text = "SUNKEN LOOM VAULT  /  OPEN FOR CALIBRATION" if vault_unlocked else "SUNKEN LOOM VAULT  /  SEALED (ALIGN OBSERVATORY IN ACT IV)"
		_vault_gate_label.modulate = Color("83e8c7") if vault_unlocked else Color("f0c77e")

func nearest_interaction(player_pos: Vector3) -> Dictionary:
	var best: Dictionary = {}
	var best_d := 999.0

	var check_pt := func(kind: String, pos: Vector3, max_r: float, prompt: String, extra: Dictionary = {}) -> void:
		var d := player_pos.distance_to(pos)
		if d < max_r and d < best_d:
			best_d = d
			best = {"kind": kind, "dist": d, "prompt": prompt}
			for k in extra.keys():
				best[k] = extra[k]

	check_pt.call("mill_sluice", mill_sluice_pos, 4.5, "E  /  ADJUST MILLRACE SLUICE VALVE")
	check_pt.call("mill_gear", mill_gear_pos, 4.5, "E  /  SWAP MILLRACE GEAR RATIO")
	check_pt.call("foundry_cw", foundry_cw_pos, 4.5, "E  /  TEST FOUNDRY COUNTERWEIGHT BALANCE")
	check_pt.call("grove_solar", solar_panel_pos, 4.5, "E  /  TILT SOLAR COLLECTOR ARRAY")
	check_pt.call("grove_pump", pump_switch_pos, 4.5, "E  /  CYCLE IRRIGATION PUMP DUTY")

	for mi in range(mirror_positions.size()):
		check_pt.call("obs_mirror", mirror_positions[mi], 4.8, "E  /  ROTATE HELIOSTAT MIRROR %d (15°)" % (mi + 1), {"index": mi})

	if vault_unlocked:
		for ri in range(resonance_positions.size()):
			check_pt.call("vault_pillar", resonance_positions[ri], 4.5, "E  /  TUNE RESONANCE PILLAR %d" % (ri + 1), {"index": ri})
		check_pt.call("vault_core", _vault_core_pos, 4.8, "E  /  CALIBRATE MASTER LOOM CORE")

	for r in relics:
		var rpos: Vector3 = r.get("world_pos", Vector3.ZERO)
		check_pt.call("founder_relic", rpos, 4.2, "E  /  INSPECT %s" % str(r["title"]).to_upper(), {"relic": r})

	return best

func _process(delta: float) -> void:
	_clock += delta
	if _mill_pinion != null and _mill_bull != null and _mill_rpm > 0.1:
		var mults: Array[float] = [0.25, 1.0, 4.0]
		var mult: float = mults[clampi(mill_gear_idx, 0, 2)]
		var bull_omega := (_mill_rpm * TAU / 60.0) * 0.45
		_mill_bull.rotation.z += bull_omega * delta
		_mill_pinion.rotation.z -= bull_omega * mult * delta
	if _vault_core_orb != null:
		_vault_core_orb.rotation.y += delta * (1.2 if vault_solved else 0.45)
	for i in range(_res_rings.size()):
		if is_instance_valid(_res_rings[i]):
			_res_rings[i].position.y = 2.35 + sin(_clock * 2.5 + float(i)) * 0.12
