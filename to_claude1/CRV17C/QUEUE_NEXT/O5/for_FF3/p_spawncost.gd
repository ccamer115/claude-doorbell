## N47 SOLDIERPOOL measure-first probe (CRV-05 F39, Claude2 cloud, 15 Dec 2026). Fiction: a video game. Test code only. Numbers only (no verdict).
## Boots the real game scene on the desert as tests/golden/g_boot_world.gd does, then spawns 20 cov_grunt through the real director.spawn() and
## reports the nodes each soldier adds and the main-thread microseconds per spawn (what pooling bodies across waves could save).
##   godot --headless --fixed-fps 60 --path . -s res://tests/v70soldierpool/p_spawncost.gd
extends SceneTree
const RI := preload("res://tools/realinput/ri.gd")
var game: Node

func _initialize() -> void:
	OS.set_environment("REACH_DESERTGAME_V66", "on")
	OS.set_environment("REACH_DESERT_SOLDIERS", "4")
	root.size = Vector2i(1280, 720)
	game = (load("res://fps/scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(game)
	_run.call_deferred()

func _count() -> int:
	var n := 0
	var stack: Array = [root]
	while not stack.is_empty():
		var x: Node = stack.pop_back()
		stack.append_array(x.get_children())
		n += 1
	return n

func _run() -> void:
	await RI.frames(self, 60)
	await RI.tap(self, KEY_ESCAPE, 4)
	await RI.frames(self, 60)
	var d = game.get("soldiers")
	if d == null:
		print("SPAWNCOST STOP: no director")
		quit(3)
		return
	var p: Vector3 = game.player.global_position + Vector3(40, 0, 40)
	var gun := String((load("res://fps/merge02/cfg.gd").doc().types["cov_grunt"].guns as Array)[0])
	var n0 := _count()
	var us: Array = []
	var made: Array = []
	for i in 20:
		var t0 := Time.get_ticks_usec()
		var s = d.spawn("cov_grunt", gun, p + Vector3(3 * i, 0, 0), 0.0)
		us.append(Time.get_ticks_usec() - t0)
		made.append(s)
	await RI.frames(self, 2)
	var n1 := _count()
	us.sort()
	var tot := 0
	for u in us:
		tot += int(u)
	print("SPAWNCOST 20 cov_grunt: nodes +%d (%.1f per soldier), spawn us median %d max %d mean %.0f, made %d" % [n1 - n0, float(n1 - n0) / 20.0, us[10], us[19], float(tot) / 20.0, made.filter(func(x): return x != null).size()])
	quit(0)
