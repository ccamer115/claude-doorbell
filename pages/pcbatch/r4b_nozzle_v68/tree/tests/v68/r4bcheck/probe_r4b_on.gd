## R4B_ON_CHECK (Claude2 L0, 10 Dec 2026; Claude1 01:29Z): the Drawbridge with FFX02 R4b + its skinned merge ON (env only, the data stays OFF). Headless.
## Fiction: a video game. Run with REACH_FFX02_DRAWBRIDGE_R4B_V66=on REACH_FFX02_DRAWBRIDGE_MERGE_V66=on (run_r4b_on_check.sh sets them).
##   godot --headless --path <tree> --script res://tests/v68/r4bcheck/probe_r4b_on.gd [-- --red=shift]
##   ACTIVE   bind.row_over on the game's pelican row gives the R4b merged wrapper (drawbridge_r4b_fps.tscn) and marks it swapped
##   NODES44  the edges lane's 44 shot-body group nodes (data/v68/r4bcheck/D77_GROUP_NODES.txt, from from_claude1/EDGES_GROUP_NODES): every name found
##            in the drawn model, rest transform in the craft frame within 0.002 of the list
##   NAMES    every node name of the live D77 R4 model (pelican77_fps.tscn) is also in the R4b model (bindings by name still find their node)
##   COLJSON  the row's collisionData is still assets/v66/crash/pelican77-collision.json and that file is byte for byte as on the laptop master (sha below)
##   HULLROW  ffx02 hull.gd hull_row on the swapped craft names the R4b's engines (PIVOT_ENGINE_REAR_L/R), present in the model; not the R4 row's
##            ForwardEngine/ThrustNozzle/EngineIntake
##   DRAWS    the drawn R4b (visible surfaces after two frames) at most 20 (the R4 draws 383)
## Reds: switches off (run_r4b_on_check.sh red row) -> ACTIVE, HULLROW and DRAWS FAIL; --red=shift (one listed origin moved 3 cm) -> NODES44 FAILS.
extends SceneTree

const COLSHA := "2524f92a4dd51cb0ca8c88ca01fb1579623ed5cfaba2927ea625862ac7b83ec0"
const R4 := "res://assets/v66/crash/pelican77_fps.tscn"
const R4B := "res://assets/v66/ffx02/drawbridge/drawbridge_r4b_fps.tscn"
var fails: Array = []
var n := 0


func ok(tag: String, cond: bool, msg: String) -> void:
	n += 1
	print("R4BON %s %s: %s" % [tag, "ok" if cond else "FAIL", msg])
	if not cond:
		fails.append(tag)


func names_of(s: Node) -> Dictionary:
	var d := {}
	for x in s.find_children("*", "", true, false):
		d[String(x.name)] = true
	return d


func _initialize() -> void:
	var red := ""
	for a in OS.get_cmdline_user_args():
		if String(a).begins_with("--red="):
			red = String(a).trim_prefix("--red=")
	var base: Dictionary = (JSON.parse_string(FileAccess.get_file_as_string("res://data/v66/crash/pelican77.json")) as Dictionary).get("row", {}).duplicate(true)
	base["id"] = "pelican"
	var t: Dictionary = load("res://fps/v66/ffx02/bind.gd").row_over(base.duplicate(true))
	ok("ACTIVE", String(t.get("model", "")) == R4B and bool(t.get("ffx02_model_v66", false)), "model %s, swapped %s" % [String(t.get("model", "")), str(t.get("ffx02_model_v66", false))])
	var s := (load(String(t.get("model", R4))) as PackedScene).instantiate() as Node3D
	root.add_child(s)
	await process_frame
	await process_frame
	# NODES44 (ADD3 R4B NOZZLE: NODES46 when the R4b shot data is in the tree: the 44 + PIVOT_NOZZLE_WING_L / _R, list D77_R4B_GROUP_NODES.txt)
	var miss: Array = []; var off: Array = []; var worst := 0.0; var rows := 0
	var r4bl := "res://data/v68/r4bcheck/D77_R4B_GROUP_NODES.txt"
	var use46 := FileAccess.file_exists("res://data/v68/shottri/pelican77_r4b_shot_v68.json") and FileAccess.file_exists(r4bl)
	var want_rows := 46 if use46 else 44
	for ln in FileAccess.get_file_as_string(r4bl if use46 else "res://data/v68/r4bcheck/D77_GROUP_NODES.txt").split("\n"):
		if ln.begins_with("#") or not ("|" in ln):
			continue
		var nm := ln.get_slice("|", 0).strip_edges()
		var arr = JSON.parse_string(ln.get_slice("|", 1).strip_edges())
		rows += 1
		var nd := s.find_child(nm, true, false) as Node3D
		if nd == null:
			miss.append(nm); continue
		if not (arr is Array) or (arr as Array).size() != 12:
			continue
		if red == "shift" and rows == 2:
			arr[10] = float(arr[10]) + 0.03
		var x: Transform3D = s.global_transform.affine_inverse() * nd.global_transform
		var col := [x.basis.x.x, x.basis.x.y, x.basis.x.z, x.basis.y.x, x.basis.y.y, x.basis.y.z, x.basis.z.x, x.basis.z.y, x.basis.z.z, x.origin.x, x.origin.y, x.origin.z]
		var rowm := [x.basis.x.x, x.basis.y.x, x.basis.z.x, x.basis.x.y, x.basis.y.y, x.basis.z.y, x.basis.x.z, x.basis.y.z, x.basis.z.z, x.origin.x, x.origin.y, x.origin.z]
		var e1 := 0.0; var e2 := 0.0
		for i in 12:
			e1 = maxf(e1, absf(float(arr[i]) - col[i])); e2 = maxf(e2, absf(float(arr[i]) - rowm[i]))
		var e := minf(e1, e2); worst = maxf(worst, e)
		if e > 0.002:
			off.append("%s %.3f" % [nm, e])
	ok("NODES%d" % want_rows, rows == want_rows and miss.is_empty() and off.is_empty(), "%d listed, missing %s, off > 0.002 %s, worst %.4f" % [rows, str(miss), str(off), worst])
	# NAMES
	var r4 := (load(R4) as PackedScene).instantiate()
	root.add_child(r4)
	await process_frame
	var a := names_of(r4); var b := names_of(s)
	var lost: Array = a.keys().filter(func(k): return not b.has(k))
	ok("NAMES", lost.is_empty(), "%d R4 node names, %d missing in the drawn model %s" % [a.size(), lost.size(), str(lost.slice(0, 8))])
	r4.queue_free()
	# COLJSON
	var cp := String(t.get("collisionData", ""))
	var sha := FileAccess.get_sha256(cp) if FileAccess.file_exists(cp) else ""
	ok("COLJSON", cp == "res://assets/v66/crash/pelican77-collision.json" and sha == COLSHA, "%s sha %s (want %s)" % [cp, sha.left(12), COLSHA.left(12)])
	# HULLROW
	var fc = load("res://tests/v66ffx02/fake_craft.gd").new()
	fc.actor_id = "pelican"
	fc.tuning = t
	var hr: Dictionary = load("res://fps/v66/ffx02/hull.gd").hull_row(fc, ((JSON.parse_string(FileAccess.get_file_as_string("res://data/v66/crash.json")) as Dictionary).get("values", {}).get("hull", {}).get("pelican", {}) as Dictionary).duplicate(true))
	var en: Array = []
	for side in ["left", "right"]:
		en.append_array(((hr.get("engines", {}) as Dictionary).get(side, {}) as Dictionary).get("nodes", []))
	var found := en.filter(func(k): return s.find_child(String(k), true, false) != null)
	ok("HULLROW", en == ["PIVOT_ENGINE_REAR_L", "PIVOT_ENGINE_REAR_R"] and found.size() == 2, "engine nodes %s, %d found in the model" % [str(en), found.size()])
	fc.free()
	# DRAWS
	var surf := 0
	for mi in s.find_children("*", "MeshInstance3D", true, false):
		if (mi as MeshInstance3D).mesh != null and (mi as MeshInstance3D).is_visible_in_tree():
			surf += (mi as MeshInstance3D).mesh.get_surface_count()
	ok("DRAWS", surf > 0 and surf <= 20, "drawn surfaces %d (gate 20; the R4 draws 383)" % surf)
	s.queue_free()
	await process_frame
	print("R4BON: %s" % ("PASS (%d/%d)" % [n, n] if fails.is_empty() else "FAIL (%d: %s)" % [fails.size(), ", ".join(fails)]))
	quit(0 if fails.is_empty() else 1)
