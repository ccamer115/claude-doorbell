## V68 WRECKREST (wreckrest_v68). Fiction: a video game. A crashed aircraft hull comes to rest ON the ground, where it was parked.
## Found 10 Dec 2026 (PC Leech look: the downed Leech hung over the sand): two faults in the V66 crash manager's "disabled while parked" path.
##   hold(c, s) + stand(c): the dead-stick tick gives the parked craft glide speed (29-96 m/s) until its touchdown is judged, and the hull it turns
##   into keeps that speed, so it slides 50-250 m. Both are zeroed here: it blows up and stays where it stood (Costa 27 Nov).
##   tick(m, e, dt): a hull rests on the four parking pads of its collision; a craft that parks hovering leaves its wreck hanging. Once the hull is at
##   rest it sinks until its real hull meets the ground (the smaller of the drawn gap and the hull-collision gap, plus a little dig-in).
## The one reader of data/v68/wreckrest.json. Env REACH_WRECKREST_V68=on|off wins. OFF = V68 exactly (both hooks return at once).
extends RefCounted

const PATH := "res://data/v68/wreckrest.json"
static var _d: Dictionary = {}
static var _loaded := false
static var _flag_cached := -1
static var counters := {"stood": 0, "held": 0, "settled": 0, "drop_max": 0.0, "looked": 0}
static var control := ""   ## gauge reds only: "slide" (the speed is kept), "nodrop" (the hull is left on its pads)


static func _load() -> void:
	if _loaded:
		return
	_loaded = true
	if FileAccess.file_exists(PATH):
		var j = JSON.parse_string(FileAccess.get_file_as_string(PATH))
		if j is Dictionary:
			_d = j


static func on() -> bool:
	if _flag_cached >= 0:
		return _flag_cached == 1
	_load()
	var v: bool = bool((_d.get("flags", {}) as Dictionary).get("wreckrest_v68", false))
	var env := OS.get_environment("REACH_WRECKREST_V68").to_lower()
	if env in ["on", "1", "true"]:
		v = true
	elif env in ["off", "0", "false"]:
		v = false
	_flag_cached = 1 if v else 0
	return v


static func cfg(k: String, d):
	_load()
	return (_d.get("values", {}) as Dictionary).get(k, d)


## Crash manager, on_touchdown, the "disabled while parked" branch, just before the craft becomes its crashed hull.
static func stand(c) -> void:
	if not on() or control == "slide" or not bool(cfg("stand_still", true)):
		return
	c.velocity = Vector3.ZERO
	counters.stood = int(counters.stood) + 1


## Dead-stick tick, once this tick's speed is worked out: a craft disabled while parked gets no glide speed; it only settles onto the ground it stands on.
static func hold(c, s: Dictionary) -> void:
	if not on() or control == "slide" or not bool(cfg("stand_still", true)) or not bool(s.get("ds_grounded", false)):
		return
	c.velocity = Vector3(0.0, minf(float(c.velocity.y), -1.0), 0.0)
	s.ds_v = 0.0
	counters.held = int(counters.held) + 1


## Crash manager, _tick_wrecks, for a hull that is at rest (not rolling, falling or playing a baked clip).
static func tick(m, e: Dictionary, dt: float) -> void:
	if e.has("wr_left"):
		var left: float = float(e.wr_left)
		if left <= 0.0:
			return
		var w = e.node
		var dy: float = minf(left, float(cfg("drop_mps", 7.0)) * dt)
		(w as Node3D).global_position.y -= dy
		e.centre = (e.centre as Vector3) - Vector3(0.0, dy, 0.0)
		e.base_y = float(e.base_y) - dy
		e.wr_left = left - dy
		return
	e.wr_left = 0.0
	if not on() or control == "nodrop":
		return
	if m.game == null or m.game.get("desert_v66") != true:   # only where the ground is the terrain's own height
		return
	counters.looked = int(counters.looked) + 1
	var gap: float = minf(drawn_gap(m, e.node), hull_gap(m, e.node))
	if gap > float(cfg("min_gap_m", 0.3)) and gap < float(cfg("max_gap_m", 12.0)):
		e.wr_left = gap + float(cfg("dig_m", 0.35))
		counters.settled = int(counters.settled) + 1
		counters.drop_max = maxf(float(counters.drop_max), gap)


## The lowest drawn part over the ground under it (each visible mesh's box corners; a slanted box reads low, never high).
static func drawn_gap(m, w) -> float:
	var lo := INF
	for mi in (w as Node).find_children("*", "MeshInstance3D", true, false):
		var mm := mi as MeshInstance3D
		if mm.mesh == null or not mm.is_visible_in_tree():
			continue
		var ab: AABB = mm.mesh.get_aabb()
		var xf: Transform3D = mm.global_transform
		for i in 8:
			var p: Vector3 = xf * ab.get_endpoint(i)
			lo = minf(lo, p.y - float(m._ground_h(p)))
	return lo


## The lowest real hull collision point over the ground under it. Parking pads (flat boxes at the very bottom, up to 0.5 m tall) are left out.
static func hull_gap(m, w) -> float:
	var lo := INF
	var xf: Transform3D = (w as Node3D).global_transform
	for part in m._pieces(w):
		var cs := part as CollisionShape3D
		if cs == null or cs.shape == null:
			continue
		if cs.shape is BoxShape3D and (cs.shape as BoxShape3D).size.y <= 0.5:
			continue
		for lp in m._shape_points(cs.shape):
			var p: Vector3 = xf * (cs.transform * lp)
			lo = minf(lo, p.y - float(m._ground_h(p)))
	return lo
