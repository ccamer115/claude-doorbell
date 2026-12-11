## ROLLTAKEOFF (rolltakeoff_v69, cloud thread 9 Dec 2026). Fiction: a video game.
## Costa 9 Dec 22:05Z: "For flying vehicles let's make them take off like normal ones, with their landing wheels rolling until they gain the lift they need."
## A fixed-wing craft (no HOVER mode; ids in data values.wheeled) on the ground no longer hops on Space. W raises the lever, the craft rolls on its wheels,
## the wings make lift from the SAME step STALLFLIGHT flies on (FreeFallV68.step_velocity with StallV69's thrust), and the wheels leave the ground when
## lift beats weight. NO FLIGHT ASSISTS (Costa 30 Nov): nothing here pulls the nose up, throttles or steers. Hands off it rolls until something stops it.
## The ground is the only thing added: it carries what the wings do not, the wheels drag a little, grip sideways, brake on Q, and the tail cannot go
## below the ground (rotate_max_deg). The brake is S held with the lever at the bottom (or Q where bound). Once the main wheels are handover_m up, flight_state becomes "flight" and StallV69 gets the velocity untouched.
## While it rolls flight_state stays "parked" (gear stays down, no exit: can_exit wants under 0.6 m/s) and the state lives in meta "rt69".
## rollland_v69 (second switch): a wheeled craft that comes down on its wheels softer than gear_sink_max_mps, near the ground's angle, rolls out instead
## of going to the flight collision rules. Off: touching down in flight is what it was (ground scrape / crash / the Space landing).
## One hook in fps/actors/dropship/controller.gd tick_plane, before the parked/Space block: `if RollV69.tick(self,dt,cmd,space_edge): return`.
## Both switches OFF (or stallflight_v69 OFF, or any other craft): tick() returns false at once and nothing is touched.
## Red controls (env REACH_ROLLTAKEOFF_CONTROL, never set in the game): autorotate (the nose comes up by itself at flying speed: the assist this must
## not have), nolift (wings carry nothing: it can never leave), noground (the ground carries nothing), nogrip (tyres never hold sideways),
## nobrake (Q does nothing), hop (Space still starts the old takeoff), earlyrotate (the nose lifts at any speed).
extends RefCounted

const DATA := "res://data/v69/rolltakeoff.json"
const SF := preload("res://fps/v69/stallflight/stallflight.gd")
const FF := preload("res://fps/v68/freefall/freefall.gd")
const G := 9.8

static var _data = null
static var _flags: Dictionary = {}
static var _ctl = null
static var override: Dictionary = {}   ## gauges only
static var _cid := ""
static var stats := {"roll": 0, "handover": 0, "touchdown": 0, "hard": 0, "obstacle": 0, "space": 0}


static func data() -> Dictionary:
	if _data == null:
		var d = JSON.parse_string(FileAccess.get_file_as_string(DATA)) if FileAccess.file_exists(DATA) else null
		_data = d if d is Dictionary else {}
		for kv in OS.get_environment("REACH_ROLLTAKEOFF_SET").split(",", false):   # gauges only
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
	return flag("rolltakeoff_v69") and SF.on()


static func land_on() -> bool:
	return on() and flag("rollland_v69")


static func ctl(name: String) -> bool:
	if override.has("control"):
		return String(override["control"]) == name
	if _ctl == null:
		_ctl = OS.get_environment("REACH_ROLLTAKEOFF_CONTROL").strip_edges().to_lower()
	return String(_ctl) == name


static func force_off() -> void:   ## OLDMODEL put-back
	_flags["rolltakeoff_v69"] = false
	_flags["rollland_v69"] = false


static func reset() -> void:
	_data = null
	_flags.clear()
	_ctl = null


# ---- pure parts (no Node) --------------------------------------------------------------------------------------------------------------------------------

## Is this actor id a wheeled fixed-wing craft (the data list)?
static func wheeled(id: String) -> bool:
	var w = (data().get("values", {}) as Dictionary).get("wheeled", [])
	return w is Array and (w as Array).has(id)


## The fastest the nose wheel may turn the craft (rad/s) at ground speed v: the steering lock, the tightest circle, and what the tyres can hold.
static func steer_cap(v: float, steer_dps: float, radius_m: float, grip_g: float) -> float:
	var cap := minf(deg_to_rad(steer_dps), absf(v) / maxf(0.1, radius_m))
	if absf(v) > 0.01:
		cap = minf(cap, grip_g * G / absf(v))
	return maxf(0.0, cap)


## The share of the weight (0..1) the wheels carry: what gravity, lift, drag and thrust together leave pushing into the ground (acc_n = their
## acceleration along the ground's normal, m/s^2; negative = into the ground).
static func wheel_load(acc_n: float) -> float:
	return clampf(-acc_n / G, 0.0, 1.0)


## Speed along the ground after the wheels' drag (and brake) for one tick: never reverses it.
static func wheel_slow(v: float, decel: float, dt: float) -> float:
	return move_toward(v, 0.0, maxf(0.0, decel) * dt)


## May the tail lift the nose wheel? Only with air over it: at or above rotate_frac x stall speed.
static func can_rotate(v: float, vs: float, frac: float) -> bool:
	return ctl("earlyrotate") or v >= frac * vs


## The level ground speed at which full ground pull (rot_deg of nose-up, under the stall angle) carries the weight: vs x sqrt(stall_deg / rot_deg).
static func liftoff_mps(vs: float, stall_deg: float, rot_deg: float) -> float:
	return vs * sqrt(maxf(1.0, stall_deg / maxf(0.1, minf(rot_deg, stall_deg))))


## The slowest speed the craft can FLY AWAY at: where full-lever thrust first covers the drag of carrying its own weight (under it a nose-up craft
## only slows down). This is the speed the HUD calls "flying speed": honest, above the stall speed. tg = full-lever thrust in g at a speed (Callable).
static func fly_mps(vs: float, vr: float, lift_g: float, drag_g: float, induced: float, tg: Callable, top: float) -> float:
	var v := vs
	while v < top:
		if float(tg.call(v)) >= SF.level_drag_g(v, vr, lift_g, drag_g, induced) and lift_g * (v / vr) * (v / vr) >= 1.0:
			return v
		v += 0.5
	return top


## The ground's normal from the points under the wheels (Newell's method round their centre). Fewer than 3 points: UP.
static func ground_normal(pts: Array) -> Vector3:
	if pts.size() < 3:
		return Vector3.UP
	var c := Vector3.ZERO
	for p in pts:
		c += p
	c /= float(pts.size())
	var order := pts.duplicate()
	order.sort_custom(func(a, b): return atan2(a.z - c.z, a.x - c.x) < atan2(b.z - c.z, b.x - c.x))
	var n := Vector3.ZERO
	for i in range(order.size()):
		var a: Vector3 = order[i]
		var b: Vector3 = order[(i + 1) % order.size()]
		n.x += (a.y - b.y) * (a.z + b.z)
		n.y += (a.z - b.z) * (a.x + b.x)
		n.z += (a.x - b.x) * (a.y + b.y)
	if n.length_squared() < 1e-9:
		return Vector3.UP
	n = n.normalized()
	return n if n.y > 0.0 else -n


## The hull's basis sitting on ground of normal n, pointing along `heading` (any vector; its part along the ground is used), nose raised rot rad.
static func ground_basis(heading: Vector3, n: Vector3, rot: float) -> Basis:
	var f := heading - n * heading.dot(n)
	if f.length_squared() < 1e-8:
		f = Vector3.FORWARD - n * Vector3.FORWARD.dot(n)
	f = f.normalized()
	var right := f.cross(n).normalized()
	return Basis(right, n, -f) * Basis(Vector3.RIGHT, rot)


# ---- the craft -------------------------------------------------------------------------------------------------------------------------------------------

static func st(c) -> Dictionary:
	if not (c as Object).has_meta("rt69"):
		(c as Object).set_meta("rt69", {"roll": false})
	return (c as Object).get_meta("rt69")


static func rolling(c) -> bool:
	return c != null and (c as Object).has_meta("rt69") and bool(((c as Object).get_meta("rt69") as Dictionary).get("roll", false))


static func mine(c) -> bool:
	if not on() or c == null or not wheeled(String(c.actor_id)) or c.get("dropmode_v65") != null:
		return false
	if bool(c.in_space) or float(c.bay_scale) < 1.0 or String(c.crash_state) != "":
		return false
	if val("desert_only", 1.0) > 0.5:
		var p = (c as Node).get_parent()
		if p == null or p.get("desert_v66") != true:
			return false
	return true


static func _ex(c) -> Array:
	if ResourceLoader.exists("res://fps/v66/pelmode/pelmode.gd"):
		return load("res://fps/v66/pelmode/pelmode.gd").gear_ex(c)
	return [(c as CollisionObject3D).get_rid()]


## The ground under each wheel of the hull at transform xf: {pts: world ground points, floor_y: the origin height at which the lowest wheel just
## touches (-INF with no ground under any wheel)}. `ride` = the wheel point's height above its ground when parked.
static func ground(c, xf: Transform3D, ride: float) -> Dictionary:
	var space: PhysicsDirectSpaceState3D = (c as Node3D).get_world_3d().direct_space_state
	var ex := _ex(c)
	var pts: Array = []
	var floor_y := -INF
	for p in c.gear:
		var a: Vector3 = xf * (p as Vector3)
		var q := PhysicsRayQueryParameters3D.create(a + Vector3.UP * 3.0, a + Vector3.DOWN * 12.0, 1 | 4, ex)
		var hit := space.intersect_ray(q)
		if hit.is_empty() or (hit.normal as Vector3).y < 0.5:
			continue
		pts.append(hit.position)
		floor_y = maxf(floor_y, xf.origin.y + ((hit.position as Vector3).y + ride - a.y))
	return {"pts": pts, "floor_y": floor_y}


## The parked wheel-point height above the ground (measured, never guessed): the mean over the wheels with ground under them.
static func measure_ride(c) -> float:
	var space: PhysicsDirectSpaceState3D = (c as Node3D).get_world_3d().direct_space_state
	var ex := _ex(c)
	var sum := 0.0
	var n := 0
	for p in c.gear:
		var a: Vector3 = (c as Node3D).global_transform * (p as Vector3)
		var hit := space.intersect_ray(PhysicsRayQueryParameters3D.create(a + Vector3.UP * 0.5, a + Vector3.DOWN * 2.0, 1 | 4, ex))
		if not hit.is_empty():
			sum += a.y - (hit.position as Vector3).y
			n += 1
	return sum / float(n) if n > 0 else 0.2


## Something solid ahead of the nose or a wing within this tick's travel (ground-like slopes are not obstacles).
static func blocked(c, b: Basis, pos: Vector3, vel: Vector3, dt: float) -> bool:
	var sp := vel.length()
	if sp < 0.05:
		return false
	var hw := 1.0
	var front := 1.0
	var top := 0.0
	for p in c.gear:
		hw = maxf(hw, absf((p as Vector3).x))
		front = maxf(front, -(p as Vector3).z)
		top = maxf(top, (p as Vector3).y)
	var space: PhysicsDirectSpaceState3D = (c as Node3D).get_world_3d().direct_space_state
	var ex := _ex(c)
	var dir := vel / sp
	for x in [-hw - 1.0, 0.0, hw + 1.0]:
		var a: Vector3 = pos + b * Vector3(x, top + 1.2, 0.0)
		var hit := space.intersect_ray(PhysicsRayQueryParameters3D.create(a, a + dir * (front + 2.0 + sp * dt), 1 | 2 | 4, ex))
		if not hit.is_empty() and (hit.normal as Vector3).y < 0.7:
			return true
	return false


## STALLFLIGHT's thrust and air numbers for this craft, laid over the free-fall step (the same set StallV69.travel builds). Returns what was there.
static func _air(c, s: Dictionary, spd: float, braking: bool) -> Dictionary:
	SF._cid = String(c.actor_id)
	var tops: Vector3 = SF._tops(c)
	var keep := {"over": FF.override, "cid": FF._cid}
	FF._cid = String(c.actor_id)
	var lift_g := FF.val("lift_g", 2.0)
	var drag_g := FF.val("drag_g", 0.08)
	var induced := FF.val("induced", 3.2)
	var vr := SF.val("vref_mps", SF.val("vref_top_frac", 0.4) * tops.x)
	var base := SF.level_drag_g(tops.y, vr, lift_g, drag_g, induced)
	var tg := SF.thrust_g(spd, tops.y, base, SF.val("thrust_static_g", 0.6) * clampf(tops.y / tops.x, 0.0, 1.0))
	var over: Dictionary = (FF.override as Dictionary).duplicate()
	over["damage_drag_g"] = 0.0
	over["thrust_g"] = tg
	over["vref_mps"] = vr
	over["q_cap"] = maxf(FF.val("q_cap", 12.0), pow(1.15 * maxf(tops.z, tops.x) / vr, 2.0))
	if ctl("nolift"):
		over["lift_g"] = 0.0
	s.vr = vr
	s.vs = SF.stall_mps(vr, lift_g)
	s.stall_deg = maxf(0.1, FF.val("stall_deg", 18.0))
	s.tg = tg
	if not s.has("fly") or float(s.get("fly_top", 0.0)) != tops.y:
		var st_g := SF.val("thrust_static_g", 0.6) * clampf(tops.y / tops.x, 0.0, 1.0)
		s.fly = fly_mps(float(s.vs), vr, lift_g, drag_g, induced, func(v): return SF.thrust_g(v, tops.y, base, st_g), tops.y)
		s.fly_top = tops.y
	FF.override = over
	return keep


## Hand the craft to STALLFLIGHT with its velocity as it is (the flight tick would otherwise restart it along the nose and lose the climb).
static func _to_flight(c, s: Dictionary, vel: Vector3, pos_before: Vector3, dt: float, msg: String) -> void:
	s.roll = false
	c.flight_state = "flight"
	c.velocity = vel
	c.plane_speed = maxf(0.0, vel.dot(-(c as Node3D).global_basis.z))
	c.landed = false
	c.flight_message = msg
	var f: Dictionary = SF.st(c)
	f.clear()
	f.v = vel
	f.pos = pos_before
	f.dt = dt
	f.frame = Engine.get_physics_frames()
	f.thr = float(s.get("thr", c.throttle))
	f.swing = false
	f.wp = 0.0
	f.wy = 0.0
	f.tr = false
	f.tr_t = 0.0
	f.tr_k = 0.0
	f.bo = false
	s.air_t = 0.0


## The hook. true = this tick was the ground's (the caller returns); false = not ours, tick_plane carries on as it always did.
static func tick(c, dt: float, cmd: Dictionary, space_edge: bool) -> bool:
	if not flag("rolltakeoff_v69"):
		return false
	var has: bool = (c as Object).has_meta("rt69")
	if not mine(c):
		if has:
			(c as Object).remove_meta("rt69")
		return false
	_cid = String(c.actor_id)
	var s := st(c)
	var state := String(c.flight_state)
	if state == "parked" and not bool(s.roll):
		return _parked(c, s, dt, cmd, space_edge)
	if state == "parked" and bool(s.roll):
		return _roll(c, s, dt, cmd, space_edge)
	if state == "flight" and land_on() and bool(c.occupied) and _touchdown(c, s, dt):
		return _roll(c, s, dt, cmd, false)
	s.roll = false
	return false


static func _parked(c, s: Dictionary, dt: float, cmd: Dictionary, space_edge: bool) -> bool:
	if space_edge and ctl("hop"):
		return false   # red control: the old Space takeoff
	if not bool(c.occupied):
		return false   # an empty parked craft is the controller's own
	if not s.has("ride"):
		s.ride = measure_ride(c)
	var move: Vector2 = cmd.get("move", Vector2.ZERO)
	if bool(c.occupied) and move.y < -0.01 and not bool(cmd.get("brake", false)):
		if int(c.contact_count) == 4:
			s.ride = measure_ride(c)
		s.roll = true
		s.v = Vector3.ZERO
		s.thr = 0.0
		s.rot = 0.0
		s.n = (c as Node3D).global_basis.y.normalized()
		s.h = 0.0
		return _roll(c, s, dt, cmd, space_edge)
	# parked, lever down: exactly the controller's own parked tick
	c.throttle = 0
	c.plane_speed = 0
	c.velocity = Vector3.ZERO
	c.landed = int(c.contact_count) == 4
	c.boost_active = false
	c.load_value = 0.1
	c.yaw_pending = 0
	c.pitch_pending = 0
	if space_edge:
		stats.space = int(stats.space) + 1
		c.flight_message = "NO HOP · hold W to roll · pull up at flying speed"
	elif bool(c.occupied) and not String(c.flight_message).begins_with("NO HOP"):
		c.flight_message = "PARKED · W roll · E exit"
	return true


static func _roll(c, s: Dictionary, dt: float, cmd: Dictionary, space_edge: bool) -> bool:
	stats.roll = int(stats.roll) + 1
	var n3: Node3D = c
	var t: Dictionary = c.tuning
	var seated: bool = bool(c.occupied)
	var move: Vector2 = cmd.get("move", Vector2.ZERO) if seated else Vector2.ZERO
	# The wheel brake: S held with the lever already at the bottom (the build has no Q key: bfnoq_v66), or Q where it is still bound. An empty rolling craft brakes itself.
	var s_brake: bool = seated and move.y > 0.01 and float(c.throttle) <= 0.001
	var braking: bool = (seated and (s_brake or bool(cmd.get("brake", false))) and not ctl("nobrake")) or not seated
	var vel: Vector3 = s.v
	var spd := vel.length()
	var nrm: Vector3 = s.n
	var on_ground: bool = float(s.h) <= 0.02
	# --- the lever: the controller's own rule
	if seated:
		c.throttle = clampf(float(c.throttle) - move.y * float(t.get("throttleRate", 0.55)) * dt, 0.0, 1.0)
	else:
		c.throttle = 0.0
	s.thr = float(s.thr) + ((0.0 if braking else float(c.throttle)) - float(s.thr)) * (1.0 - exp(-dt / maxf(0.01, SF.val("spool_s", 0.8))))
	var keep := _air(c, s, spd, braking)
	var vs: float = s.vs
	# --- the stick: the controller's own rate rule; on the wheels the nose wheel steers (lock, circle, grip) and the tail can only lift the nose with air over it
	var acc := float(t.get("angularAcceleration", 0.5))
	var yaw_rate := float(t.get("yawRate", 0.5))
	var pitch_rate := float(t.get("pitchRate", 0.5))
	var want_yaw := clampf(float(c.yaw_pending) * 2.5 - float(cmd.get("yaw", 0)) * yaw_rate, -yaw_rate, yaw_rate) if seated else 0.0
	var want_pitch := clampf(float(c.pitch_pending) * 2.5 + float(cmd.get("pitch", 0)) * pitch_rate, -pitch_rate, pitch_rate) if seated else 0.0
	if on_ground:
		var cap := steer_cap(spd, val("steer_dps", 30.0), val("turn_radius_m", 14.0), 99.0 if ctl("nogrip") else val("grip_g", 0.8))
		want_yaw = clampf(want_yaw, -cap, cap)
	want_pitch *= FF.soft(spd)
	var rot_ok := can_rotate(spd, vs, val("rotate_frac", 0.6))
	if ctl("autorotate") and spd >= vs:
		want_pitch = pitch_rate   # red control: the assist this must not have
	if not rot_ok:
		want_pitch = -deg_to_rad(val("nose_settle_dps", 12.0)) if float(s.rot) > 0.0 else 0.0   # no air over the tail: the nose wheel comes down under its own weight
	c.yaw_velocity = move_toward(float(c.yaw_velocity), want_yaw, acc * dt)
	c.pitch_velocity = move_toward(float(c.pitch_velocity), want_pitch, acc * dt)
	c.roll_velocity = 0.0
	var rot_max := deg_to_rad(val("rotate_max_deg", 14.0))
	var rot := clampf(float(s.rot) + float(c.pitch_velocity) * dt, 0.0, rot_max)
	if (rot <= 0.0 and float(c.pitch_velocity) < 0.0) or (rot >= rot_max and float(c.pitch_velocity) > 0.0):
		c.pitch_velocity = 0.0   # the nose wheel is down / the tail is on the ground
	s.rot = rot
	c.yaw_pending = move_toward(float(c.yaw_pending), 0.0, maxf(absf(float(c.yaw_velocity)), 0.2) * dt)
	c.pitch_pending = move_toward(float(c.pitch_pending), 0.0, maxf(absf(float(c.pitch_velocity)), 0.2) * dt)
	var heading: Vector3 = (-n3.global_basis.z).rotated(nrm, float(c.yaw_velocity) * dt)
	var b := ground_basis(heading, nrm, rot)
	# --- the air: the same step STALLFLIGHT flies (weight, lift, drag, thrust along the nose)
	var r := FF.step_velocity(b, vel, float(s.vr), dt, float(s.thr))
	FF.override = keep.over
	FF._cid = keep.cid
	var nv: Vector3 = r.vel
	# --- the ground: carries what the wings do not, drags the wheels, holds them sideways
	var wl := 0.0
	if on_ground and not ctl("noground"):
		var acc_n := (nv - vel).dot(nrm) / maxf(dt, 0.0001)
		wl = wheel_load(acc_n)
		var vn := nv.dot(nrm)
		if vn < 0.0:
			nv -= nrm * vn
		var right := b.x
		var lat := nv.dot(right)
		if not ctl("nogrip"):
			nv -= right * (lat - move_toward(lat, 0.0, val("grip_g", 0.8) * G * wl * dt))   # tyres hold sideways up to their grip; past it, a skid
		var along := nv.length()
		if along > 0.0001:
			var decel := (val("wheel_drag_g", 0.03) + (val("brake_g", 1.0) if braking else 0.0)) * G * wl
			nv *= wheel_slow(along, decel, dt) / along
		var fwd_g := -b.z
		if nv.dot(fwd_g) < 0.0:
			nv -= fwd_g * nv.dot(fwd_g)   # GUESS: the wheels never roll backwards (no reverse taxi, no rolling back down a slope)
	vel = nv
	spd = vel.length()
	# --- something solid ahead: slow = it stops there; at speed it is a crash, and the flight collision rules judge it
	if blocked(c, b, n3.global_position, vel, dt):
		stats.obstacle = int(stats.obstacle) + 1
		if spd < val("obstacle_stop_mps", 6.0):
			vel = Vector3.ZERO
			spd = 0.0
		else:
			n3.global_basis = b
			_to_flight(c, s, vel, n3.global_position - vel * dt, dt, "FLIGHT · W/S throttle · A/D roll")
			return false
	# --- move, then stand the wheels on the ground under them
	var pos_before := n3.global_position
	var pos := pos_before + vel * dt
	var gr := ground(c, Transform3D(b, pos), float(s.ride))
	var floor_y: float = -INF if ctl("noground") else float(gr.floor_y)
	if not on_ground and pos.y <= floor_y and -vel.dot(nrm) > val("gear_sink_max_mps", 5.0):
		stats.hard = int(stats.hard) + 1   # came back down harder than the wheels take: the flight collision rules judge it
		n3.global_basis = b
		_to_flight(c, s, vel, pos_before - vel * dt, dt, "FLIGHT · W/S throttle · A/D roll")
		return false
	if pos.y <= floor_y:
		pos.y = floor_y
	s.h = pos.y - floor_y if floor_y > -INF else 999.0
	if float(s.h) <= 0.02 and (gr.pts as Array).size() >= 3:
		var k := 1.0 - exp(-dt / maxf(0.01, val("normal_tau_s", 0.15)))
		s.n = (nrm.lerp(ground_normal(gr.pts), k)).normalized()
		var vn2 := vel.dot(s.n as Vector3)
		if vn2 < 0.0:
			vel -= (s.n as Vector3) * vn2
	n3.global_transform = Transform3D(b, pos)
	s.v = vel
	c.velocity = vel
	c.plane_speed = maxf(0.0, vel.dot(-b.z))
	c.real_speed = pos.distance_to(pos_before) / maxf(dt, 0.0001)
	c.impact = 0.0
	c.contact_count = c.support_count()
	c.landed = spd < 0.6 and int(c.contact_count) == 4
	c.boost_active = false
	c.load_value = clampf(0.3 + float(s.thr) * 0.4, 0.1, 1.0)
	c.look_yaw = n3.rotation.y
	c.look_pitch = n3.rotation.x
	# v1.7: a boost add-on (boost_v69) may have set boost_active and its own flight line just above; keep its word on the HUD
	var burn := PackedStringArray()
	if bool(c.boost_active):
		burn = String(c.flight_message).split(" · ")
		if burn.size() != 3 or not burn[2].ends_with("s left"):
			burn = PackedStringArray()
	s.load = wl
	s.aoa = float(r.aoa)
	if c.get("model") != null and c.model is Node3D:
		(c.model as Node3D).rotation = Vector3.ZERO
	# --- wheels clear of the ground: flying. STALLFLIGHT takes it from here, velocity untouched.
	if float(s.h) > val("handover_m", 3.0):
		stats.handover = int(stats.handover) + 1
		_to_flight(c, s, vel, pos_before, dt, "FLIGHT · W/S throttle · A/D roll")
		return true
	# --- stopped with the lever down: parked again
	if spd < val("park_mps", 0.4) and float(c.throttle) <= 0.001 and float(s.h) <= 0.02:
		s.roll = false
		s.v = Vector3.ZERO
		c.velocity = Vector3.ZERO
		c.plane_speed = 0.0
		c.landed = int(c.contact_count) == 4
		c.flight_message = "PARKED · W roll · E exit"
		return true
	if space_edge:
		stats.space = int(stats.space) + 1
	var lo: float = s.fly   # the speed it can fly away at (thrust covers the drag of carrying its weight), not the bare stall speed
	if braking:
		c.flight_message = "BRAKING · %d m/s" % int(spd)
	elif burn.size() == 3:
		c.flight_message = "%s · %s · %d m/s · flying speed %d" % [burn[0], burn[2], int(spd), int(ceil(lo))]
	elif not rot_ok:
		c.flight_message = "ROLL · %d m/s · flying speed %d · S at idle brakes" % [int(spd), int(ceil(lo))]
	elif wl > 0.02:
		c.flight_message = "ROLL · %d m/s · flying speed %d · nose %+.0f° · wings carry %d %%" % [int(spd), int(ceil(lo)), rad_to_deg(rot), int(round((1.0 - wl) * 100.0))]
	else:
		c.flight_message = "LIFT-OFF · %d m/s" % int(spd)
	return true


## rollland_v69: a wheeled craft in flight whose wheels reach the ground this tick, softly and near the ground's angle, starts rolling.
static func _touchdown(c, s: Dictionary, dt: float) -> bool:
	if not s.has("ride"):
		return false
	s.air_t = float(s.get("air_t", 0.0)) + dt
	var n3: Node3D = c
	var vel: Vector3 = c.velocity
	if (c as Object).has_meta("sf69") and (SF.st(c) as Dictionary).has("v"):
		vel = SF.st(c).v
	if vel.y > 0.5:
		return false
	var gr := ground(c, n3.global_transform, float(s.ride))
	if (gr.pts as Array).size() < 3:
		return false
	var h: float = n3.global_position.y - float(gr.floor_y)
	if h > maxf(minf(val("land_catch_m", 2.5), val("handover_m", 3.0) - 0.1), -vel.y * dt * 1.5):   # the wheels reach the ground before the hull does (nose-high the tail boxes sit lower than the wheel line)
		return false
	var nrm := ground_normal(gr.pts)
	if -vel.dot(nrm) > val("gear_sink_max_mps", 5.0):
		return false
	var b := n3.global_basis.orthonormalized()
	var fwd := -b.z
	var nose := rad_to_deg(asin(clampf(fwd.dot(nrm), -1.0, 1.0)))   # nose above the ground's plane
	var bank := rad_to_deg(asin(clampf(b.x.dot(nrm), -1.0, 1.0)))
	if absf(bank) > val("land_tilt_deg", 10.0) or nose < -val("land_nose_down_deg", 3.0) or nose > val("rotate_max_deg", 14.0) + 2.0:
		return false
	stats.touchdown = int(stats.touchdown) + 1
	if (c as Object).has_meta("sf69"):
		(c as Object).remove_meta("sf69")
		FF.warn_hud(c, 0)
	c.flight_state = "parked"
	s.roll = true
	s.v = vel   # untouched: the wheels may still be up to land_catch_m above the ground; the sink is judged when they really touch (gear_sink_max_mps)
	s.thr = float(c.throttle)
	s.rot = clampf(deg_to_rad(nose), 0.0, deg_to_rad(val("rotate_max_deg", 14.0)))
	s.n = nrm
	s.h = maxf(h, 0.03)   # not on the wheels yet
	c.roll_velocity = 0.0
	return true


## For the HUD and gauges: ground speed while rolling, else null.
static func hud_speed(c):
	if not rolling(c):
		return null
	return (st(c).v as Vector3).length()
