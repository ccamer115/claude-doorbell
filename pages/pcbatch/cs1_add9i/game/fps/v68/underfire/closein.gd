extends RefCounted
## CLOSEIN_V68 (CS1 ADD9f, Claude2 9 Dec 2026; Claude1 ruling 21:52Z, review 6269920197). Fiction: a video game.
## "Grunts under fire from a turret they can't reach should close to inside their weapon range or take cover, not stand at 53 m or walk away.
## It doesn't move the squad area." Measured before (Claude1 cloud run, ADD9c probe): a grunt shot at from 80 m (plasma rifle range_m 40) ran to
## 53 m, stood ~8 s, backed off to 68 m; his mate walked away to 119 m (the squad mind's "back into the squad's area"; commit.gd clamps his own advance).
## Now (switch closein_v68, needs underfire_v68): underfire.gd arm() marks a soldier shot at by turret `tid` when the turret is past his gun's range.
## brain.gd _decide (ONE marked line, before LadderV63/SquadMindV59) asks decide() each think while the mark lasts (ADD9h: own_s, see below):
##  1. cover_first: his own cover search once (brain._pick_cover("threat")); taken -> the brain runs it as any cover move, and this lets go.
##  2. else he runs ("closein", a move reason outside commit.gd's own-fight list, so the area clamp and turn gate leave it alone) to a point
##     range_frac x range_m from the turret on the line to it; the turret is his target while he runs (state ADVANCE fires once in range and seen).
##  3. inside range and seen: he stops, OPEN, turret as target, and holds there (brain._fire_control does the shooting) until the mark ends.
## The squad's area, assign and orders are not touched; when the mark ends the squad mind owns him again.
## CS1 ADD9h (Claude1 22:57Z, ADD9g cloud: far150 failed ON, "the squad's HOLD planner pulls them back"; closein ended 4 = the shot_at belief decays
## at underfire's decay_s 10 s, which ended the mark while he was still running in from 150 m):
##  - close-in OWNS his movement until he has fired from inside range (then fire_hold_s more) or reached cover, or own_s runs out: then it hands
##    him back. While it owns him it keeps the turret's belief current (src "closein": he is being shot at by it and runs at it), so the 10 s decay
##    no longer ends it.
##  - an EXPLICIT HOLD/GUARD order (squad mind order kind) wins: under turret fire he takes the nearest cover INSIDE the hold radius (the mind's
##    area_m round the hold point) and never runs forward; no cover there = he holds where he is (counted hold_nocover).
## Off: decide() returns false after one static bool read (the brain's think as before). Nothing here fires a gun.
const PATH := "res://data/v68/underfire/closein_v68.json"
const META := "closein_v68"
const REASON := "closein"
static var _cfg = null
static var _on = null
static var stats := {"armed": 0, "in_range_at_arm": 0, "cover": 0, "moves": 0, "in_range": 0, "held_thinks": 0, "ended": 0, "us": 0,
	"end_fired": 0, "end_cover": 0, "end_timeout": 0, "end_gone": 0, "end_flee": 0, "belief_kept": 0, "hold_cover": 0, "hold_nocover": 0}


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
		m = {"tid": tid, "t0": now, "phase": "new", "dest": Vector3.INF, "fired_t": -1.0}
		stats.armed = int(stats.armed) + 1
		m.until = now + float(val("own_s", 40.0))   # ADD9h: one window per arming (a new shot does not stretch it; the next arming after hand-back does)
	b.set_meta(META, m)


static func _end(b, why: String) -> bool:
	if b.has_meta(META):
		b.remove_meta(META)
		stats.ended = int(stats.ended) + 1
		stats["end_" + why] = int(stats.get("end_" + why, 0)) + 1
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


## ADD9h: the squad's explicit hold, if any: {at, r} (order kind HOLD or GUARD, given by a person, the commander or a probe); {} = none
static func hold_info(b) -> Dictionary:
	var M = load("res://fps/v59/squadmind/mind.gd")
	var m = M.of(b.d)
	if m == null or m.get("sb") == null:
		return {}
	var q = (m.sb as Dictionary).get(String(b.s.squad))
	if not (q is Dictionary):
		return {}
	var o = (q as Dictionary).get("order", {})
	if not (o is Dictionary) or not (String((o as Dictionary).get("kind", "")) in ["HOLD", "GUARD"]):
		return {}
	var at: Vector3 = (o as Dictionary).get("at", Vector3.INF)
	if at == Vector3.INF or at == Vector3.ZERO:
		at = (q as Dictionary).get("area_c", b.s.global_position)
	var r: float = float((m.c as Dictionary).get("area_m", 18.0)) if m.get("c") is Dictionary else 18.0
	return {"at": at, "r": r}


## ADD9h: the nearest cover point inside the hold radius, taken as the brain's own order hop takes one (brain._begin_order_move)
static func _hold_cover(b, tp: Vector3, h: Dictionary, now: float) -> bool:
	var d = b.d
	if d.get("tactics") == null:
		return false
	d.ensure_nav()
	var cfg: Dictionary = (b.ai.cover as Dictionary).duplicate()
	cfg.max_search_m = float(h.r)
	var q: Dictionary = d.tactics.query_cover(d, b.s, [tp], cfg, b._gun_prefer(), b.cover_pt, true, b._fire_lines(), h.at)
	if q.is_empty() or Vector2((q.pos as Vector3).x - (h.at as Vector3).x, (q.pos as Vector3).z - (h.at as Vector3).z).length() > float(h.r):
		return false
	b._release_cover("order")
	b.cover = q
	b.cover_pt = int(q.idx)
	b.cover_score = float(q.score)
	d.tactics.reserve(b.cover_pt, b.s.id)
	b._set_state("MOVE_COVER")
	b._move_to(q.pos, "run", "cover", true)
	return true


## ADD9i (Claude1 23:12Z ruling 1): an explicit HOLD with no cover inside its radius: he stays inside the radius and does not close in. ADD9h
## returned false here and had already made the turret his target, so the brain's own open fight ran him at it (hold80 ON: 47 m from the hold
## point, radius 12). Now close-in OWNS him for the mark: back inside the radius if he is outside it, else he stands (OPEN) where he is; the turret
## is NOT forced as his target (the brain's own pick and _fire_control fire only at what is in range and seen).
static func _hold(b, m: Dictionary, h: Dictionary) -> bool:
	if not bool(m.get("nocover", false)):
		m.nocover = true
		stats.hold_nocover = int(stats.hold_nocover) + 1
		print("CLOSEIN no cover inside the hold radius (%.0f m round %s) for soldier %s: he holds inside it" % [float(h.r), str(h.at), str(b.s.id)])
	var here: Vector3 = b.s.global_position
	var at: Vector3 = h.at
	var off := Vector3(here.x - at.x, 0.0, here.z - at.z)
	var r: float = float(h.r)
	if off.length() > r - 1.0:
		var dest: Vector3 = at + (off.normalized() * maxf(r - 2.0, 0.0) if off.length() > 0.01 else Vector3.ZERO)
		dest.y = here.y
		if b.d.nav != null and b.d.nav.has_method("nearest_free"):
			dest = b.d.nav.nearest_free(dest)
		if not (bool(b.get("moving")) and String(b.get("move_reason")) == REASON):
			b._move_to(dest, "run", REASON, false)
			stats.hold_back = int(stats.get("hold_back", 0)) + 1
		return true
	if bool(b.get("moving")):
		b._stop_move()   # inside the radius: no move of any kind out of it while close-in owns him
	if String(b.state) != "OPEN":
		b._set_state("OPEN")
	stats.hold_thinks = int(stats.get("hold_thinks", 0)) + 1
	return true


static func _decide(b, now: float) -> bool:
	var m: Dictionary = b.get_meta(META)
	if String(b.state) == "FLEE":
		return _end(b, "flee")
	if now > float(m.until):
		return _end(b, "timeout")
	var tid: int = int(m.tid)
	var tgt = b.d.target_by_id(tid)
	if tgt == null or not tgt.alive:
		return _end(b, "gone")
	var tp: Vector3 = tgt.global_position
	if String(m.phase) == "cover":
		if String(b.state) == "COVER":
			return _end(b, "cover")   # reached cover: handed back
		if String(b.state) == "MOVE_COVER":
			return false   # the brain runs the cover move
		m.phase = "tried"   # the cover move was dropped: close in (or hold) from here
	if String(m.phase) == "new":
		m.hold = hold_info(b)   # ADD9i: latched for the life of the mark (ADD9h re-read it each think and it flickered: held_thinks 46 on hold80)
	var h: Dictionary = m.get("hold", {})
	if String(m.phase) == "new":
		m.phase = "tried"
		if not h.is_empty():
			if _hold_cover(b, tp, h, now):
				m.phase = "cover"
				stats.hold_cover = int(stats.hold_cover) + 1
				return true
		elif bool(val("cover_first", true)) and b._pick_cover("threat", now):
			m.phase = "cover"
			stats.cover = int(stats.cover) + 1
			return true
	if String(b.state) in ["COVER", "MOVE_COVER"]:
		return _end(b, "cover")
	if not h.is_empty():
		return _hold(b, m, h)   # ADD9i: an explicit hold, no cover inside its radius: he stays inside it and does NOT close in
	# keep the turret's belief current while close-in owns him (the shot_at belief decays at underfire's decay_s, 10 s)
	var bel = (b.beliefs as Dictionary).get(tid)
	if not (bel is Dictionary) or not bool((bel as Dictionary).get("los", false)):
		b.learn(tid, tgt.chest_pos() if tgt.has_method("chest_pos") else tp, Vector3.ZERO, now, "closein")
		stats.belief_kept = int(stats.belief_kept) + 1
		bel = (b.beliefs as Dictionary).get(tid)
	# the turret is his target while this lasts (the squad's pick may be the player, -1000, far off: PC/cloud ADD9c runs)
	if int(b.target_id) != tid:
		b.target_id = tid
		b.target_since = now
		b.time_on_target = 0.0
	b.target_los = bool((bel as Dictionary).get("los", false))
	if b.target_los:
		b.last_target_los_t = now
	b.engaged_until = now + 2.0
	if b.s.get("trigger") == true and float(m.fired_t) < 0.0:
		m.fired_t = now
	if float(m.fired_t) >= 0.0 and now - float(m.fired_t) >= float(val("fire_hold_s", 6.0)):
		return _end(b, "fired")   # fired from inside range: handed back
	var here: Vector3 = b.s.global_position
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
