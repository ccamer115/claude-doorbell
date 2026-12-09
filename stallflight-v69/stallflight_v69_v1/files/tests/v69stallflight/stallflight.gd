extends SceneTree
## V69 STALLFLIGHT gauges (stallflight_v69, Costa's FLIGHT PHYSICS ruling of 5 Dec 2026). One arm per run; each prints exactly one
## "STALLFLIGHT-<ARM>: PASS|FAIL ..." line. Fiction: a video game. Logic only (no timing): safe on the Linux cloud runner.
##   godot --headless --fixed-fps 60 --path . --script res://tests/v69stallflight/stallflight.gd -- --arm=<arm> [--control=<red>] [--set=key=value] [--top=225]
##   unit        the pure rules: thrust tops out at the table speed, the stall speed, the past-the-stall pull, the transition share.   red: --control=freethrust
##   off         switch OFF: 5 s of level flight is the old model (speed = throttle x top, height held), the module keeps no state.     red: --control=on
##   handsoff    NO ASSISTS: unstalled, hands off, the nose and the bank stay where they were left for 5 s.                            red: --set=weathervane_past_stall_only=0
##   dive        gravity: a 30 degree dive at full throttle ends faster than the table's top speed; level flight does not.            red: --control=nogravity
##   climb       a steep climb bleeds speed, the wing stalls, the nose falls through below the horizon, speed comes back.             red: --control=noswing
##   nostop      throttle shut, level: it never parks in the air (airspeed stays over 15 m/s), it stalls and loses height.            red: --control=nogravity
##   topspeed    full throttle, shallow: settles within 12 % of the table's top speed and never 5 % past it.                         red: --control=freethrust
##   transition  from a standstill at full throttle the lift jets carry it (under 15 m lost) until flying speed, then are OFF:
##               shut the throttle afterwards and it stalls.                                                                         red: --control=holdup
##   trace       no verdict: one flight (--speed= m/s, --pitch= deg nose up, --bank= deg, --lever= 0..1, --pull= held stick, --secs=), printed twice a second.
## The rig is tests/v66/crash/test_crash.gd's (via tests/v68gscrape): the game's own controller built as demo.gd builds it, ticked with the game's command.
## The stick in these arms is the controller's request_pitch (what the mouse handler calls); a real-input row is owed on the PC.

const Inputs := preload("res://fps/systems/input_router.gd")
const SF := preload("res://fps/v69/stallflight/stallflight.gd")
const FF := preload("res://fps/v68/freefall/freefall.gd")
const CTRL_PATH := "res://fps/actors/dropship/controller.gd"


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
	var pull := 0.0
	var lever := -1.0   # >= 0: the throttle lever is held here (the W/S keys are not pressed in these arms)
	var rec: Array = []
	func _physics_process(dt: float) -> void:
		if craft == null or not is_instance_valid(craft):
			return
		craft.in_space = false
		if lever >= 0.0:
			craft.throttle = lever
		if pull != 0.0:
			craft.request_pitch(pull)
		craft.tick(dt, Inputs.command(false))
		var f: Vector3 = -craft.global_basis.z
		var s: Dictionary = craft.get_meta("sf69", {})
		var up: Vector3 = craft.global_basis.y
		rec.append({"y": craft.global_position.y, "nose": rad_to_deg(asin(clampf(f.y, -1.0, 1.0))), "bank": rad_to_deg(atan2(craft.global_basis.x.y, up.y)), "v": (craft.velocity as Vector3).length(),
			"ps": float(craft.plane_speed), "stalled": bool(s.get("stalled", false)), "sup": float(s.get("sup", 0.0)), "aoa": float(s.get("aoa", 0.0)), "has": craft.has_meta("sf69"),
			"crawl": String(craft.crash_state), "msg": String(craft.flight_message)})


var arm := ""
var control := ""
var tuning: Dictionary = {}
var game: FakeGame = null
var rig: Rig = null
var bad: Array = []
var ran: Array = []
var notes: Array = []
var lane := 0
var arg := {"speed": 185.0, "pitch": 0.0, "bank": 0.0, "lever": 1.0, "pull": 0.0, "secs": 30.0, "top": 225.0, "h": 3000.0}
var sets: Dictionary = {}
const MUST := {"unit": ["UNIT-THRUST", "UNIT-STALL", "UNIT-PULL", "UNIT-SUPPORT"], "off": ["OFF-SAME"], "handsoff": ["HANDSOFF-NOSE"], "dive": ["DIVE-GAIN"],
	"climb": ["CLIMB-BLEED", "CLIMB-STALL", "CLIMB-FALLTHROUGH", "CLIMB-RECOVER"], "nostop": ["NOSTOP-MOVING", "NOSTOP-STALL"], "topspeed": ["TOP-REACH", "TOP-CAP"],
	"transition": ["TRANS-CARRY", "TRANS-OFF", "TRANS-STALL"]}


func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		var s := String(a)
		if s.begins_with("--arm="):
			arm = s.trim_prefix("--arm=")
		elif s.begins_with("--control="):
			control = s.trim_prefix("--control=")
		elif s.begins_with("--set="):
			var kv := s.trim_prefix("--set=").split("=")
			if kv.size() == 2:
				sets[kv[0]] = float(kv[1])
		else:
			for k in arg.keys():
				if s.begins_with("--" + String(k) + "="):
					arg[k] = float(s.trim_prefix("--" + String(k) + "="))
	var tun: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://fps/data/tuning.json"))
	tuning["pelican"] = tun["dropship"]
	Inputs.install()
	game = FakeGame.new()
	game.name = "StallFlightGame"
	root.add_child(game)
	rig = Rig.new()
	game.add_child(rig)
	var floor_body := StaticBody3D.new()
	floor_body.collision_layer = 1
	var cs := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(400000, 2, 400000)
	cs.shape = box
	floor_body.add_child(cs)
	game.add_child(floor_body)
	floor_body.position = Vector3(0, -1, 0)
	create_timer(600.0).timeout.connect(func():   # watchdog: a hung row is marked and the runner moves on
		print("STALLFLIGHT-%s: FAIL (watchdog 600 s)" % arm.to_upper())
		quit(2))
	_run.call_deferred()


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
	var line := "STALLFLIGHT-%s: %s" % [arm.to_upper(), "PASS" if bad.is_empty() else "FAIL " + ",".join(bad)]
	if not notes.is_empty():
		line += " (" + "; ".join(notes) + ")"
	print(line)
	quit(0 if bad.is_empty() else 1)


func _run() -> void:
	await _f(2)
	SF.reset()
	SF.override = sets.duplicate()
	SF.override["stallflight_v69"] = not (arm == "off" and control != "on")
	if control != "" and control != "on":
		SF.override["control"] = control
	match arm:
		"unit": arm_unit()
		"off": await arm_off()
		"handsoff": await arm_handsoff()
		"dive": await arm_dive()
		"climb": await arm_climb()
		"nostop": await arm_nostop()
		"topspeed": await arm_topspeed()
		"transition": await arm_transition()
		"trace": await arm_trace()
		_:
			print("STALLFLIGHT-%s: FAIL (unknown arm)" % arm.to_upper())
			quit(2)
			return
	_done()


## The game's craft, seated, in FLIGHT mode at `speed` along its nose, nose `pitch` degrees above level, banked `bank`, `height` m over the slab.
func spawn(height: float, speed: float, pitch: float, bank := 0.0, lever := -1.0) -> CharacterBody3D:
	if rig.craft != null and is_instance_valid(rig.craft):
		game.aircraft.erase(rig.craft)
		rig.craft.queue_free()
		rig.craft = null
		await _f(2)
	var c: CharacterBody3D = load(CTRL_PATH).new()
	c.name = "Pelican" + str(game.get_child_count())
	game.add_child(c)
	var row: Dictionary = (tuning["pelican"] as Dictionary).duplicate()
	if not ResourceLoader.exists(String(row.get("model", "res://fps/assets/models/dropship.glb"))):   # a source tree without the art (the cloud copy): an empty stand-in model
		row["model"] = "res://tests/v69stallflight/stub_model.tscn"
		if not notes.has("stand-in model (no art in this tree)"):
			notes.append("stand-in model (no art in this tree)")
	c.setup(row)
	if c.dropmode_v65 != null:
		c.dropmode_v65.set_mode(c, "flight", "gauge")
	c.spawn_pose = Transform3D(Basis.IDENTITY, Vector3(-500.0, 0.5, 0))
	var b := Basis.IDENTITY.rotated(Vector3.RIGHT, deg_to_rad(pitch))
	b = b.rotated(-b.z, deg_to_rad(bank))
	lane += 1
	c.global_transform = Transform3D(b, Vector3(900.0 * lane, height, 0))
	c.reset_physics_interpolation()
	c.in_space = false
	c.occupied = true
	c.flight_state = "flight"
	c.landed = false
	c.tuning = (c.tuning as Dictionary).duplicate()
	if float(arg.top) > 0.0:   # the gauge's own top speed (this tree's table may be older than the 29 Nov speeds)
		c.tuning["maximum"] = float(arg.top)
		c.tuning["boostMaximum"] = float(arg.top) * 1.3
	c.throttle = clampf(speed / float(c.tuning.maximum), 0.0, 1.0) if lever < 0.0 else lever
	c.plane_speed = speed
	c.velocity = -c.global_basis.z * speed
	c.set_paused(false)
	game.aircraft.append(c)
	game.possession.seat = c
	rig.rec = []
	rig.pull = 0.0
	rig.lever = c.throttle
	rig.craft = c
	return c


func top() -> float:
	return float(rig.craft.tuning.maximum)


func arm_unit() -> void:
	var lg := FF.val("lift_g", 2.0)
	var dg := FF.val("drag_g", 0.08)
	var ind := FF.val("induced", 3.2)
	var base := SF.level_drag_g(225.0, 90.0, lg, dg, ind)
	var t0 := SF.thrust_g(0.0, 225.0, base, 0.9)
	var t1 := SF.thrust_g(225.0, 225.0, base, 0.9)
	var th := SF.thrust_g(112.5, 225.0, base, 0.9)
	_check("UNIT-THRUST", absf(t0 - 0.9) < 0.001 and absf(SF.thrust_g(0.0, 225.0, base, 0.3) - base) < 0.001 and absf(t1 - base) < 0.001 and th < t0 and th > minf(t1, t0) - 0.001 and base > 0.3 and base < 1.0,
		"standstill %.2f g, half speed %.2f g, top speed %.3f g = level drag %.3f g" % [t0, th, t1, base])
	var vs := SF.stall_mps(90.0, lg)
	_check("UNIT-STALL", vs > 40.0 and vs < 90.0 and absf(lg * (vs / 90.0) * (vs / 90.0) - 1.0) < 0.001, "level stall speed %.1f m/s at vref 90 (full lift = the weight)" % vs)
	var ok := SF.aoa_pull(10.0, 18.0, false, true, true) == 0.0 and absf(SF.aoa_pull(25.0, 18.0, false, true, true) - 7.0) < 0.001
	ok = ok and SF.aoa_pull(10.0, 18.0, true, true, true) == 10.0 and SF.aoa_pull(-30.0, 18.0, false, true, false) == -12.0 and SF.aoa_pull(5.0, 18.0, false, false, true) == 5.0
	_check("UNIT-PULL", ok, "under the stall the air leaves the nose alone; past it the excess; swinging the whole angle")
	ok = SF.support_share(-9.8, 1.0) == 1.0 and SF.support_share(0.0, 1.0) == 0.0 and SF.support_share(3.0, 1.0) == 0.0 and absf(SF.support_share(-4.9, 1.0) - 0.5) < 0.001 and SF.support_share(-9.8, 0.0) == 0.0 and SF.support_share(-30.0, 1.0) == 1.0
	_check("UNIT-SUPPORT", ok, "lift jets carry exactly what the wings leave, never more than the weight, never push up, nothing once off")


func arm_off() -> void:
	var c := await spawn(1000.0, 150.0, 0.0)
	await _f(300)
	var r0: Dictionary = rig.rec[0]
	var r1: Dictionary = rig.rec[-1]
	var want := float(c.throttle) * top()
	var same: bool = absf(float(r1.y) - float(r0.y)) < 0.05 and absf(float(r1.ps) - want) < 0.5 and not bool(r1.has) and int(SF.stats.ticks) == 0
	_check("OFF-SAME", same, "5 s level: height moved %.2f m, speed %.1f (throttle x top = %.1f), module state %s, module ticks %d" % [float(r1.y) - float(r0.y), float(r1.ps), want, str(r1.has), int(SF.stats.ticks)])


func arm_handsoff() -> void:
	await spawn(float(arg.h), 185.0, 3.0, 0.0)
	await _f(300)
	var r0: Dictionary = rig.rec[0]
	var r1: Dictionary = rig.rec[-1]
	var stalled := false
	for r in rig.rec:
		stalled = stalled or bool(r.stalled)
	_check("HANDSOFF-NOSE", not stalled and absf(float(r1.nose) - float(r0.nose)) < 0.3 and absf(float(r1.bank) - float(r0.bank)) < 0.3,
		"5 s hands off at 185 m/s: nose %+.2f -> %+.2f deg, bank %+.2f -> %+.2f deg, stalled %s, height %+.0f m" % [float(r0.nose), float(r1.nose), float(r0.bank), float(r1.bank), str(stalled), float(r1.y) - float(r0.y)])


func arm_dive() -> void:
	await spawn(6000.0, 185.0, -30.0, 0.0, 1.0)
	await _f(900)
	var vd := float(rig.rec[-1].v)
	var yd := float(rig.rec[0].y) - float(rig.rec[-1].y)
	await spawn(float(arg.h), 185.0, 2.0, 0.0, 1.0)
	await _f(900)
	var vl := float(rig.rec[-1].v)
	_check("DIVE-GAIN", vd > top() * 1.05 and vd > vl + 20.0 and vl < top() * 1.05, "15 s at full throttle from 185 m/s: 30 deg dive %.0f m/s (%.0f m lower), level %.0f m/s, table top %.0f" % [vd, yd, vl, top()])


func arm_climb() -> void:
	await spawn(float(arg.h), 185.0, 75.0, 0.0, 1.0)
	var t_stall := -1
	var vmin := 1e9
	var nose_min := 90.0
	var t_through := -1
	var v_end := 0.0
	for i in 4800:
		await physics_frame
		var r: Dictionary = rig.rec[-1]
		vmin = minf(vmin, float(r.v))
		if t_stall < 0 and bool(r.stalled):
			t_stall = i
		if t_stall >= 0:
			nose_min = minf(nose_min, float(r.nose))
			if t_through < 0 and float(r.nose) < -20.0:
				t_through = i
		if t_through >= 0 and i > t_through + 900:
			break
	v_end = float(rig.rec[-1].v)
	var vs := float(rig.craft.get_meta("sf69", {}).get("vs", 60.0))
	_check("CLIMB-BLEED", vmin < 0.6 * 185.0, "75 deg climb at full throttle: speed fell from 185 to %.0f m/s" % vmin)
	_check("CLIMB-STALL", t_stall > 0, "the wing stalled after %.1f s" % (t_stall / 60.0))
	_check("CLIMB-FALLTHROUGH", t_through > 0, "the nose fell through to 20 deg below the horizon %.1f s after the stall (lowest %.0f deg), no stick" % [(t_through - t_stall) / 60.0, nose_min])
	_check("CLIMB-RECOVER", t_through > 0 and v_end > vs and not bool(rig.rec[-1].stalled), "15 s later: %.0f m/s (stall speed %.0f), flying again %s, height lost from the top %.0f m" % [v_end, vs, str(not bool(rig.rec[-1].stalled)), _peak_y() - float(rig.rec[-1].y)])


func _peak_y() -> float:
	var p := -1e9
	for r in rig.rec:
		p = maxf(p, float(r.y))
	return p


func arm_nostop() -> void:
	await spawn(float(arg.h), 150.0, 2.0, 0.0, 0.0)
	await _f(2400)
	var vmin := 1e9
	var stalled := false
	for r in rig.rec:
		vmin = minf(vmin, float(r.v))
		stalled = stalled or bool(r.stalled)
	var lost := float(rig.rec[0].y) - float(rig.rec[-1].y)
	_check("NOSTOP-MOVING", vmin > 15.0, "40 s with the throttle shut: lowest airspeed %.0f m/s (it never parks in the air)" % vmin)
	_check("NOSTOP-STALL", stalled and lost > 100.0, "it stalled %s and came down %.0f m" % [str(stalled), lost])


func arm_topspeed() -> void:
	await spawn(12000.0, 150.0, 1.5, 0.0, 1.0)
	var vmax := 0.0
	for i in 7200:
		await physics_frame
		vmax = maxf(vmax, float(rig.rec[-1].v))
	var v_end := float(rig.rec[-1].v)
	_check("TOP-REACH", v_end > 0.88 * top(), "120 s full throttle, nose 1.5 deg up: %.0f m/s of the table's %.0f (height %+.0f m)" % [v_end, top(), float(rig.rec[-1].y) - 12000.0])
	_check("TOP-CAP", vmax < 1.05 * top(), "fastest %.0f m/s" % vmax)


func arm_transition() -> void:
	await spawn(4000.0, 0.0, 0.0, 0.0, 1.0)
	var t_off := -1
	var low := 4000.0
	for i in 3600:
		await physics_frame
		var r: Dictionary = rig.rec[-1]
		low = minf(low, float(r.y))
		if i > 30 and float(r.sup) <= 0.0:
			t_off = i
			break
	var v_off := float(rig.rec[-1].v)
	var vs := float(rig.craft.get_meta("sf69", {}).get("vs", 60.0))
	_check("TRANS-CARRY", t_off > 0 and  4000.0 - low < 15.0 and String(rig.rec[-1].crawl) == "", "standstill, full throttle: the lift jets carried it for %.1f s, lowest %.1f m under the start" % [t_off / 60.0,  4000.0 - low])
	_check("TRANS-OFF", t_off > 0 and v_off >= vs and t_off < 30 * 60, "they switched off at %.0f m/s (stall speed %.0f)" % [v_off, vs])
	rig.lever = 0.0
	var stalled := false
	var sup_again := false
	var n0 := rig.rec.size()
	await _f(1800)
	for i in range(n0, rig.rec.size()):
		if String(rig.rec[i].crawl) != "":
			break
		stalled = stalled or bool(rig.rec[i].stalled)
		sup_again = sup_again or float(rig.rec[i].sup) > 0.0
	_check("TRANS-STALL", stalled and not sup_again, "throttle shut afterwards: stalled %s, lift jets came back %s (only HOVER mode is safe)" % [str(stalled), str(sup_again)])


func arm_trace() -> void:
	await spawn(float(arg.h), float(arg.speed), float(arg.pitch), float(arg.bank), float(arg.lever))
	rig.pull = float(arg.pull)
	await _f(int(float(arg.secs) * 60.0))
	for i in range(0, rig.rec.size(), 30):
		var r: Dictionary = rig.rec[i]
		print("TRACE t %5.1f y %7.0f v %5.1f nose %+6.1f bank %+6.1f aoa %+6.1f %s%s" % [i / 60.0, float(r.y), float(r.v), float(r.nose), float(r.bank), float(r.aoa), "STALL " if bool(r.stalled) else "", ("jets %.0f %%" % (100.0 * float(r.sup))) if float(r.sup) > 0.0 else ""])
