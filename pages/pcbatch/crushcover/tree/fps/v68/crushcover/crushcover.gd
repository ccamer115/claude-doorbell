extends RefCounted
## CRUSHCOVER_V68 (Claude2, 9 Dec 2026). Fiction: a video game. Claude1 review 6254139803 (34e_bc ask 2): "A craft landing ON the hull must not crush a player
## inside through intact hull (same rule as splash: only along real paths; hull damage yes, blanket pass-through no)."
## fps/v66/crash/mgr.gd _crush kills the player on foot when his feet are inside the crashing craft's local box (+0.3 m), with no look at what stands
## between: a craft coming down on a parked Trebuchet E2 killed a player standing in its bay or cockpit through the roof (34e walks 324 and 340).
## One hook line in _crush (tools/v68/hook_crushcover_v68.py) asks spared() first; true = that player is not crushed by this craft this tick.
## The test (as blastcover_v68): rays from 5 points of the player's capsule to 2 points of the crashing craft (its box centre, and its box's top face right
## over the player, both in the craft's own frame). A ray is blocked when it meets ANOTHER vehicle's or craft's hull first (the crashing craft's own
## colliders and the player are left out); the player is spared only when ALL 10 rays are blocked. A ramp mouth, a doorway or open sky = crushed as before.
## Hull pieces (Claude1 05:02Z 9 Dec): only drawn, damageable hull = layer 4 (vehicles, craft, turret stations). Walk-only layer 512 (WalkFloorV66) is never
## looked at (the ray mask is layer 4 alone). A walk-in craft's outer shell (it has a WalkFloorV66 child) wraps the open air of its ramp mouth and bay
## when uncut, so it counts ONLY in shellopen_v68's drawn form: the craft carries shellopen's state (meta "shellopen_v68", built when shellopen_v68 is on;
## ramp down = the shell cut to the drawn opening, ramp up = the whole closed shell). Without shellopen_v68 a walk-in shell is not counted: that craft
## shields nobody (crushed as before). So crushcover_v68 needs shellopen_v68 (+ADD1) ON to spare anyone inside an E2. Soldiers are not covered here.
## Lab red only: REACH_CRUSHCOVER_CONTROL=walk512 = the walk floor (512) counted as hull (the rejected first cut; the lab's ramp-foot arm must FAIL).
## Switch crushcover_v68 (data/v68/crushcover/crushcover_v68.json "on", default false; env REACH_CRUSHCOVER_V68=on|off wins). Off: spared() is false.
## REACH_CRUSHCOVER_LOG=1 prints one line per question, starting "CRUSHCOVER" (upper case).
const PATH := "res://data/v68/crushcover/crushcover_v68.json"
const HULL_LAYER := 4
const WALK_LAYER := 512
const WALK_FLOOR := "WalkFloorV66"
const SHELLOPEN_META := "shellopen_v68"
static var _cfg = null
static var stats := {"asked": 0, "spared": 0, "crushed": 0, "rays": 0, "skips": 0, "us": 0}
static var last := {}


static func cfg() -> Dictionary:
	if _cfg == null:
		var d = JSON.parse_string(FileAccess.get_file_as_string(PATH)) if FileAccess.file_exists(PATH) else null
		_cfg = d if d is Dictionary else {}
	return _cfg


static func on() -> bool:
	var e := OS.get_environment("REACH_CRUSHCOVER_V68")
	if e == "on":
		return true
	if e == "off":
		return false
	return bool(cfg().get("on", false))


## true = every path from the player's body to the crashing craft `c` passes through another hull: mgr.gd does not crush him. Off: always false.
## `box` is mgr.gd's own crush box (the craft's local box grown 0.3 m, in c's frame).
static func spared(game, c, box: AABB, pl) -> bool:
	if not on() or c == null or not is_instance_valid(c) or not (c is Node3D) or pl == null or not is_instance_valid(pl) or not (pl is Node3D) or not (pl as Node3D).is_inside_tree():
		return false
	var t0 := Time.get_ticks_usec()
	var body := pl as Node3D
	var cn := c as Node3D
	var space := body.get_world_3d().direct_space_state
	var ex: Array[RID] = []
	if body is CollisionObject3D:
		ex.append((body as CollisionObject3D).get_rid())
	_own_rids(cn, ex)   # the crashing craft itself is what crushes: its own hull never shields
	var xf := cn.global_transform
	var lp := xf.affine_inverse() * body.global_position
	var top := Vector3(clampf(lp.x, box.position.x, box.end.x), box.end.y, clampf(lp.z, box.position.z, box.end.z))
	var targets := [xf * box.get_center(), xf * top]
	var pts := samples(body, targets[0])
	stats.asked = int(stats.asked) + 1
	var hits := []
	var clear_i := -1
	var clear_at := Vector3.ZERO
	for j in targets.size():
		for i in pts.size():
			var h := _first_hull(space, pts[i], targets[j], ex)
			if h == "":
				clear_i = i + j * pts.size()
				clear_at = pts[i]
				break
			hits.append(h)
		if clear_i >= 0:
			break
	var out := clear_i < 0
	stats["spared" if out else "crushed"] = int(stats["spared" if out else "crushed"]) + 1
	stats.us = int(stats.us) + (Time.get_ticks_usec() - t0)
	last = {"craft": String(cn.name), "spared": out, "clear_ray": clear_i, "hull": hits, "body": body.global_position, "clear_from": clear_at, "to": targets}
	if OS.get_environment("REACH_CRUSHCOVER_LOG") == "1":
		print("CRUSHCOVER %s over body %s: %s" % [String(cn.name), str(body.global_position.snapped(Vector3.ONE * 0.01)),
			("SPARED, all %d rays meet a hull (%s)" % [hits.size(), str(hits[0])]) if out else ("crushed, ray %d clear" % clear_i)])
	return out


static func _own_rids(n: Node, ex: Array[RID]) -> void:
	if n is CollisionObject3D:
		ex.append((n as CollisionObject3D).get_rid())
	for ch in n.get_children():
		_own_rids(ch, ex)


## centre, top and bottom sphere centres of the capsule, and two points either side of the centre across the line to the target (0.9 x radius out)
static func samples(body: Node3D, at: Vector3) -> Array:
	var cs: CollisionShape3D = null
	for n in body.get_children():
		if n is CollisionShape3D and (n as CollisionShape3D).shape is CapsuleShape3D:
			cs = n
			break
	var c := body.global_position + Vector3(0, 0.95, 0)
	var up := Vector3.UP
	var half := 0.6
	var r := 0.35
	if cs != null:
		var cap := cs.shape as CapsuleShape3D
		c = cs.global_transform.origin
		up = cs.global_transform.basis.y.normalized()
		r = cap.radius
		half = maxf(0.0, cap.height * 0.5 - cap.radius)
	var side := (at - c).cross(up)
	side = side.normalized() if side.length() > 0.01 else body.global_transform.basis.x.normalized()
	return [c, c + up * half, c - up * half, c + side * r * 0.9, c - side * r * 0.9]


## "" = the ray reaches the target without meeting a hull; else the hull piece's owner name
static func _first_hull(space: PhysicsDirectSpaceState3D, from: Vector3, to: Vector3, ex: Array[RID]) -> String:
	var skip: Array[RID] = ex.duplicate()
	for k in int(cfg().get("max_skips", 8)) + 1:
		var q := PhysicsRayQueryParameters3D.create(from, to, HULL_LAYER | (WALK_LAYER if _walk512() else 0), skip)
		q.hit_from_inside = true   # a body point inside a drawn hull solid (the E2 cockpit, which shellopen leaves uncut; the bay with the ramp up) is behind that hull
		q.collide_with_areas = false
		stats.rays = int(stats.rays) + 1
		var h := space.intersect_ray(q)
		if h.is_empty():
			return ""
		var v = hull_of(h.collider)
		if v != null:
			var nm := String((v as Node).name) if v == h.collider else "%s/%s" % [(v as Node).name, (h.collider as Node).name]
			var so := (h.collider as CollisionObject3D).shape_find_owner(int(h.shape))
			var sn = (h.collider as CollisionObject3D).shape_owner_get_owner(so) if so >= 0 else null
			return nm + (":" + String((sn as Node).name) if sn is Node and sn != h.collider else "")
		stats.skips = int(stats.skips) + 1
		skip.append(h.rid)
	return ""


static func _walk512() -> bool:
	return OS.get_environment("REACH_CRUSHCOVER_CONTROL") == "walk512"


## the vehicle or craft whose drawn hull this collider is, or null. Layer 4 only; a walk-in craft's shell only in shellopen_v68's drawn form.
static func hull_of(col):
	if col == null or not is_instance_valid(col) or not (col is CollisionObject3D):
		return null
	var co := col as CollisionObject3D
	if _walk512() and (co.collision_layer & WALK_LAYER):   # lab red only: the rejected rule (walk floor stands for its craft's hull)
		var n := co.get_parent()
		for i in 6:
			if n == null:
				return null
			if n is CollisionObject3D and ((n as CollisionObject3D).collision_layer & HULL_LAYER):
				return n
			n = n.get_parent()
		return null
	if not (co.collision_layer & HULL_LAYER):
		return null
	if co.get_node_or_null(WALK_FLOOR) != null:
		if _walk512():
			return null
		return co if (co.has_meta(SHELLOPEN_META) and co.get_meta(SHELLOPEN_META) is Dictionary) else null
	return co
