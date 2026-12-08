extends SceneTree
## EDGECAPS_V68 #95: the game loader (fps/v68/edgecaps/edgecaps.gd) on its own, with its reds. A site node with the Rear95Ramp body built exactly as
## fps/v66/desert/pelsite.gd _add_ramp95 builds it (data/v68/pelsite_rear95_ramp.json, layer 512, both faces), then:
##   A switch off            -> 0 caps                 (red for B)
##   B switch on             -> 13 caps on Rear95Ramp (95e: 4 patches + 9 crease cylinders r 0.06): the lip cap (its top over the ramp: rays down hit the cap first wherever it lifts),
##                              the #95b walk-up fillet (EdgeCapV68_2, tools/fillet95.py), the #95c port-side sand fill (EdgeCapV68_3) and the
##                              #95c lip cone on the ramp's +x side (EdgeCapV68_4, tools/lipcone95.py)
##   F the fillet             -> rays down over it hit it; no face steeper than 38 deg (Claude1 6233497100: at or under ~38)
##   G the fillet vs the drawn sand drift (PELSITE_a_HULL_DRIFT_TRENCH, placed as pelsite.gd places it under the hull piece): every fillet face
##                              centre within 3 cm over to 8 cm under the drawn sand, 80% within 2.5 cm (its outer 0.25 m band dives under the floor)
##   P the port fill          -> rays down over it land on it (it is the sand's walk surface; its faces follow the drawn sand, steep ones too)
##   Q the port fill vs the drawn sand: faces a foot can stand on (<= 40 deg) 88%+ within 3 cm and never over 5 cm above it; no face over
##                              8.5 cm above it (no invisible step); median 1-3 cm over (Claude1 03:09Z: what you see is what you walk on)
##   L the lip cone           -> a 2.5 cm ray grid over the ramp's lip (hull frame x -0.75..0.6, z -9.9..-8.3): under 1.5% of the top is
##                              steeper than 45.5 deg; red: the same grid with the lip cone disabled must be over 5% (the ramp's 64-74 deg lip)
##   C a changed ramp file    -> 0 caps, refused        (the stamp guard: a cap file whose stamp differs is refused)
##   D no Rear95Ramp body     -> 0 caps, refused
##   godot --headless --path . --script res://tests/v68/edgecaps/probe_loader95.gd
const L = preload("res://fps/v68/edgecaps/edgecaps.gd")
var fails := 0

func _initialize() -> void:
	_run.call_deferred()

func _site(with_ramp: bool) -> Node3D:
	var site := Node3D.new()
	site.name = "PelicanCrashSiteV66"
	root.add_child(site)
	if with_ramp:
		var d = JSON.parse_string(FileAccess.get_file_as_string("res://data/v68/pelsite_rear95_ramp.json"))
		var v: Array = d["verts"]
		var ix: Array = d["tris"]
		var faces := PackedVector3Array()
		faces.resize(ix.size())
		for i in ix.size():
			var k := int(ix[i]) * 3
			faces[i] = Vector3(float(v[k]), float(v[k + 1]), float(v[k + 2]))
		var sh := ConcavePolygonShape3D.new()
		sh.backface_collision = true
		sh.set_faces(faces)
		var body := StaticBody3D.new()
		body.name = "Rear95Ramp"
		body.collision_layer = 512
		site.add_child(body)
		var cs := CollisionShape3D.new()
		cs.shape = sh
		body.add_child(cs)
	return site

func _check(name: String, ok: bool, what: String) -> void:
	print("LOADER95 %s %s: %s" % [name, "ok" if ok else "FAIL", what])
	if not ok: fails += 1

func _run() -> void:
	OS.set_environment("REACH_EDGECAPS_V68", "off")
	var s := _site(true)
	var n := L.apply(s, "pelsite95")
	_check("A_off", n == 0 and s.get_node("Rear95Ramp").get_child_count() == 1, "switch off adds %d caps" % n)
	s.free()
	OS.set_environment("REACH_EDGECAPS_V68", "on")
	s = _site(true)
	n = L.apply(s, "pelsite95")
	var cap := s.get_node_or_null("Rear95Ramp/EdgeCapV68_1") as CollisionShape3D
	var tris := (cap.shape as ConcavePolygonShape3D).get_faces().size() / 3 if cap != null else 0
	var fil := s.get_node_or_null("Rear95Ramp/EdgeCapV68_2") as CollisionShape3D
	var ftris := (fil.shape as ConcavePolygonShape3D).get_faces().size() / 3 if fil != null else 0
	var prt := s.get_node_or_null("Rear95Ramp/EdgeCapV68_3") as CollisionShape3D
	var ptris := (prt.shape as ConcavePolygonShape3D).get_faces().size() / 3 if prt != null else 0
	var lcn := s.get_node_or_null("Rear95Ramp/EdgeCapV68_4") as CollisionShape3D
	var ltris := (lcn.shape as ConcavePolygonShape3D).get_faces().size() / 3 if lcn != null else 0
	var ncy := 0   # 95e: the bay-floor crease cylinders (CylinderShape3D) after the 4 patches
	for c in s.get_node("Rear95Ramp").get_children():
		if c is CollisionShape3D and (c as CollisionShape3D).shape is CylinderShape3D: ncy += 1
	_check("B_on", n == 13 and ncy == 9 and tris > 400 and ftris > 100 and ptris > 500 and ltris > 3000, "switch on adds %d caps (lip cap %d tris, fillet %d, port fill %d, lip cone %d; 95e crease cylinders %d)" % [n, tris, ftris, ptris, ltris, ncy])
	# the cap is the top surface where it lifts: rays straight down over its faces hit a point at or above the ramp alone
	for i in 3: await physics_frame
	var space := s.get_world_3d().direct_space_state
	var faces := (cap.shape as ConcavePolygonShape3D).get_faces() if cap != null else PackedVector3Array()
	var above := 0
	var tried := 0
	var lift_max := 0.0
	var site_xf := s.global_transform
	cap.disabled = true
	await physics_frame
	var ramp_y := {}
	for t in range(0, faces.size(), 3 * 7):
		var c: Vector3 = site_xf * ((faces[t] + faces[t + 1] + faces[t + 2]) / 3.0)
		var h := space.intersect_ray(PhysicsRayQueryParameters3D.create(c + Vector3(0, 0.6, 0), c - Vector3(0, 0.6, 0), 512))
		if not h.is_empty(): ramp_y[t] = (h.position as Vector3).y
	cap.disabled = false
	await physics_frame
	for t in ramp_y:
		var c: Vector3 = site_xf * ((faces[t] + faces[t + 1] + faces[t + 2]) / 3.0)
		var h := space.intersect_ray(PhysicsRayQueryParameters3D.create(c + Vector3(0, 0.6, 0), c - Vector3(0, 0.6, 0), 512))
		if h.is_empty(): continue
		tried += 1
		var dy := (h.position as Vector3).y - float(ramp_y[t])
		if dy >= -0.0005: above += 1
		lift_max = maxf(lift_max, dy)
	_check("B_top", tried > 30 and above == tried and lift_max < 0.12, "%d of %d rays over the cap land on or above the ramp (max lift %.3f m)" % [above, tried, lift_max])
	await _fillet(s, fil, prt, lcn)
	s.free()
	# C: a cap file whose stamp names a different ramp (as after a ramp change)
	var d = JSON.parse_string(FileAccess.get_file_as_string("res://data/v68/edgecaps/pelsite95.json"))
	d["stamp"]["res://data/v68/pelsite_rear95_ramp.json"] = "0".repeat(64)
	var f := FileAccess.open("res://data/v68/edgecaps/pelsite95_redstamp.json", FileAccess.WRITE)
	f.store_string(JSON.stringify(d))
	f.close()
	s = _site(true)
	var before := L.refused.size()
	n = L.apply(s, "pelsite95_redstamp")
	_check("C_stamp", n == 0 and L.refused.size() == before + 1, "a changed ramp file: %d caps, refused %d" % [n, L.refused.size() - before])
	DirAccess.remove_absolute(ProjectSettings.globalize_path("res://data/v68/edgecaps/pelsite95_redstamp.json"))
	s.free()
	s = _site(false)
	before = L.refused.size()
	n = L.apply(s, "pelsite95")
	_check("D_nobody", n == 0 and L.refused.size() > before, "no Rear95Ramp body: %d caps" % n)
	s.free()
	print("LOADER95: %s (%d fails)" % ["PASS" if fails == 0 else "FAIL", fails])
	quit(0 if fails == 0 else 1)

## F and G: the #95b fillet on its own, then against the drawn drift
func _fillet(s: Node3D, fil: CollisionShape3D, prt: CollisionShape3D, lcn: CollisionShape3D) -> void:
	var faces := (fil.shape as ConcavePolygonShape3D).get_faces() if fil != null else PackedVector3Array()
	var space := s.get_world_3d().direct_space_state
	var hit := 0
	var steep := 0.0
	var C := PackedVector3Array()
	for t in range(0, faces.size(), 3):
		var c: Vector3 = s.global_transform * ((faces[t] + faces[t + 1] + faces[t + 2]) / 3.0)
		C.append(c)
		var nrm := (faces[t + 1] - faces[t]).cross(faces[t + 2] - faces[t]).normalized()
		steep = maxf(steep, rad_to_deg(acos(absf(nrm.y))))
		var h := space.intersect_ray(PhysicsRayQueryParameters3D.create(c + Vector3(0, 0.3, 0), c - Vector3(0, 0.3, 0), 512))
		if not h.is_empty() and absf((h.position as Vector3).y - c.y) < 0.002: hit += 1
	_check("F_fillet", C.size() > 100 and hit == C.size() and steep <= 38.1, "%d of %d rays over the fillet land on it; steepest face %.1f deg" % [hit, C.size(), steep])
	# the drawn drift, as pelsite.gd places it: a child of the hull piece node (layout pos + yaw), on a layer of its own for the rays
	var base := "res://assets/official/UNSC/environment/dfb01-pelican-crash-site/v1/"
	var lay = JSON.parse_string(FileAccess.get_file_as_string(base + "PELSITE_a_trench_layout.json")) if FileAccess.file_exists(base + "PELSITE_a_trench_layout.json") else null
	var drift: Node3D = null
	var hx := Transform3D.IDENTITY
	if lay != null:
		for p in lay["pieces"]:
			if String(p["id"]) != "hull" or p.get("drift") == null: continue
			var pos: Array = p["pos"]
			hx = Transform3D(Basis(Vector3.UP, deg_to_rad(float(p["yaw_deg"]))), Vector3(float(pos[0]), float(pos[1]), float(pos[2])))
			var dp := base + "glb/" + String(p["drift"]).get_file()
			if ResourceLoader.exists(dp): drift = (load(dp) as PackedScene).instantiate() as Node3D
			elif FileAccess.file_exists(dp):   # a raw glb (the cloud copy, not imported)
				var doc := GLTFDocument.new()
				var st := GLTFState.new()
				if doc.append_from_file(ProjectSettings.globalize_path(dp), st) == OK: drift = doc.generate_scene(st) as Node3D
	if drift == null:
		_check("G_drawn", false, "no drawn drift (layout or PELSITE_a_HULL_DRIFT_TRENCH.glb missing)")
		return
	var hn := Node3D.new()
	s.add_child(hn)
	hn.transform = hx
	hn.add_child(drift)
	var body := StaticBody3D.new()
	body.collision_layer = 1 << 19
	s.add_child(body)
	for mi in drift.find_children("*", "MeshInstance3D", true, false):
		var m := mi as MeshInstance3D
		if m.mesh == null: continue
		var cs := CollisionShape3D.new()
		var sh := ConcavePolygonShape3D.new()
		sh.backface_collision = true
		sh.set_faces(m.mesh.get_faces())
		cs.shape = sh
		body.add_child(cs)
		cs.global_transform = m.global_transform
	for i in 3: await physics_frame
	var n := 0
	var near := 0
	var lo := 1e9
	var hi := -1e9
	for c in C:
		var h := space.intersect_ray(PhysicsRayQueryParameters3D.create(c + Vector3(0, 1.0, 0), c - Vector3(0, 1.0, 0), 1 << 19))
		if h.is_empty(): continue
		var dy: float = c.y - (h.position as Vector3).y
		n += 1
		lo = minf(lo, dy)
		hi = maxf(hi, dy)
		if absf(dy) <= 0.025: near += 1
	_check("G_drawn", n > 100 and n >= C.size() * 0.9 and lo >= -0.08 and hi <= 0.03 and near >= n * 0.8,
		"%d of %d fillet face centres over the drawn drift: %.1f to %+.1f cm from it, %d within 2.5 cm" % [n, C.size(), lo * 100.0, hi * 100.0, near])
	# P / Q: the #95c port fill on its own, then against the drawn sand
	var pf := (prt.shape as ConcavePolygonShape3D).get_faces() if prt != null else PackedVector3Array()
	var on_it := 0
	var PC := PackedVector3Array()
	var PS := PackedFloat32Array()
	for t in range(0, pf.size(), 3):
		var c: Vector3 = s.global_transform * ((pf[t] + pf[t + 1] + pf[t + 2]) / 3.0)
		PC.append(c)
		var nrm := (pf[t + 1] - pf[t]).cross(pf[t + 2] - pf[t]).normalized()
		PS.append(rad_to_deg(acos(absf(nrm.y))))
		var h := space.intersect_ray(PhysicsRayQueryParameters3D.create(c + Vector3(0, 0.3, 0), c - Vector3(0, 0.3, 0), 512))
		if not h.is_empty() and (h.position as Vector3).y >= c.y - 0.002: on_it += 1
	_check("P_port", PC.size() > 500 and on_it == PC.size(), "%d of %d rays over the port fill land on it (or on a cap over it)" % [on_it, PC.size()])
	var dys := []
	var fn := 0
	var fin := 0
	var fmax := -1e9
	var amax := -1e9
	for i in PC.size():
		var c: Vector3 = PC[i]
		var h := space.intersect_ray(PhysicsRayQueryParameters3D.create(c + Vector3(0, 1.5, 0), c - Vector3(0, 1.5, 0), 1 << 19))
		if h.is_empty(): continue
		var dy: float = c.y - (h.position as Vector3).y
		dys.append(dy)
		amax = maxf(amax, dy)
		if PS[i] <= 40.0:
			fn += 1
			fmax = maxf(fmax, dy)
			if absf(dy) <= 0.03: fin += 1
	dys.sort()
	var med: float = dys[dys.size() / 2] if dys.size() > 0 else 99.0
	_check("Q_port_drawn", dys.size() >= PC.size() * 0.9 and fn > 200 and fin >= fn * 0.88 and fmax <= 0.05 and amax <= 0.085 and med >= 0.01 and med <= 0.03,
		"%d of %d port fill face centres over the drawn sand: median %+.1f cm; faces a foot can stand on: %d of %d within 3 cm, highest %+.1f cm; highest of all %+.1f cm" % [dys.size(), PC.size(), med * 100.0, fin, fn, fmax * 100.0, amax * 100.0])
	# L: the lip cone, a ray grid over the ramp's lip in the hull frame (the drift's parent, hx), with it and (red) without it
	if lcn == null:
		_check("L_lipcone", false, "no lip cone (EdgeCapV68_4)")
		body.free()
		hn.free()
		return
	var r1 := _lip_grid(space, s, hx)
	lcn.disabled = true
	await physics_frame
	await physics_frame
	var r0 := _lip_grid(space, s, hx)
	lcn.disabled = false
	await physics_frame
	_check("L_lipcone", r1.n > 2000 and r1.steep < r1.n * 0.015 and r0.steep > r0.n * 0.05,
		"ray grid over the ramp's lip: %d hits, %d (%.1f%%) steeper than 45.5 deg, steepest %.0f deg (red, lip cone off: %d of %d, %.1f%%, steepest %.0f deg)" % [r1.n, r1.steep, 100.0 * r1.steep / maxf(r1.n, 1), r1.mx, r0.steep, r0.n, 100.0 * r0.steep / maxf(r0.n, 1), r0.mx])
	body.free()
	hn.free()

func _lip_grid(space: PhysicsDirectSpaceState3D, s: Node3D, hx: Transform3D) -> Dictionary:
	var n := 0
	var steep := 0
	var mx := 0.0
	var x := -0.7375
	while x < 0.6:
		var z := -9.8875
		while z < -8.3:
			var p: Vector3 = s.global_transform * (hx * Vector3(x, 2.2, z))
			var h := space.intersect_ray(PhysicsRayQueryParameters3D.create(p, p - Vector3(0, 2.5, 0), 512))
			if not h.is_empty():
				n += 1
				var d := rad_to_deg(acos(clampf(absf((h.normal as Vector3).y), 0.0, 1.0)))
				mx = maxf(mx, d)
				if d > 45.5: steep += 1
			z += 0.025
		x += 0.025
	return {"n": n, "steep": steep, "mx": mx}
