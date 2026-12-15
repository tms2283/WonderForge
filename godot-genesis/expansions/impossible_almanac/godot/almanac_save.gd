extends RefCounted
# Private, independent expansion sidecar: never modifies Genesis's v1 save.
const SCHEMA := "wonderforge.expansion.quest-progress.v2"
const MAX_BYTES := 192 * 1024
const TARGET := "user://impossible_almanac_progress_v2.json"
const SERVICE := preload("res://expansions/impossible_almanac/godot/almanac_quest_service.gd")
const CATALOG := preload("res://expansions/impossible_almanac/godot/almanac_catalog.gd")

static func _valid(payload: Variant) -> bool:
	if not (payload is Dictionary) or payload.get("schema", "") != SCHEMA: return false
	var checker = SERVICE.new()
	checker.quests = CATALOG.quest_index()
	var valid: bool = checker.import_state(payload)
	checker.free()
	return valid

static func _read(path: String) -> Dictionary:
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null: return {}
	var length: int = file.get_length()
	if length <= 0 or length > MAX_BYTES:
		file.close()
		return {}
	var raw: String = file.get_as_text()
	file.close()
	var parsed: Variant = JSON.parse_string(raw)
	if not _valid(parsed): return {}
	return parsed

static func read_best(path: String = TARGET) -> Dictionary:
	var current: Dictionary = _read(path)
	if not current.is_empty(): return {"ok":true,"source":"primary","data":current}
	var backup: Dictionary = _read(path + ".bak")
	if not backup.is_empty(): return {"ok":true,"source":"backup","data":backup}
	return {"ok":false,"reason":"no valid candidate"}

static func write_atomic(payload: Dictionary, path: String = TARGET) -> bool:
	if not _valid(payload): return false
	var text_value: String = JSON.stringify(payload,"  ")
	if text_value.to_utf8_buffer().size() > MAX_BYTES: return false
	var tmp: String = path + ".tmp"
	var file := FileAccess.open(tmp,FileAccess.WRITE)
	if file == null: return false
	file.store_string(text_value)
	file.flush()
	var err: Error = file.get_error()
	file.close()
	if err != OK or _read(tmp).is_empty():
		DirAccess.remove_absolute(ProjectSettings.globalize_path(tmp))
		return false
	var previous: Dictionary = _read(path)
	if not previous.is_empty():
		if DirAccess.copy_absolute(ProjectSettings.globalize_path(path),ProjectSettings.globalize_path(path + ".bak")) != OK:
			DirAccess.remove_absolute(ProjectSettings.globalize_path(tmp))
			return false
	if DirAccess.rename_absolute(ProjectSettings.globalize_path(tmp),ProjectSettings.globalize_path(path)) != OK:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(tmp))
		return false
	return true
