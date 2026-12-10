extends SceneTree
const U := preload("res://fps/v61/veh/unstick.gd")
var game
func _initialize() -> void:
	game = load("res://tests/v68/edgecaps/e2_bare_game.gd").new()
	root.add_child(game)
	for i in 10: await physics_frame
	var pl: CharacterBody3D = game.player
	var space := pl.get_world_3d().direct_space_state
	for pose in [Vector3(0.77,5.3,-10.57), Vector3(0.84,5.3,-10.57), Vector3(0.95,5.3,-10.4), Vector3(0.6,5.3,-10.2)]:
		for hd in [0.0, 45.0, 90.0, 135.0, 180.0, 225.0, 270.0, 315.0]:
			for low in [true, false]:
				var r := space.intersect_ray(PhysicsRayQueryParameters3D.create(pose, pose + Vector3.DOWN * 3, 512))
				pl.global_position = r.position + Vector3.UP * 0.02
				pl.velocity = Vector3.ZERO
				var dir := Vector3(cos(deg_to_rad(hd)), 0, sin(deg_to_rad(hd)))
				pl.rotation.y = atan2(-dir.x, -dir.z)
				game.test_command = {"move": Vector2(0, -1), "lower": low}
				var n0 := U.nudges
				var p0 := pl.global_position
				for t in 45: await physics_frame
				var moved := pl.global_position.distance_to(p0)
				if moved < 0.3 or U.nudges != n0:
					print("PLACE2 stuck? %s hd %.0f low %s start %s -> %s moved %.2f nudges %d" % [str(pose), hd, str(low), str(p0.snapped(Vector3.ONE*0.01)), str(pl.global_position.snapped(Vector3.ONE*0.01)), moved, U.nudges - n0])
				game.test_command = {}
	print("PLACE2 done")
	quit()
