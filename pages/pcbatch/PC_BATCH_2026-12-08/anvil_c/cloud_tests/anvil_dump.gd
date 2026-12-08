extends SceneTree
## EDGECAPS_V68 Anvil: build the Anvil collision (anvil_world.gd) and dump it (edge_dump.gd). Fiction (a video game).
##   godot --headless --path . --script res://tests/v68/edgecaps/anvil_dump.gd -- out=<json> [merged=1] [caps=<key in data/v68/edgecaps, needs REACH_EDGECAPS_V68=on>]
const AW = preload("res://tests/v68/edgecaps/anvil_world.gd")
func _initialize() -> void:
	_run.call_deferred()
func _run() -> void:
	var a := {}
	for s in OS.get_cmdline_user_args():
		var kv := String(s).split("=", true, 1)
		a[kv[0]] = kv[1] if kv.size() > 1 else "1"
	var L = JSON.parse_string(FileAccess.get_file_as_string("res://data/v66/desert/anvil_layout.json"))
	var C = JSON.parse_string(FileAccess.get_file_as_string("res://data/v66/desert/anvil_collision_art.json"))
	var w = AW.new()
	var st: Dictionary = w.build(root, L, C, a.get("merged", "0") == "1", String(a.get("caps", "")))
	for i in 3: await physics_frame
	var out := []
	for b in root.find_children("*", "StaticBody3D", true, false):
		var sb := b as StaticBody3D
		for cs in sb.get_children():
			if not cs is CollisionShape3D: continue
			var sh: Shape3D = (cs as CollisionShape3D).shape
			var rec := {"body_rid": sb.get_rid().get_id(), "node": "%s/%s#%s" % [str(root.get_path_to(sb)).trim_prefix("AnvilLayoutV66/"), String(cs.get_meta("piece", cs.name)), String(cs.get_meta("row", ""))],
				"layer": sb.collision_layer, "body_xf": _xf(sb.global_transform), "shape_xf": _xf((cs as CollisionShape3D).transform)}
			if sh is BoxShape3D:
				rec.type = "box"; var hh: Vector3 = (sh as BoxShape3D).size * 0.5; rec.half = [hh.x, hh.y, hh.z]
			elif sh is ConvexPolygonShape3D:
				rec.type = "convex"; rec.points = _pts((sh as ConvexPolygonShape3D).points)
			elif sh is ConcavePolygonShape3D:
				rec.type = "concave"; rec.faces = _pts((sh as ConcavePolygonShape3D).get_faces()); rec.backface = (sh as ConcavePolygonShape3D).backface_collision
			elif sh is CylinderShape3D:
				rec.type = "cylinder"; rec.radius = (sh as CylinderShape3D).radius; rec.height = (sh as CylinderShape3D).height
			else: continue
			out.append(rec)
	var f := FileAccess.open(String(a.out), FileAccess.WRITE)
	f.store_string(JSON.stringify({"tag": "anvil" + ("_merged" if st.merged else ""), "engine": Engine.get_version_info().string, "shapes": out}))
	f.close()
	print("ANVIL DUMP ", st, " dumped ", out.size())
	quit(0)

static func _xf(t: Transform3D) -> Array:
	return [t.basis.x.x, t.basis.x.y, t.basis.x.z, t.basis.y.x, t.basis.y.y, t.basis.y.z, t.basis.z.x, t.basis.z.y, t.basis.z.z, t.origin.x, t.origin.y, t.origin.z]
static func _pts(p: PackedVector3Array) -> Array:
	var o := []
	for v in p: o.append_array([v.x, v.y, v.z])
	return o
