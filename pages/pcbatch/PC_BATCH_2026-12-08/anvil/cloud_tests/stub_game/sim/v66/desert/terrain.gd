extends RefCounted
## STUB (cloud smoke only): flat desert at y 0, the Anvil POI at (0, 0)
static func pois() -> Dictionary:
	return {"firebase_anvil": {"x": 0.0, "z": 0.0}}
static func height_at(_x: float, _z: float) -> float:
	return 0.0
