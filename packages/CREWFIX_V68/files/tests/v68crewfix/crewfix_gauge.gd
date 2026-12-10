## V68 CREWFIX gauge (Costa 10 Dec 12:03Z, V68_2 in the Bull). Real desert, real Bull (scorpion), the player in the driver's seat. Test code only. Fiction: a video game.
##   KILL  (killcredit_v68): a kill by each of the player's vehicle weapons gives the kill sound/marker and counts toward medals:
##         K-SHELL the real main-gun impact (vehicle_v58._detonate -> shellkill "tank_shell") killing TWO Grunts = 2 credited kills + double_kill medal;
##         K-COAX the real coax round (_fire2 -> player_hit, the control that worked before); K-RAM, K-BLAST (vehicle_blast), K-GREN (grenade_frag), K-CRAFT
##         (craft_bolt) through Soldier.take_damage with shooter -1000; K-NOT: base_heavy_gun and a Marine's round are NOT the player's.
##   RIDE  (riderfire_v68): four Marines on the tread pads, Grunts on all sides, 12 s: every rider fires (shots > 0); none of their rounds stop on the Bull.
##   GUN   (tankgunner_v68): the Bull has a gunner seat; a Marine in it works the MG (his shots > 0, hits > 0); the driver's RMB no longer fires the MG.
## Env CFX_PART = kill|ride|gun|all (default all). Reds: REACH_KILLCREDIT_V68=off or REACH_CREWFIX_CONTROL=nocredit (KILL fails), =ownhull (RIDE fails),
## REACH_TANKGUNNER_V68=off or =drivermg (GUN fails). Prints "CREWFIX PASS" / "CREWFIX FAIL".
extends SceneTree

const Terrain := preload("res://sim/v66/desert/terrain.gd")
const SITE := Vector2(2600.0, 2200.0)
var game
var v = null
var fails := 0
var lines: Array = []
var watch: Array = []
var shots := {}
var seen_ev := {}
var stuck_on_hull := 0
var part := "all"
var watch_nodes: Array = []
var fil := {}
var trig := {}


func _initialize() -> void:
	part = OS.get_environment("CFX_PART").to_lower() if OS.get_environment("CFX_PART") != "" else "all"
	var menu = JSON.parse_string(FileAccess.get_file_as_string("res://data/ui/tests_menu_v59.json"))
	var env := _row_env(menu, "v66_desert_play_medium")
	for k in env:
		if OS.get_environment(k) == "":
			OS.set_environment(k, str(env[k]))
	OS.set_environment("REACH_DESERT_ARM", "nowaves")
	game = (load("res://fps/scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(game)
	create_timer(700.0, true, false, true).timeout.connect(func():
		print("CREWFIX FAIL (watchdog)")
		quit(3))
	physics_frame.connect(_hold)
	_run.call_deferred()


func _row_env(o, id: String) -> Dictionary:
	if o is Dictionary:
		if String(o.get("id", "")) == id:
			return o.get("env", {})
		for x in o.values():
			var r := _row_env(x, id)
			if not r.is_empty():
				return r
	elif o is Array:
		for x in o:
			var r := _row_env(x, id)
			if not r.is_empty():
				return r
	return {}


func _frames(n: int) -> void:
	for i in n:
		await physics_frame


func _hold() -> void:
	if game != null and game.get("vitals") != null and game.vitals.health > 0.0:
		game.vitals.health = maxf(game.vitals.health, 100.0)
	if game == null or game.get("soldiers") == null:
		return
	for ev in game.soldiers.shot_events:
		var key := "%s_%s_%s" % [str(ev[0]), str(ev[3]), str(ev[1])]
		if seen_ev.has(key):
			continue
		seen_ev[key] = true
		var sid := int(ev[3])
		if watch.has(sid):
			shots[sid] = int(shots.get(sid, 0)) + 1
	_sample()


func _sample() -> void:
	for m in watch_nodes:
		if is_instance_valid(m):
			if bool(m.get("friend_in_line_now")):
				fil[m.id] = int(fil.get(m.id, 0)) + 1
			if bool(m.trigger):
				trig[m.id] = int(trig.get(m.id, 0)) + 1


func _row(name: String, ok: bool, info: String) -> void:
	if not ok:
		fails += 1
	lines.append("%s %s | %s" % [name, "PASS" if ok else "FAIL", info])
	print("CREWFIX %s %s | %s" % [name, "PASS" if ok else "FAIL", info])


func _run() -> void:
	await _frames(240)
	var WS = load("res://fps/v66/preload/warmsweep.gd")
	var tw := Time.get_ticks_msec()
	while Time.get_ticks_msec() - tw < 90000 and not bool(WS.done) and (WS.inst != null or Time.get_ticks_msec() - tw < 8000):
		await _frames(10)
	await _frames(60)
	load("res://tests/v66common/unpause_v66.gd").unpause(game)
	paused = false
	await _frames(10)
	var L = load("res://fps/v68/crewfix/loader.gd")
	print("CREWFIX setup: killcredit %s riderfire %s tankgunner %s control '%s' part %s" % [L.flag("killcredit_v68"), L.flag("riderfire_v68"), L.flag("tankgunner_v68"), L.control(), part])
	for c in game.veh58:
		if is_instance_valid(c) and not bool(c.get("occupied")) and String(c.get("actor_id")) == "scorpion":
			v = c
			break
	if v == null:
		print("CREWFIX FAIL (no Bull)")
		quit(1)
		return
	var g := Vector3(SITE.x, Terrain.height_at(SITE.x, SITE.y) + 1.2, SITE.y)
	v.global_transform = Transform3D(Basis.IDENTITY, g)
	v.linear_velocity = Vector3.ZERO
	await _frames(60)
	print("CREWFIX seats: ", (v.seats as Array).map(func(s): return "%s/%s" % [s.id, s.role]))
	var st: Dictionary = {}
	for s in v.seats:
		if String(s.get("role", "")) == "driver":
			st = s
	var door: Vector3 = (st.boards as Array)[0]
	v.candidate = String(st.id)
	v.board_anchor = door
	v.seat_anchor.position = st.seat
	game.player.global_position = (v as Node3D).to_global(door) + Vector3.UP * 0.5
	await _frames(3)
	if not (game.possession.enter(v, false) and game.possession.seat == v):
		print("CREWFIX FAIL (player not seated)")
		quit(1)
		return
	await _frames(20)
	if part in ["all", "kill"]:
		await _kill()
	if part in ["all", "ride"]:
		await _ride()
	if part in ["all", "gun"]:
		await _gun()
	print("CREWFIX table:")
	for ln in lines:
		print("  CREWFIX " + ln)
	print("CREWFIX %s (%d)" % ["PASS" if fails == 0 else "FAIL", fails])
	quit(0 if fails == 0 else 1)


## ---------------------------------------------------------------- KILL
func _feel():
	var B = load("res://fps/v64/feel/feel_bus.gd")
	return B.d if B.live() else null


func _counts() -> Dictionary:
	var d = _feel()
	var HF = load("res://fps/v59/feela/hitfeed.gd")
	var r := {"feel_kill": 0, "kill_snd": 0, "hf_sounds": int(HF.stats.get("sounds", 0)), "medal": ""}
	if d != null:
		r.feel_kill = int((d.stats.results as Dictionary).get("kill", 0))
		r.kill_snd = int((d.stats.get("hit_sounds", {}) as Dictionary).get("kill", 0))
		r.medal = String(d.hud.get("medal_id")) if d.hud != null and d.hud.get("medal_id") != null else ""
	return r


func _credited(a: Dictionary, b: Dictionary) -> int:
	if _feel() != null:
		return int(b.feel_kill) - int(a.feel_kill)
	return int(b.hf_sounds) - int(a.hf_sounds)


func _grunt(at: Vector3) -> Node:
	var p := at
	p.y = Terrain.height_at(p.x, p.z) + 0.1
	var s = game.soldiers.spawn("cov_grunt", "plasma_pistol", p, 0.0, "cfx_cov", false)
	return s


func _hitbox(s) -> Object:
	for hb in s.hitboxes:
		if (hb as Object).has_meta("m02_soldier"):
			return hb
	return null


func _kill() -> void:
	print("CREWFIX KILL feel live: %s" % str(_feel() != null))
	var base: Vector3 = (v as Node3D).global_position + (v as Node3D).global_basis.z * -25.0
	# K-SHELL: two Grunts side by side, one real main-gun impact between them (the second in the splash)
	var a = _grunt(base)
	var b = _grunt(base + Vector3(1.2, 0, 0))
	await _frames(5)
	var c0 := _counts()
	var sh := {"path": [], "v0": Vector3.ZERO, "age": 0.6, "node": Node3D.new(), "vfx2": {}, "pos": a.chest_pos(), "vel": Vector3.ZERO}
	game.add_child(sh.node)
	v._detonate(sh, a.chest_pos(), Vector3.UP, _hitbox(a))
	await _frames(5)
	var c1 := _counts()
	var dead := int(not a.alive) + int(not b.alive)
	var got := _credited(c0, c1)
	_row("K-SHELL", dead == 2 and got == 2 and int(c1.kill_snd) - int(c0.kill_snd) >= 2 and c1.medal == "double_kill", "dead %d, credited %d, kill sounds %d, medal '%s'" % [dead, got, int(c1.kill_snd) - int(c0.kill_snd), c1.medal])
	await _frames(300)   # past the 4.5 s multi-kill window
	# K-COAX: the real coax round (control: worked before)
	var cg = _grunt(base + Vector3(-6, 0, 0))
	await _frames(5)
	c0 = _counts()
	for i in 40:
		if not cg.alive:
			break
		v.aim_point = cg.chest_pos()
		var mn: Node3D = v.sec_muzzles[0]
		v.sec_turret.look_at(cg.chest_pos(), Vector3.UP)
		v.sec_turret.rotate_object_local(Vector3.UP, PI)
		v._fire2()
		await _frames(2)
	c1 = _counts()
	_row("K-COAX", not cg.alive and _credited(c0, c1) == 1, "dead %s, credited %d" % [str(not cg.alive), _credited(c0, c1)])
	await _frames(300)
	# K-RAM / K-BLAST / K-GREN / K-CRAFT: the doors those weapons use (Soldier.take_damage, shooter -1000)
	for row in [["K-RAM", "ram"], ["K-BLAST", "vehicle_blast"], ["K-GREN", "grenade_frag"], ["K-CRAFT", "craft_bolt"]]:
		var s = _grunt(base + Vector3(6, 0, 0))
		await _frames(5)
		c0 = _counts()
		s.take_damage(10000.0, "torso", (v as Node3D).global_position, -1000, String(row[1]))
		await _frames(3)
		c1 = _counts()
		_row(String(row[0]), not s.alive and _credited(c0, c1) == 1, "gun %s dead %s credited %d" % [row[1], str(not s.alive), _credited(c0, c1)])
		await _frames(300)
	# K-NOT: not the player's
	var n1 = _grunt(base + Vector3(9, 0, 0))
	var n2 = _grunt(base + Vector3(12, 0, 0))
	await _frames(5)
	c0 = _counts()
	n1.take_damage(10000.0, "torso", (v as Node3D).global_position, -1000, "base_heavy_gun")
	n2.take_damage(10000.0, "torso", (v as Node3D).global_position, 4242, "tank_shell")
	await _frames(3)
	c1 = _counts()
	_row("K-NOT", _credited(c0, c1) == 0, "base gun + another shooter's shell credited %d (want 0)" % _credited(c0, c1))


## ---------------------------------------------------------------- RIDE / GUN common
func _board(roles: Array) -> Array:
	var dir = game.soldiers
	var mgr = load("res://fps/v58/crew_v58.gd").of(dir)
	var crew = mgr._crew_of(v)
	if crew == null:
		crew = mgr._new_crew(v, "scorpion", "unsc", roles)
		crew["squad"] = true
	mgr.active = true
	var out: Array = []
	for r in roles:
		var si: Dictionary = mgr.seat_info(v, r)
		if si.is_empty():
			print("CREWFIX seat %s: no seat_info" % r)
			continue
		var bp: Vector3 = (v as Node3D).to_global(si.get("board", Vector3.ZERO))
		var m = dir.spawn("unsc_marine", "assault_rifle", Vector3(bp.x, bp.y + 0.05, bp.z), 0.0, "cfx_fixture", false)
		m.invulnerable = true
		mgr._board(crew, m, r, si)
		out.append(m)
	await _frames(20)
	return out


func _foes(r: float) -> Array:
	var out: Array = []
	var g: Vector3 = (v as Node3D).global_position
	for k in 4:
		var a := k * PI * 0.5 + 0.3
		var s = _grunt(Vector3(g.x + sin(a) * r, 0.0, g.z + cos(a) * r))
		if s != null:
			s.invulnerable = true
			out.append(s)
	return out


func _unboard(ms: Array) -> void:
	var mgr = load("res://fps/v58/crew_v58.gd").of(game.soldiers)
	var crew = mgr._crew_of(v)
	for m in ms:
		if crew != null:
			for role in (crew.seats as Dictionary).keys():
				if (crew.seats as Dictionary)[role] == m:
					mgr._unseat(crew, role, "order")
		_gone(m)


func _gone(s) -> void:
	if s != null and is_instance_valid(s) and bool(s.alive):
		s.invulnerable = false
		s.take_damage(100000.0, "torso", (s as Node3D).global_position, -1, "cfx_cleanup")


func _clear_foes(fs: Array) -> void:
	for f in fs:
		_gone(f)


func _ride() -> void:
	var roles: Array = []
	for s in v.seats:
		if String(s.role).begins_with("troop_tread"):
			roles.append(String(s.role))
	var ms := await _board(roles)
	var fs := _foes(30.0)
	watch.clear()
	shots.clear()
	watch_nodes = ms
	fil.clear()
	trig.clear()
	for m in ms:
		watch.append(m.id)
	var RF = load("res://fps/v68/crewfix/riderfire.gd")
	var ex0 := int(RF.stats.excluded_shots)
	await _frames(720)
	var firing := 0
	var info: Array = []
	for m in ms:
		var n := int(shots.get(m.id, 0))
		var lx: float = (v as Node3D).to_local((m as Node3D).global_position).x
		var bb = m.brain
		var tg = game.soldiers.target_by_id(int(bb.target_id)) if bb != null and int(bb.target_id) != -1 else null
		print("CREWFIX rider-diag %d state %s aim_valid %s aim_err_deg %.1f dist %.1f range %.1f react_in %.2f in_burst %s gap_in %.2f muzzle-y %.2f" % [m.id, bb.state, str(m.aim_valid), rad_to_deg(m.aim_dir.angle_to((m.aim_target - m.muzzle_pos()).normalized())), (m as Node3D).global_position.distance_to(tg.global_position) if tg != null else -1.0, m.weapon.range_m(), float(bb.react_until) - float(game.soldiers.clock), str(bb.in_burst), float(bb.gap_until) - float(game.soldiers.clock), m.muzzle_pos().y - (m as Node3D).global_position.y])
		info.append("%s(x %.1f, tgt %d, los %s, friend-in-line %d, trigger %d):%d" % [load("res://fps/v58/crew_v58.gd").ride_of(m).get("role", "?"), lx, int(m.brain.target_id) if m.brain != null else -9, str(m.brain.target_los) if m.brain != null else "-", int(fil.get(m.id, 0)), int(trig.get(m.id, 0)), n])
		if n > 0:
			firing += 1
	_row("R-FIRE", ms.size() == 4 and firing == 4, "riders %d, firing %d (%s), rounds past own hull %d" % [ms.size(), firing, ", ".join(info), int(RF.stats.excluded_shots) - ex0])
	_unboard(ms)
	_clear_foes(fs)
	await _frames(30)


func _gun() -> void:
	var has := false
	for s in v.seats:
		if String(s.role) == "gunner":
			has = true
	_row("G-SEAT", has, "Bull seats include gunner: %s" % str(has))
	var TG = load("res://fps/v68/crewfix/tankgunner.gd")
	var drv_mg: bool = TG.sec_wants(v, {"aim": true})
	_row("G-DRIVER", String(v.role) == "driver" and not drv_mg, "driver RMB fires MG: %s (want false)" % str(drv_mg))
	if not has:
		_row("G-AI", false, "no gunner seat")
		return
	var ms := await _board(["gunner"])
	var fs := _foes(30.0)
	watch.clear()
	shots.clear()
	for m in ms:
		watch.append(m.id)
	var s0: Dictionary = (TG.stats as Dictionary).duplicate()
	var p_shots0: int = int(v.shots2)
	await _frames(720)
	var n := int(shots.get(ms[0].id, 0)) if not ms.is_empty() else 0
	var hits := int(TG.stats.ai_hits) - int(s0.ai_hits)
	_row("G-AI", not ms.is_empty() and n > 0 and hits > 0, "gunner shots %d, soldier hits %d, aimed ticks %d, player coax shots %d" % [n, hits, int(TG.stats.ai_aimed) - int(s0.ai_aimed), int(v.shots2) - p_shots0])
	_unboard(ms)
	_clear_foes(fs)
