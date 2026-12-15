extends RefCounted
# Portable, player-controlled offline blueprint notes. No network, executable code, or account data.
const SCHEMA := "wonderforge.expansion.blueprint-note.v1"
const MAX_INPUT_CHARS := 4096

static func export_code(first: String, second: String, setting: int, note: String = "") -> String:
	if first == second or not first.begins_with("almanac.part.") or not second.begins_with("almanac.part."):
		return ""
	if setting < 0 or setting > 100 or note.length() > 160: return ""
	var row := {"schema":SCHEMA,"first":first,"second":second,"setting":setting,"note":note}
	var raw := JSON.stringify(row).to_utf8_buffer()
	return "WF-ALMANAC-1:" + Marshalls.raw_to_base64(raw)

static func parse_code(code: String, known_parts: Dictionary) -> Dictionary:
	if not code.begins_with("WF-ALMANAC-1:") or code.length() > MAX_INPUT_CHARS:
		return {"valid":false}
	var body: String = code.trim_prefix("WF-ALMANAC-1:")
	if body.is_empty() or body.length() % 4 != 0: return {"valid":false}
	for ch in body:
		if not (ch in "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/="):
			return {"valid":false}
	var raw: PackedByteArray = Marshalls.base64_to_raw(body)
	if raw.is_empty() or raw.size() > 1024: return {"valid":false}
	var value: Variant = JSON.parse_string(raw.get_string_from_utf8())
	if not (value is Dictionary) or value.get("schema", "") != SCHEMA:
		return {"valid":false}
	var first: Variant = value.get("first")
	var second: Variant = value.get("second")
	var setting: Variant = value.get("setting")
	var note: Variant = value.get("note", "")
	if not (first is String and second is String and first != second): return {"valid":false}
	if not known_parts.has(first) or not known_parts.has(second): return {"valid":false}
	var setting_valid: bool = (setting is int) or (setting is float and is_finite(setting) and setting == floor(setting))
	if not (setting_valid and int(setting) >= 0 and int(setting) <= 100): return {"valid":false}
	if not (note is String and note.length() <= 160): return {"valid":false}
	return {"valid":true,"first":first,"second":second,"setting":int(setting),"note":note}
