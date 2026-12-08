extends "res://tests/v68/edgecaps/cocklab.gd"
## ADD5 lab: 8-direction test from poses on a grid round a craft-frame stop pose; prints the dead count and what the capsule touches.
## args: as cocklab + pose=x,y,z grid=<half-width m>,<step m> dy=<list> crouch=1|0
func _run() -> void:
	await _f(10)
	for n in root.find_children("CraftW1", "", true, false):
		if n.get("craft") != null and String(n.craft.actor_id) == "vulture":
			ab = n
	craft = ab.craft
	pl = game.player
	game.qa_mode = true
	var c := String(A.get("pose", "-0.368,5.201,-11.945")).split(",")
	var p0 := Vector3(float(c[0]), float(c[1]), float(c[2]))
	var g := String(A.get("grid", "0.02,0.01")).split(",")
	var hw := float(g[0])
	var stp := float(g[1])
	var dys := []
	for s in String(A.get("dy", "0")).split(":"):
		dys.append(float(s))
	var crouch: bool = A.get("crouch", "1") == "1"
	var n_lock := 0
	var n_all := 0
	var xs := []
	var v := -hw
	while v <= hw + 1e-6:
		xs.append(v)
		v += stp
	for dy in dys:
		for dx in xs:
			for dz in xs:
				var lp := p0 + Vector3(dx, dy, dz)
				game.test_command = {"lower": crouch}
				pl.global_position = _g(lp)
				pl.velocity = Vector3.ZERO
				ab.set_aboard(pl, ab.inside(pl.global_position))
				await physics_frame
				var touch := _touch(_g(lp), crouch)
				var d := await _dead8(_g(lp), crouch)
				n_all += 1
				if d >= 6: n_lock += 1
				print("POSE d (%+.3f, %+.3f, %+.3f) dead %d %s" % [dx, dy, dz, d, touch])
	print("POSE DONE %d of %d poses locked" % [n_lock, n_all])
	quit(0)


## shapes the capsule (at feet world w) overlaps, and how deep (bisection on a shrink of the radius / height)
func _touch(w: Vector3, crouch: bool) -> String:
	var h := 1.15 if crouch else 1.9
	var space := root.get_world_3d().direct_space_state
	var out := []
	for sh in [0.0]:
		var cap := CapsuleShape3D.new()
		cap.radius = 0.35
		cap.height = h
		var q := PhysicsShapeQueryParameters3D.new()
		q.shape = cap
		q.transform = Transform3D(craft.global_basis, w + craft.global_basis.y * (h / 2.0))
		q.collision_mask = 1 | 4 | 512
		q.margin = 0.0
		q.exclude = [pl.get_rid(), craft.get_rid()]
		for r in space.intersect_shape(q, 32):
			var co = r.collider
			var nm := String(co.name)
			var ow = co.shape_owner_get_owner(co.shape_find_owner(int(r.shape))) if co is CollisionObject3D else null
			if ow != null:
				nm += "/" + String(ow.name)
				if ow is CollisionShape3D and (ow as CollisionShape3D).shape is ConvexPolygonShape3D and A.get("bb", "0") == "1":
					var bb := AABB()
					var first := true
					for pt in ((ow as CollisionShape3D).shape as ConvexPolygonShape3D).points:
						var lp2: Vector3 = craft.to_local((ow as CollisionShape3D).global_transform * pt)
						bb = AABB(lp2, Vector3.ZERO) if first else bb.expand(lp2)
						first = false
					nm += "[x %.2f..%.2f y %.2f..%.2f z %.2f..%.2f]" % [bb.position.x, bb.end.x, bb.position.y, bb.end.y, bb.position.z, bb.end.z]
			# depth: shrink until free of this shape
			var lo := 0.0
			var hi := 0.2
			for it in 12:
				var mid := (lo + hi) / 2.0
				var c2 := CapsuleShape3D.new()
				c2.radius = 0.35 - mid
				c2.height = h - 2.0 * mid
				var q2 := PhysicsShapeQueryParameters3D.new()
				q2.shape = c2
				q2.transform = q.transform
				q2.collision_mask = q.collision_mask
				q2.margin = 0.0
				q2.exclude = q.exclude
				var hit := false
				for r2 in space.intersect_shape(q2, 32):
					if r2.collider == co and int(r2.shape) == int(r.shape): hit = true
				if hit: lo = mid
				else: hi = mid
			out.append("%s#%d %.1fmm" % [nm, int(r.shape), hi * 1000.0])
	return str(out)
