## V68 ROCKFIT (switch rockfit_v68, data/v68/rockfit/). Costa 10 Dec (V68_2): "climbing over an invisible rock" on open sand.
## Cause: every desert rock (props.json, 27k of them) collided as ONE box, 85 % of its footprint wide and its full height tall
## (desert_game_node._rock_bodies). The drawn rocks are round or wedge shaped, so the box stood up to 1.2 m (cleat), 2.5 m (sail), 2 m (table),
## 3-6 m (outcrops) and 10 m (cliffs) above anything drawn, over 3-350 m2 per rock; a tank's climb springs ride up onto it ("floating").
## On: each rock kind collides as a HeightMapShape3D of its drawn top (tools/v68/rockfit/rockfit_hf.py, rays straight down over the GLB,
## node = lowest drawn top within a quarter cell (half a cell on the cliffs, whose flutes a height field would bridge), nodes with no rock above the bedded sand sunk under it). One shape per kind, shared by
## every rock body. Off (or REACH_ROCKFIT_CONTROL=box) = the old box. Env REACH_ROCKFIT_V68=on|off wins over the file. Fiction: a video game.
extends RefCounted

const PATH := "res://data/v68/rockfit/rockfit.json"
const DATA := "res://data/v68/rockfit/rockfit_hf.json"

static var _on := -1
static var _kinds: Dictionary = {}
static var _shapes: Dictionary = {}   # mesh name -> HeightMapShape3D
static var stats := {"fitted": 0, "box": 0}


static func on() -> bool:
	if _on < 0:
		var env := OS.get_environment("REACH_ROCKFIT_V68").strip_edges().to_lower()
		if OS.get_environment("REACH_ROCKFIT_CONTROL") == "box":
			_on = 0
		elif env in ["on", "1", "true"]:
			_on = 1
		elif env in ["off", "0", "false"]:
			_on = 0
		else:
			var f := FileAccess.open(PATH, FileAccess.READ)
			var d = JSON.parse_string(f.get_as_text()) if f != null else null
			_on = 1 if d is Dictionary and bool(((d as Dictionary).get("flags", {}) as Dictionary).get("rockfit_v68", false)) else 0
	return _on == 1


static func _load() -> void:
	if not _kinds.is_empty():
		return
	var f := FileAccess.open(DATA, FileAccess.READ)
	var d = JSON.parse_string(f.get_as_text()) if f != null else null
	if d is Dictionary:
		_kinds = (d as Dictionary).get("kinds", {})
	if _kinds.is_empty():
		push_error("ROCKFIT: no " + DATA + "; rocks keep their boxes")
		_kinds = {"_none": true}


## The collision shape node for one rock body (child of a StaticBody3D at the rock's x, y, z and yaw), or null = use the old box.
static func shape_node(mesh_name: String) -> CollisionShape3D:
	if not on():
		return null
	_load()
	var k: Dictionary = _kinds.get(mesh_name, {})
	if k.is_empty():
		stats.box += 1
		return null
	var r := float(k.res_m)
	if not _shapes.has(mesh_name):
		var hm := HeightMapShape3D.new()
		hm.map_width = int(k.w)
		hm.map_depth = int(k.d)
		var src: Array = k.h
		var data := PackedFloat32Array()
		data.resize(src.size())
		for i in src.size():
			data[i] = float(src[i]) / r     # the shape is scaled by r (uniform), heights too
		hm.map_data = data
		_shapes[mesh_name] = hm
	var cs := CollisionShape3D.new()
	cs.shape = _shapes[mesh_name]
	cs.scale = Vector3(r, r, r)
	cs.position = Vector3(float(k.cx), 0.0, float(k.cz))   # the shape is centred on its nodes; the nodes are centred on the rock's footprint
	stats.fitted += 1
	return cs
