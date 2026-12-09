## V68 ROTORSPOOL (rotorspool_v68): the one reader of data/v68/rotorspool.json. Env REACH_ROTORSPOOL_V68=on|off wins; default OFF.
## override[name] (gauges only) wins over both. The flag is read once and cached (the hook runs per dead engine per tick). Fiction: a video game.
extends RefCounted

const PATH := "res://data/v68/rotorspool.json"
static var _d: Dictionary = {}
static var _loaded := false
static var _flag_cached := -1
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


static func on() -> bool:
	if override.has("rotorspool_v68"):
		return bool(override["rotorspool_v68"])
	if _flag_cached >= 0:
		return _flag_cached == 1
	var env := OS.get_environment("REACH_ROTORSPOOL_V68").to_lower()
	var v := false
	if env in ["on", "1", "true"]:
		v = true
	elif env in ["off", "0", "false"]:
		v = false
	else:
		_load()
		v = bool((_d.get("flags", {}) as Dictionary).get("rotorspool_v68", false))
	_flag_cached = 1 if v else 0
	return v


static func value(key: String, fallback = null):
	if override.has(key):
		return override[key]
	_load()
	return (_d.get("values", {}) as Dictionary).get(key, fallback)


## the red control in use (REACH_ROTORSPOOL_CONTROL), "" in play
static func control() -> String:
	if override.has("control"):
		return String(override["control"])
	return OS.get_environment("REACH_ROTORSPOOL_CONTROL").to_lower()
