extends SceneTree
## V66 ENGDMG gauges (switch enginedmg_v66, data/v66/enginedmg.json). One arm per run; each prints exactly one "ENGDMG-<ARM>: PASS|FAIL ..." line. Fiction (a video game).
## The rig is V66 CRASH's (tests/v66/crash/test_crash.gd): the game's own dropship controller built from its tuning row, the game's own input map and command reader
## every physics tick, mouse motion to request_yaw as demo.gd does, keys through Input.parse_input_event (tools/realinput/ri.gd, Rule 12), a flat slab under the craft.
## Rounds reach the craft through VEHDMG's own entry point (soldier_round, an enemy soldier's round) with the shape a real ray met, never by setting engine state.
##   godot --headless --fixed-fps 60 --script res://tests/v66/enginedmg/test_enginedmg.gd -- --arm=<zones|pool|hover|repair|flight|same|off> [--control=<red>]
## Arms and their red controls (each red must read FAIL):
##   zones   rays from outside meet the engine boxes on the four pods, the cockpit box from the front, the hull on the body side.     red: --control=nobox
##   pool    engine rounds wear the engine (sputter, then out) and only half the hull, and do NOT disable the craft (the V66 rule did at once);
##           cockpit rounds leave the pilot whole until the armour is gone, then hurt him.                                               red: --control=noarmour
##   hover   by real keys: intact holds height. WING L out (Costa 1 Dec 22:12Z, three pilots): hands off it banks left slowly, then faster, slides left and rolls over;
##           going with it (A) it rolls over sooner; fighting it (D/A as a person would) it stays within a few degrees; fought down from 25 m it is a belly-in at worst,
##           hands off from 40 m it is not survivable-soft.
##           WING L + REAR L rolls over and is Disabled jammed left; WING L + REAR R (diagonal) stays near level and is Disabled for lift.  red: --control=nothrust; --control=nopilotroll (A/D cannot fight the bank)
##   repair  WING L out, K pressed: after 5 s the engine is back and the sink stops; K again inside the cooldown is refused.          red: --control=norepair
##   flight  FLIGHT at speed: WING L out cuts the top speed to the thrust left and pulls the nose left; full right mouse yaw holds the heading
##           with one out and cannot with WING L + REAR L (the spiral).                                                                     red: --control=nothrust
##   same    the switch ON with nothing hit flies the same path as the switch OFF, to the bit, by the same real keys.                       red: --control=perturb
##   off     the switch OFF (REACH_ENGINEDMG_V66=off): no boxes, no HUD line, and a round on a legacy ENGINE_L zone still disables at once.  red: --control=on
## V67 F1 arms (flightdmg_v67 ON; the arms above run with it OFF = delta 2):
##   f_calib   the mass line (centre of mass, inertia from the hull pieces + heavy parts); the thrust split balanced: all healthy at hover thrust, net torque
##             under 0.01 weight-m and 5 s hands-off level within 0.5 deg; the same path as F1 OFF to the bit.       red: --control=onedead (WING L at zero tips left); --control=nobalance
##   f_fade    WING L shot out: thrust burns down over fade_s (more than half left at 1 s, none at fade_s), still airborne 1 s in (the Geonosis beat: lean, slow
##             sink), then sinking, banking toward the dead side.                                                      red: --control=nofade
##   f_repair  K repairs (5 s); NO ASSISTS: repaired and hands off, nothing levels the craft; K again refused; the recharge is 3.5 min.  red: --control=norepair; --control=assist
##   f_twoeng  the Bombard (ex-Longsword) has no ENGDMG row: it gets one from its 2 engine sockets; in FLIGHT one shot out turns it toward the dead side even
##             against full opposite yaw (the spiral), where the Drawbridge with one out holds its heading.             red: --control=noauto
##   f_hullfx  every craft smokes under 60 % hull, black smoke under 35 %, none when whole.                              red: --control=nohullfx
##   f_overlay the dev overlay draws the centre of mass, one thrust arrow + lever arm per engine and the torque.        red: --control=nooverlay

const RI := preload("res://tools/realinput/ri.gd")
const Inputs := preload("res://fps/systems/input_router.gd")
const AirDmg := preload("res://fps/v66/crash/airdmg.gd")
const VehDmg := preload("res://fps/v58/vehdmg_v58.gd")
const EL := preload("res://fps/v66/enginedmg/loader.gd")
const Eng := preload("res://fps/v66/enginedmg/engines.gd")
const CTRL_PATH := "res://fps/actors/dropship/controller.gd"
const ALL_KEYS := [KEY_W, KEY_S, KEY_A, KEY_D, KEY_Z, KEY_C, KEY_Q, KEY_SHIFT, KEY_SPACE, KEY_CTRL, KEY_R, KEY_K]
const FL := preload("res://fps/v67/flightdmg/loader.gd")   # V67 F1 arms (f_*): the flightdmg_v67 switch
const F := preload("res://fps/v67/flightdmg/flightdmg.gd")
const E2 := preload("res://fps/v68/engdmg2/engdmg2.gd")   # V68 ENGDMG v2 arms (three, f_three, recover, f_recover, immune)
const E2_ARMS := ["recover", "f_recover", "immune"]


class Poss extends RefCounted:
	var mode := "ON_FOOT"
	var seat = null
	var message := ""


class Vitals extends RefCounted:
	var health := 100.0
	var last_damage := ""
	var hurt_left := 0.0
	var deaths := 0


class FakeGame extends Node3D:
	var aircraft: Array = []
	var possession := Poss.new()
	var player: Node3D = null
	var paused := false
	var fx = null
	var soldiers = null
	var vitals := Vitals.new()


## An enemy soldier and the director that resolves his round (VEHDMG soldier_round: a cov round on the craft the player flies; the player's own rounds are friendly).
class Shooter extends RefCounted:
	var team := "cov"
	var id := 7


class FakeDir extends RefCounted:
	var game = null
	var stats: Dictionary = {}


class Rig extends Node3D:
	var craft = null
	var rec: Array = []
	func _input(e: InputEvent) -> void:
		if e is InputEventMouseMotion and craft != null:
			craft.request_yaw(-e.relative.x * 0.002)
			craft.request_pitch(-e.relative.y * 0.002)
	func _physics_process(dt: float) -> void:
		if craft == null or not is_instance_valid(craft):
			return
		craft.in_space = false
		craft.tick(dt, Inputs.command(false))
		var b: Basis = craft.global_basis
		rec.append({"pos": craft.global_position, "vel": craft.velocity, "xy": b.x.y, "zy": b.z.y, "yaw": craft.rotation.y, "state": AirDmg.state(craft),
			"speed": float(craft.plane_speed), "xf": craft.global_transform})


var arm := ""
var control := ""
var tuning: Dictionary = {}
var game: FakeGame = null
var rig: Rig = null
var bad: Array = []
var notes: Array = []
var ran: Array = []
var traces: Dictionary = {}   ## ENG_TRACE=<file>: the flown records, thinned to 10 per second, for the review page


func _trace(name: String, rec: Array) -> void:
	if not OS.has_environment("ENG_TRACE") or rec.is_empty():
		return
	var p0: Vector3 = rec[0].pos
	var out: Array = []
	for i in range(0, rec.size(), 6):
		var xf: Transform3D = rec[i].xf
		var f := -xf.basis.z
		out.append({"t": snappedf(i / 60.0, 0.01), "y": snappedf((rec[i].pos as Vector3).y, 0.01), "dx": snappedf((rec[i].pos as Vector3).x - p0.x, 0.01), "dz": snappedf((rec[i].pos as Vector3).z - p0.z, 0.01),
			"roll": snappedf(rad_to_deg(asin(clampf(float(rec[i].xy), -1.0, 1.0))), 0.1), "pitch": snappedf(rad_to_deg(asin(clampf(-float(rec[i].zy), -1.0, 1.0))), 0.1),
			"head": snappedf(rad_to_deg(atan2(-f.x, -f.z)), 0.1), "state": String(rec[i].state), "speed": snappedf(float(rec[i].speed), 0.1), "vy": snappedf((rec[i].vel as Vector3).y, 0.01)})
	traces[name] = out


const MUST := {
	"zones": ["ZONES-WING_L", "ZONES-WING_R", "ZONES-REAR_L", "ZONES-REAR_R", "ZONES-COCKPIT", "ZONES-HULL"],
	"pool": ["POOL-ENGINE-WEAR", "POOL-SPUTTER", "POOL-OUT-NOT-DISABLED", "POOL-HULL-HALF", "POOL-PILOT-BEFORE", "POOL-PILOT-AFTER"],
	"hover": ["HOVER-INTACT", "HOVER-ONE-SLOW", "HOVER-ONE-GROWS", "HOVER-ONE-DRIFT", "HOVER-ONE-WITH", "HOVER-ONE-FIGHT", "HOVER-LAND-FOUGHT", "HOVER-LAND-HANDSOFF", "HOVER-TWO-SIDE", "HOVER-TWO-DIAG"],
	"repair": ["REPAIR-BACK", "REPAIR-SINK-STOPS", "REPAIR-COOLDOWN"],
	"flight": ["FLIGHT-SPEED", "FLIGHT-PULL", "FLIGHT-WITH", "FLIGHT-HOLD-ONE", "FLIGHT-SPIRAL-TWO"],
	"same": ["SAME-PATH"],
	"heli": ["HELI-PATH", "HELI-POST"],   # L0 1 Dec (Claude1 ruling): EngV66.post on the BFFLIGHT heli path
	"off": ["OFF-NOBOX", "OFF-HUD", "OFF-LEGACY"],
	"f_calib": ["F-MASS", "F-TORQUE", "F-LEVEL", "F-SAME"],
	"f_fade": ["F-FADE-RAMP", "F-FADE-BEAT", "F-FADE-SINK"],
	"f_repair": ["F-REPAIR-K", "F-NOASSIST", "F-REPAIR-AGAIN", "F-REPAIR-RECHARGE"],
	"f_twoeng": ["F-TWO-ROW", "F-TWO-SPIRAL", "F-FOUR-HOLDS"],
	"f_hullfx": ["F-HULLFX-WHOLE", "F-HULLFX-SMOKE", "F-HULLFX-HEAVY"],
	"f_overlay": ["F-OVERLAY"],
	"three": ["THREE-DOWN", "THREE-STAYS", "THREE-CRASHPATH", "THREE-FLIGHT"],
	"f_three": ["THREE-F-SINK", "THREE-F-NOCLIMB", "THREE-F-STAYS-OK"],
	"recover": ["REC-START", "REC-BACK", "REC-POD", "REC-NOLIFT", "REC-CLIMB"],
	"f_recover": ["REC-START", "REC-BACK", "REC-POD", "REC-NOLIFT", "REC-UPSET"],
	"immune": ["IMM-DEADPOD", "IMM-REPAIR-HIT", "IMM-REPAIR-FAIL"],
	"grounded": ["GROUND-FLAG", "GROUND-TOUCH"],
}


var foe := Shooter.new()
var dir := FakeDir.new()


## One enemy round on the craft, on the shape a real ray met.
func round_on(c, raw: float, shape: int) -> void:
	dir.game = game
	VehDmg.soldier_round(dir, c, raw, foe, false, shape)


func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		var s := String(a)
		if s.begins_with("--arm="):
			arm = s.trim_prefix("--arm=")
		elif s.begins_with("--control="):
			control = s.trim_prefix("--control=")
	var tun: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://fps/data/tuning.json"))
	tuning["pelican"] = tun["dropship"]
	if not ResourceLoader.exists(String(tuning.pelican.get("model", "res://fps/assets/models/dropship.glb"))):
		tuning.pelican["model"] = _stand_in()   # this checkout has no art (the public source snapshot): a labelled box stands in; the hull boxes are the controller's own
		notes.append("stand-in model (no art in this checkout)")
	Inputs.install()
	game = FakeGame.new()
	game.name = "EngGame"
	root.add_child(game)
	rig = Rig.new()
	rig.name = "EngRig"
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
	E2.override["engdmg2_v68"] = E2_ARMS.has(arm) or OS.get_environment("ENG_E2_ALL") == "1"
	# fold2 9 Dec: rotorspool_v68 is ON in the data now; these arms measure ENGDMG / F1's own curves, so it is forced OFF here
	# (tests/v68/rotorspool/rotorspool.gd extends this rig and sets its own override in its _run, after this)
	if ResourceLoader.exists("res://fps/v68/rotorspool/loader.gd"):
		load("res://fps/v68/rotorspool/loader.gd").override["rotorspool_v68"] = false   # V68 ENGDMG v2: ON only for its own arms (every older arm runs as before)
	E2.override["control"] = control
	E2.override["dsground_v68"] = arm == "grounded" or OS.get_environment("ENG_E2_ALL") == "1"
	# PC 9 Dec: flightdmg_v67 is ON in the master's data since 3 Dec, so arms written for delta 2 (F1 OFF) must say so, not inherit the file
	FL.override["flightdmg_v67"] = arm.begins_with("f_")
	if arm.begins_with("f_"):
		FL.override["flightdmg_v67"] = true
		FL.override["control"] = control
		FL.override["flightdmg_overlay_v67"] = arm == "f_overlay" and control != "nooverlay"
	if arm == "off":
		EL.override["enginedmg_v66"] = control == "on"
	else:
		EL.override["enginedmg_v66"] = true
	create_timer(600.0).timeout.connect(func():
		print("ENGDMG-%s: FAIL (watchdog 600 s)" % arm.to_upper())
		quit(2))
	_run.call_deferred()


func _stand_in() -> String:
	var n := Node3D.new()
	n.name = "StandInDrawbridge"
	var m := MeshInstance3D.new()
	m.name = "StandInHull"
	var bm := BoxMesh.new()
	bm.size = Vector3(6.9, 5.0, 26.0)
	m.mesh = bm
	m.position = Vector3(0, 3.85, -1.4)
	n.add_child(m)
	m.owner = n
	var ps := PackedScene.new()
	ps.pack(n)
	var path := "user://eng66_standin.tscn"
	ResourceSaver.save(ps, path)
	n.free()
	return path


func _check(tag: String, ok: bool, msg: String) -> void:
	print(("[PASS] " if ok else "[FAIL] ") + tag + " " + msg)
	ran.append(tag)
	if not ok:
		bad.append(tag)


func _f(n: int) -> void:
	for i in n:
		await physics_frame


func _release_all() -> void:
	for k in ALL_KEYS:
		RI.key(k, false)


func _done() -> void:
	_release_all()
	if OS.has_environment("ENG_TRACE") and not traces.is_empty():
		var f := FileAccess.open(OS.get_environment("ENG_TRACE"), FileAccess.WRITE)
		if f != null:
			f.store_string(JSON.stringify(traces))
	for tag in MUST.get(arm, []):
		if not ran.has(tag):
			bad.append(tag + "(never ran)")
	var line := "ENGDMG-%s: %s" % [arm.to_upper(), "PASS" if bad.is_empty() else "FAIL " + ",".join(bad)]
	if not notes.is_empty():
		line += " (" + "; ".join(notes) + ")"
	print(line)
	quit(0 if bad.is_empty() else 1)


func _run() -> void:
	await _f(2)
	match arm:
		"zones": await arm_zones()
		"pool": await arm_pool()
		"hover": await arm_hover()
		"repair": await arm_repair()
		"flight": await arm_flight()
		"same": await arm_same()
		"heli": await arm_heli()
		"off": await arm_off()
		"f_calib": await arm_f_calib()
		"f_fade": await arm_f_fade()
		"f_repair": await arm_f_repair()
		"f_twoeng": await arm_f_twoeng()
		"f_hullfx": await arm_f_hullfx()
		"f_overlay": await arm_f_overlay()
		"three", "f_three": await arm_three()
		"recover", "f_recover": await arm_recover()
		"immune": await arm_immune()
		"grounded": await arm_grounded()
		_:
			print("ENGDMG-%s: FAIL (unknown arm)" % arm.to_upper())
			quit(2)
			return
	_done()


# ---- rig helpers ------------------------------------------------------------------------------------------------------------------------------------------------------

## A Drawbridge built as demo.gd builds one, seated, hovering still at `height` (HOVER mode), far from the others.
func spawn(height: float) -> CharacterBody3D:
	var c: CharacterBody3D = load(CTRL_PATH).new()
	c.name = "Drawbridge" + str(game.get_child_count())
	game.add_child(c)
	c.setup(tuning["pelican"])
	var x := 400.0 * game.aircraft.size()
	c.spawn_pose = Transform3D(Basis.IDENTITY, Vector3(-5000.0 - x, 0.5, 0))
	c.global_transform = Transform3D(Basis.IDENTITY, Vector3(x, height, 0))
	c.reset_physics_interpolation()
	c.in_space = false
	c.occupied = true
	c.flight_state = "flight"
	c.landed = false
	c.velocity = Vector3.ZERO
	c.look_yaw = 0.0
	c.look_pitch = 0.0
	c.set_paused(false)
	game.aircraft.append(c)
	game.possession.mode = "DROPSHIP"
	game.possession.seat = c
	return c


## Into FLIGHT at `speed` (the DROPMODE switch as the key would, no ramp).
func to_flight(c, speed: float) -> void:
	var dm = c.get("dropmode_v65")
	if dm != null:
		dm.set_mode(c, "flight", "gauge")
		dm.chosen = true
	c.flight_state = "flight"
	c.throttle = clampf(speed / float(c.tuning.maximum), 0.0, 1.0)
	c.plane_speed = speed
	c.velocity = -c.global_basis.z * speed


func _fly(c, keys: Array, frames: int, look_px := 0.0) -> Array:
	rig.rec.clear()
	rig.craft = c
	for k in keys:
		RI.key(k, true)
	for i in frames:
		if look_px != 0.0:
			RI.look(Vector2(look_px, 0))
		await physics_frame
	for k in keys:
		RI.key(k, false)
	rig.craft = null
	return rig.rec.duplicate()


## The shape index a ray from `from` to `to` (craft frame) meets on the craft, or -1.
func _ray_shape(c: CollisionObject3D, from_l: Vector3, to_l: Vector3) -> Dictionary:
	var q := PhysicsRayQueryParameters3D.create((c as Node3D).to_global(from_l), (c as Node3D).to_global(to_l), 4)
	var hit := (c as Node3D).get_world_3d().direct_space_state.intersect_ray(q)
	if hit.is_empty() or hit.collider != c:
		return {"shape": -1, "zone": "(missed)"}
	return {"shape": int(hit.shape), "zone": AirDmg.zone_of(c, int(hit.shape))}


const RAYS := {
	"wing_l": [Vector3(-9.5, 30, 0.1), Vector3(-9.5, -5, 0.1)],
	"wing_r": [Vector3(9.5, 30, 0.1), Vector3(9.5, -5, 0.1)],
	"rear_l": [Vector3(-4.6, 30, 12.0), Vector3(-4.6, -5, 12.0)],
	"rear_r": [Vector3(4.6, 30, 12.0), Vector3(4.6, -5, 12.0)],
	"cockpit": [Vector3(0, 4.2, -60), Vector3(0, 4.2, 0)],
	"hull": [Vector3(-40, 4.0, -7.0), Vector3(0, 4.0, -7.0)],
}


## Real rounds on one engine (through VEHDMG soldier_round with the ray's own shape) until it is out, or n rounds.
func shoot(c, what: String, raw: float, n: int) -> int:
	var r: Dictionary = _ray_shape(c, RAYS[what][0], RAYS[what][1])
	var k := 0
	for i in n:
		round_on(c, raw, int(r.shape))
		k += 1
		if what.begins_with("wing") or what.begins_with("rear"):
			if _eng(c, what).out:
				break
	return k


func _eng(c, id: String) -> Dictionary:
	for e in Eng.st(c).engines:
		if String(e.id) == id:
			return e
	return {}


func _kill(c, id: String) -> void:
	shoot(c, id, 400.0, 40)


func _drop(rec: Array) -> float:
	return float((rec[0].pos as Vector3).y - (rec[rec.size() - 1].pos as Vector3).y)


func _dx(rec: Array) -> float:
	return float((rec[rec.size() - 1].pos as Vector3).x - (rec[0].pos as Vector3).x)


# ---- zones ------------------------------------------------------------------------------------------------------------------------------------------------------------

func arm_zones() -> void:
	var c := spawn(500.0)
	if control == "nobox":
		for n in c.get_children():
			if String(n.name).begins_with("Eng66_") or String(n.name) == "Cockpit66":
				n.free()
	await _f(2)
	for id in ["wing_l", "wing_r", "rear_l", "rear_r"]:
		var r := _ray_shape(c, RAYS[id][0], RAYS[id][1])
		_check("ZONES-" + id.to_upper(), String(r.zone) == "eng66:" + id, "a round from above on the %s pod meets zone '%s'" % [id, r.zone])
	var ck := _ray_shape(c, RAYS.cockpit[0], RAYS.cockpit[1])
	_check("ZONES-COCKPIT", String(ck.zone) == "cockpit66", "a round from dead ahead meets zone '%s'" % ck.zone)
	var h := _ray_shape(c, RAYS.hull[0], RAYS.hull[1])
	_check("ZONES-HULL", int(h.shape) >= 0 and String(h.zone) == "", "a round on the body side meets the hull (shape %d, zone '%s')" % [int(h.shape), h.zone])


# ---- pool -------------------------------------------------------------------------------------------------------------------------------------------------------------

func arm_pool() -> void:
	if control == "noarmour":
		var r: Dictionary = EL.craft("pelican").duplicate(true)
		r.cockpit.armour_hp = 0.0
		EL.override["craft.pelican"] = r
	var c := spawn(500.0)
	await _f(2)
	var hull0 := float(AirDmg.st(c).hp)
	var e := _eng(c, "wing_l")
	var rr: Dictionary = _ray_shape(c, RAYS.wing_l[0], RAYS.wing_l[1])
	round_on(c, 100.0, int(rr.shape))   # small x0.3 = 30
	var hp1 := float(e.hp)
	var hull1 := float(AirDmg.st(c).hp)
	_check("POOL-ENGINE-WEAR", absf(hp1 - (float(e.max) - 30.0)) < 0.01, "one 100-raw round: WING L %.0f of %.0f (want %.0f)" % [hp1, float(e.max), float(e.max) - 30.0])
	_check("POOL-HULL-HALF", absf((hull0 - hull1) - 15.0) < 0.01, "and the hull took %.1f (want half: 15)" % (hull0 - hull1))
	var n := 1
	var cough_at := -1
	while not bool(e.out) and n < 40:
		round_on(c, 100.0, int(rr.shape))
		n += 1
		if bool(e.cough) and cough_at < 0:
			cough_at = n
	_check("POOL-SPUTTER", cough_at > 0 and cough_at < n, "WING L coughed from round %d, out at round %d" % [cough_at, n])
	_check("POOL-OUT-NOT-DISABLED", bool(e.out) and AirDmg.state(c) == "ok", "WING L out after %d rounds, craft state '%s' (the V66 rule disabled on the first engine round)" % [n, AirDmg.state(c)])
	# cockpit
	game.vitals.health = 100.0
	var ckr: Dictionary = _ray_shape(c, RAYS.cockpit[0], RAYS.cockpit[1])
	round_on(c, 100.0, int(ckr.shape))
	round_on(c, 100.0, int(ckr.shape))
	var h_before := float(game.vitals.health)
	_check("POOL-PILOT-BEFORE", h_before == 100.0 and float(Eng.st(c).pilot_taken) == 0.0, "two cockpit rounds into the armour: %.1f passed to the pilot (want 0), health %.0f, armour %.0f" % [float(Eng.st(c).pilot_taken), h_before, float(Eng.st(c).armour)])
	var k := 0
	while float(Eng.st(c).pilot_taken) <= 0.0 and k < 40:
		round_on(c, 100.0, int(ckr.shape))
		k += 1
	_check("POOL-PILOT-AFTER", bool(Eng.st(c).breached) and float(Eng.st(c).pilot_taken) > 0.0, "armour gone after %d more rounds; %.1f damage passed to the pilot (health %.1f)" % [k, float(Eng.st(c).pilot_taken), float(game.vitals.health)])


# ---- hover ------------------------------------------------------------------------------------------------------------------------------------------------------------

## A pilot by real keys who fights the bank: D while the left side is down past dead_deg, A while the right side is, nothing in between (what a person does).
func _fly_fight(c, frames: int, dead_deg := 2.0) -> Array:
	rig.rec.clear()
	rig.craft = c
	var lim := sin(deg_to_rad(dead_deg))
	var held := 0
	for i in frames:
		var xy: float = c.global_basis.x.y
		var want := 1 if xy > lim else (-1 if xy < -lim else 0)
		if want != held:
			RI.key(KEY_D, want == 1)
			RI.key(KEY_A, want == -1)
			held = want
		await physics_frame
		if not is_instance_valid(c) or AirDmg.state(c) != "ok":
			break
	RI.key(KEY_D, false)
	RI.key(KEY_A, false)
	rig.craft = null
	return rig.rec.duplicate()


func _bank_at(rec: Array, t: float) -> float:
	var i := clampi(int(t * 60.0), 0, rec.size() - 1)
	return rad_to_deg(asin(clampf(float(rec[i].xy), -1.0, 1.0)))


func _first_down(rec: Array) -> int:
	for i in rec.size():
		if String(rec[i].state) != "ok":
			return i
	return -1


func arm_hover() -> void:
	if control == "nothrust":
		Eng.control_no_thrust = true
	if control == "nopilotroll":
		Eng.control_no_pilot_roll = true
	var c0 := spawn(80.0)
	await _f(30)
	var r0 := await _fly(c0, [], 300)
	_trace("hover · intact · hands off", r0)
	_check("HOVER-INTACT", absf(_drop(r0)) < 0.5 and absf(_dx(r0)) < 0.5, "intact, hands off 5 s: drop %.2f m, drift %.2f m" % [_drop(r0), _dx(r0)])
	# Costa 1 Dec 22:12Z: one engine out, three pilots: hands off, going with the bank, fighting it
	var c1 := spawn(150.0)
	await _f(30)
	_kill(c1, "wing_l")
	var r1 := await _fly(c1, [], 600)
	_trace("hover · WING L out · hands off", r1)
	var b1 := _bank_at(r1, 1.0)
	var b3 := _bank_at(r1, 3.0)
	var d1 := _first_down(r1)
	_check("HOVER-ONE-SLOW", b1 > 0.3 and b1 < 6.0, "WING L out, hands off: banked left %.1f deg after 1 s (a slow start, want 0.3-6)" % b1)
	_check("HOVER-ONE-GROWS", b3 > 2.5 * b1 and (d1 > 0 and String(Eng.st(c1).why_down) == "rolled over"), "and it keeps going: %.1f deg at 3 s, rolled over at %.1f s" % [b3, d1 / 60.0 if d1 > 0 else -1.0])
	_check("HOVER-ONE-DRIFT", _dx(r1.slice(0, maxi(d1, 2))) < -3.0, "sliding left %.1f m before it went over" % _dx(r1.slice(0, maxi(d1, 2))))
	var c2 := spawn(150.0)
	await _f(30)
	_kill(c2, "wing_l")
	var r2 := await _fly(c2, [KEY_A], 600)
	_trace("hover · WING L out · going with it (A)", r2)
	var d2 := _first_down(r2)
	_check("HOVER-ONE-WITH", _bank_at(r2, 2.0) > 2.0 * _bank_at(r1, 2.0) and d2 > 0 and (d1 < 0 or d2 < d1), "holding A with the bank: %.1f deg at 2 s (hands off %.1f), over at %.1f s (hands off %.1f s)" % [_bank_at(r2, 2.0), _bank_at(r1, 2.0), d2 / 60.0, d1 / 60.0])
	var c3 := spawn(150.0)
	await _f(30)
	_kill(c3, "wing_l")
	var r3 := await _fly_fight(c3, 600)
	_trace("hover · WING L out · fighting it (D/A)", r3)
	var mx3 := 0.0
	for i in range(60, r3.size()):
		mx3 = maxf(mx3, absf(_bank_at(r3, i / 60.0)))
	_check("HOVER-ONE-FIGHT", r3.size() >= 600 and String(r3[r3.size() - 1].state) == "ok" and mx3 < 12.0, "fighting it with D/A for 10 s: still flying, bank kept within %.1f deg, height lost %.1f m" % [mx3, _drop(r3)])
	# down to the ground from 25 m with WING L out: fought, it is a survivable touchdown; hands off from the same height, it is not
	var c5 := spawn(25.0)
	await _f(30)
	_kill(c5, "wing_l")
	var r5 := await _fly_fight(c5, 900)
	_trace("hover · WING L out · fought down from 25 m", r5)
	var t5: Dictionary = Eng.st(c5).touch
	var o5 := String(t5.get("outcome", "soft" if not t5.is_empty() else "none"))
	_check("HOVER-LAND-FOUGHT", o5 in ["soft", "belly"], "fought down from 25 m: touchdown %s (sink %.1f m/s, tilt %.1f deg)" % [o5, float(t5.get("sink", -1)), float(t5.get("tilt", -1))])
	var c6 := spawn(40.0)
	await _f(30)
	_kill(c6, "wing_l")
	var r6 := await _fly(c6, [], 900)
	_trace("hover · WING L out · hands off from 40 m", r6)
	var t6: Dictionary = Eng.st(c6).touch
	var o6 := String(t6.get("outcome", "soft" if not t6.is_empty() else "none"))
	_check("HOVER-LAND-HANDSOFF", AirDmg.state(c6) != "ok" and not (o6 in ["soft"]), "hands off from 40 m: %s (%s; sink %.1f m/s, tilt %.1f deg)" % [AirDmg.state(c6), o6 if o6 != "none" else String(Eng.st(c6).why_down), float(t6.get("sink", -1)), float(t6.get("tilt", -1))])
	var c7 := spawn(150.0)
	await _f(30)
	_kill(c7, "wing_l")
	_kill(c7, "rear_l")
	var r7 := await _fly_fight(c7, 300)
	_trace("hover · WING L + REAR L out · fighting it", r7)
	var t7 := _first_down(r7)
	var bank7 := _bank_at(r7, maxf(t7 - 1, 0) / 60.0)
	_check("HOVER-TWO-SIDE", t7 > 0 and String(AirDmg.st(c7).jam) == "left" and bank7 > 40.0, "WING L + REAR L, even fighting it with D: banked %.0f deg and Disabled at %.2f s (%s), jam %s" % [bank7, t7 / 60.0, Eng.st(c7).why_down, AirDmg.st(c7).jam])
	var c8 := spawn(150.0)
	await _f(30)
	_kill(c8, "wing_l")
	_kill(c8, "rear_r")
	var r8 := await _fly_fight(c8, 300)
	_trace("hover · WING L + REAR R out · fighting it", r8)
	var t8 := _first_down(r8)
	_check("HOVER-TWO-DIAG", t8 > 0 and String(Eng.st(c8).why_down) == "too little lift", "WING L + REAR R, fought level: Disabled at %.2f s (%s)" % [t8 / 60.0, Eng.st(c8).why_down])


# ---- repair -----------------------------------------------------------------------------------------------------------------------------------------------------------

func arm_repair() -> void:
	if control == "norepair":
		Eng.control_no_repair = true
	var c := spawn(120.0)
	await _f(30)
	_kill(c, "wing_l")
	var r1 := await _fly(c, [], 60)
	_trace("repair · before K", r1)
	var vy_before := float((r1[r1.size() - 1].vel as Vector3).y)
	rig.craft = c
	RI.key(KEY_K, true)
	await _f(3)
	RI.key(KEY_K, false)
	var started := float(Eng.st(c).rep_t) > 0.0
	RI.key(KEY_SPACE, true)   # hold climb through the repair and 2 s after, fighting the bank with D/A
	var r2 := await _fly_fight(c, 420)
	RI.key(KEY_SPACE, false)
	_trace("repair · K pressed, Space held, fighting the bank", r2)
	if OS.has_environment("ENG_DEBUG"):
		for i in range(0, r2.size(), (3 if OS.has_environment("ENG_FINE") else 30)):
			print("t %.1f y %.2f vy %.2f xy %.3f" % [i / 60.0, (r2[i].pos as Vector3).y, (r2[i].vel as Vector3).y, float(r2[i].xy)])
	var e := _eng(c, "wing_l")
	var vy_after := float((r2[r2.size() - 1].vel as Vector3).y)
	_check("REPAIR-BACK", started and not bool(e.out) and float(e.hp) == float(e.max) and AirDmg.state(c) == "ok", "K pressed: repair started %s; 7 s later WING L out=%s hp %.0f/%.0f" % [str(started), str(e.out), float(e.hp), float(e.max)])
	_check("REPAIR-SINK-STOPS", vy_before < -0.3 and vy_after > 0.5, "vertical speed %.2f m/s before, %.2f m/s after (Space held: climbing again)" % [vy_before, vy_after])
	_kill(c, "rear_r")
	rig.craft = c
	RI.key(KEY_K, true)
	await _f(3)
	RI.key(KEY_K, false)
	rig.craft = null
	_check("REPAIR-COOLDOWN", float(Eng.st(c).rep_t) == 0.0 and bool(_eng(c, "rear_r").out), "K again at once: refused (cooldown %.0f s left), REAR R still out" % float(Eng.st(c).rep_cd))


# ---- flight -----------------------------------------------------------------------------------------------------------------------------------------------------------

func _heading_change(rec: Array) -> float:
	var a: Vector3 = -(rec[0].xf as Transform3D).basis.z
	var b: Vector3 = -(rec[rec.size() - 1].xf as Transform3D).basis.z
	return rad_to_deg(atan2(-(a.x * b.z - a.z * b.x), a.x * b.x + a.z * b.z))


func arm_flight() -> void:
	if control == "nothrust":
		Eng.control_no_thrust = true
	var c := spawn(1500.0)
	to_flight(c, 60.0)
	await _f(5)
	var top := float(c.tuning.maximum)
	c.throttle = 1.0
	var r0 := await _fly(c, [KEY_W], 240)
	var v_full := float(r0[r0.size() - 1].speed)
	_kill(c, "wing_l")
	var r1 := await _fly(c, [KEY_W], 480)
	_trace("flight · WING L out · hands off", r1)
	var v_one := float(r1[r1.size() - 1].speed)
	var want := 0.7 * v_full
	_check("FLIGHT-SPEED", absf(v_one - want) < 3.0, "full throttle: %.1f m/s whole, %.1f m/s with WING L out (want %.1f, 70 %% thrust; tuning top %.0f)" % [v_full, v_one, want, top])
	var h1 := _heading_change(r1)
	_check("FLIGHT-PULL", h1 > 15.0, "hands off for 8 s with WING L out the nose swung left %.0f deg" % h1)
	var cw := spawn(1500.0)
	to_flight(cw, 60.0)
	cw.throttle = 1.0
	await _f(5)
	_kill(cw, "wing_l")
	var rw := await _fly(cw, [KEY_W], 240, -12.0)
	_trace("flight · WING L out · going with it (full left yaw)", rw)
	var h1_4 := _heading_change(r1.slice(0, 240))
	_check("FLIGHT-WITH", _heading_change(rw) > h1_4 + 20.0, "going with it (full left yaw) for 4 s: nose swung %.0f deg (hands off %.0f deg in the same 4 s)" % [_heading_change(rw), h1_4])
	var r2 := await _fly(c, [KEY_W], 240, 12.0)
	_trace("flight · WING L out · full right yaw", r2)
	var h2 := _heading_change(r2)
	_check("FLIGHT-HOLD-ONE", absf(h2) < 25.0 or h2 < 0.0, "full right mouse yaw for 4 s with one out: heading change %.0f deg (held or turned right)" % h2)
	var c2 := spawn(1500.0)
	to_flight(c2, 60.0)
	c2.throttle = 1.0
	await _f(5)
	_kill(c2, "wing_l")
	_kill(c2, "rear_l")
	var r3 := await _fly(c2, [KEY_W], 240, 12.0)
	_trace("flight · WING L + REAR L out · full right yaw", r3)
	var h3 := _heading_change(r3)
	_check("FLIGHT-SPIRAL-TWO", h3 > 5.0, "WING L + REAR L, full right mouse yaw for 4 s: the nose still went left %.0f deg (the spiral)" % h3)


# ---- same / off -------------------------------------------------------------------------------------------------------------------------------------------------------

func _path(on_: bool, perturb: bool) -> Array:
	EL.override["enginedmg_v66"] = on_
	var c := spawn(60.0)
	if perturb and Eng.has(c):
		Eng.st(c).engines[0].hp = float(Eng.st(c).engines[0].max) * 0.3
		Eng.st(c).engines[0].cough = true
	await _f(10)
	var out: Array = []
	var r := await _fly(c, [KEY_W, KEY_D], 120)
	out.append_array(r)
	r = await _fly(c, [KEY_SPACE], 90, 6.0)
	out.append_array(r)
	game.aircraft.erase(c)   # the next path starts at the very same place (float rounding differs between places)
	c.queue_free()
	await _f(2)
	return out


func arm_same() -> void:
	var a := await _path(false, false)
	var b := await _path(true, control == "perturb")
	var diff := 0.0
	var off := a[0].pos as Vector3
	var offb := b[0].pos as Vector3
	for i in mini(a.size(), b.size()):
		diff = maxf(diff, ((a[i].pos as Vector3) - off).distance_to((b[i].pos as Vector3) - offb))
		diff = maxf(diff, (a[i].xf as Transform3D).basis.get_euler().distance_to((b[i].xf as Transform3D).basis.get_euler()))
	_check("SAME-PATH", a.size() == b.size() and diff == 0.0, "switch ON with nothing hit vs OFF, 3.5 s of W+D then Space and yaw: max difference %.9f over %d ticks" % [diff, a.size()])


func arm_off() -> void:
	var c := spawn(500.0)
	await _f(2)
	var boxes := 0
	for n in c.get_children():
		if String(n.name).begins_with("Eng66_") or String(n.name) == "Cockpit66":
			boxes += 1
	_check("OFF-NOBOX", boxes == 0, "engine and cockpit boxes on the craft: %d" % boxes)
	_check("OFF-HUD", Eng.hud_line(c) == "", "HUD line '%s'" % Eng.hud_line(c))
	var parts: Array = c.get("parts")
	(parts[3] as Object).set_meta("dmgzone_v66", "ENGINE_L")
	var idx := -1
	var k := 0
	for oid in c.get_shape_owners():
		if c.shape_owner_get_owner(oid) == parts[3]:
			idx = k
		k += c.shape_owner_get_shape_count(oid)
	round_on(c, 10.0, idx)
	_check("OFF-LEGACY", AirDmg.state(c) == "disabled", "one round on a legacy ENGINE_L piece: state '%s' (V66 rule: disabled at once)" % AirDmg.state(c))

# ---- heli path (L0, 1 Dec, Claude1 ruling: EngV66.post must run on every flight path) ---------------------------------------------------------------------------------
## The BFFLIGHT heli scheme (bfheli_v66) flies a seated hover craft through heli_tick and returns early. With WING L out, hands off for 5 s,
## post() must still run there: the hold's trimmed share leans the hull (lean_r moves off 0). Without the post call on that path lean_r stays 0.
func arm_heli() -> void:
	var BF = load("res://fps/v66/bfflight/flight.gd")
	var c := spawn(80.0)
	await _f(30)
	var on_path: bool = BF.heli_on(c)
	_check("HELI-PATH", on_path, "BFFLIGHT heli_on for the seated hover Drawbridge: %s (bfheli_v66 %s)" % [str(on_path), OS.get_environment("REACH_BFHELI_V66")])
	_kill(c, "wing_l")
	var r := await _fly(c, [], 300)
	_trace("heli · WING L out · hands off", r)
	var lean := float(Eng.st(c).get("applied_r", 0.0))   # the roll post() put on the hull (delta 2 banks through up_r, so lean_r stays 0; applied_r = lean_r + up_r on either)
	_check("HELI-POST", absf(lean) > deg_to_rad(1.0), "WING L out on the heli path, 5 s: post-driven roll %.2f deg (want > 1: post ran)" % rad_to_deg(lean))

# ---- V67 F1 arms ------------------------------------------------------------------------------------------------------------------------------------------------

func _roll_deg(c) -> float:
	return rad_to_deg(asin(clampf(float(c.global_basis.x.y), -1.0, 1.0)))


func _pitch_deg(c) -> float:
	return rad_to_deg(asin(clampf(-float(c.global_basis.z.y), -1.0, 1.0)))


func arm_f_calib() -> void:
	var c := spawn(80.0)
	var s := Eng.st(c)
	if control == "onedead":   # the red: one engine at zero (as if long burnt out)
		var e := _eng(c, "wing_l")
		e.out = true; e.fade = 0.0; e.a_blow = 0.0; e.hp = 0.0
	_check("F-MASS", s.has("com") and float(s.mass) > 1000.0 and (s.inertia as Vector3).z > 0.0, "mass %.0f kg, com %s, inertia %s, gyr roll %.2f m pitch %.2f m, split %s" % [float(s.get("mass", 0)), str(s.get("com")), str(s.get("inertia")), float(s.get("gyr_roll", 0)), float(s.get("gyr_pitch", 0)), str((s.engines as Array).map(func(e): return snappedf(float(e.share), 0.001)))])
	await _f(30)
	var tw := float(Eng.row(c).hover.tw)
	for e in s.engines:   # the thrust factors as pre() will set them
		if bool(e.out): e.a = 0.0
	var tq := F.torque(c, s, tw)
	_check("F-TORQUE", tq.length() < 0.01, "net torque at hover thrust %s weight-m (|%.4f|, want < 0.01)" % [str(tq.snapped(Vector3.ONE * 0.0001)), tq.length()])
	var r0 := await _fly(c, [], 300)
	var roll1 := rad_to_deg(asin(clampf(float(r0[r0.size() - 1].xy), -1.0, 1.0)))
	var pit1 := rad_to_deg(asin(clampf(-float(r0[r0.size() - 1].zy), -1.0, 1.0)))
	_check("F-LEVEL", absf(roll1) < 0.5 and absf(pit1) < 0.5 and absf(_drop(r0)) < 0.5, "5 s hands off: roll %.2f deg, pitch %.2f deg, height change %.2f m" % [roll1, pit1, _drop(r0)])
	# the same path as F1 OFF (nothing hit), by the same keys
	var pa := await _path(true, false)
	FL.override["flightdmg_v67"] = false
	var pb := await _path(true, false)
	FL.override["flightdmg_v67"] = true
	var worst := 0.0
	for i in mini(pa.size(), pb.size()):
		worst = maxf(worst, (pa[i].pos as Vector3).distance_to(pb[i].pos))
	_check("F-SAME", pa.size() > 100 and pa.size() == pb.size() and worst == 0.0, "nothing hit: F1 on vs off, %d ticks, worst %.6f m" % [pa.size(), worst])


func arm_f_fade() -> void:
	# the ramp on a rear engine (a small share: the craft stays up the whole fade), the beat and the sink on a wing engine
	var cr := spawn(400.0)
	await _f(30)
	_kill(cr, "rear_r")
	var er := _eng(cr, "rear_r")
	var ar: Array = []
	rig.craft = cr
	for i in int((float(FL.value("fade_s", 4.0)) + 0.5) * 60.0):
		await physics_frame
		ar.append(float(er.a))
	rig.craft = null
	game.aircraft.erase(cr)
	cr.queue_free()
	var c := spawn(150.0)
	await _f(30)
	_kill(c, "wing_l")
	var e := _eng(c, "wing_l")
	var a: Array = []
	rig.craft = c
	var y0: float = c.global_position.y
	var fs := float(FL.value("fade_s", 4.0))
	var y1 := 0.0
	var bank1 := 0.0
	var st1 := ""
	for i in int((fs + 2.0) * 60.0):
		await physics_frame
		a.append(float(e.a))
		if i == 59:
			y1 = y0 - float(c.global_position.y)
			bank1 = _roll_deg(c)
			st1 = AirDmg.state(c)
	rig.craft = null
	var a1 := float(ar[59])
	var af := float(ar[mini(ar.size() - 1, int(fs * 60.0) + 1)])
	var mono := true
	for i in range(1, ar.size()):
		mono = mono and float(ar[i]) <= float(ar[i - 1]) + 0.0001
	_check("F-FADE-RAMP", a1 > 0.5 and a1 < 0.98 and af == 0.0 and mono, "thrust left after the blowout: %.2f at 1 s, %.2f at %.1f s, falling all the way %s" % [a1, af, fs, str(mono)])
	_check("F-FADE-BEAT", y1 < 1.0 and st1 == "ok", "1 s after the blowout: dropped %.2f m, bank %.1f deg, still flying (%s)" % [y1, bank1, st1])
	var drop := y0 - float(c.global_position.y)
	_check("F-FADE-SINK", drop > 2.0 and (_roll_deg(c) > 1.0 or AirDmg.state(c) != "ok"), "%.1f s later: dropped %.1f m, bank %.1f deg toward the dead (left) side, %s" % [fs + 2.0, drop, _roll_deg(c), AirDmg.state(c)])


func arm_f_repair() -> void:
	if control == "norepair":
		Eng.control_no_repair = true
	if control == "assist":
		Eng.control_assist = true
	var c := spawn(400.0)
	await _f(30)
	_kill(c, "wing_l")
	rig.craft = c
	RI.key(KEY_K, true)
	await _f(3)
	RI.key(KEY_K, false)
	var started := float(Eng.st(c).rep_t) > 0.0
	var cd := float(Eng.st(c).rep_cd)
	RI.key(KEY_SPACE, true)
	await _fly_fight(c, 320)
	RI.key(KEY_SPACE, false)
	rig.craft = c
	var e := _eng(c, "wing_l")
	# no assists: with the engine back, hands off, nothing levels the craft (the bank it was left in stays, give or take the damping)
	await _f(300)   # the spin the fight left decays first (roll damping 0.5/s)
	var b0 := _roll_deg(c)
	await _f(180)
	var b1 := _roll_deg(c)
	_check("F-NOASSIST", absf(b0) > 0.5 and absf(b1) > 0.7 * absf(b0), "repaired, hands off (after 5 s for the spin to die down) 3 s more: bank %.2f -> %.2f deg (nothing levels it)" % [b0, b1])
	_check("F-REPAIR-K", started and not bool(e.out) and float(e.a) == 1.0, "K: repair started %s, 5.3 s later WING L out=%s, thrust %.2f" % [str(started), str(e.out), float(e.a)])
	_kill(c, "rear_r")
	RI.key(KEY_K, true)
	await _f(3)
	RI.key(KEY_K, false)
	_check("F-REPAIR-AGAIN", float(Eng.st(c).rep_t) == 0.0 and bool(_eng(c, "rear_r").out), "K again: refused, REAR R still out")
	rig.craft = null
	_check("F-REPAIR-RECHARGE", absf(cd - 210.0) < 0.1, "recharge %.1f s (3.5 min)" % cd)


func _spawn_bombard(height: float) -> CharacterBody3D:
	var tun: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://fps/data/tuning.json"))
	var t: Dictionary = tun["longsword"]
	if not ResourceLoader.exists(String(t.get("model", ""))):
		t["model"] = tuning.pelican.model
	if t.has("collisionData") and not FileAccess.file_exists(String(t.collisionData)):
		t.erase("collisionData")   # no art: the controller's own hull boxes stand in
		notes.append("Bombard: stand-in hull")
	var save: Dictionary = tuning.pelican
	tuning.pelican = t
	var c := spawn(height)
	tuning.pelican = save
	return c


## where the nose ended, in the frame the run started in (so two runs from different poses compare)
func _nose_rel(rec: Array) -> Vector3:
	return ((rec[0].xf as Transform3D).basis.inverse() * -(rec[rec.size() - 1].xf as Transform3D).basis.z).normalized()


## the same input on an intact craft of the same kind: how far the damaged one's nose ended from the intact one's (deg)
func _ref_nose(bombard: bool, look: float) -> Vector3:
	var r := _spawn_bombard(1500.0) if bombard else spawn(1500.0)
	to_flight(r, 70.0 if bombard else 60.0)
	await _f(5)
	r.throttle = 1.0
	await _fly(r, [KEY_W], 60, 0.0)
	var rec := await _fly(r, [KEY_W], 240, look)
	game.aircraft.erase(r)
	r.queue_free()
	return _nose_rel(rec)


func arm_f_twoeng() -> void:
	var c := _spawn_bombard(1500.0)
	var r := Eng.row(c)
	var n := (r.get("engines", []) as Array).size()
	_check("F-TWO-ROW", Eng.has(c) and n == 2 and bool(r.get("auto", false)), "Bombard: %d engines from its own sockets (auto row %s)" % [n, str(r.get("auto", false))])
	to_flight(c, 70.0)
	await _f(5)
	c.throttle = 1.0
	if Eng.has(c):
		var e0: Dictionary = Eng.st(c).engines[0]
		var p: Vector3 = e0.pos
		var hit := _ray_shape(c, p + Vector3(0, 30, 0), p - Vector3(0, 5, 0))
		for i in 40:
			round_on(c, 400.0, int(hit.shape))
			if bool(e0.out):
				break
	var left := Eng.has(c) and (Eng.st(c).engines[0].pos as Vector3).x < 0.0
	if OS.has_environment("ENG_DEBUG") and Eng.has(c):
		print("bombard e0 out=%s a=%.2f pos %s" % [str(Eng.st(c).engines[0].out), float(Eng.st(c).engines[0].a), str(Eng.st(c).engines[0].pos)])
	await _fly(c, [KEY_W], int(float(FL.value("fade_s", 4.0)) * 60.0), 12.0 if left else -12.0)   # the engine burns down (full opposite yaw throughout)
	if OS.has_environment("ENG_DEBUG"):
		var rh := await _fly(c, [KEY_W], 120)
		print("bombard hands off 2 s: %.1f deg, ff %s" % [_heading_change(rh), str(c.get("ff") != null)])
	var rec := await _fly(c, [KEY_W], 240, 12.0 if left else -12.0)   # then 4 s more, full yaw away from the dead side
	if OS.has_environment("ENG_DEBUG") and Eng.has(c):
		print("bombard yaw_m %.3f pull %.3f state %s mode %s fs %s" % [float(Eng.st(c).yaw_m), float(Eng.st(c).pull_yaw), AirDmg.state(c), String(Eng.st(c).mode), String(c.flight_state)])
	var turn := rad_to_deg(_nose_rel(rec).angle_to(await _ref_nose(true, 12.0 if left else -12.0)))
	var bank := rad_to_deg(asin(clampf(float(rec[rec.size() - 1].xy), -1.0, 1.0)))
	_check("F-TWO-SPIRAL", turn > 30.0, "one of two out (burnt down), full opposite yaw for 4 s: the nose ended %.0f deg off where an intact Bombard's did with the same input, bank %.0f deg (the spiral: yaw toward the dead side rolls the dead wing down)" % [turn, bank])
	# the Drawbridge, one of four out: the same full opposite yaw holds it
	var d := spawn(1500.0)
	to_flight(d, 60.0)
	await _f(5)
	d.throttle = 1.0
	_kill(d, "wing_l")
	await _fly(d, [KEY_W], int(float(FL.value("fade_s", 4.0)) * 60.0), 12.0)
	var rec2 := await _fly(d, [KEY_W], 240, 12.0)
	var turn2 := rad_to_deg(_nose_rel(rec2).angle_to(await _ref_nose(false, 12.0)))
	_check("F-FOUR-HOLDS", turn2 < 0.75 * absf(turn), "Drawbridge, one wing engine of four out (burnt down), full opposite yaw 4 s: %.0f deg off the intact path, against the Bombard's %.0f (four engines: more controllable; want under 3/4 of it)" % [turn2, absf(turn)])


func arm_f_hullfx() -> void:
	var c := spawn(300.0)
	await _f(5)
	var cr := AirDmg.st(c)
	var n0 := int(c.get_meta("fdmg_fx_n", 0))
	await _fly(c, [], 60)
	var n_whole := int(c.get_meta("fdmg_fx_n", 0)) - n0
	cr.hp = float(cr.max) * 0.5
	if control == "nohullfx":
		FL.override["hull_fx"] = {"smoke_frac": 0.0, "heavy_frac": 0.0}
	await _fly(c, [], 120)
	var n_smoke := int(c.get_meta("fdmg_fx_n", 0)) - n0 - n_whole
	cr.hp = float(cr.max) * 0.25
	await _fly(c, [], 120)
	var n_heavy := int(c.get_meta("fdmg_fx_n", 0)) - n0 - n_whole - n_smoke
	_check("F-HULLFX-WHOLE", n_whole == 0, "whole hull: %d smoke puffs in 1 s" % n_whole)
	_check("F-HULLFX-SMOKE", n_smoke >= 8, "50 %% hull: %d smoke puffs in 2 s" % n_smoke)
	_check("F-HULLFX-HEAVY", n_heavy > n_smoke, "25 %% hull: %d puffs in 2 s (black smoke, flame licks)" % n_heavy)


func arm_f_overlay() -> void:
	var c := spawn(300.0)
	await _fly(c, [], 10)
	var node: MeshInstance3D = c.get_node_or_null("FlightDmgOverlayV67")
	var surf := (node.mesh as ImmediateMesh).get_surface_count() if node != null else 0
	var lines := int(Eng.st(c).get("overlay_lines", 0))
	_check("F-OVERLAY", node != null and surf == 1 and lines == 3 + 2 * 4 + 1, "overlay %s, %d surface, %d lines (com cross 3, 4 thrust arrows + 4 lever arms, torque 1)" % [str(node != null), surf, lines])


# ---- V68 ENGDMG v2 ----------------------------------------------------------------------------------------------------------------------------------------------------
## three / f_three (Claude 2 handoff 9 Dec, item 1): WING L + REAR L + WING R shot out. F1 OFF (three): hover is Disabled within disable_after_s and never
## comes back, the crash path has it; in FLIGHT the speed falls to the thrust left. F1 ON (f_three): no lift rule (F1, no assists), so it sinks under
## 0.42 g even with Space held and is never Disabled for lift.          red: --control=nothrust (the engines keep their thrust: must FAIL)
func arm_three() -> void:
	if control == "nothrust":
		Eng.control_no_thrust = true
	var f1 := arm == "f_three"
	var c := spawn(300.0)
	await _f(30)
	_kill(c, "wing_l")
	_kill(c, "rear_l")
	_kill(c, "wing_r")
	if not f1:
		var r := await _fly(c, [], 420)
		_trace("three · WING L + REAR L + WING R out · hands off", r)
		var d := _first_down(r)
		var lim := (float(L_hv(c, "disable_after_s", 2.0)) + 1.0) * 60.0
		_check("THREE-DOWN", d >= 0 and d <= lim, "three out, hands off: Disabled at %.2f s (%s; want within %.1f s)" % [d / 60.0 if d >= 0 else -1.0, Eng.st(c).why_down, lim / 60.0])
		var back := false
		for i in range(maxi(d, 0), r.size()):
			if d >= 0 and String(r[i].state) == "ok":
				back = true
		_check("THREE-STAYS", d >= 0 and not back and AirDmg.state(c) != "ok", "never flying again after it went down (state now %s)" % AirDmg.state(c))
		var M = load("res://fps/v66/crash/mgr.gd")
		_check("THREE-CRASHPATH", d >= 0 and M.get_for(game, c) != null and String(AirDmg.st(c).jam) in ["left", "right"], "the V66 crash path has it: manager up, jam %s" % String(AirDmg.st(c).get("jam", "")))
		var cf := spawn(1500.0)
		to_flight(cf, 60.0)
		cf.throttle = 1.0
		await _f(5)
		var r0 := await _fly(cf, [KEY_W], 240)
		var v_full := float(r0[r0.size() - 1].speed)
		_kill(cf, "wing_l")
		_kill(cf, "rear_l")
		_kill(cf, "wing_r")
		var r1 := await _fly(cf, [KEY_W], 480)
		_trace("three · FLIGHT · three out", r1)
		var v3 := float(r1[r1.size() - 1].speed)
		_check("THREE-FLIGHT", v3 < 0.35 * v_full + 3.0 or AirDmg.state(cf) != "ok", "FLIGHT full throttle: %.1f m/s whole, %.1f m/s with three out (want <= %.1f: 20-30 %% thrust left) state %s" % [v_full, v3, 0.35 * v_full + 3.0, AirDmg.state(cf)])
	else:
		RI.key(KEY_SPACE, true)
		var r := await _fly(c, [], 480)
		RI.key(KEY_SPACE, false)
		_trace("f_three · three out · Space held", r)
		if OS.has_environment("ENG_DEBUG"):
			for i in range(0, r.size(), 20):
				print("t %.2f y %.2f vy %.2f xy %.3f st %s a %s lift %.3f eff %.3f" % [i / 60.0, (r[i].pos as Vector3).y, (r[i].vel as Vector3).y, float(r[i].xy), r[i].state, str(Eng.st(c).engines.map(func(e): return snappedf(e.a, 0.01))), float(Eng.st(c).f_lift), float(Eng.st(c).f_eff)])
		# F1 burns the dead engines down over fade_s (the Geonosis beat: Space still climbs while they fade); after that only the last engine pushes
		var fs := float(FL.value("fade_s", 4.0))
		var i1 := clampi(int((fs + 1.0) * 60.0), 0, r.size() - 1)
		var vy2 := float((r[i1].vel as Vector3).y)
		_check("THREE-F-SINK", vy2 < -5.0 and float((r[0].pos as Vector3).y - (r[r.size() - 1].pos as Vector3).y) > 10.0, "F1, three out, Space held: %.2f m/s at fade_s + 1 s (%.1f s), %.1f m lost in 8 s, lift left %.3f g" % [vy2, fs + 1.0, _drop(r), float(Eng.st(c).f_lift)])
		var mx := -INF
		for i in range(int((fs + 0.5) * 60.0), r.size()):
			mx = maxf(mx, float((r[i].vel as Vector3).y))
		_check("THREE-F-NOCLIMB", mx < 0.0, "never climbing once the fade is done (highest vertical speed %.2f m/s after %.1f s)" % [mx, fs + 0.5])
		var lift_down := String(Eng.st(c).why_down) == "too little lift"
		_check("THREE-F-STAYS-OK", not lift_down, "F1 has no lift rule: %s (why %s)" % [AirDmg.state(c), Eng.st(c).why_down])


func L_hv(c, key: String, d: float) -> float:
	return EL.mode_num(Eng.row(c), "hover", key, d)


func _press_k(c) -> void:
	rig.craft = c
	RI.key(KEY_K, true)
	await _f(3)
	RI.key(KEY_K, false)


## The first record index at or after `from` whose state is `want`, or -1.
func _first_state(rec: Array, from: int, want: String) -> int:
	for i in range(maxi(from, 0), rec.size()):
		if String(rec[i].state) == want:
			return i
	return -1


## recover / f_recover (Costa 9 Dec 11:54Z): a repair that finishes while the craft is going down gives the stick back; physics decides.
##   A  all four out (Disabled), K pressed while going down: the repair runs, the engine is back in 5 s and the craft is "ok" again with its pod on;
##      with one engine (0.42 g) nothing holds it up: one second later it is sinking faster.
##   B  (recover, F1 OFF) WING L + REAR R: Disabled for too little lift; K, Space held: WING L back = 1.12 g, the pilot arrests the sink.
##      (f_recover, F1 ON) WING L + REAR L: rolled over and Disabled; WING L back while still rolled past the upset line = straight back down.
##   red: --control=norecover (K does nothing while going down: REC-START, REC-BACK must FAIL)
func arm_recover() -> void:
	var f1 := arm == "f_recover"
	var c := spawn(600.0)
	await _f(30)
	for id in ["wing_l", "rear_l", "wing_r", "rear_r"]:
		_kill(c, id)
	var r0 := await _fly(c, [], 30)
	var was_down := AirDmg.state(c) == "disabled"
	await _press_k(c)
	var started := was_down and float(Eng.st(c).rep_t) > 0.0
	_check("REC-START", started, "all four out: %s (%s); K while going down: repair %s" % [AirDmg.state(c), Eng.st(c).why_down, "running" if started else "refused"])
	var r1 := await _fly(c, [], 360)
	_trace("recover · all out · K while going down", r1)
	var ib := _first_state(r1, 0, "ok")
	_check("REC-BACK", ib >= 0 and ib <= 330 and int(AirDmg.st(c).get("recovered_n", 0)) >= 1, "flying again %.2f s after K (recovered %d time(s), %d engine(s) back)" % [(ib + 3) / 60.0 if ib >= 0 else -1.0, int(AirDmg.st(c).get("recovered_n", 0)), Eng.st(c).engines.filter(func(e): return not e.out).size()])
	_check("REC-POD", String(AirDmg.st(c).get("why", "")).begins_with("eng2_"), "the shot-out pod stays on while it can still come back (disable zone %s)" % String(AirDmg.st(c).get("why", "")))
	if ib >= 0 and ib + 60 < r1.size():
		var v0 := float((r1[ib].vel as Vector3).y)
		var v1 := float((r1[ib + 60].vel as Vector3).y)
		_check("REC-NOLIFT", v1 < v0 + 0.5, "one engine (%.2f g): vertical speed %.2f -> %.2f m/s one second after it came back (nothing holds it up)" % [float(Eng.st(c).f_lift), v0, v1])
	else:
		_check("REC-NOLIFT", false, "never came back")
	# B: down with lift to come back to: F1 OFF WING L + REAR R (Disabled for too little lift); F1 ON WING L + REAR L (no lift rule there: rolled over)
	var c2 := spawn(600.0)
	await _f(30)
	_kill(c2, "wing_l")
	_kill(c2, "rear_l" if f1 else "rear_r")
	rig.rec.clear()
	rig.craft = c2
	for k in 600:
		await physics_frame
		if AirDmg.state(c2) != "ok":
			break
	await _f(30)
	rig.craft = null
	var down_why := String(Eng.st(c2).why_down)
	var was2 := AirDmg.state(c2)
	await _press_k(c2)
	RI.key(KEY_SPACE, true)
	var r2 := await _fly_fight_any(c2, 480)
	RI.key(KEY_SPACE, false)
	_trace("recover · B · K + Space + fighting the bank", r2)
	var i2 := _first_state(r2, 0, "ok")
	var vmax := -INF
	var v_at := 0.0
	if i2 >= 0:
		v_at = float((r2[i2].vel as Vector3).y)
		for i in range(i2, r2.size()):
			vmax = maxf(vmax, float((r2[i].vel as Vector3).y))
	if OS.has_environment("ENG_DEBUG"):
		print("B engines ", Eng.st(c2).engines.map(func(e): return "%s out=%s a=%.2f hp=%.0f" % [e.id, e.out, e.a, e.hp]), " events ", Eng.st(c2).events.map(func(e): return "%s@%.2f" % [e.what, e.t]))
		for i in range(0, r2.size(), (3 if OS.has_environment("ENG_FINE") else 30)):
			print("t %.2f y %.1f vy %.2f xy %.3f zy %.3f yy %.3f st %s" % [i / 60.0, (r2[i].pos as Vector3).y, (r2[i].vel as Vector3).y, float(r2[i].xy), float(r2[i].zy), float((r2[i].xf as Transform3D).basis.y.y), r2[i].state])
	if f1:   # F1: no single engine lifts 1 g (wings 0.458 x 1.4 = 0.64 g), and this one came back rolled over: physics puts it straight back down
		var ev: Array = (Eng.st(c2).events as Array).filter(func(e): return String(e.what) == "recovered" or String(e.what).begins_with("down:"))
		var t_rec := -1.0
		var t_again := -1.0
		for e in ev:
			if String(e.what) == "recovered" and t_rec < 0.0:
				t_rec = float(e.t)
			elif t_rec >= 0.0 and t_again < 0.0 and String(e.what).begins_with("down:"):
				t_again = float(e.t)
		_check("REC-UPSET", was2 == "disabled" and t_rec >= 0.0 and t_again >= 0.0 and t_again - t_rec <= 0.5, "WING L + REAR L (%s), K: the stick came back (t %.2f s) with the hull rolled over, and it was down again %.2f s later (nothing rights it)" % [down_why, t_rec, t_again - t_rec if t_again >= 0.0 else -1.0])
		return
	_check("REC-CLIMB", was2 == "disabled" and i2 >= 0 and vmax > v_at + 2.0, "%s (%s), K, Space held, fighting the bank: back at %.2f s at %.2f m/s, then best %.2f m/s (%.2f g: the pilot arrests the sink); now %s" % ["WING L + REAR L" if f1 else "WING L + REAR R", down_why, i2 / 60.0, v_at, vmax, float(Eng.st(c2).f_lift), AirDmg.state(c2)])


## _fly_fight that keeps flying while the craft is Disabled (the recover arms press K mid-fall and wait for the stick to come back).
func _fly_fight_any(c, frames: int, dead_deg := 2.0) -> Array:
	rig.rec.clear()
	rig.craft = c
	var lim := sin(deg_to_rad(dead_deg))
	var held := 0
	for i in frames:
		var xy: float = c.global_basis.x.y
		var want := 0 if AirDmg.state(c) != "ok" else (1 if xy > lim else (-1 if xy < -lim else 0))
		if want != held:
			RI.key(KEY_D, want == 1)
			RI.key(KEY_A, want == -1)
			held = want
		await physics_frame
		if not is_instance_valid(c) or AirDmg.down(c):
			break
	RI.key(KEY_D, false)
	RI.key(KEY_A, false)
	rig.craft = null
	return rig.rec.duplicate()


## immune (standing rule: nothing is immune to damage).
##   IMM-DEADPOD     a round on an engine that is already out: the hull takes all of it (same as a hull round), not half.
##   IMM-REPAIR-HIT  a round on the engine while it is being repaired: it comes back short of whole by that round.
##   IMM-REPAIR-FAIL rounds worth its whole health while it is being repaired: the repair fails, the engine stays out.
##   red: --control=immune (the old rules: the dead pod soaks half, the engine under repair comes back whole)
func arm_immune() -> void:
	var c := spawn(400.0)
	await _f(30)
	var hull_shape := int(_ray_shape(c, RAYS.hull[0], RAYS.hull[1]).shape)
	var h0 := float(AirDmg.st(c).hp)
	round_on(c, 100.0, hull_shape)
	var ref := h0 - float(AirDmg.st(c).hp)
	_kill(c, "rear_r")
	var pod := int(_ray_shape(c, RAYS.rear_r[0], RAYS.rear_r[1]).shape)
	var h1 := float(AirDmg.st(c).hp)
	round_on(c, 100.0, pod)
	var dp := h1 - float(AirDmg.st(c).hp)
	_check("IMM-DEADPOD", ref > 0.0 and absf(dp - ref) < 0.01 * ref + 0.01, "the same round: hull %.1f off on the body, %.1f off through the dead REAR R pod" % [ref, dp])
	var wl := int(_ray_shape(c, RAYS.wing_l[0], RAYS.wing_l[1]).shape)
	await _press_k(c)   # repairs REAR R (the only one out)
	var r0 := await _fly(c, [], 60)
	round_on(c, 100.0, pod)
	var hurt_take := float(_eng(c, "rear_r").get("rep_hurt", 0.0))
	var r1 := await _fly(c, [], 280)
	var e := _eng(c, "rear_r")
	_check("IMM-REPAIR-HIT", not bool(e.out) and float(e.hp) < float(e.max) - 0.5 and float(e.hp) > 0.0, "a round on REAR R during its repair (%.0f counted): back at %.0f / %.0f hp" % [hurt_take, float(e.hp), float(e.max)])
	var c2 := spawn(400.0)
	await _f(30)
	_kill(c2, "rear_r")
	await _press_k(c2)
	await _fly(c2, [], 60)
	var pod2 := int(_ray_shape(c2, RAYS.rear_r[0], RAYS.rear_r[1]).shape)
	for i in 8:
		round_on(c2, 400.0, pod2)
	await _fly(c2, [], 280)
	var e2 := _eng(c2, "rear_r")
	_check("IMM-REPAIR-FAIL", bool(e2.out) and (Eng.st(c2).events as Array).any(func(x): return String(x.what).begins_with("repair_failed")), "rounds worth %.0f hp on REAR R during its repair: still out %s" % [float(e2.get("rep_hurt", 0.0)), str(e2.out)])


## grounded (V68 DSGROUND, dsground_v68; PC 9 Dec): a HOVER craft keeps flight_state "parked" in the air (only the FLIGHT tick moves it), and the V66 dead
## stick read that as "disabled while parked". Set as the game leaves it (setup), all four engines out at 40 m:
##   GROUND-FLAG   the dead stick does not mark it grounded
##   GROUND-TOUCH  its touchdown is judged (belly / hard / fatal), not the grounded blow-up
##   red: --control=oldground (the V66 rule: both FAIL)
func arm_grounded() -> void:
	var c := spawn(40.0)
	await _f(30)
	c.flight_state = "parked"   # SETUP: what HOVER mode leaves it as in the game (PC log: "flight_state parked" at 242 m)
	for id in ["wing_l", "rear_l", "wing_r", "rear_r"]:
		_kill(c, id)
	var r := await _fly(c, [], 10)
	var g := bool(AirDmg.st(c).get("ds_grounded", true))
	_check("GROUND-FLAG", AirDmg.state(c) == "disabled" and not g, "Disabled at %.0f m AGL in HOVER (flight_state parked): grounded %s" % [c.global_position.y, str(g)])
	rig.craft = c
	for i in 900:
		await physics_frame
		if AirDmg.state(c) in ["down", "gone"]:
			break
	rig.craft = null
	var t: Dictionary = AirDmg.st(c).get("touch", {})
	var o := String(t.get("outcome", "none"))
	_check("GROUND-TOUCH", o != "none" and o != "grounded", "touchdown outcome %s (sink %.1f m/s), state %s" % [o, float(t.get("sink", -1.0)), AirDmg.state(c)])
