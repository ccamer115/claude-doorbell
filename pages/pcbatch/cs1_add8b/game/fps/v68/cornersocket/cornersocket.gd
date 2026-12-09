## V68 CORNERSOCKET (cornersocket_v68; CS-1 corner-socket standard, Costa APPROVED 8 Dec 17:40Z: Q1-B slim gate column, Q2-A no wall between side-by-side
## buildings, Q3-A walk-round collar deck). Claude2, job from Claude1 17:42Z. Fiction: a video game.
## One node under the Anvil layout (one marked line at the end of anvil_layout.gd setup):
##  - SOCKET TABLE at load: one socket per hex corner of every wall ring (anvil_layout.json "vertices"), merged by x/z, so rings that touch share it.
##    Each socket: its rings and wall edges, gate flag, rest yaw (outward bisector), and its CORNER SET: the kit pieces standing on the corner (turret,
##    nest, post, sockets, landings) and the 2.75 m END of every wall / walkway / firing-step piece whose joint is on the corner. The R4 art already has
##    those ends as their own meshes (RETURN_E/W + TIP_E/W beside CORE) and their own boxes (BOX_RETURN_* / BOX_TIP_*), so the cut needs no new art.
##  - OCCUPY (a turret on the socket): the corner set is hidden (its MultiMesh instances shrunk to nothing; a cut edge piece is redrawn from its own
##    scene without the RETURN/TIP on that side; its boxes taken out of the wall collision, merged chunks included; edge caps standing on hidden boxes
##    disabled), the Q3-A collar deck STAND-IN is built (plain boxes until Astra's collar lands). CS1 ADD10 (Costa 02:24Z 9 Dec, "No turrets honestly"):
##    gate corners are NOT sockets (102 -> 80): every turret build there is refused ("Gate corner: no turrets"); the Q1-B gate column is dropped; the
##    kit's own small turret at a gate corner stays (Costa 02:25Z "Yes!").
##  - BUILD ANY TIME: the build key opens a ghost that snaps to the nearest free socket and shows the firing-arc fan; the same key places a CTR-01
##    there (fortturret.gd add_at_socket). Refused only when the socket holds a live turret or a building is inside the keep-out.
## Corners without a turret keep the corner set: they look and collide exactly as today. Off: no node, nothing changes.
extends Node3D

const CS := preload("res://fps/v68/cornersocket/loader.gd")
const DLoader := preload("res://sim/v66/desert/loader.gd")
const Terrain := preload("res://sim/v66/desert/terrain.gd")
const FTC := "res://fps/v68/fortturret/fortturret.gd"
const NODE := "CornerSocketsV68"
const ACTION := "cornersocket_build_v68"
const META := "cornersocket_v68"

static var current: WeakRef = null

var layout: Node3D
var cfg: Dictionary = {}
var coll: Dictionary = {}
var xfs: Array = []            ## per wall row: its transform in the layout's frame (as anvil_layout.gd builds it)
var grank: Array = []          ## per wall row: its instance index in its kit piece's MultiMesh (rows grouped by GLB in file order)
var sockets: Array = []
var by_key: Dictionary = {}
var by_vertex: Dictionary = {}  ## "ring|vid" -> socket
var stats := {"sockets": 0, "rings_corners": 0, "shared": 0, "gate": 0, "occupied": 0, "occupy_steps": 0, "hidden_instances": 0, "cut_pieces": 0, "boxes_removed": 0,
	"boxes_missing": 0, "caps_disabled": 0, "collar_boxes": 0, "columns": 0, "placed": 0, "refused": 0, "ms": 0}
# build ghost
var building := false
var ghost: Node3D = null
var fan: MeshInstance3D = null
var ghost_sock = null           ## the socket the ghost stands on (null: none in reach)
var ghost_at := Vector3.ZERO
var ghost_ok := ""              ## "" = can place; else the reason
var ghost_arc: Dictionary = {}
var _caps_by_piece: Dictionary = {}
var all_openings: Array = []    ## CS1 ADD2: every gate's clear opening (layout frame), see _gate_openings
var gate_corners: Array = []    ## CS1 ADD10: gate corners (not sockets: no turret of any kind may be built there)
var gate_by_vertex: Dictionary = {}
const GATE_WHY := "Gate corner: no turrets"   ## the refusal BUILD shows (Costa 02:24Z: "No turrets honestly")
const BUILD_KINDS := ["ctr01", "kit_turret", "mg_nest"]   ## every turret type a build could put on a corner (only ctr01 has a build today)
var walls_built := true          ## false: the layout built no wall kit (PC V67S4g s4gstart_v67, or REACH_ANVIL_LAYOUT_ONLY=buildings)
const S4G := "res://fps/v67/s4g/s4g.gd"


## anvil_layout.gd setup (one marked line, last): the socket table, or null when off
static func attach(lay: Node3D) -> Node:
	if not CS.on() or lay == null:
		return null
	var n = load("res://fps/v68/cornersocket/cornersocket.gd").new()
	n.name = NODE
	lay.add_child(n)
	n.setup(lay)
	current = weakref(n)
	return n


static func get_current():
	var n = current.get_ref() if current != null else null
	return n if n != null and is_instance_valid(n) else null


# ---- socket table ---------------------------------------------------------------------------------------------------------------------------------------

func setup(lay: Node3D) -> void:
	var t0 := Time.get_ticks_usec()
	layout = lay
	cfg = DLoader.json("anvil_layout.json")
	coll = DLoader.json("anvil_collision_art.json")
	var org: Vector3 = lay.position
	var ranks := {}
	for w in cfg.get("walls", []):
		var p: Dictionary = w["pos"]
		var gy := Terrain.height_at(org.x + float(p["x"]), org.z + float(p["z"]))
		var bas := Basis(Vector3.UP, deg_to_rad(float(w["godot_rotation_y_deg"])))
		var hs := float(w.get("height_scale", 1.0))
		if hs != 1.0:
			bas = bas * Basis.from_scale(Vector3(1, hs, 1))
		xfs.append(Transform3D(bas, Vector3(float(p["x"]), gy, float(p["z"]))))
		var key := String(w["glb"]).get_file()
		grank.append(int(ranks.get(key, 0)))
		ranks[key] = int(ranks.get(key, 0)) + 1
	var merge := float(CS.val("merge_m", 0.05))
	# CS1 ADD2: the PC's anvil_layout (12b131e4, V67S4g s4gstart_v67) can build only some buildings and no wall kit at all. A ring whose building
	# is not built has no sockets; with no wall kit there is nothing to hide. (CS1 ADD10: the gate corners are still kept free of turrets.)
	walls_built = int((lay.get("stats") as Dictionary).get("parts", 0)) > 0 if lay.get("stats") is Dictionary else true
	var s4g = load(S4G) if ResourceLoader.exists(S4G) else null
	stats["walls_built"] = walls_built
	stats["rings_skipped"] = []
	for v in cfg.get("vertices", []):
		if s4g != null and s4g.has_method("keep_building") and not bool(s4g.keep_building(String(v["ring"]))):
			if not (stats.rings_skipped as Array).has(String(v["ring"])):
				(stats.rings_skipped as Array).append(String(v["ring"]))
			continue
		stats.rings_corners += 1
		var x := float(v["x"])
		var z := float(v["z"])
		var sk = null
		for s in sockets:   # merged by x/z: rings that touch share the corner (Q2-A)
			if Vector2(float(s.x), float(s.z)).distance_to(Vector2(x, z)) <= merge:
				sk = s
		if sk == null:
			sk = {"key": "%.2f,%.2f" % [x, z], "x": x, "z": z, "rings": [], "incident": [], "gate": false, "set": [], "turret": -1, "collar": null, "column": null, "deckfloor": null, "deckfloor_info": {}, "cut": false,
				"collar_polys": [], "nav_ids": []}
			sockets.append(sk)
			by_key[sk.key] = sk
		else:
			stats.shared += 1
		sk.rings.append([String(v["ring"]), String(v["id"])])
		by_vertex[String(v["ring"]) + "|" + String(v["id"])] = sk
		for b in (v.get("incident", {}) as Dictionary):
			var kind := String(v["incident"][b])
			sk.incident.append([float(b), kind, String(v["ring"])])
			if kind.begins_with("gate"):   # CS1 ADD10: a gate corner is the layout's base entrance, built wall kit or not (the PC's s4g start has none): no turrets there either way
				sk.gate = true
	var at_m := float(CS.val("at_corner_m", 0.5))
	var ck: Array = CS.val("corner_kinds", [])
	var ek: Array = CS.val("edge_kinds", [])
	var walls: Array = cfg.get("walls", [])
	var centres := {}   ## ring -> its building's hex cell centres (layout frame; axial q, r -> 27 q, 31.177 (r + q/2), as the CS-1 audit)
	for b in cfg.get("buildings", []):
		var cs_: Array = []
		for ca in b.get("cells_axial", []):
			cs_.append(Vector2(27.0 * float(ca[0]), 31.177 * (float(ca[1]) + float(ca[0]) / 2.0)))
		centres[String(b["id"])] = cs_
	for sk in sockets:
		var c := Vector2(float(sk.x), float(sk.z))
		# rest yaw: away from the inside hex centres (one at a convex corner, two at a reflex one), as the CS-1 audit
		var s := Vector2.ZERO
		var inside := 0
		var dirs: Array = []   ## CS1 ADD8: toward each inside hex centre (the deck sheet keeps its step links on the inside)
		for rv in sk.rings:
			for a in range(0, 360, 60):
				var p := c + Vector2(cos(deg_to_rad(a)), sin(deg_to_rad(a))) * 18.0
				for hc in centres.get(String(rv[0]), []):
					if (hc as Vector2).distance_to(p) < 0.05:
						s += Vector2(cos(deg_to_rad(a)), sin(deg_to_rad(a)))
						dirs.append(Vector2(cos(deg_to_rad(a)), sin(deg_to_rad(a))))
						inside += 1
		sk["inside_sectors"] = inside
		sk["inside_dirs"] = dirs
		var o := -s
		sk["rest_yaw_deg"] = rad_to_deg(atan2(o.x, o.y)) if o.length() > 0.01 else 0.0   # Godot yaw: local +Z (the turret's front) to the outward direction
		if sk.gate:
			stats.gate += 1
			_gate_openings(sk, walls)   # the opening stays known: no socket's vehicle stamp may close it (ADD2)
			if CS.control() != "gatebuild":
				continue   # CS1 ADD10 (Costa 02:24Z): no turrets at gate corners: not a socket, no corner set, the kit stays whole
		if CS.control() == "nocut" or not walls_built:
			continue   # red control only: no corner set (the turret will clip the kit)
		for i in walls.size():
			var w: Dictionary = walls[i]
			var kind := String(w["kind"])
			var xf: Transform3D = xfs[i]
			if kind.begins_with("gate"):
				continue   # CS-1: the gate stays
			if ck.has(kind) and Vector2(xf.origin.x, xf.origin.z).distance_to(c) <= at_m:
				sk.set.append([i, "whole"])
			elif ek.has(kind):
				for side in ["E", "W"]:
					var j: Vector3 = xf * Vector3(9.0 if side == "E" else -9.0, 0, 0)
					if Vector2(j.x, j.z).distance_to(c) <= at_m:
						sk.set.append([i, side])
	# CS1 ADD10 (Claude1 6253097686 / 6253103435, Costa 02:24-02:25Z): gate corners come out of the socket table (102 -> 80 on the full Anvil). They
	# are kept apart (gate_corners) only so BUILD can say why it refuses there. The kit's own small turret at a gate corner stays (Costa: "Yes!").
	if CS.control() != "gatebuild":
		for sk in sockets.duplicate():
			if not bool(sk.gate):
				continue
			sockets.erase(sk)
			by_key.erase(sk.key)
			gate_corners.append(sk)
			for rv in sk.rings:
				by_vertex.erase(String(rv[0]) + "|" + String(rv[1]))
				gate_by_vertex[String(rv[0]) + "|" + String(rv[1])] = sk
	stats.sockets = sockets.size()
	stats.gate_corners = gate_corners.size()
	stats.ms = (Time.get_ticks_usec() - t0) / 1000
	_bind_key()
	if CS.control() != "nowarm":
		warm_cut()   # CS1 ADD8b: the cut pieces' meshes at load, not at the build key
	print("CORNERSOCKET: %d sockets (%d ring corners, %d shared, %d gate corners), table %d ms" % [stats.sockets, stats.rings_corners, stats.shared, stats.gate, stats.ms])


func socket_of(ring: String, vid: String):
	return by_vertex.get(ring + "|" + vid)


## CS1 ADD10: a gate corner (not a socket), or null
func gate_of(ring: String, vid: String):
	return gate_by_vertex.get(ring + "|" + vid)


## CS1 ADD10: why no turret of `kind` may be built at world point p ("" = nothing here says no). For any builder (only the CTR-01 build exists
## today; a kit turret or MG nest build would ask the same): the nearest corner within snap_m, a gate corner refused for every kind.
func refuse_at(p: Vector3, kind := "ctr01") -> String:
	if not BUILD_KINDS.has(kind):
		return "unknown turret type " + kind
	var g = nearest_gate(p)
	var sk = nearest_free(p)
	if g != null and (sk == null or _dist(g, p) < _dist(sk, p)):
		return GATE_WHY
	return refuse_reason(sk, kind)


func _dist(sk: Dictionary, p: Vector3) -> float:
	var org: Vector3 = layout.position
	return Vector2(org.x + float(sk.x) - p.x, org.z + float(sk.z) - p.z).length()


## the nearest gate corner within snap_m of p (world), or null
func nearest_gate(p: Vector3):
	var best = null
	var bd := float(CS.val("snap_m", 10.0))
	for g in gate_corners:
		var d := _dist(g, p)
		if d <= bd:
			bd = d
			best = g
	return best


## the socket's corner on the ground, in the world
func socket_world(sk: Dictionary) -> Vector3:
	var org: Vector3 = layout.position
	return Vector3(org.x + float(sk.x), Terrain.height_at(org.x + float(sk.x), org.z + float(sk.z)), org.z + float(sk.z))


## the turret's base height above the ground. CS1 ADD10: always 0 (the Q1-B gate column is dropped: no turrets at gate corners)
func base_lift(_sk: Dictionary) -> float:
	return 0.0


## the kinds in the socket's corner set (for gauges and the audit compare): sorted, cut pieces by their kind
func set_kinds(sk: Dictionary) -> Array:
	var out: Array = []
	for e in sk.set:
		var k := String(cfg.walls[int(e[0])]["kind"])
		if not out.has(k):
			out.append(k)
	out.sort()
	return out


# ---- occupy: hide the corner set, the collar, the column ------------------------------------------------------------------------------------------------

func occupy(sk: Dictionary, turret_idx: int, staged := false) -> void:
	sk.turret = turret_idx
	stats.occupied += 1
	var t0 := Time.get_ticks_usec()
	if staged and CS.control() != "deckbakeonce":
		# CS1 ADD8b (Claude1 03:59Z, Costa's stutter bar): a turret built in play. This frame only the turret; then one step a physics frame: the kit swapped for the cut pieces, the kit collision, the collar, the soldier/vehicle grids (one
		# obstacle a frame), then the deck sheet (itself in slices). MEASURED cloud: each step <= ~2.5 ms where it was one 50 ms frame (ADD8)
		_occ_steps.append([sk, 1])   # this frame: the turret itself only (fortturret _build)
		stats.occupy_ms = {}
		stats.occupy_steps += 1
		return
	if not bool(sk.cut):
		sk.cut = true
		_hide_set(sk)
	var t1 := Time.get_ticks_usec()
	if sk.collar == null and CS.control() != "nocollar":
		sk.collar = _collar(sk)
	var t2 := Time.get_ticks_usec()
	nav_block(sk)
	var t3 := Time.get_ticks_usec()
	stats.occupy_ms = {"hide": snappedf((t1 - t0) / 1000.0, 0.01), "collar": snappedf((t2 - t1) / 1000.0, 0.01), "nav": snappedf((t3 - t2) / 1000.0, 0.01)}   # the last placement's cost
	_deckfloor_queue(sk)   # CS1 ADD8: the squads' floor sheet on the collar deck, baked next physics frame


var _occ_steps: Array = []   ## CS1 ADD8b: [socket, next step] of turrets built in play


## one step of one staged placement (called once a physics frame)
func _occ_step() -> void:
	if _occ_steps.is_empty():
		return
	var e: Array = _occ_steps[0]
	var sk: Dictionary = e[0]
	if int(sk.turret) < 0:
		_occ_steps.pop_front()   # vacated before it finished
		return
	var t0 := Time.get_ticks_usec()
	var step := int(e[1])
	var what := ""
	match step:
		1:
			if not bool(sk.cut):
				sk.cut = true
				sk["_rm"] = _hide_visual(sk)
			what = "visual"
		2:
			# the kit collision: the boxes grouped by chunk in one frame, then one merged wall chunk a frame, then the edge caps
			if not sk.has("_cg"):
				sk["_cg"] = _coll_group(sk.get("_rm", []))
				what = "collision group"
			else:
				var cg: Dictionary = sk["_cg"]
				if not cg.is_empty():
					var cell: Vector2i = cg.keys()[0]
					_coll_cut_chunk(cell, cg[cell])
					cg.erase(cell)
				what = "collision chunk"
			if not (sk["_cg"] as Dictionary).is_empty() or what == "collision group":
				step -= 1
		3:
			sk.erase("_rm")
			sk.erase("_cg")
			_caps_off_set(sk)
			what = "edge caps"
		4:
			if sk.collar == null and CS.control() != "nocollar":
				sk.collar = _collar(sk)
			what = "collar"
		5:
			# the soldier / vehicle grids: one obstacle (base, then each collar sector) a frame
			if e.size() < 3:
				sk.nav_ids = []
				e.append((nav_polys(sk).keys() as Array).map(func(k): return String(k)))
			var parts: Array = e[2]
			if not parts.is_empty():
				var part: String = parts.pop_front()
				nav_block(sk, part)
				what = "nav " + part
			if not parts.is_empty():
				step -= 1   # stay on the nav step
			if what == "":
				what = "nav"
		_:
			_deckfloor_queue(sk)
			_occ_steps.pop_front()
			what = "sheet queued"
	e[1] = step + 1
	var ms := snappedf((Time.get_ticks_usec() - t0) / 1000.0, 0.01)
	if not stats.has("occupy_ms"): stats.occupy_ms = {}
	stats.occupy_ms[what] = maxf(float(stats.occupy_ms.get(what, 0.0)), ms)   # the slowest of each kind
	stats.occupy_step_max_ms = maxf(float(stats.get("occupy_step_max_ms", 0.0)), ms)
	frame_tag += "%s %.2f; " % [what, ms]


## gauges: finish every staged placement now
func flush_occupy() -> void:
	while not _occ_steps.is_empty():
		_occ_step()


# ---- CS1 ADD1 (Claude1 review 6247569971): the soldier grid ----------------------------------------------------------------------------------------------
## The desert's walk grids are baked (nav_<class>.bin); a turret, its collar and a gate column built at run time go in as nav obstacles, the same
## add_obstacle / remove_obstacle path wrecks (crash mgr.gd wrecknav_v66) and parked craft (craftw1) use: cells close at once, sectors re-link over ticks.
## Place and rebuild: blocked. A wreck: stays blocked (its footprint is the same base). Vacate: unblocked. Ids "cs68_<socket>_<part>".
var _nav_pending: Array = []   ## sockets to block once the director's nav exists
var _discs_warm := false


func _nav():
	var n: Node = layout
	while n != null:
		for k in ["soldiers", "director"]:
			var d = n.get(k)
			if d != null and is_instance_valid(d) and d.get("nav") != null and (d.nav as Object).has_method("add_obstacle"):
				return d.nav
		if n.has_meta("cs68_nav"):   # gauges hand a nav here (the desert API's shape), as crash mgr.gd's cr66_nav
			var t = n.get_meta("cs68_nav")
			if t != null and (t as Object).has_method("add_obstacle"):
				return t
		n = n.get_parent()
	var f = _ft()
	if f != null and f.get("game") != null and f.game.get("soldiers") != null and f.game.soldiers.get("nav") != null:
		return f.game.soldiers.nav
	return null


## the footprints (world x/z): the turret base circle (or the gate column), and each collar sector
func nav_polys(sk: Dictionary) -> Dictionary:
	var org: Vector3 = layout.position
	var c := Vector2(org.x + float(sk.x), org.z + float(sk.z))
	var out := {}
	var r := float((CS.val("classes", {}) as Dictionary).get("ctr01", {}).get("base_r_m", 2.72))   # CS1 ADD10: no gate column
	var circ := PackedVector2Array()
	for k in 16:
		var a := TAU * float(k) / 16.0
		circ.append(c + Vector2(cos(a), sin(a)) * r / cos(PI / 16.0))   # the 16-gon round the circle
	out["base"] = circ
	var i := 0
	for p in sk.collar_polys:
		var wp := PackedVector2Array()
		for q in p:
			wp.append(q + Vector2(org.x, org.z))
		out["collar%d" % i] = wp
		i += 1
	return out


func nav_block(sk: Dictionary, only_part := "") -> int:   # CS1 ADD8b only_part: one obstacle (a staged placement does one a frame)
	if CS.control() == "nonav":   # red control only: no nav obstacles (squads path through the turret)
		return 0
	var nv = _nav()
	if nv == null:
		if not _nav_pending.has(sk):
			_nav_pending.append(sk)
		stats.nav_waiting = int(stats.get("nav_waiting", 0)) + 1
		return 0
	if not _discs_warm and CS.control() != "nowarm":
		_discs_warm = true
		warm_discs(nv)   # CS1 ADD8b: every socket's soldier disc once, the first time the nav exists (the fortress turrets at load)
	var key := "cs68_" + String(sk.key).replace(",", "_")
	var polys := nav_polys(sk)
	var ids: Array = [] if only_part == "" else (sk.get("nav_ids", []) as Array).duplicate()
	var margin := float(CS.val("nav_margin_m", 0.2))
	var can := _can_stamp(nv)
	for part in polys:
		if only_part != "" and String(part) != only_part:
			continue
		var id := key + "_" + String(part)
		if ids.has(id):
			continue
		if can:
			var wide: bool = CS.control() == "noopening"   # red control only (ADD10, was widecolumn): the gate openings not spared (a Scarab stamp from a corner beside a gate closes it)
			var spoly: PackedVector2Array = _soldier_disc(sk, nv) if String(part) == "base" and not bool(sk.gate) and CS.control() != "deckblocked" else PackedVector2Array()
			_stamp(nv, id, polys[part], margin, [] if wide else all_openings, _inflates(nv, sk, String(part), margin), spoly)
		else:
			stats.stamp_fallback = int(stats.get("stamp_fallback", 0)) + 1   # a nav without add_obstacle's members: the plain stamp (the deck closes for soldiers)
			nv.add_obstacle(id, polys[part], margin)   # replaces an obstacle of the same id (rebuild)
		ids.append(id)
	var added := ids.size() - (0 if only_part == "" else (sk.get("nav_ids", []) as Array).size())
	sk.nav_ids = ids
	stats.nav_obstacles = int(stats.get("nav_obstacles", 0)) + added
	return added


# ---- CS1 ADD2 (Claude1 review 6247805563): no socket stamp closes a vehicle-grid cell inside a gate's clear opening ---------------------------------------
## (CS1 ADD10: the gate column is gone; the rule stays for the sockets beside a gate, whose Scarab-sized stamps reach the opening)
## CS-1 puts the column outside the clear opening (16.01 m; the column's inner face is 0.095 m beyond it), but the grid inflates every obstacle by the
## class radius (Elephant = wraith 4.5 m), so the plain stamp can close opening cells. On the vehicle grids (not soldier) a gate socket's footprints
## skip every cell whose centre lies inside a clear opening (along +-clear/2, across +-(sill half depth + half a cell)), unless the centre lies inside
## the footprint itself. Outside the opening the stamp is the normal one: the column stays solid and vehicles path round it. The rule holds for every
## socket's footprints against every gate's opening (a Scarab's 24 m stamp from one corner reaches the next gate).
func _gate_openings(sk: Dictionary, walls: Array) -> void:
	var ops: Array = []
	var c := Vector2(float(sk.x), float(sk.z))
	var at_m := float(CS.val("at_corner_m", 0.5))
	for i in walls.size():
		var w: Dictionary = walls[i]
		if not String(w["kind"]).begins_with("gate"):
			continue
		var xf: Transform3D = xfs[i]
		var near := false
		for sx in [-9.0, 9.0]:
			var j: Vector3 = xf * Vector3(sx, 0, 0)
			if Vector2(j.x, j.z).distance_to(c) <= at_m:
				near = true
		if not near:
			continue
		var clear := float(CS.val("gate_clear_m", 16.01))
		for g in cfg.get("gates", []):
			if String(g.get("edge_id", "")) == String(w.get("edge_id", "-")):
				clear = float(g.get("clear_opening_m", clear))
		var u := Vector2(xf.basis.x.x, xf.basis.x.z).normalized()
		var op := {"c": Vector2(xf.origin.x, xf.origin.z), "u": u, "n": Vector2(-u.y, u.x), "hw": clear * 0.5, "hd": float(CS.val("gate_sill_half_m", 0.33)),
				"edge_id": String(w.get("edge_id", ""))}
		ops.append(op)
		var dup := false
		for o in all_openings:
			if String(o.edge_id) == String(op.edge_id) and (o.c as Vector2).distance_to(op.c) < 0.05:
				dup = true
		if not dup:
			all_openings.append(op)
	sk["openings"] = ops


func in_opening(q: Vector2, ops: Array, cell: float) -> bool:
	var org: Vector3 = layout.position
	for op in ops:
		var l: Vector2 = q - (op.c as Vector2) - Vector2(org.x, org.z)
		if absf(l.dot(op.u)) <= float(op.hw) and absf(l.dot(op.n)) <= float(op.hd) + cell * 0.5:
			return true
	return false


func _can_stamp(nv) -> bool:
	return nv.get("cls") is Dictionary and nv.get("obstacles") is Dictionary and nv.has_method("_cells_in_poly") and nv.has_method("_queue_sectors") \
		and nv.get_script() != null and nv.get_script().get_script_constant_map().has("RADIUS")


## CS1 ADD3 (Claude1 review 6248057349, Costa's Q3-A): soldiers, AI squads included, walk round the turret ON the collar deck. Per class, the inflate
## a footprint gets (< 0: not stamped on that grid):
##   soldier  turret base: cells whose centre lies within nav_soldier_close_r_m of the corner (+ nav_soldier_base_pad_m); collar sectors: not
##            stamped (the deck ring stays open);
##            Red deckblocked: ADD1/ADD2's stamp (base + collar, margin + radius).
##   vehicles margin + class radius for base and collar (a vehicle does not drive onto the deck). (CS1 ADD10: no gate column any more.)
func _inflates(nv, sk: Dictionary, part: String, margin: float) -> Dictionary:
	var radius: Dictionary = nv.get_script().get_script_constant_map()["RADIUS"]
	var out := {}
	var blocked := CS.control() == "deckblocked"
	for name in nv.cls:
		var r := margin + float(radius.get(name, 0.0))
		if name == "soldier":
			if part.begins_with("collar"):
				r = r if blocked else -1.0
			elif not bool(sk.gate) and not blocked:
				r = float(CS.val("nav_soldier_base_pad_m", 0.0))
		out[name] = r
	return out


## add_obstacle's own steps (nav_desert.gd) with a per-class inflate, and (vehicle grids) the gate-opening cells left out; remove_obstacle undoes it
## the soldier grid's base footprint: a disc round the corner, cell-centre test. The 2 m soldier cells cannot draw the 0.85 m deck ring exactly
## (cloud sweep over all 102 corners: only 37 have a radius that leaves all 8 deck points at r 3.2 open AND lets no open-cell line of sight pass
## inside r 2.6: a grid-resolution limit, Claude1 6248346410). Per socket, from nav_soldier_close_r_steps, the radius that opens the most deck
## samples among those whose open cells give no line of sight inside nav_soldier_min_line_r_m: squads never path across the base. The later fix
## is a finer local stamp or edge-exact blocking, never opening the base.
func _soldier_disc(sk: Dictionary, nv) -> PackedVector2Array:
	var g0 = nv.cls.get("soldier") if nv.get("cls") is Dictionary else null
	var mk := "%s" % (str(g0.cell) if g0 != null else "-")
	if String(sk.get("soldier_disc_key", "")) == mk:   # CS1 ADD8b: a pure function of the corner and the grid's cell size: worked out once (warm_discs)
		return sk.soldier_disc_poly
	var p := _soldier_disc_calc(sk, nv)
	sk["soldier_disc_key"] = mk
	sk["soldier_disc_poly"] = p
	return p


## every socket's soldier disc worked out once, when the director's nav first exists (at load)
func warm_discs(nv) -> void:
	var t0 := Time.get_ticks_usec()
	for sk in sockets:
		if not bool(sk.gate):
			_soldier_disc(sk, nv)
	stats.warm_disc_ms = snappedf((Time.get_ticks_usec() - t0) / 1000.0, 0.1)


func _soldier_disc_calc(sk: Dictionary, nv) -> PackedVector2Array:
	var org: Vector3 = layout.position
	var c := Vector2(org.x + float(sk.x), org.z + float(sk.z))
	var steps: Array = CS.val("nav_soldier_close_r_steps", [3.15, 3.0, 2.9, 2.75, 2.6, 2.4, 2.2, 2.0])
	var g = nv.cls.get("soldier") if nv.get("cls") is Dictionary else null
	var r := 2.75
	if g != null:
		var best := -1
		var best_line := -1.0
		for cand in steps:
			var cr := float(cand) / cos(PI / 16.0)
			var deck := _deck_open(c, g, cr)
			var line := _min_line(c, g, cr)
			if line >= float(CS.val("nav_soldier_min_line_r_m", 2.6)) and deck > best:
				best = deck
				r = float(cand)
			if best < 0 and line > best_line:   # nothing safe yet: keep the radius whose lines stay farthest out
				best_line = line
				r = float(cand)
		sk["soldier_deck_open"] = best
	sk["soldier_close_r"] = r
	var out := PackedVector2Array()
	for k in 16:
		var a := TAU * float(k) / 16.0
		out.append(c + Vector2(cos(a), sin(a)) * r / cos(PI / 16.0))
	return out


static func _cell_c(g, q: Vector2) -> Vector2:
	return Vector2(-float(g.half) + (floor((q.x + float(g.half)) / float(g.cell)) + 0.5) * float(g.cell), -float(g.half) + (floor((q.y + float(g.half)) / float(g.cell)) + 0.5) * float(g.cell))


func _deck_open(c: Vector2, g, cr: float) -> int:
	var n := int(CS.val("deck_probe_n", 8))
	var k_open := 0
	for k in n:
		var a := TAU * float(k) / float(n)
		if _cell_c(g, c + Vector2(cos(a), sin(a)) * float(CS.val("deck_probe_r_m", 3.2))).distance_to(c) > cr:
			k_open += 1
	return k_open


## the closest any straight line between two open cell centres (within 7 m) comes to c while crossing only open cells (0.1 m samples)
func _min_line(c: Vector2, g, cr: float) -> float:
	var cell := float(g.cell)
	var cells: Array = []
	var c0 := _cell_c(g, c)
	for ix in range(-4, 5):
		for iz in range(-4, 5):
			var q := c0 + Vector2(ix, iz) * cell
			if q.distance_to(c) > cr and q.distance_to(c) < 7.0:
				cells.append(q)
	var m := 99.0
	for i in cells.size():
		for j in range(i + 1, cells.size()):
			var a: Vector2 = cells[i]
			var b: Vector2 = cells[j]
			var d := Geometry2D.get_closest_point_to_segment(c, a, b).distance_to(c)
			if d >= m:
				continue
			var n := int(a.distance_to(b) / 0.1) + 1
			var ok := true
			for t in n + 1:
				if _cell_c(g, a.lerp(b, float(t) / float(n))).distance_to(c) <= cr:
					ok = false
					break
			if ok:
				m = d
	return m


func _stamp(nv, id: String, poly: PackedVector2Array, margin: float, ops: Array, inflate: Dictionary, soldier_poly := PackedVector2Array()) -> void:
	if (nv.obstacles as Dictionary).has(id):
		nv.remove_obstacle(id)
	var rec := {"poly": poly, "margin": margin, "cells": {}}
	for name in nv.cls:
		var c = nv.cls[name]
		var keep := PackedInt32Array()
		var inf := float(inflate.get(name, -1.0))
		if inf >= 0.0:
			for i in nv._cells_in_poly(c, soldier_poly if name == "soldier" and not soldier_poly.is_empty() else poly, inf):
				if name != "soldier" and not ops.is_empty():
					var q := Vector2(-float(c.half) + (float(i % int(c.n)) + 0.5) * float(c.cell), -float(c.half) + (float(i / int(c.n)) + 0.5) * float(c.cell))
					if in_opening(q, ops, float(c.cell)) and not Geometry2D.is_point_in_polygon(q, poly):
						stats.gate_cells_spared = int(stats.get("gate_cells_spared", 0)) + 1
						continue
				keep.append(i)
		for i in keep:
			c.closed[i] = int(c.closed.get(i, 0)) + 1
		rec.cells[name] = keep
		if name == "soldier" and nv.get("kern") != null:
			nv.kern.grid_set_solid(keep, true)
		var ng = nv.get("ngrid")
		if ng is Dictionary and (ng as Dictionary).has(name):
			ng[name].set_closed(keep, true)
		if not keep.is_empty():
			nv._queue_sectors(name, c, keep)
	nv.obstacles[id] = rec


func nav_unblock(sk: Dictionary) -> int:
	var nv = _nav()
	var n := 0
	if nv != null:
		for id in sk.get("nav_ids", []):
			if nv.remove_obstacle(String(id)):
				n += 1
	sk.nav_ids = []
	_nav_pending.erase(sk)
	return n


## the socket emptied (no sell / demolish action calls it today; kept for one and for the gauge): nav cells open, collar and column go, the kit stays cut
func vacate(sk: Dictionary) -> void:
	nav_unblock(sk)
	_deckfloor_drop(sk)   # CS1 ADD8
	for k in ["collar", "column"]:
		if sk[k] != null and is_instance_valid(sk[k]):
			(sk[k] as Node).queue_free()
		sk[k] = null
	sk.collar_polys = []
	sk.turret = -1
	stats.vacated = int(stats.get("vacated", 0)) + 1


# ---- CS1 ADD8 (Costa's go via Claude1 6252681704, 01:39Z 9 Dec): the squads' floor sheet on the collar deck -------------------------------------------
## Map soldiers walk at the terrain's height; the Mammoth's floor walker (MammothFloor, GB3b hooks) puts them ON decks. Each occupied corner with a collar
## gets its own fine floor round the corner (deckfloor.gd), baked in the physics frame after the collar is placed (its shapes are in the space by then).
## Off: data deck_floor false | control nodeckfloor (red) | no collar | mammoth_floor.gd missing. Red nodecklink: baked without the step-up links.
const DF_PATH := "res://fps/v68/cornersocket/deckfloor.gd"
var _df_pending: Array = []


func _deckfloor_queue(sk: Dictionary) -> void:
	if not bool(CS.val("deck_floor", true)) or CS.control() == "nodeckfloor":
		stats.deckfloor_off = int(stats.get("deckfloor_off", 0)) + 1
		return
	if sk.collar == null:
		stats.deckfloor_no_collar = int(stats.get("deckfloor_no_collar", 0)) + 1
		return
	if sk.get("deckfloor") != null and is_instance_valid(sk.deckfloor):
		return
	if not _df_pending.has(sk):
		_df_pending.append(sk)


func _deckfloor_drop(sk: Dictionary) -> void:
	_df_pending.erase(sk)
	sk["deckfloor_gen"] = int(sk.get("deckfloor_gen", 0)) + 1   # CS1 ADD8b: a bake still running for it is thrown away when it ends
	var h = sk.get("deckfloor")
	if h != null and is_instance_valid(h):
		(h as Node).queue_free()   # tree_exiting -> MammothFloor.detach (off the live list)
	sk.deckfloor = null


var _df_busy := false   ## CS1 ADD8b: one corner's bake at a time (each runs in slices over many frames)


var frame_tag := ""   ## CS1 ADD8b gauge: the work done this frame ("<step> <ms>; ..."); the gauge reads and clears it
var df_live = null   ## CS1 ADD8b gauge: the bake in progress (its last_slice_us)


func _physics_process(_dt: float) -> void:
	_occ_step()   # CS1 ADD8b
	if _df_busy or _df_pending.is_empty():
		return
	var sk: Dictionary = _df_pending.pop_front()
	_df_busy = true
	await deckfloor_bake(sk)
	_df_busy = false


## bake (in slices, CS1 ADD8b: await it) and attach. Returns the host node or null (why in stats.deckfloor_why).
func deckfloor_bake(sk: Dictionary):
	if sk.get("deckfloor") != null and is_instance_valid(sk.deckfloor):
		return sk.deckfloor
	var DF = load(DF_PATH)
	if DF.mf_script() == null:
		stats.deckfloor_why = "no " + DF.MF_PATH + " (MAMMOTH GB3b/GB3c not folded)"
		return null
	var t0 := Time.get_ticks_usec()
	var f0 := Engine.get_physics_frames()
	var gen := int(sk.get("deckfloor_gen", 0))
	var o: Vector3 = socket_world(sk)
	var b = DF.new()
	# CS1 ADD8b (Claude1 03:59Z, Costa's stutter bar): the bake works at most deck_floor_slice_us per physics frame (MEASURED: one go = ~215 ms)
	b.slice_us = 0 if CS.control() == "deckbakeonce" else int(CS.val("deck_floor_slice_us", 1000))
	b.tree = get_tree()
	df_live = b
	var gd: Dictionary = await b.bake(get_world_3d().direct_space_state, o, float(CS.val("deck_floor_half_m", 7.0)), base_lift(sk) + float(CS.val("deck_floor_top_m", 5.0)),
		func(x, z): return Terrain.height_at(x, z), CS.control() != "nodecklink", sk.get("inside_dirs", []))
	if int(sk.get("deckfloor_gen", 0)) != gen:
		df_live = null
		stats.deckfloor_dropped = int(stats.get("deckfloor_dropped", 0)) + 1   # vacated while it baked: thrown away
		return null
	var nm := "DeckFloorV68_" + String(sk.key).replace(",", "_").replace(".", "p").replace("-", "m")
	var ta := Time.get_ticks_usec()
	var r: Array = b.attach(self, o, gd, nm)
	var attach_us := Time.get_ticks_usec() - ta
	df_live = null
	frame_tag += "attach %.2f; " % (attach_us / 1000.0)
	var ms := (Time.get_ticks_usec() - t0) / 1000.0
	if r[0] == null:
		stats.deckfloor_why = String(r[1])
		return null
	sk.deckfloor = r[0]
	sk.deckfloor_info = {"floors": gd.floors, "ground": gd.ground, "coarse": gd.coarse, "links": (gd.links as Array).size(), "gates": (gd.gates as PackedInt32Array).size(),
		"rays": b.rays, "shapes": b.shapes, "ms": snappedf(ms, 0.1), "frames": Engine.get_physics_frames() - f0, "slices": b.slices,
		"slice_max_ms": snappedf(b.slice_max_us / 1000.0, 0.01), "attach_ms": snappedf(attach_us / 1000.0, 0.01), "slice_max_at": b.slice_max_at}
	stats.deckfloors = int(stats.get("deckfloors", 0)) + 1
	stats.deckfloor_ms_max = maxf(float(stats.get("deckfloor_ms_max", 0.0)), ms)
	return r[0]


func _hide_set(sk: Dictionary) -> void:
	_coll_remove(_hide_visual(sk))
	_caps_off_set(sk)


## the corner kit's drawn pieces hidden and the cut ends drawn; returns the collision boxes to take out ([row, box index])
func _hide_visual(sk: Dictionary) -> Array:
	var walls: Array = cfg.walls
	var remove: Array = []   ## [row, box index] in anvil_collision_art.json order
	for e in sk.set:
		var i := int(e[0])
		var mode := String(e[1])
		var w: Dictionary = walls[i]
		var glb := String(w["glb"]).get_file()
		_mm_hide(glb, int(grank[i]))
		if mode != "whole":
			_cut_mesh(i, glb, mode)
		var rows: Array = coll.get("pieces", {}).get(glb, [])
		for b in rows.size():
			var nm := String(rows[b].get("n", ""))
			if mode == "whole" or nm.begins_with("BOX_RETURN_" + mode) or nm.begins_with("BOX_TIP_" + mode):
				remove.append([i, b])
	return remove


func _local(r: Dictionary) -> Transform3D:
	var x: Array = r["x"]
	var c: Array = r["c"]
	return Transform3D(Basis(Vector3(float(x[0]), float(x[1]), float(x[2])), Vector3(float(x[3]), float(x[4]), float(x[5])), Vector3(float(x[6]), float(x[7]), float(x[8]))),
			Vector3(float(c[0]), float(c[1]), float(c[2])))


## a kit piece's instance in its MultiMesh(es) shrunk to nothing (the merged one, or one per mesh in mmraw mode)
func _mm_hide(glb: String, rank: int) -> void:
	var base := "MM_" + glb.get_basename()
	for c in layout.get_children():
		if not (c is MultiMeshInstance3D):
			continue
		var nm := String(c.name)
		if nm != base and not nm.begins_with(base + "_"):
			continue
		var mm: MultiMesh = (c as MultiMeshInstance3D).multimesh
		if mm == null or rank >= mm.instance_count:
			continue
		var t := mm.get_instance_transform(rank)
		mm.set_instance_transform(rank, Transform3D(Basis.from_scale(Vector3.ONE * 0.0001), t.origin))
		stats.hidden_instances += 1


## a cut edge piece drawn again from its own scene, without the RETURN and TIP meshes on the corner side (the layout's own tip rule and bake)
func _cut_mesh(i: int, glb: String, side: String) -> void:
	var mesh: ArrayMesh = _cut_mesh_of(i, glb, side)
	if mesh == null:
		return
	var m := MeshInstance3D.new()
	m.name = "CutV68_%d_%s" % [i, side]
	m.mesh = mesh
	m.transform = xfs[i]
	add_child(m)
	stats.cut_pieces += 1


## CS1 ADD8b (placement stutter): the cut piece's mesh depends only on its scene, side, tips and gate kind: made once (warm_cut at load), reused
var _cut_cache := {}


func _cut_key(i: int, glb: String, side: String) -> String:
	var w: Dictionary = cfg.walls[i]
	return "%s|%s|%s|%s" % [glb, side, JSON.stringify(w.get("connected_ends", {}), "", true), str(String(w["kind"]).begins_with("gate"))]


func _cut_mesh_of(i: int, glb: String, side: String) -> ArrayMesh:
	var key := _cut_key(i, glb, side)
	if _cut_cache.has(key):
		return _cut_cache[key]
	stats.cut_cache_miss = int(stats.get("cut_cache_miss", 0)) + 1
	var ps: PackedScene = layout._scene(glb)
	if ps == null:
		return null
	var w: Dictionary = cfg.walls[i]
	var src := ps.instantiate() as Node3D
	layout._tips(src, w.get("connected_ends", {}), String(w["kind"]).begins_with("gate"))
	for nm in ["RETURN_" + side, "TIP_" + side]:
		var n := src.find_child(nm, true, false) as Node3D
		if n != null:
			n.visible = false
	var shown: Array = []
	for mi in src.find_children("*", "MeshInstance3D", true, false):
		if (mi as MeshInstance3D).mesh != null and layout._shown(src, mi):
			shown.append(mi)
	var mesh: ArrayMesh = layout._bake(src, shown)
	src.free()
	_cut_cache[key] = mesh
	return mesh


## every socket's cut pieces made once at load (the loading screen pays, not the build key)
func warm_cut() -> void:
	var t0 := Time.get_ticks_usec()
	for sk in sockets:
		for e in sk.set:
			var mode := String(e[1])
			if mode != "whole":
				_cut_mesh_of(int(e[0]), String(cfg.walls[int(e[0])]["glb"]).get_file(), mode)
	stats.warm_cut_ms = snappedf((Time.get_ticks_usec() - t0) / 1000.0, 0.1)
	stats.cut_meshes = _cut_cache.size()


## the removed boxes out of the wall collision: merged chunks (anvilcollmerge_v67: each box is 36 face vertices in its chunk, found and cut) or the
## ring bodies' shape owners (one per box)
func _coll_remove(remove: Array) -> void:
	var g := _coll_group(remove)
	for cell in g:
		_coll_cut_chunk(cell, g[cell])


## CS1 ADD8b: the kit boxes to cut, grouped by merged wall chunk (cell -> first triangles); unmerged rings lose their shape owners here at once
func _coll_group(remove: Array) -> Dictionary:
	var by_chunk := {}
	if remove.is_empty() or not bool(layout.stats.get("coll", false)):
		return by_chunk
	var merged: bool = layout.merge_on() and (layout.merge_stats as Dictionary).has("chunks")
	var ch := float(OS.get_environment("REACH_ANVILCOLLMERGE_CHUNK")) if OS.get_environment("REACH_ANVILCOLLMERGE_CHUNK") != "" else 40.0
	for rb in remove:
		var i := int(rb[0])
		var w: Dictionary = cfg.walls[i]
		var r: Dictionary = coll.pieces[String(w["glb"]).get_file()][int(rb[1])]
		if not r.has("x"):
			continue
		var xf: Transform3D = xfs[i]
		var t := xf * _local(r)
		var h := Vector3(float(r["s"][0]), float(r["s"][1]), float(r["s"][2])) * 0.5
		if merged:
			var cell := Vector2i(floori(xf.origin.x / ch), floori(xf.origin.z / ch))
			if not by_chunk.has(cell):
				by_chunk[cell] = []
			by_chunk[cell].append([t * Vector3(-h.x, -h.y, -h.z), t * Vector3(h.x, -h.y, -h.z), t * Vector3(h.x, h.y, -h.z)])   # the box's first triangle (v0, v1, v3)
		else:
			var body = layout.ring_bodies.get(String(w["ring"]))
			var found := false
			if body != null:
				for ow in (body as StaticBody3D).get_shape_owners():
					var ot: Transform3D = body.shape_owner_get_transform(ow)
					if ot.origin.distance_to(t.origin) < 0.002 and (ot.basis.x - t.basis.x).length() < 0.002 and (ot.basis.z - t.basis.z).length() < 0.002:
						body.remove_shape_owner(ow)
						found = true
						break
			if found:
				stats.boxes_removed += 1
			else:
				stats.boxes_missing += 1
	return by_chunk


## CS1 ADD8b: one merged wall chunk: its faces copied in runs between the cut boxes (~1 ms a chunk, MEASURED cloud)
func _coll_cut_chunk(cell: Vector2i, tris: Array) -> void:
	var b := layout.get_node_or_null("AnvilWallChunk_%d_%d" % [cell.x, cell.y]) as StaticBody3D
	if b == null:
		stats.boxes_missing += tris.size()
		return
	var ow: int = b.get_shape_owners()[0]
	var sh := b.shape_owner_get_shape(ow, 0) as ConcavePolygonShape3D
	var f: PackedVector3Array = sh.get_faces()
	var cut := {}
	for tri in tris:
		var hit := -1
		for k in range(0, f.size() - 35, 36):
			if f[k].distance_to(tri[0]) < 0.002 and f[k + 1].distance_to(tri[1]) < 0.002 and f[k + 2].distance_to(tri[2]) < 0.002 and not cut.has(k):
				hit = k
				break
		if hit >= 0:
			cut[hit] = true
			stats.boxes_removed += 1
		else:
			stats.boxes_missing += 1
	var nf := PackedVector3Array()
	var ks: Array = cut.keys()
	ks.sort()
	var at := 0
	for k in ks:
		nf.append_array(f.slice(at, int(k)))
		at = int(k) + 36
	nf.append_array(f.slice(at))
	sh.set_faces(nf)


## edge caps (EDGECAPS_V68) of the hidden kit: every cap of a whole piece, and the caps of a cut piece whose centre is in the cut end (piece-local
## |x| >= 9 - end_m on that side). Caps are found by name: EdgeCapV68_<cap index>_<place index> (edgecaps.gd _piece_cap; place index = the row's rank
## in its GLB group, or its position in the cap's "only" list). No invisible collision stays where the kit is gone.
func _caps_off_set(sk: Dictionary) -> void:
	if _caps_by_piece.is_empty():
		var f := FileAccess.open("res://data/v68/edgecaps/anvil_v68.json", FileAccess.READ)
		var d = JSON.parse_string(f.get_as_text()) if f != null else null
		var caps: Array = d.get("caps", []) if d is Dictionary else []
		for i in caps.size():
			var pc := String((caps[i] as Dictionary).get("piece", "")).get_file()
			if not _caps_by_piece.has(pc):
				_caps_by_piece[pc] = []
			_caps_by_piece[pc].append([i + 1, (caps[i] as Dictionary).get("only", null)])   # edgecaps.gd counts caps from 1; "only" = the places it uses
		_caps_by_piece["_read"] = []
	var holders: Array = []
	for h in layout.get_children():
		if String(h.name).begins_with("EdgeCapV68_L"):
			holders.append(h)
	var end_x := 9.0 - float(CS.val("end_m", 2.75)) - 0.01
	for e in sk.set:
		var i := int(e[0])
		var mode := String(e[1])
		var glb := String(cfg.walls[i]["glb"]).get_file()
		var inv: Transform3D = (xfs[i] as Transform3D).affine_inverse()
		for ci in _caps_by_piece.get(glb, []):
			var place := int(grank[i])
			if ci[1] is Array:   # an ANVIL_c cap on only some places: its node index is the place's position in that list
				place = -1
				for k in (ci[1] as Array).size():
					if int(ci[1][k]) == int(grank[i]):
						place = k
				if place < 0:
					continue
			var nm := "EdgeCapV68_%d_%d" % [int(ci[0]), place]
			for h in holders:
				var c := (h as Node).get_node_or_null(NodePath(nm)) as CollisionShape3D
				if c == null or c.disabled:
					continue
				if mode != "whole":
					var at := c.transform.origin
					if c.shape is ConvexPolygonShape3D:
						var pts := (c.shape as ConvexPolygonShape3D).points
						var sum := Vector3.ZERO
						for q in pts:
							sum += q
						at = c.transform * (sum / maxf(1.0, float(pts.size())))
					var lx := (inv * at).x
					if not ((mode == "E" and lx >= end_x) or (mode == "W" and lx <= -end_x)):
						continue
				c.set_deferred("disabled", true)
				stats.caps_disabled += 1


## Q3-A collar deck STAND-IN, per built hex at the corner: its inner sector between its two wall edges, r 2.75-3.6 m, solid plinth segments blended
## from one edge's deck height to the other's, an outer rail on round posts. Shapes are plain boxes and cylinders (no slivers).
func _collar(sk: Dictionary) -> Node3D:
	var edges := {}   ## ring -> [[dir2, deck_top, side2]]
	var c := Vector2(float(sk.x), float(sk.z))
	var tops: Dictionary = CS.val("deck_top_m", {})
	for e in sk.set:
		if String(e[1]) == "whole":
			continue
		var i := int(e[0])
		var w: Dictionary = cfg.walls[i]
		var kind := String(w["kind"])
		if not tops.has(kind):
			continue   # the wall itself: the deck piece on the same edge carries the height and side
		var xf: Transform3D = xfs[i]
		var d := (Vector2(xf.origin.x, xf.origin.z) - c).normalized()
		var n3: Vector3 = xf.basis * Vector3(0, 0, -1)   # the deck lies at the piece's local -z (BOX_CORE_WALK_DECK c z -0.69)
		var ring := String(w["ring"])
		if not edges.has(ring):
			edges[ring] = []
		edges[ring].append([d, float(tops[kind]), Vector2(n3.x, n3.z).normalized()])
	var r0 := float((CS.val("collar_r", [2.75, 3.6]) as Array)[0])
	var r1 := float((CS.val("collar_r", [2.75, 3.6]) as Array)[1])
	var seg := deg_to_rad(float(CS.val("collar_seg_deg", 15.0)))
	var clear := deg_to_rad(float(CS.val("collar_edge_clear_deg", 5.5)))
	var rail_h := float(CS.val("collar_rail_h_m", 1.0))
	var rail_t := float(CS.val("collar_rail_t_m", 0.06))
	var post_r := float(CS.val("collar_post_r_m", 0.06))
	var shroud_h := float(CS.val("collar_shroud_h_m", 2.45))
	var gy: float = socket_world(sk).y
	var root := Node3D.new()
	root.name = "CollarV68_" + String(sk.key).replace(",", "_").replace(".", "p").replace("-", "m")
	add_child(root)
	var body := StaticBody3D.new()
	body.name = "CollarBody"
	body.collision_layer = 1
	body.collision_mask = 0
	body.set_meta(META, "collar")
	root.add_child(body)
	var boxes: Array = []   ## [Transform3D, size] (the rail)
	var posts: Array = []   ## [Vector3 centre, height]
	var ramp := PackedVector3Array()   ## the walk surface triangles
	for ring in edges:
		var es: Array = edges[ring]
		if es.size() != 2:
			continue
		var a: Array = es[0]
		var b: Array = es[1]
		var s := signf((a[0] as Vector2).x * (a[2] as Vector2).y - (a[0] as Vector2).y * (a[2] as Vector2).x)   # sweep from edge a toward its deck side
		var ang_a := atan2((a[0] as Vector2).y, (a[0] as Vector2).x)
		var ang_b := atan2((b[0] as Vector2).y, (b[0] as Vector2).x)
		var span := fposmod((ang_b - ang_a) * s, TAU)
		var usable := span - 2.0 * clear
		if usable <= 0.0:
			continue
		# CS1 ADD1 nav: the collar's footprint (the whole inner sector, turret base edge to the rail) for the soldier grid
		var np := PackedVector2Array()
		var nk := maxi(2, ceili(rad_to_deg(span) / 10.0))
		var rin := float((CS.val("classes", {}) as Dictionary).get("ctr01", {}).get("base_r_m", 2.72))
		for k in nk + 1:
			var an := ang_a + s * span * float(k) / float(nk)
			np.append(c + Vector2(cos(an), sin(an)) * (r1 + rail_t))
		for k in range(nk, -1, -1):
			var an := ang_a + s * span * float(k) / float(nk)
			np.append(c + Vector2(cos(an), sin(an)) * rin)
		(sk["collar_polys"] as Array).append(np)
		# the walk surface: ONE smooth ramp (a trimesh: top, inner and outer sides, two ends), height straight from one deck to the other along
		# the arc. Stepped plinth boxes locked the capsule against the turret base at their riser corners (3 of 64 walks, cloud CS-WALK).
		var nst := maxi(2, ceili(rad_to_deg(usable) / 3.0))
		var pts: Array = []   ## per step: [inner top, outer top, inner foot, outer foot]
		for k in nst + 1:
			var f := float(k) / float(nst)
			var an := ang_a + s * (clear + f * usable)
			var dv := Vector3(cos(an), 0, sin(an))
			var h := lerpf(float(a[1]), float(b[1]), f)
			var base := Vector3(c.x, gy, c.y)
			pts.append([base + dv * r0 + Vector3(0, h, 0), base + dv * (r1 + rail_t) + Vector3(0, h, 0), base + dv * r0, base + dv * (r1 + rail_t), base + dv * r0 + Vector3(0, shroud_h, 0)])
		for k in nst:
			var p0: Array = pts[k]
			var p1: Array = pts[k + 1]
			ramp.append_array([p0[0], p0[1], p1[1], p0[0], p1[1], p1[0]])   # top
			ramp.append_array([p0[2], p0[4], p1[4], p0[2], p1[4], p1[2]])   # inner side: the shroud, ground to shroud_h (keeps heads out from under the turret's head ring)
			ramp.append_array([p0[1], p0[3], p1[3], p0[1], p1[3], p1[1]])   # outer side
		for e2 in [pts[0], pts[nst]]:
			ramp.append_array([e2[2], e2[3], e2[1], e2[2], e2[1], e2[0]])   # ends
			posts.append([Vector3((e2[2] as Vector3).x, gy + shroud_h * 0.5, (e2[2] as Vector3).z), shroud_h])   # the shroud's upright end edge: a true cylinder (sharp upright edges lock)
		# the outer rail: only where no deck comes in (a deck crosses the ring up to its own rail line, deck_rail_lat_m from the wall, MEASURED
		# BOX_CORE_WALK_RAIL z -1.07): from that angle on each side, so the deck rails and the collar rail meet and the decks walk straight in
		var skip := maxf(clear, asin(clampf(float(CS.val("deck_rail_lat_m", 1.07)) / r1, 0.0, 1.0)))
		var rspan := span - 2.0 * skip
		if rspan > 0.0:
			var nr := maxi(1, ceili(rspan / seg))
			var wr := rspan / float(nr)
			for k in nr:
				var am := ang_a + s * (skip + (float(k) + 0.5) * wr)
				var hr := lerpf(float(a[1]), float(b[1]), clampf((skip + (float(k) + 0.5) * wr - clear) / usable, 0.0, 1.0))
				var rad2 := Vector3(cos(am), 0, sin(am))
				var tan2 := Vector3(-sin(am), 0, cos(am))
				var rail_at := Vector3(c.x, gy, c.y) + rad2 * (r1 + rail_t * 0.5)   # the rail stands just outside the walk ring (r0..r1 stays walkable)
				boxes.append([Transform3D(Basis(rad2, Vector3.UP, tan2), rail_at + Vector3(0, hr + rail_h * 0.5, 0)), Vector3(rail_t, rail_h, 2.0 * r1 * sin(wr * 0.5))])
			for k in nr + 1:
				var ap := ang_a + s * (skip + float(k) * wr)
				var hp := lerpf(float(a[1]), float(b[1]), clampf((skip + float(k) * wr - clear) / usable, 0.0, 1.0))
				posts.append([Vector3(c.x, gy, c.y) + Vector3(cos(ap), 0, sin(ap)) * (r1 + rail_t * 0.5) + Vector3(0, hp + rail_h * 0.5, 0), rail_h])
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	var bm := BoxMesh.new()
	bm.size = Vector3.ONE
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.42, 0.44, 0.42)   # stand-in grey (Astra's collar replaces it)
	bm.material = mat
	mm.mesh = bm
	mm.instance_count = boxes.size()
	for k in boxes.size():
		var bx: Array = boxes[k]
		var sh := BoxShape3D.new()
		sh.size = bx[1]
		var ow := body.create_shape_owner(body)
		body.shape_owner_add_shape(ow, sh)
		body.shape_owner_set_transform(ow, bx[0])
		mm.set_instance_transform(k, (bx[0] as Transform3D) * Transform3D(Basis.from_scale(bx[1]), Vector3.ZERO))
	var mmi := MultiMeshInstance3D.new()
	mmi.multimesh = mm
	root.add_child(mmi)
	if not ramp.is_empty():
		var cc := ConcavePolygonShape3D.new()
		cc.backface_collision = true   # both sides solid (as the Anvil wall chunks)
		cc.set_faces(ramp)
		var owr := body.create_shape_owner(body)
		body.shape_owner_add_shape(owr, cc)
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		for v in ramp:
			st.add_vertex(v)
		st.generate_normals()
		st.set_material(mat)
		var rm := MeshInstance3D.new()
		rm.name = "CollarRamp"
		rm.mesh = st.commit()
		root.add_child(rm)
		stats.collar_ramps = int(stats.get("collar_ramps", 0)) + 1
	for p in posts:
		var cy := CylinderShape3D.new()   # a true cylinder: an upright sharp edge locks the player capsule (CTR01_FORT / GB3c lesson)
		cy.radius = post_r
		cy.height = float(p[1])
		var ow := body.create_shape_owner(body)
		body.shape_owner_add_shape(ow, cy)
		body.shape_owner_set_transform(ow, Transform3D(Basis.IDENTITY, p[0]))
	stats.collar_boxes += boxes.size()
	return root


# ---- build any time: ghost, arc fan, snap, place --------------------------------------------------------------------------------------------------------

func _bind_key() -> void:
	if InputMap.has_action(ACTION):
		return
	var key := String(CS.val("build_key", "B"))
	var code := OS.find_keycode_from_string(key)
	if code == KEY_NONE:
		return
	InputMap.add_action(ACTION)
	var ev := InputEventKey.new()
	ev.physical_keycode = code
	InputMap.action_add_event(ACTION, ev)


## the nearest socket to a point (xz) within snap_m that can take a CTR-01 now (free, or holding a wreck); null if none
func nearest_free(p: Vector3):
	var best = null
	var bd := float(CS.val("snap_m", 10.0))
	var org: Vector3 = layout.position
	for sk in sockets:
		var d := Vector2(org.x + float(sk.x) - p.x, org.z + float(sk.z) - p.z).length()
		if d <= bd and _free(sk):
			bd = d
			best = sk
	return best


func _free(sk: Dictionary) -> bool:
	var i := int(sk.turret)
	if i < 0:
		return true
	var ft = _ft()
	return ft != null and i < ft.turrets.size() and String(ft.turrets[i].state) == "wreck"


func _ft():
	var n: Node = layout
	while n != null:
		if n.has_meta("fortturret_v68_node"):
			var f = n.get_meta("fortturret_v68_node")
			return f if f != null and is_instance_valid(f) else null
		n = n.get_parent()
	var w = load(FTC).cur_ref   # the live turret node (fortturret.gd ADD2), when the layout is not under the game survival tagged
	var f2 = w.get_ref() if w != null else null
	return f2 if f2 != null and is_instance_valid(f2) else null


## why a socket can't take a turret of `kind` now ("" = it can). CS1 ADD10: a gate corner refuses every kind.
func refuse_reason(sk, kind := "ctr01") -> String:
	if sk == null:
		return "no free corner in reach"
	if bool(sk.get("gate", false)) and CS.control() != "gatebuild":
		return GATE_WHY
	if not BUILD_KINDS.has(kind):
		return "unknown turret type " + kind
	if not _free(sk):
		return "taken"
	if _keepout_hit(sk):
		return "building inside the keep-out"
	return ""


func _keepout_hit(sk: Dictionary) -> bool:
	var at := socket_world(sk)
	var q := PhysicsShapeQueryParameters3D.new()
	var cy := CylinderShape3D.new()
	cy.radius = float(CS.val("keepout_r_m", 3.85))
	cy.height = float(CS.val("keepout_h_m", 6.0))
	q.shape = cy
	q.transform = Transform3D(Basis.IDENTITY, at + Vector3(0, cy.height * 0.5 + 0.05, 0))
	q.collision_mask = 1
	for h in get_world_3d().direct_space_state.intersect_shape(q, 32):
		var c = h.get("collider")
		if c is Node and String((c as Node).name) == "AnvilBody":   # a building's own collision (anvil_layout.gd)
			return true
	return false


## the firing arc at a socket: rays every arc_step_deg at the class muzzle height to arc_range_m against the world (layer 1). {clear_deg, widest_deg, rays}
func arc_at(sk: Dictionary, exclude: Array = []) -> Dictionary:
	var at := socket_world(sk)
	at.y += base_lift(sk) + float((CS.val("classes", {}) as Dictionary).get("ctr01", {}).get("muzzle_y_m", 3.94))
	var step := float(CS.val("arc_step_deg", 2.0))
	var rng := float(CS.val("arc_range_m", 150.0))
	var sp := get_world_3d().direct_space_state
	var rays: Array = []
	var n := int(round(360.0 / step))
	var clear := 0
	for k in n:
		var a := deg_to_rad(float(k) * step)
		var d := Vector3(cos(a), 0, sin(a))
		var q := PhysicsRayQueryParameters3D.create(at + d * 3.1, at + d * rng, 1, exclude)   # from just outside the head swing (r 3.0)
		var h := sp.intersect_ray(q)
		var dist := rng if h.is_empty() else (h.position as Vector3).distance_to(at)
		rays.append(dist)
		if h.is_empty():
			clear += 1
	var widest := 0
	var run := 0
	for k in n * 2:
		if float(rays[k % n]) >= rng:
			run += 1
			widest = maxi(widest, mini(run, n))
		else:
			run = 0
	return {"clear_deg": clear * step, "widest_deg": widest * step, "rays": rays, "at": at}


func begin_build() -> void:
	building = true
	if ghost == null:
		ghost = Node3D.new()
		ghost.name = "BuildGhostV68"
		add_child(ghost)
		var art: Dictionary = load("res://fps/v68/fortturret/loader.gd").val("art", {})
		var dir := String(load("res://fps/v68/fortturret/loader.gd").val("art_dir", "res://assets/c2/ctr01_v68/"))
		if ResourceLoader.exists(dir + String(art.get("far", ""))):
			var m: Node3D = (load(dir + String(art.far)) as PackedScene).instantiate()
			ghost.add_child(m)
		fan = MeshInstance3D.new()
		fan.name = "ArcFan"
		fan.mesh = ImmediateMesh.new()
		add_child(fan)
	ghost.visible = true
	fan.visible = true
	ghost_sock = null


func end_build() -> void:
	building = false
	if ghost != null:
		ghost.visible = false
		fan.visible = false
	var lb := get_node_or_null("BuildWhyV68")
	if lb != null:
		(lb as Node3D).visible = false


## move the ghost for an aim point (world): snap to the nearest free socket (nosnap red: the raw point), refresh the fan when the socket changes
func update_ghost(aim: Vector3) -> void:
	if not building:
		return
	var sk = nearest_free(aim)
	var gk = nearest_gate(aim)   # CS1 ADD10: aiming at a gate corner shows the refusal there, not a snap to a corner further off
	if gk != null and (sk == null or _dist(gk, aim) < _dist(sk, aim)):
		sk = gk
	if CS.control() == "nosnap":
		ghost_at = aim   # red control only: no snap
		ghost_ok = "" if sk != null else "no free corner in reach"
		if ghost != null:
			ghost.global_position = aim
		ghost_sock = sk
		return
	if sk == null or sk != ghost_sock:
		ghost_sock = sk
		ghost_ok = refuse_reason(sk)
		if sk != null:
			ghost_at = socket_world(sk) + Vector3(0, base_lift(sk), 0)
			ghost.global_transform = Transform3D(Basis(Vector3.UP, deg_to_rad(float(sk.rest_yaw_deg))), ghost_at)
			ghost_arc = arc_at(sk)
			_draw_fan(ghost_arc, ghost_ok == "")
		else:
			ghost_arc = {}
			(fan.mesh as ImmediateMesh).clear_surfaces()
		_why_label()
	if ghost != null:
		ghost.visible = sk != null


## CS1 ADD10 (Claude1 6253099812): the refusal in words over the fan ("Gate corner: no turrets", "taken", ...); hidden when the corner can take it
func _why_label() -> void:
	var lb := get_node_or_null("BuildWhyV68") as Label3D
	if lb == null:
		lb = Label3D.new()
		lb.name = "BuildWhyV68"
		lb.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		lb.no_depth_test = true
		lb.fixed_size = true
		lb.pixel_size = 0.0015
		lb.font_size = 32
		lb.outline_size = 8
		lb.modulate = Color(1.0, 0.75, 0.3)
		add_child(lb)
	lb.text = ghost_ok
	lb.visible = building and ghost_ok != "" and ghost_sock != null
	if lb.visible:
		lb.global_position = ghost_at + Vector3(0, 5.0, 0)


func _draw_fan(arc: Dictionary, ok: bool) -> void:
	var im := fan.mesh as ImmediateMesh
	im.clear_surfaces()
	var rays: Array = arc.get("rays", [])
	if rays.is_empty():
		return
	var at: Vector3 = arc.at
	var n := rays.size()
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mat.vertex_color_use_as_albedo = true
	im.surface_begin(Mesh.PRIMITIVE_TRIANGLES, mat)
	var rng := float(CS.val("arc_range_m", 150.0))
	var fan_r := 25.0   # the fan drawn to 25 m (readable from the ghost); a ray stopped nearer shows its stop
	for k in n:
		var a0 := TAU * float(k) / float(n)
		var a1 := TAU * float(k + 1) / float(n)
		var clear := float(rays[k]) >= rng
		var r := fan_r if clear else minf(fan_r, float(rays[k]))
		var col := (Color(0.2, 0.9, 0.3, 0.35) if ok else Color(0.9, 0.6, 0.2, 0.35)) if clear else Color(0.9, 0.15, 0.1, 0.35)
		for v in [at, at + Vector3(cos(a0), 0, sin(a0)) * r, at + Vector3(cos(a1), 0, sin(a1)) * r]:
			im.surface_set_color(col)
			im.surface_add_vertex(v - fan.global_position)
	im.surface_end()


## place a CTR-01 where the ghost stands; returns the turret index or -1 (refused: the reason in ghost_ok)
func confirm_build() -> int:
	if not building:
		return -1
	if CS.control() == "nosnap":   # red control only: a turret at the raw aim point, on no socket
		var ft0 = _ft()
		if ft0 == null:
			return -1
		var t0: Dictionary = ft0._build(ft0.turrets.size(), "nosnap", Vector3.ZERO, {}, ghost_at, 0.0)
		if t0.is_empty():
			return -1
		ft0._add(t0)
		stats.placed += 1
		end_build()
		return int(t0.idx)
	if ghost_sock == null or ghost_ok != "":
		stats.refused += 1
		return -1
	var ft = _ft()
	if ft == null:
		stats.refused += 1
		return -1
	var idx: int = ft.add_at_socket(ghost_sock, "", true)   # CS1 ADD8b: built in play: staged over frames
	if idx < 0:
		stats.refused += 1
		return -1
	stats.placed += 1
	end_build()
	return idx


func _process(_dt: float) -> void:
	if not _nav_pending.is_empty() and _nav() != null:   # CS1 ADD1: the director's nav came after the sockets were filled
		var w: Array = _nav_pending.duplicate()
		_nav_pending.clear()
		for sk in w:
			nav_block(sk)
	if not InputMap.has_action(ACTION):
		return
	if Input.is_action_just_pressed(ACTION):
		if not building:
			begin_build()
		else:
			confirm_build()
			end_build()
	if building:
		var cam := get_viewport().get_camera_3d() if get_viewport() != null else null
		if cam != null:
			var from := cam.global_position
			var dir := -cam.global_basis.z
			var rng := float(CS.val("aim_range_m", 250.0))
			var h := get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(from, from + dir * rng, 1))
			update_ghost(h.position if not h.is_empty() else from + dir * rng)


func summary() -> Dictionary:
	var s := stats.duplicate()
	var occ: Array = []
	for sk in sockets:
		if int(sk.turret) >= 0:
			occ.append(String(sk.key))
	s["occupied_keys"] = occ
	return s
