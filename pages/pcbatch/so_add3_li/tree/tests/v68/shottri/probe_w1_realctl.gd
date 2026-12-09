extends SceneTree
## SHELLOPEN ADD3 craftw1 crafts (Bombard, then Lich): the REAL dropship controller (fps/actors/dropship/controller.gd) set up headless with the game's
## own tuning row for the craft (fps/data/tuning.json + craftw1 loader add_rows(), as demo.gd builds the table; REACH_CRAFTW1_V66=on, and the roster
## switch for a new craft) in an empty world. Its set-up attaches craftw1's aboard node, whose setup() runs the line SHELLOPEN ADD2 put there
## (shellopen.gd ensure() -> shottri.gd ensure()): with shottri_<craft>_v68 on, the shot body must be built on the craft's real hitbox parts (arg
## want=built, default); with the switch off, not (want=none). Then 180 ticks: the aboard node plays the ramp clip by flight state (parked = down) and
## the shot body follows: shape transforms set (reported, not gated); also whether vehsweep's clip node is on the craft and how far each moving group
## node sits from its rest frame (INFO). Args: craft=longsword | lich; ground=1 (INFO) puts a floor under it. Claude2, 9 Dec 2026. Fiction: a video game.
func _initialize() -> void:
	create_timer(300.0).timeout.connect(func(): print("W1REAL: FAIL watchdog"); quit(3))
	_run.call_deferred()


func _run() -> void:
	var want := "built"
	var ground := false
	var cid := "longsword"
	for x in OS.get_cmdline_user_args():
		if x.begins_with("want="):
			want = x.substr(5)
		if x.begins_with("craft="):
			cid = x.substr(6)
		if x == "ground=1":
			ground = true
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
	if ground:   # arg ground=1 (INFO): a flat floor under the craft, so the gear rays find ground and vehsweep's clip node poses it parked
		var fl := StaticBody3D.new()
		var cs := CollisionShape3D.new()
		var bx := BoxShape3D.new()
		bx.size = Vector3(600, 2, 600)
		cs.shape = bx
		fl.add_child(cs)
		fl.position = Vector3(0, -1, 0)
		fl.collision_layer = 1
		w.add_child(fl)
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
	var clipn: bool = (c as Node).get_node_or_null("VehSweepClips") != null
	var offs: Array = []   # each moving group node's distance from its rest frame in the data (the clips' pose when the body was built and now)
	var dd = JSON.parse_string(FileAccess.get_file_as_string(String(ST.W1[cid].mesh))) if ST.W1.has(cid) else null
	if dd is Dictionary and c.get("model") != null:
		var r3 := (c.model as Node).find_child(String(dd.model_root), true, false) as Node3D
		for g in dd.groups:
			if r3 != null and String(g.node) != String(dd.model_root):
				var nd := r3.find_child(String(g.node), true, false) as Node3D
				var r: Array = g.rest
				if nd != null:
					var cur := (c as Node3D).global_transform.affine_inverse() * nd.global_transform
					var rb := Basis(Vector3(r[0], r[1], r[2]), Vector3(r[3], r[4], r[5]), Vector3(r[6], r[7], r[8]))
					offs.append("%s %.2f m %.0f deg" % [String(g.node), cur.origin.distance_to(Vector3(r[9], r[10], r[11])), rad_to_deg(rb.get_rotation_quaternion().angle_to(cur.basis.get_rotation_quaternion()))])
	var ok := built == (want == "built")
	print("W1REAL: %s (want %s) the real controller with the game's %s row: %d parts, shot body %s (refused '%s'), set-up line (aboard.gd -> shellopen.gd ensure -> shottri ensure) %s, switch %s; flight_state %s, aboard ramp_open %s, shape transforms set in 3 s %d; vehsweep clip node %s; moving groups from rest: %s" % [
		"PASS" if ok else "FAIL", want, cid, (c.parts as Array).size(), ("built: %d shapes, %d triangles, %d hulls, %d groups" % [(st.zone as Array).size(), int(st.tris_up), int(st.hulls), int(st.groups)]) if built else "not built",
		String(ST.stats.refused), str(line), str(ST.on_craft(cid)), String(c.get("flight_state")), str(ab.get("ramp_open")) if ab != null else "no aboard node", int(ST.stats.moved) - m0, str(clipn), ", ".join(offs)])
	quit(0 if ok else 1)
