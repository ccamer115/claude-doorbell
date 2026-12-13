extends SceneTree
## V68 SURVNET pair gauge (Claude1, 5 Dec 2026): the survival run over the network, two processes on the survival row (run_pair.sh starts both).
##   NET-SURV-MAP      the joiner's vehicle list names the host's rows (every key found, the full-name digest equal)        red: survnet off (the S4e bug)
##   NET-SURV-MIRROR   the joiner launches nothing and runs no director; its clock is the host's (<= 1.5 s)                 red: nomirror
##   NET-SURV-HIDDEN   every pooled craft's shown/hidden state on the joiner equals the host's, with >= 1 shown              red: nohidden
##   NET-SURV-CRAFT    the joiner draws the host's flying craft on the host's path (VVIEW, p95 <= 2.0 m, >= 20 samples)      red: VEH_NET_CONTROL=nosnap
##   NET-SURV-REFUSE   the joiner's copy let it into the AA chair the host's player holds: the host says no, it is put out    red: noseatcheck
##   NET-SURV-GUNSEAT  the joiner takes the AA chair (E, real key): the host marks it and the host's own E there is refused     red: noseatcheck (refuse arm)
##   NET-SURV-GUNFIRE  the joiner's AA rounds (LMB, real button) hurt a flying craft on the host (claims paid, hull lower)    red: noclaim
##   NET-SURV-CLAIMCHECK a made-up claim (the craft 400 m away) is refused                                                  red: (a check)
##   NET-SURV-TRACER   the host's base-gun shots are drawn on the joiner and the joiner's on the host                        red: (a check)
##   NET-SURV-AIRHIT   a joiner's round on a craft (AirDmg) lands on the host's hull, never on the copy's                       red: noairhit
##   NET-SURV-STATE    Firebase Command's health on the joiner follows the host's (<= 1 hp after 2 s)                       red: nostate
##   NET-SURV-BOMB     a host bomb over the joiner's body hurts the joiner's player, ONE pool: my health falls by what the    red: nobombs,
##                     host's word on my hit points (world.my_hp) falls by (Step 6f-7c)                                         localbomb
##   NET-SURV-END      the host's loss puts the host's end screen (same lines) on the joiner                                red: nostate
##   NET-SURV-OFF      SURVNET_MODE=off: no node, proto 3, no type 37 on the wire                                           (both machines)
## Aim in GUNFIRE is set by the probe (a lead on the drawn craft); the seat (E) and the trigger (LMB) are real input (Rule 12). Fiction: a video game. Test code only.
const K := preload("res://tests/v67net/keys.gd")
const L := preload("res://fps/v67/net/loader.gd")
const B := preload("res://fps/v67/net/boot.gd")
const RI := preload("res://tools/realinput/ri.gd")
const SNP := "res://fps/v68/survnet/survnet.gd"
const VNP := "res://fps/v67/vehnet/vehnet.gd"
var demo: Node3D
var lines_rx: Array = []
var VN = null
var SN = null
var off := false
var t37 := [0]
var deaths0 := -1    # SETUP GUARD (Claude2 7 Dec, Claude1 04:32Z): my player's deaths when the gates start; a death since = the set-up broke (ABORT, not FAIL)
var aborted := false
## r3 CLOCK HOLD (Claude2 7 Dec, Claude1 05:20Z): the host holds the survival clock from load until the joiner says #ready, so a slow join (3-5 min on the
## laptop) can't run the clock into the first wave before the gates. Red: SURVPAIR_RED_EARLY=1 on the host (arm early) skips the hold; the clock then runs
## while it waits, and the host must ABORT at #ready (clock moved > hold_tol_s since load). An ABORT is a broken set-up, not a FAIL.
var hold := false
var clock0 := -1.0
const HOLD_TOL_S := 5.0
## r4 WAVE DELAY (Claude2 7 Dec, Claude1 07:07Z; test only, the game's table is untouched, no invulnerability): with SURVPAIR_WAVE_DELAY_S > 0 the host, at
## the joiner's #ready, pushes every launch still to come in the run's table that many seconds later (the first troop wave at 3:00 goes to 3:00 + delay) and
## sends one EMPTY dropship now as the gate craft (the gates need a craft in the air; nobody aboard, so no troops reach the base during the gates).
## Red: SURVPAIR_WAVE_DELAY_S=0 (arm nodelay) = r3: the gates wait for the 3:00 troop wave; a death during the gates must ABORT (the guard), never PASS.
## r4 WAITS: the three load/roster/start waits are SURVPAIR_WAIT_S seconds (runner -WaitS, default 900; r3 had 400 written in).
func _wait_s() -> float:
	var w := OS.get_environment("SURVPAIR_WAIT_S")
	return float(w) if w.is_valid_float() and float(w) > 0.0 else 900.0

func _initialize() -> void:
	off = OS.get_environment("SURVNET_MODE") == "off"
	OS.set_environment("REACH_SURVNET_V68", "off" if off else "on")
	OS.set_environment("REACH_VEHNET_V67", "on")
	VN = load(VNP)
	VN.control = OS.get_environment("VEH_NET_CONTROL")
	SN = load(SNP)
	root.size = Vector2i(1280, 720)
	demo = (load("res://fps/scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(demo)
	create_timer(_wait_s() * 2.0 + 600.0).timeout.connect(func(): print("SURVPAIR watchdog"); quit(2))
	_run.call_deferred()

func _process(_dt: float) -> bool:
	if hold and demo != null and is_instance_valid(demo):
		var sv = _surv()
		if sv != null and not bool(sv.clock_held):
			sv.clock_held = true
	return false

func _wait_line(prefix: String, max_s: float) -> String:
	var t0 := Time.get_ticks_msec()
	while Time.get_ticks_msec() - t0 < int(max_s * 1000.0):
		for l in lines_rx:
			if String(l).begins_with("#abort") and not aborted:   # the other machine's set-up broke: stop here too (ABORT, not FAIL)
				aborted = true
				print("NET-SURV ABORT setup %s: the other machine aborted: '%s'" % [L.mode(), String(l)])
				quit(3)
				return ""
			if String(l).begins_with(prefix):
				lines_rx.erase(l)
				return String(l)
		await process_frame
	return ""

func _loaded() -> bool:
	var dl = root.find_child("DesLoadV66", true, false)
	if dl == null:
		return bool(demo.get("desert_v66"))
	var sc = dl.get("screen")
	return sc == null or not is_instance_valid(sc) or bool(sc.get("lifted"))

func _unpause() -> void:
	load("res://tests/v66common/unpause_v66.gd").unpause(demo)
	demo.set_paused(false)

func _secs(s: float) -> void:
	var t0 := Time.get_ticks_msec()
	while Time.get_ticks_msec() - t0 < int(s * 1000.0):
		await physics_frame

func _surv():
	return load("res://fps/v67/survival/surv.gd").get_for(demo)

func _pool(sv) -> Array:
	var out := []
	for p in sv.ships + sv.bombers:
		out.append(p.c)
	for e in sv.beetles:
		out.append(e.v)
	return out

func _bits(sv) -> String:
	var s := ""
	for v in _pool(sv):
		s += "1" if (v as Node3D).visible else "0"
	return s

func _names_digest() -> String:
	var vn = VN.node
	if vn == null:
		return "none"
	var parts := []
	for v in vn.list:
		parts.append("" if v == null or not is_instance_valid(v) else String((v as Node).name) + "|" + vn._rid(v))
	return str("#".join(parts).hash())

## SETUP GUARD (Claude2 7 Dec, Claude1 04:32Z; no invulnerability): before each group of gates my player must be alive and not have died since the
## gates began, and on the host Firebase Command must stand (hp > min_hp, run not lost). Otherwise the run is a broken set-up: print ABORT, tell the
## other machine (#abort) and quit 3. An ABORT is not a FAIL and not a PASS: fix the set-up and run again.
func _guard(s, where: String, min_hp := 0.0) -> bool:
	var why := ""
	var hp_now := float(demo.vitals.health)
	if OS.get_environment("SURVPAIR_RED_DEAD") == "1":   # red for the guard itself (arm deadred): read my player as dead; the run must ABORT, never PASS or FAIL
		hp_now = 0.0
	if hp_now <= 0.0:
		why = "my player is dead (health %.0f)" % hp_now
	elif deaths0 >= 0 and int(demo.vitals.deaths) != deaths0:
		why = "my player died since the gates began (deaths %d -> %d)" % [deaths0, int(demo.vitals.deaths)]
	if why == "" and L.is_host():
		var sv = _surv()
		var en = sv.get_node_or_null("SurvEnd") if sv != null else null
		if sv == null or en == null:
			why = "no survival run / no Firebase Command"
		elif bool(sv.lost) or float(en.hp) <= min_hp:
			why = "Firebase Command hp %.0f (needs > %.0f), run lost %s" % [float(en.hp), min_hp, str(sv.lost)]
	if why == "":
		print("SURVPAIR %s guard %s: ok (health %.0f, deaths %d)" % [L.mode(), where, hp_now, int(demo.vitals.deaths)])
		return true
	aborted = true
	print("NET-SURV ABORT setup %s at %s: %s" % [L.mode(), where, why])
	s.send_chat("#abort %s %s: %s" % [L.mode(), where, why])
	await _secs(1.0)
	quit(3)
	return false

func _pr(name: String, ok: bool, note: String) -> void:
	print("%s %s %s: %s" % [name, L.mode(), "PASS" if ok else "FAIL", note])

func _chair(slot: int) -> Node3D:
	return demo.combat.stations[slot]

## stand at a chair's boarding point (set-up, as veh_pair stands at a door), then E through the real key path
func _sit(slot: int) -> bool:
	var st := _chair(slot)
	demo.player.global_position = st.to_global(st.board_anchor) + Vector3(0, 0.1, 0)
	demo.player.velocity = Vector3.ZERO
	await K.frames(self, 4)
	await K.tap(self, KEY_E, 3)
	await K.frames(self, 20)
	if not _seated(slot):
		var es: Array = load("res://fps/v59/seatdoor/use_list.gd").entries(demo, true)
		print("SURVPAIR %s sit %d failed: mode %s paused %s msg '%s' lobby %s entries %s" % [L.mode(), slot, demo.possession.mode, str(demo.paused), String(demo.possession.message), str(B.lobby.holds_body()) if B.lobby != null else "-", str(es.map(func(e): return [e.get("prio", 0), e.get("prompt", "")]))])
	return _seated(slot)

## GUNMINE gate (SN_INJECT0=1): E through the real key path, and on the first physics frame the body is in the chair, a host GUNS packet that says
## nobody sits anywhere (who 0) is handed to the joiner's own receive path, as a packet in flight would land. Prints whether the window (seated, my_slot not
## yet set) was hit; a missed window makes the run not count.
func _sit_inject0(slot: int) -> bool:
	var st := _chair(slot)
	demo.player.global_position = st.to_global(st.board_anchor) + Vector3(0, 0.1, 0)
	demo.player.velocity = Vector3.ZERO
	await K.frames(self, 4)
	K.key(KEY_E, true)
	var hit := false
	var injected := false
	for i in 30:
		await physics_frame
		if not injected and _seated(slot):
			hit = int(SN.node.my_slot) != slot
			var bg = SN.node._guns()
			var b := StreamPeerBuffer.new()
			b.put_u8((bg.guns as Array).size())
			for g in bg.guns:
				b.put_float(float((g.yaw as Node3D).rotation.y))
				b.put_float(float((g.pitch as Node3D).rotation.x))
				b.put_u8(0)
				b.put_u32(0)
			b.seek(0)
			SN.node._join_guns(b)
			injected = true
			print("SURVPAIR join inject0: window %s (my_slot %d), occupied right after %s" % ["HIT" if hit else "MISSED", int(SN.node.my_slot), str(st.occupied)])
		if i == 2:
			K.key(KEY_E, false)
	K.key(KEY_E, false)
	await K.frames(self, 20)
	if not injected:
		print("SURVPAIR join inject0: never seated")
	return _seated(slot)

func _seated(slot: int) -> bool:
	return String(demo.possession.mode) == "TURRET" and demo.possession.seat == _chair(slot)

func _leave() -> void:
	if String(demo.possession.mode) != "ON_FOOT":
		K.key(KEY_E, true)   # seated, E is a 1 s hold (exithold_v66)
		await _secs(1.6)
		K.key(KEY_E, false)
		await K.frames(self, 20)

## host: the joiner asked for its copy at a chair (the probe stands it there; in play it walks): set-up only
## r4b (Claude1 07:14Z challenge: probe artefact or a real fall-through?): the ground collision under a spot: is the terrain tile there built, is my body
## watched, how many tiles exist (fps/v66/desert/terrain_collide.gd builds 3x3 HeightMapShape3D tiles round each watched body, in its own physics tick)
func _ground_diag(p: Vector3) -> String:
	var col = null
	for n in demo.find_children("*", "Node3D", true, false):
		if n.get("collide") != null and n.get("collide") is Node and (n.get("collide") as Node).get("tiles") != null:
			col = n.get("collide")
			break
	if col == null:
		return "no terrain collide node"
	var k: Vector2i = col.tile_of(p.x, p.z)
	return "tile %s built %s, my body watched %s, tiles %d" % [str(k), str((col.tiles as Dictionary).has(k)), str((col.watched as Array).has(demo.player)), (col.tiles as Dictionary).size()]

func _place_copy(s) -> void:
	var l := await _wait_line("#at", 60.0)
	var slot := int(l.split(" ")[1]) if l.split(" ").size() > 1 else 0
	var st := _chair(slot)
	for pid in B.world.remotes:
		var body: Node3D = B.world.remotes[pid].body
		body.global_position = st.to_global(st.board_anchor) + Vector3(0, 0.1, 0)
		body.set("velocity", Vector3.ZERO)
	await _secs(0.5)
	s.send_chat("#atok")

func _run() -> void:
	var tl := Time.get_ticks_msec()
	while not _loaded() and Time.get_ticks_msec() - tl < _wait_s() * 1000.0:
		await K.frames(self, 10)
	await K.frames(self, 30)
	_unpause()
	await K.frames(self, 30)
	var s = B.session
	if s == null:
		print("NET-SURV FAIL: net off")
		quit(1)
		return
	s.chat_line.connect(func(l): if not bool(l.mine) and String(l.text).begins_with("#"): lines_rx.append(String(l.text)))
	s.packet.connect(func(_f, t, _b): if t == 37: t37[0] += 1)
	# mirror(): only a joiner mirrors the host's run (survnet.gd: on() and is_client()); the host runs the director, so it prints n/a, not false
	print("SURVPAIR %s up: survnet %s, mirror %s, survnet control '%s', vehnet control '%s'" % [L.mode(), str(SN.on()), str(SN.mirror()) if L.is_client() else "n/a (host runs the director)", SN.control(), VN.control])
	if L.is_host() and not off:
		var sv0 = _surv()
		if sv0 != null:
			clock0 = float(sv0.clock)
			hold = OS.get_environment("SURVPAIR_RED_EARLY") != "1"
			print("SURVPAIR host clock %s at %.1f until the joiner is ready%s" % ["held" if hold else "NOT held (red early)", clock0, "" if hold else ": must ABORT"])
	if L.is_host():
		var th := Time.get_ticks_msec()
		while s.roster.size() < 2 and Time.get_ticks_msec() - th < _wait_s() * 1000.0:
			await K.frames(self, 2)
		await K.frames(self, 30)
		s.start_game()
	else:
		var tj := Time.get_ticks_msec()
		while not s.is_started and Time.get_ticks_msec() - tj < _wait_s() * 1000.0:
			await K.frames(self, 2)
	await _secs(6.0)
	_unpause()
	if off:
		await _secs(10.0)
		var ok_o: bool = SN.node == null and VN.proto(2) == 3 and int(t37[0]) == 0 and s.roster.size() >= 2
		_pr("NET-SURV-OFF", ok_o, "node %s, proto %d, type-37 messages %d" % [str(SN.node != null), VN.proto(2), int(t37[0])])
		if L.is_client():
			var vn = VN.node
			_pr("NET-SURV-MAP", vn != null and bool(vn.map_ok), "survnet off: vehnet's own table check '%s'" % (String(vn.map_note) if vn != null else "-"))
		quit(0)
		return
	if L.is_host():
		await _host(s)
	else:
		await _join(s)
	await K.frames(self, 60)
	quit(0)

# ---------------------------------------------------------------------------------------------------------------------------------------------
func _host(s) -> void:
	var sv = _surv()
	var bg = sv.get_node_or_null("SurvBaseGuns")
	var en = sv.get_node_or_null("SurvEnd")
	await _wait_line("#ready", 300.0)
	if aborted:
		return
	var ran := float(sv.clock) - clock0
	hold = false
	sv.clock_held = false
	print("SURVPAIR host joiner ready: clock %.1f (ran %.1f s while waiting; tolerance %.1f), clock released" % [float(sv.clock), ran, HOLD_TOL_S])
	if clock0 >= 0.0 and ran > HOLD_TOL_S:
		aborted = true
		var why := "the clock ran %.1f s before the joiner was in (held from %.1f, now %.1f)" % [ran, clock0, float(sv.clock)]
		print("NET-SURV ABORT setup host at ready: %s" % why)
		s.send_chat("#abort host ready: %s" % why)
		await _secs(1.0)
		quit(3)
		return
	# r4: push the table's launches out and send one empty gate craft now (SURVPAIR_WAVE_DELAY_S; 0 = r3: wait for the 3:00 troop wave)
	var dly := float(OS.get_environment("SURVPAIR_WAVE_DELAY_S")) if OS.get_environment("SURVPAIR_WAVE_DELAY_S").is_valid_float() else 0.0
	if dly > 0.0:
		var moved := 0
		var first := INF
		for i in range(int(sv.plan_i), sv.plan.size()):
			var e: Dictionary = sv.plan[i]
			e["t"] = float(e.t) + dly
			moved += 1
			first = minf(first, float(e.t))
		sv.queue.append({"t": float(sv.clock), "kind": "ship", "load": {}, "wave": 0, "k": 0, "n": 1, "rank": "survpair gate craft (empty)"})
		print("SURVPAIR host wave delay %.0f s: %d launches still to come pushed out (first now at %s, clock %.1f); one empty gate craft queued, queue %d" % [dly, moved, sv.mmss(first) if first < INF else "-", float(sv.clock), sv.queue.size()])
	else:
		print("SURVPAIR host wave delay OFF (red nodelay / r3): the gates wait for the table's own first wave")
	# a craft in the air (r4: the empty gate craft; delay off: the first Cicada wave at 3:00)
	var tw := Time.get_ticks_msec()
	while sv.bombers_busy() + sv.ships_busy() == 0 and Time.get_ticks_msec() - tw < 240000:
		await K.frames(self, 10)
	await _secs(3.0)
	deaths0 = int(demo.vitals.deaths)
	if not await _guard(s, "pre-gate", 0.0):
		return
	print("SURVPAIR host pre-gate: clock %.1f, Firebase Command %.0f / %.0f hp, craft busy %d" % [float(sv.clock), float(en.hp), float(en.hp_max), int(sv.bombers_busy() + sv.ships_busy())])
	s.send_chat("#keys %s" % _names_digest())
	s.send_chat("#vis1 %s" % _bits(sv))
	await _secs(1.0)
	s.send_chat("#vis2 %s" % _bits(sv))
	s.send_chat("#clock %.2f" % float(sv.clock))
	# TRACER (host side out): the host fires the heavy gun 3 s
	var sat_h: bool = await _sit(1)
	RI.button(MOUSE_BUTTON_LEFT, true)
	await _secs(3.0)
	RI.button(MOUSE_BUTTON_LEFT, false)
	await _leave()
	print("SURVPAIR host heavy gun seated %s, shots %d" % [str(sat_h), int(bg.stats.shots_heavy)])
	# REFUSE: the host holds the AA chair; the joiner's copy lets it in (race)
	if not await _guard(s, "refuse", 0.0):
		return
	var sat_a: bool = await _sit(0)
	s.send_chat("#hostgun %s" % str(sat_a))
	await _place_copy(s)
	await _wait_line("#tried", 60.0)
	await _leave()
	await _secs(1.5)
	s.send_chat("#hostleft")
	await _place_copy(s)
	# GUNSEAT
	await _wait_line("#joinseated", 60.0)
	if aborted or not await _guard(s, "gunseat", 0.0):
		return
	await _secs(1.0)
	var jp := -1
	for pid in B.world.remotes:
		jp = int(pid)
	var marked: bool = SN.node != null and int(SN.node.gun_seat.get(0, -1)) == jp and bool(_chair(0).occupied)
	var mine_in: bool = await _sit(0)
	await _leave()
	_pr("NET-SURV-GUNSEAT", marked and not mine_in, "chair 0 held by %s (joiner %d), occupied %s, the host's own E sat it %s" % [str(SN.node.gun_seat.get(0, -1)) if SN.node != null else "-", jp, str(_chair(0).occupied), str(mine_in)])
	s.send_chat("#gunchecked")
	# GUNFIRE: watch every pooled craft's hull while the joiner fires
	var AirDmg = load("res://fps/v66/crash/airdmg.gd")
	var taken0 := {}
	for v in _pool(sv):
		taken0[v] = float(AirDmg.st(v).taken) if AirDmg.is_craft(v) else 0.0
	var ok0 := int(SN.node.stats.claims_ok)
	var ref0 := int(SN.node.stats.claims_refused)
	var shots0 := int(SN.node.stats.shots_rx)
	var lf := await _wait_line("#firedone", 120.0)
	await _secs(1.0)
	var taken := 0.0
	for v in taken0:
		if is_instance_valid(v) and AirDmg.is_craft(v):
			taken += float(AirDmg.st(v).taken) - float(taken0[v])
	var claims := int(SN.node.stats.claims_ok) - ok0
	var rp := int(lf.split("represses ")[1].split(" ")[0]) if lf.find("represses ") >= 0 else -1
	_pr("NET-SURV-GUNFIRE", claims >= 1 and taken > 0.0 and rp == 0, "claims paid %d, hull taken %.0f, joiner says '%s'" % [claims, taken, lf])
	_pr("NET-SURV-CLAIMCHECK", int(SN.node.stats.claims_refused) - ref0 >= 1, "refused %d (last '%s')" % [int(SN.node.stats.claims_refused) - ref0, String(SN.node.stats.last_refusal)])
	_pr("NET-SURV-TRACER", int(SN.node.stats.shots_rx) - shots0 >= 1, "joiner shots drawn here %d" % [int(SN.node.stats.shots_rx) - shots0])
	# AIRHIT
	var la := await _wait_line("#airhit", 60.0)
	var pa := la.split(" ")
	var ai := int(pa[1]) if pa.size() > 1 else -1
	var craft = VN.node.list[ai] if ai >= 0 and ai < VN.node.list.size() else null
	if craft != null:
		for pid in B.world.remotes:
			var cp: Vector3 = (craft as Node3D).global_position
			(B.world.remotes[pid].body as Node3D).global_position = Vector3(cp.x + 60.0, load("res://sim/v66/desert/terrain.gd").height_at(cp.x + 60.0, cp.z) + 1.0, cp.z)
	await _secs(0.3)
	var a0: float = float(AirDmg.st(craft).taken) if craft != null and AirDmg.is_craft(craft) else 0.0
	s.send_chat("#airgo")
	await _wait_line("#airsent", 30.0)
	await _secs(1.5)
	var a1: float = float(AirDmg.st(craft).taken) if craft != null and AirDmg.is_craft(craft) else 0.0
	_pr("NET-SURV-AIRHIT", craft != null and a1 - a0 > 0.0, "craft %s taken +%.1f on the host" % [String(craft.name) if craft != null else "-", a1 - a0])
	# CRAFT (VVIEW)
	var vs: Array = VN.node.view_stats()
	_pr("NET-SURV-CRAFT", int(vs[2]) >= 20 and float(vs[1]) >= 0.0 and float(vs[1]) <= 2.0, "joiner draws occupied rows p50 %.2f m p95 %.2f m over %d samples" % [float(vs[0]), float(vs[1]), int(vs[2])])
	# STATE (the base must stand before and after the probe's hit: a dead base reads 0 = 0 on both and proves nothing)
	if not await _guard(s, "state", 1500.0):
		return
	en.hurt(1000.0, "other", "probe")
	s.send_chat("#hp")
	var hs: Array = []
	var tq := Time.get_ticks_msec()
	var lm := ""
	while lm == "" and Time.get_ticks_msec() - tq < 30000:
		hs.append([Time.get_ticks_msec(), float(en.hp)])
		for l in lines_rx:
			if String(l).begins_with("#hpmine"):
				lm = String(l)
				lines_rx.erase(l)
				break
		await physics_frame
	var mine_hp := float(lm.split(" ")[1]) if lm.split(" ").size() > 1 else -1.0
	var lo := INF
	var hi := -INF
	for e in hs:
		if int(e[0]) >= Time.get_ticks_msec() - 1500:
			lo = minf(lo, float(e[1]))
			hi = maxf(hi, float(e[1]))
	_pr("NET-SURV-STATE", lo > 0.0 and mine_hp > 0.0 and not bool(sv.lost) and mine_hp >= lo - 0.5 and mine_hp <= hi + 0.5 and mine_hp < float(en.hp_max), "Command hp on the joiner %.1f, the host's over the last 1.5 s %.1f..%.1f (max %.0f)" % [mine_hp, lo, hi, float(en.hp_max)])
	# BOMB over the joiner's body
	var said := lm.split(" ").size() > 4
	var bp := Vector3(float(lm.split(" ")[2]), float(lm.split(" ")[3]), float(lm.split(" ")[4])) if said else (B.world.remotes[jp].body as Node3D).global_position
	var cpy: Vector3 = (B.world.remotes[jp].body as Node3D).global_position if B.world.remotes.has(jp) else Vector3.INF
	var ty := float(load("res://sim/v66/desert/terrain.gd").height_at(bp.x, bp.z))
	var drop := bp + Vector3(0, 25, 0)
	# r4 (Claude1 07:08Z): the aim and the host's own view of the joiner, so a miss shows whether the aim was stale or the joiner was not where it said
	print("SURVPAIR host bomb aim: joiner said %s (%s), host's copy of the joiner %s (%.1f m apart), terrain there %.1f (joiner %.1f m off it), drop at %s" % [str(bp.snapped(Vector3.ONE * 0.01)), "its #hpmine" if said else "no #hpmine: the host's copy", str(cpy.snapped(Vector3.ONE * 0.01)), bp.distance_to(cpy) if cpy.is_finite() else -1.0, ty, bp.y - ty, str(drop.snapped(Vector3.ONE * 0.01))])
	sv.drop_bomb(drop, Vector3(0, -5, 0), {"team": "cov", "id": -3100})
	await _wait_line("#bombdone", 30.0)
	# END
	en.hurt(float(en.hp) + 10.0, "other", "probe")
	await _secs(1.0)
	var ln: PackedStringArray = en.lines()
	s.send_chat("#endlines %s" % str(" | ".join(ln).hash()))
	await _wait_line("#done", 60.0)

# ---------------------------------------------------------------------------------------------------------------------------------------------
func _join(s) -> void:
	var sv = _surv()
	var bg = sv.get_node_or_null("SurvBaseGuns") if sv != null else null
	var en = sv.get_node_or_null("SurvEnd") if sv != null else null
	await _secs(4.0)
	deaths0 = int(demo.vitals.deaths)
	if not await _guard(s, "pre-gate"):
		return
	s.send_chat("#ready")
	var lk := await _wait_line("#keys", 240.0)
	var v1 := await _wait_line("#vis1", 10.0)
	var v2 := await _wait_line("#vis2", 10.0)
	var lc := await _wait_line("#clock", 10.0)
	var my_clock := float(sv.clock) if sv != null else -1.0
	await _secs(0.8)
	var vn = VN.node
	var dg := _names_digest()
	_pr("NET-SURV-MAP", vn != null and bool(vn.map_ok) and SN.node != null and int(SN.node.stats.keys_missing) == 0 and lk.split(" ").size() > 1 and lk.split(" ")[1] == dg,
		"map %s (%s), keys missing %d, digest host %s / mine %s" % [str(vn.map_ok) if vn != null else "-", String(vn.map_note) if vn != null else "-", int(SN.node.stats.keys_missing) if SN.node != null else -1, lk.split(" ")[1] if lk.split(" ").size() > 1 else "-", dg])
	var hc := float(lc.split(" ")[1]) if lc.split(" ").size() > 1 else -1000.0
	var a := v1.split(" ")[1] if v1.split(" ").size() > 1 else ""
	var b := v2.split(" ")[1] if v2.split(" ").size() > 1 else ""
	var mine := _bits(sv) if sv != null else ""
	var bad := 0
	var shown := 0
	for i in mini(mini(a.length(), b.length()), mine.length()):
		if a[i] == b[i]:
			if a[i] != mine[i]:
				bad += 1
			if b[i] == "1":
				shown += 1
	_pr("NET-SURV-HIDDEN", a.length() > 0 and a.length() == mine.length() and bad == 0 and shown >= 1, "host %s / mine %s: %d differ, %d shown" % [b, mine, bad, shown])
	var launches := int(sv.stats.launches) + int(sv.stats.bombers_sent) + int(sv.stats.beetles_sent) if sv != null else -1
	_pr("NET-SURV-MIRROR", sv != null and launches == 0 and int(SN.node.stats.director_ticks) == 0 and absf(my_clock - hc) <= 1.5,
		"launches here %d, director ticks %d, clock mine %.2f / host %.2f" % [launches, int(SN.node.stats.director_ticks) if SN.node != null else -1, my_clock, hc])
	# REFUSE (the race: my copy lets me in although the host's player sits there)
	await _wait_line("#hostgun", 120.0)
	if aborted or not await _guard(s, "refuse"):
		return
	await _secs(1.0)
	s.send_chat("#at 0")
	await _wait_line("#atok", 20.0)
	var st := _chair(0)
	demo.player.global_position = st.to_global(st.board_anchor) + Vector3(0, 0.1, 0)
	demo.player.velocity = Vector3.ZERO
	await K.frames(self, 4)
	_chair(0).occupied = false   # the race: my copy has not heard yet (cleared in the frame of the press)
	await K.tap(self, KEY_E, 3)
	var got_in := false
	var ta := Time.get_ticks_msec()
	while Time.get_ticks_msec() - ta < 5000 and int(SN.node.gun_acked) == 0:
		await K.frames(self, 2)
		got_in = got_in or _seated(0)
	await _secs(0.5)
	if not got_in:
		var es0: Array = load("res://fps/v59/seatdoor/use_list.gd").entries(demo, true)
		print("SURVPAIR join refuse diag: mode %s paused %s msg '%s' occupied %s entries %s" % [demo.possession.mode, str(demo.paused), String(demo.possession.message), str(_chair(0).occupied), str(es0.map(func(e): return [e.get("prio", 0), e.get("prompt", "")]))])
	_pr("NET-SURV-REFUSE", int(SN.node.gun_acked) == -1 and not _seated(0), "my copy let me in %s, still in %s, host's answer %d" % [str(got_in), str(_seated(0)), int(SN.node.gun_acked)])
	await _leave()
	s.send_chat("#tried")
	# GUNSEAT
	await _wait_line("#hostleft", 60.0)
	if aborted or not await _guard(s, "gunseat"):
		return
	s.send_chat("#at 0")
	await _wait_line("#atok", 20.0)
	var sat: bool = false
	if OS.get_environment("SN_INJECT0") == "1":
		sat = await _sit_inject0(0)
	else:
		sat = await _sit(0)
	await _secs(1.0)
	print("SURVPAIR join: AA chair seated %s, acked %d, occupied %s" % [str(sat and _seated(0)), int(SN.node.gun_acked), str(_chair(0).occupied)])
	s.send_chat("#joinseated")
	await _wait_line("#gunchecked", 60.0)
	# GUNFIRE: lead the nearest shown craft and hold LMB (real button)
	var g: Dictionary = bg.guns[0]
	var spd := float((g.cfg as Dictionary).get("speed_mps", 950.0))
	var t0 := Time.get_ticks_msec()
	var claims0 := int(SN.node.stats.claims_tx)
	var target_name := "-"
	var pressed := false
	var press_ms := 0
	var press_shots := 0
	var repress := 0
	var fire_s := 90.0
	if not _seated(0):   # not in the AA chair: holding LMB on foot fires nothing (the 7 Dec 04:26Z run held it 90 s for 0 shots); say why and skip
		fire_s = 0.0
		print("SURVPAIR join fire skipped: not in the AA chair (mode %s, msg '%s', health %.0f, deaths %d, host's answer %d, chair occupied %s)" % [demo.possession.mode, String(demo.possession.message), float(demo.vitals.health), int(demo.vitals.deaths), int(SN.node.gun_acked), str(_chair(0).occupied)])
	while Time.get_ticks_msec() - t0 < int(fire_s * 1000.0) and int(SN.node.stats.claims_tx) - claims0 < 6:
		var best = null
		var bd := 2300.0
		for v in _pool(sv):
			if (v as Node3D).visible and load("res://fps/v66/crash/airdmg.gd").is_craft(v):
				var d := (v as Node3D).global_position.distance_to((g.muzzle as Node3D).global_position)
				if d < bd:
					bd = d
					best = v
		if best != null:
			target_name = String(best.name)
			var vel: Vector3 = best.get("velocity") if best.get("velocity") is Vector3 else Vector3.ZERO
			var h: Array = vn.buf.get(vn.index_of(best), [])
			if h.size() >= 2:
				vel = ((h[h.size() - 1][1] as Vector3) - (h[h.size() - 2][1] as Vector3)) / maxf(0.001, (float(h[h.size() - 1][0]) - float(h[h.size() - 2][0])) / 1000.0)
			var aim: Vector3 = (best as Node3D).global_position + vel * (bd / spd)
			demo.combat.aim_at(g, aim)
			if not pressed:   # a click first (the chair's select step locks the trigger until it is let go), then held
				await RI.click(self, MOUSE_BUTTON_LEFT, 3)
				await K.frames(self, 4)   # a released frame between the click and the hold (polled release gates must see it)
				RI.button(MOUSE_BUTTON_LEFT, true)
				pressed = true
				press_ms = Time.get_ticks_msec()
				press_shots = int(SN.node.stats.shots_tx)
			elif Time.get_ticks_msec() - press_ms > 2000 and int(SN.node.stats.shots_tx) == press_shots:
				# no shot after 2 s held: let go and press again, as a player would (logged: a feel note, not hidden)
				print("SURVPAIR join fire: no shot after 2 s held (awaiting_release %s, fire_lock %s, occupied %s, active_owner %s, cooldown %s); re-press" % [str(demo.get("awaiting_release")), str(demo.combat.fire_lock), str(_chair(0).occupied), str(demo.combat.active_owner() != null), str(demo.combat.cooldowns.get(String(g.weapon)))])
				repress += 1
				RI.button(MOUSE_BUTTON_LEFT, false)
				await K.frames(self, 4)
				RI.button(MOUSE_BUTTON_LEFT, true)
				press_ms = Time.get_ticks_msec()
		await physics_frame
	var cb = demo.combat
	print("SURVPAIR join fire diag: pressed %s mode %s seat_is_chair %s selected_is_seat %s fire_lock %s links_ready %s cooldown %s shots_aa %s lmb %s turret_has_bg %s" % [str(pressed), demo.possession.mode, str(_seated(0)), str(cb.selected_station == demo.possession.seat), str(cb.fire_lock), str(cb.links_ready), str(cb.cooldowns.get(String(g.weapon))), str(bg.stats.get("shots_aa")), str(Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT)), str(cb.turrets[demo.possession.seat.slot].has("basegun_v67") if demo.possession.seat != null and demo.possession.seat.get("slot") != null else "-")])
	RI.button(MOUSE_BUTTON_LEFT, false)
	# a made-up claim: a craft 400 m from where it is
	for v in _pool(sv):
		if (v as Node3D).visible:
			SN.node._claim(1, v, (v as Node3D).global_position + Vector3(0, 400, 0), "", Vector3.INF, "aa")
			break
	await _secs(1.0)
	s.send_chat("#firedone target %s claims %d shots %d represses %d" % [target_name, int(SN.node.stats.claims_tx) - claims0, int(SN.node.stats.shots_tx), repress])
	await _leave()
	# TRACER (host's shots drawn here)
	_pr("NET-SURV-TRACER", int(SN.node.stats.shots_rx) >= 1, "host shots drawn here %d" % int(SN.node.stats.shots_rx))
	# AIRHIT
	var AirDmg = load("res://fps/v66/crash/airdmg.gd")
	var craft = null
	for v in _pool(sv):
		if (v as Node3D).visible and AirDmg.is_craft(v):
			craft = v
			break
	s.send_chat("#airhit %d" % (vn.index_of(craft) if craft != null else -1))
	await _wait_line("#airgo", 30.0)
	var mine0: float = float(AirDmg.st(craft).taken) if craft != null else 0.0
	if craft != null:
		AirDmg.damage(demo, craft, 60.0, "small", {"team": "unsc", "id": -2001, "label": "probe"})
	await _secs(0.5)
	var mine1: float = float(AirDmg.st(craft).taken) if craft != null else 0.0
	s.send_chat("#airsent")
	print("SURVPAIR join: airhit copy taken +%.1f (must stay 0)" % (mine1 - mine0))
	# STATE
	await _wait_line("#hp", 60.0)
	await _secs(2.0)
	# set-up: stand on the terrain (bombs burst at terrain height on both machines; the chair deck is ~15 m up)
	var gp: Vector3 = demo.player.global_position
	print("SURVPAIR join stand before: at %s, terrain %.1f, velocity %s, mode %s, %s" % [str(gp.snapped(Vector3.ONE * 0.1)), preload("res://sim/v66/desert/terrain.gd").height_at(gp.x, gp.z), str(demo.player.velocity.snapped(Vector3.ONE * 0.1)), demo.possession.mode, _ground_diag(gp + Vector3(20, 0, 0))])
	demo.player.global_position = Vector3(gp.x + 20.0, preload("res://sim/v66/desert/terrain.gd").height_at(gp.x + 20.0, gp.z) + 1.0, gp.z)
	demo.player.velocity = Vector3.ZERO
	# r4 (injred 06:58Z: the body fell through and said y -777 in #hpmine; the bomb burst at the ground 857 m above it): settle, re-stand up to 3 times,
	# and if the body is still not on the ground it is a broken set-up (ABORT), never a BOMB FAIL
	var settled := false
	for tries in 3:
		var tsl := Time.get_ticks_msec()   # wait until the body has settled on the ground (it can drop through for a moment)
		while Time.get_ticks_msec() - tsl < 8000:
			await _secs(0.25)
			var pp: Vector3 = demo.player.global_position
			if absf(pp.y - preload("res://sim/v66/desert/terrain.gd").height_at(pp.x, pp.z)) < 1.5 and demo.player.velocity.length() < 0.5:
				settled = true
				break
		var qp: Vector3 = demo.player.global_position
		print("SURVPAIR join stand try %d: %s at %s, terrain %.1f, velocity %s, mode %s, %s" % [tries + 1, "settled" if settled else "NOT settled", str(qp.snapped(Vector3.ONE * 0.1)), preload("res://sim/v66/desert/terrain.gd").height_at(qp.x, qp.z), str(demo.player.velocity.snapped(Vector3.ONE * 0.1)), demo.possession.mode, _ground_diag(qp)])
		if settled:
			break
		demo.player.global_position = Vector3(qp.x, preload("res://sim/v66/desert/terrain.gd").height_at(qp.x, qp.z) + 1.0, qp.z)
		demo.player.velocity = Vector3.ZERO
	if OS.get_environment("SURVPAIR_RED_FALL") == "1":   # red for this set-up check: read the body as not settled; the run must ABORT
		settled = false
	if not settled:
		aborted = true
		print("NET-SURV ABORT setup join at bomb stand: my body is not on the ground (at %s)" % str(demo.player.global_position.snapped(Vector3.ONE * 0.1)))
		s.send_chat("#abort join bomb stand: body not on the ground")
		await _secs(1.0)
		quit(3)
		return
	var mp: Vector3 = demo.player.global_position
	s.send_chat("#hpmine %.1f %.2f %.2f %.2f" % [float(en.hp) if en != null else -1.0, mp.x, mp.y, mp.z])   # my body's spot: the host's copy may have been stood elsewhere (AIRHIT set-up)
	# BOMB (I must be alive and on foot before it, and the hit must show on my health or kill me)
	if not await _guard(s, "bomb"):
		return
	var h0 := float(demo.vitals.health)
	var d0 := int(demo.vitals.deaths)
	var rx0 := int(SN.node.stats.bombs_rx)
	var hb0 := float(SN.node.stats.bomb_hurt)   # bomb_hurt counts the whole run: the gate takes this bomb's share only (04:26Z read an earlier bomb's 67.9)
	var mh0 := float(B.world.my_hp)   # Step 6f-7c: the host's word on my hit points before the bomb
	var tb := Time.get_ticks_msec()
	while Time.get_ticks_msec() - tb < 12000 and float(demo.vitals.health) >= h0 and int(demo.vitals.deaths) == d0:   # Step 6f-7c: my health falls (from the host's word, or the old local hurt)
		await K.frames(self, 5)
	await K.frames(self, 30)   # the host's next snapshot (my_hp) after a local hurt (red localbomb): half a second
	var h1 := float(demo.vitals.health)
	var mh1 := float(B.world.my_hp)
	var hb := float(SN.node.stats.bomb_hurt) - hb0
	print("SURVPAIR join bomb diag: waited %d ms, bombs rx +%d, me %s mode %s, terrain here %.1f" % [Time.get_ticks_msec() - tb, int(SN.node.stats.bombs_rx) - rx0, str(demo.player.global_position.snapped(Vector3.ONE * 0.1)), demo.possession.mode, preload("res://sim/v66/desert/terrain.gd").height_at(demo.player.global_position.x, demo.player.global_position.z)])
	var died := int(demo.vitals.deaths) > d0
	var one_pool: bool = died or absf((h0 - h1) - (mh0 - mh1)) <= 0.5   # Step 6f-7c: my fall == the host's word's fall (a death resets both)
	_pr("NET-SURV-BOMB", int(SN.node.stats.bombs_rx) > rx0 and h0 > 0.0 and (h1 < h0 or died) and one_pool, "my health %.1f -> %.1f (died %s), the host's word on me %.1f -> %.1f (one pool %s), joiner-side hurt %.1f (red localbomb only), bombs drawn %d" % [h0, h1, str(died), mh0, mh1, str(one_pool), hb, int(SN.node.stats.bombs_rx)])
	s.send_chat("#bombdone")
	# END
	var le := await _wait_line("#endlines", 60.0)
	await _secs(2.0)
	var mh := str(" | ".join(en.lines()).hash()) if en != null else "-"
	_pr("NET-SURV-END", sv.lost and en != null and bool(en.shown) and le.split(" ").size() > 1 and le.split(" ")[1] == mh, "lost %s, end screen shown %s, lines host %s / mine %s" % [str(sv.lost), str(en.shown) if en != null else "-", le.split(" ")[1] if le.split(" ").size() > 1 else "-", mh])
	print("SURVPAIR join summary: %s" % str(SN.node.summary()))
	s.send_chat("#done")
