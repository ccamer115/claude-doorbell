extends SceneTree
## QUEUE_NEXT R2D: error-log sweep. One headless single-player survival run (the v66_desert_play_medium row env), unpaused, left to play
## ERRSWEEP_SECS (default 600) s with no input; then quits. The log is classified by tests/v70errsweep/classify.py. Fiction: a video game. Test code only.
var demo: Node3D

func _initialize() -> void:
	var doc = JSON.parse_string(FileAccess.get_file_as_string("res://data/ui/tests_menu_v59.json"))
	for r in load("res://tests/v67net/net_row.gd")._rows(doc):
		if String(r.get("id", "")) == "v66_desert_play_medium":
			for k in (r.get("env", {}) as Dictionary):
				if OS.get_environment(String(k)) == "":
					OS.set_environment(String(k), String(r.env[k]))
	root.size = Vector2i(1280, 720)
	demo = (load("res://fps/scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(demo)
	create_timer(900.0).timeout.connect(func(): print("ERRSWEEP watchdog"); quit(2))
	_run.call_deferred()

func _loaded() -> bool:
	var dl = root.find_child("DesLoadV66", true, false)
	if dl == null:
		return bool(demo.get("desert_v66"))
	var sc = dl.get("screen")
	return sc == null or not is_instance_valid(sc) or bool(sc.get("lifted"))

func _secs(s: float) -> void:
	var t0 := Time.get_ticks_msec()
	while Time.get_ticks_msec() - t0 < int(s * 1000.0):
		await process_frame

func _unpause() -> void:
	load("res://tests/v66common/unpause_v66.gd").unpause(demo)
	if demo.get("paused"):
		demo.set_paused(false)

func _run() -> void:
	var tl := Time.get_ticks_msec()
	while not _loaded() and Time.get_ticks_msec() - tl < 400000:
		await process_frame
	print("ERRSWEEP loaded after %.0f s" % ((Time.get_ticks_msec() - tl) / 1000.0))
	_unpause()
	var secs := float(OS.get_environment("ERRSWEEP_SECS")) if OS.get_environment("ERRSWEEP_SECS") != "" else 600.0
	var t0 := Time.get_ticks_msec()
	var mark := 0
	while Time.get_ticks_msec() - t0 < int(secs * 1000.0):
		await _secs(10.0)
		_unpause()
		mark += 10
		if mark % 60 == 0:
			var sv = load("res://fps/v67/survival/surv.gd").get_for(demo)
			print("ERRSWEEP t=%d s, soldiers %d, wave %s, fps %.0f" % [mark, demo.soldiers.soldiers.size() if demo.get("soldiers") != null else -1, str(sv.get("wave")) if sv != null else "-", Engine.get_frames_per_second()])
	print("ERRSWEEP done after %.0f s of play" % secs)
	quit(0)
