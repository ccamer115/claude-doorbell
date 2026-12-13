## V70 ROCKVARY (switch rockvary_v70, CRV17C M7, MONDAY). Costa 13 Dec: the desert rocks "are identical and repeat in patterns".
## L5 audit (CRV17C/L5): 97.6 % of the 27,527 Rim rocks are 3 boulder meshes, always scale 1.0 and upright (yaw only); 40 % have a same-mesh
## twin within 10 m; no tiling. MAPSTUDY-2 (Boulder Beach, measured): 19 rock models in 2 sizes, unique yaw each, clumps of ~3 around a bigger one.
## On: every boulder (longest side < big_m) gets a per-rock size, a shape family (normal / slab = wider+lower / tall = narrower+higher), a tilt
## up to tilt_max_deg about a random level axis, and a sink so the lifted edge stays in the sand. In hero_share of the 16 m clumps one boulder is
## the hero (largest allowed size) and its mates are kept smaller (size hierarchy). All values are a hash of the rock's x/z: same on every machine
## and every boot, nothing stored. Never moves x/z and never grows a rock by more than grow_cap_m per side, so the baked walk grids (footprint
## + half-cell pad, bake_nav.py) still hold; the MultiMesh cells and draw calls are unchanged (same meshes, same cell keys).
## Collision follows the drawn rock: the body gets the same yaw+tilt, the rockfit height field is scaled the same (one shape per mesh and
## height/width ratio), the old box is scaled the same. Outcrops and cliffs: untouched. Off = the base code path, byte for byte.
## Env REACH_ROCKVARY_V70=on|off wins over data/v70/rockvary.json. Fiction: a video game.
extends RefCounted

const PATH := "res://data/v70/rockvary.json"
static var override := -1   ## gauges: 1 on, 0 off, -1 = env, then data
static var _v := -1
static var _vals: Dictionary = {}
static var _hf: Dictionary = {}   ## rockfit shapes per mesh + height ratio


static func on() -> bool:
	if override >= 0:
		return override == 1
	if _v < 0:
		var env := OS.get_environment("REACH_ROCKVARY_V70").strip_edges().to_lower()
		if env in ["on", "1", "true"]:
			_v = 1
		elif env in ["off", "0", "false"]:
			_v = 0
		else:
			var d = _data()
			_v = 1 if d is Dictionary and bool(d.get("flags", {}).get("rockvary_v70", false)) else 0
	return _v == 1


static func _data():
	return JSON.parse_string(FileAccess.get_file_as_string(PATH)) if FileAccess.file_exists(PATH) else null


static func val(k: String, dflt: float) -> float:
	if _vals.is_empty():
		var d = _data()
		_vals = d.get("values", {}) if d is Dictionary else {}
		if _vals.is_empty():
			_vals = {"_none": true}
	return float(_vals.get(k, dflt))


## 0..1 from the rock's x/z and a salt (integer mix; no engine hash, so the same on every build)
static func _u(x: float, z: float, salt: int) -> float:
	var h: int = (int(round(x * 8.0)) * 73856093) ^ (int(round(z * 8.0)) * 19349663) ^ (salt * 83492791)
	h = (h ^ (h >> 13)) * 1274126177
	h = h ^ (h >> 16)
	return float(h & 0xFFFFFF) / 16777216.0


## The look of one rock: {"h": horizontal scale, "y": height scale, "axis": tilt axis (level), "tilt": rad, "sink": m}. {} = leave it as base.
static func pick(r: Dictionary) -> Dictionary:
	if r.has("rv"):   # V70 RINGSHAPE (ringshape_v70): a piece that carries its own look ("rv") uses it, big or small, rockvary on or off
		return explicit(r)
	var dm: Array = r.get("dim", [1.0, 1.0, 1.0])
	var w := minf(float(dm[0]), float(dm[2]))
	if maxf(float(dm[0]), maxf(float(dm[1]), float(dm[2]))) >= val("big_m", 8.0):
		return {}
	var x := float(r["x"])
	var z := float(r["z"])
	var lo := val("scale_min", 0.72)
	var cap := minf(val("scale_max", 1.2), 1.0 + 2.0 * val("grow_cap_m", 0.5) / maxf(float(dm[0]), float(dm[2])))
	var s := lo + (cap - lo) * _u(x, z, 1)
	# hero clumps: one boulder per chosen 16 m cell is the biggest, its mates smaller
	var cm := val("hero_cell_m", 16.0)
	var cx := floori(x / cm)
	var cz := floori(z / cm)
	if _u(float(cx) * 7.0, float(cz) * 7.0, 9) < val("hero_share", 0.18):
		var hero_pick := _u(float(cx) * 7.0, float(cz) * 7.0, 11)
		var me := _u(x, z, 12)
		if absf(me - hero_pick) < 0.12:
			s = cap
		else:
			s = minf(s, val("hero_mates_max", 0.92))
	var sh := s
	var sy := s
	var f := _u(x, z, 2)
	if f < val("share_slab", 0.25):
		sh = minf(s * val("slab_h", 1.12), cap)
		sy = s * val("slab_y", 0.68)
	elif f < val("share_slab", 0.25) + val("share_tall", 0.2):
		sh = s * val("tall_h", 0.84)
		sy = minf(s * val("tall_y", 1.25), val("height_max", 1.3))
	# tilt leans the top sideways (height x sin): keep growth + lean inside grow_cap_m per side, so the walk grids still hold
	var half := 0.5 * maxf(float(dm[0]), float(dm[2]))
	var room := val("grow_cap_m", 0.5) - maxf(0.0, sh - 1.0) * half
	var tmax := deg_to_rad(val("tilt_max_deg", 8.0))
	if room <= 0.0:
		tmax = 0.0
	else:
		tmax = minf(tmax, asin(clampf(room / maxf(0.01, sy * float(dm[1])), 0.0, 1.0)))
	var tilt := tmax * _u(x, z, 3)
	var ang := TAU * _u(x, z, 4)
	var axis := Vector3(cos(ang), 0.0, sin(ang))
	var sink := 0.5 * w * sh * sin(tilt)
	return {"h": sh, "y": sy, "axis": axis, "tilt": tilt, "sink": sink}


## V70 RINGSHAPE: the look a piece carries in its row. "dim" is already the drawn size, so the sink uses it as is.
static func explicit(r: Dictionary) -> Dictionary:
	var rv: Dictionary = r["rv"]
	var dm: Array = r["dim"]
	var a := deg_to_rad(float(rv.get("axis_deg", 0.0)))
	var tilt := deg_to_rad(float(rv.get("tilt_deg", 0.0)))
	return {"h": float(rv.get("h", 1.0)), "y": float(rv.get("y", 1.0)), "axis": Vector3(cos(a), 0.0, sin(a)), "tilt": tilt,
		"sink": 0.5 * minf(float(dm[0]), float(dm[2])) * sin(tilt), "dim_scaled": true}


## The rock's own transform (before the mesh's src transform), at world position minus org. Off / big rocks: the base expression.
static func xform(r: Dictionary, org: Vector3) -> Transform3D:
	var pos := Vector3(float(r["x"]), float(r["y"]), float(r["z"])) - org
	var base := Basis(Vector3.UP, float(r["yaw"]))
	if not on() and not r.has("rv"):   # V70 RINGSHAPE: rv pieces keep their look with rockvary off
		return Transform3D(base, pos)
	var k := pick(r)
	if k.is_empty():
		return Transform3D(base, pos)
	var b := Basis(k.axis, k.tilt) * base * Basis.from_scale(Vector3(k.h, k.y, k.h))
	return Transform3D(b, pos - Vector3(0.0, k.sink, 0.0))


## The collision body's transform (no scale on a body: yaw + tilt + sink); the shape gets the scale (shape_scale).
static func body_xform(r: Dictionary) -> Transform3D:
	var pos := Vector3(float(r["x"]), float(r["y"]), float(r["z"]))
	var base := Basis(Vector3.UP, float(r["yaw"]))
	var k := pick(r) if (on() or r.has("rv")) else {}   # V70 RINGSHAPE: rv pieces too
	if k.is_empty():
		return Transform3D(base, pos)
	return Transform3D(Basis(k.axis, k.tilt) * base, pos - Vector3(0.0, k.sink, 0.0))


## Scale one rock body's collision shape node like the drawn rock. rockfit height field: uniform node scale x h, heights x (y / h) in a
## shared shape per (mesh, ratio); box: size and lift scaled. Returns the node (same object).
static func fit_shape(r: Dictionary, cs: CollisionShape3D) -> CollisionShape3D:
	var k := pick(r) if (on() or r.has("rv")) else {}   # V70 RINGSHAPE: rv pieces too
	if k.is_empty() or cs == null:
		return cs
	var sh := float(k.h)
	var ratio := snappedf(float(k.y) / sh, 0.02)
	if cs.shape is HeightMapShape3D:
		var key := "%s|%.2f" % [String(r["mesh"]), ratio]
		if not _hf.has(key):
			var src := cs.shape as HeightMapShape3D
			var hm := HeightMapShape3D.new()
			hm.map_width = src.map_width
			hm.map_depth = src.map_depth
			var d := src.map_data.duplicate()
			for i in d.size():
				d[i] = d[i] * ratio
			hm.map_data = d
			_hf[key] = hm
		cs.shape = _hf[key]
		cs.scale = cs.scale * sh
		cs.position = Vector3(cs.position.x * sh, cs.position.y * sh * ratio, cs.position.z * sh)
	elif cs.shape is BoxShape3D:
		var bx := (cs.shape as BoxShape3D).duplicate() as BoxShape3D
		if k.get("dim_scaled", false):   # V70 RINGSHAPE: the box was built from the drawn "dim", already the right size
			return cs
		bx.size = Vector3(bx.size.x * sh, bx.size.y * float(k.y), bx.size.z * sh)
		cs.shape = bx
		cs.position = Vector3(cs.position.x * sh, cs.position.y * float(k.y), cs.position.z * sh)
	return cs
