## FF2 cloud-only stand-ins (NOT for delivery): one GLB per DFB-01 R1 piece with the manifest's exact triangle count, its bounding box
## (min y = 0, centred in x/z) and one material, so draw calls and triangles counted in the cloud match the real kit (LOD0).
## A 12-triangle box + (N - 12) small triangles inside it. Run: godot --headless --path <tree> -s <this>. Fiction: a video game.
extends SceneTree
func _init() -> void:
	var m = JSON.parse_string(FileAccess.get_file_as_string("res://assets/candidates/astra/dfb01_r1/dfb_rock_R1_manifest.json"))
	var mat := StandardMaterial3D.new(); mat.resource_name = "DFB_A1_Sandstone_R1_2"
	for p in m["pieces"]:
		var name := String(p["mesh"]); var n := int(p["triangles"]); var mn: Array = p["minimum"]; var mx: Array = p["maximum"]
		var a := Vector3(float(mn[0]), float(mn[1]), float(mn[2])); var b := Vector3(float(mx[0]), float(mx[1]), float(mx[2]))
		var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
		var c := [Vector3(a.x,a.y,a.z),Vector3(b.x,a.y,a.z),Vector3(b.x,a.y,b.z),Vector3(a.x,a.y,b.z),Vector3(a.x,b.y,a.z),Vector3(b.x,b.y,a.z),Vector3(b.x,b.y,b.z),Vector3(a.x,b.y,b.z)]
		var quads := [[0,1,2,3],[7,6,5,4],[0,4,5,1],[1,5,6,2],[2,6,7,3],[3,7,4,0]]
		for q in quads:
			for t in [[q[0],q[1],q[2]],[q[0],q[2],q[3]]]:
				for i in t: st.add_vertex(c[i])
		var mid := (a + b) * 0.5; var s := (b - a) * 0.3
		for k in n - 12:
			var u := float(k) / float(maxi(n - 12, 1))
			var o := mid + Vector3((fmod(u * 37.0, 1.0) - 0.5) * s.x, (fmod(u * 53.0, 1.0) - 0.5) * s.y, (fmod(u * 71.0, 1.0) - 0.5) * s.z)
			st.add_vertex(o); st.add_vertex(o + Vector3(0.05, 0, 0)); st.add_vertex(o + Vector3(0, 0.05, 0.02))
		st.generate_normals()
		var mesh := st.commit(); mesh.resource_name = name; mesh.surface_set_material(0, mat)
		var root := Node3D.new(); root.name = name
		var mi := MeshInstance3D.new(); mi.name = "rock"; mi.mesh = mesh
		root.add_child(mi); mi.owner = root
		var doc := GLTFDocument.new(); var state := GLTFState.new()
		doc.append_from_scene(root, state)
		var err := doc.write_to_filesystem(state, "res://assets/candidates/astra/dfb01_r1/%s.glb" % name)
		print("STANDIN ", name, " err ", err, " tris ", mesh.get_faces().size() / 3, " want ", n)
		root.free()
	quit()
