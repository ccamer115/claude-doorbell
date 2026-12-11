## PITESCAPE (citycoll_v68 v1.4, 10 Dec 2026): can anyone who drops into a damaged ruin's open hole climb back out? Fiction: a video game.
## Boots v66_desert_play_medium, then for every damaged city building (Cities/CityCollision/B*_damaged*) lays a 0.25 m grid in the
## building's own frame, reads the collision top straight down, finds pit cells (interior >= 1.5 m below the slab level = median interior
## top) and walks from each pit (a move = next cell, up <= PE_RISE 1.0 m (infantry jump clears 1.36 m), any drop) to the slab level.
## PITESCAPE PASS = every pit has a way out. Env PE_BOX "x0,z0,x1,z1" (default whole map), PE_RISE, PE_CELL.
## Red: REACH_CITYCOLL_CONTROL=nostair (the hole open, no stair) -> FAIL. citycoll off -> no pits (pits 0, PASS: the old lid).
extends SceneTree
const Terrain := preload("res://sim/v66/desert/terrain.gd")
var demo

func _initialize() -> void:
	var doc = JSON.parse_string(FileAccess.get_file_as_string("res://data/ui/tests_menu_v59.json"))
	for r in load("res://tests/v67net/net_row.gd")._rows(doc):
		if String(r.get("id", "")) == "v66_desert_play_medium":
			for k in (r.get("env", {}) as Dictionary):
				if OS.get_environment(String(k)) == "":
					OS.set_environment(String(k), String(r.env[k]))
	root.size = Vector2i(1280, 720)
	demo = (load("res://fps/scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(demo)
	_run.call_deferred()

func _env(k: String, d: String) -> String:
	return OS.get_environment(k) if OS.get_environment(k) != "" else d

func _loaded() -> bool:
	var dl = root.find_child("DesLoadV66", true, false)
	if dl == null:
		return bool(demo.get("desert_v66"))
	var sc = dl.get("screen")
	return sc == null or not is_instance_valid(sc) or bool(sc.get("lifted"))

func _run() -> void:
	var t0 := Time.get_ticks_msec()
	while not _loaded() and Time.get_ticks_msec() - t0 < 240000:
		await process_frame
	load("res://tests/v66common/unpause_v66.gd").unpause(demo)
	demo.set_paused(false)
	for i in 30:
		await physics_frame
	var cr := root.find_child("CityCollision", true, false)
	if cr == null:
		print("PITESCAPE no CityCollision")
		quit(1)
		return
	var rise := float(_env("PE_RISE", "1.0"))
	var cell := float(_env("PE_CELL", "0.25"))
	var bx := [-1e9, -1e9, 1e9, 1e9]
	if _env("PE_BOX", "") != "":
		var ps := _env("PE_BOX", "").split(",")
		bx = [float(ps[0]), float(ps[1]), float(ps[2]), float(ps[3])]
	# group bodies by building (a body over MAX_SHAPES continues as <name>_x)
	var groups := {}
	for b in cr.get_children():
		var nm := String(b.name)
		if nm.find("damaged") < 0 or not (b is StaticBody3D):
			continue
		var key := nm.trim_suffix("_x").trim_suffix("_x").trim_suffix("_x")
		if not groups.has(key):
			groups[key] = []
		groups[key].append(b)
	var pl: Node3D = demo.player
	var q := PhysicsRayQueryParameters3D.new()
	q.collide_with_areas = false
	q.exclude = [pl.get_rid()]
	var n_b := 0; var n_pit := 0; var n_trap := 0; var n_stair := 0; var n_win := 0
	for key in groups:
		var shapes: Array = []
		for b in groups[key]:
			for c in (b as Node).get_children():
				if c is CollisionShape3D and (c as CollisionShape3D).shape is BoxShape3D:
					shapes.append(c)
		if shapes.is_empty():
			continue
		var fr: Basis = (shapes[0] as CollisionShape3D).global_transform.basis.orthonormalized()
		var o: Vector3 = (shapes[0] as CollisionShape3D).global_position
		if o.x < bx[0] or o.x > bx[2] or o.z < bx[1] or o.z > bx[3]:
			continue
		var lo := Vector3(1e9, 1e9, 1e9); var hi := -lo
		for c in shapes:
			var cs := c as CollisionShape3D
			var h3: Vector3 = (cs.shape as BoxShape3D).size * 0.5
			for i in 8:
				var wp: Vector3 = cs.global_transform * Vector3(h3.x * (1 if i & 1 else -1), h3.y * (1 if i & 2 else -1), h3.z * (1 if i & 4 else -1))
				var lp: Vector3 = fr.inverse() * (wp - o)
				lo = lo.min(lp); hi = hi.max(lp)
		n_b += 1
		pl.global_position = o + Vector3(0, 120, 0)
		for i in 2:
			await physics_frame
		var space := pl.get_world_3d().direct_space_state
		# v2: grid over the footprint plus PE_PAD m of ground round it; a cell is free if some neighbour it can step/climb to
		# (up <= rise, any drop) is free; the outside ring is free. Trapped = a connected patch >= PE_AREA m2 that never becomes free.
		var pad := float(_env("PE_PAD", "1.5"))
		var nx := int((hi.x - lo.x + 2.0 * pad) / cell); var nz := int((hi.z - lo.z + 2.0 * pad) / cell)
		var top := PackedFloat32Array(); top.resize(nx * nz)
		var free := PackedByteArray(); free.resize(nx * nz)
		var qq: Array = []
		for iz in nz:
			for ix in nx:
				var lp := Vector3(lo.x - pad + (ix + 0.5) * cell, 0.0, lo.z - pad + (iz + 0.5) * cell)
				var wp := o + fr * lp
				q.from = Vector3(wp.x, o.y + hi.y + 5.0, wp.z)
				q.to = Vector3(wp.x, o.y + lo.y - 20.0, wp.z)
				var r := space.intersect_ray(q)
				top[iz * nx + ix] = (r.position.y if not r.is_empty() else o.y + lo.y - 20.0)
				if lp.x < lo.x - 0.5 or lp.x > hi.x + 0.5 or lp.z < lo.z - 0.5 or lp.z > hi.z + 0.5:
					free[iz * nx + ix] = 1
					qq.append(iz * nx + ix)
		var j := 0
		while j < qq.size():
			var c1: int = qq[j]; j += 1
			for dd in [[1, 0], [-1, 0], [0, 1], [0, -1]]:
				var x2: int = c1 % nx + dd[0]; var z2: int = c1 / nx + dd[1]
				if x2 < 0 or z2 < 0 or x2 >= nx or z2 >= nz:
					continue
				var c2 := z2 * nx + x2
				if free[c2] == 0 and top[c1] - top[c2] <= rise:
					free[c2] = 1; qq.append(c2)
		var pits := 0; var traps := 0
		var min_cells := int(float(_env("PE_AREA", "1.0")) / (cell * cell))
		for s0 in nx * nz:
			if free[s0] != 0:
				continue
			var comp := [s0]; free[s0] = 2
			var k := 0
			var ymin := top[s0]; var ymax := top[s0]
			while k < comp.size():
				var c0: int = comp[k]; k += 1
				ymin = minf(ymin, top[c0]); ymax = maxf(ymax, top[c0])
				for dd in [[1, 0], [-1, 0], [0, 1], [0, -1]]:
					var x2: int = c0 % nx + dd[0]; var z2: int = c0 / nx + dd[1]
					if x2 < 0 or z2 < 0 or x2 >= nx or z2 >= nz:
						continue
					var c2 := z2 * nx + x2
					if free[c2] == 0:
						free[c2] = 2; comp.append(c2)
			if comp.size() < min_cells:
				continue
			pits += 1
			# v3: a top-down height map cannot see windows. Damaged storeys keep their window openings open in collision (sill 0.95 m):
			# from up to 40 cells of the patch, horizontal rays in 8 directions at sill+0.25 and sill+1.0 (sill 0, 0.5, 0.95, 1.2) that
			# both reach past the building = a way out through a window or a gap.
			var reach := (hi - lo).length() + 2.0
			var win := false
			var stp := maxi(1, comp.size() / 40)
			for ci in range(0, comp.size(), stp):
				if win:
					break
				var c3: int = comp[ci]
				var lp3 := Vector3(lo.x - pad + (c3 % nx + 0.5) * cell, 0.0, lo.z - pad + (c3 / nx + 0.5) * cell)
				var wp3 := o + fr * lp3
				for a8 in 8:
					if win:
						break
					var dirv := fr * Vector3(cos(a8 * PI / 4.0), 0.0, sin(a8 * PI / 4.0))
					for sill in [0.0, 0.5, 0.95, 1.2]:
						var ok2 := true
						for hh in [0.25, 1.0]:
							var p0 := Vector3(wp3.x, top[c3] + sill + hh, wp3.z)
							q.from = p0
							q.to = p0 + dirv * reach
							if not space.intersect_ray(q).is_empty():
								ok2 = false
								break
						if ok2:
							win = true
							break
			if win:
				n_win += 1
				continue
			traps += 1
			if n_trap + traps <= 25:
				print("PITESCAPE TRAP %s at %s: %.1f m2 enclosed, floor y %.2f..%.2f, no climb <= %.1f m out" % [key, str(o.snapped(Vector3.ONE)), comp.size() * cell * cell, ymin, ymax, rise])
		n_pit += pits; n_trap += traps
		if pits > traps and pits > 0:
			n_stair += 1
	print("PITESCAPE done buildings %d enclosed %d out-by-window %d trapped %d (citycoll %s control %s)" % [n_b, n_pit, n_win, n_trap, OS.get_environment("REACH_CITYCOLL_V68"), OS.get_environment("REACH_CITYCOLL_CONTROL")])
	print("PITESCAPE %s" % ("PASS" if n_trap == 0 and n_b > 0 else "FAIL"))
	quit(0)
