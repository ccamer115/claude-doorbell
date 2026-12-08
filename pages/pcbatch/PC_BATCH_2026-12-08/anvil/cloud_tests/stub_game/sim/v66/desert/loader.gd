extends RefCounted
## STUB (cloud smoke only): flags from env REACH_<NAME>=on|off (default on for the Anvil's), json from data/v66/desert
static func flag(name: String) -> bool:
	var e := OS.get_environment("REACH_" + name.to_upper())
	if e == "on": return true
	if e == "off": return false
	return name in ["anvil_layout_v66", "anvilcoll_v66"]
static func json(name: String) -> Dictionary:
	var d = JSON.parse_string(FileAccess.get_file_as_string("res://data/v66/desert/" + name))
	return d if d is Dictionary else {}
static func value(_name: String, dflt):
	return dflt
