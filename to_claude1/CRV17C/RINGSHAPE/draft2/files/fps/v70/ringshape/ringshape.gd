## V70 RINGSHAPE (ringshape_v70, CRV17C RINGSHAPE, refill 16 step 2): the masses and necks of the 2 km ring around Firebase Anvil (Costa 19:16Z
## 13 Dec: "I just want it in a radius, maybe 2 kilometers around the base"). Every piece is an existing Astra DFB-01 R1 rock mesh with its OWN
## size, tilt and turn ("rv": h = across scale, y = height scale, tilt_deg about a level axis at axis_deg), so no two pieces are a copy-paste.
## The pieces join the props list (hooked in sim/v66/desert/loader.gd json("props.json"), like ringtor), so the picture, the near rock bodies,
## rockfit and anything else reading props.json see them as rocks. The drawn transform and the collision come from the same "rv" through
## fps/v70/rockvary/rockvary.gd (M7), so collision follows the drawn rock (no invisible walls).
## Each piece sits on the live ground: y = lowest ground under its footprint + dy (stacked tiers) - 15 % of its height (bedding as props.json)
## - the tilt sink. "dim" in the data is the drawn size (after rv), so walk grids, nav and the P2 gauges see the real footprint.
## Data: data/v70/ringshape.json (flag, DEFAULT OFF: terrain switch), data/v70/ringshape/pieces.json; env REACH_RINGSHAPE_V70=on|off wins.
## Fiction: a video game.
extends RefCounted

const FLAG := "res://data/v70/ringshape.json"
const PIECES := "res://data/v70/ringshape/pieces.json"
static var _flag := -1


static func on() -> bool:
	var env := OS.get_environment("REACH_RINGSHAPE_V70").to_lower()
	if env in ["on", "1", "true"]:
		return true
	if env in ["off", "0", "false"]:
		return false
	if _flag < 0:
		_flag = 0
		var d = JSON.parse_string(FileAccess.get_file_as_string(FLAG)) if FileAccess.file_exists(FLAG) else null
		if d is Dictionary and bool((d.get("flags", {}) as Dictionary).get("ringshape_v70", false)):
			_flag = 1
	return _flag == 1


static func reset() -> void:
	_flag = -1


## the ring pieces as props.json rows, placed on the live ground. [] when off or missing.
static func pieces() -> Array:
	if not on() or not FileAccess.file_exists(PIECES):
		return []
	var d = JSON.parse_string(FileAccess.get_file_as_string(PIECES))
	if not (d is Dictionary):
		return []
	var T = load("res://sim/v66/desert/terrain.gd")
	var have_ground: bool = T.load_map()
	var out: Array = []
	for p in d.get("pieces", []):
		var r: Dictionary = {}
		for k in ["mesh", "x", "z", "yaw", "dim", "nav", "kind", "rv"]:
			r[k] = p[k]
		var base := INF
		for s in _footprint(r):
			base = minf(base, float(T.height_at(s.x, s.y)) if have_ground else 0.0)
		var dim: Array = r["dim"]
		var rv: Dictionary = r["rv"]
		var sink := 0.5 * minf(float(dim[0]), float(dim[2])) * sin(deg_to_rad(float(rv.get("tilt_deg", 0.0))))
		r["y"] = snappedf(base + float(p.get("dy", 0.0)) - 0.15 * float(dim[1]) - sink, 0.001)
		out.append(r)
	return out


## the piece's centre and its 4 footprint corners (dim x by z, turned by yaw), as Vector2(x, z)
static func _footprint(p: Dictionary) -> Array:
	var dim: Array = p["dim"]
	var hx := float(dim[0]) * 0.5
	var hz := float(dim[2]) * 0.5
	var c := Vector2(float(p["x"]), float(p["z"]))
	var yaw := float(p["yaw"])
	var out: Array = [c]
	for k in [Vector2(hx, hz), Vector2(-hx, hz), Vector2(hx, -hz), Vector2(-hx, -hz)]:
		out.append(c + Vector2(k.x * cos(yaw) + k.y * sin(yaw), -k.x * sin(yaw) + k.y * cos(yaw)))
	return out
