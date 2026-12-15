## V70 LANCEFIX measure probe (Costa 02:09Z 15 Dec: "a big stutter when firing the lance" + "the wheels aren't down for me to fly forward").
## Test code only. Desert survival as PLAY.bat runs it (row v66_desert_play_medium, no waves). Fiction: a video game.
##   godot --headless --fixed-fps 60 --path . --script res://tests/v70lancefix/probe_lf.gd -- [--buy=sabre] [--roll=25]
## Prints the state of every wheeled fixed-wing craft (rolltakeoff's list) on the map, buys one through req.request (the R-menu path), logs its
## flight_state / gear / supports for 2 s, holds W for --roll seconds (rolltakeoff), then fires 4 bursts parked and logs each frame's wall time.
extends SceneTree

const Terrain := preload("res://sim/v66/desert/terrain.gd")
const Guns := preload("res://fps/v66/lance/guns.gd")
var game
var buy_id := "sabre"
var roll_s := 25.0
var block := false
var shot := false
var _t := 0
var ms: Array = []   # wall ms of each physics frame (from the previous frame's signal)


func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--buy="):
			buy_id = a.substr(6)
		elif a == "--shot":
			shot = true
		elif a == "--block":
			block = true
		elif a.begins_with("--roll="):
			roll_s = float(a.substr(7))
	var menu = JSON.parse_string(FileAccess.get_file_as_string("res://data/ui/tests_menu_v59.json"))
	var env := _row_env(menu, "v66_desert_play_medium")
	for k in env:
		if OS.get_environment(k) == "":
			OS.set_environment(k, str(env[k]))
	OS.set_environment("REACH_DESERT_ARM", "nowaves")
	game = (load("res://fps/scenes/main.tscn") as PackedScene).instantiate()

	root.add_child(game)
	create_timer(900.0).timeout.connect(func():
		print("LFPROBE: FAIL (watchdog)")
		quit(3))
	physics_frame.connect(_tick)
	_run.call_deferred()


func _tick() -> void:
	var now := Time.get_ticks_usec()
	if _t > 0:
		ms.append(float(now - _t) / 1000.0)
	_t = now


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


func _gear(c) -> String:
	var cl = c.get_node_or_null("LanceClipsV66")
	if cl != null:
		return "%.2f" % float(cl.get("gear"))
	var vs = c.get_node_or_null("VehSweepClipsV66")
	return "vs" if vs != null else "-"


func _state(tag: String, c) -> void:
	var p: Vector3 = (c as Node3D).global_position
	var g := float(Terrain.floor_at(p.x, p.z))
	var lo := INF
	for gp in (c.get("gear") if c.get("gear") is Array else []):
		lo = minf(lo, (c as Node3D).to_global(gp).y)
	print("LF %s %s: state %s landed %s supports %d contact %s gear %s occ %s vis %s y %.2f floor %.2f lowest gear %.2f speed %.1f roll %s msg '%s'" % [tag, String(c.actor_id),
		String(c.flight_state), str(c.landed), int(c.support_count()), str(c.get("contact_count")), _gear(c), str(c.occupied), str((c as Node3D).visible),
		p.y, g, lo, (c.velocity as Vector3).length(), str(load("res://fps/v69/rolltakeoff/rolltakeoff.gd").rolling(c)), String(c.get("flight_message"))])


func _run() -> void:
	await _frames(600)
	load("res://tests/v66common/unpause_v66.gd").unpause(game)
	paused = false
	print("LF dropin: ", await load("res://tests/v67surv/dropin_wait.gd").clear(self, game))
	for c in game.aircraft:
		if is_instance_valid(c) and String(c.actor_id) in ["sabre", "longsword"]:
			_state("map", c)
	var rq = load("res://fps/v58/req/req.gd").of(game)
	if block:
		for p in load("res://fps/v58/req/cfg.gd").pads():
			if String(p.get("class", "")) in ["air_l", "air_xl"]:
				var b := StaticBody3D.new()
				b.collision_layer = 1
				var cs := CollisionShape3D.new()
				var box := BoxShape3D.new()
				box.size = Vector3(20, 6, 20)
				cs.shape = box
				b.add_child(cs)
				game.add_child(b)
				b.global_transform = load("res://fps/v58/req/req.gd").pad_pose(p).translated(Vector3.UP * 3.0)
		await _frames(2)
	var seat := String(load("res://fps/points/points.gd").local_seat)
	var res: Dictionary = rq.request(seat, buy_id)
	print("LF buy: ", res)
	var c = res.get("vehicle")
	if c == null:
		print("LFPROBE: FAIL (no craft)")
		quit(1)
		return
	for i in 6:
		_state("buy+%d" % (i * 20), c)
		await _frames(20)
	print("LF seated %s" % str(game.possession.seat == c))
	var RT = load("res://fps/v69/rolltakeoff/rolltakeoff.gd")
	var par = (c as Node).get_parent()
	print("LF roll diag: on %s mine %s wheeled %s dropmode %s in_space %s bay %s crash '%s' parent %s desert_v66 %s mode %s rt69 %s" % [RT.on(), RT.mine(c), RT.wheeled(String(c.actor_id)),
		str(c.get("dropmode_v65")), str(c.get("in_space")), str(c.get("bay_scale")), str(c.get("crash_state")), par.name if par != null else "-", str(par.get("desert_v66") if par != null else null),
		str(game.possession.mode), str(c.get_meta("rt69") if c.has_meta("rt69") else "-")])
	if shot:
		await _shots(c)
		quit(0)
		return
	# the roll: W held
	Input.action_press("forward")
	await _frames(2)
	print("LF vec ", Input.get_vector("left","right","forward","back"))
	var best := 0.0
	var n := int(roll_s * 60.0)
	for i in n:
		await physics_frame
		best = maxf(best, (c.velocity as Vector3).length())
		if i % 120 == 0:
			_state("W%.0fs" % (i / 60.0), c)
			print("LF   rt69 %s throttle %s plane_speed %s" % [str(c.get_meta("rt69") if c.has_meta("rt69") else "-"), str(c.get("throttle")), str(c.get("plane_speed"))])
	Input.action_release("forward")
	print("LF roll best %.1f m/s in %.0f s" % [best, roll_s])

	quit(0)


func _shots(c) -> void:
	await _frames(120)
	var base_from := ms.size()
	await _frames(60)
	var base: Array = ms.slice(base_from)
	base.sort()
	print("LF shot base: median %.2f ms, max %.2f ms over 60 parked frames" % [base[30], base[59]])
	if "--parts" in OS.get_cmdline_user_args():
		var t0 := Time.get_ticks_usec()
		var R = load("res://fps/v66/gunlook/rounds.gd").of(c)
		var t1 := Time.get_ticks_usec()
		var snd = load("res://fps/v70/craftgunsnd/craftgunsnd.gd").slot_stream("shot", game.combat.sounds.get("shot"))
		var t2 := Time.get_ticks_usec()
		Guns._runner(c)
		var t3 := Time.get_ticks_usec()
		print("LF parts: Rounds node %.2f ms, gun sound %.2f ms (%s), runner %.2f ms" % [(t1 - t0) / 1000.0, (t2 - t1) / 1000.0, str(snd), (t3 - t2) / 1000.0])
	for b in 5:
		var r0 := int(Guns.stats.rounds)
		var from := ms.size()
		Input.action_press("fire")
		await _frames(20)
		Input.action_release("fire")
		await _frames(60)
		var w: Array = ms.slice(from, from + 12)
		var worst := 0.0
		var at := 0
		for i in w.size():
			if float(w[i]) > worst:
				worst = float(w[i])
				at = i
		print("LF shot burst %d: worst %.2f ms at frame +%d of the press, rounds %d, first frames %s" % [b + 1, worst, at, int(Guns.stats.rounds) - r0, str(w.slice(0, 6).map(func(x): return snappedf(x, 0.01)))])
