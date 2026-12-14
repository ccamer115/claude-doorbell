## scratch: synthetic FTK-01 kit (cloud only; the real kit is PC/OneDrive). One LOD0 rock-ish mesh per piece + its COL hulls. Fiction: a video game.
extends SceneTree
func _initialize() -> void:
	var d = JSON.parse_string(FileAccess.get_file_as_string("res://data/v70/ftkkit.json"))
	var vis := Node3D.new(); vis.name = "kit"
	var col := Node3D.new(); col.name = "col"
	var off := OS.get_environment("MKFTK_OFFSET") == "1"
	for id in d.pieces:
		var p: Dictionary = d.pieces[id]
		var fx := float(p.foot[0]); var fz := float(p.foot[1]); var h := float(p.h)
		var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
		# lumpy 8-sided frustum, asymmetric so a wrong rotation/scale shows
		var ring_lo := []; var ring_hi := []
		for k in 8:
			var a := TAU * k / 8.0
			var rr := 1.0 + 0.15 * sin(3.0 * a + float(id.hash() % 7))
			ring_lo.append(Vector3(cos(a) * fx * 0.5 * rr, 0.0, sin(a) * fz * 0.5 * rr))
			ring_hi.append(Vector3(cos(a) * fx * 0.3 * rr + 0.3, h, sin(a) * fz * 0.25 * rr))
		for k in 8:
			var k2 := (k + 1) % 8
			for v in [ring_lo[k], ring_hi[k], ring_lo[k2], ring_lo[k2], ring_hi[k], ring_hi[k2], ring_hi[k], Vector3(0.3, h, 0), ring_hi[k2]]:
				st.add_vertex(v)
		st.generate_normals()
		var mi := MeshInstance3D.new(); mi.name = id + "_LOD0"; mi.mesh = st.commit()
		if off: mi.transform = Transform3D(Basis(Vector3.UP, 0.4), Vector3(0.5, 0.0, -0.3))
		vis.add_child(mi); mi.owner = vis
		for cname in p.cols:
			var cm := MeshInstance3D.new(); cm.name = String(cname); cm.mesh = st.commit()
			col.add_child(cm); cm.owner = col
	for pair in [[vis, "res://assets/v70/ftk01/FTK_Stage2_visual_kit.glb"], [col, "res://assets/v70/ftk01/FTK_Stage2_compounds.glb"]]:
		var doc := GLTFDocument.new(); var st2 := GLTFState.new()
		doc.append_from_scene(pair[0], st2)
		print("MKFTK write ", pair[1], " ", doc.write_to_filesystem(st2, ProjectSettings.globalize_path(pair[1])))
	quit(0)
