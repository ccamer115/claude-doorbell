## V68 NOHANDOVER gauge (banshee_nohandover_v68 / jets_nohandover_v68; Claude1 14:14Z ruling + 14:19Z PR #3 review). Fiction: a video game.
##   REACH_BANSHEE_NOHANDOVER_V68=on godot --headless --path . --script res://tests/v68jetstall/gauge_handover.gd -- [--craft=banshee,space_banshee]
##   red: the switch off (the old automatic hand-over): the hover bars FAIL (FLIGHT at ~0 m/s, it crawls and sinks).
## Real keys and mouse only after the seat (the 4 Dec HOVER ruling's keys need flightctl_v67: on here unless the env says otherwise, printed):
##   1 board (a Banshee hovers up by itself; any other jet: Space). The takeoff ends; 1.0 s later the craft must be in HOVER (not plane mode).
##   2 hands off 3 s: HOVER holds it (lost <= 1.5 m of height, no touchdown, no crash).
##   3 Space (collective) to 80 m over the ground; W tilts the nose to -20 deg, Space holds the height 6 s: the speed over the ground grows >= 15 m/s.
##   4 Z (the DROPMODE key): plane mode (below stall: the stall speed 0.40 x top, 120-146 m/s, is out of a hover's reach; Claude2 16:30Z option a).
##   5 W held (full throttle), the mouse holds the nose level, then +15 deg once over stall: over stall and climbing within 6 s (Claude1 16:28Z GO on a), height lost < 60 m, climbing at the end.
extends SceneTree

const Terrain := preload("res://sim/v66/desert/terrain.gd")
const NH := preload("res://fps/v68/nohandover/nohandover.gd")

var game
var crafts: Array = ["banshee", "space_banshee"]


func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--craft="):
			crafts = Array(a.substr(8).split(","))
	var menu = JSON.parse_string(FileAccess.get_file_as_string("res://data/ui/tests_menu_v59.json"))
	var env := _row_env(menu, "v66_desert_play_medium")
	for k in env:
		if OS.get_environment(k) == "":
			OS.set_environment(k, str(env[k]))
	if OS.get_environment("REACH_FLIGHTCTL_V67") == "":
		OS.set_environment("REACH_FLIGHTCTL_V67", "on")
	OS.set_environment("REACH_DESERT_ARM", "nowaves")
	print("HANDOVER switches: banshee_nohandover_v68=%s jets_nohandover_v68=%s flightctl_v67=%s jetstall_v66=%s jetstall_nodouble_v68=%s" % [NH.flag("banshee_nohandover_v68"), NH.flag("jets_nohandover_v68"), OS.get_environment("REACH_FLIGHTCTL_V67"), OS.get_environment("REACH_JETSTALL_V66"), OS.get_environment("REACH_JETSTALL_NODOUBLE_V68")])
	root.size = Vector2i(1600, 900)
	game = (load("res://fps/scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(game)
	create_timer(900.0).timeout.connect(func():
		print("HANDOVER: WATCHDOG")
		quit(3))
	physics_frame.connect(func():
		if game != null and game.get("vitals") != null and game.vitals.health > 0.0:
			game.vitals.health = maxf(game.vitals.health, 100.0))
	_run.call_deferred()


func _row_env(o, id: String) -> Dictionary:
	if o is Dictionary:
		if String(o.get("id", "")) == id and o.get("env") is Dictionary:
			return o.env
		for k in o:
			var r := _row_env(o[k], id)
			if not r.is_empty():
				return r
	elif o is Array:
		for v in o:
			var r := _row_env(v, id)
			if not r.is_empty():
				return r
	return {}


func _frames(n: int) -> void:
	for i in n:
		await physics_frame


func _craft(id: String) -> Node:
	for a in game.aircraft:
		if is_instance_valid(a) and String(a.get("actor_id")) == id:
			return a
	return null


func _att(c) -> String:
	var b: Basis = (c as Node3D).global_basis.orthonormalized()
	var fwd: Vector3 = -b.z
	var pitch := rad_to_deg(asin(clampf(fwd.y, -1.0, 1.0)))
	var roll := rad_to_deg(atan2(b.x.y, b.y.y))
	var p: Vector3 = (c as Node3D).global_position
	return "pitch %+.1f deg, roll %+.1f deg, %.0f m/s, %.1f m over the ground, state %s" % [pitch, -roll, float(c.get("plane_speed")), p.y - Terrain.height_at(p.x, p.z), str(c.get("flight_state"))]


func _pitch(c) -> float:
	return rad_to_deg(asin(clampf((-(c as Node3D).global_basis.orthonormalized().z).y, -1.0, 1.0)))


func _roll(c) -> float:
	var b: Basis = (c as Node3D).global_basis.orthonormalized()
	return -rad_to_deg(atan2(b.x.y, b.y.y))


func _seat(c, home: Transform3D) -> bool:
	# v2 (L0 19:03Z: after the Sabre's first flight its B run never printed and the Seraph's tap did nothing): the craft is put back on its pad and
	# parked BEFORE the player leaves it (leaving a craft in flight is a bail-out), and every refusal prints why
	if game.possession.seat != null:
		var sc = game.possession.seat
		(sc as Node3D).global_transform = home if sc == c else (sc as Node3D).global_transform
		sc.velocity = Vector3.ZERO
		sc.plane_speed = 0.0
		sc.throttle = 0.0
		sc.flight_state = "parked"
		await _frames(5)
		game.possession.release()
		await _frames(10)
	(c as Node3D).global_transform = home
	c.velocity = Vector3.ZERO
	c.plane_speed = 0.0
	c.throttle = 0.0
	c.flight_state = "parked"
	(c as Node3D).reset_physics_interpolation()
	await _frames(30)
	game.player.global_position = (c as Node3D).to_global(c.board_anchor) + Vector3.UP * 0.5
	game.player.velocity = Vector3.ZERO
	await _frames(3)
	var ok: bool = game.possession.enter(c, false) and game.possession.seat == c
	await _frames(20)
	if not ok:
		print("HANDOVER %s: not seated: '%s'; mode %s, state %s, landed %s, contacts %d, paused %s/%s" % [str(c.actor_id), String(game.possession.get("message")), game.possession.mode, str(c.flight_state), str(c.get("landed")), int(c.support_count()), bool(game.get("paused")), paused])
	return ok


func _tap() -> void:
	# v2: a real Space key (as LANDFEEL taps it), re-tapped up to 3 times only if the craft is still parked; each dead tap prints the state
	var c = game.possession.seat
	for k in 3:
		for down in [true, false]:
			var e := InputEventKey.new()
			e.keycode = KEY_SPACE
			e.physical_keycode = KEY_SPACE
			e.pressed = down
			Input.parse_input_event(e)
			await _frames(6)
		await _frames(30)
		if c == null or String(c.get("flight_state")) != "parked":
			return
		print("HANDOVER tap %d did nothing: mode %s, seat %s, state %s, occupied %s, space_was_held %s, hover_auto %s, contacts %d, paused %s/%s, message '%s'" % [k + 1, game.possession.mode, str(c.get("actor_id")), str(c.flight_state), str(c.get("occupied")), str(c.get("space_was_held")), str(c.get("hover_auto")), int(c.support_count()), bool(game.get("paused")), paused, str(c.get("flight_message"))])


func _key(code: int, down: bool) -> void:
	var e := InputEventKey.new()
	e.keycode = code
	e.physical_keycode = code
	e.pressed = down
	Input.parse_input_event(e)




func _agl(c) -> float:
	var q: Vector3 = (c as Node3D).global_position
	return q.y - Terrain.height_at(q.x, q.z)


func _hs(c) -> float:
	var v: Vector3 = c.velocity
	return Vector2(v.x, v.z).length()


func _crashed(c) -> String:
	return str(c.get_meta("cr66", {}).get("state", "ok")) if c.has_meta("cr66") else "ok"


func _mouse_up(px: float) -> void:
	var e := InputEventMouseMotion.new()
	e.relative = Vector2(0.0, -px)
	Input.parse_input_event(e)


func _line(c) -> String:
	var dm = c.get("dropmode_v65")
	return "mode %s, plane %s, state %s, %.1f m over the ground, ground speed %.1f m/s, vy %+.1f, plane_speed %.1f, pitch %+.0f deg, throttle %.2f, crash %s" % [str(dm.mode) if dm != null else "none", c.plane_mode(), str(c.flight_state), _agl(c), _hs(c), float(c.velocity.y), float(c.plane_speed), _pitch(c), float(c.throttle), _crashed(c)]


func _run() -> void:
	await _frames(240)
	for i in 5:
		if game.has_method("set_paused") and bool(game.get("paused")):
			game.set_paused(false)
		if ResourceLoader.exists("res://tests/v66common/unpause_v66.gd"):
			load("res://tests/v66common/unpause_v66.gd").close_menus(game)
		await _frames(5)
	var JS = load("res://fps/v66/bfflight/jetstall.gd")
	var all_ok := true
	for id in crafts:
		var c = _craft(id)
		if c == null:
			print("HANDOVER %s: not on the map: FAIL" % id)
			all_ok = false
			continue
		var home: Transform3D = (c as Node3D).global_transform
		print("HANDOVER %s: dropmode attached %s (nh %s), FC on %s" % [id, c.get("dropmode_v65") != null, c.get("dropmode_v65") != null and bool(c.dropmode_v65.get("nh_v68")), load("res://fps/v67/flightctl/flightctl.gd").on()])
		if not await _seat(c, home):
			print("HANDOVER %s: not seated: FAIL" % id)
			all_ok = false
			continue
		if String(c.flight_state) == "parked":
			await _tap()
		var t := 0
		while String(c.flight_state) in ["parked", "takeoff"] and t < 900:
			await physics_frame
			t += 1
		print("HANDOVER %s takeoff ended after %.1f s: %s" % [id, t / 60.0, _line(c)])
		await _frames(60)
		var b1: bool = not c.plane_mode() and c.get("dropmode_v65") != null and String(c.dropmode_v65.mode) == "hover"
		print("HANDOVER %s 1.0 s after the takeoff: %s" % [id, _line(c)])
		var y0 := _agl(c)
		var low := y0
		for f in 180:
			await physics_frame
			low = minf(low, _agl(c))
			if f % 60 == 59:
				print("HANDOVER %s hands off %d s: %s" % [id, (f + 1) / 60, _line(c)])
		var b2: bool = y0 - low <= 1.5 and _crashed(c) == "ok" and int(c.support_count()) < 3
		# 3 (Claude2 16:30Z option a: the stall is 0.40 x top, 120-146 m/s, out of a hover's reach): Space up to 80 m, W tilts to -20 deg, Space holds the
		# height for 6 s (the hover's own speed, up to its top): the speed over the ground must grow (W builds speed in HOVER)
		_key(KEY_SPACE, true)
		for f in 900:
			await physics_frame
			if _agl(c) >= 80.0:
				break
		_key(KEY_SPACE, false)
		print("HANDOVER %s climbed on Space: %s" % [id, _line(c)])
		var stall: float = JS.stall_mps(c)
		var hs0 := _hs(c)
		_key(KEY_W, true)
		for f in 240:
			await physics_frame
			if _pitch(c) <= -20.0:
				break
		_key(KEY_W, false)
		print("HANDOVER %s nose down on W: %s" % [id, _line(c)])
		var sp_down := false
		var top := 0.0
		for f in 360:
			var want_up: bool = float(c.velocity.y) < 0.0 or _agl(c) < 70.0
			if want_up != sp_down:
				_key(KEY_SPACE, want_up)
				sp_down = want_up
			await physics_frame
			top = maxf(top, _hs(c))
			if f % 120 == 119:
				print("HANDOVER %s building speed %d s: %s" % [id, (f + 1) / 60, _line(c)])
		if sp_down:
			_key(KEY_SPACE, false)
		var b3: bool = top >= hs0 + 15.0 and _crashed(c) == "ok"
		print("HANDOVER %s HOVER speed built: %.1f -> top %.1f m/s (bar +15), stall %.1f: %s" % [id, hs0, top, stall, _line(c)])
		# 3b (v3, PC review 6236849366 item 3; Claude2 8 Dec): the pilot brings the nose back level in HOVER before Z, holding the height. The PC pressed Z
		# with the nose still 28 deg down from the W step (89 m up, 25.5 m/s): FLIGHT then dived into the ground (88 m lost) before it could pull up. The
		# physics are not changed and nothing helps after Z; only the moment the gauge's pilot presses Z (level, not diving) is.
		_key(KEY_S, true)
		var sp_b := false
		for f in 240:
			var want_up_b: bool = float(c.velocity.y) < 0.0 or _agl(c) < 80.0
			if want_up_b != sp_b:
				_key(KEY_SPACE, want_up_b)
				sp_b = want_up_b
			await physics_frame
			if _pitch(c) >= -2.0:
				break
		_key(KEY_S, false)
		if sp_b:
			_key(KEY_SPACE, false)
		await _frames(20)
		print("HANDOVER %s levelled in HOVER before Z: %s" % [id, _line(c)])
		# 4: Z: FLIGHT below stall speed (the player's choice; nothing helps it)
		var zy := (c as Node3D).global_position.y
		_key(KEY_Z, true)
		await _frames(6)
		_key(KEY_Z, false)
		await _frames(6)
		var b4: bool = c.plane_mode()
		print("HANDOVER %s Z pressed: %s" % [id, _line(c)])
		# 5: W held (full throttle); the mouse holds the nose near level (to 0 deg) until over stall, then pulls to +15 deg: back over stall and
		# climbing within 6 s, height lost under 60 m, no touchdown
		_key(KEY_W, true)
		var low_y := zy
		var over_t := -1.0
		var end_vy := 0.0
		for f in 360:
			var want_p := 15.0 if float(c.plane_speed) >= stall else 0.0
			if _pitch(c) < want_p:
				_mouse_up(8.0)
			await physics_frame
			low_y = minf(low_y, (c as Node3D).global_position.y)
			if over_t < 0.0 and float(c.plane_speed) >= stall:
				over_t = (f + 1) / 60.0
			end_vy = float(c.velocity.y)
			if f % 120 == 119:
				print("HANDOVER %s FLIGHT %d s: %s" % [id, (f + 1) / 60, _line(c)])
			if _crashed(c) != "ok" or _agl(c) < 2.0:
				break
		_key(KEY_W, false)
		var lost: float = zy - low_y
		var b5: bool = over_t >= 0.0 and float(c.plane_speed) >= stall and end_vy > 0.0 and lost < 60.0 and _crashed(c) == "ok"
		var gain: float = (c as Node3D).global_position.y - zy
		var min_end: float = over_t
		var ok := b1 and b2 and b3 and b4 and b5
		all_ok = all_ok and ok
		print("HANDOVER %s: %s (1 HOVER after the takeoff %s; 2 hover held %s, lost %.2f m, bar <= 1.5; 3 HOVER W top %.1f m/s %s; 4 Z to FLIGHT %s; 5 over stall %.1f m/s after %.1f s (bar <= 6), height lost %.1f m (bar < 60), climbing at the end %s, net %+.0f m %s; handovers to HOVER %d, boarded into HOVER %d)" % [id, "PASS" if ok else "FAIL", b1, b2, y0 - low, top, b3, b4, stall, min_end, lost, end_vy > 0.0, gain, b5, NH.handovers, NH.boardings])
		c.velocity = Vector3.ZERO
		c.plane_speed = 0.0
		(c as Node3D).global_transform = home
		if c.get("dropmode_v65") != null:
			c.dropmode_v65.set_mode(c, "flight", "")
		c.flight_state = "parked"
		(c as Node3D).reset_physics_interpolation()
		await _frames(5)
		if game.possession.seat != null:
			game.possession.release()
		await _frames(10)
	print("HANDOVER: %s (banshee_nohandover_v68 %s, jets_nohandover_v68 %s)" % ["PASS" if all_ok else "FAIL", NH.flag("banshee_nohandover_v68"), NH.flag("jets_nohandover_v68")])
	quit(0 if all_ok else 1)
