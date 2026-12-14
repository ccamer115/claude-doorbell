extends SceneTree
func _initialize() -> void:
	for p in OS.get_cmdline_user_args():
		var root := Node3D.new()
		root.name = "Root"
		var sk := Skeleton3D.new()
		sk.name = "Skeleton3D"
		root.add_child(sk)
		sk.owner = root
		sk.add_bone("Hips")
		var mi := MeshInstance3D.new()
		mi.name = "Body"
		var bm := BoxMesh.new()
		bm.size = Vector3(0.5, 1.8, 0.3)
		mi.mesh = bm
		sk.add_child(mi)
		mi.owner = root
		var doc := GLTFDocument.new()
		var st := GLTFState.new()
		doc.append_from_scene(root, st)
		DirAccess.make_dir_recursive_absolute(p.get_base_dir())
		print(p, " ", doc.write_to_filesystem(st, p))
	quit()
