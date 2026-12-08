extends SceneTree
## EDGECAPS_V68 95d lab: a standing capsule squeezed between a wall (trimesh) and a parked vehicle (convex box, frozen) with a gap g narrower than
## the capsule (0.70 m): pinned without unstick? set down clear with unstick, with and without the 5 mm touch allowance? Fiction (a video game).
##   [PT_UNSTICK_DEPTH=0.005] [HUNT_UNSTICK=0] godot --headless --fixed-fps 60 --path . --script res://tests/v68/edgecaps/squeezelab.gd -- [gs=0.66,0.6,0.5]
const PT = preload("res://tests/v68/edgecaps/ptick.gd")

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var gs: Array = []
	var arg := "0.68,0.66,0.6,0.5,0.4"
	for a in OS.get_cmdline_user_args():
		if String(a).begins_with("gs="): arg = String(a).substr(3)
	for t in arg.split(","): gs.append(float(t))
	var unst := OS.get_environment("HUNT_UNSTICK") != "0"
	var fl := StaticBody3D.new()
	var fb := BoxShape3D.new()
	fb.size = Vector3(30, 1, 30)
	var fo := fl.create_shape_owner(fl)
	fl.shape_owner_add_shape(fo, fb)
	fl.shape_owner_set_transform(fo, Transform3D(Basis.IDENTITY, Vector3(0, -0.5, 0)))
	root.add_child(fl)
	var line := "SQUEEZE unstick %s depth %.3f:" % [str(unst), PT.depth]
	var ok := 0
	var n := 0
	for g in gs:
		# wall: trimesh slab x <= 0 ; vehicle: convex box x >= g, 2 m wide, 1.6 m tall, 4.5 m long, frozen (parked)
		var wl := StaticBody3D.new()
		var wm := BoxMesh.new()
		wm.size = Vector3(1, 4, 10)
		var wc := ConcavePolygonShape3D.new()
		wc.set_faces(wm.get_faces())
		wc.backface_collision = true
		var wo := wl.create_shape_owner(wl)
		wl.shape_owner_add_shape(wo, wc)
		wl.shape_owner_set_transform(wo, Transform3D(Basis.IDENTITY, Vector3(-0.5, 2, 0)))
		root.add_child(wl)
		var vh := RigidBody3D.new()
		vh.freeze = true
		vh.freeze_mode = RigidBody3D.FREEZE_MODE_STATIC
		var vb := BoxShape3D.new()
		vb.size = Vector3(2, 1.6, 4.5)
		var vo := vh.create_shape_owner(vh)
		vh.shape_owner_add_shape(vo, vb)
		root.add_child(vh)
		vh.global_position = Vector3(float(g) + 1.0, 0.8, -2.25 + float(OS.get_environment("SQ_END")) if OS.get_environment("SQ_END") != "" else 0.0)   # SQ_END: the vehicle ends at z = SQ_END (free floor beyond it)
		for hd in [Vector3(0, 0, 1), Vector3(1, 0, 0), Vector3(-1, 0, 0)]:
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
			b.global_position = Vector3(float(g) / 2.0, 0.001, 0)
			await physics_frame
			PT.nudges = 0
			PT.start_nudges = 0
			var p0 := b.global_position
			var onf := 0
			for k in 150:
				PT.tick(b, hd * 4.5, cs, unst)
				await physics_frame
				if b.is_on_floor(): onf += 1
			var q := PhysicsShapeQueryParameters3D.new()
			q.shape = cap
			q.transform = Transform3D(Basis.IDENTITY, b.global_position + Vector3(0, 0.95, 0))
			q.collision_mask = 1
			q.exclude = [b.get_rid()]
			q.margin = -0.005
			var inside := root.get_world_3d().direct_space_state.intersect_shape(q, 4).filter(func(r): return r.collider != fl).size() > 0
			var moved := Vector2(b.global_position.x - p0.x, b.global_position.z - p0.z).length()
			n += 1
			var freed := not inside and moved > 0.2
			if freed: ok += 1
			line += " g%.2f h(%d,%d) %s m%.2f n%d f%d" % [g, int(hd.x), int(hd.z), "FREED" if freed else "PINNED", moved, PT.nudges + PT.start_nudges, onf]
			b.free()
		wl.free()
		vh.free()
	print(line)
	print("SQUEEZE: %d of %d freed (unstick %s, depth %.3f)" % [ok, n, str(unst), PT.depth])
	quit()
