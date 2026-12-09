extends "res://tests/v68/edgecaps/probe_eleph_68.gd"
## RISER LAB (cloud only): measure the bay -> platform riser on the stand-in with the caps file (rays), model frame.
func _run() -> void:
	ground = StaticBody3D.new()
	var gcs := CollisionShape3D.new()
	var gb := BoxShape3D.new()
	gb.size = Vector3(120, 2, 120)
	gcs.shape = gb
	gcs.position.y = -1.0
	ground.add_child(gcs)
	root.add_child(ground)
	var sv := _standin(Vector3.ZERO)
	var v: StaticBody3D = sv[0]
	TW.build(v)
	EC.vehicle_caps(v)
	await physics_frame
	await physics_frame
	var ss := root.get_world_3d().direct_space_state
	# x extent of the rear riser (fine), the side risers (rays along x at y 1.54), the platform top extent (z)
	var xs := []
	for k in range(380, 460):
		var x := k / 100.0
		for sg in [-1.0, 1.0]:
			var q := PhysicsRayQueryParameters3D.create(Vector3(sg * x, 1.53, -3.0), Vector3(sg * x, 1.53, -1.0), MASK)
			var r := ss.intersect_ray(q)
			if not r.is_empty(): xs.append(sg * x)
	xs.sort()
	print("RISER rear face x from %.2f to %.2f (hits %d)" % [xs[0], xs[-1], xs.size()])
	for z10 in range(-15, 120, 5):
		var z := z10 / 10.0
		var row := []
		for sg in [-1.0, 1.0]:
			var q2 := PhysicsRayQueryParameters3D.create(Vector3(sg * 6.0, 1.53, z), Vector3(0, 1.53, z), MASK)
			var r2 := ss.intersect_ray(q2)
			row.append(("x %.3f n %s" % [r2.position.x, str((r2.normal as Vector3).snapped(Vector3.ONE * 0.01))]) if not r2.is_empty() else "-")
		var top := _floor(0.0, z, 2.5)
		print("SIDE z %.1f: from -x %s | from +x %s | floor at x 0: %s" % [z, row[0], row[1], str(top)])
	quit(0)
