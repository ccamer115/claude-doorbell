## C2 scratch (n01/n02): the fly-in start, then real keys: arm w = W+Shift held; arm dive = W+Shift held and the nose pushed down with the mouse.
## Prints the time the craft first comes within 400 m (flat) of the pad. Fiction: a video game. Test-only.
extends "res://tests/v69flyin/ri_flyin.gd"

func _row_start() -> void:
	_where = "keys"
	var arm := OS.get_environment("C2_ARM")
	var home: Vector3 = fly.home.origin
	RI.key(KEY_W, true)
	RI.key(KEY_SHIFT, true)
	var reached := -1.0
	for i in range(121):
		var p: Vector3 = craft.global_position
		var d := Vector2(p.x - home.x, p.z - home.z).length()
		if reached < 0.0 and d < 400.0: reached = i * 0.5
		if i % 2 == 0 or reached >= 0.0 or i < 12:
			print("KTRACE %s t=%.1f y=%.0f agl=%.0f pad=%.0f spd=%.0f pitch=%.0f fs=%s out=%s msg=%s" % [arm, i * 0.5, p.y, agl(), d, (craft.velocity as Vector3).length(), rad_to_deg(craft.rotation.x), String(craft.flight_state), String(fly.outcome), String(craft.get("flight_message"))])
		if reached >= 0.0 or String(fly.phase) == "crashed": break
		if arm == "space" and i == 4:
			await RI.hold(self, KEY_SPACE, 20)
		elif arm == "z" and i == 4:
			await RI.tap(self, KEY_Z, 4)
		elif arm == "dive" and i < 4:
			await RI.look_over(self, Vector2(0, 220), 30)
		else:
			await RI.seconds(self, 0.5)
	_finish("PASS", "arm %s reached 400 m of the pad at %.1f s" % [arm, reached])
