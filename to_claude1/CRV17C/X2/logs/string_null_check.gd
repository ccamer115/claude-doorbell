extends SceneTree
func _initialize():
	var o = Node3D.new()
	print("A[", String(o.get("kind")), "]")
	o.free()
	quit()
