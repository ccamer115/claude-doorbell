## CLOUD STAND-IN for the PC's fps/v67/s4g/s4g.gd (V67S4g, not in our trees): only what CS1 ADD2 reads. CS_S4G_STUB=on: s4gstart_v67 on
## (Firebase Command, Vehicle Depot, Air Pad; no wall kit); else everything built.
static func _on() -> bool:
	return OS.get_environment("CS_S4G_STUB") == "on"
static func keep_building(id: String) -> bool:
	return not _on() or ["firebase_command", "vehicle_depot", "air_pad"].has(id)
static func walls_on() -> bool:
	return not _on()
