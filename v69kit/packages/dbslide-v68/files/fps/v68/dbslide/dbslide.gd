## V68 DBSLIDE (dbslide_v68, 10 Dec 2026; thread "Fix Drawbridge landing lag and slide jitter"). Fiction: a video game.
## Costa 10 Dec (V68_2): landing the Drawbridge near the crash site in HOVER, legs out, a little forward speed, sliding on the ground: heavy lag, and the
## hull "freaking out".
## Cause (tests/v68dbslide/probe_dbslide.gd, cloud V68 tree): in HOVER the craft moves with craftproxy's 4-box stand-in (hoverproxy_v66 / bfheliproxy_v66).
##   Those boxes are cut from the whole hull's bounding box, so every one of them reaches down to the feet: the Drawbridge's belly box sits 1.1 m under
##   the real belly and its two wing boxes 4.3 m under the real wings (the box bottoms are at foot level over the whole 25 x 32 m footprint). On flat sand
##   that is hidden by the feet. On uneven ground (the crash site's scar and wreck, dunes) the craft rides on those phantom boxes with its legs in the air:
##   the gear rays find nothing (0-2 feet), so heli_tick's "sat on its gear" rule is off, W/S/A/D tilt the hull freely while the boxes scrape, and the
##   big boxes' slide over the 2 m height-map cells costs 10-48 ms a tick (bombardlag2's finding for FLIGHT; the HOVER path never got that fix).
## Fix (switch on, a hover aircraft, HOVER near the ground): the stand-in the HOVER tick slides is rebuilt from the real hull: the same 4 regions, but each
##   box's bottom and top come from the real pieces over that region (the Drawbridge's belly 0.89 m up, wings 1.58 m), plus one box per foot from the
##   foot pieces themselves. The feet carry the craft, so the gear rays see the ground and the on-gear rule holds; the big boxes stay off the height map.
##   FLIGHT keeps the old stand-in (crash detection untouched). Off = exactly as before.
## Part 2, ground settle (the jitter): a piloted hover craft had no ground reaction at all. With collective at or under neutral and one or two feet on a
##   slope, the hull stayed at whatever angle it had (level on a 10 deg dune = one foot down), was never "on its gear" (3 feet), so W/S/A/D still pitched
##   and rolled it into the ground and the stand-in's push-out fought the turn every tick. With the switch on: when any foot is within touch_m of the
##   ground and the collective is not lifting, the hull pivots about its lowest foot onto the plane under its feet at settle_dps (what gravity does to a
##   craft standing on one leg), and heli_tick's on-gear rule holds while it does (no pitch/roll from the stick, the slide is damped as on flat ground).
##   Space (lift) gives the stick back at once. Not an assist in the air: nothing happens until a foot is on the ground.
## Hooks: fps/actors/dropship/controller.gd cp66_make(), first line: DBSlideV68.pick(self) (swaps cp66_proxy between the two bodies by mode);
##        fps/v66/bfflight/flight.gd heli_tick(), after on_gear: on_gear = DBSlideV68.ground(c, s, dt, on_gear).
extends RefCounted

const PATH := "res://data/v68/dbslide.json"
const META_H := &"dbslide_v68_hover"
const META_F := &"dbslide_v68_flight"
const META_NO := &"dbslide_v68_none"

static var _data = null
static var _on := -1
## Tests only: a named defect a gauge must catch ("" = none). "oldshape" = the swap happens but the hover body is the old 4 boxes (the fix's shape removed).
static var control := ""
static var stats := {"picks_hover": 0, "picks_flight": 0, "built": 0, "skipped": 0, "ground_ticks": 0, "settle_ticks": 0}


static func data() -> Dictionary:
	if _data == null:
		var f := FileAccess.open(PATH, FileAccess.READ)
		var d = JSON.parse_string(f.get_as_text()) if f != null else null
		_data = d if d is Dictionary else {}
	return _data


static func on() -> bool:
	if _on < 0:
		var env := OS.get_environment("REACH_DBSLIDE_V68").to_lower()
		if env == "on":
			_on = 1
		elif env == "off":
			_on = 0
		else:
			_on = 1 if bool(((data().get("switches", {}) as Dictionary).get("dbslide_v68", false))) else 0
		if control == "":
			control = OS.get_environment("REACH_DBSLIDE_CONTROL")   # tests only
	return _on == 1


static func v(k: String, d):
	return (data().get("values", {}) as Dictionary).get(k, d)


static func _applies(c) -> bool:
	var ids: Array = v("ids", [])
	if not ids.is_empty() and not ids.has(String(c.get("actor_id"))):
		return false
	return bool(c.vg66_hp_air())


## controller.cp66_make(), first line. Puts the right body in cp66_proxy for this tick's mode. Off: nothing.
static func pick(c) -> void:
	if not on():
		return
	var cur = c.cp66_proxy
	var hb = c.get_meta(META_H) if c.has_meta(META_H) else null
	if _applies(c) and not c.has_meta(META_NO):
		if hb == null or not is_instance_valid(hb):
			hb = _build(c)
			if hb == null:
				c.set_meta(META_NO, true)
				stats.skipped = int(stats.skipped) + 1
				return
			c.set_meta(META_H, hb)
		if cur != hb:
			c.set_meta(META_F, cur)
			c.cp66_proxy = hb
			c.cp66_src = null
			stats.picks_hover = int(stats.picks_hover) + 1
	elif hb != null and cur == hb:
		var fb = c.get_meta(META_F) if c.has_meta(META_F) else null
		c.cp66_proxy = fb if (fb != null and is_instance_valid(fb)) else null   # null: cp66_make builds the old stand-in as before
		c.cp66_src = null
		stats.picks_flight = int(stats.picks_flight) + 1


static func _aabb(part) -> AABB:
	return part.transform * load("res://fps/v67/cphull/cphull.gd").aabb(part.shape)


## The hover stand-in: the old 4 regions with real bottoms and tops, plus a box per foot. null = this hull has no feet to stand on (old stand-in kept).
static func _build(c) -> CharacterBody3D:
	var gear: Array = c.gear
	if gear.is_empty():
		return null
	var foot_top := float(v("foot_top_m", 1.0))
	var reach := float(v("foot_reach_m", 2.0))
	var feet: Dictionary = {}   # gear index -> AABB
	var body: Array = []        # AABBs of the other pieces
	for part in c.parts:
		if part == null or part.shape == null:
			continue
		var ab: AABB = _aabb(part)
		var ctr := ab.get_center()
		var gi := -1
		var gd := reach
		for i in gear.size():
			var g: Vector3 = gear[i]
			var d := Vector2(ctr.x - g.x, ctr.z - g.z).length()
			if d <= gd:
				gd = d
				gi = i
		if ab.end.y <= foot_top and gi >= 0:
			feet[gi] = (feet[gi] as AABB).merge(ab) if feet.has(gi) else ab
		else:
			body.append(ab)
	if feet.size() < int(v("min_feet", 3)) or body.is_empty():
		return null
	var b: AABB = c.cp66_hull_box()
	var sz := b.size
	var ce := b.get_center()
	var regions := [
		[Vector3(sz.x * 0.6, sz.y * 0.7, sz.z * 0.25), ce + Vector3(0, 0, -sz.z * 0.375)],
		[Vector3(sz.x * 0.4, sz.y, sz.z * 0.7), ce],
		[Vector3(sz.x * 0.3, sz.y * 0.4, sz.z * 0.5), ce + Vector3(-sz.x * 0.35, -sz.y * 0.2, 0)],
		[Vector3(sz.x * 0.3, sz.y * 0.4, sz.z * 0.5), ce + Vector3(sz.x * 0.35, -sz.y * 0.2, 0)]]
	var boxes: Array = []   # [size, centre]
	for r in regions:
		var rs: Vector3 = r[0]
		var rc: Vector3 = r[1]
		if control == "oldshape":
			boxes.append([rs, rc])
			continue
		# the pieces that belong to this region: centre inside it by edge_m (a piece only grazing its edge, like the Drawbridge's side pods at the
		# wing root, would pull the whole wing box down to its own height); none inside: any piece overlapping it
		var lo := INF
		var hi := -INF
		var edge := float(v("edge_m", 0.5))
		for pass_i in 2:
			for ab in body:
				var a: AABB = ab
				if pass_i == 0:
					var cc := a.get_center()
					if absf(cc.x - rc.x) > rs.x * 0.5 - edge or absf(cc.z - rc.z) > rs.z * 0.5 - edge:
						continue
				elif a.end.x <= rc.x - rs.x * 0.5 or a.position.x >= rc.x + rs.x * 0.5 or a.end.z <= rc.z - rs.z * 0.5 or a.position.z >= rc.z + rs.z * 0.5:
					continue
				lo = minf(lo, a.position.y)
				hi = maxf(hi, a.end.y)
			if is_finite(lo):
				break
		lo = maxf(lo, rc.y - rs.y * 0.5)
		hi = minf(hi, rc.y + rs.y * 0.5)
		if not is_finite(lo) or not is_finite(hi) or hi - lo < 0.2:
			continue
		boxes.append([Vector3(rs.x, hi - lo, rs.z), Vector3(rc.x, (lo + hi) * 0.5, rc.z)])
	if control != "oldshape":
		var pad := float(v("foot_pad_m", 0.0))
		for gi in feet:
			var f: AABB = feet[gi]
			boxes.append([f.size + Vector3(pad, 0, pad), f.get_center()])
	var p := CharacterBody3D.new()
	p.name = "CraftProxyHoverV68"
	p.collision_layer = 0
	p.collision_mask = 1
	p.top_level = true
	p.motion_mode = c.motion_mode
	p.floor_max_angle = c.floor_max_angle
	var desc := []
	for bx in boxes:
		var cs := CollisionShape3D.new()
		var sh := BoxShape3D.new()
		sh.size = bx[0]
		cs.shape = sh
		cs.position = bx[1]
		p.add_child(cs)
		desc.append("%s@%s" % [str((bx[0] as Vector3).snapped(Vector3.ONE * 0.01)), str((bx[1] as Vector3).snapped(Vector3.ONE * 0.01))])
	c.add_child(p)
	p.add_collision_exception_with(c)
	c.add_collision_exception_with(p)
	for o in c.find_children("*", "CollisionObject3D", true, false):
		if o != p:
			p.add_collision_exception_with(o)
	stats.built = int(stats.built) + 1
	print("DBSLIDE_V68 hover stand-in for %s: %d boxes (%d feet) %s%s" % [String(c.get("actor_id")), boxes.size(), feet.size(), ", ".join(desc), (" control " + control) if control != "" else ""])
	return p


## heli_tick, after its on-gear test. Returns the on-gear answer the rest of the tick uses. Off (or control "nosettle"): on_gear unchanged.
static func ground(c, s: Dictionary, dt: float, on_gear: bool) -> bool:
	if not on() or control == "nosettle" or float(s.get("col", 0.0)) > 0.05 or bool(c.get("in_space")):
		return on_gear
	var ids: Array = v("ids", [])
	if not ids.is_empty() and not ids.has(String(c.get("actor_id"))):
		return on_gear
	var gear: Array = c.gear
	if gear.size() < 3:
		return on_gear
	var space: PhysicsDirectSpaceState3D = (c as Node3D).get_world_3d().direct_space_state
	var xf: Transform3D = (c as Node3D).global_transform
	var ex: Array[RID] = [c.get_rid()]
	var px = c.get("cp66_proxy")
	if px != null and is_instance_valid(px):
		ex.append((px as CollisionObject3D).get_rid())
	var hb = c.get_meta(META_H) if c.has_meta(META_H) else null
	if hb != null and is_instance_valid(hb):
		ex.append((hb as CollisionObject3D).get_rid())
	var foot_y := float(v("foot_y_m", 0.2))   # the gear points sit this far over the foot's sole
	var probe := float(v("probe_m", 12.0))
	var touch := float(v("touch_m", 0.45))   # feet this close count for the ground plane; the lowest must be within contact_m to stand
	var feet: Array = []   # [sole world point, ground point or null]
	var low_i := -1
	var low_d := INF
	var down := 0
	for i in gear.size():
		var sole: Vector3 = xf * ((gear[i] as Vector3) - Vector3(0, foot_y, 0))
		var h := space.intersect_ray(PhysicsRayQueryParameters3D.create(sole + Vector3.UP * 2.0, sole + Vector3.DOWN * probe, 1 | 4, ex))
		var gp = h.get("position", null)
		feet.append([sole, gp])
		if gp != null:
			var d: float = sole.y - (gp as Vector3).y
			if d < low_d:
				low_d = d
				low_i = i
			if d <= touch:
				down += 1
	if down == 0 or low_d > float(v("contact_m", 0.12)):
		# no foot on the ground: resting on something else (the hull on wreck debris, a rock)? Its last slide met a surface under it: it stands there
		# too (no lift, so the stick cannot lever it over), but there is no foot to pivot on, so nothing settles
		if control != "nobelly" and c.has_method("vg66_ncol"):
			for i in int(c.vg66_ncol()):
				var kc: KinematicCollision3D = c.vg66_col(i)
				if kc != null and kc.get_normal().y >= float(v("rest_normal_y", 0.7)) and (c.velocity as Vector3).y <= 0.05:
					stats.ground_ticks = int(stats.ground_ticks) + 1
					return true
		return on_gear   # nothing standing on the ground yet: the craft still flies (and comes down) as before
	stats.ground_ticks = int(stats.ground_ticks) + 1
	# the plane under the feet (heading kept), capped at max_slope_deg
	var pts: Array = []
	for f in feet:
		if f[1] != null:
			pts.append(f[1])
	var n := Vector3.UP
	if pts.size() >= 4:
		n = ((pts[3] as Vector3) - (pts[0] as Vector3)).cross((pts[2] as Vector3) - (pts[1] as Vector3))
	elif pts.size() == 3:
		n = ((pts[1] as Vector3) - (pts[0] as Vector3)).cross((pts[2] as Vector3) - (pts[0] as Vector3))
	if n.length() < 0.0001:
		n = Vector3.UP
	n = n.normalized()
	if n.y < 0.0:
		n = -n
	var cap := deg_to_rad(float(v("max_slope_deg", 30.0)))
	if n.angle_to(Vector3.UP) > cap:
		n = Vector3.UP.slerp(n, cap / n.angle_to(Vector3.UP)).normalized()
	var up: Vector3 = xf.basis.y.normalized()
	var ang := up.angle_to(n)
	if ang > deg_to_rad(0.2) and low_i >= 0:
		var axis := up.cross(n)
		if axis.length() > 0.000001:
			var step := minf(ang, deg_to_rad(float(v("settle_dps", 60.0))) * dt)
			var rot := Basis(axis.normalized(), step)
			var pivot: Vector3 = feet[low_i][0]
			var nxf := Transform3D((rot * xf.basis).orthonormalized(), pivot + rot * (xf.origin - pivot))
			if bool(c.pose_clear(nxf)):
				(c as Node3D).global_transform = nxf
			else:
				# the turn would push the hull into something (a wreck, a wall): turn about the centre instead, as far as it is clear
				var cxf := Transform3D((rot * xf.basis).orthonormalized(), xf.origin)
				if bool(c.pose_clear(cxf)):
					(c as Node3D).global_transform = cxf
			stats.settle_ticks = int(stats.settle_ticks) + 1
	return true
