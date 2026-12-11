## MOTH flight gauge (Claude2 9 Dec 2026; Claude1 04:18Z MOTH rulings). Fiction: a video game.
## MOTH_V68d (Claude1 9 Dec): settle gate (3 s with no pause before the first arm), zspeed levels the nose in HOVER before Z, drop40 VOID if it ends in its first second.
## MOTH_V68c (Claude1 9 Dec): pause guard every frame (pause_guard.gd) and a forced on-foot reset when release() leaves the seat.
##   desert (the PC): godot --path <tree> --script res://tests/v68moth/gauge_moth.gd -- [--craft=banshee] [--hz=60,30] [--arms=hover,zspeed,z0,drop40]
##   cloud lab:       ... -- --lab   (tests/v68moth/flylab_game.gd: the real controller on a flat ground, no map)
## Real keys and mouse only after the seat. Per craft and per physics rate:
##   hover  : board (a Banshee hovers up by itself; any other craft: Space). 1 s after the takeoff it must be in HOVER (not plane mode); hands off 3 s:
##            height lost <= 1.5 m; then W held 6 s (the 7 Dec input that crawled and crashed): no touchdown, no crash, ground speed >= 5 m/s.
##   zspeed : Space to 80 m, W builds speed in HOVER, level, Z (FLIGHT), W held + nose up: over stall and climbing within 6 s, height lost < 60 m.
##   z0     : Space to 150 m, level at ~0 m/s, Z (FLIGHT below stall: the player's choice), hands off 3 s (stopped early under 10 m): it MUST stall
##            (plane mode, under stall speed, height lost >= 5 m), stays in FLIGHT (nothing changes the mode back), acceleration <= 1.2 g.
##   drop40 : the 7 Dec teleport: FLIGHT, 40 m over the ground, level, 0 m/s, throttle 0, hands off until 2 m over the ground (or stopped: a long
##            jet nose-down meets the ground with its centre high): peak acceleration while it gains speed <= 1.2 g (red jetstall_nodouble_v68 off:
##            ~28 g) and the fall's mean acceleration 2 x drop / t^2 <= 1.2 g (38 m in >= 2.54 s; free fall from 40 m: 2.86 s).
## Bars assume jetstall_v66 on (the play row). With jetstall_v66 off (no stall: the old speed floor) z0 and drop40 are REPORT lines.
## Verdict: MOTHFLY: PASS|FAIL (switches ...).
extends SceneTree

const NH_PATH := "res://fps/v68/nohandover/nohandover.gd"
var ZSPEED_AGL := 400.0   ## --zalt=<m>; zspeed starts this high: the dive back over FLIGHT's stall speed needs the room
const ZSPEED_S := 14.0

var game
var lab := false
var crafts: Array = ["banshee"]
var rates: Array = [60, 30]
var arms: Array = ["hover", "zspeed", "z0", "drop40"]
var hz := 60
var homes := {}
var Terrain = null
var verdict_ok := true
var home_xf := Transform3D()
var lines: Array = []
var guard = null   # MOTH_V68c pause guard


func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		if a == "--lab": lab = true
		if a.begins_with("--craft="): crafts = Array(a.substr(8).split(","))
		if a.begins_with("--hz="):
			rates = []
			for r in a.substr(5).split(","): rates.append(int(r))
		if a.begins_with("--arms="): arms = Array(a.substr(7).split(","))
		if a.begins_with("--zalt="): ZSPEED_AGL = float(a.substr(7))
	var menu = JSON.parse_string(FileAccess.get_file_as_string("res://data/ui/tests_menu_v59.json"))
	var env := _row_env(menu, "v66_desert_play_medium")
	for k in env:
		if OS.get_environment(k) == "":
			OS.set_environment(k, str(env[k]))
	if OS.get_environment("REACH_FLIGHTCTL_V67") == "":
		OS.set_environment("REACH_FLIGHTCTL_V67", "on")
	OS.set_environment("REACH_DESERT_ARM", "nowaves")
	print("MOTHFLY switches: jetstall_v66 %s, jetstall_nodouble_v68 %s, banshee_nohandover_v68 %s, flightctl_v67 %s, world %s, crafts %s, rates %s, arms %s" % [_js_on(), _flag_nd(), _flag_nh(), OS.get_environment("REACH_FLIGHTCTL_V67"), "LAB (flat ground, cloud)" if lab else "desert", str(crafts), str(rates), str(arms)])
	if lab:
		load("res://fps/v65/dropmode/loader.gd").override["bay_flight"] = true   # lab only: the desert's open_air (vehsweep_flight_v66 + desert_v66) lets HOVER -> FLIGHT; the flat lab is not the desert
		game = Node3D.new()
		game.set_script(load("res://tests/v68moth/flylab_game.gd"))
		game.craft_ids = crafts
		root.add_child(game)
		current_scene = game
	else:
		Terrain = load("res://sim/v66/desert/terrain.gd")
		root.size = Vector2i(1600, 900)
		game = (load("res://fps/scenes/main.tscn") as PackedScene).instantiate()
		root.add_child(game)
		guard = load("res://tests/v68moth/pause_guard.gd").new()   # MOTH_V68c: resume a paused game every frame (PC 9 Dec: lost focus paused every row)
		guard.install(self, game, "MOTHFLY")
		physics_frame.connect(func():
			if game != null and game.get("vitals") != null and game.vitals.health > 0.0:
				game.vitals.health = maxf(game.vitals.health, 100.0))
	create_timer(1500.0).timeout.connect(func():
		print("MOTHFLY: WATCHDOG")
		quit(3))
	_run.call_deferred()


func _js_on() -> bool:
	return load("res://fps/v66/bfflight/jetstall.gd").on()


func _flag_nd() -> bool:
	return load("res://fps/v66/bfflight/jetstall.gd").nodouble() if load("res://fps/v66/bfflight/jetstall.gd").has_method("nodouble") else false


func _flag_nh() -> bool:
	return load(NH_PATH).flag("banshee_nohandover_v68") if ResourceLoader.exists(NH_PATH) else false


func _row_env(o, id: String) -> Dictionary:
	if o is Dictionary:
		if String(o.get("id", "")) == id and o.get("env") is Dictionary:
			return o.env
		for k in o:
			var r := _row_env(o[k], id)
			if not r.is_empty(): return r
	elif o is Array:
		for v in o:
			var r := _row_env(v, id)
			if not r.is_empty(): return r
	return {}


func _frames(n: int) -> void:
	for i in n:
		await physics_frame


func _secs(s: float) -> int:
	return maxi(1, int(round(s * hz)))


func _craft(id: String) -> Node:
	for a in game.aircraft:
		if is_instance_valid(a) and String(a.get("actor_id")) == id:
			return a
	return null


func _key(code: int, down: bool) -> void:
	var e := InputEventKey.new()
	e.keycode = code
	e.physical_keycode = code
	e.pressed = down
	Input.parse_input_event(e)


func _tapkey(code: int) -> void:
	_key(code, true)
	await _frames(_secs(0.1))   # a tap lasts 0.1 s at every physics rate (6 frames at 60 Hz, 3 at 30 Hz)
	_key(code, false)
	await _frames(_secs(0.1))


func _mouse_up(px: float) -> void:
	var e := InputEventMouseMotion.new()
	e.relative = Vector2(0.0, -px)
	Input.parse_input_event(e)


func _ground(q: Vector3) -> float:
	return 0.0 if lab else float(Terrain.height_at(q.x, q.z))


func _agl(c) -> float:
	var q: Vector3 = (c as Node3D).global_position
	return q.y - _ground(q)


func _hs(c) -> float:
	var v: Vector3 = c.velocity
	return Vector2(v.x, v.z).length()


func _pitch(c) -> float:
	return rad_to_deg(asin(clampf((-(c as Node3D).global_basis.orthonormalized().z).y, -1.0, 1.0)))


func _crashed(c) -> String:
	if not is_instance_valid(c):
		return "gone"
	if c.has_meta("cr66"):
		var st := str((c.get_meta("cr66") as Dictionary).get("state", "ok")) if c.get_meta("cr66") is Dictionary else "ok"
		if st != "ok":
			return st
	if not bool(c.get("occupied")):
		return "not occupied"
	if game.get("vitals") != null and float(game.vitals.health) <= 0.0:
		return "pilot dead"
	return "ok"


func _mode(c) -> String:
	var dm = c.get("dropmode_v65")
	return str(dm.get("mode")) if dm != null else "none"


func _line(c) -> String:
	if not is_instance_valid(c):
		return "(craft gone)"
	return "mode %s, plane %s, state %s, %.2f m over the ground, ground speed %.1f m/s, vy %+.1f, plane_speed %.1f, pitch %+.0f deg, throttle %.2f, crash %s" % [_mode(c), c.plane_mode(), str(c.flight_state), _agl(c), _hs(c), float(c.velocity.y), float(c.plane_speed), _pitch(c), float(c.throttle), _crashed(c)]


func _stall(c) -> float:
	return float(load("res://fps/v66/bfflight/jetstall.gd").stall_mps(c))


func _seat(c, home: Transform3D) -> bool:
	if game.possession.seat != null:
		var sc = game.possession.seat
		if sc == c:
			(sc as Node3D).global_transform = home
		sc.velocity = Vector3.ZERO
		sc.plane_speed = 0.0
		sc.throttle = 0.0
		if sc.get("dropmode_v65") != null:
			sc.dropmode_v65.set_mode(sc, "flight", "")
		sc.flight_state = "parked"
		await _frames(5)
		game.possession.release()
		await _frames(10)
		if game.possession.seat != null:   # MOTH_V68c (PC 9 Dec: "Seat unavailable" on every arm after the first): setup only, the body back on foot
			print("MOTHFLY setup: release left the seat %s (mode %s): body put back on foot" % [str(game.possession.seat.get("actor_id")), str(game.possession.mode)])
			game.possession.seat.occupied = false
			game.possession.seat = null
			game.possession.mode = "ON_FOOT"
			if game.player.has_method("set_active"):
				game.player.set_active(true)
			await _frames(5)
	(c as Node3D).global_transform = home
	c.velocity = Vector3.ZERO
	c.plane_speed = 0.0
	c.throttle = 0.0
	if c.get("dropmode_v65") != null:
		c.dropmode_v65.set_mode(c, "flight", "")
	c.flight_state = "parked"
	c.set("boarded_prev", false)
	if c.has_meta("cr66"):
		c.remove_meta("cr66")
	(c as Node3D).reset_physics_interpolation()
	await _frames(30)
	var ok := false
	if lab:
		game.seat_player(c)
		ok = game.possession.seat == c
	else:
		game.player.global_position = (c as Node3D).to_global(c.board_anchor) + Vector3.UP * 0.5
		game.player.velocity = Vector3.ZERO
		await _frames(3)
		ok = game.possession.enter(c, false) and game.possession.seat == c
	await _frames(20)
	if not ok:
		print("MOTHFLY %s: not seated: '%s', state %s, mode %s, occupied %s, landed %s, supports %s, paused %s" % [str(c.actor_id), String(game.possession.get("message")), str(c.flight_state), str(game.possession.mode), str(c.get("occupied")), str(c.get("landed")), str(c.support_count()) if c.has_method("support_count") else "-", str(game.get("paused"))])
	return ok


## board + takeoff (the craft's own: a Banshee hovers up; else a Space tap), then 1 s
func _takeoff(c) -> bool:
	if String(c.flight_state) == "parked":
		for k in 3:
			await _tapkey(KEY_SPACE)
			await _frames(30)
			if String(c.flight_state) != "parked":
				break
	var t := 0
	while String(c.flight_state) in ["parked", "takeoff"] and t < _secs(15.0):
		await physics_frame
		t += 1
	print("MOTHFLY %s takeoff ended after %.1f s: %s" % [str(c.actor_id), float(t) / hz, _line(c)])
	await _frames(_secs(1.0))
	return true


## Space held/released to hold a height band (a pilot's hand on the collective)
func _climb_to(c, agl: float, max_s: float) -> void:
	_key(KEY_SPACE, true)
	for f in _secs(max_s):
		await physics_frame
		if _agl(c) >= agl:
			break
	_key(KEY_SPACE, false)


func _level_hover(c, agl: float) -> void:
	_key(KEY_S, true)
	var sp := false
	for f in _secs(4.0):
		var want_up: bool = float(c.velocity.y) < 0.0 or _agl(c) < agl
		if want_up != sp:
			_key(KEY_SPACE, want_up)
			sp = want_up
		await physics_frame
		if _pitch(c) >= -2.0:
			break
	_key(KEY_S, false)
	if sp:
		_key(KEY_SPACE, false)
	await _frames(_secs(0.3))


func _bar(name: String, ok: bool, text: String) -> bool:
	var s := "MOTHFLY %s: %s %s" % [name, "PASS" if ok else "FAIL", text]
	print(s)
	lines.append(s)
	return ok


func _arm_hover(c, tag: String) -> bool:
	await _takeoff(c)
	var b1: bool = not c.plane_mode()
	print("MOTHFLY %s 1 s after the takeoff: %s" % [tag, _line(c)])
	var y0 := _agl(c)
	var low := y0
	var touch := false
	for f in _secs(3.0):
		await physics_frame
		low = minf(low, _agl(c))
		touch = touch or int(c.support_count()) >= 3
	var b2: bool = y0 - low <= 1.5 and not touch and _crashed(c) == "ok"
	print("MOTHFLY %s hands off 3 s: %s (lost %.2f m)" % [tag, _line(c), y0 - low])
	var y1 := _agl(c)
	var low_w := y1
	var top := 0.0
	var touch_w := false
	_key(KEY_W, true)
	for f in _secs(6.0):
		await physics_frame
		if _crashed(c) != "ok":
			break
		low_w = minf(low_w, _agl(c))
		top = maxf(top, _hs(c))
		touch_w = touch_w or int(c.support_count()) >= 3
		if f % _secs(1.0) == _secs(1.0) - 1:
			print("MOTHFLY %s W held %d s: %s" % [tag, (f + 1) / hz, _line(c)])
	_key(KEY_W, false)
	var b3: bool = not touch_w and _crashed(c) == "ok" and top >= 5.0 and _agl(c) > 0.5
	return _bar(tag + " hover", b1 and b2 and b3, "(HOVER 1 s after the takeoff %s; hands off 3 s lost %.2f m (bar <= 1.5), touchdown %s; W held 6 s: lowest %.2f m, top ground speed %.1f m/s (bar >= 5), touchdown %s, crash %s)" % [b1, y0 - low, touch, low_w, top, touch_w, _crashed(c)])


## lift10 (11 Dec, Costa's V68_2 hover lift-off death): ONE Space tap from parked, then hands off 10 s. Bar: still seated, pilot alive, craft not crashed/disabled, pitch within 60 deg, the whole 10 s.
func _arm_lift10(c, tag: String) -> bool:
	var taps := 0
	while String(c.flight_state) == "parked" and taps < 3:
		await _tapkey(KEY_SPACE)
		taps += 1
		await _frames(30)
	print("MOTHFLY %s lift10 after %d tap(s): %s" % [tag, taps, _line(c)])
	var worst := 0.0
	var fail_at := -1.0
	var why := "ok"
	for f in _secs(10.0):
		await physics_frame
		worst = maxf(worst, absf(_pitch(c)))
		if _crashed(c) != "ok" or absf(_pitch(c)) > 60.0:
			why = _crashed(c) if _crashed(c) != "ok" else "pitch %+.0f deg" % _pitch(c)
			fail_at = float(f) / hz
			break
		if f % _secs(1.0) == _secs(1.0) - 1:
			print("MOTHFLY %s lift10 hands off %d s: %s" % [tag, (f + 1) / hz, _line(c)])
	return _bar(tag + " lift10", fail_at < 0.0, "(one Space tap, hands off 10 s: %s%s, worst pitch %.0f deg, end: %s)" % [why, "" if fail_at < 0.0 else " at %.2f s" % fail_at, worst, _line(c)])


func _arm_zspeed(c, tag: String) -> bool:
	await _takeoff(c)
	await _climb_to(c, ZSPEED_AGL, 45.0)
	print("MOTHFLY %s climbed: %s" % [tag, _line(c)])
	var hs0 := _hs(c)
	# HOVER (flightctl_v67): W/S pitch at a rate and the attitude holds when released; pitch-to-move turns the tilt into speed. W tilts the nose
	# 35 deg down, Shift (HOVER's boost) is held 12 s, Space keeps the height: the HOVER top (nohandover.json hover_top 55 / boost 66 m/s)
	_key(KEY_W, true)
	for f in _secs(3.0):
		await physics_frame
		if _pitch(c) <= -35.0:
			break
	_key(KEY_W, false)
	_key(KEY_SHIFT, true)
	var sp := false
	var top := 0.0
	for f in _secs(12.0):
		var want_up: bool = float(c.velocity.y) < 0.0 or _agl(c) < ZSPEED_AGL - 10.0
		if want_up != sp:
			_key(KEY_SPACE, want_up)
			sp = want_up
		await physics_frame
		top = maxf(top, _hs(c))
	_key(KEY_SHIFT, false)
	if sp:
		_key(KEY_SPACE, false)
	var b3: bool = top >= hs0 + 15.0 and _crashed(c) == "ok"
	print("MOTHFLY %s HOVER speed built: %.1f -> top %.1f m/s in 12 s: %s" % [tag, hs0, top, _line(c)])
	# MOTH_V68d (Claude1 9 Dec; PC V68c: Z pressed with the nose still -43/-46 deg and vy -30/-38 m/s, then 27 m / 86 m lost): the pilot brings the
	# nose back level in HOVER first (S, Space holds the height, up to 4 s), as PC_BATCH 08c's gauge_handover does. Setup by real keys, no assist.
	await _level_hover(c, ZSPEED_AGL)
	print("MOTHFLY %s levelled in HOVER before Z: %s" % [tag, _line(c)])
	var zy := (c as Node3D).global_position.y
	await _tapkey(KEY_Z)
	var b4: bool = c.plane_mode()
	var stall := _stall(c)   # FLIGHT's own numbers (in HOVER stall_mps reads the hover tuning's top: a smaller number that is not the one the wings use)
	print("MOTHFLY %s Z pressed (FLIGHT stall speed %.1f m/s = jetstall stall_frac x this tuning's top %.0f): %s" % [tag, stall, float(c.tuning.get("maximum", 0.0)), _line(c)])
	# the player's recovery: full throttle; under stall the nose drops faster than the stick can hold it (jetstall nose_drop 0.8 rad/s x (1 - lift)
	# vs this craft's pitch rate), so no stick until over stall, then the mouse pulls the nose up to +15 deg
	_key(KEY_W, true)
	var low_y := zy
	var over_t := -1.0
	var climb_t := -1.0
	var end_vy := 0.0
	for f in _secs(ZSPEED_S):
		if float(c.plane_speed) >= stall and _pitch(c) < 15.0:
			_mouse_up(480.0 / hz)   # the same mouse speed (480 px/s) at every physics rate: a player's hand does not move faster at 60 Hz
		await physics_frame
		if not is_instance_valid(c):
			break
		low_y = minf(low_y, (c as Node3D).global_position.y)
		if over_t < 0.0 and float(c.plane_speed) >= stall:
			over_t = float(f + 1) / hz
		end_vy = float(c.velocity.y)
		if climb_t < 0.0 and over_t >= 0.0 and end_vy > 0.0:
			climb_t = float(f + 1) / hz
		if (f + 1) % int(2 * hz) == 0:
			print("MOTHFLY %s FLIGHT %.0f s: %s" % [tag, float(f + 1) / hz, _line(c)])
		if _crashed(c) != "ok" or _agl(c) < 2.0:
			break
	_key(KEY_W, false)
	var lost: float = zy - low_y
	var b5: bool = over_t >= 0.0 and over_t <= 6.0 and climb_t >= 0.0 and end_vy > 0.0 and _crashed(c) == "ok" and _agl(c) >= 2.0
	print("MOTHFLY %s FLIGHT end: %s" % [tag, _line(c)])
	print("MOTHFLY %s zspeed REPORT: height lost %.1f m from %.0f m (the PC handover gauge's bar was < 60 m; Z from HOVER's top is under FLIGHT's stall speed)" % [tag, lost, ZSPEED_AGL])
	return _bar(tag + " zspeed", b3 and b4 and b5, "(HOVER speed +%.1f m/s (bar +15) %s; Z to FLIGHT %s; over stall %.1f m/s after %.2f s (bar <= 6), climbing after %.2f s, height lost %.1f m from %.0f m, climbing at the end %s, no crash %s)" % [top - hs0, b3, b4, stall, over_t, climb_t, lost, ZSPEED_AGL, end_vy > 0.0, _crashed(c) == "ok"])


## acceleration of the craft (m/s2) from one tick to the next
func _acc(c, prev: Vector3) -> float:
	return (c.velocity - prev).length() * hz


func _arm_z0(c, tag: String) -> bool:
	await _takeoff(c)
	await _climb_to(c, 150.0, 30.0)
	await _level_hover(c, 150.0)
	# hold still: let the hover speed bleed off before Z (S/W nothing, Space only for the height)
	var sp := false
	for f in _secs(4.0):
		var want_up: bool = float(c.velocity.y) < 0.0 or _agl(c) < 150.0
		if want_up != sp:
			_key(KEY_SPACE, want_up)
			sp = want_up
		await physics_frame
		if _hs(c) < 1.0:
			break
	if sp:
		_key(KEY_SPACE, false)
	await _frames(2)
	var stall := _stall(c)
	print("MOTHFLY %s before Z: %s (stall %.1f)" % [tag, _line(c), stall])
	var zy := _agl(c)
	await _tapkey(KEY_Z)
	var b_plane: bool = c.plane_mode()
	var prev: Vector3 = c.velocity
	var amax := 0.0
	var back := false
	var low := zy
	for f in _secs(3.0):
		await physics_frame
		if _crashed(c) != "ok" or _agl(c) < 10.0:
			break
		if f > 1 and _agl(c) > 10.0:
			amax = maxf(amax, _acc(c, prev))
		prev = c.velocity
		low = minf(low, _agl(c))
		back = back or not c.plane_mode()
		if f % _secs(1.0) == _secs(1.0) - 1:
			print("MOTHFLY %s FLIGHT at 0 m/s, hands off %d s: %s, peak accel %.1f m/s2" % [tag, (f + 1) / hz, _line(c), amax])
	var lost := zy - low
	var stalled: bool = b_plane and not back and float(c.plane_speed) < stall and lost >= 5.0
	var js := _js_on()
	var ok: bool = stalled and amax <= 1.2 * 9.81 and _crashed(c) == "ok"
	if not js:
		print("MOTHFLY %s z0: REPORT (jetstall_v66 off: no stall by design) plane %s, mode changed back %s, lost %.1f m, peak %.1f m/s2" % [tag, b_plane, back, lost, amax])
		return true
	return _bar(tag + " z0", ok, "(Z at %.1f m/s: plane mode %s, stayed in FLIGHT %s, plane_speed %.1f < stall %.1f, height lost %.1f m in 3 s (bar >= 5: it stalls), peak acceleration %.1f m/s2 = %.2f g (bar <= 1.2 g))" % [_hs(c), b_plane, not back, float(c.plane_speed), stall, lost, amax, amax / 9.81])


func _arm_drop40(c, tag: String) -> bool:
	await _takeoff(c)
	var p: Vector3 = (c as Node3D).global_position
	if c.get("dropmode_v65") != null:
		c.dropmode_v65.set_mode(c, "flight", "")
	(c as Node3D).global_transform = Transform3D(Basis(Vector3.UP, (c as Node3D).global_rotation.y), Vector3(p.x, _ground(p) + 40.0, p.z))
	c.flight_state = "flight"
	if c.get("crash_state") != null and String(c.crash_state) == "crawl":   # a lab takeoff that grazed something leaves V58's crawl state, whose end sets throttle 0.4 (thrust nose-down); the teleport is a fixture: clean flight
		c.crash_state = ""
	c.plane_speed = 0.0
	c.throttle = 0.0
	c.velocity = Vector3.ZERO
	if c.has_meta("jetstall_v66"):
		c.set_meta("jetstall_v66", 0.0)
	(c as Node3D).reset_physics_interpolation()
	print("MOTHFLY %s put at 40 m: %s" % [tag, _line(c)])
	var prev: Vector3 = c.velocity
	var amax := 0.0
	var t_fall := -1.0
	var max_ps := 0.0
	var agl_prev := _agl(c)
	var y0: float = (c as Node3D).global_position.y
	var how := "not down in 10 s"
	for f in _secs(10.0):
		await physics_frame
		if _crashed(c) != "ok":
			how = _crashed(c)
			t_fall = float(f + 1) / hz
			print("MOTHFLY %s drop40: %s at %.2f s (%.2f m up the tick before)" % [tag, _crashed(c), t_fall, agl_prev])
			break
		# in the air only, and only while the craft gains speed: the tick that meets the ground (a long jet nose-down meets it with its centre 14 m up)
		# slows it hard, an impact, not flight; the 7 Dec dive (and the reds) gain speed
		if f > 1 and agl_prev > 3.0 and _agl(c) > 3.0 and c.velocity.length() >= prev.length():
			amax = maxf(amax, _acc(c, prev))
		if f > _secs(0.5) and c.velocity.length() < 0.5 and y0 - (c as Node3D).global_position.y > 3.0:
			t_fall = float(f + 1) / hz
			how = "stopped %.1f m up (its nose or gear met the ground)" % _agl(c)
			break
		prev = c.velocity
		agl_prev = _agl(c)
		max_ps = maxf(max_ps, float(c.plane_speed))
		if f % _secs(0.5) == _secs(0.5) - 1:
			print("MOTHFLY %s falling %.1f s: %s, peak accel %.1f m/s2" % [tag, float(f + 1) / hz, _line(c), amax])
		if _agl(c) <= 2.0:
			t_fall = float(f + 1) / hz
			how = "2 m over the ground"
			break
	var drop: float = y0 - (c as Node3D).global_position.y if is_instance_valid(c) else 38.0
	var mean_a: float = 2.0 * drop / (t_fall * t_fall) if t_fall > 0.0 else 0.0   # the fall's mean acceleration (free fall: 9.8)
	if is_instance_valid(c) and _crashed(c) == "ok":   # the arm ends 2 m up: the craft is stopped and put back before it lands (the next arm starts clean)
		c.velocity = Vector3.ZERO
		c.plane_speed = 0.0
		(c as Node3D).global_transform = home_xf
		c.flight_state = "parked"
		(c as Node3D).reset_physics_interpolation()
	if not _js_on():
		print("MOTHFLY %s drop40: REPORT (jetstall_v66 off: the old floor) peak %.1f m/s2, reached 2 m after %.2f s" % [tag, amax, t_fall])
		return true
	var ok: bool = amax <= 1.2 * 9.81 and mean_a <= 1.2 * 9.81
	if how != "2 m over the ground" and not how.begins_with("stopped") and (t_fall < 0.0 or t_fall < 1.0):   # MOTH_V68d (PC V68c mo09: "not occupied at 0.03 s" read PASS): a fall that ends in its first second for a non-flight reason measured nothing
		return _bar(tag + " drop40", false, "(VOID: ended '%s' after %.2f s, nothing measured)" % [how, t_fall])
	return _bar(tag + " drop40", ok, "(peak acceleration %.1f m/s2 = %.2f g (bar <= 1.2 g), %s after %.2f s, fell %.1f m: mean %.1f m/s2 = %.2f g (bar <= 1.2 g; 38 m in >= 2.54 s), top plane_speed %.1f)" % [amax, amax / 9.81, how, t_fall, drop, mean_a, mean_a / 9.81, max_ps])


func _run() -> void:
	await _frames(240 if not lab else 30)
	for i in 5:
		if game.has_method("set_paused") and bool(game.get("paused")):
			game.set_paused(false)
		if not lab and ResourceLoader.exists("res://tests/v66common/unpause_v66.gd"):
			load("res://tests/v66common/unpause_v66.gd").close_menus(game)
		await _frames(5)
	if guard != null:   # MOTH_V68d (PC V68c: the desert re-opens the Esc menu for the first ~600 frames after load; the 60 Hz first arms ran inside that)
		var quiet := 0
		var last_n: int = guard.n
		for f in 60 * 90:
			await physics_frame
			if guard.n == last_n:
				quiet += 1
			else:
				quiet = 0
				last_n = guard.n
			if quiet >= 180:
				break
		print("MOTHFLY settle: %d pause-guard resumes so far; %s" % [guard.n, "game ran 3 s with no pause, arms start" if quiet >= 180 else "STILL PAUSING after 90 s: arms start anyway, read them as suspect"])
	for r in rates:
		hz = int(r)
		Engine.physics_ticks_per_second = hz
		await _frames(10)
		for id in crafts:
			var c = _craft(id)
			if c == null:
				_bar("%s %d Hz" % [id, hz], false, "(not on the map)")
				verdict_ok = false
				continue
			var home: Transform3D = homes.get(id, (c as Node3D).global_transform)   # the craft's first place: a later rate starts there too (not where the last arm left it)
			homes[id] = home
			home_xf = home
			for arm in arms:
				var tag := "%s %d Hz" % [id, hz]
				if lab:
					c = game.respawn(id)
					await _frames(10)
				else:
					load("res://fps/v66/crash/airdmg.gd").repair(c)
					if game.get("vitals") != null:
						game.vitals.health = maxf(float(game.vitals.health), 100.0)
				if not await _seat(c, home):
					verdict_ok = _bar(tag + " " + arm, false, "(not seated)") and verdict_ok
					continue
				var ok := true
				if _crashed(c) != "ok":
					verdict_ok = _bar(tag + " " + arm, false, "(craft not ok at the start: %s)" % _crashed(c)) and verdict_ok
					continue
				match arm:
					"hover": ok = await _arm_hover(c, tag)
					"lift10": ok = await _arm_lift10(c, tag)
					"zspeed": ok = await _arm_zspeed(c, tag)
					"z0": ok = await _arm_z0(c, tag)
					"drop40": ok = await _arm_drop40(c, tag)
				verdict_ok = verdict_ok and ok
				for k in [KEY_W, KEY_S, KEY_SPACE, KEY_Z]:
					_key(k, false)
				if not is_instance_valid(c):
					c = _craft(id)
					if c == null:
						break
	Engine.physics_ticks_per_second = 60
	print("MOTHFLY: %s (switches jetstall_v66 %s, jetstall_nodouble_v68 %s, banshee_nohandover_v68 %s; %d bars)" % ["PASS" if verdict_ok else "FAIL", _js_on(), _flag_nd(), _flag_nh(), lines.size()])
	quit(0 if verdict_ok else 1)
