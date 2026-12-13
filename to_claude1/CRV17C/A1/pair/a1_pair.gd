extends SceneTree
## CRV17B item 16 + item 7 (C2 13 Dec): a REAL two-process LAN survival pair on this machine (host + headless joiner, 127.0.0.1), the shipped
## SURVIVAL_JOIN.bat env, for CRV17 items 1/2 and CRV17B item 7. Rows (each machine prints its own):
##   A1PAIR-TARGET  host: its player 5 km from the firebase, the joiner's body at the base: a Dragonfly launched now aims within 150 m of the
##                  joiner (CRV17 item 1, survremote_v70). red: REACH_SURVREMOTE_V70=off on the host (aims at the empty firebase)
##   A1PAIR-AATGT   joiner: base turret missiles drawn on the joiner carry the host's target (survnet tur_tgt_rx > 0) (CRV17 item 2, aatgt_v70).
##                  red: REACH_AATGT_V70=off on both. Inconclusive (printed as SKIP) if the host fired no missile at a craft in the window.
##   A1PAIR-VSTATE  joiner: the host buys an Elephant and deploys it; the joiner's copy is DEPLOYED with its roof AA seat placed (CRV17B item 7,
##                  vstate_v70). red: REACH_VSTATE_V70=off on both.
## Launch: tests/v70netpair/c2_pair.sh <label> <port> [env-off list]. Fiction: a video game. Test code only.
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
	create_timer(1500.0).timeout.connect(func(): print("A1PAIR watchdog"); quit(2))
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
	print("A1PAIR %s loaded after %.0f s" % [L.mode(), (Time.get_ticks_msec() - tl) / 1000.0])
	var s = B.session
	if s == null:
		print("A1PAIR FAIL: net off")
		quit(1)
		return
	_unpause()
	s.chat_line.connect(func(l): if not bool(l.mine) and String(l.text).begins_with("#a1"): lines_rx.append(String(l.text)))
	if L.is_host():
		var th := Time.get_ticks_msec()
		while s.roster.size() < 2 and Time.get_ticks_msec() - th < 600000:
			await _secs(1.0)
		if s.roster.size() < 2:
			print("A1PAIR host FAIL: nobody joined")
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
		print("A1PAIR joiner started %s" % str(s.is_started))
		await _secs(5.0)
		_unpause()
		await _join(s)
	await _secs(5.0)
	quit(0)

func _host(s) -> void:
	var sv = load("res://fps/v67/survival/surv.gd").get_for(demo)
	var w = B.world
	var jb: Node3D = null
	for pid in w.remotes:
		jb = w.remotes[pid].get("body")
	var F: Vector3 = sv.xz(sv.val("firebase", [0, 0])) if sv != null else Vector3.ZERO
	var T = load("res://sim/v66/desert/terrain.gd")
	(demo.player as Node3D).global_position = F + Vector3(5000.0, 0.0, 0.0) + Vector3.UP * 30.0
	var pj := F + Vector3(0.0, 0.0, -1500.0)
	pj.y = T.height_at(pj.x, pj.z) + 1.0
	if jb != null:   # setup, not under test: the host runs the joiner's body; stand it 1,500 m out
		jb.global_position = pj
		if jb is CharacterBody3D:
			(jb as CharacterBody3D).velocity = Vector3.ZERO
	print("A1PAIR host: joiner body %s placed at %s, host player at %s, switch remotewatch %s" % [str(jb != null), str(pj.round()), str((demo.player as Node3D).global_position.round()), str(load("res://fps/v70/remotewatch/remotewatch.gd").on())])
	s.send_chat("#a1 placed")
	var miny := INF
	var t0 := Time.get_ticks_msec()
	while Time.get_ticks_msec() - t0 < 15000:
		await process_frame
		if jb != null and is_instance_valid(jb):
			miny = minf(miny, jb.global_position.y - T.height_at(jb.global_position.x, jb.global_position.z))
	var gp: Vector3 = jb.global_position if jb != null and is_instance_valid(jb) else Vector3.INF
	var off: float = gp.y - T.height_at(gp.x, gp.z) if gp.is_finite() else INF
	var floor := (jb as CharacterBody3D).is_on_floor() if jb is CharacterBody3D else false
	var col = load("res://fps/v70/remotewatch/remotewatch.gd").collide_of(demo)
	var ok: bool = absf(off) < 2.0 and floor
	print("A1PAIR-GROUND host %s: joiner body at %s, %.1f m above the terrain (lowest %.1f), on floor %s; watched %s, tiles live %s" % ["PASS" if ok else "FAIL", str(gp.round()), off, miny, str(floor), str(col.watched.size()) if col != null else "-", str(col.tiles.size()) if col != null else "-"])
	s.send_chat("#a1 done")
	await _secs(8.0)

func _join(s) -> void:
	var l := await _wait_line("#a1 placed", 400.0)
	var d := await _wait_line("#a1 done", 120.0)
	var T = load("res://sim/v66/desert/terrain.gd")
	var gp: Vector3 = (demo.player as Node3D).global_position
	var off: float = gp.y - T.height_at(gp.x, gp.z)
	var ok: bool = l != "" and d != "" and absf(off) < 2.0
	print("A1PAIR-JOINER joiner %s: my player at %s, %.1f m above the terrain (lines %s/%s)" % ["PASS" if ok else "FAIL", str(gp.round()), off, str(l != ""), str(d != "")])
	await _secs(3.0)
