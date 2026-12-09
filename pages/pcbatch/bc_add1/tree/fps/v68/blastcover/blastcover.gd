extends RefCounted
## BLASTCOVER_V68 (Claude2, 9 Dec 2026; ADD1 the same day: walk-only pieces are never a hull, the E2 shell counts in shellopen_v68 form). Fiction: a video game. Costa's go via Claude1 review 6252681704 (01:38Z); Rule 21 limits from 6252631685.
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
## ADD1: each ray is also cast back from the blast to the capsule point: a ray that starts inside a convex hull part does not see that part (the
## player standing in the E2 cockpit is inside the cockpit's part), the reverse ray meets it on the way in. A path is blocked when either direction
## meets a hull, so a blast inside the same part as the player still hurts (neither ray crosses its surface). The burst's top point (blast_up_m above
## the centre) stops 5 cm short of the first hull skin above the centre, so a bomb under a belly is not counted as reaching inside the hull's solid.
## Hull pieces (ADD1, Claude1 04:32Z: no walk-only helper is a hull; rays use layer 4 only):
##   layer 4 (vehicles, craft, turret stations): a hull, EXCEPT the outer shell of a walk-in craft (one with a WalkFloorV66 child) while that shell is
##            the coarse convex wrap over the cabin AND its ramp opening (fps/v66/craftw1/loader.gd). It counts as hull only while shellopen_v68 has it
##            in the drawn form (the switch on and the craft's shellopen state built: whole parts with the ramp up, the pieces cut to the drawn opening
##            with it down). So for the E2 the cover needs shellopen_v68 ON; with it off, nothing of a walk-in craft's hull blocks a blast.
##   layer 512 (walk-only: a walk-in craft's floor, walls, ceiling and ramp; edgecaps_v68 caps): NEVER a hull (ADD1; before ADD1 a walk floor under a
##            craft counted, so two Dragonfly bombs 4 m under the E2 deck were stopped by WalkFloorV66 on the PC, 34e_bc).
##   anything else (ground, buildings, soldiers): not a hull (the ray goes on). Cover behind world geometry is NOT part of this switch.
## Switch: blastcover_v68 (data/v68/blastcover/blastcover_v68.json "on", default false; env REACH_BLASTCOVER_V68=on|off wins). Off: blocked() is false,
## every path is exactly as before. Lab controls (REACH_BLASTCOVER_CONTROL): shellhull = a walk-in craft's outer shell counts as hull whatever shellopen
## says; walkfloor = the pre-ADD1 rule (rays on 4 | 512, a walk floor under a craft counts, the shell never does): the ADD1 red.
## REACH_BLASTCOVER_LOG=1 prints one BLASTCOVER line per question (the PC desert rows read them).
const PATH := "res://data/v68/blastcover/blastcover_v68.json"
const HULL_LAYER := 4
const WALK_LAYER := 512
const WALK_FLOOR := "WalkFloorV66"
const SO_PATH := "res://fps/v68/shellopen/shellopen.gd"   # ADD1: the walk-in shell counts only in shellopen_v68's drawn form
const SO_META := "shellopen_v68"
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
	if _ctl() != "walkfloor":   # ADD1: the burst's top point stops at a hull skin above the blast (a bomb under a belly does not reach inside it)
		blasts[1] = _clamp_up(space, at, blasts[1], ex)
	stats.asked = int(stats.asked) + 1
	var hits := []
	var clear_i := -1
	for j in blasts.size():
		for i in pts.size():
			var h := _first_hull(space, pts[i], blasts[j], ex)
			if h == "" and _ctl() != "walkfloor":   # ADD1: and back from the blast: a ray that STARTS inside a convex hull part (the player in the E2
				h = _first_hull(space, blasts[j], pts[i], ex)   # cockpit's part) does not see that part, the reverse ray meets it on the way in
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
		var q := PhysicsRayQueryParameters3D.create(from, to, (HULL_LAYER | WALK_LAYER) if _ctl() == "walkfloor" else HULL_LAYER, skip)
		q.hit_from_inside = false
		q.collide_with_areas = false
		stats.rays = int(stats.rays) + 1
		var h := space.intersect_ray(q)
		if h.is_empty():
			return ""
		var v = hull_of(h.collider)
		if v != null:
			if v == h.collider:   # ADD1: name the shape too (the craft / its piece), so a log line shows which drawn piece stopped it
				var co := h.collider as CollisionObject3D
				var own = co.shape_owner_get_owner(co.shape_find_owner(int(h.get("shape", 0)))) if co.get_shape_owners().size() > 0 else null
				return "%s/%s" % [(v as Node).name, (own as Node).name] if own is Node and own != co else String((v as Node).name)
			return "%s/%s" % [(v as Node).name, (h.collider as Node).name]
		stats.skips = int(stats.skips) + 1
		skip.append(h.rid)
	return ""


## the vehicle or craft whose hull this collider is, or null
static func hull_of(col):
	if col == null or not is_instance_valid(col) or not (col is CollisionObject3D):
		return null
	var co := col as CollisionObject3D
	if co.collision_layer & WALK_LAYER:
		if _ctl() != "walkfloor":   # ADD1: a walk-only piece is never a hull
			return null
		var n := co.get_parent()   # the pre-ADD1 rule (the red only): a walk-only piece under a vehicle or craft counted
		for i in 6:
			if n == null:
				return null
			if n is CollisionObject3D and ((n as CollisionObject3D).collision_layer & HULL_LAYER):
				return n
			n = n.get_parent()
		return null
	if co.collision_layer & HULL_LAYER:
		if co.get_node_or_null(WALK_FLOOR) != null and not _shell_drawn(co):
			return null
		return co
	return null


## ADD1: the first hull surface between the blast centre and its top point cuts the top point 5 cm short of it (else the top point unchanged).
static func _clamp_up(space: PhysicsDirectSpaceState3D, at: Vector3, up: Vector3, ex: Array[RID]) -> Vector3:
	var skip: Array[RID] = ex.duplicate()
	for k in int(cfg().get("max_skips", 8)) + 1:
		var q := PhysicsRayQueryParameters3D.create(at, up, HULL_LAYER, skip)
		q.hit_from_inside = false
		q.collide_with_areas = false
		var h := space.intersect_ray(q)
		if h.is_empty():
			return up
		if hull_of(h.collider) != null:
			return (h.position as Vector3) - (up - at).normalized() * 0.05
		skip.append(h.rid)
	return up


static func _ctl() -> String:
	return OS.get_environment("REACH_BLASTCOVER_CONTROL")


## ADD1: a walk-in craft's outer shell is a hull only in its drawn form: shellopen_v68 on and its state built for this craft. Lab controls: shellhull =
## always, walkfloor (the pre-ADD1 rule) = never.
static func _shell_drawn(co) -> bool:
	match _ctl():
		"shellhull":
			return true
		"walkfloor":
			return false
	if not ResourceLoader.exists(SO_PATH):
		return false
	return load(SO_PATH).on() and (co as Object).get_meta(SO_META, null) is Dictionary
