extends SceneTree
var bodies := []
var n := 100
var mode := "teleport"
var t := 0
var acc := 0
var cnt := 0
var tz := 0
func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--mode="): mode = a.substr(7)
		if a.begins_with("--n="): n = int(a.substr(4))
	var floor := StaticBody3D.new()
	var cs := CollisionShape3D.new()
	var hm := HeightMapShape3D.new()
	hm.map_width = 513; hm.map_depth = 513
	var data := PackedFloat32Array(); data.resize(513*513)
	for i in data.size(): data[i] = sin(i * 0.01) * 2.0
	hm.map_data = data
	cs.shape = hm
	floor.add_child(cs)
	floor.scale = Vector3(4, 1, 4)
	root.add_child(floor)
	for i in n:
		var b: CollisionObject3D = StaticBody3D.new() if mode.begins_with("static") else (Area3D.new() if mode.begins_with("area") else CharacterBody3D.new())
		var c := CollisionShape3D.new()
		var cap := CapsuleShape3D.new(); cap.radius = 0.4; cap.height = 1.8
		c.shape = cap
		b.add_child(c)
		b.collision_layer = 2
		b.collision_mask = 0 if mode.ends_with("nomask") else 1
		if mode.ends_with("nolayer"):
			b.collision_layer = 0
			b.collision_mask = 0
		root.add_child(b)
		b.global_position = Vector3((i % 10) * 3.0, 5.0, (i / 10) * 3.0)
		if mode.begins_with("cbstatic"):
			PhysicsServer3D.body_set_mode(b.get_rid(), PhysicsServer3D.BODY_MODE_STATIC)
		bodies.append(b)
	var z := Node.new()
	z.set_script(load("res://z.gd"))
	root.add_child(z)
	tz = 0
func _physics_process(_d: float) -> bool:
	t += 1
	if mode != "still":
		for i in bodies.size():
			var b: CollisionObject3D = bodies[i]
			var p := Vector3((i % 10) * 3.0 + sin(t * 0.02 + i) * 2.0, 5.0, (i / 10) * 3.0 + t * 0.01)
			if mode.begins_with("noop"):
				continue
			if mode.begins_with("server"):
				PhysicsServer3D.body_set_state(b.get_rid(), PhysicsServer3D.BODY_STATE_TRANSFORM, Transform3D(Basis(), p))
				continue
			b.global_position = p
	return false
