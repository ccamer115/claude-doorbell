## STALLFLIGHT (stallflight_v69, cloud thread 9 Dec 2026): Costa's FLIGHT PHYSICS ruling of 5 Dec 2026. Fiction: a video game.
## "You shouldn't be able to fully stop while you're in the flight mode ... There should be a stall speed, even when you have all your engines. Even for
## VTOL ships, like you need to specifically be in the VTOL mode, not to stall." and "gravity is a thing. So you gain a lot more speed going down, and
## then if you're flying straight up, you start losing speed slowly until you stall. And then you like turn around jet style."
## When ON, a piloted craft in fast flight (controller.tick_plane, flight_state "flight", in air) no longer flies at throttle x top speed along its nose.
## Its velocity is a real state: gravity, lift (speed squared x angle between nose and path), drag, thrust along the nose, a stall. The step is the
## Crash Lab's healthy flight = the SAME physics a disabled craft falls on (fps/v68/freefall/freefall.gd step_velocity, numbers data/v68/freefall.json),
## with every engine running: no jam, no buffet, no damage drag, thrust that tops out at the craft's table speed.
## NO FLIGHT ASSISTS (Costa 30 Nov): nothing here levels, pulls up or throttles. The stick's attitude is the controller's own. The only turning added is
## the air's: sideslip turns the nose into the airflow, and PAST THE STALL the nose swings onto the fall (the ruling's "nose falls through").
## HOVER mode (tick_hover / the heli scheme), takeoff, the landing descent, space, the hangar, CRAWL and a disabled craft are untouched.
## One hook in fps/actors/dropship/controller.gd tick_plane (travel(), after the controller set its nose-following velocity); it does nothing while OFF.
## Replaces when ON: the throttle speed ladder, the speed floor, jetstall_v66's sink, zkeep2's path bend, BFFLIGHT's shape_accel (all still run, then
## this overwrites velocity and plane_speed). Pure parts (level_drag_g, thrust_g, stall_mps, aoa_pull, support_share) take no Node.
## Red controls (env REACH_STALLFLIGHT_CONTROL, never set in the game): nogravity (no weight: the old feel), nolift (wings carry nothing),
## noswing (the air never turns the nose: no fall-through), freethrust (1.5 x thrust that does not fade: past the top speed), holdup (the lift jets never switch off).
extends RefCounted

const DATA := "res://data/v69/stallflight.json"
const FF := preload("res://fps/v68/freefall/freefall.gd")
const G := 9.8

static var _data = null
static var _flags: Dictionary = {}
static var _ctl = null
static var override: Dictionary = {}   ## gauges only
static var _cid := ""
static var stats := {"ticks": 0, "stalled": 0, "transition": 0, "contact": 0}


static func data() -> Dictionary:
	if _data == null:
		var d = JSON.parse_string(FileAccess.get_file_as_string(DATA)) if FileAccess.file_exists(DATA) else null
		_data = d if d is Dictionary else {}
		# gauges only (never set in the game): REACH_STALLFLIGHT_SET="key=value,key=value" lays numbers over the file, so an in-game probe can fly a variant
		for kv in OS.get_environment("REACH_STALLFLIGHT_SET").split(",", false):
			var p := String(kv).split("=")
			if p.size() == 2 and not override.has(p[0].strip_edges()):
				override[p[0].strip_edges()] = float(p[1])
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
	return flag("stallflight_v69")


static func ctl(name: String) -> bool:
	if override.has("control"):
		return String(override["control"]) == name
	if _ctl == null:
		_ctl = OS.get_environment("REACH_STALLFLIGHT_CONTROL").strip_edges().to_lower()
	return String(_ctl) == name


## OLDMODEL put-back: off whatever the file and env say; reset() reads them again.
static func force_off() -> void:
	_flags["stallflight_v69"] = false


static func reset() -> void:
	_data = null
	_flags.clear()
	_ctl = null


# ---- pure parts ------------------------------------------------------------------------------------------------------------------------------------------

## Drag in g of the undamaged craft holding 1 g level at speed v (the lab's levelDragG), with the free-fall numbers passed in.
static func level_drag_g(v: float, vr: float, lift_g: float, drag_g: float, induced: float) -> float:
	var q := maxf(0.05, (v / maxf(1.0, vr)) * (v / maxf(1.0, vr)))
	var c := minf(1.0, 1.0 / maxf(0.0001, lift_g * q))
	return q * (drag_g + induced * c * c)


## Full-lever thrust in g at speed v (the lab's healthyThrustG): static_g at a standstill, fading with speed squared to the level drag at `top`,
## so full throttle tops out at `top`. A static figure under that drag changes nothing.
static func thrust_g(v: float, top: float, base_g: float, static_g: float, fade: float = 1.0) -> float:
	if ctl("freethrust"):
		return maxf(static_g, base_g) * 1.5
	if static_g <= base_g:
		return base_g
	var x := v / maxf(1.0, top * clampf(fade, 0.05, 1.0))   # fade: the share of top speed by which the standstill extra is gone (1 = at top speed)
	var k := clampf(x * x, 0.0, 1.0)
	return lerpf(static_g, base_g, k)


## HEIGHT FADE (Costa 10 Dec 00:59Z, fighters): the standstill push is whole up to `from_m` of height and weakens in a straight line to `high_g`
## at `to_m` ("above a kilometer ... 1.4, 1.2 to the point where they'll stall"). from_m <= 0 or to_m <= from_m = no fade.
static func static_at(h: float, static_g: float, from_m: float, to_m: float, high_g: float) -> float:
	if from_m <= 0.0 or to_m <= from_m or static_g <= high_g:
		return static_g
	return lerpf(static_g, high_g, clampf((h - from_m) / (to_m - from_m), 0.0, 1.0))


## A craft's own stall speed in m/s, or 0: values.craft.<id>.stall_mps here, else MOTH's jetstall row (data/v66/bfflight.json
## values.jetstall.stall_mps_by_craft, only while jetstall_craftstall_v68 is on; env REACH_JETSTALL_CRAFTSTALL_V68 wins). Read, never copied.
static var _js_rows = null
static func own_stall_mps(id: String) -> float:
	var mine := val("stall_mps", 0.0)
	if mine > 0.0:
		return mine
	if val("use_jetstall_craftstall", 1.0) <= 0.0:
		return 0.0
	if _js_rows == null:
		_js_rows = {}
		var p := "res://data/v66/bfflight.json"
		if FileAccess.file_exists(p):
			var d = JSON.parse_string(FileAccess.get_file_as_string(p))
			if d is Dictionary:
				var on_flag := bool((d.get("flags", {}) as Dictionary).get("jetstall_craftstall_v68", false))
				var e := OS.get_environment("REACH_JETSTALL_CRAFTSTALL_V68").to_lower()
				if e == "on":
					on_flag = true
				elif e == "off":
					on_flag = false
				var rows = ((d.get("values", {}) as Dictionary).get("jetstall", {}) as Dictionary).get("stall_mps_by_craft", {})
				if on_flag and rows is Dictionary:
					_js_rows = rows
	return float((_js_rows as Dictionary).get(id, 0.0))


## The level stall speed: where full lift (CL 1) just carries the weight.
static func stall_mps(vr: float, lift_g: float) -> float:
	return vr / sqrt(maxf(0.0001, lift_g))


## The part of the angle of attack (deg) the air pulls the nose back through (the lab's aoaPull): none under the stall; past it the excess, or the whole
## angle while the swing is on.
static func aoa_pull(aoa: float, stall: float, swing: bool, past_only: bool, swing_on: bool) -> float:
	if not past_only:
		return aoa
	if swing_on and swing:
		return aoa
	return signf(aoa) * maxf(0.0, absf(aoa) - stall)


## TRANSITION: the share of the weight (0..1) the lift jets carry while the transition is live: exactly what weight, wing lift and drag together leave
## pulling the craft down this tick (acc_y, m/s^2; thrust not counted), never more than the weight, times the fade k. They never push it up.
static func support_share(acc_y: float, k: float) -> float:
	return clampf(-acc_y / G, 0.0, 1.0) * clampf(k, 0.0, 1.0)


# ---- the hook --------------------------------------------------------------------------------------------------------------------------------------------

## v1.4g: a craft this module leaves alone (it keeps the old flight model): values.craft.<id>.skip = 1 in the data file.
## The Moth (banshee) is set: it has no wheels and no HOVER mode, so under stall flight its 4 m hop cannot reach flying speed (Costa's fold, 10 Dec).
## Gauge levers: override "skip_craft" = an id; red control "noskip" = nobody is skipped.
static func skips(id: String) -> bool:
	if ctl("noskip"):
		return false
	if override.has("skip_craft"):
		return String(override["skip_craft"]) == id
	var cr = ((data().get("values", {}) as Dictionary).get("craft", {}) as Dictionary).get(id, {})
	return cr is Dictionary and float((cr as Dictionary).get("skip", 0.0)) > 0.5


static func applies(c) -> bool:
	if not on() or c == null or not bool(c.occupied) or String(c.flight_state) != "flight" or bool(c.in_space) or String(c.crash_state) != "":
		return false
	if float(c.bay_scale) < 1.0:
		return false
	if skips(String(c.actor_id)):   # v1.4g: a craft kept on the old flight model (values.craft.<id>.skip)
		return false
	if val("desert_only", 1.0) > 0.5:
		var p = (c as Node).get_parent()
		if p == null or p.get("desert_v66") != true:
			return false
	return true


static func st(c) -> Dictionary:
	if not (c as Object).has_meta("sf69"):
		(c as Object).set_meta("sf69", {})
	return (c as Object).get_meta("sf69")


## The craft's undamaged table speeds (ENGDMG pushes tuning.maximum down inside a tick and keeps the real ones in its state).
static func _tops(c) -> Vector3:
	var t: Dictionary = c.tuning
	var top_now := float(t.get("maximum", 60.0))
	var boost_now := float(t.get("boostMaximum", top_now))
	var top0 := top_now
	var e = (c as Object).get_meta("eng66") if (c as Object).has_meta("eng66") else null
	if e is Dictionary and (e as Dictionary).get("saved") is Dictionary and ((e as Dictionary).saved as Dictionary).has("maximum"):
		top0 = float(((e as Dictionary).saved as Dictionary).maximum)
	return Vector3(maxf(1.0, top0), maxf(1.0, top_now), maxf(1.0, boost_now))


## v1.4h: the OLD stall rule (jetstall_v66, ON in the play build) also turns the hull: under ITS stall speed (0.40 x top, a Sabre's 130 m/s) it
## pushes the nose down at up to 0.8 rad/s. Its sink and speed were already replaced here, its nose push was not: a fighter slowing with the
## throttle shut had its nose pushed over at 130 m/s, never reached this model's stall (92) and dived into the ground. No assists: while this
## model flies the craft, the hull keeps the attitude the pilot left it in. Two calls around the controller's jetstall line.
## Red control "oldnose" = the old push stays.
static var _pre_c = null
static var _pre_b := Basis.IDENTITY
static func old_pre(c) -> void:
	_pre_c = null
	if on() and applies(c) and not ctl("oldnose"):
		_pre_c = c
		_pre_b = (c as Node3D).global_basis


static func old_post(c) -> void:
	if _pre_c != null and _pre_c == c:
		if not (c as Node3D).global_basis.is_equal_approx(_pre_b):
			(c as Node3D).global_basis = _pre_b
			stats["oldnose"] = int(stats.get("oldnose", 0)) + 1
	_pre_c = null


## Called in tick_plane after the controller set velocity along the nose (and after FLYFEEL / jetstall / zkeep2 had their say), before the hull moves.
static func travel(c, dt: float, cmd: Dictionary) -> void:
	if not on():
		return
	if not applies(c):
		if (c as Object).has_meta("sf69"):
			(c as Object).remove_meta("sf69")
			FF.warn_hud(c, 0)
		return
	_cid = String(c.actor_id)
	var s := st(c)
	var frame := Engine.get_physics_frames()
	var tops := _tops(c)
	var keep: Dictionary = FF.override
	var keep_cid: String = FF._cid
	FF._cid = _cid
	var lift_g := FF.val("lift_g", 2.0)
	var drag_g := FF.val("drag_g", 0.08)
	var induced := FF.val("induced", 3.2)
	var stall := maxf(0.1, FF.val("stall_deg", 18.0))
	var vr := val("vref_mps", val("vref_top_frac", 0.4) * tops.x)
	# A craft with its own ruled stall speed (this file's values.craft.<id>.stall_mps, else jetstall's stall_mps_by_craft while jetstall_craftstall_v68 is on:
	# the Moth's 44 m/s): the reference speed is laid so the wing stalls there, and the plain drag is scaled so level drag at top speed stays what it was.
	var own := own_stall_mps(_cid)
	if own > 0.0:
		var vr2 := own * sqrt(maxf(0.0001, lift_g))
		drag_g *= (vr2 / maxf(1.0, vr)) * (vr2 / maxf(1.0, vr))
		vr = vr2
	var vs := stall_mps(vr, lift_g)
	# --- the velocity state: last tick's own, unless the hull really moved differently (a contact) or this is the first tick of the flight
	var vel: Vector3
	if s.has("v") and frame - int(s.get("frame", -9)) <= 1:
		vel = s.v
		var real: Vector3 = ((c as Node3D).global_position - (s.pos as Vector3)) / maxf(float(s.dt), 0.0001)
		if real.distance_to(vel) > val("contact_tol_mps", 0.5):
			vel = real
			stats.contact = int(stats.contact) + 1
	else:
		vel = c.velocity
		s.thr = float(c.throttle)
		s.swing = false
		s.wp = 0.0
		s.wy = 0.0
		s.tr = val("transition_max_s", 12.0) > 0.0 and vel.length() < val("transition_exit_frac", 1.15) * vs
		s.tr_t = 0.0
		s.tr_k = 1.0 if bool(s.tr) else 0.0
		s.bo = false
	stats.ticks = int(stats.ticks) + 1
	var braking: bool = bool(cmd.get("brake", false))
	var spd := vel.length()
	var b: Basis = (c as Node3D).global_basis.orthonormalized()
	# --- the air's own turning of the hull (no stick in it): sideslip always, pitch only past the stall
	var vh := vel / spd if spd > 0.01 else -b.z
	var aoa := rad_to_deg(atan2(-vh.dot(b.y), vh.dot(-b.z)))
	var slip := atan2(vh.dot(b.x), vh.dot(-b.z))
	if absf(aoa) > stall:
		s.swing = true
	elif absf(aoa) < stall * val("stall_swing_until", 0.35):
		s.swing = false
	var wv := FF.val("weathervane", 1.0) * clampf((spd / vr) * (spd / vr), 0.0, 2.0)
	var pull := 0.0 if ctl("noswing") else aoa_pull(aoa, stall, bool(s.swing), val("weathervane_past_stall_only", 1.0) > 0.5, val("stall_swing", 1.0) > 0.5)
	var acc := float(c.tuning.get("angularAcceleration", 0.5)) * FF.val("acc_x", 1.0)
	var wvp := maxf(wv, val("stall_nose_drop", 0.6)) if bool(s.swing) else wv   # stalled with little airspeed the air has no grip: the nose-heavy hull still falls toward the way it is falling
	s.wp = move_toward(float(s.wp), -wvp * deg_to_rad(pull), acc * dt)
	s.wy = move_toward(float(s.wy), 0.0 if ctl("noswing") else -wv * slip * val("yaw_vane_x", 1.0), acc * dt)
	if absf(float(s.wy)) > 0.00001:
		c.rotate_local_safe(Vector3.UP, float(s.wy) * dt)
	if absf(float(s.wp)) > 0.00001:
		c.rotate_local_safe(Vector3.RIGHT, float(s.wp) * dt)
	# --- the softer stick when slow (the lab's rule): take back the share of this tick's stick turn the air would not have given
	if val("soft_stick", 1.0) > 0.5 and not braking:
		var cut := 1.0 - FF.soft(spd)
		if cut > 0.001:
			c.rotate_local_safe(Vector3.BACK, -cut * float(c.roll_velocity) * dt)
			c.rotate_local_safe(Vector3.RIGHT, -cut * float(c.pitch_velocity) * dt)
			c.rotate_local_safe(Vector3.UP, -cut * float(c.yaw_velocity) * dt)
	b = (c as Node3D).global_basis.orthonormalized()
	# --- thrust: the lever, spooled; all engines = the drag of level flight at the table's top speed (ENGDMG's cut is already in tuning.maximum)
	# SHIFT BOOST (Costa 9 Dec 22:05Z): the pilot's own Shift boost (the controller's boost_active: key held, charge left, lever up). On a craft with a
	# HOVER mode, under flying speed it is the entry kick (below) and gives no extra top speed; at flying speed it is the old boost (the boost top).
	var shift: bool = bool(c.boost_active) or ctl("autoboost")   # autoboost = the red control: the kick fires with no key
	var kick: bool = shift and val("boost_to_stall_frac", 0.8) > 0.0 and c.get("dropmode_v65") != null and spd < vs
	var top := tops.z if (shift and not kick) else tops.y
	var f_fwd := clampf(tops.y / tops.x, 0.0, 1.0)
	s.thr = float(s.thr) + ((0.0 if braking else float(c.throttle)) - float(s.thr)) * (1.0 - exp(-dt / maxf(0.01, val("spool_s", 0.8))))
	var base := level_drag_g(top, vr, lift_g, drag_g, induced)
	var st_g := static_at((c as Node3D).global_position.y - val("alt_zero_y", 0.0), val("thrust_static_g", 0.6), val("alt_fade_from_m", 0.0), val("alt_fade_to_m", 0.0), val("alt_static_g", 0.6))
	s.st_g = st_g
	var tg := thrust_g(spd, top, base, st_g * f_fwd, val("thrust_fade_frac", 1.0))
	var over := keep.duplicate()
	over["damage_drag_g"] = 0.0
	# EXTRA THRUST INPUT (for boost_v69 and other packages; nothing in this package sets it): craft meta "sf69_extra_g" = extra push along the nose in g
	# for THIS tick, added on top of the lever's thrust whatever the lever says. Read and cleared here every tick, so a writer must set it each tick it wants it.
	var extra_g := 0.0
	if (c as Object).has_meta("sf69_extra_g"):
		extra_g = clampf(float((c as Object).get_meta("sf69_extra_g")), 0.0, val("extra_g_max", 5.0))
		(c as Object).remove_meta("sf69_extra_g")
	s.extra_g = extra_g
	over["thrust_g"] = tg
	over["vref_mps"] = vr
	over["drag_g"] = drag_g + (val("brake_drag_g", 0.4) if braking else 0.0)
	over["q_cap"] = maxf(FF.val("q_cap", 12.0), pow(1.15 * maxf(tops.z, tops.x) / vr, 2.0))
	if ctl("nolift"):
		over["lift_g"] = 0.0
	if ctl("nogravity"):
		over["g"] = 0.0001
	FF.override = over
	var r := FF.step_velocity(b, vel, vr, dt, float(s.thr))
	FF.override = keep
	FF._cid = keep_cid
	vel = r.vel
	if extra_g > 0.0:
		vel += (-b.z) * (extra_g * G * dt)
	# --- TRANSITION: out of the takeoff or HOVER below flying speed, the lift jets carry what the wings cannot yet, once
	var sup := 0.0
	if bool(s.tr) or float(s.tr_k) > 0.0:
		s.tr_t = float(s.tr_t) + dt
		if bool(s.tr) and not ctl("holdup") and (spd >= val("transition_exit_frac", 1.15) * vs or float(s.tr_t) >= val("transition_max_s", 12.0)):
			s.tr = false
		if not bool(s.tr):
			s.tr_k = maxf(0.0, float(s.tr_k) - dt / maxf(0.01, val("transition_fade_s", 2.0)))
		sup = support_share(float((r.acc as Vector3).y), float(s.tr_k))
		vel.y += G * sup * dt
		stats.transition = int(stats.transition) + 1
	# the entry kick: while Shift boost burns and the craft is under 80 % of stall speed, push along the nose, never past the 80 %: the rest is the pilot's dive
	s.bo = false
	if kick:
		var cap := val("boost_to_stall_frac", 0.8) * vs
		if vel.length() < cap:
			var nv := vel + (-b.z) * (val("boost_g", 2.0) * G * dt)
			if nv.length() > cap:   # never past the cap: the last push only tops it up
				nv = nv.normalized() * cap
			vel = nv
			s.bo = true
			stats.boost = int(stats.get("boost", 0)) + 1
	c.velocity = vel
	c.plane_speed = maxf(0.0, vel.dot(-b.z))
	s.v = vel
	s.pos = (c as Node3D).global_position
	s.dt = dt
	s.frame = frame
	s.aoa = float(r.aoa)
	s.stalled = (bool(r.stalled) or bool(s.swing)) and sup < 0.05 and spd > 1.0   # stalled: past the stall angle, or the nose still swinging onto the fall from one (a quick craft swings before the angle shows again)
	s.sup = sup
	s.vs = vs
	s.tg = tg
	if bool(s.stalled):
		stats.stalled = int(stats.stalled) + 1
	FF.warn_hud(c, FF.stall_level(float(r.aoa), bool(s.stalled)) if sup < 0.05 and spd > 1.0 else 0)
	var nose := rad_to_deg(asin(clampf((-b.z).y, -1.0, 1.0)))
	var path := rad_to_deg(asin(clampf(vel.y / vel.length(), -1.0, 1.0))) if vel.length() > 0.01 else 0.0
	if bool(s.stalled):
		c.flight_message = "STALL · %d m/s · nose %+.0f° path %+.0f°" % [int(vel.length()), nose, path]
	elif bool(s.get("bo", false)):
		c.flight_message = "BOOST · %d of %d m/s · flying speed is %d: dive for the rest" % [int(vel.length()), int(val("boost_to_stall_frac", 0.8) * vs), int(ceil(vs))]
	elif sup >= 0.05:
		c.flight_message = "TRANSITION · lift jets carrying %d %% · %d of %d m/s" % [int(round(sup * 100.0)), int(vel.length()), int(ceil(val("transition_exit_frac", 1.15) * vs))]
	elif String(c.flight_message).begins_with("STALL") or String(c.flight_message).begins_with("TRANSITION") or String(c.flight_message).begins_with("BOOST"):
		c.flight_message = "FLIGHT · W/S throttle · A/D roll"


## The HUD's speed in this mode is airspeed (the velocity's length). null = not this mode.
static func hud_speed(c):
	if not on() or c == null or not (c as Object).has_meta("sf69") or not st(c).has("v"):
		return null
	return (st(c).v as Vector3).length()
