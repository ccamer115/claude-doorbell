## V70 WRECKDIG (wreckdig_v70). Fiction: a video game. Shot-down craft dig in and stay; they do not bounce.
## Costa 13 Dec 2026 (G16 play): "the enemy dropships and stuff still bounce around after they hit the ground". Cause: the crash manager's 27 Nov
## scripted hull roll (fps/v66/crash/mgr.gd _roll_start / _tick_roll, data/v66/crash.json "roll", never ratified) throws the hull back up at
## hop_k 0.35 of its fall speed on every slam, lets medium and large hulls tumble end over end or cartwheel, and can run 16 s; a disabled AI
## craft's touchdown skid skips on hard ground too. Costa's 3 Dec rules: wrecks dig in and stay, heavy craft feel heavy.
## How: the crash manager reads its roll / touchdown numbers through n() / nc(); with the switch on, the craft's size class row in
## data/v70/wreckdig.json replaces the named numbers (heavier = no hop, no tumble, sheds speed on each slam, stops sooner). The settled hull is then
## sunk into the ground by the hardest slam's fall speed x dig_per_mps (capped). The one reader of data/v70/wreckdig.json.
## Env REACH_WRECKDIG_V70=on|off wins. OFF = the crash manager exactly (every hook returns the default it was handed, or does nothing).
extends RefCounted

const PATH := "res://data/v70/wreckdig.json"
const AirDmg := preload("res://fps/v66/crash/airdmg.gd")

static var _d: Dictionary = {}
static var _loaded := false
static var _flag := -1
static var force := -1   ## gauges only: 1 on, 0 off, -1 = data / env
static var counters := {"tagged": 0, "slams": 0, "dug": 0, "dig_max_m": 0.0, "skid_ai": 0}


static func _load() -> void:
	if _loaded:
		return
	_loaded = true
	if FileAccess.file_exists(PATH):
		var j = JSON.parse_string(FileAccess.get_file_as_string(PATH))
		if j is Dictionary:
			_d = j


static func on() -> bool:
	if force >= 0:
		return force == 1
	if _flag >= 0:
		return _flag == 1
	_load()
	var v: bool = bool((_d.get("flags", {}) as Dictionary).get("wreckdig_v70", false))
	var env := OS.get_environment("REACH_WRECKDIG_V70").strip_edges().to_lower()
	if env in ["on", "1", "true"]:
		v = true
	elif env in ["off", "0", "false"]:
		v = false
	_flag = 1 if v else 0
	return v


static func _vals() -> Dictionary:
	_load()
	return _d.get("values", {}) as Dictionary


static func _class_row(cls: String) -> Dictionary:
	var r = _vals().get(cls, {})
	return r if r is Dictionary else {}


## _to_wreck, right after the wreck entry is made: the hull remembers its craft's size class (the entry only keeps the craft's node name).
static func tag(e: Dictionary, c) -> void:
	if not on() or c == null:
		return
	e.wd_cls = AirDmg.size_class(c)
	e.wd_fall = 0.0
	counters.tagged = int(counters.tagged) + 1


## A destroyed hull's roll number: the class row's value when the switch is on and the hull is tagged, else the crash manager's own.
static func n(e: Dictionary, key: String, dflt: float) -> float:
	if not on() or not e.has("wd_cls"):
		return dflt
	var r: Dictionary = _class_row(String(e.wd_cls)).get("roll", {})
	return float(r.get(key, dflt))


## A disabled craft's touchdown skid number (touchdown.skip_k / skip_k2 / skips_max): the class row's when no player is aboard (or skid_player is true).
static func nc(m, c, key: String, dflt: float) -> float:
	if not on() or c == null:
		return dflt
	if not bool(_vals().get("skid_player", false)) and m != null and m.has_method("_player_in") and m._player_in(c):
		return dflt
	var r: Dictionary = _class_row(AirDmg.size_class(c)).get("skid", {})
	if not r.has(key):
		return dflt
	counters.skid_ai = int(counters.skid_ai) + 1
	return float(r.get(key, dflt))


## _tick_roll, a ground slam (the fall speed it met the ground at): kept for the dig-in.
static func slam(e: Dictionary, fall: float) -> void:
	if not on() or not e.has("wd_cls"):
		return
	e.wd_fall = maxf(float(e.get("wd_fall", 0.0)), fall)
	counters.slams = int(counters.slams) + 1


## _tick_roll, while the slow hull eases onto its nearest resting side: the turn is about its middle, which lifts its low corner off the ground; it is
## put back down at once (a pivot on the ground), never left to drop and slam again.
static func hold_down(m, e: Dictionary, w: Node3D) -> void:
	if not on() or not e.has("wd_cls") or w == null:
		return
	var gap: float = m._ground_gap_box(w)
	if gap != INF and gap > 0.0 and gap < float(_vals().get("hold_down_max_m", 4.0)):
		w.global_position.y -= gap


## The hull has come to rest on the ground (its lowest point just set onto it): it sinks in by the hardest slam, capped. Returns the metres sunk.
static func settle(e: Dictionary, w: Node3D, fall_v := -1.0) -> float:
	if not on() or not e.has("wd_cls") or w == null:
		return 0.0
	if fall_v >= 0.0:
		e.wd_fall = maxf(float(e.get("wd_fall", 0.0)), fall_v)
	var r := _class_row(String(e.wd_cls))
	var dig := clampf(float(e.get("wd_fall", 0.0)) * float(r.get("dig_per_mps", 0.0)), 0.0, float(r.get("dig_max_m", 0.0)))
	if dig <= 0.0:
		return 0.0
	w.global_position.y -= dig
	e.wd_dug = dig
	counters.dug = int(counters.dug) + 1
	counters.dig_max_m = maxf(float(counters.dig_max_m), dig)
	return dig
