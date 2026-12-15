## AA7 (refill 35): where a joiner's load time goes at 6 players, cold and warm. A host + N headless joiners on a REAL ENet LAN (127.0.0.1,
## the SURVIVAL_JOIN.bat env). Every process prints AA7 marks timed from engine start (the same clock as LOADLEDGER) plus the time from the
## shell's exec to engine start (AA7_T0 = epoch ms at exec). The host presses Start the moment every joiner says it is ready in the lobby
## (no harness wait), so a joiner's "in the game" time is its own load plus the network, not a fixed host delay. Test code only.
## Env: AA7_N (joiners the host waits for), AA7_T0. Lines: AA7 <ms> <who> <mark>.  Fiction: a video game.
extends SceneTree
const L := preload("res://fps/v67/net/loader.gd")
const B := preload("res://fps/v67/net/boot.gd")
var demo: Node3D
var who := "?"
var marks := {}


func _initialize() -> void:
	var t0 := int(OS.get_environment("AA7_T0")) if OS.get_environment("AA7_T0") != "" else 0
	var now_unix := int(Time.get_unix_time_from_system() * 1000.0)
	_m("probe _initialize")
	if t0 > 0:
		print("AA7PRE exec->engine start %d ms" % (now_unix - t0 - Time.get_ticks_msec()))
	if OS.get_environment("AA7_PRELOAD") != "":   # experiment: compile the game's own scripts first (list from AA7_LIST), so the stages show the rest
		var lst := FileAccess.get_file_as_string(OS.get_environment("AA7_PRELOAD")).split("\n", false)
		var tp := Time.get_ticks_usec()
		var each: Array = []
		for f in lst:
			var t1 := Time.get_ticks_usec()
			load(f)
			each.append([Time.get_ticks_usec() - t1, f])
		if OS.get_environment("AA7_EACH") != "":
			var fe := FileAccess.open(OS.get_environment("AA7_EACH"), FileAccess.WRITE)
			for e in each:
				fe.store_line("%d\t%s" % [e[0], e[1]])
			fe.close()
		print("AA7PRE scripts compiled first: %d in %.0f ms" % [lst.size(), (Time.get_ticks_usec() - tp) / 1000.0])
		_m("scripts preloaded")
	if OS.get_environment("AA7_THREADED") != "":   # experiment: ask the loader for the same scripts on worker threads, then boot at once
		var lt := FileAccess.get_file_as_string(OS.get_environment("AA7_THREADED")).split("\n", false)
		var tq := Time.get_ticks_usec()
		for f in lt:
			ResourceLoader.load_threaded_request(f, "", OS.get_environment("AA7_SUB") == "1")
		print("AA7PRE threaded requests: %d in %.0f ms" % [lt.size(), (Time.get_ticks_usec() - tq) / 1000.0])
	var doc = JSON.parse_string(FileAccess.get_file_as_string("res://data/ui/tests_menu_v59.json"))
	for r in load("res://tests/v67net/net_row.gd")._rows(doc):
		if String(r.get("id", "")) == "v66_desert_play_medium":
			for k in (r.get("env", {}) as Dictionary):
				if OS.get_environment(String(k)) == "":
					OS.set_environment(String(k), String(r.env[k]))
	root.size = Vector2i(1280, 720)
	var ps := load("res://fps/scenes/main.tscn") as PackedScene
	_m("main.tscn loaded")
	demo = ps.instantiate()
	_m("main.tscn instantiated")
	root.add_child(demo)
	_m("main added (demo._ready returned)")
	create_timer(900.0).timeout.connect(func(): print("AA7 watchdog"); quit(2))
	_run.call_deferred()


func _m(what: String) -> void:
	if marks.has(what):
		return
	marks[what] = Time.get_ticks_msec()
	print("AA7 %8d %s %s" % [Time.get_ticks_msec(), who, what])


func _loaded() -> bool:
	var dl = root.find_child("DesLoadV66", true, false)
	if dl == null:
		return bool(demo.get("desert_v66"))
	var sc = dl.get("screen")
	return sc == null or not is_instance_valid(sc) or bool(sc.get("lifted"))


func _unpause() -> void:
	load("res://tests/v66common/unpause_v66.gd").unpause(demo)
	if demo.get("paused"):
		demo.set_paused(false)


func _secs(s: float) -> void:
	var t0 := Time.get_ticks_msec()
	while Time.get_ticks_msec() - t0 < int(s * 1000.0):
		await process_frame


func _run() -> void:
	_m("first deferred call (first frame)")
	if OS.get_environment("AA7_LIST") != "":   # experiment: every .gd the boot loaded (cached), in load-free order
		var out: Array = []
		var stack := ["res://fps", "res://client", "res://tests/v67net", "res://tests/v66common"]
		while not stack.is_empty():
			var d: String = stack.pop_back()
			for sub in DirAccess.get_directories_at(d):
				stack.append(d.path_join(sub))
			for f in DirAccess.get_files_at(d):
				if f.ends_with(".gd") and ResourceLoader.has_cached(d.path_join(f)):
					out.append(d.path_join(f))
		var fa := FileAccess.open(OS.get_environment("AA7_LIST"), FileAccess.WRITE)
		fa.store_string("\n".join(out))
		fa.close()
		print("AA7PRE listed %d scripts the boot loaded" % out.size())
	var s = null
	while Time.get_ticks_msec() < 600000:
		s = B.session
		if s != null:
			break
		await process_frame
	who = "host" if L.is_host() else "join"
	_m("session made")
	var n := int(OS.get_environment("AA7_N")) if OS.get_environment("AA7_N") != "" else 1
	if L.is_host():
		await _host(s, n)
	else:
		await _join(s)
	await _secs(2.0)
	quit(0)


func _host(s, n: int) -> void:
	var ready := {}
	s.chat_line.connect(func(l): if not bool(l.mine) and String(l.text) == "#aa ready": ready[String(l.get("name", "?"))] = true)
	while not _loaded():
		await process_frame
	_m("host loaded (lobby up)")
	_unpause()
	print("AA7 host ready")
	var th := Time.get_ticks_msec()
	while (s.roster.size() < n + 1 or ready.size() < n) and Time.get_ticks_msec() - th < 600000:
		await process_frame
	_m("all %d joiners in the roster and ready" % n)
	s.start_game()
	_m("start_game")
	_unpause()
	await _secs(40.0)


func _join(s) -> void:
	var said := false
	var t_end := -1
	while Time.get_ticks_msec() < 600000:
		if bool(s.get("connected")):
			_m("welcomed (connected)")
		if _loaded():
			_m("loaded (load screen lifted / lobby)")
		if bool(s.get("connected")) and _loaded() and not said:
			said = true
			s.send_chat("#aa ready")
			_m("said ready")
		if bool(s.get("is_started")):
			_m("START received (is_started)")
			_unpause()
			var g = demo.get("possession")
			if g != null and String(g.get("mode")) == "ON_FOOT" and _loaded():
				_m("controls a body on foot")
				if t_end < 0:
					t_end = Time.get_ticks_msec() + 8000
		if t_end > 0 and Time.get_ticks_msec() > t_end:
			break
		await process_frame
