## V68 BULLTRACK slopehug_v68: a tracked tank lies on a slope instead of hovering level above it. Fiction: a video game.
## Cause: _vd_springs (veh_climb_v58 + climb_v61) holds EVERY spring point `ride` above one common top = the highest ground under the footprint (and a slab
## swept down level from lo + reach, reach = 0.62 x 4.74 m = 2.9 m for the Bull, plus a step probe ahead). On a smooth dune slope the uphill end is that
## "top", so the whole tank sat at the uphill height, and the leveller (tilt toward world up) kept it flat: the downhill end floated by up to 2.9 m.
## On: fit a plane through the spring rays' ground hits. The plane is the ground: each point holds its own ride above its own hit, and the leveller aims
## at the plane's normal. A step is something standing above that PLANE (slab swept down along the normal), more than step_min_m: only then is the tank
## lifted over it, as climb_v61 did. Returns false (old springs run) with fewer than 3 hits.
extends RefCounted

const L := preload("res://fps/v68/bulltrack/loader.gd")
const V58 := preload("res://fps/v58/loader.gd")
const ClimbV61 := preload("res://fps/v61/veh/climb.gd")
const META_UP := "slopehug_up"
const META_F := "slopehug_frame"
static var calls := 0   ## gauge counters
static var steps := 0
static var dbg := false   ## gauge diag: print what the slab met


## the vehicle's own collision bodies and everything riding it (seated soldiers, the player): the slab sweeps down through the hull's own height
static func _own(veh: Node) -> Array:
	var out: Array = [veh.get_rid()]
	for c in veh.find_children("*", "CollisionObject3D", true, false):
		out.append((c as CollisionObject3D).get_rid())
	var g = veh.get("game")
	if g != null and g.get("player") is CollisionObject3D:
		out.append((g.player as CollisionObject3D).get_rid())
	return out


static func on_for(veh: Node) -> bool:
	if not L.flag("slopehug_v68"):
		return false
	if L.control() == "level":
		return false
	var ids: Array = L.value("actors", [])
	return String(veh.row.get("id", "")) in ids


static func springs(veh: RigidBody3D, space: PhysicsDirectSpaceState3D, g: float, kp: float, kd: float, throttle: float) -> bool:
	if not on_for(veh):
		return false
	var ride: float = float(veh.ride)
	var reach: float = float(veh._vd_climb_h)
	var pts: Array = veh.hover_pts
	var hits: Array = []
	for p in pts:
		var from: Vector3 = veh.to_global(p)
		var q := PhysicsRayQueryParameters3D.create(from, from + Vector3.DOWN * (ride * 2.4 + reach), 1, [veh.get_rid()])
		var h := space.intersect_ray(q)
		if h.is_empty():
			continue
		hits.append({"from": from, "at": h.position as Vector3})
	if hits.size() < 3:
		return false
	# least-squares plane y = cy + b (x - cx) + c (z - cz)
	var cx := 0.0
	var cy := 0.0
	var cz := 0.0
	for e in hits:
		cx += (e.at as Vector3).x
		cy += (e.at as Vector3).y
		cz += (e.at as Vector3).z
	var nh := float(hits.size())
	cx /= nh
	cy /= nh
	cz /= nh
	var sxx := 0.0
	var sxz := 0.0
	var szz := 0.0
	var sxy := 0.0
	var szy := 0.0
	for e in hits:
		var a: Vector3 = e.at
		var dx: float = a.x - cx
		var dz: float = a.z - cz
		var dy: float = a.y - cy
		sxx += dx * dx
		sxz += dx * dz
		szz += dz * dz
		sxy += dx * dy
		szy += dz * dy
	var det: float = sxx * szz - sxz * sxz
	if absf(det) < 1e-4:
		return false
	var b: float = (sxy * szz - szy * sxz) / det
	var c: float = (szy * sxx - sxy * sxz) / det
	var n := Vector3(-b, 1.0, -c).normalized()
	var max_t: float = deg_to_rad(float(L.value("max_slope_deg", 35.0)))
	if n.angle_to(Vector3.UP) > max_t:
		var axis: Vector3 = Vector3.UP.cross(n).normalized()
		n = Vector3.UP.rotated(axis, max_t)
	calls += 1
	# the leveller's target follows the plane's normal
	var dt: float = veh.get_physics_process_delta_time()
	var up_prev: Vector3 = veh.get_meta(META_UP, Vector3.UP)
	if int(veh.get_meta(META_F, -10)) < Engine.get_physics_frames() - 5:
		up_prev = veh.global_basis.y
	var up: Vector3 = _toward(up_prev, n, 1.0 - exp(-float(L.value("up_rate", 6.0)) * dt))   # v4: slerp needs unit vectors (the body basis drifts off unit length: "axis must be normalized" in Costa's V68_2 log)
	veh.set_meta(META_UP, up)
	veh.set_meta(META_F, Engine.get_physics_frames())
	# a step standing above the plane: the footprint slab swept down along the normal from reach above the plane
	var top_rel := 0.0
	var vfn: float = veh.linear_velocity.dot(-veh.global_basis.z)
	var sg := 0.0
	if absf(throttle) > 0.05:
		sg = signf(throttle)
	elif absf(vfn) > 0.5:
		sg = signf(vfn)
	var look: float = (float(V58.value("vehdrive", "climb_look", 0.6)) + absf(vfn) * float(V58.value("vehdrive", "climb_look_s", 0.45))) if sg != 0.0 else 0.0
	var fp: AABB = veh.foot_aabb
	if reach > 0.0 and fp.size != Vector3.ZERO:
		var fb: Vector3 = -veh.global_basis.z
		var f: Vector3 = fb - n * fb.dot(n)
		f = f.normalized() if f.length_squared() > 1e-6 else Vector3.FORWARD
		var zax: Vector3 = -f
		var xax: Vector3 = n.cross(zax).normalized()
		var basis := Basis(xax, n, zax)
		var slab := BoxShape3D.new()
		slab.size = Vector3(fp.size.x * 0.92, 0.04, fp.size.z + look)
		var mid: Vector3 = fp.get_center()
		var cw: Vector3 = veh.to_global(Vector3(mid.x, 0.0, mid.z - sg * look * 0.5))
		var py: float = cy + b * (cw.x - cx) + c * (cw.z - cz)
		var start: Vector3 = Vector3(cw.x, py, cw.z) + n * (reach + 0.06)
		var qs := PhysicsShapeQueryParameters3D.new()
		qs.shape = slab
		qs.transform = Transform3D(basis, start)
		qs.motion = -n * (reach + 0.04)
		qs.collision_mask = 1
		qs.exclude = _own(veh)
		var res: Array = space.cast_motion(qs)
		if res.size() >= 2 and float(res[1]) < 1.0 and not (float(res[0]) <= 0.0 and float(res[1]) <= 0.0):
			var h_step: float = (reach + 0.06) - float(res[1]) * (reach + 0.04)
			if dbg:
				qs.transform = Transform3D(basis, start - n * (float(res[1]) * (reach + 0.04) + 0.01))
				var ri: Dictionary = space.get_rest_info(qs)
				print("SLOPEHUG step %.2f hit %s at %s" % [h_step, str(instance_from_id(int(ri.get("collider_id", 0)))) if not ri.is_empty() else "-", str(ri.get("point", "-"))])
			if h_step > float(L.value("step_min_m", 0.35)):
				var clear: float = ClimbV61.clear() if bool(veh._vd_climb_v61) else float(V58.value("vehdrive", "climb_clear", 0.12))
				top_rel = h_step + clear
				steps += 1
	# the hull's own boxes reach to the band's bottom: tilted on a slope their ends touch the sand and the friction held the tank to 0.3 m/s on 11 deg (cloud BT-DRIVE). A little clearance that grows with the tilt.
	var slope_extra: float = clampf(rad_to_deg(n.angle_to(Vector3.UP)) / 10.0, 0.0, 1.0) * float(L.value("slope_clear_m", 0.2))
	veh.hover_grounded = hits.size()
	veh.vd_climb_lift = top_rel
	veh.vd_ahead = -INF
	var npts := float(pts.size())
	for e in hits:
		var from: Vector3 = e.from
		var at: Vector3 = e.at
		var d: float = from.y - at.y
		var r_i: float = at.y - (cy + b * (at.x - cx) + c * (at.z - cz))   # this point's ground above the plane
		var want: float = ride + slope_extra + maxf(0.0, top_rel - r_i)
		var r: Vector3 = from - veh.global_position
		var vpt: Vector3 = veh.linear_velocity + veh.angular_velocity.cross(r)
		var fz: float = maxf(0.0, g + kp * (want - d) - kd * vpt.y) * veh.mass / npts
		veh.apply_force(Vector3.UP * fz, r)
	return true


## v4: unit-safe step from a toward b by t (both normalized first; a zero or NaN input falls back to world up)
static func _toward(a: Vector3, b: Vector3, t: float) -> Vector3:
	a = a.normalized() if a.length_squared() > 1e-8 and a.is_finite() else Vector3.UP
	b = b.normalized() if b.length_squared() > 1e-8 and b.is_finite() else Vector3.UP
	var r: Vector3 = a.lerp(b, clampf(t, 0.0, 1.0))
	return r.normalized() if r.length_squared() > 1e-8 else b


## the leveller's target: the fitted ground normal while slopehug ran this or the last few steps, else world up
static func up(veh: Node) -> Vector3:
	if not veh.has_meta(META_F) or int(veh.get_meta(META_F)) < Engine.get_physics_frames() - 2:
		return Vector3.UP
	return veh.get_meta(META_UP, Vector3.UP)
