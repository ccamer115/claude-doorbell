## CPPNOV v2 (cppnov_v68): the desert skirmish exactly as tests/v66desert/des_skirmish.gd runs it, plus readouts that show which of
## November's C++/thread soldier switches really ran, and where the director's tick went. Reads only; changes nothing in the game.
## Same command line as des_skirmish. Fiction: a video game.
##   godot --headless --fixed-fps 60 --path . --script res://tests/v68cppnov/nov_probe.gd -- --n=200 --secs=90 --seed=1 --close=200 --track=res://logs/v68cppnov/x.jsonl
## v2: readouts are snapshotted every 30 frames while the director lives (v1 printed them in _finalize, after the tree had freed it).
## REACH_CPPNOV_CFGFAST=1: the skirmish's seed goes into Cfg's own document instead of override_doc. With override_doc set, every Cfg.doc()
## call deep-copies the whole soldier document (~50 us a call, ~20 calls a frame): a test-only cost the game never pays. Gate: same digest.
extends "res://tests/v66desert/des_skirmish.gd"

var _snap := {}
var _fr := 0
var _peak_alive := 0
var _alive_sum := 0
var _alive_n := 0


func _initialize() -> void:
	super._initialize()
	if OS.get_environment("REACH_CPPNOV_CFGFAST") == "1":
		var sv = Cfg.override_doc.get("seed", null)
		Cfg.override_doc = {}
		Cfg.doc()
		if sv != null:
			Cfg._doc["seed"] = sv
		print("CPPNOV-CFGFAST on (seed %s in Cfg's document, no per-call copy)" % str(sv))


func _process(_dt: float) -> bool:
	_fr += 1
	if _fr % 30 == 0 and d != null and is_instance_valid(d):
		_take()
	return false


func _take() -> void:
	var ek = d.get("_enemy_cache_key")
	var BrS = load("res://fps/v66/brains/brains.gd")
	var st = d.get("stats")
	var alive := 0
	for s in d.soldiers:
		if is_instance_valid(s) and bool(s.alive):
			alive += 1
	_peak_alive = maxi(_peak_alive, alive)
	_alive_sum += alive
	_alive_n += 1
	_snap = {"teams_cached": (ek as Dictionary).size() if ek is Dictionary else -1, "brains_on": BrS.on(), "far_thinks": int(BrS.stats.far_thinks),
		"used": int(BrS.stats.used), "stale": int(BrS.stats.stale), "missing": int(BrS.stats.missing), "ticks": maxi(1, int(d.get("tick_count"))),
		"t_squads_us": int(st.get("t_squads_us", 0)) if st is Dictionary else 0, "t_soldiers_us": int(st.get("t_soldiers_us", 0)) if st is Dictionary else 0,
		"t_relax_us": int(st.get("t_relax_us", 0)) if st is Dictionary else 0, "t_bolts_us": int(st.get("t_bolts_us", 0)) if st is Dictionary else 0}


func _finalize() -> void:
	if _snap.is_empty():
		print("CPPNOV-USED none (no snapshot taken)")
		return
	var t: float = float(_snap.ticks)
	print("CPPNOV-USED enemycache teams_cached=%d brains_on=%s far_thinks=%d used=%d stale=%d missing=%d" % [_snap.teams_cached, str(_snap.brains_on),
		_snap.far_thinks, _snap.used, _snap.stale, _snap.missing])
	print("CPPNOV-PHASES per tick over %d ticks: squads %.3f ms, soldiers %.3f ms, spacing %.3f ms, bolts %.3f ms (wall clock; shares only on a shared hold)" % [
		int(t), _snap.t_squads_us / 1000.0 / t, _snap.t_soldiers_us / 1000.0 / t, _snap.t_relax_us / 1000.0 / t, _snap.t_bolts_us / 1000.0 / t])
	print("CPPNOV-ALIVE peak %d, mean %.0f over %d samples" % [_peak_alive, float(_alive_sum) / maxf(1.0, _alive_n), _alive_n])
