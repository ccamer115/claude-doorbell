extends RefCounted
## V68 HOVERTRIM (hovertrim_v68, MOTH_V68e, 10 Dec 2026; fiction: a video game). See data/v68/hovertrim.json.
## One hook in fps/v66/enginedmg/engines.gd: `ta = HoverTrim.residual(c, s, tw, ta)` right after `var ta := F.torque(c, s, tw)`.
## OFF = the torque as it was. ON = minus the torque the same craft makes with every engine whole.
const DATA := "res://data/v68/hovertrim.json"
const F := preload("res://fps/v67/flightdmg/flightdmg.gd")
static var _data = null
static var stats := {"calls": 0, "trimmed": 0, "largest": 0.0}


static func on() -> bool:
	var e := OS.get_environment("REACH_HOVERTRIM_V68").to_lower()
	if e == "on":
		return true
	if e == "off":
		return false
	if _data == null:
		_data = {}
		if FileAccess.file_exists(DATA):
			var d = JSON.parse_string(FileAccess.get_file_as_string(DATA))
			if d is Dictionary:
				_data = d
	return bool(((_data as Dictionary).get("flags", {}) as Dictionary).get("hovertrim_v68", false))


## The torque (same frame and units as F.torque) of this craft with all its engines whole.
static func healthy(c, s: Dictionary, tw: float) -> Vector3:
	var com: Vector3 = s.get("com", Vector3.ZERO)
	var ax: Vector3 = F.nozzle_axis(c)
	var t := Vector3.ZERO
	for e in s.engines:
		t += ((e.pos as Vector3) - com).cross(ax * (tw * float(e.share)))
	return t


static func residual(c, s: Dictionary, tw: float, ta: Vector3) -> Vector3:
	if not on() or OS.get_environment("REACH_HOVERTRIM_CONTROL") == "notrim":
		return ta
	var h := healthy(c, s, tw)
	stats.calls = int(stats.calls) + 1
	if h.length() > 0.0001:
		stats.trimmed = int(stats.trimmed) + 1
		stats.largest = maxf(float(stats.largest), h.length())
	return ta - h
