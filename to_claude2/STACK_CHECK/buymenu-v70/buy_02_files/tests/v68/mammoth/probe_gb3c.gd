extends SceneTree
## GB3c gauge: the rail-end catch. A capsule (the walk probe's body: 0.35 m, 1.9 m, Godot's own physics) that scrapes the sharp end of a rail
## panel while standing on the floor can lock: every way blocked but straight back, the floor reported as the only contact. The loader now
## puts a round post on each rail end (data key rail_posts). Red: REACH_MAMMOTH_RAIL_POSTS_CONTROL=off.
##   godot --headless --fixed-fps 60 --path . --script res://tests/v68/mammoth/probe_gb3c.gd -- out=<json> [dir=<asset dir>] [only=landing|sweep]
## 1. landing: the C-deck landing where probe_walk's bridge routes locked (131 of 134): 221 start spots 5 mm apart round the C to D rail's
##    lower end x 3 aims, each walked 20 ticks; locked = moved under 0.2 m. Gate: 0 (posts off: 6).
## 2. sweep: every rail end (296): a body set against it at 24 angles, 5 mm into it, slid along it for 3 ticks both ways, then 8 test moves
##    of 5 cm; locked = 6 or more of the 8 stopped dead by a contact facing up (the lock's mark: the floor blocks a level move). Gate: 0.
const W = preload("res://tests/v68/mammoth/gb_world.gd")
var m
var res := {"landing": {}, "sweep": {}, "fails": 0}


func _initialize() -> void:
	_run.call_deferred()


func _walker(at: Vector3) -> CharacterBody3D:
	return W.walker(root, at)


func _landing() -> void:
	var tgts := [Vector3(2.80, 23.40, 2.40), Vector3(3.0, 23.4, 2.45), Vector3(2.7, 23.4, 2.5)]
	var bodies := []
	var x := 2.50
	while x <= 2.56 + 1e-6:
		var z := 1.98
		while z <= 2.06 + 1e-6:
			for tgt in tgts: bodies.append({"b": null, "p": Vector3(x, 23.30, z), "t": tgt})
			z += 0.005
		x += 0.005
	# one body at a time: the walk probe's bodies meet this corner alone
	var locked := []
	for e in bodies:
		var b := _walker(e.p)
		await physics_frame
		var p0 := b.global_position
		for k in 20:
			var d: Vector3 = e.t - b.global_position
			d.y = 0
			var v := d.normalized() * 3.5
			b.velocity = Vector3(v.x, -0.5 if b.is_on_floor() else b.velocity.y - 9.8 / 60.0, v.z)
			b.move_and_slide()
			await physics_frame
		if Vector2(b.global_position.x - p0.x, b.global_position.z - p0.z).length() <= 0.2:
			locked.append([snappedf(e.p.x, 0.001), snappedf(e.p.z, 0.001), [e.t.x, e.t.z]])
		b.free()
	res.landing = {"tries": bodies.size(), "locked": locked.size(), "at": locked.slice(0, 10)}


func _posts() -> Array:
	# the rail ends, from the walk pieces themselves (the same rule the loader uses), so the red (no posts) sweeps the same places
	var out := []
	var stack: Array = [m]
	while not stack.is_empty():
		var n: Node = stack.pop_back()
		for c in n.get_children(): stack.append(c)
		if n is CollisionShape3D and String(n.name).ends_with("__rail") and n.shape is ConvexPolygonShape3D:
			var X: Transform3D = n.global_transform
			for p in m.rail_posts((n.shape as ConvexPolygonShape3D).points):
				out.append({"name": String(n.name), "c": X * (p[0] as Vector3), "r": float(p[1]), "h": float(p[2])})
	return out


func _sweep() -> void:
	var posts := _posts()
	var tries := 0
	var locked := []
	var standing := 0
	var B := 1200
	var all := []
	for pi in posts.size():
		var po: Dictionary = posts[pi]
		for ai in 24:
			var ang := deg_to_rad(ai * 15.0)
			var rad := Vector3(cos(ang), 0, sin(ang))
			all.append({"post": pi, "rad": rad, "pos": po.c + rad * (float(po.r) + 0.35 - 0.005) - Vector3(0, float(po.h) * 0.5 - 0.05, 0)})
	var i0 := 0
	while i0 < all.size():
		var batch: Array = all.slice(i0, i0 + B)
		i0 += B
		for e in batch:
			e.b = _walker(e.pos)
			e.y0 = (e.pos as Vector3).y
		for k in 6:   # settle onto whatever floor is there
			for e in batch:
				var b: CharacterBody3D = e.b
				b.velocity = Vector3(0, -0.5 if b.is_on_floor() else b.velocity.y - 9.8 / 60.0, 0)
				b.move_and_slide()
				for ci in b.get_slide_collision_count():
					var kc0 := b.get_slide_collision(ci)
					if kc0.get_normal().y > 0.7 and kc0.get_collider_shape() != null: e.on = String(kc0.get_collider_shape().name)
			await physics_frame
		for k in 6:   # slide along the end: 3 ticks one way, 3 the other
			for e in batch:
				var b: CharacterBody3D = e.b
				var tan: Vector3 = Vector3(-e.rad.z, 0, e.rad.x) * (1.0 if k < 3 else -1.0)
				var v: Vector3 = (tan - e.rad * 0.3).normalized() * 3.5
				b.velocity = Vector3(v.x, -0.5 if b.is_on_floor() else b.velocity.y - 9.8 / 60.0, v.z)
				b.move_and_slide()
			await physics_frame
		for e in batch:
			var b: CharacterBody3D = e.b
			var on := String(e.get("on", ""))
			if not b.is_on_floor() or absf(b.global_position.y - float(e.y0)) > 0.4 or not (on.ends_with("__floor") or on.ends_with("__stair") or on == "" and b.global_position.y < 0.2):
				b.free()
				continue   # no walkable floor beside this end (a stair's upper end over a well, the top of a ceiling under a flight): not a place a body stands
			standing += 1
			tries += 1
			var blocked := 0
			for d in 8:
				var a := deg_to_rad(d * 45.0)
				var kc := KinematicCollision3D.new()
				# the lock's mark: a level move stopped dead by a contact that faces up (the floor), not by the wall it touches
				if b.test_move(b.global_transform, Vector3(cos(a), 0, sin(a)) * 0.05, kc, 0.001, true, 4) and kc.get_travel().length() < 0.001 and kc.get_normal().y > 0.7: blocked += 1
			if blocked >= 6:
				locked.append([posts[e.post].name, snappedf(b.global_position.x, 0.01), snappedf(b.global_position.y, 0.01), snappedf(b.global_position.z, 0.01), blocked])
			b.free()
		await physics_frame
	res.sweep = {"rail_ends": posts.size(), "spots": all.size(), "standing": standing, "locked": locked.size(), "at": locked.slice(0, 12)}


func _run() -> void:
	var a := W.args()
	W.ground(root)
	m = W.mammoth(root, Transform3D.IDENTITY, String(a.get("dir", W.MG.DIR)))
	if m == null:
		print("GB3C: no Mammoth"); quit(2); return
	var off := OS.get_environment("REACH_MAMMOTH_RAIL_POSTS_CONTROL") == "off"
	res["posts"] = m.counts.get("posts", 0)
	res["control"] = "posts off" if off else ""
	print("GB3C: %d rail-end posts%s" % [res.posts, " (control: posts off)" if off else ""])
	for i in 3: await physics_frame
	var only := String(a.get("only", ""))
	if only == "" or only == "landing":
		await _landing()
		var ok: bool = int(res.landing.locked) == 0
		print("GB3C %s: C-deck landing, %d tries round the C to D rail end: %d locked %s" % ["PASS" if ok else "FAIL", res.landing.tries, res.landing.locked, JSON.stringify(res.landing.at)])
		if not ok: res.fails += 1
	if only == "" or only == "sweep":
		await _sweep()
		var ok2: bool = int(res.sweep.locked) == 0
		print("GB3C %s: every rail end (%d), %d spots standing: %d locked %s" % ["PASS" if ok2 else "FAIL", res.sweep.rail_ends, res.sweep.standing, res.sweep.locked, JSON.stringify(res.sweep.at)])
		if not ok2: res.fails += 1
	print("GB3C PROBE %s: %d fails%s" % ["PASS" if res.fails == 0 else "FAIL", res.fails, " (control run: posts off, fails wanted)" if off else ""])
	if a.has("out"):
		var f := FileAccess.open(String(a.out), FileAccess.WRITE)
		f.store_string(JSON.stringify(res, " "))
		f.close()
	quit(0 if res.fails == 0 else 1)
