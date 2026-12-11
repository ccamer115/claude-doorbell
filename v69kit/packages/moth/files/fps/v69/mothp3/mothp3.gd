## V69 MOTHP3 (10 Dec 2026; Costa 14:53Z "Approved please continue"): the approved round 4 Moth as the game model of the flyable id banshee (shown as Moth).
## Everything here is fiction (a video game). Switch mothp3_v69 (data/v69/mothp3.json flags, REACH_MOTHP3_V69=off|on wins). OFF = nothing read beyond
## the switch: the old model, hitbox, sockets and numbers exactly. ON = the "overlay" rows are laid over data/v59/banshee.json as its loader reads it
## (model wrapper, collision file, size, seat, boarding and exit points, chase camera, engine sockets), and the main guns fire from the model's own
## MUZZLE_TIP_* barrels. Draw and fit only: no flight number, input or damage rule is read or changed (flight rule).
## Hooks (4, each marked # V69 MOTHP3): fps/v59/banshee/loader.gd _read(), fps/v61/look2/loader.gd sit_drop_for(), fps/v65/vfx2/glue.gd craft_sockets(),
## fps/v67/flightdmg/flightdmg.gd mass_props() (the hull's mass spread stays the old model's, so the new hitbox changes no flight number).
## Red controls (gauges only): REACH_MOTHP3_CONTROL=oldbox keeps the old hitbox under the new model; =newmass lets the flight physics weigh the new
## hitbox (the craft tumbles: the mo01 red).
extends RefCounted

const PATH := "res://data/v69/mothp3.json"
static var _doc: Dictionary = {}
static var _loaded := false
static var _flag := -1
static var control := ""
static var laid := 0   ## overlays laid (gauges read it)


static func _read() -> Dictionary:
	if not _loaded:
		_loaded = true
		var f := FileAccess.open(PATH, FileAccess.READ)
		if f != null:
			var d = JSON.parse_string(f.get_as_text())
			if d is Dictionary:
				_doc = d
	return _doc


static func on() -> bool:
	if _flag < 0:
		var env := OS.get_environment("REACH_MOTHP3_V69").to_lower()
		var v := false
		if env == "on":
			v = true
		elif env != "off":
			v = bool((_read().get("flags", {}) as Dictionary).get("mothp3_v69", false))
		control = OS.get_environment("REACH_MOTHP3_CONTROL").to_lower() if v else ""
		_flag = 1 if v else 0
	return _flag == 1


static func reset() -> void:
	_flag = -1
	_loaded = false
	_doc = {}
	control = ""


static func value(key: String, d = null):
	return _read().get(key, d)


static func _rows(table: String) -> Dictionary:
	return ((_read().get("overlay", {}) as Dictionary).get(table, {}) as Dictionary)


## The model files are in the tree (nothing half-bound when they are not).
static func ready_for(id: String) -> bool:
	var m: Dictionary = _rows("models").get(id, {})
	return not m.is_empty() and ResourceLoader.exists(String(m.get("wrapper", ""))) and FileAccess.file_exists(String(m.get("collision", "")))


## banshee loader _read(): the overlay rows laid over the document it just read (the same dictionary back when off).
static func overlay(doc: Dictionary) -> Dictionary:
	if not on():
		return doc
	for table in ["models", "craft"]:
		var src := _rows(table)
		var dst: Dictionary = doc.get(table, {})
		for id in src:
			if not dst.has(id) or not ready_for(String(id)):
				continue
			var row: Dictionary = dst[id]
			for k in (src[id] as Dictionary):
				if control == "oldbox" and String(k) == "collision":
					continue
				if control == "oldeng" and String(k) == "engine_sockets":
					continue
				row[k] = src[id][k]
			laid += 1
	return doc


## look2 sit_drop_for(): the collision file of the bound model (the default otherwise).
static func collision_path(id: String, d: String) -> String:
	if not on() or control == "oldbox" or not ready_for(id):
		return d
	return String((_rows("models")[id] as Dictionary).get("collision", d))


## vfx2 glue craft_sockets(): the main guns' world sockets from the model's own barrels (alternating pairs), the chin cannon for the stand-in. [] = not ours.
static func gun_sockets(craft: Node3D, row_id: String, standin: String) -> Array:
	if row_id != "banshee" or not on() or craft == null:
		return []
	var model := craft.get("model") as Node3D
	if model == null:
		return []
	var g: Dictionary = value("guns", {})
	var names: Array = []
	if standin != "":
		names = [String(g.get("chin", "MUZZLE_CHIN"))]
	else:
		var pairs: Array = g.get("main_pairs", [])
		if pairs.is_empty():
			return []
		names = pairs[int(Time.get_ticks_msec() / maxi(1, int(g.get("alternate_ms", 120)))) % pairs.size()]
	var out: Array = []
	for nm in names:
		var n := model.find_child(String(nm), true, false) as Node3D
		if n == null:
			return []
		out.append(n.global_position)
	return out


## flightdmg mass_props(): the hull's mass pieces [centre, volume, size] (the old model's, data mass.boxes), so a new hitbox moves no mass. [] = not ours.
static func mass_boxes(actor: String) -> Array:
	if not on() or control == "newmass" or not _rows("models").has(actor) or not ready_for(actor):
		return []
	var out: Array = []
	for b in ((value("mass", {}) as Dictionary).get("boxes", []) as Array):
		out.append([Vector3(float(b.centre[0]), float(b.centre[1]), float(b.centre[2])), float(b.volume_m3), Vector3(float(b.size[0]), float(b.size[1]), float(b.size[2]))])
	return out
