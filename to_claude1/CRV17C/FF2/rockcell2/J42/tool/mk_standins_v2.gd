## J-42 cloud-only stand-ins v2 (NOT for delivery): each DFB-01 R1 piece as a noise-displaced closed ellipsoid with ~the manifest's triangle
## count, fitted to its box (min y = 0, centred x/z). Unlike v1 (a box + tiny inner triangles), the surface is a real rock-like shell, so
## Godot's import-time LOD generation (generate_lods, the PC import setting) simplifies it the way it would a real rock: this is what lets
## the cloud measure triangles WITH auto-LOD (mesh_lod_threshold 1.0) and not only LOD0. Fiction: a video game.
extends SceneTree
func _init() -> void:
	var m = JSON.parse_string(FileAccess.get_file_as_string("res://assets/candidates/astra/dfb01_r1/dfb_rock_R1_manifest.json"))
	var mat := StandardMaterial3D.new(); mat.resource_name = "DFB_A1_Sandstone_R1_2"
	var nz := FastNoiseLite.new(); nz.frequency = 0.9; nz.fractal_octaves = 3
	for p in m["pieces"]:
		var name := String(p["mesh"]); var n := int(p["triangles"]); var mn: Array = p["minimum"]; var mx: Array = p["maximum"]
		var a := Vector3(float(mn[0]), float(mn[1]), float(mn[2])); var b := Vector3(float(mx[0]), float(mx[1]), float(mx[2]))
		var rings := maxi(4, int(round(sqrt(float(n) / 4.0)))); var segs := maxi(6, int(round(float(n) / (2.0 * rings))))
		var c := (a + b) * 0.5; var h := (b - a) * 0.5
		var pts := []
		for i in rings + 1:
			for j in segs:
				var th := PI * float(i) / float(rings); var ph := TAU * float(j) / float(segs)
				var v := Vector3(sin(th) * cos(ph), cos(th), sin(th) * sin(ph))
				var k := 1.0 + 0.18 * nz.get_noise_3dv(v * 2.0 + c * 0.1)
				pts.append(c + Vector3(v.x * h.x, v.y * h.y, v.z * h.z) * clampf(k, 0.8, 1.0))
		var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
		for i in rings:
			for j in segs:
				var j2 := (j + 1) % segs
				var p00: Vector3 = pts[i * segs + j]; var p01: Vector3 = pts[i * segs + j2]; var p10: Vector3 = pts[(i + 1) * segs + j]; var p11: Vector3 = pts[(i + 1) * segs + j2]
				st.set_uv(Vector2(float(j) / segs, float(i) / rings))
				st.add_vertex(p00); st.add_vertex(p01); st.add_vertex(p11)
				st.add_vertex(p00); st.add_vertex(p11); st.add_vertex(p10)
		st.index(); st.generate_normals()
		var mesh := st.commit(); mesh.resource_name = name; mesh.surface_set_material(0, mat)
		var root := Node3D.new(); root.name = name
		var mi := MeshInstance3D.new(); mi.name = "rock"; mi.mesh = mesh
		root.add_child(mi); mi.owner = root
		var doc := GLTFDocument.new(); var state := GLTFState.new()
		doc.append_from_scene(root, state)
		var err := doc.write_to_filesystem(state, "res://assets/candidates/astra/dfb01_r1/%s.glb" % name)
		print("STANDIN2 ", name, " err ", err, " tris ", mesh.get_faces().size() / 3, " want ", n)
	quit()
