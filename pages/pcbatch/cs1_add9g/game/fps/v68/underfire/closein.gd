extends RefCounted
## CLOSEIN_V68 (CS1 ADD9f, Claude2 9 Dec 2026; Claude1 ruling 21:52Z, review 6269920197). Fiction: a video game.
## "Grunts under fire from a turret they can't reach should close to inside their weapon range or take cover, not stand at 53 m or walk away.
## It doesn't move the squad area." Measured before (Claude1 cloud run, ADD9c probe): a grunt shot at from 80 m (plasma rifle range_m 40) ran to
## 53 m, stood ~8 s, backed off to 68 m; his mate walked away to 119 m (the squad mind's "back into the squad's area"; commit.gd clamps his own advance).
## Now (switch closein_v68, needs underfire_v68): underfire.gd arm() marks a soldier shot at by turret `tid` when the turret is past his gun's range.
## brain.gd _decide (ONE marked line, before LadderV63/SquadMindV59) asks decide() each think while the mark lasts (hold_s, refreshed by each new shot):
##  1. cover_first: his own cover search once (brain._pick_cover("threat")); taken -> the brain runs it as any cover move, and this lets go.
##  2. else he runs ("closein", a move reason outside commit.gd's own-fight list, so the area clamp and turn gate leave it alone) to a point
##     range_frac x range_m from the turret on the line to it; the turret is his target while he runs (state ADVANCE fires once in range and seen).
##  3. inside range and seen: he stops, OPEN, turret as target, and holds there (brain._fire_control does the shooting) until the mark ends.
## The squad's area, assign and orders are not touched; when the mark ends (time, turret wrecked, belief gone) the squad mind owns him again.
## Off: decide() returns false after one static bool read (the brain's think as before). Nothing here fires a gun.
const PATH := "res://data/v68/underfire/closein_v68.json"
const META := "closein_v68"
const REASON := "closein"
static var _cfg = null
static var _on = null
static var stats := {"armed": 0, "in_range_at_arm": 0, "cover": 0, "moves": 0, "in_range": 0, "held_thinks": 0, "ended": 0, "us": 0}


static func cfg() -> Dictionary:
	if _cfg == null:
		var d = JSON.parse_string(FileAccess.get_file_as_string(PATH)) if FileAccess.file_exists(PATH) else null
		_cfg = d if d is Dictionary else {}
	return _cfg


static func on() -> bool:
	if _on == null:
		var e := OS.get_environment("REACH_CLOSEIN_V68").strip_edges().to_lower()
		_on = true if e in ["on", "1", "true"] else false if e in ["off", "0", "false"] else bool(cfg().get("on", false))
	return bool(_on)


static func val(k: String, dflt):
	return cfg().get(k, dflt)


static func _gun_r(b) -> float:
	var w = b.s.get("weapon")
	return float(w.range_m()) if w != null and w.has_method("range_m") else 40.0


## underfire.gd shot_at (after the belief is learned): soldier brain `b` was shot at by turret `tid` standing at `src_pos`
static func arm(b, tid: int, src_pos: Vector3, now: float) -> void:
	if not on() or b == null:
		return
	var here: Vector3 = b.s.global_position
	if Vector2(src_pos.x - here.x, src_pos.z - here.z).length() <= _gun_r(b):
		stats.in_range_at_arm = int(stats.in_range_at_arm) + 1
		return   # he can reach it: the brain's own fight
	var m: Dictionary = b.get_meta(META) if b.has_meta(META) else {}
	if m.is_empty() or int(m.tid) != tid:
		m = {"tid": tid, "t0": now, "phase": "new", "dest": Vector3.INF}
		stats.armed = int(stats.armed) + 1
	m.until = now + float(val("hold_s", 25.0))
	b.set_meta(META, m)


static func _end(b, why: String) -> bool:
	if b.has_meta(META):
		b.remove_meta(META)
		stats.ended = int(stats.ended) + 1
	if bool(b.get("moving")) and String(b.get("move_reason")) == REASON:
		b._stop_move()
	return false


## brain.gd _decide, one marked line: true = this think is taken
static func decide(b, now: float) -> bool:
	if not on() or not b.has_meta(META):
		return false
	var t0 := Time.get_ticks_usec()
	var r := _decide(b, now)
	stats.us = int(stats.us) + (Time.get_ticks_usec() - t0)
	return r


static func _decide(b, now: float) -> bool:
	var m: Dictionary = b.get_meta(META)
	if now > float(m.until) or String(b.state) == "FLEE":
		return _end(b, "time")
	var tid: int = int(m.tid)
	var tgt = b.d.target_by_id(tid)
	var bel = (b.beliefs as Dictionary).get(tid)
	if tgt == null or not tgt.alive or not (bel is Dictionary):
		return _end(b, "gone")
	if String(m.phase) == "cover":
		return false   # the brain runs his cover move / cover (counted once)
	if String(m.phase) == "new" and bool(val("cover_first", true)):
		m.phase = "tried"
		if b._pick_cover("threat", now):
			m.phase = "cover"
			stats.cover = int(stats.cover) + 1
			return true
	if String(b.state) in ["COVER", "MOVE_COVER"]:
		return false
	# the turret is his target while this lasts (the squad's pick may be the player, -1000, far off: PC/cloud ADD9c runs)
	if int(b.target_id) != tid:
		b.target_id = tid
		b.target_since = now
		b.time_on_target = 0.0
	b.target_los = bool((bel as Dictionary).get("los", false))
	if b.target_los:
		b.last_target_los_t = now
	b.engaged_until = now + 2.0
	var here: Vector3 = b.s.global_position
	var tp: Vector3 = tgt.global_position
	var flat := Vector3(tp.x - here.x, 0.0, tp.z - here.z)
	var dist: float = flat.length()
	var want: float = _gun_r(b) * float(val("range_frac", 0.8))
	if dist <= want + 1.5 and b.target_los:   # 1.5 m: arrival slack of a walk (it stops short of its goal)
		if bool(b.get("moving")) and String(b.get("move_reason")) == REASON:
			b._stop_move()
		if String(b.state) != "OPEN":
			b._set_state("OPEN")
			stats.in_range = int(stats.in_range) + 1
		stats.held_thinks = int(stats.held_thinks) + 1
		return true
	# run in: to want (or 10 m nearer than that when in range but not seen yet), on the line to the turret
	var stop_at: float = want if dist > want + 1.5 else maxf(want - 10.0, 6.0)
	var dest: Vector3 = tp - flat.normalized() * stop_at
	dest.y = here.y
	if b.d.nav != null and b.d.nav.has_method("nearest_free"):
		dest = b.d.nav.nearest_free(dest)
	var cur: Vector3 = m.dest
	if not (bool(b.get("moving")) and String(b.get("move_reason")) == REASON and cur != Vector3.INF and cur.distance_to(dest) < float(val("repath_m", 3.0))):
		if String(b.state) != "ADVANCE":
			b._set_state("ADVANCE")
		b._move_to(dest, "run", REASON, false)
		m.dest = dest
		stats.moves = int(stats.moves) + 1
	return true
