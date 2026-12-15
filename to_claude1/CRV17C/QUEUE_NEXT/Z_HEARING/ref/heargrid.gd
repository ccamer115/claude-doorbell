## Z_HEARING (heargrid_v70, Claude2 cloud, 15 Dec 2026; C++ soldier lane perf, Z_PERCEPTION FINDINGS item "feet hearing 12 %"). Fiction: a video game.
## The feet-hearing loop in brain_base._perceive ran its distance test over EVERY enemy for every soldier that thinks (O(n^2): ~200 x 100 position reads
## a tick at 200 soldiers). On: each team's enemy list (d.enemies_of, one Array per tick, rebuilt when a kill or spawn changes the key) is put once into
## a grid of square cells, cell = feet_m + slack_m. Only plain soldiers on foot go in the grid (SightN._plain: soldier script, not riding); every
## other entry (joiner proxies, MAD craft, turrets, the player proxy, riders) is always a candidate. A query returns the entries of the 3 x 3 cells
## around the listener plus the always list, in the enemy list's own order (sorted indices), so the loop's own test (distance < feet_m, speed,
## not seen) runs on the same enemies in the same order, against CURRENT positions. A soldier that moves after the grid was built this tick is still
## found while it moved less than slack_m (2 m = 120 m/s for one tick; a walker moves ~0.1 m).
## Off = SightN.feet (V68 SIGHTNATIVE hearnative: the C++ near list or the whole list), exactly as before.
## Default ON in data/v70/heargrid.json; env REACH_HEARGRID_V70=on|off wins (PLAY_SAFE: off). Gauge tests/v70heargrid (red: REACH_HEARGRID_CONTROL=noslack).
extends RefCounted
const SwReadV70 := preload("res://fps/v70/swread/swread.gd")   # J6 SWREAD (swread_v70): one switch reader
const SightN := preload("res://fps/v68/sightnative/sightnative.gd")

const PATH := "res://data/v70/heargrid.json"
static var override := -1   ## gauges: 1 on, 0 off, -1 = env, then data
static var _v := -1
static var _slack := -1.0
static var stats := {"builds": 0, "queries": 0, "cand": 0, "always": 0, "us": 0, "build_us": 0, "shadow_miss": 0, "miss_why": ""}
static var prof := false     ## gauges: time every feet() call (both arms) into stats.us
static var shadow := false   ## gauges: also run the full test and count enemies within feet_m the grid did not return (must stay 0)
static var _sol: Script = null
static var _t: Dictionary = {}   ## team -> {"arr": Array, "tick": int, "feet": float, "cells": {Vector2i: PackedInt32Array}, "always": PackedInt32Array, "cell": float}


static func on() -> bool:
	if override >= 0:
		return override == 1
	if _v < 0:
		_v = 1 if SwReadV70.flag("heargrid_v70", PATH, false, false, "REACH_HEARGRID_V70") else 0
	return _v == 1


static func slack() -> float:
	if _slack < 0.0:
		_slack = 2.0
		var f := FileAccess.open(PATH, FileAccess.READ)
		if f != null:
			var j = JSON.parse_string(f.get_as_text())
			if j is Dictionary and (j as Dictionary).has("slack_m"):
				_slack = float(j.slack_m)
		if OS.get_environment("REACH_HEARGRID_CONTROL") == "noslack":   # the red: cells of feet_m only, no slack, and a 1 x 1 query
			_slack = -0.5
	return _slack


## The brain's feet loop iterates this list (the same test runs on every entry, so a superset in the same order gives the same answers).
static func feet(b, enemies: Array, feet_m: float) -> Array:
	var t0 := Time.get_ticks_usec() if prof else 0
	var out: Array
	if not on():
		out = SightN.feet(b, enemies, feet_m)
	else:
		out = _query(b, enemies, feet_m)
	if prof:
		stats.us = int(stats.us) + (Time.get_ticks_usec() - t0)
	return out


static func _grid(b, enemies: Array, feet_m: float) -> Dictionary:
	var team: String = String(b.s.team)
	var tick: int = int(b.d.tick_count)
	var g = _t.get(team)
	if g != null and int(g.tick) == tick and is_same(g.arr, enemies) and float(g.feet) == feet_m:
		return g
	var tb := Time.get_ticks_usec() if prof else 0
	var sl := slack()
	var cell: float = feet_m + maxf(sl, 0.0)
	var inv := 1.0 / cell
	var cells := {}
	var always := PackedInt32Array()
	if _sol == null:
		_sol = load("res://fps/merge02/soldier.gd")
	var sol: Script = _sol
	var i := -1
	for e in enemies:
		i += 1
		if not (e is Node3D) or (e as Node).get_script() != sol or (e as Node).has_meta("crew_ride_v58"):   # SightN._plain inline: a soldier on foot (CrewV58.riding = the meta)
			always.append(i)
			continue
		var p: Vector3 = (e as Node3D).global_position
		var k: int = (floori(p.x * inv) + 32768) * 65536 + (floori(p.z * inv) + 32768)
		if cells.has(k):
			var c: PackedInt32Array = cells[k]
			c.append(i)
			cells[k] = c
		else:
			cells[k] = PackedInt32Array([i])
	g = {"arr": enemies, "tick": tick, "feet": feet_m, "cells": cells, "always": always, "cell": cell, "red": sl < 0.0}
	_t[team] = g
	stats.builds = int(stats.builds) + 1
	if prof:
		stats.build_us = int(stats.build_us) + (Time.get_ticks_usec() - tb)
	return g


static func _query(b, enemies: Array, feet_m: float) -> Array:
	var g: Dictionary = _grid(b, enemies, feet_m)
	var me: Vector3 = b.s.global_position
	var cell: float = g.cell
	var kx := floori(me.x / cell) + 32768
	var kz := floori(me.z / cell) + 32768
	var idx := PackedInt32Array(g.always)
	var cells: Dictionary = g.cells
	var r := 0 if bool(g.red) else 1
	for dx in range(-r, r + 1):
		for dz in range(-r, r + 1):
			var k: int = (kx + dx) * 65536 + kz + dz
			if cells.has(k):
				idx.append_array(cells[k])
	idx.sort()
	var out: Array = []
	out.resize(idx.size())
	for j in idx.size():
		out[j] = enemies[idx[j]]
	stats.queries = int(stats.queries) + 1
	stats.cand = int(stats.cand) + idx.size()
	stats.always = int(stats.always) + (g.always as PackedInt32Array).size()
	if shadow:
		for e in enemies:
			if e is Node3D and (e as Node3D).global_position.distance_to(me) < feet_m and not out.has(e):
				stats.shadow_miss = int(stats.shadow_miss) + 1
				if String(stats.miss_why) == "":
					stats.miss_why = "soldier %s missed enemy %s at %.2f m" % [str(b.s.id), str(e.get("id")), (e as Node3D).global_position.distance_to(me)]
	return out
