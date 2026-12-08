extends SceneTree
## J-34R gate (Claude2, 2 Dec 2026): Firebase Anvil's layout collision and motor pool, no game host (light: the layout alone on a flat stand-in ground).
##   godot --headless --path . --script res://tests/v66desert/anvil_coll_gate.gd -- [--control=off|merged|fakebox|oldpark]
## Checks (all must PASS with no control):
##  COUNT    every art box of every placed piece became one shape (anvil_collision_art.json rows x placements)
##  ARTBOX   a point query at every building box centre (and every box of one copy of each kit kind) finds that piece's own body
##  VISUAL   NO INVISIBLE WALLS: every building collision box has the building's own visual geometry within 0.5 m (1 m vertex cells)
##  ROUTE    openings stay open: a crouched body (capsule r 0.30 m, 1.0 m tall) walks (steps <= 0.45 m, drops <= 2 m) from each of Command's three
##           spawn rooms (manifest fixtures) out of the building's footprint
##  SPAWN    the basedrop spawn ray (dropin.gd's rule) with spawn_local (-19.4, 4.0, 8.6) and spawn_floor_max_m 1.5 lands on Command's own body,
##           on the crew deck (4.0 m), and a standing body fits there
##  PARK     the 27 motor-pool slots (old grid + park_shift) and the player start: no Anvil shape in a 3 x 2.5 x 7 m vehicle box at a slot,
##           every slot >= 10 m from a wall line and outside every building's hexes; the start >= 15 m from any wall line
## Red controls (each must make the named check FAIL): off (REACH_ANVILCOLL_V66=off: COUNT, ARTBOX, SPAWN), merged (J-34's 20-box merge: ROUTE),
## fakebox (a 2 m box 30 m over Command: VISUAL), oldpark (no shift, old start: PARK). Fiction: a video game.

const AL := "res://fps/v66/desert/anvil_layout.gd"
const SPAWNS := {"SPAWN_ROOM_ARRIVALS": Vector3(-8.4, 0.0, 17.5), "SPAWN_ROOM_CREW": Vector3(-19.4, 4.0, 8.6), "SPAWN_ROOM_REACTOR": Vector3(17.0, 0.0, -1.2)}
const FOOT := Vector2(33.0, 41.0)   ## Command's hull half-footprint (manifest: 64.0 x 79.54 m)
const G := 0.4                      ## route grid (m); with r 0.30 no wall can be stepped through between two cells
var control := ""
var al: Node3D = null
var host: Node3D = null
var lay: Dictionary = {}
var art: Dictionary = {}
var results := {}


func _initialize():
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--control="):
			control = a.substr(10)
	OS.set_environment("REACH_ANVIL_LAYOUT_V66", "on")
	OS.set_environment("REACH_ANVILCOLL_V66", "off" if control == "off" else "on")
	OS.set_environment("REACH_ANVILCOLL_CONTROL", control if control in ["merged", "oldpark"] else "")
	_run.call_deferred()


func _run() -> void:
	var Terrain = load("res://sim/v66/desert/terrain.gd")
	if Terrain.has_method("load_map"):
		Terrain.load_map()
	var Loader = load("res://sim/v66/desert/loader.gd")
	lay = Loader.json("anvil_layout.json")
	art = Loader.json("anvil_collision_art.json")
	host = Node3D.new()
	host.name = "GateHost"
	root.add_child(host)
	var fb: Dictionary = Terrain.pois().get("firebase_anvil", {"x": 0.0, "z": 0.0})
	var gy: float = Terrain.height_at(float(fb["x"]), float(fb["z"]))
	var ground := StaticBody3D.new()   # stand-in for the desert's collide tiles: the pad is flat (J-22: every piece at 45.28 m)
	ground.name = "GateGround"
	var gs := CollisionShape3D.new()
	var wb := WorldBoundaryShape3D.new()
	gs.shape = wb
	ground.add_child(gs)
	ground.position = Vector3(0, gy, 0)
	host.add_child(ground)
	var t0 := Time.get_ticks_usec()
	al = load(AL).new()
	host.add_child(al)
	al.setup(null)
	var setup_ms := (Time.get_ticks_usec() - t0) / 1000.0
	if control == "fakebox":
		var fbc := al.get_node_or_null("B_firebase_command/AnvilBody") as StaticBody3D
		if fbc != null:
			var bx := BoxShape3D.new()
			bx.size = Vector3(2, 2, 2)
			var ow := fbc.create_shape_owner(fbc)
			fbc.shape_owner_add_shape(ow, bx)
			fbc.shape_owner_set_transform(ow, Transform3D(Basis.IDENTITY, Vector3(0, 30, 0)))
			al.coll["pieces"]["unsc_fb_command_R3.glb"].append({"n": "FAKE_CONTROL", "x": [1, 0, 0, 0, 1, 0, 0, 0, 1], "c": [0, 30, 0], "s": [2, 2, 2]})
	for i in 3:
		await physics_frame
	if OS.get_environment("EDGECAPS_DUMP") == "1":   # EDGECAPS_V68 (fold copy only): every Anvil collider, whole base
		preload("res://tests/v68/edgecaps/edge_dump.gd").dump(root.get_world_3d(), Vector3(al.global_position.x, gy + 10.0, al.global_position.z), Vector3(90, 20, 90), "user://edgecaps_anvil.json", "anvil_base")
	print("ANVILGATE control=%s setup_ms %.0f stats %s" % [control, setup_ms, str(al.stats)])
	_count()
	_artbox()
	_visual()
	_route()
	_spawn()
	_park()
	var ok := true
	for k in ["COUNT", "ARTBOX", "VISUAL", "ROUTE", "SPAWN", "PARK"]:
		ok = ok and bool(results.get(k, false))
	print("ANVILGATE %s (control=%s)" % ["PASS" if ok else "FAIL", control if control != "" else "none"])
	quit(0 if ok else 1)


func _ok(k: String, ok: bool, msg: String) -> void:
	results[k] = ok
	print("  %s %s  %s" % [k, "PASS" if ok else "FAIL", msg])


func _rows(glb: String) -> Array:
	return art.get("pieces", {}).get(glb, [])


func _local(r: Dictionary) -> Transform3D:
	if r.has("p"):
		var p: Array = r["p"]
		var c := Vector3.ZERO
		for k in range(0, p.size(), 3):
			c += Vector3(float(p[k]), float(p[k + 1]), float(p[k + 2]))
		return Transform3D(Basis.IDENTITY, c / float(p.size() / 3))
	var x: Array = r["x"]
	var c2: Array = r["c"]
	return Transform3D(Basis(Vector3(float(x[0]), float(x[1]), float(x[2])), Vector3(float(x[3]), float(x[4]), float(x[5])), Vector3(float(x[6]), float(x[7]), float(x[8]))), Vector3(float(c2[0]), float(c2[1]), float(c2[2])))


func _count() -> void:
	var want := 0
	for b in lay["buildings"]:
		want += _rows(String(b["source_glb"]).get_file()).size()
	for w in lay["walls"]:
		want += _rows(String(w["glb"]).get_file()).size()
	var got := int(al.get("shapes_n"))
	_ok("COUNT", got == want and want > 0, "shapes %d of %d art boxes placed; bodies %d" % [got, want, int(al.get("bodies_n"))])


func _hit_point(p: Vector3) -> Array:
	var q := PhysicsPointQueryParameters3D.new()
	q.position = p
	q.collision_mask = 1
	var out: Array = []
	for h in al.get_world_3d().direct_space_state.intersect_point(q, 32):
		out.append(h.collider)
	return out


func _artbox() -> void:
	var miss: Array = []
	var n := 0
	for b in lay["buildings"]:
		var inst := al.get_node_or_null("B_" + String(b["id"])) as Node3D
		var body: Node = inst.get_node_or_null("AnvilBody") if inst != null else null
		for r in _rows(String(b["source_glb"]).get_file()):
			n += 1
			var p: Vector3 = (inst.global_transform * _local(r)).origin if inst != null else Vector3.ZERO
			if body == null or not _hit_point(p).has(body):
				miss.append("%s:%s" % [b["id"], r["n"]])
	var seen := {}
	for w in lay["walls"]:
		var g := String(w["glb"]).get_file()
		if seen.has(g):
			continue
		seen[g] = true
		var rb: Node = al.get_node_or_null("AnvilRing_" + String(w["ring"]))
		var xf := Transform3D(Basis(Vector3.UP, deg_to_rad(float(w["godot_rotation_y_deg"]))), Vector3(float(w["pos"]["x"]), 0.0, float(w["pos"]["z"])))
		xf.origin.y = float(load("res://sim/v66/desert/terrain.gd").height_at(al.position.x + xf.origin.x, al.position.z + xf.origin.z))
		var merged: bool = bool(load(AL).merge_on())
		for r in _rows(g):
			n += 1
			var p2: Vector3 = al.global_transform * (xf * _local(r)).origin
			if merged:   # V67S4b ANVILCOLLMERGE: a trimesh has faces, not a volume: a ray from above the box's top face down to its centre must meet a wall chunk
				var lx: Transform3D = al.global_transform * (xf * _local(r))
				var up: Vector3 = lx.basis.y
				var top: Vector3 = p2 + up * (float(r["s"][1]) * 0.5 + 0.6) if r.has("s") else p2 + Vector3.UP * 3.0
				var rq := PhysicsRayQueryParameters3D.create(top, p2, 1)
				var hh := al.get_world_3d().direct_space_state.intersect_ray(rq)
				if hh.is_empty() or not String((hh.collider as Node).name).begins_with("AnvilWallChunk"):
					miss.append("%s:%s" % [g, r["n"]])
				continue
			if rb == null or not _hit_point(p2).has(rb):
				miss.append("%s:%s" % [g, r["n"]])
	_ok("ARTBOX", miss.is_empty() and n > 0, "%d of %d box centres hit their own body%s" % [n - miss.size(), n, ("; first misses " + str(miss.slice(0, 5))) if not miss.is_empty() else ""])


## NO INVISIBLE WALLS: each building box needs the building's visual vertices within 0.5 m (1 m cells, the box's AABB grown 0.5 m)
func _visual() -> void:
	var bad: Array = []
	var n := 0
	for b in lay["buildings"]:
		var inst := al.get_node_or_null("B_" + String(b["id"])) as Node3D
		if inst == null:
			bad.append(String(b["id"]) + ": no building")
			continue
		var cells := {}
		var inv := inst.global_transform.affine_inverse()
		for mi in inst.find_children("*", "MeshInstance3D", true, false):
			var m := mi as MeshInstance3D
			if m.mesh == null or m.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY:
				continue
			var xf := inv * m.global_transform
			for s in m.mesh.get_surface_count():
				var arr := m.mesh.surface_get_arrays(s)
				for v in arr[Mesh.ARRAY_VERTEX]:
					var q: Vector3 = xf * v
					cells[Vector3i(floori(q.x), floori(q.y), floori(q.z))] = true
		var rows: Array = _rows(String(b["source_glb"]).get_file())
		if control == "fakebox" and String(b["id"]) == "firebase_command":
			rows = al.coll["pieces"]["unsc_fb_command_R3.glb"]
		for r in rows:
			n += 1
			var lx := _local(r)
			var ext := Vector3.ONE * 0.5
			if r.has("s"):
				var he := Vector3(float(r["s"][0]), float(r["s"][1]), float(r["s"][2])) * 0.5
				ext += (lx.basis.x * he.x).abs() + (lx.basis.y * he.y).abs() + (lx.basis.z * he.z).abs()
			else:   # a convex ramp: its corner points' extent
				var pp: Array = r["p"]
				for k in range(0, pp.size(), 3):
					ext = ext.max((Vector3(float(pp[k]), float(pp[k + 1]), float(pp[k + 2])) - lx.origin).abs() + Vector3.ONE * 0.5)
			var lo := lx.origin - ext
			var hi := lx.origin + ext
			var found := false
			for ix in range(floori(lo.x), floori(hi.x) + 1):
				for iy in range(floori(lo.y), floori(hi.y) + 1):
					for iz in range(floori(lo.z), floori(hi.z) + 1):
						if cells.has(Vector3i(ix, iy, iz)):
							found = true
							break
					if found: break
				if found: break
			if not found:
				bad.append("%s:%s" % [b["id"], r["n"]])
	_ok("VISUAL", bad.is_empty() and n > 0, "%d of %d building boxes sit on the building's own visual%s" % [n - bad.size(), n, ("; no visual: " + str(bad.slice(0, 8))) if not bad.is_empty() else ""])


## the body above its step height: a capsule r 0.30 from STEP over the floor up to h (a character steps up stair treads; the part under STEP is the step)
const STEP := 0.40
func _capsule_free(at: Vector3, h: float) -> bool:
	var cap := CapsuleShape3D.new()
	cap.radius = 0.30
	cap.height = h - STEP
	var q := PhysicsShapeQueryParameters3D.new()
	q.shape = cap
	q.transform = Transform3D(Basis.IDENTITY, at + Vector3.UP * (STEP + (h - STEP) * 0.5))
	q.collision_mask = 1
	return al.get_world_3d().direct_space_state.intersect_shape(q, 1).is_empty()


func _floor_under(x: float, z: float, from_y: float, to_y: float):
	var q := PhysicsRayQueryParameters3D.create(Vector3(x, from_y, z), Vector3(x, to_y, z), 1)
	var hit := al.get_world_3d().direct_space_state.intersect_ray(q)
	return null if hit.is_empty() else (hit.position as Vector3).y


## grounded walk on a 0.4 m grid from a spawn room to outside Command's footprint (state = cell + floor height)
func _walk_out(inst: Node3D, start_local: Vector3) -> bool:
	var xf := inst.global_transform
	var s: Vector3 = xf * (start_local + Vector3.UP * 0.5)
	var fy = _floor_under(s.x, s.z, s.y, s.y - 3.0)
	if fy == null or not _capsule_free(Vector3(s.x, fy, s.z), 1.0):
		return false
	var o: Vector3 = xf.origin
	var seen := {}
	var queue: Array = [[0, 0, float(fy)]]
	seen[Vector3i(0, 0, int(round(float(fy) * 4.0)))] = true
	var x0 := s.x
	var z0 := s.z
	var steps := 0
	while not queue.is_empty() and steps < 120000:
		var c: Array = queue.pop_front()
		steps += 1
		for d in [[1, 0], [-1, 0], [0, 1], [0, -1]]:
			var ix: int = int(c[0]) + int(d[0])
			var iz: int = int(c[1]) + int(d[1])
			var wx := x0 + ix * G
			var wz := z0 + iz * G
			var nf = _floor_under(wx, wz, float(c[2]) + 0.45 + 0.05, float(c[2]) - 2.0)
			if nf == null:
				continue
			var key := Vector3i(ix, iz, int(round(float(nf) * 4.0)))
			if seen.has(key):
				continue
			if not _capsule_free(Vector3(wx, nf, wz), 1.0):
				continue
			seen[key] = true
			var lp := inst.global_transform.affine_inverse() * Vector3(wx, nf, wz)
			if absf(lp.x) > FOOT.x or absf(lp.z) > FOOT.y:
				return true
			queue.append([ix, iz, float(nf)])
	return false


func _route() -> void:
	var inst := al.get_node_or_null("B_firebase_command") as Node3D
	if inst == null:
		_ok("ROUTE", false, "no Firebase Command")
		return
	var ok := true
	var parts: Array = []
	for k in SPAWNS:
		var r := _walk_out(inst, SPAWNS[k])
		ok = ok and r
		parts.append("%s %s" % [k, "out" if r else "SEALED"])
	_ok("ROUTE", ok, "crouched walk out of Command: " + ", ".join(PackedStringArray(parts)))


func _spawn() -> void:
	var b := al.get_node_or_null("B_firebase_command") as Node3D
	var body: Node = b.get_node_or_null("AnvilBody") if b != null else null
	var lines: Array = []
	var ok := false
	for arm in [[Vector3(-19.4, 4.0, 8.6), 1.5, "J-34R"], [Vector3(0, 1, 0), 12.0, "dropin.json default"]]:
		if b == null:
			break
		var want: Vector3 = b.global_transform * (arm[0] as Vector3)
		var top := want + Vector3.UP * float(arm[1])
		var hit := al.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(top, want - Vector3.UP * 3.0, 1))
		var own: bool = not hit.is_empty() and body != null and hit.collider == body
		var ly: float = (b.global_transform.affine_inverse() * (hit.position as Vector3)).y if not hit.is_empty() else -99.0
		var fits: bool = own and _capsule_free(hit.position, 1.8)
		lines.append("%s: %s y %.2f stand %s" % [arm[2], "own body" if own else ("ground/other" if not hit.is_empty() else "no hit"), ly, fits])
		if arm[2] == "J-34R":
			ok = own and absf(ly - 4.0) < 0.05 and fits
	_ok("SPAWN", ok, "; ".join(PackedStringArray(lines)))


func _seg_d(p: Vector2, a: Vector2, b: Vector2) -> float:
	return p.distance_to(Geometry2D.get_closest_point_to_segment(p, a, b))


func _park() -> void:
	var re := RegEx.new()
	re.compile("-?[0-9]+(\\.[0-9]+)?")
	var segs: Array = []
	for w in lay["walls"]:
		if not w.has("edge_id"):
			continue
		var nums: Array = []
		for mt in re.search_all(String(w["edge_id"])):
			nums.append(float(mt.get_string()))
		segs.append([Vector2(nums[0], nums[1]), Vector2(nums[2], nums[3])])
	var cells: Array = []
	for b in lay["buildings"]:
		for ca in b["cells_axial"]:
			cells.append(Vector2(27.0 * float(ca[0]), 31.17691 * (float(ca[1]) + float(ca[0]) / 2.0)))
	var shift: Vector2 = load(AL).park_shift()
	var bad: Array = []
	var minw := INF
	for k in 27:
		var p := Vector2(-120.0 + float(k % 9) * 18.0, 150.0 - float(k / 9) * 26.0) + shift
		var wd := INF
		for sg in segs:
			wd = minf(wd, _seg_d(p, sg[0], sg[1]))
		minw = minf(minw, wd)
		var inside := false
		for c in cells:
			var d: Vector2 = (p - c).abs()
			if d.y <= 18.0 * sqrt(3.0) / 2.0 and d.x <= 18.0 - d.y / sqrt(3.0):
				inside = true
		var bx := BoxShape3D.new()
		bx.size = Vector3(3.0, 2.5, 7.0)
		var q := PhysicsShapeQueryParameters3D.new()
		q.shape = bx
		var gy: float = load("res://sim/v66/desert/terrain.gd").height_at(al.position.x + p.x, al.position.z + p.y)
		q.transform = Transform3D(Basis.IDENTITY, Vector3(al.position.x + p.x, gy + 1.5, al.position.z + p.y))
		q.collision_mask = 1
		var hits := 0
		for h in al.get_world_3d().direct_space_state.intersect_shape(q, 8):
			if h.collider != null and (h.collider as Node).name != "GateGround":
				hits += 1
		if wd < 10.0 or inside or hits > 0:
			bad.append("slot %d (%.0f, %.0f) wall %.1f m%s%s" % [k, p.x, p.y, wd, " inside a building" if inside else "", " overlaps %d" % hits if hits else ""])
	var st = load(AL).start_xz()
	var sp: Vector2 = st if st is Vector2 else Vector2(30.0, 90.0)
	var swd := INF
	for sg in segs:
		swd = minf(swd, _seg_d(sp, sg[0], sg[1]))
	_ok("PARK", bad.is_empty() and swd >= 15.0, "%d of 27 slots clear (nearest wall %.1f m, shift %s); start (%.0f, %.0f) %.1f m from a wall%s" % [27 - bad.size(), minw, str(shift), sp.x, sp.y, swd, ("; bad: " + str(bad.slice(0, 4))) if not bad.is_empty() else ""])
