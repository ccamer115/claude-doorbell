extends RefCounted
## EDGECAPS_V68 Anvil: Firebase Anvil's collision rebuilt in a test world exactly as fps/v66/desert/anvil_layout.gd builds it (J-34R art boxes,
## data/v66/desert/anvil_collision_art.json + anvil_layout.json), on flat ground at y 0 (the game puts each piece on Terrain.height_at; the
## Anvil's ground is the layout's ground_y_m, so flat ground is the guess). Arms: merged=false = one shape per art box (buildings on their own
## body, the wall kit on one body per ring), merged=true = anvilcollmerge_v67 (wall kit boxes as 12 faces each into 40 m concave chunks).
## Built as the game builds it: root -> AnvilLayoutV66 (Node3D) -> B_<id> (Node3D at the building's place) -> AnvilBody (StaticBody3D), and the
## wall kit on AnvilRing_<ring> bodies (or AnvilWallChunk_* when merged). caps=<key>: the REAL loader fps/v68/edgecaps/edgecaps.gd
## apply(layout, key, places) with places as anvil_layout.gd passes them (buildings: their B_ node; kit: each piece's transform).
## Fiction (a video game).
const CHUNK := 40.0
var shapes_n := 0
var caps_n := 0
var bodies := {}
var wall_faces := {}
var root: Node
var coll: Dictionary
var merged := false

static func yaw(deg: float) -> Basis:
	return Basis(Vector3.UP, deg_to_rad(deg))

var places := {}
var layout_node: Node3D

func build(r: Node, layout: Dictionary, collision: Dictionary, merged_arm := false, cap_key := "", ground := true) -> Dictionary:
	coll = collision
	merged = merged_arm
	if ground:
		var g := StaticBody3D.new()
		g.name = "Ground"
		g.collision_layer = 1
		var cs := CollisionShape3D.new()
		var bx := BoxShape3D.new()
		bx.size = Vector3(800, 2, 800)
		cs.shape = bx
		cs.position.y = -1.0
		g.add_child(cs)
		r.add_child(g)
	layout_node = Node3D.new()
	layout_node.name = "AnvilLayoutV66"
	r.add_child(layout_node)
	root = layout_node
	for b in layout["buildings"]:
		var p: Dictionary = b["pos"]
		var inst := Node3D.new()
		inst.name = "B_" + String(b["id"])
		root.add_child(inst)
		inst.transform = Transform3D(yaw(float(b["godot_rotation_y_deg"])), Vector3(float(p["x"]), 0.0, float(p["z"])))
		var bb := StaticBody3D.new()
		bb.name = "AnvilBody"
		bb.collision_layer = 1
		inst.add_child(bb)
		_add(bb, String(b["source_glb"]).get_file(), Transform3D.IDENTITY)
		var g := String(b["source_glb"]).get_file()
		if not places.has(g): places[g] = []
		places[g].append(inst)
	for w in layout["walls"]:
		var p: Dictionary = w["pos"]
		var bas := yaw(float(w["godot_rotation_y_deg"]))
		var hs := float(w.get("height_scale", 1.0))
		if hs != 1.0:
			bas = bas * Basis.from_scale(Vector3(1, hs, 1))
		var xf := Transform3D(bas, Vector3(float(p["x"]), 0.0, float(p["z"])))
		var key := String(w["glb"]).get_file()
		if not places.has(key): places[key] = []
		places[key].append(xf)
		if merged:
			_faces(key, xf)
		else:
			_add(_ring(String(w["ring"])), key, xf)
	if merged:
		for cell in wall_faces:
			var sh := ConcavePolygonShape3D.new()
			sh.backface_collision = true
			sh.set_faces(wall_faces[cell])
			var b := StaticBody3D.new()
			b.name = "AnvilWallChunk_%d_%d" % [cell.x, cell.y]
			b.collision_layer = 1
			root.add_child(b)
			var cs := CollisionShape3D.new()
			cs.shape = sh
			b.add_child(cs)
	if cap_key != "":
		caps_n = load("res://fps/v68/edgecaps/edgecaps.gd").apply(root, cap_key, places)
	return {"shapes": shapes_n, "caps": caps_n, "merged": merged, "chunks": wall_faces.size()}

func _ring(ring: String) -> StaticBody3D:
	if not bodies.has(ring):
		var rb := StaticBody3D.new()
		rb.name = "AnvilRing_" + ring
		rb.collision_layer = 1
		root.add_child(rb)
		bodies[ring] = rb
	return bodies[ring]

static func row_shape(r: Dictionary) -> Array:
	if r.has("p"):
		var pts := PackedVector3Array()
		var p: Array = r["p"]
		for k in range(0, p.size(), 3):
			pts.append(Vector3(float(p[k]), float(p[k + 1]), float(p[k + 2])))
		var cv := ConvexPolygonShape3D.new()
		cv.points = pts
		return [cv, Transform3D.IDENTITY]
	if String(r.get("kind", "")) == "cyl":
		var cy := CylinderShape3D.new()
		cy.radius = float(r["r"])
		cy.height = float(r["h"])
		var ax := Vector3(float(r["a"][0]), float(r["a"][1]), float(r["a"][2])).normalized()
		var bx := ax.cross(Vector3.FORWARD if absf(ax.z) < 0.9 else Vector3.RIGHT).normalized()
		var bz := bx.cross(ax).normalized()
		return [cy, Transform3D(Basis(bx, ax, bz), Vector3(float(r["c"][0]), float(r["c"][1]), float(r["c"][2])))]
	var x: Array = r["x"]
	var c: Array = r["c"]
	var bxs := BoxShape3D.new()
	bxs.size = Vector3(float(r["s"][0]), float(r["s"][1]), float(r["s"][2]))
	return [bxs, Transform3D(Basis(Vector3(float(x[0]), float(x[1]), float(x[2])), Vector3(float(x[3]), float(x[4]), float(x[5])), Vector3(float(x[6]), float(x[7]), float(x[8]))),
			Vector3(float(c[0]), float(c[1]), float(c[2])))]

func _add(body: StaticBody3D, glb: String, xf: Transform3D) -> void:
	for r in coll.get("pieces", {}).get(glb, []):
		var sl := row_shape(r)
		var cs := CollisionShape3D.new()
		cs.shape = sl[0]
		cs.transform = xf * (sl[1] as Transform3D)
		cs.set_meta("piece", glb)
		cs.set_meta("row", String(r.get("n", "")))
		body.add_child(cs)
		shapes_n += 1

func _faces(glb: String, xf: Transform3D) -> void:
	var cell := Vector2i(floori(xf.origin.x / CHUNK), floori(xf.origin.z / CHUNK))
	if not wall_faces.has(cell):
		wall_faces[cell] = PackedVector3Array()
	var f: PackedVector3Array = wall_faces[cell]
	for r in coll.get("pieces", {}).get(glb, []):
		if r.has("p"):
			_add_one(_ring("convex"), r, xf)
			continue
		var sl := row_shape(r)
		var t: Transform3D = xf * (sl[1] as Transform3D)
		var h: Vector3 = (sl[0] as BoxShape3D).size * 0.5
		var v: Array = []
		for i in 8:
			v.append(t * Vector3(h.x * (1 if i & 1 else -1), h.y * (1 if i & 2 else -1), h.z * (1 if i & 4 else -1)))
		for q in [[0, 1, 3, 2], [4, 6, 7, 5], [0, 4, 5, 1], [2, 3, 7, 6], [0, 2, 6, 4], [1, 5, 7, 3]]:
			for j in [0, 1, 2, 0, 2, 3]:
				f.push_back(v[q[j]])
		shapes_n += 1
	wall_faces[cell] = f

func _add_one(body: StaticBody3D, r: Dictionary, xf: Transform3D) -> void:
	var sl := row_shape(r)
	var cs := CollisionShape3D.new()
	cs.shape = sl[0]
	cs.transform = xf * (sl[1] as Transform3D)
	body.add_child(cs)
