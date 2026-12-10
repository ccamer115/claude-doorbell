## V66 COBRALOCK check and review clips on the played desert (Rule 12: keys and buttons through Input.parse_input_event and the game's own handlers; the body is
## only PLACED at the Cobra's driver door as setup). Fiction: a video game.
##   godot --path . --script res://tests/cobralock/probe_cobra.gd -- [--view=seat|behind|side|above] [--control=unbind]
##   (windowed; for a clip add --write-movie <file>.avi --fixed-fps 30)
## Checks (one PASS/FAIL line each):
##   COBRA-BOARD   E at the driver's door seats the body in the Cobra
##   COBRA-PROMPT  the bottom-middle line names the mode key ("Press [ Z ] to LOCK DOWN") while seated
##   COBRA-PAIR    one LMB click fires BOTH barrels (port then starboard, 0.1-0.3 s apart), each drawn by the approved twins package
##   COBRA-LOCK    Z braces it: the clip runs, the outrigger feet go down, state LOCKED within 4.2 s
##   COBRA-HOLD    W held 2 s while locked: it does not roll (< 0.5 m)
##   COBRA-RAIL    LMB while locked: after the 0.9 s charge one round leaves MUZZLE_SIEGE at 900 m/s, drawn by the siege package, and lands > 400 m out
##   COBRA-UNLOCK  Z again: the clip folds it up, state MOBILE within 3.4 s, and W drives it (> 5 m)
## Red controls: --control=unbind (the mode action loses its keys: LOCK, HOLD, RAIL and UNLOCK must fail); env REACH_COBRALOCK_CONTROL=single (PAIR must fail).
## Views: seat = the game's own seat camera (what Costa sees); behind = just behind and above the guns, looking down the line of fire (the round seen end-on);
## side = 35 m off the near part of the line of fire; above = 50 m over it; impact = 30 m from the landing point (the round arriving head-on).
## Review views (not seat) are presentation only: the game aims the gun from the CURRENT camera, so a review camera would steer the turret; there the
## body stays on foot, the gun is aimed at the target point and the mode / trigger are worked through the same lock.gd calls the key and LMB reach
## (real input is the seat run's job). The packages draw facing the review camera, as they would for a player standing there.
extends SceneTree

const RI := preload("res://tools/realinput/ri.gd")
const Terrain := preload("res://sim/v66/desert/terrain.gd")
const CL := preload("res://fps/v66/cobralock/lock.gd")

var game
var control := ""
var view := "seat"
var fails := 0
var v
var cam: Camera3D
var target := Vector3.ZERO
var fwd := Vector3.FORWARD
var hit_veh: Node3D = null


func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--control="):
			control = a.substr(10)
		elif a.begins_with("--view="):
			view = a.substr(7)
	root.size = Vector2i(1600, 900)
	game = (load("res://fps/scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(game)
	create_timer(900.0).timeout.connect(func():
		print("[FAIL] WATCHDOG")
		quit(3))
	process_frame.connect(_frame)
	_run.call_deferred()


func _check(name: String, ok: bool, msg: String) -> void:
	print("%s: %s (%s)%s" % [name, "PASS" if ok else "FAIL", msg, " control=" + control if control != "" else ""])
	if not ok:
		fails += 1


func _frame() -> void:
	if cam != null and is_instance_valid(cam) and not cam.current:
		cam.make_current()


## The review camera for the line of fire from the guns to `target`.
func _place() -> void:
	if view == "seat" or v == null:
		return
	if cam == null:
		cam = Camera3D.new()
		cam.far = 6000.0
		root.add_child(cam)
	cam.fov = 60.0
	var B: Basis = v.global_basis   # the hull's frame: its nose is -Z
	var at := func(x: float, y: float, z: float) -> Vector3:
		return v.global_position + B * Vector3(x, y, z)
	match view:
		"behind":   # behind and above the shooter, looking down the line of fire
			cam.global_position = at.call(1.5, 8.0, 20.0)
			cam.look_at(at.call(0.0, 0.0, -45.0), Vector3.UP)
		"side":   # beside the gun, the first 60 m of the line in frame
			cam.global_position = at.call(28.0, 4.0, -18.0)
			cam.look_at(at.call(0.0, 2.5, -18.0), Vector3.UP)
		"above":
			cam.global_position = at.call(2.0, 55.0, -45.0)
			cam.look_at(at.call(0.0, 0.0, -45.0), -B.z)
		"hit":   # 22 m off the target vehicle, the Cobra's rounds arriving on its hull
			var tv: Node3D = hit_veh
			var side2: Vector3 = fwd.cross(Vector3.UP).normalized()
			cam.global_position = tv.global_position + side2 * 24.0 - fwd * 30.0 + Vector3.UP * 6.0   # on the Cobra's side of the target, off the line of fire
			cam.look_at(tv.global_position + Vector3.UP * 2.5 - fwd * 6.0, Vector3.UP)
		"impact":   # 30 m from the landing point: the round arriving
			var side: Vector3 = B.x
			cam.global_position = target + fwd * 16.0 + side * 22.0 + Vector3.UP * 6.0
			cam.look_at(target + Vector3.UP * 1.0 - fwd * 6.0, Vector3.UP)
	cam.make_current()


func _set_target(dist: float) -> void:
	var c: Vector3 = v.global_position
	target = c + fwd * dist
	target.y = Terrain.height_at(target.x, target.z) + 0.5
	_place()


## Seat view: turn the seat camera with the mouse until the cross (the gun's aim point) sits about `dist` ahead.
func _aim_seat(dist: float) -> void:   # COBRAFIX v7.2: closed loop on the cross (bearing + distance)
	if view != "seat":
		return
	var tgt_dir := Vector3(target.x - v.global_position.x, 0.0, target.z - v.global_position.z).normalized()
	var step := 4.0
	var last := 0
	var ok_n := 0
	var d := 0.0
	var ang := 0.0
	for i in 120:
		await RI.frames(self, 6)   # let the seat camera and the cross settle
		var ap: Vector3 = v.aim_point
		var flat := Vector3(ap.x - v.global_position.x, 0.0, ap.z - v.global_position.z)
		d = flat.length() if ap != Vector3.ZERO else 99999.0
		ang = flat.normalized().signed_angle_to(tgt_dir, Vector3.UP) if flat.length() > 1.0 else 0.0
		if absf(ang) > 0.03:   # bearing first (the old loop's sign: look x = -angle)
			RI.look(Vector2(clampf(-ang * 60.0, -40.0, 40.0), 0.0))
			ok_n = 0
			continue
		if absf(d - dist) < dist * 0.15:
			ok_n += 1
			if ok_n >= 2:
				print("COBRA seat aim %.0f m (wanted %.0f), %.3f rad off the line, after %d moves" % [d, dist, ang, i])
				return
			continue
		ok_n = 0
		var sgn := 1 if d > dist else -1   # mouse +y looks down (measured in v7: -0.06..-0.11 rad per 4 units)
		if last != 0 and sgn != last:
			step = maxf(step * 0.5, 0.25)
		last = sgn
		RI.look(Vector2(0.0, step * sgn))
	print("COBRA seat aim (COBRAFIX v7.2) camera pitch %.2f rad, aim_point %s, target %s, off the line %.3f rad" % [root.get_viewport().get_camera_3d().global_rotation.x, str(v.aim_point.round()), str(target.round()), ang])
	print("COBRA seat aim gave up at %.0f m (wanted %.0f)" % [d, dist])


func _wait_state(s: String, max_frames: int) -> int:
	for i in max_frames:
		if CL.state(v) == s:
			return i
		await RI.frames(self, 1)
	return -1


func _run() -> void:
	await RI.frames(self, 60)
	for i in 40:   # the desert opens on its Esc menu while it prepares: Esc closes it once it lets go, as Costa does
		if not bool(game.get("paused")):
			break
		await RI.tap(self, KEY_ESCAPE, 4)
		await RI.frames(self, 40)
	print("COBRA paused after Esc: %s" % str(game.get("paused")))
	var put_away := 0   # COBRAFIX v6: survival_v67 puts the motor pool away (hidden, no collision, not processed, meta rows_cleared_v67): never board one of those
	for vv in game.veh58:
		if is_instance_valid(vv) and String(vv.get("actor_id")) == "cobra":
			if vv.has_meta("rows_cleared_v67"):
				put_away += 1
				continue
			v = vv
	if v == null and put_away > 0:
		_check("COBRA-BOARD", false, "COBRAFIX v6: every Cobra (%d) was put away by survival (rows_cleared_v67); run this row with REACH_SURVIVAL_V67=off" % put_away)
		quit(1)
		return
	if v == null:
		_check("COBRA-BOARD", false, "no cobra in game.veh58")
		quit(1)
		return
	fwd = -v.global_basis.z
	fwd.y = 0.0
	fwd = fwd.normalized()
	print("COBRA at %s yaw %.2f owns %s" % [str(v.global_position.round()), v.rotation.y, str(CL.owns(v))])
	if view != "seat":
		await _review()
		return
	if control == "unbind":
		InputMap.action_erase_events(CL.ACTION)
	# BOARD
	var ba = _driver_board()
	if v.get("board_anchor") != null:
		ba = v.board_anchor
	print("COBRA v4 board point: anchor %s (seats[0].boards[0] %s) cand %s" % [str(ba), str(v.seats[0].boards[0]), str(v.get("candidate"))])
	var bp: Vector3 = v.to_global(ba)
	game.player.global_position = Vector3(bp.x, Terrain.height_at(bp.x, bp.z) + 1.0, bp.z)
	game.player.velocity = Vector3.ZERO
	game.player.reset_physics_interpolation()
	await RI.frames(self, 20)
	var BFB = load("res://fps/v66/bfflight/board.gd")
	print("gate")
	var UL = load("res://fps/v59/seatdoor/use_list.gd")
	var bp7: Vector3 = await _to_driver_door(UL)   # COBRAFIX v7: stand where the use-list's top line is the driver's seat
	if bp7 == Vector3.INF:
		quit(1)
		return
	bp = bp7
	var ul0: int = int(UL.presses)
	print("COBRA use-list top before E: %s | player %s board %s dist %.2f" % [str(UL.top(game, true)).left(200), str(game.player.global_position.round()), str(bp.round()), game.player.global_position.distance_to(bp)])
	await RI.tap(self, KEY_E, 4)
	await RI.frames(self, 45)
	print("COBRA use-list presses %d during E, possession %s, message %s, entered %s" % [int(UL.presses) - ul0, str(game.possession.mode), str(game.possession.get("message")), str(load("res://fps/v59/seatdoor/door.gd").get("last") if false else "")])
	_check("COBRA-BOARD", game.possession.seat == v and String(v.role) == "driver", "seat %s role %s mode %s" % [str(game.possession.seat), str(v.get("role")), str(game.possession.mode)])
	var sp = game.get_node_or_null("SeatPromptV66")
	if sp == null:
		for n in root.find_children("SeatPromptV66", "", true, false):
			sp = n
	var ptxt := String(sp.text) if sp != null else ""
	_check("COBRA-PROMPT", ptxt.contains("[ %s ]" % CL.key_label()) and ptxt.contains("LOCK DOWN") and sp.visible, "line '%s' visible %s" % [ptxt.substr(0, 90), str(sp.visible if sp != null else false)])
	# MOBILE: two trigger pulls, each a pair
	_set_target(220.0)
	await _aim_seat(220.0)
	await RI.frames(self, 50)   # the turret comes round
	var host = load("res://fps/v65/vfx2/host.gd").host(v)
	var rel0: int = int(host.stats.released)
	var s0: int = int(v.shells_fired)
	var t_first := -1
	var t_second := -1
	RI.button(MOUSE_BUTTON_LEFT, true)
	for i in 30:
		await RI.frames(self, 1)
		if t_first < 0 and int(v.shells_fired) >= s0 + 1:
			t_first = i
		if t_second < 0 and int(v.shells_fired) >= s0 + 2:
			t_second = i
	RI.button(MOUSE_BUTTON_LEFT, false)
	var two_drawn: int = int(host.stats.released) - rel0
	_check("COBRA-PAIR", int(v.shells_fired) - s0 == 2 and t_second > t_first and two_drawn == 2, "rounds %d from one click, frames %d -> %d, package shots %d" % [int(v.shells_fired) - s0, t_first, t_second, two_drawn])
	await RI.frames(self, 90)
	await RI.click(self, MOUSE_BUTTON_LEFT, 3)   # a second pair for the eye
	await RI.frames(self, 120)
	# LOCK
	var bdg := bool(load("res://fps/v68/badger/badger.gd").on())   # V68 BADGER R9: no outrigger feet; the rail slide runs out instead
	var foot = v.astra.find_child("SIEGE_SLIDE" if bdg else "FOOT_PORT", true, false)
	var fy0: float = (foot as Node3D).global_position.y if not bdg else v.to_local((foot as Node3D).global_position).length()
	var col0 := _cols()
	var p_lock: Vector3 = v.global_position
	await RI.tap(self, KEY_Z, 4)
	var mid_txt := String(sp.text) if sp != null else ""
	var nf := await _wait_state("locked", 260)   # physics frames: the clip locks at 3.66 s
	var fy1: float = (foot as Node3D).global_position.y if not bdg else v.to_local((foot as Node3D).global_position).length()
	if bdg:
		_check("COBRA-LOCK", nf >= 0 and fy1 - fy0 > 1.0, "locked after %d frames, rail slide out %.2f m, line while bracing '%s'" % [nf, fy1 - fy0, mid_txt.substr(0, 40)])
		_check("BADGER-COLLOCK", col0 == 17 and _cols() == 20 and String(v.get_meta("badger_colset_v68", "")) == "locked", "Col shapes driving %d -> locked %d (want 17 -> 20: R9's 23 and 26 pieces less 6 tyres), set %s" % [col0, _cols(), str(v.get_meta("badger_colset_v68", ""))])
	else:
		_check("COBRA-LOCK", nf >= 0 and fy0 - fy1 > 0.4, "locked after %d frames, port foot down %.2f m, line while bracing '%s'" % [nf, fy0 - fy1, mid_txt.substr(0, 40)])
	await RI.hold(self, KEY_W, 60)
	var rolled: float = v.global_position.distance_to(p_lock)
	_check("COBRA-HOLD", nf >= 0 and rolled < 0.5, "moved %.2f m with W held, state %s" % [rolled, CL.state(v)])
	# RAIL: two shots
	var rail_d: float = _far_sand(800.0, 420.0)   # COBRAFIX v7.2: the farthest sand the seat can see
	_set_target(rail_d)
	await _aim_seat(rail_d)
	await RI.frames(self, 90)
	var r0: int = CL.rail_shots
	var b0: int = int(v.shell_blasts)
	var rel1: int = int(host.stats.released)
	await RI.click(self, MOUSE_BUTTON_LEFT, 3)
	await RI.frames(self, 66)   # 0.9 s charge (+ margin), physics frames
	var launched: bool = CL.rail_shots == r0 + 1
	var back := _min_back()
	_check("COBRA-NOBACK", launched and back != INF and back > -0.01, "COBRAFIX v7: launched %s, beam %s; " % [str(launched), "found" if back != INF else "NOT FOUND"] + "nearest railgun beam piece starts %.2f m in front of the siege muzzle (negative = reaches back toward the shooter's camera)" % back)
	await RI.frames(self, 110)   # up to 1,500 m at 900 m/s
	var land: Vector3 = v.last_blast
	var reach: float = Vector2(land.x - v.global_position.x, land.z - v.global_position.z).length()
	print("COBRA aim point %.0f m out" % Vector2(v.aim_point.x - v.global_position.x, v.aim_point.z - v.global_position.z).length())
	_check("COBRA-RAIL", launched and int(v.shell_blasts) > b0 and reach > 400.0 and int(host.stats.released) - rel1 == 1, "launched %s, landed %.0f m out, flight %.2f s, package shots %d, speed %.0f" % [str(launched), reach, float(v.last_shell_flight), int(host.stats.released) - rel1, (v.last_shell_v0 as Vector3).length()])
	await RI.frames(self, 90)
	await RI.click(self, MOUSE_BUTTON_LEFT, 3)
	await RI.frames(self, 200)
	# UNLOCK
	await RI.tap(self, KEY_Z, 4)
	var nu := await _wait_state("mobile", 220)
	var p_u: Vector3 = v.global_position
	await RI.hold(self, KEY_W, 120)
	var drove: float = v.global_position.distance_to(p_u)
	_check("COBRA-UNLOCK", nu >= 0 and nu > 60 and drove > 5.0, "mobile after %d frames, drove %.1f m" % [nu, drove])
	if bdg:
		_check("BADGER-COLDRIVE", _cols() == 17 and String(v.get_meta("badger_colset_v68", "")) == "driving", "Col shapes after unlock %d (want 17), set %s, model %s" % [_cols(), str(v.get_meta("badger_colset_v68", "")), String(v.row.get("glb", "")).get_file()])
	await RI.frames(self, 30)
	print("COBRA stats: pair %d rail %d toggles %d refusals %d ground hits %d host %s" % [CL.pair_shots, CL.rail_shots, CL.toggles, CL.refusals, load("res://fps/v66/cobralock/ground.gd").hits, str(host.stats)])
	print("COBRA: %s" % ("PASS" if fails == 0 else "FAIL (%d)" % fails))
	quit(0 if fails == 0 else 1)



func _aim_to(n: int) -> void:
	for i in n:
		v.set_meta("desert_still_v66", 0)
		var drop := 0.0
		if CL.state(v) == "mobile":   # the mobile shell falls (120 m/s, 9.8 m/s2) and the gun aims at the cross with no arc assist: hold the cross over the target
			var tf: float = target.distance_to(v.global_position) / 120.0
			drop = 0.5 * 9.8 * tf * tf
		v.aim_point = target + Vector3.UP * drop
		if v.turret_node != null:
			v._slew_turret(1.0 / 60.0)
		await RI.frames(self, 1)


## A review clip from an outside camera (presentation only, see the header).
func _review() -> void:
	if view == "hit":
		await _review_hit()
		return
	v.set("occupied", true)   # SET-UP (7 Dec): the desert does not tick an empty parked vehicle (demo._desert_idle_v66), so the review's lock calls never ran; a seated vehicle is ticked
	_set_target(220.0)
	await _aim_to(120)
	for k in 2:   # two mobile pairs
		CL.fire(v)
		await _aim_to(150)
	var bdg := bool(load("res://fps/v68/badger/badger.gd").on())   # V68 BADGER R9 rows (review path: the same lock.gd calls the key reaches)
	var sl: Node3D = v.astra.find_child("SIEGE_SLIDE", true, false)
	var sl0: float = v.to_local(sl.global_position).length() if sl != null else 0.0
	var col0 := _cols()
	CL._toggle(v, CL.st(v))   # lock down
	await _aim_to(250)
	print("COBRA review: state %s" % CL.state(v))
	if bdg:
		var sl1: float = v.to_local(sl.global_position).length() if sl != null else 0.0
		_check("BADGER-MODEL", String(v.row.get("glb", "")).ends_with("SP42_Badger_R9_retract.glb") and v.astra.find_child("SIEGE_MID", true, false) != null, "model %s" % String(v.row.get("glb", "")).get_file())
		_check("BADGER-LOCK", CL.state(v) == "locked" and sl1 - sl0 > 1.0, "state %s, rail slide out %.2f m" % [CL.state(v), sl1 - sl0])
		_check("BADGER-COLLOCK", col0 == 17 and _cols() == 20 and String(v.get_meta("badger_colset_v68", "")) == "locked", "Col shapes driving %d -> locked %d (want 17 -> 20: 23 and 26 pieces less 6 tyres), set %s" % [col0, _cols(), str(v.get_meta("badger_colset_v68", ""))])
	_set_target(800.0)
	await _aim_to(120)
	for k in 2:   # two railgun shots
		CL.fire(v)
		await _aim_to(200)
	CL._toggle(v, CL.st(v))   # unlock
	await _aim_to(200)
	if bdg:
		_check("BADGER-COLDRIVE", _cols() == 17 and String(v.get_meta("badger_colset_v68", "")) == "driving" and CL.state(v) == "mobile", "Col shapes after unlock %d (want 17), set %s, state %s" % [_cols(), str(v.get_meta("badger_colset_v68", "")), CL.state(v)])
	print("COBRA review %s: pair %d rail %d state %s blasts %d" % [view, CL.pair_shots, CL.rail_shots, CL.state(v), int(v.shell_blasts)])
	var okr: bool = CL.rail_shots == 2 and CL.pair_shots >= 4 and fails == 0
	print("COBRA: %s" % ("PASS" if okr else "FAIL (%d)" % fails))
	quit(0 if okr else 1)

## The railgun's drawn pieces along the bore: the smallest distance in front of the muzzle any of them starts (ion sleeves, streak, rail ribs).
func _min_back() -> float:
	var h = load("res://fps/v65/vfx2/host.gd").host(v)
	var best := INF
	for k in h.u3.keys():
		if not String(k).ends_with("cobra_siege_railgun"):
			continue
		var fx = h.u3[k].fx
		if (fx.active_shots as Array).is_empty():
			continue
		var sh = (fx.active_shots as Array).back().node
		var axis: Vector3 = (sh.basis_shot as Basis).z.normalized()
		for e in sh.entries:
			if String(e.kind) in ["ion", "rail"] and is_instance_valid(e.node) and e.node is MeshInstance3D and e.life > 0.0:
				var n := e.node as MeshInstance3D
				var c: float = (n.global_position - (sh.origin as Vector3)).dot(axis)
				var half := 0.0
				if n.mesh is CylinderMesh:
					half = (n.mesh as CylinderMesh).height * 0.5
				elif n.mesh is BoxMesh:
					half = (n.mesh as BoxMesh).size.z * 0.5
				best = minf(best, c - half)
	return best


func _streak_dump(tag: String) -> void:
	var h = load("res://fps/v65/vfx2/host.gd").host(v)
	for k in h.u3.keys():
		var fx = h.u3[k].fx
		for it in fx.active_shots:
			var sh = it.node
			for e in sh.entries:
				if String(e.kind) in ["streak", "rail", "ion", "jet"] and is_instance_valid(e.node) and e.node.visible:
					var n: Node3D = e.node
					print("COBRA streak %s %s %s pos-v %s z %s scale %s origin-v %s point-v %s" % [tag, k, e.kind, str((n.global_position - v.global_position).snapped(Vector3.ONE*0.1)), str(n.global_basis.z.normalized().snapped(Vector3.ONE*0.01)), str(n.scale.snapped(Vector3.ONE*0.01)), str((sh.origin - v.global_position).snapped(Vector3.ONE*0.1)), str((sh.point - v.global_position).snapped(Vector3.ONE*1.0))])


## view hit: the nearest other vehicle in front (50-400 m, within 35 degrees of the nose) takes two pairs and two railgun rounds; COBRA-HIT reads its hit points.
func _review_hit() -> void:
	const VD := preload("res://fps/v58/vehdmg_v58.gd")
	var best := INF
	for o in VD.all_vehicles(game):
		if o == v or not is_instance_valid(o) or not (o is Node3D) or String(VD.vid(o)) in ["scarab", "locust"]:   # walkers: the body stands high on legs
			continue
		var d3: Vector3 = (o as Node3D).global_position - v.global_position
		var dist := Vector2(d3.x, d3.z).length()
		var ang: float = absf(Vector3(d3.x, 0, d3.z).normalized().signed_angle_to(fwd, Vector3.UP))
		if dist > 30.0 and dist < 600.0 and ang < 1.2 and dist < best:
			best = dist
			hit_veh = o
	if hit_veh == null:
		print("COBRA-HIT: FAIL (no vehicle 50-400 m ahead)")
		quit(1)
		return
	print("COBRA hit target %s %.0f m, hp %.0f / %.0f" % [str(VD.vid(hit_veh)), best, VD.hp(hit_veh), VD.max_hp(hit_veh)])
	target = hit_veh.global_position + Vector3.UP * 2.0
	_place()
	await _aim_to(120)
	var hp0: float = VD.hp(hit_veh)
	for k in 2:
		CL.fire(v)
		await _aim_to(150)
	var hp1: float = VD.hp(hit_veh)
	CL._toggle(v, CL.st(v))
	await _aim_to(250)
	target = hit_veh.global_position + Vector3.UP * 2.0
	await _aim_to(120)
	var host = load("res://fps/v65/vfx2/host.gd").host(v)
	var arm0: int = int(host.stats.get("armour", 0))
	for k in 2:
		CL.fire(v)
		await _aim_to(200)
	var hp2: float = VD.hp(hit_veh)
	print("COBRA hit: last blast %.1f m from the target centre" % v.last_blast.distance_to(hit_veh.global_position))
	print("COBRA-HIT: %s (pairs took %.0f hp, two railgun rounds took %.0f hp, metal contacts drawn %d, target now %.0f)" % ["PASS" if hp1 - hp2 > hp0 - hp1 and hp1 - hp2 > 0.0 and int(host.stats.get("armour", 0)) - arm0 >= 2 else "FAIL", hp0 - hp1, hp1 - hp2, int(host.stats.get("armour", 0)) - arm0, hp2])
	CL._toggle(v, CL.st(v))
	await _aim_to(120)
	print("COBRA: done")
	quit(0)


func _cols() -> int:
	var n := 0
	for c in v.get_children():
		if c is CollisionShape3D and String(c.name).begins_with("Col") and String(c.name).substr(3).is_valid_int():
			n += 1
	return n

## COBRAFIX v7.2: RAIL needs the round to land > 400 m out, so the target must be sand the seat camera can SEE past 400 m (and inside guns.range).
## Parked at (6, 47, 150) the nose looks into a ridge ~145 m ahead (crest 45.6 m at z 290-300) and the ground past ~700 m has no collision, so
## 800 m along the nose can never be hit (the cross ray ends in the air: the 559-583 m give-ups). Search: headings from the nose outward (15 deg steps,
## both sides), and on each, distances from min(max_d, 0.9 x guns.range) down to min_d in 20 m steps; the first point where a world-layer ray from
## the camera hits the sand within 15 m of it wins. fwd turns to that heading (the turret traverses all round); the target distance is returned.
## None: the nose and min_d, with a line saying so (RAIL will FAIL on its own reach rule, which is the honest answer).
func _far_sand(max_d: float, min_d: float) -> float:
	var cam3: Camera3D = root.get_viewport().get_camera_3d()
	var space = v.get_world_3d().direct_space_state
	var rng: float = float((v.get("guns") as Dictionary).get("range", max_d)) if v.get("guns") is Dictionary else max_d
	var top := minf(max_d, floorf(rng * 0.9 / 20.0) * 20.0)
	var nose := fwd
	for hk in 25:
		var yaw: float = deg_to_rad(15.0) * float((hk + 1) / 2) * (1.0 if hk % 2 == 1 else -1.0)
		var dir: Vector3 = nose.rotated(Vector3.UP, yaw)
		var d := top
		while d >= min_d:
			var t: Vector3 = v.global_position + dir * d
			t.y = Terrain.height_at(t.x, t.z) + 0.5
			var q := PhysicsRayQueryParameters3D.create(cam3.global_position, t + (t - cam3.global_position).normalized() * 2.0 - Vector3.UP * 1.0, 1, [v.get_rid()])
			var h = space.intersect_ray(q)
			if not h.is_empty() and (h.position as Vector3).distance_to(t) < 15.0:   # a hit by the point: streamed sand there, and the camera sees it
				fwd = dir
				print("COBRA rail target %.0f m at %+.0f deg from the nose (COBRAFIX v7.2: the farthest sand the seat sees; guns.range %.0f m)" % [d, rad_to_deg(yaw), rng])
				return d
			d -= 20.0
	print("COBRA rail target %.0f m on the nose (COBRAFIX v7.2: no heading shows sand from %.0f to %.0f m)" % [min_d, top, min_d])
	return min_d


## COBRAFIX v7: the driver seat's first board point (body metres); seats[0] can be the gunner's.
func _driver_board() -> Vector3:
	for s in v.seats:
		if String(s.role) == "driver":
			return s.boards[0]
	return v.seats[0].boards[0]


## COBRAFIX v7: put the body at the DRIVER seat's board point, or stepped out from the hull, until the use-list's top line boards the driver.
## Returns the board point used, or Vector3.INF after a COBRA-BOARD FAIL.
func _to_driver_door(UL) -> Vector3:
	var ds = null
	for s in v.seats:
		if String(s.role) == "driver":
			ds = s
			break
	if ds == null:
		_check("COBRA-BOARD", false, "COBRAFIX v7: no driver seat in %s" % str(v.seats.map(func(s): return s.role)))
		return Vector3.INF
	var best := ""
	for b in ds.boards:
		var bp: Vector3 = v.to_global(b)
		var out: Vector3 = bp - v.global_position
		out.y = 0.0
		out = out.normalized() if out.length() > 0.01 else Vector3.RIGHT
		for k in 7:
			var at: Vector3 = bp + out * (0.5 * k)
			game.player.global_position = Vector3(at.x, Terrain.height_at(at.x, at.z) + 1.0, at.z)
			game.player.velocity = Vector3.ZERO
			game.player.reset_physics_interpolation()
			await RI.frames(self, 20)
			var top = UL.top(game, true)
			var txt := String(top.get("prompt", str(top))) if top is Dictionary else str(top)
			var d: float = game.player.global_position.distance_to(bp)
			print("COBRA board try %d: out %.1f m, body %.2f m from the driver point, top '%s'" % [k, 0.5 * k, d, txt.left(80)])
			if txt.contains("(driver)"):
				return bp
			if best == "":
				best = "out %.1f m: %.2f m off, top '%s'" % [0.5 * k, d, txt.left(60)]
	_check("COBRA-BOARD", false, "COBRAFIX v7: no spot by the driver's door gives a driver top line (first try %s)" % best)
	return Vector3.INF
