## V68 TANKFOLLOW (tankfollow_v68, 10 Dec 2026; thread "Fix AI tanks stalling on ridge roads"). Fiction: a video game.
## The game's AI drivers (fps/v58/crew_v58.gd: an order list from CrewV58.go_to, a path per order from the desert nav, _steer's keys) left
## Scorpions stalled on the ridgefix_v68 roads while Warthogs passed. Cloud diag 10 Dec (drive_up_rf + per-tank log):
##   P1: the order point at 110 m sits on a cell the Wraith-class grid keeps closed (3 such points on the P1 road). _think plans to the nearest open
##       cell; the path ends there, 4.8 m from its end, 8.1 m from the raw order point. _objective pops an order inside arrive_m + 2 = 8 m of the raw
##       point, so it never popped; _think only replans when the goal moves or the path is empty, so the crew held forever.
##   P2: the first waypoint (10 m off) sits inside the hull's turning circle (speed 3-5 m/s, yaw ~0.43 rad/s: radius ~9.5 m); full lock plus the
##       0.25-0.5 throttle floor keeps it orbiting at 7-11 m, never inside the 4 m reach, for all 900 s.
## Fix (all here, three hooks in crew_v58.gd):
##   settle(): path done + an order left + the hull within arrive_m + 2 + settle_extra_m of where that order lands on its grid => the order counts as
##             reached and the next one is planned.
##   pivot():  a pivot_ids hull with a yaw_rate mover brakes and turns on the spot while its waypoint is more than pivot_ang off the nose and inside
##             pivot_k turning radii; released under release_ang or after pivot_max_s (then pivot_cool_s). The stuck/reverse timer does not run then.
##   watch():  a waypoint the hull has not closed on by orbit_gain_m in orbit_s is skipped; on the last one the path is dropped so _think replans.
## OFF (flag false in data/v68/tankfollow.json, env REACH_TANKFOLLOW_V68=off) = every call hands back what it got: V68 unchanged.
extends RefCounted

const PATH := "res://data/v68/tankfollow.json"
static var _d: Dictionary = {}
static var _loaded := false
static var _flag := -1
static var stats := {"settled": 0, "pivots": 0, "pivot_timeouts": 0, "skipped": 0, "replans": 0}


static func _load() -> void:
	if _loaded:
		return
	_loaded = true
	var f := FileAccess.open(PATH, FileAccess.READ)
	if f == null:
		return
	var j = JSON.parse_string(f.get_as_text())
	if j is Dictionary:
		_d = j


static func on() -> bool:
	if _flag < 0:
		var env := OS.get_environment("REACH_TANKFOLLOW_V68").strip_edges().to_lower()
		if env == "on" or env == "1" or env == "true":
			_flag = 1
		elif env == "off" or env == "0" or env == "false":
			_flag = 0
		else:
			_load()
			_flag = 1 if bool((_d.get("flags", {}) as Dictionary).get("tankfollow_v68", false)) else 0
	return _flag == 1


static func val(k: String, dflt):
	_load()
	return _d.get(k, dflt)


static func _d2(a: Vector3, b: Vector3) -> float:
	return Vector2(a.x - b.x, a.z - b.z).length()


## crew_v58._think, first line. The order the crew is on counts as reached when its path is done and the hull sits where that order lands on the grid.
static func settle(m, c: Dictionary) -> void:
	if not on():
		return
	var orders: Array = c.get("orders", [])
	if orders.is_empty():
		return
	var path: PackedVector3Array = c.path
	if not path.is_empty() and int(c.path_i) < path.size():
		return
	var v: Node3D = c.veh
	var o0: Vector3 = orders[0]
	var land := o0
	var d = m.d
	if d != null and d.nav != null and d.nav.built:
		var dcls: String = load("res://fps/v66/desert/hooks.gd").vehicle_class(d.nav, String(c.vid))
		land = d.nav.nearest_free(o0) if dcls == "" else d.nav.nearest_free_cls(o0, dcls)
	var ring: float = float(m.cv("arrive_m", 6.0)) + 2.0 + float(val("settle_extra_m", 2.0))
	if _d2(v.global_position, land) < ring:
		orders.pop_front()
		c["orders_done"] = int(c.get("orders_done", 0)) + 1
		c.path = PackedVector3Array()   # _think plans the next order this tick
		c.goal = Vector3.INF
		stats.settled += 1


static func _pivots(c: Dictionary, v) -> bool:
	var row = v.get("row")
	if not (row is Dictionary) or not (row as Dictionary).has("yaw_rate"):
		return false
	var k := String(c.get("vid", "")).to_lower()
	for p in val("pivot_ids", []):
		if k.begins_with(String(p)):
			return true
	return false


## crew_v58._steer, after the throttle is set: true = brake and turn on the spot this tick (the caller zeroes the throttle and skips the stuck timer).
static func pivot(m, c: Dictionary, v, ang: float, dist: float, speed: float, dt: float) -> bool:
	if not on() or not _pivots(c, v):
		return false
	var now: float = m.d.clock
	var piv: bool = bool(c.get("tf_piv", false))
	if now < float(c.get("tf_cool", -1.0)):
		return false
	var a := absf(ang)
	if piv:
		c["tf_piv_t"] = float(c.get("tf_piv_t", 0.0)) + dt
		if a < float(val("release_ang_rad", 0.35)):
			c["tf_piv"] = false
			return false
		if float(c["tf_piv_t"]) > float(val("pivot_max_s", 5.0)):
			c["tf_piv"] = false
			c["tf_cool"] = now + float(val("pivot_cool_s", 2.0))
			stats.pivot_timeouts += 1
			return false
		return true
	if a <= float(val("pivot_ang_rad", 1.0)):
		return false
	var yr: float = float((v.get("row") as Dictionary).get("yaw_rate", 0.6)) * lerpf(0.55, 1.0, clampf(speed / 8.0, 0.0, 1.0))
	var r_turn: float = maxf(speed, 1.0) / maxf(0.05, yr)
	if dist > float(val("pivot_k", 2.2)) * r_turn + float(val("pivot_pad_m", 2.0)):
		return false
	c["tf_piv"] = true
	c["tf_piv_t"] = 0.0
	stats.pivots += 1
	return true


## crew_v58._steer, after the reached waypoints are skipped: a waypoint not closed on in orbit_s is passed (the last one: the path is dropped, _think replans).
static func watch(c: Dictionary, path: PackedVector3Array, i: int, v, dt: float) -> int:
	if not on() or path.is_empty():
		return i
	var dist := _d2(path[i], v.global_position)
	if int(c.get("tf_i", -1)) != i or c.get("tf_path") != path.size():
		c["tf_i"] = i
		c["tf_path"] = path.size()
		c["tf_best"] = dist
		c["tf_t"] = 0.0
		return i
	if dist < float(c["tf_best"]) - float(val("orbit_gain_m", 1.0)):
		c["tf_best"] = dist
		c["tf_t"] = 0.0
		return i
	c["tf_t"] = float(c["tf_t"]) + dt
	if float(c["tf_t"]) < float(val("orbit_s", 10.0)):
		return i
	c["tf_t"] = 0.0
	c["tf_i"] = -1
	if i < path.size() - 1:
		stats.skipped += 1
		return i + 1
	stats.replans += 1
	c.path = PackedVector3Array()
	c.goal = Vector3.INF
	return i
