extends SceneTree
## GB3: how many omni lights of its own layer light ONE mesh in gl_compatibility (the per-object limit), and do lights on another layer take
## any of those slots? A 20 x 4 m floor under a row of 16 small omni lights (range 0.9 m, 1.2 m apart); counts the lit patches.
##   xvfb-run godot --rendering-driver opengl3 --resolution 1280x320 --path . --script res://tests/v68/mammoth/lightslots2.gd
var cases := [["16 own-layer omnis", 16, 0], ["8 own + 8 other-layer omnis (other added first)", 16, 1], ["8 own + 8 other-layer (own added first)", 16, 2]]
var ci := 0
var holder: Node3D
var cam: Camera3D
func _initialize() -> void:
	var env := WorldEnvironment.new(); env.environment = Environment.new()
	env.environment.background_mode = Environment.BG_COLOR; env.environment.background_color = Color(0, 0, 0)
	env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; env.environment.ambient_light_color = Color(0.03, 0.03, 0.03)
	root.add_child(env)
	cam = Camera3D.new(); cam.projection = Camera3D.PROJECTION_ORTHOGONAL; cam.size = 5.0
	root.add_child(cam)
	cam.look_at_from_position(Vector3(0, 8, 0.001), Vector3.ZERO, Vector3.FORWARD)
	_case.call_deferred()
func _case() -> void:
	if holder: holder.free()
	holder = Node3D.new(); root.add_child(holder)
	var c = cases[ci]
	var mesh := MeshInstance3D.new(); var pm := PlaneMesh.new(); pm.size = Vector2(20, 4); pm.subdivide_width = 40; mesh.mesh = pm
	var mat := StandardMaterial3D.new(); mat.albedo_color = Color(0.7, 0.7, 0.7); mesh.material_override = mat
	mesh.layers = 1 << 3
	holder.add_child(mesh)
	var L := []
	for k in 16:
		var o := OmniLight3D.new(); o.position = Vector3(-9.0 + k * 1.2, 0.5, 0); o.omni_range = 0.9; o.light_energy = 4.0; o.shadow_enabled = false
		var own: bool = c[2] == 0 or (k % 2 == 0)
		o.light_cull_mask = (1 << 3) if own else (1 << 4)
		o.set_meta("own", own); o.set_meta("k", k)
		L.append(o)
	if c[2] == 1: L.sort_custom(func(a, b): return int(a.get_meta("own")) < int(b.get_meta("own")))
	if c[2] == 2: L.sort_custom(func(a, b): return int(a.get_meta("own")) > int(b.get_meta("own")))
	for o in L: holder.add_child(o)
	for i in 8: await process_frame
	var img := root.get_viewport().get_texture().get_image()
	var lit_own := 0; var lit_other := 0; var marks := ""
	for o in L:
		var p: Vector2 = cam.unproject_position(o.position * Vector3(1, 0, 1))
		var v := img.get_pixelv(Vector2i(p)).get_luminance()
		var on := v > 0.15
		if on and o.get_meta("own"): lit_own += 1
		if on and not o.get_meta("own"): lit_other += 1
	for k in 16:
		for o in L:
			if o.get_meta("k") == k:
				var p: Vector2 = cam.unproject_position(o.position * Vector3(1, 0, 1))
				marks += ("O" if o.get_meta("own") else "x") if img.get_pixelv(Vector2i(p)).get_luminance() > 0.15 else "."
	print("SLOTS2 %-50s own lights lit %d, other-layer lights lit %d  [%s]" % [c[0], lit_own, lit_other, marks])
	ci += 1
	if ci < cases.size(): _case.call_deferred()
	else: quit(0)
