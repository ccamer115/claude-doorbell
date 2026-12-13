extends "res://tests/golden/g_boot_world.gd"
## rv_13 diagnostic (test code only; fiction: a video game). Same boot and timing as the boot_world golden, then writes every Node3D and
## CollisionShape3D path (engine auto-name digits removed) to --rv13-out=<file>, sorted, one "class<TAB>path<TAB>owner scene" per line.
## Run on the PC and on Claude 2's laptop; diff the two files to find the 4 Node3D / 1 CollisionShape3D that follow the machine.
## Also prints machine facts the boot may branch on.

func _run() -> void:
	await RI.frames(self, 60)
	await RI.tap(self, KEY_ESCAPE, 4)
	await RI.frames(self, 120)
	var out := "user://rv13_paths.txt"
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--rv13-out="):
			out = a.substr(11)
	var rx := RegEx.new()
	rx.compile("@\\w+@\\d+")
	var rows: PackedStringArray = []
	var stack: Array = [root]
	while not stack.is_empty():
		var n: Node = stack.pop_back()
		stack.append_array(n.get_children())
		var c := n.get_class()
		if c == "Node3D" or c == "CollisionShape3D":
			var own := ""
			if n.owner != null:
				own = String(n.owner.scene_file_path)
			rows.append("%s\t%s\t%s" % [c, rx.sub(String(n.get_path()), "@auto@", true), own])
	rows.sort()
	var f := FileAccess.open(out, FileAccess.WRITE)
	f.store_string("\n".join(rows) + "\n")
	f.close()
	print("RV13 cores=%d mem=%s render=%s video=%s" % [OS.get_processor_count(), str(OS.get_memory_info()), RenderingServer.get_current_rendering_driver_name(), RenderingServer.get_video_adapter_name()])
	print("RV13 PATHS %d rows -> %s" % [rows.size(), ProjectSettings.globalize_path(out)])
	quit(0)
