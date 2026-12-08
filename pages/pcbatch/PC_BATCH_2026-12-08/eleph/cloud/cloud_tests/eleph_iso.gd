extends "res://tests/v68/edgecaps/probe_eleph_68.gd"
## debug only (not shipped): 8 fresh bodies at a stop, 30 ticks each, with only some stand-in pieces kept (keep=Col56,Col48 or all); args at=, h=, ground=. Fiction: a video game.
func _run() -> void:
	for x in OS.get_cmdline_user_args():
		var kv := x.split("=", true, 1)
		if kv.size() == 2:
			a[kv[0]] = kv[1]
	ground = StaticBody3D.new()
	ground.collision_layer = 1
	var gcs := CollisionShape3D.new()
	var gb := BoxShape3D.new()
	gb.size = Vector3(120, 2, 120)
	gcs.shape = gb
	gcs.position.y = -1.0
	ground.add_child(gcs)
	root.add_child(ground)
	ground.position.y = float(a.get("ground", "0.03"))
	var sv := _standin(Vector3.ZERO)
	var v: StaticBody3D = sv[0]
	TW.build(v)
	EC.vehicle_caps(v)
	var keep := String(a.get("keep", "all"))
	if keep != "all":
		var ks := keep.split(",")
		for ch in v.get_children():
			if ch is CollisionShape3D and not ks.has(String(ch.name)):
				ch.queue_free()
		for ch in v.get_children():
			if ch is StaticBody3D and not ks.has(String(ch.name)):
				ch.queue_free()
	if a.has("wall"):
		var wb := StaticBody3D.new()
		wb.collision_layer = 4
		var wcs := CollisionShape3D.new()
		var bx := BoxShape3D.new()
		bx.size = Vector3(1.0, float(a.get("wallh", "3")), 10.0)
		wcs.shape = bx
		wb.add_child(wcs)
		root.add_child(wb)
		wb.rotation.y = deg_to_rad(float(a.get("wallrot", "0")))
		wb.global_position = Vector3(float(a.wall) + 0.5, float(a.get("wally", "1.5")), -12.42)
	for k in 3:
		await physics_frame
	var c := String(a.get("at", "-6.24,0.03,-12.42")).split(",")
	var at := Vector3(float(c[0]), float(c[1]), float(c[2]))
	var h := float(a.get("h", "1.15"))
	var spd := 4.5 if h > 1.5 else 2.4
	var bs := []
	for k8 in 8:
		var an := deg_to_rad(k8 * 45.0)
		var bc := _body(at, h)
		bs.append([bc[0], bc[1], Vector3(cos(an), 0, sin(an)) * spd])
	var tr := int(a.get("trace", "-1"))
	for k in 30:
		for e in bs:
			PT.tick(e[0], e[2], e[1])
		if tr >= 0:
			var b: CharacterBody3D = bs[tr / 45][0]
			var tl := []
			for ci in b.get_slide_collision_count():
				var kc: KinematicCollision3D = b.get_slide_collision(ci)
				tl.append("%s n%s at %s d%.4f" % [str(kc.get_collider()), str(kc.get_normal().snapped(Vector3.ONE * 0.001)), str(kc.get_position().snapped(Vector3.ONE * 0.001)), kc.get_depth()])
			print("TR t%d pos %s vel %s floor %s wall %s %s" % [k, str(b.global_position.snapped(Vector3.ONE * 0.0001)), str(b.velocity.snapped(Vector3.ONE * 0.01)), b.is_on_floor(), b.is_on_wall(), str(tl)])
		await physics_frame
	var s := ""
	for k8 in 8:
		s += "%d:%.2f " % [k8 * 45, (bs[k8][0] as Node3D).global_position.distance_to(at)]
	print("ISO keep=%s ground %s: %s" % [keep, a.get("ground", "0.03"), s])
	quit()
