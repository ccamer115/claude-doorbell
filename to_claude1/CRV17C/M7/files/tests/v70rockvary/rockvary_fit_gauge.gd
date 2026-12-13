## V70 ROCKVARY collision-vs-drawn gauge (CRV17C M7, Claude1 check 18:35Z). Fiction: a video game.
## The rockfit_gauge.gd method (tests/v68rockfit) at node level: the REAL desert_game_node.gd builds its rock MultiMeshes (_rocks) and its
## near-player rock bodies (_rock_bodies) with the switches as the game has them; the DRAWN rock is laid as a triangle body on a spare layer
## from the MultiMesh's own instance transform (what the GPU draws, not a recomputed one); straight-down rays every 0.25 m over each rock's
## footprint (+1 m) compare the collision top (layer 1) with the drawn top. The rock's bedding height (props y) stands in for the sand.
## Why node level: the full desert boot needs the vehicle/soldier art and .so files the cloud lacks; this builds the same nodes with the same code.
## Rows (boulders + outcrops; cliffs reported):
##   FIT-SHELF  collision standing above anything drawn: worst <= 0.30 m on every tested rock (the V68_2 invisible-rock fault was 1.2-6.4 m)
##   FIT-MISS   drawn rock above the collision: worst <= 0.30 m
##   FIT-SCALED with rockvary on, the tested rocks really are scaled/tilted (else the row proves nothing)
## Part 3 (L4 follow-up), POP rows: 200 player spots on the rock field; bodies the game builds (rock_bodies, 300 m) vs rocks drawn under
## Godot 4.7.2's visibility rule for these batches (camera to the batch AABB centre < range end; 850-950 m = hysteresis band, counted apart).
## Arms: FIT_ARM=on (default, switches as data) | off (REACH_ROCKVARY_V70=off) | red_unitbody (draw with rockvary, bodies built unit scale = the RED).
## Rim ground: REACH_DESERTRIM_V67=on unless set (the demo ground).
extends SceneTree

const RV := preload("res://fps/v70/rockvary/rockvary.gd")
const DRAWN_LAYER := 1 << 19
var fails := 0
var arm := "on"


func _gate(name: String, ok: bool, detail: String) -> void:
	print("%s %s  %s" % [name, "PASS" if ok else "FAIL", detail])
	if not ok:
		fails += 1


func _initialize() -> void:
	arm = OS.get_environment("FIT_ARM") if OS.get_environment("FIT_ARM") != "" else "on"
	if OS.get_environment("REACH_DESERTRIM_V67") == "":
		OS.set_environment("REACH_DESERTRIM_V67", "on")
	if arm == "off":
		OS.set_environment("REACH_ROCKVARY_V70", "off")
	_run.call_deferred()


func _frames(n: int) -> void:
	for i in n:
		await physics_frame


func _run() -> void:
	var fake := GDScript.new()
	fake.source_code = "extends Node\nvar player: Node3D\n"
	fake.reload()
	var game: Node = fake.new()
	var pl := CharacterBody3D.new()
	root.add_child(pl)
	game.player = pl
	root.add_child(game)
	var dg = load("res://fps/v66/desert/desert_game_node.gd").new()
	dg.game = game
	if arm == "red_unitbody":
		RV.override = 1
	dg._rocks()
	print("FIT arm %s | rockvary on() %s | rockfit %s | rocks %d" % [arm, RV.on(), load("res://fps/v68/rockfit/rockfit.gd").on(), dg.rock_list.size()])
	if arm == "red_unitbody":
		RV.override = 0   # the RED: the bodies are built the old way (unit scale, upright) under rocks drawn with rockvary
	# index the drawn instances: (mesh, x, z) -> global transform, and rock -> its batch
	var mesh_kind := {}
	for mn in ["dfb_rock_boulder_cleat_R1", "dfb_rock_boulder_sail_R1", "dfb_rock_boulder_table_R1", "dfb_rock_outcrop_keel_R1", "dfb_rock_outcrop_saddle_R1", "dfb_rock_outcrop_stair_R1", "dfb_rock_cliff_brow_R1", "dfb_rock_cliff_flute_R1", "dfb_rock_cliff_ramp_R1"]:
		var path := "res://assets/candidates/astra/dfb01_r1/%s.glb" % mn
		if ResourceLoader.exists(path):
			var inst: Node = (load(path) as PackedScene).instantiate()
			var mi := inst.find_children("*", "MeshInstance3D", true, false)[0] as MeshInstance3D
			mesh_kind[mi.mesh] = [mn, mi.mesh]
			inst.free()
	var drawn := {}
	var batch_of := {}
	var batches := []
	for c in dg.get_children():
		if c is MultiMeshInstance3D:
			var mmi := c as MultiMeshInstance3D
			var mm := mmi.multimesh
			if not mesh_kind.has(mm.mesh):
				continue
			var mn: String = mesh_kind[mm.mesh][0]
			batches.append(mmi)
			for k in mm.instance_count:
				var g: Transform3D = mmi.transform * mm.get_instance_transform(k)
				var key := "%s|%d|%d" % [mn, int(round(g.origin.x * 4.0)), int(round(g.origin.z * 4.0))]
				drawn[key] = g
				batch_of[key] = mmi
	print("FIT drawn instances %d in %d batches" % [drawn.size(), batches.size()])
	var world := Node3D.new()
	root.add_child(world)
	var per := int(OS.get_environment("FIT_PER")) if OS.get_environment("FIT_PER") != "" else 6
	var rl: Array = dg.rock_list
	var by_kind := {}
	for i in rl.size():
		var r: Dictionary = rl[i]
		var mn := String(r["mesh"])
		if (by_kind.get(mn, []) as Array).size() >= per:
			continue
		var x := float(r["x"]); var z := float(r["z"])
		var lonely := true
		var gk := Vector2i(int(floor(x / 100.0)), int(floor(z / 100.0)))
		for gx in range(gk.x - 1, gk.x + 2):
			for gz in range(gk.y - 1, gk.y + 2):
				for j in dg.rock_grid.get(Vector2i(gx, gz), []):
					if j != i and Vector2(float(rl[j]["x"]) - x, float(rl[j]["z"]) - z).length() < 12.0 + 0.5 * float((r["dim"] as Array)[0]):
						lonely = false
		if lonely:
			if not by_kind.has(mn):
				by_kind[mn] = []
			by_kind[mn].append(i)
	var worst_shelf := 0.0
	var worst_miss := 0.0
	var worst_at := ""
	var cliff_worst := 0.0
	var n_scaled := 0
	var n_rocks := 0
	var kinds := by_kind.keys()
	kinds.sort()
	var space := pl.get_world_3d().direct_space_state
	for mn in kinds:
		var k_shelf := 0.0
		var k_miss := 0.0
		for i in by_kind[mn]:
			var r: Dictionary = rl[i]
			var x := float(r["x"]); var z := float(r["z"]); var y0 := float(r["y"])
			pl.global_position = Vector3(x + 40.0, y0 + 2.0, z)
			for b in world.get_children():
				b.queue_free()
			dg.rock_bodies.clear()
			dg._rock_bodies()
			for b in dg.get_children():
				if b is StaticBody3D:
					dg.remove_child(b)
					world.add_child(b)
			# find this rock's drawn instance (same mesh, same x/z to 0.25 m)
			var key := "%s|%d|%d" % [mn, int(round(x * 4.0)), int(round(z * 4.0))]
			if not drawn.has(key):
				print("FIT no drawn instance for %s #%d" % [mn, i])
				fails += 1
				continue
			var xf: Transform3D = drawn[key] * Transform3D()
			if absf(xf.basis.x.length() - 1.0) > 0.01 or absf(xf.basis.y.length() - 1.0) > 0.01 or xf.basis.y.normalized().dot(Vector3.UP) < 0.9995:
				n_scaled += 1
			var ref := StaticBody3D.new()
			ref.collision_layer = DRAWN_LAYER
			ref.collision_mask = 0
			var cs := CollisionShape3D.new()
			var cp := ConcavePolygonShape3D.new()
			cp.set_faces(((batch_of[key] as MultiMeshInstance3D).multimesh.mesh as Mesh).get_faces())
			cp.backface_collision = true
			cs.shape = cp
			ref.add_child(cs)
			world.add_child(ref)
			ref.global_transform = xf
			await _frames(2)
			if OS.get_environment("FIT_DEBUG") != "":
				var bb = dg.rock_bodies.get(i)
				print("DBG ", mn, " drawn ", xf, " body ", (bb as Node3D).global_transform if bb != null else null, " shape ", ((bb as Node).get_child(0) as Node3D).transform if bb != null else null)
			var dm: Array = r["dim"]
			var ext := 0.5 * maxf(float(dm[0]), float(dm[2])) + 1.0
			var q := PhysicsRayQueryParameters3D.new()
			q.collide_with_areas = false
			q.exclude = [pl.get_rid()]
			var r_shelf := 0.0
			var r_miss := 0.0
			var u := -ext
			while u <= ext:
				var v := -ext
				while v <= ext:
					q.from = Vector3(x + u, y0 + float(dm[1]) * 1.6 + 3.0, z + v)
					q.to = Vector3(x + u, y0 - 3.0, z + v)
					q.collision_mask = 1
					var hc := space.intersect_ray(q)
					q.collision_mask = DRAWN_LAYER
					var hd := space.intersect_ray(q)
					var cy: float = maxf((hc.position as Vector3).y, y0) if not hc.is_empty() else y0
					var dy: float = maxf((hd.position as Vector3).y, y0) if not hd.is_empty() else y0
					r_shelf = maxf(r_shelf, cy - dy)
					r_miss = maxf(r_miss, dy - cy)
					v += 0.25
				u += 0.25
			ref.queue_free()
			n_rocks += 1
			k_shelf = maxf(k_shelf, r_shelf)
			k_miss = maxf(k_miss, r_miss)
			if mn.contains("cliff"):
				cliff_worst = maxf(cliff_worst, maxf(r_shelf, r_miss))
			else:
				if r_shelf > worst_shelf:
					worst_at = "%s #%d" % [mn, i]
				worst_shelf = maxf(worst_shelf, r_shelf)
				worst_miss = maxf(worst_miss, r_miss)
		print("FIT kind %-28s rocks %d  worst collision above drawn %.3f m | worst drawn above collision %.3f m" % [mn, (by_kind[mn] as Array).size(), k_shelf, k_miss])
	_gate("FIT-SHELF", worst_shelf <= 0.30, "boulders+outcrops: worst collision above the drawn rock %.3f m (at %s), %d rocks tested" % [worst_shelf, worst_at, n_rocks])
	_gate("FIT-MISS", worst_miss <= 0.30, "boulders+outcrops: worst drawn rock above its collision %.3f m (cliffs, reported: %.3f m)" % [worst_miss, cliff_worst])
	if arm != "off":
		_gate("FIT-SCALED", n_scaled >= n_rocks / 3, "tested rocks drawn scaled or tilted: %d of %d" % [n_scaled, n_rocks])
	await _pop(dg, pl, world, drawn, batch_of)
	print("ROCKVARY_FIT %s (%d failed) arm %s" % ["PASS" if fails == 0 else "FAIL", fails, arm])
	quit(0 if fails == 0 else 1)


## Part 3: bodies vs drawn (L4 follow-up). Not a pass/fail row on M7 (it is the same with rockvary off); printed with numbers.
func _pop(dg, pl: Node3D, world: Node3D, drawn: Dictionary, batch_of: Dictionary) -> void:
	var rl: Array = dg.rock_list
	var rng := RandomNumberGenerator.new()
	rng.seed = 4242
	var spots := int(OS.get_environment("FIT_SPOTS")) if OS.get_environment("FIT_SPOTS") != "" else 200
	var bodies_total := 0
	var bodies_hidden := 0
	var bodies_band := 0
	var near_drawn := 0
	var near_drawn_nobody := 0
	var mid_drawn_nobody := 0
	var spots_with_hidden := 0
	var hidden_within_50 := 0
	var hidden_lowboulder := 0
	for s in spots:
		var r0: Dictionary = rl[rng.randi_range(0, rl.size() - 1)]
		var p := Vector3(float(r0["x"]) + rng.randf_range(-60, 60), float(r0["y"]) + 1.7, float(r0["z"]) + rng.randf_range(-60, 60))
		pl.global_position = p
		for b in dg.get_children():
			if b is StaticBody3D:
				b.free()
		dg.rock_bodies.clear()
		dg._rock_bodies()
		var any_hidden := false
		var g0 := Vector2i(int(floor(p.x / 100.0)), int(floor(p.z / 100.0)))
		for gx in range(g0.x - 10, g0.x + 11):
			for gz in range(g0.y - 10, g0.y + 11):
				for i in dg.rock_grid.get(Vector2i(gx, gz), []):
					var r: Dictionary = rl[i]
					var d2 := Vector2(float(r["x"]) - p.x, float(r["z"]) - p.z).length()
					if d2 > 900.0:
						continue
					var key := "%s|%d|%d" % [String(r["mesh"]), int(round(float(r["x"]) * 4.0)), int(round(float(r["z"]) * 4.0))]
					var vis := 2   # 2 sure drawn, 1 band, 0 sure hidden
					if batch_of.has(key):
						var mmi: MultiMeshInstance3D = batch_of[key]
						if mmi.visibility_range_end > 0.0:
							var c: Vector3 = mmi.transform * mmi.get_aabb().get_center()
							var dc := c.distance_to(p)
							vis = 0 if dc > mmi.visibility_range_end + mmi.visibility_range_end_margin else (1 if dc > mmi.visibility_range_end - mmi.visibility_range_end_margin else 2)
					else:
						vis = 0
					var has_body: bool = dg.rock_bodies.has(i)
					if has_body:
						bodies_total += 1
						if vis == 0:
							bodies_hidden += 1
							any_hidden = true
							if d2 < 50.0:
								hidden_within_50 += 1
							if float((r["dim"] as Array)[1]) < 2.0:
								hidden_lowboulder += 1
						elif vis == 1:
							bodies_band += 1
					if vis == 2 and d2 < 300.0:
						near_drawn += 1
						if not has_body:
							near_drawn_nobody += 1
					if vis == 2 and d2 >= 300.0 and not has_body:
						mid_drawn_nobody += 1
		if any_hidden:
			spots_with_hidden += 1
	for b in dg.get_children():
		if b is StaticBody3D:
			b.free()
	print("POP spots %d | bodies built %d, of them NOT drawn %d (%.1f %%), in the 850-950 m flicker band %d | not-drawn bodies within 50 m of the player %d, under 2 m tall %d | spots with >= 1 invisible body %d (%.0f %%)" % [spots, bodies_total, bodies_hidden, 100.0 * bodies_hidden / maxf(1, bodies_total), bodies_band, hidden_within_50, hidden_lowboulder, spots_with_hidden, 100.0 * spots_with_hidden / maxf(1, spots)])
	print("POP drawn rocks within 300 m %d, with no body %d | drawn rocks 300-900 m with no body %d (only AI vehicles far from the player could meet these)" % [near_drawn, near_drawn_nobody, mid_drawn_nobody])
