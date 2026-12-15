extends CanvasLayer
# Native, keyboard-friendly Godot UI. No webview, trackers, or cloud requirements.
signal region_requested(region: String)
signal quest_requested(quest_id: String)
signal goto_requested()
signal predict_requested(prediction: String)
signal trial_requested(first: String, second: String, setting: int)
signal blueprint_export_requested()
signal blueprint_import_requested(code: String)
signal save_requested()
signal load_requested()
signal humor_changed(enabled: bool)
signal museum_changed(enabled: bool)
signal sound_changed(enabled: bool)
signal library_requested(kind: String)
signal repair_requested()
signal return_requested()

const CATALOG := preload("res://expansions/impossible_almanac/godot/almanac_catalog.gd")
const ACCENT := Color("9fe3ca")
var root: Control
var status_panel: PanelContainer
var compass_panel: PanelContainer
var compass_label: Label
var message_panel: PanelContainer
var bottom_panel: PanelContainer
var tablet: PanelContainer
var top_status: Label
var bottom_context: Label
var message: Label
var region_buttons: Array[Button] = []
var quest_items: ItemList
var quest_ids: Array[String] = []
var quest_title: Label
var quest_text: RichTextLabel
var stage_badge: Label
var reward_text: Label
var part_first: OptionButton
var part_second: OptionButton
var parts: Array = []
var tuning: HSlider
var tuning_label: Label
var hypothesis: LineEdit
var trial_button: Button
var repair_button: Button
var prediction_button: Button
var trial_output: Label
var code_box: TextEdit
var humor_switch: CheckButton
var museum_switch: CheckButton
var sound_switch: CheckButton
var modal: AcceptDialog
var modal_body: RichTextLabel
var tablet_message: Label
var goto_button: Button
var mode_label: Label
var selected_quest: String = ""
var active_region: String = "Founders Valley"
var is_challenge: bool = false
var current_challenge: String = ""
var _tuning_prefix: String = "Control setting"
var _tuning_suffix: String = ""

func _panel_style(bg: Color, border: Color = Color(0.32, 0.50, 0.48, 0.75), pad_h: int = 14, pad_v: int = 10) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(6)
	sb.content_margin_left = pad_h
	sb.content_margin_right = pad_h
	sb.content_margin_top = pad_v
	sb.content_margin_bottom = pad_v
	return sb

func _label(text_value: String, font_size: int = 16, color_value: Color = Color("e7efec"), wrap: bool = true) -> Label:
	var result := Label.new()
	result.text = text_value
	result.add_theme_font_size_override("font_size",font_size)
	result.add_theme_color_override("font_color",color_value)
	result.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART if wrap else TextServer.AUTOWRAP_OFF
	return result

func _button(text_value: String, action: Callable) -> Button:
	var btn := Button.new()
	btn.text = text_value
	btn.custom_minimum_size = Vector2(0,31)
	btn.pressed.connect(action)
	return btn

func _vbox(sep: int = 6) -> VBoxContainer:
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation",sep)
	return col

func _ready() -> void:
	root = Control.new()
	root.name = "AlmanacHUD"
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)
	status_panel = PanelContainer.new()
	status_panel.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	status_panel.custom_minimum_size.y = 48
	status_panel.add_theme_stylebox_override("panel",_panel_style(Color(0.08, 0.12, 0.14, 0.88),Color(0.28, 0.48, 0.44, 0.75),16,10))
	root.add_child(status_panel)
	top_status = _label("THE IMPOSSIBLE ALMANAC",18,ACCENT,false)
	status_panel.add_child(top_status)
	compass_panel = PanelContainer.new()
	compass_panel.name = "AlmanacWayfinderCompass"
	compass_panel.anchor_left = 0.5
	compass_panel.anchor_right = 0.5
	compass_panel.offset_left = -280
	compass_panel.offset_right = 280
	compass_panel.offset_top = 54
	compass_panel.offset_bottom = 88
	compass_panel.custom_minimum_size = Vector2(560, 34)
	compass_panel.add_theme_stylebox_override("panel",_panel_style(Color(0.06, 0.10, 0.13, 0.88),Color("d8a354"),14,5))
	root.add_child(compass_panel)
	compass_label = _label("N  ·  ◆ EXPLORE REGION  ·  [F3] FIELD BOOK",13,Color("f5d28c"),false)
	compass_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	compass_panel.add_child(compass_label)
	bottom_panel = PanelContainer.new()
	bottom_panel.anchor_top = 1.0
	bottom_panel.anchor_bottom = 1.0
	bottom_panel.anchor_right = 1.0
	bottom_panel.offset_top = -56
	bottom_panel.offset_left = 15
	bottom_panel.offset_right = -15
	bottom_panel.offset_bottom = -10
	bottom_panel.add_theme_stylebox_override("panel",_panel_style(Color(0.08, 0.12, 0.14, 0.88),Color(0.28, 0.48, 0.44, 0.75),14,8))
	root.add_child(bottom_panel)
	bottom_context = _label("WASD move  ·  Right-Drag look  ·  E interact  ·  F3 field book  ·  F5 save  ·  F9 load",16,Color("e7efec"),false)
	bottom_panel.add_child(bottom_context)
	message_panel = PanelContainer.new()
	message_panel.name = "AlmanacStatusBanner"
	message_panel.anchor_left = 0.5
	message_panel.anchor_right = 0.5
	message_panel.offset_left = -360
	message_panel.offset_right = 360
	message_panel.offset_top = 92
	message_panel.offset_bottom = 128
	message_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	message_panel.add_theme_stylebox_override("panel",_panel_style(Color(0.06, 0.10, 0.13, 0.80),Color(0.32, 0.50, 0.48, 0.55),12,5))
	root.add_child(message_panel)
	message = _label("",14,Color("fbd28d"))
	message.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	message.custom_minimum_size.x = 696
	message_panel.add_child(message)
	message.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_build_tablet()
	parts = CATALOG.read_table("parts").get("parts",[])
	for p in parts:
		part_first.add_item(str(p["name"]))
		part_second.add_item(str(p["name"]))
	part_first.select(0)
	part_second.select(12)
	set_visible_tablet(false)

func _build_tablet() -> void:
	tablet = PanelContainer.new()
	tablet.name = "AlmanacFieldBook"
	tablet.anchor_right = 1.0
	tablet.anchor_bottom = 1.0
	tablet.offset_left = 14
	tablet.offset_top = 10
	tablet.offset_right = -14
	tablet.offset_bottom = -10
	tablet.add_theme_stylebox_override("panel",_panel_style(Color(0.09, 0.12, 0.15, 0.96),Color(0.38, 0.62, 0.56, 0.85),14,10))
	root.add_child(tablet)
	var whole := _vbox()
	whole.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	whole.size_flags_vertical = Control.SIZE_EXPAND_FILL
	tablet.add_child(whole)
	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation",8)
	whole.add_child(header)
	var header_title := _label("THE IMPOSSIBLE ALMANAC  /  ENGINEERING FIELD BOOK",20,ACCENT,false)
	header_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header_title.clip_text = true
	header.add_child(header_title)
	header.add_child(_button("SAVE",func() -> void: save_requested.emit()))
	header.add_child(_button("LOAD",func() -> void: load_requested.emit()))
	header.add_child(_button("RETURN TO GENESIS",func() -> void: return_requested.emit()))
	header.add_child(_button("CLOSE · F3",func() -> void: set_visible_tablet(false)))
	var region_row := HBoxContainer.new()
	region_row.add_theme_constant_override("separation",6)
	whole.add_child(region_row)
	for region_name in ["Founders Valley", "Sky Citadels", "Copperwild", "Crystal Deep", "Verdant Circuit", "Ember Frontier"]:
		var button := _button(region_name,_region_click.bind(region_name))
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		region_row.add_child(button)
		region_buttons.append(button)
	var notice_bar := PanelContainer.new()
	notice_bar.add_theme_stylebox_override("panel",_panel_style(Color(0.13, 0.18, 0.21, 0.92),Color(0.32, 0.50, 0.48, 0.6),10,6))
	whole.add_child(notice_bar)
	tablet_message = _label("",15,Color("fbd28d"))
	tablet_message.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	notice_bar.add_child(tablet_message)
	var panels := HBoxContainer.new()
	panels.size_flags_vertical = Control.SIZE_EXPAND_FILL
	panels.add_theme_constant_override("separation",14)
	whole.add_child(panels)
	var side := _vbox()
	side.custom_minimum_size.x = 240
	side.size_flags_vertical = Control.SIZE_EXPAND_FILL
	panels.add_child(side)
	side.add_child(_label("MISSIONS / EVIDENCE",16,ACCENT))
	quest_items = ItemList.new()
	quest_items.size_flags_vertical = Control.SIZE_EXPAND_FILL
	quest_items.item_selected.connect(_on_quest_list_selection)
	side.add_child(quest_items)
	goto_button = _button("GUIDE ME TO SITE",func() -> void: goto_requested.emit())
	side.add_child(goto_button)
	side.add_child(_label("Select a mission; walk to the glowing markers. Secrets and encounters are optional.",13))
	var story := _vbox()
	story.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	story.size_flags_vertical = Control.SIZE_EXPAND_FILL
	panels.add_child(story)
	mode_label = _label("ADVENTURE MODE",14,ACCENT)
	story.add_child(mode_label)
	quest_title = _label("Choose a mission",21,Color("fff0ca"))
	story.add_child(quest_title)
	stage_badge = _label("PROGRESS",15,ACCENT)
	story.add_child(stage_badge)
	quest_text = RichTextLabel.new()
	quest_text.bbcode_enabled = false
	quest_text.fit_content = false
	quest_text.scroll_active = true
	quest_text.size_flags_vertical = Control.SIZE_EXPAND_FILL
	quest_text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	quest_text.add_theme_font_size_override("normal_font_size",15)
	story.add_child(quest_text)
	reward_text = _label("",14,Color("f9d792"))
	story.add_child(reward_text)
	var lab_scroll := ScrollContainer.new()
	lab_scroll.custom_minimum_size.x = 385
	lab_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	lab_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	lab_scroll.follow_focus = true
	panels.add_child(lab_scroll)
	var lab := _vbox(3)
	lab.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lab_scroll.add_child(lab)
	lab.add_child(_label("THE 3D MAKER LAB",18,ACCENT))
	lab.add_child(_label("PRIMARY PART",13))
	part_first = OptionButton.new()
	part_first.clip_text = true
	part_first.fit_to_longest_item = false
	lab.add_child(part_first)
	lab.add_child(_label("SUPPORT PART",13))
	part_second = OptionButton.new()
	part_second.clip_text = true
	part_second.fit_to_longest_item = false
	lab.add_child(part_second)
	tuning_label = _label("Calibration",14)
	lab.add_child(tuning_label)
	tuning = HSlider.new()
	tuning.min_value = 0
	tuning.max_value = 100
	tuning.step = 1
	tuning.value = 50
	tuning.value_changed.connect(func(v: float) -> void: _update_tuning_label(int(v)))
	lab.add_child(tuning)
	lab.add_child(_label("PREDICT FIRST · One sentence is enough",13))
	hypothesis = LineEdit.new()
	hypothesis.max_length = 320
	hypothesis.placeholder_text = "I predict that... because..."
	hypothesis.text_submitted.connect(func(txt: String) -> void:
		if prediction_button != null and not prediction_button.disabled:
			predict_requested.emit(txt)
	)
	lab.add_child(hypothesis)
	prediction_button = _button("RECORD PREDICTION",func() -> void: predict_requested.emit(hypothesis.text))
	lab.add_child(prediction_button)
	trial_button = _button("RUN 3D CONTRAPTION TEST",_on_run_test)
	lab.add_child(trial_button)
	repair_button = _button("REPAIR & RECALIBRATE USED PART",func() -> void: repair_requested.emit())
	lab.add_child(repair_button)
	trial_output = _label("Results appear here. Simulated 3D game-physics rig, not certified real-world engineering.",13)
	lab.add_child(trial_output)
	lab.add_child(_label("BLUEPRINT RELAY · Offline family sharing",13,ACCENT))
	code_box = TextEdit.new()
	code_box.custom_minimum_size.y = 36
	code_box.wrap_mode = TextEdit.LINE_WRAPPING_BOUNDARY
	lab.add_child(code_box)
	var relay_buttons := HBoxContainer.new()
	relay_buttons.add_theme_constant_override("separation",8)
	lab.add_child(relay_buttons)
	var export_btn := _button("EXPORT",func() -> void: blueprint_export_requested.emit())
	export_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	relay_buttons.add_child(export_btn)
	var import_btn := _button("IMPORT",func() -> void: blueprint_import_requested.emit(code_box.text.strip_edges()))
	import_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	relay_buttons.add_child(import_btn)
	humor_switch = CheckButton.new()
	humor_switch.text = "Gentle humor"
	humor_switch.button_pressed = true
	humor_switch.toggled.connect(func(value: bool) -> void: humor_changed.emit(value))
	lab.add_child(humor_switch)
	museum_switch = CheckButton.new()
	museum_switch.text = "Show failed tests in Museum"
	museum_switch.toggled.connect(func(value: bool) -> void: museum_changed.emit(value))
	lab.add_child(museum_switch)
	sound_switch = CheckButton.new()
	sound_switch.text = "Sound cues (always subtitled)"
	sound_switch.button_pressed = true
	sound_switch.toggled.connect(func(value: bool) -> void: sound_changed.emit(value))
	lab.add_child(sound_switch)
	var library := GridContainer.new()
	library.columns = 2
	library.add_theme_constant_override("h_separation",6)
	library.add_theme_constant_override("v_separation",6)
	lab.add_child(library)
	for pair in [["JOURNAL","journal"],["MUSEUM","museum"],["SECRETS","secrets"],["HONORS","honors"],["ORBIT QUESTION","mentor"]]:
		var kind_key: String = str(pair[1])
		var lib_btn := _button(str(pair[0]),func() -> void: library_requested.emit(kind_key))
		lib_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		library.add_child(lib_btn)
	lab.add_child(_label("No leaderboards · No ads · No required AI · Local saves",12))
	modal = AcceptDialog.new()
	modal.title = "FIELD JOURNAL"
	modal_body = RichTextLabel.new()
	modal_body.bbcode_enabled = false
	modal_body.scroll_active = true
	modal_body.custom_minimum_size = Vector2(640,360)
	modal_body.add_theme_font_size_override("normal_font_size",16)
	modal.add_child(modal_body)
	root.add_child(modal)

func _region_click(target: String) -> void:
	region_requested.emit(target)

func show_modal(title_text: String, body: String) -> void:
	modal.title = title_text
	if modal_body != null:
		modal_body.text = body
	else:
		modal.dialog_text = body
	modal.popup_centered_ratio(0.68)

func _on_run_test() -> void:
	if parts.is_empty(): return
	var a: int = part_first.selected
	var b: int = part_second.selected
	if a < 0 or b < 0 or a >= parts.size() or b >= parts.size(): return
	trial_requested.emit(str(parts[a]["id"]),str(parts[b]["id"]),int(tuning.value))

func _on_quest_list_selection(index: int) -> void:
	if index < 0 or index >= quest_ids.size(): return
	quest_requested.emit(quest_ids[index])

func set_visible_tablet(open: bool) -> void:
	if tablet != null: tablet.visible = open
	if status_panel != null: status_panel.visible = not open
	if compass_panel != null: compass_panel.visible = not open
	if bottom_panel != null: bottom_panel.visible = not open
	if message_panel != null: message_panel.visible = not open and not (message != null and message.text.is_empty())
	if message != null: message.visible = not open

func set_wayfinder(heading_deg: float, target_name: String, dist_m: float, rel_angle_rad: float, show_dist: bool = true) -> void:
	if compass_label == null:
		return
	var dirs := ["N", "NE", "E", "SE", "S", "SW", "W", "NW"]
	var idx := posmod(roundi(heading_deg / 45.0), 8)
	if not show_dist:
		compass_label.text = "%s  ·  ◆ %s" % [dirs[idx], target_name.to_upper()]
		return
	var arrow := "▲"
	if rel_angle_rad > 0.45:
		arrow = "◀"
	elif rel_angle_rad < -0.45:
		arrow = "▶"
	if absf(rel_angle_rad) > 2.35:
		arrow = "▼"
	compass_label.text = "%s  ·  ◆ %s  ·  %d m %s" % [dirs[idx], target_name.to_upper(), int(roundf(dist_m)), arrow]

func is_open() -> bool:
	return tablet != null and tablet.visible

func is_modal_open() -> bool:
	return modal != null and modal.visible

func _update_tuning_label(setting_value: int) -> void:
	if tuning_label == null: return
	if _tuning_suffix.is_empty():
		tuning_label.text = "%s: %d / 100" % [_tuning_prefix, setting_value]
	else:
		tuning_label.text = "%s  ·  %d / 100 %s" % [_tuning_prefix, setting_value, _tuning_suffix]

func show_message(text_value: String) -> void:
	if message != null: message.text = text_value
	if message_panel != null: message_panel.visible = not is_open() and not text_value.is_empty()
	if tablet_message != null: tablet_message.text = text_value

func show_context(text_value: String) -> void:
	if bottom_context != null: bottom_context.text = text_value

func set_relay_code(code: String) -> void:
	code_box.text = code

func set_lab_result(text_value: String) -> void:
	trial_output.text = text_value

func reset_part_selection(first: String, second: String, setting: int) -> void:
	for i in range(parts.size()):
		if str(parts[i]["id"]) == first: part_first.select(i)
		if str(parts[i]["id"]) == second: part_second.select(i)
	tuning.value = setting

func refresh(service, region: String, quest_id: String, profiles: Dictionary, challenge_id: String = "") -> void:
	var quest_changed: bool = quest_id != selected_quest
	active_region = region
	selected_quest = quest_id
	is_challenge = not challenge_id.is_empty()
	current_challenge = challenge_id
	if quest_changed and hypothesis != null:
		hypothesis.text = str(service.predictions.get(quest_id,""))
	top_status.text = "ALMANAC  ·  %s     |     GUILD FAVOR %d     |     %d / 36 MISSIONS     |     %d / 36 SECRETS     |     DAY %d" % [
		region,service.reputation,service.completed.size(),service.secrets.size(),service.world_day]
	for button in region_buttons:
		button.disabled = button.text == region
	quest_items.clear()
	quest_ids.clear()
	var chosen_index: int = -1
	for q in CATALOG.read_table("quests").get("quests",[]):
		if q.get("region","") != region: continue
		var id_value: String = str(q["id"])
		quest_ids.append(id_value)
		var mark: String = "✓" if service.completed.has(id_value) else ("▶" if service.is_available(id_value) else "◈")
		quest_items.add_item("%s  %s" % [mark,str(q["title"])])
		if id_value == quest_id: chosen_index = quest_ids.size()-1
	if chosen_index >= 0: quest_items.select(chosen_index)
	var q: Dictionary = service.quests.get(quest_id,{})
	if q.is_empty():
		quest_title.text = "Choose a mission"
		quest_text.text = "Visit a region to discover its engineers."
		return
	var step: String = service.stage_name(quest_id)
	mode_label.text = "MAKER GAME" if is_challenge else ("CHAPTER MISSION" if q["kind"] == "chapter" else "OPTIONAL ADVENTURE")
	quest_title.text = str(q["title"])
	stage_badge.text = "STAGE  ·  %s" % step.to_upper()
	var intro: String = str(q["hook"])
	var details: String = str(q["required_machine_task"])
	var objective: String = service.next_objective(quest_id)
	var narrative: String = "%s\n\nYOUR INVENTION\n%s\n\nCURRENT ACTION\n%s\n\nCONCEPT\n%s\n\nDESIGN PATHS\n• %s\n• %s\n\nFAIL FORWARD\n%s" % [
		intro,details,objective,str(q["learning_goal"]),str(q["valid_solution_families"][0]),str(q["valid_solution_families"][1]),str(q["failure_forward"])]
	var mystery: String = str(q.get("mystery_thread", ""))
	if not mystery.is_empty():
		narrative += "\n\nALMANAC MYSTERY THREAD\n" + mystery
	if service.completed.has(quest_id): narrative += "\n\nWORLD CHANGE\n" + str(q["persistent_world_change"])
	if is_challenge:
		var game_hook: String = ""
		for game in CATALOG.read_table("replay_challenges").get("challenges",[]):
			if game.get("id","") == challenge_id:
				game_hook = str(game.get("hook",""))
				break
		narrative = "MAKER GAME (replayable)\n" + game_hook + "\n\nUse the test bench to set a personal best. No social ranking, no repeat-currency rewards.\n\n" + narrative
	quest_text.text = narrative
	var profile: Dictionary = profiles.get(quest_id,{})
	if not profile.is_empty():
		_tuning_prefix = str(profile["control_label"])
		_tuning_suffix = "(calibration %.0f ± %.0f)" % [float(profile["optimal_setting"]),float(profile["acceptable_deviation"])]
		_update_tuning_label(int(tuning.value))
		var goal: String = "at least" if profile["comparison"] == "gte" else "at most"
		reward_text.text = "RIG TARGET · %s %.2f %s · SIMULATED 3D GAME-PHYSICS RIG (not certified engineering)" % [goal,float(profile["target"]),str(profile["unit"])]
	else:
		_tuning_prefix = "Control setting"
		_tuning_suffix = ""
		_update_tuning_label(int(tuning.value))
		reward_text.text = ""
	prediction_button.disabled = step != "predict" or is_challenge
	trial_button.disabled = (step != "test" and not is_challenge)
	if repair_button != null:
		var has_tested: bool = service.tested_parts.has(service.first_part) or service.tested_parts.has(service.second_part)
		repair_button.disabled = not has_tested
	goto_button.disabled = service.completed.has(quest_id)
	humor_switch.set_pressed_no_signal(bool(service.humor_on))
	museum_switch.set_pressed_no_signal(bool(service.museum_opt_in))
	sound_switch.set_pressed_no_signal(bool(service.sound_enabled))
