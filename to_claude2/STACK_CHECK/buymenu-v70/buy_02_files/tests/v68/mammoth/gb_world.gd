extends RefCounted
## shared by the Mammoth greybox probes: a flat ground, light, and the Mammoth with its switch forced on
const MG = preload("res://fps/v68/mammoth/mammoth_greybox.gd")

static func args() -> Dictionary:
	var d := {}
	for a in OS.get_cmdline_user_args():
		var kv := String(a).split("=", true, 1)
		d[kv[0]] = kv[1] if kv.size() > 1 else "1"
	return d

static func ground(root: Node, size := 400.0) -> StaticBody3D:
	var g := StaticBody3D.new()
	g.name = "Ground"
	g.collision_layer = 1
	var cs := CollisionShape3D.new()
	cs.name = "Ground"
	var bx := BoxShape3D.new()
	bx.size = Vector3(size, 2.0, size)
	cs.shape = bx
	cs.position.y = -1.0
	g.add_child(cs)
	var mi := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(size, size)
	mi.mesh = pm
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.40, 0.32, 0.22)
	mat.roughness = 1.0
	mi.material_override = mat
	g.add_child(mi)
	root.add_child(g)
	return g

static func light(root: Node, inside := 0.55) -> void:
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48, 150, 0)
	sun.light_energy = 1.0
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 260.0
	root.add_child(sun)
	var we := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.60, 0.68, 0.78)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.9, 0.9, 0.95)
	env.ambient_light_energy = inside
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	we.environment = env
	root.add_child(we)

static func mammoth(root: Node, where := Transform3D.IDENTITY, dir := "") -> Node3D:
	OS.set_environment(MG.ENV, "on")
	var a := args()
	if dir == "": dir = String(a.get("dir", MG.DIR))
	return MG.spawn(root, where, dir)

static func walker(root: Node, at: Vector3, r := 0.35, h := 1.9, max_deg := 45.0, snap := 0.5) -> CharacterBody3D:
	var b := CharacterBody3D.new()
	b.collision_layer = 2
	b.collision_mask = 1 | 4 | 512
	b.floor_snap_length = snap
	b.floor_max_angle = deg_to_rad(max_deg)
	b.floor_constant_speed = true
	var cs := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = r
	cap.height = h
	cs.shape = cap
	cs.position.y = h / 2.0
	b.add_child(cs)
	root.add_child(b)
	b.global_position = at
	return b
