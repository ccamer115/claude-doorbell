## SPREADPAIRS unit (spreadpairs_v68): the C++ pair finder against the GDScript loops it replaces, on random and nasty scenes. No game.
##   godot --headless --path . --script res://tests/v68spreadpairs/unit_pairs.gd        (env REACH_SPREADPAIRS_CONTROL=skew must turn it red)
## Gauges: PAIRS-LOAD (the class loaded), PAIRS-SAME (kernel == loop, both modes, every scene), PAIRS-GATHER (through spreadpairs.gd on nodes).
## Fiction: a video game.
extends SceneTree

const SP := preload("res://fps/v68/spreadpairs/spreadpairs.gd")
var rng := RandomNumberGenerator.new()


func _initialize() -> void:
	_run.call_deferred()


func _gd(pos: PackedVector3Array, tm: PackedInt32Array, r2: float, mode: int) -> PackedInt32Array:
	var out := PackedInt32Array()
	for i in pos.size():
		var pa: Vector3 = pos[i]
		for j in range(i + 1, pos.size()):
			if mode == 1 and tm[i] != tm[j]:
				continue
			var pb: Vector3 = pos[j]
			var dx: float = pb.x - pa.x
			var dz: float = pb.z - pa.z
			var d2: float = dx * dx + dz * dz
			if (mode == 0 and d2 < r2) or (mode == 1 and d2 <= r2):
				out.append(i)
				out.append(j)
	return out


func _scene(kind: int, n: int) -> PackedVector3Array:
	var p := PackedVector3Array()
	for i in n:
		match kind:
			0: p.append(Vector3(rng.randf_range(-40, 40), rng.randf_range(0, 5), rng.randf_range(-40, 40)))          # a fight
			1: p.append(Vector3(rng.randf_range(-3, 3), 0, rng.randf_range(-3, 3)))                                 # a crush
			2: p.append(Vector3(rng.randf_range(-6000, 6000), 50, rng.randf_range(-6000, 6000)))                  # the whole map
			3: p.append(Vector3(1380.25 + float(i % 3) * 1.0, 18, 1270.5 + float(i / 3) * 1.0))                    # a lattice: pairs exactly at r
			4: p.append(Vector3(500.0, 0, -500.0) if i % 2 == 0 else Vector3(500.0 + rng.randf_range(-1.5, 1.5), 0, -500.0))   # coincident points
	return p


func _run() -> void:
	var ok_load := ClassDB.class_exists("ReachPairs")
	print("PAIRS-LOAD: %s" % ("PASS" if ok_load else "FAIL (res://bin/reach_ai.gdextension did not load)"))
	if not ok_load:
		quit(1)
		return
	var k = ClassDB.instantiate("ReachPairs")
	var skew := OS.get_environment("REACH_SPREADPAIRS_CONTROL").to_lower() == "skew"
	rng.seed = 68
	var scenes := 0
	var pairs := 0
	var bad := 0
	var first := ""
	var us_gd := 0
	var us_cpp := 0
	for rep in 60:
		for kind in 5:
			var n: int = [0, 1, 2, 7, 60, 200, 260][rep % 7]
			var pos := _scene(kind, n)
			var tm := PackedInt32Array()
			for i in n:
				tm.append(rng.randi_range(0, 1))
			for r in [0.0, 0.5, 1.0, 1.5, 2.25, 4.0, 7.3]:
				var r2: float = r * r
				for mode in 2:
					var t0 := Time.get_ticks_usec()
					var a := _gd(pos, tm, r2, mode)
					var t1 := Time.get_ticks_usec()
					var b: PackedInt32Array = k.close_pairs(pos, tm, r2 * (0.81 if skew else 1.0), mode)
					var t2 := Time.get_ticks_usec()
					us_gd += t1 - t0
					us_cpp += t2 - t1
					scenes += 1
					pairs += a.size() / 2
					if a != b:
						bad += 1
						if first == "":
							first = "kind %d n %d r %.2f mode %d: loop %d pairs, c++ %d" % [kind, n, r, mode, a.size() / 2, b.size() / 2]
	print("PAIRS-SAME: %s (%d scenes, %d pairs, %d differ%s; loop %.1f ms, c++ %.1f ms)" % ["PASS" if bad == 0 and pairs > 0 else "FAIL", scenes, pairs, bad,
		"" if first == "" else ", first " + first, us_gd / 1000.0, us_cpp / 1000.0])
	# through spreadpairs.gd: soldiers as nodes, positions read as spread_v571 reads them
	var live: Array = []
	for i in 200:
		var nd := Node3D.new()
		nd.set_meta("x", 0)
		nd.set_script(preload("res://tests/v68spreadpairs/stub_soldier.gd"))
		nd.team = "unsc" if i % 3 else "cov"
		root.add_child(nd)
		nd.global_position = Vector3(rng.randf_range(-12, 12), rng.randf_range(0, 3), rng.randf_range(-12, 12))
		live.append(nd)
	for mode in 2:
		SP.shadow_check(live, 1.5 * 1.5 if mode == 1 else 1.2 * 1.2, mode)
	print("PAIRS-GATHER: %s (%s)" % ["PASS" if int(SP.stats.shadow_checks) == 2 and int(SP.stats.shadow_diff) == 0 else "FAIL", str(SP.stats)])
	quit(0 if bad == 0 and int(SP.stats.shadow_diff) == 0 else 1)
