## V68 VEHSMOKE v7 look sheet: the four smoke states on plain boxes, front row = the approved MAD look, back row = looks.amalgam (sub-switch on). Needs a window (Xvfb). VS_LOOK_OUT=<png path>.
## Left to right: 0 smoking, 1 burning, 2 wreck burning, 3 wreck smoulder. Fiction: a video game.
extends SceneTree
class FakeGame extends Node3D:
	var fx: Node3D
	var paused := false
var g
var back := 40.0   ## VS_LOOK_ONLY=amalgam: only the Amalgam row, at the front row's place (close-up for tuning)
var only := false
func _initialize() -> void:
	only = OS.get_environment("VS_LOOK_ONLY") == "amalgam"
	if only:
		back = 0.0
	OS.set_environment("REACH_VEHSMOKE_V68", "on")
	OS.set_environment("REACH_VEHSMOKE_MORE_V68", "on")
	root.size = Vector2i(1600, 900)
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.78, 0.66, 0.45)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.8, 0.75, 0.65)
	env.ambient_light_energy = 0.7
	var we := WorldEnvironment.new()
	we.environment = env
	root.add_child(we)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-50, 30, 0)
	root.add_child(sun)
	var ground := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(400, 400)
	ground.mesh = pm
	var gm := StandardMaterial3D.new()
	gm.albedo_color = Color(0.72, 0.58, 0.36)
	ground.material_override = gm
	root.add_child(ground)
	g = FakeGame.new()
	g.fx = Node3D.new()
	g.add_child(g.fx)
	root.add_child(g)
	for i in 8:
		if only and i < 4:
			continue
		var b := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = Vector3(5.5, 2.6, 9.0)
		b.mesh = bm
		var m := StandardMaterial3D.new()
		m.albedo_color = (Color(0.3, 0.33, 0.2) if i < 4 else Color(0.2, 0.1, 0.32)) if i % 4 < 2 else Color(0.07, 0.07, 0.06)
		b.material_override = m
		b.position = Vector3(-27.0 + 18.0 * (i % 4), 1.3, 0.0 if i < 4 else -back)
		root.add_child(b)
	var cam := Camera3D.new()
	root.add_child(cam)
	cam.fov = 62
	cam.position = Vector3(0, 16.0, 40.0) if not only else Vector3(0, 7.0, 36.0)
	cam.look_at_from_position(cam.position, Vector3(0, 6.0, -18.0) if not only else Vector3(0, 6.0, 0))
	if OS.get_environment("VS_LOOK_CLOSE") != "":
		var bx := -27.0 + 18.0 * int(OS.get_environment("VS_LOOK_CLOSE"))
		cam.fov = 50
		cam.look_at_from_position(Vector3(bx + 4.0, 4.6, 13.0), Vector3(bx, 3.6, 2.5))
	cam.make_current()
	_run.call_deferred()
func _run() -> void:
	var VS = load("res://fps/v68/vehsmoke/vehsmoke.gd")
	var t := 0.0
	for f in 420:
		await process_frame
		t += 1.0 / 60.0
		if t >= 0.09:
			t -= 0.09
			for i in 4:
				if not only:
					VS.puff(g, 100 + i * 37, Vector3(-27.0 + 18.0 * i, 3.0, 2.5), 6.13, i, 0.09)
				if not only and (i == 1 or i == 2):
					VS.fire(g, 100 + i * 37, Vector3(-27.0 + 18.0 * i, 2.7, 2.5), 6.13, i, 0.09)
				var am := {"look": "amalgam"}
				VS.mgr(g)._feed(900 + i * 37, [Vector3(-27.0 + 18.0 * i, 3.0, 2.5 - back)], 6.13, i, 0.09, Vector3.ZERO, 6.13 * 0.2 * (0.4 if i < 2 else 1.0), am)
				if i == 1 or i == 2:
					VS.mgr(g)._feed_fire(900 + i * 37, Vector3(-27.0 + 18.0 * i, 2.7, 2.5 - back), 6.13, i, 0.09, Vector3.ZERO, am)
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(OS.get_environment("VS_LOOK_OUT"))
	if OS.get_environment("VS_LOOK_FRAMES") != "":   # a run of frames, to judge motion
		for f in 24:
			for q in 4:
				await process_frame
				t += 1.0 / 60.0
				if t >= 0.09:
					t -= 0.09
					for i in 4:
						VS.puff(g, 100 + i * 37, Vector3(-27.0 + 18.0 * i, 3.0, 2.5), 6.13, i, 0.09)
						if i == 1 or i == 2:
							VS.fire(g, 100 + i * 37, Vector3(-27.0 + 18.0 * i, 2.7, 2.5), 6.13, i, 0.09)
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_png("%s/f%02d.png" % [OS.get_environment("VS_LOOK_FRAMES"), f])
	print("LOOK saved, counters %s" % str(VS.counters))
	quit(0)
