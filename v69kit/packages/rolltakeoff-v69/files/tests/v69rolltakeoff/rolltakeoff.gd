extends SceneTree
## V69 ROLLTAKEOFF gauges (rolltakeoff_v69, Costa 9 Dec 2026: wheeled fixed-wing craft roll until the wings lift them). One arm per run; each prints
## [PASS]/[FAIL] lines and exactly one "ROLLTAKEOFF-<ARM>[<craft>]: PASS|FAIL <checks>" line. Fiction: a video game. Logic only (no timing).
##   REACH_STALLFLIGHT_V69=on REACH_ROLLTAKEOFF_V69=on godot --headless --audio-driver Dummy --fixed-fps 60 --path . --script res://tests/v69rolltakeoff/rolltakeoff.gd -- --arm=<arm> [--craft=sabre|bombard] [--control=<red>] [--set=key=value]
##   unit      the pure rules: steer_cap, wheel_load, wheel_slow, can_rotate, liftoff_mps, ground_normal, ground_basis, wheeled.             red: --control=earlyrotate
##   off       rolltakeoff_v69 OFF (stallflight on): W held 3 s moves nothing, no rt69 state; Space starts the old takeoff.                     red: --control=on
##   nohop     ON: Space on the ground: still parked, height unchanged after 3 s.                                                              red: --control=hop
##   handsoff  ON: W held 60 s, no stick: the wheels never leave the ground, the nose stays down, the speed passed the lift-off speed.          red: --control=autorotate
##   liftoff   W held, the pilot pulls at 1.05 x lift-off speed, eases at 8 deg of angle of attack: no lift-off under stall speed, hand-over
##             keeps the velocity, it climbs and does not stall; run length, time and lift-off speed are printed.                               red: --control=nolift
##   early     full pull held from standstill: the nose stays down until air is over the tail, no lift under stall speed, it does lift off.    red: --control=earlyrotate
##   abort     W to 50 % of lift-off speed, then S + Q: stops parked within 60 s, braking distance under 60 % of the coast (S only) distance.   red: --control=nobrake
##   steer     no spinning on the spot; at 15 m/s the stick turns it; the tyres hold (velocity follows the nose); it stays level.              red: --control=nogrip
##   slope     ground tilted 4 deg: it rolls up it on its wheels and the hull follows the ground's angle.                                      red: --control=noground
##   land      (rollland_v69 on) a soft wheel landing in flight is caught and rolls out; a hard one (12 m/s) is not captured.                red: --set=rollland_v69=0
##   trace     no verdict: --lever= (0..1, default 1) --pullat= (share of lift-off speed at which the pull starts, 0 = never; default 1.05) --secs=; printed twice a second.
## --control=on turns rolltakeoff_v69 on in the `off` arm. --craft=bombard is longsword. --set=key=value goes to RollV69.override (after the arm's own defaults).
## Rig: tests/v69stallflight/stallflight.gd's (the game's own controller, stand-in model, FakeGame parent with desert_v66), on a 20 km x 400 m slab (top at y = 0, along -Z).
## Inputs (measured): W = move.y -1 (throttle lever), S = move.y +1, Q = cmd.brake, Space = cmd.jump+rise, yaw stick = cmd.yaw (measured: move.x alone does nothing in this tree, the
## rig sends both; --yawvia=1|2 tests one), nose stick = cmd.pitch (+1 = full nose up; the arms use it because request_pitch's pending count lingers after the pull; request_pitch(x) also
## raises the nose, measured in the first traces). The pilot in liftoff/early: stick full back from PULL_AT x lift-off speed until the state is flight, then it holds AOA_EASE deg of angle of attack.

const Inputs := preload("res://fps/systems/input_router.gd")
const SF := preload("res://fps/v69/stallflight/stallflight.gd")
const FF := preload("res://fps/v68/freefall/freefall.gd")
const RollV69 := preload("res://fps/v69/rolltakeoff/rolltakeoff.gd")
const CTRL_PATH := "res://fps/actors/dropship/controller.gd"
const STUB := "res://tests/v69stallflight/stub_model.tscn"
const AOA_EASE := 8.0   # once flying the pilot holds this angle of attack (the brief: stop pulling above 8 deg; below it the stick pulls, above it pushes)
const PULL_AT := 1.05   # the pull starts at this share of the lift-off speed (the brief)
const GRIP_MAX_DEG := 5.0   # STEER-GRIP: held tyres keep velocity on the nose (real run ~0 deg); nogrip reaches ~18 deg in the 3 s


class Poss extends RefCounted:
	var mode := "ON_FOOT"
	var seat = null
	var message := ""


class FakeGame extends Node3D:
	var aircraft: Array = []
	var possession := Poss.new()
	var player: Node3D = null
	var paused := false
	var fx = null
	var soldiers = null
	var desert_v66 := true


class Rig extends Node3D:
	var craft = null
	var w := false
	var s_key := false
	var q := false
	var space := false
	var yaw := 0.0
	var yaw_via := 0    # 0: cmd.yaw and move.x (default), 1: cmd.yaw only, 2: move.x only (to measure which one the game's tick turns into yaw)
	var pull := 0.0
	var stick := 0.0    # cmd.pitch: the stick itself (-1..1, + = nose up), no leftover like request_pitch's pending count
	var ease := 0.0     # > 0: the pull is let go above this angle of attack (sf69, deg)
	var lever := -1.0   # >= 0: the lever is held here before every tick
	var hold := false   # true: no tick
	var ticks := 0
	var limit_ticks := 0
	var on_timeout := Callable()
	var p0 := Vector3.ZERO
	var gn := Vector3.UP
	var rec: Array = []
	func _physics_process(dt: float) -> void:
		if craft == null or not is_instance_valid(craft) or hold:
			return
		ticks += 1
		if limit_ticks > 0 and ticks > limit_ticks:
			hold = true
			on_timeout.call()
			return
		craft.in_space = false
		if lever >= 0.0:
			craft.throttle = lever
		if pull != 0.0 and (ease <= 0.0 or float(craft.get_meta("sf69", {}).get("aoa", 0.0)) < ease):
			craft.request_pitch(pull)
		var cmd: Dictionary = Inputs.command(false)
		var mv := Vector2(yaw if yaw_via != 1 else 0.0, 0.0)
		if w:
			mv.y = -1.0
		elif s_key:
			mv.y = 1.0
		cmd["move"] = mv
		cmd["yaw"] = yaw if yaw_via != 2 else 0.0
		cmd["pitch"] = stick
		if q:
			cmd["brake"] = true
		if space:
			cmd["jump"] = true
			cmd["rise"] = true
		craft.tick(dt, cmd)
		var b: Basis = craft.global_basis
		var f: Vector3 = -b.z
		var rt: Dictionary = craft.get_meta("rt69", {})
		var sf: Dictionary = craft.get_meta("sf69", {})
		var roll: bool = bool(rt.get("roll", false))
		var vel: Vector3 = craft.velocity
		var rtv: Vector3 = rt.get("v", Vector3.ZERO)
		var rv: Vector3 = rtv if roll else vel
		var vs := float(rt.get("vs", 0.0))
		var lo := float(rt.get("fly", 0.0))   # the HUD's "flying speed": thrust covers the drag of carrying the weight
		var hv := Vector2(rv.x, rv.z)
		var hf := Vector2(f.x, f.z)
		var slip := 0.0
		if hv.length() > 2.0 and hf.length() > 0.01:
			slip = rad_to_deg(absf(hv.angle_to(hf)))
		var p: Vector3 = craft.global_position
		rec.append({"t": ticks * dt, "i": ticks, "pos": p, "d": Vector2(p.x - p0.x, p.z - p0.z).length(), "y": p.y, "v": rv.length(), "vel": vel, "state": String(craft.flight_state),
			"has_rt": craft.has_meta("rt69"), "roll": roll, "rot": float(rt.get("rot", 0.0)), "h": float(rt.get("h", 0.0)), "load": float(rt.get("load", 0.0)), "vs": vs, "lo": lo,
			"thr": float(rt.get("thr", 0.0)), "rtv": rtv, "lever": float(craft.throttle), "nose": rad_to_deg(asin(clampf(f.y, -1.0, 1.0))), "head": rad_to_deg(atan2(-f.x, -f.z)),
			"bank": rad_to_deg(atan2(b.x.y, b.y.y)), "upang": rad_to_deg(acos(clampf(b.y.dot(gn), -1.0, 1.0))), "slip": slip, "has_sf": craft.has_meta("sf69"),
			"aoa": float(sf.get("aoa", rt.get("aoa", 0.0))), "stalled": bool(sf.get("stalled", false)), "sfv": sf.get("v", Vector3.ZERO), "crash": String(craft.crash_state),
			"msg": String(craft.flight_message), "has_sfv": sf.has("v")})


var arm := ""
var control := ""
var craft_name := "sabre"
var craft_id := "sabre"
var tuning: Dictionary = {}
var game: FakeGame = null
var rig: Rig = null
var ground: StaticBody3D = null
var ground_slope := -999.0
var bad: Array = []
var ran: Array = []
var notes: Array = []
var lane := 0
var arg := {"lever": 1.0, "pullat": 1.05, "secs": 60.0, "debug": 0.0, "yawvia": 0.0, "top": 0.0}
const TOPS := {"sabre": 325.0, "longsword": 300.0}   # data/v66/bfflight.json air table (Costa 29 Nov); the rig does not run the game's speed overlay, so it sets them (--top= overrides)
var sfsets: Dictionary = {}
const ALIAS := {"bombard": "longsword", "drawbridge": "dropship", "pelican": "dropship", "trebuchet": "vulture"}
var sets: Dictionary = {}
const MUST := {"unit": ["UNIT-STEER-CAP", "UNIT-WHEEL-LOAD", "UNIT-WHEEL-SLOW", "UNIT-CAN-ROTATE", "UNIT-LIFTOFF", "UNIT-NORMAL", "UNIT-BASIS", "UNIT-WHEELED"],
	"off": ["OFF-STILL", "OFF-NO-STATE", "OFF-SPACE-TAKEOFF"], "nohop": ["NOHOP-PARKED", "NOHOP-HEIGHT"],
	"handsoff": ["HANDSOFF-GROUND", "HANDSOFF-NOSE", "HANDSOFF-SPEED"],
	"liftoff": ["LIFT-GROUND-UNDER-STALL", "LIFT-OFF", "LIFT-HANDOVER", "LIFT-CLIMB"], "early": ["EARLY-NOSE-DOWN", "EARLY-NO-LIFT", "EARLY-RECOVER"],
	"abort": ["ABORT-STOPS", "ABORT-SHORTER"], "steer": ["STEER-STILL", "STEER-TURNS", "STEER-GRIP", "STEER-LEVEL"],
	"slope": ["SLOPE-ON-GROUND", "SLOPE-ANGLE"], "land": ["LAND-CAPTURE", "LAND-ROLLOUT", "LAND-HARD-NOT-CAPTURED"]}


func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		var s := String(a)
		if s.begins_with("--arm="):
			arm = s.trim_prefix("--arm=")
		elif s.begins_with("--control="):
			control = s.trim_prefix("--control=")
		elif s.begins_with("--craft="):
			craft_name = s.trim_prefix("--craft=").to_lower()
			craft_id = String(ALIAS.get(craft_name, craft_name))
		elif s.begins_with("--sfset="):   # a STALLFLIGHT number for this run (e.g. --sfset=thrust_static_g=1.2)
			var kv2 := s.trim_prefix("--sfset=").split("=")
			if kv2.size() == 2:
				sfsets[kv2[0]] = float(kv2[1])
		elif s.begins_with("--set="):
			var kv := s.trim_prefix("--set=").split("=")
			if kv.size() == 2:
				sets[kv[0]] = float(kv[1])
		else:
			for k in arg.keys():
				if s.begins_with("--" + String(k) + "="):
					arg[k] = float(s.trim_prefix("--" + String(k) + "="))
	var tun: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://fps/data/tuning.json"))
	if not tun.has(craft_id):
		for k in ["REACH_CRAFTW1_V66", "REACH_CRAFTW1_ROSTER_V66"]:
			OS.set_environment(k, "on")
	if ResourceLoader.exists("res://fps/v66/craftw1/loader.gd"):
		var cw = load("res://fps/v66/craftw1/loader.gd")
		if cw != null and cw.has_method("add_rows"):
			var more = cw.add_rows(tun)
			if more is Dictionary:
				tun = more
	if not tun.has(craft_id):
		print("ROLLTAKEOFF-%s[%s]: SKIP craft '%s' has no tuning row in this tree" % [arm.to_upper(), craft_name, craft_id])
		quit(0)
		return
	tuning["row"] = tun[craft_id]
	Inputs.install()
	game = FakeGame.new()
	game.name = "RollTakeoffGame"
	root.add_child(game)
	rig = Rig.new()
	game.add_child(rig)
	rig.on_timeout = _timeout
	rig.yaw_via = int(arg.yawvia)
	_run.call_deferred()


func _timeout() -> void:
	print("[FAIL] TIMEOUT sim time limit %.0f s reached (tick %d)" % [rig.limit_ticks / 60.0, rig.ticks])
	bad.append("TIMEOUT")
	print("ROLLTAKEOFF-%s[%s]: FAIL %s" % [arm.to_upper(), craft_name, ",".join(bad)])
	quit(2)


func _check(tag: String, ok: bool, msg: String) -> void:
	print(("[PASS] " if ok else "[FAIL] ") + tag + " " + msg)
	ran.append(tag)
	if not ok:
		bad.append(tag)


func _f(n: int) -> void:
	for i in n:
		await physics_frame


func _done() -> void:
	for tag in MUST.get(arm, []):
		if not ran.has(tag):
			bad.append(tag + "(never ran)")
	var line := "ROLLTAKEOFF-%s[%s]: %s" % [arm.to_upper(), craft_name, "PASS" if bad.is_empty() else "FAIL " + ",".join(bad)]
	if not notes.is_empty():
		line += " (" + "; ".join(notes) + ")"
	print(line)
	quit(0 if bad.is_empty() else 1)


func _run() -> void:
	await _f(2)
	SF.reset()
	RollV69.reset()
	SF.override = {"stallflight_v69": true}
	for k in sfsets:
		SF.override[k] = sfsets[k]
	var ov := {"rolltakeoff_v69": arm != "off" or control == "on"}
	if arm == "land":
		ov["rollland_v69"] = true
	if control != "" and control != "on":
		ov["control"] = control
	for k in sets:
		ov[k] = sets[k]
	RollV69.override = ov
	match arm:
		"unit": arm_unit()
		"off": await arm_off()
		"nohop": await arm_nohop()
		"handsoff": await arm_handsoff()
		"liftoff": await arm_liftoff()
		"early": await arm_early()
		"abort": await arm_abort()
		"steer": await arm_steer()
		"slope": await arm_slope()
		"land": await arm_land()
		"trace": await arm_trace()
		_:
			print("ROLLTAKEOFF-%s[%s]: FAIL (unknown arm)" % [arm.to_upper(), craft_name])
			quit(2)
			return
	_done()


# ---- rig ---------------------------------------------------------------------------------------------------------------------------------------------

func make_ground(slope_deg: float) -> void:
	if ground != null and is_instance_valid(ground):
		if is_equal_approx(ground_slope, slope_deg):
			return
		ground.queue_free()
	ground = StaticBody3D.new()
	ground.collision_layer = 1
	var cs := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(400.0, 2.0, 20000.0)
	cs.shape = box
	cs.position = Vector3(0.0, -1.0, -9700.0)   # top at local y 0, from z +300 to -19700 (the roll runs along -Z)
	ground.add_child(cs)
	game.add_child(ground)
	ground.transform = Transform3D(Basis(Vector3.RIGHT, deg_to_rad(slope_deg)), Vector3.ZERO)   # + angle: rising along -Z
	ground_slope = slope_deg


## The game's craft, seated, parked on the slab (wheel points just above the ground), the rig's inputs cleared. limit_s: the sim-time watchdog.
func park(limit_s: float, slope_deg := 0.0) -> CharacterBody3D:
	if rig.craft != null and is_instance_valid(rig.craft):
		game.aircraft.erase(rig.craft)
		rig.craft.queue_free()
		rig.craft = null
		await _f(2)
	make_ground(slope_deg)
	await _f(2)
	var c: CharacterBody3D = load(CTRL_PATH).new()
	lane += 1
	c.name = craft_id.capitalize() + str(lane)
	game.add_child(c)
	var row: Dictionary = (tuning["row"] as Dictionary).duplicate()
	if not ResourceLoader.exists(String(row.get("model", ""))):
		row["model"] = STUB
		if not notes.has("stand-in model (no art in this tree)"):
			notes.append("stand-in model (no art in this tree)")
	var cd := String(row.get("collisionData", ""))
	if cd != "" and not FileAccess.file_exists(cd) and not notes.has("no hull collision data in this tree"):
		notes.append("no hull collision data in this tree")
	c.setup(row)
	c.spawn_pose = Transform3D(Basis.IDENTITY, Vector3(0.0, 0.5, 0.0))
	var B := Basis(Vector3.RIGHT, deg_to_rad(slope_deg))
	var low := 0.0
	for g in c.gear:
		low = minf(low, (g as Vector3).y)
	c.global_transform = Transform3D(B, B.y * (0.08 - low))
	c.reset_physics_interpolation()
	c.in_space = false
	c.occupied = true
	c.flight_state = "parked"
	c.landed = true
	c.tuning = (c.tuning as Dictionary).duplicate()
	var top_set: float = float(arg.top) if float(arg.top) > 0.0 else float(TOPS.get(craft_id, 0.0))
	if top_set > 0.0:
		var bx: float = float(c.tuning.get("boostMaximum", c.tuning.get("maximum", 1.0))) / maxf(1.0, float(c.tuning.get("maximum", 1.0)))
		c.tuning["maximum"] = top_set
		c.tuning["boostMaximum"] = top_set * bx
	c.set_paused(false)
	game.aircraft.append(c)
	game.possession.seat = c
	await _f(2)
	var sc: int = c.support_count()
	_check("RIG-PARKED", sc == 4 and bool(c.plane_mode()) and String(c.flight_state) == "parked" and bool(c.occupied),
		"support_count %d, plane_mode %s, state %s, occupied %s, wheel points %d, lowest %.2f m" % [sc, str(c.plane_mode()), String(c.flight_state), str(c.occupied), c.gear.size(), low])
	rig.rec = []
	rig.ticks = 0
	rig.limit_ticks = int(limit_s * 60.0)
	rig.w = false
	rig.s_key = false
	rig.q = false
	rig.space = false
	rig.yaw = 0.0
	rig.pull = 0.0
	rig.stick = 0.0
	rig.ease = 0.0
	rig.lever = -1.0
	rig.hold = false
	rig.p0 = c.global_position
	rig.gn = B.y
	rig.craft = c
	return c


## Wait (at most max_s of sim time) until cond(last record) is true; the cond may change the rig's inputs.
func run_until(max_s: float, cond: Callable) -> bool:
	var n0: int = rig.ticks
	while rig.ticks - n0 < int(max_s * 60.0):
		await physics_frame
		if rig.rec.is_empty():
			continue
		if cond.call(rig.rec.back()):
			return true
	return false


func run_ticks(n: int) -> void:
	var n0: int = rig.ticks
	while rig.ticks - n0 < n:
		await physics_frame


## The stall speed of the craft as the module computes it (before any roll tick).
func vs_of(c) -> float:
	var s := {}
	var keep: Dictionary = RollV69._air(c, s, 0.0, false)
	FF.override = keep.over
	FF._cid = keep.cid
	return float(s.vs)


func first_idx(pred: Callable) -> int:
	for i in rig.rec.size():
		if pred.call(rig.rec[i]):
			return i
	return -1


func wrap_deg(a: float) -> float:
	return fposmod(a + 180.0, 360.0) - 180.0


## The takeoff method of the liftoff arm: W held; the stick (cmd.pitch) goes full back at pull_at x lift-off speed (0 = from the start) and stays there until the
## state is "flight"; then the pilot eases: the stick goes to hold AOA_EASE deg of angle of attack (stick = 0.2 x (AOA_EASE - aoa), a push when over), so it does not stall
## itself. Runs until 4 s after the hand-over (or the limit). Returns the summary; the records stay in rig.rec.
func takeoff(pull_at: float, limit_s: float, lever := -1.0) -> Dictionary:
	var c = await park(limit_s + 20.0)
	rig.w = true
	if pull_at <= 0.0:
		rig.stick = 1.0
	var st := {"pulling": pull_at <= 0.0, "h": -1, "off": false}
	await run_until(limit_s, func(r):
		if lever >= 0.0 and r.i > 2:
			rig.lever = lever
			rig.w = false
		if not st.pulling and r.roll and r.lo > 0.0 and r.v >= pull_at * r.lo:
			st.pulling = true
			rig.stick = 1.0
		if st.pulling and r.state == "flight":
			st.off = true
		if st.off:
			rig.stick = clampf(0.2 * (AOA_EASE - float(r.aoa)), -1.0, 1.0)
		if r.state == "flight":
			if st.h < 0:
				st.h = r.i
			if r.i >= st.h + 240:
				return true
		return false)
	var i_h := first_idx(func(r): return r.state == "flight")
	var res := {"i_h": i_h, "craft": c}
	if i_h >= 0:
		var r: Dictionary = rig.rec[i_h]
		res.dist = r.d
		res.t = r.t
		res.v = r.v
		res.lo = r.lo
		res.vs = r.vs
	return res


# ---- arms --------------------------------------------------------------------------------------------------------------------------------------------

func arm_unit() -> void:
	var R := RollV69
	var vs := 60.0
	var cap0 := R.steer_cap(0.0, 30.0, 14.0, 0.8)
	var cap10 := R.steer_cap(10.0, 30.0, 14.0, 0.8)
	var cap100 := R.steer_cap(100.0, 30.0, 14.0, 0.8)
	var cap100g := 0.8 * 9.8 / 100.0
	_check("UNIT-STEER-CAP", cap0 == 0.0 and absf(cap10 - deg_to_rad(30.0)) < 0.001 and cap100 <= cap100g + 1e-6 and cap100 > 0.0 and R.steer_cap(5.0, 30.0, 14.0, 0.8) < cap10,
		"standstill %.4f rad/s, 10 m/s %.4f (lock %.4f), 100 m/s %.4f (grip allows %.4f)" % [cap0, cap10, deg_to_rad(30.0), cap100, cap100g])
	var l0 := R.wheel_load(-9.8)
	var l1 := R.wheel_load(0.0)
	var l2 := R.wheel_load(4.0)
	var l3 := R.wheel_load(-4.9)
	var l4 := R.wheel_load(-30.0)
	_check("UNIT-WHEEL-LOAD", absf(l0 - 1.0) < 1e-5 and l1 == 0.0 and l2 == 0.0 and absf(l3 - 0.5) < 1e-5 and l4 == 1.0,
		"into the ground at 1 g %.2f, 0 %.2f, pushed away %.2f, half g %.2f, 3 g %.2f" % [l0, l1, l2, l3, l4])
	var s0 := R.wheel_slow(10.0, 2.0, 1.0)
	var s1 := R.wheel_slow(0.5, 10.0, 1.0)
	var s2 := R.wheel_slow(0.0, 10.0, 1.0)
	var s3 := R.wheel_slow(10.0, -5.0, 1.0)
	_check("UNIT-WHEEL-SLOW", absf(s0 - 8.0) < 1e-5 and s1 == 0.0 and s2 == 0.0 and s3 == 10.0 and s1 >= 0.0,
		"10 m/s - 2 m/s2 x 1 s = %.2f, 0.5 m/s under 10 m/s2 = %.2f (no reverse), standstill %.2f, negative brake %.2f" % [s0, s1, s2, s3])
	var cr_lo := R.can_rotate(0.3 * vs, vs, 0.6)
	var cr_hi := R.can_rotate(0.7 * vs, vs, 0.6)
	_check("UNIT-CAN-ROTATE", (not cr_lo) and cr_hi, "at 0.3 x vs %s (want false), at 0.7 x vs %s (want true), frac 0.6" % [str(cr_lo), str(cr_hi)])
	var lo1 := R.liftoff_mps(60.0, 18.0, 14.0)
	var lo2 := R.liftoff_mps(60.0, 18.0, 9.0)
	var lo3 := R.liftoff_mps(60.0, 18.0, 25.0)
	_check("UNIT-LIFTOFF", absf(lo1 - 60.0 * sqrt(18.0 / 14.0)) < 0.01 and absf(lo2 - 60.0 * sqrt(2.0)) < 0.01 and absf(lo3 - 60.0) < 0.01 and lo1 > 60.0,
		"vs 60: 14 deg of rotation %.2f m/s, 9 deg %.2f, 25 deg (past the stall angle) %.2f" % [lo1, lo2, lo3])
	var flat := [Vector3(-1, 0, -2), Vector3(1, 0, -2), Vector3(-1, 0, 2), Vector3(1, 0, 2)]
	var th := deg_to_rad(10.0)
	var tilt := []
	for p in flat:
		tilt.append(Vector3(p.x, -p.z * tan(th), p.z))
	var nf: Vector3 = R.ground_normal(flat)
	var nt: Vector3 = R.ground_normal(tilt)
	var want := Vector3.UP.rotated(Vector3.RIGHT, th)
	var few: Vector3 = R.ground_normal([Vector3.ZERO, Vector3.RIGHT])
	var err_f := rad_to_deg(nf.angle_to(Vector3.UP))
	var err_t := rad_to_deg(nt.angle_to(want))
	_check("UNIT-NORMAL", err_f < 0.01 and err_t < 0.01 and absf(rad_to_deg(nt.angle_to(Vector3.UP)) - 10.0) < 0.01 and few == Vector3.UP,
		"flat: %.4f deg off UP, tilted 10 deg: %.4f deg off the expected normal (angle to UP %.3f deg), under 3 points UP" % [err_f, err_t, rad_to_deg(nt.angle_to(Vector3.UP))])
	var rot := deg_to_rad(8.0)
	var worst_orth := 0.0
	var worst_nose := 0.0
	var worst_up := 0.0
	var worst_head := 0.0
	for n in [Vector3.UP, want, Vector3.UP.rotated(Vector3.FORWARD, deg_to_rad(-6.0))]:
		for hd in [Vector3.FORWARD, Vector3(1, 0.3, -1), Vector3(-1, 0, -0.2)]:
			var b: Basis = R.ground_basis(hd, n, rot)
			worst_orth = maxf(worst_orth, maxf(absf(b.determinant() - 1.0), maxf(absf(b.x.length() - 1.0), maxf(absf(b.y.length() - 1.0), absf(b.z.length() - 1.0)))))
			worst_orth = maxf(worst_orth, maxf(absf(b.x.dot(b.y)), maxf(absf(b.x.dot(b.z)), absf(b.y.dot(b.z)))))
			worst_nose = maxf(worst_nose, absf(rad_to_deg(asin(clampf((-b.z).dot(n), -1.0, 1.0))) - 8.0))
			worst_up = maxf(worst_up, absf(rad_to_deg(b.y.angle_to(n)) - 8.0))
			var hproj: Vector3 = (hd as Vector3) - (n as Vector3) * (hd as Vector3).dot(n)
			worst_head = maxf(worst_head, rad_to_deg(hproj.angle_to(-b.z - n * (-b.z).dot(n))))
	_check("UNIT-BASIS", worst_orth < 1e-5 and worst_nose < 0.01 and worst_up < 0.01 and worst_head < 0.01,
		"9 bases: orthonormal to %.6f, nose %.4f deg off the wanted 8 deg above the ground, hull up %.4f deg off 8 deg from the normal, heading error %.4f deg" % [worst_orth, worst_nose, worst_up, worst_head])
	_check("UNIT-WHEELED", R.wheeled("sabre") and R.wheeled("longsword") and not R.wheeled("dropship") and not R.wheeled(""),
		"sabre %s, longsword %s, dropship %s" % [str(R.wheeled("sabre")), str(R.wheeled("longsword")), str(R.wheeled("dropship"))])


func arm_off() -> void:
	var c = await park(60.0)
	rig.w = true
	await run_ticks(180)
	var r: Dictionary = rig.rec.back()
	var moved: float = (r.pos as Vector3).distance_to(rig.p0)
	_check("OFF-STILL", moved < 0.05 and (r.vel as Vector3).length() < 0.05 and String(r.state) == "parked",
		"W held 3 s, rolltakeoff_v69 %s: moved %.3f m, speed %.3f m/s, state %s, lever %.2f" % [str(RollV69.flag("rolltakeoff_v69")), moved, (r.vel as Vector3).length(), String(r.state), float(r.lever)])
	var any_meta := false
	for q in rig.rec:
		any_meta = any_meta or bool(q.has_rt)
	_check("OFF-NO-STATE", not any_meta and not c.has_meta("rt69") and int(RollV69.stats.roll) == 0, "rt69 meta ever present %s, module roll ticks %d" % [str(any_meta), int(RollV69.stats.roll)])
	rig.w = false
	rig.space = true
	var got := await run_until(3.0, func(q): return String(q.state) == "takeoff")
	_check("OFF-SPACE-TAKEOFF", got, "Space press on the ground: old takeoff reached %s, state now %s" % [str(got), String(rig.rec.back().state)])


func arm_nohop() -> void:
	var c = await park(60.0)
	var y0: float = c.global_position.y
	rig.space = true
	await run_ticks(180)
	var all_parked := true
	var dy := 0.0
	var states := {}
	for r in rig.rec:
		all_parked = all_parked and String(r.state) == "parked"
		states[r.state] = true
		dy = maxf(dy, absf(float(r.y) - y0))
	var last: Dictionary = rig.rec.back()
	_check("NOHOP-PARKED", all_parked and not bool(last.roll) and (last.vel as Vector3).length() < 0.05,
		"Space held 3 s: states seen %s, roll %s, speed %.3f m/s, message '%s', no-hop presses counted %d" % [str(states.keys()), str(last.roll), (last.vel as Vector3).length(), String(last.msg), int(RollV69.stats.space)])
	_check("NOHOP-HEIGHT", dy < 0.01, "largest height change %.4f m over 3 s" % dy)


func arm_handsoff() -> void:
	await park(100.0)
	rig.w = true
	await run_until(60.0, func(q): return String(q.state) != "parked")
	var hmax := 0.0
	var rotmax := 0.0
	var nosemax := 0.0
	var vmax := 0.0
	var lo := 0.0
	var left := -1
	for r in rig.rec:
		if r.has_rt:
			hmax = maxf(hmax, float(r.h))
		rotmax = maxf(rotmax, absf(float(r.rot)))
		nosemax = maxf(nosemax, absf(float(r.nose)))
		vmax = maxf(vmax, float(r.v))
		lo = maxf(lo, float(r.lo))
		if left < 0 and String(r.state) != "parked":
			left = int(r.i)
	var last: Dictionary = rig.rec.back()
	_check("HANDSOFF-GROUND", hmax <= 0.02 and left < 0, "%.0f s, W held, no stick: highest wheel height %.4f m, left 'parked' at tick %d (-1 = never), final state %s" % [float(last.t), hmax, left, String(last.state)])
	_check("HANDSOFF-NOSE", rotmax < 1e-6 and nosemax < 0.05, "largest nose angle %.4f deg (rot %.6f rad)" % [nosemax, rotmax])
	_check("HANDSOFF-SPEED", vmax > lo and lo > 0.0, "top speed %.1f m/s, lift-off speed %.1f m/s, stall speed %.1f m/s (so it had the speed and did not fly)" % [vmax, lo, float(last.vs)])


func arm_liftoff() -> void:
	var res := await takeoff(PULL_AT, 120.0)
	var i_h: int = res.i_h
	var vs := 0.0
	var lo := 0.0
	for r in rig.rec:
		vs = maxf(vs, float(r.vs))
		lo = maxf(lo, float(r.lo))
	var worst_h := 0.0
	var n_under := 0
	for r in rig.rec:
		if (i_h >= 0 and int(r.i) >= int(rig.rec[i_h].i)) or not bool(r.roll):
			continue
		if float(r.v) < float(r.vs):
			n_under += 1
			worst_h = maxf(worst_h, float(r.h))
	_check("LIFT-GROUND-UNDER-STALL", worst_h <= 0.02 and n_under > 0, "%d ticks under the stall speed %.1f m/s: highest wheel %.4f m" % [n_under, vs, worst_h])
	_check("LIFT-OFF", i_h >= 0, "reached flight %s: run %.0f m, %.1f s, lift-off speed %.1f m/s (formula %.1f, stall speed %.1f)" % [str(i_h >= 0), float(res.get("dist", -1.0)), float(res.get("t", -1.0)), float(res.get("v", -1.0)), lo, vs])
	if i_h < 0:
		for tag in ["LIFT-HANDOVER", "LIFT-CLIMB"]:
			_check(tag, false, "no hand-over")
		return
	var h0: Dictionary = rig.rec[i_h]
	var prev: Dictionary = rig.rec[i_h - 1]
	var h1: Dictionary = rig.rec[i_h + 1]
	var dv: float = ((h0.sfv as Vector3) - (prev.rtv as Vector3)).length()
	var dv1: float = float(h0.v) - float(h1.v)
	_check("LIFT-HANDOVER", bool(h0.has_sf) and bool(h0.has_sfv) and dv <= 1.5 and (h0.sfv as Vector3).y >= -0.01 and dv1 <= 2.0,
		"first flight tick: sf69 velocity %s vs last roll velocity %s: differ %.2f m/s, vertical %+.2f m/s; next tick speed %.1f -> %.1f (lost %.2f m/s)" % [str(h0.sfv), str(prev.rtv), dv, (h0.sfv as Vector3).y, float(h0.v), float(h1.v), dv1])
	var k: int = mini(i_h + 180, rig.rec.size() - 1)
	var r3: Dictionary = rig.rec[k]
	var any_stall := false
	var any_crash := false
	for j in range(i_h, k + 1):
		any_stall = any_stall or bool(rig.rec[j].stalled)
		any_crash = any_crash or String(rig.rec[j].crash) != ""
	_check("LIFT-CLIMB", k == i_h + 180 and float(r3.y) - rig.p0.y > 3.0 and not any_stall and not any_crash and String(r3.crash) == "",
		"3 s after hand-over: %.1f m over the runway (origin %.2f m up at hand-over, speed there %.1f), speed %.1f m/s, nose %+.1f deg, aoa %+.1f, stalled in between %s, crash state seen in between %s, crash '%s'" % [float(r3.y), float(h0.y), float(h0.v), float(r3.v), float(r3.nose), float(r3.aoa), str(any_stall), str(any_crash), String(r3.crash)])
	# information only (no verdict): the same pilot, pulling later
	for pa in [1.2, 1.4]:
		var r2 := await takeoff(pa, 120.0)
		if int(r2.i_h) >= 0 and int(r2.i_h) + 180 < rig.rec.size():
			var q: Dictionary = rig.rec[int(r2.i_h) + 180]
			var stalled := false
			for j in range(int(r2.i_h), int(r2.i_h) + 181):
				stalled = stalled or bool(rig.rec[j].stalled)
			notes.append("pull at %.2f x lift-off speed: off after %.0f m / %.1f s at %.1f m/s, 3 s later %.1f m up, stalled %s, crash '%s'" % [pa, float(r2.dist), float(r2.t), float(r2.v), float(q.y), str(stalled), String(q.crash)])
		else:
			notes.append("pull at %.2f x lift-off speed: never reached flight" % pa)


func arm_early() -> void:
	var res := await takeoff(0.0, 60.0)
	var i_h: int = res.i_h
	var bad_nose := 0
	var worst_rot := 0.0
	var n_slow := 0
	var worst_h := 0.0
	var n_under := 0
	var frac := RollV69.val("rotate_frac", 0.6)
	var vs := 0.0
	var vmax_flat := 0.0
	for r in rig.rec:
		vs = maxf(vs, float(r.vs))
		if not bool(r.roll) or (i_h >= 0 and int(r.i) >= int(rig.rec[i_h].i)):
			continue
		if float(r.v) < frac * float(r.vs) - 2.0:
			n_slow += 1
			worst_rot = maxf(worst_rot, float(r.rot))
			if float(r.rot) > 1e-6:
				bad_nose += 1
		if float(r.v) < frac * float(r.vs):   # under rotate speed the nose is down: nothing can lift it (nose-up, 1.6 g engines carry part of the weight, so stall speed is not the line)
			n_under += 1
			worst_h = maxf(worst_h, float(r.h))
	_check("EARLY-NOSE-DOWN", bad_nose == 0 and n_slow > 0, "full pull from standstill: %d ticks under %.0f %% of stall speed - 2 (%.1f m/s), largest nose-up %.5f rad, ticks with the nose up %d" % [n_slow, frac * 100.0, frac * vs - 2.0, worst_rot, bad_nose])
	_check("EARLY-NO-LIFT", worst_h <= 0.02 and n_under > 0, "%d ticks under rotate speed (60 %% of the stall speed %.1f m/s): highest wheel %.4f m" % [n_under, vs, worst_h])
	var vtop := 0.0
	for r in rig.rec:
		vtop = maxf(vtop, float(r.v))
	var last_e: Dictionary = rig.rec.back()
	# NO ASSISTS: nothing lowers the nose for the pilot. Held back from the start the craft sits nose-high in its own drag and does not fly away.
	notes.append("full pull held 60 s: lifted off %s, top speed %.1f m/s (stall %.1f, flying speed %.1f), nose %+.1f deg, wings carry %d %%" % [str(i_h >= 0), vtop, vs, float(last_e.lo), float(last_e.nose), int(round((1.0 - float(last_e.load)) * 100.0))])   # no verdict: weak engines never fly away with the pull held, 1.6 g engines do; both are physics
	# ...and it is the pilot's to fix: push the nose down, let it run to flying speed, pull again.
	var c2 = await park(200.0)
	rig.w = true
	rig.stick = 1.0
	var st := {"phase": 0, "t0": 0.0, "h": -1}
	await run_until(180.0, func(r):
		if st.phase == 0 and r.t > 25.0:
			st.phase = 1
		if st.phase == 1:
			rig.stick = -1.0 if float(r.rot) > 0.0005 else 0.0
			if r.lo > 0.0 and r.v >= 1.05 * r.lo:
				st.phase = 2
		if st.phase == 2:
			rig.stick = 1.0
			if r.state == "flight":
				st.phase = 3
		if st.phase == 3:
			rig.stick = clampf(0.2 * (AOA_EASE - float(r.aoa)), -1.0, 1.0)
			if st.h < 0:
				st.h = r.i
			if r.i >= st.h + 180:
				return true
		return false)
	var le: Dictionary = rig.rec.back()
	_check("EARLY-RECOVER", int(st.phase) == 3 and float(le.y) > 3.0 and String(le.crash) == "", "after 25 s held back the pilot pushes the nose down, runs to flying speed and pulls: phase %d, %.0f m down the strip, %.1f m up 3 s after lift-off, crash '%s'" % [int(st.phase), float(le.d), float(le.y), String(le.crash)])


func brake_run(with_q: bool) -> Dictionary:
	await park(300.0)
	rig.w = true
	var st := {"i0": -1, "d0": 0.0, "v0": 0.0, "t0": 0.0}
	var stopped := await run_until(120.0, func(r):
		if st.i0 < 0:
			if r.roll and r.lo > 0.0 and r.v >= 0.5 * r.lo:
				st.i0 = r.i
				st.d0 = r.d
				st.v0 = r.v
				st.t0 = r.t
				rig.w = false
				rig.s_key = true
				rig.q = with_q
			return false
		if not with_q and float(r.lever) <= 0.001:
			rig.s_key = false   # the coast run: S only until the lever is down (S held at idle is the wheel brake)
		return String(r.state) == "parked" and not bool(r.roll) and r.v < 0.01)
	var last: Dictionary = rig.rec.back()
	var c = rig.craft
	return {"started": st.i0 >= 0, "stopped": stopped, "dist": float(last.d) - float(st.d0), "secs": float(last.t) - float(st.t0), "v0": st.v0, "state": String(last.state), "roll": bool(last.roll),
		"vel": (c.velocity as Vector3).length(), "thr": float(c.throttle), "d_end": float(last.d)}


func arm_abort() -> void:
	var a := await brake_run(true)
	_check("ABORT-STOPS", bool(a.started) and bool(a.stopped) and String(a.state) == "parked" and not bool(a.roll) and float(a.vel) < 0.01 and float(a.thr) <= 0.001 and float(a.secs) <= 60.0,
		"S + Q from %.1f m/s: stopped %s after %.1f s and %.0f m, state %s, roll %s, velocity %.3f, lever %.3f" % [float(a.v0), str(a.stopped), float(a.secs), float(a.dist), String(a.state), str(a.roll), float(a.vel), float(a.thr)])
	var b := await brake_run(false)
	var ratio := float(a.dist) / maxf(0.001, float(b.dist))
	_check("ABORT-SHORTER", bool(b.started) and float(a.dist) < 0.6 * float(b.dist), "S + Q %.0f m (%.1f s) vs S only %.0f m (%.1f s, stopped %s) from %.1f m/s: ratio %.2f (limit 0.60)" % [float(a.dist), float(a.secs), float(b.dist), float(b.secs), str(b.stopped), float(b.v0), ratio])


func arm_steer() -> void:
	# --- lever down, standstill
	await park(60.0)
	rig.yaw = 1.0
	await run_ticks(120)
	var h_a := absf(wrap_deg(float(rig.rec.back().head) - float(rig.rec[0].head)))
	# --- rolling flag set, lever up, brake held: standing on the spot
	await park(60.0)
	rig.w = true
	await run_ticks(3)
	rig.q = true
	rig.yaw = 1.0
	var i0: int = rig.rec.size()
	var head0: float = float(rig.rec.back().head)
	var rolling_at := bool(rig.rec.back().roll)
	await run_ticks(120)
	var h_b := absf(wrap_deg(float(rig.rec.back().head) - head0))
	var v_b: float = float(rig.rec.back().v)
	_check("STEER-STILL", h_a < 0.5 and h_b < 0.5 and rolling_at, "yaw stick 2 s: lever down heading changed %.3f deg; lever up + Q (rolling %s, %.2f m/s) %.3f deg (limit 0.5)" % [h_a, str(rolling_at), v_b, h_b])
	# --- 15 m/s, stick held 3 s
	await park(100.0)
	rig.w = true
	await run_until(60.0, func(r): return float(r.v) >= 15.0)
	rig.w = false
	rig.yaw = 1.0
	var n0: int = rig.rec.size()
	var head1: float = float(rig.rec.back().head)
	var v1: float = float(rig.rec.back().v)
	await run_ticks(180)
	var turned := 0.0
	var slip_max := 0.0
	var bank_max := 0.0
	var vmax := 0.0
	var left := false
	for j in range(n0, rig.rec.size()):
		var r: Dictionary = rig.rec[j]
		turned = maxf(turned, absf(wrap_deg(float(r.head) - head1)))
		slip_max = maxf(slip_max, float(r.slip))
		bank_max = maxf(bank_max, absf(float(r.bank)))
		vmax = maxf(vmax, float(r.v))
		left = left or String(r.state) != "parked"
	var last: Dictionary = rig.rec.back()
	var turn_end := absf(wrap_deg(float(last.head) - head1))
	_check("STEER-TURNS", turn_end > 10.0, "stick held 3 s from %.1f m/s (to %.1f): heading changed %.1f deg (turn rate %.1f deg/s), still parked %s" % [v1, vmax, turn_end, turn_end / 3.0, str(not left)])
	_check("STEER-GRIP", slip_max < GRIP_MAX_DEG, "largest angle between velocity and nose %.3f deg (limit %.0f deg)" % [slip_max, GRIP_MAX_DEG])
	_check("STEER-LEVEL", bank_max < 0.5, "largest bank %.3f deg (limit 0.5)" % bank_max)


func arm_slope() -> void:
	var c = await park(60.0, 4.0)
	rig.w = true
	await run_ticks(2)
	rig.w = false
	rig.lever = 0.5
	await run_until(12.0, func(r): return String(r.state) != "parked")
	var hmax := 0.0
	var upmax := 0.0
	var t_roll := -1.0
	var n_late := 0
	var left := false
	for r in rig.rec:
		if not bool(r.roll):
			continue
		if t_roll < 0.0:
			t_roll = float(r.t)
		hmax = maxf(hmax, float(r.h))
		left = left or String(r.state) != "parked"
		if float(r.t) - t_roll >= 2.0:
			n_late += 1
			upmax = maxf(upmax, float(r.upang))
	var last: Dictionary = rig.rec.back()
	var dist: float = float(last.d)
	var rise: float = float(last.y) - rig.p0.y
	var want := dist * tan(deg_to_rad(4.0))
	_check("SLOPE-ON-GROUND", hmax <= 0.05 and not left and String(last.state) == "parked" and dist > 20.0 and rise > 0.9 * want - 0.2,
		"%.0f s at lever 0.5 on a 4 deg slope: rolled %.0f m (%.1f m/s), rose %.2f m (the ground rises %.2f m), highest wheel %.4f m, left parked %s, state %s" % [float(last.t), dist, float(last.v), rise, want, hmax, str(left), String(last.state)])
	_check("SLOPE-ANGLE", n_late > 60 and upmax < 1.5, "after 2 s of rolling (%d ticks): hull up within %.2f deg of the ground's normal (limit 1.5), nose %+.2f deg (ground 4.00)" % [n_late, upmax, float(last.nose)])


## Park a tick (so the ride height is measured), then put the craft in flight 4 m up at 1.2 x vs, nose 4 deg up, sinking `sink` m/s, lever 0.
func put_in_flight(sink: float) -> CharacterBody3D:
	var c = await park(120.0)
	await run_ticks(3)
	rig.hold = true
	var vs := vs_of(c)
	var spd := 1.3 * vs   # a flown approach: slow, nose high enough that the wings still carry it (at the real top speeds a 4 deg nose sinks too fast for wheels)
	var y: float = c.global_position.y + 2.0
	c.global_transform = Transform3D(Basis(Vector3.RIGHT, deg_to_rad(11.0)), Vector3(0.0, y, 0.0))
	c.velocity = Vector3(0.0, -sink, -spd)
	c.plane_speed = spd
	c.throttle = 0.0
	c.landed = false
	c.flight_state = "flight"
	c.contact_count = 0
	# STALLFLIGHT keeps its own velocity (the controller resets c.velocity along the nose each tick): seed it as a flight that was already going on
	var f: Dictionary = SF.st(c)
	f.clear()
	f.v = c.velocity
	f.pos = c.global_position - (c.velocity as Vector3) / 60.0
	f.dt = 1.0 / 60.0
	f.frame = Engine.get_physics_frames()
	f.thr = 0.0
	f.swing = false
	f.wp = 0.0
	f.wy = 0.0
	f.tr = false
	f.tr_t = 0.0
	f.tr_k = 0.0
	f.bo = false
	rig.p0 = c.global_position
	rig.lever = 0.0
	rig.rec = []
	rig.hold = false
	return c


func arm_land() -> void:
	var td0 := int(RollV69.stats.touchdown)
	var c = await put_in_flight(2.0)
	var vs := vs_of(c)
	var got := await run_until(15.0, func(r): return String(r.state) == "parked" and bool(r.roll))
	var last: Dictionary = rig.rec.back()
	var td := int(RollV69.stats.touchdown) - td0
	_check("LAND-CAPTURE", got and td == 1 and String(last.crash) == "" and String(last.state) == "parked" and bool(last.roll),
		"2 m up, %.1f m/s (1.3 x vs %.1f), nose 11 deg, sinking 2: parked+rolling %s after %.1f s, touchdown count +%d, crash '%s', speed %.1f m/s, nose %+.1f deg, sink at the end %.2f" % [1.3 * vs, vs, str(got), float(last.t), td, String(last.crash), float(last.v), float(last.nose), (last.vel as Vector3).y])
	rig.q = true
	rig.s_key = true
	rig.lever = -1.0
	var v_td: float = float(last.v)
	var d_td: float = float(last.d)
	var stopped := await run_until(60.0, func(r): return String(r.state) == "parked" and not bool(r.roll) and r.v < 0.01)
	var end: Dictionary = rig.rec.back()
	_check("LAND-ROLLOUT", got and stopped and String(end.state) == "parked" and not bool(end.roll),
		"Q + S from %.1f m/s at touch-down: stopped %s after %.1f s and %.0f m, state %s, roll %s" % [v_td, str(stopped), float(end.t) - float(last.t), float(end.d) - d_td, String(end.state), str(end.roll)])
	var td1 := int(RollV69.stats.touchdown)
	var c2 = await put_in_flight(12.0)
	await run_until(8.0, func(r): return String(r.state) != "flight" or String(r.crash) != "" or float(r.y) < -1.0)
	await run_ticks(30)
	var l2: Dictionary = rig.rec.back()
	var worst_sink := 0.0
	var y_at := 0.0
	for r in rig.rec:
		if String(r.state) == "flight" and -float((r.vel as Vector3).y) > worst_sink:
			worst_sink = -float((r.vel as Vector3).y)
			y_at = float(r.y)
		if String(r.state) != "flight":
			break
	if arg.get("debug", 0.0) > 0.0:
		for i in range(0, mini(rig.rec.size(), 120), 6):
			print("DBG t %.2f y %.2f vy %.2f v %.1f state %s roll %s h %.3f" % [float(rig.rec[i].t), float(rig.rec[i].y), float((rig.rec[i].vel as Vector3).y), float(rig.rec[i].v), String(rig.rec[i].state), str(rig.rec[i].roll), float(rig.rec[i].h)])
	_check("LAND-HARD-NOT-CAPTURED", int(RollV69.stats.touchdown) == td1 and not bool(l2.roll),
		"sinking 12 m/s (fastest sink seen in flight %.1f m/s at %.2f m): touchdown count %d -> %d, hard-landing count %d, state %s, roll %s, crash '%s', height %.2f m" % [worst_sink, y_at, td1, int(RollV69.stats.touchdown), int(RollV69.stats.hard), String(l2.state), str(l2.roll), String(l2.crash), float(l2.y)])


func arm_trace() -> void:
	var lever := float(arg.lever)
	var pullat := float(arg.pullat)
	var c = await park(float(arg.secs) + 30.0)
	rig.w = true
	var st := {"pulling": false}
	await run_until(float(arg.secs), func(r):
		if r.i > 2:
			rig.w = false
			rig.lever = lever
		if pullat > 0.0 and not st.pulling and r.roll and r.lo > 0.0 and r.v >= pullat * r.lo:
			st.pulling = true
			rig.stick = 1.0
		if st.pulling and r.state == "flight":
			rig.stick = clampf(0.2 * (AOA_EASE - float(r.aoa)), -1.0, 1.0)
		return false)
	for i in range(0, rig.rec.size(), 30):
		var r: Dictionary = rig.rec[i]
		print("TRACE t %5.1f d %7.1f v %5.1f nose %+6.2f load %.2f h %.3f %s y %.2f aoa %+5.1f lo %.1f | %s" % [float(r.t), float(r.d), float(r.v), float(r.nose), float(r.load), float(r.h), String(r.state), float(r.y), float(r.aoa), float(r.lo), String(r.msg)])
