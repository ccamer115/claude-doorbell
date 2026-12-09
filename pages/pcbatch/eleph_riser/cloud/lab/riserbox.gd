extends "res://tests/v68/edgecaps/probe_eleph_68.gd"
## RISER LAB (cloud only): which collider piece carries the bay -> platform riser; its glTF-frame box (world = glTF frame here) for "needs".
func _run() -> void:
	var sv := _standin(Vector3.ZERO)
	var v: StaticBody3D = sv[0]
	await physics_frame
	for c in v.get_children():
		if c is CollisionShape3D and (c as CollisionShape3D).shape is ConvexPolygonShape3D:
			var pts: PackedVector3Array = ((c as CollisionShape3D).shape as ConvexPolygonShape3D).points
			var gx: Transform3D = (c as CollisionShape3D).global_transform
			var bb := AABB(gx * pts[0], Vector3.ZERO)
			for p in pts:
				bb = bb.expand(gx * p)
			for probe in [Vector3(0, 1.55, -1.70), Vector3(3.0, 1.55, -1.70), Vector3(-3.0, 1.55, -1.70), Vector3(4.3, 1.55, -1.70), Vector3(-4.3, 1.55, -1.70), Vector3(0, 1.45, -2.2)]:
				if bb.grow(0.0005).has_point(probe):
					# is the probe inside the convex itself? test with a point query
					var q := PhysicsPointQueryParameters3D.new()
					q.position = probe
					q.collision_mask = 4
					var inside := false
					for r in root.get_world_3d().direct_space_state.intersect_point(q, 32):
						if r.collider == v and int(r.shape) == c.get_index() - 0:
							inside = true
					print("PIECE %s n%d contains-box %s: lo %s hi %s" % [c.name, pts.size(), str(probe), str(bb.position.snapped(Vector3.ONE * 0.0001)), str(bb.end.snapped(Vector3.ONE * 0.0001))])
	quit(0)
