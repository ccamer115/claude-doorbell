## V65 FRIENDFIX: the friend-build floor probe. Everything here is fiction (a video game).
## Off unless REACH_FRIENDPROBE_V65 is set (fps/v58/friend_pack.gd adds this node only then); nothing else reads it. Modes:
##   spirit  : the app with --scenario=merge02_reach (row spirit_wave_3d): select the Spirit (set-up, as tools/realinput/repro_board.gd does),
##             F9 then F8 as REAL key events (Input.parse_input_event, the tools/realinput/ri.gd tap), then the player's y / on_floor once a second.
##   board   : fps/board/board.tscn (the Kerel r2 garrison row): the soldier's y / on_floor once a second from spawn (F8 tapped too, as a player might).
##   start   : just reports that the game reached a system view (the flight-feel open-space rows) and quits.
## Prints "FRIENDPROBE ..." lines and a "FRIENDPROBE VERDICT PASS|FAIL <why>" line, then quits.
extends Node

var mode := ""


func _ready() -> void:
	mode = OS.get_environment("REACH_FRIENDPROBE_V65").strip_edges().to_lower()
	print("FRIENDPROBE mode=%s exported=%s" % [mode, str(preload("res://sim/v58/export_paths.gd").exported())])   # V65 FRIENDFIX: the real answer
	_run.call_deferred()


func _wait_s(s: float) -> void:
	await get_tree().create_timer(s, true, false, true).timeout


func _tap(k: Key) -> void:
	for down in [true, false]:
		var e := InputEventKey.new()
		e.keycode = k
		e.physical_keycode = k
		e.pressed = down
		Input.parse_input_event(e)
		for i in 3:
			await get_tree().physics_frame


func _find_with(n: Node, prop: String) -> Node:
	if prop in n and n.get(prop) is CharacterBody3D:
		return n
	for c in n.get_children():
		var r := _find_with(c, prop)
		if r != null:
			return r
	return null


func _find_method(n: Node, m: String) -> Node:
	if n.has_method(m):
		return n
	for c in n.get_children():
		var r := _find_method(c, m)
		if r != null:
			return r
	return null


func _floor_ray(p: CharacterBody3D) -> String:
	var q := PhysicsRayQueryParameters3D.create(p.global_position + Vector3(0, 0.5, 0), p.global_position + Vector3(0, -6, 0))
	q.exclude = [p.get_rid()]
	var hit := p.get_world_3d().direct_space_state.intersect_ray(q)
	return "none" if hit.is_empty() else "%.2f" % float((hit.position as Vector3).y)


func _sample(p: CharacterBody3D, secs: int) -> void:
	var ys: Array = []
	var floors: Array = []
	for t in secs + 1:
		if p == null or not is_instance_valid(p):
			print("FRIENDPROBE VERDICT FAIL player gone")
			get_tree().quit(1)
			return
		ys.append(p.global_position.y)
		floors.append(p.is_on_floor())
		print("FRIENDPROBE t=%ds pos=%s on_floor=%s vel_y=%.2f ray_floor_y=%s" % [t, str(p.global_position), str(p.is_on_floor()), p.velocity.y, _floor_ray(p)])
		if t < secs:
			await _wait_s(1.0)
	var y_end: float = ys[ys.size() - 1]
	var y_8: float = ys[maxi(ys.size() - 3, 0)]
	var ok: bool = bool(floors[floors.size() - 1]) and absf(y_end - y_8) < 0.25 and y_end > ys[0] - 3.0
	print("FRIENDPROBE VERDICT %s y_start=%.2f y_end=%.2f on_floor_end=%s" % ["PASS" if ok else "FAIL", ys[0], y_end, str(floors[floors.size() - 1])])
	get_tree().quit(0 if ok else 1)


func _run() -> void:
	match mode:
		"desert":   # DESERTMAP friend build: the desert play row (main.tscn + the row env): Esc closes the menu, W walks, then the body, the ground, the readout and the sound
			var g: Node = null
			for i in 240:
				await _wait_s(0.5)
				g = _find_method(get_tree().root, "interact")
				if g != null and g.get("player") != null:
					break
			if g == null or g.get("player") == null:
				print("FRIENDPROBE VERDICT FAIL no game host")
				get_tree().quit(1)
				return
			var wn = get_tree().root.find_child("DesWarm", true, false)
			var w_t := 0
			while wn != null and is_instance_valid(wn) and not bool(wn.done) and w_t < 240:   # wait for the warm-up, as a player waits on the menu line
				await _wait_s(0.5)
				w_t += 1
			var LSV = load("res://client/v60/loadscreen/loadscreen.gd")
			var ls_t := 0
			while LSV.active() and ls_t < 300:   # DESERTMAP desload_v66: the load screen is up until the desert is warm (it swallows keys, as for a player)
				await _wait_s(0.5)
				ls_t += 1
			print("FRIENDPROBE warm waited %.1f s, load screen %.1f s" % [w_t * 0.5, ls_t * 0.5])
			for i in 6:
				await _wait_s(2.0)
				print("FRIENDPROBE t=%d fps %d draws %d paused %s" % [2 * i + 2, int(Engine.get_frames_per_second()), int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)), str(g.get("paused"))])
			if OS.get_environment("FRIENDPROBE_OFF") != "":   # measurement arm: _process off on the script groups whose index is in [a, b) (sorted by script path)
				var ab := OS.get_environment("FRIENDPROBE_OFF").split(",")
				var paths := {}
				for nd in get_tree().root.find_children("*", "", true, false):
					if nd.get_script() != null and nd != self and String(nd.get_script().resource_path) != "":
						paths[String(nd.get_script().resource_path)] = true
				var keys := paths.keys()
				keys.sort()
				var lo := int(ab[0]); var hi := mini(int(ab[1]), keys.size())
				var offset := {}
				for ki in range(lo, hi): offset[keys[ki]] = true
				var n_off := 0
				for nd in get_tree().root.find_children("*", "", true, false):
					if nd.get_script() != null and offset.has(String(nd.get_script().resource_path)):
						nd.set_process(false)
						nd.set_physics_process(false)
						n_off += 1
				print("FRIENDPROBE off groups %d..%d of %d (%d nodes): %s" % [lo, hi, keys.size(), n_off, ", ".join(PackedStringArray(keys.slice(lo, hi))).left(900)])
			if OS.get_environment("FRIENDPROBE_SETPAUSE") != "":   # measurement arm: unpause without the Esc menu
				g.set_paused(false)
			else:
				await _tap(KEY_ESCAPE)
			for i in 10:
				await _wait_s(1.0)
				var dd = g.get("soldiers")
				var dst := ""
				if dd != null:
					dst = "dir step max %.0f ms n %d soldiers %d" % [float(dd.stats.get("step_us_max", 0)) / 1000.0, int(dd.stats.get("step_n", 0)), dd.soldiers.size()]
					dd.stats["step_us_max"] = 0
				print("FRIENDPROBE after Esc t=%d fps %d draws %d proc %.0f phys %.0f %s" % [i + 1, int(Engine.get_frames_per_second()), int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)), Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0, Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS) * 1000.0, dst])
			if OS.get_environment("FRIENDPROBE_TRBE2") != "":   # TRB-E2 smoke (Claude2 7 Dec, laptop copy only): fly, fire, land the Vulture, then quit
				var sm = load("res://tests/trbe2_smoke/smoke.gd").new()
				add_child(sm)
				var ok: bool = await sm.run(g)
				get_tree().quit(0 if ok else 1)
				return
			if OS.get_environment("FRIENDPROBE_SCRIPT") != "":   # laptop probe hook (Claude2 7 Dec, test only): run that probe's run(g), then quit
				var sm2 = load(OS.get_environment("FRIENDPROBE_SCRIPT")).new()
				add_child(sm2)
				var ok2: bool = await sm2.run(g)
				get_tree().quit(0 if ok2 else 1)
				return
			var T = load("res://sim/v66/desert/terrain.gd")
			var p0: Vector3 = g.player.global_position
			var e := InputEventKey.new()
			e.keycode = KEY_W
			e.physical_keycode = KEY_W
			e.pressed = true
			Input.parse_input_event(e)
			await _wait_s(3.0)
			e = e.duplicate()
			e.pressed = false
			Input.parse_input_event(e)
			await _wait_s(1.0)
			if OS.get_environment("FRIENDPROBE_LONGWALK") != "":   # measurement arm: 20 s more of walking and turning, the frame rate each second
				var ew := InputEventKey.new(); ew.keycode = KEY_W; ew.physical_keycode = KEY_W; ew.pressed = true
				Input.parse_input_event(ew)
				for i in 20:
					await _wait_s(1.0)
					g.player.rotation.y += 0.6
					print("FRIENDPROBE walk t=%d fps %d draws %d" % [i + 1, int(Engine.get_frames_per_second()), int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))])
				ew = ew.duplicate(); ew.pressed = false; Input.parse_input_event(ew)
			var p1: Vector3 = g.player.global_position
			var walked := Vector2(p1.x - p0.x, p1.z - p0.z).length()
			var dy := absf(p1.y - T.height_at(p1.x, p1.z))
			var d = g.get("soldiers")
			var alive := 0
			if d != null:
				for s3 in d.soldiers:
					if is_instance_valid(s3) and s3.alive: alive += 1
			var desert_on: bool = load("res://fps/v66/desert/demo_desert.gd").active
			var readout := ""
			for lb in get_tree().root.find_children("*", "Label", true, false):
				if String((lb as Label).text).contains("draw calls"):
					readout = (lb as Label).text
			var peak := AudioServer.get_bus_peak_volume_left_db(0, 0)
			for i in 10:
				await _wait_s(0.2)
				peak = maxf(peak, AudioServer.get_bus_peak_volume_left_db(0, 0))
			print("FRIENDPROBE desert=%s walked %.1f m, %.2f m off the ground, %d soldiers, vehicles %d, craft %d, readout '%s', sound peak %.1f dB, paused %s" % [str(desert_on), walked, dy, alive, g.veh58.size(), g.aircraft.size(), readout, peak, str(g.get("paused"))])
			var ok: bool = desert_on and walked > 6.0 and dy < 2.5 and readout != "" and g.veh58.size() > 10
			print("FRIENDPROBE VERDICT %s" % ("PASS" if ok else "FAIL"))
			get_tree().quit(0 if ok else 1)
		"board":
			var b: Node = null
			for i in 120:
				await _wait_s(0.5)
				b = _find_with(get_tree().root, "player")
				if b != null:
					break
			if b == null:
				print("FRIENDPROBE VERDICT FAIL no board player")
				get_tree().quit(1)
				return
			await _wait_s(2.0)
			await _tap(KEY_F8)
			print("FRIENDPROBE F8 tapped (board)")
			await _sample(b.player, 10)
		"spirit", "start":
			var app: Node = null
			var m = null
			for i in 240:
				await _wait_s(0.5)
				app = _find_method(get_tree().root, "system_view")
				if app != null:
					m = app.system_view()
					if m != null:
						break
			if m == null:
				print("FRIENDPROBE VERDICT FAIL no system view")
				get_tree().quit(1)
				return
			print("FRIENDPROBE system view up: %s" % str(m.name))
			if mode == "start":
				await _wait_s(8.0)
				print("FRIENDPROBE VERDICT PASS started (system view alive after 8 s)")
				get_tree().quit(0)
				return
			await _wait_s(4.0)
			var sp = null
			for sh in m.sim.ships:
				if String(sh.stats.id) == "spirit_of_fire" and sh.is_active():
					sp = sh
			if sp == null:
				print("FRIENDPROBE VERDICT FAIL no Spirit of Fire")
				get_tree().quit(1)
				return
			m.selection = [sp]
			m.selected = sp
			await _tap(KEY_F9)
			print("FRIENDPROBE F9 tapped")
			await _wait_s(3.0)
			await _tap(KEY_F8)
			print("FRIENDPROBE F8 tapped")
			await _wait_s(1.0)
			var drop = m.view3d_m01.get_node_or_null("DropM04") if m.view3d_m01 != null else null
			if drop == null or drop.demo == null:
				print("FRIENDPROBE VERDICT FAIL F8 did not drop (drop=%s)" % str(drop != null))
				get_tree().quit(1)
				return
			await _sample(drop.demo.player, 10)
		_:
			print("FRIENDPROBE unknown mode")
