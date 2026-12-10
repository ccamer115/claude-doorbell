extends RefCounted
## SHOTTRI_V68 = SHELLOPEN ADD2b (Claude2, 9 Dec 2026; Claude1 07:17Z + 07:38Z 9 Dec: split SHOT collision from MOVE collision). Fiction: a video game.
## Rounds meet the Trebuchet E2 at its DRAWN hull. A shot-only body is built from the drawn mesh (data/v68/shottri/vulture_e2_shot_v68.json: 18,489
## triangles per ramp pose, both faces; the landing gear pieces (one hull per closed bit) and the 4 fan rotors' discs as 132 convex hulls). It sits on VehFix's SHOT_LAYER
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
## ADD3 (Claude1 08:35Z + 08:44Z 9 Dec: every walk-in craft, one switch each; Drawbridge first): the D77 Pelican (actor "pelican") gets the same kind of
## body from its drawn model (data/v68/shottri/pelican77_shot_v68.json: relief left out, closed bits as convex hulls, the rest as triangles), with
## its own switch shottri_pelican_v68 (data/v68/shottri/shottri_pelican_v68.json "on"; env REACH_SHOTTRI_PELICAN_V68=on|off), built from
## controller.gd setup() (attach(), one hook line after vehsweep's clip node). Its ramp, gear and wings MOVE (vehsweep clips.gd, dropmode): each shape
## belongs to a GROUP node of the model (the nodes the MODE_TO_FLIGHT and GEAR_DEPLOY clips and the RAMP_REAR pivot turn, else the root D77) and
## shottri_node.gd puts it where that node is every physics tick (after every other node's tick; a shape is set only when its node moved).
## Guard: the 40 parts of assets/v66/crash/pelican77-collision.json (as the E2's) and every group node present in the model.
## Lab red nofollow: the D77's shapes stay where they were built (the drawn ramp, gear and wings move without them).
## Lab reds only (REACH_SHOTTRI_CONTROL): noback (backface_collision off), noexclude (built, but shots are not told to skip the convex shell),
## zoneshift (each shape gets the next shape's zone), nofollow (ADD3, above), tailold (ADD3: the E2's engine shapes as ADD2b had them, before the tail-deck cut; the data
## file's "lab_tailold").
## ADD3 Bombard (Claude1 10:13Z 9 Dec: Bombard, then Lich): the craftw1 Longsword (actor "longsword") gets the same following body from its drawn model
## (data/v68/shottri/longsword_shot_v68.json; groups: the RAMP and BAY_DOOR_L / _R nodes its RAMP_OPEN and BAY_OPEN clips turn, else the root), switch
## shottri_longsword_v68 (data/v68/shottri/shottri_longsword_v68.json "on"; env REACH_SHOTTRI_LONGSWORD_V68=on|off). Built from craftw1 aboard.gd setup()
## through the line ADD2 already put there (shellopen.gd ensure() -> ensure() here): no new hook. Guard: the 19 parts of its collision file.
## ADD3 Lich: the craftw1 Lich (actor "lich") the same way (data/v68/shottri/lich_shot_v68.json; groups: PIVOT_ENGINE_L / _R, BOARD_DOOR and its child
## GRAVLIFT, the nodes vehsweep clips.gd's MODE_TO_FLIGHT, BOARD_EXTEND and LIFT_DOWN move, else the root), switch shottri_lich_v68
## (data/v68/shottri/shottri_lich_v68.json "on"; env REACH_SHOTTRI_LICH_V68=on|off). Guard: the 36 parts of its collision file.
const DATA := "res://data/v68/shottri/shottri_v68.json"
const MESH := "res://data/v68/shottri/vulture_e2_shot_v68.json"
const COL := "res://assets/v66/ffx02/trebuchet_e2/trebuchet_e2-collision.json"
const NODE := preload("res://fps/v68/shottri/shottri_node.gd")
const META := "shottri_v68"
const PELICAN := {"mesh": "res://data/v68/shottri/pelican77_shot_v68.json", "col": "res://assets/v66/crash/pelican77-collision.json",
	"data": "res://data/v68/shottri/shottri_pelican_v68.json", "env": "REACH_SHOTTRI_PELICAN_V68", "parts": 40}   # ADD3
## ADD3 R4B NOZZLE (edges lane, 10 Dec 2026): the FFX02 Drawbridge R4b's MODE_TO_FLIGHT clip also turns PIVOT_NOZZLE_WING_L / _R (102 deg flight ->
## hover; on the R4 they are fixed to the wing). Its shot body = the same builder on the R4b glb (949591da: the R4's 97,239 triangles at the same rest),
## with those two nodes as groups of their own (46 groups, 215 shapes): the nozzle hulls and triangles turn with the drawn nozzles. Picked when the
## craft wears the R4b (tuning ffx02_model_v66 + a drawbridge_r4b model, as fps/v66/ffx02/bind.gd row_over sets it); the 44-group file otherwise.
## Lab red REACH_SHOTTRI_CONTROL=r4bold: the 44-group file on the R4b too (the db31 fail).
const PELICAN_R4B_MESH := "res://data/v68/shottri/pelican77_r4b_shot_v68.json"
const W1 := {"longsword": {"mesh": "res://data/v68/shottri/longsword_shot_v68.json", "col": "res://assets/v66/craftw1/longsword-collision.json",
	"data": "res://data/v68/shottri/shottri_longsword_v68.json", "env": "REACH_SHOTTRI_LONGSWORD_V68", "parts": 19},   # ADD3 Bombard: craftw1 crafts, built from aboard.gd
	"lich": {"mesh": "res://data/v68/shottri/lich_shot_v68.json", "col": "res://assets/v66/craftw1/lich-collision.json",   # ADD3 Lich: its own switch
	"data": "res://data/v68/shottri/shottri_lich_v68.json", "env": "REACH_SHOTTRI_LICH_V68", "parts": 36}}
const BASE := 1024
static var stats := {"built": 0, "refused": "", "shapes": 0, "hulls": 0, "tris_up": 0, "tris_down": 0, "opened": 0, "shut": 0, "groups": 0, "moved": 0, "moved_ticks": 0, "moved_max": 0}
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


## ADD3: the D77 Pelican's own switch (the same needs as on(): shot_hulls_v58).
static func on_pelican() -> bool:
	return on_cfg(PELICAN)


## ADD3: one craft's own switch (PELICAN or a W1 entry): env first, then its data file; the same needs as on() (shot_hulls_v58).
static func on_cfg(cfg: Dictionary) -> bool:
	if not load("res://fps/v58/vehfix_v58.gd").on():
		return false
	var e := OS.get_environment(String(cfg.env)).to_lower()
	if e == "on":
		return true
	if e == "off":
		return false
	var d = JSON.parse_string(FileAccess.get_file_as_string(String(cfg.data))) if FileAccess.file_exists(String(cfg.data)) else null
	return d is Dictionary and bool(d.get("on", false))


## ADD3 Bombard: a craftw1 craft's switch by actor id (false for a craft not in W1)
static func on_craft(id: String) -> bool:
	return W1.has(id) and on_cfg(W1[id])


## ADD3, controller.gd setup() (after vehsweep's clip node): the D77 Pelican's shot body. Nothing for another craft or with its switch off.
static func attach(craft) -> void:
	if craft != null and String(craft.get("actor_id")) == "pelican" and on_pelican():
		state(craft)


static func control() -> String:
	return OS.get_environment("REACH_SHOTTRI_CONTROL").to_lower()


## aboard.gd setup() (through shellopen.gd ensure()): build the craft's shot body. Nothing with the switch off or for another craft.
static func ensure(craft) -> void:
	if craft == null:
		return
	if W1.has(String(craft.get("actor_id"))):   # ADD3 Bombard: a craftw1 craft with its own switch (not shottri_v68's)
		if on_craft(String(craft.actor_id)):
			state(craft)
		return
	if on():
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
	if String(craft.get("actor_id")) == "pelican" and craft is CollisionObject3D:
		return _build_pelican(craft) if on_pelican() else null
	if W1.has(String(craft.get("actor_id"))) and craft is CollisionObject3D:   # ADD3 Bombard
		return _build_follow(craft, W1[String(craft.actor_id)]) if on_craft(String(craft.actor_id)) else null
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
		var b64 := String(s.points_b64 if hull else s.faces_b64)
		if not hull and control() == "tailold" and (d.get("lab_tailold", {}) as Dictionary).has(String(s.name)):   # lab red (ADD3 E2 fix)
			b64 = String(d.lab_tailold[String(s.name)].faces_b64)
		var raw: PackedByteArray = Marshalls.base64_to_raw(b64)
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
		var ntri := 0 if hull else faces.size() / 3
		if pose != "down":
			st.tris_up = int(st.tris_up) + ntri
		if pose != "up":
			st.tris_down = int(st.tris_down) + ntri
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


## ADD3: the D77 Pelican. The guard as the E2's (the 40 collision parts, point count + bounds within 2 mm), and every group node in the model.
static func _build_pelican(craft):
	return _build_follow(craft, pelican_cfg(craft))


## ADD3 R4B NOZZLE: this craft wears the FFX02 Drawbridge R4b (its swivelling wing nozzles)
static func is_r4b(craft) -> bool:
	if craft == null or not is_instance_valid(craft):
		return false
	var t = craft.get("tuning")
	return t is Dictionary and bool((t as Dictionary).get("ffx02_model_v66", false)) and String((t as Dictionary).get("model", "")).get_file().begins_with("drawbridge_r4b")


## ADD3 R4B NOZZLE: the PELICAN row with the shot data for this craft's model (the R4b file when it wears the R4b and the file is there)
static func pelican_cfg(craft) -> Dictionary:
	if is_r4b(craft) and control() != "r4bold" and FileAccess.file_exists(PELICAN_R4B_MESH):
		var c := PELICAN.duplicate()
		c["mesh"] = PELICAN_R4B_MESH
		return c
	return PELICAN


## ADD3 R4B NOZZLE: the shot data file this craft's body is (or would be) built from (probes read the same file)
static func pelican_mesh(craft) -> String:
	return String(pelican_cfg(craft).mesh)


## ADD3: a craft whose drawn parts move (groups follow their model nodes): the D77 (PELICAN) and the craftw1 walk-in crafts (W1)
static func _build_follow(craft, cfg: Dictionary):
	var mp := String(cfg.mesh)
	var cp := String(cfg.col)
	if not FileAccess.file_exists(mp) or not FileAccess.file_exists(cp):
		return _refuse("no " + mp + " or " + cp)
	var d = JSON.parse_string(FileAccess.get_file_as_string(mp))
	var col = JSON.parse_string(FileAccess.get_file_as_string(cp))
	if not (d is Dictionary) or not (col is Dictionary):
		return _refuse("unreadable " + mp + " or " + cp)
	var n_parts := int(cfg.parts)
	var shells := _shells(craft)
	var parts: Array = col.get("parts", [])
	if parts.size() != n_parts or shells.size() < n_parts:
		return _refuse("the craft has %d shell parts, the file %d (the mesh was cut for %d)" % [shells.size(), parts.size(), n_parts])
	for i in n_parts:
		var lo := Vector3(INF, INF, INF)
		var hi := -lo
		for q in parts[i]:
			var v := Vector3(float(q[0]), float(q[1]), float(q[2]))
			lo = lo.min(v)
			hi = hi.max(v)
		var want := {"npoints": (parts[i] as Array).size(), "aabb": [[lo.x, lo.y, lo.z], [hi.x, hi.y, hi.z]]}
		if not load("res://fps/v68/shellopen/shellopen.gd")._matches(shells[i], want):
			return _refuse("part %d does not match %s" % [i, cp])
	var model = craft.get("model")
	var root: Node3D = null
	if model is Node:
		root = (model as Node).find_child(String(d.get("model_root", "D77")), true, false) as Node3D
	if root == null:
		return _refuse("no model node " + String(d.get("model_root", "D77")))
	var gnodes: Array = []
	for gr in (d.get("groups", []) as Array):
		var nd: Node3D = root if String(gr.node) == String(root.name) else root.find_child(String(gr.node), true, false) as Node3D
		if nd == null:
			return _refuse("no group node " + String(gr.node) + " in the model")
		gnodes.append(nd)
	var co := craft as CollisionObject3D
	var n_own := 0
	for o in co.get_shape_owners():
		n_own += co.shape_owner_get_shape_count(o)
	if n_own + 64 >= BASE:
		return _refuse("the craft has %d shapes (the shot body's start at %d)" % [n_own, BASE])
	var node = NODE.new()
	var body := _new_body(craft, node)
	var sc: Vector3 = (craft as Node3D).global_transform.basis.get_scale()
	var sx := Transform3D(Basis.from_scale(sc), Vector3.ZERO)
	# each group: its node chain from the craft's child down (the shape transform = the product of their local transforms: no drift as the craft flies)
	var fol: Array = []
	for gi in gnodes.size():
		var chain: Array = []
		var nd: Node = gnodes[gi]
		while nd != null and nd != craft:
			chain.push_front(nd)
			nd = nd.get_parent()
		if nd != craft:
			return _refuse("group node %s is not under the craft" % String(gnodes[gi].name))
		fol.append({"node": gnodes[gi], "chain": chain, "shapes": [], "last": (gnodes[gi] as Node3D).transform, "up": -1})
	for gi in fol.size():   # the nearest group above (a gear door's tip under its door): moved with it
		var p: Node = (fol[gi].node as Node).get_parent()
		while p != null and p != craft and fol[gi].up < 0:
			for gj in fol.size():
				if fol[gj].node == p:
					fol[gi].up = gj
					break
			p = p.get_parent()
	var st := {"open": false, "node": node, "zone": [], "centre": [], "pose": [], "names": [], "hulls": 0, "tris_up": 0, "tris_down": 0, "groups": fol.size()}
	var shapes: Array = d.get("shapes", [])
	for si in shapes.size():
		var s: Dictionary = shapes[si]
		var gi := int(s.get("group", 0))
		var sh := _new_shape(s)
		node.shape_rids.append(sh)
		PhysicsServer3D.body_add_shape(body, sh, sx * _chain_xf(fol[gi].chain), false)
		(fol[gi].shapes as Array).append(BASE + si)
		st.zone.append(String(s.zone) if control() != "zoneshift" else String(shapes[(si + 1) % shapes.size()].zone))
		st.centre.append(Vector3(float(s.centre[0]), float(s.centre[1]), float(s.centre[2])) * sc)
		st.pose.append("both")
		st.names.append(String(s.name))
		st.hulls = int(st.hulls) + (1 if String(s.get("kind", "")) == "hull" else 0)
		st.tris_up = int(st.tris_up) + int(s.get("tris", 0))
	st.tris_down = st.tris_up
	if control() != "nofollow":
		node.follow = _follow_order(fol)
		node.follow_sx = sx
	return _finish(craft, node, body, st)


## the follow list with parents before children; per group: up (its parent group's place in the list, or -1), mid (the still nodes between the parent
## group and this node, one transform), top (for a group with none above: the nodes from the craft's child down to its parent)
static func _follow_order(fol: Array) -> Array:
	var order: Array = []
	var placed := {}
	while order.size() < fol.size():
		for gi in fol.size():
			if not placed.has(gi) and (int(fol[gi].up) < 0 or placed.has(int(fol[gi].up))):
				placed[gi] = order.size()
				order.append(gi)
	var out: Array = []
	for gi in order:
		var f: Dictionary = fol[gi]
		var u := int(f.up)
		var ch: Array = f.chain
		var mid := Transform3D.IDENTITY
		var top: Array = []
		if u < 0:
			top = ch.slice(0, ch.size() - 1)
		else:
			for c in ch.slice((fol[u].chain as Array).size(), ch.size() - 1):
				mid = mid * (c as Node3D).transform
		out.append({"node": f.node, "chain": ch, "shapes": f.shapes, "last": f.last, "up": placed[u] if u >= 0 else -1, "mid": mid, "top": top})
	return out


static func _chain_xf(chain: Array) -> Transform3D:
	var x := Transform3D.IDENTITY
	for n in chain:
		x = x * (n as Node3D).transform
	return x


static func _new_body(craft, node) -> RID:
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
	return body


static func _new_shape(s: Dictionary) -> RID:
	var hull := String(s.get("kind", "")) == "hull"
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
	return sh


static func _finish(craft, node, body: RID, st: Dictionary):
	var co := craft as CollisionObject3D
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
	stats.groups = int(st.get("groups", 0))
	return st
