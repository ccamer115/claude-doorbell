extends SceneTree
## EDGECAPS_V68 Anvil lab: box stairs (one box per tread, as the Anvil art collision) of rise r and run 0.5 m on flat ground, and the same
## flight with a ramp from nosing to nosing (ramp=1): does the player's tick (no step-up, snap 0.5, 45 deg) walk up? Fiction (a video game).
const PT = preload("res://tests/v68/edgecaps/ptick.gd")
func _initialize() -> void:
	_run.call_deferred()
func _box(parent: Node3D, c: Vector3, s: Vector3) -> void:
	var cs := CollisionShape3D.new()
	var b := BoxShape3D.new()
	b.size = s
	cs.shape = b
	cs.position = c
	parent.add_child(cs)
func _run() -> void:
	var ramp := "ramp=1" in OS.get_cmdline_user_args()
	var row := 0
	for r: float in [0.05, 0.08, 0.10, 0.11, 0.12, 0.15, 0.20]:
		var z0 := row * 6.0
		row += 1
		var sb := StaticBody3D.new()
		root.add_child(sb)
		_box(sb, Vector3(0, -0.5, z0), Vector3(40, 1, 3))
		for k in 10:
			var top: float = r * (k + 1)
			_box(sb, Vector3(0.25 + 0.5 * k + 0.25, top - 0.14, z0), Vector3(0.5, 0.28, 3))   # 0.28 m deep tread boxes as the Command stair
		_box(sb, Vector3(5.5 + 5.0, r * 10 - 0.25, z0), Vector3(10, 0.5, 3))   # top landing
		if ramp:
			var cv := ConvexPolygonShape3D.new()
			var p := PackedVector3Array()
			for zz in [-1.5, 1.5]:
				p.append(Vector3(-0.25, 0.0, z0 + zz)); p.append(Vector3(4.75, r * 10, z0 + zz)); p.append(Vector3(5.5, r * 10, z0 + zz)); p.append(Vector3(5.5, r * 10 - 0.3, z0 + zz)); p.append(Vector3(-0.25, -0.05, z0 + zz))
			cv.points = p
			var cs := CollisionShape3D.new()
			cs.shape = cv
			var rb := StaticBody3D.new()
			rb.collision_layer = 512
			root.add_child(rb)
			rb.add_child(cs)
	for i in 3: await physics_frame
	row = 0
	for r: float in [0.05, 0.08, 0.10, 0.11, 0.12, 0.15, 0.20]:
		var z0 := row * 6.0
		row += 1
		for hs in [[1.9, 4.5], [1.15, 2.4]]:
			var b := PT.new_body()
			b.collision_layer = 2
			b.collision_mask = 1 | 4 | 512
			b.floor_snap_length = 0.5
			b.floor_constant_speed = true
			var cs := CollisionShape3D.new()
			var cap := CapsuleShape3D.new()
			cap.radius = 0.35
			cap.height = hs[0]
			cs.shape = cap
			cs.position.y = hs[0] / 2.0
			b.add_child(cs)
			root.add_child(b)
			b.global_position = Vector3(-2.0, 0.02, z0)
			for k in 180:
				PT.tick(b, Vector3(hs[1], 0, 0), cs)
				await physics_frame
			print("STAIRLAB %s rise %.2f h %.2f: end x %.2f y %.2f (top %.2f) %s" % ["ramp" if ramp else "boxes", r, hs[0], b.global_position.x, b.global_position.y, r * 10, "UP" if b.global_position.y > r * 10 - 0.05 else "STOP"])
			b.queue_free()
	quit(0)
