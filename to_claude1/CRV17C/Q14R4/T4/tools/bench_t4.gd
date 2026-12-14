extends SceneTree
const FC := preload("res://fps/v70/framecache/framecache.gd")
func _t(f: Callable, n: int) -> float:
	var t0 := Time.get_ticks_usec()
	for i in n:
		f.call()
	return float(Time.get_ticks_usec() - t0) / n
func _initialize() -> void:
	var N := 20000
	var e0 := func(): return 0
	var e1 := func(): return 0
	var l0 := func(): return load("res://fps/v66/names/names.gd")
	var l1 := func(): return FC.ld("res://fps/v66/names/names.gd")
	var j0 := func():
		var f := FileAccess.open("res://data/v66/c1/deathcam.json", FileAccess.READ)
		return JSON.parse_string(f.get_as_text())
	var j1 := func(): return FC.json("res://data/v66/c1/deathcam.json")
	var j2 := func():
		var f := FileAccess.open("res://data/v67/firstshot.json", FileAccess.READ)
		return JSON.parse_string(f.get_as_text())
	var j3 := func(): return FC.json("res://data/v67/firstshot.json")
	var nop := func(): return 0
	for r in 3:
		print("BENCHT4 r%d nop %.3f | load %.3f -> %.3f | deathcam.json %.2f -> %.3f | firstshot.json %.2f -> %.3f us/call" % [r, _t(nop, N), _t(l0, N), _t(l1, N), _t(j0, 2000), _t(j1, N), _t(j2, 2000), _t(j3, N)])
	quit(0)
