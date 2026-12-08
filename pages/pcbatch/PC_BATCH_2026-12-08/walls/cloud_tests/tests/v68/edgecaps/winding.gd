extends SceneTree
## EDGECAPS_V68: which winding of a ConcavePolygonShape3D face collides from above (backface_collision off)? Fiction (a video game).
## A big flat triangle at y 0 in each winding; a capsule (r 0.35, h 1.9) 0.5 m above moves 1 m down, and one 0.5 m below moves 1 m up.
func _initialize() -> void:
	var V0 := Vector3(-50, 0, -50)
	var V1 := Vector3(50, 0, -50)
	var V2 := Vector3(50, 0, 50)
	var cases := {"a_V0_V2_V1 (cross up, add_ground.py)": PackedVector3Array([V0, V2, V1]), "b_V0_V1_V2 (cross down)": PackedVector3Array([V0, V1, V2])}
	var x := 0.0
	var bodies := []
	for k in cases:
		var sb := StaticBody3D.new()
		var cs := CollisionShape3D.new()
		var sh := ConcavePolygonShape3D.new()
		sh.set_faces(cases[k])
		cs.shape = sh
		sb.add_child(cs)
		sb.position = Vector3(x, 0, 0)
		root.add_child(sb)
		bodies.append([k, x])
		x += 500.0
	await physics_frame
	await physics_frame
	for b in bodies:
		for dir in [-1.0, 1.0]:
			var cb := CharacterBody3D.new()
			var c2 := CollisionShape3D.new()
			var cap := CapsuleShape3D.new()
			cap.radius = 0.35
			cap.height = 1.9
			c2.shape = cap
			cb.add_child(c2)
			root.add_child(cb)
			cb.global_position = Vector3(float(b[1]) + 10.0, 0.95 + 0.5 if dir < 0 else -0.95 - 0.5, 10.0)
			await physics_frame
			var hit := cb.test_move(cb.global_transform, Vector3(0, dir, 0))
			print("WINDING %s: moving %s from %s -> %s" % [b[0], "down" if dir < 0 else "up", "above" if dir < 0 else "below", "BLOCKED" if hit else "passes"])
			cb.queue_free()
	quit()
