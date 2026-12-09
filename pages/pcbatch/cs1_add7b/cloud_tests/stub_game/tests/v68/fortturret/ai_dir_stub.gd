## V68 FORTTURRET stand-in of fps/merge02/director.gd's two hooked spots; the marked lines are byte for byte the patched file's (FT-HOOKS checks).
extends RefCounted
var game: Node
var ray_budget := 64   # CS1 ADD7b: director.gd ray_budget (64 per tick)
var soldiers: Array = []

func _enemies_of_build(team: String) -> Array:
	var out: Array = []
	for s in soldiers:
		if s.alive and s.team != team:
			out.append(s)
	out.append_array(load("res://fps/v68/fortturret/fortturret.gd").ai_targets(game, team))   # V68 FORTTURRET: the fortress turrets are the Amalgam's targets ([] off or for unsc)
	return out

func target_by_id(tid: int):
	if tid <= -1100 and tid > -1200:   # V68 FORTTURRET: a fortress turret (id -1100 - index)
		return load("res://fps/v68/fortturret/fortturret.gd").ai_target(game, tid)   # V68 FORTTURRET
	if tid == -1000:
		return null
	return null
