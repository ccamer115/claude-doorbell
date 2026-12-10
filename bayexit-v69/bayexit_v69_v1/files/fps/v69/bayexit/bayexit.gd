## V69 BAYEXIT (bayexit_v69, Costa 10 Dec 2026, V68_2 play): "when I got out of the drawbridge, it put me out to the outside of it, and same with all
## the troops ... when you get out, you want to be inside the vehicle, so you walk out from the back ramp." Everything here is fiction (a video game).
## Cause (cloud probe 10 Dec): the bay exit (bfflight/walkin.gd exit_pose) only ran for a craft in flight_state "parked", and a real landing leaves it
## "flight" (stop() parks it only on 4 gear rays; the pad reads 3), so possession fell back to the ring round the hull (13 m off the nose). Marines got out
## at their seat's boarding point pushed to the nearest free nav cell (crew_v58._unseat), and the squad the fly-in makes at the hand-over spawned round
## the player then nav-pushed off the hull's footprint: all on the sand outside.
## With the switch on, for a walk-in craft (the D77 Drawbridge's bay walk floor) resting on its gear (>= min_gear gear rays, under rest_mps):
##   - the player: the pilot stands up at the front of the bay (walkin's own point); a passenger stands in the aisle beside his seat. On the walk floor, aboard.
##   - a Marine leaving a seat (squad exit, swap, any _unseat): stands in the aisle beside his seat, aboard, and walks the aisle aft and down the ramp to
##     beyond_toe_m past the ramp's toe (spread across), then his brain takes him again from there (IDLE, post = where he stopped).
##   - the squad spawned at the fly-in hand-over: in the aisle behind the player, then the same walk out.
## The walk uses the soldier's own legs (move_goal, gravity, move_and_slide on the walk floor), with the desert floor walk switched to the capsule for it;
## the floor walk takes him back on its own once he stands on open ground (deswalk.after_slide). Anything else (craft in the air, moving, no walk floor,
## the switch off) = the exit before, untouched.
extends RefCounted

const PATH := "res://data/v69/bayexit.json"
const WI := "res://fps/v66/bfflight/walkin.gd"
const FW := "res://fps/v66/floorwalk/floorwalk.gd"
const WALKER_GROUP := "craftw1_walker_v66"
static var _d: Dictionary = {}
static var _loaded := false
static var override: Dictionary = {}
static var _spawn_craft = null           ## the craft squad_spots found (after_spawn reads it)
static var n_active := 0                 ## soldiers walking out now (the soldier tick hook checks this first: 0 = nothing to do)
static var _walk: Dictionary = {}        ## soldier instance id -> {craft, wps (craft local), i, t}
static var stats := {"player_bay": 0, "player_skip": 0, "crew_bay": 0, "spawn_bay": 0, "walk_done": 0, "walk_cap": 0, "walk_lost": 0}


static func _load() -> void:
	if _loaded:
		return
	_loaded = true
	var f := FileAccess.open(PATH, FileAccess.READ)
	if f == null:
		return
	var d = JSON.parse_string(f.get_as_text())
	if d is Dictionary:
		_d = d


static func on() -> bool:
	if override.has("bayexit_v69"):
		return bool(override["bayexit_v69"])
	var env := OS.get_environment("REACH_BAYEXIT_V69").to_lower()
	if env == "on" or env == "1" or env == "true":
		return true
	if env == "off" or env == "0" or env == "false":
		return false
	_load()
	return bool((_d.get("flags", {}) as Dictionary).get("bayexit_v69", false))


static func value(key: String, fallback):
	if override.has(key):
		return override[key]
	_load()
	return (_d.get("values", {}) as Dictionary).get(key, fallback)


## the red control in use (REACH_BAYEXIT_CONTROL), "" in play
static func control() -> String:
	return OS.get_environment("REACH_BAYEXIT_CONTROL").to_lower()


## The craft's walk-in bay node (bfwalkin_v66), or null.
static func _node(craft):
	if craft == null or not is_instance_valid(craft) or not ResourceLoader.exists(WI):
		return null
	var n = load(WI).node_of(craft)
	if n == null or n.get("walk_body") == null:
		return null
	return n


## Resting on its gear: >= min_gear gear rays on the ground and under rest_mps.
static func at_rest(craft) -> bool:
	var v = craft.get("velocity")
	var sp: float = (v as Vector3).length() if v is Vector3 else 0.0
	if craft.get("real_speed") != null:   # the speed it really moves at (can_bail's own rule: an idle craft's velocity can stay stale)
		sp = minf(sp, float(craft.get("real_speed")))
	if sp > float(value("rest_mps", 1.5)):
		return false
	if (craft as Object).has_method("support_count") and int(craft.support_count()) < int(value("min_gear", 2)):
		return false
	return true


## A point on the walk floor (a ray on the walk layer at craft-local x, z), world, or null.
static func _floor_point(craft, n, lx: float, lz: float, b: Dictionary, exclude: Array) -> Variant:
	var g: Vector3 = (craft as Node3D).to_global(Vector3(lx, float(b.floor_y), lz))
	var up: Vector3 = (craft as Node3D).global_basis.y.normalized()
	var q := PhysicsRayQueryParameters3D.create(g + up * 1.0, g - up * 1.0, int(load(WI).WALK_LAYER), exclude)
	var hit: Dictionary = (craft as Node3D).get_world_3d().direct_space_state.intersect_ray(q)
	if hit.is_empty() or hit.collider != n.walk_body or (hit.normal as Vector3).dot(Vector3.UP) < 0.75:
		return null
	return (hit.position as Vector3) + Vector3.UP * 0.045


## The aisle point beside a seat (craft local x, z): aisle_step_m in from the seat toward the bay's centre line, kept inside the bay.
static func _aisle_xz(b: Dictionary, seat_local: Vector3) -> Vector2:
	var cx := (float(b.x0) + float(b.x1)) * 0.5
	var step := float(value("aisle_step_m", 0.6))
	var x := seat_local.x + clampf(cx - seat_local.x, -step, step)
	var z := clampf(seat_local.z, float(b.z0) + 0.4, float(b.z1) - 0.3)
	return Vector2(clampf(x, float(b.x0) + 0.35, float(b.x1) - 0.35), z)


## The troop seat marker nearest a crew seat's own position (craft local), or null.
static func _troop_seat(craft, seat_local) -> Variant:
	if seat_local == null:
		return null
	var best = null
	var bd := INF
	for s in load(WI).seats(craft):
		var dd: float = (s as Vector3).distance_to(seat_local as Vector3)
		if dd < bd:
			bd = dd
			best = s
	return best if bd < 1.5 else null


## possession.gd exit_vehicle(): where the player stands up, or null (the exit before). Pilot: the front of the bay (walkin's point); a passenger: the
## aisle beside his seat. Sets him aboard (no shell collision) on success.
static func player_pose(player: CharacterBody3D, seat) -> Variant:
	if not on() or control() == "noplayer":
		return null
	var n = _node(seat)
	if n == null or not at_rest(seat):
		if n != null:
			stats.player_skip = int(stats.player_skip) + 1
		return null
	var b: Dictionary = n.bay
	if b.is_empty():
		return null
	var role := String(seat.get("role")) if seat.get("role") != null else ""
	var xz := Vector2((float(b.x0) + float(b.x1)) * 0.5, float(b.z0) + 0.7)
	if role != "" and role != "driver" and role != "pilot":
		var sl = (load("res://fps/v58/squad_v58.gd").seat_info(seat, role) as Dictionary).get("seat")   # the craft's own troop seat rows (squad_seats_v58)
		var ts = _troop_seat(seat, sl)
		if ts != null:
			xz = _aisle_xz(b, ts)
	var p = _floor_point(seat, n, xz.x, xz.y, b, [player.get_rid()])
	if p == null:
		return null
	n.set_aboard(player, true)
	stats.player_bay = int(stats.player_bay) + 1
	return p


## crew_v58._unseat(), after the Marine was set down at his boarding point: in a resting walk-in craft he stands in the aisle beside his seat instead and walks
## out the back. true = moved.
static func after_unseat(v, s, seat_local) -> bool:
	if not on() or control() == "nocrew" or s == null or not is_instance_valid(s) or not bool(s.get("alive")):
		return false
	var n = _node(v)
	if n == null or not at_rest(v):
		return false
	var b: Dictionary = n.bay
	if b.is_empty():
		return false
	var ts = _troop_seat(v, seat_local)
	var xz: Vector2 = _aisle_xz(b, ts) if ts != null else Vector2((float(b.x0) + float(b.x1)) * 0.5, float(b.z1) - 1.0)
	var p = _floor_point(v, n, xz.x, xz.y, b, [s.get_rid()])
	if p == null:
		return false
	_board_walk(v, n, s, p)
	stats.crew_bay = int(stats.crew_bay) + 1
	return true


## squad_v58.spawn_squad(): the player stands in a resting walk-in bay (the fly-in hand-over): the squad's spots in the aisle behind him, world; [] = the spawn before.
static func squad_spots(player, count: int) -> Array:
	if not on() or control() == "nospawn" or player == null or not is_instance_valid(player):
		return []
	var craft = _aboard_craft(player)
	_spawn_craft = craft
	if craft == null:
		return []
	var n = _node(craft)
	var b: Dictionary = n.bay
	var lp: Vector3 = (craft as Node3D).to_local((player as Node3D).global_position)
	var cx := (float(b.x0) + float(b.x1)) * 0.5
	var gap := float(value("squad_gap_m", 1.1))
	var out: Array = []
	for i in count:
		var side := -0.55 if i % 2 == 0 else 0.55
		var z := clampf(lp.z + gap * float(1 + i / 2) + 0.4, float(b.z0) + 0.4, float(b.z1) - 0.3)
		var p = _floor_point(craft, n, cx + side, z, b, [(player as PhysicsBody3D).get_rid()])
		if p == null:
			return []
		out.append(p)
	return out


## squad_v58.spawn_squad(), each soldier made on a squad_spots spot: aboard, walking out.
static func after_spawn(s, at: Vector3) -> void:
	if s == null or not is_instance_valid(s) or _spawn_craft == null or not is_instance_valid(_spawn_craft):
		return
	var n = _node(_spawn_craft)
	if n == null:
		return
	_board_walk(_spawn_craft, n, s, at)
	stats.spawn_bay = int(stats.spawn_bay) + 1


## The resting walk-in craft whose bay holds this body, or null.
static func _aboard_craft(body) -> Variant:
	if body == null or not is_instance_valid(body):
		return null
	return _craft_near(body, (body as Node3D).global_position)


static func _craft_near(any, at: Vector3) -> Variant:
	var tree := (any as Node).get_tree()
	if tree == null:
		return null
	for n in tree.root.find_children(load(WI).NODE_NAME, "", true, false):
		var c = n.get_parent()
		if c == null or n.get("walk_body") == null or (c as Node3D).global_position.distance_to(at) > 30.0:
			continue
		if n.inside(at) and at_rest(c):
			return c
	return null


## Stand the soldier on p (aboard: no shell collision; capsule legs so the walk floor holds him) and give him the walk: the aisle, aft to the hinge,
## down the ramp, beyond_toe_m past its toe (spread across by his place in the line).
static func _board_walk(craft, n, s, p: Vector3) -> void:
	if n == null:
		return
	if ResourceLoader.exists(FW):
		load(FW).to_capsule(s, "bayexit")   # before the move: a map-walked body moved by someone else is put back on the ground
	(s as Node3D).global_position = p
	(s as Node3D).basis = Basis(Vector3.UP, (craft as Node3D).rotation.y)
	s.velocity = Vector3.ZERO
	if s.get("capsule") != null and s.capsule != null:
		s.capsule.disabled = false
	if not (s as Node).is_in_group(WALKER_GROUP):
		(s as Node).add_to_group(WALKER_GROUP)
	n.set_aboard(s, true)
	var b: Dictionary = n.bay
	var lp: Vector3 = (craft as Node3D).to_local(p)
	var cx := (float(b.x0) + float(b.x1)) * 0.5
	var k := _walk.size()
	var spread := float(value("spread_m", 1.4))
	var off := 0.0 if k % 3 == 0 else (spread if k % 3 == 1 else -spread)
	var wps: Array = [Vector3(cx, 0.0, lp.z), Vector3(cx, 0.0, float(b.z1) - 0.2), Vector3(cx, 0.0, float(b.toe_z)), Vector3(cx + off, 0.0, float(b.toe_z) + float(value("beyond_toe_m", 4.0)))]
	if control() == "nowalk":
		wps = []
	_walk[(s as Object).get_instance_id()] = {"craft": craft, "n": n, "wps": wps, "i": 0, "t": 0.0, "s": s, "at": (craft as Node3D).global_position}
	n_active = _walk.size()
	if s.get("brain") != null and s.brain != null:
		s.brain.post = Vector3(p.x, 0.0, p.z)


## soldier.gd tick(), after the brain: a soldier walking out of a bay gets his move from the walk (the brain's move this tick is set aside).
static func steer(s, dt: float) -> void:
	var k: int = (s as Object).get_instance_id()
	if not _walk.has(k):
		return
	var w: Dictionary = _walk[k]
	var craft = w.craft
	w.t = float(w.t) + dt
	# the walk is given up if the soldier dies, or the craft lifts off its gear or moves away under him (it took off: the bay is no way out any more)
	if craft == null or not is_instance_valid(craft) or not bool(s.get("alive")) or (craft as Node3D).global_position.distance_to(w.at) > 2.0 			or ((craft as Object).has_method("support_count") and int(craft.support_count()) < int(value("min_gear", 2))):
		_end(s, k, "lost")
		return
	var wps: Array = w.wps
	if int(w.i) >= wps.size():
		_end(s, k, "done")
		return
	if float(w.t) > float(value("walkout_cap_s", 15.0)):
		_end(s, k, "cap")
		return
	var tgt: Vector3 = (craft as Node3D).to_global(wps[int(w.i)])
	var d := Vector3(tgt.x - (s as Node3D).global_position.x, 0.0, tgt.z - (s as Node3D).global_position.z)
	if d.length() < float(value("arrive_m", 0.45)):
		w.i = int(w.i) + 1
		if int(w.i) >= wps.size():
			_end(s, k, "done")
			return
		tgt = (craft as Node3D).to_global(wps[int(w.i)])
		d = Vector3(tgt.x - (s as Node3D).global_position.x, 0.0, tgt.z - (s as Node3D).global_position.z)
	if s.get("brain") != null and s.brain != null and bool(s.brain.moving):   # the brain's own move (the squad following the player) would cap the legs to its path's end
		s.brain._stop_move()
	var sp := float(value("walk_mps", 2.8))
	s.move_goal = d.normalized() * sp
	s.speed_cmd = sp
	s.look_dir = d.normalized()


static func _end(s, k: int, why: String) -> void:
	var w: Dictionary = _walk.get(k, {})
	_walk.erase(k)
	n_active = _walk.size()
	stats["walk_" + why] = int(stats.get("walk_" + why, 0)) + 1
	stats["walk_max_s"] = snappedf(maxf(float(stats.get("walk_max_s", 0.0)), float(w.get("t", 0.0))), 0.1)
	if s == null or not is_instance_valid(s):
		return
	var n = w.get("n")
	if n != null and is_instance_valid(n) and not n.inside((s as Node3D).global_position):
		n.set_aboard(s, false)
		(s as Node).remove_from_group(WALKER_GROUP)
	elif n == null or not is_instance_valid(n):
		(s as Node).remove_from_group(WALKER_GROUP)
	s.move_goal = Vector3.ZERO
	s.look_dir = Vector3.ZERO
	if s.get("brain") != null and s.brain != null:
		s.brain.post = Vector3((s as Node3D).global_position.x, 0.0, (s as Node3D).global_position.z)
		s.brain._set_state("IDLE")


## gauge: who is walking out now
static func walking(s) -> bool:
	return s != null and _walk.has((s as Object).get_instance_id())
