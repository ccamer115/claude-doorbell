## V66 ENGDMG (switch enginedmg_v66, data/v66/enginedmg.json): engines that are hit, sputter, blow out and get repaired, and a cockpit with its own armour.
## Everything here is fiction (a video game).
## Costa 1 Dec 19:13Z: "each vehicle has specific hitboxes that do something ... the drawbridge would have hitboxes on its rear engines and front engines and
## cockpit ... Shoot the cockpit and go through its small health pool and you can start damaging the player. Hit the engines enough, which would be weaker then
## general hull, and it will blow out ... each engine gives a set amount of thrust based on the mode it's in, and taking it out removed that thrust ... lose the back
## left engine and you lose the thrust on your back left and your vehicle becomes much harder to stay in the air. Lose two and you will spiral based on which you lose."
## Costa 1 Dec 19:26Z: no spare thrust; a repair ability "like Star Wars Battlefront ... once every few mins and it repairs a damaged engine in 5 seconds. So you
## just have to survive for 5 seconds without crashing. We can also balance it by making the engine hitbox smaller or giving it more health."
##
## The model (numbers per craft in the data; the Drawbridge = actor pelican is the prototype):
##   HITBOXES  each engine and the cockpit get their own box shape on the craft (meta dmgzone_v66 = "eng66:<id>" | "cockpit66"), a few cm proud of the hull piece
##             under them so a round on the pod meets the engine first. AirDmg.zone_of reads them like any zone; the V66 rule's "engine_*" instant disable never sees
##             these names. With the switch OFF no box is added and nothing here runs.
##   DAMAGE    an engine hit takes the hit off the engine (hp) and engine_hull_x of it off the hull; the cockpit's armour soaks its hits, then pilot_x of each hit reaches
##             the seated pilot; a splash with a known centre wears the engines inside splash_engine_m.
##   THRUST    each engine gives `share` of the thrust in both modes. Its factor a: 1 healthy, coughing below sputter.below_frac, 0 when out.
##             HOVER: lift (g) = tw x sum(share x a). The lost thrust's moment about the thrust centre tips the hull toward the dead engine; the hover hold trims up to
##             hold_roll / hold_pitch of it (costing lift) and leans the hull a little that way (the tilted lift drifts the craft toward the dead side: fight it
##             with A/D, W/S); what it cannot trim turns the hull and keeps turning (two out on one side rolls it over). Climb, strafe and drive authority scale with
##             what is left. FLIGHT: top speed and acceleration scale with sum(share x a); off-centre thrust yaws and rolls the nose toward the dead side.
##             No assist is added: the hold and the authority are the craft's existing hover hold with fewer engines behind it (flight-no-assists rule).
##   GOING DOWN all engines out, a hover upset past upset_disable_deg, or hover lift under disable_lift for disable_after_s: AirDmg.disable() with the dead side
##             jammed, and the V66 dead stick and survivable crash landing take it from there.
##   REPAIR    the repair key (R) while flying: the worst engine (out first) comes back whole after duration_s; cooldown_s from the press.
##   FEEDBACK  smoke while coughing, fire and smoke while out, a burst at the blowout, an engine line on the pilot HUD and a message on each event.
## Hooks (one line each): controller.gd setup() attach, tick() pre after DROPMODE's pre_tick and post after each tick_*; airdmg.gd _damage on_hit; hud.gd hud_line.
## Views (Rule 10): the first-person game only. Nothing under sim/ reads this.
extends RefCounted

const L := preload("res://fps/v66/enginedmg/loader.gd")
const AirDmg := preload("res://fps/v66/crash/airdmg.gd")
const E2 := preload("res://fps/v68/engdmg2/engdmg2.gd")   # V68 ENGDMG v2 (engdmg2_v68): recover mid-fall, nothing immune; every call behind E2.* checks (OFF = F1 / delta 2 exactly)
const HoverTrimV68 := preload("res://fps/v68/hovertrim/hovertrim.gd")   # V68 HOVERTRIM (hovertrim_v68): a healthy craft is in trim, whatever its engine layout
const F := preload("res://fps/v67/flightdmg/flightdmg.gd")   # V67 F1 (flightdmg_v67): the 1 Dec rulings; every call below is behind F.on() (OFF = delta 2 exactly)
static var _auto: Dictionary = {}   ## V67 F1: actor -> its row from its engine count
const G := 9.8

## gauge controls only (tests/v66/enginedmg/test_enginedmg.gd); never set in the game
static var control_no_thrust := false     ## a dead engine keeps its thrust (the THRUST red control)
static var control_no_hold := false       ## the hover hold trims nothing (every lost moment turns the hull)
static var control_no_repair := false     ## the repair finishes but restores nothing
static var control_assist := false     ## V67 F1 gauge red only: ENGDMG's hover hold and post-repair level-out back on under F1 (the no-assists gauge must go red)
static var control_no_pilot_roll := false ## A/D push no roll moment (the FIGHT red control: the pilot cannot fight the bank)


static func on() -> bool:
	return L.on()


static func row(c) -> Dictionary:
	var id := String(c.get("actor_id")) if c.get("actor_id") != null else ""
	var r := L.craft(id)
	if r.is_empty() and F.on():   # V67 F1: every flyable craft, by its own engine count
		if not _auto.has(id):
			_auto[id] = F.auto_row(id)
		r = _auto[id]
	return r


static func has(c) -> bool:
	return c != null and is_instance_valid(c) and (c as Object).has_meta("eng66")


static func st(c) -> Dictionary:
	return (c as Object).get_meta("eng66")


# ---- attach: the boxes --------------------------------------------------------------------------------------------------------------------------------------------

## controller.gd setup(): give a craft with an engine row its engine and cockpit boxes and its state. Nothing with the switch off or no row.
static func attach(c) -> void:
	if not on() or c == null:
		return
	var r := row(c)
	if r.is_empty() or (r.get("engines", []) as Array).is_empty():
		return
	var drop := float(c.get("sit_drop")) if c.get("sit_drop") != null else 0.0
	var engines: Array = []
	var cg := Vector2.ZERO
	var total := 0.0
	for e in r.engines:
		var p := Vector3(float(e.pos[0]), float(e.pos[1]) - drop, float(e.pos[2]))
		var node := _box(c, "Eng66_" + String(e.id), p, e.box, "eng66:" + String(e.id))
		var sh := float(e.get("share", 0.25))
		engines.append({"id": String(e.id), "label": String(e.get("label", String(e.id).to_upper())), "side": String(e.get("side", "left" if p.x < 0.0 else "right")),
			"pos": p, "hp": float(e.get("hp", 250.0)), "max": float(e.get("hp", 250.0)), "share": sh, "out": false, "a": 1.0, "node": node,
			"cough": false, "fx_s": 0.0, "fx_f": 0.0, "n": 0, "outs": 0, "fade": 1.0, "a_blow": 1.0})
		cg += Vector2(p.x, p.z) * sh
		total += sh
	load("res://fps/v68/airbal/airbal.gd").engine_hp(String(c.get("actor_id")), engines)   # V68 AIRBAL (airbal_v68): per-engine hp of the MAD craft (OFF or no row: the row's / auto hp)
	cg /= maxf(total, 0.0001)
	var mp: Dictionary = {}
	if F.on():   # V67 F1: the centre of mass and inertia from the model; the thrust split solved from it (a healthy craft makes no net torque); the repair key K
		mp = F.mass_props(c, engines)
		var w := F.balance(engines, mp.com)
		for k in engines.size():
			engines[k].share = float(w[k])
		total = 1.0
		cg = Vector2((mp.com as Vector3).x, (mp.com as Vector3).z)
		F.repair_action()
		if not F.logged.has(String(c.get("actor_id"))):
			F.logged[String(c.get("actor_id"))] = true
			print(mp.log + " · thrust split " + ", ".join(engines.map(func(e): return "%s %.3f" % [e.label, e.share])))
	var ck: Dictionary = r.get("cockpit", {})
	var cnode = null
	if not ck.is_empty():
		var cp := Vector3(float(ck.pos[0]), float(ck.pos[1]) - drop, float(ck.pos[2]))
		cnode = _box(c, "Cockpit66", cp, ck.box, "cockpit66")
	(c as Object).set_meta("eng66", {"engines": engines, "cg": cg, "share_total": total,
		"armour": float(ck.get("armour_hp", 0.0)), "armour_max": float(ck.get("armour_hp", 0.0)), "cockpit_node": cnode, "breached": false,
		"rep_t": 0.0, "rep_target": -1, "rep_cd": 0.0, "repairs": 0, "rep_was": false,
		"mode": "", "lean_r": 0.0, "lean_p": 0.0, "up_r": 0.0, "up_p": 0.0, "w_r": 0.0, "w_p": 0.0, "applied_r": 0.0, "applied_p": 0.0,
		"f_lift": 1.0, "f_eff": 1.0, "f_fwd": 1.0, "res_r": 0.0, "res_p": 0.0, "trim_r": 0.0, "trim_p": 0.0, "under_t": 0.0, "t": 0.0,
		"saved": {}, "saved_dict": null, "mx": 0.0, "damaged": false, "v_prev": Vector3.ZERO, "touch": {}, "lp_off": 0.0, "yaw_m": 0.0, "pull_yaw": 0.0, "cr_ref": null, "pilot_taken": 0.0, "events": [], "why_down": ""})
	if not mp.is_empty():
		var s: Dictionary = (c as Object).get_meta("eng66")
		s.com = mp.com; s.mass = mp.mass; s.inertia = mp.inertia; s.gyr_roll = mp.gyr_roll; s.gyr_pitch = mp.gyr_pitch
		s.tau0 = F.torque(c, s, L.mode_num(r, "hover", "tw", 1.4))
		s.unbal = (s.tau0 as Vector3).length() > 0.01


static func _box(c, nm: String, p: Vector3, size, zone: String) -> CollisionShape3D:
	var cs := CollisionShape3D.new()
	cs.name = nm
	var b := BoxShape3D.new()
	b.size = Vector3(float(size[0]), float(size[1]), float(size[2]))
	cs.shape = b
	cs.position = p
	cs.set_meta("dmgzone_v66", zone)
	(c as Node).add_child(cs)
	return cs


## The pad replacement and F5 (AirDmg.repair drops the hull pool): the engines come back whole too.
static func _sync_reset(c, s: Dictionary) -> void:
	if s.cr_ref == null:
		return
	if (c as Object).has_meta("cr66") and is_same((c as Object).get_meta("cr66"), s.cr_ref):
		return
	for e in s.engines:
		e.hp = float(e.max)
		e.out = false
		e.a = 1.0
		e.cough = false
	s.armour = float(s.armour_max)
	s.breached = false
	s.rep_t = 0.0
	s.rep_target = -1
	s.rep_cd = 0.0
	s.up_r = 0.0; s.up_p = 0.0; s.w_r = 0.0; s.w_p = 0.0; s.lean_r = 0.0; s.lean_p = 0.0; s.applied_r = 0.0; s.applied_p = 0.0; s.under_t = 0.0
	s.cr_ref = null
	_event(s, "reset")


static func _event(s: Dictionary, what: String) -> void:
	(s.events as Array).append({"t": float(s.t), "what": what})
	if (s.events as Array).size() > 64:
		(s.events as Array).pop_front()


static func _say(game, c, text: String) -> void:
	if game != null and game.get("possession") != null and game.possession.seat == c:
		game.possession.message = text


static func _game(c):
	if (c as Object).has_meta("cr66_game"):
		return (c as Object).get_meta("cr66_game")
	return (c as Node).get_parent()


# ---- damage (airdmg.gd _damage) -------------------------------------------------------------------------------------------------------------------------------------

## A hit the craft's pool has already accepted (team rule passed). Returns what the HULL takes.
static func on_hit(game, c, take: float, zone: String, at_local: Vector3, src: Dictionary) -> float:
	if not on() or not has(c) or take <= 0.0:
		return take
	var s := st(c)
	_sync_reset(c, s)
	s.cr_ref = (c as Object).get_meta("cr66") if (c as Object).has_meta("cr66") else null
	var r := row(c)
	if zone.begins_with("eng66:"):
		var id := zone.trim_prefix("eng66:")
		var hull_x := float(r.get("engine_hull_x", 0.5))
		var ei := 0
		for e in s.engines:
			if String(e.id) == id:
				var h2 := E2.engine_round(s, e, ei, take, hull_x)   # V68 ENGDMG v2: a dead pod soaks nothing; the engine under repair still takes hits (-1 = the old rule)
				if h2 >= 0.0:
					return h2
				_hurt_engine(game, c, s, e, take, src)
			ei += 1
		return take * hull_x
	if zone == "cockpit66":
		var ck: Dictionary = r.get("cockpit", {})
		var soak := minf(float(s.armour), take)
		s.armour = float(s.armour) - soak
		var through := take - soak
		if float(s.armour) <= 0.0 and not bool(s.breached):
			s.breached = true
			_event(s, "cockpit_breached")
			_say(game, c, "COCKPIT ARMOUR GONE · the next hits reach you")
		if through > 0.0 and AirDmg._seated_player(game, c) and String(src.get("team", "")) != "unsc":
			var hurt := through * float(ck.get("pilot_x", 0.5))
			s.pilot_taken = float(s.pilot_taken) + hurt
			preload("res://fps/combat/damage.gd").player_hit(game, hurt, String(src.get("label", "Hit")) + " · cockpit", "seated", "heavy")   # Step 6f-2
		elif soak > 0.0:
			_say(game, c, "%s · cockpit armour %d%%" % [String(src.get("label", "Hit")), ceili(100.0 * float(s.armour) / maxf(1.0, float(s.armour_max)))])
		return take * float(ck.get("hull_x", 0.5))
	if zone == "" and at_local.is_finite():   # a burst with a known centre: the engines inside the radius wear by distance
		var rad := float(r.get("splash_engine_m", 4.0))
		for e in s.engines:
			var d := (e.pos as Vector3).distance_to(at_local)
			if d < rad:
				_hurt_engine(game, c, s, e, take * (1.0 - d / rad), src)
	return take


static func _hurt_engine(game, c, s: Dictionary, e: Dictionary, take: float, src: Dictionary) -> void:
	if bool(e.out):
		return
	e.hp = maxf(0.0, float(e.hp) - take)
	var below := float(L.value("sputter", "below_frac", 0.35)) * float(e.max)
	if float(e.hp) > 0.0 and float(e.hp) <= below and not bool(e.cough):
		e.cough = true
		_event(s, "sputter:" + String(e.id))
		_say(game, c, "ENGINE %s FAILING · %d%%" % [String(e.label), ceili(100.0 * float(e.hp) / float(e.max))])
	if float(e.hp) <= 0.0:
		_blowout(game, c, s, e, src)


static func _blowout(game, c, s: Dictionary, e: Dictionary, src: Dictionary) -> void:
	e.out = true
	e.cough = false
	if F.on():   # V67 F1: it burns and fades from what it had (pre ramps it down over fade_s)
		e.a_blow = float(e.a)
		e.fade = 1.0
	else:
		e.a = 0.0
	e.outs = int(e.outs) + 1
	_event(s, "out:" + String(e.id))
	var fx = game.get("fx") if game != null else null
	if fx != null:
		var at: Vector3 = (c as Node3D).to_global(e.pos)
		for i in int(L.value("fx", "blowout_flashes", 6)):
			fx.stamp("pd_muzzle", at, 2.2 + 0.4 * i, 0.5 + 0.08 * i, Color(1.0, 0.6, 0.2, 0.95), Vector3(randf_range(-4, 4), 3.0 + i, randf_range(-4, 4)), 1.6, float(i))
		fx.stamp("smoke", at, 3.0, 2.5, Color(0.25, 0.23, 0.22, 0.7), Vector3.UP * 3.0, 2.4, 0.0)
		if fx.has_method("flash_light"):
			fx.flash_light(at, Color(1.0, 0.55, 0.2), 30.0, 6.0, 0.35)
	var alive := 0
	for x in s.engines:
		if not bool(x.out):
			alive += 1
	if alive == 0:
		_go_down(game, c, s, "all engines out", src)
		return
	_say(game, c, "ENGINE OUT · %s · %s" % [String(e.label), _repair_word(s)])


static func _repair_word(s: Dictionary) -> String:
	var key := F.repair_key() if F.on() else String(L.value("repair", "key_label", "R"))
	if float(s.rep_t) > 0.0:
		return "REPAIRING %.1f s" % float(s.rep_t)
	if float(s.rep_cd) > 0.0:
		return "repair in %d:%02d" % [int(s.rep_cd) / 60, int(s.rep_cd) % 60]
	return "%s REPAIR" % key


## Disabled with the dead side jammed: the V66 dead stick and crash landing from here. The zone "engine_<l|r>" also lets V66 HULLDMG tear that side's engine off.
static func _go_down(game, c, s: Dictionary, why: String, src: Dictionary) -> void:
	if AirDmg.state(c) != "ok":
		return
	var left := 0.0
	var right := 0.0
	for e in s.engines:
		var lost := float(e.share) * (1.0 - float(e.a))
		if (e.pos as Vector3).x < 0.0:
			left += lost
		else:
			right += lost
	s.why_down = why
	s.down_by_eng = true   # V68 ENGDMG v2: Disabled by its engines (a repair may still bring it back: E2.down_tick)
	_event(s, "down:" + why)
	AirDmg.st(c)   # the pool exists before disable() reads it
	AirDmg.disable(game, c, E2.down_zone(left >= right) if E2.on() else ("engine_l" if left >= right else "engine_r"), src if not src.is_empty() else {"team": "", "id": -1, "label": "Engine failure"})


# ---- the tick (controller.gd tick) ----------------------------------------------------------------------------------------------------------------------------------

## Before the hover / flight tick: the repair key, the engines' thrust factors, and the craft's authority cut to what its engines can give.
static func pre(c, dt: float, cmd: Dictionary) -> Dictionary:
	if not on() or not has(c):
		return cmd
	var s := st(c)
	_sync_reset(c, s)
	s.t = float(s.t) + dt
	if bool(s.get("e2_cd_ticked", false)):
		s.e2_cd_ticked = false   # V68 ENGDMG v2: down_tick already counted this tick's recharge (the craft came back this tick)
	else:
		s.rep_cd = maxf(0.0, float(s.rep_cd) - dt)
	var game = _game(c)
	# the repair key: the seated pilot's own key press (K: the engine_repair action)
	var act := repair_action_name()
	var pressed := bool(cmd.get("repair", false))
	if not pressed and bool(c.get("occupied")) and InputMap.has_action(act):
		pressed = Input.is_action_pressed(act) and not bool(s.rep_was)
		s.rep_was = Input.is_action_pressed(act)
	if pressed:
		start_repair(game, c)
	if float(s.rep_t) > 0.0:
		s.rep_t = maxf(0.0, float(s.rep_t) - dt)
		if float(s.rep_t) <= 0.0:
			_finish_repair(game, c, s)
	# thrust factors
	var hz := float(L.value("sputter", "cough_hz", 2.2))
	var depth := float(L.value("sputter", "depth", 0.45))
	var damaged := false
	var i := 0
	for e in s.engines:
		if bool(e.out) and not control_no_thrust:
			e.a = (load("res://fps/v68/rotorspool/rotorspool.gd").spool_a(e, dt) if load("res://fps/v68/rotorspool/rotorspool.gd").wants(c) else F.fade_a(e, dt)) if F.on() else 0.0   # V68 ROTORSPOOL (rotorspool_v68): a hover craft's hit rotor winds down to a share (off: F1 fade as before)
		elif bool(e.cough) and not control_no_thrust:
			e.a = 1.0 - depth * (1.0 if fmod(float(s.t) * hz + 0.37 * i, 1.0) < 0.3 else 0.0)
		else:
			e.a = 1.0
		if float(e.a) < 1.0:
			damaged = true
		i += 1
	s.mx = float((cmd.get("move", Vector2.ZERO) as Vector2).x) if bool(c.get("occupied")) else 0.0
	if F.on() and not control_no_pilot_roll and (damaged or absf(float(s.up_r)) > 0.0001) and String(s.mode) != "flight":
		F.differential(s, float(s.mx))   # V67 F1 (no assists): the pilot's A/D throttle the engines on one side down; that, and nothing else, rolls it back
		damaged = damaged or absf(float(s.mx)) > 0.01
	s.damaged = damaged
	s.v_prev = c.velocity
	var mode := "flight" if c.plane_mode() else "hover"
	if String(s.mode) != mode:
		s.mode = mode   # a mode change: the hull keeps its pose; HOVER's level-in (DROPMODE) or the pilot's roll takes it from there
		s.up_r = 0.0; s.up_p = 0.0; s.w_r = 0.0; s.w_p = 0.0; s.lean_r = 0.0; s.lean_p = 0.0; s.applied_r = 0.0; s.applied_p = 0.0
	if not damaged and not bool(s.get("unbal", false)) and absf(float(s.applied_r)) < 0.0001 and absf(float(s.applied_p)) < 0.0001 and absf(float(s.up_r)) < 0.0001:
		s.f_lift = float(_hv(c, "tw", 1.4)); s.f_eff = s.f_lift; s.f_fwd = 1.0; s.res_r = 0.0; s.res_p = 0.0; s.trim_r = 0.0; s.trim_p = 0.0; s.yaw_m = 0.0
		s.under_t = 0.0
		return cmd
	_solve(c, s, mode)
	# authority: the engines left push the existing controller's numbers down for this tick (put back in post)
	var t: Dictionary = c.tuning
	s.saved_dict = t
	var sv: Dictionary = {}
	if mode == "hover":
		var tw := float(_hv(c, "tw", 1.4))
		var tilt := _tilt_cos(c)
		var vert_auth := clampf((float(s.f_eff) * tilt - 1.0) / maxf(tw - 1.0, 0.01), 0.0, 1.0)
		var move_auth := clampf(float(s.f_eff) / tw, 0.0, 1.0)
		for k in ["verticalAcceleration", "vertical"]:
			if t.has(k):
				sv[k] = t[k]
				t[k] = float(t[k]) * vert_auth
		# the pilot's own stick gets what the engines left; hands off, the hold is busy trimming the dead engine and only holds hold_hands_off_x of that
		var mv: Vector2 = cmd.get("move", Vector2.ZERO)
		var off_x := float(_hv(c, "hold_hands_off_x", 0.35))
		for k in ["strafeAcceleration", "hoverAcceleration", "hoverBoostAcceleration", "hoverDeceleration"]:
			if t.has(k):
				sv[k] = t[k]
				var stick := absf(mv.x) > 0.1 if k == "strafeAcceleration" else absf(mv.y) > 0.1
				t[k] = float(t[k]) * move_auth * (1.0 if stick else off_x)
	else:
		for k in ["maximum", "boostMaximum", "acceleration", "boostAcceleration"]:
			if t.has(k):
				sv[k] = t[k]
				t[k] = float(t[k]) * maxf(float(s.f_fwd), 0.05)
	s.saved = sv
	s.lp_off = float(s.applied_p) if mode == "hover" else 0.0
	c.look_pitch = float(c.look_pitch) + float(s.lp_off)   # the hover hold's pitch target carries the lean for this tick (taken off again in post: the pilot's own look stays his)
	return cmd


## DROPMODE's hover level-out leaves the roll alone while the engines model holds one (a dead engine's lean or upset, and its way back to level after a repair).
static func holds_roll(c) -> bool:
	return on() and has(c) and String(st(c).mode) == "hover" and (absf(float(st(c).applied_r)) > 0.0001 or absf(float(st(c).up_r)) > 0.0001)


static func _hv(c, key: String, d: float) -> float:
	return L.mode_num(row(c), "hover", key, d)


static func _fv(c, key: String, d: float) -> float:
	return L.mode_num(row(c), "flight", key, d)


static func _tilt_cos(c) -> float:
	return maxf((c as Node3D).global_basis.y.normalized().dot(Vector3.UP), 0.05)


## The thrust left, its moment about the thrust centre, what the hover hold trims and what it cannot.
static func _solve(c, s: Dictionary, mode: String) -> void:
	var cg: Vector2 = s.cg
	var tw := float(_hv(c, "tw", 1.4))
	var lift := 0.0
	var fwd := 0.0
	var mr := 0.0
	var mp := 0.0
	var yaw_m := 0.0
	for e in s.engines:
		var sh := float(e.share) / maxf(float(s.share_total), 0.0001)
		var a := float(e.a)
		lift += tw * sh * a
		fwd += sh * a
		var lost := tw * sh * (1.0 - a)
		mr += lost * ((e.pos as Vector3).x - cg.x)
		mp += lost * ((e.pos as Vector3).z - cg.y)
		yaw_m += sh * (1.0 - a) * ((e.pos as Vector3).x - cg.x)
	var nohold := control_no_hold or (F.on() and not control_assist)   # V67 F1 (Costa: NO flight assists): no attitude hold trims a dead engine's moment; the craft feels all of it
	var hr := 0.0 if nohold else float(_hv(c, "hold_roll", 4.0))
	var hp := 0.0 if nohold else float(_hv(c, "hold_pitch", 2.6))
	var hf := 0.0 if nohold else float(_hv(c, "hold_frac", 0.95))
	if F.on():   # V67 F1: the torque the engines actually make about the centre of mass, along the nozzles' live axis (= the lost thrust's moment when balanced)
		var ta := F.torque(c, s, tw)
		ta = HoverTrimV68.residual(c, s, tw, ta)   # V68 HOVERTRIM (hovertrim_v68): minus the torque of the same craft with every engine whole (OFF: unchanged)
		mr = -ta.z
		mp = ta.x
		yaw_m = -ta.y / maxf(tw, 0.01)
	s.trim_r = clampf(mr * hf, -hr, hr)   # Costa 1 Dec 22:12Z: the hold never trims it all; a dead engine always banks the craft slowly toward it
	s.trim_p = clampf(mp, -hp, hp)
	s.res_r = mr - float(s.trim_r)
	s.res_p = mp - float(s.trim_p)
	s.f_lift = lift
	s.f_eff = lift - float(_hv(c, "trim_cost_x", 0.1)) * (absf(float(s.trim_r)) / maxf(float(_hv(c, "trim_arm_roll", 9.5)), 0.1) + absf(float(s.trim_p)) / maxf(float(_hv(c, "trim_arm_pitch", 7.0)), 0.1))
	s.f_fwd = fwd
	s.yaw_m = yaw_m


## After the hover / flight tick: authority back, then what the lost thrust does to the hull, the way down, the fire and smoke.
static func post(c, dt: float) -> void:
	if not on():
		return
	if F.on():
		F.hull_fx(_game(c), c, dt)   # V67 F1: generic hit smoke for every flying craft
	if not has(c):
		return
	var s := st(c)
	if F.on():
		F.overlay(c, s, float(_hv(c, "tw", 1.4)))
	if s.saved_dict != null:
		for k in (s.saved as Dictionary):
			(s.saved_dict as Dictionary)[k] = s.saved[k]
	s.saved = {}
	s.saved_dict = null
	c.look_pitch = float(c.look_pitch) - float(s.get("lp_off", 0.0))
	s.lp_off = 0.0
	var game = _game(c)
	_fx(game, c, s, dt)
	if AirDmg.state(c) != "ok" or not bool(c.get("occupied")):
		return
	if String(s.mode) == "hover":
		_hover_post(game, c, s, dt)
	else:
		_flight_post(c, s, dt)


static func _hover_post(game, c, s: Dictionary, dt: float) -> void:
	if String(c.get("flight_state")) == "parked" and bool(c.get("landed")):
		return
	var lean_k := deg_to_rad(float(_hv(c, "lean_deg_per_gm", 3.5)))
	var lean_rate := deg_to_rad(float(_hv(c, "lean_dps", 12.0)))
	# pitch: the hold's trimmed share tips the nose toward the dead engine (lost lift aft drops the tail = nose up) and holds there
	s.lean_r = 0.0
	s.lean_p = move_toward(float(s.lean_p), lean_k * float(s.trim_p), lean_rate * dt)
	# ROLL (Costa 1 Dec 22:12Z): no fixed curve. The untrimmed moment banks the hull toward the dead engine and keeps banking it; the pilot's A/D push a roll
	# moment of their own through the engines left (pilot_roll_gm): with the bank it rolls faster, against it it slows, stops and comes back. Rotational damping
	# (roll_damp, 1/s) is the air and the hull's own inertia; nothing levels it for the pilot. Once nothing is lost (repaired) the hold levels it at lean_dps.
	var gr := float(s.gyr_roll) if s.has("gyr_roll") else float(_hv(c, "gyr_roll", 4.0))     # V67 F1: from the model's inertia
	var gp := float(s.gyr_pitch) if s.has("gyr_pitch") else float(_hv(c, "gyr_pitch", 7.0))
	if bool(s.get("damaged", false)) or (F.on() and not control_assist and absf(float(s.up_r)) > 0.0001):   # V67 F1: after a repair the bank stays until the pilot flies it out (no auto-level)
		var pilot_m := (0.0 if control_no_pilot_roll or F.on() else float(s.get("mx", 0.0))) * float(_hv(c, "pilot_roll_gm", 0.6)) * clampf(float(s.f_eff) / maxf(float(_hv(c, "tw", 1.4)), 0.01), 0.0, 1.0)
		var alpha := -G * (float(s.res_r) + pilot_m) / (gr * gr) - float(_hv(c, "roll_damp", 0.5)) * float(s.w_r)
		s.w_r = float(s.w_r) + alpha * dt
		s.up_r = float(s.up_r) + float(s.w_r) * dt
	else:
		s.w_r = 0.0
		s.up_r = move_toward(float(s.up_r), 0.0, lean_rate * dt)
	if absf(float(s.res_p)) > 0.0001:
		s.w_p = float(s.w_p) + G * float(s.res_p) / (gp * gp) * dt
		s.up_p = float(s.up_p) + float(s.w_p) * dt
	elif F.on() and not control_assist:   # V67 F1: no auto-level in pitch either; what turned stays turned (damped)
		s.w_p = float(s.w_p) * maxf(0.0, 1.0 - float(_hv(c, "roll_damp", 0.5)) * dt)
		s.up_p = float(s.up_p) + float(s.w_p) * dt
	else:
		s.w_p = 0.0
		s.up_p = move_toward(float(s.up_p), 0.0, lean_rate * dt)
	var want_r := float(s.lean_r) + float(s.up_r)
	var want_p := float(s.lean_p) + float(s.up_p)
	var dr := want_r - float(s.applied_r)
	if absf(dr) > 0.000001 and c.rotate_local_safe(Vector3.BACK, dr):
		s.applied_r = want_r
	s.applied_p = want_p   # pitch: next tick's hover hold target carries it (pre), tick_hover turns the nose there at its own rate
	# the lift: along the hull's up, never more than the weight's share the hold asks for (any spare is the controller's climb authority)
	var tilt := _tilt_cos(c)
	var lift := minf(float(s.f_eff), 1.0 / tilt)
	var acc: Vector3 = ((c as Node3D).global_basis.y.normalized() * lift - Vector3.UP) * G
	if load("res://fps/v69/hoverweight/hoverweight.gd").active(c): acc = Vector3.ZERO   # V69 HOVERWEIGHT (hoverweight_v69): the heavy hover takes the engines' share into its own lift (no second push here)
	c.velocity = c.velocity + acc * dt
	# touchdown with an engine down: the V66 crash rule judges it (a gentle, level one is just a landing; a belly-in everyone walks away from; hard; fatal)
	if bool(s.get("damaged", false)) and _hover_touchdown(game, c, s):
		return
	# the way down
	var lim := deg_to_rad(float(_hv(c, "upset_disable_deg", 70.0)))
	if (absf(want_r) > lim or absf(want_p) > lim) and load("res://fps/v68/tiltsafe/tiltsafe.gd").upset_disables(c, "pitch %.0f roll %.0f" % [rad_to_deg(want_p), rad_to_deg(want_r)]):   # V68 TILTSAFE (tiltsafe_v68): ON = tilt alone never disables (Costa 10 Dec: speed, not tilt)
		_go_down(game, c, s, "rolled over" if absf(want_r) > lim else "pitched over", {})
		return
	if float(s.f_eff) < float(_hv(c, "disable_lift", 0.75)) and not F.on():   # V67 F1: thrust under weight just sinks it (paste: "Below that, it sinks"); the touchdown judges it
		s.under_t = float(s.under_t) + dt
		if float(s.under_t) >= float(_hv(c, "disable_after_s", 2.0)):
			_go_down(game, c, s, "too little lift", {})
	else:
		s.under_t = 0.0


## The hover tick met the ground this tick while an engine is down: soft and level is a landing; anything more goes to the V66 crash rule (DS.judge -> mgr.on_touchdown).
static func _hover_touchdown(game, c, s: Dictionary) -> bool:
	var n := Vector3.ZERO
	var hit_obj = null
	for i in c.get_slide_collision_count():
		var k: KinematicCollision3D = c.get_slide_collision(i)
		if k.get_normal().y > 0.5:
			n = k.get_normal()
			hit_obj = k.get_collider()
	if n == Vector3.ZERO:
		return false
	var vp: Vector3 = s.get("v_prev", Vector3.ZERO)
	var sink := maxf(0.0, -vp.dot(n))
	var tilt := rad_to_deg((c.global_basis.y as Vector3).angle_to(n))
	s.touch = {"sink": sink, "tilt": tilt}
	if (sink <= float(_hv(c, "soft_land_mps", 3.0)) and tilt <= float(_hv(c, "soft_land_deg", 10.0))) or load("res://fps/v68/tiltsafe/tiltsafe.gd").soft_any_tilt(sink, float(_hv(c, "soft_land_mps", 3.0))):   # V68 TILTSAFE v1.2: ON = slow is a landing whatever the tilt
		return false
	var DS = load("res://fps/v66/crash/deadstick.gd")
	var j: Dictionary = DS.judge(c, vp, n, float(c.tuning.get("maximum", 60.0)))
	s.touch = j
	_go_down(game, c, s, "touchdown " + String(j.outcome), {})
	var M = load("res://fps/v66/crash/mgr.gd")
	var m = M.get_for(game, c)
	if m != null and m.has_method("on_touchdown"):
		m.on_touchdown(c, j, hit_obj)
	return true


static func _flight_post(c, s: Dictionary, dt: float) -> void:
	if String(c.get("flight_state")) != "flight":
		return
	var y := float(s.get("yaw_m", 0.0))
	if absf(y) < 0.0001:
		return
	# the pull is a share of the pilot's own top yaw rate right now (the turn2x and turn-trade rules included), so "one out: full opposite yaw holds it" stays true
	var SF = load("res://sim/merge021/slice_flight_v571.gd")
	var pilot_yaw := float(c.tuning.get("yawRate", 0.34)) / float(SF.radius_x()) * float(SF.player_turn_x(float(c.plane_speed), float(c.tuning.maximum), String(c.actor_id), true))
	if F.on():   # V67 F1: a role-profile turn (FLYFEEL) can out-yaw the formula above; the pull is a share of the fastest yaw this pilot has really flown
		s.yaw_cap = maxf(float(s.get("yaw_cap", 0.0)), absf(float(c.get("yaw_velocity"))))
		pilot_yaw = maxf(pilot_yaw, float(s.yaw_cap))
	var wy := -float(_fv(c, "yaw_share", 0.3)) * y * pilot_yaw   # thrust left on the right only: the nose swings left (+ about +Y)
	var wr := -float(_fv(c, "roll_k", 0.06)) * y   # and the slow (dead) wing drops (+ about +Z drops the left)
	c.rotate_local_safe(Vector3.UP, wy * dt)
	c.rotate_local_safe(Vector3.BACK, wr * dt)
	s.pull_yaw = wy


# ---- repair ---------------------------------------------------------------------------------------------------------------------------------------------------------

## The repair ability: the worst engine (out first, then the most hurt) is whole again after duration_s. One at a time; cooldown_s from the press.
static func start_repair(game, c) -> bool:
	if not has(c):
		return false
	var s := st(c)
	if float(s.rep_t) > 0.0:
		return false
	if float(s.rep_cd) > 0.0:
		_say(game, c, "REPAIR not ready · %s" % _repair_word(s))
		_event(s, "repair_refused_cd")
		return false
	if not (E2.repair_allowed(c, s) if E2.on() else AirDmg.state(c) == "ok"):   # V68 ENGDMG v2: also while going down by its engines (Costa 9 Dec)
		return false
	var best := -1
	var best_k := 2.0
	var i := 0
	for e in s.engines:
		var k := -1.0 if bool(e.out) else float(e.hp) / float(e.max)
		if bool(e.out):
			k -= float(e.share)   # out: the biggest share first
		if k < best_k and (bool(e.out) or float(e.hp) < float(e.max)):
			best_k = k
			best = i
		i += 1
	if best < 0:
		_say(game, c, "REPAIR · nothing to repair")
		_event(s, "repair_refused_none")
		return false
	s.rep_target = best
	s.engines[best].rep_hurt = 0.0   # V68 ENGDMG v2: hits on it while it is being repaired
	s.rep_t = F.repair_num("duration_s", 5.0) if F.on() else float(L.value("repair", "duration_s", 5.0))
	s.rep_cd = F.repair_num("cooldown_s", 210.0) if F.on() else float(L.value("repair", "cooldown_s", 150.0))
	s.repairs = int(s.repairs) + 1
	_event(s, "repair_start:" + String(s.engines[best].id))
	_say(game, c, "REPAIRING %s · hold on for %.0f s" % [String(s.engines[best].label), float(s.rep_t)])
	return true


static func _finish_repair(game, c, s: Dictionary) -> void:
	var idx := int(s.rep_target)
	s.rep_target = -1
	if idx < 0 or idx >= (s.engines as Array).size() or not (E2.repair_allowed(c, s) if E2.on() else AirDmg.state(c) == "ok"):
		return
	var e: Dictionary = s.engines[idx]
	var hurt := float(e.get("rep_hurt", 0.0)) if E2.immune_fix_on() else 0.0   # V68 ENGDMG v2: nothing is immune, not even the engine being repaired
	if hurt >= float(e.max) and not control_no_repair:
		_event(s, "repair_failed:" + String(e.id))
		_say(game, c, "REPAIR FAILED · ENGINE %s shot out again" % String(e.label))
		return
	if not control_no_repair and hurt > 0.0:
		e.hp = float(e.max) - hurt
		e.out = false
		e.a = 1.0
		e.cough = float(e.hp) <= float(L.value("sputter", "below_frac", 0.35)) * float(e.max)
		_event(s, "repair_done:" + String(e.id))
		_say(game, c, "ENGINE %s BACK ONLINE · %d%%" % [String(e.label), ceili(100.0 * float(e.hp) / float(e.max))])
		return
	if not control_no_repair:
		e.hp = float(e.max)
		e.out = false
		e.cough = false
		e.a = 1.0
	_event(s, "repair_done:" + String(e.id))
	_say(game, c, "ENGINE %s BACK ONLINE" % String(e.label))


# ---- fire, smoke, HUD -------------------------------------------------------------------------------------------------------------------------------------------------

static func _fx(game, c, s: Dictionary, dt: float) -> void:
	var fx = game.get("fx") if game != null else null
	if fx == null:
		return
	var every_s := float(L.value("fx", "smoke_every_s", 0.12))
	var every_f := float(L.value("fx", "fire_every_s", 0.08))
	for e in s.engines:
		if not bool(e.out) and not bool(e.cough):
			continue
		var at: Vector3 = (c as Node3D).to_global(e.pos)
		e.fx_s = float(e.fx_s) - dt
		e.fx_f = float(e.fx_f) - dt
		if float(e.fx_s) <= 0.0:
			e.fx_s = every_s if bool(e.out) else every_s * 2.5
			var big := (0.9 + 1.4 * (1.0 - float(e.a))) if F.on() and bool(e.out) else (1.6 if bool(e.out) else 0.9)   # V67 F1: the trail thickens as it fades
			fx.stamp("smoke", at, big, 3.0, Color(0.22, 0.21, 0.2, 0.55) if bool(e.out) else Color(0.45, 0.44, 0.42, 0.4), Vector3.UP * 2.0 - (c.velocity as Vector3) * 0.3, 2.4, float(int(e.n)))
		if bool(e.out) and float(e.fx_f) <= 0.0:
			e.fx_f = every_f
			fx.stamp("pd_muzzle", at, 1.3, 0.35, Color(1.0, 0.5, 0.12, 0.9), Vector3.UP * 2.5, 0.6, float(int(e.n)))
		elif bool(e.cough) and float(e.a) < 1.0 and float(e.fx_f) <= 0.0:   # a cough: a small pop of flame
			e.fx_f = 0.45
			fx.stamp("pd_muzzle", at, 0.8, 0.2, Color(1.0, 0.65, 0.25, 0.85), Vector3.UP * 1.5, 0.5, float(int(e.n)))
		e.n = int(e.n) + 1


## The repair action's name (K = engine_repair in the master; F1 adds it to the input map when it is missing).
static func repair_action_name() -> String:
	return F.repair_action() if F.on() else String(L.value("repair", "action", "reload"))


## V68 ENGDMG v2 (down_tick, the craft going down): the engines that are out burn down as pre() would have them (F1 fade; else none left).
## Same rule as pre()'s out-engine line, written apart so ROTORSPOOL's one anchor in pre() still matches once; uses ROTORSPOOL when it is in the tree.
static func fade_all(c, s: Dictionary, dt: float) -> void:
	var rs_path := "res://fps/v68/rotorspool/rotorspool.gd"
	var RS = load(rs_path) if ResourceLoader.exists(rs_path) else null
	for e in s.engines:
		if not bool(e.out) or control_no_thrust:
			continue
		if not F.on():
			e.a = 0.0
		elif RS != null and RS.wants(c):
			e.a = RS.spool_a(e, dt)
		else:
			e.a = F.fade_a(e, dt)


## hud.gd (the DROPSHIP block): one line for the pilot. "" with the switch off or a craft with no engine row.
static func hud_line(c) -> String:
	if not on() or not has(c):
		return ""
	var s := st(c)
	var bits: Array = []
	var any := false
	for e in s.engines:
		var w := "ok"
		if bool(e.out):
			w = "OUT"
			any = true
		elif float(e.hp) < float(e.max):
			w = "%d%%" % ceili(100.0 * float(e.hp) / float(e.max)) + (" FAILING" if bool(e.cough) else "")
			any = true
		bits.append("%s %s" % [String(e.label), w])
	var line := "\nENGINES · " + " · ".join(bits)
	if float(s.armour_max) > 0.0 and float(s.armour) < float(s.armour_max):
		line += " · COCKPIT " + ("BREACHED" if bool(s.breached) else "%d%%" % ceili(100.0 * float(s.armour) / float(s.armour_max)))
	if any or float(s.rep_t) > 0.0 or float(s.rep_cd) > 0.0:
		line += " · " + (("REPAIRING %s %.1f s" % [String(s.engines[int(s.rep_target)].label), float(s.rep_t)]) if float(s.rep_t) > 0.0 and int(s.rep_target) >= 0 else _repair_word(s))
	if String(s.mode) == "hover" and float(s.f_eff) < 1.0:
		line += " · LOSING HEIGHT"
	return line


## controller.gd tick, before the dead stick (V68 ENGDMG v2): the repair while going down. Nothing with either switch off.
static func down_tick(c, dt: float, cmd: Dictionary) -> void:
	if on() and E2.on():
		E2.down_tick(load("res://fps/v66/enginedmg/engines.gd"), c, dt, cmd)
