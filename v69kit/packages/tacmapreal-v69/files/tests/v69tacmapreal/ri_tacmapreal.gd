extends SceneTree
## V69 TACMAPREAL in the real desert game (V68 PLAY.bat switches + REACH_RIDGEFIX_V68=on + REACH_TACMAPREAL_V69=on), map opened with the real M key.
## Prints "TACMAPREAL-RI-<ID> PASS|FAIL ...", then "TACMAPREAL-RI-ALL PASS|FAIL n/m". R3/R4 read rendered pixels: run windowed (xvfb), not headless.
##   R1 BIND     the map's terrain shader holds the SAME height + splat texture objects the world terrain draws with (nothing loaded or baked). red: nobind
##   R2 HARVEST  the world's pieces are copied onto the map (waits up to 300 s: Xvfb draws ~1 frame/s; the PC row reads frames and ms), never over budget+3 ms in a frame; Anvil, the Rim bridges, the
##               cities and the crash site are among them; nothing copied from under a moving body (vehicles, soldiers).             red: noharvest
##   R3 ROADS    top-down on each ridge-fix road and the strip: >= 60 % of road points read as road colour, <= 25 % of points 70 m to the side (hairpins) red: noroads
##   R4 BUILT    (rows run REACH_BASEDROP_V67=off so Anvil stands from the start) top-down on Firebase Anvil: the copied buildings change >= 400 px of the map (copies shown vs hidden, same frame).                         red: noharvest
##   R5 FOLLOW   a copied piece hidden in the world is hidden on the next map open, and back when shown (base drop, destroyed buildings).
##   OFF arm     REACH_TACMAPREAL_V69=off: R1-R4 all FAIL (the row expects FAIL).
## SHOT=<dir>: before/after stills (the same camera with the switch's shader block and copies turned off, then on). Fiction: a video game.
const RI := preload("res://tools/realinput/ri.gd")
const TMR := preload("res://fps/v69/tacmapreal/tacmapreal.gd")
const Terrain := preload("res://sim/v66/desert/terrain.gd")
var game
var results := []


func _initialize():
	root.size = Vector2i(1600, 900)
	game = (load("res://fps/scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(game)
	_run.call_deferred()


func _check(id: String, ok: bool, note: String) -> void:
	results.append(ok)
	print("TACMAPREAL-RI-%s %s %s" % [id, "PASS" if ok else "FAIL", note])


func _look(t3, x: float, z: float, d: float, pitch := 89.5) -> void:
	for c in [t3.cam_c, t3.cam_t]:
		c.x = x
		c.z = z
		c.d = d
		c.pitch = pitch
		c.yaw = 0.0
	await RI.frames(self, 12)


func _img(t3) -> Image:
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	return t3.sv.get_texture().get_image()


func _set_real(t3, v: bool) -> void:   # stills only: the switch's look on/off under the same camera
	var node = t3.get_node_or_null("TacMapRealV69")
	t3.tmat.set_shader_parameter("real_on", v and bool(TMR.stats.bound))
	if node != null and node.root3d != null:
		node.root3d.visible = v


func _shot(t3, nm: String) -> void:
	var shot := OS.get_environment("SHOT")
	if shot == "":
		return
	_set_real(t3, false)
	await RI.frames(self, 3)
	(await _img(t3)).save_png(shot + "/" + nm + "_before.png")
	_set_real(t3, true)
	await RI.frames(self, 3)
	(await _img(t3)).save_png(shot + "/" + nm + "_after.png")


func _near(c: Color, k: Color, tol: float) -> bool:
	return absf(c.r - k.r) + absf(c.g - k.g) + absf(c.b - k.b) < tol


func _road_score(t3, im: Image, pts: Array, off_m: float, rc: Color) -> Vector2:
	var on_n := 0
	var off_n := 0
	var tot := 0
	var sz := im.get_size()
	for i in range(1, pts.size() - 1, 3):
		var a: Array = pts[i - 1]
		var b: Array = pts[i + 1]
		var dx := float(b[0]) - float(a[0])
		var dz := float(b[1]) - float(a[1])
		var L := maxf(0.001, sqrt(dx * dx + dz * dz))
		var nx := -dz / L
		var nz := dx / L
		var p: Array = pts[i]
		var s_on: Vector2 = t3.cam.unproject_position(Vector3(float(p[0]), t3._ground_h(float(p[0]), float(p[1])) * t3.vex, float(p[1])))
		var ox := float(p[0]) + nx * off_m
		var oz := float(p[1]) + nz * off_m
		var s_off: Vector2 = t3.cam.unproject_position(Vector3(ox, t3._ground_h(ox, oz) * t3.vex, oz))
		if s_on.x < 2 or s_on.y < 2 or s_on.x > sz.x - 3 or s_on.y > sz.y - 3 or s_off.x < 2 or s_off.y < 2 or s_off.x > sz.x - 3 or s_off.y > sz.y - 3:
			continue
		tot += 1
		if _near(im.get_pixelv(Vector2i(s_on)), rc, 0.35):
			on_n += 1
		if _near(im.get_pixelv(Vector2i(s_off)), rc, 0.35):
			off_n += 1
	return Vector2(float(on_n) / maxf(1.0, tot), float(off_n) / maxf(1.0, tot)) if tot >= 8 else Vector2(0.0, 1.0)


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
	var forced_close := false
	if EscL.menu_open():   # Xvfb: the Esc taps can land while the menu is still animating; close it the menu's own way (noted in the start line)
		var m = root.get_node_or_null("EscMenuLayer/EscMenu")
		if m != null and m.has_method("close"):
			m.close()
			forced_close = true
		await RI.frames(self, 30)
	var TM = load("res://fps/v66/desert/tacmap.gd")
	var t0 := Time.get_ticks_msec()
	while not bool(TMR.stats.harvest_done) and Time.get_ticks_msec() - t0 < 300000:
		await RI.frames(self, 10)
	var harvest_s := (Time.get_ticks_msec() - t0) / 1000.0
	print("TACMAPREAL-RI start: switch %s control '%s' ridgefix %s esc taps %d forced close %s menu open %s harvest wait %.1f s stats %s" % [str(TMR.on()), TMR.control(), OS.get_environment("REACH_RIDGEFIX_V68"), taps, str(forced_close), str(EscL.menu_open()), harvest_s, JSON.stringify(TMR.stats)])
	await RI.tap(self, KEY_M, 4)
	await RI.frames(self, 40)
	var t3 = TM.active.tm3d if TM.active != null else null
	if t3 != null and not t3.is_open:   # M missed (Xvfb focus): open it the map's own way, and say so
		print("TACMAPREAL-RI note: M did not open the map; opening with open_map(true)")
		TM.active.open_map(true)
		await RI.frames(self, 40)
	var open_ok: bool = t3 != null and t3.is_open
	# R1: same texture objects as the world terrain
	var tv = TMR._terrain_view(t3.game) if t3 != null else null
	var wm_mat: ShaderMaterial = tv.get("mat") if tv != null else null
	var same_h: bool = wm_mat != null and t3.tmat.get_shader_parameter("real_hmap") != null and t3.tmat.get_shader_parameter("real_hmap") == wm_mat.get_shader_parameter("hmap")
	var same_s: bool = wm_mat != null and t3.tmat.get_shader_parameter("real_splat0") != null and t3.tmat.get_shader_parameter("real_splat0") == wm_mat.get_shader_parameter("splat0")
	var ron = t3.tmat.get_shader_parameter("real_on") if t3 != null else null
	_check("R1", open_ok and same_h and same_s and ron == true, "map open %s, same height texture %s, same splat %s, real_on %s, bind %d us" % [str(open_ok), str(same_h), str(same_s), str(ron), int(TMR.stats.bind_us)])
	# R2: harvest
	var g: Dictionary = TMR.stats.groups
	var want := ["Cities", "AnvilLayoutV66", "RimBridge_Gash_bridge_1", "PelicanCrashSiteV66"]
	var missing := []
	for w in want:
		if int(g.get(w, 0)) == 0:
			missing.append(w)
	var moving := 0
	var node = t3.get_node_or_null("TacMapRealV69") if t3 != null else null
	if node != null:
		for p in node.pairs:
			var a = (p[0] as Node).get_parent()
			while a != null:
				if a is PhysicsBody3D and not (a is StaticBody3D):
					moving += 1
					break
				a = a.get_parent()
	_check("R2", bool(TMR.stats.harvest_done) and int(TMR.stats.copies) > 0 and missing.is_empty() and moving == 0 and int(TMR.stats.harvest_max_us) < int(TMR.value("harvest_budget_us", 1500)) + 3000,
		"done %s in %.1f s over %d frames (max %d us/frame, total %d us), copies %d (built %d, rocks %d, multimesh %d), missing %s, from moving bodies %d" % [str(TMR.stats.harvest_done), harvest_s, int(TMR.stats.harvest_frames),
		int(TMR.stats.harvest_max_us), int(TMR.stats.harvest_us), int(TMR.stats.copies), int(TMR.stats.built), int(TMR.stats.rocks), int(TMR.stats.mm_copies), str(missing), moving])
	# R3: roads + strip, top-down
	var rf: Dictionary = (((Terrain.meta.get("features", {}) as Dictionary).get("rim", {}) as Dictionary).get("ridgefix_v68", {}))
	var rc := TMR.colour("A" if String(t3.style) == "A" else "C", "road") if t3 != null else Color.BLACK
	var notes := []
	var r3 := open_ok and not rf.is_empty()
	var k := 0
	var runs := []
	for r in rf.get("roads", []):
		runs.append([String(r.get("id", "road")), r.get("road_path", [])])
	if rf.has("runway"):
		var rw: Dictionary = rf.runway
		var pts := []
		for i in 31:
			var f := i / 30.0
			pts.append([lerpf(float(rw.a[0]), float(rw.b[0]), f), lerpf(float(rw.a[1]), float(rw.b[1]), f)])
		runs.append(["strip", pts])
	for run in runs:
		var pts: Array = run[1]
		if pts.size() < 6:
			r3 = false
			continue
		var mid: Array = pts[pts.size() / 2]
		var lo := Vector2(1e9, 1e9)
		var hi := Vector2(-1e9, -1e9)
		for p in pts:
			lo = Vector2(minf(lo.x, float(p[0])), minf(lo.y, float(p[1])))
			hi = Vector2(maxf(hi.x, float(p[0])), maxf(hi.y, float(p[1])))
		var span := maxf(hi.x - lo.x, hi.y - lo.y)
		await _look(t3, (lo.x + hi.x) * 0.5, (lo.y + hi.y) * 0.5, clampf(span * 2.2, 500.0, 2600.0))
		var im: Image = await _img(t3)
		var sc := _road_score(t3, im, pts, 70.0, rc)
		var ok := sc.x >= 0.6 and sc.y <= 0.25
		r3 = r3 and ok
		notes.append("%s %.0f%%/%.0f%%" % [run[0], sc.x * 100.0, sc.y * 100.0])
		await _shot(t3, "map_%s" % run[0])
		k += 1
	_check("R3", r3 and k >= 3, "road colour on road / 70 m beside: " + ", ".join(notes))
	# R4: Firebase Anvil top-down
	var pois: Dictionary = Terrain.pois()
	var an = pois.get("firebase_anvil", null)
	var built_px := 0
	if an is Dictionary and open_ok:
		await _look(t3, float(an.x), float(an.z), 700.0)
		var nd = t3.get_node_or_null("TacMapRealV69")
		var with_b: Image = await _img(t3)
		if nd != null and nd.root3d != null:
			nd.root3d.visible = false
			await RI.frames(self, 3)
			var without_b: Image = await _img(t3)
			nd.root3d.visible = true
			for y in range(0, with_b.get_height(), 2):
				for x in range(0, with_b.get_width(), 2):
					if not _near(with_b.get_pixel(x, y), without_b.get_pixel(x, y), 0.3):
						built_px += 4
		await _shot(t3, "map_anvil")
		await _look(t3, float(an.x), float(an.z), 3200.0, 56.0)
		await _shot(t3, "map_open_view")
	_check("R4", built_px >= 400, "pixels the copied buildings change over Firebase Anvil: %d" % built_px)
	# R5: a copy follows its world piece: hidden in the world -> hidden on the next map open; shown again -> shown
	var r5 := false
	var note5 := "no visible copy"
	if node != null:
		for p in node.pairs:
			if (p[1] as GeometryInstance3D).visible and is_instance_valid(p[0]):
				var src: Node3D = p[0]
				src.visible = false
				TM.active.open_map(false)
				await RI.frames(self, 3)
				TM.active.open_map(true)
				await RI.frames(self, 3)
				var hid: bool = not (p[1] as GeometryInstance3D).visible
				src.visible = true
				TM.active.open_map(false)
				await RI.frames(self, 3)
				TM.active.open_map(true)
				await RI.frames(self, 3)
				r5 = hid and (p[1] as GeometryInstance3D).visible
				note5 = "%s: hidden after world hide %s, shown again %s" % [src.name, str(hid), str((p[1] as GeometryInstance3D).visible)]
				break
	_check("R5", r5, note5)
	var npass := results.count(true)
	print("TACMAPREAL-RI-ALL %s %d/%d" % ["PASS" if npass == results.size() else "FAIL", npass, results.size()])
	quit()
