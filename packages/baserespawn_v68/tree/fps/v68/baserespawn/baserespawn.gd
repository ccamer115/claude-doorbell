extends RefCounted
## V68 BASERESPAWN (Costa 10 Dec 2026 01:13Z: died in a bowl near the base and kept respawning at the death spot, killed again by the same unit;
## "I should respawn at the base"). Fiction: a video game.
## THE one reader of data/v68/baserespawn.json. One switch, OFF in the file; env REACH_BASERESPAWN_V68=on|off wins.
## Called by the two death doors (fps/systems/vitals.gd _recover_c1 and fps/v58/foefire_v58.gd _player_up_c1) after their old respawn.
## Old respawn = game.reset_player("demo"): when Recovery.supported_pose refuses the start (ray miss / capsule blocked) it says
## "Review start obstructed; position retained" and the body stays where it died; the deployed-Elephant respawn then picks the Elephant
## nearest the DEATH spot. Here: the player always ends at the base start (review_starts "demo"), or a ring spot round it, or (last) the start forced
## onto the floor under it. Never the death spot.
## Red control (gauges only): switch off.
const PATH := "res://data/v68/baserespawn.json"
const Recovery := preload("res://fps/systems/recovery.gd")

static var _d: Dictionary = {}
static var _flags: Dictionary = {}
static var stats := {"calls": 0, "already": 0, "start": 0, "ring": 0, "forced": 0, "released": 0, "elephant_kept": 0,
	"last_died_at": Vector3.ZERO, "last_at": Vector3.ZERO, "last_way": ""}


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


static func on() -> bool:
	return flag("baserespawn_v68")


## OLDMODEL put-back
static func force_off() -> void:
	_flags["baserespawn_v68"] = false


static func reset() -> void:
	_d = {}
	_flags = {}


## The base start (review_starts "demo": the desert puts Demo.player_start() there = the Firebase Anvil start, 15 m clear of every wall).
static func target(game) -> Dictionary:
	var rs = game.get("review_starts")
	if rs is Dictionary and (rs as Dictionary).has("demo"):
		var s: Dictionary = rs["demo"]
		return {"pos": Vector3(s.position[0], s.position[1], s.position[2]), "yaw": float(s.get("yaw", 0.0))}
	return {}


## The death doors call this after reset_player and the Elephant respawn. elephant_placed = the Elephant respawn moved him.
## true = this moved the player.
static func apply(game, died_at: Vector3, elephant_placed: bool = false) -> bool:
	if not on() or game == null or game.get("player") == null:
		return false
	stats.calls = int(stats.calls) + 1
	stats.last_died_at = died_at
	if elephant_placed and bool(value("elephant_wins", false)):
		stats.elephant_kept = int(stats.elephant_kept) + 1
		return false
	var t := target(game)
	if t.is_empty():
		return false
	var player: CharacterBody3D = game.player
	var pos: Vector3 = t.pos
	var pm = game.get("possession")
	if pm != null and String(pm.get("mode")) != "ON_FOOT" and pm.has_method("release"):
		pm.release()   # still seated (reset_player refused, release_crew off): out first, so the seat's door can't put him back by the wreck
		stats.released = int(stats.released) + 1
	if player.global_position.distance_to(pos) <= float(value("ok_radius_m", 8.0)):
		stats.already = int(stats.already) + 1
		stats.last_at = player.global_position
		stats.last_way = "already"
		return false
	var way := "start"
	var p = Recovery.supported_pose(player, pos)
	if p == null:
		way = "ring"
		var steps := int(value("ring_steps", 12))
		for r in (value("rings_m", [4.0, 7.0, 10.0, 14.0]) as Array):
			for i in steps:
				var a := TAU * float(i) / float(steps)
				p = Recovery.supported_pose(player, pos + Vector3(cos(a) * float(r), 0.0, sin(a) * float(r)))
				if p != null:
					break
			if p != null:
				break
	if p == null:
		way = "forced"
		p = pos
		var space := player.get_world_3d().direct_space_state
		var q := PhysicsRayQueryParameters3D.create(pos + Vector3.UP * 40.0, pos + Vector3.DOWN * 60.0, 1)
		q.exclude = [player.get_rid()]
		var hit := space.intersect_ray(q)
		if not hit.is_empty():
			p = (hit.position as Vector3) + Vector3.UP * 0.05
	stats[way] = int(stats[way]) + 1
	player.global_position = p
	player.velocity = Vector3.ZERO
	if player.get("last_safe") != null:
		player.last_safe = p
	player.rotation.y = float(t.yaw)
	player.reset_physics_interpolation()
	stats.last_at = p
	stats.last_way = way
	if pm != null:
		pm.message = String(value("message", "Respawned at Firebase Anvil"))
	return true
