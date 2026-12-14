extends SceneTree
## CRV17C PAIRSOAK frame-drop bisect (Claude2 cloud, 14 Dec 2026): the survival HOST alone, headless, uncapped. Test code only. Fiction: a video game.
## Loads the desert survival as a LAN host (no joiners), starts the match, warms up HB_WARM_S, then measures HB_S seconds of real time:
## frames per real second, mean / p50 / p95 / max frame ms (real time between frames), mean process and physics ms (Performance monitors).
## Prints "HB SUM ..." and one "HB SEC" line per 30 s. Optional HB_PROF=1: the 25 slowest script functions (Godot's own script profiler).
const B := preload("res://fps/v67/net/boot.gd")
var demo: Node3D
var dts: Array = []
var proc_sum := 0.0
var phys_sum := 0.0
var _measure := false
var _last := 0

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
	create_timer(1500.0).timeout.connect(func(): print("HB SUM watchdog"); quit(2))
	process_frame.connect(_frame)
	_run.call_deferred()

func _frame() -> void:
	if not _measure:
		return
	var now := Time.get_ticks_usec()
	if _last > 0:
		dts.append(float(now - _last) / 1000.0)
	_last = now
	proc_sum += Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0
	phys_sum += Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS) * 1000.0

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
		_unpause()

func _unpause() -> void:
	load("res://tests/v66common/unpause_v66.gd").unpause(demo)
	if demo.get("paused"):
		demo.set_paused(false)

func _stats(a: Array) -> String:
	if a.is_empty():
		return "n 0"
	var s := a.duplicate()
	s.sort()
	var tot := 0.0
	for x in s:
		tot += x
	return "n %d mean %.2f p50 %.2f p95 %.2f max %.1f" % [s.size(), tot / s.size(), s[s.size() / 2], s[int(s.size() * 0.95)], s[-1]]

func _run() -> void:
	var tl := Time.get_ticks_msec()
	while not _loaded() and Time.get_ticks_msec() - tl < 900000:
		await process_frame
	_unpause()
	demo.qa_mode = true
	if B.session != null and B.session.has_method("start_game"):
		B.session.start_game()
	await _secs(float(OS.get_environment("HB_WARM_S")) if OS.get_environment("HB_WARM_S") != "" else 30.0)
	if OS.get_environment("HB_PROF") == "1":
		EngineDebugger.profiler_enable("scripts", true) if EngineDebugger.has_profiler("scripts") else null
	var dur := float(OS.get_environment("HB_S")) if OS.get_environment("HB_S") != "" else 180.0
	_measure = true
	var t0 := Time.get_ticks_usec()
	var nseg := 0
	var seg0 := 0
	while Time.get_ticks_usec() - t0 < int(dur * 1e6):
		await process_frame
		_unpause()
		if Time.get_ticks_usec() - t0 >= int((nseg + 1) * 30e6):
			nseg += 1
			print("HB SEC %d frames %d %s" % [nseg * 30, dts.size() - seg0, _stats(dts.slice(seg0))])
			seg0 = dts.size()
	_measure = false
	var real_s := float(Time.get_ticks_usec() - t0) / 1e6
	var cw = demo.get("soldiers")
	var alive := 0
	if cw != null and cw.get("by_id") is Dictionary:
		for id in cw.by_id:
			if is_instance_valid(cw.by_id[id]) and bool(cw.by_id[id].get("alive")):
				alive += 1
	print("HB SUM fps_real %.2f %s proc_ms_mean %.2f phys_ms_mean %.2f alive %d nodes %d" % [dts.size() / real_s, _stats(dts), proc_sum / maxi(1, dts.size()), phys_sum / maxi(1, dts.size()), alive, int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT))])
	quit(0)
