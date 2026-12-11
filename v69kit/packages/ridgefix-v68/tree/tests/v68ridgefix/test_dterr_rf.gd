## V67S4b lane RIM: Rim-aware copy of tests/v66desert/test_dterr.gd (made by lanes/RIM/work/make_rim_tests.py). OFF = the base test's inputs.
## DESERTMAP gauges for the one height sampler (S-2026-11-26-DFBMAP). Fiction: a video game.
## godot --headless --path . --script res://tests/v66desert/test_dterr.gd -- [--control=flip|rows]
##   DTERR-DECODE  Godot's decode of the 16-bit ground == Python's (8 nodes, the min, the max, the FNV hash over every 97th code)
##                 red control --control=rows: read the grid with rows and columns swapped
##   DTERR-COLL    a physics ray down onto the HeightMapShape3D tiles (5 x 5 around each place) hits within 5 mm of terrain.height_at, 2,000 rays over
##                 four places (base pad, the Gash wall, a butte face, the Astra canyon); red control --control=flip (other diagonal)
##   DTERR-PICK    terrain.ray_hit from an oblique commander ray lands within 5 cm of the physics hit on a 50 m bracket of the same ray (200 rays)
##   PHYSRAY       readout: Godot Physics misses some long oblique rays on these tiles (both shapes); counted, not judged
## One PASS/FAIL line each; details in the log.
extends SceneTree

const Terrain := preload("res://sim/v66/desert/terrain.gd")
const Rim := preload("res://sim/v67/desertrim/rim.gd")
const Collide := preload("res://fps/v66/desert/terrain_collide.gd")

var control := ""
var frames := 0
var col: Node3D
var fails := 0
var probes: Array[Node3D] = []


func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--control="):
			control = a.substr(10)
	var t0 := Time.get_ticks_msec()
	if not Terrain.load_map():
		print("DTERR-DECODE: FAIL (no map)")
		quit(1)
		return
	print("DESERT load ms ", Time.get_ticks_msec() - t0, " n ", Terrain.n, " range ", Terrain.meta.get("height_range_m"))
	_decode()
	if control == "flip":
		Terrain.control_flip_v66 = true
	col = Collide.new()
	col.ring = 2
	root.add_child(col)
	var pois: Dictionary = Terrain.pois()
	var spots := [Vector3(0, 0, 0), _gash_wall(), _butte_face(), Vector3(-3000, 0, -450)]
	for s in spots:
		var p := Node3D.new()
		root.add_child(p)
		p.global_position = s
		col.watch(p)
		probes.append(p)
	col.refresh()


func _decode() -> void:
	var ref = JSON.parse_string(FileAccess.get_file_as_string("res://tests/v68ridgefix/ref_nodes_rf.json" if Rim.ridgefix_on() else "res://tests/v67s4_rim/ref_nodes_rim.json" if Rim.on() else "res://tests/v66desert/ref_nodes.json"))
	var bad := 0
	var swap := control == "rows"
	for row in ref["nodes"]:
		var c := int(row["c"])
		var r := int(row["r"])
		var code := Terrain.node_code(r, c) if swap else Terrain.node_code(c, r)
		var y := Terrain.node_h(r, c) if swap else Terrain.node_h(c, r)
		if code != int(row["code"]) or absf(y - float(row["y"])) > 0.0005:
			bad += 1
			print("  node ", c, ",", r, " code ", code, " want ", row["code"], " y ", y, " want ", row["y"])
	for k in ["min", "max"]:
		var e: Dictionary = ref[k]
		var code2 := Terrain.node_code(int(e["r"]), int(e["c"])) if swap else Terrain.node_code(int(e["c"]), int(e["r"]))
		if code2 != int(e["code"]):
			bad += 1
			print("  ", k, " code ", code2, " want ", e["code"])
	var h := Terrain.ground_hash()
	var hok := (str(h) == String(ref["hash"]))
	print("  hash ", h, " want ", ref["hash"])
	var ok := bad == 0 and hok
	print("DTERR-DECODE: %s (%d node mismatches, hash %s)%s" % ["PASS" if ok else "FAIL", bad, "equal" if hok else "differs", " control=" + control if control != "" else ""])
	if not ok:
		fails += 1


func _gash_wall() -> Vector3:
	# the steepest node within 120 m of the Gash's third vertex
	var g: Array = Terrain.meta["features"]["gash"]
	var p: Array = g[3]
	return _steepest(float(p[0]), float(p[1]), 120.0)


func _butte_face() -> Vector3:
	var b: Array = Terrain.meta["features"]["buttes"][0]
	return _steepest(float(b[0]) + float(b[2]), float(b[1]), 80.0)


func _steepest(x0: float, z0: float, rad: float) -> Vector3:
	var best := -1.0
	var at := Vector3(x0, 0, z0)
	var z := z0 - rad
	while z <= z0 + rad:
		var x := x0 - rad
		while x <= x0 + rad:
			var s := Terrain.slope_deg(x, z)
			if s > best:
				best = s
				at = Vector3(x, 0, z)
			x += 4.0
		z += 4.0
	print("  steepest near ", Vector2(x0, z0), " = ", snappedf(best, 0.1), " deg at ", at)
	return at


func _process(_dt: float) -> bool:
	frames += 1
	if frames < 4:
		return false
	var space := root.get_world_3d().direct_space_state
	var rng := RandomNumberGenerator.new()
	rng.seed = 6612
	var worst := 0.0
	var n_bad := 0
	var n := 0
	var miss := 0
	for p in probes:
		for i in 500:
			var x := p.global_position.x + rng.randf_range(-60.0, 60.0)
			var z := p.global_position.z + rng.randf_range(-60.0, 60.0)
			var q := PhysicsRayQueryParameters3D.create(Vector3(x, 400.0, z), Vector3(x, -100.0, z))
			var hit := space.intersect_ray(q)
			n += 1
			if hit.is_empty():
				miss += 1
				continue
			var d := absf(float(hit["position"].y) - Terrain.height_at(x, z))
			worst = maxf(worst, d)
			if d > 0.005:
				n_bad += 1
	var ok := n_bad == 0 and miss == 0
	print("DTERR-COLL: %s (%d rays, %d off > 5 mm, %d missed, worst %.4f m, tiles %d)%s" % ["PASS" if ok else "FAIL", n, n_bad, miss, worst, col.tiles.size(), " control=" + control if control != "" else ""])
	if not ok:
		fails += 1
	# picking: oblique rays from a commander height
	var pw := 0.0
	var pbad := 0
	var pmiss := 0
	var long_miss := 0
	for i in 200:
		var p: Node3D = probes[i % probes.size()]
		var o := p.global_position + Vector3(rng.randf_range(-150, 150), 300.0, rng.randf_range(-150, 150))
		var tgt := p.global_position + Vector3(rng.randf_range(-50, 50), 0.0, rng.randf_range(-50, 50))
		var dir := (tgt - o).normalized()
		var a := Terrain.ray_hit(o, dir, 3000.0)
		var long_hit := space.intersect_ray(PhysicsRayQueryParameters3D.create(o, o + dir * 1000.0))
		if long_hit.is_empty():
			long_miss += 1
		var hit2 := space.intersect_ray(PhysicsRayQueryParameters3D.create(a - dir * 25.0, a + dir * 25.0)) if not is_nan(a.x) else {}
		if hit2.is_empty() or is_nan(a.x):
			pmiss += 1
			print("  pick miss from ", o, " phys ", hit2.get("position", "none"), " sampler ", a)
			continue
		var d2 := a.distance_to(hit2["position"])
		pw = maxf(pw, d2)
		if d2 > 0.05:
			pbad += 1
	var pok := pbad == 0 and pmiss == 0
	print("DTERR-PICK: %s (200 rays, %d off > 5 cm, %d missed, worst %.3f m)" % ["PASS" if pok else "FAIL", pbad, pmiss, pw])
	print("PHYSRAY readout: %d of 200 oblique 1 km physics rays missed the ground (engine finding G-DES-PHYSRAY; picking uses the sampler)" % long_miss)
	if not pok:
		fails += 1
	quit(0 if fails == 0 else 1)
	return true
