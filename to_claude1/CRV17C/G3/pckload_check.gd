extends SceneTree
func _initialize():
	var pck := OS.get_environment("PCK_IN")
	var ok := ProjectSettings.load_resource_pack(pck, true)
	var gone := FileAccess.file_exists("res://fps/old/gone.gd")
	var keep := FileAccess.get_file_as_string("res://keep.txt").strip_edges()
	var big := FileAccess.get_file_as_bytes("res://fps/a/big.bin")
	var a := FileAccess.get_file_as_string("res://fps/a/a.gd").strip_edges()
	var h := HashingContext.new()
	h.start(HashingContext.HASH_SHA256)
	h.update(big)
	print("PCKLOAD loaded %s gone_present %s keep '%s' a '%s' big %d sha %s" % [str(ok), str(gone), keep, a, big.size(), h.finish().hex_encode().substr(0, 12)])
	quit()
