extends SceneTree
## EDGECAPS_V68 08d: head-on leans on walls (the case unstickdepth_v68 is about: a player pushing straight into a wall overlaps it by
## under 5 mm, and V61's unstick test sets him down). Fiction: a video game.
## Wall spots: a grid (step grid= m) over the dump's box (or cx,cz,half=), at 1.0 m over the floor there; 8 level rays of 3 m; the first hit on an
## upright face (|n.y| < 0.3) is a spot. Each spot: a body 0.9 m out from the face along its normal walks straight into it (-n) for 2.0 s
## (standing 4.5 m/s or crouched 2.4 m/s, ptick.gd = the controller's tick; PT_REAL=1 runs the real fps/v61/veh/unstick.gd).
## Counts: set-downs (unstick nudges), touch_skips (unstickdepth_v68 on: stops that were only touches and were left alone), per spot.
##   PT_REAL=1 REACH_UNSTICK_V61=on REACH_UNSTICKDEPTH_V68=on|off godot --headless --fixed-fps 60 --script .../lean.gd -- dump=<json> [h=1.9] [grid=6] [max=600]
const EW = preload("res://tests/v68/edgecaps/edge_world.gd")
const PT = preload("res://tests/v68/edgecaps/ptick.gd")
const MASK := 1 | 4 | 512
var bodies := {}

func _initialize() -> void:
	_run.call_deferred()

func _body(at: Vector3, h: float) -> Array:
	var b := PT.new_body()
	b.collision_layer = 2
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
	q.transform = Transform3D(Basis.IDENTITY, p + Vector3(0, h / 2.0 + 0.05, 0))
	return root.get_world_3d().direct_space_state.intersect_shape(q, 1).is_empty()

func _run() -> void:
	var a := {}
	for s in OS.get_cmdline_user_args():
		var kv := String(s).split("=", true, 1)
		a[kv[0]] = kv[1] if kv.size() > 1 else "1"
	var D = JSON.parse_string(FileAccess.get_file_as_string(String(a.dump)))
	EW.build(root, D, MASK, bodies)
	for i in 3: await physics_frame
	var h := float(a.get("h", "1.9"))
	var spd := 4.5 if h > 1.5 else 2.4
	var g := float(a.get("grid", "6"))
	var mx := int(a.get("max", "600"))
	var half := float(a.get("half", "160"))
	var cx := float(a.get("cx", "0"))
	var cz := float(a.get("cz", "0"))
	var space := root.get_world_3d().direct_space_state
	if a.get("proto", "") == "08d":
		await _proto08d(space, cx, cz)
		return
	var spots := []
	var x := cx - half
	while x <= cx + half:
		var z := cz - half
		while z <= cz + half:
			var r := space.intersect_ray(PhysicsRayQueryParameters3D.create(Vector3(x, 200, z), Vector3(x, -50, z), MASK))
			if not r.is_empty() and (r.normal as Vector3).y > 0.7:
				var f: Vector3 = r.position
				for d8 in 8:
					var an := deg_to_rad(d8 * 45.0 + 22.5 * float(int(x / g) % 2))
					var dir := Vector3(cos(an), 0, sin(an))
					var hr := space.intersect_ray(PhysicsRayQueryParameters3D.create(f + Vector3(0, 1.0, 0), f + Vector3(0, 1.0, 0) + dir * 3.0, MASK))
					if hr.is_empty() or absf((hr.normal as Vector3).y) >= 0.3: continue
					var n: Vector3 = hr.normal
					n.y = 0.0
					n = n.normalized()
					var st: Vector3 = (hr.position as Vector3) + n * 0.9
					var fr := space.intersect_ray(PhysicsRayQueryParameters3D.create(st + Vector3(0, 0.5, 0), st - Vector3(0, 2.0, 0), MASK))
					if fr.is_empty() or (fr.normal as Vector3).y < 0.7: continue
					var sp: Vector3 = fr.position
					if not _clear(sp, h): continue
					spots.append([sp, -n, hr.position])
					break
			z += g
		x += g
	if spots.size() > mx: spots = spots.slice(0, mx)
	var U = PT.U
	var s0: int = int(U.touch_skips) if U != null and "touch_skips" in U else 0
	var n0 := PT.nudges
	var B := []
	for s in spots:
		var bc := _body((s[0] as Vector3) + Vector3(0, 0.05, 0), h)
		B.append([bc[0], bc[1], s])
	for k in 6:
		for e in B: PT.tick(e[0], Vector3.ZERO, e[1])
		await physics_frame
	var per := {}
	var where := []
	var seen := PT.nudges
	for k in 120:
		for e in B:
			var nb := PT.nudges
			PT.tick(e[0], (e[2][1] as Vector3) * spd, e[1])
			if PT.nudges > nb: where.append(str(((e[2][2]) as Vector3).snapped(Vector3.ONE * 0.1)))
		await physics_frame
	var s1: int = int(U.touch_skips) if U != null and "touch_skips" in U else 0
	print("LEAN h %.2f: %d wall spots (grid %.0f m), %d leans of 2.0 s head-on, set-downs %d, touch_skips %d, pinch ticks %d (unstickdepth_v68 %s); set-down walls %s" % [h, spots.size(), g, B.size(), PT.nudges - n0, s1 - s0, PT.pinch, "on" if (U != null and bool(U.depth_on())) else "off", str(where.slice(0, 12))])
	quit()


## the exact in-game protocol of fbwalk.gd --route=lean (08d rows 20e/21e): grid 6 m over +-156 m round (cx, cz), scanned a quadrant at a time
## in fbwalk's order, the 22.5 deg ray offset on odd grid columns, static walls only, standing room checked; 90 picked evenly, every 3rd
## crouched; each body stands still 12 ticks, then pushes into the wall 120 ticks (all at once here; one after another in the game)
func _proto08d(space: PhysicsDirectSpaceState3D, cx: float, cz: float) -> void:
	var g := 6.0
	var half := 156.0
	var spots := []
	for q in [Vector2(-1, -1), Vector2(1, -1), Vector2(-1, 1), Vector2(1, 1)]:
		var ix := 0
		while ix * g <= 2.0 * half:
			var rx := -half + ix * g
			var iz := 0
			while iz * g <= 2.0 * half:
				var rz := -half + iz * g
				iz += 1
				if (rx < 0.0) != (q.x < 0.0) or (rz < 0.0) != (q.y < 0.0):
					continue
				var x := cx + rx
				var z := cz + rz
				var r := space.intersect_ray(PhysicsRayQueryParameters3D.create(Vector3(x, 200, z), Vector3(x, -50, z), MASK))
				if r.is_empty() or (r.normal as Vector3).y <= 0.7:
					continue
				var f: Vector3 = r.position
				for d8 in 8:
					var an := deg_to_rad(d8 * 45.0 + 22.5 * float(ix % 2))
					var dir := Vector3(cos(an), 0, sin(an))
					var hr := space.intersect_ray(PhysicsRayQueryParameters3D.create(f + Vector3(0, 1.0, 0), f + Vector3(0, 1.0, 0) + dir * 3.0, MASK))
					if hr.is_empty() or absf((hr.normal as Vector3).y) >= 0.3 or not (hr.collider is StaticBody3D):
						continue
					var n: Vector3 = hr.normal
					n.y = 0.0
					n = n.normalized()
					var stp: Vector3 = (hr.position as Vector3) + n * 0.9
					var fr := space.intersect_ray(PhysicsRayQueryParameters3D.create(stp + Vector3(0, 0.5, 0), stp - Vector3(0, 2.0, 0), MASK))
					if fr.is_empty() or (fr.normal as Vector3).y < 0.7:
						continue
					if not _clear(fr.position, 1.9):
						continue
					spots.append([fr.position, -n, hr.position])
					break
			ix += 1
	var m := mini(90, spots.size())
	var U = PT.U
	var s0: int = int(U.touch_skips) if U != null and "touch_skips" in U else 0
	var B := []
	for i in m:
		var s: Array = spots[int(floor(float(i) * spots.size() / m))]
		var h := 1.15 if i % 3 == 2 else 1.9
		var bc := _body((s[0] as Vector3) + Vector3(0, 0.05, 0), h)
		B.append([bc[0], bc[1], s, 2.4 if h < 1.5 else 4.5, i])
	for k in 12:
		for e in B: PT.tick(e[0], Vector3.ZERO, e[1])
		await physics_frame
	var settle := PT.nudges
	var hit := {}
	for k in 120:
		for e in B:
			var nb := PT.nudges
			PT.tick(e[0], (e[2][1] as Vector3) * float(e[3]), e[1])
			if PT.nudges > nb: hit[e[4]] = true
		await physics_frame
	var s1: int = int(U.touch_skips) if U != null and "touch_skips" in U else 0
	print("LEAN08D: %d leans (%d wall spots, every 3rd crouched), set-downs while leaning %d (on %d leans: %s), touch_skips %d, set-downs while standing still %d (unstickdepth_v68 %s)" % [m, spots.size(), PT.nudges - settle, hit.size(), str(hit.keys()), s1 - s0, settle, "on" if (U != null and bool(U.depth_on())) else "off"])
	quit()
