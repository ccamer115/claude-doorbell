extends SceneTree
## J-20261128-122 step 2 probe (Claude2, 1 Dec): SkinSoldier on stand-in soldiers (tests/v66skin/fake_soldier.gd: soldier.gd's model load, hit boxes and
## tint, no AI), windowed or under xvfb (draw calls need a real renderer). Gates:
##   S2-SETUP   switch on: every soldier attached; bones bound = bone count; part meshes cleared; 1 skinned body + 1 one-surface gun drawn; hit boxes = 10
##   S2-DRAWS   main-pass draw calls per soldier (visible minus hidden, /N) <= 3; also printed: rigid (switch off) for the same view
##   S2-GAIT    bone world transform vs part node world transform over 180 animated frames (rotations, bob, a nuke swap by scale): max <= 1 cm and 0.5 deg
##   S2-HURT    _tint(true) sets the body's hurt to 1 with no material_overlay; _tint(false) back to 0
##   S2-SAME    hit box centres and sizes = the table's rigid boxes (1 mm)
##   S2-SHADOW  (r2) sun-shadow draw calls per soldier: shadow mode proxy must be <= 1 per cascade (<= 4, the sun's 4 splits; a soldier at this view sits in
##              about 3); modes neargun / both are reported only. --camz=<m> moves the camera back (neargun: guns stop casting past 25 m).
## Red controls (REACH_SKINSOLDIER_CONTROL): off -> S2-SETUP FAIL; split, nogun -> S2-DRAWS FAIL; rest, lag -> S2-GAIT FAIL; nohead, boxshift -> S2-SAME FAIL.
## godot --path <proj> --script res://tests/v66skin/probe_skin2.gd -- [--look=penitent|mix|nuke_bearer|...] [--n=12] [--frames=180]

const SkinSoldier := preload("res://fps/v66/skinsoldier/skinsoldier.gd")
const SkinLook := preload("res://fps/v66/skin/skin_look.gd")
const Fake := preload("res://tests/v66skin/fake_soldier.gd")
const RIGID_FALLBACK := "res://assets/j108/highborn_r7/Highborn_R7_1_Penitent.glb"

var look := "penitent"
var camz := 9.0
var n := 12
var frames_want := 180
var soldiers: Array = []
var t := 0.0
var frame := 0
var phase := "warm"
var gait_pos := 0.0
var gait_ang := 0.0
var gait_samples := 0
var draws := {}
var fails := 0
var world: Node3D
var sun_ref: DirectionalLight3D


func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--look="): look = a.trim_prefix("--look=")
		elif a.begins_with("--n="): n = int(a.trim_prefix("--n="))
		elif a.begins_with("--frames="): frames_want = int(a.trim_prefix("--frames="))
		elif a.begins_with("--camz="): camz = float(a.trim_prefix("--camz="))
	if OS.get_environment("REACH_SKINSOLDIER_V66") == "":
		OS.set_environment("REACH_SKINSOLDIER_V66", "on")
	OS.set_environment("REACH_SKINSOLDIER_LOOK", look)
	SkinSoldier.reset()
	world = Node3D.new()
	root.add_child(world)
	_build.call_deferred()


func _build() -> void:
	var cam := Camera3D.new()
	world.add_child(cam)
	cam.look_at_from_position(Vector3(0, 2.0, camz), Vector3(0, 1.0, 0))
	cam.far = 400.0
	cam.current = true
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-50, 30, 0)
	world.add_child(sun)
	sun.shadow_enabled = false   # the main pass first; shadows on for the second count
	sun_ref = sun
	for i in n:
		var s := Fake.new()
		s.position = Vector3((i % 6) * 1.4 - 3.5, 0, -(i / 6) * 1.6)
		world.add_child(s)
		s.setup(i, RIGID_FALLBACK, "plasma_rifle" if i % 2 == 0 else "carbine")
		soldiers.append(s)
	var sk := _skel(soldiers[0])
	if sk != null:
		sk.skeleton_updated.connect(_on_skel.bind(soldiers[0], sk))
	print("S2 setup: look %s n %d control '%s' stats %s" % [look, n, SkinSoldier.control(), str(SkinSoldier.stats)])


func _skel(s) -> Skeleton3D:
	var b := SkinSoldier.body_of(s)
	return b.get_node_or_null(b.skeleton) as Skeleton3D if b != null else null


func _animate(s, k: int) -> void:
	var p: Dictionary = s.parts
	var w := t * 3.0 + k * 0.7
	(p["Hips"] as Node3D).position.y += sin(w * 2.0) * 0.004
	for nm in ["LegL", "LegR", "ShinL", "ShinR", "ArmL", "ArmR", "ForearmL", "ForearmR", "Torso", "Head", "FootL", "FootR"]:
		if p.has(nm):
			(p[nm] as Node3D).rotation = Vector3(sin(w + nm.length()) * 0.5, cos(w * 0.7 + nm.length()) * 0.3, sin(w * 1.3) * 0.2)
	var nc := (s.model as Node).find_child("Nuke_Cracked", true, false) as Node3D
	if nc != null:
		var on := int(t * 2.0) % 2 == 0
		nc.scale = Vector3.ONE if on else Vector3.ONE * 0.00025
		((s.model as Node).find_child("Nuke_Intact", true, false) as Node3D).scale = Vector3.ONE * 0.00025 if on else Vector3.ONE
	var neck := (s.model as Node).find_child("Neck", true, false) as Node3D
	if neck != null:
		neck.rotation.y = sin(w) * 0.4


func _on_skel(s, sk: Skeleton3D) -> void:
	if phase != "gait":
		return
	for i in sk.get_bone_count():
		var part := (s.model as Node).find_child(sk.get_bone_name(i), true, false) as Node3D
		if sk.get_bone_name(i) == SkinSoldier.GUN_BONE:
			part = s.gun_node as Node3D   # r2: the proxy's gun bone must sit exactly on the gun
		if part == null:
			continue
		var bg: Transform3D = sk.global_transform * sk.get_bone_global_pose(i)
		var pg: Transform3D = part.global_transform
		if pg.basis.get_scale().x < 0.01:
			continue   # a part parked at scale 0.00025: its angle means nothing
		gait_pos = maxf(gait_pos, bg.origin.distance_to(pg.origin))
		var qa := bg.basis.orthonormalized().get_rotation_quaternion()
		var qb := pg.basis.orthonormalized().get_rotation_quaternion()
		gait_ang = maxf(gait_ang, rad_to_deg(qa.angle_to(qb)))
	gait_samples += 1


func _process(dt: float) -> bool:
	if soldiers.is_empty():
		return false
	t += maxf(dt, 1.0 / 60.0)
	frame += 1
	for k in soldiers.size():
		_animate(soldiers[k], k)
	if phase == "warm" and frame >= 40:
		draws["main_on"] = Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)
		_show(false)
		phase = "off1"
	elif phase == "off1" and frame >= 50:
		draws["main_off"] = Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)
		_show(true)
		sun_ref.shadow_enabled = true
		phase = "shadow_on"
	elif phase == "shadow_on" and frame >= 60:
		draws["all_on"] = Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)
		_show(false)
		phase = "off2"
	elif phase == "off2" and frame >= 70:
		draws["all_off"] = Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)
		_show(true)
		phase = "gait"
	elif phase == "gait" and frame >= 70 + frames_want:
		_finish()
		return true
	return false


func _show(v: bool) -> void:
	for s in soldiers:
		s.visible = v


func _gate(name: String, ok: bool, detail: String) -> void:
	if not ok:
		fails += 1
	print("%s: %s %s" % [name, "PASS" if ok else "FAIL", detail])


func _finish() -> void:
	var s0 = soldiers[0]
	var sk := _skel(s0)
	# SETUP
	var attached := int(SkinSoldier.stats.attached)
	var bound := int(s0.get_meta("skin_bones_bound_v66", 0))
	var drawn := 0
	var gun_surf := -1
	var proxy_n := 0
	for mi in (s0 as Node).find_children("*", "MeshInstance3D", true, false):
		if (mi as MeshInstance3D).mesh != null and (mi as MeshInstance3D).is_visible_in_tree():
			if (mi as MeshInstance3D).cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY:
				proxy_n += 1   # the r2 shadow proxy: not drawn in the main pass
			else:
				drawn += 1
	var extra_bones := 1 if sk != null and sk.find_bone(SkinSoldier.GUN_BONE) >= 0 else 0
	if s0.gun_node != null:
		for mi in (s0.gun_node as Node).find_children("*", "MeshInstance3D", true, false):
			gun_surf = (mi as MeshInstance3D).mesh.get_surface_count()
		if s0.gun_node is MeshInstance3D:
			gun_surf = (s0.gun_node as MeshInstance3D).mesh.get_surface_count()
	_gate("S2-SETUP", attached == n and sk != null and bound == sk.get_bone_count() - extra_bones and drawn == 2 and gun_surf == 1 and s0.hitboxes.filter(func(x): return x.get("fill") != true).size() == 10 and s0.muzzle != null and is_instance_valid(s0.muzzle),
		"attached %d of %d, bones bound %d of %d, meshes drawn %d (want 2), gun surfaces %d, hit boxes %d, muzzle %s, cleared %d, stats %s" % [attached, n, bound,
		sk.get_bone_count() - extra_bones if sk != null else -1, drawn, gun_surf, s0.hitboxes.size(), str(s0.muzzle != null and is_instance_valid(s0.muzzle)), int(SkinSoldier.stats.cleared_meshes), str(SkinSoldier.stats.why)])
	# DRAWS
	var per := (float(draws.get("main_on", 0)) - float(draws.get("main_off", 0))) / float(n)
	var per_all := (float(draws.get("all_on", 0)) - float(draws.get("all_off", 0))) / float(n)
	_gate("S2-DRAWS", per <= 3.0 and per > 0.0, "main pass %.2f draw calls per soldier (body + gun; gate <= 3) | with sun shadows %.2f, so shadows %.2f per soldier over the cascades (reported, target <= 1 per cascade) | raw %s n %d" % [per, per_all, per_all - per, str(draws), n])
	# SHADOW (r2)
	var mode := SkinSoldier.shadow_mode()
	var sh := per_all - per
	if mode == "proxy":
		_gate("S2-SHADOW", sh > 0.0 and sh <= 4.0 and proxy_n == 1 and int(SkinSoldier.stats.proxies) == n, "mode proxy: %.2f shadow draws per soldier (gate <= 4 = 1 per cascade), proxies %d of %d, camera %.0f m" % [sh, int(SkinSoldier.stats.proxies), n, camz])
	else:
		print("S2-SHADOW: REPORT mode %s: %.2f shadow draws per soldier, camera %.0f m (proxy %d)" % [mode, sh, camz, proxy_n])
	# GAIT
	_gate("S2-GAIT", gait_samples >= frames_want / 2 and gait_pos <= 0.01 and gait_ang <= 0.5, "max %.4f m, %.3f deg over %d skeleton updates" % [gait_pos, gait_ang, gait_samples])
	# HURT
	var body := SkinSoldier.body_of(s0)
	s0._tint(true)
	var h1 = body.get_instance_shader_parameter("hurt") if body != null else null
	var ov1 = body.material_overlay if body != null else null
	s0._tint(false)
	var h0 = body.get_instance_shader_parameter("hurt") if body != null else null
	_gate("S2-HURT", body != null and h1 != null and float(h1) == 1.0 and float(h0) == 0.0 and ov1 == null, "hurt on %s off %s overlay %s" % [str(h1), str(h0), str(ov1)])
	# SAME
	var tbl: Dictionary = SkinLook.table()
	var mrow: Dictionary = SkinLook.mesh_row(String(SkinLook.look(String(s0.get_meta("skin_look_v66", look))).get("mesh", "")))
	var worst := 0.0
	var matched := 0
	for row in mrow.get("hit_boxes", []):
		for hb in s0.hitboxes:
			if String((hb as Node).name) == "Hit_" + String(row.part):
				var cs := (hb as Node).get_child(0) as CollisionShape3D
				var c: Array = row.center
				var z: Array = row.size
				var dc: float = ((hb as Node3D).position - Vector3(c[0], c[1], c[2])).length()
				var dz: float = ((cs.shape as BoxShape3D).size - Vector3(z[0], z[1], z[2])).length()
				if maxf(dc, dz) > 0.001:
					print("S2-SAME detail %s: centre %s vs table %s, size %s vs table %s" % [String(row.part), str((hb as Node3D).position), str(c), str((cs.shape as BoxShape3D).size), str(z)])
				worst = maxf(worst, maxf(dc, dz))
				matched += 1
	var want := (mrow.get("hit_boxes", []) as Array).size()
	_gate("S2-SAME", want > 0 and matched == want and worst <= 0.001, "%d of %d hit boxes matched, worst %.4f m" % [matched, want, worst])
	print("S2-PROBE: %s (%d fail) look %s control '%s' shadow %s" % ["PASS" if fails == 0 else "FAIL", fails, look, SkinSoldier.control(), SkinSoldier.shadow_mode()])
	quit(0 if fails == 0 else 1)
