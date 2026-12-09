## V68 FORTTURRET stand-in of fps/merge02/brain.gd's two hooked spots (_can_see, _perceive); the marked lines are byte for byte the patched file's.
## The worker brains' nearest list holds soldiers and the player only (BRAINTHREADS); the pick here is brain.gd's first-seen rule, cut down.
extends RefCounted
var d
var s: Node3D
var target_id := -1

func _can_see(e) -> bool:
	var eye: Vector3 = s.global_position + Vector3(0, 1.6, 0)
	# CS1 ADD7: brain.gd _can_see's first tests, as the real file (PC 01:44Z: sees_calls 0 at 101 m). The ADD5 stub skipped them, so it passed at 100 m.
	if OS.get_environment("FT_STUB_NORANGE") != "1":
		var to: Vector3 = (e.chest_pos() if e.has_method("chest_pos") else e.global_position) - eye
		if to.length() > 90.0:   # data/merge02/soldiers.json ai.sight.max_m
			return false
	if e.has_meta("ft_decoy"):   # CS1 ADD5 crowd arm: UNSC decoys stand behind cover (never seen), so only the turret can be picked
		return false
	if e.has_method("ft_sees"):   # V68 FORTTURRET: a fortress turret: its own hulls do not hide it
		return e.ft_sees(d, eye)   # V68 FORTTURRET
	return true

func _perceive() -> void:
	var near: Array = []
	if OS.get_environment("FT_AI_ARM") == "crowd":   # CS1 ADD5: brain.gd's own path when no worker answer: every enemy (turrets too, via the enemies hook), nearest first
		for e in d._enemies_of_build(String(s.team)):
			near.append([(e.global_position as Vector3).distance_squared_to(s.global_position), e])
		near.sort_custom(func(a, b): return a[0] < b[0])
	load("res://fps/v68/fortturret/fortturret.gd").near_add(d, s, near)   # V68 FORTTURRET: a fortress turret in sight range goes first in the list checked (the worker list has none; off: returns at once)
	var checked := 0
	for item in near:
		var e = item[1]
		if checked >= 8:
			break
		checked += 1
		if target_id == -1 and _can_see(e):
			target_id = int(e.id)
