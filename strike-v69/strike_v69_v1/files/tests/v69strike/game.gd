extends SceneTree
## V69 STRIKE in-game gauge (strike_v69): the played desert survival row (the runner lays V68_PLAY.bat under the row env), one arm per run. Logic only.
## Fiction: a video game. Test code only.
##   godot --headless --audio-driver Dummy --path . --script res://tests/v69strike/game.gd -- --arm=<arm>
## Prints [PASS]/[FAIL] lines and exactly one "STRIKE-<ARM>: PASS|FAIL <checks>" line.
##   off     switch off: no StrikeV69 node, key 3 does nothing, no Uplink row on the requisition.              red: REACH_STRIKE_CONTROL=leak
##   key     real key 3 raises it, the gun is put away and fires nothing with left mouse held, the wheel picks the lance, key 1 lowers it and the gun is back.
##                                                                                                              red: REACH_STRIKE_CONTROL=gunfires
##   hold    real camera ray + real left mouse: 2.5 s held = no strike, 3.4 s held = locked, 500 cr spent, cooldown 60 s, ring made, impacts land.
##                                                                                                              red: REACH_STRIKE_CONTROL=nohold
##   drift   left mouse held 4.2 s, the aim point jumps 6 m at 1.5 s: the hold starts over (no lock inside 4.2 s).  red: REACH_STRIKE_CONTROL=nodrift
##   credits 400 cr refused; 10,000 cr: accepted, 500 taken; a second call at once refused (cooling down).      reds: free, nocool
##   uplink  lance refused without the Uplink; the Uplink row is on the menu and buys (price taken, dish stands); lance accepted; the Uplink destroyed:
##           the falling lance still lands, a new lance is refused (offline).                                   red: REACH_STRIKE_CONTROL=nogate
##   ff      missile salvo 9 m from the player with a Marine and a Grunt at 6 m and a Marine at 20 m: DANGER CLOSE during the countdown, the far Marine
##           runs out of the ring, after impact the near Marine, the Grunt and the player are all hurt (friendly fire, caller included).  red: noff
##   beetle  a Titan Beetle (survival pool, held still) takes an orbital lance: heavy damage, still alive (never immune, not one shot).  red: immune
##   auto    the PC perf rows' trigger (row env REACH_STRIKE_AUTOFIRE=5:missile,8:lance): both land (7 impacts) without a hand on the keys.
##   noise   each impact adds shot events the soldiers hear (at least 7 per missile).                            red: nonoise

const RI := preload("res://tools/realinput/ri.gd")
const Terrain := preload("res://sim/v66/desert/terrain.gd")
const Pts := preload("res://fps/points/points.gd")
const Strike := preload("res://fps/v69/strike/strike.gd")
const VehDmg := preload("res://fps/v58/vehdmg_v58.gd")

const MUST := {"off": ["OFF-NODE", "OFF-KEY", "OFF-ROW"], "key": ["KEY-RAISE", "KEY-GUN-AWAY", "KEY-NO-SHOT", "KEY-WHEEL", "KEY-LOWER"],
	"hold": ["HOLD-SHORT", "HOLD-LOCK", "HOLD-SPEND", "HOLD-COOL", "HOLD-RING", "HOLD-LAND"], "drift": ["DRIFT-RESET", "DRIFT-NO-LOCK"],
	"credits": ["CREDITS-POOR", "CREDITS-SPEND", "CREDITS-COOL"], "uplink": ["UPLINK-GATE", "UPLINK-ROW", "UPLINK-BUY", "UPLINK-LANCE", "UPLINK-FALLING-LANDS", "UPLINK-OFFLINE"],
	"ff": ["FF-DANGER", "FF-FLEE", "FF-MARINE", "FF-GRUNT", "FF-PLAYER"], "beetle": ["BEETLE-HURT", "BEETLE-ALIVE"], "noise": ["NOISE-EVENTS"], "auto": ["AUTO-LANDS"]}

var game: Node = null
var arm := "hold"
var bad: Array = []
var ran: Array = []
var notes: Array = []


func _ok(tag: String, cond: bool, msg: String) -> void:
	if not ran.has(tag):
		ran.append(tag)
	print("[%s] %s %s" % ["PASS" if cond else "FAIL", tag, msg])
	if not cond and not bad.has(tag):
		bad.append(tag)


func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		if String(a).begins_with("--arm="):
			arm = String(a).trim_prefix("--arm=")
	root.size = Vector2i(1600, 900)
	game = (load("res://fps/scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(game)
	create_timer(900.0).timeout.connect(func():
		print("STRIKE-%s: FAIL watchdog" % arm.to_upper())
		quit(3))
	_run.call_deferred()


func _f(n: int) -> void:
	for i in n:
		await physics_frame


func _s(sec: float) -> void:
	await _f(int(sec * 60.0))


func N() -> Node:
	return game.get_node_or_null("StrikeV69")


func _ground(p: Vector3) -> Vector3:
	return Vector3(p.x, float(Terrain.floor_at(p.x, p.z)), p.z)


func _ahead(m: float) -> Vector3:
	var pl: Node3D = game.player
	var fwd := -pl.global_basis.z
	fwd.y = 0.0
	fwd = fwd.normalized() if fwd.length() > 0.1 else Vector3.FORWARD
	return _ground(pl.global_position + fwd * m)


func _put_player(p: Vector3) -> void:
	var pl: Node3D = game.player
	pl.global_position = _ground(p) + Vector3.UP * 0.1
	pl.reset_physics_interpolation()


func _soldier(type_id: String, p: Vector3) -> Node:
	var d = game.soldiers
	var Cfg02 = load("res://fps/merge02/cfg.gd")
	var gun := String((Cfg02.doc().types[type_id].guns as Array)[0])
	var g := _ground(p)
	return d.spawn(type_id, gun, Vector3(g.x, g.y + 0.05, g.z), 0.0)


func _run() -> void:
	var LS = load("res://client/v60/loadscreen/loadscreen.gd") if ResourceLoader.exists("res://client/v60/loadscreen/loadscreen.gd") else null
	for i in 20:
		await process_frame
	var w := 0.0
	while LS != null and LS.active() and w < 240.0:
		await create_timer(0.5, true, false, true).timeout
		w += 0.5
	load("res://tests/v66common/unpause_v66.gd").unpause(game)
	if ResourceLoader.exists("res://tests/v67surv/dropin_wait.gd"):
		print("STRIKE dropin: ", await load("res://tests/v67surv/dropin_wait.gd").clear(self, game))
	await _f(90)
	print("STRIKE boot: on %s control '%s' mode %s points %d node %s" % [Strike.on(), OS.get_environment("REACH_STRIKE_CONTROL"), String(game.possession.mode),
		Pts.ledger.points(Pts.seat_now()), str(N())])
	match arm:
		"off": await _arm_off()
		"key": await _arm_key()
		"hold": await _arm_hold()
		"drift": await _arm_drift()
		"credits": await _arm_credits()
		"uplink": await _arm_uplink()
		"ff": await _arm_ff()
		"beetle": await _arm_beetle()
		"noise": await _arm_noise()
		"auto": await _arm_auto()
		_: bad.append("no such arm " + arm)
	for tag in MUST.get(arm, []):
		if not ran.has(tag):
			bad.append(tag + "(never ran)")
	if N() != null:
		print("STRIKE stats %s" % str(N().stats))
	var line := "STRIKE-%s: %s" % [arm.to_upper(), "PASS" if bad.is_empty() else "FAIL " + ",".join(bad)]
	if not notes.is_empty():
		line += " (" + "; ".join(notes) + ")"
	print(line)
	quit(0 if bad.is_empty() else 1)


func _has_row() -> bool:
	for r in load("res://fps/v58/req/cfg.gd").catalogue():
		if String((r as Dictionary).get("id", "")) == "orbital_uplink":
			return true
	return false


func _arm_off() -> void:
	_ok("OFF-NODE", N() == null, "node %s" % str(N()))
	await RI.tap(self, KEY_3)
	await _f(10)
	var raised: bool = N() != null and bool(N().raised)
	_ok("OFF-KEY", not raised, "key 3 raised a designator: %s" % raised)
	_ok("OFF-ROW", not _has_row(), "Uplink row on the menu: %s" % _has_row())


func _arm_key() -> void:
	var n := N()
	if n == null:
		_ok("KEY-RAISE", false, "no StrikeV69 node")
		return
	await RI.tap(self, KEY_3)
	await _f(10)
	_ok("KEY-RAISE", bool(n.raised), "raised %s, kind %s" % [n.raised, n.kind()])
	await process_frame
	var rf: Node3D = game.rifle
	_ok("KEY-GUN-AWAY", rf != null and not rf.visible, "gun visible %s" % (str(rf.visible) if rf != null else "no rifle"))
	var a0 := int(rf.get("ammo")) if rf != null else -1
	var s0 := int(rf.get("shots")) if rf != null else -1
	n.aim_override = _ahead(600.0) + Vector3.UP * 3000.0   # far out of range: the hold never locks here
	RI.button(MOUSE_BUTTON_LEFT, true)
	await _s(1.0)
	RI.button(MOUSE_BUTTON_LEFT, false)
	await _f(5)
	var a1 := int(rf.get("ammo")) if rf != null else -1
	var s1 := int(rf.get("shots")) if rf != null else -1
	_ok("KEY-NO-SHOT", a1 == a0 and s1 == s0 and a0 >= 0, "ammo %d -> %d, shots %d -> %d with left mouse held 1 s" % [a0, a1, s0, s1])
	RI.button(MOUSE_BUTTON_WHEEL_UP, true)
	await _f(2)
	RI.button(MOUSE_BUTTON_WHEEL_UP, false)
	await _f(2)
	_ok("KEY-WHEEL", n.kind() == "lance", "after one wheel notch: %s (HUD '%s')" % [n.kind(), String(n.hud_lines().reticle)])
	await RI.tap(self, KEY_1)
	await _f(20)
	_ok("KEY-LOWER", not bool(n.raised) and rf != null and rf.visible, "raised %s, gun visible %s" % [n.raised, rf.visible if rf != null else false])


func _arm_hold() -> void:
	var n := N()
	if n == null:
		_ok("HOLD-LOCK", false, "no StrikeV69 node")
		return
	var pts0: int = Pts.ledger.points(Pts.seat_now())
	await RI.tap(self, KEY_3)
	await _f(6)
	game.player.eye.rotation.x = -0.12   # look down at the sand ahead (real camera ray, no override)
	await _f(6)
	_ok("HOLD-SHORT", bool(n.aim_ok), "aim point %s ok %s (%.0f m)" % [str(n.aim_point.round()), n.aim_ok, n.aim_point.distance_to(game.player.global_position)])
	RI.button(MOUSE_BUTTON_LEFT, true)
	await _s(2.5)
	RI.button(MOUSE_BUTTON_LEFT, false)
	await _f(4)
	_ok("HOLD-SHORT", int(n.stats.locks) == 0 and int(n.stats.fired) == 0, "2.5 s held: locks %d fired %d" % [n.stats.locks, n.stats.fired])
	RI.button(MOUSE_BUTTON_LEFT, true)
	await _s(3.4)
	RI.button(MOUSE_BUTTON_LEFT, false)
	await _f(4)
	_ok("HOLD-LOCK", int(n.stats.locks) == 1 and int(n.stats.fired) == 1, "3.4 s held: locks %d fired %d (%s)" % [n.stats.locks, n.stats.fired, n.last_msg])
	var pts1: int = Pts.ledger.points(Pts.seat_now())
	_ok("HOLD-SPEND", pts0 - pts1 == 500 or not Pts.enabled(), "points %d -> %d" % [pts0, pts1])
	var chip := String(n.hud_lines().chips[0])
	_ok("HOLD-COOL", n.cool_left("missile") > 55.0 and (chip.begins_with("MISSILE 0:5") or chip.begins_with("MISSILE 1:00")),
		"cooldown %.1f s, chips %s" % [n.cool_left("missile"), str(n.hud_lines().chips)])
	var ring_ok: bool = not n.pending.is_empty() and n.pending[0].ring != null and is_instance_valid(n.pending[0].ring)
	_ok("HOLD-RING", ring_ok and not (n.hud_lines().countdowns as Array).is_empty(), "ring %s, countdown %s" % [ring_ok, str(n.hud_lines().countdowns)])
	await _s(8.0)
	_ok("HOLD-LAND", int(n.stats.impacts) == 6 and n.pending.is_empty() and n.missiles.is_empty(), "impacts %d, pending %d, missiles in the air %d" % [n.stats.impacts, n.pending.size(), n.missiles.size()])


func _arm_drift() -> void:
	var n := N()
	if n == null:
		_ok("DRIFT-RESET", false, "no StrikeV69 node")
		return
	await RI.tap(self, KEY_3)
	await _f(6)
	var P := _ahead(150.0)
	n.aim_override = P
	RI.button(MOUSE_BUTTON_LEFT, true)
	await _s(1.5)
	n.aim_override = P + Vector3(6.0, 0, 0)
	await _s(2.7)
	RI.button(MOUSE_BUTTON_LEFT, false)
	await _f(4)
	var resets := 0
	for e in n.events:
		if String(e[1]) == "reset:drift":
			resets += 1
	_ok("DRIFT-RESET", resets >= 1, "drift resets %d" % resets)
	_ok("DRIFT-NO-LOCK", int(n.stats.locks) == 0, "locks inside 4.2 s: %d" % n.stats.locks)


func _arm_credits() -> void:
	var n := N()
	if n == null or not Pts.enabled():
		_ok("CREDITS-POOR", false, "node %s, points on %s" % [str(N()), Pts.enabled()])
		return
	var seat := Pts.seat_now()
	var P := _ahead(150.0)
	Pts.ledger.seat(seat)["points"] = 400
	var r0: Dictionary = n.request(seat, "missile", P)
	_ok("CREDITS-POOR", not bool(r0.ok) and String(r0.reason).begins_with("Not enough") and Pts.ledger.points(seat) == 400, "400 cr: %s" % str(r0))
	Pts.ledger.seat(seat)["points"] = 10000
	var r1: Dictionary = n.request(seat, "missile", P)
	_ok("CREDITS-SPEND", bool(r1.ok) and Pts.ledger.points(seat) == 9500, "10,000 cr: %s, now %d" % [str(r1), Pts.ledger.points(seat)])
	var r2: Dictionary = n.request(seat, "missile", P)
	_ok("CREDITS-COOL", not bool(r2.ok) and String(r2.reason).contains("cooling"), "at once again: %s" % str(r2))
	await _s(8.0)


func _arm_uplink() -> void:
	var n := N()
	if n == null:
		_ok("UPLINK-GATE", false, "no StrikeV69 node")
		return
	var seat := Pts.seat_now()
	Pts.ledger.seat(seat)["points"] = 10000
	var P := _ahead(400.0)
	var r0: Dictionary = n.request(seat, "lance", P)
	_ok("UPLINK-GATE", not bool(r0.ok) and String(r0.reason).contains("offline"), "no Uplink: %s" % str(r0))
	var listed := false
	for r in load("res://fps/v58/req/req.gd").listed():
		listed = listed or String((r as Dictionary).get("id", "")) == "orbital_uplink"
	_ok("UPLINK-ROW", listed, "orbital_uplink on the menu: %s" % listed)
	var b: Dictionary = game.req_v58.request(seat, "orbital_uplink")
	await _f(5)
	var dish = game.get_node_or_null("StrikeUplinkV69")
	_ok("UPLINK-BUY", bool(b.ok) and dish != null and n.uplink_up() and Pts.ledger.points(seat) == 8500, "buy %s, dish %s at %s, points %d" % [str(b), str(dish),
		str((dish as Node3D).global_position.round()) if dish != null else "-", Pts.ledger.points(seat)])
	var r1: Dictionary = n.request(seat, "lance", P)
	_ok("UPLINK-LANCE", bool(r1.ok) and Pts.ledger.points(seat) == 6500, "with Uplink: %s, points %d" % [str(r1), Pts.ledger.points(seat)])
	await _s(1.0)
	n.uplink_damage(1.0e6, "gauge")
	_ok("UPLINK-OFFLINE", not n.uplink_up() and dish != null and is_instance_valid(dish), "Uplink up %s, wreck stands %s" % [n.uplink_up(), dish != null and is_instance_valid(dish)])
	await _s(11.6)
	_ok("UPLINK-FALLING-LANDS", int(n.stats.impacts) == 1, "impacts after the Uplink died: %d" % n.stats.impacts)
	n.cool_until.clear()
	var r2: Dictionary = n.request(seat, "lance", P)
	_ok("UPLINK-OFFLINE", not bool(r2.ok) and String(r2.reason).contains("offline"), "after it died: %s; HUD chips %s" % [str(r2), str(n.hud_lines().chips)])


func _arm_ff() -> void:
	var n := N()
	if n == null:
		_ok("FF-DANGER", false, "no StrikeV69 node")
		return
	var P := _ahead(220.0)
	var side := Vector3(1, 0, 0)
	var m2 = _soldier("unsc_marine", P + Vector3(0, 0, 20.0))
	await _f(10)
	_put_player(P + Vector3(0, 0, -9.0))
	await _f(10)
	var h0: float = float(game.vitals.health)
	var d2a: float = (m2 as Node3D).global_position.distance_to(P) if m2 != null else -1.0
	var r: Dictionary = n.request(Pts.seat_now(), "missile", P)
	print("STRIKE ff request %s; marine2 %s" % [str(r), str(m2)])
	await _f(30)
	_ok("FF-DANGER", bool(n.danger_close) and bool(n.hud_lines().danger), "DANGER CLOSE shown %s (player %.1f m from the centre)" % [n.danger_close,
		Vector2(game.player.global_position.x - P.x, game.player.global_position.z - P.z).length()])
	await _s(3.8)
	var d2b: float = (m2 as Node3D).global_position.distance_to(P) if m2 != null and is_instance_valid(m2) else -1.0
	_ok("FF-FLEE", int(n.stats.fled) >= 1 and d2b > d2a + 4.0, "fled orders %d; far Marine %.1f -> %.1f m from the centre" % [n.stats.fled, d2a, d2b])
	# a Marine and a Grunt standing at 5 m when the salvo lands (spawned after the run-out order, so they are still there; no time to shoot each other)
	var m1 = _soldier("unsc_marine", P + side * 5.0)
	var g1 = _soldier("cov_grunt", P - side * 5.0)
	await _f(3)
	var hp_m1: float = float(m1.hp) + float(m1.shield) if m1 != null else -1.0
	var hp_g1: float = float(g1.hp) + float(g1.shield) if g1 != null else -1.0
	var ff0 := int(n.stats.ff_soldiers)
	var foe0 := int(n.stats.foe_soldiers)
	await _s(4.5)
	var hp_m1b: float = float(m1.hp) + float(m1.shield) if m1 != null and is_instance_valid(m1) else 0.0
	var hp_g1b: float = float(g1.hp) + float(g1.shield) if g1 != null and is_instance_valid(g1) else 0.0
	_ok("FF-MARINE", hp_m1 > 0.0 and hp_m1b < hp_m1 and int(n.stats.ff_soldiers) > ff0, "near Marine hp+shield %.0f -> %.0f, strike hits on the UNSC side %d" % [hp_m1, hp_m1b, int(n.stats.ff_soldiers) - ff0])
	_ok("FF-GRUNT", hp_g1 > 0.0 and hp_g1b < hp_g1 and int(n.stats.foe_soldiers) > foe0, "Grunt hp+shield %.0f -> %.0f, strike hits on the Amalgam %d" % [hp_g1, hp_g1b, int(n.stats.foe_soldiers) - foe0])
	_ok("FF-PLAYER", int(n.stats.ff_player) >= 1 and float(game.vitals.health) < h0, "player hits %d, health %.0f -> %.0f" % [n.stats.ff_player, h0, float(game.vitals.health)])


func _arm_beetle() -> void:
	var n := N()
	var sv = load("res://fps/v67/survival/surv.gd").get_for(game)
	if n == null or sv == null or (sv.beetles as Array).is_empty():
		_ok("BEETLE-HURT", false, "node %s, survival %s" % [str(n), str(sv)])
		return
	var bd = sv.beetles[0]
	bd.launch()
	await _f(30)
	var v = bd.v
	v.set_paused(true)   # held still for the gauge
	n.make_uplink()
	Pts.ledger.seat(Pts.seat_now())["points"] = 10000
	var at: Vector3 = (v as Node3D).global_position
	var s0: Dictionary = VehDmg.st(v)
	var hp0 := float(s0.hp)
	var r: Dictionary = n.request(Pts.seat_now(), "lance", at)
	print("STRIKE beetle request %s at %s, hp %.0f / %.0f, is_beetle %s" % [str(r), str(at.round()), hp0, float(s0.max), n.is_beetle(v)])
	await _s(13.0)
	var s1: Dictionary = VehDmg.st(v)
	var hp1 := float(s1.hp)
	_ok("BEETLE-HURT", hp1 <= hp0 - 0.3 * float(s1.max), "Titan Beetle hp %.0f -> %.0f of %.0f (lance cap %.0f %%)" % [hp0, hp1, float(s1.max), 100.0 * Strike.tnum("lance", "beetle_max_frac", 1.0)])
	_ok("BEETLE-ALIVE", hp1 > 0.0 and not bool(s1.wreck), "alive %s, wreck %s" % [hp1 > 0.0, s1.wreck])
	notes.append("beetle %.0f -> %.0f of %.0f" % [hp0, hp1, float(s1.max)])


func _arm_noise() -> void:
	var n := N()
	if n == null:
		_ok("NOISE-EVENTS", false, "no StrikeV69 node")
		return
	var P := _ahead(300.0)
	var d = game.soldiers
	var got := 0
	var seen := {}
	var r: Dictionary = n.request(Pts.seat_now(), "missile", P)
	for i in int(9.0 * 60.0):
		await physics_frame
		for e in d.shot_events:
			var key := str(e)
			if int(e[3]) == -1000 and (e[1] as Vector3).distance_to(P) <= 80.0 and not seen.has(key):
				seen[key] = true
				got += 1
	_ok("NOISE-EVENTS", got >= 6 * 7 and int(n.stats.noise) == 6, "request %s; strike shot events heard %d (want >= 42), noise %d" % [str(r.ok), got, n.stats.noise])


func _arm_auto() -> void:
	var n := N()
	if n == null:
		_ok("AUTO-LANDS", false, "no StrikeV69 node")
		return
	await _s(24.0)
	_ok("AUTO-LANDS", int(n.stats.fired) == 2 and int(n.stats.impacts) == 7 and n.uplink_up(), "fired %d, impacts %d (want 2 / 7), Uplink up %s" % [n.stats.fired, n.stats.impacts, n.uplink_up()])
