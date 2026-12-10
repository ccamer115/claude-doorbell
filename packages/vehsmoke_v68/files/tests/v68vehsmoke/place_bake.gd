## V68 VEHSMOKE place bake: measures each vehicle's model and prints its fire point and smoke vents for data/v68/vehsmoke.json "place". Fiction: a video game.
## Headless, desert row, REACH_SURVIVAL_V67=off. VS_BAKE_ROWS = comma list of row ids (default: the MAD ground vehicles). Each result is one line: PLACE {"<row>": {...}}
## tools/bake_places.py runs this and merges the lines into the json (rows listed in its KEEP set, hand-placed and approved, are never overwritten).
## Rules (from Costa's approved Bull, 10 Dec 2026): smoke = several vents on the top surface around where the engine would be, pushed out beside a turret;
## fire = on the deck under the turret's rear overhang when there is one, else just behind the turret, else at the engine. engine = front | mid | rear (ENGINE table).
extends SceneTree
const MAD := ["warthog_lrv", "warthog_gauss", "warthog_rocket", "warthog_troop", "mongoose", "mongoose_r5", "gungoose_r5", "scorpion", "grizzly", "rhino", "cobra", "wolverine", "elephant", "siltback"]
const ENGINE := {"warthog_lrv": "front", "warthog_gauss": "front", "warthog_rocket": "front", "warthog_troop": "front", "elephant": "rear"}
var demo

func _initialize() -> void:
	var doc = JSON.parse_string(FileAccess.get_file_as_string("res://data/ui/tests_menu_v59.json"))
	for r in load("res://tests/v67net/net_row.gd")._rows(doc):
		if String(r.get("id", "")) == "v66_desert_play_medium":
			for k in (r.get("env", {}) as Dictionary):
				if OS.get_environment(String(k)) == "":
					OS.set_environment(String(k), String(r.env[k]))
	demo = (load("res://fps/scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(demo)
	create_timer(540.0).timeout.connect(func(): print("BAKE watchdog"); quit(1))
	_run.call_deferred()

func _loaded() -> bool:
	var dl = root.find_child("DesLoadV66", true, false)
	if dl == null:
		return bool(demo.get("desert_v66"))
	var sc = dl.get("screen")
	return sc == null or not is_instance_valid(sc) or bool(sc.get("lifted"))

func _in_turret(n: Node, v: Node) -> bool:
	var p: Node = n
	while p != null and p != v:
		var nm := String(p.name).to_upper()
		if nm.find("TURRET") >= 0 and nm.find("SECONDARY") < 0:
			return true
		p = p.get_parent()
	return false

func _r3(x: float) -> float:
	return snappedf(x, 0.001)

func _bake(v) -> Dictionary:
	var FF = load("res://fps/v58/foefire_v58.gd")
	var id := String(v.row.get("id", ""))
	var box: AABB = FF._local_box(v)
	var half: float = FF.half_size(v)
	var c: Vector3 = box.get_center()
	var L: float = box.size.z
	var W: float = box.size.x
	var inv: Transform3D = (v as Node3D).global_transform.affine_inverse()
	# meshes, and the turret's box
	var meshes: Array = []
	var T := AABB()
	var has_t := false
	var stack: Array = [v]
	while not stack.is_empty():
		var n: Node = stack.pop_back()
		for k in n.get_children():
			stack.append(k)
		if n is MeshInstance3D and (n as MeshInstance3D).mesh != null and (n as MeshInstance3D).is_visible_in_tree():
			var xf: Transform3D = inv * (n as MeshInstance3D).global_transform
			var tur := _in_turret(n, v)
			meshes.append([n, xf, tur])
			if tur:
				var a: AABB = xf * (n as MeshInstance3D).mesh.get_aabb()
				T = a if not has_t else T.merge(a)
				has_t = true
	if has_t:   # the union includes the barrel, which runs forward: the turret body is taken as at most 45% of the hull length from the turret's rear end
		var z0: float = maxf(T.position.z, T.end.z - 0.45 * L)
		T = AABB(Vector3(T.position.x, T.position.y, z0), Vector3(T.size.x, T.size.y, T.end.z - z0))
	if has_t and (T.size.x > W * 0.8 or T.size.z < L * 0.12):
		has_t = false   # a "turret" that is the whole hull, or only a small gun mount: treat as none
	var eng := String(ENGINE.get(id, "mid"))
	var ez: float = c.z + L * (-0.3 if eng == "front" else (0.3 if eng == "rear" else 0.05))
	# queries: [x, z, exclude_turret, best_y]
	var Q: Array = []
	var nv := 4 if half > 4.5 else (3 if half > 2.5 else 2)
	var offs: Array = [[-0.2, -0.06], [0.2, 0.0], [-0.17, 0.1], [0.18, -0.12]] if nv == 4 else ([[-0.18, 0.0], [0.18, 0.04], [0.0, -0.08]] if nv == 3 else [[-0.12, 0.0], [0.12, 0.05]])
	for i in nv:
		var x: float = c.x + W * float(offs[i][0])
		var z: float = ez + L * float(offs[i][1])
		if has_t and x > T.position.x - 0.25 and x < T.end.x + 0.25 and z > T.position.z - 0.25 and z < T.end.z + 0.25:
			var right: bool = float(offs[i][0]) > 0.0 or (float(offs[i][0]) == 0.0 and i % 2 == 1)
			x = (T.end.x + 0.4) if right else (T.position.x - 0.4)
			x = clampf(x, box.position.x + 0.25, box.end.x - 0.25)
		Q.append([x, z, false, -INF])
	var qi_eng := Q.size()
	Q.append([c.x, ez, false, -INF])
	var qi_under := -1
	var qi_behind := -1
	if has_t:
		qi_under = Q.size()
		Q.append([T.get_center().x, T.end.z - minf(0.6, 0.15 * T.size.z), true, -INF])
		qi_behind = Q.size()
		Q.append([T.get_center().x, minf(T.end.z + 0.35, box.end.z - 0.3), false, -INF])
	var tris := 0
	for m in meshes:
		var faces: PackedVector3Array = (m[0] as MeshInstance3D).mesh.get_faces()
		var xf: Transform3D = m[1]
		var tur: bool = m[2]
		var i := 0
		var n := faces.size()
		while i + 2 < n:
			var a: Vector3 = xf * faces[i]
			var b: Vector3 = xf * faces[i + 1]
			var d: Vector3 = xf * faces[i + 2]
			i += 3
			tris += 1
			var x0 := minf(a.x, minf(b.x, d.x))
			var x1 := maxf(a.x, maxf(b.x, d.x))
			var z0 := minf(a.z, minf(b.z, d.z))
			var z1 := maxf(a.z, maxf(b.z, d.z))
			for q in Q:
				var qx: float = q[0]
				var qz: float = q[1]
				if qx < x0 or qx > x1 or qz < z0 or qz > z1 or (tur and bool(q[2])):
					continue
				var den: float = (b.z - d.z) * (a.x - d.x) + (d.x - b.x) * (a.z - d.z)
				if absf(den) < 1e-9:
					continue
				var w0: float = ((b.z - d.z) * (qx - d.x) + (d.x - b.x) * (qz - d.z)) / den
				var w1: float = ((d.z - a.z) * (qx - d.x) + (a.x - d.x) * (qz - d.z)) / den
				var w2: float = 1.0 - w0 - w1
				if w0 < 0.0 or w1 < 0.0 or w2 < 0.0:
					continue
				var y: float = w0 * a.y + w1 * b.y + w2 * d.y
				if y > float(q[3]):
					q[3] = y
	var pt := func(q: Array, lift: float) -> Dictionary:
		var y: float = float(q[3]) if float(q[3]) > -1e8 else c.y
		return {"back": _r3((float(q[1]) - c.z) / half), "up": _r3((y + lift - c.y) / half), "side": _r3((float(q[0]) - c.x) / half)}
	var vents: Array = []
	for i in nv:
		vents.append(pt.call(Q[i], 0.0))
	var fire: Dictionary = pt.call(Q[qi_eng], 0.05)
	var how := "engine"
	if has_t and eng != "front":
		var u: Array = Q[qi_under]
		if float(u[3]) > -1e8 and float(u[3]) < T.position.y + 0.15 * T.size.y:
			fire = pt.call(u, 0.05)
			how = "under turret"
		else:
			fire = pt.call(Q[qi_behind], 0.05)
			how = "behind turret"
	print("BAKE %s half %.2f box %s tris %d turret %s engine %s fire %s" % [id, half, str(box.size), tris, str(T) if has_t else "none", eng, how])
	return {"fire": fire, "vents": vents}

func _run() -> void:
	while not _loaded():
		await process_frame
	for i in 60:
		await physics_frame
	var want: Array = MAD
	if OS.get_environment("VS_BAKE_ROWS") != "":
		want = Array(OS.get_environment("VS_BAKE_ROWS").split(","))
	var seen := {}
	for v in demo.veh58:
		var id := String(v.row.get("id", ""))
		if not want.has(id) or seen.has(id):
			continue
		seen[id] = true
		print("PLACE " + JSON.stringify({id: _bake(v)}))
	for id in want:
		if not seen.has(id):
			print("BAKE MISSING %s (not on this map)" % id)
	print("BAKE done %d" % seen.size())
	quit(0)
