extends SceneTree
## WALK probe for the Mammoth greybox. Real bodies (the player's capsule: 0.35 m radius, 1.9 m tall, no step-up, 45 degree slope limit)
## walk from the ground to every space, and through every door, stair and ramp, on the collision as loaded.
## Routes come from a navigation mesh baked from the same collision; the verdict comes from the bodies, not the mesh.
##   godot --headless --fixed-fps 60 --path . --script res://tests/v68/mammoth/probe_walk.gd -- out=<json> [dir=<asset dir>] [only=<name part>]
const W = preload("res://tests/v68/mammoth/gb_world.gd")
const START := Vector3(-3.0, 0.0, -50.0)       # on the sand, astern of the stern ramp
const SPEED := 3.5
var m
var map: RID
var walkers := []
var res := {"spaces": [], "links": [], "lift": [], "notes": []}
var trace := false
var trace_from := 0.0
var trace_name := ""

func _initialize() -> void:
	_run.call_deferred()

func _nav_bake() -> NavigationMesh:
	var src := NavigationMeshSourceGeometryData3D.new()
	var sc: Node = W.MG._glb(String(W.args().get("dir", W.MG.DIR)) + "Mammoth_GB_WALK.glb")
	var L := []
	W.MG._meshes(sc, L)
	for mi in L:
		var b: Node3D = m.bodies[m.piece_body(String(mi.name))]
		src.add_mesh(mi.mesh as Mesh, b.global_transform * (mi as Node3D).transform)
	sc.free()
	var g := PackedVector3Array([Vector3(-30, 0, -62), Vector3(30, 0, -62), Vector3(30, 0, 62), Vector3(-30, 0, -62), Vector3(30, 0, 62), Vector3(-30, 0, 62)])
	src.add_faces(g, Transform3D.IDENTITY)
	var nm := NavigationMesh.new()
	nm.cell_size = 0.05
	nm.cell_height = 0.05
	nm.agent_radius = 0.35
	nm.agent_height = 1.9
	nm.agent_max_climb = 0.1
	nm.agent_max_slope = 45.0
	nm.region_min_size = 1.0
	nm.edge_max_error = 1.0
	nm.filter_low_hanging_obstacles = true
	nm.filter_ledge_spans = false
	nm.filter_walkable_low_height_spans = true
	nm.filter_baking_aabb = AABB(Vector3(-30, -1, -62), Vector3(60, 40, 124))      # GB2: pins the voxel grid, so a part moved elsewhere cannot shift every height by a few cm
	var t0 := Time.get_ticks_msec()
	NavigationServer3D.bake_from_source_geometry_data(nm, src)
	res["nav_bake_ms"] = Time.get_ticks_msec() - t0
	res["nav_polys"] = nm.get_polygon_count()
	return nm

func _near(p: Vector3) -> Vector3:
	return NavigationServer3D.map_get_closest_point(map, p)

func _path(a: Vector3, b: Vector3) -> PackedVector3Array:
	# GB2: an unlimited search (map_get_path stops after 4,096 polygons, and the routes from the sand to deck C now pass that)
	var q := NavigationPathQueryParameters3D.new()
	q.map = map
	q.start_position = a
	q.target_position = b
	q.path_search_max_polygons = 0
	var r := NavigationPathQueryResult3D.new()
	NavigationServer3D.query_path(q, r)
	return r.path

func _plen(p: PackedVector3Array) -> float:
	var s := 0.0
	for i in range(1, p.size()): s += p[i - 1].distance_to(p[i])
	return s

func _add(kind: String, name: String, a: Vector3, b: Vector3, extra := {}) -> void:
	var r := {"kind": kind, "name": name, "ok": false, "why": "", "a": [a.x, a.y, a.z], "b": [b.x, b.y, b.z]}
	r.merge(extra)
	var na := _near(a)
	var nb := _near(b)
	var da := Vector2(na.x - a.x, na.z - a.z).length()
	var db := Vector2(nb.x - b.x, nb.z - b.z).length()
	if da > float(extra.get("tol_a", 1.5)) or absf(na.y - a.y) > 0.6:
		r.why = "no floor to stand on at the start (nearest %.2f m away, %.2f m in height)" % [da, na.y - a.y]
	elif db > float(extra.get("tol_b", 1.5)) or absf(nb.y - b.y) > 0.6:
		r.why = "no floor to stand on at the end (nearest %.2f m away, %.2f m in height)" % [db, nb.y - b.y]
	else:
		var p := _path(na, nb)
		if p.size() < 2 or p[p.size() - 1].distance_to(nb) > 0.5:
			r.why = "no route found"
		else:
			r["route_m"] = snappedf(_plen(p), 0.01)
			var lim := float(extra.get("max_route", 1e9))
			if r["route_m"] > lim: r.why = "the only route is a detour (%.1f m, limit %.1f m)" % [r["route_m"], lim]
			else:
				var body := W.walker(root, p[0] + Vector3(0, 0.05, 0))
				walkers.append({"r": r, "body": body, "path": p, "i": 1, "t": 0.0, "best": 1e9, "stall": 0.0, "done": false})
	if r.why != "": r["done"] = true
	(res[("spaces" if kind == "space" else "links")] as Array).append(r)

func _poly_centre(poly: Array) -> Vector2:
	var a := 0.0
	var cx := 0.0
	var cz := 0.0
	for i in poly.size():
		var p: Array = poly[i]
		var q: Array = poly[(i + 1) % poly.size()]
		var w := float(p[0]) * float(q[1]) - float(q[0]) * float(p[1])
		a += w; cx += (float(p[0]) + float(q[0])) * w; cz += (float(p[1]) + float(q[1])) * w
	if absf(a) < 1e-6: return Vector2(float(poly[0][0]), float(poly[0][1]))
	return Vector2(cx / (3.0 * a), cz / (3.0 * a))

func _walk_all(limit_s: float) -> void:
	var dt := 1.0 / 60.0
	var t := 0.0
	var ph := 0.0
	var n := 0
	while t < limit_s:
		var live := 0
		for w in walkers:
			if w.done: continue
			live += 1
			var b: CharacterBody3D = w.body
			var path: PackedVector3Array = w.path
			var tgt: Vector3 = path[w.i]
			var d := tgt - b.global_position
			var dy := d.y
			d.y = 0
			if d.length() < 0.25:
				if w.i == path.size() - 1:
					w.done = true
					w.r.ok = absf(dy) < 0.6
					w.r.why = "" if w.r.ok else "arrived in plan but %.2f m off in height" % dy
					w.r["walk_s"] = snappedf(w.t, 0.1)
					b.queue_free()
					continue
				w.i += 1; w.best = 1e9; w.stall = 0.0
				continue
			var v := d.normalized() * SPEED
			if w.stall > 0.4:      # touching a corner: step aside a little, one way then the other, as a player does
				var side := Vector3(-v.z, 0, v.x) * (1.0 if int(w.stall / 0.4) % 2 == 1 else -1.0)
				v = (v + side * 0.8).normalized() * SPEED
				w.r["sidesteps"] = int(w.r.get("sidesteps", 0)) + 1
			b.velocity = Vector3(v.x, (b.velocity.y - 9.8 * dt) if not b.is_on_floor() else -0.5, v.z)
			b.move_and_slide()
			w.t += dt
			if trace and int(w.t * 60.0) % 6 == 0 and w.t > trace_from and String(w.r.name).find(trace_name) >= 0:
				var cols := ""
				for ci in b.get_slide_collision_count():
					var kc := b.get_slide_collision(ci)
					cols += " [%s n(%.2f,%.2f,%.2f)]" % [str(kc.get_collider_shape().name) if kc.get_collider_shape() != null else "?", kc.get_normal().x, kc.get_normal().y, kc.get_normal().z]
				print("TRACE t %.1f pos (%.2f, %.2f, %.2f) to (%.2f, %.2f, %.2f) floor %s%s" % [w.t, b.global_position.x, b.global_position.y, b.global_position.z, tgt.x, tgt.y, tgt.z, str(b.is_on_floor()), cols])
			var rem := Vector2(tgt.x - b.global_position.x, tgt.z - b.global_position.z).length()
			if rem < w.best - 0.02:
				w.best = rem; w.stall = 0.0
			else: w.stall += dt
			if w.stall > 2.5 or b.global_position.y < -3.0:
				w.done = true
				w.r.why = "stuck at (%.2f, %.2f, %.2f), %.2f m short of a turn at (%.2f, %.2f, %.2f)" % [b.global_position.x, b.global_position.y, b.global_position.z, rem, tgt.x, tgt.y, tgt.z]
				b.queue_free()
		if live == 0: break
		await physics_frame
		ph += Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS); n += 1
		t += dt
	for w in walkers:
		if not w.done:
			w.done = true; w.r.why = "ran out of time"
			w.body.queue_free()
	res["walk_sim_s"] = snappedf(t, 0.1)
	walkers.clear()

func _go(b: CharacterBody3D, to: Vector3, secs: float) -> bool:
	## walk one body straight toward a point; true if it gets within 0.3 m in plan
	var dt := 1.0 / 60.0
	var t := 0.0
	while t < secs:
		var d := to - b.global_position
		d.y = 0
		if d.length() < 0.3: return true
		var v := d.normalized() * 2.0
		b.velocity = Vector3(v.x, (b.velocity.y - 9.8 * dt) if not b.is_on_floor() else -0.5, v.z)
		b.move_and_slide()
		await physics_frame
		t += dt
	return false

func _stand(b: CharacterBody3D, secs: float) -> void:
	var t := 0.0
	while t < secs:
		b.velocity = Vector3(0, (b.velocity.y - 9.8 / 60.0) if not b.is_on_floor() else -0.5, 0)
		b.move_and_slide()
		await physics_frame
		t += 1.0 / 60.0

func _lift_wait(b: CharacterBody3D, stop: String) -> float:
	m.lift_call(stop)
	var t := 0.0
	while (m.lift_stop != stop or not m.is_still()) and t < 40.0:
		b.velocity = Vector3(0, (b.velocity.y - 9.8 / 60.0) if not b.is_on_floor() else -0.5, 0)
		b.move_and_slide()
		await physics_frame
		t += 1.0 / 60.0
	return t

func _lift_test() -> void:
	var st: Dictionary = m.meta.lift.stops
	var rect: Array = m.meta.lift.rect
	var car := Vector3(-(float(rect[0]) + float(rect[2])) / 2.0, 0.0, (float(rect[1]) + float(rect[3])) / 2.0)
	var bay := m.marker("LIFT_STOP_bay") as Vector3
	var gan := m.marker("LIFT_STOP_gantry") as Vector3
	var dka := m.marker("LIFT_STOP_deckA") as Vector3
	var L: Array = res["lift"]
	# 1. the gates guard the shaft: with the car at deck A a body cannot walk into the shaft from the bay
	m.lift_call("deckA"); m.snap()
	var b := W.walker(root, bay + Vector3(0, 0.05, 0))
	await _stand(b, 0.3)
	var got: bool = await _go(b, Vector3(car.x, 0, car.z), 3.0)
	L.append({"name": "bay gate keeps a body out of the open shaft (car at deck A)", "ok": not got, "z_reached": snappedf(b.global_position.z, 0.01)})
	b.queue_free()
	# 2. ride: bay -> gantry -> deck A, walking in and out at each stop
	m.lift_call("bay"); m.snap()
	b = W.walker(root, bay + Vector3(0, 0.05, 0))
	await _stand(b, 0.3)
	got = await _go(b, Vector3(car.x, 0, car.z), 6.0)
	L.append({"name": "walk into the car at the bay floor", "ok": got and absf(b.global_position.y - bay.y) < 0.15, "y": snappedf(b.global_position.y, 0.01)})
	var t: float = await _lift_wait(b, "gantry")
	L.append({"name": "ride to the port gantry stop", "ok": absf(b.global_position.y - gan.y) < 0.12, "y": snappedf(b.global_position.y, 0.01), "want_y": gan.y, "secs": snappedf(t, 0.1)})
	got = await _go(b, gan, 6.0)
	L.append({"name": "walk out onto the port gantry", "ok": got and absf(b.global_position.y - gan.y) < 0.15, "y": snappedf(b.global_position.y, 0.01)})
	got = await _go(b, Vector3(car.x, 0, car.z), 6.0)
	t = await _lift_wait(b, "deckA")
	L.append({"name": "ride to deck A", "ok": got and absf(b.global_position.y - dka.y) < 0.12, "y": snappedf(b.global_position.y, 0.01), "want_y": dka.y, "secs": snappedf(t, 0.1)})
	got = await _go(b, dka, 6.0)
	L.append({"name": "walk out onto deck A", "ok": got and absf(b.global_position.y - dka.y) < 0.15, "y": snappedf(b.global_position.y, 0.01)})
	got = await _go(b, Vector3(car.x, 0, car.z), 6.0)
	t = await _lift_wait(b, "bay")
	L.append({"name": "ride back down to the bay floor", "ok": got and absf(b.global_position.y - bay.y) < 0.12, "y": snappedf(b.global_position.y, 0.01), "secs": snappedf(t, 0.1)})
	b.queue_free()

func _run() -> void:
	var a := W.args()
	W.ground(root)
	var t0 := Time.get_ticks_msec()
	m = W.mammoth(root)
	if m == null:
		print("WALK: no Mammoth"); quit(2); return
	res["spawn_ms"] = Time.get_ticks_msec() - t0
	res["shapes"] = m.counts
	res["red"] = String(m.meta.get("red", ""))
	for i in 3: await physics_frame
	map = NavigationServer3D.map_create()
	NavigationServer3D.map_set_cell_size(map, 0.05)
	NavigationServer3D.map_set_cell_height(map, 0.05)
	NavigationServer3D.map_set_active(map, true)
	var region := NavigationServer3D.region_create()
	NavigationServer3D.region_set_map(region, map)
	NavigationServer3D.region_set_navigation_mesh(region, _nav_bake())
	for i in 1500:
		await physics_frame
		if NavigationServer3D.map_get_iteration_id(map) > 0 and _near(Vector3(0, 0, -50)).distance_to(Vector3(0, 0, -50)) < 1.0: break
		OS.delay_msec(10)
	print("WALK: navigation mesh ", res["nav_polys"], " polygons in ", res["nav_bake_ms"], " ms")
	if a.has("dbg"):
		var P = JSON.parse_string(FileAccess.open(a["dbg"], FileAccess.READ).get_as_text())
		var prev = null
		for q in P:
			var v := Vector3(q[1], q[2], q[3])
			var nv := _near(v)
			var line := "DBG %s want (%.2f, %.2f, %.2f) nav (%.2f, %.2f, %.2f) off %.2f" % [q[0], v.x, v.y, v.z, nv.x, nv.y, nv.z, v.distance_to(nv)]
			if prev != null:
				var pp := _path(prev, nv)
				line += " | hop " + ("OK %.1f m" % _plen(pp) if pp.size() > 1 and pp[pp.size() - 1].distance_to(nv) < 0.5 else "NO ROUTE (got to (%.2f, %.2f, %.2f))" % [pp[pp.size() - 1].x, pp[pp.size() - 1].y, pp[pp.size() - 1].z] if pp.size() > 0 else "NO ROUTE")
			print(line)
			prev = nv
		quit(0); return
	if a.has("tour"):      # the route the review clip walks (GB2: from the top of the starboard jump step, through the side door and the lock, to the bay floor)
		var fa: PackedStringArray = String(a.get("tour_from", "-14.72,1.0,-9.2")).split(",")
		var ta: PackedStringArray = String(a.get("tour_to", "-4.0,4.4,-9.15")).split(",")
		var pp := _path(_near(Vector3(float(fa[0]), float(fa[1]), float(fa[2]))), _near(Vector3(float(ta[0]), float(ta[1]), float(ta[2]))))      # GB2: from the jump step to the bay floor
		var arr := []
		for q in pp: arr.append([q.x, q.y, q.z])
		var ft := FileAccess.open(a["tour"], FileAccess.WRITE)
		ft.store_string(JSON.stringify(arr))
		ft.close()
		print("WALK tour: ", pp.size(), " points, ", snappedf(_plen(pp), 0.1), " m")
		quit(0); return
	var only := String(a.get("only", ""))
	trace = a.has("trace")
	trace_from = float(a.get("trace", "0"))
	trace_name = String(a.get("tname", ""))
	# every space, from the sand. the goal is a spot on the room's own floor (not a table top), the nearest such spot to its middle that a route reaches
	for k in m.meta.spaces.keys():
		var s: Dictionary = m.meta.spaces[k]
		if only != "" and String(k).find(only) < 0 and String(s.label).find(only) < 0: continue
		var c := _poly_centre(s.poly)
		var fy := float(s.y)
		var cand := []
		var lo := Vector2(1e9, 1e9)
		var hi := Vector2(-1e9, -1e9)
		for q in s.poly:
			lo = lo.min(Vector2(q[0], q[1])); hi = hi.max(Vector2(q[0], q[1]))
		var x := lo.x + 0.3
		while x < hi.x:
			var z := lo.y + 0.3
			while z < hi.y:
				if Geometry2D.is_point_in_polygon(Vector2(x, z), PackedVector2Array(s.poly.map(func(q): return Vector2(q[0], q[1])))):
					var nv := _near(Vector3(x, fy + 0.1, z))
					if Vector2(nv.x - x, nv.z - z).length() < 0.2 and absf(nv.y - fy - 0.1) < 0.3: cand.append(nv)
				z += 0.6
			x += 0.6
		cand.sort_custom(func(p, q): return Vector2(p.x - c.x, p.z - c.y).length() < Vector2(q.x - c.x, q.z - c.y).length())
		var st := _near(START)
		var pick = null
		var reach := 0
		for q in cand:
			var pp := _path(st, q)
			if pp.size() > 1 and pp[pp.size() - 1].distance_to(q) < 0.5:
				reach += 1
				if pick == null: pick = q
		var ex := {"tol_a": 3.0, "tol_b": 0.5, "deck": s.deck, "floor_spots": cand.size(), "floor_spots_reached": reach}
		if pick == null: _add("space", "%s (%s)" % [s.label, k], START, Vector3(c.x, fy + 0.1, c.y), ex)
		else: _add("space", "%s (%s)" % [s.label, k], START, pick, ex)
	# every door, stair and ramp, end to end
	for l in m.meta.links:
		if l.kind in ["lift", "ladder", "jump"]: continue      # jumps: probe_gb2.gd runs them with the game's own jump numbers
		if only != "" and String(l.name).find(only) < 0: continue
		var la := Vector3(l.a[0], l.a[1], l.a[2])
		var lb := Vector3(l.b[0], l.b[1], l.b[2])
		_add(l.kind, l.name, la, lb, {"max_route": la.distance_to(lb) * 2.5 + 3.0, "tol_a": 1.2, "tol_b": 1.2})
	print("WALK: ", walkers.size(), " bodies walking")
	await _walk_all(900.0)
	if only == "": await _lift_test()
	var bad := 0
	var n := 0
	for grp in ["spaces", "links", "lift"]:
		for r in res[grp]:
			n += 1
			if not r.ok:
				bad += 1
				print("WALK FAIL ", grp, ": ", r.name, " | ", r.get("why", ""), " ", r.get("y", ""))
	res["checks"] = n
	res["fails"] = bad
	print("WALK ", "PASS" if bad == 0 else "FAIL", ": ", n - bad, " of ", n, " (", (res["spaces"] as Array).size(), " spaces, ", (res["links"] as Array).size(), " doors/stairs/ramps, ", (res["lift"] as Array).size(), " lift steps); sim ", res.get("walk_sim_s", 0), " s")
	if a.has("out"):
		var f := FileAccess.open(a["out"], FileAccess.WRITE)
		f.store_string(JSON.stringify(res, " "))
		f.close()
	quit(0 if bad == 0 else 1)
