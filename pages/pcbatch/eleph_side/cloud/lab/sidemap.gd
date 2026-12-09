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
	for z in [-2.2, -2.0, -1.8, 9.15, 9.3, 9.45, 9.6, 9.75, 9.9, 10.0]:
		var row := []
		for x in [-6.1, -5.5, -4.8, -4.6, -4.0, 0.0, 4.0, 4.6, 4.8, 5.5, 6.1]:
			var f := _floor(x, z, 2.5)
			row.append("%.3f" % f.y if f.y != INF else "-")
		print("MAP z %.2f: %s" % [z, " ".join(PackedStringArray(row))])
	for z in [8.6, 8.8, 9.0, 9.2, 9.4, 9.6]:
		for sg in [-1.0, 1.0]:
			var q := PhysicsRayQueryParameters3D.create(Vector3(sg * 4.47, 1.53, z), Vector3(sg * 7.0, 1.53, z), MASK)
			var r := ss.intersect_ray(q)
			print("OUT z %.1f side %+d: %s" % [z, int(sg), ("x %.3f n %s %s" % [r.position.x, str((r.normal as Vector3).snapped(Vector3.ONE * 0.01)), str(r.collider.name)]) if not r.is_empty() else "-"])
	for x in [-4.0, 0.0, 4.0]:
		var q2 := PhysicsRayQueryParameters3D.create(Vector3(x, 1.53, 9.2), Vector3(x, 1.53, 12.0), MASK)
		var r2 := ss.intersect_ray(q2)
		print("BOW x %.1f: %s" % [x, ("z %.3f n %s %s" % [r2.position.z, str((r2.normal as Vector3).snapped(Vector3.ONE * 0.01)), str(r2.collider.name)]) if not r2.is_empty() else "-"])
	quit(0)
