extends SceneTree
## SHELLOPEN ADD3 Drawbridge probe (Claude2, 9 Dec 2026; Claude1 08:35Z + 08:44Z 9 Dec). Fiction: a video game.
## ADD3 Lich update (shipped in the Lich package; the Drawbridge zip keeps its first copy): each pose player holds only its own clip's moving tracks
## (the first copy's full-library players left the wings and engines at rest in every pose), the CRACK row count (below run_set: gated 0) and the
## probe red REACH_SHOTPROBE_RED=dropgroup:<node> (a real hole must FAIL).
## A bare D77 stand-in (d77_fakecraft.gd: the 40-part hitbox as the game builds it + the drawn model) gets its shot-only body from shottri.gd
## attach() (switch shottri_pelican_v68: env REACH_SHOTTRI_PELICAN_V68). TRUTH = the FULL drawn model at the probe's pose: every visible mesh of the
## model as a concave body on a probe-only layer (relief included), moved with its mesh. Per line (d77_lines_68.json, craft frame):
##   A line that starts inside one of the shot body's convex hulls (a solid drawn bit: a gear pin, a journal, a shoe) is counted apart, not gated.
##   clear = the truth ray misses and a 10 cm ball swept along the line touches nothing drawn; solid = the truth ray hits and 4 rays 5 cm to the sides
##   hit within 0.15 m of it (not an edge, not a single bolt); others are edges (not gated).
##   NEW = a shot query as the game makes it (mask 128 | 4, exclude = shottri.exclusions([])): the shell is skipped, the shot body met.
##   TODAY = the 40-part shell (mask 4).
## Gates per pose: clear lines the new body stops (AIR STOP) 0; solid lines it lets through (THROUGH: no hit) 0, hits more than 0.30 m past the drawn
## surface (DEEP) 0, or more than 0.30 m before it (EARLY) 0; NEW HOLES (solid, today stops it, new lets it through) 0.
## Poses: REST (the collision file's: wings level, gear down, ramp shut), FLIGHT (gear up), PARKED (hover, gear down, ramp down), M25 / M50 / M75
## (mode, gear and ramp each at that blend). POSE rows: lines at the drawn surfaces of every moving group at that pose (from 8 m out along +-normal).
## Also: BUILT, ZONES (REST, same zone as today where both hit within 0.30 m; gate >= 98%), OWNGUN (exclude = the craft: its own body skipped, 8/8),
## MOVING (craft moved and turned with no tick: hits agree with the drawn model), TICK (a ramp/gear/mode cycle: shape transforms set per tick).
## Lab reds (REACH_SHOTTRI_CONTROL): noback, noexclude, nofollow, zoneshift; and REACH_SHOTTRI_PELICAN_V68=off.
## mode=desert (PC, windowed): the REAL game (TESTS row v66_desert_play_medium's env first) and the REAL Drawbridge (the game's set-up built its shot
## body through the controller hook, or BUILT fails); vehsweep's clip node is held (control_frozen) while the probe poses the model; hits on any
## other body are stepped past; MOVING n/a (the real craft is not moved). VOID (exit 4) when the game has no D77 Pelican.
const ST := preload("res://fps/v68/shottri/shottri.gd")
const COL := "res://assets/v66/crash/pelican77-collision.json"
const SCN := "res://assets/v66/crash/pelican77_fps.tscn"
const LINES := "res://tests/v68/shottri/d77_lines_68.json"
const TRUTH := 1 << 30   # layer 31: no game body uses it
var craft: CharacterBody3D = null
var aps := {}
var ramp: Node3D = null
var ramp_base := Basis.IDENTITY
var ramp_deg := -68.2858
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
var colz: Array = []   # REACH_D77SHOT_DUMP=<path>: the failing lines per row (craft frame), for offline study


func _initialize() -> void:
	for x in OS.get_cmdline_user_args():
		var kv := x.split("=", true, 1)
		if kv.size() == 2:
			a[kv[0]] = kv[1]
	mode = String(a.get("mode", "bare"))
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
	create_timer(1500.0).timeout.connect(func(): print("D77SHOT: FAIL watchdog"); quit(3))
	_run.call_deferred()


func say(s: String) -> void:
	print("D77SHOT " + s)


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
		for n in root.find_children("*", "CharacterBody3D", true, false):
			if n.get("actor_id") != null and String(n.get("actor_id")) == "pelican" and n.get("model") != null and (n.model as Node).find_child("D77", true, false) != null:
				if craft == null or ((n as Object).has_meta(ST.META) and not (craft as Object).has_meta(ST.META)):
					craft = n
		if craft == null:
			print("D77SHOT: VOID (mode desert: no D77 Pelican in this game)")
			quit(4)
			return
		load("res://fps/v66/vehsweep/clips.gd").control_frozen = true   # the probe poses the model (the game's clip node held)
		if game.get("player") is Node:
			(game.player as Node).set_physics_process(false)
		say("DESERT: the real D77 at %s, flight_state %s, shot body built by the game's set-up: %s" % [str(craft.global_position.snapped(Vector3.ONE * 0.1)), String(craft.get("flight_state")), str((craft as Object).has_meta(ST.META))])
		say("DESERT: " + load("res://tests/v68/shottri/desunmerge_68.gd").undo(craft))   # LICH_PROBE_FIX2: truth from the real parts, not the parked-fleet bake
	else:
		var w := Node3D.new()
		root.add_child(w)
		craft = load("res://tests/v68/shottri/d77_fakecraft.gd").new()
		w.add_child(craft)
		craft.setup(COL, SCN)
	if ResourceLoader.exists("res://fps/v66/vehsweep/loader.gd"):
		var VL = load("res://fps/v66/vehsweep/loader.gd")
		if (VL as Object).has_method("table"):
			ramp_deg = float((VL.table("pelican") as Dictionary).get("ramp_deploy_deg", ramp_deg))
	_mk_aps()
	await physics_frame
	pose(1.0, 1.0, 0.0)
	await physics_frame
	if mode != "desert":
		ST.attach(craft)   # desert: the game's set-up did it (controller.gd hook)
	await physics_frame
	await physics_frame
	space = craft.get_world_3d().direct_space_state
	if mode == "desert":   # D77_PROBE_FIX3
		say("DESERT: near view: " + await load("res://tests/v68/shottri/desunmerge_68.gd").near_view(craft, self))
		say("DESERT: " + load("res://tests/v68/shottri/desunmerge_68.gd").census(craft.model))
		say("DESERT: " + load("res://tests/v68/shottri/desunmerge_68.gd").census2(craft, craft.model))   # D77_PROBE_FIX4
	_mk_truth()
	var st = craft.get_meta(ST.META) if craft.has_meta(ST.META) else null
	var built := st is Dictionary
	say("SETUP: shot data %s (R4b %s)" % [ST.pelican_mesh(craft), str(ST.is_r4b(craft))])   # ADD3 R4B NOZZLE
	say("SETUP: ramp deploy %.4f deg, truth %d meshes %d triangles, control '%s', switch %s, refused '%s'" % [ramp_deg, truth.size(), _truth_tris(), ctl, str(ST.on_pelican()), String(ST.stats.refused)])
	var dd = JSON.parse_string(FileAccess.get_file_as_string(ST.pelican_mesh(craft)))
	var want := [(dd.shapes as Array).size(), int(dd.hulls), int(dd.tris), (dd.groups as Array).size()]
	gate("BUILT", built and int(ST.stats.shapes) == want[0] and int(ST.stats.hulls) == want[1] and int(ST.stats.tris_up) == want[2] and int(ST.stats.groups) == want[3],
		"shapes %d hulls %d triangles %d groups %d (the data file: %d / %d / %d / %d)" % [int(ST.stats.shapes), int(ST.stats.hulls), int(ST.stats.tris_up), int(ST.stats.groups), want[0], want[1], want[2], want[3]])
	if built:
		_check_rest_frames()
		var rd := _red_dropgroup()
		if rd != "":
			say("RED: " + rd)
	for p in [["REST", 1.0, 1.0, 0.0], ["FLIGHT", 1.0, 0.0, 0.0], ["PARKED", 0.0, 1.0, 1.0], ["M25", 0.25, 0.25, 0.25], ["M50", 0.5, 0.5, 0.5], ["M75", 0.75, 0.75, 0.75]]:
		pose(p[1], p[2], p[3])
		await physics_frame
		await physics_frame
		var skin_note := {}
		for t in truth:   # D77_PROBE_FIX6: FFX02's skin_follow.gd copies the part nodes onto the bones in _process, only while it processes and is visible
			if t.size() > 4 and bool(t[4]):
				var sk = (t[0] as MeshInstance3D).get_node_or_null((t[0] as MeshInstance3D).skeleton)
				var before: String = load("res://tests/v68/shottri/desunmerge_68.gd").bones_moved(t[0])
				var proc: bool = sk != null and (sk as Node).can_process()
				var vis: bool = sk != null and (sk as Node3D).is_visible_in_tree()
				if sk != null and (sk as Object).has_method("follow"):
					sk.follow(true)
				skin_note[t[0]] = "skin_follow can_process %s, visible %s; before the probe's follow: %s" % [str(proc), str(vis), before]
		_sync_truth()
		for t in truth:   # D77_PROBE_FIX5
			if t.size() > 4 and bool(t[4]):
				say("SKIN %s: %s, skinned truth %d tris (%s)" % [String(p[0]), load("res://tests/v68/shottri/desunmerge_68.gd").bones_moved(t[0]), int(t[2]), String(skin_note.get(t[0], ""))])
		await physics_frame
		_pose_rows(String(p[0]))
	pose(1.0, 1.0, 0.0)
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
	var dp := OS.get_environment("REACH_D77SHOT_DUMP")
	if dp != "":
		var fh := FileAccess.open(dp, FileAccess.WRITE)
		fh.store_string(JSON.stringify(dump))
		fh.close()
	say("PASS" if fails.is_empty() else "FAIL (%d rows: %s)" % [fails.size(), ", ".join(fails)])
	print("D77SHOT: " + ("PASS" if fails.is_empty() else "FAIL"))
	quit()


func _mk_aps() -> void:
	var src: AnimationPlayer = null
	for a in craft.model.find_children("*", "AnimationPlayer", true, false):
		if (a as AnimationPlayer).has_animation("MODE_TO_FLIGHT"):
			src = a
	for clip in ["MODE_TO_FLIGHT", "GEAR_DEPLOY"]:
		var ap := AnimationPlayer.new()
		ap.name = "P_" + clip
		src.get_parent().add_child(ap)
		ap.root_node = ap.get_path_to(src.get_node(src.root_node))
		var lib := AnimationLibrary.new()   # ADD3 Lich fix: this clip only, and only its moving tracks. Godot's importer gives each clip a 1-key track
		var an := src.get_animation(clip).duplicate() as Animation   # holding every OTHER clip's nodes at rest, so with the full library the player
		for t in range(an.get_track_count() - 1, -1, -1):   # seeked last held the wings and engines at rest in every pose (TICK max 76 of 93)
			if an.track_get_key_count(t) <= 1:
				an.remove_track(t)
		lib.add_animation(StringName(clip), an)
		ap.add_animation_library("", lib)
		ap.deterministic = false
		aps[clip] = [ap, ap.get_animation(clip).length]
	ramp = craft.model.find_child("RAMP_REAR", true, false) as Node3D
	ramp_base = ramp.basis
	var vs: Node = craft.get_node_or_null("VehSweepClips")   # LICH_PROBE_FIX2 (Claude1 9 Dec): desert: vehsweep's "pivot" channel has already swung the parked D77's ramp
	if vs != null and vs.get("chans") is Array:              # down (a basis set in code, no clip), so the ramp's rest is the channel's saved base, not the basis now
		for ch in vs.chans:
			if String((ch as Dictionary).get("kind", "")) == "pivot" and ch.get("node") == ramp:
				var off := rad_to_deg(Quaternion((ch.base as Basis).orthonormalized()).angle_to(Quaternion(ramp.basis.orthonormalized())))
				ramp_base = ch.base
				ramp.basis = ramp_base
				say("DESERT: ramp rest taken from vehsweep's pivot base (it stood %.1f deg from rest)" % off)


## mode 0 HOVER .. 1 FLIGHT, gear 0 stowed .. 1 down, ramp 0 shut .. 1 down (as vehsweep clips.gd poses them)
func pose(mode_b: float, gear_b: float, ramp_b: float) -> void:
	for k in [["MODE_TO_FLIGHT", mode_b], ["GEAR_DEPLOY", gear_b]]:
		var ap: AnimationPlayer = aps[k[0]][0]
		if ap.current_animation != String(k[0]):
			ap.play(String(k[0]))
		ap.pause()
		ap.seek(float(k[1]) * float(aps[k[0]][1]), true)
	ramp.basis = ramp_base * Basis(Vector3.RIGHT, deg_to_rad(ramp_deg) * ramp_b)


func _mk_truth() -> void:
	for m in craft.model.find_children("*", "MeshInstance3D", true, false):
		var mi := m as MeshInstance3D
		var DU = load("res://tests/v68/shottri/desunmerge_68.gd")   # D77_PROBE_FIX4: a livemerge group bake rides its moving node: it is the drawn D77
		if mi.mesh == null or not (mi.is_visible_in_tree() or (mode == "desert" and DU.is_live(mi))) or (DU.is_merge(mi) and not (mode == "desert" and DU.is_live(mi))):   # LICH_PROBE_FIX2 + D77_PROBE_FIX4
			continue
		var skinned: bool = DU.is_skinned(mi)   # D77_PROBE_FIX5: a skinned mesh is truth as drawn (CPU-skinned, world space), rebuilt each sync
		var f: PackedVector3Array = DU.skinned_faces(mi) if skinned else mi.mesh.get_faces()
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
		truth.append([mi, b, f.size() / 3, sh, skinned])   # D77_PROBE_FIX5: + shape, skinned
	_sync_truth()


func _truth_tris() -> int:
	var n := 0
	for t in truth:
		n += int(t[2])
	return n


func _sync_truth() -> void:
	for t in truth:
		if t.size() > 4 and bool(t[4]):   # D77_PROBE_FIX5: skinned: the faces as drawn now, in world space
			PhysicsServer3D.shape_set_data(t[3], {"faces": load("res://tests/v68/shottri/desunmerge_68.gd").skinned_faces(t[0]), "backface_collision": true})
			PhysicsServer3D.body_set_state(t[1], PhysicsServer3D.BODY_STATE_TRANSFORM, Transform3D.IDENTITY)
			continue
		PhysicsServer3D.body_set_state(t[1], PhysicsServer3D.BODY_STATE_TRANSFORM, (t[0] as MeshInstance3D).global_transform)


## the data's group rest transforms (Python, glTF -> game frame) against Godot's nodes at the REST pose
func _check_rest_frames() -> void:
	var d = JSON.parse_string(FileAccess.get_file_as_string(ST.pelican_mesh(craft)))
	var worst := 0.0
	var worst_n := ""
	var root3 := craft.model.find_child("D77", true, false) as Node3D
	for g in d.groups:
		var nd: Node3D = root3 if String(g.node) == "D77" else root3.find_child(String(g.node), true, false) as Node3D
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
	if i < 0:
		return "?"
	if colz.is_empty():
		colz = JSON.parse_string(FileAccess.get_file_as_string(COL)).zones
	return String(colz[i]) if i < colz.size() else "added"   # D77_PROBE_FIX3: parts the game added past the file's table (6 script errors in db31)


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
	var d = JSON.parse_string(FileAccess.get_file_as_string(ST.pelican_mesh(craft)))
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
	var d = JSON.parse_string(FileAccess.get_file_as_string(ST.pelican_mesh(craft)))
	var root3 := craft.model.find_child("D77", true, false) as Node3D
	var gn: Array = []
	for g in d.groups:
		if String(g.node) != "D77":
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
	run_set("MOUTH " + nm, L.mouth)
	if nm in ["FLIGHT", "PARKED", "REST"]:
		run_set("BAY " + nm, L.bay)
		run_set("EYE " + nm, L.eye)
	run_set("POSE " + nm, pose_lines())


## ZONES: at REST, solid OUT lines where today and new both hit within 0.30 m: the same zone (new: shottri.zone_name; today: the part's zone)
func _zones() -> void:
	var X := craft.global_transform
	var n := 0
	var same := 0
	var ex: Array = []
	var unk := 0   # D77_PROBE_FIX7: today's hit on a shell piece that is not one of the craft's collision-file parts: no zone to compare
	var unk_own := {}
	for ln in L.out:
		var a: Vector3 = X * Vector3(float(ln[0][0]), float(ln[0][1]), float(ln[0][2]))
		var b: Vector3 = X * Vector3(float(ln[1][0]), float(ln[1][1]), float(ln[1][2]))
		var hn := new_q(a, b)
		var ht := craft_ray(a, b, 4)
		if hn.is_empty() or ht.is_empty() or (hn.position as Vector3).distance_to(ht.position) > 0.30:
			continue
		var zn := ST.zone_name(craft, int(hn.shape))
		var zt := today_zone(int(ht.shape))
		if zt == "?" or zt == "added":   # D77_PROBE_FIX7 (cloud db31 FIX6: all 51 misses read "vs today ?")
			unk += 1
			var ow = craft.shape_owner_get_owner(craft.shape_find_owner(int(ht.shape)))
			var on := String((ow as Node).name) if ow is Node else "?"
			unk_own[on] = int(unk_own.get(on, 0)) + 1
			continue
		n += 1
		if zn == zt:
			same += 1
		elif ex.size() < 4:
			ex.append("%s vs today %s at %s" % [zn, zt, str((X.affine_inverse() * (hn.position as Vector3)).snapped(Vector3.ONE * 0.01))])
	gate("ZONES", n > 100 and same >= 0.98 * n, "%d of %d hits where both hit within 0.30 m have today's zone (gate >= 98%%)%s; not compared: %d where today's piece has no zone in the collision file %s" % [same, n, ("; " + "; ".join(ex)) if not ex.is_empty() else "", unk, JSON.stringify(unk_own)])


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


## TICK: a full PARKED -> FLIGHT -> PARKED cycle over 3 s (mode, gear, ramp each moving): shape transforms set per tick; none while still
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
		pose(1.0 - b, b, b)
		var t := Time.get_ticks_usec()
		await physics_frame
		us += Time.get_ticks_usec() - t
		ticks += 1
	var moved := int(ST.stats.moved) - m0 - still
	var mt := int(ST.stats.moved_ticks) - t0
	var follows := ctl != "nofollow"
	gate("TICK", still == 0 and (moved > 0) == follows, "still 10 ticks: %d shape transforms set; a 3 s ramp/gear/mode cycle: %d set in %d ticks (max %d a tick, %.1f per moving tick; %d shapes in %d groups)" % [
		still, moved, mt, int(ST.stats.moved_max), float(moved) / maxf(mt, 1), int(ST.stats.shapes), int(ST.stats.groups)])
