extends SceneTree
## EDGECAPS_V68 dumps that need no desert (Claude2 L0, 8 Dec 2026; coordinator 02:59Z). Fiction: a video game. Test code only, fold copy only. Headless:
##   godot --headless --path . -s res://tests/v68/edgecaps/model_dump.gd -- --what=walls|e2|elephant [--red=empty]
## walls     a small player wall set (3 titanium walls, a turret corner, the R4 gate) built by the game's own fps/v66/desert/walline.gd on a stand-in game node,
##           on the real terrain heights (Terrain.load_map only, no desert scene). Two dumps: half (20,8,20) round the gate, and the whole set.
## e2        MODEL ONLY: the Trebuchet E2's collision json (trebuchet_e2-collision.json) built the way controller.gd setup_imported() and the walk floor do:
##           31 hull parts (convex, layer 4, rest pose: ramp shut in the hitboxes), 71 walk pieces (convex, layer 512, the ramp slab at the ramp-down pose) and the
##           4 gear boxes. Craft frame, origin at 0. NOT in it: anything craftw1 / crash / the desert adds at run time.
## elephant  MODEL ONLY: the Elephant's VDMG-01 R2 _COLLISION.glb, every COLLISION_ piece as a convex shape in the model frame, the way vehicle_v58._build_colliders()
##           does (tyre pieces kept and listed by name). NOT in it: toewedge, elephantsolid, the skirt, or anything the desert adds.
## --red=empty  builds nothing: the dump must come out with 0 shapes (red control).
## walls only (EDGECAPS_V68 walls, cloud 8 Dec): --ground=tiles  adds the desert's own collision ground under the set (fps/v66/desert/terrain_collide.gd,
##   HeightMapShape3D tiles, 3 x 3 round the set's centre) so the dump carries the real ground (the cloud's flat stand-in made false locks);
##   --pose=raised|mid|lowered  poses every piece on TRANSIT_LOWER at 0 / 1.40 / 2.80 s (raised = the game's _pose_all). Files then end _<pose>[_tiles].
##   Prints the ground (Rim v4 on/off: sim/v67/desertrim/rim.gd on(), env REACH_DESERTRIM_V67=on|off wins), the height-file sha and the ground under each
##   vertex. With --ground or --pose the file names also end _rim or _base (Claude1 08:31Z: sweep both grounds, Rim first).
const EdgeDump := preload("res://tests/v68/edgecaps/edge_dump.gd")
const Terrain := preload("res://sim/v66/desert/terrain.gd")
const E2_COL := "res://assets/v66/ffx02/trebuchet_e2/trebuchet_e2-collision.json"
const EL_COL := "res://assets/official/UNSC/vehicles/n21_final_2026-11-24/elephant/vdmg01_r2_collision/M313_Elephant_R5d_COLLISION.glb"

class FakeGame:
	extends Node
	var veh58: Array = []
	var rover = null

var what := ""
var red := ""
var n := 0
var wl: Node3D = null
var centre := Vector3.ZERO
var full_c := Vector3.ZERO
var full_h := Vector3.ZERO
var tag_extra := ""
var ground := ""
var pose := "raised"
var rim_on := false
const POSE_T := {"raised": 0.0, "mid": 1.4, "lowered": 2.8}


func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--what="): what = a.substr(7)
		if a.begins_with("--red="): red = a.substr(6)
		if a.begins_with("--ground="): ground = a.substr(9)
		if a.begins_with("--pose="): pose = a.substr(7)
	if not POSE_T.has(pose):
		push_error("MODELDUMP: --pose must be raised, mid or lowered")
		pose = "raised"
	if red == "empty":
		return
	match what:
		"walls": _walls()
		"e2": _e2()
		"elephant": _elephant()
		_: print("MODELDUMP unknown --what=%s" % what)


func _walls() -> void:
	Terrain.load_map()
	var g := FakeGame.new()
	root.add_child(g)
	wl = Node3D.new()
	wl.set_script(load("res://fps/v66/desert/walline.gd"))
	root.add_child(wl)
	# the set: wall, wall, gate, wall (3 walls + the gate) on the hex rule (60 degree turns), the turret as the corner; start = the real line's start
	var cfg: Dictionary = load("res://sim/v66/desert/loader.gd").json("wall_line.json")
	cfg["edges"] = [{"deg": 0, "kind": "titanium"}, {"deg": 60, "kind": "titanium"}, {"deg": 0, "kind": "gate_titanium"}, {"deg": 300, "kind": "titanium"}]
	cfg["vertex"] = ["none", "post", "turret", "post", "none"]
	wl.game = g
	wl.name = "WallLineV66"
	wl.cfg = cfg
	var p := Vector2(float(cfg.start[0]), float(cfg.start[1]))
	wl.verts = [p]
	for e in cfg.edges:
		var r := deg_to_rad(float(e.deg))
		p = p + Vector2(cos(r), sin(r)) * 18.0
		wl.verts.append(p)
	for i in (cfg.edges as Array).size():
		var e: Dictionary = cfg.edges[i]
		wl.edges.append({"a": i, "b": i + 1, "kind": String(e.kind), "mid": (wl.verts[i] + wl.verts[i + 1]) * 0.5})
		if String(e.kind).begins_with("gate"):
			wl.gate_i = i
	for i in (wl.edges as Array).size():
		wl._build_edge(i)
	for i in (wl.verts as Array).size():
		wl._build_vertex(i)
	wl._pose_all.call_deferred()
	var gm: Vector2 = wl.edges[wl.gate_i].mid
	centre = Vector3(gm.x, Terrain.height_at(gm.x, gm.y) + 4.0, gm.y)
	var lo: Vector2 = wl.verts[0]
	var hi: Vector2 = wl.verts[0]
	for v in wl.verts:
		lo = Vector2(minf(lo.x, v.x), minf(lo.y, v.y)); hi = Vector2(maxf(hi.x, v.x), maxf(hi.y, v.y))
	var mid := (lo + hi) * 0.5
	full_c = Vector3(mid.x, centre.y, mid.y)
	full_h = Vector3((hi.x - lo.x) * 0.5 + 6.0, 8.0, (hi.y - lo.y) * 0.5 + 6.0)
	tag_extra = "edges %d, vertices %d, gate edge %d, pieces %d" % [(wl.edges as Array).size(), (wl.verts as Array).size(), wl.gate_i, (wl.pieces as Dictionary).size()]
	var sha = Terrain.meta.get("sha256", {})
	rim_on = ResourceLoader.exists("res://sim/v67/desertrim/rim.gd") and bool(load("res://sim/v67/desertrim/rim.gd").on())
	print("MODELDUMP ground: %s, height file sha %s (from the map json the game loaded), map %s" % ["RIM v4 (desertrim_v67 on)" if rim_on else "BASE (desertrim_v67 off)",
		String(sha.get("height_2m.r16", "?")) if sha is Dictionary else str(sha), String(Terrain.meta.get("map", "?"))])
	for i in (wl.verts as Array).size():
		var v: Vector2 = wl.verts[i]
		print("MODELDUMP ground at vertex %d (%.2f, %.2f): %.3f" % [i, v.x, v.y, Terrain.height_at(v.x, v.y)])
	if ground == "tiles":   # the game's own ground collision, kept by watching a marker at the set's centre (ring 1 = 3 x 3 tiles of 128 m)
		var tc := Node3D.new()
		tc.set_script(load("res://fps/v66/desert/terrain_collide.gd"))
		root.add_child(tc)
		var mk := Node3D.new()
		root.add_child(mk)
		mk.position = full_c
		tc.call("watch", mk)
	if pose != "raised" or ground != "":
		tag_extra += ", pose %s, ground %s, %s" % [pose, ground if ground != "" else "none", "rim" if rim_on else "base"]


func _body(layer: int) -> StaticBody3D:
	var b := StaticBody3D.new()
	b.collision_layer = layer
	root.add_child(b)
	return b


func _hull(b: StaticBody3D, pts: Array, nm: String) -> void:
	var s := ConvexPolygonShape3D.new()
	var v := PackedVector3Array()
	for q in pts:
		v.append(Vector3(float(q[0]), float(q[1]), float(q[2])))
	s.points = v
	var c := CollisionShape3D.new()
	c.shape = s
	c.name = nm
	b.add_child(c)


func _e2() -> void:
	var d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(E2_COL))
	var hull := _body(4)
	for i in (d.parts as Array).size():
		_hull(hull, d.parts[i], "part%d" % i)
	for p in d.gear:   # controller add_part(p, Vector3(1.3, 0.4, 2))
		var c := CollisionShape3D.new()
		var bx := BoxShape3D.new()
		bx.size = Vector3(1.3, 0.4, 2.0)
		c.shape = bx
		c.position = Vector3(float(p[0]), float(p[1]), float(p[2]))
		hull.add_child(c)
	var walk := _body(512)
	for i in (d.walk as Array).size():
		_hull(walk, d.walk[i], String(d.walk_names[i]) if i < (d.get("walk_names", []) as Array).size() else "walk%d" % i)
	centre = Vector3(0, 4, 0)
	tag_extra = "parts %d, gear %d, walk %d" % [(d.parts as Array).size(), (d.gear as Array).size(), (d.walk as Array).size()]


func _elephant() -> void:
	var cs := (load(EL_COL) as PackedScene).instantiate()
	root.add_child(cs)   # in the tree so global transforms resolve; the meshes are not bodies
	var b := _body(4)
	var stack: Array = [cs]
	var k := 0
	var tyres := []
	while not stack.is_empty():
		var c: Node = stack.pop_back()
		for ch in c.get_children():
			stack.append(ch)
		if c is MeshInstance3D and String(c.name).begins_with("COLLISION_") and (c as MeshInstance3D).mesh != null:
			var sh := CollisionShape3D.new()
			sh.shape = ((c as MeshInstance3D).mesh as Mesh).create_convex_shape(true, false)
			sh.transform = _chain(c, cs)   # the local transforms up to the glb root (vehicle_v58 chain(); the tree is not active in _initialize)
			sh.name = String(c.name)
			b.add_child(sh)
			k += 1
			if String(c.name).contains("Tyre"):
				tyres.append(String(c.name))
	centre = Vector3(0, 5, 0)
	tag_extra = "COLLISION_ pieces %d (tyres kept: %s)" % [k, ", ".join(tyres)]


func _chain(c: Node, top: Node) -> Transform3D:
	var t := Transform3D.IDENTITY
	var k: Node = c
	while k != null and k != top:
		if k is Node3D:
			t = (k as Node3D).transform * t
		k = k.get_parent()
	if top is Node3D:
		t = (top as Node3D).transform * t
	return t


func _physics_process(_dt: float) -> bool:
	n += 1
	if n == 5 and what == "walls" and wl != null and pose != "raised":   # after _pose_all (deferred): every piece to the asked time on TRANSIT_LOWER
		for k in wl.pieces:
			for pc in wl.pieces[k]:
				pc.pose(float(POSE_T[pose]), true)
	if n < 10:
		return false
	var w := root.get_world_3d()
	var r := "red_" + red + "_" if red != "" else ""
	match what:
		"walls":
			var sfx := ("_" + pose if pose != "raised" else "") + ("_" + ground if ground != "" else "")
			if pose != "raised" or ground != "":
				sfx += "_rim" if rim_on else "_base"
			print("MODELDUMP walls %s shapes=%d" % [tag_extra, EdgeDump.dump(w, centre, Vector3(20, 8, 20), "user://edgecaps_%swalls%s.json" % [r, sfx], "walls_gate_half20 (" + tag_extra + ")")])
			if red == "":
				print("MODELDUMP walls_full shapes=%d" % EdgeDump.dump(w, full_c, full_h, "user://edgecaps_walls_full%s.json" % sfx, "walls_whole_set (" + tag_extra + ")"))
		"e2":
			print("MODELDUMP e2 %s shapes=%d" % [tag_extra, EdgeDump.dump(w, centre, Vector3(15, 8, 15), "user://edgecaps_%se2.json" % r, "MODEL ONLY trebuchet_e2 parked (" + tag_extra + ")")])
		"elephant":
			print("MODELDUMP elephant %s shapes=%d" % [tag_extra, EdgeDump.dump(w, centre, Vector3(15, 10, 15), "user://edgecaps_%selephant.json" % r, "MODEL ONLY elephant parked (" + tag_extra + ")")])
	return true
