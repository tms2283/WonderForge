extends CanvasLayer
class_name GenesisRoverGarage

signal trial_requested(configuration: Dictionary, hypothesis: String)
signal build_applied(configuration: Dictionary)
signal garage_closed

const MODEL := preload("res://scripts/rover_blueprint.gd")
const CAMPAIGN := preload("res://scripts/campaign_registry.gd")
const INK := Color("e7f6f1")
const MINT := Color("83e8c7")
const MUTED := Color("a5c6cd")
const GOLD := Color("f1c88e")
var active: bool = false
var config: Dictionary = {}
var _unlocked_options: Dictionary = {}
var selectors: Dictionary = {}
var stats_label: RichTextLabel
var torque_plot: Control
var advice_label: Label
var hypothesis: LineEdit
var history: Label
var focus_button: Button
var main_panel: PanelContainer

func _style(color: Color, border: Color, radius: int = 16, border_w: int = 1, margin: int = 14) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = color
	s.border_color = border
	s.set_border_width_all(border_w)
	s.set_corner_radius_all(radius)
	s.set_content_margin_all(margin)
	return s

func _title(value: String, size: int, color: Color = INK) -> Label:
	var l := Label.new()
	l.text = value
	l.add_theme_font_size_override("font_size",size)
	l.add_theme_color_override("font_color",color)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return l

func _button(label: String, color: Color, dark: bool = false, height: int = 42) -> Button:
	var b := Button.new()
	b.text = label
	b.custom_minimum_size = Vector2(0, height)
	b.add_theme_font_size_override("font_size",14)
	b.add_theme_color_override("font_color",Color("102f3c") if dark else INK)
	b.add_theme_color_override("font_focus_color",Color("102f3c") if dark else INK)
	b.add_theme_color_override("font_hover_color",Color("102f3c") if dark else INK)
	b.add_theme_color_override("font_pressed_color",Color("102f3c") if dark else INK)
	b.add_theme_stylebox_override("normal",_style(color, color.lightened(0.15),9,1,10))
	b.add_theme_stylebox_override("hover",_style(color.lightened(0.15),MINT,9,2,10))
	b.add_theme_stylebox_override("pressed",_style(color.darkened(0.12),MINT,9,2,10))
	b.add_theme_stylebox_override("focus",_style(color.lightened(0.12),GOLD,9,3,10))
	return b

func _ready() -> void:
	name = "InventorGarage_Interface"
	layer = 15
	config = MODEL.DEFAULT.duplicate(true)
	var shade := ColorRect.new()
	shade.name = "WorkshopBackdrop"
	shade.color = Color(0.028,0.064,0.083,0.95)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shade.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(shade)
	var pad := MarginContainer.new()
	pad.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	pad.add_theme_constant_override("margin_left",24)
	pad.add_theme_constant_override("margin_right",24)
	pad.add_theme_constant_override("margin_top",18)
	pad.add_theme_constant_override("margin_bottom",18)
	add_child(pad)
	var columns := HBoxContainer.new()
	columns.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	columns.size_flags_vertical = Control.SIZE_EXPAND_FILL
	columns.add_theme_constant_override("separation",16)
	pad.add_child(columns)
	main_panel = PanelContainer.new()
	main_panel.name = "RoverEngineeringWorkbench"
	main_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	main_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	main_panel.add_theme_stylebox_override("panel",_style(Color("12313e"),Color("315966"),15,1,14))
	columns.add_child(main_panel)
	var left_scroll := ScrollContainer.new()
	left_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	left_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	main_panel.add_child(left_scroll)
	var left := VBoxContainer.new()
	left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left.add_theme_constant_override("separation",8)
	left_scroll.add_child(left)
	left.add_child(_title("✦  THE INVENTORS' GARAGE",15,MINT))
	left.add_child(_title("Design it. Drive it. Improve it.",25,INK))
	left.add_child(_title("Six physical choices affect the same rover. Change one at a time, run a trial, then compare evidence.",13,MUTED))
	left.add_child(HSeparator.new())
	for slot in MODEL.SLOTS:
		var line := HBoxContainer.new()
		line.add_theme_constant_override("separation",10)
		left.add_child(line)
		var lab := _title(slot.capitalize(),14,GOLD)
		lab.custom_minimum_size.x = 110
		line.add_child(lab)
		var choice := OptionButton.new()
		choice.name = slot.capitalize()+"Selector"
		choice.custom_minimum_size = Vector2(210,38)
		choice.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		choice.add_theme_color_override("font_color",INK)
		choice.add_theme_stylebox_override("normal",_style(Color("234c56"),Color("438a86"),7,1,8))
		choice.add_theme_stylebox_override("hover",_style(Color("2c5d69"),MINT,7,2,8))
		choice.add_theme_stylebox_override("focus",_style(Color("2c5d69"),GOLD,7,2,8))
		for label in MODEL.LABELS[slot]:
			choice.add_item(label)
		choice.item_selected.connect(_changed.bind(slot))
		line.add_child(choice)
		selectors[slot] = choice
	left.add_child(HSeparator.new())
	left.add_child(_title("BUILDING TIP",12,MINT))
	advice_label = _title("Change one part. Predict the result.",13,MUTED)
	left.add_child(advice_label)
	var right := PanelContainer.new()
	right.name = "ExperimentBriefing"
	right.custom_minimum_size.x = 390
	right.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right.size_flags_vertical = Control.SIZE_EXPAND_FILL
	right.add_theme_stylebox_override("panel",_style(Color("0c2632"),Color("315966"),15,1,14))
	columns.add_child(right)
	var right_outer := VBoxContainer.new()
	right_outer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right_outer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	right_outer.add_theme_constant_override("separation",10)
	right.add_child(right_outer)
	var right_scroll := ScrollContainer.new()
	right_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	right_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	right_outer.add_child(right_scroll)
	var right_v := VBoxContainer.new()
	right_v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right_v.add_theme_constant_override("separation",10)
	right_scroll.add_child(right_v)
	right_v.add_child(_title("02  /  ENGINEERING ANALYSIS",12,MINT))
	right_v.add_child(_title("Performance is a trade-off.",22,INK))
	stats_label = RichTextLabel.new()
	stats_label.name = "RoverTelemetryBeforeTrial"
	stats_label.bbcode_enabled = false
	stats_label.fit_content = true
	stats_label.scroll_active = false
	stats_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	stats_label.add_theme_font_size_override("normal_font_size",14)
	stats_label.add_theme_color_override("default_color",INK)
	right_v.add_child(stats_label)
	torque_plot = _TorqueCurveView.new()
	torque_plot.name = "TorqueCurvePreview"
	torque_plot.custom_minimum_size = Vector2(320, 92)
	torque_plot.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right_v.add_child(torque_plot)
	right_v.add_child(HSeparator.new())
	right_v.add_child(_title("YOUR HYPOTHESIS",12,GOLD))
	right_v.add_child(_title("What will happen when you run this design? Be specific.",13,MUTED))
	hypothesis = LineEdit.new()
	hypothesis.name = "ExperimentHypothesis"
	hypothesis.placeholder_text = "Example: trail tires will improve grip on the hill"
	hypothesis.max_length = 220
	hypothesis.custom_minimum_size.y = 40
	hypothesis.add_theme_stylebox_override("normal",_style(Color("091b24"),Color("3c6b75"),7,1,8))
	hypothesis.add_theme_stylebox_override("focus",_style(Color("0d2531"),GOLD,7,2,8))
	right_v.add_child(hypothesis)
	right_v.add_child(HSeparator.new())
	history = _title("No trials recorded yet. Choose a design and drive.",13,MUTED)
	right_v.add_child(history)
	var btn_box := VBoxContainer.new()
	btn_box.add_theme_constant_override("separation",8)
	right_outer.add_child(btn_box)
	var apply := _button("APPLY BUILD", Color("285965"), false, 40)
	apply.pressed.connect(_apply)
	btn_box.add_child(apply)
	focus_button = _button("▶  RUN THE PROVING GROUNDS",MINT,true,44)
	focus_button.pressed.connect(_run_trial)
	btn_box.add_child(focus_button)
	var close := _button("RETURN TO ADVENTURE  /  ESC",Color("284451"),false,40)
	close.pressed.connect(close_garage)
	btn_box.add_child(close)
	visible = false
	set_process_unhandled_input(true)
	_sync_choices()

func _sync_choices() -> void:
	for slot in MODEL.SLOTS:
		var options: Array = MODEL.OPTIONS[slot]
		var labels: Array = MODEL.LABELS[slot]
		var ob: OptionButton = selectors[slot] as OptionButton
		var allow_list: Array = _unlocked_options.get(slot, [])
		var enforce: bool = not _unlocked_options.is_empty()
		for i in range(options.size()):
			var opt: String = str(options[i])
			var base_lbl: String = str(labels[i])
			var unlocked := (not enforce) or (opt in allow_list) or (opt == str(config.get(slot, "")))
			ob.set_item_disabled(i, not unlocked)
			ob.set_item_text(i, base_lbl if unlocked else "%s  [LOCKED · %s]" % [base_lbl, CAMPAIGN.garage_unlock_hint(slot, opt)])
		ob.select(options.find(config[slot]))
	_update_stats("frame")

func _changed(index: int, slot: String) -> void:
	var opt: String = str(MODEL.OPTIONS[slot][index])
	if not _unlocked_options.is_empty():
		var allow_list: Array = _unlocked_options.get(slot, [])
		if not (opt in allow_list):
			_sync_choices()
			return
	config[slot] = opt
	_update_stats(slot)

func _update_stats(slot: String) -> void:
	if stats_label == null: return
	var s := MODEL.stats(config)
	stats_label.text = "ESTIMATED DRY MASS         %.0f kg\nMOTOR FORCE                 %.0f game-N\nBATTERY CAPACITY         %.0f units\nWHEEL GRIP                   %.2f model factor\nWHEEL RADIUS                %.2f m\nSUSPENSION STIFFNESS  %.0f\nGEAR SPEED CEILING      %.0f km/h" % [s["mass_kg"],s["engine_force"],s["battery_units"],s["tire_grip"],s["wheel_radius_m"],s["suspension_stiffness"],float(s["speed_cap_mps"])*3.6]
	if torque_plot != null:
		torque_plot.set("force_n", float(s["engine_force"]))
		torque_plot.set("cap_kmh", float(s["speed_cap_mps"]) * 3.6)
		torque_plot.queue_redraw()
	advice_label.text = MODEL.DESCRIPTIONS[slot]+"\n\n"+MODEL.tradeoff(config)

func open_garage(current: Dictionary, previous: Dictionary = {}, unlocked_options: Dictionary = {}) -> void:
	config = MODEL.clean(current)
	_unlocked_options = unlocked_options.duplicate(true)
	_sync_choices()
	if not previous.is_empty():
		history.text = "LAST TRIAL  /  %.1f s  •  PEAK %.1f km/h  •  CHARGE %.0f%%\nCompare the same course after changing one part." % [float(previous.get("time_s",0)),float(previous.get("peak_speed_kmh",0)),float(previous.get("charge_percent",0))]
	else:
		history.text = "No trials yet. Every run can teach you something."
	active = true
	visible = true
	focus_button.grab_focus()

func close_garage() -> void:
	active = false
	visible = false
	garage_closed.emit()

func _apply() -> void:
	build_applied.emit(config.duplicate(true))
	history.text = "Design applied. The actual rover mass and wheel settings have changed."

func _run_trial() -> void:
	var expected: String = hypothesis.text.strip_edges()
	trial_requested.emit(config.duplicate(true),expected)
	close_garage()

func _unhandled_input(event: InputEvent) -> void:
	if not active: return
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_ESCAPE or event.keycode == KEY_G:
			close_garage()
			get_viewport().set_input_as_handled()
	elif event is InputEventJoypadButton and event.pressed and event.button_index == JOY_BUTTON_B:
		close_garage()
		get_viewport().set_input_as_handled()

class _TorqueCurveView:
	extends Control
	var force_n: float = 365.0
	var cap_kmh: float = 86.4

	func _draw() -> void:
		var w := size.x
		var h := size.y
		if w < 40.0 or h < 30.0:
			return
		draw_rect(Rect2(Vector2.ZERO, size), Color("081a24"), true)
		draw_rect(Rect2(Vector2.ZERO, size), Color("2b525c"), false, 1.0)
		var pad_l := 12.0
		var pad_r := 12.0
		var pad_t := 22.0
		var pad_b := 18.0
		var gw := maxf(10.0, w - pad_l - pad_r)
		var gh := maxf(10.0, h - pad_t - pad_b)
		var base_y := pad_t + gh
		var max_kmh := 130.0
		var max_f := 920.0
		var ref_p0 := Vector2(pad_l, base_y - (365.0 / max_f) * gh)
		var ref_mid := Vector2(pad_l + (86.4 * 0.30 / max_kmh) * gw, ref_p0.y)
		var ref_p1 := Vector2(pad_l + (86.4 / max_kmh) * gw, base_y)
		draw_dashed_line(ref_p0, ref_mid, Color("567b82"), 1.5, 4.0)
		draw_dashed_line(ref_mid, ref_p1, Color("567b82"), 1.5, 4.0)
		var act_p0 := Vector2(pad_l, base_y - clampf(force_n / max_f, 0.0, 1.0) * gh)
		var act_mid := Vector2(pad_l + clampf((cap_kmh * 0.30) / max_kmh, 0.02, 0.95) * gw, act_p0.y)
		var act_p1 := Vector2(pad_l + clampf(cap_kmh / max_kmh, 0.05, 1.0) * gw, base_y)
		draw_line(Vector2(pad_l, pad_t), Vector2(pad_l, base_y), Color("3c6b75"), 1.0)
		draw_line(Vector2(pad_l, base_y), Vector2(pad_l + gw, base_y), Color("3c6b75"), 1.0)
		draw_line(act_p0, act_mid, Color("83e8c7"), 2.5)
		draw_line(act_mid, act_p1, Color("83e8c7"), 2.5)
		draw_circle(act_p0, 3.5, Color("f1c88e"))
		draw_circle(act_p1, 3.5, Color("83e8c7"))
		var font := ThemeDB.fallback_font
		if font != null:
			draw_string(font, Vector2(pad_l, 14.0), "MODEL FORCE vs SPEED (TREND, NOT CERTIFIED)", HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color("a5c6cd"))
			draw_string(font, Vector2(pad_l, h - 4.0), "0 km/h", HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color("82a6ad"))
			draw_string(font, Vector2(w - 64.0, h - 4.0), "%.0f km/h" % cap_kmh, HORIZONTAL_ALIGNMENT_RIGHT, 54, 10, Color("83e8c7"))
