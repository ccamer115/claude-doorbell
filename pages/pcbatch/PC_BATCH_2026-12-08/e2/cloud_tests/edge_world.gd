extends RefCounted
## EDGECAPS_V68: a collider dump (edge_dump.gd) rebuilt as static bodies in a test world, and caps (capgen.py) added to them. Fiction (a video game).
static func _xf(a: Array) -> Transform3D:
	return Transform3D(Basis(Vector3(a[0], a[1], a[2]), Vector3(a[3], a[4], a[5]), Vector3(a[6], a[7], a[8])), Vector3(a[9], a[10], a[11]))

static func _pts(a: Array) -> PackedVector3Array:
	var o := PackedVector3Array()
	for i in range(0, a.size(), 3): o.append(Vector3(a[i], a[i + 1], a[i + 2]))
	return o

## the model's colliders as static bodies, as dumped (moving bodies frozen in their dumped pose)
static func build(root: Node, D: Dictionary, mask: int, bodies: Dictionary) -> int:
	var n := 0
	var di := -1   # the record's index in D.shapes (meta "s"), counted before the mask filter
	for rec in D.shapes:
		di += 1
		if (int(rec.layer) & mask) == 0: continue
		var key := str(rec.body_rid)
		if not bodies.has(key):
			var sb := StaticBody3D.new()
			var parts := String(rec.get("node", "")).split("/", false)
			sb.name = ("_".join(parts.slice(maxi(0, parts.size() - 2))) if parts.size() > 0 else "body").validate_node_name()
			sb.collision_layer = int(rec.layer)
			sb.collision_mask = 0
			root.add_child(sb)
			sb.global_transform = _xf(rec.body_xf)
			bodies[key] = sb
		var sh: Shape3D = null
		var lx := _xf(rec.shape_xf)
		match String(rec.type):
			"box":
				var b := BoxShape3D.new()
				b.size = Vector3(rec.half[0], rec.half[1], rec.half[2]) * 2.0
				sh = b
			"sphere":
				var s := SphereShape3D.new()
				s.radius = float(rec.radius)
				sh = s
			"capsule":
				var c := CapsuleShape3D.new()
				c.radius = float(rec.radius)
				c.height = float(rec.height)
				sh = c
			"cylinder":
				var cy := CylinderShape3D.new()
				cy.radius = float(rec.radius)
				cy.height = float(rec.height)
				sh = cy
			"convex":
				var cv := ConvexPolygonShape3D.new()
				cv.points = _pts(rec.points)
				sh = cv
			"concave":
				var cc := ConcavePolygonShape3D.new()
				cc.set_faces(_pts(rec.faces))
				cc.backface_collision = bool(rec.get("backface", false))
				sh = cc
			"heightmap":
				var rows: Array = rec.hm_rows
				var hm := HeightMapShape3D.new()
				hm.map_width = (rows[0] as Array).size()
				hm.map_depth = rows.size()
				var data := PackedFloat32Array()
				for r in rows:
					for v in r: data.append(float(v))
				hm.map_data = data
				sh = hm
				var off := Vector3(float(rec.hm_x0) + (hm.map_width - 1) * 0.5 - (float(rec.hm_width) - 1) * 0.5, 0.0,
					float(rec.hm_z0) + (hm.map_depth - 1) * 0.5 - (float(rec.hm_depth) - 1) * 0.5)
				lx = lx * Transform3D(Basis.IDENTITY, off)
		if sh == null: continue
		var cs := CollisionShape3D.new()
		cs.shape = sh
		cs.transform = lx
		cs.set_meta("s", di)
		(bodies[key] as Node).add_child(cs)
		n += 1
	return n

## caps (tools/capgen.py), added to the body that owns shape s: kind "patch" (trimesh faces, both sides) and "convex" (points) in the
## body's own frame, as the game loader adds them; else a cylinder along an edge in the world frame
static func caps(C: Dictionary, D: Dictionary, bodies: Dictionary) -> int:
	var n := 0
	for c in C.caps:
		var rec: Dictionary = D.shapes[int(c.s)]
		var sb: Node3D = bodies.get(str(rec.body_rid), null)
		if sb == null: continue
		var kind := String(c.get("kind", "cylinder"))
		if kind == "patch" or kind == "convex":
			var shp: Shape3D
			if kind == "patch":
				var cc := ConcavePolygonShape3D.new()
				cc.set_faces(_pts(c.faces))
				cc.backface_collision = true
				shp = cc
			else:
				var cv := ConvexPolygonShape3D.new()
				cv.points = _pts(c.points)
				shp = cv
			var pc := CollisionShape3D.new()
			pc.shape = shp
			pc.set_meta("cap", n)
			sb.add_child(pc)
			n += 1
			continue
		var cy := CylinderShape3D.new()
		cy.radius = float(c.r)
		cy.height = float(c.h)
		var cs := CollisionShape3D.new()
		cs.shape = cy
		var ax := Vector3(c.axis[0], c.axis[1], c.axis[2]).normalized()
		var bx := ax.cross(Vector3.FORWARD if absf(ax.z) < 0.9 else Vector3.RIGHT).normalized()
		var bz := bx.cross(ax).normalized()
		sb.add_child(cs)
		cs.transform = sb.global_transform.affine_inverse() * Transform3D(Basis(bx, ax, bz), Vector3(c.c[0], c.c[1], c.c[2]))
		n += 1
	return n

