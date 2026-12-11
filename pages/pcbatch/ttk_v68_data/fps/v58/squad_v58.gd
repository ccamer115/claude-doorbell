## V58 lane SQUAD (wave 17, S-2026-11-06-V58; Costa R-V58-CP6-M9, the lead's picks D-V58-LEAD-W15-21): a Marine squad the player commands. Everything here is fiction (a video game).
## Switches (data/v58/squad.json via fps/v58/loader.gd, env REACH_<NAME>=off|on; all off = the wave-16 base):
##   squad_v58                the machine below, the leader and his marker, E on the leader opens Guard here / Follow me, succession, snapshot/restore
##   squad_spirit_v58 (OFF)   four Marines spawn beside the player in the Spirit of Fire hangar (the Tests row "Squad: Follow and Guard" turns it on)
##   squad_follow_v58         Follow me: trail 3..6 m behind the player, never closer than 1.5 m
##   squad_board_v58          followers board the player's vehicle through the crew seat door (fps/v58/crew_v58.gd _assign -> walk -> _board; out by _unseat)
##   squad_seats_v58          passenger seat rows on the dropships that fly (values.passenger_seats; read by crew_v58.seat_info through seat_info() below)
##   squad_guard_v58          Guard here: free tactical cover points within the radius (the soldiers' own points and reservations), else an open spot
##   squad_crew_priority_v58  a follower never takes a seat a crewing Marine holds or is walking to (R-V58-C-9)
## THE MACHINE: mode idle -> follow | guard (and follow <-> guard; back to idle only when the whole squad is dead), written ONLY by _set_mode(). It describes the
## squad, not who drives it (R-T20-1): the player's menu is one driver of order(); a script or an NPC commander would call the same door.
## Hooks (marked # V58 SQUAD): fps/v58/crew_v58.gd (step, brain_decide, seat_info, _decide_boarding, _board, tick), fps/systems/demo.gd (interaction_prompt,
## interact, apply_input, _physics_process), fps/systems/possession.gd (enter, exit_vehicle, release), fps/actors/dropship/controller.gd (one var: crew_v58).
## Views (Rule 10): the body/FPS hangar only (the soldiers exist only there).
extends Node
const Ctc65 := preload("res://fps/v63/ai/contacts.gd")   # V65 R7WAVE (alarmone_v65): circle ids (contacts.gd CIRCLE_BASE) are skipped where beliefs are read as enemies

const PointerV59 := preload("res://fps/v59/escmenu/pointer.gd")   # V59 ESCMENU (escmenu_v59): the one "UI owns the pointer" call
const V58 := preload("res://fps/v58/loader.gd")
const CrewV58 := preload("res://fps/v58/crew_v58.gd")
const HogV58 := preload("res://fps/v58/hog_v58.gd")
const ObjV58 := preload("res://fps/v58/objective_v58.gd")
const Cfg := preload("res://fps/merge02/cfg.gd")
const GuardTurretsV59 := preload("res://fps/v59/seatdoor/guard_turrets.gd")   # V59 SEATDOOR (seatdoor_guard_turrets_v59, R-P58-S3): Marines on Guard man the gunnery chairs, through the one seat door
const SquadDropV59 := preload("res://fps/v59/feelb1/squaddrop.gd")   # V59 FEELB1 (squaddrop_v59, R-V59-C-3): the squad is made on the first hangar drop and arrives beside you on every later one
const G60 := preload("res://fps/v60/squad/loader.gd")   # V60 SQUAD (navguard_v60, squadmind_main_v60)
const Look2 := preload("res://fps/v61/look2/loader.gd")   # V61 LOOK2 (followpace_v61, carpool_v61): followers run at nearly the player's pace; the car-pool
const SeatDoorL2 := preload("res://fps/v59/seatdoor/door.gd")   # V61 LOOK2 (carpool_v61): the seat door's rule, asked before a follower is sent to a vehicle

## Gauge controls only (never set in the game).
static var control_no_priority := false      ## SQUADSEAT "nopriority": followers may be given a seat a crewman holds or walks to
static var control_same_side := false        ## SQUADBOARD "sameside" (D-24 control): the sidestep may pick a point it already tried and never gives up (the D-22 behaviour)
static var control_door_refused := false     ## SQUADBOARD "refused": the crew seat door refuses every squad Marine (crew_v58._board asks door_refuses())
static var control_drop_field := ""          ## SQUADSNAP "dropfield": restore() ignores this field of the snapshot
static var control_no_succession := false    ## SQUADLEAD "nosuccession": a dead leader is not replaced
static var control_raw_slot_v60 := false     ## V60 SQUAD FOLLOWPOINT "rawslot": follow_slot answers the raw slot behind the player, no grid (a planted off-floor point off the grid)
static var control_cp_range_m := -1.0        ## V61 LOOK2 CARPOOL "norange": the car-pool search radius (m) when >= 0, else the data's (a gauge sets it small: no vehicle within range, they run)
static var log_lines: Array = []             ## every SQUAD_* line printed this process (the gauges read it)

var d: Node = null                 ## the soldiers' director
var members: Array = []            ## soldier ids, spawn order
var leader_id := -1
var mode := "idle"
var guard_point := Vector3.INF
var guard_threat := Vector3.INF
var spots: Dictionary = {}         ## soldier id -> {pos: Vector3, cover: int (tactics point or -1), open: bool}
var targets: Dictionary = {}       ## soldier id -> the last point a follow/guard move was asked for
var prog: Dictionary = {}          ## soldier id -> {p: Vector3, t: float} (the stuck watch)
var side_tries: Dictionary = {}    ## soldier id -> {n: attempts, tried: [Vector3]} since his last progress (D-V58-SQUAD-24)
var side_gave_up: Dictionary = {}  ## soldier id -> the clock time he gave up (D-V58-SQUAD-24): he holds, or waits at the pad, until side_hold_s pass
var sidesteps: Dictionary = {}     ## soldier id -> {p: Vector3, until: float}: a short walk round a body the walking grid does not know (D-V58-SQUAD-22)
var exits: Array = []              ## [{t, sid, veh}] followers getting out after the player
var seated_veh: Node3D = null      ## the vehicle the player sits in (follow mode boards it)
var wait_pad := Vector3.INF        ## a craft's spot when the player boarded it: followers without a seat wait here
var board_retry_t := 0.0
var spawned := false
var rng := RandomNumberGenerator.new()
var marker: Label3D = null
var menu: Control = null
var stats := {"transitions": 0, "boards_asked": 0, "boarded": 0, "exits": 0, "stuck_replans": 0, "open_spots": 0, "cover_spots": 0, "successions": 0, "refused": 0, "priority_skips": 0}
var tracks: Array = []             ## [{t, sid, p: Vector3, mode, state, riding, leader}] every 0.25 s (the Rule 11 plots read it)
var plans: Array = []              ## [{t, sid, from: Vector3, to: Vector3}] every move this code asked for (the plots' planned lines)
var _track_t := 0.0
var _prev_mouse := Input.MOUSE_MODE_VISIBLE
var restored_mouse := -1           ## gauge read: the mouse mode the last menu close set
var game_override = null           ## V59 SEATDOOR (seatdoor_kerel_v59, R-P58-S1): the scene's game object when the director's own is not one (the Kerel: fps/v59/seatdoor/kerel_game.gd); null = d.game, as before
var menu_target_v59 := ""          ## V59 L3 (squadmind_v59): the squad-mind squad the open menu orders ("" = this squad, as V58)
var carpool_v61: Array = []        ## V61 LOOK2 (carpool_v61): the vehicles squad members left out of the player's vehicle were sent to (they board through the crew seat door and follow him)

var handed_v60 := false            ## V60 SQUAD (squadmind_main_v60): the player's squad was handed to the commander (menu order 3); the next Follow / Guard takes it back


static func on() -> bool:
	return V58.flag("squad_v58")


static func val(key: String, dflt = null):
	return V58.value("squad", key, dflt)


static func sub(key: String, k2: String, dflt = null):
	return (val(key, {}) as Dictionary).get(k2, dflt)


static func say(line: String) -> void:
	log_lines.append(line)
	print(line)


## The squad node of a director (or of a game: its soldiers' director), or null.
static func of(x):
	if x == null or not is_instance_valid(x):
		return null
	var dir = x
	if x.get("soldiers") != null and x.get("possession") != null:
		dir = x.soldiers
	if dir == null or not is_instance_valid(dir):
		return null
	return dir.get_node_or_null("SquadV58")


## crew_v58.step (every director step, after the soldiers): make the node on the first step of a real director, then tick it.
static func step(dir: Node, dt: float) -> void:
	if not on() or dir == null:
		return
	var m = dir.get_node_or_null("SquadV58")
	if m == null:
		var dir_s: Script = load("res://fps/merge02/director.gd")
		if dir.get_script() != dir_s:
			return     # a net seat's mirror world: no squad of its own
		m = load("res://fps/v58/squad_v58.gd").new()
		m.name = "SquadV58"
		m.d = dir
		dir.add_child(m)
	m.tick(dt)
	if not board_pending_v66.is_empty() or not board_watch_v66.is_empty():
		_board_step_v66(dir)   # TACORDERS: squads walking to a vehicle they were told to get in


# ---- reading the squad --------------------------------------------------------------------------------------------------------------------------------

func soldier(id: int):
	var s = d.by_id.get(id) if d != null else null
	return s if s != null and is_instance_valid(s) else null


func live() -> Array:
	var out: Array = []
	for id in members:
		var s = soldier(int(id))
		if s != null and s.alive:
			out.append(s)
	return out


func leader():
	var s = soldier(leader_id)
	return s if s != null and s.alive else null


func _game():
	if game_override != null and is_instance_valid(game_override):   # V59 SEATDOOR
		return game_override   # V59 SEATDOOR
	return d.game if d != null else null


func _player_pos() -> Vector3:
	var g = _game()
	return g.player.global_position if g != null and g.player != null else Vector3.ZERO


static func is_member(s) -> bool:
	return s is Node and is_instance_valid(s) and (s as Node).has_meta("squad_v58")


# ---- THE MACHINE: the one writer ----------------------------------------------------------------------------------------------------------------------

func _set_mode(to: String, why: String) -> void:
	if to == mode:
		return
	var from := mode
	mode = to
	stats.transitions = int(stats.transitions) + 1
	say("SQUAD_MODE %s -> %s why=%s t=%.2f" % [from, to, why, d.clock if d != null else 0.0])
	targets.clear()
	prog.clear()
	if to != "guard":
		_release_spots()
	for s in live():
		if s.brain != null:
			s.brain.post = Vector3.INF if to == "follow" else s.brain.post
	if to == "guard":
		_plan_guard()


## V59 L3 (squadmind_v59, D-V59-L3-40): THE ONE ORDER DOOR for every squad, whoever asks: the player's menu (Follow, Guard), the squad mind's commanders
## (ASSAULT, HOLD, HUNT, SUPPORT, FALL_BACK, REGROUP), its watchdog, a GM or a script. `source` says who asked, `reason` why. Returns "" when the order
## is taken, else why it was refused. Every call is counted by source in the director's tally (meta squad_door_tally_v59), which the dev map reads.
## A squad the squad mind runs (switch on) gets the order there; the player's squad (this node) runs its Follow / Guard machine below, as V58 did.
## With squadmind_v59 off nothing but the player's squad exists here and order() below behaves exactly as V58_1's (the tally is only counted).
const DOOR_TALLY_V59 := "squad_door_tally_v59"
static var door_log_v59: Array = []          ## every door call this process [{source, squad, kind, result}] (the one-door check reads it)


static func give(dir: Node, squad_id: String, kind: String, at := Vector3.INF, source := "player", reason := "", sq_hint: Node = null) -> String:
	var net_v67 = load("res://fps/v67/net/boot.gd").forward_order(squad_id, kind, at)   # NET_V67: a joiner's order goes to the host (this door, there)
	if net_v67 != null:   # NET_V67
		return net_v67   # NET_V67
	var res := ""
	var m = load("res://fps/v59/squadmind/mind.gd").of(dir) if dir != null else null
	var sq60 = sq_hint if sq_hint != null else (dir.get_node_or_null("SquadV58") if dir != null else null)
	if m != null and bool(m.get("main_v60")) and squad_id == String(m.player_sid_v60) and sq60 != null:
		# V60 SQUAD (squadmind_main_v60, D-V60-LEAD-4 step 3): the player's squad keeps V58's machine for Follow and Guard (P59-8 is the floor); the mind
		# is told it is ordered by a person. "Back to the commander" hands the squad to the mind whole (V58's machine stands aside until the next Follow / Guard).
		if kind == "COMMANDER":
			if sq60.live().is_empty():
				res = "squad %s has nobody left" % squad_id
			else:
				sq60.handed_v60 = true
				m.player_order_v60(squad_id, kind, at, reason)
				say("SQUAD_V60_HANDED to the commander why=%s t=%.2f" % [reason, dir.clock])
		elif kind in TACORDER_KINDS_V66 and _tacorders_v66():
			# TACORDERS (tacorders_v66, Costa 28 Nov: order every UNSC squad from the map): an order Follow / Guard cannot carry (attack, hold a place, fall back)
			# hands the player's squad to the squad brain with that order (V58's machine stands aside, as for "back to the commander"); Follow / Guard take it back
			if sq60.live().is_empty():
				res = "squad %s has nobody left" % squad_id
			else:
				sq60.handed_v60 = true
				m.player_order_v60(squad_id, "COMMANDER", at, reason)
				res = m.apply_order(squad_id, kind, at, source, reason)
		else:
			res = "" if sq60._order_v58(kind.to_lower(), reason, at) else "refused (see SQUAD_REFUSED)"
			if res == "":
				sq60.handed_v60 = false
				m.player_order_v60(squad_id, kind, at, reason)
	elif m != null and m.sb.has(squad_id):
		res = m.apply_order(squad_id, kind, at, source, reason)
	else:
		var sq = sq_hint if sq_hint != null else (dir.get_node_or_null("SquadV58") if dir != null else null)
		if sq == null:
			res = "no squad %s" % squad_id
		else:
			res = "" if sq._order_v58(kind.to_lower(), reason, at) else "refused (see SQUAD_REFUSED)"
	if res == "" and dir != null and at != Vector3.INF and (source == "player" or source == "gm") and kind in ["GUARD", "HOLD", "ASSAULT", "HUNT", "FALL_BACK", "REGROUP", "MOVE"] and _tacorders_v66():
		# TACORDERS: a person's order to a place moves the squad's post there (a posted Marine never walks past his leash round his post: the map's
		# "move here" stopped 85 m short, 28 Nov). The post is where he stands guard afterwards; nothing else about him changes.
		for s in dir.soldiers:
			if is_instance_valid(s) and s.alive and String(s.squad) == squad_id and s.brain != null and s.brain.get("post") != null and s.brain.post != Vector3.INF:
				s.brain.post = Vector3(at.x, 0.0, at.z)
	if dir != null:
		var tl: Dictionary = dir.get_meta(DOOR_TALLY_V59, {})
		tl[source] = int(tl.get(source, 0)) + 1
		dir.set_meta(DOOR_TALLY_V59, tl)
	if load("res://fps/v59/squadmind/loader.gd").on():
		door_log_v59.append({"source": source, "squad": squad_id, "kind": kind, "result": res})
	return res


const TACORDER_KINDS_V66 := ["ASSAULT", "HOLD", "HUNT", "FALL_BACK", "REGROUP", "MOVE"]


static func _tacorders_v66() -> bool:
	return load("res://sim/v66/desert/loader.gd").flag("tacorders_v66")


## TACORDERS (tacorders_v66): "get in this vehicle", through the door: the squad is told to hold at the vehicle (give() above, so the brain does not
## pull it away) and its living Marines are given the vehicle's free seats, driver first, through the crew manager and the one seat door (crew_v58
## _assign -> _decide_boarding -> _board -> SeatDoor). Returns "" when at least one Marine has a seat to go to, else why not.
static var board_watch_v66: Dictionary = {}     ## TACORDERS: soldier instance id -> {veh, p, wall}: a Marine walking the last metres to his seat
static var _board_cfg_v66: Dictionary = {}
static var board_pending_v66: Dictionary = {}   ## TACORDERS: squad id -> {veh, t}: walking up to the vehicle before the seats are handed out


static func give_board(dir: Node, squad_id: String, v: Node3D, source := "player", reason := "") -> String:
	var why := _board_check_v66(dir, squad_id, v)
	if why != "":
		return why
	# first the squad walks up to the vehicle as a squad (its brain's own move: a Marine's walk to a seat is leashed to his squad's place, so a seat
	# 100 m away was never reached, 28 Nov); within board_near_m the seats are handed out (_board_step_v66)
	var res := give(dir, squad_id, "MOVE", v.global_position, source, reason)
	if res != "":
		return res
	board_pending_v66[squad_id] = {"veh": v, "t": float(dir.clock), "wall": Time.get_ticks_msec()}
	return ""


static func _board_check_v66(dir: Node, squad_id: String, v: Node3D) -> String:
	var Crew = load("res://fps/v58/crew_v58.gd")
	var mgr = Crew.of(dir) if dir != null else null
	if mgr == null:
		return "no crew manager"
	if v == null or not is_instance_valid(v) or load("res://fps/v58/vehdmg_v58.gd").wrecked(v):
		return "no vehicle"
	var c = mgr._crew_of(v)
	if c != null and String(c.team) != "unsc":
		return "an enemy crew holds it"
	if c == null and bool(v.get("occupied")) and load("res://fps/v68/pt66/pt66.gd").driver_blocks(v):   # V68 PT66 (tacboard_v68, #100): a dropship's troop seats stay free while its pilot flies
		return "someone is driving it"
	if _board_free_v66(mgr, v).is_empty():
		return "no free seat"
	return ""


static func _board_free_v66(mgr, v: Node3D) -> Array:
	var c = mgr._crew_of(v)
	var taken: Array = []
	if c != null:
		taken.append_array((c.seats as Dictionary).keys())
		taken.append_array((c.jobs as Dictionary).keys())
	taken.append_array(load("res://fps/v68/pt66/pt66.gd").rider_roles(mgr, v))   # V68 PT66 (tacboard_v68, #100): riders no crew lists hold their seats
	var free: Array = []
	for r in seat_roles_v66(v):
		if not (r in taken) and not mgr.seat_info(v, String(r)).is_empty():
			free.append(String(r))
	return free


## the last metres: a Marine with a seat to go to who has stood still (under 0.5 m in 2 s) within board_snap_m of his seat's door is seated through
## the door. Cause seen 28 Nov: on the desert the Marines stopped 6-15 m from a parked vehicle and never came within the 2.4 m boarding reach (why the
## walk stops short is not yet named: not the post leash, 20 m); the job then timed out after 30 s.
static func _board_watch_step_v66(dir: Node, mgr, cfg: Dictionary) -> void:
	var now := Time.get_ticks_msec()
	for iid in board_watch_v66.keys():
		var w: Dictionary = board_watch_v66[iid]
		var s = w.s
		var v: Node3D = w.veh
		if s == null or not is_instance_valid(s) or not s.alive or not s.has_meta("crew_job_v58") or v == null or not is_instance_valid(v) or mgr == null:
			board_watch_v66.erase(iid)
			continue
		if now - int(w.wall) < 2000:
			continue
		var moved: float = (s.global_position - (w.p as Vector3)).length()
		w.p = s.global_position
		w.wall = now
		if moved >= 0.5:
			continue
		var job: Dictionary = s.get_meta("crew_job_v58")
		var c = mgr._crew_of(v)
		var si: Dictionary = mgr.seat_info(v, String(job.role))
		if c == null or si.is_empty():
			continue
		var bp: Vector3 = v.to_global(si.board)
		if Vector2(bp.x - s.global_position.x, bp.z - s.global_position.z).length() <= float(cfg.get("board_snap_m", 12.0)):
			mgr._board(c, s, String(job.role), si)
			board_watch_v66.erase(iid)
			say("SQUAD_BOARD_SNAP_V66 sid=%d veh=%s role=%s" % [int(s.id), String(c.vid), String(job.role)])


## each director step: a squad told to get in a vehicle, once its centre is within board_near_m of it, has its free Marines given the free seats
## (driver first) through the crew manager and the one seat door; given up after board_give_up_s (wall clock: the soldiers' clock can stand)
static func _board_step_v66(dir: Node) -> void:
	var Crew = load("res://fps/v58/crew_v58.gd")
	var mgr = Crew.of(dir)
	if _board_cfg_v66.is_empty():
		_board_cfg_v66 = load("res://sim/v66/desert/loader.gd").json("tacmap3d.json").get("orders", {"_": 0})
	var cfg: Dictionary = _board_cfg_v66
	_board_watch_step_v66(dir, mgr, cfg)
	for sid in board_pending_v66.keys():
		var pend: Dictionary = board_pending_v66[sid]
		var v: Node3D = pend.veh
		if mgr == null or v == null or not is_instance_valid(v) or Time.get_ticks_msec() - int(pend.wall) > int(float(cfg.get("board_give_up_s", 120.0)) * 1000.0):
			board_pending_v66.erase(sid)
			continue
		var mem: Array = []
		var cen := Vector3.ZERO
		for s in dir.soldiers:
			if is_instance_valid(s) and s.alive and String(s.squad) == String(sid) and not Crew.riding(s) and not s.has_meta("crew_job_v58"):
				mem.append(s)
				cen += s.global_position
		if mem.is_empty():
			board_pending_v66.erase(sid)
			continue
		cen /= float(mem.size())
		if Vector2(cen.x - v.global_position.x, cen.z - v.global_position.z).length() > float(cfg.get("board_near_m", 25.0)):
			continue
		board_pending_v66.erase(sid)
		if _board_check_v66(dir, String(sid), v) != "":
			continue
		var free := _board_free_v66(mgr, v)
		var c = mgr._crew_of(v)
		if c == null:
			var vid := String(v.get("actor_id")) if v.get("actor_id") != null and String(v.get("actor_id")) != "" else String(v.name)
			c = mgr._new_crew(v, vid, "unsc", free)
		c["squad"] = true   # ticked like the squad riders' crews (never "active": that would let Covenant take free Ghosts)
		mem.sort_custom(func(a, b): return a.global_position.distance_to(v.global_position) < b.global_position.distance_to(v.global_position))
		for i in mini(free.size(), mem.size()):
			mgr._assign(c, mem[i], free[i])
			if mem[i].has_meta("crew_job_v58"):
				board_watch_v66[mem[i].get_instance_id()] = {"s": mem[i], "veh": v, "p": mem[i].global_position, "wall": Time.get_ticks_msec()}
		say("SQUAD_BOARD_V66 squad=%s veh=%s seats=%d" % [String(sid), String(c.vid), mini(free.size(), mem.size())])


## the seats a vehicle offers, driver first (its seat table, a Warthog's variant table, or the driver's seat alone)
static func seat_roles_v66(v: Node) -> Array:
	var out: Array = []
	if v.get("hog") != null and v.hog != null and not (v.hog.seat_table as Dictionary).is_empty():
		out.append_array((v.hog.seat_table as Dictionary).keys())
	elif v.get("seats") != null and not (v.seats as Array).is_empty():
		for st in v.seats:
			out.append(String(st.id))
	else:
		out.append("driver")
	out.sort_custom(func(a, b): return (0 if String(a).begins_with("driver") or String(a).begins_with("pilot") else 1) < (0 if String(b).begins_with("driver") or String(b).begins_with("pilot") else 1))
	return load("res://fps/v68/pt66/pt66.gd").board_roles(v, out)   # V68 PT66 (tacboard_v68, #100): a dropship offers its troop seats (off = out)


## The player's menu (and any V58 caller): Follow or Guard, through the one door above. Returns false (with the reason printed) when refused.
func order(to: String, why: String, at := Vector3.INF) -> bool:
	return give(d, String(val("squad_id", "player_squad")), to.to_upper(), at, "player", why, self) == ""


## The player's squad's own machine (V58's order(), unchanged): only give() calls it.
func _order_v58(to: String, why: String, at := Vector3.INF) -> bool:
	if not on() or live().is_empty():
		say("SQUAD_REFUSED %s why=%s (no squad)" % [to, why])
		return false
	if to == "follow" and not V58.flag("squad_follow_v58"):
		say("SQUAD_REFUSED follow why=%s (squad_follow_v58 off)" % why)
		return false
	if to == "guard" and not V58.flag("squad_guard_v58"):
		say("SQUAD_REFUSED guard why=%s (squad_guard_v58 off)" % why)
		return false
	if to == "guard":
		guard_point = at if at != Vector3.INF else _player_pos()
		guard_threat = _threat_from(guard_point)
		if mode == "guard":
			say("SQUAD_GUARD_POINT %s t=%.2f" % [str(guard_point.snapped(Vector3.ONE * 0.01)), d.clock])
			_plan_guard()
			return true
	_set_mode(to, why)
	return true


# ---- the tick ------------------------------------------------------------------------------------------------------------------------------------------

func tick(dt: float) -> void:
	if not spawned:
		_maybe_spawn()
	_succession()
	_run_exits()
	GuardTurretsV59.tick(self, dt)   # V59 SEATDOOR (R-P58-S3): on Guard, a free Marine mans each gunnery chair near the guard point (a no-op with the switch off)
	if mode == "follow" and not handed_v60 and seated_veh != null and is_instance_valid(seated_veh):   # V60 SQUAD: handed to the commander: no boarding asks
		board_retry_t -= dt
		if board_retry_t <= 0.0:
			board_retry_t = float(sub("board", "retry_s", 2.0))
			_assign_seats(seated_veh)
			if Look2.flag("carpool_v61"):   # V61 LOOK2
				_carpool_v61(seated_veh)
	if mode == "follow" and not handed_v60:   # V60 SQUAD: handed to the commander: the stuck watch stands aside
		_stuck_watch()
	if not carpool_v61.is_empty():   # V61 LOOK2 (carpool_v61): the car-pool's driver heads for the player
		_carpool_follow_v61()
	if menu != null and menu.visible and not menu_allowed():
		close_menu("invalid")
	_update_marker()
	_track_t += dt
	if _track_t >= 0.25:
		_track_t = 0.0
		var lid := leader_id
		for id in members:
			var s = soldier(int(id))
			if s == null:
				continue
			tracks.append({"t": d.clock, "sid": int(id), "p": s.global_position, "mode": mode, "state": String(s.brain.state) if s.brain != null else "",
				"riding": CrewV58.riding(s), "leader": int(id) == lid, "alive": bool(s.alive)})


func _maybe_spawn() -> void:
	if not V58.flag("squad_spirit_v58") and not SquadDropV59.on():   # V59 FEELB1 (squaddrop_v59, R-V59-C-3): the squad comes with you on every hangar drop, so it is made on the first one
		return
	var g = _game()
	if g == null or g.get("possession") == null or g.player == null or not ObjV58.is_spirit(g) or g.possession.mode != "ON_FOOT":
		return
	if d.nav == null or not d.nav.built:
		return
	spawn_squad(g.player.global_position, g.player.rotation.y)
	SquadDropV59.after_spawn(self)   # V59 FEELB1 (squaddrop_v59): the squad made by a drop follows you; a no-op with the switch off


## Four Marines beside the player (behind him, on a ring), one squad. Also called by the gauges' fixture lines (named there).
func spawn_squad(at: Vector3, yaw: float) -> Array:
	spawned = true
	var made: Array = []
	var n := int(val("members", 4))
	var lo: Array = (Cfg.doc().loadouts as Dictionary).get("unsc_marine", ["assault_rifle"])
	var back := Vector3(sin(yaw), 0.0, cos(yaw))     # the body's -Z is forward: +Z (rotated) is behind
	var centre: Vector3 = at + back * float(val("spawn_behind_m", 3.0))
	var ring := float(val("spawn_ring_m", 2.5))
	for i in n:
		var a := TAU * float(i) / float(maxi(n, 1))
		var p: Vector3 = centre + Vector3(cos(a), 0.0, sin(a)) * ring
		if d.nav != null and d.nav.built:
			p = d.nav.nearest_free(p)
		var s: Node = d.spawn(String(val("soldier_type", "unsc_marine")), String(lo[i % lo.size()]), Vector3(p.x, at.y + 0.05, p.z), yaw, String(val("squad_id", "player_squad")), false)
		if s == null:
			continue
		s.set_meta("squad_v58", true)
		s.brain.post = Vector3(p.x, 0.0, p.z)
		members.append(int(s.id))
		made.append(s)
	_pick_leader()
	say("SQUAD_SPAWN n=%d leader=%d ids=%s t=%.2f" % [made.size(), leader_id, str(members), d.clock])
	return made


## Adopts soldiers already in the world as the squad (the Kerel's fireteam; gauges).
func adopt(ids: Array) -> void:
	spawned = true
	for id in ids:
		var s = soldier(int(id))
		if s != null and not members.has(int(id)):
			s.set_meta("squad_v58", true)
			members.append(int(id))
	_pick_leader()


## The leader: drawn from the session's seeded RNG (the director's seed and a data salt; never Godot's global RNG).
func _pick_leader() -> void:
	var lv := live()
	if lv.is_empty():
		return
	rng.seed = hash("%d:%d" % [int(d.seed_used), int(val("leader_salt", 58017))])
	var k := rng.randi_range(0, lv.size() - 1)
	_set_leader(int(lv[k].id), "seeded")


func _set_leader(id: int, why: String) -> void:
	var old := leader_id
	leader_id = id
	say("SQUAD_LEADER %d -> %d why=%s t=%.2f" % [old, id, why, d.clock if d != null else 0.0])
	_place_marker()


## The leader died: the nearest living member to where he fell becomes leader at once; the mode is kept. The whole squad dead: menu and marker gone, idle.
func _succession() -> void:
	if leader_id == -1 or members.is_empty():
		return
	var ld = soldier(leader_id)
	if ld != null and ld.alive:
		return
	var lv := live()
	if lv.is_empty():
		_squad_lost()
		return
	if control_no_succession:
		return
	var at: Vector3 = ld.global_position if ld != null else _player_pos()
	var best = lv[0]
	var bd := 1e18
	for s in lv:
		var dd: float = (s.global_position as Vector3).distance_to(at)
		if dd < bd:
			bd = dd
			best = s
	stats.successions = int(stats.successions) + 1
	_set_leader(int(best.id), "succession")


func _squad_lost() -> void:
	close_menu("squad lost")
	if marker != null and is_instance_valid(marker):
		marker.queue_free()
	marker = null
	say("SQUAD_LEADER %d -> -1 why=squad lost t=%.2f" % [leader_id, d.clock])
	leader_id = -1
	_release_spots()
	seated_veh = null
	exits.clear()
	_set_mode("idle", "squad lost")


# ---- the marker (a Label3D billboard child, as fps/world/presentation.gd draws the world markers) -----------------------------------------------------

func _place_marker() -> void:
	var ld = leader()
	if ld == null:
		return
	if marker == null or not is_instance_valid(marker):
		marker = Label3D.new()
		marker.name = "SquadLeaderMarkerV58"
		var mk: Dictionary = val("marker", {})
		marker.text = String(mk.get("text", "V"))
		marker.font_size = int(mk.get("font_size", 64))
		marker.outline_size = int(mk.get("outline", 10))
		marker.pixel_size = float(mk.get("pixel_size", 0.006))
		var c: Array = mk.get("color", [1, 1, 1, 1])
		marker.modulate = Color(float(c[0]), float(c[1]), float(c[2]), float(c[3]))
		marker.outline_modulate = Color(0.05, 0.06, 0.07, 0.9)
		marker.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	if marker.get_parent() != null:
		marker.get_parent().remove_child(marker)
	ld.add_child(marker)
	var head_y: float = (ld.head_pos() as Vector3).y - (ld.global_position as Vector3).y
	marker.position = Vector3(0.0, head_y + float(sub("marker", "above_head_m", 0.55)), 0.0)


func _update_marker() -> void:
	if marker == null or not is_instance_valid(marker):
		return
	var g = _game()
	var vis := false
	if g != null and g.get("possession") != null and g.possession.mode == "ON_FOOT":
		vis = g.player.global_position.distance_to(marker.global_position) < float(sub("marker", "range_m", 35.0))
	marker.visible = vis


# ---- E on the leader and the menu ---------------------------------------------------------------------------------------------------------------------

## The leader within reach and looked at (flat angle), or null.
func leader_in_reach():
	var g = _game()
	var ld = leader()
	if g == null or ld == null or g.get("possession") == null or g.possession.mode != "ON_FOOT" or CrewV58.riding(ld):
		return null
	var p: Vector3 = g.player.global_position
	var to := Vector2(ld.global_position.x - p.x, ld.global_position.z - p.z)
	if to.length() > float(val("reach_m", 3.0)):
		return null
	var yaw: float = g.player.rotation.y
	var fwd := Vector2(-sin(yaw), -cos(yaw))
	if to.length() > 0.3 and rad_to_deg(absf(fwd.angle_to(to.normalized()))) > float(val("look_cone_deg", 30.0)):
		return null
	return ld


## demo.interaction_prompt(): "" or the prompt.
static func prompt(game: Node) -> String:
	if not on():
		return ""
	var m = of(game)
	if m == null or (m.leader_in_reach() == null and m.mind_squad_in_reach_v59() == ""):
		return ""
	return String(val("prompt", "E · Squad leader"))


## demo.interact(): true when E opened the menu.
static func try_open(game: Node) -> bool:
	if not on():
		return false
	var m = of(game)
	if m == null:
		return false
	m.menu_target_v59 = ""
	if m.leader_in_reach() == null:
		var sid: String = m.mind_squad_in_reach_v59()      # V59 L3: E on a squad-mind squad's soldier opens the same menu for that squad
		if sid == "":
			return false
		m.menu_target_v59 = sid
	m.open_menu()
	return true


## V59 L3 (squadmind_v59): a squad the squad mind runs on the player's side whose soldier is within reach and looked at (the same reach and look cone as
## the leader's), or "". Off: always "" (the mind does not exist).
func mind_squad_in_reach_v59() -> String:
	var mind = load("res://fps/v59/squadmind/mind.gd").of(d)
	var g = _game()
	if mind == null or g == null or g.get("possession") == null or g.possession.mode != "ON_FOOT" or g.player == null:
		return ""
	var p: Vector3 = g.player.global_position
	var yaw: float = g.player.rotation.y
	var fwd := Vector2(-sin(yaw), -cos(yaw))
	var best := ""
	var bd := 1e9
	for sid in mind.order_ids:
		var q: Dictionary = mind.sb[sid]
		if String(q.team) != String(g.player.get("team") if g.player.get("team") != null else "unsc"):
			continue
		for s in mind._alive(q):
			var to := Vector2(s.global_position.x - p.x, s.global_position.z - p.z)
			if to.length() > float(val("reach_m", 3.0)) or to.length() >= bd:
				continue
			if to.length() > 0.3 and rad_to_deg(absf(fwd.angle_to(to.normalized()))) > float(val("look_cone_deg", 30.0)):
				continue
			bd = to.length()
			best = String(sid)
	return best


func menu_allowed() -> bool:
	var g = _game()
	return g != null and not bool(g.paused) and g.possession.mode == "ON_FOOT" and (leader() != null or menu_target_v59 != "")


func open_menu() -> void:
	var g = _game()
	if g == null or g.ui == null:
		return
	if menu == null or not is_instance_valid(menu):
		menu = load("res://fps/v58/squad/menu_v58.gd").new()
		menu.sq = self
		g.ui.add_child(menu)
	if menu.visible:
		return
	if PointerV59.L.on():   # V59 ESCMENU (escmenu_v59): the one "UI owns the pointer" call
		PointerV59.ui_open("squad_menu")
	else:
		_prev_mouse = Input.mouse_mode
		PointerV59.set_mode(Input.MOUSE_MODE_VISIBLE, "squad_menu")
	g.cancel_inputs()
	menu.show_menu()
	say("SQUAD_MENU open t=%.2f mode=%s" % [d.clock, mode])


func close_menu(why: String) -> void:
	if menu == null or not is_instance_valid(menu) or not menu.visible:
		return
	menu.visible = false
	var g = _game()
	if PointerV59.L.on():   # V59 ESCMENU: back to the scene's wanted mode
		PointerV59.ui_close("squad_menu")
	elif g != null and not bool(g.paused) and not bool(g.qa_mode):
		PointerV59.set_mode(Input.MOUSE_MODE_CAPTURED, "squad_menu")
	else:
		PointerV59.set_mode(_prev_mouse if _prev_mouse != Input.MOUSE_MODE_CAPTURED else Input.mouse_mode, "squad_menu")
	restored_mouse = Input.mouse_mode
	if g != null:
		g.cancel_inputs()
	say("SQUAD_MENU close why=%s t=%.2f mouse=%d" % [why, d.clock if d != null else 0.0, restored_mouse])


## A choice from the menu (a button click or its key).
func pick(to: String) -> void:
	var tgt := menu_target_v59
	menu_target_v59 = ""
	close_menu("pick " + to)
	if tgt != "":      # V59 L3: the menu was opened on a squad-mind squad: the same door, for that squad (Guard here = where the player stands)
		var r := give(d, tgt, to.to_upper(), _player_pos(), "player", "menu")
		say("SQUAD_V59_PICK %s squad=%s result=%s t=%.2f" % [to, tgt, r if r != "" else "taken", d.clock])
		return
	order(to, "menu")


static func menu_open(game: Node) -> bool:
	var m = of(game)
	return m != null and m.menu != null and is_instance_valid(m.menu) and m.menu.visible


## demo.apply_input: with the menu open, Esc closes it and does nothing else (R-T20-5); keys and look are held (the menu's own _input took 1 / 2 first);
## mouse buttons go on to the GUI. True = eaten.
static func menu_eats(game: Node, event: InputEvent) -> bool:
	if not menu_open(game):
		return false
	if event.is_action_pressed("pause") and event is InputEventKey and not event.echo:
		of(game).close_menu("esc")
		game.get_viewport().set_input_as_handled()
		return true
	return event is InputEventMouseMotion or event is InputEventKey


# ---- the brain hook (crew_v58.brain_decide, after its own riding / walking-to-a-seat logic) ----------------------------------------------------------

static func brain_decide(b, now: float) -> bool:
	var s: Node = b.s
	if not is_member(s) or not on():
		return false
	var m = of(b.d)
	if m == null or m.mode == "idle":
		return false
	if m.handed_v60:
		return false     # V60 SQUAD (squadmind_main_v60): handed to the commander: the squad mind decides until the next Follow / Guard
	if load("res://fps/v61/squad/loader.gd").flag("squadcommit_v61"):   # V61 SQUAD (squadcommit_v61): a follower left out of the player's vehicle makes one choice per cause
		var r61: int = load("res://fps/v61/squad/commit.gd").follower(m, b, now)
		if r61 >= 0:
			return r61 == 1
	if b._has_target(now) or b.state == "FLEE":
		return false     # a fight: the brain fights as every Marine does; the squad's order resumes when it is over
	var hide60 := false
	if m.mode == "follow" and G60.main_on() and load("res://fps/v59/squadmind/mind.gd").of(b.d) != null and not b._threats().is_empty() and m._player_still_v60():
		# V60 SQUAD (squadmind_main_v60): enemies known, the player standing: a follower takes cover near his slot (his own cover search, near the squad)
		# instead of standing in the open beside the player (NOOPEN); he keeps it while it is within cover_slot_m of his slot
		var sl60: Vector3 = m.follow_slot(b.s)
		var d60 := Vector2(sl60.x - b.s.global_position.x, sl60.z - b.s.global_position.z).length()
		if b.state in ["COVER", "MOVE_COVER"] and d60 < G60.num("cover_slot_m", 10.0):
			return false     # the brain keeps his cover (the mind's soldier code decides)
		hide60 = d60 < G60.num("cover_slot_m", 10.0)
	if b.state in ["COVER", "MOVE_COVER", "SEARCH", "REGAIN_LOS", "OPEN", "FALLBACK"]:
		b._release_cover("order")
		b._set_state("IDLE")
	if m.mode == "follow":
		if hide60 and not b.moving and b._pick_cover("threat", now):
			return true      # V60 SQUAD: into cover near his slot
		var took: bool = m._decide_follow(b, now)
		if took and not b.moving:
			load("res://fps/v59/squadmind/mind.gd").idle_v60(b, now)   # V60 SQUAD (squadmind_main_v60): standing at his slot he is never dead still (no mind: nothing)
		return took
	if m.mode == "guard":
		var took_g: bool = m._decide_guard(b, now)
		if took_g and not b.moving:
			load("res://fps/v59/squadmind/mind.gd").idle_v60(b, now)   # V60 SQUAD (squadmind_main_v60)
		return took_g
	return false


func _index_of(s) -> int:
	var k := 0
	for id in members:
		var o = soldier(int(id))
		if o == null or not o.alive:
			continue
		if o == s:
			return k
		k += 1
	return k


## Follow: the slot behind the player (or the craft's pad while he flies one and this follower has no seat).
func follow_slot(s) -> Vector3:
	var g = _game()
	var p: Vector3 = _player_pos()
	if seated_veh != null and is_instance_valid(seated_veh) and String(seated_veh.get("kind")) == "DROPSHIP" and wait_pad != Vector3.INF:
		return d.nav.nearest_free(wait_pad) if d.nav != null and d.nav.built else wait_pad
	var yaw: float = trail_yaw()
	var back := Vector3(sin(yaw), 0.0, cos(yaw))
	var right := Vector3(cos(yaw), 0.0, -sin(yaw))
	var k := _index_of(s)
	var trail: Array = sub("follow", "trail_m", [3.0, 4.0, 5.0, 6.0])
	var tm: float = float(trail[mini(k, trail.size() - 1)])
	var side: float = float(sub("follow", "side_m", 1.0)) * (1.0 if k % 2 == 0 else -1.0)
	var slot: Vector3 = p + back * tm + right * side
	if control_raw_slot_v60:   # V60 SQUAD: FOLLOWPOINT's control only (never set in the game): the raw slot, no grid at all
		return Vector3(slot.x, 0.0, slot.z)
	if d.nav != null and d.nav.built:
		if not d.nav.is_free_pos(slot):
			# the slot is inside something (a parked craft, a crate): swing round the player's back arc and come in closer before taking the grid's nearest free
			# cell, which can lie on the far side of the obstacle (a long walk round it)
			var found := false
			for dm in [0.0, -0.8, -1.6]:
				for da in [0.5, -0.5, 1.0, -1.0, 1.5, -1.5]:
					var a: float = da * (1.0 if k % 2 == 0 else -1.0)
					var dir: Vector3 = back.rotated(Vector3.UP, a)
					var c: Vector3 = p + dir * maxf(float(sub("follow", "min_m", 1.5)) + 1.0, tm + float(dm))
					if d.nav.is_free_pos(c):
						slot = c
						found = true
						break
				if found:
					break
			if not found:
				slot = d.nav.nearest_free(slot)
		if G60.guard_on():   # V60 SQUAD (navguard_v60): the follow point is walkable floor this follower can reach (off the grid or in a walled-off pocket: the nearest cell he can); none: his last good goal
			var r60: Vector3 = d.nav.reach_from_v60((s as Node3D).global_position, slot)
			if r60 == Vector3.INF:
				r60 = targets.get(int(s.id), (s as Node3D).global_position)
			slot = r60
	if d.nav != null and d.nav.get("r7_floor") == true and load("res://fps/v61/squad/loader.gd").flag("squaddeck_v61"):   # V61 (CHK3, Boss 3; LOOK2's follow slot, applied by the boss): on r7's decks the slot keeps its height (y 0 sent every follower to the main deck)
		return Vector3(slot.x, float(d.nav.floor_at(slot)), slot.z)
	if MammothFloor.keeps_height(slot) and load("res://fps/v61/squad/loader.gd").flag("squadslot_y_v68"): return Vector3(slot.x, float(d.nav.floor_at(slot)), slot.z)   # MAMMOTH FLOOR (squadslot_y_v68)
	return Vector3(slot.x, 0.0, slot.z)


## V60 SQUAD: the player stands (on foot, not moving): followers may take cover near their slots.
func _player_still_v60() -> bool:
	var g = _game()
	return g != null and g.player != null and g.possession.seat == null and Vector2(g.player.velocity.x, g.player.velocity.z).length() < 0.3


## The heading the squad trails behind: the way the player (or his vehicle) is MOVING, kept while he stands. Looking round on the spot does not swing the slots
## through him (a human-paced run turned the view and walked the squad past his elbow: FOLLOW-NEAR red).
var _trail_yaw := INF
var _trail_t := -1.0
func trail_yaw() -> float:
	var g = _game()
	if g == null or g.player == null:
		return 0.0
	if _trail_t == d.clock and _trail_yaw != INF:
		return _trail_yaw
	_trail_t = d.clock
	var body: Node3D = g.possession.seat if g.possession.seat != null else g.player
	var v: Vector3 = body.get("velocity") if body.get("velocity") != null else (body.get("linear_velocity") if body.get("linear_velocity") != null else Vector3.ZERO)
	var flat := Vector2(v.x, v.z)
	if flat.length() > float(sub("follow", "heading_speed_mps", 0.8)):
		_trail_yaw = atan2(-v.x, -v.z)     # the body's -Z is forward: yaw of the direction of travel
	elif _trail_yaw == INF:
		_trail_yaw = body.rotation.y
	return _trail_yaw


func _decide_follow(b, now: float) -> bool:
	var s: Node = b.s
	b.post = Vector3.INF
	if sidesteps.has(int(s.id)):   # D-V58-SQUAD-22: a sidestep round a body the grid does not know is walked out before the slot is asked for again
		var st: Dictionary = sidesteps[int(s.id)]
		var sp: Vector3 = st.p
		if now > float(st.until) or Vector2(sp.x - s.global_position.x, sp.z - s.global_position.z).length() < float(sub("follow", "sidestep_reach_m", 0.6)):
			sidesteps.erase(int(s.id))
		else:
			if not b.moving or b.move_reason != "squad_follow":
				b._move_to(sp, "run", "squad_follow", false)
			return true
	var tgt := follow_slot(s)
	var p := _player_pos()
	var dist := Vector2(tgt.x - s.global_position.x, tgt.z - s.global_position.z).length()
	var dpl := Vector2(p.x - s.global_position.x, p.z - s.global_position.z).length()
	var replan := float(sub("follow", "replan_m", 1.5))
	var g = _game()
	if g != null and g.possession.seat == null and Vector2(g.player.velocity.x, g.player.velocity.z).length() < 0.3:
		replan = float(sub("follow", "settle_m", 0.75))     # the player stands: close the last gap to the slot (the walking hysteresis is for a moving slot)
	var close := dpl < float(sub("follow", "min_m", 1.5))
	var replan_far := replan
	if G60.guard_on():   # V60 SQUAD (navguard_v60): a follower far behind re-plans when his slot has moved a share of the way to him (V59: every 1.5 m, a whole long route each time)
		replan_far = maxf(replan, dist * G60.num("follow_replan_frac", 0.2))
	if dist > replan or close:
		var last: Vector3 = targets.get(int(s.id), Vector3.INF)
		if not b.moving or b.move_reason != "squad_follow" or last == Vector3.INF or last.distance_to(tgt) > replan_far or close:   # another order (a spread step) moved him: back to the slot
			var pace := "run" if dist > float(sub("follow", "run_beyond_m", 8.0)) else "walk"
			if Look2.flag("followpace_v61"):
				pace = _follow_pace_v61(s, dist)
			if not (G60.guard_on() and _share_route_v60(b, tgt, pace)):   # V60 SQUAD (navguard_v60, the lead's (e)): a far follower walks the squad's one route
				b._move_to(tgt, pace, "squad_follow", false)
				if pace == "sprint" and Look2.flag("followpace_v61") and b.legs.size() > 1:
					# V61 LOOK2 (Q6, Q11): the move was cut into legs of 12 m; the motion layer holds a leg shorter than sprint_leg_m (14 m) under the run/sprint line (5.4 m/s), so a follower never sprinted:
					# a follower who sprints takes the whole route as one leg
					var last_leg: Vector3 = b.legs[b.legs.size() - 1]
					b.legs.clear()
					b.legs.append(last_leg)
			targets[int(s.id)] = tgt
			plans.append({"t": now, "sid": int(s.id), "from": s.global_position, "to": tgt})
	elif b.moving and b.move_reason == "squad_follow" and dist < 0.8:
		b._stop_move()
	if Look2.flag("gait_v61") and not Look2.no_stand and b.moving and b.move_reason == "squad_follow" and float(s.crouch_goal) > 0.0:
		s.crouch_goal = 0.0      # V61 LOOK2 (CHK-LOOK2 C1): a follower who leaves his cover crouch to follow stands up (the cover spot set the crouch and nothing cleared it: he ran kneeling on V60's gait)
	if Look2.flag("followpace_v61") and b.moving and b.move_reason == "squad_follow":
		var np61: String = _follow_pace_v61(s, dist)   # V61 LOOK2 (Q6, Q11): the pace follows the player's pace as it changes
		if np61 == "sprint" and b.move_mode != "sprint" and b.legs.size() > 1:
			# the move he is on was cut into 12 m legs (held under the run/sprint line); a sprint takes the rest of the route as one leg, planned afresh
			var last_leg: Vector3 = b.legs[b.legs.size() - 1]
			b.legs.clear()
			b.legs.append(last_leg)
			b.cur_path = PackedVector3Array()
			b.path_i = 0
		b.move_mode = np61
	return true


## V61 LOOK2 (followpace_v61; Costa Q6 "They should be able to run at nearly your pace, maybe a little slower"; Q11 never jog to catch up): a follower's gait for this far from his slot.
## V60: "run" (the soldier's 4.5 m/s) beyond run_beyond_m, else "walk": a Marine fell behind a player who ran (his sprint is 9 m/s). Now: far behind (beyond catch_up_m) he sprints (his 7 m/s, the fastest he has);
## near, his pace is follow_pace_k of the player's own speed: a sprint when that is above his run, a run above a walk's pace, else a walk.
func _follow_pace_v61(s: Node, dist: float) -> String:
	var g = _game()
	var vp := 0.0
	if g != null and g.player != null:
		var body: Node = g.possession.seat if g.possession.seat != null else g.player
		var vv = body.get("velocity") if body.get("velocity") != null else (body.get("linear_velocity") if body.get("linear_velocity") != null else Vector3.ZERO)
		vp = Vector2(vv.x, vv.z).length()
	var want: float = vp * float(Look2.value("follow_pace_k", 0.92))
	var d_run: float = float(s.def.run)
	var d_walk: float = float(s.def.walk)
	if dist > float(Look2.value("catch_up_m", 10.0)):
		return "sprint"
	if want > d_run * 1.05:
		return "sprint"
	if want > d_walk * 1.2 or dist > float(sub("follow", "run_beyond_m", 8.0)):
		return "run"
	return "walk"


## V61 LOOK2 (carpool_v61; Costa P60-3 "They'll try and get into a vehicle that can at least keep up with me", G5 "50 meters sounds good"): squad members left out of the player's vehicle (no free seat)
## look for a ground vehicle within car-pool range that nobody holds, that the seat door lets them drive, and whose top speed keeps up with the player's; the nearest one is theirs:
## they board it through the crew seat door (driver first) and its driver follows the player. No such vehicle: they stay on foot and run (followpace_v61).
func _carpool_v61(v: Node) -> int:
	var cm = CrewV58.of(d)
	if cm == null or v == null or not is_instance_valid(v):
		return 0
	var left: Array = []
	for s in live():
		if CrewV58.riding(s) or s.has_meta("crew_job_v58"):
			continue
		left.append(s)
	if left.is_empty():
		return 0
	var range_m: float = control_cp_range_m if control_cp_range_m >= 0.0 else float(Look2.value("carpool_range_m", 50.0))
	var keep: float = float(Look2.value("carpool_keep_k", 0.8)) * _top_speed_v61(v)
	var best = null
	var bd := 1e9
	var vs: Dictionary = cm.vehicles()
	for id in vs:
		var w: Node = vs[id]
		if w == v or w == null or not is_instance_valid(w) or String(w.get("kind")) in ["DROPSHIP", "TURRET"]:
			continue
		if bool(w.get("occupied")) or cm._crew_of(w) != null:
			continue
		if _top_speed_v61(w) < keep:
			continue
		if SeatDoorL2.may_sit(left[0], w, "driver") != "":
			continue
		var dd: float = (left[0] as Node3D).global_position.distance_to((w as Node3D).global_position)
		if dd <= range_m and dd < bd:
			bd = dd
			best = w
	if best == null:
		return 0
	var w2: Node = best
	var roles: Array = []
	for role in seat_roles(w2):
		if not cm.seat_info(w2, String(role)).is_empty():
			roles.append(String(role))
	if roles.has("driver"):
		roles.erase("driver")
		roles.push_front("driver")
	left.sort_custom(func(a, b2): return (a as Node3D).global_position.distance_to((w2 as Node3D).global_position) < (b2 as Node3D).global_position.distance_to((w2 as Node3D).global_position))
	var c = cm._crew_of(w2)
	if c == null:
		c = cm._new_crew(w2, vid(w2), "unsc", [])
		c["squad"] = true
	var n := 0
	var who: Array = []
	for role in roles:
		if left.is_empty():
			break
		var s2: Node = left.pop_front()
		cm._assign(c, s2, String(role))
		if s2.has_meta("crew_job_v58"):
			n += 1
			who.append("%d:%s" % [int(s2.id), String(role)])
	if n == 0:
		return 0
	carpool_v61.append({"veh": w2, "since": d.clock})
	stats.boards_asked = int(stats.boards_asked) + n
	say("SQUAD_CARPOOL veh=%s dist=%.1f riders=%s t=%.2f" % [vid(w2), bd, str(who), d.clock])
	return n


static func _top_speed_v61(v: Node) -> float:
	var t = v.get("tuning")
	return float((t as Dictionary).get("maximum", 0.0)) if t is Dictionary else 0.0


## V61 LOOK2: the car-pool vehicles' crews drive at the player: each tick a car-pool crew's goal (crew_v58._objective reads it) is a point carpool_trail_m behind him, or INF (hold) once the vehicle is
## within carpool_hold_m of him (it coasts to a stop there instead of ramming the vehicle he drives).
func _carpool_follow_v61() -> void:
	var cm = CrewV58.of(d)
	if cm == null:
		return
	var p := _player_pos()
	var yaw: float = trail_yaw()
	var tgt: Vector3 = p + Vector3(sin(yaw), 0.0, cos(yaw)) * float(Look2.value("carpool_trail_m", 18.0))
	var hold_m: float = float(Look2.value("carpool_hold_m", 30.0))
	for i in range(carpool_v61.size() - 1, -1, -1):
		var w = carpool_v61[i].get("veh")
		if w == null or not is_instance_valid(w):
			carpool_v61.remove_at(i)
			continue
		var c = cm._crew_of(w)
		if c == null:
			if d.clock - float(carpool_v61[i].since) > 40.0:
				carpool_v61.remove_at(i)
			continue
		if (c.seats as Dictionary).has("driver"):
			var near: bool = Vector2((w as Node3D).global_position.x - p.x, (w as Node3D).global_position.z - p.z).length() < hold_m
			c["follow_v61"] = Vector3.INF if near else tgt


## V60 SQUAD (navguard_v60; D1: followers 500 m behind re-planned the whole route each 1.5 m, 19-38 ms a call): ONE ROUTE PER SQUAD. A follower
## farther than route_share_m from his slot joins the squad's route (planned once, re-planned only when its goal has moved 10 % of its length) at the
## nearest route point he sees on a free line within 12 m, and walks it: no search of his own. Near his slot, or with no route point in sight, he plans
## his own (inside the path budget). True = he was put on the squad's route.
var route60 := PackedVector3Array()
var route60_goal := Vector3.INF
var route60_len := 0.0
var route60_plans := 0               ## telemetry: squad routes planned
var route60_joins := 0               ## telemetry: follower moves that took the squad's route instead of a search


func _share_route_v60(b, tgt: Vector3, pace: String) -> bool:
	var s: Node3D = b.s
	var p: Vector3 = s.global_position
	if Vector2(tgt.x - p.x, tgt.z - p.z).length() < G60.num("route_share_m", 30.0) or d.nav == null or not d.nav.built:
		return false
	if route60.is_empty() or route60_goal.distance_to(tgt) > maxf(1.5, G60.num("route_replan_frac", 0.1) * route60_len):
		if not d.nav.take_search_v60():
			return false
		route60 = d.nav.find_path(p, tgt)
		route60_goal = tgt
		route60_len = 0.0
		var q0: Vector3 = p
		for q in route60:
			route60_len += Vector2(q.x - q0.x, q.z - q0.z).length()
			q0 = q
		route60_plans += 1
	var best := -1
	var bd := 1e9
	for i in route60.size():
		var dd := Vector2(route60[i].x - p.x, route60[i].z - p.z).length()
		if dd < bd:
			bd = dd
			best = i
	if best < 0 or bd > 12.0:
		return false
	if best + 1 < route60.size() and d.nav.line_free(p, route60[best + 1]):
		best += 1      # already past the nearest point's corner: aim at the next one
	elif not d.nav.line_free(p, route60[best]):
		return false
	var path := PackedVector3Array()
	for i in range(best, route60.size()):
		path.append(route60[i])
	b.move_mode = pace
	b.move_reason = "squad_follow"
	b.move_id += 1
	b.defer_v60 = {}
	b.legs.clear()
	b.legs.append(path[path.size() - 1])
	b.cur_path = path
	b.path_i = 0
	b.moving = true
	b.leg_pause_until = 0.0
	route60_joins += 1
	return true


## The stuck watch: a follower whose slot is far and who made no progress for stuck_s re-plans to a nudged free point (his own seeded RNG).
func _stuck_watch() -> void:
	var now: float = d.clock
	for s in live():
		if CrewV58.riding(s) or s.has_meta("crew_job_v58") or s.brain == null or s.brain._has_target(now):
			prog.erase(int(s.id))
			continue
		var tgt: Vector3 = targets.get(int(s.id), Vector3.INF)
		if tgt == Vector3.INF:
			continue
		var far := Vector2(tgt.x - s.global_position.x, tgt.z - s.global_position.z).length() > float(sub("follow", "stuck_far_m", 2.5))
		var pr: Dictionary = prog.get(int(s.id), {})
		if pr.is_empty() or not far or (pr.p as Vector3).distance_to(s.global_position) > float(sub("follow", "stuck_step_m", 0.25)):
			prog[int(s.id)] = {"p": s.global_position, "t": now}
			side_tries.erase(int(s.id))   # D-24: progress (or a near slot) starts the sidestep count again
			side_gave_up.erase(int(s.id))
			continue
		if side_gave_up.has(int(s.id)):   # D-24: given up: hold (or wait at the pad) until side_hold_s pass, then try again from a clean count
			if now - float(side_gave_up[int(s.id)]) < float(sub("follow", "side_hold_s", 10.0)):
				continue
			side_gave_up.erase(int(s.id))
			side_tries.erase(int(s.id))
		if now - float(pr.t) < float(sub("follow", "stuck_s", 2.0)):
			continue
		var tries: int = int(pr.get("tries", 0)) + 1
		if tries >= int(sub("follow", "unpin_after", 3)) and _pinned(s):
			# a body caught inside a vehicle's hull (a tank rolled onto him: SQUADBOARD human, 23:30) cannot walk out: step him to the nearest clear spot
			# within unpin_m, the depenetration a craft gets (v58_depenetrate); logged
			var spot := _clear_spot(s, float(sub("follow", "unpin_m", 3.0)))
			if spot != Vector3.INF:
				say("SQUAD_UNPIN sid=%d from=%s to=%s t=%.2f" % [int(s.id), str(s.global_position.snapped(Vector3.ONE * 0.01)), str(spot.snapped(Vector3.ONE * 0.01)), now])
				(s as Node3D).global_position = spot
				tries = 0
		if tries >= int(sub("follow", "sidestep_after", 2)):
			# D-V58-SQUAD-22: blocked (not overlapping) by a body the walking grid does not know (a vehicle driven off its parking spot: nav.gd stamps
			# vehicles only where they park), so every grid path runs into it and a nudged slot changes nothing. Walk to a near point he can see clear,
			# the one nearest his slot; repeated, it walks him round the body. He walks there: nobody is moved.
			var st_tr: Dictionary = side_tries.get(int(s.id), {"n": 0, "tried": []})
			if not control_same_side and int(st_tr.n) >= int(sub("follow", "side_give_up", 6)):
				# D-24: the named give-up: logged once; he stops asking (holds where he is; with the player in a craft his slot is the pad: wait_pad)
				side_gave_up[int(s.id)] = now
				sidesteps.erase(int(s.id))
				s.brain._stop_move()
				prog[int(s.id)] = {"p": s.global_position, "t": now}
				say("SQUAD_SIDESTEP_GIVEUP sid=%d after=%d at=%s t=%.2f" % [int(s.id), int(st_tr.n), str(s.global_position.snapped(Vector3.ONE * 0.01)), now])
				continue
			var ss := _sidestep_spot(s, tgt, [] if control_same_side else (st_tr.tried as Array))
			if ss != Vector3.INF:
				st_tr.n = int(st_tr.n) + 1
				(st_tr.tried as Array).append(ss)
				side_tries[int(s.id)] = st_tr
				sidesteps[int(s.id)] = {"p": ss, "until": now + float(sub("follow", "sidestep_s", 3.0))}
				s.brain._stop_move()
				s.brain._move_to(ss, "run", "squad_follow", false)
				plans.append({"t": now, "sid": int(s.id), "from": s.global_position, "to": ss})
				prog[int(s.id)] = {"p": s.global_position, "t": now, "tries": tries}
				stats.stuck_replans = int(stats.stuck_replans) + 1
				say("SQUAD_SIDESTEP sid=%d from=%s to=%s t=%.2f" % [int(s.id), str(s.global_position.snapped(Vector3.ONE * 0.01)), str(ss.snapped(Vector3.ONE * 0.01)), now])
				continue
		var nm := float(sub("follow", "nudge_m", 2.0))
		var q: Vector3 = tgt + Vector3(s.rng.randf_range(-nm, nm), 0.0, s.rng.randf_range(-nm, nm))
		if d.nav != null and d.nav.built:
			q = d.nav.nearest_free(q)
		s.brain._stop_move()
		s.brain._move_to(q, "run", "squad_follow", false)
		targets[int(s.id)] = q
		plans.append({"t": now, "sid": int(s.id), "from": s.global_position, "to": q})
		prog[int(s.id)] = {"p": s.global_position, "t": now, "tries": tries}
		stats.stuck_replans = int(stats.stuck_replans) + 1
		say("SQUAD_UNSTICK sid=%d t=%.2f" % [int(s.id), now])


## The soldier's body overlaps something solid (the world or a vehicle hull): a capsule test at his feet, his own bodies left out.
func _overlaps(s: Node, at: Vector3) -> bool:
	var space := (s as Node3D).get_world_3d().direct_space_state
	var cap := CapsuleShape3D.new()
	cap.radius = 0.3
	cap.height = 1.6
	var q := PhysicsShapeQueryParameters3D.new()
	q.shape = cap
	q.transform = Transform3D(Basis.IDENTITY, at + Vector3.UP * 0.95)
	q.collision_mask = 1 | 4
	var ex: Array[RID] = []
	if s is CollisionObject3D:
		ex.append((s as CollisionObject3D).get_rid())
	for hb in s.get("hitboxes") if s.get("hitboxes") != null else []:
		if hb is CollisionObject3D:
			ex.append((hb as CollisionObject3D).get_rid())
	q.exclude = ex
	return not space.intersect_shape(q, 1).is_empty()


func _pinned(s: Node) -> bool:
	return _overlaps(s, s.global_position)


## The nearest spot within r metres that the walking grid calls free and no body overlaps, or INF.
func _clear_spot(s: Node, r: float) -> Vector3:
	var p: Vector3 = s.global_position
	var step := 0.5
	var rr := step
	while rr <= r:
		for k in 12:
			var a := TAU * float(k) / 12.0
			var c := Vector3(p.x + cos(a) * rr, p.y, p.z + sin(a) * rr)
			if d.nav != null and d.nav.built and not d.nav.is_free_pos(c):
				continue
			if not _overlaps(s, c):
				return c
		rr += step
	return Vector3.INF


## D-V58-SQUAD-24: the soldier's capsule can be swept from p to c without touching the world or a hull (a chest-height ray misses a low tread or skirt).
func _capsule_clear(s: Node, space: PhysicsDirectSpaceState3D, ex: Array[RID], p: Vector3, c: Vector3) -> bool:
	var cap := CapsuleShape3D.new()
	cap.radius = float(sub("follow", "side_cast_r", 0.3))
	cap.height = 1.4
	var q := PhysicsShapeQueryParameters3D.new()
	q.shape = cap
	q.transform = Transform3D(Basis.IDENTITY, p + Vector3.UP * float(sub("follow", "side_cast_y", 0.9)))
	q.motion = Vector3(c.x - p.x, 0.0, c.z - p.z)
	q.collision_mask = 1 | 4
	q.exclude = ex
	var r: PackedFloat32Array = space.cast_motion(q)
	return r.size() >= 1 and r[0] >= 0.999


## D-V58-SQUAD-22: a point at sidestep_m from the soldier, free on the walking grid, with nothing overlapping it and a clear line to it at chest height
## (the world and vehicle hulls, his own bodies left out); of those, the nearest to his slot. INF when none.
func _sidestep_spot(s: Node, tgt: Vector3, tried: Array = []) -> Vector3:
	var p: Vector3 = s.global_position
	var space := (s as Node3D).get_world_3d().direct_space_state
	var ex: Array[RID] = []
	if s is CollisionObject3D:
		ex.append((s as CollisionObject3D).get_rid())
	for hb in s.get("hitboxes") if s.get("hitboxes") != null else []:
		if hb is CollisionObject3D:
			ex.append((hb as CollisionObject3D).get_rid())
	var best := Vector3.INF
	var bd := 1e18
	for rr in sub("follow", "sidestep_m", [2.5, 4.0]):
		for k in 16:
			var a := TAU * float(k) / 16.0
			var c := Vector3(p.x + cos(a) * float(rr), p.y, p.z + sin(a) * float(rr))
			if d.nav != null and d.nav.built and not d.nav.is_free_pos(c):
				continue
			var q := PhysicsRayQueryParameters3D.create(p + Vector3.UP * 0.9, c + Vector3.UP * 0.9, 1 | 4, ex)
			if not space.intersect_ray(q).is_empty() or _overlaps(s, c):
				continue
			var used := false   # D-24: never the same point twice in one stuck spell (a point he was sent to and did not reach is blocked for him)
			for t in tried:
				if Vector2((t as Vector3).x - c.x, (t as Vector3).z - c.z).length() < float(sub("follow", "side_tried_m", 0.75)):
					used = true
					break
			if used:
				continue
			if not control_same_side and not _capsule_clear(s, space, ex, p, c):
				continue
			var dc := Vector2(tgt.x - c.x, tgt.z - c.z).length()
			if dc < bd:
				bd = dc
				best = c
	return best


# ---- Guard --------------------------------------------------------------------------------------------------------------------------------------------

## The nearest known threat to the point (a living Covenant soldier the squad knows of), else a point ahead along the player's facing.
func _threat_from(at: Vector3) -> Vector3:
	var best := Vector3.INF
	var bd := 1e18
	for s in live():
		if s.brain == null:
			continue
		for eid in s.brain.beliefs:
			if Ctc65.is_circle(eid):
				continue   # V65 R7WAVE (alarmone_v65): a squad alarm / heard circle is a place, never an enemy
			var bp: Vector3 = s.brain.beliefs[eid].pos
			var dd := bp.distance_to(at)
			if dd < bd:
				bd = dd
				best = bp
	if best != Vector3.INF:
		return best
	var g = _game()
	var yaw: float = g.player.rotation.y if g != null and g.player != null else 0.0
	return at + Vector3(-sin(yaw), 0.0, -cos(yaw)) * float(sub("guard", "threat_ahead_m", 20.0))


func _release_spots() -> void:
	if d != null and d.tactics != null:
		for sid in spots:
			if int(spots[sid].cover) >= 0 and int(d.tactics.reserved.get(int(spots[sid].cover), -1)) == int(sid):
				d.tactics.reserved.erase(int(spots[sid].cover))
	spots.clear()


## Each guard's spot within radius_m of the guard point: a free tactical cover point (covered against the threat, crouched) first, spaced apart; else an
## open spot on a ring facing the threat (logged fallback=open).
func _plan_guard() -> void:
	_release_spots()
	d.ensure_nav()
	var r := float(sub("guard", "radius_m", 12.0))
	var sp := float(sub("guard", "spacing_m", 2.0))
	var cands: Array = []
	var nodoor61: bool = load("res://fps/v61/squad/loader.gd").flag("squadmove_v61")   # V61 SQUAD (squadmove_v61; CHK-LIGHTDOOR-A card 1): no guard post in a doorway
	var r7deck61: bool = d.nav != null and d.nav.get("r7_floor") == true and load("res://fps/v61/squad/loader.gd").flag("squaddeck_v61")   # V61 SQUAD (CHK3, Boss 3): r7's floor has many decks: guard posts keep their own height
	if d.tactics != null:
		for i in d.tactics.points.size():
			var pp: Vector3 = d.tactics.points[i].pos
			var dd := Vector2(pp.x - guard_point.x, pp.z - guard_point.z).length()
			if dd > r or d.tactics.reserved.has(i):
				continue
			if nodoor61 and load("res://fps/v61/squad/hints.gd").in_door(pp):
				continue
			if r7deck61 and absf(pp.y - guard_point.y) > 3.0:
				continue      # V61 SQUAD (CHK3): on r7's decks a cover point 12 m away in plan can be a deck above or below the guard point
			var cov: bool = d.tactics.covered(i, guard_threat, false)
			var some: bool = cov or _some_cover(d.tactics.points[i])
			if not some:
				continue
			cands.append({"i": i, "pos": pp, "score": (10.0 if cov else 0.0) + 3.0 - dd * 0.2, "cov": cov})
	cands.sort_custom(func(a, b2): return float(a.score) > float(b2.score))
	var chosen: Array = []
	var lv := live()
	for s in lv:
		var pick := {}
		for c in cands:
			var ok := true
			for q in chosen:
				if (q as Vector3).distance_to(c.pos) < sp:
					ok = false
					break
			if ok:
				pick = c
				break
		if not pick.is_empty():
			cands.erase(pick)
			chosen.append(pick.pos)
			spots[int(s.id)] = {"pos": Vector3(pick.pos.x, (float(d.nav.floor_at(pick.pos)) if r7deck61 else 0.0), pick.pos.z), "cover": int(pick.i), "open": false}   # V61 SQUAD (CHK3): the post on its own deck (y 0 sent every guard to the main deck); off r7: 0 as before
			d.tactics.reserve(int(pick.i), int(s.id))
			stats.cover_spots = int(stats.cover_spots) + 1
			say("SQUAD_GUARD_SPOT sid=%d cover=%d facing_threat=%s pos=%s" % [int(s.id), int(pick.i), str(bool(pick.cov)), str(spots[int(s.id)].pos.snapped(Vector3.ONE * 0.01))])
		else:
			var q := _open_spot(chosen, sp)
			chosen.append(q)
			spots[int(s.id)] = {"pos": q, "cover": -1, "open": true}
			stats.open_spots = int(stats.open_spots) + 1
			say("SQUAD_GUARD_SPOT sid=%d fallback=open pos=%s" % [int(s.id), str(q.snapped(Vector3.ONE * 0.01))])
		if s.brain != null:
			s.brain.post = spots[int(s.id)].pos


## A tactical point that hides a crouched soldier from at least one direction (two neighbouring sectors of its crouch table blocked): cover, whichever way the threat is.
func _some_cover(pt: Dictionary) -> bool:
	var tbl: PackedByteArray = pt.c
	var n := tbl.size()
	for k in n:
		if tbl[k] == 1 and tbl[(k + 1) % n] == 1:
			return true
	return false


func _open_spot(taken: Array, sp: float) -> Vector3:
	var to: Vector3 = guard_threat - guard_point
	to.y = 0.0
	var base_a := atan2(to.z, to.x) if to.length() > 0.1 else 0.0
	for rr in sub("guard", "open_ring_m", [3.0, 5.0, 7.0]):
		for k in [0, 1, -1, 2, -2, 3, -3]:
			var a: float = base_a + float(k) * 0.45
			var q: Vector3 = guard_point + Vector3(cos(a), 0.0, sin(a)) * float(rr)
			if d.nav != null and d.nav.built:
				if not d.nav.is_free_pos(q):
					continue
			var ok := true
			for t in taken:
				if (t as Vector3).distance_to(q) < sp:
					ok = false
					break
			if ok:
				return Vector3(q.x, _deck_y61(q), q.z)
	var f: Vector3 = d.nav.nearest_free(guard_point) if d.nav != null and d.nav.built else guard_point
	return Vector3(f.x, _deck_y61(f), f.z)


## V61 SQUAD (CHK3, squaddeck_v61): a guard post's height: the floor under it on r7's decks; 0 on V60's one-height grid (as before).
func _deck_y61(p: Vector3) -> float:
	if d.nav != null and d.nav.get("r7_floor") == true and load("res://fps/v61/squad/loader.gd").flag("squaddeck_v61"):
		return float(d.nav.floor_at(p))
	if MammothFloor.keeps_height(p) and load("res://fps/v61/squad/loader.gd").flag("squadslot_y_v68"): return float(d.nav.floor_at(p))   # MAMMOTH FLOOR (squadslot_y_v68)
	return 0.0


func _decide_guard(b, now: float) -> bool:
	var s: Node = b.s
	if not spots.has(int(s.id)):
		_plan_guard()
	if not spots.has(int(s.id)):
		return false
	var spot: Dictionary = spots[int(s.id)]
	var pos: Vector3 = spot.pos
	b.post = pos
	var dist := Vector2(pos.x - s.global_position.x, pos.z - s.global_position.z).length()
	if dist > 0.8:
		var last: Vector3 = targets.get(int(s.id), Vector3.INF)
		if not b.moving or b.move_reason != "squad_guard" or last == Vector3.INF or last.distance_to(pos) > 0.5:
			b._move_to(pos, "run" if dist > 6.0 else "walk", "squad_guard", int(spot.cover) >= 0)
			targets[int(s.id)] = pos
			plans.append({"t": now, "sid": int(s.id), "from": s.global_position, "to": pos})
	else:
		if b.moving and b.move_reason == "squad_guard":
			b._stop_move()
		s.crouch_goal = 1.0 if int(spot.cover) >= 0 else 0.0
		var face: Vector3 = guard_threat - s.global_position
		face.y = 0.0
		if face.length() > 0.1:
			b.post_facing = face.normalized()
			b.alert_dir = face.normalized()
			b.alert_until = now + 0.5
	return true


# ---- boarding through the crew seat door --------------------------------------------------------------------------------------------------------------

## crew_v58.seat_info: a dropship passenger seat from data ({seat, board, id}), or {}.
static func seat_info(v: Node, role: String) -> Dictionary:
	if not on() or not V58.flag("squad_seats_v58") or v == null or String(v.get("kind")) != "DROPSHIP":
		return {}
	var rows: Array = load("res://fps/v66/craftw1/loader.gd").passenger_rows(String(v.get("actor_id")), (val("passenger_seats", {}) as Dictionary).get(String(v.get("actor_id")), []))   # V66 CRAFTW1 (craftw1_seats_v66): a package craft's own troop seats
	for r in rows:
		if String(r.role) == role or String(r.id) == role:
			return {"seat": Vector3(float(r.seat[0]), float(r.seat[1]), float(r.seat[2])), "board": Vector3(float(r.board[0]), float(r.board[1]), float(r.board[2])), "id": String(r.id)}
	return {}


## crew_v58._board: the door refuses a squad Marine (gauge control only).
static func door_refuses(s) -> bool:
	return control_door_refused and is_member(s)


static func vid(v: Node) -> String:
	if v.get("actor_id") != null and String(v.get("actor_id")) != "":
		return String(v.get("actor_id"))
	return "rover"


## Every seat role of a vehicle, in order (the same tables crew_v58.seat_info reads).
func seat_roles(v: Node) -> Array:
	if v.get("hog") != null and v.hog != null and HogV58.seats_on():
		return HogV58.SEATS.keys()
	if v.get("seats") != null and not (v.seats as Array).is_empty():
		var out: Array = []
		for st in v.seats:
			out.append(String(st.role))
		return out
	var roles: Array = ["driver"]
	if String(v.get("kind")) == "DROPSHIP" and V58.flag("squad_seats_v58"):
		for r in load("res://fps/v66/craftw1/loader.gd").passenger_rows(vid(v), (val("passenger_seats", {}) as Dictionary).get(vid(v), [])):   # V66 CRAFTW1 (craftw1_seats_v66)
			roles.append(String(r.role))
	return roles


func _player_role(v: Node) -> String:
	if v.get("hog") != null and v.hog != null:
		return String(v.hog.role)
	if v.get("role") != null and String(v.get("role")) != "":
		return String(v.get("role"))
	return "driver"


## The roles a crewman (not one of ours) holds or is walking to (R-V58-C-9).
func crew_claims(v: Node) -> Array:
	var cm = CrewV58.of(d)
	var out: Array = []
	if cm == null:
		return out
	var c = cm._crew_of(v)
	if c == null:
		return out
	for role in (c.seats as Dictionary).keys():
		if not is_member((c.seats as Dictionary)[role]):
			out.append(String(role))
	for role in (c.jobs as Dictionary).keys():
		if not is_member((c.jobs as Dictionary)[role]):
			out.append(String(role))
	return out


## possession.enter succeeded: Follow mode boards the free seats, nearest follower first.
static func on_player_seated(game: Node, v: Node) -> void:
	var m = of(game)
	if m == null or not on():
		return
	m.seated_veh = v
	m.wait_pad = (v as Node3D).global_position
	m.board_retry_t = float(sub("board", "retry_s", 2.0))
	say("SQUAD_PLAYER_SEATED veh=%s role=%s t=%.2f" % [vid(v), m._player_role(v), m.d.clock])
	if m.mode == "follow":
		m._assign_seats(v)
		if Look2.flag("carpool_v61"):   # V61 LOOK2: the ones left out look for a vehicle that can keep up
			m._carpool_v61(v)


func _assign_seats(v: Node) -> int:
	if not V58.flag("squad_board_v58"):
		return 0
	var cm = CrewV58.of(d)
	if cm == null:
		return 0
	var c = cm._crew_of(v)
	var taken: Array = [_player_role(v)]
	var claims := crew_claims(v)
	if V58.flag("squad_crew_priority_v58") and not control_no_priority:
		taken.append_array(claims)
	elif not claims.is_empty():
		stats.priority_skips = int(stats.priority_skips) + 1
	if c != null:
		for role in (c.seats as Dictionary).keys():
			if is_member((c.seats as Dictionary)[role]):
				taken.append(String(role))
		for role in (c.jobs as Dictionary).keys():
			if is_member((c.jobs as Dictionary)[role]):
				taken.append(String(role))
	taken.append_array(load("res://fps/v66/bfflight/squad_pilot.gd").taken_roles(c, v))   # V66 BFFLIGHT (bfsquadpilot_v66): while a squad Trooper flies (pilot_v66), the pilot's seat (driver) is taken
	var free: Array = []
	for role in seat_roles(v):
		if not taken.has(String(role)) and not cm.seat_info(v, String(role)).is_empty():
			free.append(String(role))
	if free.is_empty():
		return 0
	var cands: Array = []
	var skipped: Array = []
	for s in live():
		if load("res://fps/v66/bfflight/squad_pilot.gd").flies(c, s):   # V66 BFFLIGHT (bfsquadpilot_v66): the squad pilot of this craft is neither a candidate nor busy
			continue
		if CrewV58.riding(s) or s.has_meta("crew_job_v58"):
			skipped.append("%d:%s" % [int(s.id), "riding %s" % vid(CrewV58.ride_of(s).get("veh")) if CrewV58.riding(s) else "job %s" % str((s.get_meta("crew_job_v58") as Dictionary).get("role"))])
			continue
		var dd: float = (s.global_position as Vector3).distance_to((v as Node3D).global_position)
		if dd <= float(sub("board", "call_m", 45.0)):
			cands.append([dd, s])
	cands.sort_custom(func(a, b2): return float(a[0]) < float(b2[0]))
	if not skipped.is_empty() and cands.size() < free.size():
		say("SQUAD_BOARD_BUSY veh=%s free=%s busy=%s t=%.2f" % [vid(v), str(free), str(skipped), d.clock])
	var n := 0
	for role in free:
		if cands.is_empty():
			break
		var s: Node = cands.pop_front()[1]
		if c == null:
			c = cm._new_crew(v, vid(v), "unsc", [])
			c["squad"] = true
		cm._assign(c, s, String(role))
		n += 1
		stats.boards_asked = int(stats.boards_asked) + 1
		say("SQUAD_BOARD_ASK sid=%d veh=%s role=%s t=%.2f" % [int(s.id), vid(v), String(role), d.clock])
	return n


## possession.exit_vehicle / release: the followers aboard get out one at a time, the first exit_first_s after him, all within exit_window_s.
static func on_player_left(game: Node, v: Node) -> void:
	var m = of(game)
	if m == null or not on() or v == null:
		return
	m.seated_veh = null
	m.wait_pad = Vector3.INF
	say("SQUAD_PLAYER_LEFT veh=%s t=%.2f" % [vid(v), m.d.clock])
	var cm = CrewV58.of(m.d)
	var riders: Array = []
	for s in m.live():
		if CrewV58.riding(s) and CrewV58.ride_of(s).get("veh") == v:
			riders.append(s)
		elif s.has_meta("crew_job_v58") and (s.get_meta("crew_job_v58") as Dictionary).get("veh") == v and cm != null:
			cm._drop_job(s, cm._crew_of(v))
	for cp in m.carpool_v61:   # V61 LOOK2 (carpool_v61): the ones who drove along in another vehicle get out too (one at a time, in the same window)
		var cv_veh = cp.get("veh")
		if cv_veh == null or not is_instance_valid(cv_veh):
			continue
		for s in m.live():
			if CrewV58.riding(s) and CrewV58.ride_of(s).get("veh") == cv_veh:
				riders.append(s)
			elif s.has_meta("crew_job_v58") and (s.get_meta("crew_job_v58") as Dictionary).get("veh") == cv_veh and cm != null:
				cm._drop_job(s, cm._crew_of(cv_veh))
	m.carpool_v61.clear()
	var first := float(sub("board", "exit_first_s", 0.4))
	var window := float(sub("board", "exit_window_s", 2.0))
	var gap: float = (window - first) / float(maxi(riders.size(), 1)) * 0.9
	for i in riders.size():
		var ride_veh: Node = CrewV58.ride_of(riders[i]).get("veh") if Look2.flag("carpool_v61") and CrewV58.riding(riders[i]) else v
		m.exits.append({"t": m.d.clock + first + gap * float(i), "sid": int(riders[i].id), "veh": ride_veh})


func _run_exits() -> void:
	if exits.is_empty():
		return
	var cm = CrewV58.of(d)
	for i in range(exits.size() - 1, -1, -1):
		var e: Dictionary = exits[i]
		if d.clock < float(e.t):
			continue
		exits.remove_at(i)
		var s = soldier(int(e.sid))
		var v: Node3D = e.veh
		if s == null or cm == null or v == null or not is_instance_valid(v) or not CrewV58.riding(s):
			continue
		var c = cm._crew_of(v)
		if c == null:
			continue
		var role := String(CrewV58.ride_of(s).get("role", ""))
		cm._unseat(c, role, "squad_exit")
		stats.exits = int(stats.exits) + 1
		say("SQUAD_EXIT sid=%d veh=%s role=%s t=%.2f" % [int(s.id), vid(v), role, d.clock])
		if (c.seats as Dictionary).is_empty() and (c.jobs as Dictionary).is_empty() and bool(c.get("squad", false)):
			cm._release_vehicle(c, false)
			cm.crews.erase(c)


## crew_v58._board hook: a follower sat down (counted; the vehicle carries the crew manager so the player's exit does not free it under him).
func on_boarded(s: Node, v: Node, role: String) -> void:
	stats.boarded = int(stats.boarded) + 1
	say("SQUAD_BOARDED sid=%d veh=%s role=%s t=%.2f" % [int(s.id), vid(v), role, d.clock])


## Gauge fixture only (a new seed on the same hangar after director.reset): forget the squad (no auto-spawn afterwards; the gauge spawns its own).
func reset_squad() -> void:
	close_menu("reset")
	if marker != null and is_instance_valid(marker):
		marker.queue_free()
	marker = null
	members.clear()
	leader_id = -1
	mode = "idle"
	guard_point = Vector3.INF
	spots.clear()
	targets.clear()
	prog.clear()
	side_tries.clear()
	side_gave_up.clear()
	sidesteps.clear()
	exits.clear()
	seated_veh = null
	wait_pad = Vector3.INF
	_trail_yaw = INF
	tracks.clear()
	plans.clear()
	spawned = true
	for k in stats:
		stats[k] = 0


# ---- snapshot / restore (the on-foot slice has no save: the lead asks Costa about real save and load) --------------------------------------------------

func snapshot() -> Dictionary:
	return {"mode": mode, "leader_id": leader_id, "guard_point": [guard_point.x, guard_point.y, guard_point.z] if guard_point != Vector3.INF else null, "members": members.duplicate()}


func restore(snap: Dictionary) -> void:
	if snap.has("members") and control_drop_field != "members":
		members = (snap.members as Array).duplicate()
		for id in members:
			var s = soldier(int(id))
			if s != null:
				s.set_meta("squad_v58", true)
	if snap.has("leader_id") and control_drop_field != "leader_id" and int(snap.leader_id) != leader_id:
		_set_leader(int(snap.leader_id), "restore")
	if snap.has("guard_point") and control_drop_field != "guard_point":
		var gp = snap.guard_point
		guard_point = Vector3(float(gp[0]), float(gp[1]), float(gp[2])) if gp is Array else Vector3.INF
		if guard_point != Vector3.INF:
			guard_threat = _threat_from(guard_point)
	if snap.has("mode") and control_drop_field != "mode":
		var to := String(snap.mode)
		if to != mode:
			_set_mode(to, "restore")
		elif to == "guard":
			_plan_guard()
