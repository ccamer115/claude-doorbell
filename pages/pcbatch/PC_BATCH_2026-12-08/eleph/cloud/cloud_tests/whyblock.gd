extends SceneTree
## EDGECAPS_V68: why is a pose dead? Fiction (a video game). Body at the pose settles 10 ticks; then for each of the 8 lockwalk directions a
## fresh body walks 0.5 s with lockwalk's tick; prints how far it moved and the shapes it touched (dump index -> node) on its first 5 ticks.
##   godot --headless --fixed-fps 60 --path . --script res://tests/v68/edgecaps/whyblock.gd -- dump=<json> at=x,y,z [h=1.9] [mask=517] [approach=1]
##   ... dump=<json> locks=<lockwalk out json> [mask=517]   (the approach test on every confirmed pose)
const EW = preload("res://tests/v68/edgecaps/edge_world.gd")
var bodies := {}

func _initialize() -> void:
	_run.call_deferred()

func _body(at: Vector3, h: float, mask: int) -> CharacterBody3D:
	var b := CharacterBody3D.new()
	b.collision_layer = 0
	b.collision_mask = mask
	b.floor_snap_length = 0.5
	b.floor_constant_speed = true
	b.floor_max_angle = deg_to_rad(45.0)
	b.safe_margin = 0.001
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
	return b

func _tick(b: CharacterBody3D, wish: Vector3) -> void:
	var dt := 1.0 / 60.0
	var acc := 48.0 if b.is_on_floor() else 9.0
	b.velocity.x = move_toward(b.velocity.x, wish.x, acc * dt)
	b.velocity.z = move_toward(b.velocity.z, wish.z, acc * dt)
	if b.is_on_floor(): b.velocity.y = 0.0
	else: b.velocity.y -= 18.0 * dt
	b.move_and_slide()

## approach=1: can a walk reach a dead pose? From each of 8 starts 0.3 m out (only starts where the full capsule is clear), walk back toward
## the pose for 0.4 s, then from where it stopped, 8 fresh bodies walk 0.5 s each; dead = moved under 5 cm; LOCKED = 6+ dead.
func _clear(p: Vector3, h: float, mask: int) -> bool:
	var q := PhysicsShapeQueryParameters3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.35
	cap.height = h
	q.shape = cap
	q.collision_mask = mask
	q.margin = 0.0
	q.transform = Transform3D(Basis.IDENTITY, p + Vector3(0, h / 2.0 + 0.01, 0))
	return root.get_world_3d().direct_space_state.intersect_shape(q, 1).is_empty()

func _approach(at: Vector3, h: float, mask: int) -> int:
	var v := 4.5 if h > 1.5 else 2.4
	var locked := 0
	var tried := 0
	for s in 8:
		var an := deg_to_rad(s * 45.0)
		var dv := Vector3(cos(an), 0, sin(an))
		var st := at + dv * 0.3
		if not _clear(st, h, mask):
			print("APPROACH from dir %d: start not clear" % s)
			continue
		tried += 1
		var b: CharacterBody3D = _body(st, h, mask)
		for k in 10:
			_tick(b, Vector3.ZERO)
			await physics_frame
		for k in 24:
			_tick(b, -dv * v)
			await physics_frame
		var end := b.global_position
		b.free()
		var dead := 0
		for d in 8:
			var a2 := deg_to_rad(d * 45.0)
			var c: CharacterBody3D = _body(end, h, mask)
			for k in 30:
				_tick(c, Vector3(cos(a2), 0, sin(a2)) * v)
				await physics_frame
			if c.global_position.distance_to(end) < 0.05: dead += 1
			c.free()
		if dead >= 6: locked += 1
		print("APPROACH from dir %d: stopped at %s (%.2f m from the pose), %d of 8 dead%s" % [s, str(end), end.distance_to(at), dead, " -> LOCKED" if dead >= 6 else ""])
	print("APPROACH: %d of %d walk-ins end LOCKED" % [locked, tried])
	return locked

func _run() -> void:
	var a := {}
	for s in OS.get_cmdline_user_args():
		var kv := String(s).split("=", true, 1)
		a[kv[0]] = kv[1] if kv.size() > 1 else "1"
	var mask := int(a.get("mask", "517"))
	var h := float(a.get("h", "1.9"))
	var D = JSON.parse_string(FileAccess.get_file_as_string(String(a.dump)))
	if not (D is Dictionary):   # a wrong path used to hang the run (no quit); give full paths: tools/grun.sh runs from gb_game
		push_error("WHYBLOCK: cannot read dump=%s" % a.dump)
		quit(2)
		return
	EW.build(root, D, mask, bodies)
	var at := Vector3.ZERO
	if a.has("at"):
		var p := String(a.at).split(",")
		at = Vector3(float(p[0]), float(p[1]), float(p[2]))
	for i in 3: await physics_frame
	if a.has("approach"):
		await _approach(at, h, mask)
		quit()
		return
	if a.has("locks"):   # locks=<lockwalk out json>: the approach test on every CONFIRMED pose
		var L = JSON.parse_string(FileAccess.get_file_as_string(String(a.locks)))
		var n := 0
		var reach := 0
		var by := {}
		for sp in L.spots:
			if not bool(sp.confirmed): continue
			n += 1
			var q: Array = sp.at
			print("POSE %s h %.2f %s" % [str(q), float(sp.h), String(sp.node)])
			var r: int = await _approach(Vector3(q[0], q[1], q[2]), float(sp.h), mask)
			if r > 0:
				reach += 1
				by[String(sp.node).get_slice("/", 1)] = int(by.get(String(sp.node).get_slice("/", 1), 0)) + 1
		print("APPROACH ALL: %d confirmed poses, %d reached LOCKED by a walk-in; by piece row %s" % [n, reach, JSON.stringify(by)])
		quit()
		return
	var v := 4.5 if h > 1.5 else 2.4
	for d in 8:
		var b: CharacterBody3D = _body(at, h, mask)
		for k in 10:
			_tick(b, Vector3.ZERO)
			await physics_frame
		var p0 := b.global_position
		var an := deg_to_rad(d * 45.0)
		var wish := Vector3(cos(an), 0, sin(an)) * v
		var touched := {}
		for k in 30:
			_tick(b, wish)
			if k < 5:
				for c in b.get_slide_collision_count():
					var col := b.get_slide_collision(c)
					var o = col.get_collider()
					var sh = o.shape_owner_get_owner(o.shape_find_owner(col.get_collider_shape_index())) if o is CollisionObject3D else null
					var nm := "?"
					if sh != null and sh.has_meta("s"):
						var si := int(sh.get_meta("s"))
						nm = "#%d %s %s" % [si, String(D.shapes[si].type), String(D.shapes[si].node).get_slice("/", 1) if not a.has("full") else String(D.shapes[si].node)]
					touched["%s n(%.2f,%.2f,%.2f)" % [nm, col.get_normal().x, col.get_normal().y, col.get_normal().z]] = 1
			await physics_frame
		print("WHY dir %d (%d deg): settled at %s, moved %.2f; touched %s" % [d, d * 45, str(p0), b.global_position.distance_to(p0), str(touched.keys())])
		b.free()
	quit()
