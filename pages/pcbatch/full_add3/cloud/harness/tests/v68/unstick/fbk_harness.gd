extends "res://tests/v68/unstick/fbwalk.gd"
## ADD3 cloud harness: runs fbwalk.gd's own _press95k() (the shipped code) on the PC's Rim-ON #95 dump, with a stand-in player that moves by
## ptick.gd (PT_REAL=1: the real fps/v61/veh/unstick.gd) from game.test_command. Not the real controller. Fiction: a video game.
##   godot --headless --fixed-fps 60 --path . --script res://tests/v68/unstick/fbk_harness.gd -- dump=<json>
const EW = preload("res://tests/v68/edgecaps/edge_world.gd")
const PT = preload("res://tests/v68/edgecaps/ptick.gd")
var HXh := Transform3D.IDENTITY
var cs: CollisionShape3D
var bodies := {}

func _initialize() -> void:
	var a := {}
	for s in OS.get_cmdline_user_args():
		var kv := String(s).split("=", true, 1)
		a[kv[0]] = kv[1] if kv.size() > 1 else "1"
	var D = JSON.parse_string(FileAccess.get_file_as_string(String(a.dump)))
	for rec in D.shapes:
		if String(rec.node).ends_with("hull/Body"):
			HXh = EW._xf(rec.body_xf)
	EW.build(root, D, 1 | 4 | 512, bodies)
	PT.HX = HXh
	game = load("res://tests/v68/unstick/fbk_game.gd").new()
	root.add_child(game)
	var b := PT.new_body()
	b.collision_layer = 2
	b.collision_mask = 1 | 4 | 512
	b.floor_snap_length = 0.5
	b.floor_constant_speed = true
	b.platform_on_leave = CharacterBody3D.PLATFORM_ON_LEAVE_DO_NOTHING
	cs = CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.35
	cap.height = 1.9
	cs.shape = cap
	cs.position.y = 0.95
	b.add_child(cs)
	root.add_child(b)
	b.capsule = cs
	b.global_position = HXh * Vector3(-1.0, 1.5, 6.0)
	game.player = b
	physics_frame.connect(_tick_player)
	_go.call_deferred()

func _tick_player() -> void:
	var pl: CharacterBody3D = game.player
	var mv: Vector2 = game.test_command.get("move", Vector2.ZERO)
	var wish := Vector3.ZERO
	if mv.length() > 0.1:
		wish = (-pl.global_basis.z * -mv.y + pl.global_basis.x * mv.x).normalized() * 4.5
		wish.y = 0.0
	PT.tick(pl, wish, cs)

func _go() -> void:
	for i in 3: await physics_frame
	load("res://sim/v66/desert/terrain.gd").space = root.get_world_3d().direct_space_state
	await _press95k(HXh, U.nudges, U.touch_skips, 0, 0)
