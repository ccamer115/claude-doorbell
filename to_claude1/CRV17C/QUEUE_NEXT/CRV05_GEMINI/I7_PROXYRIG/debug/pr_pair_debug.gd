extends SceneTree
## V70 PROXYRIG LAN pair (proxyrig_v70, CRV-05 Gemini item 7). A REAL two-process LAN survival pair (host + headless joiner, 127.0.0.1, the
## shipped SURVIVAL_JOIN.bat env). The host makes two Amalgam Elite dummies by the joiner: N stands 25 m off; F crouches 25 m off, then (3 s
## later) moves 90 m off and stands up, then walks 12 m. Joiner rows (on the joiner's copies of them):
##   PR-NEAR     N (drawn near): his head box sits at its own place on the drawn part it hangs on (<= 0.05 m), as before.
##   PR-FARHEAD  F, now far and standing: his head box is at head height by headclaim_v70's own rule (box y >= feet + head_pos up - 0.3 m).
##   PR-FARMOVE  F after his 12 m walk: the head box is over his body (<= 0.6 m sideways), not where he was.
##   PR-HM       F far: the claim's drawn host ms (netclock) was refreshed in the last 0.5 s (the crowd shows the newest snapshot).
## Red: REACH_PROXYRIG_V70=off on both: PR-FARHEAD and PR-HM FAIL (PR-NEAR and PR-FARMOVE pass both ways: the frozen box rides the body).
## Launch: tests/v70proxyrig/pr_pair.sh <label> <port> [KEY=VAL]. Fiction: a video game. Test code only.
const L := preload("res://fps/v67/net/loader.gd")
const B := preload("res://fps/v67/net/boot.gd")
const Terrain := preload("res://sim/v66/desert/terrain.gd")
const PR := preload("res://fps/v70/proxyrig/proxyrig.gd")
var demo: Node3D
var lines_rx: Array = []

func _initialize() -> void:
	var doc = JSON.parse_string(FileAccess.get_file_as_string("res://data/ui/tests_menu_v59.json"))
	for r in load("res://tests/v67net/net_row.gd")._rows(doc):
		if String(r.get("id", "")) == "v66_desert_play_medium":
			for k in (r.get("env", {}) as Dictionary):
				if OS.get_environment(String(k)) == "":
					OS.set_environment(String(k), String(r.env[k]))
	OS.set_environment("REACH_DESERT_ARM", "nowaves")
	root.size = Vector2i(1280, 720)
	demo = (load("res://fps/scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(demo)
	create_timer(1500.0).timeout.connect(func(): print("PRPAIR watchdog"); quit(2))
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

func _row(name: String, ok: bool, txt: String) -> void:
	print("PRPAIR %s %s: %s" % [name, "PASS" if ok else "FAIL", txt])


func _run() -> void:
	var tl := Time.get_ticks_msec()
	while not _loaded() and Time.get_ticks_msec() - tl < 400000:
		await process_frame
	print("PRPAIR %s loaded after %.0f s, proxyrig %s" % [L.mode(), (Time.get_ticks_msec() - tl) / 1000.0, str(PR.on())])
	var s = B.session
	if s == null:
		print("PRPAIR FAIL: net off")
		quit(1)
		return
	_unpause()
	s.chat_line.connect(func(l): if not bool(l.mine) and String(l.text).begins_with("#pr"): lines_rx.append(String(l.text)))
	if L.is_host():
		var th := Time.get_ticks_msec()
		while s.roster.size() < 2 and Time.get_ticks_msec() - th < 600000:
			await _secs(1.0)
		if s.roster.size() < 2:
			print("PRPAIR host FAIL: nobody joined")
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
		await _secs(5.0)
		_unpause()
		await _join(s)
	await _secs(4.0)
	quit(0)

func _face(from: Vector3, to: Vector3) -> float:
	var d := to - from
	return atan2(-d.x, -d.z)

func _ground(p: Vector3) -> Vector3:
	p.y = float(load("res://sim/v66/desert/terrain.gd").floor_at(p.x, p.z))
	return p

func _host(s) -> void:
	var w = B.world
	var pid := 0
	for k in w.remotes:
		pid = int(k)
	var jb: Node3D = w.remotes[pid].body
	var d = w.game.get("soldiers")
	var c0: Vector3 = jb.global_position
	var pn := _ground(c0 + Vector3(25.0, 0.0, 0.0))
	var pf := _ground(c0 + Vector3(0.0, 0.0, 25.0))
	var n = d.spawn_dummy("cov", "cov_elite", pn, _face(pn, c0), false)
	var f = d.spawn_dummy("cov", "cov_elite", pf, _face(pf, c0), true)
	f.crouch = 1.0
	print("PRPAIR host: N %s at %s, F %s at %s crouch %.2f" % [str(n.id), str(pn.round()), str(f.id), str(pf.round()), float(f.crouch)])
	await _secs(1.0)
	var nn := int(w.ids.get(n.get_instance_id(), 0))
	var fn := int(w.ids.get(f.get_instance_id(), 0))
	print("PRPAIR host: net ids N %d F %d" % [nn, fn])
	s.send_chat("#pr ids %d %d" % [nn, fn])
	await _secs(4.0)
	var pf2 := _ground(c0 + Vector3(0.0, 0.0, 90.0))
	f.global_position = pf2
	f.crouch_goal = 0.0
	f.crouch = 0.0
	print("PRPAIR host: F moved to %s and stood (crouch %.2f)" % [str(pf2.round()), float(f.crouch)])
	s.send_chat("#pr far")
	await _wait_line("#pr measured", 60.0)
	var pf3 := _ground(pf2 + Vector3(12.0, 0.0, 0.0))
	f.global_position = pf3
	s.send_chat("#pr walked")
	await _wait_line("#pr done", 60.0)

func _head_box(p) -> Node3D:
	for hb in p.hitboxes:
		if is_instance_valid(hb) and String((hb as Node).get_meta("part", "")) == "head":
			return hb
	return null

func _join(s) -> void:
	var l := await _wait_line("#pr ids", 400.0)
	if l == "":
		return
	var parts := l.split(" ")
	var nid := int(parts[2])
	var fid := int(parts[3])
	var cw = B.world.get("cw") if B.world != null else null
	var tw := Time.get_ticks_msec()
	while cw != null and not ((cw.by_id as Dictionary).has(nid) and (cw.by_id as Dictionary).has(fid)) and Time.get_ticks_msec() - tw < 20000:
		await process_frame
	await _secs(3.0)
	if cw == null or not (cw.by_id as Dictionary).has(nid) or not (cw.by_id as Dictionary).has(fid):
		_row("PR-NEAR", false, "no joiner copy of the dummies")
		return
	var n = cw.by_id[nid]
	var hb_n := _head_box(n)
	var rig_n = n.get("hitrig_v63")
	var dh: Node3D = (rig_n.drawn_of.get(hb_n) if rig_n != null else hb_n.get_parent()) if hb_n != null else null   # the drawn part the box hangs on (the rig keeps its local place)
	await process_frame
	var dn := hb_n.global_position.distance_to(dh.global_transform * hb_n.transform.origin) if hb_n != null and dh != null else INF
	var cam := demo.get_viewport().get_camera_3d()
	_row("PR-NEAR", dn <= 0.05, "N %.0f m from my camera, model drawn %s: head box %.3f m from its place on his drawn part (rig %s)" % [cam.global_position.distance_to(n.global_position), str(n.model.visible), dn, str(n.get("hitrig_v63") != null)])
	if (await _wait_line("#pr far", 60.0)) == "":
		return
	await _secs(2.5)
	var f = cw.by_id[fid]
	var hb := _head_box(f)
	var feet: Vector3 = f.global_position
	var up: float = (f.head_pos() as Vector3).y - feet.y
	var need: float = feet.y + up - 0.3
	var ok := hb != null and hb.global_position.y >= need
	_row("PR-FARHEAD", ok, "F %.0f m from my camera (crowd took him: model visible %s), crouch now %.2f: head box y %.2f vs headclaim's line %.2f (feet %.2f + %.2f - 0.3)" % [cam.global_position.distance_to(feet), str(f.model.visible), float(f.crouch), hb.global_position.y if hb != null else -1.0, need, feet.y, up])
	var rg = f.get("hitrig_v63")
	if rg != null:
		var hp = rg.by_name.get("Hips")
		var chain := []
		var nd: Node = hb.get_parent() if hb != null else null
		while nd != null and nd != f:
			chain.append("%s y%.2f" % [String(nd.name), (nd as Node3D).position.y if nd is Node3D else 0.0])
			nd = nd.get_parent()
		print("PRPAIR joiner F head box chain (box parent up to the body): %s; rig poses %d, poseskip skipped %d, rig _copied %s; drawn Head part %s" % [" < ".join(chain), int(rg.poses), int(rg.skipped_v70), str(rg._copied), str((f.parts as Dictionary).get("Head").global_position.y - feet.y) if (f.parts as Dictionary).has("Head") else "-"])
		print("PRPAIR joiner F rig: root local %s, hips local y %s, head box local %s / parent %s, model scale %s top_level %s, hips_home %.2f, model pos %s" % [str(rg.root.transform.origin), str(hp.position.y) if hp != null else "-", str(hb.position) if hb != null else "-", String(hb.get_parent().name) if hb != null else "-", str(f.model.scale), str(f.model.top_level), float(rg.hips_home), str(f.model.position)])
	var m = f.motion
	var age: float = float(m.now_s()) - float(m._drawn_at)
	_row("PR-HM", age <= 0.5, "F far: the claim's drawn host ms was set %.2f s ago (hm %.0f)" % [age, float(m._drawn_hms)])
	s.send_chat("#pr measured")
	if (await _wait_line("#pr walked", 60.0)) == "":
		return
	await _secs(2.5)
	var side := Vector2(hb.global_position.x - f.global_position.x, hb.global_position.z - f.global_position.z).length() if hb != null else INF
	_row("PR-FARMOVE", side <= 0.6, "F after a 12 m walk: head box %.2f m sideways from his body at %s (proxyrig stats %s)" % [side, str(f.global_position.round()), str(PR.stats)])
	s.send_chat("#pr done")
