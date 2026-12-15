extends CanvasLayer
class_name GenesisDialogueModal

signal choice_selected(action_id: String)
signal dialogue_closed

const BG := Color(0.035, 0.085, 0.125, 0.96)
const BORDER := Color("5f9a97")
const MINT := Color("83e8c7")
const GOLD := Color("f0c77e")
const INK := Color("f1f8f4")
const MUTED := Color("bcd5d3")

var active: bool = false
var _root_shade: Control
var _card: PanelContainer
var _speaker_label: Label
var _title_label: Label
var _body_label: RichTextLabel
var _choices_box: VBoxContainer
var _close_btn: Button
var _action_ids: Array[String] = []
var _buttons: Array[Button] = []

func _style(bg: Color, border: Color, roundness: int = 12, bw: int = 1, pad: int = 14) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = border
	s.set_border_width_all(bw)
	s.set_corner_radius_all(roundness)
	s.set_content_margin_all(pad)
	return s

func _ready() -> void:
	layer = 19
	name = "NPCDialogueModal"
	_root_shade = ColorRect.new()
	_root_shade.name = "DialogueShade"
	(_root_shade as ColorRect).color = Color(0.02, 0.05, 0.08, 0.65)
	_root_shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root_shade.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_root_shade)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root_shade.add_child(center)

	_card = PanelContainer.new()
	_card.name = "DialogueCard"
	_card.custom_minimum_size = Vector2(680, 390)
	_card.add_theme_stylebox_override("panel", _style(BG, BORDER, 16, 2, 22))
	center.add_child(_card)

	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 10)
	_card.add_child(col)

	_speaker_label = Label.new()
	_speaker_label.add_theme_font_size_override("font_size", 12)
	_speaker_label.add_theme_color_override("font_color", MINT)
	col.add_child(_speaker_label)

	_title_label = Label.new()
	_title_label.add_theme_font_size_override("font_size", 22)
	_title_label.add_theme_color_override("font_color", INK)
	_title_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	col.add_child(_title_label)

	_body_label = RichTextLabel.new()
	_body_label.bbcode_enabled = false
	_body_label.fit_content = false
	_body_label.custom_minimum_size = Vector2(620, 145)
	_body_label.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_body_label.add_theme_font_size_override("normal_font_size", 15)
	_body_label.add_theme_color_override("default_color", MUTED)
	col.add_child(_body_label)

	_choices_box = VBoxContainer.new()
	_choices_box.add_theme_constant_override("separation", 8)
	col.add_child(_choices_box)

	_close_btn = Button.new()
	_close_btn.text = "CONTINUE EXPLORING  /  ESC"
	_close_btn.custom_minimum_size = Vector2(260, 40)
	_close_btn.add_theme_font_size_override("font_size", 14)
	_close_btn.add_theme_color_override("font_color", INK)
	_close_btn.add_theme_color_override("font_focus_color", INK)
	_close_btn.add_theme_stylebox_override("normal", _style(Color("22404d"), Color("4a747b"), 9, 1, 10))
	_close_btn.add_theme_stylebox_override("hover", _style(Color("2e5363"), MINT, 9, 2, 10))
	_close_btn.add_theme_stylebox_override("focus", _style(Color("2e5363"), GOLD, 9, 3, 10))
	_close_btn.pressed.connect(close_dialogue)
	col.add_child(_close_btn)

	_root_shade.visible = false
	set_process_unhandled_input(true)

func open_dialogue(speaker: String, title: String, body: String, choices: Array[Dictionary]) -> void:
	_speaker_label.text = speaker.to_upper()
	_title_label.text = title
	_body_label.text = body
	for child in _choices_box.get_children():
		_choices_box.remove_child(child)
		child.queue_free()
	_action_ids.clear()
	_buttons.clear()

	for i in range(choices.size()):
		var c: Dictionary = choices[i]
		var action_id: String = str(c.get("id", "close"))
		var label_str: String = "[%d]  %s" % [i + 1, str(c.get("label", "Continue"))]
		var highlight: bool = bool(c.get("highlight", false))
		var btn := Button.new()
		btn.text = label_str
		btn.custom_minimum_size = Vector2(620, 40)
		btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
		btn.add_theme_font_size_override("font_size", 14)
		var fg := Color("102f3c") if highlight else INK
		var bg := MINT if highlight else Color("173441")
		btn.add_theme_color_override("font_color", fg)
		btn.add_theme_color_override("font_focus_color", fg)
		btn.add_theme_color_override("font_hover_color", fg)
		btn.add_theme_color_override("font_pressed_color", fg)
		btn.add_theme_stylebox_override("normal", _style(bg, BORDER, 9, 1, 10))
		btn.add_theme_stylebox_override("hover", _style(bg.lightened(0.12), GOLD, 9, 2, 10))
		btn.add_theme_stylebox_override("focus", _style(bg.lightened(0.12), GOLD, 9, 3, 10))
		btn.pressed.connect(_on_choice_pressed.bind(action_id))
		_choices_box.add_child(btn)
		_action_ids.append(action_id)
		_buttons.append(btn)

	active = true
	_root_shade.visible = true
	if not _buttons.is_empty():
		_buttons[0].grab_focus()
	else:
		_close_btn.grab_focus()

func _on_choice_pressed(action_id: String) -> void:
	choice_selected.emit(action_id)

func close_dialogue() -> void:
	if not active:
		return
	active = false
	_root_shade.visible = false
	dialogue_closed.emit()

func _unhandled_input(event: InputEvent) -> void:
	if not active:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_ESCAPE:
			close_dialogue()
			get_viewport().set_input_as_handled()
		elif event.keycode >= KEY_1 and event.keycode <= KEY_4:
			var idx: int = int(event.keycode) - int(KEY_1)
			if idx < _action_ids.size():
				_on_choice_pressed(_action_ids[idx])
				get_viewport().set_input_as_handled()
	elif event is InputEventJoypadButton and event.pressed and event.button_index == JOY_BUTTON_B:
		close_dialogue()
		get_viewport().set_input_as_handled()
