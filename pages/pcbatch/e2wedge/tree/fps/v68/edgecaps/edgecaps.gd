## EDGECAPS_V68 (switch edgecaps_v68: data/v68/edgecaps/edgecaps.json "flags"; env REACH_EDGECAPS_V68=on|off wins; default OFF). Fiction: a video game.
## Claude1 review 6232998546 (8 Dec): spots where the player's capsule stops dead on a sharp edge get caps "made by the loader (models untouched),
## behind one switch edgecaps_v68". Nothing drawn changes and no model or data file is edited: this adds extra collision shapes to bodies that exist.
## apply(root, key) reads data/v68/edgecaps/<key>.json (built offline by tools/capgen.py from a collider dump) and adds each cap as a CollisionShape3D
## child of the body root.get_node(cap.node):
##   patch    ConcavePolygonShape3D (both faces collide) from "faces", in the body's own frame: a lifted, smoothed copy of a walk surface
##   convex   ConvexPolygonShape3D from "points", in the body's own frame
##   cylinder CylinderShape3D "r" "h" placed by "xf" (12 floats: basis x, y, z columns, then origin) in the body's own frame (a rounded edge cap)
## A cap file lists the data files it was built against ("stamp": {res path: sha256}). If any of them differs, that file's caps are NOT added
## (one warning), so a changed ramp never carries stale caps. Off = nothing added.
## Anvil (8 Dec): apply(root, key, places) also takes caps that name a "piece" (a GLB file name) instead of a "node": such a cap is given in the
## piece's own frame and is added once for every place of that piece. places = {glb: [Transform3D in root's frame, or the Node3D the piece's
## body rides under]}. A cap may carry "layer" (default: its body's layer, or 1): a loader-made StaticBody3D "EdgeCapV68_L<layer>" holds it,
## under root (Transform3D places) or under the named node / place node. Layer 512 = walk-only, as r7's step ramps (bodies stand on it, shots pass).
## ANVIL_c (8 Dec): a piece cap may carry "only": [place indices] (the order of places[piece], as the layout builds them): it goes on those places
## only (the firing-step corner walk-ups exist only where the step meets a walkway). An index past the end is skipped with a warning and the key
## is listed in `refused` (so a probe's CAPS check fails).
## E2 (8 Dec): walk_fix(key, col) changes a walk-in craft's walk-floor list as fps/v66/craftw1/aboard.gd setup() reads it (one hook line there),
## from data/v68/edgecaps/<key>.json (key = "<actor id>_v68"): "walk_replace" swaps a piece found by its box (1 mm) for the listed convex pieces
## (the cockpit door cap plates of the Trebuchet E2, whose single convex wrap filled the door's top corners), "walk_add" adds walk-only pieces
## when every box in its "needs" is found once (a fill beside the cockpit stairs). A box found 0 or 2+ times = that entry is refused (one warning,
## key listed in `refused`): a rebuilt collision file never takes stale pieces. Returns a COPY (the loader's cached file is not changed). Off = col.
## walk_caps(walk_body, key, col) (a 2nd hook line, after aboard.gd adds the walk body): "walk_caps" entries (same "needs" rule) add true
## CylinderShape3D caps ("cylinder" r h xf, the craft's frame) to the walk body (walk-only layer 512) on the sharp edges that stop a body dead: the
## stair wedge's top side edges, the console's corners, the cockpit door jambs. (A 12-sided convex post on a door jamb still locked a body, 8 of 8,
## as the Mammoth's rail ends did; a true cylinder does not.) Off = nothing added.
## Elephant (8 Dec): vehicle_caps(v) (one hook line in fps/v58/vehicle_v58.gd _build_colliders, after toewedge_v66's) adds the caps that
## data/v68/edgecaps/vehicles_v68.json lists under a key the vehicle's actor_id contains ("elephant"), in the model's glTF frame, placed by
## v.astra.transform as toewedge_v66 places its wedge: one walk-only StaticBody3D "EdgeCapV68Walk" (layer 512, mask 0) under the vehicle,
## which is excepted from it (a hover RigidBody: its own mask has 512). Each entry's "needs" boxes (glTF frame) must each match exactly one of
## the vehicle's own convex collider shapes (5 mm), else the entry is refused (one warning, listed in `refused`): a rebuilt collision model
## never takes stale caps. 31 shapes: the skirts beside the tracks (bodies on the sand locked at each track unit's +z end), fills in the 0.47 m
## gaps between track units, the bay strut's foot, true cylinders (strut edge, -x hull wall edge, the hull side pieces' low rear inner edges), a
## block at each open track end (the recess under the upper cover's overhang), a head-height bridge in each middle recess, and a panel 2.5 cm
## proud of each lowered ramp plate's side. Off = nothing added.
## FULL ADDENDUM 1 (8 Dec, Claude1 15:28Z): an entry may carry "replace" {"box", "points"} (glTF frame): the vehicle's own convex collider piece found
## by that box (5 mm, exactly once, checked against the pieces as built, before any swap) gets a new ConvexPolygonShape3D of "points" (same node, same
## layer: it is the vehicle's collider). The Elephant's two aft jamb pieces reached 0.63 m below the drawn plate underside behind the rear track ends
## (a standing body was pushed head-first under them): they are swapped for copies clipped at y 2.30, the drawn underside. Their low-edge cylinders
## (SideEdge4/3) are gone with the edge; the drawn rear pillars, their back plates and the posts (no collider in the model) get walk-only convex
## copies, the pillars rounded by true cylinders on their bevelled upright edges, and the hull walls' outer rear upright edges (reachable now under
## the plate) get true cylinders: 47 shapes + 2 pieces swapped. Off = nothing swapped.
extends RefCounted

const FLAGS := "res://data/v68/edgecaps/edgecaps.json"
const DIR := "res://data/v68/edgecaps/"
const VEH := "res://data/v68/edgecaps/vehicles_v68.json"
## E2WEDGE (9 Dec, Claude1, PC row e2s1 run 3): add-on walk files, each behind its own switch (edgecaps.json "flags"; env REACH_<SWITCH>=on|off wins;
## default OFF). An add-on acts only with edgecaps_v68 on too. walk_fix / walk_caps apply "<key>.json" first, then each add-on whose switch is on,
## "<actor>_<switch>.json" (same walk_replace / walk_add / walk_caps rules). Off = exactly the walk floor without the add-on.
const ADDONS := {"vulture_v68": ["e2wedge_v68"]}

static var _sw: Dictionary = {}
static var _loaded := false
static var added := 0            ## sensor: caps added this run
static var refused: Array = []   ## sensor: cap files refused (stamp mismatch / missing body)


static func flag(name: String) -> bool:
	var env := OS.get_environment("REACH_" + name.to_upper())
	if env == "on":
		return true
	if env == "off":
		return false
	if not _loaded:
		_loaded = true
		var d = JSON.parse_string(FileAccess.get_file_as_string(FLAGS)) if FileAccess.file_exists(FLAGS) else null
		if d is Dictionary and d.get("flags") is Dictionary:
			_sw = d["flags"]
	return bool(_sw.get(name, false))


static func on() -> bool:
	return flag("edgecaps_v68")


static func _pts(a: Array) -> PackedVector3Array:
	var o := PackedVector3Array()
	o.resize(a.size() / 3)
	for i in o.size():
		o[i] = Vector3(float(a[i * 3]), float(a[i * 3 + 1]), float(a[i * 3 + 2]))
	return o


## the caps of data/v68/edgecaps/<key>.json on the bodies under root; returns how many were added
static func apply(root: Node, key: String, places: Dictionary = {}) -> int:
	if not on() or root == null:
		return 0
	var path := DIR + key + ".json"
	var d = JSON.parse_string(FileAccess.get_file_as_string(path)) if FileAccess.file_exists(path) else null
	if not (d is Dictionary):
		push_warning("EDGECAPS_V68 %s: no cap file %s" % [key, path])
		refused.append(key)
		return 0
	var stamp: Dictionary = d.get("stamp", {})
	for f in stamp:
		var have := FileAccess.get_sha256(String(f)) if FileAccess.file_exists(String(f)) else ""
		if have != String(stamp[f]):
			push_warning("EDGECAPS_V68 %s: %s changed since the caps were built (sha %s, caps built on %s): no caps added" % [key, f, have.left(12), String(stamp[f]).left(12)])
			refused.append(key)
			return 0
	var n := 0
	var i := 0
	for c in d.get("caps", []):
		i += 1
		if c.has("piece"):
			var at: Array = places.get(String(c["piece"]), [])
			if c.has("only"):   # ANVIL_c: only these places of the piece (indices in build order; the stamp holds the layout json they come from)
				var sel := []
				for k in c["only"]:
					if int(k) >= 0 and int(k) < at.size():
						sel.append(at[int(k)])
					else:
						push_warning("EDGECAPS_V68 %s: cap %d wants place %d of %s, which has %d" % [key, i, int(k), String(c["piece"]), at.size()])
						refused.append(key)
				at = sel
			n += _piece_cap(root, key, c, i, at)
			continue
		var body := root.get_node_or_null(NodePath(String(c.get("node", ""))))
		if not (body is CollisionObject3D):
			push_warning("EDGECAPS_V68 %s: no body %s under %s" % [key, String(c.get("node", "")), root.name])
			refused.append(key)
			continue
		var sh: Shape3D = null
		var xf := Transform3D.IDENTITY
		match String(c.get("kind", "")):
			"patch":
				var cc := ConcavePolygonShape3D.new()
				cc.backface_collision = true
				cc.set_faces(_pts(c["faces"]))
				sh = cc
			"convex":
				var cv := ConvexPolygonShape3D.new()
				cv.points = _pts(c["points"])
				sh = cv
			"cylinder":
				var cy := CylinderShape3D.new()
				cy.radius = float(c["r"])
				cy.height = float(c["h"])
				sh = cy
				var a: Array = c["xf"]
				xf = Transform3D(Basis(Vector3(a[0], a[1], a[2]), Vector3(a[3], a[4], a[5]), Vector3(a[6], a[7], a[8])), Vector3(a[9], a[10], a[11]))
		if sh == null:
			continue
		var cs := CollisionShape3D.new()
		cs.name = "EdgeCapV68_%d" % i
		cs.shape = sh
		cs.transform = xf
		if c.has("layer"):
			_holder(body, int(c["layer"])).add_child(cs)
		else:
			body.add_child(cs)
		n += 1
	added += n
	print("EDGECAPS_V68 %s: %d caps added (%s)" % [key, n, path])
	return n


## the cap's shape and its transform in its own frame (patch / convex / cylinder, as above)
static func _shape(c: Dictionary) -> Array:
	match String(c.get("kind", "")):
		"patch":
			var cc := ConcavePolygonShape3D.new()
			cc.backface_collision = true
			cc.set_faces(_pts(c["faces"]))
			return [cc, Transform3D.IDENTITY]
		"convex":
			var cv := ConvexPolygonShape3D.new()
			cv.points = _pts(c["points"])
			return [cv, Transform3D.IDENTITY]
		"cylinder":
			var cy := CylinderShape3D.new()
			cy.radius = float(c["r"])
			cy.height = float(c["h"])
			var a: Array = c["xf"]
			return [cy, Transform3D(Basis(Vector3(a[0], a[1], a[2]), Vector3(a[3], a[4], a[5]), Vector3(a[6], a[7], a[8])), Vector3(a[9], a[10], a[11]))]
	return []


## a loader-made static body on `layer` under parent (one per parent and layer), in the parent's frame
static func _holder(parent: Node, layer: int) -> StaticBody3D:
	var nm := "EdgeCapV68_L%d" % layer
	var h := parent.get_node_or_null(nm) as StaticBody3D
	if h == null:
		h = StaticBody3D.new()
		h.name = nm
		h.collision_layer = layer
		h.collision_mask = 0
		parent.add_child(h)
	return h


## one piece cap at every place of its piece: a Transform3D place = on root's holder at that transform; a Node3D place = on that node's holder
static func _piece_cap(root: Node, key: String, c: Dictionary, i: int, at: Array) -> int:
	var sl := _shape(c)
	if sl.is_empty():
		return 0
	if at.is_empty():
		push_warning("EDGECAPS_V68 %s: no place for piece %s" % [key, String(c["piece"])])
		return 0
	var n := 0
	for p in at:
		var cs := CollisionShape3D.new()
		cs.name = "EdgeCapV68_%d_%d" % [i, n]
		cs.shape = sl[0]
		if p is Node3D:
			cs.transform = sl[1]
			_holder(p, int(c.get("layer", 1))).add_child(cs)
		else:
			cs.transform = (p as Transform3D) * (sl[1] as Transform3D)
			_holder(root, int(c.get("layer", 1))).add_child(cs)
		n += 1
	return n


static var walk_changed := 0     ## sensor: walk pieces replaced + added this run

static func _box_of(pts: Array) -> AABB:
	var bb := AABB()
	for i in pts.size():
		var q := Vector3(float(pts[i][0]), float(pts[i][1]), float(pts[i][2]))
		bb = AABB(q, Vector3.ZERO) if i == 0 else bb.expand(q)
	return bb

static func _box_is(pts: Array, box: Array) -> bool:
	var bb := _box_of(pts)
	var lo := Vector3(float(box[0][0]), float(box[0][1]), float(box[0][2]))
	var hi := Vector3(float(box[1][0]), float(box[1][1]), float(box[1][2]))
	return bb.position.distance_to(lo) < 0.001 and bb.end.distance_to(hi) < 0.001

static func _find(walk: Array, box: Array) -> int:   # the one walk piece with this box, else -1
	var hit := -1
	for i in walk.size():
		if _box_is(walk[i], box):
			if hit >= 0: return -1
			hit = i
	return hit

static func _addon_keys(key: String) -> Array:
	var out := []
	for sw in ADDONS.get(key, []):
		if flag(String(sw)):
			out.append(key.trim_suffix("_v68") + "_" + String(sw))
	return out


static func walk_fix(key: String, col: Dictionary) -> Dictionary:
	var out := _walk_fix_one(key, col)
	if on():
		for k in _addon_keys(key):
			out = _walk_fix_one(k, out)
	return out


static func _walk_fix_one(key: String, col: Dictionary) -> Dictionary:
	if not on() or not FileAccess.file_exists(DIR + key + ".json"):
		return col
	var d = JSON.parse_string(FileAccess.get_file_as_string(DIR + key + ".json"))
	if not (d is Dictionary):
		push_warning("EDGECAPS_V68: %s.json unreadable; walk floor unchanged" % key)
		refused.append(key)
		return col
	var walk: Array = (col.get("walk", []) as Array).duplicate()
	var names: Array = (col.get("walk_names", []) as Array).duplicate()
	var drop := []
	var extra := []
	var extra_n := []
	for r in d.get("walk_replace", []):
		var i := _find(walk, r["box"])
		if i < 0:
			push_warning("EDGECAPS_V68: %s: walk piece %s not found once by its box; not replaced" % [key, r["name"]])
			refused.append(key + ":" + String(r["name"]))
			continue
		drop.append(i)
		for k in (r["pieces"] as Array).size():
			extra.append(r["pieces"][k])
			extra_n.append("%s_edgecap%d" % [r["name"], k])
	for r in d.get("walk_add", []):
		var ok := true
		for bx in r.get("needs", []):
			if _find(walk, bx) < 0: ok = false
		if not ok:
			push_warning("EDGECAPS_V68: %s: %s's anchor pieces not found once; not added" % [key, r["name"]])
			refused.append(key + ":" + String(r["name"]))
			continue
		for k in (r["pieces"] as Array).size():
			extra.append(r["pieces"][k])
			extra_n.append("%s_%d" % [r["name"], k])
	if drop.is_empty() and extra.is_empty():
		return col
	drop.sort()
	drop.reverse()
	for i in drop:
		walk.remove_at(i)
		if i < names.size(): names.remove_at(i)
	var has_names := names.size() == walk.size()
	walk.append_array(extra)
	if has_names: names.append_array(extra_n)
	var out := col.duplicate()
	out["walk"] = walk
	if has_names: out["walk_names"] = names
	walk_changed += drop.size() + extra.size()
	return out


static func walk_caps(body: Node, key: String, col: Dictionary) -> int:
	var n := _walk_caps_one(body, key, col)
	if on():
		for k in _addon_keys(key):
			n += _walk_caps_one(body, k, col)
	return n


static func _walk_caps_one(body: Node, key: String, col: Dictionary) -> int:
	if not on() or body == null or not FileAccess.file_exists(DIR + key + ".json"):
		return 0
	var d = JSON.parse_string(FileAccess.get_file_as_string(DIR + key + ".json"))
	if not (d is Dictionary):
		push_warning("EDGECAPS_V68: %s.json unreadable; no walk caps" % key)
		refused.append(key)
		return 0
	var walk: Array = col.get("walk", [])
	var n := 0
	for r in d.get("walk_caps", []):
		var ok := true
		for bx in r.get("needs", []):
			if _find(walk, bx) < 0: ok = false
		if not ok:
			push_warning("EDGECAPS_V68: %s: %s's anchor pieces not found once; no caps added" % [key, r["name"]])
			refused.append(key + ":" + String(r["name"]))
			continue
		var caps: Array = r.get("caps", [])
		for k in caps.size():
			var sl := _shape(caps[k])
			if sl.is_empty():
				continue
			var cs := CollisionShape3D.new()
			cs.name = "EdgeCapV68_%s_%d" % [String(r["name"]), k]
			cs.shape = sl[0]
			cs.transform = sl[1]
			body.add_child(cs)
			n += 1
	walk_changed += n
	added += n
	return n


static var vehicle_added := 0    ## sensor: vehicle caps added this run
static var vehicle_replaced := 0 ## sensor: vehicle collider pieces swapped this run (ADD1 "replace")


## vehicle_v58._build_colliders: this vehicle's walk caps (vehicles_v68.json) as one walk-only body. Returns how many shapes were added.
static func vehicle_caps(v: Node) -> int:
	if not on() or v == null or not FileAccess.file_exists(VEH):
		return 0
	var d = JSON.parse_string(FileAccess.get_file_as_string(VEH))
	if not (d is Dictionary) or not (d.get("vehicles") is Dictionary):
		push_warning("EDGECAPS_V68: vehicles_v68.json unreadable; no vehicle caps")
		refused.append("vehicles_v68")
		return 0
	var id := String(v.get("actor_id"))
	var key := ""
	for k in (d["vehicles"] as Dictionary):
		if id.contains(String(k)):
			key = String(k)
	if key == "":
		return 0
	var mxf := Transform3D.IDENTITY
	var astra = v.get("astra")
	if astra is Node3D:
		mxf = (astra as Node3D).transform
	var boxes: Array[AABB] = []   # the vehicle's own convex collider pieces, vehicle frame
	var cols: Array[CollisionShape3D] = []   # ADD1: their nodes, as boxes lists them
	for c in v.get_children():
		if c is CollisionShape3D and (c as CollisionShape3D).shape is ConvexPolygonShape3D:
			var pts: PackedVector3Array = ((c as CollisionShape3D).shape as ConvexPolygonShape3D).points
			if pts.is_empty():
				continue
			var cx: Transform3D = (c as CollisionShape3D).transform
			var bb := AABB(cx * pts[0], Vector3.ZERO)
			for p in pts:
				bb = bb.expand(cx * p)
			boxes.append(bb)
			cols.append(c as CollisionShape3D)
	var body := StaticBody3D.new()
	body.name = "EdgeCapV68Walk"
	body.collision_layer = 512
	body.collision_mask = 0
	var n := 0
	for e in d["vehicles"][key]:
		var ok := true
		for bx in e.get("needs", []):
			var lo := Vector3(float(bx[0][0]), float(bx[0][1]), float(bx[0][2]))
			var want: AABB = mxf * AABB(lo, Vector3(float(bx[1][0]), float(bx[1][1]), float(bx[1][2])) - lo)
			var hits := 0
			for bb in boxes:
				if bb.position.distance_to(want.position) < 0.005 and bb.end.distance_to(want.end) < 0.005:
					hits += 1
			if hits != 1:
				ok = false
		if not ok:
			push_warning("EDGECAPS_V68: %s: %s's collider pieces not found once; not added" % [key, String(e.get("name", "?"))])
			refused.append(key + ":" + String(e.get("name", "?")))
			continue
		var rp = e.get("replace")   # ADD1: swap one of the vehicle's own collider pieces (found by its box) for these points
		if rp is Dictionary:
			var rlo := Vector3(float(rp["box"][0][0]), float(rp["box"][0][1]), float(rp["box"][0][2]))
			var rw: AABB = mxf * AABB(rlo, Vector3(float(rp["box"][1][0]), float(rp["box"][1][1]), float(rp["box"][1][2])) - rlo)
			var ri := -1
			for bi in boxes.size():
				if boxes[bi].position.distance_to(rw.position) < 0.005 and boxes[bi].end.distance_to(rw.end) < 0.005:
					ri = bi if ri == -1 else -2
			if ri < 0:
				push_warning("EDGECAPS_V68: %s: %s's piece to swap not found once; not swapped" % [key, String(e.get("name", "?"))])
				refused.append(key + ":" + String(e.get("name", "?")))
				continue
			var rinv := cols[ri].transform.affine_inverse()
			var rq := PackedVector3Array()
			for p in _pts(rp["points"]):
				rq.append(rinv * (mxf * p))
			var rcv := ConvexPolygonShape3D.new()
			rcv.points = rq
			cols[ri].shape = rcv
			vehicle_replaced += 1
		var caps: Array = e.get("caps", [])
		for k in caps.size():
			var sl := _shape(caps[k])
			if sl.is_empty():
				continue
			var cs := CollisionShape3D.new()
			cs.name = "EdgeCapV68_%s_%d" % [String(e.get("name", "cap")), k]
			cs.shape = sl[0]
			cs.transform = mxf * (sl[1] as Transform3D)
			body.add_child(cs)
			n += 1
	if n == 0:
		body.free()
		return 0
	v.add_child(body)
	if v is PhysicsBody3D:
		(v as PhysicsBody3D).add_collision_exception_with(body)
	vehicle_added += n
	added += n
	return n
