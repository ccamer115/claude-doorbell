## CC2 selftest probe: call every switch's real reader (tests/_cc2/readers.json) under this process's env and print each state.
## The planted fault (env CC2_PLANT=<switch>) is "the bug happens while that switch reads ON": prints CC2 BUG. Fiction: a video game.
extends SceneTree


func _initialize() -> void:
	var rows = JSON.parse_string(FileAccess.get_file_as_string("res://tests/_cc2/readers.json"))
	var plant := OS.get_environment("CC2_PLANT")
	var on_n := 0
	for r in rows:
		var R = load(String(r.reader))
		var v = R.call(String(r.fn), String(r.arg)) if String(r.arg) != "" else R.call(String(r.fn))
		if bool(v):
			on_n += 1
		if String(r.name) == plant and bool(v):
			print("CC2 BUG (planted in %s: it reads ON)" % plant)
	print("CC2 %d of %d switches ON" % [on_n, (rows as Array).size()])
	quit()
