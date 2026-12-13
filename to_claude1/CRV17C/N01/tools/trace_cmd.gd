## C2 scratch (n02): the fly-in start flown through the game's own command (the gauge runs in QA mode, so keys go via test_command).
## C2_ARM full = W + boost; dive<N> = W + boost and the nose pushed to -N deg, then held there. Fiction: a video game. Test-only.
extends "res://tests/v69flyin/ri_flyin.gd"

func _row_start() -> void:
	var arm := OS.get_environment("C2_ARM")
	var want := -float(arm.substr(4)) if arm.begins_with("dive") else -20.0
	var home: Vector3 = fly.home.origin
	var reached := -1.0
	var tick := 0
	while tick < 60 * 60:
		game.test_command = {"move": Vector2(0, -1), "boost": true}
		var pd := rad_to_deg(craft.rotation.x)
		if pd > want + 2.0: craft.request_pitch(-0.04)
		elif pd < want - 2.0: craft.request_pitch(0.04)
		var p: Vector3 = craft.global_position
		var d := Vector2(p.x - home.x, p.z - home.z).length()
		if tick % 60 == 0:
			print("CTRACE %s t=%.0f y=%.0f pad=%.0f spd=%.0f pitch=%.0f thr=%.2f fs=%s msg=%s" % [arm, tick / 60.0, p.y, d, (craft.velocity as Vector3).length(), pd, float(craft.throttle), String(craft.flight_state), String(craft.flight_message)])
		if d < 400.0 and reached < 0.0:
			reached = tick / 60.0
			break
		if String(fly.phase) == "crashed" or p.y < 50.0:
			print("CTRACE %s ground/crash at t=%.1f pad=%.0f" % [arm, tick / 60.0, d]); break
		await physics_frame
		tick += 1
	_finish("PASS", "arm %s within 400 m of the pad at %.1f s" % [arm, reached])
