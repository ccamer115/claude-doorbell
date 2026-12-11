## V65 lane VEH0 (S-2026-11-25-V65): THE one reader of the vehicle packages data/v65/vehicles/<id>.json and of data/v65/veh0/switches.json
## (contract: docs/notes/v65/VEH0/CONTRACT.md). Everything here is fiction (a video game).
## A package feeds the EXISTING vehicle code: it becomes a fps/v58/vehicle_v58.gd row (to_row), so there is no second vehicle code path (Rule 10).
##   veh0_v65            master: live packages replace / join the V58 vehicle rows (fps/v58/vehicle_v58.gd rows()); OFF = V64 exactly
##   pkg_<id>_v65        one live package (env REACH_PKG_<ID>_V65=off removes it); default ON for a package whose status is "live"
## Views (Rule 10): first person (the vehicles exist in the body view; the commander view sees them only through the existing vehicle markers).
extends RefCounted

const SWITCHES := "res://data/v65/veh0/switches.json"
const DIR := "res://data/v65/vehicles/"
const SCHEMA := "veh_pkg_v65/1"
const V58_TYPE := {"tracked": "hover", "hover": "hover", "wheeled": "wheeled", "leg_walker": "leg_walker", "walker": "leg_walker"}

static var _sw: Dictionary = {}
static var _sw_loaded := false
static var _pkgs: Dictionary = {}
static var _pkgs_loaded := false
static var _cache: Dictionary = {}
## Gauge control only (VEHPKG --control=broken_path): this package id's model path is broken on read.
static var control_break_id := ""


static func _read_json(path: String) -> Dictionary:
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		return {}
	var d = JSON.parse_string(f.get_as_text())
	return d if d is Dictionary else {}


static func _switches() -> Dictionary:
	if not _sw_loaded:
		_sw_loaded = true
		_sw = _read_json(SWITCHES)
	return _sw


static func flag(name: String, dflt := false) -> bool:
	if _cache.has(name):
		return bool(_cache[name])
	var v: bool
	var env := OS.get_environment("REACH_" + name.to_upper()).to_lower()
	if env == "off":
		v = false
	elif env == "on":
		v = true
	else:
		v = bool((_switches().get("flags", {}) as Dictionary).get(name, dflt))
	_cache[name] = v
	return v


static func on() -> bool:
	return flag("veh0_v65")


## Every package file, by id (status not filtered). Sorted ids keep the order deterministic.
static func packages() -> Dictionary:
	if _pkgs_loaded:
		return _pkgs
	_pkgs_loaded = true
	_pkgs = {}
	var names: Array = []
	var da := DirAccess.open(DIR)
	if da != null:
		for fn in da.get_files():
			if String(fn).ends_with(".json"):
				names.append(String(fn))
	names.sort()
	for fn in names:
		var p: Dictionary = _read_json(DIR + fn)
		if p.is_empty() or String(p.get("schema", "")) != SCHEMA:
			continue
		if String(p.get("id", "")) == control_break_id and control_break_id != "":
			p = p.duplicate(true)
			p["model"]["path"] = String(p.model.path) + ".broken"
		_pkgs[String(p.id)] = load("res://fps/v68/badger/badger_r10.gd").package(p)   # BADGER R10 (badger_r10_v68, OFF): the cobra slot reads the SP42 Badger R10 (off: the file as is)
		_pkgs[String(p.id)] = load("res://fps/v68/vmerge/vmerge.gd").package(_pkgs[String(p.id)])   # VMERGE (rhino_merge_v68 / scorpion_merge_v68, OFF): the merged model, same look, fewer draws
	return _pkgs


static func package(id: String) -> Dictionary:
	return packages().get(id, {})


static func ids() -> Array:
	var out: Array = packages().keys()
	out.sort()
	return out


## A package the game uses now: the master on, status live, its own switch not off.
static func live(id: String) -> bool:
	var p := package(id)
	return on() and not p.is_empty() and String(p.get("status", "")) == "live" and flag("pkg_" + id + "_v65", true) 		and (String(p.get("lane", "")) != "VEHU" or load("res://fps/v65/vehu/vehu.gd").on())   # V65 VEHU: the twelve UNSC packages have their own master


static func live_ids() -> Array:
	var out: Array = []
	for id in ids():
		if live(id):
			out.append(id)
	return out


## The id a vehicle's existing data tables are read by (hit points, rounds, coax, shell, camera, climb...): the package's tables_from, else its own id.
## Called with a vehicle_v58 (its row carries tables_from_v65 only when it came from a package), so OFF it is always actor_id.
static func tid(v) -> String:
	var r = v.get("row")
	if r is Dictionary and (r as Dictionary).has("tables_from_v65"):
		return String(r.tables_from_v65)
	return String(v.get("actor_id"))


## The package as a fps/v58/vehicle_v58.gd row. `base` is the V64 row it replaces ({} for a new vehicle): its switch, spawn and yaw stay.
static func to_row(p: Dictionary, base: Dictionary = {}) -> Dictionary:
	var dv: Dictionary = p.get("drive", {})
	var size: Array = (p.get("model", {}) as Dictionary).get("size_m", [2.0, 2.0, 4.0])
	var r: Dictionary = {
		"id": String(base.get("id", p.id)), "display": String(p.get("display", p.id)),   # a replacing package keeps the replaced row's id (stand row, gauges, tables find it)
		"flag": String(base.get("flag", "veh0_v65")),
		"type": String(V58_TYPE.get(String(dv.get("class", "hover")), "hover")),
		"drivable": true,
		"glb": String(p.model.path),
		"collision": String((p.get("collider", {}) as Dictionary).get("path", "")),
		"mass": float(dv.get("mass", 1000.0)), "com_y": float(dv.get("com_y", 0.5)),
		"width": float(size[0]), "height": float(size[1]), "length": float(size[2]),
		"maximum": float(dv.get("maximum", 10.0)), "reverse": float(dv.get("reverse", 4.0)), "acceleration": float(dv.get("acceleration", 5.0)),
		"steering": float(dv.get("steering", 0.4)), "cameraLength": float(dv.get("cameraLength", 10.0)), "cameraHeight": float(dv.get("cameraHeight", 3.0)),
		"pkg_v65": String(p.id),
		"tables_from_v65": String(p.get("tables_from", p.id)),
		"effect_ids_v65": [],
	}
	if String((p.get("collider", {}) as Dictionary).get("source", "")) == "fill_derived" or r.collision == "":
		r["collider_boxes_v65"] = (p.collider as Dictionary).get("boxes", [])
		r["collision"] = r.glb   # readers of row.collision (the requisition warm-up loader) get a file that exists; _build_colliders takes the boxes first
	if dv.has("rearDriftGrip"):
		r["rearDriftGrip"] = float(dv.rearDriftGrip)
	var seats: Array = []
	for s in p.get("seats", []):
		if load("res://fps/v66/bfflight/seats.gd").build_seat(String(p.id), s):   # V66 BFFLIGHT (bfseats_v66, #38): + the seats bfflight.json builds ("via": "pending" ones, the Shadow's gunner); before: "via" == "row" only
			var srow: Dictionary = {"id": String(s.id), "node": String(s.node), "side": float(s.get("side", 0)), "role": String(s.role)}
			if String(s.role) == "passenger":   # V65 VEHC: a passenger seat's role is unique ("troop_<id>", the Warthog benches' rule): the squad and the crew seat tables are keyed by role, and duplicates ("passenger" twice) let a Marine take the driver's seat of a vehicle the player drives
				srow["role"] = "troop_" + String(s.id)
			if s.has("board"):   # V65 VEHC: the body-frame [x, z] of this seat's boarding point, where the flank doors would be contested
				srow["board_v65"] = s.board
			if s.has("board_node"):   # ELEPHANTFIX (insideboard_v66): the seat is boarded from INSIDE, at this model node (the cab floor beside the driver's seat), not from a flank door
				srow["board_node_v66"] = String(s.board_node)
			if s.has("npc_board_node"):   # ELEPHANTFIX (insideboard_v66): where a Marine is seated from (he walks to it on the sand, e.g. the ramp's foot)
				srow["npc_board_node_v66"] = String(s.npc_board_node)
			seats.append(srow)
	seats.sort_custom(func(a, b): return int(a.role != "driver") < int(b.role != "driver"))   # the driver first: vehicle_v58 boards seats[0]
	r["seats"] = seats
	var sp: Dictionary = p.get("spawn", {})
	if base.has("spawn"):
		r["spawn"] = base.spawn
		r["yaw"] = float(base.get("yaw", 0.0))
	elif sp.get("at") is Array:
		r["spawn"] = sp.at
		r["yaw"] = float(sp.get("yaw", 0.0))
	else:
		r["spawn"] = [0.0, 0.0]
		r["yaw"] = 0.0
	var hv: Dictionary = dv.get("hover", {})
	if r.type == "hover":
		r["hover_nodes"] = hv.get("nodes", [])
		for k in ["ride", "kp", "kd", "lateral", "yaw_rate", "level"]:
			if hv.has(k):
				r[k] = float(hv[k])
		r["hover_side"] = float(hv.get("side", 0.0))
	var wh: Dictionary = dv.get("wheels", {})
	if r.type == "wheeled":
		r["wheels"] = wh.get("nodes", [])
		r["steer_wheels"] = wh.get("steer", [])
		r["wheel_radius"] = float(wh.get("radius", 0.4))
		for k in ["rest", "travel", "stiffness", "damp_c", "damp_r", "max_force", "friction"]:
			r[k] = float(wh.get(k, 0.0))
		if wh.has("radii"):
			r["wheel_radii"] = wh.radii
		if wh.has("skip_colliders"):
			r["skip_colliders"] = wh.skip_colliders
	for w in p.get("weapons", []):
		(r.effect_ids_v65 as Array).append(String(w.get("effect_id", "v64")))
	var main: Dictionary = {}
	for w in p.get("weapons", []):
		if String(w.get("id", "")) == "main" and String(w.get("seat", "driver")) == "driver":
			main = w
			break
	if not main.is_empty():
		var g: Dictionary = {}
		for k in ["kind", "turret", "barrel", "muzzles", "rate", "range", "cone", "yaw_rate", "pitch_rate", "pitch_min", "pitch_max", "color", "sound", "effect_id"]:
			if main.has(k):
				g[k] = main[k]
		r["guns"] = g
	if p.has("damage") and (p.damage as Dictionary).has("row"):
		r["vehdmg_v65"] = p.damage.row
	if String(p.get("lane", "")) == "VEHU":   # V65 VEHU: keys of the UNSC twelve (own shell / coax numbers, derived spring points, gun damage)
		load("res://fps/v65/vehu/vehu.gd").extras(p, r)
	return r


## fps/v58/vehicle_v58.gd rows() hook: each live package replaces the V64 row it names (same id, its switch, spawn and yaw), or joins as a new row when it
## has a spawn point. A leg_walker package joins only when the WALKER lane's code says it can drive it (fps/v65/walker/, walker_v65). OFF: rows unchanged.
static func apply_rows(rows: Array) -> Array:
	if not on():
		return rows
	var out: Array = []
	var used: Dictionary = {}
	for r in rows:
		var rid := String((r as Dictionary).get("id", ""))
		var took := false
		for id in live_ids():
			var p := package(id)
			if String(p.get("replaces", "")) == rid and rid != "" and not used.has(id):
				out.append(to_row(p, r))
				used[id] = true
				took = true
				break
		if not took:
			out.append(r)
	for id in live_ids():
		if used.has(id):
			continue
		var p := package(id)
		if not ((p.get("spawn", {}) as Dictionary).get("at") is Array):
			continue
		if String(V58_TYPE.get(String((p.get("drive", {}) as Dictionary).get("class", "")), "")) == "leg_walker" and not walker_ready():
			continue
		out.append(to_row(p, {}))
	return out


## The WALKER lane's door: true once fps/v65/walker/walker.gd exists and says it drives leg_walker rows (walker_v65 on). Until then walkers never spawn.
## walker.gd's contract: static ready_for_rows() -> bool, static setup(v) (called in vehicle_v58.setup for a leg_walker row), static tick(v, dt, cmd)
## (called in vehicle_v58.tick instead of the hover/wheel drive; the guns, seats, E door, damage and wreck stay vehicle_v58's).
static func walker_ready() -> bool:
	var path := "res://fps/v65/walker/walker.gd"
	if not ResourceLoader.exists(path):
		return false
	var s = load(path)
	return s != null and s.has_method("ready_for_rows") and bool(s.ready_for_rows())


## V65 VEHC: the spring points a package names itself (drive.hover.points, model frame [x, y, z]) when its model has no HOVER_ nodes (Prowler, Chopper).
## [] for any row that did not come from a package, so OFF it is nothing.
static func hover_points(row: Dictionary) -> Array:
	var out: Array = []
	if not row.has("pkg_v65"):
		return out
	for q in ((package(String(row.pkg_v65)).get("drive", {}) as Dictionary).get("hover", {}) as Dictionary).get("points", []):
		out.append(Vector3(float(q[0]), float(q[1]), float(q[2])))
	return out


## Gauge VEHPKG: everything wrong with one package, [] when it loads, its model and collider resolve and every named node exists in the model.
static func problems(id: String) -> Array:
	var errs: Array = []
	var p := package(id)
	if p.is_empty():
		return ["no package file " + id]
	for k in ["id", "display", "faction", "status", "model", "collider", "drive", "seats", "weapons"]:
		if not p.has(k):
			errs.append("missing field " + k)
	if not errs.is_empty():
		return errs
	var cls := String((p.drive as Dictionary).get("class", ""))
	if not V58_TYPE.has(cls):
		errs.append("bad drive class " + cls)
	var mp := String(p.model.get("path", ""))
	if not ResourceLoader.exists(mp):
		return errs + ["model does not resolve: " + mp]
	var ps = load(mp)
	if not (ps is PackedScene):
		return errs + ["model is not a scene: " + mp]
	var inst: Node = (ps as PackedScene).instantiate()
	var col: Dictionary = p.collider
	var cpath := String(col.get("path", ""))
	if String(col.get("source", "")) == "fill_derived" or cpath == "":
		var boxes: Array = col.get("boxes", [])
		if boxes.is_empty():
			errs.append("no collider boxes")
		for b in boxes:
			var sz: Array = b.get("size", [])
			if sz.size() != 3 or float(sz[0]) <= 0.0 or float(sz[1]) <= 0.0 or float(sz[2]) <= 0.0:
				errs.append("bad box " + String(b.get("name", "?")))
			elif String(b.get("part", "")) != "" and inst.find_child(String(b.part), true, false) == null:
				errs.append("box part not in model: " + String(b.part))
	elif not ResourceLoader.exists(cpath):
		errs.append("collider does not resolve: " + cpath)
	var need: Array = []
	for s in p.seats:
		need.append(String(s.node))
	for w in p.weapons:
		for k in ["turret", "barrel"]:
			if String(w.get(k, "")) != "":
				need.append(String(w[k]))
		for m in w.get("muzzles", []):
			need.append(String(m))
	for n in (p.drive as Dictionary).get("hover", {}).get("nodes", []):
		need.append(String(n))
	for n in (p.drive as Dictionary).get("wheels", {}).get("nodes", []):
		need.append(String(n))
	for n in need:
		if inst.find_child(n, true, false) == null:
			errs.append("node not in model: " + n)
	inst.free()
	return errs


## Gauge controls only: forget the caches so a gauge can flip a switch with the environment between arms.
static func reset() -> void:
	_cache.clear()
	_sw_loaded = false
	_sw = {}
	_pkgs_loaded = false
	_pkgs = {}
