extends CanvasLayer
class_name GenesisCodexModal

signal codex_closed
signal blueprint_selected(bp_id: String)

const CAMPAIGN := preload("res://scripts/campaign_registry.gd")
const BLUEPRINTS := preload("res://scripts/invention_blueprints.gd")
const CATALOG := preload("res://scripts/part_catalog.gd")

const BG := Color(0.032, 0.080, 0.118, 0.96)
const PANEL := Color(0.055, 0.125, 0.175, 0.96)
const BORDER := Color("558d8c")
const MINT := Color("83e8c7")
const GOLD := Color("f0c77e")
const CORAL := Color("d36d5c")
const INK := Color("eef7f2")
const MUTED := Color("acc7c6")

var active: bool = false
var current_tab: int = 0
var _shade: ColorRect
var _card: PanelContainer
var _rank_label: Label
var _act_label: Label
var _tab_buttons: Array[Button] = []
var _tab_bodies: Array[Control] = []
var _close_btn: Button

# Tab 0: Story & Missions
var _mission_list: ItemList
var _mission_detail: RichTextLabel
var _act_summary: Label
var _selected_mission_idx: int = 0

# Tab 1: Parts & Blueprints
var _parts_list: ItemList
var _part_detail: RichTextLabel
var _bp_list: ItemList
var _bp_detail: RichTextLabel
var _bp_project_btn: Button
var _part_ids_ordered: Array[String] = []
var _bp_ids_ordered: Array[String] = []

# Tab 2: Atlas & Capabilities
var _atlas_canvas: Control
var _cap_body: RichTextLabel

# Tab 3: Lessons
var _lesson_list: ItemList
var _lesson_detail: RichTextLabel

# Cached live context for redraws
var _story_flags: Dictionary = {}
var _visited: Dictionary = {}
var _actor_pos: Vector3 = Vector3.ZERO
var _almanac_summary: String = ""

func _style(bg: Color, border: Color = BORDER, radius: int = 10, bw: int = 1, pad: int = 10) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = border
	s.set_border_width_all(bw)
	s.set_corner_radius_all(radius)
	s.set_content_margin_all(pad)
	return s

func _lbl(txt: String, sz: int, col: Color, wrap: bool = true) -> Label:
	var l := Label.new()
	l.text = txt
	l.add_theme_font_size_override("font_size", sz)
	l.add_theme_color_override("font_color", col)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART if wrap else TextServer.AUTOWRAP_OFF
	return l

func _btn(txt: String, bg: Color, fg: Color = INK, h: int = 36) -> Button:
	var b := Button.new()
	b.text = txt
	b.custom_minimum_size = Vector2(0, h)
	b.add_theme_font_size_override("font_size", 13)
	b.add_theme_color_override("font_color", fg)
	b.add_theme_color_override("font_focus_color", fg)
	b.add_theme_color_override("font_hover_color", fg)
	b.add_theme_color_override("font_pressed_color", fg)
	b.add_theme_stylebox_override("normal", _style(bg, BORDER, 8, 1, 8))
	b.add_theme_stylebox_override("hover", _style(bg.lightened(0.12), MINT, 8, 2, 8))
	b.add_theme_stylebox_override("focus", _style(bg.lightened(0.12), GOLD, 8, 2, 8))
	return b

func _ready() -> void:
	layer = 18
	name = "InventorCodexModal"
	_shade = ColorRect.new()
	_shade.name = "CodexBackdrop"
	_shade.color = Color(0.015, 0.04, 0.065, 0.78)
	_shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_shade.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_shade)

	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 28)
	margin.add_theme_constant_override("margin_right", 28)
	margin.add_theme_constant_override("margin_top", 22)
	margin.add_theme_constant_override("margin_bottom", 22)
	_shade.add_child(margin)

	_card = PanelContainer.new()
	_card.name = "CodexCard"
	_card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_card.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_card.add_theme_stylebox_override("panel", _style(BG, MINT, 16, 2, 16))
	margin.add_child(_card)

	var root_v := VBoxContainer.new()
	root_v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	root_v.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root_v.add_theme_constant_override("separation", 10)
	_card.add_child(root_v)

	# Header
	var hdr := HBoxContainer.new()
	hdr.add_theme_constant_override("separation", 12)
	root_v.add_child(hdr)
	var title_box := VBoxContainer.new()
	title_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hdr.add_child(title_box)
	_act_label = _lbl("ACT I · THE SILENT WORKSHOP", 18, MINT, false)
	title_box.add_child(_act_label)
	_rank_label = _lbl("RANK I: APPRENTICE · 0 / 8 MISSIONS · 8 / 42 PARTS · 0 / 10 RELICS", 12, GOLD, false)
	title_box.add_child(_rank_label)
	_close_btn = _btn("CLOSE CODEX  [M / ESC]", Color("1f3c48"), INK, 38)
	_close_btn.custom_minimum_size.x = 190
	_close_btn.pressed.connect(close_codex)
	hdr.add_child(_close_btn)

	# Tab Bar
	var tab_row := HBoxContainer.new()
	tab_row.add_theme_constant_override("separation", 8)
	root_v.add_child(tab_row)
	var tab_names := ["01 · STORY & MISSIONS", "02 · PARTS & BLUEPRINTS", "03 · VALLEY ATLAS & SKILLS", "04 · FIELD LESSONS"]
	for i in range(tab_names.size()):
		var tb := _btn(tab_names[i], Color("142c38"), INK, 34)
		tb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tb.pressed.connect(_select_tab.bind(i))
		tab_row.add_child(tb)
		_tab_buttons.append(tb)

	root_v.add_child(HSeparator.new())

	# Tab Content Container
	var stack := Control.new()
	stack.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	stack.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root_v.add_child(stack)

	_build_tab_missions(stack)
	_build_tab_parts_blueprints(stack)
	_build_tab_atlas(stack)
	_build_tab_lessons(stack)

	_shade.visible = false
	set_process_unhandled_input(true)

func _build_tab_missions(parent: Control) -> void:
	var box := VBoxContainer.new()
	box.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	box.add_theme_constant_override("separation", 8)
	parent.add_child(box)

	_act_summary = _lbl("", 13, MUTED, true)
	box.add_child(_act_summary)

	var cols := HBoxContainer.new()
	cols.size_flags_vertical = Control.SIZE_EXPAND_FILL
	cols.add_theme_constant_override("separation", 12)
	box.add_child(cols)

	_mission_list = ItemList.new()
	_mission_list.custom_minimum_size.x = 320
	_mission_list.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_mission_list.add_theme_font_size_override("font_size", 13)
	_mission_list.item_selected.connect(_on_mission_selected)
	cols.add_child(_mission_list)

	var detail_panel := PanelContainer.new()
	detail_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	detail_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	detail_panel.add_theme_stylebox_override("panel", _style(PANEL, BORDER, 10, 1, 14))
	cols.add_child(detail_panel)

	_mission_detail = RichTextLabel.new()
	_mission_detail.bbcode_enabled = false
	_mission_detail.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_mission_detail.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_mission_detail.add_theme_font_size_override("normal_font_size", 14)
	_mission_detail.add_theme_color_override("default_color", INK)
	detail_panel.add_child(_mission_detail)
	_tab_bodies.append(box)

func _build_tab_parts_blueprints(parent: Control) -> void:
	var cols := HBoxContainer.new()
	cols.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	cols.add_theme_constant_override("separation", 12)
	parent.add_child(cols)

	# Left: Parts Catalog
	var p_col := VBoxContainer.new()
	p_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	p_col.size_flags_vertical = Control.SIZE_EXPAND_FILL
	p_col.add_theme_constant_override("separation", 6)
	cols.add_child(p_col)
	p_col.add_child(_lbl("INVENTOR PARTS CATALOG (42 MODULES)", 13, MINT, false))
	_parts_list = ItemList.new()
	_parts_list.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_parts_list.add_theme_font_size_override("font_size", 12)
	_parts_list.item_selected.connect(_on_part_selected)
	p_col.add_child(_parts_list)
	var p_panel := PanelContainer.new()
	p_panel.custom_minimum_size.y = 145
	p_panel.add_theme_stylebox_override("panel", _style(PANEL, BORDER, 10, 1, 10))
	p_col.add_child(p_panel)
	_part_detail = RichTextLabel.new()
	_part_detail.bbcode_enabled = false
	_part_detail.add_theme_font_size_override("normal_font_size", 13)
	_part_detail.add_theme_color_override("default_color", INK)
	p_panel.add_child(_part_detail)

	# Right: Blueprints
	var b_col := VBoxContainer.new()
	b_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b_col.size_flags_vertical = Control.SIZE_EXPAND_FILL
	b_col.add_theme_constant_override("separation", 6)
	cols.add_child(b_col)
	b_col.add_child(_lbl("INVENTOR BLUEPRINTS & SCHEMATICS", 13, GOLD, false))
	_bp_list = ItemList.new()
	_bp_list.custom_minimum_size.y = 170
	_bp_list.add_theme_font_size_override("font_size", 13)
	_bp_list.item_selected.connect(_on_bp_selected)
	b_col.add_child(_bp_list)
	var b_panel := PanelContainer.new()
	b_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	b_panel.add_theme_stylebox_override("panel", _style(PANEL, BORDER, 10, 1, 10))
	b_col.add_child(b_panel)
	_bp_detail = RichTextLabel.new()
	_bp_detail.bbcode_enabled = false
	_bp_detail.add_theme_font_size_override("normal_font_size", 13)
	_bp_detail.add_theme_color_override("default_color", INK)
	b_panel.add_child(_bp_detail)
	_bp_project_btn = _btn("PROJECT BLUEPRINT HOLOGRAM IN BUILD MODE [H]", MINT, Color("102f3c"), 38)
	_bp_project_btn.pressed.connect(_on_project_bp)
	b_col.add_child(_bp_project_btn)

	_tab_bodies.append(cols)

func _build_tab_atlas(parent: Control) -> void:
	var cols := HBoxContainer.new()
	cols.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	cols.add_theme_constant_override("separation", 12)
	parent.add_child(cols)

	var map_panel := PanelContainer.new()
	map_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	map_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	map_panel.add_theme_stylebox_override("panel", _style(Color("081a24"), BORDER, 12, 1, 6))
	cols.add_child(map_panel)

	_atlas_canvas = _ValleyAtlasView.new()
	_atlas_canvas.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_atlas_canvas.size_flags_vertical = Control.SIZE_EXPAND_FILL
	map_panel.add_child(_atlas_canvas)

	var cap_panel := PanelContainer.new()
	cap_panel.custom_minimum_size.x = 340
	cap_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	cap_panel.add_theme_stylebox_override("panel", _style(PANEL, BORDER, 12, 1, 12))
	cols.add_child(cap_panel)

	_cap_body = RichTextLabel.new()
	_cap_body.bbcode_enabled = false
	_cap_body.add_theme_font_size_override("normal_font_size", 13)
	_cap_body.add_theme_color_override("default_color", INK)
	cap_panel.add_child(_cap_body)

	_tab_bodies.append(cols)

func _build_tab_lessons(parent: Control) -> void:
	var cols := HBoxContainer.new()
	cols.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	cols.add_theme_constant_override("separation", 12)
	parent.add_child(cols)

	_lesson_list = ItemList.new()
	_lesson_list.custom_minimum_size.x = 320
	_lesson_list.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_lesson_list.add_theme_font_size_override("font_size", 13)
	_lesson_list.item_selected.connect(_on_lesson_selected)
	cols.add_child(_lesson_list)

	var l_panel := PanelContainer.new()
	l_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	l_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	l_panel.add_theme_stylebox_override("panel", _style(PANEL, BORDER, 12, 1, 14))
	cols.add_child(l_panel)

	_lesson_detail = RichTextLabel.new()
	_lesson_detail.bbcode_enabled = false
	_lesson_detail.add_theme_font_size_override("normal_font_size", 14)
	_lesson_detail.add_theme_color_override("default_color", INK)
	l_panel.add_child(_lesson_detail)

	_tab_bodies.append(cols)

func open_codex(story_flags: Dictionary, visited: Dictionary, actor_pos: Vector3, almanac_summary: String = "", tab_idx: int = -1) -> void:
	_story_flags = story_flags.duplicate(true)
	_visited = visited.duplicate(true)
	_actor_pos = actor_pos
	_almanac_summary = almanac_summary
	_refresh_all()
	if tab_idx >= 0 and tab_idx < _tab_bodies.size():
		_select_tab(tab_idx)
	else:
		_select_tab(current_tab)
	active = true
	_shade.visible = true
	_close_btn.grab_focus()

func close_codex() -> void:
	if not active:
		return
	active = false
	_shade.visible = false
	codex_closed.emit()

func _select_tab(idx: int) -> void:
	current_tab = clampi(idx, 0, _tab_bodies.size() - 1)
	for i in range(_tab_bodies.size()):
		_tab_bodies[i].visible = (i == current_tab)
		var b := _tab_buttons[i]
		var sel := (i == current_tab)
		b.add_theme_stylebox_override("normal", _style(MINT if sel else Color("142c38"), GOLD if sel else BORDER, 8, 2 if sel else 1, 8))
		b.add_theme_color_override("font_color", Color("102f3c") if sel else INK)
		b.add_theme_color_override("font_focus_color", Color("102f3c") if sel else INK)
		b.add_theme_color_override("font_hover_color", Color("102f3c") if sel else INK)
	if current_tab == 2 and _atlas_canvas != null:
		_atlas_canvas.queue_redraw()

func _refresh_all() -> void:
	var rank_info := CAMPAIGN.inventor_rank(_story_flags, _visited)
	var act_info := CAMPAIGN.current_act(_story_flags, _visited)
	var parts_map := CAMPAIGN.unlocked_parts(_story_flags, _visited)
	var relic_n := CAMPAIGN.discovered_relic_count(_visited)

	_act_label.text = str(act_info["title"])
	_rank_label.text = "RANK %s: %s  ·  %d / %d MISSIONS  ·  %d / 42 PARTS  ·  %d / 10 RELICS" % [
		str(rank_info["badge"]), str(rank_info["rank"]).to_upper(),
		int(rank_info["completed"]), int(rank_info["total"]),
		parts_map.size(), relic_n
	]
	_act_summary.text = str(act_info["summary"])

	# Missions
	_mission_list.clear()
	var done_map := CAMPAIGN.completed_map(_story_flags, _visited)
	var first_active := -1
	for i in range(CAMPAIGN.MISSIONS.size()):
		var m: Dictionary = CAMPAIGN.MISSIONS[i]
		var mid := str(m["id"])
		var mark := "✓" if bool(done_map.get(mid, false)) else ("▶" if CAMPAIGN.is_mission_unlocked(mid, _story_flags, _visited) else "◈")
		if mark == "▶" and first_active < 0:
			first_active = i
		_mission_list.add_item("%s  %s" % [mark, str(m["title"])])
	_selected_mission_idx = clampi(_selected_mission_idx if first_active < 0 else first_active, 0, CAMPAIGN.MISSIONS.size() - 1)
	_mission_list.select(_selected_mission_idx)
	_on_mission_selected(_selected_mission_idx)

	# Parts
	_parts_list.clear()
	_part_ids_ordered = CATALOG.all_ids()
	for pid in _part_ids_ordered:
		var spec := CATALOG.get_part(pid)
		var is_open := bool(parts_map.get(pid, false))
		var mark := "✓" if is_open else "🔒"
		_parts_list.add_item("%s  %s [%s]" % [mark, str(spec.get("name", pid)), str(spec.get("category", ""))])
	if not _part_ids_ordered.is_empty():
		_parts_list.select(0)
		_on_part_selected(0)

	# Blueprints
	_bp_list.clear()
	_bp_ids_ordered.clear()
	var unlocked_bps := CAMPAIGN.unlocked_blueprints(_story_flags, _visited)
	for bp in BLUEPRINTS.BLUEPRINTS:
		var bid := str(bp["id"])
		_bp_ids_ordered.append(bid)
		var is_open := unlocked_bps.has(bid)
		_bp_list.add_item("%s  %s" % ["✓" if is_open else "🔒", str(bp["title"])])
	if not _bp_ids_ordered.is_empty():
		_bp_list.select(0)
		_on_bp_selected(0)

	# Atlas & Capabilities
	if _atlas_canvas != null:
		_atlas_canvas.set("completed_map", done_map)
		_atlas_canvas.set("visited_map", _visited)
		_atlas_canvas.set("actor_pos", _actor_pos)
		_atlas_canvas.queue_redraw()
	var caps := CAMPAIGN.unlocked_capabilities(_story_flags, _visited)
	var cap_lines: PackedStringArray = ["UNLOCKED INVENTOR CAPABILITIES", ""]
	for c in CAMPAIGN.CAPABILITIES:
		var cid := str(c["id"])
		var has_it := bool(caps.get(cid, false))
		cap_lines.append("%s %s" % ["✓" if has_it else "○", str(c["title"])])
		cap_lines.append("   %s" % str(c["summary"]))
		cap_lines.append("")
	cap_lines.append("FOUNDER SURVEY RELICS (%d / 10)" % relic_n)
	for r in CAMPAIGN.RELICS:
		var found := bool(_visited.get("relic." + str(r["id"]), false))
		cap_lines.append("  %s %s (%s)" % ["★" if found else "·", str(r["title"]) if found else "Undiscovered Survey Monument", str(r["location"])])
	_cap_body.text = "\n".join(cap_lines)

	# Lessons
	_lesson_list.clear()
	var unlocked_l := CAMPAIGN.unlocked_lessons(_story_flags, _visited)
	var unlocked_ids: Dictionary = {}
	for ul in unlocked_l:
		unlocked_ids[str(ul["id"])] = true
	for l in CAMPAIGN.LESSONS:
		var lid := str(l["id"])
		_lesson_list.add_item("%s  %s" % ["✓" if unlocked_ids.has(lid) else "🔒", str(l["title"])])
	if not CAMPAIGN.LESSONS.is_empty():
		_lesson_list.select(0)
		_on_lesson_selected(0)

func _on_mission_selected(idx: int) -> void:
	if idx < 0 or idx >= CAMPAIGN.MISSIONS.size():
		return
	_selected_mission_idx = idx
	var m: Dictionary = CAMPAIGN.MISSIONS[idx]
	var mid := str(m["id"])
	var done_map := CAMPAIGN.completed_map(_story_flags, _visited)
	var status := "COMPLETED ✓" if bool(done_map.get(mid, false)) else ("ACTIVE / AVAILABLE ▶" if CAMPAIGN.is_mission_unlocked(mid, _story_flags, _visited) else "LOCKED (Complete earlier chapters)")
	var text := "%s\nStatus: %s\nLead Engineer: %s  ·  Site: %s\n\nSTORY BRIEF\n%s\n\nOBJECTIVE\n%s\n\nUNLOCKS & REWARDS\n%s" % [
		str(m["title"]), status, str(m["npc_name"]), str(m["landmark"]),
		str(m["story_hook"]), str(m["objective"]), str(m["unlock_summary"])
	]
	if not _almanac_summary.is_empty():
		text += "\n\nIMPOSSIBLE ALMANAC EXPEDITION [F3]\n" + _almanac_summary
	_mission_detail.text = text

func _on_part_selected(idx: int) -> void:
	if idx < 0 or idx >= _part_ids_ordered.size():
		return
	var pid := _part_ids_ordered[idx]
	var spec := CATALOG.get_part(pid)
	var parts_map := CAMPAIGN.unlocked_parts(_story_flags, _visited)
	var open := bool(parts_map.get(pid, false))
	var dims: Vector3 = spec.get("dimensions", Vector3.ONE)
	_part_detail.text = "%s (%s)\nStatus: %s\nSocket Family: %s  ·  Mass: %.1f kg  ·  Dims: %.1f×%.1f×%.1f m\nBuild Cost: %d %s" % [
		str(spec.get("name", pid)), pid,
		"UNLOCKED ✓" if open else ("LOCKED — " + CAMPAIGN.unlock_reason_for_part(pid)),
		str(spec.get("connector_family", "stud")), float(spec.get("mass_kg", 1.0)),
		dims.x, dims.y, dims.z, int(spec.get("cost_int", 1)), str(spec.get("resource", "alloy"))
	]

func _on_bp_selected(idx: int) -> void:
	if idx < 0 or idx >= _bp_ids_ordered.size():
		return
	var bid := _bp_ids_ordered[idx]
	var bp := BLUEPRINTS.get_blueprint(bid)
	var unlocked_bps := CAMPAIGN.unlocked_blueprints(_story_flags, _visited)
	var is_open := unlocked_bps.has(bid)
	_bp_detail.text = "%s (%s)\nStatus: %s\n\nENGINEERING PRINCIPLE\n%s\n\nASSEMBLY GUIDE\n%s" % [
		str(bp["title"]), str(bp["category"]),
		"UNLOCKED ✓" if is_open else "LOCKED — Progress story missions to unlock",
		str(bp["concept"]), str(bp["assembly_steps"])
	]
	_bp_project_btn.disabled = not is_open

func _on_project_bp() -> void:
	var sel := _bp_list.get_selected_items()
	if sel.is_empty():
		return
	var idx := int(sel[0])
	if idx >= 0 and idx < _bp_ids_ordered.size():
		blueprint_selected.emit(_bp_ids_ordered[idx])
		close_codex()

func _on_lesson_selected(idx: int) -> void:
	if idx < 0 or idx >= CAMPAIGN.LESSONS.size():
		return
	var l: Dictionary = CAMPAIGN.LESSONS[idx]
	var unlocked_l := CAMPAIGN.unlocked_lessons(_story_flags, _visited)
	var open := false
	for ul in unlocked_l:
		if str(ul["id"]) == str(l["id"]):
			open = true
			break
	if open:
		_lesson_detail.text = "%s\nConcept: %s\n\nPHYSICAL PRINCIPLE\n%s\n\nGAME MODEL & ASSUMPTIONS\n%s" % [
			str(l["title"]), str(l["concept"]), str(l["principle"]), str(l["model_note"])
		]
	else:
		_lesson_detail.text = "%s\n[LOCKED]\n\nComplete the corresponding engineering mission in Founders' Valley to unlock this field lesson from real experiments." % str(l["title"])

func _unhandled_input(event: InputEvent) -> void:
	if not active:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode in [KEY_ESCAPE, KEY_M, KEY_TAB]:
			close_codex()
			get_viewport().set_input_as_handled()
	elif event is InputEventJoypadButton and event.pressed and event.button_index == JOY_BUTTON_B:
		close_codex()
		get_viewport().set_input_as_handled()

class _ValleyAtlasView:
	extends Control
	var completed_map: Dictionary = {}
	var visited_map: Dictionary = {}
	var actor_pos: Vector3 = Vector3.ZERO

	func _to_map(wx: float, wz: float, rect: Rect2) -> Vector2:
		var nx := clampf((wx + 95.0) / 190.0, 0.03, 0.97)
		var nz := clampf((wz + 95.0) / 190.0, 0.03, 0.97)
		return Vector2(rect.position.x + nx * rect.size.x, rect.position.y + nz * rect.size.y)

	func _draw() -> void:
		var r := Rect2(Vector2(8, 8), size - Vector2(16, 16))
		if r.size.x < 40 or r.size.y < 40:
			return
		draw_rect(r, Color("0b222d"), true)
		draw_rect(r, Color("3c6b75"), false, 1.5)

		# River spline
		var r_pts: PackedVector2Array = []
		for v in GenesisLandscape.RIVER_SPINE:
			r_pts.append(_to_map(v.x, v.y, r))
		draw_polyline(r_pts, Color("4fa8a5"), 7.0)

		# Roads
		draw_line(_to_map(0, 6, r), _to_map(-66, -34, r), Color("8e7e64"), 3.0)
		draw_line(_to_map(0, 5, r), _to_map(66, -38, r), Color("86775f"), 3.0)
		draw_line(_to_map(16.5, -5.8, r), _to_map(18, -64, r), Color("67767b"), 3.0)

		# Loom Conduits
		var conduit_defs := [
			[Vector2(-15.6, -27.2), Vector2(-59.0, -41.0), bool(completed_map.get("m4_millrace_gears", false))],
			[Vector2(64.0, -39.0), Vector2(18.0, -64.0), bool(completed_map.get("m5_foundry_hoist", false))],
			[Vector2(-38.0, 36.0), Vector2(3.0, 4.0), bool(completed_map.get("m6_verdant_balance", false))],
			[Vector2(3.0, 4.0), Vector2(18.0, -49.0), bool(completed_map.get("m6_verdant_balance", false))],
		]
		for cd in conduit_defs:
			var col := Color("78f2cf") if bool(cd[2]) else Color("4c4239")
			draw_line(_to_map(cd[0].x, cd[0].y, r), _to_map(cd[1].x, cd[1].y, r), col, 2.0 if bool(cd[2]) else 1.2)

		# Landmarks
		var font := ThemeDB.fallback_font
		var lms := [
			["Workshop", Vector2(3, 4), Color("efc889")],
			["Almanac Portal", Vector2(17, 16), Color("9fe3ca")],
			["Bridge", Vector2(-25, -9), Color("67b9b3")],
			["River Ford", Vector2(-33.5, 3), Color("83e8c7")],
			["Mill", Vector2(-15.6, -27.2), Color("d8a354")],
			["Foundry", Vector2(64, -39), Color("f3ad5d")],
			["Grove", Vector2(-38, 36), Color("96f3b2")],
			["Observatory", Vector2(-59, -41), Color("c0a1ff")],
			["Loom Vault", Vector2(18, -64), Color("8ef5d4") if bool(completed_map.get("m7_astral_orrery", false)) else Color("d36d5c")],
			["Proving Track", Vector2(38, 52), Color("77f0da")],
		]
		for lm in lms:
			var mp := _to_map(lm[1].x, lm[1].y, r)
			draw_circle(mp, 5.5, lm[2])
			if font != null:
				draw_string(font, mp + Vector2(7, 4), str(lm[0]), HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color("eef7f2"))

		# Relics
		for rel in preload("res://scripts/campaign_registry.gd").RELICS:
			var rp := _to_map(rel["pos"].x, rel["pos"].y, r)
			var found := bool(visited_map.get("relic." + str(rel["id"]), false))
			draw_circle(rp, 2.8, Color("83e8c7") if found else Color("f0c77e"))

		# Player marker
		var pp := _to_map(actor_pos.x, actor_pos.z, r)
		draw_circle(pp, 6.5, Color("ffffff"))
		draw_circle(pp, 4.2, Color("d36d5c"))
		if font != null:
			draw_string(font, Vector2(r.position.x + 8, r.end.y - 8), "VALLEY ATLAS · White=You · Teal Lines=Active Loom Conduits · Dots=Relics", HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color("acc7c6"))
