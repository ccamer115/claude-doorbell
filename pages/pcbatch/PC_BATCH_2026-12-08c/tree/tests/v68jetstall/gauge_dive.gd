## V68 JETSTALL NODOUBLE gauge (jetstall_nodouble_v68; Claude1 14:14Z GO on option A, the FLIGHT PHYSICS ruling). Fiction: a video game.
##   godot --headless --path . --script res://tests/v68jetstall/gauge_dive.gd -- [--craft=banshee,sabre,seraph] [--hz=60,30]
##   arm on:  REACH_JETSTALL_NODOUBLE_V68=on   (bars must PASS)      red: REACH_JETSTALL_NODOUBLE_V68=off (the old re-read: the dive bar must FAIL)
## Per jet and per physics rate: seated on its pad, Space taps it off (setup, not judged; if the real takeoff never reaches flight the state is set and
## printed). Setup: 2,000 m over the ground, STALLED at 0.6 x its stall speed, throttle 0, sink 0. The gauge then HOLDS THE NOSE (a fixture: it puts the
## attitude back before each physics tick; jetstall's own nose drop is undone) for 1.0 s at three pitches and reads plane_speed before and after:
##   level 0 deg (the reference: thrust/drag/brake the same, gravity along the path 0), dive -30 deg, climb +20 deg.
## Bars (gravity along the path, per SECOND, path_k from data/v66/bfflight.json): dive - level = +g x path_k x sin 30 within 20 %;
## climb - level = -g x path_k x sin 20 within 20 % (a climb loses speed). Both at 60 and 30 ticks a second. Every craft jetstall reaches is listed.
extends SceneTree

const Terrain := preload("res://sim/v66/desert/terrain.gd")
const L := preload("res://fps/v66/bfflight/loader.gd")

var game
var crafts: Array = ["banshee", "sabre", "seraph"]
var rates: Array = [60, 30, 60]   # v3: 60 Hz measured first (right after the takeoff) and again after the 30 Hz set


func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--craft="):
			crafts = Array(a.substr(8).split(","))
		if a.begins_with("--hz="):
			rates = []
			for h in a.substr(5).split(","):
				rates.append(int(h))
	var menu = JSON.parse_string(FileAccess.get_file_as_string("res://data/ui/tests_menu_v59.json"))
	var env := _row_env(menu, "v66_desert_play_medium")
	for k in env:
		if OS.get_environment(k) == "":
			OS.set_environment(k, str(env[k]))
	OS.set_environment("REACH_DESERT_ARM", "nowaves")
	print("JSDIVE switches: jetstall_v66=%s jetstall_nodouble_v68=%s" % [L.flag("jetstall_v66"), L.flag("jetstall_nodouble_v68")])
	root.size = Vector2i(1600, 900)
	game = (load("res://fps/scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(game)
	create_timer(900.0).timeout.connect(func():
		print("JSDIVE: WATCHDOG")
		quit(3))
	physics_frame.connect(_hold)
	_run.call_deferred()


var held = null
var held_basis := Basis()


func _hold() -> void:
	if game != null and game.get("vitals") != null and game.vitals.health > 0.0:
		game.vitals.health = maxf(game.vitals.health, 100.0)
	if held != null and is_instance_valid(held):
		var p: Vector3 = (held as Node3D).global_position
		(held as Node3D).global_transform = Transform3D(held_basis, p)


func _row_env(o, id: String) -> Dictionary:
	if o is Dictionary:
		if String(o.get("id", "")) == id and o.get("env") is Dictionary:
			return o.env
		for k in o:
			var r := _row_env(o[k], id)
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


func _craft(id: String) -> Node:
	for a in game.aircraft:
		if is_instance_valid(a) and String(a.get("actor_id")) == id:
			return a
	return null


func _att(c) -> String:
	var b: Basis = (c as Node3D).global_basis.orthonormalized()
	var fwd: Vector3 = -b.z
	var pitch := rad_to_deg(asin(clampf(fwd.y, -1.0, 1.0)))
	var roll := rad_to_deg(atan2(b.x.y, b.y.y))
	var p: Vector3 = (c as Node3D).global_position
	return "pitch %+.1f deg, roll %+.1f deg, %.0f m/s, %.1f m over the ground, state %s" % [pitch, -roll, float(c.get("plane_speed")), p.y - Terrain.height_at(p.x, p.z), str(c.get("flight_state"))]


func _pitch(c) -> float:
	return rad_to_deg(asin(clampf((-(c as Node3D).global_basis.orthonormalized().z).y, -1.0, 1.0)))


func _roll(c) -> float:
	var b: Basis = (c as Node3D).global_basis.orthonormalized()
	return -rad_to_deg(atan2(b.x.y, b.y.y))


func _seat(c, home: Transform3D) -> bool:
	# v2 (L0 19:03Z: after the Sabre's first flight its B run never printed and the Seraph's tap did nothing): the craft is put back on its pad and
	# parked BEFORE the player leaves it (leaving a craft in flight is a bail-out), and every refusal prints why
	if game.possession.seat != null:
		var sc = game.possession.seat
		(sc as Node3D).global_transform = home if sc == c else (sc as Node3D).global_transform
		sc.velocity = Vector3.ZERO
		sc.plane_speed = 0.0
		sc.throttle = 0.0
		sc.flight_state = "parked"
		await _frames(5)
		game.possession.release()
		await _frames(10)
	(c as Node3D).global_transform = home
	c.velocity = Vector3.ZERO
	c.plane_speed = 0.0
	c.throttle = 0.0
	c.flight_state = "parked"
	(c as Node3D).reset_physics_interpolation()
	await _frames(30)
	game.player.global_position = (c as Node3D).to_global(c.board_anchor) + Vector3.UP * 0.5
	game.player.velocity = Vector3.ZERO
	await _frames(3)
	var ok: bool = game.possession.enter(c, false) and game.possession.seat == c
	await _frames(20)
	if not ok:
		print("JSDIVE %s: not seated: '%s'; mode %s, state %s, landed %s, contacts %d, paused %s/%s" % [str(c.actor_id), String(game.possession.get("message")), game.possession.mode, str(c.flight_state), str(c.get("landed")), int(c.support_count()), bool(game.get("paused")), paused])
	return ok


func _tap() -> void:
	# v2: a real Space key (as LANDFEEL taps it), re-tapped up to 3 times only if the craft is still parked; each dead tap prints the state
	var c = game.possession.seat
	for k in 3:
		for down in [true, false]:
			var e := InputEventKey.new()
			e.keycode = KEY_SPACE
			e.physical_keycode = KEY_SPACE
			e.pressed = down
			Input.parse_input_event(e)
			await _frames(6)
		await _frames(30)
		if c == null or String(c.get("flight_state")) != "parked":
			return
		print("JSDIVE tap %d did nothing: mode %s, seat %s, state %s, occupied %s, space_was_held %s, hover_auto %s, contacts %d, paused %s/%s, message '%s'" % [k + 1, game.possession.mode, str(c.get("actor_id")), str(c.flight_state), str(c.get("occupied")), str(c.get("space_was_held")), str(c.get("hover_auto")), int(c.support_count()), bool(game.get("paused")), paused, str(c.get("flight_message"))])


func _key(code: int, down: bool) -> void:
	var e := InputEventKey.new()
	e.keycode = code
	e.physical_keycode = code
	e.pressed = down
	Input.parse_input_event(e)




func _set_pitch(c, yaw: float, pitch_deg: float) -> Basis:
	return Basis(Vector3.UP, yaw) * Basis(Vector3.RIGHT, deg_to_rad(pitch_deg))


func _list_jets() -> void:
	var JS = load("res://fps/v66/bfflight/jetstall.gd")
	var SF = load("res://sim/merge021/slice_flight_v571.gd")
	var HV = load("res://fps/v66/craftw1/loader.gd")
	for a in game.aircraft:
		if not is_instance_valid(a):
			continue
		var id := String(a.get("actor_id"))
		var why := []
		if not a.plane_mode(): why.append("not plane mode")
		if bool(a.get("in_space")): why.append("in space")
		if a.get("dropmode_v65") != null: why.append("dropmode craft")
		if SF.class_of(id) == "dropship": why.append("dropship class")
		if HV.hover(id): why.append("craftw1 hover craft")
		print("JSDIVE jet list: %s (class %s, stall %.1f m/s, top %.0f): %s" % [id, SF.class_of(id), JS.stall_mps(a), float(a.tuning.get("maximum", 0.0)), "JETSTALL REACHES IT" if why.is_empty() else "not reached (" + ", ".join(why) + ")"])


## One held window: nose at pitch_deg, start stalled, 1.0 s of physics ticks at the current rate. Returns the speed change.
func _window(c, yaw: float, alt_p: Vector3, pitch_deg: float, v0: float) -> float:
	held_basis = _set_pitch(c, yaw, pitch_deg)
	held = c
	# v3 (PC review 6236849366 item 2; Claude2 8 Dec): state carried over from the takeoff on the pad is not part of the measurement. The PC's first
	# set after the takeoff (always the 60 Hz arm) read a crawl left from the pad (seraph: brake to 0 m/s in the window; crawl clears only after
	# free_s 1.2 s) and a jerk-limited acceleration (bfflight bf66.acc) still easing from the takeoff's push (sabre: the level reference lost 3.1
	# m/s where every later level window lost 4.0-4.4). Each window now starts from a settled craft: crawl/stuck cleared and printed, then an
	# unjudged pre-roll of half a second at the same pitch and speed (the jerk limiter settles), then the pose, speed and sink are set again.
	var bfs = c.get("bf66")
	var carry := "crash_state '%s', stuck_t %.2f, bf66.acc %+.2f" % [str(c.get("crash_state")), float(c.get("stuck_t")), float((bfs as Dictionary).get("acc", 0.0)) if bfs is Dictionary else 0.0]
	for pr in 2:
		(c as Node3D).global_transform = Transform3D(held_basis, alt_p)
		c.flight_state = "flight"
		c.crash_state = ""
		c.stuck_t = 0.0
		c.throttle = 0.0
		c.plane_speed = v0
		c.set_meta("jetstall_v66", 0.0)
		c.velocity = -held_basis.z * v0
		(c as Node3D).reset_physics_interpolation()
		if pr == 0:
			for i in maxi(1, Engine.physics_ticks_per_second / 2):
				await physics_frame
	var bfs2 = c.get("bf66")
	print("JSDIVE   setup pitch %+.0f deg: carried in %s; after the pre-roll crash_state '%s', bf66.acc %+.2f" % [pitch_deg, carry, str(c.get("crash_state")), float((bfs2 as Dictionary).get("acc", 0.0)) if bfs2 is Dictionary else 0.0])
	(c as Node3D).global_transform = Transform3D(held_basis, alt_p)
	c.flight_state = "flight"
	c.throttle = 0.0
	c.plane_speed = v0
	c.set_meta("jetstall_v66", 0.0)
	c.velocity = -held_basis.z * v0
	(c as Node3D).reset_physics_interpolation()
	await physics_frame
	var s0 := float(c.plane_speed)
	var n := Engine.physics_ticks_per_second
	for i in n:
		await physics_frame
	var s1 := float(c.plane_speed)
	held = null
	print("JSDIVE   window pitch %+.0f deg at %d Hz: speed %.2f -> %.2f m/s in 1.0 s (%+.2f), sink %.2f, state %s" % [pitch_deg, n, s0, s1, s1 - s0, float(c.get_meta("jetstall_v66", 0.0)), str(c.flight_state)])
	return s1 - s0


func _run() -> void:
	await _frames(240)
	for i in 5:
		if game.has_method("set_paused") and bool(game.get("paused")):
			game.set_paused(false)
		paused = false
		if ResourceLoader.exists("res://tests/v66common/unpause_v66.gd"):
			load("res://tests/v66common/unpause_v66.gd").close_menus(game)
		await _frames(5)
	_list_jets()
	var JS = load("res://fps/v66/bfflight/jetstall.gd")
	var cfg: Dictionary = L.section("jetstall")
	var g: float = float(cfg.get("gravity_mps2", 9.8)) * float(cfg.get("path_k", 1.0))
	var all_ok := true
	for id in crafts:
		var c = _craft(id)
		if c == null:
			print("JSDIVE %s: not on the map: FAIL" % id)
			all_ok = false
			continue
		var home: Transform3D = (c as Node3D).global_transform
		var AD = load("res://fps/v66/crash/airdmg.gd") if ResourceLoader.exists("res://fps/v66/crash/airdmg.gd") else null
		if AD != null and c.has_meta("cr66") and str(c.get_meta("cr66", {}).get("state", "ok")) != "ok" and AD.has_method("repair"):
			AD.repair(c)
		if not await _seat(c, home):
			print("JSDIVE %s: not seated: FAIL" % id)
			all_ok = false
			continue
		await _tap()
		for i in 600:
			await physics_frame
			if String(c.get("flight_state")) == "flight":
				break
		if String(c.get("flight_state")) != "flight":
			print("JSDIVE %s setup: the real takeoff did not reach flight (state %s): flight set by the gauge (setup, not judged)" % [id, str(c.flight_state)])
		var p: Vector3 = (c as Node3D).global_position
		var alt_p := Vector3(p.x, Terrain.height_at(p.x, p.z) + 2000.0, p.z)
		var yaw: float = home.basis.get_euler().y
		var stall: float = JS.stall_mps(c)
		var v0 := 0.6 * stall
		for hz in rates:
			Engine.physics_ticks_per_second = int(hz)
			await _frames(5)
			print("JSDIVE %s at %d Hz: stall %.1f m/s, start %.1f m/s (stalled, lift %.2f), applies %s" % [id, hz, stall, v0, (v0 / stall) * (v0 / stall), JS.applies(c)])
			var dl: float = await _window(c, yaw, alt_p, 0.0, v0)
			var dd: float = await _window(c, yaw, alt_p, -30.0, v0)
			var dc: float = await _window(c, yaw, alt_p, 20.0, v0)
			var want_d := g * sin(deg_to_rad(30.0))
			var want_c := -g * sin(deg_to_rad(20.0))
			var got_d := dd - dl
			var got_c := dc - dl
			var ok_d := absf(got_d - want_d) <= 0.2 * absf(want_d)
			var ok_c := absf(got_c - want_c) <= 0.2 * absf(want_c) and dc < dl
			all_ok = all_ok and ok_d and ok_c
			print("JSDIVE %s %d Hz DIVE: %s (gravity's gain along the path %+.2f m/s per s, bar %+.2f +/- 20 %%; = %.0f m/s2 vs g sin 30 = %.1f)" % [id, hz, "PASS" if ok_d else "FAIL", got_d, want_d, got_d, want_d])
			print("JSDIVE %s %d Hz CLIMB: %s (gravity's loss along the path %+.2f m/s per s, bar %+.2f +/- 20 %%, loses speed vs level %s)" % [id, hz, "PASS" if ok_c else "FAIL", got_c, want_c, dc < dl])
		Engine.physics_ticks_per_second = 60
		await _frames(5)
		c.velocity = Vector3.ZERO
		c.plane_speed = 0.0
		(c as Node3D).global_transform = home
		c.flight_state = "parked"
		(c as Node3D).reset_physics_interpolation()
		await _frames(5)
		if game.possession.seat != null:
			game.possession.release()
		await _frames(10)
	print("JSDIVE: %s (switch jetstall_nodouble_v68 %s)" % ["PASS" if all_ok else "FAIL", L.flag("jetstall_nodouble_v68")])
	quit(0 if all_ok else 1)
