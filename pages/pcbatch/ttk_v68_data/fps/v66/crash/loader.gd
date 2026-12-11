## V66 lane CRASH (S-2026-11-27-CRASH): the one reader of data/v66/crash.json. Everything here is fiction (a video game).
## flag(name): env REACH_<NAME>=off|on (upper case), else the file's flag, default OFF when the file or the flag is missing.
## Every switch needs airdmg_v66 (the craft hit-point pool): with it off, nothing in fps/v66/crash runs and the game is V65.
extends RefCounted

const PATH := "res://data/v66/crash.json"

static var _doc: Dictionary = {}
static var _loaded := false
static var _cache: Dictionary = {}
## Gauge controls only: values laid over the file's (never set in the game).
static var override: Dictionary = {}


static func _read() -> Dictionary:
	if not _loaded:
		_loaded = true
		var f := FileAccess.open(PATH, FileAccess.READ)
		if f != null:
			var d = JSON.parse_string(f.get_as_text())
			if d is Dictionary:
				_doc = d
	return _doc


static func reset() -> void:
	_cache.clear()


static func flag(name: String) -> bool:
	if override.has(name):
		return bool(override[name])
	if _cache.has(name):
		return bool(_cache[name])
	var v: bool
	var env := OS.get_environment("REACH_" + name.to_upper()).to_lower()
	if env == "off":
		v = false
	elif env == "on":
		v = true
	else:
		v = bool((_read().get("flags", {}) as Dictionary).get(name, false))
	if name != "airdmg_v66" and not flag("airdmg_v66"):
		v = false
	_cache[name] = v
	return v


static func value(key: String, d: Variant = null) -> Variant:
	if override.has(key):
		return override[key]
	return (_read().get("values", {}) as Dictionary).get(key, d)


## A sub-table value: sub("deadstick", "glide_frac", 0.45). Overrides as "deadstick.glide_frac".
static func sub(table: String, key: String, d: Variant = null) -> Variant:
	if override.has(table + "." + key):
		return override[table + "." + key]
	return (value(table, {}) as Dictionary).get(key, d)


static func craft_row(actor_id: String) -> Dictionary:
	var t: Dictionary = value("craft", {})
	var id := actor_id
	if not t.has(id) and id.contains("banshee"):
		id = "banshee"
	return t.get(id, t.get("_default", {}))


static func class_row(actor_id: String) -> Dictionary:
	return (value("classes", {}) as Dictionary).get(String(craft_row(actor_id).get("class", "medium")), {})
