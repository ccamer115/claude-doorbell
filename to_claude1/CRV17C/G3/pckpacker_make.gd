extends SceneTree
func _initialize():
	var out := OS.get_environment("PCK_OUT")
	var files := OS.get_environment("PCK_FILES").split(",")
	var p := PCKPacker.new()
	p.pck_start(out)
	for f in files:
		var src := "/tmp/g3src/" + f
		p.add_file("res://" + f, src)
	p.flush(false)
	print("PCK made ", out)
	quit()
