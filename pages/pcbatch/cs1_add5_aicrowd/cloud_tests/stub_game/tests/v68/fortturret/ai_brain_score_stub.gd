## CS1 ADD5 check (Claude1 6252450701): brain.gd's own _perceive (no worker answer: every enemy, nearest first, 8 sight checks, the marked near_add
## line before the loop) and _choose_target's plain score pick, cut down from fps/merge02/brain.gd (V61 NULLSAFE base): beliefs {pos, los, t_seen},
## keep a visible target (no switching for a closer one), drop it when dead or out of sight > los_lost_s, then pick the best score: -distance,
## + visible_bonus if seen, among beliefs fresher than stale_s. Numbers from data/merge02/soldiers.json (keep_s 2, los_lost_s 1.5, visible_bonus 50).
extends RefCounted
var d
var s: Node3D
var target_id := -1
var target_since := -99.0
var beliefs := {}
var checks_soldiers := 0
var checks_turrets := 0
const STALE_S := 6.0

func _can_see(e) -> bool:
	var eye: Vector3 = s.global_position + Vector3(0, 1.6, 0)
	if e.has_method("ft_sees"):   # V68 FORTTURRET: a fortress turret: its own hulls do not hide it
		return e.ft_sees(d, eye)   # V68 FORTTURRET
	return true

func perceive(now: float) -> void:
	var near: Array = []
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
		if e.has_method("ft_sees"): checks_turrets += 1
		else: checks_soldiers += 1
		var vis := _can_see(e)
		var b: Dictionary = beliefs.get(int(e.id), {"t_los": -99.0})
		if vis:
			b.pos = e.global_position
			b.t_seen = now
			b.t_los = now
		b.los = vis
		if vis or beliefs.has(int(e.id)):
			beliefs[int(e.id)] = b

func choose(now: float) -> void:
	var cur = beliefs.get(target_id)
	var keep := false
	if cur != null:
		var tgt = d.target_by_id(target_id)
		var dead: bool = tgt == null or not tgt.alive
		var los_lost: bool = not bool(cur.los) and now - float(cur.t_los) > 1.5
		keep = not dead and not los_lost
		if not keep and dead:
			target_id = -1
	if keep:
		return
	var best := -1
	var best_score := -1e9
	var ids: Array = beliefs.keys()
	ids.sort()
	for eid in ids:
		var b: Dictionary = beliefs[eid]
		if not b.has("t_seen") or now - float(b.t_seen) > STALE_S:
			continue
		var tgt = d.target_by_id(eid)
		if tgt == null or not tgt.alive:
			continue
		var score: float = -(b.pos as Vector3).distance_to(s.global_position)
		if bool(b.los):
			score += 50.0
		if score > best_score:
			best_score = score
			best = eid
	if best != target_id:
		target_id = best
		target_since = now
