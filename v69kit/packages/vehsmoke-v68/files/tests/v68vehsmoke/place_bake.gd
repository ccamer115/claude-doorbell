## V68 VEHSMOKE place bake: measures each vehicle's model and prints its fire point and smoke vents for data/v68/vehsmoke.json "place". Fiction: a video game.
## Headless, desert row, REACH_SURVIVAL_V67=off. VS_BAKE_ROWS = comma list of row ids (default: the MAD ground vehicles). Each result is one line: PLACE {"<row>": {...}}
## tools/bake_places.py runs this and merges the lines into the json (rows listed in its KEEP set, hand-placed and approved, are never overwritten).
## Rules (from Costa's approved Bull, 10 Dec 2026): smoke = several vents on the top surface around where the engine would be, pushed out beside a turret;
## fire = on the deck under the turret's rear overhang when there is one, else just behind the turret, else at the engine. engine = front | mid | rear (ENGINE table).
extends SceneTree
const MAD := ["warthog_lrv", "warthog_gauss", "warthog_rocket", "warthog_troop", "mongoose", "mongoose_r5", "gungoose_r5", "scorpion", "grizzly", "rhino", "cobra", "wolverine", "elephant", "siltback"]
const ENGINE := {"warthog_lrv": "front", "warthog_gauss": "front", "warthog_rocket": "front", "warthog_troop": "front", "elephant": "rear", "mongoose": "front", "mongoose_r5": "front"}
## Hand hints for models whose engine is not where the rules guess (Costa 10 Dec 16:41Z: Jackrabbit, Tortoise, Beaver "more logical locations where the engine would be").
## Metres in the vehicle's own frame (front = -z). A spot is snapped onto the model's surface: ["top", x, z] = the top surface there; ["side", z, y, sign] = the left (-1) or
## right (+1) wall there; ["front", x, y] = the front face there. fires = the flame points (each flame picks one), vents = the smoke points.
const SPOTS := {
	"elephant": {   # Tortoise: the louvred power module at the rear. Fire out of its side louvres (seen from the ground, not on the 14 m roof); smoke from those and the three roof housings.
		"fires": [["side", 11.4, 6.7, -1.0], ["side", 11.4, 6.7, 1.0]],
		"vents": [["side", 11.4, 7.4, -1.0], ["side", 11.4, 7.4, 1.0], ["top", 0.0, 4.8], ["top", 0.0, 7.6], ["top", 0.0, 10.4]]},
	"siltback": {   # Beaver: a truck, engine in the nose. Fire at the front grille; smoke off the hood either side and by the exhaust stack behind the cab.
		"fires": [["front", 0.0, 1.25]],
		"vents": [["top", -0.9, -3.72], ["top", 0.9, -3.72], ["top", 0.0, -0.43]]},
}
## v7 (sub-switch vehsmoke_more_v68, table place_more): the Amalgam ground vehicles, picked by looking at gridded top / side pictures of each model (tests/v68vehsmoke/model_views.gd).
## Fire = where the drive or core is; vents = its louvres, intakes and leg roots. ["rear", x, y] = the rear face there. A key "row:option" bakes an option row from vehicle "row".
## Bake with VS_BAKE_ROWS=<MORE list> and merge with tools/bake_places.py --table place_more.
const MORE := ["ghost", "wraith", "aa_wraith", "chopper", "prowler", "revenant", "shadow", "spectre", "locust", "scarab", "gungoose_r5:front"]
const SPOTS_MORE := {
	"ghost": {   # Flea: the twin drive in the tail spike behind the seat. Fire on the tail hump; vapour from the two side intakes and the engine panel under the seat.
		"fires": [["top", 0.0, 1.5]],
		"vents": [["top", -0.75, 0.35], ["top", 0.75, 0.35], ["top", 0.0, 0.8]]},
	"wraith": {   # Bombardier: the dark power block across the stern with its two drive ports. Fire from the ports; vapour from the slatted louvres between the pods and off the rear hump beside the mortar.
		"fires": [["rear", -0.7, 1.7], ["rear", 0.7, 1.7]],
		"vents": [["side", 0.6, 1.2, -1.0], ["side", 0.6, 1.2, 1.0], ["top", -1.5, 3.3], ["top", 1.5, 3.3]]},
	"aa_wraith": {   # Blister Beetle: the Bombardier's hull.
		"fires": [["rear", -0.7, 1.7], ["rear", 0.7, 1.7]],
		"vents": [["side", 0.6, 1.2, -1.0], ["side", 0.6, 1.2, 1.0], ["top", -1.5, 3.3], ["top", 1.5, 3.3]]},
	"chopper": {   # Dung Beetle: the engine block between the wheel and the seat (the lit exhaust slits on its flanks). Fire on the block; vapour from the slits.
		"fires": [["top", 0.0, 0.7]],
		"vents": [["side", 0.6, 1.1, -1.0], ["side", 0.6, 1.1, 1.0], ["top", 0.0, 0.25]]},
	"prowler": {   # Fire Ant: the sled's stern deck behind the gun tub. Fire on the stern deck; vapour either side of it and at the tail.
		"fires": [["top", 0.0, 1.6]],
		"vents": [["top", -0.45, 1.0], ["top", 0.45, 1.0], ["top", 0.0, 2.9]]},
	"revenant": {   # Silverfish: the two drive ports under the mortar at the stern. Fire from the ports; vapour from the side intakes by the seats.
		"fires": [["rear", -0.55, 0.9], ["rear", 0.55, 0.9]],
		"vents": [["top", -1.1, -0.5], ["top", 1.1, -0.5], ["top", 0.0, 2.2]]},
	"shadow": {   # Millipede: the stern block with a drive port at each upper corner. Fire from the ports; vapour off the stern roof, the spine and the stern flanks.
		"fires": [["rear", -1.3, 3.0], ["rear", 1.3, 3.0]],
		"vents": [["top", -0.9, 5.0], ["top", 0.9, 5.0], ["top", 0.0, 2.5], ["side", 5.5, 2.0, -1.0], ["side", 5.5, 2.0, 1.0]]},
	"spectre": {   # Cockroach: the stern under the gun ring. Fire from the stern; vapour from the two side drive pods and the hood.
		"fires": [["rear", -0.7, 1.0], ["rear", 0.7, 1.0]],
		"vents": [["top", -1.6, 1.8], ["top", 1.6, 1.8], ["top", 0.0, -0.6]]},
	"locust": {   # Tarantula: the grey core housing under the carapace, where the four legs root. Fire out of both flanks of the core; vapour from the four leg roots.
		"fires": [["side", 0.0, 3.6, -1.0], ["side", 0.0, 3.6, 1.0]],
		"vents": [["side", -1.1, 3.7, -1.0], ["side", -1.1, 3.7, 1.0], ["side", 1.1, 3.7, -1.0], ["side", 1.1, 3.7, 1.0]]},
	"scarab": {   # Titan Beetle: the core block at the stern (ring hatch on the deck in front of it). Fire from the stern face (not the deck: the top gun stands there); vapour from the four leg roots and along the spine.
		"fires": [["rear", -4.0, 16.0], ["rear", 4.0, 16.0], ["rear", 0.0, 17.0]],
		"vents": [["side", -5.0, 19.0, -1.0], ["side", -5.0, 19.0, 1.0], ["side", 5.0, 17.0, -1.0], ["side", 5.0, 17.0, 1.0], ["top", 0.0, 17.0], ["top", 0.0, 2.0]]},
	"gungoose_r5:front": {   # Antelope, option for Costa: the fire on the front cowl like the Jackrabbit (the approved row keeps its fire in the middle).
		"fires": [["top", 0.0, -0.95]],
		"vents": [["top", -0.22, -0.95], ["top", 0.22, -0.7]]},
}
## Extra fields a baked row carries: the Amalgam look, and the Titan Beetle's own size factor (its half size is 33.7 m; the 2.2 clamp, and 3.4 after it, read as a match on a ship in the desert stills).
const EXTRA := {"ghost": {"look": "amalgam"}, "wraith": {"look": "amalgam"}, "aa_wraith": {"look": "amalgam"}, "chopper": {"look": "amalgam"}, "prowler": {"look": "amalgam"}, "revenant": {"look": "amalgam"},
	"shadow": {"look": "amalgam"}, "spectre": {"look": "amalgam"}, "locust": {"look": "amalgam"}, "scarab": {"look": "amalgam", "scale": 6.0}}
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

func _bake(v, bkey := "") -> Dictionary:
	var FF = load("res://fps/v58/foefire_v58.gd")
	var id := bkey if bkey != "" else String(v.row.get("id", ""))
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
	# hand spots (SPOTS): S entries = [kind, a, b, sign, best]
	var S: Array = []
	var sp: Dictionary = SPOTS.get(id, SPOTS_MORE.get(id, {}))
	for key in ["fires", "vents"]:
		for e in (sp.get(key, []) as Array):
			var kind := String(e[0])
			S.append([kind, float(e[1]), float(e[2]), float(e[3]) if (e as Array).size() > 3 else 0.0, (INF if kind == "front" else -INF), key])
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
			for e in S:
				var kind: String = e[0]
				var pa: Vector2
				var pb: Vector2
				var pd: Vector2
				var qp := Vector2(float(e[1]), float(e[2]))
				if kind == "top":
					pa = Vector2(a.x, a.z); pb = Vector2(b.x, b.z); pd = Vector2(d.x, d.z)
				elif kind == "side":
					pa = Vector2(a.z, a.y); pb = Vector2(b.z, b.y); pd = Vector2(d.z, d.y)
				else:
					pa = Vector2(a.x, a.y); pb = Vector2(b.x, b.y); pd = Vector2(d.x, d.y)
				if qp.x < minf(pa.x, minf(pb.x, pd.x)) or qp.x > maxf(pa.x, maxf(pb.x, pd.x)) or qp.y < minf(pa.y, minf(pb.y, pd.y)) or qp.y > maxf(pa.y, maxf(pb.y, pd.y)):
					continue
				var den2: float = (pb.y - pd.y) * (pa.x - pd.x) + (pd.x - pb.x) * (pa.y - pd.y)
				if absf(den2) < 1e-9:
					continue
				var u0: float = ((pb.y - pd.y) * (qp.x - pd.x) + (pd.x - pb.x) * (qp.y - pd.y)) / den2
				var u1: float = ((pd.y - pa.y) * (qp.x - pd.x) + (pa.x - pd.x) * (qp.y - pd.y)) / den2
				var u2: float = 1.0 - u0 - u1
				if u0 < 0.0 or u1 < 0.0 or u2 < 0.0:
					continue
				if kind == "top":
					e[4] = maxf(float(e[4]), u0 * a.y + u1 * b.y + u2 * d.y)
				elif kind == "side":
					var xv: float = (u0 * a.x + u1 * b.x + u2 * d.x) * float(e[3])
					e[4] = maxf(float(e[4]), xv)
				elif kind == "rear":
					e[4] = maxf(float(e[4]), u0 * a.z + u1 * b.z + u2 * d.z)
				else:
					e[4] = minf(float(e[4]), u0 * a.z + u1 * b.z + u2 * d.z)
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
	if not S.is_empty():
		var out := {"fires": [], "vents": []}
		for e in S:
			var kind: String = e[0]
			var p := Vector3.ZERO
			var hit: bool = absf(float(e[4])) < 1e8
			if kind == "top":
				p = Vector3(float(e[1]), (float(e[4]) if hit else c.y) + 0.05, float(e[2]))
			elif kind == "side":
				p = Vector3(float(e[3]) * ((float(e[4]) if hit else W * 0.5) + 0.15), float(e[2]), float(e[1]))
			elif kind == "rear":
				p = Vector3(float(e[1]), float(e[2]), (float(e[4]) if hit else box.end.z) + 0.15)
			else:
				p = Vector3(float(e[1]), float(e[2]), (float(e[4]) if hit else box.position.z) - 0.15)
			if not hit:
				print("BAKE %s spot %s missed the model" % [id, str(e)])
			(out[String(e[5])] as Array).append({"back": _r3((p.z - c.z) / half), "up": _r3((p.y - c.y) / half), "side": _r3((p.x - c.x) / half)})
		print("BAKE %s half %.2f box %s tris %d hand spots: %d fires, %d vents" % [id, half, str(box.size), tris, (out.fires as Array).size(), (out.vents as Array).size()])
		for xk in (EXTRA.get(id, {}) as Dictionary):
			out[xk] = EXTRA[id][xk]
		return out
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
	if OS.get_environment("VS_BAKE_ROWS") == "more":
		want = MORE
	var seen := {}
	for key in want:
		var vid := String(key).split(":")[0]
		for v in demo.veh58:
			if String(v.row.get("id", "")) == vid and not seen.has(key):
				seen[key] = true
				print("PLACE " + JSON.stringify({key: _bake(v, String(key))}))
	for id in want:
		if not seen.has(id):
			print("BAKE MISSING %s (not on this map)" % id)
	print("BAKE done %d" % seen.size())
	quit(0)
