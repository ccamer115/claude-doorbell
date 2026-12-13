extends SceneTree
## CRV17C I7: 10-minute two-process survival soak (host + headless joiner, 127.0.0.1, SURVIVAL_JOIN.bat env). Boot copied from
## tests/v70netpair/c2_pair.gd. Both machines print SOAK lines every 60 s (fps, frame p99 over the minute, alive soldiers, net counters) and a
## SOAK END line. Peak RSS is sampled from outside (soak_pair.sh). Run all ON (data defaults) and all OFF (every REACH_*_V70=off). Test code only.
## Fiction: a video game.
const L := preload("res://fps/v67/net/loader.gd")
const B := preload("res://fps/v67/net/boot.gd")
const SR := preload("res://fps/v70/survremote/survremote.gd")
const ED := preload("res://fps/v66/elephantdeploy/deploy.gd")
var demo: Node3D
var lines_rx: Array = []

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
	create_timer(2400.0).timeout.connect(func(): print("SOAK watchdog"); quit(2))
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

func _wait_line(prefix: String, max_s: float) -> String:
	var t0 := Time.get_ticks_msec()
	while Time.get_ticks_msec() - t0 < int(max_s * 1000.0):
		for l in lines_rx:
			if String(l).begins_with(prefix):
				lines_rx.erase(l)
				return String(l)
		await process_frame
	return ""

func _unpause() -> void:
	load("res://tests/v66common/unpause_v66.gd").unpause(demo)
	if demo.get("paused"):
		demo.set_paused(false)

func _run() -> void:
	var tl := Time.get_ticks_msec()
	while not _loaded() and Time.get_ticks_msec() - tl < 400000:
		await process_frame
	print("SOAK %s loaded after %.0f s" % [L.mode(), (Time.get_ticks_msec() - tl) / 1000.0])
	var s = B.session
	if s == null:
		print("SOAK FAIL: net off")
		quit(1)
		return
	_unpause()
	s.chat_line.connect(func(l): if not bool(l.mine) and String(l.text).begins_with("#sk"): lines_rx.append(String(l.text)))
	if L.is_host():
		var th := Time.get_ticks_msec()
		while s.roster.size() < 2 and Time.get_ticks_msec() - th < 600000:
			await _secs(1.0)
		if s.roster.size() < 2:
			print("SOAK host FAIL: nobody joined")
			quit(1)
			return
		s.start_game()
		await _secs(20.0)
		_unpause()
		await _host(s)
	else:
		var tj := Time.get_ticks_msec()
		while not s.is_started and Time.get_ticks_msec() - tj < 900000:
			await _secs(1.0)
		print("SOAK joiner started %s" % str(s.is_started))
		await _secs(5.0)
		_unpause()
		await _join(s)
	await _secs(5.0)
	quit(0)

var SOAK_S := 600.0

func _soak(tag: String) -> void:
	var w = B.world
	var t0 := Time.get_ticks_msec()
	var last := Time.get_ticks_usec()
	var frames: Array = []
	var minute := 0
	var worst := 0.0
	while Time.get_ticks_msec() - t0 < int(SOAK_S * 1000.0):
		await process_frame
		var now := Time.get_ticks_usec()
		var ms := (now - last) / 1000.0
		last = now
		frames.append(ms)
		worst = maxf(worst, ms)
		if Time.get_ticks_msec() - t0 >= (minute + 1) * 60000:
			minute += 1
			frames.sort()
			var p99: float = frames[int(frames.size() * 0.99)] if not frames.is_empty() else 0.0
			var d = demo.get("soldiers")
			var alive := 0
			if d != null and d.get("soldiers") != null:
				for s in d.soldiers:
					if is_instance_valid(s) and bool(s.get("alive")):
						alive += 1
			print("SOAK %s min %d: frames %d (%.1f fps), p99 %.1f ms, worst %.0f ms, alive soldiers %d, static mem %.0f MB, objects %d, nodes %d, %s" % [tag, minute, frames.size(), frames.size() / 60.0, p99, worst, alive, OS.get_static_memory_usage() / 1048576.0, int(Performance.get_monitor(Performance.OBJECT_COUNT)), int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT)), _net(w)])
			frames.clear()
			worst = 0.0
	print("SOAK END %s: %s" % [tag, _net(w)])

func _net(w) -> String:
	if w == null:
		return "net -"
	var vn = load("res://fps/v67/vehnet/vehnet.gd").node
	var vs := ""
	if vn != null:
		vs = ", vehnet refused %s own_corrections %s" % [str(vn.get("drive_refused")), str(vn.get("own_corrections"))]
	return "remotes %d, snaps_in %d, snaps_dropped %d, corrections %s, stalls %d, things_sent %d, resent_same %d, hits %s%s" % [w.remotes.size(), int(w.snaps_in), int(w.snaps_dropped), str(w.corrections), (w.stalls as Array).size(), int(w.things_sent), int(w.resent_same), str(w.hits_in), vs]

func _host(s) -> void:
	await _soak("host")
	s.send_chat("#sk done")
	await _secs(10.0)

func _join(s) -> void:
	await _soak("join")
	await _wait_line("#sk done", 120.0)
	await _secs(3.0)
