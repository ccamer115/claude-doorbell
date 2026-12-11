extends RefCounted
## V67S4g (Claude 1, 6 Dec 2026; Costa 00:54Z: "spawn me in with just the Firebase, a vehicle pad and an air pad ... give me some extra money to buy vehicles
## or things in those pads"). THE one reader of data/v67/s4g.json. Fiction: a video game. Node free.
## Survival only (surv.gd on and the Anvil layout on). Every flag OFF in the file (ON in the S4g bats); env REACH_<FLAG upper>=on|off wins.
##   s4gpads_v67    terminals at the Vehicle Depot and the Air Pad (E opens the requisition), pads beside them for every class, every drivable vehicle and every
##                  craft on the menu (labelled picture fills), a scrolling menu, values.start_credits (50,000)
##   s4gstart_v67   the base is only values.buildings (Firebase Command, Vehicle Depot, Air Pad): no other building, no wall kit (its meshes and collision)
##   s4gairsink_v67 S4F-8: the Air Pad sunk so its deck is at the floor
##   s4gskip_v67    S4F-1: the drop-in ignores Space / Esc for values.skip_guard_s, then skipping is a values.skip_hold_s hold with a ring
##   s4gspawn_v67   S4F-2: the body comes back in Command's courtyard (values.spawn_xz) under the sky, not in the dark crew room
##   s4gplate_v67   S4F-3: every building values.plate_lift_m over the flattened pad (no z-fighting floor plates)
##   s4gstairs_v67  S4F-15: a walk-only ramp (layer 512) over each COL_STAIR_* flight of a kept building (red control nostairs)
##   s4gturrets_v67 two unmanned heavier turrets (fps/v67/s4g/autoturret.gd; red control noturretfire)
##   s4grim_v67     S4F-19: the Rim's neck spires (and their Scarab tunnels) are not built in play; the Gash bridges stay
## Red controls (gauges only): REACH_S4G_CONTROL=noconsole (terminals not built) | allbuildings (the building filter ignored).
## OLDMODEL put-back: force_v66 (every flag off = V67S4f), reset.
const PATH := "res://data/v67/s4g.json"
const Terrain := preload("res://sim/v66/desert/terrain.gd")

static var _d: Dictionary = {}
static var _flags: Dictionary = {}
static var _ctl := "?"
static var stats := {"retried": 0}
static var why := ""      ## the last refusal reason a factory gave (factory_air: "one of each")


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


static func force_v66() -> void:
	_flags = {"s4gpads_v67": false, "s4gstart_v67": false, "s4gairsink_v67": false, "s4gskip_v67": false, "s4gspawn_v67": false, "s4gplate_v67": false, "s4grim_v67": false, "s4gstairs_v67": false, "s4gturrets_v67": false, "sndpick_v67": false, "plasmaflip_v67": false, "s4gsquads_v67": false}


static func reset() -> void:
	_flags = {}
	_d = {}
	_ctl = "?"


static func control() -> String:
	if _ctl == "?":
		_ctl = OS.get_environment("REACH_S4G_CONTROL").strip_edges().to_lower()
	return _ctl


static func _survival() -> bool:
	return bool(load("res://fps/v67/survival/surv.gd").on())


static func pads_on() -> bool:
	return flag("s4gpads_v67") and _survival()


static func start_on() -> bool:
	return flag("s4gstart_v67") and _survival()


# ---- s4gpads_v67 ----------------------------------------------------------------------------------------------------------------------------------------

## survpad's hangar row: the S4g pads and terminals (survpad's own pads when off)
static func hangar(o: Dictionary) -> Dictionary:
	if not pads_on():
		return o
	o["pads"] = (value("pads", []) as Array).duplicate(true)
	o["consoles"] = [] if control() == "noconsole" else (value("consoles", []) as Array).duplicate(true)   # RED CONTROL noconsole
	o["consoles"] = load("res://fps/v68/reqinside/reqinside.gd").consoles(o["consoles"])   # V68 REQINSIDE (reqinside_v68): the terminals inside the Depot and the Air Pad; off: unchanged
	o["title"] = String(value("title", "FIREBASE ANVIL"))
	return o


## the opening balance (survpad's when off)
static func start_points(base: int) -> int:
	return int(value("start_credits", base)) if pads_on() else base


## the catalogue's extra rows: the S4g ground rows and every craft (survpad's air rows are replaced, see survpad.rows)
static func rows() -> Array:
	if not pads_on():
		return []
	var out: Array = (value("ground_rows", []) as Array).duplicate(true)
	out.append_array((value("air_rows", []) as Array).duplicate(true))
	return out


## a terminal's floor (the hangar's own 0.0 when off)
static func console_y(pos: Vector3) -> float:
	if not pads_on():
		return pos.y
	return float(Terrain.floor_at(pos.x, pos.z))


## survpad.pad_y: a pad marked "deck": true stands on the highest building floor under its centre and corners (rays on layer 1 that hit a building, not the
## terrain); null for any other pad, or when nothing is hit
static func deck_y(pad: Dictionary):
	if not pads_on() or not bool(pad.get("deck", false)):
		return null
	var dn = load("res://fps/v67/survpad/survpad.gd").desert
	var d = dn.get_ref() if dn != null else null
	if d == null or not (d is Node3D) or not (d as Node3D).is_inside_tree():
		return null
	var space := (d as Node3D).get_world_3d().direct_space_state
	var p: Array = pad.pos
	var sz: Array = pad.get("size", [26.0, 26.0])
	var b := Basis(Vector3.UP, deg_to_rad(float(pad.get("yaw_deg", 0.0))))
	var hi := -INF
	for q in [Vector3.ZERO, Vector3(-0.45, 0, -0.45), Vector3(0.45, 0, -0.45), Vector3(0.45, 0, 0.45), Vector3(-0.45, 0, 0.45)]:
		var w: Vector3 = b * Vector3(q.x * float(sz[1]), 0.0, q.z * float(sz[0]))
		var x := float(p[0]) + w.x
		var z := float(p[1]) + w.z
		var g := float(Terrain.height_at(x, z))
		var hit := space.intersect_ray(PhysicsRayQueryParameters3D.create(Vector3(x, g + 30.0, z), Vector3(x, g - 1.0, z), 1))
		if not hit.is_empty() and String((hit.collider as Node).name) == "AnvilBody":
			hi = maxf(hi, float((hit.position as Vector3).y))
	return hi if hi > -INF else null


## req.request after the factory made it: a body left under the pad's floor (vehicle_v58 setup stands it on the hangar floor, y 0) is stood on the desert floor
## by the desert node's own _put (the one that parks every vehicle and craft). Red control REACH_S4G_CONTROL=noplace leaves it where the factory put it.
static func place(v: Node, pose: Transform3D) -> void:
	if not pads_on() or control() == "noplace" or not (v is Node3D):
		return
	if (v as Node3D).global_position.y > pose.origin.y - 0.5:
		return
	var dn = load("res://fps/v67/survpad/survpad.gd").desert
	var d = dn.get_ref() if dn != null else null
	if d != null and d.has_method("_put"):
		d._put(v, pose.origin, pose.basis.get_euler().y)
	else:
		(v as Node3D).global_position.y += pose.origin.y
		(v as Node3D).reset_physics_interpolation()


## req.request: the player's seat was refused on a just-delivered craft (its gear still settling: "stop / land first"); try again values.seat_retry_s later,
## up to values.seat_retries times, while the player is still on foot. Red control REACH_S4G_CONTROL=noretry.
static func retry_seat(req: Node, v: Node, left: int = -1) -> void:
	if not pads_on() or control() == "noretry" or req == null or v == null:
		return
	if left < 0:
		left = int(value("seat_retries", 3))
	if left <= 0:
		return
	req.get_tree().create_timer(float(value("seat_retry_s", 1.0)), true, true).timeout.connect(func():
		if not is_instance_valid(v) or not is_instance_valid(req) or String(req.game.possession.mode) != "ON_FOOT":
			return
		req.game.player.global_position = load("res://fps/v58/req/req.gd").driver_door(v)
		req.game.player.reset_physics_interpolation()
		if req.game.possession.enter(v, false):
			stats.retried = int(stats.retried) + 1
		else:
			retry_seat(req, v, left - 1))


## factory_air: a craft row the S4g data lists is buyable without a CraftW1 row (the parked craft of that actor id comes back)
static func craft_listed(id: String) -> bool:
	if not pads_on():
		return false
	for r in value("air_rows", []):
		if String(((r as Dictionary).get("spawn", {}) as Dictionary).get("craft", "")) == id:
			return true
	return false


## the menu scrolls (35+ cards do not fit a 720 px window)
static func scroll_on() -> bool:
	return pads_on() and control() != "noscroll"   # measurement arm noscroll: the V67S4f menu box


# ---- s4gstart_v67 ---------------------------------------------------------------------------------------------------------------------------------------

## anvil_layout: is this building built?
static func keep_building(id: String) -> bool:
	if not start_on() or control() == "allbuildings":   # RED CONTROL allbuildings
		return true
	return (value("buildings", []) as Array).has(id)


## anvil_layout: how far this building sits under the ground it stands on (0 = as before)
static func sink_m(id: String) -> float:
	if not (flag("s4gairsink_v67") and _survival()):
		return 0.0
	return float((value("building_sink_m", {}) as Dictionary).get(id, 0.0))


## anvil_layout: is the wall kit built? (meshes and collision both: no invisible wall)
static func walls_on() -> bool:
	return not start_on() or control() == "allbuildings"


# ---- the quick fixes (S4F-1, -2, -3, -19) --------------------------------------------------------------------------------------------------------------

static func skip_on() -> bool:
	return flag("s4gskip_v67") and control() != "tapskip"   # RED CONTROL tapskip: the old one-press skip


static func skip_guard_s() -> float:
	return float(value("skip_guard_s", 3.0))


static func skip_hold_s() -> float:
	return float(value("skip_hold_s", 1.0))


## dropin: where the body is handed back (null = the drop-in's own spot)
static func spawn_point():
	if not (flag("s4gspawn_v67") and _survival()) or control() == "nospawn":   # RED CONTROL nospawn
		return null
	var xz: Array = value("spawn_xz", [0.0, 4.0])
	var x := float(xz[0])
	var z := float(xz[1])
	return Vector3(x, float(Terrain.floor_at(x, z)) + 0.1, z)


static func spawn_yaw_deg(dflt: float) -> float:
	if not (flag("s4gspawn_v67") and _survival()) or control() == "nospawn":
		return dflt
	return float(value("spawn_yaw_deg", dflt))


static func plate_lift_m() -> float:
	if not (flag("s4gplate_v67") and _survival()) or control() == "noplate":   # RED CONTROL noplate
		return 0.0
	return float(value("plate_lift_m", 0.04))


static func rim_nospires() -> bool:
	return flag("s4grim_v67") and _survival() and control() != "spires"   # RED CONTROL spires


# ---- S4F-15 stairs ---------------------------------------------------------------------------------------------------------------------------------------

static func stairs_on() -> bool:
	return flag("s4gstairs_v67") and _survival() and control() != "nostairs"   # RED CONTROL nostairs


## anvil_layout: one ramp box per stair flight in a building's collision rows (the glb's own frame). A flight is the rows named COL_STAIR_<flight>_<tread>;
## the ramp's top runs from the floor one tread-run below the lowest tread's nosing to the top tread's nosing (the landing level), the treads' width wide.
## Returns [[Transform3D, Vector3 size], ...]; [] when off.
static func stair_ramps(rows: Array) -> Array:
	if not stairs_on():
		return []
	var flights := {}
	for r in rows:
		var n := String((r as Dictionary).get("n", ""))
		if not n.begins_with("COL_STAIR_") or not (r as Dictionary).has("c"):
			continue
		var k := n.substr(0, n.rfind("_"))
		if not flights.has(k):
			flights[k] = []
		(flights[k] as Array).append(r)
	var thick := float(value("stair_ramp_thick_m", 0.3))
	var out: Array = []
	for k in flights:
		var tr: Array = flights[k]
		if tr.size() < 2:
			continue
		tr.sort_custom(func(a, b): return float(a["c"][1]) < float(b["c"][1]))
		var c0 := Vector3(float(tr[0]["c"][0]), float(tr[0]["c"][1]), float(tr[0]["c"][2]))
		var c1 := Vector3(float(tr[-1]["c"][0]), float(tr[-1]["c"][1]), float(tr[-1]["c"][2]))
		var h := float(tr[0]["s"][1]) * 0.5
		var run := Vector3(c1.x - c0.x, 0.0, c1.z - c0.z)
		var step := run.length() / float(tr.size() - 1)
		var rise := (c1.y - c0.y) / float(tr.size() - 1)
		var u := run.normalized()
		var width := float(tr[0]["s"][2])
		var s := c0 + Vector3.UP * (h - rise) - u * (step * 1.5)   # the floor below the first tread, a run before its nosing
		var e := c1 + Vector3.UP * h - u * (step * 0.5)             # the top tread's nosing (landing level)
		var d := (e - s).normalized()
		var w := Vector3.UP.cross(u).normalized()
		var nrm := d.cross(w)
		if nrm.y < 0.0:
			w = -w
			nrm = -nrm
		var centre := (s + e) * 0.5 - nrm * (thick * 0.5)
		out.append([Transform3D(Basis(w, nrm, d), centre), Vector3(width, thick, (e - s).length())])
	return out


# ---- auto turrets ----------------------------------------------------------------------------------------------------------------------------------------

static func turrets_on() -> bool:
	return flag("s4gturrets_v67") and _survival()


## survpad.bind (the desert node, after the survival node is made): the two auto turrets under the survival node; null when off
static func attach_turrets(desert_node: Node, tries: int = 600) -> Node:
	if not turrets_on() or desert_node == null or not is_instance_valid(desert_node):
		return null
	var sv: Node = desert_node.get_node_or_null("SurvivalV67")
	if sv == null:   # the parking pass can run before the survival node is made: try again next frame (up to tries frames; SurvivalV67 is a child of the desert node)
		if tries > 0:
			(Engine.get_main_loop() as SceneTree).process_frame.connect(func(): attach_turrets(desert_node, tries - 1), CONNECT_ONE_SHOT)
		return null
	if sv.get_node_or_null("S4gAutoTurrets") != null:
		return null
	var n: Node = load("res://fps/v67/s4g/autoturret.gd").new()
	n.name = "S4gAutoTurrets"
	sv.add_child(n)
	n.setup_auto(sv)
	return n


# ---- PLASMAFLIP: the plasma rifle model turned half a turn (blunt end forward), Muzzle at the blunt end (lanes/PLASMAFLIP/flip_glb.py) -------

static func gun_flip(id: String) -> String:
	if not flag("plasmaflip_v67") or control() == "noflip":   # RED CONTROL noflip
		return ""
	return String((value("gun_flip", {}) as Dictionary).get(id, ""))


# ---- S4F-18 squads reach the base (s4gsquads_v67) ------------------------------------------------------------------------------------------------------------
# Cause (7 Dec probe trace): the Covenant commander's objective comes from WAVEFIX r7wave_v63, which is on whenever the r7 map builder is on, so in the
# desert it is r7's Marines' hold (742, 0, 5) in r7's frame, 750 m east of Firebase Command; every ASSAULT order pointed there. ON: in survival the
# squad mind's objective is Command (values.squad_objective). RED CONTROL nosquadobj.

static func squads_on() -> bool:
	return flag("s4gsquads_v67") and _survival() and control() != "nosquadobj"


static var squad_stats := {"set": 0, "from": ""}


static func aim_squads(desert_node: Node, tries: int = 1800) -> void:
	if not squads_on() or desert_node == null or not is_instance_valid(desert_node):
		return
	var sv: Node = desert_node.get_node_or_null("SurvivalV67")
	var d = sv.game.get("soldiers") if sv != null and sv.get("game") != null else null
	var m = load("res://fps/v59/squadmind/mind.gd").of(d) if d != null else null
	if m == null:   # the survival node and the squad mind come up after the parking pass: try again next frame
		if tries > 0:
			(Engine.get_main_loop() as SceneTree).process_frame.connect(func(): aim_squads(desert_node, tries - 1), CONNECT_ONE_SHOT)
		return
	var p: Array = value("squad_objective", [0.0, 0.0, 0.0])
	squad_stats.from = str(m.objective)
	m.objective = Vector3(float(p[0]), float(p[1]), float(p[2]))
	squad_stats.set = int(squad_stats.set) + 1
	print("S4G squads: the Covenant objective %s -> %s (survival: Firebase Command)" % [squad_stats.from, str(m.objective)])
