## V70 ENGOFF gauge (engoff_v70, Costa 13 Dec 2026). Real desert (v66_desert_play_medium row env, no waves), the player seated in the Drawbridge (pelican)
## in HOVER, real keys through the input queue (tools/realinput). Fiction: a video game. Test code only.
## Steps (one run):
##   REST     the craft set on its gear on open sand, hands off 2 s: it rests (3-4 feet down).
##   CANCEL   Ctrl held 1.5 s then let go: the ring filled about half way, engines still ON.
##   SHUTDOWN Ctrl held 3.4 s: engines OFF between 2.9 and 3.2 s after the press.
##   QUIET    3 s after (keys off): stays OFF, rises < 0.15 m, speed < 0.3 m/s, load 0, throttle 0, the rotor/plume reader (settle.engines_off) says off.
##   DEAD     W + D held 1 s with engines off: the hull turns < 0.5 deg (no engine authority).
##   RESTART  Space held 4 s: engines ON at once and the craft lifts > 1.5 m (its rotor lift spools up from the gear by itself).
##   AIR      at 60 m AGL, Ctrl held 4 s: engines never go off (the ring only fills on the ground).
## Red (must FAIL): --control=off (REACH_ENGOFF_V70=off: G16 behaviour, no shutdown).
## godot --headless --path <tree> -s res://tests/v70engoff/ri_engoff.gd -- [--control=off]
extends SceneTree

const RI := preload("res://tools/realinput/ri.gd")
var game
var T = null
var EO = null
var fails := 0
var lines: Array = []
var control := ""


func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		if String(a).begins_with("--control="):
			control = String(a).substr(10)
	var menu = JSON.parse_string(FileAccess.get_file_as_string("res://data/ui/tests_menu_v59.json"))
	var env := _row_env(menu, "v66_desert_play_medium")
	for k in env:
		if OS.get_environment(k) == "":
			OS.set_environment(k, str(env[k]))
	OS.set_environment("REACH_DESERT_ARM", "nowaves")
	OS.set_environment("REACH_ENGOFF_V70", "off" if control == "off" else "on")
	for k in ["REACH_DROPIN_V67", "REACH_BASEDROP_V67", "REACH_FLYIN_V69", "REACH_SURVIVAL_V67"]:
		OS.set_environment(k, "off")   # the drop-in intro swallows Space; survival parks the motor pool
	root.size = Vector2i(1600, 900)
	game = (load("res://fps/scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(game)
	create_timer(900.0).timeout.connect(func():
		print("ENGOFF: FAIL (watchdog)")
		quit(3))
	physics_frame.connect(func():
		if game != null and game.get("vitals") != null and game.vitals.health > 0.0:
			game.vitals.health = maxf(game.vitals.health, 100.0))
	_run.call_deferred()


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


func _f(n: int) -> void:
	for i in n:
		await physics_frame


func _find(id: String):
	var best = null
	var bd := INF
	for a in game.aircraft:
		if is_instance_valid(a) and String(a.get("actor_id")) == id:
			var d: float = (a as Node3D).global_position.distance_to(game.player.global_position)
			if d < bd:
				bd = d
				best = a
	return best


func _check(name: String, ok: bool, msg: String) -> void:
	lines.append("%s: %s (%s)" % [name, "PASS" if ok else "FAIL", msg])
	if not ok:
		fails += 1


func _gear_low(c) -> float:
	var lo := 0.0
	for p in c.gear:
		lo = minf(lo, (p as Vector3).y)
	return lo


func _place(c, at: Vector3, hd: float, up: float) -> void:
	var xf := Transform3D(Basis(Vector3.UP, hd), Vector3(at.x, 0.0, at.z))
	var top := -99999.0
	for p in c.gear:
		var w: Vector3 = xf * (p as Vector3)
		top = maxf(top, float(T.height_at(w.x, w.z)))
	xf.origin.y = top - _gear_low(c) + up
	(c as Node3D).global_transform = xf
	c.velocity = Vector3.ZERO
	c.pitch_velocity = 0.0
	c.roll_velocity = 0.0
	c.yaw_velocity = 0.0
	c.pitch_pending = 0.0
	c.yaw_pending = 0.0
	c.crash_state = ""
	c.stuck_t = 0.0
	c.landed = false


func _ang(a: Basis, b: Basis) -> float:
	return rad_to_deg(a.get_rotation_quaternion().angle_to(b.get_rotation_quaternion()))


func _run() -> void:
	T = load("res://sim/v66/desert/terrain.gd")
	EO = load("res://fps/v70/engoff/engoff.gd")
	var settle = load("res://fps/v66/l2feel/settle.gd")
	await _f(240)
	load("res://tests/v66common/unpause_v66.gd").unpause(game)
	paused = false
	await _f(10)
	var c = _find("pelican")
	if c == null:
		print("ENGOFF: FAIL (no pelican)")
		quit(2)
		return
	var at: Vector3 = (c as Node3D).global_position   # where it is parked (its pad): boarding wants it standing level on four feet
	var hd := (c as Node3D).global_rotation.y
	print("ENGOFF parked at %s feet %d landed %s" % [str(at.snapped(Vector3.ONE)), int(c.support_count()), str(c.landed)])
	game.player.global_position = (c as Node3D).to_global(c.board_anchor)
	await _f(3)
	var SD = load("res://fps/v59/seatdoor/door.gd")
	var seated = SD.enter(game, game.player, c, "driver", {"enforce_reach": false}).ok if SD.on() else game.possession.enter(c, false)   # the PILOT seat (the board point can give a troop seat)
	await _f(20)
	if c.dropmode_v65 != null:
		c.dropmode_v65.set_mode(c, "hover", "probe")
	await _f(120)
	var gate := 0
	while bool(game.get("awaiting_release")) and gate < 3600:   # the host zeroes the keys until it sees none held (a drop-in arm holds it for its length)
		await physics_frame
		gate += 1
	print("ENGOFF keys live after %d extra frames (awaiting_release %s)" % [gate, str(game.get("awaiting_release"))])
	var flies: bool = load("res://fps/vehicles/flight_hover.gd").flies(c)
	print("ENGOFF seated %s flies %s switch %s gear %d landed %s v %.2f" % [str(seated), str(flies), str(EO.on()), int(c.contact_count), str(c.landed), (c.velocity as Vector3).length()])
	_check("REST", int(c.contact_count) >= 3 and (c.velocity as Vector3).length() < 0.5 and flies, "resting: %d feet down, %.2f m/s, hover pilot %s" % [int(c.contact_count), (c.velocity as Vector3).length(), str(flies)])

	# CANCEL: 1.5 s of Ctrl then let go
	var pmax := 0.0
	RI.key(KEY_CTRL, true)
	for i in 90:
		await physics_frame
		pmax = maxf(pmax, float(EO.progress(c)))
	RI.key(KEY_CTRL, false)
	await _f(10)
	_check("CANCEL", not EO.off(c) and pmax > 0.4 and pmax < 0.6 and EO.progress(c) < 0.0, "Ctrl 1.5 s: ring reached %.2f, engines off %s, ring after release %.2f" % [pmax, str(EO.off(c)), float(EO.progress(c))])

	# SHUTDOWN: hold 3.4 s, time when it goes off
	var t_off := -1.0
	RI.key(KEY_CTRL, true)
	for i in 204:
		await physics_frame
		if t_off < 0.0 and EO.off(c):
			t_off = (i + 1) / 60.0
	RI.key(KEY_CTRL, false)
	_check("SHUTDOWN", t_off >= 2.9 and t_off <= 3.2, "Ctrl held: engines off after %.2f s (bar 2.9-3.2 s; -1 = never)" % t_off)

	# QUIET: 3 s hands off
	var y0: float = (c as Node3D).global_position.y
	var ymax := y0
	var vmax := 0.0
	var load_max := 0.0
	for i in 180:
		await physics_frame
		ymax = maxf(ymax, (c as Node3D).global_position.y)
		vmax = maxf(vmax, (c.velocity as Vector3).length())
		load_max = maxf(load_max, float(c.load_value))
	_check("QUIET", EO.off(c) and ymax - y0 < 0.15 and vmax < 0.3 and load_max == 0.0 and float(c.throttle) == 0.0 and bool(settle.engines_off(c)),
		"3 s after: off %s, rose %.2f m, max speed %.2f, load max %.2f, throttle %.2f, rotor/plume reader off %s, feet %d" % [str(EO.off(c)), ymax - y0, vmax, load_max, float(c.throttle), str(settle.engines_off(c)), int(c.contact_count)])

	# DEAD: W + D with engines off
	var b0: Basis = (c as Node3D).global_basis
	RI.key(KEY_W, true)
	RI.key(KEY_D, true)
	await _f(60)
	RI.key(KEY_W, false)
	RI.key(KEY_D, false)
	await _f(5)
	var turned := _ang(b0, (c as Node3D).global_basis)
	_check("DEAD", EO.off(c) and turned < 0.5, "W + D 1 s with engines off: hull turned %.2f deg (bar < 0.5), still off %s" % [turned, str(EO.off(c))])

	# RESTART: Space held 4 s
	y0 = (c as Node3D).global_position.y
	var t_on := -1.0
	RI.key(KEY_SPACE, true)
	for i in 240:
		await physics_frame
		if t_on < 0.0 and not EO.off(c):
			t_on = (i + 1) / 60.0
	RI.key(KEY_SPACE, false)
	var rose: float = (c as Node3D).global_position.y - y0
	_check("RESTART", t_on >= 0.0 and t_on < 0.2 and rose > 1.5, "Space: engines on after %.2f s, rose %.1f m in 4 s (bar > 1.5 m)" % [t_on, rose])

	# AIR: 60 m up, Ctrl 4 s
	_place(c, Vector3(at.x, 0.0, at.z), hd, 60.0)
	await _f(30)
	var n0 := int(EO.stats.shutdowns)
	var went_off := false
	RI.key(KEY_CTRL, true)
	for i in 240:
		await physics_frame
		went_off = went_off or EO.off(c)
	RI.key(KEY_CTRL, false)
	_check("AIR", not went_off and int(EO.stats.shutdowns) == n0, "Ctrl 4 s at 60 m (sinking): engines off %s, shutdowns %d -> %d" % [str(went_off), n0, int(EO.stats.shutdowns)])

	for ln in lines:
		print("  ENGOFF " + ln)
	print("ENGOFF stats %s" % str(EO.stats))
	var red := control != ""
	print("ENGOFF: %s (%d)%s" % ["PASS" if fails == 0 else "FAIL", fails, ((" RED OK" if fails > 0 else " RED MISSED") if red else "")])
	print("ENGOFF: DONE")
	quit(0 if fails == 0 else 1)
