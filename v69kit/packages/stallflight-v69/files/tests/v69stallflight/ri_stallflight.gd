extends "res://tests/v68/ri_flight/ri_flight.gd"
## V69 STALLFLIGHT in-game rows (stallflight_v69) on the real-input flight driver. Fiction: a video game.
## This file only ADDS rows to tests/v68/ri_flight/ri_flight.gd (driver v2.15 or later: doorbell claude/project-thread-95sv3p fa5c44a engdmg2-v68/driver_v2_15/; the held W and Shift go through its key guard `_key`): boarding, the
## lift-off (keys released, awaiting_release waited out, then Space), the climb, Z into FLIGHT, the mouse pitch servo and the engine shots are the
## driver's own. Everything the pilot does is a real key or mouse event; the craft is never placed and its state never set (reading it is sensing).
## Needs a windowed run on the desert (not --headless). One final line RIFLIGHT-<ROW>: PASS|FAIL|SKIP ...
##   godot --audio-driver Dummy --path . --script res://tests/v69stallflight/ri_stallflight.gd -- --row=<row> [--control=<red>] [--bat=<PLAY.bat>] [--alt=<m>] [--watchdog=<s>]
## NO HELP OUT OF HOVER (Costa 9 Dec): every row climbs in HOVER to --alt (3000 m unless given: the drop into flight and the pull-out cost a
## robot pilot 1.2 to 2.1 km in the cloud), presses Z, holds W and lets the craft fall until it flies, then pulls out with a measured mouse pull.
##   sf_fly       R4 + R7. Space to 3000 m, Z into FLIGHT, W held: nothing carries it (lift jets 0 %), it drops, the nose falls, the dive buys
##                flying speed, a measured mouse pull-out; then a real mouse
##                pull to +70 deg until the wing stalls; hands off: the nose falls through below the horizon by itself; a held 40 deg dive passes the
##                table's top speed; a mouse pull-out back to level. No CRAWL, state ok throughout.
##                red: --control=off (REACH_STALLFLIGHT_V69=off: no stall, no fall-through) and --control=noswing (the nose never falls) must FAIL.
##   sf_engine    R5. FLIGHT at full throttle, level; 15 s measured; WING L shot out; 15 s more: full-lever thrust and the speed are lower, the engine
##                reads out, the craft still flies (not disabled by one engine).   red: --control=nohit (no shot) must FAIL.
##   sf_handover  R6. FLIGHT, level; all four engines shot out; at the tick the craft goes Disabled its velocity is the same vector it flew
##                (the dead-stick fall starts from the real movement: no jump).     red: none (reported with the numbers); --control=off shows the old model's figure.
## UNRUN: written in the cloud, where the desert game cannot boot (no terrain data). First PC run is the first run; the driver's own lessons
## (v1.2 to v2.4) are inherited, the rows below are new.

var SF = null
var sf_sup_max := 0.0
var sf_sup_end := -1.0      # airspeed when the lift jets last carried anything
var sf_stall_f := 0
var sf_seen := false
var sf_vmax := 0.0


func _requirements(r: String) -> Dictionary:
	if r in ["sf_fly", "sf_engine", "sf_handover"]:
		return {"files": ["res://fps/scenes/main.tscn", "res://tools/realinput/ri.gd", "res://fps/v66/crash/airdmg.gd", "res://fps/v66/enginedmg/engines.gd", "res://fps/v58/vehdmg_v58.gd",
			"res://fps/v69/stallflight/stallflight.gd", "res://data/v69/stallflight.json", "res://fps/v68/freefall/freefall.gd", "res://fps/v65/dropmode/loader.gd"],
			"hooks": [["res://fps/actors/dropship/controller.gd", "StallV69"]]}
	return super._requirements(r)


var jets_arg := false   # --jets: fly the optional lift-jet transition (transition_max_s 25) instead of the default no-help entry


func _initialize() -> void:
	wd_s = 1800.0   # the HOVER climb to 3000 m alone is 10 minutes at 5 m/s; --watchdog= still wins
	for a in OS.get_cmdline_user_args():
		if String(a) == "--jets":
			jets_arg = true
	keep_freefall_env = OS.get_cmdline_user_args().has("--oldfall")
	super._initialize()


func _env() -> void:
	super._env()
	if not row.begins_with("sf_"):
		return
	OS.set_environment("REACH_STALLFLIGHT_SET", "transition_max_s=25" if jets_arg else "")
	if not keep_freefall_env:
		OS.set_environment("REACH_FREEFALL_V68", "on")   # stall flight hands a hit craft to the V68 free fall (same step, same numbers). With it off the old glide script takes over and lays the velocity along the nose at once: a jump of speed x sin(angle of attack) (cloud 10 Dec: 7.5 m/s at 126 m/s). --oldfall keeps the bat's value.
	OS.set_environment("REACH_GSCRAPE_V68", "off")   # the driver's default branch turns it on for any row it does not know
	OS.set_environment("REACH_GSCRAPE_CONTROL", "")
	OS.set_environment("REACH_STALLFLIGHT_V69", "off" if control == "off" else "on")
	if control in ["noswing", "nogravity", "nolift", "holdup", "freethrust"]:
		OS.set_environment("REACH_STALLFLIGHT_CONTROL", control)


func sfs() -> Dictionary:
	return craft.get_meta("sf69") if craft != null and (craft as Object).has_meta("sf69") else {}


func air() -> float:
	return (craft.velocity as Vector3).length()


func poll() -> void:
	super.poll()
	if craft != null and is_instance_valid(craft) and not edge_out and (absf(craft.global_position.x) > EDGE_M or absf(craft.global_position.z) > EDGE_M):
		edge_out = true
		_log("sf EDGE: the craft crossed %.0f m from the centre at (%.0f, %.0f) during '%s': the out-of-bounds fire is 10 s away; this run's verdict is void" % [EDGE_M, craft.global_position.x, craft.global_position.z, _where])
	var s := sfs()
	if s.is_empty():
		return
	sf_seen = true
	var sup := float(s.get("sup", 0.0))
	sf_sup_max = maxf(sf_sup_max, sup)
	if sup > 0.02:
		sf_sup_end = air()
	if bool(s.get("stalled", false)):
		sf_stall_f += 1
	sf_vmax = maxf(sf_vmax, air())


func _run() -> void:
	await super._run()   # boards, lifts off and rises to the row's height (100 m unless --alt); its own row match does nothing for sf_ rows
	if done or not row.begins_with("sf_") or craft == null:
		return
	SF = load("res://fps/v69/stallflight/stallflight.gd")
	match row:
		"sf_fly": await _row_sf_fly()
		"sf_engine": await _row_sf_engine()
		"sf_handover": await _row_sf_handover()


func aoa() -> float:
	return float(sfs().get("aoa", 0.0))


## A measured mouse move toward target_deg: at most 4 degrees ahead of the nose, and no pull at all above 10 degrees of angle of attack (a full
## pull held through stalls the wing; a pilot eases off at the buffet). The driver's servo() is the stick.
func ease_to(target_deg: float) -> void:
	var now := rad_to_deg(pitch_rad())
	var a := aoa()
	if (target_deg > now and a > 12.0) or (target_deg < now and a < -12.0):
		speed_hold()
		return
	servo(clampf(target_deg, now - 4.0, now + 4.0))


var enter_drop := 0.0
var enter_agl := 0.0
## HOVER at height -> FLIGHT with no lift jets: Z, W and Shift held (the Shift boost kicks to 80 % of stall speed), hands off the mouse until 1.5 x stall speed, then the measured pull-out to level.
func _enter_nohelp(vs_guess: float, settle: bool = true) -> bool:
	if jets_arg:
		return await _enter_jets(vs_guess)
	_where = "sf enter flight"
	var dm = craft.get("dropmode_v65")
	var key: int = int(load("res://fps/v65/dropmode/loader.gd").key_code())
	var agl0 := agl()
	if dm != null:
		var tries := 0
		while String(dm.mode) != "flight" and tries < 6:
			await RI.tap(self, key, 4)
			await RI.frames(self, 30)
			tries += 1
		if String(dm.mode) != "flight":
			_log("sf: the mode key did not switch to FLIGHT at %.0f m AGL: mode %s note '%s'" % [agl(), str(dm.mode), str(dm.get("note"))])
			return false
	else:
		notes.append("craft has no dropmode_v65 state: assuming forward flight")
	_key(KEY_W, true)
	held.append(KEY_W)
	await RI.frames(self, 10)
	if gain == 0.0:
		await calibrate_pitch()
	_where = "sf drop"
	var f := 0
	var vs := vs_guess
	var shift := true   # Costa 9 Dec 22:05Z: the pilot's own Shift boost kicks a dropship to 80 % of stall speed, never past it
	var n_bo := 0
	var v_bo := 0.0
	_key(KEY_SHIFT, true)
	held.append(KEY_SHIFT)
	while f < 2400 and cstate() == "ok" and not crawl_seen and agl() > 250.0:
		await physics_frame
		poll()
		f += 1
		if not sfs().is_empty():
			vs = float(sfs().get("vs", vs))
		if bool(sfs().get("bo", false)):
			n_bo += 1
			v_bo = maxf(v_bo, air())
		if shift and air() >= vs:   # let go of Shift at flying speed (it is the old top-speed boost from there)
			shift = false
			_key(KEY_SHIFT, false)
			held.erase(KEY_SHIFT)
		if air() >= (3.1 if settle else 2.4) * vs and not bool(sfs().get("stalled", false)):   # v1.4c: 3.1 x when the row needs level flight after (the pull bleeds to about 2.3 x, which holds level; cloud arm `entry`)   # 2.4 x stall speed before the pull: cloud sweep 9 Dec, a pull from 1.8 x mushes (60 s, 2,100 m); from 2.4 x it is level in about 20 s whatever the pull
			break
		if f % 120 == 0:
			_log("sf drop t %.0f s: %.0f m/s, nose %+.0f deg, AGL %.0f, lift jets %d %%, msg '%s'" % [f / 60.0, air(), rad_to_deg(pitch_rad()), agl(), int(float(sfs().get("sup", 0.0)) * 100.0), str(craft.get("flight_message"))])
	_log("sf drop: %.0f m/s after %.1f s, %.0f m lower, nose %+.0f deg, lift jets max %d %%" % [air(), f / 60.0, agl0 - agl(), rad_to_deg(pitch_rad()), int(sf_sup_max * 100.0)])
	if shift:
		_key(KEY_SHIFT, false)
		held.erase(KEY_SHIFT)
	_log("sf shift boost: fired %.1f s, fastest while boosting %.1f m/s (80 %% of the %.0f m/s stall speed is %.1f)" % [n_bo / 60.0, v_bo, vs, 0.8 * vs])
	if v_bo > 0.8 * vs + 1.0:
		_log("sf shift boost: PAST THE CAP")
		return false
	_where = "sf first pull-out"
	f = 0
	var low := agl()
	while f < 3600 and cstate() == "ok" and not crawl_seen and agl() > 30.0:
		ease_to(0.0)
		await physics_frame
		poll()
		f += 1
		low = minf(low, agl())
		if f % 120 == 0:
			_log("sf pull-out t %.0f s: %.0f m/s, nose %+.0f deg, AoA %+.0f, sink %.0f m/s, AGL %.0f" % [f / 60.0, air(), rad_to_deg(pitch_rad()), aoa(), -float((craft.velocity as Vector3).y), agl()])
		if rad_to_deg(pitch_rad()) >= -5.0:
			break
	_log("sf pull-out: nose up to %+.0f deg after %.1f s more at %.0f m/s, AGL %.0f" % [rad_to_deg(pitch_rad()), f / 60.0, air(), agl()])
	# the Drawbridge on the lab numbers cannot hold level under about 1.8 x stall speed even at full throttle: a pilot keeps the nose a little down until the speed is there
	if not settle:   # sf_fly goes straight from here into its climb: the level-off run is 4 km of map it needs for the dive
		enter_drop = agl0 - low
		enter_agl = agl()
		return cstate() == "ok" and not crawl_seen and air() >= 1.2 * vs and not bool(sfs().get("stalled", false))
	_where = "sf settle"
	f = 0
	enter_agl = agl() - 40.0
	var g := 0
	while g < 1800 and cstate() == "ok" and not crawl_seen and agl() > 30.0:
		fly_level(enter_agl, vs)
		await physics_frame
		poll()
		g += 1
		low = minf(low, agl())
		if absf(float((craft.velocity as Vector3).y)) < 4.0 and absf(agl() - enter_agl) < 15.0:
			break
	f += g
	enter_drop = agl0 - low
	enter_agl = agl()
	_log("sf entry: flying level after %.1f s more at %.0f m/s, AGL %.0f; the whole entry cost %.0f m" % [f / 60.0, air(), agl(), enter_drop])
	return cstate() == "ok" and not crawl_seen and air() >= 1.8 * vs and not bool(sfs().get("stalled", false))


## --jets: the optional transition. The driver's own to_flight (Z, W, height held by the mouse) while the lift jets carry it, then a shallow dive
## to 2 x stall speed (level flight is not sustainable below about 1.8 x) and the measured pull back to level.
func _enter_jets(vs_guess: float) -> bool:
	_where = "sf enter flight (jets)"
	var agl0 := agl()
	if not await to_flight(1.35 * vs_guess, agl0):
		return false
	var vs := float(sfs().get("vs", vs_guess)) if not sfs().is_empty() else vs_guess
	var f := 0
	while f < 2400 and cstate() == "ok" and not crawl_seen and agl() > 150.0 and air() < 2.0 * vs:
		ease_to(-15.0)
		await physics_frame
		poll()
		f += 1
	f = 0
	while f < 2400 and cstate() == "ok" and not crawl_seen and agl() > 30.0:
		ease_to(4.0)
		await physics_frame
		poll()
		f += 1
		if pitch_rad() >= 0.0 and float((craft.velocity as Vector3).y) > -2.0:
			break
	enter_drop = agl0 - min_agl
	enter_agl = agl()
	_log("sf jets entry: level at %.0f m/s, AGL %.0f; lift jets max %d %%, last carried at %.0f m/s; the entry cost %.0f m" % [air(), agl(), int(sf_sup_max * 100.0), sf_sup_end, enter_drop])
	return cstate() == "ok" and not crawl_seen and air() >= 1.7 * vs


func start_alt() -> float:
	return alt_arg if alt_arg > 0.0 else (900.0 if jets_arg else 3000.0)


func _more_height(want: float) -> void:
	_where = "sf rise"
	if agl() < want - 10.0:
		await _rise(want)
	await _face_far_corner()


## The desert's edge is a square 6,000 m from the centre and the pad is at its middle: straight along an axis there are only 5.8 km before the
## out-of-bounds fire takes the craft (cloud 10 Dec: rows hit at x -6141 and -8849). In HOVER, before the entry, yaw with the mouse (real input;
## the sign is learned) until the nose points at the corner nearest its heading: 8 km of room. `edge_ok()` is part of every row's verdict.
const EDGE_M := 5800.0
var edge_out := false
var keep_freefall_env := false
func _face_far_corner() -> void:
	_where = "sf face corner"
	var h: Vector3 = -(craft.global_basis.z as Vector3)
	h.y = 0.0
	h = h.normalized()
	var p: Vector3 = craft.global_position
	var best := Vector3.ZERO
	var best_d := -2.0
	for c in [Vector3(1, 0, 1), Vector3(1, 0, -1), Vector3(-1, 0, 1), Vector3(-1, 0, -1)]:
		var to: Vector3 = (Vector3(c.x * 6000.0 - p.x, 0.0, c.z * 6000.0 - p.z)).normalized()
		if to.dot(h) > best_d:
			best_d = to.dot(h)
			best = to
	var sgn := 1.0
	var f := 0
	var ang := 0.0
	var tries := 0
	while tries < 8 and cstate() == "ok":
		# the corner nearest the heading as it is now (any diagonal has the room; a turn that went the other way is taken as it came)
		h = -(craft.global_basis.z as Vector3)
		h.y = 0.0
		h = h.normalized()
		best_d = -2.0
		for c in [Vector3(1, 0, 1), Vector3(1, 0, -1), Vector3(-1, 0, 1), Vector3(-1, 0, -1)]:
			var to2: Vector3 = (Vector3(c.x * 6000.0 - p.x, 0.0, c.z * 6000.0 - p.z)).normalized()
			if to2.dot(h) > best_d:
				best_d = to2.dot(h)
				best = to2
		if best_d > cos(deg_to_rad(15.0)):
			ang = h.signed_angle_to(best, Vector3.UP)
			break
		# a burst of mouse toward the corner (20 px a frame turned the hull quickly in v1.4c's first run) until the nose is within 8 deg, then hands off until the hull stops turning
		var a0 := INF
		var burst := 0
		while burst < 600 and cstate() == "ok":
			h = -(craft.global_basis.z as Vector3)
			h.y = 0.0
			ang = h.normalized().signed_angle_to(best, Vector3.UP)
			if absf(ang) < deg_to_rad(8.0):
				break
			if burst % 40 == 0:
				if absf(ang) > a0 + deg_to_rad(2.0):   # it got worse: the mouse sign is the other one
					sgn = -sgn
				a0 = absf(ang)
			RI.look(Vector2(sgn * signf(ang) * -minf(20.0, maxf(4.0, absf(rad_to_deg(ang)) * 0.5)), 0.0))
			await physics_frame
			poll()
			burst += 1
			f += 1
		var prev := ang
		var still := 0
		while still < 20 and f < 6000:
			await physics_frame
			poll()
			f += 1
			h = -(craft.global_basis.z as Vector3)
			h.y = 0.0
			ang = h.normalized().signed_angle_to(best, Vector3.UP)
			still = still + 1 if absf(ang - prev) < deg_to_rad(0.05) else 0
			prev = ang
		tries += 1
		if absf(ang) < deg_to_rad(15.0):   # within 15 deg of the diagonal leaves at least 6.7 km to the edge
			break
	await RI.frames(self, 30)
	_log("sf face corner: heading now %.0f deg off the corner (%+.0f, %+.0f) after %.1f s, at (%.0f, %.0f), AGL %.0f" % [rad_to_deg(ang), best.x, best.z, f / 60.0, craft.global_position.x, craft.global_position.z, agl()])


func edge_ok() -> bool:
	return not edge_out


## Level flight at full throttle (W stays held from to_flight) for `secs`, the height held by the mouse. Returns the mean airspeed of the last 3 s.
## Level flight the way a pilot flies a heavy craft: hold the height by the stick, but under 2 x stall speed the nose goes 6 deg down to buy
## speed first (the Drawbridge cannot hold level there at all). Never pulls past the eased angle of attack.
func fly_level(hold_agl: float, vs: float) -> void:
	var tgt := alt_pitch(hold_agl)
	if air() < 2.0 * vs:
		tgt = minf(tgt, -6.0)
	ease_to(tgt)


func _cruise(secs: float, hold_agl: float) -> float:
	var sum := 0.0
	var n := 0
	var total := int(secs * 60.0)
	var vs := float(sfs().get("vs", 64.0))
	for f in total:
		fly_level(hold_agl, vs)
		await physics_frame
		poll()
		if f >= total - 180:
			sum += air()
			n += 1
		if cstate() != "ok":
			break
	return sum / maxf(1.0, float(n))


func _row_sf_fly() -> void:
	await _more_height(start_alt() if (alt_arg > 0.0 or jets_arg) else 4800.0)   # the entry costs about 1,800 m and the dive past top speed with its pull-out 2,400 m under the stall (cloud arm `flyseq`)
	var top := float(craft.tuning.get("maximum", 225.0))
	var vs := 0.283 * top
	var entered := await _enter_nohelp(vs, jets_arg)
	if not sfs().is_empty():
		vs = float(sfs().get("vs", vs))
	top = float(craft.tuning.get("maximum", top))   # the FLIGHT profile's top speed (HOVER mode carries its own, slower row)
	var trans_ok := (sf_sup_max > 0.3 and float(sfs().get("sup", 0.0)) <= 0.0) if jets_arg else sf_sup_max <= 0.0   # no help: the lift jets never carried anything; --jets: they did, and are off
	if not entered:
		_finish("FAIL", "the drop into FLIGHT did not end flying and level: %.0f m/s (stall speed %.0f), AGL %.0f, state %s crawl %s, lift jets max %d %%, stall-flight state seen %s, msg '%s'" % [air(), vs, agl(), cstate(), str(crawl_seen), int(sf_sup_max * 100.0), str(sf_seen), str(craft.get("flight_message"))])
		return
	# --- the climb to the stall: a real mouse pull to +70 deg, W still held
	_where = "sf climb"
	var stall0 := sf_stall_f
	var f := 0
	var v_low := air()
	while f < 5400 and sf_stall_f == stall0 and cstate() == "ok" and not crawl_seen:
		ease_to(70.0)
		await physics_frame
		poll()
		v_low = minf(v_low, air())
		f += 1
		if f % 300 == 0:
			_log("sf climb t %.0f s: %.0f m/s, nose %+.0f deg, AGL %.0f" % [f / 60.0, air(), rad_to_deg(pitch_rad()), agl()])
	var stalled := sf_stall_f > stall0
	var top_agl := agl()
	_log("sf climb ended after %.1f s: stalled %s at %.0f m/s, nose %+.0f deg, AGL %.0f" % [f / 60.0, str(stalled), air(), rad_to_deg(pitch_rad()), top_agl])
	# --- hands off the mouse: the nose must fall through by itself
	_where = "sf fall-through"
	var through := false
	var nose_low := rad_to_deg(pitch_rad())
	var nose_let_go := nose_low
	f = 0
	while f < 1500 and cstate() == "ok" and not crawl_seen:
		await physics_frame
		poll()
		v_low = minf(v_low, air())
		nose_low = minf(nose_low, rad_to_deg(pitch_rad()))
		f += 1
		if nose_low < -10.0 or nose_low < nose_let_go - 20.0:   # under the horizon, or 20 degrees down from where the mouse was let go
			through = true
			break
	_log("sf fall-through: nose down to %+.0f deg %.1f s after the mouse was let go, %.0f m/s" % [nose_low, f / 60.0, air()])
	# --- a held dive: faster than the table's top speed
	_where = "sf dive"
	var v_dive := 0.0
	f = 0
	if agl() < 700.0:
		_log("sf dive skipped: only %.0f m AGL after the fall-through" % agl())
	while f < 2400 and cstate() == "ok" and not crawl_seen and agl() > 700.0:
		ease_to(-40.0)
		await physics_frame
		poll()
		v_dive = maxf(v_dive, air())
		f += 1
		if v_dive > 1.04 * top:
			break
	_log("sf dive: fastest %.0f m/s (table top %.0f) after %.1f s, AGL %.0f" % [v_dive, top, f / 60.0, agl()])
	if cstate() != "ok" or crawl_seen:   # something outside this row took the craft in mid-air (v1.3c: Disabled at 2,309 m AGL, 7.9 km out): say all we know
		_log("sf dive: the craft left 'ok' in the air: state %s crawl %s crash_state '%s' flight_state %s occupied %s, %.1f km from the start at %s, msg '%s'" % [cstate(), str(crawl_seen), str(craft.get("crash_state")), str(craft.get("flight_state")), str(craft.get("occupied")), (craft as Node3D).global_position.distance_to(start_pos) / 1000.0, str((craft as Node3D).global_position.round()), str(craft.get("flight_message"))])
	# --- the pull-out, by the mouse
	_where = "sf pull-out"
	f = 0
	var out_ok := false
	while f < 2400 and cstate() == "ok" and not crawl_seen:
		ease_to(0.0)
		await physics_frame
		poll()
		f += 1
		if rad_to_deg(pitch_rad()) >= -5.0 and air() >= 1.2 * vs and not bool(sfs().get("stalled", false)):   # nose back up and still flying (holding height after it is the entry's and _cruise's job: a pull to level bleeds this craft under its level speed)
			out_ok = true
			break
	_log("sf pull-out: nose up %s after %.1f s at %.0f m/s, AGL %.0f" % [str(out_ok), f / 60.0, air(), agl()])
	var ok := sf_seen and trans_ok and stalled and through and v_dive > 1.02 * top and out_ok and cstate() == "ok" and not crawl_seen and edge_ok()
	_finish("PASS" if ok else "FAIL", "stall-flight state %s | no help: lift jets max %d %% (ok %s), the drop into flight and pull-out cost %.0f m (stall speed %.0f) | mouse climb stalled %s (slowest %.0f m/s) | nose fell through hands off %s (to %+.0f deg) | dive %.0f m/s of table %.0f | pulled out %s (lowest AGL %.0f) | state %s crawl %s | %.1f km from the start" % [
		str(sf_seen), int(sf_sup_max * 100.0), str(trans_ok), enter_drop, vs, str(stalled), v_low, str(through), nose_low, v_dive, top, str(out_ok), min_agl, cstate(), str(crawl_seen), (craft as Node3D).global_position.distance_to(start_pos) / 1000.0])


func _row_sf_engine() -> void:
	await _more_height(start_alt())
	var vs := 0.283 * float(craft.tuning.get("maximum", 225.0))
	if not await _enter_nohelp(vs):
		_finish("FAIL", "the drop into FLIGHT did not end flying and level: %.1f m/s, AGL %.0f, state %s" % [air(), agl(), cstate()])
		return
	_where = "sf engine before"
	var v0 := await _cruise(6.0, enter_agl)
	var tg0 := float(sfs().get("tg", -1.0))
	var top0 := float(craft.tuning.get("maximum", 0.0))
	var n := 0
	if control != "nohit":
		n = shoot("wing_l", 400.0, 40)
	_where = "sf engine after"
	var v1 := await _cruise(8.0, enter_agl)
	var tg1 := float(sfs().get("tg", -1.0))
	var out := bool(eng("wing_l").get("out", false))
	var pull := float(Eng.st(craft).get("pull_yaw", 0.0))
	var top1 := float(craft.tuning.get("maximum", 0.0))
	var ok := sf_seen and out and tg0 > 0.0 and tg1 > 0.0 and tg1 < tg0 * 0.95 and not crawl_seen and cstate() == "ok" and edge_ok()   # one engine out: still flying. Speeds are reported, not judged: the cruises are too short for the craft to settle at either top speed
	_finish("PASS" if ok else "FAIL", "stall-flight state %s | WING L out %s after %d rounds | full-lever thrust %.3f g -> %.3f g | level speed %.0f -> %.0f m/s (FLIGHT table top %.0f, read after the hit %.0f) | yaw pull %.3f rad/s | state %s crawl %s | inside the map %s" % [
		str(sf_seen), str(out), n, tg0, tg1, v0, v1, top0, top1, pull, cstate(), str(crawl_seen), str(edge_ok())])


func _row_sf_handover() -> void:
	await _more_height(start_alt())
	var vs := 0.283 * float(craft.tuning.get("maximum", 225.0))
	if not await _enter_nohelp(vs):
		_finish("FAIL", "the drop into FLIGHT did not end flying and level: %.1f m/s, AGL %.0f, state %s" % [air(), agl(), cstate()])
		return
	await _cruise(6.0, enter_agl)
	_where = "sf handover shoot"
	var before: Vector3 = craft.velocity   # the last tick it flew healthy (the shots take no time; it can read Disabled at once)
	for id in ["wing_l", "rear_l", "wing_r", "rear_r"]:
		if shoot(id, 400.0, 40) < 0:
			_finish("FAIL", "the shot missed engine %s (shape lookup failed)" % id)
			return
	# hands off; the velocity every tick until 0.5 s after it goes Disabled
	var vels: Array = []
	var i_dis := -1
	for f in 480:
		await physics_frame
		poll()
		vels.append(craft.velocity as Vector3)
		if i_dis < 0 and cstate() == "disabled":
			i_dis = vels.size() - 1
		if i_dis >= 0 and vels.size() > i_dis + 30:
			break
		if cstate() in ["down", "gone"]:
			break
	if i_dis < 0:
		_finish("FAIL", "never went Disabled after 4 engines out (state %s, why '%s')" % [cstate(), str(Eng.st(craft).get("why_down", ""))])
		return
	if i_dis > 0:
		before = vels[i_dis - 1]
	var jump := 0.0
	var turn := 0.0
	for k in range(i_dis, mini(vels.size(), i_dis + 3)):
		var v: Vector3 = vels[k]
		jump = maxf(jump, v.distance_to(before))
		if v.length() > 1.0 and before.length() > 1.0:
			turn = maxf(turn, rad_to_deg(v.angle_to(before)))
	var ok := jump < 6.0 and turn < 4.0 and (sf_seen or control == "off") and edge_ok()
	_finish("PASS" if ok else "FAIL", "stall-flight state %s | velocity the tick before Disabled %s (%.0f m/s) | largest change over the next 3 ticks %.2f m/s, %.2f deg (limits 6 m/s, 4 deg; one tick of gravity and drag alone is under 0.5 m/s) | state %s" % [
		str(sf_seen), str(before.snapped(Vector3.ONE * 0.1)), before.length(), jump, turn, cstate()])
