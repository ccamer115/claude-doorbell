## AA5 draw-call budget at demo scale (refill 35, Claude2 cloud 15 Dec 2026). Fiction: a video game. Test code only.
## The real desert survival game (main.tscn, the env of the bat that launches it), then the demo scale: 3 craft bought from requisition,
## soldiers topped up to --n (140) around Firebase Anvil, the clock moved to the first wave and run until its troops are down. Then:
##   --mode=census (headless OK): every visible GeometryInstance3D in the scene, its draw surfaces and shadow casting, grouped by where it
##     lives; prints AA5CENSUS lines (group, instances, surfaces, shadow surfaces) and AA5TOP rows (the top meshes by surfaces x copies).
##   --mode=render (needs a renderer): the player's view at the Firebase, the renderer's draw calls and primitives over --frames frames,
##     then the same with each group hidden in turn (the group's share = the drop); prints AA5DRAWS / AA5SHARE.
## While setting up, drawing is off (render_loop_enabled false) so the software renderer only draws the measured frames.
extends SceneTree

var game
var n := 140
var mode := "census"
var frames := 20
var crafts := ["falcon", "hawk", "sabre", "vulture", "pelican", "longsword"]   # requisition ids (old names: hawk = Ballista, sabre = Lance, vulture = Trebuchet)


func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		var s := String(a)
		if s.begins_with("--n="): n = int(s.substr(4))
		elif s.begins_with("--mode="): mode = s.substr(7)
		elif s.begins_with("--frames="): frames = int(s.substr(9))
	RenderingServer.render_loop_enabled = mode != "render"
	if mode == "render":
		RenderingServer.render_loop_enabled = false
	game = (load("res://fps/scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(game)
	create_timer(3000.0).timeout.connect(func(): print("AA5 watchdog"); quit(2))
	_run.call_deferred()


func _f(k: int) -> void:
	for i in k:
		await physics_frame
		if bool(game.get("paused")):
			load("res://tests/v66common/unpause_v66.gd").unpause(game)


func _alive() -> int:
	var c := 0
	for s in game.soldiers.soldiers:
		if is_instance_valid(s) and bool(s.alive):
			c += 1
	return c


func _run() -> void:
	await _f(600)
	load("res://tests/v66common/unpause_v66.gd").unpause(game)
	print("AA5 dropin: ", await load("res://tests/v67surv/dropin_wait.gd").clear(self, game))
	await _f(120)
	var Req = load("res://fps/v58/req/req.gd")
	var seat := String(load("res://fps/points/points.gd").local_seat)
	var listed := PackedStringArray()
	for r in Req.listed():
		listed.append(String((r as Dictionary).get("id", "")))
	var bought := PackedStringArray()
	for c in crafts:
		if bought.size() >= 3:
			break
		if not listed.has(c):
			continue
		var res: Dictionary = Req.of(game).request(seat, c)
		if res.get("vehicle") != null:
			bought.append(c)
			await _f(30)
			if game.possession.mode != "ON_FOOT":
				print("AA5 exit after %s: %s" % [c, game.possession.exit_vehicle()])
		else:
			print("AA5 buy %s: %s" % [c, str(res).left(200)])
		await _f(30)
	print("AA5 craft bought: %s (menu has %d items)" % [",".join(bought), listed.size()])
	var SV = load("res://fps/v67/survival/surv.gd")
	var sv = SV.get_for(game)
	if sv != null:
		sv.clock = maxf(float(sv.clock), 170.0)
	var d = game.soldiers
	var base: Vector3 = game.player.global_position
	var k := 0
	while _alive() < n and k < 400:
		var a := float(k) * 2.399
		var r := 25.0 + 3.0 * sqrt(float(k))
		var p := base + Vector3(cos(a) * r, 0.0, sin(a) * r)
		var T = load("res://sim/v66/desert/terrain.gd")
		p.y = T.height_at(p.x, p.z) + 0.05
		var unsc := k % 3 != 0
		d.spawn("unsc_marine" if unsc else "cov_grunt", "assault_rifle" if unsc else "plasma_rifle", p, a, ("aa5u%d" if unsc else "aa5c%d") % (k / 6), k % 6 == 0)
		k += 1
		if k % 10 == 0:
			await _f(1)
			print("AA5 spawn k %d alive %d soldiers %d" % [k, _alive(), (d.soldiers as Array).size()])
	var t := 0
	while sv != null and int(sv.stats.get("troops_landed", 0)) <= 0 and int(sv.stats.get("ships_landed", 0)) <= 0 and t < 1800:   # the wave's ships in the air or down (the base guns may shoot them first)
		await _f(60)
		t += 60
		print("AA5 wave wait t %d clock %s stats %s" % [t, sv.mmss(float(sv.clock)), str(sv.stats).left(160)])
	await _f(120)
	print("AA5 scene: alive %d, clock %s, stats %s, vehicles %d" % [_alive(), sv.mmss(float(sv.clock)) if sv != null else "-", str(sv.stats) if sv != null else "-", (game.vehicles as Array).size()])
	if mode == "census":
		_census()
		quit(0)
		return
	_census()
	await _render()
	quit(0)


func _group(n3: Node) -> String:
	var p := String(n3.get_path())
	var parts := p.split("/", false)
	if parts.size() >= 4 and parts[3] == "Director" or p.contains("/Director/"):
		if p.contains("CrowdV66"):
			return "soldiers:crowd"
		return "soldiers:own"
	for v in game.vehicles:
		if is_instance_valid(v) and (v == n3 or (v as Node).is_ancestor_of(n3)):
			return "vehicle:" + String((v as Node).get("actor_id") if (v as Node).get("actor_id") != null else v.name)
	return parts[2] + "/" + _tag(n3) if parts.size() > 2 else p


## the first ancestor (self included) with a script or a real (not @auto) name, named by its script file when it has one
func _tag(n: Node) -> String:
	var x: Node = n
	var hops := 0
	while x != null and x != root and hops < 12:
		var sc = x.get_script()
		if sc != null and String(sc.resource_path) != "" and x != n:
			return String(sc.resource_path).get_file().get_basename()
		var nm := String(x.name)
		if not nm.begins_with("@") and x != n and x.get_parent() != null and x.get_parent().get_parent() != root:
			return nm.rstrip("0123456789_")
		x = x.get_parent()
		hops += 1
	return String(n.name).rstrip("0123456789_")


func _surfaces(g: GeometryInstance3D) -> int:
	if g is MeshInstance3D:
		var m := (g as MeshInstance3D).mesh
		return m.get_surface_count() if m != null else 0
	if g is MultiMeshInstance3D:
		var mm := (g as MultiMeshInstance3D).multimesh
		return mm.mesh.get_surface_count() if mm != null and mm.mesh != null and mm.visible_instance_count != 0 else 0
	return 1


func _visible_in_tree(n3: Node3D) -> bool:
	return n3.is_visible_in_tree()


func _census() -> void:
	var groups := {}
	var meshes := {}
	var stack: Array = [root]
	while not stack.is_empty():
		var nd: Node = stack.pop_back()
		for c in nd.get_children():
			stack.append(c)
		if not (nd is GeometryInstance3D):
			continue
		var g := nd as GeometryInstance3D
		if not g.is_visible_in_tree():
			continue
		var sf := _surfaces(g)
		if sf <= 0:
			continue
		var key := _group(g)
		var e: Array = groups.get(key, [0, 0, 0])
		e[0] += 1
		e[1] += sf
		if g.cast_shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_OFF:
			e[2] += sf
		groups[key] = e
		var mk := ""
		if g is MeshInstance3D and (g as MeshInstance3D).mesh != null:
			mk = (g as MeshInstance3D).mesh.resource_path if (g as MeshInstance3D).mesh.resource_path != "" else "%s:%s" % [key, g.name]
		else:
			mk = "%s:%s" % [key, g.name]
		var me: Array = meshes.get(mk, [0, sf, 0])
		me[0] += 1
		if g.cast_shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_OFF:
			me[2] += 1
		meshes[mk] = me
	var cr = game.soldiers.get_node_or_null("CrowdV66")
	if cr != null:   # the far crowd draws through RenderingServer MultiMeshes (no nodes): one draw per surface per list with instances
		var e := [0, 0, 0]
		for tid in cr.types:
			for lst in cr.types[tid].lists:
				if lst != null and int(lst.cap) > 0:
					e[0] += 1
					e[1] += (lst.mesh as ArrayMesh).get_surface_count()
		groups["soldiers:crowd(RS lists)"] = e
	var keys := groups.keys()
	keys.sort_custom(func(a, b): return int(groups[a][1]) > int(groups[b][1]))
	var tot := [0, 0, 0]
	for kk in keys:
		var e: Array = groups[kk]
		tot[0] += e[0]; tot[1] += e[1]; tot[2] += e[2]
		print("AA5CENSUS %-50s inst %5d surfaces %5d shadow_surfaces %5d" % [kk, e[0], e[1], e[2]])
	print("AA5CENSUS TOTAL inst %d surfaces %d shadow_surfaces %d" % tot)
	var mk2 := meshes.keys()
	mk2.sort_custom(func(a, b): return int(meshes[a][0]) * int(meshes[a][1]) > int(meshes[b][0]) * int(meshes[b][1]))
	for i in mini(25, mk2.size()):
		var me: Array = meshes[mk2[i]]
		print("AA5TOP %-70s copies %4d surfaces %3d shadow_copies %4d" % [String(mk2[i]).right(70), me[0], me[1], me[2]])


func _draws() -> Vector3i:   # median over `frames` frames: x all draws, y prims, z shadow-pass draws (viewport info)
	var a: Array = []
	var p: Array = []
	var sh: Array = []
	var vp := get_root()
	for i in frames:
		await process_frame
		a.append(RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME))
		p.append(RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME))
		sh.append(vp.get_render_info(Viewport.RENDER_INFO_TYPE_SHADOW, Viewport.RENDER_INFO_DRAW_CALLS_IN_FRAME))
	a.sort(); p.sort(); sh.sort()
	return Vector3i(int(a[a.size() / 2]), int(p[p.size() / 2]), int(sh[sh.size() / 2]))


func _coarse(nd: Node) -> String:
	var k := _group(nd)
	if k.begins_with("vehicle"):
		return k
	var parts := k.split("/")
	var top := parts[0]
	if top.begins_with("@"):
		top = "@"
	return (top + "/" + (parts[1] if parts.size() > 1 else "")).rstrip("0123456789_-#")


func _render() -> void:
	RenderingServer.render_loop_enabled = true
	await _draws()
	paused = true   # freeze the fight: the shares below are of one still picture
	await _draws()
	var all := await _draws()
	print("AA5DRAWS all draws %d prims %d shadow_draws %d (frozen)" % [all.x, all.y, all.z])
	var gs := {}
	var stack: Array = [root]
	while not stack.is_empty():
		var nd: Node = stack.pop_back()
		for c in nd.get_children():
			stack.append(c)
		if nd is GeometryInstance3D and (nd as GeometryInstance3D).is_visible_in_tree():
			var key := _coarse(nd)
			if not gs.has(key):
				gs[key] = []
			gs[key].append(nd)
	for key in gs:
		for g in gs[key]:
			if is_instance_valid(g):
				(g as GeometryInstance3D).visible = false
		var w := await _draws()
		for g in gs[key]:
			if is_instance_valid(g):
				(g as GeometryInstance3D).visible = true
		if all.x - w.x != 0:
			print("AA5SHARE %-50s draws %5d shadow_draws %5d prims %8d (nodes %d)" % [key, all.x - w.x, all.z - w.z, all.y - w.y, (gs[key] as Array).size()])
	var again := await _draws()
	print("AA5DRAWS again draws %d prims %d shadow_draws %d (still frozen: equal = shares are clean)" % [again.x, again.y, again.z])
