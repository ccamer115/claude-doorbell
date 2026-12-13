extends SceneTree
## GB2 probe (job MAMMOTH_GB2, Costa 20:41Z 7 Dec 2026): the change-round checks the walk and parts probes do not cover.
##   jump     : a body with the game's own numbers (fps/data/tuning.json infantry: walk 4.5, sprint 9, jump 7, gravity 18, air accel 9,
##              ground accel 48, capsule 0.35 x 1.9, coyote 0.10 s, jump buffer 0.14 s, as fps/actors/infantry/controller.gd) runs at the side step and jumps
##   windows  : the bridge glass is there, the openings behind it are open, and how far down a standing eye can look through each pane
##   lights   : no hull piece meets more than 8 spots or 8 omnis of its own group, every space's floor is lit, and the light budget keeps it under 32
## Each check has a red control here (run and expected to fail), reported as RED lines.
##   godot --headless --fixed-fps 60 --path . --script res://tests/v68/mammoth/probe_gb2.gd -- out=<json> [dir=<asset dir>] [only=jump|windows|lights]
const W = preload("res://tests/v68/mammoth/gb_world.gd")
const T := {"walk": 4.5, "sprint": 9.0, "jump": 7.0, "gravity": 18.0, "air": 9.0, "ground": 48.0, "coyote": 0.10, "buffer": 0.14, "radius": 0.35, "height": 1.9, "eye": 1.75}
var m
var space: PhysicsDirectSpaceState3D
var res := {"jump": [], "windows": [], "lights": {}, "reds": []}
var fails := 0
var red_miss := 0

func _initialize() -> void:
	_run.call_deferred()

func _red(name: String, failed_as_wanted: bool, note: String) -> void:
	(res["reds"] as Array).append({"name": name, "seen_failing": failed_as_wanted, "note": note})
	print("RED ", name, ": ", "fails as it should" if failed_as_wanted else "DID NOT FAIL", " (", note, ")")
	if not failed_as_wanted: red_miss += 1

func _check(grp: String, name: String, ok: bool, extra := {}) -> void:
	var d := {"name": name, "ok": ok}
	d.merge(extra)
	(res[grp] as Array).append(d)
	if not ok: fails += 1
	print(grp.to_upper(), " ", name, ": ", "ok" if ok else "FAIL", " ", JSON.stringify(extra).left(220))

# ------------------------------------------------------------------ jump
## one run-up and jump, the game controller's own rules; press = when the capsule's front is `lead` m short of the step edge
func _jump_once(from: Vector3, dir: Vector3, edge: float, lead: float, speed: float, top: float, press := true) -> Dictionary:
	var b := W.walker(root, from, T.radius, T.height, 45.0, 0.5)
	b.platform_on_leave = CharacterBody3D.PLATFORM_ON_LEAVE_DO_NOTHING
	var dt := 1.0 / 60.0
	for i in 10:
		b.velocity = Vector3(0, -0.5, 0)
		b.move_and_slide()
		await physics_frame
	var coyote := 0.0
	var buf := 0.0
	var pressed := false
	var t := 0.0
	var apex := -1e9
	while t < 3.0:
		var was := b.is_on_floor()
		var acc: float = T.ground if was else T.air
		b.velocity.x = move_toward(b.velocity.x, dir.x * speed, acc * dt)
		b.velocity.z = move_toward(b.velocity.z, dir.z * speed, acc * dt)
		coyote = T.coyote if was else maxf(0.0, coyote - dt)
		var front := (b.global_position - from).dot(dir) + T.radius
		if press and not pressed and front >= edge - lead:
			buf = T.buffer
			pressed = true
		else:
			buf = maxf(0.0, buf - dt)
		if was: b.velocity.y = 0.0
		else: b.velocity.y -= T.gravity * dt
		if buf > 0.0 and coyote > 0.0:
			b.velocity.y = T.jump
			buf = 0.0
			coyote = 0.0
		b.move_and_slide()
		await physics_frame
		t += dt
		apex = maxf(apex, b.global_position.y)
		if (b.global_position - from).dot(dir) > edge + 0.8 and b.is_on_floor(): break
	var y := b.global_position.y
	var on := b.is_on_floor()
	b.queue_free()
	return {"ok": on and absf(y - top) < 0.12, "y": snappedf(y, 0.01), "apex_feet_m": snappedf(apex, 0.01), "lead_m": lead, "secs": snappedf(t, 0.1)}

func _jump_sweep(from: Vector3, dir: Vector3, edge: float, speed: float, top: float) -> Dictionary:
	var good := []
	for i in 9:
		var lead := 0.1 + i * 0.2
		var r: Dictionary = await _jump_once(from, dir, edge, lead, speed, top)
		if r.ok: good.append(lead)
	return {"leads_that_land": good, "of": 9}

func _jump() -> void:
	var se: Dictionary = m.meta.side_entry
	var top := float(se.step_top)
	var s0 := Vector3(se.step[0][0], se.step[0][1], se.step[0][2])
	var s1 := Vector3(se.step[1][0], se.step[1][1], se.step[1][2])
	var lo := s0.min(s1)
	var hi := s0.max(s1)
	var zc := (lo.z + hi.z) / 2.0
	var xc := (lo.x + hi.x) / 2.0
	for side in [["starboard", 1.0], ["port", -1.0]]:
		var sg: float = side[1]
		# from outboard, square to the hull (the way the jump link in the meta runs)
		var outer_x := lo.x if sg > 0 else -lo.x
		var from := Vector3((outer_x - 4.0) if sg > 0 else (outer_x + 4.0), 0.02, zc)
		var dir := Vector3(sg, 0, 0)
		for sp in ["walk", "sprint"]:
			var r: Dictionary = await _jump_sweep(from, dir, 4.0, T[sp], top)
			_check("jump", "%s side step (%.2f m): %s run-up from outboard, square to the hull: lands on the step" % [side[0], top, sp], r.leads_that_land.size() > 0, r)
		# from forward, along the stair (the step's forward edge)
		var from2 := Vector3(xc * sg, 0.02, hi.z + 4.0)
		var r2: Dictionary = await _jump_sweep(from2, Vector3(0, 0, -1), 4.0, T.walk, top)
		res["jump"].append({"name": "%s side step: walk run-up from forward, along the stair (information)" % side[0], "leads_that_land": r2.leads_that_land, "of": 9})
		print("JUMP %s from forward along the stair: %d of 9 take-off points land" % [side[0], r2.leads_that_land.size()])
	# how high a step the same jump can still get onto (a box added on the step)
	var from3 := Vector3(lo.x - 4.0, 0.02, zc)
	var best_h := top
	var box := StaticBody3D.new()
	box.collision_layer = 4
	var cs := CollisionShape3D.new()
	var bx := BoxShape3D.new()
	cs.shape = bx
	box.add_child(cs)
	root.add_child(box)
	for k in 12:
		var h := top + 0.05 * (k + 1)
		bx.size = Vector3(hi.x - lo.x, h - top, hi.z - lo.z)
		box.global_position = Vector3(xc, top + (h - top) / 2.0, zc)
		await physics_frame
		var r3: Dictionary = await _jump_sweep(from3, Vector3(1, 0, 0), 4.0, T.walk, h)
		if r3.leads_that_land.size() > 0: best_h = h
		else: break
	res["jump_max_step_m"] = snappedf(best_h, 0.01)
	print("JUMP the same walk-and-jump gets onto a step up to %.2f m (the step is %.2f m)" % [best_h, top])
	# red: a step 0.6 m higher (1.6 m: over the jump's 1.36 m apex plus what the capsule's round foot can catch)
	bx.size = Vector3(hi.x - lo.x, 0.6, hi.z - lo.z)
	box.global_position = Vector3(xc, top + 0.3, zc)
	await physics_frame
	var rr: Dictionary = await _jump_sweep(from3, Vector3(1, 0, 0), 4.0, T.sprint, top + 0.6)
	_red("the landing check on a step 0.6 m higher (%.2f m)" % (top + 0.6), rr.leads_that_land.is_empty(), "%d of 9 take-off points land" % rr.leads_that_land.size())
	box.queue_free()
	await physics_frame
	# red: the same run-up without pressing jump
	var nj: Dictionary = await _jump_once(from3, Vector3(1, 0, 0), 4.0, 0.5, T.walk, top, false)
	_red("the landing check with no jump pressed", not nj.ok, "ends at y %.2f" % nj.y)

# ------------------------------------------------------------------ windows
func _glass(on: bool) -> int:
	var n := 0
	for c in (m.bodies["HULL"] as Node).get_children():
		if c is CollisionShape3D and String(c.name).find("D_window_") >= 0 and int(c.get_meta("layer")) != W.MG.L_OUTER:
			c.disabled = not on
			n += 1
	return n

func _rails(on: bool) -> void:
	for c in (m.bodies["HULL"] as Node).get_children():
		if c is CollisionShape3D and String(c.name).ends_with("__rail") and int(c.get_meta("layer")) != W.MG.L_OUTER: c.disabled = not on

func _ray(a: Vector3, b: Vector3) -> Dictionary:
	var q := PhysicsRayQueryParameters3D.create(a, b, 1 | 4 | 512)
	var h := space.intersect_ray(q)
	if h.is_empty(): return {}
	var o = h.collider.shape_owner_get_owner(h.collider.shape_find_owner(h.shape))
	return {"p": h.position, "name": String(o.name) if o != null else String(h.collider.name)}

func _windows() -> void:
	var floor_y := float(m.meta.spaces["D_bridge"].y)
	var panes: Array = m.meta.get("windows", [])
	if panes.is_empty():
		_check("windows", "bridge glass in every pane (a look through each stops on the glass)", false, {"panes": 0})
		return
	var ng := _glass(true)
	await physics_frame
	await physics_frame
	var hit_glass := 0
	var open := 0
	var looks := []
	var nearest_ground := 1e9
	var nearest_rail := 1e9
	for i in panes.size():
		var w: Dictionary = panes[i]
		var c := Vector3(w.c[0], w.c[1], w.c[2])
		var n := Vector3(w.n[0], w.n[1], w.n[2])
		var nh := Vector3(n.x, 0, n.z).normalized()
		var eye := Vector3(c.x, floor_y + T.eye, c.z) - nh * 0.7          # standing 0.7 m back from the glass
		# 1. the glass is there (shots and bodies stop on it)
		_glass(true)
		await physics_frame
		var h1 := _ray(eye, c + nh * 2.0)
		if not h1.is_empty() and String(h1.name).find("D_window_") >= 0: hit_glass += 1
		# 2. behind it the hull is open: the same look, glass ignored, leaves the bridge
		_glass(false)
		await physics_frame
		var h2 := _ray(eye, c + nh * 60.0)
		if h2.is_empty() or (h2.p as Vector3).distance_to(eye) > 2.0: open += 1
		# 3. look down through this pane: the steepest look that still leaves through the glass, and the nearest sand it shows
		var steep := 0.0
		var ground_d := -1.0
		var ground_rail := -1.0
		var sees := ""
		for k in 81:
			var a := deg_to_rad(k * 1.0)
			var d := (nh * cos(a) + Vector3.DOWN * sin(a)).normalized()
			# does this look pass the glass plane inside the opening?
			var den := d.dot(n)
			if den <= 0.01: break
			var tpl := (c - eye).dot(n) / den
			var p := eye + d * tpl
			var off := p - c
			var side_off := absf(off.dot(Vector3(-nh.z, 0, nh.x)))
			if p.y < float(w.y0) + 0.02 or side_off > float(w.w) / 2.0: break
			steep = float(k)
			var h3 := _ray(eye, eye + d * 400.0)
			if not h3.is_empty() and String(h3.name) == "Ground":
				var gp: Vector3 = h3.p
				var gd := Vector2(gp.x - eye.x, gp.z - eye.z).length()
				if ground_d < 0.0 or gd < ground_d:
					ground_d = gd
			elif not h3.is_empty():
				sees = String(h3.name).trim_prefix("WALK_")
			# the same look between the rail bars (the guard rails are solid in the walk set, open bars in the picture)
			_rails(false)
			await physics_frame
			var h4 := _ray(eye, eye + d * 400.0)
			_rails(true)
			await physics_frame
			if not h4.is_empty() and String(h4.name) == "Ground":
				var gd4 := Vector2((h4.p as Vector3).x - eye.x, (h4.p as Vector3).z - eye.z).length()
				if ground_rail < 0.0 or gd4 < ground_rail: ground_rail = gd4
		looks.append({"pane": i, "steepest_look_down_deg": steep, "nearest_sand_seen_m": snappedf(ground_d, 0.1), "nearest_sand_between_rail_bars_m": snappedf(ground_rail, 0.1), "steepest_look_lands_on": sees})
		if ground_d > 0.0: nearest_ground = minf(nearest_ground, ground_d)
		if ground_rail > 0.0: nearest_rail = minf(nearest_rail, ground_rail)
	_glass(true)
	var sill := float(panes[0].y0) - floor_y
	var head := float(panes[0].y1) - floor_y
	_check("windows", "bridge glass in every pane (a look through each stops on the glass)", hit_glass == panes.size(), {"panes": panes.size(), "stop_on_glass": hit_glass, "glass_pieces": ng})
	_check("windows", "behind the glass the hull is open (glass ignored, every look leaves the bridge)", open == panes.size(), {"open": open})
	var min_steep := 90.0
	var max_steep := 0.0
	for l in looks:
		min_steep = minf(min_steep, l.steepest_look_down_deg); max_steep = maxf(max_steep, l.steepest_look_down_deg)
	_check("windows", "a standing eye 0.7 m back can look down at least 20 degrees through every pane", min_steep >= 20.0, {"min_deg": min_steep, "max_deg": max_steep, "sill_above_floor_m": snappedf(sill, 0.01), "head_above_floor_m": snappedf(head, 0.01), "eye_m": T.eye})
	res["window_looks"] = looks
	res["window_nearest_sand_m"] = snappedf(nearest_ground, 0.1)
	res["window_nearest_sand_between_rail_bars_m"] = snappedf(nearest_rail, 0.1)
	print("WINDOWS nearest sand seen from the bridge: %.1f m out over the balcony rail, %.1f m between its bars (horizontal, from the eye)" % [nearest_ground, nearest_rail])
	# red: the same open-hull look aimed at the wall 0.3 m under a sill
	_glass(false)
	await physics_frame
	var w0: Dictionary = panes[0]
	var c0 := Vector3(w0.c[0], float(w0.y0) - 0.3, w0.c[2])
	var n0 := Vector3(w0.n[0], 0, w0.n[2]).normalized()
	var e0 := Vector3(c0.x, c0.y, c0.z) - n0 * 0.7
	var hr := _ray(e0, c0 + n0 * 60.0)
	_red("the open-hull look aimed at the wall 0.3 m under a sill", not hr.is_empty() and (hr.p as Vector3).distance_to(e0) <= 2.0, "stops %s" % ("on " + String(hr.name) if not hr.is_empty() else "nowhere"))
	_glass(true)
	await physics_frame

# ------------------------------------------------------------------ lights
func _light_aabb(l: Light3D) -> AABB:
	var p := l.global_position
	if l is SpotLight3D:
		var r := (l as SpotLight3D).spot_range
		var s := r * tan(deg_to_rad((l as SpotLight3D).spot_angle))
		return AABB(p - Vector3(s, r, s), Vector3(2 * s, r, 2 * s))
	var o := (l as OmniLight3D).omni_range
	return AABB(p - Vector3(o, o, o), Vector3(2 * o, 2 * o, 2 * o))

func _lit(l: Light3D, p: Vector3) -> bool:
	var d := p - l.global_position
	if l is SpotLight3D:
		var sp := l as SpotLight3D
		return d.length() <= sp.spot_range and d.y < 0.0 and rad_to_deg(Vector3.DOWN.angle_to(d)) <= sp.spot_angle
	return d.length() <= (l as OmniLight3D).omni_range

func _lights() -> void:
	var R: Dictionary = res["lights"]
	var L: Array = m.lights
	var zones := []
	var others := 0
	for b in m.bodies.values():
		for c in (b as Node).get_children():
			if c is MeshInstance3D:
				if ((c as MeshInstance3D).layers & ~1) != 0: zones.append(c)
				else: others += 1
	var worst := {"spots": 0, "omnis": 0}
	var union := AABB()
	var first := true
	for z in zones:
		var mi := z as MeshInstance3D
		var bb := mi.global_transform * mi.get_aabb()
		union = bb if first else union.merge(bb)
		first = false
		var ns := 0
		var no := 0
		for l in L:
			if ((l as Light3D).light_cull_mask & mi.layers) != 0 and _light_aabb(l).intersects(bb):
				if l is SpotLight3D: ns += 1
				else: no += 1
		worst.spots = maxi(worst.spots, ns); worst.omnis = maxi(worst.omnis, no)
	R["zone_meshes"] = zones.size(); R["unlit_meshes"] = others; R["lights"] = L.size(); R["worst_zone"] = worst
	var spots := 0
	for l in L:
		if l is SpotLight3D: spots += 1
	R["spots"] = spots; R["omnis"] = L.size() - spots
	var ok_lim: bool = zones.size() > 0 and worst.spots <= 8 and worst.omnis <= 8
	# GB3: a zone is now a whole light group (one mesh each) and the 8-a-mesh limit is kept by the picker's caps (6 + 6 a group, fades
	# waiting for room), measured on a walk through every space by probe_gb3. Here: the caps leave the renderer's 8 a mesh
	var gb3: bool = m.cfg.has("light_cap_spot")
	if gb3:
		ok_lim = int(m.cfg.light_cap_spot) <= 8 and int(m.cfg.light_cap_omni) <= 8
		worst = {"spots": worst.spots, "omnis": worst.omnis, "note": "GB3: zones are whole groups; picker caps %d spot + %d omni a group" % [int(m.cfg.light_cap_spot), int(m.cfg.light_cap_omni)]}
	print("LIGHTS %d lights (%d spot, %d omni) on %d hull zones; the busiest zone meets %d spots and %d omnis of its own group" % [L.size(), spots, L.size() - spots, zones.size(), worst.spots, worst.omnis])
	# red: the same count for the hull drawn as one piece (no zones)
	var ns1 := 0
	var no1 := 0
	for l in L:
		if _light_aabb(l).intersects(union):
			if l is SpotLight3D: ns1 += 1
			else: no1 += 1
	_red("the 8-a-piece count on the hull drawn as one piece", ns1 > 8 or no1 > 8, "%d spots, %d omnis" % [ns1, no1])
	# every space's floor is lit, by a light whose group the floor's zone is in, and that light is on when standing there
	var dark := []
	var off_when_there := []
	var fps := {}
	for k in m.meta.spaces.keys():
		var s: Dictionary = m.meta.spaces[k]
		var P: Array = s.poly
		var cx := 0.0
		var cz := 0.0
		for q in P:
			cx += float(q[0]); cz += float(q[1])
		var fp := Vector3(cx / P.size(), float(s.y) + 0.05, cz / P.size())
		fps[k] = fp
		var bits := 0
		for z in zones:
			var mi := z as MeshInstance3D
			if (mi.global_transform * mi.get_aabb()).grow(0.3).has_point(fp): bits |= mi.layers & ~1
		m.pick_lights(fp + Vector3(0, T.eye, 0), true)       # GB3: instant (no fades in a probe that jumps from space to space)
		var reach := 0
		var on_now := 0
		for l in L:
			if ((l as Light3D).light_cull_mask & bits) != 0 and _lit(l, fp):
				reach += 1
				if (l as Light3D).visible: on_now += 1
		if reach == 0: dark.append(String(k))
		elif on_now == 0: off_when_there.append(String(k))
	R["spaces"] = m.meta.spaces.size(); R["dark_spaces"] = dark; R["off_when_standing_there"] = off_when_there
	# the budget: how many are on from each space, against the renderer's 32 a frame
	var most := 0
	for k in m.meta.spaces.keys():
		var s2: Dictionary = m.meta.spaces[k]
		var e := Vector3(float(s2.poly[0][0]), float(s2.y) + T.eye, float(s2.poly[0][1]))
		most = maxi(most, m.pick_lights(e, true))
	var keep_budget = m.cfg.get("light_budget", 24)
	m.cfg["light_budget"] = 999
	var keep_cs = m.cfg.get("light_cap_spot", 6)
	var keep_co = m.cfg.get("light_cap_omni", 6)
	m.cfg["light_cap_spot"] = 999; m.cfg["light_cap_omni"] = 999      # GB3: the per-group caps hold the count down too; the red lifts both
	var most_free := 0
	for k in m.meta.spaces.keys():
		var s3: Dictionary = m.meta.spaces[k]
		most_free = maxi(most_free, m.pick_lights(Vector3(float(s3.poly[0][0]), float(s3.y) + T.eye, float(s3.poly[0][1])), true))
	m.cfg["light_budget"] = keep_budget
	m.cfg["light_cap_spot"] = keep_cs; m.cfg["light_cap_omni"] = keep_co
	R["most_on_at_once"] = most; R["most_on_without_budget"] = most_free
	R["max_renderable_lights"] = ProjectSettings.get_setting("rendering/limits/opengl/max_renderable_lights", -1)
	R["max_lights_per_object"] = ProjectSettings.get_setting("rendering/limits/opengl/max_lights_per_object", -1)
	var cap := int(R["max_renderable_lights"]) if int(R["max_renderable_lights"]) > 0 else 32
	var cap_obj := int(R["max_lights_per_object"]) if int(R["max_lights_per_object"]) > 0 else 8
	(res["lights"] as Dictionary)["checks"] = [
		{"name": "no hull zone meets more than %d spots or %d omnis of its own group" % [cap_obj, cap_obj], "ok": ok_lim, "value": worst},
		{"name": "every space's floor is reached by a light of its own group", "ok": dark.is_empty(), "dark": dark},
		{"name": "standing in each space, a light that reaches its floor is on (budget %d)" % int(keep_budget), "ok": off_when_there.is_empty(), "off": off_when_there},
		{"name": "lights on at once never over the renderer's %d a frame" % cap, "ok": most <= cap, "value": most},
	]
	for c in R["checks"]:
		if not c.ok: fails += 1
		print("LIGHTS ", c.name, ": ", "ok" if c.ok else "FAIL", " ", JSON.stringify(c.get("value", c.get("dark", c.get("off", "")))).left(200))
	_red("the frame cap check with the light budget off", most_free > cap, "%d lights on at once" % most_free)
	# red: every light's reach cut to 1 m: spaces go dark
	var dark2 := 0
	for k in fps.keys():
		var any := false
		for l in L:
			if (l as Light3D).global_position.distance_to(fps[k]) <= 1.0: any = true
		if not any: dark2 += 1
	_red("the lit-floor check with every light's reach cut to 1 m", dark2 > 0, "%d of %d spaces dark" % [dark2, m.meta.spaces.size()])

func _run() -> void:
	var a := W.args()
	W.ground(root)
	m = W.mammoth(root)
	if m == null:
		print("GB2: no Mammoth"); quit(2); return
	m.set_process(false)          # the probe picks the lights itself
	for i in 3: await physics_frame
	space = root.get_world_3d().direct_space_state
	var only := String(a.get("only", ""))
	if only == "" or only == "jump": await _jump()
	if only == "" or only == "windows": await _windows()
	if only == "" or only == "lights": _lights()
	res["fails"] = fails
	res["reds_not_failing"] = red_miss
	print("GB2 ", "PASS" if fails == 0 and red_miss == 0 else "FAIL", ": ", fails, " fails, ", (res["reds"] as Array).size() - red_miss, " of ", (res["reds"] as Array).size(), " red controls fail as they should")
	if a.has("out"):
		var f := FileAccess.open(a["out"], FileAccess.WRITE)
		f.store_string(JSON.stringify(res, " "))
		f.close()
	quit(0 if fails == 0 and red_miss == 0 else 1)
