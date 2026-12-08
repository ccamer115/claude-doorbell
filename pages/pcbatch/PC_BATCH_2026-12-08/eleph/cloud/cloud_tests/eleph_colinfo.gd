extends SceneTree
## debug: print the stand-in's Col<n> pieces (vehicle frame = model frame after the PI turn) whose box is near a point. Test code only.
const SI := preload("res://tests/v68/edgecaps/eleph_standin.gd")
func _initialize() -> void:
	var s := StaticBody3D.new()
	s.set_script(SI)
	root.add_child(s)
	s.build_cols("res://assets/official/UNSC/vehicles/n21_final_2026-11-24/elephant/vdmg01_r2_collision/M313_Elephant_R5d_COLLISION.glb")
	var q := Vector3(-5.88, 0.6, -12.55)
	for a in OS.get_cmdline_user_args():
		if a.begins_with("at="):
			var c := a.substr(3).split(",")
			q = Vector3(float(c[0]), float(c[1]), float(c[2]))
	var X := Transform3D(Basis(Vector3.UP, PI), Vector3.ZERO)   # the probe's turn: model frame = world
	for c in s.get_children():
		if c is CollisionShape3D:
			var pts: PackedVector3Array = ((c as CollisionShape3D).shape as ConvexPolygonShape3D).points
			var w := []
			var bb := AABB(X * (c.transform * pts[0]), Vector3.ZERO)
			for p in pts:
				var wp: Vector3 = X * (c.transform * p)
				bb = bb.expand(wp)
				w.append(wp.snapped(Vector3.ONE * 0.001))
			if bb.grow(0.15).has_point(q):
				print("COL %s box %s .. %s n %d" % [c.name, str(bb.position.snapped(Vector3.ONE * 0.001)), str(bb.end.snapped(Vector3.ONE * 0.001)), pts.size()])
				w.sort_custom(func(a, b): return a.z < b.z)
				print("   ", str(w.slice(0, 24)))
	quit()
