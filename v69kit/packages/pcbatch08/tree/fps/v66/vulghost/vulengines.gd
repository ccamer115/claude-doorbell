## VULGHOST (vulengines_v66, S-2026-11-28): the Vulture's engines, a FILL (Claude-made procedural effect, not Astra art: gap register row G-VULGHOST-ENG;
## an Astra brief replaces it). Costa 28 Nov: "the engine animation is so goofy ... constant stream jets, 2 engines look off, 2 just have like yellow coloring.
## We need to make that like 10 times better." Measured cause: effects.gd gave every package craft one generic crossed-card plume per FX_THRUST marker, all
## pointing aft, lit only when not 'landed', plus a grey smoke ribbon above 8 m/s; the Vulture's lower pair sit inside the hull's tail boom (the "off" ones).
##
## Per nozzle (the package's own FX_THRUST_L/_R and FX_THRUST_MAIN_L/_R markers), all real 3D geometry, readable from every side:
##   - a white-hot core cone and a longer outer plume cone, a shader with a length gradient, rim fade (soft from the side, never a flat card), a scrolling
##     flicker and a throttle-driven length; shock diamonds (three lit ellipsoids) that show under load and boost;
##   - a nozzle glow disc (seen when you look straight up the jet) and a warm light that breathes with the throttle;
##   - in HOVER the jets are vectored down (the Vulture holds itself up on them), in FLIGHT they stream straight aft; the blend follows dropmode's tilt.
## Near the ground in HOVER: a dust ring kicked out from under the craft (3D puffs, density by height, none above wash_m).
## Off when parked and empty; a low idle burn when a pilot sits on the ground. Switch vulengines_v66 (data/v66/vulghost/vulghost.json). Fiction: a video game.
extends Node3D

const L := preload("res://fps/v66/vulghost/loader.gd")
const NOZZLES := ["FX_THRUST_MAIN_L", "FX_THRUST_MAIN_R", "FX_THRUST_L", "FX_THRUST_R"]
const PLUME_SHADER := """shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled;
uniform vec4 hot : source_color = vec4(1.0, 0.95, 0.85, 1.0);
uniform vec4 warm : source_color = vec4(1.0, 0.55, 0.18, 1.0);
uniform float power = 1.0;
uniform float flick = 0.0;
uniform float rim = 1.6;
varying float along;
void vertex() { along = clamp(0.5 - VERTEX.y / 1.0, 0.0, 1.0); }
void fragment() {
	float a = along;                                   // 0 at the nozzle, 1 at the tail
	float n = sin(a * 31.0 - TIME * 47.0 + flick) * 0.5 + 0.5;
	float n2 = sin(a * 13.0 - TIME * 23.0 + flick * 1.7) * 0.5 + 0.5;
	float body = pow(1.0 - a, 1.6) * (0.75 + 0.25 * n * n2);
	float edge = pow(clamp(abs(dot(NORMAL, VIEW)), 0.0, 1.0), rim);   // soft rim: a volume, not a card
	vec3 c = mix(hot.rgb, warm.rgb, smoothstep(0.05, 0.7, a));
	ALBEDO = c;
	ALPHA = clamp(body * edge * power, 0.0, 1.0);
}
"""

static var shader: Shader = null
static var cone_mesh: CylinderMesh = null
static var disc_mesh: SphereMesh = null
static var diamond_mesh: SphereMesh = null
static var dust_mesh: SphereMesh = null
static var dust_mat: StandardMaterial3D = null

var craft
var jets: Array = []      # [{root: Node3D (at the nozzle), core, plume, mats: [ShaderMaterial], disc, light, diamonds: []}]
var dust: CPUParticles3D = null
var burn := 0.0           # 0..1.6 smoothed
var vec := 0.0            # 0 = aft (FLIGHT), 1 = vectored down (HOVER)
var t := 0.0


static func on() -> bool:
	return L.flag("vulengines_v66")


static func v(key: String, d: float) -> float:
	return float((((L._read().get("values", {}) as Dictionary).get("vulengines", {})) as Dictionary).get(key, d))


## Called from the controller's tick: builds once per Vulture. Returns the node (null when off or not a Vulture).
static func ensure(c) -> Node:
	if load("res://fps/v66/ffx02/bind.gd").takes(c): return null   # FFX02 (ffx02_trebuchet_fx_v66): the Trebuchet T1's approved FX replace vulengines
	if not on() or String(c.get("actor_id")) != "vulture":
		return null
	if c.has_meta("vulengines_v66"):
		return c.get_meta("vulengines_v66")
	var n = (load("res://fps/v66/vulghost/vulengines.gd") as GDScript).new()
	n.name = "VulEnginesV66"
	c.add_child(n)
	n.build(c)
	c.set_meta("vulengines_v66", n)
	return n


static func _assets() -> void:
	if shader != null:
		return
	shader = Shader.new()
	shader.code = PLUME_SHADER
	cone_mesh = CylinderMesh.new()
	cone_mesh.top_radius = 1.0      # top (+Y) = the nozzle end
	cone_mesh.bottom_radius = 0.15
	cone_mesh.height = 1.0
	cone_mesh.radial_segments = 16
	cone_mesh.rings = 4
	cone_mesh.cap_top = false
	cone_mesh.cap_bottom = false
	disc_mesh = SphereMesh.new()
	disc_mesh.radius = 0.5
	disc_mesh.height = 0.35
	disc_mesh.radial_segments = 16
	disc_mesh.rings = 6
	diamond_mesh = SphereMesh.new()
	diamond_mesh.radius = 0.5
	diamond_mesh.height = 1.0
	diamond_mesh.radial_segments = 10
	diamond_mesh.rings = 5
	dust_mesh = SphereMesh.new()
	dust_mesh.radius = 0.5
	dust_mesh.height = 1.0
	dust_mesh.radial_segments = 8
	dust_mesh.rings = 4
	dust_mat = StandardMaterial3D.new()
	dust_mat.albedo_color = Color(0.78, 0.68, 0.52, 0.32)
	dust_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	dust_mat.shading_mode = BaseMaterial3D.SHADING_MODE_PER_VERTEX
	dust_mat.vertex_color_use_as_albedo = true
	dust_mat.roughness = 1.0


## Every mesh and material once, for a warm-up stage (no first-use shader build in play).
static func warm_nodes() -> Array:
	_assets()
	var out: Array = []
	var sm := ShaderMaterial.new()
	sm.shader = shader
	for m in [cone_mesh, disc_mesh, diamond_mesh]:
		var mi := MeshInstance3D.new()
		mi.mesh = m
		mi.material_override = sm
		out.append(mi)
	var d := MeshInstance3D.new()
	d.mesh = dust_mesh
	d.material_override = dust_mat
	out.append(d)
	return out


func _mat(hot: Color, warm: Color, rim: float) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = shader
	m.set_shader_parameter("hot", hot)
	m.set_shader_parameter("warm", warm)
	m.set_shader_parameter("rim", rim)
	m.set_shader_parameter("flick", randf() * 6.28)
	return m


func build(c) -> void:
	craft = c
	_assets()
	var markers: Dictionary = load("res://fps/v66/craftw1/loader.gd").collision("vulture").get("markers", {})
	var i := 0
	var EG = load("res://fps/v68/engglow/engglow.gd")
	var seen := {}   # TRB-E2 (Claude2 7 Dec): old thrust names resolve through the E2 sockets file's aliases; one glow per nozzle
	for name0 in NOZZLES:
		var name: String = load("res://fps/v66/ffx02/loader.gd").socket_name(String(name0))
		var sock: Node3D = _socket(c, name)   # TRB-E2 glow fix (Claude2 7 Dec): on E2 the jet rides the model's own nozzle socket (it tilts with the pivot)
		if seen.has(name) or (sock == null and not markers.has(name)):
			continue
		seen[name] = true
		var main: bool = String(name0).contains("MAIN")
		var root := Node3D.new()
		root.name = "Jet_" + String(name)
		var flow_l := Vector3(0, 0, 1)   # TRB-E2: the E2 socket's own +Z is the discharge
		if sock != null:
			sock.add_child(root)   # identity: at the nozzle, emitter-local +Z = the discharge
			root.set_meta("socket", true)
		else:
			var p: Array = markers[name]
			root.position = Vector3(float(p[0]), float(p[1]), float(p[2]))
			var gs: Node3D = EG.socket(c, root.position) if EG.on() else null   # V68 ENGGLOW (engglow_sockets_v68): the jet rides the model's nozzle node
			if gs != null:
				flow_l = EG.flow(gs, (c as Node3D).global_basis.z)   # aft at rest, in the node's frame: it turns with the node (its pivot in HOVER)
				gs.add_child(root)
				root.transform = Transform3D.IDENTITY
				sock = gs
			else:
				add_child(root)
		var aim := Node3D.new()   # rotated to point the jet (local -Y of the cones = along the jet)
		root.add_child(aim)
		var r: float = v("main_radius_m", 0.75) if main else v("lift_radius_m", 0.95)
		var core := MeshInstance3D.new()
		core.mesh = cone_mesh
		var cm := _mat(Color(1, 1, 1), Color(0.75, 0.85, 1.0), 0.9)
		core.material_override = cm
		core.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		aim.add_child(core)
		var plume := MeshInstance3D.new()
		plume.mesh = cone_mesh
		var pm := _mat(Color(1.0, 0.86, 0.6), Color(1.0, 0.42, 0.12), 1.8)
		plume.material_override = pm
		plume.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		aim.add_child(plume)
		var disc := MeshInstance3D.new()
		disc.mesh = disc_mesh
		var dm := StandardMaterial3D.new()
		dm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		dm.albedo_color = Color(1.0, 0.8, 0.55)
		dm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		dm.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
		disc.material_override = dm
		disc.scale = Vector3(r * 1.7, r * 1.7, r * 1.7)
		disc.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		aim.add_child(disc)
		var diamonds: Array = []
		for k in 3:
			var dmi := MeshInstance3D.new()
			dmi.mesh = diamond_mesh
			dmi.material_override = _mat(Color(1, 1, 1), Color(1.0, 0.9, 0.7), 0.6)
			dmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			aim.add_child(dmi)
			diamonds.append(dmi)
		var lt := OmniLight3D.new()
		lt.light_color = Color(1.0, 0.62, 0.3)
		lt.omni_range = 9.0
		lt.shadow_enabled = false
		lt.light_energy = 0.0
		root.add_child(lt)
		EG.register(c, aim, Vector3(0, -1, 0), "vulengines")
		jets.append({"sock": sock != null, "flow_l": flow_l, "root": root, "aim": aim, "core": core, "plume": plume, "cm": cm, "pm": pm, "dm": dm, "disc": disc, "light": lt, "diamonds": diamonds, "r": r, "main": main, "i": i})
		i += 1
	dust = CPUParticles3D.new()
	dust.name = "WashDust"
	dust.top_level = true
	dust.mesh = dust_mesh
	dust.material_override = dust_mat
	dust.amount = int(v("dust_amount", 70))
	dust.lifetime = 2.2
	dust.emitting = false
	dust.local_coords = false
	dust.emission_shape = CPUParticles3D.EMISSION_SHAPE_RING
	dust.emission_ring_axis = Vector3.UP
	dust.emission_ring_radius = 9.0
	dust.emission_ring_inner_radius = 4.0
	dust.emission_ring_height = 0.3
	dust.direction = Vector3(1, 0.25, 0)
	dust.spread = 180.0
	dust.flatness = 0.85
	dust.initial_velocity_min = 7.0
	dust.initial_velocity_max = 14.0
	dust.damping_min = 3.0
	dust.damping_max = 5.0
	dust.gravity = Vector3(0, 0.4, 0)
	dust.scale_amount_min = 1.6
	dust.scale_amount_max = 3.6
	var curve := Curve.new()
	curve.add_point(Vector2(0, 0.35))
	curve.add_point(Vector2(0.4, 1.0))
	curve.add_point(Vector2(1, 1.4))
	dust.scale_amount_curve = curve
	var grad := Gradient.new()
	grad.set_color(0, Color(0.8, 0.7, 0.55, 0.0))
	grad.add_point(0.15, Color(0.8, 0.7, 0.55, 0.38))
	grad.set_color(grad.get_point_count() - 1, Color(0.8, 0.7, 0.55, 0.0))
	dust.color_ramp = grad
	add_child(dust)


## TRB-E2 glow fix: the model's nozzle socket node for this name while E2 is the Vulture's model (null otherwise, or with
## REACH_VULENGINES_SOCKETS=off, the gauge's red: the old rest-pose collision markers).
static func _socket(c, name: String) -> Node3D:
	if not load("res://fps/v66/ffx02/loader.gd").e2() or OS.get_environment("REACH_VULENGINES_SOCKETS") == "off":
		return null
	var m = c.get_node_or_null("Model")
	var n = (m if m != null else c).find_child(name, true, false)
	return n as Node3D


func _agl() -> float:
	var from: Vector3 = craft.global_position + Vector3.UP * 0.5
	var hit: Dictionary = craft.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(from, from + Vector3.DOWN * 60.0, 1, [craft.get_rid()]))
	return (from.y - (hit.position as Vector3).y) if not hit.is_empty() else 99.0


func _process(dt: float) -> void:
	if craft == null or not is_instance_valid(craft):
		return
	t += dt
	var occupied: bool = bool(craft.get("occupied"))
	var landed: bool = bool(craft.get("landed"))
	var plane: bool = bool(craft.plane_mode())
	var boost: bool = bool(craft.get("boost_active"))
	var target := 0.0
	if not landed:
		if plane:
			target = 0.35 + 0.65 * clampf(float(craft.get("throttle")), 0.0, 1.0)
		else:
			target = 0.45 + 0.55 * clampf(float(craft.get("load_value")), 0.0, 1.0)
		if boost:
			target = 1.6
	elif occupied:
		target = 0.12   # idle on the ground with a pilot aboard
	burn = lerpf(burn, target, 1.0 - exp(-7.0 * dt))
	var dm = craft.get("dropmode_v65")
	var vec_target := 0.0 if plane else 1.0
	if dm != null:
		vec_target = 1.0 - float(dm.tilt_b)
	vec = lerpf(vec, vec_target, 1.0 - exp(-3.0 * dt))
	var shown := burn > 0.02
	for j in jets:
		(j.root as Node3D).visible = shown
		if not shown:
			continue
		var main: bool = j.main
		# the jet direction in craft space: aft is +Z (the craft flies along -Z; the markers are in craft metres); the lift pair vector down hardest in HOVER, the mains less
		var down_deg: float = lerpf(0.0, v("lift_down_deg", 72.0) if not main else v("main_down_deg", 38.0), vec)
		var dir := Vector3(0, -sin(deg_to_rad(down_deg)), cos(deg_to_rad(down_deg)))
		if bool(j.sock):
			dir = j.flow_l   # TRB-E2 (+Z of the E2 socket) or V68 ENGGLOW (the nozzle's own line): the pivot turns it; no invented hover vector
		var aim: Node3D = j.aim
		# the cones' axis is +Y with the nozzle at the top: point -Y along the jet
		var up := -dir
		var side := Vector3.RIGHT if absf(up.dot(Vector3.RIGHT)) < 0.95 else Vector3.FORWARD
		var z := side.cross(up).normalized()
		var x := up.cross(z).normalized()
		aim.basis = Basis(x, up, z)
		var r: float = j.r
		var fl: float = 0.85 + 0.15 * sin(t * 37.0 + float(j.i) * 1.9) * sin(t * 23.0 + float(j.i))
		var len_p: float = (v("plume_len_m", 7.5) if main else v("lift_len_m", 6.0)) * clampf(burn, 0.08, 1.6) * fl
		var len_c: float = len_p * 0.38
		var core: MeshInstance3D = j.core
		core.scale = Vector3(r * 0.55, len_c, r * 0.55)
		core.position = Vector3(0, -len_c * 0.5, 0)
		var plume: MeshInstance3D = j.plume
		plume.scale = Vector3(r, len_p, r)
		plume.position = Vector3(0, -len_p * 0.5, 0)
		(j.cm as ShaderMaterial).set_shader_parameter("power", clampf(0.6 + burn * 0.7, 0.0, 1.8))
		(j.pm as ShaderMaterial).set_shader_parameter("power", clampf(0.25 + burn * 0.55, 0.0, 1.2))
		(j.dm as StandardMaterial3D).albedo_color = Color(1.0, 0.78, 0.5, clampf(0.35 + burn * 0.5, 0.0, 1.0))
		var dshow: float = clampf((burn - 0.55) / 0.6, 0.0, 1.0)
		for k in (j.diamonds as Array).size():
			var dmi: MeshInstance3D = j.diamonds[k]
			dmi.visible = dshow > 0.02
			var dd := len_c * (0.55 + 0.6 * float(k))
			var s: float = r * (0.45 - 0.09 * float(k)) * (0.8 + 0.2 * fl)
			dmi.scale = Vector3(s, s * 1.8, s)
			dmi.position = Vector3(0, -dd, 0)
			(dmi.material_override as ShaderMaterial).set_shader_parameter("power", dshow * (0.9 - 0.2 * float(k)))
		(j.light as OmniLight3D).light_energy = clampf(burn, 0.0, 1.6) * v("light_energy", 2.2) * fl
	# ground wash
	var agl := _agl() if not landed and not plane else 99.0
	var wash: float = v("wash_m", 22.0)
	if dust != null:
		var want := burn > 0.2 and agl < wash
		dust.emitting = want
		if want:
			var g: Vector3 = craft.global_position
			dust.global_position = Vector3(g.x, g.y - agl + 0.6, g.z)
			dust.speed_scale = clampf(1.4 - agl / wash, 0.5, 1.4)   # nearer the sand, a harder, faster wash
