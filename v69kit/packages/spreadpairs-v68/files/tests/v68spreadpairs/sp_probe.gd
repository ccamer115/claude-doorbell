## SPREADPAIRS fight probe: tests/v68cppnov/nov_probe.gd (the desert skirmish + CFGFAST + readouts) plus the pair finder's own counts.
## Same command line as des_skirmish. Fiction: a video game.
extends "res://tests/v68cppnov/nov_probe.gd"


func _finalize() -> void:
	super._finalize()
	var SP = load("res://fps/v68/spreadpairs/spreadpairs.gd")
	var st: Dictionary = SP.stats
	var sc: int = int(st.shadow_checks)
	print("SPREADPAIRS-USED: %s (calls %d, pairs %d, c++ %.3f ms a call, fallback %d)" % ["PASS" if int(st.calls) > 0 else "NONE", int(st.calls),
		int(st.pairs), float(st.us_cpp) / 1000.0 / maxf(1.0, float(st.calls)), int(st.fallback)])
	if sc > 0:
		print("SPREADPAIRS-SAME: %s (%d checks, %d differ%s; per check: loop %.3f ms, c++ incl. gather %.3f ms)" % ["PASS" if int(st.shadow_diff) == 0 else "FAIL",
			sc, int(st.shadow_diff), "" if String(st.first_diff) == "" else ", first " + String(st.first_diff), float(st.shadow_us_gd) / 1000.0 / sc,
			float(st.shadow_us_cpp) / 1000.0 / sc])
