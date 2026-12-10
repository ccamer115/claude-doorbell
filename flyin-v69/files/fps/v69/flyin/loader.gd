## V69 FLYIN (flyin_v69): the one reader of data/v69/flyin.json (architecture R7). Env REACH_<NAME>=on|off wins; default OFF.
## override[name] (gauges only) wins over both. Fiction: a video game.
extends RefCounted

const PATH := "res://data/v69/flyin.json"
static var _d: Dictionary = {}
static var _loaded := false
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
	var env := OS.get_environment("REACH_" + name.to_upper()).to_lower()
	if env == "on" or env == "1" or env == "true":
		return true
	if env == "off" or env == "0" or env == "false":
		return false
	_load()
	return bool((_d.get("flags", {}) as Dictionary).get(name, false))


static func value(key: String, fallback = null):
	if override.has(key):
		return override[key]
	_load()
	return (_d.get("values", {}) as Dictionary).get(key, fallback)


static func vec3(key: String, fallback: Vector3) -> Vector3:
	var a = value(key, null)
	if a is Array and (a as Array).size() >= 3:
		return Vector3(float(a[0]), float(a[1]), float(a[2]))
	return fallback


## the red control in use (REACH_FLYIN_CONTROL), "" in play
static func control() -> String:
	if override.has("control"):
		return String(override["control"])
	return OS.get_environment("REACH_FLYIN_CONTROL").to_lower()


## OLDMODEL put-back (L0, Claude1 rule 2 Dec 03:43Z): force_v66 = V66 exactly (both switches off); reset = file and env again.
static func force_v66() -> void:
	override["dropin_v67"] = false
	override["basedrop_v67"] = false
	override["dropstall_v67"] = false   # S4b DROPSTALL: off = the V67S4 drop


static func reset() -> void:
	override.erase("dropin_v67")
	override.erase("basedrop_v67")
	_loaded = false
	_d = {}
