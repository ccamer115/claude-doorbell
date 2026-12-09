## V68 CORNERSOCKET (cornersocket_v68, data/v68/cornersocket.json; CS-1 approved by Costa 8 Dec 17:40Z, picks Q1-B / Q2-A / Q3-A). Claude2. Fiction: a video game.
## THE one reader of data/v68/cornersocket.json. Default OFF; env REACH_CORNERSOCKET_V68=on|off wins.
## Gauge controls, env REACH_CORNERSOCKET_CONTROL (never set in play):
##   nocut       the corner set stays (no hide): the fortress turret clips the kit -> CS-FORT must FAIL
##   offset      the fortress turrets keep CTR01_FORT_b's 2.75 m outward spot with the switch on -> CS-FORT must FAIL
##   wrongsocket the fortress's first turret on v1 instead of v0 -> CS-FORT must FAIL
##   nocollar    no collar deck -> CS-WALK's walk-round must FAIL
##   nosnap      the ghost stands at the raw aim point (no socket) -> CS-BUILD must FAIL
##   gatebuild   gate corners are sockets again and take a turret (CS1 ADD10) -> CS-GATES must FAIL
##   noopening   socket stamps do not spare the gate openings (CS1 ADD10; was widecolumn) -> CS-GATENAV must FAIL
##   nodeckfloor no deck sheet is baked (CS1 ADD8) -> CS-DECKFLOOR must FAIL
##   nodecklink  the sheet is baked without its step link (CS1 ADD8): the way down walks the walk-ups -> CS-DECKFLOOR must FAIL (jumps 0)
##   nodeckslack the sheet keeps no 5 cm brush allowance (CS1 ADD8): the 0.60-0.70 m deck mouths refuse a 0.30 m body -> CS-DECKFLOOR must FAIL
##   deckblocked the soldier grid closes the collar deck too (ADD1/ADD2's stamp; CS1 ADD3) -> CS-DECKNAV's deck paths must FAIL
##   nonav       no nav obstacles for turrets / collars (CS1 ADD1) -> CS-NAV's path round the collar must FAIL
## OLDMODEL put-back: force_v66 (off), reset.
extends RefCounted

const PATH := "res://data/v68/cornersocket.json"

static var _on := -1
static var _doc: Dictionary = {}
static var _ctl := "?"


static func doc() -> Dictionary:
	if _doc.is_empty():
		var f := FileAccess.open(PATH, FileAccess.READ)
		var d = JSON.parse_string(f.get_as_text()) if f != null else null
		_doc = d if d is Dictionary else {"flags": {}, "values": {}}
	return _doc


static func flag() -> bool:
	if _on < 0:
		var env := OS.get_environment("REACH_CORNERSOCKET_V68").strip_edges().to_lower()
		if env in ["on", "1", "true"]:
			_on = 1
		elif env in ["off", "0", "false"]:
			_on = 0
		else:
			_on = 1 if bool((doc().get("flags", {}) as Dictionary).get("cornersocket_v68", false)) else 0
	return _on == 1


## on = the switch AND the Anvil layout (the sockets are its ring corners)
static func on() -> bool:
	return flag() and bool(load("res://fps/v66/desert/anvil_layout.gd").on())


static func val(key: String, dflt = null):
	return (doc().get("values", {}) as Dictionary).get(key, dflt)


static func force_v66() -> void:
	_on = 0


static func reset() -> void:
	_on = -1
	_doc = {}
	_ctl = "?"


static func control() -> String:
	if _ctl == "?":
		_ctl = OS.get_environment("REACH_CORNERSOCKET_CONTROL").strip_edges().to_lower()
	return _ctl
