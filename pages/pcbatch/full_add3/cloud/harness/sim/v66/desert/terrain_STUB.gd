extends RefCounted
## HARNESS STUB (cloud only): height_at by a down ray on the dump's ground (the harness sets space). Fiction: a video game.
static var space: PhysicsDirectSpaceState3D
static func height_at(x: float, z: float) -> float:
	var r := space.intersect_ray(PhysicsRayQueryParameters3D.create(Vector3(x, 200.0, z), Vector3(x, -200.0, z), 1))
	return (r.position as Vector3).y if not r.is_empty() else 0.0
