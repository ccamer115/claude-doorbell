## V64 lane FEEL2S (spot_v64): the player's spot key. Everything here is fiction (a video game).
## The key is the shared input map's action `spot_v64` (fps/systems/input_router.gd, key from data/v64/spot.json); fps/systems/demo.gd apply_input calls try_spot()
## on its press (one marked line), the same road every body key takes. Players only (NPC spotters wait for the AI reset: gap row).
## A tag (Costa's rules, FEEL_SPEC round 2 and round 3):
##   - you must SEE the enemy: a ray from your eye to its chest (a vehicle's middle) through nothing solid (world and hulls, mask 1|4), the target's own body excluded;
##     only after that does the arrow follow it through walls (and active camo: no camo exists in the game yet, gap row)
##   - range: 50 m; 100 m scoped with the battle rifle, DMR, carbine or Covenant carbine; 200 m scoped with the sniper or beam rifle; 100 m from any vehicle seat
##   - the enemy nearest the crosshair inside the aim cone (data aim_cone_deg, or the target's own size when that is wider)
##   - a soldier riding a vehicle seat tags the vehicle; a vehicle tag covers only the vehicle; an empty vehicle cannot be tagged; allies cannot be tagged
##   - one spot at a time, 15 s, a re-spot of the same enemy resets the 15 s, a move to another enemy waits 5 s (fps/v64/spot/rules.gd)
## Nothing here moves, aims, fires or changes a soldier: it reads positions and casts its own rays (never the director's los(), its stats or its random numbers).
extends RefCounted

const L := preload("res://fps/v64/spot/loader.gd")
const Shared := preload("res://fps/v64/score/shared.gd")
const PointsV58 := preload("res://fps/points/points.gd")
const SeatDoor := preload("res://fps/v59/seatdoor/door.gd")
const CrewV58 := preload("res://fps/v58/crew_v58.gd")
const VehDmg := preload("res://fps/v58/vehdmg_v58.gd")

const MASK_SIGHT := 1 | 4

static var last_result := ""            ## "placed" | "refreshed" | "locked" | "none" | "off" (the HUD's short text and the gauges read it)
static var last_text := ""
static var last_text_t := -99.0
static var presses := 0
## Gauge controls only (never set in the game)
static var control_nolos := false       ## a tag needs no sight (LOSTAG must go red)


static func on() -> bool:
	return L.on()


static func reset() -> void:
	last_result = ""
	last_text = ""
	last_text_t = -99.0
	presses = 0
	control_nolos = false


static func team_of_player(game) -> String:
	return SeatDoor.body_team(game.player) if game != null and game.get("player") != null else "unsc"


static func camera_of(game) -> Camera3D:
	if game == null or not is_instance_valid(game):
		return null
	return game.get_viewport().get_camera_3d()


## The spotter's range now (mode, held gun, scoped).
static func range_now(game) -> float:
	var mode := "ON_FOOT"
	if game.get("possession") != null:
		mode = String(game.possession.mode)
		if game.possession.get("seat") != null and is_instance_valid(game.possession.seat):
			mode = "SEAT"   # any seat in a vehicle: gunner, pilot or driver
	var wid := ""
	var scoped := false
	var r = game.get("rifle")
	if r != null and is_instance_valid(r):
		wid = String(r.get("wid")) if r.get("wid") != null else ""
		scoped = bool(r.get("aiming"))
	return Shared.spots.range_for(mode, wid, scoped)


## Where an arrow points and the sight ray ends: a soldier's chest, a vehicle's middle.
static func aim_point(t: Node3D) -> Vector3:
	if VehDmg.is_vehicle(t):
		return VehDmg._centre(t)
	var h: float = float((t.get("def") as Dictionary).get("height_m", 1.8)) if t.get("def") is Dictionary else 1.8
	return t.global_position + Vector3(0.0, h * 0.6, 0.0)


## Top of the target (where the arrow sits).
static func top_point(t: Node3D) -> Vector3:
	if VehDmg.is_vehicle(t):
		return VehDmg._centre(t) + Vector3(0.0, VehDmg._half(t) * 0.6, 0.0)
	var h: float = float((t.get("def") as Dictionary).get("height_m", 1.8)) if t.get("def") is Dictionary else 1.8
	return t.global_position + Vector3(0.0, h, 0.0)


## The candidates: [{node, kind, team, radius}] enemies of `team` (soldiers, or the vehicle a riding soldier is in, or a vehicle someone of another side sits in).
static func candidates(game, team: String) -> Array:
	var out: Array = []
	var seen := {}
	var dir = game.get("soldiers")
	if dir != null and is_instance_valid(dir) and dir.get("soldiers") != null:
		for s in dir.soldiers:
			if s == null or not is_instance_valid(s) or not bool(s.alive) or String(s.team) == team or String(s.team) == "":
				continue
			if CrewV58.riding(s):
				var v = CrewV58.ride_of(s).get("veh")
				if v != null and is_instance_valid(v) and not seen.has(v.get_instance_id()):
					seen[v.get_instance_id()] = true
					out.append({"node": v, "kind": "vehicle", "team": String(s.team), "radius": VehDmg._half(v)})
				continue
			out.append({"node": s, "kind": "soldier", "team": String(s.team), "radius": 0.5})
	if VehDmg.on():
		var Score = load("res://fps/v64/score/score.gd")
		for v in VehDmg.all_vehicles(game):
			if seen.has(v.get_instance_id()) or VehDmg.wrecked(v):
				continue
			var vt: String = Score.seated_team(game, v)
			if vt == "" or vt == team:
				continue
			seen[v.get_instance_id()] = true
			out.append({"node": v, "kind": "vehicle", "team": vt, "radius": VehDmg._half(v)})
	return out


## Can the eye see the point? World and hulls block; the target's own body, the player's body and his seat do not.
static func sees(game, eye: Vector3, target: Node3D, at: Vector3) -> bool:
	if control_nolos:
		return true
	var ex: Array[RID] = []
	if target is CollisionObject3D:
		ex.append((target as CollisionObject3D).get_rid())
	if game.get("player") != null and game.player is CollisionObject3D:
		ex.append((game.player as CollisionObject3D).get_rid())
	if game.get("possession") != null and game.possession.seat != null and is_instance_valid(game.possession.seat):
		ex.append((game.possession.seat as CollisionObject3D).get_rid())
	var q := PhysicsRayQueryParameters3D.create(eye, at, MASK_SIGHT, ex)
	return game.get_world_3d().direct_space_state.intersect_ray(q).is_empty()


## The enemy the crosshair would tag now ({} = none): {node, kind, team, dist}.
static func pick(game) -> Dictionary:
	var cam := camera_of(game)
	if cam == null:
		return {}
	var team := team_of_player(game)
	var eye := cam.global_position
	var fwd := -cam.global_basis.z
	var rng := range_now(game)
	var cone := deg_to_rad(float(L.value("aim_cone_deg", 4.0)))
	var best := {}
	var best_ang := INF
	for c in candidates(game, team):
		var n: Node3D = c.node
		var at := aim_point(n)
		var to := at - eye
		var dist := to.length()
		if dist > rng or dist < 0.01:
			continue
		var ang := fwd.angle_to(to / dist)
		var lim := maxf(cone, atan(float(c.radius) / dist))
		if ang > lim or ang >= best_ang:
			continue
		if not sees(game, eye, n, at):
			continue
		best_ang = ang
		best = {"node": n, "kind": String(c.kind), "team": String(c.team), "dist": dist}
	return best


## The spot key was pressed (demo.apply_input). Returns the result word.
static func try_spot(game) -> String:
	presses += 1
	if not on():
		last_result = "off"
		return last_result
	if game.has_method("_sync"):
		game._sync()   # the Kerel's game object fills its player, director and possession lazily (fps/v59/seatdoor/kerel_game.gd)
	if game.get("possession") != null and String(game.possession.mode) == "DEAD":
		last_result = "none"
		return last_result
	var p := pick(game)
	var seat: String = PointsV58.local_seat
	if p.is_empty():
		last_result = "none"
		return last_result
	var n: Node3D = p.node
	var r: String = Shared.spots.tag(seat, team_of_player(game), n.get_instance_id(), String(p.team), String(p.kind), Shared.now)
	last_result = r
	last_text_t = Shared.now
	match r:
		"placed", "refreshed":
			last_text = "SPOTTED  %s" % _name(n)
		"locked":
			last_text = "SPOT LOCKED  %d s" % ceili(Shared.spots.lock_left(seat, Shared.now))
		_:
			last_text = ""
	return r


static func _name(n: Node) -> String:
	if VehDmg.is_vehicle(n):
		return load("res://fps/v64/score/score.gd").vehicle_name(n)
	var ty := String(n.get("type_id")).replace("cov_", "").replace("unsc_", "")
	return ty.capitalize()


## The spots the viewer's side sees: [{node, kind, left}] (only spots placed by the viewer's own side).
static func visible_to(team: String) -> Array:
	var out: Array = []
	for s in Shared.spots.all_active(Shared.now):
		if String(s.team) != team:
			continue
		var n = instance_from_id(int(s.target))
		if n == null or not is_instance_valid(n) or not (n is Node3D):
			continue
		if n.get("alive") == false or (VehDmg.is_vehicle(n) and VehDmg.wrecked(n)):
			continue
		out.append({"node": n, "kind": String(s.kind), "left": float(s.left), "spotter": String(s.spotter)})
	return out
