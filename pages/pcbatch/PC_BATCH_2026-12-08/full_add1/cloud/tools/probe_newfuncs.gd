func _rectdist(p: Vector3, r: Array) -> float:   # ADD1: plan distance from p to the drawn outline r[6] (x, z pairs; 0 inside)
	var q := Vector2(p.x, p.z)
	var poly := PackedVector2Array()
	var o: Array = r[6]
	for i in o.size() / 2:
		poly.append(Vector2(float(o[i * 2]), float(o[i * 2 + 1])))
	if Geometry2D.is_point_in_polygon(q, poly):
		return 0.0
	var best := INF
	for i in poly.size():
		best = minf(best, q.distance_to(Geometry2D.get_closest_point_to_segment(q, poly[i], poly[(i + 1) % poly.size()])))
	return best


## ADD1 POSTS: bodies walk at each drawn pillar / post (all at once, 150 ticks); per object: [walk-ins, touched (< 0.40 m), went in (< 0.30 m), closest];
## distance = from the capsule's axis segment to the drawn box
func _posts(g: float) -> Array:
	var bs := []
	for oi in DRAWN.size():
		var r: Array = DRAWN[oi]
		var c := Vector3((float(r[1]) + float(r[2])) / 2.0, g, (float(r[3]) + float(r[4])) / 2.0)
		for h in ([1.9, 1.15] if String(r[0]).begins_with("pillar") else [1.9]):
			for k16 in 16:
				var an := deg_to_rad(k16 * 22.5)
				var p0 := c + Vector3(cos(an), 0, sin(an)) * 1.8
				var f := _floor(p0.x, p0.z, g + 1.0)
				if f.x == INF or not _clear(f, h):
					continue
				var bc := _body(f + Vector3(0, LIFT, 0), h)
				bs.append([bc[0], bc[1], c, h, oi, 9.0])
	for k in 6:
		for e in bs:
			PT.tick(e[0], Vector3.ZERO, e[1])
		await physics_frame
	for k in 150:
		for e in bs:
			var b: CharacterBody3D = e[0]
			var d := Vector3((e[2] as Vector3).x - b.global_position.x, 0, (e[2] as Vector3).z - b.global_position.z)
			PT.tick(b, d.normalized() * (4.5 if float(e[3]) > 1.5 else 2.4) if d.length() >= 0.05 else Vector3.ZERO, e[1])
		await physics_frame
		for e in bs:   # the capsule's axis segment to the drawn box (plan rect, bottom y up): a crouched head may tuck under a pillar's foot (0.99 m)
			var q: Vector3 = (e[0] as Node3D).global_position
			var dy := maxf(0.0, float(DRAWN[int(e[4])][5]) - (q.y + float(e[3]) - 0.35))
			e[5] = minf(float(e[5]), sqrt(pow(_rectdist(q, DRAWN[int(e[4])]), 2.0) + dy * dy))
	var out := []
	for oi in DRAWN.size():
		out.append([0, 0, 0, 9.0])
	for e in bs:
		var o: Array = out[int(e[4])]
		o[0] += 1
		if float(e[5]) < 0.40:
			o[1] += 1
		if float(e[5]) < 0.30:
			o[2] += 1
		o[3] = minf(float(o[3]), float(e[5]))
		(e[0] as Node).queue_free()
	await physics_frame
	return out


## ADD1 REAR: the spots a body fits on a 0.3 m grid round both rear corners, standing and crouched, as WALKIN poses [x, y, z, h]
func _rear_spots(g: float) -> Array:
	var out := []
	for t in [-1.0, 1.0]:
		for ix in 13:
			for iz in 11:
				var x: float = t * (6.0 + 0.3 * ix)
				var z := -14.4 + 0.3 * iz
				var f := _floor(x, z, g + 1.0)
				if f.x == INF:
					continue
				for h in [1.9, 1.15]:
					if _clear(f, h):
						out.append([f.x, f.y, f.z, h])
	return out


## ADD1 JAMB: the aft jamb pieces' lowest points (vehicle frame y = world y: the stand-in turns about y only), found by their boxes in cb
func _jamb_low(v: Node, cb: Array) -> Array:
	var out := []
	for bx in JAMBS:
		var w := _want(v, bx)
		var hit: CollisionShape3D = null
		for c in cb:
			if (c[0] as AABB).position.distance_to(w.position) < 0.005 and (c[0] as AABB).end.distance_to(w.end) < 0.005:
				hit = c[1]
		if hit == null:
			out.append(INF)
			continue
		var lo := INF
		for p in (hit.shape as ConvexPolygonShape3D).points:
			lo = minf(lo, (hit.transform * p).y)
		out.append(lo)
	return out


