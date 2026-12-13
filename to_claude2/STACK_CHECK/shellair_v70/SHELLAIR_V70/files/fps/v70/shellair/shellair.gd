## SHELLAIR (shellair_v70, 13 Dec 2026): tank shells, rockets and missiles hurt aircraft. Fiction: a video game. See data/v70/shellair.json.
## craft(col): a craft in a player shell's burst is paid too (the four burst loops asked only VehDmg.is_vehicle). x(c, cls): the craft's shell multiplier.
## Switch shellair_v70 (data flag, ON); env REACH_SHELLAIR_V70=on|off wins, read on every call. Red: REACH_SHELLAIR_CONTROL=nocraft | nox.
extends RefCounted

const PATH := "res://data/v70/shellair.json"
const AirDmg := preload("res://fps/v66/crash/airdmg.gd")
static var _d = null
static var stats := {"craft_bursts": 0, "x_applied": 0}


static func _read() -> Dictionary:
	if _d == null:
		var t := FileAccess.get_file_as_string(PATH)
		var v = JSON.parse_string(t) if t != "" else null
		_d = v if v is Dictionary else {}
	return _d


static func on() -> bool:
	var env := OS.get_environment("REACH_SHELLAIR_V70").strip_edges().to_lower()
	if env in ["on", "1", "true"]:
		return true
	if env in ["off", "0", "false"]:
		return false
	return bool((_read().get("flags", {}) as Dictionary).get("shellair_v70", false))


static func control() -> String:
	return OS.get_environment("REACH_SHELLAIR_CONTROL").strip_edges().to_lower()


## The burst loops: true = this collider is a live craft the shell should pay (off: false, the old gate).
static func craft(col) -> bool:
	if not on() or control() == "nocraft" or not AirDmg.on() or not AirDmg.is_craft(col):
		return false
	stats.craft_bursts = int(stats.craft_bursts) + 1
	return true


## A shell's damage multiplier on craft c (off, red 'nox' or not a craft: 1.0).
static func x(c) -> float:
	if not on() or control() == "nox" or not AirDmg.is_craft(c):
		return 1.0
	var vals: Dictionary = _read().get("values", {})
	var by_actor: Dictionary = vals.get("craft_heavy_x_by_actor", {})
	var k: float
	if by_actor.has(AirDmg.aid(c)):
		k = float(by_actor[AirDmg.aid(c)])
	else:
		k = float((vals.get("craft_heavy_x", {}) as Dictionary).get(AirDmg.size_class(c), 1.0))
	stats.x_applied = int(stats.x_applied) + 1
	return k


## VehDmg.splash's craft loop: only a shell (src.shell, set by an AI tank crew's splash gun) is multiplied.
static func splash_x(c, src: Dictionary) -> float:
	return x(c) if bool(src.get("shell", false)) else 1.0
