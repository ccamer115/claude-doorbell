## V58 lane VEHCREW (wave 13, S-2026-11-06-V58; Costa's play note 15, Q A2.4): soldiers crew vehicles in the hangar fight. Everything here is fiction (a video game).
## Switches (data/v58/vehcrew.json via fps/v58/loader.gd, default ON, env REACH_<NAME>=off):
##   crew_ai_v58   Marines crew the Warthog (driver + gunner), the Scorpion (driver, who works the main gun) and the Mongoose (driver + passenger, who fires his own rifle).
##                 In the game the hangar's Marines get a crew per vehicle (a small squad each, spawned at the vehicle with the 12 posted Marines: values.crew.unsc); a gauge
##                 calls spawn_crews itself. The posted squads are not touched (their posts and the hold point stay as MAPSPIRIT left them).
##   crew_cov_v58  a Covenant soldier who comes within cov_take_m of a free Ghost takes it (values.crew.cov; the Wraith is left out until the player's guns can wear a crewed
##                 vehicle's hull: G-VEHCREW-6).
## How it works. One Crew manager per soldiers' director (a Node child, ticked from director.step after the soldiers). A crew soldier walks to his seat's boarding point
## (his own brain's move, so the walking grid, doors and pacing are the usual ones), and once within board_reach_m he is aboard: the vehicle is `occupied` (so the player's
## E is refused unless the crew gives the seat up, which it does: yield_to_player) and carries `crew_v58` = this manager; the soldier rides the seat (no physics move; his
## body posed seated, standing at the Warthog's gun); his brain still perceives and picks targets; the vehicle's driver keys come from drive_cmd (a path on the soldiers'
## walking grid to the target or the objective, a standoff distance, a reverse when stuck); the gun fires at the crew's target through the director's own shot plumbing,
## credited to the crew soldier (never to the player). A crewed vehicle has a hull pool (values.crew.hull); enemy hits on its hull wear it; at zero the crew dies.
## Enemies see a crew soldier through his own vehicle's hull (like FOEFIRE's seated player). All choices use the soldiers' own seeded RNGs: one seed, one fight.
## Hooks (marked # V58 VEHCREW): fps/merge02/director.gd (setup, reset, step, _resolve_hit), fps/merge02/brain.gd (_decide, _act, _can_see), fps/merge02/soldier.gd (tick,
## _process), fps/actors/rover/controller.gd and fps/v58/vehicle_v58.gd (drive_cmd, aim_point_for), fps/systems/possession.gd (yield_to_player).
## Views (Rule 10): the body/FPS hangar only (the soldiers exist only there).
extends Node
const SoldierHits := preload("res://fps/soldier_draw/soldier_hits.gd")   # rebuild 6a: queries on the hit layer (32) test soldier boxes here

const V58 := preload("res://fps/v58/loader.gd")
const SeatV58 := preload("res://fps/v58/seat_v58.gd")
const VehFix := preload("res://fps/v58/vehfix_v58.gd")
const HogV58 := preload("res://fps/v58/hog_v58.gd")
const ObjV58 := preload("res://fps/v58/objective_v58.gd")
const Recovery := preload("res://fps/systems/recovery.gd")   # V58 FIXSEAT
const LightBolt := preload("res://fps/v65/vfx2/lightbolt.gd")   # J-20261128-80: the crewed light craft's bolts as real projectiles aimed with lead (lightbolt_j80, OFF); the fire-rate scale (firerate_r2, OFF)
const VehDmg := preload("res://fps/v58/vehdmg_v58.gd")   # V58 VEHDMG (vehdmg_v58): the one hit-point pool
const NpcDoorsV59 := preload("res://fps/v59/npcdoors/planner.gd")   # V59 NPCDOORS (npcdoors_v59): the vehicle route plan
const SeatDoor := preload("res://fps/v59/seatdoor/door.gd")   # V59 SEATDOOR (seatdoor_v59): the one seat door; _board / _unseat below are its mechanics for a soldier's body
const ShellV61 := preload("res://fps/v61/veh/shell.gd")   # V61 VEH (wraithaoe_v61)
const TurretBodyV61 := preload("res://fps/v61/veh/turretbody.gd")   # V61 VEH (turretbody_v61, P60-5): the Marine at the turret turns with it
const DetV63 := preload("res://fps/v63/determ/loader.gd")   # V63 DETERM (ridedraw_v63)
const SimLodV65 := preload("res://fps/v65/lod/simlod.gd")   # V65 LOD (simlod_v65)
const Crew76V67 := preload("res://fps/v67/crew76/crew76.gd")   # V67 CREW76 (crew76_v67, #76): a package vehicle reads its tables_from crew rows; a Marine in the Bighorn's hatch seat rides inside (off: every call hands back what it got)
const MoveNoise := preload("res://fps/v67/movenoise/movenoise.gd")   # V67S4b NOISE (movenoise_v67)
const TankFollow := preload("res://fps/v68/tankfollow/tankfollow.gd")   # V68 TANKFOLLOW (tankfollow_v68): AI hulls follow their orders without stalling (off: every call hands back what it got)

## Gauge controls only.
static var control_no_board := false     ## CREWFIGHT control "noboard": nobody ever gets in (crew still assigned and walking)
static var control_no_yield := false     ## CREWYIELD control "noyield": the crew keeps the seat when the player presses E (the player is refused)
static var control_no_gun := false       ## V58 REQVAR (gauge REQVAR control "nogun"): the crew's vehicle guns never fire (NPC-GUN red)

var d: Node = null                     ## the soldiers' director
var crews: Array = []                  ## [{veh, vid, team, seats: {role: soldier}, plan: [roles], cmd, aim, fire_cd, think_t, path, path_i, stuck_t, rev_until, rev_dir, hull, wreck}]
var stats := {"boarded": 0, "rides_s": 0.0, "vehicle_shots": 0, "vehicle_hits": 0, "vehicle_kills": 0, "driven_m": 0.0, "yielded": 0, "wrecked": 0, "cov_taken": 0, "crews_spawned": 0}
var touched: Array = []               ## every vehicle a crew has sat in (a reset puts them back on their spawn)
var tracks: Array = []                 ## [{t, vid, team, p: Vector3, yaw, driver}] every 0.5 s of every crewed vehicle (the Rule 11 plots read it)
var _track_t := 0.0
var auto := false                      ## the game's hangar: spawn the crews when the first Covenant soldier is on the deck
var auto_done := false
var active := false                    ## crews are in play (spawn_crews ran): only then do Covenant take vehicles; an S5 fight without crews is untouched


static func on() -> bool:
	return true


static func cv(key: String, dflt = null):
	var base = (V58.value("vehcrew", "crew", {}) as Dictionary).get(key, dflt)
	var extra = (V58.value("reqvar", "crew", {}) as Dictionary).get(key, null)   # V58 REQVAR: the variants' rows (their guns, hull pools, seats), added to the Warthog / Mongoose / Ghost / Scorpion / Wraith tables; a variant whose switch is off has no vehicle to read them
	if extra is Dictionary and base is Dictionary:
		var m: Dictionary = (base as Dictionary).duplicate()
		m.merge(extra)
		return m
	if extra is Array and base is Array:
		return (base as Array) + (extra as Array)
	return base


static func of(dir: Node):
	if dir == null or not is_instance_valid(dir):
		return null
	var n = dir.get_node_or_null("CrewV58")
	return n


## director.setup: the manager (switch on), and the crews of the real game's hangar (autospawn is the game; a gauge spawns its own).
static func attach(dir: Node) -> void:
	if dir.get_node_or_null("CrewV58") != null:
		return
	var m = load("res://fps/v58/crew_v58.gd").new()
	m.name = "CrewV58"
	m.d = dir
	dir.add_child(m)
	var dir_s: Script = load("res://fps/merge02/director.gd")
	if dir.get_script() == dir_s and bool(dir_s.autospawn):     # a static var: read on the script (a net seat's mirror world never spawns)
		m.auto = true     # the game: the crews scramble when the first Covenant soldier steps off a landed Spirit (tick), not at hangar load


static var _squad_s: Script = null   # V58 SQUAD: fps/v58/squad_v58.gd, loaded on first use (it preloads this file: no cycle)
static func _squad() -> Script:   # V58 SQUAD
	if _squad_s == null:   # V58 SQUAD
		_squad_s = load("res://fps/v58/squad_v58.gd")   # V58 SQUAD
	return _squad_s   # V58 SQUAD


static func step(dir: Node, dt: float) -> void:
	_squad().step(dir, dt)   # V58 SQUAD (squad_v58): the player's squad (made on the first step of a real director, then ticked)
	var m = of(dir)
	if m != null:
		m.tick(dt)


static func reset(dir: Node) -> void:
	var m = of(dir)
	if m != null:
		m.clear(true)


# ---- static questions the hooks ask ---------------------------------------------------------------------------------------------------------------------

static func crewed(v: Node) -> bool:
	return v != null and v.get("crew_v58") != null


## V58 VEHEXIT (seat_swap_one_v58, Costa TALK_RULINGS 2026-11-09 row 9): the player takes ONE seat of a crewed vehicle; the rest of the crew stays and keeps working.
static func swap_pick(v: Node) -> String:
	var m = v.get("crew_v58")
	return m._pick_seat(v) if m != null else "driver"


## V58 FIXSEAT (refuse_keep_crew_v58, C4-09): taking `role` would leave nobody aboard (a one-man crew: _swap_out falls back to the full yield).
static func swap_would_empty(v: Node, role: String) -> bool:
	var m = v.get("crew_v58")
	if m == null:
		return false
	var c = m._crew_of(v)
	if c == null:
		return false
	for k in (c.seats as Dictionary).keys():
		if k != role:
			return false
	return true


static func swap_out(v: Node, role: String) -> bool:
	var m = v.get("crew_v58")
	return m != null and m._swap_out(v, role)


## V58 REQVAR: give a crewed vehicle's crew a list of world points to drive to in turn (the requisition terminal's NPC seat, the gauges' loop). Returns false when nobody crews it.
static func go_to(v: Node, points: Array) -> bool:
	var m = v.get("crew_v58")
	if m == null:
		return false
	var c = m._crew_of(v)
	if c == null:
		return false
	c["orders"] = points.duplicate()
	c["orders_done"] = 0
	c.goal = Vector3.INF
	c.path = PackedVector3Array()
	return true


## V58 REQVAR: tell a crewed vehicle's crew to get out (the NPC half of leaving a seat; the player's E is yield_to_player). Everyone gets out at their seat's boarding point, the vehicle is released.
static func dismount(v: Node) -> bool:
	var m = v.get("crew_v58")
	if m == null or m._crew_of(v) == null:
		return false
	m._yield(v)
	return true


static func yield_to_player(v: Node) -> void:
	if control_no_yield:
		return
	var m = v.get("crew_v58")
	if m != null:
		m._yield(v)


## The soldier rides a seat now.
static func riding(s) -> bool:
	return s is Node and (s as Node).has_meta("crew_ride_v58")


static func ride_of(s: Node) -> Dictionary:
	return s.get_meta("crew_ride_v58") if s.has_meta("crew_ride_v58") else {}


## brain._decide: true = the crew logic decided this think (walking to the seat, or riding).
static func brain_decide(b, now: float) -> bool:
	var s: Node = b.s
	if riding(s):
		if b.state != "CREW":
			b._set_state("CREW")
		b.moving = false
		b.order_pending = false
		return true
	if not s.has_meta("crew_job_v58"):
		return _squad().brain_decide(b, now)   # V58 SQUAD (squad_v58): a squad Marine on foot follows or guards (false = the brain's own decision, as before)
	var m = of(b.d)
	if m == null:
		return false
	return m._decide_boarding(b, now)


## brain._act: true = riding as driver or gunner (no legs, no rifle); a passenger fires his own gun (false).
## V58 REQVAR: the seats whose rider fires his own rifle (the Warthog variants' troop benches ride like a passenger)
static func rifle_seat(role: String) -> bool:
	return role == "passenger" or role.begins_with("troop")


static func brain_act(b, _dt: float, _now: float) -> bool:
	var s: Node = b.s
	if not riding(s):
		return false
	var r: Dictionary = ride_of(s)
	s.move_goal = Vector3.ZERO
	s.speed_cmd = 0.0
	s.aim_valid = false
	s.trigger = false
	s.charge_wanted = false
	if rifle_seat(String(r.get("role", ""))):   # V58 REQVAR: was == "passenger"
		b.moving = false
		b._act_look_aim(_dt, _now)     # as brain._act does after the same three resets
		load("res://fps/v66/doorgun/doorgun.gd").ai_tick(b, r, _dt)   # J-115 DOORGUN (doorgun_v66, #36): a door gunner fires the door gun, not his rifle; a no-op with the switch off
		return true
	s.aim_valid = false
	s.trigger = false
	s.charge_wanted = false
	return true


## brain._can_see for a target who rides a vehicle: seen when the ray meets nothing or meets that vehicle's hull first.
static func sees_crew(dir: Node, eye: Vector3, e: Node) -> bool:
	var v: Node3D = ride_of(e).get("veh")
	if v == null or not is_instance_valid(v):
		return dir.los(eye, e.chest_pos())
	dir.stats.los_rays += 1
	for p in [e.chest_pos(), e.head_pos()]:
		var q := PhysicsRayQueryParameters3D.create(eye, p, dir.MASK_LOS)
		var h: Dictionary = dir.get_world_3d().direct_space_state.intersect_ray(q)
		if h.is_empty() or h.collider == v:
			return true
	return false


## soldier.tick while riding (instead of the motion step): the body sits on the seat.
static func ride_tick(s: Node, _dt: float) -> void:
	_place(s, false)
	s.velocity = Vector3.ZERO
	s.speed_now = 0.0


## soldier._process while riding (instead of motion.render): placed from the vehicle's drawn (interpolated) pose, model at rest, posed seated / standing.
static func ride_render(s: Node) -> void:
	_place(s, true)


static func _place(s: Node, drawn: bool) -> void:
	var r: Dictionary = ride_of(s)
	var v: Node3D = r.get("veh")
	if v == null or not is_instance_valid(v):
		return
	var vx: Transform3D = v.get_global_transform_interpolated() if drawn else v.global_transform
	if drawn:   # V67 RIDER77 v2 (rider77_v67, CREW77): in the vehicle the player sits in, the drawn seat, not the physics pose (off: unchanged)
		vx = load("res://fps/v67/rider77/rider77.gd").drawn_veh(v, vx)
	var seat: Vector3 = r.get("seat", Vector3.ZERO)
	var drop: float = float(r.get("drop", 0.0))
	var xf := Transform3D(vx.basis.orthonormalized(), vx * (seat + Vector3(0.0, -drop, 0.0)))
	if TurretBodyV61.on() and String(r.get("role", "")) == "gunner":   # V61 VEH (turretbody_v61, P60-5): a Marine at the turret turns with it
		var loc: Transform3D = TurretBodyV61.crew_local(v, "gunner", seat, drop)
		xf = Transform3D(vx.basis.orthonormalized() * loc.basis, vx * loc.origin)
	if drawn: # V63 DETERM (ridedraw_v63): a drawn frame moves only the drawn body to the vehicle's drawn seat; the soldier's sim body stays where ride_tick put it
		var mdl0: Node3D = s.get("model")   # V63 DETERM
		if mdl0 != null:   # V63 DETERM
			mdl0.global_transform = xf * Transform3D(Basis(Vector3.UP, PI) * Basis.from_scale(mdl0.scale), Vector3.ZERO)   # V63 DETERM
		return   # V63 DETERM
	(s as Node3D).global_transform = xf
	var mdl: Node3D = s.get("model")
	if mdl != null:
		mdl.position = Vector3.ZERO
		mdl.rotation = Vector3(0.0, PI, 0.0)


## The AI driver's keys for this vehicle (the rover's and vehicle_v58's tick ask; idempotent within a tick).
func drive_cmd(v: Node, cmd: Dictionary) -> Dictionary:
	var c = _crew_of(v)
	if c == null:
		return cmd
	if _player_holds(v) and not (c.seats as Dictionary).has("driver"):   # V58 VEHEXIT: the driver's seat is the player's (or empty): his keys drive
		return cmd
	return c.cmd


## Where the AI crew wants the vehicle's main gun pointed (vehicle_v58's tick asks while crewed); Vector3.ZERO = no target (the turret holds).
func aim_point_for(v: Node) -> Vector3:
	var c = _crew_of(v)
	if c == null:
		return Vector3.ZERO
	return c.aim


# ---- the manager ----------------------------------------------------------------------------------------------------------------------------------------

func _game():
	return d.game if d != null else null


func _crew_of(v: Node):
	for c in crews:
		if c.veh == v:
			return c
	return null


## Every vehicle a crew could take: the Warthog (the rover, id "rover") and the V58 vehicles by actor id.
func vehicles() -> Dictionary:
	var out := {}
	var g = _game()
	if g == null:
		return out
	if g.get("rover") != null and is_instance_valid(g.rover) and not VehDmg.wrecked(g.rover):   # V58 VEHDMG: not a wreck
		out["rover"] = g.rover
	for v in g.ground_vehicles() if g.has_method("ground_vehicles") else []:
		if v != null and is_instance_valid(v) and bool(v.drivable) and not v.has_meta("req_v58"):   # V58 REQ1: a requisitioned vehicle is not one of the hangar's crew vehicles (the ids would collide with the parked ones)
			out[String(v.actor_id)] = v
	return out


## A seat's place in the vehicle's frame and its boarding point: {seat, board} (vehicle-local), or {} when the vehicle has no such seat.
func seat_info(v: Node, role: String) -> Dictionary:
	if SeatDoor.on() and String(v.get("kind")) == "TURRET":   # V59 SEATDOOR (R-P58-S3): a gunnery chair is a seat for any body: one seat, "gunner"
		return {"seat": SeatDoor.turret_seat(v), "board": v.board_anchor} if role == "gunner" else {}   # V59 SEATDOOR
	var sq_si: Dictionary = _squad().seat_info(v, role)   # V58 SQUAD (squad_seats_v58): a dropship passenger seat from data/v58/squad.json
	if not sq_si.is_empty():   # V58 SQUAD
		return sq_si   # V58 SQUAD
	if v.get("hog") != null and v.hog != null: # V58 REQVAR: a variant's own seat table (the model's SEAT_* nodes)
		if (v.hog.seat_table as Dictionary).has(role):
			return {"seat": v.hog.seat_table[role].seat, "board": v.hog.seat_table[role].board}
		return {}
	if v.get("seats") != null and not (v.seats as Array).is_empty():
		for st in v.seats:
			if String(st.role) == role or String(st.id) == role:
				return {"seat": st.seat, "board": st.get("npc_board_v66", (st.boards as Array)[0]), "id": String(st.id)}   # ELEPHANTFIX (insideboard_v66): a Marine is seated from the seat's own Marine door (the ramp's foot) when it has one
		return {}
	if role == "driver":
		return {"seat": v.seat_anchor.position, "board": v.board_anchor}
	return {}


func _new_crew(v: Node, vid: String, team: String, plan: Array) -> Dictionary:
	var c := {"veh": v, "vid": vid, "team": team, "seats": {}, "plan": plan, "cmd": {}, "aim": Vector3.ZERO, "fire_cd": 0.0, "think_t": 0.0, "path": PackedVector3Array(),
		"path_i": 0, "stuck_t": 0.0, "rev_until": -1.0, "rev_dir": 1.0, "hull": float((cv("hull", {}) as Dictionary).get(Crew76V67.key(v, vid, cv("hull", {})), 600.0)), "wreck": false, "goal": Vector3.INF,   # V67 CREW76
		"last_pos": (v as Node3D).global_position, "jobs": {}}
	crews.append(c)
	return c


## The UNSC crews: one small squad per vehicle in values.crew.unsc, spawned beside it, each soldier given his seat.
func spawn_crews(ignore_player := false) -> Array:
	var made: Array = []
	if d == null:
		return made
	active = true
	var vs := vehicles()
	var k := 0
	for row in cv("unsc", []):
		var vid := String(row.vehicle)
		if not vs.has(vid):
			continue
		var v: Node3D = vs[vid]
		if v.occupied or _crew_of(v) != null:
			continue
		var gp = _game()
		if not ignore_player and gp != null and gp.player != null and gp.player.global_position.distance_to(v.global_position) < float(cv("leave_near_player_m", 25.0)):
			continue     # a vehicle the player is standing by is left for him
		var c := _new_crew(v, vid, "unsc", row.seats)
		var sq := "crew_" + vid
		var first := true
		for role in row.seats:
			var si := seat_info(v, String(role))
			if si.is_empty():
				continue
			var bp: Vector3 = v.to_global(si.board)
			var out: Vector3 = (bp - v.global_position)
			out.y = 0.0
			out = out.normalized() if out.length() > 0.1 else Vector3.RIGHT
			var pos: Vector3 = bp + out * 3.0 + Vector3(0.0, 0.0, 1.2 * float(k % 2))
			pos = d.nav.nearest_free(pos) if d.nav != null and d.nav.built else pos
			var yaw := atan2(out.x, out.z)
			var s: Node = d.spawn("unsc_marine", "assault_rifle", Vector3(pos.x, 0.05, pos.z), yaw, sq, first)
			first = false
			k += 1
			if s == null:
				continue
			s.brain.post = Vector3(pos.x, 0.0, pos.z)
			_assign(c, s, String(role))
			made.append(s)
		stats.crews_spawned = int(stats.crews_spawned) + 1
	return made


func _assign(c: Dictionary, s: Node, role: String) -> void:
	if SeatDoor.on() and SeatDoor.may_sit(s, c.veh, role) != "":   # V59 SEATDOOR (R-P58-S3): the NPC's decision asks the same rule as the player's prompt: no walk to a seat this body may not take
		SeatDoor._refuse(_game(), s, c.veh, role, SeatDoor.may_sit(s, c.veh, role))   # V59 SEATDOOR
		return   # V59 SEATDOOR
	s.set_meta("crew_job_v58", {"veh": c.veh, "role": role, "since": d.clock})
	(c.jobs as Dictionary)[role] = s


## brain._decide while the soldier has a seat to go to: walk there (the brain's own move), board on arrival; give up after board_give_up_s.
func _decide_boarding(b, now: float) -> bool:
	var s: Node = b.s
	var job: Dictionary = s.get_meta("crew_job_v58")
	var v: Node3D = job.get("veh")
	var c = _crew_of(v) if v != null and is_instance_valid(v) else null
	if c == null or c.wreck or (v.occupied and v.get("crew_v58") == null and not _squad().is_member(s) and not load("res://fps/v68/pt66/pt66.gd").board_keep(v, s, job)):   # V58 SQUAD: a squad Marine walks on to a seat in the vehicle the player holds   # V68 PT66 (tacpilot_v68): ...and a troop seat of a dropship the player flies
		_drop_job(s, c)
		return false
	if now - float(job.since) > float(cv("board_give_up_s", 30.0)):
		_drop_job(s, c)
		return false
	var si := seat_info(v, String(job.role))
	if si.is_empty():
		_drop_job(s, c)
		return false
	var bp: Vector3 = v.to_global(si.board)
	var flat := Vector3(bp.x - s.global_position.x, 0.0, bp.z - s.global_position.z)
	if flat.length() <= float(cv("board_reach_m", 2.4)) or (not b.moving and flat.length() <= float(cv("board_reach_m", 2.4)) + 2.5):     # the walking grid's free cell nearest the point may be a little off it
		if control_no_board or not load("res://fps/v66/craftw1/loader.gd").can_board(v):   # V66 CRAFTW1 (craftw1_seats_v66): a package craft seats troops only while parked; true for every other vehicle
			b.moving = false
			return true
		_board(c, s, String(job.role), si)
		return true
	if not b.moving or b.move_reason != "board" or (b.legs.size() > 0 and (b.legs[b.legs.size() - 1] as Vector3).distance_to(Vector3(bp.x, 0.0, bp.z)) > 2.0):
		if b.state != "ADVANCE":
			b._set_state("ADVANCE")
		b._move_to(Vector3(bp.x, 0.0, bp.z), "run", "board", false)
	return true


func _drop_job(s: Node, c) -> void:
	if s.has_meta("crew_job_v58"):
		var role := String(s.get_meta("crew_job_v58").role)
		s.remove_meta("crew_job_v58")
		if c != null and (c.jobs as Dictionary).get(role) == s:
			(c.jobs as Dictionary).erase(role)


func _board(c: Dictionary, s: Node, role: String, si: Dictionary) -> void:
	if SeatDoor.on() and not SeatDoor.inside(s):   # V59 SEATDOOR: every caller goes through the door (the rule, the tally); it calls back here for the mechanics
		SeatDoor.enter(_game(), s, c.veh, role, {"mgr": self, "crew": c, "si": si})   # V59 SEATDOOR
		return   # V59 SEATDOOR
	var v: Node3D = c.veh
	_drop_job(s, c)
	if (c.seats as Dictionary).has(role):
		return
	if _squad().door_refuses(s):   # V58 SQUAD: gauge control only (SQUADBOARD "refused"): the seat door turns a squad Marine away
		return   # V58 SQUAD
	if v.occupied and _squad().is_member(s) and v.get("crew_v58") == null:   # V58 SQUAD: a follower sits in the vehicle the player holds: it carries the crew (his exit must not free it under the rider)
		v.set("crew_v58", self)   # V58 SQUAD
		if not touched.has(v):   # V58 SQUAD
			touched.append(v)   # V58 SQUAD
	if not v.occupied:
		if v.get("hog") != null and v.hog != null:
			v.hog.candidate = "driver"     # the vehicle's own role is the driver's whoever sits first (a passenger first must not park it)
		elif v.get("candidate") != null:
			var dsi := seat_info(v, "driver")
			v.candidate = String(dsi.get("id", "driver"))
			if not dsi.is_empty():
				v.seat_anchor.position = dsi.seat
		v.set("coast_v58", false)
		v.occupied = true
		v.crew_v58 = self
		if not touched.has(v):
			touched.append(v)
	(c.seats as Dictionary)[role] = s
	var hips: Node3D = s.parts.get("Hips") if s.get("parts") != null else null
	var hips_h: float = hips.position.y if hips != null else 0.95
	var pose := "stand" if role == "gunner" else "seated"
	if String(v.get("kind")) == "TURRET":   # V59 SEATDOOR: a gunnery chair's gunner sits (only the door seats a body there)
		pose = "seated"   # V59 SEATDOOR
	s.set_meta("crew_ride_v58", {"veh": v, "role": role, "seat": si.seat, "drop": hips_h if pose == "seated" else 0.0})
	s.brain.moving = false
	s.brain.legs.clear()
	s.brain._set_state("CREW")
	if s.capsule != null:
		s.capsule.disabled = true
	SeatV58.pose_figure(s.model, pose)
	_hide_gun(s, not rifle_seat(role))   # V58 REQVAR: was role != "passenger"
	Crew76V67.on_board(v, s, role)   # V67 CREW76: the Bighorn's hatch seat: he rides inside (body hidden)
	_place(s, false)
	stats.boarded = int(stats.boarded) + 1
	d.emit(s.id, "control", {"event": "crew_board", "vehicle": c.vid, "role": role})
	if _squad().is_member(s) and _squad().of(d) != null:   # V58 SQUAD: counted and printed by the squad
		_squad().of(d).on_boarded(s, v, role)   # V58 SQUAD


func _hide_gun(s: Node, hide: bool) -> void:
	var gn = s.get("gun_node")
	if gn != null and is_instance_valid(gn):
		(gn as Node3D).visible = not hide


## A crew soldier leaves his seat: set down on the floor at the seat's boarding point (or where he is), legs back to the motion layer.
func _unseat(c: Dictionary, role: String, reason: String) -> void:
	var s: Node = (c.seats as Dictionary).get(role)
	if SeatDoor.on() and s != null and is_instance_valid(s) and not SeatDoor.inside(s):   # V59 SEATDOOR: every exit goes through the door (swap, yield, dead, blast, squad exit); it calls back here
		SeatDoor.exit(_game(), s, reason, {"mgr": self, "crew": c, "role": role})   # V59 SEATDOOR
		return   # V59 SEATDOOR
	(c.seats as Dictionary).erase(role)
	if s == null or not is_instance_valid(s):
		return
	s.remove_meta("crew_ride_v58")
	Crew76V67.on_unseat(s)   # V67 CREW76: shown again by the door
	var v: Node3D = c.veh
	var si := seat_info(v, role)
	var p: Vector3 = v.to_global(si.board) if not si.is_empty() else s.global_position
	if d.nav != null and d.nav.built:
		p = d.nav.nearest_free(p)
	var floor_y_v58 := 0.05
	var space_v58 := (v as Node3D).get_world_3d().direct_space_state
	var hit_v58 := Recovery.ray(space_v58, Vector3(p.x, v.global_position.y + 1.5, p.z), Vector3(p.x, v.global_position.y - 40.0, p.z), 1, [v.get_rid()])
	if not hit_v58.is_empty():
		floor_y_v58 = float((hit_v58.position as Vector3).y) + 0.05
	(s as Node3D).global_transform = Transform3D(Basis(Vector3.UP, v.rotation.y), Vector3(p.x, floor_y_v58, p.z))
	if s.capsule != null:
		s.capsule.disabled = false
	_hide_gun(s, false)
	if s.alive and s.brain != null:
		s.brain._set_state("IDLE")
		s.brain.post = Vector3(p.x, 0.0, p.z)
	load("res://fps/v69/bayexit/bayexit.gd").after_unseat(v, s, si.get("seat") if not si.is_empty() else null)   # V69 BAYEXIT (bayexit_v69): out of a resting walk-in craft the Marine stands in the bay aisle and walks out the back ramp
	d.emit(s.id, "control", {"event": "crew_leave", "vehicle": c.vid, "role": role, "reason": reason})


func _release_vehicle(c: Dictionary, coast: bool) -> void:
	var v: Node3D = c.veh
	if v != null and is_instance_valid(v) and v.get("crew_v58") == self:
		v.crew_v58 = null
		if not _player_holds(v):   # V58 VEHEXIT: the last crewman gone while the player sits in another seat: the vehicle stays occupied (by him)
			v.occupied = false
		if coast:
			v.set("coast_v58", true)
			v.set_meta("coast_low_v58", 0)


func _player_holds(v: Node) -> bool:
	var g = _game()
	return g != null and g.get("possession") != null and g.possession.seat == v


## V58 VEHEXIT: the seat nearest the player (an occupied vehicle does not refresh its own candidate, so it is lifted for the call), as the crew's seat key.
func _pick_seat(v: Node) -> String:
	if String(v.get("kind")) == "TURRET":   # V59 SEATDOOR: a manned gunnery chair has one seat (the Marine in it gives it up to the player, like a one-man crew)
		return "gunner"   # V59 SEATDOOR
	var was: bool = v.occupied
	v.occupied = false
	if v.get("hog") != null and v.hog != null:
		v.hog.refresh_candidate()
	elif v.has_method("refresh_candidate"):
		v.refresh_candidate()
	v.occupied = was
	if v.get("hog") != null and v.hog != null:
		return String(v.hog.candidate)
	if v.has_method("seat_role"):
		return String(v.seat_role(String(v.candidate)))
	return "driver"


## Only the crewman in the seat the player takes gets out. True = the rest of the crew stays aboard (the player is set in his seat by the caller); false = nobody is left
## (the old full yield: the vehicle is released and stopped, the player boards it as an empty vehicle).
func _swap_out(v: Node, role: String) -> bool:
	var c = _crew_of(v)
	if c == null:
		return false
	if control_no_yield:   # CREWYIELD control "noyield": the crew keeps every seat (the player is refused)
		return false
	if SeatV58.control_evict_all:   # gauge control: VEHCREW's yield, everyone out
		_yield(v)
		return false
	var seats: Dictionary = c.seats
	var others := 0
	for k in seats.keys():
		if k != role:
			others += 1
	if others == 0:
		_yield(v)
		return false
	if seats.has(role):
		_unseat(c, role, "swap")
		stats.yielded = int(stats.yielded) + 1
	if (c.jobs as Dictionary).has(role):
		_drop_job((c.jobs as Dictionary)[role], c)
	return true


## The AI holds the driver's seat.
func ai_drives(v: Node) -> bool:
	var c = _crew_of(v)
	return c != null and (c.seats as Dictionary).has("driver")


## Crew still aboard (any seat).
func ai_aboard(v: Node) -> bool:
	var c = _crew_of(v)
	return c != null and not (c.seats as Dictionary).is_empty()


## The player sits in this vehicle's driver seat (the AI crew, if any, are passengers or gunners).
func player_drives(v: Node) -> bool:
	if not _player_holds(v):
		return false
	var role: String = String(v.hog.role) if v.get("hog") != null and v.hog != null else String(v.get("role")) if v.get("role") != null else "driver"
	return role == "driver"


## The player pressed E at a crewed vehicle: everyone gets out and gives him the seat; the crew does not take it back (the job is dropped).
func _yield(v: Node) -> void:
	var c = _crew_of(v)
	if c == null:
		return
	for role in (c.seats as Dictionary).keys():
		_unseat(c, role, "yield")
	_release_vehicle(c, false)
	if v.has_method("stop"):
		v.stop()
	stats.yielded = int(stats.yielded) + 1
	crews.erase(c)


func clear(reset_vehicles: bool) -> void:
	for c in crews:
		for role in (c.seats as Dictionary).keys():
			var s: Node = (c.seats as Dictionary)[role]
			if s != null and is_instance_valid(s):
				s.remove_meta("crew_ride_v58")
				SeatDoor.forget(s)   # V59 SEATDOOR: a scenario reset, not an exit (the door's audit forgets him)
		_release_vehicle(c, false)
	if reset_vehicles and _game() != null:
		VehDmg.repair_all(_game())   # V58 VEHDMG: a scenario reset brings wrecks and damage back whole
		for v in touched:
			if v != null and is_instance_valid(v):
				v.set("coast_v58", false)
				if not v.safe_reset(_game().player):
					v.stop()
	touched.clear()
	crews.clear()
	tracks.clear()
	_track_t = 0.0
	for k in stats:
		stats[k] = 0.0 if k in ["rides_s", "driven_m"] else 0
	auto_done = false
	active = false


# ---- the tick (director.step, after the soldiers) -------------------------------------------------------------------------------------------------------

func tick(dt: float) -> void:
	if auto and not auto_done:
		for s in d.soldiers:
			if s.alive and s.team == "cov" and s.role != "dummy" and s.brain != null and s.brain.state == "DISEMBARK":     # off a landed Spirit (not a soldier a gauge put on the deck)
				auto_done = true
				spawn_crews()
				break
	if not active and not _squad_crews():   # V58 SQUAD: squad riders are looked after (the dead leave their seats, the gun) before any hangar crew spawns
		return
	if active: # V58 SQUAD: + active (unchanged when the hangar crews are in play; no Covenant takes a Ghost because a follower rides)
		_cov_take()
	_track_t += dt
	var rec: bool = _track_t >= 0.5
	if rec:
		_track_t = 0.0
	for i in range(crews.size() - 1, -1, -1):
		var c: Dictionary = crews[i]
		var v: Node3D = c.veh
		if v == null or not is_instance_valid(v):
			crews.remove_at(i)
			continue
		# the dead leave their seats
		for role in (c.seats as Dictionary).keys():
			var s: Node = (c.seats as Dictionary)[role]
			if s == null or not is_instance_valid(s) or not s.alive:
				_unseat(c, role, "dead")
		if (c.seats as Dictionary).is_empty():
			if v.get("crew_v58") == self:
				_release_vehicle(c, true)
			if (c.jobs as Dictionary).is_empty():
				crews.remove_at(i)
			continue
		stats.rides_s = float(stats.rides_s) + dt
		var moved: float = v.global_position.distance_to(c.last_pos)
		if moved < 5.0:
			stats.driven_m = float(stats.driven_m) + moved
		c.last_pos = v.global_position
		c.think_t = float(c.think_t) - dt
		if float(c.think_t) <= 0.0:
			c.think_t = SimLodV65.crew_think(self, c, float(cv("think_s", 0.25)))   # V65 LOD (simlod_v65; off = float(cv("think_s", 0.25)))
			_think(c)
		_steer(c, dt)
		_gun(c, dt)
		if rec:
			var drv: Node = (c.seats as Dictionary).get("driver")
			tracks.append({"t": d.clock, "vid": c.vid, "team": c.team, "p": v.global_position, "yaw": v.rotation.y, "driver": drv.id if drv != null else -1,
				"goal": c.goal})


func _squad_crews() -> bool:   # V58 SQUAD: any crew made for squad riders
	for c in crews:   # V58 SQUAD
		if bool(c.get("squad", false)):   # V58 SQUAD
			return true   # V58 SQUAD
	return false   # V58 SQUAD


## The crew's target: the gunner's, else the driver's, else anyone aboard: {pos, id} from the soldier's own beliefs (never the true position).
func _target(c: Dictionary) -> Dictionary:
	for role in ["gunner", "driver", "passenger"]:
		var s: Node = (c.seats as Dictionary).get(role)
		if s == null or s.brain == null or int(s.brain.target_id) == -1:
			continue
		var b = s.brain
		if not b.beliefs.has(b.target_id):
			continue
		return {"pos": b.target_belief_pos(), "id": int(b.target_id), "los": bool(b.target_los), "by": s}
	return {}


## Where the vehicle goes: to a standoff distance from its target, else to the objective (UNSC: the hold point; Covenant: their squad's goal or the hold point).
func _think(c: Dictionary) -> void:
	TankFollow.settle(self, c)   # V68 TANKFOLLOW: an order whose point is closed on the grid counts as reached at the path's end (off: nothing)
	var v: Node3D = c.veh
	var tg := _target(c)
	if not tg.is_empty() and load("res://fps/v68/aaridge/ride.gd").presses_on(c):   # V68 AARIDGE ride-in: a loaded Millipede drives on to its drop point; its gun still works the target (off: false)
		tg = {}
	var goal := Vector3.INF
	var stand: float = float(cv("standoff_m", 22.0))
	if not tg.is_empty():
		var tp: Vector3 = tg.pos
		var off := Vector3(v.global_position.x - tp.x, 0.0, v.global_position.z - tp.z)
		var dist := off.length()
		if dist > stand:
			goal = tp + off.normalized() * stand
		elif dist < float(cv("too_close_m", 9.0)):
			goal = tp + off.normalized() * stand
		else:
			goal = Vector3.INF      # in the band: hold and shoot
	else:
		goal = _objective(c)
	var dcls_v66: String = load("res://fps/v66/desert/hooks.gd").vehicle_class(d.nav, String(c.vid))   # DESERTMAP (desnav_v66): "" off the desert
	if dcls_v66 == "" and NpcDoorsV59.on() and NpcDoorsV59.think(self, c, goal):   # V59 NPCDOORS: the vehicle's own route plan (doors open for it, its width counts, no route = it stops); soldiers never come here  # DESERTMAP: no hangar doors on the desert
		return   # V59 NPCDOORS
	if goal != Vector3.INF and d.nav != null and d.nav.built:
		goal = d.nav.nearest_free(goal) if dcls_v66 == "" else d.nav.nearest_free_cls(goal, dcls_v66)
	if goal != Vector3.INF and (c.goal == Vector3.INF or (c.goal as Vector3).distance_to(goal) > 4.0 or (c.path as PackedVector3Array).is_empty()):
		c.goal = goal
		if dcls_v66 != "":   # DESERTMAP: the vehicle plans on its own mover type's grid (slope and room for its size)
			c.path = d.nav.find_path_cls(v.global_position, goal, dcls_v66)
		else:
			c.path = d.nav.find_path(v.global_position, goal) if d.nav != null and d.nav.built else PackedVector3Array([goal])
		c.path_i = 0
	elif goal == Vector3.INF:
		c.goal = Vector3.INF
		c.path = PackedVector3Array()


## V58 REQVAR: the crew's standing orders (CrewV58.go_to): drive to each point in turn (a point is reached within arrive_m + 2), then the usual objective. A target still wins in _think.
func _objective(c: Dictionary) -> Vector3:
	if c.has("follow_v61"):   # V61 LOOK2 (carpool_v61): a car-pool crew drives at the player's slot (INF = near enough: hold); the order list's pop-then-hold-point would swing it away each time it arrived
		return c["follow_v61"]
	var orders: Array = c.get("orders", [])
	var vo: Node3D = c.veh
	while not orders.is_empty() and Vector2((orders[0] as Vector3).x - vo.global_position.x, (orders[0] as Vector3).z - vo.global_position.z).length() < float(cv("arrive_m", 6.0)) + 2.0:
		orders.pop_front()
		c["orders_done"] = int(c.get("orders_done", 0)) + 1
	if not orders.is_empty():
		return orders[0]
	if c.team == "unsc":
		if ObjV58.hold_on() and ObjV58.is_spirit(_game()):
			var p := ObjV58.point()
			var v: Node3D = c.veh
			var off := Vector3(v.global_position.x - p.x, 0.0, v.global_position.z - p.z)
			var r: float = ObjV58.radius() + 8.0
			return p + (off.normalized() if off.length() > 0.5 else Vector3.LEFT) * r     # park at the edge of the hill, not on it
		return Vector3.INF
	var drv: Node = (c.seats as Dictionary).get("driver")
	if drv != null and drv.brain != null and drv.brain.squad != null and drv.brain.squad.goal != Vector3.INF:
		return drv.brain.squad.goal
	return ObjV58.point() if ObjV58.hold_on() else Vector3.INF


## The driver's keys from the path: steer at the next waypoint, throttle when roughly facing it, brake at the end, reverse out when stuck.
func _steer(c: Dictionary, dt: float) -> void:
	var v: Node3D = c.veh
	var drv: Node = (c.seats as Dictionary).get("driver")
	var cmd := {"move": Vector2.ZERO, "rise": true}
	if drv == null:
		c.cmd = cmd
		return
	var path: PackedVector3Array = c.path
	var speed: float = v.linear_velocity.length()
	var fwd3: Vector3 = -v.global_basis.z
	var fwd := Vector2(fwd3.x, fwd3.z).normalized()
	var now: float = d.clock
	if now < float(c.rev_until):
		cmd = {"move": Vector2(float(c.rev_dir), 1.0), "rise": false}
		c.cmd = cmd
		return
	var tg := _target(c)
	if path.is_empty() or int(c.path_i) >= path.size():
		# holding: turn to face the target (fixed guns, and so the gunner's arc is easy), else stop
		if not tg.is_empty() and Crew76V67.key(c.veh, String(c.vid), cv("face_target", ["ghost", "mongoose"])) in (cv("face_target", ["ghost", "mongoose"]) as Array):   # V58 REQVAR: the list is data (the Gungoose's guns are fixed too)   # V67 CREW76
			var to2 := Vector2(tg.pos.x - v.global_position.x, tg.pos.z - v.global_position.z)
			var ang := fwd.angle_to(to2.normalized()) if to2.length() > 0.5 else 0.0
			if absf(ang) > 0.15:
				cmd = {"move": Vector2(clampf(ang * 1.5, -1.0, 1.0), -0.35), "rise": false}
		c.cmd = cmd
		c.stuck_t = 0.0
		return
	var i: int = c.path_i
	var reach_v68: float = load("res://fps/v68/aaridge/ride.gd").reach(c, v, speed, 4.0)   # V68 AARIDGE ride-in: a slow-turning hull counts a waypoint reached inside its turning circle (off: 4.0)
	while i < path.size() - 1 and Vector2(path[i].x - v.global_position.x, path[i].z - v.global_position.z).length() < reach_v68:
		i += 1
	i = TankFollow.watch(c, path, i, v, dt)   # V68 TANKFOLLOW: a waypoint not closed on in orbit_s is passed (off: i)
	c.path_i = i
	var wp: Vector3 = path[i]
	var to := Vector2(wp.x - v.global_position.x, wp.z - v.global_position.z)
	var dist := to.length()
	if i == path.size() - 1 and dist < float(cv("arrive_m", 6.0)):
		c.path_i = path.size()
		c.cmd = cmd
		return
	var ang2: float = fwd.angle_to(to.normalized())     # positive = the waypoint is clockwise of the nose (to the right, seen from above with z down the screen)
	var mn_v67 := MoveNoise.vehicle(String(c.vid), now, dist, i == path.size() - 1) if MoveNoise.on() else Vector3(0.0, 1.0, 1.0)   # V67S4b NOISE (movenoise_v67): wander, overcorrect, surge
	ang2 += mn_v67.x   # V67S4b NOISE (off: + 0)
	var steer: float = clampf(ang2 * 1.8 * mn_v67.y, -1.0, 1.0)   # V67S4b NOISE (off: x 1)
	var thr: float = 0.85 if absf(ang2) < 0.5 else 0.5 if absf(ang2) < 1.4 else 0.3
	if i == path.size() - 1 and dist < 14.0:
		thr = minf(thr, 0.4)
	if MoveNoise.on():   # V67S4b NOISE: the throttle surges and lifts (the door limiter below keeps the last word)
		thr = clampf(thr * mn_v67.z, 0.25, 1.0)
	if NpcDoorsV59.on():   # V59 NPCDOORS: slow down for a door the hull is not lined up on
		thr = NpcDoorsV59.limit_throttle(self, c, thr, speed)   # V59 NPCDOORS
	var tf_piv: bool = TankFollow.pivot(self, c, v, ang2, dist, speed, dt)   # V68 TANKFOLLOW: waypoint inside the turning circle: brake and turn on the spot (off: false)
	if tf_piv:   # V68 TANKFOLLOW
		thr = 0.0   # V68 TANKFOLLOW
		steer = signf(ang2)   # V68 TANKFOLLOW: full lock toward the waypoint
	cmd = {"move": Vector2(steer, -thr), "rise": tf_piv}   # V68 TANKFOLLOW: rise = the hover brake while pivoting (off: false)
	# stuck: throttle up and hardly moving
	if speed < 0.8 and not tf_piv:   # V68 TANKFOLLOW: no reverse-out while pivoting (off: tf_piv false)
		c.stuck_t = float(c.stuck_t) + dt
		if float(c.stuck_t) > float(cv("stuck_s", 1.6)):
			c.stuck_t = 0.0
			c.rev_until = now + float(cv("reverse_s", 1.4))
			c.rev_dir = -signf(steer) if absf(steer) > 0.05 else (1.0 if drv.rng.randf() < 0.5 else -1.0)
	else:
		c.stuck_t = 0.0
	c.cmd = cmd


## The gun: the crew's target, from the gun's muzzle, when the gun points at it (inside fire_cone_deg); credited to the soldier who works it.
func _gun(c: Dictionary, dt: float) -> void:
	c.fire_cd = maxf(0.0, float(c.fire_cd) - dt)
	if control_no_gun:
		return
	load("res://fps/v68/crewfix/tankgunner.gd").ai_gun(self, c, dt)   # V68 CREWFIX (tankgunner_v68): a Marine in the gunner seat works the MG (off: returns at once)
	var gdef: Dictionary = ShellV61.crew_gun(String(c.vid), (cv("guns", {}) as Dictionary).get(Crew76V67.key(c.veh, String(c.vid), cv("guns", {})), {}))   # V61 VEH (wraithaoe_v61): the crewed Wraith's burst is the player's Wraith's   # V67 CREW76
	var kind := String(gdef.get("kind", "none"))
	var v: Node3D = c.veh
	var gunner: Node = (c.seats as Dictionary).get("gunner") if v.get("hog") != null and v.hog != null else (c.seats as Dictionary).get("driver")
	var tg := _target(c)
	c.aim = Vector3.ZERO
	if kind == "none" or gunner == null or tg.is_empty():
		return
	var tgt = d.target_by_id(int(tg.id))
	var aim_at: Vector3 = tg.pos + Vector3(0.0, 1.1, 0.0)
	if tgt != null and d.is_target_alive(tgt) and bool(tg.los):
		aim_at = tgt.chest_pos()
	if LightBolt.crew_takes(String(c.vid), gdef):   # J-80: a 100 m/s bolt needs lead: aim where the target will be when the bolt gets there
		aim_at = LightBolt.lead_for(c, int(tg.id), v.global_position, LightBolt.BoltSpeed.body_velocity(v), aim_at, dt)
	c.aim = aim_at
	var muzzle := _muzzle(c, aim_at, dt)
	if muzzle.is_empty():
		return
	var from: Vector3 = muzzle.pos
	var bore: Vector3 = muzzle.dir
	var want: Vector3 = (aim_at - from).normalized()
	if bore.angle_to(want) > deg_to_rad(float(cv("fire_cone_deg", 6.0))) or not bool(tg.los):
		return
	if from.distance_to(aim_at) > float(cv("range_m", 120.0)):
		return
	if float(c.fire_cd) > 0.0:
		return
	c.fire_cd = 1.0 / maxf(0.05, float(gdef.get("rate", 1.0)) * LightBolt.rate_scale(String(c.vid)))   # J-80 (firerate_r2, OFF)
	_shoot(c, gunner, gdef, from, want)


## The muzzle and its bore now: the Warthog's turret (slewed here toward the aim, as its own gunner code does), the vehicle_v58 gun's muzzle node (the vehicle's tick slews the
## rig to aim_point_for), or the nose for fixed guns.
func _muzzle(c: Dictionary, aim_at: Vector3, dt: float) -> Dictionary:
	var v: Node3D = c.veh
	if v.get("hog") != null and v.hog != null:
		var h = v.hog
		if h.turret == null or h.muzzle == null:
			return {}
		var local: Vector3 = v.to_local(aim_at) - h.gun_pivot   # V58 REQVAR: the model's TURRET for a variant (the PIVOT const for the Warthog)
		var want_yaw: float = atan2(-local.x, -local.z)
		var want_pitch: float = clampf(atan2(local.y, Vector2(local.x, local.z).length()), HogV58.PITCH_MIN, HogV58.PITCH_MAX)
		h.turret_yaw = h.turret_yaw + clampf(wrapf(want_yaw - h.turret_yaw, -PI, PI), -HogV58.YAW_RATE * dt, HogV58.YAW_RATE * dt)
		h.turret_pitch = h.turret_pitch + clampf(want_pitch - h.turret_pitch, -HogV58.PITCH_RATE * dt, HogV58.PITCH_RATE * dt)
		h.turret.rotation.y = h.turret_yaw
		h.pitch_node.rotation.x = h.turret_pitch
		var mx: Transform3D = h.muzzle.global_transform
		return {"pos": mx.origin, "dir": -mx.basis.z.normalized()}
	var mn: Array = v.get("muzzle_nodes") if v.get("muzzle_nodes") != null else []
	if not mn.is_empty():
		var m0: Node3D = mn[0]
		var bore: Vector3 = m0.global_transform.basis.z.normalized()     # Astra's +Z is the bore
		if v.get("turret_node") == null:
			var to: Vector3 = (aim_at - m0.global_position).normalized()
			if bore.dot(to) > cos(float(v.guns.get("cone", 0.05)) if v.get("guns") is Dictionary else 0.05):
				bore = to     # fixed guns converge on the aim inside their narrow cone (as for the player)
		return {"pos": m0.global_position, "dir": bore}
	return {}


func _shoot(c: Dictionary, shooter: Node, gdef: Dictionary, from: Vector3, want: Vector3) -> void:
	var v: Node3D = c.veh
	var spread := deg_to_rad(float(gdef.get("spread_deg", 1.0)))
	var up := Vector3.UP if absf(want.y) < 0.95 else Vector3.RIGHT
	var right: Vector3 = want.cross(up).normalized()
	var u: Vector3 = right.cross(want).normalized()
	var dir: Vector3 = (want + right * tan(shooter.rng.randfn(0.0, spread)) + u * tan(shooter.rng.randfn(0.0, spread * 0.7))).normalized()
	var rng_m: float = float(cv("range_m", 120.0)) * 1.3
	var ex: Array[RID] = [v.get_rid()]
	for s2 in (c.seats as Dictionary).values():
		if s2 != null and is_instance_valid(s2):
			for hb in s2.hitboxes:
				ex.append(hb.get_rid())
	if c.team == "unsc" and _game() != null and _game().player != null:
		ex.append(_game().player.get_rid())
	var q := PhysicsRayQueryParameters3D.create(from, from + dir * rng_m, d.MASK_SHOT | VehFix.shot_mask(), ex)
	var hit: Dictionary = SoldierHits.ray(d.get_world_3d().direct_space_state, q)
	var end: Vector3 = from + dir * rng_m if hit.is_empty() else hit.position
	d.stats.shots += 1
	d.shot_seq += 1
	var sid: int = d.shot_seq
	d.shot_events.append([d.clock, from, c.team, shooter.id])
	if d.shot_events.size() > 80:
		d.shot_events.pop_front()
	stats.vehicle_shots = int(stats.vehicle_shots) + 1
	var plasma := bool(gdef.get("plasma", false))
	d.emit(shooter.id, "shot", {"muzzle": from, "aim": end, "target": -1, "friend_in_line": false, "gun": String(gdef.get("gun", "vehicle")), "shot": sid, "vehicle": c.vid})
	if LightBolt.crew_takes(String(c.vid), gdef):   # J-80 (lightbolt_j80, OFF): the light craft's bolt is a real projectile; it hits when it arrives (_j80_bolt_hit)
		var j80_mask: int = d.MASK_SHOT | VehFix.shot_mask()
		LightBolt.fire(v, from, dir, minf(rng_m, LightBolt.reach_m()), func(a: Vector3, b: Vector3) -> Dictionary: return SoldierHits.ray(d.get_world_3d().direct_space_state, PhysicsRayQueryParameters3D.create(a, b, j80_mask, ex)), Callable(self, "_j80_bolt_hit").bind(c, shooter, gdef, sid))
		return
	d._tracer(from, end, Color(0.55, 1.0, 0.6) if plasma else Color(1.0, 0.82, 0.5))
	if v.has_method("_play_shot"):
		v._play_shot(from)
	elif v.get("hog") != null and v.hog != null:
		v.hog._play_shot(from)
	if hit.is_empty():
		return
	var kills_before: int = int(shooter.kills)
	if String(gdef.get("kind")) == "splash":
		_splash(c, shooter, gdef, hit.position, plasma, sid)
		if v.has_method("_blast_visual"):
			v._blast_visual(hit.position, float(gdef.get("radius", 5.0)))
		elif d.game.fx != null:
			d.game.fx.impact(hit.position, hit.normal, plasma, true)
	else:
		var col: Object = hit.collider
		if col != null and col.has_meta("m02_soldier"):
			stats.vehicle_hits = int(stats.vehicle_hits) + 1
		d._resolve_hit(shooter, hit, float(gdef.get("damage", 10.0)), String(gdef.get("gun", "vehicle")), plasma, sid)
	stats.vehicle_kills = int(stats.vehicle_kills) + maxi(0, int(shooter.kills) - kills_before)


## J-20261128-80: a crewed light craft's bolt (a real projectile: fps/v65/vfx2/lightbolt.gd) has arrived at `hit` (the shot ray's own result).
func _j80_bolt_hit(hit: Dictionary, c: Dictionary, shooter: Node, gdef: Dictionary, sid: int) -> void:
	if shooter == null or not is_instance_valid(shooter):
		return
	var kills_before: int = int(shooter.kills)
	var col: Object = hit.collider
	if col != null and col.has_meta("m02_soldier"):
		stats.vehicle_hits = int(stats.vehicle_hits) + 1
	d._resolve_hit(shooter, hit, float(gdef.get("damage", 10.0)), String(gdef.get("gun", "vehicle")), bool(gdef.get("plasma", false)), sid)
	stats.vehicle_kills = int(stats.vehicle_kills) + maxi(0, int(shooter.kills) - kills_before)


## A shell's burst: every soldier inside the radius takes damage falling off to nothing at the edge (friendly fire on, as for every round); the player too when the
## crew is Covenant; and a crewed enemy vehicle's hull.
func _splash(c: Dictionary, shooter: Node, gdef: Dictionary, at: Vector3, plasma: bool, sid: int) -> void:
	var r: float = float(gdef.get("radius", 5.0))
	var dmg: float = float(gdef.get("damage", 100.0))
	for s2 in d.soldiers:
		if not s2.alive or riding(s2) and ride_of(s2).get("veh") == c.veh:
			continue
		var dd: float = s2.chest_pos().distance_to(at)
		var bwf: float = preload("res://fps/v68/blastwall/blastwall.gd").frac(_game(), at, s2.chest_pos()) if dd < r else 0.0   # V68 BLASTWALL (blastwall_v68): no splash through a wall (off: 1.0)
		if dd < r and bwf > 0.0:
			s2.take_damage(dmg * (1.0 - dd / r) * bwf, "torso", at, shooter.id, String(gdef.get("gun", "vehicle")), sid)
			stats.vehicle_hits = int(stats.vehicle_hits) + 1
	var g = _game()
	if c.team == "cov" and g != null and g.player != null and g.possession.mode == "ON_FOOT":
		var pd: float = (g.player.global_position + Vector3.UP).distance_to(at)
		if pd < r:
			preload("res://fps/v68/blastwall/blastwall.gd").player(g, dmg * (1.0 - pd / r) * preload("res://fps/v68/blastwall/blastwall.gd").frac(g, at, g.player.global_position + Vector3.UP), "Plasma mortar" if plasma else "Shell", at, plasma)   # V68 BLASTWALL (blastwall_v68): wall check + shield first
	if c.team == "cov" and g != null:
		preload("res://fps/combat/damage.gd").splash(g, at, r, func(dj: float, _c: Vector3) -> float: return dmg * (1.0 - dj / r), int(shooter.id))   # Step 6f-6 (RG5-6): LAN joiners' bodies too
	VehDmg.splash(_game(), at, r, dmg, "heavy", {"team": String(c.team), "id": int(shooter.id), "label": String(gdef.get("gun", "Shell"))})
	return


## director._resolve_hit: a round that met the hitbox of a crewman riding a closed vehicle (values.crew.enclosed: the tanks) wears that vehicle's hull pool instead
## (his box pokes out of the hull model; in a tank he is inside it). True = handled.
static func enclosed_hit(dir: Node, victim: Node, damage: float, shooter) -> bool:   # V58 FIXGUNS: `shooter` untyped so the director's player_proxy (a RefCounted, team "unsc", id -1000) passes: the player's round meets the same door (player_hull_v58, C2-01)
	if not riding(victim):
		return false
	var m = of(dir)
	if m == null:
		return false
	var c = m._crew_of(ride_of(victim).get("veh"))
	if c == null or not (cv("enclosed", []) as Array).has(Crew76V67.key(c.veh, String(c.vid), cv("enclosed", []))):   # V67 CREW76
		return false
	if String(ride_of(victim).get("role", "")).begins_with("troop_tread"):   # V61 VEH (treadseat_v61): a Marine on a tread pad sits outside the hull: his own hit box takes the round
		return false
	if shooter != null and String(shooter.get("team")) != String(c.team):
		m._wear(c, damage, shooter)
	return true


## director._resolve_hit: a round that met a crewed vehicle's hull (an enemy's) wears its hull pool. True = it was one.
static func hull_hit(dir: Node, col: Object, damage: float, shooter: Node) -> bool:
	var m = of(dir)
	if m == null or col == null:
		return false
	for c in m.crews:
		if c.veh == col and shooter != null and String(shooter.get("team")) != String(c.team):
			m._wear(c, damage, shooter)
			return true
	return false


func _wear(c: Dictionary, damage: float, shooter) -> void:   # V58 FIXGUNS: untyped, as enclosed_hit
	VehDmg.damage(_game(), c.veh, damage, "small", {"team": String(shooter.team) if shooter != null else "", "id": int(shooter.id) if shooter != null else -1, "label": "Rifle fire"})
	return


## Covenant: the nearest Covenant soldier within cov_take_m of a free Ghost (no job, not riding, not the player's) is given its driver's seat.
func _cov_take() -> void:
	var vs := vehicles()
	for row in (cv("cov", []) as Array) + VehDmg.cov_extra():   # V58 VEHDMG (vehdmg_ai_v58): + the Wraith
		var vid := String(row.vehicle)
		if not vs.has(vid):
			continue
		var v: Node3D = vs[vid]
		if v.occupied or _crew_of(v) != null:
			continue
		var g = _game()
		if g != null and g.player != null and g.possession.mode == "ON_FOOT" and g.player.global_position.distance_to(v.global_position) < 8.0:
			continue
		var best: Node = null
		var bd: float = float(cv("cov_take_m", 30.0))
		for s in d.soldiers:
			if not s.alive or s.team != "cov" or s.role == "dummy" or s.brain == null or riding(s) or s.has_meta("crew_job_v58") or s.brain.state in ["FLEE", "DISEMBARK"]:
				continue
			var dd: float = s.global_position.distance_to(v.global_position)
			if dd < bd:
				bd = dd
				best = s
		if best != null:
			var c := _new_crew(v, vid, "cov", row.seats)
			_assign(c, best, "driver")
			stats.cov_taken = int(stats.cov_taken) + 1
