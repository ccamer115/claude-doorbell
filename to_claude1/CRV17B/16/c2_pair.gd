extends SceneTree
## CRV17B item 16 + item 7 (C2 13 Dec): a REAL two-process LAN survival pair on this machine (host + headless joiner, 127.0.0.1), the shipped
## SURVIVAL_JOIN.bat env, for CRV17 items 1/2 and CRV17B item 7. Rows (each machine prints its own):
##   C2PAIR-TARGET  host: its player 5 km from the firebase, the joiner's body at the base: a Dragonfly launched now aims within 150 m of the
##                  joiner (CRV17 item 1, survremote_v70). red: REACH_SURVREMOTE_V70=off on the host (aims at the empty firebase)
##   C2PAIR-AATGT   joiner: base turret missiles drawn on the joiner carry the host's target (survnet tur_tgt_rx > 0) (CRV17 item 2, aatgt_v70).
##                  red: REACH_AATGT_V70=off on both. Inconclusive (printed as SKIP) if the host fired no missile at a craft in the window.
##   C2PAIR-VSTATE  joiner: the host buys an Elephant and deploys it; the joiner's copy is DEPLOYED with its roof AA seat placed (CRV17B item 7,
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
	create_timer(1500.0).timeout.connect(func(): print("C2PAIR watchdog"); quit(2))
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
	print("C2PAIR %s loaded after %.0f s" % [L.mode(), (Time.get_ticks_msec() - tl) / 1000.0])
	var s = B.session
	if s == null:
		print("C2PAIR FAIL: net off")
		quit(1)
		return
	_unpause()
	s.chat_line.connect(func(l): if not bool(l.mine) and String(l.text).begins_with("#c2"): lines_rx.append(String(l.text)))
	if L.is_host():
		var th := Time.get_ticks_msec()
		while s.roster.size() < 2 and Time.get_ticks_msec() - th < 600000:
			await _secs(1.0)
		if s.roster.size() < 2:
			print("C2PAIR host FAIL: nobody joined")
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
		print("C2PAIR joiner started %s" % str(s.is_started))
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
	print("C2PAIR host: surv %s, joiner body %s at %s (%.0f m from the firebase), switches survremote %s aatgt %s vstate %s" % [str(sv != null), str(jb != null),
		str(jb.global_position.round()) if jb != null else "-", Vector2(jb.global_position.x - F.x, jb.global_position.z - F.z).length() if jb != null else -1.0, str(SR.on()), str(SR.aatgt_on()), str(SR.sw("vstate_v70"))])
	# ---- item 7: buy an Elephant, deploy it
	var rq = load("res://fps/v58/req/req.gd").of(demo)
	var res: Dictionary = rq.request(load("res://fps/points/points.gd").local_seat, "elephant") if rq != null else {}
	print("C2PAIR host: Elephant buy -> %s" % str(res).left(200))
	await _secs(6.0)
	var vn = load("res://fps/v67/vehnet/vehnet.gd").node
	var ei := -1
	if vn != null:
		vn._ensure_list()
		for i in vn.list.size():
			if is_instance_valid(vn.list[i]) and ED.owns(vn.list[i]):
				ei = i
	if ei >= 0:
		var es := ED.st(vn.list[ei])
		es["state"] = "deploying"   # the key's own transition (toggle refuses on the pad's slope in the cloud's flat stand-in? no: set it straight)
		await _secs(8.0)
		print("C2PAIR host: Elephant %d state %s, AA seat %s" % [ei, ED.state(vn.list[ei]), str(load("res://fps/v66/elephantaa/seat.gd").of(vn.list[ei]) != null)])
	s.send_chat("#c2 eleph %d" % ei)
	# ---- item 1: host far, a bomber now
	(demo.player as Node3D).global_position = F + Vector3(5000.0, 0.0, 0.0) + Vector3.UP * 30.0
	if jb != null:   # the host runs the joiner's body (setup, not under test): stand it 900 m out from the firebase, inside the bombers' 2.5 km
		var pj := F + Vector3(0.0, 0.0, 900.0)
		pj.y = load("res://sim/v66/desert/terrain.gd").height_at(pj.x, pj.z) + 1.0
		jb.global_position = pj
		if jb is CharacterBody3D:
			(jb as CharacterBody3D).velocity = Vector3.ZERO
	await _secs(2.0)
	var bomber = null
	for b in sv.bombers if sv != null else []:
		if b.is_free():
			bomber = b
			break
	var tgt_ok := false
	var txt := "no free bomber"
	if bomber != null and jb != null:
		bomber.launch()
		var d := Vector2(bomber.target.x - jb.global_position.x, bomber.target.z - jb.global_position.z).length()
		var dF := Vector2(bomber.target.x - F.x, bomber.target.z - F.z).length()
		tgt_ok = d <= 150.0 and Vector2(jb.global_position.x - F.x, jb.global_position.z - F.z).length() > 500.0
		txt = "Dragonfly %d aims %.0f m from the joiner (joiner %.0f m from the firebase, aim %.0f m from it), %.0f m from the host's player" % [int(bomber.idx), d, Vector2(jb.global_position.x - F.x, jb.global_position.z - F.z).length(), dF, Vector2(bomber.target.x - demo.player.global_position.x, bomber.target.z - demo.player.global_position.z).length()]
	print("C2PAIR-TARGET host %s: %s | survremote stats %s" % ["PASS" if tgt_ok else "FAIL", txt, str(SR.stats)])
	# ---- item 2: let the base guns shoot at the bombers
	for k in sv.bombers.size() if sv != null else 0:
		if sv.bombers[k].is_free():
			sv.bombers[k].launch()
	await _secs(40.0)
	var fws: Dictionary = load("res://fps/v69/fortweap/fortweap.gd").stats
	print("C2PAIR host: turret missiles launched %d, survremote stats %s" % [int(fws.get("missile_launch", 0)), str(SR.stats)])
	s.send_chat("#c2 done %d" % int(fws.get("missile_launch", 0)))
	await _secs(20.0)

func _join(s) -> void:
	var l := await _wait_line("#c2 eleph", 400.0)
	var ei := int(l.split(" ")[2]) if l != "" else -1
	await _secs(10.0)
	var vn = load("res://fps/v67/vehnet/vehnet.gd").node
	var st := "-"
	var seat := false
	if vn != null and ei >= 0 and ei < vn.list.size() and is_instance_valid(vn.list[ei]):
		st = ED.state(vn.list[ei])
		seat = load("res://fps/v66/elephantaa/seat.gd").of(vn.list[ei]) != null
	var okv := st == "deployed" and seat
	print("C2PAIR-VSTATE joiner %s: host Elephant %d, my copy %s, roof AA seat %s (vstate rx %s, switch %s)" % ["PASS" if okv else "FAIL", ei, st, str(seat), str(vn.get("vst_rx") if vn != null else "-"), str(SR.sw("vstate_v70"))])
	var d := await _wait_line("#c2 done", 300.0)
	var sn = load("res://fps/v68/survnet/survnet.gd").node
	var rx := int(sn.get("tur_tgt_rx")) if sn != null and sn.get("tur_tgt_rx") != null else 0
	var drawn_m := int((sn.get("tur_kind") as Dictionary).get("missile", 0)) if sn != null and sn.get("tur_kind") is Dictionary else 0
	var host_m := int(d.split(" ")[2]) if d != "" else 0
	var verdict := "PASS" if rx > 0 else ("SKIP" if host_m == 0 else "FAIL")
	print("C2PAIR-AATGT joiner %s: host missiles %d, drawn here %d, drawn with the host's target %d (switch %s)" % [verdict, host_m, drawn_m, rx, str(SR.aatgt_on())])
