## V70 FLYINFOG PC frame/memory row (C22): the real game's fly-in (tests/v69flyin/ri_flyin.gd row "high": the Drawbridge from the top of the flight box,
## 30 s hands-off on its nose-down line), WINDOWED, every frame's wall time recorded, plus draw calls and static memory. Arms by env REACH_FLYINFOG_V70.
##   godot --path . --script res://tests/v70flyinfog/pc_frames.gd -- --row=high
## Prints  FLYINFOG-FRAMES arm=<on|off> frames N mean M p50 A p95 B p99 C worst D ms; draws p50 E max F; static_mb G; objects H  then the row's own line.
## Fiction: a video game.
extends "res://tests/v69flyin/ri_flyin.gd"

var _ms: Array = []
var _dr: Array = []
var _t0 := 0
var _mem_peak := 0.0


func _process(_delta: float) -> bool:
	var now := Time.get_ticks_usec()
	if _t0 > 0 and _where == "high":
		_ms.append(float(now - _t0) / 1000.0)
		_dr.append(int(RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)))
		_mem_peak = maxf(_mem_peak, float(Performance.get_monitor(Performance.MEMORY_STATIC)) / 1048576.0)
	_t0 = now
	return false


func _finish(verdict: String, text: String) -> void:
	if not done:
		var a := _ms.duplicate()
		a.sort()
		var d := _dr.duplicate()
		d.sort()
		var n := a.size()
		var pick := func(arr: Array, q: float): return arr[clampi(int(q * float(arr.size() - 1)), 0, arr.size() - 1)] if not arr.is_empty() else 0
		var mean := 0.0
		for v in a:
			mean += float(v)
		mean /= float(maxi(1, n))
		print("FLYINFOG-FRAMES arm=%s frames %d mean %.2f p50 %.2f p95 %.2f p99 %.2f worst %.2f ms; draws p50 %d max %d; static_mb %.0f; objects %d" % [
			"on" if load("res://fps/v70/flyinfog/flyinfog.gd").on() else "off", n, mean, float(pick.call(a, 0.5)), float(pick.call(a, 0.95)), float(pick.call(a, 0.99)),
			float(a[n - 1]) if n > 0 else 0.0, int(pick.call(d, 0.5)), int(d[d.size() - 1]) if not d.is_empty() else 0, _mem_peak, int(Performance.get_monitor(Performance.OBJECT_COUNT))])
	super._finish(verdict, text)
