extends RefCounted
## SHOTTRI_V68 = SHELLOPEN ADD2b (Claude2, 9 Dec 2026; Claude1 07:17Z + 07:38Z 9 Dec: split SHOT collision from MOVE collision). Fiction: a video game.
## Rounds meet the Trebuchet E2 at its DRAWN hull. A shot-only body is built from the drawn mesh (data/v68/shottri/vulture_e2_shot_v68.json: 18,489
## triangles per ramp pose, both faces; the landing gear pieces and the 4 fan rotors' discs as 32 convex hulls). It sits on VehFix's SHOT_LAYER
## (128) with mask 0: every shot query already ORs 128 in (VehFix.shot_mask()) and no body's mask carries it, so nothing walks, drives or lands on it.
## Rays meet it from outside and from inside (backface_collision on; a ray's hit_back_faces is on by default). The craft's own convex shell (layer 4)
## stays for walking, driving, cameras and the craft's flight; every shot query skips it: VehFix.shot_exclusions(ex) adds the craft to the query's
## exclude list (exclusions() below; one hook line per shot query, tools/hook_shottri_v68.py).
## The body is a physics-server body whose object is the CRAFT: hit.collider is the craft, so every damage path credits it as before. Its shapes start
## at index BASE (the indices below are disabled placeholders), one concave shape per original convex part (each drawn triangle went to the part round
## it, else the nearest), so airdmg zone_of / piece_local and craftw1's zone_of read the same part's zone and centre as today (hooks there: a shape
## index >= BASE is answered here). It follows the craft through a Node3D child (shottri_node.gd). Ramp: "ramp_up" while the ramp is up, "ramp_down"
## while it is down, swapped with shellopen's shell at the ramp clip's midpoint (shellopen.gd calls set_open()).
## Switch: shottri_v68 (data/v68/shottri/shottri_v68.json "on"; env REACH_SHOTTRI_V68=on|off). Needs shot_hulls_v58 on (else 128 is in no shot query:
## nothing is built). Off = nothing built and exclusions() hands back the list it was given (the shot queries exactly as before).
## Guard: the craft must be the Vulture with the E2 collision file's 31 parts (point count + bounds within 2 mm of the file the mesh was cut for).
## Lab reds only (REACH_SHOTTRI_CONTROL): noback (backface_collision off), noexclude (built, but shots are not told to skip the convex shell),
## zoneshift (each shape gets the next shape's zone).
const DATA := "res://data/v68/shottri/shottri_v68.json"
const MESH := "res://data/v68/shottri/vulture_e2_shot_v68.json"
const COL := "res://assets/v66/ffx02/trebuchet_e2/trebuchet_e2-collision.json"
const NODE := preload("res://fps/v68/shottri/shottri_node.gd")
const META := "shottri_v68"
const BASE := 1024
static var stats := {"built": 0, "refused": "", "shapes": 0, "hulls": 0, "tris_up": 0, "tris_down": 0, "opened": 0, "shut": 0}
static var active: Array[RID] = []   # the crafts whose shots go to their shot body (exclusions())
static var crafts: Array = []        # the same crafts (weakrefs), to drop a downed one (layer 0)
static var bodies: Array[RID] = []   # their shot bodies: a query that excludes the craft itself (its own guns) skips its shot body too
static var _frame := -1              # exclusions(): the physics tick of the last check for downed crafts
static var _ctl := ""


static func on() -> bool:
	if not load("res://fps/v58/vehfix_v58.gd").on():
		return false
	var e := OS.get_environment("REACH_SHOTTRI_V68").to_lower()
	if e == "on":
		return true
	if e == "off":
		return false
	var d = JSON.parse_string(FileAccess.get_file_as_string(DATA)) if FileAccess.file_exists(DATA) else null
	return d is Dictionary and bool(d.get("on", false))


static func control() -> String:
	return OS.get_environment("REACH_SHOTTRI_CONTROL").to_lower()


## aboard.gd setup() (through shellopen.gd ensure()): build the craft's shot body. Nothing with the switch off or for another craft.
static func ensure(craft) -> void:
	if craft != null and on():
		state(craft)


static func state(craft):
	if (craft as Object).has_meta(META):
		return craft.get_meta(META)
	var st = _build(craft)
	craft.set_meta(META, st)
	return st


## shellopen.gd, at the same moment as the convex shell's swap: the ramp's shut or lowered pose.
static func set_open(craft, open: bool) -> void:
	var st = craft.get_meta(META) if craft != null and is_instance_valid(craft) and (craft as Object).has_meta(META) else null
	if not (st is Dictionary) or bool(st.open) == open:
		return
	st.open = open
	for i in (st.pose as Array).size():
		var p := String(st.pose[i])
		if p != "both":
			PhysicsServer3D.body_set_shape_disabled(st.node.body, BASE + i, (p == "up") == open)
	stats[("opened" if open else "shut")] = int(stats[("opened" if open else "shut")]) + 1


## VehFix.shot_exclusions(ex): the exclude list a shot query passes, plus every craft whose shots go to its shot body (its convex shell), plus the shot
## body of a craft the query already skips (a gun on the craft itself, as today: it never hits its own craft). Off or none: ex itself.
## A downed craft (crash mgr: hidden, layer 0) or a freed one leaves the list at the first query of a physics tick.
static func exclusions(ex = []) -> Array:
	if active.is_empty():
		return ex
	var f := Engine.get_physics_frames()
	if f != _frame:
		_frame = f
		_ctl = control()
		for i in range(crafts.size() - 1, -1, -1):
			var c = crafts[i].get_ref()
			if c == null or int((c as CollisionObject3D).collision_layer) == 0 or not (c as Node3D).is_visible_in_tree():
				active.remove_at(i)
				crafts.remove_at(i)
				bodies.remove_at(i)
		if active.is_empty():
			return ex
	if _ctl == "noexclude":
		return ex
	var out: Array[RID] = []
	out.assign(ex)
	for r in ex:
		var i := active.find(r)
		if i >= 0:
			out.append(bodies[i])
	out.append_array(active)
	return out


static func forget(rid: RID) -> void:
	var i := active.find(rid)
	if i >= 0:
		active.remove_at(i)
		crafts.remove_at(i)
		bodies.remove_at(i)


## the hooks in airdmg.gd (zone_of, piece_local) and craftw1/loader.gd (zone_of): a shape index >= BASE is a triangle of the shot body
static func owns(c, shape_idx: int) -> bool:
	return shape_idx >= BASE and c != null and is_instance_valid(c) and (c as Object).has_meta(META) and c.get_meta(META) is Dictionary and shape_idx - BASE < (c.get_meta(META).zone as Array).size()


static func zone_of(c, shape_idx: int) -> String:
	return String(c.get_meta(META).zone[shape_idx - BASE]).to_lower() if owns(c, shape_idx) else ""


static func zone_name(c, shape_idx: int) -> String:   # craftw1 loader zone_of: the zone as the collision file spells it
	return String(c.get_meta(META).zone[shape_idx - BASE]) if owns(c, shape_idx) else ""


static func piece_local(c, shape_idx: int) -> Vector3:
	return c.get_meta(META).centre[shape_idx - BASE] if owns(c, shape_idx) else Vector3.INF


## lab / test only (the probe's TODAY measure): take the shot body out of the world and the craft out of the exclude list, or put both back.
static func set_live(craft, live: bool) -> void:
	var st = craft.get_meta(META) if (craft as Object).has_meta(META) else null
	if not (st is Dictionary):
		return
	st.node.live = live
	st.node.sync()
	var rid: RID = (craft as CollisionObject3D).get_rid()
	if live and not (rid in active):
		active.append(rid)
		crafts.append(weakref(craft))
		bodies.append(st.node.body)
	elif not live:
		forget(rid)


static func _refuse(why: String):
	stats.refused = why
	push_warning("SHOTTRI_V68: " + why + "; shots meet the convex shell as before")
	return null


static func _shells(craft) -> Array:
	return load("res://fps/v68/shellopen/shellopen.gd")._shells(craft)


static func _build(craft):
	if String(craft.get("actor_id")) != "vulture" or not (craft is CollisionObject3D):
		return null
	if not FileAccess.file_exists(MESH) or not FileAccess.file_exists(COL):
		return _refuse("no " + MESH + " or " + COL)
	var d = JSON.parse_string(FileAccess.get_file_as_string(MESH))
	var col = JSON.parse_string(FileAccess.get_file_as_string(COL))
	if not (d is Dictionary) or not (col is Dictionary):
		return _refuse("unreadable " + MESH + " or " + COL)
	var shells := _shells(craft)
	var parts: Array = col.get("parts", [])
	if parts.size() != 31 or shells.size() < 31:
		return _refuse("the craft has %d shell parts, the file %d (the mesh was cut for the E2's 31)" % [shells.size(), parts.size()])
	for i in 31:   # the same guard as shellopen.gd: point count and bounds within 2 mm
		var lo := Vector3(INF, INF, INF)
		var hi := -lo
		for q in parts[i]:
			var v := Vector3(float(q[0]), float(q[1]), float(q[2]))
			lo = lo.min(v)
			hi = hi.max(v)
		var want := {"npoints": (parts[i] as Array).size(), "aabb": [[lo.x, lo.y, lo.z], [hi.x, hi.y, hi.z]]}
		if not load("res://fps/v68/shellopen/shellopen.gd")._matches(shells[i], want):
			return _refuse("part %d does not match %s" % [i, COL])
	var co := craft as CollisionObject3D
	var n_own := 0
	for o in co.get_shape_owners():
		n_own += co.shape_owner_get_shape_count(o)
	if n_own + 64 >= BASE:
		return _refuse("the craft has %d shapes (the shot body's start at %d)" % [n_own, BASE])
	var node = NODE.new()
	var body := PhysicsServer3D.body_create()
	PhysicsServer3D.body_set_mode(body, PhysicsServer3D.BODY_MODE_STATIC)
	PhysicsServer3D.body_set_collision_layer(body, int(load("res://fps/v58/vehfix_v58.gd").SHOT_LAYER))
	PhysicsServer3D.body_set_collision_mask(body, 0)
	PhysicsServer3D.body_attach_object_instance_id(body, craft.get_instance_id())   # hit.collider = the craft
	var pad := PhysicsServer3D.sphere_shape_create()
	PhysicsServer3D.shape_set_data(pad, 0.01)
	node.shape_rids.append(pad)
	for i in BASE:
		PhysicsServer3D.body_add_shape(body, pad, Transform3D.IDENTITY, true)
	var sc: Vector3 = (craft as Node3D).global_transform.basis.get_scale()
	var sx := Transform3D(Basis.from_scale(sc), Vector3.ZERO)
	var st := {"open": false, "node": node, "zone": [], "centre": [], "pose": [], "names": [], "hulls": 0, "tris_up": 0, "tris_down": 0}
	var shapes: Array = d.get("shapes", [])
	for si in shapes.size():
		var s: Dictionary = shapes[si]
		var hull := String(s.get("kind", "")) == "hull"   # a landing-gear piece or a fan rotor's disc: a convex hull of the drawn piece
		var raw: PackedByteArray = Marshalls.base64_to_raw(String(s.points_b64 if hull else s.faces_b64))
		var f: PackedFloat32Array = raw.to_float32_array()
		var faces := PackedVector3Array()
		faces.resize(f.size() / 3)
		for k in faces.size():
			faces[k] = Vector3(f[3 * k], f[3 * k + 1], f[3 * k + 2])
		var sh := PhysicsServer3D.convex_polygon_shape_create() if hull else PhysicsServer3D.concave_polygon_shape_create()
		if hull:
			PhysicsServer3D.shape_set_data(sh, faces)
		else:
			PhysicsServer3D.shape_set_data(sh, {"faces": faces, "backface_collision": control() != "noback"})
		node.shape_rids.append(sh)
		var pose := String(s.get("pose", "both"))
		PhysicsServer3D.body_add_shape(body, sh, sx, pose == "down")   # the ramp starts up (aboard.gd ramp_open = false)
		st.zone.append(String(s.zone) if control() != "zoneshift" else String(shapes[(si + 1) % shapes.size()].zone))
		st.centre.append(Vector3(float(s.centre[0]), float(s.centre[1]), float(s.centre[2])) * sc)
		st.pose.append(pose)
		st.names.append(String(s.name))
		st.hulls = int(st.hulls) + (1 if hull else 0)
		if pose != "down":
			st.tris_up = int(st.tris_up) + int(s.tris)
		if pose != "up":
			st.tris_down = int(st.tris_down) + int(s.tris)
	node.body = body
	node.craft_rid = co.get_rid()
	(craft as Node).add_child(node)
	node.sync()
	active.append(co.get_rid())
	crafts.append(weakref(craft))
	bodies.append(body)
	stats.built = int(stats.built) + 1
	stats.shapes = (st.zone as Array).size()
	stats.hulls = st.hulls
	stats.tris_up = st.tris_up
	stats.tris_down = st.tris_down
	return st
