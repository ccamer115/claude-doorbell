extends SceneTree
var a: Area3D
var b: CharacterBody3D
var f := 0
func _initialize() -> void:
	a = Area3D.new()
	var c := CollisionShape3D.new(); var sh := BoxShape3D.new(); sh.size = Vector3(4,4,4); c.shape = sh; a.add_child(c)
	root.add_child(a)
	b = CharacterBody3D.new()
	var c2 := CollisionShape3D.new(); var cap := CapsuleShape3D.new(); c2.shape = cap; b.add_child(c2)
	root.add_child(b)
	b.global_position = Vector3(10, 0, 0)
	PhysicsServer3D.body_set_mode(b.get_rid(), PhysicsServer3D.BODY_MODE_STATIC)
func _physics_process(_d: float) -> bool:
	f += 1
	if f == 10:
		b.global_position = Vector3(0, 0, 0)
	if f == 20:
		var q := PhysicsRayQueryParameters3D.create(Vector3(0, 0, -5), Vector3(0, 0, 5))
		var hit := root.get_world_3d().direct_space_state.intersect_ray(q)
		var m := PhysicsTestMotionParameters3D.new(); m.from = b.global_transform; m.motion = Vector3(0, -5, 0)
		print("AREA %s overlaps=%s ray_hits_body=%s mode=%s" % [ProjectSettings.get_setting("physics/3d/physics_engine"), str(a.get_overlapping_bodies()), str(hit.get("collider") == b), PhysicsServer3D.body_get_mode(b.get_rid()) if PhysicsServer3D.has_method("body_get_mode") else "?"])
		quit()
	return false
