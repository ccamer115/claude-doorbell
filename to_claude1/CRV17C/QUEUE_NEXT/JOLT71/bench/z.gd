extends Node
var last := 0
var acc := 0
var n := 0
var mark := 0
func _ready() -> void:
	process_physics_priority = 100000
func _physics_process(_d: float) -> void:
	var now := Time.get_ticks_usec()
	if mark > 0 and Engine.get_physics_frames() > 120:
		acc += now - mark
		n += 1
	mark = now
	if Engine.get_physics_frames() == 1320:
		print("BENCH %s engine=%s us_per_tick=%.1f" % [OS.get_cmdline_user_args(), ProjectSettings.get_setting("physics/3d/physics_engine"), float(acc) / n])
		get_tree().quit()
