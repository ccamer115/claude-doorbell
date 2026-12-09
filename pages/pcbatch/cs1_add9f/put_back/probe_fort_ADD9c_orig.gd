extends SceneTree
## V68 FORTTURRET real-game gate (CTR01-FORT, Claude2 8 Dec 2026). The real game, desert play row, survival on, Rim ON (REACH_DESERTRIM_V67=on).
## Lines: FORT-OFF / FORT-HOOKS / FORT-PLACE / FORT-GROUND / FORT-LOS / FORT-AITARGET / FORT-FIRE / FORT-AIR / FORT-CREDIT / FORT-UNDERFIRE / FORT-DAMAGE / FORT-DAMAGE-LOW (+ FORT-SUMMARY). Exit 0 only if every line passes.
## CS1 ADD9/9b: FORT-UNDERFIRE (underfire_v68) runs with REACH_UNDERFIRE_V68=on; reds (each -> FORT-UNDERFIRE FAIL): REACH_UNDERFIRE_V68=off; REACH_UNDERFIRE_CONTROL=nostate.
##   godot [--headless --fixed-fps 60] --path . --script res://tests/v68/fortturret/probe_fort.gd [-- --want=off] [--air_s=240]
## Switch off run: REACH_FORTTURRET_V68 unset (data false) + --want=off -> FORT-OFF PASS only when no turret node exists (today's behaviour).
## Reds (each must FAIL its line): REACH_FORTTURRET_V68=on with --want=off -> FORT-OFF FAIL; REACH_FORTTURRET_CONTROL=count3 / shift -> FORT-PLACE FAIL;
##   =center -> FORT-PLACE FAIL (hull overlaps); =nofire -> FORT-FIRE FAIL; =nodamage -> FORT-DAMAGE FAIL; =quiet -> FORT-DAMAGE-LOW FAIL;
##   =noaitarget -> FORT-AITARGET FAIL; =onecredit -> FORT-CREDIT FAIL.
const Surv := preload("res://fps/v67/survival/surv.gd")
const DropInWait := preload("res://tests/v67surv/dropin_wait.gd")
const FTC := preload("res://fps/v68/fortturret/fortturret.gd")
const FT := preload("res://fps/v68/fortturret/loader.gd")
const DLoader := preload("res://sim/v66/desert/loader.gd")
const UF := preload("res://fps/v68/underfire/underfire.gd")   # CS1 ADD9
const Terrain := preload("res://sim/v66/desert/terrain.gd")
var game: Node
var want := "on"
var air_s := 240.0
var fails := 0

func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--want="): want = a.substr(7)
		if a.begins_with("--air_s="): air_s = float(a.substr(8))
	if OS.get_environment("REACH_SURVIVAL_V67") == "": OS.set_environment("REACH_SURVIVAL_V67", "on")
	if OS.get_environment("REACH_DESERTRIM_V67") == "": OS.set_environment("REACH_DESERTRIM_V67", "on")   # demo ground = Rim ON
	create_timer(1500.0).timeout.connect(func():
		print("FORT: FAIL (watchdog)")
		quit(3))
	root.size = Vector2i(1600, 900)
	game = (load("res://fps/scenes/main.tscn") as PackedScene).instantiate()
	DropInWait.quiet(game)
	root.add_child(game)
	_run.call_deferred()

func _line(tag: String, ok: bool, body: String) -> void:
	if not ok: fails += 1
	print("%s: %s (%s)" % [tag, "PASS" if ok else "FAIL", body])

func _run() -> void:
	var LS = load("res://client/v60/loadscreen/loadscreen.gd") if ResourceLoader.exists("res://client/v60/loadscreen/loadscreen.gd") else null
	for i in 20: await process_frame
	var w := 0.0
	while LS != null and LS.active() and w < 240.0:
		await create_timer(0.5, true, false, true).timeout
		w += 0.5
	load("res://tests/v66common/unpause_v66.gd").unpause(game)
	print("FORT start: ", await DropInWait.clear(self, game), "; rim env '%s', flag %s, control '%s'" % [OS.get_environment("REACH_DESERTRIM_V67"), FT.flag(), FT.control()])
	var surv = Surv.get_for(game)
	var node = game.get_meta("fortturret_v68_node") if game.has_meta("fortturret_v68_node") else null
	if want == "off":
		var n_named := 0
		for n in game.find_children("CTR01_*", "Node3D", true, false): n_named += 1
		_line("FORT-OFF", node == null and n_named == 0, "turret node %s, CTR01_ nodes %d, survival node %s" % [node != null, n_named, surv != null])
		quit(0 if fails == 0 else 1)
		return
	if surv == null or node == null:
		_line("FORT-PLACE", false, "survival node %s, turret node %s (flag %s)" % [surv != null, node != null, FT.flag()])
		quit(1)
		return
	_hooks()
	await _place(node)
	await _aitarget(node, true)   # CS1 ADD7b: the red arm runs first, every time (PC 04:11Z: "the red didn't run")
	await _aitarget(node)
	await _fire(node, surv)
	await _credit(node, surv)
	await _underfire(node)   # CS1 ADD9
	await _damage(node)
	print("FORT-SUMMARY: ", JSON.stringify(node.summary()))
	print("FORT: %s (%d lines failed)" % ["PASS" if fails == 0 else "FAIL", fails])
	quit(0 if fails == 0 else 1)

## ADD2: the 6 marked AI / kill-credit hook lines, each inside the function it belongs to, in the tree this probe runs on (source tree; a packed build
## can't read its .gd text: the row says so and passes on the counters in FORT-AITARGET instead).
func _hooks() -> void:
	var want := [
		["res://fps/merge02/director.gd", "_enemies_of_build", ".ai_targets(game, team)"],
		["res://fps/merge02/director.gd", "target_by_id", ".ai_target(game, tid)"],
		["res://fps/merge02/brain.gd", "_can_see", "e.ft_sees(d, eye)"],
		["res://fps/merge02/brain.gd", "_perceive", ".near_add(d, s, near)"],
		["res://fps/v67/survival/survend.gd", "", ".end_kills("],
		["res://fps/v67/survival/survend.gd", "", ".end_line("]]
	var notes: Array = []
	var ok := true
	var readable := true
	for w in want:
		if not FileAccess.file_exists(String(w[0])):
			readable = false
			notes.append("%s not readable" % String(w[0]).get_file())
			continue
		var lines := FileAccess.get_file_as_string(String(w[0])).split("\n")
		var found := ""
		var cur := ""
		for i in lines.size():
			var l := lines[i]
			if l.begins_with("func ") or l.begins_with("static func "):
				cur = l.get_slice("func ", 1).get_slice("(", 0)
			if l.contains(String(w[2])) and not l.strip_edges().begins_with("#"):
				found = "%s:%d in %s" % [String(w[0]).get_file(), i + 1, cur]
				if String(w[1]) != "" and cur != String(w[1]):
					found += " (WRONG FUNCTION, want %s)" % String(w[1])
					ok = false
		if found == "":
			found = "%s MISSING %s" % [String(w[0]).get_file(), String(w[2])]
			ok = false
		notes.append(found)
	# brain.gd _perceive: the near_add line must come before the sight loop ("var checked := 0") and after the near list is built
	if readable:
		var bl := FileAccess.get_file_as_string("res://fps/merge02/brain.gd")
		var a := bl.find(".near_add(d, s, near)")
		var b := bl.find("var checked := 0")
		if a < 0 or b < 0 or a > b:
			ok = false
			notes.append("near_add not before the sight loop (at %d, loop at %d)" % [a, b])
	_line("FORT-HOOKS", ok, "; ".join(notes))


func _own(node) -> Array:
	var r: Array = []
	for t in node.turrets:
		r.append((t.body as CollisionObject3D).get_rid())
		r.append((t.head_body as CollisionObject3D).get_rid())
	return r

func _place(node) -> void:
	var lay: Dictionary = DLoader.json("anvil_layout.json")
	var fb: Dictionary = Terrain.pois().get("firebase_anvil", {"x": 0.0, "z": 0.0})
	var org := Vector3(float(fb["x"]), 0.0, float(fb["z"]))
	var ids: Array = []
	var worst := 0.0
	var notes: Array = []
	for t in node.turrets:
		ids.append(String(t.vid))
		var v: Dictionary = {}
		for row in lay.get("vertices", []):
			if String(row.get("ring", "")) == "firebase_command" and String(row.get("id", "")) == String(t.vid): v = row
		var o: Vector2 = FTC.outward(v)
		var d := 2.75   # the measured stand-off (data offset_m); a change in data must change this line too
		if bool(load("res://fps/v68/cornersocket/loader.gd").on()) and String(load("res://fps/v68/cornersocket/loader.gd").control()) != "offset":
			d = 0.0   # V68 CORNERSOCKET (CS-1): with sockets on, the fortress turrets stand ON their corners (probe_cs.gd CS-FORT checks the cut and collar)
		var want_p := org + Vector3(float(v.get("x", 0.0)) + o.x * d, 0.0, float(v.get("z", 0.0)) + o.y * d)
		var p: Vector3 = (t.root as Node3D).global_position
		var off := Vector2(p.x - want_p.x, p.z - want_p.z).length()
		worst = maxf(worst, off)
		notes.append("%s (%.2f, %.2f, %.2f) off %.3f m yaw %.1f" % [t.vid, p.x, p.y, p.z, off, rad_to_deg((t.root as Node3D).rotation.y)])
	var crew := 0
	for n in node.find_children("*", "", true, false):
		var nm := String(n.name).to_lower()
		if nm.contains("seat") or nm.contains("crew") or nm.contains("chair"): crew += 1
	ids.sort()
	# overlap with the real world collision (layer 1), every pedestal hull of each turret
	var space := root.find_world_3d().direct_space_state   # ADD2: the turret node is not a Node3D (PC 17:57Z: PLACE/GROUND/LOS never printed)
	var own := _own(node)
	var hits: Array = []
	for t in node.turrets:
		var b: StaticBody3D = t.body
		for o in b.get_shape_owners():
			for s in b.shape_owner_get_shape_count(o):
				var q := PhysicsShapeQueryParameters3D.new()
				q.shape = b.shape_owner_get_shape(o, s)
				q.transform = b.global_transform * b.shape_owner_get_transform(o)
				q.collision_mask = 1
				q.margin = -0.03   # touching the floor/grade is not a clip
				q.exclude = own
				for h in space.intersect_shape(q, 16):
					var c = h.get("collider")
					var nm2 := String((c as Node).name) if c is Node else "?"
					if nm2.to_lower().contains("terrain") or nm2.to_lower().contains("ground") or c is not Node: continue
					hits.append("%s:%s" % [t.vid, (c as Node).get_path()])
	var ok: bool = ids == ["v0", "v16"] and node.turrets.size() == 2 and worst < 0.05 and crew == 0 and hits.is_empty()
	_line("FORT-PLACE", ok, "count %d %s; %s; crew/seat nodes %d; clips with world bodies %d %s; control '%s'" % [node.turrets.size(), str(ids), " | ".join(notes), crew, hits.size(), str(hits.slice(0, 6)), FT.control()])
	# ground: the pedestal foot corners sit on the real ground (Rim ON), within 0.15 m
	var gnotes: Array = []
	var gworst := 0.0
	var foot: Array = FT.hulls().get("intact_pedestal", [[]])[0]
	var mn := Vector2(INF, INF)
	var mx := Vector2(-INF, -INF)
	for pt in foot:
		mn = Vector2(minf(mn.x, float(pt[0])), minf(mn.y, float(pt[2])))
		mx = Vector2(maxf(mx.x, float(pt[0])), maxf(mx.y, float(pt[2])))
	for t in node.turrets:
		var tr: Transform3D = (t.root as Node3D).global_transform
		var gaps: Array = []
		for c in [Vector3(mn.x, 0, mn.y), Vector3(mx.x, 0, mn.y), Vector3(mn.x, 0, mx.y), Vector3(mx.x, 0, mx.y)]:
			var p: Vector3 = tr * c
			var rq := PhysicsRayQueryParameters3D.create(p + Vector3(0, 4, 0), p - Vector3(0, 6, 0), 1, own)
			var hit := space.intersect_ray(rq)
			var gap: float = (p.y - (hit.position as Vector3).y) if hit.has("position") else 99.0
			gworst = maxf(gworst, absf(gap))
			gaps.append("%.2f" % gap)
		gnotes.append("%s foot gaps %s" % [t.vid, ", ".join(gaps)])
	_line("FORT-GROUND", gworst <= 0.15, "want |gap| <= 0.15 m under the 4 foot corners: %s; worst %.2f m (rim env '%s')" % [" | ".join(gnotes), gworst, OS.get_environment("REACH_DESERTRIM_V67")])
	# line of fire: 36 rays per turret from the muzzle height, 60 m out, every 10 deg of azimuth (layout frame, +X = east); own ring stops none to the east half
	var lnotes: Array = []
	var own_block := 0
	var arc_min := 999
	for t in node.turrets:
		var m: Vector3 = (t.muzzle as Node3D).global_position
		var p0: Vector3 = (t.root as Node3D).global_position
		var from := Vector3(p0.x, m.y, p0.z)
		var clear := 0
		var run := 0
		var best := 0
		for k in range(-9, 10):   # -90..+90 deg round east
			var a := deg_to_rad(float(k) * 10.0)
			var to := from + Vector3(cos(a), 0, sin(a)) * 60.0
			var h := space.intersect_ray(PhysicsRayQueryParameters3D.create(from, to, 1, own))
			if h.is_empty():
				clear += 1
				run += 1
				best = maxi(best, run)
			else:
				run = 0
				if (h.position as Vector3).distance_to(from) < 20.0: own_block += 1
		arc_min = mini(arc_min, best * 10)
		lnotes.append("%s clear %d/19, widest clear arc %d deg" % [t.vid, clear, best * 10])
	_line("FORT-LOS", own_block == 0 and arc_min >= 45, "muzzle-height rays 60 m round east: %s; stopped within 20 m (own walls) %d" % [" | ".join(lnotes), own_block])

## Claude1 ruling 8 Dec 12:28Z: Amalgam ground units in range pick a turret as a target at least once. The turrets hold fire during this row
## (physics off) so the grunts live long enough to choose; 4 grunts 100 m east of v0, 30 s.
## CS1 ADD7b (PC 04:11Z: offered ~1030, sees_calls 0 at 80 m): the grunts were spawned with yaw atan2(-(at - p)) = FACING AWAY from the fortress
## (soldier.gd forward = -basis.z; its own turn rule is target_yaw = atan2(-want.x, -want.z)), and an idle grunt keeps that facing
## (brain post_facing, +-20 deg sweep). brain.gd _can_see's cone (far 70 deg = +-35 deg) then turns the turret down before the hook, exactly as it
## would turn down a soldier standing there. Now they face the fortress like grunts come to fight it. The red arm (red = true) keeps the old yaw
## and must not pick a turret: FORT-AITARGET-RED passes only when that arm fails (no turret-only rule: the same cone for any target).
func _aitarget(node, red := false) -> void:
	node.set_physics_process(false)
	var d = game.soldiers
	var p: Vector3 = (node.turrets[0].root as Node3D).global_position
	var grunts: Array = []
	# CS1 ADD4 (PC 22:37Z: the grunts stood 225-233 m from v0): the spot is measured from v0's own position, moved to an open soldier cell if the
	# nav has one nearby, and each grunt is held on its spot for the row (re-placed if it drifts > 3 m; deswalk takes an outside move as his new
	# position). Outward first (away from the fortress centre), then +-30/60 deg, the first direction whose 4 spots are all open.
	var nv = d.get("nav")
	var org := Vector3.ZERO
	var anv = root.find_child("AnvilLayout*", true, false)
	if anv is Node3D: org = (anv as Node3D).global_position
	var outd: Vector3 = Vector3(p.x - org.x, 0, p.z - org.z).normalized() if Vector3(p.x - org.x, 0, p.z - org.z).length() > 1.0 else Vector3(1, 0, 0)
	var spots: Array = []
	for da in [0.0, 30.0, -30.0, 60.0, -60.0]:
		var dir := outd.rotated(Vector3.UP, deg_to_rad(da))
		var side := dir.cross(Vector3.UP)
		spots = []
		var all_open := true
		for i in 4:
			var at := p + dir * 80.0 + side * ((float(i) - 1.5) * 4.0 + (16.0 if red else 0.0))   # CS1 ADD7: 80 m, inside the soldiers' own sight (soldiers.json ai.sight.max_m 90; brain.gd _can_see turns down anything past it before any ray)
			if nv != null and nv.has_method("is_free_pos") and not nv.is_free_pos(at):
				all_open = false
			spots.append(at)
		if all_open:
			break
	var asked: Array = []
	for i in 4:
		var at: Vector3 = spots[i]
		at.y = Surv.ground(at)
		var yaw := atan2(-(at - p).x, -(at - p).z) if red else atan2((at - p).x, (at - p).z)   # CS1 ADD7b: face the fortress (red: the ADD4-7 yaw, facing away)
		var s = d.spawn("cov_grunt", "plasma_rifle", at, yaw, "fortturret_ai_red" if red else "fortturret_ai_probe", i == 0)
		if s != null:
			grunts.append(s)
			asked.append(at)
	for f in 3:
		await process_frame
	var d_spawn: Array = []
	for s in grunts:
		d_spawn.append("%.1f" % Vector2((s.global_position as Vector3).x - p.x, (s.global_position as Vector3).z - p.z).length())
	var d_min := 1.0e9
	var d_max := 0.0
	var replaced := 0
	var picked := {}
	var t := 0.0
	var hp0: float = float(node.turrets[0].hp) + float(node.turrets[1].hp)
	for k in FTC.ai_diag.keys():   # ADD2 hook gauge from here on
		FTC.ai_diag[k] = -1.0 if k == "first_far_m" else 0
	FTC.ai_log.clear()   # CS1 ADD7b: the first 5 near calls of this arm
	var think0: Array = []
	for s in grunts:
		think0.append(float(s.brain.get("last_think")) if s.get("brain") != null and s.brain.get("last_think") != null else -1.0)
	var in_enemies := 0
	for e in d.enemies_of("cov"):
		if e is FTC.AiTarget: in_enemies += 1
	while t < 30.0 and picked.is_empty():
		await create_timer(0.25, true, false, true).timeout
		t += 0.25
		for gi in grunts.size():
			var s = grunts[gi]
			if not is_instance_valid(s) or not s.alive:
				continue
			var gp: Vector3 = s.global_position
			if Vector2(gp.x - (asked[gi] as Vector3).x, gp.z - (asked[gi] as Vector3).z).length() > 3.0:
				s.global_position = asked[gi]
				replaced += 1
			var dd := Vector2((s.global_position as Vector3).x - p.x, (s.global_position as Vector3).z - p.z).length()
			d_min = minf(d_min, dd)
			d_max = maxf(d_max, dd)
		for s in grunts:
			if is_instance_valid(s) and s.alive and s.get("brain") != null:
				var tid := int(s.brain.target_id)
				if tid <= -1100 and tid > -1200:
					picked[int(s.id)] = tid
	var thinking := 0
	var gnote: Array = []
	for i in grunts.size():
		var s = grunts[i]
		if not is_instance_valid(s):
			gnote.append("gone")
			continue
		var lt: float = float(s.brain.get("last_think")) if s.get("brain") != null and s.brain.get("last_think") != null else -1.0
		if lt > float(think0[i]): thinking += 1
		gnote.append("id %s team %s alive %s at %.0f m, target %s, beliefs %d" % [str(s.id), str(s.team), str(s.alive), (s.global_position as Vector3).distance_to(p),
			str(s.brain.target_id) if s.get("brain") != null else "?", (s.brain.beliefs as Dictionary).size() if s.get("brain") != null and s.brain.get("beliefs") != null else -1])
	var diag := "grunts thinking %d/%d; turrets in enemies_of(cov) %d; hook calls %s; grunts [%s]" % [thinking, grunts.size(), in_enemies, JSON.stringify(FTC.ai_diag), " | ".join(gnote)]
	await create_timer(3.0, true, false, true).timeout   # a few rounds at the turret
	var hit: float = hp0 - float(node.turrets[0].hp) - float(node.turrets[1].hp)
	node.set_physics_process(true)
	var dist_ok: bool = d_max > 0.0 and d_min >= 70.0 and d_max <= FTC.sight_m() - 2.0   # CS1 ADD7: 70 m to 2 m inside the soldiers' sight
	var face: Array = []   # CS1 ADD7b: each grunt's facing vs the direction to v0 at the end (the brain's cone is +-35 deg at this range)
	for s in grunts:
		if is_instance_valid(s) and s.has_method("forward"):
			var fl := Vector3(p.x - (s.global_position as Vector3).x, 0, p.z - (s.global_position as Vector3).z)
			face.append("%.0f" % rad_to_deg((s.forward() as Vector3).angle_to(fl.normalized())))
	diag = "grunt facing off v0 [%s] deg; %s" % [", ".join(face), diag]
	for l in FTC.ai_log:
		print("  ai5%s %s" % [" red" if red else "", str(l)])
	var ok: bool = grunts.size() > 0 and not picked.is_empty() and dist_ok
	var tag := "FORT-AITARGET-RED" if red else "FORT-AITARGET"
	var pre := ("red arm forced (grunts face AWAY from the fortress, the ADD4-7 yaw, 16 m to the side): must not pick a turret, the AITARGET test %s; " % ("FAILED as it must" if not ok else "PASSED (the red did not bite)")) if red else ""
	_line(tag, (not ok and grunts.size() > 0 and dist_ok) if red else ok, pre + "Amalgam grunts spawned %d, measured from v0 (horizontal): at spawn %s m, held %.1f-%.1f m (re-placed %d times; offered inside %.0f m = the soldiers\' sight), turrets holding fire; picked a turret %s after %.2f s; turret hp lost in the next 3 s %.0f; offered %d; control '%s'; %s" % [grunts.size(), ", ".join(d_spawn), d_min, d_max, replaced, FTC.sight_m(), str(picked), t, hit, int(node.fstats.get("ai_offered", 0)), FT.control(), diag])


func _fire(node, surv) -> void:
	var d = game.soldiers
	var targets: Array = []
	for t in node.turrets:
		var p: Vector3 = (t.root as Node3D).global_position
		for i in 3:
			var at := p + Vector3(220.0, 0.0, (float(i) - 1.0) * 5.0)
			at.y = Surv.ground(at)
			var s = d.spawn("cov_grunt", "plasma_rifle", at, -PI / 2.0, "fortturret_probe_%s" % t.vid, i == 0)
			if s != null: targets.append(s)
	var g0 := int(node.fstats.shots_ground)
	var k0 := int(node.stats.get("kills", 0))
	var hurt := 0
	var t := 0.0
	while t < 45.0:
		await create_timer(0.5, true, false, true).timeout
		t += 0.5
		hurt = 0
		for s in targets:
			if not is_instance_valid(s) or not s.alive or float(s.get("hp") if s.get("hp") != null else 100.0) < float(s.get("max_hp") if s.get("max_hp") != null else 100.0): hurt += 1
		if hurt == targets.size(): break
	var shots := int(node.fstats.shots_ground) - g0
	var per: Array = []
	for tt in node.turrets: per.append("%s %d" % [tt.vid, int(tt.shots)])
	_line("FORT-FIRE", targets.size() > 0 and shots > 0 and hurt >= 1, "Amalgam grunts spawned %d (220 m east); ground shots %d in %.1f s; hurt or dead %d; kills %d; per turret %s; control '%s'" % [targets.size(), shots, t, hurt, int(node.stats.get("kills", 0)) - k0, ", ".join(per), FT.control()])
	var a0 := int(node.fstats.shots_air)
	t = 0.0
	while t < air_s and int(node.fstats.shots_air) == a0:
		await create_timer(1.0, true, false, true).timeout
		t += 1.0
	_line("FORT-AIR", int(node.fstats.shots_air) > a0, "flak shots at Amalgam craft %d within %.0f s (survival clock %.1f; air targets seen %d)" % [int(node.fstats.shots_air) - a0, t, float(surv.clock), int(node.fstats.targets_air)])

## Claude1 8 Dec 12:36Z: each kill goes to the turret that made it. Scan held; one v16 heavy round at a grunt 200 m east of it, stepped through the
## real _tick_rounds -> _hit -> _explode. The kill must be v16's: its count, the director's kill record (killer -1101), the end-screen line.
func _credit(node, surv) -> void:
	node.set_physics_process(false)
	var t1: Dictionary = node.turrets[1]
	var at: Vector3 = (t1.root as Node3D).global_position + Vector3(200.0, 0.0, 0.0)
	at.y = Surv.ground(at)
	var g = game.soldiers.spawn("cov_grunt", "plasma_rifle", at, -PI / 2.0, "fortturret_credit_probe", true)
	for i in 3: await physics_frame
	var k0 := [int(node.turrets[0].kills), int(t1.kills)]
	var dk0: int = game.soldiers.kills.size()
	if g != null:
		var mz: Vector3 = (t1.muzzle as Node3D).global_position
		var c: Dictionary = FT.val("ground", {})
		var aim: Vector3 = (g as Node3D).global_position + Vector3(-2.0, 0.0, 0.0)
		node.rounds.append({"p": mz, "v": (aim - mz).normalized() * float(c.get("speed_mps", 420.0)), "left": 2.0, "kind": "heavy", "cfg": c, "ft": 1})
		for f in 180:
			node._tick_rounds(1.0 / 60.0)
			await physics_frame
			if not is_instance_valid(g) or not g.alive:
				break
	var by16 := 0
	var by0 := 0
	for k in range(dk0, game.soldiers.kills.size()):
		if int(game.soldiers.kills[k][1]) == -1101: by16 += 1
		if int(game.soldiers.kills[k][1]) == -1100: by0 += 1
	var out := PackedStringArray()
	FTC.end_line(surv, out)
	var line := out[0] if out.size() > 0 else ""
	node.set_physics_process(true)
	var dead: bool = g != null and (not is_instance_valid(g) or not g.alive)
	_line("FORT-CREDIT", dead and int(t1.kills) - k0[1] == 1 and int(node.turrets[0].kills) == k0[0] and by16 == 1 and by0 == 0, "one v16 heavy round at a grunt 200 m east: dead %s; kills v0 +%d, v16 +%d; director kill records killer -1101 %d, -1100 %d; end screen '%s'; control '%s'" % [str(dead), int(node.turrets[0].kills) - k0[0], int(t1.kills) - k0[1], by16, by0, line, FT.control()])


## CS1 ADD9 (underfire_v68; Claude1 6252773734) + ADD9b (Claude1 05:21Z: they must take cover or advance, not only turn). Soldiers' sight stays 90 m.
## Two Amalgam grunts 300 m out from v0 (invulnerable so they live through it, facing the fortress), turret scans held. v0 fires two rounds through the
## real _tick_rounds: "near" passes 2 m beside grunt A's chest and ends 60 m past him; "hit" goes into the sand 2 m short of grunt B (the burst hits him).
##  1. within 2 s of its shot each grunt must hold a belief of v0 (src "shot_at", within 1 m of the turret) AND act on it (brain.gd's own _decide):
##     state MOVE_COVER / COVER (cover), or a move whose goal is >= 2 m nearer v0 than he is (advance). Turning alone does not count.
##  2. 10 s at 300 m (held within 3 m of the spot): 0 shots (they hold fire out of sight / range).
##  3. both put at 80 m (inside the 90 m sight), facing v0, then free (not held) for up to 20 s: at least one shot of theirs, every one from <= 90 m of v0 (they fire once in range).
## Reds (each must FAIL the row): REACH_UNDERFIRE_V68=off (no turret belief); REACH_UNDERFIRE_CONTROL=nostate (the belief is set but stale, so brain.gd
## does not act on it: the belief check passes, the state check fails).
## ADD9c (Claude1, 9 Dec 16:55Z; PC F9b: the green and the nostate red printed the same verdict). Three verdict bugs fixed, nothing in the game touched:
##  a. belief: judged AT the tick src first reads "shot_at" (its distance to the turret then). v9b judged the END belief, whose src the V66 aggro refresh
##     legitimately rewrites to "aggro" (PC near arm: belief_s 0.72 then src aggro) -> false FAIL.
##  b. acted: must be NEW and AFTER the belief. The probe's squad spawns already in ADVANCE (PC hit arm: "advance" at 0.02 s, before the round landed at
##     ~0.7 s), so a pre-existing advance counted. Now: cover only if he was not already in cover; advance only with a goal >= 5 m from his pre-shot goal.
##  c. range step: put at 80 m, his old legs (to a goal ~300 m out) are cleared so he is not still running his pre-teleport route; a 1 Hz trace per grunt
##     (state, target, moving, squad, belief age) is printed so a 0-shot result says why.
func _underfire(node) -> void:
	node.set_physics_process(false)
	var d = game.soldiers
	var t0: Dictionary = node.turrets[0]
	var p: Vector3 = (t0.root as Node3D).global_position
	var tp: Vector3 = node.ai_targets_list[0].chest_pos()
	var org := Vector3.ZERO
	var anv = root.find_child("AnvilLayout*", true, false)
	if anv is Node3D: org = (anv as Node3D).global_position
	var outd: Vector3 = Vector3(p.x - org.x, 0, p.z - org.z).normalized() if Vector3(p.x - org.x, 0, p.z - org.z).length() > 1.0 else Vector3(1, 0, 0)
	var nv = d.get("nav")
	var spots: Array = []
	var near_spots: Array = []
	for da in [0.0, 30.0, -30.0, 60.0, -60.0]:
		var dir := outd.rotated(Vector3.UP, deg_to_rad(da))
		var side := dir.cross(Vector3.UP)
		spots = [p + dir * 300.0 - side * 20.0, p + dir * 300.0 + side * 20.0]
		near_spots = [p + dir * 80.0 - side * 4.0, p + dir * 80.0 + side * 4.0]
		var all_open := true
		if nv != null and nv.has_method("is_free_pos"):
			for q in spots + near_spots:
				if not nv.is_free_pos(q): all_open = false
		if all_open:
			break
	for q in [spots, near_spots]:
		for i in 2:
			var a: Vector3 = q[i]
			a.y = Surv.ground(a)
			q[i] = a
	var grunts: Array = []
	for i in 2:
		var at: Vector3 = spots[i]
		var g = d.spawn("cov_grunt", "plasma_rifle", at, atan2((at - p).x, (at - p).z), "underfire_probe", i == 0)
		if g != null:
			g.invulnerable = true
			grunts.append(g)
	for f in 5: await physics_frame
	if grunts.size() < 2:
		_line("FORT-UNDERFIRE", false, "grunts spawned %d of 2" % grunts.size())
		node.set_physics_process(true)
		return
	var ids := {}
	for g in grunts: ids[int(g.id)] = true
	var c: Dictionary = FT.val("ground", {})
	var sp := float(c.get("speed_mps", 420.0))
	var mz: Vector3 = (t0.muzzle as Node3D).global_position
	var res := []
	for i in 2:
		var g = grunts[i]
		var st0 := String(g.brain.state)
		var pre_goal = null   # ADD9c b: what he was already doing before the shot
		if bool(g.brain.get("moving")) and g.brain.get("legs") is Array and not (g.brain.legs as Array).is_empty():
			pre_goal = (g.brain.legs as Array).back()
		var chest: Vector3 = (g as Node3D).global_position + Vector3(0, 1.0, 0)
		var r := {"kind": "heavy", "cfg": c, "ft": 0, "p": mz}
		var dir: Vector3
		if i == 0:   # near: 2 m beside his chest, ends 60 m past him
			var aim: Vector3 = chest + (chest - mz).cross(Vector3.UP).normalized() * 2.0
			dir = (aim - mz).normalized()
			r.left = (mz.distance_to(aim) + 60.0) / sp
		else:        # hit: the sand 2 m short of him
			var gp: Vector3 = (g as Node3D).global_position
			dir = (gp - Vector3(gp.x - p.x, 0, gp.z - p.z).normalized() * 2.0 - mz).normalized()
			r.left = 2.0
		r.v = dir * sp
		r.o = mz
		var shot_clock: float = float(d.clock)
		node.rounds.append(r)
		var t_bel := -1.0
		var perr_bel := -1.0   # ADD9c a: the belief's distance to the turret at the tick it first reads shot_at
		var t_act := -1.0
		var act := ""
		var seen_states: Array = [st0]
		for f in 150:   # 2.5 s (the round flies ~0.7 s of it)
			node._tick_rounds(1.0 / 60.0)
			await physics_frame
			var gp2: Vector3 = g.global_position
			var b: Dictionary = (g.brain.beliefs as Dictionary).get(-1100, {})
			if t_bel < 0.0 and String(b.get("src", "")) == "shot_at":
				t_bel = float(d.clock) - shot_clock
				perr_bel = (b.pos as Vector3).distance_to(tp) if b.has("pos") else -1.0
			var stn := String(g.brain.state)
			if seen_states.back() != stn: seen_states.append(stn)
			if t_act < 0.0 and t_bel >= 0.0:   # ADD9c b: only after the belief
				var here: float = Vector2(gp2.x - p.x, gp2.z - p.z).length()
				var goal = null
				if bool(g.brain.get("moving")) and g.brain.get("legs") is Array and not (g.brain.legs as Array).is_empty():
					goal = (g.brain.legs as Array).back()
				if (stn == "MOVE_COVER" or stn == "COVER") and not (st0 == "MOVE_COVER" or st0 == "COVER"):
					t_act = float(d.clock) - shot_clock
					act = "cover (%s)" % stn
				elif goal is Vector3 and Vector2((goal as Vector3).x - p.x, (goal as Vector3).z - p.z).length() <= here - 2.0 and (not (pre_goal is Vector3) or (goal as Vector3).distance_to(pre_goal as Vector3) >= 5.0):
					t_act = float(d.clock) - shot_clock
					act = "advance (%s, goal %.0f m from v0, he is at %.0f m)" % [stn, Vector2((goal as Vector3).x - p.x, (goal as Vector3).z - p.z).length(), here]
		var bel: Dictionary = (g.brain.beliefs as Dictionary).get(-1100, {})
		var perr: float = (bel.pos as Vector3).distance_to(tp) if bel.has("pos") else -1.0
		res.append({"arm": "near" if i == 0 else "hit", "dist_m": snappedf((g.global_position as Vector3).distance_to(p), 0.1), "belief_s": snappedf(t_bel, 0.01), "src": String(bel.get("src", "")),
			"belief_off_turret_m": snappedf(perr_bel, 0.1), "end_belief_off_turret_m": snappedf(perr, 0.1), "pre_state": st0, "pre_goal_m": snappedf(Vector2((pre_goal as Vector3).x - p.x, (pre_goal as Vector3).z - p.z).length(), 1.0) if pre_goal is Vector3 else -1.0, "belief_age_s": snappedf(float(d.clock) - float(bel.get("t_seen", -99.0)), 0.1), "acted": act, "acted_s": snappedf(t_act, 0.01),
			"states": " > ".join(seen_states), "target": int(g.brain.target_id), "moving": bool(g.brain.get("moving")), "order_pending": bool(g.brain.get("order_pending")),
			"squad_state": String(g.brain.squad.state) if g.brain.get("squad") != null else "none"})
	# 2. held 10 s at 300 m: no shots
	var seen_ev := {}
	for ev in d.shot_events: seen_ev[str(ev)] = true
	var held_shots := 0
	var tt := 0.0
	while tt < 10.0:
		await physics_frame
		tt += 1.0 / 60.0
		for i in 2:
			var g = grunts[i]
			if Vector2((g.global_position as Vector3).x - (spots[i] as Vector3).x, (g.global_position as Vector3).z - (spots[i] as Vector3).z).length() > 3.0:
				g.global_position = spots[i]
		for ev in d.shot_events:
			if not seen_ev.has(str(ev)):
				seen_ev[str(ev)] = true
				if ids.has(int(ev[3])): held_shots += 1
	# 3. at 80 m, facing v0: they fire once in range
	for i in 2:
		var g = grunts[i]
		g.global_position = near_spots[i]
		g.rotation.y = atan2(((near_spots[i] as Vector3) - p).x, ((near_spots[i] as Vector3) - p).z)
		if g.brain.get("legs") is Array: (g.brain.legs as Array).clear()   # ADD9c c: drop the pre-teleport route
		if g.brain.get("moving") != null: g.brain.moving = false
	var rtrace := [[], []]   # ADD9c c: 1 Hz per grunt
	var in_shots := 0
	var far_shots := 0
	var shot_d: Array = []
	var t_first := -1.0
	tt = 0.0
	while tt < 20.0 and in_shots < 3:   # not held here: a run to cover must be able to end (MOVE_COVER may not fire)
		await physics_frame
		tt += 1.0 / 60.0
		if fmod(tt, 1.0) < 1.0 / 60.0:
			for i in 2:
				var g = grunts[i]
				var bb: Dictionary = (g.brain.beliefs as Dictionary).get(-1100, {})
				rtrace[i].append("%s/t%d/%s/%s/%.0fm/age%.1f" % [String(g.brain.state), int(g.brain.target_id), "mv" if bool(g.brain.get("moving")) else "st",
					String(g.brain.squad.state) if g.brain.get("squad") != null else "none", Vector2((g.global_position as Vector3).x - p.x, (g.global_position as Vector3).z - p.z).length(),
					float(d.clock) - float(bb.get("t_seen", -99.0))])
		for ev in d.shot_events:
			if not seen_ev.has(str(ev)):
				seen_ev[str(ev)] = true
				if ids.has(int(ev[3])):
					var dv: float = (ev[1] as Vector3).distance_to(tp)
					shot_d.append("%.0f" % dv)
					if dv <= 90.0:
						in_shots += 1
						if t_first < 0.0: t_first = tt
					else:
						far_shots += 1
	var tg: Array = []
	for g in grunts: tg.append(int(g.brain.target_id))
	for g in grunts:
		if is_instance_valid(g): g.invulnerable = false
	node.set_physics_process(true)
	var ok_bel := true
	var ok_act := true
	for r in res:
		if not (float(r.belief_s) >= 0.0 and float(r.belief_s) <= 2.0 and float(r.belief_off_turret_m) >= 0.0 and float(r.belief_off_turret_m) <= 1.0):   # ADD9c a: src checked at first read
			ok_bel = false
		if not (float(r.acted_s) >= 0.0 and float(r.acted_s) <= 2.0):
			ok_act = false
	var ok_hold: bool = held_shots == 0
	var ok_fire: bool = in_shots >= 1 and far_shots == 0
	var ok: bool = ok_bel and ok_act and ok_hold and ok_fire
	_line("FORT-UNDERFIRE", ok, "switch %s, control '%s'; sight %.0f m (not widened); belief at v0 within 2 s %s; took cover or advanced within 2 s %s; held fire at 300 m %s (%d shots); fired once in range %s (80 m: %d shots <= 90 m, first after %.1f s, %d farther; distances [%s]; targets %s); per arm %s; range trace A %s B %s; underfire stats %s" % [
		"on" if UF.on() else "off", UF.control(), FTC.sight_m(), str(ok_bel), str(ok_act), str(ok_hold), held_shots, str(ok_fire), in_shots, t_first, far_shots, ", ".join(shot_d), str(tg), JSON.stringify(res), " ".join(rtrace[0]), " ".join(rtrace[1]), JSON.stringify(UF.stats)])


func _damage(node) -> void:
	var VD = load("res://fps/v58/vehdmg_v58.gd")
	var t1: Dictionary = node.turrets[1]
	var hp0 := float(t1.hp)
	var took: float = VD.damage(game, t1.body, 300.0, "heavy", {"team": "cov", "id": -1, "label": "probe"})
	var friendly: float = VD.damage(game, t1.body, 300.0, "heavy", {"team": "unsc", "id": -1, "label": "probe"})
	var hp1 := float(t1.hp)
	var other := String(node.turrets[0].state)
	_line("FORT-DAMAGE", took > 0.0 and absf(hp0 - hp1 - took) < 0.01 and friendly == 0.0 and other == "intact", "VEHDMG.damage 300 heavy on %s -> %.1f taken (hp %.0f -> %.0f); friendly %.1f; other turret %s; control '%s'" % [t1.vid, took, hp0, hp1, friendly, other, FT.control()])
	# down to 25%: it must keep firing (Claude1 ruling 8 Dec 12:28Z: no partial-disable state); a fresh grunt 200 m east of it gives it a target
	VD.damage(game, t1.body, float(t1.hp) - float(t1.max) * 0.25, "heavy", {"team": "cov", "id": -1, "label": "probe"})
	var at: Vector3 = (t1.root as Node3D).global_position + Vector3(200.0, 0.0, 0.0)
	at.y = Surv.ground(at)
	game.soldiers.spawn("cov_grunt", "plasma_rifle", at, -PI / 2.0, "fortturret_low_probe", true)
	var s0 := int(t1.shots)
	await create_timer(10.0, true, false, true).timeout
	_line("FORT-DAMAGE-LOW", String(t1.state) == "intact" and int(t1.shots) > s0, "%s at %.0f / %.0f hp: state %s (want intact), shots in 10 s %d (want > 0); control '%s'" % [t1.vid, float(t1.hp), float(t1.max), t1.state, int(t1.shots) - s0, FT.control()])
