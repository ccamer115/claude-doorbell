extends SceneTree
## MOTH rename lab check (Claude2 9 Dec): every game string that names a Banshee, through names_v1's own rule (names.gd apply); prints the ones the
## rule leaves with "banshee" in any case. Lab only (the list comes from tools: names_items.json).
func _initialize() -> void:
	var N = load("res://fps/v66/names/names.gd")
	var items = JSON.parse_string(FileAccess.get_file_as_string("res://tests/v68moth/names_items.json"))
	var left := 0
	for it in items:
		var s := String(it.s)
		if s.begins_with("@CAP@"):
			s = s.substr(5).capitalize()
		var o: String = N.apply(s)
		var ot: String = N.apply(s, true)
		if o.to_lower().contains("banshee"):
			left += 1
			print("GAP %s %s [%s] %s -> %s" % [it.file, it.where, it.kind, s.substr(0, 120), o.substr(0, 120)])
		else:
			print("OK  %s %s [%s] %s -> %s" % [it.file, it.where, it.kind, s.substr(0, 80), o.substr(0, 80)])
	print("NAMESGAP: %d of %d strings keep a Banshee after the rule" % [left, items.size()])
	quit(0)
