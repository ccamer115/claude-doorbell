## STAND-IN (cloud gate only): flat ground at y 0 (the layout's grade), the Anvil at (0, 0). The real desert (Rim ON) is the PC row.
extends RefCounted
static var slope := Vector2.ZERO   ## gauge: a tilted ground (dy/dx, dy/dz)
static func height_at(x: float, z: float) -> float:
	return slope.x * x + slope.y * z
static func pois() -> Dictionary:
	return {"firebase_anvil": {"x": 0.0, "z": 0.0}}
static func floor_at(x: float, z: float, _y = null) -> float:
	return height_at(x, z)
static func load_map() -> void:
	pass
static var codes := PackedByteArray()   ## stand-in: unused (CPPSOLDIER off)
static var n := 0
static var step := 1.0
static var half := 300.0
static var code_m := 1.0
static var offset_m := 0.0
