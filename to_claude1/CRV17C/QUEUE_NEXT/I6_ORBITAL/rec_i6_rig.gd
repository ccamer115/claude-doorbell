extends SceneTree
## I6 review clip rig (not shipped; from ORBITAL rec_clip_rig.gd + an over-the-shoulder lock shot): orbitalopen_v70 ON, no Uplink bought, key 3 -> held designator, lance locked by a real 3.4 s hold,
## then a camera behind the shooter for the impact. Frames at --fixed-fps 30 = normal speed. Fiction: a video game.
const RI := preload("res://tools/realinput/ri.gd")
const Pts := preload("res://fps/points/points.gd")
const Strike := preload("res://fps/v69/strike/strike.gd")
const OO := preload("res://fps/v70/orbitalopen/orbitalopen.gd")
var game: Node = null
var out := "/tmp/i6rec"
var fi := 0
var lab: Label = null

func _initialize() -> void:
	root.size = Vector2i(1280, 720)
	game = (load("res://fps/scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(game)
	_run.call_deferred()

func _f(n: int) -> void:
	for i in n:
		await process_frame

func _grab(n: int) -> void:
	for i in n:
		await RenderingServer.frame_post_draw
		var img := root.get_texture().get_image()
		img.save_jpg("%s/f%05d.jpg" % [out, fi], 0.9)
		fi += 1
		if fi % 10 == 0:
			print("REC frame %d ms %d" % [fi, Time.get_ticks_msec()])

func _cap(t: String) -> void:
	lab.text = t

func _run() -> void:
	DirAccess.make_dir_recursive_absolute(out)
	var LS = load("res://client/v60/loadscreen/loadscreen.gd") if ResourceLoader.exists("res://client/v60/loadscreen/loadscreen.gd") else null
	await _f(20)
	var w := 0
	while LS != null and LS.active() and w < 2000:
		await process_frame
		w += 1
	print("REC stage loadscreen done after %d frames, ms %d" % [w, Time.get_ticks_msec()])
	load("res://tests/v66common/unpause_v66.gd").unpause(game)
	if ResourceLoader.exists("res://tests/v67surv/dropin_wait.gd"):
		await load("res://tests/v67surv/dropin_wait.gd").clear(self, game)
	print("REC stage dropin cleared, ms %d" % Time.get_ticks_msec())
	await _f(60)
	var cl := CanvasLayer.new()
	cl.layer = 90
	root.add_child(cl)
	lab = Label.new()
	lab.position = Vector2(24, 20)
	lab.add_theme_font_size_override("font_size", 22)
	lab.add_theme_color_override("font_color", Color(1, 1, 0.85))
	lab.add_theme_color_override("font_outline_color", Color.BLACK)
	lab.add_theme_constant_override("outline_size", 6)
	cl.add_child(lab)
	var n := game.get_node_or_null("StrikeV69")
	var seat := Pts.seat_now()
	Pts.ledger.seat(seat)["points"] = 10000
	print("REC orbitalopen %s node %s uplink %s" % [OO.on(), str(n), n.uplink_up()])
	var t0 := "orbitalopen_v70 ON  |  no Orbital Uplink bought"
	_cap(t0 + "\nkey 3: designator out")
	await _grab(20)
	n.kind_i = Strike.order().find("lance")
	await RI.tap(self, KEY_3)
	var pl0: Node3D = game.player
	var f0 := -pl0.global_basis.z
	f0.y = 0.0
	f0 = f0.normalized()
	var tgt := pl0.global_position + f0 * 260.0
	tgt.y = float(load("res://sim/v66/desert/terrain.gd").floor_at(tgt.x, tgt.z))
	var eye: Node3D = game.player.eye
	eye.rotation.x = -atan2(eye.global_position.y - tgt.y, 260.0)
	n.aim_override = tgt
	await _grab(45)
	_cap(t0 + "\nORBITAL LANCE selected, hold fire 3 s to lock")
	RI.button(MOUSE_BUTTON_LEFT, true)
	await _grab(55)
	var prev_cam := root.get_viewport().get_camera_3d()
	var cam0 := Camera3D.new()   # behind the shooter, over his shoulder, while he holds the lock: the designator, its lens and the laser
	cam0.fov = 55.0
	root.add_child(cam0)
	var e0: Node3D = game.player.eye
	var back := e0.global_basis.z
	back.y = 0.0
	back = back.normalized()
	cam0.global_position = e0.global_position + back * 1.1 + Vector3.UP * 0.25 + e0.global_basis.x * 0.35
	cam0.look_at(tgt, Vector3.UP)
	cam0.make_current()
	_cap(t0 + "\nview from behind the shooter: designator lasing the target")
	await _grab(50)
	cam0.clear_current()
	if prev_cam != null:
		prev_cam.make_current()
	_cap(t0 + "\nORBITAL LANCE selected, hold fire 3 s to lock")
	await _grab(10)
	RI.button(MOUSE_BUTTON_LEFT, false)
	var at: Vector3 = n.pending[0].at if not n.pending.is_empty() else n.aim_point
	print("REC fired %d pending %d at %s msg %s points %d" % [n.stats.fired, n.pending.size(), str(at), n.last_msg, Pts.ledger.points(seat)])
	_cap(t0 + "\nlance accepted: 2,000 cr taken, impact in 12 s")
	await _grab(25)
	if not n.pending.is_empty():   # film cut: the 12 s countdown is skipped (test rig only)
		n.pending[0].t_land = float(n.clock) + 3.5
	var land: float = float(n.pending[0].t_land) if not n.pending.is_empty() else n.clock
	while float(n.clock) < land - 3.0:
		await process_frame
	var pl: Node3D = game.player
	var fwd := (at - pl.global_position)
	fwd.y = 0.0
	fwd = fwd.normalized()
	var cam := Camera3D.new()
	cam.fov = 60.0
	root.add_child(cam)
	cam.global_position = pl.global_position - fwd * 7.0 + Vector3.UP * 3.0
	cam.look_at(at + Vector3.UP * 20.0, Vector3.UP)
	cam.make_current()
	_cap(t0 + "\nview from behind the shooter")
	await _grab(60)
	_cap(t0 + "\nimpact")
	await _grab(150)
	print("REC impacts %d frames %d" % [n.stats.impacts, fi])
	quit(0)
