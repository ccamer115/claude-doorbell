## V67S4b DESERTRIM (lane RIM, Claude1, 5 Dec 2026): the one reader of data/v67/desertrim.json (architecture R7) and the file resolver for the desert
## ground. desertrim_v67 on: every desert data file that exists in data/v67/desertrim/ (the Rim v4 bake: height, far ground, splats, ground colour,
## preview, props, cover plan, walk grids) is read from there instead of data/v66/desert/ (sim/v66/desert/loader.gd asks path()). OFF = V67S3.
## Env REACH_DESERTRIM_V67=on|off wins over the file. override (gauges only) wins over both. Node free, headless. Fiction: a video game.
extends RefCounted

const PATH := "res://data/v67/desertrim.json"
const DIR := "res://data/v67/desertrim/"

static var _d: Dictionary = {}
static var _loaded := false
static var _on := -1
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
	if override.has("desertrim_v67"):
		return bool(override["desertrim_v67"])
	if _on >= 0:
		return _on == 1
	var env := OS.get_environment("REACH_DESERTRIM_V67").strip_edges().to_lower()
	var v: bool
	if env == "on" or env == "1" or env == "true":
		v = true
	elif env == "off" or env == "0" or env == "false":
		v = false
	else:
		_load()
		v = bool((_d.get("flags", {}) as Dictionary).get("desertrim_v67", false))
	_on = 1 if v else 0
	return v


## where the desert loader reads `file` (a name under data/v66/desert/): the Rim's copy when the switch is on and it has one, else dir + file
static func path(dir: String, file: String) -> String:
	if on() and ridgefix_on() and FileAccess.file_exists(RF_DIR + file):
		return RF_DIR + file
	if on() and FileAccess.file_exists(DIR + file):
		return DIR + file
	return dir + file


## RIDGEFIX_V68 (Costa 10 Dec 2026): ridge paths on the Spire side, old flat facets smoothed, 800 m fighter strip near Anvil. Needs desertrim_v67 on.
## Files in data/v68/ridgefix/ win over data/v67/desertrim/. Env REACH_RIDGEFIX_V68=on|off; default OFF. override key "ridgefix_v68" for gauges.
const RF_DIR := "res://data/v68/ridgefix/"
static var _rf := -1


static func ridgefix_on() -> bool:
	if override.has("ridgefix_v68"):
		return bool(override["ridgefix_v68"])
	if _rf < 0:
		var env := OS.get_environment("REACH_RIDGEFIX_V68").strip_edges().to_lower()
		_rf = 1 if (env == "on" or env == "1" or env == "true") else 0
	return _rf == 1


static func value(key: String, fallback = null):
	_load()
	return (_d.get("values", {}) as Dictionary).get(key, fallback)


## a Rim-on override for another lane's value (e.g. section "crashobj", key "target_xz"); has(...) false when the Rim is off
static func has_override(section: String, key: String) -> bool:
	if not on():
		return false
	var s = value(section, {})
	return s is Dictionary and (s as Dictionary).has(key)


static func override_value(section: String, key: String):
	return (value(section, {}) as Dictionary).get(key)


## OLDMODEL put-back: force_v67 = V67S3's ground; reset = file and env again
static func force_v67() -> void:
	override["desertrim_v67"] = false


static func reset() -> void:
	override.clear()
	_on = -1
	_loaded = false
	_d = {}
