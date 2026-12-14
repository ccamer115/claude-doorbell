extends SceneTree
## R4 i93 look check (scratch, not shipped): the flying D77 (pelican77_fps.tscn, painted by d77_paint.gd) vs grey reference boxes of known albedo
## under one sun + ambient, gl_compatibility. Mean luminance over each object's own pixels (alpha mask). Fiction: a video game.
var vp: SubViewport
var out := ""
var cam: Camera3D

func _initialize():
	for a in OS.get_cmdline_user_args():
		if a.begins_with("out="): out = a.substr(4)
	vp = SubViewport.new()
	vp.size = Vector2i(640, 360)
	vp.transparent_bg = true
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(vp)
	var we := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0, 0, 0, 0)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.5, 0.5, 0.5)
	env.ambient_light_energy = 0.6
	env.tonemap_mode = Environment.TONE_MAPPER_LINEAR
	we.environment = env
	vp.add_child(we)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-50, -30, 0)
	sun.light_energy = 1.2
	vp.add_child(sun)
	cam = Camera3D.new()
	vp.add_child(cam)
	cam.position = Vector3(36, 20, 56)
	cam.look_at(Vector3(0, 2, 0))
	cam.fov = 50
	_run.call_deferred()

func _shot(n: Node3D) -> Array:
	vp.add_child(n)
	for i in 8:
		await process_frame
	await RenderingServer.frame_post_draw
	var img := vp.get_texture().get_image()
	if out != "":
		img.save_png(out + "_" + String(n.name) + ".png")
	var s := 0.0
	var c := 0
	for y in range(0, img.get_height(), 2):
		for x in range(0, img.get_width(), 2):
			var p := img.get_pixel(x, y)
			if p.a > 0.9:
				s += 0.2126 * p.r + 0.7152 * p.g + 0.0722 * p.b
				c += 1
	vp.remove_child(n)
	n.queue_free()
	return [s / maxf(c, 1), c]

func _box(nm: String, alb: float) -> Node3D:
	var m := MeshInstance3D.new()
	m.name = nm
	var bm := BoxMesh.new()
	bm.size = Vector3(10, 4, 18)
	m.mesh = bm
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(Color(alb, alb, alb).linear_to_srgb())   # albedo given in linear
	mat.roughness = 0.8
	m.material_override = mat
	m.position = Vector3(0, 2, 0)
	return m

func _run():
	var pel := (load("res://assets/v66/crash/pelican77_fps.tscn") as PackedScene).instantiate() as Node3D
	pel.name = "pelican"
	if OS.get_cmdline_user_args().has("arm=old"):   # RED: the pre-J-84 file stored COLOR_0 linear (gl_compatibility decodes it again): emulate by decoding once more
		pel.name = "pelican_oldlinear"
		for mi in pel.find_children("*", "MeshInstance3D", true, false):
			var m := mi as MeshInstance3D
			if m.mesh == null:
				continue
			var nm := ArrayMesh.new()
			for i in m.mesh.get_surface_count():
				var arr: Array = m.mesh.surface_get_arrays(i)
				if arr[Mesh.ARRAY_COLOR] != null and (arr[Mesh.ARRAY_COLOR] as PackedColorArray).size() > 0:
					var cols: PackedColorArray = arr[Mesh.ARRAY_COLOR]
					for k in cols.size():
						cols[k] = Color(cols[k].srgb_to_linear().r, cols[k].srgb_to_linear().g, cols[k].srgb_to_linear().b, cols[k].a)
					arr[Mesh.ARRAY_COLOR] = cols
				nm.add_surface_from_arrays(m.mesh.surface_get_primitive_type(i), arr)
				nm.surface_set_material(i, m.mesh.surface_get_material(i))
			m.mesh = nm
	vp.add_child(pel)
	var bb := AABB()
	var first := true
	for mi in pel.find_children("*", "MeshInstance3D", true, false):
		var a: AABB = (mi as MeshInstance3D).global_transform * (mi as MeshInstance3D).get_aabb()
		bb = a if first else bb.merge(a)
		first = false
	vp.remove_child(pel)
	var cc := bb.get_center()
	cam.position = cc + Vector3(30, 16, 46)
	cam.look_at(cc)
	print("LUM93 pelican box %s" % str(bb.size))
	var r: Array = await _shot(pel)
	print("LUM93 pelican mean %.4f px %d" % [r[0], r[1]])
	cam.position = Vector3(30, 18, 46)
	cam.look_at(Vector3(0, 2, 0))
	for a in [0.012, 0.112]:
		var b: Array = await _shot(_box("box_%03d" % int(a * 1000), a))
		print("LUM93 box albedo %.3f mean %.4f px %d" % [a, b[0], b[1]])
	print("LUM93 renderer %s" % RenderingServer.get_current_rendering_method())
	quit(0)
