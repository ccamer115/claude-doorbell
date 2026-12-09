extends RefCounted
## UNDERFIRE_V68 (CS1 ADD9, Claude2 9 Dec 2026; Claude1 6252773734, 01:49Z). Fiction: a video game.
## Shot-at awareness. The fortress turrets fire 700 m (ground) / 1500 m (air); a soldier sees 90 m (data/merge02/soldiers.json ai.sight.max_m, NOT widened
## here). Before: an Amalgam soldier hit by a turret burst believed the shooter stood at the burst (brain.gd on_damaged learns from_pos = the burst
## point), and a round passing him did nothing (director.gd's near-miss test is for soldiers' and the player's shots only).
## Now (switch underfire_v68): a soldier HIT by a turret round, or NEAR-MISSED (its line passes within near_m of his chest), learns the turret's position
## as a belief, src "shot_at", and reacts as brain.gd does to an unseen shooter that hit him: he turns to it (alert_dir, alert_until = now + ai.hit.face_s
## + 0.6, the same numbers as on_damaged) and holds the belief; a near miss also adds suppression (brain.on_near_miss, the director's amount).
## Everything after that is brain.gd's own: the belief can become his target (the turret's id -1100 - index is known to director.target_by_id, CTR01
## add2 hook), he takes cover / searches / advances as for any known unseen enemy, and he fires ONLY with line of sight inside his own sight and gun
## range (brain.gd _fire_control: `target_los` from _can_see, 90 m; `dist > gun.range_m()` returns). Nothing here fires a gun.
## The belief decays after decay_s (GUESS 10 s) unless the game refreshed it (seen, heard, hit again: its src is then not "shot_at"); brain.gd's own
## forget (30 s) would keep it 3x longer.
## Callers: fps/v68/fortturret/fortturret.gd only (no new line in any game file): its burst (_explode: hit) and the end of each of its rounds (near miss).
## Off: every function returns at once (the game as before).
## CS1 ADD9b (Claude1 05:21Z): the PC row checks brain.gd ACTS on the belief (cover, or advance on the turret) within ~2 s. Lab red only:
## env REACH_UNDERFIRE_CONTROL=nostate = the belief is set but already stale (older than ai.belief.stale_s), so brain.gd's _has_target ignores it and
## no state change follows: FORT-UNDERFIRE must FAIL on its state check while its belief check still passes.
## amalair_v68 (NOT wired, note only): the same call fits an Amalgam craft hit or near-missed by flak: shot_at(d, pilot, -1100 - i, turret, "flak") on the
## craft's crew brains would let a pilot turn on the turret; the craft AI there has no belief table of its own (see the ADD9 handback).
const PATH := "res://data/v68/underfire/underfire_v68.json"
const SRC := "shot_at"
const CI := preload("res://fps/v68/underfire/closein.gd")   ## CS1 ADD9f (closein_v68): close in or take cover (off: arm() returns at once)
static var _cfg = null
static var held: Array = []   ## [WeakRef brain, target id, time learned]
## CS1 ADD9d (Claude1 6267866720): the beliefs THIS file made, per soldier id: {t, tid, pos, why, stale}. Read by the PC probe only (FORT-UNDERFIRE reads
## the belief underfire produced, not the brain's src, which aggro_v66 rewrites to "aggro" every think while it holds a contact). Bookkeeping only:
## nothing in the game reads it, and no behaviour changes.
static var made: Dictionary = {}
static var stats := {"hit": 0, "near": 0, "near_checks": 0, "already_seen": 0, "learned": 0, "decayed": 0, "refreshed": 0, "us": 0}


static func cfg() -> Dictionary:
	if _cfg == null:
		var d = JSON.parse_string(FileAccess.get_file_as_string(PATH)) if FileAccess.file_exists(PATH) else null
		_cfg = d if d is Dictionary else {}
	return _cfg


static func on() -> bool:
	var e := OS.get_environment("REACH_UNDERFIRE_V68").strip_edges().to_lower()
	if e in ["on", "1", "true"]:
		return true
	if e in ["off", "0", "false"]:
		return false
	return bool(cfg().get("on", false))


static func control() -> String:
	return OS.get_environment("REACH_UNDERFIRE_CONTROL").strip_edges().to_lower()


static func val(k: String, dflt):
	return cfg().get(k, dflt)


## soldier `s` (director `d`) was shot at by shooter `tid` standing at `src_pos` (why: "hit" | "near")
static func shot_at(d, s, tid: int, src_pos: Vector3, why: String) -> void:
	if not on() or s == null or not is_instance_valid(s) or not s.alive:
		return
	var b = s.get("brain")
	if b == null:
		return
	var now: float = float(d.clock) if d != null and d.get("clock") != null else 0.0
	stats[why] = int(stats.get(why, 0)) + 1
	if why == "near" and b.has_method("on_near_miss"):
		b.on_near_miss(float(val("suppress", 0.25)))
	var bel: Dictionary = (b.beliefs as Dictionary).get(tid, {})
	if bool(bel.get("los", false)):
		stats.already_seen = int(stats.already_seen) + 1   # he sees it: his own sight owns the belief
		CI.arm(b, tid, src_pos, now)   # CS1 ADD9g: seen but past his gun's range is still a turret he can't reach (ADD9f armed only unseen: stats 0 at 80 m)
		return
	b.learn(tid, src_pos, Vector3.ZERO, now, SRC)
	made[int(s.id)] = {"t": now, "tid": tid, "pos": src_pos, "why": why, "stale": control() == "nostate"}   # CS1 ADD9d: for the probe
	if control() == "nostate":   # lab red only: the belief is there but stale (brain.gd stale_s), so nothing acts on it
		var stale := 12.0
		var ai0 = b.get("ai")
		if ai0 is Dictionary and (ai0 as Dictionary).has("belief"):
			stale = float((ai0.belief as Dictionary).get("stale_s", 12.0))
		(b.beliefs[tid] as Dictionary).t_seen = now - stale - 1.0
		stats.learned = int(stats.learned) + 1
		return
	var to: Vector3 = src_pos - (s as Node3D).global_position
	to.y = 0.0
	b.alert_dir = to
	var face := 0.6
	var ai = b.get("ai")
	if ai is Dictionary and (ai as Dictionary).has("hit"):
		face = float((ai.hit as Dictionary).get("face_s", 0.6))
	b.alert_until = maxf(float(b.alert_until), now + face + 0.6)   # brain.gd on_damaged's unseen-shooter turn
	if d != null and d.has_method("emit"):
		d.emit(s.id, "under_fire", {"src_id": tid, "pos": src_pos, "why": why})
	held.append([weakref(b), tid, now])
	CI.arm(b, tid, src_pos, now)   # CS1 ADD9f: past his gun's range -> close in or take cover (closein_v68)
	stats.learned = int(stats.learned) + 1


## the end of one round: its line a -> b; every Amalgam soldier whose chest it passed within near_m (skip: ids the burst already hit)
static func round_end(d, a: Vector3, b: Vector3, tid: int, src_pos: Vector3, skip: Dictionary) -> void:
	if not on() or d == null:
		return
	var t0 := Time.get_ticks_usec()
	var r2: float = pow(float(val("near_m", 3.0)), 2.0)
	var ab := b - a
	var len2: float = maxf(ab.length_squared(), 0.0001)
	var lo := a.min(b) - Vector3.ONE * (sqrt(r2) + 1.0)   # the line's box grown by near_m (+1 m for the chest height): most soldiers fail this at once
	var hi := a.max(b) + Vector3.ONE * (sqrt(r2) + 1.0)
	var n := 0
	var hits: Array = []
	for o in d.soldiers:
		var p: Vector3 = (o as Node3D).global_position
		if p.x < lo.x or p.x > hi.x or p.z < lo.z or p.z > hi.z:
			continue
		if not o.alive or o.team != "cov" or skip.has(o.id):
			continue
		n += 1
		var c: Vector3 = p + Vector3(0.0, 1.0, 0.0)   # the chest point director.gd's near-miss test uses
		var t: float = clampf((c - a).dot(ab) / len2, 0.0, 1.0)
		if (a + ab * t).distance_squared_to(c) <= r2:
			hits.append(o)
	stats.near_checks = int(stats.near_checks) + n
	for o in hits:
		shot_at(d, o, tid, src_pos, "near")
	stats.us = int(stats.us) + (Time.get_ticks_usec() - t0)


## once a physics tick (fortturret.gd): a "shot_at" belief older than decay_s is forgotten (and stops being his target)
static func tick(now: float) -> void:
	if held.is_empty():
		return
	var ds: float = float(val("decay_s", 10.0))
	for i in range(held.size() - 1, -1, -1):
		var h: Array = held[i]
		var b = (h[0] as WeakRef).get_ref()
		if b == null:
			held.remove_at(i)
			continue
		var tid: int = h[1]
		var bel = (b.beliefs as Dictionary).get(tid)
		if not (bel is Dictionary) or String(bel.src) != SRC:
			if bel is Dictionary:
				stats.refreshed = int(stats.refreshed) + 1   # seen / heard / hit since: the game's own rules own it now
			held.remove_at(i)
			continue
		if float(bel.t_seen) > float(h[2]) + 0.001:
			held.remove_at(i)   # shot at again since: the newer entry (pushed then) handles it
			continue
		if now - float(bel.t_seen) >= ds:
			(b.beliefs as Dictionary).erase(tid)
			if int(b.target_id) == tid:
				b.target_id = -1
			stats.decayed = int(stats.decayed) + 1
			held.remove_at(i)
