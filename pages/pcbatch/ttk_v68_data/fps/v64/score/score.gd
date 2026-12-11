## V64 lane FEEL2S (score_v64): the score's doors into the game. Everything here is fiction (a video game: points are numbers on a HUD).
##   on_damage(victim, shooter_id, pool_before)  from Soldier.take_damage (one marked line, `# V64 FEEL2S`): a player's damage on a soldier, clamped to what it took
##                                               off the shield + health (never the overkill: the vehicle blast passes 10000)
##   on_death(director, victim, killer_id)       from Director.on_death (one marked line): kill, assist and spot-assist events
##   poll_vehicles(game)                         from the FEEL2S node each physics step: who sits in each land vehicle (crewed-in-the-last-10-s), the player's hull
##                                               damage, and the wreck (vehicle points). No hook in the vehicle code.
## The player is shooter id -1000 on every path (the hand guns, the vehicle guns through director.player_hit, the tank shells, the grenades, a seat's shot through
## host_shots.gd); his seat is PointsV58.seat_now() (the host referee sets it around a seat's shot), his side SeatDoor.body_team(game.player).
## Events go out through the FEEL2S node's `score_event(ev)` (group v64_score), ev = {victim: String, points: int, kind: "kill"|"assist"|"spot_assist"|"vehicle",
## by_player: bool, seat, victim_id, victim_kind}. With score_v64 off nothing here runs. Nothing under sim/ reads any of it.
extends RefCounted

const L := preload("res://fps/v64/score/loader.gd")
const Shared := preload("res://fps/v64/score/shared.gd")
const SpotL := preload("res://fps/v64/spot/loader.gd")
const PointsV58 := preload("res://fps/points/points.gd")
const SeatDoor := preload("res://fps/v59/seatdoor/door.gd")
const CrewV58 := preload("res://fps/v58/crew_v58.gd")
const VehDmg := preload("res://fps/v58/vehdmg_v58.gd")

static var node: Node = null            ## the live FEEL2S node (fps/v64/score/node.gd), null in a headless rules gauge
static var events: Array = []            ## the last 64 events (gauges read it)
static var stats := {"damage_rows": 0, "kills": 0, "assists": 0, "spot_assists": 0, "vehicles": 0, "deaths_seen": 0}
static var control_hook_off := false    ## gauge control only: the death hook scores nothing (SCOREHOOK must go red)
static var control_nocrew := false      ## gauge control only: the vehicle poll never stamps who sits in a vehicle (SCOREVEHREAL must go red)
static var _veh: Dictionary = {}        ## vehicle id -> {taken, done}


static func on() -> bool:
	return L.on()


static func reset() -> void:
	events.clear()
	_veh.clear()
	stats = {"damage_rows": 0, "kills": 0, "assists": 0, "spot_assists": 0, "vehicles": 0, "deaths_seen": 0}
	control_hook_off = false


static func player_team(game) -> String:
	if game != null and is_instance_valid(game) and game.get("player") != null:
		return SeatDoor.body_team(game.player)
	return "unsc"


static func _game_of(victim) -> Node:
	var d = victim.get("director") if victim != null else null
	return d.get("game") if d != null and is_instance_valid(d) else null


static func _spots():
	return Shared.spots if SpotL.on() else null


## Soldier.take_damage, after the damage is applied: pool_before = shield + hp before this hit.
static func on_damage(victim, shooter_id: int, pool_before: float) -> void:
	if not on() or shooter_id != -1000 or victim == null:
		return
	var took: float = pool_before - (maxf(0.0, float(victim.shield)) + maxf(0.0, float(victim.hp)))
	if took <= 0.0:
		return
	Shared.score.add_damage(victim.get_instance_id(), PointsV58.seat_now(), player_team(_game_of(victim)), took, Shared.now)
	stats["damage_rows"] = int(stats["damage_rows"]) + 1


## Director.on_death.
static func on_death(director, victim, killer_id: int) -> void:
	if not on() or control_hook_off or victim == null:
		return
	stats["deaths_seen"] = int(stats["deaths_seen"]) + 1
	var game = director.get("game") if director != null else null
	var seat := PointsV58.seat_now() if killer_id == -1000 else ""
	var pool := float(victim.max_shield) + float(victim.max_hp)
	var evs: Array = Shared.score.soldier_killed(victim.get_instance_id(), String(victim.type_id), String(victim.team), pool, seat, player_team(game), _spots(), Shared.now)
	_publish(evs, _soldier_name(victim), String(victim.type_id))


static func _soldier_name(s) -> String:
	var ty := String(s.type_id).replace("cov_", "").replace("unsc_", "")
	return "%s %d" % [ty.capitalize(), int(s.id)]


static func vehicle_name(v) -> String:
	var dn = v.get("display_name")
	if dn != null and String(dn) != "":
		return String(dn)
	return VehDmg.vid(v).capitalize()


## The side sitting in a vehicle now ("" = nobody): the player in a seat, or a crew soldier riding it.
static func seated_team(game, v) -> String:
	for r in SeatDoor.riders(game, v):
		var b = r.body
		if b == null or not is_instance_valid(b):
			continue
		if game != null and b == game.get("player"):
			return player_team(game)
		if b.get("alive") == true and CrewV58.riding(b):
			return String(b.team)
	return ""


## Every physics step from the node: crew stamps, the player's hull damage, wrecks.
static func poll_vehicles(game) -> void:
	if not on() or not VehDmg.on():
		return
	for v in VehDmg.all_vehicles(game):
		var key: int = v.get_instance_id()
		var rec: Dictionary = _veh.get(key, {"taken": 0.0, "done": false})
		var st: Dictionary = v.get_meta("vd_v58") if v.has_meta("vd_v58") else {}
		var taken: float = float(st.get("taken", 0.0))
		if taken > float(rec.taken):
			var src: Dictionary = st.get("last_src", {})
			if int(src.get("id", -1)) == -1000:
				Shared.score.add_damage(key, PointsV58.local_seat, player_team(game), taken - float(rec.taken), Shared.now)
				stats["damage_rows"] = int(stats["damage_rows"]) + 1
		elif taken < float(rec.taken):
			rec.done = false      # repaired
		rec.taken = taken
		if VehDmg.wrecked(v):
			if not bool(rec.done):
				rec.done = true
				var src2: Dictionary = st.get("last_src", {})
				var seat := PointsV58.local_seat if int(src2.get("id", -1)) == -1000 else ""
				var evs: Array = Shared.score.vehicle_killed(key, VehDmg.vid(v), VehDmg.max_hp(v), seat, String(src2.get("team", "")), _spots(), Shared.now)
				_publish(evs, vehicle_name(v), VehDmg.vid(v))
		else:
			rec.done = false
			if not control_nocrew:
				Shared.score.note_crew(key, seated_team(game, v), Shared.now)
		_veh[key] = rec


static func _publish(evs: Array, victim_name: String, victim_kind: String) -> void:
	for e in evs:
		var ev := {"victim": victim_name, "points": int(e.points), "kind": String(e.kind), "by_player": String(e.seat) == PointsV58.local_seat,
			"seat": String(e.seat), "victim_id": int(e.victim), "victim_kind": victim_kind, "t": Shared.now}
		match String(e.kind):
			"kill":
				stats["kills"] = int(stats["kills"]) + 1
			"assist":
				stats["assists"] = int(stats["assists"]) + 1
			"spot_assist":
				stats["spot_assists"] = int(stats["spot_assists"]) + 1
			"vehicle":
				stats["vehicles"] = int(stats["vehicles"]) + 1
		events.append(ev)
		if events.size() > 64:
			events.pop_front()
		if node != null and is_instance_valid(node):
			node.emit_event(ev)
