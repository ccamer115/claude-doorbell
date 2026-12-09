extends SceneTree
## SHELLOPEN ADD3 Drawbridge: the REAL dropship controller (fps/actors/dropship/controller.gd) set up headless with the D77 Pelican row
## (fps/v66/crash/pelican77.gd row(), REACH_PELICAN77_V66=on) in an empty world. Its setup() runs the ADD3 hook line (tools/hook_shottri_add3.py):
## with shottri_pelican_v68 on, the shot body must be built on the real 40 hitbox parts (arg want=built, default), and with the switch off or the hook
## out, not (want=none). Then 180 ticks: if vehsweep's clip node is on this craft (vehsweep_clips_v66 + vehsweep_pelican_v66), it moves the gear (no
## ground under it) and the shot body follows: shape transforms set (reported, not gated). Claude2, 9 Dec 2026. Fiction: a video game.
func _initialize() -> void:
	create_timer(300.0).timeout.connect(func(): print("D77REAL: FAIL watchdog"); quit(3))
	_run.call_deferred()


func _run() -> void:
	var want := "built"
	for x in OS.get_cmdline_user_args():
		if x.begins_with("want="):
			want = x.substr(5)
	var ST = load("res://fps/v68/shottri/shottri.gd")
	var w := Node3D.new()
	root.add_child(w)
	var c = CharacterBody3D.new()
	c.set_script(load("res://fps/actors/dropship/controller.gd"))
	w.add_child(c)
	var t: Dictionary = (load("res://fps/v66/crash/pelican77.gd").row() as Dictionary).duplicate(true)
	t["pelican77_v66"] = true
	if not t.has("spawn"):
		t["spawn"] = [0, 40, 0]
	if not t.has("yaw"):
		t["yaw"] = 0.0
	c.setup(t)
	for k in 5:
		await physics_frame
	var st = c.get_meta(ST.META) if c.has_meta(ST.META) else null
	var built: bool = st is Dictionary
	var hook := FileAccess.get_file_as_string("res://fps/actors/dropship/controller.gd").contains('load("res://fps/v68/shottri/shottri.gd").attach(self)')
	var clip: Node = c.get_node_or_null("VehSweepClips")
	var m0 := int(ST.stats.moved)
	for k in 180:
		await physics_frame
	var ok := built == (want == "built")
	print("D77REAL: %s (want %s) the real controller with the D77 row: %d parts, shot body %s (refused '%s'), hook line in controller.gd %s, switch %s; clip node %s, shape transforms set in 3 s %d" % [
		"PASS" if ok else "FAIL", want, (c.parts as Array).size(), ("built: %d shapes, %d triangles, %d hulls, %d groups" % [(st.zone as Array).size(), int(st.tris_up), int(st.hulls), int(st.groups)]) if built else "not built",
		String(ST.stats.refused), str(hook), str(ST.on_pelican()), "present" if clip != null else "none (vehsweep clips off for this craft)", int(ST.stats.moved) - m0])
	quit(0 if ok else 1)
