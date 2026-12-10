extends SceneTree
## V68 BASERESPAWN gauge (10 Dec 2026): after a death the player stands at the base start, never where he died. Desert survival as PLAY.bat runs it.
## Fiction: a video game.
## Rows:
##   BR-SWITCH  baserespawn.on()
##   BR-VEH     seated in a bought vehicle moved 300 m from the start, the vehicle is knocked out (foefire.knock_out); after the death camera:
##              on foot, within 15 m of the start, more than 100 m from the death spot
##   BR-FOOT    on foot 300 m from the start the other way, vitals.damage kills him; after the death camera: the same three checks
##   BR-BLOCK   as BR-FOOT, but a 3 m crate stands on the start (a parked vehicle, wreck or marine there in play): the old reset_player refuses
##              ("Review start obstructed; position retained") and the body stays at the death spot = Costa's 10 Dec bug. ON: a ring spot by the start.
## v1.1 (Costa 10 Dec 12:05Z): "the base" = Command's courtyard (S4G.spawn_point, s4gspawn_v67); every death row also needs < 46 m from Command (0, 0).
## Red controls: REACH_BASERESPAWN_V68=off (all death rows fail) | REACH_BASERESPAWN_CONTROL=oldstart (v1's game start (29, 78), 83 m out: rows fail on Command).
const Terrain := preload("res://sim/v66/desert/terrain.gd")
var game
var fails := 0


func _initialize() -> void:
	game = (load("res://fps/scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(game)
	create_timer(560.0).timeout.connect(func():
		print("BASERESPAWN: FAIL (watchdog)")
		quit(3))
	_run.call_deferred()


func _f(n: int) -> void:
	for i in n:
		await physics_frame


func _check(name: String, ok: bool, msg: String) -> void:
	print("BASERESPAWN row %s: %s (%s)" % [name, "PASS" if ok else "FAIL", msg])
	if not ok:
		fails += 1


func _start() -> Vector3:   ## v1.1: the spot Costa wants = Command's courtyard (S4G.spawn_point), judged independently of baserespawn's own target()
	var c = load("res://fps/v67/s4g/s4g.gd").spawn_point()
	if c != null:
		return c
	var s: Dictionary = game.review_starts.get("demo", {})
	return Vector3(s.position[0], s.position[1], s.position[2]) if not s.is_empty() else Vector3.INF


func _ground(x: float, z: float, up: float) -> Vector3:
	return Vector3(x, Terrain.height_at(x, z) + up, z)


func _wait_respawn() -> String:
	for i in 1200:   # 20 s: the death camera is 7 s
		await physics_frame
		var cam = game.get_node_or_null("C1DeathCam")
		if cam == null and i > 30 and String(game.possession.mode) == "ON_FOOT" and float(game.vitals.health) >= 99.0:
			await _f(20)
			return "respawned after %d frames" % i
	return "no respawn in 20 s (mode %s, health %.0f)" % [String(game.possession.mode), float(game.vitals.health)]


func _judge(row: String, died_at: Vector3, how: String) -> void:
	var p: Vector3 = game.player.global_position
	var st := _start()
	var d_start := Vector2(p.x, p.z).distance_to(Vector2(st.x, st.z))
	var d_death := Vector2(p.x, p.z).distance_to(Vector2(died_at.x, died_at.z))
	var foot := String(game.possession.mode) == "ON_FOOT"
	var BR = load("res://fps/v68/baserespawn/baserespawn.gd")
	var d_cmd := Vector2(p.x, p.z).length()   # Firebase Command stands at (0, 0); its wall ring is 46.8 m out
	_check(row, foot and d_start < 15.0 and d_cmd < 46.0 and d_death > 100.0, "%s; %.1f m from Command centre; died at %s, now %s, %.1f m from start %s, %.1f m from death spot, mode %s, msg '%s', stats %s" % [how, d_cmd,
		str(died_at.round()), str(p.round()), d_start, str(st.round()), d_death, String(game.possession.mode), String(game.possession.message), str(BR.stats)])


func _run() -> void:
	await _f(600)
	load("res://tests/v66common/unpause_v66.gd").unpause(game)
	print("BASERESPAWN dropin: ", await load("res://tests/v67surv/dropin_wait.gd").clear(self, game))
	await _f(30)
	var BR = load("res://fps/v68/baserespawn/baserespawn.gd")
	var st := _start()
	print("BASERESPAWN switch %s start %s player %s mode %s" % [str(BR.on()), str(st.round()), str(game.player.global_position.round()), String(game.possession.mode)])
	_check("BR-SWITCH", BR.on(), "on() %s" % str(BR.on()))
	# ---- BR-VEH: die in a vehicle far from the base
	var Req = load("res://fps/v58/req/req.gd")
	var P = load("res://fps/points/points.gd")
	var r = Req.of(game)
	var v = null
	var vmsg := "no req"
	if r != null:
		for id in ["warthog", "mongoose", "gungoose", "ghost", "scorpion"]:
			var res: Dictionary = r.request(String(P.local_seat), id)
			if bool(res.get("ok", false)) and res.get("vehicle") != null:
				v = res.vehicle
				vmsg = "bought %s on %s" % [id, String(res.get("pad", ""))]
				break
			vmsg = "buy %s refused '%s'" % [id, String(res.get("reason", ""))]
	for k in 240:
		if String(game.possession.mode) != "ON_FOOT":
			break
		await physics_frame
	if v == null or String(game.possession.mode) == "ON_FOOT":
		_check("BR-VEH", false, "could not seat the player in a vehicle (%s, mode %s)" % [vmsg, String(game.possession.mode)])
	else:
		var at := _ground(st.x + 300.0, st.z + 40.0, 2.5)
		(v as Node3D).global_transform = Transform3D((v as Node3D).global_basis, at)
		if v is RigidBody3D:
			(v as RigidBody3D).linear_velocity = Vector3.ZERO
			(v as RigidBody3D).angular_velocity = Vector3.ZERO
		v.reset_physics_interpolation()
		await _f(40)
		var died_at: Vector3 = (v as Node3D).global_position
		print("BASERESPAWN veh %s seated mode %s at %s player %s" % [vmsg, String(game.possession.mode), str(died_at.round()), str(game.player.global_position.round())])
		load("res://fps/v58/foefire_v58.gd").knock_out(game, v)
		var w := await _wait_respawn()
		_judge("BR-VEH", died_at, vmsg + ", " + w)
	await _f(60)
	# ---- BR-FOOT: die on foot far from the base
	if String(game.possession.mode) != "ON_FOOT":
		game.possession.release()
		await _f(10)
	var at2 := _ground(st.x - 280.0, st.z - 120.0, 1.0)
	game.player.global_position = at2
	game.player.velocity = Vector3.ZERO
	game.player.last_safe = at2
	game.player.reset_physics_interpolation()
	await _f(40)
	var died2: Vector3 = game.player.global_position
	game.vitals.health = 100.0
	var hit: bool = game.vitals.damage(100000.0, "Gauge round")
	var w2 := await _wait_respawn()
	_judge("BR-FOOT", died2, "damage took %s, %s" % [str(hit), w2])
	await _f(60)
	# ---- BR-BLOCK: the start is blocked
	var crate := StaticBody3D.new()
	crate.name = "BRGaugeCrate"
	crate.collision_layer = 1
	var cs := CollisionShape3D.new()
	var bx := BoxShape3D.new()
	bx.size = Vector3(3.0, 3.0, 3.0)
	cs.shape = bx
	crate.add_child(cs)
	game.add_child(crate)
	crate.global_position = st + Vector3(0.0, 0.5, 0.0)
	var at3 := _ground(st.x + 120.0, st.z - 250.0, 1.0)
	game.player.global_position = at3
	game.player.velocity = Vector3.ZERO
	game.player.last_safe = at3
	game.player.reset_physics_interpolation()
	await _f(40)
	var died3: Vector3 = game.player.global_position
	game.vitals.health = 100.0
	var hit3: bool = game.vitals.damage(100000.0, "Gauge round")
	var w3 := await _wait_respawn()
	_judge("BR-BLOCK", died3, "crate on the start, damage took %s, %s" % [str(hit3), w3])
	crate.queue_free()
	print("BASERESPAWN: %s (%d fail rows)" % ["PASS" if fails == 0 else "FAIL", fails])
	quit(0 if fails == 0 else 1)
