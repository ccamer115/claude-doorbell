extends SceneTree
## V68 UNSTICKDEPTH game-wide count (Claude2 EDGECAPS_V68 95d; Claude1 review 6234405703 condition 2). Fiction: a video game. Test code only. WINDOWED.
## A normal 2-minute walk round Firebase Anvil in the played desert row (env of the TESTS menu row v66_desert_play_medium, then the run's env):
## the real player (Infantry controller, its own capsule and unstick hook) walks with W from the Anvil's player start to each of the 10 buildings
## in turn (by bearing round the Firebase), steering at the building, and when it meets a wall it keeps pushing for 2 s (players lean on walls),
## then goes on to the next building (each leg at most 12 s). Every 3rd leg is crouched. 120 s in all.
## Counts fps/v61/veh/unstick.gd's own sensors over the walk: set-downs (nudges) and, with unstickdepth_v68 on, touch_skips (stops that were only
## touches and were left alone), with where each set-down happened.
## Row ON: unstickdepth_v68 on. Row OFF (the red): REACH_UNSTICKDEPTH_V68=off (V61's test). Expected: ON set-downs far lower than OFF (ideally 0).
## The Anvil stands in the desert row only with REACH_ANVIL_SURVONLY=off, REACH_ANVIL_LAYOUT_V66=on, REACH_ANVILCOLL_V66=on (the .bat sets them).
## --route=rear95 (#95 rows): instead, 10 STANDING walks into the Pelican wreck's rear bay (hull frame x -2.25..+0.5, from hull z -19 along +z,
## 9 s in, 6 s back out; the #95 switches and REACH_EDGECAPS_V68=on from the .bat): the in-game twin of the cloud WALK95 gauge.
##   godot --path <tree> --script res://tests/v68/unstick/fbwalk.gd [-- --route=rear95]   (windowed 1280x720)
## Lines: UNSTICKWALK leg ..., UNSTICKWALK setdown at ..., UNSTICKWALK: set-downs N, touch_skips M, legs L, walked D m (unstickdepth_v68 on|off)
const U := preload("res://fps/v61/veh/unstick.gd")
const LEG_S := 12.0
const PUSH_S := 2.0
const TOTAL_S := 120.0
var game


func _initialize() -> void:
	var menu = JSON.parse_string(FileAccess.get_file_as_string("res://data/ui/tests_menu_v59.json"))
	var env := _row_env(menu, "v66_desert_play_medium")
	for k in env:
		if OS.get_environment(k) == "":
			OS.set_environment(k, str(env[k]))
	root.size = Vector2i(1280, 720)
	game = (load("res://fps/scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(game)
	create_timer(900.0).timeout.connect(func(): print("UNSTICKWALK: FAIL watchdog"); quit(3))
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


func _f(n: int) -> void:
	for i in n:
		await process_frame


func _run() -> void:
	var LS = load("res://client/v60/loadscreen/loadscreen.gd") if ResourceLoader.exists("res://client/v60/loadscreen/loadscreen.gd") else null
	await _f(20)
	var wt := 0.0
	while LS != null and LS.active() and wt < 180.0:
		await create_timer(0.5, true, false, true).timeout
		wt += 0.5
	load("res://tests/v66common/unpause_v66.gd").unpause(game)
	await _f(120)
	if "--route=rear95" in OS.get_cmdline_user_args():
		await _rear95()
		return
	var anvil := root.find_child("AnvilLayoutV66", true, false)
	if anvil == null:
		print("UNSTICKWALK: VOID no Firebase Anvil in this run (check REACH_ANVIL_SURVONLY=off, REACH_ANVIL_LAYOUT_V66=on)")
		quit(1)
		return
	var T = load("res://sim/v66/desert/terrain.gd")
	var Ld = load("res://sim/v66/desert/loader.gd")
	var cfg: Dictionary = Ld.json("anvil_layout.json")
	var fb: Dictionary = T.pois().get("firebase_anvil", {"x": 0.0, "z": 0.0})
	var org := Vector3(float(fb["x"]), 0.0, float(fb["z"]))
	var st = load("res://fps/v66/desert/anvil_layout.gd").start_xz()
	var s2: Vector2 = st if st is Vector2 else Vector2(0.0, 60.0)
	var targets: Array = []
	for b in cfg.get("buildings", []):
		var p: Dictionary = b["pos"]
		targets.append({"id": String(b["id"]), "p": org + Vector3(float(p["x"]), 0.0, float(p["z"]))})
	targets.sort_custom(func(a, c): return atan2(a.p.z - org.z, a.p.x - org.x) < atan2(c.p.z - org.z, c.p.x - org.x))
	var pl = game.player
	var p0 := Vector3(org.x + s2.x, 0.0, org.z + s2.y)
	p0.y = float(T.height_at(p0.x, p0.z)) + 0.5
	pl.global_position = p0
	pl.velocity = Vector3.ZERO
	await _f(90)
	var n0: int = U.nudges
	var s0: int = U.touch_skips
	var seen: int = U.nudges
	var walked := 0.0
	var t := 0.0
	var leg := 0
	game.qa_mode = true
	var prev: Vector3 = pl.global_position
	while t < TOTAL_S and not targets.is_empty():
		var tg: Dictionary = targets[leg % targets.size()]
		var crouch := leg % 3 == 2
		var lt := 0.0
		var pushed := 0.0
		var best := INF
		var stall := 0.0
		var why := "timeout"
		while lt < LEG_S and t < TOTAL_S:
			var to: Vector3 = tg.p - pl.global_position
			to.y = 0.0
			pl.rotation.y = atan2(-to.x, -to.z)
			game.test_command = {"move": Vector2(0, -1), "lower": crouch}
			await physics_frame
			var dt := 1.0 / float(Engine.physics_ticks_per_second)
			lt += dt
			t += dt
			var now: Vector3 = pl.global_position
			walked += Vector2(now.x - prev.x, now.z - prev.z).length()
			prev = now
			if U.nudges > seen:
				seen = U.nudges
				print("UNSTICKWALK setdown at %s by %s (leg %d %s)" % [str(now.snapped(Vector3.ONE * 0.01)), str(U.last_nudge.snapped(Vector3.ONE * 0.01)), leg, tg.id])
			var d := to.length()
			if d < best - 0.5:
				best = d
				stall = 0.0
			else:
				stall += dt
			if stall > 1.0:   # met something: keep pushing (leaning on it) for PUSH_S, then the next leg
				pushed += dt
				if pushed >= PUSH_S:
					why = "pushed %.1f s at %.1f m from %s" % [PUSH_S, d, tg.id]
					break
		print("UNSTICKWALK leg %d %s %s: %s" % [leg, tg.id, "crouched" if crouch else "standing", why])
		leg += 1
	game.test_command = {}
	game.qa_mode = false
	var on: bool = bool(U.depth_on())
	print("UNSTICKWALK: set-downs %d, touch_skips %d, legs %d, walked %.0f m in %.0f s (unstick_v61 %s, unstickdepth_v68 %s)" % [U.nudges - n0, U.touch_skips - s0, leg, walked, t, str(U.on()), "on" if on else "off"])
	quit(0)


## #95: standing walks into the rear bay and back, counting the game's set-downs (the in-game twin of the cloud WALK95 gauge)
func _rear95() -> void:
	var site: Node3D = root.find_child("PelicanCrashSiteV66", true, false) as Node3D
	var hn: Node3D = site.get_node_or_null("hull") as Node3D if site != null else null
	if hn == null:
		print("UNSTICKWALK: VOID no Pelican crash site hull (check the #95 switches)")
		quit(1)
		return
	var T = load("res://sim/v66/desert/terrain.gd")
	var hx := hn.global_transform
	var pl = game.player
	var mid: Vector3 = hx * Vector3(0, 0, -14.0)
	pl.global_position = Vector3(mid.x, float(T.height_at(mid.x, mid.z)) + 1.0, mid.z)   # ground collision is built round watched bodies
	await _f(120)
	var n0: int = U.nudges
	var s0: int = U.touch_skips
	var seen: int = U.nudges
	var inn := 0
	var lines := 0
	game.qa_mode = true
	for x0 in [-2.25, -1.75, -1.25, -0.75, -0.5, -0.25, 0.0, 0.25, 0.5, -1.0]:
		lines += 1
		var st: Vector3 = hx * Vector3(x0, 0, -19.0)
		st.y = float(T.height_at(st.x, st.z)) + 0.4
		var wd: Vector3 = hx.basis * Vector3(0, 0, 1)
		wd.y = 0.0
		wd = wd.normalized()
		pl.global_position = st
		pl.velocity = Vector3.ZERO
		var deep := -19.0
		for leg in [1.0, -1.0]:
			var d: Vector3 = wd * leg
			for k in (540 if leg > 0 else 360):
				pl.rotation.y = atan2(-d.x, -d.z)
				game.test_command = {"move": Vector2(0, -1), "lower": false}
				await physics_frame
				deep = maxf(deep, (hx.affine_inverse() * pl.global_position).z) if leg > 0 else deep
				if U.nudges > seen:
					seen = U.nudges
					print("UNSTICKWALK setdown at hull %s by %s (line x %+.2f, %s)" % [str((hx.affine_inverse() * pl.global_position).snapped(Vector3.ONE * 0.01)), str(U.last_nudge.snapped(Vector3.ONE * 0.01)), x0, "in" if leg > 0 else "out"])
		if deep >= -5.0:
			inn += 1
		print("UNSTICKWALK rear95 line x %+.2f standing: deepest hull z %.2f %s" % [x0, deep, "IN" if deep >= -5.0 else "blocked"])
	game.test_command = {}
	game.qa_mode = false
	print("UNSTICKWALK: set-downs %d, touch_skips %d, rear95 standing lines in %d of %d (unstick_v61 %s, unstickdepth_v68 %s, edgecaps %s)" % [U.nudges - n0, U.touch_skips - s0, inn, lines, str(U.on()), "on" if U.depth_on() else "off", OS.get_environment("REACH_EDGECAPS_V68")])
	quit(0)
