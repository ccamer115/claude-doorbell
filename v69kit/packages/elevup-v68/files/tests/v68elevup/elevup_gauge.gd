## V68 ELEVUP gauge (elevup_v68). Fiction: a video game. Real desert row (v66_desert_play_medium), real tank, the game's own input handler.
## ELEVUP_ACTOR = scorpion (Bull, default) | rhino | grizzly | cobra | elephant. ELEVUP_MODE on (default) | off. REACH_ELEVUP_CONTROL = nocam | nogun | nolift (reds).
## Rows (add = the row's degrees from data/v68/elevup.json; old = the row's own pitch_max):
##   EU-GUN   the live gun's top = old + add (off: old)
##   EU-AI    unmanned, aim point 60 deg up (the path an AI crew's aim takes: vehicle_v58._slew_turret): the barrel settles at old + add (off: old)
##   EU-CAM   boarded, mouse pushed up through demo.apply_input: the view's look-up stops at 17.2 + add deg (off: 17.2)
##   EU-SLEW  with the view at its top for 4 s the barrel comes up to >= 17.2 deg + 0.8 x add (V68's real top was the view's 17.2)
##   EU-FIRE  a shell fired there leaves at least that high above level
##   EU-VIEW  third person at the top: the camera stays >= 1.5 m above the ground and its arm keeps >= 3 m (red: REACH_ELEVUP_CONTROL=nolift)
##   EU-SIGHT V (first-person / barrel view): the look-up cap there = the third-person one (0.3 rad + add), and back to third person after
extends SceneTree
const Terrain := preload("res://sim/v66/desert/terrain.gd")
const EU := preload("res://fps/v68/elevup/elevup.gd")
var demo
var fails := 0
var mode := "on"
var actor := "scorpion"

func _initialize() -> void:
	mode = OS.get_environment("ELEVUP_MODE") if OS.get_environment("ELEVUP_MODE") != "" else "on"
	actor = OS.get_environment("ELEVUP_ACTOR") if OS.get_environment("ELEVUP_ACTOR") != "" else "scorpion"
	OS.set_environment("REACH_ELEVUP_V68", "off" if mode == "off" else "on")
	if OS.get_environment("REACH_SURVIVAL_V67") == "":
		OS.set_environment("REACH_SURVIVAL_V67", "off")
	var doc = JSON.parse_string(FileAccess.get_file_as_string("res://data/ui/tests_menu_v59.json"))
	for r in load("res://tests/v67net/net_row.gd")._rows(doc):
		if String(r.get("id", "")) == "v66_desert_play_medium":
			for k in (r.get("env", {}) as Dictionary):
				if OS.get_environment(String(k)) == "":
					OS.set_environment(String(k), String(r.env[k]))
	root.size = Vector2i(1280, 720)
	demo = (load("res://fps/scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(demo)
	create_timer(float(OS.get_environment("EU_WATCHDOG_S")) if OS.get_environment("EU_WATCHDOG_S") != "" else 400.0).timeout.connect(func(): _end("watchdog"))
	_run.call_deferred()

func _gate(name: String, ok: bool, detail: String) -> void:
	print("%s %s  %s" % [name, "PASS" if ok else "FAIL", detail])
	if not ok:
		fails += 1

func _end(why: String) -> void:
	print("EU ended by %s, actor %s mode %s control '%s'" % [why, actor, mode, OS.get_environment("REACH_ELEVUP_CONTROL")])
	print("ELEVUP %s (%d failed)" % ["PASS" if fails == 0 and why == "done" else "FAIL", fails])
	quit(0 if fails == 0 and why == "done" else 1)

func _loaded() -> bool:
	var dl = root.find_child("DesLoadV66", true, false)
	if dl == null:
		return bool(demo.get("desert_v66"))
	var sc = dl.get("screen")
	return sc == null or not is_instance_valid(sc) or bool(sc.get("lifted"))

func _unpause() -> void:
	load("res://tests/v66common/unpause_v66.gd").unpause(demo)
	demo.set_paused(false)

func _frames(n: int) -> void:
	for i in n:
		await physics_frame

func _mouse_up(px: float, n: int) -> void:
	for i in n:
		var m := InputEventMouseMotion.new()
		m.relative = Vector2(0.0, -px)
		m.screen_relative = m.relative
		demo.apply_input(m)
		await physics_frame

func _board(v) -> String:
	v.set_paused(false)
	var pick = null
	for want in ["gunner", "driver", "operator"]:
		for s in v.seats:
			if pick == null and (String(s.id) == want or String(s.get("role", "")) == want):
				pick = s
	demo.player.global_position = v.to_global((pick.boards[0] if not (pick.boards as Array).is_empty() else pick.seat))
	await _frames(3)
	v.refresh_candidate()
	v.candidate = String(pick.id)
	demo.possession.enter(v, false)
	await _frames(30)
	if demo.paused or paused:
		_unpause()
	await _frames(10)
	return String(pick.id)

func _elev(dir: Vector3) -> float:
	return rad_to_deg(atan2(dir.y, Vector2(dir.x, dir.z).length()))

func _run() -> void:
	var t0 := Time.get_ticks_msec()
	while not _loaded() and Time.get_ticks_msec() - t0 < 200000:
		await process_frame
	_unpause()
	print("EU " + await load("res://tests/v67surv/dropin_wait.gd").clear(self, demo))   # the V67 drop-in cutscene owns the camera until it ends (play env)
	await _frames(60)
	Terrain.load_map()
	var v = null
	for c in demo.veh58:
		if String(c.row.get("id", "")) == actor:
			v = c
	if v == null:
		var ids := []
		for c in demo.veh58:
			ids.append(String(c.row.get("id", "")))
		print("EU no %s row; rows: %s" % [actor, str(ids)])
		_end("no_vehicle")
		return
	var row_top: float = float(((v.row.get("weapons", [{}]) as Array)[0] as Dictionary).get("pitch_max", 0.5)) if v.row.has("weapons") else float(v.row.get("guns", {}).get("pitch_max", 0.5))
	var add: float = deg_to_rad(float((EU.data().values.rows as Dictionary).get(actor, 0.0)))
	var want_top: float = row_top + (add if mode != "off" and EU.control != "nogun" else 0.0)
	var cam_add: float = add if mode != "off" and EU.control != "nocam" else 0.0
	print("EU %s %s row top %.1f deg add %.1f deg, turret %s barrel %s, switch %s control '%s'" % [actor, v.name, rad_to_deg(row_top), rad_to_deg(add), str(v.turret_node), str(v.barrel_node), str(EU.on()), EU.control])
	# ---- EU-GUN ----
	var top: float = float(v.guns.get("pitch_max", 0.0))
	_gate("EU-GUN", absf(top - row_top - add) < 0.002, "gun top %.1f deg (row %.1f, want +%.1f)" % [rad_to_deg(top), rad_to_deg(row_top), rad_to_deg(add)])
	# ---- EU-AI: the unmanned rig's slew with an aim 60 deg up (the crew's aim takes this same function) ----
	var tp: Vector3 = v.turret_node.global_position
	var fwd: Vector3 = (v.turret_node.global_basis.z * Vector3(1, 0, 1)).normalized()
	v.aim_point = tp + fwd * 20.0 + Vector3.UP * 34.6
	for i in 600:
		v._slew_turret(1.0 / 60.0)
	var ai_p: float = float(v.turret_pitch)
	v.aim_point = Vector3.ZERO
	_gate("EU-AI", absf(ai_p - row_top - add) < 0.01, "AI aim path: barrel settles at %.1f deg (row top %.1f, want %.1f)" % [rad_to_deg(ai_p), rad_to_deg(row_top), rad_to_deg(row_top + add)])
	for i in 600:
		v._slew_turret(1.0 / 60.0)   # aim ZERO: holds; put the barrel back down for the player rows
	v.turret_pitch = 0.0
	v.barrel_node.rotation.x = 0.0
	# ---- board ----
	var seat := await _board(v)
	var d = demo.director
	print("EU boarded seat %s mode %s role %s occupied %s cockpit %s" % [seat, str(demo.possession.mode), str(v.get("role")), str(v.get("occupied")), str(demo.director.get("aim_v58").cockpit_active() if demo.director.get("aim_v58") != null else "-")])
	await _frames(60)
	# ---- EU-CAM ----
	await _mouse_up(40.0, 90)
	var cam_p: float = float(d.pitch)
	_gate("EU-CAM", absf(cam_p - (0.3 + add)) < 0.01, "view look-up top %.1f deg (V68 17.2, want %.1f)" % [rad_to_deg(cam_p), rad_to_deg(0.3 + add)])
	# ---- EU-SLEW / EU-VIEW ----
	await _frames(240)
	var tpch: float = float(v.turret_pitch)
	var hull_up: float = rad_to_deg(v.global_basis.z.y)
	var slew_want: float = 0.3 + add * 0.8
	_gate("EU-SLEW", tpch >= slew_want, "barrel %.1f deg above the hull at the view's top (want >= %.1f = 17.2 + 0.8 x add; aim point %.0f m away, %.1f deg up from the barrel)" % [rad_to_deg(tpch), rad_to_deg(slew_want), v.aim_point.distance_to(v.barrel_node.global_position), _elev(v.aim_point - v.barrel_node.global_position)])
	var cam: Camera3D = d.camera
	print("EU dbg: d.pitch %.3f d.rot %s cam.rot %s arm.rot %s cam.current %s vp cam == d.camera %s" % [float(d.pitch), str((d as Node3D).rotation), str(cam.rotation), str(d.arm.rotation), str(cam.current), str(root.get_viewport().get_camera_3d() == cam)])
	var vc = root.get_viewport().get_camera_3d()
	print("EU dbg: current camera %s script %s rot %s parent %s" % [str(vc.get_path()) if vc else "-", str(vc.get_script().resource_path) if vc and vc.get_script() else "-", str(vc.global_rotation) if vc else "-", str(vc.get_parent().get_script().resource_path) if vc and vc.get_parent().get_script() else "-"])
	var gy: float = Terrain.height_at(cam.global_position.x, cam.global_position.z)
	var armlen: float = float(d.arm.get_hit_length())
	var a = d.get("aim_v58")
	var fp0: bool = a != null and a.has_method("cockpit_active") and bool(a.cockpit_active())
	if fp0:
		print("EU-VIEW INFO  this seat starts in its first-person sight (arm %.1f m, view %.1f deg up): judged in EU-SIGHT" % [armlen, _elev(-cam.global_basis.z)])
	else:
		_gate("EU-VIEW", cam.global_position.y - gy >= 1.5 and armlen >= 3.0, "third person at the top: camera %.2f m above the ground, arm %.1f of %.1f m, view %.1f deg up" % [cam.global_position.y - gy, armlen, float(d.arm.spring_length), _elev(-cam.global_basis.z)])
	# ---- EU-FIRE ----
	var n0: int = (v.shells as Array).size()
	var f0: int = int(v.shells_fired)
	demo.qa_mode = true
	demo.test_command = {"fire": true}
	await _frames(20)
	demo.test_command = {}
	demo.qa_mode = false
	var fired: int = int(v.shells_fired) - f0
	var se := -99.0
	if fired > 0 and not (v.shells as Array).is_empty():
		se = _elev((v.shells as Array)[-1].v0)
	elif fired > 0 and not (v.muzzle_nodes as Array).is_empty():
		se = _elev((v.muzzle_nodes[0] as Node3D).global_basis.z)
	_gate("EU-FIRE", fired > 0 and se >= rad_to_deg(0.3 + add * 0.8) + hull_up, "%d shot(s); shell leaves %.1f deg above level (want >= %.1f)" % [fired, se, rad_to_deg(0.3 + add * 0.8) + hull_up])
	# ---- EU-SIGHT (V view; a seat that starts in its sight is judged there and toggled out and back) ----
	if a != null and a.has_method("toggle_view"):
		if not fp0:
			a.toggle_view()
		await _frames(10)
		await _mouse_up(40.0, 60)
		await _frames(30)
		var sp: float = float(d.pitch)
		var vu: float = _elev(-cam.global_basis.z)
		a.toggle_view()
		await _frames(20)
		var back: bool = not bool(a.cockpit_active())
		if fp0:
			a.toggle_view()
			await _frames(10)
		_gate("EU-SIGHT", vu >= rad_to_deg(0.3 + cam_add) - 1.0 and back, "V view: look-up %.1f deg (pitch %.2f rad), view %.1f deg up (want >= %.1f); third person after V %s" % [rad_to_deg(sp), sp, vu, rad_to_deg(0.3 + cam_add) - 1.0, str(back)])
	else:
		print("EU-SIGHT SKIP no aim_v58")
	_end("done")
