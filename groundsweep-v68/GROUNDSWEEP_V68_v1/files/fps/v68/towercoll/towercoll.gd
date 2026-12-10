## V68 TOWERCOLL (switch towercoll_v68, data/v68/towercoll/). GROUNDSWEEP v1.3 tower check, 10 Dec: the Anvil sensor tower, shield tower and
## supply-depot crane boom had hand-made collision boxes whose tops stood over empty air (square corners round round antenna / emitter heads,
## a tall box round a slanted truss boom): 14-15 m2 each, 12-21 m up. NO INVISIBLE WALLS: those rows (and only those) are replaced by a
## convex hull of the art inside the old box where the hull sits on the art, else by the art's own triangles (static concave, both faces).
## Rows come from tools/v68/towercoll/towercoll_fit.py (same piece, same row index). Off = the art collision file as is.
## Env REACH_TOWERCOLL_V68=on|off wins. Fiction: a video game.
extends RefCounted

const PATH := "res://data/v68/towercoll/towercoll.json"
static var _on := -1
static var stats := {"rows": 0}


static func on() -> bool:
	if _on < 0:
		var env := OS.get_environment("REACH_TOWERCOLL_V68").strip_edges().to_lower()
		if env in ["on", "1", "true"]:
			_on = 1
		elif env in ["off", "0", "false"]:
			_on = 0
		else:
			_on = 1 if bool((_doc().get("flags", {}) as Dictionary).get("towercoll_v68", false)) else 0
	return _on == 1


static func _doc() -> Dictionary:
	var f := FileAccess.open(PATH, FileAccess.READ)
	var d = JSON.parse_string(f.get_as_text()) if f != null else null
	return d if d is Dictionary else {}


## anvil_layout: the art collision doc with the fitted rows swapped in (a copy; the loader's own dict is not changed)
static func overlay(coll: Dictionary) -> Dictionary:
	if not on() or coll.is_empty():
		return coll
	var pieces: Dictionary = (_doc().get("pieces", {}) as Dictionary)
	if pieces.is_empty():
		return coll
	var out := coll.duplicate()
	var pc: Dictionary = (coll.get("pieces", {}) as Dictionary).duplicate()
	for glb in pieces:
		if not pc.has(glb):
			continue
		var rows: Array = (pc[glb] as Array).duplicate()
		var rep: Dictionary = pieces[glb]
		for k in rep:
			var i := int(k)
			if i >= 0 and i < rows.size():
				rows[i] = rep[k]
				stats.rows += 1
		pc[glb] = rows
	out["pieces"] = pc
	return out


## the fitted rows of one piece ({"row index": row}), {} when off: tests/v66desert/anvil_coll_gate.gd ARTBOX skips them (no box centre to probe)
static func replaced(glb: String) -> Dictionary:
	if not on():
		return {}
	return ((_doc().get("pieces", {}) as Dictionary).get(glb, {}) as Dictionary)
