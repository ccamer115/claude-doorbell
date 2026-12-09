## V68 GSCRAPE (gscrape_v68, cloud thread 9 Dec 2026): Costa's GROUND SCRAPE ruling of 4 Dec 2026. Fiction: a video game.
## A healthy, piloted craft in fast flight that touches the ground is sorted into one of four bands by its sink speed (into the ground) and its slide
## speed (along it):
##   KISS    sparks, a little speed lost, a little hull damage.
##   SCRAPE  damage every second it stays down, the drag pulls the nose down, a small hop, a growing risk to the lowest engine.
##   STRIKE  it bounces and tumbles (wingtip first: cartwheel; nose first: nose flip; else a flat slam). The stick works throughout: recoverable.
##   HARD    the craft is disabled and the existing crash system judges the touchdown (deadstick.judge -> mgr.on_touchdown): belly-in, hard or fatal.
## Fit with the crash rulings (Costa 3 Dec): nothing here sheds a part, swaps a skin or chars the hull. The craft stays whole while the stick still
## works; only the crash system (HARD, or the hull pool reaching its disable line through the normal damage path) ends the flight.
## Replaces, when ON and only for a ground contact in fast flight, the V58 rule in controller.v58_crash_tick (any touch over 3 m/s = CRAWL). Walls,
## slow bumps (slide under min_slide_mps), HOVER mode, takeoff and landing keep the old rules.
## Two hooks in fps/actors/dropship/controller.gd tick_plane, both a pass-through while OFF:
##   travel()  after the nose-following velocity is set: during a hop or a strike the craft flies on its own momentum instead.
##   contact() where v58_crash_tick is called: sorts the contact, applies the band, returns 0.0 when it handled the touch (the old rule then sees no hit).
## The pure parts (score, band, flavour, spin_for, step_travel) take no Node. Every number is in data/v68/gscrape.json (GUESSES until Costa tunes them).
## Red controls (env REACH_GSCRAPE_CONTROL, never set in the game): flat (every touch is a KISS), nobounce (no hop, no bounce), nohandoff (a HARD
## hit is not handed to the crash system).
extends RefCounted

const DATA := "res://data/v68/gscrape.json"
const KISS := 0
const SCRAPE := 1
const STRIKE := 2
const HARD := 3
const NAMES := ["kiss", "scrape", "strike", "hard"]
const G := 9.8

static var _data = null
static var _flags: Dictionary = {}
static var _ctl = null
static var override: Dictionary = {}   ## gauges only: a number or "control"
static var _cid := ""
static var log_rows: Array = []   ## the last 64 band entries (gauges and the PC rows read them)


static func data() -> Dictionary:
	if _data == null:
		var d = JSON.parse_string(FileAccess.get_file_as_string(DATA)) if FileAccess.file_exists(DATA) else null
		_data = d if d is Dictionary else {}
	return _data


static func val(k: String, d: float) -> float:
	if override.has(k):
		return float(override[k])
	var vs: Dictionary = data().get("values", {})
	if _cid != "":
		var cr: Dictionary = (vs.get("craft", {}) as Dictionary).get(_cid, {})
		if cr.has(k):
			return float(cr[k])
	return float(vs.get(k, d))


static func flag(name: String) -> bool:
	if override.has(name):
		return bool(override[name])
	if not _flags.has(name):
		var env := OS.get_environment("REACH_" + name.to_upper()).strip_edges().to_lower()
		_flags[name] = (env == "on") if env in ["on", "off"] else bool((data().get("flags", {}) as Dictionary).get(name, false))
	return bool(_flags[name])


static func on() -> bool:
	return flag("gscrape_v68")


static func ctl(name: String) -> bool:
	if override.has("control"):
		return String(override["control"]) == name
	if _ctl == null:
		_ctl = OS.get_environment("REACH_GSCRAPE_CONTROL").strip_edges().to_lower()
	return String(_ctl) == name


static func reset() -> void:
	_data = null
	_flags.clear()
	_ctl = null
	_cid = ""
	override.clear()
	log_rows.clear()


# ---- the pure rule ----------------------------------------------------------------------------------------------------------------------------------------

## One number for how hard the touch is, in m/s: the sink, plus a share of the slide speed above slide_free_mps (a fast touch bites harder).
static func score(sink: float, slide: float) -> float:
	return maxf(0.0, sink) + val("slide_k", 0.015) * maxf(0.0, slide - val("slide_free_mps", 60.0))


## The band (KISS..HARD) for a touch. tilt = degrees between the hull's up and the ground's normal.
static func band(sink: float, slide: float, tilt: float) -> int:
	var e := score(sink, slide)
	var b := KISS
	if e >= val("strike_max", 20.0):
		b = HARD
	elif e >= val("scrape_max", 10.0):
		b = STRIKE
	elif e >= val("kiss_max", 4.0):
		b = SCRAPE
	if tilt >= val("tilt_hard_deg", 75.0):
		return HARD
	if b == KISS and tilt >= val("tilt_scrape_deg", 20.0):
		b = SCRAPE
	if b == SCRAPE and tilt >= val("tilt_strike_deg", 35.0):
		b = STRIKE
	return b


## Which part met the ground first: "wing_l", "wing_r", "nose" or "flat". {part, bank (deg, + = left wing low), nose (deg, + = nose into the ground)}
static func flavour(basis: Basis, n: Vector3) -> Dictionary:
	var bank := rad_to_deg(asin(clampf(basis.x.normalized().dot(n), -1.0, 1.0)))
	var nose := rad_to_deg(asin(clampf(basis.z.normalized().dot(n), -1.0, 1.0)))
	var part := "flat"
	if absf(bank) >= val("cart_bank_deg", 30.0):
		part = "wing_l" if bank > 0.0 else "wing_r"
	elif nose >= val("nose_flip_deg", 12.0):
		part = "nose"
	return {"part": part, "bank": bank, "nose": nose}


## The tumble's spin in the hull's own axes, rad/s: x = pitch (+ nose up), y = yaw (+ nose left), z = roll (+ left wing down).
static func spin_for(part: String, bank: float) -> Vector3:
	var sgn := 1.0 if bank >= 0.0 else -1.0
	match part:
		"wing_l", "wing_r":
			return Vector3(0.0, sgn * deg_to_rad(val("cart_yaw_dps", 50.0)), sgn * deg_to_rad(val("cart_roll_dps", 140.0)))
		"nose":
			return Vector3(-deg_to_rad(val("flip_pitch_dps", 30.0)), 0.0, 0.0)
	return Vector3(-deg_to_rad(val("flat_pitch_dps", 20.0)), 0.0, sgn * deg_to_rad(val("flat_roll_dps", 40.0)))


## One step of the craft's own momentum after a hop or a strike. s: {trav, t, free_s, g, fly}. Until free_s it is thrown (gravity x g); after that
## the path bends back onto the nose at bend_dps, each degree costing bend_loss_per_deg of the speed. Returns the velocity; s.fly goes false at the end.
static func step_travel(s: Dictionary, nose: Vector3, dt: float) -> Vector3:
	s.t = float(s.t) + dt
	var tv: Vector3 = s.trav
	if float(s.t) <= float(s.free_s):
		tv += Vector3.DOWN * G * float(s.g) * dt
	else:
		var ang := tv.angle_to(nose) if tv.length_squared() > 0.01 else 0.0
		var step := minf(ang, deg_to_rad(val("bend_dps", 90.0)) * dt)
		if step > 0.0001:
			var axis := tv.cross(nose)
			axis = axis.normalized() if axis.length_squared() > 0.000001 else Vector3.UP
			tv = tv.rotated(axis, step) * maxf(0.0, 1.0 - val("bend_loss_per_deg", 0.004) * rad_to_deg(step))
		if ang - step < deg_to_rad(2.0) or float(s.t) > float(s.free_s) + val("bend_max_s", 2.0):
			s.fly = false
			tv = nose * maxf(0.0, tv.dot(nose))
	s.trav = tv
	return tv


# ---- state ------------------------------------------------------------------------------------------------------------------------------------------------

static func st(c) -> Dictionary:
	if not (c as Object).has_meta("gs68"):
		(c as Object).set_meta("gs68", {"touch": false, "band": -1, "gap": 0.0, "low_t": 0.0, "fly": false, "trav": Vector3.ZERO, "t": 0.0, "free_s": 0.0, "g": 1.0,
			"spin": Vector3.ZERO, "hop_cd": 0.0, "idle": 0.0, "dmg": 0.0, "dmg_t": 0.0, "risk": 0.0, "risk_n": 0, "fx_t": 0.0, "entries": 0, "last": ""})
	return (c as Object).get_meta("gs68")


static func _game(c):
	if (c as Object).has_meta("cr66_game"):
		return (c as Object).get_meta("cr66_game")
	return (c as Node).get_parent()


static func _stop(s: Dictionary) -> void:
	s.fly = false
	s.spin = Vector3.ZERO
	s.touch = false
	s.band = -1


# ---- hook 1: the travel -----------------------------------------------------------------------------------------------------------------------------------

## controller.tick_plane, flight only, after the velocity is set along the nose. OFF or nothing going on: vel as it came.
static func travel(c, dt: float, vel: Vector3) -> Vector3:
	if not on() or not (c as Object).has_meta("gs68"):
		return vel
	var s := st(c)
	s.idle = float(s.idle) + dt
	if float(s.idle) > 0.5:   # contact() has not run (the pilot left, the craft was disabled, the mode changed): nothing of ours carries on
		_stop(s)
		return vel
	_cid = _aid(c)
	var sp: Vector3 = s.spin
	if sp.length_squared() > 0.00001:
		(c as Node3D).rotate_object_local(Vector3.RIGHT, sp.x * dt)
		(c as Node3D).rotate_object_local(Vector3.UP, sp.y * dt)
		(c as Node3D).rotate_object_local(Vector3.BACK, sp.z * dt)
		(c as Node3D).orthonormalize()
		s.spin = sp * exp(-dt / maxf(0.05, val("spin_tau_s", 0.4)))
	if not bool(s.fly):
		return vel
	var nose: Vector3 = -((c as Node3D).global_basis.z as Vector3).normalized()
	var tv := step_travel(s, nose, dt)
	if not bool(s.fly):
		c.set("plane_speed", tv.length())
	return tv


# ---- hook 2: the contact ----------------------------------------------------------------------------------------------------------------------------------

## controller.tick_plane, where v58_crash_tick is called (piloted, flight). old_vel = the velocity before this tick's move; closing = the V58 closing
## speed. Returns the closing speed the old rule should see: 0.0 when this handled the touch, closing untouched when it is not ours (OFF, a wall, slow).
static func contact(c, dt: float, old_vel: Vector3, closing: float) -> float:
	if not on():
		return closing
	var s := st(c)
	s.idle = 0.0
	s.hop_cd = maxf(0.0, float(s.hop_cd) - dt)
	_cid = _aid(c)
	if bool(s.fly):   # the move may have taken speed off (a contact): our momentum follows what the hull really did
		s.trav = c.velocity
		c.set("plane_speed", (c.velocity as Vector3).length())
	var src = c.get("cp66_src") if c.get("cp66_src") != null else c
	var cnt: int = int(c.cp66_count()) if (c as Object).has_method("cp66_count") else int(c.get_slide_collision_count())
	var ny := val("ground_ny", 0.6)
	var n := Vector3.ZERO
	var sink := 0.0
	var wall := 0.0
	var pos: Vector3 = (c as Node3D).global_position
	var obj: Object = null
	for i in range(cnt):
		var k: KinematicCollision3D = src.get_slide_collision(i)
		var kn: Vector3 = k.get_normal()
		if not kn.is_finite() or kn.length_squared() < 0.9:
			continue
		var cl := -old_vel.dot(kn)
		if kn.y < ny:
			wall = maxf(wall, cl)
		elif n == Vector3.ZERO or cl > sink:
			n = kn
			sink = maxf(0.0, cl)
			pos = k.get_position()
			obj = k.get_collider()
	var slide := (old_vel - n * old_vel.dot(n)).length() if n != Vector3.ZERO else 0.0
	s.since_strike = float(s.get("since_strike", 99.0)) + dt
	if n != Vector3.ZERO and slide < val("min_slide_mps", 12.0) and float(s.since_strike) < val("strike_mem_s", 4.0) \
			and rad_to_deg(((c as Node3D).global_basis.y as Vector3).angle_to(n)) >= val("tilt_strike_deg", 35.0) and not ctl("nohandoff"):
		# it came down slow and badly leaned right after a strike (on its nose or a wingtip): it did not recover, the crash system has it
		log_rows.append({"band": "hard", "sink": snappedf(sink, 0.01), "slide": snappedf(slide, 0.1), "tilt": -1.0, "score": 0.0, "part": "after_strike", "craft": String((c as Node).name)})
		s.last = "hard"
		_hand_off(c, _game(c), old_vel, n, obj, closing)
		_stop(s)
		return 0.0
	if n == Vector3.ZERO or wall > maxf(sink, 3.0) or slide < val("min_slide_mps", 12.0):   # not a ground touch in fast flight: the old rule
		s.gap = float(s.gap) + dt
		if float(s.gap) > val("regap_s", 0.15):
			s.touch = false
			s.band = -1
		_flush(c, s, dt, false)
		return closing
	var tilt := rad_to_deg(((c as Node3D).global_basis.y as Vector3).angle_to(n))
	var b := band(sink, slide, tilt)
	s.slide_now = slide   # V68 GSSTUCK: the slide of the touch now (holds_slide)
	if ctl("flat"):
		b = KISS
	s.gap = 0.0
	if bool(s.fly) and b <= SCRAPE and float(s.t) > 0.1:   # it is back down (or never left) while still on its own momentum: the throw is over, the hull is sliding again
		s.fly = false
	if not bool(s.touch) or b > int(s.band):
		s.touch = true
		s.band = b
		s.low_t = 0.0
		_enter(c, s, b, sink, slide, tilt, n, pos, obj, old_vel, closing)
		if b == HARD or not _ok(c):
			_stop(s)
			return 0.0
	elif b < int(s.band):   # it eased off: after 0.3 s the lighter band's rates apply (no new entry)
		s.low_t = float(s.low_t) + dt
		if float(s.low_t) > 0.3:
			s.band = b
			s.low_t = 0.0
	else:
		s.low_t = 0.0
	if not bool(s.fly) and int(s.band) <= SCRAPE:
		_hold(c, s, dt, int(s.band), slide, n, pos)
	_flush(c, s, dt, true)
	if not _ok(c):
		_stop(s)
	return 0.0


static func _aid(c) -> String:
	return String(c.get("actor_id")) if c.get("actor_id") != null else "pelican"


static func _ok(c) -> bool:
	var A = load("res://fps/v66/crash/airdmg.gd")
	return not A.on() or String(A.state(c)) == "ok"


## The first tick of a touch (or the tick it gets worse): the band's one-off effects.
static func _enter(c, s: Dictionary, b: int, sink: float, slide: float, tilt: float, n: Vector3, pos: Vector3, obj: Object, old_vel: Vector3, closing: float) -> void:
	var game = _game(c)
	var fl := flavour((c as Node3D).global_basis, n)
	var e := score(sink, slide)
	s.entries = int(s.entries) + 1
	s.last = NAMES[b]
	log_rows.append({"band": NAMES[b], "sink": snappedf(sink, 0.01), "slide": snappedf(slide, 0.1), "tilt": snappedf(tilt, 0.1), "score": snappedf(e, 0.01),
		"part": String(fl.part), "craft": String((c as Node).name)})
	if log_rows.size() > 64:
		log_rows.pop_front()
	var tang := old_vel - n * old_vel.dot(n)
	var sand := _ground(pos) == "sand"
	match b:
		KISS:
			c.set("plane_speed", float(c.get("plane_speed")) * val("kiss_keep", 0.95))
			s.dmg = float(s.dmg) + val("kiss_dmg_frac", 0.01) + val("kiss_dmg_per_mps", 0.002) * sink
			_kick(game, c, val("kiss_kick", 0.15))
			_say(c, "GROUND KISS · %.0f m/s" % slide)
		SCRAPE:
			c.set("plane_speed", float(c.get("plane_speed")) * val("scrape_keep", 0.9))
			s.dmg = float(s.dmg) + val("scrape_dmg_frac", 0.03)
			_kick(game, c, val("scrape_kick", 0.35))
			if float(s.hop_cd) <= 0.0 and not ctl("nobounce"):
				var vy := clampf(val("hop_k", 0.35) * sink, val("hop_min_mps", 1.5), val("hop_max_mps", 4.0))
				_launch(c, s, tang * val("scrape_keep", 0.9) + n * vy, 2.0 * vy / G, 1.0)
				s.hop_cd = val("hop_cd_s", 1.2)
			_say(c, "SCRAPING · %.0f m/s" % slide)
		STRIKE:
			s.since_strike = 0.0
			s.dmg = float(s.dmg) + val("strike_dmg_frac", 0.12) + val("strike_dmg_per_mps", 0.01) * maxf(0.0, e - val("scrape_max", 10.0))
			_kick(game, c, val("strike_kick", 0.8))
			if not ctl("nobounce"):
				var vb := clampf(val("bounce_k", 0.6) * sink, val("bounce_min_mps", 5.0), val("bounce_max_mps", 14.0))
				_launch(c, s, tang * val("strike_keep", 0.82) + n * vb, val("tumble_s", 2.0), val("g_share", 0.6))
				s.spin = spin_for(String(fl.part), float(fl.bank))
			else:
				c.set("plane_speed", float(c.get("plane_speed")) * val("strike_keep", 0.82))
			if String(fl.part).begins_with("wing"):
				_engine(game, c, val("strike_engine_hit_frac", 0.5), "left" if String(fl.part) == "wing_l" else "right")
			_say(c, "GROUND STRIKE · %s" % {"wing_l": "left wingtip", "wing_r": "right wingtip", "nose": "nose", "flat": "belly"}[String(fl.part)])
		HARD:
			_flush(c, s, 0.0, true, true)
			_hand_off(c, game, old_vel, n, obj, closing)
			return
	_entry_fx(game, pos, n, b, tang, sand)
	_flush(c, s, 0.0, true, true)


## Every tick the hull stays down in a KISS or a SCRAPE.
static func _hold(c, s: Dictionary, dt: float, b: int, slide: float, n: Vector3, pos: Vector3) -> void:
	var game = _game(c)
	var sand := _ground(pos) == "sand"
	var x := clampf(slide / maxf(1.0, val("dps_ref_mps", 80.0)), val("dps_min_x", 0.4), val("dps_max_x", 2.0))
	var dec := (val("scrape_decel_mps2", 22.0) if b == SCRAPE else val("kiss_decel_mps2", 8.0)) * (val("sand_decel_x", 1.8) if sand else 1.0)
	c.set("plane_speed", maxf(0.0, float(c.get("plane_speed")) - dec * dt))
	if b == SCRAPE:
		s.dmg = float(s.dmg) + val("scrape_dps_frac", 0.05) * x * dt
		(c as Node3D).rotate_object_local(Vector3.RIGHT, -deg_to_rad(val("scrape_nose_dps", 10.0)) * minf(x, 1.5) * dt)   # the drag under the belly: nose down (the stick can beat it)
		s.risk = float(s.risk) + val("engine_risk_per_s", 0.1) * x * dt
		# the engine is hurt when the built-up risk passes a mark that differs touch to touch but repeats run to run (no random numbers: gauges replay it)
		var mark := 0.35 + 0.65 * float(absi(hash(String((c as Node).name) + ":" + str(int(s.risk_n)))) % 1000) / 1000.0
		if float(s.risk) >= mark:
			s.risk = 0.0
			s.risk_n = int(s.risk_n) + 1
			_engine(game, c, val("engine_hit_frac", 0.35), "")
	else:
		s.dmg = float(s.dmg) + val("kiss_dps_frac", 0.01) * x * dt
	s.fx_t = float(s.fx_t) - dt
	if float(s.fx_t) <= 0.0:
		s.fx_t = val("fx_every_s", 0.05)
		_slide_fx(game, c, pos, b, sand, int(s.entries) * 1000 + int(float(s.gap) * 60.0))


## Hull damage is gathered and paid into the craft's one hull pool four times a second (and at once on an entry): one hit line, not sixty.
static func _flush(c, s: Dictionary, dt: float, touching: bool, now := false) -> void:
	s.dmg_t = float(s.dmg_t) + dt
	if float(s.dmg) <= 0.0 or (not now and touching and float(s.dmg_t) < 0.25):
		return
	s.dmg_t = 0.0
	var frac := float(s.dmg)
	s.dmg = 0.0
	var game = _game(c)
	var A = load("res://fps/v66/crash/airdmg.gd")
	if A.on():
		if String(A.state(c)) == "ok":
			A.damage(game, c, float(A.st(c).max) * frac, "collision", {"label": "Ground " + String(s.last)})
	else:   # the V58 hull (airdmg off): the same share; empty = the V58 blow-up
		var V58 = load("res://fps/v58/loader.gd")
		var hp_max := float(V58.value("craft", "hull_hp", 100.0))
		c.set("hull_hp", float(c.get("hull_hp")) - hp_max * frac)
		if float(c.get("hull_hp")) <= 0.0 and (c as Object).has_method("blow_up"):
			c.blow_up(0.0)


static func _launch(c, s: Dictionary, v: Vector3, free_s: float, g: float) -> void:
	s.fly = true
	s.trav = v
	s.t = 0.0
	s.free_s = free_s
	s.g = g
	c.set("velocity", v)
	c.set("plane_speed", v.length())


## HARD: over to the crash system. The craft is disabled (the dead-stick path owns it from the next tick) and the touchdown is judged now, with the
## velocity it arrived with, by the same judge a shot-down craft gets. Airdmg off: the V58 blow-up, as before.
static func _hand_off(c, game, old_vel: Vector3, n: Vector3, obj: Object, closing: float) -> void:
	if ctl("nohandoff"):
		return
	var A = load("res://fps/v66/crash/airdmg.gd")
	if not A.on():
		if (c as Object).has_method("blow_up"):
			c.blow_up(closing)
		return
	A.disable(game, c, "hull", {"label": "Ground hit"})
	if String(A.state(c)) != "disabled":
		return
	var DS = load("res://fps/v66/crash/deadstick.gd")
	var top: float = maxf(1.0, float(A.row(c).get("top_mps", float((c.get("tuning") as Dictionary).get("maximum", 60.0)))))
	var m = load("res://fps/v66/crash/mgr.gd").get_for(game, c)
	if m != null:
		m.on_touchdown(c, DS.judge(c, old_vel, n, top), obj)


## The lowest engine still running (side "" = any, else "left"/"right" first) takes frac of its own health through the engine-damage path.
static func _engine(game, c, frac: float, side: String) -> void:
	if not ResourceLoader.exists("res://fps/v66/enginedmg/engines.gd"):
		return
	var E = load("res://fps/v66/enginedmg/engines.gd")
	if not E.on() or not E.has(c):
		return
	var best = null
	var best_y := INF
	for pass_side in ([side, ""] if side != "" else [""]):
		for e in E.st(c).engines:
			if bool(e.out):
				continue
			var p: Vector3 = e.pos
			if pass_side == "left" and p.x >= 0.0:
				continue
			if pass_side == "right" and p.x <= 0.0:
				continue
			var y: float = (c as Node3D).to_global(p).y
			if y < best_y:
				best_y = y
				best = e
		if best != null:
			break
	if best != null:
		E.on_hit(game, c, float(best.max) * frac, "eng66:" + String(best.id), Vector3.INF, {"label": "Ground strike"})


static func _ground(p: Vector3) -> String:
	return String(load("res://fps/v66/crash/mgr.gd").ground_type(p))


static func _say(c, text: String) -> void:
	c.set("flight_message", text)


static func _kick(game, c, amount: float) -> void:
	if game == null or game.get("possession") == null or game.possession.seat != c:
		return
	var FB = load("res://fps/v64/feel/feel_bus.gd")
	if FB != null and FB.d != null and is_instance_valid(FB.d) and FB.d.has_method("kick"):
		FB.d.kick(amount)


static func _entry_fx(game, pos: Vector3, n: Vector3, b: int, tang: Vector3, sand: bool) -> void:
	var fx = game.get("fx") if game != null else null
	if fx == null:
		return
	var dir := tang.normalized() if tang.length_squared() > 1.0 else Vector3.FORWARD
	var k := float(b + 1)
	if sand:
		fx.stamp("smoke", pos + n * 0.8, 2.5 + 1.5 * k, 1.6 + 0.5 * k, Color(0.78, 0.64, 0.44, 0.65), dir * 5.0 + n * (3.0 + 2.0 * k), 1.8, k)
	else:
		for i in range(2 + 2 * b):
			fx.stamp("pd_muzzle", pos, 0.7 + 0.3 * k, 0.22 + 0.05 * i, Color(1.0, 0.75, 0.35, 0.95), n * (2.0 + i) - dir * (3.0 + 2.0 * i), 0.3, float(i))
		fx.stamp("smoke", pos, 1.5 + k, 1.4, Color(0.55, 0.52, 0.48, 0.45), n * 2.0, 1.5, k)


static func _slide_fx(game, c, pos: Vector3, b: int, sand: bool, seed_i: int) -> void:
	var fx = game.get("fx") if game != null else null
	if fx == null:
		return
	var v: Vector3 = c.velocity
	var dir := v.normalized() if v.length_squared() > 1.0 else Vector3.FORWARD
	var big := 1.0 if b == KISS else 1.7
	if sand:
		fx.stamp("smoke", pos + Vector3.UP * 0.8, 2.2 * big, 1.8, Color(0.78, 0.64, 0.44, 0.6), dir * 4.0 + Vector3.UP * 4.0, 1.8, float(seed_i))
	else:
		fx.stamp("pd_muzzle", pos, 0.6 * big, 0.22, Color(1.0, 0.75, 0.35, 0.95), Vector3.UP * 2.0 - dir * 3.0, 0.3, float(seed_i))
		if b == SCRAPE:
			fx.stamp("smoke", pos, 1.6, 1.4, Color(0.55, 0.52, 0.48, 0.4), Vector3.UP * 2.0, 1.5, float(seed_i))



## V68 GSSTUCK (switch gsstuck_v68 in data/v68/gscrape.json, needs gscrape_v68). Costa's band ruling (4 Dec): a light kiss is sparks, a little speed
## and hull, never a crawl. The V58 stuck rule (controller.gd v58_crash_tick: flight + rotation_blocked, 0.5 s) fired during a kiss because the belly on
## the sand blocks the pull-up's pitch (cloud ri_flight 9 Dec: kiss sink 2.4 slide 90, then "STUCK · CRAWL" at 77.8 m/s). While this module holds a
## KISS, SCRAPE or STRIKE touch with the slide above min_slide_mps, the stuck rule waits. Red: REACH_GSCRAPE_CONTROL=stuckcrawl (the old rule).
static func holds_slide(c) -> bool:
	if not on() or not flag("gsstuck_v68") or ctl("stuckcrawl"):
		return false
	var s := st(c)
	return bool(s.get("touch", false)) and int(s.get("band", -1)) in [KISS, SCRAPE, STRIKE] and float(s.get("slide_now", 0.0)) >= val("min_slide_mps", 12.0)   # v2 (cloud ri_flight v2.13: STUCK crawl at 21.6 m/s right after a belly strike): a strike is "recoverable" (Costa 4 Dec), so it is covered too
