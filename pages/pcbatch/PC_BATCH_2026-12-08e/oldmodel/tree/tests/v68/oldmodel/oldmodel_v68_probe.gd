## OLDMODEL V68 probe (Claude2 L0, 8 Dec 2026; Claude1 PC chain 1, 17:57Z). Fiction: a video game. Headless, a few seconds; changes no file.
## For each of the V68 switches below (six, plus hdgfix_v68 where folded) it checks that tests/operational/test_old_model.gd has a PUTBACK row for it (ROW: the reader loads and has
## the row's back and reset methods), and that the row works (with REACH_<SWITCH>=on: ON reads true; after the row's back it reads false;
## after the row's reset it reads true again). The env is put back at the end.
##   godot --headless --path <tree> --script res://tests/v68/oldmodel/oldmodel_v68_probe.gd
##   ... -- --drop=<switch>   red control: that switch's row is dropped from PUTBACK first (ROW and the switch must go red)
## hdgfix_v68 is checked only where data/v68/hdgfix.json exists (HDGFIX_V68 folded): the PC tree, without it, prints SKIP and checks 6.
## Verdict line: OLDMODEL68: PASS (6 of 6 switches put back) / OLDMODEL68: FAIL (...). fortturret_v68 is the turret thread's (not checked here).
extends SceneTree

const TEST := "res://tests/operational/test_old_model.gd"
const KEYS := ["trbeye_v68", "edgecaps_v68", "unstickdepth_v68", "jetstall_nodouble_v68", "banshee_nohandover_v68", "jets_nohandover_v68", "hdgfix_v68"]
const OPTIONAL := {"hdgfix_v68": "res://data/v68/hdgfix.json"}   ## checked only where the data file exists (HDGFIX_V68 folded)


func _read(k: String) -> bool:
	match k:
		"trbeye_v68":
			return load("res://fps/v66/ffx02/loader.gd").flag(k)
		"edgecaps_v68":
			return load("res://fps/v68/edgecaps/edgecaps.gd").flag(k)
		"unstickdepth_v68":
			return load("res://fps/v61/veh/loader.gd").flag(k)
		"hdgfix_v68":
			return load("res://fps/v68/hdgfix/hdgfix.gd").on()
		"jetstall_nodouble_v68":
			return load("res://fps/v66/bfflight/jetstall.gd").nodouble()
		_:
			return load("res://fps/v68/nohandover/nohandover.gd").flag(k)


func _row_for(rows: Array, k: String) -> Dictionary:
	for r in rows:
		if (r["keys"] as Array).has(k):
			return r
	return {}


func _initialize() -> void:
	var drop := ""
	for a in OS.get_cmdline_user_args():
		if String(a).begins_with("--drop="):
			drop = String(a).substr(7)
	var ts = load(TEST)
	if ts == null:
		print("OLDMODEL68: FAIL (no %s)" % TEST)
		quit(1)
		return
	var rows: Array = (ts.get_script_constant_map().get("PUTBACK", []) as Array).duplicate(true)
	if drop != "":
		rows = rows.filter(func(r): return not (r["keys"] as Array).has(drop))
		print("  RED CONTROL: the PUTBACK row(s) holding %s dropped" % drop)
	print("--- OLDMODEL68: %d PUTBACK rows in %s ---" % [rows.size(), TEST])
	var bad: Array = []
	var n := 0
	for k in KEYS:
		if OPTIONAL.has(k) and not FileAccess.file_exists(String(OPTIONAL[k])):
			print("  [SKIP] %-24s %s not in this tree (not folded here)" % [k, OPTIONAL[k]])
			continue
		n += 1
		var env := "REACH_" + String(k).to_upper()
		var old := OS.get_environment(env)
		var r := _row_for(rows, k)
		if r.is_empty():
			print("  [FAIL] %-24s ROW none" % k)
			bad.append(k + " (no row)")
			continue
		var sc = load(String(r["reader"]))
		if sc == null or not sc.has_method(String(r["back"])) or not sc.has_method(String(r["reset"])):
			print("  [FAIL] %-24s ROW %s has no %s/%s" % [k, r["reader"], r["back"], r["reset"]])
			bad.append(k + " (broken row)")
			continue
		OS.set_environment(env, "on")
		sc.call(String(r["reset"]))
		var on := _read(k)
		sc.call(String(r["back"]))
		var back := _read(k)
		sc.call(String(r["reset"]))
		var again := _read(k)
		if old == "":
			OS.unset_environment(env)
		else:
			OS.set_environment(env, old)
		sc.call(String(r["reset"]))
		var ok := on and not back and again
		print("  [%s] %-24s ROW %s %s/%s; env on: ON %s, after back %s, after reset %s" % ["PASS" if ok else "FAIL", k, String(r["reader"]).get_file(), r["back"], r["reset"], on, back, again])
		if not ok:
			bad.append(k)
	if bad.is_empty():
		print("OLDMODEL68: PASS (%d of %d switches put back)" % [n, n])
	else:
		print("OLDMODEL68: FAIL (%d of %d: %s)" % [bad.size(), n, ", ".join(PackedStringArray(bad))])
	quit(0 if bad.is_empty() else 1)
