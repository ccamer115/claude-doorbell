extends RefCounted
## STUB (cloud only): the V68 fold's E2 binding as the laptop's ffx02.json reads it: the Vulture's collision = the Trebuchet E2 file.
static func collision_path(id: String, fallback: String) -> String:
	return "res://assets/v66/ffx02/trebuchet_e2/trebuchet_e2-collision.json" if id == "vulture" else fallback
