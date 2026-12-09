extends SceneTree
const U := preload("res://fps/v61/veh/unstick.gd")
var game
var walk_no := 7
var phase := "LAB"
var put_frame := 0
func _zone(le: Vector3) -> String:
	return "wedge" if absf(le.x) <= 1.6 and le.z >= -11.6 and le.z <= -8.0 else ""
func _initialize() -> void:
	game = load("res://tests/v68/edgecaps/e2_bare_game.gd").new()
	game.craft_yaw_deg = 31.0
	game.craft_at = Vector3(5, 0, 3)
	root.add_child(game)
	for i in 10: await physics_frame
	var pl: CharacterBody3D = game.player
	var sdw = load("res://tests/v68/edgecaps/sdwatch_68.gd").new()
	sdw.setup(self, pl, game.craft)
	root.add_child(sdw)
	# a crouched body sunk 3 cm into the screen lip, pushing into it
	pl.global_position = game.craft.to_global(Vector3(1.8, 4.0, -11.2))
	pl.rotation.y = game.craft.rotation.y + PI * 0.15
	game.test_command = {"move": Vector2(0, -1), "lower": true}
	game.test_command = {"lower": true}
	for t in 3: await physics_frame
	for pre in [Vector3(1.24, 5.15, -10.77), Vector3(1.8, 4.6, -11.0)]:
		U.last_nudge = Vector3(-0.4, 0, 0)
		pl.global_position = game.craft.to_global(pre) + U.last_nudge
		print("LABWHO direct: ", sdw._who())
	print("LABWHO nudges ", U.nudges, " ", sdw.summary())
	quit()
