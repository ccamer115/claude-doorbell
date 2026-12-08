extends SceneTree
## EDGECAPS_V68 95d lab: a vehicle set down ONTO a standing player: a frozen convex box (2 x 1.6 x 4.5 m, a parked vehicle's hull) whose underside
## sits u metres above the floor (under the capsule's 1.9 m top: overlap 1.9 - u), its near side e metres past the capsule's axis (x = -e).
## Godot's recovery would push the body down into the floor or 0.35 + e sideways: does it stay pinned on the floor? does unstick set it down clear
## (and still with the 5 mm touch allowance)? The player holds W along +z, then +x, then -x for 2.5 s each. Fiction (a video game).
##   [PT_UNSTICK_DEPTH=0.005] [HUNT_UNSTICK=0] [PT_REAL=1] godot --headless --fixed-fps 60 --path . --script res://tests/v68/edgecaps/lidlab.gd -- [us=1.5,1.7] [es=0,0.1,0.2]
const PT = preload("res://tests/v68/edgecaps/ptick.gd")

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var us: Array = []
	var es: Array = []
	var ua := "1.5,1.6,1.7,1.8"
	var ea := "0.0,0.1,0.2"
	for a in OS.get_cmdline_user_args():
		if String(a).begins_with("us="): ua = String(a).substr(3)
		if String(a).begins_with("es="): ea = String(a).substr(3)
	for t in ua.split(","): us.append(float(t))
	for t in ea.split(","): es.append(float(t))
	var unst := OS.get_environment("HUNT_UNSTICK") != "0"
	var fl := StaticBody3D.new()
	var fb := BoxShape3D.new()
	fb.size = Vector3(30, 1, 30)
	var fo := fl.create_shape_owner(fl)
	fl.shape_owner_add_shape(fo, fb)
	fl.shape_owner_set_transform(fo, Transform3D(Basis.IDENTITY, Vector3(0, -0.5, 0)))
	root.add_child(fl)
	var line := "LID unstick %s depth %.3f real %s:" % [str(unst), PT.depth, OS.get_environment("PT_REAL")]
	var ok := 0
	var n := 0
	var pinned_any := 0
	for u in us:
		for e in es:
			var vh := RigidBody3D.new()
			vh.freeze = true
			vh.freeze_mode = RigidBody3D.FREEZE_MODE_STATIC
			var vb := BoxShape3D.new()
			vb.size = Vector3(2, 1.6, 4.5)
			var vo := vh.create_shape_owner(vh)
			vh.shape_owner_add_shape(vo, vb)
			root.add_child(vh)
			vh.global_position = Vector3(-float(e) + 1.0, float(u) + 0.8, 0)
			var b := PT.new_body()
			b.collision_layer = 0
			b.collision_mask = 1
			b.floor_snap_length = 0.5
			b.floor_constant_speed = true
			b.safe_margin = 0.001
			var cs := CollisionShape3D.new()
			var cap := CapsuleShape3D.new()
			cap.radius = 0.35
			cap.height = 1.9
			cs.shape = cap
			cs.position.y = 0.95
			b.add_child(cs)
			root.add_child(b)
			b.global_position = Vector3(0, 0.0005, 0)
			await physics_frame
			PT.nudges = 0
			PT.start_nudges = 0
			var p0 := b.global_position
			var onf := 0
			var stuck_h := 0
			for hd in [Vector3(0, 0, 1), Vector3(1, 0, 0), Vector3(-1, 0, 0)]:
				var ph := b.global_position
				for k in 150:
					PT.tick(b, hd * 4.5, cs, unst)
					await physics_frame
					if b.is_on_floor(): onf += 1
				if Vector2(b.global_position.x - ph.x, b.global_position.z - ph.z).length() < 0.05: stuck_h += 1
			var q := PhysicsShapeQueryParameters3D.new()
			q.shape = cap
			q.transform = Transform3D(Basis.IDENTITY, b.global_position + Vector3(0, 0.95, 0))
			q.collision_mask = 1
			q.exclude = [b.get_rid()]
			q.margin = -0.005
			var inside := root.get_world_3d().direct_space_state.intersect_shape(q, 4).filter(func(r): return r.collider == vh).size() > 0
			var moved := Vector2(b.global_position.x - p0.x, b.global_position.z - p0.z).length()
			n += 1
			var freed := not inside
			if freed: ok += 1
			if stuck_h >= 2: pinned_any += 1
			line += " u%.2f e%.2f %s stuck_headings %d m%.2f n%d f%d" % [u, e, "FREED" if freed else "STILL_IN", stuck_h, moved, PT.nudges + PT.start_nudges, onf]
			b.free()
			vh.free()
	print(line)
	print("LID: %d of %d end clear of the vehicle (unstick %s, depth %.3f, real %s)" % [ok, n, str(unst), PT.depth, OS.get_environment("PT_REAL")])
	quit()
