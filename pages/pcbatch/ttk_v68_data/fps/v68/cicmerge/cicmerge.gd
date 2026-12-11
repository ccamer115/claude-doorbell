## CICMERGE (Claude2 L0, 10 Dec 2026; Claude1 02:18Z option A): the survival Cicada drawn by its area-aware merged file. Fiction: a video game.
## Data: data/v68/cicmerge.json. Called once by fps/v67/survival/ship_pilot.gd prepare(): glb(path) hands back the merged file when cicmerge_v68 is on
## and the path is the expected source; anything else: path as is. Needs no other switch.
## The crash "phantom" row, crash.json and hulldmg are not touched. Put back: the switch false, REACH_CICMERGE_V68=off, or force_v66().
extends RefCounted

const DATA := "res://data/v68/cicmerge.json"
static var _doc = null
static var _forced := false


static func data() -> Dictionary:
	if _doc == null:
		var d = JSON.parse_string(FileAccess.get_file_as_string(DATA)) if FileAccess.file_exists(DATA) else null
		_doc = d if d is Dictionary else {}
	return _doc


static func flag(name: String) -> bool:
	if _forced:
		return false
	var env := OS.get_environment("REACH_" + name.to_upper()).strip_edges().to_lower()
	if env == "on":
		return true
	if env == "off":
		return false
	return bool((data().get("flags", {}) as Dictionary).get(name, false))


static func force_v66() -> void:
	_forced = true


static func reset() -> void:
	_forced = false
	_doc = null


static func value(k: String, d: Variant = null) -> Variant:
	return (data().get("values", {}) as Dictionary).get(k, d)


static func glb(path: String) -> String:
	if not flag("cicmerge_v68") or path != String(value("from", "")):
		return path
	var p := String(value("path", ""))
	return p if ResourceLoader.exists(p) else path
