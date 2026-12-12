# native_probe.gd (rule check 1, 12 Dec 2026): proves every GDExtension in .godot/extension_list.cfg is LOADED, not just listed.
# Run: <game or godot> --headless --script res://tests/rules/native_probe.gd   Prints NATIVE-PROBE PASS / FAIL, exit 0 / 1.
# Fiction: a video game.
extends SceneTree

func _init() -> void:
	var listed := PackedStringArray()
	var f := FileAccess.open("res://.godot/extension_list.cfg", FileAccess.READ)
	if f:
		for ln in f.get_as_text().split("\n"):
			if ln.strip_edges() != "":
				listed.append(ln.strip_edges())
	var bad := 0
	for p in listed:
		if GDExtensionManager.is_extension_loaded(p):
			print("NATIVE-LOADED ", p)
		else:
			print("NATIVE-NOT-LOADED ", p)
			bad += 1
	for p in GDExtensionManager.get_loaded_extensions():
		if not listed.has(p):
			print("NATIVE-LOADED-UNLISTED ", p)
	print("NATIVE-PROBE %s (%d listed, %d not loaded)" % ["PASS" if bad == 0 and listed.size() > 0 else "FAIL", listed.size(), bad])
	quit(0 if bad == 0 and listed.size() > 0 else 1)
