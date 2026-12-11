extends RefCounted
## V68 REQINSIDE (Costa 10 Dec 2026 01:00Z: a terminal INSIDE the Vehicle Depot and the Air Pad, easy to reach, that spawns the vehicle). Fiction: a video game.
## THE one reader of data/v68/reqinside.json. Node free except dress() (adds a light and a door sign under a terminal's holder).
## Survival with s4gpads_v67 only (the S4g terminals and pads). One switch, OFF in the file; env REACH_REQINSIDE_V68=on|off wins:
##   reqinside_v68   consoles()  the two terminals at values.consoles (building-frame points turned into map points the way anvil_layout places the art)
##                   floor_y()   a terminal stands on the building floor under it (a ray on layer 1), not the terrain
##                   dress()     a light over each terminal and a sign over the building's door; the terminal label says where the vehicle comes out
## Buying is unchanged: req.request picks the nearest free pad of the class (the S4g pads beside each building) and seats the player.
## Red control (gauges only): REACH_REQINSIDE_CONTROL=outside (the S4g outside spots are kept: the gauge's INSIDE row must fail).
## OLDMODEL put-back: force_off(), reset().
const PATH := "res://data/v68/reqinside.json"
const Terrain := preload("res://sim/v66/desert/terrain.gd")
const LAYOUT := "res://data/v66/desert/anvil_layout.json"

static var _d: Dictionary = {}
static var _flags: Dictionary = {}
static var _ctl := "?"
static var _layout: Dictionary = {}
static var stats := {"consoles": 0, "floor_ray": 0, "floor_fallback": 0, "dressed": 0}


static func _data() -> Dictionary:
	if _d.is_empty():
		var t = JSON.parse_string(FileAccess.get_file_as_string(PATH)) if FileAccess.file_exists(PATH) else null
		_d = t if t is Dictionary else {"flags": {}, "values": {}}
	return _d


static func flag(name: String) -> bool:
	if not _flags.has(name):
		var env := OS.get_environment("REACH_" + name.to_upper()).strip_edges().to_lower()
		if env in ["on", "1", "true"]:
			_flags[name] = true
		elif env in ["off", "0", "false"]:
			_flags[name] = false
		else:
			_flags[name] = bool((_data().get("flags", {}) as Dictionary).get(name, false))
	return bool(_flags[name])


static func value(key: String, dflt = null):
	return (_data().get("values", {}) as Dictionary).get(key, dflt)


static func control() -> String:
	if _ctl == "?":
		_ctl = OS.get_environment("REACH_REQINSIDE_CONTROL").strip_edges().to_lower()
	return _ctl


static func force_off() -> void:
	_flags = {"reqinside_v68": false}


static func reset() -> void:
	_flags = {}
	_d = {}
	_ctl = "?"
	_layout = {}


static func on() -> bool:
	return flag("reqinside_v68") and bool(load("res://fps/v67/s4g/s4g.gd").pads_on())


## the art transform of a building, the same sum anvil_layout._ready makes (org + pos, terrain height - sink + plate lift, godot_rotation_y_deg); null = not found
static func building_xf(id: String):
	if _layout.is_empty():
		var t = JSON.parse_string(FileAccess.get_file_as_string(LAYOUT)) if FileAccess.file_exists(LAYOUT) else null
		_layout = t if t is Dictionary else {"buildings": []}
	var S = load("res://fps/v67/s4g/s4g.gd")
	var fb: Dictionary = Terrain.pois().get("firebase_anvil", {"x": 0.0, "z": 0.0})
	var org := Vector3(float(fb["x"]), 0.0, float(fb["z"]))
	for b in _layout.get("buildings", []):
		if String(b.get("id", "")) != id:
			continue
		var p: Dictionary = b["pos"]
		var gy := float(Terrain.height_at(org.x + float(p["x"]), org.z + float(p["z"])))
		gy -= float(S.sink_m(id))
		gy += float(S.plate_lift_m())
		return Transform3D(Basis(Vector3.UP, deg_to_rad(float(b.get("godot_rotation_y_deg", 0.0)))), org + Vector3(float(p["x"]), gy, float(p["z"])))
	return null


## S4g's console rows -> the inside rows (pos = map x, z; y_guess = the art floor in map metres; yaw in map degrees). The input when off.
static func consoles(o: Array) -> Array:
	if not on() or control() == "outside":   # RED CONTROL outside
		return o
	var out: Array = []
	for c in value("consoles", []):
		var xf = building_xf(String(c.building))
		if xf == null:
			push_warning("REQINSIDE: no building " + String(c.building))
			continue
		var l: Array = c.local
		var w: Vector3 = (xf as Transform3D) * Vector3(float(l[0]), float(l[1]), float(l[2]))
		var yaw := float(c.get("yaw_deg", 0.0)) + rad_to_deg((xf as Transform3D).basis.get_euler().y)
		var row := {"id": String(c.id), "pos": [w.x, w.z], "yaw_deg": yaw, "y_guess": w.y, "reqinside": true}
		if c.has("sign_local"):
			var s: Array = c.sign_local
			var sw: Vector3 = (xf as Transform3D) * Vector3(float(s[0]), float(s[1]), float(s[2]))
			row["sign_pos"] = [sw.x, sw.y, sw.z]
			row["sign"] = String(c.get("sign", "REQUISITION"))
		out.append(row)
	stats.consoles = out.size()
	return out


## The floor under an inside terminal: the first layer-1 hit below y_guess + floor_ray_up_m (the building floor once its collision is built), else y_guess.
## null = not an inside terminal (the caller keeps S4g's terrain floor).
static func floor_y(game: Node, c: Dictionary):
	if not on() or not bool(c.get("reqinside", false)):
		return null
	var p: Array = c.pos
	var yg := float(c.get("y_guess", 0.0))
	if game is Node3D and (game as Node3D).is_inside_tree():
		var space := (game as Node3D).get_world_3d().direct_space_state
		var q := PhysicsRayQueryParameters3D.create(Vector3(float(p[0]), yg + float(value("floor_ray_up_m", 1.5)), float(p[1])), Vector3(float(p[0]), yg - float(value("floor_ray_down_m", 3.0)), float(p[1])), 1)
		var hit := space.intersect_ray(q)
		if not hit.is_empty():
			stats.floor_ray = int(stats.floor_ray) + 1
			return float((hit.position as Vector3).y)
	stats.floor_fallback = int(stats.floor_fallback) + 1
	return yg


## The terminal label (null = keep req's own).
static func label_text(key_on: bool, key_label: String):
	if not on():
		return null
	return String(value("label_key", "%s")) % key_label if key_on else String(value("label", "REQUISITION"))


## A light over the terminal and the door sign (map point, billboard, seen from far). Nothing when off or not an inside row.
static func dress(holder: Node3D, c: Dictionary) -> void:
	if not on() or not bool(c.get("reqinside", false)) or holder == null:
		return
	var col := Color(String(value("light_color", "8fd3e0")))
	var lamp := OmniLight3D.new()
	lamp.name = "ReqInsideLight"
	lamp.light_color = col
	lamp.light_energy = float(value("light_energy", 2.5))
	lamp.omni_range = float(value("light_range_m", 6.0))
	lamp.shadow_enabled = false
	lamp.position = Vector3(0, float(value("light_height_m", 3.0)), 0.6)
	holder.add_child(lamp)
	if c.has("sign_pos"):
		var sp: Array = c.sign_pos
		var sign := Label3D.new()
		sign.name = "ReqInsideSign_" + String(c.id)
		sign.text = String(c.sign)
		sign.font_size = int(value("sign_font_size", 72))
		sign.pixel_size = float(value("sign_pixel_size", 0.02))
		sign.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		sign.modulate = col
		sign.outline_size = 12
		sign.no_depth_test = false
		# the sign point is a map point in the same frame as the terminal rows (req's parent frame), so it is put in the holder's own frame
		sign.position = Transform3D(Basis(Vector3.UP, holder.rotation.y), holder.position).affine_inverse() * Vector3(float(sp[0]), float(sp[1]), float(sp[2]))
		holder.add_child(sign)
	stats.dressed = int(stats.dressed) + 1
