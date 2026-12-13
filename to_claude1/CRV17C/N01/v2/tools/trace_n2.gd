## N01 v2 scratch (test-only): the fly-in start with the PC's refused seat entry forced (C2_FORCE_DIRECT=1) or the normal entry.
## C2_ARM hands = hands-off; aim = W + boost, nose held on the line to the pad (max -60 deg), level out under 600 m AGL.
## Prints the fog that stands between the camera and the ground below / the pad (Godot exponential fog: 1 - exp(-density * d)).
extends "res://tests/v69flyin/ri_flyin.gd"

func _initialize() -> void:
	var o := OS.get_environment("C2_OVR")
	if o != "":
		FL.override = JSON.parse_string(o)
	super._initialize()


func _row_start() -> void:
	var arm := OS.get_environment("C2_ARM")
	var home: Vector3 = fly.home.origin
	var pos = game.possession
	var cam0 := root.get_viewport().get_camera_3d()
	var env: Environment = null
	var we := root.get_viewport().world_3d
	if we != null and we.environment != null: env = we.environment
	if env == null and cam0 != null and cam0.environment != null: env = cam0.environment
	for n in game.find_children("*", "WorldEnvironment", true, false):
		env = (n as WorldEnvironment).environment
	var dens := env.fog_density if env != null and env.fog_enabled else 0.0
	print("N2 START arm=%s direct=%s seat=%s mode=%s player_active=%s cam=%s camfar=%.0f fog_on=%s fog_density=%.5f msg='%s' occupied=%s start_dist=%.0f start_agl=%.0f y=%.0f" % [arm,
		OS.get_environment("C2_FORCE_DIRECT"), str(seated()), String(pos.mode), str(game.player.is_physics_processing()), String(cam0.name) if cam0 else "-",
		cam0.far if cam0 else 0.0, str(env.fog_enabled) if env else "-", dens, String(pos.message), str(craft.occupied), float(fly.start_dist), float(fly.start_agl), craft.global_position.y])
	var reached := -1.0
	var over := -1.0
	var see := -1.0
	var t1600 := -1.0
	var maxspd := 0.0
	var tick := 0
	while tick < 60 * 120:
		var p: Vector3 = craft.global_position
		var d := Vector2(p.x - home.x, p.z - home.z).length()
		var a := agl()
		if arm == "aim":
			var want := -minf(60.0, rad_to_deg(atan2(maxf(a - 300.0, 0.0), maxf(d, 1.0))))
			if a < 600.0: want = 0.0
			game.test_command = {"move": Vector2(0, -1), "boost": a > 600.0}
			var pd := rad_to_deg(craft.rotation.x)
			if pd > want + 2.0: craft.request_pitch(-0.04)
			elif pd < want - 2.0: craft.request_pitch(0.04)
		var cam := root.get_viewport().get_camera_3d()
		var cp: Vector3 = cam.global_position if cam != null else p
		var slant := cp.distance_to(home)
		var fog_pad := 1.0 - exp(-dens * slant)
		var fog_down := 1.0 - exp(-dens * maxf(cp.y - float(Terrain.height_at(cp.x, cp.z)), 0.0))
		if see < 0.0 and fog_pad < 0.8: see = tick / 60.0
		if over < 0.0 and d < 400.0: over = tick / 60.0
		if t1600 < 0.0 and d <= 1600.0: t1600 = tick / 60.0
		maxspd = maxf(maxspd, (craft.velocity as Vector3).length())
		if tick % 120 == 0:
			print("N2 t=%.0f y=%.0f agl=%.0f pad=%.0f slant=%.0f spd=%.0f pitch=%.0f fog_pad=%.0f%% fog_down=%.0f%% seat=%s mode=%s fs=%s phase=%s" % [tick / 60.0, p.y, a, d, slant,
				(craft.velocity as Vector3).length(), rad_to_deg(craft.rotation.x), 100.0 * fog_pad, 100.0 * fog_down, str(seated()), String(pos.mode), String(craft.flight_state), String(fly.phase)])
		if d < 400.0 and a < 500.0 and reached < 0.0:
			reached = tick / 60.0
			break
		if String(fly.phase) != "fly" or not seated():
			print("N2 left fly at t=%.1f phase=%s seat=%s" % [tick / 60.0, String(fly.phase), str(seated())]); break
		await physics_frame
		tick += 1
	_finish("PASS", "arm %s direct=%s: pad under 80%% fog at %.1f s, over the pad (<400 m) at %.1f s, at the base (<400 m, <500 m AGL) at %.1f s, base drop range (1,600 m) at %.1f s, top speed %.0f m/s, ovr %s" % [arm, OS.get_environment("C2_FORCE_DIRECT"), see, over, reached, t1600, maxspd, OS.get_environment("C2_OVR")])
