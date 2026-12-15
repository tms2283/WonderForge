extends CanvasLayer
class_name GenesisOrbitMentor

signal mentor_closed

# Optional local-only conversational mentor. NO shell, filesystem, network tool,
# GPIO, script or gameplay action privilege. No action-taking/model-generated
# state changes. The user must opt in to localhost Ollama per session.
const ENDPOINT := "http://127.0.0.1:11434/api/chat"
const MODEL := "qwen3:0.6b"
const LIMIT_CHARS := 250
var active: bool = false
var root_box: Control
var entry: LineEdit
var output: RichTextLabel
var local_model_toggle: CheckButton
var ask_button: Button
var current_context: String = "Exploring Founders' Valley."
var pending: bool = false
var http: HTTPRequest

func _btn_style(bg: Color, border: Color, border_w: int = 1) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = border
	s.set_border_width_all(border_w)
	s.set_corner_radius_all(9)
	s.set_content_margin_all(10)
	return s

func _label(t: String, size: int, color: Color) -> Label:
	var n := Label.new()
	n.text = t
	n.add_theme_font_size_override("font_size",size)
	n.add_theme_color_override("font_color",color)
	n.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return n

func _ready() -> void:
	layer = 20
	name = "OrbitMentor_ExplicitLocalAI"
	root_box = ColorRect.new()
	root_box.name = "MentorShade"
	(root_box as ColorRect).color = Color(0.035,0.07,0.11,0.97)
	root_box.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root_box.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(root_box)
	var area := MarginContainer.new()
	area.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	area.add_theme_constant_override("margin_left",32)
	area.add_theme_constant_override("margin_right",32)
	area.add_theme_constant_override("margin_top",24)
	area.add_theme_constant_override("margin_bottom",24)
	root_box.add_child(area)
	var layout := VBoxContainer.new()
	layout.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	layout.size_flags_vertical = Control.SIZE_EXPAND_FILL
	layout.add_theme_constant_override("separation",12)
	area.add_child(layout)
	layout.add_child(_label("✳   ORBIT  /  YOUR INVENTION COMPANION",17,Color("8ff1d8")))
	layout.add_child(_label("Ask a better question. Make a better machine.",26,Color("f6fcf5")))
	layout.add_child(_label("OFFLINE GUIDE is always available. LOCAL MODEL needs your own separately installed Ollama. ORBIT cannot run shell commands, edit game files, or make gameplay changes.",14,Color("b7d0d5")))
	output = RichTextLabel.new()
	output.name = "MentorResponse"
	output.bbcode_enabled = false
	output.size_flags_vertical = Control.SIZE_EXPAND_FILL
	output.add_theme_color_override("default_color",Color("ebf9f3"))
	output.add_theme_font_size_override("normal_font_size",17)
	output.text = "Welcome, inventor!\n\nTell me what you are trying to build. A useful experiment changes ONE variable and records what happened.\n\nExample: Why did my rover struggle on a hill?"
	layout.add_child(output)
	entry = LineEdit.new()
	entry.name = "MentorQuestion"
	entry.placeholder_text = "Ask about tires, gears, experiments, structures…"
	entry.max_length = LIMIT_CHARS
	entry.custom_minimum_size.y = 46
	entry.add_theme_stylebox_override("normal",_btn_style(Color("0d222e"),Color("437682"),1))
	entry.add_theme_stylebox_override("focus",_btn_style(Color("122c3b"),Color("f0c77e"),2))
	entry.text_submitted.connect(func(_text: String) -> void: ask())
	layout.add_child(entry)
	var controls := HBoxContainer.new()
	controls.add_theme_constant_override("separation",16)
	layout.add_child(controls)
	local_model_toggle = CheckButton.new()
	local_model_toggle.text = "USE OPTIONAL LOCAL OLLAMA (NO CLOUD)"
	local_model_toggle.button_pressed = false
	local_model_toggle.add_theme_color_override("font_color",Color("e7f6f1"))
	controls.add_child(local_model_toggle)
	ask_button = Button.new()
	ask_button.text = "ASK ORBIT"
	ask_button.custom_minimum_size = Vector2(180,46)
	ask_button.add_theme_color_override("font_color",Color("102f3c"))
	ask_button.add_theme_color_override("font_focus_color",Color("102f3c"))
	ask_button.add_theme_color_override("font_hover_color",Color("102f3c"))
	ask_button.add_theme_color_override("font_pressed_color",Color("102f3c"))
	ask_button.add_theme_stylebox_override("normal",_btn_style(Color("83e8c7"),Color("a7f3db"),1))
	ask_button.add_theme_stylebox_override("hover",_btn_style(Color("9ff3cf"),Color("ffffff"),2))
	ask_button.add_theme_stylebox_override("focus",_btn_style(Color("9ff3cf"),Color("f0c77e"),3))
	ask_button.pressed.connect(ask)
	controls.add_child(ask_button)
	var close := Button.new()
	close.text = "RETURN TO ADVENTURE  /  ESC"
	close.custom_minimum_size = Vector2(240,46)
	close.add_theme_color_override("font_color",Color("e7f6f1"))
	close.add_theme_stylebox_override("normal",_btn_style(Color("284451"),Color("537a7d"),1))
	close.add_theme_stylebox_override("hover",_btn_style(Color("345768"),Color("83e8c7"),2))
	close.add_theme_stylebox_override("focus",_btn_style(Color("345768"),Color("f0c77e"),3))
	close.pressed.connect(toggle)
	controls.add_child(close)
	layout.add_child(_label("F2 to open/close · Optional inference goes ONLY to 127.0.0.1:11434 · No model or responses sent to an Internet service.",12,Color("8ab2b6")))
	http = HTTPRequest.new()
	http.name = "OnlyLoopbackLocalOllama"
	http.timeout = 12
	http.request_completed.connect(_on_response)
	add_child(http)
	root_box.visible = false
	set_process_unhandled_input(true)

func toggle() -> void:
	active = not active
	root_box.visible = active
	if active:
		entry.grab_focus()
	else:
		mentor_closed.emit()

func set_guidance_context(summary: String) -> void:
	# Only public game facts. Never arbitrary filesystem/user data.
	current_context = summary.left(350)

func ask() -> void:
	if pending: return
	var question: String = entry.text.strip_edges().left(LIMIT_CHARS)
	if question.is_empty():
		output.text = "Ask me an engineering question first. Try: How does a lower gear help climbing?"
		return
	if not local_model_toggle.button_pressed:
		output.text = "ORBIT / OFFLINE GUIDE\n\n"+offline_answer(question)+"\n\nTo optionally try generative local inference, install Ollama and opt in above."
		return
	var instruction := "You are ORBIT in WonderForge, an experimental educational engineering adventure. Explain with short grounded steps and ask one good testable question. Context: %s. Never claim to perform real experiments, physics certification or safety screening. Do not offer to run programs, modify files or install software. Do not instruct children on mains voltage or hazardous machinery. If unsure, say so. Keep answer under 170 words." % current_context
	var payload := {
		"model":MODEL,"stream":false,
		"options":{"num_ctx":1024,"num_predict":180,"temperature":0.42},
		"messages":[{"role":"system","content":instruction},{"role":"user","content":question}],
	}
	var headers := PackedStringArray(["Content-Type: application/json"])
	var err := http.request(ENDPOINT,headers,HTTPClient.METHOD_POST,JSON.stringify(payload))
	if err != OK:
		output.text = "ORBIT / LOCAL MODEL UNAVAILABLE\n\n"+offline_answer(question)
		return
	pending = true
	ask_button.disabled = true
	output.text = "ORBIT / LOCAL MODEL THINKING…\n\nSmall models can be slow on CPU. The game does not pause or send this question online."

func offline_answer(question: String) -> String:
	var q := question.to_lower()
	var ctx_line := "\n\nLive Valley Note: %s" % current_context if not current_context.is_empty() else ""
	if "boost" in q or "overdrive" in q or "shift" in q or "fast" in q or "speed" in q:
		return "Hold [SHIFT] while driving ForgeRover for Overdrive (+32% torque & higher top speed) at 1.65x battery draw — ideal for clearing the Proving Grounds jump ramp between Gates 2 and 3. Park near the Workshop or Foundry to recharge." + ctx_line
	if "cache" in q or "resource" in q or "timber" in q or "alloy" in q or "material" in q:
		return "There are 8 glowing teal Field Supply Caches tucked around scenic overlooks (waterfall pool, lake dock, bluffs, ridges). Walk or drive right into them, or visit Guild crystal beacons, to restock Timber, Alloy, Stone, Copper, and Energy." + ctx_line
	if "gear" in q or "hill" in q or "climb" in q:
		return "Short gearing (CLIMB) trades top speed for stronger low-end wheel force on hills and rough valley terrain. Test CLIMB vs SPEED in the Garage [G] with the same tires and motor, then press [J] to compare runs." + ctx_line
	if "tire" in q or "traction" in q or "grip" in q or "slip" in q:
		return "Grip caps total longitudinal + lateral tire force before slip occurs. Compare ROAD vs MUD/TRAIL tires through the River Ford or Proving Grounds — press [F] while driving to watch real-time traction & suspension vectors." + ctx_line
	if "battery" in q or "power" in q or "motor" in q:
		return "Torque motors pull hills cleanly; Speed motors chase peak km/h; Economy saves charge for Overdrive bursts. Park near the Workshop or Foundry to top off your battery, and track remaining % in your Journal [J]." + ctx_line
	if "bridge" in q or "beam" in q or "structure" in q or "sim" in q:
		return "In Build Mode [B], aim at deck sockets (mint reticle) with [V] Snap ON, press [C] or [/] to pick Structural Beams/Braces, and span >= 3.8 m across the 4.5 m Ribbon Bridge gap. Press [P] to test live physics ([/] / [0] drive motors) or pull Maeve's Load Test lever [E]." + ctx_line
	if "orbit" in q or "planet" in q:
		return "Orbital motion balances forward tangential velocity against inward gravitational acceleration. A satellite keeps falling around a curved horizon rather than hitting the ground!" + ctx_line
	if "next" in q or "what do" in q or "to do" in q or "stuck" in q or "quest" in q or "help" in q or "where" in q:
		return "Follow the gold ◆ marker, top Wayfinder Compass, or press [M] for the Inventor's Codex. Act I: talk to Orrin, light Workshop Crystal, wire Powered Axle [P] or 3 beams, finish 1 Proving Grounds trial. Act II: Ribbon Bridge or River Ford. Act III: Millrace, Foundry Hoist, Living Grove. Act IV-V: Observatory Mirrors -> Sunken Loom Vault!" + ctx_line
	if "mill" in q or "sluice" in q or "torque" in q:
		return "Millrace rule: P = tau * omega. Flooding sluice to 100% causes cavitation losses; pairing 80% flow with an 8:32 Torque gear reduction multiplies shaft torque 4x cleanly above 180 N·m!" + ctx_line
	if "foundry" in q or "hoist" in q or "crane" in q or "piston" in q or "lever" in q or "bram" in q:
		return "Foundry Hoist rule: anchor a Stone Footing onto the Foundry Pad, connect a Battery Pack + Hydraulic Piston or Hinge + Beam boom, then press [P] to verify live lift actuation without overturning!" + ctx_line
	if "grove" in q or "solar" in q or "pond" in q or "suri" in q or "water" in q or "hysteresis" in q:
		return "Living Grove rule: golden-hour sun sits near 24° elevation, so tilting panels around 25° maximizes cos(incidence) while 60% Balanced Pump Hysteresis keeps Crop Hydration >= 80% and Pond Reserve >= 65%." + ctx_line
	if "mirror" in q or "observatory" in q or "iona" in q or "optic" in q or "almanac" in q:
		return "Observatory optics: Law of Reflection states rotating a Heliostat Mirror by theta rotates the reflected beam by 2*theta. Align all 3 mirrors toward 0° offset AND log >= 2 comparative trials in [J] to unseal the Vault!" + ctx_line
	if "vault" in q or "harmonic" in q or "resonance" in q or "pillar" in q or "loom" in q:
		return "Sunken Loom Vault harmonics correspond to integer musical ratios: Pillar 1 (3:2 fifth) = 330 Hz, Pillar 2 (1:1 fundamental) = 220 Hz, Pillar 3 (2:1 octave) = 440 Hz. Tune all 3, then calibrate the Master Core!" + ctx_line
	if "scan" in q or "scanner" in q or "blueprint" in q or "codex" in q or "relic" in q:
		return "Finish Mission 02 to unlock the Field Scanner ([V] / [F4]) for surface grip, slope, Conduit power, and nearest Relic telemetry. Press [M] anytime for the Inventor's Codex & Valley Atlas, and [H] in Build Mode for 3D Blueprint Holograms!" + ctx_line
	return "Start with one testable change: form a clear hypothesis, run a baseline test ([P] for machines or [G] for ForgeRover), change ONE variable, and compare results in [J]. Ask about gears, tires, bridge, caches, overdrive, or what to do next!" + ctx_line

func _on_response(result: int, code: int, _headers: PackedStringArray, body: PackedByteArray) -> void:
	pending = false
	ask_button.disabled = false
	if result != HTTPRequest.RESULT_SUCCESS or code != 200 or body.size()>50000:
		output.text = "ORBIT / LOCAL MODEL NOT AVAILABLE\n\n"+offline_answer(entry.text)
		return
	var parsed: Variant = JSON.parse_string(body.get_string_from_utf8())
	if not (parsed is Dictionary) or not (parsed.get("message",{}) is Dictionary):
		output.text = "ORBIT / UNREADABLE LOCAL RESPONSE\n\n"+offline_answer(entry.text)
		return
	var response: String = str(parsed["message"].get("content","")).strip_edges().left(1100)
	if response.is_empty():
		output.text = "ORBIT / EMPTY LOCAL RESPONSE\n\n"+offline_answer(entry.text)
	else:
		output.text = "ORBIT / OPTIONAL LOCAL MODEL · NOT A VERIFIED SOURCE\n\n"+response

func _unhandled_input(event: InputEvent) -> void:
	if not active: return
	if event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
		toggle()
		get_viewport().set_input_as_handled()
	elif event is InputEventJoypadButton and event.pressed and event.button_index == JOY_BUTTON_B:
		toggle()
		get_viewport().set_input_as_handled()
