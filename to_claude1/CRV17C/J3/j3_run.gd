## CRV17C J3 runner (scratch): the desert with survival from 2:50 run clock, 4 soldiers stand-in art, 5 min of game time at --fixed-fps 60, then quit.
extends SceneTree
const DropInWait := preload("res://tests/v67surv/dropin_wait.gd")
var game: Node
func _initialize() -> void:
	OS.set_environment("REACH_DESERTGAME_V66", "on")
	OS.set_environment("REACH_SURVIVAL_V67", "on")
	OS.set_environment("REACH_SURVIVAL_START_S", "170")
	root.size = Vector2i(1600, 900)
	game = (load("res://fps/scenes/main.tscn") as PackedScene).instantiate()
	DropInWait.quiet(game)
	root.add_child(game)
	_run.call_deferred()
func _run() -> void:
	var LS = load("res://client/v60/loadscreen/loadscreen.gd") if ResourceLoader.exists("res://client/v60/loadscreen/loadscreen.gd") else null
	for i in 20:
		await process_frame
	var w := 0.0
	while LS != null and LS.active() and w < 180.0:
		await create_timer(0.5, true, false, true).timeout
		w += 0.5
	load("res://tests/v66common/unpause_v66.gd").unpause(game)
	print("J3RUN start ", await DropInWait.clear(self, game))
	for i in 18000:
		await physics_frame
		if bool(game.get("paused")):
			game.set_paused(false)
	print("J3RUN done")
	quit(0)
