## V70 LEANJOIN gauge (leanjoin_v70, refill 29 S7): the REAL session.gd start_join / stop (a client ENet peer to 127.0.0.1) and the desert's
## desuncap line. LJ1 a headless joiner's start_join caps Engine.max_fps at headless_fps; LJ2 the desert's uncap (max_fps = 0) + reapply keeps
## the cap; LJ3 stop puts the value from before back; LJ4 a windowed joiner is untouched (Costa 28 Nov: no cap); LJ5 the wiring (2 session
## hooks, 1 desert hook). The measured pair rows (host + joiners, real ENet, two processes) are tests/v70joinerlean/jl_lan.sh.
## Red: REACH_LEANJOIN_V70=off -> LJ1 LJ2 FAIL. Exit 0 PASS, 1 FAIL. Fiction: a video game.
extends SceneTree
const LJ := preload("res://fps/v70/leanjoin/leanjoin.gd")
var bad := 0


func _row(id: String, ok: bool, what: String) -> void:
	print("LJROW %s %s %s" % [id, "ok  " if ok else "FAIL", what])
	if not ok:
		bad += 1


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var cap := int(LJ.val("headless_fps", 30.0))
	Engine.max_fps = 0
	LJ.headless_override = 1
	var s = load("res://fps/v67/net/session.gd").new()
	root.add_child(s)
	s.process_mode = Node.PROCESS_MODE_DISABLED
	s.start_join("127.0.0.1:%d" % (25990 + randi() % 9))
	_row("LJ1", Engine.max_fps == cap, "headless joiner after start_join: max_fps %d (want %d)" % [Engine.max_fps, cap])
	Engine.max_fps = 0   # what desert_game_node's desuncap line does after the load screen
	LJ.reapply()
	_row("LJ2", Engine.max_fps == cap, "after the desert's uncap + reapply: max_fps %d (want %d)" % [Engine.max_fps, cap])
	s.stop()
	await process_frame
	_row("LJ3", Engine.max_fps == 0, "after stop: max_fps %d (want 0, the value before)" % Engine.max_fps)
	LJ.headless_override = 0
	s.start_join("127.0.0.1:%d" % (25990 + randi() % 9))
	_row("LJ4", Engine.max_fps == 0, "windowed joiner after start_join: max_fps %d (want 0: untouched)" % Engine.max_fps)
	s.stop()
	await process_frame
	var ns := FileAccess.get_file_as_string("res://fps/v67/net/session.gd").count("leanjoin/leanjoin.gd")
	var nd := FileAccess.get_file_as_string("res://fps/v66/desert/desert_game_node.gd").count("leanjoin/leanjoin.gd")
	_row("LJ5", ns == 2 and nd == 1, "hooks: session %d (want 2), desert %d (want 1)" % [ns, nd])
	print("LEANJOIN %s bad=%d switch=%s stats=%s" % ["PASS" if bad == 0 else "FAIL", bad, "ON" if LJ.on() else "off", LJ.stats])
	quit(0 if bad == 0 else 1)
