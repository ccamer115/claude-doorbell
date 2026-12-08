extends SceneTree
## ADD1 cloud lab: what a body at each pose overlaps (capsule r 0.35, h; bottom at the pose y): the stand-in + toe wedge + edgecaps vehicle_caps, box ground at gy.
## args: gy=<ground y> poses=x,y,z,h;x,y,z,h ...
const EC := preload("res://fps/v68/edgecaps/edgecaps.gd")
const TW := preload("res://fps/v66/elephantfix/toewedge.gd")
const SI := preload("res://tests/v68/edgecaps/eleph_standin.gd")
const COL := "res://assets/official/UNSC/vehicles/n21_final_2026-11-24/elephant/vdmg01_r2_collision/M313_Elephant_R5d_COLLISION.glb"
func _initialize() -> void:
	_run.call_deferred()
func _run() -> void:
	var a := {}
	for x in OS.get_cmdline_user_args():
		var kv := x.split("=", true, 1)
		if kv.size() == 2: a[kv[0]] = kv[1]
	var g := StaticBody3D.new()
	var gcs := CollisionShape3D.new()
	var gb := BoxShape3D.new()
	gb.size = Vector3(120, 2, 120)
	gcs.shape = gb
	gcs.position.y = -1.0 + float(a.get("gy", "0"))
	g.add_child(gcs)
	root.add_child(g)
	var s := StaticBody3D.new()
	s.set_script(SI)
	root.add_child(s)
	s.global_transform = Transform3D(Basis(Vector3.UP, PI), Vector3.ZERO)
	s.build_cols(COL)
	TW.build(s)
	EC.vehicle_caps(s)
	for k in 3:
		await physics_frame
	var ss := root.get_world_3d().direct_space_state
	for ps in String(a.get("poses", "")).split(";"):
		var v := ps.split(",")
		var p := Vector3(float(v[0]), float(v[1]), float(v[2]))
		var h := float(v[3])
		var q := PhysicsShapeQueryParameters3D.new()
		var cap := CapsuleShape3D.new()
		cap.radius = 0.35
		cap.height = h
		q.shape = cap
		q.collision_mask = 1 | 4 | 512
		q.transform = Transform3D(Basis.IDENTITY, p + Vector3(0, h / 2.0, 0))
		q.margin = 0.0
		var hits := ss.intersect_shape(q, 32)
		var out := []
		for r in hits:
			var co = r.collider
			var own = co.shape_owner_get_owner(co.shape_find_owner(r.shape)) if co is CollisionObject3D else null
			# depth: push the capsule out along +-x, +-z, +y in 2 mm steps until clear of this shape alone is costly; report the rest info instead
			var nm: String = own.name if own else str(co)
			var bb := ""
			if own is CollisionShape3D and (own as CollisionShape3D).shape is ConvexPolygonShape3D:
				var cs := own as CollisionShape3D
				var w := cs.global_transform
				var box := AABB(w * (cs.shape as ConvexPolygonShape3D).points[0], Vector3.ZERO)
				for pt in (cs.shape as ConvexPolygonShape3D).points:
					box = box.expand(w * pt)
				bb = " box %s..%s" % [str(box.position.snapped(Vector3.ONE * 0.01)), str(box.end.snapped(Vector3.ONE * 0.01))]
			out.append(nm + bb)
		var pts := ss.collide_shape(q, 32)
		var deep := 0.0
		for i in range(0, pts.size(), 2):
			deep = maxf(deep, (pts[i] as Vector3).distance_to(pts[i + 1]))
		print("WHY %s h %.2f: overlaps %d (deepest contact pair %.3f m): %s" % [str(p), h, hits.size(), deep, "; ".join(PackedStringArray(out))])
	quit()
