extends SceneTree
func _initialize():
	var P = load("res://tests/_aa4/mc.gd")
	P.add("k", 0)
	var a: int = P.n()
	var b: int = P.n()
	var c: int = P.n()
	P.add("k", 5)
	var d2: int = P.n()
	var Q = load("res://tests/_aa4/mc.gd")
	var e: int = P.n()
	var arr := ["IDLE", "COVER"]
	var f: int = P.n()
	var st := "COVER"
	var x := st in ["IDLE", "COVER"]
	var g: int = P.n()
	print("CAL n_pair=", b - a, " add=", d2 - c - 1, " load=", e - d2 - 1, " arrlit=", f - e - 1, " in_lit=", g - f - 1)
	quit()
