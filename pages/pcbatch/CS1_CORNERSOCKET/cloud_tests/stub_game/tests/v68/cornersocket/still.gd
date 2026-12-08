extends SceneTree
## V68 CORNERSOCKET review still + draw count (cloud stand-in, Mesa llvmpipe): the fortress corner v0, sockets on or off (env), from inside the hex.
##   xvfb-run godot --rendering-driver opengl3 --path . --script res://tests/v68/cornersocket/still.gd -- --out=<png> [--view=in|top]
var out := "user://cs.png"
var view := "in"

func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out="): out = a.substr(6)
		if a.begins_with("--view="): view = a.substr(7)
	_run.call_deferred()

class SurvStub extends Node:
	var game: Node = null
	var ships: Array = []
	var bombers: Array = []
	var beetles: Array = []
	var clock := 0.0
	func sec(_k: String, _d = null): return {}
	func paused() -> bool: return true
	func say(l: String) -> void: print(l)

class GameStub extends Node3D:
	var fx: Node = null
	var soldiers = null
	var veh58: Array = []
	var player = null
	var combat = null
	var possession = null
	var paused := false

func _run() -> void:
	root.size = Vector2i(1280, 720)
	var game := GameStub.new()
	root.add_child(game)
	var env := WorldEnvironment.new()
	var e := Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = Color(0.62, 0.72, 0.85)
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color(0.55, 0.55, 0.55)
	env.environment = e
	game.add_child(env)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-55, 35, 0)
	sun.shadow_enabled = true
	game.add_child(sun)
	var pm := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(600, 600)
	var gm := StandardMaterial3D.new()
	gm.albedo_color = Color(0.76, 0.66, 0.48)
	plane.material = gm
	pm.mesh = plane
	game.add_child(pm)
	var lay = load("res://fps/v66/desert/anvil_layout.gd").new()
	game.add_child(lay)
	lay.setup(game)
	var sv := SurvStub.new()
	sv.game = game
	game.add_child(sv)
	load("res://fps/v68/fortturret/fortturret.gd").attach_ft(sv)
	var cam := Camera3D.new()
	game.add_child(cam)
	if view == "top":
		cam.look_at_from_position(Vector3(45 - 6, 14, -15.588 + 0.01), Vector3(45 - 1.5, 0, -15.588), Vector3.UP)
	else:
		cam.look_at_from_position(Vector3(45 - 11, 4.2, -15.588 - 7), Vector3(45, 1.2, -15.588), Vector3.UP)
	cam.fov = 60
	cam.current = true
	for i in 12:
		await process_frame
	var dc := RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)
	var img := root.get_texture().get_image()
	img.save_png(out)
	print("STILL %s draw calls %d (socket switch %s)" % [out, dc, OS.get_environment("REACH_CORNERSOCKET_V68")])
	quit(0)
