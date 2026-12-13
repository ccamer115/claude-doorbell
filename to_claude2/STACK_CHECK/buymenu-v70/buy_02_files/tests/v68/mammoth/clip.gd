extends SceneTree
## Review clip sections for the Mammoth greybox, at normal speed. Run each with the movie writer:
##   godot --path . --rendering-driver opengl3 --resolution 1280x720 --fixed-fps 30 --write-movie <sec>.avi --script res://tests/v68/mammoth/clip.gd -- sec=parts|walk|lift|pad|route [tour=<json>] [patch=<dir>]
## GB2 (change round 1): sec=side|fold|bridge|lights [tour=<json> from probe_walk.gd tour=...] [tour2=<json>]
## parts: ramps and squad stairs move. walk: a real body walks from the sand to the bridge. lift: a body rides bay to deck A.
## pad: a Crossbow-size box sets down. route: the hull on the P1 ramp bend (a picture of the routes.py measurement; drive speed 5 m/s is a guess).
const W = preload("res://tests/v68/mammoth/gb_world.gd")
const MG = preload("res://fps/v68/mammoth/mammoth_greybox.gd")
const EYE := 1.65
var m
var cam: Camera3D
var env: Environment
var sun: DirectionalLight3D
var lamp: OmniLight3D
var t_title: Label
var t_text: Label
var t_note: Label
var a := {}

func _initialize() -> void:
	_run.call_deferred()

func _ui() -> void:
	var font: Font = null
	if FileAccess.file_exists("/usr/share/fonts/opentype/inter/Inter-Bold.otf"):
		var ff := FontFile.new()
		ff.data = FileAccess.get_file_as_bytes("/usr/share/fonts/opentype/inter/Inter-Bold.otf")
		font = ff
	var layer := CanvasLayer.new()
	root.add_child(layer)
	var bar := ColorRect.new()
	bar.color = Color(0.06, 0.06, 0.06, 0.72)
	bar.position = Vector2(0, 596)
	bar.size = Vector2(1280, 124)
	layer.add_child(bar)
	t_title = Label.new()
	t_title.position = Vector2(28, 604)
	t_title.add_theme_font_size_override("font_size", 30)
	t_title.add_theme_color_override("font_color", Color(0.98, 0.70, 0.08))
	t_text = Label.new()
	t_text.position = Vector2(28, 644)
	t_text.size = Vector2(1224, 70)
	t_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	t_text.add_theme_font_size_override("font_size", 25)
	t_text.add_theme_color_override("font_color", Color(0.94, 0.94, 0.94))
	t_note = Label.new()
	t_note.position = Vector2(28, 20)
	t_note.add_theme_font_size_override("font_size", 30)
	t_note.add_theme_color_override("font_outline_color", Color(0, 0, 0))
	t_note.add_theme_constant_override("outline_size", 8)
	for l in [t_title, t_text, t_note]:
		if font != null: l.add_theme_font_override("font", font)
		layer.add_child(l)

func _cap(title: String, text: String) -> void:
	t_title.text = title
	t_text.text = text

func _run() -> void:
	a = W.args()
	var sec := String(a.get("sec", "parts"))
	if sec != "route": W.ground(root)
	W.light(root, 0.5)
	for c in root.get_children():
		if c is WorldEnvironment: env = c.environment
		if c is DirectionalLight3D: sun = c
	m = W.mammoth(root)
	if m == null:
		print("CLIP: no Mammoth"); quit(1); return
	cam = Camera3D.new()
	cam.far = 1500.0
	root.add_child(cam)
	cam.current = true
	lamp = OmniLight3D.new()
	lamp.omni_range = 16.0
	lamp.light_energy = 0.0
	cam.add_child(lamp)
	_ui()
	match sec:
		"parts": await _parts()
		"walk": await _walk()
		"lift": await _lift()
		"pad": await _pad()
		"route": await _route()
		"side": await _side()
		"fold": await _fold()
		"bridge": await _bridge()
		"lights": await _lights()
		"g3bridge": await _g3bridge()
		"g3door": await _g3door()
		"g3jump": await _g3jump()
	print("CLIP ", sec, " done")
	quit(0)

# ---------------------------------------------------------------- 1. moving parts
func _parts() -> void:
	m.ramps_down(false); m.snap()
	cam.fov = 40
	_cap("1 of 5   Moving parts", "Travel pose: ramps raised, squad stairs stowed inside the 35.4 m width.")
	var T := 15.0
	var t := 0.0
	var stage := 0
	var tgt := Vector3(-4, 8, -8)
	while t < T:
		var k := smoothstep(0.0, 1.0, t / T)
		var az := deg_to_rad(lerpf(246.0, 204.0, k))
		cam.global_position = tgt + Vector3(cos(az), 0, sin(az)) * lerpf(96.0, 78.0, k) + Vector3(0, lerpf(24.0, 13.0, k), 0)
		cam.look_at(tgt)
		if stage == 0 and t > 1.6:
			stage = 1; m.ramps_down(true)
			_cap("1 of 5   Moving parts", "Ramps lower in 6 s. The squad stairs swing out, then set down, in 10 s. Scripted motion, no physics.")
		if stage == 1 and m.is_still():
			stage = 2
			_cap("1 of 5   Moving parts", "Stairs down reach 22.9 m from the centre line. Stowed they reach 17.4 m (hull half width 17.7 m).")
		await process_frame
		t += 1.0 / 30.0

# ---------------------------------------------------------------- 2. a real body walks from the sand to the bridge
func _ahead(path: PackedVector3Array, i: int, from: Vector3, dist: float) -> Vector3:
	var p := from
	var left := dist
	var j := i
	while j < path.size():
		var d := p.distance_to(path[j])
		if d >= left: return p + (path[j] - p) * (left / maxf(d, 1e-6))
		left -= d
		p = path[j]
		j += 1
	return path[path.size() - 1]

func _walk() -> void:
	var pts = JSON.parse_string(FileAccess.open(String(a["tour"]), FileAccess.READ).get_as_text())
	var path := PackedVector3Array()
	for q in pts: path.append(Vector3(q[0], q[1], q[2]))
	m.ramps_down(true); m.lift_call("bay"); m.snap()
	env.ambient_light_energy = 0.42
	lamp.light_energy = 0.55
	cam.fov = 74
	cam.near = 0.05
	var speed := float(a.get("speed", 4.5))
	var b := W.walker(root, path[0] + Vector3(0, 0.05, 0))
	var i := 1
	var dt := 1.0 / 60.0
	var look := (path[1] - path[0]).normalized()
	var eye_y := path[0].y + EYE
	var best := 1e9
	var stall := 0.0
	var t := 0.0
	var walked := 0.0
	var last := b.global_position
	var names := [[0.0, "Up the starboard squad stair from the sand."], [13.5, "Squad lock in the track pod, then the stair tower."], [38.5, "Deck A: lobby door and the cross passage."],
		[62.0, "Stair core: deck A up to B, C and the bridge."], [93.0, "The bridge, 27 m up."]]
	_cap("2 of 5   Walk test", "")
	for f in 20:      # stand for a moment so the eye settles
		b.velocity = Vector3(0, -0.5, 0); b.move_and_slide()
		cam.global_position = b.global_position + Vector3(0, EYE, 0)
		cam.look_at(cam.global_position + look)
		await physics_frame
	var ok := false
	while t < 60.0:
		var tgt := path[i]
		var d := tgt - b.global_position
		d.y = 0
		if d.length() < 0.25:
			if i == path.size() - 1:
				ok = true
				break
			i += 1; best = 1e9; stall = 0.0
			continue
		var v := d.normalized() * speed
		if stall > 0.4:
			var side := Vector3(-v.z, 0, v.x) * (1.0 if int(stall / 0.4) % 2 == 1 else -1.0)
			v = (v + side * 0.8).normalized() * speed
		b.velocity = Vector3(v.x, (b.velocity.y - 9.8 * dt) if not b.is_on_floor() else -0.5, v.z)
		b.move_and_slide()
		var rem := Vector2(tgt.x - b.global_position.x, tgt.z - b.global_position.z).length()
		if rem < best - 0.02:
			best = rem; stall = 0.0
		else: stall += dt
		if stall > 2.5: break
		walked += b.global_position.distance_to(last)
		last = b.global_position
		# the eye: on the body, looking 3.5 m along the route, turned and raised smoothly
		eye_y = lerpf(eye_y, b.global_position.y + EYE, 1.0 - exp(-dt * 14.0))
		var eye := Vector3(b.global_position.x, eye_y, b.global_position.z)
		var ah := _ahead(path, i, b.global_position, 3.5) + Vector3(0, EYE, 0)
		var want := ah - eye
		var flat := Vector2(want.x, want.z).length()
		if flat > 0.3:      # turn with the route; tip the head only a little on the stairs (12 degrees at most)
			var pitch := clampf(atan2(want.y, flat) * 0.5, deg_to_rad(-12.0), deg_to_rad(12.0)) - deg_to_rad(6.0)
			var hd := Vector3(want.x, 0, want.z).normalized()
			look = look.slerp((hd * cos(pitch) + Vector3.UP * sin(pitch)).normalized(), 1.0 - exp(-dt * 4.5)).normalized()
		cam.global_position = eye
		cam.look_at(eye + look)
		var line := ""
		for nmv in names:
			if walked >= float(nmv[0]): line = String(nmv[1])
		_cap("2 of 5   Walk test", line + "  A real body (0.35 m radius, 1.9 m tall, no step-up) on the collision as loaded. 130 of 130 routes pass.")
		t_note.text = "%.0f m walked   height %.1f m" % [walked, b.global_position.y]
		await physics_frame
		t += dt
	print("CLIP walk: arrived ", ok, " after ", snappedf(t, 0.1), " s, ", snappedf(walked, 0.1), " m, at ", b.global_position)
	# look round the bridge
	var yaw0 := atan2(look.x, look.z)
	for f in 75:
		b.velocity = Vector3(0, -0.5, 0); b.move_and_slide()
		var ang := lerp_angle(yaw0, deg_to_rad(35.0), smoothstep(0.0, 1.0, f / 75.0))      # round to the windows over the bow
		cam.look_at(cam.global_position + Vector3(sin(ang), -0.22, cos(ang)))
		await process_frame

# ---------------------------------------------------------------- 3. the lift
func _lift() -> void:
	m.ramps_down(true); m.lift_call("bay"); m.snap()
	env.ambient_light_energy = 0.45
	lamp.light_energy = 0.6
	cam.fov = 74
	cam.near = 0.05
	var rect: Array = m.meta.lift.rect
	var car := Vector3(-(float(rect[0]) + float(rect[2])) / 2.0, 0.0, (float(rect[1]) + float(rect[3])) / 2.0)
	var bay: Vector3 = m.marker("LIFT_STOP_bay")
	var dka: Vector3 = m.marker("LIFT_STOP_deckA")
	var b := W.walker(root, bay + Vector3(0, 0.05, 2.6))
	var look := Vector3(0, -0.05, -1).normalized()
	var st := {"look": look}
	_cap("3 of 5   Lift", "Bay floor to deck A. The car is a moving body; drop gates guard the shaft at every stop.")
	await _move(b, st, Vector3(car.x, 0, car.z), 2.0, 5.0, Vector3(0, -0.05, -1))
	m.lift_call("deckA")
	var t := 0.0
	while (m.lift_stop != "deckA" or not m.is_still()) and t < 30.0:
		await _tick(b, st, Vector3.ZERO, Vector3(-0.55, -0.42, 0.72) if b.global_position.y < dka.y - 3.4 else Vector3(0, -0.03, -1))      # watch the bay fall away, then face the deck A door
		t += 1.0 / 60.0
		t_note.text = "height %.1f m" % b.global_position.y
	print("CLIP lift: ride ", snappedf(t, 0.1), " s, body y ", snappedf(b.global_position.y, 0.01), " want ", dka.y)
	_cap("3 of 5   Lift", "Deck A in %.0f s at 1.2 m/s. Step-free from the bay floor to the med bay deck." % t)
	await _move(b, st, Vector3(dka.x, 0, dka.z - 1.6), 2.0, 5.0, Vector3(0, -0.05, -1))
	for f in 30: await _tick(b, st, Vector3.ZERO, Vector3(-0.6, -0.05, -0.8))

func _tick(b: CharacterBody3D, st: Dictionary, v: Vector3, want: Vector3) -> void:
	var dt := 1.0 / 60.0
	b.velocity = Vector3(v.x, (b.velocity.y - 9.8 * dt) if not b.is_on_floor() else -0.5, v.z)
	b.move_and_slide()
	st.look = (st.look as Vector3).slerp(want.normalized(), 1.0 - exp(-dt * 2.4)).normalized()
	cam.global_position = b.global_position + Vector3(0, EYE, 0)
	cam.look_at(cam.global_position + st.look)
	await physics_frame

func _move(b: CharacterBody3D, st: Dictionary, to: Vector3, speed: float, secs: float, want: Vector3) -> void:
	var t := 0.0
	while t < secs:
		var d := to - b.global_position
		d.y = 0
		if d.length() < 0.2: return
		await _tick(b, st, d.normalized() * speed, want)
		t += 1.0 / 60.0

# ---------------------------------------------------------------- 4. the pad
func _pad() -> void:
	m.ramps_down(true); m.snap()
	cam.fov = 46
	var pc: Vector3 = m.marker("PAD_CENTRE")
	var size := Vector3(11.32, 3.99, 11.40)
	var box := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = size
	box.mesh = bm
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.16, 0.62, 0.95, 0.62)
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	box.material_override = mat
	root.add_child(box)
	_cap("4 of 5   Flight pad", "A Crossbow-size box (11.3 x 4.0 x 11.4 m) comes in over the stern and sets down on the 12 m pad.")
	var T := 9.5
	var t := 0.0
	while t < T:
		var k := clampf(t / 7.0, 0.0, 1.0)
		var e := 1.0 - pow(1.0 - k, 2.2)
		var pos := Vector3(pc.x, pc.y + 0.02 + (1.0 - e) * 16.0, pc.z - (1.0 - smoothstep(0.0, 0.8, k)) * 38.0)
		box.transform = Transform3D(Basis(Vector3.UP, deg_to_rad(90.0)), pos + Vector3(0, size.y / 2.0, 0))
		var az := deg_to_rad(lerpf(238.0, 222.0, smoothstep(0.0, 1.0, t / T)))
		cam.global_position = pc + Vector3(cos(az), 0, sin(az)) * 46.0 + Vector3(0, 11.0, 0)
		cam.look_at(pc + Vector3(0, 2.5, -3.0))
		if k >= 1.0:
			_cap("4 of 5   Flight pad", "Crossbow and Ballista sizes set down. Drawbridge and Trebuchet do not: they come to rest 8 m up on the flak gun and the stair rails.")
		await process_frame
		t += 1.0 / 30.0

# ---------------------------------------------------------------- 5. the P1 ramp bend
func _terrain(P: Dictionary, dir: String) -> Vector3:
	var n := int(P.n)
	var raw := FileAccess.get_file_as_bytes(dir.path_join("p1_patch.f32")).to_float32_array()
	var org := Vector3(float(P.x0) + (n - 1), float(P.stations[int(P.stations.size() / 2)].y), float(P.z0) + (n - 1))
	var vs := PackedVector3Array(); vs.resize(n * n)
	var ns := PackedVector3Array(); ns.resize(n * n)
	var cs := PackedColorArray(); cs.resize(n * n)
	for r in n:
		for c in n:
			var y := raw[r * n + c]
			vs[r * n + c] = Vector3(float(P.x0) + c * 2.0 - org.x, y - org.y, float(P.z0) + r * 2.0 - org.z)
			var yl := raw[r * n + maxi(c - 1, 0)]
			var yr := raw[r * n + mini(c + 1, n - 1)]
			var yu := raw[maxi(r - 1, 0) * n + c]
			var yd := raw[mini(r + 1, n - 1) * n + c]
			var nn := Vector3(yl - yr, 4.0, yu - yd).normalized()
			ns[r * n + c] = nn
			var flat := smoothstep(0.80, 0.985, nn.y)
			cs[r * n + c] = Color(0.27, 0.21, 0.16).lerp(Color(0.47, 0.39, 0.27), flat)
	var idx := PackedInt32Array(); idx.resize((n - 1) * (n - 1) * 6)
	var k := 0
	for r in n - 1:
		for c in n - 1:
			var i0 := r * n + c
			idx[k] = i0; idx[k + 1] = i0 + 1; idx[k + 2] = i0 + n; idx[k + 3] = i0 + 1; idx[k + 4] = i0 + n + 1; idx[k + 5] = i0 + n
			k += 6
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = vs; arr[Mesh.ARRAY_NORMAL] = ns; arr[Mesh.ARRAY_COLOR] = cs; arr[Mesh.ARRAY_INDEX] = idx
	var am := ArrayMesh.new()
	am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	var mat := StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	mat.roughness = 1.0
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	var mi := MeshInstance3D.new()
	mi.mesh = am
	mi.material_override = mat
	root.add_child(mi)
	return org

func _pose(q: Dictionary, org: Vector3) -> Transform3D:
	var u := Vector3(float(q.u[0]), float(q.pitch), float(q.u[1])).normalized()            # nose
	var sb := Vector3(-float(q.u[1]), float(q.roll), float(q.u[0])).normalized()           # starboard
	var x := -sb                                                                             # port
	var y := u.cross(x).normalized()
	x = y.cross(u).normalized()
	return Transform3D(Basis(x, y, u), Vector3(float(q.c[0]) - org.x, float(q.y) - org.y, float(q.c[1]) - org.z))

func _route() -> void:
	var dir := String(a.get("patch", "."))      # the folder with p1_patch.json and p1_patch.f32 (made by src/route_clip.py)
	var P: Dictionary = JSON.parse_string(FileAccess.open(dir.path_join("p1_patch.json"), FileAccess.READ).get_as_text())
	var org := _terrain(P, dir)
	m.ramps_down(false); m.snap()
	m.set_detail("outer")
	sun.directional_shadow_max_distance = 600.0
	env.ambient_light_energy = 0.55
	# the route's centre line
	var lm := ImmediateMesh.new()
	var lmat := StandardMaterial3D.new()
	lmat.albedo_color = Color(0.98, 0.70, 0.08)
	lmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	lmat.cull_mode = BaseMaterial3D.CULL_DISABLED
	lm.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP, lmat)
	var L: Array = P.line
	for i in L.size():
		var p := Vector3(float(L[i][0]) - org.x, float(L[i][2]) - org.y + 0.35, float(L[i][1]) - org.z)
		var q: Array = L[mini(i + 1, L.size() - 1)]
		var o: Array = L[maxi(i - 1, 0)]
		var d := Vector3(float(q[0]) - float(o[0]), 0, float(q[1]) - float(o[1])).normalized()
		var sd := Vector3(-d.z, 0, d.x) * 0.5
		lm.surface_add_vertex(p - sd); lm.surface_add_vertex(p + sd)
	lm.surface_end()
	var lmi := MeshInstance3D.new()
	lmi.mesh = lm
	root.add_child(lmi)
	# a red glow on a track pod whose ground has gone
	var pods := []
	var rmat := StandardMaterial3D.new()
	rmat.albedo_color = Color(0.92, 0.12, 0.12, 0.62)
	rmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	rmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	rmat.no_depth_test = true
	for pd in P.pods:
		var k := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = Vector3(float(P.pod[0]) + 0.8, 4.4, float(P.pod[1]) + 0.8)
		k.mesh = bm
		k.material_override = rmat
		k.position = Vector3(-float(pd[1]), 1.9, float(pd[0]))
		k.visible = false
		m.add_child(k)
		pods.append(k)
	var S: Array = P.stations
	var s0 := float(a.get("s0", 34.0))
	var s1 := float(a.get("s1", 106.0))
	var mps := 5.0
	var T := (s1 - s0) / mps
	cam.fov = 38
	var mid: Dictionary = S[int(S.size() / 2)]
	var look_at := Vector3(float(mid.c[0]) - org.x, float(mid.y) - org.y + 8.0, float(mid.c[1]) - org.z)
	var ce: Array = a.get("eye", "-150,95,-120").split(",")
	cam.global_position = look_at + Vector3(float(ce[0]), float(ce[1]), float(ce[2]))
	cam.look_at(look_at)
	_cap("5 of 5   Route drive: P1 ramp bend", "The hull follows the ramp's centre line (amber). A track pod turns red where the hull does not fit: its ground is gone, or a bank is in the way.")
	var t := -1.0
	var once := int(a.get("still", 0)) == 1
	while t < T + 1.5:
		var s := clampf(s0 + maxf(t, 0.0) * mps, s0, s1)
		if once: s = float(a.get("s", 72.0))
		var f := clampf(s - float(S[0].s), 0.0, S.size() - 1.001)
		var i0 := int(f)
		var xa := _pose(S[i0], org)
		var xb := _pose(S[i0 + 1], org)
		m.global_transform = xa.interpolate_with(xb, f - i0)
		var q: Dictionary = S[int(round(f))]
		var w := lerpf(float(S[i0].w), float(S[i0 + 1].w), f - i0)
		# the measurement (routes.py) says whether the hull fits here; the picture only shows which pod is in trouble
		var worst := 0
		var nred := 0
		for j in 6:
			var bad: bool = w < 36.4 and absf(float(q.dev[j])) > 1.5
			(pods[j] as Node3D).visible = bad
			if bad: nred += 1
			if absf(float(q.dev[j])) > absf(float(q.dev[worst])): worst = j
		if w < 36.4 and nred == 0: (pods[worst] as Node3D).visible = true
		t_note.text = "%.0f m down the ramp     fits here: %.1f m     needs: 36.4 m" % [s, w]
		t_note.add_theme_color_override("font_color", Color(0.96, 0.30, 0.28) if w < 36.4 else Color(0.35, 0.86, 0.42))
		if s > 56.0:
			_cap("5 of 5   Route drive: P1 ramp bend", "58 to 90 m: the ledge bends at 39 m radius and reads 31.3 m wide. Short by 5.1 m. Fix: widen this bend, or route round it.")
		if once:
			for z in 4: await process_frame
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_png(String(a.get("png", "/tmp/route_test.png")))
			return
		await process_frame
		t += 1.0 / 30.0


# ================================================================ GB2 sections (job MAMMOTH_GB2)
const GEYE := 1.75          # the game's eye height (tuning.json infantry.eye)
const GT := {"walk": 4.5, "jump": 7.0, "gravity": 18.0, "air": 9.0, "ground": 48.0}

func _orbit(tgt: Vector3, az0: float, az1: float, r0: float, r1: float, h0: float, h1: float, T: float) -> void:
	var t := 0.0
	while t < T:
		var k := smoothstep(0.0, 1.0, t / T)
		var az := deg_to_rad(lerpf(az0, az1, k))
		cam.global_position = tgt + Vector3(cos(az), 0, sin(az)) * lerpf(r0, r1, k) + Vector3(0, lerpf(h0, h1, k), 0)
		cam.look_at(tgt)
		await process_frame
		t += 1.0 / 30.0

func _eye_follow(b: CharacterBody3D, look: Vector3, dt: float, st: Dictionary) -> void:
	st.ey = lerpf(float(st.ey), b.global_position.y + GEYE, 1.0 - exp(-dt * 14.0))
	st.lk = (st.lk as Vector3).slerp(look.normalized(), 1.0 - exp(-dt * 4.0)).normalized()
	cam.global_position = Vector3(b.global_position.x, st.ey, b.global_position.z)
	cam.look_at(cam.global_position + st.lk)

func _side() -> void:
	m.ramps_down(true); m.snap()
	env.ambient_light_energy = 0.45
	cam.fov = 44
	_cap("1 of 4   Side stairs: fixed", "No fold-out squad stairs any more. A fixed stair stays inside the hull's width, with a 1.0 m step at its foot to jump onto.")
	await _orbit(Vector3(-14.6, 2.0, -11.0), 208.0, 162.0, 23.0, 15.0, 6.5, 2.5, 7.0)
	# a body with the game's own numbers runs from the sand and jumps onto the step
	cam.fov = 74
	cam.near = 0.05
	var b := W.walker(root, Vector3(-20.5, 0.02, -9.2), 0.35, 1.9, 45.0, 0.5)
	var st := {"ey": GEYE, "lk": Vector3(1, -0.42, 0)}
	var dt := 1.0 / 60.0
	var coyote := 0.0
	var buf := 0.0
	var jumped := false
	_cap("1 of 4   Side stairs: fixed", "Jump onto the step: the game's jump (7 m/s, gravity 18) lifts the feet 1.36 m. The step is 1.0 m; the door sill is 2.96 m, well clear of the sand.")
	var t := 0.0
	while t < 2.6:
		var was := b.is_on_floor()
		var go := Vector3(1, 0, 0) if b.global_position.x < -14.55 else Vector3.ZERO
		var acc: float = GT.ground if was else GT.air
		b.velocity.x = move_toward(b.velocity.x, go.x * GT.walk, acc * dt)
		b.velocity.z = move_toward(b.velocity.z, 0.0, acc * dt)
		coyote = 0.10 if was else maxf(0.0, coyote - dt)
		if not jumped and b.global_position.x + 0.35 >= -15.45 - 0.7:
			buf = 0.14; jumped = true
		else: buf = maxf(0.0, buf - dt)
		if was: b.velocity.y = 0.0
		else: b.velocity.y -= GT.gravity * dt
		if buf > 0.0 and coyote > 0.0:
			b.velocity.y = GT.jump; buf = 0.0; coyote = 0.0
		b.move_and_slide()
		_eye_follow(b, Vector3(1, -0.42, 0) if t < 1.7 else Vector3(0.15, 0.2, -1), dt, st)
		t_note.text = "height %.2f m" % b.global_position.y
		await physics_frame
		t += dt
	print("CLIP side: after the jump the body stands at ", b.global_position, " on floor ", b.is_on_floor())
	# then up the stair, through the side door, through the lock and up into the bay (a route from the navigation mesh)
	var pts = JSON.parse_string(FileAccess.open(String(a["tour"]), FileAccess.READ).get_as_text())
	var path := PackedVector3Array()
	for q in pts: path.append(Vector3(q[0], q[1], q[2]))
	_cap("1 of 4   Side stairs: fixed", "Up the stair, through the side door into the lock, up the lock stair and into the bay.")
	var i := 1
	t = 0.0
	var best := 1e9
	var stall := 0.0
	while t < 16.0 and i < path.size():
		var tgt := path[i]
		var d := tgt - b.global_position
		d.y = 0
		if d.length() < 0.25:
			i += 1; best = 1e9; stall = 0.0
			continue
		var v := d.normalized() * 3.0
		if stall > 0.4:
			var side := Vector3(-v.z, 0, v.x) * (1.0 if int(stall / 0.4) % 2 == 1 else -1.0)
			v = (v + side * 0.8).normalized() * 3.0
		b.velocity = Vector3(v.x, (b.velocity.y - GT.gravity * dt) if not b.is_on_floor() else 0.0, v.z)
		b.move_and_slide()
		var rem := Vector2(tgt.x - b.global_position.x, tgt.z - b.global_position.z).length()
		if rem < best - 0.02:
			best = rem; stall = 0.0
		else: stall += dt
		if stall > 2.5: break
		var ah := _ahead(path, i, b.global_position, 3.0)
		var want := ah - b.global_position
		var flat := Vector2(want.x, want.z).length()
		var lk: Vector3 = Vector3(want.x, clampf(want.y * 0.4, -0.6, 0.6) - 0.08 * flat, want.z) if flat > 0.2 else (st.lk as Vector3)
		_eye_follow(b, lk, dt, st)
		t_note.text = "height %.2f m" % b.global_position.y
		await physics_frame
		t += dt
	print("CLIP side: route ", i, " of ", path.size(), " points, at ", b.global_position)
	for f in 30: await process_frame

func _fold() -> void:
	m.ramps_down(false); m.snap()
	env.ambient_light_energy = 0.5
	cam.fov = 42
	var eye := Vector3(-24.0, 10.0, -63.0)
	var at := Vector3(0.0, 6.5, -29.0)
	cam.global_position = eye
	cam.look_at(at)
	_cap("2 of 4   Rear bay doors: fold flush", "Closed for travel: the outer plate stands in the mouth, flush with the stern face (measured 0.0 cm proud). The other two fold in behind it.")
	for f in 60: await process_frame
	m.ramps_down(true)
	var t := 0.0
	var line := ""
	while t < 16.0:
		var k := clampf(t / 16.0, 0.0, 1.0)
		cam.global_position = eye.lerp(Vector3(-30.0, 8.0, -58.0), smoothstep(0.0, 1.0, k))
		cam.look_at(at.lerp(Vector3(0.0, 4.0, -33.0), smoothstep(0.0, 1.0, k)))
		var A: float = m.value["RAMP_STERN"]
		var Bv: float = m.value["RAMP_STERN_B"]
		var Cv: float = m.value["RAMP_STERN_C"]
		if absf(Bv - m.pose("RAMP_STERN_B", "travel")) < 1e-3 and not m._at("RAMP_STERN", "level"): line = "Plate A swings out to level, carrying B and C folded on it."
		elif not m._at("RAMP_STERN_B", "down"): line = "B unfolds over the top, clear of the ground."
		elif not m._at("RAMP_STERN_C", "down"): line = "C (with the toe) unfolds under B's tip. Lowest point while folding: 0.98 m."
		elif not m._at("RAMP_STERN", "down"): line = "Then the whole ramp tilts down onto the sand."
		else: line = "Down: a 15 degree ramp, 9.75 m drive lane. Up to a Rhino drives through, as before."
		_cap("2 of 4   Rear bay doors: fold flush", line)
		await process_frame
		t += 1.0 / 30.0

func _bridge() -> void:
	m.ramps_down(true); m.snap()
	env.ambient_light_energy = 0.32
	cam.fov = 74
	cam.near = 0.05
	var eye := Vector3(-1.2, 27.1 + GEYE, 0.6)
	_cap("3 of 4   Bridge windows", "Glass you can see through, all round. Sill 0.66 m above the floor, head 2.05 m.")
	var T := 11.0
	var t := 0.0
	while t < T:
		var k := t / T
		var yaw := deg_to_rad(lerpf(10.0, -95.0, smoothstep(0.0, 0.55, k)))
		var pitch := deg_to_rad(lerpf(-6.0, -40.0, smoothstep(0.5, 0.85, k)))
		var p := eye.lerp(Vector3(-3.6, 27.1 + GEYE, -0.3), smoothstep(0.45, 0.8, k))
		cam.global_position = p
		cam.look_at(p + Vector3(sin(yaw) * cos(pitch), sin(pitch), cos(yaw) * cos(pitch)))
		if k > 0.5: _cap("3 of 4   Bridge windows", "Step up to the glass and look down: 54 to 66 degrees through every pane. You see the walk-round, the decks below and the sand beyond.")
		await process_frame
		t += 1.0 / 30.0

func _lights() -> void:
	m.ramps_down(true); m.snap()
	env.ambient_light_energy = 0.18
	sun.light_energy = 1.15
	cam.fov = 70
	cam.near = 0.05
	# deck A aft passage, walking forward
	var pts = JSON.parse_string(FileAccess.open(String(a.get("tour2", "")), FileAccess.READ).get_as_text())
	var p0 := Vector3(pts[0][0], pts[0][1], pts[0][2])
	var p1 := Vector3(pts[pts.size() - 1][0], pts[pts.size() - 1][1], pts[pts.size() - 1][2])
	_cap("4 of 4   Lights inside", "113 lights: ceiling spots in passages, lamps in rooms, flood spots in the bay. No shadows from them, and only the nearest 24 are on.")
	var t := 0.0
	while t < 5.0:
		var q := p0.lerp(p1, t / 5.0)
		cam.global_position = q + Vector3(0, GEYE, 0)
		cam.look_at(cam.global_position + Vector3(0, -0.12, 1))
		await process_frame
		t += 1.0 / 30.0
	# control centre: the same view with the lights off, then on
	cam.global_position = Vector3(0.8, 24.95, -7.2)
	cam.look_at(Vector3(-3.5, 24.0, 1.5))
	m.light_on = false
	_cap("4 of 4   Lights inside", "Control centre, deck C. Lights off: what the last greybox had (sun and sky only).")
	for f in 60: await process_frame
	m.light_on = true
	_cap("4 of 4   Lights inside", "Lights on. Each light only lights the inside pieces of its own deck, so no piece meets more than 8.")
	for f in 75: await process_frame
	# the bay
	_cap("4 of 4   Lights inside", "Repair bay: ten flood spots under the crane rails.")
	t = 0.0
	while t < 4.5:
		var k := smoothstep(0.0, 1.0, t / 4.5)
		cam.global_position = Vector3(6.5, 6.4, -24.0).lerp(Vector3(5.0, 6.0, -14.0), k)
		cam.look_at(Vector3(0.0, 6.0, 2.0))
		await process_frame
		t += 1.0 / 30.0

# ---------------------------------------------------------------- GB3 (change round 2): tag=before (GB2 assets) | after
func _tag() -> String:
	return "BEFORE (last round)" if String(a.get("tag", "after")) == "before" else "NOW"

func _g3bridge() -> void:
	m.ramps_down(true); m.snap()
	env.ambient_light_energy = 0.32
	cam.fov = 70
	cam.near = 0.05
	m.pick_lights(Vector3(0, 28.8, 1.0), true)
	var before := String(a.get("tag", "after")) == "before"
	var T := 7.0 if before else 11.0
	var eye := Vector3(0.0, 27.1 + GEYE, 0.9)
	_cap("1 of 3   Bridge windows: %s" % _tag(), "Last round: window posts tapered to a point at the corners." if before else "Every post the same width top to bottom (10 to 19 cm). Corner posts follow the corner. No slivers left (measured).")
	var t := 0.0
	while t < T:
		var k := smoothstep(0.0, 1.0, t / T)
		var yaw := deg_to_rad(lerpf(105.0, -150.0, k))
		var pitch := deg_to_rad(-8.0)
		cam.global_position = eye
		cam.look_at(eye + Vector3(sin(yaw) * cos(pitch), sin(pitch), cos(yaw) * cos(pitch)))
		await process_frame
		t += 1.0 / 30.0
	if not before:
		_cap("1 of 3   Bridge windows: %s" % _tag(), "From the walk-round outside: the same posts, the roof now meets the walls' outer edge (no 2 cm ledge).")
		await _orbit(Vector3(0.0, 28.2, 1.4), 40.0, 150.0, 9.5, 8.0, 1.2, 0.6, 6.0)

func _g3door() -> void:
	m.ramps_down(true); m.snap()
	env.ambient_light_energy = 0.45
	cam.fov = 50
	cam.near = 0.05
	var before := String(a.get("tag", "after")) == "before"
	_cap("2 of 3   Side door: %s" % _tag(), "Last round: a 5 cm see-through slit and a thin wedge left of the door, where the lock met the track pod." if before else "The lock's outer wall now lies on the pod's own planes: one face from the door up into the pod. No slit, no wedge (measured: 0 of 11,408 sight lines get through).")
	await _orbit(Vector3(-13.9, 4.3, -13.6), 218.0, 150.0, 5.6, 4.6, -0.6, 0.8, 7.0 if before else 9.0)

func _g3jump() -> void:
	m.ramps_down(true); m.snap()
	env.ambient_light_energy = 0.45
	cam.fov = 52
	cam.near = 0.05
	var pts = JSON.parse_string(FileAccess.open(String(a["tour"]), FileAccess.READ).get_as_text())
	var path := PackedVector3Array()
	for q in pts["path_up_S"]: path.append(Vector3(q[0], q[1], q[2]))
	var lk: NavigationLink3D = null
	for l in m.links:
		if String(l.get_meta("label")).find("lock S") >= 0: lk = l
	var la := lk.global_transform * lk.start_position
	var lb := lk.global_transform * lk.end_position
	var b := W.walker(root, path[0] + Vector3(0, 0.05, 0), 0.35, 1.9, 45.0, 0.5)
	var mi := MeshInstance3D.new()
	var cm := CapsuleMesh.new()
	cm.radius = 0.35
	cm.height = 1.9
	mi.mesh = cm
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.95, 0.45, 0.1)
	mi.material_override = mat
	mi.position.y = 0.95
	b.add_child(mi)
	var dt := 1.0 / 30.0
	_cap("3 of 3   AI: jump link onto the step", "A navigation link on each side step: AI routes from the sand into the squad lock run over it (15.6 m) and play the game's jump (7 m/s, gravity 18) as a scripted arc.")
	var i := 1
	var t := 0.0
	cam.fov = 62
	var look := Vector3(-15.6, 1.5, -9.4)
	cam.global_position = Vector3(-23.8, 1.7, -11.8)
	cam.look_at(look)
	for f in 30: await process_frame
	while t < 14.0 and i < path.size():
		var cpos := Vector3(-23.8, 1.7, -11.8).lerp(Vector3(-22.6, 2.4, -12.4), smoothstep(0.0, 1.0, t / 6.0))
		cam.global_position = cpos
		cam.look_at(look)
		var tgt := path[i]
		var d := tgt - b.global_position
		var dyy := d.y
		d.y = 0
		if Vector2(b.global_position.x - la.x, b.global_position.z - la.z).length() < 0.35 and tgt.distance_to(lb) < 0.6:
			var j: Dictionary = MG.jump_arc(la, lb)
			var tt := 0.0
			b.global_position = la
			while tt < float(j.t):
				tt = minf(tt + dt, float(j.t))
				b.global_position = MG.arc_at(la, lb, tt)
				t_note.text = "jump: feet %.2f m (step 1.00 m, apex 1.36 m)" % b.global_position.y
				await process_frame
				t += dt
			i += 1
			continue
		if d.length() < 0.25:
			i += 1
			continue
		var v := d.normalized() * 4.5
		b.velocity = Vector3(v.x, (b.velocity.y - 18.0 * dt) if not b.is_on_floor() else -0.5, v.z)
		b.move_and_slide()
		if t_note.text.begins_with("jump") and b.is_on_floor(): t_note.text = "on the step: up the stair to the side door"
		await process_frame
		t += dt
	print("CLIP g3jump: route ", i, " of ", path.size(), " at ", b.global_position)
	t_note.text = "in the squad lock (route 15.6 m)"
	_cap("3 of 3   AI: jump link onto the step", "Both sides, both ways (down off the step: 0.9 s arc). Note: the game's own squads use their floor maps, not this navigation; they need a Mammoth floor bake first.")
	for f in 120: await process_frame
