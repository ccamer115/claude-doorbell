## V68 ROTORSPOOL gauge. Extends the ENGDMG/F1 gauge (tests/v66/enginedmg/test_enginedmg.gd) for its rig: the real dropship controller, real rounds
## through VEHDMG, real keys. Fiction: a video game.
##   godot --headless --fixed-fps 60 --path . --script res://tests/v68/rotorspool/rotorspool.gd -- --arm=<f_spool|f_tune|f_jet|f_rsoff> [--control=<red>]
## Arms (each forces flightdmg_v67 + enginedmg_v66 ON like the F1 arms; rotorspool_v68 ON except f_rsoff):
##   f_spool  Drawbridge in HOVER at 400 m, WING L shot out. ROT-SPOOL: thrust factor ~0.84 at 1 s, ~0.60 at 2.5 s, falling linearly (no step), reaches the
##            share at hit_spool_s. ROT-HOLD: 2 s after that it still gives hit_rotor_share (0.2), not zero. ROT-PHYS: the craft banks toward the dead side
##            by F1's torque (no assist levels it).                         reds: --control=instant (ROT-SPOOL FAIL), --control=zero (ROT-HOLD FAIL)
##   f_tune   hit_spool_s set to 2.0 by override: ~0.60 at 1 s, the share at 2 s (the slider works).                              red: --control=instant
##   f_jet    a craft that is NOT a hover aircraft (crafts list forced to a dummy id): F1's smoothstep to zero is untouched.      red: --control=allcraft
##   f_rsoff  switch OFF: the out engine follows F1.fade_a exactly (to the bit), ending at zero at fade_s.                     red: --control=on
extends "res://tests/v66/enginedmg/test_enginedmg.gd"

const RL := preload("res://fps/v68/rotorspool/loader.gd")
const RS := preload("res://fps/v68/rotorspool/rotorspool.gd")

var rbad: Array = []
var rran: Array = []


func _rcheck(tag: String, ok: bool, msg: String) -> void:
	print(("[PASS] " if ok else "[FAIL] ") + tag + " " + msg)
	rran.append(tag)
	if not ok:
		rbad.append(tag)


func _run() -> void:
	await _f(2)
	# v2 (PC 9 Dec: the data file was missing): the shipped data file is there and holds the defaults (read straight from disk, no override)
	var dj = JSON.parse_string(FileAccess.get_file_as_string(RL.PATH)) if FileAccess.file_exists(RL.PATH) else null
	# fold2 9 Dec: the switch ships ON now, so ROT-DATA checks the data's shape and Costa's signed-off numbers, not the flag's value
	var dflags = dj.get("flags", {}) if dj is Dictionary else {}
	var dok: bool = dj is Dictionary and dflags is Dictionary and (dflags as Dictionary).has("rotorspool_v68") and typeof(dflags["rotorspool_v68"]) == TYPE_BOOL and float(dj.get("values", {}).get("hit_spool_s", 0)) == 5.0 and float(dj.get("values", {}).get("hit_rotor_share", 0)) == 0.2 and dj.get("values", {}).get("modes", null) is Array
	_rcheck("ROT-DATA", dok, "%s present %s, flag key present (%s) + 5 s + 0.2 + modes %s" % [RL.PATH, str(FileAccess.file_exists(RL.PATH)), str(dflags.get("rotorspool_v68", "?")) if dflags is Dictionary else "?", str(dok)])
	RL.override["control"] = control if control != "on" else ""
	RL.override["rotorspool_v68"] = (arm != "f_rsoff") or control == "on"
	match arm:
		"f_spool": await rarm_spool(5.0)
		"f_tune":
			RL.override["hit_spool_s"] = 2.0
			await rarm_spool(2.0)
		"f_jet": await rarm_jet()
		"f_rsoff": await rarm_off()
		_:
			print("ROTORSPOOL-%s: FAIL (unknown arm)" % arm.to_upper())
			quit(2)
			return
	_release_all()
	var line := "ROTORSPOOL-%s: %s (hook calls %d, applied %d, control '%s')" % [arm.to_upper(), "PASS" if rbad.is_empty() else "FAIL " + ",".join(rbad), RS.calls, RS.applied, control]
	print(line)
	quit(0 if rbad.is_empty() else 1)


## record the out engine's thrust factor every tick for `secs`
func _record(c, id: String, secs: float) -> Array:
	var e := _eng(c, id)
	var a: Array = []
	rig.craft = c
	for i in int(secs * 60.0):
		await physics_frame
		a.append(float(e.a))
	rig.craft = null
	return a


func _mono(a: Array) -> bool:
	for i in range(1, a.size()):
		if float(a[i]) > float(a[i - 1]) + 0.0001:
			return false
	return true


func _maxstep(a: Array, upto: int) -> float:
	var m := 0.0
	for i in range(1, mini(upto, a.size())):
		m = maxf(m, absf(float(a[i]) - float(a[i - 1])))
	return m


func rarm_spool(sp: float) -> void:
	# v2 (PC 9 Dec): a WING engine banks the rig craft to 70 deg, the crash manager disables it inside the window and ENGDMG pre() stops updating e.a
	# (the real game hands a disabled craft to the crash rules; that is right). So the curve is read on REAR R (about 4 % of the lift, the craft stays up the
	# whole window, the same choice as F1's own f_fade ramp) and the physics check is a short WING L window, before any disable.
	var share := float(RL.value("hit_rotor_share", 0.2))
	var c := spawn(400.0)
	await _f(30)
	print("ROT actor_id '%s', wants %s" % [str(c.get("actor_id")), str(RS.wants(c))])
	_kill(c, "rear_r")
	var er := _eng(c, "rear_r")
	var a := await _record(c, "rear_r", sp + 2.0)
	var ab := float(er.get("a_blow", 1.0))
	var st_end := AirDmg.state(c)
	var a1 := float(a[59])
	var amid := float(a[int(sp * 30.0) - 1])
	var aend := float(a[mini(a.size() - 1, int(sp * 60.0) + 1)])
	var ahold := float(a[a.size() - 1])
	var exp1 := ab * (1.0 - (1.0 - share) * minf(1.0, 1.0 / sp))
	var expmid := ab * (1.0 - (1.0 - share) * 0.5)
	var step := ab * (1.0 - share) / (sp * 60.0)
	var ms := _maxstep(a, int(sp * 60.0))
	_rcheck("ROT-SPOOL", absf(a1 - exp1) < 0.04 and absf(amid - expmid) < 0.04 and absf(aend - ab * share) < 0.02 and _mono(a) and ms < step * 2.5 + 0.0005,
		"REAR R, spool %.1f s, a_blow %.2f: %.2f at 1 s (want %.2f), %.2f at %.2f s (want %.2f), %.2f at %.1f s (want %.2f), falling %s, max step %.4f (even %.4f), craft %s" % [sp, ab, a1, exp1, amid, sp * 0.5, expmid, aend, sp, ab * share, str(_mono(a)), ms, step, st_end])
	_rcheck("ROT-HOLD", absf(ahold - ab * share) < 0.02 and ahold > 0.0, "%.1f s after the hit the rotor still gives %.2f (want the share %.2f, not 0), craft %s" % [sp + 2.0, ahold, ab * share, st_end])
	rig.craft = null
	game.aircraft.erase(c)
	c.queue_free()
	if arm != "f_spool":
		return
	var w := spawn(400.0)
	await _f(30)
	var bank0 := _roll_deg(w)
	_kill(w, "wing_l")
	var ew := _eng(w, "wing_l")
	await _record(w, "wing_l", 2.0)
	var bank1 := _roll_deg(w)
	var aw := float(ew.a)
	var abw := float(ew.get("a_blow", 1.0))
	var want_w := abw * (1.0 - (1.0 - share) * minf(1.0, 2.0 / sp))
	_rcheck("ROT-PHYS", absf(bank1) > absf(bank0) + 1.0 and absf(aw - want_w) < 0.05, "WING L, 2 s: bank %.1f -> %.1f deg (F1 torque toward the weak rotor; nothing levels it), rotor %.2f (want %.2f), state %s" % [bank0, bank1, aw, want_w, AirDmg.state(w)])


func rarm_jet() -> void:
	RL.override["crafts"] = ["__no_such_craft__"]
	var c := spawn(400.0)
	await _f(30)
	_kill(c, "rear_r")   # v2: REAR R keeps the craft flying the whole fade (a wing engine gets it disabled first; pre() then stops)
	var fs := float(FL.value("fade_s", 4.0))
	var a := await _record(c, "rear_r", fs + 1.0)
	var a1 := float(a[59])
	var af := float(a[mini(a.size() - 1, int(fs * 60.0) + 1)])
	_rcheck("ROT-JET", af == 0.0 and AirDmg.state(c) == "ok" and a1 > 0.5 and RS.applied == 0, "REAR R, not a listed craft: F1 fade kept (%.2f at 1 s, %.2f at %.1f s), rotor rule applied %d times, craft %s" % [a1, af, fs, RS.applied, AirDmg.state(c)])


func rarm_off() -> void:
	var c := spawn(400.0)
	await _f(30)
	_kill(c, "rear_r")   # v2: see rarm_jet
	var e := _eng(c, "rear_r")
	var fs := float(FL.value("fade_s", 4.0))
	# the F1 curve (smoothstep of the engine's own fade, which falls dt / fade_s a tick): what the game did before this package
	var same := true
	var worst := 0.0
	var ab := float(e.get("a_blow", 1.0))
	var last_u := 1.0
	rig.craft = c
	for i in int((fs + 1.0) * 60.0):
		await physics_frame
		var u := float(e.get("fade", 1.0))
		var want := ab * u * u * (3.0 - 2.0 * u)
		worst = maxf(worst, absf(float(e.a) - want))
		same = same and absf(float(e.a) - want) < 0.000001 and (i == 0 or absf((last_u - u) - minf(last_u, 1.0 / 60.0 / fs)) < 0.0001)
		last_u = u
	rig.craft = null
	_rcheck("ROT-OFF", same and float(e.a) == 0.0 and RS.applied == 0, "switch OFF: out engine = F1 fade to the bit %s (worst %.6f), ends %.2f, rotor rule applied %d" % [str(same), worst, float(e.a), RS.applied])
