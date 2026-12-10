## V68 ELEVUP side views (fiction: a video game): each MAD tank model, turret forward, barrel at rest / old top / new top, side camera.
## Writes user://elevup_<actor>_<tag>.png. Env ELEVUP_ADD_DEG (22), ELEVUP_SHOT_ROWS.
extends SceneTree
var ROWS := ["scorpion", "rhino", "grizzly", "wolverine", "cobra", "elephant"]
func _initialize() -> void:
	_run.call_deferred()
## ELEVUP_MODEL=actor=res://path.glb (e.g. the Badger R9) swaps one row's model for the check
func _model(actor: String, path: String) -> String:
	var o := OS.get_environment("ELEVUP_MODEL")
	if o.begins_with(actor + "="):
		return o.substr(actor.length() + 1)
	return path

func _run() -> void:
	var add := deg_to_rad(float(OS.get_environment("ELEVUP_ADD_DEG")) if OS.get_environment("ELEVUP_ADD_DEG") != "" else 22.0)
	if OS.get_environment("ELEVUP_SHOT_ROWS") != "":
		ROWS = Array(OS.get_environment("ELEVUP_SHOT_ROWS").split(","))
	root.size = Vector2i(1200, 800)
	var env := WorldEnvironment.new()
	env.environment = Environment.new()
	env.environment.background_mode = Environment.BG_COLOR
	env.environment.background_color = Color(0.78, 0.82, 0.86)
	env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color = Color(0.6, 0.6, 0.6)
	root.add_child(env)
	var sun := DirectionalLight3D.new()
	sun.rotation = Vector3(-0.8, 0.6, 0.0)
	root.add_child(sun)
	var cam := Camera3D.new()
	root.add_child(cam)
	cam.current = true
	for actor in ROWS:
		var r: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/v65/vehicles/%s.json" % actor))
		var g: Dictionary = (r.weapons as Array)[0]
		var scn: Node3D = (load(_model(actor, String(r.model.path))) as PackedScene).instantiate()
		root.add_child(scn)
		var turret: Node3D = scn.find_child(String(g.turret), true, false)
		var barrel: Node3D = scn.find_child(String(g.barrel), true, false)
		var aabb := AABB()
		var first := true
		for m in scn.find_children("*", "MeshInstance3D", true, false):
			var bb: AABB = (m as Node3D).global_transform * (m as MeshInstance3D).get_aabb()
			aabb = bb if first else aabb.merge(bb)
			first = false
		var c: Vector3 = aabb.get_center()
		var span: float = maxf(aabb.size.z, aabb.size.y * 1.6) * 1.15
		# side view: camera on +X looking at -X; the model's bore is +Z
		for side in ["side", "q34"]:
			var dir := Vector3(1, 0.05, 0).normalized() if side == "side" else Vector3(1, 0.35, -0.9).normalized()
			cam.projection = Camera3D.PROJECTION_ORTHOGONAL
			cam.size = span
			cam.global_position = c + dir * 60.0
			cam.look_at(c, Vector3.UP)
			for tag in ["rest", "old", "new"]:
				var p: float = 0.0 if tag == "rest" else float(g.pitch_max) if tag == "old" else float(g.pitch_max) + add
				barrel.rotation.x = -p
				await process_frame
				await process_frame
				await RenderingServer.frame_post_draw
				var img := root.get_texture().get_image()
				img.save_png("user://elevup_%s_%s_%s.png" % [actor, side, tag])
		print("SHOT %s done (turret %s barrel %s, bore at rest %s)" % [actor, turret.name, barrel.name, str(barrel.global_basis.z.normalized())])
		scn.queue_free()
		await process_frame
	print("ELEVUP-SHOTS done -> %s" % ProjectSettings.globalize_path("user://"))
	quit(0)
