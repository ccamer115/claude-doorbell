## E2HOLD_FIX1 (Claude1 edges lane, 9 Dec 2026 ~19:45Z). E2WEDGE (9 Dec ~21:45Z): + a WHO line per printed set-down (see _who). Fiction: a video game. Test helper only: reads, never writes.
## The PC's 34e rows (run 2, 9 Dec) failed E2EDGE68 only on "unstick set-downs 25" (26 with the edge caps' hook out: older than the caps).
## fps/v61/veh/unstick.gd's counter is one number for the whole game. This node runs after the game every physics tick; when the counter
## goes up it tells the player's set-down (the player body's own unstick_t_v61 stamp changed on that tick) from anyone else's, and prints
## where the player was put down (craft frame), the probe's verdict zone there, and how many ticks after the probe last placed the body.
extends Node

const U := preload("res://fps/v61/veh/unstick.gd")
var P = null
var pl: Node3D = null
var craft: Node3D = null
var n_last := 0
var stamp = -1
var player := 0
var other := 0
var in_zone := 0
var near_put := 0   ## within 30 ticks of the probe's own _put (the body placed against geometry by the probe)
var printed := 0


func setup(p, body: Node3D, c: Node3D) -> void:
	P = p
	pl = body
	craft = c
	name = "SetDownWatchFix1"
	process_physics_priority = 100001
	n_last = U.nudges
	stamp = pl.get_meta("unstick_t_v61", -1)


func _physics_process(_dt: float) -> void:
	var n: int = U.nudges
	var st = pl.get_meta("unstick_t_v61", -1) if is_instance_valid(pl) else -1
	if n == n_last:
		stamp = st
		return
	var d := n - n_last
	n_last = n
	var mine: bool = st != stamp
	stamp = st
	if not mine:
		other += d
		return
	player += 1
	other += d - 1
	var le := craft.to_local(pl.global_position)
	var z: String = P._zone(le)
	var since: int = Engine.get_physics_frames() - int(P.put_frame)
	if z != "":
		in_zone += 1
	if since <= 30:
		near_put += 1
	if printed < 40:
		printed += 1
		print("E2EDGE68 SETDOWN %d: walk %d %s, at %s (craft frame), verdict zone '%s', moved %s, %d ticks after the probe put the body" % [player, int(P.walk_no), String(P.phase),
			str(le.snapped(Vector3.ONE * 0.01)), z, str(U.last_nudge.snapped(Vector3.ONE * 0.01)), since])
		print("E2EDGE68 SETDOWN %d WHO: %s" % [player, _who()])


## E2WEDGE (Claude1, 9 Dec ~21:45Z): `moved` above is unstick's offset in WORLD axes and `at` is AFTER the pop. This line gives the pose BEFORE the
## pop and the offset in the craft's frame, the capsule (crouched or standing), and every shape the player's capsule overlaps at the pre-pop pose
## (the body's own mask and collision exceptions, as unstick tests it): body path, shape node, layer, and the shape's box in the craft's frame.
func _who() -> String:
	var off: Vector3 = U.last_nudge
	var cs: CollisionShape3D = pl.get("capsule")
	if cs == null or not (cs.shape is CapsuleShape3D):
		return "no capsule"
	var cap := cs.shape as CapsuleShape3D
	var here := Transform3D(cs.global_transform.basis, cs.global_position - off)
	var q := PhysicsShapeQueryParameters3D.new()
	q.shape = cap
	q.transform = here
	q.collision_mask = pl.collision_mask
	var ex: Array[RID] = [pl.get_rid()]
	for o in (pl as PhysicsBody3D).get_collision_exceptions():
		ex.append((o as CollisionObject3D).get_rid())
	q.exclude = ex
	q.margin = 0.0
	var hits := pl.get_world_3d().direct_space_state.intersect_shape(q, 12)
	var out := []
	for h in hits:
		var co = h.collider
		var nm := "?"
		var bx := ""
		if co is CollisionObject3D:
			var ow: int = (co as CollisionObject3D).shape_find_owner(int(h.shape))
			var node = (co as CollisionObject3D).shape_owner_get_owner(ow) if ow >= 0 else null
			var par: Node = (co as Node).get_parent()
			nm = "%s/%s/%s L%d" % [String(par.name) if par != null else "-", String((co as Node).name), String(node.name) if node != null else "?", (co as CollisionObject3D).collision_layer]
			if node is CollisionShape3D and (node as CollisionShape3D).shape != null:
				var sh: Shape3D = (node as CollisionShape3D).shape
				var xf: Transform3D = craft.global_transform.affine_inverse() * (node as Node3D).global_transform
				var bb := AABB()
				if sh is ConvexPolygonShape3D and (sh as ConvexPolygonShape3D).points.size() > 0:
					var pts := (sh as ConvexPolygonShape3D).points
					bb = AABB(xf * pts[0], Vector3.ZERO)
					for v in pts: bb = bb.expand(xf * v)
					bx = " box %s..%s" % [str(bb.position.snapped(Vector3.ONE * 0.01)), str(bb.end.snapped(Vector3.ONE * 0.01))]
				else:
					bx = " %s at %s" % [sh.get_class(), str((xf.origin).snapped(Vector3.ONE * 0.01))]
		out.append(nm + bx)
	var pre := craft.to_local(pl.global_position - off)
	var off_c := craft.global_basis.inverse() * off
	var deep := "under 5 mm"   # E2WEDGE v4: how deep the overlap is (the capsule shrunk by d still overlaps = deeper than d)
	for dd in [0.005, 0.01, 0.02, 0.04, 0.08]:
		var sc := CapsuleShape3D.new()
		sc.radius = maxf(0.01, cap.radius - dd)
		sc.height = maxf(sc.radius * 2.0, cap.height - 2.0 * dd)
		q.shape = sc
		if pl.get_world_3d().direct_space_state.intersect_shape(q, 1).is_empty():
			break
		deep = "over %d mm" % int(dd * 1000.0)
	var exc_hits := []   # E2WEDGE v5: the body's collision exceptions (bodies it may pass through, e.g. the aboard craft's shell) at the pre-pop pose
	q.shape = cap
	var only_me: Array[RID] = [pl.get_rid()]
	q.exclude = only_me
	for h2 in pl.get_world_3d().direct_space_state.intersect_shape(q, 24):
		var co2 = h2.collider
		if not (co2 is CollisionObject3D) or not ex.has((co2 as CollisionObject3D).get_rid()) or (co2 as CollisionObject3D).get_rid() == pl.get_rid():
			continue
		var ow2: int = (co2 as CollisionObject3D).shape_find_owner(int(h2.shape))
		var n2 = (co2 as CollisionObject3D).shape_owner_get_owner(ow2) if ow2 >= 0 else null
		exc_hits.append("%s/%s L%d" % [String((co2 as Node).name), String(n2.name) if n2 != null else "?", (co2 as CollisionObject3D).collision_layer])
	return "pre-pop %s, offset %s (craft frame), capsule h %.2f r %.2f, overlap depth %s, unstickdepth_v68 %s, unstickexc_v68 %s, on floor %s, overlaps %s, collision-exception bodies overlapped %s" % [str(pre.snapped(Vector3.ONE * 0.01)), str(off_c.snapped(Vector3.ONE * 0.01)), cap.height, cap.radius, deep, "on" if U.depth_on() else "off", "on" if U.exc_on() else "off", str((pl as CharacterBody3D).is_on_floor()), str(out), str(exc_hits)]


func summary() -> String:
	return "player %d (in the verdict zones %d, within 30 ticks of a probe put %d), other bodies %d" % [player, in_zone, near_put, other]
