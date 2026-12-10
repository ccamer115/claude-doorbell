## V68 VEHSMOKE (vehsmoke_v68): drawn damage smoke for vehicles in place of the V58 stand-in stamps. Costa 10 Dec 2026 (V68_2 play): "the repetitive pattern ... way too thick,
## so it blocks your view". The one reader of data/v68/vehsmoke.json. Env REACH_VEHSMOKE_V68=on|off wins; default OFF = V68 exactly (the hooks fall through to the old stamp).
## One MultiMesh of camera-facing cards; the shape of each puff is drawn by the shader from a noise texture with the puff's own seed (no picture, so no two alike), it erodes into
## wisps as it ages, leans with the wind, thins near the camera and opens around the aim point of the vehicle the player sits in. Looks only: own RNG, no game state touched.
## Fiction: a video game.
extends Node3D

const PATH := "res://data/v68/vehsmoke.json"
const CAP := 768
static var _d: Dictionary = {}
static var _loaded := false
static var _flag_cached := -1
static var override: Dictionary = {}
static var inst = null
static var counters := {"calls": 0, "puffs": 0, "dropped": 0, "peak": 0, "alpha_max": 0.0, "size_max": 0.0, "near_min_alpha": 1.0, "own_cut": 0, "flames": 0}
static var control := ""   ## gauge reds only: "samey" (no variation), "thick" (old density), "front" (old place), "noview" (no camera rules), "fire25" (old fire line)

var game
var mm: MultiMesh
var puffs: Array = []
var mm_fire: MultiMesh
var flames: Array = []
const FIRE_CAP := 192
var acc: Dictionary = {}
var rng := RandomNumberGenerator.new()
var clock := 0.0
var warm := 4


static func _load() -> void:
	if _loaded:
		return
	_loaded = true
	var f := FileAccess.open(PATH, FileAccess.READ)
	if f == null:
		return
	var d = JSON.parse_string(f.get_as_text())
	if d is Dictionary:
		_d = d


static func on() -> bool:
	if override.has("vehsmoke_v68"):
		return bool(override["vehsmoke_v68"])
	if _flag_cached >= 0:
		return _flag_cached == 1
	var env := OS.get_environment("REACH_VEHSMOKE_V68").to_lower()
	var v := false
	if env in ["on", "1", "true"]:
		v = true
	elif env in ["off", "0", "false"]:
		v = false
	else:
		_load()
		v = bool((_d.get("flags", {}) as Dictionary).get("vehsmoke_v68", false))
	_flag_cached = 1 if v else 0
	return v


static func cfg(key: String, dflt = 0.0):
	_load()
	return (_d.get("values", {}) as Dictionary).get(key, dflt)


## Size factor for a vehicle: 1 at the Bull's half size (the approved look), smaller on jeeps and quads, bigger on the Tortoise.
static func scale_for(half: float) -> float:
	return clampf(half / maxf(0.1, float(cfg("scale_ref_half", 6.13))), float(cfg("scale_min", 0.35)), float(cfg("scale_max", 2.2)))


static func _state(i: int) -> Dictionary:
	return (cfg("states", {}) as Dictionary).get(str(clampi(i, 0, 3)), {})


static func mgr(g):
	if inst != null and is_instance_valid(inst):
		return inst
	if g == null or g.get("fx") == null or not (g.fx is Node):
		return null
	inst = new()
	inst.game = g
	inst.name = "VehSmokeV68"
	(g.fx as Node).add_child(inst)
	return inst


## From effects.gd setup(): the batch, its noise and its shader exist (and draw once, near-invisible) as the world appears, not at the first damaged vehicle.
static func prewarm(g) -> void:
	if on():
		mgr(g)


static func _row_place(v) -> Dictionary:
	var pl: Dictionary = cfg("place", {})
	var rid := ""
	if v.get("row") is Dictionary:
		rid = String((v.row as Dictionary).get("id", ""))
	return pl.get(rid, pl.get("_default", {}))


static func _pt(v, half: float, base: Vector3, o: Dictionary) -> Vector3:
	var b: Basis = (v as Node3D).global_basis
	return base + b.z * (half * float(o.get("back", 0.3))) + b.y * (half * float(o.get("up", 0.0))) + b.x * (half * float(o.get("side", 0.0)))


## Where a damaged ground vehicle burns from: its fire point (data place table). old = the V58 point (front third), returned when off, for a wreck, or by the "front" red.
static func place(v, half: float, base: Vector3, old: Vector3, is_wreck: bool) -> Vector3:
	if not on() or is_wreck or control == "front":
		return old
	var rp: Dictionary = _row_place(v)
	var fs = rp.get("fires", [])
	if fs is Array and not (fs as Array).is_empty():   # several flame points: each call picks one (looks only: the module's own RNG)
		var i := 0
		if inst != null and is_instance_valid(inst):
			i = inst.rng.randi() % (fs as Array).size()
		return _pt(v, half, base, (fs as Array)[i])
	return _pt(v, half, base, rp.get("fire", {}))


## The smoke points of a damaged ground vehicle (its vents), world space.
static func vents(v, half: float, base: Vector3) -> Array:
	var out: Array = []
	for o in (_row_place(v).get("vents", []) as Array):
		if o is Dictionary:
			out.append(_pt(v, half, base, o))
	if out.is_empty():
		out.append(base)
	return out


## A damaged ground vehicle or its wreck (vehdmg_v58 _fx_tick). state 0 smoke, 1 burn, 2 wreck burning, 3 wreck smoulder. every = the caller's time between calls.
## true = handled (the caller skips its stamp).
static func ground(g, v, state: int, every: float, half: float, base: Vector3) -> bool:
	if not on():
		return false
	var m = mgr(g)
	if m == null:
		return false
	var ats: Array = [base]
	var spread := half * float(cfg("wreck_spread", 0.2))
	if state < 2:
		spread = half * float(cfg("spread", 0.06))
		if control == "front":
			ats = [base + Vector3.UP * (half * 0.25) - (v as Node3D).global_basis.z * (half * 0.35)]
			spread = 0.0
		else:
			ats = vents(v, half, base)
	var vel := Vector3.ZERO
	if v is RigidBody3D:
		vel = (v as RigidBody3D).linear_velocity
	m._feed(int(v.get_instance_id()), ats, half, state, every, vel, spread)
	return true


## The share of hit points under which a vehicle burns: the json's fire_below (0.2) while on; old (the V58 0.25) when off.
static func fire_below(old: float) -> float:
	if not on() or control == "fire25":
		return old
	return float(cfg("fire_below", 0.2))


## A small drawn fire at the smoke's spot. state 1 = a burning vehicle (small), 2 = a burning wreck or craft (wreck_scale bigger). true = handled (the caller skips its stamp).
static func fire(g, key: int, at: Vector3, half: float, state: int, every: float, vel := Vector3.ZERO) -> bool:
	if not on():
		return false
	var m = mgr(g)
	if m == null:
		return false
	m._feed_fire(key, at, half, state, every, vel)
	return true


## Anything else that smokes (a disabled craft, a craft wreck: crash mgr). key = any stable int for the source.
static func puff(g, key: int, at: Vector3, half: float, state: int, every: float, vel := Vector3.ZERO) -> bool:
	if not on():
		return false
	var m = mgr(g)
	if m == null:
		return false
	m._feed(key, [at], half, state, every, vel, half * float(cfg("wreck_spread", 0.2)) * (0.4 if state < 2 else 1.0))
	return true


func _ready() -> void:
	rng.seed = 0x5EED68
	var quad := QuadMesh.new()
	quad.size = Vector2(1, 1)
	mm = MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.use_custom_data = true
	mm.mesh = quad
	mm.instance_count = CAP
	mm.visible_instance_count = 0
	var node := MultiMeshInstance3D.new()
	node.multimesh = mm
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	node.custom_aabb = AABB(Vector3(-8000, -6000, -8000), Vector3(16000, 12000, 16000))
	var mat := ShaderMaterial.new()
	mat.shader = _shader()
	mat.set_shader_parameter("noise_tex", _noise())
	node.material_override = mat
	add_child(node)
	var q2 := QuadMesh.new()
	q2.size = Vector2(1, 1)
	mm_fire = MultiMesh.new()
	mm_fire.transform_format = MultiMesh.TRANSFORM_3D
	mm_fire.use_colors = true
	mm_fire.use_custom_data = true
	mm_fire.mesh = q2
	mm_fire.instance_count = FIRE_CAP
	mm_fire.visible_instance_count = 0
	var n2 := MultiMeshInstance3D.new()
	n2.multimesh = mm_fire
	n2.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	n2.custom_aabb = node.custom_aabb
	var m2 := ShaderMaterial.new()
	m2.shader = _fire_shader()
	m2.set_shader_parameter("noise_tex", mat.get_shader_parameter("noise_tex"))
	m2.render_priority = 1
	n2.material_override = m2
	add_child(n2)


static func _noise() -> ImageTexture:
	var n := FastNoiseLite.new()
	n.seed = 6810
	n.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	n.frequency = 0.022
	n.fractal_type = FastNoiseLite.FRACTAL_FBM
	n.fractal_octaves = 4
	n.fractal_gain = 0.55
	var img: Image = n.get_seamless_image(256, 256)
	img.generate_mipmaps()
	return ImageTexture.create_from_image(img)


static func _shader() -> Shader:
	var sh := Shader.new()
	sh.code = """shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, blend_mix;
uniform sampler2D noise_tex : filter_linear_mipmap, repeat_enable;
uniform sampler2D vs_depth : hint_depth_texture, filter_nearest;
varying vec4 cd;
varying float vs_soft;
varying float vs_top;
float vs_scene_z(vec2 suv, mat4 inv_proj) {
	float d = texture(vs_depth, suv).r;
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
	vec3 ndc = vec3(suv, d) * 2.0 - 1.0;
#else
	vec3 ndc = vec3(suv * 2.0 - 1.0, d);
#endif
	vec4 vw = inv_proj * vec4(ndc, 1.0);
	return -vw.z / vw.w;
}
void vertex() {
	cd = INSTANCE_CUSTOM;
	vec3 off = (MODEL_MATRIX * vec4(VERTEX, 0.0)).xyz;
	float sz = max(length(MODEL_MATRIX[1].xyz), 0.001);
	vs_top = off.y / sz;
	vs_soft = clamp(sz * 0.15, 0.05, 0.8);
}
void fragment() {
	vec2 c = UV - 0.5;
	float r = length(c) * 2.0;
	float age = cd.z;
	vec2 nuv = UV * 0.34 + cd.xy;
	float n1 = texture(noise_tex, nuv + vec2(0.0, age * 0.1)).r;
	float n2 = texture(noise_tex, nuv * 2.3 + cd.yx * 1.7 + vec2(age * 0.07, 0.0)).r;
	float n = n1 * 0.78 + n2 * 0.22;
	float rr = r + (n1 - 0.5) * 0.9;
	float body = 1.0 - smoothstep(0.15, 0.95, rr);
	float erode = mix(0.1, 0.52, age * age);
	float a = body * smoothstep(erode - 0.3, erode + 0.3, n + body * 0.4);
	a *= 1.0 - smoothstep(0.8, 1.0, r);
	float lit = mix(0.8, 1.14, n2) * (1.0 + 0.26 * clamp(vs_top + (n1 - 0.5) * 0.5, -0.5, 0.5));
	float pf = clamp((vs_scene_z(SCREEN_UV, INV_PROJECTION_MATRIX) - (-VERTEX.z)) / vs_soft, 0.0, 1.0);
	ALBEDO = COLOR.rgb * lit;
	ALPHA = a * COLOR.a * pf;
}
"""
	return sh


static func _fire_shader() -> Shader:
	var sh := Shader.new()
	sh.code = """shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, blend_add;
uniform sampler2D noise_tex : filter_linear_mipmap, repeat_enable;
varying vec4 cd;
void vertex() { cd = INSTANCE_CUSTOM; }
void fragment() {
	float y = 1.0 - UV.y;
	float n = texture(noise_tex, vec2(UV.x * 0.5, UV.y * 0.35) + cd.xy + vec2(0.0, cd.z * 0.6)).r;
	float w = mix(0.5, 0.1, y);
	float x = abs(UV.x - 0.5 + (n - 0.5) * 0.4 * y);
	float a = (1.0 - smoothstep(w * 0.35, w, x)) * smoothstep(0.0, 0.1, y) * (1.0 - smoothstep(0.5, 1.0, y + (n - 0.5) * 0.6));
	float core = 1.0 - smoothstep(0.0, w * 0.6, x);
	ALBEDO = COLOR.rgb * (0.6 + 0.9 * core);
	ALPHA = a * COLOR.a;
}
"""
	return sh


func _feed_fire(key: int, at: Vector3, half: float, state: int, every: float, carrier_vel: Vector3) -> void:
	var F: Dictionary = cfg("fire", {})
	var cam: Camera3D = get_viewport().get_camera_3d() if is_inside_tree() else null
	if cam != null and cam.global_position.distance_to(at) > float(cfg("far_off_m", 700.0)):
		return
	var k2 := key ^ 0x5555
	var a := float(acc.get(k2, rng.randf())) + float(F.get("rate", 16.0)) * every
	var sc := (float(F.get("wreck_scale", 1.7)) if state >= 2 else 1.0) * scale_for(half)
	var spread := clampf(half * 0.05, 0.15, 0.45) * sc
	while a >= 1.0:
		a -= 1.0
		if flames.size() >= FIRE_CAP:
			flames.pop_front()
		var life := _r(F.get("life"), 0.3, 0.6)
		flames.append({"p": at + Vector3(rng.randf_range(-1, 1), 0.0, rng.randf_range(-1, 1)) * spread, "v": Vector3.UP * _r(F.get("rise"), 2.2, 3.6) * sqrt(sc) + carrier_vel * float(F.get("inherit", 0.9)),
			"life": life, "left": life, "s0": _r(F.get("size"), 0.5, 0.9) * sc, "seed": Vector2(rng.randf(), rng.randf()), "tilt": rng.randf_range(-0.25, 0.25), "flip": 1.0 if rng.randf() < 0.5 else -1.0,
			"alpha": float(F.get("alpha", 0.9)) * rng.randf_range(0.7, 1.0), "at0": at})
		counters.flames += 1
	acc[k2] = a


func _r(pair, dflt_a: float, dflt_b: float) -> float:
	if pair is Array and (pair as Array).size() >= 2:
		return rng.randf_range(float(pair[0]), float(pair[1]))
	return rng.randf_range(dflt_a, dflt_b)


func _col(a, dflt: Color) -> Color:
	if a is Array and (a as Array).size() >= 3:
		return Color(float(a[0]), float(a[1]), float(a[2]))
	return dflt


func _feed(key: int, ats: Array, half: float, state: int, every: float, carrier_vel: Vector3, spread: float) -> void:
	counters.calls += 1
	var at: Vector3 = ats[0]
	var S: Dictionary = _state(state)
	var rate := float(S.get("rate", 5.0))
	var cam: Camera3D = get_viewport().get_camera_3d() if is_inside_tree() else null
	if cam != null:
		var d := cam.global_position.distance_to(at)
		if d > float(cfg("far_off_m", 700.0)):
			return
		if d > float(cfg("far_half_m", 250.0)):
			rate *= 0.5
	var ph := float(key % 977) * 0.37
	var gust := 0.4 + 1.2 * (0.5 + 0.5 * sin(clock * 1.9 + ph) * sin(clock * 0.71 + ph * 2.1))
	if control == "samey":
		gust = 1.0
	if control == "thick":
		rate = 1.0 / maxf(0.01, every)
		gust = 1.0
	var a := float(acc.get(key, rng.randf())) + rate * every * gust
	while a >= 1.0:
		a -= 1.0
		var vi := rng.randi() % ats.size()
		_spawn(key, ats[vi], half, state, S, carrier_vel, spread, vi)
	if acc.size() > 400:
		acc.clear()
	acc[key] = a


func _spawn(key: int, at: Vector3, half: float, state: int, S: Dictionary, carrier_vel: Vector3, spread: float, vent := 0) -> void:
	if puffs.size() >= CAP:
		puffs.pop_front()
		counters.dropped += 1
	var m: Array = S.get("size0_m", [0.4, 1.2])
	var k := scale_for(half)
	m = [float(m[0]) * k, float(m[1]) * k]
	var size0 := clampf(half * float(S.get("size0", 0.12)), float(m[0]), float(m[1])) * rng.randf_range(0.7, 1.35)
	var grow := _r(S.get("grow"), 2.0, 2.8)
	var life := _r(S.get("life"), 1.8, 2.6)
	var rise := _r(S.get("rise"), 1.4, 2.2)
	var alpha := float(S.get("alpha", 0.2)) * rng.randf_range(0.65, 1.0)
	var size_max := float(S.get("size_max_m", 3.0)) * k
	var ang := rng.randf() * TAU
	var spin := rng.randf_range(0.25, 0.9) * (1.0 if rng.randf() < 0.5 else -1.0)
	var flip := 1.0 if rng.randf() < 0.5 else -1.0
	var bright := rng.randf_range(0.86, 1.12)
	var jit := Vector3(rng.randf_range(-1, 1), rng.randf_range(-0.3, 0.3), rng.randf_range(-1, 1)) * spread
	var side := Vector3(rng.randf_range(-1, 1), 0.0, rng.randf_range(-1, 1)) * 0.45
	if control == "samey":
		size0 = clampf(half * float(S.get("size0", 0.12)), float(m[0]), float(m[1])); grow = 2.4; life = 2.2; rise = 1.8; alpha = float(S.get("alpha", 0.2))
		ang = 0.0; spin = 0.0; flip = 1.0; bright = 1.0; jit = Vector3.ZERO; side = Vector3.ZERO
	if control == "thick":
		size0 = 0.9 * half * (1.0 if state >= 1 else 0.6); grow = 2.2; alpha = 0.5; size_max = 1000.0; life = 2.6
	var seed2 := Vector2(rng.randf(), rng.randf()) if control != "samey" else Vector2(0.3, 0.6)
	puffs.append({"p": at + jit, "v": Vector3.UP * rise + side + carrier_vel * float(cfg("inherit", 0.2)), "life": life, "left": life, "s0": size0, "grow": grow, "smax": size_max,
		"ang": ang, "spin": spin, "flip": flip, "seed": seed2, "c0": _col(S.get("col0"), Color(0.4, 0.4, 0.4)) * bright, "c1": _col(S.get("col1"), Color(0.6, 0.6, 0.6)) * bright,
		"alpha": alpha, "key": key, "vent": vent, "ph": rng.randf() * TAU, "heat": 1.0 if state == 1 or state == 2 else 0.0})
	counters.puffs += 1
	counters.peak = maxi(int(counters.peak), puffs.size())


func _paused() -> bool:
	return game != null and is_instance_valid(game) and bool(game.get("paused"))


func _process(dt: float) -> void:
	var cam: Camera3D = get_viewport().get_camera_3d()
	if cam == null or mm == null:
		return
	if not _paused():
		clock += dt
		var wa: Array = cfg("wind", [1.6, 0.0, 0.7])
		var target := Vector3(float(wa[0]), float(wa[1]), float(wa[2])) + Vector3.UP * float(cfg("buoy", 0.6))
		var k := 1.0 - exp(-float(cfg("drag", 1.1)) * dt)
		var wob := float(cfg("wobble", 0.55))
		for i in range(puffs.size() - 1, -1, -1):
			var pf: Dictionary = puffs[i]
			pf.left = float(pf.left) - dt
			if float(pf.left) <= 0.0:
				puffs.remove_at(i)
				continue
			var vel: Vector3 = (pf.v as Vector3).lerp(target, k)
			pf.v = vel
			var ph: float = float(pf.ph)
			pf.p = (pf.p as Vector3) + (vel + Vector3(sin(ph + clock * 1.3), 0.0, cos(ph * 1.7 + clock * 1.1)) * wob) * dt
	var own_key := -1
	if game != null and is_instance_valid(game):
		var pos = game.get("possession")
		if pos != null and pos.get("seat") != null and is_instance_valid(pos.seat):
			own_key = int(pos.seat.get_instance_id())
	var view := control != "noview"
	var near0 := float(cfg("near0", 1.5))
	var near1 := float(cfg("near1", 8.0))
	var own_alpha := float(cfg("own_alpha", 0.6))
	var own_min := float(cfg("own_centre_min", 0.25))
	var cone_in := float(cfg("cone_in", 0.99))
	var cone_out := float(cfg("cone_out", 0.94))
	var cb: Basis = cam.global_basis
	var cp: Vector3 = cam.global_position
	var fwd: Vector3 = -cb.z
	var n := 0
	var a_max := 0.0
	for pf in puffs:
		if n >= CAP:
			break
		var u: float = clampf(1.0 - float(pf.left) / float(pf.life), 0.0, 1.0)
		var size: float = minf(float(pf.s0) * lerpf(1.0, float(pf.grow), pow(u, 0.7)), float(pf.smax))
		var a: float = float(pf.alpha) * smoothstep(0.0, 0.12, u) * pow(1.0 - u, 1.3)
		var p: Vector3 = pf.p
		if view:
			var to: Vector3 = p - cp
			var d: float = to.length()
			var nf: float = smoothstep(near0 + size * 0.5, near1 + size * 0.5, d)
			a *= nf
			if d < near0 + size * 0.5 + 0.5:
				counters.near_min_alpha = minf(float(counters.near_min_alpha), a)
			if int(pf.key) == own_key and d > 0.01:
				counters.own_cut += 1
				a *= own_alpha * lerpf(own_min, 1.0, clampf((cone_in - fwd.dot(to / d)) / maxf(0.001, cone_in - cone_out), 0.0, 1.0))
		a_max = maxf(a_max, a)
		counters.size_max = maxf(float(counters.size_max), size)
		var basis: Basis = (cb * Basis(Vector3.BACK, float(pf.ang) + float(pf.spin) * u)).scaled_local(Vector3(size * float(pf.flip), size, size))
		var c: Color = (pf.c0 as Color).lerp(pf.c1, u)
		c.a = a
		mm.set_instance_transform(n, Transform3D(basis, p))
		mm.set_instance_color(n, c)
		mm.set_instance_custom_data(n, Color(pf.seed.x, pf.seed.y, u, float(pf.heat)))
		n += 1
	counters.alpha_max = maxf(float(counters.alpha_max), a_max)
	if n == 0 and warm > 0:
		warm -= 1
		mm.set_instance_transform(0, Transform3D(cb.scaled_local(Vector3(0.05, 0.05, 0.05)), cp + fwd * 2.0))
		mm.set_instance_color(0, Color(0.5, 0.5, 0.5, 0.004))
		mm.set_instance_custom_data(0, Color(0.1, 0.2, 0.5, 0.0))
		n = 1
	mm.visible_instance_count = n
	var fdt := 0.0 if _paused() else dt
	var fn := 0
	for i in range(flames.size() - 1, -1, -1):
		var fl: Dictionary = flames[i]
		fl.left = float(fl.left) - fdt
		if float(fl.left) <= 0.0:
			flames.remove_at(i)
			continue
		fl.p = (fl.p as Vector3) + (fl.v as Vector3) * fdt
	for fl in flames:
		var u: float = clampf(1.0 - float(fl.left) / float(fl.life), 0.0, 1.0)
		var w: float = float(fl.s0) * lerpf(0.75, 1.2, u)
		var fa: float = float(fl.alpha) * smoothstep(0.0, 0.1, u) * pow(1.0 - u, 1.2)
		var fp: Vector3 = fl.p
		if view:
			fa *= smoothstep(near0, near1, cp.distance_to(fp))
		var fb: Basis = (cb * Basis(Vector3.BACK, float(fl.tilt))).scaled_local(Vector3(w * float(fl.flip), w * 1.7, w))
		var fc: Color = Color(1.0, 0.82, 0.42).lerp(Color(1.0, 0.33, 0.07), u)
		fc.a = fa
		mm_fire.set_instance_transform(fn, Transform3D(fb, fp + Vector3.UP * (w * 0.6)))
		mm_fire.set_instance_color(fn, fc)
		mm_fire.set_instance_custom_data(fn, Color(fl.seed.x, fl.seed.y, u, 0.0))
		fn += 1
	mm_fire.visible_instance_count = fn
