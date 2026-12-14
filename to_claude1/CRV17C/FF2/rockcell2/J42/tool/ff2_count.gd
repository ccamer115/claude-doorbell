## FF2 (CRV17C): exact draw-call / triangle / object counts of the desert rock layer from 5 base/ring cameras, per ring-switch arm.
## The REAL desert_game_node.gd _rocks() builds the rock MultiMeshes (rockcell cells, draw ranges) with the switches as set by env; a
## real Vulkan renderer (lavapipe under xvfb in the cloud) draws each camera and the viewport's own render info is read (visible pass and
## shadow pass apart). Viewport mesh_lod_threshold = 0: every mesh at full detail (LOD0 = the manifest triangle counts; the cloud uses
## stand-in meshes with the manifest's exact triangle counts). Frame times are NOT measured (llvmpipe). A CPU-side cross-check counts the
## MultiMesh cells in each frustum and draw range and their instances x triangles.
## Run: VK_ICD_FILENAMES=/opt/lavapipe/lvp_icd.json xvfb-run -a godot --path <tree> --rendering-driver vulkan --resolution 640x360 -s <this>
## Env: FF2_ARM (label), FF2_CAMS (cams.json path), FF2_OUT (json out); the switches by their own env. Fiction: a video game.
extends SceneTree

var dg: Node
var cam: Camera3D

func _initialize() -> void:
	_run.call_deferred()

func _tris(mesh: Mesh) -> int:
	var t := 0
	for s in mesh.get_surface_count():
		var a := mesh.surface_get_arrays(s)
		var idx = a[Mesh.ARRAY_INDEX]
		t += (idx.size() if idx != null and idx.size() > 0 else (a[Mesh.ARRAY_VERTEX] as PackedVector3Array).size()) / 3
	return t

func _in_frustum(planes: Array, ab: AABB) -> bool:
	for pl in planes:
		var p: Plane = pl
		var v := ab.position
		var sx := ab.size
		# the AABB corner farthest along the plane normal; outside if even that is in front of the plane
		var c := Vector3(v.x + (sx.x if p.normal.x < 0.0 else 0.0), v.y + (sx.y if p.normal.y < 0.0 else 0.0), v.z + (sx.z if p.normal.z < 0.0 else 0.0))
		if p.distance_to(c) > 0.0:
			return false
	return true

func _run() -> void:
	var arm := OS.get_environment("FF2_ARM")
	if OS.get_environment("REACH_DESERTRIM_V67") == "":
		OS.set_environment("REACH_DESERTRIM_V67", "on")
	if OS.get_environment("REACH_RIDGEFIX_V68") == "":
		OS.set_environment("REACH_RIDGEFIX_V68", "on")
	root.mesh_lod_threshold = float(OS.get_environment("FF2_LOD_PX")) if OS.get_environment("FF2_LOD_PX") != "" else 0.0   # J-42: 0 = LOD0 upper bound; 1.0 = the game's default auto-LOD
	var fake := GDScript.new()
	fake.source_code = "extends Node\nvar player: Node3D\n"
	fake.reload()
	var game: Node = fake.new()
	var pl := CharacterBody3D.new()
	root.add_child(pl)
	game.player = pl
	root.add_child(game)
	dg = load("res://fps/v66/desert/desert_game_node.gd").new()
	dg.game = game
	root.add_child(dg)
	var t0 := Time.get_ticks_msec()
	dg._rocks()
	if ResourceLoader.exists("res://fps/v70/rockfar/rockfar.gd"):
		for l in load("res://fps/v70/rockfar/rockfar.gd").log_rows:
			print("FF2FAR ", l)
	if ResourceLoader.exists("res://fps/v70/rockpal/rockpal.gd"):
		print("FF2PAL on ", load("res://fps/v70/rockpal/rockpal.gd").on())
	var sun := DirectionalLight3D.new()
	sun.shadow_enabled = true
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS
	sun.directional_shadow_max_distance = 300.0
	sun.rotation_degrees = Vector3(-50.0, 35.0, 0.0)
	root.add_child(sun)
	cam = Camera3D.new()
	cam.fov = 75.0
	cam.near = 0.05
	cam.far = 25000.0
	root.add_child(cam)
	cam.make_current()
	var mmis := dg.find_children("*", "MultiMeshInstance3D", true, false)
	var tri_of := {}
	var inst_total := 0
	for n in mmis:
		var mmi := n as MultiMeshInstance3D
		var mesh := mmi.multimesh.mesh
		if not tri_of.has(mesh):
			tri_of[mesh] = _tris(mesh)
		inst_total += mmi.multimesh.instance_count
	if OS.get_environment("FF2_DUMP_ROCKS") != "":
		var rows := []
		for p in dg.rock_list:
			rows.append([snappedf(float(p["x"]), 0.01), snappedf(float(p["z"]), 0.01), String(p["mesh"]), String(p.get("pocket", ""))])
		var fd := FileAccess.open(OS.get_environment("FF2_DUMP_ROCKS"), FileAccess.WRITE)
		fd.store_string(JSON.stringify(rows))
		fd.close()
	var by_kind := {}
	for p in dg.rock_list:
		by_kind[String(p["mesh"])] = int(by_kind.get(String(p["mesh"]), 0)) + 1
	var out := {"arm": arm, "rocks": dg.rock_list.size(), "by_mesh": by_kind, "multimesh_nodes": mmis.size(), "instances": inst_total,
		"tris_all_instances_lod0": 0, "switches": {}, "cams": []}
	var full := 0
	for n in mmis:
		full += int(tri_of[(n as MultiMeshInstance3D).multimesh.mesh]) * (n as MultiMeshInstance3D).multimesh.instance_count
	out["tris_all_instances_lod0"] = full
	for sw in ["ringstrip", "ringvar", "ringtor", "ringshape", "rockvary", "rockvar", "rockrange", "rockpal", "rockfar", "rockfade"]:
		if ResourceLoader.exists("res://fps/v70/%s/%s.gd" % [sw, sw]):
			var sc = load("res://fps/v70/%s/%s.gd" % [sw, sw])
			if sc.has_method("on"):
				out["switches"][sw] = sc.on()
	out["switches"]["rockcell_mode"] = load("res://fps/v70/rockcell/rockcell.gd").mode()
	var farn := 0
	for n in mmis:
		if n.has_meta("rockfar_far"):
			farn += 1
	out["rockfar_far_nodes"] = farn   # J-42 in-tree check: ON > 0 far twins on main's big kinds, OFF 0
	print("FF2FARNODES ", farn)
	out["f4_add"] = OS.get_environment("FF2_F4_ADD")
	var cams = JSON.parse_string(FileAccess.get_file_as_string(OS.get_environment("FF2_CAMS")))
	for c in cams:
		var pos := Vector3(c.pos[0], c.pos[1], c.pos[2])
		var look := Vector3(c.look[0], c.look[1], c.look[2])
		cam.global_transform = Transform3D(Basis.looking_at(look - pos, Vector3.UP), pos)
		for i in 6:
			await process_frame
		var vp := root
		var row := {"cam": c.name,
			"draws_visible": vp.get_render_info(Viewport.RENDER_INFO_TYPE_VISIBLE, Viewport.RENDER_INFO_DRAW_CALLS_IN_FRAME),
			"tris_visible": vp.get_render_info(Viewport.RENDER_INFO_TYPE_VISIBLE, Viewport.RENDER_INFO_PRIMITIVES_IN_FRAME),
			"objects_visible": vp.get_render_info(Viewport.RENDER_INFO_TYPE_VISIBLE, Viewport.RENDER_INFO_OBJECTS_IN_FRAME),
			"draws_shadow": vp.get_render_info(Viewport.RENDER_INFO_TYPE_SHADOW, Viewport.RENDER_INFO_DRAW_CALLS_IN_FRAME),
			"tris_shadow": vp.get_render_info(Viewport.RENDER_INFO_TYPE_SHADOW, Viewport.RENDER_INFO_PRIMITIVES_IN_FRAME)}
		# CPU cross-check: cells in the frustum and inside their draw range
		var planes := cam.get_frustum()
		var cells := 0; var inst := 0; var tris := 0; var meshes := {}
		for n in mmis:
			var mmi := n as MultiMeshInstance3D
			var ab := mmi.global_transform * mmi.get_aabb()
			if not _in_frustum(planes, ab):
				continue
			if mmi.visibility_range_end > 0.0 and pos.distance_to(ab.get_center()) > mmi.visibility_range_end:
				continue
			cells += 1; inst += mmi.multimesh.instance_count; tris += int(tri_of[mmi.multimesh.mesh]) * mmi.multimesh.instance_count
			meshes[String(mmi.multimesh.mesh.resource_name)] = true
			if OS.get_environment("FF2_DUMP") != "":
				print("FF2CELL %s %s %s n %d d %.0f" % [c.name, mmi.name, str(mmi.position), mmi.multimesh.instance_count, pos.distance_to(ab.get_center())])
		row["cpu_cells_in_view"] = cells; row["cpu_instances_in_view"] = inst; row["cpu_tris_in_view_lod0"] = tris
		row["unique_meshes_in_view"] = meshes.size()
		# (b) far low-tri shape: big pieces (longest side >= 8 m: outcrops, cliffs, ringshape/F3 masses) in view and drawn, split at far_m
		var far_m := float(OS.get_environment("FF2_FAR_M")) if OS.get_environment("FF2_FAR_M") != "" else 600.0
		var bf := 0; var bn := 0; var bft := 0; var bcells := {}
		for n in mmis:
			var mmi := n as MultiMeshInstance3D
			var mab := mmi.multimesh.mesh.get_aabb()
			if maxf(mab.size.x, maxf(mab.size.y, mab.size.z)) < 8.0:
				continue
			var ab := mmi.global_transform * mmi.get_aabb()
			if not _in_frustum(planes, ab):
				continue
			if mmi.visibility_range_end > 0.0 and pos.distance_to(ab.get_center()) > mmi.visibility_range_end:
				continue
			for i in mmi.multimesh.instance_count:
				var wp: Vector3 = mmi.global_transform * mmi.multimesh.get_instance_transform(i).origin
				if pos.distance_to(wp) > far_m:
					bf += 1; bft += int(tri_of[mmi.multimesh.mesh]); bcells[mmi] = true
				else:
					bn += 1
		row["big_inst_near"] = bn; row["big_inst_far"] = bf; row["big_tris_far_lod0"] = bft; row["big_cells_with_far"] = bcells.size()
		out["cams"].append(row)
		print("FF2ROW %s %s draws %d tris %d objs %d | shadow draws %d tris %d | cpu cells %d inst %d tris %d meshes %d" % [arm, c.name,
			row.draws_visible, row.tris_visible, row.objects_visible, row.draws_shadow, row.tris_shadow, cells, inst, tris, meshes.size()])
	print("FF2ARM %s rocks %d mm_nodes %d instances %d lod0_tris_all %d switches %s build %d ms" % [arm, out.rocks, out.multimesh_nodes, inst_total, full, str(out.switches), Time.get_ticks_msec() - t0])
	var f := FileAccess.open(OS.get_environment("FF2_OUT"), FileAccess.WRITE)
	f.store_string(JSON.stringify(out, " "))
	f.close()
	quit()
