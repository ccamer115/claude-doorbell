## VEHSWEEP lane (S-2026-11-28-VEHSWEEP), switch vehsweep_torch_v66: the Hawk's rear jets as a short hot torch, heat haze and a little smoke. A FILL (Claude-made
## procedural effect, not Astra art: gap row G-VEHSWEEP-TORCH; an Astra brief replaces it). Everything here is fiction (a video game).
## Costa, 28 Nov 22:27Z (the sweep clips): "those like jets, like the fire coming out the back, and it looks like it's just cooking the rear wings, kind of
## unrealistic ... a very much more subtle and unique flame effect coming out of the back, or like hot torch fire effect, and then maybe some ... heat distorts
## vision and it kind of gets wavy, kind of that little bit behind it, plus a little bit of smoke."
## Cause: fps/systems/effects.gd gives every package craft a generic crossed-card plume 12 m long and 2.2 m wide at each FX_THRUST marker (the Hawk is 16 m
## long, its tail planes sit in it) plus grey smoke cards above 8 m/s; the Falcon has no FX_THRUST markers, so it got one plume out of its stern centre although
## it is a tilt-rotor with no jet at all. With this switch those craft lose that plume (effects.gd skips them: owns()), and:
##   - Hawk, at each FX_THRUST marker, all 3D and readable from every side (no flat card): a white-blue core cone (~0.9 m) inside a short orange-violet
##     sheath (~1.8 m), soft at the rim (a volume, never edge-on), length by throttle; a heat-haze cone behind it (3.5 m) that bends what is behind it (the
##     screen, wavy) and fades out; a thin smoke wisp (camera-facing puffs, few, slow, fading) only under load.
##   - Falcon: nothing aft (rotors only).
## Off when parked and empty; a short idle torch with a pilot aboard on the ground.
extends Node3D

const L := preload("res://fps/v66/vehsweep/loader.gd")
const TORCH := ["hawk"]
const NONE := ["falcon"]

const FLAME_SHADER := """shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled;
uniform vec4 hot : source_color = vec4(0.85, 0.92, 1.0, 1.0);
uniform vec4 warm : source_color = vec4(1.0, 0.5, 0.22, 1.0);
uniform float power = 1.0;
uniform float half_h = 0.5;
uniform float rim = 1.4;
uniform float seed = 0.0;
varying float along;
void vertex() { along = clamp(0.5 + VERTEX.y / (2.0 * half_h), 0.0, 1.0); }
void fragment() {
	float a = along;
	float n = sin(a * 40.0 - TIME * 61.0 + seed) * 0.5 + 0.5;
	float body = pow(1.0 - a, 1.3) * (0.8 + 0.2 * n);
	float edge = pow(clamp(abs(dot(NORMAL, VIEW)), 0.0, 1.0), rim);
	ALBEDO = mix(hot.rgb, warm.rgb, smoothstep(0.0, 0.8, a));
	ALPHA = clamp(body * edge * power, 0.0, 1.0);
}
"""

const HAZE_SHADER := """shader_type spatial;
render_mode unshaded, cull_back, depth_draw_never, shadows_disabled;
uniform sampler2D screen_tex : hint_screen_texture, filter_linear;
uniform float strength = 0.010;
uniform float power = 1.0;
uniform float half_h = 1.75;
varying float along;
void vertex() { along = clamp(0.5 + VERTEX.y / (2.0 * half_h), 0.0, 1.0); }
void fragment() {
	float edge = pow(clamp(abs(dot(NORMAL, VIEW)), 0.0, 1.0), 1.2);
	float fade = (1.0 - along) * smoothstep(0.0, 0.12, along) * edge * power;
	vec2 w = vec2(sin(SCREEN_UV.y * 140.0 + TIME * 17.0), cos(SCREEN_UV.x * 120.0 - TIME * 13.0));
	ALBEDO = texture(screen_tex, SCREEN_UV + w * strength * fade).rgb;
	ALPHA = clamp(fade * 1.5, 0.0, 1.0);
}
"""

## The black discs in the first clip were the smoke puffs (a StandardMaterial3D particle material), not the haze: the screen-bending haze works in this
## renderer (tests/v66vehsweep/haze_probe.gd). Value torch_haze: "screen" (default, bends the picture) or "shimmer" (a faint additive wavering, no screen read).
const PUFF_SHADER := """shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled, shadows_disabled;
void vertex() {
	mat4 bb = mat4(INV_VIEW_MATRIX[0], INV_VIEW_MATRIX[1], INV_VIEW_MATRIX[2], MODEL_MATRIX[3]);
	MODELVIEW_MATRIX = VIEW_MATRIX * bb * mat4(vec4(length(MODEL_MATRIX[0].xyz), 0.0, 0.0, 0.0), vec4(0.0, length(MODEL_MATRIX[1].xyz), 0.0, 0.0), vec4(0.0, 0.0, length(MODEL_MATRIX[2].xyz), 0.0), vec4(0.0, 0.0, 0.0, 1.0));
}
void fragment() {
	float r = length(UV - vec2(0.5)) * 2.0;
	ALBEDO = COLOR.rgb;
	ALPHA = clamp(COLOR.a * (1.0 - r * r), 0.0, 1.0);
}
"""

const SHIMMER_SHADER := """shader_type spatial;
render_mode unshaded, blend_add, cull_back, depth_draw_never, shadows_disabled;
uniform float power = 1.0;
uniform float half_h = 1.75;
varying float along;
varying vec3 lp;
void vertex() { along = clamp(0.5 + VERTEX.y / (2.0 * half_h), 0.0, 1.0); lp = VERTEX; }
void fragment() {
	float edge = pow(clamp(abs(dot(NORMAL, VIEW)), 0.0, 1.0), 1.5);
	float fade = (1.0 - along) * smoothstep(0.0, 0.15, along) * edge * power;
	float w = sin(lp.y * 9.0 - TIME * 19.0 + lp.x * 7.0) * sin(lp.y * 5.0 - TIME * 11.0 + lp.z * 6.0);
	ALBEDO = vec3(1.0, 0.86, 0.7);
	ALPHA = clamp(fade * (0.05 + 0.05 * w), 0.0, 0.12);
}
"""

static var _flame: Shader = null
static var _haze: Shader = null
static var _puff: Shader = null
static var built := 0
static var control_off := false   ## gauge control only: the torch is not built and the old plume stays

var craft: Node3D = null
var jets: Array = []   # [{root, core, sheath, haze, smoke, mats: [..]}]
var burn := 0.0


static func on() -> bool:
	return L.flag("vehsweep_torch_v66") and not control_off


## effects.gd: this craft's generic plume and smoke are not drawn (the torch, or nothing, replaces them).
static func owns(c) -> bool:
	if c == null or not on():
		return false
	var id := String(c.get("actor_id"))
	return TORCH.has(id) or NONE.has(id)


static func attach(c: Node3D) -> void:
	if load("res://fps/v66/ffx02/bind.gd").takes(c): return   # FFX02 (ffx02_ballista_fx_v66): the Ballista's approved FX replace the torch
	if not on() or c == null or not TORCH.has(String(c.get("actor_id"))) or c.get("model") == null:
		return
	var n = load("res://fps/v66/vehsweep/torch.gd").new()
	n.name = "VehSweepTorch"
	n.craft = c
	(c.get("model") as Node3D).add_child(n)
	n._build()


func _mat(sh: Shader, params: Dictionary) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = sh
	for k in params:
		m.set_shader_parameter(k, params[k])
	return m


func _cone(r0: float, r1: float, h: float, mat: Material) -> MeshInstance3D:
	var cm := CylinderMesh.new()
	cm.bottom_radius = r0   # the nozzle end
	cm.top_radius = r1      # the tail end
	cm.height = h
	cm.radial_segments = 14
	cm.rings = 6
	var mi := MeshInstance3D.new()
	mi.mesh = cm
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.rotation = Vector3(PI * 0.5, 0.0, 0.0)   # the cone's +Y (tail end) points aft, +Z
	mi.position = Vector3(0, 0, h * 0.5)
	return mi


func _build() -> void:
	if _flame == null:
		_flame = Shader.new()
		_flame.code = FLAME_SHADER
		_haze = Shader.new()
		_haze.code = HAZE_SHADER if String(L.value("torch_haze", "screen")) == "screen" else SHIMMER_SHADER
	var model := craft.get("model") as Node3D
	var markers := model.find_children("FX_THRUST*", "Node3D", true, false)
	var k := 0
	for mk in markers:
		var root := Node3D.new()
		root.name = "Jet_" + String(mk.name)
		var EG = load("res://fps/v68/engglow/engglow.gd")
		if EG.on():   # V68 ENGGLOW (engglow_sockets_v68): the flame rides the nozzle node itself, so it follows any pose of the mesh under the Model node too
			(mk as Node3D).add_child(root)
			root.global_transform = Transform3D((craft.global_basis as Basis).orthonormalized(), (mk as Node3D).global_position)   # at the nozzle, +Z = aft at rest, world size as before (a scaled nozzle node doesn't resize it)
		else:
			add_child(root)
			root.position = model.to_local((mk as Node3D).global_position)
			root.basis = (model.global_basis.inverse() * craft.global_basis).orthonormalized()   # +Z = the craft's aft, whatever the model's own frame
		EG.register(craft, root, Vector3(0, 0, 1), "torch")   # V68 ENGGLOW gauge list
		var core_m := _mat(_flame, {"half_h": 0.45, "power": 1.0, "seed": float(k) * 3.1, "hot": Color(0.85, 0.93, 1.0), "warm": Color(0.7, 0.8, 1.0)})
		var sheath_m := _mat(_flame, {"half_h": 0.9, "power": 0.55, "seed": float(k) * 5.3, "rim": 2.2})
		var haze_m := _mat(_haze, {"half_h": 1.75, "power": 1.0})
		var core := _cone(0.13, 0.02, 0.9, core_m)
		var sheath := _cone(0.2, 0.05, 1.8, sheath_m)
		var haze := _cone(0.28, 0.9, 3.5, haze_m)
		haze.position.z += 0.35
		root.add_child(core)
		root.add_child(sheath)
		root.add_child(haze)
		var sm := CPUParticles3D.new()
		sm.amount = 14
		sm.lifetime = 1.8
		sm.local_coords = false
		sm.direction = Vector3(0, 0, 1)
		sm.spread = 8.0
		sm.initial_velocity_min = 2.0
		sm.initial_velocity_max = 3.5
		sm.gravity = Vector3(0, 0.4, 0)
		sm.damping_min = 1.0
		sm.damping_max = 1.5
		sm.scale_amount_min = 0.35
		sm.scale_amount_max = 0.5
		var sc := Curve.new()
		sc.add_point(Vector2(0, 0.6))
		sc.add_point(Vector2(1, 2.6))
		sm.scale_amount_curve = sc
		var gr := Gradient.new()
		gr.set_color(0, Color(0.62, 0.6, 0.58, 0.18))
		gr.set_color(1, Color(0.7, 0.68, 0.66, 0.0))
		sm.color_ramp = gr
		var q := QuadMesh.new()
		q.size = Vector2(1, 1)
		var pm := ShaderMaterial.new()   # a camera-facing puff that is never edge-on; the StandardMaterial3D version drew opaque BLACK discs here (clip 28 Nov)
		if _puff == null:
			_puff = Shader.new()
			_puff.code = PUFF_SHADER
		pm.shader = _puff
		q.material = pm
		sm.mesh = q
		sm.emitting = false
		sm.position = Vector3(0, 0, 1.0)
		root.add_child(sm)
		jets.append({"root": root, "core": core, "sheath": sheath, "haze": haze, "smoke": sm, "mats": [core_m, sheath_m, haze_m]})
		k += 1
	built += 1


func _process(dt: float) -> void:
	if craft == null or not is_instance_valid(craft):
		return
	var active: bool = not bool(craft.get("landed")) and craft.visible
	if active and craft.has_meta("cr66") and String((craft.get_meta("cr66") as Dictionary).get("state", "ok")) != "ok":
		active = false
	var t: Dictionary = craft.get("tuning") if craft.get("tuning") is Dictionary else {}
	var v: Vector3 = craft.get("velocity") if craft.get("velocity") is Vector3 else Vector3.ZERO
	var top: float = maxf(1.0, float(t.get("maximum", 60.0)))
	var want := 0.0
	if active:
		want = 0.3 + 0.7 * clampf(maxf(v.length() / top, float(craft.get("throttle"))), 0.0, 1.0)
		if bool(craft.get("boost_active")):
			want = 1.25
	elif bool(craft.get("occupied")):
		want = 0.18
	burn = lerpf(burn, want, 1.0 - exp(-6.0 * dt))
	for j in jets:
		var on_now := burn > 0.03
		(j.root as Node3D).visible = on_now
		if not on_now:
			(j.smoke as CPUParticles3D).emitting = false
			continue
		var s := clampf(burn, 0.15, 1.3)
		(j.core as Node3D).scale = Vector3(1.0, s, 1.0)
		(j.core as Node3D).position.z = 0.45 * s
		(j.sheath as Node3D).scale = Vector3(1.0, s, 1.0)
		(j.sheath as Node3D).position.z = 0.9 * s
		(j.mats[2] as ShaderMaterial).set_shader_parameter("power", clampf(burn * 1.1, 0.0, 1.0))
		(j.smoke as CPUParticles3D).emitting = burn > 0.45
