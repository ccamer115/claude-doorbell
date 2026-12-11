## J-20261128-97 (Claude2, 29 Nov 2026): Lane 2 ground feel + guns (#19, #32, #29, #33, #27, #23). The ONE reader of data/v66/l2feel.json.
## Env REACH_<FLAG>=on|off beats the file. Every switch OFF = the tree before J-97. Fiction: a video game.
extends RefCounted

const PATH := "res://data/v66/l2feel.json"
static var _d = null
static var _flags := {}


static func _read() -> Dictionary:
	if _d == null:
		var t := FileAccess.get_file_as_string(PATH)
		var v = JSON.parse_string(t) if t != "" else null
		_d = v if v is Dictionary else {}
	return _d


static func flag(name: String) -> bool:
	if not _flags.has(name):
		var env := OS.get_environment("REACH_" + name.to_upper()).strip_edges().to_lower()
		if env in ["on", "1", "true"]:
			_flags[name] = true
		elif env in ["off", "0", "false"]:
			_flags[name] = false
		else:
			_flags[name] = bool((_read().get("flags", {}) as Dictionary).get(name, false))
	return bool(_flags[name])


## Gauges only: forget the cached switches so a probe can flip them through the environment.
static func reset() -> void:
	_flags.clear()


static func section(name: String) -> Dictionary:
	var s = _read().get(name, {})
	return s if s is Dictionary else {}


static func row(sec: String, id: String) -> Dictionary:
	var r = section(sec).get(id, {})
	return r if r is Dictionary else {}


static func value(sec: String, key: String, d):
	return section(sec).get(key, d)


## A soldier hit for `dmg` (the director's own door, as player_hit, but with the gun's damage instead of one rifle round of 12).
## No friendly fire on the Marines (player_hit's rule). The hit marker as player_hit draws it.
static func hurt_soldier(game, collider: Object, at: Vector3, dmg: float, gun: String) -> bool:
	if game == null or game.get("soldiers") == null or collider == null or not collider.has_meta("m02_soldier"):
		return false
	var victim = collider.get_meta("m02_soldier")
	if victim == null or not is_instance_valid(victim) or not bool(victim.alive) or String(victim.team) == "unsc":
		return false
	if String(victim.team) == "cov":
		game.get_tree().call_group("hitmark_v572", "show_hit", String(collider.get_meta("part", "")))
	var from: Vector3 = game.player.global_position if game.get("player") != null else at
	victim.take_damage(dmg, String(collider.get_meta("part", "")), from, -1000, gun)
	if game.soldiers.get("stats") is Dictionary:
		game.soldiers.stats["hits"] = int(game.soldiers.stats.get("hits", 0)) + 1
	return true
