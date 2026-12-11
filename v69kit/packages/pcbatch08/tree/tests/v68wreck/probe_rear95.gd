extends SceneTree
## #95 REAR BAY (Costa 23:54Z: "I couldn't get into the rear bay ... invisible wall, even if I crouched"): colliders in the rear bay + 5 crouch lines in from outside the open rear. Was: mouth diagnosis (Claude2 L0, 5 Dec 2026). Fiction: a video game. Test code only. WINDOWED. The played desert row + the env the run gives
## (REACH_PELSITE_WRECK95_V66=on). Along the g95 crawl line where every green line stalled (start 1570.4,1306.9 -> stall 1564.0,1306.1, heading on to the bay),
## every 0.25 m for 12 m: the ground (ray down, everything that collides with the player), the roof (ray up from 0.05 m over that ground: the first hit and its
## collider), so the headroom a crouched player (1.15 m capsule, r 0.35) has; and a crouched-capsule shape test standing there (blocked / the collider).
##   MOUTH95 d=<m> ground <y> roof <m> (<collider>) fits_crouched <bool> capsule_hits <n> (<collider>)
## Stills (SHOT dir): eye-height view along the line from 3 m behind the stall, a side view, a top view.
var game


func _initialize() -> void:
	var menu = JSON.parse_string(FileAccess.get_file_as_string("res://data/ui/tests_menu_v59.json"))
	var env := _row_env(menu, "v66_desert_play_medium")
	for k in env:
		if OS.get_environment(k) == "":
			OS.set_environment(k, str(env[k]))
	root.size = Vector2i(1280, 720)
	game = (load("res://fps/scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(game)
	create_timer(600.0).timeout.connect(func(): print("REAR95: FAIL watchdog"); quit(3))
	_run.call_deferred()


func _row_env(o, id: String) -> Dictionary:
	if o is Dictionary:
		if String(o.get("id", "")) == id:
			return o.get("env", {})
		for x in o.values():
			var r := _row_env(x, id)
			if not r.is_empty():
				return r
	elif o is Array:
		for x in o:
			var r := _row_env(x, id)
			if not r.is_empty():
				return r
	return {}


func _f(n: int) -> void:
	for i in n:
		await process_frame


func _coll_name(h: Dictionary) -> String:
	if h.is_empty():
		return "-"
	var c = h.get("collider")
	if c is Node:
		return "%s/%s" % [String((c as Node).get_parent().name) if (c as Node).get_parent() != null else "", String((c as Node).name)]
	return str(c)


func _shape_name(h: Dictionary) -> String:
	var c = h.get("collider")
	if not (c is CollisionObject3D):
		return "-"
	var co := c as CollisionObject3D
	var sid := int(h.get("shape", 0))
	var ow := co.shape_find_owner(sid)
	var sh: Shape3D = co.shape_owner_get_shape(ow, 0) if ow >= 0 else null
	var on: Object = co.shape_owner_get_owner(ow) if ow >= 0 else null
	return "%s | owner %s | %s%s | layer %d" % [str(co.get_path()), str((on as Node).name) if on is Node else "-", sh.get_class() if sh != null else "-", (" %s" % str((sh as BoxShape3D).size)) if sh is BoxShape3D else (" %d faces" % int((sh as ConcavePolygonShape3D).get_faces().size() / 3.0) if sh is ConcavePolygonShape3D else ""), co.collision_layer]


func _run() -> void:
	var LS = load("res://client/v60/loadscreen/loadscreen.gd") if ResourceLoader.exists("res://client/v60/loadscreen/loadscreen.gd") else null
	await _f(20)
	var w := 0.0
	while LS != null and LS.active() and w < 180.0:
		await create_timer(0.5, true, false, true).timeout
		w += 0.5
	load("res://tests/v66common/unpause_v66.gd").unpause(game)
	await _f(120)
	var site: Node3D = root.find_child("PelicanCrashSiteV66", true, false) as Node3D
	var hn: Node3D = site.get_node_or_null("hull") as Node3D if site != null else null
	if hn == null:
		print("REAR95: FAIL no hull")
		quit(1)
		return
	var T = load("res://sim/v66/desert/terrain.gd")
	var hx := hn.global_transform
	var mid: Vector3 = hx * Vector3(0, 0, -14.0)
	game.player.global_position = Vector3(mid.x, float(T.height_at(mid.x, mid.z)) + 1.0, mid.z)   # setup: ground collision is built around watched bodies
	await _f(120)
	preload("res://tests/v68/edgecaps/edge_dump.gd").dump(root.get_world_3d(), hx * Vector3(-1.5, 1.0, -8.5), Vector3(15, 8, 15), "user://edgecaps_95_%s.json" % OS.get_environment("REACH_EDGECAPS_V68"), "95_rear_bay_caps_" + OS.get_environment("REACH_EDGECAPS_V68"))   # EDGECAPS_V68 (fold copy only): colliders round where the ramp meets the bay floor
	var space := root.get_world_3d().direct_space_state
	var mask := int(game.player.collision_mask)
	var ex: Array = [game.player.get_rid()]
	# 1) every collider in the rear bay box (hull frame x -3..3, y -1..5, z -22..-4)
	var box := BoxShape3D.new()
	box.size = Vector3(6.0, 6.0, 18.0)
	var bq := PhysicsShapeQueryParameters3D.new()
	bq.shape = box
	bq.collision_mask = 0xFFFFFFFF
	bq.exclude = ex
	bq.transform = Transform3D(hx.basis.orthonormalized(), hx * Vector3(0, 2.0, -13.0))
	var seen := {}
	for h in space.intersect_shape(bq, 64):
		var k := _shape_name(h)
		if not seen.has(k):
			seen[k] = true
			print("REAR95-COLLIDER %s" % k)
	# 2) crouch lines from outside the rear opening into the bay (hull frame, along +z)
	var cap := CapsuleShape3D.new()
	cap.radius = 0.35
	cap.height = 1.15
	var reached := 0
	var lines := 0
	for x0 in [-2.25, -1.75, -1.5, -1.25, -1.0]:   # the open rear bay runs x -3..-0.5 in hull frame (drawn LOD0 scan); x 0..+1.5 is the tail chunk
		lines += 1
		var p: Vector3 = hx * Vector3(x0, 0, -24.0)
		p.y = float(T.height_at(p.x, p.z))
		var dir: Vector3 = (hx.basis * Vector3(0, 0, 1)).normalized()
		dir.y = 0.0
		dir = dir.normalized()
		var why := "reached"
		var deepest := -24.0
		for k in 96:
			var q: Vector3 = p + dir * 0.25
			var rd := PhysicsRayQueryParameters3D.create(Vector3(q.x, p.y + 0.6, q.z), Vector3(q.x, p.y - 3.0, q.z), mask, ex)
			var hd := space.intersect_ray(rd)
			var fy: float = (hd.position as Vector3).y if not hd.is_empty() else float(T.height_at(q.x, q.z))
			if fy - p.y > 0.3:
				why = "ledge %.2f m at hull frame %s (%s)" % [fy - p.y, str(hx.affine_inverse() * Vector3(q.x, fy, q.z)), _shape_name(hd)]
				break
			var sq := PhysicsShapeQueryParameters3D.new()
			sq.shape = cap
			sq.collision_mask = mask
			sq.exclude = ex
			sq.transform = Transform3D(Basis(), Vector3(q.x, fy + 0.06 + 0.575, q.z))
			var hits := space.intersect_shape(sq, 2)
			if not hits.is_empty():
				var ri := space.get_rest_info(sq)
				why = "capsule hits %s at hull frame %s" % [_shape_name(hits[0]), str(hx.affine_inverse() * (ri.point as Vector3)) if not ri.is_empty() else "-"]
				break
			p = Vector3(q.x, fy, q.z)
			deepest = (hx.affine_inverse() * p).z
			if deepest >= -8.0:
				break
		var ok := deepest >= -8.0
		if ok:
			reached += 1
		print("REAR95-LINE x %+.2f: got to hull z %.2f (bay = z >= -8), %s" % [x0, deepest, why if not ok else "reached"])
	# 3) the real player (Infantry controller, its own capsule, floor angle and snap): crouched, holding forward for 9 s from hull z -19 along +z
	var walked := 0
	for x0 in [-2.25, -1.75, -1.5, -1.25, -1.0]:
		var st: Vector3 = hx * Vector3(x0, 0, -19.0)
		st.y = float(T.height_at(st.x, st.z)) + 0.4
		var wd: Vector3 = (hx.basis * Vector3(0, 0, 1))
		wd.y = 0.0
		wd = wd.normalized()
		game.player.global_position = st
		game.player.velocity = Vector3.ZERO
		game.player.rotation.y = atan2(-wd.x, -wd.z)
		game.qa_mode = true
		game.test_command = {"move": Vector2(0, -1), "lower": true}
		var deep := -19.0
		var last_hit := "-"
		for k in 540:
			await physics_frame
			game.player.rotation.y = atan2(-wd.x, -wd.z)
			var hz: Vector3 = hx.affine_inverse() * game.player.global_position
			deep = maxf(deep, hz.z)
			if x0 == -1.25 and OS.get_environment("SHOT") != "" and k % 45 == 0:   # the player's own eye along the middle line, every 0.75 s
				DirAccess.make_dir_recursive_absolute(OS.get_environment("SHOT"))
				root.get_texture().get_image().save_png(OS.get_environment("SHOT") + "/walk_eye_%03d_z%+.1f.png" % [k, hz.z])
			for i in game.player.get_slide_collision_count():
				var sc: KinematicCollision3D = game.player.get_slide_collision(i)
				if absf(sc.get_normal().y) < 0.6 and sc.get_collider() is Node:
					last_hit = "%s at hull frame %s" % [str((sc.get_collider() as Node).get_path()).replace("/root/SpiritOfFireFPS/DesertGame/", ""), str(hx.affine_inverse() * sc.get_position())]
		game.test_command = {}
		var endp: Vector3 = hx.affine_inverse() * game.player.global_position
		var inn := deep >= -5.0
		if inn:
			walked += 1
		if inn:   # and back out: crouched first, then standing with jump held (no trap in the bay)
			for how in ["crouched", "jumping"]:
				var od: Vector3 = -wd
				game.player.rotation.y = atan2(-od.x, -od.z)
				game.test_command = {"move": Vector2(0, -1), "lower": how == "crouched", "jump": how == "jumping"}
				var outz := 99.0
				for k2 in 600:
					await physics_frame
					game.player.rotation.y = atan2(-od.x, -od.z)
					outz = minf(outz, (hx.affine_inverse() * game.player.global_position).z)
					if outz <= -14.0:
						break
				game.test_command = {}
				print("REAR95-OUT x %+.2f %s: got back to hull z %.2f (out = z <= -14): %s" % [x0, how, outz, "OUT" if outz <= -14.0 else "TRAPPED"])
				if outz <= -14.0:
					break
		print("REAR95-WALK x %+.2f: crouched %s, deepest hull z %.2f, end hull %s (bay = z >= -5: the cabin floor): %s; last wall touch %s" % [x0, str(game.player.crouched), deep, str(endp), "IN" if inn else "BLOCKED", last_hit])
	game.qa_mode = false
	print("REAR95-WALK: %d of 5 real crouched walks into the rear bay (rear95 %s, wreck95 %s, walk56 %s)" % [walked, OS.get_environment("REACH_PELSITE_REAR95_V68"), OS.get_environment("REACH_PELSITE_WRECK95_V66"), OS.get_environment("REACH_PELSITE_WALK56_V66")])
	var shot := OS.get_environment("SHOT")
	if shot != "":
		DirAccess.make_dir_recursive_absolute(shot)
		var cam := Camera3D.new()
		root.add_child(cam)
		cam.make_current()
		game.player.visible = false
		var e: Vector3 = hx * Vector3(-1.5, 0, -22.0)
		e.y = float(T.height_at(e.x, e.z)) + 0.9
		var l: Vector3 = hx * Vector3(-1.5, 0, -8.0)
		l.y = e.y
		cam.global_position = e
		cam.look_at(l, Vector3.UP)
		await _f(20)
		root.get_texture().get_image().save_png(shot + "/rear95_crouch_eye.png")
		# a crouched eye (1.04 m) in the sand valley at the bay mouth, looking into the bay
		var m0: Vector3 = hx * Vector3(-1.25, 2.2, -10.0)   # under the roof (2.4-4 m here), over the sand mound (1.24)
		var fh := space.intersect_ray(PhysicsRayQueryParameters3D.create(m0, m0 + Vector3(0, -8, 0), mask, ex))
		var m: Vector3 = (fh.position as Vector3) + Vector3(0, 1.04, 0) if not fh.is_empty() else m0
		var mt: Vector3 = hx * Vector3(-1.25, 0, -2.0)
		mt.y = m.y - 0.3
		cam.global_position = m
		cam.look_at(mt, Vector3.UP)
		await _f(20)
		root.get_texture().get_image().save_png(shot + "/rear95_mouth_eye.png")
		print("REAR95 still %s/rear95_crouch_eye.png" % shot)
	print("REAR95: %d of %d crouch lines into the rear bay (wreck95 %s)" % [reached, lines, OS.get_environment("REACH_PELSITE_WRECK95_V66")])
	quit(0)
