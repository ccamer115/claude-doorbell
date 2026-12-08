extends SceneTree
const EW = preload("res://tests/v68/edgecaps/edge_world.gd")
## EDGECAPS_V68 sweep (Claude1 02:00Z 8 Dec): where on a model can a body lock against a sharp edge? Generalises probe_gb3c.gd's rail-end
## sweep to any collider dump (edge_dump.gd) and its sharp edges (tools/edges.py). Fiction (a video game).
## The lock (GB3c): a CharacterBody3D capsule standing on a floor and touching a sharp upright edge stops dead: every level move is blocked by
## a contact facing up (the floor), and only straight back moves it. Godot's own physics (the game's engine), so it depends on contact order.
## For each sharp edge leaning at most max_up deg from upright: points every 0.4 m along it; round each point 24 spots, the body's axis
## 0.345 m from the edge (5 mm into it), feet on the floor found under the spot; the body must stand there (on a floor, not sunk in anything)
## after settling. Then it slides along the edge 3 ticks each way and makes 8 level test moves of 5 cm: locked = 6 or more of them stopped
## dead (travel under 1 mm) by a contact facing up.
## Lips (edges within 30 deg of level, crossing a walk): bodies walk straight across the edge from both sides for 40 ticks; stuck = moved
## under 0.25 m. Both for the standing body (1.9 m) and the crouched one (1.15 m), radius 0.35 (the player).
##   godot --headless --fixed-fps 60 --path . --script res://tests/v68/edgecaps/edge_sweep.gd -- dump=<json> edges=<json> out=<json>
##       [caps=<caps json>] [heights=1.9,1.15] [r=0.35] [max_up=60] [lips=1] [batch=1000] [mask=581] [prefree=1 (skip spots inside a solid first) | 2 (step them out up to 10 cm)]
var res := {"locks": [], "lips": [], "spots": 0, "standing": 0, "lip_tries": 0, "lip_crossed": 0}
var space: PhysicsDirectSpaceState3D
var bodies := {}
var mask := 1 | 4 | 64 | 512
var R := 0.35
var rq := PhysicsRayQueryParameters3D.new()

func _initialize() -> void:
	_run.call_deferred()

func _args() -> Dictionary:
	var d := {}
	for a in OS.get_cmdline_user_args():
		var kv := String(a).split("=", true, 1)
		d[kv[0]] = kv[1] if kv.size() > 1 else "1"
	return d

func _walker(at: Vector3, h: float) -> CharacterBody3D:
	var b := CharacterBody3D.new()
	b.collision_layer = 0
	b.collision_mask = mask
	b.floor_snap_length = 0.5
	b.floor_max_angle = deg_to_rad(45.0)
	b.floor_constant_speed = true
	var cs := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = R
	cap.height = h
	cs.shape = cap
	cs.position.y = h / 2.0
	b.add_child(cs)
	root.add_child(b)
	b.global_position = at
	return b

## the floor under a spot: the first upward face from top down to bottom
func _floor(x: float, z: float, top: float, bottom: float) -> float:
	rq.from = Vector3(x, top, z)
	rq.to = Vector3(x, bottom, z)
	rq.collision_mask = mask
	var r := space.intersect_ray(rq)
	if r.is_empty() or (r.normal as Vector3).y < 0.7: return INF
	return (r.position as Vector3).y

## a body standing at its pose is not sunk in anything (a capsule 2 cm thinner and lifted 3 cm touches nothing)
func _free(b: CharacterBody3D, h: float) -> bool:
	var q := PhysicsShapeQueryParameters3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = R - 0.02
	cap.height = h - 0.04
	q.shape = cap
	q.collision_mask = mask
	q.transform = Transform3D(Basis.IDENTITY, b.global_position + Vector3(0, h / 2.0 + 0.03, 0))
	return space.intersect_shape(q, 1).is_empty()

var prefree := 0   ## 1 = skip spots inside a solid; 2 = step them out up to 10 cm (caps on: start tangent to the cap, not inside it)
var pushed := 0
func _free_at(p: Vector3, h: float) -> bool:
	var q := PhysicsShapeQueryParameters3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = R - 0.02
	cap.height = h - 0.04
	q.shape = cap
	q.collision_mask = mask
	q.transform = Transform3D(Basis.IDENTITY, p + Vector3(0, h / 2.0 + 0.03, 0))
	return space.intersect_shape(q, 1).is_empty()

func _side_spots(E: Array, h: float, max_up: float) -> Array:
	var all := []
	var seen := {}
	for ei in E.size():
		var e: Dictionary = E[ei]
		if float(e.up_deg) > max_up: continue
		var a := Vector3(e.a[0], e.a[1], e.a[2])
		var b := Vector3(e.b[0], e.b[1], e.b[2])
		var L := a.distance_to(b)
		var ns := maxi(1, int(ceil(L / 0.4)))
		for k in ns:
			var p := a.lerp(b, (k + 0.5) / ns)
			for ai in 24:
				var ang := deg_to_rad(ai * 15.0)
				var rad := Vector3(cos(ang), 0, sin(ang))
				var q := p + rad * (R - 0.005)
				var fy := _floor(q.x, q.z, p.y + 0.3, p.y - h - 0.1)
				if fy == INF: continue
				# the edge must reach into the body's height band over this floor
				if maxf(a.y, b.y) < fy + 0.05 or minf(a.y, b.y) > fy + h - 0.05: continue
				var key := "%d:%d:%d" % [ei, ai, int(round(fy * 20.0))]
				if seen.has(key): continue
				seen[key] = true
				if prefree == 1 and not _free_at(Vector3(q.x, fy + 0.02, q.z), h): continue   # Anvil: skip spots inside a solid before making a body
				if prefree == 2:   # caps on: a spot tangent to a capped edge starts inside the cap; step it out along rad (1 cm steps, 10 cm max)
					var ok := false
					for st in 11:
						var qq := q + rad * (0.01 * st)
						if _free_at(Vector3(qq.x, fy + 0.02, qq.z), h):
							q = qq
							ok = true
							pushed += int(st > 0)
							break
					if not ok: continue
				all.append({"e": ei, "rad": rad, "pos": Vector3(q.x, fy + 0.02, q.z)})
	return all

func _side(E: Array, h: float, max_up: float, B: int) -> void:
	var all := _side_spots(E, h, max_up)
	res.spots += all.size()
	var i0 := 0
	while i0 < all.size():
		var batch: Array = all.slice(i0, i0 + B)
		i0 += B
		for e in batch:
			e.b = _walker(e.pos, h)
			e.y0 = (e.pos as Vector3).y
		for k in 6:
			for e in batch:
				var b: CharacterBody3D = e.b
				b.velocity = Vector3(0, -0.5 if b.is_on_floor() else b.velocity.y - 9.8 / 60.0, 0)
				b.move_and_slide()
			await physics_frame
		for k in 6:
			for e in batch:
				var b: CharacterBody3D = e.b
				var ed: Dictionary = E[e.e]
				var dv := (Vector3(ed.b[0], ed.b[1], ed.b[2]) - Vector3(ed.a[0], ed.a[1], ed.a[2]))
				var tan: Vector3 = Vector3(-e.rad.z, 0, e.rad.x) * (1.0 if k < 3 else -1.0)
				var v: Vector3 = (tan - e.rad * 0.3).normalized() * 3.5
				b.velocity = Vector3(v.x, -0.5 if b.is_on_floor() else b.velocity.y - 9.8 / 60.0, v.z)
				b.move_and_slide()
			await physics_frame
		for e in batch:
			var b: CharacterBody3D = e.b
			if not b.is_on_floor() or absf(b.global_position.y - float(e.y0)) > 0.4 or not _free(b, h):
				b.free()
				continue
			res.standing += 1
			var blocked := 0
			for d in 8:
				var a := deg_to_rad(d * 45.0)
				var kc := KinematicCollision3D.new()
				if b.test_move(b.global_transform, Vector3(cos(a), 0, sin(a)) * 0.05, kc, 0.001, true, 4) and kc.get_travel().length() < 0.001 and kc.get_normal().y > 0.7: blocked += 1
			if blocked >= 6:
				var ed: Dictionary = E[e.e]
				res.locks.append({"h": h, "edge": e.e, "s": int(ed.s), "node": String(ed.node), "at": [snappedf(b.global_position.x, 0.01), snappedf(b.global_position.y, 0.01), snappedf(b.global_position.z, 0.01)], "blocked": blocked, "t": ed.t, "turn": ed.turn})
			b.free()
		await physics_frame

## lips: an edge lying within 30 deg of level with a floor on both sides within 0.5 m of its height: walk across it both ways
func _lips(E: Array, h: float, B: int) -> void:
	var all := []
	for ei in E.size():
		var e: Dictionary = E[ei]
		if float(e.up_deg) < 60.0: continue
		var a := Vector3(e.a[0], e.a[1], e.a[2])
		var b := Vector3(e.b[0], e.b[1], e.b[2])
		var d := (b - a).normalized()
		var side := Vector3(d.z, 0, -d.x).normalized()
		if side.length() < 0.5: continue
		var L := a.distance_to(b)
		var ns := maxi(1, int(ceil(L / 0.5)))
		for k in ns:
			var p := a.lerp(b, (k + 0.5) / ns)
			var f1 := _floor(p.x + side.x * 0.8, p.z + side.z * 0.8, p.y + 0.6, p.y - 0.6)
			var f2 := _floor(p.x - side.x * 0.8, p.z - side.z * 0.8, p.y + 0.6, p.y - 0.6)
			if f1 == INF or f2 == INF: continue
			if absf(f1 - f2) > 0.5: continue
			all.append({"e": ei, "pos": Vector3(p.x + side.x * 0.8, f1 + 0.02, p.z + side.z * 0.8), "dir": -side, "lip": snappedf(absf(f1 - f2), 0.001)})
			all.append({"e": ei, "pos": Vector3(p.x - side.x * 0.8, f2 + 0.02, p.z - side.z * 0.8), "dir": side, "lip": snappedf(absf(f1 - f2), 0.001)})
	var i0 := 0
	while i0 < all.size():
		var batch: Array = all.slice(i0, i0 + B)
		i0 += B
		var live := []
		for e in batch:
			e.b = _walker(e.pos, h)
		for k in 4:
			for e in batch:
				var b: CharacterBody3D = e.b
				b.velocity = Vector3(0, -0.5 if b.is_on_floor() else b.velocity.y - 9.8 / 60.0, 0)
				b.move_and_slide()
			await physics_frame
		for e in batch:
			var b: CharacterBody3D = e.b
			if b.is_on_floor() and _free(b, h):
				e.p0 = b.global_position
				live.append(e)
			else:
				b.free()
		for k in 40:
			for e in live:
				var b: CharacterBody3D = e.b
				var v: Vector3 = e.dir * 2.0   # a crouched walk's pace
				b.velocity = Vector3(v.x, -0.5 if b.is_on_floor() else b.velocity.y - 9.8 / 60.0, v.z)
				b.move_and_slide()
			await physics_frame
		for e in live:
			var b: CharacterBody3D = e.b
			res.lip_tries += 1
			var moved := Vector2(b.global_position.x - e.p0.x, b.global_position.z - e.p0.z).length()
			if moved >= 1.2: res.lip_crossed += 1
			elif moved < 0.25:
				var ed: Dictionary = E[e.e]
				res.lips.append({"h": h, "edge": e.e, "s": int(ed.s), "node": String(ed.node), "at": [snappedf(e.p0.x, 0.01), snappedf(e.p0.y, 0.01), snappedf(e.p0.z, 0.01)], "moved": snappedf(moved, 0.01), "lip": e.lip})
			b.free()
		await physics_frame

func _run() -> void:
	var a := _args()
	if a.has("mask"): mask = int(a.mask)
	R = float(a.get("r", "0.35"))
	prefree = int(a.get("prefree", "0"))
	var D = JSON.parse_string(FileAccess.get_file_as_string(String(a.dump)))
	var E = JSON.parse_string(FileAccess.get_file_as_string(String(a.edges)))
	var n := EW.build(root, D, mask, bodies)
	var ncap := 0
	if a.has("caps"):
		ncap = EW.caps(JSON.parse_string(FileAccess.get_file_as_string(String(a.caps))), D, bodies)
	res.shapes = n
	res.caps = ncap
	res.tag = D.get("tag", "")
	for i in 3: await physics_frame
	space = root.get_world_3d().direct_space_state
	var B := int(a.get("batch", "1000"))
	var hs := String(a.get("heights", "1.9,1.15")).split(",")
	var t0 := Time.get_ticks_msec()
	for hh in hs:
		await _side(E.edges, float(hh), float(a.get("max_up", "60")), B)
		if String(a.get("lips", "1")) == "1": await _lips(E.edges, float(hh), B)
	res.ms = Time.get_ticks_msec() - t0
	var per := {}
	for L in res.locks: per[L.node] = int(per.get(L.node, 0)) + 1
	res.locks_by_node = per
	if prefree == 2: print("EDGE SWEEP prefree=2: %d spots stepped out of a solid (1-10 cm)" % pushed)
	print("EDGE SWEEP %s: %d shapes, %d caps; side: %d spots, %d standing, %d locked; lips: %d tries, %d crossed, %d stuck; %.1f s" % [res.tag, n, ncap,
		res.spots, res.standing, res.locks.size(), res.lip_tries, res.lip_crossed, res.lips.size(), res.ms / 1000.0])
	if a.has("out"):
		var f := FileAccess.open(String(a.out), FileAccess.WRITE)
		f.store_string(JSON.stringify(res))
		f.close()
	quit(0)
