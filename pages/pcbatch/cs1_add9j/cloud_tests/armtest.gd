extends SceneTree
func _init():
	var P = load("res://tests/v68/fortturret/probe_fort.gd")
	var p = P.new()
	print("ARMTEST returns ", p._uf_armed())
	p.free()
	quit()
