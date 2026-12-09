## CS1 ADD9 stand-in of fps/merge02/brain.gd for the underfire gate: learn(), on_near_miss(), the unseen-shooter part of on_damaged(), the range test
## of _can_see() and the two _fire_control() gates that hold fire (no line of sight; past the gun's range) are COPIED from the real file (fold copy
## 739ce7a0); the rest (cover, search, the target pick) is the real game's and is gated on the PC (probe_fort.gd FORT-UNDERFIRE).
extends RefCounted
var d
var s
var beliefs: Dictionary = {}
var target_id := -1
var alert_dir := Vector3.ZERO
var alert_until := -1.0
var suppression := 0.0
var last_hit_by := -1
var last_hit_t := -99.0
var ai := {"hit": {"face_s": 0.6}, "sight": {"max_m": 90.0}}
var gun_range_m := 60.0   ## GUESS stand-in (plasma rifle); the real one is s.weapon.range_m()

func learn(eid: int, pos: Vector3, vel: Vector3, t: float, src: String, los := false) -> void:
	if not beliefs.has(eid):
		beliefs[eid] = {"pos": pos, "vel": vel, "t_seen": t, "src": src, "los": los, "t_first": t, "t_los": t if los else -99.0}
		return
	var b: Dictionary = beliefs[eid]
	if t >= float(b.t_seen) - 0.001:
		b.pos = pos
		b.vel = vel
		b.t_seen = t
		b.src = src
		if los:
			b.los = true
			b.t_los = t

func on_near_miss(amount: float) -> void:
	suppression = minf(2.0, suppression + amount)

func on_damaged(from_pos: Vector3, shooter_id: int, _amount: float, _part: String) -> void:
	var now: float = d.clock
	last_hit_by = shooter_id
	last_hit_t = now
	suppression = minf(2.0, suppression + 0.6)
	var shooter = d.target_by_id(shooter_id)
	if shooter != null and not bool(beliefs.get(shooter_id, {}).get("los", false)):
		var to: Vector3 = from_pos - s.global_position
		to.y = 0.0
		alert_dir = to
		alert_until = now + float(ai.hit.face_s) + 0.6
		learn(shooter_id, from_pos + Vector3(0.0, 1.0, 0.0), Vector3.ZERO, now, "hit")

## _can_see's first early-out (range), then the turret's own sight test
func can_see(e) -> bool:
	var eye: Vector3 = s.global_position + Vector3(0, 1.6, 0)
	if (e.chest_pos() - eye).length() > float(ai.sight.max_m):
		return false
	return e.ft_sees(d, eye)

## _fire_control's hold rules: "" = would fire, else why not
func fire_hold(tgt) -> String:
	var target_los: bool = can_see(tgt)
	if not target_los:
		return "no line of sight (beyond 90 m or blocked)"
	if s.global_position.distance_to(tgt.global_position) > gun_range_m:
		return "beyond gun range"
	return ""
