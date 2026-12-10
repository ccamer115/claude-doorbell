## Probe (diagnosis only): parked craft supports, disabled-while-parked skid, nose-in no-crash. Fiction: a video game.
extends SceneTree
const UNPAUSE := "res://tests/v66common/unpause_v66.gd"
const AirDmg := preload("res://fps/v66/crash/airdmg.gd")
var row := ""
var who := "longsword"
var game = null
var done := false
var Terrain = null

func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		var s := String(a)
		if s.begins_with("--row="): row = s.substr(6)
		elif s.begins_with("--craft="): who = s.substr(8)
	root.size = Vector2i(1280, 720)
	game = (load("res://fps/scenes/main.tscn") as PackedScene).instantiate()
	if game.get("force_qa") != null: game.set("force_qa", true)
	root.add_child(game)
	create_timer(900).timeout.connect(func(): _fin("watchdog"))
	_run.call_deferred()

func _fin(t: String) -> void:
	if done: return
	done = true
	print("PROBE-END: " + t)
	quit(0)

func frames(n: int) -> void:
	for i in n:
		if bool(game.get("paused")): load(UNPAUSE).unpause(game)
		await physics_frame

func gh(p: Vector3) -> float:
	return float(Terrain.height_at(p.x, p.z))

func info(c) -> String:
	var p: Vector3 = c.global_position
	return "%s aid=%s fs=%s landed=%s sup=%d pos=(%.1f,%.2f,%.1f) terr=%.2f v=%.2f ps=%.1f air=%s paused=%s still=%s far=%s settle=%s" % [c.name, str(c.get("actor_id")), str(c.get("flight_state")), str(c.get("landed")), int(c.support_count()), p.x, p.y, p.z, gh(p), (c.velocity as Vector3).length(), float(c.get("plane_speed")), AirDmg.state(c) if AirDmg.is_craft(c) else "-", str(c.get("paused")), str(c.get_meta("desert_still_v66", -1)), str(c.get_meta("desert_far_v66", "-")), str(c.get_meta("desert_settle_v66", -1))]

func gear(c) -> void:
	var space: PhysicsDirectSpaceState3D = c.get_world_3d().direct_space_state
	var reach: float = load("res://fps/v66/bfflight/land.gd").reach(c)
	var ex = load("res://fps/v66/pelmode/pelmode.gd").gear_ex(c)
	for p in c.gear:
		var a: Vector3 = c.to_global(p)
		var q := PhysicsRayQueryParameters3D.create(a + Vector3.UP * 0.15, a - Vector3.UP * reach, 1 | 4, ex)
		var h := space.intersect_ray(q)
		var q2 := PhysicsRayQueryParameters3D.create(a + Vector3.UP * 0.15, a - Vector3.UP * 60.0, 1 | 4, ex)
		var h2 := space.intersect_ray(q2)
		print("  gear %s at y %.2f reach %.2f hit=%s n=%s | long: %s y=%s n=%s col=%s layer=%s" % [str(p), a.y, reach, str(not h.is_empty()), str(h.normal) if not h.is_empty() else "-",
			str(not h2.is_empty()), str(h2.position.y) if not h2.is_empty() else "-", str(h2.normal) if not h2.is_empty() else "-",
			str(h2.collider.name) if not h2.is_empty() else "-", str(h2.collider.get("collision_layer")) if not h2.is_empty() else "-"])

func find(aid: String):
	for c in game.aircraft:
		if is_instance_valid(c) and String(c.get("actor_id")) == aid:
			return c
	return null

func mrows(c) -> void:
	var m = load("res://fps/v66/crash/mgr.gd").get_for(game, c)
	if m != null:
		for r in m.log_rows: print("  mgr: " + str(r))
		print("  crushed=%d" % int(m.crushed))

func _run() -> void:
	Terrain = load("res://sim/v66/desert/terrain.gd")
	await frames(240)
	print("PROBE aircraft %d" % game.aircraft.size())
	if row == "pad":
		for c in game.aircraft:
			if is_instance_valid(c): print("T0 " + info(c)); gear(c)
		await frames(600)
		for c in game.aircraft:
			if is_instance_valid(c): print("T10 " + info(c))
		_fin("pad")
		return
	if row == "park":
		var c = find(who)
		if c == null: _fin("no craft " + who); return
		print("before " + info(c)); gear(c)
		AirDmg.disable(game, c, "engine_l", {"label": "probe"})
		var s: Dictionary = AirDmg.st(c)
		var p0: Vector3 = c.global_position
		var vmax := 0.0
		for i in 600:
			await frames(1)
			if not is_instance_valid(c): print("freed at %d" % i); break
			vmax = maxf(vmax, (c.velocity as Vector3).length())
			if i % 30 == 0: print("t%.1f %s grounded=%s dsv=%s msg=%s" % [i / 60.0, info(c), str(s.get("ds_grounded")), str(s.get("ds_v")), str(c.get("flight_message"))])
		print("vmax %.1f moved %.1f" % [vmax, (c.global_position - p0).length() if is_instance_valid(c) else -1.0])
		mrows(c)
		_fin("park")
		return
	if row == "nosein":
		var fly = root.get_node_or_null("DropInV67")
		var c = fly.craft if fly != null else null
		if c == null: _fin("no flyin craft"); return
		await frames(60)
		var pitch := deg_to_rad(float(OS.get_environment("PROBE_PITCH")) if OS.get_environment("PROBE_PITCH") != "" else -40.0)
		var spd := float(OS.get_environment("PROBE_SPEED")) if OS.get_environment("PROBE_SPEED") != "" else 117.0
		var agl0 := float(OS.get_environment("PROBE_AGL")) if OS.get_environment("PROBE_AGL") != "" else 70.0
		var at: Vector3 = c.global_position
		var yaw: float = c.rotation.y
		c.global_transform = Transform3D(Basis.from_euler(Vector3(pitch, yaw, 0.0)), Vector3(at.x, gh(at) + agl0, at.z))
		var fwd: Vector3 = -c.global_basis.z
		c.velocity = fwd * spd
		c.plane_speed = spd
		c.look_pitch = c.rotation.x
		c.look_yaw = c.rotation.y
		print("placed " + info(c) + " pm=%d can=%s survclear=%s layer=%d mask=%d" % [c.process_mode, str(c.can_process()), str(c.has_meta("survclear_v67")), c.collision_layer, c.collision_mask])
		for i in 360:
			await frames(1)
			if not is_instance_valid(c): print("freed"); break
			if i >= 38 and i <= 44 and c.cp66_proxy != null:
				var pp: CharacterBody3D = c.cp66_proxy
				var kc: KinematicCollision3D = pp.move_and_collide(c.velocity / 60.0, true)
				print("   MC test: %s" % (("hit %s n=%s depth=%.3f" % [str((kc.get_collider() as Node).get_path()) if kc.get_collider() is Node else "?", str(kc.get_normal()), kc.get_depth()]) if kc != null else "none"))
				var sp: PhysicsDirectSpaceState3D = c.get_world_3d().direct_space_state
				for cs in pp.get_children():
					if cs is CollisionShape3D:
						var q := PhysicsShapeQueryParameters3D.new()
						q.shape = cs.shape
						q.transform = pp.global_transform * cs.transform
						q.collision_mask = 1
						for hh in sp.intersect_shape(q, 8):
							print("   overlap box %s: %s" % [cs.name, str((hh.collider as Node).get_path()) if hh.collider is Node else "?"])
				print("   proxy at %s craft at %s on_floor=%s on_wall=%s ceil=%s mode=%d vel=%s realv=%s maxsl=%d margin=%.3f snap=%.2f pm=%d" % [str(pp.global_position), str(c.global_position), str(pp.is_on_floor()), str(pp.is_on_wall()), str(pp.is_on_ceiling()), pp.motion_mode, str(pp.velocity), str(pp.get_real_velocity()), pp.max_slides, pp.safe_margin, pp.floor_snap_length, pp.process_mode]); print("   pcan=%s inside=%s space=%s" % [str(pp.can_process()), str(pp.is_inside_tree()), str(PhysicsServer3D.body_get_space(pp.get_rid()))])
				if i == 42:
					var b0 := pp.global_position
					pp.velocity = c.velocity
					pp.move_and_slide()
					print("   TRY grounded slide: moved %.3f cols %d" % [(pp.global_position - b0).length(), pp.get_slide_collision_count()])
					pp.global_position = b0
					pp.motion_mode = CharacterBody3D.MOTION_MODE_FLOATING
					pp.velocity = c.velocity
					pp.move_and_slide()
					print("   TRY floating slide: moved %.3f cols %d" % [(pp.global_position - b0).length(), pp.get_slide_collision_count()])
					pp.global_position = b0
					pp.motion_mode = CharacterBody3D.MOTION_MODE_GROUNDED
			if (i >= 33 and i <= 80) or i % 6 == 0 or i < 12:
				print("   dbg cnt=%d crashes=%d closing=%.1f real=%.1f rotblk=%s src=%s hull=%.0f cd=%.2f" % [int(c.cp66_count()), int(c.crashes), float(c.crash_closing), float(c.real_speed), str(c.get("rotation_blocked")), str(c.cp66_src.name) if c.cp66_src != null and is_instance_valid(c.cp66_src) else "-", float(c.hull_hp), float(c.crash_cd)])
				print("t%.2f %s agl=%.1f vy=%.1f crash=%s msg=%s nose=%.1f" % [i / 60.0, info(c), c.global_position.y - gh(c.global_position), (c.velocity as Vector3).y, str(c.get("crash_state")), str(c.get("flight_message")), rad_to_deg(asin(clampf((-c.global_basis.z as Vector3).y, -1, 1)))])
		mrows(c)
		_fin("nosein")
		return
	_fin("unknown row")
