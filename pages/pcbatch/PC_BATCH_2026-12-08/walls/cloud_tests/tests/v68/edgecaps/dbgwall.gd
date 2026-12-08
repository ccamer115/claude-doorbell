extends SceneTree
## EDGECAPS_V68 walls: tick-by-tick trace of one body (whyblock's body + tick) on a dump. Fiction: a video game.
##   ... --script res://tests/v68/edgecaps/dbgwall.gd -- dump=<json> at=x,y,z [dir=0] [h=1.9] [ticks=20] [mask=517]
const EW = preload("res://tests/v68/edgecaps/edge_world.gd")
var bodies := {}
func _initialize() -> void:
	_run.call_deferred()
func _run() -> void:
	var a := {}
	for s in OS.get_cmdline_user_args():
		var kv := String(s).split("=", true, 1)
		a[kv[0]] = kv[1] if kv.size() > 1 else "1"
	var D = JSON.parse_string(FileAccess.get_file_as_string(String(a.dump)))
	var mask := int(a.get("mask", "517"))
	EW.build(root, D, mask, bodies)
	for i in 3: await physics_frame
	var p := String(a.at).split(",")
	var at := Vector3(float(p[0]), float(p[1]), float(p[2]))
	var h := float(a.get("h", "1.9"))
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
	var an := deg_to_rad(float(a.get("dir", "0")))
	var wish := Vector3(cos(an), 0, sin(an)) * 4.5
	for k in int(a.get("ticks", "20")):
		var w := Vector3.ZERO if k < 10 else wish
		var dt := 1.0 / 60.0
		var acc := 48.0 if b.is_on_floor() else 9.0
		b.velocity.x = move_toward(b.velocity.x, w.x, acc * dt)
		b.velocity.z = move_toward(b.velocity.z, w.z, acc * dt)
		if b.is_on_floor(): b.velocity.y = 0.0
		else: b.velocity.y -= 18.0 * dt
		var v0 := b.velocity
		b.move_and_slide()
		var col := []
		for i in b.get_slide_collision_count():
			var c := b.get_slide_collision(i)
			var sh = c.get_collider_shape()
			col.append("#%s n%s at%s d%.4f" % [str(sh.get_meta("s")) if sh is Node and sh.has_meta("s") else "?", str(c.get_normal().snapped(Vector3.ONE * 0.01)), str((c.get_position() - at).snapped(Vector3.ONE * 0.001)), c.get_depth()])
		print("T%02d pos%s v_in%s v_out%s floor %s wall %s ceil %s real %s | %s" % [k, str((b.global_position - at).snapped(Vector3.ONE * 0.0001)), str(v0.snapped(Vector3.ONE * 0.01)), str(b.velocity.snapped(Vector3.ONE * 0.01)), b.is_on_floor(), b.is_on_wall(), b.is_on_ceiling(), str(b.get_real_velocity().snapped(Vector3.ONE * 0.01)), "; ".join(col)])
		await physics_frame
	quit(0)
