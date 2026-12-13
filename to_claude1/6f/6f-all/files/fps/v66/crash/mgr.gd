## V66 lane CRASH (S-2026-11-27-CRASH): touchdown, people aboard, crashed hulls and wrecks, the sink, the cap, the pad replacement, fire and smoke, nav cuts.
## Everything here is fiction (a video game). Switches: crashsurv_v66 (touchdown outcomes, crush, climb out), wreck_v66 (hulls and wrecks), wrecknav_v66, crashfx_v66.
## Costa's picks (claude.ai/artifact/Ed5doLrtjgNnZmYqGdsYFz): touchdown belly-in <= 8 m/s / 15 deg / 25 % of top, hard to 18 / 35 / 50 %, beyond is fatal;
## only the dropships and the Lich leave a ~10-minute wreck, "make sure the non wreck ones still have a crashed state so people gets out. They just despawn
## sooner"; at most 8 wrecks; a falling craft crushes what it lands on; a replacement on the pad after 90 s. Wrecks then sink into the sand.
## A wreck is its own StaticBody3D (layer 1, the world: it blocks bullets and bodies and is cover) built from the craft's own collision pieces and its approved
## model darkened (VEHDMG's _darken: never a new shape); the craft node itself is hidden and comes back on its pad at the replacement time.
## People aboard leave through the one seat door (fps/v59/seatdoor/door.gd eject_all) and then move like any NPC (their own brains and the nav).
## Views (Rule 10): the first-person game. The ground commander view of the sand map does not exist yet (gap row G-CRASH-3).
extends Node

const L := preload("res://fps/v66/crash/loader.gd")
const AirDmg := preload("res://fps/v66/crash/airdmg.gd")
const VehDmg := preload("res://fps/v58/vehdmg_v58.gd")
const SeatDoor := preload("res://fps/v59/seatdoor/door.gd")
const HullDmg := preload("res://fps/v66/crash/hulldmg.gd")

## gauge controls only; never set in the game
static var control_no_timer := false     ## wrecks never sink (the WRECKLIFE red control)
static var control_no_nav := false       ## wrecks never cut the nav (the WRECKNAV red control)
static var control_no_crush := false
static var control_no_settle := false    ## the pad replacement is not settled onto its gear (the RESPAWN-BOARD red control)     ## nothing under a falling craft is hurt

var game = null
var wrecks: Array = []          ## [{node, craft_id, kind: wreck|crashed|burnt, age, life, sink_t, wait_t, sinking, h, nav_id, fire_t, smoke_t, n}]
var _nav_later: Array = []      ## [[wreck entry, node, ticks left]] nav cuts spread off the wreck's build frame (crash lane 12 Dec)
var lost: Array = []            ## [{craft, t}] craft waiting for their pad replacement
var sliding: Array = []         ## [{craft, t, outcome, severity, settled_t}]
var disabled_fx: Dictionary = {}
var log_rows: Array = []        ## one row per touchdown / destruction / sink (gauges read it)
var nav_cuts := 0
var nav_missing := 0
var crushed := 0
var _seq := 0


static func get_for(g, c = null):
	var host = g
	if host == null or not is_instance_valid(host):
		host = c.get_parent() if c != null and is_instance_valid(c) else null
	if host == null:
		return null
	var m = host.get_node_or_null("CrashMgrV66")
	if m == null:
		m = load("res://fps/v66/crash/mgr.gd").new()
		m.name = "CrashMgrV66"
		m.game = host
		host.add_child(m)
	if c != null and is_instance_valid(c):
		c.set_meta("cr66_game", host)
	return m


func _cfg(t: String, k: String, d):
	return L.sub(t, k, d)


func _player():
	return game.get("player") if game != null else null


func _player_pos():
	var p = _player()
	if p != null and is_instance_valid(p) and game.get("possession") != null and String(game.possession.mode) == "ON_FOOT":
		return (p as Node3D).global_position
	return null


func _riders(c) -> Array:
	return SeatDoor.riders(game, c)


func _player_in(c) -> bool:
	return game != null and game.get("possession") != null and game.possession.seat == c


# ---- touchdown ---------------------------------------------------------------------------------------------------------------------------------------------------

func on_touchdown(c, j: Dictionary, hit_obj) -> void:
	if not L.flag("crashsurv_v66"):
		AirDmg.destroy(game, c, "touchdown_off", {"label": "Crash"})
		return
	var s: Dictionary = AirDmg.st(c)
	if String(s.state) != "disabled":
		return
	var o := String(j.outcome)
	s.touch = {"outcome": o, "severity": float(j.severity), "sink": float(j.sink), "tilt": float(j.tilt), "ground_frac": float(j.ground_frac), "worst": String(j.worst),
		"min_sink_before": float(s.get("ds_min_s", INF)), "flare_s": float(s.get("ds_flare_t", 0.0)), "stall_s": float(s.get("ds_stall_t", 0.0))}
	var tp_crush := Time.get_ticks_usec()
	_crush(c)
	if OS.get_environment("REACH_CRASHPROF") == "on": print("CRASHPROF touchdown step crush %.1f ms" % ((Time.get_ticks_usec() - tp_crush) / 1000.0))
	var tp_hulldmg_touchdown := Time.get_ticks_usec()
	HullDmg.on_touchdown(c, o, float(j.severity), j.normal)   # V66 CRASH (hulldmg_v66): the area that met the ground crumples
	if OS.get_environment("REACH_CRASHPROF") == "on": print("CRASHPROF touchdown step hulldmg_touchdown %.1f ms" % ((Time.get_ticks_usec() - tp_hulldmg_touchdown) / 1000.0))
	_seq += 1
	log_rows.append({"ev": "touchdown", "craft": String(c.name), "outcome": o, "sink": snappedf(float(j.sink), 0.01), "tilt": snappedf(float(j.tilt), 0.1),
		"ground_frac": snappedf(float(j.ground_frac), 0.001), "worst": String(j.worst), "riders": _riders(c).size()})
	if o == "fatal":
		var hv0 := Vector3(c.velocity.x, 0.0, c.velocity.z)
		if hv0.length_squared() < 1.0:
			var f0: Vector3 = -(c as Node3D).global_basis.z
			hv0 = Vector3(f0.x, 0.0, f0.z)
		var fb: Vector3 = -(c as Node3D).global_basis.z
		c.set_meta("cr66_impact", {"dir": hv0.normalized() if hv0.length_squared() > 0.0001 else Vector3.FORWARD, "spd": float(j.get("slide_mps", hv0.length())), "sink": float(j.sink),
			"pitch": rad_to_deg(asin(clampf(fb.y, -1.0, 1.0))), "bank": rad_to_deg(asin(clampf(float(((c as Node3D).global_basis.x as Vector3).y), -1.0, 1.0)))})
		_jolt(c, 1.0)
		var tp_destroy_fatal := Time.get_ticks_usec()
		AirDmg.destroy(game, c, "fatal_touchdown", {"label": "Crash"})
		if OS.get_environment("REACH_CRASHPROF") == "on": print("CRASHPROF touchdown step destroy_fatal %.1f ms" % ((Time.get_ticks_usec() - tp_destroy_fatal) / 1000.0))
		return
	s.state = "down"
	s.why = o
	if bool(s.get("ds_grounded", false)):   # disabled while parked: it blows up where it stands and becomes a crashed hull (Costa 27 Nov: "They'll just like blow up and turn into crash holes")
		s.touch["outcome"] = "grounded"
		log_rows[log_rows.size() - 1]["outcome"] = "grounded"
		var at_g: Vector3 = VehDmg._centre(c)
		var ex_g: Dictionary = AirDmg.row(c).get("explosion", {"radius": 10.0, "damage": 140.0})
		var gone_g := _player_in(c)
		SeatDoor.eject_all(game, c, "crash")   # out first; then the blast hurts whoever is near, as any vehicle explosion does
		if game.get("fx") != null:
			VehDmg._visual(game, c, at_g, float(ex_g.get("radius", 10.0)))
		if game.get("soldiers") != null or game.get("player") != null:
			VehDmg._blast(game, VehDmg.mgr(game) if game.get("vitals") != null else null, c, at_g, float(ex_g.get("radius", 10.0)), float(ex_g.get("damage", 140.0)), {"team": "", "id": -1, "label": "Craft explosion"}, false)
		log_rows.append({"ev": "grounded_blew", "craft": String(c.name), "player_was_in": gone_g})
		load("res://fps/v68/wreckrest/wreckrest.gd").stand(c)   # V68 WRECKREST (wreckrest_v68): blown up while parked = the hull stands where it was, no slide (off: nothing)
		_to_wreck(c, "crashed")
		return
	# hurt everyone aboard now (seated): belly a knock, hard 40-90 % of health by severity (open seats worse)
	var hurt: float = float(_cfg("touchdown", "belly_hurt", 0.1)) if o == "belly" else lerpf(float(_cfg("touchdown", "hurt_min", 0.4)), float(_cfg("touchdown", "hurt_max", 0.9)), float(j.severity))
	hurt = load("res://fps/v68/tiltsafe/tiltsafe.gd").hurt(j, hurt)   # V68 TILTSAFE v1.2: ON = an impact under no_hurt_mps hurts nobody
	var open_x: float = float(_cfg("touchdown", "open_seat_hurt_x", 1.2)) if bool(AirDmg.row(c).get("open", false)) else 1.0
	for e in _riders(c):
		var b = e.body
		if b == null or not is_instance_valid(b):
			continue
		if bool(e.get("player", false)) or b == _player():
			continue
		if b.get("alive") == true and b.has_method("take_damage"):
			var mh: float = float(b.get("max_health")) if b.get("max_health") != null else 100.0
			var role := String(e.role)
			var x: float = open_x if role != "driver" and role != "pilot" else 1.0
			b.take_damage(mh * hurt * x, "torso", c.global_position, -1, "crash")
	if _player_in(c) and game.get("vitals") != null:
		var FoeFire = load("res://fps/v58/foefire_v58.gd")
		preload("res://fps/combat/damage.gd").player_hit(game, float(game.vitals.get("max_health") if game.vitals.get("max_health") != null else 100.0) * hurt, "Crash landing" if o == "hard" else "Belly landing", "seated", "collision")   # Step 6f-2
	c.set("flight_message", ("BELLY-IN · everyone walks away" if o == "belly" else "HARD CRASH · climb out") + " · sliding to a stop")
	var gt := ground_type((c as Node3D).global_position)
	var fwd: Vector3 = -(c as Node3D).global_basis.z
	var flat := Vector3(fwd.x, 0.0, fwd.z)
	flat = flat.normalized() if flat.length_squared() > 0.0001 else Vector3.FORWARD
	var spd := float(j.get("slide_mps", 0.0))
	var vy := 0.0
	if gt == "sand":
		spd *= float(_cfg("touchdown", "sand_keep", 0.75))
	elif float(j.sink) > float(_cfg("touchdown", "skip_min_mps", 3.0)):
		vy = float(j.sink) * float(_cfg("touchdown", "skip_k", 0.45)) * skid_scale(c, "skip_x")
		spd *= pow(float(_cfg("touchdown", "skip_keep", 0.85)), 1.0 / maxf(0.1, skid_scale(c, "slide_x")))   # a light craft skips off losing less, a heavy one digs in
	# Costa 27 Nov 21:49Z "more violent": a nose slam, a side-to-side rock, a ground loop as it slows, the pilot's camera jolts, a hard hit can tear an engine off
	var hard := o == "hard"
	var sev := float(j.severity)
	var lsgn := 1.0 if (absi(hash(String(c.name) + "loop")) % 2) == 0 else -1.0
	var ent := {"craft": c, "t": 0.0, "outcome": o, "settled_t": -1.0, "ground": gt, "dir": flat, "spd": spd, "vy": vy, "skips": 1 if vy > 0.0 else 0, "fx_t": 0.0, "dig": 0.0,
		"spd0": maxf(1.0, spd), "size": String(c.name),
		"rollover": hard and sev >= float(_cfg("touchdown", "rollover_sev", 0.75)), "ro_p": 0.0, "ro_app": 0.0, "loop": lsgn * float(_cfg("touchdown", "loop_deg_hard" if hard else "loop_deg_belly", 0.0)), "loop_app": 0.0, "app_r": 0.0, "app_p": 0.0,
		"kicks": [[0.0, float(_cfg("touchdown", "wob_roll_deg_hard" if hard else "wob_roll_deg_belly", 0.0)) * (0.6 + 0.4 * sev) * lsgn,
			float(_cfg("touchdown", "slam_pitch_deg_hard" if hard else "slam_pitch_deg_belly", 0.0)) * (0.6 + 0.4 * sev)]]}
	var pitch_t := rad_to_deg(asin(clampf(float(fwd.y), -1.0, 1.0)))
	var bank_t := rad_to_deg(asin(clampf(float(((c as Node3D).global_basis.x as Vector3).y), -1.0, 1.0)))
	var clt := _bake_pick(c, float(j.get("slide_mps", 0.0)), float(j.sink), pitch_t, bank_t, gt)
	if not clt.is_empty():   # crashbake_v66: the real-physics clip instead of the scripted skid
		_bake_start(c, c, clt, flat, bank_t, o)
		_jolt(c, float(_cfg("touchdown", "kick_hard" if hard else "kick_belly", 0.5)))
		_roll_burst(ent, c, (c as Node3D).global_position, 1.4 if hard else 0.8)
		return
	sliding.append(ent)
	_jolt(c, float(_cfg("touchdown", "kick_hard" if hard else "kick_belly", 0.5)))
	_roll_burst(ent, c, (c as Node3D).global_position, 1.4 if hard else 0.8)
	if hard and sev >= float(_cfg("touchdown", "tear_engine_sev", 0.5)):
		var sides: Array = (HullDmg.hull_row(c).get("engines", {}) as Dictionary).keys()
		sides.sort()
		if not sides.is_empty():
			HullDmg.engine_out(c, String(sides[absi(hash(String(c.name) + "tear")) % sides.size()]), game)
	log_rows.append({"ev": "skid", "craft": String(c.name), "ground": gt, "speed": snappedf(spd, 0.1), "skip_vy": snappedf(vy, 0.1)})


func _crush(c) -> void:
	if control_no_crush or game == null:
		return
	if load("res://fps/v68/e2hold/e2hold.gd").held(c): return   # E2HOLD_V68 (parkhold_v68): a craft held where it was parked did not fall: it crushes nobody (off: false)
	var inv: Transform3D = (c as Node3D).global_transform.affine_inverse()
	var box: AABB = _local_box(c)
	box = box.grow(0.3)
	if game.get("soldiers") != null and game.soldiers.get("soldiers") != null:
		for sd in game.soldiers.soldiers:
			if not is_instance_valid(sd) or not sd.alive:
				continue
			if load("res://fps/v58/crew_v58.gd").riding(sd):
				continue
			if load("res://fps/v68/e2hold/e2hold.gd").aboard(c, sd): continue   # E2HOLD_V68 (aboardcrush_v68): aboard this craft: carried by it, not crushed by it (off: false)
			if box.has_point(inv * (sd as Node3D).global_position) or box.has_point(inv * ((sd as Node3D).global_position + Vector3.UP)):
				sd.take_damage(10000.0, "torso", (sd as Node3D).global_position, -1, "crushed")
				crushed += 1
	var pp = _player_pos()
	if pp != null and load("res://fps/v68/e2hold/e2hold.gd").aboard(c, _player()): pp = null   # E2HOLD_V68 (aboardcrush_v68): the player walking inside this craft is not crushed by it (off: false)
	if pp != null and load("res://fps/v68/crushcover/crushcover.gd").spared(game, c, box, _player()): pp = null   # CRUSHCOVER_V68 (crushcover_v68): no crush through an intact hull (off: false, as before)
	if pp != null and box.has_point(inv * (pp as Vector3)) and game.get("vitals") != null:
		preload("res://fps/combat/damage.gd").player_hit(game, 10000.0, "Crushed by a falling craft", "foot", "crush")   # Step 6f-2
		crushed += 1
	var light: Array = _cfg("wreck", "light_vehicles", [])
	for v in VehDmg.all_vehicles(game):
		if VehDmg.vid(v) in light and box.has_point(inv * VehDmg._centre(v)):
			VehDmg.damage(game, v, float(_cfg("wreck", "crush_light_vehicle_dmg", 5000.0)), "heavy", {"team": "", "id": -1, "label": "Crushed"})
			crushed += 1


## The collision pieces of a craft (its parts list) or of a wreck (its CollisionShape3D children).
static func _pieces(n) -> Array:
	if n.get("parts") != null:
		return n.get("parts")
	var out: Array = []
	for ch in n.get_children():
		if ch is CollisionShape3D:
			out.append(ch)
	return out


static func _box_static(c) -> AABB:   # the same cached box, for the static helpers (deadstick)
	if (c as Object).has_meta("cr66_box"):
		return (c as Object).get_meta("cr66_box")
	var box := AABB()
	var first := true
	for part in _pieces(c):
		var cs := part as CollisionShape3D
		if cs == null or cs.shape == null:
			continue
		for p in _shape_points(cs.shape):
			var lp: Vector3 = cs.transform * p
			if first:
				box = AABB(lp, Vector3.ZERO)
				first = false
			else:
				box = box.expand(lp)
	(c as Object).set_meta("cr66_box", box)
	return box


func _local_box(c) -> AABB:   # cached on the node: its collision pieces do not change (28 Nov frame-rate hunt: it walked every point of 30 pieces, many times a tick)
	if (c as Object).has_meta("cr66_box"):
		return (c as Object).get_meta("cr66_box")
	var bx := _local_box_calc(c)
	(c as Object).set_meta("cr66_box", bx)
	return bx


func _local_box_calc(c) -> AABB:
	var box := AABB()
	var first := true
	for part in _pieces(c):
		var cs := part as CollisionShape3D
		if cs == null or cs.shape == null:
			continue
		for p in _shape_points(cs.shape):
			var lp: Vector3 = cs.transform * p
			if first:
				box = AABB(lp, Vector3.ZERO)
				first = false
			else:
				box = box.expand(lp)
	return box


static func _shape_points(sh: Shape3D) -> PackedVector3Array:
	if sh is ConvexPolygonShape3D:
		return (sh as ConvexPolygonShape3D).points
	if sh is BoxShape3D:
		var e: Vector3 = (sh as BoxShape3D).size * 0.5
		var out := PackedVector3Array()
		for x in [-1, 1]:
			for y in [-1, 1]:
				for z in [-1, 1]:
					out.append(Vector3(e.x * x, e.y * y, e.z * z))
		return out
	return PackedVector3Array()


# ---- destruction ------------------------------------------------------------------------------------------------------------------------------------------------

func on_destroyed(c, why: String, src: Dictionary) -> void:
	var at: Vector3 = VehDmg._centre(c)
	var ex: Dictionary = AirDmg.row(c).get("explosion", {"radius": 10.0, "damage": 140.0})
	var R := float(ex.get("radius", 10.0))
	var D := float(ex.get("damage", 140.0))
	var aboard := _riders(c)
	var player_was_in := _player_in(c)
	log_rows.append({"ev": "destroyed", "craft": String(c.name), "why": why, "riders": aboard.size()})
	var tp_hulldmg_destroyed := Time.get_ticks_usec()
	HullDmg.on_destroyed(c)
	if OS.get_environment("REACH_CRASHPROF") == "on": print("CRASHPROF destroyed step hulldmg_destroyed %.1f ms" % ((Time.get_ticks_usec() - tp_hulldmg_destroyed) / 1000.0))
	# everyone aboard dies: out through the door (never refused), then the fate
	var dead: Array = []
	var tp_eject := Time.get_ticks_usec()
	for e in SeatDoor.eject_all(game, c, "crash"):
		if not bool(e.player) and e.body != null and is_instance_valid(e.body) and e.body.get("alive") == true:
			dead.append(e.body)
	for b in dead:
		b.take_damage(10000.0, "torso", at, int(src.get("id", -1)), "craft_destroyed")
	if OS.get_environment("REACH_CRASHPROF") == "on": print("CRASHPROF destroyed step eject %.1f ms" % ((Time.get_ticks_usec() - tp_eject) / 1000.0))
	if player_was_in and game.get("vitals") != null and game.get("possession") != null:
		preload("res://fps/combat/damage.gd").player_hit(game, 0.0, "Craft destroyed · medical recovery · returned to hangar", "kill", "crush")   # Step 6f-2: health 0 + _player_down
	if game.get("fx") != null:
		var tp_visual := Time.get_ticks_usec()
		VehDmg._visual(game, c, at, R)
		if OS.get_environment("REACH_CRASHPROF") == "on": print("CRASHPROF destroyed step visual %.1f ms" % ((Time.get_ticks_usec() - tp_visual) / 1000.0))
	if game.get("soldiers") != null or game.get("player") != null:
		var tq_vm := Time.get_ticks_usec()
		VehDmg.mgr(game)
		if OS.get_environment("REACH_CRASHPROF") == "on": print("CRASHPROF destroyed step vehdmg_mgr %.1f ms" % ((Time.get_ticks_usec() - tq_vm) / 1000.0))
		var tp_blast := Time.get_ticks_usec()
		VehDmg._blast(game, VehDmg.mgr(game) if game.get("vitals") != null else null, c, at, R, D, src, player_was_in)
		if OS.get_environment("REACH_CRASHPROF") == "on": print("CRASHPROF destroyed step blast %.1f ms" % ((Time.get_ticks_usec() - tp_blast) / 1000.0))
	var tp_to_wreck := Time.get_ticks_usec()
	_to_wreck(c, "wreck" if bool(AirDmg.row(c).get("wreck", false)) else "burnt")
	if OS.get_environment("REACH_CRASHPROF") == "on": print("CRASHPROF destroyed step to_wreck %.1f ms" % ((Time.get_ticks_usec() - tp_to_wreck) / 1000.0))


# ---- per tick ---------------------------------------------------------------------------------------------------------------------------------------------------------

static var prof_us := 0   ## probe only: time in the manager's tick
static var prof_n := 0

func _physics_process(dt: float) -> void:
	if game == null or not is_instance_valid(game) or game.get("paused") == true:
		return
	var t0 := Time.get_ticks_usec()
	_tick_all(dt)
	prof_us += Time.get_ticks_usec() - t0
	prof_n += 1


func _tick_all(dt: float) -> void:
	_tick_nav_later()
	_tick_sliding(dt)
	_tick_baked(dt)
	_tick_wrecks(dt)
	_tick_lost(dt)
	_tick_pieces(dt)
	_tick_vwrecks(dt)
	_tick_disabled_fx(dt)


func _tick_sliding(dt: float) -> void:
	for i in range(sliding.size() - 1, -1, -1):
		var e: Dictionary = sliding[i]
		var c = e.craft
		if c == null or not is_instance_valid(c):
			sliding.remove_at(i)
			continue
		e.t = float(e.t) + dt
		if float(e.settled_t) < 0.0 and e.has("dir"):
			_tick_skid(c, e, dt)
			_crush(c)
		elif float(e.settled_t) < 0.0:
			var hv := Vector3(c.velocity.x, 0.0, c.velocity.z)
			hv = hv.move_toward(Vector3.ZERO, float(_cfg("touchdown", "slide_decel_mps2", 12.0)) * dt)
			c.velocity = Vector3(hv.x, minf(0.0, float(c.velocity.y)) - 9.8 * dt, hv.z)
			c.move_and_slide()
			_crush(c)   # fresh-check card 6: what the hull slides over is crushed too
			if c.is_on_floor() or c.get_slide_collision_count() > 0:
				c.velocity.y = 0.0
			if hv.length() < 0.5 or float(e.t) > 6.0:
				e.settled_t = float(e.t)
				c.velocity = Vector3.ZERO
		elif float(e.t) - float(e.settled_t) >= (float(_cfg("touchdown", "climb_out_s", 2.0)) if String(e.outcome) == "hard" else 0.3):
			var out := SeatDoor.eject_all(game, c, "crash")
			log_rows.append({"ev": "climbed_out", "craft": String(c.name), "n": out.size(), "outcome": String(e.outcome)})
			sliding.remove_at(i)
			_to_wreck(c, "crashed" if String(e.outcome) == "grounded" or not bool(AirDmg.row(c).get("wreck", false)) else "wreck")


## Skips and the skid (scripted motion moved by rays: no shape queries, no physics bodies).
func _tick_skid(c, e: Dictionary, dt: float) -> void:
	var dir: Vector3 = e.dir
	var spd: float = float(e.spd)
	var vy: float = float(e.vy)
	var airborne: bool = vy > 0.0 or not bool(e.get("floor", true))
	vy -= 9.8 * dt
	var sand: bool = String(e.ground) == "sand"
	if not airborne:
		var decel := float(_cfg("touchdown", "slide_decel_sand_mps2" if sand else "slide_decel_hard_mps2", 10.0)) / maxf(0.1, skid_scale(c, "slide_x"))
		spd = maxf(0.0, spd - decel * dt)
	if e.has("loop") and absf(float(e.loop)) > 0.0:   # the ground loop: the hull swings sideways as it slows; the way it travels follows part of it
		var want := deg_to_rad(float(e.loop)) * pow(clampf(1.0 - spd / float(e.spd0), 0.0, 1.0), 0.8)
		var dy := want - float(e.loop_app)
		_turn_lift(c, Vector3.UP, dy)
		dir = dir.rotated(Vector3.UP, dy * float(_cfg("touchdown", "loop_travel_k", 0.3)))
		e.loop_app = want
	else:
		var yaw_d := deg_to_rad(float(_cfg("touchdown", "slide_yaw_dps", 6.0))) * (1.0 if (absi(hash(String(c.name))) % 2) == 0 else -1.0) * clampf(spd / 40.0, 0.0, 1.0)
		_turn_lift(c, Vector3.UP, yaw_d * dt)
		dir = dir.rotated(Vector3.UP, yaw_d * dt)
	_skid_kicks(c, e)
	if sand and float(e.dig) < float(_cfg("touchdown", "sand_dig_deg", 6.0)) and spd > 2.0:
		var step := minf(float(_cfg("touchdown", "sand_dig_deg", 6.0)) - float(e.dig), 12.0 * dt)
		_turn_lift(c, Vector3.RIGHT, -deg_to_rad(step))
		e.dig = float(e.dig) + step
	c.velocity = dir * spd + Vector3.UP * vy
	var n3 := c as Node3D
	var before: Vector3 = n3.global_position
	# moved by script with rays only (28 Nov frame-rate hunt: the craft's own move_and_slide against the desert height map cost 22 ms a tick)
	var space: PhysicsDirectSpaceState3D = n3.get_world_3d().direct_space_state
	var bx := _local_box(n3)
	var mid: Vector3 = n3.global_transform * bx.get_center()
	if spd > 0.1:   # a wall ahead: one ray at mid height
		var reach := spd * dt + 0.5 * bx.size.z
		var hq := PhysicsRayQueryParameters3D.create(mid, mid + dir * reach, 1, [n3.get_rid()])
		var wh: Dictionary = space.intersect_ray(hq)
		if not wh.is_empty() and (wh.normal as Vector3).y < 0.5:
			var n: Vector3 = wh.normal
			if spd > float(_cfg("touchdown", "wall_fatal_mps", 25.0)) and (-dir).dot(n) > 0.5:
				sliding.erase(e)
				AirDmg.st(c).state = "disabled"   # back through the one destroy path
				var gl := Vector3(dir.x, 0.0, dir.z).bounce(Vector3(n.x, 0.0, n.z).normalized())
				c.set_meta("cr66_impact", {"dir": gl.normalized() if gl.length_squared() > 0.0001 else -dir, "spd": spd * 0.4, "sink": 6.0})
				AirDmg.destroy(game, c, "skid_into_wall", {"label": "Crash"})
				return
			spd = 0.0   # a slow bump stops it against the wall
	n3.global_position += (dir * spd + Vector3.UP * vy) * dt
	var gap := _ground_gap_box(n3)
	var on_floor := false
	if gap != INF and gap <= 0.05:
		on_floor = true
		if gap < 0.0:
			n3.global_position.y -= gap
		if vy < 0.0:
			if not sand and int(e.skips) < int(round(float(_cfg("touchdown", "skips_max", 2)) * skid_scale(c, "skips_max_x"))) and absf(vy) > float(_cfg("touchdown", "skip_min_mps", 3.0)):
				vy = absf(vy) * float(_cfg("touchdown", "skip_k2", 0.3)) * skid_scale(c, "skip_x")
				spd *= pow(float(_cfg("touchdown", "skip_keep", 0.85)), 1.0 / maxf(0.1, skid_scale(c, "slide_x")))   # a light craft skips off losing less, a heavy one digs in
				e.skips = int(e.skips) + 1
				if e.has("kicks"):   # each skip lands with its own slam and rock (smaller each time) and a jolt
					var k0: Array = (e.kicks as Array)[0]
					(e.kicks as Array).append([float(e.t), float(k0[1]) * -0.7 * pow(0.7, int(e.skips) - 1), float(k0[2]) * 0.6 * pow(0.7, int(e.skips) - 1)])
					_jolt(c, 0.6)
					_roll_burst(e, c, n3.global_position, 1.0)
				log_rows.append({"ev": "skip", "craft": String(c.name), "n": int(e.skips)})
			else:
				vy = 0.0
	elif gap != INF and gap < 0.3 and vy <= 0.0:   # within a hand of the ground and not rising: it is still sliding on it
		on_floor = true
		n3.global_position.y -= gap
		vy = 0.0
	if OS.get_environment("CRASH_SKIDDUMP") == "1" and int(float(e.t) * 60.0) % 30 == 0:
		print("  skid t %.2f pos %s spd %.1f vy %.1f gap %.2f floor %s" % [float(e.t), str(n3.global_position.snapped(Vector3.ONE * 0.1)), spd, vy, gap, str(on_floor)])
	e.floor = on_floor
	e.spd = spd
	e.vy = vy
	e.dir = dir
	_skid_fx(c, e, dt, sand)
	if spd < 0.5 and vy <= 0.0 and on_floor:
		e.settled_t = float(e.t)
		c.velocity = Vector3.ZERO
		log_rows.append({"ev": "stopped", "craft": String(c.name), "t": snappedf(float(e.t), 0.01), "skips": int(e.skips), "slid_m": snappedf(float(e.get("slid", 0.0)), 0.1)})
	e.slid = float(e.get("slid", 0.0)) + before.distance_to((c as Node3D).global_position)


## Costa 22:08Z: "large heavy vehicles skip shorter distances, light ones may skip further" (sand too). The craft class's skid row:
## skip_x (bounce), slide_x (how far it slides and tumbles: friction divides by it), skips_max. Medium is 1.
static var control_no_size := false   ## gauge control only: every class skids as medium (the MOMENTUM-SIZE red control)

func skid_scale(c, key: String) -> float:
	if control_no_size or c == null:
		return 1.0
	var id := String(c.get("actor_id")) if c.get("actor_id") != null else String(c.name).to_lower()
	return float((L.class_row(id).get("skid", {}) as Dictionary).get(key, 1.0))


## The touchdown and skip kicks: each one a nose slam (fast down, slower back) and a decaying side-to-side rock, summed, applied as the change since last tick.
func _skid_kicks(c, e: Dictionary) -> void:
	if not e.has("kicks"):
		return
	var hz := float(_cfg("touchdown", "wob_hz", 1.3))
	var tau := maxf(0.05, float(_cfg("touchdown", "wob_tau_s", 1.0)))
	var tau_s := maxf(0.05, float(_cfg("touchdown", "slam_tau_s", 0.35)))
	var r := 0.0
	var p := 0.0
	for k in e.kicks:
		var tw := float(e.t) - float(k[0])
		if tw < 0.0:
			continue
		r += float(k[1]) * exp(-tw / tau) * sin(TAU * hz * tw)
		p += float(k[2]) * (tw / 0.08 if tw < 0.08 else exp(-(tw - 0.08) / tau_s))
	if bool(e.get("rollover", false)) and float(e.spd) < float(_cfg("touchdown", "rollover_at", 0.6)) * float(e.spd0):   # Costa 22:08Z (3C): the worst hard crashes trip and roll onto their side
		if float(e.ro_p) == 0.0:
			log_rows.append({"ev": "rollover", "craft": String(c.name)})
			_jolt(c, 1.0)
			_roll_burst(e, c, (c as Node3D).global_position, 1.2)
			var sides2: Array = (HullDmg.hull_row(c).get("engines", {}) as Dictionary).keys()
			sides2.sort()
			for sd2 in sides2:   # the low side's engine and wing go first (the wing break-off art is Astra VDMG-02A; until then the engine)
				HullDmg.engine_out(c, String(sd2), game)
				break
		e.ro_p = minf(1.0, float(e.ro_p) + get_physics_process_delta_time() / maxf(0.1, float(_cfg("touchdown", "rollover_s", 0.9))))
		var pp := float(e.ro_p)
		var want_r := float(_cfg("touchdown", "rollover_deg", 90.0)) * pp * pp * (3.0 - 2.0 * pp) * (signf(float(e.loop)) if float(e.loop) != 0.0 else 1.0)
		r += want_r
	_turn_lift(c, Vector3.BACK, deg_to_rad(r - float(e.app_r)))
	_turn_lift(c, Vector3.RIGHT, -deg_to_rad(p - float(e.app_p)))
	e.app_r = r
	e.app_p = p


## A scripted turn of a crashed hull about its own axis: the craft's safe turn refuses any pose that touches the ground, so a hull rolling onto its side
## (or slamming its nose) is turned outright and lifted clear by however far its lowest collision point went below the ground.
func _turn_lift(c, axis_local: Vector3, angle: float) -> void:
	if absf(angle) < 0.000001 or not is_finite(angle):
		return
	var n3 := c as Node3D
	n3.global_basis = (n3.global_basis * Basis(axis_local, angle)).orthonormalized()
	var gap := _ground_gap(n3)
	if gap != INF and gap < 0.0:
		n3.global_position.y -= gap


func _skid_fx(c, e: Dictionary, dt: float, sand: bool) -> void:
	if game.get("fx") == null or float(e.spd) < 3.0:
		return
	e.fx_t = float(e.fx_t) - dt
	if float(e.fx_t) > 0.0:
		return
	e.fx_t = 0.05
	var back: Vector3 = (c as Node3D).global_position - (e.dir as Vector3) * 3.0
	var k := int(e.t * 60.0)
	if sand:   # a sand spray thrown up and forward of the plough
		game.fx.stamp("smoke", back + Vector3.UP * 1.0, 3.5, 2.2, Color(0.78, 0.64, 0.44, 0.65), (e.dir as Vector3) * 4.0 + Vector3.UP * 5.0, 1.8, float(k))
	else:   # sparks and grey dust from the screech
		game.fx.stamp("pd_muzzle", back, 0.9, 0.25, Color(1.0, 0.75, 0.35, 0.95), Vector3.UP * 2.0 - (e.dir as Vector3) * 3.0, 0.3, float(k))
		game.fx.stamp("smoke", back, 2.0, 1.6, Color(0.55, 0.52, 0.48, 0.45), Vector3.UP * 2.0, 1.5, float(k))


## Ground type under a point: "sand" or "hard". The desert map's surface splat (sand vs packed, rock, strata, glass, rubble) where it exists, else hard (a deck).
static var _splat0: Image = null
static var _splat_tried := false

static var force_ground := ""   ## gauge controls only: "hard" or "sand" for every point

static func ground_type(p: Vector3) -> String:
	if force_ground != "":
		return force_ground
	if not _splat_tried:
		_splat_tried = true
		if ResourceLoader.exists("res://sim/v66/desert/loader.gd"):
			var DL = load("res://sim/v66/desert/loader.gd")
			if DL.has_method("image"):
				_splat0 = DL.image("splat0_4m.png")
				var _s1 = DL.image("splat1_4m.png")
				if _s1 != null:
					_splat0.set_meta("s1", _s1)
	if _splat0 == null:
		return "hard"
	var half := 6000.0
	var stepm := 4.0
	if absf(p.x) > half or absf(p.z) > half:
		return "sand"
	var px := clampi(int(round((p.x + half) / stepm)), 0, _splat0.get_width() - 1)
	var pz := clampi(int(round((p.z + half) / stepm)), 0, _splat0.get_height() - 1)
	var a: Color = _splat0.get_pixel(px, pz)
	var s1: Image = _splat0.get_meta("s1") if _splat0.has_meta("s1") else null
	var b: Color = s1.get_pixel(px, pz) if s1 != null else Color(0, 0, 0)
	var hard := maxf(maxf(a.g, a.b), maxf(maxf(b.r, b.g), b.b))
	return "sand" if a.r >= hard else "hard"


## The craft becomes a wreck object where it lies; the craft node hides and waits for its pad replacement.
func _to_wreck(c, kind: String) -> void:
	load("res://fps/v67/vehnet/vehnet.gd").craft_out(c)   # after the crash exit, before hiding or pooling
	if not L.flag("wreck_v66"):
		_hide_craft(c)
		lost.append({"craft": c, "t": 0.0})
		return
	var v0: Vector3 = c.velocity
	var w := StaticBody3D.new()
	w.name = "WreckV66_%s_%d" % [String(c.name), _seq]
	_seq += 1
	w.collision_layer = 1
	w.collision_mask = 0
	game.add_child(w)
	w.global_transform = (c as Node3D).global_transform
	for part in c.get("parts"):
		var cs := part as CollisionShape3D
		if cs == null or cs.shape == null:
			continue
		var n := CollisionShape3D.new()
		n.shape = cs.shape
		n.transform = cs.transform
		w.add_child(n)
	var mpath := String(c.tuning.get("model", "res://fps/assets/models/dropship.glb"))
	var mdl: Node3D = null
	var tw0 := Time.get_ticks_usec()   # measurement (REACH_CRASHPROF=on): the wreck's steps
	mdl = load("res://fps/v67/firstshot/firstshot.gd").spare_for(mpath, null)   # crash lane 12 Dec: take the warm spare FIRST (it used to instantiate a fresh copy, then free it when a spare existed: ~4 ms wasted)
	if mdl == null and ResourceLoader.exists(mpath):
		var ps = load(mpath)
		if ps is PackedScene:
			mdl = (ps as PackedScene).instantiate()
	var tw1 := Time.get_ticks_usec()
	var tw2 := tw1
	var tw3 := tw1
	if mdl != null:
		var sd: float = float(c.get("sit_drop")) if c.get("sit_drop") != null else 0.0
		mdl.position.y -= sd
		w.add_child(mdl)
		tw2 = Time.get_ticks_usec()
		HullDmg.apply_to_model(c, mdl)   # V66 CRASH (hulldmg_v66): the wreck keeps the craft's crumpled areas and missing engines
		tw3 = Time.get_ticks_usec()
		_soot(w, float(_cfg("wreck", "darken_" + kind, 0.55)))   # Costa 27 Nov: sooted, not black
	if OS.get_environment("REACH_CRASHPROF") == "on":
		print("CRASHPROF wreck %s: load+instantiate %.1f, add_child %.1f, apply_to_model %.1f, soot %.1f ms" % [mpath.get_file(), (tw1 - tw0) / 1000.0, (tw2 - tw1) / 1000.0, (tw3 - tw2) / 1000.0, (Time.get_ticks_usec() - tw3) / 1000.0])
	var life := float(_cfg("wreck", "wreck_s", 600.0))
	if kind == "crashed":
		life = float(_cfg("wreck", "crashed_s", 60.0))
	elif kind == "burnt":
		life = float(_cfg("wreck", "burnt_s", 15.0))
	var box := _local_box(c)
	var e := {"node": w, "craft_id": String(c.name), "kind": kind, "age": 0.0, "life": life, "sinking": false, "sink_t": 0.0, "wait_t": 0.0, "falling": false, "fall_v": 0.0,
		"h": maxf(1.0, box.size.y + 1.0), "nav_id": "", "fire_t": 0.0, "smoke_t": 0.0, "n": 0, "base_y": w.global_position.y, "half": 0.5 * Vector2(box.size.x, box.size.z).length(),
		"centre": w.global_transform * box.get_center()}
	wrecks.append(e)
	var tq_gapbox := Time.get_ticks_usec()
	var drop := _ground_gap_box(w)   # the same box test the skid rests on (a rolled-over hull is not "in the air")
	if OS.get_environment("REACH_CRASHPROF") == "on": print("CRASHPROF wreck step gapbox %.1f ms" % ((Time.get_ticks_usec() - tq_gapbox) / 1000.0))
	if drop == INF:   # no ground under it (space): the hull does not stay; only the blast was seen
		log_rows.append({"ev": "no_ground", "craft": String(c.name), "kind": kind})
		wrecks.pop_back()
		w.queue_free()
		_hide_craft(c)
		lost.append({"craft": c, "t": 0.0})
		return
	var tq_roll := Time.get_ticks_usec()
	if _roll_start(e, c, w, v0):   # Costa 27 Nov 21:49Z: it keeps its speed (tumble, cartwheel or slide); nav cut and cover once it stops
		pass
	elif drop > 1.5:   # destroyed in the air: the hull falls (it is never left hanging in the sky); nav cut and crush when it lands
		e.falling = true
		e.fall_v = maxf(0.0, -float(c.velocity.y))
	else:
		_nav_later.append([e, w, 2])   # crash lane 12 Dec: the nav cut waits two ticks (it was ~4.5 ms in the same frame as the hull build and the blast)
	if OS.get_environment("REACH_CRASHPROF") == "on": print("CRASHPROF wreck step roll_or_nav %.1f ms" % ((Time.get_ticks_usec() - tq_roll) / 1000.0))
	log_rows.append({"ev": "wreck", "craft": String(c.name), "kind": kind, "life": life, "pieces": w.get_child_count()})
	var tq_cap := Time.get_ticks_usec()
	_cap()
	if OS.get_environment("REACH_CRASHPROF") == "on": print("CRASHPROF wreck step cap %.1f ms" % ((Time.get_ticks_usec() - tq_cap) / 1000.0))
	var tq_hide := Time.get_ticks_usec()
	_hide_craft(c)
	if OS.get_environment("REACH_CRASHPROF") == "on": print("CRASHPROF wreck step hide %.1f ms" % ((Time.get_ticks_usec() - tq_hide) / 1000.0))
	lost.append({"craft": c, "t": 0.0})


## A recovery (controller.safe_reset): the craft leaves the pad timer and the slide, and is visible and solid again. Its wreck, if any, stays.
func forget(c) -> void:
	HullDmg.reset(c)
	for i in range(lost.size() - 1, -1, -1):
		if lost[i].craft == c:
			lost.remove_at(i)
	for i in range(sliding.size() - 1, -1, -1):
		if sliding[i].craft == c:
			sliding.remove_at(i)
	if c.has_meta("cr66_layers"):
		var lay: Array = c.get_meta("cr66_layers")
		c.collision_layer = int(lay[0])
		c.collision_mask = int(lay[1])
		c.remove_meta("cr66_layers")
	if c.has_meta("cr66_board"):
		var bd: Array = c.get_meta("cr66_board")
		c.board_anchor = bd[0]
		c.exit_candidates = bd[1]
		c.remove_meta("cr66_board")
	c.visible = true
	c.inspection_frozen = false


## Fading: every mesh of the wreck gets its own alpha-blended copy of its materials (once), then the alpha follows the fade.
func _fade_prep(n: Node) -> void:
	for mi in n.find_children("*", "MeshInstance3D", true, false):
		var m := mi as MeshInstance3D
		if m.mesh == null:
			continue
		for i in m.mesh.get_surface_count():
			var src: Material = m.get_surface_override_material(i)
			if src == null:
				src = m.mesh.surface_get_material(i)
			if not (src is BaseMaterial3D):
				continue
			var dup := (src as BaseMaterial3D).duplicate() as BaseMaterial3D
			dup.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			m.set_surface_override_material(i, dup)
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


func _fade_set(n: Node, a: float) -> void:
	for mi in n.find_children("*", "MeshInstance3D", true, false):
		var m := mi as MeshInstance3D
		if m.mesh == null:
			continue
		for i in m.mesh.get_surface_count():
			var mat := m.get_surface_override_material(i) as BaseMaterial3D
			if mat != null and mat.transparency == BaseMaterial3D.TRANSPARENCY_ALPHA:
				mat.albedo_color.a = a


## Ground-vehicle wrecks (VEHDMG's _make_wreck) fade away too (Costa 27 Nov): after wreck_s the vehicle fades and is hidden until a repair brings it back.
var vwrecks: Array = []   ## [{v, age, fade_t}]

func vehicle_wreck(v) -> void:
	for e in vwrecks:
		if e.v == v:
			return
	vwrecks.append({"v": v, "age": 0.0, "fade_t": 0.0})


func _tick_vwrecks(dt: float) -> void:
	var pp = _player_pos()
	var near := float(_cfg("wreck", "near_m", 30.0))
	for i in range(vwrecks.size() - 1, -1, -1):
		var e: Dictionary = vwrecks[i]
		var v = e.v
		if v == null or not is_instance_valid(v) or not VehDmg.wrecked(v):
			vwrecks.remove_at(i)
			continue
		e.age = float(e.age) + dt
		if control_no_timer or float(e.age) < float(_cfg("wreck", "wreck_s", 600.0)):
			continue
		if float(e.fade_t) == 0.0 and pp != null and (v as Node3D).global_position.distance_to(pp) <= near and float(e.age) < float(_cfg("wreck", "wreck_s", 600.0)) + float(_cfg("wreck", "wait_max_s", 120.0)):
			continue
		if float(e.fade_t) == 0.0:
			_fade_prep(v)
		e.fade_t = float(e.fade_t) + dt
		var f := clampf(float(e.fade_t) / maxf(0.1, float(_cfg("wreck", "sink_s", 8.0))), 0.0, 1.0)
		_fade_set(v, 1.0 - f)
		if f >= 1.0:
			v.set_meta("cr66_vhid", [int(v.collision_layer), int(v.collision_mask)])
			v.visible = false
			v.collision_layer = 0
			v.collision_mask = 0
			log_rows.append({"ev": "vehicle_faded", "vehicle": String(v.name)})
			vwrecks.remove_at(i)


## Height of a wreck's lowest point above the world below its middle (INF: nothing within 3 km).
## The ground gap from the 8 corners of the cached collision box: no shape queries (a craft's 30 pieces against the desert height map cost 22 ms a tick,
## desert lane 28 Nov). Rays only, plus the desert's own terrain height where there is no collider.
func _ground_gap_box(w: Node3D) -> float:
	var bx := _local_box(w)
	var xf: Transform3D = w.global_transform
	var low := INF
	for i in 8:
		low = minf(low, (xf * bx.get_endpoint(i)).y)
	var mid: Vector3 = xf * bx.get_center()
	var space: PhysicsDirectSpaceState3D = w.get_world_3d().direct_space_state
	var from := Vector3(mid.x, maxf(low + 0.5, mid.y + 0.5), mid.z)
	var q := PhysicsRayQueryParameters3D.create(from, from + Vector3.DOWN * 3000.0, 1, [w.get_rid()])
	var h: Dictionary = space.intersect_ray(q)
	if h.is_empty():
		if game != null and game.get("desert_v66") == true:
			return low - float(load("res://sim/v66/desert/terrain.gd").height_at(mid.x, mid.z))
		return INF
	return low - float(h.position.y)


func _ground_gap(w: Node3D, from_above := 0.0) -> float:
	var low := INF
	var xf: Transform3D = w.global_transform
	for part in _pieces(w):
		var cs := part as CollisionShape3D
		if cs == null or cs.shape == null:
			continue
		for p in _shape_points(cs.shape):
			low = minf(low, (xf * (cs.transform * p)).y)
	if low == INF:
		low = w.global_position.y
	var mid: Vector3 = xf * _local_box(w).get_center()
	var space: PhysicsDirectSpaceState3D = w.get_world_3d().direct_space_state
	var from := Vector3(mid.x, maxf(low + 0.5, mid.y + 0.5) + from_above, mid.z)   # from the centre too: a hull going over can dip a corner below the ground in one tick (a ray starting inside the ground never hits it)
	var q := PhysicsRayQueryParameters3D.create(from, from + Vector3.DOWN * 3000.0, 1, [w.get_rid()])
	var h: Dictionary = space.intersect_ray(q)
	if h.is_empty():
		if game != null and game.get("desert_v66") == true:   # the desert's ground collision only exists near the player: away from it the terrain's own height is the ground
			return low - float(load("res://sim/v66/desert/terrain.gd").height_at(mid.x, mid.z))
		return INF
	return low - float(h.position.y)


## The approved model's own colours scaled by k (sooted, not black); the first time only.
func _soot(n: Node, k: float) -> void:
	var cache := {}
	for mi in n.find_children("*", "MeshInstance3D", true, false):
		var m := mi as MeshInstance3D
		if m.mesh == null:
			continue
		for i in m.mesh.get_surface_count():
			var src: Material = m.get_surface_override_material(i)
			if src == null:
				src = m.mesh.surface_get_material(i)
			if not (src is BaseMaterial3D):
				continue
			var key := src.get_instance_id()
			var dup: BaseMaterial3D = cache.get(key)
			if dup == null:
				dup = (src as BaseMaterial3D).duplicate() as BaseMaterial3D
				dup.albedo_color = Color(dup.albedo_color.r * k, dup.albedo_color.g * k * 0.97, dup.albedo_color.b * k * 0.93, dup.albedo_color.a)
				dup.roughness = minf(1.0, dup.roughness + 0.25)
				if dup.emission_enabled:
					dup.emission_energy_multiplier *= k
				cache[key] = dup
			m.set_surface_override_material(i, dup)


func _hide_craft(c) -> void:
	c.set_meta("cr66_board", [c.board_anchor, (c.exit_candidates as Array).duplicate()])   # nobody boards the hidden craft beside its wreck (VEHDMG's _make_wreck does the same)
	c.board_anchor = Vector3(0, -500, 0)
	c.exit_candidates = []
	c.set_meta("cr66_layers", [int(c.collision_layer), int(c.collision_mask)])
	c.occupied = false
	c.velocity = Vector3.ZERO
	c.visible = false
	c.collision_layer = 0
	c.collision_mask = 0
	c.inspection_frozen = true


func _cap() -> void:
	var cap := int(_cfg("wreck", "cap", 8))
	var live: Array = []
	for e in wrecks:
		if not bool(e.sinking):
			live.append(e)
	if live.size() <= cap:
		return
	live.sort_custom(func(a, b): return float(a.age) > float(b.age))
	var pp = _player_pos()
	var near := float(_cfg("wreck", "near_m", 30.0))
	var over := live.size() - cap
	for e in live:
		if over <= 0:
			break
		if pp != null and (e.centre as Vector3).distance_to(pp) <= near:
			continue
		e.life = float(e.age)
		e.capped = true
		over -= 1


func _tick_wrecks(dt: float) -> void:
	var pp = _player_pos()
	var near := float(_cfg("wreck", "near_m", 30.0))
	for i in range(wrecks.size() - 1, -1, -1):
		var e: Dictionary = wrecks[i]
		var w = e.node
		if w == null or not is_instance_valid(w):
			wrecks.remove_at(i)
			continue
		if bool(e.get("baked", false)):
			continue
		if bool(e.get("roll", false)):
			_tick_roll(e, w, dt)
			continue
		if bool(e.falling):
			e.fall_v = float(e.fall_v) + 9.8 * dt
			var gap := _ground_gap_box(w)
			var dy := float(e.fall_v) * dt
			if gap == INF or gap > dy:
				(w as Node3D).global_position.y -= dy
				e.centre = (e.centre as Vector3) - Vector3(0, dy, 0)
			else:
				(w as Node3D).global_position.y -= maxf(0.0, gap)
				e.centre = (w as Node3D).global_transform * _local_box(w).get_center()
				e.base_y = (w as Node3D).global_position.y
				e.falling = false
				_crush(w)
				_nav_add(e, w)
				log_rows.append({"ev": "hull_landed", "craft": String(e.craft_id), "v": snappedf(float(e.fall_v), 0.1)})
			continue
		load("res://fps/v68/wreckrest/wreckrest.gd").tick(self, e, dt)   # V68 WRECKREST (wreckrest_v68): a hull at rest sinks off its parking pads onto its real hull (off: nothing)
		e.age = float(e.age) + dt
		_wreck_fx(e, dt)
		if control_no_timer:
			continue
		if not bool(e.sinking) and float(e.age) >= float(e.life):
			var close: bool = pp != null and (e.centre as Vector3).distance_to(pp) <= near
			if close and float(e.wait_t) < float(_cfg("wreck", "wait_max_s", 120.0)):
				e.wait_t = float(e.wait_t) + dt
			else:
				e.sinking = true
				log_rows.append({"ev": "sink_start", "craft": String(e.craft_id), "kind": String(e.kind), "age": snappedf(float(e.age), 0.1), "waited": snappedf(float(e.wait_t), 0.1)})
		if bool(e.sinking):   # Costa 27 Nov: wrecks fade away and despawn (no sinking)
			if float(e.sink_t) == 0.0:
				_fade_prep(w)
			e.sink_t = float(e.sink_t) + dt
			var f := clampf(float(e.sink_t) / maxf(0.1, float(_cfg("wreck", "sink_s", 8.0))), 0.0, 1.0)
			_fade_set(w, 1.0 - f)
			if f >= 1.0:
				_nav_remove(e)
				log_rows.append({"ev": "sunk", "craft": String(e.craft_id), "kind": String(e.kind), "age": snappedf(float(e.age), 0.1)})
				w.queue_free()
				wrecks.remove_at(i)


## Detached engines: rigid pieces that tumble and settle; at most pieces_cap alive (the oldest goes); each sinks with its craft's wreck or after wreck_s.
var pieces: Array = []   ## [{body, craft_id, age}]

func add_piece(body: Node, c, vel := Vector3.ZERO, spin := Vector3.ZERO) -> void:
	pieces.append({"body": body, "craft_id": String(c.name), "age": 0.0, "vel": vel, "spin": spin, "settled": false})
	log_rows.append({"ev": "engine_off", "craft": String(c.name), "piece": String(body.name)})
	var cap := int(L.sub("hull", "pieces_cap", 6))
	while pieces.size() > cap:
		var old: Dictionary = pieces.pop_front()
		if is_instance_valid(old.body):
			old.body.queue_free()


func _tick_pieces(dt: float) -> void:
	for i in range(pieces.size() - 1, -1, -1):
		var e: Dictionary = pieces[i]
		if not is_instance_valid(e.body):
			pieces.remove_at(i)
			continue
		e.age = float(e.age) + dt
		if not bool(e.get("settled", true)):   # a scripted fall: gravity, a tumble, then it lies where it hits (no physics body)
			var b: Node3D = e.body
			var vel: Vector3 = e.vel
			vel.y -= 9.8 * dt
			var nxt: Vector3 = b.global_position + vel * dt
			var space: PhysicsDirectSpaceState3D = b.get_world_3d().direct_space_state
			var q := PhysicsRayQueryParameters3D.create(b.global_position + Vector3.UP * 0.5, nxt + Vector3.DOWN * 0.5, 1, [b.get_rid()] if b is CollisionObject3D else [])
			var h: Dictionary = space.intersect_ray(q)
			if not h.is_empty() and vel.y < 0.0:
				b.global_position = (h.position as Vector3) + Vector3.UP * float(e.get("rest_h", 0.8))
				e.settled = true
				if b is CollisionObject3D:
					(b as CollisionObject3D).collision_layer = 1   # now it is cover
				log_rows.append({"ev": "piece_landed", "piece": String(b.name), "v": snappedf(vel.length(), 0.1)})
			else:
				b.global_position = nxt
				var sp: Vector3 = e.spin
				if sp.length() > 0.001:
					b.global_basis = (Basis(sp.normalized(), sp.length() * dt) * b.global_basis).orthonormalized()
				e.vel = vel
		if float(e.age) > float(_cfg("wreck", "wreck_s", 600.0)) + float(_cfg("wreck", "sink_s", 20.0)) and not control_no_timer:
			e.body.queue_free()
			pieces.remove_at(i)


func _tick_lost(dt: float) -> void:
	for i in range(lost.size() - 1, -1, -1):
		var e: Dictionary = lost[i]
		var c = e.craft
		if c == null or not is_instance_valid(c):
			lost.remove_at(i)
			continue
		e.t = float(e.t) + dt
		if float(e.t) < float(_cfg("wreck", "respawn_s", 90.0)):
			continue
		if _respawn(c):
			log_rows.append({"ev": "respawn", "craft": String(c.name), "t": snappedf(float(e.t), 0.1)})
			lost.remove_at(i)
		else:
			e.t = float(_cfg("wreck", "respawn_s", 90.0)) - 5.0   # the pad is blocked: try again in 5 s


func _respawn(c) -> bool:
	var pose: Transform3D = c.spawn_pose
	if not c.pose_clear(pose, 1 | 2 | 4):
		return false
	var lay: Array = c.get_meta("cr66_layers", [4, 1 | 4 | 512])
	c.collision_layer = int(lay[0])
	c.collision_mask = int(lay[1])
	c.transform = pose
	if c.has_method("support_count") and not control_no_settle:   # Costa's laptop playtest 27 Nov: a pad pose a little high (the gear rays short of the sand) left the replacement "parked" but never boardable ("stop / land first"); settle it onto its gear, up to 1.5 m
		var dn := 0
		while int(c.support_count()) < 4 and dn < 30:
			var lower: Transform3D = c.transform
			lower.origin.y -= 0.05
			if not c.pose_clear(lower, 1 | 2):
				break
			c.transform = lower
			dn += 1
		if dn > 0:
			log_rows.append({"ev": "respawn_settled", "craft": String(c.name), "down_m": snappedf(0.05 * dn, 0.01), "supports": int(c.support_count())})
	c.reset_physics_interpolation()
	if c.has_meta("cr66_board"):
		var bd: Array = c.get_meta("cr66_board")
		c.board_anchor = bd[0]
		c.exit_candidates = bd[1]
		c.remove_meta("cr66_board")
	c.visible = true
	c.inspection_frozen = false
	HullDmg.reset(c)
	AirDmg.repair(c)
	c.stop()
	c.landed = true
	c.flight_state = "parked"
	c.flight_message = "PARKED · E exit · Space take off"
	c.boost_charge = 1.0
	c.boost_ready = true
	return true


# ---- nav (wrecknav_v66): the desert map's add_obstacle / remove_obstacle (Experiments\x_desertmap_2026-11-26, desnav_v66) ---------------------------------------

func _nav():
	if game == null:
		return null
	for k in ["soldiers", "director"]:
		var d = game.get(k)
		if d != null and is_instance_valid(d) and d.get("nav") != null:
			var n = d.get("nav")
			if n != null and n.has_method("add_obstacle"):
				return n
	var t = game.get_meta("cr66_nav") if game.has_meta("cr66_nav") else null   # gauges hand a nav here (the desert API's shape)
	if t != null and t.has_method("add_obstacle"):
		return t
	return null


func footprint(c) -> PackedVector2Array:
	var pts: Array = []
	var xf: Transform3D = (c as Node3D).global_transform
	for part in _pieces(c):
		var cs := part as CollisionShape3D
		if cs == null or cs.shape == null:
			continue
		for p in _shape_points(cs.shape):
			var g: Vector3 = xf * (cs.transform * p)
			pts.append(Vector2(g.x, g.z))
	var hull := Geometry2D.convex_hull(PackedVector2Array(pts))
	if hull.size() > 1 and hull[0] == hull[hull.size() - 1]:
		hull.remove_at(hull.size() - 1)
	return hull


## The delayed nav cuts (crash lane 12 Dec): one per tick at most, only for a wreck that is still there and still has no cut.
func _tick_nav_later() -> void:
	if _nav_later.is_empty():
		return
	for qn in _nav_later:
		qn[2] = int(qn[2]) - 1
	if int(_nav_later[0][2]) > 0:
		return
	var q: Array = _nav_later.pop_front()
	var e: Dictionary = q[0]
	if is_instance_valid(q[1]) and not (q[1] as Node).is_queued_for_deletion() and String(e.nav_id) == "" and not bool(e.falling) and not bool(e.sinking):
		_nav_add(e, q[1])


func _nav_add(e: Dictionary, c) -> void:
	if not L.flag("wrecknav_v66") or control_no_nav:
		return
	var n = _nav()
	if n == null:
		nav_missing += 1
		return
	var id := String((e.node as Node).name)
	n.add_obstacle(id, footprint(c), float(_cfg("wreck", "nav_margin_m", 1.0)))
	e.nav_id = id
	nav_cuts += 1


func _nav_remove(e: Dictionary) -> void:
	if String(e.nav_id) == "":
		return
	var n = _nav()
	if n != null and n.has_method("remove_obstacle"):
		n.remove_obstacle(String(e.nav_id))
	e.nav_id = ""


# ---- fire and smoke (crashfx_v66): the vehicle damage stamps (fps/systems/effects.gd stamp), a stand-in until DFX-01 vehicles (Phase 2) ---------------------------

func _tick_disabled_fx(dt: float) -> void:
	if not L.flag("crashfx_v66") or game.get("fx") == null:
		return
	var crafts = game.get("aircraft")
	if crafts == null:
		return
	for c in crafts:
		if not AirDmg.disabled(c):
			continue
		var k: int = int(c.get_instance_id())
		var t: Dictionary = disabled_fx.get(k, {"s": 0.0, "f": 0.0, "n": 0})
		t.s = float(t.s) - dt
		t.f = float(t.f) - dt
		var at: Vector3 = VehDmg._centre(c)
		var half: float = VehDmg._half(c)
		if float(t.s) <= 0.0:
			t.s = float(_cfg("fx", "smoke_every_s", 0.14))
			if not load("res://fps/v68/vehsmoke/vehsmoke.gd").puff(game, k, at, half, 1, float(t.s), (c as RigidBody3D).linear_velocity if c is RigidBody3D else Vector3.ZERO, c):   # V68 VEHSMOKE (vehsmoke_v68) + VEHSMOKE MORE (vehsmoke_more_v68: at the engine sockets; off: not read)
				game.fx.stamp("smoke", at, 0.5 * half, 3.0, Color(0.5, 0.48, 0.46, 0.4), Vector3(0, 2.0, 0), 2.4, float(int(t.n)))
		if float(t.f) <= 0.0:
			t.f = float(_cfg("fx", "fire_every_s", 0.09))
			if not load("res://fps/v68/vehsmoke/vehsmoke.gd").fire(game, k, at, half, 2, float(t.f), (c as RigidBody3D).linear_velocity if c is RigidBody3D else Vector3.ZERO, c):   # V68 VEHSMOKE (vehsmoke_v68) + VEHSMOKE MORE (vehsmoke_more_v68: at the engine sockets; off: not read)
				game.fx.stamp("pd_muzzle", at, 1.0 + 0.08 * half, 0.4, Color(1.0, 0.55, 0.15, 0.9), Vector3(0, 2.6, 0), 0.5, float(int(t.n)))
		t.n = int(t.n) + 1
		disabled_fx[k] = t


func _wreck_fx(e: Dictionary, dt: float) -> void:
	if not L.flag("crashfx_v66") or game.get("fx") == null or bool(e.sinking):
		return
	var at: Vector3 = e.centre
	var half: float = float(e.half)
	var burning: bool = float(e.age) < float(_cfg("wreck", "fire_s", 60.0)) or String(e.kind) == "burnt"
	e.smoke_t = float(e.smoke_t) - dt
	if float(e.smoke_t) <= 0.0:
		e.smoke_t = float(_cfg("fx", "smoke_every_s", 0.14)) if burning else float(_cfg("fx", "smoke_slow_every_s", 0.5))
		if not load("res://fps/v68/vehsmoke/vehsmoke.gd").puff(game, hash(at), at + Vector3.UP * 1.0, half, 2 if burning else 3, float(e.smoke_t), Vector3.ZERO, e):   # V68 VEHSMOKE (vehsmoke_v68) + VEHSMOKE MORE (vehsmoke_more_v68: at the engine sockets; off: not read)
			game.fx.stamp("smoke", at + Vector3.UP * 1.0, 0.6 * half, 3.2, Color(0.52, 0.5, 0.48, 0.38), Vector3(0, 2.2, 0), 2.6, float(int(e.n)))
	if burning:
		e.fire_t = float(e.fire_t) - dt
		if float(e.fire_t) <= 0.0:
			e.fire_t = float(_cfg("fx", "fire_every_s", 0.09))
			var k := int(e.n)
			var jit := Vector3(sin(float(k) * 2.4), 0.0, cos(float(k) * 1.7)) * (half * 0.3)
			if not load("res://fps/v68/vehsmoke/vehsmoke.gd").fire(game, hash(at), at + jit, half, 2, float(e.fire_t), Vector3.ZERO, e):   # V68 VEHSMOKE (vehsmoke_v68) + VEHSMOKE MORE (vehsmoke_more_v68: at the engine sockets; off: not read)
				game.fx.stamp("pd_muzzle", at + jit, 1.4, 0.4, Color(1.0, 0.55, 0.15, 0.9), Vector3(0, 3.0, 0), 0.5, float(k))
	e.n = int(e.n) + 1


# ---- the destroyed hull keeps its speed (Costa 27 Nov 21:49Z: "I really dont like the sticking landings where it crashes and doesnt move") -------------------------
## Scripted motion only (the no-runtime-physics rule): a tumble, a cartwheel or a slide and spin, hops at each ground contact, friction, then it eases onto
## its nearest resting side and settles (solid, cover, nav cut). Deterministic: the mode and sense come from the hit and the craft name.
static var control_no_roll := false   ## gauge control only: the hull stays where it was destroyed (the CRASH-MOMENTUM red control)

func _roll_start(e: Dictionary, c, w: StaticBody3D, v: Vector3) -> bool:
	if control_no_roll or not bool(_cfg("roll", "on", true)):
		return false
	if c.has_meta("cr66_impact") and L.flag("crashbake_v66"):   # crashbake_v66: the real-physics clip nearest this hit, played back
		var imb: Dictionary = c.get_meta("cr66_impact")
		var clb := _bake_pick(c, float(imb.spd), float(imb.sink), float(imb.get("pitch", 0.0)), float(imb.get("bank", 0.0)), ground_type(w.global_position))
		if not clb.is_empty():
			c.remove_meta("cr66_impact")
			_bake_start(w, c, clb, imb.dir, float(imb.get("bank", 0.0)), "fatal", e)
			return true
	if c.has_meta("cr66_impact"):   # a fatal touchdown or a wall: the speed the hull had at the hit, not what the floor left of it
		var im: Dictionary = c.get_meta("cr66_impact")
		c.remove_meta("cr66_impact")
		v = (im.dir as Vector3) * float(im.spd) * float(_cfg("roll", "fatal_keep", 0.75)) + Vector3.UP * float(im.sink) * float(_cfg("roll", "fatal_hop", 0.35))
		e.r_dive = rad_to_deg(atan2(float(im.sink), maxf(0.1, float(im.spd))))   # the angle it hit at, not the hop it leaves with
	var hs := Vector2(v.x, v.z).length()
	var cap_v := float(_cfg("roll", "max_mps", 55.0))   # a fighter hitting at 150 m/s does not slide a kilometre: the ground takes most of it at once
	if hs > cap_v:
		v.x *= cap_v / hs
		v.z *= cap_v / hs
		hs = cap_v
	if hs < float(_cfg("roll", "min_mps", 4.0)) and _ground_gap_box(w) <= 1.5 and v.y <= 1.0:
		return false
	var d := Vector3(v.x, 0.0, v.z)
	if d.length_squared() < 0.0001:
		var f := -w.global_basis.z
		d = Vector3(f.x, 0.0, f.z)
	d = d.normalized() if d.length_squared() > 0.0001 else Vector3.FORWARD
	var dive := float(e.get("r_dive", rad_to_deg(atan2(-v.y, maxf(0.1, hs)))))
	var bank := rad_to_deg(asin(clampf(w.global_basis.x.y, -1.0, 1.0)))
	var sgn := 1.0 if (absi(hash(String(c.name))) % 2) == 0 else -1.0
	var mode := "slide"
	var axis := Vector3.UP * sgn
	var rate := deg_to_rad(float(_cfg("roll", "spin_slide_dps", 80.0)))
	if absf(bank) > float(_cfg("roll", "cart_bank_deg", 35.0)):
		mode = "cartwheel"
		axis = d * (1.0 if bank < 0.0 else -1.0)   # over the low wing, along the way it was going
	elif dive > float(_cfg("roll", "tumble_dive_deg", 15.0)):
		mode = "tumble"
		axis = Vector3.UP.cross(d)   # end over end: the top goes forward, like a wheel
	if mode != "slide":
		rate = minf(deg_to_rad(float(_cfg("roll", "spin_max_dps", 260.0))), hs / maxf(1.0, float(e.h) * 0.5))
	e.roll = true
	e.r_v = v
	e.r_axis = axis.normalized()
	e.r_w = rate
	e.r_mode = mode
	e.r_t = 0.0
	e.r_hs0 = maxf(1.0, hs)
	e.r_from = w.global_position
	e.r_trail = 0.0
	e.r_crush = 0.0
	e.r_hops = 0
	e.r_ground = ground_type(w.global_position)
	e.r_size_x = skid_scale(c, "slide_x")
	w.collision_layer = 0   # it is moving: crush does the hurting; it becomes cover when it stops
	log_rows.append({"ev": "roll", "craft": String(c.name), "mode": mode, "speed": snappedf(hs, 0.1), "vy": snappedf(v.y, 0.1), "dive": snappedf(dive, 0.1), "bank": snappedf(bank, 0.1)})
	return true


func _tick_roll(e: Dictionary, w: StaticBody3D, dt: float) -> void:
	e.r_t = float(e.r_t) + dt
	var v: Vector3 = e.r_v
	v.y -= 9.8 * dt
	var hv := Vector3(v.x, 0.0, v.z)
	var hs := hv.length()
	var space: PhysicsDirectSpaceState3D = w.get_world_3d().direct_space_state
	var mid: Vector3 = w.global_transform * _local_box(w).get_center()
	if hs > 0.1:   # a wall or a rock ahead: it glances off, losing most of its speed (it never passes through)
		var reach := hs * dt + 0.5 * float(e.half)
		var q := PhysicsRayQueryParameters3D.create(mid, mid + hv / hs * reach, 1, [w.get_rid()])
		var h: Dictionary = space.intersect_ray(q)
		if not h.is_empty() and (h.normal as Vector3).y < 0.5:
			var n := Vector3((h.normal as Vector3).x, 0.0, (h.normal as Vector3).z).normalized()
			hv = hv.bounce(n) * float(_cfg("roll", "wall_keep", 0.3))
			v = Vector3(hv.x, v.y, hv.z)
			e.r_w = float(e.r_w) * 0.5
			_roll_burst(e, w, h.position, 1.2)
			log_rows.append({"ev": "roll_wall", "craft": String(e.craft_id), "speed": snappedf(hs, 0.1)})
	w.global_position += v * dt
	if float(e.r_w) > 0.0001:
		w.global_basis = (Basis(e.r_axis as Vector3, float(e.r_w) * dt) * w.global_basis).orthonormalized()
	var gap := _ground_gap_box(w)   # the box corners: no walk over every collision point each tick
	if gap == INF:   # a fast hull can sink its centre below a heightmap in one tick (a ray from inside the ground misses it): look again from well above
		gap = _ground_gap(w, 60.0)
	var grounded := false
	if gap != INF and gap < 0.25:
		grounded = true
		e.r_touch = float(e.r_t)
		if gap < 0.0:
			w.global_position.y -= gap
		if v.y < 0.0:
			var fall := -v.y
			if fall > float(_cfg("roll", "hop_min_mps", 3.0)):
				v.y = fall * float(_cfg("roll", "hop_k", 0.35))
				e.r_w = float(e.r_w) * float(_cfg("roll", "spin_keep", 0.7))
				v.x *= float(_cfg("roll", "hop_keep", 0.7))   # each slam into the ground costs speed too (it digs, it breaks)
				v.z *= float(_cfg("roll", "hop_keep", 0.7))
				e.r_hops = int(e.r_hops) + 1
				_roll_burst(e, w, mid, clampf(fall / 10.0, 0.4, 1.6))
				log_rows.append({"ev": "roll_hop", "craft": String(e.craft_id), "n": int(e.r_hops), "fall": snappedf(fall, 0.1)})
			else:
				v.y = 0.0
	elif gap != INF and gap < 2.0 and float(e.r_t) - float(e.get("r_touch", -9.0)) < 0.25:
		grounded = true   # going over on its corners: it is still on the ground between them (friction and the spin rule hold)
	if OS.get_environment("CRASH_ROLLDUMP") == "1" and int(float(e.r_t) * 60.0) % 15 == 0:
		print("  roll t %.2f pos %s v %s gap %.2f w %.2f grounded %s" % [float(e.r_t), str(w.global_position.snapped(Vector3.ONE * 0.1)), str(v.snapped(Vector3.ONE * 0.1)), gap, float(e.r_w), str(grounded)])
	if grounded:
		e.r_ground = ground_type(w.global_position)
		var decel := float(_cfg("roll", "decel_sand_mps2" if String(e.r_ground) == "sand" else "decel_hard_mps2", 8.0))
		if String(e.r_mode) != "slide":   # a hull going over and over digs in harder than one sliding on its belly
			decel = maxf(decel, float(_cfg("roll", "decel_roll_mps2", 12.0)))
		decel /= maxf(0.1, float(e.get("r_size_x", 1.0)))   # heavy hulls stop sooner, light ones go farther
		hv = Vector3(v.x, 0.0, v.z).move_toward(Vector3.ZERO, decel * dt)
		v = Vector3(hv.x, v.y, hv.z)
		hs = hv.length()
		if String(e.r_mode) != "slide":   # on the ground the spin follows the speed (it rolls, it does not spin in place)
			e.r_w = minf(float(e.r_w), hs / maxf(1.0, float(e.h) * 0.5))
		else:
			e.r_w = deg_to_rad(float(_cfg("roll", "spin_slide_dps", 80.0))) * clampf(hs / float(e.r_hs0), 0.0, 1.0)
	var ease_v := float(_cfg("roll", "ease_mps", 8.0))
	if grounded and hs < ease_v:   # the last few metres: it rolls onto its nearest resting side (upright, a side, or its back), never a flop and freeze
		var b: Basis = w.global_basis
		var best := b.y
		for a in [-b.y, b.x, -b.x]:
			if (a as Vector3).dot(Vector3.UP) > best.dot(Vector3.UP):
				best = a
		var ang := best.angle_to(Vector3.UP)
		e.r_ease_ang = ang
		if ang > 0.002:
			var ax := best.cross(Vector3.UP)
			if ax.length_squared() > 0.000001:
				var step := minf(ang, float(_cfg("roll", "ease_rate", 1.6)) * dt * (0.4 + 0.6 * (1.0 - hs / ease_v)))
				w.global_basis = (Basis(ax.normalized(), step) * b).orthonormalized()
		e.r_w = float(e.r_w) * (hs / ease_v)
	e.r_v = v
	e.centre = w.global_transform * _local_box(w).get_center()
	_roll_trail(e, dt)
	e.r_crush = float(e.r_crush) - dt
	if float(e.r_crush) <= 0.0:
		e.r_crush = 0.1
		_crush(w)
	var done: bool = grounded and hs < float(_cfg("roll", "stop_mps", 0.6)) and absf(v.y) < 1.0 and float(e.get("r_ease_ang", 0.0)) < deg_to_rad(4.0)
	if done or float(e.r_t) > float(_cfg("roll", "max_s", 16.0)):
		if float(e.get("r_ease_ang", 0.0)) >= deg_to_rad(4.0):   # out of time still on its nose: lay it on its nearest side now (never left standing on end)
			var b2: Basis = w.global_basis
			var best2 := b2.y
			for a2 in [-b2.y, b2.x, -b2.x]:
				if (a2 as Vector3).dot(Vector3.UP) > best2.dot(Vector3.UP):
					best2 = a2
			var ax2 := best2.cross(Vector3.UP)
			if ax2.length_squared() > 0.000001:
				w.global_basis = (Basis(ax2.normalized(), best2.angle_to(Vector3.UP)) * b2).orthonormalized()
		var g2 := _ground_gap_box(w)
		if g2 != INF:
			w.global_position.y -= g2
		e.roll = false
		w.collision_layer = 1
		e.centre = w.global_transform * _local_box(w).get_center()
		e.base_y = w.global_position.y
		_crush(w)
		_nav_add(e, w)
		var flat_from := Vector2((e.r_from as Vector3).x, (e.r_from as Vector3).z)
		var slid := flat_from.distance_to(Vector2(w.global_position.x, w.global_position.z))
		e.r_slid = slid
		log_rows.append({"ev": "hull_landed", "craft": String(e.craft_id), "v": 0.0, "mode": String(e.r_mode), "slid_m": snappedf(slid, 0.1), "t": snappedf(float(e.r_t), 0.01), "hops": int(e.r_hops)})


func _roll_trail(e: Dictionary, dt: float) -> void:
	if not L.flag("crashfx_v66") or game.get("fx") == null:
		return
	e.r_trail = float(e.r_trail) - dt
	if float(e.r_trail) > 0.0:
		return
	e.r_trail = float(_cfg("roll", "trail_every_s", 0.06))
	var at: Vector3 = e.centre
	var k := int(float(e.r_t) * 60.0)
	var hv := Vector3((e.r_v as Vector3).x, 0.0, (e.r_v as Vector3).z)
	game.fx.stamp("pd_muzzle", at, 1.6 + 0.1 * float(e.half), 0.45, Color(1.0, 0.55, 0.15, 0.95), Vector3.UP * 3.0 - hv * 0.15, 0.55, float(k))
	game.fx.stamp("smoke", at + Vector3.UP, 0.7 * float(e.half), 3.0, Color(0.52, 0.5, 0.48, 0.4), Vector3.UP * 2.5 - hv * 0.1, 2.6, float(k))
	if hv.length() > 3.0 and absf(float((e.r_v as Vector3).y)) < 2.0:   # dragging on the ground: a dust or sand wake
		var sandc := Color(0.78, 0.64, 0.44, 0.65) if String(e.r_ground) == "sand" else Color(0.55, 0.52, 0.48, 0.5)
		game.fx.stamp("smoke", at - hv.normalized() * float(e.half) * 0.6, 3.0, 2.0, sandc, hv * 0.12 + Vector3.UP * 4.0, 1.8, float(k + 1))


## A ground hit or a glance off a wall: fire, sparks and a ring of dust or sand (a scaled burst, not a second explosion).
func _roll_burst(e: Dictionary, _w: Node3D, at: Vector3, k: float) -> void:
	if not L.flag("crashfx_v66") or game.get("fx") == null:
		return
	var sandc := Color(0.78, 0.64, 0.44, 0.7) if String(e.get("r_ground", e.get("ground", "hard"))) == "sand" else Color(0.55, 0.52, 0.48, 0.6)
	var s := int(float(e.get("r_t", e.get("t", 0.0))) * 60.0) + int(e.get("r_hops", e.get("skips", 0))) * 7
	for i in range(6):
		var a := float(i) * TAU / 6.0 + float(s) * 0.37
		var out := Vector3(cos(a), 0.0, sin(a))
		game.fx.stamp("smoke", at + out * 2.0, 3.0 * k, 2.2, sandc, out * 9.0 * k + Vector3.UP * 3.0, 2.0, float(s + i))
		game.fx.stamp("pd_muzzle", at + Vector3.UP * 0.5, 1.2 * k, 0.3, Color(1.0, 0.78, 0.4, 1.0), out * 12.0 * k + Vector3.UP * 8.0, 0.35, float(s + i + 11))
	game.fx.stamp("pd_muzzle", at + Vector3.UP, 4.0 * k, 0.5, Color(1.0, 0.5, 0.12, 0.95), Vector3.UP * 4.0, 0.6, float(s + 23))


## The pilot feels every hit: the first-person camera jolt (FEEL-1's director), only when the player is aboard.
func _jolt(c, amount: float) -> void:
	if not _player_in(c):
		return
	var FB = load("res://fps/v64/feel/feel_bus.gd")
	if FB != null and FB.d != null and is_instance_valid(FB.d) and FB.d.has_method("kick"):
		FB.d.kick(amount)


# ---- baked crash physics (crashbake_v66; Costa 27 Nov 23:01Z: "do a physics simulation ... just to see how this would bounce realistically, then just copy the results") ----
## Offline, tests/v66/crash/bake_crash.gd drops the craft as a real rigid body onto flat hard ground and sand over a grid of touchdown states (speed, sink,
## nose angle, bank) and saves each run's motion (30 Hz, in the impact's own frame, travel along -Z) to data/v66/crash_bake/<craft>.json. Here the game
## only PLAYS a clip back: the nearest one to this touchdown, turned to the way the craft was going, mirrored for a bank the other way, its height following
## the ground. No physics runs in the game; same seed, same clip. A craft with no bake file keeps the scripted skid and tumble.
static var _bakes: Dictionary = {}
var baked: Array = []   ## [{node, craft, clip, origin, yawb, mirror, t, h0, outcome, wreck_e, q0}]

static func bake_of(actor_id: String) -> Dictionary:
	if not _bakes.has(actor_id):
		var p := "res://data/v66/crash_bake/%s.json" % actor_id
		var d = null
		if FileAccess.file_exists(p):
			d = JSON.parse_string(FileAccess.get_file_as_string(p))
		_bakes[actor_id] = d if d is Dictionary else {}
	return _bakes[actor_id]


func _bake_pick(c, speed: float, sink: float, pitch: float, bank: float, ground: String) -> Dictionary:
	if not L.flag("crashbake_v66"):
		return {}
	var id := String(c.get("actor_id")) if c.get("actor_id") != null else ""
	var b := bake_of(id)
	if b.is_empty():
		return {}
	if load("res://fps/v67/s4fix/s4fix.gd").slow_no_clip(speed, b):   # V67S4e #111 (hoverdrop_v67): a hit far slower than every baked clip plays none (the fast forward slide); off: false
		return {}
	var best: Dictionary = {}
	var best_d := INF
	for cl in b.get("clips", []):
		if String(cl.ground) != ground:
			continue
		var d := pow((float(cl.speed) - speed) / 15.0, 2) + pow((float(cl.sink) - sink) / 7.0, 2) + pow((float(cl.pitch) - pitch) / 10.0, 2) + pow((float(cl.bank) - absf(bank)) / 15.0, 2)
		if d < best_d:
			best_d = d
			best = cl
	return best


## Starts playback on `node` (the craft for a belly-in or hard crash, its wreck for a fatal one). dir: the way it was going (flat).
func _bake_start(node: Node3D, c, clip: Dictionary, dir: Vector3, bank: float, outcome: String, wreck_e = null) -> void:
	var yaw := atan2(-dir.x, -dir.z)
	var h0 := _ground_h(node.global_position)
	baked.append({"node": node, "craft": c, "clip": clip, "origin": node.global_position, "yawb": Basis(Vector3.UP, yaw), "mirror": bank < 0.0, "t": 0.0,
		"h0": h0, "outcome": outcome, "wreck_e": wreck_e, "q0": node.global_basis.get_rotation_quaternion(), "crush": 0.0, "trail": 0.0})
	if wreck_e != null:
		wreck_e.roll = false
		wreck_e.baked = true
		wreck_e.r_trail = 0.0   # the fire trail reads these (as for a scripted tumble)
		wreck_e.r_t = 0.0
		wreck_e.r_v = Vector3.ZERO
		wreck_e.r_ground = String(clip.ground)
		(node as CollisionObject3D).collision_layer = 0
	log_rows.append({"ev": "baked", "craft": String(c.name), "outcome": outcome, "clip": "%s sp %s sink %s pitch %s bank %s" % [clip.ground, clip.speed, clip.sink, clip.pitch, clip.bank],
		"clip_slid": float(clip.get("slid", 0.0)), "clip_pose": String(clip.get("pose", ""))})


func _ground_h(p: Vector3) -> float:
	if game != null and game.get("desert_v66") == true:
		return float(load("res://sim/v66/desert/terrain.gd").height_at(p.x, p.z))
	return 0.0   # a flat deck: the clip's own heights stand


func _tick_baked(dt: float) -> void:
	for i in range(baked.size() - 1, -1, -1):
		var e: Dictionary = baked[i]
		var n = e.node
		if n == null or not is_instance_valid(n):
			baked.remove_at(i)
			continue
		e.t = float(e.t) + dt
		var fr: Array = e.clip.frames
		var fps := 30.0
		var f := float(e.t) * fps
		var k := int(f)
		var done := k >= fr.size() - 1
		var a: Array = fr[mini(k, fr.size() - 1)]
		var b: Array = fr[mini(k + 1, fr.size() - 1)]
		var u := clampf(f - float(k), 0.0, 1.0)
		var p := Vector3(lerpf(float(a[0]), float(b[0]), u), lerpf(float(a[1]), float(b[1]), u), lerpf(float(a[2]), float(b[2]), u))
		var q := Quaternion(float(a[3]), float(a[4]), float(a[5]), float(a[6])).slerp(Quaternion(float(b[3]), float(b[4]), float(b[5]), float(b[6])), u)
		if bool(e.mirror):   # a bank the other way: the mirror image across the travel line
			p.x = -p.x
			q = Quaternion(q.x, -q.y, -q.z, q.w)
		var yb: Basis = e.yawb
		var wp: Vector3 = (e.origin as Vector3) + yb * p
		wp.y += _ground_h(wp) - float(e.h0)   # recorded on flat ground: follow the dunes
		var rq := (Quaternion(yb) * q).normalized()
		var blend := clampf(float(e.t) / 0.2, 0.0, 1.0)   # from the pose it really met the ground in, into the clip's
		rq = (e.q0 as Quaternion).slerp(rq, blend)
		(n as Node3D).global_transform = Transform3D(Basis(rq), wp)
		e.crush = float(e.crush) - dt
		if float(e.crush) <= 0.0:
			e.crush = 0.1
			_crush(n)
		if e.wreck_e != null:
			(e.wreck_e as Dictionary).centre = (n as Node3D).global_transform * _local_box(n).get_center()
			e.wreck_e.r_t = float(e.t)
			e.wreck_e.r_v = (yb * Vector3(0, 0, -1)) * maxf(0.0, float(e.clip.speed) * (1.0 - float(e.t) / maxf(0.1, fr.size() / fps)))
			e.wreck_e.r_ground = String(e.clip.ground)
			_roll_trail(e.wreck_e, dt)
		if done:
			baked.remove_at(i)
			log_rows.append({"ev": "baked_done", "craft": String(e.craft.name) if is_instance_valid(e.craft) else "-", "slid_m": snappedf(Vector2((e.origin as Vector3).x, (e.origin as Vector3).z).distance_to(Vector2(wp.x, wp.z)), 0.1), "t": snappedf(float(e.t), 0.01)})
			if e.wreck_e != null:   # a fatal hull: solid cover, nav cut
				var we: Dictionary = e.wreck_e
				we.baked = false
				(n as CollisionObject3D).collision_layer = 1
				we.centre = (n as Node3D).global_transform * _local_box(n).get_center()
				we.base_y = (n as Node3D).global_position.y
				_nav_add(we, n)
				log_rows.append({"ev": "hull_landed", "craft": String(we.craft_id), "v": 0.0, "mode": "baked", "slid_m": snappedf(Vector2((e.origin as Vector3).x, (e.origin as Vector3).z).distance_to(Vector2(wp.x, wp.z)), 0.1), "t": snappedf(float(e.t), 0.01), "hops": 0})
			else:   # a belly-in or hard crash: it has stopped; the crew climbs out as after a scripted skid
				var c = e.craft
				if is_instance_valid(c):
					c.velocity = Vector3.ZERO
					sliding.append({"craft": c, "t": float(e.t), "outcome": String(e.outcome), "settled_t": float(e.t)})


## crashcontact_v66 (folded from v66_lane_CRASH, 29 Nov): the hull's own collision points and its lowest gap to the desert ground.
func local_pts(c) -> PackedVector3Array:
	var gone: Array = []
	var mdl = c.get("model") if c.get("model") != null else c.find_child("Pelican77", true, false)
	if mdl != null and (mdl as Node).has_meta("bk77_col_retired"):
		gone = (mdl as Node).get_meta("bk77_col_retired")
	var key := gone.size()
	if c.has_meta("cr66_pts") and int(c.get_meta("cr66_pts_key", -1)) == key:
		return c.get_meta("cr66_pts")
	var names: Array = []
	var cdata := String((c.tuning as Dictionary).get("collisionData", "")) if c.get("tuning") != null else String(c.get_meta("cr66_coldata", ""))   # a wreck keeps its craft's
	if not gone.is_empty() and cdata != "":
		var cj = JSON.parse_string(FileAccess.get_file_as_string(cdata))
		names = (cj as Dictionary).get("names", []) if cj is Dictionary else []
	var out := PackedVector3Array()
	var i := -1
	for part in _pieces(c):
		i += 1
		var cs := part as CollisionShape3D
		if cs == null or cs.shape == null:
			continue
		if i < names.size() and gone.has(String(names[i])):
			continue
		for p in _shape_points(cs.shape):
			out.append(cs.transform * p)
	c.set_meta("cr66_pts", out)
	c.set_meta("cr66_pts_key", key)
	return out


## The lowest of those points under a pose, as a height above the map's ground (positive: clear).
func low_gap(c, xf: Transform3D, pts = null) -> float:
	var lo := INF
	for lp in (local_pts(c) if pts == null else pts):
		var w: Vector3 = xf * lp
		lo = minf(lo, w.y - _ground_h(w))
	return lo


## WARM-UP at load (crash lane 29 Nov, folded as crashwarm_v66; this tree's subset: no flung rocks, scar or D77 breakup yet). Call once while the map loads:
## the manager is made and each craft's caches filled (hit areas, mesh parts, collision box and points, damage state), plus each craft's bake file when
## crashbake_v66 is on. The lane measured the first AirDmg.disable 310 ms -> 0.1 ms. Nothing is drawn or spawned. Returns the milliseconds it took.
static func warm(g) -> float:
	var t0 := Time.get_ticks_usec()
	if g == null or not is_instance_valid(g):
		return 0.0
	var m = get_for(g)
	for c in (g.get("aircraft") if g.get("aircraft") != null else []):
		if not is_instance_valid(c):
			continue
		var id := String(c.get("actor_id")) if c.get("actor_id") != null else ""
		if id != "" and L.flag("crashbake_v66"):
			bake_of(id)
		HullDmg.areas(c)
		if c.get("model") != null:
			HullDmg.parts(c, c.get("model"))
		m._local_box(c)
		m.local_pts(c)
		AirDmg.st(c)
		VehDmg._half(c)   # the blast's per-body box (foefire_v58._local_box walks the node tree once, then caches)
	for v in VehDmg.all_vehicles(g):   # 29 Nov, desert lane measurement: the first crash's blast splash cost 142 ms walking every vehicle's tree once
		VehDmg._half(v)
	ground_type(Vector3.ZERO)   # the two splat maps a wreck's roll reads (first crash: 102 ms loading them)
	var ms := float(Time.get_ticks_usec() - t0) / 1000.0
	m.log_rows.append({"ev": "warm", "ms": snappedf(ms, 0.1)})
	return ms
