## VEHSWEEP lane (vehsweep_edge_v66): Reach's defence-station missiles for a craft that leaves the battlefield. Everything here is fiction (a video game).
## Costa, 29 Nov 00:36Z: "make the reach stations shoot homing missiles at you that track you and follow you." A FILL (Claude-made, not Astra art: gap row
## G-VEHSWEEP-MISSILE; an Astra brief replaces the look). Each missile is real 3D (a body, a hot exhaust cone, a smoke trail of camera-facing puffs), so it
## reads from every side, from behind the shooter too.
##   - launched straight up from the ground for boost_s, then it steers onto the craft by a lead point (where the craft will be when the missile gets
##     there), turning at most turn_dps; speed_mps is faster than any craft (the Sabre is 450), so running away does not work, turning hard can;
##   - fuse: within fuse_m it bursts; the craft takes hit_frac of its hull through the crash lane's pool (AirDmg.damage, class "missile"), which can disable
##     it (then it crash-lands by the crash lane's rules). Fuel runs out after fuel_s (it bursts in the air);
##   - break_off(): the craft came back inside the battle line: every missile bursts harmlessly where it is.
## Numbers in data/v66/vehsweep.json "edge" (GUESS, unratified).
extends Node3D

const L := preload("res://fps/v66/vehsweep/loader.gd")

var game: Node = null
var list: Array = []   # [{node, pos, vel, target, t, fx}]
static var log_rows: Array = []


func _v(k: String, d: float) -> float:
	return load("res://fps/v66/oobmissile/oobmissile.gd").scale(k, float((L.table("edge") as Dictionary).get(k, d)))   # V66 OOBMISSILE (#84)


func live() -> int:
	return list.size()


func _body() -> Node3D:
	var root := Node3D.new()
	var b := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 0.16
	cm.bottom_radius = 0.2
	cm.height = 2.6
	b.mesh = cm
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.82, 0.83, 0.8)
	m.metallic = 0.4
	m.roughness = 0.5
	b.material_override = m
	b.rotation = Vector3(PI * 0.5, 0.0, 0.0)   # the body's axis along -Z (nose forward)
	root.add_child(b)
	var flame := MeshInstance3D.new()
	var fc := CylinderMesh.new()
	fc.bottom_radius = 0.2
	fc.top_radius = 0.02
	fc.height = 2.2
	flame.mesh = fc
	var fm := ShaderMaterial.new()
	var fsh := Shader.new()
	fsh.code = """shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled;
varying float a;
void vertex() { a = clamp(0.5 + VERTEX.y / 2.2, 0.0, 1.0); }
void fragment() {
	float edge = pow(clamp(abs(dot(NORMAL, VIEW)), 0.0, 1.0), 1.2);
	ALBEDO = mix(vec3(1.0, 0.95, 0.8), vec3(1.0, 0.45, 0.12), a);
	ALPHA = clamp((1.0 - a) * edge * 1.4, 0.0, 1.0);
}
"""
	fm.shader = fsh
	flame.material_override = fm
	flame.rotation = Vector3(PI * 0.5, 0.0, 0.0)
	flame.position = Vector3(0, 0, 2.4)
	root.add_child(flame)
	var glow := OmniLight3D.new()
	glow.light_color = Color(1.0, 0.6, 0.3)
	glow.light_energy = 2.0
	glow.omni_range = 12.0
	glow.position = Vector3(0, 0, 1.6)
	root.add_child(glow)
	var sm := CPUParticles3D.new()
	sm.amount = 60
	sm.lifetime = 3.0
	sm.local_coords = false
	sm.direction = Vector3(0, 0, 1)
	sm.spread = 4.0
	sm.initial_velocity_min = 2.0
	sm.initial_velocity_max = 4.0
	sm.gravity = Vector3(0, 0.3, 0)
	sm.scale_amount_min = 1.2
	sm.scale_amount_max = 1.6
	var sc := Curve.new()
	sc.add_point(Vector2(0, 0.5))
	sc.add_point(Vector2(1, 3.0))
	sm.scale_amount_curve = sc
	var gr := Gradient.new()
	gr.set_color(0, Color(0.85, 0.84, 0.82, 0.55))
	gr.set_color(1, Color(0.8, 0.78, 0.76, 0.0))
	sm.color_ramp = gr
	var q := QuadMesh.new()
	var pm := ShaderMaterial.new()
	var psh := Shader.new()
	psh.code = load("res://fps/v66/vehsweep/torch.gd").PUFF_SHADER
	pm.shader = psh
	q.material = pm
	sm.mesh = q
	sm.position = Vector3(0, 0, 1.6)
	sm.emitting = true
	root.add_child(sm)
	return root


func launch(at: Vector3, target: Node3D, dir := Vector3.UP) -> void:
	var n := _body()
	add_child(n)
	n.global_position = at
	n.look_at(at + dir * 10.0 + Vector3(0.01, 0, 0.01), Vector3.FORWARD if absf(dir.y) > 0.9 else Vector3.UP)
	list.append({"node": n, "pos": at, "vel": dir.normalized() * _v("speed_mps", 900.0) * 0.4, "target": target, "t": 0.0})
	log_rows.append({"ev": "launch", "at": at})


## the hunted body changed (the player got out of the craft): every missile chases the new one
func retarget(t: Node3D) -> void:
	for m in list:
		m.target = t


func break_off() -> void:
	for m in list:
		_burst(m, false)
	list.clear()


func _burst(m: Dictionary, hit: bool) -> void:
	var p: Vector3 = m.pos
	if game != null and game.get("fx") != null:
		game.fx.impact(p, Vector3.UP, false, not hit, 1.0 if hit else 0.6)
	if is_instance_valid(m.node):
		(m.node as Node3D).queue_free()
	log_rows.append({"ev": "hit" if hit else "burst", "at": p})


func _physics_process(dt: float) -> void:
	if list.is_empty():
		return
	var spd := _v("speed_mps", 650.0)
	var turn := deg_to_rad(_v("turn_dps", 70.0))
	var keep: Array = []
	for m in list:
		m.t = float(m.t) + dt
		var c = m.target
		var dir: Vector3 = (m.vel as Vector3).normalized()
		if c != null and is_instance_valid(c) and float(m.t) > _v("boost_s", 0.8):
			var cp: Vector3 = (c as Node3D).global_position
			var cv: Vector3 = c.velocity if c.get("velocity") is Vector3 else Vector3.ZERO
			var tgo := (m.pos as Vector3).distance_to(cp) / maxf(spd, 1.0)
			var want := (cp + cv * tgo - (m.pos as Vector3)).normalized()
			var ang := dir.angle_to(want)
			if ang > 0.0001:
				var axis := dir.cross(want)
				if axis.length_squared() < 1e-8:
					axis = Vector3.UP
				dir = dir.rotated(axis.normalized(), minf(ang, turn * dt))
		var v := minf(spd, (m.vel as Vector3).length() + spd * 1.5 * dt)
		m.vel = dir * v
		var prev: Vector3 = m.pos
		m.pos = (m.pos as Vector3) + (m.vel as Vector3) * dt
		var n := m.node as Node3D
		if is_instance_valid(n):
			n.global_position = m.pos
			if dir.length_squared() > 0.5:
				n.look_at((m.pos as Vector3) + dir, Vector3.UP if absf(dir.y) < 0.98 else Vector3.FORWARD)
		var near := INF
		if c != null and is_instance_valid(c):   # closest approach over this tick's step (at 900 m/s a tick is 15 m: a point test could step past)
			var cpos: Vector3 = (c as Node3D).global_position
			near = Geometry3D.get_closest_point_to_segment(cpos, prev, m.pos).distance_to(cpos)
		if near < _v("fuse_m", 18.0):
			_burst(m, true)
			var A = load("res://fps/v66/crash/airdmg.gd")
			if c == game.get("player"):
				preload("res://fps/combat/damage.gd").player_hit(game, 1000.0, "Super MAC missile", "foot", "missile")   # Step 6f-2   # a man on foot does not survive a hit
			elif not A.is_craft(c): # CLAUDE1 #47: a ground vehicle past the line: it and whoever drives it
				load("res://fps/v58/vehdmg_v58.gd").damage(game, c, 100000.0, "heavy", {"team": "reach", "id": -2001, "label": "Super MAC missile"})
				if game.possession.seat == c:
					preload("res://fps/combat/damage.gd").player_hit(game, 1000.0, "Super MAC missile", "seated", "missile")   # Step 6f-2
			elif A.on():
				A.damage(game, c, float(A.st(c).max) * _v("hit_frac", 0.6), "missile", {"team": "reach", "id": -2001, "label": "Super MAC missile"})
			load("res://fps/v66/vehsweep/edge.gd").stats["hits"] = int(load("res://fps/v66/vehsweep/edge.gd").stats["hits"]) + 1
			continue
		if float(m.t) > _v("fuel_s", 20.0):
			_burst(m, false)
			continue
		keep.append(m)
	list = keep
