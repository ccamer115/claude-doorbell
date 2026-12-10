## FFX02 WRECK probe (V67 gate 7, L0 07:08Z): a craft wearing an FFX02 skinned merge (Drawbridge R4b, Trebuchet T1, Crossbow) is shot down in the real
## game and its wreck (fps/v66/crash/mgr.gd _to_wreck: a fresh instance of tuning.model under WreckV66_*) is checked. Fiction: a video game.
##   godot --path . --script res://tests/v66ffx02/probe_ffx02_wreck.gd [-- --red=tpose]        (windowed or headless; one Godot at a time)
##   Env: WK_ROW (tests menu row, default v66_desert_play_medium; the probe sets airdmg_v66, wreck_v66, hulldmg_v66 and the FFX02 model switches on
##   for this run only). Craft not parked in the row are listed NOT IN ROW: run another row (WK_ROW) for them.
## Per craft (pelican = Drawbridge, vulture = Trebuchet, falcon = Crossbow), 20 ticks after AirDmg.destroy():
##   WRECK-BIND   every skinned mesh of the wreck has its skin and finds its Skeleton3D (FFX02_SKEL), bone count = skin binds (else it draws as a T-pose / at
##                the origin);
##   WRECK-POSE   every bone sits where its rig node is in the wreck's model (skin_follow.gd ran: within 1 mm and 0.5 deg), and the skeleton processes;
##   WRECK-WHOLE  the wreck draws the same triangles as the craft's model, every skinned mesh visible, its box within 5% of the craft model's box.
##   HULL-PARTS   (info, not a gate) how many separate meshes hulldmg_v66 can crumple or detach on the craft: a merge is 1 mesh per material, so a merged craft
##                gets the one-mesh rule (smoke at the area only; gap G-HULL-1), like the Longsword and the Seraph.
## Red --red=tpose: the wreck's skinned meshes lose their skeleton path -> WRECK-BIND FAILS.
extends SceneTree

const UNPAUSE := "res://tests/v66common/unpause_v66.gd"
const LOADSCREEN := "res://client/v60/loadscreen/loadscreen.gd"
const IDS := {"pelican": "Drawbridge R4b", "vulture": "Trebuchet T1", "falcon": "Crossbow"}

var game
var fails := 0
var red := ""


func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--red="):
			red = a.substr(6)
	for k in ["REACH_AIRDMG_V66", "REACH_WRECK_V66", "REACH_HULLDMG_V66", "REACH_FFX02_DRAWBRIDGE_R4B_V66", "REACH_FFX02_TREBUCHET_T1_V66",
			"REACH_FFX02_CROSSBOW_MERGE_V66", "REACH_FFX02_DRAWBRIDGE_MERGE_V66", "REACH_FFX02_TREBUCHET_MERGE_V66", "REACH_VEHSWEEP_CLIPS_V66"]:
		if OS.get_environment(k) == "":
			OS.set_environment(k, "on")
	var menu = JSON.parse_string(FileAccess.get_file_as_string("res://data/ui/tests_menu_v59.json"))
	var row: Dictionary = _row(menu, _env("WK_ROW", "v66_desert_play_medium"))
	if row.is_empty():
		print("FFX02 WRECK FAIL: no TESTS row %s" % _env("WK_ROW", "v66_desert_play_medium"))
		quit(1)
		return
	var env: Dictionary = row.get("env", {})
	for k in env:
		if OS.get_environment(k) == "":
			OS.set_environment(k, str(env[k]))
	print("WRECK row %s; red '%s'" % [_env("WK_ROW", "v66_desert_play_medium"), red])
	game = (load(String(row.get("scene", "res://fps/scenes/main.tscn"))) as PackedScene).instantiate()
	root.add_child(game)
	create_timer(900.0).timeout.connect(func():
		print("FFX02 WRECK FAIL: WATCHDOG")
		quit(3))
	_run.call_deferred()


func _env(k: String, d: String) -> String:
	var v := OS.get_environment(k).strip_edges()
	return v if v != "" else d


func _row(o, id: String) -> Dictionary:
	if o is Dictionary:
		if String(o.get("id", "")) == id and o.has("env"):
			return o
		for v in o.values():
			var r: Dictionary = _row(v, id)
			if not r.is_empty():
				return r
	elif o is Array:
		for v in o:
			var r2: Dictionary = _row(v, id)
			if not r2.is_empty():
				return r2
	return {}


func line(gate: String, ok: bool, msg: String) -> void:
	print("%s %s %s" % [gate, "PASS" if ok else "FAIL", msg])
	if not ok:
		fails += 1


func _wait_ready() -> void:
	var calm := 0
	var f := 0
	var LS = load(LOADSCREEN) if ResourceLoader.exists(LOADSCREEN) else null
	while f < 15000:
		var a := Time.get_ticks_usec()
		await process_frame
		f += 1
		var ms := float(Time.get_ticks_usec() - a) / 1000.0
		var ls_done: bool = LS == null or not LS.active()
		calm = calm + 1 if (ms < 40.0 and ls_done) else 0
		if f > 300 and calm >= 60:
			break
	print("WRECK ready after %d frames" % f)


func tris(n: Node, only_visible: bool) -> int:
	var t := 0
	for gi in n.find_children("*", "MeshInstance3D", true, false):
		var m := gi as MeshInstance3D
		if m.mesh == null or m.has_meta("desmerge_v66") or (only_visible and not m.is_visible_in_tree()):   # FX pieces are the craft's, not the model's
			continue
		for s in m.mesh.get_surface_count():
			var arr := m.mesh.surface_get_arrays(s)
			var idx = arr[Mesh.ARRAY_INDEX]
			t += (idx.size() if idx != null else (arr[Mesh.ARRAY_VERTEX] as PackedVector3Array).size()) / 3
	return t


func box(n: Node3D) -> AABB:
	var inv := n.global_transform.affine_inverse()
	var out := AABB()
	var first := true
	for gi in n.find_children("*", "MeshInstance3D", true, false):
		var m := gi as MeshInstance3D
		if m.mesh == null or m.has_meta("desmerge_v66"):
			continue
		var b: AABB = inv * m.global_transform * m.mesh.get_aabb()
		out = b if first else out.merge(b)
		first = false
	return out


func skinned(n: Node) -> Array:
	var out: Array = []
	for gi in n.find_children("*", "MeshInstance3D", true, false):
		if (gi as MeshInstance3D).skin != null:
			out.append(gi)
	return out


func _run() -> void:
	await _wait_ready()
	if ResourceLoader.exists(UNPAUSE):
		load(UNPAUSE).unpause(game)
	for i in 120:
		await physics_frame
	var AirDmg = load("res://fps/v66/crash/airdmg.gd")
	var found := {}
	for v in game.vehicles + game.veh58:
		if v == null or not is_instance_valid(v):
			continue
		var id := str(v.get("actor_id"))
		if IDS.has(id) and not found.has(id) and not bool(v.get("occupied")) and v.get("model") != null:
			found[id] = v
	var tested := 0
	for id in IDS:
		if not found.has(id):
			print("WRECK %s (%s): NOT IN ROW (run WK_ROW=<a row with one parked>)" % [id, IDS[id]])
			continue
		var c: Node3D = found[id]
		var tag := "%s (%s)" % [id, IDS[id]]
		var merged: bool = bool((c.get("tuning") as Dictionary).get("ffx02_model_v66", false)) if c.get("tuning") is Dictionary else false
		var src_model: Node3D = c.get("model")
		var src_tris := tris(src_model, true)
		var src_box := box(src_model)
		var n_parts := 0
		for gi in src_model.find_children("*", "MeshInstance3D", true, false):
			if (gi as MeshInstance3D).mesh != null:
				n_parts += 1
		print("HULL-PARTS %s: %d separate meshes on the craft's model (merged %s)%s" % [tag, n_parts, merged,
			" -> hulldmg crumples / detaches nothing by area: one-mesh rule (gap G-HULL-1)" if n_parts <= 20 else ""])
		if not merged:
			line("WRECK-BIND", false, "%s: the craft is not wearing the FFX02 merge (ffx02_model_v66 missing in tuning: switch or H1 not on)" % tag)
			continue
		var before := {}
		for ch in game.get_children():
			before[ch] = true
		AirDmg.destroy(game, c, "FFX02 WRECK probe", {"team": "wreckprobe", "id": -2739, "label": "FFX02 WRECK probe"})
		var w: Node3D = null
		for i in 20:
			await physics_frame
			if w == null:
				for ch in game.get_children():
					if not before.has(ch) and String(ch.name).begins_with(("WreckV66_%s" % String(c.name)).validate_node_name()):   # FFXGAPS FIX1: a craft with an engine-made name (@CharacterBody3D@5067): the wreck's name has _ for @
						w = ch
						break
		if w == null:
			line("WRECK-BIND", false, "%s: no WreckV66_ node 20 ticks after destroy (wreck_v66 on? the hull did not stay: no ground?)" % tag)
			continue
		tested += 1
		var sk := skinned(w)
		if red == "tpose":
			for m in sk:
				(m as MeshInstance3D).skeleton = NodePath("")
			await process_frame
		var bind_ok := not sk.is_empty()
		var bind_why := ""
		var skels: Array = []
		for m in sk:
			var mi := m as MeshInstance3D
			var s := mi.get_node_or_null(mi.skeleton) as Skeleton3D if mi.skeleton != NodePath("") else null
			if s == null:
				bind_ok = false
				bind_why += " %s: no skeleton" % mi.name
				continue
			if mi.skin.get_bind_count() > s.get_bone_count():
				bind_ok = false
				bind_why += " %s: %d binds > %d bones" % [mi.name, mi.skin.get_bind_count(), s.get_bone_count()]
			if not skels.has(s):
				skels.append(s)
		line("WRECK-BIND", bind_ok, "%s: %d skinned meshes, %d skeletons%s" % [tag, sk.size(), skels.size(), bind_why])
		for i in 3:
			await process_frame
		var worst_m := 0.0
		var worst_d := 0.0
		var nb := 0
		var proc_ok := true
		for s in skels:
			var sf := s as Skeleton3D
			if not sf.is_processing() or not sf.is_visible_in_tree():
				proc_ok = false
			var model := sf.get_parent()
			var rp: Array = sf.get("rig_paths") if sf.get("rig_paths") != null else []
			for bi in mini(rp.size(), sf.get_bone_count()):
				var rig := model.get_node_or_null(rp[bi]) as Node3D
				if rig == null:
					continue
				var t := Transform3D.IDENTITY
				var k: Node = rig
				while k != null and k != model:
					if k is Node3D:
						t = (k as Node3D).transform * t
					k = k.get_parent()
				var g := sf.get_bone_global_pose(bi)
				worst_m = maxf(worst_m, g.origin.distance_to(t.origin))
				# FFXGAPS FIX1 (ffx02_shearpose_v68): a rig under a crumpled part has a squashed chain. Its bone holds the rigid part and its parts carry
				# the stretch (skin_follow.gd rig_fix), so the two are compared as drawn: bone * stretch against the chain, axis by axis.
				var gb := g.basis
				var fx = sf.get("rig_fix")
				if fx is Dictionary and (fx as Dictionary).has(bi):
					gb = gb * ((fx as Dictionary)[bi] as Basis)
				for ax in 3:
					var ca: Vector3 = gb[ax]; var cb: Vector3 = t.basis[ax]
					if ca.length() > 0.000001 and cb.length() > 0.000001:
						worst_d = maxf(worst_d, rad_to_deg(ca.angle_to(cb)))
						worst_m = maxf(worst_m, absf(ca.length() - cb.length()))
				nb += 1
		line("WRECK-POSE", nb > 0 and proc_ok and worst_m <= 0.001 and worst_d <= 0.5, "%s: %d bones vs their rig nodes, worst %.4f m / %.2f deg; skeleton processing %s" % [tag, nb, worst_m, worst_d, proc_ok])
		var w_tris := tris(w, true)
		var w_box := box(w)
		var vis_ok := true
		for m in sk:
			if not (m as MeshInstance3D).is_visible_in_tree():
				vis_ok = false
		var sz_ok := src_box.size.length() > 0.0 and absf(w_box.size.length() - src_box.size.length()) <= 0.05 * src_box.size.length()
		line("WRECK-WHOLE", w_tris == src_tris and vis_ok and sz_ok, "%s: wreck %d tris vs craft %d; skinned visible %s; box %s vs %s" % [tag, w_tris, src_tris, vis_ok,
			str(w_box.size.snapped(Vector3.ONE * 0.01)), str(src_box.size.snapped(Vector3.ONE * 0.01))])
	if tested == 0:
		line("WRECK-BIND", false, "no FFX02-merged craft parked in this row: nothing tested")
	print("FFX02 WRECK %s fails=%d tested=%d red=%s" % ["PASS" if fails == 0 else "FAIL", fails, tested, red if red != "" else "none"])
	quit(0 if fails == 0 else 1)
