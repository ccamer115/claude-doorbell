## V68 VEHSMOKE gauge (vehsmoke_v68). Fiction: a video game.
## Boots the real desert row (v66_desert_play_medium), boards the Bull (row scorpion) as driver, sets its hit points to 40% (smoking) then 20% (burning).
## VS_MODE on (default) | off. VS_CONTROL (reds) = samey | thick | front | noview | fire25. VS_STILLS=<folder>: also saves seat-view and side-view pictures (needs a window: Xvfb).
## Gates (on): VS-HANDLED old stamps stop, new puffs appear; VS-VARY puffs differ; VS-THIN alpha and size under the caps; VS-REAR born at the engine area, not the front third;
##             VS-VIEW the seated player's own smoke is drawn thinner; VS-BURN the burning state spawns its own darker puffs. off: VS-OFF old stamps, nothing built.
extends SceneTree
const VS_PATH := "res://fps/v68/vehsmoke/vehsmoke.gd"
var demo
var fails := 0
var mode := "on"
var stills := ""
var VS = null

func _initialize() -> void:
	mode = OS.get_environment("VS_MODE") if OS.get_environment("VS_MODE") != "" else "on"
	stills = OS.get_environment("VS_STILLS")
	OS.set_environment("REACH_VEHSMOKE_V68", "off" if mode == "off" else "on")
	var doc = JSON.parse_string(FileAccess.get_file_as_string("res://data/ui/tests_menu_v59.json"))
	for r in load("res://tests/v67net/net_row.gd")._rows(doc):
		if String(r.get("id", "")) == "v66_desert_play_medium":
			for k in (r.get("env", {}) as Dictionary):
				if OS.get_environment(String(k)) == "":
					OS.set_environment(String(k), String(r.env[k]))
	root.size = Vector2i(1280, 720)
	demo = (load("res://fps/scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(demo)
	create_timer(float(OS.get_environment("VS_WATCHDOG_S")) if OS.get_environment("VS_WATCHDOG_S") != "" else 420.0).timeout.connect(func(): _end("watchdog"))
	_run.call_deferred()

func _gate(name: String, ok: bool, detail: String) -> void:
	print("%s %s  %s" % [name, "PASS" if ok else "FAIL", detail])
	if not ok:
		fails += 1

func _end(why: String) -> void:
	print("VS ended by %s, mode %s control '%s'" % [why, mode, OS.get_environment("VS_CONTROL")])
	print("VEHSMOKE %s (%d failed)" % ["PASS" if fails == 0 and why == "done" else "FAIL", fails])
	quit(0 if fails == 0 and why == "done" else 1)

func _loaded() -> bool:
	var dl = root.find_child("DesLoadV66", true, false)
	if dl == null:
		return bool(demo.get("desert_v66"))
	var sc = dl.get("screen")
	return sc == null or not is_instance_valid(sc) or bool(sc.get("lifted"))

func _unpause() -> void:
	load("res://tests/v66common/unpause_v66.gd").unpause(demo)
	demo.set_paused(false)

func _frames(n: int) -> void:
	for i in n:
		await physics_frame

func _board(v) -> void:
	v.set_paused(false)
	var ds: Array = v.seats.filter(func(x): return String(x.id) == "driver" or String(x.get("role", "")) == "driver")
	var drv = ds[0]
	demo.player.global_position = v.to_global((drv.boards[0] if not (drv.boards as Array).is_empty() else drv.seat))
	await _frames(3)
	v.refresh_candidate()
	v.candidate = String(drv.id)
	demo.possession.enter(v, false)
	await _frames(30)
	if demo.paused or paused:
		_unpause()
	await _frames(10)

## VS_CLIP=<dir>: 4 s of frames (15 a second) of the burning vehicle from behind, to judge that the fire moves.
func _clip(v) -> void:
	var dir := OS.get_environment("VS_CLIP")
	if dir == "":
		return
	DirAccess.make_dir_recursive_absolute(dir)
	var cam := Camera3D.new()
	root.add_child(cam)
	cam.fov = 50.0
	cam.far = 4000.0
	cam.global_position = v.global_position + v.global_basis.z * 12.5 + Vector3.UP * 5.2 + v.global_basis.x * 4.5
	cam.look_at(v.global_position + v.global_basis.z * 3.0 + Vector3.UP * 3.2)
	cam.make_current()
	for f in 60:
		for q in 4:
			await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("%s/c%03d.png" % [dir, f])
	cam.queue_free()
func _shot(tag: String, v) -> void:
	if stills == "":
		return
	DirAccess.make_dir_recursive_absolute(stills)
	await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("%s/%s_%s_seat.png" % [stills, mode if OS.get_environment("VS_CONTROL") == "" else OS.get_environment("VS_CONTROL"), tag])
	var old: Camera3D = root.get_camera_3d()
	for view in [["side", v.global_basis.x * 17.0 + Vector3.UP * 4.5 - v.global_basis.z * 2.0], ["rear", v.global_basis.z * 15.0 + Vector3.UP * 6.0 + v.global_basis.x * 5.0]]:
		var cam := Camera3D.new()
		root.add_child(cam)
		cam.fov = 60.0
		cam.far = 4000.0
		cam.global_position = v.global_position + (view[1] as Vector3)
		cam.look_at(v.global_position + Vector3.UP * 3.0)
		cam.make_current()
		for i in 3:
			await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("%s/%s_%s_%s.png" % [stills, mode if OS.get_environment("VS_CONTROL") == "" else OS.get_environment("VS_CONTROL"), tag, view[0]])
		if old != null and is_instance_valid(old):
			old.make_current()
		cam.queue_free()
	await process_frame

func _run() -> void:
	var t0 := Time.get_ticks_msec()
	while not _loaded() and Time.get_ticks_msec() - t0 < 200000:
		await process_frame
	_unpause()
	await _frames(60)
	var VD = load("res://fps/v58/vehdmg_v58.gd")
	VS = load(VS_PATH) if ResourceLoader.exists(VS_PATH) else null
	if VS != null:
		VS.control = OS.get_environment("VS_CONTROL")
	var v = null
	for c in demo.veh58:
		if String(c.row.get("id", "")) == "scorpion":
			v = c
	if v == null:
		_end("no_bull")
		return
	await _board(v)
	var half: float = VD._half(v)
	var s: Dictionary = VD.st(v)
	VD.mgr(demo)   # the manager (smoke, fire) only exists from the first hit: make it, as a hit would
	print("VS bull %s half %.2f hp %.0f/%.0f seat==v %s inst %s" % [str(v.name), half, float(s.hp), float(s.max), str(demo.possession.seat == v), str(VS != null and VS.inst != null and is_instance_valid(VS.inst))])
	if mode == "off":
		var built: bool = VS != null and VS.inst != null and is_instance_valid(VS.inst)
		var c0: int = int(demo.fx.counters.smoke)
		s.hp = float(s.max) * 0.4
		await _frames(240)
		await _shot("smoke40", v)
		s.hp = float(s.max) * 0.18
		await _frames(240)
		await _shot("burn20", v)
		var c1: int = int(demo.fx.counters.smoke)
		_gate("VS-OFF", c1 - c0 >= 40 and not built and (VS == null or int(VS.counters.puffs) == 0), "old smoke stamps %d, new batch built %s" % [c1 - c0, str(built)])
		_end("done")
		return
	# ---- every vehicle with a place row: its fire point and vents sit inside its own box ----
	var FFp = load("res://fps/v58/foefire_v58.gd")
	var pl: Dictionary = VS.cfg("place", {})
	var rows_ok := 0
	var rows_bad: Array = []
	var seen_rows := {}
	for c in demo.veh58:
		var rid := String(c.row.get("id", ""))
		if seen_rows.has(rid) or not pl.has(rid):
			continue
		seen_rows[rid] = true
		var bx: AABB = FFp._local_box(c).grow(0.4)
		var hh: float = FFp.half_size(c)
		var pts: Array = [VS.place(c, hh, VD._centre(c), Vector3.ZERO, false)] + VS.vents(c, hh, VD._centre(c))
		var ok_row := pts.size() >= 3
		for p in pts:
			if not bx.has_point(c.to_local(p)):
				ok_row = false
		if ok_row:
			rows_ok += 1
		else:
			rows_bad.append(rid)
	_gate("VS-PLACES", rows_ok >= 10 and rows_bad.is_empty(), "%d placed vehicles have their fire point and 2+ vents inside their own box; bad: %s" % [rows_ok, str(rows_bad)])
	# ---- smoking (40%) ----
	var m = VS.inst
	_gate("VS-PREWARM", m != null and is_instance_valid(m), "the batch exists before any damage")
	if m == null or not is_instance_valid(m):
		_end("done")
		return
	var c0: int = int(demo.fx.counters.smoke)
	s.hp = float(s.max) * 0.4
	await _frames(240)
	var c1: int = int(demo.fx.counters.smoke)
	var live: Array = m.puffs
	_gate("VS-HANDLED", c1 - c0 == 0 and int(VS.counters.puffs) >= 10, "old stamps %d, new puffs %d, live %d" % [c1 - c0, int(VS.counters.puffs), live.size()])
	var smin := INF
	var smax := 0.0
	var seeds := {}
	var pos := 0
	var neg := 0
	var behind := 0
	var young := 0
	var lifes := {}
	for pf in live:
		smin = minf(smin, float(pf.s0))
		smax = maxf(smax, float(pf.s0))
		seeds[pf.seed] = true
		lifes[snappedf(float(pf.life), 0.01)] = true
		if float(pf.spin) > 0.0:
			pos += 1
		elif float(pf.spin) < 0.0:
			neg += 1
		if float(pf.left) > float(pf.life) - 0.25:
			young += 1
			if v.to_local(pf.p).z > -half * 0.15:   # v5.1: the Bull's fourth vent sits 0.2 m behind the middle and puffs scatter 0.37 m, so "behind the middle" flaked on the PC; the check is "not from the front third" (the V58 point is 0.35 half ahead)
				behind += 1
	_gate("VS-VARY", live.size() >= 5 and smax / maxf(0.001, smin) >= 1.3 and seeds.size() == live.size() and pos > 0 and neg > 0 and lifes.size() * 10 >= live.size() * 6,
		"live %d, start size %.2f-%.2f m, %d shapes, %d lives, turns +%d/-%d" % [live.size(), smin, smax, seeds.size(), lifes.size(), pos, neg])
	var S0: Dictionary = VS._state(0)
	var drawn: float = float(VS.counters.alpha_max)   # the most opaque any puff was drawn in the window (headless has no instance colours to read back)
	_gate("VS-THIN", float(VS.counters.size_max) <= float(S0.size_max_m) + 0.01 and live.size() <= 40, "biggest puff %.2f m (cap %.2f; old stamp %.1f m wide), live %d (old 18)" % [float(VS.counters.size_max), float(S0.size_max_m), 0.9 * half * 0.6 * 2.2 * 1.497, live.size()])
	var vset := {}
	for pf in live:
		vset[int(pf.vent)] = true
	_gate("VS-REAR", young >= 1 and behind == young, "%d of %d new puffs born at the engine area, none from the front third" % [behind, young])
	_gate("VS-VENTS", vset.size() >= 2, "smoke comes from %d places" % vset.size())
	_gate("VS-VIEW", int(VS.counters.own_cut) > 0 and drawn <= float(S0.alpha) * float(VS.cfg("own_alpha", 0.6)) + 0.002 and drawn > 0.0, "own smoke thinned on %d draws, drawn at most %.3f opaque (cap %.3f; old 0.5)" % [int(VS.counters.own_cut), drawn, float(S0.alpha) * float(VS.cfg("own_alpha", 0.6))])
	await _shot("smoke40", v)
	if OS.get_environment("VS_STOP_AFTER_SMOKE") != "":
		_end("done")
		return
	# ---- 22%: under the old 0.25 fire line, above the new 0.2: still only smoking ----
	var fl0: int = int(VS.counters.flames)
	s.hp = float(s.max) * 0.22
	await _frames(120)
	var hot22 := 0
	for pf in m.puffs:
		if float(pf.heat) > 0.5:
			hot22 += 1
	_gate("VS-FIRE20", int(VS.counters.flames) == fl0 and hot22 == 0, "at 22%%: flames %d, burning puffs %d (fire starts under 20%%)" % [int(VS.counters.flames) - fl0, hot22])
	# ---- burning (18%) ----
	VS.counters.alpha_max = 0.0
	VS.counters.size_max = 0.0
	s.hp = float(s.max) * 0.18
	var sp0 := int(VS.counters.sparks)
	var dmin := Vector3(1e9, 0, 1e9)
	var dmax := Vector3(-1e9, 0, -1e9)
	var hmin := 9.0
	var hmax := 0.0
	var lean_sum := Vector3.ZERO
	var lean_n := 0
	for sm in 12:   # the fire is watched over 4 s, not at one instant
		await _frames(20)
		for fl in m.flames:
			if int(fl.kind) != 0:
				continue
			var lq: Vector3 = v.to_local(fl.at0)
			dmin.x = minf(dmin.x, lq.x); dmin.z = minf(dmin.z, lq.z)
			dmax.x = maxf(dmax.x, lq.x); dmax.z = maxf(dmax.z, lq.z)
			lean_sum += fl.lean
			lean_n += 1
		for ts in m.seats.values():
			for tg in ts:
				hmin = minf(hmin, float(tg.heat)); hmax = maxf(hmax, float(tg.heat))
	var hot := 0
	for pf in m.puffs:
		if float(pf.heat) > 0.5:
			hot += 1
	var S1: Dictionary = VS._state(1)
	drawn = float(VS.counters.alpha_max)
	_gate("VS-BURN", hot >= 8 and hot <= 50 and drawn <= float(S1.alpha) * float(VS.cfg("own_alpha", 0.6)) + 0.002 and float(VS.counters.size_max) <= float(S1.size_max_m) + 0.01,
		"burning puffs live %d, drawn at most %.3f, biggest %.2f m" % [hot, drawn, float(VS.counters.size_max)])
	var fl_ok := 0
	for fl in m.flames:
		var lp: Vector3 = v.to_local(fl.at0)
		if lp.z > half * 0.45 and absf(lp.x) < 1.0 and lp.y < 2.6:
			fl_ok += 1
	_gate("VS-FIREPLACE", m.flames.size() >= 1 and fl_ok == m.flames.size(), "%d of %d flames born at the back middle under the turret" % [fl_ok, m.flames.size()])
	var spread := maxf(dmax.x - dmin.x, dmax.z - dmin.z)
	var wa: Array = VS.cfg("wind", [1.3, 0.0, 0.6])
	var wdir := Vector3(float(wa[0]), 0.0, float(wa[2])).normalized()
	var lean_w := (lean_sum / float(maxi(1, lean_n))).dot(wdir)
	_gate("VS-DYNAMIC", lean_n >= 20 and spread >= 0.5 and spread <= 2.0 and hmax - hmin >= 0.4 and lean_w >= 0.5 and int(VS.counters.sparks) - sp0 >= 1,
		"over 4 s: flames born across %.2f m of deck, tongue heat %.2f to %.2f, lean downwind %.2f m/s, sparks %d (a fire that moves, not a point)" % [spread, hmin, hmax, lean_w, int(VS.counters.sparks) - sp0])
	_gate("VS-FLAME", int(VS.counters.flames) - fl0 >= 20 and m.flames.size() >= 3 and m.flames.size() <= 24, "at 18%%: flames spawned %d, live %d (small fire)" % [int(VS.counters.flames) - fl0, m.flames.size()])
	await _shot("burn20", v)
	await _clip(v)
	print("VS counters %s" % str(VS.counters))
	_end("done")
