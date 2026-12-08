extends Node3D
## STUB game (cloud smoke only): flat ground, the real (patched) Anvil layout, and a player that runs the controller's tick (ptick.gd) and the
## real unstick, driven by test_command like fps/actors/infantry/controller.gd (move: forward = -z of the body's yaw; lower = crouch).
const PT := preload("res://tests/v68/edgecaps/ptick.gd")
var qa_mode := false
var test_command := {}
var player: CharacterBody3D
var cs: CollisionShape3D
func _ready() -> void:
	var g := StaticBody3D.new()
	var gs := CollisionShape3D.new()
	var bx := BoxShape3D.new()
	bx.size = Vector3(800, 2, 800)
	gs.shape = bx
	gs.position.y = -1.0
	g.add_child(gs)
	add_child(g)
	var an = load("res://fps/v66/desert/stub_anvil.gd").new()
	add_child(an)
	an.setup(self)
	player = PT.new_body()
	player.collision_layer = 2
	player.collision_mask = 1 | 4 | 512
	player.floor_snap_length = 0.5
	player.floor_constant_speed = true
	player.platform_on_leave = CharacterBody3D.PLATFORM_ON_LEAVE_DO_NOTHING
	cs = CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.35
	cap.height = 1.9
	cs.shape = cap
	cs.position.y = 0.95
	player.add_child(cs)
	add_child(player)
	player.global_position = Vector3(0, 0.1, 60)
func _physics_process(_d: float) -> void:
	var low := bool(test_command.get("lower", false))
	var h := 1.15 if low else 1.9
	if absf((cs.shape as CapsuleShape3D).height - h) > 0.01:
		(cs.shape as CapsuleShape3D).height = h
		cs.position.y = h / 2.0
	var mv: Vector2 = test_command.get("move", Vector2.ZERO)
	var spd := 2.4 if low else 4.5
	var fwd := Vector3(-sin(player.rotation.y), 0, -cos(player.rotation.y))
	var right := Vector3(cos(player.rotation.y), 0, -sin(player.rotation.y))
	var wish := (fwd * -mv.y + right * mv.x) * spd
	PT.tick(player, wish, cs, true, bool(test_command.get("jump", false)))
