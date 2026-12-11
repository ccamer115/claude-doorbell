## V66 lane CRASH (S-2026-11-27-CRASH), switch crashctl_v66: how a DISABLED craft flies. Everything here is fiction (a video game).
## Costa's picks (claude.ai/artifact/Ed5doLrtjgNnZmYqGdsYFz, 27 Nov): no timer; "it should also disable a certain movement of the aircraft. Like a left wing jams
## and they lose a lot of control authority, and it's a steady sink but doesn't let you pull up pretty much, you can push yourself down faster but can't pull up.
## Some sort of fake physics stuff but not real physics." No throttle (Q3 C) and "like landing a Cessna with no engine. You need to pull up at the right moment
## right at the end." Flight direction is final: no wing physics, no auto-level (Costa 22 and 26 Nov).
## The model (fake physics, numbers in data/v66/crash.json deadstick; speeds are shares of the craft's top speed, tuning.maximum):
##   - no throttle, no boost; forward speed settles to the glide speed (glide_frac x top); nose down adds sink and speed (push), the trade a glider makes;
##   - a steady sink by size class; the nose cannot rise above nose_up_max_deg (0: level) at height: pulling up does nothing up there;
##   - in the last flare_agl_m above the ground the nose may come up to flare_nose_max_deg, and a nose-up attitude cuts the sink while it bleeds forward speed;
##     under stall_frac x top the sink grows again (an early flare runs out of speed and drops; a late one hits with the full sink);
##   - one side is jammed: roll and yaw toward it work at jam_x and the craft drifts that way (jam_bias_dps); turn and roll are turn_x / roll_x of the profile;
##   - in space (no ground, no sink) it drifts with its jam and blows after space_fuse_s (a guess, not ruled).
## Inputs are the game's own: mouse pitch/yaw (request_pitch/yaw pending), W (push) and S (pull), A/D roll, Z/C yaw. The same for every pilot (Rule 10).
## The touchdown (first contact) is judged by outcome() and handed to fps/v66/crash/mgr.gd.
extends RefCounted

const L := preload("res://fps/v66/crash/loader.gd")
const AirDmg := preload("res://fps/v66/crash/airdmg.gd")

## gauge controls only; never set in the game
static var control_no_limits := false    ## the disabled craft keeps full pull-up and no sink (the "limits off" red control)
static var control_no_flare := false     ## the flare does nothing (nose-up in the window cuts no sink, bleeds no speed)


static func on() -> bool:
	return L.flag("crashctl_v66")


## Nothing within reach of the hull this tick: the ground (a ray down) is farther than the hull's half size plus the step and a margin, and a ray along
## the travel meets nothing. Rays only (the desert lane measured 22 ms a tick for the hull's shape query near the height map).
static var _pf := -1

static func _clear_air(c, step: float) -> bool:
	var M = load("res://fps/v66/crash/mgr.gd")
	var r: float = 0.5 * (M._box_static(c) as AABB).size.length()
	var space: PhysicsDirectSpaceState3D = c.get_world_3d().direct_space_state
	var from: Vector3 = c.global_position
	var q := PhysicsRayQueryParameters3D.create(from, from + Vector3.DOWN * (r + step + 3.0), 1, [c.get_rid()])
	if not space.intersect_ray(q).is_empty():
		return false
	var v: Vector3 = c.velocity
	if v.length_squared() > 0.01:
		var q2 := PhysicsRayQueryParameters3D.create(from, from + v.normalized() * (r + step + 3.0), 1, [c.get_rid()])
		if not space.intersect_ray(q2).is_empty():
			return false
	if c.get_tree() != null and c.get_parent() != null and c.get_parent().get("desert_v66") == true:   # the desert's far ground has no collider: its own height
		if from.y - float(load("res://sim/v66/desert/terrain.gd").height_at(from.x, from.z)) < r + step + 3.0:
			return false
	return true


static func _turn(c, axis: Vector3, ang: float) -> void:
	if absf(ang) < 0.000001 or not is_finite(ang):
		return
	c.global_basis = (c.global_basis * Basis(axis, ang)).orthonormalized()


static func ds(key: String, d: float) -> float:
	return float(L.sub("deadstick", key, d))


## Ground below the craft (m), INF when nothing within 2 km.
static func agl(c) -> float:
	var space: PhysicsDirectSpaceState3D = c.get_world_3d().direct_space_state
	var from: Vector3 = c.global_position
	var q := PhysicsRayQueryParameters3D.create(from, from + Vector3.DOWN * 2000.0, 1, [c.get_rid()])
	var h: Dictionary = space.intersect_ray(q)
	if h.is_empty():
		return INF
	return from.y - float(h.position.y)


static func nose_deg(c) -> float:
	var f: Vector3 = -c.global_basis.z
	return rad_to_deg(asin(clampf(f.y, -1.0, 1.0)))


## True when this tick was flown here (the controller returns at once).
static func tick(c, dt: float, cmd: Dictionary) -> bool:
	if not AirDmg.disabled(c) or not on():
		return false
	var s: Dictionary = AirDmg.st(c)
	var path_model: bool = String(L.sub("deadstick", "model", "sink")) == "path" and not control_no_limits
	var top: float = maxf(1.0, float(c.tuning.get("maximum", 60.0)))
	if path_model:
		top = maxf(1.0, float(AirDmg.row(c).get("top_mps", top)))   # Costa's V66 top speeds: the glide and the survival table scale from them
	if not s.has("ds_v"):
		var hv := Vector3(c.velocity.x, 0.0, c.velocity.z).length()
		s.ds_v = maxf(hv, float(c.get("plane_speed")) if c.get("plane_speed") != null else 0.0)
		s.ds_s = maxf(0.0, -float(c.velocity.y))
		s.ds_agl = INF
		s.ds_flare_t = 0.0
		s.ds_stall_t = 0.0
		s.ds_min_s = INF
		s.ds_grounded = String(c.get("flight_state")) == "parked" or (bool(c.get("landed")) and c.velocity.length() < 1.0)   # disabled while parked
		s.ds_hoverdrop = load("res://fps/v67/s4fix/s4fix.gd").hover_drop_start(c, hv, maxf(0.0, -float(c.velocity.y)))   # V67S4e #111 (hoverdrop_v67): killed in a slow hover = it drops, no glide dive (off: false)
	s.t_disabled = float(s.t_disabled) + dt
	c.boost_active = false
	c.throttle = 0.0
	var space_mode: bool = bool(c.get("in_space"))
	var cls: Dictionary = L.class_row(AirDmg.aid(c))
	var sink_base: float = float(cls.get("sink_mps", 9.0))
	var flare_agl: float = float(cls.get("flare_agl_m", 30.0))
	var move: Vector2 = cmd.get("move", Vector2.ZERO) if bool(c.occupied) else Vector2.ZERO
	# --- turn: the craft's profile rates, weakened, one side jammed ------------------------------------------------------------------------------------------
	var yaw_rate := float(c.tuning.get("yawRate", 0.6)) * ds("turn_x", 0.5)
	var pitch_rate := float(c.tuning.get("pitchRate", 0.6)) * ds("pitch_x", 0.8)
	var roll_rate := float(c.tuning.get("rollRate", 1.2)) * ds("roll_x", 0.5)
	var acc := float(c.tuning.get("angularAcceleration", 2.0)) * ds("pitch_x", 0.8)
	var pitch_in := clampf(float(c.pitch_pending) * 2.5 + float(cmd.get("pitch", 0.0)) + move.y, -1.0, 1.0)
	var yaw_in := clampf(float(c.yaw_pending) * 2.5 - float(cmd.get("yaw", 0.0)), -1.0, 1.0)
	var roll_in := clampf(-move.x, -1.0, 1.0)
	var jam: String = String(s.jam)
	var jx := ds("jam_x", 0.15)
	var bias := deg_to_rad(ds("jam_bias_dps", 6.0))
	if control_no_limits:
		jx = 1.0
		bias = 0.0
	# positive roll = roll left, positive yaw = turn left (tick_plane's signs)
	if jam == "left":
		if roll_in > 0.0: roll_in *= jx
		if yaw_in > 0.0: yaw_in *= jx
	elif jam == "right":
		if roll_in < 0.0: roll_in *= jx
		if yaw_in < 0.0: yaw_in *= jx
	var bias_sign := 1.0 if jam == "left" else (-1.0 if jam == "right" else 0.0)
	var nose := nose_deg(c)
	var a: float = float(s.ds_agl)
	var in_window: bool = (not space_mode) and a <= flare_agl
	var nose_cap := ds("flare_nose_max_deg", 12.0) if in_window else ds("nose_up_max_deg", 0.0)
	if control_no_limits:
		nose_cap = 60.0
	var wanted_pitch := pitch_in * pitch_rate
	if path_model and not space_mode and not bool(s.get("ds_hoverdrop", false)):   # V67S4e #111: a hover drop keeps its nose near level
		wanted_pitch = _path_pitch(c, s, nose, pitch_in, a, pitch_rate, dt)
		nose_cap = 90.0
	if nose >= nose_cap and wanted_pitch > 0.0:
		wanted_pitch = 0.0
		if float(c.pitch_velocity) > 0.0:
			c.pitch_velocity = 0.0   # it will not climb: the nose stops at the cap, no carry-over
	if nose > nose_cap + 0.5:
		wanted_pitch = -deg_to_rad(10.0)   # the nose sags back to the cap (no lift to hold it)
	var pacc := acc * (4.0 if path_model and String(s.get("ds_phase", "glide")) != "glide" else 1.0)   # the flare script turns the nose itself
	c.pitch_velocity = move_toward(float(c.pitch_velocity), wanted_pitch, pacc * dt)
	if path_model and not space_mode:   # buffeting: the hull shakes and drifts; the pilot has to keep catching it (deterministic, per craft)
		var tt: float = float(s.t_disabled)
		var ph: float = float(absi(hash(String(c.name))) % 628) / 100.0
		var br := deg_to_rad(ds("buffet_roll_dps", 14.0))
		var bp := deg_to_rad(ds("buffet_pitch_dps", 3.0))
		c.roll_velocity = float(c.roll_velocity) + (br * (sin(tt * 1.7 + ph) + 0.6 * sin(tt * 3.3 + ph * 2.0))) * dt * 3.0
		if String(s.get("ds_phase", "glide")) == "glide":
			c.pitch_velocity = float(c.pitch_velocity) + bp * sin(tt * 2.3 + ph) * dt * 3.0
	c.yaw_velocity = move_toward(float(c.yaw_velocity), yaw_in * yaw_rate + bias_sign * bias * 0.5, acc * dt)
	c.roll_velocity = move_toward(float(c.roll_velocity), roll_in * roll_rate + bias_sign * bias, acc * dt)
	if _clear_air(c, 0.0):   # 28 Nov frame-rate hunt: the safe turn tests every collision piece per quarter degree (22 ms a tick near the desert height map); in open air it turns outright
		_turn(c, Vector3.UP, float(c.yaw_velocity) * dt)
		_turn(c, Vector3.RIGHT, float(c.pitch_velocity) * dt)
		_turn(c, Vector3.BACK, float(c.roll_velocity) * dt)
	else:
		if not c.rotate_local_safe(Vector3.UP, float(c.yaw_velocity) * dt): c.yaw_velocity = 0.0
		if not c.rotate_local_safe(Vector3.RIGHT, float(c.pitch_velocity) * dt): c.pitch_velocity = 0.0
		if not c.rotate_local_safe(Vector3.BACK, float(c.roll_velocity) * dt): c.roll_velocity = 0.0
	c.yaw_pending = move_toward(float(c.yaw_pending), 0.0, absf(float(c.yaw_velocity)) * dt + 0.02)
	c.pitch_pending = move_toward(float(c.pitch_pending), 0.0, absf(float(c.pitch_velocity)) * dt + 0.02)
	c.look_yaw = c.rotation.y
	c.look_pitch = c.rotation.x
	nose = nose_deg(c)
	# --- speed and sink (fake physics) --------------------------------------------------------------------------------------------------------------------------
	var v: float = float(s.ds_v)
	var sk: float = float(s.ds_s)
	if space_mode:
		s.fuse = float(s.fuse) + dt
		c.velocity = c.velocity   # drifts on: no thrust, no sink
		if float(s.fuse) >= ds("space_fuse_s", 20.0):
			AirDmg.destroy(c.get_meta("cr66_game") if c.has_meta("cr66_game") else null, c, "space_fuse", {"label": "Burned out"})
			return true
	elif path_model:
		_path_motion(c, s, dt, nose, a, top)
		load("res://fps/v67/s4fix/s4fix.gd").hover_drop(c, s, dt)   # V67S4e #111 (hoverdrop_v67): the drop's own speed and sink replace the glide's (off / not a hover drop: nothing)
		v = float(s.ds_v)
		sk = float(s.ds_s)
	else:
		var push := clampf(-nose / maxf(1.0, ds("push_full_deg", 30.0)), 0.0, 1.0)
		var glide := ds("glide_frac", 0.35) * top + ds("push_speed_frac", 0.25) * top * push
		var sink_target := sink_base + ds("push_sink_mps", 15.0) * push
		var flare := 0.0
		if in_window and nose > 0.0 and not control_no_flare:
			flare = clampf(nose / maxf(0.5, ds("flare_full_deg", 6.0)), 0.0, 1.5)
		var k := 1.0 - exp(-dt / maxf(0.05, ds("relax_s", 3.0)))
		if flare > 0.0:
			v = maxf(0.0, v - ds("flare_bleed_frac_s", 0.06) * top * flare * dt)
			var lift := pow(v / maxf(1.0, ds("glide_frac", 0.35) * top), 2.0)   # no speed, no lift: an early flare runs out
			sk = maxf(0.0, sk - ds("flare_sink_cut_mps2", 14.0) * flare * lift * dt)
			s.ds_flare_t = float(s.ds_flare_t) + dt
		else:
			v += (glide - v) * k
			sk += (sink_target - sk) * minf(1.0, k * 3.0)
		if v < ds("stall_frac", 0.15) * top:
			sk += ds("stall_sink_mps2", 9.0) * dt
			s.ds_stall_t = float(s.ds_stall_t) + dt
		if control_no_limits:
			sk = 0.0
			v = maxf(v, glide)
		var fwd: Vector3 = -c.global_basis.z
		var flat := Vector3(fwd.x, 0.0, fwd.z)
		if flat.length_squared() < 0.0001:
			flat = Vector3(c.velocity.x, 0.0, c.velocity.z)
		flat = flat.normalized() if flat.length_squared() > 0.0001 else Vector3.FORWARD
		c.velocity = flat * v + Vector3.DOWN * sk
	s.ds_v = v
	s.ds_s = sk
	if a <= flare_agl * 1.5:
		s.ds_min_s = minf(float(s.ds_min_s), sk)
	var old_velocity: Vector3 = c.velocity
	var pos_before: Vector3 = c.global_position
	if _pf == -1:
		_pf = 1 if OS.get_environment("REACH_CRASHPROF") == "on" else 0
	var pf := _pf == 1   # measurement only (REACH_CRASHPROF): a slow dead-stick move is printed
	var t0 := Time.get_ticks_usec()
	if L.flag("crashcontact_v66") and _ground_contact(c, old_velocity, dt, top):   # first contact found on the hull's own box against the map's ground: touched down this tick
		if pf and Time.get_ticks_usec() - t0 > 15000:
			print("CRASHPROF deadstick contact+touchdown %.1f ms" % (float(Time.get_ticks_usec() - t0) / 1000.0))
		return true
	var t1 := Time.get_ticks_usec()
	var clear := _clear_air(c, c.velocity.length() * dt)
	if not clear and L.flag("crashcontact_v66") and _clear_but_ground(c, c.velocity.length() * dt):
		clear = true   # only the desert ground is in reach, and the hull's own points just showed this step stays above it: no shape slide (it cost 0.9-2.1 s on the first contact at 450 m/s)
	var t2 := Time.get_ticks_usec()
	if clear:   # open air this tick (rays): moved outright; the hull's shape query only runs when something is within reach
		c.global_position += c.velocity * dt
	else:
		c.move_and_slide()
	if pf and Time.get_ticks_usec() - t0 > 15000:
		print("CRASHPROF deadstick contact %.1f clear_air %.1f move %.1f ms (clear %s)" % [float(t1 - t0) / 1000.0, float(t2 - t1) / 1000.0, float(Time.get_ticks_usec() - t2) / 1000.0, str(clear)])
	c.real_speed = c.global_position.distance_to(pos_before) / maxf(dt, 0.0001)
	c.plane_speed = v
	s.ds_agl = agl(c)
	c.flight_message = "DISABLED · %s jammed · %d m · sink %.0f m/s · %s" % [jam.to_upper(), int(minf(float(s.ds_agl), 9999.0)), sk,
		(("FLARE: pull up now" if in_window else "flare below %d m" % int(flare_agl)) if not path_model else ("PULL UP NOW" if float(s.ds_agl) <= _path_window(c, s) and String(s.get("ds_phase", "glide")) == "glide" else String(s.get("ds_phase", "glide")).to_upper()))]
	c.load_value = 0.9
	c.model.rotation = Vector3.ZERO
	# --- touchdown: the first contact ---------------------------------------------------------------------------------------------------------------------------
	if c.get_slide_collision_count() > 0:
		var best: Vector3 = Vector3.ZERO
		var hit_obj: Object = null
		for i in range(c.get_slide_collision_count()):
			var col: KinematicCollision3D = c.get_slide_collision(i)
			var n: Vector3 = col.get_normal()
			if n.is_finite() and (best == Vector3.ZERO or n.y > best.y):
				best = n
				hit_obj = col.get_collider()
		if best != Vector3.ZERO:
			var M = load("res://fps/v66/crash/mgr.gd")
			var m = M.get_for(c.get_meta("cr66_game") if c.has_meta("cr66_game") else null, c)
			if m != null and L.flag("crashcontact_v66") and best.y > 0.7 and m.game != null and m.game.get("desert_v66") == true and m.low_gap(c, c.global_transform) > 0.3:
				# the craft's collision proxy met the ground while its real hull is still clear of it: not a touchdown yet (the point test above finds it)
				c.global_position = pos_before + old_velocity * dt
				c.velocity = old_velocity
				return true
			var j := judge(c, old_velocity, best, top)
			if m != null:
				m.on_touchdown(c, j, hit_obj)
	return true


# ---- the glide-path model (Costa 27 Nov 21:17Z: "engine is down and they are flying down at like 15-25 degrees fast") -----------------------------------------
## The flight path follows the nose. At height the nose stays between glide_min_deg and glide_max_deg below the horizon (it sags to glide_deg; the pilot can push
## steeper, never shallower than glide_min_deg). Speed follows the angle (steeper = faster), about glide_frac x the craft's top speed. In the last window above
## the ground a pull starts THE FLARE, a fixed manoeuvre of flare_s by size: the sink falls as (1 - u)^1.5, the speed bleeds flare_bleed of itself, the nose comes up
## to flare_nose_deg. After it the craft floats at float_sink_mps, bleeding float_bleed_mps2, until it touches or falls under stall_frac x glide speed and drops.
## Too late: it hits while the sink is still high. Too early: it floats, stalls and drops from height. Right: a fast belly-in that skids.

static func glide_v(c, top: float, angle: float) -> float:
	var g := ds("glide_deg", 20.0)
	var base := float(AirDmg.row(c).get("glide_frac", ds("glide_frac_path", 0.30))) * top
	return base * (1.0 + ds("speed_per_angle", 0.5) * (angle - g) / maxf(1.0, g))


static func _flare_s(c) -> float:
	return float(L.class_row(AirDmg.aid(c)).get("flare_s", 1.2))


## Height (m) under which a pull starts the flare: generous; pulling early is its own mistake (the float runs out of speed).
static func _path_window(c, s: Dictionary) -> float:
	return maxf(20.0, float(s.get("ds_s", 30.0)) * ds("window_s", 3.0))


static func _path_pitch(c, s: Dictionary, nose: float, pitch_in: float, a: float, pitch_rate: float, dt: float) -> float:
	var phase := String(s.get("ds_phase", "glide"))
	if phase == "glide":
		if pitch_in > 0.3 and a <= _path_window(c, s):
			s.ds_phase = "flare"
			s.ds_flare_u = 0.0
			s.ds_flare_s0 = float(s.get("ds_s", 30.0))
			s.ds_flare_v0 = float(s.get("ds_v", 60.0))
			s.ds_flare_nose0 = nose
			s.ds_flare_agl0 = a
			phase = "flare"
		else:
			var lo := -ds("glide_max_deg", 38.0)
			var hi := -ds("glide_min_deg", 12.0)
			var want := pitch_in * pitch_rate
			if nose >= hi and want > 0.0:
				want = 0.0
			if nose > hi + 0.5 or (absf(pitch_in) < 0.1 and nose > -ds("glide_deg", 20.0) + 0.5):
				want = -deg_to_rad(ds("sag_dps", 12.0))   # no lift: the nose falls to the glide angle
			if nose < lo and want < 0.0:
				want = 0.0
			return want
	if phase == "flare":
		var tgt: float = lerpf(float(s.ds_flare_nose0), ds("flare_nose_deg", 3.0), pow(clampf(float(s.ds_flare_u), 0.0, 1.0), 0.7))
		return clampf(deg_to_rad(tgt - nose) * 6.0, -1.5, 1.5)
	if phase == "float":
		return clampf(deg_to_rad(ds("flare_nose_deg", 3.0) - nose) * 4.0, -1.0, 1.0)
	return -deg_to_rad(15.0)   # stall: the nose drops


static func _path_motion(c, s: Dictionary, dt: float, nose: float, a: float, top: float) -> void:
	var phase := String(s.get("ds_phase", "glide"))
	var v: float = float(s.ds_v)
	var sk: float = float(s.ds_s)
	var gv := glide_v(c, top, maxf(-nose, ds("glide_min_deg", 12.0)))
	if not s.has("ds_path_init"):
		s.ds_path_init = true
		v = maxf(v, gv * 0.8)
		s.ds_fall = 0.0
	if phase == "glide":
		v += (gv - v) * (1.0 - exp(-dt / maxf(0.05, ds("relax_s_path", 1.5))))
		sk = v * sin(deg_to_rad(maxf(-nose, 0.0)))
	elif phase == "flare":
		s.ds_flare_u = float(s.ds_flare_u) + dt / maxf(0.1, _flare_s(c))
		var u := clampf(float(s.ds_flare_u), 0.0, 1.0)
		if control_no_flare:
			u = 0.0
		sk = float(s.ds_flare_s0) * pow(1.0 - u, 1.5)
		v = float(s.ds_flare_v0) * (1.0 - ds("flare_bleed", 0.3) * u)
		s.ds_flare_t = float(s.ds_flare_t) + dt
		sk = maxf(sk, ds("float_sink_mps", 6.0) * minf(1.0, u * 1.5))
		if float(s.ds_flare_u) >= 1.0 and not control_no_flare:
			s.ds_phase = "float"
	elif phase == "float":
		v = maxf(0.0, v - ds("float_bleed_mps2", 6.0) * dt)
		sk = ds("float_sink_mps", 6.0)
		if v < ds("stall_frac_path", 0.42) * glide_v(c, top, ds("glide_deg", 20.0)):
			s.ds_phase = "stall"
	if String(s.get("ds_phase", "glide")) == "stall":
		s.ds_fall = float(s.get("ds_fall", 0.0)) + 9.8 * dt
		v = maxf(0.0, v - 4.0 * dt)
		sk = ds("float_sink_mps", 6.0) + float(s.ds_fall)
		s.ds_stall_t = float(s.ds_stall_t) + dt
	var fwd: Vector3 = -c.global_basis.z
	var flat := Vector3(fwd.x, 0.0, fwd.z)
	flat = flat.normalized() if flat.length_squared() > 0.0001 else Vector3.FORWARD
	c.velocity = flat * v + Vector3.DOWN * sk
	s.ds_v = v
	s.ds_s = sk


## The numbers at first contact: sink (closing speed into the surface), tilt (hull up vs surface normal; 90 on a wall), ground share (sliding speed / top).
static func judge(c, vel: Vector3, n: Vector3, top: float) -> Dictionary:
	var sink := maxf(0.0, -vel.dot(n))
	var slide := (vel - n * vel.dot(n)).length()
	var tilt: float
	if n.y > 0.5:
		tilt = rad_to_deg((c.global_basis.y as Vector3).angle_to(n))
	else:   # a wall or a steep face: the closing speed into it is the "sink"; the tilt is the hull's own lean from upright (a slow bump is not a nose-in)
		tilt = rad_to_deg((c.global_basis.y as Vector3).angle_to(Vector3.UP))
	var gfrac := slide / maxf(1.0, top)
	var o := outcome(sink, tilt, gfrac)
	o["sink"] = sink
	o["tilt"] = tilt
	o["ground_frac"] = gfrac
	o["slide_mps"] = slide
	o["normal"] = n
	return o


## Pure rule (the gauge's unit arm calls it): {outcome: belly|hard|fatal, severity 0..1 within hard, worst: which column decided}.
static func outcome(sink: float, tilt: float, gfrac: float) -> Dictionary:
	var b: Dictionary = L.sub("touchdown", "belly", {"sink_mps": 8.0, "tilt_deg": 15.0, "ground_frac": 0.25})
	var h: Dictionary = L.sub("touchdown", "hard", {"sink_mps": 18.0, "tilt_deg": 35.0, "ground_frac": 0.5})
	var cols := [["sink", sink, float(b.sink_mps), float(h.sink_mps)], ["tilt", tilt, float(b.tilt_deg), float(h.tilt_deg)], ["ground", gfrac, float(b.ground_frac), float(h.ground_frac)]]
	var worst := ""
	var level := 0   # 0 belly, 1 hard, 2 fatal
	var sev := 0.0
	for col in cols:
		var x: float = col[1]
		var lv := 0
		if x > float(col[3]):
			lv = 2
		elif x > float(col[2]):
			lv = 1
		var frac := clampf((x - float(col[2])) / maxf(0.0001, float(col[3]) - float(col[2])), 0.0, 1.0)
		if lv > level or (lv == level and lv == 1 and frac > sev):
			worst = String(col[0])
			level = maxi(level, lv)
			if lv == 1:
				sev = maxf(sev, frac)
	return {"outcome": ["belly", "hard", "fatal"][level], "severity": sev, "worst": worst}


## crashcontact_v66 (28 Nov, the outside observer: a dead-stick Pelican's nose went 2-4 m into the sand before its touchdown fired, because the move's
## collision only met the ground at the craft's few proxy boxes). The hull's whole box against the map's ground height (the desert's analytic terrain):
## if this tick's move would put any corner under the ground, move only to the first contact, and judge the touchdown there.
static func _ground_contact(c, vel: Vector3, dt: float, top: float) -> bool:
	var M = load("res://fps/v66/crash/mgr.gd")
	var m = M.get_for(c.get_meta("cr66_game") if c.has_meta("cr66_game") else null, c)
	if m == null or m.game == null or m.game.get("desert_v66") != true:
		return false
	var xf: Transform3D = c.global_transform
	var step := vel * dt
	var worst := 1.0
	var at := Vector3.ZERO
	var hit_lp := Vector3.ZERO
	for lp in m.local_pts(c):   # the hull's own collision points (a box corner would touch first on a banked hull, metres above the real underside)
		var p0: Vector3 = xf * lp
		var p1: Vector3 = p0 + step
		var h1: float = m._ground_h(p1)
		if p1.y > h1:
			continue
		var h0: float = m._ground_h(p0)
		var d0 := p0.y - h0
		var d1 := p1.y - h1
		var f := clampf(d0 / maxf(0.0001, d0 - d1), 0.0, 1.0) if d0 > 0.0 else 0.0
		if f < worst:
			worst = f
			at = p0 + step * f
			hit_lp = lp
	if worst >= 1.0:
		return false
	c.global_position += step * worst
	var e := 1.5
	var n := Vector3(m._ground_h(at + Vector3(-e, 0, 0)) - m._ground_h(at + Vector3(e, 0, 0)), 2.0 * e, m._ground_h(at + Vector3(0, 0, -e)) - m._ground_h(at + Vector3(0, 0, e))).normalized()
	c.real_speed = vel.length()
	m.log_rows.append({"ev": "ground_contact", "craft": String(c.name), "at": at, "frac": snappedf(worst, 0.01), "pt_local": hit_lp.snapped(Vector3.ONE * 0.01), "n_pts": m.local_pts(c).size()})
	m.on_touchdown(c, judge(c, vel, n, top), null)
	return true




## crashcontact_v66 (29 Nov, cause of the vehicle sweep's 470 ms "tick sabre" freeze, measured: the craft's move_and_slide against the desert's ground tiles took
## 886 ms and 2122 ms on the frame of first contact at 450 m/s, then 13 ms a tick). The ground is handled by the point test above (_ground_contact, the
## analytic height), so the shape slide is only needed for what is not ground: rays along the move from the hull's centre and both ends, ground tiles skipped.
static func _clear_but_ground(c, step: float) -> bool:
	var M = load("res://fps/v66/crash/mgr.gd")
	var m = M.get_for(c.get_meta("cr66_game") if c.has_meta("cr66_game") else null, c)
	if m == null or m.game == null or m.game.get("desert_v66") != true:
		return false
	var v: Vector3 = c.velocity
	if v.length_squared() < 0.01:
		return false
	var bx: AABB = M._box_static(c)
	var reach := step + 3.0
	var space: PhysicsDirectSpaceState3D = c.get_world_3d().direct_space_state
	var dir := v.normalized()
	for lp in [bx.get_center(), Vector3(bx.position.x, bx.get_center().y, bx.get_center().z), Vector3(bx.end.x, bx.get_center().y, bx.get_center().z),
			Vector3(bx.get_center().x, bx.position.y, bx.get_center().z)]:
		var from: Vector3 = c.global_transform * lp
		var ex: Array = [c.get_rid()]
		for _i in 4:
			var hit := space.intersect_ray(PhysicsRayQueryParameters3D.create(from, from + dir * reach, 1, ex))
			if hit.is_empty():
				break
			var col = hit.get("collider")
			if col != null and String((col as Node).name).begins_with("DesTile_"):
				ex.append(hit.get("rid"))
				continue
			return false   # a building, a rock, a vehicle: the real slide
	return true
