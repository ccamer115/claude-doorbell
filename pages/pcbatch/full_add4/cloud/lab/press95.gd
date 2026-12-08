extends SceneTree
## EDGECAPS_V68 ADD3 press lab (copy of rim95walk.gd helpers): standing presses into hull geometry. Was: replay the PC rows 01d/02d/16/17 walks on the IN-GAME #95 colliders the PC dumped under Rim ON (01d/02d's
## user://edgecaps_95_<on|off>.json: heightmap tile, Rear95Ramp (+ caps), Ramp95, WalkShell56, hull/Body, boom_l/Body). Fiction: a video game.
## The hull frame = hull/Body's transform in the dump (the probe's hx; checked: hx * (-1.5, 1, -8.5) = the dump centre).
## Player = ptick.gd (the controller's tick; PT_REAL=1 runs the real fps/v61/veh/unstick.gd). Standing 1.9 m 4.5 m/s, crouched 1.15 m 2.4 m/s.
##   mode=stand   fbwalk.gd --route=rear95: 10 standing lines (x -2.25..+0.5) from hull z -19 along +z for 9 s, then back 6 s
##   mode=crouch  probe_rear95.gd part 3: 5 crouched lines (x -2.25, -1.75, -1.5, -1.25, -1.0) from hull z -19 for 9 s, then back out
##                crouched for 10 s from where it ended (OUT = z <= -14)
##   mode=exit    exit walks only: crouched, straight back along -z from start points ex=x,z;x,z... (hull frame, on the bay floor)
## Each stop prints what the capsule touches there (collider, hull-frame point, normal).
const EW = preload("res://tests/v68/edgecaps/edge_world.gd")
const PT = preload("res://tests/v68/edgecaps/ptick.gd")
const MASK := 1 | 4 | 512
var bodies := {}
var HX := Transform3D.IDENTITY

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

func _ground(hp: Vector3, from_y := 6.0) -> Vector3:   # hull-frame x, z -> world point on the floor (first hit down from hull y from_y)
	var w := HX * Vector3(hp.x, from_y, hp.z)
	var q := PhysicsRayQueryParameters3D.create(w, w - Vector3(0, from_y + 6.0, 0), MASK)
	var r := root.get_world_3d().direct_space_state.intersect_ray(q)
	return r.position if not r.is_empty() else w

func _hp(w: Vector3) -> Vector3:
	return (HX.affine_inverse() * w).snapped(Vector3.ONE * 0.01)

func _touch(b: CharacterBody3D) -> String:
	var out := []
	for i in b.get_slide_collision_count():
		var c := b.get_slide_collision(i)
		var n: Vector3 = HX.basis.inverse() * c.get_normal()
		var nm := String((c.get_collider() as Node).name) if c.get_collider() is Node else "?"
		var par := String((c.get_collider() as Node).get_parent().name) if c.get_collider() is Node and (c.get_collider() as Node).get_parent() != null else ""
		out.append("%s/%s:%d at %s n %s" % [par, nm, c.get_collider_shape_index(), str(_hp(c.get_position())), str(n.snapped(Vector3.ONE * 0.01))])
	return "; ".join(PackedStringArray(out)) if not out.is_empty() else "-"

func _walk(b: CharacterBody3D, cs: CollisionShape3D, dirz: float, spd: float, ticks: int, stop_out := false) -> Array:
	var wd: Vector3 = HX.basis * Vector3(0, 0, dirz)
	wd.y = 0.0
	wd = wd.normalized()
	var deep := -99.0 if dirz > 0 else 99.0
	var last_touch := "-"
	var still := 0
	var lastp := b.global_position
	for k in ticks:
		PT.tick(b, wd * spd, cs)
		await physics_frame
		var z := (HX.affine_inverse() * b.global_position).z
		deep = maxf(deep, z) if dirz > 0 else minf(deep, z)
		var t := _touch(b)
		if t != "-": last_touch = t
		if b.global_position.distance_to(lastp) < 0.002: still += 1
		else: still = 0
		lastp = b.global_position
		if stop_out and deep <= -14.0: break
	return [deep, last_touch, still]

func _probe8(sp: Vector3) -> Array:   # a stop probed in 8 level directions, 0.5 s each (dead = under 5 cm)
	var dd := 0
	var mv := []
	var W := []
	for d8 in 8:
		var an := deg_to_rad(d8 * 45.0)
		var wb := _body(sp, 1.15)
		W.append([wb[0], wb[1], Vector3(cos(an), 0, sin(an)) * 2.4])
	for k in 30:
		for w in W: PT.tick(w[0], w[2], w[1])
		await physics_frame
	for w in W:
		var m := Vector2((w[0] as Node3D).global_position.x - sp.x, (w[0] as Node3D).global_position.z - sp.z).length()
		if m < 0.05: dd += 1
		mv.append(snappedf(m, 0.01))
		(w[0] as Node).queue_free()
	return [dd, mv]

func _ov(b: CharacterBody3D, cs: CollisionShape3D, shrink: float) -> bool:   # does the capsule (shrunk by shrink) overlap anything at margin 0
	var cap := CapsuleShape3D.new()
	cap.radius = 0.35 - shrink
	cap.height = (cs.shape as CapsuleShape3D).height - 2.0 * shrink
	var q := PhysicsShapeQueryParameters3D.new()
	q.shape = cap
	q.transform = Transform3D(cs.global_transform.basis, cs.global_position)
	q.collision_mask = MASK
	q.exclude = [b.get_rid()]
	q.margin = 0.0
	return not root.get_world_3d().direct_space_state.intersect_shape(q, 1).is_empty()

func _run() -> void:
	var a := {}
	for s in OS.get_cmdline_user_args():
		var kv := String(s).split("=", true, 1)
		a[kv[0]] = kv[1] if kv.size() > 1 else "1"
	var D = JSON.parse_string(FileAccess.get_file_as_string(String(a.dump)))
	for rec in D.shapes:
		if String(rec.node).ends_with("hull/Body"):
			HX = EW._xf(rec.body_xf)
	EW.build(root, D, MASK, bodies)
	PT.HX = HX
	for i in 3: await physics_frame
	var tag := "%s unstickdepth %s" % [String(D.get("tag", "")), "on" if (PT.U != null and bool(PT.U.depth_on())) else "off/none"]
	var n0 := PT.nudges
	## presses: name|x list|z0|from_y|deg list|ticks ; separated by ;
	var tot := 0
	var bit := 0
	for spec in String(a.get("presses", "")).split(";"):
		var f := spec.split("|")
		var nm := f[0]
		var fy := float(f[3])
		var ticks := int(f[5])
		var pn := 0
		var pb := 0
		for zs in f[2].split(","):
			for xs in f[1].split(","):
				for ds in f[4].split(","):
					var z0 := float(zs)
					var x0 := float(xs)
					var dg := deg_to_rad(float(ds))
					var st := _ground(Vector3(x0, 0, z0), fy) + Vector3(0, 0.05, 0)
					var bc := _body(st, 1.9)
					var b: CharacterBody3D = bc[0]
					var clear0 := not _ov(b, bc[1], 0.0)
					for k in 12:
						PT.tick(b, Vector3.ZERO, bc[1])
						await physics_frame
					var nb := PT.nudges
					var wd: Vector3 = HX.basis * Vector3(sin(dg), 0, cos(dg))
					wd.y = 0.0
					wd = wd.normalized()
					var still := 0
					var lastp := b.global_position
					var touchst := 0
					var deepst := 0
					var freest := 0
					var tch := "-"
					for k in ticks:
						PT.tick(b, wd * 4.5, bc[1])
						await physics_frame
						if b.global_position.distance_to(lastp) < 0.002:
							still += 1
							if still == 10:
								var full := _ov(b, bc[1], 0.0)
								var core := _ov(b, bc[1], 0.005)
								if core: deepst += 1
								elif full: touchst += 1
								else: freest += 1
								tch = _touch(b)
						else:
							still = 0
						lastp = b.global_position
					var sd := PT.nudges - nb
					pn += 1
					if sd > 0: pb += 1
					if a.has("v"):
						print("PRESS %s x %+.2f z0 %.1f deg %+.0f: start %s clear %s end %s set-downs %d, stall classes touch %d deep %d free %d, touch %s" % [nm, x0, z0, float(ds), str(_hp(st)), str(clear0), str(_hp(b.global_position)), sd, touchst, deepst, freest, tch])
					b.queue_free()
					await physics_frame
		print("PRESS %s: %d of %d presses set down" % [nm, pb, pn])
		tot += pn
		bit += pb
	print("PRESS: %d of %d presses set down, set-downs %d, touch_skips %d (%s)" % [bit, tot, PT.nudges - n0, (int(PT.U.touch_skips) if PT.U != null else -1), tag])
	quit(0)
