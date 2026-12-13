## C2 scratch (n01): the ri_flyin start row, then 40 s hands-off with a trace every 0.5 s. Fiction: a video game. Test-only.
extends "res://tests/v69flyin/ri_flyin.gd"

func _row_start() -> void:
	_where = "trace"
	var home: Vector3 = fly.home.origin
	for i in range(81):
		var p: Vector3 = craft.global_position
		var cam := root.get_viewport().get_camera_3d()
		var cp: Vector3 = cam.global_position if cam != null else Vector3.ZERO
		print("TRACE t=%.1f pos=(%.0f,%.0f,%.0f) agl=%.0f pad=%.0f spd=%.0f fs=%s seat=%s mode=%s cam=%s camy=%.0f camd=%.0f fly=%s/%s out=%s" % [i * 0.5, p.x, p.y, p.z, agl(),
			Vector2(p.x - home.x, p.z - home.z).length(), (craft.velocity as Vector3).length(), String(craft.flight_state), str(seated()), String(game.possession.mode),
			String(cam.name) if cam != null else "-", cp.y, cp.distance_to(p), String(fly.state), String(fly.phase), String(fly.outcome)])
		await RI.seconds(self, 0.5)
	_finish("PASS", "trace done")
