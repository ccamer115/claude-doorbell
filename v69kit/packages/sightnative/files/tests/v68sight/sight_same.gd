## V68 SIGHTNATIVE probe (9 Dec 2026). Fiction: a video game. Values only (no timing): runs the desert skirmish (tests/v66desert/des_skirmish.gd, same
## args) and, once the director's clock passes --secs minus 1 s (the same tick in every arm), prints what the sight checks and the feet hearing scan did,
## plus a digest of the fight's state at that tick. (Not in _finalize: Godot frees the scene before _finalize runs.)
##   godot --headless --fixed-fps 60 --path . --script res://tests/v68sight/sight_same.gd -- --n=200 --secs=60 --seed=1 --close=60
## Lines printed:
##   SIGHTNATIVE-COST  per-tick work (sight checks, GDScript _can_see calls, native calls, rays, ray-query objects made, hearing iterations)
##   SIGHTNATIVE-SAME  (REACH_SIGHTNATIVE_SHADOW=1) every C++ answer against the GDScript answer: PASS = 0 diffs and enough compared, else FAIL
##   SIGHTNATIVE-NONSOLDIER  _can_see calls on non-soldier targets (turrets, player, proxies, craft): must match between on and off arms
##   SIGHTNATIVE-DIGEST  a hash of every soldier's final position/health + the director's shot/hit/kill/ray counts: the on and off arms must match
## The arms and verdicts are run by tools/run_sight_probe.py.
extends "res://tests/v66desert/des_skirmish.gd"

const SN := preload("res://fps/v68/sightnative/sightnative.gd")


var _reported := false


func _process(_dt: float) -> bool:
	if not _reported and d != null and is_instance_valid(d) and float(d.clock) >= secs - 1.0:
		_reported = true
		_report()
	return false


func _report() -> void:
	var st: Dictionary = SN.stats
	var ticks: int = maxi(1, int(d.tick_count)) if d != null else 1
	var mode := "shadow" if SN.shadow else ("on" if SN.sight_live() else "off")
	var hmode := "on" if (not SN.shadow and SN.flag("hearnative_v68") and SN.kern() != null) else ("shadow" if SN.shadow else "off")
	print("SIGHTNATIVE-COST sight=%s hear=%s control=%s ticks=%d | per tick: perceives %.2f, checks %.2f, gd_can_see %.2f, native_calls %.2f, rays %.2f, ray_query_objects %.2f | hearing per tick: scans %.2f, gd_iterations %.2f, native %.2f | totals %s" % [
		mode, hmode, SN.control, ticks, st.perceives / float(ticks), st.cands / float(ticks), st.gd_calls / float(ticks), st.native_calls / float(ticks),
		st.rays / float(ticks), st.query_objects / float(ticks), st.hear_scans / float(ticks), st.hear_gd_iter / float(ticks), st.hear_native / float(ticks), JSON.stringify(st)])
	if SN.shadow:
		var ok: bool = SN.kern() != null and int(st.shadow_diff) == 0 and int(st.shadow_budget_diff) == 0 and int(st.hear_shadow_diff) == 0 and int(st.shadow_cands) >= 500 and int(st.shadow_budget_checks) >= 100
		print("SIGHTNATIVE-SAME: %s (compared %d answers in %d thinks, %d differ; ray budget compared %d times, %d differ; hearing %d dropped; library %s; first diff '%s')" % [
			"PASS" if ok else "FAIL", st.shadow_cands, st.shadow_checks, st.shadow_diff, st.shadow_budget_checks, st.shadow_budget_diff, st.hear_shadow_diff,
			"loaded" if SN.kern() != null else "MISSING", st.first_diff])
	print("SIGHTNATIVE-NONSOLDIER gd_can_see_on_nonsoldiers=%d" % int(st.gd_nonsoldier))
	if d != null:
		var parts := PackedStringArray()
		for s in d.soldiers:
			parts.append("%s:%s:%s:%s" % [str(s.id), var_to_str((s as Node3D).global_position), str(s.get("health")), str(s.alive)])
		for k in ["shots", "hits", "head_hits", "kills", "los_rays"]:
			parts.append("%s=%s" % [k, str(d.stats.get(k, 0))])
		var dig := ";".join(parts).sha256_text().substr(0, 16)
		print("SIGHTNATIVE-DIGEST %s soldiers=%d shots=%s hits=%s kills=%s los_rays=%s" % [dig, d.soldiers.size(), str(d.stats.get("shots", 0)), str(d.stats.get("hits", 0)), str(d.stats.get("kills", 0)), str(d.stats.get("los_rays", 0))])
