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
	var wh := 0
	var bl := 0
	for y in range(0, img.get_height(), 2):
		for x in range(0, img.get_width(), 2):
			var p := img.get_pixel(x, y)
			if p.a > 0.9:
				var l := 0.2126 * p.r + 0.7152 * p.g + 0.0722 * p.b
				s += l
				c += 1
				if l > 0.85: wh += 1
				if l < 0.06: bl += 1
	vp.remove_child(n)
	n.queue_free()
	return [s / maxf(c, 1), c, float(wh) / maxf(c, 1), float(bl) / maxf(c, 1)]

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
	var site: Node3D = (load("res://fps/v66/desert/pelsite.gd") as GDScript).new()
	vp.add_child(site)
	site.setup()
	var bb := AABB()
	var first := true
	for mi in site.find_children("*", "MeshInstance3D", true, false):
		var g := mi as MeshInstance3D
		if g.visibility_range_begin > 0.0:
			g.visible = false   # LOD0 only
			continue
		var a: AABB = g.global_transform * g.get_aabb()
		bb = a if first else bb.merge(a)
		first = false
	vp.remove_child(site)
	var cc := bb.get_center()
	cam.position = cc + Vector3(30, 22, 40)
	cam.look_at(cc)
	cam.far = 4000
	site.name = "site_" + ("off" if OS.get_environment("REACH_PELSITEPAINT_V66") == "off" else "on")
	var r: Array = await _shot(site)
	print("LUM94 %s mean %.4f px %d white(>0.85) %.3f black(<0.06) %.3f" % [site.name, r[0], r[1], r[2], r[3]])
	quit(0)
