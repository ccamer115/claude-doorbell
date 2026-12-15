extends SceneTree
var b: CharacterBody3D
var f := 0
var stat := false
func _initialize() -> void:
	stat = OS.get_cmdline_user_args().has("--static")
	var fl := StaticBody3D.new(); var c := CollisionShape3D.new(); var sh := BoxShape3D.new(); sh.size = Vector3(50,1,50); c.shape = sh; fl.add_child(c); root.add_child(fl)
	var w := StaticBody3D.new(); var cw := CollisionShape3D.new(); var shw := BoxShape3D.new(); shw.size = Vector3(1,5,10); cw.shape = shw; w.add_child(cw); root.add_child(w); w.position = Vector3(3, 2, 0)
	b = CharacterBody3D.new()
	var c2 := CollisionShape3D.new(); var cap := CapsuleShape3D.new(); c2.shape = cap; b.add_child(c2)
	root.add_child(b)
	b.position = Vector3(0, 3, 0.3)
	if stat:
		PhysicsServer3D.body_set_mode(b.get_rid(), PhysicsServer3D.BODY_MODE_STATIC)
func _physics_process(dt: float) -> bool:
	f += 1
	b.velocity.y -= 9.8 * dt
	b.velocity.x = 4.0
	b.move_and_slide()
	if f % 30 == 0:
		print("MAS static=%s f=%d p=%s floor=%s cols=%d" % [stat, f, str(b.global_position.snapped(Vector3.ONE*0.0001)), b.is_on_floor(), b.get_slide_collision_count()])
	if f == 120:
		quit()
	return false
