extends SceneTree
## GB3 probe for the Mammoth greybox (change round 2).
##   link   : the AI way onto the 1.0 m side step. The world's navigation map gets the walk collision baked (as probe_walk) and the loader's own
##            NavigationLink3D per side (meta.links kind "jump", cfg nav_jump_links). A route is asked from the sand to the squad lock's lower room
##            and back; it must run over the link and be short. An agent body (0.35 x 1.9 m, no step-up) walks the route at 4.5 m/s and plays the
##            link as the game's jump (7 m/s up, gravity 18) with MammothGreybox.arc_at(): every frame of the arc is a shape move that must not hit
##            anything, and the body must stand on the far end. Both sides, both ways.
##            reds: links switched off (route must be a long detour or none), walking the link with no jump (body stops at the step face),
##            a 6 m/s take-off (apex 1.0 m: the arc hits the step).
##   lights : the light picker (pick_lights + the 0.3 s blend) on a walk through every space at eye height, every frame: no light group may show
##            more than 8 spot or 8 omni lights at once (the renderer's per-mesh limit; the caps are 6 + 6 so a fade has room), no more than
##            32 lights in all. red: caps off (99) must break the 8.
##   godot --headless --fixed-fps 60 --path . --script res://tests/v68/mammoth/probe_gb3.gd -- out=<json> [dir=<asset dir>] [only=link|lights]
const W = preload("res://tests/v68/mammoth/gb_world.gd")
const MG = preload("res://fps/v68/mammoth/mammoth_greybox.gd")
const SPEED := 4.5
var m
var map: RID
var res := {"link": [], "lights": [], "light_tour": {}, "reds": [], "fails": 0}

func _initialize() -> void:
	_run.call_deferred()

func _check(grp: String, name: String, ok: bool, extra := {}) -> void:
	var r := {"name": name, "ok": ok}
	r.merge(extra)
	(res[grp] as Array).append(r)
	if not ok: res.fails += 1
	print("%s %s: %s %s" % [grp.to_upper(), "PASS" if ok else "FAIL", name, JSON.stringify(extra)])

func _red(name: String, failed_as_wanted: bool, note: String) -> void:
	res.reds.append({"name": name, "failed_as_wanted": failed_as_wanted, "note": note})
	print("RED %s: %s (%s)" % ["fails as wanted" if failed_as_wanted else "DID NOT FAIL", name, note])

# ------------------------------------------------------------------ navigation on the world's own map
func _nav_bake() -> NavigationMesh:
	var src := NavigationMeshSourceGeometryData3D.new()
	var sc: Node = W.MG._glb(String(W.args().get("dir", W.MG.DIR)) + "Mammoth_GB_WALK.glb")
	var L := []
	W.MG._meshes(sc, L)
	for mi in L:
		var b: Node3D = m.bodies[m.piece_body(String(mi.name))]
		src.add_mesh(mi.mesh as Mesh, b.global_transform * (mi as Node3D).transform)
	sc.free()
	var g := PackedVector3Array([Vector3(-30, 0, -62), Vector3(30, 0, -62), Vector3(30, 0, 62), Vector3(-30, 0, -62), Vector3(30, 0, 62), Vector3(-30, 0, 62)])
	src.add_faces(g, Transform3D.IDENTITY)
	var nm := NavigationMesh.new()
	nm.cell_size = 0.05
	nm.cell_height = 0.05
	nm.agent_radius = 0.35
	nm.agent_height = 1.9
	nm.agent_max_climb = 0.1
	nm.agent_max_slope = 45.0
	nm.region_min_size = 1.0
	nm.edge_max_error = 1.0
	nm.filter_low_hanging_obstacles = true
	nm.filter_ledge_spans = false
	nm.filter_walkable_low_height_spans = true
	nm.filter_baking_aabb = AABB(Vector3(-30, -1, -62), Vector3(60, 40, 124))
	NavigationServer3D.bake_from_source_geometry_data(nm, src)
	return nm

func _query(a: Vector3, b: Vector3) -> Dictionary:
	var q := NavigationPathQueryParameters3D.new()
	q.map = map
	q.start_position = NavigationServer3D.map_get_closest_point(map, a)
	q.target_position = NavigationServer3D.map_get_closest_point(map, b)
	q.path_search_max_polygons = 0
	q.metadata_flags = NavigationPathQueryParameters3D.PATH_METADATA_INCLUDE_ALL
	var r := NavigationPathQueryResult3D.new()
	NavigationServer3D.query_path(q, r)
	var p := r.path
	var L := 0.0
	for i in range(1, p.size()): L += p[i - 1].distance_to(p[i])
	var via := -1
	for i in r.path_types.size():
		if r.path_types[i] == NavigationPathQueryResult3D.PATH_SEGMENT_TYPE_LINK: via = i; break
	return {"path": p, "len": L, "link_i": via, "end_ok": p.size() > 1 and p[p.size() - 1].distance_to(b) < 1.0, "target": q.target_position}

# ------------------------------------------------------------------ an agent body walking a route, the link played as the jump
## mode: "arc" (the scripted jump at take-off speed v_up) or "walk" (no jump: straight on at walking pace)
func _agent(path: PackedVector3Array, lk: NavigationLink3D, mode := "arc", v_up := 7.0) -> Dictionary:
	var body := W.walker(root, path[0] + Vector3(0, 0.05, 0))
	await physics_frame
	var dt := 1.0 / 60.0
	var t := 0.0
	var i := 1
	var stall := 0.0
	var best := 1e9
	var out := {"ok": false, "why": "", "arc": {}}
	var la := lk.global_transform * lk.start_position
	var lb := lk.global_transform * lk.end_position
	while t < 40.0:
		var tgt: Vector3 = path[i]
		var d := tgt - body.global_position
		var dy := d.y
		d.y = 0.0
		# the next leg is the link (its start is where the body stands, its end the next point): play it
		var at_link := -1
		for e in [[la, lb], [lb, la]]:
			if Vector2(body.global_position.x - e[0].x, body.global_position.z - e[0].z).length() < 0.35 and tgt.distance_to(e[1]) < 0.6 and absf(tgt.y - e[0].y) > 0.5:
				at_link = 0 if e[0] == la else 1
		if at_link >= 0 and mode == "arc":
			var a: Vector3 = la if at_link == 0 else lb
			var b: Vector3 = lb if at_link == 0 else la
			var j: Dictionary = MG.jump_arc(a, b, v_up, 18.0)
			var hit := ""
			if not j.ok:
				hit = "the take-off cannot reach the far end (%.2f m up at %.1f m/s)" % [b.y - a.y, v_up]
			else:
				var tt := 0.0
				body.global_position = a
				while tt < float(j.t) - 1e-6:
					tt = minf(tt + dt, float(j.t))
					var want: Vector3 = MG.arc_at(a, b, tt, v_up, 18.0)
					var c := body.move_and_collide(want - body.global_position)
					if c != null and (want - body.global_position).length() > 0.02:
						hit = "hit %s at %.2f s, feet %.2f m (%.2f m short of the far end)" % [String(c.get_collider().name) if c.get_collider() else "?", tt, body.global_position.y, Vector2(b.x - body.global_position.x, b.z - body.global_position.z).length()]
						break
					await physics_frame
				t += tt
			out.arc = {"t_s": snappedf(float(j.get("t", 0.0)), 0.001), "apex_m": snappedf(float(j.apex_m), 0.01), "h_mps": snappedf(float(j.get("h_mps", 0.0)), 0.01), "dir": "up" if b.y > a.y else "down", "hit": hit}
			if hit != "":
				out.why = hit
				break
			# settle on the far end
			for k in 10:
				body.velocity = Vector3(0, -2.0, 0)
				body.move_and_slide()
				await physics_frame
			if not body.is_on_floor() or absf(body.global_position.y - b.y) > 0.15:
				out.why = "did not stand on the far end (feet %.2f m, end %.2f m)" % [body.global_position.y, b.y]
				break
			i += 1
			continue
		if d.length() < 0.25:
			if i == path.size() - 1:
				out.ok = absf(dy) < 0.6
				if not out.ok: out.why = "arrived in plan but %.2f m off in height" % dy
				break
			i += 1; best = 1e9; stall = 0.0
			continue
		var v := d.normalized() * SPEED
		body.velocity = Vector3(v.x, (body.velocity.y - 18.0 * dt) if not body.is_on_floor() else -0.5, v.z)
		body.move_and_slide()
		t += dt
		var left := d.length()
		if left < best - 0.01: best = left; stall = 0.0
		else: stall += dt
		if stall > 2.0:
			out.why = "stuck %.2f m from route point %d (feet %.2f m)" % [left, i, body.global_position.y]
			break
		await physics_frame
	out["t_s"] = snappedf(t, 0.1)
	out["end"] = [snappedf(body.global_position.x, 0.01), snappedf(body.global_position.y, 0.01), snappedf(body.global_position.z, 0.01)]
	body.queue_free()
	return out

func _space_c(nm: String) -> Vector3:
	var s: Dictionary = m.meta.spaces[nm]
	var cx := 0.0
	var cz := 0.0
	for p in s.poly:
		cx += float(p[0]); cz += float(p[1])
	return Vector3(cx / s.poly.size(), float(s.y), cz / s.poly.size())

func _link() -> void:
	map = root.get_world_3d().navigation_map
	NavigationServer3D.map_set_cell_size(map, 0.05)
	NavigationServer3D.map_set_cell_height(map, 0.05)
	NavigationServer3D.map_set_use_async_iterations(map, false)
	var region := NavigationServer3D.region_create()
	NavigationServer3D.region_set_map(region, map)
	NavigationServer3D.region_set_navigation_mesh(region, _nav_bake())
	for k in 300:
		await physics_frame
		NavigationServer3D.map_force_update(map)
		if NavigationServer3D.map_get_iteration_id(map) > 1 and NavigationServer3D.map_get_closest_point(map, Vector3(0, 0, -50)).distance_to(Vector3(0, 0, -50)) < 1.0: break
	res["links_loaded"] = m.links.size()
	_check("link", "the loader made one navigation link per side step", m.links.size() == 2, {"links": m.links.size()})
	for side in [["S", "lock_S"], ["P", "lock_P"]]:
		var lk: NavigationLink3D = null
		for l in m.links:
			if String(l.get_meta("label")).find("lock " + side[0]) >= 0: lk = l
		if lk == null:
			_check("link", "%s: link present" % side[0], false)
			continue
		var la := lk.global_transform * lk.start_position
		var lb := lk.global_transform * lk.end_position
		var out_dir := signf(la.x)
		var ground := Vector3(la.x + out_dir * 5.0, 0.0, la.z + 4.0)
		var room := _space_c(side[1])
		var up := _query(ground, room)
		var down := _query(room, ground)
		var pu := []
		for q in up.path: pu.append([snappedf(q.x, 0.001), snappedf(q.y, 0.001), snappedf(q.z, 0.001)])
		res["path_up_" + side[0]] = pu          # the review clip walks this route
		_check("link", "%s: route sand -> lower lock room runs over the jump link and is short" % side[0], up.end_ok and up.link_i >= 0 and up.len < 25.0, {"route_m": snappedf(up.len, 0.1), "link_point": up.link_i})
		_check("link", "%s: route lower lock room -> sand runs over the jump link and is short" % side[0], down.end_ok and down.link_i >= 0 and down.len < 25.0, {"route_m": snappedf(down.len, 0.1), "link_point": down.link_i})
		if up.end_ok and up.link_i >= 0:
			var w: Dictionary = await _agent(up.path, lk, "arc")
			_check("link", "%s: agent walks the route up, jumps the link (7 m/s, g 18), arrives in the lock room" % side[0], w.ok, w)
		if down.end_ok and down.link_i >= 0:
			var w2: Dictionary = await _agent(down.path, lk, "arc")
			_check("link", "%s: agent walks the route down, jumps off the step, arrives on the sand" % side[0], w2.ok, w2)
		# reds (on the way up)
		if up.end_ok and up.link_i >= 0:
			var nj: Dictionary = await _agent(up.path, lk, "walk")
			_red("%s: walking the link with no jump" % side[0], not nj.ok, nj.why)
			var lo: Dictionary = await _agent(up.path, lk, "arc", 6.0)
			_red("%s: a 6 m/s take-off (apex 1.00 m)" % side[0], not lo.ok, lo.why)
	# red: links off (as cfg nav_jump_links false)
	for l in m.links: l.enabled = false
	for k in 5:
		NavigationServer3D.map_force_update(map)
		await physics_frame
	for side in [["S", "lock_S", -1.0], ["P", "lock_P", 1.0]]:
		var g := Vector3(side[2] * 21.9, 0.0, -5.2)
		var q: Dictionary = _query(g, _space_c(side[1]))
		_red("%s: links switched off (route must be gone or a long detour)" % side[0], not (q.end_ok and q.len < 25.0), "route %s, %.1f m, link point %d" % ["found" if q.end_ok else "none", q.len, q.link_i])
	for l in m.links: l.enabled = true

# ------------------------------------------------------------------ the light picker on a walk through every space
func _tour(caps: int, guard := true) -> Dictionary:
	m.cfg["light_cap_spot"] = caps
	m.cfg["light_cap_omni"] = caps
	m.cfg["light_fade_guard"] = guard
	m.set_process(false)
	for l in m.lights:
		l.visible = false; l.light_energy = 0.0; l.set_meta("want", false)
	var names: Array = m.meta.spaces.keys()
	var dt := 1.0 / 60.0
	var worst := {}
	var worst_total := 0
	var frames := 0
	var at := ""
	var prev := _space_c(String(names[0])) + Vector3(0, 1.75, 0)
	for nm in names:
		var nxt := _space_c(String(nm)) + Vector3(0, 1.75, 0)
		var n := int(ceil(prev.distance_to(nxt) / (SPEED * dt)))
		for k in n + 30:
			var eye := prev.lerp(nxt, minf(1.0, float(k) / float(max(n, 1))))
			if frames % 6 == 0: m.pick_lights(eye)
			m._blend(dt)
			frames += 1
			var cnt := {}
			var tot := 0
			for l in m.lights:
				if not l.visible: continue
				tot += 1
				var key := "G%d_%s" % [int(l.get_meta("bit")), "spot" if l.get_meta("spot") else "omni"]
				cnt[key] = int(cnt.get(key, 0)) + 1
			for key in cnt:
				if int(cnt[key]) > int(worst.get(key, 0)):
					worst[key] = cnt[key]
					if int(cnt[key]) > 8: at = String(nm)
			worst_total = maxi(worst_total, tot)
		prev = nxt
	return {"most_per_group": worst, "most_total": worst_total, "frames": frames, "over_8_near": at}

func _lights() -> void:
	var r := _tour(6)
	var top := 0
	for k in r.most_per_group: top = maxi(top, int(r.most_per_group[k]))
	res.light_tour = r
	_check("lights", "walk through all %d spaces (eye 1.75 m, 4.5 m/s, pick every 6 frames, 0.3 s fades): no group shows more than 8 spot or 8 omni" % m.meta.spaces.size(), top <= 8, {"most_in_a_group": top, "per_group": r.most_per_group})
	_check("lights", "never more than 32 lights on (renderer frame limit); budget 24", r.most_total <= 32, {"most_on": r.most_total})
	for rd in [[6, false, "fade guard off (a light starts its fade-in while others still fade out)"], [99, false, "caps off (99 a group) and fade guard off"]]:
		var rr := _tour(rd[0], rd[1])
		var top2 := 0
		for k in rr.most_per_group: top2 = maxi(top2, int(rr.most_per_group[k]))
		_red("lights: " + String(rd[2]), top2 > 8, "most in a group %d near %s" % [top2, rr.over_8_near])
	m.cfg["light_cap_spot"] = 6
	m.cfg["light_cap_omni"] = 6
	m.cfg["light_fade_guard"] = true

func _run() -> void:
	var a := W.args()
	W.ground(root)
	m = W.mammoth(root, Transform3D.IDENTITY, String(a.get("dir", "")))
	for k in 3: await physics_frame
	var only := String(a.get("only", ""))
	if only == "" or only == "link": await _link()
	if only == "" or only == "lights": _lights()
	var bad := 0
	for r in res.reds:
		if not r.failed_as_wanted: bad += 1
	res["reds_not_failing"] = bad
	print("GB3 PROBE %s: %d fails, %d of %d reds fail as wanted" % ["PASS" if res.fails == 0 and bad == 0 else "FAIL", res.fails, res.reds.size() - bad, res.reds.size()])
	var f := FileAccess.open(String(a.get("out", "user://probe_gb3.json")), FileAccess.WRITE)
	f.store_string(JSON.stringify(res, "  "))
	f.close()
	quit(0 if res.fails == 0 and bad == 0 else 1)
