extends SceneTree
## V69 HEXGRID in the real desert game (V68 PLAY.bat switches + REACH_HEXGRID_V69=on), every player action through the real input path (RI).
## Prints "HEXGRID-RI-<ID> PASS|FAIL ...", then "HEXGRID-RI-ALL PASS|FAIL n/m". Stills with SHOT=<dir> (needs a window, not headless).
##   R1 MAPOPEN  M opens the 3D map at its open distance: hex_a == 0 (no hexes yet).                                   red: REACH_HEXGRID_CONTROL=always
##   R2 MAPZOOM  wheel-zoom in to under map_full_m: hex_a > 0; wheel back out past map_gone_m: hex_a == 0 again.      red: REACH_HEXGRID_CONTROL=nomap
##   R3 BUILD    the requisition key opens the menu: the ground hexes show within 0.5 s round the player, one surface; the key again closes it and
##               they hide within 0.5 s. Closed, the ground node draws nothing.                                       red: REACH_HEXGRID_CONTROL=nobuild
##   R4 OFFMAP   (run with REACH_HEXGRID_V69=off) no HexGroundV69 node, hex_a never set: R1-R3 all FAIL -> the OFF arm row expects FAIL.
## Fiction: a video game.
const RI := preload("res://tools/realinput/ri.gd")
const HG := preload("res://fps/v69/hexgrid/hexgrid.gd")
var game
var results := []


func _initialize():
	root.size = Vector2i(1600, 900)
	game = (load("res://fps/scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(game)
	_run.call_deferred()


func _check(id: String, ok: bool, note: String) -> void:
	results.append(ok)
	print("HEXGRID-RI-%s %s %s" % [id, "PASS" if ok else "FAIL", note])


func _wheel(up: bool, n: int) -> void:
	var c := Vector2(800, 450)
	for i in n:
		for pr in [true, false]:
			var e := InputEventMouseButton.new()
			e.button_index = MOUSE_BUTTON_WHEEL_UP if up else MOUSE_BUTTON_WHEEL_DOWN
			e.pressed = pr
			e.position = c
			e.global_position = c
			Input.parse_input_event(e)
		await RI.frames(self, 2)


func _shot(nm: String) -> void:
	var shot := OS.get_environment("SHOT")
	if shot != "":
		await RI.frames(self, 2)
		root.get_texture().get_image().save_png(shot + "/" + nm + ".png")


func _hex_a(t3) -> float:
	var v = t3.tmat.get_shader_parameter("hex_a") if t3 != null and t3.tmat != null else null
	return 0.0 if v == null else float(v)


func _run():
	var EscL = load("res://fps/v59/escmenu/loader.gd")
	var wm := 0
	while not EscL.menu_open() and wm < 3600:
		await RI.frames(self, 10)
		wm += 10
	var taps := 0
	while EscL.menu_open() and taps < 4:
		await RI.tap(self, KEY_ESCAPE, 4)
		await RI.frames(self, 30)
		taps += 1
	await RI.frames(self, 180)
	var TM = load("res://fps/v66/desert/tacmap.gd")
	var dgn = null
	for n in game.find_children("*", "", true, false):
		if n.name == "HexGroundV69":
			dgn = n
			break
	print("HEXGRID-RI start: switch %s control '%s' esc taps %d ground node %s survival %s" % [str(HG.on()), HG.control(), taps, str(dgn != null), str(load("res://fps/v67/survival/surv.gd").on())])
	# R1 / R2: the 3D map
	await RI.tap(self, KEY_M, 4)
	await RI.frames(self, 40)
	var t3 = TM.active.tm3d if TM.active != null else null
	var open_ok: bool = t3 != null and t3.is_open
	var a_open := _hex_a(t3)
	var d_open: float = float(t3.cam_c.d) if t3 != null else -1.0
	await _shot("hex_map_open")
	_check("R1", open_ok and d_open > float(HG.value("map_gone_m", 1800.0)) and a_open == 0.0, "map open %s at %.0f m, hex_a %.2f" % [str(open_ok), d_open, a_open])
	var d_in := -1.0
	var a_in := 0.0
	var a_out := -1.0
	var d_out := -1.0
	if open_ok:
		var k := 0
		while float(t3.cam_c.d) > 700.0 and k < 60:
			await _wheel(true, 1)
			await RI.frames(self, 6)
			k += 1
		await RI.frames(self, 60)
		d_in = float(t3.cam_c.d)
		a_in = _hex_a(t3)
		await _shot("hex_map_zoomed_in")
		k = 0
		while float(t3.cam_c.d) < 2400.0 and k < 60:
			await _wheel(false, 1)
			await RI.frames(self, 6)
			k += 1
		await RI.frames(self, 60)
		d_out = float(t3.cam_c.d)
		a_out = _hex_a(t3)
	_check("R2", d_in > 0.0 and d_in < float(HG.value("map_full_m", 1200.0)) and a_in > 0.0 and d_out > float(HG.value("map_gone_m", 1800.0)) and a_out == 0.0,
		"zoomed in to %.0f m hex_a %.2f, back out to %.0f m hex_a %.2f" % [d_in, a_in, d_out, a_out])
	await RI.tap(self, KEY_M, 4)   # M closes the map (as it opened it)
	await RI.frames(self, 40)
	if TM.is_open():
		await RI.tap(self, KEY_ESCAPE, 4)
		await RI.frames(self, 40)
	# R3: the requisition menu
	var req = game.get_node_or_null("ReqV58")
	var key: int = int(load("res://fps/v58/req/cfg.gd").key_code())
	var wr := 0
	while req != null and req.open_refusal() != "" and wr < 3600:   # the survival drop-in: wait until the player stands on foot and may open the menu
		await RI.frames(self, 10)
		wr += 10
	print("HEXGRID-RI req: node %s key_on %s action %s refusal '%s' mode %s map open %s paused %s waited %d frames" % [str(req != null), str(load("res://fps/v58/req/cfg.gd").key_on()), str(InputMap.has_action("requisition")),
		req.open_refusal() if req != null else "-", str(game.possession.mode) if game.possession != null else "-", str(TM.is_open()), str(game.paused), wr])
	var closed_hidden: bool = dgn != null and not dgn.mi.visible
	await RI.tap(self, key, 4)
	var t0 := Time.get_ticks_msec()
	while dgn != null and not dgn.mi.visible and Time.get_ticks_msec() - t0 < 2000:
		await process_frame
	var t_on := (Time.get_ticks_msec() - t0) / 1000.0
	var req_open: bool = req != null and req.is_open()
	await RI.frames(self, 20)
	var shown: bool = dgn != null and dgn.mi.visible and dgn.mi.mesh != null and dgn.mi.mesh.get_surface_count() == 1
	await _shot("hex_build_menu")
	await RI.tap(self, key, 4)
	if req != null and req.is_open():
		await RI.tap(self, KEY_ESCAPE, 4)
	t0 = Time.get_ticks_msec()
	while dgn != null and dgn.mi.visible and Time.get_ticks_msec() - t0 < 2000:
		await process_frame
	var t_off := (Time.get_ticks_msec() - t0) / 1000.0
	var hidden_again: bool = dgn != null and not dgn.mi.visible
	_check("R3", closed_hidden and req_open and shown and t_on < 0.5 and hidden_again and t_off < 0.5,
		"key %s: menu opened %s, hidden before %s, shown %s in %.2f s (hexes %d), hidden again %s in %.2f s" % [OS.get_keycode_string(key), str(req_open), str(closed_hidden), str(shown), t_on, int(HG.stats.ground_hexes), str(hidden_again), t_off])
	var npass := results.count(true)
	print("HEXGRID-RI-ALL %s %d/%d" % ["PASS" if npass == results.size() else "FAIL", npass, results.size()])
	quit(0)
