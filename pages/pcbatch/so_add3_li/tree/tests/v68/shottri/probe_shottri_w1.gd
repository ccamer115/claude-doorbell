extends SceneTree
## SHELLOPEN ADD3 craftw1 walk-in craft probe (Claude2, 9 Dec 2026; Claude1 08:35Z + 08:44Z + 10:13Z 9 Dec: Bombard, then Lich). Fiction: a video game.
## The Drawbridge probe (probe_shottri_d77.gd) for a craftw1 craft (arg craft=longsword): a bare stand-in (d77_fakecraft.gd with the craft's actor id:
## its collision file's hitbox parts as the game builds them + its drawn model) gets its shot-only body the way the game's craftw1 aboard.gd set-up does
## it (shellopen.gd ensure() -> shottri.gd ensure(); switch shottri_<craft>_v68). TRUTH = the FULL drawn model at the probe's pose (every visible mesh
## as a concave body on a probe-only layer). Per line (w1_<craft>_lines_68.json, craft frame):
##   A line that starts inside one of the shot body's convex hulls (a solid drawn bit) is counted apart, not gated.
##   clear = the truth ray misses and a 10 cm ball swept along the line touches nothing drawn; solid = the truth ray hits and 4 rays 5 cm to the sides
##   hit within 0.15 m of it (not an edge); others are edges (not gated).
##   NEW = a shot query as the game makes it (mask 128 | 4, exclude = shottri.exclusions([])): the shell is skipped, the shot body met.
##   TODAY = the craft's convex shell (mask 4).
## Gates per pose: AIR STOP 0, THROUGH 0, DEEP (> 0.30 m past the drawn surface) 0, EARLY (> 0.30 m before it) 0, NEW HOLES 0.
## Poses (the craft's package clips, each posed by the probe's own AnimationPlayer at a blend): Longsword REST (ramp and bomb bay shut), PARKED (ramp
## down: the game lowers it when parked), BAYOPEN (bomb bay doors open), OPEN (both), M25 / M50 / M75 (both at that blend). Sets per pose: OUT, MOUTH
## (behind and below the ramp into the aft room, stair and hall), BOMBBAY (from below into the bay), POSE (the drawn surfaces of every moving group);
## BAY (between points aboard) and EYE (from aboard outward) at REST, PARKED, OPEN.
## Lich (craft=lich, ADD3 Lich): REST (hover, bridge in, lift up), FLIGHT (engines to flight), PARKED (bridge out, lift down: vehsweep clips.gd when
## parked), BRIDGEOUT (bridge out, lift up), M25 / M50 / M75 (every clip at that blend). Sets: OUT, MOUTH (from over the extended bridge through the
## left-wall doorway into the troop bay), LIFT (up the grav-lift shaft through the bridge), POSE; BAY and EYE at REST, FLIGHT, PARKED.
## Also: BUILT, FRAMES, ZONES (REST, same zone as today where both hit within 0.30 m on a zoned part; >= 98%), OWNGUN (exclude = the craft: 8/8),
## MOVING (moved and turned with no tick, as the Drawbridge row), TICK (a 3 s open/shut cycle: shape transforms set per tick; none while still).
## Lab reds (REACH_SHOTTRI_CONTROL): noback, noexclude, nofollow, zoneshift; and REACH_SHOTTRI_<CRAFT>_V68=off.
## Probe reds (REACH_SHOTPROBE_RED, ADD3 Lich): nocrack (the CRACK rule off), dropgroup:<node> (a real hole: that group's shapes off).
## mode=desert (PC, windowed): the REAL game (TESTS row v66_desert_play_medium's env first) and the REAL craft (the game's craftw1 set-up built its
## shot body, or BUILT fails); its aboard node's tick and its model's AnimationPlayers are held while the probe poses the model; hits on any other body
## are stepped past; MOVING n/a. VOID (exit 4) when the game has no such craft.
const ST := preload("res://fps/v68/shottri/shottri.gd")
const CFG := {"longsword": {"col": "res://assets/v66/craftw1/longsword-collision.json", "scn": "res://assets/v66/craftw1/longsword_fps.tscn",
	"lines": "res://tests/v68/shottri/w1_longsword_lines_68.json", "root": "Longsword", "clips": ["RAMP_OPEN", "BAY_OPEN"],
	"poses": [["REST", [0.0, 0.0]], ["PARKED", [1.0, 0.0]], ["BAYOPEN", [0.0, 1.0]], ["OPEN", [1.0, 1.0]], ["M25", [0.25, 0.25]], ["M50", [0.5, 0.5]], ["M75", [0.75, 0.75]]],
	"inside": ["REST", "PARKED", "OPEN"], "sets": {"MOUTH": "mouth", "BOMBBAY": "bombbay"}},
	"lich": {"col": "res://assets/v66/craftw1/lich-collision.json", "scn": "res://assets/v66/craftw1/lich_fps.tscn",   # ADD3 Lich
	"lines": "res://tests/v68/shottri/w1_lich_lines_68.json", "root": "Lich", "clips": ["MODE_TO_FLIGHT", "BOARD_EXTEND", "LIFT_DOWN"],
	"poses": [["REST", [0.0, 0.0, 0.0]], ["FLIGHT", [1.0, 0.0, 0.0]], ["PARKED", [0.0, 1.0, 1.0]], ["BRIDGEOUT", [0.0, 1.0, 0.0]], ["M25", [0.25, 0.25, 0.25]],
		["M50", [0.5, 0.5, 0.5]], ["M75", [0.75, 0.75, 0.75]]],
	"inside": ["REST", "FLIGHT", "PARKED"], "sets": {"MOUTH": "mouth", "LIFT": "lift"}}}
var COL := ""
var SCN := ""
var LINES := ""
var cid := "longsword"
var cfg: Dictionary = {}
const TRUTH := 1 << 30   # layer 31: no game body uses it
var craft: CharacterBody3D = null
var aps := {}
var truth: Array = []
var fails: Array = []
var space: PhysicsDirectSpaceState3D = null
var L: Dictionary = {}
var ball := SphereShape3D.new()
var ctl := ""
var a := {}
var mode := "bare"
var game = null
var dump: Dictionary = {}
var stripped := 0   # ghost-quad triangles left out of the truth
var colz: Array = []   # (REACH_W1SHOT_DUMP=<path>: the failing lines per row, craft frame, for offline study)


func _initialize() -> void:
	for x in OS.get_cmdline_user_args():
		var kv := x.split("=", true, 1)
		if kv.size() == 2:
			a[kv[0]] = kv[1]
	mode = String(a.get("mode", "bare"))
	cid = String(a.get("craft", "longsword"))
	cfg = CFG.get(cid, {})
	if cfg.is_empty():
		print("W1SHOT: FAIL no config for craft '%s'" % cid)
		quit(2)
		return
	COL = String(cfg.col)
	SCN = String(cfg.scn)
	LINES = String(cfg.lines)
	if mode == "desert":
		var menu = JSON.parse_string(FileAccess.get_file_as_string("res://data/ui/tests_menu_v59.json"))
		var env := {}
		if menu is Dictionary:
			for sec in menu.get("sections", []):
				for r in (sec as Dictionary).get("rows", []):
					if String((r as Dictionary).get("id", "")) == "v66_desert_play_medium":
						env = (r as Dictionary).get("env", {})
		for k in env:
			if OS.get_environment(k) == "":
				OS.set_environment(k, str(env[k]))
		root.size = Vector2i(1280, 720)
		game = (load("res://fps/scenes/main.tscn") as PackedScene).instantiate()
		root.add_child(game)
	create_timer(1500.0).timeout.connect(func(): print("W1SHOT: FAIL watchdog"); quit(3))
	_run.call_deferred()


func say(s: String) -> void:
	print("W1SHOT " + s)


func gate(row: String, ok: bool, msg: String) -> void:
	say("%s: %s %s" % [row, "ok" if ok else "FAIL", msg])
	if not ok:
		fails.append(row)


func _run() -> void:
	ctl = OS.get_environment("REACH_SHOTTRI_CONTROL").to_lower()
	L = JSON.parse_string(FileAccess.get_file_as_string(LINES))
	ball.radius = 0.10
	if mode == "desert":
		var LS = load("res://client/v60/loadscreen/loadscreen.gd") if ResourceLoader.exists("res://client/v60/loadscreen/loadscreen.gd") else null
		await process_frame
		var wt := 0.0
		while LS != null and LS.active() and wt < 180.0:
			await create_timer(0.5, true, false, true).timeout
			wt += 0.5
		load("res://tests/v66common/unpause_v66.gd").unpause(game)
		for k in 120:
			await physics_frame
		for n in root.find_children("*", "CollisionObject3D", true, false):
			if n.get("actor_id") != null and String(n.get("actor_id")) == cid and n.get("model") != null and (n.model as Node).find_child(String(cfg.root), true, false) != null:
				if craft == null or ((n as Object).has_meta(ST.META) and not (craft as Object).has_meta(ST.META)):
					craft = n
		if craft == null:
			print("W1SHOT: VOID (mode desert: no %s in this game)" % cid)
			quit(4)
			return
		for c in (craft as Node).get_children():   # the craft's aboard node (ramp clip by flight state) held: the probe poses the model
			if c.get_script() != null and String((c.get_script() as Script).resource_path).ends_with("craftw1/aboard.gd"):
				(c as Node).set_physics_process(false)
		for ap in (craft.model as Node).find_children("*", "AnimationPlayer", true, false):
			(ap as AnimationMixer).active = false
		if game.get("player") is Node:
			(game.player as Node).set_physics_process(false)
		say("DESERT: the real %s at %s, flight_state %s, shot body built by the game's set-up: %s" % [cid, str(craft.global_position.snapped(Vector3.ONE * 0.1)), String(craft.get("flight_state")), str((craft as Object).has_meta(ST.META))])
	else:
		var w := Node3D.new()
		root.add_child(w)
		craft = load("res://tests/v68/shottri/d77_fakecraft.gd").new()
		craft.actor_id = cid
		w.add_child(craft)
		craft.setup(COL, SCN)
	_mk_aps()
	await physics_frame
	pose(_rest())
	await physics_frame
	if mode != "desert":
		load("res://fps/v68/shellopen/shellopen.gd").ensure(craft)   # as craftw1 aboard.gd setup() (desert: the game's set-up did it)
	await physics_frame
	await physics_frame
	space = craft.get_world_3d().direct_space_state
	_mk_truth()
	var st = craft.get_meta(ST.META) if craft.has_meta(ST.META) else null
	var built := st is Dictionary
	say("SETUP: craft %s, clips %s, truth %d meshes %d triangles (ghost-quad triangles left out %d), control '%s', switch %s, refused '%s'" % [cid, str(cfg.clips), truth.size(), _truth_tris(), stripped, ctl, str(ST.on_craft(cid)), String(ST.stats.refused)])
	var dd = JSON.parse_string(FileAccess.get_file_as_string(String(ST.W1[cid].mesh)))
	var want := [(dd.shapes as Array).size(), int(dd.hulls), int(dd.tris), (dd.groups as Array).size()]
	gate("BUILT", built and int(ST.stats.shapes) == want[0] and int(ST.stats.hulls) == want[1] and int(ST.stats.tris_up) == want[2] and int(ST.stats.groups) == want[3],
		"shapes %d hulls %d triangles %d groups %d (the data file: %d / %d / %d / %d)" % [int(ST.stats.shapes), int(ST.stats.hulls), int(ST.stats.tris_up), int(ST.stats.groups), want[0], want[1], want[2], want[3]])
	if built:
		_check_rest_frames()
		var rd := _red_dropgroup()
		if rd != "":
			say("RED: " + rd)
	for p in cfg.poses:
		pose(p[1])
		await physics_frame
		await physics_frame
		_sync_truth()
		await physics_frame
		_pose_rows(String(p[0]))
	pose(_rest())
	await physics_frame
	await physics_frame
	_sync_truth()
	await physics_frame
	_zones()
	_owngun()
	if mode != "desert":
		await _moving()
	else:
		say("MOVING: n/a (desert: the real craft is not moved; the bare row moves the stand-in)")
	await _tick()
	var dp := OS.get_environment("REACH_W1SHOT_DUMP")
	if dp != "":
		var fh := FileAccess.open(dp, FileAccess.WRITE)
		fh.store_string(JSON.stringify(dump))
		fh.close()
	say("PASS" if fails.is_empty() else "FAIL (%d rows: %s)" % [fails.size(), ", ".join(fails)])
	print("W1SHOT: " + ("PASS" if fails.is_empty() else "FAIL"))
	quit()


func _mk_aps() -> void:
	for clip in cfg.clips:
		var src: AnimationPlayer = null
		for x in craft.model.find_children("*", "AnimationPlayer", true, false):
			if (x as AnimationPlayer).has_animation(String(clip)) and not String(x.name).begins_with("P_"):
				src = x
		var ap := AnimationPlayer.new()
		ap.name = "P_" + String(clip)
		src.get_parent().add_child(ap)
		ap.root_node = ap.get_path_to(src.get_node(src.root_node))
		var lib := AnimationLibrary.new()   # this clip only, and only its moving tracks: the importer gives each clip a 1-key track holding the OTHER
		var an := src.get_animation(String(clip)).duplicate() as Animation   # clip's nodes at rest (the game plays one clip; the probe poses both at once)
		for t in range(an.get_track_count() - 1, -1, -1):
			if an.track_get_key_count(t) <= 1:
				an.remove_track(t)
		lib.add_animation(StringName(clip), an)
		ap.add_animation_library("", lib)
		ap.deterministic = false
		aps[clip] = [ap, ap.get_animation(String(clip)).length]


func _rest() -> Array:
	var r: Array = []
	for c in cfg.clips:
		r.append(0.0)
	return r


## each clip at its blend (0 = the clip's start: shut; 1 = its end: open), as the game's AnimationPlayer leaves it
func pose(bl: Array) -> void:
	for i in (cfg.clips as Array).size():
		var clip := String(cfg.clips[i])
		var ap: AnimationPlayer = aps[clip][0]
		if ap.current_animation != clip:
			ap.play(clip)
		ap.pause()
		ap.seek(float(bl[i]) * float(aps[clip][1]), true)


func _mk_truth() -> void:
	for m in craft.model.find_children("*", "MeshInstance3D", true, false):
		var mi := m as MeshInstance3D
		if mi.mesh == null or not mi.is_visible_in_tree():
			continue
		var f := _strip_faces(mi, mi.mesh.get_faces())
		if f.is_empty():
			continue
		var sh := PhysicsServer3D.concave_polygon_shape_create()
		PhysicsServer3D.shape_set_data(sh, {"faces": f, "backface_collision": true})
		var b := PhysicsServer3D.body_create()
		PhysicsServer3D.body_set_mode(b, PhysicsServer3D.BODY_MODE_STATIC)
		PhysicsServer3D.body_set_collision_layer(b, TRUTH)
		PhysicsServer3D.body_set_collision_mask(b, 0)
		PhysicsServer3D.body_add_shape(b, sh)
		PhysicsServer3D.body_set_space(b, craft.get_world_3d().space)
		truth.append([mi, b, f.size() / 3])
	_sync_truth()


## the game does not draw the craft's ghost quads (vulghost vulmodel.gd with lsstrip_v66 / vulfix_v66: data/v66/vulghost/vulghost.json values.<craft>_strip,
## mesh-local box, a triangle whose centre is inside is dropped): neither does the truth (the shot data leaves them out too). Desert: already gone.
func _strip_faces(mi: MeshInstance3D, f: PackedVector3Array) -> PackedVector3Array:
	var vg = JSON.parse_string(FileAccess.get_file_as_string("res://data/v66/vulghost/vulghost.json")) if FileAccess.file_exists("res://data/v66/vulghost/vulghost.json") else null
	if not (vg is Dictionary):
		return f
	var out := f
	for row in ((vg.get("values", {}) as Dictionary).get(cid + "_strip", []) as Array):
		if String(row.mesh) != String(mi.name):
			continue
		var bx := AABB(Vector3(float(row.box[0]), float(row.box[1]), float(row.box[2])), Vector3(float(row.box[3]) - float(row.box[0]), float(row.box[4]) - float(row.box[1]), float(row.box[5]) - float(row.box[2])))
		var keep := PackedVector3Array()
		for t in range(0, out.size(), 3):
			if bx.has_point((out[t] + out[t + 1] + out[t + 2]) / 3.0):
				stripped += 1
				continue
			keep.append(out[t])
			keep.append(out[t + 1])
			keep.append(out[t + 2])
		out = keep
	return out


func _truth_tris() -> int:
	var n := 0
	for t in truth:
		n += int(t[2])
	return n


func _sync_truth() -> void:
	for t in truth:
		PhysicsServer3D.body_set_state(t[1], PhysicsServer3D.BODY_STATE_TRANSFORM, (t[0] as MeshInstance3D).global_transform)


## the data's group rest transforms (Python, glTF -> game frame) against Godot's nodes at the REST pose
func _check_rest_frames() -> void:
	var d = JSON.parse_string(FileAccess.get_file_as_string(String(ST.W1[cid].mesh)))
	var worst := 0.0
	var worst_n := ""
	var root3 := craft.model.find_child(String(cfg.root), true, false) as Node3D
	for g in d.groups:
		var nd: Node3D = root3 if String(g.node) == String(cfg.root) else root3.find_child(String(g.node), true, false) as Node3D
		var r: Array = g.rest
		var want := Transform3D(Basis(Vector3(r[0], r[1], r[2]), Vector3(r[3], r[4], r[5]), Vector3(r[6], r[7], r[8])), Vector3(r[9], r[10], r[11]))
		var got := craft.global_transform.affine_inverse() * nd.global_transform
		var e := (got.origin - want.origin).length()
		for c in 3:
			e = maxf(e, (got.basis[c] - want.basis[c]).length())
		if e > worst:
			worst = e
			worst_n = String(g.node)
	gate("FRAMES", worst < 0.002, "data group frames vs Godot at REST: worst %.5f (%s), gate < 0.002" % [worst, worst_n])


func ray(a: Vector3, b: Vector3, mask: int, ex: Array = []) -> Dictionary:
	var q := PhysicsRayQueryParameters3D.create(a, b, mask, ex)
	return space.intersect_ray(q)


func new_q(a: Vector3, b: Vector3) -> Dictionary:
	return craft_ray(a, b, 128 | 4, ST.exclusions([]))


## a ray that counts only the craft: any other body in the way (desert: other vehicles, props) is stepped past
func craft_ray(a: Vector3, b: Vector3, mask: int, ex0: Array = []) -> Dictionary:
	var ex: Array = ex0.duplicate()
	for k in 8:
		var h := ray(a, b, mask, ex)
		if h.is_empty() or h.collider == craft:
			return h
		ex.append(h.rid)
	return {}


## today's zone of a hit on the craft's convex shell: the part's place in the collision file
func today_zone(shape_idx: int) -> String:
	var o = craft.shape_owner_get_owner(craft.shape_find_owner(shape_idx))
	var i := (craft.parts as Array).find(o)
	if colz.is_empty():
		colz = JSON.parse_string(FileAccess.get_file_as_string(COL)).zones
	if i < 0 or i >= colz.size():
		return "?"   # a gear box (no zone)
	return String(colz[i])


## -> [class ("clear" | "solid" | "edge"), truth distance]
func classify(a: Vector3, b: Vector3) -> Array:
	var h := ray(a, b, TRUTH)
	var u := (b - a).normalized()
	if h.is_empty():
		var q := PhysicsShapeQueryParameters3D.new()
		q.shape = ball
		q.collision_mask = TRUTH
		q.transform = Transform3D(Basis.IDENTITY, a)
		q.motion = b - a
		if not space.intersect_shape(q, 1).is_empty():
			return ["edge", INF]
		var m := space.cast_motion(q)
		return ["clear" if (m.is_empty() or float(m[0]) >= 1.0) else "edge", INF]
	var dt := a.distance_to(h.position)
	var e1 := u.cross(Vector3.UP if absf(u.y) < 0.9 else Vector3.RIGHT).normalized()
	var e2 := u.cross(e1).normalized()
	for o in [e1, -e1, e2, -e2]:
		var h2 := ray(a + o * 0.05, b + o * 0.05, TRUTH)
		if h2.is_empty() or absf((a + o * 0.05).distance_to(h2.position) - dt) > 0.15:
			return ["edge", dt]
	return ["solid", dt]


## a line set at the current pose: counts + gate. lines in craft frame.
## a point inside one of the shot body's convex hulls (the closed solid bits of the drawn model)
func _in_solid(p: Vector3) -> bool:
	var q := PhysicsPointQueryParameters3D.new()
	q.position = p
	q.collision_mask = 128
	for r in space.intersect_point(q, 4):
		if r.collider == craft:
			return true
	return false


func _dump(row: String, kind: String, ln, dt: float, dn: float) -> void:
	if not dump.has(row):
		dump[row] = []
	(dump[row] as Array).append({"kind": kind, "a": ln[0], "b": ln[1], "dt": dt, "dn": dn})


## CRACK (ADD3 Lich): a solid line the shot body misses, or meets > 0.30 m past the drawn surface, while all four copies of it shifted 1 mm sideways
## meet the body within 0.30 m of the drawn surface: the line ran through a shared edge or vertex of the body's triangles, where Godot's float32
## ray-triangle test can let a ray slip. Counted apart and gated 0 (Claude1 11:18Z: a round through a seam is a hole; the shot meshes are welded).
## A real gap is wider than 1 mm, so its shifted copies miss too (red: REACH_SHOTPROBE_RED=dropgroup:<node> must still FAIL). nocrack = rule off.
func _crack(a: Vector3, b: Vector3, dt: float) -> bool:
	if OS.get_environment("REACH_SHOTPROBE_RED").to_lower() == "nocrack":
		return false
	var u := (b - a).normalized()
	var e1 := u.cross(Vector3.UP if absf(u.y) < 0.9 else Vector3.RIGHT).normalized()
	var e2 := u.cross(e1).normalized()
	for o in [e1, -e1, e2, -e2]:
		var h := new_q(a + o * 0.001, b + o * 0.001)
		if h.is_empty() or absf((a + o * 0.001).distance_to(h.position) - dt) > 0.30:
			return false
	return true


## probe-side red REACH_SHOTPROBE_RED=dropgroup:<node>: every shape of that group switched off after the build (a real hole the crack rule must not hide)
func _red_dropgroup() -> String:
	var r := OS.get_environment("REACH_SHOTPROBE_RED")
	if not r.begins_with("dropgroup:") or not craft.has_meta(ST.META):
		return ""
	var st = craft.get_meta(ST.META)
	var d = JSON.parse_string(FileAccess.get_file_as_string(String(ST.W1[cid].mesh)))
	var n := 0
	for si in (d.shapes as Array).size():
		if String(d.groups[int(d.shapes[si].group)].node) == r.substr(10):
			PhysicsServer3D.body_set_shape_disabled(st.node.body, ST.BASE + si, true)
			n += 1
	return "red dropgroup %s: %d shapes off" % [r.substr(10), n]


func run_set(row: String, lines: Array, want_today := true) -> Dictionary:
	var c := {"n": 0, "inside": 0, "clear": 0, "solid": 0, "edge": 0, "airstop": 0, "through": 0, "deep": 0, "early": 0, "newholes": 0, "today_airstop": 0, "today_through": 0, "crack": 0, "ex": []}
	var X := craft.global_transform
	for ln in lines:
		var a: Vector3 = X * Vector3(float(ln[0][0]), float(ln[0][1]), float(ln[0][2]))
		var b: Vector3 = X * Vector3(float(ln[1][0]), float(ln[1][1]), float(ln[1][2]))
		c.n += 1
		if _in_solid(a):   # the line starts inside a solid drawn bit (a pin, a journal, a shoe): a round never starts there (not gated)
			c.inside += 1
			continue
		var k := classify(a, b)
		c[k[0]] += 1
		if k[0] == "edge":
			continue
		var hn := new_q(a, b)
		var ht := craft_ray(a, b, 4) if want_today else {}
		if k[0] == "clear":
			if not hn.is_empty():
				c.airstop += 1
				_dump(row, "airstop", ln, INF, a.distance_to(hn.position))
				if (c.ex as Array).size() < 3:
					c.ex.append("air stop at %s by shape %d" % [str((X.affine_inverse() * (hn.position as Vector3)).snapped(Vector3.ONE * 0.01)), int(hn.shape)])
			if not ht.is_empty():
				c.today_airstop += 1
		else:
			var dt: float = k[1]
			if (hn.is_empty() or a.distance_to(hn.position) > dt + 0.30) and _crack(a, b, dt):   # a float32 vertex crack, not a missing surface
				c.crack += 1
				_dump(row, "crack", ln, dt, a.distance_to(hn.position) if not hn.is_empty() else INF)
				if ht.is_empty():
					c.today_through += 1
				continue
			if hn.is_empty():
				c.through += 1
				_dump(row, "through", ln, dt, INF)
				if not ht.is_empty():
					c.newholes += 1
				if (c.ex as Array).size() < 3:
					c.ex.append("through at %s" % str((X.affine_inverse() * (a + (b - a).normalized() * dt)).snapped(Vector3.ONE * 0.01)))
			else:
				var dn := a.distance_to(hn.position)
				if dn > dt + 0.30:
					c.deep += 1
					_dump(row, "deep", ln, dt, dn)
					if (c.ex as Array).size() < 3:
						c.ex.append("deep %.2f m at %s" % [dn - dt, str((X.affine_inverse() * (a + (b - a).normalized() * dt)).snapped(Vector3.ONE * 0.01))])
				elif dn < dt - 0.30:
					c.early += 1
					_dump(row, "early", ln, dt, dn)
					if (c.ex as Array).size() < 3:
						c.ex.append("early %.2f m at %s shape %d" % [dt - dn, str((X.affine_inverse() * (hn.position as Vector3)).snapped(Vector3.ONE * 0.01)), int(hn.shape)])
			if ht.is_empty():
				c.today_through += 1
	var ok: bool = int(c.airstop) == 0 and int(c.through) == 0 and int(c.deep) == 0 and int(c.early) == 0 and int(c.newholes) == 0 and int(c.crack) == 0
	gate(row, ok, "%d lines (%d start inside a solid bit, not gated): clear %d (AIR STOP %d; today %d), solid %d (THROUGH %d, DEEP %d, EARLY %d; NEW HOLES %d; today through %d; CRACK %d), edge %d (not gated)%s" % [
		c.n, c.inside, c.clear, c.airstop, c.today_airstop, c.solid, c.through, c.deep, c.early, c.newholes, c.today_through, c.crack, c.edge, ("; " + "; ".join(c.ex)) if not (c.ex as Array).is_empty() else ""])
	return c


## lines at the drawn surfaces of every moving group at this pose (truth meshes under a group node other than the root), 8 m out along +- normal
func pose_lines() -> Array:
	var d = JSON.parse_string(FileAccess.get_file_as_string(String(ST.W1[cid].mesh)))
	var root3 := craft.model.find_child(String(cfg.root), true, false) as Node3D
	var gn: Array = []
	for g in d.groups:
		if String(g.node) != String(cfg.root):
			gn.append(root3.find_child(String(g.node), true, false))
	var Xi := craft.global_transform.affine_inverse()
	var out: Array = []
	for t in truth:
		var mi: MeshInstance3D = t[0]
		var under := false
		for n in gn:
			if n != null and (n == mi or (n as Node).is_ancestor_of(mi)):
				under = true
				break
		if not under:
			continue
		var f: PackedVector3Array = mi.mesh.get_faces()
		var nt := f.size() / 3
		var step := maxi(1, nt / 6)
		for i in range(0, nt, step):
			var A := mi.global_transform * f[3 * i]
			var B := mi.global_transform * f[3 * i + 1]
			var C := mi.global_transform * f[3 * i + 2]
			var nrm := (B - A).cross(C - A)
			if nrm.length() < 1e-6:
				continue
			nrm = nrm.normalized()
			var cen := (A + B + C) / 3.0
			for sg in [1.0, -1.0]:
				var a: Vector3 = Xi * (cen + nrm * 8.0 * sg)
				var b: Vector3 = Xi * (cen - nrm * 0.5 * sg)
				out.append([[a.x, a.y, a.z], [b.x, b.y, b.z]])
	return out


func _pose_rows(nm: String) -> void:
	run_set("OUT " + nm, L.out)
	for k in cfg.sets:   # the craft's opening sets (Longsword: MOUTH, BOMBBAY; Lich: MOUTH through the doorway, LIFT up the grav-lift shaft)
		run_set(String(k) + " " + nm, L[String(cfg.sets[k])])
	if nm in cfg.inside:
		run_set("BAY " + nm, L.bay)
		run_set("EYE " + nm, L.eye)
	run_set("POSE " + nm, pose_lines())


## ZONES: at REST, solid OUT lines where today and new both hit within 0.30 m: the same zone (new: shottri.zone_name; today: the part's zone)
func _zones() -> void:
	var X := craft.global_transform
	var n := 0
	var same := 0
	var ex: Array = []
	for ln in L.out:
		var a: Vector3 = X * Vector3(float(ln[0][0]), float(ln[0][1]), float(ln[0][2]))
		var b: Vector3 = X * Vector3(float(ln[1][0]), float(ln[1][1]), float(ln[1][2]))
		var hn := new_q(a, b)
		var ht := craft_ray(a, b, 4)
		if hn.is_empty() or ht.is_empty() or (hn.position as Vector3).distance_to(ht.position) > 0.30:
			continue
		var zt := today_zone(int(ht.shape))
		if zt == "?":
			continue
		n += 1
		var zn := ST.zone_name(craft, int(hn.shape))
		if zn == zt:
			same += 1
		elif ex.size() < 4:
			ex.append("%s vs today %s at %s" % [zn, zt, str((X.affine_inverse() * (hn.position as Vector3)).snapped(Vector3.ONE * 0.01))])
	gate("ZONES", n > 100 and same >= 0.98 * n, "%d of %d hits where both hit within 0.30 m have today's zone (gate >= 98%%)%s" % [same, n, ("; " + "; ".join(ex)) if not ex.is_empty() else ""])


## OWNGUN: a query that excludes the craft (its own guns) skips its shot body too
func _owngun() -> void:
	var X := craft.global_transform
	var ok := 0
	for ln in L.own:
		var a: Vector3 = X * Vector3(float(ln[0][0]), float(ln[0][1]), float(ln[0][2]))
		var b: Vector3 = X * Vector3(float(ln[1][0]), float(ln[1][1]), float(ln[1][2]))
		var h := ray(a, b, 128 | 4, ST.exclusions([craft.get_rid()]))
		if h.is_empty() or h.collider != craft:
			ok += 1
	gate("OWNGUN", ok == (L.own as Array).size(), "%d of %d own-gun lines skip the craft (shell and shot body)" % [ok, (L.own as Array).size()])


## MOVING: move and turn the craft (a script move, as a flying craft's). Before any physics tick, the shot body and the convex shell both still sit
## where the craft was (Godot sends the transform change at the end of the tick); after ONE tick both are at the new place. Gate: after one tick,
## every solid line hits the shot body at the drawn surface (within 0.30 m), and before the tick the shot body is never further behind than the convex
## shell (the shell's numbers are reported, not gated).
func _moving() -> void:
	var X0 := craft.global_transform
	var lines: Array = []
	for i in range(0, (L.out as Array).size(), 10):
		lines.append(L.out[i])
	var d_shell0 := {}
	for i in lines.size():   # the convex shell's own hits at the start (craft frame distances)
		var ln = lines[i]
		var h := ray(X0 * _v(ln[0]), X0 * _v(ln[1]), 4)
		if not h.is_empty():
			d_shell0[i] = (X0 * _v(ln[0])).distance_to(h.position)
	craft.global_transform = Transform3D(Basis(Vector3.UP, 0.6) * Basis(Vector3.RIGHT, 0.15), Vector3(40, 6, -25))
	_sync_truth()
	var r0 := _moving_count(lines, d_shell0)
	await physics_frame
	var r1 := _moving_count(lines, d_shell0)
	gate("MOVING", int(r1[1]) > 50 and int(r1[0]) == int(r1[1]) and float(r0[0]) / maxf(float(r0[1]), 1.0) >= float(r0[3]) / maxf(float(r0[4]), 1.0) - 0.001,
		"craft moved 47 m and turned 34 deg: before a tick the shot body is at the new place for %d of %d solid lines (convex shell %d of %d); after one tick %d of %d (convex shell %d of %d)" % [
		r0[0], r0[1], r0[3], r0[4], r1[0], r1[1], r1[3], r1[4]])
	craft.global_transform = Transform3D.IDENTITY
	await physics_frame
	await physics_frame
	_sync_truth()


func _v(a) -> Vector3:
	return Vector3(float(a[0]), float(a[1]), float(a[2]))


## -> [shot body right, solid lines, (unused), shell right, shell lines]
func _moving_count(lines: Array, d_shell0: Dictionary) -> Array:
	var X := craft.global_transform
	var n := 0
	var good := 0
	var sn := 0
	var sgood := 0
	for i in lines.size():
		var ln = lines[i]
		var a: Vector3 = X * _v(ln[0])
		var b: Vector3 = X * _v(ln[1])
		if d_shell0.has(i):
			sn += 1
			var hs := ray(a, b, 4)
			if not hs.is_empty() and absf(a.distance_to(hs.position) - float(d_shell0[i])) <= 0.05:
				sgood += 1
		var k := classify(a, b)
		if k[0] != "solid":
			continue
		n += 1
		var hn := new_q(a, b)
		if not hn.is_empty() and absf(a.distance_to(hn.position) - float(k[1])) <= 0.30:
			good += 1
	return [good, n, 0, sgood, sn]


## TICK: a full OPEN -> SHUT -> OPEN cycle over 3 s (every clip moving): shape transforms set per tick; none while still
func _tick() -> void:
	var m0 := int(ST.stats.moved)
	var t0 := int(ST.stats.moved_ticks)
	var mx0 := int(ST.stats.moved_max)
	for i in 10:
		await physics_frame
	var still := int(ST.stats.moved) - m0
	var us := 0
	var ticks := 0
	for i in 181:
		var b := absf(1.0 - float(i) / 90.0)   # 1 -> 0 -> 1
		var bl: Array = []
		for c in cfg.clips:
			bl.append(b)
		pose(bl)
		var t := Time.get_ticks_usec()
		await physics_frame
		us += Time.get_ticks_usec() - t
		ticks += 1
	var moved := int(ST.stats.moved) - m0 - still
	var mt := int(ST.stats.moved_ticks) - t0
	var follows := ctl != "nofollow"
	var dd = JSON.parse_string(FileAccess.get_file_as_string(String(ST.W1[cid].mesh)))
	var n_mov := 0   # shapes of the moving groups (every group but the root): each clip moving = every one of them set in a moving tick
	for sh in dd.shapes:
		if String(dd.groups[int(sh.group)].node) != String(cfg.root):
			n_mov += 1
	gate("TICK", still == 0 and (moved > 0) == follows and (not follows or int(ST.stats.moved_max) == n_mov), "still 10 ticks: %d shape transforms set; a 3 s open/shut cycle: %d set in %d ticks (max %d a tick of the %d moving-group shapes, %.1f per moving tick; %d shapes in %d groups)" % [
		still, moved, mt, int(ST.stats.moved_max), n_mov, float(moved) / maxf(mt, 1), int(ST.stats.shapes), int(ST.stats.groups)])
