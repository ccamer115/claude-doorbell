extends SceneTree
## V70 WRECKDIG gauge (wreckdig_v70). Fiction: a video game. Costa 13 Dec: shot-down enemy dropships bounce around after they hit the ground.
## The game's own craft controller and crash manager on a flat hard slab (the rig of tests/v66/crash/test_crash.gd). Three ways a craft goes down,
## for a small (sabre), medium (spirit, the enemy dropship row) and large (lich) craft, no player aboard:
##   air    destroyed in the air at 60 m, 70 m/s level (shot down): the hull rolls on from the air and lands
##   fatal  a fatal touchdown handed to the manager (sink 25 m/s, 60 m/s along the ground)
##   skid   a hard (survivable) touchdown on hard ground, nobody aboard (sink 15, 50 m/s): the disabled craft's skid
## Per run it reports bounces (the hull's lowest point back above rise_m after touching the ground), the highest rebound, seconds to rest,
## metres slid, metres dug in (how far its lowest point sits below the ground) and, for the skid, the skip count.
##   godot --headless --fixed-fps 60 --script res://tests/v70wreckdig/test_wreckdig.gd -- [--want=on|off]
## want=on  (REACH_WRECKDIG_V70=on or data): PASS = medium and large: 0 bounces in air + fatal, 0 skips, at rest within 9 s, dug in >= 0.1 m;
##          small: at most 1 bounce. Prints WRECKDIG: PASS|FAIL.
## want=off (REACH_WRECKDIG_V70=off): the red. PASS here means the old bounce is still there (some medium/large run bounces or skips),
##          i.e. the gauge can see the fault. Prints WRECKDIG-RED: PASS|FAIL.

const L := preload("res://fps/v66/crash/loader.gd")
const AirDmg := preload("res://fps/v66/crash/airdmg.gd")
const VehDmg := preload("res://fps/v58/vehdmg_v58.gd")
const WD := preload("res://fps/v70/wreckdig/wreckdig.gd")
const CTRL_PATH := "res://fps/actors/dropship/controller.gd"
const RISE_M := 0.8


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


var game: FakeGame = null
var base: Dictionary = {}
var want := "on"
var lane := 0
var res: Array = []


func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		if String(a).begins_with("--want="):
			want = String(a).trim_prefix("--want=")
	var tun: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://fps/data/tuning.json"))
	base = tun["dropship"]
	game = FakeGame.new()
	game.name = "CrashGame"
	root.add_child(game)
	var fb := StaticBody3D.new()
	fb.collision_layer = 1
	var cs := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(40000, 2, 40000)
	cs.shape = box
	fb.add_child(cs)
	game.add_child(fb)
	fb.position = Vector3(0, -1, 0)
	create_timer(600.0).timeout.connect(func():
		print("WRECKDIG: FAIL (watchdog 600 s)")
		quit(2))
	_run.call_deferred()


func spawn(id: String, at: Vector3, vel: Vector3) -> CharacterBody3D:
	var t: Dictionary = base.duplicate(true)
	t["id"] = id
	t["model"] = "res://tests/v70wreckdig/stub_model.tscn"   # the cloud tree has no art: a plain box hull (collision is the controller's own, from code)
	var c: CharacterBody3D = load(CTRL_PATH).new()
	c.name = id.capitalize() + "WD" + str(game.get_child_count())
	game.add_child(c)
	c.setup(t)
	c.spawn_pose = Transform3D(Basis.IDENTITY, Vector3(-500.0 - 100.0 * game.aircraft.size(), 0.5, 0))
	c.global_transform = Transform3D(Basis.IDENTITY, at)
	c.reset_physics_interpolation()
	c.in_space = false
	c.occupied = false
	c.flight_state = "flight"
	c.landed = false
	c.velocity = vel
	c.plane_speed = vel.length()
	c.set_paused(false)
	game.aircraft.append(c)
	return c


func _mgr():
	return load("res://fps/v66/crash/mgr.gd").get_for(game)


func _disable(c) -> void:
	var n := 0
	while AirDmg.state(c) == "ok" and n < 400:
		VehDmg.damage(game, c, float(AirDmg.st(c).max) * 0.05, "heavy", {"team": "cov", "id": 7, "label": "Gauge round"})
		n += 1


## Watches the named craft's hull (or the disabled craft itself for a skid) until it is at rest: bounces, rebound, time, slide, dig.
func _watch(m, c, use_craft: bool) -> Dictionary:
	var name := String(c.name)
	var touched := false
	var low := false
	var bounces := 0
	var rebound := 0.0
	var t := 0.0
	var start := Vector3.INF
	var node: Node3D = null
	var rest_t := -1.0
	var still := 0
	var last := Vector3.INF
	for i in 60 * 30:
		await physics_frame
		t += 1.0 / 60.0
		node = null
		var busy := false
		if use_craft and is_instance_valid(c) and (c as Node3D).visible:
			node = c
			for e in m.sliding:
				if e.craft == c and float(e.get("settled_t", -1.0)) < 0.0:
					busy = true
		else:
			for e in m.wrecks:
				if String(e.craft_id) == name and is_instance_valid(e.node):
					node = e.node
					busy = bool(e.get("roll", false)) or bool(e.get("falling", false)) or bool(e.get("baked", false))
		if node == null:
			continue
		if start == Vector3.INF:
			start = node.global_position
		var gap: float = m._ground_gap_box(node)
		if OS.get_environment("WD_TRACE") == "1" and i < 60:
			print("  trace %s t %.2f y %.2f gap %.2f busy %s" % [name, t, node.global_position.y, gap, str(busy)])
		if gap != INF:
			if gap < 0.3:
				if touched and not low:
					pass
				touched = true
				low = true
			elif touched and gap > RISE_M and low:
				bounces += 1
				low = false
			if touched:
				rebound = maxf(rebound, gap)
		var p := node.global_position
		if last != Vector3.INF and p.distance_to(last) < 0.002 and not busy:
			still += 1
		else:
			still = 0
		last = p
		if touched and still >= 30 and rest_t < 0.0:
			rest_t = t - 0.5
			break
	var dug := 0.0
	var slid := 0.0
	if node != null and is_instance_valid(node):
		var g: float = m._ground_gap_box(node)
		dug = maxf(0.0, -g) if g != INF else 0.0
		slid = Vector2(start.x, start.z).distance_to(Vector2(node.global_position.x, node.global_position.z))
	var skips := -1
	for row in m.log_rows:
		if String(row.get("craft", "")) == name and String(row.get("ev", "")) == "stopped":
			skips = int(row.get("skips", 0))
	return {"bounces": bounces, "rebound": snappedf(rebound, 0.01), "rest_s": snappedf(rest_t, 0.01), "slid": snappedf(slid, 0.1), "dug": snappedf(dug, 0.01), "skips": skips}


func _case(id: String, how: String) -> Dictionary:
	lane += 1
	var x := 1500.0 * lane
	var m = _mgr()
	load("res://fps/v66/crash/mgr.gd").force_ground = "hard"
	var out := {}
	if how == "air":
		var c := spawn(id, Vector3(x, 60.0, 0.0), Vector3(0, 0, -70.0))
		AirDmg.destroy(game, c, "gauge_shot_down", {"team": "cov", "id": 7, "label": "Gauge"})
		out = await _watch(m, c, false)
	elif how == "fatal":
		var c := spawn(id, Vector3(x, 1.0, 0.0), Vector3(0, -25.0, -60.0))
		_disable(c)
		var row := {"outcome": "fatal", "severity": 1.0, "sink": 25.0, "tilt": 10.0, "ground_frac": 0.5, "worst": "sink", "normal": Vector3.UP, "slide_mps": 60.0}
		m.on_touchdown(c, row, null)
		out = await _watch(m, c, false)
	else:
		var c := spawn(id, Vector3(x, 1.0, 0.0), Vector3(0, -15.0, -50.0))
		_disable(c)
		var row := {"outcome": "hard", "severity": 0.5, "sink": 15.0, "tilt": 8.0, "ground_frac": 0.4, "worst": "sink", "normal": Vector3.UP, "slide_mps": 50.0}
		m.on_touchdown(c, row, null)
		out = await _watch(m, c, true)
	out["id"] = id
	out["how"] = how
	out["cls"] = String(L.craft_row(id).get("class", "?"))
	print("[INFO] WRECKDIG %s %s (%s): %s" % [id, how, out.cls, str(out)])
	return out


func _run() -> void:
	await physics_frame
	await physics_frame
	print("[INFO] WRECKDIG switch on: %s (want %s)" % [str(WD.on()), want])
	for id in ["sabre", "spirit", "lich"]:
		for how in ["air", "fatal", "skid"]:
			res.append(await _case(id, how))
	var bad: Array = []
	var seen_old := false
	for r in res:
		var heavy: bool = String(r.cls) != "small"
		var tag := "%s/%s" % [r.id, r.how]
		if heavy and (int(r.bounces) > 0 or int(r.skips) > 0):
			seen_old = true
		if want == "on":
			if heavy:
				if int(r.bounces) > 0:
					bad.append(tag + " bounced %d" % int(r.bounces))
				if String(r.how) == "skid" and int(r.skips) != 0:
					bad.append(tag + " skipped %d" % int(r.skips))
				if float(r.rest_s) < 0.0 or float(r.rest_s) > 9.0:
					bad.append(tag + " rest %.1f s" % float(r.rest_s))
				if String(r.how) != "skid" and float(r.dug) < 0.1:
					bad.append(tag + " dug %.2f m" % float(r.dug))
			elif int(r.bounces) > 1:
				bad.append(tag + " bounced %d" % int(r.bounces))
	if want == "on":
		var ok: bool = WD.on() and bad.is_empty()
		print("WRECKDIG: %s%s" % ["PASS" if ok else "FAIL ", "" if ok else ("switch off" if not WD.on() else ", ".join(bad))])
		quit(0 if ok else 1)
	else:
		var ok2: bool = not WD.on() and seen_old
		print("WRECKDIG-RED: %s" % ("PASS (old bounce/skip seen with the switch off)" if ok2 else "FAIL (switch on or no bounce seen)"))
		quit(0 if ok2 else 1)
