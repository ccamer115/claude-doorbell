extends SceneTree
## SHELLOPEN ADD3 craftw1 crafts (Bombard, then Lich): the REAL dropship controller (fps/actors/dropship/controller.gd) set up headless with the game's
## own tuning row for the craft (fps/data/tuning.json + craftw1 loader add_rows(), as demo.gd builds the table; REACH_CRAFTW1_V66=on, and the roster
## switch for a new craft) in an empty world. Its set-up attaches craftw1's aboard node, whose setup() runs the line SHELLOPEN ADD2 put there
## (shellopen.gd ensure() -> shottri.gd ensure()): with shottri_<craft>_v68 on, the shot body must be built on the craft's real hitbox parts (arg
## want=built, default); with the switch off, not (want=none). Then 180 ticks: the aboard node plays the ramp clip by flight state (parked = down) and
## the shot body follows: shape transforms set (reported, not gated). Args: craft=longsword. Claude2, 9 Dec 2026. Fiction: a video game.
func _initialize() -> void:
	create_timer(300.0).timeout.connect(func(): print("W1REAL: FAIL watchdog"); quit(3))
	_run.call_deferred()


func _run() -> void:
	var want := "built"
	var cid := "longsword"
	for x in OS.get_cmdline_user_args():
		if x.begins_with("want="):
			want = x.substr(5)
		if x.begins_with("craft="):
			cid = x.substr(6)
	var ST = load("res://fps/v68/shottri/shottri.gd")
	var CW = load("res://fps/v66/craftw1/loader.gd")
	var tuning = JSON.parse_string(FileAccess.get_file_as_string("res://fps/data/tuning.json"))
	tuning = CW.add_rows(tuning)
	if not (tuning is Dictionary) or not (tuning as Dictionary).has(cid):
		print("W1REAL: FAIL no tuning row for %s (craftw1_v66 on? roster on for a new craft?)" % cid)
		quit(1)
		return
	var w := Node3D.new()
	root.add_child(w)
	var c = CharacterBody3D.new()
	c.set_script(load("res://fps/actors/dropship/controller.gd"))
	w.add_child(c)
	var t: Dictionary = (tuning[cid] as Dictionary).duplicate(true)
	t["spawn"] = [0, 0.06, 0]
	t["yaw"] = 0.0
	c.setup(t)
	for k in 5:
		await physics_frame
	var st = c.get_meta(ST.META) if c.has_meta(ST.META) else null
	var built: bool = st is Dictionary
	var line := FileAccess.get_file_as_string("res://fps/v66/craftw1/aboard.gd").contains('load("res://fps/v68/shellopen/shellopen.gd").ensure(c)') and FileAccess.get_file_as_string("res://fps/v68/shellopen/shellopen.gd").contains("SHOTTRI.ensure(craft)")
	var m0 := int(ST.stats.moved)
	for k in 180:
		await physics_frame
	var ab = null
	for n in (c as Node).get_children():
		if n.get_script() != null and String((n.get_script() as Script).resource_path).ends_with("craftw1/aboard.gd"):
			ab = n
	var ok := built == (want == "built")
	print("W1REAL: %s (want %s) the real controller with the game's %s row: %d parts, shot body %s (refused '%s'), set-up line (aboard.gd -> shellopen.gd ensure -> shottri ensure) %s, switch %s; flight_state %s, aboard ramp_open %s, shape transforms set in 3 s %d" % [
		"PASS" if ok else "FAIL", want, cid, (c.parts as Array).size(), ("built: %d shapes, %d triangles, %d hulls, %d groups" % [(st.zone as Array).size(), int(st.tris_up), int(st.hulls), int(st.groups)]) if built else "not built",
		String(ST.stats.refused), str(line), str(ST.on_craft(cid)), String(c.get("flight_state")), str(ab.get("ramp_open")) if ab != null else "no aboard node", int(ST.stats.moved) - m0])
	quit(0 if ok else 1)
