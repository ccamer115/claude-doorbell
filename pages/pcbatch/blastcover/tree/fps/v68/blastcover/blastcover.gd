extends RefCounted
## BLASTCOVER_V68 (Claude2, 9 Dec 2026). Fiction: a video game. Costa's go via Claude1 review 6252681704 (01:38Z); Rule 21 limits from 6252631685.
## A blast's splash reaches the player ON FOOT only along a path that does not pass through a vehicle's or craft's hull. The hull itself still takes
## the blast as before: only the player's own damage line in each splash path asks blocked() first (4 hook lines, tools/v68/blastcover/hook_blastcover_v68.py):
##   fps/v67/survival/surv.gd _burst           Dragonfly bomb
##   fps/v58/crew_v58.gd _splash               Shell / Plasma mortar (Amalgam vehicle crews, the Titan Beetle's guns)
##   fps/v58/foefire_v58.gd _explode           Plasma grenade
##   fps/v58/vehdmg_v58.gd _blast              Vehicle explosion (the throw too: a blocked blast neither hurts nor throws)
## The test: rays from 5 points of the player's capsule (centre, top and bottom sphere centres, and two points either side across the line to the blast)
## to 2 points of the blast (its centre and blast_up_m above it: a burst is a ball, not a point, so a bomb on the ground beside a ramp's edge still reaches
## a body on the ramp). A ray is blocked when it meets a hull piece first; the player is spared only when ALL rays are blocked, so a body in a doorway, on a
## ramp or in line with an opening is hurt (any clear path = the full damage, no partial share). Never a blanket rule: nothing here looks at seats, aboard
## or possession.
## Hull pieces (rays use layers 4 | 512 only):
##   layer 4 (vehicles, craft, turret stations): a hull, EXCEPT the outer shell of a walk-in craft (one with a WalkFloorV66 child): that shell is a coarse
##            convex wrap over the cabin AND its ramp opening (fps/v66/craftw1/loader.gd), so its walk floor stands for the hull instead.
##   layer 512 (walk-only): a hull only when a vehicle or craft (layer 4) owns it: a walk-in craft's floor, walls, ceiling and ramp; edgecaps_v68 vehicle caps.
##            World walk caps (Anvil, the #95 wreck) are not hulls.
##   anything else (ground, buildings, soldiers): not a hull (the ray goes on). Cover behind world geometry is NOT part of this switch.
## Switch: blastcover_v68 (data/v68/blastcover/blastcover_v68.json "on", default false; env REACH_BLASTCOVER_V68=on|off wins). Off: blocked() is false,
## every path is exactly as before. REACH_BLASTCOVER_CONTROL=shellhull (lab only): a walk-in craft's outer shell counts as hull too.
## REACH_BLASTCOVER_LOG=1 prints one BLASTCOVER line per question (the PC desert rows read them).
const PATH := "res://data/v68/blastcover/blastcover_v68.json"
const HULL_LAYER := 4
const WALK_LAYER := 512
const WALK_FLOOR := "WalkFloorV66"
static var _cfg = null
static var stats := {"asked": 0, "blocked": 0, "clear": 0, "rays": 0, "skips": 0, "us": 0}
static var last := {}


static func cfg() -> Dictionary:
	if _cfg == null:
		var d = JSON.parse_string(FileAccess.get_file_as_string(PATH)) if FileAccess.file_exists(PATH) else null
		_cfg = d if d is Dictionary else {}
	return _cfg


static func on() -> bool:
	var e := OS.get_environment("REACH_BLASTCOVER_V68")
	if e == "on":
		return true
	if e == "off":
		return false
	return bool(cfg().get("on", false))


## true = every path from the player's body to the blast passes through a hull: the caller skips the player's damage (and throw). Off: always false.
static func blocked(game, at: Vector3, pl, label := "") -> bool:
	if not on() or pl == null or not is_instance_valid(pl) or not (pl is Node3D) or not (pl as Node3D).is_inside_tree():
		return false
	var t0 := Time.get_ticks_usec()
	var body := pl as Node3D
	var space := body.get_world_3d().direct_space_state
	var ex: Array[RID] = []
	if body is CollisionObject3D:
		ex.append((body as CollisionObject3D).get_rid())
	var pts := samples(body, at)
	var blasts := [at, at + Vector3(0, float(cfg().get("blast_up_m", 1.0)), 0)]
	stats.asked = int(stats.asked) + 1
	var hits := []
	var clear_i := -1
	for j in blasts.size():
		for i in pts.size():
			var h := _first_hull(space, pts[i], blasts[j], ex)
			if h == "":
				clear_i = i + j * pts.size()
				break
			hits.append(h)
		if clear_i >= 0:
			break
	var out := clear_i < 0
	stats["blocked" if out else "clear"] = int(stats["blocked" if out else "clear"]) + 1
	stats.us = int(stats.us) + (Time.get_ticks_usec() - t0)
	last = {"at": at, "label": label, "blocked": out, "clear_ray": clear_i, "hull": hits, "body": body.global_position}
	if OS.get_environment("REACH_BLASTCOVER_LOG") == "1":
		print("BLASTCOVER %s %s at %s body %s: %s" % [label if label != "" else "blast", "BLOCKED" if out else "hits", str(at.snapped(Vector3.ONE * 0.01)),
			str(body.global_position.snapped(Vector3.ONE * 0.01)), ("all %d rays meet the hull (%s)" % [hits.size(), str(hits[0])]) if out else ("ray %d clear" % clear_i)])
	return out


## centre, top and bottom sphere centres of the capsule, and two points either side of the centre across the line to the blast (0.9 x radius out)
static func samples(body: Node3D, at: Vector3) -> Array:
	var cs := _capsule(body)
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


static func _capsule(body: Node3D) -> CollisionShape3D:
	for n in body.get_children():
		if n is CollisionShape3D and (n as CollisionShape3D).shape is CapsuleShape3D:
			return n
	return null


## "" = the ray reaches the blast without meeting a hull; else the hull piece's owner name
static func _first_hull(space: PhysicsDirectSpaceState3D, from: Vector3, to: Vector3, ex: Array[RID]) -> String:
	var skip: Array[RID] = ex.duplicate()
	for k in int(cfg().get("max_skips", 8)) + 1:
		var q := PhysicsRayQueryParameters3D.create(from, to, HULL_LAYER | WALK_LAYER, skip)
		q.hit_from_inside = false
		q.collide_with_areas = false
		stats.rays = int(stats.rays) + 1
		var h := space.intersect_ray(q)
		if h.is_empty():
			return ""
		var v = hull_of(h.collider)
		if v != null:
			return String((v as Node).name) if v == h.collider else "%s/%s" % [(v as Node).name, (h.collider as Node).name]
		stats.skips = int(stats.skips) + 1
		skip.append(h.rid)
	return ""


## the vehicle or craft whose hull this collider is, or null
static func hull_of(col):
	if col == null or not is_instance_valid(col) or not (col is CollisionObject3D):
		return null
	var co := col as CollisionObject3D
	if co.collision_layer & WALK_LAYER:
		var n := co.get_parent()
		for i in 6:
			if n == null:
				return null
			if n is CollisionObject3D and ((n as CollisionObject3D).collision_layer & HULL_LAYER):
				return n
			n = n.get_parent()
		return null
	if co.collision_layer & HULL_LAYER:
		if co.get_node_or_null(WALK_FLOOR) != null and OS.get_environment("REACH_BLASTCOVER_CONTROL") != "shellhull":
			return null
		return co
	return null
