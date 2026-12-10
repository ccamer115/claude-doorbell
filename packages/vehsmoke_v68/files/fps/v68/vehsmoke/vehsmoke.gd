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
static var counters := {"calls": 0, "puffs": 0, "dropped": 0, "peak": 0, "alpha_max": 0.0, "size_max": 0.0, "near_min_alpha": 1.0, "own_cut": 0, "flames": 0, "sparks": 0, "look_puffs": 0, "look_flames": 0, "craft_pts": 0}
static var control := ""   ## gauge reds only: "samey" (no variation), "thick" (old density), "front" (old place), "noview" (no camera rules), "fire25" (old fire line), "pointfire" (one fixed flame point, no lean, no sparks), "nomore" (sub-switch ignored)
## v7 sub-switch vehsmoke_more_v68 (env REACH_VEHSMOKE_MORE_V68, OFF = v5.1 exactly): the second table place_more (Amalgam ground vehicles, aircraft by engine socket, options such as
## the Antelope's front cowl) and the per-row "look" (looks.amalgam = a violet plasma leak) and "scale". Nothing below reads place_more, looks or a row's look/scale unless more() is true.
static var _more_cached := -1
static var _row_of: Dictionary = {}    ## source key -> the place row it burns by (its look and scale), kept for the fire call that only has the key
static var _socks: Dictionary = {}     ## craft node id -> its engine socket points, local, dropped onto the hull (found once)
static var _opts: Dictionary = {}
static var _opts_read := false

var game
var mm: MultiMesh
var puffs: Array = []
var mm_fire: MultiMesh
var flames: Array = []
var _cur_lf: Dictionary = {}   ## v7: the look of the fire being fed (set by _feed_fire, read by _add_flame)
const FIRE_CAP := 384
var seats: Dictionary = {}   ## per burning source: its fire tongues (wandering offsets, heat)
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


static func more() -> bool:
	if not on() or control == "nomore":
		return false
	if override.has("vehsmoke_more_v68"):
		return bool(override["vehsmoke_more_v68"])
	if _more_cached >= 0:
		return _more_cached == 1
	var env := OS.get_environment("REACH_VEHSMOKE_MORE_V68").to_lower()
	var v := false
	if env in ["on", "1", "true"]:
		v = true
	elif env in ["off", "0", "false"]:
		v = false
	else:
		_load()
		v = bool((_d.get("flags", {}) as Dictionary).get("vehsmoke_more_v68", false))
	_more_cached = 1 if v else 0
	return v


## The option picked for a row ("" = its plain row): values.more_options, or env REACH_VEHSMOKE_OPT="row=option,row=option" (review pictures). place_more key "<row>:<option>".
static func option(rid: String) -> String:
	if not _opts_read:
		_opts_read = true
		for kv in OS.get_environment("REACH_VEHSMOKE_OPT").split(",", false):
			var a := kv.split("=")
			if a.size() == 2:
				_opts[a[0].strip_edges()] = a[1].strip_edges()
	if _opts.has(rid):
		return String(_opts[rid])
	return String((cfg("more_options", {}) as Dictionary).get(rid, ""))


static func cfg(key: String, dflt = 0.0):
	_load()
	return (_d.get("values", {}) as Dictionary).get(key, dflt)


## Size factor for a vehicle: 1 at the Bull's half size (the approved look), smaller on jeeps and quads, bigger on the Tortoise.
static func scale_for(half: float) -> float:
	return clampf(half / maxf(0.1, float(cfg("scale_ref_half", 6.13))), float(cfg("scale_min", 0.35)), float(cfg("scale_max", 2.2)))


## A row's own size factor ("scale", place_more only: the Titan Beetle is five Bulls long) or the clamp above.
static func _scale(half: float, row: Dictionary) -> float:
	if row.has("scale"):
		return float(row["scale"])
	return scale_for(half)


static func _look(row: Dictionary) -> Dictionary:
	var nm := String(row.get("look", ""))
	if nm == "":
		return {}
	return (cfg("looks", {}) as Dictionary).get(nm, {})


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
	var rid := ""
	if v.get("row") is Dictionary:
		rid = String((v.row as Dictionary).get("id", ""))
	return row_for(rid)


## The place row of a ground vehicle row id: with the sub-switch on, its picked option in place_more, else its place_more row, else (and always when off) the v5.1 place table.
static func row_for(rid: String) -> Dictionary:
	var pl: Dictionary = cfg("place", {})
	if more():
		var pm: Dictionary = cfg("place_more", {})
		var o := option(rid)
		if o != "" and pm.has(rid + ":" + o):
			return pm[rid + ":" + o]
		if pm.has(rid):
			return pm[rid]
	return pl.get(rid, pl.get("_default", {}))


## Costa 10 Dec 19:04Z: "no floating fires". An engine socket is the open end of a nozzle, often in the air behind or under the nacelle. Each point is dropped onto the hull:
## a ray straight down from above it; if it misses the craft's own body, the same a step further toward the nose (the nacelle is ahead of its nozzle). Local point on the hull, or lp.
static func _on_hull(node: Node3D, lp: Vector3) -> Vector3:
	if not node.is_inside_tree() or not (node is CollisionObject3D):
		return lp
	var sp := node.get_world_3d().direct_space_state
	if sp == null:
		return lp
	var b: Basis = node.global_basis
	var p: Vector3 = node.global_transform * lp
	var tall := 8.0
	for sh in (node as CollisionObject3D).get_children():   # a hull taller than the ray (the Leech): the second pass starts above its whole body, so the point lands on the roof over the engine
		if sh is CollisionShape3D:
			tall = maxf(tall, absf(((sh as CollisionShape3D).position).y) * 2.0 + 12.0)
	for step_h in [[0.0, 8.0], [1.0, 8.0], [2.0, 8.0], [3.0, 8.0], [4.5, 8.0], [6.0, 8.0], [8.0, 8.0], [0.0, tall], [3.0, tall], [8.0, tall]]:
		var step: float = step_h[0]
		for side in [0.0, 1.0, -1.0]:
			var o: Vector3 = p - b.z * step + b.x * side * (0.0 if step == 0.0 else 1.0)
			var from: Vector3 = o + Vector3.UP * float(step_h[1])
			var ex: Array = []
			for tries in 6:   # other bodies above or inside (riders, a neighbour's wing): skip them
				var q := PhysicsRayQueryParameters3D.create(from, o + Vector3.DOWN * float(step_h[1]))
				q.exclude = ex
				var hit: Dictionary = sp.intersect_ray(q)
				if hit.is_empty():
					break
				if hit.collider == node:
					return node.global_transform.affine_inverse() * ((hit.position as Vector3) + Vector3.UP * 0.1)
				ex.append(hit.rid)
	return lp


## v6: where a craft (node) or its wreck (the crash manager's entry: node, craft_id) smokes and burns: its engine sockets (the model's FX_THRUST* nodes) and/or the row's own
## points. {"row", "vents", "fires"} in world space; empty lists = no row for this craft (the caller keeps the centre).
static func craft_points(g, src, at: Vector3, half: float) -> Dictionary:
	var out := {"row": {}, "vents": [], "fires": []}
	var node: Node3D = null
	var id := ""
	var pm: Dictionary = cfg("place_more", {})
	var wreck_locals = null   # a wreck: its craft's socket points in the craft's own frame (the wreck body was made at the craft's transform; its model copy has no socket nodes of its own)
	if src is Dictionary:
		var e: Dictionary = src
		if e.get("node") is Node3D and is_instance_valid(e["node"]):
			node = e["node"]
		if not e.has("vs_row"):
			var found := ""
			var locals: Array = []
			var crafts = g.get("aircraft") if g != null else null
			if crafts is Array:
				for c in crafts:
					if is_instance_valid(c) and String(c.name) == String(e.get("craft_id", "")) and c.get("actor_id") != null:
						found = String(c.get("actor_id"))
						var r0: Dictionary = pm.get("craft:" + found, pm.get("craft:_default", {}))
						if String(r0.get("sockets", "")) != "" and (c as Node3D).is_inside_tree():
							var inv: Transform3D = (c as Node3D).global_transform.affine_inverse()
							for n in (c as Node).find_children(String(r0.get("sockets", "")), "Node3D", true, false):
								locals.append(inv * (n as Node3D).global_position)
								if locals.size() >= int(r0.get("max_sockets", 6)):
									break
						break
			e["vs_row"] = found
			e["vs_socks"] = locals
		id = String(e["vs_row"])
		wreck_locals = e.get("vs_socks", [])
	elif src is Node3D:
		node = src
		if (src as Node3D).get("actor_id") != null:
			id = String((src as Node3D).get("actor_id"))
	var row: Dictionary = pm.get("craft:" + id, pm.get("craft:_default", {}))
	out["row"] = row
	if node == null or row.is_empty() or not node.is_inside_tree():
		return out
	var b: Basis = node.global_basis
	var pat := String(row.get("sockets", ""))
	var fwd := float(row.get("socket_fwd_m", 0.0))
	var up := float(row.get("socket_up_m", 0.0))
	if pat != "" and wreck_locals is Array:
		var e2: Dictionary = src
		if not e2.has("vs_snap") and Engine.is_in_physics_frame() and float(e2.get("age", 1.0)) >= 0.25:   # a hull made this tick is not in the physics space yet: a ray would miss it and the miss would be kept (seen with wreckrest_v68 on, where the hull burns from its first tick)
			var sn: Array = []
			for lp0 in (wreck_locals as Array):
				sn.append(_on_hull(node, lp0))
			e2["vs_snap"] = sn
		for lp in (e2.get("vs_snap", wreck_locals) as Array):
			var wp: Vector3 = node.global_transform * (lp as Vector3) - b.z * fwd + b.y * up
			(out["vents"] as Array).append(wp)
			(out["fires"] as Array).append(wp)
	elif pat != "":
		var k := int(node.get_instance_id())
		if not _socks.has(k):
			if _socks.size() > 64:
				_socks.clear()
			var arr: Array = []
			var inv2: Transform3D = node.global_transform.affine_inverse()
			for n in node.find_children(pat, "Node3D", true, false):
				arr.append(_on_hull(node, inv2 * (n as Node3D).global_position) if Engine.is_in_physics_frame() else inv2 * (n as Node3D).global_position)
				if arr.size() >= int(row.get("max_sockets", 6)):
					break
			_socks[k] = arr
		for lp2 in (_socks[k] as Array):   # local points on the hull (snapped once)
			var p: Vector3 = node.global_transform * (lp2 as Vector3) - b.z * fwd + b.y * up
			(out["vents"] as Array).append(p)
			(out["fires"] as Array).append(p)
	for key in ["vents", "fires"]:
		for o in (row.get(key, []) as Array):
			if o is Dictionary:
				(out[key] as Array).append(at + b.z * (half * float(o.get("back", 0.0))) + b.y * (half * float(o.get("up", 0.0))) + b.x * (half * float(o.get("side", 0.0))))
	return out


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
	var rp: Dictionary = _row_place(v)
	if _row_of.size() > 400:
		_row_of.clear()
	_row_of[int(v.get_instance_id())] = rp
	m._feed(int(v.get_instance_id()), ats, half, state, every, vel, spread, rp)
	return true


## The share of hit points under which a vehicle burns: the json's fire_below (0.2) while on; old (the V58 0.25) when off.
static func fire_below(old: float) -> float:
	if not on() or control == "fire25":
		return old
	return float(cfg("fire_below", 0.2))


## A small drawn fire at the smoke's spot. state 1 = a burning vehicle (small), 2 = a burning wreck or craft (wreck_scale bigger). true = handled (the caller skips its stamp).
## src (v6, crash manager): the craft node or its wreck entry; with the sub-switch on the fire sits at one of its engine sockets / row points.
static func fire(g, key: int, at: Vector3, half: float, state: int, every: float, vel := Vector3.ZERO, src = null) -> bool:
	if not on():
		return false
	var m = mgr(g)
	if m == null:
		return false
	var row: Dictionary = _row_of.get(key, {})
	if src != null and more():
		var cp: Dictionary = craft_points(g, src, at, half)
		row = cp["row"]
		var fs: Array = cp["fires"]
		if not fs.is_empty():
			at = fs[m.rng.randi() % fs.size()]
			counters.craft_pts = int(counters.craft_pts) + 1
	m._feed_fire(key, at, half, state, every, vel, row)
	return true


## Anything else that smokes (a disabled craft, a craft wreck: crash mgr). key = any stable int for the source.
## src (v6, crash manager): the craft node or its wreck entry; with the sub-switch on the smoke comes from its engine sockets / row points.
static func puff(g, key: int, at: Vector3, half: float, state: int, every: float, vel := Vector3.ZERO, src = null) -> bool:
	if not on():
		return false
	var m = mgr(g)
	if m == null:
		return false
	if src != null and more():
		var cp: Dictionary = craft_points(g, src, at, half)
		var vs: Array = cp["vents"]
		if not vs.is_empty():
			counters.craft_pts = int(counters.craft_pts) + 1
			m._feed(key, vs, half, state, every, vel, clampf(half * 0.04, 0.2, 1.2), cp["row"])
			return true
		m._feed(key, [at], half, state, every, vel, half * float(cfg("wreck_spread", 0.2)) * (0.4 if state < 2 else 1.0), cp["row"])
		return true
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
	float a = 0.0;
	float core = 0.0;
	if (cd.w > 1.5) {   // glow: a soft round bloom at the seat
		float r = length(UV - 0.5) * 2.0;
		a = pow(clamp(1.0 - r, 0.0, 1.0), 2.0);
	} else if (cd.w > 0.5) {   // spark: a small hot dot
		float r = length(UV - 0.5) * 2.0;
		a = 1.0 - smoothstep(0.25, 0.9, r);
		core = 1.0 - smoothstep(0.0, 0.5, r);
	} else {   // flame lick: a tongue that narrows to its tip, its edges eaten by noise that runs up it
		float y = 1.0 - UV.y;
		float t = TIME * 1.3 + cd.z * 0.6;
		float n = texture(noise_tex, vec2(UV.x * 0.5, UV.y * 0.35) + cd.xy + vec2(0.0, t)).r;
		float n2 = texture(noise_tex, vec2(UV.x * 0.9, UV.y * 0.6) + cd.yx + vec2(TIME * 0.21, t * 1.7)).r;
		float w = mix(0.5, 0.1, y);
		float x = abs(UV.x - 0.5 + (n - 0.5) * 0.5 * y + (n2 - 0.5) * 0.25 * y);
		a = (1.0 - smoothstep(w * 0.35, w, x)) * smoothstep(0.0, 0.1, y) * (1.0 - smoothstep(0.45, 1.0, y + (n - 0.5) * 0.7 + (n2 - 0.5) * 0.3));
		core = 1.0 - smoothstep(0.0, w * 0.6, x);
	}
	ALBEDO = COLOR.rgb * (0.6 + 0.9 * core);
	ALPHA = a * COLOR.a;
}
"""
	return sh


func _disc(r: float) -> Vector3:
	var a := rng.randf() * TAU
	var d := sqrt(rng.randf()) * r
	return Vector3(cos(a) * d, 0.0, sin(a) * d)


## A fire is not a point: several tongues wander over a patch around `at`, each flaring and dying back; flames lean with the wind; sparks fly off; a glow flickers at the seat.
func _feed_fire(key: int, at: Vector3, half: float, state: int, every: float, carrier_vel: Vector3, row := {}) -> void:
	var F: Dictionary = cfg("fire", {})
	var LF: Dictionary = (_look(row).get("fire", {}) as Dictionary) if more() else {}   # v6: the row's look (violet plasma jets); {} = the approved orange fire
	var cam: Camera3D = get_viewport().get_camera_3d() if is_inside_tree() else null
	if cam != null and cam.global_position.distance_to(at) > float(cfg("far_off_m", 700.0)):
		return
	var point := control == "pointfire"
	var k2 := key ^ 0x5555
	var sc := (float(F.get("wreck_scale", 1.7)) if state >= 2 else 1.0) * (_scale(half, row) if more() else scale_for(half))
	_cur_lf = LF
	var pm: Array = F.get("patch_m", [0.3, 1.5])
	var R := clampf(half * float(F.get("patch_share", 0.1)), float(pm[0]), float(pm[1])) * (float(F.get("wreck_scale", 1.7)) if state >= 2 else 1.0)
	if more():
		R *= float(row.get("patch_x", 1.0))   # v7: a craft's fire stays on its nacelle (no wandering off into the air)
	if point:
		R = 0.0
	if not seats.has(key):
		if seats.size() > 200:
			seats.clear()
		var ts: Array = []
		for i in maxi(1, int(F.get("tongues", 3))):
			ts.append({"off": _disc(R), "tgt": _disc(R), "ph": rng.randf() * TAU, "heat": 1.0})
		seats[key] = ts
	var tongues: Array = seats[key]
	var total := 0.0
	var step := float(F.get("wander_mps", 0.45)) * sqrt(sc) * every
	for t in tongues:
		var to: Vector3 = (t.tgt as Vector3) - (t.off as Vector3)
		if to.length() <= step or rng.randf() < every * 0.25:
			t.tgt = _disc(R)   # a tongue reaches its spot, or jumps: the fire licks along the deck
		else:
			t.off = (t.off as Vector3) + to.normalized() * step
		var ph: float = float(t.ph)
		t.heat = 1.0 if point else clampf(0.62 + 0.55 * sin(clock * 2.3 + ph) * sin(clock * 0.9 + ph * 1.7) + rng.randf_range(-0.12, 0.12), 0.12, 1.25)
		total += float(t.heat)
	var wa: Array = cfg("wind", [1.3, 0.0, 0.6])
	var wind := Vector3(float(wa[0]), 0.0, float(wa[2])) * (0.0 if point else float(F.get("wind_lean", 0.9)))
	var sway := 0.0 if point else float(F.get("sway", 0.7))
	var a := float(acc.get(k2, rng.randf())) + float(F.get("rate", 16.0)) * every * (total / float(tongues.size()))
	while a >= 1.0:
		a -= 1.0
		var pick := rng.randf() * total
		var t: Dictionary = tongues[0]
		for tt in tongues:
			pick -= float(tt.heat)
			if pick <= 0.0:
				t = tt
				break
		var h: float = float(t.heat)
		var life := _r(F.get("life"), 0.3, 0.6) * lerpf(0.75, 1.2, h) * float(LF.get("life_x", 1.0))
		var seat: Vector3 = at + (t.off as Vector3) + Vector3(rng.randf_range(-1, 1), 0.0, rng.randf_range(-1, 1)) * (0.12 * sc if not point else 0.0)
		_add_flame({"p": seat, "lean": Vector3.UP * _r(F.get("rise"), 2.2, 3.6) * float(LF.get("rise_x", 1.0)) * sqrt(sc) * lerpf(0.7, 1.2, h) + wind, "cv": carrier_vel * float(F.get("inherit", 0.9)), "sway": sway, "ph": rng.randf() * TAU,
			"life": life, "left": life, "s0": _r(F.get("size"), 0.5, 0.9) * sc * lerpf(0.6, 1.25, h) * float(LF.get("width_x", 1.0)), "seed": Vector2(rng.randf(), rng.randf()), "flip": 1.0 if rng.randf() < 0.5 else -1.0,
			"alpha": float(F.get("alpha", 0.9)) * rng.randf_range(0.7, 1.0), "at0": seat, "kind": 0})
		counters.flames += 1
	acc[k2] = a
	if point:
		return
	# sparks: thrown up and sideways, carried by the wind, falling back
	var k3 := key ^ 0x3333
	var sa := float(acc.get(k3, rng.randf())) + float(F.get("sparks_per_s", 3.0)) * every * (total / float(tongues.size()))
	while sa >= 1.0:
		sa -= 1.0
		var t2: Dictionary = tongues[rng.randi() % tongues.size()]
		var sl := rng.randf_range(0.7, 1.4)
		_add_flame({"p": at + (t2.off as Vector3) + Vector3.UP * 0.3 * sc, "lean": Vector3(rng.randf_range(-1.4, 1.4), rng.randf_range(3.0, 5.5) * sqrt(sc), rng.randf_range(-1.4, 1.4)) + wind, "cv": carrier_vel * 0.5, "sway": 0.0, "ph": 0.0,
			"life": sl, "left": sl, "s0": rng.randf_range(0.07, 0.14) * sqrt(sc), "seed": Vector2.ZERO, "flip": 1.0, "alpha": 1.0, "at0": at, "kind": 1})
		counters.sparks += 1
	# glow: a soft bloom at the hottest tongue, re-laid every call so it flickers with the heat
	var hot: Dictionary = tongues[0]
	for tt in tongues:
		if float(tt.heat) > float(hot.heat):
			hot = tt
	var gl := every * 2.4
	_add_flame({"p": at + (hot.off as Vector3) + Vector3.UP * 0.25 * sc, "lean": Vector3.ZERO, "cv": carrier_vel, "sway": 0.0, "ph": 0.0, "life": gl, "left": gl, "s0": (R + 0.5 * sc) * 2.6, "seed": Vector2.ZERO, "flip": 1.0,
		"alpha": float(F.get("glow_alpha", 0.16)) * float(hot.heat), "at0": at, "kind": 2})


func _add_flame(f: Dictionary) -> void:
	if not _cur_lf.is_empty():   # v7: this feed's look colours ride every flame, spark and glow it adds
		f["c0"] = _col(_cur_lf.get("col0"), Color(1.0, 0.74, 0.32))
		f["c1"] = _col(_cur_lf.get("col1"), Color(1.0, 0.28, 0.05))
		f["tall"] = float(_cur_lf.get("tall", 1.7))
		counters.look_flames = int(counters.look_flames) + 1
	if flames.size() >= FIRE_CAP:
		flames.pop_front()
	flames.append(f)


func _r(pair, dflt_a: float, dflt_b: float) -> float:
	if pair is Array and (pair as Array).size() >= 2:
		return rng.randf_range(float(pair[0]), float(pair[1]))
	return rng.randf_range(dflt_a, dflt_b)


func _col(a, dflt: Color) -> Color:
	if a is Array and (a as Array).size() >= 3:
		return Color(float(a[0]), float(a[1]), float(a[2]))
	return dflt


func _feed(key: int, ats: Array, half: float, state: int, every: float, carrier_vel: Vector3, spread: float, row := {}) -> void:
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
		_spawn(key, ats[vi], half, state, S, carrier_vel, spread, vi, row)
	if acc.size() > 400:
		acc.clear()
	acc[key] = a


func _spawn(key: int, at: Vector3, half: float, state: int, S: Dictionary, carrier_vel: Vector3, spread: float, vent := 0, row := {}) -> void:
	if puffs.size() >= CAP:
		puffs.pop_front()
		counters.dropped += 1
	var m: Array = S.get("size0_m", [0.4, 1.2])
	var k := _scale(half, row) if more() else scale_for(half)
	var L: Dictionary = _look(row) if more() else {}   # v6: the row's look (a thin violet vapour); {} = the approved smoke
	var LS: Dictionary = (L.get("states", {}) as Dictionary).get(str(clampi(state, 0, 3)), {})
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
	if not L.is_empty():
		life *= float(L.get("life_x", 1.0)); rise *= float(L.get("rise_x", 1.0)); alpha *= float(L.get("alpha_x", 1.0)); grow *= float(L.get("grow_x", 1.0))
		counters.look_puffs = int(counters.look_puffs) + 1
	var seed2 := Vector2(rng.randf(), rng.randf()) if control != "samey" else Vector2(0.3, 0.6)
	puffs.append({"p": at + jit, "v": Vector3.UP * rise + side + carrier_vel * float(cfg("inherit", 0.2)), "life": life, "left": life, "s0": size0, "grow": grow, "smax": size_max,
		"ang": ang, "spin": spin, "flip": flip, "seed": seed2, "c0": _col(LS.get("col0", S.get("col0")), Color(0.4, 0.4, 0.4)) * bright, "c1": _col(LS.get("col1", S.get("col1")), Color(0.6, 0.6, 0.6)) * bright,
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
		if int(fl.kind) == 1:
			fl.lean = (fl.lean as Vector3) + Vector3.DOWN * 5.0 * fdt   # sparks fall back
		var sw: float = float(fl.sway)
		var fph: float = float(fl.ph)
		fl.p = (fl.p as Vector3) + ((fl.lean as Vector3) + (fl.cv as Vector3) + Vector3(sin(clock * 5.0 + fph), 0.0, cos(clock * 4.1 + fph * 1.3)) * sw) * fdt
	for fl in flames:
		if fn >= FIRE_CAP:
			break
		var u: float = clampf(1.0 - float(fl.left) / float(fl.life), 0.0, 1.0)
		var kind: int = int(fl.kind)
		var w: float = float(fl.s0) * (lerpf(0.75, 1.2, u) if kind == 0 else 1.0)
		var fa: float = float(fl.alpha) * (smoothstep(0.0, 0.1, u) * pow(1.0 - u, 1.2) if kind != 2 else sin(u * PI))
		var fp: Vector3 = fl.p
		if view:
			fa *= smoothstep(near0, near1, cp.distance_to(fp))
		var tilt := 0.0
		if kind == 0:   # the card leans the way the flame is going (wind, sway), as seen from the camera
			var lv: Vector3 = (fl.lean as Vector3) + Vector3(sin(clock * 5.0 + float(fl.ph)), 0.0, cos(clock * 4.1 + float(fl.ph) * 1.3)) * float(fl.sway)
			var pr := Vector2(cb.x.dot(lv), cb.y.dot(lv))
			if pr.length_squared() > 0.0001:
				tilt = clampf(atan2(-pr.x, pr.y), -0.9, 0.9)
		var hgt: float = w * (float(fl.get("tall", 1.7)) if kind == 0 else 1.0)
		var fb: Basis = (cb * Basis(Vector3.BACK, tilt)).scaled_local(Vector3(w * float(fl.flip), hgt, w))
		var fc: Color = Color(1.0, 0.74, 0.32).lerp(Color(1.0, 0.28, 0.05), u) if kind != 1 else Color(1.0, 0.75, 0.35).lerp(Color(1.0, 0.3, 0.05), u)
		if fl.has("c0"):   # v7: the row's look (violet plasma); flames, sparks and glow alike
			fc = (fl.c0 as Color).lerp(fl.c1, u)
		fc.a = fa
		var lift: Vector3 = (fb.y.normalized() * (w * 0.6)) if kind == 0 else Vector3.ZERO
		mm_fire.set_instance_transform(fn, Transform3D(fb, fp + lift))
		mm_fire.set_instance_color(fn, fc)
		mm_fire.set_instance_custom_data(fn, Color(fl.seed.x, fl.seed.y, u, float(kind)))
		fn += 1
	mm_fire.visible_instance_count = fn
