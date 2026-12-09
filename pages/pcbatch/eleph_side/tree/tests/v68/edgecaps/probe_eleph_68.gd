extends SceneTree
## EDGECAPS_V68 Elephant probe (Claude2, 8 Dec 2026). Fiction: a video game. Test code only.
## The M313 Elephant (data/v65/vehicles/elephant.json; hull colliders = the 64 convex pieces of vdmg01_r2_collision/M313_Elephant_R5d_COLLISION.glb,
## layer 4; the player meets them directly, there is no aboard rule) locks a player on the sand beside its tracks: each track unit's drawn outer face
## has an upright ridge under the unit's slanted +z end, and a body that walks in there stops dead (cloud lab, caps off: 100 confirmed lock poses,
## 60 of them reached by walking, at ground 0; 102 / 54 at -0.15; 97 / 45 at +0.03).
## edgecaps_v68 (data/v68/edgecaps/vehicles_v68.json through edgecaps.gd vehicle_caps(v), ONE hook line in fps/v58/vehicle_v58.gd _build_colliders
## after toewedge_v66's line): one walk-only body EdgeCapV68Walk (layer 512, mask 0) under the vehicle, excepted from it, with 47 shapes: a skirt per
## track unit (its plan footprint below 1.55 m clipped to the outer 0.14 m, outer face on the unit's outermost plane, <= 6 mm proud, sand to 0.40 m),
## fills in the 0.47 m gaps between units of a run (narrower than the 0.70 m body), the bay strut's foot fill, true cylinders (the strut's edge and
## the -x hull wall's inner rear upright edge r 0.04), and (v3) a block at each of the 8 open track ends filling the 0.26 m recess under the upper
## cover's overhang, a head-height bridge in each middle recess, and a panel 2.5 cm proud of each lowered ramp plate's side. Each entry needs its
## collider pieces (boxes, 5 mm) found exactly once, else it is refused.
## FULL ADDENDUM 1 (8 Dec, Claude1 15:28Z): the two aft jamb collider pieces (COLLISION_AftJamb*Combined) reached 1.66 m at their rear inner corner,
## 0.63 m below the drawn plate underside (2.30 m) behind the rear track ends: standing bodies were pushed head-first under them (set-downs) and locked
## at their low edge (that edge had the r 0.02 cylinders SideEdge4/3). The loader now swaps both pieces for copies clipped at y 2.30 ("replace";
## same node, the vehicle's own layer 4) and the SideEdge cylinders are gone. The drawn rear pillars (with their 3 cm back plates) and the posts, which
## have no collider in the model, get walk-only convex copies on the drawn faces; each pillar and plate goes down to the sand (the slot under the pillar's
## foot, 0.99 m, is lower than a crouched body) with true cylinders r 0.05 on the pillar's 4 bevelled upright edges and the plate's 2 square ends, and each post's collider starts at
## 1.30, 0.19 m below the drawn post (a standing head met the drawn 1.49 m edge at ride -0.15; a crouched body still passes under). The hull walls'
## outer rear upright edges, now reachable under the plate, get true cylinders r 0.04: 47 shapes + 2 pieces swapped.
## Mode bare (headless, any machine; cloud 4.5 min on, 8 min off): a box ground, the Elephant stand-in (tests/v68/edgecaps/eleph_standin.gd: the tree's REAL
## collider glb built as _build_colliders builds it) + the REAL toewedge.gd build + the REAL edgecaps.gd vehicle_caps (the hook line's own call),
## and bodies running the player's tick (tests/v68/edgecaps/ptick.gd = controller.gd: r 0.35, standing 1.9 m at 4.5 m/s, crouched 1.15 m at
## 2.4 m/s, no step-up, snap 0.5, 45 deg) with the REAL unstick (PT_REAL=1). The model frame is the world frame (see the stand-in).
## Checks:
##   HOOK    the tree's fps/v58/vehicle_v58.gd has the hook line right after toewedge_v66's line (as tools/hook_vehicle_v58.py --check)
##   CAPS    on: EdgeCapV68Walk under the vehicle with every cap of the file (47), every "replace" of the file done (2), none refused, the toe wedge
##           built (1); off: no EdgeCapV68Walk
##   JAMB    (ADD1) the two aft jamb pieces (found by their boxes before the loader ran): lowest point 2.30 m (1 mm) on; off they stay at 1.66 / 1.67
##   POSTS   (ADD1, ground 0) standing bodies walk at each drawn rear pillar and post from 1.8 m in 16 directions (crouched too at the pillars; a
##           crouched body passes under a post, bottom 1.49 m); a body whose capsule axis gets within 0.40 m of the drawn shape (plan outline, bottom up) touched it, within
##           0.30 m went into it. PASS: each of the 4 touched at least once, none went in. Off: bodies walk into them
##   REFUSE  (on) a 2nd stand-in, 500 m away, with the collider piece the first entry needs moved 1 cm: every entry that needs that piece is refused
##           by name, the others are still added (a rebuilt collision model never takes stale caps)
##   WALKIN  at 3 ride heights (ground top at y 0, -0.15, +0.03; ground= to pick), for every lock pose the cloud lab confirmed (caps off and caps on,
##           tests/v68/edgecaps/eleph_lockposes.json): walk-ins from 1.2 m in 8 directions toward the pose (2.5 s); a body that stops within 0.4 m
##           is probed in 8 directions for 0.5 s: dead = moved under 5 cm, LOCKED = 6 or more dead
##   ENDS    (v3) the same walk-ins at 224 spots per ride height off the 8 open track ends (0.45 m off each end, x 6.9..9.65 m out, and beside the
##           outer face; standing and crouched; the "ends" lists in the pose file). The lab's spots never reached the ends: caps off, these find
##           12 / 1 / 10 locks (ground 0 / -0.15 / +0.03), every open end. Set-downs here print as a finding (standing bodies pushed head-first under
##           a hull side piece's sloped underside, lower than a standing body, behind the rear track ends: caps off too), not in the verdict
##   REAR    (ADD1) walk-ins (as WALKIN) at every spot a body fits on a 0.3 m grid round both rear corners (|x| 6.0..9.6, z -14.4..-11.4),
##           standing and crouched, at each ride height: under the clipped jambs, round the pillars and posts, behind the rear track ends
##   ROUTES  (ground 0) standing and crouched: sand -> ramp -> bay and back, onto the bay platform, both stairs to the bow deck and back, both bay
##           sides, the lanes beside the platform, a graze along each track row's outer face (touching it) and a loop round the hull.
##           RISER ADDENDUM (9 Dec, Claude1 6252677284): ANY route that does not arrive fails the row (LOCKED = 6+ of 8 dead at its stop, STOPPED =
##           it can still move); before, only a lock failed it and the riser stop printed as a finding
##   RISER   (RISER ADDENDUM) the walk-only wedge PlatformRiserWedge (vehicles_v68.json) up the 0.11 m bay -> platform riser (the controller has no
##           step-up): route 14 ("platform: bay -> onto the platform") must arrive, standing and crouched, and a body set at the route's old stop
##           (0, 1.48, -2.02) must have 0 of 8 directions dead. Red: redwedge=1 (the wedge's shape taken off the walk body right after the
##           build; CAPS still counts it) -> route 14 stops, ROUTES and RISER fail
##   SIDESTEPS (SIDE ADDENDUM, Claude1 02:44Z 9 Dec) routes 15-30: legs over the platform's other 0.11 m steps (both sides x +-4.465 at z 0.5 / 4.0 /
##           7.5 up, one down, the rear and bow corners on the diagonal; the bow-end face z 9.115 at x -3 / 0 / +3 up, one down). Every leg must arrive
##           and bodies at the 9 old stops (wedges off) must have 0 of 8 directions dead, standing and crouched. Wedges: PlatformStepWedges
##           (vehicles_v68.json, walk-only, 7 shapes). Red: redside=1 (those 7 shapes taken off after the build) -> the side and bow legs stop again
##   UNSTICK fps/v61/veh/unstick.gd set-downs during all of it: 0 (ADD1: the ENDS and REAR walk-ins count too; v3 printed ENDS set-downs as a finding)
## PASS (switch on): HOOK present, CAPS 47 of 47 + 2 swapped, REFUSE ok, JAMB 2.30, POSTS ok, WALKIN, ENDS and REAR 0 LOCKED at each ground,
## ROUTES 0 LOCKED, set-downs 0 (everywhere).
## RED (switch off): CAPS 0 -> FAIL, WALKIN LOCKED 77 / 95 / 85, ENDS LOCKED 12 / 1 / 10, a route LOCKED (cloud, this probe).
##   godot --headless --fixed-fps 60 --path <tree> --script res://tests/v68/edgecaps/probe_eleph_68.gd -- [ground=0,-0.15,0.03]   (PT_REAL=1 set by the .bat)
## Lines: ELEDGE68 HOOK ..., ELEDGE68 CAPS ..., ELEDGE68 REFUSE ..., ELEDGE68 WALKIN ..., ELEDGE68 ENDS ..., ELEDGE68 ROUTE ..., ELEDGE68 ROUTES ..., ELEDGE68: <verdict>
const PT = preload("res://tests/v68/edgecaps/ptick.gd")
const EC := preload("res://fps/v68/edgecaps/edgecaps.gd")
const TW := preload("res://fps/v66/elephantfix/toewedge.gd")
const SI := preload("res://tests/v68/edgecaps/eleph_standin.gd")
const COL := "res://assets/official/UNSC/vehicles/n21_final_2026-11-24/elephant/vdmg01_r2_collision/M313_Elephant_R5d_COLLISION.glb"
const VEHGD := "res://fps/v58/vehicle_v58.gd"
const VEHJ := "res://data/v68/edgecaps/vehicles_v68.json"
const POSES := "res://tests/v68/edgecaps/eleph_lockposes.json"
const ANCHOR := 'load("res://fps/v66/elephantfix/toewedge.gd").build(self)'
const HOOKTXT := 'load("res://fps/v68/edgecaps/edgecaps.gd").vehicle_caps(self)'
const MASK := 1 | 4 | 512
const LIFT := 0.08
const JAMBS := [[[-8.628, 1.659, -12.956], [-6.603, 7.868, -3.331]], [[6.636, 1.668, -13.012], [8.66, 7.843, -3.367]]]   # ADD1: the aft jamb pieces, glTF frame
## ADD1 POSTS: the drawn rear pillars and posts: name, plan box x0 x1 z0 z1, bottom y, plan outline (x, z pairs) (model frame; M313_Elephant_R5d.glb:
## the pillar is a box with 5 cm chamfered upright edges; its 3 cm back plate, y 1.59..2.79, is left out)
const DRAWN := [["pillar -x", -6.85, -6.08, -13.50, -12.80, 0.99, [-6.80, -12.80, -6.13, -12.80, -6.08, -12.85, -6.08, -13.45, -6.13, -13.50, -6.80, -13.50, -6.85, -13.45, -6.85, -12.85]],
	["pillar +x", 6.08, 6.85, -13.50, -12.80, 0.99, [6.80, -12.80, 6.13, -12.80, 6.08, -12.85, 6.08, -13.45, 6.13, -13.50, 6.80, -13.50, 6.85, -13.45, 6.85, -12.85]],
	["post -x", -6.25, -6.16, -12.29, -12.11, 1.49, [-6.25, -12.29, -6.16, -12.29, -6.16, -12.11, -6.25, -12.11]],
	["post +x", 6.16, 6.25, -12.29, -12.11, 1.49, [6.16, -12.29, 6.25, -12.29, 6.25, -12.11, 6.16, -12.11]]]
var a := {}
var ground: StaticBody3D = null


func _initialize() -> void:
	_run.call_deferred()


func _body(at: Vector3, h: float) -> Array:
	var b := PT.new_body()
	b.collision_layer = 2   # bodies on layer 2 do not meet each other (mask 1|4|512)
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
	q.transform = Transform3D(Basis.IDENTITY, p + Vector3(0, h / 2.0 + LIFT, 0))
	return root.get_world_3d().direct_space_state.intersect_shape(q, 1).is_empty()


func _floor(x: float, z: float, ytop: float) -> Vector3:   # the first floor (normal up) below ytop
	var q := PhysicsRayQueryParameters3D.create(Vector3(x, ytop, z), Vector3(x, ytop - 3.0, z), MASK)
	var r := root.get_world_3d().direct_space_state.intersect_ray(q)
	if r.is_empty() or (r.normal as Vector3).y < 0.7:
		return Vector3.INF
	return r.position


## the stops probed all at once: 8 fresh bodies per stop, 30 ticks each; returns the dead counts
func _dead8_many(stops: Array, hs: Array) -> Array:
	var bs := []
	for i in stops.size():
		var h: float = hs[i]
		var spd := 4.5 if h > 1.5 else 2.4
		for k8 in 8:
			var an := deg_to_rad(k8 * 45.0)
			var bc := _body(stops[i], h)
			bs.append([bc[0], bc[1], Vector3(cos(an), 0, sin(an)) * spd, stops[i]])
	for k in 30:
		for e in bs:
			PT.tick(e[0], e[2], e[1])
		await physics_frame
	var dead := []
	for i in stops.size():
		var d := 0
		for k8 in 8:
			var e: Array = bs[i * 8 + k8]
			if (e[0] as Node3D).global_position.distance_to(e[3]) < 0.05:
				d += 1
		dead.append(d)
	for e in bs:
		(e[0] as Node).queue_free()
	await physics_frame
	return dead


## WALKIN: every pose, 8 walk-ins from 1.2 m at once (bodies do not meet), 150 ticks; stops within 0.4 m of their pose are probed
func _walkin(poses: Array) -> Dictionary:
	var bs := []
	for pi in poses.size():
		var p: Array = poses[pi]
		var at := Vector3(float(p[0]), float(p[1]), float(p[2]))
		var h := float(p[3])
		for k8 in 8:
			var an := deg_to_rad(k8 * 45.0)
			var p0 := at + Vector3(cos(an), 0, sin(an)) * 1.2
			var f := _floor(p0.x, p0.z, at.y + 1.0)
			if f.x == INF or not _clear(f, h):
				continue
			var bc := _body(f + Vector3(0, LIFT, 0), h)
			bs.append([bc[0], bc[1], at, h, 4.5 if h > 1.5 else 2.4, pi])
	for k in 6:
		for e in bs:
			PT.tick(e[0], Vector3.ZERO, e[1])
		await physics_frame
	for k in 150:
		for e in bs:
			var b: CharacterBody3D = e[0]
			var d := Vector3((e[2] as Vector3).x - b.global_position.x, 0, (e[2] as Vector3).z - b.global_position.z)
			PT.tick(b, d.normalized() * float(e[4]) if d.length() >= 0.05 else Vector3.ZERO, e[1])
		await physics_frame
	var stops := []
	var hs := []
	var who := []
	for e in bs:
		var q: Vector3 = (e[0] as Node3D).global_position
		if Vector2(q.x - (e[2] as Vector3).x, q.z - (e[2] as Vector3).z).length() < 0.4:
			stops.append(q)
			hs.append(e[3])
			who.append(e[5])
		(e[0] as Node).queue_free()
	await physics_frame
	var dead := []
	var i0 := 0
	while i0 < stops.size():
		dead.append_array(await _dead8_many(stops.slice(i0, mini(i0 + 300, stops.size())), hs.slice(i0, mini(i0 + 300, stops.size()))))
		i0 += 300
	var locked := []
	var lposes := {}
	for i in stops.size():
		if int(dead[i]) >= 6 and String(a.get("dbg", "0")) == "1":
			await _touch8(stops[i], hs[i])
		if int(dead[i]) >= 6:
			locked.append("%s h %.2f (%d of 8 dead), pose %s" % [str((stops[i] as Vector3).snapped(Vector3.ONE * 0.01)), hs[i], dead[i], str(poses[who[i]])])
			lposes[who[i]] = true
	return {"walkins": bs.size(), "stops": stops.size(), "locked": locked, "poses_locked": lposes.size()}


## dbg=1: for a LOCKED stop, 8 fresh bodies walk 30 ticks; prints how far each moved and the shapes it touched on its last tick
func _touch8(stop: Vector3, h: float) -> void:
	var spd := 4.5 if h > 1.5 else 2.4
	var bs := []
	for k8 in 8:
		var an := deg_to_rad(k8 * 45.0)
		var bc := _body(stop, h)
		bs.append([bc[0], bc[1], Vector3(cos(an), 0, sin(an)) * spd])
	for k in 30:
		for e in bs:
			PT.tick(e[0], e[2], e[1])
		await physics_frame
	for k8 in 8:
		var b: CharacterBody3D = bs[k8][0]
		var tl := []
		for ci in b.get_slide_collision_count():
			var kc: KinematicCollision3D = b.get_slide_collision(ci)
			var co = kc.get_collider()
			var own = co.shape_owner_get_owner(co.shape_find_owner(kc.get_collider_shape_index())) if co is CollisionObject3D else null
			var ts := "%s n%s at %s" % [own.name if own else str(co), str(kc.get_normal().snapped(Vector3.ONE * 0.1)), str(kc.get_position().snapped(Vector3.ONE * 0.05))]
			if not tl.has(ts):
				tl.append(ts)
		print("ELEDGE68 DBG stop %s h %.2f dir %d: moved %.2f, touch %s" % [str(stop.snapped(Vector3.ONE * 0.01)), h, k8 * 45, b.global_position.distance_to(stop), str(tl)])
	for e in bs:
		(e[0] as Node).queue_free()
	await physics_frame


func _rawcz(pts: PackedVector3Array) -> float:   # SIDE ADDENDUM: a cap's centre z in the file's frame (its own points)
	var lo := INF
	var hi := -INF
	for p in pts:
		lo = minf(lo, p.z)
		hi = maxf(hi, p.z)
	return (lo + hi) / 2.0


func _route(name: String, wps: Array, h: float) -> Dictionary:
	var spd := 4.5 if h > 1.5 else 2.4
	var bc := _body(wps[0] + Vector3(0, LIFT, 0), h)
	var b: CharacterBody3D = bc[0]
	for k in 6:
		PT.tick(b, Vector3.ZERO, bc[1])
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
			PT.tick(b, d.normalized() * spd, bc[1])
			await physics_frame
			if b.global_position.distance_to(last) < 0.002:
				still += 1
			else:
				still = 0
			last = b.global_position
			if still > 30:
				break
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
		dead = (await _dead8_many([stop], [h]))[0]
	return {"name": name, "ok": ok, "reached": reached, "legs": wps.size() - 1, "end": end, "dead": dead}


func _routes(h: float) -> Array:   # the cloud lab's routes (elewalk.gd), model frame: aft ramp toward -Z, bow +Z
	var G := Vector3(0, 0, -17.5)
	var TOE := Vector3(0, 0.15, -14.7)
	var RTOP := Vector3(0, 1.48, -10.3)
	var BAY := Vector3(0, 1.48, -5.0)
	var R := []
	R.append(["in: sand -> ramp toe -> ramp -> bay -> platform edge", [G, TOE, RTOP, BAY, Vector3(0, 1.48, -2.3)]])
	R.append(["out: platform edge -> bay -> ramp -> sand", [Vector3(0, 1.48, -2.3), BAY, RTOP, TOE, G]])
	R.append(["platform: bay -> onto the platform (0.11 m riser)", [Vector3(0, 1.48, -2.6), Vector3(0, 1.59, 0.0), Vector3(0, 1.59, 4.0)]])
	for side in [-1.0, 1.0]:
		var x: float = 5.58 * float(side)
		R.append(["stairs x %+.2f: bay -> stair foot -> gallery -> upper flight -> bow deck" % x, [Vector3(0, 1.48, -8.5), Vector3(x, 1.48, -9.95),
			Vector3(x, 5.95, -3.0), Vector3(x, 5.95, 2.5), Vector3(x, 8.19, 6.6), Vector3(4.0 * side, 8.19, 7.2)]])
		R.append(["stairs x %+.2f: bow deck -> down to the bay" % x, [Vector3(4.0 * side, 8.19, 7.2), Vector3(x, 8.19, 6.6), Vector3(x, 5.95, 2.5),
			Vector3(x, 5.95, -3.0), Vector3(x, 1.48, -9.95), Vector3(0, 1.48, -8.5)]])
		R.append(["bay side x %+.1f end to end" % (5.4 * side), [Vector3(0, 1.48, -2.5), Vector3(5.4 * side, 1.48, -2.5), Vector3(5.4 * side, 1.48, 8.4), Vector3(5.4 * side, 1.48, -2.5)]])
		R.append(["bay front lane x %+.2f between the platform and the strut / hull side" % (4.9 * side), [Vector3(5.4 * side, 1.48, 8.4), Vector3(4.9 * side, 1.48, 8.4), Vector3(4.9 * side, 1.48, 9.8), Vector3(4.9 * side, 1.48, 8.4)]])
		R.append(["graze: sand along the track row's outer face x %+.2f (touching) and back" % (9.43 * side), [Vector3(9.43 * side, 0, -13.0), Vector3(9.43 * side, 0, 13.0), Vector3(9.43 * side, 0, -13.0)]])
	R.append(["round the hull on the sand", [Vector3(-10.3, 0, -17.0), Vector3(-10.3, 0, 15.5), Vector3(10.3, 0, 15.5), Vector3(10.3, 0, -17.0), Vector3(-10.3, 0, -17.0)]])
	# SIDE ADDENDUM (Claude1 02:44Z 9 Dec: "measure first"): legs over the platform's other 0.11 m steps, each its own route (routes 15-30):
	# both sides (x +-4.465, z -1.765..9.115, the 1.73 m floor strips beside them) and the bow-end face (z 9.115, the 0.8 m strip in front of it)
	for side in [-1.0, 1.0]:
		for z in [0.5, 4.0, 7.5]:
			R.append(["side step x %+.2f: strip -> up onto the platform at z %.1f" % [4.465 * side, z], [Vector3(5.3 * side, 1.48, z), Vector3(3.6 * side, 1.59, z), Vector3(2.0 * side, 1.59, z)]])
		R.append(["side step x %+.2f: platform -> down onto the strip at z 2.0" % (4.465 * side), [Vector3(3.6 * side, 1.59, 2.0), Vector3(5.3 * side, 1.48, 2.0)]])
		R.append(["side step x %+.2f: rear corner, strip -> up onto the platform on the diagonal" % (4.465 * side), [Vector3(5.3 * side, 1.48, -2.6), Vector3(3.6 * side, 1.59, -0.9), Vector3(2.0 * side, 1.59, 0.7)]])
		R.append(["side step x %+.2f: bow corner, bow strip -> up onto the platform on the diagonal" % (4.465 * side), [Vector3(4.9 * side, 1.48, 9.7), Vector3(3.6 * side, 1.59, 8.4), Vector3(2.0 * side, 1.59, 6.8)]])
	for x in [-3.0, 0.0, 3.0]:
		R.append(["bow step z 9.12: bow strip -> up onto the platform at x %+.1f" % x, [Vector3(x, 1.48, 9.6), Vector3(x, 1.59, 7.9), Vector3(x, 1.59, 6.0)]])
	R.append(["bow step z 9.12: platform -> down onto the bow strip at x +0.0", [Vector3(0, 1.59, 7.9), Vector3(0, 1.48, 9.6)]])
	var out := []
	for r in R:
		out.append(await _route(r[0], r[1], h))
	return out


func _rectdist(p: Vector3, r: Array) -> float:   # ADD1: plan distance from p to the drawn outline r[6] (x, z pairs; 0 inside)
	var q := Vector2(p.x, p.z)
	var poly := PackedVector2Array()
	var o: Array = r[6]
	for i in o.size() / 2:
		poly.append(Vector2(float(o[i * 2]), float(o[i * 2 + 1])))
	if Geometry2D.is_point_in_polygon(q, poly):
		return 0.0
	var best := INF
	for i in poly.size():
		best = minf(best, q.distance_to(Geometry2D.get_closest_point_to_segment(q, poly[i], poly[(i + 1) % poly.size()])))
	return best


## ADD1 POSTS: bodies walk at each drawn pillar / post (all at once, 150 ticks); per object: [walk-ins, touched (< 0.40 m), went in (< 0.30 m), closest];
## distance = from the capsule's axis segment to the drawn box
func _posts(g: float) -> Array:
	var bs := []
	for oi in DRAWN.size():
		var r: Array = DRAWN[oi]
		var c := Vector3((float(r[1]) + float(r[2])) / 2.0, g, (float(r[3]) + float(r[4])) / 2.0)
		for h in ([1.9, 1.15] if String(r[0]).begins_with("pillar") else [1.9]):
			for k16 in 16:
				var an := deg_to_rad(k16 * 22.5)
				var p0 := c + Vector3(cos(an), 0, sin(an)) * 1.8
				var f := _floor(p0.x, p0.z, g + 1.0)
				if f.x == INF or not _clear(f, h):
					continue
				var bc := _body(f + Vector3(0, LIFT, 0), h)
				bs.append([bc[0], bc[1], c, h, oi, 9.0])
	for k in 6:
		for e in bs:
			PT.tick(e[0], Vector3.ZERO, e[1])
		await physics_frame
	for k in 150:
		for e in bs:
			var b: CharacterBody3D = e[0]
			var d := Vector3((e[2] as Vector3).x - b.global_position.x, 0, (e[2] as Vector3).z - b.global_position.z)
			PT.tick(b, d.normalized() * (4.5 if float(e[3]) > 1.5 else 2.4) if d.length() >= 0.05 else Vector3.ZERO, e[1])
		await physics_frame
		for e in bs:   # the capsule's axis segment to the drawn box (plan rect, bottom y up): a crouched head may tuck under a pillar's foot (0.99 m)
			var q: Vector3 = (e[0] as Node3D).global_position
			var dy := maxf(0.0, float(DRAWN[int(e[4])][5]) - (q.y + float(e[3]) - 0.35))
			e[5] = minf(float(e[5]), sqrt(pow(_rectdist(q, DRAWN[int(e[4])]), 2.0) + dy * dy))
	var out := []
	for oi in DRAWN.size():
		out.append([0, 0, 0, 9.0])
	for e in bs:
		var o: Array = out[int(e[4])]
		o[0] += 1
		if float(e[5]) < 0.40:
			o[1] += 1
		if float(e[5]) < 0.30:
			o[2] += 1
		o[3] = minf(float(o[3]), float(e[5]))
		(e[0] as Node).queue_free()
	await physics_frame
	return out


## ADD1 REAR: the spots a body fits on a 0.3 m grid round both rear corners, standing and crouched, as WALKIN poses [x, y, z, h]
func _rear_spots(g: float) -> Array:
	var out := []
	for t in [-1.0, 1.0]:
		for ix in 13:
			for iz in 11:
				var x: float = t * (6.0 + 0.3 * ix)
				var z := -14.4 + 0.3 * iz
				var f := _floor(x, z, g + 1.0)
				if f.x == INF:
					continue
				for h in [1.9, 1.15]:
					if _clear(f, h):
						out.append([f.x, f.y, f.z, h])
	return out


## ADD1 JAMB: the aft jamb pieces' lowest points (vehicle frame y = world y: the stand-in turns about y only), found by their boxes in cb
func _jamb_low(v: Node, cb: Array) -> Array:
	var out := []
	for bx in JAMBS:
		var w := _want(v, bx)
		var hit: CollisionShape3D = null
		for c in cb:
			if (c[0] as AABB).position.distance_to(w.position) < 0.005 and (c[0] as AABB).end.distance_to(w.end) < 0.005:
				hit = c[1]
		if hit == null:
			out.append(INF)
			continue
		var lo := INF
		for p in (hit.shape as ConvexPolygonShape3D).points:
			lo = minf(lo, (hit.transform * p).y)
		out.append(lo)
	return out


## a stand-in Elephant at `at`, turned PI (model frame = world frame at the origin); returns [node, Col count]
func _standin(at: Vector3) -> Array:
	var s := StaticBody3D.new()
	s.set_script(SI)
	s.name = "V58_elephant_standin"
	root.add_child(s)
	s.global_transform = Transform3D(Basis(Vector3.UP, PI), at)
	var n: int = s.build_cols(COL)
	return [s, n]


## the vehicle's own convex collider pieces as vehicle-frame AABBs (as vehicle_caps reads them), with their nodes
func _col_boxes(v: Node) -> Array:
	var out := []
	for c in v.get_children():
		if c is CollisionShape3D and (c as CollisionShape3D).shape is ConvexPolygonShape3D:
			var pts: PackedVector3Array = ((c as CollisionShape3D).shape as ConvexPolygonShape3D).points
			if pts.is_empty():
				continue
			var cx: Transform3D = (c as CollisionShape3D).transform
			var bb := AABB(cx * pts[0], Vector3.ZERO)
			for p in pts:
				bb = bb.expand(cx * p)
			out.append([bb, c])
	return out


func _want(v: Node, bx: Array) -> AABB:
	var lo := Vector3(float(bx[0][0]), float(bx[0][1]), float(bx[0][2]))
	return (v.astra as Node3D).transform * AABB(lo, Vector3(float(bx[1][0]), float(bx[1][1]), float(bx[1][2])) - lo)


func _hook() -> String:
	if not FileAccess.file_exists(VEHGD):
		return "MISSING (%s not in the tree)" % VEHGD
	var L := FileAccess.get_file_as_string(VEHGD).split("\n")
	var anc := []
	var hk := []
	for i in L.size():
		if L[i].contains(ANCHOR):
			anc.append(i)
		if L[i].contains(HOOKTXT):
			hk.append(i)
	if anc.size() != 1 or hk.size() > 1:
		return "BAD (anchor found %d times, hook %d times)" % [anc.size(), hk.size()]
	if hk.size() == 1 and hk[0] == anc[0] + 1:
		return "present"
	return "BAD (hook not right after the anchor)" if hk.size() == 1 else "absent"


func _run() -> void:
	for x in OS.get_cmdline_user_args():
		var kv := x.split("=", true, 1)
		if kv.size() == 2:
			a[kv[0]] = kv[1]
	var t0 := Time.get_ticks_msec()
	var on := EC.on()
	var VJ = JSON.parse_string(FileAccess.get_file_as_string(VEHJ)) if FileAccess.file_exists(VEHJ) else null
	var entries: Array = (VJ.vehicles.elephant as Array) if VJ is Dictionary and VJ.get("vehicles") is Dictionary and (VJ.vehicles as Dictionary).has("elephant") else []
	var file_caps := 0
	var file_rep := 0
	for e in entries:
		file_caps += (e.get("caps", []) as Array).size()
		if e.get("replace") is Dictionary:
			file_rep += 1
	# ground: a box, top at y 0 (moved per ride height)
	ground = StaticBody3D.new()
	ground.collision_layer = 1
	ground.collision_mask = 0
	var gcs := CollisionShape3D.new()
	var gb := BoxShape3D.new()
	gb.size = Vector3(120, 2, 120)
	gcs.shape = gb
	gcs.position.y = -1.0
	ground.add_child(gcs)
	root.add_child(ground)
	# HOOK
	var hook := _hook()
	print("ELEDGE68 HOOK: %s (%s line after toewedge_v66's in _build_colliders)" % [hook, VEHGD])
	# the stand-in, then the two lines of _build_colliders
	var sv := _standin(Vector3.ZERO)
	var v: StaticBody3D = sv[0]
	var r0 := EC.refused.size()
	var cb0 := _col_boxes(v)   # ADD1: the pieces as built (the jambs are found by these boxes)
	var rep0: int = EC.vehicle_replaced
	var nt: int = TW.build(v)
	var nc: int = EC.vehicle_caps(v)
	var nrep: int = EC.vehicle_replaced - rep0
	var wb := v.get_node_or_null("EdgeCapV68Walk")
	var caps_ok: bool
	if on:
		caps_ok = nc == file_caps and file_caps > 0 and nrep == file_rep and wb != null and wb.get_child_count() == nc and EC.refused.size() == r0 \
			and (wb as StaticBody3D).collision_layer == 512 and (wb as StaticBody3D).collision_mask == 0
	else:
		caps_ok = false   # the red: the switch off adds nothing
	print("ELEDGE68 CAPS: hull pieces %d (Col), toe wedge %d, edgecaps vehicle_caps added %d of the file's %d (EdgeCapV68Walk %s), swapped %d of the file's %d, refused %s, edgecaps_v68 %s -> %s" % [
		sv[1], nt, nc, file_caps, ("%d shapes, layer %d, mask %d" % [wb.get_child_count(), (wb as StaticBody3D).collision_layer, (wb as StaticBody3D).collision_mask]) if wb != null else "none",
		nrep, file_rep, str(EC.refused.slice(r0)), "on" if on else "off", "PASS" if caps_ok else ("FAIL (the red: nothing added)" if not on and nc == 0 else "FAIL")])
	# RISER red (redwedge=1): the riser wedge's shape taken off the walk body right after the build (everything else as with the switch on)
	if String(a.get("redwedge", "0")) == "1" and wb != null:
		var gone := 0
		for c in wb.get_children():
			if c is CollisionShape3D and (c as CollisionShape3D).shape is ConvexPolygonShape3D:
				var wpts: PackedVector3Array = ((c as CollisionShape3D).shape as ConvexPolygonShape3D).points
				var wbb := AABB(wpts[0], Vector3.ZERO)
				for p in wpts:
					wbb = wbb.expand(p)
				wbb = (c as CollisionShape3D).transform * wbb
				if absf(wbb.size.x - 8.93) < 0.002 and absf(wbb.size.y - 0.115) < 0.002 and absf(wbb.size.z - 0.35) < 0.002 and _rawcz(wpts) < 0.0:   # SIDE: the rear one only (the bow wedge has its size)
					wb.remove_child(c)
					c.free()
					gone += 1
		print("ELEDGE68 REDWEDGE: the riser wedge taken off the walk body after the build: %d shape(s) (the red: route 14 must stop again)" % gone)
	# SIDE red (redside=1): the 7 PlatformStepWedges shapes (2 sides, bow end, 4 corners) taken off the walk body right after the build
	if String(a.get("redside", "0")) == "1" and wb != null:
		var gone2 := 0
		for c in wb.get_children():
			if c is CollisionShape3D and (c as CollisionShape3D).shape is ConvexPolygonShape3D:
				var spts: PackedVector3Array = ((c as CollisionShape3D).shape as ConvexPolygonShape3D).points
				var sbb := AABB(spts[0], Vector3.ZERO)
				for p in spts:
					sbb = sbb.expand(p)
				var fz := _rawcz(spts)   # the file's frame (the shape's own points; the node's transform turns them)
				sbb = (c as CollisionShape3D).transform * sbb
				if absf(sbb.size.y - 0.115) > 0.002 or absf(sbb.position.y - 1.475) > 0.002:
					continue
				var is_side := absf(sbb.size.x - 0.35) < 0.002 and absf(sbb.size.z - 10.88) < 0.002
				var is_bow := absf(sbb.size.x - 8.93) < 0.002 and absf(sbb.size.z - 0.35) < 0.002 and fz > 0.0
				var is_corner := absf(sbb.size.x - 0.35) < 0.002 and absf(sbb.size.z - 0.35) < 0.002
				if is_side or is_bow or is_corner:
					wb.remove_child(c)
					c.free()
					gone2 += 1
		print("ELEDGE68 REDSIDE: the side / bow / corner wedges taken off the walk body after the build: %d shape(s) (the red: the side and bow legs must stop again)" % gone2)
	# JAMB (ADD1): the aft jamb pieces' lowest points
	var jl := _jamb_low(v, cb0)
	var jamb_ok: bool = absf(float(jl[0]) - 2.30) <= 0.001 and absf(float(jl[1]) - 2.30) <= 0.001
	print("ELEDGE68 JAMB: aft jamb pieces' lowest point -x %.3f m, +x %.3f m (drawn plate underside 2.30) -> %s" % [jl[0], jl[1], "PASS" if jamb_ok else "FAIL"])
	# REFUSE (on): a 2nd stand-in with the first entry's first needed piece moved 1 cm
	var refuse := "n/a (switch off)"
	if on and entries.size() > 0:
		var s2 := _standin(Vector3(500, 0, 500))
		var v2: StaticBody3D = s2[0]
		var cb := _col_boxes(v2)
		var want0 := _want(v2, entries[0].needs[0])
		var moved: CollisionShape3D = null
		for c in cb:
			if (c[0] as AABB).position.distance_to(want0.position) < 0.005 and (c[0] as AABB).end.distance_to(want0.end) < 0.005:
				moved = c[1]
		var expect := []
		var expect_n := 0
		for e in entries:
			var hit := false
			for bx in e.get("needs", []):
				var w := _want(v2, bx)
				if w.position.distance_to(want0.position) < 0.005 and w.end.distance_to(want0.end) < 0.005:
					hit = true
			if hit:
				expect.append("elephant:" + String(e.name))
			else:
				expect_n += (e.get("caps", []) as Array).size()
		if moved != null:
			moved.transform.origin += Vector3(0.01, 0, 0)
		var r1 := EC.refused.size()
		var n2: int = EC.vehicle_caps(v2)
		var got: Array = EC.refused.slice(r1)
		var rok: bool = moved != null and got == expect and n2 == expect_n
		refuse = "%s: moved %s 1 cm; refused %s (expected %s), still added %d (expected %d)" % ["ok" if rok else "FAIL", moved.name if moved else "NOTHING (no piece matched)", str(got), str(expect), n2, expect_n]
		v2.queue_free()
		await physics_frame
	print("ELEDGE68 REFUSE: " + refuse)
	for k in 3:
		await physics_frame
	# WALKIN at each ride height
	var P = JSON.parse_string(FileAccess.get_file_as_string(POSES)) if FileAccess.file_exists(POSES) else null
	var gl := String(a.get("ground", "0,-0.15,0.03")).split(",")
	var wl_total := 0
	var wl_line := []
	var el_total := 0      # ENDS locks (in the verdict)
	var el_line := []
	var ends_sd := 0       # unstick set-downs during ENDS (ADD1: in the verdict)
	var rear_sd := 0       # ADD1: unstick set-downs during REAR
	var rl_total := 0      # ADD1: REAR locks
	var rr_line := []
	for gs in gl:
		var g := float(gs)
		ground.position.y = g
		for k in 3:
			await physics_frame
		var key := gs if P is Dictionary and (P.grounds as Dictionary).has(gs) else ""
		if key == "":
			print("ELEDGE68 WALKIN ground %s: no lab poses for this ground (skipped)" % gs)
			continue
		var poses: Array = (P.grounds[key].off as Array) + (P.grounds[key].on as Array)
		var W := await _walkin(poses)
		for l in W.locked:
			print("ELEDGE68 WALKIN ground %+.2f LOCKED %s" % [g, l])
		print("ELEDGE68 WALKIN ground %+.2f: %d lab lock poses (%d caps-off, %d caps-on), %d walk-ins, %d stopped at their pose, %d LOCKED (%d poses)" % [
			g, poses.size(), (P.grounds[key].off as Array).size(), (P.grounds[key].on as Array).size(), W.walkins, W.stops, (W.locked as Array).size(), W.poses_locked])
		wl_total += (W.locked as Array).size()
		wl_line.append("%+.2f: %d" % [g, (W.locked as Array).size()])
		# ENDS: walk-ins at the open track ends (both rows: front, rear and the two ends facing the middle recess), standing and crouched
		if (P.grounds[key] as Dictionary).has("ends") and String(a.get("ends", "1")) == "1":
			var n0: int = PT.nudges + PT.start_nudges
			var EW := await _walkin(P.grounds[key].ends as Array)
			var ens: int = PT.nudges + PT.start_nudges - n0
			ends_sd += ens
			for l in EW.locked:
				print("ELEDGE68 ENDS ground %+.2f LOCKED %s" % [g, l])
			var nk := []
			for k2 in PT.where:
				if String(k2).begins_with("NUDGE"):
					nk.append("%s x%d" % [k2, PT.where[k2]])
			print("ELEDGE68 ENDS ground %+.2f: %d spots at the open track ends, %d walk-ins, %d stopped at their spot, %d LOCKED (%d spots); unstick set-downs %d %s" % [
				g, (P.grounds[key].ends as Array).size(), EW.walkins, EW.stops, (EW.locked as Array).size(), EW.poses_locked, ens,
				("(all set-downs so far: %s)" % str(nk)) if ens > 0 else ""])
			el_total += (EW.locked as Array).size()
			el_line.append("%+.2f: %d" % [g, (EW.locked as Array).size()])
		# REAR (ADD1): the grid round both rear corners
		if String(a.get("rear", "1")) == "1":
			var rs := _rear_spots(g)
			var n1: int = PT.nudges + PT.start_nudges
			var RW := await _walkin(rs)
			var rns: int = PT.nudges + PT.start_nudges - n1
			rear_sd += rns
			for l in RW.locked:
				print("ELEDGE68 REAR ground %+.2f LOCKED %s" % [g, l])
			var nk2 := []
			for k2 in PT.where:
				if String(k2).begins_with("NUDGE"):
					nk2.append("%s x%d" % [k2, PT.where[k2]])
			print("ELEDGE68 REAR ground %+.2f: %d spots round the rear corners, %d walk-ins, %d stopped at their spot, %d LOCKED (%d spots); unstick set-downs %d %s" % [
				g, rs.size(), RW.walkins, RW.stops, (RW.locked as Array).size(), RW.poses_locked, rns, ("(all set-downs so far: %s)" % str(nk2)) if rns > 0 else ""])
			rl_total += (RW.locked as Array).size()
			rr_line.append("%+.2f: %d" % [g, (RW.locked as Array).size()])
	# ROUTES at ground 0
	ground.position.y = 0.0
	for k in 3:
		await physics_frame
	# POSTS (ADD1) at ground 0
	var posts_ok := true
	var posts_sd := 0
	var pline := []
	if String(a.get("posts", "1")) == "1":
		var n3: int = PT.nudges + PT.start_nudges
		var PO := await _posts(0.0)
		posts_sd = PT.nudges + PT.start_nudges - n3   # RISER ADDENDUM: the POSTS walk-ins' own set-down count (the cloud saw 1 at the -x pillar's west face with ADD1's file too)
		var pk := []
		for k2 in PT.where:
			if String(k2).begins_with("NUDGE"):
				pk.append("%s x%d" % [k2, PT.where[k2]])
		if posts_sd > 0:
			print("ELEDGE68 POSTS set-downs %d (all set-downs so far: %s)" % [posts_sd, str(pk)])
		for oi in DRAWN.size():
			var o: Array = PO[oi]
			pline.append("%s %d/%d in (touched %d)" % [DRAWN[oi][0], o[2], o[0], o[1]])
			if int(o[1]) == 0 or int(o[2]) > 0:
				posts_ok = false
			print("ELEDGE68 POSTS %s: %d walk-ins, %d touched it (within 0.40 m), %d went into it (within 0.30 m), closest %.2f m" % [DRAWN[oi][0], o[0], o[1], o[2], o[3]])
		print("ELEDGE68 POSTS: %s -> %s" % [", ".join(PackedStringArray(pline)), "PASS" if posts_ok else "FAIL"])
	else:
		posts_ok = false
		pline.append("not run")
	var rl := 0
	var rstop := 0
	var rline := []
	var riser_ok := true
	var riser_line := []
	var side_line := []
	var side_ok := true
	if String(a.get("routes", "1")) == "1":
		for hstr in ["1.9", "1.15"]:
			var h := float(hstr)
			var R := await _routes(h)
			var nok := 0
			for r in R:
				if r.ok:
					nok += 1
				else:
					print("ELEDGE68 ROUTE h %.2f %s: stopped after %d of %d legs at %s, %d of 8 dead%s" % [h, r.name, r.reached, r.legs, str((r.end as Vector3).snapped(Vector3.ONE * 0.01)), r.dead, " -> LOCKED (fails ROUTES)" if r.dead >= 6 else " -> STOPPED (fails ROUTES: every route must arrive)"])
					if r.dead >= 6:
						rl += 1
					else:
						rstop += 1
			rline.append("%s %d of %d" % ["standing" if h > 1.5 else "crouched", nok, R.size()])
			for r in R:   # RISER: route 14 arrives, and a body at its old stop (the riser's foot) can move every way
				if String(r.name).contains("0.11 m riser"):
					var rd := -1
					if r.ok:
						rd = (await _dead8_many([Vector3(0, 1.48, -2.02)], [h]))[0]
					if not r.ok or rd != 0:
						riser_ok = false
					riser_line.append("%s %s%s" % ["standing" if h > 1.5 else "crouched", "arrived" if r.ok else "STOPPED", (", %d of 8 dead at the old stop" % rd) if rd >= 0 else ""])
					print("ELEDGE68 RISER h %.2f: route 14 %s%s -> %s" % [h, "arrived" if r.ok else "stopped at %s" % str((r.end as Vector3).snapped(Vector3.ONE * 0.01)),
						(", a body at its old stop (0, 1.48, -2.02): %d of 8 directions dead" % rd) if rd >= 0 else "", "ok" if r.ok and rd == 0 else "FAIL"])
			var sn := 0
			var sa := 0
			var sstop := []
			for r in R:   # SIDE ADDENDUM: the side / bow step legs
				if String(r.name).begins_with("side step") or String(r.name).begins_with("bow step"):
					sn += 1
					if r.ok:
						sa += 1
					else:
						sstop.append("%s at %s" % [r.name, str((r.end as Vector3).snapped(Vector3.ONE * 0.01))])
			var sspots := [Vector3(-4.73, 1.48, 0.5), Vector3(-4.73, 1.48, 4.0), Vector3(-4.73, 1.48, 7.5), Vector3(4.73, 1.48, 0.5), Vector3(4.73, 1.48, 4.0), Vector3(4.73, 1.48, 7.5),
				Vector3(-3.0, 1.48, 9.37), Vector3(0.0, 1.48, 9.37), Vector3(3.0, 1.48, 9.37)]   # the legs' old stops (cloud, wedges off)
			var shs := []
			for q in sspots:
				shs.append(h)
			var sdead: Array = await _dead8_many(sspots, shs)
			var sdn := 0
			for dd in sdead:
				sdn += int(dd)
			if sa != sn or sn != 16 or sdn != 0:
				side_ok = false
			side_line.append("%s %d of %d, %d of %d dead at the old stops" % ["standing" if h > 1.5 else "crouched", sa, sn, sdn, sdead.size() * 8])
			print("ELEDGE68 SIDESTEP h %.2f: %d of %d legs over the side / bow steps arrived, bodies at the 9 old stops: %s directions dead%s -> %s" % [h, sa, sn, str(sdead), ("; stopped: %s" % "; ".join(PackedStringArray(sstop))) if not sstop.is_empty() else "", "ok" if sa == sn and sdn == 0 else "FAIL"])
			print("ELEDGE68 ROUTES h %.2f: %d of %d routes walked end to end" % [h, nok, R.size()])
	var sd: int = PT.nudges + PT.start_nudges - ends_sd - rear_sd - posts_sd
	print(PT.report("ELEDGE68"))
	var hook_ok := hook == "present"
	var walk_ok := wl_total == 0 and wl_line.size() > 0 and el_total == 0 and rl_total == 0 and rr_line.size() > 0
	if riser_line.is_empty():
		riser_ok = false
	if side_line.is_empty():
		side_ok = false
	var pass_ok := on and hook_ok and caps_ok and refuse.begins_with("ok") and jamb_ok and posts_ok and walk_ok and rl == 0 and rstop == 0 and riser_ok and side_ok and sd == 0 and ends_sd == 0 and rear_sd == 0 and posts_sd == 0
	print("ELEDGE68: %s (edgecaps_v68 %s, mode bare, SIDE ADDENDUM) HOOK %s, CAPS %d/%d + swapped %d/%d, REFUSE %s, JAMB %.3f / %.3f, POSTS %s, WALKIN LOCKED %s, ENDS LOCKED %s, REAR LOCKED %s, ROUTES %s (LOCKED %d, STOPPED %d), RISER %s, SIDESTEPS %s %s, unstick set-downs %d (+ track-end walk-ins %d, rear-corner walk-ins %d, pillar/post walk-ins %d); %.0f s" % [
		"PASS" if pass_ok else "FAIL", "on" if on else "off", hook, nc, file_caps, nrep, file_rep, refuse.split(":")[0], jl[0], jl[1], "ok" if posts_ok else "FAIL (%s)" % ", ".join(PackedStringArray(pline)),
		", ".join(PackedStringArray(wl_line)), ", ".join(PackedStringArray(el_line)) if el_line.size() > 0 else "not run", ", ".join(PackedStringArray(rr_line)) if rr_line.size() > 0 else "not run",
		", ".join(PackedStringArray(rline)), rl, rstop, ("ok (%s)" if riser_ok else "FAIL (%s)") % (", ".join(PackedStringArray(riser_line)) if not riser_line.is_empty() else "not run"), "ok" if side_ok else "FAIL", ("(%s)" % ", ".join(PackedStringArray(side_line))) if not side_line.is_empty() else "(not run)", sd, ends_sd, rear_sd, posts_sd, (Time.get_ticks_msec() - t0) / 1000.0])
	quit()
