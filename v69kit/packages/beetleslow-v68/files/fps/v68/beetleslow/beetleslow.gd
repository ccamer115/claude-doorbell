extends RefCounted
## V68 BEETLESLOW (Costa 10 Dec 2026, playing V68): the Titan Beetle's guns slower and softer. Scales fps/v67/beetleguns rows (data/v68/beetleslow.json) and
## turns its bolts into real stepped bolts (beetleguns._bolt_slow). Switch beetleslow_v68 (env REACH_BEETLESLOW_V68=on|off wins). OFF: on() false, nothing changes.
## Gauge controls (env REACH_BEETLESLOW_CONTROL, never set in play): noscale (bolts stepped but no speed/damage/beam scale), nostep (scaled, but hits picked at fire time
## and landed on that body on arrival: the old homing landing). Fiction: a video game.

const PATH := "res://data/v68/beetleslow.json"

static var _on := -1
static var _doc: Dictionary = {}
static var _cache: Dictionary = {}
static var _ctl := "?"
## gauge sensors: bolt steps, contacts and fire-to-contact seconds per gun
static var stats := {"steps": 0, "main_contacts": 0, "sec_contacts": 0, "main_flight_min": INF, "main_flight_max": 0.0, "sec_flight_min": INF, "sec_flight_max": 0.0, "expired": 0}


static func on() -> bool:
	if _on < 0:
		var env := OS.get_environment("REACH_BEETLESLOW_V68").strip_edges().to_lower()
		if env in ["on", "1", "true"]:
			_on = 1
		elif env in ["off", "0", "false"]:
			_on = 0
		else:
			_on = 1 if bool((doc().get("flags", {}) as Dictionary).get("beetleslow_v68", false)) else 0
	return _on == 1


static func control() -> String:
	if _ctl == "?":
		_ctl = OS.get_environment("REACH_BEETLESLOW_CONTROL").strip_edges().to_lower()
	return _ctl


static func reset() -> void:
	_on = -1
	_ctl = "?"
	_cache.clear()


static func doc() -> Dictionary:
	if _doc.is_empty():
		var f := FileAccess.open(PATH, FileAccess.READ)
		var d = JSON.parse_string(f.get_as_text()) if f != null else null
		_doc = d if d is Dictionary else {"flags": {}, "values": {}}
	return _doc


static func step_s() -> float:
	return clampf(float((doc().get("values", {}) as Dictionary).get("step_s", 0.05)), 0.01, 0.25)


## beetleguns.val(key) row, scaled (cached: val is read every tick).
static func scaled(key: String, row: Dictionary) -> Dictionary:
	if control() == "noscale":
		return row
	if _cache.has(key):
		return _cache[key]
	var out := row.duplicate(true)
	var sc = (doc().get("values", {}) as Dictionary).get(key, {})
	if sc is Dictionary:
		for k in sc:
			if out.has(k):
				out[k] = float(out[k]) * float(sc[k])
	_cache[key] = out
	return out


static func note_contact(kind: String, flight: float) -> void:
	if not stats.has(kind + "_contacts"):
		return
	stats[kind + "_contacts"] = int(stats[kind + "_contacts"]) + 1
	stats[kind + "_flight_min"] = minf(float(stats[kind + "_flight_min"]), flight)
	stats[kind + "_flight_max"] = maxf(float(stats[kind + "_flight_max"]), flight)
