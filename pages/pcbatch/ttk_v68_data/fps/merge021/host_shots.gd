## MERGE-02_1 N2: THE HOST REFEREES A SEAT'S SHOT AT SOLDIERS (R-T17-27: your own body moves on your own PC at once; the host decides what your shots hit). The seat's window draws the
## soldiers a little behind the host (the interpolation delay, ~62 ms, plus the transit of the batch), so a shot aimed at a drawn soldier would miss a running one if the host tested
## it against where the soldier is now. The host therefore keeps each soldier's last second of positions (`record`, every physics tick) and tests the shot against where the soldier WAS
## when the seat drew it: the shot's age = (host ticks since the seat's replica was at `fired_tick`) / 60 + the seat's drawing delay. The test is a capsule (the soldier's own radius and
## height, a little forgiveness) against the ray in R23's frame (the seat sends the R23-frame origin and direction beside the sim-frame ones, fps_door_m02.gd), with the hangar's
## walls and hulls blocking (the same ray mask the soldiers' own shots use). Damage is the player's rifle number through the soldier's own take_damage (no friendly fire on the
## marines: a marine in the line blocks the shot, as in the single window). Fiction (a video game: hit points are numbers in a simulation).
extends RefCounted

const Cfg := preload("res://fps/merge02/cfg.gd")
const HangarV572 := preload("res://fps/merge02/hangar_v572.gd")   # V57_2 HANGAR B2
const VehFix := preload("res://fps/v58/vehfix_v58.gd")   # V58 VEHFIX: the shot-only layer of the hangar hulls
const HitFeedV59 := preload("res://fps/v59/feela/hitfeed.gd")   # V59 FEELA HITFEED

const HIST_S := 1.0
const FORGIVE_M := 0.12          ## added to the capsule radius: the aim error a player's crosshair has on a body drawn 60 ms behind
const MASK_WORLD := 1 | 4         ## the hangar and parked hulls block a shot (fps/merge02/director.gd MASK_LOS)
const MAX_RANGE := 400.0          ## R23's rifle ray

static var hist: Dictionary = {}  ## soldier id -> [[clock, pos], ...]
static var stats := {"shots": 0, "hits": 0, "head": 0, "blocked": 0, "friendly_block": 0, "no_target": 0}
static var control_no_rewind := false   ## gauge control (HITREG-style): test against where the soldier is NOW, not where the seat drew it


## Every physics tick: remember where each soldier is.
static func record(d: Node) -> void:
	var t: float = d.clock
	for s in d.soldiers:
		var h: Array = hist.get(s.id, [])
		h.append([t, s.global_position])
		while h.size() > 1 and t - float(h[0][0]) > HIST_S:
			h.pop_front()
		hist[s.id] = h
	if hist.size() > d.soldiers.size() + 8:
		for k in hist.keys():
			if not d.by_id.has(k):
				hist.erase(k)


static func pos_at(d: Node, s: Node, age_s: float) -> Vector3:
	var h: Array = hist.get(s.id, [])
	if h.is_empty() or age_s <= 0.0 or control_no_rewind:
		return s.global_position
	var t: float = float(d.clock) - age_s
	if t <= float(h[0][0]):
		return h[0][1]
	for i in range(h.size() - 1, 0, -1):
		if float(h[i - 1][0]) <= t:
			var a: Array = h[i - 1]
			var b: Array = h[i]
			var u: float = clampf((t - float(a[0])) / maxf(1e-6, float(b[0]) - float(a[0])), 0.0, 1.0)
			return (a[1] as Vector3).lerp(b[1], u)
	return h[0][1]


## Closest approach of the ray (o + t d, t >= 0, d a unit vector) to the segment (a to b): returns [distance, t, s] (s = 0 at a, 1 at b).
static func ray_segment(o: Vector3, dir: Vector3, a: Vector3, b: Vector3) -> Array:
	var v: Vector3 = b - a
	var w: Vector3 = o - a
	var dd: float = dir.dot(dir)
	var dv: float = dir.dot(v)
	var vv: float = v.dot(v)
	var dw: float = dir.dot(w)
	var vw: float = v.dot(w)
	var det: float = dd * vv - dv * dv
	var t: float = 0.0
	var s: float = 0.0
	if vv > 1e-9:
		if det > 1e-9:
			t = (dv * vw - vv * dw) / det
			s = (dd * vw - dv * dw) / det
		s = clampf(s, 0.0, 1.0)
		t = maxf(0.0, (s * dv - dw) / dd)
		s = clampf((t * dv + vw) / vv, 0.0, 1.0)
	else:
		t = maxf(0.0, -dw / dd)
	var pr: Vector3 = o + dir * t
	var ps: Vector3 = a + v * s
	return [pr.distance_to(ps), t, s]


## Resolve one rifle shot. `age_s`: how far back to put the soldiers. Returns {"hit": bool, "id": int, "part": String, "dist": float, "blocked": bool}.
static func referee(d: Node, space: PhysicsDirectSpaceState3D, origin: Vector3, dir: Vector3, age_s: float) -> Dictionary:
	stats["shots"] += 1
	dir = dir.normalized()
	var wall := MAX_RANGE
	var q := PhysicsRayQueryParameters3D.create(origin, origin + dir * MAX_RANGE, MASK_WORLD | VehFix.shot_mask())   # V58 VEHFIX
	var wh: Dictionary = space.intersect_ray(q)
	if not wh.is_empty():
		wall = origin.distance_to(wh.position)
	var best: Node = null
	var best_t := 1e9
	var best_s := 0.0
	var best_h := 1.0
	var best_y0 := 0.0                # V57_2 HANGAR B2: the best soldier's feet (the hit height is read off the ray, not off the capsule axis)
	for s in d.soldiers:
		if not s.alive:
			continue
		var def: Dictionary = s.def
		var h: float = lerpf(float(def.height_m), float(def.height_m) * 0.64, float(s.crouch))
		var a: Vector3 = pos_at(d, s, age_s) + Vector3(0.0, float(def.radius_m), 0.0)
		var b: Vector3 = a + Vector3(0.0, maxf(0.0, h - 2.0 * float(def.radius_m)), 0.0)
		var rs: Array = ray_segment(origin, dir, a, b)
		if float(rs[0]) <= float(def.radius_m) + FORGIVE_M and float(rs[1]) < best_t:
			best = s
			best_t = float(rs[1])
			best_s = float(rs[2])
			best_h = h
			best_y0 = (pos_at(d, s, age_s) as Vector3).y   # V57_2 HANGAR B2
	if best == null:
		stats["no_target"] += 1
		return {"hit": false}
	if best_t > wall:
		stats["blocked"] += 1
		return {"hit": false, "blocked": true}
	if best.team == "unsc":
		stats["friendly_block"] += 1      # no friendly fire on the marines: a marine in the line takes the shot, nobody is hurt
		return {"hit": false, "blocked": true, "friendly": true}
	var frac: float = (best_s * maxf(0.0, best_h - 2.0 * float(best.def.radius_m)) + float(best.def.radius_m)) / maxf(best_h, 0.1)
	if HangarV572.on("headref_v572"):
		# V57_2 HANGAR B2: the capsule-axis fraction tops out at (height - radius) / height = 0.836 for a 1.83 m / 0.3 m marine, so no shot could ever be a head shot on this path
		# (the player's own hitbox path does classify heads). Use the height the ray actually passes at its closest approach to the body, over the soldier's height.
		frac = clampf((origin.y + dir.y * best_t - best_y0) / maxf(best_h, 0.1), 0.0, 1.0)
	var part := "head" if frac >= 0.86 else ("torso" if frac >= 0.40 else "leg")
	var dmg: float = float(Cfg.doc().player_rifle_vs_soldier.damage)
	HitFeedV59.seat_shot = true   # V59 FEELA HITFEED: a seat's shot draws no marker or sound in this (the host) window
	best.take_damage(dmg, part, origin, -1000, "player_rifle")
	HitFeedV59.seat_shot = false
	d.stats.hits += 1
	stats["hits"] += 1
	if part == "head":
		stats["head"] += 1
	return {"hit": true, "id": best.id, "part": part, "dist": best_t}
