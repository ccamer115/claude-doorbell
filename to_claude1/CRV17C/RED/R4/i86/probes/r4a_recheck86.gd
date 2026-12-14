## R4 i86 (r4a, cloud only, not shipped): probe_recheck with the craft taken through req (survival puts parked craft away) and seat retries. From: C1 NEXT QUEUE2 item 3 (Claude2 L0, 5 Dec 2026): flight re-checks on the laptop master with flightctl v3 + bombardlag2. Fiction: a video game. Test code only.
## The played desert (the S3 PLAY env from the run script), survival off. Every judged action goes through the real input path (tools/realinput/ri.gd).
## Setup only (never judged): the player is seated with possession.enter; the hull is set level and still between rows (as probe_flightctl).
##   RC-102 <id>   hover, D held 0.5 s: the hull rolls right >= 1.5 deg (#102 "hover has no roll")
##   RC-91  pelican hover, hands off 2 s after a level stop: |pitch| < 3 deg and ground speed < 1 m/s (#91 "Drawbridge hover looks like forward flight");
##                 the mode, nose pitch, speed and the model's pitch against the hull are printed
##   RC-86  hawk   W held 0.5 s at height and near the ground, then let go: after release the pitch moves < 1.5 deg in 1 s (no stick-on going down) and
##                 never springs back up > 1 deg (no bounce) (#86 "Ballista nose-down bounce / stick"); the pitch series is printed
##   RC-103 <id>   hover at speed (W held 2 s, let go), Z (the mode key): FLIGHT within 1 s, and the ground speed 1 s after Z >= 80% of the speed before
##                 (#103 "Z from hover into fast mode kills speed")
## Red: REACH_FLIGHTCTL_V67=off (A/D yaw, W climbs: RC-102 must FAIL). Prints "RECHECK: PASS|FAIL (n)".
extends SceneTree

const RI := preload("res://tools/realinput/ri.gd")
const FC := preload("res://fps/v67/flightctl/flightctl.gd")
const FLP := "res://fps/v66/bfflight/flight.gd"

var game
var fails := 0
var rows: Array = []


func _initialize() -> void:
	var menu = JSON.parse_string(FileAccess.get_file_as_string("res://data/ui/tests_menu_v59.json"))
	var env := _row_env(menu, "v66_desert_play_medium")
	for k in env:
		if OS.get_environment(k) == "":
			OS.set_environment(k, str(env[k]))
	OS.set_environment("REACH_DESERT_ARM", "nowaves")
	root.size = Vector2i(1280, 720)
	game = (load("res://fps/scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(game)
	create_timer(700.0).timeout.connect(func():
		print("RECHECK: FAIL (watchdog)")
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


func _check(name: String, ok: bool, msg: String) -> void:
	rows.append("%s: %s (%s)" % [name, "PASS" if ok else "FAIL", msg])
	print("RC row %s: %s (%s)" % [name, "PASS" if ok else "FAIL", msg])
	if not ok:
		fails += 1


static func att(c) -> Vector3:
	var b: Basis = (c as Node3D).global_basis.orthonormalized()
	return Vector3(rad_to_deg(asin(clampf((-b.z).y, -1.0, 1.0))), rad_to_deg(-asin(clampf(b.x.y, -1.0, 1.0))), FC.heading(c))


static func dh(a: float, b: float) -> float:
	return rad_to_deg(angle_difference(a, b))


static func gspeed(c) -> float:
	var v: Vector3 = c.velocity
	return Vector2(v.x, v.z).length()


func _find(id: String):
	for a in game.aircraft:
		if is_instance_valid(a) and String(a.get("actor_id")) == id:
			return a
	return null


func _seat(c, id: String) -> bool:
	if game.possession.seat != null:
		game.possession.release()
		await _f(20)
	game.player.global_position = (c as Node3D).to_global(c.board_anchor)
	await _f(3)
	var ok: bool = game.possession.enter(c, false) and game.possession.seat == c
	for tries in 120:
		if ok:
			break
		await _f(30)
		game.player.global_position = (c as Node3D).to_global(c.board_anchor)
		await _f(2)
		ok = game.possession.enter(c, false) and game.possession.seat == c
	if not ok:
		_check("%s SEAT" % id, false, "not seated (%s)" % String(game.possession.get("message")))
	RI.release_all([KEY_W, KEY_S, KEY_A, KEY_D, KEY_SPACE, KEY_CTRL])   # nothing held: demo's awaiting_release (set by the seat entry) clears
	await _f(30)
	return ok


func _level(c) -> void:
	var h: float = FC.heading(c)
	var t := Transform3D(Basis(Vector3.UP, h), (c as Node3D).global_position)
	if c.pose_clear(t):
		(c as Node3D).global_transform = t
	c.velocity = Vector3.ZERO
	c.pitch_velocity = 0.0
	c.roll_velocity = 0.0
	c.yaw_velocity = 0.0
	c.pitch_pending = 0.0
	var s: Dictionary = load(FLP).st(c)
	if not s.is_empty():
		s["fc_yaw"] = 0.0
		s["roll_pending"] = 0.0
	await _f(30)


func _lift_key(c) -> int:
	return KEY_SPACE if FC.active(c) else KEY_W


func _climb(c, frames: int) -> float:
	var y0: float = (c as Node3D).global_position.y
	await RI.hold(self, _lift_key(c), frames)
	await _f(40)
	return (c as Node3D).global_position.y - y0


func _mode(c) -> String:
	return "FLIGHT" if bool(c.plane_mode()) else "HOVER"


func _run() -> void:
	var LS = load("res://client/v60/loadscreen/loadscreen.gd") if ResourceLoader.exists("res://client/v60/loadscreen/loadscreen.gd") else null
	await _f(20)
	var w := 0.0
	while LS != null and LS.active() and w < 180.0:
		await create_timer(0.5, true, false, true).timeout
		w += 0.5
	load("res://tests/v66common/unpause_v66.gd").unpause(game)
	await _f(60)
	if ResourceLoader.exists("res://tests/v67surv/dropin_wait.gd"):
		print("RC dropin: ", await load("res://tests/v67surv/dropin_wait.gd").clear(self, game))
	paused = false
	await _f(10)
	var zkey: int = int(load("res://fps/v65/dropmode/loader.gd").key_code())
	print("RC switches: flightctl %s bombardlag2 '%s' dropmode key %s" % [FC.on(), OS.get_environment("REACH_BOMBARDLAG2_V67"), OS.get_keycode_string(zkey)])
	var ids: Array = ["pelican", "falcon", "hawk", "vulture"]
	if OS.get_environment("RC_IDS") != "":
		ids = Array(OS.get_environment("RC_IDS").split(","))
	for id in ids:
		var c = _find(id)
		var rqr: Dictionary = load("res://fps/v58/req/req.gd").of(game).request("local", id)
		print("RC req %s: %s" % [id, str(rqr)])
		if rqr.get("vehicle") != null:
			c = rqr.get("vehicle")
			await _f(120)
		if c == null:
			print("RC %s: not on the map" % id)
			continue
		if not await _seat(c, id):
			continue
		var up := await _climb(c, 150)
		print("RC %s: climbed %.1f m, mode %s, heli_on %s, flightctl active %s, awaiting_release %s, game paused %s, tree paused %s, occupied %s" % [id, up, _mode(c), load(FLP).heli_on(c), FC.active(c), str(game.get("awaiting_release")), str(game.get("paused")), str(paused), str(c.get("occupied"))])
		if OS.get_environment("RC_ONLY103") == "1":   # zkeep2 gate (Claude1 21:07Z): nose -30/-60/-80, speed at the first FLIGHT ticks within 5% of before Z
			for nose in [-30.0, -60.0, -80.0]:
				await _row103n(c, id, nose, zkey)
			continue		# #102 roll in hover
		await _level(c)
		var a0 := att(c)
		RI.key(KEY_D, true)
		await _f(30)
		RI.key(KEY_D, false)
		var a1 := att(c)
		_check("RC-102 %s" % id, a1.y - a0.y >= 1.5, "hover, D 0.5 s: roll %.1f -> %.1f deg (bar >= +1.5), heading moved %.1f deg" % [a0.y, a1.y, dh(a0.z, a1.z)])
		# #91 Drawbridge hover pose
		if id == "pelican":
			await _level(c)
			await _f(120)
			var a := att(c)
			var m: Node3D = c.get("model")
			var mp := rad_to_deg(m.rotation.x) if m != null else 0.0
			_check("RC-91 %s" % id, absf(a.x) < 3.0 and gspeed(c) < 1.0, "hands off 2 s in hover: mode %s, pitch %.1f deg (bar |.| < 3), roll %.1f, ground speed %.2f m/s (bar < 1), model pitch vs hull %.1f deg" % [_mode(c), a.x, a.y, gspeed(c), mp])
		# #86 Ballista nose-down: at height, then near the ground
		if id == "hawk":
			for where in ["high", "low"]:
				await _level(c)
				if where == "low":
					var T = load("res://sim/v66/desert/terrain.gd")
					var p: Vector3 = (c as Node3D).global_position
					var agl: float = p.y - float(T.height_at(p.x, p.z))
					var t := Transform3D((c as Node3D).global_basis, Vector3(p.x, p.y - maxf(0.0, agl - 4.0), p.z))   # setup: 4 m above the ground
					if c.pose_clear(t):
						(c as Node3D).global_transform = t
					await _f(30)
				a0 = att(c)
				await RI.hold(self, KEY_W, 30)
				var ser: Array = []
				var pk := att(c).x
				var lo := pk
				var hi_after := pk
				for i in 6:
					await _f(10)
					var x := att(c).x
					ser.append("%.1f" % x)
					lo = minf(lo, x)
					hi_after = maxf(hi_after, x)
				var stick := absf(att(c).x - pk) >= 1.5
				var bounce := hi_after - lo > 1.0 and hi_after > pk + 1.0
				var Tt = load("res://sim/v66/desert/terrain.gd")
				var pp: Vector3 = (c as Node3D).global_position
				_check("RC-86 %s %s" % [id, where], a0.x - pk >= 2.0 and not stick and not bounce, "W 0.5 s: pitch %.1f -> %.1f deg (bar <= -2); after release every 1/6 s: %s (stick bar < 1.5 deg drift, bounce bar < 1 deg back up); height above ground %.1f m" % [a0.x, pk, " ".join(PackedStringArray(ser)), pp.y - float(Tt.height_at(pp.x, pp.z))])
		# #103 Z from hover at speed
		await _level(c)
		await _climb(c, 60)
		var steep := OS.get_environment("RC103_STEEP") == "1"   # the first run's case: W held 2 s (nose ~-55 deg, 8-14 m/s), Z 1/3 s after release
		RI.key(KEY_W, true)
		await _f(120 if steep else 30)
		RI.key(KEY_W, false)
		await _f(20 if steep else 120)   # moderate: W 0.5 s, hands off 2 s: it gathers speed
		var v0 := gspeed(c)
		var t0 := (c.velocity as Vector3).length()
		var p0 := att(c).x
		var m0 := _mode(c)
		await RI.tap(self, zkey)
		var m1 := m0
		var vmin := v0
		for i in 60:
			await physics_frame
			vmin = minf(vmin, gspeed(c))
			if OS.get_environment("RC_DIAG") == "1" and i % 6 == 0:
				print("RC103 diag %s f%d: mode %s plane_speed %.1f throttle %.2f state %s vel %s max %s ff %s crash '%s' contacts %d" % [id, i, _mode(c), float(c.plane_speed), float(c.throttle), String(c.flight_state), str((c.velocity as Vector3).snapped(Vector3.ONE * 0.1)), str(c.tuning.get("maximum")), str(c.get("ff") is Dictionary and not (c.ff as Dictionary).is_empty()), String(c.get("crash_state")), int(c.support_count())])
			m1 = _mode(c)
		var v1 := gspeed(c)
		var t1 := (c.velocity as Vector3).length()
		_check("RC-103 %s" % id, m0 == "HOVER" and m1 == "FLIGHT" and t1 >= 0.8 * t0 and t0 > 3.0 and String(c.get("crash_state")) == "", ("W 2 s (steep), Z" if steep else "W 0.5 s, 2 s on, then Z") + ": mode %s -> %s, nose %.1f deg; speed %.1f m/s before (setup > 3), %.1f 1 s after (bar >= 80%%); ground speed %.1f -> %.1f (lowest %.1f); crash '%s' (bar none)" % [m0, m1, p0, t0, t1, v0, v1, vmin, String(c.get("crash_state"))])
		if bool(c.plane_mode()):
			await RI.tap(self, zkey)
			await _f(30)
	if game.possession.seat != null:
		game.possession.release()
	RI.release_all([KEY_W, KEY_S, KEY_A, KEY_D, KEY_SPACE, KEY_CTRL, KEY_ALT, zkey])
	print("RECHECK table:")
	for r in rows:
		print("  RC " + r)
	print("RECHECK: %s (%d) flightctl %s" % ["PASS" if fails == 0 else "FAIL", fails, FC.on()])
	quit(0 if fails == 0 else 1)

## RC-103N: level, climb, W (real) until the nose reaches `nose` (at most 4 s), let go, 1/4 s, then Z. Speed |v| just before Z vs 3 and 6 frames into FLIGHT
## (bar: within 5%, no instant kill), plus 1 s later and the ground speed (printed). Back to HOVER and level after.
func _row103n(c, id: String, nose: float, zkey: int) -> void:
	await _level(c)
	await _climb(c, 150)
	await _level(c)
	RI.key(KEY_W, true)
	var n := 0
	while att(c).x > nose and n < 240:
		await physics_frame
		n += 1
	RI.key(KEY_W, false)
	await _f(15)
	var p0 := att(c).x
	var t0 := (c.velocity as Vector3).length()
	if OS.get_environment("RC_DIAG") == "1":
		print("RC103N diag %s %d before: mode %s v %s plane_speed %.2f" % [id, int(nose), _mode(c), str((c.velocity as Vector3).snapped(Vector3.ONE * 0.1)), float(c.plane_speed)])
	var g0 := gspeed(c)
	await RI.tap(self, zkey)
	var k := 0
	while _mode(c) != "FLIGHT" and k < 30:
		await physics_frame
		k += 1
	for i in 3:
		await physics_frame
		if OS.get_environment("RC_DIAG") == "1":
			print("RC103N diag %s %d f%d: mode %s plane_speed %.2f |v| %.2f v %s throttle %.3f zk2 %s state %s max %s" % [id, int(nose), i, _mode(c), float(c.plane_speed), (c.velocity as Vector3).length(), str((c.velocity as Vector3).snapped(Vector3.ONE * 0.1)), float(c.throttle), str((c as Object).has_meta("zkeep2_dir")), String(c.flight_state), str(c.tuning.get("maximum"))])
	var t3 := (c.velocity as Vector3).length()
	await _f(3)
	var t6 := (c.velocity as Vector3).length()
	await _f(54)
	var t60 := (c.velocity as Vector3).length()
	var g60 := gspeed(c)
	var worst := minf(t3, t6)
	_check("RC-103N %s %d" % [id, int(nose)], _mode(c) == "FLIGHT" and t0 > 3.0 and worst >= 0.95 * t0 and maxf(t3, t6) <= 1.15 * t0,
		"nose %.1f deg (want %d) after W %d frames; |v| %.1f m/s before Z, %.1f / %.1f at 3 / 6 frames into FLIGHT (bar: no loss over 5%%; a gain up to 15%% is the dive, gravity), %.1f after 1 s; ground speed %.1f -> %.1f; FLIGHT after %d frames; crash '%s'" % [p0, int(nose), n, t0, t3, t6, t60, g0, g60, k, String(c.get("crash_state"))])
	if bool(c.plane_mode()):
		await RI.tap(self, zkey)
		await _f(30)
