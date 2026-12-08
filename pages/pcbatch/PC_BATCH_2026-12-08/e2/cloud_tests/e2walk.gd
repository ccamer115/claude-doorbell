extends SceneTree
## EDGECAPS_V68 E2: walks through the Trebuchet E2 (model-only dump: 31 hull hulls layer 4, 71 walk pieces layer 512 with the ramp DOWN, 4 gear boxes)
## on a flat box ground, with the player's own tick (ptick.gd = controller.gd: no step-up, snap 0.5, 45 deg, r 0.35), standing 1.9 m at 4.5 m/s and
## crouched 1.15 m at 2.4 m/s; the real unstick with PT_REAL=1. Craft frame: front -Z, ramp to +Z. Fiction (a video game).
##   ROUTES  waypoint walks (markers of trebuchet_e2-collision.json): ground -> ramp -> bay -> cockpit door -> each station, and back; bay centre -> each
##           of the 16 troop seats and back. ok = within 0.25 m (flat) and 0.3 m (height) of every waypoint in time. A body that stops is probed in
##           8 directions for 0.5 s each: LOCKED = 6+ of 8 moved under 5 cm.
##   FAN     every start on a 0.4 m grid over the floors (bay, cockpit, ramp, the ground round the ramp toe) walks 1.5 s in 8 directions at once
##           (bodies on layer 0 do not meet); every distinct stop (5 cm) is then probed in 8 directions: LOCKED = 6+ dead.
## ABOARD (fps/v66/craftw1/aboard.gd, the game's rule): a body whose feet are over a walk piece's box (x, z within aboard_side_m 3.0 m beside it,
##   y from 0.2 m below to 2.1 m above it) gets a collision exception with the craft (the hull shell + gear), so it walks on the walk floor (512) only;
##   off the walk volume the shell is solid again. Applied every tick before the player tick; aboard=0 turns it off (the hull everywhere, a control).
##   godot --headless --fixed-fps 60 --path . --script res://tests/v68/edgecaps/e2walk.gd -- dump=<json> [mode=routes|fan|both] [h=1.9,1.15] [grid=0.4]
const EW = preload("res://tests/v68/edgecaps/edge_world.gd")
const PT = preload("res://tests/v68/edgecaps/ptick.gd")
const MASK := 1 | 4 | 512
const LIFT := 0.08
var bodies := {}
var a := {}
var hull: StaticBody3D = null
var boxes: Array[AABB] = []
var side_m := 3.0
var use_aboard := true
var n_aboard := 0

func _M(x: Array) -> Transform3D:
	return Transform3D(Vector3(x[0], x[1], x[2]), Vector3(x[3], x[4], x[5]), Vector3(x[6], x[7], x[8]), Vector3(x[9], x[10], x[11]))

func inside(feet: Vector3) -> bool:   # aboard.gd inside(): the craft stands at the origin, unturned
	for bb in boxes:
		if feet.x >= bb.position.x - side_m and feet.x <= bb.end.x + side_m and feet.z >= bb.position.z - side_m and feet.z <= bb.end.z + side_m \
				and feet.y >= bb.position.y - 0.2 and feet.y <= bb.end.y + 2.1:
			return true
	return false

func _aboard(b: CharacterBody3D) -> void:
	if hull == null or not use_aboard: return
	var on := inside(b.global_position)
	if on == bool(b.get_meta("aboard", false)): return
	b.set_meta("aboard", on)
	if on:
		b.add_collision_exception_with(hull)
		n_aboard += 1
	else:
		b.remove_collision_exception_with(hull)

func _ptick(b: CharacterBody3D, wish: Vector3, cs: CollisionShape3D) -> void:
	_aboard(b)
	PT.tick(b, wish, cs)

func _initialize() -> void:
	_run.call_deferred()

func _body(at: Vector3, h: float, layer := 0) -> Array:
	var b := PT.new_body()
	b.collision_layer = layer
	b.collision_mask = MASK
	b.floor_snap_length = 0.5
	b.floor_constant_speed = true
	b.platform_on_leave = CharacterBody3D.PLATFORM_ON_LEAVE_DO_NOTHING
	var cs := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.35
	cap.height = h
	cs.shape = cap
	cs.position.y = h / 2.0
	b.add_child(cs)
	root.add_child(b)
	b.global_position = at
	return [b, cs]

func _clear(p: Vector3, h: float) -> bool:
	var q := PhysicsShapeQueryParameters3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.35
	cap.height = h
	q.shape = cap
	q.collision_mask = MASK
	q.margin = 0.0
	q.transform = Transform3D(Basis.IDENTITY, p + Vector3(0, h / 2.0 + LIFT, 0))   # LIFT: a capsule over a 28 deg slope point dips 2.7 cm into it at 2 cm
	if hull != null and use_aboard and inside(p): q.exclude = [hull.get_rid()]
	return root.get_world_3d().direct_space_state.intersect_shape(q, 1).is_empty()

func _floor(x: float, z: float, ytop: float) -> Vector3:   # the first floor (normal up) below ytop
	var q := PhysicsRayQueryParameters3D.create(Vector3(x, ytop, z), Vector3(x, ytop - 3.0, z), MASK)
	if hull != null and use_aboard and inside(Vector3(x, ytop - 1.5, z)): q.exclude = [hull.get_rid()]
	var r := root.get_world_3d().direct_space_state.intersect_ray(q)
	if r.is_empty() or (r.normal as Vector3).y < 0.7: return Vector3(INF, INF, INF)
	return r.position

## the stop positions probed all at once: 8 bodies per stop, 30 ticks each
func _dead8_many(stops: Array, h: float, spd: float) -> Array:
	var bs := []
	for s in stops:
		for k8 in 8:
			var an := deg_to_rad(k8 * 45.0)
			var bc := _body(s, h)
			bs.append([bc[0], bc[1], Vector3(cos(an), 0, sin(an)) * spd, s])
	for k in 30:
		for e in bs: _ptick(e[0], e[2], e[1])
		await physics_frame
	var dead := []
	for i in stops.size():
		var d := 0
		for k8 in 8:
			var e: Array = bs[i * 8 + k8]
			if (e[0] as Node3D).global_position.distance_to(e[3]) < 0.05: d += 1
		dead.append(d)
	for e in bs: (e[0] as Node).queue_free()
	await physics_frame
	return dead

func _route(name: String, wps: Array, h: float, spd: float) -> Dictionary:
	var bc := _body(wps[0] + Vector3(0, LIFT, 0), h, 2)
	var b: CharacterBody3D = bc[0]
	for k in 6:
		_ptick(b, Vector3.ZERO, bc[1])
		await physics_frame
	var ok := true
	var stop := Vector3.INF
	var reached := 0
	for i in range(1, wps.size()):
		var to: Vector3 = wps[i]
		var lim := int((Vector2(to.x - b.global_position.x, to.z - b.global_position.z).length() / spd * 2.0 + 2.0) * 60.0)
		var last := b.global_position
		var still := 0
		var got := false
		for k in lim:
			var d := Vector3(to.x - b.global_position.x, 0, to.z - b.global_position.z)
			if d.length() < 0.25:
				got = true
				break
			_ptick(b, d.normalized() * spd, bc[1])
			await physics_frame
			if b.global_position.distance_to(last) < 0.002: still += 1
			else: still = 0
			last = b.global_position
			if still > 30: break
		if not got or absf(b.global_position.y - to.y) > 0.3:
			ok = false
			stop = b.global_position
			break
		reached += 1
	var end := b.global_position
	b.queue_free()
	await physics_frame
	var dead := 0
	if not ok:
		dead = (await _dead8_many([stop], h, spd))[0]
	return {"name": name, "ok": ok, "reached": reached, "legs": wps.size() - 1, "end": end, "dead": dead}

func _routes(h: float, spd: float) -> Array:
	var G := Vector3(0, 0, 11.0)
	var TOE := Vector3(0, 0.2, 8.6)
	var RTOP := Vector3(0, 4.0, -3.2)
	var CAB := Vector3(0, 4.0, -6.5)
	var WEDGE := Vector3(0, 4.0, -8.6)
	var DOOR := Vector3(0, 5.2, -11.8)
	var PIL := Vector3(0, 5.2, -12.95)
	var R := []
	R.append(["in: ground -> ramp -> bay -> cockpit door -> pilot seat front", [G, TOE, RTOP, CAB, WEDGE, DOOR, PIL]])
	R.append(["out: pilot seat front -> door -> bay -> ramp -> ground", [PIL, DOOR, WEDGE, CAB, RTOP, TOE, G]])
	R.append(["cockpit aisle: door -> between the side seats -> centre seat front -> door", [Vector3(0, 5.2, -11.5), Vector3(0, 5.2, -13.15), Vector3(0, 5.2, -11.5)]])
	for side in [-1.0, 1.0]:
		R.append(["ramp edge x %+.2f up and down" % (1.15 * side), [Vector3(1.15 * side, 0, 11.0), Vector3(1.15 * side, 0.2, 8.6), Vector3(1.15 * side, 4.0, -3.1), Vector3(1.15 * side, 0.2, 8.6), Vector3(1.15 * side, 0, 11.0)]])
		R.append(["bay x %+.1f end to end (beside the benches)" % (1.95 * side), [Vector3(0, 4.0, -4.0), Vector3(1.95 * side, 4.0, -4.0), Vector3(1.95 * side, 4.0, -10.45), Vector3(1.0 * side, 4.0, -10.45), Vector3(1.0 * side, 4.0, -4.0), Vector3(0, 4.0, -4.0)]])
	for z in [-3.55, -4.43, -5.31, -6.19, -7.07, -7.95, -8.83, -9.71]:
		for side in [-1.0, 1.0]:
			var x0: float = 0.0 if float(z) > -9.0 else 0.95 * float(side)   # the cockpit wedge (x +-0.7) starts at z -9.14
			R.append(["seat x %+.2f z %.2f" % [1.95 * side, z], [Vector3(x0, 4.0, z), Vector3(1.95 * side, 4.0, z), Vector3(x0, 4.0, z)]])
	var out := []
	for r in R:
		out.append(await _route(r[0], r[1], h, spd))
	return out

func _fan(h: float, spd: float, g: float) -> Dictionary:
	var regions := [["bay", -2.9, 2.9, -11.3, -3.0, 4.6], ["cockpit", -2.2, 2.2, -15.1, -11.5, 5.8], ["wedge", -0.6, 0.6, -11.5, -9.1, 5.8],
		["ramp", -1.3, 1.3, -2.9, 8.0, -1.0], ["toe+ground", -2.5, 2.5, 8.0, 11.0, 1.0]]
	var starts := []
	var per := {}
	for rg in regions:
		var n := 0
		var x: float = rg[1]
		while x <= float(rg[2]) + 1e-6:
			var z: float = rg[3]
			while z <= float(rg[4]) + 1e-6:
				var ytop: float = rg[5]
				if String(rg[0]) == "ramp": ytop = 0.15 + (8.14 - z) / 10.88 * 3.75 + 1.2
				var f := _floor(x, z, ytop)
				if f.x != INF and _clear(f, h):
					starts.append([String(rg[0]), f])
					n += 1
				z += g
			x += g
		per[rg[0]] = n
	var bs := []
	for s in starts:
		for k8 in 8:
			var an := deg_to_rad(k8 * 45.0 + 22.5 * float(int(s[1].x * 10.0) % 2))
			var bc := _body(s[1] + Vector3(0, LIFT, 0), h)
			bs.append([bc[0], bc[1], Vector3(cos(an), 0, sin(an)) * spd, s[0], s[1], rad_to_deg(an)])
	for k in 6:
		for e in bs: _ptick(e[0], Vector3.ZERO, e[1])
		await physics_frame
	for k in 90:
		for e in bs: _ptick(e[0], e[2], e[1])
		await physics_frame
	var stops := {}
	for e in bs:
		var p: Vector3 = (e[0] as Node3D).global_position
		var key := str(p.snapped(Vector3.ONE * 0.05))
		if not stops.has(key): stops[key] = [p, e[3], []]
		(stops[key][2] as Array).append("from %s at %.1f deg" % [str((e[4] as Vector3).snapped(Vector3.ONE * 0.01)), e[5]])
		(e[0] as Node).queue_free()
	await physics_frame
	var keys := stops.keys()
	var P := []
	for k in keys: P.append(stops[k][0])
	var locked := []
	var dead_all := []
	var i0 := 0
	while i0 < P.size():
		var chunk := P.slice(i0, mini(i0 + 300, P.size()))
		dead_all.append_array(await _dead8_many(chunk, h, spd))
		i0 += 300
	var hist := {}
	for i in P.size():
		var d: int = dead_all[i]
		hist[d] = int(hist.get(d, 0)) + 1
		if d >= 6: locked.append("%s %s (%d of 8 dead) walks: %s" % [stops[keys[i]][1], str((P[i] as Vector3).snapped(Vector3.ONE * 0.01)), d, "; ".join(PackedStringArray(stops[keys[i]][2]))])
	return {"starts": starts.size(), "per": per, "walks": bs.size(), "stops": P.size(), "hist": hist, "locked": locked}

## APPROACH (mode=approach at=x,y,z;x,y,z... h=): from 1.2 m away in 8 directions (start on the floor there, clear), walk in toward the pose for 2.5 s;
## a body that stops within 0.4 m of the pose is probed in 8 directions: LOCKED = 6+ dead. Also lists the walk pieces / hull parts touching the pose.
func _approach(at: Vector3, h: float, spd: float) -> Array:
	var stops := []
	var nstart := 0
	for k8 in 8:
		var an := deg_to_rad(k8 * 45.0)
		var p0 := at + Vector3(cos(an), 0, sin(an)) * 1.2
		var f := _floor(p0.x, p0.z, at.y + 1.0)
		if f.x == INF or not _clear(f, h): continue
		nstart += 1
		var bc := _body(f + Vector3(0, LIFT, 0), h, 2)
		for k in 6:
			_ptick(bc[0], Vector3.ZERO, bc[1])
			await physics_frame
		for k in 150:
			var d := Vector3(at.x - (bc[0] as Node3D).global_position.x, 0, at.z - (bc[0] as Node3D).global_position.z)
			if d.length() < 0.05: break
			_ptick(bc[0], d.normalized() * spd, bc[1])
			await physics_frame
		var e: Vector3 = (bc[0] as Node3D).global_position
		(bc[0] as Node).queue_free()
		await physics_frame
		if Vector2(e.x - at.x, e.z - at.z).length() < 0.4: stops.append(e)
	var dead := await _dead8_many(stops, h, spd) if stops.size() > 0 else []
	var locked := 0
	for d in dead:
		if int(d) >= 6: locked += 1
	var q := PhysicsShapeQueryParameters3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.37
	cap.height = h + 0.04
	q.shape = cap
	q.collision_mask = MASK
	q.transform = Transform3D(Basis.IDENTITY, at + Vector3(0, h / 2.0, 0))
	if hull != null and inside(at): q.exclude = [hull.get_rid()]
	var touch := []
	for r in root.get_world_3d().direct_space_state.intersect_shape(q, 16):
		var cs = (r.collider as CollisionObject3D).shape_owner_get_owner((r.collider as CollisionObject3D).shape_find_owner(int(r.shape)))
		touch.append(str(cs.get_meta("s", "?")) if cs != null else "?")
	return [nstart, stops.size(), locked, dead, touch]

func _run() -> void:
	for x in OS.get_cmdline_user_args():
		var kv := x.split("=", true, 1)
		if kv.size() == 2: a[kv[0]] = kv[1]
	var D = JSON.parse_string(FileAccess.get_file_as_string(String(a.get("dump", ""))))
	if not (D is Dictionary):
		push_error("E2WALK: cannot read dump=%s" % a.get("dump", ""))
		quit(2)
		return
	EW.build(root, D, MASK, bodies)
	use_aboard = String(a.get("aboard", "1")) != "0"
	for k in bodies:
		if bodies[k] is StaticBody3D and (bodies[k] as StaticBody3D).collision_layer == 4: hull = bodies[k]
	for rec in D.shapes:
		if int(rec.layer) == 512 and String(rec.type) == "convex":
			var X := _M(rec.body_xf) * _M(rec.shape_xf)
			var pts: Array = rec.points
			var bb := AABB(X * Vector3(pts[0], pts[1], pts[2]), Vector3.ZERO)
			for i in range(3, pts.size(), 3): bb = bb.expand(X * Vector3(pts[i], pts[i + 1], pts[i + 2]))
			boxes.append(bb)
	print("E2WALK hull %s, %d walk boxes, aboard %s (side %.1f m)" % ["found" if hull != null else "MISSING", boxes.size(), "on" if use_aboard else "OFF", side_m])
	for k in 3: await physics_frame
	var mode := String(a.get("mode", "both"))
	var hs := String(a.get("h", "1.9,1.15")).split(",")
	var t0 := Time.get_ticks_msec()
	var bad := 0
	var nfail := 0
	for hstr in hs:
		var h := float(hstr)
		var spd := 4.5 if h > 1.5 else 2.4
		if mode in ["routes", "both"]:
			var R := await _routes(h, spd)
			var nok := 0
			for r in R:
				if r.ok: nok += 1
				else:
					print("E2ROUTE h %.2f %s: STOPPED after %d of %d legs at %s, %d of 8 dead%s" % [h, r.name, r.reached, r.legs, str((r.end as Vector3).snapped(Vector3.ONE * 0.01)), r.dead, " -> LOCKED" if r.dead >= 6 else ""])
					if r.dead >= 6: bad += 1
			print("E2ROUTES h %.2f: %d of %d routes walked end to end" % [h, nok, R.size()])
			nfail += R.size() - nok
		if mode == "probe":   # debug: floor and clear at x,z pairs (ytop given)
			for ps in String(a.get("at", "")).split(";"):
				var c := ps.split(",")
				var f := _floor(float(c[0]), float(c[2]), float(c[1]))
				print("E2PROBE h %.2f x %s z %s ytop %s: floor %s clear %s inside %s" % [h, c[0], c[2], c[1], str(f), str(_clear(f, h)) if f.x != INF else "-", str(inside(Vector3(float(c[0]), float(c[1]) - 1.5, float(c[2]))))])
		if mode == "approach":
			for ps in String(a.get("at", "")).split(";"):
				var c := ps.split(",")
				var at := Vector3(float(c[0]), float(c[1]), float(c[2]))
				var r := await _approach(at, h, spd)
				print("E2APPROACH h %.2f at %s: %d starts, %d stopped at the pose, %d LOCKED (dead %s); touching dump shapes %s" % [h, str(at), r[0], r[1], r[2], str(r[3]), str(r[4])])
				bad += int(r[2])
		if mode in ["fan", "both"]:
			var F := await _fan(h, spd, float(a.get("grid", "0.4")))
			for l in F.locked: print("E2FAN h %.2f LOCKED %s" % [h, l])
			bad += (F.locked as Array).size()
			print("E2FAN h %.2f: %d starts %s, %d walks, %d distinct stops, dead-count histogram %s, %d LOCKED" % [h, F.starts, JSON.stringify(F.per), F.walks, F.stops, JSON.stringify(F.hist), (F.locked as Array).size()])
	print(PT.report("E2WALK"))
	print("E2WALK unstick set-downs all bodies (aboard bodies sit inside the shell, so ptick never counts them as clear): %d; aboard switches %d" % [PT.nudges + PT.start_nudges, n_aboard])
	print("E2WALK %s: %d locked, %d routes not walked end to end, set-downs %d; %.1f s" % ["PASS" if bad == 0 and nfail == 0 and PT.nudges + PT.start_nudges == 0 else "FAIL", bad, nfail, PT.nudges + PT.start_nudges, (Time.get_ticks_msec() - t0) / 1000.0])
	quit()
