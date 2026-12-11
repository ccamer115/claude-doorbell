## V68 GROUNDSWEEP probe (Costa 10 Dec: "climbing over an invisible rock" on open sand). Fiction: a video game.
## Boots the real desert row (v66_desert_play_medium + the bat's env), walks the player's body over the whole 12 km map in 256 m steps
## (collision tiles + rock boxes are only built round the body), and at each stop casts straight-down rays every GS_RAY m over the
## 256 m square round it, against EVERY physics layer. Each hit is compared with the drawn ground (the one sampler, terrain.gd):
##   - a DesTile hit off the sampler by > 5 cm            = TERRAIN mismatch (collision ground != drawn ground)
##   - any other static body standing > GS_MIN m above it = a collider on the sand; logged with what it is and whether anything drawn
##     covers that spot. v1.1: checked against the drawn surface itself (ray on a triangle copy of every visible mesh there); UNDRAWN = the
##     collision top stands > GS_DY (0.5) m above the drawn top (or nothing drawn is there: 999) over >= GS_AREA (8) m2 of rays
##     (GS_CHECKS, 400, rays checked per collider) AND most of its checked rays find nothing drawn at all (an invisible wall). LOOSE = over
##     GS_AREA too but drawn art is under it (collision looser than its art, e.g. a building's boxes over a sloped roof): listed, not a fail.
##     Rock boxes: see rockfit_gauge. Moving bodies (vehicles, soldiers: skinned/animated, their
##     drawn pose is not their mesh rest pose) are listed but not judged here.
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

## v1.1 (PC 10 Dec: AnvilWallChunk hits read "undrawn"): the subtree test misses meshes drawn elsewhere in the tree (merged / wall line nodes).
## Now every non-rock hit is checked against the DRAWN surface itself: every visible mesh in the scene whose box holds the point (MultiMesh: each
## instance) is laid as a triangle body on a spare layer, and a ray at the same x, z reads the drawn top. drawn_dy = collision top - drawn top.
const DRAWN_LAYER := 1 << 19
var _geo: Array = []        # [GeometryInstance3D, global AABB]
var _ref_bodies := {}
var _ref_faces := {}       # key -> StaticBody3D (triangle copy of a drawn mesh)

func _collect_geo() -> void:
	_geo.clear()
	for gi in root.find_children("*", "GeometryInstance3D", true, false):
		var g := gi as GeometryInstance3D
		if not g.is_visible_in_tree():
			continue
		if g.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY:
			continue
		if g is MultiMeshInstance3D:
			# v1.2: a headless run (dummy renderer) keeps no MultiMesh instance data: every instance reads back at the origin. The Anvil wall
			# kit (MM_<piece>) is placed from anvil_layout's own list (_ec68_places), so its pieces are laid from that list instead.
			var mm := (g as MultiMeshInstance3D).multimesh
			if mm == null or mm.mesh == null:
				continue
			var par := g.get_parent()
			var places = par.get("_ec68_places") if par != null else null
			if String(g.name).begins_with("MM_") and places is Dictionary:
				for key in places:
					if String(key).get_basename() == String(g.name).substr(3):
						var i := 0
						for xf in places[key]:
							if xf is Transform3D:
								var wxf: Transform3D = (par as Node3D).global_transform * (xf as Transform3D)
								_geo.append([g, wxf * mm.mesh.get_aabb(), mm.mesh, wxf, "%d_%d" % [g.get_instance_id(), i]])
							i += 1
				continue
			var ab := mm.mesh.get_aabb()
			for i in mm.instance_count:
				var ixf: Transform3D = g.global_transform * mm.get_instance_transform(i)
				var ib: AABB = ixf * ab
				if ib.size.x > 600.0 or ib.size.z > 600.0:
					continue
				_geo.append([g, ib, mm.mesh, ixf, "%d_%d" % [g.get_instance_id(), i]])
			continue
		var bb: AABB = g.global_transform * g.get_aabb()
		if bb.size.x > 600.0 or bb.size.z > 600.0:
			continue   # ground chunks, sky, far scenery
		var me: Mesh = (g as MeshInstance3D).mesh if g is MeshInstance3D else null
		_geo.append([g, bb, me, g.global_transform, str(g.get_instance_id())])

var _new_refs := 0
func _ref_for(key: String, mesh: Mesh, xf: Transform3D) -> void:
	if _ref_bodies.has(key) or mesh == null:
		return
	_new_refs += 1
	var b := StaticBody3D.new()
	b.collision_layer = DRAWN_LAYER
	b.collision_mask = 0
	var cs := CollisionShape3D.new()
	var cp := ConcavePolygonShape3D.new()
	var fc := mesh.get_faces()
	_ref_faces[key] = fc.size() / 3
	cp.set_faces(fc)
	cp.backface_collision = true
	cs.shape = cp
	b.add_child(cs)
	root.add_child(b)
	b.global_transform = xf
	_ref_bodies[key] = b

## the drawn top at (x, z) under y_from, or -INF; also the name of what is drawn there
func _drawn_top(p: Vector3) -> Array:
	var keys: Array = []
	for e in _geo:
		if not is_instance_valid(e[0]):
			continue
		var bb: AABB = e[1]
		if not (bb.grow(0.5).has_point(p)) or e[2] == null:
			continue
		_ref_for(String(e[4]), e[2], e[3])
		keys.append("%s[%d tris]" % [String((e[0] as Node).name), int(_ref_faces.get(String(e[4]), -1))])
	if keys.is_empty():
		return [-INF, ""]
	return [INF, ",".join(keys.slice(0, 3))]

func _drawn_dy(space: PhysicsDirectSpaceState3D, p: Vector3, hy: float) -> Array:
	_new_refs = 0
	var r := _drawn_top(p)
	if String(r[1]) == "":
		return [INF, "NOTHING_DRAWN"]
	if _new_refs > 0:   # a body laid this frame is not in the physics space until the next step (Jolt adds bodies in batches)
		await physics_frame
		await physics_frame
	var q := PhysicsRayQueryParameters3D.create(Vector3(p.x, hy + 80.0, p.z), Vector3(p.x, hy - 80.0, p.z), DRAWN_LAYER)
	var h := space.intersect_ray(q)
	if h.is_empty():
		return [INF, "NO_DRAWN_SURFACE_HERE(" + String(r[1]) + ")"]
	return [hy - (h.position as Vector3).y, String(r[1])]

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
	_collect_geo()
	print("GSWEEP drawn-surface check: %d visible meshes indexed" % _geo.size())
	print("GSWEEP start stride %.0f ray %.1f min %.2f band %d/%d box %s ridgefix %s rocks %d" % [stride, ray, hmin, bi, bn, str(bx), OS.get_environment("REACH_RIDGEFIX_V68"), (dg.rock_list as Array).size()])
	t_start = Time.get_ticks_msec()
	var space := pl.get_world_3d().direct_space_state
	var q := PhysicsRayQueryParameters3D.new()
	q.collision_mask = 0xFFFFFFFF & ~DRAWN_LAYER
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
									w["drawn"] = "rock_multimesh" if w.kind == "rock_box" else "?"
									if o is CollisionObject3D:
										w["pos"] = [snappedf((o as Node3D).global_position.x, 0.1), snappedf((o as Node3D).global_position.y, 0.1), snappedf((o as Node3D).global_position.z, 0.1)]
									colliders[id] = w
								colliders[id].cells += 1
								colliders[id].max_up = maxf(float(colliders[id].max_up), snappedf(d, 0.01))
								if colliders[id].kind != "rock_box" and not (o is RigidBody3D or o is CharacterBody3D) and int(colliders[id].get("checked", 0)) < int(_env("GS_CHECKS", "400")):
									colliders[id]["checked"] = int(colliders[id].get("checked", 0)) + 1
									var dd: Array = await _drawn_dy(space, h.position, hy)
									var dyv := float(dd[0])
									if dyv > float(_env("GS_DY", "0.5")):
										colliders[id]["over"] = int(colliders[id].get("over", 0)) + 1
									if not is_finite(dyv):
										colliders[id]["none"] = int(colliders[id].get("none", 0)) + 1
									if dyv > float(colliders[id].get("worst_dy", -INF)) or not colliders[id].has("worst_dy"):
										colliders[id]["worst_dy"] = snappedf(dyv, 0.01) if is_finite(dyv) else 999.0
										colliders[id]["worst_at"] = [snappedf(xx, 0.1), snappedf(zz, 0.1)]
										colliders[id]["drawn"] = String(dd[1])
					xx += ray
				zz += ray
			x += stride
		_collect_geo()
		print("GSWEEP row z %.0f done: rays %d miss %d colliders %d terr %d  %.0f s" % [z, nrays, nmiss, colliders.size(), terr.size(), (Time.get_ticks_msec() - t_start) / 1000.0])
		z += stride
	# summary
	var kinds := {}
	var undrawn := []
	var loose := []
	for id in colliders:
		var w: Dictionary = colliders[id]
		var k := "%s|%s" % [w.kind, w.script.get_file()]
		kinds[k] = int(kinds.get(k, 0)) + 1
		var area := float(int(w.get("over", 0))) * ray * ray
		w["over_m2"] = area
		var none_share := float(int(w.get("none", 0))) / maxf(1.0, float(int(w.get("checked", 0))))
		if w.kind != "rock_box" and area >= float(_env("GS_AREA", "8.0")) and none_share < 0.5:
			loose.append(w)
		if w.kind != "rock_box" and area >= float(_env("GS_AREA", "8.0")) and none_share >= 0.5:
			undrawn.append(w)
	for k in kinds:
		print("GSWEEP kind %s : %d" % [k, kinds[k]])
	for w in undrawn:
		print("GSWEEP UNDRAWN %s %s at %s up %.2f cells %d layer %d: %.0f m2 stands > %s m above the drawn surface (%d of %d rays checked), worst %.2f m at %s (%s)" % [w.kind, w.path, str(w.first), float(w.max_up), int(w.cells), int(w.layer), float(w.over_m2), _env("GS_DY", "0.5"), int(w.get("over", 0)), int(w.get("checked", 0)), float(w.get("worst_dy", 0.0)), str(w.get("worst_at", [])), String(w.drawn)])
	for w in loose:
		print("GSWEEP LOOSE %s %s at %s: %.0f m2 of its collision stands > %s m above its own drawn surface, worst %.2f m at %s (%s)" % [w.kind, w.path, str(w.first), float(w.over_m2), _env("GS_DY", "0.5"), float(w.get("worst_dy", 0.0)), str(w.get("worst_at", [])), String(w.drawn)])
	var city_loose := 0
	for w in loose:
		if String(w.path).find("CityCollision") >= 0:
			city_loose += 1
	var tower_loose := 0
	for w in loose:
		var pth := String(w.path)
		if pth.find("B_sensor_tower") >= 0 or pth.find("B_shield_tower") >= 0 or pth.find("B_supply_depot") >= 0:
			tower_loose += 1
	print("GSWEEP tower_loose %d (Anvil sensor/shield tower + supply depot collision over its art; towercoll_v68 on = 0; needs those buildings: REACH_S4G_CONTROL=allbuildings)" % tower_loose)   # v1.4
	print("GSWEEP city_loose %d (damaged-ruin collision over its art; citycoll_v68 on = 0)" % city_loose)   # v1.3
	print("GSWEEP terrain mismatches %d (first 20: %s)" % [terr.size(), str(terr.slice(0, 20))])
	print("GSWEEP done rays %d miss %d colliders %d undrawn %d loose %d terr %d in %.0f s" % [nrays, nmiss, colliders.size(), undrawn.size(), loose.size(), terr.size(), (Time.get_ticks_msec() - t_start) / 1000.0])
	var outp := _env("GS_OUT", "user://gsweep.json")
	var f := FileAccess.open(outp, FileAccess.WRITE)
	if f != null:
		f.store_string(JSON.stringify({"colliders": colliders.values(), "terrain": terr, "rays": nrays, "miss": nmiss}))
		f.close()
	quit(0)
