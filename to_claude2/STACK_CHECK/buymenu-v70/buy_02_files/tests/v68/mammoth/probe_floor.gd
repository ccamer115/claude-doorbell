extends SceneTree
## GB3b gauge: a squad walks from the sand to the Mammoth's squad lock via the side step, on the floor map (fps/v68/mammoth/mammoth_floor.gd).
## The game's own desert nav and walk need the desert's baked grids, which this cloud project does not have, so two stand-ins here carry
## the SAME marked hook lines as APPLY.md puts in fps/v66/desert/nav_desert.gd and fps/v66/desert/deswalk.gd: SandNav (a flat 400 m sand,
## 2 m cells, NavDesert's API: find_path_cls with the start and goal snapped to the nearest open cell, add_obstacle closing the cells within
## the soldier radius) and SandWalk (deswalk's 0.4 m sub-steps and slides). The marines follow paths the way brain.gd _walk_v60 does
## (next waypoint at 0.7 m in plan, the last at 0.3 m; run 4.5 m/s, data/merge02/soldiers.json), 60 ticks a second.
## Every tick a marine is not in the air: no overlap with the walk collision (capsule r 0.3 from 0.3 m to 1.85 m above his feet; a touch
## under 1 cm, where a 0.29 m capsule is free, is counted apart as a brush and reported) and his feet
## within 0.15 m of the floor under him.
##   godot --headless --fixed-fps 60 --path . --script res://tests/v68/mammoth/probe_floor.gd -- dir=<asset dir> out=<json> [only=squad|decks|load|hooks|guards|reds]
const W = preload("res://tests/v68/mammoth/gb_world.gd")
const MG = preload("res://fps/v68/mammoth/mammoth_greybox.gd")
const MF = preload("res://fps/v68/mammoth/mammoth_floor.gd")
const RUN := 4.5
const DT := 1.0 / 60.0

var res := {"squad": [], "decks": {}, "reds": [], "fails": 0, "same": {}, "query_ms": {}}
var m
var nav: SandNav
var dir := ""
var space: PhysicsDirectSpaceState3D
var capq := PhysicsShapeQueryParameters3D.new()
## how deep a touch is: the first of these radii whose capsule is free (0.30 m touching, 0.29 free = a touch under 1 cm)
const DEPTH_R := [0.29, 0.28, 0.27, 0.25, 0.2, 0.1]
const TOUCH_M := 0.01   # a touch under 1 cm (the 0.25 m floor grid, the physics query's own tolerance) is a brush, counted apart; more is an overlap
var capd := []
var rayq := PhysicsRayQueryParameters3D.new()


## ---- stand-in for the desert's nav (fps/v66/desert/nav_desert.gd API), with APPLY.md's hook lines -------------------------
class SandNav:
	extends RefCounted
	const MFl = preload("res://fps/v68/mammoth/mammoth_floor.gd")
	var x0 := -200.0
	var z0 := -200.0
	var cell := 2.0
	var n := 200
	var closed := {}
	var obstacles := {}
	var desert_v66 := true
	var built := true
	var hooks := true   # the hooks gauge's red: the stand-ins without APPLY.md's lines
	var squadslot_y_v68 := true   # GB3c: the squad loader's flag("squadslot_y_v68") (data/v61/squad.json; ships false); its red turns it off
	const R := 0.4

	func idx(p: Vector3) -> int:
		return clampi(int(floor((p.z - z0) / cell)), 0, n - 1) * n + clampi(int(floor((p.x - x0) / cell)), 0, n - 1)

	func cpos(i: int) -> Vector3:
		return Vector3(x0 + (i % n + 0.5) * cell, 0.0, z0 + (i / n + 0.5) * cell)

	func open(i: int) -> bool:
		return not closed.has(i)

	func is_free_pos(p: Vector3) -> bool:
		var mf = MFl.free_or_null(self, p)   # MAMMOTH FLOOR (mammoth_greybox_v68): on a Mammoth its floor answers
		if mf != null: return mf
		return open(idx(p))

	func nearest_free(p: Vector3) -> Vector3:
		var mr = MFl.nearest_or_null(self, p)   # MAMMOTH FLOOR (mammoth_greybox_v68)
		if mr != null: return mr
		var i := _nearest_open(idx(p), 24)
		return p if i < 0 else cpos(i)

	func reach_from_v60(_from: Vector3, p: Vector3) -> Vector3:
		var mr = MFl.nearest_or_null(self, p)   # MAMMOTH FLOOR (mammoth_greybox_v68)
		if mr != null: return mr
		var i := _nearest_open(idx(p), 40)
		return p if i < 0 else cpos(i)

	func floor_at(p: Vector3) -> float:
		var mh = MFl.floor_or_null(self, p) if hooks else null   # MAMMOTH FLOOR (mammoth_greybox_v68): on a deck, the deck's height
		if mh != null: return mh
		return 0.0

	func _nearest_open(i: int, max_r: int) -> int:
		if open(i): return i
		var cx := i % n
		var cz := i / n
		for r in range(1, max_r + 1):
			for dz in range(-r, r + 1):
				for dx in range(-r, r + 1):
					if maxi(absi(dx), absi(dz)) != r: continue
					var x := cx + dx
					var z := cz + dz
					if x < 0 or z < 0 or x >= n or z >= n: continue
					if open(z * n + x): return z * n + x
		return -1

	func find_path(a: Vector3, b: Vector3) -> PackedVector3Array:
		return find_path_cls(a, b, "soldier")

	func find_path_cls(a: Vector3, b: Vector3, cname: String) -> PackedVector3Array:
		var mp = MFl.path_or_null(self, a, b) if cname == "soldier" else null   # MAMMOTH FLOOR (mammoth_greybox_v68)
		if mp != null: return mp
		var out := PackedVector3Array()
		var ia := _nearest_open(idx(a), 8)
		var ib := _nearest_open(idx(b), 8)
		if ia < 0 or ib < 0: return out
		var cells := PackedInt32Array([ia, ib]) if line(ia, ib) else _astar(ia, ib)
		if cells.is_empty(): return out
		cells = _pull(cells)
		for k in range(1, cells.size()):
			var p := cpos(cells[k])
			if k == cells.size() - 1 and cells[k] == idx(b): p = Vector3(b.x, 0.0, b.z)
			out.append(p)
		return out

	func line_free(a: Vector3, b: Vector3) -> bool:
		var ml = MFl.line_or_null(self, a, b) if hooks else null   # MAMMOTH FLOOR (mammoth_greybox_v68)
		if ml != null: return ml
		return line(idx(a), idx(b))

	func line(ia: int, ib: int) -> bool:
		var x := ia % n
		var z := ia / n
		var x1 := ib % n
		var z1 := ib / n
		var dx := absi(x1 - x)
		var dz := absi(z1 - z)
		var sx := 1 if x1 > x else -1
		var sz := 1 if z1 > z else -1
		var e := dx - dz
		while true:
			if not open(z * n + x): return false
			if x == x1 and z == z1: return true
			var e2 := 2 * e
			if e2 > -dz and e2 < dx:
				if not open(z * n + x + sx) or not open((z + sz) * n + x): return false
			if e2 > -dz:
				e -= dz
				x += sx
			if e2 < dx:
				e += dx
				z += sz
		return true

	func _astar(ia: int, ib: int) -> PackedInt32Array:
		var gs := {ia: 0}
		var came := {}
		var heap := []
		MFl._hpush(heap, [_hh(ia, ib), ia])
		while not heap.is_empty():
			var t: Array = MFl._hpop(heap)
			var u: int = t[1]
			if u == ib:
				var p := PackedInt32Array([ib])
				while came.has(p[-1]): p.append(came[p[-1]])
				p.reverse()
				return p
			if int(t[0]) != int(gs[u]) + _hh(u, ib): continue
			for d in 8:
				var x: int = u % n + [1, 0, -1, 0, 1, -1, -1, 1][d]
				var z: int = u / n + [0, 1, 0, -1, 1, 1, -1, -1][d]
				if x < 0 or z < 0 or x >= n or z >= n: continue
				var v := z * n + x
				if not open(v): continue
				if d >= 4 and (not open(u / n * n + x) or not open(z * n + u % n)): continue
				var ng: int = int(gs[u]) + (10 if d < 4 else 14)
				if ng < int(gs.get(v, 1 << 30)):
					gs[v] = ng
					came[v] = u
					MFl._hpush(heap, [ng + _hh(v, ib), v])
		return PackedInt32Array()

	func _hh(a: int, b: int) -> int:
		var dx := absi(a % n - b % n)
		var dz := absi(a / n - b / n)
		return 10 * maxi(dx, dz) + 4 * mini(dx, dz)

	func _pull(c: PackedInt32Array) -> PackedInt32Array:
		var out := PackedInt32Array([c[0]])
		var i := 0
		while i < c.size() - 1:
			var j := c.size() - 1
			while j > i + 1 and not line(c[i], c[j]): j -= 1
			out.append(c[j])
			i = j
		return out

	func add_obstacle(id: String, poly: PackedVector2Array, margin: float = 1.0) -> int:
		if obstacles.has(id): remove_obstacle(id)
		var lst := PackedInt32Array()
		var mn := poly[0]
		var mx := poly[0]
		for p in poly:
			mn = mn.min(p)
			mx = mx.max(p)
		var inf := margin + R
		for z in range(maxi(0, int(floor((mn.y - inf - z0) / cell))), mini(n - 1, int(floor((mx.y + inf - z0) / cell))) + 1):
			for x in range(maxi(0, int(floor((mn.x - inf - x0) / cell))), mini(n - 1, int(floor((mx.x + inf - x0) / cell))) + 1):
				var q := Vector2(x0 + (x + 0.5) * cell, z0 + (z + 0.5) * cell)
				var dmin := INF
				for k in poly.size():
					dmin = minf(dmin, q.distance_to(Geometry2D.get_closest_point_to_segment(q, poly[k], poly[(k + 1) % poly.size()])))
				if Geometry2D.is_point_in_polygon(q, poly) or dmin <= inf:
					lst.append(z * n + x)
		for i in lst: closed[i] = int(closed.get(i, 0)) + 1
		obstacles[id] = lst
		return lst.size()

	func remove_obstacle(id: String) -> bool:
		if not obstacles.has(id): return false
		for i in obstacles[id]:
			var k := int(closed.get(i, 0)) - 1
			if k <= 0: closed.erase(i)
			else: closed[i] = k
		obstacles.erase(id)
		return true


## the soldier's floor-walk state (the fields deswalk.gd reads and writes)
class St:
	extends RefCounted
	var settle := 0
	var lost := 0
	var mode := 0
	var p := Vector3.ZERO
	var last_world := Vector3.INF
	var blocked_by := ""
	var blocked_n := 0


## ---- stand-ins for fps/v66/desert/deswalk.gd enter, snap_spawn and after_slide, with APPLY.md's hook lines ---------------
const FWMAP := 1


static func sand_enter(s, st: St, nv: SandNav) -> bool:
	if nv.hooks and MF.enter(s, st, nv, FWMAP):   # MAMMOTH FLOOR (mammoth_greybox_v68)
		st.mode = FWMAP
		return true
	var p: Vector3 = s.global_position
	if not nv.is_free_pos(p) or absf(p.y - nv.floor_at(p)) > 0.6: return false
	st.p = Vector3(p.x, nv.floor_at(p), p.z)
	s.global_position = st.p
	st.last_world = st.p
	st.mode = FWMAP
	return true


static func sand_snap_spawn(nv: SandNav, pos: Vector3) -> Vector3:
	var ms = MF.snap_or_null(nv, pos) if nv.hooks else null   # MAMMOTH FLOOR (mammoth_greybox_v68)
	if ms != null: return ms
	var q: Vector3 = nv.nearest_free(pos)
	return Vector3(q.x, nv.floor_at(q), q.z)


## stand-in for the end of fps/v58/squad_v58.gd follow_slot on the desert's nav (no r7_floor): the slot was flattened to y 0
static func sand_follow_slot(nv: SandNav, slot: Vector3) -> Vector3:
	if nv.hooks and MF.keeps_height(slot) and nv.squadslot_y_v68: return Vector3(slot.x, float(nv.floor_at(slot)), slot.z)   # MAMMOTH FLOOR (squadslot_y_v68)
	return Vector3(slot.x, 0.0, slot.z)


static func sand_after_slide(s, st: St, nv: SandNav, dt: float) -> void:
	if nv.hooks and MF.after_slide(s, st, nv, dt, FWMAP): return   # MAMMOTH FLOOR (mammoth_greybox_v68)
	var p: Vector3 = s.global_position
	if nv.is_free_pos(p) and s.is_on_floor() and absf(s.velocity.y) < 0.5 and absf(p.y - nv.floor_at(p)) < 0.3:
		st.settle += int(round(dt * 60.0))
		if st.settle >= 15:
			st.p = Vector3(p.x, nv.floor_at(p), p.z)
			st.mode = FWMAP
			st.settle = 0
		return
	st.settle = 0


## ---- stand-in for fps/v66/desert/deswalk.gd step, with APPLY.md's hook line --------------------------------------------
static func sand_step(s, st: St, nv: SandNav, dt: float, scale: float) -> bool:
	if MF.walk(s, st, nv, dt, scale): return true   # MAMMOTH FLOOR (mammoth_greybox_v68): on a Mammoth its floor walks him
	if not s.global_position.is_equal_approx(st.last_world):
		var w: Vector3 = s.global_position
		st.p = Vector3(w.x, nv.floor_at(w), w.z)
	var d := Vector3(s.velocity.x, 0.0, s.velocity.z) * dt * scale
	var p0 := st.p
	var nsub := maxi(1, int(ceil(d.length() / 0.4)))
	var dd := d / float(nsub)
	st.blocked_by = ""
	for i in nsub:
		var q: Vector3 = st.p + dd
		if nv.is_free_pos(q):
			st.p = q
			continue
		var a := Vector3(dd.x, 0, 0) if absf(dd.x) >= absf(dd.z) else Vector3(0, 0, dd.z)
		var b := Vector3(0, 0, dd.z) if absf(dd.x) >= absf(dd.z) else Vector3(dd.x, 0, 0)
		if nv.is_free_pos(st.p + a): st.p += a
		elif nv.is_free_pos(st.p + b): st.p += b
		else:
			st.blocked_by = "wall"
			break
	st.p.y = nv.floor_at(st.p)
	st.blocked_n = st.blocked_n + 1 if st.blocked_by != "" else 0
	s.global_position = st.p
	st.last_world = st.p
	var mv := st.p - p0
	s.velocity = Vector3(mv.x / (dt * scale), 0.0, mv.z / (dt * scale))
	return true


func _initialize() -> void:
	_run.call_deferred()


func _check(name: String, ok: bool, extra := {}) -> void:
	var r := {"name": name, "ok": ok}
	r.merge(extra)
	res.squad.append(r)
	if not ok: res.fails += 1
	print("FLOOR %s: %s %s" % ["PASS" if ok else "FAIL", name, JSON.stringify(extra)])


func _red(name: String, failed: bool, note: String) -> void:
	res.reds.append({"name": name, "failed_as_wanted": failed, "note": note})
	print("RED %s: %s (%s)" % ["fails as wanted" if failed else "DID NOT FAIL", name, note])


func _spawn(where: Transform3D, d: String) -> void:
	if m != null:
		m.get_parent().remove_child(m)
		m.free()
		m = null
	MF.live.clear()
	m = W.mammoth(root, where, d)
	m.set_detail("walk")
	space = (m as Node3D).get_world_3d().direct_space_state


func _ramps(down: bool) -> void:
	m.ramps_down(down)
	m.snap()


## a squad of `who` marines from starts to slots; ticks at 60 a second until all are done or t_max
func _squad(starts: Array, slots: Array, t_max: float, tag: String) -> Dictionary:
	await physics_frame
	await physics_frame
	var bodies := []
	for i in starts.size():
		var b := CharacterBody3D.new()
		b.name = "Marine%d" % i
		root.add_child(b)
		b.global_position = starts[i]
		var st := St.new()
		st.p = starts[i]
		st.last_world = starts[i]
		var t0 := Time.get_ticks_usec()
		var path: PackedVector3Array = nav.find_path(starts[i], slots[i])
		var qms := (Time.get_ticks_usec() - t0) / 1000.0
		var plen := 0.0
		var prev: Vector3 = starts[i]
		for q in path:
			plen += prev.distance_to(q)
			prev = q
		bodies.append({"b": b, "st": st, "path": path, "pi": 0, "done": path.is_empty(), "t": 0.0, "len": plen, "qms": qms, "overlap": 0,
			"floor_err": 0.0, "air": 0, "moved": 0.0, "last": starts[i], "refused": path.is_empty(), "jumps": 0, "maxy": 0.0, "ov_at": [], "brush": 0, "depth": 0.0})
	var t := 0.0
	var cost := {"ticks": 0, "tick_ms_max": 0.0, "tick_ms_sum": 0.0, "steps": 0, "step_us_sum": 0.0, "on_max": 0, "tick_ms": [], "step_us_max": 0.0}
	while t < t_max:
		var alive := false
		var tick_us := 0.0
		var on_n := 0
		for e in bodies:
			if e.done: continue
			alive = true
			var b: CharacterBody3D = e.b
			var path: PackedVector3Array = e.path
			var wp: Vector3 = path[mini(e.pi, path.size() - 1)]
			var to := Vector3(wp.x - b.global_position.x, 0.0, wp.z - b.global_position.z)
			var last_in: bool = e.pi >= path.size() - 1
			if to.length() < (0.3 if last_in else 0.7):
				e.pi += 1
				if e.pi >= path.size():
					e.done = true
					e.t = t
					b.velocity = Vector3.ZERO
					continue
				wp = path[e.pi]
				to = Vector3(wp.x - b.global_position.x, 0.0, wp.z - b.global_position.z)
			b.velocity = to / maxf(to.length(), 1e-6) * RUN
			var ts := Time.get_ticks_usec()
			sand_step(b, e.st, nav, DT, 1.0)
			var ms = b.get_meta("mm_floor_v68") if b.has_meta("mm_floor_v68") else null
			if ms != null:   # the floor's own cost: his steps while it walks him
				var us := float(Time.get_ticks_usec() - ts)
				tick_us += us
				on_n += 1
				cost.steps += 1
				cost.step_us_sum += us
				cost.step_us_max = maxf(cost.step_us_max, us)
			var air: bool = ms != null and int(ms.mode) == 2
			e.moved += (b.global_position - e.last).length()
			e.last = b.global_position
			e.maxy = maxf(e.maxy, b.global_position.y)
			if ms != null: e.jumps = int(ms.jumps)
			if air:
				e.air += 1
				continue
			var gp: Vector3 = b.global_position
			capq.transform = Transform3D(Basis.IDENTITY, gp + Vector3(0, 1.075, 0))
			var hits := space.intersect_shape(capq, 1)
			var depth := 0.0
			if not hits.is_empty():
				depth = 0.3
				for k in DEPTH_R.size():
					(capd[k] as PhysicsShapeQueryParameters3D).transform = capq.transform
					if space.intersect_shape(capd[k], 1).is_empty():
						depth = 0.3 - float(DEPTH_R[k])
						break
				e.depth = maxf(e.depth, depth)
				if depth <= TOUCH_M + 1e-6:
					e.brush += 1
					hits = []
			if not hits.is_empty():
				e.overlap += 1
				if (e.ov_at as Array).size() < 3: e.ov_at.append([snappedf(gp.x, 0.01), snappedf(gp.y, 0.01), snappedf(gp.z, 0.01), String(hits[0].collider.name), String(hits[0].collider.shape_owner_get_owner(hits[0].collider.shape_find_owner(hits[0].shape)).name) if hits[0].collider.has_method("shape_find_owner") else ""])
			rayq.from = gp + Vector3(0, 0.6, 0)
			rayq.to = gp - Vector3(0, 0.6, 0)
			var hit := space.intersect_ray(rayq)
			var fe: float = absf(float(hit.position.y) - gp.y) if not hit.is_empty() else 9.0
			e.floor_err = maxf(e.floor_err, fe)
		if on_n > 0:
			cost.ticks += 1
			cost.tick_ms_sum += tick_us / 1000.0
			cost.tick_ms_max = maxf(cost.tick_ms_max, tick_us / 1000.0)
			(cost.tick_ms as Array).append(tick_us / 1000.0)
			cost.on_max = maxi(cost.on_max, on_n)
		if not alive: break
		await physics_frame
		t += DT
	var out := {"tag": tag, "marines": []}
	var n_ok := 0
	for i in bodies.size():
		var e: Dictionary = bodies[i]
		var b: CharacterBody3D = e.b
		var gp: Vector3 = b.global_position
		var sl: Vector3 = slots[i]
		var arrived: bool = e.done and not e.refused and Vector2(gp.x - sl.x, gp.z - sl.z).length() <= 0.4 and absf(gp.y - sl.y) <= 0.3
		if arrived: n_ok += 1
		out.marines.append({"arrived": arrived, "refused": e.refused, "t_s": snappedf(e.t if e.done else t, 0.01), "path_m": snappedf(e.len, 0.1),
			"walked_m": snappedf(e.moved, 0.1), "query_ms": snappedf(e.qms, 0.01), "jumps": e.jumps, "overlap_ticks": e.overlap, "brush_ticks": e.brush, "touch_max_m": snappedf(e.depth, 0.001),
			"floor_err_m": snappedf(e.floor_err, 0.001), "air_ticks": e.air, "end": [snappedf(gp.x, 0.01), snappedf(gp.y, 0.01), snappedf(gp.z, 0.01)],
			"to_slot_m": snappedf(Vector2(gp.x - sl.x, gp.z - sl.z).length(), 0.01), "waypoints": (e.path as PackedVector3Array).size(),
			"overlap_at": e.ov_at, "slot": [snappedf(sl.x, 0.001), snappedf(sl.y, 0.001), snappedf(sl.z, 0.001)], "start": [snappedf(starts[i].x, 0.01), snappedf(starts[i].y, 0.01), snappedf(starts[i].z, 0.01)]})
		b.queue_free()
	out.arrived = n_ok
	out.all = bodies.size()
	out.cost = {"floor_step_us_mean": snappedf(cost.step_us_sum / maxf(1.0, cost.steps), 0.1), "floor_ms_per_tick_mean": snappedf(cost.tick_ms_sum / maxf(1.0, cost.ticks), 0.001),
		"floor_ms_per_tick_max": snappedf(cost.tick_ms_max, 0.001), "most_on_the_mammoth": cost.on_max, "floor_step_us_max": snappedf(cost.step_us_max, 1.0)}
	var tl: Array = (cost.tick_ms as Array).duplicate()
	tl.sort()
	if not tl.is_empty():
		out.cost["floor_ms_per_tick_p50"] = snappedf(tl[int(tl.size() * 0.5)], 0.001)
		out.cost["floor_ms_per_tick_p99"] = snappedf(tl[mini(tl.size() - 1, int(tl.size() * 0.99))], 0.001)
		out.cost["ticks_over_8ms"] = tl.filter(func(x): return x > 8.0).size()
		out.cost["ticks"] = tl.size()
	await physics_frame
	return out


## four standing places in a space's floor at its height, at least 0.9 m apart and inside the polygon (deterministic: sorted)
func _slots(space_key: String, X: Transform3D, k := 4) -> Array:
	var sp: Dictionary = m.meta.spaces[space_key]
	var poly := PackedVector2Array()
	for q in sp.poly: poly.append(Vector2(q[0], q[1]))
	var f: MammothFloor = MF.live[0]
	var g = f.grid()
	var cand := []
	for i in g.y.size():
		if g.y[i] - float(sp.y) < -0.05 or g.y[i] - float(sp.y) > 0.2 or g.wd[i] < 45: continue   # floor plates stand up to 0.1 m on the deck level
		var p: Vector3 = f.lpos(g, i)
		if Geometry2D.is_point_in_polygon(Vector2(p.x, p.z), poly): cand.append(p)
	cand.sort_custom(func(a, b): return a.x < b.x or (a.x == b.x and a.z < b.z))
	var c := Vector2.ZERO
	for p in cand: c += Vector2(p.x, p.z)
	c /= maxf(1.0, cand.size())
	cand.sort_custom(func(a, b): return Vector2(a.x, a.z).distance_to(c) < Vector2(b.x, b.z).distance_to(c))
	var out := []
	for p in cand:
		var ok := true
		for q in out:
			if Vector2(p.x, p.z).distance_to(Vector2(q.x, q.z)) < 0.9: ok = false
		if ok: out.append(p)
		if out.size() == k: break
	var w := []
	for p in out: w.append(X * p)
	return w


func _starts(side: float, X: Transform3D) -> Array:
	var out := []
	for q in [Vector3(44.0, 0, -13.0), Vector3(45.5, 0, -10.0), Vector3(44.0, 0, -7.0), Vector3(46.5, 0, -11.5)]:
		out.append(X * Vector3(q.x * side, 0.0, q.z))
	return out


func _squad_ok(r: Dictionary, want_jump := true) -> bool:
	for mr in r.marines:
		if not mr.arrived or mr.overlap_ticks > 0 or float(mr.floor_err_m) > 0.15 or (want_jump and int(mr.jumps) < 1): return false
	return true


func _run() -> void:
	var a := W.args()
	dir = String(a.get("dir", MG.DIR))
	if not dir.ends_with("/"): dir += "/"
	var only := String(a.get("only", ""))
	W.ground(root, 800.0)
	var cap := CapsuleShape3D.new()
	cap.radius = 0.3    # the marines' own radius (soldiers.json radius_m)
	cap.height = 1.55
	capq.shape = cap
	capq.collision_mask = 4 | 512
	for r in DEPTH_R:
		var c2 := CapsuleShape3D.new()
		c2.radius = r
		c2.height = 1.55
		var q2 := PhysicsShapeQueryParameters3D.new()
		q2.shape = c2
		q2.collision_mask = 4 | 512
		capd.append(q2)
	rayq.collision_mask = 1 | 4 | 512
	nav = SandNav.new()
	_spawn(Transform3D.IDENTITY, dir)
	print("FLOOR: attached %s (%s)" % [str(MF.live.size()), MF.last_why])
	if MF.live.is_empty():
		_check("floor map loads", false, {"why": MF.last_why})
		_finish(a)
		return
	_check("floor map loads and is fresh", true, {"nodes_down": (MF.live[0] as MammothFloor).data.grids["down"].y.size()})
	var X := Transform3D.IDENTITY
	if only == "" or only == "squad":
		for case in [["starboard, bay doors down", -1.0, true, "lock_S"], ["port, bay doors down", 1.0, true, "lock_P"],
				["starboard, bay doors up", -1.0, false, "lock_S"], ["port, bay doors up", 1.0, false, "lock_P"]]:
			_ramps(case[2])
			var r := await _squad(_starts(case[1], X), _slots(case[3], X), 60.0, case[0])
			res.squad.append({"case": case[0], "result": r})
			_check("squad sand to %s via the step, %s" % [case[3], case[0]], _squad_ok(r), _brief(r))
		# back out: lock room to the sand (jump down)
		_ramps(false)
		var back := await _squad(_slots("lock_S", X), _starts(-1.0, X), 60.0, "lock_S to the sand")
		_check("squad lock_S back to the sand via the step (jump down), bay doors up", _squad_ok(back), _brief(back))
		# the same order twice gives the same paths and the same end points
		var r1 := await _squad(_starts(-1.0, X), _slots("lock_S", X), 60.0, "same 1")
		var r2 := await _squad(_starts(-1.0, X), _slots("lock_S", X), 60.0, "same 2")
		var same := JSON.stringify(r1.marines.map(func(x): return [x.end, x.path_m, x.waypoints])) == JSON.stringify(r2.marines.map(func(x): return [x.end, x.path_m, x.waypoints]))
		_check("same order twice: same paths and end points", same, {})
		# a moved, turned Mammoth (riders' positions are kept in its frame)
		var X2 := Transform3D(Basis(Vector3.UP, deg_to_rad(30.0)), Vector3(60.0, 0.0, -40.0))
		_spawn(X2, dir)
		_ramps(false)
		var rm := await _squad(_starts(-1.0, X2), _slots("lock_S", X2), 60.0, "moved")
		_check("squad sand to lock_S via the step, Mammoth moved 72 m and turned 30 deg, bay doors up", _squad_ok(rm), _brief(rm))
		_spawn(Transform3D.IDENTITY, dir)
	if only == "" or only == "decks":
		await _decks(X)
	if only == "" or only == "load":
		await _load(X)
	if only == "" or only == "hooks":
		await _hooks(X, true)
		nav.hooks = false
		await _hooks(X, false)
		nav.hooks = true
		# GB3c (Claude1 01:24Z 8 Dec): the squad height lines have their own switch, squadslot_y_v68. Off: the follow slot is flattened again
		nav.squadslot_y_v68 = false
		var fo := _follow_item(X)
		nav.squadslot_y_v68 = true
		_red("squadslot_y_v68 off: the follow slot in the lock room flattened to the sand, its path ends under the deck", not fo.ok, JSON.stringify(fo))
	if only == "" or only == "guards":
		await _guards(X)
	if only == "" or only == "reds":
		await _reds(X)
	res.stats = MF.stats.duplicate()
	_finish(a)


func _brief(r: Dictionary) -> Dictionary:
	var arrived := 0
	var t := 0.0
	var plen := 0.0
	var jumps := 0
	var ov := 0
	var fe := 0.0
	var qms := 0.0
	var br := 0
	var dep := 0.0
	for mr in r.marines:
		br += int(mr.brush_ticks)
		dep = maxf(dep, float(mr.touch_max_m))
		if mr.arrived: arrived += 1
		t = maxf(t, float(mr.t_s))
		plen = maxf(plen, float(mr.path_m))
		jumps += int(mr.jumps)
		ov += int(mr.overlap_ticks)
		fe = maxf(fe, float(mr.floor_err_m))
		qms = maxf(qms, float(mr.query_ms))
	return {"arrived": "%d of %d" % [arrived, r.marines.size()], "slowest_s": t, "longest_path_m": plen, "jumps": jumps, "overlap_ticks": ov, "brush_ticks_under_1cm": br, "touch_max_m": dep,
		"floor_err_max_m": fe, "query_ms_max": qms}


## every space: a planned route from the starboard sand; seven of them walked
func _decks(X: Transform3D) -> void:
	_ramps(true)
	await physics_frame
	var start := X * Vector3(-45.0, 0.0, 0.0)
	var found := 0
	var miss := []
	var f: MammothFloor = MF.live[0]
	var qmax := 0.0
	for k in m.meta.spaces.keys():
		var sl := _slots(k, X, 1)
		if sl.is_empty():
			miss.append(k + " (no standing place)")
			continue
		var t0 := Time.get_ticks_usec()
		var p: PackedVector3Array = nav.find_path(start, sl[0])
		qmax = maxf(qmax, (Time.get_ticks_usec() - t0) / 1000.0)
		if not p.is_empty() and p[-1].distance_to(sl[0]) < 0.5: found += 1
		else: miss.append(k)
	var n: int = m.meta.spaces.size()
	res.decks = {"spaces": n, "routes": found, "missing": miss, "query_ms_max": snappedf(qmax, 0.01)}
	_check("routes from the sand to every space (bay doors down)", found == n, res.decks)
	var walk := ["D_bridge", "roof", "C_control", "B_mess", "A_cap", "turret_main", "mezz_P", "A_eng", "A_med"]
	var starts := []
	var slots := []
	for k in walk:
		var sk := _slots(k, X, 1)
		if sk.is_empty(): continue
		starts.append(start)
		slots.append(sk[0])
	var r := await _squad(starts, slots, 120.0, "decks")
	res.decks.walked = r
	var ok := true
	for mr in r.marines:
		if not mr.arrived or mr.overlap_ticks > 0 or float(mr.floor_err_m) > 0.15: ok = false
	var b := _brief(r)
	b.spaces = walk
	_check("one marine each from the sand to 9 far spaces, walked (the med bay through its 0.85 m aisle)", ok, b)


## cost, not a pass/fail gate (the PC's frame time comes with the real-game walk): 100 marines from the starboard sand to 10 rooms (10 each),
## bay doors down, for 45 s; the floor's own GDScript time per physics tick while it walks them, and the path queries
func _load(X: Transform3D) -> void:
	_ramps(true)
	await physics_frame
	var rooms := ["A_cap", "A_eng", "A_armory", "A_shop", "A_stores", "A_brief", "B_mess", "B_bunks_p", "B_bunks_s", "C_control"]
	var starts := []
	var slots := []
	for k in rooms.size():
		var sl := _slots(rooms[k], X, 10)
		for j in 10:
			var i := k * 10 + j
			starts.append(X * Vector3(-(44.0 + float(i % 10) * 1.2), 0.0, -18.0 + float(i / 10) * 3.6))
			slots.append(sl[j % sl.size()])
	var q0 := int(MF.stats.us_total)
	var n0 := int(MF.stats.queries)
	var r := await _squad(starts, slots, 45.0, "load 100")
	var b := _brief(r)
	b.cost = r.cost
	b.path_ms_mean = snappedf((int(MF.stats.us_total) - q0) / 1000.0 / maxf(1.0, int(MF.stats.queries) - n0), 0.01)
	b.overlap_at = []
	b.not_arrived = []
	for mr in r.marines:
		if (mr.overlap_at as Array).size() > 0: b.overlap_at.append(mr.overlap_at[0])
		if not mr.arrived: b.not_arrived.append({"end": mr.end, "slot": mr.slot, "walked_m": mr.walked_m, "path_m": mr.path_m})
	res.load = b
	print("FLOOR COST (not a gate): 100 marines ", JSON.stringify(b))


## the other hook lines: a soldier spawned on a deck, a spawn point snapped on a deck, a body dropped onto a deck (capsule, as when thrown)
## rejoining the walk, and the brain's straight-line test. on = false is the red: the same stand-ins without APPLY.md's lines.
func _hooks(X: Transform3D, on: bool) -> void:
	_ramps(true)
	await physics_frame
	var space := root.get_world_3d().direct_space_state
	var slot: Vector3 = _slots("A_cap", X, 1)[0]
	var out := {}
	# 1. spawned standing on deck A: taken by the floor, feet on it
	var s := CharacterBody3D.new()
	root.add_child(s)
	s.global_position = slot
	var st := St.new()
	var took := sand_enter(s, st, nav)
	out.enter = {"taken": took and s.has_meta("mm_floor_v68"), "feet_y": snappedf(s.global_position.y, 0.01), "deck_y": snappedf(slot.y, 0.01)}
	s.queue_free()
	# 2. a spawn point 0.4 m over deck A, 0.3 m off the floor's centre: snapped onto the deck, not onto the sand under it
	var sp := sand_snap_spawn(nav, slot + X.basis * Vector3(0.3, 0.4, 0.2))
	out.snap = {"y": snappedf(sp.y, 0.01), "off_m": snappedf(Vector2(sp.x - slot.x, sp.z - slot.z).length(), 0.01)}
	# 3. a capsule body dropped from 1.2 m onto deck A (the game's thrown or falling soldier): back on the floor walk once settled
	var b := CharacterBody3D.new()
	var cs := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.3
	cap.height = 1.8
	cs.shape = cap
	cs.position = Vector3(0, 0.9, 0)
	b.add_child(cs)
	b.collision_layer = 0
	b.collision_mask = 1 | 4 | 512
	root.add_child(b)
	b.global_position = slot + Vector3(0, 1.2, 0)
	var st2 := St.new()
	var t := 0.0
	var rejoin := -1.0
	while t < 3.0:
		b.velocity.y -= 18.0 * DT
		b.move_and_slide()
		sand_after_slide(b, st2, nav, DT)
		if st2.mode == FWMAP:
			rejoin = t
			break
		await physics_frame
		t += DT
	out.landing = {"rejoined_s": snappedf(rejoin, 0.01), "taken": b.has_meta("mm_floor_v68"), "y": snappedf(b.global_position.y, 0.01)}
	b.queue_free()
	# 4. the brain's straight-line test: deck A to the sand under the hull, deck A across its walls, and 2 m along the forward cross passage
	var under := X * Vector3(0.0, 0.0, 14.0)
	var cross: Vector3 = _slots("A_cross_fwd", X, 1)[0]
	var along: Vector3 = X * (X.affine_inverse() * cross + Vector3(2.0, 0.0, 0.0))
	out.line = {"deck_to_sand_under": nav.line_free(slot, under), "across_walls_A_cap_to_A_eng": nav.line_free(slot, _slots("A_eng", X, 1)[0]),
		"along_open_deck_2m": nav.line_free(cross, along)}
	# 5. the squad's follow slot at the leader's height in the lock room (squad_v58.gd flattens it to y 0 on the desert's nav): its path
	# from the sand must end on the lock room floor, not on the floor under it
	out.follow = _follow_item(X)
	var ok: bool = out.enter.taken and absf(float(out.enter.feet_y) - float(out.enter.deck_y)) <= 0.15 \
		and out.follow.ok \
		and absf(float(out.snap.y) - slot.y) <= 0.6 and float(out.snap.off_m) <= 0.6 \
		and out.landing.taken and float(out.landing.rejoined_s) >= 0.0 \
		and not out.line.deck_to_sand_under and not out.line.across_walls_A_cap_to_A_eng and out.line.along_open_deck_2m
	if on:
		res.hooks = out
		_check("hooks: spawn on deck A, spawn point snapped onto it, body dropped onto it rejoins, straight-line test on decks, follow slot keeps the deck height", ok, out)
	else:
		_red("hooks gauge without APPLY.md's lines (enter, snap_spawn, after_slide, line_free, floor_at, follow slot)", not ok, JSON.stringify(out))



## GB3c (Claude1 01:24Z 8 Dec: guard posts on the decks as data markers only, no AI behaviour): the floor's guard post markers, checked with
## the physics and the planner, not with the bake's own numbers. Each marker: under the Mammoth (rides with it), on its own deck (within 0.35 m
## of its space's level, and a ray down meets an upward face within 6 cm of it), room for a body (a 0.35 m cylinder from 0.3 m to 1.85 m over it touches nothing), at least 1.5 m from every
## way in or out (meta doors, stairs, links), at least 3 m from the other posts of its space, reached from the sand (the squad's plan ends on
## it), facing open space (nothing within 2 m ahead at eye height 1.75 m), and on its floor again after the Mammoth moves 72 m and turns 30 deg.
## Every deck level and every deck that walks all round has a post. Reds: the loader's controls guardflat (posts at y 0, as the squad code
## puts a post off r7 today) and guardback (posts turned round).
func _guard_eval(X: Transform3D) -> Dictionary:
	var mks: Array = (m as Node).get_children().filter(func(c): return (c as Node).is_in_group(MF.GUARD_GROUP))
	var meta = m.meta
	var ways := []
	for Lk in meta.links:
		ways.append(m._v(Lk.a))
		ways.append(m._v(Lk.b))
	for D in meta.doors: ways.append(m._v(D.a))
	for F in meta.flights:
		ways.append(m._v(F.foot))
		ways.append(m._v(F.head))
	var cyl := CylinderShape3D.new()
	cyl.radius = 0.35
	cyl.height = 1.55
	var q := PhysicsShapeQueryParameters3D.new()
	q.shape = cyl
	q.collision_mask = 1 | 4 | 512
	var rq := PhysicsRayQueryParameters3D.new()
	rq.collision_mask = 1 | 4 | 512
	var bad := {"off_floor": [], "no_room": [], "near_way": [], "too_close": [], "unreached": [], "faces_wall": []}
	var decks := {}
	var spaces := {}
	var start: Vector3 = _starts(-1.0, X)[0]
	for mk in mks:
		var nm := String((mk as Node).name)
		var lp: Vector3 = (mk as Node3D).position
		var wp: Vector3 = (mk as Node3D).global_position
		decks[String(mk.get_meta("deck"))] = true
		spaces[String(mk.get_meta("space"))] = (spaces.get(String(mk.get_meta("space")), []) as Array) + [lp]
		rq.from = wp + Vector3(0, 1.0, 0)
		rq.to = wp - Vector3(0, 0.5, 0)
		var hit := space.intersect_ray(rq)
		var deck_y := float(meta.spaces[String(mk.get_meta("space"))].y)
		if hit.is_empty() or absf((hit.position as Vector3).y - wp.y) > 0.06 or (hit.normal as Vector3).y < 0.69 or absf(lp.y - deck_y) > 0.35: bad.off_floor.append(nm)
		q.transform = Transform3D(X.basis, wp + X.basis.y * (0.3 + 1.55 * 0.5))
		if not space.intersect_shape(q, 1).is_empty(): bad.no_room.append(nm)
		for w in ways:
			if absf((w as Vector3).y - lp.y) <= 1.2 and Vector2(w.x - lp.x, w.z - lp.z).length() < 1.5:
				bad.near_way.append(nm)
				break
		var path: PackedVector3Array = nav.find_path(start, wp)
		if path.is_empty() or Vector2(path[-1].x - wp.x, path[-1].z - wp.z).length() > 0.3 or absf(path[-1].y - wp.y) > 0.3: bad.unreached.append(nm)
		var fwd: Vector3 = -(mk as Node3D).global_transform.basis.z
		rq.from = wp + Vector3(0, 1.75, 0)
		rq.to = rq.from + fwd * 2.0
		if not space.intersect_ray(rq).is_empty(): bad.faces_wall.append(nm)
	for s in spaces:
		var ps: Array = spaces[s]
		for i in ps.size():
			for j in range(i + 1, ps.size()):
				if (ps[i] as Vector3).distance_to(ps[j]) < 3.0 - 1e-3: bad.too_close.append(s)
	var round_decks := ["gallery", "gun_deck", "weather", "bridge_deck", "roof"].filter(func(s): return not spaces.has(s))
	var nbad := 0
	for k in bad: nbad += (bad[k] as Array).size()
	return {"markers": mks.size(), "header": (MF.live[0].data.hdr.get("guard_posts", []) as Array).size(), "spaces": spaces.size(),
		"decks": decks.keys(), "round_decks_without": round_decks, "bad": bad, "nbad": nbad,
		"ok": mks.size() > 0 and mks.size() == (MF.live[0].data.hdr.get("guard_posts", []) as Array).size() and nbad == 0 and round_decks.is_empty()
			and ["bay", "A", "B", "C", "D"].all(func(dk): return decks.has(dk))}


func _guards(X: Transform3D) -> void:
	_ramps(true)
	await physics_frame
	var r := _guard_eval(X)
	var per := {}
	for mk in (m as Node).get_children():
		if (mk as Node).is_in_group(MF.GUARD_GROUP):
			per[String(mk.get_meta("space"))] = int(per.get(String(mk.get_meta("space")), 0)) + 1
	r.per_space = per
	res.guards = r
	_check("guard posts (data only): each on a floor, room for a body, off the ways in and out, 3 m apart, reached from the sand, facing open space; every deck level", r.ok, r)
	# rides with the hull
	var X2 := Transform3D(Basis(Vector3.UP, deg_to_rad(30.0)), Vector3(60.0, 0.0, -40.0))
	_spawn(X2, dir)
	_ramps(true)
	for i in 3: await physics_frame
	var r2 := _guard_eval(X2)
	_check("guard posts after the Mammoth moved 72 m and turned 30 deg: the same checks", r2.ok, {"markers": r2.markers, "bad": r2.bad})
	_spawn(X, dir)
	_ramps(true)
	for i in 3: await physics_frame
	var mf: MammothFloor = MF.live[0]
	for ctl in ["guardflat", "guardback"]:
		MF.control = ctl
		mf.make_guard_markers()
		await physics_frame
		var rr := _guard_eval(X)
		_red("guard posts with the loader's control %s" % ctl, not rr.ok, JSON.stringify({"nbad": rr.nbad, "off_floor": (rr.bad.off_floor as Array).size(), "faces_wall": (rr.bad.faces_wall as Array).size(), "unreached": (rr.bad.unreached as Array).size()}))
	MF.control = ""
	mf.make_guard_markers()
	await physics_frame


## hooks item 5: the squad's follow slot at the leader's height in the lock room; its path from the sand ends on the lock room floor
func _follow_item(X: Transform3D) -> Dictionary:
	var lock: Vector3 = _slots("lock_S", X, 1)[0]
	var fs := sand_follow_slot(nav, lock + Vector3(0, 0.05, 0))
	var fp: PackedVector3Array = nav.find_path(_starts(-1.0, X)[0], fs)
	var f := {"slot_y": snappedf(fs.y, 0.01), "lock_y": snappedf(lock.y, 0.01), "path_end_y": snappedf(fp[-1].y, 0.01) if not fp.is_empty() else null}
	f.ok = absf(fs.y - lock.y) <= 0.3 and not fp.is_empty() and absf(fp[-1].y - lock.y) <= 0.3
	return f


func _reds(X: Transform3D) -> void:
	var st := _starts(-1.0, X)
	var sl := _slots("lock_S", X)
	# 1. no floor map: the desert's walk alone (the hull still closes its cells) -> stuck on the sand
	var blk: Array = (MF.live[0] as MammothFloor).data.blockers.duplicate()
	MF.live.clear()
	var ids := []
	for k in blk.size():
		ids.append("red_%d" % k)
		nav.add_obstacle(ids[-1], blk[k], 0.0)
	_ramps(false)
	var r := await _squad(st, sl, 40.0, "red no floor")
	for id in ids: nav.remove_obstacle(id)
	_red("no floor map (the hull still closes the desert's cells)", not _squad_ok(r), JSON.stringify(_brief(r)) + " ends " + JSON.stringify(r.marines.map(func(x): return x.end)))
	# 2. a stale floor (the meta changed since the bake): refused, so the same
	var tmp := ProjectSettings.globalize_path("user://floor_stale/")
	DirAccess.make_dir_recursive_absolute(tmp)
	for fn in ["Mammoth_GB.glb", "Mammoth_GB_WALK.glb", "Mammoth_GB_COLLISION.glb", MF.FILE]:
		DirAccess.copy_absolute(dir + fn, tmp + fn)
	var mt := FileAccess.get_file_as_string(dir + "mammoth_greybox_meta.json")
	var fw := FileAccess.open(tmp + "mammoth_greybox_meta.json", FileAccess.WRITE)
	fw.store_string(mt + "\n")
	fw.close()
	_spawn(X, tmp)
	_red("stale floor map (meta changed after the bake)", MF.live.is_empty() and MF.last_why.begins_with("stale"), MF.last_why)
	_spawn(X, dir)
	# 3. no jump links in the planner: bay doors up -> no way in (refused); bay doors down -> a long way round through the bay
	MF.control = "nolink"
	_ramps(false)
	r = await _squad(st, sl, 40.0, "red nolink up")
	_red("no jump links, bay doors up", not _squad_ok(r), JSON.stringify(_brief(r)))
	_ramps(true)
	r = await _squad(st, sl, 90.0, "red nolink down")
	_red("no jump links, bay doors down (detour through a bay ramp)", not _squad_ok(r), JSON.stringify(_brief(r)))
	# 4. the walker never jumps: he walks into the step face
	MF.control = "nojump"
	_ramps(false)
	r = await _squad(st, sl, 40.0, "red nojump")
	_red("walker without the jump", not _squad_ok(r), JSON.stringify(_brief(r)) + " ends " + JSON.stringify(r.marines.map(func(x): return x.end)))
	# 5. no wall distance (need 0): bodies may brush walls and the overlap gauge must see it
	MF.control = "nowall"
	_spawn(X, dir)
	_ramps(true)
	var starts := []
	var slots := []
	for k in ["D_bridge", "B_mess", "A_cap", "C_control"]:
		starts.append(X * Vector3(-45.0, 0.0, 0.0))
		slots.append(_slots(k, X, 1)[0])
	r = await _squad(starts, slots, 120.0, "red nowall")
	_red("wall test off (need 0 m)", not _squad_ok(r, false), JSON.stringify(_brief(r)))
	MF.control = ""
	_spawn(X, dir)


func _finish(a: Dictionary) -> void:
	var nred := 0
	for rr in res.reds:
		if not rr.failed_as_wanted: nred += 1
	res.reds_not_failing = nred
	var out := String(a.get("out", ""))
	if out != "":
		var f := FileAccess.open(out, FileAccess.WRITE)
		f.store_string(JSON.stringify(res, " "))
		f.close()
	print("FLOOR PROBE %s: %d fails, %d of %d reds fail as wanted" % ["PASS" if res.fails == 0 and nred == 0 else "FAIL", res.fails, (res.reds as Array).size() - nred, (res.reds as Array).size()])
	quit(0 if res.fails == 0 and nred == 0 else 1)
