extends SceneTree
const E := {}
func _n() -> int:
	return int(OS.get_environment("REACH_MCOUNT"))
func _initialize():
	var d := {"values": {"a": 1}, "flags": {}}
	var a0 := _n(); var a1 := _n(); var pr := a1 - a0
	var x
	for i in 1000: x = (d.get("values", {}) as Dictionary).get("a", 0)
	var a2 := _n()
	for i in 1000: x = (d.get("values", E) as Dictionary).get("a", 0)
	var a3 := _n()
	for i in 1000: x = d.get("nope", {}).get("los", false)
	var a4 := _n()
	for i in 1000: x = d.get("nope", E).get("los", false)
	var a5 := _n()
	print("CAL2 lit_hit=%.2f const_hit=%.2f lit_miss=%.2f const_miss=%.2f" % [(a2-a1-pr)/1000.0, (a3-a2-pr)/1000.0, (a4-a3-pr)/1000.0, (a5-a4-pr)/1000.0])
	quit()
