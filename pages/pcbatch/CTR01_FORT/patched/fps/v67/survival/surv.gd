## J-126 S2 SURVIVAL (survival_v67; S2_SURVIVAL_RUN_SPEC_2026-12-01 + Costa's 23:27Z amendment): the 20-minute run's clock, the wave table (C3),
## the Spirit dropship waves (C4, ship_pilot.gd), the troop loads under the ~60-alive cap (C5) and, from 20:00, the endless heavy wave: Spirits full of
## Highborn, Dragonfly bombers (bomber_pilot.gd) and Titan Beetles (beetle_drive.gd), added while the frame rate allows. No win: the run ends only when
## C7 calls lose(); the score is the time survived past 20:00. Data: data/v67/survival_waves.json (every number a GUESS, G5).
## Hooks (two marked lines in fps/v66/desert/desert_game_node.gd): attach() at the end of setup, before the load screen and the warm-up (the pool's
## materials are warmed with the rest); _waves() returns at once while this is on (the run's waves replace the 45 s squads).
## Rule 4: nothing here is a physics body. Ships and bombers are real craft controllers posed on scripted paths; when one is disabled or destroyed the
## crash lane (airdmg_v66, deadstick, mgr) takes it as it takes any craft. Bombs fall on a scripted arc.
## Gauge controls, env REACH_SURVIVAL_CONTROL (never set in play): noclock (the endless wave never starts), noendless (only its first cycle launches),
## nowaves (the table launches nothing), nocap (the cap is not applied), nohitbox (ships carry no collision: rounds pass through).
## Children with their own switches (attached in setup): baseguns.gd (C6, basegun_v67: the two chairs at the firebase) and survend.gd (C7, survend_v67: Firebase Command's health, the loss, the end screen).
## Gauge env (never set in play): REACH_SURVIVAL_START_S (the run clock starts at this many seconds), REACH_SURVIVAL_CAP (the cap), REACH_SURVIVAL_TRACE=on (one row a second).
## Views (Rule 10): the first-person desert game. Fiction: a video game.
extends Node

const Terrain := preload("res://sim/v66/desert/terrain.gd")
const AirDmg := preload("res://fps/v66/crash/airdmg.gd")
const VehDmg := preload("res://fps/v58/vehdmg_v58.gd")
const ShipPilot := preload("res://fps/v67/survival/ship_pilot.gd")
const BomberPilot := preload("res://fps/v67/survival/bomber_pilot.gd")
const BeetleDrive := preload("res://fps/v67/survival/beetle_drive.gd")
const PATH := "res://data/v67/survival_waves.json"
const NODE_NAME := "SurvivalV67"

signal blast(at: Vector3, radius: float, damage: float, label: String)   ## every bomb burst (Firebase Command and the base guns, C2/C6/C7, may listen)
signal run_lost(reason: String, survived_s: float, past_20_s: float)

static var _doc: Dictionary = {}
static var _read := false
static var _on := -1
static var _control := "?"

var game: Node = null
var host: Node = null
var clock := 0.0                 ## the run clock (s); runs while the game is not paused and the clock is not held
var clock_held := false          ## C1/C2 (Claude 1): hold the clock until the player has control (hold_clock())
var started := false
var lost := false
var lost_reason := ""
var cap := 60
var plan: Array = []             ## [{t, kind: ship, load, wave, k, n}] the table's launches, in time order
var plan_i := 0
var queue: Array = []            ## launches due, waiting for a free ship, the gap or room under the cap
var last_launch := -1000.0
var ships: Array = []            ## ShipPilot
var bombers: Array = []          ## BomberPilot
var beetles: Array = []          ## BeetleDrive
var endless_on := false
var endless_at := -1.0
var cycle := 0
var next_cycle := INF
var bombs: Array = []            ## [{p, v, src}] bombs in flight (scripted arcs)
var bomb_mm: MultiMeshInstance3D = null
var alive_cov := 0
var _alive_t := 0.0
var _frame_ms: Array = []        ## [real ms] of the governor window
var _draws: Array = []
var _trace_t := 0.0
var trace: Array = []            ## REACH_SURVIVAL_TRACE rows: {t, ms_avg, ms_max, draws_max, alive, ships_air, bombers, beetles}
var log_rows: Array = []
var stats := {"launches": 0, "ships_landed": 0, "ships_downed": 0, "troops_landed": 0, "troops_lost_aboard": 0, "held": 0, "cap_peak": 0,
	"endless_cycles": 0, "endless_launches": 0, "endless_ships": 0, "bombers_sent": 0, "bombers_downed": 0, "bombs": 0, "beetles_sent": 0,
	"beetles_killed": 0, "governor_holds": 0, "pool_ms": 0.0, "pool_ships": 0, "pool_bombers": 0, "pool_beetles": 0}


# ---- switch and data ---------------------------------------------------------------------------------------------------------------------------------------

static func doc() -> Dictionary:
	if not _read:
		_read = true
		var f := FileAccess.open(PATH, FileAccess.READ)
		if f != null:
			var d = JSON.parse_string(f.get_as_text())
			if d is Dictionary:
				_doc = d
				_apply_difficulty()
	return _doc


## V67 talk (Costa 2 Dec, via Claude1 22:59Z): Standard and Hard. values.difficulty.<name> is laid over values (dictionaries merged key by key, lists and
## numbers replaced), then load_mult scales every load (table waves, trickle, endless ship_load; rounded, at least 1). The choice: env
## REACH_SURVIVAL_DIFFICULTY, else values.difficulty.default ("standard"). Standard = the table as it stands.
static var difficulty := "standard"
static func _apply_difficulty() -> void:
	var v = _doc.get("values", {})
	if not (v is Dictionary):
		return
	var dd = (v as Dictionary).get("difficulty", {})
	if not (dd is Dictionary):
		return
	var pick := OS.get_environment("REACH_SURVIVAL_DIFFICULTY").strip_edges().to_lower()
	if pick == "":
		pick = String((dd as Dictionary).get("default", "standard"))
	if not (dd as Dictionary).has(pick):
		pick = "standard"
	difficulty = pick
	var over = (dd as Dictionary).get(pick, {})
	if not (over is Dictionary):
		return
	_merge(v, over)
	var m := float((over as Dictionary).get("load_mult", 1.0))
	if absf(m - 1.0) > 0.001:
		var loads: Array = []
		for w in (v as Dictionary).get("waves", []):
			loads.append(w.get("load", {}))
		loads.append(((v as Dictionary).get("trickle", {}) as Dictionary).get("load", {}))
		loads.append(((v as Dictionary).get("endless", {}) as Dictionary).get("ship_load", {}))
		for ld in loads:
			if ld is Dictionary:
				for k in (ld as Dictionary).keys():
					if not String(k).begins_with("_"):
						ld[k] = maxi(1, int(round(float(ld[k]) * m)))


static func _merge(dst: Dictionary, src: Dictionary) -> void:
	for k in src:
		if String(k).begins_with("_") or String(k) == "load_mult":
			continue
		if src[k] is Dictionary and dst.get(k) is Dictionary:
			_merge(dst[k], src[k])
		else:
			dst[k] = src[k]


static func on() -> bool:
	if _on < 0:
		var env := OS.get_environment("REACH_SURVIVAL_V67").strip_edges().to_lower()
		if env in ["on", "1", "true"]:
			_on = 1
		elif env in ["off", "0", "false"]:
			_on = 0
		else:
			_on = 1 if bool((doc().get("flags", {}) as Dictionary).get("survival_v67", false)) else 0
	return _on == 1


## OLDMODEL put-back (Claude1 rule 2 Dec 03:43Z: every new flag gets a put-back row): force_v66 = the game before V67 (survival off); reset = read the file and env again.
static func force_v66() -> void:
	_on = 0


static func reset() -> void:
	_on = -1
	_read = false
	_doc = {}
	_control = "?"
	difficulty = "standard"


static func control() -> String:
	if _control == "?":
		_control = OS.get_environment("REACH_SURVIVAL_CONTROL").strip_edges().to_lower()
	return _control


static func val(key: String, dflt = null):
	return (doc().get("values", {}) as Dictionary).get(key, dflt)


static func sec(key: String, dflt = null):
	var s = val(key, {})
	return s if s is Dictionary else ({} if dflt == null else dflt)


## "m:ss" (or a number of seconds) -> seconds
static func t_of(v) -> float:
	if v is String:
		var p := (v as String).split(":")
		if p.size() == 2:
			return float(p[0]) * 60.0 + float(p[1])
		return float(v)
	return float(v)


static func xz(a, y := 0.0) -> Vector3:
	return Vector3(float(a[0]), y, float(a[1]))


static func ground(p: Vector3) -> float:
	return Terrain.height_at(p.x, p.z)


static func get_for(g: Node) -> Node:
	if g == null or not is_instance_valid(g) or not g.has_meta("survival_v67"):
		return null
	var n = g.get_meta("survival_v67")
	return n if n != null and is_instance_valid(n) else null


## desert_game_node.setup (one marked line): the run's node, its pools built now (during the load, before the warm-up). null when off.
static func attach(h: Node, g: Node) -> Node:
	if not on() or g == null:
		return null
	var n: Node = load("res://fps/v67/survival/surv.gd").new()
	n.name = NODE_NAME
	h.add_child(n)
	n.setup(h, g)
	return n


## C1/C2 (Claude 1): true holds the clock (the drop-in cutscene, the base drop); false lets it run. The clock never runs while the game is paused.
static func hold_clock(g: Node, held: bool) -> void:
	var n = get_for(g)
	if n != null:
		n.clock_held = held


# ---- set-up ------------------------------------------------------------------------------------------------------------------------------------------------

func setup(h: Node, g: Node) -> void:
	host = h
	game = g
	g.set_meta("survival_v67", self)
	cap = int(val("cap_alive", 60))
	if is_laptop():   # pkg_3i (Claude1 16:36Z 3 Dec): the laptop's own cap when it hosts or plays solo (the fallback); the PC sizing row sets cap_alive
		cap = int(val("cap_alive_laptop", cap))
		stats.cap_profile = "laptop"
	else:
		stats.cap_profile = "default"
	if OS.get_environment("REACH_SURVIVAL_CAP") != "":
		cap = int(OS.get_environment("REACH_SURVIVAL_CAP"))
	if OS.get_environment("REACH_SURVIVAL_START_S") != "":
		clock = float(OS.get_environment("REACH_SURVIVAL_START_S"))
	_build_plan()
	var t0 := Time.get_ticks_usec()
	_build_pools()
	stats.pool_ms = snappedf((Time.get_ticks_usec() - t0) / 1000.0, 0.1)
	_bomb_drawer()
	_troop_warm()
	load("res://fps/v67/survival/baseguns.gd").attach(self)   # J-126 C6 BASE GUNS (basegun_v67): the two chairs at the firebase; null when off
	load("res://fps/v67/survival/survend.gd").attach(self)   # J-126 C7 END STATE (survend_v67): Firebase Command's health, the loss, the end screen; null when off
	load("res://fps/v68/fortturret/fortturret.gd").attach_ft(self)   # V68 FORTTURRET (fortturret_v68): the fortress hex's two crewless CTR-01 turrets at v0/v16; null when off
	say("SURVIVAL: difficulty %s" % difficulty)
	say("SURVIVAL: on (cap %d, %d launches in the table, endless at %s, pools: %d Spirits, %d Dragonflies, %d Titan Beetles in %.1f ms, clock from %.0f s, control '%s')" % [
		cap, plan.size(), str(sec("endless").get("at", "20:00")), int(stats.pool_ships), int(stats.pool_bombers), int(stats.pool_beetles), float(stats.pool_ms), clock, control()])
	load("res://fps/v67/stormrun/stormrun.gd").attach(self)   # V67 C10 STORMRUN (stormrun_v67): the run's sandstorm (off: null)


func say(line: String) -> void:
	log_rows.append(line)
	print(line)


func _build_plan() -> void:
	plan.clear()
	if control() == "nowaves":
		return
	for w in val("waves", []):
		var n := int(w.get("ships", 1 if not (w.has("bombers") or w.has("beetles") or w.has("warn")) else 0))
		var wt := t_of(w.get("at", "0:00"))
		for k in n:
			plan.append({"t": wt, "kind": "ship", "load": w.get("load", {}), "wave": int(w.get("id", 0)), "k": k, "n": n, "rank": String(w.get("rank", ""))})
		for kind in ["bombers", "beetles"]:   # pkg_3 (V67 talk table): flyers and vehicles at their minute
			if int(w.get(kind, 0)) > 0:
				plan.append({"t": wt, "kind": kind, "count": int(w[kind]), "wave": int(w.get("id", 0)), "k": 0, "n": 1})
		if String(w.get("warn", "")) != "":
			plan.append({"t": wt, "kind": "warn", "text": String(w.warn), "wave": int(w.get("id", 0)), "k": 0, "n": 1})
	var tr: Dictionary = sec("trickle")
	if not tr.is_empty():
		var t := t_of(tr.get("from", "16:30"))
		var until := t_of(tr.get("until", "20:00"))
		var every := maxf(5.0, float(tr.get("every_s", 60.0)))
		var i := 0
		while t < until - 0.01:
			for k in int(tr.get("ships", 1)):
				plan.append({"t": t, "kind": "ship", "load": tr.get("load", {}), "wave": 50 + i, "k": i % 3, "n": 3})
			t += every
			i += 1
	plan.sort_custom(func(a, b): return float(a.t) < float(b.t) or (float(a.t) == float(b.t) and int(a.k) < int(b.k)))
	while plan_i < plan.size() and float(plan[plan_i].t) < clock - 1.0:   # a gauge start late in the run: the table before it is not replayed
		plan_i += 1


func _build_pools() -> void:
	var sh: Dictionary = ShipPilot.hull(self)   # CICADA (survcicada_v67): the Cicada over the Horntail row when on
	var spire := xz(val("spire", [4240, 4240]))
	var r10 := ShipPilot.prepare(self, sh)
	for i in (0 if _nopool() else int(sh.get("pool", 8))):
		var p = ShipPilot.make(self, i, r10)
		if p != null:
			ships.append(p)
	stats.pool_ships = ships.size()
	var en: Dictionary = sec("endless")
	var bm: Dictionary = en.get("bombers", {})
	for i in (0 if _nopool() else int(bm.get("pool", 10))):
		var b = BomberPilot.make(self, i, bm)
		if b != null:
			bombers.append(b)
	stats.pool_bombers = bombers.size()
	var bt: Dictionary = en.get("beetles", {})
	for i in (0 if _nopool() else int(bt.get("pool", 2))):
		var e = BeetleDrive.make(self, i, bt)
		if e != null:
			beetles.append(e)
	stats.pool_beetles = beetles.size()
	if beetles.is_empty() and int(bt.get("pool", 2)) > 0:
		say("SURVIVAL: no Titan Beetle row (scarab) in the vehicle rows (walker_v65 off or the package missing): the endless wave runs Spirits and Dragonflies only")
	if bombers.is_empty() and int(bm.get("pool", 10)) > 0:
		say("SURVIVAL: no Dragonfly row (seraph) in the game's tuning: the endless wave runs Spirits and Titan Beetles only")


## the bombs in flight: one MultiMesh (one draw call for all of them)
func _bomb_drawer() -> void:
	bomb_mm = MultiMeshInstance3D.new()
	bomb_mm.name = "SurvBombs"
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	var cap_m := CapsuleMesh.new()
	cap_m.radius = 0.35
	cap_m.height = 1.8
	cap_m.radial_segments = 8
	cap_m.rings = 2
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.35, 0.22, 0.45)
	mat.emission_enabled = true
	mat.emission = Color(0.75, 0.45, 1.0)
	mat.emission_energy_multiplier = 2.0
	cap_m.material = mat
	mm.mesh = cap_m
	mm.instance_count = 128
	mm.visible_instance_count = 0
	bomb_mm.multimesh = mm
	bomb_mm.custom_aabb = AABB(Vector3(-7000, -500, -7000), Vector3(14000, 3000, 14000))
	bomb_mm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(bomb_mm)


# ---- the run -----------------------------------------------------------------------------------------------------------------------------------------------

func _process(delta: float) -> void:
	var win := float(sec("endless").get("governor", {}).get("window_s", 5.0))
	_frame_ms.append(delta * 1000.0)
	_draws.append(int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)))
	var keep := maxi(10, int(win * 60.0))
	while _frame_ms.size() > keep:
		_frame_ms.pop_front()
		_draws.pop_front()


func frame_ms_avg() -> float:
	if _frame_ms.is_empty():
		return 0.0
	var s := 0.0
	for m in _frame_ms:
		s += float(m)
	return s / float(_frame_ms.size())


func draws_max() -> int:
	var m := 0
	for d in _draws:
		m = maxi(m, int(d))
	return m


func paused() -> bool:
	return game == null or bool(game.get("paused"))


func _physics_process(dt: float) -> void:
	if game == null or not is_instance_valid(game) or paused():
		return
	if load("res://fps/v68/survnet/survnet.gd").mirror_tick(self, dt):   # V68 SURVNET: a joiner's mirror runs no director (the host's clock, bombs and state come over the network)
		return
	if load("res://fps/v67/dropin/dropin.gd").holding(game): return   # V67 DROPIN: the run clock starts when the player has control (S2)
	if not clock_held and not lost:
		clock += dt
		started = true
	_count_alive(dt)
	_troop_warm_free()
	if not lost:
		_due()
		_hold()
		_endless()
		_launch_queue()
	if _warn_ui != null and _warn_left > 0.0:
		_warn_left -= dt
		if _warn_left <= 0.0:
			_warn_ui.visible = false
	for p in ships:
		p.tick(dt)
	for b in bombers:
		b.tick(dt)
	for e in beetles:
		e.tick_drive(dt)
	_tick_bombs(dt)
	if OS.get_environment("REACH_SURVIVAL_TRACE") == "on":
		_trace_t -= dt
		if _trace_t <= 0.0:
			_trace_t = 1.0
			trace.append(trace_row())


func trace_row() -> Dictionary:
	var mx := 0.0
	for m in _frame_ms:
		mx = maxf(mx, float(m))
	return {"t": snappedf(clock, 0.1), "ms_avg": snappedf(frame_ms_avg(), 0.01), "ms_max": snappedf(mx, 0.01), "draws_max": draws_max(), "alive": alive_cov,
		"ships_air": ships_busy(), "bombers": bombers_busy(), "beetles": beetles_busy(), "endless": endless_on,
		"command_hp": snappedf(float(get_node("SurvEnd").hp), 1.0) if has_node("SurvEnd") else -1.0}


func _count_alive(dt: float) -> void:
	_alive_t -= dt
	if _alive_t > 0.0:
		return
	_alive_t = 0.25
	alive_cov = 0
	var d = game.get("soldiers")
	if d == null:
		return
	for s in d.soldiers:
		if is_instance_valid(s) and s.alive and String(s.team) == "cov":
			alive_cov += 1
	stats.cap_peak = maxi(int(stats.cap_peak), alive_cov)


## troops still aboard ships that have launched (they count against the cap before they land)
func aboard() -> int:
	var n := 0
	for p in ships:
		n += p.aboard()
	return n


func ships_busy() -> int:
	var n := 0
	for p in ships:
		if p.busy():
			n += 1
	return n


func bombers_busy() -> int:
	var n := 0
	for b in bombers:
		if b.busy():
			n += 1
	return n


func beetles_busy() -> int:
	var n := 0
	for e in beetles:
		if e.busy():
			n += 1
	return n


func _due() -> void:
	while plan_i < plan.size() and float(plan[plan_i].t) <= clock:
		var e: Dictionary = (plan[plan_i] as Dictionary).duplicate()
		plan_i += 1
		if endless_on:
			continue   # the endless wave owns the sky from 20:00
		match String(e.get("kind", "ship")):
			"warn":
				warn(String(e.text))
				continue
			"bombers", "beetles":
				var sent := _send(String(e.kind), int(e.count))
				say("SURVIVAL %s wave %d: %d %s sent (asked %d)" % [mmss(clock), int(e.wave), sent, "Dragonflies" if e.kind == "bombers" else "Titan Beetles", int(e.count)])
				continue
		_note_rank(String(e.get("rank", "")), -1)
		queue.append(e)
		say("SURVIVAL %s wave %d ship %d/%d due (%s)" % [mmss(clock), int(e.wave), int(e.k) + 1, int(e.n), str(e.load)])


func load_n(ld: Dictionary) -> int:
	var n := 0
	for k in ld:
		n += int(ld[k])
	return n


func _launch_queue() -> void:
	if queue.is_empty():
		return
	if OS.get_environment("REACH_SURVIVAL_NOSHIPS") == "on":   # pkg_3j bisect gauge: no dropship launches (the pool stays parked)
		return
	if load("res://fps/v67/stormrun/stormrun.gd").holds(self):   # V67 C10 STORMRUN (stormrun_v67): the storm grounds aircraft: launches wait at the Spire
		return
	if clock - last_launch < float(val("launch_gap_s", 6.0)):
		return
	var e: Dictionary = queue[0]
	var n := load_n(e.load)
	_alive_t = 0.0
	_count_alive(0.0)   # a fresh count for the decision (the 0.25 s cache can miss a soldier who just stepped out)
	if control() != "nocap" and alive_cov + aboard() + n > inf_cap():
		if not bool(e.get("held", false)):
			e["held"] = true
			stats.held = int(stats.held) + 1
			say("SURVIVAL %s HOLD at the Spire: wave %d ship %d (alive %d + aboard %d + %d > cap %d)" % [mmss(clock), int(e.wave), int(e.k) + 1, alive_cov, aboard(), n, inf_cap()])
		return
	var free = null
	for p in ships:
		if p.is_free():
			free = p
			break
	if free == null:
		return
	queue.pop_front()
	free.launch(e)
	last_launch = clock
	stats.launches = int(stats.launches) + 1
	if bool(e.get("endless", false)):
		stats.endless_launches = int(stats.endless_launches) + 1
		stats.endless_ships = int(stats.endless_ships) + 1


# ---- the endless wave (Costa 23:27Z) -----------------------------------------------------------------------------------------------------------------------

func _endless() -> void:
	var en: Dictionary = sec("endless")
	var at := t_of(en.get("at", "20:00"))
	if not endless_on:
		if clock < at or control() == "noclock":
			return
		endless_on = true
		endless_at = clock
		queue = queue.filter(func(q): return bool(q.get("endless", false)))   # the table's leftovers stand down: the heavy wave owns the sky
		say("SURVIVAL %s ENDLESS starts (at %.2f s; the run ends only on a loss)" % [mmss(clock), clock])
		next_cycle = clock
	if clock < next_cycle:
		return
	if cycle >= 1 and control() == "noendless":
		next_cycle = INF
		return
	_cycle(en)
	cycle += 1
	next_cycle = clock + maxf(5.0, float(en.get("cycle_s", 60.0)))


func _cycle(en: Dictionary) -> void:
	stats.endless_cycles = int(stats.endless_cycles) + 1
	stats.want_bombers = 0
	for k in int(en.get("ships_per_cycle", 2)):
		queue.append({"t": clock, "kind": "ship", "load": en.get("ship_load", {"cov_elite": 6, "cov_grunt": 2}), "wave": 1000 + cycle, "k": k, "n": int(en.get("ships_per_cycle", 2)), "endless": true})
	var gov: Dictionary = en.get("governor", {})
	var ms := frame_ms_avg()
	var dr := draws_max()
	var room := ms <= float(gov.get("frame_ms_max", 14.0)) and dr <= int(gov.get("draws_max", 950))
	var bm: Dictionary = en.get("bombers", {})
	var rc := maxi(cycle, int(floor((clock - t_of(en.get("at", "20:00"))) / maxf(5.0, float(en.get("cycle_s", 60.0))))))   # pkg_3c: the ramp step from the clock (same as the cycle count in a run from the start; a late start is already at its step)
	var want_b := mini(int(bm.get("max", 10)), int(bm.get("first", 4)) + int(bm.get("add_per_cycle", 2)) * rc)
	var bt: Dictionary = en.get("beetles", {})
	var want_e := mini(int(bt.get("max", 2)), int(bt.get("first", 1)) + (int(bt.get("add_per_cycle", 0)) * rc if bt.has("add_per_cycle") else rc / maxi(1, int(bt.get("every_cycles", 2)))))
	var sent_b := 0
	var sent_e := 0
	var busy_b := bombers_busy()
	var busy_e := beetles_busy()
	var resv: Dictionary = en.get("heavy_reserve", {})
	var reserve := bool(resv.get("on", true)) and control() != "noreserve"
	if not room and reserve:   # pkg_3i HEAVYRESERVE (Claude1 16:36Z 3 Dec): the heavies have reserved slots in the cap; under a governor hold they still come, up to the slots ((cap - min_infantry) / infantry_per_heavy, shared), and each one out takes infantry_per_heavy infantry slots (inf_cap())
		stats.reserve_cycles = int(stats.get("reserve_cycles", 0)) + 1
		stats.governor_holds = int(stats.governor_holds) + 1   # still a governor hold (the heavies come only into their reserved slots)
		var slots := maxi(0, (cap - int(resv.get("min_infantry", 20))) / maxi(1, int(resv.get("infantry_per_heavy", 4))))
		var sb := mini(want_b, (slots + 1) / 2)
		var se := mini(want_e, slots - sb)
		stats.reserve_slots = slots
		want_b = sb
		want_e = se
	if room or reserve:
		for b in bombers:
			if load("res://fps/v67/stormrun/stormrun.gd").holds(self):   # V67 C10 STORMRUN v2 (stormrun_v67): the storm grounds aircraft: no Dragonfly launches while grounded
				break
			if busy_b + sent_b >= want_b:
				break
			if b.is_free():
				b.launch()
				sent_b += 1
		for e in beetles:
			if busy_e + sent_e >= want_e:
				break
			if e.is_free():
				e.launch()
				sent_e += 1
	elif busy_b < want_b or busy_e < want_e:
		stats.governor_holds = int(stats.governor_holds) + 1
	stats.want_bombers = want_b
	stats.want_beetles = want_e
	stats.peak_bombers_up = maxi(int(stats.get("peak_bombers_up", 0)), busy_b + sent_b)
	stats.peak_beetles_out = maxi(int(stats.get("peak_beetles_out", 0)), busy_e + sent_e)
	stats.bombers_sent = int(stats.bombers_sent) + sent_b
	stats.beetles_sent = int(stats.beetles_sent) + sent_e
	stats.endless_launches = int(stats.endless_launches) + sent_b + sent_e
	say("SURVIVAL %s ENDLESS cycle %d: +%d Spirits queued, +%d Dragonflies (%d up, want %d), +%d Titan Beetles (%d out, want %d), frame %.1f ms, draws %d%s" % [
		mmss(clock), cycle, int(en.get("ships_per_cycle", 2)), sent_b, busy_b, want_b, sent_e, busy_e, want_e, ms, dr, "" if room else " GOVERNOR HOLD"])


# ---- pkg_3 (V67 talk table): timed flyers / vehicles, the warning, the hold at the cap with ranks ---------------------------------------------------

func _send(kind: String, count: int) -> int:
	var sent := 0
	for x in (bombers if kind == "bombers" else beetles):
		if sent >= count:
			break
		if x.is_free():
			x.launch()
			sent += 1
	if kind == "bombers":
		stats.bombers_sent = int(stats.bombers_sent) + sent
	else:
		stats.beetles_sent = int(stats.beetles_sent) + sent
	return sent


var _warn_ui: Label = null
var _warn_left := 0.0
## the on-screen warning ("insane amount of enemies detected"), 6 s, centre of the screen; the log line always
func warn(text: String) -> void:
	stats.warnings = int(stats.get("warnings", 0)) + 1
	load("res://fps/v68/survnet/survnet.gd").on_warn(self, text)   # V68 SURVNET: the host's warning to the joiners
	say("SURVIVAL %s WARNING: %s" % [mmss(clock), text])
	if DisplayServer.get_name() == "headless" and OS.get_environment("REACH_SURVEND_UI") != "on":
		return
	if _warn_ui == null:
		var cl := CanvasLayer.new()
		cl.layer = 45
		add_child(cl)
		_warn_ui = Label.new()
		_warn_ui.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
		_warn_ui.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_warn_ui.add_theme_font_size_override("font_size", 40)
		_warn_ui.add_theme_color_override("font_outline_color", Color.BLACK)
		_warn_ui.add_theme_constant_override("outline_size", 10)
		_warn_ui.modulate = Color("ff6a5a")
		cl.add_child(_warn_ui)
	_warn_ui.text = text
	_warn_ui.reset_size()
	_warn_ui.position = (_warn_ui.get_viewport_rect().size - _warn_ui.size) * 0.5 - Vector2(0, 140)
	_warn_ui.visible = true
	_warn_left = 6.0


## rank: the names in values.hold.ladder (and a table wave's "rank"); the highest one faced goes on the end screen
func _note_rank(name: String, idx: int) -> void:
	if name == "":
		return
	var ladder: Array = sec("hold").get("ladder", [])
	var i := idx
	if i < 0:
		for j in ladder.size():
			if String(ladder[j].get("name", "")) == name:
				i = j
	if i > int(stats.get("rank_peak_i", -2)) or (i < 0 and String(stats.get("rank_peak", "")) == ""):
		stats.rank_peak_i = i
		stats.rank_peak = name


var hold_rank := -1
## from hold.from: the Amalgam count is held at the cap; a ship launches whenever its load fits; its load is the current rank's (one rank up every
## rank_every_s from start_rank; Hard climbs faster). Hold ships keep flying after the ceiling starts (they carry endless: true).
func _hold() -> void:
	var h: Dictionary = sec("hold")
	if h.is_empty() or control() == "nohold":
		return
	var t0 := t_of(h.get("from", "18:00"))
	if clock < t0:
		return
	var ladder: Array = h.get("ladder", [])
	if ladder.is_empty():
		return
	var r := mini(ladder.size() - 1, int(h.get("start_rank", 0)) + int((clock - t0) / maxf(1.0, float(h.get("rank_every_s", 120.0)))))
	if r != hold_rank:
		hold_rank = r
		say("SURVIVAL %s HOLD rank %d: %s" % [mmss(clock), r, String(ladder[r].get("name", "?"))])
	for q in queue:
		if bool(q.get("hold", false)):
			return   # one at a time: the queue's cap check does the rest
	var ld: Dictionary = ladder[r].get("load", {})
	_alive_t = 0.0
	_count_alive(0.0)
	if alive_cov + aboard() + load_n(ld) > inf_cap():
		return
	var any_free := false
	for p in ships:
		if p.is_free():
			any_free = true
			break
	if not any_free:
		return
	stats.hold_ships = int(stats.get("hold_ships", 0)) + 1
	_note_rank(String(ladder[r].get("name", "")), r)
	queue.append({"t": clock, "kind": "ship", "load": ld, "wave": 2000 + int(stats.hold_ships), "k": 0, "n": 1, "hold": true, "endless": true, "rank": String(ladder[r].get("name", ""))})


# ---- the loss (C7, Claude 1) ---------------------------------------------------------------------------------------------------------------------------------

## C7 calls this when Firebase Command falls or the team is wiped. Launches stop; ships and bombers in the air carry on.
func lose(reason: String) -> void:
	if lost:
		return
	lost = true
	lost_reason = reason
	var at := t_of(sec("endless").get("at", "20:00"))
	say("SURVIVAL %s LOST (%s): survived %.1f s, past 20:00 %.1f s" % [mmss(clock), reason, clock, maxf(0.0, clock - at)])
	run_lost.emit(reason, clock, maxf(0.0, clock - at))


## C7's stats screen reads this (time survived, past 20:00 = the score, dropships downed, ...)
func summary() -> Dictionary:
	var at := t_of(sec("endless").get("at", "20:00"))
	var s := stats.duplicate()
	s["clock_s"] = snappedf(clock, 0.1)
	s["past_20_s"] = snappedf(maxf(0.0, clock - at), 0.1)
	s["endless_at"] = snappedf(endless_at, 0.01)
	s["lost"] = lost
	s["lost_reason"] = lost_reason
	s["difficulty"] = difficulty
	for k in [["basegun", "SurvBaseGuns"], ["command", "SurvEnd"], ["fortturret", "FortTurretsV68"]]:   # C6 / C7 (their own switches)   # V68 FORTTURRET: + its row
		var n = get_node_or_null(String(k[1]))
		if n != null:
			s[String(k[0])] = n.summary()
	return s


static func mmss(t: float) -> String:
	var s := int(floor(t))
	return "%d:%02d" % [s / 60, s % 60]


# ---- bombs (scripted arcs) -----------------------------------------------------------------------------------------------------------------------------------

func drop_bomb(p: Vector3, v: Vector3, src: Dictionary) -> void:
	bombs.append({"p": p, "v": v, "src": src})
	load("res://fps/v68/survnet/survnet.gd").on_bomb(self, p, v)   # V68 SURVNET: sent once; the joiner draws it and its player takes the burst
	stats.bombs = int(stats.bombs) + 1


func _tick_bombs(dt: float) -> void:
	var bm: Dictionary = sec("endless").get("bombers", {})
	var R := float(bm.get("bomb_radius_m", 14.0))
	var D := float(bm.get("bomb_damage", 220.0))
	var every := maxi(1, int(bm.get("full_fx_every", 2)))
	for i in range(bombs.size() - 1, -1, -1):
		var b: Dictionary = bombs[i]
		b.v = (b.v as Vector3) + Vector3(0, -9.8 * dt, 0)
		b.p = (b.p as Vector3) + (b.v as Vector3) * dt
		var p: Vector3 = b.p
		var gy := ground(p)
		if p.y <= gy:
			bombs.remove_at(i)
			_burst(Vector3(p.x, gy + 0.5, p.z), R, D, b.src, int(stats.bombs) % every == 0)
	var mm := bomb_mm.multimesh
	var n := mini(bombs.size(), mm.instance_count)
	for i in n:
		var b: Dictionary = bombs[i]
		var dir: Vector3 = (b.v as Vector3).normalized()
		var bas := Basis.IDENTITY
		if absf(dir.dot(Vector3.UP)) < 0.999:
			bas = Basis(Quaternion(Vector3.UP, dir))
		mm.set_instance_transform(i, Transform3D(bas, b.p))
	mm.visible_instance_count = n


## one bomb burst: Amalgam bombs hurt the UNSC side (soldiers, the player on foot, vehicles and craft not crewed by the Amalgam). GUESS: no friendly fire on Amalgam soldiers.
func _burst(at: Vector3, R: float, D: float, src: Dictionary, full_fx: bool) -> void:
	if game.get("fx") != null:
		if full_fx:
			VehDmg._visual(game, null, at, R)
		else:
			game.fx.impact(at, Vector3.UP, false, false)
	var d = game.get("soldiers")
	if d != null:
		for s in d.soldiers:
			if not is_instance_valid(s) or not s.alive or String(s.team) == "cov":
				continue
			var dd: float = (s as Node3D).global_position.distance_to(at)
			if dd <= R:
				s.take_damage(D * (1.0 - dd / R), "torso", at, int(src.get("id", -3100)), "dragonfly_bomb")
	var pl = game.get("player")
	if pl != null and game.get("possession") != null and String(game.possession.mode) == "ON_FOOT" and game.get("vitals") != null and float(game.vitals.health) > 0.0:
		var dp: float = ((pl as Node3D).global_position + Vector3(0, 1, 0)).distance_to(at)
		if dp <= R:
			game.vitals.damage(D * (1.0 - dp / R), "Dragonfly bomb")
	VehDmg.splash(game, at, R, D, "blast", src, null, 0.0)
	blast.emit(at, R, D, "Dragonfly bomb")


# ---- pkg_3b fixes (laptop rows 3 Dec 01:14Z) ------------------------------------------------------------------------------------------------------------------

## AUDIOIDX: a survival craft joins game.vehicles after audio.setup() sized its per-vehicle lists (spool, two engine voices each), so audio.tick read
## spool[12] past the end every tick (SCRIPT ERROR fps/systems/audio.gd:219 in every survival run). Each craft now gets its spool slot and two silent,
## stream-less engine slots (nothing plays, nothing mixes: the 40+ pooled craft add no audio cost). Red: REACH_SURVIVAL_CONTROL=noaudiopad (the old append).
static func join_vehicles(g: Node, c: Node) -> void:
	g.vehicles.append(c)
	if control() == "noaudiopad":
		return
	var au = g.get("audio")
	if au == null or not is_instance_valid(au):
		return
	var sp = au.get("spool")
	if sp is Array:
		while (sp as Array).size() < g.vehicles.size():
			(sp as Array).append(0.0)
	var en = au.get("engines")
	if en is Array and not bool(au.get("headless")):
		while (en as Array).size() < g.vehicles.size() * 2:
			var p := AudioStreamPlayer3D.new()   # no stream, never played: audio.tick sets its pitch and volume and nothing is heard
			p.name = "SurvEngineSlot%d" % (en as Array).size()
			(au as Node).add_child(p)
			(en as Array).append(p)


## TROOPWARM: the first trooper of the run loaded the troop types' soldier and gun scenes from disk on a play frame (SURV-WAVE1 worst frame at the
## first trooper out). During the load, one invisible, unhittable, unprocessed stand-in per troop type the run can field (the director's own
## warm-up ghost, V63) is made far below the map and freed on the first run tick: the scenes are in the cache before the first Cicada opens.
## values.troopwarm: {on, types}. Red: REACH_SURVIVAL_CONTROL=nowarm.
var _warm_ghosts: Array = []
func _troop_warm() -> void:
	var tw: Dictionary = val("troopwarm", {})
	if not bool(tw.get("on", true)) or control() == "nowarm":
		stats.troopwarm = 0
		return
	var d = game.get("soldiers")
	if d == null or not d.has_method("_warm_ghost_v63"):
		stats.troopwarm = -1
		return
	var cfg_s = (d.get_script() as Script).get_script_constant_map().get("Cfg")
	var types: Dictionary = cfg_s.doc().types if cfg_s != null else {}
	var t0 := Time.get_ticks_usec()
	var k := 0
	for tid in tw.get("types", ["cov_grunt", "cov_jackal", "cov_elite"]):
		if not types.has(String(tid)):
			continue
		var g: Node = d._warm_ghost_v63("cov", String(tid), Vector3(float(k) * 3.0, -400.0, 0.0), -(300000 + k))
		if g != null:
			_warm_ghosts.append(g)
		k += 1
	stats.troopwarm = _warm_ghosts.size()
	stats.troopwarm_ms = snappedf((Time.get_ticks_usec() - t0) / 1000.0, 0.1)


func _troop_warm_free() -> void:
	if _warm_ghosts.is_empty():
		return
	for g in _warm_ghosts:
		if is_instance_valid(g):
			(g as Node).queue_free()
	_warm_ghosts.clear()


## pkg_3i HEAVYRESERVE: the infantry cap = the cap minus infantry_per_heavy (4) for every Titan Beetle and Dragonfly out, never under min_infantry (20).
## With the reserve off (data or red REACH_SURVIVAL_CONTROL=noreserve) the heavies wait for the governor's headroom as before (the laptop soak: 0 in 20 cycles).
func inf_cap() -> int:
	var resv: Dictionary = sec("endless").get("heavy_reserve", {})
	if not bool(resv.get("on", true)) or control() == "noreserve" or not endless_on:
		return cap
	var heavies := bombers_busy() + beetles_busy()
	return maxi(mini(cap, int(resv.get("min_infantry", 20))), cap - int(resv.get("infantry_per_heavy", 4)) * heavies)


## pkg_3i: the laptop profile: env REACH_SURVIVAL_PROFILE=laptop|default wins; else a CPU name containing one of values.laptop_cpus (the laptop's 5900HX).
static func is_laptop() -> bool:
	var e := OS.get_environment("REACH_SURVIVAL_PROFILE").strip_edges().to_lower()
	if e != "":
		return e == "laptop"
	var cpu := OS.get_processor_name()
	for k in val("laptop_cpus", []):
		if String(k) != "" and cpu.contains(String(k)):
			return true
	return false


## pkg_3j bisect gauge (never set in play): REACH_SURVIVAL_NOPOOL=on builds no Spirit / Dragonfly / Titan Beetle pools (the 8 parked Spirits and the 40 + 40 gone)
static func _nopool() -> bool:
	return OS.get_environment("REACH_SURVIVAL_NOPOOL") == "on"


## V67S3 POOLIDLE (V67 PC walk, 4 Dec: survival ON p95 ~150 ms; root cause read from the code: every pooled craft was built with occupied = true, so
## demo.gd's idle rule (_desert_idle_v66 bails on occupied before its far / still rules) ran all of them every physics step while parked and hidden).
## A pooled craft is now NOT occupied (the idle rule skips it: it stands far off at the Spire, then still); launch sets occupied = true, return to the pool
## sets it back. Red: REACH_SURVIVAL_CONTROL=poolticks (occupied = true while pooled, the V67S2 behaviour).
func pool_occupied() -> bool:
	return control() == "poolticks"
