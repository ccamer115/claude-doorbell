## J1 (CRV17C) helper: the real world.gd with a fixed world capture (no game scene) and a fixed clock. Fiction: a video game.
extends "res://fps/v67/net/world.gd"

var fixed: Array = []     ## per tick: {net id: record}
var clock := 5000


func _capture() -> Dictionary:
	return fixed[mini(tick_n, fixed.size() - 1)].duplicate()


func now_ms() -> int:
	return clock
