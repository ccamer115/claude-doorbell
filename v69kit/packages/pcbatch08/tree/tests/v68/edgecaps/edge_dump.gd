extends RefCounted
## EDGECAPS_V68 (Claude1 02:00Z 8 Dec): write every solid collision shape within a box round a point to a json file, as the physics server
## holds it (node-made or server-made alike: the query asks the physics space itself). Areas are left out. Fiction (a video game).
## Use from any probe once the scene is built, e.g. in the #95 probe after the crash site is up:
##   const EdgeDump = preload("res://tests/v68/edgecaps/edge_dump.gd")
##   EdgeDump.dump(get_root().get_world_3d(), Vector3(x, y, z), Vector3(30, 15, 30), "user://edgecaps_95.json", "drawbridge_rear_bay")
## Shapes: box, sphere, capsule, cylinder, convex, concave (trimesh), heightmap (only the part inside the box is kept).
static func dump(world: World3D, centre: Vector3, half: Vector3, path: String, tag := "") -> int:
	var space := world.direct_space_state
	var q := PhysicsShapeQueryParameters3D.new()
	var bx := BoxShape3D.new()
	bx.size = half * 2.0
	q.shape = bx
	q.transform = Transform3D(Basis.IDENTITY, centre)
	q.collision_mask = 0xFFFFFFFF
	q.collide_with_areas = false
	q.collide_with_bodies = true
	var hits := space.intersect_shape(q, 100000)
	var seen := {}
	var out := []
	for h in hits:
		var rid: RID = h.rid
		var si := int(h.shape)
		var key := "%d:%d" % [rid.get_id(), si]
		if seen.has(key): continue
		seen[key] = true
		var srid := PhysicsServer3D.body_get_shape(rid, si)
		var bxf: Transform3D = PhysicsServer3D.body_get_state(rid, PhysicsServer3D.BODY_STATE_TRANSFORM)
		var lxf := PhysicsServer3D.body_get_shape_transform(rid, si)
		var t := PhysicsServer3D.shape_get_type(srid)
		var d = PhysicsServer3D.shape_get_data(srid)
		var obj = h.collider
		var rec := {"body_rid": rid.get_id(), "shape_i": si, "node": str((obj as Node).get_path()) if obj is Node else "",
			"node_class": (obj as Object).get_class() if obj != null else "server", "layer": PhysicsServer3D.body_get_collision_layer(rid),
			"mask": PhysicsServer3D.body_get_collision_mask(rid), "mode": PhysicsServer3D.body_get_mode(rid),
			"body_xf": _xf(bxf), "shape_xf": _xf(lxf)}
		var nm := ""
		match t:
			PhysicsServer3D.SHAPE_BOX:
				nm = "box"
				rec.half = _v(d)
			PhysicsServer3D.SHAPE_SPHERE:
				nm = "sphere"
				rec.radius = float(d)
			PhysicsServer3D.SHAPE_CAPSULE:
				nm = "capsule"
				rec.radius = float(d.radius)
				rec.height = float(d.height)
			PhysicsServer3D.SHAPE_CYLINDER:
				nm = "cylinder"
				rec.radius = float(d.radius)
				rec.height = float(d.height)
			PhysicsServer3D.SHAPE_CONVEX_POLYGON:
				nm = "convex"
				rec.points = _pts(d)
			PhysicsServer3D.SHAPE_CONCAVE_POLYGON:
				nm = "concave"
				rec.faces = _pts(d.faces)
				rec.backface = bool(d.get("backface_collision", false))
			PhysicsServer3D.SHAPE_HEIGHTMAP:
				nm = "heightmap"
				rec.merge(_hm(d, bxf * lxf, centre, half))
			_:
				nm = "type%d" % t
		rec.type = nm
		out.append(rec)
	var f := FileAccess.open(path, FileAccess.WRITE)
	if f == null: return -1
	f.store_string(JSON.stringify({"tag": tag, "centre": _v(centre), "half": _v(half), "engine": Engine.get_version_info().string,
		"utc": Time.get_datetime_string_from_system(true), "shapes": out}))
	f.close()
	print("EDGE DUMP %s: %d shapes -> %s" % [tag, out.size(), ProjectSettings.globalize_path(path)])
	return out.size()

static func _v(v: Vector3) -> Array:
	return [v.x, v.y, v.z]

static func _xf(x: Transform3D) -> Array:
	return [x.basis.x.x, x.basis.x.y, x.basis.x.z, x.basis.y.x, x.basis.y.y, x.basis.y.z, x.basis.z.x, x.basis.z.y, x.basis.z.z, x.origin.x, x.origin.y, x.origin.z]

static func _pts(a: PackedVector3Array) -> Array:
	var o := []
	for p in a: o.append_array([snappedf(p.x, 0.0001), snappedf(p.y, 0.0001), snappedf(p.z, 0.0001)])
	return o

## the heightmap's cells inside the box (world), as rows of heights with their spacing; the map is centred on its shape origin
static func _hm(d: Dictionary, xf: Transform3D, centre: Vector3, half: Vector3) -> Dictionary:
	var w := int(d.width)
	var dp := int(d.depth)
	var hs: PackedFloat32Array = d.heights
	var inv := xf.affine_inverse()
	var lo := inv * (centre - half)
	var hi := inv * (centre + half)
	var x0 := clampi(int(floor(minf(lo.x, hi.x) + (w - 1) * 0.5)), 0, w - 1)
	var x1 := clampi(int(ceil(maxf(lo.x, hi.x) + (w - 1) * 0.5)), 0, w - 1)
	var z0 := clampi(int(floor(minf(lo.z, hi.z) + (dp - 1) * 0.5)), 0, dp - 1)
	var z1 := clampi(int(ceil(maxf(lo.z, hi.z) + (dp - 1) * 0.5)), 0, dp - 1)
	var rows := []
	for z in range(z0, z1 + 1):
		var r := []
		for x in range(x0, x1 + 1): r.append(snappedf(hs[z * w + x], 0.0001))
		rows.append(r)
	return {"hm_width": w, "hm_depth": dp, "hm_x0": x0, "hm_z0": z0, "hm_rows": rows}
