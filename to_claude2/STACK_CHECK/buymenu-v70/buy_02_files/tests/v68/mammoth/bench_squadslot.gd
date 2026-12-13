extends SceneTree
## GB3c (Claude1 01:24Z 8 Dec): the squad height lines behind their own switch, squadslot_y_v68, in the REAL squad code (28 Nov source with
## APPLY_GB3c.md's lines). 1. every patched game script loads (no parse error). 2. the gate as squad_v58.gd's follow_slot writes it, on a
## Mammoth's deck and on the sand far from it: does it keep the height, and what one call costs. Run once with REACH_SQUADSLOT_Y_V68=on and
## once with =off. Not a timing gate (values only); the switch's red is the off run (the deck point is no longer kept).
##   godot --headless --path . --script res://tests/v68/mammoth/bench_squadslot.gd -- dir=<mammoth asset dir>
const MG = preload("res://fps/v68/mammoth/mammoth_greybox.gd")
const N := 200000

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var dir := "res://assets/v68/mammoth_greybox/"
	for a in OS.get_cmdline_user_args():
		if String(a).begins_with("dir="): dir = String(a).substr(4)
	if not dir.ends_with("/"): dir += "/"
	var bad := []
	for path in ["res://fps/v66/desert/nav_desert.gd", "res://fps/v66/desert/deswalk.gd", "res://fps/v58/squad_v58.gd", "res://fps/v61/squad/commit.gd",
			"res://fps/v59/squadmind/mind.gd", "res://fps/v68/mammoth/mammoth_floor.gd", "res://fps/v68/mammoth/mammoth_greybox.gd"]:
		var s = load(path)
		if s == null or not (s as GDScript).can_instantiate(): bad.append(path)
	print("SQUADSLOT LOAD: %s" % ("all 7 patched scripts load" if bad.is_empty() else "FAIL " + JSON.stringify(bad)))
	var g := StaticBody3D.new()
	root.add_child(g)
	OS.set_environment(MG.ENV, "on")
	var mm: Node3D = MG.spawn(root, Transform3D.IDENTITY, dir)
	for i in 3: await physics_frame
	var meta = JSON.parse_string(FileAccess.get_file_as_string(dir + "mammoth_greybox_meta.json"))
	var S: Dictionary = meta.spaces["A_ready"]
	var c := Vector2.ZERO
	for q in S.poly: c += Vector2(float(q[0]), float(q[1]))
	c /= float((S.poly as Array).size())
	var deck := Vector3(c.x, float(S.y) + 0.05, c.y)
	var sand := Vector3(300.0, 0.0, 300.0)
	var flag_on: bool = load("res://fps/v61/squad/loader.gd").flag("squadslot_y_v68")
	var out := {"switch": flag_on, "floor_live": MammothFloor.live.size(), "why": MammothFloor.last_why}
	for nm in ["sand", "deck"]:
		var p: Vector3 = sand if nm == "sand" else deck
		var kept := false
		var t0 := Time.get_ticks_usec()
		for i in N:
			kept = load("res://fps/v61/squad/loader.gd").flag("squadslot_y_v68") and MammothFloor.keeps_height(p)
		var us := float(Time.get_ticks_usec() - t0) / N
		# the same test the other way round (as APPLY_GB3c.md writes it): off a Mammoth keeps_height answers at once, so no load() at all
		var kb := false
		var tb := Time.get_ticks_usec()
		for i in N:
			kb = MammothFloor.keeps_height(p) and load("res://fps/v61/squad/loader.gd").flag("squadslot_y_v68")
		var usb := float(Time.get_ticks_usec() - tb) / N
		var t1 := Time.get_ticks_usec()
		for i in N:
			MammothFloor.floor_or_null(null, p)
		var fus := float(Time.get_ticks_usec() - t1) / N
		out[nm] = {"kept": kept, "kept_b": kb, "gate_flag_first_us": snappedf(us, 0.001), "gate_us": snappedf(usb, 0.001), "floor_hook_us": snappedf(fus, 0.001)}
	# the same gate with no Mammoth in the game (the desert as today)
	mm.get_parent().remove_child(mm)
	mm.free()
	var t2 := Time.get_ticks_usec()
	var k2 := false
	for i in N:
		k2 = load("res://fps/v61/squad/loader.gd").flag("squadslot_y_v68") and MammothFloor.keeps_height(deck)
	var ua := float(Time.get_ticks_usec() - t2) / N
	var t3 := Time.get_ticks_usec()
	var k3 := false
	for i in N:
		k3 = MammothFloor.keeps_height(deck) and load("res://fps/v61/squad/loader.gd").flag("squadslot_y_v68")
	out["no_mammoth"] = {"kept": k2 or k3, "gate_flag_first_us": snappedf(ua, 0.001), "gate_us": snappedf(float(Time.get_ticks_usec() - t3) / N, 0.001)}
	var ok: bool = bad.is_empty() and int(out.floor_live) == 1 and not out.sand.kept and not out.no_mammoth.kept and bool(out.deck.kept) == flag_on and bool(out.deck.kept_b) == flag_on and not out.sand.kept_b
	print("SQUADSLOT COST %s: %s" % ["PASS" if ok else "FAIL", JSON.stringify(out)])
	quit(0 if ok else 1)
