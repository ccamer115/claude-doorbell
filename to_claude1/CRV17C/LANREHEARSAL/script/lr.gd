extends SceneTree
## CRV17C REFILL 34 LAN REHEARSAL (port of the PAIRSOAK script to the G17STACK tree: no killfeednet/killcredit/seatrole/driveseq there)
## CRV17C REFILL 26 PAIRSOAK (Claude2 cloud, 13 Dec 2026): a real-ENet pair soak of the combined Monday stack. Test code only. Fiction: a video game.
## Host + joiner A (stays) + joiner B (plays, leaves cleanly, rejoins) on 127.0.0.1; ps_soak.sh runs it. Role by env PS_ROLE = host | A | B.
## The fight runs on the HOST's clock in 60 s cycles (every process reads it: host now_ms, joiner host_ms_now), seconds 48-60 of each cycle are QUIET
## (no scripted hits, no spawns) and second 56 is the CHECKPOINT where every process prints a state hash of what it can see.
## The joiners hurt the host's soldiers the way their weapons do: the local proxy's take_damage(..., -1000, gun) -> client_world.emit -> T_HIT claim
## (rifle "player_rifle", grenade "grenade_frag" from a burst point, tank shell "vehicle_blast" from the Scorpion seat, craft gun "craft_gun" from the
## craft seat if one could be boarded), AirDmg on an Amalgam craft (-> OP_AIRHIT claim), the strike designator's request on their own feet (-> OP_STRIKE),
## possession.enter / SeatV58.set_player_role / exit_vehicle (seat claim, seat swap -> seatrole op 3), session.send_chat, req.request (LANVEH buy).
## The host keeps 3 stationary Amalgam grunts (spawn_dummy) 18-30 m from each joiner, parks a Scorpion and a Warthog by joiner A, and kills one grunt
## of its own each cycle (second 30). Prints PSH / PSA / PSB lines; the summary line of each process starts "PS<role> SUM".
const L := preload("res://fps/v67/net/loader.gd")
const B := preload("res://fps/v67/net/boot.gd")
var demo: Node3D
var role := "host"
var tag := "PSH"
var ev := {}            ## counts printed in the summary
var fmax := 0.0          ## host: the longest frame after the fight began (ms)
var fslow := 0           ## frames over 50 ms
var frames := 0
var _fight := false
var _mk_prev := 99.0
var _kx_prev := 99.0
var _attacking := false  ## this process is in one of its own scripted hit windows (markers then are its own)
var _alive_prev := true

func _initialize() -> void:
	role = OS.get_environment("PS_ROLE")
	tag = "PSH" if role == "host" else "PS" + role
	var doc = JSON.parse_string(FileAccess.get_file_as_string("res://data/ui/tests_menu_v59.json"))
	for r in load("res://tests/v67net/net_row.gd")._rows(doc):
		if String(r.get("id", "")) == "v66_desert_play_medium":
			for k in (r.get("env", {}) as Dictionary):
				if OS.get_environment(String(k)) == "":
					OS.set_environment(String(k), String(r.env[k]))
	root.size = Vector2i(1280, 720)
	demo = (load("res://fps/scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(demo)
	create_timer(float(OS.get_environment("PS_MAX_S")) if OS.get_environment("PS_MAX_S") != "" else 1800.0).timeout.connect(func(): _sum("watchdog"); quit(2))
	process_frame.connect(_frame)
	_run.call_deferred()


func _mod(p: String):   # a module that may not be in this tree (Monday's), null if absent
	return load(p) if ResourceLoader.exists(p) else null

func _stats(p: String) -> String:
	var m = _mod(p)
	return str(m.stats) if m != null else "absent"

func _on(p: String) -> String:
	var m = _mod(p)
	return str(m.on()) if m != null else "absent"

var feed_names := {}     ## killer name -> rows seen in this machine's HUD feed
var _feed_seen := 0
var tag_found := ""      ## n16: a Label3D over the host's proxy on a joiner

func c(k: String, n := 1) -> void:
	ev[k] = int(ev.get(k, 0)) + n

func _frame() -> void:
	if _fight:
		var dt_ms := get_root().get_process_delta_time() * 1000.0
		var seated := role != "host" and demo.get("possession") != null and String(demo.possession.get("mode")) != "ON_FOOT"
		var km := "fmax_seated" if seated else "fmax_foot"
		ev[km] = maxi(int(ev.get(km, 0)), int(dt_ms))
		if seated and Engine.get_process_frames() % 30 == 0:
			var sv = demo.possession.get("seat")
			c("n14_seat_samples")
			if sv == null or not is_instance_valid(sv) or not (sv as Node3D).is_visible_in_tree():
				c("n14_seat_hidden")
		frames += 1
		fmax = maxf(fmax, dt_ms)
		if dt_ms > 50.0:
			fslow += 1
	var FB = load("res://fps/v64/feel/feel_bus.gd")
	if FB.live() and FB.d != null and FB.d.hud != null:   # hit markers / kill crosses this machine draws, own window vs not
		var h = FB.d.hud
		var ma := float(h.get("marker_age"))
		var ka := float(h.get("killx_age"))
		if ma < _mk_prev - 0.001 and ma < 0.05:
			c("marker_own" if _attacking else "marker_foreign")
		if ka < _kx_prev - 0.001 and ka < 0.05:
			c("killx_own" if _attacking else "killx_foreign")
		_mk_prev = ma
		_kx_prev = ka
		var fr: Array = h.get("feed_rows")
		for r in fr:
			if not r.has("_ps"):
				r["_ps"] = true
				_feed_seen += 1
				feed_names[String(r.get("a", ""))] = int(feed_names.get(String(r.get("a", "")), 0)) + 1
	if role != "host" and demo.get("player") != null:   # own deaths and respawns
		var alive := _alive()
		if alive != _alive_prev:
			c("respawn" if alive else "death")
			print("%s %s at host s %.1f at %s" % [tag, "RESPAWN" if alive else "DEATH", _hs(), str((demo.player as Node3D).global_position.round())])
			if alive:
				_snap_check.call_deferred((demo.player as Node3D).global_position)
		_alive_prev = alive

func _snap_check(at: Vector3) -> void:   # n20: where the body is 3 s after the respawn vs where it appeared (no input is sent meanwhile)
	await _secs(3.0)
	var d := (demo.player as Node3D).global_position.distance_to(at)
	ev["n20_snap_max_cm"] = maxi(int(ev.get("n20_snap_max_cm", 0)), int(d * 100.0))
	print("%s n20 respawn drift %.2f m in 3 s" % [tag, d])

func _tag_check() -> void:   # n16: a Label3D with the host's name somewhere in my scene
	var hits := []
	for n in root.find_children("*", "Label3D", true, false):
		if String((n as Label3D).text).contains("Host"):
			hits.append("%s vis %s" % [str(n.get_path()).right(60), str((n as Node3D).is_visible_in_tree())])
	tag_found = "yes " + str(hits.slice(0, 2)) if not hits.is_empty() else "no"
	print("%s n16 host tag %s" % [tag, tag_found])

func _alive() -> bool:
	var p = demo.get("player")
	if p == null or not is_instance_valid(p):
		return false
	var v = demo.get("vitals")
	if v != null and v.get("health") != null:
		return float(v.get("health")) > 0.0
	return true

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

func _hs() -> float:   # the host's clock, seconds
	var w = B.world
	if w == null:
		return -1.0
	if role == "host":
		return float(w.now_ms()) / 1000.0
	var h: float = w.host_ms_now()
	return h / 1000.0 if h == h and absf(h) < 1e12 else -1.0

func _quiet() -> bool:
	return fmod(_hs(), 60.0) >= 48.0

func _vn():
	return load("res://fps/v67/vehnet/vehnet.gd").node

func _run() -> void:
	var tl := Time.get_ticks_msec()
	while not _loaded() and Time.get_ticks_msec() - tl < 900000:
		await process_frame
	_unpause()
	demo.qa_mode = true
	print("%s loaded (switches: killfeednet %s killcredit %s seatrole %s driveseq %s strike %s)" % [tag, _on("res://fps/v70/killfeednet/killfeednet.gd"), _on("res://fps/v70/killcredit/killcredit.gd"),
		_on("res://fps/v70/seatrole/seatrole.gd"), _on("res://fps/v70/driveseq/driveseq.gd"), OS.get_environment("REACH_STRIKE_V69")])
	if role == "host":
		await _host()
	else:
		await _join()

# ------------------------------------------------------------------ host
func _host() -> void:
	var s = B.session
	while s.roster.size() < 3:
		await _secs(1.0)
		_unpause()
	s.start_game()
	var w = null
	while true:
		await _secs(1.0)
		_unpause()
		w = B.world
		if w == null or w.remotes.size() < 2:
			continue
		var ok := true
		for pid in w.remotes:
			ok = ok and int(w.remotes[pid].get("net_id", 0)) > 0 and w.remotes[pid].get("body") != null
		if ok:
			break
	print("PSH all in at host s %.1f" % _hs())
	_inventory()
	_fight = true
	var t_end := _hs() + float(OS.get_environment("PS_FIGHT_S") if OS.get_environment("PS_FIGHT_S") != "" else "720")
	var last_ck := -1
	var last_own := -1
	var last_park := -100.0
	var pens := {}   # joiner net id -> [grunt nodes]
	while _hs() < t_end:
		await _secs(0.5)
		_unpause()
		w = B.world
		var cy := int(_hs() / 60.0)
		var sec := fmod(_hs(), 60.0)
		if not _quiet():
			for pid in w.remotes:
				var r = w.remotes[pid]
				if r.get("body") == null or not is_instance_valid(r.body):
					continue
				_pen(pens, int(r.net_id), (r.body as Node3D).global_position)
			if _hs() - last_park > 20.0:
				last_park = _hs()
				_park(w)
		var vn = _vn()
		if vn != null:
			for k in vn.seats.keys():
				if int(k) < vn.list.size() and is_instance_valid(vn.list[k]):
					c("n14_host_seated_samples")
					if not (vn.list[k] as Node3D).is_visible_in_tree():
						c("n14_host_seated_hidden")
		if sec >= 30.0 and sec < 33.0 and last_own != cy:
			last_own = cy
			_attacking = true
			_host_kill(w)
			await _secs(0.6)
			_attacking = false
		if sec >= 56.0 and last_ck != cy:
			last_ck = cy
			_checkpoint(cy)
		if int(_hs()) % 30 == 0 and sec - floor(sec) < 0.5:
			print("PSH t %.0f frame max %.1f ms slow %d frames %d remotes %d hits_in %s" % [_hs(), fmax, fslow, frames, w.remotes.size(), str(w.hits_in)])
	_sum("end")
	await _secs(8.0)
	quit(0)

func _inventory() -> void:
	var vn = _vn()
	if vn == null:
		print("PSH no vehnet")
		return
	var i := 0
	for v in vn.list:
		if is_instance_valid(v):
			print("PSH VEH %d %s actor %s hog %s role %s at %s" % [i, v.name, str(v.get("actor_id")), str(v.get("hog") != null), str(v.get("role")), str((v as Node3D).global_position.round())])
		i += 1
	var cr := _cov_crafts()
	print("PSH cov crafts %d" % cr.size())

func _cov_crafts() -> Array:   # the parked Banshee (an Amalgam craft in the vehicle list)
	var out := []
	var vn = _vn()
	if vn != null:
		for x in vn.list:
			if is_instance_valid(x) and str(x.get("actor_id")) == "banshee":
				out.append(x)
	return out

const PARK := {"scorpion": Vector3(7, 0, 0), "warthog_rocket": Vector3(-7, 0, 0), "banshee": Vector3(0, 0, 14)}
var _parked := {}
func _park(w) -> void:   # a Scorpion and a Warthog next to joiner A (the first joiner), host authority (vehnet sends their state)
	var vn = _vn()
	if vn == null:
		return
	var a_body = null
	for pid in w.remotes:
		if String(w.remotes[pid].name) == "FriendA" and w.remotes[pid].get("body") != null:
			a_body = w.remotes[pid].body
	if a_body == null or not is_instance_valid(a_body):
		return
	var ap: Vector3 = (a_body as Node3D).global_position
	for want in PARK:
		var v = _parked.get(want)
		if v == null or not is_instance_valid(v):
			for x in vn.list:
				if is_instance_valid(x) and str(x.get("actor_id")) == want:
					v = x
					break
		if v == null:
			continue
		_parked[want] = v
		var seated := false
		for k in vn.seats.keys():
			if int(k) < vn.list.size() and vn.list[k] == v:
				seated = true
		var tgt: Vector3 = ap + PARK[want]
		if not seated and (v as Node3D).global_position.distance_to(tgt) > 12.0:
			(v as Node3D).global_position = Vector3(tgt.x, ap.y + 1.2, tgt.z)
			if v is RigidBody3D:
				(v as RigidBody3D).linear_velocity = Vector3.ZERO
				(v as RigidBody3D).angular_velocity = Vector3.ZERO
			c("park_" + want)

func _pen(pens: Dictionary, nid: int, at: Vector3) -> void:
	var d = demo.get("soldiers")
	var keep: Array = []
	for g in pens.get(nid, []):
		if is_instance_valid(g) and bool(g.alive):
			keep.append(g)
	var n := 0
	while keep.size() < 3 and n < 3:
		n += 1
		var ang := randf() * TAU
		var g = d.spawn_dummy("cov", "cov_grunt", at + Vector3(cos(ang), 0, sin(ang)) * randf_range(18.0, 30.0), ang + PI)
		if g != null:
			g.invulnerable = false   # spawn_dummy makes a gauge target invulnerable; the soak's grunts stand still but die
			keep.append(g)
			c("pen_spawned")
	pens[nid] = keep

func _host_kill(w) -> void:   # one grunt of the host's own, by its own body (-1000), a rifle round's worth to the torso
	var d = demo.get("soldiers")
	var p: Node3D = demo.player
	var g = d.spawn_dummy("cov", "cov_grunt", p.global_position + Vector3(12, 0, 4), 0.0)
	if g == null:
		return
	g.invulnerable = false
	await _secs(0.2)
	g.take_damage(100000.0, "torso", p.global_position, -1000, "player_rifle")
	c("host_kills")

func _hash(a: Array) -> String:
	a.sort()
	return str(a).sha256_text().left(10)

func _checkpoint(cy: int) -> void:
	var w = B.world
	var d = demo.get("soldiers")
	var alive: Array = []
	for s in d.soldiers:
		if is_instance_valid(s) and bool(s.alive):
			var nid := int(w.ids.get(s.get_instance_id(), 0))
			if nid > 0:
				alive.append(nid)
	var P = load("res://fps/points/points.gd")
	var book: Array = []
	for pid in w.remotes:
		book.append("%s=%d" % [String(w.remotes[pid].name), int(P.ledger.points("net:%d" % int(pid)))])
	book.sort()
	print("PSH CK %d alive %d hash %s feed %d book %s kc %s" % [cy, alive.size(), _hash(alive), _feed_seen, ",".join(book), _stats("res://fps/v70/killcredit/killcredit.gd")])

# ------------------------------------------------------------------ joiners
func _join() -> void:
	var w = null
	var t0 := Time.get_ticks_msec()
	while (w == null or int(w.get("c_latest")) <= 0 or _hs() < 0.0) and Time.get_ticks_msec() - t0 < 900000:
		await _secs(1.0)
		_unpause()
		w = B.world
	await _secs(8.0)
	_fight = true
	var plan: Array = (OS.get_environment("PS_PLAN")).split(",")
	var c0 := int(_hs() / 60.0) + 1
	print("%s in at host s %.1f net id %d plan %s from cycle %d" % [tag, _hs(), int(w.my_net_id), str(plan), c0])
	await _tag_check()
	var last_ck := -1
	var done := {}
	while true:
		await _secs(0.25)
		_unpause()
		w = B.world
		if w == null or not B.session.connected:
			print("%s host gone at %.1f" % [tag, _hs()])
			break
		var cy := int(_hs() / 60.0)
		var sec := fmod(_hs(), 60.0)
		if sec >= 56.0 and last_ck != cy:
			last_ck = cy
			_jcheck(cy)
		var k := cy - c0
		if k < 0 or sec < 3.0 or sec >= 46.0 or done.has(cy):
			continue
		done[cy] = true
		var what := String(plan[k]) if k < plan.size() else "rifle"
		if what == "leave":
			_sum("leave")
			await _secs(1.0)
			B.session.stop()
			await _secs(2.0)
			quit(0)
			return
		print("%s cycle %d (+%d) does %s at host s %.1f" % [tag, cy, k, what, _hs()])
		await call("_do_" + what)
	_sum("host gone")
	quit(0)

func _targets(rng: float) -> Array:   # live Amalgam proxies near me with a clear line from my eyes, nearest first
	var cw = demo.get("soldiers")
	var p: Node3D = demo.player
	var out: Array = []
	if cw == null or p == null:
		return out
	for id in cw.by_id:
		var s = cw.by_id[id]
		if not is_instance_valid(s) or not bool(s.get("alive")) or String(s.get("team")) == "unsc":
			continue
		var dd := (s as Node3D).global_position.distance_to(p.global_position)
		if dd <= rng:
			out.append([dd, s])
	out.sort_custom(func(a, b): return a[0] < b[0])
	return out.map(func(x): return x[1])

func _hit_until_dead(s, gun: String, dmg: float, burst := false) -> bool:
	var p: Node3D = demo.player
	for i in 14:
		if not is_instance_valid(s) or not bool(s.get("alive")) or _quiet():
			break
		var chest: Vector3 = s.chest_pos() if s.has_method("chest_pos") else (s as Node3D).global_position + Vector3.UP * 1.1
		var from: Vector3 = (s as Node3D).global_position + Vector3(1.5, 0.1, 0.0) if burst else p.global_position + Vector3.UP * 1.6
		if gun == "player_rifle":   # the rifle's own order (rifle.gd:236): player_shot (muzzle -> hit point) first, then the hit
			var cw = demo.get("soldiers")
			if cw != null and cw.has_method("player_shot"):
				cw.player_shot(p.global_position + Vector3.UP * 1.6, chest, {}, false)
		s.take_damage(dmg, "torso", from, -1000, gun)
		c("claims_" + gun)
		await _secs(0.35)
	await _secs(1.5)   # the host's answer (the proxy dies by snapshot)
	var dead := not is_instance_valid(s) or not bool(s.get("alive"))
	c(("kill_" if dead else "nokill_") + gun)
	return dead

func _attack(gun: String, dmg: float, n: int, burst := false) -> void:
	_attacking = true
	var got := 0
	for t in 12:
		if got >= n or _quiet():
			break
		var ts := _targets(70.0)
		if ts.is_empty():
			await _secs(2.0)
			continue
		if await _hit_until_dead(ts[0], gun, dmg, burst):
			got += 1
	print("%s %s kills %d/%d" % [tag, gun, got, n])
	await _secs(1.0)
	_attacking = false

func _do_rifle() -> void:
	await _attack("player_rifle", 40.0, 3)

func _do_grenade() -> void:
	await _attack("grenade_frag", 140.0, 2, true)

func _near_vehicle(want: String):
	var vn = _vn()
	if vn == null:
		return null
	var p: Node3D = demo.player
	var best = null
	var bd := 40.0
	for v in vn.list:
		if is_instance_valid(v) and str(v.get("actor_id")) == want:
			var dd := (v as Node3D).global_position.distance_to(p.global_position)
			if dd < bd:
				bd = dd
				best = v
	return best

func _local_park(want: String) -> void:   # the joiner's copy of the vehicle the host parked by joiner A (vehnet sends only seated vehicles' motion)
	var vn = _vn()
	var p: Node3D = demo.player
	for x in vn.list:
		if is_instance_valid(x) and str(x.get("actor_id")) == want:
			var t: Vector3 = p.global_position + PARK[want]
			(x as Node3D).global_position = Vector3(t.x, p.global_position.y + 1.2, t.z)
			if x is RigidBody3D:
				(x as RigidBody3D).linear_velocity = Vector3.ZERO
			c("local_park_" + want)
			print("%s local park %s at %s (list %d)" % [tag, x.name, str(t.round()), vn.list.size()])
			return
	print("%s local park: no %s in vehnet list (%d)" % [tag, want, vn.list.size()])

func _board(want: String) -> bool:
	var vn = _vn()
	for tries in 3:   # the host checks the claim against ITS copy of my body and of the vehicle: let both settle, then try again
		if _near_vehicle(want) == null or tries > 0:
			_local_park(want)
			await _secs(2.0)
		var v = _near_vehicle(want)
		if v == null:
			print("%s no %s within 40 m" % [tag, want])
			c("board_none_" + want)
			return false
		var p: Node3D = demo.player
		p.global_position = (v as Node3D).global_position + Vector3(0, 0.5, 3.5)   # a few steps (the host's copy follows before the claim)
		await _secs(6.0)
		demo.possession.enter(v, false)
		await _secs(3.0)
		var own := int(vn.get("own")) if vn != null else -1
		print("%s board %s try %d own %d" % [tag, v.name, tries + 1, own])
		if own >= 0:
			c("board_ok_" + want)
			return true
		if String(demo.possession.get("mode")) != "ON_FOOT":
			demo.possession.exit_vehicle()
			await _secs(1.0)
	c("board_refused_" + want)
	return false


func _leave_seat() -> void:
	if String(demo.possession.get("mode")) != "ON_FOOT":
		demo.possession.exit_vehicle()
		await _secs(2.0)
		c("exit")

func _do_tank() -> void:
	if await _board("scorpion"):
		await _attack("vehicle_blast", 150.0, 2)
	await _leave_seat()

func _do_swap() -> void:
	if await _board("warthog_rocket"):
		var v = demo.possession.get("seat")
		var S = load("res://fps/v58/seat_v58.gd")
		for r in ["gunner", "driver", "gunner", "driver"]:
			S.set_player_role(v, r)
			c("swap_" + r)
			await _secs(3.0)
		print("%s seatrole stats %s" % [tag, _stats("res://fps/v70/seatrole/seatrole.gd")])
	await _leave_seat()

func _do_craft() -> void:
	if _near_vehicle("banshee") == null:
		_local_park("banshee")
		await _secs(2.0)
	var cr := _cov_crafts()
	if cr.is_empty():
		print("%s no Amalgam craft to shoot" % tag)
		c("craft_none")
		return
	_attacking = true
	var AD = load("res://fps/v66/crash/airdmg.gd")
	var craft = cr[0]
	for i in 20:
		if not is_instance_valid(craft) or _quiet():
			break
		AD.damage(demo, craft, 60.0, "small", {"team": "unsc", "id": -1000, "label": "craft_gun"}, "hull", Vector3.INF)
		c("claims_craft_gun")
		await _secs(0.5)
	_attacking = false

func _do_strike() -> void:   # the missile salvo on my own feet: the host runs it, I die
	var n = demo.find_child("StrikeV69", true, false)
	if n == null:
		print("%s no strike node (strike_v69 off)" % tag)
		c("strike_none")
		return
	var P = load("res://fps/points/points.gd")
	var res: Dictionary = n.request(P.local_seat, "missile", (demo.player as Node3D).global_position)
	print("%s strike request %s (credits %d)" % [tag, str(res), int(P.ledger.points(P.local_seat))])
	c("strike_ok" if bool(res.get("ok")) else "strike_refused")
	await _secs(20.0)

func _do_chat() -> void:
	B.session.send_chat("%s says hi at %.0f" % [OS.get_environment("REACH_NET_NAME_V67"), _hs()])
	c("chat_tx")
	await _secs(3.0)

func _do_buy() -> void:
	var rq = demo.get("req_v58")
	if rq == null:
		print("%s no req panel" % tag)
		c("buy_none")
		return
	var P = load("res://fps/points/points.gd")
	var res: Dictionary = rq.request(P.local_seat, OS.get_environment("PS_BUY") if OS.get_environment("PS_BUY") != "" else "warthog_troop")
	print("%s buy %s (menu: %s)" % [tag, str(res), str(rq.listed().map(func(r): return String(r.id)))])
	c("buy_sent" if res.get("net_wait", false) else "buy_refused")
	await _secs(8.0)

func _jcheck(cy: int) -> void:
	var w = B.world
	var cw = demo.get("soldiers")
	var alive: Array = []
	if cw != null:
		for id in cw.by_id:
			var s = cw.by_id[id]
			if is_instance_valid(s) and bool(s.get("alive")):
				alive.append(int(id))
	print("%s CK %d alive %d hash %s feed %d earned %s" % [tag, cy, alive.size(), _hash(alive), _feed_seen, _stats("res://fps/v70/killcredit/killcredit.gd")])

func _sum(why: String) -> void:
	var w = B.world
	var extra := ""
	if w != null:
		extra = " hits_in %s" % str(w.get("hits_in")) if role == "host" else " hits_out %d" % int(w.get("hits_out"))
	var sn = load("res://fps/v68/survnet/survnet.gd").node
	print("%s SUM %s ev %s frame_max_ms %.1f slow %d frames %d feed %d %s tag %s chat %d%s survnet %s seatrole %s driveseq %s" % [tag, why, str(ev), fmax, fslow, frames, _feed_seen, str(feed_names), tag_found, B.session.chat_log.size() if B.session != null else -1, extra, str(sn.stats) if is_instance_valid(sn) else "-", _stats("res://fps/v70/seatrole/seatrole.gd"),
		_stats("res://fps/v70/driveseq/driveseq.gd")])
