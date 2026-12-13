extends SceneTree
const HF := preload("res://fps/v70/hitfill/hitfill.gd")
const SH := preload("res://fps/soldier_draw/soldier_hits.gd")
const HB := preload("res://fps/soldier_draw/hit_box.gd")
const FS := preload("res://fake_soldier.gd")
var docs := {}
var done := false
func first_mesh(n):
	if n is MeshInstance3D: return n
	for c in n.get_children():
		if c is MeshInstance3D: return c
	return null
func make(f, on, pose_seed):
	var s: Node3D = FS.new(); root.add_child(s)
	var doc := GLTFDocument.new(); var st := GLTFState.new()
	doc.append_from_file(ProjectSettings.globalize_path("res://glb/%s.glb" % f), st)
	var model: Node3D = doc.generate_scene(st); s.add_child(model)
	if pose_seed > 0:
		var rng := RandomNumberGenerator.new(); rng.seed = pose_seed
		for jn in ["ArmL","ArmR","ForearmL","ForearmR","LegL","LegR","ShinL","ShinR","Torso","Chest","Neck","Head"]:
			var jj = model.find_child(jn, true, false)
			if jj: jj.rotation = Vector3(rng.randf_range(-1.2,0.6), rng.randf_range(-0.4,0.4), rng.randf_range(-0.5,0.5))
	var parts := {}
	for pn in ["Head","Torso","ArmL","ArmR","LegL","LegR","ForearmL","ForearmR","ShinL","ShinR","FootL","FootR"]:
		var n = model.find_child(pn, true, false)
		if n != null: parts[pn] = n
	var hit_parts: Array = ["Head","Torso","ArmL","ArmR","LegL","LegR"]
	for kn in ["ForearmL","ForearmR","ShinL","ShinR"]:
		if parts.has(kn): hit_parts.append(kn)
	var fill: Dictionary = HF.extra("cov_elite") if on else {}
	var fill_nodes := {}; var built := {}
	for fn in fill:
		var fnode = parts.get(fn) if parts.has(fn) else model.find_child(String(fn), true, false)
		if fnode is Node3D and not hit_parts.has(fn):
			hit_parts.append(fn); fill_nodes[fn] = fnode
	for pn in hit_parts:
		var node: Node3D = fill_nodes.get(pn) if fill_nodes.has(pn) else parts[pn]
		var mesh = first_mesh(node)
		if mesh == null: continue
		var box: AABB = (node.global_transform.affine_inverse() * mesh.global_transform) * mesh.mesh.get_aabb()
		if fill_nodes.has(pn):
			box = HF.clip(box, node, fill[pn], built)
			if box.size == Vector3.ZERO: continue
		built[pn] = [node, box]
		var body = HB.new(); body.name = "Hit_" + pn
		body.set_meta("m02_soldier", s); body.set_meta("part", pn)
		body.half = box.size * 0.5; body.fill = fill_nodes.has(pn)
		node.add_child(body); body.position = box.get_center()
		s.hitboxes.append(body)
	return s
func zone(r):
	return "miss" if r.is_empty() else String((r.collider as Node).get_meta("part"))
func stepped(space, a, v, g, dt, maxt):
	var p = a; var vel = v; var t = 0.0
	while t < maxt:
		var nv = vel + g*dt; var np = p + vel*dt + 0.5*g*dt*dt
		var r = SH.ray(space, PhysicsRayQueryParameters3D.create(p, np, 32))
		if not r.is_empty(): return zone(r)
		p = np; vel = nv; t += dt
	return "miss"
func _physics_process(_d):
	if done: return true
	done = true
	var space = root.world_3d.direct_space_state
	var t0 = Time.get_ticks_msec()
	var grand := {}
	for f in ["Highborn_R7_1_Penitent","Highborn_R7_8_ThroneGuard","cov_elite"]:
		for ps in [0, 11, 22]:
			var so = make(f, false, ps); var sn = make(f, true, ps)
			var res := {}
			for arm in [so, sn]:
				for s2 in [so, sn]: SH.unregister(s2)
				SH.register(arm)
				SH._g_frame = -1
				var out := []
				# 1 hitscan, 2-5 stepped straight (bolt 40 m/s, round 300 m/s, short 0.1 m steps), 6 grenade arc (18 m/s, gravity), 7 shape spheres
				for view in ["front","behind","side"]:
					for yi in range(0, 54):
						for hi in range(-18, 19):
							var y = yi*0.05; var h = hi*0.05
							var a: Vector3; var d: Vector3
							if view == "front": a = Vector3(h,y,6); d = Vector3(0,0,-1)
							elif view == "behind": a = Vector3(h,y,-6); d = Vector3(0,0,1)
							else: a = Vector3(6,y,h); d = Vector3(-1,0,0)
							out.append(zone(SH.ray(space, PhysicsRayQueryParameters3D.create(a, a + d*20, 32))))
							out.append(stepped(space, a, d*40, Vector3.ZERO, 1.0/60, 0.5))
							out.append(stepped(space, a, d*300, Vector3.ZERO, 1.0/60, 0.1))
							out.append(stepped(space, a, d*6, Vector3.ZERO, 1.0/60, 2.0))
							# grenade: aimed so its arc passes this grid point at x=0 plane (start 6 m away, 0.4 s flight)
							var tt = 6.0/15.0; var g = Vector3(0,-9.8,0)
							var a2 = a - Vector3(0, 0.5*g.y*tt*tt, 0) * 0 ; var v2 = d*15 - g*tt*0.5
							a2 = a + Vector3(0, 0, 0)
							out.append(stepped(space, a2 - Vector3(0,0,0), v2, g, 1.0/60, 1.0))
				for yi in range(0, 27):
					for hi in range(-9, 10):
						for zi in range(-6, 7):
							var q := PhysicsShapeQueryParameters3D.new(); var sp := SphereShape3D.new(); sp.radius = 0.3
							q.shape = sp; q.transform = Transform3D(Basis(), Vector3(hi*0.1, yi*0.1, zi*0.1)); q.collision_mask = 32
							var r = SH.shape(space, q, 32)
							var names = r.map(func(x): return String((x.collider as Node).get_meta("part")))
							names.sort()
							out.append(",".join(names))
				res[arm] = out
			var A: Array = res[so]; var B: Array = res[sn]
			var kinds = ["hitscan","bolt40","round300","slow6","grenade"]
			var c := {}
			for i in A.size():
				if A[i] == B[i]: continue
				var path = "shape" if i >= 5*3*54*37 else kinds[i % 5]
				var key = path + ":" + (("miss->extra" if A[i] == "miss" and B[i] in ["Chest","Neck","FootL","FootR"] else "BAD " + A[i] + "->" + B[i]) if path != "shape" else "BAD shape")
				c[key] = c.get(key, 0) + 1
				grand[key] = grand.get(key, 0) + 1
			print(f, " pose ", ps, " paths ", A.size(), " changes ", c)
			for s2 in [so, sn]: SH.unregister(s2); s2.queue_free()
	print("TOTAL ", grand, " in ", (Time.get_ticks_msec()-t0)/1000.0, " s")
	quit()
	return true
