## Orthographic reference views of vehicle GLBs (front = -Z after rotation.y = PI). Writes /tmp/views/raw/*.png + meta.json. Fiction: a video game.
extends SceneTree
const ROWS := ["ghost_r3","wraith_r5","aa_wraith","chopper","prowler","revenant","shadow","spectre","locust","scarab","gungoose_r5"]
const NAMES := ["ghost","wraith","aa_wraith","chopper","prowler","revenant","shadow","spectre","locust","scarab","gungoose_r5"]
var vp: SubViewport
func _initialize() -> void:
	vp = SubViewport.new()
	vp.size = Vector2i(1000, 700)
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(vp)
	_run.call_deferred()
func _meshes(n: Node, out: Array) -> void:
	if n is MeshInstance3D and n.is_visible_in_tree() and n.mesh != null:
		out.append(n)
	for c in n.get_children():
		_meshes(c, out)
func _run() -> void:
	DirAccess.make_dir_recursive_absolute("/tmp/views/raw")
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.55, 0.55, 0.55)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(1, 1, 1)
	env.ambient_light_energy = 0.8
	var we := WorldEnvironment.new()
	we.environment = env
	vp.add_child(we)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-50, 30, 0)
	vp.add_child(sun)
	var cam := Camera3D.new()
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.near = 0.05
	cam.far = 1000.0
	vp.add_child(cam)
	cam.make_current()
	var meta := {}
	for i in ROWS.size():
		var j = JSON.parse_string(FileAccess.get_file_as_string("res://data/v65/vehicles/%s.json" % ROWS[i]))
		var path: String = j["model"]["path"]
		var ps = load(path)
		var inst: Node3D = ps.instantiate()
		vp.add_child(inst)
		inst.rotation.y = PI
		await process_frame
		var ms: Array = []
		_meshes(inst, ms)
		var bb := AABB()
		var first := true
		for m in ms:
			var a: AABB = m.global_transform * m.get_aabb()
			bb = a if first else bb.merge(a)
			first = false
		var mn := bb.position
		var mx := bb.position + bb.size
		print("VIEW %s aabb_min (%.3f,%.3f,%.3f) aabb_max (%.3f,%.3f,%.3f)" % [NAMES[i], mn.x, mn.y, mn.z, mx.x, mx.y, mx.z])
		var c := bb.get_center()
		var s := bb.size
		var top_size: float = max(s.z, s.x * 0.7) * 1.1
		var side_size: float = max(s.y, s.z * 0.7) * 1.1
		cam.size = top_size
		cam.look_at_from_position(c + Vector3(0, 500, 0), c, Vector3(0, 0, -1))
		await _shot(NAMES[i] + "_top")
		cam.size = side_size
		cam.look_at_from_position(c + Vector3(500, 0, 0), c, Vector3(0, 1, 0))
		await _shot(NAMES[i] + "_side")
		cam.size = s.length() * 1.1
		cam.look_at_from_position(c + Vector3(1, 0.8, 1).normalized() * 500, c, Vector3(0, 1, 0))
		await _shot(NAMES[i] + "_rear")
		meta[NAMES[i]] = {"min": [mn.x, mn.y, mn.z], "max": [mx.x, mx.y, mx.z], "center": [c.x, c.y, c.z], "top_size": top_size, "side_size": side_size}
		inst.queue_free()
		await process_frame
	var f := FileAccess.open("/tmp/views/raw/meta.json", FileAccess.WRITE)
	f.store_string(JSON.stringify(meta))
	f.close()
	quit()
func _shot(n: String) -> void:
	await process_frame
	await RenderingServer.frame_post_draw
	vp.get_texture().get_image().save_png("/tmp/views/raw/%s.png" % n)
