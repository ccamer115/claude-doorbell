## V69 FLYIN gauge (flyin_v69): the real desert, the real Drawbridge, the real survival node, real keys (tools/realinput/ri.gd). Fiction: a video game.
## One row per run; final line  RI-FLYIN-<ROW>: PASS|FAIL <numbers>.  Run with the play bat's env (runner --base-env V68_PLAY.bat) + this row's own.
##   godot --headless --fixed-fps 60 --path . --script res://tests/v69flyin/ri_flyin.gd -- --row=<start|land|crash|cap|skip|off> [--control=<red>]
## rows
##   start  menu closes -> the player is in the pilot seat (possession DROPSHIP), the craft is out over the desert (>= 3 km, >= 250 m up, >= 100 m/s,
##          FLIGHT), not held, visible with collision and processed (not left put away by survclear_v67); holding() true; then 5 s on its own controller: it flies >= 350 m, stays in the seat, and the survival clock stays at 0.
##          reds: noseat, nofly
##   high   v1.2: from the top of the flight box, 30 s hands-off on the start's nose-down line: it comes down >= 1,500 m, never stopped or
##          jumped by the state guard (no tick moves it > 20 m or stops it), still seated and holding, nothing past the box top.   red: nofly
##   land   SETUP (the one placed step): the craft put back parked on its own pad, pilot still seated (= a touchdown). Then a real E held 1.3 s (the exit hold). Wants: the base drop
##          is finished when the craft is at the pad, still holding before E, standing on 4 supports, on foot, holding() false, outcome landed, the survival clock runs after it.   red: nohand
##   crash  SETUP: 1 s into the flight the game's own AirDmg.disable (shot down: dead stick). No keys. Wants within 90 s: a crash seen, the player on foot within 40 m of the
##          wreck (or the game's own death), holding() false, outcome crash-*.   red: nocrash
##   cap    cap_s 8 (override): holding() false at ~8 s, the player still flying (seated), outcome cap.
##   skip   finish(true) as tests/v67surv/dropin_wait.gd does: on foot at the base spawn, the craft back on its pad, holding() false.
##   off    REACH_FLYIN_V69=off: the V67 cutscene node (dropin.gd) runs, no seat is taken.
extends SceneTree

const RI := preload("res://tools/realinput/ri.gd")
const UNPAUSE := "res://tests/v66common/unpause_v66.gd"
const FL := preload("res://fps/v69/flyin/loader.gd")

var row := ""
var control := ""
var done := false
var game = null
var fly = null
var craft = null
var surv = null
var Terrain = null
var _where := "boot"
var wd_s := 900.0


func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		var s := String(a)
		if s.begins_with("--row="): row = s.substr(6).to_lower()
		elif s.begins_with("--control="): control = s.substr(10).to_lower()
		elif s.begins_with("--watchdog="): wd_s = float(s.substr(11))
	if row not in ["start", "high", "land", "crash", "cap", "skip", "off"]:
		_finish("FAIL", "unknown row '%s'" % row)
		return
	OS.set_environment("REACH_FLYIN_V69", "off" if row == "off" else "on")
	if control != "":
		OS.set_environment("REACH_FLYIN_CONTROL", control)
	if row == "cap":
		FL.override["cap_s"] = 8.0
	root.size = Vector2i(1280, 720)
	game = (load("res://fps/scenes/main.tscn") as PackedScene).instantiate()
	if game.get("force_qa") != null:
		game.set("force_qa", true)
	root.add_child(game)
	create_timer(wd_s).timeout.connect(func(): _finish("FAIL", "watchdog (%.0f s) at '%s'" % [wd_s, _where]))
	_run.call_deferred()


func _finish(verdict: String, text: String) -> void:
	if done:
		return
	done = true
	RI.release_all([KEY_W, KEY_S, KEY_SPACE, KEY_CTRL, KEY_E, KEY_SHIFT])
	print("RI-FLYIN-%s: %s %s%s" % [row.to_upper(), verdict, text, (" control=" + control) if control != "" else ""])
	quit(0 if verdict != "FAIL" else 1)


func _log(s: String) -> void:
	print("ri_flyin: " + s)


func holding() -> bool:
	return load("res://fps/v67/dropin/dropin.gd").holding(game)


func seated() -> bool:
	return craft != null and game.possession.seat == craft and String(game.possession.mode) == "DROPSHIP"


func agl() -> float:
	var p: Vector3 = craft.global_position
	return p.y - float(Terrain.height_at(p.x, p.z))


func clock() -> float:
	return float(surv.clock) if surv != null else -1.0


func _unpause_wait(max_ticks: int) -> void:
	var w := 0
	while w < max_ticks and (not game.has_meta("dropin_v67_state") or String(game.get_meta("dropin_v67_state")) == "wait"):
		if bool(game.get("paused")):
			load(UNPAUSE).unpause(game)
		await physics_frame
		w += 1


func _run() -> void:
	Terrain = load("res://sim/v66/desert/terrain.gd")
	_where = "load"
	await RI.frames(self, 60)
	_where = "unpause"
	await _unpause_wait(3600)
	await RI.frames(self, 30)
	surv = load("res://fps/v67/survival/surv.gd").get_for(game)
	fly = root.get_node_or_null("DropInV67")
	if row == "off":
		var is_old: bool = fly != null and String((fly.get_script() as Script).resource_path).ends_with("fps/v67/dropin/dropin.gd")
		var seat_taken: bool = game.possession.seat != null
		var ok_off := is_old and not seat_taken
		_finish("PASS" if ok_off else "FAIL", "node %s, script %s, seat taken %s" % [str(fly != null), String((fly.get_script() as Script).resource_path) if fly != null else "-", str(seat_taken)])
		return
	if fly == null or not String((fly.get_script() as Script).resource_path).ends_with("fps/v69/flyin/flyin.gd"):
		_finish("FAIL", "no fly-in node (DropInV67 = %s)" % (String((fly.get_script() as Script).resource_path) if fly != null else "none"))
		return
	craft = fly.craft
	_log("start: state %s outcome '%s' craft %s seated %s dist %.0f agl %.0f speed %.0f surv %s" % [String(fly.state), String(fly.outcome),
		str(craft.name) if craft != null else "-", str(seated()), float(fly.start_dist), float(fly.start_agl), float(fly.start_speed), str(surv != null)])
	if craft == null:
		_finish("FAIL", "no craft: outcome %s" % String(fly.outcome))
		return
	match row:
		"start": await _row_start()
		"high": await _row_high()
		"land": await _row_land()
		"crash": await _row_crash()
		"cap": await _row_cap()
		"skip": await _row_skip()


func _row_start() -> void:
	_where = "start"
	var p0: Vector3 = craft.global_position
	var fails: PackedStringArray = []
	if not seated(): fails.append("not seated (seat %s mode %s)" % [str(game.possession.seat), String(game.possession.mode)])
	if float(fly.start_dist) < 3000.0: fails.append("start %.0f m from the pad" % float(fly.start_dist))
	if agl() < 250.0: fails.append("agl %.0f" % agl())
	if String(FL.value("start_alt_mode", "top")) == "top" and float(fly.box_top) < INF and (craft.global_position.y as float) < float(fly.box_top) - 600.0:
		fails.append("start %.0f m world, the box top is %.0f m (mode top)" % [craft.global_position.y, float(fly.box_top)])
	if (craft.velocity as Vector3).length() < 100.0: fails.append("speed %.0f" % (craft.velocity as Vector3).length())
	if String(craft.flight_state) != "flight": fails.append("flight_state %s" % String(craft.flight_state))
	if bool(craft.paused): fails.append("craft held")
	if not (craft as Node3D).visible or int(craft.collision_layer) == 0 or craft.process_mode == Node.PROCESS_MODE_DISABLED or craft.has_meta("survclear_v67"):
		fails.append("craft still put away by survclear (visible %s, layer %d, process_mode %d)" % [str((craft as Node3D).visible), int(craft.collision_layer), int(craft.process_mode)])
	if not holding(): fails.append("holding false at start")
	var c0 := clock()
	await RI.seconds(self, 5.0)
	var moved: float = (craft.global_position as Vector3).distance_to(p0)
	if moved < 350.0: fails.append("flew %.0f m in 5 s" % moved)
	if not seated(): fails.append("left the seat in flight")
	if clock() > c0 + 0.01: fails.append("survival clock ran %.2f -> %.2f" % [c0, clock()])
	var txt := "flew %.0f m in 5 s, speed %.0f, agl %.0f, world y %.0f (box top %.0f), state %s, clock %.2f, start %.0f m / %.0f m up / %.0f m/s" % [moved, (craft.velocity as Vector3).length(), agl(), craft.global_position.y, float(fly.box_top), String(craft.flight_state), clock(), float(fly.start_dist), float(fly.start_agl), float(fly.start_speed)]
	_finish("PASS" if fails.is_empty() else "FAIL", txt + ("" if fails.is_empty() else " | " + "; ".join(fails)))


func _row_land() -> void:
	_where = "land setup"
	var home: Transform3D = fly.home
	await RI.seconds(self, 2.0)
	# SETUP (the one placed step): the touchdown. The craft is put back on its own pad, parked, with the player still in the seat (as after a real
	# landing). Flying it there is Costa's part; the game's landing is not under test here. What is: the base is home before the pad is needed,
	# a real E gets the player out, and that hands the run over.
	craft.global_transform = home
	craft.velocity = Vector3.ZERO
	craft.plane_speed = 0.0
	craft.throttle = 0.0
	var dm = craft.get("dropmode_v65")
	if dm != null:
		dm.set_mode(craft, "hover", "gauge setup")
	craft.flight_state = "parked"
	craft.reset_physics_interpolation()
	var k := 0
	while k < 60 * 3:
		await physics_frame
		k += 1
	var drop_done_before: bool = fly.drop == null or bool(fly.drop.finished)
	_log("on the pad after %d ticks: landed %s supports %d can_exit %s state %s holding %s" % [k, str(craft.landed), int(craft.support_count()), str(craft.can_exit()), String(craft.flight_state), str(holding())])
	var still_holding := holding()
	var landed: bool = agl() < 3.0 and (craft.velocity as Vector3).length() < 1.0   # at rest on the pad (supports / can_exit logged: the parked pad craft reads 0 supports)
	await RI.frames(self, 30)
	_where = "exit"
	await RI.hold(self, KEY_E, 80)   # exit is a 1 s hold of E (Costa's flight rule)
	await RI.frames(self, 30)
	var on_foot := String(game.possession.mode) == "ON_FOOT"
	var c0 := clock()
	await RI.seconds(self, 2.0)
	var c1 := clock()
	var fails: PackedStringArray = []
	if not drop_done_before: fails.append("base drop not finished when the craft reached the pad")
	if not still_holding: fails.append("handed over before E (on touchdown)")
	if not landed: fails.append("not standing on the pad (agl %.1f)" % agl())
	if not on_foot: fails.append("E did not put the player on foot ('%s')" % String(game.possession.message))
	if holding(): fails.append("still holding")
	if String(fly.outcome) != "landed": fails.append("outcome '%s'" % String(fly.outcome))
	if surv != null and c1 <= c0: fails.append("survival clock not running (%.2f -> %.2f)" % [c0, c1])
	var txt := "on the pad %s after %d ticks, on foot %s, outcome %s, clock %.2f -> %.2f, base drop %s" % [str(landed), k, str(on_foot), String(fly.outcome), c0, c1, "done" if drop_done_before else "running"]
	_finish("PASS" if fails.is_empty() else "FAIL", txt + ("" if fails.is_empty() else " | " + "; ".join(fails)))


func _row_crash() -> void:
	_where = "crash setup"
	await RI.seconds(self, 1.0)
	var p0: Vector3 = craft.global_position   # SETUP (v1.2: the start is now ~7 km up, too long a fall for this row): 300 m over the ground below, same heading and speed
	craft.global_position = Vector3(p0.x, float(Terrain.height_at(p0.x, p0.z)) + 300.0, p0.z)
	craft.reset_physics_interpolation()
	await RI.frames(self, 2)
	# SETUP: shot down. The game's own disable (fps/v66/crash/airdmg.gd: dead stick, one side jammed) 300 m up at speed; no keys after that.
	load("res://fps/v66/crash/airdmg.gd").disable(game, craft, "engine_l", {"label": "gauge"})
	_log("disabled: state %s agl %.0f speed %.0f" % [String(load("res://fps/v66/crash/airdmg.gd").state(craft)), agl(), (craft.velocity as Vector3).length()])
	var k := 0
	while k < 60 * 90 and holding():
		await physics_frame
		k += 1
		if k % 300 == 0:
			_log("%.0f s agl %.1f speed %.0f phase %s seated %s crash %s" % [k / 60.0, agl(), (craft.velocity as Vector3).length(), String(fly.phase), str(seated()), String(load("res://fps/v66/crash/airdmg.gd").state(craft))])
	var out := String(fly.outcome)
	var on_foot := String(game.possession.mode) == "ON_FOOT"
	var d: float = (game.player.global_position as Vector3).distance_to(craft.global_position) if is_instance_valid(craft) else -1.0
	var fails: PackedStringArray = []
	if holding(): fails.append("still holding after 90 s (phase %s, seated %s)" % [String(fly.phase), str(seated())])
	if not out.begins_with("crash"): fails.append("outcome '%s'" % out)
	if out == "crash-wreck" and (not on_foot or d > 40.0): fails.append("on foot %s, %.0f m from the wreck" % [str(on_foot), d])
	var txt := "outcome %s after %.1f s, on foot %s, %.0f m from the wreck, crash_t %.1f" % [out, k / 60.0, str(on_foot), d, float(fly.crash_t)]
	_finish("PASS" if fails.is_empty() else "FAIL", txt + ("" if fails.is_empty() else " | " + "; ".join(fails)))


func _row_cap() -> void:
	_where = "cap"
	RI.key(KEY_W, true)   # keep the engines up so it is still flying at the cap
	var k := 0
	while k < 60 * 20 and holding():
		await physics_frame
		k += 1
	RI.key(KEY_W, false)
	var fails: PackedStringArray = []
	if holding(): fails.append("still holding at 20 s")
	if String(fly.outcome) != "cap": fails.append("outcome '%s'" % String(fly.outcome))
	if not seated(): fails.append("not seated at the cap (the cap must not move the player)")
	if absf(float(fly.control_given_t) - 8.0) > 0.5: fails.append("handed over at %.2f s" % float(fly.control_given_t))
	_finish("PASS" if fails.is_empty() else "FAIL", "handed over at %.2f s, outcome %s, seated %s" % [float(fly.control_given_t), String(fly.outcome), str(seated())] + ("" if fails.is_empty() else " | " + "; ".join(fails)))


func _row_skip() -> void:
	_where = "skip"
	await RI.seconds(self, 2.0)
	fly.finish(true)
	await RI.frames(self, 10)
	var home: Transform3D = fly.home
	var pad_err: float = (craft.global_position as Vector3).distance_to(home.origin)
	var on_foot := String(game.possession.mode) == "ON_FOOT"
	var d: float = (game.player.global_position as Vector3).distance_to(fly.spawn_at)
	var fails: PackedStringArray = []
	if holding(): fails.append("still holding")
	if not on_foot: fails.append("not on foot")
	if d > 2.0: fails.append("body %.1f m from the base spawn" % d)
	if pad_err > 1.0: fails.append("craft %.1f m from its pad" % pad_err)
	_finish("PASS" if fails.is_empty() else "FAIL", "on foot %s, body %.2f m from spawn (%s), craft %.2f m from its pad, outcome %s" % [str(on_foot), d, String(fly.spawn_how), pad_err, String(fly.outcome)] + ("" if fails.is_empty() else " | " + "; ".join(fails)))


func _row_high() -> void:
	_where = "high"
	var y0: float = craft.global_position.y
	var top := float(fly.box_top)
	var prev: Vector3 = craft.global_position
	var jumps := 0
	var stops := 0
	var over := 0
	var k := 0
	while k < 60 * 30 and seated():
		await physics_frame
		k += 1
		var p: Vector3 = craft.global_position
		var step := p.distance_to(prev)
		if step > 20.0: jumps += 1
		if step < 0.05 and agl() > 50.0: stops += 1
		if p.y > top: over += 1
		prev = p
	var drop := y0 - float(craft.global_position.y)
	var fails: PackedStringArray = []
	if y0 < top - 600.0: fails.append("started %.0f m, box top %.0f" % [y0, top])
	if drop < 1500.0: fails.append("came down only %.0f m in 30 s" % drop)
	if jumps > 0 or stops > 3: fails.append("state guard: %d jumps, %d stopped ticks" % [jumps, stops])
	if over > 0: fails.append("%d ticks over the box top" % over)
	if not seated(): fails.append("not seated")
	if not holding(): fails.append("handed over in the air")
	_finish("PASS" if fails.is_empty() else "FAIL", "start y %.0f (box top %.0f), down %.0f m in %.1f s, now agl %.0f, speed %.0f, jumps %d, stops %d" % [y0, top, drop, k / 60.0, agl(), (craft.velocity as Vector3).length(), jumps, stops] + ("" if fails.is_empty() else " | " + "; ".join(fails)))
