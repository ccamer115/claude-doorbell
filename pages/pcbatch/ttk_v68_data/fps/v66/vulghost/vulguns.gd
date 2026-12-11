## VULGHOST (vulguns_v66, S-2026-11-28): the Vulture's own guns. Costa 28 Nov: "the weapons don't look like they fire" (measured: combat.gd routed fire
## for the Sabre, the Seraph and the Longsword only; a Vulture's LMB did nothing). Fiction: a video game.
##   LMB  the chin autocannon: the chin turret (TURRET_CHIN yaw, PITCH_CHIN pitch, the package's own nodes) slews to the point under the cross and fires
##        from MUZZLE_CHIN_L / _R in turn. Each round is a 3D tracer (a lit capsule + a tapered glow sleeve: solid from every side, never a flat card) that
##        flies its line and lands its damage on arrival (soldiers, vehicles, targets: the Ghost's hit rules).
##   RMB  a missile pair from the engine drums (MUZZLE_DRUM_L / _R): a 3D missile body with a lit motor and a smoke trail, flying straight at the cross.
## Muzzle flash: a 3D cone of fire + a short light, at the muzzle, for each round. Numbers are GUESSES (data/v66/vulghost/vulghost.json values.vulture).
extends RefCounted

const L := preload("res://fps/v66/vulghost/loader.gd")
const DEF := {"cannon_rate": 7.0, "cannon_speed": 500.0, "cannon_damage": 22.0, "cannon_life": 3.0, "yaw_limit_deg": 70.0, "pitch_up_deg": 12.0, "pitch_down_deg": 55.0,
	"slew_dps": 140.0, "missile_cd_s": 3.5, "missile_speed": 260.0, "missile_damage": 160.0, "missile_life": 6.0, "missile_radius": 7.0}

static var tracer_mesh: Mesh = null
static var tracer_mat: StandardMaterial3D = null
static var sleeve_mesh: Mesh = null
static var sleeve_mat: StandardMaterial3D = null
static var flash_mesh: Mesh = null
static var flash_mat: StandardMaterial3D = null
static var missile_body: Mesh = null
static var missile_mat: StandardMaterial3D = null
static var motor_mat: StandardMaterial3D = null
static var missile_nose: Mesh = null


static func on() -> bool:
	return L.flag("vulguns_v66")


static func v(key: String) -> float:
	var row: Dictionary = ((L._read().get("values", {}) as Dictionary).get("vulture", {}) as Dictionary)
	return float(row.get(key, DEF[key]))


static func handles(craft) -> bool:
	return craft != null and String(craft.get("actor_id")) == "vulture" and on()


static func _st(craft) -> Dictionary:
	if not craft.has_meta("vulguns_v66"):
		var m: Node3D = craft.model
		craft.set_meta("vulguns_v66", {"cd": 0.0, "mcd": 0.0, "side": 0, "yaw": 0.0, "pitch": 0.0,
			"turret": m.find_child("TURRET_CHIN", true, false) if m != null else null,
			"barrel": m.find_child("PITCH_CHIN", true, false) if m != null else null,
			"chin": [m.find_child("MUZZLE_CHIN_L", true, false), m.find_child("MUZZLE_CHIN_R", true, false)] if m != null else [],
			"drum": [m.find_child("MUZZLE_DRUM_L", true, false), m.find_child("MUZZLE_DRUM_R", true, false)] if m != null else [],
			"drums": [m.find_child("DRUM_L", true, false), m.find_child("DRUM_R", true, false)] if m != null else [],
			"rounds": 0, "missiles": 0, "flashes": [], "live": []})
	return craft.get_meta("vulguns_v66")


## Warm every material and mesh once (wfxwarm's offscreen stage calls this): no first-shot shader build in play.
static func make_assets() -> void:
	if tracer_mesh != null:
		return
	var cap := CapsuleMesh.new()
	cap.radius = 0.09
	cap.height = 3.2
	cap.radial_segments = 8
	cap.rings = 2
	tracer_mesh = cap
	tracer_mat = StandardMaterial3D.new()
	tracer_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	tracer_mat.albedo_color = Color(1.0, 0.86, 0.55)
	var sl := CylinderMesh.new()
	sl.top_radius = 0.02
	sl.bottom_radius = 0.22
	sl.height = 7.0
	sl.radial_segments = 10
	sl.rings = 1
	sleeve_mesh = sl
	sleeve_mat = StandardMaterial3D.new()
	sleeve_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	sleeve_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	sleeve_mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	sleeve_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	sleeve_mat.albedo_color = Color(1.0, 0.55, 0.18, 0.45)
	var fl := CylinderMesh.new()
	fl.top_radius = 0.0
	fl.bottom_radius = 0.38
	fl.height = 1.5
	fl.radial_segments = 9
	fl.rings = 1
	flash_mesh = fl
	flash_mat = StandardMaterial3D.new()
	flash_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	flash_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	flash_mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	flash_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	flash_mat.albedo_color = Color(1.0, 0.72, 0.32, 0.9)
	var mb := CylinderMesh.new()
	mb.top_radius = 0.14
	mb.bottom_radius = 0.14
	mb.height = 1.8
	mb.radial_segments = 10
	missile_body = mb
	missile_mat = StandardMaterial3D.new()
	missile_mat.albedo_color = Color(0.42, 0.45, 0.38)
	missile_mat.metallic = 0.4
	missile_mat.roughness = 0.5
	var nm := CylinderMesh.new()
	nm.top_radius = 0.0
	nm.bottom_radius = 0.14
	nm.height = 0.45
	nm.radial_segments = 10
	missile_nose = nm
	motor_mat = flash_mat.duplicate()
	motor_mat.albedo_color = Color(1.0, 0.8, 0.45, 1.0)


static func warm_nodes() -> Array:
	make_assets()
	var out: Array = []
	for pair in [[tracer_mesh, tracer_mat], [sleeve_mesh, sleeve_mat], [flash_mesh, flash_mat], [missile_body, missile_mat], [flash_mesh, motor_mat]]:
		var mi := MeshInstance3D.new()
		mi.mesh = pair[0]
		mi.material_override = pair[1]
		out.append(mi)
	return out


static func _aim(craft, combat) -> Vector3:
	var cam: Camera3D = craft.get_viewport().get_camera_3d()
	if cam == null:
		return craft.to_global(Vector3(0, 0, 400))
	var from := cam.global_position
	var far := from - cam.global_basis.z * 1500.0
	var ex: Array[RID] = [craft.get_rid()]
	var hit: Dictionary = combat.ray(from, far, ex)
	return hit.get("position", far)


## combat.gd's fire routing calls this every tick while the Vulture's pilot holds fire (LMB) or aim (RMB); also slews the turret when idle.
static func tick(combat, craft, dt: float, cmd: Dictionary) -> void:
	make_assets()
	var s := _st(craft)
	s.cd = maxf(0.0, float(s.cd) - dt)
	s.mcd = maxf(0.0, float(s.mcd) - dt)
	var aim := _aim(craft, combat)
	_slew(craft, s, aim, dt)
	if bool(cmd.get("fire", false)) and float(s.cd) <= 0.0 and not (s.chin as Array).is_empty() and s.chin[0] != null:
		s.cd = 1.0 / v("cannon_rate")
		var mz: Node3D = s.chin[int(s.side) % 2]
		s.side = int(s.side) + 1
		var dir: Vector3 = (aim - mz.global_position).normalized()
		var bore: Vector3 = _bore(craft, s)
		if bore.dot(dir) < cos(deg_to_rad(4.0)):
			dir = bore   # the turret has not come round yet: the round leaves along the barrel (the slew limit is real)
		_round(combat, craft, s, mz.global_position, dir, false)
	if bool(cmd.get("aim", false)) and float(s.mcd) <= 0.0 and not (s.drum as Array).is_empty() and s.drum[0] != null:
		s.mcd = v("missile_cd_s")
		for mz in s.drum:
			if mz != null:
				_round(combat, craft, s, (mz as Node3D).global_position, (aim - (mz as Node3D).global_position).normalized(), true)


static func _bore(craft, s: Dictionary) -> Vector3:
	var b: Node3D = s.barrel if s.barrel != null else craft.model
	return b.global_basis.z.normalized()   # the package's +Z is the nose and the barrel's bore


static func _slew(craft, s: Dictionary, aim: Vector3, dt: float) -> void:
	var t: Node3D = s.turret
	var p: Node3D = s.barrel
	if t == null or p == null:
		return
	var lp: Vector3 = t.get_parent().global_transform.affine_inverse() * aim
	var want_yaw := clampf(atan2(lp.x - t.position.x, lp.z - t.position.z), -deg_to_rad(v("yaw_limit_deg")), deg_to_rad(v("yaw_limit_deg")))
	var rate := deg_to_rad(v("slew_dps")) * dt
	s.yaw = float(s.yaw) + clampf(want_yaw - float(s.yaw), -rate, rate)
	t.rotation.y = float(s.yaw)
	var lb: Vector3 = t.global_transform.affine_inverse() * aim - p.position
	var want_p := clampf(atan2(-lb.y, Vector2(lb.x, lb.z).length()), -deg_to_rad(v("pitch_up_deg")), deg_to_rad(v("pitch_down_deg")))   # + = barrel down (+X turns +Z down)
	s.pitch = float(s.pitch) + clampf(want_p - float(s.pitch), -rate, rate)
	p.rotation.x = float(s.pitch)
	for d in s.get("drums", []):   # the missile drums traverse too (the package's DRUM_TRAVERSE range: +-35 deg about +Y)
		var dn: Node3D = d
		if dn == null:
			continue
		var dl: Vector3 = dn.get_parent().global_transform.affine_inverse() * aim
		var dy := clampf(atan2(dl.x - dn.position.x, dl.z - dn.position.z), -0.61, 0.61)
		dn.rotation.y = dn.rotation.y + clampf(dy - dn.rotation.y, -rate, rate)


static func _flash(craft, s: Dictionary, at: Vector3, dir: Vector3, k := 1.0) -> void:
	var mi := MeshInstance3D.new()
	mi.mesh = flash_mesh
	mi.material_override = flash_mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.top_level = true
	craft.add_child(mi)
	var up := Vector3.RIGHT if absf(dir.dot(Vector3.UP)) > 0.97 else Vector3.UP
	# the cone's axis is its local +Y: point it along the shot, base at the muzzle
	var b := Basis.looking_at(dir, up) * Basis(Vector3.RIGHT, -PI * 0.5)
	mi.global_transform = Transform3D(b.scaled(Vector3.ONE * k), at + dir * 0.75 * k)
	var lt := OmniLight3D.new()
	lt.light_color = Color(1.0, 0.75, 0.4)
	lt.light_energy = 3.0 * k
	lt.omni_range = 7.0 * k
	lt.shadow_enabled = false
	mi.add_child(lt)
	(s.flashes as Array).append({"node": mi, "left": 0.06, "light": lt})


static func _fade_flashes(s: Dictionary, dt: float) -> void:
	var fl: Array = s.flashes
	for i in range(fl.size() - 1, -1, -1):
		fl[i].left = float(fl[i].left) - dt
		if float(fl[i].left) <= 0.0 or not is_instance_valid(fl[i].node):
			if is_instance_valid(fl[i].node):
				(fl[i].node as Node).queue_free()
			fl.remove_at(i)


static func _pose(at: Vector3, dir: Vector3) -> Transform3D:
	var up := Vector3.RIGHT if absf(dir.dot(Vector3.UP)) > 0.97 else Vector3.UP
	return Transform3D(Basis.looking_at(dir, up), at)   # -Z along the shot (combat's projectile convention)


## A round of either gun: its own 3D model flies the line it was fired on (no combat.gd projectile: those only damage the capital ships and the craft,
## not soldiers or vehicles), and lands its damage when it arrives, the way the Ghost's and the tanks' rounds do (soldiers: player_hit; vehicles: VehDmg;
## targets: hit(); missiles: a splash with VehDmg.shell_hit). The hit point is found by one ray at the shot (the Ghost's rule).
static func _round(combat, craft, s: Dictionary, at: Vector3, dir: Vector3, missile: bool) -> void:
	var rng: float = v("missile_speed") * v("missile_life") if missile else v("cannon_speed") * v("cannon_life")
	var ex: Array[RID] = [craft.get_rid()]
	var hit: Dictionary = load("res://fps/v66/l2feel/craftguns.gd").ray(combat, at, at + dir * rng, ex)   # J-97 #19 (craftground_v66): combat.ray's 1|4 never met a soldier's hit box (layer 32); off = 1|4 as before
	var end: Vector3 = hit.get("position", at + dir * rng)
	var node := Node3D.new()
	node.top_level = true
	_runner(craft).add_child(node)
	node.global_transform = _pose(at, dir)
	if missile:
		_missile_model(node)
	else:
		_tracer_model(node)
	var speed: float = v("missile_speed") if missile else v("cannon_speed")
	(s.live as Array).append({"node": node, "from": at, "to": end, "t": 0.0, "T": maxf(at.distance_to(end) / speed, 0.02), "hit": hit, "missile": missile})
	_flash(craft, s, at, dir, 1.6 if missile else 1.0)
	combat.play_sound("shot")
	if missile:
		s.missiles = int(s.missiles) + 1
	else:
		s.rounds = int(s.rounds) + 1


static func _runner(craft) -> Node:
	var r: Node = craft.get_node_or_null("VulGunsRunnerV66")
	if r == null:
		r = Runner.new()
		r.name = "VulGunsRunnerV66"
		r.craft = craft
		craft.add_child(r)
	return r


## Moves the live rounds every drawn frame (they keep flying after the pilot leaves) and lands each one.
class Runner extends Node:
	var craft
	func _process(dt: float) -> void:
		if craft == null or not craft.has_meta("vulguns_v66"):
			return
		var s: Dictionary = craft.get_meta("vulguns_v66")
		var G = load("res://fps/v66/vulghost/vulguns.gd")
		G._fade_flashes(s, dt)
		var live: Array = s.live
		for i in range(live.size() - 1, -1, -1):
			var r: Dictionary = live[i]
			r.t = float(r.t) + dt
			var k := clampf(float(r.t) / float(r.T), 0.0, 1.0)
			if is_instance_valid(r.node):
				(r.node as Node3D).global_position = (r.from as Vector3).lerp(r.to, k)
			if k >= 1.0:
				live.remove_at(i)
				if is_instance_valid(r.node):
					(r.node as Node).queue_free()
				G._land(craft, r)



static func _land(craft, r: Dictionary) -> void:
	var hit: Dictionary = r.hit
	var game = craft.get_parent()
	var at: Vector3 = r.to
	var normal: Vector3 = hit.get("normal", Vector3.UP)
	var col = hit.get("collider")
	var VehDmg = load("res://fps/v58/vehdmg_v58.gd")
	var fb = game.rifle.feedback if game != null and game.get("rifle") != null and game.rifle.get("feedback") != null else null
	if not bool(r.missile):
		if hit.is_empty():
			return
		if col != null and not is_instance_valid(col):
			return
		if col != null and col.has_method("hit"):
			col.hit()
		elif col != null and col.has_meta("m02_soldier") and game.get("soldiers") != null:
			game.soldiers.player_hit(col, at)
		else:
			VehDmg.player_round(game, col, v("cannon_damage"), "Vulture")
		if fb != null:
			fb.impact(at, normal, "target" if (col != null and col.has_method("hit")) else str(col.get_meta("surface", "metal")) if col != null else "sand")
		return
	# missile: a blast, then every distinct victim in the sphere (the Scorpion shell's rule)
	if game != null and game.get("fx") != null:
		game.fx.impact(at, normal, false, false)
	if fb != null:
		fb.impact(at, normal, "metal")
	var radius: float = v("missile_radius")
	var q := PhysicsShapeQueryParameters3D.new()
	var ball := SphereShape3D.new()
	ball.radius = radius
	q.shape = ball
	q.transform = Transform3D(Basis.IDENTITY, at)
	q.collision_mask = 1 | 4 | 8 | 32
	var seen := {}
	for rr in craft.get_world_3d().direct_space_state.intersect_shape(q, 64):
		var c = rr.collider
		if c == null or c == craft:
			continue
		var key: int = (c.get_meta("m02_soldier").get_instance_id() if c.has_meta("m02_soldier") else c.get_instance_id())
		if seen.has(key):
			continue
		seen[key] = true
		var near: bool = (c as Node3D).global_position.distance_to(at) <= radius * 0.45
		if VehDmg.is_vehicle(c):
			VehDmg.shell_hit(game, c, at, radius, v("missile_damage"), c == col, {"team": "unsc", "id": -1000, "label": "Vulture"})
		elif c.has_method("hit"):
			for k in (3 if near else 1):
				c.hit()
		elif c.has_meta("m02_soldier") and game.get("soldiers") != null:
			for k in (3 if near else 1):
				game.soldiers.player_hit(c, at)


static func _tracer_model(node: Node3D) -> void:
	var tr := MeshInstance3D.new()
	tr.mesh = tracer_mesh
	tr.material_override = tracer_mat
	tr.rotation.x = PI * 0.5   # the capsule's long axis (+Y) along the round's -Z
	tr.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	node.add_child(tr)
	var sl := MeshInstance3D.new()
	sl.mesh = sleeve_mesh
	sl.material_override = sleeve_mat
	sl.rotation.x = -PI * 0.5   # wide end at the head, tapering back along +Z
	sl.position = Vector3(0, 0, 3.4)
	sl.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	node.add_child(sl)


static func _missile_model(node: Node3D) -> void:
	var body := MeshInstance3D.new()
	body.mesh = missile_body
	body.material_override = missile_mat
	body.rotation.x = PI * 0.5
	node.add_child(body)
	var nose := MeshInstance3D.new()
	nose.mesh = missile_nose
	nose.material_override = missile_mat
	nose.rotation.x = -PI * 0.5
	nose.position = Vector3(0, 0, -1.12)
	node.add_child(nose)
	var motor := MeshInstance3D.new()
	motor.mesh = flash_mesh
	motor.material_override = motor_mat
	motor.rotation.x = PI * 0.5   # flame cone points aft (+Z)
	motor.position = Vector3(0, 0, 1.6)
	motor.scale = Vector3(0.6, 1.1, 0.6)
	motor.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	node.add_child(motor)
	var lt := OmniLight3D.new()
	lt.light_color = Color(1.0, 0.7, 0.4)
	lt.light_energy = 1.6
	lt.omni_range = 6.0
	lt.position = Vector3(0, 0, 1.4)
	node.add_child(lt)
