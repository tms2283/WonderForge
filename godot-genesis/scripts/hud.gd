extends CanvasLayer
class_name GenesisHUD

signal restart_requested
signal hotbar_part_selected(index: int)
signal journal_closed
signal help_toggled(is_open: bool)
signal catalog_prev_requested
signal catalog_next_requested
signal catalog_category_requested
signal simulation_toggle_requested
signal sim_drive_requested(dir_sign: float)
signal blueprint_guide_requested
signal codex_requested

var objective_header: Label
var mission_label: Label
var hint_label: Label
var checklist_header: Label
var status_label: Label
var coords_label: Label
var build_label: Label
var splash: Control
var splash_card: PanelContainer
var splash_start_btn: Button
var footer: Label
var toast_panel: PanelContainer
var toast_label: Label
var caption_panel: PanelContainer
var caption_label: Label
var banner_label: Label
var compass_panel: PanelContainer
var compass_label: Label
var rover_panel: PanelContainer
var rover_speed: Label
var rover_physics_label: Label
var rover_course: Label
var rover_energy: ProgressBar
var context_hud: PanelContainer
var context_label: Label
var build_reticle: Control
var reticle_h: ColorRect
var reticle_v: ColorRect
var reticle_dot: ColorRect
var reticle_pill: PanelContainer
var reticle_status: Label
var build_hotbar: PanelContainer
var hotbar_buttons: Array[Button] = []
var catalog_bar: PanelContainer
var cat_btn: Button
var prev_part_btn: Button
var next_part_btn: Button
var sim_btn: Button
var sim_rev_btn: Button
var sim_stop_btn: Button
var sim_fwd_btn: Button
var guide_btn: Button
var catalog_label: Label
var scanner_panel: PanelContainer
var scanner_body: Label
var pad_panel: PanelContainer
var pad_title: Label
var pad_body: Label
var _scanner_active: bool = false
var _pad_goal_active: bool = false
var journal_modal: Control
var journal_card: PanelContainer
var journal_body: RichTextLabel
var journal_close_btn: Button
var collapsed: bool = false
var _last_driving: bool = false
var _last_building: bool = false
var _last_simulating: bool = false
var _toast_timer: float = 0.0
var _hotbar_unlocked: Array[bool] = [true, true, true, true, true, true]

const PAPER := Color("eff7f1")
const MINT := Color("9ff3cf")
const GOLD := Color("f0c77e")
const CORAL := Color("d36d5c")
const SLATE := Color(0.035, 0.09, 0.13, 0.88)
const PART_NAMES: Array[String] = ["Timber", "Stone", "Steel", "Glass", "Copper", "Energy"]
const PART_COLORS: Array[Color] = [Color("ae8158"), Color("9aa5a1"), Color("668aa5"), Color("bce8de"), Color("d79a59"), Color("59f1d4")]

func _style(bg: Color, border: Color = Color("608b8c"), roundness: int = 12, border_w: int = 1, margin: int = 11) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = border
	s.set_border_width_all(border_w)
	s.set_corner_radius_all(roundness)
	s.set_content_margin_all(margin)
	return s

func _label(txt: String, size: int, color: Color, strong: bool = false, wrap: bool = false) -> Label:
	var n := Label.new()
	n.text = txt
	n.add_theme_font_size_override("font_size", size)
	n.add_theme_color_override("font_color", color)
	if wrap:
		n.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	if strong:
		n.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.6))
		n.add_theme_constant_override("shadow_offset_x", 1)
		n.add_theme_constant_override("shadow_offset_y", 1)
	return n

func _ready() -> void:
	var root := Control.new()
	root.name = "ExplorerHUD"
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)

	var left_stack := VBoxContainer.new()
	left_stack.name = "TopLeftHudStack"
	left_stack.offset_left = 18
	left_stack.offset_top = 18
	left_stack.offset_right = 398
	left_stack.custom_minimum_size = Vector2(380, 0)
	left_stack.add_theme_constant_override("separation", 10)
	left_stack.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(left_stack)

	var top := PanelContainer.new()
	top.name = "TopNavigation"
	top.custom_minimum_size = Vector2(380, 92)
	top.add_theme_stylebox_override("panel", _style(SLATE, Color("537a7d"), 12, 1, 10))
	left_stack.add_child(top)
	var top_v := VBoxContainer.new()
	top_v.add_theme_constant_override("separation", 3)
	top.add_child(top_v)
	objective_header = _label("✦ CURRENT OBJECTIVE  ·  APPRENTICE", 11, MINT, true)
	top_v.add_child(objective_header)
	mission_label = _label("ACT I  ·  THE FOUNDER'S TRIAL", 17, PAPER, true, true)
	mission_label.custom_minimum_size.x = 356
	top_v.add_child(mission_label)
	hint_label = _label("Walk forward to Orrin and press [E] to talk.", 13, GOLD, false, true)
	hint_label.custom_minimum_size.x = 356
	top_v.add_child(hint_label)

	# Top-Center Wayfinder Compass Pill
	compass_panel = PanelContainer.new()
	compass_panel.name = "WayfinderCompass"
	compass_panel.anchor_left = 0.5
	compass_panel.anchor_right = 0.5
	compass_panel.offset_left = -210
	compass_panel.offset_right = 210
	compass_panel.offset_top = 18
	compass_panel.offset_bottom = 52
	compass_panel.custom_minimum_size = Vector2(420, 34)
	compass_panel.add_theme_stylebox_override("panel", _style(Color(0.035, 0.09, 0.13, 0.88), GOLD.darkened(0.15), 10, 1, 7))
	root.add_child(compass_panel)
	compass_label = _label("N  ·  ◆ ORRIN (WORKSHOP) · 9 m ▲", 13, GOLD, true)
	compass_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	compass_label.clip_text = true
	compass_label.custom_minimum_size = Vector2(396, 20)
	compass_panel.add_child(compass_label)

	var right := PanelContainer.new()
	right.name = "Resources"
	right.anchor_left = 1.0
	right.anchor_right = 1.0
	right.offset_left = -325
	right.offset_right = -18
	right.offset_top = 18
	right.offset_bottom = 118
	right.custom_minimum_size = Vector2(307, 96)
	right.add_theme_stylebox_override("panel", _style(SLATE, Color("537a7d"), 12, 1, 10))
	root.add_child(right)
	var resources := VBoxContainer.new()
	resources.add_theme_constant_override("separation", 5)
	right.add_child(resources)
	resources.add_child(_label("INVENTORY", 11, MINT, true))
	status_label = _label("TIMBER 16 · STONE 10 · ALLOY 12", 12, PAPER)
	resources.add_child(status_label)
	coords_label = _label("VALLEY  0 · 0", 12, GOLD)
	resources.add_child(coords_label)

	rover_panel = PanelContainer.new()
	rover_panel.name = "DriveData"
	rover_panel.anchor_left = 1.0
	rover_panel.anchor_right = 1.0
	rover_panel.offset_left = -325
	rover_panel.offset_right = -18
	rover_panel.offset_top = 128
	rover_panel.offset_bottom = 286
	rover_panel.custom_minimum_size = Vector2(307, 154)
	rover_panel.add_theme_stylebox_override("panel", _style(Color(0.035, 0.09, 0.13, 0.92), Color("669f9b"), 12, 1, 10))
	root.add_child(rover_panel)
	var rover_v := VBoxContainer.new()
	rover_v.add_theme_constant_override("separation", 4)
	rover_panel.add_child(rover_v)
	rover_v.add_child(_label("FORGEROVER  /  LIVE INSTRUMENTS", 11, MINT, true))
	rover_speed = _label("0.0 km/h  •  4 / 4 wheels", 17, PAPER, true)
	rover_v.add_child(rover_speed)
	rover_physics_label = _label("SLIP 0%  •  LEAN 0.0°  •  STONE  •  [F] VECTORS", 11, Color("bcd7d3"))
	rover_v.add_child(rover_physics_label)
	rover_course = _label("Press G to enter the garage and test.", 12, GOLD, false, true)
	rover_v.add_child(rover_course)
	rover_energy = ProgressBar.new()
	rover_energy.name = "BatteryCharge"
	rover_energy.min_value = 0
	rover_energy.max_value = 100
	rover_energy.value = 100
	rover_energy.show_percentage = true
	rover_energy.custom_minimum_size.y = 17
	rover_v.add_child(rover_energy)
	rover_panel.visible = false

	scanner_panel = PanelContainer.new()
	scanner_panel.name = "FieldScannerPanel"
	scanner_panel.anchor_left = 1.0
	scanner_panel.anchor_right = 1.0
	scanner_panel.offset_left = -325
	scanner_panel.offset_right = -18
	scanner_panel.offset_top = 128
	scanner_panel.offset_bottom = 290
	scanner_panel.custom_minimum_size = Vector2(307, 148)
	scanner_panel.add_theme_stylebox_override("panel", _style(Color(0.032, 0.11, 0.15, 0.92), MINT, 12, 2, 10))
	root.add_child(scanner_panel)
	var scan_v := VBoxContainer.new()
	scan_v.add_theme_constant_override("separation", 4)
	scanner_panel.add_child(scan_v)
	scan_v.add_child(_label("ENGINEERING FIELD SCANNER  ·  [V / F4]", 11, MINT, true))
	scanner_body = _label("Scan ground, bridge spans, or Loom conduits.", 12, PAPER, false, true)
	scan_v.add_child(scanner_body)
	scanner_panel.visible = false

	pad_panel = PanelContainer.new()
	pad_panel.name = "InventionPadGoalPanel"
	pad_panel.anchor_left = 1.0
	pad_panel.anchor_right = 1.0
	pad_panel.offset_left = -325
	pad_panel.offset_right = -18
	pad_panel.offset_top = 128
	pad_panel.offset_bottom = 304
	pad_panel.custom_minimum_size = Vector2(307, 152)
	pad_panel.add_theme_stylebox_override("panel", _style(Color(0.032, 0.10, 0.145, 0.92), GOLD, 12, 2, 10))
	root.add_child(pad_panel)
	var pad_v := VBoxContainer.new()
	pad_v.add_theme_constant_override("separation", 4)
	pad_panel.add_child(pad_v)
	pad_title = _label("WORKSHOP INVENTION PAD", 11, GOLD, true)
	pad_v.add_child(pad_title)
	pad_body = _label("Press [H] to project 3D Blueprint guide.", 12, PAPER, false, true)
	pad_v.add_child(pad_body)
	pad_panel.visible = false

	var bottom := PanelContainer.new()
	bottom.name = "BottomModeBar"
	bottom.anchor_top = 1.0
	bottom.anchor_bottom = 1.0
	bottom.anchor_left = 0.5
	bottom.anchor_right = 0.5
	bottom.offset_left = -325
	bottom.offset_right = 325
	bottom.offset_top = -84
	bottom.offset_bottom = -16
	bottom.custom_minimum_size = Vector2(650, 68)
	bottom.add_theme_stylebox_override("panel", _style(SLATE, Color("537a7d"), 14, 1, 9))
	root.add_child(bottom)
	var bottom_v := VBoxContainer.new()
	bottom_v.add_theme_constant_override("separation", 4)
	bottom.add_child(bottom_v)
	build_label = _label("EXPLORATION MODE", 14, MINT, true)
	build_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	bottom_v.add_child(build_label)
	footer = _label("WASD move · RMB look · E interact · B build · G garage · F1 help", 12, PAPER)
	footer.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	bottom_v.add_child(footer)

	context_hud = PanelContainer.new()
	context_hud.name = "WorldInteractionPrompt"
	context_hud.anchor_left = 0.5
	context_hud.anchor_right = 0.5
	context_hud.anchor_top = 1.0
	context_hud.anchor_bottom = 1.0
	context_hud.offset_left = -245
	context_hud.offset_right = 245
	context_hud.offset_top = -138
	context_hud.offset_bottom = -96
	context_hud.custom_minimum_size = Vector2(490, 40)
	context_hud.add_theme_stylebox_override("panel", _style(Color(0.03, 0.115, 0.14, 0.92), MINT, 10, 2, 8))
	root.add_child(context_hud)
	context_label = _label("", 14, MINT, true)
	context_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	context_hud.add_child(context_label)
	context_hud.visible = false

	var sidebar := PanelContainer.new()
	sidebar.name = "QuestLogPanel"
	sidebar.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	sidebar.custom_minimum_size = Vector2(348, 0)
	sidebar.add_theme_stylebox_override("panel", _style(Color(0.035, 0.09, 0.13, 0.78), Color("345d62"), 11, 1, 9))
	left_stack.add_child(sidebar)
	var sidebar_v := VBoxContainer.new()
	sidebar_v.add_theme_constant_override("separation", 5)
	sidebar.add_child(sidebar_v)
	checklist_header = _label("ACT I CHECKLIST", 11, GOLD, true)
	sidebar_v.add_child(checklist_header)
	banner_label = _label("▶  01   TALK TO ORRIN\n○  02   ACTIVATE A QUEST BEACON\n○  03   BUILD 3 CONNECTED PARTS\n○  04   DRIVE THE FORGEROVER\n○  05   RESTORE RIBBON BRIDGE OR FORD", 12, PAPER)
	sidebar_v.add_child(banner_label)

	# Toast positioned cleanly at top-center below compass so it never overlaps TopNavigation at 720p
	toast_panel = PanelContainer.new()
	toast_panel.name = "ToastPanel"
	toast_panel.anchor_left = 0.5
	toast_panel.anchor_right = 0.5
	toast_panel.offset_left = -215
	toast_panel.offset_right = 215
	toast_panel.offset_top = 60
	toast_panel.offset_bottom = 104
	toast_panel.custom_minimum_size = Vector2(430, 0)
	toast_panel.add_theme_stylebox_override("panel", _style(Color(0.035, 0.09, 0.13, 0.94), GOLD, 10, 1, 9))
	toast_panel.visible = false
	root.add_child(toast_panel)
	toast_label = _label("", 13, GOLD, true, true)
	toast_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	toast_label.custom_minimum_size.x = 406
	toast_panel.add_child(toast_label)

	caption_panel = PanelContainer.new()
	caption_panel.name = "AudioCaptionPanel"
	caption_panel.anchor_left = 0.0
	caption_panel.anchor_right = 0.0
	caption_panel.anchor_top = 1.0
	caption_panel.anchor_bottom = 1.0
	caption_panel.offset_left = 18
	caption_panel.offset_right = 298
	caption_panel.offset_top = -56
	caption_panel.offset_bottom = -18
	caption_panel.custom_minimum_size = Vector2(280, 34)
	caption_panel.add_theme_stylebox_override("panel", _style(Color(0.035, 0.09, 0.13, 0.90), MINT, 9, 1, 6))
	caption_panel.visible = false
	root.add_child(caption_panel)
	caption_label = _label("", 11, MINT, true)
	caption_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	caption_label.clip_text = true
	caption_label.custom_minimum_size = Vector2(264, 20)
	caption_panel.add_child(caption_label)

	_make_build_reticle(root)
	_make_build_hotbar(root)
	_make_catalog_bar(root)
	_make_journal_modal(root)
	_make_help(root)

func _make_build_reticle(root: Control) -> void:
	build_reticle = Control.new()
	build_reticle.name = "BuildAimReticle"
	build_reticle.anchor_left = 0.5
	build_reticle.anchor_right = 0.5
	build_reticle.anchor_top = 0.5
	build_reticle.anchor_bottom = 0.5
	build_reticle.offset_left = -90
	build_reticle.offset_right = 90
	build_reticle.offset_top = -30
	build_reticle.offset_bottom = 52
	build_reticle.mouse_filter = Control.MOUSE_FILTER_IGNORE
	build_reticle.visible = false
	root.add_child(build_reticle)

	reticle_h = ColorRect.new()
	reticle_h.color = MINT
	reticle_h.position = Vector2(78, 29)
	reticle_h.size = Vector2(24, 2)
	reticle_h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	build_reticle.add_child(reticle_h)

	reticle_v = ColorRect.new()
	reticle_v.color = MINT
	reticle_v.position = Vector2(89, 18)
	reticle_v.size = Vector2(2, 24)
	reticle_v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	build_reticle.add_child(reticle_v)

	reticle_dot = ColorRect.new()
	reticle_dot.color = GOLD
	reticle_dot.position = Vector2(87, 27)
	reticle_dot.size = Vector2(6, 6)
	reticle_dot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	build_reticle.add_child(reticle_dot)

	reticle_pill = PanelContainer.new()
	reticle_pill.name = "ReticleDiagnosticPill"
	reticle_pill.position = Vector2(-140, 48)
	reticle_pill.custom_minimum_size = Vector2(460, 28)
	reticle_pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	reticle_pill.add_theme_stylebox_override("panel", _style(Color(0.03, 0.08, 0.12, 0.88), Color("537a7d"), 8, 1, 6))
	build_reticle.add_child(reticle_pill)

	reticle_status = _label("AIM AT SURFACE", 12, PAPER, true, true)
	reticle_status.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	reticle_status.custom_minimum_size = Vector2(440, 18)
	reticle_pill.add_child(reticle_status)

func _make_build_hotbar(root: Control) -> void:
	build_hotbar = PanelContainer.new()
	build_hotbar.name = "BuildPartHotbar"
	build_hotbar.anchor_left = 0.5
	build_hotbar.anchor_right = 0.5
	build_hotbar.anchor_top = 1.0
	build_hotbar.anchor_bottom = 1.0
	build_hotbar.offset_left = -355
	build_hotbar.offset_right = 355
	build_hotbar.offset_top = -156
	build_hotbar.offset_bottom = -94
	build_hotbar.custom_minimum_size = Vector2(710, 60)
	build_hotbar.add_theme_stylebox_override("panel", _style(Color(0.03, 0.08, 0.12, 0.92), Color("537a7d"), 12, 1, 7))
	build_hotbar.visible = false
	root.add_child(build_hotbar)

	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	build_hotbar.add_child(row)

	hotbar_buttons.clear()
	for i in range(PART_NAMES.size()):
		var btn := Button.new()
		btn.name = "HotbarPart_%d" % (i + 1)
		btn.text = "[%d] %s" % [i + 1, PART_NAMES[i]]
		btn.custom_minimum_size = Vector2(108, 42)
		btn.add_theme_font_size_override("font_size", 13)
		btn.add_theme_color_override("font_color", PAPER)
		btn.pressed.connect(func() -> void: hotbar_part_selected.emit(i))
		row.add_child(btn)
		hotbar_buttons.append(btn)
	_refresh_hotbar(0)

func _make_catalog_bar(root: Control) -> void:
	catalog_bar = PanelContainer.new()
	catalog_bar.name = "CatalogBrowserBar"
	catalog_bar.anchor_left = 0.5
	catalog_bar.anchor_right = 0.5
	catalog_bar.anchor_top = 1.0
	catalog_bar.anchor_bottom = 1.0
	catalog_bar.offset_left = -395
	catalog_bar.offset_right = 395
	catalog_bar.offset_top = -206
	catalog_bar.offset_bottom = -162
	catalog_bar.custom_minimum_size = Vector2(790, 44)
	catalog_bar.add_theme_stylebox_override("panel", _style(Color(0.03, 0.08, 0.12, 0.92), Color("537a7d"), 10, 1, 5))
	catalog_bar.visible = false
	root.add_child(catalog_bar)

	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 6)
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	catalog_bar.add_child(row)

	cat_btn = Button.new()
	cat_btn.text = "[C] ALL"
	cat_btn.custom_minimum_size = Vector2(96, 32)
	cat_btn.add_theme_font_size_override("font_size", 12)
	cat_btn.add_theme_color_override("font_color", GOLD)
	cat_btn.add_theme_stylebox_override("normal", _style(Color(0.07, 0.15, 0.21, 0.95), Color("537a7d"), 6, 1, 4))
	cat_btn.pressed.connect(func() -> void: catalog_category_requested.emit())
	row.add_child(cat_btn)

	prev_part_btn = Button.new()
	prev_part_btn.text = "◀ ["
	prev_part_btn.custom_minimum_size = Vector2(42, 32)
	prev_part_btn.add_theme_font_size_override("font_size", 12)
	prev_part_btn.add_theme_color_override("font_color", PAPER)
	prev_part_btn.add_theme_stylebox_override("normal", _style(Color(0.07, 0.15, 0.21, 0.95), Color("537a7d"), 6, 1, 4))
	prev_part_btn.pressed.connect(func() -> void: catalog_prev_requested.emit())
	row.add_child(prev_part_btn)

	catalog_label = _label("Timber Beam · stud · 3.6 kg", 11, PAPER, true)
	catalog_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	catalog_label.clip_text = true
	catalog_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	catalog_label.custom_minimum_size = Vector2(310, 26)
	row.add_child(catalog_label)

	next_part_btn = Button.new()
	next_part_btn.text = "] ▶"
	next_part_btn.custom_minimum_size = Vector2(42, 32)
	next_part_btn.add_theme_font_size_override("font_size", 12)
	next_part_btn.add_theme_color_override("font_color", PAPER)
	next_part_btn.add_theme_stylebox_override("normal", _style(Color(0.07, 0.15, 0.21, 0.95), Color("537a7d"), 6, 1, 4))
	next_part_btn.pressed.connect(func() -> void: catalog_next_requested.emit())
	row.add_child(next_part_btn)

	guide_btn = Button.new()
	guide_btn.text = "[H] GUIDE"
	guide_btn.custom_minimum_size = Vector2(78, 32)
	guide_btn.add_theme_font_size_override("font_size", 12)
	guide_btn.add_theme_color_override("font_color", GOLD)
	guide_btn.add_theme_stylebox_override("normal", _style(Color(0.08, 0.18, 0.24, 0.95), GOLD, 6, 1, 4))
	guide_btn.pressed.connect(func() -> void: blueprint_guide_requested.emit())
	row.add_child(guide_btn)

	sim_rev_btn = Button.new()
	sim_rev_btn.text = "◀ REV"
	sim_rev_btn.custom_minimum_size = Vector2(68, 32)
	sim_rev_btn.add_theme_font_size_override("font_size", 12)
	sim_rev_btn.add_theme_color_override("font_color", PAPER)
	sim_rev_btn.add_theme_stylebox_override("normal", _style(Color(0.09, 0.19, 0.25, 0.95), Color("537a7d"), 6, 1, 4))
	sim_rev_btn.pressed.connect(func() -> void: sim_drive_requested.emit(-1.0))
	sim_rev_btn.visible = false
	row.add_child(sim_rev_btn)

	sim_stop_btn = Button.new()
	sim_stop_btn.text = "STOP"
	sim_stop_btn.custom_minimum_size = Vector2(58, 32)
	sim_stop_btn.add_theme_font_size_override("font_size", 12)
	sim_stop_btn.add_theme_color_override("font_color", GOLD)
	sim_stop_btn.add_theme_stylebox_override("normal", _style(Color(0.09, 0.19, 0.25, 0.95), GOLD, 6, 1, 4))
	sim_stop_btn.pressed.connect(func() -> void: sim_drive_requested.emit(0.0))
	sim_stop_btn.visible = false
	row.add_child(sim_stop_btn)

	sim_fwd_btn = Button.new()
	sim_fwd_btn.text = "FWD ▶"
	sim_fwd_btn.custom_minimum_size = Vector2(68, 32)
	sim_fwd_btn.add_theme_font_size_override("font_size", 12)
	sim_fwd_btn.add_theme_color_override("font_color", MINT)
	sim_fwd_btn.add_theme_stylebox_override("normal", _style(Color(0.09, 0.19, 0.25, 0.95), MINT, 6, 1, 4))
	sim_fwd_btn.pressed.connect(func() -> void: sim_drive_requested.emit(1.0))
	sim_fwd_btn.visible = false
	row.add_child(sim_fwd_btn)

	sim_btn = Button.new()
	sim_btn.text = "[P] TEST MACHINE"
	sim_btn.custom_minimum_size = Vector2(146, 32)
	sim_btn.add_theme_font_size_override("font_size", 12)
	sim_btn.add_theme_color_override("font_color", Color("102f3c"))
	sim_btn.add_theme_stylebox_override("normal", _style(MINT, Color("c4fae6"), 6, 1, 4))
	sim_btn.pressed.connect(func() -> void: simulation_toggle_requested.emit())
	row.add_child(sim_btn)

func set_hotbar_unlock_mask(mask: Array[bool]) -> void:
	for i in range(mini(mask.size(), _hotbar_unlocked.size())):
		_hotbar_unlocked[i] = bool(mask[i])
	_refresh_hotbar(-1)

func _refresh_hotbar(selected_idx: int) -> void:
	for i in range(hotbar_buttons.size()):
		var btn := hotbar_buttons[i]
		var unlocked := i < _hotbar_unlocked.size() and _hotbar_unlocked[i]
		var active_slot := unlocked and (i == selected_idx)
		btn.text = "[%d] %s" % [i + 1, PART_NAMES[i]] if unlocked else "[%d] %s 🔒" % [i + 1, PART_NAMES[i]]
		var border_col: Color = MINT if active_slot else (PART_COLORS[i].darkened(0.2) if unlocked else Color("4a5a63"))
		var bg_col: Color = Color(0.11, 0.25, 0.30, 0.98) if active_slot else (Color(0.06, 0.13, 0.18, 0.92) if unlocked else Color(0.04, 0.08, 0.11, 0.72))
		btn.add_theme_stylebox_override("normal", _style(bg_col, border_col, 8, 2 if active_slot else 1, 6))
		btn.add_theme_stylebox_override("hover", _style(bg_col.lightened(0.12), GOLD if unlocked else Color("6a7a84"), 8, 2, 6))
		btn.add_theme_stylebox_override("focus", _style(bg_col.lightened(0.12), GOLD if unlocked else Color("6a7a84"), 8, 2, 6))
		btn.add_theme_color_override("font_color", MINT if active_slot else (PAPER if unlocked else Color("7c9298")))

func _make_journal_modal(root: Control) -> void:
	journal_modal = ColorRect.new()
	journal_modal.name = "EngineeringJournalModal"
	journal_modal.color = Color(0.02, 0.05, 0.08, 0.78)
	journal_modal.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	journal_modal.mouse_filter = Control.MOUSE_FILTER_STOP
	journal_modal.visible = false
	root.add_child(journal_modal)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	journal_modal.add_child(center)

	journal_card = PanelContainer.new()
	journal_card.name = "JournalCard"
	journal_card.custom_minimum_size = Vector2(780, 480)
	journal_card.add_theme_stylebox_override("panel", _style(Color("092331"), Color("83e8c7"), 18, 2, 20))
	center.add_child(journal_card)

	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 12)
	journal_card.add_child(box)
	box.add_child(_label("✦   ENGINEERING JOURNAL  /  EXPERIMENT LOG & COMPARISON", 15, MINT, true))
	box.add_child(_label("Recorded observations from the Founders' Proving Grounds (game-model telemetry, not certified vehicle physics).", 13, Color("bcd6d5"), false, true))
	box.add_child(HSeparator.new())

	journal_body = RichTextLabel.new()
	journal_body.name = "JournalEntries"
	journal_body.bbcode_enabled = false
	journal_body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	journal_body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	journal_body.add_theme_font_size_override("normal_font_size", 15)
	journal_body.add_theme_color_override("default_color", PAPER)
	box.add_child(journal_body)

	var btn_row := HBoxContainer.new()
	btn_row.alignment = BoxContainer.ALIGNMENT_END
	box.add_child(btn_row)
	journal_close_btn = Button.new()
	journal_close_btn.text = "CLOSE JOURNAL  /  J  /  ESC"
	journal_close_btn.custom_minimum_size = Vector2(240, 42)
	journal_close_btn.add_theme_color_override("font_color", Color("102f3c"))
	journal_close_btn.add_theme_color_override("font_focus_color", Color("102f3c"))
	journal_close_btn.add_theme_color_override("font_hover_color", Color("102f3c"))
	journal_close_btn.add_theme_color_override("font_pressed_color", Color("102f3c"))
	journal_close_btn.add_theme_stylebox_override("normal", _style(MINT, Color("c4fae6"), 9, 1, 8))
	journal_close_btn.add_theme_stylebox_override("hover", _style(MINT.lightened(0.1), Color.WHITE, 9, 2, 8))
	journal_close_btn.add_theme_stylebox_override("focus", _style(MINT.lightened(0.1), GOLD, 9, 3, 8))
	journal_close_btn.pressed.connect(close_journal)
	btn_row.add_child(journal_close_btn)

func _make_help(root: Control) -> void:
	splash = ColorRect.new()
	splash.name = "WelcomeSplashOverlay"
	splash.color = Color(0.02, 0.05, 0.08, 0.72)
	splash.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	splash.mouse_filter = Control.MOUSE_FILTER_STOP
	root.add_child(splash)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	splash.add_child(center)

	splash_card = PanelContainer.new()
	splash_card.name = "WelcomeSplashCard"
	splash_card.custom_minimum_size = Vector2(700, 0)
	splash_card.add_theme_stylebox_override("panel", _style(Color("092331"), Color("83e8c7"), 18, 2, 22))
	center.add_child(splash_card)

	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 10)
	splash_card.add_child(col)
	col.add_child(_label("✦    WONDERFORGE : GENESIS", 30, MINT, true, true))
	col.add_child(_label("FOLLOW THE GOLD ◆ COMPASS · SOLVE THE 5-ACT LOOM CAMPAIGN · TEST YOUR ROVER", 14, GOLD, true, true))
	col.add_child(HSeparator.new())
	var intro := _label("1. EXPLORE & INVESTIGATE — Walk with WASD (Right Mouse to look), talk with Guild Inventors ([E]), inspect 10 Survey Relics, and unlock [V / F4] Field Scanner.\n2. INVENT ON WORK PADS — Press [B] on Workshop/Foundry Pads ([H] toggles 3D Blueprint Guide), snap motorized & hydraulic rigs, and run Live Physics ([P]).\n3. TUNE & COMPARE — Drive ForgeRover ([E]), test changes in Garage ([G]), review Trials/Lessons in Journal ([J]), or open the Valley Atlas ([M]).", 14, PAPER, false, true)
	intro.custom_minimum_size.x = 650
	col.add_child(intro)
	var controls := _label("Shortcuts: [F1] Help · [M] Codex & Atlas · [V/F4] Field Scanner · [F2] ORBIT Mentor · [F3] Almanac · [I] Scan · [F5/F9] Save/Load", 12, Color("a9c8c7"), false, true)
	controls.custom_minimum_size.x = 650
	col.add_child(controls)

	splash_start_btn = Button.new()
	splash_start_btn.text = "BEGIN EXPLORING  /  PRESS F1"
	splash_start_btn.custom_minimum_size = Vector2(280, 44)
	splash_start_btn.add_theme_font_size_override("font_size", 16)
	splash_start_btn.add_theme_color_override("font_color", Color("102f3c"))
	splash_start_btn.add_theme_color_override("font_focus_color", Color("102f3c"))
	splash_start_btn.add_theme_color_override("font_hover_color", Color("102f3c"))
	splash_start_btn.add_theme_color_override("font_pressed_color", Color("102f3c"))
	splash_start_btn.add_theme_stylebox_override("normal", _style(MINT, Color("c4fae6"), 10, 1, 8))
	splash_start_btn.add_theme_stylebox_override("hover", _style(MINT.lightened(0.1), Color.WHITE, 10, 2, 8))
	splash_start_btn.add_theme_stylebox_override("focus", _style(MINT.lightened(0.1), GOLD, 10, 3, 8))
	splash_start_btn.pressed.connect(toggle_help)
	col.add_child(splash_start_btn)
	splash_start_btn.grab_focus()

func toggle_help() -> void:
	splash.visible = not splash.visible
	if splash.visible and splash_start_btn != null:
		splash_start_btn.grab_focus()
	_sync_build_overlays()
	help_toggled.emit(splash.visible)

func is_journal_open() -> bool:
	return journal_modal != null and journal_modal.visible

func open_journal(comparison_text: String, records: Array[Dictionary], field_notes: Array[Dictionary] = [], lessons: Array[Dictionary] = [], unlocked_parts_count: int = 8, relic_count: int = 0, total_relics: int = 10) -> void:
	if journal_modal == null: return
	var lines: PackedStringArray = []
	lines.append("PROGRESSION SUMMARY · Parts Unlocked: %d / 42 · Relics: %d / %d · Lessons: %d / 8  (Press [M] for full Codex & Atlas)" % [unlocked_parts_count, relic_count, total_relics, lessons.size()])
	lines.append("")
	lines.append(comparison_text)
	lines.append("")
	if not lessons.is_empty():
		lines.append("UNLOCKED ENGINEERING FIELD LESSONS (%d):" % lessons.size())
		for lesson in lessons:
			lines.append("  • %s — %s" % [str(lesson.get("title", "")), str(lesson.get("principle", ""))])
		lines.append("")
	if not field_notes.is_empty():
		lines.append("FOUNDERS' VALLEY FIELD OBSERVATIONS (%d logged):" % field_notes.size())
		var n_count := mini(field_notes.size(), 8)
		for ni in range(n_count):
			var fn: Dictionary = field_notes[ni]
			var status_tag := "PASS" if bool(fn.get("passed", true)) else "TEST FAILED"
			lines.append("  [%s] %s — %s" % [status_tag, str(fn.get("kind", "note")).to_upper(), str(fn.get("summary", ""))])
			var fhyp := str(fn.get("hypothesis", ""))
			if not fhyp.is_empty():
				lines.append("       Hypothesis: %s" % fhyp)
		lines.append("")
	if records.is_empty():
		lines.append("No proving ground trials recorded yet.")
		lines.append("1. Press G to open the Inventor's Garage.")
		lines.append("2. Change one component and write a hypothesis.")
		lines.append("3. Run the Proving Grounds and complete all 6 gates.")
	else:
		lines.append("RECENT TRIALS (%d recorded):" % records.size())
		var count := mini(records.size(), 10)
		for i in range(count):
			var r: Dictionary = records[i]
			var bp: Dictionary = r.get("blueprint", {})
			var hyp: String = str(r.get("hypothesis", ""))
			if hyp.is_empty():
				hyp = "(no hypothesis entered)"
			lines.append("  #%d · %.2f s · peak %.1f km/h · battery %.0f%% · [%s / %s / %s / %s / %s / %s]" % [
				i + 1,
				float(r.get("time_s", 0.0)),
				float(r.get("peak_speed_kmh", 0.0)),
				float(r.get("charge_percent", 0.0)),
				str(bp.get("frame", "?")),
				str(bp.get("motor", "?")),
				str(bp.get("tire", "?")),
				str(bp.get("suspension", "?")),
				str(bp.get("gearbox", "?")),
				str(bp.get("battery", "?")),
			])
			lines.append("       Hypothesis: %s" % hyp)
	journal_body.text = "\n".join(lines)
	journal_modal.visible = true
	journal_close_btn.grab_focus()
	_sync_build_overlays()

func close_journal() -> void:
	if journal_modal == null or not journal_modal.visible: return
	journal_modal.visible = false
	journal_closed.emit()
	_sync_build_overlays()

func set_wayfinder(heading_deg: float, target_name: String, dist_m: float, rel_angle_rad: float) -> void:
	if compass_label == null:
		return
	var dirs := ["N", "NE", "E", "SE", "S", "SW", "W", "NW"]
	var idx := posmod(roundi(heading_deg / 45.0), 8)
	var arrow := "▲"
	if rel_angle_rad > 0.45:
		arrow = "◀"
	elif rel_angle_rad < -0.45:
		arrow = "▶"
	if absf(rel_angle_rad) > 2.35:
		arrow = "▼"
	compass_label.text = "%s  ·  ◆ %s  ·  %d m %s" % [dirs[idx], target_name.to_upper(), int(roundf(dist_m)), arrow]

func set_resources(amounts: Dictionary) -> void:
	status_label.add_theme_font_size_override("font_size", 11)
	status_label.text = "TIMBER %d · STONE %d · ALLOY %d\nCOPPER %d · RUBBER %d · GLASS %d · CLOTH %d" % [
		int(amounts.get("timber", 0)),
		int(amounts.get("stone", 0)),
		int(amounts.get("alloy", 0)),
		int(amounts.get("copper", 0)),
		int(amounts.get("rubber", 0)),
		int(amounts.get("glass", 0)),
		int(amounts.get("cloth", 0)),
	]

func set_catalog_state(category: String, part_name: String, family: String, mass_kg: float, cost: int, res_key: String, snap_on: bool, simulating: bool) -> void:
	_last_simulating = simulating
	if cat_btn != null:
		cat_btn.text = "[C] %s" % category.to_upper()
		cat_btn.visible = not simulating
		cat_btn.disabled = simulating
	if prev_part_btn != null:
		prev_part_btn.visible = not simulating
		prev_part_btn.disabled = simulating
	if next_part_btn != null:
		next_part_btn.visible = not simulating
		next_part_btn.disabled = simulating
	if guide_btn != null:
		guide_btn.visible = not simulating
		guide_btn.disabled = simulating
	if sim_rev_btn != null:
		sim_rev_btn.visible = simulating
	if sim_stop_btn != null:
		sim_stop_btn.visible = simulating
	if sim_fwd_btn != null:
		sim_fwd_btn.visible = simulating
	if catalog_label != null:
		if simulating:
			catalog_label.text = "LIVE PHYSICS · Use ◀ REV / STOP / FWD ▶ or [P] Reset"
		else:
			var snap_tag := "SNAP ON" if snap_on else "FREE"
			catalog_label.text = "%s · [%s] · %.1fkg · %d %s · %s" % [part_name, family, mass_kg, cost, res_key, snap_tag]
	if sim_btn != null:
		if simulating:
			sim_btn.text = "[P] STOP & RESET"
			sim_btn.add_theme_stylebox_override("normal", _style(GOLD, Color("ffe5b4"), 6, 1, 4))
		else:
			sim_btn.text = "[P] TEST MACHINE"
			sim_btn.add_theme_stylebox_override("normal", _style(MINT, Color("c4fae6"), 6, 1, 4))

func set_mission(title: String, hint: String, checklist: String = "", act_header: String = "", rank_badge: String = "") -> void:
	if mission_label != null:
		mission_label.text = title
	if hint_label != null:
		hint_label.text = hint
	if not checklist.is_empty() and banner_label != null:
		banner_label.text = checklist
	if not act_header.is_empty() and checklist_header != null:
		checklist_header.text = act_header
	if not rank_badge.is_empty() and objective_header != null:
		objective_header.text = "✦ CURRENT OBJECTIVE  ·  %s" % rank_badge.to_upper()

func set_scanner_readout(scan_on: bool, text: String = "") -> void:
	_scanner_active = scan_on
	if scanner_body != null and not text.is_empty():
		scanner_body.text = text
	_sync_build_overlays()

func set_pad_goal(near_pad: bool, title_txt: String = "", body_txt: String = "") -> void:
	_pad_goal_active = near_pad
	if pad_title != null and not title_txt.is_empty():
		pad_title.text = title_txt
	if pad_body != null and not body_txt.is_empty():
		pad_body.text = body_txt
	_sync_build_overlays()

func set_mode(building: bool, kind: String, count: int, selected_index: int = -1, driving: bool = false, simulating: bool = false) -> void:
	_last_building = building
	_last_driving = driving
	_last_simulating = simulating
	if simulating:
		build_label.text = "PHYSICS SIMULATION  ·  %d PARTS LIVE" % count
		footer.text = "[ / ] Motors Rev/Fwd · 0 Stop · P Reset · I Scan · ESC Exit"
	elif building:
		build_label.text = "BUILD MODE  ·  %s  ·  %d PARTS" % [kind.to_upper(), count]
		footer.text = "Click place · Q/T rotate · [/] catalog · C category · H blueprint · P test · V snap"
		_refresh_hotbar(selected_index)
	elif driving:
		build_label.text = "DRIVING MODE  ·  FORGEROVER"
		footer.text = "WASD drive · SHIFT overdrive · SPACE brake · F vectors · R reset · G garage · E exit"
	else:
		build_label.text = "EXPLORATION MODE  ·  FOUNDERS' VALLEY"
		footer.text = "WASD move · E interact · V scan · M codex · B build · G garage · J journal · F1 help"
	_sync_build_overlays()

func _sync_build_overlays() -> void:
	var modal_blocking := (splash != null and splash.visible) or (journal_modal != null and journal_modal.visible)
	var show_build := _last_building and not _last_driving and not modal_blocking
	if build_reticle != null:
		build_reticle.visible = show_build and not _last_simulating
	if build_hotbar != null:
		build_hotbar.visible = show_build and not _last_simulating
	if catalog_bar != null:
		catalog_bar.visible = (show_build or _last_simulating) and not _last_driving and not modal_blocking
	if pad_panel != null:
		pad_panel.visible = (show_build or _last_simulating) and _pad_goal_active and not _last_driving and not modal_blocking
	if scanner_panel != null:
		scanner_panel.visible = _scanner_active and not show_build and not _last_simulating and not _last_driving and not modal_blocking
	if context_hud != null and (show_build or _last_simulating or _last_driving or modal_blocking):
		context_hud.visible = false

func set_build_feedback(aim_status: String, preview_legal: bool, why_not: String = "") -> void:
	if build_reticle == null or not build_reticle.visible: return
	var col := MINT if preview_legal else (Color("edac52") if aim_status == "NO_SURFACE" else CORAL)
	reticle_h.color = col
	reticle_v.color = col
	reticle_dot.color = GOLD if preview_legal else col
	if not why_not.is_empty():
		var border_col := MINT if preview_legal else (GOLD if aim_status == "NO_SURFACE" else CORAL)
		var status_col := MINT if preview_legal else (GOLD if aim_status == "NO_SURFACE" else Color("ff9b8c"))
		reticle_status.text = why_not
		reticle_status.add_theme_color_override("font_color", status_col)
		if reticle_pill != null:
			reticle_pill.add_theme_stylebox_override("panel", _style(Color(0.03, 0.08, 0.12, 0.92), border_col, 8, 1, 6))
		return
	match aim_status:
		"READY", "SNAPPED":
			reticle_status.text = "READY TO PLACE · CLICK TO BUILD"
			reticle_status.add_theme_color_override("font_color", MINT)
			if reticle_pill != null:
				reticle_pill.add_theme_stylebox_override("panel", _style(Color(0.03, 0.08, 0.12, 0.90), MINT, 8, 1, 6))
		"OVERLAP":
			reticle_status.text = "WHY NOT? OVERLAPS EXISTING PART"
			reticle_status.add_theme_color_override("font_color", CORAL)
			if reticle_pill != null:
				reticle_pill.add_theme_stylebox_override("panel", _style(Color(0.03, 0.08, 0.12, 0.90), CORAL, 8, 1, 6))
		"MAX_PARTS":
			reticle_status.text = "WHY NOT? PART LIMIT REACHED"
			reticle_status.add_theme_color_override("font_color", CORAL)
			if reticle_pill != null:
				reticle_pill.add_theme_stylebox_override("panel", _style(Color(0.03, 0.08, 0.12, 0.90), CORAL, 8, 1, 6))
		_:
			reticle_status.text = "AIM AT GROUND OR PART SOCKET"
			reticle_status.add_theme_color_override("font_color", GOLD)
			if reticle_pill != null:
				reticle_pill.add_theme_stylebox_override("panel", _style(Color(0.03, 0.08, 0.12, 0.90), GOLD, 8, 1, 6))

func set_context(message: String) -> void:
	if context_hud == null: return
	var suppressed := _last_building or _last_driving or (splash != null and splash.visible) or is_journal_open()
	context_label.text = message
	context_hud.visible = not suppressed and not message.is_empty()

func set_rover_telemetry(data: Dictionary, guidance: String, driving: bool, vectors_on: bool = false) -> void:
	if rover_panel == null: return
	rover_panel.visible = driving
	if driving != _last_driving:
		_last_driving = driving
		if driving:
			build_label.text = "DRIVING MODE  ·  FORGEROVER"
			footer.text = "WASD drive · SHIFT overdrive · SPACE brake · F vectors · R reset · G garage · E exit"
		_sync_build_overlays()
	if not driving: return
	rover_speed.text = "%.1f km/h     •     %d / 4 wheels" % [float(data.get("speed_kmh", 0.0)), int(data.get("wheel_contact", 0))]
	if rover_physics_label != null:
		var lean := maxf(absf(float(data.get("pitch_deg", 0.0))), absf(float(data.get("roll_deg", 0.0))))
		var v_tag := "ON" if vectors_on else "OFF"
		var b_tag := " · OVERDRIVE" if bool(data.get("boost_active", false)) else ""
		rover_physics_label.text = "SLIP %.0f%% · LEAN %.1f° · %s%s · [F] %s" % [float(data.get("wheel_slip", 0.0)), lean, str(data.get("surface_kind", "valley")).to_upper(), b_tag, v_tag]
	rover_course.text = guidance
	rover_energy.value = clampf(float(data.get("charge_percent", 0.0)), 0, 100)

func show_audio_caption(value: String) -> void:
	if caption_label == null or caption_panel == null:
		return
	caption_label.text = value
	caption_panel.visible = not value.is_empty()
	if not value.is_empty():
		var tween := create_tween()
		tween.tween_interval(2.8)
		tween.tween_callback(_clear_caption.bind(value))

func _clear_caption(value: String) -> void:
	if is_instance_valid(caption_label) and caption_label.text == value:
		caption_label.text = ""
		if is_instance_valid(caption_panel):
			caption_panel.visible = false

func _process(delta: float) -> void:
	if _toast_timer > 0.0:
		_toast_timer -= delta
		if _toast_timer <= 0.0 and toast_panel != null:
			toast_panel.visible = false

func notice(value: String) -> void:
	toast_label.text = value
	if toast_panel != null:
		toast_panel.visible = not value.is_empty()
		_toast_timer = 4.5 if not value.is_empty() else 0.0
