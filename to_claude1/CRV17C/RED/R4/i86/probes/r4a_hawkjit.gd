## R4 i86 (r4a, cloud only, not shipped): ONEW probe adapted: craft boarded with retries (settling refusals), lifted 60 m, flown in HOVER and FLIGHT;
## extra MODELJIT = 2nd difference of the drawn model origin in the camera frame (p95 cm), PHYSJIT = same for the raw physics origin. Derived from: PT1412 #86 / #77 ONEW probe (Claude1 01:44Z: "exactly ONE writer of each drawn vehicle transform per frame; add a check asserting this for every
## vehicle"). Claude2 vehicle lane, 1 Dec 2026. Test code only. Fiction: a video game.
## For every vehicle kind (V58 ground vehicles as driver, aircraft as pilot), seated and moving at ~12 m/s (ground: pushed; air: W held), for 150
## drawn frames, a node that runs LAST each frame (process priority max) compares:
##   MODEL  the drawn model's global transform against manualinterp's pose x the local it put under it (heliclean.model_local): any other writer after
##          manualinterp shows as a difference. Bar: <= 1 cm and <= 0.2 deg every frame.
##   RIDER  (#77) the player's body against pose x seat anchor (bar <= 1 cm), and its jitter against the camera: the second difference of the body's
##          position in the camera's frame, p95 <= 2 cm (Claude1's red: > 2 cm frame to frame at speed).
## Run WINDOWED with --max-fps 144 (frames must outnumber the 60 Hz ticks; no --fixed-fps):
##   godot --max-fps 144 --path . --script res://tests/v66onew/probe_onewriter.gd [-- --only=chopper,hawk,pelican]
## Arms: base (expect FAIL on hawk/falcon MODEL), REACH_TILTINTERP_V66=on (+ REACH_TILTCAP_V66=on) = the fix (every row PASS).
## Red control: REACH_ONEW_CONTROL=second plants a second writer (5 cm shift of the model, after manualinterp): every MODEL row must FAIL (RED OK).
extends SceneTree

const Terrain := preload("res://sim/v66/desert/terrain.gd")
const SITE := Vector2(2600.0, 2200.0)
const HC := preload("res://fps/v66/heliclean/heliclean.gd")

var game
var only: Array = []
var ctl := ""
var fails := 0
var lines: Array = []
var watch := false
var push_v = null
var m_err := 0.0
var m_ang := 0.0
var r_err := 0.0
var r_pos: Array = []
var mdl_pos: Array = []
var phy_pos: Array = []
var want_mode := "hover"
var frames := 0
var mi_frames := 0
var phase := "boot"
var started := 0
var judged := 0
var _logf: FileAccess = null
var _t0 := 0


class Second extends Node:   ## red control only: a planted second writer, after manualinterp
	var probe = null
	func _ready() -> void:
		process_priority = 1000
	func _process(_dt: float) -> void:
		var MI = load("res://fps/v66/drawmerge/manualinterp.gd")
		if probe != null and probe.watch and MI.inst != null and bool(MI.inst.active):
			var m: Node3D = MI._model_of(MI.inst.seat)
			if m != null:
				m.global_position += Vector3(0.05, 0.0, 0.0)


class Late extends Node:   ## r4a: samples after every other _process of the frame (headless has no frame_pre_draw)
	var probe = null
	func _ready() -> void:
		process_priority = 2147483000
	func _process(_dt: float) -> void:
		if probe != null and probe.watch:
			probe._late()


func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--only="):
			only = Array(a.substr(7).split(","))
	ctl = OS.get_environment("REACH_ONEW_CONTROL").strip_edges().to_lower()
	_t0 = Time.get_ticks_msec()
	var lp := OS.get_environment("REACH_ONEW_LOG")
	if lp == "":
		lp = "res://tests/v66onew/onew_last_%s.log" % (ctl if ctl != "" else ("fix" if HC.flag("tiltinterp_v66") else "base"))
	_logf = FileAccess.open(lp, FileAccess.WRITE)
	print("ONEW file log: %s (%s)" % [ProjectSettings.globalize_path(lp), "open" if _logf != null else "COULD NOT OPEN"])
	var menu = JSON.parse_string(FileAccess.get_file_as_string("res://data/ui/tests_menu_v59.json"))
	var env := _row_env(menu, "v66_desert_play_medium")
	for k in env:
		if OS.get_environment(k) == "":
			OS.set_environment(k, str(env[k]))
	OS.set_environment("REACH_DESERT_ARM", "nowaves")
	say("ONEW setup: manualinterp %s, tiltinterp %s, tiltcap %s, vehsweep_tilt %s, control '%s'" % [OS.get_environment("REACH_MANUALINTERP_V66"), HC.flag("tiltinterp_v66"), HC.flag("tiltcap_v66"), OS.get_environment("REACH_VEHSWEEP_TILT_V66"), ctl])
	game = (load("res://fps/scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(game)
	var late := Late.new()
	late.probe = self
	root.add_child(late)
	if ctl == "second":
		var sec := Second.new()
		sec.probe = self
		root.add_child(sec)
	var hb := Timer.new()   # heartbeat every 15 s (process-always, real time)
	hb.wait_time = 15.0
	hb.process_mode = Node.PROCESS_MODE_ALWAYS
	hb.ignore_time_scale = true
	hb.timeout.connect(_beat)
	root.add_child(hb)
	hb.start()
	create_timer(600.0, true, false, true).timeout.connect(func():
		_beat()
		say("ONEWPROBE: FAIL (watchdog 600 s, phase %s)" % phase)
		quit(3))
	physics_frame.connect(_hold)
	say("ONEW main scene added")
	_run.call_deferred()


func say(t: String) -> void:   ## pkg_4: laptop W0/W1/WR were killed at 900 s with an empty log (stdout lost on kill): every line also goes to a flushed file
	print(t)
	if _logf != null:
		_logf.store_line(t)
		_logf.flush()


func _beat() -> void:
	say("ONEW beat %ds: phase %s, process frames %d, fps %.0f, watch %s, sampled %d" % [(Time.get_ticks_msec() - _t0) / 1000, phase, Engine.get_process_frames(), Engine.get_frames_per_second(), str(watch), frames])


func _row_env(o, id: String) -> Dictionary:
	if o is Dictionary:
		if String(o.get("id", "")) == id:
			return o.get("env", {})
		for v in o.values():
			var r := _row_env(v, id)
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


func _hold() -> void:
	if game != null and game.get("vitals") != null and game.vitals.health > 0.0:
		game.vitals.health = maxf(game.vitals.health, 100.0)
	if push_v != null and is_instance_valid(push_v):
		if push_v.get("coast_v58") != null:
			push_v.coast_v58 = true
		var fwd: Vector3 = -(push_v as Node3D).global_basis.z
		fwd.y = 0.0
		var lv: Vector3 = push_v.linear_velocity
		var want: Vector3 = fwd.normalized() * 12.0
		push_v.linear_velocity = Vector3(want.x, lv.y, want.z)


var _last_f := -1
func _late() -> void:
	if not watch or Engine.get_process_frames() == _last_f:
		return
	_last_f = Engine.get_process_frames()
	frames += 1
	var MI = load("res://fps/v66/drawmerge/manualinterp.gd")
	var inst = MI.inst
	if inst == null or not is_instance_valid(inst) or not bool(inst.active):
		return
	mi_frames += 1
	var seat: Node3D = inst.seat
	var m: Node3D = MI._model_of(seat)
	if m == null:
		return
	var want: Transform3D = (inst.pose as Transform3D) * HC.model_local(seat, inst.model_local)
	m_err = maxf(m_err, m.global_position.distance_to(want.origin))
	m_ang = maxf(m_ang, rad_to_deg(m.global_basis.get_rotation_quaternion().angle_to(want.basis.get_rotation_quaternion())))
	var pl: Node3D = game.player
	if seat.get("seat_anchor") is Node3D:
		var rw: Transform3D = (inst.pose as Transform3D) * (seat.seat_anchor as Node3D).transform
		r_err = maxf(r_err, pl.global_position.distance_to(rw.origin))
	var cam: Camera3D = get_root().get_camera_3d()
	if cam != null:
		r_pos.append(cam.global_transform.affine_inverse() * pl.global_position)
		mdl_pos.append(cam.global_transform.affine_inverse() * m.global_position)
		if OS.get_environment("R4_DUMP") != "" and mdl_pos.size() <= int(OS.get_environment("R4_DUMP")):
			print("R4D mc %s rot %s f %d pf %d frac %.2f seat %s model %s pose %s cam %s" % [str((mdl_pos.back() as Vector3).snapped(Vector3.ONE * 0.001)), str(cam.global_rotation_degrees.snapped(Vector3.ONE * 0.01)), Engine.get_process_frames(), Engine.get_physics_frames(), Engine.get_physics_interpolation_fraction(), str((seat as Node3D).global_position.snapped(Vector3.ONE * 0.001)), str(m.global_position.snapped(Vector3.ONE * 0.001)), str((inst.pose as Transform3D).origin.snapped(Vector3.ONE * 0.001)), str(cam.global_position.snapped(Vector3.ONE * 0.001))])
		phy_pos.append(cam.global_transform.affine_inverse() * (seat as Node3D).global_position)


func _id(v) -> String:
	var id := String(v.get("actor_id")) if v.get("actor_id") != null else ""
	if id == "" and v.has_method("_tid"):
		id = String(v.call("_tid"))
	return id


func _run() -> void:
	phase = "load wait"
	await _frames(240)
	say("ONEW loaded: %d vehicles, %d aircraft" % [(game.veh58 as Array).size(), (game.get("aircraft") as Array).size() if game.get("aircraft") is Array else 0])
	load("res://tests/v66common/unpause_v66.gd").unpause(game)
	paused = false
	await _frames(10)
	var seen := {}
	var k := 0
	for v in game.veh58:
		if not is_instance_valid(v) or bool(v.get("occupied")):
			continue
		var id := _id(v)
		if id == "" or seen.has(id) or (not only.is_empty() and not only.has(id)):
			continue
		seen[id] = true
		await _row(v, id, k, false)
		k += 1
	for c in (game.get("aircraft") if game.get("aircraft") is Array else []):
		if not is_instance_valid(c):
			continue
		var id2 := _id(c)
		if id2 == "" or seen.has(id2) or (not only.is_empty() and not only.has(id2)):
			continue
		seen[id2] = true
		for md in (OS.get_environment("R4_MODES") if OS.get_environment("R4_MODES") != "" else "hover,flight").split(","):
			want_mode = md
			await _row(c, id2, k, true)
		k += 1
	if game.possession.seat != null:
		game.possession.release()
	say("ONEW table (vehicle | frames with manualinterp | MODEL max cm / deg | RIDER max cm | RIDER jitter p95 cm | verdict):")
	for ln in lines:
		say("  ONEW " + ln)
	var skipped := 0
	for ln in lines:
		if String(ln).ends_with("SKIP"):
			skipped += 1
	if lines.size() < started:   # a row whose coroutine died (script error) wrote no line: that is a FAIL, not a silent pass
		say("  ONEW %d row(s) started but never finished (script error mid-row): FAIL" % (started - lines.size()))
		fails += started - lines.size()
	if judged == 0:
		say("  ONEW no row was judged (all skipped or aborted): FAIL")
		fails += 1
	say("ONEW rows: started %d, judged %d, skipped %d" % [started, judged, skipped])
	var red := ctl == "second"
	say("ONEWPROBE: %s (%d)%s" % ["PASS" if fails == 0 else "FAIL", fails, (" RED OK" if fails > 0 else " RED MISSED") if red else ""])
	quit(0 if fails == 0 else 1)


func _row(v, id: String, k: int, air: bool) -> void:
	phase = "%s seat" % id
	say("ONEW row %s (%s)" % [id, "air" if air else "ground"])
	started += 1
	if game.possession.seat != null:
		game.possession.release()
		await _frames(20)
	var door := Vector3.ZERO
	if not air:
		var g := Vector3(SITE.x + 50.0 * k, Terrain.height_at(SITE.x + 50.0 * k, SITE.y) + 1.2, SITE.y)
		v.global_transform = Transform3D(Basis.IDENTITY, g)
		v.linear_velocity = Vector3.ZERO
		(v as Node3D).reset_physics_interpolation()
		await _frames(60)
		var st: Dictionary = {}
		for s in v.seats:
			if st.is_empty() and String(s.get("role", "")) == "driver":
				st = s
		if st.is_empty() and not (v.seats as Array).is_empty():
			st = v.seats[0]
		door = (st.boards as Array)[0] if st.get("boards") is Array and not (st.boards as Array).is_empty() else Vector3.ZERO
		v.candidate = String(st.get("id", ""))
		v.board_anchor = door
		v.seat_anchor.position = st.get("seat", Vector3.ZERO)
	else:
		var rq = load("res://fps/v58/req/req.gd").of(game)
		if rq != null:
			var rqr: Dictionary = rq.request("local", id)
			say("ONEW req %s: %s" % [id, str(rqr)])
			if rqr.get("vehicle") != null:
				v = rqr.get("vehicle")
				await _frames(60)
		door = v.board_anchor
	game.player.global_position = (v as Node3D).to_global(door) + Vector3.UP * 0.5
	await _frames(3)
	var seated: bool = game.possession.enter(v, false) and game.possession.seat == v
	for tries in 120:
		if seated:
			break
		await _frames(30)
		game.player.global_position = (v as Node3D).to_global(door) + Vector3.UP * 0.5
		await _frames(2)
		seated = game.possession.enter(v, false) and game.possession.seat == v
	if seated and air:
		(v as Node3D).global_position += Vector3.UP * 60.0
		v.velocity = Vector3.ZERO
		if want_mode == "flight":
			v.velocity = -(v as Node3D).global_basis.z * float(OS.get_environment("R4_FV") if OS.get_environment("R4_FV") != "" else "50")
		if v.get("dropmode_v65") != null:
			v.dropmode_v65.set_mode(v, want_mode, "probe")
		(v as Node3D).reset_physics_interpolation()
		say("ONEW %s process_mode %d survclear %s" % [id, int((v as Node).process_mode), str((v as Node).has_meta("survclear_v67"))])
		say("ONEW %s seated, lifted, mode %s plane %s" % [id, want_mode, str(v.plane_mode())])
	if not seated:
		lines.append("%s | - | - | - | - | not seated (%s): SKIP" % [id, String(game.possession.get("message"))])
		return
	await _frames(30)
	if air:
		Input.action_press("forward")
	else:
		push_v = v
	await _frames(60)
	m_err = 0.0
	m_ang = 0.0
	r_err = 0.0
	r_pos.clear()
	mdl_pos.clear()
	phy_pos.clear()
	frames = 0
	mi_frames = 0
	watch = true
	phase = "%s sampling" % id
	for i in 300:   # pkg_4: sample from this coroutine after each frame's _process, before its draw (no signal hookup, no extra node)
		await process_frame   # r4a: sampling is done by the Late node (process priority max, after manualinterp and the camera)
	watch = false
	if air:
		Input.action_release("forward")
	push_v = null
	if v.get("coast_v58") != null:
		v.coast_v58 = false
	var jit: Array = []
	for i in range(2, r_pos.size()):
		jit.append(((r_pos[i] as Vector3) - 2.0 * (r_pos[i - 1] as Vector3) + (r_pos[i - 2] as Vector3)).length() * 100.0)
	jit.sort()
	var j95: float = jit[int(jit.size() * 0.95)] if not jit.is_empty() else -1.0
	var mj: Array = []
	var pj: Array = []
	for i in range(2, mdl_pos.size()):
		mj.append(((mdl_pos[i] as Vector3) - 2.0 * (mdl_pos[i - 1] as Vector3) + (mdl_pos[i - 2] as Vector3)).length() * 100.0)
		pj.append(((phy_pos[i] as Vector3) - 2.0 * (phy_pos[i - 1] as Vector3) + (phy_pos[i - 2] as Vector3)).length() * 100.0)
	mj.sort()
	pj.sort()
	var spd: float = (v.velocity as Vector3).length() if v.get("velocity") is Vector3 else -1.0
	say("ONEW %s %s JIT: speed %.1f m/s, plane %s, drawn-model-in-camera 2nd diff p95 %.2f cm max %.2f cm | raw-physics-in-camera p95 %.2f cm max %.2f cm | n %d" % [id, want_mode, spd, str(v.plane_mode()), mj[int(mj.size() * 0.95)] if mj.size() else -1.0, mj.back() if mj.size() else -1.0, pj[int(pj.size() * 0.95)] if pj.size() else -1.0, pj.back() if pj.size() else -1.0, mj.size()])
	var ok := mi_frames > 0 and m_err <= 0.01 and m_ang <= 0.2 and r_err <= 0.01 and j95 >= 0.0 and j95 <= 2.0
	if mi_frames == 0:
		ok = false
	judged += 1
	if not ok:
		fails += 1
	lines.append("%s | %d of %d | %.1f cm / %.2f deg | %.1f | %.2f | %s" % [id, mi_frames, frames, m_err * 100.0, m_ang, r_err * 100.0, j95, ("PASS" if ok else "FAIL") + (" (manualinterp never drew this seat)" if mi_frames == 0 else "")])
