## AMALAIR gauge (amalair_v68; cloud thread 8 Dec 2026, WRITTEN NOT RUN: Claude 1 runs it on the PC). Fiction: a video game. Test code only.
## Ruling 4 Dec: Amalgam units, infantry included, shoot at aircraft in range.
##   godot --headless --fixed-fps 60 --path . -s res://tests/v68amalair/amalair.gd [-- --control=off|nosight|nolead|chase] [--verbose]
##   The switch is forced ON here (REACH_AMALAIR_V68=on) and aggro_air_v66 forced OFF (this switch alone must do it), except --control=off.
## FIXTURES (not what is tested): the player is seated in a parked craft with possession.enter (no walk to the door), the craft is flown on a
## scripted straight pass (pose + velocity set every physics frame, the survival ship pilot's way), 4 Amalgam soldiers are spawned under it, and a
## second craft stands in for a Marine-flown one through amalair.test_team. v2: the squad gets a HOLD order (squad mind) so only craft-driven
## moves count, and it stands clear of the parked craft rows.
## Gates:
##   SEE   a fixture soldier holds a line-of-sight belief on the player (id -1000) during the pass        (red: off, nosight)
##   HIT   the player's craft takes >= 1 hit from the pass                                                   (red: off, nosight)
##   LEAD  bolt guns aiming at the craft aim ahead of it along its velocity: mean > LEAD_M (5 m)           (red: nolead)
##   HOLD  no soldier whose target is a craft walks toward it: per soldier, the metres he moved toward the craft's ground point
##         while his target was that craft stay <= CHASE_M (6 m). Cover hops and squad orders elsewhere don't count.   (red: chase)
## v2 (10 Dec): HOLD was "the most any soldier moved" (27.5 m on and chase alike, PC 9 Dec): the fixture squad has no goal, so its leapfrog and the
## advancing hop walked to the craft, a feature bug v2 fixes, but the gauge could not tell a chase from any other move. LEAD bar 1 -> 5 m (nolead read 1.49).
##   QUIET with the craft parked 400 m out (past every air range) no new hits and no fresh sighting in 6 s
##   NPC   the stand-in Marine craft hovering over them becomes a target (id >= AIR_BASE) and takes >= 1 hit  (red: off)
extends SceneTree

var game
var ctl := ""
var fails := 0
var verbose := false
var amal: Script          # held for the run (a script nobody holds is freed and its statics lost)
var airdmg: Script
const CHASE_M := 6.0     ## v2: metres walked toward the craft while targeting it
const LEAD_M := 5.0      ## v2: on reads ~15 m, nolead ~1.5 m


func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--control="):
			ctl = a.substr(10)
		if a == "--verbose":
			verbose = true
	var menu = JSON.parse_string(FileAccess.get_file_as_string("res://data/ui/tests_menu_v59.json"))
	var env := _row_env(menu, "v66_desert_play_medium")
	for k in env:
		if OS.get_environment(k) == "":
			OS.set_environment(k, str(env[k]))
	OS.set_environment("REACH_DESERT_ARM", "nowaves")
	OS.set_environment("REACH_AGGRO_AIR_V66", "off")
	OS.set_environment("REACH_AMALAIR_V68", "off" if ctl == "off" else "on")
	OS.set_environment("REACH_AMALAIR_CONTROL", ctl if ctl in ["nosight", "nolead", "chase"] else "")
	amal = load("res://fps/v68/amalair/amalair.gd")
	amal.reset()
	airdmg = load("res://fps/v66/crash/airdmg.gd")
	print("AMAL setup: control '%s' on %s" % [ctl, str(amal.on())])
	root.size = Vector2i(1280, 720)
	game = (load("res://fps/scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(game)
	create_timer(600.0).timeout.connect(func():
		print("AMAL: FAIL (watchdog)")
		quit(3))
	_run.call_deferred()


func _row_env(o, id: String) -> Dictionary:
	if o is Dictionary:
		if String(o.get("id", "")) == id:
			return o.get("env", {})
		for v in o.values():
			var r := _row_env(v, id)
			if not r.is_empty():
				return r
	elif o is Array:
		for v in o:
			var r := _row_env(v, id)
			if not r.is_empty():
				return r
	return {}


func _frames(n: int) -> void:
	for i in n:
		await physics_frame


func _check(name: String, ok: bool, why: String) -> void:
	if not ok:
		fails += 1
	print("AMAL %s: %s  %s" % [name, "PASS" if ok else "FAIL", why])


func _hits(c) -> int:
	return int(airdmg.st(c).hits) if airdmg.is_craft(c) else 0


## FIXTURE: hold the craft on a scripted pose (the survival ship pilot's way) with the path's velocity
func _pose(c, p: Vector3, v: Vector3) -> void:
	if c.get("inspection_frozen") != null:
		c.inspection_frozen = true
	var yaw: float = atan2(-v.x, -v.z) if v.length() > 0.1 else float(c.rotation.y)
	c.global_transform = Transform3D(Basis(Vector3.UP, yaw), p)
	c.velocity = v


## HOLD (v2): add each soldier's step toward the craft's ground point, on frames his target is that craft (tid -1000 = the player's craft,
## tid -1 = any NPC craft proxy). A step away or sideways adds nothing.
func _chase_step(foes: Array, acc: Dictionary, last: Dictionary, tid: int, craft_p: Vector3) -> void:
	for f in foes:
		if not is_instance_valid(f) or not f.alive or f.brain == null:
			continue
		var p: Vector3 = (f as Node3D).global_position
		var step: Vector3 = p - last[f]
		last[f] = p
		var t: int = int(f.brain.target_id)
		var on_craft: bool = t == tid if tid != -1 else t >= int(amal.AIR_BASE)
		if not on_craft:
			continue
		var to: Vector3 = craft_p - p
		to.y = 0.0
		step.y = 0.0
		if to.length() > 0.1:
			acc[f] = float(acc[f]) + maxf(0.0, step.dot(to.normalized()))


func _run() -> void:
	await _frames(240)
	load("res://tests/v66common/unpause_v66.gd").unpause(game)
	paused = false
	await _frames(10)
	var crafts: Array = []
	for c in game.aircraft:
		if is_instance_valid(c) and airdmg.is_craft(c) and not airdmg.down(c) and (c as Node3D).visible:
			crafts.append(c)
	if crafts.size() < 2:
		_check("SETUP", false, "need 2 craft in game.aircraft, found %d" % crafts.size())
		quit(1)
		return
	var A = crafts[0]
	var B = crafts[1]
	var dir = game.soldiers
	var entered: bool = game.possession.enter(A, false)
	await _frames(5)
	print("AMAL craft A %s (%s) entered %s mode %s; craft B %s" % [A.name, String(A.get("actor_id")), str(entered), game.possession.mode, B.name])
	if not entered or String(game.possession.mode) != "DROPSHIP":
		_check("SETUP", false, "player not seated in craft A")
		quit(1)
		return
	# FIXTURE: 4 Amalgam soldiers 60 m east and 60 m north of the craft's pad, out on open ground.
	# v2: was 60 m east only, 25 m from the parked Longsword: a stray bolt disabled it and it skidded into the squad at 73 m/s (crash mgr _crush)
	var base: Vector3 = A.global_position + Vector3(60.0, 0.0, 60.0)
	var foes: Array = []
	var guns := [["cov_elite", "plasma_rifle"], ["cov_elite", "carbine"], ["cov_jackal", "carbine"], ["cov_grunt", "plasma_rifle"]]
	for i in guns.size():
		var p: Vector3 = base + Vector3(float(i % 2) * 4.0, 0.0, float(i / 2) * 4.0)
		foes.append(dir.spawn(guns[i][0], guns[i][1], Vector3(p.x, 0.05, p.z), 0.0, "amal_fixture", i == 0))
	await _frames(2)
	# FIXTURE (v2): the squad is told to hold where it stands (a person's HOLD through the squad mind's door), so its own march to the base
	# (72 m with the switch off) is not read as a chase. A HOLD still shifts toward what the squad knows (hold_shift_m) and the brain's
	# own advance/regain/hop still run, so a craft that pulls the squad shows up in HOLD.
	var mind = load("res://fps/v59/squadmind/mind.gd").of(dir)
	var ord := "no squad mind"
	if mind != null and mind.sb.has("amal_fixture"):
		ord = mind.apply_order("amal_fixture", "HOLD", base, "gm", "amalair gauge: hold here")
		ord = "ok" if ord == "" else ord
	print("AMAL fixture hold order: %s" % ord)
	await _frames(28)
	var start: Dictionary = {}
	for f in foes:
		start[f] = (f as Node3D).global_position
	var ground_y: float = (foes[0] as Node3D).global_position.y
	# PASS: 45 m up, 40 m to the side of the squad, 22 m/s, 18 s (396 m), centred on them
	var vel := Vector3(22.0, 0.0, 0.0)
	var p0: Vector3 = Vector3(base.x - 198.0, ground_y + 45.0, base.z + 40.0)
	var h0: int = _hits(A)
	var los0 := int(dir.stats.los_rays)
	var seen_frames := 0
	var lead_sum := 0.0
	var lead_n := 0
	var frames := 18 * 60
	var chase: Dictionary = {}
	var last: Dictionary = {}
	for f in foes:
		chase[f] = 0.0
		last[f] = (f as Node3D).global_position
	for i in frames:
		_pose(A, p0 + vel * (float(i) / 60.0), vel)
		await physics_frame
		var cp: Vector3 = dir.player_proxy.chest_pos()
		_chase_step(foes, chase, last, -1000, cp)
		for f in foes:
			if not is_instance_valid(f) or not f.alive or f.brain == null:
				continue
			var bel: Dictionary = f.brain.beliefs.get(-1000, {})
			if bool(bel.get("los", false)):
				seen_frames += 1
			if int(f.brain.target_id) == -1000 and f.weapon.kind() == "bolt" and bool(f.aim_valid):
				lead_sum += (f.aim_target - cp).dot(vel.normalized())
				lead_n += 1
		if verbose and i % 60 == 0:
			print("AMAL t %ds hits %d seen %d stats %s" % [i / 60, _hits(A) - h0, seen_frames, str(amal.stats)])
	var pass_hits: int = _hits(A) - h0
	var dead := 0
	for f in foes:
		if not is_instance_valid(f) or not f.alive:
			dead += 1
	print("AMAL info: fixture soldiers dead after the pass: %d of %d (nothing in the fixture shoots them; > 0 = a fixture problem)" % [dead, foes.size()])
	var rays_per_tick: float = float(int(dir.stats.los_rays) - los0) / float(frames)
	var moved_max := 0.0
	var chase_max := 0.0
	for f in foes:
		chase_max = maxf(chase_max, float(chase[f]))
		if is_instance_valid(f) and f.alive:
			var dv: Vector3 = (f as Node3D).global_position - start[f]
			moved_max = maxf(moved_max, Vector2(dv.x, dv.z).length())
	_check("SEE", seen_frames > 0, "soldier-frames with sight of the player's craft: %d" % seen_frames)
	_check("HIT", pass_hits >= 1, "hits on the player's craft in the 18 s pass: %d" % pass_hits)
	var lead_m: float = lead_sum / float(lead_n) if lead_n > 0 else 0.0
	_check("LEAD", lead_n > 0 and lead_m > LEAD_M, "bolt aim ahead of the craft along its velocity: mean %.2f m over %d samples (want > %.0f)" % [lead_m, lead_n, LEAD_M])
	_check("HOLD", chase_max <= CHASE_M, "the most any soldier walked toward the craft while targeting it: %.1f m (want <= %.0f); info: most moved at all %.1f m" % [chase_max, CHASE_M, moved_max])
	# QUIET: parked 400 m out, past every air range (carbine 175 m)
	var far: Vector3 = Vector3(base.x - 400.0, ground_y + 45.0, base.z)
	for i in 60:
		_pose(A, far, Vector3.ZERO)
		await physics_frame
	var h1: int = _hits(A)
	var fresh := 0
	for i in 6 * 60:
		_pose(A, far, Vector3.ZERO)
		await physics_frame
		for f in foes:
			if is_instance_valid(f) and f.alive and f.brain != null and bool(f.brain.beliefs.get(-1000, {}).get("los", false)):
				fresh += 1
	_check("QUIET", _hits(A) == h1 and fresh == 0, "400 m out: new hits %d, soldier-frames with sight %d (want 0, 0)" % [_hits(A) - h1, fresh])
	# NPC: craft B stands in for a Marine-flown craft, hovering 50 m over the squad
	amal.test_team[B.get_instance_id()] = "unsc"
	var hb0: int = _hits(B)
	var npc_target := false
	var hover: Vector3 = Vector3(base.x, ground_y + 50.0, base.z + 20.0)
	var nchase: Dictionary = {}
	var nlast: Dictionary = {}
	for f in foes:
		nchase[f] = 0.0
		nlast[f] = (f as Node3D).global_position if is_instance_valid(f) else Vector3.ZERO
	for i in 10 * 60:
		_pose(A, far, Vector3.ZERO)
		_pose(B, hover + Vector3(sin(float(i) / 60.0) * 3.0, 0.0, 0.0), Vector3(cos(float(i) / 60.0) * 3.0, 0.0, 0.0))
		await physics_frame
		_chase_step(foes, nchase, nlast, -1, (B as Node3D).global_position)
		for f in foes:
			if is_instance_valid(f) and f.alive and f.brain != null and int(f.brain.target_id) >= int(amal.AIR_BASE):
				npc_target = true
	_check("NPC", npc_target and _hits(B) - hb0 >= 1, "Marine craft picked as a target: %s; hits on it in 10 s: %d" % [str(npc_target), _hits(B) - hb0])
	var nchase_max := 0.0
	for f in foes:
		nchase_max = maxf(nchase_max, float(nchase[f]))
	print("AMAL info: NPC hover, most walked toward the Marine craft while targeting it %.1f m" % nchase_max)
	print("AMAL info: sight rays a tick during the pass %.2f; amalair stats %s" % [rays_per_tick, str(amal.stats)])
	print("AMAL: %s (%d)" % ["PASS" if fails == 0 else "FAIL", fails])
	quit(0 if fails == 0 else 1)
