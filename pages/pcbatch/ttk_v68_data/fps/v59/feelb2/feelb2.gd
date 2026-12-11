## V59 lane FEELB2 (S-2026-11-14-V59 W2b): the terminal's Marines, "get in", the menu closing when enemies arrive, spawn facing, and the LRV swap. Everything here is fiction (a video game).
## Static helpers only; fps/v58/req/req.gd, cfg.gd and panel.gd call them behind the five switches of data/v59/feelb2.json (read only by loader.gd).
##   termmarines_v59  request_marines(): a Marine fire team from the terminal joins the player's squad
##   getin_v59        get_in() / owned_vehicles(): the squad boards a requisitioned vehicle's free seats through THE seat door (SeatDoor.npc_board)
##   reqclose_v59     arrival(): the menu closes when enemies arrive
##   spawnface_v59    face_pads() / face_yaw_deg(): square to the nearest wall, the way closest to the exit
##   lrv_v59          the standing Warthog is Astra's M12 LRV, a marked candidate (factory_lrv.gd)
## Views (Rule 10): the body (the Spirit hangar) only, like the terminal itself.
extends RefCounted

const L := preload("res://fps/v59/feelb2/loader.gd")
const Rows := preload("res://fps/v59/feelb2/rows.gd")
const OneLoader := preload("res://fps/v59/onebuilder/loader.gd")
const SeatDoor := preload("res://fps/v59/seatdoor/door.gd")

## Gauge controls only (never set in the game).
static var control_skip_close := false     ## REQCLOSE: the close is not taken (the menu stays open when enemies arrive)
static var control_no_door := false        ## GETIN: nobody is asked to board (the door is never called)
static var control_own_walls_only := false ## SPAWNFACE59-GEOM UNION: a document's own walls replace the slice's instead of joining them

static var _walls: Dictionary = {}
static var _exits: Dictionary = {}


static func marines_on() -> bool:
	return L.flag("termmarines_v59")


static func getin_on() -> bool:
	return L.flag("getin_v59")


static func reqclose_on() -> bool:
	return L.flag("reqclose_v59")


static func spawnface_on() -> bool:
	return L.flag("spawnface_v59")


static func lrv_on() -> bool:
	return L.flag("lrv_v59")


static func reset_caches() -> void:
	_walls.clear()
	_exits.clear()


# ---- the catalogue ------------------------------------------------------------------------------------------------------------------------------------------

static func is_marines(row: Dictionary) -> bool:
	return Rows.is_marines(row)


# ---- spawn facing (R-P58-Q2-2) ----------------------------------------------------------------------------------------------------------------------------

## The scene document's walls as [[ax, az, bx, bz]]: the walls of the slice its geometry names (the hangar's own hull walls) AND the document's own "walls" rows if it carries any
## (a layout document's room walls: MAPA's v5 map has them, 126 of them, and not the hangar's west wall, which only the slice has; the nearest wall is the nearest of both).
static func walls_of(scene_name: String) -> Array:
	if _walls.has(scene_name):
		return _walls[scene_name]
	var out: Array = []
	var minh := float((L.value("face", {}) as Dictionary).get("wall_min_height_m", 3.0))
	var doc: Dictionary = OneLoader.scene(scene_name)
	var rows: Array = []
	var own = doc.get("walls", [])
	if own is Array:
		rows.append_array(own)
	if not (control_own_walls_only and not rows.is_empty()):
		for g in doc.get("geometry", []):
			var path := String((g as Dictionary).get("slice", ""))
			if path != "" and FileAccess.file_exists(path):
				var sl = JSON.parse_string(FileAccess.get_file_as_string(path))
				if sl is Dictionary:
					rows.append_array((sl as Dictionary).get("walls", []))
				break
	for w in rows:
		var d: Dictionary = w
		if not d.has("a") or not d.has("b"):
			continue
		if float(d.get("height", minh)) < minh or float(d.get("base", 0.0)) > 1.0:
			continue
		out.append([float(d.a[0]), float(d.a[1]), float(d.b[0]), float(d.b[1])])
	_walls[scene_name] = out
	return out


## The hangar's exits as points: the built mouths' centres (all of them if none says it is built).
static func exits_of(scene_name: String) -> Array:
	if _exits.has(scene_name):
		return _exits[scene_name]
	var built: Array = []
	var all: Array = []
	for m in OneLoader.scene(scene_name).get("mouths", []):
		var d: Dictionary = m
		if not d.has("a") or not d.has("b"):
			continue
		var c := Vector2((float(d.a[0]) + float(d.b[0])) * 0.5, (float(d.a[1]) + float(d.b[1])) * 0.5)
		all.append(c)
		if bool(d.get("built", true)):
			built.append(c)
	var out: Array = built if not built.is_empty() else all
	_exits[scene_name] = out
	return out


## The yaw (degrees, the pad rows' own convention: Basis(UP, yaw) turns the nose, -Z, to (-sin yaw, -cos yaw)) of a vehicle standing at `pos` (x, z): the nose square to the nearest
## wall, along whichever of the wall's two normals points closest to the nearest exit. NAN when the scene has no walls.
static func face_yaw_deg(pos: Vector2, scene_name: String) -> float:
	var best := INF
	var nrm := Vector2.ZERO
	var side := Vector2.ZERO
	for w in walls_of(scene_name):
		var a := Vector2(w[0], w[1])
		var b := Vector2(w[2], w[3])
		var c := Geometry2D.get_closest_point_to_segment(pos, a, b)
		var d := pos.distance_to(c)
		if d < best:
			var dir := (b - a)
			if dir.length() < 0.001:
				continue
			best = d
			nrm = Vector2(-dir.y, dir.x).normalized()
			side = pos - c
	if best == INF:
		return NAN
	var ex: Array = exits_of(scene_name)
	var target := Vector2.INF
	var td := INF
	for e in ex:
		var dd := pos.distance_to(e)
		if dd < td:
			td = dd
			target = e
	var want: Vector2 = (target - pos) if target != Vector2.INF else side
	var n: Vector2 = nrm if nrm.dot(want) >= -nrm.dot(want) else -nrm
	if absf(nrm.dot(want)) < 0.0001:   # the exit lies along the wall: face away from it
		n = nrm if nrm.dot(side) >= 0.0 else -nrm
	return rad_to_deg(atan2(-n.x, -n.y))


## A copy of a hangar row whose pads carry the computed yaw (the pad's own yaw_deg is the V58 data; this replaces it).
static func face_pads(hangar: Dictionary) -> Dictionary:
	var h: Dictionary = hangar.duplicate(true)
	var scene := String(h.get("id", (L.value("face", {}) as Dictionary).get("scene", "spirit_hangar")))
	for p in h.get("pads", []):
		var d: Dictionary = p
		var y := face_yaw_deg(Vector2(float(d.pos[0]), float(d.pos[1])), scene)
		if not is_nan(y):
			d["yaw_deg"] = y
	return h


# ---- the menu closes when enemies arrive (reqclose_v59) -----------------------------------------------------------------------------------------------

## The ids of the soldiers of the other side that are alive now.
static func hostile_ids(game: Node) -> Array:
	var out: Array = []
	if game == null or game.get("soldiers") == null or game.soldiers == null:
		return out
	for s in game.soldiers.soldiers:
		if s != null and is_instance_valid(s) and s.alive and String(s.team) != "unsc":
			out.append(int(s.id))
	return out


## "" while no hostile soldier is within enemy_range_m of the player, else why (the menu does not open then, and closes if it was open).
static func near(game: Node) -> String:
	if game == null or game.get("soldiers") == null or game.soldiers == null or game.player == null:
		return ""
	var rng := float(L.value("enemy_range_m", 60.0))
	var pp: Vector3 = game.player.global_position
	for s in game.soldiers.soldiers:
		if s == null or not is_instance_valid(s) or not s.alive or String(s.team) == "unsc":
			continue
		if (s as Node3D).global_position.distance_to(pp) <= rng:
			return "a hostile within %d m" % int(rng)
	return ""


## "" while nothing has arrived, else why the menu should close: a hostile soldier that was not there when it opened (a wave landed), or any within enemy_range_m of the player.
static func arrival(game: Node, known: Array) -> String:
	var n := near(game)
	if n != "":
		return n
	if game == null or game.get("soldiers") == null or game.soldiers == null:
		return ""
	for s in game.soldiers.soldiers:
		if s == null or not is_instance_valid(s) or not s.alive or String(s.team) == "unsc":
			continue
		if not known.has(int(s.id)):
			return "a wave has landed"
	return ""


# ---- Marines from the terminal (termmarines_v59) ------------------------------------------------------------------------------------------------------

static func _squad(game: Node):
	var SquadV58 = load("res://fps/v58/squad_v58.gd")
	var m = SquadV58.of(game)
	if m == null and game != null and game.get("soldiers") != null and game.soldiers != null:
		SquadV58.step(game.soldiers, 0.0)    # the squad node is made on the director's first step; make it now
		m = SquadV58.of(game)
	return m


## The requisition door's Marine branch: `req` is the ReqV58 node, `seat` its local seat. Returns the door's answer {ok, reason, vehicle, pad}.
static func request_marines(req: Node, seat: String, row: Dictionary) -> Dictionary:
	var game: Node3D = req.game
	var id := String(row.id)
	var PointsV58 = load("res://fps/points/points.gd")
	var Cfg = load("res://fps/v58/req/cfg.gd")
	if seat != PointsV58.local_seat:
		return req._no(seat, id, "Only a player calls Marines from the terminal")
	if game.soldiers == null:
		return req._no(seat, id, "No Marines to call here")
	if game.possession.mode != "ON_FOOT":
		return req._no(seat, id, "You are already seated")
	var price := int(row.get("price", 0))
	if not Cfg.unlimited() and PointsV58.enabled() and PointsV58.ledger.points(seat) < price:
		return req._no(seat, id, "Not enough points (%s costs %d, you have %d)" % [String(row.name), price, PointsV58.ledger.points(seat)])
	var m = _squad(game)
	if m == null:
		return req._no(seat, id, "The squad is not available here")
	var mv: Dictionary = L.value("marines", {})
	var cap := int(mv.get("squad_cap", 12))
	var want := int((row.spawn as Dictionary).get("count", 4))
	var n := mini(want, cap - m.live().size())
	if n <= 0:
		return req._no(seat, id, "Your squad is full (%d Marines)" % cap)
	var d = game.soldiers
	var Cfg02 = load("res://fps/merge02/cfg.gd")
	var lo: Array = (Cfg02.doc().loadouts as Dictionary).get("unsc_marine", ["assault_rifle"])
	var yaw: float = game.player.rotation.y
	var back := Vector3(sin(yaw), 0.0, cos(yaw))
	var at: Vector3 = game.player.global_position
	var centre: Vector3 = at + back * float(mv.get("spawn_behind_m", 3.0))
	var ring := float(mv.get("spawn_ring_m", 2.5))
	var made: Array = []
	for i in n:
		var a := TAU * float(i) / float(maxi(n, 1))
		var p: Vector3 = centre + Vector3(cos(a), 0.0, sin(a)) * ring
		if d.nav != null and d.nav.built:
			p = d.nav.nearest_free(p)
		var s: Node = d.spawn("unsc_marine", String(lo[(m.members.size() + i) % lo.size()]), Vector3(p.x, at.y + 0.05, p.z), yaw, String(m.val("squad_id", "player_squad")), false)
		if s == null:
			continue
		s.set_meta("squad_v58", true)
		s.set_meta("req_marine_v59", true)
		if s.brain != null:
			s.brain.post = Vector3(p.x, 0.0, p.z)
		m.members.append(int(s.id))
		made.append(s)
	if made.is_empty():
		return req._no(seat, id, "The Marines could not be made")
	m.spawned = true
	if m.leader() == null:
		m._pick_leader()
	if m.mode == "idle":
		m.order("follow", "terminal")
	if not Cfg.unlimited() and PointsV58.enabled():
		PointsV58.ledger.spend(seat, "requisition " + id, price)
	req.stats.spawned = int(req.stats.spawned) + 1
	game.possession.message = "%d Marines joined your squad" % made.size()
	req.requests.append({"seat": seat, "item": id, "ok": true, "reason": "", "pad": "", "ms": Time.get_ticks_msec(), "marines": made.size()})
	return {"ok": true, "reason": "", "vehicle": null, "pad": ""}


# ---- GET IN (getin_v59) -------------------------------------------------------------------------------------------------------------------------------

## The requisitioned vehicles that are still in the world, not wrecks: [{v, label}] for the menu's GET IN row.
static func owned_vehicles(req: Node) -> Array:
	var VehDmg = load("res://fps/v58/vehdmg_v58.gd")
	var out: Array = []
	var k := 0
	for v in req.spawned:
		if v == null or not is_instance_valid(v) or VehDmg.wrecked(v):
			continue
		k += 1
		var nm := String(v.get("display_name")) if v.get("display_name") != null else String(v.name)
		out.append({"v": v, "label": "GET IN · %s" % nm.replace(" / driver", "").replace(" (candidate)", ""), "n": k})
	return out


## The squad boards the vehicle's free seats (the driver's is left for the player) THROUGH THE SEAT DOOR: each Marine on foot, nearest first, is asked with SeatDoor.npc_board and
## walks to his boarding point and sits on arrival. Returns {ok, boarded, why}.
static func get_in(req: Node, v: Node) -> Dictionary:
	var game: Node3D = req.game
	if not SeatDoor.on():
		return {"ok": false, "boarded": 0, "why": "The seat door is off"}
	var m = _squad(game)
	if m == null or m.live().is_empty():
		return {"ok": false, "boarded": 0, "why": "You have no squad"}
	var skip: Array = L.value("getin_skip_roles", ["driver"])
	var CrewV58 = load("res://fps/v58/crew_v58.gd")
	var free: Array = []
	for st in SeatDoor.seats(game, v):
		if not bool(st.taken) and not skip.has(String(st.role)):
			free.append(st)
	if free.is_empty():
		return {"ok": false, "boarded": 0, "why": "No free seat to take"}
	var cands: Array = []
	for s in m.live():
		if CrewV58.riding(s) or s.has_meta("crew_job_v58"):
			continue
		cands.append(s)
	if cands.is_empty():
		return {"ok": false, "boarded": 0, "why": "Your squad is already aboard or busy"}
	cands.sort_custom(func(a, b): return (a.global_position as Vector3).distance_to((v as Node3D).global_position) < (b.global_position as Vector3).distance_to((v as Node3D).global_position))
	var n := 0
	var whys: Array = []
	for st in free:
		if cands.is_empty():
			break
		var s: Node = cands.pop_front()
		var r: Dictionary = {"ok": false, "why": "control: the door is not called"} if control_no_door else SeatDoor.npc_board(game, s, v, String(st.role))
		if bool(r.get("ok", false)):
			n += 1
		else:
			whys.append(String(r.get("why", "")))
	return {"ok": n > 0, "boarded": n, "why": "" if n > 0 else (String(whys[0]) if not whys.is_empty() else "Nobody could board")}
