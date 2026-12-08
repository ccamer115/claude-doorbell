## V68 FORTTURRET switch reader (fortturret_v68; job CTR01-FORT, Claude2 8 Dec 2026). The one reader of data/v68/fortturret.json.
## flag: fortturret_v68 (data default false); env REACH_FORTTURRET_V68=on|off wins. Needs the survival run (surv.gd attaches it) and the Anvil layout
## (the fortress hex's wall ring is where the two turrets stand).
## OLDMODEL put-back row (tests/operational/test_old_model.gd PUTBACK): force_v66 = the switch off whatever file/env say; reset = read file and env again.
## Gauge controls, env REACH_FORTTURRET_CONTROL (never set in play): nofire (the turrets aim but never shoot: FORTTURRET fire row must FAIL),
##   count3 (a third turret on v17: the count row must FAIL), shift (both turrets 6 m off their spots: the position row must FAIL),
##   center (Astra's vertex-centred spot, offset 0: the placement gauge must FAIL on clipping), nodamage (rounds land, nothing is hurt: the damage row must FAIL),
##   quiet (silent below 30% hp, the old partial-disable rule: the damage row must FAIL), noaitarget (no turret in the Amalgam enemy list: the AI-target row must FAIL),
##   onecredit (every kill to the first turret, the v1 rule: the kill-credit row must FAIL).
## Fiction: a video game.
extends RefCounted

const PATH := "res://data/v68/fortturret.json"
const HULLS := "res://data/v68/fortturret_hulls.json"

static var _on := -1
static var _doc: Dictionary = {}
static var _hulls: Dictionary = {}
static var _ctl := "?"


static func doc() -> Dictionary:
	if _doc.is_empty():
		var f := FileAccess.open(PATH, FileAccess.READ)
		var d = JSON.parse_string(f.get_as_text()) if f != null else null
		_doc = d if d is Dictionary else {"flags": {}, "values": {}}
	return _doc


static func hulls() -> Dictionary:
	if _hulls.is_empty():
		var f := FileAccess.open(HULLS, FileAccess.READ)
		var d = JSON.parse_string(f.get_as_text()) if f != null else null
		_hulls = d if d is Dictionary else {}
	return _hulls


static func flag() -> bool:
	if _on < 0:
		var env := OS.get_environment("REACH_FORTTURRET_V68").strip_edges().to_lower()
		if env in ["on", "1", "true"]:
			_on = 1
		elif env in ["off", "0", "false"]:
			_on = 0
		else:
			_on = 1 if bool((doc().get("flags", {}) as Dictionary).get("fortturret_v68", false)) else 0
	return _on == 1


static func val(key: String, dflt = null):
	return (doc().get("values", {}) as Dictionary).get(key, dflt)


static func force_v66() -> void:
	_on = 0


static func reset() -> void:
	_on = -1
	_doc = {}
	_hulls = {}
	_ctl = "?"


static func control() -> String:
	if _ctl == "?":
		_ctl = OS.get_environment("REACH_FORTTURRET_CONTROL").strip_edges().to_lower()
	return _ctl
