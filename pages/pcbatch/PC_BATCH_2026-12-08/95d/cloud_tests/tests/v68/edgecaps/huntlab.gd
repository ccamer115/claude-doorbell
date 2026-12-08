extends SceneTree
## EDGECAPS_V68 95d: unstick_v61's own case (HUNT-A1 B2: a capsule resting ~3 cm inside a solid block's corner, pinned with W held) must still be
## set down clear when unstick's overlap test ignores touches under PT_UNSTICK_DEPTH. Flat box floor, one 4 x 3 x 4 m box block; the standing
## capsule starts `d` metres inside the block's corner (both faces), then holds W for 2 s in each of 4 headings. Fiction (a video game).
##   [PT_UNSTICK_DEPTH=0.005] godot --headless --fixed-fps 60 --path . --script res://tests/v68/edgecaps/huntlab.gd -- [ds=0.01,0.02,0.03,0.05]
const PT = preload("res://tests/v68/edgecaps/ptick.gd")

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var ds: Array = []
	var arg := "0.01,0.02,0.03,0.05"
	for a in OS.get_cmdline_user_args():
		if String(a).begins_with("ds="): arg = String(a).substr(3)
	for t in arg.split(","): ds.append(float(t))
	var unst := OS.get_environment("HUNT_UNSTICK") != "0"
	var side := OS.get_environment("HUNT_SIDE") == "1"   # 1: the capsule overlaps the block's -x FACE by d (a vehicle set down onto the player), not the corner
	var fl := StaticBody3D.new()
	var fb := BoxShape3D.new()
	fb.size = Vector3(20, 1, 20)
	var fo := fl.create_shape_owner(fl)
	fl.shape_owner_add_shape(fo, fb)
	fl.shape_owner_set_transform(fo, Transform3D(Basis.IDENTITY, Vector3(0, -0.5, 0)))
	root.add_child(fl)
	var bl := StaticBody3D.new()
	var bo := bl.create_shape_owner(bl)
	if OS.get_environment("HUNT_KIND") == "trimesh":   # the block as a concave trimesh (both faces), as a hangar's collision mesh
		var m := BoxMesh.new()
		m.size = Vector3(4, 3, 4)
		var cc := ConcavePolygonShape3D.new()
		cc.set_faces(m.get_faces())
		cc.backface_collision = true
		bl.shape_owner_add_shape(bo, cc)
	else:
		var bb := BoxShape3D.new()
		bb.size = Vector3(4, 3, 4)
		bl.shape_owner_add_shape(bo, bb)
	bl.shape_owner_set_transform(bo, Transform3D(Basis.IDENTITY, Vector3(2, 1.5, 2)))
	if OS.get_environment("HUNT_KIND") == "onemesh":   # the floor AND the block in ONE trimesh (a hangar's collision mesh): no box floor
		fl.free()
		var m2 := BoxMesh.new()
		m2.size = Vector3(4, 3, 4)
		var f2 := PackedVector3Array()
		for v in m2.get_faces(): f2.append(v + Vector3(2, 1.5, 2))
		for v in [Vector3(-10, 0, -10), Vector3(10, 0, -10), Vector3(10, 0, 10), Vector3(-10, 0, -10), Vector3(10, 0, 10), Vector3(-10, 0, 10)]: f2.append(v)
		var c2 := ConcavePolygonShape3D.new()
		c2.set_faces(f2)
		c2.backface_collision = OS.get_environment("HUNT_BACK") != "0"
		bl.shape_owner_clear_shapes(bo)
		bl.shape_owner_add_shape(bo, c2)
		bl.shape_owner_set_transform(bo, Transform3D.IDENTITY)
	if OS.get_environment("HUNT_KIND") == "trimesh1":   # one-sided trimesh (backface off), as an imported concave mesh
		var m1 := BoxMesh.new()
		m1.size = Vector3(4, 3, 4)
		var c1 := ConcavePolygonShape3D.new()
		c1.set_faces(m1.get_faces())
		c1.backface_collision = false
		bl.shape_owner_clear_shapes(bo)
		bl.shape_owner_add_shape(bo, c1)   # block x 0..4, z 0..4: its corner at the origin
	root.add_child(bl)
	var line := "HUNT %s side %s unstick %s depth %.3f:" % [OS.get_environment("HUNT_KIND"), str(side), str(unst), PT.depth]
	var freed := 0
	var n := 0
	for d in ds:
		for hd in [Vector3(1, 0, 0), Vector3(0, 0, 1), Vector3(1, 0, 1).normalized(), Vector3(-1, 0, 0)]:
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
			var c := Vector3(-0.35 + float(d), 0.0, -0.35 + float(d))   # axis 0.35 - d from both faces: d inside each
			if side: c = Vector3(-0.35 + float(d), 0.0, 2.0)
			b.global_position = c + Vector3(0, 0.001, 0)
			await physics_frame
			PT.nudges = 0
			PT.pinch = 0
			for k in 120:
				PT.tick(b, hd * 4.5, cs, unst)
				await physics_frame
			var q := PhysicsShapeQueryParameters3D.new()
			q.shape = cap
			q.transform = Transform3D(Basis.IDENTITY, b.global_position + Vector3(0, 0.95, 0))
			q.collision_mask = 1
			q.exclude = [b.get_rid()]
			q.margin = -0.003   # inside the block by more than 3 mm?
			var inside := not root.get_world_3d().direct_space_state.intersect_shape(q, 4).filter(func(r): return r.collider == bl).is_empty()
			n += 1
			if not inside: freed += 1
			line += " d%.2f h(%d,%d) %s/%d" % [d, int(hd.x * 10), int(hd.z * 10), "free" if not inside else "STILL_IN", PT.nudges]
			b.free()
	print(line)
	print("HUNT: %d of %d starts end clear of the block (depth %.3f)" % [freed, n, PT.depth])
	quit()
