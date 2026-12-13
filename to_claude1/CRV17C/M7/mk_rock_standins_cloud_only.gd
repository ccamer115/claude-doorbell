## scratch (cloud only): stand-in rock GLBs whose surface = the rockfit height field (the real GLB's drawn top, sampled by rockfit_hf.py)
extends SceneTree
func _init() -> void:
	var d = JSON.parse_string(FileAccess.get_file_as_string("res://data/v68/rockfit/rockfit_hf.json"))
	for name in d["kinds"]:
		var k: Dictionary = d["kinds"][name]
		var w := int(k.w); var dd := int(k.d); var r := float(k.res_m)
		var h: Array = k.h
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		var x0 := float(k.cx) - (w - 1) * 0.5 * r
		var z0 := float(k.cz) - (dd - 1) * 0.5 * r
		for j in dd - 1:
			for i in w - 1:
				var p := []
				for o in [[0, 0], [1, 0], [1, 1], [0, 1]]:
					var ii: int = i + o[0]; var jj: int = j + o[1]
					p.append(Vector3(x0 + ii * r, float(h[jj * w + ii]), z0 + jj * r))
				for t in [[0, 3, 1], [1, 3, 2]]:
					for q in t:
						st.add_vertex(p[q])
		st.generate_normals()
		var mesh := st.commit()
		mesh.resource_name = name
		var root := Node3D.new(); root.name = name
		var mi := MeshInstance3D.new(); mi.name = "rock"; mi.mesh = mesh
		root.add_child(mi); mi.owner = root
		var doc := GLTFDocument.new(); var state := GLTFState.new()
		doc.append_from_scene(root, state)
		var path := "res://assets/candidates/astra/dfb01_r1/%s.glb" % name
		var err := doc.write_to_filesystem(state, path)
		print("standin ", name, " ", err, " tris ", mesh.get_faces().size() / 3)
		root.free()
	quit()
