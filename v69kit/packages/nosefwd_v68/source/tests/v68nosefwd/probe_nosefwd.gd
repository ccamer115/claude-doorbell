extends SceneTree
## V68 NOSEFWD gauge (nosefwd_v68). Boots the real game (fps/scenes/main.tscn) on the survival play row like tests/v67surv/probe_surv.gd, then:
##   A  the first wave's Cicadas in cruise: the angle between the drawn model's nose (centre of its bow parts minus centre of its tail parts, read on the
##      live model, level) and the craft's velocity (level), every tick, every Cicada in cruise, for 25 s of run clock.
##   B  one of them is shot down (the player's round path, as SURV-SHOOTDOWN), waits out the crash lane's pad replacement and its own return to the pool,
##      and is launched again with the same orders (that is what the waves do from the second wave on). The same angle over its whole cruise.
##   PASS = A and B each have 30+ samples and the worst angle is under 25 deg.  Prints one line "NOSEFWD: PASS|FAIL (...)". Exit 0 PASS, 1 FAIL.
##   Reds: REACH_NOSEFWD_V68=off (V68 as played: B must read ~180 deg) and REACH_NOSEFWD_CONTROL=flip (keep() turns it the wrong way: A and B FAIL).
##   godot --headless --fixed-fps 60 --path . --script res://tests/v68nosefwd/probe_nosefwd.gd
## Fiction: a video game.

const Surv := preload("res://fps/v67/survival/surv.gd")
const DropInWait := preload("res://tests/v67surv/dropin_wait.gd")
const AirDmg := preload("res://fps/v66/crash/airdmg.gd")
const VehDmg := preload("res://fps/v58/vehdmg_v58.gd")

var game: Node = null
var surv: Node = null
var W1 := 120.0
var parts := {}   ## craft instance id -> [nose nodes, tail nodes]


func _initialize() -> void:
	if OS.get_environment("REACH_SURVIVAL_V67") == "":
		OS.set_environment("REACH_SURVIVAL_V67", "on")
	var best := -1.0
	for w in Surv.val("waves", []):
		if int(w.get("ships", 0)) > 0:
			var wt := Surv.t_of(w.get("at", "0:00"))
			if best < 0.0 or wt < best:
				best = wt
	if best >= 0.0:
		W1 = best
	if OS.get_environment("REACH_SURVIVAL_START_S") == "":
		OS.set_environment("REACH_SURVIVAL_START_S", str(maxf(0.0, W1 - 10.0)))
	create_timer(1500.0).timeout.connect(func():
		print("NOSEFWD: FAIL (watchdog: ran past 25 min of wall time)")
		quit(3))
	root.size = Vector2i(1600, 900)
	game = (load("res://fps/scenes/main.tscn") as PackedScene).instantiate()
	DropInWait.quiet(game)
	root.add_child(game)
	_run.call_deferred()


func _run() -> void:
	var LS = load("res://client/v60/loadscreen/loadscreen.gd") if ResourceLoader.exists("res://client/v60/loadscreen/loadscreen.gd") else null
	for i in 20:
		await process_frame
	var w := 0.0
	while LS != null and LS.active() and w < 180.0:
		await create_timer(0.5, true, false, true).timeout
		w += 0.5
	load("res://tests/v66common/unpause_v66.gd").unpause(game)
	print("NOSEFWD start: ", await DropInWait.clear(self, game))
	surv = Surv.get_for(game)
	if surv == null:
		print("NOSEFWD: FAIL (no survival node)")
		quit(1)
		return
	var NF = load("res://fps/v68/nosefwd/nosefwd.gd")
	print("NOSEFWD gate: switch %s, control '%s', clock %.1f s, first wave %.0f s" % [str(NF.on()), String(NF.control), surv.clock, W1])
	# A: first flights
	var p = null
	var w0 := Time.get_ticks_msec()
	while p == null and surv.clock < W1 + 120.0 and (Time.get_ticks_msec() - w0) < 600000:
		await physics_frame
		for sp in surv.ships:
			if String(sp.state) == "cruise":
				p = sp
				break
	if p == null:
		print("NOSEFWD: FAIL (no Cicada in cruise by %.0f s)" % surv.clock)
		quit(1)
		return
	var a := {"n": 0, "worst": 0.0, "sum": 0.0, "bad": 0, "ships": {}}
	var t0: float = surv.clock
	while surv.clock < t0 + 25.0:
		await physics_frame
		for sp in surv.ships:
			if String(sp.state) == "cruise":
				_sample(sp, a)
	var e0: Dictionary = (p.e as Dictionary).duplicate(true)
	var turn0: float = p.c.model.rotation.y
	# B: shoot it down, wait for the pad replacement and the pool, launch again
	var c: Node3D = p.c
	var space := c.get_world_3d().direct_space_state
	var rays := 0
	while AirDmg.state(c) == "ok" and rays < 900:
		await physics_frame
		var at: Vector3 = c.global_position
		var h := space.intersect_ray(PhysicsRayQueryParameters3D.create(at + Vector3(0, -80, 0), at + Vector3(0, 40, 0), 4))
		rays += 1
		if not h.is_empty() and h.collider == c:
			VehDmg.player_round(game, h.collider, 300.0, "Gauge round", int(h.get("shape", -1)))
	var downed := AirDmg.state(c) != "ok"
	var t1: float = surv.clock
	var saw_down := false
	while surv.clock < t1 + 240.0 and (Time.get_ticks_msec() - w0) < 1300000:
		await physics_frame
		if String(p.state) == "down":
			saw_down = true
		if saw_down and String(p.state) != "down":
			break
	var turn_back: float = p.c.model.rotation.y
	var relaunched_by := "game"
	if String(p.state) == "pool":
		p.launch(e0)
		relaunched_by = "gauge"
	var b := {"n": 0, "worst": 0.0, "sum": 0.0, "bad": 0, "ships": {}}
	var t2: float = surv.clock
	var cruised := false
	while surv.clock < t2 + 200.0 and (Time.get_ticks_msec() - w0) < 1400000:
		await physics_frame
		if String(p.state) == "cruise":
			cruised = true
			_sample(p, b)
		elif cruised or String(p.state) in ["down", "pool"]:
			break
	var ok_a := int(a.n) >= 30 and float(a.worst) < 25.0
	var ok_b := int(b.n) >= 30 and float(b.worst) < 25.0
	var ok := ok_a and ok_b
	print("NOSEFWD: %s (A first flights: %d samples over %d Cicadas, worst %.1f deg, mean %.1f, %d over 25 -> %s; B Cicada %d shot down %s after %d rays, back from the crash lane at %.0f s (model yaw %.1f deg at launch, %.1f deg after the replacement), relaunched by the %s: %d samples, worst %.1f deg, mean %.1f, %d over 25 -> %s; switch %s, control '%s')" % [
		"PASS" if ok else "FAIL", int(a.n), (a.ships as Dictionary).size(), float(a.worst), float(a.sum) / maxf(1.0, float(a.n)), int(a.bad), "ok" if ok_a else "FAIL",
		int(p.idx), str(downed), rays, surv.clock, rad_to_deg(turn0), rad_to_deg(turn_back), relaunched_by, int(b.n), float(b.worst), float(b.sum) / maxf(1.0, float(b.n)), int(b.bad), "ok" if ok_b else "FAIL",
		str(NF.on()), String(NF.control)])
	quit(0 if ok else 1)


## the drawn nose against the velocity, level, in degrees
func _sample(sp, acc: Dictionary) -> void:
	var v: Vector3 = sp.vel
	v.y = 0.0
	if v.length() < 5.0 or sp.c == null or sp.c.model == null:
		return
	var id: int = (sp.c as Object).get_instance_id()
	if not parts.has(id):
		var bw: Dictionary = load("res://fps/v67/survival/ship_pilot.gd").bow
		var nose: Array = []
		var tail: Array = []
		for n in (sp.c.model as Node).find_children("*", "Node3D", true, false):
			if (bw.get("nose", []) as Array).has(String(n.name)):
				nose.append(n)
			elif (bw.get("tail", []) as Array).has(String(n.name)):
				tail.append(n)
		parts[id] = [nose, tail]
	var nl: Array = parts[id][0]
	var tl: Array = parts[id][1]
	if nl.is_empty() or tl.is_empty():
		return
	var nc := Vector3.ZERO
	for n in nl:
		nc += (n as Node3D).global_position
	var tc := Vector3.ZERO
	for n in tl:
		tc += (n as Node3D).global_position
	var f := nc / float(nl.size()) - tc / float(tl.size())
	f.y = 0.0
	if f.length() < 0.5:
		return
	var ang := rad_to_deg(f.normalized().angle_to(v.normalized()))
	acc.n = int(acc.n) + 1
	acc.sum = float(acc.sum) + ang
	acc.worst = maxf(float(acc.worst), ang)
	if ang > 25.0:
		acc.bad = int(acc.bad) + 1
	(acc.ships as Dictionary)[int(sp.idx)] = true
