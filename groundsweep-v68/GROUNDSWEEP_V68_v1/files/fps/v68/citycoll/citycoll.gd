## V68 CITYCOLL (switch citycoll_v68, data/v68/citycoll/). GROUNDSWEEP v1.2 LOOSE list, 10 Dec: 55 damaged desert city buildings had collision
## standing 3.5 m (one storey) above the drawn rubble over 80-150 m2 each.
## Cause (fps/v66/desert/cities.gd _shell): a damaged, not enterable shell gets one solid box over its whole ground storey (f0 .. f0 + STOREY).
## When only one storey survives, the slab drawn on top of that box is the BROKEN one (a frame round a random hole), so through the hole you see
## the ground-storey floor while the collision is a flat roof 3.5 m up: an invisible block inside the ruin.
## On: the ground-storey solid is built as the four boxes round that hole (the same rectangles as the drawn broken slab), so the hole is open
## down to the floor. Buildings with two or more storeys (whole slab over the box) and every other kind are untouched. The random numbers
## cities.gd draws are not changed (the hole is recorded, not re-rolled). Off = one box as before.
## v1.4 (NO INVISIBLE WALLS / no trap, 10 Dec): the open hole is a pit as deep as the ground storey, so a DRAWN rubble stair (concrete blocks,
## <= 0.9 m rise each, from the lowest ground under the building) is built against the hole's far side with matching collision:
## anyone who drops in can climb out. Only seen looking down into the hole. Env REACH_CITYCOLL_V68=on|off wins.
## Fiction: a video game.
extends RefCounted

const PATH := "res://data/v68/citycoll/citycoll.json"
static var _on := -1
static var stats := {"split": 0, "steps": 0}
const RISE_MAX := 0.9      # m per step: the infantry jump clears 1.36 m (tuning jump 7.0, gravity 18)
const STEP_DEPTH := 0.9
const STEP_WIDTH := 1.8


static func on() -> bool:
	if _on < 0:
		var env := OS.get_environment("REACH_CITYCOLL_V68").strip_edges().to_lower()
		if env in ["on", "1", "true"]:
			_on = 1
		elif env in ["off", "0", "false"]:
			_on = 0
		else:
			var f := FileAccess.open(PATH, FileAccess.READ)
			var d = JSON.parse_string(f.get_as_text()) if f != null else null
			_on = 1 if d is Dictionary and bool(((d as Dictionary).get("flags", {}) as Dictionary).get("citycoll_v68", false)) else 0
	return _on == 1


## The boxes ([lo, hi], building-local) that replace the one ground-storey solid, or [] = keep the one box.
static func solid_boxes(ctx: Dictionary, w: float, d: float, solid_from: float, solid_to: float) -> Array:
	if not on() or not ctx.has("hole68"):
		return []
	var h: Array = ctx["hole68"]     # [hx, hz, hw, hd, ys]: the broken slab's hole and the slab's top
	if absf(float(h[4]) - solid_to) > 0.05:
		return []                    # the broken slab is higher up: a whole slab covers this box
	var x0 := -w * 0.5 + 0.02
	var x1 := w * 0.5 - 0.02
	var z0 := -d * 0.5 + 0.02
	var z1 := d * 0.5 - 0.02
	var hx := float(h[0])
	var hz := float(h[1])
	var hx1 := hx + float(h[2])
	var hz1 := hz + float(h[3])
	var out: Array = []
	for r in [[x0, z0, x1, hz], [x0, hz1, x1, z1], [x0, hz, hx, hz1], [hx1, hz, x1, hz1]]:
		if r[2] - r[0] > 0.05 and r[3] - r[1] > 0.05:
			out.append([Vector3(r[0], solid_from, r[1]), Vector3(r[2], solid_to, r[3])])
	stats.split += 1
	return out


## v1.4: the stair out of the open hole: [[lo, hi], ...] (building-local), drawn AND collided by cities.gd. [] when not split.
static func pit_steps(ctx: Dictionary, solid_to: float) -> Array:
	if not on() or not ctx.has("hole68") or OS.get_environment("REACH_CITYCOLL_CONTROL") == "nostair":   # red: the open hole, no stair
		return []
	var h: Array = ctx["hole68"]
	if absf(float(h[4]) - solid_to) > 0.05:
		return []
	var hx := float(h[0])
	var hz := float(h[1])
	var hw := float(h[2])
	var hd := float(h[3])
	var bottom := float(ctx["hmin"]) - 1.2          # the walls' own foot: the stair stands on the ground, never floats
	var floor_y := float(ctx["hmin"])               # worst case pit floor (lowest ground under the building)
	var n := maxi(1, ceili((solid_to - floor_y) / RISE_MAX) - 1)
	var rise := (solid_to - floor_y) / float(n + 1)
	var along_x := hw >= hd                          # run the stair along the hole's long side
	var run_len := hw if along_x else hd
	var dep := minf(STEP_DEPTH, (run_len - 0.1) / float(n))
	var cross := minf(STEP_WIDTH, (hd if along_x else hw) - 0.1)
	var c0 := (hz + hd * 0.5) if along_x else (hx + hw * 0.5)
	var far := (hx + hw) if along_x else (hz + hd)
	var out: Array = []
	for k in n:                                      # k = 0 is the highest step, against the far edge
		var top := solid_to - rise * float(k + 1)
		var a := far - dep * float(k + 1)
		var b := far - dep * float(k)
		if along_x:
			out.append([Vector3(a, bottom, c0 - cross * 0.5), Vector3(b, top, c0 + cross * 0.5)])
		else:
			out.append([Vector3(c0 - cross * 0.5, bottom, a), Vector3(c0 + cross * 0.5, top, b)])
	stats.steps += 1
	return out
