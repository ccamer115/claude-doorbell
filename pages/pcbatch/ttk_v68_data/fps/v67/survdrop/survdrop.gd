## V67S4b lane DROPSHIP (survdrop_v67; Claude1 5 Dec 2026): the survival-wave Cicada dropships (fps/v67/survival/ship_pilot.gd) fight, die and fly
## like people. Switch survdrop_v67 in data/v67/survdrop.json (env REACH_SURVDROP_V67=on|off wins). OFF = V67S3 exactly: every hook below returns at once.
## Cause found first (V67S3 log + code): the survival pilot (ship_pilot.gd) never had a gun: it poses the hull on its leg and nothing else; the Cicada row
## (the crash lane's 'phantom', fps/actors/dropship/controller.gd) has no AI weapon either, so the chin turret on Astra's model never fired. And the hull
## was immune in play: 1600 hp taking 0.3 of a small-arms round = 356 rifle rounds to disable it.
## What this adds, all from the pilot's and gunner's decisions (R-T27-5: no force ever pushes the body; the pose is the pilot's own line):
##   guns   the chin turret (TURRET_CHIN, MUZZLE_CHIN/_R): a gunner picks the player, UNSC Marines or the firebase in range with a clear line, turns the
##          turret, leads, fires heavy plasma bolts through the soldiers' own bolt path (director.fire_shot: Astra's heavy bolt, flash, contact, shield).
##   hull   the survival Cicada's hit points from the data (the crash lane's own pool, AirDmg): player rounds, base guns, shells and splash kill it, in
##          flight and over the ground; the crash lane does the rest (dead stick, crash, wreck that falls); CFX-01 blasts on the kill and the landing.
##   chaos  the pilot steers to a wandering offset off his leg with a late, stiff stick (overshoot, correction), twitches now and then (near topple, then
##          recovers); bank and pitch from what his stick asks; throttle wanders; faster (speed_scale). Fades out on the approach: arrival unchanged.
## Views (Rule 10): the first-person game, where the survival run exists. Nothing under sim/ reads this. Fiction: a video game.
extends RefCounted

const PATH := "res://data/v67/survdrop.json"
const AirDmg := preload("res://fps/v66/crash/airdmg.gd")
const Terrain := preload("res://sim/v66/desert/terrain.gd")
const CFX := "res://fps/v67/survdrop/cfx01/blast.gd"   ## Claude 2's CFX-01 kit (approved 29 Nov), this lane's copy (class_name dropped: no class cache for an overlay)

static var _on := -1
static var _ctl := "?"
static var _d: Dictionary = {}
static var stats := {"shots": 0, "bursts": 0, "contacts": 0, "first_shot_after_contact_s": [], "shots_at": {}, "command_hits": 0, "blasts": 0, "land_blasts": 0,
	"twitches": 0, "launches": 0, "hp_set": 0}
static var shot_log: Array = []   ## gauge only: [t, ship idx, target kind, target pos, muzzle pos, aim] (the last 400)


static func on() -> bool:
	if _on < 0:
		var env := OS.get_environment("REACH_SURVDROP_V67").strip_edges().to_lower()
		if env in ["on", "1", "true"]:
			_on = 1
		elif env in ["off", "0", "false"]:
			_on = 0
		else:
			_on = 1 if bool((_data().get("flags", {}) as Dictionary).get("survdrop_v67", false)) else 0
	return _on == 1


static func force_v66() -> void:
	_on = 0


static func reset() -> void:
	_on = -1
	_ctl = "?"
	_d = {}
	_sec_cache = {}


static func control() -> String:
	if _ctl == "?":
		_ctl = OS.get_environment("REACH_SURVDROP_CONTROL").strip_edges().to_lower()
	return _ctl


## a red control is on (REACH_SURVDROP_CONTROL may list several: "nogun,nochaos,nofx")
static func _c(name: String) -> bool:
	return control().contains(name)


static func _data() -> Dictionary:
	if _d.is_empty():
		var f := FileAccess.open(PATH, FileAccess.READ)
		var j = JSON.parse_string(f.get_as_text()) if f != null else null
		_d = j if j is Dictionary else {"flags": {}, "values": {}}
	return _d


static var _sec_cache: Dictionary = {}

static func val(key: String, dflt = null):
	if _sec_cache.has(key):
		return _sec_cache[key]
	var v = (_data().get("values", {}) as Dictionary).get(key, dflt)
	_sec_cache[key] = v
	return v


static func sub(sec: String, key: String, dflt = null):
	var s = val(sec, {})
	return (s as Dictionary).get(key, dflt) if s is Dictionary else dflt


# ---- hook 1: ship_pilot.hull(): the speeds ----------------------------------------------------------------------------------------------------------------------

static func tune(sh: Dictionary) -> void:
	if not on():
		return
	var k := float(val("speed_scale", 1.0))
	for key in ["cruise_mps", "approach_min_mps", "climb_mps", "descend_mps", "lift_mps", "slow_from_m"]:
		if sh.has(key):
			sh[key] = float(sh[key]) * k
		else:
			sh[key] = {"cruise_mps": 70.0, "approach_min_mps": 8.0, "climb_mps": 14.0, "descend_mps": 4.0, "lift_mps": 10.0, "slow_from_m": 700.0}[key] * k
	sh["turn_rate"] = float(sh.get("turn_rate", 0.6)) * float(val("turn_scale", 1.0))


# ---- per-pilot state ----------------------------------------------------------------------------------------------------------------------------------------------

class St extends RefCounted:
	var rng := RandomNumberGenerator.new()
	var lat := 0.0
	var vlat := 0.0
	var alt := 0.0
	var valt := 0.0
	var want_lat := 0.0
	var want_alt := 0.0
	var bias_lat := 0.0
	var bias_alt := 0.0
	var kp := 0.4
	var kd := 0.4
	var react := 0.5
	var hist := PackedFloat32Array()   ## ring of [lat, vlat, alt, valt] per tick: the pilot sees the one react_s ago (no per-tick allocation)
	var hi := 0
	var hn := 0
	var snd: AudioStreamPlayer3D = null
	var twitch_t := 0.0           ## > 0 while a twitch yank is on (higher accel limit)
	var roll := 0.0
	var vroll := 0.0
	var pitch := 0.0
	var a_lat := 0.0
	var a_alt := 0.0
	var thr := 1.0
	var thr_prev := 1.0
	var thr_want := 1.0           ## where his hand wants the throttle (wanders); thr follows it smoothly (no tick-level speed noise: it made the heading chatter)
	var leg_turn := 0.0           ## the leg's own turn rate here (rad/s, + = left), from the perpendicular's turn
	var hover_n := 0.0
	var off := Vector3.ZERO
	var off_v := Vector3.ZERO
	var perp := Vector3.RIGHT
	# gunner
	var gunner: Node3D = null
	var muzzles: Array = []
	var turret: Node3D = null
	var turret_rest := Vector3.ZERO
	var tgt_kind := ""
	var tgt: Object = null
	var tgt_pos := Vector3.ZERO
	var retarget := 0.0
	var cool := 0.0
	var burst_left := 0
	var mi := 0
	var contact_t := -1.0
	var shot_since_contact := false
	var hp_set := false
	var was_state := "ok"
	var taken_seen := 0.0         ## the hull's taken hit points last tick (a rise = he is being shot)
	var react_cool := 0.0         ## > 0: too soon for another flinch
	var hurried := false          ## badly hurt: full throttle on the way in and out
	var yank_t := 0.0             ## > 0 while the twitch's first hard stick is in (full accel_twitch toward the new offset)
	var leg_twitches := 0         ## twitches this sortie's cruise leg (twitch_min_per_leg: every sortie has its near-topple moment)
	var fly_state := ""           ## the pilot's leg state last step (a new leg snaps the lateral axis: not a turn)
	var wreck_watch: Dictionary = {}
	var posted := false
	var live_bolts: Array = []    ## [bolt dict, target kind, target, target pos at the shot] (gauge evidence of impacts)


## The shooter the director's bolt path wants (team, id, hit boxes, weapon.range_m(), muzzle): a node on the craft, never a soldier.
class Gunner extends Node3D:
	var id := -1500
	var team := "cov"
	var silent := false
	var alive := true
	var hitboxes: Array = []
	var damage_dealt := 0.0
	var kills := 0
	var weapon = null
	var muzzle := Vector3.ZERO
	func muzzle_pos() -> Vector3:
		return muzzle
	func muzzle_drawn_pos() -> Vector3:
		return muzzle


class Wpn extends RefCounted:
	var id := "plasma_pistol"
	var rng_m := 650.0
	func range_m() -> float:
		return rng_m


static func _st(p) -> St:
	if not p.has_meta("sd67"):
		p.set_meta("sd67", St.new())
	return p.get_meta("sd67")


# ---- hook 2: ship_pilot.launch() ------------------------------------------------------------------------------------------------------------------------------------

static func launch(p) -> void:
	if not on():
		return
	var s := _st(p)
	stats.launches = int(stats.launches) + 1
	var ch: Dictionary = val("chaos", {})
	s.rng.seed = hash("sd67:%d:%d:%d:%d" % [int(p.idx), int(p.e.get("wave", 0)), int(p.e.get("k", 0)), int(stats.launches)])
	var stren := 0.0 if _c("nochaos") else float(ch.get("strength", 1.0))
	s.bias_lat = s.rng.randfn(0.0, 1.0) * float(ch.get("lat_bias_m", 18.0)) * stren
	s.bias_alt = s.rng.randfn(0.0, 1.0) * float(ch.get("alt_bias_m", 8.0)) * stren
	var kj: Array = ch.get("kp_jitter", [0.8, 1.2])
	var dj: Array = ch.get("kd_jitter", [0.85, 1.15])
	var rj: Array = ch.get("react_jitter", [0.8, 1.35])
	s.kp = float(ch.get("kp", 0.40)) * s.rng.randf_range(float(kj[0]), float(kj[1]))
	s.kd = float(ch.get("kd", 0.50)) * s.rng.randf_range(float(dj[0]), float(dj[1]))
	s.react = float(ch.get("react_s", 0.5)) * s.rng.randf_range(float(rj[0]), float(rj[1]))
	s.lat = 0.0; s.vlat = 0.0; s.alt = 0.0; s.valt = 0.0; s.want_lat = s.bias_lat; s.want_alt = 0.0
	s.hn = 0; s.hi = 0; s.roll = 0.0; s.vroll = 0.0; s.pitch = 0.0; s.thr = 1.0; s.thr_prev = 1.0; s.thr_want = 1.0; s.leg_turn = 0.0; s.off = Vector3.ZERO; s.off_v = Vector3.ZERO
	s.tgt_kind = ""; s.tgt = null; s.retarget = 0.0; s.cool = s.rng.randf_range(0.5, 1.5); s.burst_left = 0; s.contact_t = -1.0; s.shot_since_contact = false
	s.was_state = "ok"
	s.leg_twitches = 0
	s.yank_t = 0.0
	s.taken_seen = 0.0
	s.react_cool = 0.0
	s.hurried = false
	s.wreck_watch = {}
	s.live_bolts.clear()
	# the hull: the data's hit points through the crash lane's own pool (a fresh pool on every launch; the pad replacement repairs it)
	if p.c != null and AirDmg.on() and AirDmg.state(p.c) == "ok":
		var hp := float(val("hp", 0.0))
		if hp > 0.0 and not _c("oldhp"):   # oldhp: gauge red control (the crash row's own 1600 hp)
			var pool: Dictionary = AirDmg.st(p.c)
			if float(pool.get("taken", 0.0)) <= 0.0:
				pool.hp = hp
				pool.max = hp
				stats.hp_set = int(stats.hp_set) + 1
	_make_gunner(p, s)


static func _make_gunner(p, s: St) -> void:
	if s.gunner != null and is_instance_valid(s.gunner):
		return
	var g := Gunner.new()
	g.name = "SurvDropGunner%d" % int(p.idx)
	g.id = -1500 - int(p.idx)   # not -1000 (the player proxy) and not <= -2000 (NET_V67 joiners)
	g.hitboxes = [p.c]
	var w := Wpn.new()
	w.id = String(sub("gun", "gun", "plasma_pistol"))
	w.rng_m = float(sub("gun", "range_m", 650.0))
	g.weapon = w
	p.c.add_child(g)
	s.gunner = g
	s.muzzles.clear()
	s.turret = null
	if p.c.model != null:
		for nm in sub("gun", "muzzles", []):
			var n = p.c.model.find_child(String(nm), true, false)
			if n is Node3D:
				s.muzzles.append(n)
		var t = p.c.model.find_child(String(sub("gun", "turret", "TURRET_CHIN")), true, false)
		if t is Node3D:
			s.turret = t
			s.turret_rest = (t as Node3D).rotation


# ---- hook 3: top of ship_pilot.tick(): the kill's blasts (every state, also 'down') ---------------------------------------------------------------------------

static func watch(p) -> void:
	if not on() or p.c == null or not p.has_meta("sd67"):
		return
	var s := _st(p)
	var cs := AirDmg.state(p.c)
	s.react_cool = maxf(0.0, s.react_cool - 1.0 / float(Engine.physics_ticks_per_second))
	if cs == "ok":
		var tk := float(AirDmg.st(p.c).get("taken", 0.0))
		if tk > s.taken_seen + 0.001:
			var dmg := tk - s.taken_seen
			s.taken_seen = tk
			if not _c("noreact") and not _c("nochaos"):
				_react(p, s, dmg)
	if cs == s.was_state:
		if not s.wreck_watch.is_empty():
			_watch_wreck(p, s)
		return
	var was := s.was_state
	s.was_state = cs
	if cs == "down" and was != "down" and not _c("nofx"):
		var at: Vector3 = (p.c as Node3D).global_transform * Vector3(0.0, float(p.bottom) * 0.5, 0.0)
		_blast(p, at, String(val("blast_tier", "pelican")))
		stats.blasts = int(stats.blasts) + 1
		s.wreck_watch = {"t": 0.0, "name": "WreckV66_%s_" % String(p.c.name)}
		_turn_wreck(p)
		p.surv.say("SURVDROP %s Cicada %d destroyed (%s): CFX-01 blast at %s" % [p.surv.mmss(p.surv.clock), int(p.idx), String(AirDmg.st(p.c).get("why", "")), str(at.round())])


## He is being shot (the hull's pool took real damage): his hands answer, never a force. A flinch (cooldown react.cooldown_s): flying, a yank away from
## the shooter (the player's side when it is the player, else a random side) through the same stick as a twitch; hovering or unloading, a bank flinch
## (roll kick) with the spot held. Badly hurt (under react.hurry_below_frac of his hit points): he hurries (throttle up on the way in and out).
static func _react(p, s: St, dmg: float) -> void:
	var rc: Dictionary = val("react", {})
	var pool: Dictionary = AirDmg.st(p.c)
	stats["react_hits"] = int(stats.get("react_hits", 0)) + 1
	var frac := float(pool.get("hp", 0.0)) / maxf(1.0, float(pool.get("max", 1.0)))
	if not s.hurried and frac < float(rc.get("hurry_below_frac", 0.5)):
		s.hurried = true
		stats["hurries"] = int(stats.get("hurries", 0)) + 1
	if s.react_cool > 0.0:
		return
	s.react_cool = float(rc.get("cooldown_s", 3.0))
	var st := String(p.state)
	if st in ["cruise", "home", "climb", "lift"]:
		var side := 1.0 if s.rng.randf() < 0.5 else -1.0
		var src: Dictionary = pool.get("last_src", {})
		var game = p.surv.game
		if int(src.get("id", 0)) == -1000 and game != null and game.get("player") != null and is_instance_valid(game.player):
			var away := (p.c as Node3D).global_position - (game.player as Node3D).global_position
			side = 1.0 if away.dot(s.perp) >= 0.0 else -1.0
		var jm: Array = rc.get("jink_m", [20.0, 40.0])
		s.want_lat = s.lat + side * s.rng.randf_range(float(jm[0]), float(jm[1]))
		s.twitch_t = 2.5
		var yk: Array = val("chaos", {}).get("yank_s", [0.6, 1.0])
		s.yank_t = s.rng.randf_range(float(yk[0]), float(yk[1])) * float(rc.get("yank_x", 0.7))
		stats["jinks"] = int(stats.get("jinks", 0)) + 1
	else:
		s.vroll += (1.0 if s.rng.randf() < 0.5 else -1.0) * deg_to_rad(float(rc.get("hover_kick_deg_s", 40.0)))
		stats["flinches"] = int(stats.get("flinches", 0)) + 1


## the wreck the crash lane made: while it falls, look for its landing (crash lane's entry 'falling' true -> false); one more blast there
static func _watch_wreck(p, s: St) -> void:
	var M = load("res://fps/v66/crash/mgr.gd")
	var m = M.get_for(p.surv.game, p.c)
	var w := s.wreck_watch
	w.t = float(w.t) + 1.0 / float(Engine.physics_ticks_per_second)
	if m == null or float(w.t) > 60.0:
		s.wreck_watch = {}
		return
	for e in m.wrecks:
		var n = e.get("node")
		if n == null or not is_instance_valid(n) or not String((n as Node).name).begins_with(String(w.name)):
			continue
		var wp: Vector3 = (n as Node3D).global_position
		var agl := wp.y + float(p.bottom) - Terrain.height_at(wp.x, wp.z)   # the hull's lowest point over the sand
		if agl > 15.0:
			w["fell"] = true
		elif bool(w.get("fell", false)) and agl < 4.0:
			if not _c("nofx"):
				_blast(p, wp, String(val("land_tier", "vehicle")))
				stats.land_blasts = int(stats.land_blasts) + 1
				p.surv.say("SURVDROP %s Cicada %d wreck hit the ground at %s" % [p.surv.mmss(p.surv.clock), int(p.idx), str(wp.round())])
			s.wreck_watch = {}
		elif not bool(w.get("fell", false)) and float(w.t) > 1.0:
			s.wreck_watch = {}   # killed on (or near) the ground: the one blast at the kill
		return


## the crash lane's wreck of this craft (made in the same tick as the kill): its model gets the turn the pilot gave the craft's model (bow to -Z),
## else the wreck lies end for end (the crash lane loads the model file as it is)
static func _turn_wreck(p) -> void:
	if p.c.model == null:
		return
	var want := String("WreckV66_%s_" % String(p.c.name))
	var best: Node3D = null
	for n in p.surv.game.get_children():
		if n is StaticBody3D and String(n.name).begins_with(want):
			best = n   # the newest is last
	if best == null:
		return
	for ch in best.get_children():
		if ch is Node3D and not ch is CollisionShape3D and not ch.has_meta("sd67_turned"):
			(ch as Node3D).rotation.y = (p.c.model as Node3D).rotation.y
			ch.set_meta("sd67_turned", true)
			stats["wrecks_turned"] = int(stats.get("wrecks_turned", 0)) + 1


static func _blast(p, at: Vector3, tier: String) -> void:
	if not ResourceLoader.exists(CFX):
		return
	load(CFX).spawn(p.surv.game, at, tier, absi(int(at.x * 7.0 + at.z * 13.0)) % 100000 + 1, Vector3.UP)


# ---- hook 4: ship_pilot.tick() before the heading: the pilot's line and the gunner ----------------------------------------------------------------------------

static func post(p, dt: float) -> void:
	if not on() or not p.has_meta("sd67"):
		return
	var s := _st(p)
	_fly(p, s, dt)
	s.posted = true
	_gun(p, s, dt)


static func _amp(p, s: St) -> float:
	var ch: Dictionary = val("chaos", {})
	match String(p.state):
		"climb", "lift":   # off the ground: it grows with the height (never a sideways slide at the pad or over the troops it just set down)
			var agl := float(p.pos.y) - (Terrain.height_at(p.pos.x, p.pos.z) - float(p.bottom))
			return float(ch.get("climb_amp", 0.3)) * clampf(agl / 40.0, 0.0, 1.0)
		"cruise":
			var fin := clampf(float(p.s) / maxf(1.0, float(ch.get("fade_in_m", 400.0))), 0.0, 1.0)
			var slow := float(p.cfg.get("slow_from_m", 700.0)) * float(ch.get("fade_out_frac", 0.75))
			var fout := clampf((float(p.L) - float(p.s) - 40.0) / maxf(1.0, slow), 0.0, 1.0)
			return minf(fin, fout)
		"home":
			return clampf((float(p.L) - float(p.s)) / maxf(1.0, float(ch.get("fade_in_m", 400.0))), 0.0, 1.0)
	return 0.0


static func _fly(p, s: St, dt: float) -> void:
	var ch: Dictionary = val("chaos", {})
	var stren := 0.0 if _c("nochaos") else float(ch.get("strength", 1.0))
	var amp := _amp(p, s) * stren
	var st := String(p.state)
	# the leg's direction here (lateral axis = across it)
	if st in ["climb", "cruise", "home", "lift"]:   # also off the ground: the climb's small offset lies on the leg's own axis (a stale axis made a sideways jump at cruise start: SURV-CICADA heading 30.7 deg)
		var a: Vector3 = p._at(float(p.s) - 60.0)
		var b: Vector3 = p._at(float(p.s) + 60.0)
		var tg := Vector3(b.x - a.x, 0.0, b.z - a.z)
		if tg.length() > 0.5:
			tg = tg.normalized()
			var want_perp := Vector3(-tg.z, 0.0, tg.x)
			if s.perp.dot(want_perp) < -0.2:
				want_perp = -want_perp   # the home leg runs the other way: keep the pilot's own side
				s.lat = -s.lat; s.vlat = -s.vlat; s.want_lat = -s.want_lat; s.bias_lat = -s.bias_lat; s.hn = 0
			var ang := s.perp.signed_angle_to(want_perp, Vector3.UP)
			if s.fly_state != st:   # a new leg (cruise or home starts): the axis is set, not turned (a capped turn here read as a 0.3 rad/s turn: a phantom 68 deg bank, v3 run)
				s.perp = want_perp
				s.leg_turn = 0.0
				s.lat = s.off.dot(want_perp); s.vlat = s.off_v.dot(want_perp); s.hn = 0   # the drawn spot stays where it is (no jump)
			else:
				var mx := float(ch.get("perp_turn_rps", 0.3)) * dt
				var turned := clampf(ang, -mx, mx)
				s.perp = s.perp.rotated(Vector3.UP, turned).normalized()
				s.leg_turn = lerpf(s.leg_turn, turned / maxf(dt, 0.0001), minf(1.0, dt / 0.5))
	s.fly_state = st
	# what the pilot wants: his tendency, a slow wander, a twitch now and then
	var tau := maxf(0.5, float(ch.get("lat_tau_s", 6.0)))
	var sq := sqrt(dt)
	s.want_lat += (s.bias_lat * amp - s.want_lat) * dt / tau + float(ch.get("lat_sigma_m", 14.0)) * stren * amp * sq * s.rng.randfn(0.0, 1.0) * sqrt(2.0 / tau)
	var taua := maxf(0.5, float(ch.get("alt_tau_s", 5.0)))
	s.want_alt += (s.bias_alt * amp - s.want_alt) * dt / taua + float(ch.get("alt_sigma_m", 5.0)) * stren * amp * sq * s.rng.randfn(0.0, 1.0) * sqrt(2.0 / taua)
	var owed := st == "cruise" and stren > 0.0 and s.leg_twitches < int(ch.get("twitch_min_per_leg", 0)) and float(p.s) > float(p.L) * float(ch.get("twitch_owed_at", 0.5))
	if amp > 0.5 and (owed or s.rng.randf() < float(ch.get("twitch_per_min", 2.2)) * stren * dt / 60.0):
		if st == "cruise":
			s.leg_twitches += 1
		var tw: Array = ch.get("twitch_m", [35.0, 75.0])
		var side := 1.0 if (s.lat < 0.0) != (s.rng.randf() < 0.25) else -1.0
		s.want_lat = s.lat + side * s.rng.randf_range(float(tw[0]), float(tw[1])) * amp
		s.want_alt += s.rng.randf_range(-12.0, 4.0) * amp
		s.twitch_t = 2.5
		var yk: Array = ch.get("yank_s", [0.6, 1.0])
		s.yank_t = s.rng.randf_range(float(yk[0]), float(yk[1]))
		stats.twitches = int(stats.twitches) + 1
	var lm := float(ch.get("lat_max_m", 90.0)) * amp
	var am := float(ch.get("alt_max_m", 30.0)) * amp
	s.want_lat = clampf(s.want_lat, -lm, lm)
	s.want_alt = clampf(s.want_alt, -am, am)
	# what he sees: himself react_s ago; a stiff, under-damped stick on that (he overshoots and corrects)
	var lag := int(round(s.react / maxf(dt, 0.001)))
	if s.hist.size() != (lag + 1) * 4:
		s.hist.resize((lag + 1) * 4)
		s.hn = 0
		s.hi = 0
	var nslot := lag + 1
	s.hist[s.hi * 4] = s.lat; s.hist[s.hi * 4 + 1] = s.vlat; s.hist[s.hi * 4 + 2] = s.alt; s.hist[s.hi * 4 + 3] = s.valt
	s.hi = (s.hi + 1) % nslot
	s.hn = mini(s.hn + 1, nslot)
	var o := (s.hi if s.hn >= nslot else 0) * 4   # the oldest kept sample (react_s ago once the ring is full)
	var seen_lat: float = s.hist[o]
	var seen_vlat: float = s.hist[o + 1]
	var seen_alt: float = s.hist[o + 2]
	var seen_valt: float = s.hist[o + 3]
	var amax := float(ch.get("accel_twitch_mps2", 15.0)) if s.twitch_t > 0.0 else float(ch.get("accel_max_mps2", 9.0))
	s.twitch_t = maxf(0.0, s.twitch_t - dt)
	s.a_lat = clampf(s.kp * (s.want_lat - seen_lat) - s.kd * seen_vlat, -amax, amax)
	if s.yank_t > 0.0:   # the twitch: he slams the stick toward the new offset, then his late stick takes over (and overcorrects)
		s.a_lat = signf(s.want_lat - s.lat) * amax
		s.yank_t = maxf(0.0, s.yank_t - dt)
	s.a_alt = clampf(float(ch.get("kp_alt", 0.3)) * (s.want_alt - seen_alt) - float(ch.get("kd_alt", 0.4)) * seen_valt, -amax * 0.6, amax * 0.6)
	if amp <= 0.0001:   # settling (approach end, hover, the unload): the pilot brings it back onto the spot (the lag gone: he is careful now)
		s.a_lat = clampf(-1.2 * s.lat - 2.0 * s.vlat, -amax, amax)
		s.a_alt = clampf(-1.2 * s.alt - 2.0 * s.valt, -amax, amax)
	s.vlat += s.a_lat * dt
	s.lat += s.vlat * dt
	s.valt += s.a_alt * dt
	s.alt += s.valt * dt
	# the envelope: never off the spot when it matters (hover, descend, the lift), never into the sand
	var env := 0.0
	match st:
		"cruise", "home", "climb", "lift":
			env = lm + 2.0 if amp > 0.0 else maxf(absf(s.lat) * 0.97, 0.05)
		"hover":
			env = 1.0
		_:
			env = 0.05
	if absf(s.lat) > env:
		s.lat = signf(s.lat) * env
		s.vlat *= 0.5
	var enva := am + 2.0 if (amp > 0.0 and st in ["cruise", "home", "climb", "lift"]) else (1.0 if st == "hover" else 0.05)
	if st in ["cruise", "home", "climb", "lift"] and amp <= 0.0:
		enva = maxf(absf(s.alt) * 0.97, 0.05)
	if absf(s.alt) > enva:
		s.alt = signf(s.alt) * enva
		s.valt *= 0.5
	var floor_y := Terrain.height_at(p.pos.x + s.perp.x * s.lat, p.pos.z + s.perp.z * s.lat) - float(p.bottom) + 4.0
	if st in ["cruise", "home", "climb", "lift"] and float(p.pos.y) + s.alt < floor_y:
		s.alt = floor_y - float(p.pos.y)
		s.valt = maxf(s.valt, 0.0)
	s.off = s.perp * s.lat + Vector3.UP * s.alt
	s.off_v = s.perp * s.vlat + Vector3.UP * s.valt
	# throttle: it wanders around 1 (he speeds up and lags behind); the leg's position moves with it
	var ttau := maxf(0.5, float(ch.get("thr_tau_s", 4.0)))
	s.thr_prev = s.thr
	s.thr_want += (1.0 - s.thr_want) * dt / ttau + float(ch.get("thr_sigma", 0.12)) * stren * amp * sq * s.rng.randfn(0.0, 1.0) * sqrt(2.0 / ttau)
	s.thr_want = clampf(s.thr_want, 0.6, 1.4)
	if s.hurried and st in ["cruise", "home"]:
		s.thr_want = maxf(s.thr_want, float(val("react", {}).get("hurry_thr", 1.35)))
	s.thr = lerpf(s.thr, s.thr_want, minf(1.0, dt / maxf(0.05, float(ch.get("thr_lag_s", 1.5)))))
	if st == "cruise" and amp > 0.0:
		p.s = clampf(float(p.s) + (s.thr - 1.0) * float(p.cfg.get("cruise_mps", 70.0)) * dt, 0.0, float(p.L) - 1.0)
	elif st == "home" and amp > 0.0:
		p.s = clampf(float(p.s) - (s.thr - 1.0) * float(p.cfg.get("cruise_mps", 70.0)) * dt, 0.0, float(p.L))
	var leg_flat := Vector3(p.vel.x, 0.0, p.vel.z).length()
	if leg_flat > 20.0:   # moving along the leg: the craft's travel (and its yaw) includes his drift
		p.vel += s.off_v
	else:                 # climbing / settling straight up: the drift must not swing the bow toward it (the pilot's yaw follows vel above 1 m/s: a 90 deg turn in the climb, SURV-CICADA)
		p.vel += Vector3(0.0, s.off_v.y, 0.0)
	# bank and pitch: what the stick asks (lateral accel + the turn), through a roll that overshoots and comes back (nearly toppling, then level)
	var spd := Vector3(p.vel.x, 0.0, p.vel.z).length()
	var turn_a := s.leg_turn * spd   # the leg's own curve (the offset's turns are already in a_lat; the craft's yaw rate spikes at the leg's joints)
	var want_roll := -atan2(s.a_lat * _side_sign(p, s) - turn_a, 9.8)   # accel to the right banks right (roll < 0); a left turn pulls left
	if amp <= 0.0001:
		s.hover_n += (s.rng.randfn(0.0, 1.0) * deg_to_rad(float(ch.get("hover_roll_deg", 3.5))) - s.hover_n) * minf(1.0, dt * 1.5) * stren
		want_roll = clampf(want_roll, -0.35, 0.35) + s.hover_n
	var top := deg_to_rad(float(ch.get("topple_deg", 68.0)))
	s.vroll += (float(ch.get("roll_k", 9.0)) * (want_roll - s.roll) - float(ch.get("roll_d", 2.6)) * s.vroll) * dt
	s.roll = clampf(s.roll + s.vroll * dt, -top, top)
	var a_long := (s.thr - s.thr_prev) / maxf(dt, 0.0001) * float(p.cfg.get("cruise_mps", 70.0))
	s.pitch = lerpf(s.pitch, clampf(-atan2(a_long, 9.8) * float(ch.get("pitch_k", 0.6)) + s.a_alt * 0.02, -0.4, 0.4), minf(1.0, dt * 3.0))


## + when a positive lateral offset is to the craft's right (the bank leans into the push)
static func _side_sign(p, s: St) -> float:
	var right := Vector3(cos(float(p.yaw)), 0.0, -sin(float(p.yaw)))
	return 1.0 if right.dot(s.perp) >= 0.0 else -1.0


# ---- hook 5: ship_pilot._pose(): the drawn pose ---------------------------------------------------------------------------------------------------------------

## Returns the transform to pose, or null when off (then the pilot's own pose line runs).
static func pose(p):
	if not on() or not p.has_meta("sd67"):
		return null
	var s := _st(p)
	if not s.posted:   # another flier had the craft this tick (the storm run's landing, the launch pose): the pilot's offset and bank die away
		s.lat *= 0.95; s.vlat = 0.0; s.alt *= 0.95; s.valt = 0.0; s.roll *= 0.95; s.vroll = 0.0; s.pitch *= 0.95
		s.off = s.perp * s.lat + Vector3.UP * s.alt
		s.hn = 0
	s.posted = false
	return Transform3D(Basis.from_euler(Vector3(s.pitch, float(p.yaw), s.roll)), p.pos + s.off)


# ---- the gunner -----------------------------------------------------------------------------------------------------------------------------------------------------

static func _gun(p, s: St, dt: float) -> void:
	if _c("nogun") or s.gunner == null or not is_instance_valid(s.gunner):
		return
	var st := String(p.state)
	if not st in ["cruise", "hover", "descend", "open", "unload", "close", "lift", "home"]:
		return
	var g: Dictionary = val("gun", {})
	var game = p.surv.game
	var d = game.get("soldiers")
	if d == null or not d.has_method("fire_shot"):
		return
	_track_bolts(p, s, d)
	var mz := _muzzle(p, s)
	s.retarget -= dt
	if s.retarget <= 0.0 or (s.tgt != null and not is_instance_valid(s.tgt)):
		s.retarget = float(g.get("retarget_s", 1.5)) * s.rng.randf_range(0.7, 1.3)
		_pick(p, s, mz, g, d)
	if s.tgt_kind == "":
		s.burst_left = 0
		return
	var tp := _tpos(p, s)
	if s.contact_t < 0.0:
		s.contact_t = float(p.surv.clock)
		stats.contacts = int(stats.contacts) + 1
	# the turret turns to it (the drawn chin turret; its limits)
	var aim := tp + _tvel(p, s) * (mz.distance_to(tp) / maxf(1.0, float(g.get("speed_mps", 120.0))))
	if not _turn(p, s, aim, g):
		return
	s.cool -= dt
	if s.cool > 0.0:
		return
	if s.burst_left <= 0:
		var br: Array = g.get("burst", [4, 7])
		s.burst_left = s.rng.randi_range(int(br[0]), int(br[1]))
		stats.bursts = int(stats.bursts) + 1
	mz = _muzzle(p, s)
	var dir := (aim - mz).normalized()
	var sp := deg_to_rad(float(g.get("spread_deg", 1.4)))
	var up := Vector3.UP if absf(dir.y) < 0.95 else Vector3.RIGHT
	var r1 := dir.cross(up).normalized()
	var r2 := r1.cross(dir).normalized()
	dir = (dir + r1 * tan(s.rng.randfn(0.0, sp)) + r2 * tan(s.rng.randfn(0.0, sp))).normalized()
	s.gunner.muzzle = mz
	s.gunner.global_position = mz
	# nodmg (gauge-only red, Claude2 L0): the bolt carries 0 damage (the DROP-PLAYER red)
	d.fire_shot(s.gunner, mz, dir, {"kind": "bolt", "gun": String(g.get("gun", "plasma_pistol")), "heavy": bool(g.get("heavy", true)), "damage": 0.0 if _c("nodmg") else float(g.get("damage", 28.0)),
		"speed": float(g.get("speed_mps", 120.0)), "life": float(g.get("life_s", 7.0)), "colour": String(g.get("colour", "9ccfff")), "aim": aim, "target": -1})
	_cannon_fx(p, s, g, d, mz, dir)
	if not d.bolts.is_empty() and (d.bolts.back() as Dictionary).get("shooter") == s.gunner:
		s.live_bolts.append([d.bolts.back(), s.tgt_kind, s.tgt, tp])
	stats.shots = int(stats.shots) + 1
	stats.shots_at[s.tgt_kind] = int((stats.shots_at as Dictionary).get(s.tgt_kind, 0)) + 1
	if not s.shot_since_contact:
		s.shot_since_contact = true
		(stats.first_shot_after_contact_s as Array).append(snappedf(float(p.surv.clock) - s.contact_t, 0.01))
	shot_log.append([snappedf(float(p.surv.clock), 0.01), int(p.idx), s.tgt_kind, tp, mz, aim])
	if shot_log.size() > 400:
		shot_log.pop_front()
	if s.tgt_kind == "command":   # Firebase Command has no hit body: the bolt lands on it after its flight time
		var fly := mz.distance_to(tp) / maxf(1.0, float(g.get("speed_mps", 120.0)))
		var dmg := float(g.get("damage", 28.0)) * float(g.get("command_damage_mult", 1.0))
		var tree: SceneTree = game.get_tree()
		var sv = p.surv
		tree.create_timer(fly, false, true).timeout.connect(func():
			if is_instance_valid(sv) and not bool(sv.lost):
				load("res://fps/v67/survival/survend.gd").damage(sv.game, dmg, "Cicada plasma")
				stats.command_hits = int(stats.command_hits) + 1)
	s.mi += 1
	s.burst_left -= 1
	if s.burst_left <= 0:
		var ps: Array = g.get("pause_s", [1.2, 2.6])
		s.cool = s.rng.randf_range(float(ps[0]), float(ps[1]))
	else:
		s.cool = 1.0 / maxf(0.1, float(g.get("rate_hz", 3.0)))


## presentation only: the bolt the director just made is drawn bolt_scale times bigger (a cannon, not a pistol), a flash at the muzzle, and the shot
## on the gunner's own voice (the soldiers' gun voices stop at 140 m; a Cicada fires from 300-650 m)
static func _cannon_fx(p, s: St, g: Dictionary, d, mz: Vector3, dir: Vector3) -> void:
	var k := float(g.get("bolt_scale", 3.0))
	if k != 1.0 and not d.bolts.is_empty():
		var b: Dictionary = d.bolts.back()
		if b.get("shooter") == s.gunner and b.get("node") is Node3D:
			(b.node as Node3D).scale = Vector3.ONE * k
	var fx = p.surv.game.get("fx")
	if fx != null:
		fx.stamp("plasma_muzzle", mz + dir * 0.6, float(g.get("flash_m", 2.2)), 0.09, Color(0.6, 0.8, 1.0, 0.95))
	var path := String(g.get("sound", ""))
	if path == "" or not ResourceLoader.exists(path) or DisplayServer.get_name() == "headless":
		return
	if s.snd == null or not is_instance_valid(s.snd):
		s.snd = AudioStreamPlayer3D.new()
		s.snd.name = "SurvDropGunVoice"
		s.snd.bus = "Effects"
		s.snd.unit_size = float(g.get("sound_unit_m", 40.0))
		s.snd.max_distance = float(g.get("sound_max_m", 1400.0))
		s.snd.stream = load(path)
		s.gunner.add_child(s.snd)
	s.snd.volume_db = float(g.get("sound_db", -2.0))
	s.snd.pitch_scale = 0.9 + 0.08 * float(s.mi % 3)
	s.snd.play()


## each tick while the gun runs: our bolts that left the director's list with life left struck something at (about) their last point
static func _track_bolts(p, s: St, d) -> void:
	for i in range(s.live_bolts.size() - 1, -1, -1):
		var e: Array = s.live_bolts[i]
		var b: Dictionary = e[0]
		var nd = b.get("node")
		if nd != null and is_instance_valid(nd) and not (nd as Node).is_queued_for_deletion():
			continue
		s.live_bolts.remove_at(i)
		if float(b.get("life", 0.0)) <= 0.0:
			stats["bolts_expired"] = int(stats.get("bolts_expired", 0)) + 1
			continue
		var tp: Vector3 = e[3]
		if String(e[1]) in ["player", "marine"] and e[2] != null and is_instance_valid(e[2]):
			tp = (e[2] as Node3D).global_position + Vector3(0.0, 1.0, 0.0)
		var miss := (b.pos as Vector3).distance_to(tp)
		stats["impacts"] = int(stats.get("impacts", 0)) + 1
		var near_team := "none"
		var nd2 := 6.25
		for o in d.soldiers:
			if o == null or not is_instance_valid(o) or not bool(o.alive):
				continue
			var dd := ((o as Node3D).global_position + Vector3(0.0, 1.0, 0.0)).distance_squared_to(b.pos as Vector3)
			if dd < nd2:
				nd2 = dd
				near_team = String(o.team)
		if not stats.has("impact_near_team"):
			stats["impact_near_team"] = {}
		stats.impact_near_team[near_team] = int(stats.impact_near_team.get(near_team, 0)) + 1
		if miss <= 4.0:
			stats["impacts_on_target"] = int(stats.get("impacts_on_target", 0)) + 1
			var k := "on_" + String(e[1])
			stats[k] = int(stats.get(k, 0)) + 1
		stats["impact_miss_min"] = minf(float(stats.get("impact_miss_min", INF)), miss)
		var pl = p.surv.game.get("player") if p.surv.game != null else null
		if pl != null and is_instance_valid(pl) and (b.pos as Vector3).distance_to((pl as Node3D).global_position + Vector3(0.0, 0.9, 0.0)) <= 3.0:
			stats["player_strikes"] = int(stats.get("player_strikes", 0)) + 1


static func _muzzle(p, s: St) -> Vector3:
	if not s.muzzles.is_empty():
		var n = s.muzzles[s.mi % s.muzzles.size()]
		if n != null and is_instance_valid(n):
			return (n as Node3D).global_position
	return (p.c as Node3D).global_transform * Vector3(0.0, float(p.bottom) + 1.5, -float(p.len_z) * 0.45)


## turn the chin turret toward the aim; false when the aim is outside its arc (no shot)
static func _turn(p, s: St, aim: Vector3, g: Dictionary) -> bool:
	var xf: Transform3D = (p.c as Node3D).global_transform
	var loc := xf.affine_inverse() * aim - xf.affine_inverse() * _muzzle(p, s)
	var yaw_c := atan2(-loc.x, -loc.z)        # the craft's bow is -Z
	var flat := Vector2(loc.x, loc.z).length()
	var pit := atan2(loc.y, flat)
	var ym := deg_to_rad(float(g.get("yaw_max_deg", 110.0)))
	var ok := absf(yaw_c) <= ym and pit >= deg_to_rad(float(g.get("pitch_min_deg", -85.0))) and pit <= deg_to_rad(float(g.get("pitch_max_deg", 20.0)))
	if s.turret != null and is_instance_valid(s.turret):
		var tpar: Node3D = s.turret.get_parent_node_3d()
		if tpar != null:
			var l2: Vector3 = tpar.global_transform.affine_inverse() * aim - tpar.global_transform.affine_inverse() * s.turret.global_position
			var want := atan2(l2.x, l2.z)   # the model's bow is +Z inside the model (turned 180 on the craft)
			want = clampf(wrapf(want - s.turret_rest.y, -PI, PI), -ym, ym) + s.turret_rest.y
			s.turret.rotation.y = rotate_toward(s.turret.rotation.y, want, 2.5 / float(Engine.physics_ticks_per_second))
	return ok


static func _pick(p, s: St, mz: Vector3, g: Dictionary, d) -> void:
	var game = p.surv.game
	var R := float(g.get("range_m", 650.0))
	var best := INF
	var bk := ""
	var bo: Object = null
	var bp := Vector3.ZERO
	var space: PhysicsDirectSpaceState3D = (p.c as Node3D).get_world_3d().direct_space_state
	var ex: Array[RID] = [(p.c as CollisionObject3D).get_rid()]
	var cands: Array = []
	var pl = game.get("player")
	var vit = game.get("vitals")
	if pl != null and is_instance_valid(pl) and (vit == null or float(vit.get("health")) > 0.0) and not _c("noplayer"):   # noplayer / nomarine: gauge-only controls
		var pp := _player_pos(game)
		cands.append(["player", pl, pp, 1.0 / maxf(0.1, float(g.get("prefer_player", 1.6)))])
	var n := 0
	for o in d.soldiers:
		if o == null or not is_instance_valid(o) or not bool(o.alive) or String(o.team) != "unsc" or _c("nomarine"):
			continue
		var op: Vector3 = (o as Node3D).global_position + Vector3(0.0, 1.0, 0.0)
		if op.distance_squared_to(mz) > R * R:
			continue
		cands.append(["marine", o, op, 1.0])
		n += 1
	var se = p.surv.get_node_or_null("SurvEnd")
	if se != null:
		cands.append(["command", se, (se.get("at") as Vector3) + Vector3(0.0, 4.0, 0.0), float(g.get("command_weight", 1.8))])
	for c in cands:
		var cp: Vector3 = c[2]
		var dist := cp.distance_to(mz)
		if dist > R:
			continue
		var score := dist * float(c[3]) * s.rng.randf_range(0.75, 1.25)
		if score >= best:
			continue
		var q := PhysicsRayQueryParameters3D.create(mz, cp, 1, ex)
		var h := space.intersect_ray(q)
		if not h.is_empty() and String(c[0]) != "command":
			continue
		if not h.is_empty() and String(c[0]) == "command" and (h.position as Vector3).distance_to(cp) > 30.0:
			continue
		best = score
		bk = String(c[0])
		bo = c[1]
		bp = cp
	s.tgt_kind = bk
	s.tgt = bo
	s.tgt_pos = bp


static func _player_pos(game) -> Vector3:
	var pos = game.get("possession")
	if pos != null and pos.get("seat") != null and is_instance_valid(pos.seat) and pos.seat is Node3D:
		return (pos.seat as Node3D).global_position + Vector3(0.0, 1.0, 0.0)
	return (game.player as Node3D).global_position + Vector3(0.0, 1.0, 0.0)


static func _tpos(p, s: St) -> Vector3:
	match s.tgt_kind:
		"player":
			return _player_pos(p.surv.game)
		"marine":
			if s.tgt != null and is_instance_valid(s.tgt):
				return (s.tgt as Node3D).global_position + Vector3(0.0, 1.0, 0.0)
	return s.tgt_pos


static func _tvel(p, s: St) -> Vector3:
	if s.tgt != null and is_instance_valid(s.tgt) and s.tgt_kind != "command":
		var v = s.tgt.get("velocity")
		if v is Vector3:
			return v
	return Vector3.ZERO
