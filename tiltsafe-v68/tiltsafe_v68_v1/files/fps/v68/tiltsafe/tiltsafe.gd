extends RefCounted
## V68 TILTSAFE (tiltsafe_v68, 10 Dec 2026; fiction: a video game). See data/v68/tiltsafe.json.
## Hooks: fps/v66/enginedmg/engines.gd _hover_post (the upset-angle disable) and fps/v66/crash/deadstick.gd outcome (the tilt column).
const DATA := "res://data/v68/tiltsafe.json"
static var _data = null
static var stats := {"upsets_skipped": 0, "tilt_capped": 0}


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


## deadstick.gd outcome(): the level (0 belly, 1 hard, 2 fatal) one column gives. ON: the tilt column stops at hard.
static func cap(column: String, lv: int) -> int:
	if column == "tilt" and lv > 1:
		print("TILTSAFE event: touchdown tilt column says FATAL, switch %s -> %s" % ["on" if on() else "off", "hard (climb out)" if on() else "fatal (blows up, all aboard die)"])
	if column == "tilt" and lv > 1 and on():
		stats.tilt_capped = int(stats.tilt_capped) + 1
		return 1
	return lv
