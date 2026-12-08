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
extends RefCounted

const FLAGS := "res://data/v68/edgecaps/edgecaps.json"
const DIR := "res://data/v68/edgecaps/"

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
static func apply(root: Node, key: String) -> int:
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
		body.add_child(cs)
		n += 1
	added += n
	print("EDGECAPS_V68 %s: %d caps added (%s)" % [key, n, path])
	return n
