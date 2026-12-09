extends SceneTree
## V68 CORNERSOCKET real-game gate (CS-1, Claude2 8 Dec 2026). The real game, desert play row, survival on, Rim ON (REACH_DESERTRIM_V67=on).
## Lines: CS-OFF / CS-TABLE / CS-FORT / CS-GROUND / CS-WALK / CS-BUILD / CS-GATES / CS-NAV / CS-DRAW (+ CS-SUMMARY). Exit 0 only if every line passes.
##   godot [--fixed-fps 60] --path . --script res://tests/v68/cornersocket/probe_cs.gd [-- --want=off]
## Green: REACH_CORNERSOCKET_V68=on REACH_FORTTURRET_V68=on. Switch-off run: neither set (data false) + --want=off -> CS-OFF PASS only when no socket
##   node exists, the build key is unbound and the fortress turrets (if on) keep CTR01_FORT_b's 2.75 m spots.
## Reds (each must FAIL its line): REACH_CORNERSOCKET_V68=on with --want=off -> CS-OFF; REACH_CORNERSOCKET_CONTROL=nocut -> CS-FORT (clips the kit);
##   =offset / =wrongsocket -> CS-FORT; =nocollar -> CS-WALK; =nosnap -> CS-BUILD; =nonav -> CS-NAV (CS1 ADD1); =gatebuild -> CS-GATES and CS-TABLE
##   (CS1 ADD10); =noopening -> CS-GATENAV (CS1 ADD10, was widecolumn).
## Expected values come from the layout file and the CS-1 audit numbers (102 corners, 22 gate corners), not from the code under test.
## CS1 ADD10 (Costa 02:24Z 9 Dec "No turrets honestly"): gate corners are not sockets (full Anvil 80 sockets); no gate column.
## CS1 ADD8 (Costa 01:39Z 9 Dec): CS-DECKFLOOR (deckfloor_row.gd): squads walk ground -> firing step -> walkway -> ground on the fortress corners'
##   deck sheets. Reds: =nodeckfloor, =nodecklink, =nodeckslack each FAIL CS-DECKFLOOR. Needs MAMMOTH GB3b/GB3c folded (else CS-DECKFLOOR FAILs, says so).
## CS1 ADD8b (Claude1 03:59Z): CS-HITCH (a turret placed in play: no frame over the normal slowest + 2 ms; our work <= 2 ms a frame; red
##   REACH_CORNERSOCKET_CONTROL=deckbakeonce FAILs it) and CS-DECKELITE (4 Elites r 0.42 to the firing step: arrive another way or skip, never stick;
##   red REACH_MAMMOTH_FLOOR_CONTROL=nowidth FAILs it). Both need MAMMOTH GB3b/GB3c folded (tools/v68/mammoth_fold.py) and ADD8's mammoth_floor.gd.
## Fiction: a video game.
const Surv := preload("res://fps/v67/survival/surv.gd")
const DropInWait := preload("res://tests/v67surv/dropin_wait.gd")
const CSL := preload("res://fps/v68/cornersocket/loader.gd")
const CSN := preload("res://fps/v68/cornersocket/cornersocket.gd")
const FT := preload("res://fps/v68/fortturret/loader.gd")
const DLoader := preload("res://sim/v66/desert/loader.gd")
const Terrain := preload("res://sim/v66/desert/terrain.gd")
var game: Node
var want := "on"
var fails := 0


func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--want="): want = a.substr(7)
	if OS.get_environment("REACH_SURVIVAL_V67") == "": OS.set_environment("REACH_SURVIVAL_V67", "on")
	if OS.get_environment("REACH_DESERTRIM_V67") == "": OS.set_environment("REACH_DESERTRIM_V67", "on")   # demo ground = Rim ON
	create_timer(1500.0).timeout.connect(func():
		print("CS: FAIL (watchdog)")
		quit(3))
	root.size = Vector2i(1600, 900)
	game = (load("res://fps/scenes/main.tscn") as PackedScene).instantiate()
	DropInWait.quiet(game)
	root.add_child(game)
	_run.call_deferred()


func _line(tag: String, ok: bool, body: String) -> void:
	if not ok: fails += 1
	print("%s: %s (%s)" % [tag, "PASS" if ok else "FAIL", body])


func _org() -> Vector3:
	var fb: Dictionary = Terrain.pois().get("firebase_anvil", {"x": 0.0, "z": 0.0})
	return Vector3(float(fb["x"]), 0.0, float(fb["z"]))


func _vertex(ring: String, vid: String) -> Vector3:
	for v in DLoader.json("anvil_layout.json").get("vertices", []):
		if String(v.ring) == ring and String(v.id) == vid:
			return _org() + Vector3(float(v.x), 0, float(v.z))
	return Vector3.INF


## CS1 ADD4: the V68 s4g start (s4gstart_v67: Firebase Command, Vehicle Depot and Air Pad; no wall kit) or the full ten-building Anvil
var s4g_layout := false
var built_sk = null      ## the socket CS-BUILD built on (CS-NAV rounds it)


func _kept_vertices(cs) -> Array:
	var out: Array = []
	var skipped: Array = cs.stats.get("rings_skipped", [])
	for v in DLoader.json("anvil_layout.json").get("vertices", []):
		if not skipped.has(String(v.ring)):
			out.append(v)
	return out


## a free non-gate socket on a built ring, away from the fortress pair: barracks v0 (CS-1 audit) when it is built, else the first such corner
func _free_socket(cs):
	var b = cs.socket_of("barracks", "v0")
	if b != null and int(b.turret) < 0:
		return b
	for sk in cs.sockets:
		if int(sk.turret) < 0 and not bool(sk.gate) and String(sk.rings[0][0]) != "firebase_command" and String(cs.refuse_reason(sk)) == "":
			return sk
	return null


## CS1 ADD10: the layout's gate corners on the built rings (from the layout file: a vertex with a gate edge), world points
func _gate_vertices(cs) -> Array:
	var out: Array = []
	for v in _kept_vertices(cs):
		for b in (v.get("incident", {}) as Dictionary):
			if String(v.incident[b]).begins_with("gate"):
				out.append(v)
				break
	return out


func _sk_xyz(cs, sk) -> Vector3:
	var org := _org()
	return org + Vector3(float(sk.x), 0, float(sk.z))


func _run() -> void:
	var LS = load("res://client/v60/loadscreen/loadscreen.gd") if ResourceLoader.exists("res://client/v60/loadscreen/loadscreen.gd") else null
	for i in 20: await process_frame
	var w := 0.0
	while LS != null and LS.active() and w < 240.0:
		await create_timer(0.5, true, false, true).timeout
		w += 0.5
	load("res://tests/v66common/unpause_v66.gd").unpause(game)
	print("CS start: ", await DropInWait.clear(self, game), "; rim env '%s', sockets %s, fortturret %s, control '%s'" % [OS.get_environment("REACH_DESERTRIM_V67"), CSL.flag(), FT.flag(), CSL.control()])
	var cs = CSN.get_current()
	var ftn = game.get_meta("fortturret_v68_node") if game.has_meta("fortturret_v68_node") else null
	if want == "off":
		var named := game.find_children("CornerSocketsV68", "", true, false).size()
		var spots: Array = []
		var at_b := true
		if ftn != null:
			for t in ftn.turrets:
				var v := _vertex("firebase_command", String(t.vid))
				var p: Vector3 = (t.root as Node3D).global_position
				var dd := Vector2(p.x - v.x, p.z - v.z).length()
				spots.append("%s %.3f m from its corner" % [String(t.vid), dd])
				if absf(dd - 2.75) > 0.01: at_b = false
		_line("CS-OFF", cs == null and named == 0 and not InputMap.has_action(CSN.ACTION) and at_b, "socket node %s (%d named), build key bound %s, fortress turrets %s" % [cs != null, named, InputMap.has_action(CSN.ACTION), ", ".join(spots) if not spots.is_empty() else "off"])
		quit(0 if fails == 0 else 1)
		return
	if cs == null:
		_line("CS-TABLE", false, "no socket node (switch %s, Anvil on %s)" % [CSL.flag(), load("res://fps/v66/desert/anvil_layout.gd").on()])
		quit(1)
		return
	_table(cs)
	await _fort(cs, ftn)
	_ground(cs)
	await _walk(cs)
	await _build(cs, ftn)
	await load("res://tests/v68/cornersocket/deckfloor_row.gd").new()._wait_tree(self, cs)   # CS1 ADD8b: the build key's turret is staged over frames: let it finish first
	_gatesrow(cs, ftn)
	_navrow(cs)
	_csnav(cs)
	_gatenavrow(cs)
	_decknavrow(cs)
	var dfr = load("res://tests/v68/cornersocket/deckfloor_row.gd").new()   # CS1 ADD8
	var rr: Array = await dfr.run(self, game, cs, CSL)
	_line("CS-DECKFLOOR", rr[0], rr[1])
	var re: Array = await load("res://tests/v68/cornersocket/deckfloor_row.gd").new().run_elite(self, game, cs, CSL)   # CS1 ADD8b
	_line("CS-DECKELITE", re[0], re[1])
	if ftn == null: ftn = game.get_meta("fortturret_v68_node") if game.has_meta("fortturret_v68_node") else null
	var rh: Array = await load("res://tests/v68/cornersocket/deckfloor_row.gd").new().run_hitch(self, cs, ftn, CSL, _free_socket(cs))   # CS1 ADD8b, last: it builds a turret
	_line("CS-HITCH", rh[0], rh[1])
	_draw()
	print("CS-SUMMARY: ", JSON.stringify(cs.summary()))
	print("CS: %s (%d lines failed)" % ["PASS" if fails == 0 else "FAIL", fails])
	quit(0 if fails == 0 else 1)


func _table(cs) -> void:
	var st: Dictionary = cs.stats
	var gate := 0
	var set0 := ""
	var gate_in := 0   # CS1 ADD10: gate corners must not be sockets
	for sk in cs.sockets:
		if bool(sk.gate): gate_in += 1
	gate = cs.gate_corners.size() if cs.get("gate_corners") != null else -1
	s4g_layout = not bool(st.get("walls_built", true)) or not (st.get("rings_skipped", []) as Array).is_empty()
	var v0 = cs.socket_of("firebase_command", "v0")
	if v0 != null: set0 = "+".join(cs.set_kinds(v0))
	if not s4g_layout:
		var want0 := "firing_step+landing_firing_step_right+landing_walkway_left+socket_titanium+titanium+turret+walkway"   # CS-1 audit, firebase_command v0
		_line("CS-TABLE", int(st.sockets) == 80 and gate == 22 and gate_in == 0 and set0 == want0 and v0 != null and absf(float(v0.rest_yaw_deg) - 90.0) < 0.5,
			"full Anvil: %d sockets (80 = 102 - 22 gate corners, CS1 ADD10), %d gate corners kept apart (22), gate corners among the sockets %d (0), table %d ms, v0 set %s, v0 rest yaw %.1f (90)" % [int(st.sockets), gate, gate_in, int(st.ms), set0, float(v0.rest_yaw_deg) if v0 != null else -1.0])
		return
	# s4g: one socket per distinct corner of the built rings (merged as the table merges), gates only if the wall kit is built
	var want := 0
	var seen: Array = []
	var want_g := _gate_vertices(cs).size()
	for v in _kept_vertices(cs):
		var q := Vector2(float(v.x), float(v.z))
		var dup := false
		for o in seen:
			if (o as Vector2).distance_to(q) <= float(CSL.val("merge_m", 0.05)): dup = true
		if not dup:
			seen.append(q)
			want += 1
	var walls: bool = bool(st.get("walls_built", true))
	_line("CS-TABLE", int(st.sockets) == want - want_g and gate == want_g and gate_in == 0 and (walls or set0 == "") and v0 != null and absf(float(v0.rest_yaw_deg) - 90.0) < 0.5,
		"s4g start: rings skipped %s, walls built %s; %d sockets (%d corners on the built rings less %d gate corners), %d gate corners kept apart (%s), gate corners among the sockets %d, v0 set '%s' (%s), v0 rest yaw %.1f (90), table %d ms" % [
		str(st.get("rings_skipped", [])), str(walls), int(st.sockets), want, want_g, gate, "with the wall kit" if walls else "no wall kit: still no turrets there", gate_in, set0, "the kit's" if walls else "empty: no wall kit",
		float(v0.rest_yaw_deg) if v0 != null else -1.0, int(st.ms)])


func _fort(cs, ftn) -> void:
	if ftn == null:
		_line("CS-FORT", false, "no fortress turret node (REACH_FORTTURRET_V68=on?)")
		return
	var space := root.find_world_3d().direct_space_state
	var notes: Array = []
	var ok: bool = ftn.turrets.size() >= 2
	for vid in ["v0", "v16"]:
		var t = null
		for tt in ftn.turrets:
			if String(tt.vid) == vid: t = tt
		if t == null:
			notes.append(vid + " MISSING")
			ok = false
			continue
		var v := _vertex("firebase_command", vid)
		var p: Vector3 = (t.root as Node3D).global_position
		var d := Vector2(p.x - v.x, p.z - v.z).length()
		var ex: Array = [(t.body as CollisionObject3D).get_rid(), (t.head_body as CollisionObject3D).get_rid()]
		var hits: Array = []
		var yn: Node3D = t.yaw_n
		var y0 := yn.rotation.y
		for k in 12:   # pedestal once, the head through a full turn (12 yaws)
			yn.rotation.y = deg_to_rad(float(k) * 30.0)
			await physics_frame
			for b in ([t.body, t.head_body] if k == 0 else [t.head_body]):
				var sb := b as StaticBody3D
				for ow in sb.get_shape_owners():
					for s in sb.shape_owner_get_shape_count(ow):
						var q := PhysicsShapeQueryParameters3D.new()
						q.shape = sb.shape_owner_get_shape(ow, s)
						q.transform = sb.global_transform * sb.shape_owner_get_transform(ow)
						q.exclude = ex
						q.collision_mask = 1 | 4 | 512
						for h in space.intersect_shape(q, 16):
							var c: Node = h.collider
							var path := String(c.get_path())
							if path.contains("Anvil") or path.contains("EdgeCap") or path.contains("CornerSockets"):   # the kit, its caps, the collar
								var nm := "%s:%s#%d" % [vid, c.name, int(h.shape)]
								if not hits.has(nm): hits.append(nm)
		yn.rotation.y = y0
		notes.append("%s %.3f m from its corner, yaw %.1f, kit/collar clips %d %s" % [vid, d, rad_to_deg((t.root as Node3D).rotation.y), hits.size(), str(hits.slice(0, 3))])
		if d > 0.01 or absf(rad_to_deg((t.root as Node3D).rotation.y) - 90.0) > 0.5 or not hits.is_empty():
			ok = false
	var st: Dictionary = cs.stats
	# CS1 ADD6: with no wall kit (s4g start) there is nothing to cut: the cut counts are N/A and must be 0. With a wall kit they must be > 0
	# (red: REACH_CORNERSOCKET_CONTROL=nocut on the full Anvil fails here).
	var kit: bool = bool(cs.walls_built)
	if kit:
		ok = ok and int(st.boxes_missing) == 0 and int(st.boxes_removed) > 0 and int(st.hidden_instances) > 0
	else:
		ok = ok and int(st.boxes_removed) == 0 and int(st.hidden_instances) == 0 and int(st.cut_pieces) == 0
	_line("CS-FORT", ok, "%s; %s; hidden %d, cut %d, boxes removed %d (missing %d), caps off %d; control '%s'" % ["; ".join(notes), "wall kit built: the corner sets must be cut" if kit else "no wall kit (s4g start): cuts N/A, must be 0", int(st.hidden_instances), int(st.cut_pieces), int(st.boxes_removed), int(st.boxes_missing), int(st.caps_disabled), CSL.control()])


## the collar ramp's foot on the Rim ground: its foot is laid at the corner's ground height; the gap to the terrain under its 4 outer foot points
func _ground(cs) -> void:
	var worst := 0.0
	var notes: Array = []
	for vid in ["v0", "v16"]:
		var sk = cs.socket_of("firebase_command", vid)
		if sk == null or sk.collar == null:
			notes.append(vid + " no collar")
			worst = 99.0
			continue
		var c := _vertex("firebase_command", vid)
		var gy := Terrain.height_at(c.x, c.z)
		for a in range(0, 360, 30):
			var pp := c + Vector3(cos(deg_to_rad(a)), 0, sin(deg_to_rad(a))) * 3.6
			worst = maxf(worst, absf(Terrain.height_at(pp.x, pp.z) - gy))
		notes.append(vid)
	_line("CS-GROUND", worst <= 0.15, "terrain under the collar ring (r 3.6, 12 points) differs from the corner by at most %.3f m (want <= 0.15: else the ramp foot floats or sinks) at %s" % [worst, ", ".join(notes)])


func _capsule() -> CharacterBody3D:
	var body := CharacterBody3D.new()
	var c := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.35
	cap.height = 1.9
	c.shape = cap
	c.position = Vector3(0, 0.95, 0)
	body.add_child(c)
	body.floor_max_angle = deg_to_rad(45.0)
	body.floor_snap_length = 0.5
	game.add_child(body)
	return body


func _walk_to(body: CharacterBody3D, tg: Vector3, frames: int) -> void:
	for f in frames:
		var to: Vector3 = tg - body.global_position
		to.y = 0
		if to.length() < 0.15:
			break
		var hv := to.normalized() * 2.4
		body.velocity = Vector3(hv.x, body.velocity.y - 9.8 / 60.0 if not body.is_on_floor() else 0.0, hv.z)
		body.move_and_slide()
		await physics_frame


## the walk-round: from each deck, round the turret on the collar, onto the other deck (stand-in capsule r 0.35, h 1.9, crouch speed)
func _walk(cs) -> void:
	if not bool(cs.walls_built):
		# CS1 ADD6: N/A without a wall kit: no decks to walk between. The collar holds no walk ring then (no deck edges): count its shapes.
		var shapes := 0
		for vid in ["v0", "v16"]:
			var col = cs.socket_of("firebase_command", vid).collar
			if col != null and is_instance_valid(col):
				for b in (col as Node).find_children("*", "CollisionShape3D", true, false):
					shapes += 1
				for b in (col as Node).find_children("*", "CollisionObject3D", true, false):
					for ow in (b as CollisionObject3D).get_shape_owners():
						shapes += (b as CollisionObject3D).shape_owner_get_shape_count(ow)
		_line("CS-WALK", true, "N/A: no wall kit (s4g start), no decks to walk between; collar collision shapes at v0/v16 %d" % shapes)
		return
	var body := _capsule()
	var tops: Dictionary = CSL.val("deck_top_m", {})
	var notes: Array = []
	var ok := true
	var org := _org()
	for vid in ["v0", "v16"]:
		var sk = cs.socket_of("firebase_command", vid)
		var c := _vertex("firebase_command", vid)
		var gy := Terrain.height_at(c.x, c.z)
		var decks: Array = []
		for e in sk.set:
			if String(e[1]) == "whole" or not tops.has(String(cs.cfg.walls[int(e[0])].kind)):
				continue
			var xf: Transform3D = cs.xfs[int(e[0])]
			var p: Vector3 = org + xf * Vector3(4.5 if String(e[1]) == "E" else -4.5, 0, -0.69)
			p.y = Terrain.height_at(p.x, p.z) + float(tops[String(cs.cfg.walls[int(e[0])].kind)])
			decks.append([p, String(cs.cfg.walls[int(e[0])].kind)])
		if decks.size() != 2:
			notes.append("%s decks %d" % [vid, decks.size()])
			ok = false
			continue
		for dirn in [0, 1]:
			var a: Array = decks[dirn]
			var b: Array = decks[1 - dirn]
			body.global_position = (a[0] as Vector3) + Vector3(0, 0.1, 0)
			body.velocity = Vector3.ZERO
			var aa := atan2((a[0] as Vector3).z - c.z, (a[0] as Vector3).x - c.x)
			var ab := atan2((b[0] as Vector3).z - c.z, (b[0] as Vector3).x - c.x)
			var span := wrapf(ab - aa, -PI, PI)
			var low := 99.0
			for k in 10:
				var tg: Vector3 = c + Vector3(cos(aa + span * float(k) / 8.0), 0, sin(aa + span * float(k) / 8.0)) * 3.2 if k < 9 else b[0]
				await _walk_to(body, tg, 240)
				low = minf(low, body.global_position.y - gy)
			var end := body.global_position
			var reach := Vector2(end.x - (b[0] as Vector3).x, end.z - (b[0] as Vector3).z).length()
			notes.append("%s %s->%s reached %.2f m, end %.2f m up (deck %.2f), lowest %.2f" % [vid, a[1], b[1], reach, end.y - gy, (b[0] as Vector3).y - gy, low])
			if reach > 0.3 or absf(end.y - (b[0] as Vector3).y) > 0.1 or low < 0.3:
				ok = false
	body.queue_free()
	_line("CS-WALK", ok, "%s; control '%s'" % ["; ".join(notes), CSL.control()])


## build any time on the real Anvil (buildings loaded): snap + fan on a free corner, place, taken; keep-out refusals across all corners
func _build(cs, ftn) -> void:
	var notes: Array = []
	var ok := true
	var org := _org()
	var refused: Array = []
	var arcs: Array = []
	for sk in cs.sockets:
		var why: String = cs.refuse_reason(sk)
		if why != "" and why != "taken":
			refused.append("%s %s" % [String(sk.rings[0][0]) + "/" + String(sk.rings[0][1]), why])
	notes.append("keep-out refusals over all free corners %d (CS-1 audit: nearest building 3.90 m > 3.85, so 0) %s" % [refused.size(), str(refused.slice(0, 3))])
	if not refused.is_empty(): ok = false
	var sk = _free_socket(cs)
	if sk == null:
		_line("CS-BUILD", false, "no free non-gate corner on a built ring")
		return
	built_sk = sk
	var lab := "%s/%s" % [String(sk.rings[0][0]), String(sk.rings[0][1])]
	var corner := _sk_xyz(cs, sk)
	cs.begin_build()
	cs.update_ghost(corner + Vector3(3.0, 0, 2.6))
	var g := Vector2(cs.ghost_at.x - corner.x, cs.ghost_at.z - corner.z).length()
	var arc: Dictionary = cs.ghost_arc
	notes.append("snap %.3f m from %s, fan rays %d, clear %d deg" % [g, lab, (arc.get("rays", []) as Array).size(), int(arc.get("clear_deg", -1))])
	if g > 0.01 or (arc.get("rays", []) as Array).size() != 180: ok = false
	var idx: int = cs.confirm_build()
	if ftn == null: ftn = game.get_meta("fortturret_v68_node") if game.has_meta("fortturret_v68_node") else null
	var t = ftn.turrets[idx] if ftn != null and idx >= 0 else null
	var p: Vector3 = (t.root as Node3D).global_position if t != null else Vector3.INF
	notes.append("placed %d at %.3f m from the corner" % [idx, Vector2(p.x - corner.x, p.z - corner.z).length()])
	if t == null or Vector2(p.x - corner.x, p.z - corner.z).length() > 0.01: ok = false
	cs.begin_build()
	cs.update_ghost(corner)
	var again: int = cs.confirm_build()
	notes.append("same corner again %d ('%s')" % [again, cs.ghost_ok])
	if again != -1: ok = false
	_line("CS-BUILD", ok, "%s; control '%s'" % ["; ".join(notes), CSL.control()])


## CS-GATES (CS1 ADD10, Claude1 6253097686 / 6253103435; Costa 02:24Z "No turrets honestly", 02:25Z keep the kit's small turret): at every gate corner of
## the built rings (from the layout file) all 3 turret types are refused with the gate reason; the build ghost aimed there shows the reason over the fan
## and places nothing; fortturret.add_at_socket refuses it. Every corner 18 m from a gate corner still accepts a CTR-01, and one is built there through
## the ghost (CS-GATENAV then checks the gate beside it). Works on the full Anvil and on the s4g start (no wall kit). Red: =gatebuild must FAIL.
var beside_built = null
func _gatesrow(cs, ftn) -> void:
	var gv := _gate_vertices(cs)
	var org := _org()
	var why: String = String(cs.get("GATE_WHY")) if cs.get("GATE_WHY") != null else "Gate corner: no turrets"
	var refused := {"ctr01": 0, "kit_turret": 0, "mg_nest": 0}
	var ghost_ok := 0
	var label_ok := 0
	var add_ok := 0
	var bad := ""
	if ftn == null: ftn = game.get_meta("fortturret_v68_node") if game.has_meta("fortturret_v68_node") else null
	for v in gv:
		var cg := org + Vector3(float(v.x), 0, float(v.z))
		for kind in refused:
			var r: String = cs.refuse_at(cg, kind) if cs.has_method("refuse_at") else ""
			if r == why: refused[kind] += 1
			elif bad == "": bad = "%s/%s %s -> '%s'" % [String(v.ring), String(v.id), kind, r]
		cs.begin_build()
		cs.update_ghost(cg + Vector3(0.5, 0, 0.4))
		var lb = cs.get_node_or_null("BuildWhyV68")
		if lb != null and lb.visible and String(lb.text) == why: label_ok += 1
		var n0: int = ftn.turrets.size() if ftn != null else 0
		if cs.confirm_build() == -1 and (ftn == null or ftn.turrets.size() == n0): ghost_ok += 1
		cs.end_build()
		var g = cs.gate_of(String(v.ring), String(v.id)) if cs.has_method("gate_of") else cs.socket_of(String(v.ring), String(v.id))
		if g == null: g = cs.socket_of(String(v.ring), String(v.id))
		if g != null and ftn != null and ftn.add_at_socket(g) == -1: add_ok += 1
	var n := gv.size()
	var ok: bool = n > 0 and ghost_ok == n and label_ok == n and add_ok == n
	for k in refused:
		if int(refused[k]) != n: ok = false
	# the corners 18 m beside a gate corner still take a CTR-01; one is built through the ghost
	var bes: Array = []
	for sk in cs.sockets:
		for v in gv:
			if absf(Vector2(float(sk.x), float(sk.z)).distance_to(Vector2(float(v.x), float(v.z))) - 18.0) < 0.3:
				bes.append(sk)
				break
	var free := 0
	for sk in bes:
		if String(cs.refuse_reason(sk)) == "" or (int(sk.turret) >= 0): free += 1
	var built := -1
	for sk in bes:
		if int(sk.turret) < 0 and String(cs.refuse_reason(sk)) == "":
			cs.begin_build()
			cs.update_ghost(_sk_xyz(cs, sk) + Vector3(0.3, 0, -0.2))
			built = cs.confirm_build()
			cs.end_build()
			if built >= 0: beside_built = sk
			break
	if bes.is_empty() or free != bes.size() or built < 0: ok = false
	_line("CS-GATES", ok, "%s: gate corners %d (layout file, built rings): refused ctr01 %d, kit_turret %d, mg_nest %d; ghost refused %d, reason over the fan %d ('%s'); add_at_socket refused %d; corners 18 m beside a gate corner %d, accept a CTR-01 %d (or hold one), built one through the ghost: index %d at %s%s; control '%s'" % [
		"s4g start" if s4g_layout else "full Anvil", n, refused.ctr01, refused.kit_turret, refused.mg_nest, ghost_ok, label_ok, why, add_ok, bes.size(), free, built,
		(String(beside_built.rings[0][0]) + "/" + String(beside_built.rings[0][1])) if beside_built != null else "-", ("; first bad: " + bad) if bad != "" else "", CSL.control()])


func _draw() -> void:
	var dc := RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)
	var cs = CSN.get_current()
	_line("CS-DRAW", dc <= 2000, "draw calls this frame %d (ceiling 2,000; this probe's camera, not the perf walk); socket nodes: cut ends %d, collar ramps %d, columns %d" % [dc, int(cs.stats.cut_pieces), int(cs.stats.get("collar_ramps", 0)), int(cs.stats.columns)])


## CS1 ADD1: the turrets, collars and the gate column built above are closed on the soldier grid (game.soldiers.nav = the desert nav): a 15 m path
## across each (4 headings through the corner) goes round, no point within the base radius (gate: the column) or inside a collar sector.
## The baked kit walls also close cells, so paths that the walls already force round are reported, not failed: a FAIL needs a THROUGH.
func _navrow(cs) -> void:
	var d = game.get("soldiers")
	var nav = d.get("nav") if d != null else null
	if nav == null or not (nav as Object).has_method("add_obstacle"):
		_line("CS-NAV", false, "no desert nav on game.soldiers")
		return
	var notes: Array = []
	var ok := true
	var n_ids := 0
	var specs: Array = [cs.socket_of("firebase_command", "v0"), cs.socket_of("firebase_command", "v16"), built_sk]
	for sk0 in cs.sockets:   # the gate corner CS-BUILD built on (none on the s4g start: no wall kit)
		if bool(sk0.gate) and int(sk0.turret) >= 0:
			specs.append(sk0)
			break
	for sk in specs:
		if sk == null or int(sk.turret) < 0:
			notes.append("a socket with no turret")
			ok = false
			continue
		var spec := [String(sk.rings[0][0]), String(sk.rings[0][1])]
		var ids: Array = sk.get("nav_ids", [])
		n_ids += ids.size()
		var have := 0
		for id in ids:
			if (nav.obstacles as Dictionary).has(String(id)): have += 1
		var c := _sk_xyz(cs, sk)
		var r := 0.9 if bool(sk.gate) else 2.6   # CS1 ADD3: the PC probe's base-disc line (r 2.6)
		var polys: Dictionary = cs.nav_polys(sk)
		var res: Array = []
		for h in [0, 45, 90, 135]:
			var dv := Vector3(cos(deg_to_rad(h)), 0, sin(deg_to_rad(h)))
			var a := c + dv * 7.5
			var b := c - dv * 7.5
			var path: PackedVector3Array = nav.find_path(a, b)
			if path.is_empty():
				res.append("%d none" % h)
				continue
			var pts: Array = [Vector2(a.x, a.z)]
			for q in path: pts.append(Vector2(q.x, q.z))
			var L := 0.0
			var through := false
			for k in pts.size() - 1:
				L += (pts[k] as Vector2).distance_to(pts[k + 1])
				for t in 21:
					var pp: Vector2 = (pts[k] as Vector2).lerp(pts[k + 1], float(t) / 20.0)
					if pp.distance_to(Vector2(c.x, c.z)) < r: through = true
					for part in polys:
						pass   # CS1 ADD3: the collar deck is walkable (Q3-A)
			if through: ok = false
			res.append("%d %.1f m%s" % [h, L, " THROUGH" if through else ""])
		if have != ids.size() or ids.is_empty(): ok = false
		notes.append("%s/%s obstacles %d/%d: %s" % [spec[0], spec[1], have, ids.size(), ", ".join(res)])
	_line("CS-NAV", ok, "%s; control '%s'" % ["; ".join(notes), CSL.control()])


# ---- CS1 ADD2 ------------------------------------------------------------------------------------------------------------------------------------------
## CSNAV lines in the shape of the PC's tests/pcbatch/cs_nav.gd (Claude1 review 6247823236): per socket, open soldier cells on rings r 0/1.5/2.5/3.0/3.4/
## 3.9/5.0 m at 12 angles; find_path from 15 m out to the deck at r 3.2 at 8 angles: paths found, waypoints, dips inside r 2.6, solid-cell samples (0.5 m).
func _csnav(cs) -> void:
	var d = game.get("soldiers")
	var nv = d.get("nav") if d != null else null
	if nv == null or not (nv as Object).has_method("open_at"):
		print("CSNAV none: no desert nav on game.soldiers")
		return
	for sk in cs.sockets:
		if int(sk.turret) < 0:
			continue
		print(_csnav_line(nv, cs, sk, "%s/%s" % [String(sk.rings[0][0]), String(sk.rings[0][1])]))


static func _csnav_line(nv, cs_, sk, label: String) -> String:
	var org: Vector3 = cs_.layout.position
	var c := Vector3(org.x + float(sk.x), 0, org.z + float(sk.z))
	var rings: Array = []
	for r in [0.0, 1.5, 2.5, 3.0, 3.4, 3.9, 5.0]:
		var n := 0
		for k in 12:
			var a := TAU * float(k) / 12.0
			if nv.open_at("soldier", c + Vector3(cos(a), 0, sin(a)) * r): n += 1
		rings.append("r%.1f %d/12" % [r, n])
	var found := 0
	var wps: Array = []
	var dips := 0
	var solid := 0
	for k in 8:
		var a := TAU * float(k) / 8.0
		var dv := Vector3(cos(a), 0, sin(a))
		var p: PackedVector3Array = nv.find_path_cls(c + dv * 15.0, c + dv * 3.2, "soldier")
		if p.size() < 1:
			wps.append(0)
			continue
		found += 1
		wps.append(p.size())
		var prev := c + dv * 15.0
		var dipped := false
		for q in p:
			var steps := maxi(1, int(prev.distance_to(q) / 0.5))
			for t in steps + 1:
				var pp := prev.lerp(q, float(t) / float(steps))
				if Vector2(pp.x - c.x, pp.z - c.z).length() < 2.6: dipped = true
				if not nv.open_at("soldier", pp): solid += 1
			prev = q
		if dipped: dips += 1
	return "CSNAV %s gate %s turret %d: open %s; paths to r3.2 found %d/8, waypoints %s, dips inside r2.6 %d, solid-cell samples %d; control '%s'" % [
		label, str(bool(sk.gate)), int(sk.turret), ", ".join(rings), found, str(wps), dips, solid, CSL.control()]


## CS-GATENAV (Claude1 review 6247805563): no vehicle-grid cell inside a gate's clear opening is closed by a socket, the sockets still close cells
## (solid, vehicles path round), and the Elephant (wraith grid) plans through every gate that has a socketed corner, 25 m out to 25 m in, crossing the
## gate line inside the clear opening. CS1 ADD10: the turrets are on the corners beside the gates (none on a gate corner). Red: =noopening.
func _gatenavrow(cs) -> void:
	var d = game.get("soldiers")
	var nv = d.get("nav") if d != null else null
	if nv == null or not (nv as Object).has_method("find_path_cls"):
		_line("CS-GATENAV", false, "no desert nav on game.soldiers")
		return
	if cs.all_openings.is_empty():
		_line("CS-GATENAV", true, "no gates built (walls built %s): nothing to check" % str(cs.walls_built))
		return
	var org: Vector3 = cs.layout.position
	var o2 := Vector2(org.x, org.z)
	var open_closed := 0
	var cells := 0
	for id in nv.obstacles:
		if not String(id).begins_with("cs68_"):
			continue
		var rec: Dictionary = nv.obstacles[id]
		for name in rec.cells:
			if name == "soldier":
				continue
			var c = nv.cls[name]
			for i in rec.cells[name]:
				cells += 1
				var q := Vector2(-float(c.half) + (float(i % int(c.n)) + 0.5) * float(c.cell), -float(c.half) + (float(i / int(c.n)) + 0.5) * float(c.cell))
				if cs.in_opening(q, cs.all_openings, float(c.cell)): open_closed += 1
	var ok := open_closed == 0 and cells > 0
	var res: Array = []
	var gated := 0
	for op in cs.all_openings:
		var used := false
		for sk in cs.sockets:   # CS1 ADD10: no turret at a gate corner; a gate counts when a turret stands on a corner beside it (opening centre within 25 m)
			if int(sk.turret) < 0:
				continue
			if Vector2(float(sk.x), float(sk.z)).distance_to(op.c) <= 25.0: used = true
		if not used:
			continue
		gated += 1
		var c: Vector2 = (op.c as Vector2) + o2
		var nn: Vector2 = op.n
		var a3: Vector3 = nv.nearest_free_cls(Vector3(c.x + nn.x * 25.0, 0, c.y + nn.y * 25.0), "wraith", 6)
		var b3: Vector3 = nv.nearest_free_cls(Vector3(c.x - nn.x * 25.0, 0, c.y - nn.y * 25.0), "wraith", 6)
		var path: PackedVector3Array = nv.find_path_cls(a3, b3, "wraith")
		if path.size() < 1:
			ok = false
			res.append("%s none" % String(op.edge_id))
			continue
		var pts: Array = [Vector2(a3.x, a3.z)]
		for q in path: pts.append(Vector2(q.x, q.z))
		var L := 0.0
		var cross := INF
		for k in pts.size() - 1:
			var p0: Vector2 = pts[k]
			var p1: Vector2 = pts[k + 1]
			L += p0.distance_to(p1)
			var d0: float = (p0 - c).dot(nn)
			var d1: float = (p1 - c).dot(nn)
			if d0 * d1 <= 0.0 and absf(d0 - d1) > 1e-6:
				cross = minf(cross, absf((p0.lerp(p1, d0 / (d0 - d1)) - c).dot(op.u)))
		var good: bool = cross <= float(op.hw) and (pts[pts.size() - 1] as Vector2).distance_to(Vector2(b3.x, b3.z)) <= 4.5
		if not good: ok = false
		res.append("%s %.1f m, crosses %.1f m off centre%s" % [String(op.edge_id), L, cross, "" if good else " NOT THROUGH"])
	_line("CS-GATENAV", ok, "socketed gates %d/%d: %s; opening cells closed by sockets on the vehicle grids %d; cells the sockets close there %d; spared %d; fallback %d; control '%s'" % [
		gated, cs.all_openings.size(), " | ".join(res), open_closed, cells, int(cs.stats.get("gate_cells_spared", 0)), int(cs.stats.get("stamp_fallback", 0)), CSL.control()])


## CS-DECKNAV (CS1 ADD3, Claude1 review 6248057349, Costa Q3-A): the collar deck is open on the soldier grid. Per occupied wall-wall socket: the 8 deck
## points at r 3.2 are reachable (find_path ends on the point, no 0.5 m sample inside r 2.6), and a map soldier (deswalk-style 0.4 m sub-steps on open
## soldier cells, slide x / z) sent from one wall's deck (4.5 m along, 0.69 m in) to the other's arrives without going inside r 2.6.
## Red: REACH_CORNERSOCKET_CONTROL=deckblocked.
## CS1 ADD8: the deck sheets ride on MammothFloor's path hook; its _inner flag (the desert's own sand legs) sends a query straight to the desert grid
func _sheets_bypass(on: bool) -> void:
	var mp := "res://fps/v68/mammoth/mammoth_floor.gd"
	if not ResourceLoader.exists(mp): return
	var MF = load(mp)
	if "_inner" in MF: MF._inner = on


func _decknavrow(cs) -> void:
	var d = game.get("soldiers")
	var nv = d.get("nav") if d != null else null
	if nv == null or not (nv as Object).has_method("find_path_cls"):
		_line("CS-DECKNAV", false, "no desert nav on game.soldiers")
		return
	_sheets_bypass(true)   # CS1 ADD8: DECKNAV measures the desert grid itself; deck trips on a live deck sheet are CS-DECKFLOOR's
	var org: Vector3 = cs.layout.position
	var tops: Dictionary = CSL.val("deck_top_m", {})
	var ok := true
	var n := 0
	var pts := 0
	var reach := 0
	var dips := 0
	var walks := 0
	var walks_ok := 0
	var ondeck := 0
	var worst := 99.0
	var widest := 0.0
	var bad: Array = []
	for sk in cs.sockets:
		if int(sk.turret) < 0 or bool(sk.gate):
			continue
		n += 1
		var c := Vector3(org.x + float(sk.x), 0, org.z + float(sk.z))
		for k in 8:
			var a := TAU * float(k) / 8.0
			var dv := Vector3(cos(a), 0, sin(a))
			var tgt := c + dv * 3.2
			pts += 1
			var p: PackedVector3Array = nv.find_path_cls(c + dv * 15.0, tgt, "soldier")
			if p.size() < 1 or Vector2(p[p.size() - 1].x - tgt.x, p[p.size() - 1].z - tgt.z).length() > 0.5:
				continue
			reach += 1
			var prev := c + dv * 15.0
			for q in p:
				var m := maxi(1, int(prev.distance_to(q) / 0.5))
				var dipped := false
				for t in m + 1:
					var pp := prev.lerp(q, float(t) / float(m))
					if Vector2(pp.x - c.x, pp.z - c.z).length() < 2.6: dipped = true
				if dipped: dips += 1
				prev = q
		var dk: Array = []
		for e in sk.set:
			if String(e[1]) == "whole":
				continue
			var w: Dictionary = cs.cfg.walls[int(e[0])]
			if tops.has(String(w.kind)):
				var pl: Vector3 = (cs.xfs[int(e[0])] as Transform3D) * Vector3(4.5 if String(e[1]) == "E" else -4.5, 0, -0.69)
				dk.append(org + Vector3(pl.x, 0, pl.z))
		if dk.size() != 2:
			continue
		for dirn in [0, 1]:
			var r := _squad_walk(nv, c, dk[dirn], dk[1 - dirn])
			walks += 1
			worst = minf(worst, float(r[1]))
			if bool(r[0]): walks_ok += 1
			else: bad.append("%s/%s %.2f m short, closest %.2f" % [String(sk.rings[0][0]), String(sk.rings[0][1]), float(r[2]), float(r[1])])
			if float(r[1]) <= 3.6: ondeck += 1
			widest = maxf(widest, float(r[1]))
	# CS1 ADD4: the gate is set from what the 2 m soldier grid can represent (Claude1 6250791137 asked to decide): a 0.85 m deck ring is narrower than
	# one cell, so "every deck point at r 3.2 reachable" is not representable without opening cells that let lines cut the base (only 37/102 corners
	# can hold both). Gated: no path or walk inside r 2.6, every deck-to-deck walk arrives, and each turns the corner hugging the collar (closest
	# <= collar outer 3.6 + half a cell). Deck points reached are reported, not gated. Squads ON the deck come with the deck floor sheet (follow-up).
	if n == 0 or dips > 0 or walks_ok < walks or (walks > 0 and widest > 3.6 + 1.0): ok = false
	_sheets_bypass(false)
	_line("CS-DECKNAV", ok, "occupied wall-wall sockets %d; deck points reached %d/%d, dips inside r2.6 %d; squad walks deck to deck %d/%d, turning within the deck ring %d, closest %.2f m, widest turn %.2f m (<= 4.60)%s%s; control '%s'" % [
		n, reach, pts, dips, walks_ok, walks, ondeck, worst, widest, "" if bool(cs.walls_built) else " (no wall kit: no deck walks)", (" [" + ", ".join(bad.slice(0, 6)) + "]") if not bad.is_empty() else "", CSL.control()])


static func _squad_walk(nv, c: Vector3, pa: Vector3, pb: Vector3) -> Array:
	var p: PackedVector3Array = nv.find_path_cls(pa, pb, "soldier")
	if p.size() < 1:
		return [false, 99.0, pa.distance_to(pb)]
	var st := pa
	var lo := 99.0
	for q in p:
		var tq := Vector3(q.x, 0, q.z)
		for it in 200:
			var d := tq - st
			if d.length() < 0.05:
				break
			var dd := d.limit_length(0.4)
			if nv.is_free_pos(st + dd): st += dd
			else:
				var ax := Vector3(dd.x, 0, 0) if absf(dd.x) >= absf(dd.z) else Vector3(0, 0, dd.z)
				var bx := Vector3(0, 0, dd.z) if absf(dd.x) >= absf(dd.z) else Vector3(dd.x, 0, 0)
				if nv.is_free_pos(st + ax): st += ax
				elif nv.is_free_pos(st + bx): st += bx
				else: break
			lo = minf(lo, Vector2(st.x - c.x, st.z - c.z).length())
	var short := Vector2(st.x - pb.x, st.z - pb.z).length()
	return [short <= 0.3 and lo >= 2.6, lo, short]
