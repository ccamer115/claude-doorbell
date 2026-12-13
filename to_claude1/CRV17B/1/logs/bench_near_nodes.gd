extends SceneTree
var _d := false
func _process(_x):
	if _d: return false
	_d = true
	var k = ClassDB.instantiate("ReachSight")
	var ents: Array = []
	var rng := RandomNumberGenerator.new(); rng.seed = 1
	for i in 200:
		var n: Node3D = CharacterBody3D.new() if i % 4 == 0 else Node3D.new()
		root.add_child(n)
		n.global_position = Vector3(rng.randf_range(-300, 300), 0, rng.randf_range(-300, 300))
		ents.append(n)
	var me := Vector3.ZERO
	var N := 2000
	var t0 := Time.get_ticks_usec()
	var kg := 0
	for c in N:
		var out: Array = []
		for e in ents:
			if not (e is Node3D) or (e as Node3D).global_position.distance_to(me) < 6.01:
				out.append(e)
		kg += out.size()
	var t1 := Time.get_ticks_usec()
	var kc := 0
	for c in N:
		var idx: PackedInt32Array = k.near_nodes(me, ents, 6.0)
		var out: Array = []
		for i in idx: out.append(ents[i])
		kc += out.size()
	var t2 := Time.get_ticks_usec()
	print("BENCH 200 entries x %d scans: GDScript %.2f us/scan, C++ 1.1 %.2f us/scan (kept %d vs %d)" % [N, (t1-t0)/float(N), (t2-t1)/float(N), kg, kc])
	quit(0)
	return false
