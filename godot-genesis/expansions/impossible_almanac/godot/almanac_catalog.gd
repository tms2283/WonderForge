extends RefCounted
# Isolated Godot 4.7.2 adapter candidate. NOT mounted in main game by this pack.
# Install pack under res://expansions/impossible_almanac/ first.

const DATA_ROOT := "res://expansions/impossible_almanac/data/"
const MAX_JSON_BYTES := 256 * 1024
const APPROVED_TABLES := [
	"quests", "npcs", "parts", "secrets", "regions",
	"ambient_encounters", "system_features", "experiment_profiles",
	"replay_challenges", "honors"
]

static func read_table(table_name: String) -> Dictionary:
	if not APPROVED_TABLES.has(table_name): return {}
	var file := FileAccess.open(DATA_ROOT + table_name + ".json", FileAccess.READ)
	if file == null: return {}
	if file.get_length() <= 0 or file.get_length() > MAX_JSON_BYTES:
		file.close()
		return {}
	var raw := file.get_as_text()
	file.close()
	var parsed: Variant = JSON.parse_string(raw)
	if not (parsed is Dictionary): return {}
	if not str(parsed.get("schema", "")).begins_with("wonderforge.expansion."): return {}
	return parsed

static func quest_index() -> Dictionary:
	var doc := read_table("quests")
	var entries: Variant = doc.get("quests", [])
	if not (entries is Array): return {}
	var found: Dictionary = {}
	for row in entries:
		if not (row is Dictionary): return {}
		var id_value: Variant = row.get("id", "")
		if not (id_value is String) or not str(id_value).begins_with("almanac.quest."):
			return {}
		if found.has(id_value): return {}
		found[id_value] = row.duplicate(true)
	return found
