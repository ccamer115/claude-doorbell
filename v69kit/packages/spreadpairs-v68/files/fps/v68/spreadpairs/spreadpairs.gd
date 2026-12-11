## SPREADPAIRS (spreadpairs_v68, Claude 1, 9 Dec 2026): the close soldier pairs for spread_v571's settle and bunch loops, found in C++ on a grid
## (class ReachPairs in res://bin/reach_ai.gdextension, its own library; reach_soldier is untouched) instead of two all-pairs GDScript loops that
## read global_position four times a pair (200 soldiers = 19,900 pairs a loop, ~5 ms spikes). The pairs come back in the loops' own order
## (i ascending, then j), so every order, dwell and cooldown is the same. Switch: env REACH_SPREADPAIRS_V68=on (default OFF).
## REACH_SPREADPAIRS_SHADOW=1: both ways side by side, the game keeps the GDScript loops (gauge SPREADPAIRS-SAME, timing per way).
## REACH_SPREADPAIRS_CONTROL=skew: C++ radius 10 % short (red control: SAME must fail). Fiction: a video game.
extends RefCounted

const CLASS_NAME := "ReachPairs"
static var _on := -1
static var _shadow := -1
static var _tried := false
static var _k = null
static var control := OS.get_environment("REACH_SPREADPAIRS_CONTROL").to_lower()
static var stats := {"calls": 0, "pairs": 0, "us_cpp": 0, "shadow_checks": 0, "shadow_diff": 0, "shadow_us_gd": 0, "shadow_us_cpp": 0,
	"fallback": 0, "first_diff": ""}


static func _kern():
	if not _tried:
		_tried = true
		if ClassDB.class_exists(CLASS_NAME):
			_k = ClassDB.instantiate(CLASS_NAME)
		else:
			stats.fallback = 1
			push_error("SPREADPAIRS: spreadpairs_v68 is on but the C++ library did not load (res://bin/reach_ai.gdextension); using GDScript")
			printerr("SPREADPAIRS ERROR: library missing, GDScript loops")
	return _k


## the switch (and the library loaded): spread_v571 takes its pairs from here
static func on() -> bool:
	if _on < 0:
		_on = 1 if OS.get_environment("REACH_SPREADPAIRS_V68").to_lower() == "on" else 0
	return _on == 1 and _kern() != null


static func shadow() -> bool:
	if _shadow < 0:
		_shadow = 1 if OS.get_environment("REACH_SPREADPAIRS_SHADOW") == "1" else 0
	return _shadow == 1 and _kern() != null


static func _gather(live: Array, mode: int) -> Array:
	var pos := PackedVector3Array()
	pos.resize(live.size())
	var tm := PackedInt32Array()
	if mode == 1:
		tm.resize(live.size())
	var ids := {}
	for i in live.size():
		pos[i] = live[i].global_position
		if mode == 1:
			var tn: String = String(live[i].team)
			if not ids.has(tn):
				ids[tn] = ids.size()
			tm[i] = int(ids[tn])
	return [pos, tm]


static func _cpp(g: Array, r2: float, mode: int) -> PackedInt32Array:
	if _kern() == null:
		return PackedInt32Array()
	return _k.close_pairs(g[0], g[1], r2 * (0.81 if control == "skew" else 1.0), mode)


## mode 0 = settle (any team, d2 < r2); mode 1 = bunch (same team, d2 <= r2). Flat [i0, j0, i1, j1, ...].
static func pairs(live: Array, r2: float, mode: int) -> PackedInt32Array:
	var t0 := Time.get_ticks_usec()
	var out: PackedInt32Array = _cpp(_gather(live, mode), r2, mode)
	stats.us_cpp += Time.get_ticks_usec() - t0
	stats.calls += 1
	stats.pairs += out.size() / 2
	return out


## SHADOW: the GDScript loop exactly as spread_v571 runs it, and the C++ answer; counted, never used
static func shadow_check(live: Array, r2: float, mode: int) -> void:
	var t0 := Time.get_ticks_usec()
	var gd := PackedInt32Array()
	var n := live.size()
	for i in n:
		var a: Node = live[i]
		for j in range(i + 1, n):
			var b: Node = live[j]
			if mode == 1 and a.team != b.team:
				continue
			var dx: float = b.global_position.x - a.global_position.x
			var dz: float = b.global_position.z - a.global_position.z
			var d2: float = dx * dx + dz * dz
			if (mode == 0 and d2 < r2) or (mode == 1 and d2 <= r2):
				gd.append(i)
				gd.append(j)
	var t1 := Time.get_ticks_usec()
	var cp: PackedInt32Array = _cpp(_gather(live, mode), r2, mode)
	var t2 := Time.get_ticks_usec()
	stats.shadow_checks += 1
	stats.shadow_us_gd += t1 - t0
	stats.shadow_us_cpp += t2 - t1
	if gd != cp:
		stats.shadow_diff += 1
		if String(stats.first_diff) == "":
			stats.first_diff = "mode %d n %d: gdscript %d pairs, c++ %d pairs" % [mode, n, gd.size() / 2, cp.size() / 2]
