extends SceneTree
## V69 STALLFLIGHT gauges (stallflight_v69, Costa's FLIGHT PHYSICS ruling of 5 Dec 2026). One arm per run; each prints exactly one
## "STALLFLIGHT-<ARM>: PASS|FAIL ..." line. Fiction: a video game. Logic only (no timing): safe on the Linux cloud runner.
##   godot --headless --fixed-fps 60 --path . --script res://tests/v69stallflight/stallflight.gd -- --arm=<arm> [--control=<red>] [--set=key=value] [--craft=drawbridge|sabre|bombard|trebuchet|<tuning id>] [--top=<m/s>]
##   unit        the pure rules: thrust tops out at the table speed, the stall speed, the past-the-stall pull, the transition share.   red: --control=freethrust
##   off         switch OFF: 5 s of level flight is the old model (speed = throttle x top, height held), the module keeps no state.     red: --control=on
##   handsoff    NO ASSISTS: unstalled, hands off, the nose and the bank stay where they were left for 5 s.                            red: --set=weathervane_past_stall_only=0
##   dive        gravity: a 30 degree dive at full throttle ends faster than the table's top speed; level flight does not.            red: --control=nogravity
##   climb       a steep climb bleeds speed, the wing stalls, the nose falls through to 10 degrees below the horizon, speed comes back.             red: --control=noswing
##   nostop      throttle shut, level: it never parks in the air (airspeed stays over 15 m/s), it stalls and loses height.            red: --control=nogravity
##   topspeed    full throttle, shallow: settles within 12 % of the table's top speed and never 5 % past it.                         red: --control=freethrust
##   nohelp      THE DEFAULT (Costa 9 Dec: "No help at all"): into FLIGHT from a standstill nothing carries the craft: it drops, the nose falls,
##               the dive buys flying speed, the pilot pulls out; the height that cost is printed.                                   red: --set=transition_max_s=25
##   boost       Costa 9 Dec (dropships): from a standstill in FLIGHT nothing boosts until the pilot holds Shift; then the boost pushes to 80 % of stall
##               speed and stops there; the craft still stalls and has to dive for the rest; the height the entry costs is printed. reds: --set=boost_to_stall_frac=0, --control=autoboost
##   transition  the optional lift-jet transition (transition_max_s 25, off by default): from a standstill at full throttle the lift jets carry it (under 15 m lost) until flying speed, then are OFF:
##               shut the throttle afterwards and it stalls.                                                                         red: --control=holdup
##   trace       no verdict: one flight (--speed= m/s, --pitch= deg nose up, --bank= deg, --lever= 0..1, --pull= held stick, --ease= deg: the pull is let go above this angle of attack, --secs=), printed twice a second.
## --craft flies another craft's own tuning row (sabre, bombard = longsword, trebuchet = vulture, or any id in the tuning table / the CRAFTW1 rows); every
## speed in the arms scales with that craft's top speed over the Drawbridge's 225. A craft with no fast-flight mode in this tree prints SKIP.
## --top sets the top speed; without it the build's own table is used (a tree whose table is under 150 m/s, the 28 Nov snapshot, is flown at 225 and says so).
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
	var ease := 0.0
	var extra := 0.0   # another package's extra thrust (g): written to the craft's meta every tick, as boost_v69 would
	var tgt_on := false
	var tgt := 0.0
	var shift := false   # the pilot holds the Shift boost key
	var lever := -1.0   # >= 0: the throttle lever is held here (the W/S keys are not pressed in these arms)
	var rec: Array = []
	func _physics_process(dt: float) -> void:
		if craft == null or not is_instance_valid(craft):
			return
		craft.in_space = false
		if lever >= 0.0:
			craft.throttle = lever
		if tgt_on:   # the in-game rows' pilot: steer the nose to tgt (at most 4 deg ahead), no pull past 12 deg of angle of attack
			var now := rad_to_deg(asin(clampf((-craft.global_basis.z).y, -1.0, 1.0)))
			var a := float(craft.get_meta("sf69", {}).get("aoa", 0.0))
			if not ((tgt > now and a > 12.0) or (tgt < now and a < -12.0)):
				craft.request_pitch((deg_to_rad(clampf(tgt, now - 4.0, now + 4.0) - now) - float(craft.pitch_pending)) * 0.5)
		if pull != 0.0 and (ease <= 0.0 or float(craft.get_meta("sf69", {}).get("aoa", 0.0)) < ease):   # ease: the pilot lets go of the pull above this angle of attack (deg)
			craft.request_pitch(pull)
		if extra > 0.0:
			craft.set_meta("sf69_extra_g", extra)
		var cmd: Dictionary = Inputs.command(false)
		if shift:
			cmd["boost"] = true
		craft.tick(dt, cmd)
		var f: Vector3 = -craft.global_basis.z
		var s: Dictionary = craft.get_meta("sf69", {})
		var up: Vector3 = craft.global_basis.y
		rec.append({"y": craft.global_position.y, "nose": rad_to_deg(asin(clampf(f.y, -1.0, 1.0))), "bank": rad_to_deg(atan2(craft.global_basis.x.y, up.y)), "v": (craft.velocity as Vector3).length(),
			"ps": float(craft.plane_speed), "stalled": bool(s.get("stalled", false)), "sup": float(s.get("sup", 0.0)), "aoa": float(s.get("aoa", 0.0)), "has": craft.has_meta("sf69"),
			"bo": bool(s.get("bo", false)), "crawl": String(craft.crash_state), "msg": String(craft.flight_message)})


var arm := ""
var must_arm := ""   # the MUST row this run is judged by (boost on a fixed-wing craft: boost_fixedwing)
var control := ""
var tuning: Dictionary = {}
var game: FakeGame = null
var rig: Rig = null
var bad: Array = []
var ran: Array = []
var notes: Array = []
var lane := 0
var arg := {"speed": 185.0, "pitch": 0.0, "bank": 0.0, "lever": 1.0, "pull": 0.0, "secs": 30.0, "top": 0.0, "h": 3000.0, "ease": 0.0, "at": 0.0}
var craft_id := "dropship"
var kk := 1.0   # this craft's top speed over the Drawbridge's 225: every speed in the arms scales with it
const ALIAS := {"drawbridge": "dropship", "pelican": "dropship", "bombard": "longsword", "trebuchet": "vulture"}
var sets: Dictionary = {}
const MUST := {"unit": ["UNIT-OWNSTALL", "UNIT-ALTFADE", "UNIT-THRUST", "UNIT-STALL", "UNIT-PULL", "UNIT-SUPPORT"], "off": ["OFF-SAME"], "handsoff": ["HANDSOFF-NOSE"], "dive": ["DIVE-GAIN"],
	"climb": ["CLIMB-BLEED", "CLIMB-STALL", "CLIMB-FALLTHROUGH", "CLIMB-RECOVER"], "nostop": ["NOSTOP-MOVING", "NOSTOP-STALL"], "topspeed": ["TOP-REACH", "TOP-CAP"],
	"transition": ["TRANS-CARRY", "TRANS-OFF", "TRANS-STALL"], "nohelp": ["NOHELP-DROP", "NOHELP-FLY"], "flyseq": ["SEQ-STALL", "SEQ-THROUGH", "SEQ-DIVE", "SEQ-OUT"], "extra": ["EXTRA-PUSH", "EXTRA-STOPS"], "entry": ["ENTRY-PULL", "ENTRY-LEVEL", "ENTRY-HOLD"], "boost_fixedwing": ["BOOST-FIXEDWING-NONE"], "skip": ["SKIP-DATA", "SKIP-OLDMODEL", "SKIP-OTHERS-FLY"], "boost": ["BOOST-NEEDS-SHIFT", "BOOST-ON", "BOOST-CAP", "BOOST-STILL-STALLS", "BOOST-FLY"]}


func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		var s := String(a)
		if s.begins_with("--arm="):
			arm = s.trim_prefix("--arm=")
		elif s.begins_with("--control="):
			control = s.trim_prefix("--control=")
		elif s.begins_with("--craft="):
			craft_id = s.trim_prefix("--craft=").to_lower()
			craft_id = String(ALIAS.get(craft_id, craft_id))
		elif s.begins_with("--set="):
			var kv := s.trim_prefix("--set=").split("=")
			if kv.size() == 2:
				sets[kv[0]] = float(kv[1])
		else:
			for k in arg.keys():
				if s.begins_with("--" + String(k) + "="):
					arg[k] = float(s.trim_prefix("--" + String(k) + "="))
	var tun: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://fps/data/tuning.json"))
	if not tun.has(craft_id):   # a package craft: its row is only added with the CRAFTW1 switches on (as the desert game runs them)
		for k in ["REACH_CRAFTW1_V66", "REACH_CRAFTW1_ROSTER_V66"]:
			OS.set_environment(k, "on")
	if ResourceLoader.exists("res://fps/v66/craftw1/loader.gd"):   # the package craft rows (Trebuchet = vulture, ...), added the way the game adds them
		var cw = load("res://fps/v66/craftw1/loader.gd")
		if cw != null and cw.has_method("add_rows"):
			var more = cw.add_rows(tun)
			if more is Dictionary:
				tun = more
	if not tun.has(craft_id):
		print("STALLFLIGHT-%s: SKIP craft '%s' has no tuning row in this tree (rows: %s)" % [arm.to_upper(), craft_id, ", ".join(tun.keys())])
		quit(0)
		return
	tuning["pelican"] = tun[craft_id]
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
	for tag in MUST.get(must_arm if must_arm != "" else arm, []):
		if not ran.has(tag):
			bad.append(tag + "(never ran)")
	var line := "STALLFLIGHT-%s%s: %s" % [arm.to_upper(), ("[" + craft_id + "]") if craft_id != "dropship" else "", "PASS" if bad.is_empty() else "FAIL " + ",".join(bad)]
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
		"nohelp": await arm_nohelp()
		"boost": await arm_boost()
		"entry": await arm_entry()
		"extra": await arm_extra()
		"skip": await arm_skip()
		"flyseq": await arm_flyseq()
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
	c.name = ("Pelican" if craft_id == "dropship" else craft_id.capitalize()) + str(game.get_child_count())
	game.add_child(c)
	var row: Dictionary = (tuning["pelican"] as Dictionary).duplicate()
	if not ResourceLoader.exists(String(row.get("model", "res://fps/assets/models/dropship.glb"))):   # a source tree without the art (the cloud copy): an empty stand-in model
		row["model"] = "res://tests/v69stallflight/stub_model.tscn"
		if not notes.has("stand-in model (no art in this tree)"):
			notes.append("stand-in model (no art in this tree)")
	var cd := String(row.get("collisionData", ""))
	if cd != "" and not FileAccess.file_exists(cd) and not notes.has("no hull collision data in this tree (the controller logs 2 setup errors; open-air arms are unaffected)"):
		notes.append("no hull collision data in this tree (the controller logs 2 setup errors; open-air arms are unaffected)")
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
	var want_top := float(arg.top)
	if want_top <= 0.0 and float(c.tuning.maximum) < 150.0:   # a tree older than the 29 Nov speed table: fly the 29 Nov numbers and say so
		want_top = {"dropship": 225.0, "longsword": 243.0}.get(craft_id, 300.0)
		if not notes.has("old speed table in this tree: flown at the 29 Nov top speed"):
			notes.append("old speed table in this tree: flown at the 29 Nov top speed")
	if want_top > 0.0:
		c.tuning["maximum"] = want_top
		c.tuning["boostMaximum"] = want_top * 1.3
	kk = float(c.tuning.maximum) / 225.0
	speed *= kk
	if not bool(c.plane_mode()):
		print("STALLFLIGHT-%s[%s]: SKIP this craft has no fast-flight (plane) mode in this tree: stall flight does not apply to it" % [arm.to_upper(), craft_id])
		quit(0)
		await _f(10)
	c.throttle = clampf(speed / float(c.tuning.maximum), 0.0, 1.0) if lever < 0.0 else lever
	c.plane_speed = speed
	c.velocity = -c.global_basis.z * speed
	c.set_paused(false)
	game.aircraft.append(c)
	game.possession.seat = c
	rig.rec = []
	rig.pull = 0.0
	rig.ease = 0.0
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
	SF._js_rows = null
	var js_on := false   # MOTH's switch as the game reads it: the data flag, the env wins
	var js_has := false
	if FileAccess.file_exists("res://data/v66/bfflight.json"):
		var jd = JSON.parse_string(FileAccess.get_file_as_string("res://data/v66/bfflight.json"))
		if jd is Dictionary:
			js_on = bool((jd.get("flags", {}) as Dictionary).get("jetstall_craftstall_v68", false))
			js_has = (((jd.get("values", {}) as Dictionary).get("jetstall", {}) as Dictionary).get("stall_mps_by_craft", {}) as Dictionary).has("banshee")
	var je := OS.get_environment("REACH_JETSTALL_CRAFTSTALL_V68").to_lower()
	if je == "on" or je == "off":
		js_on = je == "on"
	var own_b := SF.own_stall_mps("banshee")
	SF.override["stall_mps"] = 50.0
	var own_set := SF.own_stall_mps("dropship")
	SF.override.erase("stall_mps")
	_check("UNIT-OWNSTALL", absf(own_set - 50.0) < 0.001 and absf(SF.own_stall_mps("dropship")) < 0.001 and ((own_b > 1.0) if (js_on and js_has) else own_b == 0.0), "a craft's own stall speed: set here 50 -> %.0f; Drawbridge none -> %.0f; the Moth from MOTH's jetstall row %.0f m/s (row in this tree %s, jetstall_craftstall_v68 on %s)" % [own_set, SF.own_stall_mps("dropship"), own_b, str(js_has), str(js_on)])
	_check("UNIT-ALTFADE", absf(SF.static_at(500.0, 1.6, 1000.0, 4000.0, 0.6) - 1.6) < 0.001 and absf(SF.static_at(1600.0, 1.6, 1000.0, 4000.0, 0.6) - 1.4) < 0.001 and absf(SF.static_at(2200.0, 1.6, 1000.0, 4000.0, 0.6) - 1.2) < 0.001 and absf(SF.static_at(9000.0, 1.6, 1000.0, 4000.0, 0.6) - 0.6) < 0.001 and absf(SF.static_at(9000.0, 1.6, 0.0, 0.0, 0.6) - 1.6) < 0.001, "fighter push 1.6 g to 1 km, 1.4 at 1.6 km, 1.2 at 2.2 km, 0.6 from 4 km; no fade when off")
	_check("UNIT-THRUST", absf(t0 - 0.9) < 0.001 and absf(SF.thrust_g(0.0, 225.0, base, 0.3) - base) < 0.001 and absf(t1 - base) < 0.001 and th < t0 and th > minf(t1, t0) - 0.001 and base > 0.3 and base < 1.0,
		"standstill %.2f g, half speed %.2f g, top speed %.3f g = level drag %.3f g" % [t0, th, t1, base])
	var vs := SF.stall_mps(90.0, lg)
	_check("UNIT-STALL", vs > 40.0 and vs < 90.0 and absf(lg * (vs / 90.0) * (vs / 90.0) - 1.0) < 0.001, "level stall speed %.1f m/s at vref 90 (full lift = the weight)" % vs)
	var ok := SF.aoa_pull(10.0, 18.0, false, true, true) == 0.0 and absf(SF.aoa_pull(25.0, 18.0, false, true, true) - 7.0) < 0.001
	ok = ok and SF.aoa_pull(10.0, 18.0, true, true, true) == 10.0 and SF.aoa_pull(-30.0, 18.0, false, true, false) == -12.0 and SF.aoa_pull(5.0, 18.0, false, false, true) == 5.0
	_check("UNIT-PULL", ok, "under the stall the air leaves the nose alone; past it the excess; swinging the whole angle")
	ok = SF.support_share(-9.8, 1.0) == 1.0 and SF.support_share(0.0, 1.0) == 0.0 and SF.support_share(3.0, 1.0) == 0.0 and absf(SF.support_share(-4.9, 1.0) - 0.5) < 0.001 and SF.support_share(-9.8, 0.0) == 0.0 and SF.support_share(-30.0, 1.0) == 1.0
	_check("UNIT-SUPPORT", ok, "lift jets carry exactly what the wings leave, never more than the weight, never push up, nothing once off")


## v1.4g: a skipped craft keeps the old flight model; the data file skips the Moth (banshee) and nobody else.
func arm_skip() -> void:
	var others := ""
	var none_else := true
	for id in ["dropship", "sabre", "longsword", "vulture"]:
		others += " %s=%s" % [id, str(SF.skips(id))]
		none_else = none_else and not SF.skips(id)
	_check("SKIP-DATA", SF.skips("banshee") and none_else, "data file: banshee (Moth) skipped %s; others:%s" % [str(SF.skips("banshee")), others])
	var c := await spawn(1000.0, 150.0, 0.0)
	SF.override["skip_craft"] = String(c.actor_id)   # the id the module itself reads (the Drawbridge is "pelican" there)
	var t0 := int(SF.stats.ticks)
	await _f(300)
	var r0: Dictionary = rig.rec[0]
	var r1: Dictionary = rig.rec[-1]
	var want := float(c.throttle) * top()
	var same: bool = absf(float(r1.y) - float(r0.y)) < 0.05 and absf(float(r1.ps) - want) < 0.5 and not bool(r1.has) and int(SF.stats.ticks) == t0 and not SF.applies(c)
	_check("SKIP-OLDMODEL", same, "this craft skipped, switch on, 5 s level: height moved %.2f m, speed %.1f (throttle x top = %.1f), module state on the craft %s, module ticks %d, applies %s" % [float(r1.y) - float(r0.y), float(r1.ps), want, str(r1.has), int(SF.stats.ticks) - t0, str(SF.applies(c))])
	SF.override.erase("skip_craft")
	t0 = int(SF.stats.ticks)
	c = await spawn(1000.0, 150.0, 0.0)
	await _f(120)
	_check("SKIP-OTHERS-FLY", int(SF.stats.ticks) - t0 >= 100 and SF.applies(c), "skip lifted, same craft, 2 s: module ticks %d (wants 100 or more), applies %s" % [int(SF.stats.ticks) - t0, str(SF.applies(c))])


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
		"5 s hands off at 82 %% of top speed: nose %+.2f -> %+.2f deg, bank %+.2f -> %+.2f deg, stalled %s, height %+.0f m" % [float(r0.nose), float(r1.nose), float(r0.bank), float(r1.bank), str(stalled), float(r1.y) - float(r0.y)])


func arm_dive() -> void:
	await spawn(6000.0, 185.0, -30.0, 0.0, 1.0)
	await _f(900)
	var vd := float(rig.rec[-1].v)
	var yd := float(rig.rec[0].y) - float(rig.rec[-1].y)
	await spawn(float(arg.h), 185.0, 2.0, 0.0, 1.0)
	await _f(900)
	var vl := float(rig.rec[-1].v)
	_check("DIVE-GAIN", vd > top() * 1.05 and vd > vl + 20.0 * kk and vl < top() * 1.05, "15 s at full throttle from 82 %% of top: 30 deg dive %.0f m/s (%.0f m lower), level %.0f m/s, table top %.0f" % [vd, yd, vl, top()])


func arm_climb() -> void:
	await spawn(float(arg.h), 185.0, 75.0, 0.0, 1.0)
	var t_stall := -1
	var vmin := 1e9
	var nose_min := 90.0
	var t_through := -1
	var v_end := 0.0
	for i in 12000:
		await physics_frame
		var r: Dictionary = rig.rec[-1]
		vmin = minf(vmin, float(r.v))
		if t_stall < 0 and bool(r.stalled):
			t_stall = i
		if t_stall >= 0:
			nose_min = minf(nose_min, float(r.nose))
			if t_through < 0 and float(r.nose) < -10.0:
				t_through = i
		if t_through >= 0 and i > t_through + 900:
			break
	v_end = float(rig.rec[-1].v)
	var vs := float(rig.craft.get_meta("sf69", {}).get("vs", 60.0))
	_check("CLIMB-BLEED", vmin < 0.6 * 185.0 * kk, "75 deg climb at full throttle: speed fell from %.0f to %.0f m/s" % [185.0 * kk, vmin])
	_check("CLIMB-STALL", t_stall > 0, "the wing stalled after %.1f s" % (t_stall / 60.0))
	_check("CLIMB-FALLTHROUGH", t_through > 0, "the nose fell through to 10 deg below the horizon %.1f s after the stall (lowest %.0f deg), no stick" % [(t_through - t_stall) / 60.0, nose_min])
	_check("CLIMB-RECOVER", t_through > 0 and v_end > vs and not bool(rig.rec[-1].stalled), "15 s later: %.0f m/s (stall speed %.0f), flying again %s, height lost from the top %.0f m" % [v_end, vs, str(not bool(rig.rec[-1].stalled)), _peak_y() - float(rig.rec[-1].y)])


func _peak_y() -> float:
	var p := -1e9
	for r in rig.rec:
		p = maxf(p, float(r.y))
	return p


func arm_nostop() -> void:
	await spawn(float(arg.h) + 3000.0, 150.0, 2.0, 0.0, 0.0)
	var after := -1
	for i in 9000:   # until it has stalled and 10 s more (a clean fighter takes far longer to slow down than the Drawbridge), 150 s at most
		await physics_frame
		if after < 0 and bool(rig.rec[-1].stalled):
			after = 600
		elif after > 0:
			after -= 1
			if after == 0:
				break
	var vmin := 1e9
	var stalled := false
	for r in rig.rec:
		vmin = minf(vmin, float(r.v))
		stalled = stalled or bool(r.stalled)
	var lost := float(rig.rec[0].y) - float(rig.rec[-1].y)
	_check("NOSTOP-MOVING", vmin > 15.0, "%.0f s with the throttle shut: lowest airspeed %.0f m/s (it never parks in the air)" % [rig.rec.size() / 60.0, vmin])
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


func arm_boost() -> void:
	await spawn(6000.0, 0.0, 0.0, 0.0, 1.0)
	if rig.craft.get("dropmode_v65") == null and control != "autoboost" or (control == "fixedkick"):
		# a fixed-wing craft (no HOVER mode) has no Shift kick by Costa's ruling: it takes off on its wheels (rolltakeoff_v69). Shift held 4 s: nothing fires.
		must_arm = "boost_fixedwing"
		var n := 0
		rig.shift = true
		for i in 240:
			await physics_frame
			if bool(rig.rec[-1].bo):
				n += 1
		_check("BOOST-FIXEDWING-NONE", n == 0 and rig.craft.get("dropmode_v65") == null, "no HOVER mode on this craft: Shift held 4 s from a standstill, the entry kick fired on %d ticks (fixed-wing craft take off on their wheels)" % n)
		notes.append("fixed-wing: judged by BOOST-FIXEDWING-NONE")
		return
	var n_bo := 0
	var n_free := 0
	var v_bo_max := 0.0
	var v_at_end := -1.0
	var stalled_after := false
	var low := 6000.0
	var t_fly := -1
	var y_fly := 0.0
	var nose_fly := 0.0
	var out := false
	var pulling := false
	var vs := 60.0
	for i in 3600:
		await physics_frame
		var r: Dictionary = rig.rec[-1]
		vs = float(rig.craft.get_meta("sf69", {}).get("vs", vs))
		low = minf(low, float(r.y))
		if i < 60:
			if bool(r.bo):
				n_free += 1
			continue
		rig.shift = float(r.v) < vs   # the pilot holds Shift from 1 s in, and lets go at flying speed
		if bool(r.bo):
			n_bo += 1
			v_bo_max = maxf(v_bo_max, float(r.v))
		elif n_bo > 0 and v_at_end < 0.0:
			v_at_end = float(r.v)
		if v_at_end >= 0.0 and bool(r.stalled):
			stalled_after = true
		if t_fly < 0 and i > 30 and float(r.v) >= 1.2 * vs and not bool(r.stalled):
			t_fly = i
			y_fly = float(r.y)
			nose_fly = float(r.nose)
		if t_fly >= 0 and not pulling and float(r.v) >= (float(arg.at) if float(arg.at) > 0.0 else 2.4) * vs:
			pulling = true
			rig.pull = 0.01
			rig.ease = float(arg.ease) if float(arg.ease) > 0.0 else 10.0
		if pulling and float(r.nose) >= 0.0 and float(r.v) >= vs and not bool(r.stalled):
			out = true
			break
	_check("BOOST-NEEDS-SHIFT", n_free == 0, "first second, Shift not held: the boost fired on %d ticks" % n_free)
	_check("BOOST-ON", n_bo > 10, "with Shift held the boost ran for %.1f s" % (n_bo / 60.0))
	_check("BOOST-CAP", n_bo > 0 and v_bo_max <= 0.8 * vs + 0.5 and v_at_end >= 0.7 * vs, "fastest while boosting %.1f m/s, %.1f m/s when it cut (80 %% of the %.0f m/s stall speed is %.1f)" % [v_bo_max, v_at_end, vs, 0.8 * vs])
	_check("BOOST-STILL-STALLS", stalled_after, "after the boost it is still under flying speed: stalled %s" % str(stalled_after))
	_check("BOOST-FLY", t_fly > 0 and out, "flying speed after %.1f s, %.0f m lower, nose %+.0f deg; level again %.1f s after the start, %.0f m under where it began (measured pull, never past 10 deg of angle of attack)" % [t_fly / 60.0, 6000.0 - y_fly, nose_fly, rig.rec.size() / 60.0, 6000.0 - low])


## The in-game rows' pilot, flown here so its flying is proven before the game boots: Shift at once, hands off to 2.4 x stall speed, nose up to
## level, then 20 s holding that height. (v1.4c: the drop runs to 3.1 x stall speed so the pull ends fast enough to hold level; the old 6 deg
## dive for speed took 4 km of a map that is 5.5 km from pad to edge.)
func arm_entry() -> void:
	await spawn(6000.0, 0.0, 0.0, 0.0, 1.0)
	var vs := 64.0
	var phase := 0
	var low := 6000.0
	var hold_y := 0.0
	var t1 := 0
	var t2 := 0
	var t3 := 0
	var y_hold0 := 0.0
	var v_level := 0.0
	var v_min_hold := 1e9
	var stalled_hold := false
	var p0: Vector3 = rig.craft.global_position
	var run_m := 0.0
	var drop_x := float(arg.at) if float(arg.at) > 0.0 else 3.1
	var drop_nose := float(arg.pitch) if float(arg.pitch) < 0.0 else 0.0   # 0 = hands off through the drop, as the in-game rows fly it (--pitch=-60 tries a pushed drop)
	for i in 7200:
		await physics_frame
		var r: Dictionary = rig.rec[-1]
		var vy: float = float((rig.craft.velocity as Vector3).y)
		vs = float(rig.craft.get_meta("sf69", {}).get("vs", vs))
		low = minf(low, float(r.y))
		rig.shift = float(r.v) < vs
		if phase == 0 and i == 30 and drop_nose < 0.0:   # the pilot pushes the nose down for a steep, short drop
			rig.tgt_on = true
			rig.tgt = drop_nose
		if i % 300 == 0 and arg.secs < 0.0:
			print("TRACE t %3.0f s phase %d: %.0f m/s nose %+.0f aoa %+.0f sink %.0f y %.0f" % [i / 60.0, phase, float(r.v), float(r.nose), float(r.aoa), -vy, float(r.y)])
		if phase == 0 and float(r.v) >= drop_x * vs and not bool(r.stalled):
			phase = 1
			t1 = i
			rig.tgt_on = true
			rig.tgt = 0.0
		elif phase == 1 and float(r.nose) >= -5.0:
			phase = 2
			t2 = i
			hold_y = float(r.y) - 40.0
		if phase >= 2:
			var tgt := clampf((hold_y - float(r.y)) * 0.10 - vy * 0.35, -9.0, 11.0)
			if float(r.v) < 2.0 * vs:
				tgt = minf(tgt, -6.0)
			rig.tgt = tgt
		if phase == 2 and absf(vy) < 4.0 and absf(hold_y - float(r.y)) < 15.0:
			phase = 3
			t3 = i
			y_hold0 = float(r.y)
			v_level = float(r.v)
			var d: Vector3 = rig.craft.global_position - p0
			run_m = Vector2(d.x, d.z).length()
		elif phase == 3:
			v_min_hold = minf(v_min_hold, float(r.v))
			stalled_hold = stalled_hold or bool(r.stalled)
			if i - t3 >= 1200:
				phase = 4
				break
	var r9: Dictionary = rig.rec[-1]
	_check("ENTRY-PULL", phase >= 2, "%.1f x stall speed %.1f s in; nose up to -5 deg %.1f s later" % [drop_x, t1 / 60.0, (t2 - t1) / 60.0])
	_check("ENTRY-LEVEL", phase >= 3 and run_m < 3500.0, "flying level %.1f s after the start at %.0f m/s, %.0f m under where it began, %.1f km over the ground (the map edge is 5.5 km from the pad)" % [t3 / 60.0, v_level, 6000.0 - y_hold0, run_m / 1000.0])
	_check("ENTRY-HOLD", phase == 4 and not stalled_hold and v_min_hold >= 1.8 * vs and absf(float(r9.y) - y_hold0) < 60.0, "20 s more: slowest %.0f m/s, ends at %.0f m/s, height %+.0f m, stalled %s" % [v_min_hold, float(r9.v), float(r9.y) - y_hold0, str(stalled_hold)])


## The in-game row sf_fly's pilot after the entry, flown here: from level flight a pull to +70 until the stall, hands off until the nose has
## fallen 20 deg, a 40 deg dive past the table's top speed (or --h metres of height used, if given under 6000), then the pull-out.
func arm_flyseq() -> void:
	await spawn(9000.0, 160.0 * kk, 0.0, 0.0, 1.0)
	var vs := 64.0
	var phase := 0
	var y_stall := 0.0
	var nose0 := 0.0
	var t := [0, 0, 0, 0]
	var v_dive := 0.0
	var y_dive_end := 0.0
	var low := 9000.0
	var budget := float(arg.h) if float(arg.h) != 3000.0 else 1e9
	rig.tgt_on = true
	rig.tgt = 70.0
	for i in 9000:
		await physics_frame
		var r: Dictionary = rig.rec[-1]
		var vy: float = float((rig.craft.velocity as Vector3).y)
		var s: Dictionary = rig.craft.get_meta("sf69", {})
		vs = float(s.get("vs", vs))
		low = minf(low, float(r.y))
		if arg.secs < 0.0 and (i % 300 == 0 or (phase == 3 and i % 60 == 0)):
			print("TRACE t %3.0f s phase %d: %.0f m/s nose %+.0f aoa %+.0f sink %.0f y %.0f swing %s stalled %s" % [i / 60.0, phase, float(r.v), float(r.nose), float(r.aoa), -vy, float(r.y), str(s.get("swing")), str(r.stalled)])
		if phase == 0 and bool(r.stalled):
			phase = 1
			t[0] = i
			y_stall = float(r.y)
			nose0 = float(r.nose)
			rig.tgt_on = false
		elif phase == 1 and (float(r.nose) < -10.0 or float(r.nose) < nose0 - 20.0):
			phase = 2
			t[1] = i
			rig.tgt_on = true
			rig.tgt = -40.0
		elif phase == 2:
			v_dive = maxf(v_dive, float(r.v))
			if v_dive > 1.04 * top() or y_stall - float(r.y) > budget:
				phase = 3
				t[2] = i
				y_dive_end = float(r.y)
				rig.tgt = 0.0
		elif phase == 3 and float(r.nose) >= -5.0 and not bool(r.stalled) and float(r.v) >= 1.2 * vs:
			phase = 4
			t[3] = i
			break
		if i - t[2] > 2400 and phase == 3:
			break
	var r9: Dictionary = rig.rec[-1]
	_check("SEQ-STALL", phase >= 1, "pull to +70: stalled after %.1f s, %.0f m up" % [t[0] / 60.0, y_stall - 9000.0])
	_check("SEQ-THROUGH", phase >= 2, "hands off: nose 20 deg down after %.1f s" % ((t[1] - t[0]) / 60.0))
	_check("SEQ-DIVE", phase >= 3 and (v_dive > 1.02 * top() or budget < 1e8), "40 deg dive: %.0f m/s (table top %.0f) after %.1f s and %.0f m under the stall" % [v_dive, top(), (t[2] - t[1]) / 60.0, y_stall - y_dive_end])
	_check("SEQ-OUT", phase == 4, "pull-out: nose up to -5 deg %.1f s later at %.0f m/s, %.0f m under the dive's end (%.0f m under the stall)" % [(rig.rec.size() - t[2]) / 60.0, float(r9.v), y_dive_end - low, y_stall - low])


## The extra-thrust input other packages use (craft meta "sf69_extra_g", set every tick): 1 g for 2 s at lever 0 gains speed against the same
## flight without it, and the push ends the tick the writer stops. red: --set=extra_g_max=0
func arm_extra() -> void:
	await spawn(6000.0, 150.0, 0.0, 0.0, 0.0)
	for i in 120:
		await physics_frame
	var v_plain := float(rig.rec[-1].v)
	await spawn(6000.0, 150.0, 0.0, 0.0, 0.0)
	rig.extra = 1.0
	for i in 120:
		await physics_frame
	var v_push := float(rig.rec[-1].v)
	rig.extra = 0.0
	await physics_frame
	await physics_frame
	var left: bool = rig.craft.has_meta("sf69_extra_g")
	var eg := float(rig.craft.get_meta("sf69", {}).get("extra_g", -1.0))
	_check("EXTRA-PUSH", v_push - v_plain > 12.0 and v_push - v_plain < 22.0, "2 s at lever 0 from %.0f m/s: %.1f m/s without, %.1f with 1 g of extra thrust (1 g for 2 s is 19.6 m/s less the added drag)" % [150.0 * kk, v_plain, v_push])
	_check("EXTRA-STOPS", not left and absf(eg) < 0.0001, "the tick after the writer stops: meta left %s, extra %.2f g" % [str(left), eg])


func arm_nohelp() -> void:
	if not sets.has("boost_to_stall_frac"):
		SF.override["boost_to_stall_frac"] = 0.0   # this arm is the bare rule (a craft with no boost)
	await spawn(6000.0, 0.0, 0.0, 0.0, 1.0)
	var sup_max := 0.0
	var low := 6000.0
	var t_fly := -1
	var out := false
	var pulling := false
	for i in 3600:
		await physics_frame
		var r: Dictionary = rig.rec[-1]
		sup_max = maxf(sup_max, float(r.sup))
		low = minf(low, float(r.y))
		var vs := float(rig.craft.get_meta("sf69", {}).get("vs", 60.0))
		if t_fly < 0 and float(r.v) >= 1.2 * vs and not bool(r.stalled):
			t_fly = i
		if t_fly >= 0 and not pulling and float(r.v) >= (float(arg.at) if float(arg.at) > 0.0 else 2.4) * vs:
			pulling = true   # speed in hand (a pull at bare flying speed stalls it again): the pilot pulls out
		if pulling and rig.pull == 0.0:
			rig.pull = float(arg.pull) if float(arg.pull) > 0.0 else 0.01   # a measured pull, let go above 10 degrees of angle of attack: a full pull held through stalls the wing again (a fighter's stick is far quicker than its lift)
			rig.ease = float(arg.ease) if float(arg.ease) > 0.0 else 10.0
		if pulling and float(r.nose) >= 0.0 and float(r.v) >= vs and not bool(r.stalled):
			out = true
			break
	var r1: Dictionary = rig.rec[minf(60, rig.rec.size() - 1)]
	_check("NOHELP-DROP", sup_max <= 0.0 and 6000.0 - float(r1.y) > 3.0, "standstill, full throttle, FLIGHT mode: lift jets carried %d %%, %.1f m lost in the first second" % [int(sup_max * 100.0), 6000.0 - float(r1.y)])
	_check("NOHELP-FLY", t_fly > 0 and out and String(rig.rec[-1].crawl) == "", "flying speed after %.1f s (hands off, the nose fell by itself), nose back to level %.1f s after the start (a measured pull from 2.4 x stall speed, never past 10 deg of angle of attack), %.0f m under where it began" % [t_fly / 60.0, rig.rec.size() / 60.0, 6000.0 - low])


func arm_transition() -> void:
	if not sets.has("transition_max_s"):
		SF.override["transition_max_s"] = 25.0
	await spawn(9000.0, 0.0, 0.0, 0.0, 1.0)
	var t_off := -1
	var low := 9000.0
	for i in 3600:
		await physics_frame
		var r: Dictionary = rig.rec[-1]
		low = minf(low, float(r.y))
		if i > 30 and float(r.sup) <= 0.0:
			t_off = i
			break
	var v_off := float(rig.rec[-1].v)
	var vs := float(rig.craft.get_meta("sf69", {}).get("vs", 60.0))
	_check("TRANS-CARRY", t_off > 0 and  9000.0 - low < 15.0 and String(rig.rec[-1].crawl) == "", "standstill, full throttle: the lift jets carried it for %.1f s, lowest %.1f m under the start" % [t_off / 60.0,  9000.0 - low])
	_check("TRANS-OFF", t_off > 0 and v_off >= vs and t_off < 30 * 60, "they switched off at %.0f m/s (stall speed %.0f)" % [v_off, vs])
	rig.lever = 0.0
	var stalled := false
	var sup_again := false
	var n0 := rig.rec.size()
	for i in 9000:
		await physics_frame
		if bool(rig.rec[-1].stalled) or String(rig.rec[-1].crawl) != "":
			break
	for i in range(n0, rig.rec.size()):
		if String(rig.rec[i].crawl) != "":
			break
		stalled = stalled or bool(rig.rec[i].stalled)
		sup_again = sup_again or float(rig.rec[i].sup) > 0.0
	_check("TRANS-STALL", stalled and not sup_again, "throttle shut afterwards: stalled %s, lift jets came back %s (only HOVER mode is safe)" % [str(stalled), str(sup_again)])


func arm_trace() -> void:
	await spawn(float(arg.h), float(arg.speed), float(arg.pitch), float(arg.bank), float(arg.lever))
	rig.pull = float(arg.pull)
	rig.ease = float(arg.ease)
	await _f(int(float(arg.secs) * 60.0))
	for i in range(0, rig.rec.size(), 30):
		var r: Dictionary = rig.rec[i]
		print("TRACE t %5.1f y %7.0f v %5.1f nose %+6.1f bank %+6.1f aoa %+6.1f %s%s" % [i / 60.0, float(r.y), float(r.v), float(r.nose), float(r.bank), float(r.aoa), "STALL " if bool(r.stalled) else "", ("jets %.0f %%" % (100.0 * float(r.sup))) if float(r.sup) > 0.0 else ""])
