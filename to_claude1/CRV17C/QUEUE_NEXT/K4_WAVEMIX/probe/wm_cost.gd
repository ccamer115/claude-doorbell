## K4 WAVEMIX frame-cost probe (15 Dec, after the PC K4 row: wavemix ON p95 32.0 / 19.1 ms vs OFF 15.1 / 15.2). Cloud CPU attribution, not PC timing.
## Boots the real survival game like tests/v67surv/probe_surv.gd (gate peak: the clock from REACH_SURVIVAL_START_S) and, over --secs of game clock,
## times every frame by the WALL clock under --fixed-fps 60 (the engine never sleeps, so the wall time between frames = the CPU work of one frame:
## one physics step + one process step; headless = no GPU part). Per frame it also reads the process / physics monitors, active physics bodies,
## collision pairs, nodes, Amalgam alive, Bombardiers and Millipedes out.
## WMC_ARM=off|on|tanks|transports|parked: off = wavemix off (the old wave); on = as shipped; tanks = transports pool 0; transports = tanks pool 0;
##   parked = both pools built but never launched (the pools' standing cost). The arm sets WaveMix's data in memory before the game is built.
## Lines: WMC row <t> ... every 10 s; WMC SUMMARY <arm> ... at the end. Test code only. Fiction: a video game.
extends "res://tests/v67surv/probe_surv.gd"

const WaveMix := preload("res://fps/v70/wavemix/wavemix.gd")
var arm := "on"
var _last_us := 0
var rows: Array = []   ## [wall_ms, proc_ms, phys_ms, active, pairs, nodes, alive, tanks, trans]


func _initialize() -> void:
	arm = OS.get_environment("WMC_ARM") if OS.get_environment("WMC_ARM") != "" else "on"
	if arm == "off":
		WaveMix.override = 0
	else:
		WaveMix.override = 1
		var d: Dictionary = (JSON.parse_string(FileAccess.get_file_as_string(WaveMix.PATH)) as Dictionary).duplicate(true)
		if arm == "tanks":
			d.values.transports.pool = 0
		elif arm == "transports":
			d.values.tanks.pool = 0
		elif arm == "parked":
			d.values.tanks.max = 0
			d.values.tanks.first = 0
			d.values.tanks.add_per_cycle = 0
			d.values.transports.per_cycle = 0
		WaveMix._d = d
	print("WMC arm %s" % arm)
	super._initialize()


func _gate_peak() -> void:
	await _until(maxf(E_AT, surv.clock), 900.0)
	var m0: float = surv.clock
	var w0 := Time.get_ticks_msec()
	_last_us = Time.get_ticks_usec()
	var next_row := m0 + 10.0
	while surv.clock < m0 + secs and (Time.get_ticks_msec() - w0) < int((secs * 8.0 + 120.0) * 1000.0):
		await process_frame
		var now := Time.get_ticks_usec()
		var wall := (now - _last_us) / 1000.0
		_last_us = now
		var t_n := WaveMix.tanks(surv) if surv.has_meta("wavemix_tanks") else []
		var m_n := WaveMix.transports(surv) if surv.has_meta("wavemix_tanks") else []
		rows.append([wall, Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0, Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS) * 1000.0,
			Performance.get_monitor(Performance.PHYSICS_3D_ACTIVE_OBJECTS), Performance.get_monitor(Performance.PHYSICS_3D_COLLISION_PAIRS),
			Performance.get_monitor(Performance.OBJECT_NODE_COUNT), int(surv.alive_cov), WaveMix.busy(t_n), WaveMix.busy(m_n)])
		if surv.clock >= next_row:
			next_row += 10.0
			print("WMC row %s %s" % [surv.mmss(surv.clock), _sum(rows.slice(maxi(0, rows.size() - 600)))])
	print("WMC SUMMARY %s %s (%d frames, %.0f s of clock from %s)" % [arm, _sum(rows), rows.size(), surv.clock - m0, surv.mmss(m0)])
	var s = surv.get_meta("wavemix_stats") if surv.has_meta("wavemix_stats") else {}
	print("WMC STATS %s %s" % [arm, JSON.stringify(s)])


func _sum(r: Array) -> String:
	if r.is_empty():
		return "-"
	var cols := []
	for c in 9:
		var a := []
		for x in r:
			a.append(float(x[c]))
		cols.append(a)
	var w: Array = cols[0].duplicate()
	w.sort()
	var mean := func(a: Array) -> float:
		var t := 0.0
		for x in a:
			t += x
		return t / float(a.size())
	var mx := func(a: Array) -> float:
		var m := -1.0e9
		for x in a:
			m = maxf(m, x)
		return m
	return "wall mean %.2f p50 %.2f p95 %.2f p99 %.2f worst %.1f | proc %.2f phys %.2f | active %.0f pairs %.0f nodes %.0f | alive %.1f (max %.0f) tanks %.2f (max %.0f) millipedes %.2f (max %.0f)" % [
		mean.call(w), w[int(0.5 * (w.size() - 1))], w[int(0.95 * (w.size() - 1))], w[int(0.99 * (w.size() - 1))], w[-1],
		mean.call(cols[1]), mean.call(cols[2]), mean.call(cols[3]), mean.call(cols[4]), mean.call(cols[5]),
		mean.call(cols[6]), mx.call(cols[6]), mean.call(cols[7]), mx.call(cols[7]), mean.call(cols[8]), mx.call(cols[8])]
