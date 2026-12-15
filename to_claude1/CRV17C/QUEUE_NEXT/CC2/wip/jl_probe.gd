## S7 JOINERLEAN probe (refill 29, 15 Dec): a host + N joiners on a REAL ENet LAN (127.0.0.1, the SURVIVAL_JOIN.bat env), every process reports
## its own memory / object / node profile once the game runs, so the joiner's biggest items can be found and trimmed. Test code only.
## Env: JL_N (joiners the host waits for), JL_S (seconds of play before the report), JL_TAG. Lines: JLMEM / JLNODE / JLRES / JLDRAW.
## Fiction: a video game.
extends SceneTree
const L := preload("res://fps/v67/net/loader.gd")
const B := preload("res://fps/v67/net/boot.gd")
var demo: Node3D
var t_launch := 0


func _initialize() -> void:
	t_launch = Time.get_ticks_msec()
	var doc = JSON.parse_string(FileAccess.get_file_as_string("res://data/ui/tests_menu_v59.json"))
	for r in load("res://tests/v67net/net_row.gd")._rows(doc):
		if String(r.get("id", "")) == "v66_desert_play_medium":
			for k in (r.get("env", {}) as Dictionary):
				if OS.get_environment(String(k)) == "":
					OS.set_environment(String(k), String(r.env[k]))
	root.size = Vector2i(1280, 720)
	demo = (load("res://fps/scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(demo)
	create_timer(2400.0).timeout.connect(func(): print("JL watchdog"); quit(2))
	_run.call_deferred()


func _loaded() -> bool:
	var dl = root.find_child("DesLoadV66", true, false)
	if dl == null:
		return bool(demo.get("desert_v66"))
	var sc = dl.get("screen")
	return sc == null or not is_instance_valid(sc) or bool(sc.get("lifted"))


func _secs(s: float) -> void:
	var t0 := Time.get_ticks_msec()
	while Time.get_ticks_msec() - t0 < int(s * 1000.0):
		await process_frame


func _unpause() -> void:
	load("res://tests/v66common/unpause_v66.gd").unpause(demo)
	if demo.get("paused"):
		demo.set_paused(false)


func _run() -> void:
	var s = null
	while Time.get_ticks_msec() - t_launch < 900000:
		s = B.session
		if L.is_host() and _loaded():
			break
		if not L.is_host() and s != null:
			break
		await process_frame
	s = B.session
	if s == null:
		print("JL FAIL net off")
		quit(1)
		return
	var n := int(OS.get_environment("JL_N")) if OS.get_environment("JL_N") != "" else 1
	var play := float(OS.get_environment("JL_S")) if OS.get_environment("JL_S") != "" else 60.0
	if L.is_host():
		_unpause()
		if OS.get_environment("JL_LATE") == "1":
			await _late_host(s, play)
			_report(s)
			await _secs(2.0)
			quit(0)
			return
		print("JL host ready")
		var th := Time.get_ticks_msec()
		while s.roster.size() < n + 1 and Time.get_ticks_msec() - th < 1500000:
			await _secs(0.5)
		print("JL host: %d joiners in roster after %.0f s" % [s.roster.size() - 1, (Time.get_ticks_msec() - th) / 1000.0])
		await _secs(5.0)
		s.start_game()
		_unpause()
		await _secs(60.0)   # the joiners load after the start
		if OS.get_environment("JL_PROF") == "1":
			await _prof_window(play)
		elif OS.get_environment("JL_NET") == "1":
			await _net_window(play, s)
		else:
			await _play_window(play, "host")
	else:
		var tj := Time.get_ticks_msec()
		while not (s.is_started and _loaded()) and Time.get_ticks_msec() - tj < 1500000:
			await process_frame
		print("JL joiner in the game after %.0f s" % ((Time.get_ticks_msec() - t_launch) / 1000.0))
		_unpause()
		if OS.get_environment("JL_LATE") == "1":
			await _late_frames(10.0)
		await _play_window(play, "join")
	_report(s)
	await _secs(2.0)
	quit(0)


## AA6 JLNET (JL_NET=1, host): every second the host's wire bytes out/in (ENet totals, headers included), packets out, payload bytes by
## message type, the survival clock and the soldiers alive. Lines: JLNETS (one a second), JLNET (summary), JLNETT (payload by type).
func _find_script(n: Node, path: String) -> Node:
	if n.get_script() != null and String((n.get_script() as Script).resource_path) == path:
		return n
	for c in n.get_children():
		var f := _find_script(c, path)
		if f != null:
			return f
	return null


func _net_window(secs: float, s) -> void:
	var surv := _find_script(root, "res://fps/v67/survival/surv.gd")
	var dir := _find_script(root, "res://fps/merge02/director.gd")
	var w0 := int(s.wire_out)
	var i0 := int(s.wire_in)
	var p0: Dictionary = (s.payload_out as Dictionary).duplicate()
	var p_last: Dictionary = p0.duplicate()
	var pk_tot := 0
	if s.peer != null and s.peer.host != null:
		s.peer.host.pop_statistic(ENetConnection.HOST_TOTAL_SENT_PACKETS)
	var per: Array = []
	var t0 := Time.get_ticks_msec()
	var last_w := w0
	var last_i := i0
	var tick := t0
	while Time.get_ticks_msec() - t0 < int(secs * 1000.0):
		await process_frame
		if Time.get_ticks_msec() - tick >= 1000:
			var dt := (Time.get_ticks_msec() - tick) / 1000.0
			tick = Time.get_ticks_msec()
			var pk := 0
			if s.peer != null and s.peer.host != null:
				pk = int(s.peer.host.pop_statistic(ENetConnection.HOST_TOTAL_SENT_PACKETS))
			pk_tot += pk
			var bo := (int(s.wire_out) - last_w) / dt
			var bi := (int(s.wire_in) - last_i) / dt
			last_w = int(s.wire_out)
			last_i = int(s.wire_in)
			per.append(bo)
			var alive := 0
			if dir != null:
				for x in dir.soldiers:
					if x != null and bool(x.get("alive")):
						alive += 1
			var top := ""
			if OS.get_environment("JL_LATE") == "1":   # CC2: this second's three biggest payload types
				var rows: Array = []
				for ty in (s.payload_out as Dictionary):
					var d := int(s.payload_out[ty]) - int(p_last.get(ty, 0))
					if d > 0:
						rows.append([d, ty])
				rows.sort()
				rows.reverse()
				for r in rows.slice(0, 3):
					top += " ty%s:%d" % [str(r[1]), r[0]]
				p_last = (s.payload_out as Dictionary).duplicate()
			print("JLNETS t %.0f out_Bps %.0f in_Bps %.0f pkts_s %.0f joiners %d surv_clock %.0f soldiers_alive %d%s" % [(tick - t0) / 1000.0, bo, bi, pk / dt, s.roster.size() - 1, float(surv.clock) if surv != null else -1.0, alive, top])
	var n := per.size()
	var sorted := per.duplicate()
	sorted.sort()
	var mean := 0.0
	for x in per:
		mean += float(x)
	mean /= maxf(1.0, float(n))
	var j := maxi(1, s.roster.size() - 1)
	print("JLNET host joiners %d secs %.0f out_mean_Bps %.0f out_p95_Bps %.0f out_max_Bps %.0f per_joiner_mean_Bps %.0f total_mean_Mbit %.3f pkts_s %.0f in_total_Bps %.0f" % [j, secs, mean,
		float(sorted[int(n * 0.95)]) if n > 0 else 0.0, float(sorted[n - 1]) if n > 0 else 0.0, mean / j, mean * 8.0 / 1e6, pk_tot / maxf(1.0, secs), (int(s.wire_in) - i0) / maxf(1.0, secs)])
	var po: Dictionary = s.payload_out
	var rows: Array = []
	for t in po:
		rows.append([int(po[t]) - int(p0.get(t, 0)), int(t)])
	rows.sort()
	rows.reverse()
	for r in rows.slice(0, 12):
		print("JLNETT type %d payload_Bps %.0f" % [r[1], r[0] / maxf(1.0, secs)])


## CC1 JLPROF (JL_PROF=1, host): per-script ms a second over the window (every scripted node's _physics_process/_process, timed), plus
## the frame time not in scripts (engine: physics server, ENet, render). New nodes spawned in the window are not wrapped (they run as usual
## and land in "not in scripts"), so the window is re-wrapped every 10 s.
func _prof_window(secs: float) -> void:
	var D := load("res://tests/v70joinerlean/jl_prof_driver.gd")
	var t0 := Time.get_ticks_msec()
	load("res://tests/v70joinerlean/jl_t.gd").us.clear()
	var tot: Dictionary = {}
	var wall_us := 0
	var script_us := 0
	var frames := 0
	var phys_frames := Engine.get_physics_frames()
	while Time.get_ticks_msec() - t0 < int(secs * 1000.0):
		var d: Node = D.new()
		root.add_child(d)
		var n: int = d.wrap(demo)
		var a := Time.get_ticks_usec()
		await _secs(minf(10.0, secs - (Time.get_ticks_msec() - t0) / 1000.0))
		wall_us += Time.get_ticks_usec() - a
		d.unwrap()
		script_us += int(d.t_phys_us) + int(d.t_proc_us)
		frames += int(d.frames)
		for k in d.cost:
			if not tot.has(k):
				tot[k] = {"us": 0, "n": 0}
			tot[k].us += int(d.cost[k].us)
			tot[k].n = maxi(int(tot[k].n), int(d.cost[k].n))
		d.queue_free()
	var w := wall_us / 1e6
	var rows: Array = []
	for k in tot:
		rows.append([int(tot[k].us), k, int(tot[k].n)])
	rows.sort()
	rows.reverse()
	print("JLPROF host window %.0f s frames %d (%.1f fps) physics ticks %d; scripts %.1f ms/s; not in scripts %.1f ms/s (engine+idle)" % [w, frames, frames / w, Engine.get_physics_frames() - phys_frames, script_us / 1000.0 / w, (wall_us - script_us) / 1000.0 / w])
	var JT = load("res://tests/v70joinerlean/jl_t.gd")
	var tr: Array = []
	for k in JT.us:
		tr.append([int(JT.us[k]), k])
	tr.sort()
	tr.reverse()
	var tw := (Time.get_ticks_msec() - t0) / 1000.0
	for r in tr.slice(0, 30):
		print("JLT %7.2f ms/s  %s" % [r[0] / 1000.0 / tw, r[1]])
	var dir := _find_script(root, "res://fps/merge02/director.gd")
	if dir != null and dir.get("stats") is Dictionary:
		for k in dir.stats:
			if String(k).begins_with("t_"):
				print("JLDIR %s %s" % [k, str(dir.stats[k])])
	for r in rows.slice(0, 25):
		print("JLPROF %7.2f ms/s %5.2f ms/frame nodes %4d  %s" % [r[0] / 1000.0 / w, r[0] / 1000.0 / maxf(1.0, float(frames)), r[2], r[1]])


## JLFPS: frames drawn a second over the window, mean and worst frame ms, and the worst 1 % (a starved host shows here).
func _play_window(secs: float, who: String) -> void:
	var t0 := Time.get_ticks_usec()
	var last := t0
	var ft: Array = []
	while Time.get_ticks_usec() - t0 < int(secs * 1000000.0):
		await process_frame
		var now := Time.get_ticks_usec()
		ft.append((now - last) / 1000.0)
		last = now
	ft.sort()
	var n := ft.size()
	var mean := 0.0
	for x in ft:
		mean += float(x)
	mean /= maxf(1.0, float(n))
	print("JLFPS %s%s fps %.1f mean_ms %.2f p99_ms %.2f max_ms %.2f max_fps_setting %d" % [who, OS.get_environment("JL_TAG"), n / secs, mean,
		float(ft[int(n * 0.99)]) if n > 0 else 0.0, float(ft[n - 1]) if n > 0 else 0.0, Engine.max_fps])


func _report(s) -> void:
	var tag := "%s%s" % [L.mode(), OS.get_environment("JL_TAG")]
	print("JLMEM %s static %.1f MB peak %.1f MB objects %d resources %d nodes %d orphans %d players %d" % [tag,
		OS.get_static_memory_usage() / 1048576.0, OS.get_static_memory_peak_usage() / 1048576.0,
		int(Performance.get_monitor(Performance.OBJECT_COUNT)), int(Performance.get_monitor(Performance.OBJECT_RESOURCE_COUNT)),
		int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT)), int(Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT)), s.roster.size()])
	print("JLDRAW %s draws %d objects %d prims %d vmem %.1f MB tex %.1f MB buf %.1f MB" % [tag,
		int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)), int(Performance.get_monitor(Performance.RENDER_TOTAL_OBJECTS_IN_FRAME)),
		int(Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)), Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED) / 1048576.0,
		Performance.get_monitor(Performance.RENDER_TEXTURE_MEM_USED) / 1048576.0, Performance.get_monitor(Performance.RENDER_BUFFER_MEM_USED) / 1048576.0])
	# nodes per top-level subsystem (children of the root and of the game), with their mesh / multimesh weight
	var rows: Array = []
	for top in [root, demo]:
		for c in top.get_children():
			if c == demo:
				continue
			var st := {"n": 0, "mesh": 0, "tris": 0, "mm": 0, "body": 0, "scripts": {}}
			_walk(c, st)
			rows.append([int(st.n), "%s/%s" % ["root" if top == root else "game", c.name], st])
	rows.sort_custom(func(a, b): return a[0] > b[0])
	for r in rows.slice(0, 25):
		var st: Dictionary = r[2]
		var sk: Array = (st.scripts as Dictionary).keys()
		sk.sort_custom(func(a, b): return int(st.scripts[a]) > int(st.scripts[b]))
		print("JLNODE %s %-44s nodes %6d meshes %5d tris %8d mm_inst %6d bodies %5d top %s" % [tag, r[1], int(st.n), int(st.mesh), int(st.tris), int(st.mm), int(st.body), ", ".join(sk.slice(0, 3).map(func(k): return "%s x%d" % [k, int(st.scripts[k])]))])
	# unique textures / meshes reachable from mesh instances (estimated bytes)
	var tex := {}
	var meshes := {}
	_res(root, tex, meshes)
	var tl: Array = tex.keys()
	tl.sort_custom(func(a, b): return int(tex[a]) > int(tex[b]))
	var ttot := 0
	for k in tl:
		ttot += int(tex[k])
	var mtot := 0
	for k in meshes:
		mtot += int(meshes[k])
	print("JLRES %s textures %d ~%.1f MB, meshes %d ~%.1f MB (vertex bytes)" % [tag, tl.size(), ttot / 1048576.0, meshes.size(), mtot / 1048576.0])
	for k in tl.slice(0, 15):
		print("JLTEX %s %8.1f MB %s" % [tag, int(tex[k]) / 1048576.0, k])
	var ml: Array = meshes.keys()
	ml.sort_custom(func(a, b): return int(meshes[a]) > int(meshes[b]))
	for k in ml.slice(0, 15):
		print("JLMESH %s %8.1f MB %s" % [tag, int(meshes[k]) / 1048576.0, k])


func _walk(n: Node, st: Dictionary) -> void:
	st.n = int(st.n) + 1
	var sc = n.get_script()
	var key: String = (sc as Script).resource_path.get_file() if sc != null else n.get_class()
	st.scripts[key] = int(st.scripts.get(key, 0)) + 1
	if n is MeshInstance3D and (n as MeshInstance3D).mesh != null:
		st.mesh = int(st.mesh) + 1
		var m: Mesh = (n as MeshInstance3D).mesh
		for si in m.get_surface_count():
			var a = m.surface_get_arrays(si) if m is ArrayMesh else []
			if a is Array and a.size() > Mesh.ARRAY_INDEX and a[Mesh.ARRAY_INDEX] != null:
				st.tris = int(st.tris) + (a[Mesh.ARRAY_INDEX] as PackedInt32Array).size() / 3
	elif n is MultiMeshInstance3D and (n as MultiMeshInstance3D).multimesh != null:
		st.mm = int(st.mm) + (n as MultiMeshInstance3D).multimesh.instance_count
	elif n is CollisionObject3D:
		st.body = int(st.body) + 1
	for c in n.get_children():
		_walk(c, st)


func _tex_bytes(t) -> int:
	if t is Texture2D:
		return int((t as Texture2D).get_width() * (t as Texture2D).get_height() * 4 * 1.33)
	if t is Texture2DArray:
		return int((t as Texture2DArray).get_width() * (t as Texture2DArray).get_height() * (t as Texture2DArray).get_layers() * 4 * 1.33)
	return 0


func _mat_tex(m, tex: Dictionary) -> void:
	if m is StandardMaterial3D:
		for p in ["albedo_texture", "normal_texture", "orm_texture", "roughness_texture", "metallic_texture", "emission_texture", "ao_texture"]:
			var t = m.get(p)
			if t != null:
				tex["%s (%dx%d)" % [t.resource_path if t.resource_path != "" else str(t.get_instance_id()), t.get_width(), t.get_height()]] = _tex_bytes(t)
	elif m is ShaderMaterial and m.shader != null:
		for u in m.shader.get_shader_uniform_list():
			var t = m.get_shader_parameter(u.name)
			if t is Texture2D or t is Texture2DArray:
				tex["%s:%s" % [t.resource_path if t.resource_path != "" else "mat " + str(m.get_instance_id()), u.name]] = _tex_bytes(t)


func _res(n: Node, tex: Dictionary, meshes: Dictionary) -> void:
	if n is MeshInstance3D and (n as MeshInstance3D).mesh != null:
		var mi := n as MeshInstance3D
		var m := mi.mesh
		var key := m.resource_path if m.resource_path != "" else "mesh %d" % m.get_instance_id()
		if not meshes.has(key):
			var b := 0
			if m is ArrayMesh:
				for si in m.get_surface_count():
					b += int(m.surface_get_array_len(si)) * 32 + int(m.surface_get_array_index_len(si)) * 4
			meshes[key] = b
			for si in m.get_surface_count():
				_mat_tex(m.surface_get_material(si), tex)
		for si in mi.get_surface_override_material_count():
			_mat_tex(mi.get_surface_override_material(si), tex)
		_mat_tex(mi.material_override, tex)
	for c in n.get_children():
		_res(c, tex, meshes)


## CC2 LATE JOIN (JL_LATE=1): the host starts alone, tops the field up to JL_ALIVE soldiers (default 140) with Covenant squads 120-400 m out,
## prints "JL host late ready" (jl_lan.sh launches the joiners on it), then runs the JLNETS window (JL_S s) across the join.
func _late_host(s, play: float) -> void:
	s.start_game()
	for i in 20:
		_unpause()
		await _secs(1.0)
	var fi = root.get_node_or_null("DropInV67")
	if fi != null and fi.has_method("finish"):
		fi.finish(true)   # the host stands at the base, its run clock running (the fly-in is not under test)
	var dir := _find_script(root, "res://fps/merge02/director.gd")
	var want := int(OS.get_environment("JL_ALIVE")) if OS.get_environment("JL_ALIVE") != "" else 140
	var Cfg := preload("res://fps/merge02/cfg.gd")
	var types := ["cov_grunt", "cov_grunt", "cov_jackal", "cov_elite"]
	var c: Vector3 = demo.player.global_position
	var k := 0
	var alive := 0
	for x in dir.soldiers:
		if x != null and bool(x.get("alive")):
			alive += 1
	var made := 0
	while alive + made < want and k < 400:
		var sq := "cc2_%d" % (k / 8)
		var a := float(k / 8) * 0.83
		var r := 120.0 + float((k / 8) % 6) * 50.0
		var tid: String = types[k % types.size()]
		var gun := String((Cfg.doc().types[tid].guns as Array)[0])
		var pos := c + Vector3(cos(a) * r + float(k % 8) * 1.5, 0.05, sin(a) * r + float(k % 3) * 1.5)
		if dir.spawn(tid, gun, pos, a, sq, k % 8 == 0) != null:
			made += 1
		k += 1
		if k % 8 == 0:
			await process_frame
	await _secs(5.0)
	alive = 0
	for x in dir.soldiers:
		if x != null and bool(x.get("alive")):
			alive += 1
	_unpause()
	var sv := _find_script(root, "res://fps/v67/survival/surv.gd")
	print("JL host late ready: spawned %d, alive %d, clock %s held %s paused %s tree_paused %s dropin %s" % [made, alive, str(sv.clock), str(sv.clock_held), str(demo.get("paused")), str(paused), str(demo.get_meta("dropin_v67_state", "-"))])
	await _net_window(play, s)


## CC2: the joiner's first JL_LATE seconds in the game, per frame: every frame over 50 ms (JLLATEF ms t) and the worst frame per second (JLLATES).
func _late_frames(secs: float) -> void:
	var t0 := Time.get_ticks_msec()
	var last := t0
	var sec := 0
	var worst := 0
	var n := 0
	var big := 0
	while Time.get_ticks_msec() - t0 < int(secs * 1000.0):
		await process_frame
		var now := Time.get_ticks_msec()
		var ms := now - last
		last = now
		n += 1
		worst = maxi(worst, ms)
		if ms > 50:
			big += 1
			print("JLLATEF ms %d t %.2f" % [ms, (now - t0) / 1000.0])
		if (now - t0) / 1000 > sec:
			print("JLLATES s %d frames %d worst_ms %d" % [sec, n, worst])
			sec = (now - t0) / 1000
			n = 0
			worst = 0
	print("JLLATE frames_over_50ms %d" % big)
