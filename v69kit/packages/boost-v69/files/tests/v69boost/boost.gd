extends "res://tests/v69rolltakeoff/rolltakeoff.gd"
## V69 BOOST gauges (boost_v69, Costa 10 Dec 2026: the Shift boost back in FLIGHT mode, a kind and length per craft). One arm per run; each prints
## [PASS]/[FAIL] lines and exactly one "BOOST-<ARM>[<craft>]: PASS|FAIL <checks>" line. Fiction: a video game. Logic only (no timing).
## It EXTENDS rolltakeoff_v69's gauge for its rig (the game's own controller on a flat slab), so stallflight_v69 (v1.4f+) and rolltakeoff_v69 must be applied.
##   godot --headless --audio-driver Dummy --fixed-fps 60 --path . --script res://tests/v69boost/boost.gd -- --arm=<arm> [--craft=sabre|bombard] [--control=<red>] [--bset=key=value] [--sfset=key=value]
##   unit      the pure rules: push_g, height_share, burn (the Shift rule), the data rows.                                                  red: --control=unitred
##   off       boost_v69 OFF: a takeoff with Shift held runs exactly as long as one without; no bo69 state; tuning untouched.               red: --control=on
##   nokey     ON, Shift never pressed: the takeoff runs exactly as long as with the switch off (nothing is automatic).                    red: --control=autoburn
##   takeoff   ON, Shift held from the start: the run is at least 10 % shorter than without; the wheels stay down under stall speed;
##             the hand-over keeps the velocity; it climbs. Both run lengths are printed.                                                  red: --control=nopush
##   handsoff  ON, W + Shift held 40 s, no stick: the wheels never leave the ground (the boost lifts nothing by itself).                   red: --control=autorotate
##   burn      in flight, Shift held: the push is there, it ends when the bar is empty (the craft's duration_s), held Shift does not
##             relight it, the bar refills in recharge_s once let go, and it lights again.                                                 red: --control=freeburn
##   stall     in flight, boosting, full pull held: the wing still stalls (the boost removes no stall).                                    red: --control=nopull
##   height    the push at 2.5 km is weaker than at 500 m and gone at the top of the craft's height fade (fighters).                      red: --control=noheight
##   trace     no verdict: a takeoff with (--shift=1) or without Shift, printed twice a second.
## --control=on turns boost_v69 on in the `off` arm; autorotate goes to RollV69; the others to BoostV69. --bset= lays a number over the craft's boost row.

const BoostV69 := preload("res://fps/v69/boost/boost.gd")
const MUSTB := {"unit": ["UNIT-PUSH", "UNIT-HEIGHT", "UNIT-BURN", "UNIT-ROWS"], "off": ["OFF-SAME", "OFF-NO-STATE", "OFF-TUNING"], "nokey": ["NOKEY-SAME", "NOKEY-NO-PUSH"],
	"takeoff": ["TAKEOFF-SHORTER", "TAKEOFF-GROUND-UNDER-STALL", "TAKEOFF-HANDOVER", "TAKEOFF-CLIMB", "TAKEOFF-BURNED"], "handsoff": ["HANDSOFF-GROUND", "HANDSOFF-BURNED"],
	"burn": ["BURN-PUSH", "BURN-LENGTH", "BURN-NO-RELIGHT", "BURN-REFILL", "BURN-AGAIN"], "stall": ["STALL-BOOSTING", "STALL-STALLS"], "height": ["HEIGHT-WEAKER", "HEIGHT-GONE"]}
var bsets: Dictionary = {}
var shift_arg := 1.0
var brec: Array = []   # one row per physics frame: the boost state next to the rig's record


func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		var s := String(a)
		if s.begins_with("--bset="):
			var kv := s.trim_prefix("--bset=").split("=")
			if kv.size() == 2:
				bsets[kv[0]] = float(kv[1])
		elif s.begins_with("--shift="):
			shift_arg = float(s.trim_prefix("--shift="))
	super._initialize()


func _done() -> void:
	shift(false)
	for tag in MUSTB.get(arm, []):
		if not ran.has(tag):
			bad.append(tag + "(never ran)")
	var line := "BOOST-%s[%s]: %s" % [arm.to_upper(), craft_name, "PASS" if bad.is_empty() else "FAIL " + ",".join(bad)]
	if not notes.is_empty():
		line += " (" + "; ".join(notes) + ")"
	print(line)
	quit(0 if bad.is_empty() else 1)


func _timeout() -> void:
	print("[FAIL] TIMEOUT sim time limit %.0f s reached (tick %d)" % [rig.limit_ticks / 60.0, rig.ticks])
	bad.append("TIMEOUT")
	print("BOOST-%s[%s]: FAIL %s" % [arm.to_upper(), craft_name, ",".join(bad)])
	quit(2)


func shift(down: bool) -> void:
	if down:
		Input.action_press("boost")
	else:
		Input.action_release("boost")


func boost_on(v: bool) -> void:
	var ov := {"boost_v69": v}
	if control in ["nopush", "autoburn", "freeburn", "noheight"]:
		ov["control"] = control
	for k in bsets:
		ov[k] = bsets[k]
	BoostV69.override = ov


func _run() -> void:
	await _f(2)
	SF.reset()
	RollV69.reset()
	BoostV69.reset()
	SF.override = {"stallflight_v69": true}
	for k in sfsets:
		SF.override[k] = sfsets[k]
	var rov := {"rolltakeoff_v69": true}
	if control == "autorotate":
		rov["control"] = control
	for k in sets:
		rov[k] = sets[k]
	RollV69.override = rov
	boost_on(arm != "off" or control == "on")
	craft_id = String((tuning["row"] as Dictionary).get("id", craft_id))   # the boost rows go by the craft's actor id (the Drawbridge's tuning key is dropship, its id pelican)
	if BoostV69.spec(craft_id).is_empty():
		print("BOOST-%s[%s]: SKIP craft '%s' has no boost row" % [arm.to_upper(), craft_name, craft_id])
		quit(0)
		return
	match arm:
		"unit": arm_unit()
		"off": await arm_boff()
		"nokey": await arm_nokey()
		"takeoff": await arm_takeoff()
		"handsoff": await arm_bhandsoff()
		"burn": await arm_burn()
		"stall": await arm_stall()
		"height": await arm_height()
		"trace": await arm_btrace()
		_:
			print("BOOST-%s[%s]: FAIL (unknown arm)" % [arm.to_upper(), craft_name])
			quit(2)
			return
	_done()


## One takeoff by the rolltakeoff gauge's pilot (W held, pull at PULL_AT x lift-off speed, ease at 8 deg), with or without Shift held from the first tick.
## Adds: burn_ticks (ticks the boost pushed), max_g, wheels (highest wheel while under stall speed), the hand-over rows.
func fly_takeoff(with_shift: bool) -> Dictionary:
	shift(with_shift)
	var res := await takeoff(PULL_AT, 120.0)
	shift(false)
	var c = res.craft
	res.charge = float(c.boost_charge)
	res.has_bo = c.has_meta("bo69")
	res.tuning = (c.tuning as Dictionary).duplicate()
	var worst := 0.0
	var n_under := 0
	var i_h: int = res.i_h
	for r in rig.rec:
		if (i_h >= 0 and int(r.i) >= int(rig.rec[i_h].i)) or not bool(r.roll):
			continue
		if float(r.v) < float(r.vs):
			n_under += 1
			worst = maxf(worst, float(r.h))
	res.wheels = worst
	res.n_under = n_under
	res.rec = rig.rec.duplicate()
	return res


func arm_unit() -> void:
	var p0 := BoostV69.push_g(1.2, 0.0, 400.0, 1.0)
	var p1 := BoostV69.push_g(1.2, 200.0, 400.0, 1.0)
	var p2 := BoostV69.push_g(1.2, 400.0, 400.0, 1.0)
	var p3 := BoostV69.push_g(1.2, 500.0, 400.0, 1.0)
	var p4 := BoostV69.push_g(1.2, 0.0, 400.0, 0.5)
	var want_p1 := 0.9 if control != "unitred" else 1.2
	_check("UNIT-PUSH", is_equal_approx(p0, 1.2) and absf(p1 - want_p1) < 0.001 and p2 == 0.0 and p3 == 0.0 and is_equal_approx(p4, 0.6) and BoostV69.push_g(-1.0, 0.0, 400.0, 1.0) == 0.0,
		"standstill %.3f g, half the boost top %.3f (want %.3f), at it %.3f, past it %.3f, half height share %.3f" % [p0, p1, want_p1, p2, p3, p4])
	var h := [BoostV69.height_share(500.0, 1000.0, 4000.0, 0.0), BoostV69.height_share(2500.0, 1000.0, 4000.0, 0.0), BoostV69.height_share(4000.0, 1000.0, 4000.0, 0.0),
		BoostV69.height_share(9000.0, 1000.0, 4000.0, 0.0), BoostV69.height_share(9000.0, 0.0, 0.0, 0.0), BoostV69.height_share(9000.0, 1000.0, 4000.0, 0.25)]
	_check("UNIT-HEIGHT", h[0] == 1.0 and absf(h[1] - 0.5) < 0.001 and h[2] == 0.0 and h[3] == 0.0 and h[4] == 1.0 and absf(h[5] - 0.25) < 0.001, "shares %s" % str(h))
	# the Shift rule: 4 s of burn from a full bar, then no relight while held, refill in 12 s, ready again past 35 % once let go
	var ch := 1.0
	var rd := true
	var burn_t := 0
	for i in 600:
		var r := BoostV69.burn(true, true, ch, rd, 1.0 / 60.0, 4.0, 12.0)
		ch = r[1]
		rd = r[2]
		if r[0]:
			burn_t += 1
	var held_after: bool = BoostV69.burn(true, true, ch, rd, 1.0 / 60.0, 4.0, 12.0)[0]
	var refill := 0
	ch = 0.0
	rd = false
	var ready_at := -1
	while ch < 1.0 and refill < 2000:
		var r2 := BoostV69.burn(false, true, ch, rd, 1.0 / 60.0, 4.0, 12.0)
		ch = r2[1]
		rd = r2[2]
		refill += 1
		if rd and ready_at < 0:
			ready_at = refill
	_check("UNIT-BURN", absi(burn_t - 240) <= 1 and not held_after and absi(refill - 720) <= 1 and absi(ready_at - 253) <= 2 and not bool(BoostV69.burn(true, false, 1.0, true, 0.016, 4.0, 12.0)[0]),
		"burned %d ticks of 240, relight while held %s, refill %d ticks of 720, ready after %d ticks (35 %% = 252), lever down = no burn" % [burn_t, str(held_after), refill, ready_at])
	var ok := true
	var seen := []
	for id in ["sabre", "longsword", "pelican", "vulture", "banshee"]:
		var sp := BoostV69.spec(id)
		ok = ok and not sp.is_empty() and float(sp.get("duration_s", 0.0)) > 0.0 and float(sp.get("recharge_s", 0.0)) > 0.0 and String(sp.get("label", "")) != ""
		seen.append("%s %s +%.1f g %.1f s / %.0f s" % [id, String(sp.get("label", "?")), float(sp.get("add_g", 0.0)), float(sp.get("duration_s", 0.0)), float(sp.get("recharge_s", 0.0))])
	ok = ok and float(BoostV69.spec("pelican").get("add_g", 1.0)) == 0.0 and BoostV69.spec("rover").is_empty()
	_check("UNIT-ROWS", ok, "; ".join(seen))


func arm_boff() -> void:
	var a := await fly_takeoff(false)
	var b := await fly_takeoff(true)
	var t0: Dictionary = tuning["row"]
	_check("OFF-SAME", int(a.i_h) >= 0 and int(b.i_h) >= 0 and absf(float(a.dist) - float(b.dist)) < 0.5, "run without Shift %.1f m, with Shift held %.1f m" % [float(a.get("dist", -1.0)), float(b.get("dist", -1.0))])
	_check("OFF-NO-STATE", not bool(b.has_bo), "bo69 state on the craft: %s" % str(b.has_bo))
	_check("OFF-TUNING", not (b.tuning as Dictionary).has("_bo69") and float(b.tuning.get("boostDuration", 4.0)) == float(t0.get("boostDuration", 4.0)) and float(b.tuning.get("boostRecharge", 5.0)) == float(t0.get("boostRecharge", 5.0)),
		"boostDuration %.1f (row %.1f), boostRecharge %.1f (row %.1f)" % [float(b.tuning.get("boostDuration", 4.0)), float(t0.get("boostDuration", 4.0)), float(b.tuning.get("boostRecharge", 5.0)), float(t0.get("boostRecharge", 5.0))])


func arm_nokey() -> void:
	boost_on(false)
	var a := await fly_takeoff(false)
	boost_on(true)
	var n0: int = int(BoostV69.stats.roll) + int(BoostV69.stats.flight)
	var b := await fly_takeoff(false)
	var pushed: int = int(BoostV69.stats.roll) + int(BoostV69.stats.flight) - n0
	_check("NOKEY-SAME", int(a.i_h) >= 0 and int(b.i_h) >= 0 and absf(float(a.dist) - float(b.dist)) < 0.5, "run with the switch off %.1f m, on with no Shift %.1f m" % [float(a.get("dist", -1.0)), float(b.get("dist", -1.0))])
	_check("NOKEY-NO-PUSH", pushed == 0, "ticks the boost pushed with no key: %d" % pushed)


func arm_takeoff() -> void:
	var a := await fly_takeoff(false)
	var r0: int = int(BoostV69.stats.roll)
	var b := await fly_takeoff(true)
	var burned: int = int(BoostV69.stats.roll) - r0
	var sp := BoostV69.spec(craft_id)
	var dur := float(bsets.get("duration_s", sp.get("duration_s", 4.0)))
	var da := float(a.get("dist", -1.0))
	var db := float(b.get("dist", -1.0))
	notes.append("takeoff run %.0f m / %.1f s without Shift, %.0f m / %.1f s with Shift held (%.0f %% shorter); lift-off at %.1f and %.1f m/s, stall speed %.1f" % [da, float(a.get("t", -1.0)), db, float(b.get("t", -1.0)),
		100.0 * (1.0 - db / maxf(1.0, da)), float(a.get("v", -1.0)), float(b.get("v", -1.0)), float(b.get("vs", -1.0))])
	_check("TAKEOFF-SHORTER", int(a.i_h) >= 0 and int(b.i_h) >= 0 and db < 0.9 * da, "run %.1f m without Shift, %.1f m with" % [da, db])
	_check("TAKEOFF-GROUND-UNDER-STALL", float(b.wheels) <= 0.02 and int(b.n_under) > 0, "%d ticks under the stall speed with the boost burning: highest wheel %.4f m" % [int(b.n_under), float(b.wheels)])
	var i_h: int = b.i_h
	if i_h < 1 or i_h + 180 >= (b.rec as Array).size():
		_check("TAKEOFF-HANDOVER", false, "no hand-over")
		_check("TAKEOFF-CLIMB", false, "no hand-over")
	else:
		var h0: Dictionary = b.rec[i_h]
		var prev: Dictionary = b.rec[i_h - 1]
		var h1: Dictionary = b.rec[i_h + 1]
		var dv: float = ((h0.sfv as Vector3) - (prev.rtv as Vector3)).length()
		_check("TAKEOFF-HANDOVER", bool(h0.has_sfv) and dv <= 1.5 and float(h0.v) - float(h1.v) <= 2.0, "first flight tick differs %.2f m/s from the last roll tick; next tick %.1f -> %.1f m/s" % [dv, float(h0.v), float(h1.v)])
		var r3: Dictionary = b.rec[i_h + 180]
		var bad_seen := false
		for j in range(i_h, i_h + 181):
			bad_seen = bad_seen or bool(b.rec[j].stalled) or String(b.rec[j].crash) != ""
		_check("TAKEOFF-CLIMB", float(r3.y) - rig.p0.y > 3.0 and not bad_seen, "3 s after hand-over: %.1f m up at %.1f m/s, stall or crash in between %s" % [float(r3.y), float(r3.v), str(bad_seen)])
	_check("TAKEOFF-BURNED", burned > 30 and burned <= int(dur * 60.0) + 2, "the boost pushed %d roll ticks (bar = %.1f s); charge left at the end %.2f" % [burned, dur, float(b.charge)])


func arm_bhandsoff() -> void:
	var c = await park(60.0)
	rig.w = true
	shift(true)
	var r0: int = int(BoostV69.stats.roll)
	await run_ticks(40 * 60)
	shift(false)
	var top_h := 0.0
	var top_v := 0.0
	var flew := false
	for r in rig.rec:
		top_h = maxf(top_h, float(r.h))
		top_v = maxf(top_v, float(r.v))
		flew = flew or String(r.state) == "flight"
	_check("HANDSOFF-GROUND", top_h <= 0.02 and not flew, "40 s of W + Shift, no stick: highest wheel %.4f m, reached flight %s, top speed %.1f m/s (stall %.1f)" % [top_h, str(flew), top_v, float(rig.rec.back().vs)])
	_check("HANDSOFF-BURNED", int(BoostV69.stats.roll) - r0 > 30, "the boost pushed %d ticks" % (int(BoostV69.stats.roll) - r0))


## Level flight at k x stall speed, h metres up, lever full, the stick holding the nose level by hand (the gauge's pilot, not the game).
func cruise(k: float, h: float) -> CharacterBody3D:
	var c = await put_in_flight(0.0)
	rig.hold = true
	if c.get("dropmode_v65") != null:   # a craft with a HOVER mode parks in HOVER: put it in FLIGHT mode (the stall-flight gauge's own way); the rig's parked check was about plane mode
		c.dropmode_v65.set_mode(c, "flight", "gauge")
		c.flight_state = "flight"
		bad.erase("RIG-PARKED")
		if not notes.has("HOVER craft: put in FLIGHT mode by the gauge"):
			notes.append("HOVER craft: put in FLIGHT mode by the gauge")
	elif not bool(c.plane_mode()):
		print("BOOST-%s[%s]: SKIP craft '%s' has no FLIGHT mode in this tree (HOVER only): its boost row waits for one" % [arm.to_upper(), craft_name, craft_id])
		quit(0)
		await _f(600)
	var vs := vs_of(c)
	var spd := k * vs
	c.global_transform = Transform3D(Basis(Vector3.RIGHT, deg_to_rad(3.0)), Vector3(0.0, h, 0.0))
	c.velocity = Vector3(0.0, 0.0, -spd)
	c.plane_speed = spd
	c.throttle = 1.0
	c.boost_charge = 1.0
	c.boost_ready = true
	var f: Dictionary = SF.st(c)
	f.v = c.velocity
	f.pos = c.global_position - (c.velocity as Vector3) / 60.0
	f.frame = Engine.get_physics_frames()
	f.thr = 1.0
	rig.p0 = c.global_position
	rig.lever = 1.0
	rig.rec = []
	rig.hold = false
	return c


## Run n ticks, logging the boost state each tick. hold_level: the pilot's stick keeps the path level (stick from the climb rate; no game help).
func run_log(c, n: int, pull := 0.0) -> Array:
	var out: Array = []
	var n0: int = rig.ticks
	while rig.ticks - n0 < n:
		if pull != 0.0:
			rig.stick = pull
		else:
			var vy: float = (c.velocity as Vector3).y
			rig.stick = clampf(-0.05 * vy - 0.002 * (c.global_position.y - rig.p0.y), -0.5, 0.5)
		await physics_frame
		var b: Dictionary = c.get_meta("bo69", {})
		var sf: Dictionary = c.get_meta("sf69", {})
		out.append({"g": float(b.get("g", 0.0)), "active": bool(c.boost_active), "charge": float(c.boost_charge), "ready": bool(c.boost_ready), "v": (c.velocity as Vector3).length(),
			"stalled": bool(sf.get("stalled", false)), "y": c.global_position.y, "msg": String(c.flight_message), "extra": float(sf.get("extra_g", 0.0))})
	return out


func arm_burn() -> void:
	var sp := BoostV69.spec(craft_id)
	var dur := float(bsets.get("duration_s", sp.get("duration_s", 4.0)))
	var rech := float(bsets.get("recharge_s", sp.get("recharge_s", 5.0)))
	var c = await cruise(1.6, 600.0)
	await run_log(c, 30)
	shift(true)
	var a := await run_log(c, int((dur + 3.0) * 60.0))
	var n_push := 0
	var n_extra := 0
	var last_push := -1
	var max_g := 0.0
	var label_seen := false
	for i in a.size():
		if float(a[i].g) > 0.0:
			n_push += 1
			last_push = i
			max_g = maxf(max_g, float(a[i].g))
		if float(a[i].extra) > 0.0:
			n_extra += 1
		label_seen = label_seen or String(a[i].msg).begins_with(String(sp.get("label", "BOOST")) + " ·")
	var want_push: bool = float(sp.get("add_g", 0.0)) > 0.0
	_check("BURN-PUSH", (n_push > 0 and n_extra > 0 and label_seen) if want_push else n_push == 0, "ticks with a push %d (STALLFLIGHT took it on %d), strongest %.2f g, HUD line seen %s; row add_g %.1f" % [n_push, n_extra, max_g, str(label_seen), float(sp.get("add_g", 0.0))])
	var n_active := 0
	for r in a:
		if bool(r.active):
			n_active += 1
	_check("BURN-LENGTH", absi(n_active - int(round(dur * 60.0))) <= 3, "the boost burned %d ticks = %.2f s (row: %.1f s)" % [n_active, n_active / 60.0, dur])
	var tail_active := false
	for i in range(a.size() - 120, a.size()):
		tail_active = tail_active or bool(a[i].active) or float(a[i].g) > 0.0
	_check("BURN-NO-RELIGHT", not tail_active and not bool(a.back().ready), "Shift still held 1-3 s after the bar emptied: burning %s, ready %s, charge %.2f" % [str(tail_active), str(a.back().ready), float(a.back().charge)])
	shift(false)
	var ch0: float = float(c.boost_charge)
	var b := await run_log(c, int(rech * 60.0 * (1.0 - ch0)) + 6)
	var full_at := -1
	for i in b.size():
		if float(b[i].charge) >= 0.999 and full_at < 0:
			full_at = i
	var want_full := int(rech * 60.0 * (1.0 - ch0))
	_check("BURN-REFILL", full_at >= 0 and absi(full_at - want_full) <= 6, "let go at charge %.2f: full after %d ticks (%.1f s; row: %.0f s from empty, so %d ticks from here)" % [ch0, full_at, full_at / 60.0, rech, want_full])
	shift(true)
	var d := await run_log(c, 30)
	shift(false)
	_check("BURN-AGAIN", bool(d.back().active), "Shift pressed again on a full bar: burning %s" % str(d.back().active))
	notes.append("speed %.0f m/s before the burn, %.0f at its end (level flight at 600 m, lever full)" % [float(a[0].v), float(a[maxi(0, last_push)].v) if last_push >= 0 else float(a[a.size() - 181].v)])


func arm_stall() -> void:
	var c = await cruise(1.6, 1500.0)
	BoostV69.override["duration_s"] = 60.0   # a long bar for this arm: the question is the wing, not the bar
	await run_log(c, 20)
	shift(true)
	var a := await run_log(c, 40 * 60, 0.0 if control == "nopull" else 1.0)
	shift(false)
	var n_boost := 0
	var first_stall := -1
	for i in a.size():
		if bool(a[i].active):
			n_boost += 1
		if bool(a[i].stalled) and first_stall < 0:
			first_stall = i
	_check("STALL-BOOSTING", n_boost > 600, "the boost burned %d of %d ticks" % [n_boost, a.size()])
	_check("STALL-STALLS", first_stall >= 0 and bool(a[first_stall].active), "full pull held with the boost burning: stalled %s%s" % [str(first_stall >= 0), (" after %.1f s at %.0f m/s" % [first_stall / 60.0, float(a[first_stall].v)]) if first_stall >= 0 else ""])


func arm_height() -> void:
	var gs := []
	var keep: String = SF._cid
	SF._cid = craft_id
	var to_m := SF.val("alt_fade_to_m", 0.0)
	var from_m := SF.val("alt_fade_from_m", 0.0)
	SF._cid = keep
	if to_m <= from_m or from_m <= 0.0:
		print("BOOST-HEIGHT[%s]: SKIP this craft has no height fade rows in stallflight.json" % craft_name)
		quit(0)
		return
	BoostV69.override["duration_s"] = 60.0
	for h in [0.5 * from_m, 0.5 * (from_m + to_m), to_m + 200.0]:
		var c = await cruise(1.6, h)
		shift(true)
		var a := await run_log(c, 30)
		shift(false)
		gs.append(float(a[10].g))
		await run_ticks(2)
	_check("HEIGHT-WEAKER", gs[1] > 0.0 and gs[1] < 0.75 * gs[0], "push at %.0f m %.2f g, at %.0f m %.2f g" % [0.5 * from_m, gs[0], 0.5 * (from_m + to_m), gs[1]])
	_check("HEIGHT-GONE", gs[2] <= 0.001 and gs[0] > 0.0, "push at %.0f m (past the fade's top %.0f m) %.3f g" % [to_m + 200.0, to_m, gs[2]])


func arm_btrace() -> void:
	var res := await fly_takeoff(shift_arg > 0.5)
	var i := 0
	for r in res.rec:
		if i % 30 == 0:
			print("t %5.1f  d %7.1f m  v %6.1f  h %.2f  state %s  nose %+.1f  aoa %+.1f  y %.1f" % [float(r.t), float(r.d), float(r.v), float(r.h), String(r.state), float(r.nose), float(r.aoa), float(r.y)])
		i += 1
	print("BOOST-TRACE[%s]: hand-over after %.0f m / %.1f s at %.1f m/s" % [craft_name, float(res.get("dist", -1.0)), float(res.get("t", -1.0)), float(res.get("v", -1.0))])
	quit(0)
