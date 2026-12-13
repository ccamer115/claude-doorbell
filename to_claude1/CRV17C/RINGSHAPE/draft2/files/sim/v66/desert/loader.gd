## DESERTMAP (S-2026-11-26-DFBMAP): the one reader of data/v66/desert/ (architecture R7: data/ is read only by loaders).
## read(): the ground grid + the far scenery grid as raw uint16 bytes (sim/v66/desert/terrain.gd samples them).
## flag(name) / value(key): data/v66/desert/desert.json "flags" / "values"; env REACH_<NAME>=on|off wins. Default OFF.
##   desert_v66       the Desert Firebase map (TESTS row); off = nothing of this lane is built anywhere
##   deswalk_v66      soldiers on the desert ground are placed by the floor walk on the height map (no move_and_slide)
##   desnav_v66       the per-class walk grids (soldier, ghost, wraith, walker) and their sector graph drive every path on the desert
##   desertgame_v66   the game host (fps/systems/demo.gd) plays the desert instead of the Spirit's hangar (fps/v66/desert/demo_desert.gd)
## Fiction: a video game.
extends RefCounted

const DIR := "res://data/v66/desert/"
const SWITCHES := "res://data/v66/desert/desert.json"
const Rim := preload("res://sim/v67/desertrim/rim.gd")   # V67S4b DESERTRIM: desertrim_v67 on = the Rim v4 bake from data/v67/desertrim/

static var _sw: Dictionary = {}
static var _sw_loaded := false
static var _cache: Dictionary = {}


static func read() -> Dictionary:
	var f := FileAccess.open(Rim.path(DIR, "desert_map.json"), FileAccess.READ)
	if f == null:
		push_error("DESERTMAP: no desert_map.json")
		return {}
	var meta = JSON.parse_string(f.get_as_text())
	if not (meta is Dictionary):
		return {}
	var g: Dictionary = meta["ground"]
	var fg: Dictionary = meta["far"]
	var n := int(g["n"])
	var fn := int(fg["n"])
	var codes := raw(String(g["file"]), n * n * 2)
	if codes.size() != n * n * 2:
		push_error("DESERTMAP: height file size %d, want %d" % [codes.size(), n * n * 2])
		return {}
	return {"meta": meta, "n": n, "step": float(g["step_m"]), "half": float(g["half_m"]), "codes": codes,
		"far_n": fn, "far_step": float(fg["step_m"]), "far_half": float(fg["half_m"]), "far_codes": raw(String(fg["file"]), fn * fn * 2)}


static func raw(file: String, want: int = -1) -> PackedByteArray:
	var f := FileAccess.open(Rim.path(DIR, file), FileAccess.READ)
	if f == null:
		push_error("DESERTMAP: cannot open " + Rim.path(DIR, file))
		return PackedByteArray()
	return f.get_buffer(f.get_length() if want < 0 else want)


## a JSON document of data/v66/desert/ (props.json, cover_plan.json): {} when missing
static func json(file: String) -> Dictionary:
	var f := FileAccess.open(Rim.path(DIR, file), FileAccess.READ)
	if f == null:
		return {}
	var d = JSON.parse_string(f.get_as_text())
	if file == "props.json" and d is Dictionary and d.has("props"):   # V70 RINGTOR (ringtor_v70, CRV17C T1 F5): the ring's landmark tors join the rocks (off: nothing added)
		(d["props"] as Array).append_array(load("res://fps/v70/ringtor/ringtor.gd").pieces())
		(d["props"] as Array).append_array(load("res://fps/v70/ringshape/ringshape.gd").pieces())   # V70 RINGSHAPE (ringshape_v70, CRV17C RINGSHAPE): the 2 km ring's masses and necks (off: nothing added)
	return d if d is Dictionary else {}


static func image(file: String) -> Image:
	var p := Rim.path(DIR, file)
	if ResourceLoader.exists(p):   # DESERTMAP friend build: the imported (lossless) texture is what an exported game has; a raw png is not in the pack
		var tex = load(p)
		if tex is Texture2D:
			var im: Image = (tex as Texture2D).get_image()
			if im != null:
				if im.has_mipmaps():
					im.clear_mipmaps()
				return im
	return Image.load_from_file(p)


static func _switches() -> Dictionary:
	if not _sw_loaded:
		_sw_loaded = true
		var f := FileAccess.open(SWITCHES, FileAccess.READ)
		if f != null:
			var d = JSON.parse_string(f.get_as_text())
			if d is Dictionary:
				_sw = d
	return _sw


static func flag(name: String) -> bool:
	if _cache.has(name):
		return bool(_cache[name])
	var v: bool
	var env := OS.get_environment("REACH_" + name.to_upper()).to_lower()
	if env == "on":
		v = true
	elif env == "off":
		v = false
	else:
		v = bool((_switches().get("flags", {}) as Dictionary).get(name, false))
	_cache[name] = v
	return v


## #95 (pelsite_wreck95_v66, folded 5 Dec, OFF in data): the OLDMODEL put-back (the old COLLISION boxes whatever file/env say)
static func force_wreck95() -> void:
	_cache["pelsite_wreck95_v66"] = false


static func force_open95() -> void:
	_cache["pelsite_open95_v66"] = false


## #95 REAR (pelsite_rear95_v68, Claude2 6 Dec, OFF in data): the OLDMODEL put-back (the walk shell whole, the hull's collision as wreck95 says)
static func force_rear95() -> void:
	_cache["pelsite_rear95_v68"] = false


static func reset() -> void:
	_cache.clear()
	_sw_loaded = false


static func value(key: String, default = null):
	return (_switches().get("values", {}) as Dictionary).get(key, default)
