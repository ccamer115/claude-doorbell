extends "res://tests/v68/edgecaps/probe_eleph_68.gd"
## debug only (not shipped): what a body's capsule overlaps at a pose; args at=x,y,z h=.. ground=g. Fiction: a video game.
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
	TW.build(sv[0])
	EC.vehicle_caps(sv[0])
	for k in 3:
		await physics_frame
	var c := String(a.get("at", "-6.24,0.03,-12.42")).split(",")
	var at := Vector3(float(c[0]), float(c[1]), float(c[2]))
	var h := float(a.get("h", "1.15"))
	for shrink in [0.0, 0.005, 0.02]:
		var q := PhysicsShapeQueryParameters3D.new()
		var cap := CapsuleShape3D.new()
		cap.radius = 0.35 - shrink
		cap.height = h - 2 * shrink
		q.shape = cap
		q.collision_mask = MASK
		q.margin = 0.0
		q.transform = Transform3D(Basis.IDENTITY, at + Vector3(0, h / 2.0, 0))
		var ss := root.get_world_3d().direct_space_state
		var hits := ss.intersect_shape(q, 16)
		var names := []
		for hh in hits:
			var co = hh.collider
			names.append(String((co as CollisionObject3D).shape_owner_get_owner((co as CollisionObject3D).shape_find_owner(hh.shape)).name) if co is CollisionObject3D else str(co))
		var pts := ss.collide_shape(q, 16)
		print("OVL shrink %.3f: %s contacts %s" % [shrink, str(names), str(pts.map(func(p): return (p as Vector3).snapped(Vector3.ONE * 0.001)))])
	quit()
