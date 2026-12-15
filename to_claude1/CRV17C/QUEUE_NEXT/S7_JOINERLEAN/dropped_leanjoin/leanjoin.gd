## V70 LEANJOIN (leanjoin_v70, refill 29 S7 "lean joiner": laptop 15.4 GB, ~1 GB a peer; measure a joiner at 6 players and trim). Fiction: a video game.
## Measured (cloud, 40c89b29, host + 5 joiners on one machine, tests/v70joinerlean): a joiner holds ~540 MB static (host ~559), RSS ~790 MB,
## +5 MB per extra player. Nothing joiner-only is big: the world (terrain codes 68.7 MB, city meshes, rock and city collision) is needed to
## move and draw, the joiner already runs no AI, and the warm-up keeps are 15 MB. The cost that DOES stack on one machine is CPU: a headless
## joiner (the soak and pair bots: rj_soak, stack_soak, j60_pair, jl_lan) has no vsync and no frame cap, so each one spins a whole core
## (measured ~95 %) and the host on the same machine is starved of cores (its tick slows: harness stutter, not game stutter).
## On: a HEADLESS joiner caps its frames at headless_fps (30; it draws nothing, its physics ticks stay 60). A windowed joiner is untouched
## (Costa 28 Nov, desuncap_v66: "don't add a cap for now"); a windowed same-machine cap is a Costa call, not built.
## The cap goes on at start_join and comes off at stop (the value before is put back).
## Off: as before. data/v70/leanjoin.json flags.leanjoin_v70 (default ON); env REACH_LEANJOIN_V70=on|off wins (read on every call; =off is
## the red and the PLAY_SAFE line).
extends RefCounted

const PATH := "res://data/v70/leanjoin.json"
const NAME := "leanjoin_v70"
static var override := -1   ## gauges: 1 on, 0 off, -1 = env, then data
static var headless_override := -1   ## gauges: 1 = act as headless, 0 = act as windowed, -1 = DisplayServer
static var _d = null
static var _prev := -1   ## Engine.max_fps before the cap (-1 = no cap of ours on)
static var stats := {"capped": 0, "restored": 0}


static func _data() -> Dictionary:
	if _d == null:
		var d = JSON.parse_string(FileAccess.get_file_as_string(PATH)) if FileAccess.file_exists(PATH) else null
		_d = d if d is Dictionary else {}
	return _d


static func on() -> bool:
	if override >= 0:
		return override == 1
	var env := OS.get_environment("REACH_" + NAME.to_upper()).strip_edges().to_lower()
	if env in ["on", "1", "true"]:
		return true
	if env in ["off", "0", "false"]:
		return false
	return bool((_data().get("flags", {}) as Dictionary).get(NAME, false))


static func val(k: String, d: float) -> float:
	return float((_data().get("values", {}) as Dictionary).get(k, d))


static func _headless() -> bool:
	if headless_override >= 0:
		return headless_override == 1
	return DisplayServer.get_name() == "headless"


## session.start_join (one line): a headless joiner's frame cap.
static func joined() -> void:
	if not on() or not _headless() or _prev >= 0:
		return
	var cap := int(val("headless_fps", 30.0))
	if cap <= 0 or (Engine.max_fps > 0 and Engine.max_fps <= cap):
		return
	_prev = Engine.max_fps
	Engine.max_fps = cap
	stats.capped = int(stats.capped) + 1


## session.stop (one line): the cap comes off.
static func left() -> void:
	if _prev < 0:
		return
	Engine.max_fps = _prev
	_prev = -1
	stats.restored = int(stats.restored) + 1


## The desert's desuncap (Engine.max_fps = 0 after the load screen) would lift the cap: put it back (desert_game_node, one line after it).
static func reapply() -> void:
	if _prev >= 0 and on() and _headless():
		Engine.max_fps = int(val("headless_fps", 30.0))
