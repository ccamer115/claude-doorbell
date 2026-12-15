extends RefCounted
static var acc := {}
static var last_step := -1
static var steps := 0
static func n() -> int:
	return int(OS.get_environment("REACH_MCOUNT"))
static var calls := {}
static func add(k: String, v: int) -> void:
	acc[k] = int(acc.get(k, 0)) + v - 2
	calls[k] = int(calls.get(k, 0)) + 1
static var last_n := -1
static func report() -> void:
	var nn := n()
	if last_n >= 0: print("AA4MC whole_process_per_tick=%.0f" % ((nn - last_n) / 600.0))
	last_n = nn
	var keys := acc.keys()
	keys.sort_custom(func(a, b): return acc[a] > acc[b])
	var s := "AA4MC steps=%d" % steps
	for k in keys:
		s += "  %s=%.0f/%.1f" % [k, float(acc[k]) / maxf(1.0, steps), float(acc[k]) / maxf(1.0, float(calls[k]))]
	print(s)
