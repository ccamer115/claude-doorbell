## V68 GROUNDSWEEP probe (Costa 10 Dec: "climbing over an invisible rock" on open sand). Fiction: a video game.
## Boots the real desert row (v66_desert_play_medium + the bat's env), walks the player's body over the whole 12 km map in 256 m steps
## (collision tiles + rock boxes are only built round the body), and at each stop casts straight-down rays every GS_RAY m over the
## 256 m square round it, against EVERY physics layer. Each hit is compared with the drawn ground (the one sampler, terrain.gd):
##   - a DesTile hit off the sampler by > 5 cm            = TERRAIN mismatch (collision ground != drawn ground)
##   - any other static body standing > GS_MIN m above it = a collider on the sand; logged with what it is and whether anything drawn
##     covers that spot (a visible mesh, or the rock MultiMesh the box belongs to)
## Output: GSWEEP lines + a JSON (GS_OUT). Env: GS_BAND "i/n" (stop rows split over jobs), GS_STRIDE (256), GS_RAY (2.0), GS_MIN (0.3),
## GS_BOX "x0,z0,x1,z1" (sweep only that box).
extends SceneTree
const Terrain := preload("res://sim/v66/desert/terrain.gd")
var demo
var dg = null
var out := {}
var t_start := 0

func _initialize() -> void:
	var doc = JSON.parse_string(FileAccess.get_file_as_string("res://data/ui/tests_menu_v59.json"))
	for r in load("res://tests/v67net/net_row.gd")._rows(doc):
		if String(r.get("id", "")) == "v66_desert_play_medium":
			for k in (r.get("env", {}) as Dictionary):
				if OS.get_environment(String(k)) == "":
					OS.set_environment(String(k), String(r.env[k]))
	root.size = Vector2i(1280, 720)
	demo = (load("res://fps/scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(demo)
	_run.call_deferred()

func _env(k: String, d: String) -> String:
	return OS.get_environment(k) if OS.get_environment(k) != "" else d

func _loaded() -> bool:
	var dl = root.find_child("DesLoadV66", true, false)
	if dl == null:
		return bool(demo.get("desert_v66"))
	var sc = dl.get("screen")
	return sc == null or not is_instance_valid(sc) or bool(sc.get("lifted"))

func _frames(n: int) -> void:
	for i in n:
		await physics_frame

func _find_dg(n: Node):
	var s = n.get_script()
	if s != null and String(s.resource_path).ends_with("desert_game_node.gd"):
		return n
	for c in n.get_children():
		var r = _find_dg(c)
		if r != null:
			return r
	return null

## what a collider is: kind + a readable path
func _what(o: Object) -> Dictionary:
	var n := o as Node
	if n == null:
		return {"kind": "non-node", "path": str(o)}
	var p := str(n.get_path())
	var sc = n.get_script()
	var kind := n.get_class()
	if n.name.begins_with("DesTile_"):
		kind = "terrain_tile"
	elif dg != null and n.get_parent() == dg and n is StaticBody3D:
		kind = "rock_box"
	return {"kind": kind, "path": p, "script": (String(sc.resource_path) if sc != null else ""), "layer": int(n.get("collision_layer")) if n.get("collision_layer") != null else -1}

## Is something drawn at point p near this collider? Searches the collider's own subtree and up to 3 ancestors' subtrees (not the map root)
func _drawn_near(o: Object, p: Vector3) -> String:
	var n := o as Node
	if n == null:
		return "?"
	var anc: Node = n
	for i in 4:
		if anc == null or anc == dg or anc == demo or anc == root:
			break
		for gi in anc.find_children("*", "GeometryInstance3D", true, false):
			var g := gi as GeometryInstance3D
			if not g.is_visible_in_tree():
				continue
			var bb: AABB = g.global_transform * g.get_aabb()
			if bb.grow(1.0).has_point(p):
				return "drawn:" + String(g.name)
		anc = anc.get_parent()
	return "NOTHING_DRAWN"

func _run() -> void:
	var t0 := Time.get_ticks_msec()
	while not _loaded() and Time.get_ticks_msec() - t0 < 240000:
		await process_frame
	load("res://tests/v66common/unpause_v66.gd").unpause(demo)
	demo.set_paused(false)
	await _frames(60)
	Terrain.load_map()
	dg = _find_dg(root)
	if dg == null:
		print("GSWEEP no desert node")
		quit(1)
		return
	var coll: Node3D = dg.collide
	var stride := float(_env("GS_STRIDE", "256"))
	var ray := float(_env("GS_RAY", "2.0"))
	var hmin := float(_env("GS_MIN", "0.3"))
	var band := _env("GS_BAND", "0/1").split("/")
	var bi := int(band[0]); var bn := int(band[1])
	var bx := [-Terrain.half, -Terrain.half, Terrain.half, Terrain.half]
	if _env("GS_BOX", "") != "":
		var ps := _env("GS_BOX", "").split(",")
		bx = [float(ps[0]), float(ps[1]), float(ps[2]), float(ps[3])]
	var pl: Node3D = demo.player
	var ex: Array[RID] = [pl.get_rid()]
	print("GSWEEP start stride %.0f ray %.1f min %.2f band %d/%d box %s ridgefix %s rocks %d" % [stride, ray, hmin, bi, bn, str(bx), OS.get_environment("REACH_RIDGEFIX_V68"), (dg.rock_list as Array).size()])
	t_start = Time.get_ticks_msec()
	var space := pl.get_world_3d().direct_space_state
	var q := PhysicsRayQueryParameters3D.new()
	q.collision_mask = 0xFFFFFFFF
	q.collide_with_areas = false
	q.exclude = ex
	var colliders := {}    # instance id -> record
	var terr := []         # terrain mismatches
	var nrays := 0
	var nmiss := 0
	var row_i := 0
	var z := float(bx[1]) + stride * 0.5
	while z < float(bx[3]):
		if row_i % bn != bi:
			row_i += 1; z += stride
			continue
		row_i += 1
		var x := float(bx[0]) + stride * 0.5
		while x < float(bx[2]):
			var gy := Terrain.height_at(x, z)
			pl.global_position = Vector3(x, gy + 80.0, z)
			if pl is CharacterBody3D:
				(pl as CharacterBody3D).velocity = Vector3.ZERO
			coll.refresh()
			dg._rock_bodies()
			await _frames(2)
			space = pl.get_world_3d().direct_space_state
			var hs := stride * 0.5
			var zz := z - hs + ray * 0.5
			while zz < z + hs:
				var xx := x - hs + ray * 0.5
				while xx < x + hs:
					if Terrain.inside(xx, zz):
						var g := Terrain.height_at(xx, zz)
						q.from = Vector3(xx, g + 30.0, zz)
						q.to = Vector3(xx, g - 3.0, zz)
						var h := space.intersect_ray(q)
						nrays += 1
						if h.is_empty():
							nmiss += 1
						else:
							var hy: float = (h.position as Vector3).y
							var d := hy - g
							var o: Object = h.collider
							var nm := String((o as Node).name) if o is Node else ""
							if nm.begins_with("DesTile_"):
								if absf(d) > 0.05:
									terr.append([snappedf(xx, 0.1), snappedf(zz, 0.1), snappedf(d, 0.01)])
							elif d > hmin:
								var id := o.get_instance_id()
								if not colliders.has(id):
									var w := _what(o)
									w["first"] = [snappedf(xx, 0.1), snappedf(zz, 0.1)]
									w["ground_y"] = snappedf(g, 0.01)
									w["cells"] = 0
									w["max_up"] = 0.0
									w["drawn"] = "rock_multimesh" if w.kind == "rock_box" else _drawn_near(o, h.position)
									if o is CollisionObject3D:
										w["pos"] = [snappedf((o as Node3D).global_position.x, 0.1), snappedf((o as Node3D).global_position.y, 0.1), snappedf((o as Node3D).global_position.z, 0.1)]
									colliders[id] = w
								colliders[id].cells += 1
								colliders[id].max_up = maxf(float(colliders[id].max_up), snappedf(d, 0.01))
					xx += ray
				zz += ray
			x += stride
		print("GSWEEP row z %.0f done: rays %d miss %d colliders %d terr %d  %.0f s" % [z, nrays, nmiss, colliders.size(), terr.size(), (Time.get_ticks_msec() - t_start) / 1000.0])
		z += stride
	# summary
	var kinds := {}
	var undrawn := []
	for id in colliders:
		var w: Dictionary = colliders[id]
		var k := "%s|%s" % [w.kind, w.script.get_file()]
		kinds[k] = int(kinds.get(k, 0)) + 1
		if String(w.drawn) == "NOTHING_DRAWN":
			undrawn.append(w)
	for k in kinds:
		print("GSWEEP kind %s : %d" % [k, kinds[k]])
	for w in undrawn:
		print("GSWEEP UNDRAWN %s %s at %s up %.2f cells %d layer %d" % [w.kind, w.path, str(w.first), float(w.max_up), int(w.cells), int(w.layer)])
	print("GSWEEP terrain mismatches %d (first 20: %s)" % [terr.size(), str(terr.slice(0, 20))])
	print("GSWEEP done rays %d miss %d colliders %d undrawn %d terr %d in %.0f s" % [nrays, nmiss, colliders.size(), undrawn.size(), terr.size(), (Time.get_ticks_msec() - t_start) / 1000.0])
	var outp := _env("GS_OUT", "user://gsweep.json")
	var f := FileAccess.open(outp, FileAccess.WRITE)
	if f != null:
		f.store_string(JSON.stringify({"colliders": colliders.values(), "terrain": terr, "rays": nrays, "miss": nmiss}))
		f.close()
	quit(0)
