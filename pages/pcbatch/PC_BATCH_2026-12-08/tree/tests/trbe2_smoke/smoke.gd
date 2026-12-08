## TRB-E2 in-game smoke (Claude2 7 Dec 2026; test-only, on the laptop master COPY). Fiction: a video game.
## Added by fps/v65/friendprobe.gd (desert mode) when FRIENDPROBE_TRBE2 is set, after the Esc window. Every pilot control goes through
## tools/realinput/ri.gd; the probe only seats the player and, for the landing, places the craft 8 m up (the VULFLIGHT landing case).
## Steps: which model the Vulture has; parked draws (model shown vs hidden); Space held = take off; Z + W = FLIGHT; RMB held = missiles;
## every missile's start point checked against the bay muzzles and the craft's own collision (a 1 m sphere must touch the craft: nothing from
## thin air); engine glows vs the model's nozzles; the landing; then a verdict. FRIENDPROBE_TRBE2=red lifts MUZZLE_BAY_L1 3 m off the deck
## before the shots (the thin-air check must FAIL).
extends Node

const RI := preload("res://tools/realinput/ri.gd")
var g = null
var fails: Array = []
var out := {}


func L(s: String) -> void:
	print("TRBE2 " + s)


func _wait(s: float) -> void:
	await get_tree().create_timer(s, true, false, true).timeout


func _process(_dt: float) -> void:
	if g != null and is_instance_valid(g) and bool(g.get("paused")) and g.has_method("set_paused"):
		g.set_paused(false)
	if get_tree().paused:
		get_tree().paused = false


func _ground(p: Vector3) -> float:
	return float(load("res://sim/v66/desert/terrain.gd").height_at(p.x, p.z))


func _agl(c) -> float:
	return float(c.vg66_agl()) if c.has_method("vg66_agl") else c.global_position.y - _ground(c.global_position)


func _vst(c) -> String:
	var dm = c.get("dropmode_v65")
	return "state=%s mode=%s agl=%.1f v=%.1f landed=%s" % [str(c.flight_state), str(dm.mode) if dm != null else "-", _agl(c), (c.velocity as Vector3).length(), str(c.landed)]


func _draws(secs: float) -> float:
	var a: Array = []
	var t0 := Time.get_ticks_msec()
	while Time.get_ticks_msec() - t0 < int(secs * 1000.0):
		await get_tree().process_frame
		a.append(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))
	a.sort()
	return float(a[a.size() / 2]) if not a.is_empty() else -1.0


## Each Jet_* against the nearest model nozzle socket, in craft space; axis = angle between the jet's flow (aim -Y) and that socket's +Z.
func _glows(c, m, pose: String) -> Dictionary:
	var jets: Array = c.find_children("Jet_*", "Node3D", true, false)
	var noz: Array = []
	for n in ["FX_THRUST_L", "FX_THRUST_R", "FX_THRUST_MAIN_L", "FX_THRUST_MAIN_R"]:
		var b = m.find_child(n, true, false)
		if b != null:
			noz.append(b)
	var worst := 0.0
	var axis := 0.0
	var jn: Array = []
	var cn := c as Node3D
	for j in jets:
		jn.append(String(j.name))
		var near := 1e9
		var nb = null
		var jp: Vector3 = cn.to_local((j as Node3D).global_position)
		for b in noz:
			var d: float = jp.distance_to(cn.to_local((b as Node3D).global_position))
			if d < near:
				near = d
				nb = b
		worst = maxf(worst, near)
		var aim = (j as Node3D).get_child(0) if (j as Node3D).get_child_count() > 0 else null
		if nb != null and aim is Node3D:
			var flow: Vector3 = -((aim as Node3D).global_basis.y).normalized()
			var sz: Vector3 = ((nb as Node3D).global_basis.z).normalized()
			axis = maxf(axis, rad_to_deg(flow.angle_to(sz)))
		L("glow %s %s at %s, nozzle %s at %s, %.2f m" % [pose, String(j.name), str(jp), (String(nb.name) if nb != null else "-"), (str(cn.to_local((nb as Node3D).global_position)) if nb != null else "-"), near])
	L("engine glows %s %s, worst %.2f m from a model nozzle, axis %.1f deg (%d nozzles on the model)" % [pose, str(jn), worst, axis, noz.size()])
	return {"n": jets.size(), "worst": snappedf(worst, 0.01), "axis": snappedf(axis, 0.1)}


var spawn_rest := Transform3D.IDENTITY


## the drawn model's pose now mapped onto the body as it sat parked at SPAWN (the probe's own copy of vulguns.drawn_to_body)
func rest_fix(c, m) -> Transform3D:
	return (c as Node3D).global_transform * spawn_rest * (c.model as Node3D).global_transform.affine_inverse()


func check(name: String, ok: bool, msg: String) -> void:
	L("%s %s %s" % [name, "PASS" if ok else "FAIL", msg])
	if not ok:
		fails.append(name)


## true when the 1 m sphere at p touches the craft's own collision (the craft body, its children, or its physics proxy)
func _on_craft(c, p: Vector3, r := 1.0) -> bool:
	var q := PhysicsShapeQueryParameters3D.new()
	var sh := SphereShape3D.new()
	sh.radius = r
	q.shape = sh
	q.transform = Transform3D(Basis.IDENTITY, p)
	q.collide_with_areas = false
	q.collision_mask = 0xFFFFFFFF
	var src = c.get("cp66_src")
	for h in (c as Node3D).get_world_3d().direct_space_state.intersect_shape(q, 64):
		var col = h.get("collider")
		if col == null:
			continue
		if col == c or (src != null and col == src) or ((col is Node) and (c as Node).is_ancestor_of(col)):
			return true
	return false


func run(game) -> bool:
	g = game
	process_mode = Node.PROCESS_MODE_ALWAYS
	var LD = load("res://fps/v66/ffx02/loader.gd")
	var red := OS.get_environment("FRIENDPROBE_TRBE2") == "red"
	L("flags e2=%s t1=%s merge=%s fx=%s red=%s" % [str(LD.flag("ffx02_trebuchet_e2_v66")), str(LD.flag("ffx02_trebuchet_t1_v66")), str(LD.flag("ffx02_trebuchet_merge_v66")), str(LD.flag("ffx02_trebuchet_fx_v66")), str(red)])
	var c = null
	for a in g.aircraft:
		if a != null and is_instance_valid(a) and String(a.get("actor_id")) == "vulture":
			c = a
			break
	if c == null:
		check("SPAWN", false, "no vulture in the desert")
		return false
	var m: Node3D = c.model
	var is_e2: bool = m != null and m.find_child("MUZZLE_BAY_L1", true, false) != null
	var surf := 0
	var meshes := 0
	for mi in m.find_children("*", "MeshInstance3D", true, false):
		if (mi as MeshInstance3D).mesh != null and (mi as MeshInstance3D).visible:
			meshes += 1
			surf += (mi as MeshInstance3D).mesh.get_surface_count()
	var colls: int = c.find_children("*", "CollisionShape3D", true, false).size()
	L("model %s is_e2=%s meshes %d surfaces %d collision_shapes %d" % [str((c.tuning as Dictionary).get("model", "?")), str(is_e2), meshes, surf, colls])
	out["is_e2"] = is_e2
	out["surfaces"] = surf
	L("spawn " + _vst(c))
	check("SPAWN", bool(c.landed) and _agl(c) < 1.5, "parked on its stand: " + _vst(c))
	spawn_rest = (c as Node3D).global_transform.affine_inverse() * (c.model as Node3D).global_transform
	# seat the player (setup, as g92probe _board)
	var anchor = c.get("board_anchor")
	g.player.global_position = c.to_global(anchor) if anchor is Vector3 else c.global_position + Vector3(4, 0, 0)
	await _wait(0.3)
	var ok = g.possession.enter(c, false)
	await _wait(1.5)
	var PT = load("res://fps/v59/escmenu/pointer.gd")
	if (PT.owners as Dictionary).has("esc_menu"):
		await RI.tap(get_tree(), KEY_ESCAPE)
		await _wait(0.3)
	check("BOARD", bool(ok) and g.possession.seat == c, "seat %s" % str(g.possession.seat.get("actor_id") if g.possession.seat != null else null))
	# draws: the same view, model shown vs hidden
	await _wait(1.0)
	var d_on := await _draws(2.0)
	m.visible = false
	var d_off := await _draws(2.0)
	m.visible = true
	await _wait(0.5)
	out["draws_view"] = d_on
	out["draws_craft"] = d_on - d_off
	L("draws view %d, model hidden %d, the craft's own %d" % [int(d_on), int(d_off), int(d_on - d_off)])
	# take off: Space held 4 s (HOVER climb)
	RI.key(KEY_SPACE, true)
	var amax := 0.0
	for i in 8:
		await _wait(0.5)
		amax = maxf(amax, _agl(c))
		L("takeoff t=%.1f %s rise=%s msg=%s owners=%s paused=%s" % [i * 0.5 + 0.5, _vst(c), str(Input.is_action_pressed("rise")), str(c.get("flight_message")), str((load("res://fps/v59/escmenu/pointer.gd").owners as Dictionary).keys()), str(g.get("paused"))])
	RI.key(KEY_SPACE, false)
	out["takeoff_by_space_m"] = snappedf(amax, 0.1)
	L("TAKEOFF %s by Space held 4 s: highest %.1f m (info)" % ["yes" if amax > 2.0 else "no", amax])
	if amax < 2.0:   # setup (VULFLIGHT's): 20 m up over the sand, FLIGHT state; the rest of the smoke flies from there
		var p0: Vector3 = c.global_position
		c.global_position = Vector3(p0.x + 150.0, _ground(p0 + Vector3(150, 0, 0)) + 20.0, p0.z)
		c.velocity = Vector3.ZERO
		c.landed = false
		c.flight_state = "flight"
		await _wait(1.5)
	# FLIGHT: Z, then W 3 s
	await RI.tap(get_tree(), KEY_Z)
	await _wait(1.0)
	RI.key(KEY_W, true)
	for i in 6:
		await _wait(0.5)
		amax = maxf(amax, _agl(c))
		L("flight t=%.1f %s" % [i * 0.5 + 0.5, _vst(c)])
	RI.key(KEY_W, false)
	var vmax := (c.velocity as Vector3).length()
	check("FLY", amax > 5.0 and vmax > 5.0 and not bool(c.landed), "highest %.1f m, %.1f m/s after Z + W 3 s" % [amax, vmax])
	# missiles: RMB held 8 s
	if red and m.find_child("MUZZLE_BAY_L1", true, false) != null:
		(m.find_child("MUZZLE_BAY_L1", true, false) as Node3D).position += Vector3(0, 3.0, 0)   # RED: the left first-bay muzzle 3 m up, off the deck
	var bays: Array = []
	for n in ["MUZZLE_BAY_L1", "MUZZLE_BAY_L2", "MUZZLE_BAY_L3", "MUZZLE_BAY_R1", "MUZZLE_BAY_R2", "MUZZLE_BAY_R3", "MUZZLE_DRUM_L", "MUZZLE_DRUM_R"]:
		var b = m.find_child(n, true, false)
		if b != null:
			bays.append(b)
	var seen := {}
	var starts: Array = []
	RI.button(MOUSE_BUTTON_RIGHT, true)
	var t0 := Time.get_ticks_msec()
	var hh0: int = int((c.get_meta("vulguns_v66") as Dictionary).get("hull_hits", 0)) if c.has_meta("vulguns_v66") else 0
	var rmb_ms := int(float(OS.get_environment("TRBE2_RMB_S")) * 1000.0) if OS.get_environment("TRBE2_RMB_S").is_valid_float() else 8000   # TRB_E2_COCKPIT gauge: 30 s for 20+ launches
	while Time.get_ticks_msec() - t0 < rmb_ms:
		await get_tree().process_frame
		if not c.has_meta("vulguns_v66"):
			continue
		var s: Dictionary = c.get_meta("vulguns_v66")
		for r in (s.live as Array):
			if bool(r.missile) and not seen.has(r.node):
				seen[r.node] = true
				var p: Vector3 = r.get("from0", r.from)   # the muzzle (TRB-E2 kick: from0; the second leg starts at the kick's end)
				var near := 1e9
				var nn := ""
				for b in bays:
					var dd: float = p.distance_to((b as Node3D).global_position)
					if dd < near:
						near = dd
						nn = String(b.name)
				# measured in craft space: at 100+ m/s the craft moves metres between the launch and this frame
				var lp: Vector3 = r.get("local", (c as Node3D).to_local(p))   # vulguns records the launch point in craft space on every round
				near = 1e9
				for b in bays:
					var dl: float = lp.distance_to((c as Node3D).to_local((b as Node3D).global_position))
					if dl < near:
						near = dl
						nn = String(b.name)
				starts.append({"at": p, "local": lp, "muzzle": nn, "d": near, "hull": _on_craft(c, (c as Node3D).to_global(lp)), "hatch": float(s.get("hatch_k", -1.0)), "agl": _agl(c)})
	RI.button(MOUSE_BUTTON_RIGHT, false)
	var bad := 0
	for st in starts:
		L("missile from %s nearest %s %.3f m on_craft=%s hatch=%.2f agl=%.1f" % [str(st.at), st.muzzle, st.d, str(st.hull), st.hatch, st.agl])
		if not bool(st.hull) or (is_e2 and (float(st.d) > 0.05 or float(st.hatch) < 1.0)):
			bad += 1
	out["missiles"] = starts.size()
	out["glow_off_m"] = 0.0
	# TRB_E2_COCKPIT gauge (Claude2 7 Dec): real launches that touched their own craft (vulguns' hull_hits: a hit on the craft after the bay marker, or
	# with REACH_VULGUNS_BAYIGNORE=off a first leg that is not clear = the red); gate 0 over 20+ launches when TRBE2_RMB_S asks for them
	if is_e2 and c.has_meta("vulguns_v66"):
		var hh: int = int((c.get_meta("vulguns_v66") as Dictionary).get("hull_hits", 0)) - hh0
		out["hull_hits"] = hh
		var need := 20 if rmb_ms > 8000 else 2
		check("HULLHITS", hh == 0 and starts.size() >= need, "%d of %d real launches touched their own craft (need %d+ launches, 0 hits; bay ignore %s)" % [hh, starts.size(), need, "OFF (red)" if OS.get_environment("REACH_VULGUNS_BAYIGNORE") == "off" else "on"])
	check("MISSILES", starts.size() >= 2 and bad == 0, "%d missiles, %d from thin air, off a muzzle or with the hatch shut" % [starts.size(), bad])
	if is_e2:
		var names := {}
		for st in starts:
			names[st.muzzle] = true
		check("BAYS", names.size() >= 2 and not names.has("MUZZLE_DRUM_L") and not names.has("MUZZLE_DRUM_R"), "launch muzzles %s" % str(names.keys()))
		# CLEAR: 20 launches at varied aim angles (vulguns.bay_path, the game's own path) swept 8 m from the muzzle against the craft's collision
		var VG = load("res://fps/v66/vulghost/vulguns.gd")
		var mzs: Array = []
		for n in ["MUZZLE_BAY_L1", "MUZZLE_BAY_R1", "MUZZLE_BAY_L2", "MUZZLE_BAY_R2", "MUZZLE_BAY_L3", "MUZZLE_BAY_R3"]:
			var b = m.find_child(n, true, false)
			if b != null:
				mzs.append(b)
		var cn := c as Node3D
		var hits := 0
		var worst_txt := ""
		var rr := float(OS.get_environment("TRBE2_SWEEP_R")) if OS.get_environment("TRBE2_SWEEP_R") != "" else 0.25
		for k in 20:
			var mz: Node3D = mzs[k % mzs.size()]
			var az := deg_to_rad(-171.0 + 18.0 * float(k))
			var el := deg_to_rad([-30.0, -10.0, 5.0, 20.0][k % 4])
			var aim: Vector3 = cn.to_global(Vector3(sin(az) * cos(el), sin(el), -cos(az) * cos(el)) * 300.0)   # craft forward is -Z
			var bp: Array = VG.bay_path(c, mz, aim)
			var fx: Transform3D = rest_fix(c, m)   # the drawn (leaning, interpolated) model onto the body's rest frame, from the pose at SPAWN
			bp = [fx * (bp[0] as Vector3), fx * (bp[1] as Vector3), (fx.basis * (bp[2] as Vector3)).normalized()]
			var first := -1.0
			var dd := 0.5
			while dd <= 8.0:
				var leg1: float = (bp[0] as Vector3).distance_to(bp[1])
				var pt: Vector3 = (bp[0] as Vector3).move_toward(bp[1], dd) if dd <= leg1 else (bp[1] as Vector3) + (bp[2] as Vector3) * (dd - leg1)
				if _on_craft(c, pt, rr):
					first = dd
					break
				dd += 0.25
			if first >= 0.0:
				hits += 1
				worst_txt += " %s az%d el%d hits the hull at %.2f m;" % [String(mz.name), int(rad_to_deg(az)), int(rad_to_deg(el)), first]
			L("sweep %d %s az %d el %d via %s: %s" % [k, String(mz.name), int(rad_to_deg(az)), int(rad_to_deg(el)), str(cn.to_local(bp[1])), ("HULL at %.2f m" % first) if first >= 0.0 else "clear 8 m"])
		check("CLEAR", hits == 0, "%d of 20 launches touch the hull in their first 8 m (sphere %.2f m)%s" % [hits, rr, worst_txt])
	# TRB_E2_COCKPIT gauge (Claude2 7 Dec): the cockpit view (V, the game's own toggle) through the glass. Two frames from the cockpit camera, one with
	# the craft drawn, one with its model hidden for that frame: a pixel that is the same in both is open (the world shows through glass or an opening);
	# a pixel that changes is the cockpit (panel, frame, pillars). Gate: the craft is drawn in the cockpit view (aim_v58 no longer hides it: some
	# pixels change) and open >= 40 % (APPLY.md: 56 % at +0.30 m). Red TRBE2_PITRED=1: the probe hides the model in the first frame too (the old
	# aim_v58 behaviour): nothing changes, the "drawn" half FAILS.
	if is_e2:
		var aim_n = null
		for n in get_tree().root.find_children("*", "", true, false):
			if n.has_method("cockpit_active") and n.get("view_mode") != null:
				aim_n = n
				break
		await RI.tap(get_tree(), KEY_V)
		await _wait(1.0)
		var act: bool = aim_n != null and bool(aim_n.cockpit_active())
		var vis0 := (m as Node3D).visible
		var pr := OS.get_environment("TRBE2_PITRED") == "1"
		var cam := get_viewport().get_camera_3d()
		if pr:
			(m as Node3D).visible = false
		await RenderingServer.frame_post_draw
		await RenderingServer.frame_post_draw
		var ia := get_viewport().get_texture().get_image()
		(m as Node3D).visible = false
		await RenderingServer.frame_post_draw
		await RenderingServer.frame_post_draw
		var ib := get_viewport().get_texture().get_image()
		(m as Node3D).visible = vis0
		var w := mini(ia.get_width(), ib.get_width())
		var h := mini(ia.get_height(), ib.get_height())
		var same := 0
		var tot := 0
		for y in range(0, h, 4):
			for x in range(0, w, 4):
				var ca := ia.get_pixel(x, y)
				var cb := ib.get_pixel(x, y)
				tot += 1
				if absf(ca.r - cb.r) + absf(ca.g - cb.g) + absf(ca.b - cb.b) < 0.06:
					same += 1
		var open := 100.0 * float(same) / maxf(1.0, float(tot))
		out["pit_open_pct"] = snappedf(open, 0.1)
		var shots_dir := OS.get_environment("TRBE2_SHOTS")
		if shots_dir != "":
			ia.save_png(shots_dir.path_join("pit_drawn%s.png" % ("_red" if pr else "")))
			ib.save_png(shots_dir.path_join("pit_hidden%s.png" % ("_red" if pr else "")))
		L("pit view: cockpit active %s, model visible at start %s, camera %s, eye y %.2f above the craft origin, %d px sampled, %.1f %% open%s" % [str(act), str(vis0), str(cam.name) if cam != null else "-", (cam.global_position - (c as Node3D).global_position).dot((c as Node3D).global_basis.y) if cam != null else -1.0, tot, open, " (red: model hidden in both frames)" if pr else ""])
		check("PIT", act and open < 99.0 and open >= 40.0, "cockpit view %s, %.1f %% of the frame open through the glass (gate 40..99 %%: below 99 = the cockpit is drawn)" % ["on" if act else "NOT on", open])
		await RI.tap(get_tree(), KEY_V)
		await _wait(0.5)
	# engine glows: each vulengines jet sits on a model nozzle (FLIGHT now, HOVER after Z below); gate <= 0.3 m in both, jets along the socket's +Z
	var gf: Dictionary = _glows(c, m, "FLIGHT")
	out["glow_off_m"] = gf.worst
	out["glows"] = gf.n
	# land: 8 m up in FLIGHT, one tap of Space (the VULFLIGHT landing case), 12 s
	RI.key(KEY_S, true)   # throttle to zero first (S lowers it while flying)
	await _wait(3.0)
	RI.key(KEY_S, false)
	L("throttle %.2f before the landing setup" % float(c.get("throttle")))
	await RI.tap(get_tree(), KEY_Z)   # back to HOVER for the landing
	await _wait(2.0)
	L("hover for the landing: " + _vst(c))
	await _wait(2.0)   # the pivots settle into HOVER
	var gh: Dictionary = _glows(c, m, "HOVER")
	out["glow_off_hover_m"] = gh.worst
	if is_e2 and not LD.flag("ffx02_trebuchet_fx_v66"):
		var lim := 0.3
		check("GLOWS", gf.n == 2 and gh.n == 2 and gf.worst <= lim and gh.worst <= lim and gf.axis <= 5.0 and gh.axis <= 5.0,
			"%d/%d glows, worst %.2f m (FLIGHT) / %.2f m (HOVER) off the model's nozzle sockets (limit %.1f), jet axis off the socket +Z %.1f / %.1f deg" % [gf.n, gh.n, gf.worst, gh.worst, lim, gf.axis, gh.axis])
	var q: Vector3 = c.global_position
	c.global_position = Vector3(q.x, _ground(q) + 8.0, q.z)
	c.velocity = Vector3.ZERO
	if c.get("plane_speed") != null:
		c.plane_speed = 0.0   # setup, as VULFLIGHT's landing case: 8 m up, no speed, no throttle
	await _wait(0.5)
	RI.key(KEY_CTRL, true)   # HOVER: Ctrl lowers; held until the gear takes the weight or 12 s
	for i in 24:
		await _wait(0.5)
		if i % 2 == 1:
			L("land t=%.1f %s msg=%s" % [i * 0.5 + 0.5, _vst(c), str(c.get("flight_message"))])
		if bool(c.landed) or String(c.flight_state) == "parked":
			break
	RI.key(KEY_CTRL, false)
	if not bool(c.landed):
		await RI.tap(get_tree(), KEY_SPACE)   # the landing key, low and slow
		for i in 12:
			await _wait(0.5)
		L("after Space: %s msg=%s" % [_vst(c), str(c.get("flight_message"))])
	await _wait(1.0)
	out["landed"] = bool(c.landed)
	L("LAND (info: the probe's placed-hover landing fails the same way on T1) after the descent: " + _vst(c))
	var verdict := fails.is_empty()
	print("TRBE2 VERDICT %s %s %s" % ["PASS" if verdict else "FAIL", str(fails), JSON.stringify(out)])
	return verdict
