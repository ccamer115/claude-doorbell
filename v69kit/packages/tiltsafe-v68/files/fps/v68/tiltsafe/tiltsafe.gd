extends RefCounted
## V68 TILTSAFE (tiltsafe_v68, 10 Dec 2026; fiction: a video game). See data/v68/tiltsafe.json.
## Hooks: fps/v66/enginedmg/engines.gd _hover_post (the upset-angle disable) and fps/v66/crash/deadstick.gd outcome (the tilt column).
const DATA := "res://data/v68/tiltsafe.json"
static var _data = null
static var stats := {"upsets_skipped": 0, "tilt_capped": 0, "soft_landings": 0, "no_hurt": 0, "craft_flips": 0}
static var _hold_t: Dictionary = {}   ## game instance id -> seconds E has been held on a flipped craft


static func on() -> bool:
	if OS.get_environment("REACH_TILTSAFE_CONTROL") == "old":
		return false
	var e := OS.get_environment("REACH_TILTSAFE_V68").to_lower()
	if e == "on":
		return true
	if e == "off":
		return false
	if _data == null:
		_data = {}
		if FileAccess.file_exists(DATA):
			var d = JSON.parse_string(FileAccess.get_file_as_string(DATA))
			if d is Dictionary:
				_data = d
	return bool(((_data as Dictionary).get("flags", {}) as Dictionary).get("tiltsafe_v68", false))


## engines.gd: true = the old rule (past upset_disable_deg the craft is disabled). ON: tilt alone never disables.
static func upset_disables(c = null, why := "") -> bool:
	print("TILTSAFE event: %s tipped past the upset angle (%s), switch %s -> %s" % [String(c.get("actor_id")) if c != null else "?", why, "on" if on() else "off", "keeps flying" if on() else "DISABLED as Engine failure"])   # log line in every build: play logs showed no cause for Costa's 10 Dec deaths
	if on():
		stats.upsets_skipped = int(stats.upsets_skipped) + 1
		return false
	return true


## deadstick.gd outcome(): the level (0 belly, 1 hard, 2 fatal) one column gives. ON (v1.2, Costa 12:17Z "under a certain speed you shouldn't
## take damage, no matter the tilt"): the tilt column counts for nothing, level or severity; sink and ground speed alone decide.
static func cap(column: String, lv: int) -> int:
	if column == "tilt" and lv > 1:
		print("TILTSAFE event: touchdown tilt column says FATAL, switch %s -> %s" % ["on" if on() else "off", "speed decides" if on() else "fatal (blows up, all aboard die)"])
	if column == "tilt" and lv > 0 and on():
		stats.tilt_capped = int(stats.tilt_capped) + 1
		return 0
	return lv


static func _v(key: String, d: float) -> float:
	on()
	return float(((_data as Dictionary).get("values", {}) as Dictionary).get(key, d)) if _data is Dictionary else d


## engines.gd _hover_touchdown: ON = a touch at or under soft_land_mps is a landing whatever the tilt (OFF: also needs tilt <= soft_land_deg).
static func soft_any_tilt(sink: float, soft_mps: float) -> bool:
	if on() and sink <= soft_mps:
		stats.soft_landings = int(stats.soft_landings) + 1
		return true
	return false


## mgr.gd on_touchdown: the share of health everyone aboard loses. ON: an impact (sink and slide together) under no_hurt_mps hurts nobody.
static func hurt(j: Dictionary, h: float) -> float:
	var sp := Vector2(float(j.get("sink", 0.0)), float(j.get("slide_mps", 0.0))).length()
	if on() and sp < _v("no_hurt_mps", 6.0):
		stats.no_hurt = int(stats.no_hurt) + 1
		print("TILTSAFE event: touchdown at %.1f m/s (under %.1f): nobody aboard is hurt" % [sp, _v("no_hurt_mps", 6.0)])
		return 0.0
	return h


## fps/v59/feelb1/flip.gd is_ground(): ON = a craft (family "air") that lies at rest on its side or roof counts too, so FLIPEJECT's rule throws its
## crew out after flip_settle_s and E beside it flips it back (Costa 12:17Z: "if you're upside down and not moving, it should kick you out ... hold E to flip").
## A craft that is down (crashed hull, wreck) or moving is never one.
static func craft_flip(host) -> bool:
	if not on() or host == null or not is_instance_valid(host) or String(host.get("kind")) != "DROPSHIP":
		return false
	var AD = load("res://fps/v66/crash/airdmg.gd")
	if AD.down(host):
		return false
	var v = host.get("velocity")
	return v != null and (v as Vector3).length() < _v("flip_rest_mps", 1.0)


## flip.gd right(): a craft has no pending_pose; it is set straight and stopped here. false = not a craft (the rover path runs).
static func right_craft(host, pose: Transform3D) -> bool:
	if not on() or host.get("pending_pose") != null:
		return false
	(host as Node3D).global_transform = pose
	host.set("velocity", Vector3.ZERO)
	host.set("landed", true)
	stats.craft_flips = int(stats.craft_flips) + 1
	print("TILTSAFE event: craft %s flipped back upright" % String(host.get("actor_id")))
	return true


## flip.gd entries(): a flipped CRAFT is righted by HOLDING E (Costa 12:17Z "halo hold E to flip"; coordinator: match the game's ~1 s holds). Ground vehicles keep their tap.
static func is_craft(h) -> bool:
	return on() and h != null and is_instance_valid(h) and String(h.get("kind")) == "DROPSHIP"


static func hold_entry(h, prompt: String) -> Array:
	return [{"id": "flip_craft", "prio": 15, "kind": "hold", "prompt": "Hold " + prompt + str(h.get("display_name") if h.get("display_name") != null else ""), "host": h}]


## flip.gd tick(): count the hold; at flip_hold_s the craft beside the player is set upright (FLIPEJECT's own right()).
static func hold_tick(game, dt: float) -> void:
	if not on() or game == null or game.get("player") == null:
		return
	var k: int = (game as Object).get_instance_id()
	var UL = load("res://fps/v59/seatdoor/use_list.gd")
	if not UL.held(game, "flip_craft"):
		_hold_t.erase(k)
		return
	_hold_t[k] = float(_hold_t.get(k, 0.0)) + dt
	if float(_hold_t[k]) >= _v("flip_hold_s", 1.0):
		_hold_t.erase(k)
		var FL = load("res://fps/v59/feelb1/flip.gd")
		var h = FL.flipped_near(game, (game.player as Node3D).global_position)
		if is_craft(h):
			FL.right(game, h)
