extends SceneTree
## EDGECAPS_V68 95d lab: a deep overlap that move_and_slide cannot undo by itself: a thin two-sided plate (a trimesh quad, as a vehicle's or a
## prop's mesh collision dropped onto the player) passing through the standing capsule, s metres from its axis (overlap 0.35 - s), on a box floor.
## The player holds W along the plate, into it and away from it for 2.5 s. FREED = ends clear of the plate and moved > 0.2 m. Fiction (a video game).
##   [PT_UNSTICK_DEPTH=0.005] [HUNT_UNSTICK=0] [PT_REAL=1] godot --headless --fixed-fps 60 --path . --script res://tests/v68/edgecaps/platelab.gd -- [ss=0,0.1,0.2,0.3]
const PT = preload("res://tests/v68/edgecaps/ptick.gd")

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var ss: Array = []
	var arg := "0.0,0.1,0.2,0.3"
	for a in OS.get_cmdline_user_args():
		if String(a).begins_with("ss="): arg = String(a).substr(3)
	for t in arg.split(","): ss.append(float(t))
	var unst := OS.get_environment("HUNT_UNSTICK") != "0"
	var fl := StaticBody3D.new()
	var fb := BoxShape3D.new()
	fb.size = Vector3(30, 1, 30)
	var fo := fl.create_shape_owner(fl)
	fl.shape_owner_add_shape(fo, fb)
	fl.shape_owner_set_transform(fo, Transform3D(Basis.IDENTITY, Vector3(0, -0.5, 0)))
	root.add_child(fl)
	var pl := StaticBody3D.new()
	var pc := ConcavePolygonShape3D.new()
	pc.backface_collision = true
	pc.set_faces(PackedVector3Array([Vector3(0, 0.05, -3), Vector3(0, 0.05, 3), Vector3(0, 1.6, 3), Vector3(0, 0.05, -3), Vector3(0, 1.6, 3), Vector3(0, 1.6, -3)]))   # the plate: x = 0, z -3..3, y 0.05..1.6
	var po := pl.create_shape_owner(pl)
	pl.shape_owner_add_shape(po, pc)
	root.add_child(pl)
	var line := "PLATE unstick %s depth %.3f real %s:" % [str(unst), PT.depth, OS.get_environment("PT_REAL")]
	var ok := 0
	var n := 0
	for s in ss:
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
			b.global_position = Vector3(-float(s), 0.0005, 0)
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
			var inside := root.get_world_3d().direct_space_state.intersect_shape(q, 4).filter(func(r): return r.collider == pl).size() > 0
			var moved := Vector2(b.global_position.x - p0.x, b.global_position.z - p0.z).length()
			n += 1
			var freed := not inside and moved > 0.2
			if freed: ok += 1
			line += " s%.2f h(%d,%d) %s m%.2f n%d f%d" % [s, int(hd.x), int(hd.z), "FREED" if freed else "PINNED", moved, PT.nudges + PT.start_nudges, onf]
			b.free()
	print(line)
	print("PLATE: %d of %d freed (unstick %s, depth %.3f, real %s)" % [ok, n, str(unst), PT.depth, OS.get_environment("PT_REAL")])
	quit()
