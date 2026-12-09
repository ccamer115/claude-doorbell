extends SceneTree
const U := preload("res://fps/v61/veh/unstick.gd")
var game
func _initialize() -> void:
	game = load("res://tests/v68/edgecaps/e2_bare_game.gd").new()
	root.add_child(game)
	for i in 10: await physics_frame
	var pl: CharacterBody3D = game.player
	for pose in [Vector3(1.3,5.17,-10.85), Vector3(1.22,5.15,-10.98), Vector3(1.09,5.01,-10.75)]:
		for hd in [270.0, 292.5, 315.0, 337.5, 0.0]:
			pl.global_position = pose
			pl.velocity = Vector3.ZERO
			var dir := Vector3(cos(deg_to_rad(hd)), 0, sin(deg_to_rad(hd)))
			pl.rotation.y = atan2(-dir.x, -dir.z)
			game.test_command = {"move": Vector2(0, -1), "lower": true}
			var n0 := U.nudges
			var fl := 0
			for t in 60:
				await physics_frame
				if pl.is_on_floor(): fl += 1
			print("PLACE %s hd %.1f -> %s floor ticks %d nudges %d" % [str(pose), hd, str(pl.global_position.snapped(Vector3.ONE*0.01)), fl, U.nudges - n0])
	quit()
