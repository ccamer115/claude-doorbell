## DBSLIDE probe (10 Dec 2026, thread "Fix Drawbridge landing lag and slide jitter"). Fiction: a video game. Test code only.
## Costa: Drawbridge in HOVER, legs out, a little forward speed, sliding on the ground: heavy lag, and the hull "freaking out".
## Seats the player in the Drawbridge (pelican), HOVER, puts it with its gear just on the sand at a spot, gives it forward speed, and logs per tick:
## tick wall ms, gear contacts, on_gear, height, pitch/roll, speed, slide source, contact count. Windows per spot: AIR (30 m, baseline), COAST (hands off),
## WHELD (W held = nose down), LAND (Ctrl held, sinking onto the ground with forward speed). Milliseconds are INDICATIVE (cloud headless).
## Args: --spots=x,z;x,z  --speed=6  --ticks=180  --dump (every tick)
extends SceneTree

const RI := preload("res://tools/realinput/ri.gd")
var game
var T = null
var dump := false
var res: Array = []
var fails := 0
var lines: Array = []

func _initialize() -> void:
	var menu = JSON.parse_string(FileAccess.get_file_as_string("res://data/ui/tests_menu_v59.json"))
	var env := _row_env(menu, "v66_desert_play_medium")
	for k in env:
		if OS.get_environment(k) == "":
			OS.set_environment(k, str(env[k]))
	OS.set_environment("REACH_DESERT_ARM", "nowaves")
	root.size = Vector2i(1600, 900)
	game = (load("res://fps/scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(game)
	create_timer(900.0).timeout.connect(func():
		print("DBSLIDE: FAIL (watchdog)")
		quit(3))
	physics_frame.connect(func():
		if game != null and game.get("vitals") != null and game.vitals.health > 0.0:
			game.vitals.health = maxf(game.vitals.health, 100.0))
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
		await physics_frame

func _find(id: String):
	var best = null
	var bd := INF
	for a in game.aircraft:
		if is_instance_valid(a) and String(a.get("actor_id")) == id:
			var d: float = (a as Node3D).global_position.distance_to(game.player.global_position)
			print("DBSLIDE candidate %s at %s supports %d dist %.0f" % [(a as Node).name, str((a as Node3D).global_position.snapped(Vector3.ONE)), int(a.support_count()), d])
			if d < bd:
				bd = d
				best = a
	return best

func _check(name: String, ok: bool, msg: String) -> void:
	lines.append("%s: %s (%s)" % [name, "PASS" if ok else "FAIL", msg])
	if not ok:
		fails += 1

func _clear(c) -> float:
	var m := INF
	for p in c.gear:
		var w: Vector3 = (c as Node3D).to_global((p as Vector3) - Vector3(0, 0.2, 0))
		m = minf(m, w.y - float(T.height_at(w.x, w.z)))
	return m

func _gear_low(c) -> float:
	var lo := 0.0
	for p in c.gear:
		lo = minf(lo, (p as Vector3).y)
	return lo

func _place(c, at: Vector3, hd: float, up: float, speed: float) -> void:
	var gy: float = float(T.height_at(at.x, at.z))
	# the highest ground under any foot
	var xf := Transform3D(Basis(Vector3.UP, hd), Vector3(at.x, gy, at.z))
	var top := -99999.0
	for p in c.gear:
		var w: Vector3 = xf * (p as Vector3)
		top = maxf(top, float(T.height_at(w.x, w.z)))
	xf.origin.y = top - _gear_low(c) + up
	(c as Node3D).global_transform = xf
	c.velocity = -xf.basis.z * speed
	c.pitch_velocity = 0.0
	c.roll_velocity = 0.0
	c.yaw_velocity = 0.0
	c.pitch_pending = 0.0
	c.yaw_pending = 0.0
	c.crash_state = ""
	c.stuck_t = 0.0
	c.landed = false
	var s = c.get("bf66")
	if s is Dictionary and not (s as Dictionary).is_empty():
		s["col"] = 0.0

func _window(c, name: String, at: Vector3, hd: float, up: float, speed: float, ticks: int, keys: Array, post: Array = []) -> void:
	_place(c, at, hd, up, speed)
	await physics_frame
	_place(c, at, hd, up, speed)
	for k in keys:
		RI.key(k, true)
	var ms: Array = []
	var last := Time.get_ticks_usec()
	var p0: Vector3 = (c as Node3D).global_position
	var flips := 0
	var prev_on := -1
	var prev_vy := 0.0
	var vy_flips := 0
	var prev_pr := Vector2.ZERO
	var jerk := 0.0
	var max_tilt := 0.0
	var srcs := {}
	var cols_max := 0
	var gear_hist := {}
	var touched := false
	var after := 0
	for i in ticks:
		await physics_frame
		var now := Time.get_ticks_usec()
		var m := float(now - last) / 1000.0
		last = now
		ms.append(m)
		if not is_instance_valid(c):
			break
		var b: Basis = (c as Node3D).global_basis
		var pitch := rad_to_deg(asin(clampf(-b.z.y, -1, 1)))
		var roll := rad_to_deg(asin(clampf(b.x.y, -1, 1)))
		max_tilt = maxf(max_tilt, maxf(absf(pitch), absf(roll)))
		var pr := Vector2(pitch, roll)
		if i > 0:
			jerk += (pr - prev_pr).length()
		prev_pr = pr
		var cc := int(c.contact_count)
		if not touched and (cc > 0 or int(c.vg66_ncol()) > 0 or _clear(c) < 0.15):
			touched = true
			for k in post:
				RI.key(k, true)
		if touched:
			gear_hist[cc] = int(gear_hist.get(cc, 0)) + 1
			after += 1
		var s = c.get("bf66")
		var col := float((s as Dictionary).get("col", 0.0)) if s is Dictionary else 0.0
		var on := 1 if (cc >= 3 and col <= 0.05) else 0
		if prev_on >= 0 and on != prev_on:
			flips += 1
		prev_on = on
		var vy: float = (c.velocity as Vector3).y
		if absf(vy) > 0.05 and absf(prev_vy) > 0.05 and signf(vy) != signf(prev_vy):
			vy_flips += 1
		if absf(vy) > 0.05:
			prev_vy = vy
		var src = c.get("cp66_src")
		var sk := "null" if src == null else ("self" if src == c else "proxy")
		srcs[sk] = int(srcs.get(sk, 0)) + 1
		var nc := int(c.vg66_ncol()) if c.has_method("vg66_ncol") else 0
		cols_max = maxi(cols_max, nc)
		var gy: float = float(T.height_at((c as Node3D).global_position.x, (c as Node3D).global_position.z))
		if dump or m > 8.0:
			var ns := ""
			for j in mini(nc, 3):
				var kc: KinematicCollision3D = c.vg66_col(j)
				var co = kc.get_collider()
				var lp: Vector3 = (c as Node3D).to_local(kc.get_position())
				ns += " %s n%s at%s" % [str((co as Node).get_parent().name) + "/" + str((co as Node).name) if co is Node else "?", str(kc.get_normal().snapped(Vector3.ONE * 0.01)), str(lp.snapped(Vector3.ONE * 0.1))]
			print("DBS %s t%03d %.1f ms gear %d on %d col %.2f agl %.2f pitch %.1f roll %.1f v %s src %s cols %d%s mode %s" % [name, i, m, cc, on, col,
				(c as Node3D).global_position.y + _gear_low(c) - gy, pitch, roll, str((c.velocity as Vector3).snapped(Vector3.ONE * 0.01)), sk, nc, ns, "plane" if c.plane_mode() else "hover"])
	for k in keys + post:
		RI.key(k, false)
	var sorted := ms.duplicate()
	sorted.sort()
	var mean := 0.0
	for x in ms:
		mean += float(x)
	mean /= maxf(1.0, ms.size())
	var g34 := int(gear_hist.get(3, 0)) + int(gear_hist.get(4, 0))
	res.append({"name": name, "mean": mean, "max_tilt": max_tilt, "g34": float(g34) / maxf(1.0, after)})
	print("DBSLIDE %s: tick ms mean %.2f p90 %.2f max %.2f | gear counts %s | on_gear flips %d, vy sign flips %d, pitch+roll path %.1f deg, max tilt %.1f deg | slide src %s, max contacts %d | moved %.1f m, end v %.2f m/s, crash '%s'" % [
		name, mean, float(sorted[int(sorted.size() * 0.9)]), float(sorted[sorted.size() - 1]), str(gear_hist), flips, vy_flips, jerk, max_tilt, str(srcs), cols_max,
		(c as Node3D).global_position.distance_to(p0), (c.velocity as Vector3).length(), String(c.crash_state)])

func _run() -> void:
	T = load("res://sim/v66/desert/terrain.gd")
	dump = "--dump" in OS.get_cmdline_user_args()
	var speed := 6.0
	var ticks := 180
	var spots: Array = []
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--speed="):
			speed = float(a.substr(8))
		elif a.begins_with("--ticks="):
			ticks = int(a.substr(8))
		elif a.begins_with("--spots="):
			for sp in a.substr(8).split(";"):
				var o := sp.trim_suffix("!").split(",")
				spots.append(Vector3(float(o[0]), 1.0 if sp.ends_with("!") else 0.0, float(o[1])))   # y 1 = a debris spot: the hull may rest on wreck pieces, feet not required
	await _f(240)
	load("res://tests/v66common/unpause_v66.gd").unpause(game)
	paused = false
	await _f(10)
	var DB = load("res://fps/v68/dbslide/dbslide.gd") if ResourceLoader.exists("res://fps/v68/dbslide/dbslide.gd") else null
	if DB != null:
		DB.control = OS.get_environment("REACH_DBSLIDE_CONTROL")
	var c = _find("pelican")
	if c == null:
		print("DBSLIDE: FAIL (no pelican)")
		quit(2)
		return
	var pp: Vector3 = game.player.global_position + Vector3(40, 0, 0)
	for k in 3:
		_place(c, pp, 0.0, 0.0, 0.0)
		c.stop()
		await _f(10)
	game.player.global_position = (c as Node3D).to_global(c.board_anchor)
	await _f(3)
	print("DBSLIDE seated %s | flightctl %s heli %s heliproxy %s hoverproxy %s | env FLIGHTCTL=%s BFHELIPROXY=%s HOVERPROXY=%s" % [str(game.possession.enter(c, false)),
		str(load("res://fps/v67/flightctl/flightctl.gd").on()), str(load("res://fps/v66/bfflight/flight.gd").heli_on(c)), str(load("res://fps/v66/bfflight/flight.gd").proxy_on(c)),
		str(c.vg66_hp_air()), OS.get_environment("REACH_FLIGHTCTL_V67"), OS.get_environment("REACH_BFHELIPROXY_V66"), OS.get_environment("REACH_HOVERPROXY_V66")])
	await _f(20)
	if "--map" in OS.get_cmdline_user_args():
		_place(c, Vector3(1380, 0, 1270), 0.0, 40.0, 0.0)
		await _f(90)
		_place(c, Vector3(1380, 0, 1270), 0.0, 40.0, 0.0)
		await _f(30)
		var sp: PhysicsDirectSpaceState3D = game.get_world_3d().direct_space_state
		for zi in range(-8, 9):
			var row := ""
			for xi in range(-8, 9):
				var q := Vector3(1380 + xi * 15, 0, 1270 + zi * 15)
				var gy := float(T.height_at(q.x, q.z))
				var h := sp.intersect_ray(PhysicsRayQueryParameters3D.create(Vector3(q.x, gy + 60, q.z), Vector3(q.x, gy - 20, q.z), 1 | 4))
				if h.is_empty():
					row += "   .  "
				else:
					var nm := str((h.collider as Node).name)
					var k := "T" if nm.begins_with("DesTile") else ("S" if nm.begins_with("WalkShell") else ("W" if nm == "Body" else "?"))
					row += " %s%+4.1f" % [k, float(h.position.y) - gy]
			print("DBMAP z %+4d %s" % [zi * 15, row])
		quit(0)
		return
	if c.dropmode_v65 != null:
		c.dropmode_v65.set_mode(c, "hover", "probe")
	var home: Vector3 = (c as Node3D).global_position
	if spots.is_empty():
		spots = [home + Vector3(80, 0, 0)]
	c.cp66_make()
	print("DBSLIDE hull box %s, gear %s, gear low %.2f, cp66 boxes %d" % [str(c.cp66_hull_box()), str(c.gear), _gear_low(c), c.cp66_proxy.get_child_count()])
	for part in c.parts:
		if part == null or part.shape == null:
			continue
		var ab: AABB = part.transform * load("res://fps/v67/cphull/cphull.gd").aabb(part.shape)
		print("DBSLIDE part %s %s y %.2f..%.2f x %.1f..%.1f z %.1f..%.1f" % [(part as Node).name, part.shape.get_class(), ab.position.y, ab.end.y, ab.position.x, ab.end.x, ab.position.z, ab.end.z])
	if "--partsonly" in OS.get_cmdline_user_args():
		quit(0)
		return
	var hd := (c as Node3D).global_rotation.y
	for sp in spots:
		var debris: bool = (sp as Vector3).y > 0.5
		var at: Vector3 = Vector3((sp as Vector3).x, 0.0, (sp as Vector3).z)
		print("DBSLIDE spot %s ground %.1f" % [str(at), float(T.height_at(at.x, at.z))])
		await _window(c, "AIR", at, hd, 30.0, speed, 60, [])
		_place(c, at, hd, 30.0, 0.0)
		await _f(30)
		await _window(c, "TOUCH", at, hd, 4.0, speed, ticks, [KEY_CTRL])
		await _window(c, "TOUCHW", at, hd, 4.0, speed, ticks, [KEY_CTRL], [KEY_W])
		await _window(c, "TOUCHA", at, hd, 4.0, speed, ticks, [KEY_CTRL], [KEY_A])
		print("DBSLIDE cp66 heli seated %s plane %s proxy %s" % [str(c.occupied), str(c.plane_mode()), str((c.cp66_proxy as Node).name) if c.cp66_proxy != null else "none"])
		var air := float(res[res.size() - 4].mean)
		var co: Dictionary = res[res.size() - 3]
		var wh: Dictionary = res[res.size() - 2]
		var ld: Dictionary = res[res.size() - 1]
		co.max_tilt = maxf(float(co.max_tilt), float(ld.max_tilt))
		if debris:
			lines.append("DB-FEET %s: SKIP (debris spot; TOUCH %.0f%%, TOUCH+W %.0f%%)" % [str(at), 100.0 * float(co.g34), 100.0 * float(wh.g34)])
		else:
			_check("DB-FEET %s" % str(at), float(co.g34) >= 0.7 and float(wh.g34) >= 0.7, "share of ground ticks with 3-4 feet on the ground: TOUCH %.0f%%, TOUCH+W %.0f%% (bar >= 70%%)" % [100.0 * float(co.g34), 100.0 * float(wh.g34)])
		_check("DB-TILT %s" % str(at), float(wh.max_tilt) <= 20.0 and float(co.max_tilt) <= 20.0, "max pitch/roll sliding on the ground: TOUCH / TOUCH+A %.1f, TOUCH+W %.1f deg (bar <= 20; the slopes here are under 15)" % [float(co.max_tilt), float(wh.max_tilt)])
		var gm := (float(co.mean) + float(wh.mean) + float(ld.mean)) / 3.0
		_check("DB-COST %s" % str(at), gm <= 1.5 * air, "mean tick on the ground %.1f ms vs %.1f ms at 30 m: %.2f x (bar <= 1.5 x; INDICATIVE)" % [gm, air, gm / maxf(air, 0.001)])
	# FLIGHT keeps the old stand-in (crash detection untouched): switch to FLIGHT at 60 m and fly 40 ticks
	if is_instance_valid(c) and c.dropmode_v65 != null:
		_place(c, spots[0] if spots[0] is Vector3 else Vector3.ZERO, hd, 60.0, 40.0)
		c.dropmode_v65.set_mode(c, "flight", "probe")
		c.plane_speed = 40.0
		await _f(40)
		c.cp66_make()
		var pn := str((c.cp66_proxy as Node).name) if c.cp66_proxy != null else "none"
		_check("DB-FLIGHT", pn.begins_with("CraftProxyV66") or not DB.on(), "in FLIGHT the stand-in is %s (bar: the old CraftProxyV66 with the switch on)" % pn)
	for ln in lines:
		print("  DBSLIDE " + ln)
	var red: bool = DB == null or not DB.on() or String(DB.control) != ""
	print("DBSLIDE stats %s" % (str(DB.stats) if DB != null else "no module"))
	print("DBSLIDE: %s (%d)%s" % ["PASS" if fails == 0 else "FAIL", fails, (" RED OK" if fails > 0 else " RED MISSED") if red else ""])
	print("DBSLIDE: DONE")
	quit(0)
