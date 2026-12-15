extends RefCounted
# Deterministic puzzle laboratory; NOT a Godot physics measurement or real design certificate.
# The model uses approved equipment families + a documented control calibration window.
const MAX_TRIALS_PER_SESSION := 500
const CATALOG := preload("res://expansions/impossible_almanac/godot/almanac_catalog.gd")

static func evaluate(profile: Dictionary, first: String, second: String, setting: float) -> Dictionary:
	if not is_finite(setting) or setting < 0.0 or setting > 100.0:
		return {"valid":false,"reason":"Control setting must be between 0 and 100."}
	if first == second or first.is_empty() or second.is_empty():
		return {"valid":false,"reason":"Choose two different physical instruments."}
	var kit_a: Array = profile.get("primary_kit", [])
	var kit_b: Array = profile.get("alternative_kit", [])
	if kit_a.size() != 2 or kit_b.size() != 2:
		return {"valid":false,"reason":"No calibration profile available."}
	var main_match: bool = kit_a.has(first) and kit_a.has(second)
	var alternate_match: bool = kit_b.has(first) and kit_b.has(second)
	var appropriate: bool = main_match or alternate_match
	var partial: bool = kit_a.has(first) or kit_a.has(second) or kit_b.has(first) or kit_b.has(second)
	var optimal: float = float(profile.get("optimal_setting", 50))
	var deviation: float = absf(setting - optimal)
	# Clearly fictional, deterministic gameplay scaling. NEVER label as true physics.
	var ratio: float = (0.70 if appropriate else (1.35 if partial else 1.75)) + deviation * 0.009
	var target: float = float(profile.get("target", 0.0))
	if target <= 0.0 or not is_finite(target):
		return {"valid":false,"reason":"Bad laboratory target."}
	var comparison: String = str(profile.get("comparison", ""))
	var value: float = 0.0
	if comparison == "lte":
		value = target * ratio
	elif comparison == "gte":
		value = target / ratio
	else:
		return {"valid":false,"reason":"Unknown test comparison."}
	if str(profile.get("unit", "")) == "%":
		value = minf(100.0, value)
	value = snappedf(maxf(0.0, value), 0.001)
	var meets_threshold: bool = value <= target if comparison == "lte" else value >= target
	var passed: bool = appropriate and deviation <= float(profile.get("acceptable_deviation", 24)) and meets_threshold
	return {
		"valid":true,"passed":passed,"value":value,"metric":str(profile.get("metric","")),
		"unit":str(profile.get("unit","")),"target":target,"comparison":comparison,
		"kit":"alternative" if alternate_match else ("primary" if main_match else "unmatched"),
		"calibration_error":deviation,"setting":setting,
		"explanation":"GAME-MODEL TEST, NOT REAL PHYSICS. %s equipment; setting offset %.0f points. %s" % [
			("compatible" if appropriate else "incompatible"),deviation,
			("Within the laboratory calibration window." if passed else "Try another kit or adjust one control.")]
	}

static func profile_index() -> Dictionary:
	var source: Dictionary = CATALOG.read_table("experiment_profiles")
	var output: Dictionary = {}
	for row in source.get("profiles", []):
		if row is Dictionary and str(row.get("quest_id", "")).begins_with("almanac.quest."):
			output[str(row["quest_id"])] = row.duplicate(true)
	return output
