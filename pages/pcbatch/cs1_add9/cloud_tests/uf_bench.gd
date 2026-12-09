extends SceneTree
class Dd extends RefCounted:
	var soldiers: Array = []
	var clock := 0.0
class Sd extends Node3D:
	var alive := true
	var team := "cov"
	var id := 0
	var brain = null
func _initialize() -> void:
	_go.call_deferred()
func _go() -> void:
	OS.set_environment("REACH_UNDERFIRE_V68", "on")
	var UF = load("res://fps/v68/underfire/underfire.gd")
	var d := Dd.new()
	for i in 100:
		var s := Sd.new()
		s.id = i
		root.add_child(s)
		s.global_position = Vector3(randf_range(-400, 400), 0, randf_range(-400, 400))
		d.soldiers.append(s)
	var t0 := Time.get_ticks_usec()
	for k in 1000:
		UF.round_end(d, Vector3(0, 3, 0), Vector3(randf_range(-400, 400), 0, randf_range(-400, 400)), -1100, Vector3(0, 2.4, 0), {})
	var t1 := Time.get_ticks_usec()
	for k in 1000:
		for o in d.soldiers:
			var c: Vector3 = (o as Node3D).global_position
	print("loop-only %.1f us" % [(Time.get_ticks_usec() - t1) / 1000.0])
	t1 = Time.get_ticks_usec()
	for k in 1000:
		for o in d.soldiers:
			var c = o.alive
	print("alive-only %.1f us" % [(Time.get_ticks_usec() - t1) / 1000.0])
	print("UF-COST: %.1f us per round end, 100 soldiers (1000 rounds)" % [(Time.get_ticks_usec() - t0) / 1000.0])
	quit()
