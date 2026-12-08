## V68 FORTTURRET stand-in of fps/merge02/brain.gd's two hooked spots (_can_see, _perceive); the marked lines are byte for byte the patched file's.
## The worker brains' nearest list holds soldiers and the player only (BRAINTHREADS); the pick here is brain.gd's first-seen rule, cut down.
extends RefCounted
var d
var s: Node3D
var target_id := -1

func _can_see(e) -> bool:
	var eye: Vector3 = s.global_position + Vector3(0, 1.6, 0)
	if e.has_method("ft_sees"):   # V68 FORTTURRET: a fortress turret: its own hulls do not hide it
		return e.ft_sees(d, eye)   # V68 FORTTURRET
	return true

func _perceive() -> void:
	var near: Array = []
	load("res://fps/v68/fortturret/fortturret.gd").near_add(d, s, near)   # V68 FORTTURRET: a fortress turret in sight range goes first in the list checked (the worker list has none; off: returns at once)
	var checked := 0
	for item in near:
		var e = item[1]
		if checked >= 8:
			break
		checked += 1
		if target_id == -1 and _can_see(e):
			target_id = int(e.id)
