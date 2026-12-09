extends "res://tests/v68/ri_flight/ri_flight.gd"
## V69 STALLFLIGHT in-game rows (stallflight_v69) on the real-input flight driver. Fiction: a video game.
## This file only ADDS rows to tests/v68/ri_flight/ri_flight.gd (driver v2.4 or later, doorbell f7d8a00 engdmg2-v68/driver_v2_4/): boarding, the
## lift-off (keys released, awaiting_release waited out, then Space), the climb, Z into FLIGHT, the mouse pitch servo and the engine shots are the
## driver's own. Everything the pilot does is a real key or mouse event; the craft is never placed and its state never set (reading it is sensing).
## Needs a windowed run on the desert (not --headless). One final line RIFLIGHT-<ROW>: PASS|FAIL|SKIP ...
##   godot --audio-driver Dummy --path . --script res://tests/v69stallflight/ri_stallflight.gd -- --row=<row> [--control=<red>] [--bat=<PLAY.bat>] [--alt=<m>] [--watchdog=<s>]
##   sf_fly       R4 + R7. Space to 300 m, Z into FLIGHT, W held: the lift jets carry it (TRANSITION) and switch off past flying speed; a real mouse
##                pull to +70 deg until the wing stalls; hands off: the nose falls through below the horizon by itself; a held 40 deg dive passes the
##                table's top speed; a mouse pull-out back to level. No CRAWL, state ok throughout.
##                red: --control=off (REACH_STALLFLIGHT_V69=off: no stall, no fall-through) and --control=noswing (the nose never falls) must FAIL.
##   sf_engine    R5. FLIGHT at full throttle, level; 15 s measured; WING L shot out; 15 s more: full-lever thrust and the speed are lower, the engine
##                reads out, the craft still flies (not disabled by one engine).   red: --control=nohit (no shot) must FAIL.
##   sf_handover  R6. FLIGHT, level, 400 m; all four engines shot out; at the tick the craft goes Disabled its velocity is the same vector it flew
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


func _env() -> void:
	super._env()
	if not row.begins_with("sf_"):
		return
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


func _more_height(want: float) -> void:
	_where = "sf rise"
	if agl() < want - 10.0:
		await _rise(want)


## Level flight at full throttle (W stays held from to_flight) for `secs`, the height held by the mouse. Returns the mean airspeed of the last 3 s.
func _cruise(secs: float, hold_agl: float) -> float:
	var sum := 0.0
	var n := 0
	var total := int(secs * 60.0)
	for f in total:
		servo(alt_pitch(hold_agl))
		await physics_frame
		poll()
		if f >= total - 180:
			sum += air()
			n += 1
		if cstate() != "ok":
			break
	return sum / maxf(1.0, float(n))


func _row_sf_fly() -> void:
	await _more_height(300.0)
	_where = "sf to flight"
	var top := float(craft.tuning.get("maximum", 225.0))
	var vs := 0.283 * top
	if not await to_flight(1.4 * vs, 300.0):
		_finish("FAIL", "FLIGHT not reached: %.1f m/s of %.0f, state %s, lift jets max %d %%, stall-flight state seen %s, msg '%s'" % [air(), 1.4 * vs, cstate(), int(sf_sup_max * 100.0), str(sf_seen), str(craft.get("flight_message"))])
		return
	if not sfs().is_empty():
		vs = float(sfs().get("vs", vs))
	var trans_ok := sf_sup_max > 0.3 and float(sfs().get("sup", 0.0)) <= 0.0
	_log("sf: in flight at %.0f m/s (stall speed %.0f): lift jets carried up to %d %%, last carried at %.0f m/s" % [air(), vs, int(sf_sup_max * 100.0), sf_sup_end])
	# --- the climb to the stall: a real mouse pull to +70 deg, W still held
	_where = "sf climb"
	var stall0 := sf_stall_f
	var f := 0
	var v_low := air()
	while f < 5400 and sf_stall_f == stall0 and cstate() == "ok" and not crawl_seen:
		servo(70.0)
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
	f = 0
	while f < 1500 and cstate() == "ok" and not crawl_seen:
		await physics_frame
		poll()
		v_low = minf(v_low, air())
		nose_low = minf(nose_low, rad_to_deg(pitch_rad()))
		f += 1
		if nose_low < -10.0:
			through = true
			break
	_log("sf fall-through: nose down to %+.0f deg %.1f s after the mouse was let go, %.0f m/s" % [nose_low, f / 60.0, air()])
	# --- a held dive: faster than the table's top speed
	_where = "sf dive"
	var v_dive := 0.0
	f = 0
	while f < 2400 and cstate() == "ok" and not crawl_seen and agl() > 700.0:
		servo(-40.0)
		await physics_frame
		poll()
		v_dive = maxf(v_dive, air())
		f += 1
		if v_dive > 1.04 * top:
			break
	_log("sf dive: fastest %.0f m/s (table top %.0f) after %.1f s, AGL %.0f" % [v_dive, top, f / 60.0, agl()])
	# --- the pull-out, by the mouse
	_where = "sf pull-out"
	f = 0
	var out_ok := false
	while f < 2400 and cstate() == "ok" and not crawl_seen:
		servo(8.0)
		await physics_frame
		poll()
		f += 1
		if float((craft.velocity as Vector3).y) > 0.0 and pitch_rad() > 0.0:
			out_ok = true
			break
	var ok := sf_seen and trans_ok and stalled and through and v_dive > 1.02 * top and out_ok and cstate() == "ok" and not crawl_seen
	_finish("PASS" if ok else "FAIL", "stall-flight state %s | lift jets max %d %% then off %s (last at %.0f m/s, stall speed %.0f) | mouse climb stalled %s (slowest %.0f m/s) | nose fell through hands off %s (to %+.0f deg) | dive %.0f m/s of table %.0f | pulled out %s (lowest AGL %.0f) | state %s crawl %s | %.1f km from the start" % [
		str(sf_seen), int(sf_sup_max * 100.0), str(trans_ok), sf_sup_end, vs, str(stalled), v_low, str(through), nose_low, v_dive, top, str(out_ok), min_agl, cstate(), str(crawl_seen), (craft as Node3D).global_position.distance_to(start_pos) / 1000.0])


func _row_sf_engine() -> void:
	await _more_height(300.0)
	_where = "sf to flight"
	var vs := 0.283 * float(craft.tuning.get("maximum", 225.0))
	if not await to_flight(1.4 * vs, 300.0):
		_finish("FAIL", "FLIGHT not reached: %.1f m/s, state %s" % [air(), cstate()])
		return
	_where = "sf engine before"
	var v0 := await _cruise(15.0, 300.0)
	var tg0 := float(sfs().get("tg", -1.0))
	var top0 := float(craft.tuning.get("maximum", 0.0))
	var n := 0
	if control != "nohit":
		n = shoot("wing_l", 400.0, 40)
	_where = "sf engine after"
	var v1 := await _cruise(15.0, 300.0)
	var tg1 := float(sfs().get("tg", -1.0))
	var out := bool(eng("wing_l").get("out", false))
	var pull := float(Eng.st(craft).get("pull_yaw", 0.0))
	var ok := sf_seen and out and tg0 > 0.0 and tg1 < tg0 * 0.95 and v1 < v0 - 2.0 and cstate() == "ok" and not crawl_seen
	_finish("PASS" if ok else "FAIL", "stall-flight state %s | WING L out %s after %d rounds | full-lever thrust %.3f g -> %.3f g | level speed %.0f -> %.0f m/s (table top was %.0f) | yaw pull %.3f rad/s | state %s crawl %s" % [
		str(sf_seen), str(out), n, tg0, tg1, v0, v1, top0, pull, cstate(), str(crawl_seen)])


func _row_sf_handover() -> void:
	await _more_height(400.0)
	_where = "sf to flight"
	var vs := 0.283 * float(craft.tuning.get("maximum", 225.0))
	if not await to_flight(1.4 * vs, 400.0):
		_finish("FAIL", "FLIGHT not reached: %.1f m/s, state %s" % [air(), cstate()])
		return
	await _cruise(6.0, 400.0)
	_where = "sf handover shoot"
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
	if i_dis < 1:
		_finish("FAIL", "never went Disabled after 4 engines out (state %s, why '%s')" % [cstate(), str(Eng.st(craft).get("why_down", ""))])
		return
	var before: Vector3 = vels[i_dis - 1]
	var jump := 0.0
	var turn := 0.0
	for k in range(i_dis, mini(vels.size(), i_dis + 3)):
		var v: Vector3 = vels[k]
		jump = maxf(jump, v.distance_to(before))
		if v.length() > 1.0 and before.length() > 1.0:
			turn = maxf(turn, rad_to_deg(v.angle_to(before)))
	var ok := jump < 6.0 and turn < 4.0 and (sf_seen or control == "off")
	_finish("PASS" if ok else "FAIL", "stall-flight state %s | velocity the tick before Disabled %s (%.0f m/s) | largest change over the next 3 ticks %.2f m/s, %.2f deg (limits 6 m/s, 4 deg) | state %s" % [
		str(sf_seen), str(before.snapped(Vector3.ONE * 0.1)), before.length(), jump, turn, cstate()])
