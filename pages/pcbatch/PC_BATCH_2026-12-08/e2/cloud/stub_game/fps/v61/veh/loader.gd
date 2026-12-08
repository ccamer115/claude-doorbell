## V61 lane VEH (S-2026-11-17-V61): the one reader of data/v61/veh.json (ARCHITECTURE R7). Everything here is fiction (a video game).
## flag(name): env REACH_<NAME>=off|on (upper case), else the flag in the data file, default OFF when the file or the flag is missing. All off = V60.
##   turretbody_v61    a turret seat's body turns with the turret (fps/v61/veh/turretbody.gd; P60-5)
##   treadseat_v61     the Scorpion's tread passenger seats (fps/v61/veh/treadseat.gd; P60-6)
##   reversesteer_v61  a hover tank reversing steers like a car (fps/v58/vehicle_v58.gd _hover_tick; P60-10)
##   climb_v61         a tank's climb reach is a share of its own height (fps/v58/vehicle_v58.gd _vd_setup; P60-11)
##   shellspeed_v61    the Scorpion shell's muzzle speed (data/v61/veh.json values.shell; P60-8)
##   wraithaoe_v61     the Wraith shell's size and blast (P60-9)
##   pdhits_v61        the PD chair's shots meet and hurt the wave craft (fps/systems/combat.gd; P60-4)
## value(key, default): a number, a bool, a table from "values".
extends RefCounted

const PATH := "res://data/v61/veh.json"
static var _doc: Dictionary = {}
static var _loaded := false
static var _cache: Dictionary = {}


static func _read() -> Dictionary:
	if not _loaded:
		_loaded = true
		var f := FileAccess.open(PATH, FileAccess.READ)
		if f != null:
			var d = JSON.parse_string(f.get_as_text())
			if d is Dictionary:
				_doc = d
	return _doc


static func flag(name: String) -> bool:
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
	_cache[name] = v
	return v


static func value(key: String, d: Variant) -> Variant:
	var vals: Dictionary = _read().get("values", {})
	return vals.get(key, d)


static func num(key: String, d: float) -> float:
	return float(value(key, d))


## Gauge controls only: forget the cache so a gauge can flip a switch with the environment between arms.
static func reset() -> void:
	_cache.clear()
	_loaded = false
	_doc = {}
