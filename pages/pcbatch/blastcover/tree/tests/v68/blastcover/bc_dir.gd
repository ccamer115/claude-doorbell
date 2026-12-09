extends Node
## BLASTCOVER_V68 probe (Claude2, 9 Dec 2026). Test code only. Fiction: a video game.
## Bare mode: the director the crew and grenade splash paths read (no soldiers), and the shooter they name.
var game
var soldiers := []
var clock := 0.0
var id := -7
var kills := 0


func emit(_who: int, _what: String, _data := {}) -> void:
	pass


func los(_a: Vector3, _b: Vector3, _ex: Array = []) -> bool:
	return true
