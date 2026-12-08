extends SceneTree
## EDGECAPS_V68 #95b: walk off the Rear95Ramp's end and its +x side over the drawn sand and back, both ways, with the player's tick (walk95.gd
## _tick: accel 48 / air 9, velocity.y 0 on a floor, gravity 18, snap 0.5, 45 deg, margin 0.001, unstick_v61 set-down). Fiction (a video game).
## Starts on the ramp (hull frame x -2.0..-0.5 by 0.25, z -4.0..-0.5 by 0.5), each walks 1.2 s out along hull +x, +z and the diagonal, then
## back toward its start for up to 6 s (out stops at hull x 0.7 / z 1.5: outside the hull floor is the desert, not in this rebuild): BACK = within 0.3 m of the start and 0.15 m of its height, no jump. The red is the same with no fillet.
##   godot --headless --fixed-fps 60 --path . --script res://tests/v68/edgecaps/fan95.gd -- dump=<json> [caps=<json>] [h=1.15] [v=2.4] [port=1] [out=<json>]
## port=1 (95c): also -x and -x+z, toward the port side's sand pile (out stops past hull x -3.5).
const EW = preload("res://tests/v68/edgecaps/edge_world.gd")
const PT = preload("res://tests/v68/edgecaps/ptick.gd")   # 95d: the shared player tick + UNSTICK gauge
var bodies := {}

func _initialize() -> void:
	_run.call_deferred()

func _tick(b: CharacterBody3D, wish: Vector3, cs: CollisionShape3D) -> void:
	PT.tick(b, wish, cs)

func _free(space: PhysicsDirectSpaceState3D, b: CollisionObject3D, sh: Shape3D, pose: Transform3D) -> bool:
	var q := PhysicsShapeQueryParameters3D.new()
	q.shape = sh
	q.transform = pose
	q.collision_mask = b.collision_mask
	q.exclude = [b.get_rid()]
	q.margin = 0.0
	return space.intersect_shape(q, 1).is_empty()

func _run() -> void:
	var a := {}
	for s in OS.get_cmdline_user_args():
		var kv := String(s).split("=", true, 1)
		a[kv[0]] = kv[1] if kv.size() > 1 else "1"
	var D = JSON.parse_string(FileAccess.get_file_as_string(String(a.dump)))
	var H = JSON.parse_string(FileAccess.get_file_as_string(String(a.get("hull", String(a.dump) + ".hull.json"))))
	var hx: Transform3D = EW._xf(H.hull_xf)
	PT.HX = hx
	var mask := 1 | 4 | 64 | 512
	EW.build(root, D, mask, bodies)
	var ncap := 0
	if a.has("caps"): ncap = EW.caps(JSON.parse_string(FileAccess.get_file_as_string(String(a.caps))), D, bodies)
	for i in 3: await physics_frame
	var space := root.get_world_3d().direct_space_state
	var h := float(a.get("h", "1.15"))
	var v := float(a.get("v", "2.4"))
	var dirs := {"+x": Vector3(1, 0, 0), "+z": Vector3(0, 0, 1), "diag": Vector3(1, 0, 1).normalized()}
	if String(a.get("port", "0")) == "1":   # 95c: also toward the port side's sand pile (-x) and its diagonal
		dirs["-x"] = Vector3(-1, 0, 0)
		dirs["-x+z"] = Vector3(-1, 0, 1).normalized()
	var out := {"walks": [], "back": 0, "n": 0, "caps": ncap, "h": h}
	var starts := []
	var x := -2.0
	while x <= -0.5 + 1e-6:
		var z := -4.0
		while z <= -0.5 + 1e-6:
			starts.append(Vector2(x, z))
			z += 0.5
		x += 0.25
	# all walkers at once (they don't touch each other: layer 0)
	var W := []
	for st in starts:
		var p: Vector3 = hx * Vector3(st.x, 3.0, st.y)
		var hit := space.intersect_ray(PhysicsRayQueryParameters3D.create(p, p - Vector3(0, 5, 0), 512))
		if hit.is_empty() or int(hit.shape) != 0: continue   # not over the ramp itself (shape 0 of Rear95Ramp; caps are shapes 1+)
		for dn in dirs:
			var b := PT.new_body()
			b.collision_layer = 0
			b.collision_mask = mask
			b.floor_snap_length = 0.5
			b.floor_constant_speed = true
			b.platform_on_leave = CharacterBody3D.PLATFORM_ON_LEAVE_DO_NOTHING
			b.floor_max_angle = deg_to_rad(45.0)
			b.safe_margin = 0.001
			var cs := CollisionShape3D.new()
			var cap := CapsuleShape3D.new()
			cap.radius = 0.35
			cap.height = h
			cs.shape = cap
			cs.position.y = h / 2.0
			b.add_child(cs)
			root.add_child(b)
			b.global_position = (hit.position as Vector3) + Vector3(0, 0.03, 0)
			var wd: Vector3 = hx.basis * dirs[dn]
			wd.y = 0.0
			W.append({"b": b, "cs": cs, "st": st, "dir": dn, "wd": wd.normalized()})
	for k in 10:
		for w in W: _tick(w.b, Vector3.ZERO, w.cs)
		await physics_frame
	for w in W: w.p0 = (w.b as CharacterBody3D).global_position
	var inv := hx.affine_inverse()
	for k in 72:
		for w in W:
			var ph: Vector3 = inv * (w.b as CharacterBody3D).global_position
			# stay in the bay: past hull x 0.7 (the floor's +x edge at 0.9, outside it the desert, not in this rebuild) or z 1.5, stop
			_tick(w.b, Vector3.ZERO if (ph.x > 0.7 or ph.z > 1.5 or ph.x < -3.5) else w.wd * v, w.cs)
		await physics_frame
	for w in W:
		w.far = (w.b as CharacterBody3D).global_position
		w.done = false
	for k in 360:
		for w in W:
			if w.done: continue
			var b: CharacterBody3D = w.b
			var to: Vector3 = (w.p0 as Vector3) - b.global_position
			to.y = 0.0
			if to.length() < 0.3 and absf(b.global_position.y - (w.p0 as Vector3).y) < 0.15:
				w.done = true
				w.t = k
				continue
			_tick(b, to.normalized() * v, w.cs)
		await physics_frame
	for w in W:
		var b: CharacterBody3D = w.b
		var far_h: Vector3 = hx.affine_inverse() * (w.far as Vector3)
		var p0_h: Vector3 = hx.affine_inverse() * (w.p0 as Vector3)
		var end_h: Vector3 = hx.affine_inverse() * b.global_position
		var rec := {"start": [w.st.x, w.st.y], "dir": w.dir, "back": w.done, "drop": snappedf(p0_h.y + (far_h.z - p0_h.z) * 0.0 - far_h.y, 0.01),
			"far": [snappedf(far_h.x, 0.01), snappedf(far_h.y, 0.01), snappedf(far_h.z, 0.01)], "end": [snappedf(end_h.x, 0.01), snappedf(end_h.y, 0.01), snappedf(end_h.z, 0.01)]}
		out.walks.append(rec)
		out.n += 1
		if w.done: out.back += 1
		else: print("FAN95 not back: start %s dir %s far %s end %s" % [str(w.st), w.dir, str(rec.far), str(rec.end)])
	out.nudges = PT.nudges
	out.pinch = PT.pinch
	print(PT.report("fan95 h %.2f" % h))
	print("FAN95: %d of %d walks off the ramp came back without a jump (caps %d, h %.2f, v %.1f)" % [out.back, out.n, ncap, h, v])
	if a.has("out"):
		var f := FileAccess.open(String(a.out), FileAccess.WRITE)
		f.store_string(JSON.stringify(out))
		f.close()
	quit(0)
