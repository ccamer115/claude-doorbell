## V68 NOHANDOVER (banshee_nohandover_v68 / jets_nohandover_v68; Claude1 14:14Z ruling, 14:19Z PR #3 review; Claude2 7 Dec). Fiction: a video game.
## The bug: controller.gd's takeoff (the Banshee's boarding hover-up, or Space from parked) handed the craft to FLIGHT by itself at the takeoff height, at
## 0 m/s; with jetstall_v66 (no speed floor) a jet then stalls where it hovers. With a switch on, the jet gets DROPMODE's HOVER/FLIGHT pair: parked and
## unoccupied it keeps FLIGHT (the old jet exactly), the takeoff ends in HOVER (after_takeoff) and it stays there until the player presses Z. In HOVER it
## flies the hover aircraft's scheme (bfheli; flightctl_v67 = the 4 Dec HOVER ruling); jetstall applies in FLIGHT only. Data: data/v68/nohandover.json.
extends RefCounted

const PATH := "res://data/v68/nohandover.json"

static var _doc: Dictionary = {}
static var _loaded := false
static var _cache: Dictionary = {}
static var forced: Dictionary = {}   ## OLDMODEL put-back / gauges only


static func _read() -> Dictionary:
	if not _loaded:
		_loaded = true
		var f := FileAccess.open(PATH, FileAccess.READ)
		if f != null:
			var d = JSON.parse_string(f.get_as_text())
			if d is Dictionary:
				_doc = d
	return _doc


## env REACH_<NAME>=on|off wins, else the file, default OFF.
static func flag(name: String) -> bool:
	if forced.has(name):
		return bool(forced[name])
	if _cache.has(name):
		return bool(_cache[name])
	var env := OS.get_environment("REACH_" + name.to_upper()).to_lower()
	var v: bool = true if env == "on" else (false if env == "off" else bool((_read().get("flags", {}) as Dictionary).get(name, false)))
	_cache[name] = v
	return v


static func force_v66() -> void:
	forced["banshee_nohandover_v68"] = false
	forced["jets_nohandover_v68"] = false


static func reset() -> void:
	forced.clear()
	_cache.clear()


## This craft id gets HOVER/FLIGHT from this lane (and has a profile).
static func on_for(id: String) -> bool:
	if not (_read().get("craft", {}) as Dictionary).has(id):
		return false
	if (_read().get("banshees", []) as Array).has(id):
		return flag("banshee_nohandover_v68")
	return (_read().get("jets", []) as Array).has(id) and flag("jets_nohandover_v68")


## The craft's row: {"hover_top", "hover_boost", "heli", "hover"}.
static func row(id: String) -> Dictionary:
	var r = (_read().get("craft", {}) as Dictionary).get(id, {})
	return r if r is Dictionary else {}


## DROPMODE's {"hover": ..., "flight": ...} for this craft; the FLIGHT side is the craft's own numbers (dropmode.attach then copies its tuning as is).
static func dropmode_craft(id: String) -> Dictionary:
	var r := row(id)
	return {"hover": r.get("hover", {}), "flight": {"top_ms": 1.0, "boost_ms": 1.0, "accel_ms2": 1.0, "slide_s": 1.0, "response_s": 1.0}, "own_flight": true}


## The bfheli tick's air row for this craft: the table's row with this lane's hover numbers laid over it.
static func air_row(c, r: Dictionary) -> Dictionary:
	if c == null or not on_for(String(c.actor_id)):
		return r
	var o := r.duplicate()
	var mine := row(String(c.actor_id))
	for k in ["hover_top", "hover_boost", "heli"]:
		if mine.has(k):
			o[k] = mine[k]
	return o


## This craft in DROPMODE's FLIGHT mode (jetstall applies to it then).
static func flies_jet(c) -> bool:
	var dm = c.get("dropmode_v65")
	return dm != null and bool(dm.get("nh_v68")) and String(dm.get("mode")) == "flight"


## The hover tick's scheme (bfheli) counts this craft as a hover aircraft.
static func hover_scheme(c) -> bool:
	var dm = c.get("dropmode_v65")
	return dm != null and bool(dm.get("nh_v68"))


static var handovers := 0   ## gauge counter: takeoffs that ended in HOVER here
static var boardings := 0   ## gauge counter: jets boarded standing still that started in HOVER (v2)


## V68 NOHANDOVER v2 (PC review 6236849366 item 3, Claude2 8 Dec). A parked jet with fewer than 4 contacts is turned to state "flight" by the
## controller's parked rule (controller.gd: flight_state parked and contact_count < 4) while nobody is aboard, so its takeoff (and after_takeoff)
## never runs: the PC's space_banshee was boarded already in FLIGHT at 0.4 m/s, 1 m over the sand, and stalled nose-down into it. A pilot who boards
## a jet of this lane that is in state "flight" but standing still (under 2 m/s) gets HOVER, the same as at the end of a takeoff (Z for FLIGHT).
## A jet boarded while really flying (2 m/s or more) keeps FLIGHT. Called by dropmode.pre_tick on the boarding tick only.
static func on_board(c) -> void:
	var dm = c.get("dropmode_v65")
	if dm == null or not bool(dm.get("nh_v68")) or not bool(c.occupied):
		return
	if String(c.flight_state) != "flight" or String(dm.get("mode")) != "flight" or float(c.plane_speed) >= 2.0 or (c.velocity as Vector3).length() >= 2.0:
		return
	c.throttle = 0.0
	c.plane_speed = 0.0
	dm.set_mode(c, "hover", "boarded standing still: Z for FLIGHT")
	boardings += 1


## controller.gd, the moment the takeoff reaches its height (it has just set flight_state = "flight"): a pilot's jet goes to HOVER instead.
static func after_takeoff(c) -> void:
	var dm = c.get("dropmode_v65")
	if dm == null or not bool(dm.get("nh_v68")) or not bool(c.occupied):
		return
	c.throttle = 0.0
	c.plane_speed = 0.0
	dm.set_mode(c, "hover", "takeoff done: Z for FLIGHT")
	handovers += 1
