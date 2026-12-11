## V66 lane 3 BFFLIGHT (J-20261128-92): Battlefield-style flight for every player-flown craft. Everything here is fiction (a video game).
## Costa 29 Nov 18:22Z: "Let's go the battlefield style for all of the hover stuff." 18:24Z: jets too; hover LAND vehicles keep their controls; an Invert pitch option.
##
## The bodies of the one-line hooks in fps/actors/dropship/controller.gd (each marked `# V66 BFFLIGHT`). `c` is the craft controller (CharacterBody3D);
## its per-craft state lives in `c.bf66` ({} until a hook first runs). Nothing here touches sim/ or a golden hash.
##
##  HOVER aircraft in HOVER (bfheli_v66): heli_tick() replaces tick_hover() for the seated pilot.
##      W/S collective (thrust along the hull's up axis), A/D yaw, mouse up/down pitch, mouse left/right roll. No mouse-aim, no pitch cap, no auto-level:
##      tilt is what moves you, and you can tip over (risky flight). Neutral collective and a level hull hold height.
##  Jets, and hover aircraft in FLIGHT mode (bfjet_v66): pre() remaps the command before tick_plane / FLYFEEL read it:
##      A/D -> the yaw axis, the mouse's sideways count -> the roll axis, the mouse's up/down count stays pitch. The mouse never yaws.
##  Speeds (bfspeed_v66): apply_speeds() writes the 29 Nov table; shape_accel() gives every throttle change a thrust-minus-drag curve and a jerk limit (no jolt).
##  Ground (bfground_v66): ground_speeds() and slew() for the V58 vehicles (fps/actors/rover/controller.gd, fps/v58/vehicle_v58.gd).
##  Invert (bfinvert_v66): air_dy() reads the aircraft-only setting (game.invert_air_v66).
extends RefCounted

const L := preload("res://fps/v66/bfflight/loader.gd")
const FC := preload("res://fps/v67/flightctl/flightctl.gd")   # V67 FLIGHTCTL (flightctl_v67): Costa's schemes (hover demands, mouse)
const TANH90 := 1.4722194895832204   # atanh(0.9): a(v) = A (1 - (v/top)^2) reaches 0.9 top at t = atanh(0.9) top / A


static var heli_done := 0   ## v12b: heli ticks that ran to their end (the gauge reads it)

static func st(c) -> Dictionary:
	var s = c.get("bf66")
	if not (s is Dictionary):
		return {}
	if (s as Dictionary).is_empty():
		s["col"] = 0.0          # the collective, slewed (-1 .. 1)
		s["roll_pending"] = 0.0 # the mouse's sideways count not yet turned into roll (rad)
		s["acc"] = 0.0          # the delivered along-track acceleration, signed (m/s^2)
		s["thr"] = 0.0          # ground: the slewed throttle
		s["heli_ticks"] = 0
		s["jet_ticks"] = 0
	return s


static func _hover_craft(c) -> bool:
	return L.is_hover_aircraft(String(c.actor_id)) or load("res://fps/v68/nohandover/nohandover.gd").hover_scheme(c)   # V68 NOHANDOVER: a jet in HOVER flies the hover scheme


## The helicopter scheme flies this tick (the seated pilot of a hover aircraft in HOVER).
static func heli_on(c) -> bool:
	return L.flag("bfheli_v66") and bool(c.occupied) and _hover_craft(c) and not bool(c.plane_mode())


## The jet scheme flies this tick (every craft in plane mode with a pilot).
static func jet_on(c) -> bool:
	return L.flag("bfjet_v66") and bool(c.occupied) and bool(c.plane_mode())


## Mouse intake (request_yaw / request_pitch). true = taken here (the controller's own look / pending code does not run).
## yaw_amount: the mouse's sideways count (rad, + = left); pitch_amount: up/down (rad, + = nose up unless inverted upstream).
static func mouse(c, yaw_amount: float, pitch_amount: float) -> bool:
	if not (heli_on(c) or jet_on(c)):
		return false
	if FC.mouse(c, yaw_amount, pitch_amount):   # V67 FLIGHTCTL (flightctl_v67): hover: mouse X yaws, mouse Y moves the camera only
		return true
	if load("res://fps/v66/heli2/heli2.gd").active(c):   # V66 HELI2 (helischeme_v2_v66, #87): mouse X yaws, mouse Y aims the gun
		return load("res://fps/v66/heli2/heli2.gd").mouse(c, yaw_amount, pitch_amount)
	var s := st(c)
	if s.is_empty():
		return false
	s.roll_pending = clampf(float(s.roll_pending) + yaw_amount, -0.8, 0.8)
	c.pitch_pending = clampf(float(c.pitch_pending) + pitch_amount, -0.8, 0.8)
	if load("res://fps/v66/yawmouse/yawmouse.gd").on_for(c):   # V66 YAWMOUSE (#80): mouse X yaws (the controller's own yaw_pending), never rolls
		s.roll_pending = 0.0
		c.yaw_pending = clampf(float(c.yaw_pending) + yaw_amount, -0.8, 0.8)
		return true
	c.yaw_pending = 0.0
	return true


## The aircraft mouse's vertical count, with the aircraft-only Invert pitch setting (bfinvert_v66). Off: the caller's own dy (V65).
## Not inverted: mouse forward = nose up (as today). Inverted: pulling back = nose up (Costa 18:24Z: "some people like it switched").
static func air_dy(game, rel_y: float, dy_before: float) -> float:
	if not L.flag("bfinvert_v66"):
		return dy_before
	var inv: bool = bool(game.get("invert_air_v66"))
	if L.control == "invert_blind":
		inv = false
	return -rel_y * float(game.sensitivity) * (-1.0 if inv else 1.0)


## Called first in the controller's tick(), after DROPMODE's pre_tick. Returns the command the plane tick (and FLYFEEL) read.
static func pre(c, _dt: float, cmd: Dictionary) -> Dictionary:
	if cmd.is_empty() or not jet_on(c):
		return cmd
	var s := st(c)
	if s.is_empty():
		return cmd
	s.jet_ticks = int(s.jet_ticks) + 1
	# the roll the hull really made last tick pays off the mouse's demand (a long mouse movement rolls further, no invisible bearing)
	s.roll_pending = move_toward(float(s.roll_pending), 0.0, absf(float(c.roll_velocity)) * _dt)
	var move: Vector2 = cmd.get("move", Vector2.ZERO)
	var gain := float(L.section("jet").get("roll_gain", 2.5))
	var r := clampf(float(s.roll_pending) * gain, -1.0, 1.0)
	var c2 := cmd.duplicate()
	if load("res://fps/v66/yawmouse/yawmouse.gd").on_for(c):   # V66 YAWMOUSE (#80): A/D reach tick_plane's own roll, no remap
		return cmd
	if L.control != "jet_noremap":
		c2["yaw"] = move.x            # tick_plane: wanted_yaw = -cmd.yaw x yawRate, so A (x = -1) yaws left (+)
		c2["move"] = Vector2(r, move.y) if L.control == "jet_rollsign" else Vector2(-r, move.y)   # tick_plane: wanted_roll = -move.x x rollRate; mouse right (r < 0) rolls right
		c.yaw_pending = 0.0
	return c2


## The Battlefield helicopter. Replaces tick_hover() for the seated pilot of a hover aircraft in HOVER.
static func heli_tick(c, dt: float, cmd: Dictionary) -> void:
	var fc: bool = FC.active(c)   # V67 FLIGHTCTL
	if not fc and load("res://fps/v66/heli2/heli2.gd").active(c):   # V66 HELI2 (helischeme_v2_v66, #87): Costa's hover scheme   # V67 FLIGHTCTL: flightctl wins
		load("res://fps/v66/heli2/heli2.gd").tick(c, dt, cmd)
		return
	var s := st(c)
	var H := L.section("heli")
	s.heli_ticks = int(s.heli_ticks) + 1
	c.contact_count = c.support_count()
	var move: Vector2 = cmd.get("move", Vector2.ZERO)
	var g := float(H.get("g", 9.8))
	# collective: W up, S down, slewed (no jolt)
	var col_in: float = FC.col_in(cmd) if fc else -move.y   # V67 FLIGHTCTL: Space / Ctrl are the collective (off: W/S)
	if L.control == "heli_nocollective":
		col_in = 0.0
	s.col = move_toward(float(s.col), col_in, float(H.get("collective_rate", 2.5)) * dt)
	# rates (rad/s) and response
	var row: Dictionary = load("res://fps/v68/nohandover/nohandover.gd").air_row(c, L.air(String(c.actor_id)))   # V68 NOHANDOVER: a jet's hover numbers
	var rates: Dictionary = row.get("heli", {})
	var pitch_rate := deg_to_rad(float(rates.get("pitch_dps", H.get("pitch_dps", 40.0))))
	var roll_rate := deg_to_rad(float(rates.get("roll_dps", H.get("roll_dps", 55.0))))
	var yaw_rate := deg_to_rad(float(rates.get("yaw_dps", H.get("yaw_dps", 35.0))))
	var resp := maxf(0.05, float(rates.get("response_s", H.get("response_s", 0.4))))
	var gain := float(H.get("mouse_gain", 2.5))
	# the hull's real rotation last tick pays off the mouse demand
	c.pitch_pending = move_toward(float(c.pitch_pending), 0.0, absf(float(c.pitch_velocity)) * dt)
	s.roll_pending = move_toward(float(s.roll_pending), 0.0, absf(float(c.roll_velocity)) * dt)
	var want_pitch := clampf(float(c.pitch_pending) * gain, -1.0, 1.0) * pitch_rate
	var want_roll := clampf(float(s.roll_pending) * gain, -1.0, 1.0) * roll_rate
	var want_yaw := -move.x * yaw_rate
	if fc:   # V67 FLIGHTCTL: W/S pitch, A/D roll (no strafe); the yaw comes from the mouse below
		var w2: Vector2 = FC.wants(c, s, cmd, pitch_rate, roll_rate)
		want_pitch = w2.x
		want_roll = w2.y
		want_yaw = 0.0
	c.pitch_velocity = move_toward(float(c.pitch_velocity), want_pitch, pitch_rate / resp * dt)
	c.roll_velocity = move_toward(float(c.roll_velocity), want_roll, roll_rate / resp * dt)
	c.yaw_velocity = FC.yaw_vel(c, s, yaw_rate, dt) if fc else move_toward(float(c.yaw_velocity), want_yaw, yaw_rate / resp * dt)   # V67 FLIGHTCTL: mouse X heading demand
	var on_gear: bool = int(c.contact_count) >= 3 and float(s.col) <= 0.05
	if on_gear:
		# sat on its gear and not lifting: the hull does not lever itself over on the pads (yaw still turns it in place)
		c.pitch_velocity = 0.0
		c.roll_velocity = 0.0
	if L.control == "heli_cap":
		# red control: the old hover clamp (+-0.65 rad) comes back
		var lim := 0.65
		var px: float = asin(clampf(-float(c.global_basis.z.y), -1.0, 1.0))
		if (px <= -lim and float(c.pitch_velocity) < 0.0) or (px >= lim and float(c.pitch_velocity) > 0.0):
			c.pitch_velocity = 0.0
	if not (FC.rotate(c, Vector3.RIGHT, float(c.pitch_velocity) * dt) if fc else c.rotate_local_safe(Vector3.RIGHT, float(c.pitch_velocity) * dt)):   # V67 FLIGHTCTL: a touching hull may still turn
		c.pitch_velocity = 0.0
	if not (FC.rotate(c, Vector3.BACK, float(c.roll_velocity) * dt) if fc else c.rotate_local_safe(Vector3.BACK, float(c.roll_velocity) * dt)):
		c.roll_velocity = 0.0
	if not (FC.rotate(c, Vector3.UP, float(c.yaw_velocity) * dt) if fc else c.rotate_local_safe(Vector3.UP, float(c.yaw_velocity) * dt)):
		c.yaw_velocity = 0.0
	c.yaw_pending = 0.0
	# thrust along the hull's up axis: exactly g at neutral (a level hull holds height; tilt trades height for speed)
	var up_g := float(H.get("up_g", 0.6))
	var col := float(s.col)
	var lift := g * (1.0 + col * up_g) if col >= 0.0 else g * (1.0 + col * float(H.get("down_g", 0.75)))
	var v: Vector3 = c.velocity
	var acc: Vector3 = c.global_basis.y * lift + Vector3.DOWN * g
	# boost: the craft's own bar (Shift with W), raises the cruise cap
	var boost_held: bool = bool(cmd.get("boost", false))
	var t: Dictionary = c.tuning
	c.boost_active = boost_held and col > 0.1 and bool(t.get("boostEnabled", true)) and float(c.boost_charge) > 0.0 and bool(c.boost_ready)
	if c.boost_active:
		c.boost_charge = maxf(0.0, float(c.boost_charge) - dt / float(t.get("boostDuration", 4.0)))
		if float(c.boost_charge) <= 0.0:
			c.boost_ready = false
	else:
		c.boost_charge = minf(1.0, float(c.boost_charge) + dt / float(t.get("boostRecharge", 5.0)))
		if not boost_held and float(c.boost_charge) > 0.35:
			c.boost_ready = true
	var top := float(row.get("hover_top", t.get("hoverMaximum", 12.0)))
	if c.boost_active:
		top = float(row.get("hover_boost", top * 1.4))
	var design := deg_to_rad(float(H.get("design_tilt_deg", 40.0)))
	var kh := g * (1.0 + up_g) * sin(design) / maxf(top * top, 1.0)
	var vh := Vector3(v.x, 0.0, v.z)
	acc -= load("res://fps/v66/vtolkeep/vtolkeep.gd").drag(vh, top, vh * vh.length() * kh)   # V66 VTOLKEEP (vtolmomentum_v66, #92): above hover top the drag is capped (no brake out of FLIGHT)
	acc.y -= v.y * absf(v.y) * float(H.get("vertical_drag_k", 0.02)) + v.y * float(H.get("vertical_damp", 0.6))   # quadratic drag plus a light linear damp: neutral collective settles a climb in a couple of seconds
	acc.y += hold_acc(c, s, col_in, dt)   # V66 BFFLIGHT (bfhelihold_v66, J-104 follow-on): hands off and level: height and vertical speed held, eased in
	v += acc * dt
	vh = Vector3(v.x, 0.0, v.z)
	var cap := top * 1.02
	if vh.length() > cap and load("res://fps/v66/vtolkeep/vtolkeep.gd").clamp_on():   # V66 VTOLKEEP (#92): no hover-top clamp with the switch on
		vh = vh.normalized() * cap
		v = Vector3(vh.x, v.y, vh.z)
	if on_gear and v.y < 0.0:
		v.y = 0.0
		var keep := exp(-4.0 * dt)
		v.x *= keep
		v.z *= keep
	c.velocity = v
	var old_velocity: Vector3 = v
	var px66 := proxy_on(c)   # bfheliproxy_v66 (J-110 queue): the hoverproxy stand-in for this tick too (it called the full hull's slide every tick, even parked)
	if L.control == "heli_abort":
		return   # red control: the tick stops before the slide (what the cp66_src error did on a craft without hoverproxy's fields, L0 06:35Z)
	if px66 and on_gear and v.length_squared() < 0.0025:
		c.cp66_src = null   # resting on its gear with nothing asked: no slide at all (hoverproxy's own rule)
	elif px66:
		c.cp66_make()
		c.cp66_proxy.collision_mask = 1 | 4
		c.cp66_move(dt)
		c.cp66_proxy.collision_mask = 1
	else:
		if "cp66_src" in c:   # v12b (L0 06:35Z): only a craft that has hoverproxy's field (the dropship controller); the assignment errored on any other and stopped the tick before the slide
			c.cp66_src = c
		c.move_and_slide()
	c.real_speed = c.velocity.length()
	for i in range(c.vg66_ncol() if px66 else c.get_slide_collision_count()):
		var normal: Vector3 = (c.vg66_col(i) if px66 else c.get_slide_collision(i)).get_normal()
		var inward: float = c.velocity.dot(normal)
		if normal.is_finite() and normal.length_squared() > 0.9 and inward < 0.0:
			c.velocity -= normal * inward
	c.impact = old_velocity.distance_to(c.velocity)
	heli_done += 1   # v12b: the gauge counts ticks that ran to the end (a tick that errors or stops early is seen)
	c.landed = int(c.contact_count) == 4 and absf(c.velocity.y) < 0.35 and Vector2(c.velocity.x, c.velocity.z).length() < 0.6
	c.load_value = 0.10 if (c.landed and not load("res://fps/v67/s4fix/s4fix.gd").lift_held(col_in)) else clampf(0.35 + maxf(col, 0.0) * 0.45 + (absf(float(c.pitch_velocity)) + absf(float(c.roll_velocity))) * 0.2 + (0.25 if c.boost_active else 0.0), 0.0, 1.0)
	# the chase camera's hover view follows the hull (there is no separate look bearing any more: no mouse-aim)
	c.look_yaw = c.rotation.y
	c.look_pitch = c.rotation.x
	if fc:
		FC.camera(c, s)   # V67 FLIGHTCTL: the camera follows the heading and the mouse's own pitch, not the hull's tilt
	if c.model != null:
		c.model.rotation = Vector3.ZERO


## bfhelihold_v66 (Claude1 22:51Z: "a vertical-speed and position hold that eases in once hands are off"; measured J-92 rev2: 1.71 m drift and still +1.1 m/s
## climbing 3-8 s after W was let go). With no collective asked (W/S up) and the hull near level, after hold_delay_s the hold eases in over hold_ease_s: it
## takes the height it has at that moment and pulls vertical speed to 0 and the height back to it (a damped spring). Any W/S, or tilting past hold_level_deg
## (tilt is how a Battlefield heli trades height for speed), lets go at once. Off = nothing here (0 added). Gauge control "heli_nohold": never holds.
static func hold_acc(c, s: Dictionary, col_in: float, dt: float) -> float:
	if not L.flag("bfhelihold_v66") or L.control == "heli_nohold":
		return 0.0
	var H := L.section("heli")
	var level: bool = float((c as Node3D).global_basis.y.y) >= cos(deg_to_rad(float(H.get("hold_level_deg", 12.0))))
	if absf(col_in) > 0.01 or absf(float(s.get("col", 0.0))) > 0.05 or not level or int(c.contact_count) >= 3:
		s["hold_t"] = 0.0
		s.erase("hold_y")
		return 0.0
	s["hold_t"] = float(s.get("hold_t", 0.0)) + dt
	var delay := float(H.get("hold_delay_s", 0.3))
	if float(s.hold_t) < delay:
		return 0.0
	var y: float = (c as Node3D).global_position.y
	var vy: float = (c.velocity as Vector3).y
	if not s.has("hold_y"):
		s["hold_y"] = y + vy * float(H.get("hold_lead_s", 0.35))   # where it would coast to: no visible snap back down
	var k := clampf((float(s.hold_t) - delay) / maxf(0.05, float(H.get("hold_ease_s", 0.6))), 0.0, 1.0)
	return k * (-float(H.get("hold_kv", 3.0)) * vy - float(H.get("hold_kp", 1.6)) * (y - float(s.hold_y)))


## bfheliproxy_v66 (J-110 queue; L0 30 Nov ~02:45Z: the Vulture seated on its stand ran ~10 fps at 6.1-6.3 physics ticks a frame with the
## lane 3 switches on): heli_tick slid the craft's full hull (the Vulture's 83 shapes) against the ground every tick, parked or flying, so hoverproxy_v66
## (which lives in the old hover tick) never applied. With this on, and hoverproxy's own conditions (switch on, desert, not in space), the heli tick
## moves with the craftproxy stand-in and does not slide at all while it rests on its gear with nothing asked. Off = the full hull as before.
static func proxy_on(c) -> bool:
	if not L.flag("bfheliproxy_v66") or not c.has_method("vg66_hp_air"):
		return false
	return bool(c.vg66_hp_air())


## The 29 Nov air table onto the craft's live tuning (and DROPMODE's FLIGHT profile). Called once at the end of setup(), after DROPMODE attach.
static func apply_speeds(c) -> void:
	if not L.flag("bfspeed_v66"):
		return
	var row := L.air(String(c.actor_id))
	if row.is_empty():
		return
	var top := float(row.get("top", 0.0))
	if top <= 0.0:
		return
	var bx := float(row.get("boost_x", 0.0))
	var a := TANH90 * top / maxf(float(row.get("t90_s", 10.0)), 0.5)
	var d := top / maxf(float(row.get("t_coast_s", 20.0)), 0.5)
	var targets: Array = []
	var dm = c.get("dropmode_v65")
	if dm != null:
		targets.append(dm.flight_t)
		dm.acc0 = a
		dm.bacc0 = a * 1.6
		dm.dec0 = d
	if not targets.has(c.tuning):
		targets.append(c.tuning)
	for t in targets:
		var td: Dictionary = t
		if dm != null and td == dm.hover_t:
			continue   # HOVER keeps its own numbers (the helicopter reads hover_top from the table)
		td["maximum"] = top
		td["boostEnabled"] = bx > 0.0
		td["boostMaximum"] = top * bx if bx > 0.0 else top
		td["acceleration"] = a
		td["boostAcceleration"] = a * 1.6
		td["deceleration"] = d
		td["_bf66"] = true


## tick_plane: the acceleration toward the asked speed, given a thrust-minus-drag shape and a jerk limit. `accel` is what V65 asked.
static func shape_accel(c, accel: float, desired_speed: float, dt: float) -> float:
	if not L.flag("bfspeed_v66") or L.air(String(c.actor_id)).is_empty() or L.control == "accel_raw":
		return accel
	var s := st(c)
	if s.is_empty():
		return accel
	var t: Dictionary = c.tuning
	if String(c.get("flight_state")) == "landing" or accel >= float(t.get("brakeAcceleration", INF)) - 0.001:
		s.acc = 0.0
		return accel   # the landing autopilot keeps its own number
	var boosting: bool = bool(c.get("boost_active"))
	var top := maxf(1.0, float(t.get("boostMaximum", t.maximum)) if boosting else float(t.maximum))
	var v := float(c.plane_speed)
	var target: float
	if desired_speed > v + 0.01:
		var A := float(t.get("boostAcceleration", accel)) if boosting else float(t.get("acceleration", accel))
		target = maxf(A * (1.0 - pow(minf(v / top, 1.0), 2.0)), 0.04 * A * clampf((desired_speed - v) / maxf(0.01 * top, 0.1), 0.0, 1.0))   # the last 1 % eases in: no step at the top
	elif desired_speed < v - 0.01:
		var D := float(t.get("deceleration", accel))
		target = -D * (0.3 + 0.7 * pow(minf(v / top, 1.5), 2.0))
	else:
		target = 0.0
	var row := L.air(String(c.actor_id))
	var j := float(row.get("jerk_ms3", 15.0))
	s.acc = move_toward(float(s.acc), target, j * dt)
	return maxf(absf(float(s.acc)), 0.001)


## V58 vehicles: the 29 Nov ground table (km/h) onto tuning.maximum, the reverse and the acceleration scaled with it (the same seconds to top).
static func ground_speeds(v) -> void:
	if not L.flag("bfground_v66"):
		return
	var mps := L.ground_mps(String(v.actor_id))
	if mps <= 0.0:
		return
	var t: Dictionary = v.tuning
	var old := maxf(0.1, float(t.get("maximum", mps)))
	var k := mps / old
	t["maximum"] = mps
	t["reverse"] = float(t.get("reverse", old * 0.3)) * k
	t["acceleration"] = float(t.get("acceleration", 5.0)) * k
	t["_bf66_k"] = k


## Ground throttle slew (no jolt to max): returns the throttle the engine uses this tick.
static func slew(v, throttle_in: float, dt: float) -> float:
	if not L.flag("bfground_v66") or L.control == "slew_raw":
		return throttle_in
	var s := st(v)
	if s.is_empty():
		return throttle_in
	var G := L.section("ground")
	var cur := float(s.thr)
	var rising := absf(throttle_in) > absf(cur) and (signf(throttle_in) == signf(cur) or is_zero_approx(cur))
	var secs := float(G.get("throttle_up_s", 0.6)) if rising else float(G.get("throttle_down_s", 0.3))
	s.thr = move_toward(cur, throttle_in, dt / maxf(secs, 0.01))
	return float(s.thr)


## Free look on held Alt (#6): the mouse swings the chase camera, the craft flies on untouched. Called from demo.apply_input's DROPSHIP branch.
## true = taken (the craft gets no mouse this event). The Alt pull-back camera (vehsweep zoom) is a separate key path and keeps working.
static func free_look(game, dx: float, dy: float) -> bool:
	if not (L.flag("bfheli_v66") or L.flag("bfjet_v66")) or not Input.is_key_pressed(KEY_ALT):
		return false
	var d = game.get("director")
	if d == null:
		return false
	d.orbit = wrapf(float(d.orbit) + dx, -PI, PI)
	d.pitch = clampf(float(d.pitch) + dy, -1.2, 0.6)
	var s := st(game.possession.seat)
	if not s.is_empty():
		s["free_look"] = true
	return true


## demo._process: let go of Alt and the camera eases back behind the craft.
static func frame(game, dt: float) -> void:
	if not (L.flag("bfheli_v66") or L.flag("bfjet_v66")):
		return
	var p = game.get("possession")
	if p == null or p.seat == null or String(p.mode) != "DROPSHIP" or Input.is_key_pressed(KEY_ALT):
		return
	var s := st(p.seat)
	if s.is_empty() or not bool(s.get("free_look", false)):
		return
	var d = game.director
	var k := 1.0 - exp(-6.0 * dt)
	if load("res://fps/v66/hudc/hudc.gd").alt_snap():   # V66 HUDC (hudcentre_v66, #85): Alt let go = straight back to rest
		k = 1.0
	d.orbit = lerpf(float(d.orbit), 0.0, k)
	d.pitch = lerpf(float(d.pitch), -0.06, k)
	if absf(float(d.orbit)) < 0.01 and absf(float(d.pitch) + 0.06) < 0.01:
		d.orbit = 0.0
		d.pitch = -0.06
		s["free_look"] = false


## Walkers (Scarab, Locust; fps/v65/walker/rig.gd): the gait drive's max_speed, reverse and accelerations scaled to the table. Returns a copy; off = cfg itself.
## The leg cadence follows act_v / max_speed in the rig, so the legs step faster with it (CHECK at fold: a 4x Scarab gait may read wrong; Costa's call).
static func walker_cfg(v, cfg: Dictionary) -> Dictionary:
	if not L.flag("bfground_v66"):
		return cfg
	var mps := L.ground_mps(String(v.actor_id))
	if mps <= 0.0:
		return cfg
	var old := maxf(0.1, float(cfg.get("max_speed", 2.0)))
	var k := mps / old
	var c2 := cfg.duplicate()
	c2["max_speed"] = mps
	for key in ["reverse_speed", "accel", "decel"]:
		if c2.has(key):
			c2[key] = float(c2[key]) * k
	# No foot slide (Costa 25 Nov, hard rule; Claude1 19:22Z: "gait and stride scale so feet stay planted at 35"): a planted foot travels
	# v x cycle_s x duty under the body. Grow the stride by stride_x (capped so it stays inside the leg's reach), and the cadence takes the rest.
	var G := L.section("ground")
	var stride_x := minf(sqrt(k), float(G.get("walker_stride_cap", 1.0)))
	if L.control != "gait_raw":
		c2["cycle_s"] = float(cfg.get("cycle_s", 1.2)) * stride_x / k
	c2["_bf66_k"] = k
	c2["_bf66_stride_x"] = stride_x
	return c2


## tick_plane, after FLYFEEL's speed(): the FLYFEEL profiles carry their own top speeds (vehsweep 450 / 370), so the table's top would never reach a
## Sabre, Seraph, Banshee or Longsword. The asked speed is scaled by table top / profile top (boost: by the boost tops). The floor scales with it.
static func ff_desired(c, desired_speed: float) -> float:
	if not L.flag("bfspeed_v66") or L.control == "ff_raw":
		return desired_speed
	var row := L.air(String(c.actor_id))
	var ff = c.get("ff")
	if row.is_empty() or not (ff is Dictionary) or not (ff as Dictionary).has("p"):
		return desired_speed
	var p: Dictionary = ff.p
	var top := float(row.get("top", 0.0))
	var bx := float(row.get("boost_x", 0.0))
	var pmax := maxf(1.0, float(p.get("maximum", c.tuning.maximum)))
	if bool(c.get("boost_active")):
		var pb := maxf(1.0, float(p.get("boost_maximum", pmax)))
		return desired_speed * (top * bx if bx > 0.0 else top) / pb
	return desired_speed * top / pmax


## The M map is open (fps/v66/desert/tacmap.gd): the vehicle camera's wheel zoom stands aside (#44).
static func map_takes_wheel() -> bool:
	if not L.flag("bfmapzoom_v66"):
		return false
	var tm = load("res://fps/v66/desert/tacmap.gd")
	return tm != null and bool(tm.is_open())


## The one top speed (flight, m/s, no boost) other lanes should read (crash lane J-94 survival share). bfspeed_v66 off = the craft's own number.
## FLYFEEL craft: their profile's maximum is what tick_plane really flies to when the table is off.
static func top_mps(c) -> float:
	if L.flag("bfspeed_v66"):
		var top := float(L.air(String(c.actor_id)).get("top", 0.0))
		if top > 0.0:
			return top
	var ff = c.get("ff")
	if ff is Dictionary and (ff as Dictionary).has("p"):
		return float((ff.p as Dictionary).get("maximum", c.tuning.maximum))
	return float(c.tuning.maximum)


## The crash lane's question (J-94): does this craft's pilot fly the Battlefield scheme right now? Dead stick reads it to map A/D = yaw, mouse X = roll,
## mouse Y = pitch, W/S = nothing (Costa 19:46Z) when true, and keeps the old mapping when false.
static func scheme_on(c) -> bool:
	return heli_on(c) or jet_on(c)
