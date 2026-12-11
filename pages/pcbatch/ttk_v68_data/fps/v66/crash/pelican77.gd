## V66 CRASH (S-2026-11-28-CRASH): the approved D77 Pelican (Astra AIR-01 R4, Costa 26 Nov: "same for pelican I like it") as the game's Pelican.
## Switch pelican77_v66 (env REACH_PELICAN77_V66=on|off beats data/v66/crash.json; OFF in the file): its row (data/v66/crash/pelican77.json, written by
## tools/v66/crash/make_pelican77.py) is laid over the game's 'dropship' tuning row: model, hitboxes, seat, boarding point, size. Handling is the Pelican's own.
## OFF = nothing read, the old Pelican. Everything here is fiction (a video game).
extends RefCounted

const ROW_PATH := "res://data/v66/crash/pelican77.json"
const MERGE_KEYS := ["model", "collisionData", "seat", "boardAnchor", "exitCandidates", "length", "width", "height", "cameraLength", "cameraHeight", "cameraMinimum", "displayName"]
static var _row: Dictionary = {}

static func on() -> bool:
	var env := OS.get_environment("REACH_PELICAN77_V66").to_lower()
	if env == "off":
		return false
	if env == "on":
		return true
	var d = JSON.parse_string(FileAccess.get_file_as_string("res://data/v66/crash.json")) if FileAccess.file_exists("res://data/v66/crash.json") else null
	return d is Dictionary and bool((d.get("flags", {}) as Dictionary).get("pelican77_v66", false))

static func row() -> Dictionary:
	if _row.is_empty() and FileAccess.file_exists(ROW_PATH):
		var d = JSON.parse_string(FileAccess.get_file_as_string(ROW_PATH))
		if d is Dictionary:
			_row = d.get("row", {})
	return _row

## This craft wears the D77 Pelican now.
static func is_d77(c) -> bool:
	if not on() or c == null or String(c.get("actor_id")) != "pelican":
		return false
	var t = c.get("tuning")
	return t is Dictionary and bool((t as Dictionary).get("pelican77_v66", false))

## demo.gd: lay the D77 row over the 'dropship' row (same dictionary back; untouched when OFF).
static func apply(tuning: Dictionary) -> Dictionary:
	if not on() or row().is_empty() or not tuning.has("dropship"):
		return tuning
	var t: Dictionary = (tuning["dropship"] as Dictionary).duplicate(true)
	for k in MERGE_KEYS:
		if row().has(k):
			t[k] = row()[k]
	t["pelican77_v66"] = true
	if load("res://fps/v68/perf68/perf68.gd").flag("pelmerge_v68"):   # V68 B1: the skinned merge (383 -> 14 draws), parts kept as bones
		t["model"] = String(load("res://fps/v68/perf68/perf68.gd").value("pelmerge_model", t["model"]))
	tuning["dropship"] = t
	return tuning
