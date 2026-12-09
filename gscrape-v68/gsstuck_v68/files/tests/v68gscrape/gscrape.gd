extends SceneTree
## V68 GSCRAPE gauges (gscrape_v68, Costa's ground-scrape ruling of 4 Dec 2026). One arm per run; each prints exactly one "GSCRAPE-<ARM>: PASS|FAIL ..." line.
## Fiction: a video game.
##   godot --headless --fixed-fps 60 --path . --script res://tests/v68gscrape/gscrape.gd -- --arm=<rule|off|bands|recover|handoff|sweep> [--control=<red>]
##   rule     the band table at every edge, the tilt steps, which part hit first, the spin directions, the bounce's height.   red: --control=widen
##   off      switch OFF: a scrape-angle touch does what V67 does (CRAWL) and this module records nothing.                    red: --control=on
##   bands    switch ON, the game's own controller flown into a flat slab at four angles: kiss, scrape, strike, hard, in order; the first three
##            leave the craft flying (no CRAWL), damage rises band to band, the strike bounces.                               red: --control=flat
##   recover  a nose strike: the pilot who pulls up is still flying 8 s later; hands off is reported (not judged).            red: --control=nobounce
##   handoff  a hard hit is given to the crash system: the craft is down with a judged touchdown.                             red: --control=nohandoff
##   sweep    no verdict: prints the band and what followed at 35 %, 65 % and 100 % of the craft's top speed x nine dive angles (the table to tune from).
##   trace    no verdict: one flight (--speed= m/s, --dive= deg, --bank= deg, --pull= -0.5..0.5 held from the touch), printed five times a second. --top= m/s (sweep and trace) flies the craft with that top speed instead of its table's.
## The rig is tests/v66/crash/test_crash.gd's: the game's controller built as demo.gd builds it, over a flat slab, ticked with the game's own command.
## The pull-up in the recover arm calls the controller's request_pitch (what the mouse handler calls), not a real mouse event: a real-input row is still owed.

const Inputs := preload("res://fps/systems/input_router.gd")
const GS := preload("res://fps/v68/gscrape/gscrape.gd")
const AirDmg := preload("res://fps/v66/crash/airdmg.gd")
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


class Rig extends Node3D:
	var craft = null
	var pull := 0.0   # handed to request_pitch every tick, as a held mouse pull is (0.5 = the full pitch rate)
	var rec: Array = []
	func _physics_process(dt: float) -> void:
		if craft == null or not is_instance_valid(craft):
			return
		craft.in_space = false
		if pull != 0.0:
			craft.request_pitch(pull)
		craft.tick(dt, Inputs.command(false))
		var f: Vector3 = -craft.global_basis.z
		rec.append({"y": craft.global_position.y, "nose": rad_to_deg(asin(clampf(f.y, -1.0, 1.0))), "spd": float(craft.plane_speed), "state": AirDmg.state(craft),
			"crawl": String(craft.crash_state), "hp": float(AirDmg.st(craft).hp), "n": GS.log_rows.size()})


var arm := ""
var control := ""
var tuning: Dictionary = {}
var game: FakeGame = null
var rig: Rig = null
var bad: Array = []
var ran: Array = []
var notes: Array = []
var lane := 0
var arg_speed := 60.0
var arg_dive := 9.0
var arg_bank := 0.0
var arg_pull := 0.0
var arg_top := 0.0
const MUST := {"rule": ["RULE-TABLE", "RULE-PART", "RULE-SPIN", "RULE-BOUNCE"], "off": ["OFF-SAME"], "bands": ["BANDS-KISS", "BANDS-SCRAPE", "BANDS-STRIKE", "BANDS-HARD", "BANDS-ORDER"],
	"recover": ["RECOVER-BOUNCE", "RECOVER-PULL"], "handoff": ["HANDOFF-DOWN"], "stuck": ["STUCK-GATE", "STUCK-STRIKE", "STUCK-FREE"]}


func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		var s := String(a)
		if s.begins_with("--arm="):
			arm = s.trim_prefix("--arm=")
		elif s.begins_with("--control="):
			control = s.trim_prefix("--control=")
		elif s.begins_with("--speed="):
			arg_speed = float(s.trim_prefix("--speed="))
		elif s.begins_with("--dive="):
			arg_dive = float(s.trim_prefix("--dive="))
		elif s.begins_with("--bank="):
			arg_bank = float(s.trim_prefix("--bank="))
		elif s.begins_with("--top="):
			arg_top = float(s.trim_prefix("--top="))
		elif s.begins_with("--pull="):
			arg_pull = float(s.trim_prefix("--pull="))
	var tun: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://fps/data/tuning.json"))
	tuning["pelican"] = tun["dropship"]
	Inputs.install()
	game = FakeGame.new()
	game.name = "GScrapeGame"
	root.add_child(game)
	rig = Rig.new()
	game.add_child(rig)
	var floor_body := StaticBody3D.new()
	floor_body.collision_layer = 1
	var cs := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(40000, 2, 40000)
	cs.shape = box
	floor_body.add_child(cs)
	game.add_child(floor_body)
	floor_body.position = Vector3(0, -1, 0)
	create_timer(600.0).timeout.connect(func():   # watchdog: a hung row is marked and the runner moves on
		print("GSCRAPE-%s: FAIL (watchdog 600 s)" % arm.to_upper())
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
	var line := "GSCRAPE-%s: %s" % [arm.to_upper(), "PASS" if bad.is_empty() else "FAIL " + ",".join(bad)]
	if not notes.is_empty():
		line += " (" + "; ".join(notes) + ")"
	print(line)
	quit(0 if bad.is_empty() else 1)


func _run() -> void:
	await _f(2)
	GS.reset()
	GS.override["gscrape_v68"] = true
	GS.override["gsstuck_v68"] = true   # V68 GSSTUCK: on in every arm; only the stuck arm can tell (the red is --control=stuckcrawl)
	match arm:
		"rule": arm_rule()
		"off": await arm_off()
		"bands": await arm_bands()
		"recover": await arm_recover()
		"handoff": await arm_handoff()
		"stuck": await arm_stuck()
		"sweep": await arm_sweep()
		"trace": await arm_trace()
		_:
			print("GSCRAPE-%s: FAIL (unknown arm)" % arm.to_upper())
			quit(2)
			return
	_done()


## The game's craft, seated, in fast flight at `speed`, nose `dive` degrees below level, `height` m over the slab.
func spawn(height: float, speed: float, dive: float, bank := 0.0) -> CharacterBody3D:
	if rig.craft != null and is_instance_valid(rig.craft):
		game.aircraft.erase(rig.craft)
		rig.craft.queue_free()
		rig.craft = null
		await _f(2)
	var c: CharacterBody3D = load(CTRL_PATH).new()
	c.name = "Pelican" + str(game.get_child_count())
	game.add_child(c)
	var row: Dictionary = tuning["pelican"]
	if not ResourceLoader.exists(String(row.get("model", "res://fps/assets/models/dropship.glb"))):   # a source tree without the art (the cloud copy): an empty stand-in model; the hull's collision boxes are the game's own either way
		row = row.duplicate()
		row["model"] = "res://tests/v68gscrape/stub_model.tscn"
		if not notes.has("stand-in model (no art in this tree)"):
			notes.append("stand-in model (no art in this tree)")
	c.setup(row)
	if c.dropmode_v65 != null:
		c.dropmode_v65.set_mode(c, "flight", "gauge")   # FLIGHT mode: tick_plane (a dropship starts in HOVER)
	c.spawn_pose = Transform3D(Basis.IDENTITY, Vector3(-500.0, 0.5, 0))
	var b := Basis.IDENTITY.rotated(Vector3.RIGHT, -deg_to_rad(dive)).rotated(Vector3.FORWARD.rotated(Vector3.RIGHT, -deg_to_rad(dive)), deg_to_rad(bank))
	lane += 1   # each flight in its own 600 m lane: an earlier flight's wreck is never in the way
	c.global_transform = Transform3D(b, Vector3(600.0 * lane, height, 0))
	c.reset_physics_interpolation()
	c.in_space = false
	c.occupied = true
	c.flight_state = "flight"
	c.landed = false
	if arg_top > 0.0:   # sweep / trace only: the gauge's own top speed (a build whose table is slower than the speeds being asked about)
		c.tuning = (c.tuning as Dictionary).duplicate()
		c.tuning["maximum"] = arg_top
	c.throttle = clampf(speed / float(c.tuning.maximum), 0.0, 1.0)
	c.plane_speed = speed
	c.velocity = -c.global_basis.z * speed
	c.set_paused(false)
	game.aircraft.append(c)
	game.possession.seat = c
	GS.log_rows.clear()
	rig.rec = []
	rig.pull = 0.0
	rig.craft = c
	return c


## Fly until this module records a band (or `max_s` passes), then `after_s` more. {row (the first band entry or {}), i0 (the record index of the touch)}
func fly(max_s: float, after_s: float) -> Dictionary:
	var i0 := -1
	var row := {}
	var left := int(max_s * 60.0)
	while left > 0:
		await physics_frame
		left -= 1
		if i0 < 0 and not GS.log_rows.is_empty():
			i0 = rig.rec.size() - 1
			row = GS.log_rows[0]
			left = int(after_s * 60.0)
		elif i0 < 0 and not rig.rec.is_empty() and String(rig.rec[-1].crawl) != "":
			i0 = rig.rec.size() - 1
			left = int(after_s * 60.0)
	return {"row": row, "i0": i0}


## Height so a dive at `dive` degrees meets the slab in about 0.7 s (the hull's lowest point is found by the first contact, not assumed).
func start_h(speed: float, dive: float) -> float:
	return 4.0 + speed * sin(deg_to_rad(dive)) * 0.7


func hull_lost(c, i0: int) -> float:
	var mx := float(AirDmg.st(c).max)
	var before := float(rig.rec[maxi(0, i0 - 1)].hp) if i0 > 0 else mx
	return (before - float(AirDmg.st(c).hp)) / mx


# ------------------------------------------------------------------------------------------------ rule

func arm_rule() -> void:
	if control == "widen":
		GS.override["kiss_max"] = 30.0
	var cases := [[3.9, 50.0, 0.0, "kiss"], [4.1, 50.0, 0.0, "scrape"], [9.9, 50.0, 0.0, "scrape"], [10.1, 50.0, 0.0, "strike"], [19.9, 50.0, 0.0, "strike"], [20.1, 50.0, 0.0, "hard"],
		[2.0, 150.0, 0.0, "kiss"], [3.0, 150.0, 0.0, "scrape"], [8.0, 225.0, 0.0, "strike"], [1.0, 50.0, 25.0, "scrape"], [5.0, 50.0, 40.0, "strike"], [1.0, 50.0, 40.0, "strike"], [1.0, 50.0, 80.0, "hard"]]
	var wrong: Array = []
	for cse in cases:
		var got: String = GS.NAMES[GS.band(float(cse[0]), float(cse[1]), float(cse[2]))]
		if got != String(cse[3]):
			wrong.append("sink %s slide %s tilt %s -> %s (want %s)" % [cse[0], cse[1], cse[2], got, cse[3]])
	_check("RULE-TABLE", wrong.is_empty(), "%d edges" % cases.size() if wrong.is_empty() else "; ".join(wrong))
	var up := Vector3.UP
	var left_low := Basis.IDENTITY.rotated(Vector3.BACK, deg_to_rad(40.0))
	var right_low := Basis.IDENTITY.rotated(Vector3.BACK, -deg_to_rad(40.0))
	var nose_in := Basis.IDENTITY.rotated(Vector3.RIGHT, -deg_to_rad(15.0))
	var p := [String(GS.flavour(left_low, up).part), String(GS.flavour(right_low, up).part), String(GS.flavour(nose_in, up).part), String(GS.flavour(Basis.IDENTITY, up).part)]
	_check("RULE-PART", p == ["wing_l", "wing_r", "nose", "flat"], "left wing low, right wing low, nose in, level -> %s" % str(p))
	# the spins: a cartwheel rolls and yaws further toward the low wing, a nose flip takes the nose down
	var n3 := Node3D.new()
	root.add_child(n3)
	var ok_spin := true
	var why := ""
	for side in [1.0, -1.0]:
		n3.global_transform = Transform3D(left_low if side > 0.0 else right_low, Vector3.ZERO)
		var sp: Vector3 = GS.spin_for("wing_l" if side > 0.0 else "wing_r", 40.0 * side)
		var wing0: float = (n3.global_basis.x * -side).y   # the low wing's tip direction
		var nose0: Vector3 = -n3.global_basis.z
		n3.rotate_object_local(Vector3.UP, sp.y * 0.2)
		n3.rotate_object_local(Vector3.BACK, sp.z * 0.2)
		var wing1: float = (n3.global_basis.x * -side).y
		var turned: float = nose0.cross(-n3.global_basis.z).y   # + = the nose swung to the left (seen from above)
		if not (wing1 < wing0 and turned * side > 0.0):
			ok_spin = false
			why += " side %s: low wing %.2f -> %.2f, yaw %.3f" % [side, wing0, wing1, turned]
	n3.global_transform = Transform3D.IDENTITY
	var spn: Vector3 = GS.spin_for("nose", 0.0)
	n3.rotate_object_local(Vector3.RIGHT, spn.x * 0.2)
	if (-n3.global_basis.z).y >= 0.0:
		ok_spin = false
		why += " nose flip did not take the nose down"
	n3.queue_free()
	_check("RULE-SPIN", ok_spin, "cartwheel toward the low wing both sides, nose flip nose down" if ok_spin else why)
	# the bounce: 8 m/s up at 60 m/s with the nose level: the apex by the numbers, then the path comes back onto the nose and the momentum ends
	var s := {"trav": Vector3(0, 8.0, -60.0), "t": 0.0, "free_s": GS.val("tumble_s", 2.0), "g": GS.val("g_share", 0.6), "fly": true}
	var y := 0.0
	var apex := 0.0
	var steps := 0
	while bool(s.fly) and steps < 600:
		var v: Vector3 = GS.step_travel(s, Vector3.FORWARD, 1.0 / 60.0)
		y += v.y / 60.0
		apex = maxf(apex, y)
		steps += 1
	var want := 64.0 / (2.0 * 9.8 * GS.val("g_share", 0.6))
	_check("RULE-BOUNCE", absf(apex - want) < 0.4 and not bool(s.fly) and steps < 300, "apex %.2f m (want %.2f), back on the nose after %.2f s" % [apex, want, steps / 60.0])


# ------------------------------------------------------------------------------------------------ off

func arm_off() -> void:
	GS.override["gscrape_v68"] = control == "on"
	var c := await spawn(start_h(60.0, 5.0), 60.0, 5.0)
	var r := await fly(6.0, 0.5)
	_check("OFF-SAME", String(c.crash_state) == "crawl" and GS.log_rows.is_empty() and not c.has_meta("gs68"),
		"switch off, 5 deg touch at 60 m/s: crash_state '%s' (want 'crawl', the V67 rule), %d band rows (want 0), module state on the craft: %s" % [c.crash_state, GS.log_rows.size(), c.has_meta("gs68")])


# ------------------------------------------------------------------------------------------------ bands

func arm_bands() -> void:
	if control == "flat":
		GS.override["control"] = "flat"
	var lost := {}
	for cse in [["kiss", 1.5], ["scrape", 5.0], ["strike", 12.0]]:
		var nm := String(cse[0])
		var c := await spawn(start_h(60.0, float(cse[1])), 60.0, float(cse[1]))
		var r := await fly(8.0, 0.3)
		var row: Dictionary = r.row
		lost[nm] = hull_lost(c, int(r.i0))
		var y0: float = float(rig.rec[int(r.i0)].y) if int(r.i0) >= 0 else 0.0
		var apex := y0
		if nm == "strike":
			await _f(60)
			for i in range(int(r.i0), rig.rec.size()):
				apex = maxf(apex, float(rig.rec[i].y))
		var ok: bool = String(row.get("band", "")) == nm and AirDmg.state(c) == "ok" and String(c.crash_state) == "" and float(lost[nm]) > 0.0
		if nm == "strike":
			ok = ok and apex - y0 >= 2.0
		_check("BANDS-" + nm.to_upper(), ok, "%.1f deg at 60 m/s -> band '%s' (sink %s, slide %s, part %s), state %s, crawl '%s', hull lost %.1f %%%s" % [cse[1], row.get("band", "none"),
			row.get("sink", "-"), row.get("slide", "-"), row.get("part", "-"), AirDmg.state(c), c.crash_state, 100.0 * float(lost[nm]), (", bounce %.1f m" % (apex - y0)) if nm == "strike" else ""])
	var h := await spawn(start_h(60.0, 25.0), 60.0, 25.0)
	var rh := await fly(8.0, 0.2)
	_check("BANDS-HARD", String((rh.row as Dictionary).get("band", "")) == "hard" and AirDmg.state(h) != "ok", "25 deg at 60 m/s -> band '%s', state %s" % [(rh.row as Dictionary).get("band", "none"), AirDmg.state(h)])
	_check("BANDS-ORDER", float(lost.get("kiss", 0.0)) < float(lost.get("scrape", 0.0)) and float(lost.get("scrape", 0.0)) < float(lost.get("strike", 0.0)),
		"hull lost at the touch: kiss %.1f %% < scrape %.1f %% < strike %.1f %%" % [100.0 * float(lost.get("kiss", 0.0)), 100.0 * float(lost.get("scrape", 0.0)), 100.0 * float(lost.get("strike", 0.0))])


# ------------------------------------------------------------------------------------------------ recover

func arm_recover() -> void:
	if control == "nobounce":
		GS.override["control"] = "nobounce"
	# which sign of request_pitch is nose up: asked of the controller itself, in clear air
	var t := await spawn(500.0, 60.0, 0.0)
	rig.pull = 0.3
	await _f(60)
	var up_sign := 1.0 if float(rig.rec[-1].nose) > 0.5 else -1.0
	notes.append("nose after 1 s of full pull from level: %.1f deg; pitchRate %s rollRate %s angAcc %s max %s" % [rig.rec[-1].nose, t.tuning.get("pitchRate"), t.tuning.get("rollRate"), t.tuning.get("angularAcceleration"), t.tuning.maximum])
	# hands off
	var a := await spawn(start_h(60.0, 13.0), 60.0, 13.0)
	var ra := await fly(8.0, 8.0)
	var rows_a: Array = []
	for row in GS.log_rows:
		rows_a.append(String(row.band))
	notes.append("hands off after a nose strike: bands %s, state at 8 s %s" % [str(rows_a), AirDmg.state(a)])
	# the pilot pulls from the touch
	var b := await spawn(start_h(60.0, 13.0), 60.0, 13.0)
	var rb := await fly(8.0, 0.0)
	var i0 := int(rb.i0)
	var y0: float = float(rig.rec[i0].y) if i0 >= 0 else 0.0
	rig.pull = up_sign * 0.5
	await _f(90)
	var apex := y0
	for i in range(maxi(0, i0), rig.rec.size()):
		apex = maxf(apex, float(rig.rec[i].y))
	_check("RECOVER-BOUNCE", String((rb.row as Dictionary).get("band", "")) == "strike" and apex - y0 >= 2.0, "13 deg at 60 m/s -> '%s' (%s first), thrown %.1f m up in 1.5 s" % [(rb.row as Dictionary).get("band", "none"), (rb.row as Dictionary).get("part", "-"), apex - y0])
	await _f(390)
	for i in (range(maxi(0, i0 - 6), rig.rec.size(), 12) if OS.get_environment("REACH_GSCRAPE_TRACE") == "on" else []):
		print("TRACE t %.2f y %.1f nose %.1f spd %.1f n %d %s" % [(i - i0) / 60.0, rig.rec[i].y, rig.rec[i].nose, rig.rec[i].spd, rig.rec[i].n, rig.rec[i].crawl])
	var rows_b: Array = []
	for row in GS.log_rows:
		rows_b.append(String(row.band))
	var last: Dictionary = rig.rec[-1]
	_check("RECOVER-PULL", AirDmg.state(b) == "ok" and String(b.crash_state) == "" and float(last.y) > y0 + 5.0 and float(last.nose) > 0.0,
		"pulling up from the touch: bands %s, at 8 s state %s, %.0f m above the touch, nose %.0f deg, %.0f m/s, hull %.0f %%" % [str(rows_b), AirDmg.state(b), float(last.y) - y0, float(last.nose), float(last.spd), 100.0 * float(AirDmg.st(b).hp) / float(AirDmg.st(b).max)])


# ------------------------------------------------------------------------------------------------ handoff

func arm_handoff() -> void:
	if control == "nohandoff":
		GS.override["control"] = "nohandoff"
	var c := await spawn(start_h(60.0, 25.0), 60.0, 25.0)
	var r := await fly(8.0, 0.5)
	var touch: Dictionary = AirDmg.st(c).get("touch", {})
	_check("HANDOFF-DOWN", String((r.row as Dictionary).get("band", "")) == "hard" and AirDmg.state(c) in ["down", "gone"] and not touch.is_empty(),
		"25 deg at 60 m/s -> band '%s', state %s, crash system's touchdown: %s (sink %s, worst %s)" % [(r.row as Dictionary).get("band", "none"), AirDmg.state(c), touch.get("outcome", "none"), touch.get("sink", "-"), touch.get("worst", "-")])


# ------------------------------------------------------------------------------------------------ sweep

func arm_sweep() -> void:
	print("SWEEP speed_mps dive_deg | first band (sink, slide, part) | bands in 6 s hands off | state at 6 s | hull %")
	var probe := await spawn(500.0, 30.0, 0.0)
	var top := float(probe.tuning.maximum)   # the craft's own FLIGHT top speed in this build
	for spd in [roundf(0.35 * top), roundf(0.65 * top), top]:
		for dive in [1.0, 2.0, 4.0, 6.0, 9.0, 12.0, 16.0, 20.0, 30.0]:
			var c := await spawn(start_h(spd, dive), spd, dive)
			var r := await fly(8.0, 6.0)
			var rows: Array = []
			for row in GS.log_rows:
				rows.append(String(row.band))
			var row0: Dictionary = r.row
			print("SWEEP %3.0f %4.1f | %s (%s, %s, %s) | %s | %s | %.0f" % [spd, dive, row0.get("band", "none"), row0.get("sink", "-"), row0.get("slide", "-"), row0.get("part", "-"), str(rows), AirDmg.state(c),
				100.0 * float(AirDmg.st(c).hp) / float(AirDmg.st(c).max)])


# ------------------------------------------------------------------------------------------------ trace

func arm_trace() -> void:
	var c := await spawn(start_h(arg_speed, arg_dive), arg_speed, arg_dive, arg_bank)
	var r := await fly(8.0, 0.0)
	rig.pull = arg_pull
	await _f(480)
	var i0 := int(r.i0)
	for i in range(maxi(0, i0 - 6), rig.rec.size(), 12):
		print("TRACE t %.2f y %.1f nose %.1f spd %.1f hull %.0f %% state %s %s bands %d" % [(i - i0) / 60.0, rig.rec[i].y, rig.rec[i].nose, rig.rec[i].spd, 100.0 * float(rig.rec[i].hp) / float(AirDmg.st(c).max), rig.rec[i].state, rig.rec[i].crawl, rig.rec[i].n])
	for row in GS.log_rows:
		print("BAND ", row)



# ------------------------------------------------------------------------------------------------ stuck (V68 GSSTUCK)

## The cloud real-input run (9 Dec): kiss sink 2.4 slide 90, then "STUCK · CRAWL" at 77.8 m/s: the belly on the sand blocked the pull-up's pitch
## (rotation_blocked) and the V58 stuck rule (controller.gd v58_crash_tick) crawled it. The stand-in box hull does not jam its pitch on the slab, so this
## arm drives the controller's own v58_crash_tick: after a real kiss the craft is held (no tick), the module's touch is kept as a sliding KISS, and
## rotation_blocked is set each frame for 1 s, as the jammed pull-up sets it.
## STUCK-GATE: no crawl while the kiss slides. STUCK-FREE: the same with the touch gone (no gscrape hold) still crawls (the V58 rule kept elsewhere).
## Red --control=stuckcrawl: the old rule, STUCK-GATE fails.
func arm_stuck() -> void:
	if control == "stuckcrawl":
		GS.override["control"] = "stuckcrawl"
	var c := await spawn(start_h(60.0, 1.5), 60.0, 1.5)
	var r := await fly(8.0, 0.0)
	var row: Dictionary = r.row
	rig.craft = null   # hold it: only v58_crash_tick runs below
	var s: Dictionary = GS.st(c)
	var crawl_a := ""
	for i in 60:
		s.touch = true
		s.band = GS.KISS
		s.slide_now = 60.0
		c.rotation_blocked = true
		c.v58_crash_tick(1.0 / 60.0, 0.0, 1, 60.0)
		await physics_frame
		if String(c.crash_state) == "crawl" and crawl_a == "":
			crawl_a = String(c.flight_message)
	_check("STUCK-GATE", crawl_a == "", "real touch band '%s' (sink %s slide %s); 1 s of blocked pitch while the kiss slides at 60 m/s -> crawl '%s'" % [row.get("band", "none"), row.get("sink", "-"), row.get("slide", "-"), crawl_a.left(48)])
	c.crash_state = ""
	c.stuck_t = 0.0
	var crawl_s := ""
	for i in 60:   # v2: the same after a strike (the touch keeps the strike band while it slides on)
		s.touch = true
		s.band = GS.STRIKE
		s.slide_now = 30.0
		c.rotation_blocked = true
		c.v58_crash_tick(1.0 / 60.0, 0.0, 1, 60.0)
		await physics_frame
		if String(c.crash_state) == "crawl" and crawl_s == "":
			crawl_s = String(c.flight_message)
	_check("STUCK-STRIKE", crawl_s == "", "1 s of blocked pitch while a strike slides on at 30 m/s -> crawl '%s'" % crawl_s.left(48))
	c.crash_state = ""
	c.stuck_t = 0.0
	s.touch = false
	s.band = -1
	var crawl_b := ""
	for i in 60:
		c.rotation_blocked = true
		c.v58_crash_tick(1.0 / 60.0, 0.0, 0, 60.0)
		await physics_frame
		if String(c.crash_state) == "crawl" and crawl_b == "":
			crawl_b = String(c.flight_message)
	_check("STUCK-FREE", crawl_b.begins_with("STUCK"), "no gscrape touch, 1 s of blocked pitch -> crawl '%s' (the V58 stuck rule still works off the ground)" % crawl_b.left(48))
