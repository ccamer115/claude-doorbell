## Soldier hits (rebuild Step 6a, S2 soldier drawing and hits). Fiction: a video game; "hits" are hit points in a simulation.
## Replaces the ~10 layer-32 physics boxes per soldier (about 2,000 moving bodies at 200 soldiers) with a script test on the same boxes.
## Every physics query whose mask has the hit layer (32) goes through ray() or shape() here:
##   1. the world is asked first with the same query minus layer 32 (walls, hulls, ground, the player...);
##   2. the soldiers' boxes are tested only up to that world hit, so nothing is hit through a wall or a hull;
##   3. the nearer answer wins, in the same Dictionary shape intersect_ray gives (collider = the hit box node, with its metas).
## Same boxes, same poses (hitrig.gd still poses them once per tick), so the same shots hit the same zones.
extends RefCounted

const LAYER_HIT := 32
const REACH := 2.4          ## a soldier's boxes all sit within this of his body point (pos + 0.9 m up), seated or prone

static var _soldiers: Array = []      ## live registered soldiers (Node3D with .hitboxes)
static var stats := {"rays": 0, "box_tests": 0, "hits": 0, "shapes": 0, "shadow_rays": 0, "shadow_diff": 0}
## Test only (REACH_HITS_SHADOW=1, never set by a launch file): each soldier box also carries the old layer-32 physics box (Shadow_*
## child), and every ray asks both; any disagreement prints HITS-SHADOW-DIFF. The game always follows the new answer.
static var shadow := OS.get_environment("REACH_HITS_SHADOW") == "1"
static var shadow_of := {}   ## test only: box node rid id -> its shadow body rid


static func register(s: Node3D) -> void:
	if not _soldiers.has(s):
		_soldiers.append(s)


static func unregister(s: Node3D) -> void:
	_soldiers.erase(s)


static func count() -> int:
	return _soldiers.size()


## intersect_ray with soldier boxes. q is used as given (its mask is restored before returning).
static func ray(space: PhysicsDirectSpaceState3D, q: PhysicsRayQueryParameters3D) -> Dictionary:
	var mask := q.collision_mask
	if mask & LAYER_HIT == 0:
		return space.intersect_ray(q)
	stats.rays += 1
	q.collision_mask = mask & ~LAYER_HIT
	var world: Dictionary = space.intersect_ray(q)
	q.collision_mask = mask
	var a: Vector3 = q.from
	var seg: Vector3 = q.to - a
	var tmax := 1.0
	if not world.is_empty():
		var len2 := seg.length_squared()
		tmax = (world.position - a).dot(seg) / len2 if len2 > 0.0 else 0.0
	var best := _box_ray(a, seg, tmax, mask, q.exclude, q.hit_from_inside)
	if shadow:
		var lag := _box_ray(a, seg, tmax, mask, q.exclude, q.hit_from_inside, true)
		_shadow_check(space, q, world if lag.is_empty() else lag, best)
	if best.is_empty():
		return world
	stats.hits += 1
	return best


static func _shadow_check(space: PhysicsDirectSpaceState3D, q: PhysicsRayQueryParameters3D, got: Dictionary, live: Dictionary) -> void:
	stats.shadow_rays += 1
	if stats.shadow_rays % 500 == 0:
		print("HITS-SHADOW rays %d diff %d live_vs_lag %d" % [stats.shadow_rays, stats.shadow_diff, int(stats.get("shadow_live_diff", 0))])
	var ex: Array[RID] = q.exclude.duplicate()
	for rid in q.exclude:      # the shooter's own boxes are excluded by their node ids: exclude their shadow bodies too
		if shadow_of.has(rid.get_id()):
			ex.append(shadow_of[rid.get_id()])
	var q2 := PhysicsRayQueryParameters3D.create(q.from, q.to, q.collision_mask, ex)
	q2.hit_from_inside = q.hit_from_inside
	q2.collide_with_areas = q.collide_with_areas
	q2.collide_with_bodies = q.collide_with_bodies
	q2.hit_back_faces = q.hit_back_faces
	var old: Dictionary = space.intersect_ray(q2)
	var oc = old.get("collider")
	if oc != null and String((oc as Node).name).begins_with("Shadow_"):
		oc = (oc as Node).get_parent()
	var gc = got.get("collider")
	var same: bool = oc == gc
	if same and not old.is_empty() and (old.position as Vector3).distance_to(got.position) > 0.002:
		same = false
	if live.get("collider") != got.get("collider") or (not live.is_empty() and not got.is_empty() and (live.position as Vector3).distance_to(got.position) > 0.002):
		stats["shadow_live_diff"] = int(stats.get("shadow_live_diff", 0)) + 1   # live pose vs one-tick-old server pose (expected: the old boxes lag a tick)
	if not same:
		stats.shadow_diff += 1
		if stats.shadow_diff <= 40:
			print("HITS-SHADOW-DIFF #%d f%d old %s %s new %s %s from %s to %s mask %d ex %d" % [stats.shadow_diff, Engine.get_physics_frames(),
				str((oc as Node).name) if oc != null else "-", str(old.get("position", "-")), str((gc as Node).name) if gc != null else "-",
				str(got.get("position", "-")), str(q.from), str(q.to), q.collision_mask, q.exclude.size()])


## Recovery.ray-shaped helper.
static func ray_to(space: PhysicsDirectSpaceState3D, a: Vector3, b: Vector3, mask: int, exclude: Array[RID] = []) -> Dictionary:
	return ray(space, PhysicsRayQueryParameters3D.create(a, b, mask, exclude))


## Broadphase grid: soldiers by 2D cell, rebuilt once per physics tick (a bolt's short step then looks at a few cells, not every soldier).
const CELL := 8.0
const GRID_MAX_M := 48.0     ## rays shorter than this use the grid; longer ones walk the list (few: hitscan shots, aim rays)
const MOVE_MARGIN := 1.0     ## how far a soldier may have moved since the grid was built this tick
static var _g_frame := -1
static var _g_cells: Dictionary = {}


static func _grid_build() -> void:
	var f := Engine.get_physics_frames()
	if f == _g_frame:
		return
	_g_frame = f
	_g_cells.clear()
	var i := 0
	while i < _soldiers.size():
		var s = _soldiers[i]
		if not is_instance_valid(s):
			_soldiers.remove_at(i)
			continue
		i += 1
		if not (s as Node3D).is_inside_tree():
			continue
		var p: Vector3 = (s as Node3D).global_position
		var k := Vector2i(floori(p.x / CELL), floori(p.z / CELL))
		if _g_cells.has(k):
			(_g_cells[k] as Array).append(s)
		else:
			_g_cells[k] = [s]


static func _candidates(a: Vector3, b: Vector3) -> Array:
	if a.distance_to(b) > GRID_MAX_M:
		return _soldiers
	_grid_build()
	var r := REACH + MOVE_MARGIN
	var x0 := floori((minf(a.x, b.x) - r) / CELL)
	var x1 := floori((maxf(a.x, b.x) + r) / CELL)
	var z0 := floori((minf(a.z, b.z) - r) / CELL)
	var z1 := floori((maxf(a.z, b.z) + r) / CELL)
	var out: Array = []
	for x in range(x0, x1 + 1):
		for z in range(z0, z1 + 1):
			var c = _g_cells.get(Vector2i(x, z))
			if c != null:
				out.append_array(c)
	return out


static func _box_ray(a: Vector3, seg: Vector3, tmax: float, mask: int, exclude: Array, from_inside: bool, server_xf := false) -> Dictionary:
	var seg_len2 := seg.length_squared()
	if seg_len2 <= 0.0:
		return {}
	var best_t := tmax
	var best_box: Node3D = null
	var best_n := Vector3.ZERO
	var fill_t := tmax   # V70 HITFILL: nearest extra box, used only when no standard box is found (so a standard hit never changes)
	var fill_box: Node3D = null   # V70 HITFILL
	var fill_n := Vector3.ZERO   # V70 HITFILL
	var reach2 := (REACH + MOVE_MARGIN) * (REACH + MOVE_MARGIN)
	for s in _candidates(a, a + seg * tmax):
		if not is_instance_valid(s) or not (s as Node3D).is_inside_tree():
			continue
		# broadphase: the segment [0, best_t] against a sphere round the body point
		var c: Vector3 = (s as Node3D).global_position + Vector3(0.0, 0.9, 0.0)
		var t := clampf((c - a).dot(seg) / seg_len2, 0.0, best_t)
		if (a + seg * t).distance_squared_to(c) > reach2:
			continue
		for hb in s.hitboxes:
			if hb == null or not is_instance_valid(hb) or int(hb.collision_layer) & mask == 0:
				continue
			if best_box != null and hb.get("fill") == true:   # V70 HITFILL: a standard box already won; extra boxes can't matter
				continue   # V70 HITFILL
			if not exclude.is_empty() and exclude.has(hb.get_rid()):
				continue
			stats.box_tests += 1
			var xf: Transform3D = (hb as Node3D).global_transform
			if server_xf:   # shadow check only: where the physics server last put the old box
				xf = PhysicsServer3D.body_get_state((hb.get_meta("shadow_body") as CollisionObject3D).get_rid(), PhysicsServer3D.BODY_STATE_TRANSFORM)
			var inv := xf.affine_inverse()
			var o: Vector3 = inv * a
			var d: Vector3 = inv.basis * seg
			var h: Vector3 = hb.half
			var t0 := -INF
			var t1 := INF
			var ax0 := -1
			var miss := false
			for k in 3:
				if absf(d[k]) < 1e-12:
					if o[k] < -h[k] or o[k] > h[k]:
						miss = true
						break
					continue
				var inv_d := 1.0 / d[k]
				var ta := (-h[k] - o[k]) * inv_d
				var tb := (h[k] - o[k]) * inv_d
				if ta > tb:
					var sw := ta
					ta = tb
					tb = sw
				if ta > t0:
					t0 = ta
					ax0 = k
				t1 = minf(t1, tb)
				if t0 > t1:
					miss = true
					break
			if miss or t1 < 0.0:
				continue
			var th := t0
			var n := Vector3.ZERO
			if t0 < 0.0:      # the ray starts inside this box
				if not from_inside:
					continue
				th = 0.0
			else:
				var ln := Vector3.ZERO
				ln[ax0] = -signf(d[ax0])
				n = (inv.basis.transposed() * ln).normalized()
			if hb.get("fill") == true:   # V70 HITFILL
				if th < fill_t or (fill_box == null and th <= fill_t):   # V70 HITFILL
					fill_t = th   # V70 HITFILL
					fill_box = hb   # V70 HITFILL
					fill_n = n   # V70 HITFILL
				continue   # V70 HITFILL
			if th < best_t or (best_box == null and th <= best_t):
				best_t = th
				best_box = hb
				best_n = n
	if best_box == null and fill_box != null and tmax >= 1.0 and _fill_ahead(fill_box, a, seg, fill_t, mask, exclude, server_xf):   # V70 HITFILL
		fill_box = null   # V70 HITFILL: a standard box of the same soldier lies just past this step's end: a stepped shot reaches it next step, as it did with the switch off
	if best_box == null and fill_box != null:   # V70 HITFILL: nothing standard on the ray: the extra box takes it
		best_t = fill_t   # V70 HITFILL
		best_box = fill_box   # V70 HITFILL
		best_n = fill_n   # V70 HITFILL
	if best_box == null:
		return {}
	return {"position": a + seg * best_t, "normal": best_n, "collider": best_box, "collider_id": best_box.get_instance_id(),
		"rid": best_box.get_rid(), "shape": 0, "face_index": -1}


## V70 HITFILL: true when a standard box of the extra box's own soldier lies on the line past the segment's end, within FILL_LOOK_M
## (one body depth). A stepped projectile (bolt, round, grenade) casts short segments: without this it would stop on the extra box one
## step before the head or arm box behind it that it hits with the switch off. Hitscan rays end at max range, so the look-ahead is moot.
const FILL_LOOK_M := 2.5
const FILL_LOOK_PAD := 0.05   ## standard boxes count as this much bigger in the look-ahead: an arcing shot (grenade, shell) bends off the straight line
static func _fill_ahead(fb: Node3D, a: Vector3, seg: Vector3, t_from: float, mask: int, exclude: Array, server_xf: bool) -> bool:
	var s = fb.get_meta("m02_soldier", null)
	if s == null or not is_instance_valid(s):
		return false
	var t_to := 1.0 + FILL_LOOK_M / maxf(seg.length(), 1e-6)
	for hb in s.hitboxes:
		if hb == null or not is_instance_valid(hb) or hb.get("fill") == true or int(hb.collision_layer) & mask == 0:
			continue
		if not exclude.is_empty() and exclude.has(hb.get_rid()):
			continue
		var xf: Transform3D = (hb as Node3D).global_transform
		if server_xf:
			xf = PhysicsServer3D.body_get_state((hb.get_meta("shadow_body") as CollisionObject3D).get_rid(), PhysicsServer3D.BODY_STATE_TRANSFORM)
		var inv := xf.affine_inverse()
		var o: Vector3 = inv * a
		var d: Vector3 = inv.basis * seg
		var h: Vector3 = hb.half + Vector3.ONE * FILL_LOOK_PAD
		var t0 := -INF
		var t1 := INF
		var miss := false
		for k in 3:
			if absf(d[k]) < 1e-12:
				if o[k] < -h[k] or o[k] > h[k]:
					miss = true
					break
				continue
			var ta := (-h[k] - o[k]) / d[k]
			var tb := (h[k] - o[k]) / d[k]
			t0 = maxf(t0, minf(ta, tb))
			t1 = minf(t1, maxf(ta, tb))
			if t0 > t1:
				miss = true
				break
		if not miss and t1 >= maxf(t_from, 1.0) and t0 <= t_to:   # only past this step's end: inside it, a standard box on the ray already won
			return true
	return false


## intersect_shape with soldier boxes (sphere exact; box and capsule as their bounding box, SAT). World results first, then
## soldier boxes nearest first, max_results in all (the old query had the same cap over bodies and boxes together).
static func shape(space: PhysicsDirectSpaceState3D, q: PhysicsShapeQueryParameters3D, max_results: int = 32) -> Array[Dictionary]:
	var mask := q.collision_mask
	if mask & LAYER_HIT == 0:
		return space.intersect_shape(q, max_results)
	stats.shapes += 1
	q.collision_mask = mask & ~LAYER_HIT
	var out: Array[Dictionary] = space.intersect_shape(q, max_results)
	q.collision_mask = mask
	if out.size() >= max_results:
		return out
	var sh: Shape3D = q.shape
	var qx: Transform3D = q.transform
	var c: Vector3 = qx.origin
	var sphere_r := -1.0
	var qhalf := Vector3.ZERO
	if sh is SphereShape3D:
		sphere_r = (sh as SphereShape3D).radius + q.margin
	elif sh is BoxShape3D:
		qhalf = (sh as BoxShape3D).size * 0.5 + Vector3.ONE * q.margin
	elif sh is CapsuleShape3D:
		var cr: float = (sh as CapsuleShape3D).radius + q.margin
		qhalf = Vector3(cr, (sh as CapsuleShape3D).height * 0.5 + q.margin, cr)
	else:
		return out
	var bound := sphere_r if sphere_r >= 0.0 else qhalf.length()
	var found: Array = []
	for s in _soldiers:
		if not is_instance_valid(s) or not (s as Node3D).is_inside_tree():
			continue
		var bc: Vector3 = (s as Node3D).global_position + Vector3(0.0, 0.9, 0.0)
		if bc.distance_to(c) > bound + REACH:
			continue
		for hb in s.hitboxes:
			if hb == null or not is_instance_valid(hb) or int(hb.collision_layer) & mask == 0:
				continue
			if not q.exclude.is_empty() and q.exclude.has(hb.get_rid()):
				continue
			if hb.get("fill") == true:   # V70 HITFILL: blasts and shape tests see only the standard boxes, as before
				continue   # V70 HITFILL
			var xf: Transform3D = (hb as Node3D).global_transform
			var ok := false
			if sphere_r >= 0.0:
				var lc: Vector3 = xf.affine_inverse() * c
				var h: Vector3 = hb.half
				var cp := Vector3(clampf(lc.x, -h.x, h.x), clampf(lc.y, -h.y, h.y), clampf(lc.z, -h.z, h.z))
				ok = (xf * cp).distance_to(c) <= sphere_r
			else:
				ok = _obb_overlap(qx, qhalf, xf, hb.half)
			if ok:
				found.append([xf.origin.distance_squared_to(c), hb])
	found.sort_custom(func(x, y): return x[0] < y[0])
	for f in found:
		if out.size() >= max_results:
			break
		var hb2: Node3D = f[1]
		out.append({"collider": hb2, "collider_id": hb2.get_instance_id(), "rid": hb2.get_rid(), "shape": 0})
	return out


## Separating axis test between two oriented boxes (axes may be scaled: half sizes are in each box's own unscaled frame).
static func _obb_overlap(ax: Transform3D, ah: Vector3, bx: Transform3D, bh: Vector3) -> bool:
	var a_ax := [ax.basis.x, ax.basis.y, ax.basis.z]
	var b_ax := [bx.basis.x, bx.basis.y, bx.basis.z]
	var axes: Array = []
	for v in a_ax:
		axes.append(v)
	for v in b_ax:
		axes.append(v)
	for u in a_ax:
		for v in b_ax:
			var cr: Vector3 = (u as Vector3).cross(v)
			if cr.length_squared() > 1e-10:
				axes.append(cr)
	var dc: Vector3 = bx.origin - ax.origin
	for l in axes:
		var n: Vector3 = (l as Vector3).normalized()
		var ra := absf((a_ax[0] as Vector3).dot(n)) * ah.x + absf((a_ax[1] as Vector3).dot(n)) * ah.y + absf((a_ax[2] as Vector3).dot(n)) * ah.z
		var rb := absf((b_ax[0] as Vector3).dot(n)) * bh.x + absf((b_ax[1] as Vector3).dot(n)) * bh.y + absf((b_ax[2] as Vector3).dot(n)) * bh.z
		if absf(dc.dot(n)) > ra + rb:
			return false
	return true
