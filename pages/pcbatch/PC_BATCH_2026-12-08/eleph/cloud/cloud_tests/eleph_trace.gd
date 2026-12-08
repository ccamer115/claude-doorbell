extends "res://tests/v68/edgecaps/probe_eleph_68.gd"
## debug only (not shipped): trace the 8 walk-ins toward one pose; args pose=x,y,z,h ground=g. Fiction: a video game.
func _run() -> void:
	for x in OS.get_cmdline_user_args():
		var kv := x.split("=", true, 1)
		if kv.size() == 2:
			a[kv[0]] = kv[1]
	ground = StaticBody3D.new()
	ground.collision_layer = 1
	ground.collision_mask = 0
	var gcs := CollisionShape3D.new()
	var gb := BoxShape3D.new()
	gb.size = Vector3(120, 2, 120)
	gcs.shape = gb
	gcs.position.y = -1.0
	ground.add_child(gcs)
	root.add_child(ground)
	var g := float(a.get("ground", "0.03"))
	ground.position.y = g
	var sv := _standin(Vector3.ZERO)
	var v: StaticBody3D = sv[0]
	TW.build(v)
	print("TRACE caps ", EC.vehicle_caps(v))
	for k in 3:
		await physics_frame
	var c := String(a.get("pose", "-9.37,0.03,11.47,1.9")).split(",")
	var at := Vector3(float(c[0]), float(c[1]), float(c[2]))
	var h := float(c[3])
	var bs := []
	for k8 in 8:
		var an := deg_to_rad(k8 * 45.0)
		var p0 := at + Vector3(cos(an), 0, sin(an)) * 1.2
		var f := _floor(p0.x, p0.z, at.y + 1.0)
		if f.x == INF or not _clear(f, h):
			print("TRACE dir %d: no start (floor %s)" % [k8 * 45, str(f)])
			continue
		var bc := _body(f + Vector3(0, LIFT, 0), h)
		bs.append([bc[0], bc[1], k8 * 45, []])
	for k in 6:
		for e in bs:
			PT.tick(e[0], Vector3.ZERO, e[1])
		await physics_frame
	for k in 150:
		for e in bs:
			var b: CharacterBody3D = e[0]
			var d := Vector3(at.x - b.global_position.x, 0, at.z - b.global_position.z)
			var p_before := b.global_position
			PT.tick(b, d.normalized() * (4.5 if h > 1.5 else 2.4) if d.length() >= 0.05 else Vector3.ZERO, e[1])
			var tl := []
			for ci in b.get_slide_collision_count():
				var kc: KinematicCollision3D = b.get_slide_collision(ci)
				var co = kc.get_collider()
				var own = co.shape_owner_get_owner(co.shape_find_owner(kc.get_collider_shape_index())) if co is CollisionObject3D else null
				tl.append("%s n%s at %s" % [own.name if own else str(co), str(kc.get_normal().snapped(Vector3.ONE * 0.01)), str(kc.get_position().snapped(Vector3.ONE * 0.01))])
			(e[3] as Array).append("t%d %s -> %s floor %s %s" % [k, str(p_before.snapped(Vector3.ONE * 0.01)), str(b.global_position.snapped(Vector3.ONE * 0.01)), b.is_on_floor(), str(tl)])
		await physics_frame
	for e in bs:
		var b: CharacterBody3D = e[0]
		print("TRACE dir %d end %s" % [e[2], str(b.global_position.snapped(Vector3.ONE * 0.01))])
		if b.global_position.y < g - 0.05 or String(a.get("all", "0")) == "1":
			var L: Array = e[3]
			var first := -1
			for i in L.size():
				if first < 0 and String(L[i]).contains("-> (") :
					pass
			for i in L.size():
				print("   ", L[i])
	quit()
