## TEMP film script (not shipped): hawkfloat_v70 before/after. Fiction: a video game.
extends SceneTree

const HFL := preload("res://fps/v70/hawkfloat/hawkfloat.gd")
const HF := preload("res://fps/v70/hawkfix/hawkfix.gd")
const Terrain := preload("res://sim/v66/desert/terrain.gd")
const HULL_RAW := 2.4
var game
var fails := {}
var outdir := ""
var nframe := 0
var cap: Label
var cam: Camera3D
var cam_off := Vector3(34, 5, 22)


func _initialize() -> void:
	var menu = JSON.parse_string(FileAccess.get_file_as_string("res://data/ui/tests_menu_v59.json"))
	var env := _row_env(menu, "v66_desert_play_medium")
	for k in env:
		if OS.get_environment(k) == "":
			OS.set_environment(k, str(env[k]))
	OS.set_environment("REACH_DESERT_ARM", "nowaves")
	HF.override = 0
	root.size = Vector2i(1280, 720)
	game = (load("res://fps/scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(game)
	create_timer(5000.0).timeout.connect(func(): quit(3))
	_run.call_deferred()


func _caption(t: String) -> void:
	if cap == null:
		var cl := CanvasLayer.new()
		cl.layer = 120
		root.add_child(cl)
		var bg := ColorRect.new()
		bg.color = Color(0, 0, 0, 0.6)
		bg.position = Vector2(0, 650)
		bg.size = Vector2(1280, 70)
		cl.add_child(bg)
		cap = Label.new()
		cap.position = Vector2(24, 660)
		cap.add_theme_font_size_override("font_size", 26)
		cl.add_child(cap)
	cap.text = t


func _hide_menus() -> void:
	for cl in root.find_children("*", "CanvasLayer", true, false):
		if String(cl.name) == "EscMenuLayer" or String(cl.name).to_lower().contains("load"):
			(cl as CanvasLayer).visible = false


func _film(n: int, c: Node3D, each: Callable = Callable()) -> void:
	for i in n:
		if bool(game.get("paused")):
			load("res://tests/v66common/unpause_v66.gd").unpause(game)
		_hide_menus()
		if each.is_valid():
			each.call(i)
		if is_instance_valid(c):
			var t: Vector3 = c.global_position + Vector3(0, 1.5, 0)
			cam.global_position = t + cam_off
			cam.look_at(t, Vector3.UP)
		cam.current = true
		await process_frame
		root.get_texture().get_image().save_jpg("%s/f%05d.jpg" % [outdir, nframe], 0.88)
		nframe += 1


func _row_env(o, id: String) -> Dictionary:
	if o is Dictionary:
		if String(o.get("id", "")) == id:
			return o.get("env", {})
		for x in o.values():
			var r := _row_env(x, id)
			if not r.is_empty():
				return r
	elif o is Array:
		for x in o:
			var r := _row_env(x, id)
			if not r.is_empty():
				return r
	return {}


func _frames(n: int) -> void:
	for i in n:
		await physics_frame


func _judge(g: String, ok: bool, text: String) -> void:
	print("  %s %s: %s" % [g, "PASS" if ok else "FAIL", text])
	if not ok:
		fails[g] = true


func _block(cls: String) -> Array:
	var out := []
	for p in load("res://fps/v58/req/cfg.gd").pads():
		if String(p.get("class", "")) != cls:
			continue
		var pose: Transform3D = load("res://fps/v58/req/req.gd").pad_pose(p)
		var b := StaticBody3D.new()
		b.name = "Blocker_%s" % String(p.id)
		b.collision_layer = 1
		var cs := CollisionShape3D.new()
		var box := BoxShape3D.new()
		var sz: Array = p.size
		box.size = Vector3(float(sz[1]) * 0.8, 6.0, float(sz[0]) * 0.8)
		cs.shape = box
		b.add_child(cs)
		game.add_child(b)
		b.global_transform = pose.translated(Vector3.UP * 3.0)
		out.append(b)
	return out


func _out_on_foot() -> void:
	# setup only (not judged): out of the bought vehicle the normal way; if the seat refuses (still settling), flyin's forced exit (fps/v69/flyin _force_on_foot)
	for i in 5:
		if String(game.possession.mode) == "ON_FOOT":
			break
		var sv = game.possession.seat
		if sv is RigidBody3D:
			(sv as RigidBody3D).linear_velocity = Vector3.ZERO
		game.possession.exit_vehicle()
		await _frames(30)
	if String(game.possession.mode) != "ON_FOOT":
		var s = game.possession.seat
		if s != null and is_instance_valid(s):
			s.set("occupied", false)
			game.player.global_position = (s as Node3D).global_position + Vector3(0, 2, 0) + (s as Node3D).global_basis.x * 12.0
		game.possession.seat = null
		game.possession.mode = "ON_FOOT"
		game.player.set_active(true)
		game.cancel_inputs()
		await _frames(30)
	print("HAWKFLOAT on foot (setup): %s" % String(game.possession.mode))


func _buy() -> Node:
	var rq = load("res://fps/v58/req/req.gd").of(game)
	var seat := String(load("res://fps/points/points.gd").local_seat)
	var res: Dictionary = rq.request(seat, "gigas")
	print("HAWKFLOAT buy (setup): ", res)
	await _frames(20)
	var c = res.get("vehicle")
	return c if c != null and is_instance_valid(c) else null


func _seat(c: Node) -> void:
	var pos = game.possession
	if pos.seat != c:
		pos.seat = c
		c.set("occupied", true)
		pos.mode = c.get("kind")
		game.player.set_active(false)


func _put(c: Node3D, pitch_deg: float, up: float, vel: Vector3) -> void:
	var g := float(Terrain.floor_at(c.global_position.x, c.global_position.z))
	var yaw := c.global_rotation.y
	var b := Basis(Vector3.UP, yaw) * Basis(Vector3.RIGHT, deg_to_rad(pitch_deg))
	load("res://fps/v69/flyin/flyin.gd")._warp(c, Transform3D(b, Vector3(c.global_position.x, g + up, c.global_position.z)))
	c.reset_physics_interpolation()
	c.set("velocity", vel)
	c.set("flight_state", "flight")
	c.set("landed", false)
	c.set("crash_state", "")
	c.set("crash_cd", 0.0)
	c.set("plane_speed", maxf(0.0, vel.dot(-b.z)))
	if c.has_meta("hitreal_v70"):
		c.set_meta("hitreal_v70", [vel, Engine.get_physics_frames()])
	if c.has_meta("sf69"):
		c.remove_meta("sf69")   # J-30: STALLFLIGHT keeps its own velocity state across a warp (stalltp_v70: a teleport is not a contact), so without this the
		# "wedged" craft kept the air start's 166 m/s and skidded 360 m along the sand (real hits, PC 26 % lost). A fresh state starts from `vel`.


func _hp(c: Node) -> float:
	var AD = load("res://fps/v66/crash/airdmg.gd")
	if AD.on():
		return float(AD.st(c).hp) / maxf(1.0, float(AD.st(c).max)) * 100.0   # J-30: with airdmg_v66 on a soft hit costs the airdmg pool, not hull_hp
	return float(c.get("hull_hp"))


func _hmin(c: Node3D) -> float:
	return HULL_RAW - float(c.get("sit_drop"))


func _gap(c: Node3D) -> float:
	# hull bottom over the highest ground under the feet and belly (the same rays for on and off)
	var space := c.get_world_3d().direct_space_state
	var g := -INF
	for p in [Vector3(-10.59, 0, -10.25), Vector3(-10.59, 0, 9.02), Vector3(10.59, 0, -10.25), Vector3(10.59, 0, 9.02), Vector3.ZERO]:
		var a: Vector3 = c.global_transform * p
		var top := c.global_position.y + _hmin(c) + 0.3
		var hit := space.intersect_ray(PhysicsRayQueryParameters3D.create(Vector3(a.x, top, a.z), Vector3(a.x, top - 80.0, a.z), 1 | 4, [c.get_rid()]))
		if not hit.is_empty():
			g = maxf(g, float(hit.position.y))
	return c.global_position.y + _hmin(c) - g if is_finite(g) else INF


func _let_go(c: Node3D, gap: float, vel: Vector3, throttle: float) -> void:
	_put(c, 0.0, gap - _hmin(c), vel)
	c.set("throttle", throttle)
	c.set("plane_speed", 0.0)


func _press(c: Node3D, gap: float, v: float) -> Array:
	_let_go(c, gap, Vector3.DOWN * v, 0.0)
	# STALLFLIGHT flies the craft from its own velocity state; seed it with the drop (a fresh state starts from the nose speed, 0 here)
	var vel := Vector3.DOWN * v
	c.set_meta("sf69", {"v": vel, "frame": Engine.get_physics_frames(), "pos": c.global_position - vel / float(Engine.physics_ticks_per_second), "dt": 1.0 / float(Engine.physics_ticks_per_second),
		"thr": 0.0, "swing": false, "wp": 0.0, "wy": 0.0, "tr": false, "tr_t": 0.0, "tr_k": 0.0, "bo": false})
	var hit0 := int(c.get("crashes"))
	var cl := 0.0
	var caught_early := false
	for i in 120:
		if not is_instance_valid(c):
			break
		c.set("throttle", 0.0)
		await physics_frame
		if not is_instance_valid(c):
			break
		if OS.get_environment("HFL_TRACE") == "1" and i < 40:
			print("    trace v=%.0f t%d gap %.2f vel %s real %.1f state %s crashes %d closing %.1f hp %.1f crash '%s'" % [v, i, _gap(c), str((c.get("velocity") as Vector3).snapped(Vector3.ONE * 0.1)), float(c.get("real_speed")), String(c.flight_state), int(c.get("crashes")), float(c.get("crash_closing")), float(c.get("hull_hp")), String(c.get("crash_state"))])
		if int(c.get("crashes")) != hit0:
			cl = maxf(cl, float(c.get("crash_closing")))
			hit0 = int(c.get("crashes"))
		if String(c.get("flight_state")) == "parked" and cl == 0.0:
			caught_early = true
	var gone := not is_instance_valid(c) or not bool(c.get("occupied"))
	var hpn := _hp(c) if is_instance_valid(c) else 0.0
	return [cl, gone, caught_early, hpn]


func _run() -> void:
	outdir = OS.get_environment("OUT")
	var tag := "hawkfloat_v70 ON (after)" if HFL.on() else "hawkfloat_v70 OFF (now)"
	await _frames(600)
	load("res://tests/v66common/unpause_v66.gd").unpause(game)
	await load("res://tests/v67surv/dropin_wait.gd").clear(self, game)
	await _out_on_foot()
	var c = await _buy()
	if c == null:
		quit(1)
		return
	_seat(c)
	cam = Camera3D.new()
	cam.fov = 50
	cam.far = 4000
	root.add_child(cam)
	var away: Vector3 = (c as Node3D).global_position + Vector3(300, 0, 300)
	(c as Node3D).global_position = Vector3(away.x, (c as Node3D).global_position.y, away.z)
	# 1. landing: level 30 m up at 40 m/s, Space
	_let_go(c, 30.0, -(c as Node3D).global_basis.z * 40.0, 0.2)
	c.set("plane_speed", 40.0)
	c.set("flight_state", "flight")
	_caption("%s  |  1. Space to land (30 m up, 40 m/s)" % tag)
	Input.action_press("rise")
	await _film(2, c)
	Input.action_release("rise")
	if String(c.flight_state) != "landing" and not c.landing_solution().is_empty():
		# the film's key press does not reach the game under xvfb (the gauge presses Space headless): the Space handler's own three lines
		c.flight_state = "landing"
		c.landing_throttle = c.throttle
		c.flight_message = "LANDING · braking and levelling"
	print("FILM landing state: %s" % String(c.flight_state))
	var parked_at := -1
	await _film(420, c, func(i): if parked_at < 0 and String(c.flight_state) == "parked": parked_at = i)
	print("FILM land: parked at %d state %s gap %.2f" % [parked_at, String(c.flight_state), _gap(c)])
	# 2. idle, close and low
	_caption("%s  |  2. Parked on the sand, idle" % tag)
	cam_off = Vector3(22, 1.2, 14)
	await _film(210, c)
	cam_off = Vector3(0.0, 0.6, 30)
	await _film(120, c)
	# 3. a hard drop still hits
	cam_off = Vector3(34, 5, 22)
	_caption("%s  |  3. Dropped from 12 m at 15 m/s: the hull hits" % tag)
	_let_go(c, 12.0, Vector3.DOWN * 15.0, 0.0)
	var vel := Vector3.DOWN * 15.0
	c.set_meta("sf69", {"v": vel, "frame": Engine.get_physics_frames(), "pos": c.global_position - vel / float(Engine.physics_ticks_per_second), "dt": 1.0 / float(Engine.physics_ticks_per_second),
		"thr": 0.0, "swing": false, "wp": 0.0, "wy": 0.0, "tr": false, "tr_t": 0.0, "tr_k": 0.0, "bo": false})
	var h0 := int(c.get("crashes"))
	await _film(150, c)
	print("FILM drop: hits %d closing %.1f hp %.0f state %s" % [int(c.get("crashes")) - h0, float(c.get("crash_closing")), _hp(c), String(c.flight_state)])
	print("FILM DONE frames %d" % nframe)
	quit(0)
