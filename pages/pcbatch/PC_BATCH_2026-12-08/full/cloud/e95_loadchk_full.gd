extends SceneTree
## 95e: the shipped loader (E2 package edgecaps.gd 7382a40e) reads the 95e cap file onto a stand-in Rear95Ramp body; prints each cylinder's
## radius, height and transform in the body's frame so they can be compared with the lab dump. Fiction (a video game).
func _initialize() -> void:
	var L = load("res://tests/v68/edgecaps/ecl_full.gd")
	var root := Node3D.new()
	root.name = "PelicanCrashSiteV66"
	get_root().add_child(root)
	var b := StaticBody3D.new()
	b.name = "Rear95Ramp"
	b.collision_layer = 512
	root.add_child(b)
	var n: int = L.apply(root, String(OS.get_cmdline_user_args()[0]))
	var ncy := 0
	for c in b.get_children():
		if c is CollisionShape3D and c.shape is CylinderShape3D:
			ncy += 1
			var t: Transform3D = c.transform
			print("CYL r %.4f h %.4f o %s y %s" % [c.shape.radius, c.shape.height, str(t.origin.snapped(Vector3.ONE * 0.0001)), str(t.basis.y.snapped(Vector3.ONE * 0.0001))])
	print("LOADCHK: apply() added %d caps, %d cylinders, refused %s" % [n, ncy, str(L.refused)])
	quit()
