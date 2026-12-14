extends SceneTree
# Cloud rig only (U9): stand-in soldier bodies with named parts (Hips Torso Head ArmL ArmR LegL LegR Hand) as boxes. Fiction: a video game.
func _initialize() -> void:
	var parts := {"Hips": [Vector3(0, 0.95, 0), Vector3(0.36, 0.2, 0.22)], "Torso": [Vector3(0, 1.3, 0), Vector3(0.44, 0.5, 0.26)],
		"Head": [Vector3(0, 1.68, 0), Vector3(0.22, 0.26, 0.24)], "ArmL": [Vector3(0.3, 1.25, 0), Vector3(0.12, 0.6, 0.12)],
		"ArmR": [Vector3(-0.3, 1.25, 0), Vector3(0.12, 0.6, 0.12)], "LegL": [Vector3(0.12, 0.45, 0), Vector3(0.15, 0.9, 0.15)],
		"LegR": [Vector3(-0.12, 0.45, 0), Vector3(0.15, 0.9, 0.15)], "Hand": [Vector3(-0.3, 1.0, 0.2), Vector3(0.08, 0.08, 0.08)]}
	for p in OS.get_cmdline_user_args():
		var root := Node3D.new()
		root.name = "Root"
		for pn in parts:
			var mi := MeshInstance3D.new()
			mi.name = pn
			var bm := BoxMesh.new()
			bm.size = parts[pn][1]
			mi.mesh = bm
			mi.position = parts[pn][0]
			root.add_child(mi)
			mi.owner = root
		var doc := GLTFDocument.new()
		var st := GLTFState.new()
		doc.append_from_scene(root, st)
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(p).get_base_dir())
		print(p, " ", doc.write_to_filesystem(st, p))
	quit()
