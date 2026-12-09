extends RefCounted
## E2HOLD_V68 (Claude2, 9 Dec 2026; Claude1 review 6255052619). Fiction: a video game.
## PC 42k walk 366 / 43k walk 363: a Dragonfly bomb 26-37 m from the player (radius 14) and, a few hundredths of a second later, the parked Trebuchet E2
## moves 1.19 m and the player standing INSIDE it dies "Crushed by a falling craft". Read in code:
##  1. vehdmg_v58 splash counts a craft from its centre minus about half its size (an E2 is ~34 m long) and an empty parked craft has no team, so the
##     bomb takes its hull to the disable line (airdmg.gd: 20 %): state "disabled", with no look at it being parked.
##  2. deadstick.gd tick then flies it like a craft whose engines died in the air: the glide-path model gives it glide speed at once (E2 top 220 m/s:
##     ~42 m/s), it moves, meets the sand and that is a touchdown: mgr.gd on_touchdown -> _crush(c) with the E2's OWN box, which holds the player
##     walking inside it. Only then does the parked branch ("disabled while parked: it blows up where it stands", Costa 27 Nov) run.
## parkhold_v68: deadstick.gd tick (one marked line) hands a craft disabled while parked straight to on_touchdown with a zero-speed contact (no move);
##   the craft is marked held, and mgr.gd _crush (one marked line) skips a held craft: it did not fall, so it crushes nobody. The rest is the game's own
##   parked branch: everyone out, the craft's blast, a crashed hull.
## aboardcrush_v68: mgr.gd _crush (two marked lines) leaves out the player and any soldier who is ABOARD the crushing craft (craftw1 aboard.gd: walking
##   inside it on its walk floor); a passenger is carried by his craft, never crushed by it. Seated riders were already left out.
## Log (PC 06:18Z: the crash manager has none): REACH_E2HOLD_LOG=1 prints lines starting "E2HOLD " with either switch on or OFF (the hook lines
##   call in every time), so the same run shows the cause chain before and after: "E2HOLD disabled" (the first dead-stick tick of a disabled craft:
##   hull, why, last hit, parked, where), "E2HOLD crush" (each mgr.gd _crush: the craft, where, how far it moved since it was disabled, held or not).
const PATH := "res://data/v68/e2hold/e2hold_v68.json"
const HELD := "e2hold_v68_held"
static var _cfg = null
static var stats := {"held": 0, "crush_skipped_held": 0, "aboard_spared": 0}


static func cfg() -> Dictionary:
	if _cfg == null:
		var d = JSON.parse_string(FileAccess.get_file_as_string(PATH)) if FileAccess.file_exists(PATH) else null
		_cfg = d if d is Dictionary else {}
	return _cfg


static func flag(name: String) -> bool:
	var e := OS.get_environment("REACH_" + name.to_upper()).strip_edges().to_lower()
	if e in ["on", "1", "true"]:
		return true
	if e in ["off", "0", "false"]:
		return false
	return bool(cfg().get(name, false))


## deadstick.gd tick, first lines: true = handled (a craft disabled while parked: no dead-stick motion; straight to the parked branch)
static func log_on() -> bool:
	return OS.get_environment("REACH_E2HOLD_LOG") == "1"


static func parked_hold(c, s: Dictionary) -> bool:
	if c == null or s.has("ds_v"):
		return false
	var parked: bool = String(c.get("flight_state")) == "parked" or (bool(c.get("landed")) and (c.velocity as Vector3).length() < 1.0)
	(c as Object).set_meta("e2hold_v68_p0", (c as Node3D).global_position)
	if log_on():
		print("E2HOLD disabled %s: hull %.0f / %.0f, why %s, last hit '%s', flight_state %s, landed %s, parked %s, at %s; parkhold %s" % [String((c as Node).name), float(s.get("hp", 0.0)),
			float(s.get("max", 0.0)), String(s.get("why", "")), String((s.get("last_src", {}) as Dictionary).get("label", "")), String(c.get("flight_state")), str(c.get("landed")), str(parked),
			str((c as Node3D).global_position.snapped(Vector3.ONE * 0.01)), "on: held, no dead-stick motion" if flag("parkhold_v68") and parked else "off"])
	if not flag("parkhold_v68") or not parked:
		return false
	s.ds_v = 0.0
	s.ds_s = 0.0
	s.ds_agl = 0.0
	s.ds_flare_t = 0.0
	s.ds_stall_t = 0.0
	s.ds_min_s = 0.0
	s.ds_grounded = true
	c.velocity = Vector3.ZERO
	(c as Object).set_meta(HELD, true)
	stats.held = int(stats.held) + 1
	var M = load("res://fps/v66/crash/mgr.gd")
	var m = M.get_for(c.get_meta("cr66_game") if c.has_meta("cr66_game") else null, c)
	if m != null:
		m.on_touchdown(c, {"outcome": "belly", "severity": 0.0, "sink": 0.0, "tilt": 0.0, "ground_frac": 0.0, "worst": "", "slide_mps": 0.0, "normal": Vector3.UP}, null)
	return true


## mgr.gd _crush, first lines: true = this craft did not fall (held where it was parked): it crushes nobody
static func held(c) -> bool:
	if log_on() and c != null and is_instance_valid(c) and c is Node3D:
		var p0 = (c as Object).get_meta("e2hold_v68_p0") if (c as Object).has_meta("e2hold_v68_p0") else null
		print("E2HOLD crush %s at %s: moved %s m since disabled; held %s" % [String((c as Node).name), str((c as Node3D).global_position.snapped(Vector3.ONE * 0.01)),
			("%.4f" % (c as Node3D).global_position.distance_to(p0)) if p0 is Vector3 else "?", str((c as Object).has_meta(HELD) and flag("parkhold_v68"))])
	if c != null and is_instance_valid(c) and (c as Object).has_meta(HELD) and flag("parkhold_v68"):
		stats.crush_skipped_held = int(stats.crush_skipped_held) + 1
		return true
	return false


## mgr.gd _crush: true = `body` is aboard craft `c` (walking inside it: craftw1 aboard.gd's list), so its own craft does not crush it
static func aboard(c, body) -> bool:
	var sw := flag("aboardcrush_v68")
	if (not sw and not log_on()) or c == null or body == null or not is_instance_valid(c) or not is_instance_valid(body):
		return false
	var n = (c as Node).get_node_or_null("CraftW1")
	var is_in: bool = n != null and n.get("aboard") is Dictionary and (n.aboard as Dictionary).has((body as Object).get_instance_id())
	if log_on() and is_in:
		print("E2HOLD aboard %s: %s aboard it %s; aboardcrush %s" % [String((c as Node).name), String((body as Node).name), str(is_in), "on" if sw else "off"])
	if sw and is_in:
		stats.aboard_spared = int(stats.aboard_spared) + 1
		return true
	return false
