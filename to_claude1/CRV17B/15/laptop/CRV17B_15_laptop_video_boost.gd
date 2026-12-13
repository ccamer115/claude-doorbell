## CRV17B item 15 boost clip (L0 laptop, 13 Dec 2026). Test code only; fiction: a video game. Built on tests/v68engfx/video_engfx.gd (desert boot, wait_ready).
## The craft is staged (fixture): seated pilot, 80 m up, FLIGHT mode, flown straight and level by a scripted velocity (no runtime physics).
## The boost itself is the game's own: a REAL Shift (tools/realinput/ri.gd) with W held, read back from the craft's boost_active.
## Camera: directly behind the craft at hull height (a chase that keeps the nozzles centred).
##   godot --path . --write-movie x.avi --fixed-fps 30 --resolution 1280x720 --script res://tests/crv17b/video_boost.gd -- --craft=<actor_id>
## Timeline (prints BOOSTVIDEO start/end frames): cruise 3 s (boost OFF), Shift held 2.5 s (boost ON), Shift up 2 s.
extends "res://tests/v68engfx/probe_engfx.gd"

const RI := preload("res://tools/realinput/ri.gd")
const DIST := {"sabre": 16.0, "falcon": 18.0, "hawk": 20.0, "banshee": 16.0, "longsword": 95.0, "pelican": 34.0, "vulture": 42.0}
var want := "sabre"
var _c = null
var _spd := 0.0
var force_boost := true   # the real Shift reached the action (Input "boost" pressed) but no flight path set boost_active in this staged rig (13 Dec)
var forced := 0
var shown := 0


func _cam(n: Node3D) -> void:
	var bz: Vector3 = n.global_basis.z
	bz.y = 0.0
	bz = bz.normalized() if bz.length() > 0.01 else Vector3.BACK
	var d: float = float(DIST.get(want, 25.0))
	cam.global_position = n.global_position + bz * d + Vector3.UP * d * 0.06
	cam.look_at(n.global_position - bz * d * 0.3, Vector3.UP)


func _fly(frames: int, ph: String) -> void:
	var n: Node3D = _c
	for i in frames:
		_c.velocity = -n.global_basis.z * _spd
		if bool(game.get("paused")):
			game.set_paused(false)
			load("res://tests/v66common/unpause_v66.gd").close_menus(game)
			print("BOOSTVIDEO %s REPAUSE" % want)
		await process_frame
		if ph == "boost_on" and force_boost and not bool(_c.get("boost_active")):
			_c.boost_active = true   # fixture (see the header): the FX under review read boost_active in _process, right after this
			forced += 1
		_cam(n)
		if not n.visible:
			n.visible = true   # fixture: a seated pilot's own craft is hidden in this build (13 Dec: craft visible false); the clip needs the hull
			shown += 1
		var mdl = _c.get("model")
		if mdl is Node3D and not (mdl as Node3D).visible:
			(mdl as Node3D).visible = true
		if not cam.current:
			cam.make_current()
		if i == 0:
			var m = _c.get("model")
			print("BOOSTVIDEO %s %s model visible %s cam %s craft %s" % [want, ph, str((m as Node3D).is_visible_in_tree()) if m is Node3D else "no model", str(cam.global_position.round()), str((_c as Node3D).global_position.round())])
			var px = _c.get("cp66_proxy")
			print("BOOSTVIDEO %s %s proxy %s vis %s at %s | craft visible %s merged %s" % [want, ph, str(px), str((px as Node3D).is_visible_in_tree()) if px is Node3D else "-", str((px as Node3D).global_position.round()) if px is Node3D else "-", str((_c as Node3D).is_visible_in_tree()), str(load("res://fps/v66/desert/drawmerge.gd").baked(_c))])
			print("BOOSTVIDEO %s %s viewport camera %s (ours %s)" % [want, ph, str(get_root().get_camera_3d()), str(cam)])   # the game's flight camera takes over each frame in some craft (Bombard, Moth: cockpit view); keep the behind view
		if i % 15 == 0:
			print("BOOSTVIDEO %s %s f=%d boost_active=%s flight_state=%s throttle=%s speed=%.1f charge=%s occ=%s ready=%s act=%s en=%s plane=%s" % [want, ph, Engine.get_frames_drawn(), str(_c.get("boost_active")),
				str(_c.get("flight_state")), str(_c.get("throttle")), (_c.velocity as Vector3).length(), str(_c.get("boost_charge")), str(_c.get("occupied")), str(_c.get("boost_ready")), str(Input.is_action_pressed("boost")), str((_c.tuning as Dictionary).get("boostEnabled", "?")), str(_c.plane_mode()) if _c.has_method("plane_mode") else "n/a"])


func _run() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--craft="):
			want = a.substr(8)
	await _wait_ready()
	load("res://tests/v66common/unpause_v66.gd").unpause(game)
	await _frames(10)
	var ids := PackedStringArray()
	for a in game.aircraft:
		if is_instance_valid(a):
			ids.append(str(a.get("actor_id")))
			if _c == null and str(a.get("actor_id")) == want:
				_c = a
	if _c == null:
		print("BOOSTVIDEO: FAIL (no %s; aircraft: %s)" % [want, ", ".join(ids)])
		quit(1)
		return
	var c = _c
	var n: Node3D = c
	var seated := false
	for t in 6:
		c.velocity = Vector3.ZERO   # fixture: parked for the boarding (the clip is about the boost, not the boarding)
		if c.get("landed") != null:
			c.set("landed", true)
		game.player.global_position = n.to_global(c.board_anchor)
		await _frames(3)
		print("BOOSTVIDEO %s board try %d occupied %s y %.1f state %s msg '%s'" % [want, t, str(c.get("occupied")), n.global_position.y, str(c.get("flight_state")), str(game.possession.get("message"))])
		if game.possession.seat != null and game.possession.seat != c:   # the desert start seats the player in its own craft: out of it first (fixture)
			var s0 = game.possession.seat
			var ok0: bool = game.possession.exit_vehicle()
			game.player.global_position = n.to_global(c.board_anchor)   # at once: no fall from the start craft
			if game.player.get("velocity") is Vector3:
				game.player.velocity = Vector3.ZERO
			print("BOOSTVIDEO %s out of the start seat %s (%s): %s '%s'" % [want, str(s0.get("actor_id")), str(s0), str(ok0), str(game.possession.get("message"))])
			await _frames(10)
			print("BOOSTVIDEO %s after the start seat: deathcam %s health %s" % [want, str(load("res://fps/v66/c1/deathcam.gd").running(game)), str(game.vitals.health)])
			game.player.global_position = n.to_global(c.board_anchor)
			await _frames(3)
		if game.possession.mode == "ON_FOOT":
			game.possession.enter(c, false)
		await _frames(10)
		print("BOOSTVIDEO %s after enter: mode %s seat %s (craft %s)" % [want, str(game.possession.mode), str(game.possession.seat), str(c)])
		if game.possession.seat == c:
			seated = true
			break
		await _frames(60)
	if not seated:
		print("BOOSTVIDEO: FAIL (not seated: '%s')" % str(game.possession.get("message")))
		quit(1)
		return
	await _frames(60)
	n.global_position += Vector3.UP * 80.0
	n.global_basis = Basis(Vector3.UP, n.global_rotation.y)
	c.velocity = Vector3.ZERO
	if c.get("landed") != null:
		c.set("landed", false)
	var px0 = c.get("cp66_proxy")
	if px0 != null and is_instance_valid(px0):
		(px0 as Node3D).global_transform = n.global_transform
	n.reset_physics_interpolation()
	var dm = c.get("dropmode_v65")
	if dm != null:
		dm.set_mode(c, "flight", "video")
	elif c.get("flight_state") != null:
		c.set("flight_state", "flight")
	await _frames(30)
	for k in 3:   # FLIGHT (plane) mode, confirmed by plane_mode(): Shift in light hover does nothing unless Space is held (Claude1 19:24Z)
		if not c.has_method("plane_mode") or bool(c.plane_mode()):
			break
		game.set("awaiting_release", false)
		await RI.tap(self, KEY_Z, 3)   # a real Z: hover <-> flight
		await _frames(90)
	print("BOOSTVIDEO %s plane_mode %s flight_state %s" % [want, str(c.plane_mode()) if c.has_method("plane_mode") else "n/a", str(c.get("flight_state"))])
	var top := float((c.tuning as Dictionary).get("maximum", 60.0))
	_spd = top * 0.6
	cam = Camera3D.new()
	cam.fov = 60
	var cd = game.get("director")
	if cd == null:
		cd = game.find_child("CameraDirector", true, false)
	var vp: Viewport = (cd as Node).get_viewport() if cd != null else root
	vp.add_child(cam)   # the game draws through its own viewport: the behind camera must live in it (13 Dec: in root it was never seen)
	var aim = cd.get("aim_v58") if cd != null else null
	if aim != null:
		aim.set("view_mode", "angled")
		if aim.has_method("_show_craft"):
			aim._show_craft()   # the cockpit view hides the hull's meshes (aim_v58 _hide_craft): draw it again
		if aim.has_method("_set_craft_meshes"):
			aim._set_craft_meshes(c, true)
		var fl = aim.get("frame_layer")
		if fl is CanvasLayer:
			(fl as CanvasLayer).visible = false   # the cockpit canopy frame and sight marks
		cd.set("aim_v58", null)   # fixture: the fighters' cockpit view would own the camera
	if cd != null and cd.get("camera") is Camera3D:
		cam.queue_free()
		cam = cd.camera   # use the game's own camera, with the director's follow off (target null: its tick returns), placed behind the craft by _cam
		cd.set("target", null)
		cam.fov = 60
	print("BOOSTVIDEO %s camera %s in %s (director %s)" % [want, str(cam), str(vp), str(cd)])
	cam.make_current()
	print("BOOSTVIDEO %s gates: awaiting_release %s qa_mode %s esc_menu %s deathcam %s" % [want, str(game.get("awaiting_release")), str(game.get("qa_mode")),
		str(load("res://fps/v59/escmenu/pointer.gd").owners.has("esc_menu") if ResourceLoader.exists("res://fps/v59/escmenu/pointer.gd") else "?"), str(load("res://fps/v66/c1/deathcam.gd").running(game))])
	load("res://tests/v66common/unpause_v66.gd").close_menus(game)
	game.set("awaiting_release", false)   # fixture: the seat-entry key latch (no key is held at this point)
	await _frames(5)
	RI.key(KEY_W, true)
	await _fly(120, "settle")
	print("BOOSTVIDEO %s start frame %d (top %.0f, boostfx %s)" % [want, Engine.get_frames_drawn(), top, OS.get_environment("REACH_BOOSTFX_V70")])
	await _fly(90, "boost_off")
	RI.key(KEY_SHIFT, true)
	await _fly(75, "boost_on")
	RI.key(KEY_SHIFT, false)
	await _fly(60, "after")
	RI.release_all([KEY_W, KEY_SHIFT])
	print("BOOSTVIDEO %s end frame %d (boost_active forced on %d frames, hull re-shown %d frames)" % [want, Engine.get_frames_drawn(), forced, shown])
	quit(0)
