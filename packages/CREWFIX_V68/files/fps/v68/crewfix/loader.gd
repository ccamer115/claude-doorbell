## V68 CREWFIX: the one reader of data/v68/crewfix.json. Env REACH_KILLCREDIT_V68 / REACH_RIDERFIRE_V68 / REACH_TANKGUNNER_V68 = on|off win; default OFF without the file.
## override[name] (gauges only) wins over both. Flags are read once and cached. Fiction: a video game.
extends RefCounted

const PATH := "res://data/v68/crewfix.json"
static var _d: Dictionary = {}
static var _loaded := false
static var _cache: Dictionary = {}
static var override: Dictionary = {}


static func _load() -> void:
	if _loaded:
		return
	_loaded = true
	var f := FileAccess.open(PATH, FileAccess.READ)
	if f == null:
		return
	var d = JSON.parse_string(f.get_as_text())
	if d is Dictionary:
		_d = d


static func flag(name: String) -> bool:
	if override.has(name):
		return bool(override[name])
	if _cache.has(name):
		return bool(_cache[name])
	var env := OS.get_environment("REACH_" + name.to_upper()).to_lower()
	var v := false
	if env in ["on", "1", "true"]:
		v = true
	elif env in ["off", "0", "false"]:
		v = false
	else:
		_load()
		v = bool((_d.get("flags", {}) as Dictionary).get(name, false))
	_cache[name] = v
	return v


static func value(key: String, fallback = null):
	if override.has(key):
		return override[key]
	_load()
	return (_d.get("values", {}) as Dictionary).get(key, fallback)


## the red control in use (REACH_CREWFIX_CONTROL), "" in play
static func control() -> String:
	if override.has("control"):
		return String(override["control"])
	return OS.get_environment("REACH_CREWFIX_CONTROL").to_lower()


## gauges: forget cached flags after changing env or override
static func reset() -> void:
	_cache.clear()
