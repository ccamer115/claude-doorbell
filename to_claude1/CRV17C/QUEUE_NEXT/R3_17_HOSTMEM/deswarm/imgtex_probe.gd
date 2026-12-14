extends SceneTree
func _mb() -> float: return Performance.get_monitor(Performance.MEMORY_STATIC) / 1048576.0
func _initialize() -> void:
	_run.call_deferred()
var keep
func _run() -> void:
	await process_frame
	var m0 := _mb()
	var codes := PackedByteArray(); codes.resize(6001*6001*2)
	var m1 := _mb()
	var hi := Image.create_from_data(6001, 6001, false, Image.FORMAT_RG8, codes)
	var m2 := _mb()
	keep = ImageTexture.create_from_image(hi)
	var m3 := _mb()
	hi = null
	for i in 5: await process_frame
	var m4 := _mb()
	var got: Image = keep.get_image()
	var m5 := _mb()
	print("IMGT codes +%.1f image +%.1f texture +%.1f free image %.1f -> after: total over base %.1f ; get_image +%.1f" % [m1-m0, m2-m1, m3-m2, m4-m3, m4-m0, m5-m4])
	quit(0)
