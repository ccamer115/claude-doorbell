## TRBE2 PIT v2 (Claude2 cloud thread, 8 Dec 2026; test-only, called by tests/trbe2_smoke/smoke.gd). Fiction: a video game.
## How much of the cockpit view looks out through the glass, from the point where the game's own cockpit camera sits, and where that point is.
##
## Why v2: the 7 Dec rule compared one frame with the craft drawn against one with it hidden, and called a pixel open when the two were the same
## within 0.06. The canopy's inside pane is a 9 % tint, so over a bright sky or bright sand a glass pixel changes by more than 0.06 and was counted
## as cockpit: the number followed the world's brightness, not the cockpit (PC 8 Dec: 35.2 % where sight lines on the model give 49.1 %).
##
## v2 looks from the game camera's point down the craft's nose, level with the craft (its own camera for the measure, so that a look-driven view
## in hover or a craft tilted on its gear changes nothing), and takes four frames, SETTLE frames apart:
##   D = as drawn,  H1 = the craft out of the picture (its shadow left on the world),  C = drawn with every glass pane made clear,  H2 = as H1.
##   open      = a pixel that held still between H1 and H2 is open when C equals H1 (the world shows, untinted). A pixel that moved between
##               H1 and H2 (flight over the ground, smoke) is open when C equals H1 or H2, or differs from D: the cockpit itself does not move
##               in the camera's frame, so a cockpit pixel is the same in D and C.
##   as drawn  = pixels the same in D and H1 (the 7 Dec number, kept as information)
##   light     = brightness of D over brightness of H1 on the open, still pixels (what the glass lets through; a dark pane fails here)
##   drawn     = share of the still pixels where C differs from H1: the cockpit is in the frame (a hidden craft in a still world reads 0)
##   noise     = pixels that changed between H1 and H2; over NOISE_MAX the measure is void. Take the measure parked: the world is still.
## and reads the game camera's point in the craft's frame against the approved one in the sockets file (cockpit.camera_point_model_m, model frame,
## +Z nose).
## Controls, each of which must FAIL: "1" = the craft hidden in every frame (the old aim_v58 behaviour), "darkglass" = the tinted outside pane
## drawn on both faces, "eye" = the pilot seat lowered by 0.45 m (the camera 0.45 m under the approved point: the game's default offset on this
## craft's seat row). run() takes the measure and then the three controls in the same sitting; TRBE2_PITRED=<name> makes the whole row that control.
extends RefCounted

const STEP := 4            ## every 4th pixel each way (the 7 Dec grid: 57,600 samples at 1280 x 720)
const THR := 0.06          ## "the same": |dr| + |dg| + |db| under this (the 7 Dec rule)
const SETTLE := 4          ## frames drawn after each change before a frame is read
const OPEN_MIN := 50.0     ## gate: open %, floor. The approved cockpit from the approved camera point: 54.7 % by sight lines, 54.9 % by this measure
const OPEN_MAX := 99.0     ## gate: below this the craft is drawn in the cockpit view
const DRAWN_MIN := 3.0     ## gate: the cockpit covers at least this share of the still pixels
const LIGHT_MIN := 0.75    ## gate: share of the world's brightness that reaches the eye through the glass (approved panes: 0.91 by their alpha)
const NOISE_MAX := 40.0    ## over this share of moving pixels the measure is void (FAIL, with the reason)
const OFF_NOSE_MAX := 3.0  ## the game's own camera is used when the measure camera cannot be; then it must look down the nose within this
const EYE_TOL_M := 0.05    ## gate: camera height against the approved camera point
const SOCKETS := "res://assets/v66/ffx02/sockets/trebuchet_e2.json"


static func _frames(n: int) -> void:
	for i in n:
		await RenderingServer.frame_post_draw


## every alpha-blended pane on the model: [{mi, s, old, mat}]
static func glass_surfaces(m: Node) -> Array:
	var out: Array = []
	var nodes: Array = m.find_children("*", "MeshInstance3D", true, false)
	if m is MeshInstance3D:
		nodes.append(m)
	for n in nodes:
		var mi := n as MeshInstance3D
		if mi.mesh == null:
			continue
		for s in mi.mesh.get_surface_count():
			var mat = mi.get_active_material(s)
			if not (mat is BaseMaterial3D):
				continue
			var tr := (mat as BaseMaterial3D).transparency   # a glTF BLEND material is imported as alpha with a depth pre-pass
			if (tr == BaseMaterial3D.TRANSPARENCY_ALPHA or tr == BaseMaterial3D.TRANSPARENCY_ALPHA_DEPTH_PRE_PASS) and (mat as BaseMaterial3D).blend_mode == BaseMaterial3D.BLEND_MODE_MIX:
				out.append({"mi": mi, "s": s, "old": mi.get_surface_override_material(s), "mat": mat})
	return out


static func _override(list: Array, kind: String) -> void:
	var clear := StandardMaterial3D.new()
	clear.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	clear.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	clear.albedo_color = Color(0, 0, 0, 0)
	for g in list:
		var mi := g.mi as MeshInstance3D
		if not is_instance_valid(mi):
			continue
		if kind == "clear":
			mi.set_surface_override_material(int(g.s), clear)
		elif kind == "dark":
			if (g.mat as BaseMaterial3D).albedo_color.a >= 0.3:
				var d := (g.mat as BaseMaterial3D).duplicate() as BaseMaterial3D
				d.cull_mode = BaseMaterial3D.CULL_DISABLED
				mi.set_surface_override_material(int(g.s), d)
		else:
			mi.set_surface_override_material(int(g.s), g.old)


## The craft out of the picture with its shadow left on the world (so that the ground it shades is the same in every frame): each drawn part is
## switched to "shadows only"; a part that casts no shadow is hidden. Returns what to hand back to _unhide().
static func _hide_keep_shadow(m: Node3D) -> Array:
	var list: Array = []
	var nodes: Array = m.find_children("*", "GeometryInstance3D", true, false)
	if m is GeometryInstance3D:
		nodes.append(m)
	for n in nodes:
		var g := n as GeometryInstance3D
		list.append([g, g.cast_shadow, g.visible])
		if g.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF:
			g.visible = false
		else:
			g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
	return list


static func _unhide(list: Array) -> void:
	for e in list:
		var g = e[0]
		if is_instance_valid(g):
			(g as GeometryInstance3D).cast_shadow = e[1]
			(g as GeometryInstance3D).visible = e[2]


static func _grab(vp: Viewport) -> Image:
	var img := vp.get_texture().get_image()
	if img.get_format() != Image.FORMAT_RGB8:
		img.convert(Image.FORMAT_RGB8)
	return img


## 1 where two frames are the same on the sample grid, else 0
static func _same(a: PackedByteArray, b: PackedByteArray, w: int, h: int, step: int) -> PackedByteArray:
	var out := PackedByteArray()
	var lim := THR * 255.0
	for y in range(0, h, step):
		var row := y * w * 3
		for x in range(0, w, step):
			var i := row + x * 3
			out.append(1 if float(absi(a[i] - b[i]) + absi(a[i + 1] - b[i + 1]) + absi(a[i + 2] - b[i + 2])) < lim else 0)
	return out


static func _lum(a: PackedByteArray, i: int) -> float:
	return 0.2126 * float(a[i]) + 0.7152 * float(a[i + 1]) + 0.0722 * float(a[i + 2])


## The measure. vp = the game's viewport, m = the craft's drawn model, c = the craft body (its frame: nose -Z). opts: red, shots (folder),
## sockets (file), eye_model ([x, y, z], instead of the sockets file), step (sample grid), own_camera (false = measure through the game's camera),
## hide ("visible" = hide the whole model as the 7 Dec measure did, shadow and all).
## Returns {ok, msg, eye_ok, eye_msg, lines, open, as_drawn, light, noise, drawn, eye_y, glass}.
static func measure(vp: Viewport, m: Node3D, c: Node3D, opts: Dictionary = {}) -> Dictionary:
	var red := String(opts.get("red", ""))
	var step := maxi(1, int(opts.get("step", STEP)))
	var lines: Array = []
	var cam := vp.get_camera_3d()   # the game's cockpit camera
	var vis0 := m.visible
	var glass := glass_surfaces(m)
	# where the game's camera is, in the craft's frame (nose -Z), and against the approved point (model frame, nose +Z)
	var want = opts.get("eye_model", null)
	var sock := String(opts.get("sockets", SOCKETS))
	if want == null and FileAccess.file_exists(sock):
		var j = JSON.parse_string(FileAccess.get_file_as_string(sock))
		if j is Dictionary and (j as Dictionary).get("cockpit") is Dictionary:
			want = ((j as Dictionary).cockpit as Dictionary).get("camera_point_model_m", null)
	var eye_ok := false
	var eye_msg := "no camera"
	var eye_y := -1.0
	var off_nose := 0.0
	var e_craft := Vector3.ZERO
	if cam != null and c != null:
		var ct := c.get_global_transform_interpolated()
		var kt := cam.get_global_transform_interpolated()
		e_craft = ct.affine_inverse() * kt.origin
		var mo := ct.affine_inverse() * m.get_global_transform_interpolated().origin
		var eye := Vector3(-(e_craft.x - mo.x), e_craft.y - mo.y, -(e_craft.z - mo.z))   # model frame: +Z nose
		eye_y = eye.y
		var f := ct.basis.orthonormalized().inverse() * (-kt.basis.z)
		off_nose = rad_to_deg(f.angle_to(Vector3(0, 0, -1)))
		lines.append("pit camera: %s fov %.1f near %.2f, point in the model's frame (+Z nose) (%.2f, %.2f, %.2f), the game's view looks %.1f deg off the nose line, model origin in the craft (%.2f, %.2f, %.2f)" % [String(cam.name), cam.fov, cam.near, eye.x, eye.y, eye.z, off_nose, mo.x, mo.y, mo.z])
		if want is Array and (want as Array).size() == 3:
			var wy := float(want[1])
			eye_ok = absf(eye.y - wy) <= EYE_TOL_M
			eye_msg = "camera height %.2f m, approved camera point %.2f m (%+.2f m; gate within %.2f). Along the nose %.2f m (approved %.2f), sideways %.2f m: information" % [eye.y, wy, eye.y - wy, EYE_TOL_M, eye.z, float(want[2]), eye.x]
		else:
			eye_msg = "no approved camera point: cockpit.camera_point_model_m not found in %s" % sock
	# the measure camera: the same point, fixed to the craft, looking down the nose
	var mcam: Camera3D = null
	if cam != null and c != null and bool(opts.get("own_camera", true)):
		mcam = Camera3D.new()
		mcam.name = "TrbE2PitCam"
		c.add_child(mcam)
		mcam.position = e_craft
		mcam.fov = cam.fov
		mcam.near = cam.near
		mcam.far = cam.far
		mcam.keep_aspect = cam.keep_aspect
		mcam.cull_mask = cam.cull_mask
		mcam.environment = cam.environment
		mcam.attributes = cam.attributes
	var shots := String(opts.get("shots", ""))
	var tag := ("_red_" + red) if red != "" else ""
	if shots != "":
		DirAccess.make_dir_recursive_absolute(shots)
		await _frames(2)
		_grab(vp).save_png(shots.path_join("pit_game_view%s.png" % tag))   # what the game itself shows in the cockpit view
	if mcam != null:
		mcam.make_current()
	# D: as drawn (red "1": hidden here too; red "darkglass": the tinted outside pane drawn on both faces)
	if red == "1":
		m.visible = false
	if red == "darkglass":
		_override(glass, "dark")
	await _frames(SETTLE)
	var own := mcam != null and vp.get_camera_3d() == mcam
	var id := _grab(vp)
	# H1: the craft out of the picture, its shadow left on the world (opts.hide "visible" = the 7 Dec way, the whole model hidden)
	var keep := String(opts.get("hide", "shadow")) == "shadow" and red != "1"
	var hid: Array = []
	if keep:
		hid = _hide_keep_shadow(m)
	else:
		m.visible = false
	await _frames(SETTLE)
	var ih1 := _grab(vp)
	# C: drawn, every glass pane clear
	_override(glass, "clear")
	_unhide(hid)
	m.visible = vis0 and red != "1"
	await _frames(SETTLE)
	var ic := _grab(vp)
	# H2: out of the picture again
	if keep:
		hid = _hide_keep_shadow(m)
	else:
		m.visible = false
	_override(glass, "restore")
	await _frames(SETTLE)
	own = own and mcam != null and vp.get_camera_3d() == mcam
	var ih2 := _grab(vp)
	_unhide(hid)
	m.visible = vis0
	if mcam != null:
		if cam != null and is_instance_valid(cam):
			cam.make_current()
		mcam.queue_free()
	var wd := id.get_width()
	var h := id.get_height()
	var bd := id.get_data()
	var bc := ic.get_data()
	var b1 := ih1.get_data()
	var b2 := ih2.get_data()
	var s_c := _same(bc, b1, wd, h, step)
	var s_d := _same(bd, b1, wd, h, step)
	var s_h := _same(b1, b2, wd, h, step)
	var s_cd := _same(bc, bd, wd, h, step)
	var s_c2 := _same(bc, b2, wd, h, step)
	var gw := int(ceil(float(wd) / step))
	var gh := int(ceil(float(h) / step))
	var tot := s_c.size()
	var n_stable := 0
	var n_open := 0
	var n_drawn := 0
	var n_flip := 0
	var n_still_open := 0
	var n_cov_still := 0
	var lum_d := 0.0
	var lum_h := 0.0
	var reg_open := [0, 0, 0, 0, 0, 0, 0, 0, 0]
	var reg_tot := [0, 0, 0, 0, 0, 0, 0, 0, 0]
	var is_open := PackedByteArray()
	is_open.resize(tot)
	for k in tot:
		n_drawn += s_d[k]
		var gx := k % gw
		var gy := k / gw
		var r := mini(2, gy * 3 / maxi(1, gh)) * 3 + mini(2, gx * 3 / maxi(1, gw))
		reg_tot[r] += 1
		var o := s_c[k] == 1 if s_h[k] == 1 else (s_c[k] == 1 or s_c2[k] == 1 or s_cd[k] == 0)
		is_open[k] = 1 if o else 0
		if s_h[k] == 1:
			n_stable += 1
			if s_c[k] == 0:
				n_cov_still += 1
		if not o:
			continue
		n_open += 1
		reg_open[r] += 1
		if s_h[k] == 1:
			n_still_open += 1
			var i := (gy * step) * wd * 3 + (gx * step) * 3
			lum_d += _lum(bd, i)
			lum_h += _lum(b1, i)
			if s_d[k] == 0:
				n_flip += 1
	var open := 100.0 * float(n_open) / maxf(1.0, float(tot))
	var as_drawn := 100.0 * float(n_drawn) / maxf(1.0, float(tot))
	var noise := 100.0 * float(tot - n_stable) / maxf(1.0, float(tot))
	var light := lum_d / lum_h if lum_h > 0.0 else 0.0
	var drawn := 100.0 * float(n_cov_still) / maxf(1.0, float(n_stable))
	var flip := 100.0 * float(n_flip) / maxf(1.0, float(n_still_open))
	# the picture, small, for the log: ' ' open, '#' cockpit, '~' open, and the world moved there between the two hidden frames
	var cols := 64
	var rows := 18
	for ry in rows:
		var line := ""
		for rx in cols:
			var o2 := 0
			var b := 0
			var u := 0
			for gy2 in range(ry * gh / rows, maxi(ry * gh / rows + 1, (ry + 1) * gh / rows)):
				for gx2 in range(rx * gw / cols, maxi(rx * gw / cols + 1, (rx + 1) * gw / cols)):
					var k2 := gy2 * gw + gx2
					if k2 >= tot:
						continue
					if is_open[k2] == 1:
						o2 += 1
					else:
						b += 1
					if s_h[k2] == 0:
						u += 1
			line += ("~" if u * 2 > o2 + b else " ") if o2 >= b else "#"
		lines.append("mask |%s|" % line)
	var names := ["top left", "top centre", "top right", "middle left", "middle centre", "middle right", "bottom left", "bottom centre", "bottom right"]
	var parts: Array = []
	for r2 in 9:
		parts.append("%s %.0f" % [names[r2], 100.0 * float(reg_open[r2]) / maxf(1.0, float(reg_tot[r2]))])
	lines.append("pit regions, open %% of each ninth of the frame: %s" % ", ".join(parts))
	lines.append("pit view v2: frame %d x %d, %d px sampled, %s, %d glass panes found, open %.1f %% (glass made clear), as drawn %.1f %% (the 7 Dec rule), glass lets %.2f of the light through, %.1f %% of the open pixels change more than %.2f through the glass as drawn, noise %.1f %%, cockpit on %.1f %% of the still pixels%s" % [wd, h, tot, "measure camera down the nose" if own else "the game's own camera", glass.size(), open, as_drawn, light, flip, THR, noise, drawn, (" (red: %s)" % red) if red != "" else ""])
	if shots != "":
		id.save_png(shots.path_join("pit_drawn%s.png" % tag))
		ic.save_png(shots.path_join("pit_clear_glass%s.png" % tag))
		ih1.save_png(shots.path_join("pit_hidden%s.png" % tag))
	var why: Array = []
	if glass.is_empty():
		why.append("no glass pane found on the model")
	if not own and off_nose > OFF_NOSE_MAX:
		why.append("VOID: measured through the game's camera, which looks %.1f deg off the nose line (limit %.0f)" % [off_nose, OFF_NOSE_MAX])
	if noise > NOISE_MAX:
		why.append("VOID: %.1f %% of the frame moved between the two hidden frames (limit %.0f)" % [noise, NOISE_MAX])
	if open >= OPEN_MAX or drawn < DRAWN_MIN:
		why.append("the craft is not drawn in the cockpit view (cockpit on %.1f %% of the still pixels, need %.0f)" % [drawn, DRAWN_MIN])
	if open < OPEN_MIN:
		why.append("open under %.0f %%" % OPEN_MIN)
	if light < LIGHT_MIN:
		why.append("the glass lets under %.2f of the light through" % LIGHT_MIN)
	var msg := "%.1f %% of the frame open through the glass (gate %.0f..%.0f %%), glass lets %.2f of the light through (gate %.2f or more), noise %.1f %%%s" % [open, OPEN_MIN, OPEN_MAX, light, LIGHT_MIN, noise, ("; " + "; ".join(why)) if not why.is_empty() else ""]
	return {"ok": why.is_empty(), "msg": msg, "eye_ok": eye_ok, "eye_msg": eye_msg, "lines": lines, "open": snappedf(open, 0.1), "as_drawn": snappedf(as_drawn, 0.1), "light": snappedf(light, 0.01), "noise": snappedf(noise, 0.1), "drawn": snappedf(drawn, 0.1), "eye_y": snappedf(eye_y, 0.01), "glass": glass.size()}


## the "eye" control: the pilot seat 0.45 m lower, the way the game's own cockpit camera follows it
static func _seat_shift(c: Node3D, dy: float) -> bool:
	var seat = c.get("seat_anchor") if c != null else null
	if seat is Node3D:
		(seat as Node3D).position.y += dy
		return true
	return false


## What smoke.gd calls: the measure, then (unless opts.reds is false or a whole-row red is asked for) the three controls. Adds to the measure's
## result: reds_ok, reds_msg (when the controls ran).
static func run(vp: Viewport, m: Node3D, c: Node3D, opts: Dictionary = {}) -> Dictionary:
	var red := String(opts.get("red", ""))
	var t0 := Time.get_ticks_msec()
	var shifted := false
	if red == "eye":
		shifted = _seat_shift(c, -0.45)
		await _frames(SETTLE)
	var r: Dictionary = await measure(vp, m, c, opts)
	if shifted:
		_seat_shift(c, 0.45)
		await _frames(SETTLE)
	if red != "" or not bool(opts.get("reds", true)):
		return r
	var ran := 0
	var failed := 0
	var notes: Array = []
	for name in ["1", "darkglass", "eye"]:
		var o := {"red": name, "shots": "", "step": STEP * 2, "sockets": opts.get("sockets", SOCKETS), "own_camera": opts.get("own_camera", true), "hide": opts.get("hide", "shadow")}
		if opts.has("eye_model"):
			o["eye_model"] = opts.eye_model
		var why := ""
		if name == "darkglass":
			var dark := 0
			for g in glass_surfaces(m):
				if (g.mat as BaseMaterial3D).albedo_color.a >= 0.3 and (g.mat as BaseMaterial3D).cull_mode != BaseMaterial3D.CULL_DISABLED:
					dark += 1
			if dark == 0:
				why = "no tinted one-sided pane on the model"
		var moved := false
		if name == "eye":
			moved = _seat_shift(c, -0.45)
			if not moved:
				why = "the craft has no seat_anchor to lower"
			await _frames(SETTLE)
		var q: Dictionary = {}
		if why == "":
			q = await measure(vp, m, c, o)
		if moved:
			_seat_shift(c, 0.45)
			await _frames(SETTLE)
		if why == "" and name == "eye" and float(q.eye_y) > float(r.eye_y) - 0.30:
			why = "the camera did not follow the seat (height %.2f m)" % float(q.eye_y)
		var label: String = {"1": "craft hidden", "darkglass": "dark glass", "eye": "camera 0.45 m low"}[name]
		if why != "":
			notes.append("%s NOT RUN (%s)" % [label, why])
			r.lines.append("pit control %s: NOT RUN (%s)" % [label, why])
			continue
		ran += 1
		var bad: bool = not bool(q.ok) or (name == "eye" and not bool(q.eye_ok))
		if bad:
			failed += 1
		notes.append("%s %s" % [label, "fails" if bad else "DID NOT FAIL"])
		r.lines.append("pit control %s: %s (open %.1f %%, cockpit on %.1f %% of the still pixels, glass light %.2f, camera height %.2f m)" % [label, "fails as it should" if bad else "DID NOT FAIL", float(q.open), float(q.drawn), float(q.light), float(q.eye_y)])
	r.lines.append("pit took %d ms with its controls" % (Time.get_ticks_msec() - t0))
	r["reds_ok"] = ran >= 2 and failed == ran
	r["reds_msg"] = "%d of %d controls fail as they should (%s); need 2 or more run, all failing" % [failed, ran, ", ".join(notes)]
	return r
