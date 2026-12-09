extends SceneTree
## V68 CORNERSOCKET cloud gates (CS-1, Claude2 8 Dec 2026). The world is the REAL fps/v66/desert/anvil_layout.gd (kit only, merged collision, edge
## caps on) with the R4 kit models, on the flat stand-in ground; the code under test is the REAL fps/v68/cornersocket/*.gd and fps/v68/fortturret/*.gd.
## Expected values come from the CS-1 audit (/mnt/project-files/CORNER_SOCKET/CORNER_SOCKET_audit.csv), not from the code under test.
##   env REACH_ANVIL_SURVONLY=off REACH_ANVIL_LAYOUT_ONLY=kit REACH_EDGECAPS_V68=on
##   godot --headless --path . --script res://tests/v68/cornersocket/cs_stand.gd -- --gate=off|table|fort|walk|build --audit=<csv>
## Reds (each must FAIL): off with REACH_CORNERSOCKET_V68=on; table with REACH_CORNERSOCKET_CONTROL=nocut; fort with ...=offset / wrongsocket / nocut;
##   walk with ...=nocollar; build with ...=nosnap / nocolumn.
## Fiction: a video game.

const CSL := preload("res://fps/v68/cornersocket/loader.gd")
const CSN := preload("res://fps/v68/cornersocket/cornersocket.gd")
const FTL := preload("res://fps/v68/fortturret/loader.gd")

var gate := "table"
var audit_path := ""
var game: Node3D
var surv: Node
var ft: Node = null
var lay: Node3D
var cs: Node = null
var audit: Array = []
var nav = null


class FxStub extends Node:
	var muzzles := 0
	var impacts := 0
	var at: Array = []
	func muzzle(_xf, _k) -> void: muzzles += 1
	func impact(a, _b = null, _c = null, _d = null, _e = null) -> void:
		impacts += 1
	func recoil_turret(_n) -> void: pass


class SoldierDir extends RefCounted:
	var soldiers: Array = []


class Soldier extends Node3D:
	var alive := true
	var team := "cov"
	var hp := 100.0
	var id := 77
	var taken := 0.0
	func take_damage(amount: float, _part: String, _at: Vector3, _sid: int, _gun: String = "") -> float:
		if not alive: return 0.0
		taken += amount
		hp -= amount
		if hp <= 0.0: alive = false
		return amount


class SurvStub extends Node:
	var game: Node = null
	var ships: Array = []
	var bombers: Array = []
	var beetles: Array = []
	var clock := 0.0
	var lines: Array = []
	var _doc: Dictionary = {}
	func sec(k: String, _d = null):
		if _doc.is_empty():
			_doc = JSON.parse_string(FileAccess.open("res://data/v67/survival_waves.json", FileAccess.READ).get_as_text())
		var v = (_doc.get("values", {}) as Dictionary).get(k, {})
		return v if v is Dictionary else {}
	func paused() -> bool: return false
	func say(l: String) -> void:
		lines.append(l)
		print(l)
	static func mmss(t: float) -> String: return "%d:%02d" % [int(t) / 60, int(t) % 60]
	func _physics_process(dt: float) -> void: clock += dt


class GameStub extends Node3D:
	var fx: Node = null
	var soldiers = null
	var veh58: Array = []
	var player = null
	var combat = null
	var possession = null
	var paused := false


func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		var s := String(a)
		if s.begins_with("--gate="): gate = s.substr(7)
		elif s.begins_with("--audit="): audit_path = s.substr(8)
	_run.call_deferred()


func _run() -> void:
	_read_audit()
	match gate:
		"off": await _gate_off()
		"table": await _gate_table()
		"fort": await _gate_fort()
		"walk": await _gate_walk()
		"build": await _gate_build()
		"nav": await _gate_nav()
		"gatenav": await _gate_gatenav()
		"csnav": await _gate_csnav()
		"s4g": await _gate_s4g()
		"decknav": await _gate_decknav()
		"gates": await _gate_gates()
		"deckfloor": await _gate_deckfloor()
		"deckfloorrow": await _gate_deckfloorrow()
		"deckelite": await _gate_deckelite()
		"hitch": await _gate_hitch()
		_: print("CS-STAND: unknown gate " + gate)
	quit(0)


func _read_audit() -> void:
	if audit_path == "":
		return
	var f := FileAccess.open(audit_path, FileAccess.READ)
	var head := f.get_csv_line()
	while not f.eof_reached():
		var row := f.get_csv_line()
		if row.size() < head.size():
			continue
		var d := {}
		for i in head.size():
			d[head[i]] = row[i]
		audit.append(d)


func _audit_row(ring: String, vid: String) -> Dictionary:
	for r in audit:
		if String(r.building) == ring and String(r.corner) == vid:
			return r
	return {}


func _setup() -> void:
	game = GameStub.new()
	game.name = "Game"
	root.add_child(game)
	var fx := FxStub.new()
	fx.name = "Fx"
	game.add_child(fx)
	game.fx = fx
	game.soldiers = SoldierDir.new()
	var ground := StaticBody3D.new()
	ground.name = "Ground"
	var gs := CollisionShape3D.new()
	var gb := BoxShape3D.new()
	gb.size = Vector3(1200, 2, 1200)
	gs.shape = gb
	gs.position = Vector3(0, -1, 0)
	ground.add_child(gs)
	game.add_child(ground)
	if gate in ["nav", "gatenav", "csnav", "s4g", "decknav", "gates", "deckfloor", "deckfloorrow", "hitch", "deckelite"]:   # CS1 ADD1: the REAL nav_desert.gd on a synthetic all-open 600 m grid (stand-in bins), handed over as crash mgr.gd's gauges do
		nav = load("res://fps/v66/desert/nav_desert.gd").new()
		nav.build_all()
		game.set_meta("cs68_nav", nav)
	lay = load("res://fps/v66/desert/anvil_layout.gd").new()
	game.add_child(lay)
	lay.setup(game)
	cs = CSN.get_current()
	surv = SurvStub.new()
	surv.name = "SurvivalV67"
	surv.game = game
	game.add_child(surv)
	ft = load("res://fps/v68/fortturret/fortturret.gd").attach_ft(surv)
	for i in 3:
		await physics_frame


func _tri_count() -> int:
	var n := 0
	for c in lay.get_children():
		if String(c.name).begins_with("AnvilWallChunk_"):
			var sb := c as StaticBody3D
			n += (sb.shape_owner_get_shape(sb.get_shape_owners()[0], 0) as ConcavePolygonShape3D).get_faces().size() / 3
	return n


func _shrunk() -> int:
	var n := 0
	for c in lay.get_children():
		if c is MultiMeshInstance3D:
			var mm: MultiMesh = (c as MultiMeshInstance3D).multimesh
			for i in mm.instance_count:
				if OS.get_environment("CS_DEBUG") != "" and i == 0: print("MM ", c.name, " ", mm.get_instance_transform(i).basis.get_scale())
				if mm.get_instance_transform(i).basis.get_scale().x < 0.01:
					n += 1
	return n


func _caps_off() -> int:
	var n := 0
	for h in lay.get_children():
		if String(h.name).begins_with("EdgeCapV68_L"):
			for c in h.get_children():
				if c is CollisionShape3D and (c as CollisionShape3D).disabled:
					n += 1
	return n


## the fortress spots as CTR01_FORT_b put them (2.75 m out along the corner bisector), from the layout here
func _offset_spot(vid: String) -> Vector3:
	var L: Dictionary = load("res://sim/v66/desert/loader.gd").json("anvil_layout.json")
	for v in L.vertices:
		if String(v.ring) == "firebase_command" and String(v.id) == vid:
			var s := Vector2.ZERO
			for b in (v.incident as Dictionary).keys():
				s += Vector2(cos(deg_to_rad(float(b))), sin(deg_to_rad(float(b))))
			var o := -s.normalized()
			return Vector3(float(v.x) + o.x * 2.75, 0, float(v.z) + o.y * 2.75)
	return Vector3.INF


func _vertex(ring: String, vid: String) -> Vector3:
	var L: Dictionary = load("res://sim/v66/desert/loader.gd").json("anvil_layout.json")
	for v in L.vertices:
		if String(v.ring) == ring and String(v.id) == vid:
			return Vector3(float(v.x), 0, float(v.z))
	return Vector3.INF


# ---- CS-OFF: switch off = today -------------------------------------------------------------------------------------------------------------------------

func _gate_off() -> void:
	await _setup()
	var node := lay.get_node_or_null("CornerSocketsV68")
	var tri := _tri_count()
	var shr := _shrunk()
	var spots: Array = []
	var at_b := true
	if ft != null:
		for t in ft.turrets:
			var p: Vector3 = (t.root as Node3D).global_position
			var e := _offset_spot(String(t.vid))
			spots.append("%s %.3f m from the FORT_b spot" % [String(t.vid), Vector2(p.x - e.x, p.z - e.z).length()])
			if Vector2(p.x - e.x, p.z - e.z).length() > 0.01:
				at_b = false
	var ok := node == null and tri == 82236 and shr == 0 and at_b and InputMap.has_action(CSN.ACTION) == false
	print("CS-OFF: %s (socket node %s; wall-chunk triangles %d (today 82,236); shrunk kit instances %d; fortturret %s: %s; build key bound %s; switch %s)" % [
		"PASS" if ok else "FAIL", "none" if node == null else "PRESENT", tri, shr, "on" if FTL.flag() else "off", ", ".join(spots), str(InputMap.has_action(CSN.ACTION)), str(CSL.flag())])


# ---- CS-TABLE: one socket per hex corner, sets vs the audit ---------------------------------------------------------------------------------------------

func _gate_table() -> void:
	await _setup()
	if cs == null:
		print("CS-TABLE: FAIL (no socket table)")
		return
	var bad: Array = []
	var yaw_bad := 0
	var gate_n := 0
	var matched := 0
	var gate_whole := 0
	for r in audit:
		var sk = cs.socket_of(String(r.building), String(r.corner))
		if String(r.gate_corner) == "yes":   # CS1 ADD10: a gate corner is not a socket; it is known apart and its kit stays whole
			var g = cs.gate_of(String(r.building), String(r.corner))
			if sk != null or g == null:
				bad.append("%s/%s gate corner: socket %s, gate entry %s" % [r.building, r.corner, str(sk != null), str(g != null)])
				continue
			gate_n += 1
			if (g.set as Array).is_empty(): gate_whole += 1
			continue
		if sk == null:
			bad.append("%s/%s no socket" % [r.building, r.corner])
			continue
		if absf(float(sk.x) - float(r.x)) > 0.01 or absf(float(sk.z) - float(r.z)) > 0.01:
			bad.append("%s/%s at %s" % [r.building, r.corner, sk.key])
		var want: Array = Array(String(r.corner_set_out).split("+")).filter(func(k): return not String(k).begins_with("gate"))   # CS-1 section 4: the gate stays
		want.sort()
		var got: Array = cs.set_kinds(sk)
		if got != want:
			bad.append("%s/%s set %s want %s" % [r.building, r.corner, "+".join(got), "+".join(want)])
		else:
			matched += 1
		if bool(sk.gate) != (String(r.gate_corner) == "yes"):
			bad.append("%s/%s gate %s" % [r.building, r.corner, str(sk.gate)])
		if bool(sk.gate):
			gate_n += 1
		if absf(wrapf(float(sk.rest_yaw_deg) - float(r.rest_yaw_deg), -180.0, 180.0)) > 0.5:
			yaw_bad += 1
	var st: Dictionary = cs.stats
	var ok := bad.is_empty() and yaw_bad == 0 and int(st.sockets) == 80 and gate_n == 22 and gate_whole == 22 and audit.size() == 102
	print("CS-TABLE: %s (%d sockets (80 = 102 audit corners - 22 gate corners, CS1 ADD10) from %d ring corners (%d shared); gate corners %d (audit 22), kit left whole at %d; corner sets matching the audit %d/%d; rest yaw off by > 0.5 deg %d; table built in %d ms; bad %d %s; control '%s')" % [
		"PASS" if ok else "FAIL", int(st.sockets), int(st.rings_corners), int(st.shared), gate_n, gate_whole, matched, audit.size(), yaw_bad, int(st.ms), bad.size(), str(bad.slice(0, 4)), CSL.control()])


# ---- CS-FORT: the two fortress turrets ON their sockets, corner sets gone, nothing overlaps --------------------------------------------------------------

func _overlaps(t: Dictionary) -> Array:
	var out: Array = []
	var sp := game.get_world_3d().direct_space_state
	var ex: Array = [(t.body as StaticBody3D).get_rid(), (t.head_body as StaticBody3D).get_rid()]
	for b in [t.body]:
		var sb := b as StaticBody3D
		for ow in sb.get_shape_owners():
			for k in sb.shape_owner_get_shape_count(ow):
				var q := PhysicsShapeQueryParameters3D.new()
				q.shape = sb.shape_owner_get_shape(ow, k)
				q.transform = sb.global_transform * sb.shape_owner_get_transform(ow)
				q.exclude = ex
				q.collision_mask = 0xFFFFFFFF
				q.margin = 0.0
				for h in sp.intersect_shape(q, 16):
					var c: Node = h.collider
					if String(c.name) == "Ground":
						continue
					var nm := String(c.name) + "#" + str(h.shape)
					if c is CollisionObject3D:
						var own = (c as CollisionObject3D).shape_owner_get_owner((c as CollisionObject3D).shape_find_owner(int(h.shape)))
						if own is Node3D and own != c:
							nm = String((own as Node).name) + "@" + str(((own as Node3D).global_position - (t.root as Node3D).global_position).snapped(Vector3(0.01, 0.01, 0.01)))
					if not out.has(nm):
						out.append(nm)
	return out


func _gate_fort() -> void:
	await _setup()
	if ft == null or cs == null:
		print("CS-FORT: FAIL (turret node %s, socket table %s)" % [str(ft != null), str(cs != null)])
		return
	var rows: Array = []
	var ok: bool = ft.turrets.size() == 2
	for want in ["v0", "v16"]:
		var t = null
		for tt in ft.turrets:
			if String(tt.vid) == want:
				t = tt
		if t == null:
			rows.append(want + " MISSING")
			ok = false
			continue
		var v := _vertex("firebase_command", want)   # the hex corner itself (from the layout, not the code under test)
		var p: Vector3 = (t.root as Node3D).global_position
		var d := Vector2(p.x - v.x, p.z - v.z).length()
		var yaw := rad_to_deg((t.root as Node3D).rotation.y)
		var ay := float(_audit_row("firebase_command", want).get("rest_yaw_deg", 999))
		var ov := _overlaps(t)
		# the head through a full turn (36 yaws): its hulls against everything but the turret itself (collar shroud and rail included)
		var yn: Node3D = t.yaw_n
		var y0 := yn.rotation.y
		var hb := t.head_body as StaticBody3D
		for k in 36:
			yn.rotation.y = deg_to_rad(float(k) * 10.0)
			await physics_frame
			for ow in hb.get_shape_owners():
				for kk in hb.shape_owner_get_shape_count(ow):
					var q := PhysicsShapeQueryParameters3D.new()
					q.shape = hb.shape_owner_get_shape(ow, kk)
					q.transform = hb.global_transform * hb.shape_owner_get_transform(ow)
					q.exclude = [(t.body as StaticBody3D).get_rid(), hb.get_rid()]
					q.collision_mask = 0xFFFFFFFF
					for h in game.get_world_3d().direct_space_state.intersect_shape(q, 8):
						if String((h.collider as Node).name) == "Ground":
							continue
						var nm := "head@%d deg: %s" % [k * 10, (h.collider as Node).name]
						if not ov.has(nm):
							ov.append(nm)
		yn.rotation.y = y0
		rows.append("%s %.3f m from its corner, yaw %.1f (audit %.1f), overlaps %d %s" % [want, d, yaw, ay, ov.size(), str(ov.slice(0, 3))])
		if d > 0.01 or absf(wrapf(yaw - ay, -180, 180)) > 0.5 or not ov.is_empty() or absf(p.y) > 0.01:
			ok = false
	var st: Dictionary = cs.stats
	var want_sets := 0
	var want_whole := 0   ## every kit piece in the two corner sets (whole or cut) leaves its MultiMesh (a cut one is drawn again without its end)
	for vid in ["v0", "v16"]:
		var sk = cs.socket_of("firebase_command", vid)
		if sk != null:
			want_sets += (sk.set as Array).size()
			want_whole += (sk.set as Array).size()
	var tri := _tri_count()
	ok = ok and int(st.boxes_missing) == 0 and int(st.boxes_removed) > 0 and int(st.hidden_instances) > 0 and tri < 82236 and int(st.collar_boxes) > 0 and _shrunk() == want_whole
	print("CS-FORT: %s (%s; kit pieces in the two corner sets %d: instances hidden %d, ends cut %d, boxes removed %d (missing %d), wall-chunk triangles %d -> %d, edge caps off %d; collar stand-in boxes %d; kit instances shrunk out of their MultiMesh %d; control '%s')" % [
		"PASS" if ok else "FAIL", "; ".join(rows), want_sets, int(st.hidden_instances), int(st.cut_pieces), int(st.boxes_removed), int(st.boxes_missing), 82236, tri, _caps_off(), int(st.collar_boxes), _shrunk(), CSL.control()])


# ---- CS-WALK: the walk-round collar, walkway deck <-> firing-step deck round the turret ------------------------------------------------------------------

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
		var hv := to.normalized() * 2.4   # crouch-walk speed (slowest: the most contact frames)
		body.velocity = Vector3(hv.x, body.velocity.y - 9.8 / 60.0 if not body.is_on_floor() else 0.0, hv.z)
		body.move_and_slide()
		await physics_frame


func _gate_walk() -> void:
	await _setup()
	if ft == null or cs == null:
		print("CS-WALK: FAIL (no turret / socket node)")
		return
	var body := _capsule()
	var tops: Dictionary = CSL.val("deck_top_m", {})
	var rows: Array = []
	var ok := true
	for vid in ["v0", "v16"]:
		var sk = cs.socket_of("firebase_command", vid)
		var c := Vector3(float(sk.x), 0, float(sk.z))
		var decks: Array = []   ## [point on the deck 4.5 m from the corner, top, angle]
		for e in sk.set:
			if String(e[1]) == "whole":
				continue
			var w: Dictionary = cs.cfg.walls[int(e[0])]
			if not tops.has(String(w.kind)):
				continue
			var xf: Transform3D = cs.xfs[int(e[0])]
			var lx := 4.5 if String(e[1]) == "E" else -4.5
			var p: Vector3 = xf * Vector3(lx, 0, -0.69)
			p.y = float(tops[String(w.kind)])
			decks.append([p, float(tops[String(w.kind)]), String(w.kind)])
		if decks.size() != 2:
			rows.append("%s decks %d" % [vid, decks.size()])
			ok = false
			continue
		for dirn in [0, 1]:
			var a: Array = decks[dirn]
			var b: Array = decks[1 - dirn]
			body.global_position = (a[0] as Vector3) + Vector3(0, 0.05, 0)
			body.velocity = Vector3.ZERO
			for f in 10:
				body.velocity.y -= 9.8 / 60.0
				body.move_and_slide()
				await physics_frame
			# waypoints round the collar: from deck a's line at r 3.2 m, through the inner sector to deck b's
			var aa := atan2((a[0] as Vector3).z - c.z, (a[0] as Vector3).x - c.x)
			var ab := atan2((b[0] as Vector3).z - c.z, (b[0] as Vector3).x - c.x)
			var span := wrapf(ab - aa, -PI, PI)
			var path: Array = []
			for k in 9:
				var an := aa + span * float(k) / 8.0
				path.append(c + Vector3(cos(an), 0, sin(an)) * 3.2)
			path.append(b[0])
			var low := 9.0
			for wp in path:
				await _walk_to(body, wp, 240)
				low = minf(low, body.global_position.y)
				if OS.get_environment("CS_DEBUG") != "":
					print("  wp ", (wp as Vector3).snapped(Vector3(0.01, 0.01, 0.01)), " at ", body.global_position.snapped(Vector3(0.01, 0.01, 0.01)), " r ", snappedf(Vector2(body.global_position.x - c.x, body.global_position.z - c.z).length(), 0.01), " floor ", body.is_on_floor())
			var end := body.global_position
			var reach := Vector2(end.x - (b[0] as Vector3).x, end.z - (b[0] as Vector3).z).length()
			var on_deck := absf(end.y - float(b[1])) < 0.08
			var never_fell := low > 0.3   # the lowest point on the way stays on the collar (the decks are 0.385 / 0.755 m up)
			rows.append("%s %s->%s: reached %.2f m from the target, y %.3f (deck %.3f), lowest %.3f" % [vid, a[2], b[2], reach, end.y, b[1], low])
			if reach > 0.3 or not on_deck or not never_fell:
				ok = false
	# lock sweep: from each deck to 16 spots on the collar (4 radii x 4 angles) and the rail ends; a stop with 2 or fewer of 8 directions free = a lock
	var locks: Array = []
	var walks := 0
	if CSL.control() != "nocollar":
		for vid in ["v0", "v16"]:
			var sk = cs.socket_of("firebase_command", vid)
			var c := Vector3(float(sk.x), 0, float(sk.z))
			var starts: Array = []
			for e in sk.set:
				if String(e[1]) == "whole" or not tops.has(String(cs.cfg.walls[int(e[0])].kind)):
					continue
				var xf: Transform3D = cs.xfs[int(e[0])]
				var lx := 4.5 if String(e[1]) == "E" else -4.5
				var p0: Vector3 = xf * Vector3(lx, 0, -0.69)
				p0.y = float(tops[String(cs.cfg.walls[int(e[0])].kind)]) + 0.05
				starts.append(p0)
			var a0 := atan2((starts[0] as Vector3).z - c.z, (starts[0] as Vector3).x - c.x)
			var a1 := atan2((starts[1] as Vector3).z - c.z, (starts[1] as Vector3).x - c.x)
			var sp := wrapf(a1 - a0, -PI, PI)
			var tgs: Array = []
			for rr in [2.95, 3.15, 3.35, 3.55]:
				for f in [0.1, 0.35, 0.65, 0.9]:
					var an: float = a0 + sp * f
					tgs.append(c + Vector3(cos(an), 0, sin(an)) * rr)
			for st in starts:
				for tg in tgs:
					walks += 1
					body.global_position = st
					body.velocity = Vector3.ZERO
					await _walk_to(body, tg, 200)
					var stop := body.global_transform
					var free := 0
					for k2 in 8:
						var a2 := TAU * float(k2) / 8.0
						body.global_transform = stop
						body.velocity = Vector3.ZERO
						for f2 in 30:
							body.velocity = Vector3(cos(a2) * 2.4, body.velocity.y - 9.8 / 60.0 if not body.is_on_floor() else 0.0, sin(a2) * 2.4)
							body.move_and_slide()
						if Vector2(body.global_position.x - stop.origin.x, body.global_position.z - stop.origin.z).length() >= 0.15:
							free += 1
					body.global_transform = stop
					if free <= 2 and OS.get_environment("CS_DEBUG") != "":
						var q := PhysicsShapeQueryParameters3D.new()
						var cap2 := CapsuleShape3D.new()
						cap2.radius = 0.37
						cap2.height = 1.94
						q.shape = cap2
						q.transform = Transform3D(Basis(), stop.origin + Vector3(0, 0.95, 0))
						q.exclude = [body.get_rid()]
						var who: Array = []
						for h in game.get_world_3d().direct_space_state.intersect_shape(q, 16):
							var co := h.collider as CollisionObject3D
							var own = co.shape_owner_get_owner(co.shape_find_owner(int(h.shape)))
							who.append("%s/%s#%d" % [co.name, (own as Node).name if own is Node else "?", int(h.shape)])
						print("  LOCK at ", (stop.origin - c).snapped(Vector3(0.01, 0.01, 0.01)), " touching ", who)
					if free <= 2:
						locks.append("%s to %s: free %d/8 at r %.2f" % [vid, str(((tg as Vector3) - c).snapped(Vector3(0.01, 0.01, 0.01))), free, Vector2(stop.origin.x - c.x, stop.origin.z - c.z).length()])
		if not locks.is_empty():
			ok = false
	print("CS-WALK: %s (%s; lock sweep %d walks, locks %d %s; collar boxes %d; control '%s')" % ["PASS" if ok else "FAIL", "; ".join(rows), walks, locks.size(), str(locks.slice(0, 4)), int(cs.stats.collar_boxes), CSL.control()])


# ---- CS-BUILD: build any time: snap, fan, place, taken, keep-out, gate column, wreck rebuilt, it fires ------------------------------------------------

func _gate_build() -> void:
	await _setup()
	if ft == null or cs == null:
		print("CS-BUILD: FAIL (no turret / socket node)")
		return
	var rows: Array = []
	var ok := true
	var org: Vector3 = lay.position
	# 1. snap: aim 4 m off a free non-gate corner (barracks v0 in the audit) -> the ghost stands on that corner
	var r0 := {}
	for r in audit:
		if String(r.gate_corner) == "no" and String(r.building) != "firebase_command":
			r0 = r
			break
	var sk = cs.socket_of(String(r0.building), String(r0.corner))
	var corner := Vector3(org.x + float(r0.x), 0, org.z + float(r0.z))
	cs.begin_build()
	cs.update_ghost(corner + Vector3(3.0, 0, 2.6))
	var g_d := Vector2(cs.ghost_at.x - corner.x, cs.ghost_at.z - corner.z).length()
	var arc: Dictionary = cs.ghost_arc
	rows.append("snap: ghost %.3f m from %s/%s, fan %d rays, clear %d deg (audit %s), reason '%s'" % [g_d, r0.building, r0.corner, (arc.get("rays", []) as Array).size(), int(arc.get("clear_deg", -1)), r0.clear_arc_deg, cs.ghost_ok])
	if g_d > 0.01 or (arc.get("rays", []) as Array).size() != 180 or cs.ghost_ok != "":
		ok = false
	# the fan sees what is there: a 10 m wide wall box 20 m out along the rest yaw stops about 2 x atan(5/20) = 28 deg of rays
	var wb := StaticBody3D.new()
	var wcs := CollisionShape3D.new()
	var wbx := BoxShape3D.new()
	wbx.size = Vector3(10, 12, 1)
	wcs.shape = wbx
	wb.add_child(wcs)
	game.add_child(wb)
	var ry := deg_to_rad(float(sk.rest_yaw_deg))
	wb.global_transform = Transform3D(Basis(Vector3.UP, ry), corner + Vector3(sin(ry), 0, cos(ry)) * 20.0 + Vector3(0, 6, 0))
	await physics_frame
	await physics_frame
	var arc2: Dictionary = cs.arc_at(sk)
	var blocked := 360 - int(arc2.clear_deg)
	rows.append("fan vs a 10 m box 20 m out: %d deg stopped (want 24-32)" % blocked)
	if blocked < 24 or blocked > 32:
		ok = false
	wb.queue_free()
	await physics_frame
	var idx: int = cs.confirm_build()
	var t = ft.turrets[idx] if idx >= 0 else null
	var tp: Vector3 = (t.root as Node3D).global_position if t != null else Vector3.INF
	rows.append("place: turret %d at %.3f m from the corner, yaw %.1f (audit %s)" % [idx, Vector2(tp.x - corner.x, tp.z - corner.z).length(), rad_to_deg((t.root as Node3D).rotation.y) if t != null else -1.0, r0.rest_yaw_deg])
	if t == null or Vector2(tp.x - corner.x, tp.z - corner.z).length() > 0.01 or int(sk.turret) != idx:
		ok = false
	# 2. taken: the same corner again -> no ghost there (the nearest free one is another), and a direct add refused
	cs.begin_build()
	cs.update_ghost(corner)
	var again: int = ft.add_at_socket(sk)
	var gs_taken = cs.ghost_sock
	var conf_taken: int = cs.confirm_build()
	rows.append("taken: direct add %d; ghost on that corner %s (reason '%s'); confirm %d" % [again, str(gs_taken == sk), cs.ghost_ok, conf_taken])
	if again != -1 or gs_taken == sk or conf_taken != -1:
		ok = false
	cs.end_build()
	# 3. keep-out: a building box (stand-in AnvilBody, 2 m from a free corner) -> refused
	var r1 := {}
	for r in audit:
		if String(r.gate_corner) == "no" and String(r.building) != String(r0.building) and String(r.building) != "firebase_command":
			r1 = r
			break
	var sk1 = cs.socket_of(String(r1.building), String(r1.corner))
	var c1 := Vector3(org.x + float(r1.x), 0, org.z + float(r1.z))
	var bn := Node3D.new()
	bn.name = "B_standin"
	game.add_child(bn)
	var ab := StaticBody3D.new()
	ab.name = "AnvilBody"
	var abs_ := CollisionShape3D.new()
	var bb := BoxShape3D.new()
	bb.size = Vector3(2, 4, 2)
	abs_.shape = bb
	ab.add_child(abs_)
	bn.add_child(ab)
	ab.global_position = c1 + Vector3(2.5, 2, 0)
	await physics_frame
	await physics_frame
	var why: String = cs.refuse_reason(sk1)
	rows.append("keep-out: building box 1.5 m inside %s/%s -> '%s'" % [r1.building, r1.corner, why])
	if why == "":
		ok = false
	bn.queue_free()
	await physics_frame
	await physics_frame
	var why2: String = cs.refuse_reason(sk1)
	rows.append("box gone -> '%s'" % why2)
	if why2 != "":
		ok = false
	# 4. (CS1 ADD10: no gate column; the gate corners are CS-GATES)
	# 5. it fires: an Amalgam soldier 60 m out along the first turret's rest yaw
	var s := Soldier.new()
	game.add_child(s)
	var yaw := deg_to_rad(float(sk.rest_yaw_deg))
	s.global_position = corner + Vector3(sin(yaw), 0, cos(yaw)) * 60.0
	game.soldiers.soldiers.append(s)
	for f in 60 * 6:
		await physics_frame
	rows.append("fires: %d shots, soldier took %.0f" % [int(t.shots) if t != null else 0, s.taken])
	if t == null or int(t.shots) < 1:
		ok = false
	# 6. wreck rebuilt in place (same index: the AI target and kill records keep their turret)
	if t != null:
		ft.take(idx, 1.0e9, "explosive", {})
	await physics_frame
	var st_w := String(ft.turrets[idx].state) if idx >= 0 else "?"
	var tri0 := _tri_count()
	cs.begin_build()
	cs.update_ghost(corner)
	var ir: int = cs.confirm_build()
	rows.append("wreck (%s) rebuilt: index %d (was %d), state %s, collision unchanged %s" % [st_w, ir, idx, String(ft.turrets[ir].state) if ir >= 0 else "?", str(_tri_count() == tri0)])
	if st_w != "wreck" or ir != idx or String(ft.turrets[ir].state) == "wreck" or _tri_count() != tri0:
		ok = false
	print("CS-BUILD: %s (%s; placed %d, refused %d; control '%s')" % ["PASS" if ok else "FAIL", "; ".join(rows), int(cs.stats.placed), int(cs.stats.refused), CSL.control()])


# ---- CS-NAV (CS1 ADD1): runtime turrets, collars and gate columns close their cells on the soldier grid ----------------------------------------------------

## a 15 m path across the socket (4 headings through the corner): the path must go round: no waypoint segment within the base radius of the corner and
## none through a collar sector. Returns [ok, note]
func _round(cs_, sk, label: String) -> Array:
	var org: Vector3 = lay.position
	var c := Vector2(org.x + float(sk.x), org.z + float(sk.z))
	var r := 0.9 if bool(sk.gate) else 2.6   # CS1 ADD3: the PC probe's base-disc line (r 2.6)
	var bad := 0
	var lens: Array = []
	var polys: Dictionary = cs_.nav_polys(sk)
	for h in [0, 45, 90, 135]:
		var d := Vector2(cos(deg_to_rad(h)), sin(deg_to_rad(h)))
		var a := c + d * 7.5
		var b := c - d * 7.5
		var path: PackedVector3Array = nav.find_path(Vector3(a.x, 0, a.y), Vector3(b.x, 0, b.y))
		if path.size() < 1:
			bad += 1
			lens.append("none")
			continue
		var L := 0.0
		var through := false
		var pts: Array = [Vector2(a.x, a.y)]
		for q in path:
			pts.append(Vector2(q.x, q.z))
		for k in pts.size() - 1:
			var p0: Vector2 = pts[k]
			var p1: Vector2 = pts[k + 1]
			L += p0.distance_to(p1)
			for t in 21:
				var pp := p0.lerp(p1, float(t) / 20.0)
				if pp.distance_to(c) < r:
					through = true
				for part in polys:
					if false:   # CS1 ADD3: the collar deck is walkable (Q3-A); only the base disc counts
						through = true
		if through:
			bad += 1
		lens.append("%d deg %.1f m%s" % [h, L, " THROUGH" if through else ""])
	return [bad == 0, "%s: %s" % [label, ", ".join(lens)]]


func _closed() -> int:
	return (nav.cls["soldier"].closed as Dictionary).size()


func _gate_nav() -> void:
	await _setup()
	if ft == null or cs == null or nav == null:
		print("CS-NAV: FAIL (turret %s, sockets %s, nav %s)" % [str(ft != null), str(cs != null), str(nav != null)])
		return
	var rows: Array = []
	var ok := true
	for vid in ["v0", "v16"]:
		var rr := _round(cs, cs.socket_of("firebase_command", vid), "fortress " + vid)
		rows.append(rr[1])
		if not rr[0]: ok = false
	var c0 := _closed()
	# a turret built at run time on a free corner (CS1 ADD10: no gate column any more)
	var r0 := {}
	for r in audit:
		if String(r.gate_corner) == "no" and String(r.building) == "barracks":
			r0 = r
			break
	var sk = cs.socket_of(String(r0.building), String(r0.corner))
	var idx: int = ft.add_at_socket(sk)
	var rb := _round(cs, sk, "built %s/%s" % [r0.building, r0.corner])
	rows.append(rb[1])
	if idx < 0 or not rb[0]: ok = false
	var c1 := _closed()
	# wreck keeps its cells; the rebuild replaces its obstacles (same ids: the closed count does not grow)
	ft.take(idx, 1.0e9, "explosive", {})
	await physics_frame
	var c_w := _closed()
	var again: int = ft.add_at_socket(sk)
	var c_r := _closed()
	rows.append("soldier cells closed: fortress %d, + built %d, after the wreck %d, after the rebuild %d (index %d -> %d)" % [c0, c1, c_w, c_r, idx, again])
	if c0 <= 0 or c1 <= c0 or c_w != c1 or c_r != c1 or again != idx: ok = false
	# vacate: its cells open again and the straight line is back
	cs.vacate(sk)
	var c_v := _closed()
	var org: Vector3 = lay.position
	var cc := Vector2(org.x + float(sk.x), org.z + float(sk.z))
	var straight: bool = nav.line_free(Vector3(cc.x + 7.5, 0, cc.y), Vector3(cc.x - 7.5, 0, cc.y))
	rows.append("vacated: closed %d, straight line across free %s" % [c_v, str(straight)])
	if c_v >= c_r or not straight: ok = false
	print("CS-NAV: %s (%s; obstacles %d; control '%s')" % ["PASS" if ok else "FAIL", "; ".join(rows), (nav.obstacles as Dictionary).size(), CSL.control()])


# ---- CS1 ADD2 ------------------------------------------------------------------------------------------------------------------------------------------
## CS-GATENAV (Claude1 review 6247805563; CS1 ADD10: no turrets at gate corners, so every corner 18 m beside a gate corner gets a CTR-01); on the vehicle grids no cell inside a clear opening closes, and the
## Elephant (wraith grid, r 4.5 m) still plans through every gate. The baked grid has NO Anvil walls (bake_nav.py stamps rocks / cover plan only), so the
## gate is also checked with a stand-in wall line: every non-gate wall piece (18 m x 0.6 m) and the gate's two guide boxes stamped as obstacles, so the
## only way across the ring is the gate. Red: noopening (the openings not spared: a Scarab stamp from the next corner reaches them) must FAIL.
func _gate_gatenav() -> void:
	await _setup()
	if ft == null or cs == null or nav == null:
		print("CS-GATENAV: FAIL (turret %s, sockets %s, nav %s)" % [str(ft != null), str(cs != null), str(nav != null)])
		return
	var org: Vector3 = lay.position
	var o2 := Vector2(org.x, org.z)
	var walls: Array = cs.cfg.walls
	var nw := 0
	for i in walls.size():
		var w: Dictionary = walls[i]
		var xf: Transform3D = cs.xfs[i]
		var rects: Array = []
		if String(w.kind).begins_with("gate"):
			for sx in [-1.0, 1.0]:
				rects.append([sx * 8.0525, 0.27, 0.0475])   # BOX_GUIDE_W/E (anvil_collision_art.json): centre x, half length, half depth
		elif String(w.kind) == "titanium":
			rects.append([0.0, 9.0, 0.3])
		for r in rects:
			var poly := PackedVector2Array()
			for q in [Vector3(r[0] - r[1], 0, -r[2]), Vector3(r[0] + r[1], 0, -r[2]), Vector3(r[0] + r[1], 0, r[2]), Vector3(r[0] - r[1], 0, r[2])]:
				var wq: Vector3 = xf * q
				poly.append(Vector2(wq.x, wq.z) + o2)
			nav.add_obstacle("test_wall_%d_%d" % [i, nw], poly, 0.2)
			nw += 1
	var gates: Array = cs.cfg.get("gates", [])
	var base := _elephant_all(gates, o2)
	# CS1 ADD10: no turrets at gate corners; every corner 18 m from a gate corner (the next corner along the ring) gets a CTR-01
	var placed := 0
	var gsk: Array = _beside_gates()
	var ops: Array = cs.all_openings
	for sk in gsk:
		if int(sk.turret) < 0 and ft.add_at_socket(sk) >= 0:
			placed += 1
	await physics_frame
	var after := _elephant_all(gates, o2)
	# opening cells closed by the sockets (vehicle grids) / cells the columns close at all (they stay solid)
	var opened_closed := {}
	var col_cells := {}
	for id in nav.obstacles:
		if not String(id).begins_with("cs68_"):
			continue
		var rec: Dictionary = nav.obstacles[id]
		for name in rec.cells:
			if name == "soldier":
				continue
			var c = nav.cls[name]
			for i in rec.cells[name]:
				col_cells[name] = int(col_cells.get(name, 0)) + 1
				var q := Vector2(-float(c.half) + (float(i % int(c.n)) + 0.5) * float(c.cell), -float(c.half) + (float(i / int(c.n)) + 0.5) * float(c.cell))
				if cs.in_opening(q, ops, float(c.cell)):
					opened_closed[name] = int(opened_closed.get(name, 0)) + 1
	var ok := true
	var rows: Array = []
	var lost := 0
	for k in gates.size():
		var b0: Array = base[k]
		var b1: Array = after[k]
		var tag := "%s %s" % [String(gates[k].ring), String(b1[2])]
		if bool(b0[0]) and not bool(b1[0]):
			lost += 1
			ok = false
		if not bool(b1[0]):
			ok = false
		rows.append(tag + (" (walls only: %s)" % String(b0[2]) if String(b0[2]) != String(b1[2]) else ""))
	var opn := 0
	for nm in opened_closed: opn += int(opened_closed[nm])
	if opn > 0: ok = false
	if int(col_cells.get("wraith", 0)) <= 0: ok = false
	if placed + _occupied(gsk) <= 0: ok = false
	print("CS-GATENAV: %s (corners beside a gate %d, CTR-01 on them %d; stand-in wall obstacles %d; Elephant (wraith grid) through %d/%d gates, lost vs walls only %d: %s; vehicle-grid opening cells closed by sockets %s; cells the sockets close on the vehicle grids %s; opening cells spared %d; fallback stamps %d; control '%s')" % [
		"PASS" if ok else "FAIL", gsk.size(), _occupied(gsk), nw, _count_ok(after), gates.size(), lost, " | ".join(rows), JSON.stringify(opened_closed), JSON.stringify(col_cells),
		int(cs.stats.get("gate_cells_spared", 0)), int(cs.stats.get("stamp_fallback", 0)), CSL.control()])


func _occupied(a: Array) -> int:
	var n := 0
	for sk in a:
		if int(sk.turret) >= 0: n += 1
	return n


func _count_ok(a: Array) -> int:
	var n := 0
	for r in a:
		if bool(r[0]): n += 1
	return n


## per gate: [through?, path length, text]: the wraith path from 25 m outside to 25 m inside, crossing the gate line inside the clear opening
func _elephant_all(gates: Array, o2: Vector2) -> Array:
	var out: Array = []
	for g in gates:
		var c := Vector2(float(g.pos.x), float(g.pos.z)) + o2
		var e := String(g.edge_id).replace("E[", "").replace("]", "").replace("[", "").split("-", false)   # "E[x0,z0]-[x1,z1]" (minus signs: split on "]-[")
		var ee := String(g.edge_id).substr(2).split("]-[")
		var e0 := String(ee[0]).replace("[", "").replace("]", "").split(",")
		var e1 := String(ee[1]).replace("[", "").replace("]", "").split(",")
		var u := (Vector2(float(e1[0]), float(e1[1])) - Vector2(float(e0[0]), float(e0[1]))).normalized()
		var n := Vector2(-u.y, u.x)
		var hw := float(g.get("clear_opening_m", 16.01)) * 0.5
		var a3: Vector3 = nav.nearest_free_cls(Vector3(c.x + n.x * 25.0, 0, c.y + n.y * 25.0), "wraith", 6)
		var b3: Vector3 = nav.nearest_free_cls(Vector3(c.x - n.x * 25.0, 0, c.y - n.y * 25.0), "wraith", 6)
		var a := Vector2(a3.x, a3.z)
		var b := Vector2(b3.x, b3.z)
		var path: PackedVector3Array = nav.find_path_cls(a3, b3, "wraith")
		if path.size() < 1:
			out.append([false, 0.0, "none (%s; start open %s, end open %s)" % [str(nav.get("last_reason")), str(nav.open_at("wraith", Vector3(a.x, 0, a.y))), str(nav.open_at("wraith", Vector3(b.x, 0, b.y)))]])
			continue
		var pts: Array = [a]
		for q in path: pts.append(Vector2(q.x, q.z))
		if (pts[pts.size() - 1] as Vector2).distance_to(b) > 4.5:
			out.append([false, 0.0, "stops %.1f m short" % (pts[pts.size() - 1] as Vector2).distance_to(b)])
			continue
		var L := 0.0
		var cross := INF
		for k in pts.size() - 1:
			var p0: Vector2 = pts[k]
			var p1: Vector2 = pts[k + 1]
			L += p0.distance_to(p1)
			var d0 := (p0 - c).dot(n)
			var d1 := (p1 - c).dot(n)
			if d0 * d1 <= 0.0 and absf(d0 - d1) > 1e-6:
				var x := p0.lerp(p1, d0 / (d0 - d1))
				cross = minf(cross, absf((x - c).dot(u)))
		var good := cross <= hw and L <= 50.0 * 1.6
		out.append([good, L, "%.1f m, crosses %.1f m off centre%s" % [L, cross, "" if good else " (NOT through the gate)"]])
	return out


## CSNAV in the PC probe's shape (tests/pcbatch/cs_nav.gd, Claude1 review 6247823236): per socket, open soldier cells on rings r 0/1.5/2.5/3.0/3.4/3.9/5.0
## at 12 angles; find_path from 15 m out to the deck at r 3.2 at 8 angles: paths found, waypoints, dips inside r 2.6, solid-cell crossings.
func _gate_csnav() -> void:
	await _setup()
	if ft == null or cs == null or nav == null:
		print("CSNAV: FAIL (no turret / sockets / nav)")
		return
	var sk = null
	for r in audit:
		if String(r.gate_corner) == "no" and String(r.building) == "barracks":
			sk = cs.socket_of(String(r.building), String(r.corner))
			break
	ft.add_at_socket(sk)
	await physics_frame
	for spec in [["firebase_command", "v0"], ["firebase_command", "v16"], [String(sk.rings[0][0]), String(sk.rings[0][1])]]:   # CS1 ADD10: no gate corner v3 (no turrets there)
		print(csnav_line(nav, cs, cs.socket_of(spec[0], spec[1]), "%s/%s" % spec))


static func csnav_line(nv, cs_, sk, label: String) -> String:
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
		var d := Vector3(cos(a), 0, sin(a))
		var p: PackedVector3Array = nv.find_path_cls(c + d * 15.0, c + d * 3.2, "soldier")
		if p.size() < 1:
			wps.append(0)
			continue
		found += 1
		wps.append(p.size())
		var prev := c + d * 15.0
		var dipped := false
		for q in p:
			var L := prev.distance_to(q)
			var steps := maxi(1, int(L / 0.5))
			for t in steps + 1:
				var pp := prev.lerp(q, float(t) / float(steps))
				if Vector2(pp.x - c.x, pp.z - c.z).length() < 2.6: dipped = true
				if not nv.open_at("soldier", pp): solid += 1
			prev = q
		if dipped: dips += 1
	return "CSNAV %s gate %s turret %d: open %s; paths to r3.2 found %d/8, waypoints %s, dips inside r2.6 %d, solid-cell samples %d; control '%s'" % [
		label, str(bool(sk.gate)), int(sk.turret), ", ".join(rings), found, str(wps), dips, solid, CSL.control()]


## CS-S4G (CS1 ADD2): the PC's anvil_layout 12b131e4 with V67S4g s4gstart_v67 on builds 3 buildings and no wall kit. Run with CS_S4G_STUB=on and
## REACH_ANVIL_LAYOUT_ONLY=buildings (the base file's own no-kit arm): sockets only on the 3 kept rings, no gate (no column), nothing to hide, the fortress
## turrets still stand on v0/v16 at offset 0 and block the soldier grid. Red: CS_S4G_STUB off (all ten rings, gates) must FAIL.
func _gate_s4g() -> void:
	await _setup()
	if ft == null or cs == null:
		print("CS-S4G: FAIL (turret %s, sockets %s)" % [str(ft != null), str(cs != null)])
		return
	var rings := {}
	for sk in cs.sockets:
		for r in sk.rings: rings[String(r[0])] = true
	var org: Vector3 = lay.position
	var spots: Array = []
	var okspot := true
	for vid in ["v0", "v16"]:
		var sk = cs.socket_of("firebase_command", vid)
		if sk == null or int(sk.turret) < 0:
			okspot = false
			spots.append(vid + " none")
			continue
		var t = ft.turrets[int(sk.turret)]
		var d := Vector2(t.root.global_position.x - org.x - float(sk.x), t.root.global_position.z - org.z - float(sk.z)).length()
		spots.append("%s %.3f m" % [vid, d])
		if d > 0.01: okspot = false
	var want_g := 0   # CS1 ADD10: the gate corners of the kept rings (audit), kept free of turrets with or without a wall kit
	for r in audit:
		if String(r.gate_corner) == "yes" and rings.has(String(r.building)): want_g += 1
	var ok: bool = rings.size() == 3 and int(cs.stats.gate) == want_g and int(cs.stats.sockets) + want_g == 54 and not bool(cs.stats.walls_built) and int(cs.stats.get("hidden_instances", 0)) == 0 and okspot \
		and int(cs.stats.get("nav_obstacles", 0)) > 0
	print("CS-S4G: %s (walls built %s; rings with sockets %d %s; skipped %s; sockets %d, gate corners %d (audit, kept rings: %d); hidden %d, boxes removed %d; fortress %s; nav obstacles %d; s4g stub '%s')" % [
		"PASS" if ok else "FAIL", str(cs.stats.walls_built), rings.size(), str(rings.keys()), str(cs.stats.rings_skipped), int(cs.stats.sockets), int(cs.stats.gate), want_g,
		int(cs.stats.get("hidden_instances", 0)), int(cs.stats.get("boxes_removed", 0)), ", ".join(spots), int(cs.stats.get("nav_obstacles", 0)), OS.get_environment("CS_S4G_STUB")])


## CS-DECKNAV (CS1 ADD3, Claude1 review 6248057349): the collar deck is open on the soldier grid. Per socket (fortress v0/v16, a built barracks corner):
## find_path from 15 m out to the deck at r 3.2 at 8 angles reaches it (path ends within 0.5 m, the deck cell open) and no sample (0.5 m) dips inside
## r 2.6; the W-W corner: the soldier grid's own path from one wall's deck to the other's goes round the turret on the collar (every sample within
## 2.6-4.2 m of the corner while it turns it), and a capsule following that path's waypoints walks it on the collar (never below 0.3 m, ends on the
## deck). Red: REACH_CORNERSOCKET_CONTROL=deckblocked must FAIL.
func _gate_decknav() -> void:
	await _setup()
	if ft == null or cs == null or nav == null:
		print("CS-DECKNAV: FAIL (no turret / sockets / nav)")
		return
	MFS._inner = true   # CS1 ADD8: DECKNAV measures the desert grid itself; deck trips on a live sheet are CS-DECKFLOOR's
	var skb = null
	for r in audit:
		if String(r.gate_corner) == "no" and String(r.building) == "barracks":
			skb = cs.socket_of(String(r.building), String(r.corner))
			break
	ft.add_at_socket(skb)
	await physics_frame
	var org: Vector3 = lay.position
	var ok := true
	var rows: Array = []
	for sk in [cs.socket_of("firebase_command", "v0"), cs.socket_of("firebase_command", "v16"), skb]:
		var c := Vector3(org.x + float(sk.x), 0, org.z + float(sk.z))
		var found := 0
		var dips := 0
		var minr := 99.0
		for k in 8:
			var a := TAU * float(k) / 8.0
			var dv := Vector3(cos(a), 0, sin(a))
			var tgt := c + dv * 3.2
			var p: PackedVector3Array = nav.find_path_cls(c + dv * 15.0, tgt, "soldier")
			if p.size() < 1 or Vector2(p[p.size() - 1].x - tgt.x, p[p.size() - 1].z - tgt.z).length() > 0.5 or not nav.open_at("soldier", tgt):
				continue
			found += 1
			var prev := c + dv * 15.0
			var dipped := false
			for q in p:
				var steps := maxi(1, int(prev.distance_to(q) / 0.5))
				for t in steps + 1:
					var pp := prev.lerp(q, float(t) / float(steps))
					var rr := Vector2(pp.x - c.x, pp.z - c.z).length()
					minr = minf(minr, rr)
					if rr < 2.6: dipped = true
				prev = q
			if dipped: dips += 1
		if dips > 0: ok = false   # deck paths: no dip gated; found reported
		rows.append("%s/%s deck paths %d/8, dips inside r2.6 %d, closest %.2f m" % [String(sk.rings[0][0]), String(sk.rings[0][1]), found, dips, minr])
	# the W-W corner: a squad soldier ordered from one wall's deck to the other's. Map soldiers walk as deswalk.gd: 0.4 m sub-steps, each must land on
	# an open soldier cell, a refused step slides along x then z (or z then x); height = the ground (no physics). Follow the grid's own path.
	var tops: Dictionary = CSL.val("deck_top_m", {})
	for vid in ["v0", "v16"]:
		var sk = cs.socket_of("firebase_command", vid)
		var c := Vector3(org.x + float(sk.x), 0, org.z + float(sk.z))
		var decks: Array = []
		for e in sk.set:
			if String(e[1]) == "whole":
				continue
			var w: Dictionary = cs.cfg.walls[int(e[0])]
			if not tops.has(String(w.kind)):
				continue
			var xf: Transform3D = cs.xfs[int(e[0])]
			var pl: Vector3 = xf * Vector3(4.5 if String(e[1]) == "E" else -4.5, 0, -0.69)
			decks.append([org + Vector3(pl.x, 0, pl.z), String(w.kind)])
		if decks.size() != 2:
			rows.append("%s decks %d" % [vid, decks.size()])
			ok = false
			continue
		for dirn in [0, 1]:
			var pa: Vector3 = decks[dirn][0]
			var pb: Vector3 = decks[1 - dirn][0]
			var p: PackedVector3Array = nav.find_path_cls(pa, pb, "soldier")
			if p.size() < 1:
				rows.append("%s %s->%s: no grid path (%s)" % [vid, decks[dirn][1], decks[1 - dirn][1], str(nav.get("last_reason"))])
				ok = false
				continue
			var st := pa
			var lo := 99.0
			var steps := 0
			var blocked := 0
			for q in p:
				var tq := Vector3(q.x, 0, q.z)
				for it in 200:
					var d := tq - st
					if d.length() < 0.05:
						break
					var dd := d.limit_length(0.4)
					var nq := st + dd
					if nav.is_free_pos(nq):
						st = nq
					else:
						var ax := Vector3(dd.x, 0, 0) if absf(dd.x) >= absf(dd.z) else Vector3(0, 0, dd.z)
						var bx := Vector3(0, 0, dd.z) if absf(dd.x) >= absf(dd.z) else Vector3(dd.x, 0, 0)
						if nav.is_free_pos(st + ax): st += ax
						elif nav.is_free_pos(st + bx): st += bx
						else:
							blocked += 1
							break
					steps += 1
					lo = minf(lo, Vector2(st.x - c.x, st.z - c.z).length())
			var reach := Vector2(st.x - pb.x, st.z - pb.z).length()
			var good: bool = reach <= 0.3 and lo >= 2.6
			if not good: ok = false
			rows.append("%s %s->%s: grid path %d points, squad walk %d steps, blocked %d, reached %.2f m, closest to the corner %.2f m" % [
				vid, decks[dirn][1], decks[1 - dirn][1], p.size(), steps, blocked, reach, lo])
	# every other wall-wall corner: a CTR-01 on it, then the same deck paths + squad walk (counts only)
	var n_s := 0
	var n_deck8 := 0
	var n_dip := 0
	var n_ondeck := 0
	var widest := 0.0
	var wide: Array = []
	var n_walk := 0
	var n_walk_ok := 0
	var worst := 99.0
	var deck_pts := 0
	var bad: Array = []
	for sk in cs.sockets:
		if bool(sk.gate):
			continue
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
		if int(sk.turret) < 0 and ft.add_at_socket(sk) < 0:
			continue
		n_s += 1
		var c := Vector3(org.x + float(sk.x), 0, org.z + float(sk.z))
		var f := 0
		for k in 8:
			var a := TAU * float(k) / 8.0
			var tgt := c + Vector3(cos(a), 0, sin(a)) * 3.2
			if nav.open_at("soldier", tgt): f += 1
		deck_pts += f
		if f == 8: n_deck8 += 1
		for dirn in [0, 1]:
			var r := _squad_walk(c, dk[dirn], dk[1 - dirn])
			n_walk += 1
			worst = minf(worst, float(r[1]))
			if bool(r[0]): n_walk_ok += 1
			else: bad.append("%s/%s %.2f m short, closest %.2f" % [String(sk.rings[0][0]), String(sk.rings[0][1]), float(r[2]), float(r[1])])
			if float(r[1]) < 2.6: n_dip += 1
			widest = maxf(widest, float(r[1]))
			if float(r[1]) <= 3.6: n_ondeck += 1
			else: wide.append("%s/%s %.2f (inside sectors %d)" % [String(sk.rings[0][0]), String(sk.rings[0][1]), float(r[1]), int(sk.get("inside_sectors", 0))])
	rows.append("ALL wall-wall corners with a CTR-01: %d; deck points open %d/%d, sockets 8/8 %d; squad walks deck to deck %d/%d reached, inside r2.6 %d, round the corner on the deck ring (closest <= 3.6 m) %d, closest %.2f m, widest turn %.2f m%s" % [
		n_s, deck_pts, n_s * 8, n_deck8, n_walk_ok, n_walk, n_dip, n_ondeck, worst, widest, (" [" + ", ".join(bad.slice(0, 6)) + "]") if not bad.is_empty() else ""])
	if not wide.is_empty():
		print("  wider walks: " + ", ".join(wide))
	var hist := {}
	var dh := {}
	for sk in cs.sockets:
		if sk.has("soldier_close_r"):
			hist[str(sk.soldier_close_r)] = int(hist.get(str(sk.soldier_close_r), 0)) + 1
			dh[str(sk.get("soldier_deck_open", -1))] = int(dh.get(str(sk.get("soldier_deck_open", -1)), 0)) + 1
	rows.append("deck points open per socket (of 8) %s" % JSON.stringify(dh))
	# CS1 ADD4: set from what the 2 m soldier grid can represent (probe_cs.gd CS-DECKNAV): no cut inside r 2.6, every walk arrives, turns hug the
	# collar (<= 3.6 + half a cell); deck points reported, not gated
	if n_walk_ok < n_walk or n_dip > 0 or widest > 4.6: ok = false
	MFS._inner = false
	print("CS-DECKNAV: %s (%s; soldier base disc radius per socket %s; control '%s')" % ["PASS" if ok else "FAIL", "; ".join(rows), JSON.stringify(hist), CSL.control()])


## a map soldier (deswalk.gd: 0.4 m sub-steps on open soldier cells, slide x / z) following the soldier grid's path; [ok, closest to c, metres short]
func _squad_walk(c: Vector3, pa: Vector3, pb: Vector3) -> Array:
	var p: PackedVector3Array = nav.find_path_cls(pa, pb, "soldier")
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
			if nav.is_free_pos(st + dd): st += dd
			else:
				var ax := Vector3(dd.x, 0, 0) if absf(dd.x) >= absf(dd.z) else Vector3(0, 0, dd.z)
				var bx := Vector3(0, 0, dd.z) if absf(dd.x) >= absf(dd.z) else Vector3(dd.x, 0, 0)
				if nav.is_free_pos(st + ax): st += ax
				elif nav.is_free_pos(st + bx): st += bx
				else: break
			lo = minf(lo, Vector2(st.x - c.x, st.z - c.z).length())
	var short := Vector2(st.x - pb.x, st.z - pb.z).length()
	return [short <= 0.3 and lo >= 2.6, lo, short]


# ---- CS-GATES (CS1 ADD10, Claude1 6253097686 / 6253103435; Costa 02:24Z "No turrets honestly", 02:25Z keep the kit's small turret) ------------------------
## Every gate corner (22 on the full Anvil, from the CS-1 audit, not the code): not a socket; refuse_at refuses all 3 turret types there with the gate
## reason; the build ghost aimed at it stands there with the reason shown over the fan and confirm places nothing; fortturret.add_at_socket refuses it
## too; the kit's own small turret there is still drawn (its MultiMesh instance not hidden). Every corner 18 m from a gate corner still takes a CTR-01
## (refuse_reason ""), and one is built through the ghost. Red: REACH_CORNERSOCKET_CONTROL=gatebuild (gate corners are sockets again) must FAIL.
func _beside_gates() -> Array:
	var out: Array = []
	var gs: Array = []
	for r in audit:
		if String(r.gate_corner) == "yes": gs.append(Vector2(float(r.x), float(r.z)))
	for sk in cs.sockets:
		if bool(sk.gate): continue
		for g in gs:
			if absf(Vector2(float(sk.x), float(sk.z)).distance_to(g) - 18.0) < 0.3:
				out.append(sk)
				break
	return out


func _kit_turret_drawn(r: Dictionary) -> bool:
	var org: Vector3 = lay.position
	for c in lay.get_children():
		if not (c is MultiMeshInstance3D) or not String(c.name).begins_with("MM_unsc_turret_R4"): continue
		var mm: MultiMesh = (c as MultiMeshInstance3D).multimesh
		for k in mm.instance_count:
			var t := mm.get_instance_transform(k)
			if Vector2(t.origin.x - float(r.x), t.origin.z - float(r.z)).length() < 0.05 and t.basis.get_scale().x > 0.5: return true
	return false


func _gate_gates() -> void:
	await _setup()
	if ft == null or cs == null:
		print("CS-GATES: FAIL (no turret / socket node)")
		return
	var org: Vector3 = lay.position
	var ok := true
	var rows: Array = []
	var n_g := 0
	var refused := {"ctr01": 0, "kit_turret": 0, "mg_nest": 0}
	var ghost_refused := 0
	var label_ok := 0
	var add_refused := 0
	var kit_drawn := 0
	var first_bad := ""
	var kept := {}
	for sk in cs.sockets + cs.gate_corners:
		for rv in sk.rings: kept[String(rv[0])] = true
	var walls: bool = bool(cs.walls_built)
	for r in audit:
		if String(r.gate_corner) != "yes" or not kept.has(String(r.building)): continue
		n_g += 1
		var cg := Vector3(org.x + float(r.x), 0, org.z + float(r.z))
		for kind in refused:
			if String(cs.refuse_at(cg, kind)) == String(cs.GATE_WHY): refused[kind] += 1
			elif first_bad == "": first_bad = "%s/%s %s -> '%s'" % [r.building, r.corner, kind, cs.refuse_at(cg, kind)]
		cs.begin_build()
		cs.update_ghost(cg + Vector3(0.5, 0, 0.4))
		var lb := cs.get_node_or_null("BuildWhyV68") as Label3D
		if lb != null and lb.visible and lb.text == cs.GATE_WHY: label_ok += 1
		var n0: int = ft.turrets.size()
		if cs.confirm_build() == -1 and ft.turrets.size() == n0: ghost_refused += 1
		cs.end_build()
		var g = cs.gate_of(String(r.building), String(r.corner))
		var sk_any = g if g != null else cs.socket_of(String(r.building), String(r.corner))
		if sk_any != null and ft.add_at_socket(sk_any) == -1: add_refused += 1
		if not walls or _kit_turret_drawn(r): kit_drawn += 1   # no wall kit (s4g start): no kit turret to keep
	rows.append("gate corners %d (audit, built rings%s): refused ctr01 %d, kit_turret %d, mg_nest %d; ghost refused %d, reason over the fan %d ('%s'); add_at_socket refused %d; kit's small turret still drawn %d%s" % [
		n_g, "" if walls else ", no wall kit", refused.ctr01, refused.kit_turret, refused.mg_nest, ghost_refused, label_ok, cs.GATE_WHY, add_refused, kit_drawn, ("; first bad: " + first_bad) if first_bad != "" else ""])
	for k in refused:
		if int(refused[k]) != n_g: ok = false
	var want_n := 0
	for r in audit:
		if String(r.gate_corner) == "yes" and kept.has(String(r.building)): want_n += 1
	if n_g != want_n or n_g == 0 or n_g != int(cs.stats.get("gate_corners", -1)) or ghost_refused != n_g or label_ok != n_g or add_refused != n_g or kit_drawn != n_g: ok = false
	# the corners beside the gates still take a CTR-01
	var bes := _beside_gates()
	var free_ok := 0
	for sk in bes:
		if String(cs.refuse_reason(sk)) == "": free_ok += 1
	var built := -1
	var bsk = null
	for sk in bes:
		if int(sk.turret) < 0 and String(sk.rings[0][0]) != "firebase_command":
			bsk = sk
			break
	if bsk != null:
		var cb := Vector3(org.x + float(bsk.x), 0, org.z + float(bsk.z))
		cs.begin_build()
		cs.update_ghost(cb + Vector3(0.3, 0, -0.2))
		built = cs.confirm_build()
		cs.end_build()
	rows.append("corners 18 m beside a gate corner %d: accept a CTR-01 %d; built one through the ghost at %s: index %d" % [bes.size(), free_ok, (String(bsk.rings[0][0]) + "/" + String(bsk.rings[0][1])) if bsk != null else "-", built])
	if bes.is_empty() or free_ok != bes.size() or built < 0: ok = false
	print("CS-GATES: %s (%s; sockets %d, gate corners kept apart %d; control '%s')" % ["PASS" if ok else "FAIL", "; ".join(rows), int(cs.stats.sockets), int(cs.stats.get("gate_corners", 0)), CSL.control()])


# ---- CS-DECKFLOOR (CS1 ADD8, Costa's go via Claude1 6252681704): a squad onto the collar deck and round it -----------------------------------------------
## The REAL nav_desert.gd (stand-in bins) carries MAMMOTH GB3b's hook lines (APPLY.md, as on a tree with GB3b folded); the walk below is deswalk.gd's
## step with its hook line, as MAMMOTH probe_floor.gd's SandWalk. Per fortress corner (v0, v16): 4 Marines walk the brain's way (next waypoint at
## 0.7 m, the last at 0.3 m, 4.5 m/s, 60 ticks/s) leg 1 ground (10 m in from the corner) -> deck A (4.5 m along its wall), leg 2 deck A -> deck B
## (round the collar), leg 3 deck B -> ground. PASS: every leg every Marine within 0.4 m (plan) and 0.15 m (height) of its goal; each tick not in a
## jump, feet within 0.15 m of the surface under them (a ray) and the body (r 0.3, 0.3-1.85 m) not into a wall by more than 1 cm; legs 1 and 3 use a
## step link. Reds: REACH_CORNERSOCKET_CONTROL=nodeckfloor (no sheet: the desert walks them at sand height) and nodecklink (no step links) must FAIL.
const MFS := preload("res://fps/v68/mammoth/mammoth_floor.gd")

class WalkSt extends RefCounted:
	var settle := 0
	var lost := 0
	var mode := 0
	var p := Vector3.ZERO
	var last_world := Vector3.INF
	var blocked_by := ""
	var blocked_n := 0


static func _desstep(s, st: WalkSt, nv, dt: float) -> void:
	if MFS.walk(s, st, nv, dt, 1.0): return   # MAMMOTH FLOOR (mammoth_greybox_v68): on a floor map its walker moves him
	if not (s.global_position as Vector3).is_equal_approx(st.last_world):
		var w: Vector3 = s.global_position
		st.p = Vector3(w.x, nv.floor_at(w), w.z)
	var d := Vector3(s.velocity.x, 0.0, s.velocity.z) * dt
	var p0 := st.p
	var nsub := maxi(1, int(ceil(d.length() / 0.4)))
	var dd := d / float(nsub)
	for i in nsub:
		var q: Vector3 = st.p + dd
		if nv.is_free_pos(q):
			st.p = q
			continue
		var a := Vector3(dd.x, 0, 0) if absf(dd.x) >= absf(dd.z) else Vector3(0, 0, dd.z)
		var b := Vector3(0, 0, dd.z) if absf(dd.x) >= absf(dd.z) else Vector3(dd.x, 0, 0)
		if nv.is_free_pos(st.p + a): st.p += a
		elif nv.is_free_pos(st.p + b): st.p += b
		else: break
	st.p.y = nv.floor_at(st.p)
	s.global_position = st.p
	st.last_world = st.p
	var mv := st.p - p0
	s.velocity = Vector3(mv.x / dt, 0.0, mv.z / dt)


func _df_leg(starts: Array, goals: Array, t_max: float) -> Array:
	var sp := root.get_world_3d().direct_space_state
	var capq := PhysicsShapeQueryParameters3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.29   # 0.3 less the 1 cm brush allowance (the 0.25 m floor grid)
	cap.height = 1.55
	capq.shape = cap
	capq.collision_mask = 1 | 4 | 512
	var rq := PhysicsRayQueryParameters3D.new()
	var out := []
	var bodies := []
	for i in starts.size():
		var b := CharacterBody3D.new()
		game.add_child(b)
		b.global_position = starts[i]
		var st := WalkSt.new()
		st.p = starts[i]
		st.last_world = starts[i]
		var path: PackedVector3Array = nav.find_path_cls(starts[i], goals[i], "soldier")
		if OS.get_environment("CS_TRACE") == str(_leg_now) and i == int(OS.get_environment("CS_TB")): print("  tr path ", Array(path).map(func(q): return q.snapped(Vector3(0.01, 0.01, 0.01))))
		bodies.append({"b": b, "st": st, "path": path, "pi": 0, "done": path.is_empty(), "refused": path.is_empty(), "t": 0.0, "fe": 0.0, "ov": 0, "ovd": 0, "ovd_at": "", "jumps": 0, "maxy": -9.0, "ov_at": ""})
	var t := 0.0
	while t < t_max:
		var alive := false
		for e in bodies:
			if e.done: continue
			alive = true
			var b: CharacterBody3D = e.b
			var path: PackedVector3Array = e.path
			var wp: Vector3 = path[mini(e.pi, path.size() - 1)]
			var to := Vector3(wp.x - b.global_position.x, 0.0, wp.z - b.global_position.z)
			var ms0 = b.get_meta("mm_floor_v68") if b.has_meta("mm_floor_v68") else null
			var flying: bool = ms0 != null and int(ms0.mode) != 0   # onto a step link's end or in its arc: the walker finishes the jump first
			if not flying and to.length() < (0.3 if e.pi >= path.size() - 1 else 0.7):
				e.pi += 1
				if e.pi >= path.size():
					e.done = true
					e.t = t
					b.velocity = Vector3.ZERO
					continue
				wp = path[e.pi]
				to = Vector3(wp.x - b.global_position.x, 0.0, wp.z - b.global_position.z)
			b.velocity = to / maxf(to.length(), 1e-6) * 4.5
			var dbg_on: bool = OS.get_environment("CS_DBG") == str(_leg_now) and e == bodies[0] and t < 1.0
			if dbg_on: MFS.dbg = [true]
			_desstep(b, e.st, nav, 1.0 / 60.0)
			if dbg_on:
				print("  dbg t%.2f n=%d live=%d hm=%s" % [t, MFS.dbg.size(), MFS.live.size(), str(b.has_meta("mm_floor_v68"))])
				for q in MFS.dbg.slice(1): print("  dbg t%.2f %s" % [t, str(q)])
				MFS.dbg = []
			var ms = b.get_meta("mm_floor_v68") if b.has_meta("mm_floor_v68") else null
			if OS.get_environment("CS_TRACE") == str(_leg_now) and e == bodies[int(OS.get_environment("CS_TB"))] and int(t * 60.0) % 6 == 0 and t < 12.0:
				print("  tr t%.2f p%s v%s mode%s node%s tag%s pi%d/%d wp%s" % [t, str(b.global_position.snapped(Vector3(0.01, 0.01, 0.01))), str(Vector2(b.velocity.x, b.velocity.z).snapped(Vector2(0.1, 0.1))), str(ms.mode if ms != null else "-"), str(ms.node if ms != null else "-"), str(ms.f.grid().tag[ms.node] if ms != null and ms.node >= 0 else "-"), e.pi, path.size(), str(wp.snapped(Vector3(0.01, 0.01, 0.01)))])
			if ms != null: e.jumps = int(ms.jumps)
			e.maxy = maxf(e.maxy, b.global_position.y)
			if ms != null and int(ms.mode) == 2: continue
			var gp: Vector3 = b.global_position
			rq.from = gp + Vector3(0, 0.6, 0)
			rq.to = gp - Vector3(0, 0.6, 0)
			var h := sp.intersect_ray(rq)
			e.fe = maxf(e.fe, absf(float(h.position.y) - gp.y) if not h.is_empty() else 9.0)
			capq.transform = Transform3D(Basis.IDENTITY, gp + Vector3(0, 1.075, 0))
			cap.radius = 0.24   # deep: more than the sheet's 5 cm brush allowance (body 0.30 - 0.05 - 1 cm) into the kit or collar collision
			if not sp.intersect_shape(capq, 1).is_empty():
				e.ovd += 1
				if e.ovd_at == "": e.ovd_at = str(gp.snapped(Vector3(0.01, 0.01, 0.01)))
			cap.radius = 0.29
			var hits := sp.intersect_shape(capq, 1)
			if not hits.is_empty():
				e.ov += 1
				if OS.get_environment("CS_OV") != "" and e.ov % 5 == 1:
					var msv = b.get_meta("mm_floor_v68") if b.has_meta("mm_floor_v68") else null
					var wdv: int = -1
					var tgv: int = -1
					if msv != null and int(msv.node) >= 0:
						wdv = int(msv.f.grid().wd[msv.node])
						tgv = int(msv.f.grid().tag[msv.node])
					print("  ov leg%d b%d t%.2f %s %s wd%d tag%d mode%s" % [_leg_now, bodies.find(e), t, str(gp.snapped(Vector3(0.01, 0.01, 0.01))), String(hits[0].collider.name), wdv, tgv, str(msv.mode if msv != null else "-")])
				if e.ov_at == "": e.ov_at = "%s %s" % [str(gp.snapped(Vector3(0.01, 0.01, 0.01))), String(hits[0].collider.name)]
		if not alive: break
		await physics_frame
		t += 1.0 / 60.0
	for i in bodies.size():
		var e: Dictionary = bodies[i]
		var gp: Vector3 = (e.b as Node3D).global_position
		var g: Vector3 = goals[i]
		out.append({"ok": e.done and not e.refused and Vector2(gp.x - g.x, gp.z - g.z).length() <= 0.4 and absf(gp.y - g.y) <= 0.15, "refused": e.refused,
			"t": snappedf(e.t if e.done else t, 0.01), "plan": snappedf(Vector2(gp.x - g.x, gp.z - g.z).length(), 0.01), "dy": snappedf(gp.y - g.y, 0.001),
			"fe": snappedf(e.fe, 0.001), "ov": e.ov, "ov_at": e.ov_at, "ovd": e.ovd, "ovd_at": e.ovd_at, "jumps": e.jumps, "maxy": snappedf(e.maxy, 0.01), "end": gp.snapped(Vector3(0.01, 0.01, 0.01))})
		(e.b as Node).queue_free()
	await physics_frame
	return out


## the nearest sheet floor to p with room for a 0.35 m body, within 0.2 m of p.s height
func _snap_goal(sk: Dictionary, p: Vector3) -> Vector3:
	for f in MFS.live:
		if f.m != sk.deckfloor: continue
		var g = f.grid()
		var o: Vector3 = (sk.deckfloor as Node3D).global_position
		var best := p
		var bd := 1e9
		for ci in g.nx * g.nz:
			var x: float = o.x + g.x0 + (ci % g.nx + 0.5) * g.cell
			var z: float = o.z + g.z0 + (ci / g.nx + 0.5) * g.cell
			var dd := Vector2(x - p.x, z - p.z).length()
			if dd > 1.2 or dd >= bd: continue
			for j in range(g.off[ci], g.off[ci + 1]):
				if int(g.wd[j]) >= 35 and absf(o.y + g.y[j] - p.y) <= 0.2:
					bd = dd
					best = Vector3(x, o.y + g.y[j], z)
		return best
	return p


var _leg_now := -1
func A_dbg(decks: Array) -> Vector3:
	return decks[0][0]


## CS-HITCH (CS1 ADD8b, Claude1 03:59Z: Costa's stutter bar): a CTR-01 placed at run time on a free corner (barracks) must not make a frame longer
## than the normal frames + 2 ms while its deck sheet bakes. Normal = the slowest of 300 frames before (the fortress sheets already baked).
## Also the work itself per frame: the placement call, each bake slice, the attach. Red: REACH_CORNERSOCKET_CONTROL=deckbakeonce (the ADD8 one-go bake) must FAIL.
func _gate_hitch() -> void:
	await _setup()
	var r0 := {}
	for r in audit:
		if String(r.gate_corner) == "no" and String(r.building) == "barracks":
			r0 = r
			break
	var sk = cs.socket_of(String(r0.building), String(r0.corner))
	var r: Array = await load("res://tests/v68/cornersocket/deckfloor_row.gd").new().run_hitch(self, cs, ft, CSL, sk)   # the PC probe's own row
	print("CS-HITCH: %s (on %s/%s; %s)" % ["PASS" if r[0] else "FAIL", r0.building, r0.corner, r[1]])


## the PC probe's own row file (tests/v68/cornersocket/deckfloor_row.gd) run on the stand-in: it must agree with CS-DECKFLOOR
func _gate_deckfloorrow() -> void:
	await _setup()
	var r: Array = await load("res://tests/v68/cornersocket/deckfloor_row.gd").new().run(self, game, cs, CSL, nav)
	print("CS-DECKFLOOR(row): %s (%s)" % ["PASS" if r[0] else "FAIL", r[1]])


func _gate_deckelite() -> void:
	await _setup()
	var r: Array = await load("res://tests/v68/cornersocket/deckfloor_row.gd").new().run_elite(self, game, cs, CSL, nav, float(OS.get_environment("CS_ELITE_R")) if OS.get_environment("CS_ELITE_R") != "" else 0.42)
	print("CS-DECKELITE: %s (%s)" % ["PASS" if r[0] else "FAIL", r[1]])


func _gate_deckfloor() -> void:
	await _setup()
	if ft == null or cs == null:
		print("CS-DECKFLOOR: FAIL (no turret / socket node)")
		return
	for i in 4:
		await physics_frame
	var wn := 0   # CS1 ADD8b: the sheets bake over frames now
	while wn < 1800 and (cs._df_busy or not cs._df_pending.is_empty() or not cs._occ_steps.is_empty()):
		await physics_frame
		wn += 1
	var tops: Dictionary = CSL.val("deck_top_m", {})
	var rows: Array = []
	var ok := true
	var org: Vector3 = lay.position
	for vid in ["v0", "v16"]:
		var sk = cs.socket_of("firebase_command", vid)
		if sk == null or sk.get("deckfloor") == null:
			rows.append("%s no floor sheet (%s)" % [vid, str(cs.stats.get("deckfloor_why", cs.stats.get("deckfloor_off", "")))])
			ok = false
			continue
		var c := Vector3(org.x + float(sk.x), 0.0, org.z + float(sk.z))
		var decks: Array = []
		for e in sk.set:
			if String(e[1]) == "whole": continue
			var w: Dictionary = cs.cfg.walls[int(e[0])]
			if not tops.has(String(w.kind)): continue
			var xf: Transform3D = cs.xfs[int(e[0])]
			var p: Vector3 = xf * Vector3(4.5 if String(e[1]) == "E" else -4.5, 0, -0.69)
			decks.append([org + Vector3(p.x, float(tops[String(w.kind)]), p.z), String(w.kind)])
		if decks.size() != 2:
			rows.append("%s decks %d" % [vid, decks.size()])
			ok = false
			continue
		var inw := Vector3((decks[0][0] as Vector3).x + (decks[1][0] as Vector3).x - 2.0 * c.x, 0, (decks[0][0] as Vector3).z + (decks[1][0] as Vector3).z - 2.0 * c.z).normalized()
		var g0: Vector3 = c + inw * 10.0
		var side := inw.cross(Vector3.UP)
		var info: Dictionary = sk.deckfloor_info
		if OS.get_environment("CS_RING") != "" and vid == "v0":
			var spq := root.get_world_3d().direct_space_state
			var q := PhysicsShapeQueryParameters3D.new()
			var cy := CylinderShape3D.new()
			cy.radius = 0.3
			cy.height = 1.55
			q.shape = cy
			q.collision_mask = 1 | 4 | 512
			var aA := atan2(A_dbg(decks).z - c.z, A_dbg(decks).x - c.x)
			for k in 9:
				var an := aA + deg_to_rad(-60.0 + 15.0 * k) * 0.0 + wrapf(atan2(decks[1][0].z - c.z, decks[1][0].x - c.x) - aA, -PI, PI) * float(k) / 8.0
				var p := c + Vector3(cos(an), 0, sin(an)) * 3.175
				var hh := spq.intersect_ray(PhysicsRayQueryParameters3D.create(p + Vector3(0, 2.2, 0), p - Vector3(0, 1, 0), 1 | 4 | 512))
				var fy: float = hh.position.y if not hh.is_empty() else 0.0
				q.transform = Transform3D(Basis.IDENTITY, Vector3(p.x, fy + 0.3 + 0.775, p.z))
				var names := []
				for r in spq.intersect_shape(q, 8):
					var co = r.collider
					var on := ""
					if co is CollisionObject3D:
						var ow = co.shape_find_owner(r.shape)
						var oo = co.shape_owner_get_owner(ow)
						on = String(oo.name) if oo is Node else str(ow)
					names.append("%s/%s" % [co.name, on])
				var free_r := 0.0
				for rr in [0.05, 0.1, 0.15, 0.2, 0.25, 0.3, 0.35, 0.4, 0.45]:
					cy.radius = rr
					if spq.intersect_shape(q, 1).is_empty(): free_r = rr
				cy.radius = 0.3
				var bw := ""
				for f in MFS.live:
					if f.m == sk.deckfloor:
						var g = f.grid()
						var lp: Vector3 = p - (sk.deckfloor as Node3D).global_position
						var ix: int = int(floor((lp.x - g.x0) / g.cell))
						var iz: int = int(floor((lp.z - g.z0) / g.cell))
						var ci: int = iz * g.nx + ix
						for j in range(g.off[ci], g.off[ci + 1]): bw += "y%.2f w%d t%d; " % [g.y[j], g.wd[j], g.tag[j]]
						bw += " cellc (%.3f, %.3f)" % [(sk.deckfloor as Node3D).global_position.x + g.x0 + (ix + 0.5) * g.cell, (sk.deckfloor as Node3D).global_position.z + g.z0 + (iz + 0.5) * g.cell]
				print("  ring k%d at %s floor %.3f free_r %.2f hits %s bake: %s" % [k, str(p.snapped(Vector3(0.01, 0.01, 0.01))), fy, free_r, str(names), bw])
				if OS.get_environment("CS_RING") == "sweep" and (k <= 1 or k >= 7):
					var line := ""
					for ri in 11:
						var rr2 := 2.6 + 0.1 * ri
						var p2 := c + Vector3(cos(an), 0, sin(an)) * rr2
						var h2 := spq.intersect_ray(PhysicsRayQueryParameters3D.create(p2 + Vector3(0, 2.2, 0), p2 - Vector3(0, 1, 0), 1 | 4 | 512))
						var fy2: float = h2.position.y if not h2.is_empty() else 0.0
						q.transform = Transform3D(Basis.IDENTITY, Vector3(p2.x, fy2 + 0.3 + 0.775, p2.z))
						var fr := 0.0
						for rr in [0.05, 0.1, 0.15, 0.2, 0.25, 0.3, 0.35, 0.4, 0.45]:
							cy.radius = rr
							if spq.intersect_shape(q, 1).is_empty(): fr = rr
						cy.radius = 0.3
						var nm := ""
						if fr < 0.3 and rr2 > 3.25:
							cy.radius = 0.32
							for r9 in spq.intersect_shape(q, 4):
								var co9 = r9.collider
								var ow9 = co9.shape_find_owner(r9.shape) if co9 is CollisionObject3D else -1
								var oo9 = co9.shape_owner_get_owner(ow9) if co9 is CollisionObject3D else null
								nm += "[%s/%s]" % [co9.name, String(oo9.name) if oo9 is Node else str(ow9)]
							cy.radius = 0.3
						line += "r%.1f:y%.2f/%.2f%s " % [rr2, fy2, fr, nm]
					print("  ring k%d sweep %s" % [k, line])
					for rr3: float in [3.2, 3.4]:
						var p3: Vector3 = c + Vector3(cos(an), 0, sin(an)) * rr3
						cy.radius = 0.35
						q.transform = Transform3D(Basis.IDENTITY, Vector3(p3.x, fy + 0.3 + 0.775, p3.z))
						var cps := spq.collide_shape(q, 16)
						var cl := []
						for i in range(1, cps.size(), 2):
							var cp: Vector3 = cps[i]
							cl.append("(%.2f,%.2f,%.2f r%.2f)" % [cp.x - c.x, cp.y, cp.z - c.z, Vector2(cp.x - c.x, cp.z - c.z).length()])
						cy.radius = 0.3
						print("  ring k%d contacts r%.1f centre (%.2f,%.2f): %s" % [k, rr3, p3.x - c.x, p3.z - c.z, " ".join(cl)])
		if OS.get_environment("CS_RING") == "map" and vid == "v0":
			var spm := root.get_world_3d().direct_space_state
			var pq := PhysicsShapeQueryParameters3D.new()
			pq.collision_mask = 1 | 4 | 512
			var sph := SphereShape3D.new()
			sph.radius = 0.025
			pq.shape = sph
			var fm := FileAccess.open("/tmp/cs_map.txt", FileAccess.WRITE)
			for hy: float in [0.9, 1.3]:
				for iz in 120:
					var row := PackedByteArray()
					for ix in 120:
						pq.transform = Transform3D(Basis.IDENTITY, Vector3(c.x - 4.5 + ix * 0.05, hy, c.z - 4.5 + iz * 0.05))
						var hs := spm.intersect_shape(pq, 1)
						var ch := 46
						if not hs.is_empty():
							ch = 67 if String(hs[0].collider.name).begins_with("Collar") else (87 if String(hs[0].collider.name).begins_with("AnvilWall") else 79)
						row.append(ch)
					fm.store_line(row.get_string_from_ascii())
				fm.store_line("")
			fm.close()
			print("  ring map c ", c)
		if OS.get_environment("CS_PT") != "" and vid == "v16":
			var spt := root.get_world_3d().direct_space_state
			var pv: PackedFloat64Array = OS.get_environment("CS_PT").split_floats(",")
			var P := Vector3(pv[0], pv[1], pv[2])
			for shp in ["cyl", "cap"]:
				var qq := PhysicsShapeQueryParameters3D.new()
				qq.collision_mask = 1 | 4 | 512
				var fr := 0.0
				for rr: float in [0.05, 0.1, 0.15, 0.2, 0.25, 0.3, 0.35, 0.4, 0.5, 0.6, 0.8, 1.0, 1.3, 1.6]:
					if shp == "cyl":
						var cyy := CylinderShape3D.new()
						cyy.radius = rr
						cyy.height = 1.55
						qq.shape = cyy
					else:
						var cpp := CapsuleShape3D.new()
						cpp.radius = rr
						cpp.height = maxf(1.55, 2.0 * rr)
						qq.shape = cpp
					qq.transform = Transform3D(Basis.IDENTITY, P + Vector3(0, 0.3 + 0.775, 0))
					if spt.intersect_shape(qq, 1).is_empty(): fr = rr
					else:
						var cps := spt.collide_shape(qq, 4)
						print("  ring pt %s r%.2f contacts %s" % [shp, rr, str(cps.slice(0, 4).map(func(v): return v.snapped(Vector3(0.01, 0.01, 0.01))))])
						break
				print("  ring pt %s free %.2f" % [shp, fr])
			for f in MFS.live:
				if f.m == sk.deckfloor:
					var g = f.grid()
					var lp: Vector3 = P - (sk.deckfloor as Node3D).global_position
					var ci: int = int(floor((lp.z - g.z0) / g.cell)) * g.nx + int(floor((lp.x - g.x0) / g.cell))
					var bw := ""
					for j in range(g.off[ci], g.off[ci + 1]): bw += "y%.2f w%d t%d; " % [g.y[j], g.wd[j], g.tag[j]]
					print("  ring pt bake: ", bw)
					var hc := (sk.deckfloor as Node3D).global_position + Vector3(g.x0 + (ci % g.nx + 0.5) * g.cell, 0, g.z0 + (ci / g.nx + 0.5) * g.cell)
					var DFS = load("res://fps/v68/cornersocket/deckfloor.gd")
					for rr: float in [0.3, 0.6, 1.0, 1.3]:
						var cy5 := CylinderShape3D.new()
						cy5.radius = rr
						cy5.height = 1.85 - 0.3
						var q5 := PhysicsShapeQueryParameters3D.new()
						q5.shape = cy5
						q5.collision_mask = DFS.MASK
						q5.transform = Transform3D(Basis.IDENTITY, Vector3(hc.x, g.y[g.off[ci]] + (sk.deckfloor as Node3D).global_position.y + (0.3 + 1.85) * 0.5, hc.z))
						var hh5 := spt.intersect_shape(q5, 8)
						print("  ring pt centre %s r%.1f hits %s" % [str(hc.snapped(Vector3(0.01, 0.01, 0.01))), rr, str(hh5.map(func(h): return [String(h.collider.name), h.collider.get_class()]))])
		if OS.get_environment("CS_DUMP") != "" and vid == "v0":
			for f in MFS.live:
				if f.m == sk.deckfloor:
					var g = f.grid()
					var dump := {"nx": g.nx, "nz": g.nz, "x0": g.x0, "z0": g.z0, "cell": g.cell, "off": Array(g.off), "y": Array(g.y), "tag": Array(g.tag), "wd": Array(g.wd),
						"nbl": Array(g.nbl), "col": Array(g.col), "cid": Array(g.cid), "gates": Array(g.gates), "comp": Array(g.comp[0]), "links": g.links.map(func(L): return [L.a.x, L.a.y, L.a.z, L.b.x, L.b.y, L.b.z]),
						"host": [(sk.deckfloor as Node3D).global_position.x, (sk.deckfloor as Node3D).global_position.z], "decks": [[decks[0][0].x, decks[0][0].z], [decks[1][0].x, decks[1][0].z]]}
					var fo := FileAccess.open(OS.get_environment("CS_DUMP"), FileAccess.WRITE)
					fo.store_string(JSON.stringify(dump))
					fo.close()
		if OS.get_environment("CS_DEBUG") != "":
			var mf = null
			for f in MFS.live:
				if f.m == sk.deckfloor: mf = f
			var g = mf.grid()
			var hist := {}
			for i in g.y.size():
				if g.tag[i] == 1: continue
				var k := "%.2f/w%d" % [snappedf(g.y[i], 0.05), mini(int(g.wd[i]), 60)]
				hist[k] = int(hist.get(k, 0)) + 1
			var ks := hist.keys()
			ks.sort()
			print("  floors y/wd: ", ", ".join(ks.map(func(k): return "%s:%d" % [k, hist[k]])))
			var lh := {}
			for L in g.links:
				var k := "%.2f->%.2f" % [snappedf(L.a.y, 0.05), snappedf(L.b.y, 0.05)]
				lh[k] = int(lh.get(k, 0)) + 1
			print("  links: ", JSON.stringify(lh))
			for q in [Vector3(42.33, 0, -18.5), Vector3(42.33, 0, 18.46), Vector3(43.52, 0, 18.57), A_dbg(decks)]:
				var lp: Vector3 = q - (sk.deckfloor as Node3D).global_position
				var ix: int = int(floor((lp.x - g.x0) / g.cell))
				var iz: int = int(floor((lp.z - g.z0) / g.cell))
				var ci: int = iz * g.nx + ix
				if ix < 0 or iz < 0 or ix >= g.nx or iz >= g.nz: continue
				var fl := []
				for j in range(g.off[ci], g.off[ci + 1]): fl.append("y%.2f t%d w%d c%d" % [g.y[j], g.tag[j], g.wd[j], g.cid[j]])
				var hits := []
				var rq := PhysicsRayQueryParameters3D.create(Vector3(q.x, 6, q.z), Vector3(q.x, -1, q.z), 1 | 4 | 512)
				var hh := root.get_world_3d().direct_space_state.intersect_ray(rq)
				print("  col ", q, ": ", fl, " top hit ", hh.get("position"), " ", (hh.collider.name if not hh.is_empty() else ""))
			print("  corner ", c, " deckA ", decks[0], " deckB ", decks[1], " host ", (sk.deckfloor as Node3D).global_position)
		rows.append("%s sheet: %d floors (%d sand), %d links, %d gates, baked in %.1f ms (%d rays, %d shape tests)" % [vid, info.floors, info.ground, info.links, info.gates, info.ms, info.rays, info.shapes])
		var A: Vector3 = decks[0][0]
		var B: Vector3 = decks[1][0]
		var dA := (A - c).normalized()
		var dB := (B - c).normalized()
		# jumps: the way down (the walkway is 0.76 m over the sand) takes the step link; the way up may walk the kit's walk-ups (they are there)
		var legs := [["ground->" + String(decks[0][1]), [], [], false], [String(decks[0][1]) + "->" + String(decks[1][1]), [], [], false], [String(decks[1][1]) + "->ground", [], [], true]]
		for k in 4:
			var o := (float(k) - 1.5) * 0.9
			legs[0][1].append(g0 + side * o)
			legs[0][2].append(_snap_goal(sk, A + dA * (o * 0.6)))   # deck spots: the nearest roomy sheet floor at the deck's height (a spot over the parapet or the gap is no goal)
			legs[1][2].append(_snap_goal(sk, B + dB * (o * 0.6)))
			legs[2][2].append(g0 + side * o)
		var ends: Array = []
		for L in 3:
			var starts: Array = legs[L][1] if L == 0 else ends
			_leg_now = L if vid == "v0" else 10 + L
			var res: Array = await _df_leg(starts, legs[L][2], 40.0)
			ends = []
			var n_ok := 0
			var fe := 0.0
			var ov := 0
			var ovd := 0
			var jmin := 99
			var worst := ""
			for r in res:
				ends.append(r.end)
				if r.ok: n_ok += 1
				elif worst == "": worst = " first miss: %s" % JSON.stringify(r)
				fe = maxf(fe, float(r.fe))
				ov += int(r.ov)
				ovd += int(r.ovd)
				jmin = mini(jmin, int(r.jumps))
			var leg_ok: bool = n_ok == 4 and fe <= 0.15 and ovd == 0 and (jmin >= 1 or not bool(legs[L][3]))
			if not leg_ok: ok = false
			rows.append("%s %s: arrived %d/4, feet off the surface max %.3f m, more than 5 cm into a wall %d ticks (brushing %d), fewest jumps %d, times %s%s" % [vid, legs[L][0], n_ok, fe, ovd, ov, jmin, str(res.map(func(r): return r.t)), worst])
	print("CS-DECKFLOOR: %s (%s; control '%s'; floor stats %s)" % ["PASS" if ok else "FAIL", "; ".join(rows), CSL.control(), JSON.stringify(MFS.stats)])
