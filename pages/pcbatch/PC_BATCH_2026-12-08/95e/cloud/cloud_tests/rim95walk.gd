extends SceneTree
## EDGECAPS_V68 08d: replay the PC rows 01d/02d/16/17 walks on the IN-GAME #95 colliders the PC dumped under Rim ON (01d/02d's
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
	var mode := String(a.get("mode", "stand"))
	var tag := "%s %s unstickdepth %s" % [String(D.get("tag", "")), mode, "on" if (PT.U != null and bool(PT.U.depth_on())) else "off/none"]
	var n0 := PT.nudges
	if mode == "stand" or mode == "crouch":
		var h := 1.9 if mode == "stand" else 1.15
		var spd := 4.5 if mode == "stand" else 2.4
		var xs: Array = [-2.25, -1.75, -1.25, -0.75, -0.5, -0.25, 0.0, 0.25, 0.5, -1.0] if mode == "stand" else [-2.25, -1.75, -1.5, -1.25, -1.0]
		if a.has("xs"):
			xs = []
			for t in String(a.xs).split(","): xs.append(float(t))
		var inn := 0
		var outn := 0
		var lipn := 0
		for x0 in xs:
			var st := _ground(Vector3(x0, 0, -19.0)) + Vector3(0, 0.4, 0)
			var bc := _body(st, h)
			var b: CharacterBody3D = bc[0]
			var nb := PT.nudges
			var r: Array = await _walk(b, bc[1], 1.0, spd, 540)
			var endp := _hp(b.global_position)
			var ok: bool = float(r[0]) >= -5.0
			if ok: inn += 1
			var outs := ""
			var lip: bool = (not ok) and float(r[0]) > -9.5 and float(r[0]) < -7.5 and endp.y > 1.4
			if lip: lipn += 1
			if not ok and a.has("probe"):
				var sp0: Vector3 = b.global_position
				b.global_position += Vector3(0, 50, 0)   # out of the way while the stop is probed
				var pr: Array = await _probe8(sp0)
				outs = " | stop probed: %d of 8 dead %s%s" % [pr[0], str(pr[1]), " -> LOCKED" if int(pr[0]) >= 6 else " (not a lock)"]
			if lip: outs += " | AT THE BAY LIP"
			if ok:
				var ro: Array = await _walk(b, bc[1], -1.0, spd, 600 if mode == "crouch" else 360, true)
				var oo: bool = float(ro[0]) <= -14.0
				if oo: outn += 1
				outs = " | out: %s, got back to hull z %.2f, stop %s, touching %s" % ["OUT" if oo else "TRAPPED", ro[0], str(_hp(b.global_position)), ro[1]]
			print("RIM95 %s line x %+.2f: deepest hull z %.2f %s, stop %s, set-downs %d, last touch %s%s" % [mode, x0, r[0], "IN" if ok else "blocked", str(endp), PT.nudges - nb, r[1], outs])
			b.queue_free()
			await physics_frame
		print("RIM95 %s: %d of %d lines in, %d out, set-downs %d (%s)" % [mode, inn, xs.size(), outn, PT.nudges - n0, tag])
		print("LIP95 %s: %d of %d lines stopped at the bay lip (hull z -9.5..-7.5, on the ramp) (%s)" % [mode, lipn, xs.size(), tag])
	elif mode == "fine":   # 95e: crouched walks along +z (yawed by deg=) from hull z z0= at each x in xs=, stops between z -9.5 and -7.5 probed
		var degs: Array = []
		for t in String(a.get("deg", "0")).split(","): degs.append(float(t))
		var stops := 0
		var n := 0
		var z0s: Array = []
		for t in String(a.get("z0", "-9.4")).split(","): z0s.append(float(t))
		var jobs: Array = []
		for zz in z0s:
			for t in String(a.xs).split(","): jobs.append([float(zz), float(t)])
		for dg in degs:
			for jb in jobs:
				var x0: float = jb[1]
				n += 1
				var st := _ground(Vector3(x0, 0, float(jb[0])), 3.0) + Vector3(0, 0.05, 0)
				var bc := _body(st, 1.15)
				var b: CharacterBody3D = bc[0]
				for k in 10:
					PT.tick(b, Vector3.ZERO, bc[1])
					await physics_frame
				var wd: Vector3 = HX.basis * Vector3(sin(deg_to_rad(dg)), 0, cos(deg_to_rad(dg)))
				wd.y = 0.0
				wd = wd.normalized()
				var deep := -99.0
				var still := 0
				var lastp := b.global_position
				var lt := "-"
				for k in int(a.get("ticks", "150")):
					PT.tick(b, wd * 2.4, bc[1])
					await physics_frame
					deep = maxf(deep, (HX.affine_inverse() * b.global_position).z)
					var tt := _touch(b)
					if tt != "-": lt = tt
					if (a.has("dbg") and (HX.affine_inverse() * b.global_position).z > float(a.dbg)) or (a.has("dbgstill") and still >= 1 and still <= 4):
						print("DBG k %d pos %s vel %s floor %s wall %s fn %s | %s" % [k, str(_hp(b.global_position)), str((HX.basis.inverse() * b.velocity).snapped(Vector3.ONE * 0.01)), str(b.is_on_floor()), str(b.is_on_wall()), str((HX.basis.inverse() * b.get_floor_normal()).snapped(Vector3.ONE * 0.01)), tt])
					still = still + 1 if b.global_position.distance_to(lastp) < 0.002 else 0
					lastp = b.global_position
					if still >= 60: break
				var sp: Vector3 = b.global_position
				var stopped := still >= 60 and deep < -7.0
				var outs := ""
				if stopped:
					stops += 1
					b.global_position += Vector3(0, 50, 0)
					var pr: Array = await _probe8(sp)
					outs = " | probed %d of 8 dead %s" % [pr[0], str(pr[1])]
				print("FINE x %+.3f deg %+.1f from %s: deepest z %.3f %s at %s touch %s%s" % [x0, dg, str(_hp(st)), deep, "STOP" if stopped else "on", str(_hp(sp)), lt if stopped else "", outs])
				b.queue_free()
				await physics_frame
		print("FINE: %d of %d stopped (%s)" % [stops, n, tag])
	elif mode == "exit":
		var nout := 0
		var n := 0
		for ps in String(a.get("ex", "")).split(";"):
			var c := ps.split(",")
			n += 1
			var st := _ground(Vector3(float(c[0]), 0, float(c[1])), 2.0) + Vector3(0, 0.1, 0)
			var bc := _body(st, 1.15)
			for k in 10:
				PT.tick(bc[0], Vector3.ZERO, bc[1])
				await physics_frame
			var ro: Array = await _walk(bc[0], bc[1], -1.0, 2.4, 600, true)
			if float(ro[0]) <= -14.0: nout += 1
			var sp: Vector3 = (bc[0] as Node3D).global_position
			var dd := 0
			var mv := []
			if float(ro[0]) > -14.0:
				(bc[0] as Node3D).global_position += Vector3(0, 50, 0)
				var pr: Array = await _probe8(sp)
				dd = int(pr[0])
				mv = pr[1]
			print("RIM95 exit from hull %s: got back to hull z %.2f %s, stop %s, touching %s%s" % [str(_hp(st)), ro[0], "OUT" if float(ro[0]) <= -14.0 else "TRAPPED", str(_hp(sp)), ro[1], (" | stop probed: %d of 8 dead %s%s" % [dd, str(mv), " -> LOCKED" if dd >= 6 else " (not a lock: the body walks away sideways)"]) if float(ro[0]) > -14.0 else ""])
			(bc[0] as Node).queue_free()
			await physics_frame
		print("RIM95 exit: %d of %d out (%s)" % [nout, n, tag])
	print(PT.report("RIM95"))
	quit()
