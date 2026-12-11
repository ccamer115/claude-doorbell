## V59 lane FEELA (hitmarkers_v59, hitsound_v59; R-FQ-A4.5 "a, on every gun including the battle rifle", R-FQ-A4.6 "Only for kill shots or headshots").
## Everything here is fiction (a video game: hit points are numbers in a simulation, guns are sprites and a ray).
##
## ONE door for the player's hit feedback. Every gun the player fires at a soldier (the hand guns through fps/weapons/rifle.gd, the Warthog, the Ghost, the Scorpion's coax through
## director.player_hit, a seat's shot through fps/merge021/host_shots.gd) ends in Soldier.take_damage(shooter_id = -1000, gun = "player_*"). take_damage calls `on_damage` below at
## the end (one marked hook, `# V59 FEELA HITFEED`), so a marker and a sound come from a hit that DID damage to an enemy and from nothing else:
##   - a friendly (UNSC) soldier in the line: take_damage is never reached (the callers return first), so no marker, no sound and (rifle.gd, via `counted`) no count;
##   - a round that wore a closed vehicle's hull (crew_v58.enclosed_hit) never reaches take_damage: no marker, no count;
##   - a wall, a hull, a prop: no soldier, nothing here.
## With hitmarkers_v59 ON the older call sites (V57_2 rifle.gd / V58 director.player_hit group calls `show_hit`) are ignored by the marker node (they marked before the damage
## was known, and marked a hull-worn round); the marker is drawn by `show_hit_v59`, called from here. With it OFF nothing here runs and V58_1 is exactly as it was.
## The sound is the game's own `hit` id (audio.gd; the library's hit_hull file under fps_sounds_v58): a kill shot or a headshot only; an ordinary body hit is silent.
extends RefCounted

const FeelBusF1 := preload("res://fps/v64/feel/feel_bus.gd")   # V64 FEEL1
const L := preload("res://fps/v59/feela/loader.gd")
const V58 := preload("res://fps/v58/loader.gd")
const GROUP := "hitmark_v572"

## Set by fps/merge021/host_shots.gd around a SEAT's shot: it is not the host window's player firing, so this window draws nothing for it (the seat's own window gets its answer).
static var seat_shot := false
## Gauge counters (read-only information): hits that drew a marker, by colour; sounds played; the frame of the last of each.
static var stats := {"marks": 0, "white": 0, "red": 0, "sounds": 0, "friendly_calls": 0}
static var _last_sound_frame := -1
## Gauge control only (HITSOUND soundall): a sound on every hit.
static var control_sound_all := false


static func markers_on() -> bool:
	return L.flag("hitmarkers_v59") and V58.flag("hitmark_all_v58")   # V58 BODYFIX's switch stays the master: with it off the V58 paths draw as they did


## hit_count of a soldier before a shot (rifle.gd keeps it to see whether the shot did damage).
static func snap(victim) -> int:
	if victim != null and is_instance_valid(victim) and victim.get("hit_count") != null:
		return int(victim.get("hit_count"))
	return 0


## 1 when the shot counts as a hit on the soldier. OFF: always 1 (V58_1 counted every shot that reached a soldier body part, a friendly's too).
## ON: 1 only when the victim took damage (take_damage raised its hit_count): never a friendly, never a round a vehicle's hull took.
static func counted(victim, hc_before: int) -> int:
	if not markers_on():
		return 1
	if victim != null and is_instance_valid(victim) and victim.get("hit_count") != null:
		return 1 if int(victim.get("hit_count")) > hc_before else 0
	return 0


## Whether the director / rifle `stats.hits` should also count a round that the hull of a closed vehicle took (V58_1 did: the "150 hits and he never died" of hunt card H3-6).
static func count_hull_round() -> bool:
	return not markers_on()


## The hook in Soldier.take_damage: `killed` = the damage took the soldier to zero. Called for every hit; filters to the player's own hits on an enemy.
static func on_damage(victim, shooter_id: int, gun: String, part: String, killed: bool) -> void:
	if not (L.flag("hitmarkers_v59") or L.flag("hitsound_v59")):
		return
	if shooter_id != -1000 or not gun.begins_with("player_") or seat_shot:
		return
	if FeelBusF1.owns_feedback():   # V64 FEEL1: the feel system draws the x (same shape) and plays its sounds
		return
	if victim == null or not is_instance_valid(victim):
		return
	var team := String(victim.get("team"))
	if team == "unsc" or team == "":
		stats["friendly_calls"] = int(stats["friendly_calls"]) + 1
		return
	var dir = victim.get("director")
	var game = dir.get("game") if dir != null else null
	if game == null or not is_instance_valid(game):
		return
	if markers_on():
		game.get_tree().call_group(GROUP, "show_hit_v59", part)
		stats["marks"] = int(stats["marks"]) + 1
		stats["red" if part == "head" else "white"] = int(stats["red" if part == "head" else "white"]) + 1
	if L.flag("hitsound_v59"):
		var want: bool = (killed and bool(L.value("hitsound", "on_kill", true))) or (part == "head" and bool(L.value("hitsound", "on_headshot", true))) or control_sound_all
		var frame := Engine.get_physics_frames()
		if want and frame != _last_sound_frame:   # a shotgun's pellets are one sound
			_last_sound_frame = frame
			var audio = game.get("audio")
			if audio != null and is_instance_valid(audio):
				audio.play_effect(String(L.value("hitsound", "id", "hit")), float(L.value("hitsound", "level_db", -8.0)))
				stats["sounds"] = int(stats["sounds"]) + 1


## The Kerel boarding scene has no R23 HUD, so no marker node: its rifle (fps/v58/kerel_arms_v58.gd) hit and nothing drew (Rule 10: one game). kerel_arms_v58.setup calls this once (one marked hook)
## and the same marker node the hangar HUD builds goes on the board's HUD layer. A scene that already has one (the R23 HUD) is left alone.
static func attach_marker(board: Node) -> void:
	if not markers_on() or board == null or not is_instance_valid(board):
		return
	if not board.get_tree().get_nodes_in_group(GROUP).is_empty():
		return
	var host: Node = board
	var lb = board.get("l_banner")
	if lb != null and is_instance_valid(lb) and (lb as Node).get_parent() != null:
		host = (lb as Node).get_parent()
	host.add_child(load("res://fps/ui/hitmarker_v572.gd").new())


static func reset_stats() -> void:
	stats = {"marks": 0, "white": 0, "red": 0, "sounds": 0, "friendly_calls": 0}
	_last_sound_frame = -1
