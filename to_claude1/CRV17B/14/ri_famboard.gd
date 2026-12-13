extends SceneTree
## FAMBOARD (CRV17B item 14, Claude2 13 Dec 2026): E-boarding of the Coyote family in the DESERT game. Fiction: a video game. Test code only.
## Why a new boot: the REQVAR harness (tests/v58/test_reqvar.gd) drops into the merge02 hangar through tools/realinput/v58_craft_boot.gd drop_in(),
## which waits for app.tscn's system_view(); on main that is null after 200 frames (laptop run 13 Dec, b0b31650 + CRV17 00 + 16), so the F8
## hangar drop never happens and every vehicle FAILs at SETUP before any seat. This gauge boots the desert directly (fps/scenes/main.tscn, the
## Tests menu row v66_desert_play_medium, as tests/v67s4_board/probe_boardcheck.gd does), unpauses it and, for each vehicle:
##   SPAWN         its own factory (tests/v70board/family.gd: Coyote/Jackrabbit -> fps/v58/req/factory_veh.gd, Antelope/Coywolf/Lobo/Dingo -> reqvar)
##                 makes it 14 m beside the body on the sand (fixture: the pose), then 90 frames settle
##   BOARD-<role>  for EVERY seat the vehicle has: the body is put on that seat's boarding point (fixture: no walk, the walk is not the action
##                 under test; the desert walk route is CRV17 item 16's), a REAL E (Input event) seats it there: possession.seat == the vehicle,
##                 the vehicle's role == that seat; then a real E gets out again
##   WHY-<role>    on a refused E: every term of possession.enter()'s refusal and each wheel ray (14c)
##   EXIT-<role>   after each seat: wait until the vehicle is stopped, a real E HELD 1.4 s (up to 5; leaving a seat is hold-E, exithold_v66), the body is on foot; else EXIT BAD + a fixture exit
##                 (fix 13 Dec ~17:45Z after the laptop run: the first E was not taken, and the vehicle was freed with the body still seated)
## Usage (windowed or headless; needs the vehicle art, so the PC or laptop):
##   godot --path . --script res://tests/v70board/ri_famboard.gd -- [--veh=Coyote|Jackrabbit|Antelope|Coywolf|Lobo|Dingo|all] [--control=no_e]
## Lines: FAMBOARD <name> SPAWN|BOARD-<role> ok|BAD ..., FAMBOARD <name>: PASS|FAIL, then FAMBOARD: PASS|FAIL (<n vehicles failed>)
## Reds: --control=no_e (no E is pressed: every BOARD fails); REACH_COYOTEBOARD_V70=off (the old resolver: no vehicle spawns).
const RI := preload("res://tools/realinput/ri.gd")
const UNPAUSE := "res://tests/v66common/unpause_v66.gd"
const Family := preload("res://tests/v70board/family.gd")
const ALL := ["Coyote", "Jackrabbit", "Antelope", "Coywolf", "Lobo", "Dingo"]
var game: Node = null
var names: Array = ALL
var control := ""
var bad_veh := 0
var used: Array = []   # 14c: spots of vehicles already placed (kept 12 m clear)


func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		var s := String(a)
		if s.begins_with("--veh=") and s.substr(6).to_lower() != "all":
			names = [s.substr(6)]
		elif s.begins_with("--control="):
			control = s.substr(10)
	var menu = JSON.parse_string(FileAccess.get_file_as_string("res://data/ui/tests_menu_v59.json"))
	var env := _row_env(menu, "v66_desert_play_medium")
	for k in env:
		if OS.get_environment(k) == "":
			OS.set_environment(k, str(env[k]))
	root.size = Vector2i(1280, 720)
	game = (load("res://fps/scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(game)
	create_timer(900.0).timeout.connect(func(): print("FAMBOARD: FAIL watchdog"); quit(3))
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


func _roles(v) -> Array:
	if v.get("hog") != null:
		return (v.hog.seat_table as Dictionary).keys()
	var out: Array = []
	if v.get("seats") is Array:
		for s in v.seats:
			out.append(String(s.id))
	return out


func _point(v, role: String) -> Vector3:
	if v.get("hog") != null:
		return v.hog.anchor_world(role)
	if v.get("seats") is Array:
		for s in v.seats:
			if String(s.id) == role:
				return v.to_global((s.boards as Array)[0])
	return v.to_global(v.board_anchor)


func _role_now(v) -> String:
	if v.get("hog") != null:
		return String(v.hog.role)
	return String(v.get("role")) if v.get("role") != null else ""


func _put_body(at: Vector3) -> void:   # fixture: the body stands on the boarding point
	var p = game.player
	(p as Node3D).global_position = at + Vector3.UP * 0.1
	if p.get("velocity") != null:
		p.velocity = Vector3.ZERO
	(p as Node3D).reset_physics_interpolation()


func _e() -> void:
	if control != "no_e":
		await RI.tap(self, KEY_E, 3)
	await RI.frames(self, 25)


func _speed(v) -> float:
	for k in ["linear_velocity", "velocity"]:
		if v.get(k) is Vector3:
			return (v.get(k) as Vector3).length()
	return 0.0


## Out again with a real E, the way a player does it: wait until the vehicle has stopped ("E to exit when stopped / landed"), press E, check,
## up to 5 holds of 1.4 s. 14c: leaving a seat is a 1 s HOLD of E (exithold_v66, Costa #9), not a tap: the laptop's 5 taps were all
## (correctly) ignored. Not a game bug.
## If no E gets the body out: EXIT BAD (a failed seat), then possession.exit_vehicle() as a fixture so the next seat starts on foot.
## 14c: the seat the body sits in, by the seat's id (vehicle_v58 roles are not the ids: seat "passenger" has role "troop_passenger").
func _seat_now(v) -> String:
	if v.get("hog") != null:
		return String(v.hog.role)
	return String(v.get("candidate")) if v.get("candidate") != null else ""


func _in_seat(v, role: String) -> bool:
	return _seat_now(v) == role


## 14c: the flattest spot (height spread of 5 samples over 3 m) of 16 around the body, 14-20 m out.
func _flat_spot(T, pp: Vector3) -> Vector3:
	var best := Vector3.ZERO
	var best_s := INF
	for i in 16:
		var a := TAU * float(i) / 16.0
		var r := 14.0 + 6.0 * float(i % 2) + 8.0 * float(used.size() / 4)
		var x := pp.x + cos(a) * r
		var z := pp.z + sin(a) * r
		var hs: Array = []
		for o in [Vector2.ZERO, Vector2(3, 0), Vector2(-3, 0), Vector2(0, 3), Vector2(0, -3)]:
			hs.append(float(T.height_at(x + o.x, z + o.y)))
		var spread: float = hs.max() - hs.min()
		for u in used:
			if Vector2(x - u.x, z - u.z).length() < 12.0:
				spread = INF
		if spread < best_s:
			best_s = spread
			best = Vector3(x, float(hs[0]) + 1.0, z)
	print("FAMBOARD spot %s spread %.2f m over 3 m" % [best, best_s])
	return best


## 14c: why E did not seat the body: every term of possession.enter()'s refusal line, and each wheel ray of the rover's can_exit.
func _why(v) -> String:
	var BF = load("res://fps/v66/bfflight/board.gd")
	var out := "occupied=%s crew=%s speed=%.2f rot=(%.2f,%.2f) wreck=%s carried=%s" % [v.get("occupied"), v.get("crew_v58") != null, _speed(v), v.rotation.x, v.rotation.z, v.get("vd_wreck"), v.get("carried")]
	out += " can_exit=%s at_rest=%s may_board=%s resting=%s" % [v.can_exit(), v.can_exit_at_rest_v58() if v.has_method("can_exit_at_rest_v58") else "na", BF.may_board(v), load("res://fps/v66/l2feel/settle.gd").resting(v)]
	if v.get("wheels") is Array:
		var space: PhysicsDirectSpaceState3D = v.get_world_3d().direct_space_state
		var i := 0
		for w in v.wheels:
			var a: Vector3 = v.to_global(Vector3(w.position.x, 0.3, w.position.z))
			var q := PhysicsRayQueryParameters3D.create(a, a - Vector3.UP * 1.8, 1 | 4, [v.get_rid()])
			var h := space.intersect_ray(q)
			out += " w%d=%s" % [i, "MISS" if h.is_empty() else "%s n.y %.2f" % [str((h.collider as Node).name) if h.collider is Node else "?", float(h.normal.y)]]
			i += 1
	return out


func _get_out(n: String, role: String, v) -> bool:
	await RI.frames(self, 20)
	for i in 5:
		var w := 0
		while w < 240 and _speed(v) > 0.3:
			await physics_frame
			w += 1
		await RI.hold(self, KEY_E, 84)   # 14c: leaving a seat is HOLD E for hold_s (1.0 s, exithold_v66, Costa #9); a tap only starts the ring
		await RI.frames(self, 30)
		if game.possession.seat != v:
			print("FAMBOARD %s EXIT-%s ok after %d E (speed %.2f)" % [n, role, i + 1, _speed(v)])
			return true
	print("FAMBOARD %s EXIT-%s BAD 5 E holds did not get out (speed %.2f, '%s'); fixture exit" % [n, role, _speed(v), str(game.possession.get("message"))])
	game.possession.exit_vehicle()
	await RI.frames(self, 10)
	return false


func _run() -> void:
	await RI.frames(self, 60)
	var w := 0
	while w < 3600 and bool(game.get("paused")):
		load(UNPAUSE).unpause(game)
		await physics_frame
		w += 1
	if game.has_meta("dropin_v67_state"):   # the drop-in cutscene / fly-in, if any: skipped by the probes' own rule
		var dn := root.get_node_or_null("DropInV67")
		if dn != null and dn.has_method("finish"):
			dn.finish(true)
	await RI.frames(self, 60)
	var T = load("res://sim/v66/desert/terrain.gd")
	for n in names:
		var f: Dictionary = Family.resolve(String(n))
		var pp: Vector3 = (game.player as Node3D).global_position
		var at := _flat_spot(T, pp)   # 14c: the flattest of 16 spots 14-20 m out (a dune slope tips the rover past its 0.35 rad boarding tilt)
		var sp: Array = Family.spawn(game, f, Transform3D(Basis(Vector3.UP, 0.4), at))
		var v = sp[0]
		var fails := 0
		print("FAMBOARD %s SPAWN %s %s via %s (error '%s')" % [n, "ok" if v != null else "BAD", String(f.vid), String(f.via), String(sp[1])])
		if v == null:
			bad_veh += 1
			print("FAMBOARD %s: FAIL (no vehicle)" % n)
			continue
		await RI.frames(self, 90)
		var sw := 0
		while sw < 300 and _speed(v) > 0.3:   # 14c: settled before the first seat
			await physics_frame
			sw += 1
		var roles := _roles(v)
		if roles.is_empty():
			fails += 1
			print("FAMBOARD %s SEATS BAD no seat read from the model" % n)
		for role in roles:
			_put_body(_point(v, String(role)))
			await RI.frames(self, 5)
			await _e()
			var ok: bool = game.possession.seat == v and game.possession.mode != "ON_FOOT" and _in_seat(v, String(role))
			if not ok:
				fails += 1
			print("FAMBOARD %s BOARD-%s %s mode %s role %s seat %s ('%s')" % [n, role, "ok" if ok else "BAD", game.possession.mode, _role_now(v), _seat_now(v), str(game.possession.get("message"))])
			if game.possession.seat != v:
				print("FAMBOARD %s WHY-%s %s" % [n, role, _why(v)])
			if game.possession.seat == v and not await _get_out(n, String(role), v):
				fails += 1
		print("FAMBOARD %s: %s (%d of %d seats failed)" % [n, "PASS" if fails == 0 else "FAIL", fails, roles.size()])
		if fails > 0:
			bad_veh += 1
		if game.possession.seat == v:   # never leave the body seated for the next vehicle the body still sits in (laptop 13 Dec: freed-instance errors + control ownership assert)
			game.possession.exit_vehicle()
			await RI.frames(self, 10)
		if game.possession.seat == v:
			print("FAMBOARD %s CLEANUP BAD still seated after the fallback exit: run stopped ('%s')" % [n, str(game.possession.get("message"))])
			bad_veh += 1
			break
		used.append(v.global_position)   # 14c: the vehicle is left parked, not freed: the squad may ride it and the crew, audio and squad mind
		await RI.frames(self, 10)         # ticks still hold it (the laptop's 12,747 freed-instance errors came from v.queue_free())
	print("FAMBOARD: %s (%d) control '%s' switch %s" % ["PASS" if bad_veh == 0 else "FAIL", bad_veh, control, OS.get_environment("REACH_COYOTEBOARD_V70")])
	quit(0 if bad_veh == 0 else 1)
