extends Node3D
## EDGECAPS_V68 E2 probe, bare mode (Claude2, 8 Dec 2026). Test code only. Fiction: a video game.
## A flat ground, a parked Vulture stand-in (e2_fakecraft.gd) given its walk floor by the REAL fps/v66/craftw1/loader.gd attach() -> the REAL
## aboard.gd setup() (hook line included, so edgecaps_v68 acts exactly as in the game), and a player that runs the controller's tick (ptick.gd)
## and the real unstick (PT_REAL=1), driven by test_command like fps/actors/infantry/controller.gd (move: forward = -z of the body's yaw;
## lower = crouch). inject_e2: the E2 collision file goes in the craft loader's cache for "vulture" first, so no binding switch is needed.
const PT := preload("res://tests/v68/edgecaps/ptick.gd")
const L := preload("res://fps/v66/craftw1/loader.gd")
const E2_COL := "res://assets/v66/ffx02/trebuchet_e2/trebuchet_e2-collision.json"
@export var inject_e2 := true
@export var craft_at := Vector3.ZERO
@export var craft_yaw_deg := 0.0
@export var craft_tilt_deg := Vector3.ZERO   ## ADD5 lab: pitch (x), roll (z) after the yaw
var qa_mode := false
var test_command := {}
var player: CharacterBody3D
var cs: CollisionShape3D
var craft


func _ready() -> void:
	var g := StaticBody3D.new()
	var gs := CollisionShape3D.new()
	var bx := BoxShape3D.new()
	bx.size = Vector3(400, 2, 400)
	gs.shape = bx
	gs.position = Vector3(craft_at.x, craft_at.y - 1.0, craft_at.z)
	g.add_child(gs)
	add_child(g)
	if inject_e2:
		var d = JSON.parse_string(FileAccess.get_file_as_string(E2_COL))
		L._col["vulture"] = d if d is Dictionary else {}
	craft = load("res://tests/v68/edgecaps/e2_fakecraft.gd").new()
	craft.name = "VultureStandIn"
	add_child(craft)
	craft.global_transform = Transform3D(Basis(Vector3.UP, deg_to_rad(craft_yaw_deg)) * Basis.from_euler(craft_tilt_deg * (PI / 180.0)), craft_at)
	craft.build(L.collision("vulture"))
	L.attach(craft)   # the game's controller.gd setup() call: a node "CraftW1" (aboard.gd) on the craft, then setup(craft)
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
	player.global_position = craft_at + Vector3(0, 0.1, 30)


func _physics_process(_d: float) -> void:
	if OS.get_environment("CRAFT_BOB") != "" and craft != null:   # ADD5 lab: the craft bobs (m, 1.3 Hz) / drifts
		var bob := float(OS.get_environment("CRAFT_BOB"))
		craft.global_position = craft_at + Vector3(0, bob * sin(Engine.get_physics_frames() / 60.0 * TAU * 1.3), 0)
	var low := bool(test_command.get("lower", false))
	var h := (float(OS.get_environment("CROUCH_H")) if OS.get_environment("CROUCH_H") != "" else 1.15) if low else 1.9   # ADD5 lab: CROUCH_H
	if absf((cs.shape as CapsuleShape3D).height - h) > 0.01:
		(cs.shape as CapsuleShape3D).height = h
		cs.position.y = h / 2.0
	var mv: Vector2 = test_command.get("move", Vector2.ZERO)
	var spd := 2.4 if low else 4.5
	var fwd := Vector3(-sin(player.rotation.y), 0, -cos(player.rotation.y))
	var right := Vector3(cos(player.rotation.y), 0, -sin(player.rotation.y))
	var wish := (fwd * -mv.y + right * mv.x) * spd
	PT.tick(player, wish, cs, true, bool(test_command.get("jump", false)))
