## V69 HOVERWEIGHT (hoverweight_v69, 10 Dec 2026): the Crash Lab hover model in the game, for every hover aircraft.
## Costa 10 Dec 11:48Z (after flying V68_2): hover "way too responsive", "stopped way too quickly", no weight; 12:06Z: hover flew as fast as FLIGHT mode.
## Replaces the PHYSICS of the helicopter tick (fps/v66/bfflight/flight.gd heli_tick) while the flightctl_v67 keys fly the craft; the keys do not change.
##   lift only along the craft's OWN up (hands off = exactly the weight: any tilt costs height), spooled, damped by the rotors (caps the climb);
##   drag sized per craft so top_tilt_deg held level settles at top_mps: the pilot stops by tilting back, not by drag;
##   turn rates build at their own slow accelerations (pitch lazier than roll); nothing levels the hull, nothing holds height (no assists);
##   above hover top (speed carried out of FLIGHT) the drag stops growing and the rotors add no more speed along the travel.
## Numbers: data/v69/hoverweight.json (Crossbow = Costa's signed-off lab rev 19). Switch env REACH_HOVERWEIGHT_V69=on|off. Off = nothing here runs.
## Hooks (insert-only): flight.gd heli_tick x3, engines.gd _hover_post x1 (the engine-damage layer's own tilt push is dropped: this model takes the
## engines' live share into its lift instead). Fiction: a video game.
extends RefCounted

const PATH := "res://data/v69/hoverweight.json"
const FC_PATH := "res://fps/v67/flightctl/flightctl.gd"
const ENG_PATH := "res://fps/v66/enginedmg/engines.gd"

static var _data = null
static var _flag = null
static var _eng = null
static var _fc = null
static var force_fc := false   ## tests only: the logic rig has no flightctl
## Tests only: a named defect a gauge must catch ("" = none). "snappy" = rates jump to the stick at once; "tiltcomp" = lift is boosted to hold height at
## any tilt; "nocap" = the rotors keep adding speed above hover top; "brake" = the drag keeps growing above hover top.
static var control := ""
static var stats := {"rate_ticks": 0, "vel_ticks": 0}


static func reset() -> void:
	_data = null
	_flag = null


static func data() -> Dictionary:
	if _data == null:
		var f := FileAccess.open(PATH, FileAccess.READ)
		var d = JSON.parse_string(f.get_as_text()) if f != null else null
		_data = d if d is Dictionary else {}
	return _data


static func on() -> bool:
	if _flag == null:
		var env := OS.get_environment("REACH_HOVERWEIGHT_V69").to_lower()
		_flag = (env == "on") if env in ["on", "off"] else bool((data().get("flags", {}) as Dictionary).get("hoverweight_v69", false))
	return bool(_flag)


static func val(k: String, d: float) -> float:
	return float((data().get("values", {}) as Dictionary).get(k, d))


static func row(id: String) -> Dictionary:
	var r = ((data().get("values", {}) as Dictionary).get("rows", {}) as Dictionary).get(id, null)
	return r if r is Dictionary else {}


## This craft flies the heavy hover this tick (called from heli_tick, so it is already the seated pilot of a hover aircraft in HOVER).
static func active(c) -> bool:
	return on() and c != null and not row(String(c.actor_id)).is_empty() and _fc_on()


## The flightctl_v67 keys are the ones this model reads (W/S pitch, A/D roll, Space/Ctrl lift): without them the old tick flies as before.
static func _fc_on() -> bool:
	if force_fc:
		return true
	if _fc == null:
		_fc = load(FC_PATH) if ResourceLoader.exists(FC_PATH) else false
	return not (_fc is bool) and bool(_fc.on())


static func _st(c, s: Dictionary) -> Dictionary:
	var frame := Engine.get_physics_frames()
	if not s.has("hw") or frame - int((s.hw as Dictionary).get("frame", -10)) > 3:
		# a fresh start (boarded, or back from FLIGHT): in the air the rotors carry the weight, on the gear they idle
		s["hw"] = {"coll": val("idle_lift_g", 0.6) if int(c.contact_count) >= 3 else 1.0, "rear": 0.0, "frame": frame}
	(s.hw as Dictionary)["frame"] = frame
	return s.hw


## The share of full lift the engines still give (engine damage; 1 = all whole).
static func engine_share(c) -> float:
	if _eng == null:
		_eng = load(ENG_PATH) if ResourceLoader.exists(ENG_PATH) else false
	if _eng is bool or not _eng.on() or not _eng.has(c):
		return 1.0
	return clampf(float((_eng.st(c) as Dictionary).get("f_fwd", 1.0)), 0.0, 1.0)


## heli_tick, after its own rate easing: the three turn rates from where they were (prev = pitch, yaw, roll in rad/s before the easing).
static func rates(c, s: Dictionary, cmd: Dictionary, dt: float, prev: Vector3) -> void:
	stats.rate_ticks = int(stats.rate_ticks) + 1
	var r := row(String(c.actor_id))
	var h := _st(c, s)
	var move: Vector2 = cmd.get("move", Vector2.ZERO)
	var pr := deg_to_rad(float(r.get("pitch_dps", 20.0)))
	var rr := deg_to_rad(float(r.get("roll_dps", 30.0)))
	var yr := deg_to_rad(float(r.get("yaw_dps", 25.0)))
	var pa := deg_to_rad(float(r.get("pitch_acc_dps2", 22.0)))
	var ra := deg_to_rad(float(r.get("roll_acc_dps2", 60.0)))
	var ya := deg_to_rad(float(r.get("yaw_acc_dps2", 50.0)))
	if control == "snappy":
		pa = 1000.0; ra = 1000.0; ya = 1000.0
	# W (move.y = -1) noses down, D (move.x = +1) rolls right: flightctl's own signs. Rear engines mounted high tip the nose down.
	var want_p := move.y * pr - deg_to_rad(float(r.get("rear_pitch_dps", 0.0))) * float(h.rear)
	var want_r := -move.x * rr
	# mouse X: flightctl's heading demand (already paid off by the yaw the hull really made), at this craft's own rate; the nose also swings into the airflow
	var b: Basis = (c as Node3D).global_basis
	var v: Vector3 = c.velocity
	var vh := Vector3(v.x, 0.0, v.z)
	var slip := atan2(vh.dot(b.x), vh.dot(-b.z)) if vh.length() > 1.0 else 0.0
	var wv := float(r.get("weathervane", 0.8)) * clampf(pow(vh.length() / maxf(1.0, float(r.get("top_mps", 40.0))), 2.0), 0.0, 1.5)
	var want_y := clampf(float(s.get("fc_yaw", 0.0)) * val("yaw_gain", 6.0), -yr, yr) - wv * slip
	c.pitch_velocity = move_toward(prev.x, want_p, pa * dt)
	c.yaw_velocity = move_toward(prev.y, want_y, ya * dt)
	c.roll_velocity = move_toward(prev.z, want_r, ra * dt)


## heli_tick, in place of its lift / drag / height hold: the new velocity from the velocity before the tick.
static func velocity(c, s: Dictionary, v: Vector3, dt: float, col_in: float, cmd: Dictionary) -> Vector3:
	stats.vel_ticks = int(stats.vel_ticks) + 1
	var r := row(String(c.actor_id))
	var h := _st(c, s)
	var g := val("g", 9.8)
	var max_g := float(r.get("max_lift_g", 1.3))
	var min_g := float(r.get("min_lift_g", 0.6))
	var top := maxf(1.0, float(r.get("top_mps", 40.0)))
	# lift lever: Space to the most the rotors give, Ctrl to the least, hands off = exactly the weight; settled on the gear, hands off, they idle
	var want := lerpf(1.0, max_g, col_in) if col_in > 0.0 else lerpf(1.0, min_g, -col_in)
	if int(c.contact_count) >= 3 and col_in <= 0.0 and v.length() < val("idle_slide_mps", 6.0):
		want = minf(want, val("idle_lift_g", 0.6))
	h.coll = move_toward(float(h.coll), want, maxf(max_g - 1.0, 1.0 - min_g) * dt / maxf(0.02, float(r.get("lift_spool_s", 0.8))))
	var b: Basis = (c as Node3D).global_basis
	var u := b.y.normalized()
	var damp := (max_g - 1.0) * g / maxf(1.0, float(r.get("climb_mps", 11.0)))
	var lift := maxf(0.0, float(h.coll) * engine_share(c) * g - damp * v.y * u.y)
	if control == "tiltcomp":
		lift /= maxf(0.2, u.y)
	var thrust := u * lift
	# rear engines (Shift), for the craft that have them: a push along the nose, spooled
	var rear_g := float(r.get("rear_thrust_g", 0.0))
	var boost_in := 1.0 if (rear_g > 0.0 and bool(cmd.get("boost", false))) else 0.0
	h.rear = move_toward(float(h.rear), boost_in, dt / maxf(0.05, float(r.get("rear_spool_s", 1.0))))
	c.boost_active = float(h.rear) > 0.05
	thrust += -b.z.normalized() * rear_g * g * float(h.rear)
	# drag: top_tilt_deg held level settles at top_mps. Above hover top it stops growing, and the engines add no more speed along the travel.
	var kd := g * tan(deg_to_rad(float(r.get("top_tilt_deg", 30.0)))) / (top * top)
	var vh := Vector3(v.x, 0.0, v.z)
	var sp := vh.length()
	if sp > top and control != "nocap":
		var dir := vh / sp
		var along := thrust.dot(dir)
		if along > 0.0:
			thrust -= dir * along * clampf((sp - top) / maxf(0.01, top * val("over_fade_frac", 0.1)), 0.0, 1.0)
	var drag := -v * minf(1.0 / maxf(dt, 0.0001), kd * v.length())
	var dh := Vector3(drag.x, 0.0, drag.z)
	if control != "brake":
		dh = dh.limit_length(kd * top * top)
	drag = Vector3(dh.x, drag.y, dh.z)
	return v + (Vector3.DOWN * g + thrust + drag) * dt
