## STAND-IN (cloud gate only): the desert loader's json() / flag() / value() from data/v66/desert/ (env REACH_<FLAG> wins, as the real one)
extends RefCounted
static func json(file: String) -> Dictionary:
	var f := FileAccess.open("res://data/v66/desert/" + file, FileAccess.READ)
	var d = JSON.parse_string(f.get_as_text()) if f != null else null
	return d if d is Dictionary else {}
static func flag(name: String) -> bool:
	var env := OS.get_environment("REACH_" + name.to_upper()).to_lower()
	if env in ["on", "1", "true"]: return true
	if env in ["off", "0", "false"]: return false
	return bool((json("desert.json").get("flags", {}) as Dictionary).get(name, false))
static func value(key: String, d = null):
	return (json("desert.json").get("values", {}) as Dictionary).get(key, d)
static func raw(file: String) -> PackedByteArray:
	return FileAccess.get_file_as_bytes("res://data/v66/desert/" + file)
