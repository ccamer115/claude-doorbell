## V70 WAVEMIX gauge (Costa 01:03Z 15 Dec). Headless: godot --headless --path . --script res://tests/v70wavemix/g_wavemix.gd [-- off]
## The real surv.gd _cycle(), inf_cap(), aboard() and the real wavemix.gd cycle()/tick() + survadmit_v70 admission, on a stand-in survival node (not in
## the tree) with the real data (survival_waves.json endless + data/v70/wavemix.json), stand-in pool units (launch / busy / is_free; a transport stub
## carries its load until unload) and stand-in soldiers (team + alive). PC profile (cap 80, ceiling 140).
##   MIX20   the 20:00 cycle: 2 Bombardiers out, a Millipede launches with its 6 aboard (aboard() 6), Dragonflies 10 + Titan Beetles 10 as before
##   RAMP    21:00 / 22:00 / 25:00: Bombardiers 3 / 4 / 4 (first 2 +1 a cycle, never over the pool of 4); Dragonflies / Beetles stay at 10 (poolclamp)
##   HEAVY   2 Dragonflies + 2 Beetles + 4 Bombardiers out: inf_cap = 80 - 4 x 8 = 48 (the Beetle rule, tanks included)          [old: 64]
##   CEIL    60 Marines + 70 Amalgam live, 6 riding in: a pending Millipede (6) WAITS (130 + 6 + 6 > ceiling 140); at 60 + 60 live it goes (132)
##   HOLD    20:00 under a governor hold, 20 reserve slots: the Bombardiers' share (0.2 -> 4, the ramp asks 2) first: 9 + 9 + 2; 24 slots: 2 Bombardiers
##           [old: 10 + 10 + 0: the split gave every slot to the Dragonflies and Beetles, so a held run never saw a tank]
##   WBUDGET wavebudget_v70 ON (Costa 01:41Z: fixed waves), 22:00, a frame the old governor would hold on: Bombardiers still come, capped at 0.2 of the preset's
##           heavy budget (PC 20 -> 4, laptop 5 -> 1), and a Millipede goes; the laptop's Dragonflies + Beetles stay within its 5   [old: 0 tanks, 0 Millipedes]
##   (HOLD pins wavebudget_v70 off for its own row: it tests the old governor path, which wavebudget ON never takes.)
## Default: env/data (ON). `-- off` (red): module override 0, the same as REACH_WAVEMIX_V70=off -> MIX20, RAMP, HEAVY, CEIL FAIL. Fiction: a video game.
extends SceneTree

const WM := preload("res://fps/v70/wavemix/wavemix.gd")
const Surv := preload("res://fps/v67/survival/surv.gd")
var fails := 0
var unit: GDScript
var trs: GDScript
var sol: GDScript
var d: Node


func _initialize() -> void:
	_run.call_deferred()


func _stub(src: String) -> GDScript:
	var g := GDScript.new()
	g.source_code = src
	g.reload()
	return g


func _check(name: String, ok: bool, line: String) -> void:
	if not ok:
		fails += 1
	print("WAVEMIX %-6s %s  %s" % [name, line, "PASS" if ok else "FAIL"])


func _sv() -> Node:
	d = Node.new()
	d.set_script(_stub("extends Node\nvar soldiers: Array = []\nvar squads := {}\n"))
	var game := Node.new()
	game.set_script(_stub("extends Node\nvar soldiers\nvar player\n"))
	game.soldiers = d
	game.player = Node3D.new()
	root.add_child(game)   # in the tree: the stale-soldier rule (crv17c_f1) reads global positions
	game.add_child(d)
	game.add_child(game.player)
	var sv := Node.new()
	sv.set_script(Surv)
	sv.game = game
	sv.cap = 80
	for i in 10:
		sv.bombers.append(unit.new())
		sv.beetles.append(unit.new())
	var ta: Array = []
	var ma: Array = []
	for i in 4:
		ta.append(unit.new())
	for i in 3:
		ma.append(trs.new())
	WM.set_pools(sv, ta, ma)
	return sv


func _live(n: int, unsc := -1) -> void:   ## n live soldiers: unsc Marines (-1 = half), the rest Amalgam
	for s in d.soldiers:
		d.remove_child(s)
		s.free()
	d.soldiers.clear()
	for i in n:
		var s := Node3D.new()
		s.set_script(sol)
		s.team = ("cov" if i % 2 == 0 else "unsc") if unsc < 0 else ("unsc" if i < unsc else "cov")
		d.soldiers.append(s)
		d.add_child(s)


func _free(sv: Node) -> void:
	d = sv.game.soldiers
	_live(0)
	sv.game.free()
	sv.free()


func _run() -> void:
	var red := "off" in OS.get_cmdline_user_args()
	WM.override = 0 if red else -1
	OS.set_environment("REACH_SURVIVAL_PROFILE", "default")
	unit = _stub("extends RefCounted\nvar up := false\nfunc is_free() -> bool:\n\treturn not up\nfunc busy() -> bool:\n\treturn up\nfunc launch() -> void:\n\tup = true\nfunc tick_drive(_dt: float) -> void:\n\tpass\n")
	trs = _stub("extends RefCounted\nvar up := false\nvar n := 0\nfunc is_free() -> bool:\n\treturn not up\nfunc busy() -> bool:\n\treturn up\nfunc aboard() -> int:\n\treturn n\nfunc launch_with(e: Dictionary) -> void:\n\tup = true\n\tfor k in e.load:\n\t\tn += int(e.load[k])\nfunc tick_drive(_dt: float) -> void:\n\tpass\n")
	sol = _stub("extends Node3D\nvar team := \"cov\"\nvar alive := true\n")
	var en: Dictionary = Surv.sec("endless")
	var t0 := Surv.t_of(en.get("at", "20:00"))
	var cyc := maxf(5.0, float(en.get("cycle_s", 60.0)))
	print("WAVEMIX gauge: wavemix_v70 %s (%s); tanks %s; transports %s" % ["ON" if WM.on() else "OFF", "red arm: override 0" if red else "env/data", str(WM.val("tanks").get("pool")), str(WM.val("transports").get("load"))])
	# MIX20 + RAMP
	var sv := _sv()
	_live(20)
	var want_t := [2, 3, 4, 4]
	var steps := [0, 1, 2, 5]
	for i in steps.size():
		sv.clock = t0 + cyc * int(steps[i]) + 1.0
		sv._cycle(en)
		sv.cycle += 1
		if i == 0:
			WM.tick(sv, 2.5)
			var ab: int = sv.aboard()
			_check("MIX20", WM.busy(WM.tanks(sv)) == 2 and WM.busy(WM.transports(sv)) == 1 and ab == 6 and sv.bombers_busy() == 10 and sv.beetles_busy() == 10,
				"20:00: %d Bombardiers out (want 2), %d Millipede out with %d aboard (want 1 / 6), Dragonflies %d Beetles %d (want 10 / 10)" % [WM.busy(WM.tanks(sv)), WM.busy(WM.transports(sv)), ab, sv.bombers_busy(), sv.beetles_busy()])
		else:
			_check("RAMP", WM.busy(WM.tanks(sv)) == int(want_t[i]) and sv.bombers_busy() == 10 and sv.beetles_busy() == 10 and int(sv.stats.want_bombers) <= 10,
				"step %d: %d Bombardiers out (want %d, pool 4), Dragonflies %d / Beetles %d (want 10 / 10)" % [int(steps[i]), WM.busy(WM.tanks(sv)), int(want_t[i]), sv.bombers_busy(), sv.beetles_busy()])
	# HEAVY
	var rv: Dictionary = en.get("heavy_reserve", {})
	var heavies := 2 + 2 + 4
	var want_cap := maxi(mini(80, int(rv.get("min_infantry", 20))), 80 - int(rv.get("infantry_per_heavy", 4)) * heavies)
	var sv2 := _sv()
	sv2.endless_on = true
	for x in sv2.bombers.slice(0, 2) + sv2.beetles.slice(0, 2) + WM.tanks(sv2):
		x.up = true
	_check("HEAVY", sv2.inf_cap() == want_cap and WM.heavies(sv2) == 4,
		"2 Dragonflies + 2 Beetles + 4 Bombardiers out: inf_cap %d (want %d = 80 - %d x 8), wave-mix heavies %d (want 4)" % [sv2.inf_cap(), want_cap, int(rv.get("infantry_per_heavy", 4)), WM.heavies(sv2)])
	_free(sv2)
	_free(sv)
	# CEIL: the soldier ceiling (survadmit_v70 total_max) holds a Millipede; nothing passes it
	var sv3 := _sv()
	sv3.cap = 80   # 60 Marines (the PC squads) + Amalgam: survadmit admits on the ground under the cap, so the all-soldier ceiling is what holds
	var ceil := int(load("res://fps/v70/survadmit/survadmit.gd").total_max(false))
	_live(ceil - 10, 60)
	WM.stats(sv3)["pending"] = 2
	(WM.transports(sv3)[0]).up = true
	(WM.transports(sv3)[0]).n = 6   # one already riding in with 6
	WM.tick(sv3, 2.5)
	var held_ok: bool = WM.busy(WM.transports(sv3)) == 1 and int(WM.stats(sv3).get("transports_held", 0)) == 1
	var total1: int = ceil - 10 + sv3.aboard()
	_live(ceil - 20, 60)
	WM.tick(sv3, 2.5)
	var went: bool = WM.busy(WM.transports(sv3)) == 2
	var total2: int = ceil - 20 + sv3.aboard()
	_check("CEIL", held_ok and went and total1 <= ceil and total2 <= ceil,
		"ceiling %d: at %d live + 6 aboard the next 6 %s (want WAIT), live+aboard %d; at %d live it %s (want GOES), live+aboard %d" % [ceil, ceil - 10, "WAITS" if held_ok else "WENT", total1, ceil - 20, "GOES" if went else "WAITS", total2])
	_free(sv3)
	# HOLD: the old governor path (wavebudget_v70 pinned off for this row; with it on the wave never holds)
	var WB = load("res://fps/v70/wavebudget/wavebudget.gd")
	WB.override = 0
	var got: Array = []
	for slots in [20, 24]:
		var sv4 := _sv()
		_live(10)
		for x in sv4.bombers + sv4.beetles:
			x.up = false
		sv4.cap = int(rv.get("min_infantry", 20)) + slots * int(rv.get("infantry_per_heavy", 4))
		sv4._frame_ms = [float(en.get("governor", {}).get("frame_ms_max", 14.0)) + 20.0]
		sv4.clock = t0 + 1.0
		sv4.cycle = 0
		sv4._cycle(en)
		got.append([sv4.bombers_busy(), sv4.beetles_busy(), WM.busy(WM.tanks(sv4))])
		_free(sv4)
	_check("HOLD", int(got[0][2]) == 2 and int(got[0][0]) + int(got[0][1]) == 18 and int(got[1][2]) == 2 and int(got[0][0]) + int(got[0][1]) + int(got[0][2]) <= 20 and int(got[1][0]) + int(got[1][1]) + int(got[1][2]) <= 24,
		"20:00 under a hold, 20 slots: %d Dragonflies + %d Beetles + %d Bombardiers (want 9 + 9 + 2: the tanks' 0.2 share first); 24 slots: %d + %d + %d (want 2 Bombardiers)" % [got[0][0], got[0][1], got[0][2], got[1][0], got[1][1], got[1][2]])
	WB.override = -1
	# WBUDGET: wavebudget_v70 ON (Costa 01:41Z, the fixed per-preset wave): Bombardiers still come, capped at reserve_share of the preset's budget
	WB.override = 1
	var wbr: Array = []
	for prof in ["default", "laptop"]:
		OS.set_environment("REACH_SURVIVAL_PROFILE", prof)
		var sv5 := _sv()
		_live(10)
		sv5.cap = 80 if prof == "default" else 40
		sv5._frame_ms = [float(en.get("governor", {}).get("frame_ms_max", 14.0)) + 20.0]   # a frame the old governor would hold on: decides nothing now
		for st in [0, 2]:
			sv5.clock = t0 + cyc * st + 1.0
			sv5.cycle = st
			sv5._cycle(en)
		WM.tick(sv5, 2.5)
		wbr.append([sv5.bombers_busy(), sv5.beetles_busy(), WM.busy(WM.tanks(sv5)), WM.busy(WM.transports(sv5))])
		_free(sv5)
	OS.set_environment("REACH_SURVIVAL_PROFILE", "default")
	WB.override = -1
	var wb_pc := int(floor(float(WB.budget(false)) * float(WM.val("tanks").get("reserve_share", 0.2))))
	var wb_lap := int(floor(float(WB.budget(true)) * float(WM.val("tanks").get("reserve_share", 0.2))))
	_check("WBUDGET", int(wbr[0][2]) == mini(4, wb_pc) and int(wbr[1][2]) == mini(4, wb_lap) and int(wbr[0][3]) == 1 and int(wbr[1][3]) == 1 and int(wbr[1][0]) + int(wbr[1][1]) <= WB.budget(true),
		"wavebudget ON, 22:00 (ramp 4 tanks), a frame the governor would hold on: PC %d + %d + %d Bombardiers + %d Millipede (want %d tanks, 1 Millipede); laptop %d + %d + %d + %d (want %d tank, 1 Millipede, Dragonflies + Beetles <= %d)" % [wbr[0][0], wbr[0][1], wbr[0][2], wbr[0][3], mini(4, wb_pc), wbr[1][0], wbr[1][1], wbr[1][2], wbr[1][3], mini(4, wb_lap), WB.budget(true)])
	print("WAVEMIX RESULT: %s (%d fails)%s" % ["PASS" if fails == 0 else "FAIL", fails, (" | RED %s" % ("OK (failed as it must)" if fails > 0 else "BROKEN (did not fail)")) if red else ""])
	quit(0 if (fails == 0) != red else 1)
