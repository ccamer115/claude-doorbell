## V68 CRASHFIX (cloud thread 10 Dec 2026): a disabled parked craft skids off (crash / ground-contact path). Fiction: a video game.
## Switch dspark_v68 in data/v68/crashfix.json (OFF = the tree before); env REACH_DSPARK_V68=on|off wins.
##
## 1 dspark_v68 (disabled parked craft skids off). Cause: deadstick.tick's first tick seeds ds_v = max(speed, plane_speed); with the path model on,
##   _path_motion lifts it to 0.8 x the glide speed (Bombard: 71 m/s) and sets the velocity before the ground test. A craft that counts as grounded then
##   blows up where it stands (mgr.on_touchdown "grounded"), but _to_wreck starts the hull's roll with c.velocity (that 71 m/s, capped to 55) and it
##   slides ~190 m crushing what is in the way (_tick_roll -> _crush). A craft that does NOT count as grounded (dsground_v68 asks the gear rays; a
##   pool-parked or pad craft reads 0 supports) is judged as a touchdown at 0.19 of top speed and skids ("73 m/s" in the amalair fixture).
##   Fix: grounded() also counts a craft at rest whose lowest gear is within ground_gap_m of the ground; parked_down() hands a grounded craft to the
##   touchdown on its first disabled tick with no speed; still() zeroes the hull's speed before the wreck is made.
## NOT crash-system bugs (found here, 10 Dec): the fly-in's "unhurt nose-in did not crash" and its "pad Drawbridge reads 0 supports" both come from
##   flyin_v69 seating the survival-cleared Drawbridge (survclear_v67: hidden, collision layers 0, PROCESS_MODE_DISABLED, parked at the pool slot
##   (2400, 2700) on uneven ground, not on the pad) without survpad.restore(). Out of the physics space no contact can happen. Restored, the same
##   nose-in is a V58 HIT at 79 m/s (hull 51 %, crawl); with gscrape_v68 on as well it is a fatal touchdown (the crash system), as ruled.
extends RefCounted

const PATH := "res://data/v68/crashfix.json"

static var _data = null
static var _flags := {}
static var control := ""   ## gauge red controls only ("" in the game)
static var stats := {"grounded_extra": 0, "parked_down": 0, "still": 0}
static var last := {}


static func data() -> Dictionary:
	if _data == null:
		var f := FileAccess.open(PATH, FileAccess.READ)
		var d = JSON.parse_string(f.get_as_text()) if f != null else null
		_data = d if d is Dictionary else {}
	return _data


static func flag(k: String) -> bool:
	if not _flags.has(k):
		var env := OS.get_environment("REACH_" + k.to_upper()).to_lower()
		_flags[k] = (env == "on") if env in ["on", "off"] else bool((data().get("flags", {}) as Dictionary).get(k, false))
	return bool(_flags[k])


static func ctl(k: String) -> bool:
	return control != "" and k in control.split("+")


static func reset() -> void:
	_data = null
	_flags = {}


static func v(k: String, d: float) -> float:
	return float((data().get("values", {}) as Dictionary).get(k, d))


## Lowest gear point's gap to the ground below it (m); INF when no gear or no ground within 30 m.
static func gear_gap(c) -> float:
	var g = c.get("gear")
	if not (g is Array) or (g as Array).is_empty():
		return INF
	var space: PhysicsDirectSpaceState3D = (c as Node3D).get_world_3d().direct_space_state
	var ex: Array[RID] = load("res://fps/v66/pelmode/pelmode.gd").gear_ex(c)
	var best := INF
	for p in g:
		var a: Vector3 = (c as Node3D).to_global(p)
		var q := PhysicsRayQueryParameters3D.create(a + Vector3.UP * 0.15, a + Vector3.DOWN * 30.0, 1 | 4, ex)
		var h := space.intersect_ray(q)
		if not h.is_empty():
			best = minf(best, a.y - float(h.position.y))
	return best


static func _at_rest(c) -> bool:
	return (c.velocity as Vector3).length() < v("rest_mps", 1.0) and float(c.get("plane_speed") if c.get("plane_speed") != null else 0.0) < v("rest_mps", 1.0) + 0.5


# ---- 1 dspark_v68 --------------------------------------------------------------------------------------------------------------------------------------------
## deadstick.tick's ds_grounded: old = the tree's answer.
static func grounded(c, old: bool) -> bool:
	if old or not flag("dspark_v68") or ctl("noground"):
		return old
	if _at_rest(c) and gear_gap(c) <= v("ground_gap_m", 1.2):
		stats.grounded_extra = int(stats.grounded_extra) + 1
		return true
	return false


## deadstick.tick after its first-tick seeding: a craft disabled on the ground is handed to the touchdown now, with no speed (true = tick done).
static func parked_down(c, s: Dictionary) -> bool:
	if not flag("dspark_v68") or ctl("noparked") or not bool(s.get("ds_grounded", false)) or s.has("cf68_down"):
		return false
	s.cf68_down = true
	s.ds_v = 0.0
	s.ds_s = 0.0
	c.velocity = Vector3.ZERO
	c.plane_speed = 0.0
	var M = load("res://fps/v66/crash/mgr.gd")
	var m = M.get_for(c.get_meta("cr66_game") if c.has_meta("cr66_game") else null, c)
	if m == null:
		return false
	stats.parked_down = int(stats.parked_down) + 1
	m.on_touchdown(c, {"outcome": "belly", "severity": 0.0, "sink": 0.0, "tilt": 0.0, "ground_frac": 0.0, "worst": "", "slide_mps": 0.0, "normal": Vector3.UP}, null)
	return true


## mgr.on_touchdown, grounded branch, before _to_wreck: the hull keeps no speed it never had.
static func still(c) -> void:
	if not flag("dspark_v68") or ctl("nostill"):
		return
	stats.still = int(stats.still) + 1
	c.velocity = Vector3.ZERO
	if c.get("plane_speed") != null:
		c.plane_speed = 0.0
