extends SceneTree
## EDGECAPS_V68 #95c: can every spot you can stand on, on the port side of the rear bay, walk back onto the Rear95Ramp? Fiction (a video game).
## A 0.25 m grid of spots (hull frame); each spot is a capsule set down from above and left to settle (a spot counts when it stays put on a floor:
## a >45 deg sand face is not a spot). Every spot then walks toward each of its 8 neighbours with the player's tick (fan95.gd _tick: accel 48,
## velocity.y 0 on a floor, gravity 18, snap 0.5, 45 deg, margin 0.001, unstick_v61 set-down) for up to 1 s: a step counts when it ends within
## 0.12 m of the neighbour and 0.2 m of its height (or, where a step slides or falls, at rest on another spot). Then: which spots are reachable from the ramp, and which can walk back to it (no jumps).
## TRAP = reachable from the ramp but can't walk back. Red: the same with the 95b caps (the port pit has no collision under the drawn sand).
##   godot --headless --fixed-fps 60 --path . --script res://tests/v68/edgecaps/reach95.gd -- dump=<json> [caps=<json>] [h=1.15] [v=2.4]
##       [box=-4.25,-0.5,-6.0,1.5] [step=0.25] [out=<json>] [ends=<fan95 json>]
const EW = preload("res://tests/v68/edgecaps/edge_world.gd")
const PT = preload("res://tests/v68/edgecaps/ptick.gd")   # 95d: the shared player tick + UNSTICK gauge
var bodies := {}

func _initialize() -> void:
	_run.call_deferred()

func _tick(b: CharacterBody3D, wish: Vector3, cs: CollisionShape3D) -> void:
	PT.tick(b, wish, cs)

func _free(space: PhysicsDirectSpaceState3D, b: CollisionObject3D, sh: Shape3D, pose: Transform3D) -> bool:
	var q := PhysicsShapeQueryParameters3D.new()
	q.shape = sh
	q.transform = pose
	q.collision_mask = b.collision_mask
	q.exclude = [b.get_rid()]
	q.margin = 0.0
	return space.intersect_shape(q, 1).is_empty()

func _body(h: float, mask: int) -> Array:
	var b := PT.new_body()
	b.collision_layer = 0
	b.collision_mask = mask
	b.floor_snap_length = 0.5
	b.floor_constant_speed = true
	b.platform_on_leave = CharacterBody3D.PLATFORM_ON_LEAVE_DO_NOTHING
	b.floor_max_angle = deg_to_rad(45.0)
	b.safe_margin = 0.001
	var cs := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.35
	cap.height = h
	cs.shape = cap
	cs.position.y = h / 2.0
	b.add_child(cs)
	root.add_child(b)
	return [b, cs]

func _run() -> void:
	var a := {}
	for s in OS.get_cmdline_user_args():
		var kv := String(s).split("=", true, 1)
		a[kv[0]] = kv[1] if kv.size() > 1 else "1"
	var D = JSON.parse_string(FileAccess.get_file_as_string(String(a.dump)))
	var H = JSON.parse_string(FileAccess.get_file_as_string(String(a.get("hull", String(a.dump) + ".hull.json"))))
	var hx: Transform3D = EW._xf(H.hull_xf)
	PT.HX = hx
	var inv := hx.affine_inverse()
	var mask := 1 | 4 | 64 | 512
	EW.build(root, D, mask, bodies)
	var ncap := 0
	if a.has("caps"): ncap = EW.caps(JSON.parse_string(FileAccess.get_file_as_string(String(a.caps))), D, bodies)
	for i in 3: await physics_frame
	var space := root.get_world_3d().direct_space_state
	var h := float(a.get("h", "1.15"))
	var v := float(a.get("v", "2.4"))
	var st := float(a.get("step", "0.25"))
	var bx := String(a.get("box", "-4.25,-0.5,-6.0,1.5")).split(",")
	var x0 := float(bx[0]); var x1 := float(bx[1]); var z0 := float(bx[2]); var z1 := float(bx[3])
	var nx := int(round((x1 - x0) / st)) + 1
	var nz := int(round((z1 - z0) / st)) + 1
	# 1) spots: set down from above (hull y 3.2, under the hull's roof here), settle 30 ticks
	var S := []   # [i, k, body, cs, ramp]
	for k in nz:
		for i in nx:
			var hp := Vector3(x0 + st * i, 3.2, z0 + st * k)
			var p: Vector3 = hx * hp
			var hit := space.intersect_ray(PhysicsRayQueryParameters3D.create(p, p - hx.basis.y * 5.0, mask))
			if hit.is_empty(): continue
			var bc := _body(h, mask)
			(bc[0] as CharacterBody3D).global_position = (hit.position as Vector3) + Vector3(0, 0.03, 0)
			var on_ramp: bool = str((hit.collider as Node).name).ends_with("Rear95Ramp") and int(hit.shape) == 0
			S.append({"i": i, "k": k, "b": bc[0], "cs": bc[1], "ramp": on_ramp, "set": (bc[0] as CharacterBody3D).global_position})
	for t in 30:
		for s in S: _tick(s.b, Vector3.ZERO, s.cs)
		await physics_frame
	var spot := {}   # key i,k -> pos
	for s in S:
		var b: CharacterBody3D = s.b
		var moved := Vector2(b.global_position.x - (s.set as Vector3).x, b.global_position.z - (s.set as Vector3).z).length()
		if b.is_on_floor() and moved < 0.1:
			spot[Vector2i(s.i, s.k)] = {"p": b.global_position, "ramp": s.ramp}
		b.queue_free()
	await physics_frame
	# 2) steps in the 8 directions from every spot, all at once (walkers are on layer 0: they never touch each other): toward the neighbour
	# spot, or toward the neighbour grid point where there is no spot (a steep face: you slide or fall); after 40 ticks, 20 still ticks to settle;
	# a step that didn't reach its target links to the spot it came to rest at (within 0.2 m and 0.3 m of height, on a floor), if any
	var E := []
	for key in spot:
		for dk in [-1, 0, 1]:
			for di in [-1, 0, 1]:
				if di == 0 and dk == 0: continue
				var nb := Vector2i(key.x + di, key.y + dk)
				var tp: Vector3
				if spot.has(nb): tp = spot[nb].p
				else:
					var ph: Vector3 = inv * (spot[key].p as Vector3)
					tp = hx * Vector3(x0 + st * nb.x, ph.y, z0 + st * nb.y)
				var bc := _body(h, mask)
				(bc[0] as CharacterBody3D).global_position = spot[key].p
				E.append({"a": key, "b": nb if spot.has(nb) else null, "tp": tp, "body": bc[0], "cs": bc[1], "ok": false})
	print("REACH95 spots %d (of %d set down), steps tried %d" % [spot.size(), S.size(), E.size()])
	for t in 60:
		for e in E:
			if e.ok: continue
			var b: CharacterBody3D = e.body
			var tp: Vector3 = e.tp
			var to := tp - b.global_position
			to.y = 0.0
			if e.b != null and to.length() < 0.12 and absf(b.global_position.y - tp.y) < 0.2:
				e.ok = true
				continue
			_tick(b, Vector3.ZERO if t >= 40 else to.normalized() * v, e.cs)
		await physics_frame
	var spot_keys := spot.keys()
	for e in E:
		if e.ok: continue
		var b: CharacterBody3D = e.body
		if not b.is_on_floor(): continue
		var bk = null; var bd := 1e9
		for key in spot_keys:
			var sp: Vector3 = spot[key].p
			var dxz := Vector2(sp.x - b.global_position.x, sp.z - b.global_position.z).length()
			if dxz < 0.2 and absf(sp.y - b.global_position.y) < 0.3 and dxz < bd: bd = dxz; bk = key
		if bk != null and bk != e.a:
			e.b = bk
			e.ok = true
			e.slid = true
	var fwd := {}; var rev := {}
	for key in spot:
		fwd[key] = []; rev[key] = []
	var nok := 0
	for e in E:
		if e.ok:
			fwd[e.a].append(e.b); rev[e.b].append(e.a); nok += 1
	# 3) reachable from the ramp (forward) and back to the ramp (reverse)
	var from_ramp := {}; var to_ramp := {}
	var q := []
	for key in spot:
		if spot[key].ramp: from_ramp[key] = true; to_ramp[key] = true; q.append(key)
	var q2 := q.duplicate()
	while not q.is_empty():
		var c = q.pop_back()
		for n in fwd[c]:
			if not from_ramp.has(n): from_ramp[n] = true; q.append(n)
	while not q2.is_empty():
		var c = q2.pop_back()
		for n in rev[c]:
			if not to_ramp.has(n): to_ramp[n] = true; q2.append(n)
	var traps := []; var rows := []
	for key in spot:
		var ph: Vector3 = inv * (spot[key].p as Vector3)
		var fr := from_ramp.has(key); var tr := to_ramp.has(key)
		rows.append([snappedf(ph.x, 0.01), snappedf(ph.y, 0.01), snappedf(ph.z, 0.01), int(spot[key].ramp), int(fr), int(tr)])
		if fr and not tr: traps.append([snappedf(ph.x, 0.01), snappedf(ph.y, 0.01), snappedf(ph.z, 0.01)])
	var nramp := 0
	for key in spot: if spot[key].ramp: nramp += 1
	var res := {"caps": ncap, "h": h, "spots": spot.size(), "ramp_spots": nramp, "steps_ok": nok, "steps": E.size(), "from_ramp": from_ramp.size(), "to_ramp": to_ramp.size(), "traps": traps, "rows": rows, "box": [x0, x1, z0, z1], "step": st}
	# fan95 ends that did not come back: the nearest spot (within 0.25 m) and whether it walks back to the ramp
	if a.has("ends"):
		var F = JSON.parse_string(FileAccess.get_file_as_string(String(a.ends)))
		var ends := []
		for w in F.walks:
			if w.back: continue
			var e3 := Vector3(float(w.end[0]), float(w.end[1]), float(w.end[2]))
			var best = null; var bd := 1e9
			for key in spot:
				var ph: Vector3 = inv * (spot[key].p as Vector3)
				var d := Vector2(ph.x - e3.x, ph.z - e3.z).length() + absf(ph.y - e3.y)
				if d < bd: bd = d; best = key
			ends.append({"end": w.end, "dir": w.dir, "start": w.start, "near_m": snappedf(bd, 0.01), "walks_back": to_ramp.has(best) if best != null else false})
		res["fan_ends"] = ends
		var nb := 0
		for e in ends: if e.walks_back: nb += 1
		print("REACH95 fan ends not back straight: %d, of those the nearest spot walks back to the ramp: %d" % [ends.size(), nb])
	print(PT.report("reach95 h %.2f" % h))
	print("REACH95: %d spots, %d on the ramp, %d reachable from the ramp, %d walk back to it, TRAPS %d (caps %d, h %.2f, v %.1f)" % [spot.size(), nramp, from_ramp.size(), to_ramp.size(), traps.size(), ncap, h, v])
	for t in traps: print("REACH95 trap at hull ", str(t))
	# for each trap: where its 8 steps ended (hull frame) and why
	var tdet := []
	for e in E:
		if not (from_ramp.has(e.a) and not to_ramp.has(e.a)): continue
		var b: CharacterBody3D = e.body
		var pa: Vector3 = inv * (spot[e.a].p as Vector3); var pb: Vector3 = inv * ((spot[e.b].p if e.b != null else e.tp) as Vector3); var pe: Vector3 = inv * b.global_position
		var cont := []
		for ci in b.get_slide_collision_count():
			var sc := b.get_slide_collision(ci)
			cont.append("%.2f %s/%d" % [sc.get_normal().y, str((sc.get_collider() as Node).name), sc.get_collider_shape_index()])
		tdet.append({"from": [snappedf(pa.x, 0.01), snappedf(pa.y, 0.01), snappedf(pa.z, 0.01)], "to": [snappedf(pb.x, 0.01), snappedf(pb.y, 0.01), snappedf(pb.z, 0.01)], "ok": e.ok, "to_back": e.b != null and to_ramp.has(e.b), "end": [snappedf(pe.x, 0.01), snappedf(pe.y, 0.01), snappedf(pe.z, 0.01)], "contacts": cont})
		if traps.size() <= 4: print("REACH95 trap step ", JSON.stringify(tdet[-1]))
	res["trap_steps"] = tdet
	if a.has("out"):
		var f := FileAccess.open(String(a.out), FileAccess.WRITE)
		f.store_string(JSON.stringify(res))
		f.close()
	quit(0)
