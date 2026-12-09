extends RefCounted
class_name MammothFloor
## GB3b (Claude1 23:26Z 7 Dec): the Mammoth's floor map for the game's squads, behind the greybox's switch (mammoth_greybox_v68) and the data
## key squad_floor. Fiction: a video game.
##
## Why not a ship floor (fps/v61/floor/nav_r7.gd + fps/v66/floorwalk): one nav per world, and in the desert the desert's walk grids win
## (fps/v61/floor/nav_factory.gd make). So the Mammoth's floor lies OVER the desert's nav: a few marked lines in nav_desert.gd and deswalk.gd
## (APPLY.md) ask here first and get null when the point is not on a Mammoth, so everything else runs as today.
##
## Data: Mammoth_GB_FLOOR.bin beside the greybox models, baked by tests/v68/mammoth/bake_floor.gd from the walk collision. Refused when stale
## (its stamp is the sha256 of the walk model and the meta it was baked from). Two maps: bay doors down, and up (travel); the walker uses the
## one that matches the doors now (down only when every plate is fully down).
## Planning: A* on 1 m coarse pieces (integer costs, ties by id: the same query gives the same path), the jump links are coarse edges; then
## the fine 0.25 m floors string-pull the coarse chain. From the sand: the search runs from the goal out to the gate (a floor on the outer
## ring) with the least inside cost + straight line to the start; the desert's own find_path does the sand leg (guarded: no recursion).
## Walking (the floor-walk rules: placed by the map, never slid by physics): 0.4 m sub-steps, each must cross only joined floors with
## clearance >= the body's radius and end where clearance - distance from the floor's centre >= it; a refused step slides along the wall
## (turned 30, 60, 90 deg, then the larger axis, then the other). On a jump link's end, heading across it, the
## body walks onto the end and plays the game's jump (7 m/s up, gravity 18) as a scripted arc. Off the outer ring the desert walk has him again.
## Positions are kept in the Mammoth's frame, so riders move with the hull.

const SCHEMA := "mammoth_floor_v68/1"
const FILE := "Mammoth_GB_FLOOR.bin"
const MAGIC := "MMFLOOR1"
const T_HULL := 0
const T_GROUND := 1
const T_RAMP := 2
const T_TURRET := 3
const NO := 255
const OUT := 254
const DX := [1, 0, -1, 0, 1, -1, -1, 1]
const DZ := [0, 1, 0, -1, 1, 1, -1, -1]
const SUB_M := 0.4
const PULL := [24, 16, 12, 8, 6, 4, 3, 2, 1]
const JUMP_NEAR_M := 1.2      ## how near a link's end a body heading across it starts for the jump
const JUMP_V := 7.0           ## the game's infantry jump (fps/data/tuning.json, 28 Nov source)
const JUMP_G := 18.0
const TAKE_IN_M := 0.5        ## a ground soldier is taken this far inside the outer ring (released at the ring: no back and forth)
const BLOBS := ["off", "y", "tag", "nbl", "wd", "col", "cid", "crep", "coff", "cadj", "cw", "gates"]

static var live: Array = []        ## MammothFloor of every Mammoth in the game with a floor
static var _data := {}             ## dir -> Data, or a String: why there is none
static var _inner := false         ## the desert's own sand legs run through the same hooks: they must not come back here
static var last_why := ""
static var dbg: Array = []
## the paths this floor gave out in the last few physics frames, by where they start (the brain asks from the soldier's own feet): the next
## walk tick of a soldier standing there takes it as his plan, so a refused step goes back to the corner the brain cut (it moves on to the
## next point 0.7 m before each one) instead of feeling its way round
static var _recent := {}
## CS1 ADD8b (Claude1 03:59Z ruling 2: deck mouths 0.60-0.70 m, an Elite does not fit): bodies wider than a sheet's plan (def radius_m over
## PLAN_R_M), by 1 m cell: Vector2i -> [radius, physics frame, position]. Written by walk() (every map soldier's tick), read by path_or_null(),
## whose caller (nav_desert find_path_cls) does not say who asks: the brain asks from the soldier's own feet.
static var _wide := {}
const PLAN_R_M := 0.31   ## a body up to this radius fits every plan a sheet gives (the sheets plan for 0.30)
const PLAN_META := "mm_plan_v68"   # tests only: when a caller sets dbg = [true], each sub-step's branch is appended
## gauge controls only (never set in the game): nojump (walk into the step) | nowall (need 0) | nolink (no jump edges in the planner) |
## guardflat | guardback (GB3c guard post markers, see make_guard_markers)
static var control := OS.get_environment("REACH_MAMMOTH_FLOOR_CONTROL").to_lower()
static var stats := {"queries": 0, "us_total": 0, "us_max": 0, "refused": 0, "coarse_expanded": 0, "lines": 0, "fine_astar": 0, "taken": 0,
	"released": 0, "jumps": 0, "steps": 0, "slides": 0, "steers": 0, "corners": 0, "corners_direct": 0, "blocked": 0, "regrid": 0, "pushed": 0}


class Grid:
	var name := ""
	var nx := 0
	var nz := 0
	var x0 := 0.0
	var z0 := 0.0
	var cell := 0.25
	var off := PackedInt32Array()
	var y := PackedFloat32Array()
	var tag := PackedByteArray()
	var nbl := PackedByteArray()
	var wd := PackedByteArray()
	var col := PackedInt32Array()
	var cid := PackedInt32Array()
	var crep := PackedInt32Array()
	var coff := PackedInt32Array()
	var cadj := PackedInt32Array()
	var cw := PackedInt32Array()
	var gates := PackedInt32Array()
	var gate_of := {}              ## coarse id -> gate floor
	var links: Array = []          ## {a, b: Vector3, na, nb, ca, cb, cost}
	var link_at := {}              ## Vector2i(from coarse, to coarse) -> [link index, 0 a->b | 1 b->a]
	var comp := [PackedInt32Array(), PackedInt32Array()]   ## coarse id -> connected piece: [with the jump links, without]
	var gate_comp := [{}, {}]      ## pieces that hold a gate (reach the sand), same two ways
	var astar: AStar3D = null      ## the coarse graph in the engine's own A* (built on first use)
	var astar_turret := true       ## the turret's floors are open in it
	var astar_links := true        ## the jump links are joined in it
	var fines := {}                ## fine A* sub-paths between two floors (same reason, same clearing)
	var lines := {}                ## planned straight lines between two floors: (a, b, need) -> free; most queries pull between the same pieces
	                               ## (the pieces' floors are fixed), so a warm map plans several times faster. Cleared when the turret turns


class Data:
	var dir := ""
	var hdr := {}
	var grids := {}
	var blockers: Array = []       ## PackedVector2Array, Mammoth frame (x, z)
	var ymax := 0.0


class MS:
	var f = null
	var gname := ""
	var node := -1
	var p := Vector3.ZERO          ## feet, Mammoth frame
	var mode := 0                  ## 0 walk, 1 onto a link's end, 2 jump
	var ja := Vector3.ZERO
	var jb := Vector3.ZERO
	var jt := 0.0
	var jT := 0.0
	var jnode := -1
	var last_world := Vector3.INF
	var jumps := 0
	var rb := 0.3                  ## the body's radius (its def.radius_m)
	var route := PackedInt32Array()  ## a way round a corner on the floor (centre to centre), while the asked direction holds
	var ri := 0
	var rdir := Vector2.ZERO


var m: Node3D = null
var data: Data = null
var need_cm := 30
## planned lines keep this much room where there is any (a 0.3 m body with 5 cm to spare); only where nothing wider goes through (the med
## bay aisle between the surgery table and a bed, 0.85 m) do they use the bake's need (the body's own radius)
const COMFORT_CM := 35
var comfort_cm := 35
var _obst := {}                    ## nav instance id -> [obstacle ids]
## CS1 ADD8: how near his feet must be to a link end's height to start its jump. 0.4 on the Mammoth (unchanged); the CS-1 collar sheets set 0.15,
## because their steps (0.385 m firing step) are lower than 0.4: at 0.4 a soldier on the step counted as standing at the sand end below it
var link_dy := 0.4
var body_slack := 0.0   ## CS1 ADD8: a corner deck sheet lets a body brush this far (m) into the clearance blend (Mammoth keeps 0)
var planned_only := false   ## CS1 ADD8 corner sheets: a plan it cannot make falls back to the desert walk (null), and it takes only bodies it planned for (Mammoth keeps false)
var _obst_xf := Transform3D()


## ---- loading ------------------------------------------------------------------------------------------------------

static func stamp_of(dir: String) -> Dictionary:
	return {"walk": FileAccess.get_sha256(dir + "Mammoth_GB_WALK.glb"), "meta": FileAccess.get_sha256(dir + "mammoth_greybox_meta.json")}


static func load_data(dir: String):
	if _data.has(dir): return _data[dir]
	var r = _read(dir)
	_data[dir] = r
	return r


static func forget() -> void:
	_data.clear()


static func _read(dir: String):
	var path := dir + FILE
	if not FileAccess.file_exists(path): return "no floor file (%s)" % path
	var f := FileAccess.open_compressed(path, FileAccess.READ, FileAccess.COMPRESSION_ZSTD)
	if f == null: return "cannot open " + path
	if f.get_buffer(MAGIC.length()).get_string_from_ascii() != MAGIC: return "not a floor file"
	var hl := f.get_32()
	var hdr = JSON.parse_string(f.get_buffer(hl).get_string_from_utf8())
	if not hdr is Dictionary or String(hdr.get("schema", "")) != SCHEMA: return "wrong schema"
	var now := stamp_of(dir)
	var was: Dictionary = hdr.get("stamp", {})
	if String(was.get("walk", "")) != String(now.walk) or String(was.get("meta", "")) != String(now.meta):
		return "stale: baked from other walk files (re-run bake_floor.gd)"
	var blobs := []
	var nblob := 0
	for gname in hdr.grids: nblob += (hdr.grids[gname].blobs as Dictionary).size()
	for i in nblob:
		var n := f.get_32()
		blobs.append(f.get_buffer(n))
	f.close()
	var d := Data.new()
	d.dir = dir
	d.hdr = hdr
	for poly in hdr.get("blockers", []):
		var pv := PackedVector2Array()
		for k in range(0, (poly as Array).size(), 2): pv.append(Vector2(float(poly[k]), float(poly[k + 1])))
		d.blockers.append(pv)
	for gname in hdr.grids:
		var gm: Dictionary = hdr.grids[gname]
		var g := Grid.new()
		g.name = gname
		g.nx = int(hdr.nx)
		g.nz = int(hdr.nz)
		g.x0 = float(hdr.x0)
		g.z0 = float(hdr.z0)
		g.cell = float(hdr.cell)
		for k in BLOBS:
			var spec: Array = gm.blobs[k]
			var b: PackedByteArray = blobs[int(spec[0])]
			match String(spec[2]):
				"u8": g.set(k, b)
				"f32": g.set(k, b.to_float32_array())
				_: g.set(k, b.to_int32_array())
		for i in g.gates.size(): g.gate_of[g.cid[g.gates[i]]] = g.gates[i]
		for li in (gm.links as Array).size():
			var L: Dictionary = gm.links[li]
			var Lk := {"name": String(L.name), "a": Vector3(L.a[0], L.a[1], L.a[2]), "b": Vector3(L.b[0], L.b[1], L.b[2]), "na": int(L.na),
				"nb": int(L.nb), "ca": int(L.ca), "cb": int(L.cb), "cost": int(L.cost)}
			g.links.append(Lk)
			g.link_at[Vector2i(Lk.ca, Lk.cb)] = [li, 0]
			g.link_at[Vector2i(Lk.cb, Lk.ca)] = [li, 1]
		for v in g.y: d.ymax = maxf(d.ymax, v)
		for nl in 2: _label(g, nl)
		d.grids[gname] = g
	return d


## connected pieces of the coarse graph (so a query with no way at all is refused at once, not by searching everything)
static func _label(g: Grid, nolink: int) -> void:
	var nc := g.crep.size()
	var lab := PackedInt32Array()
	lab.resize(nc)
	lab.fill(-1)
	var k := 0
	for c0 in nc:
		if lab[c0] >= 0: continue
		lab[c0] = k
		var st := [c0]
		while not st.is_empty():
			var c: int = st.pop_back()
			for e in range(g.coff[c], g.coff[c + 1]):
				var t := g.cadj[e]
				if lab[t] >= 0 or (nolink == 1 and g.link_at.has(Vector2i(c, t))): continue
				lab[t] = k
				st.append(t)
		k += 1
	g.comp[nolink] = lab
	var gc := {}
	for n in g.gates: gc[lab[g.cid[n]]] = true
	g.gate_comp[nolink] = gc


## the greybox calls this when it is built (cfg squad_floor): the floor of this Mammoth, or null (why in last_why)
static func attach(mm: Node3D, dir: String) -> MammothFloor:
	var d = load_data(dir)
	if d is String:
		last_why = d
		push_warning("MAMMOTH FLOOR: squads get no floor on the Mammoth: " + String(d))
		return null
	var posts_now := int(mm.get("counts").get("posts", 0)) if mm.get("counts") is Dictionary else 0
	if int(d.hdr.get("rail_posts", 0)) != posts_now:   # GB3c: the rail-end posts change the room round every rail end
		last_why = "stale: baked with %d rail-end posts, the Mammoth has %d (re-run bake_floor.gd)" % [int(d.hdr.get("rail_posts", 0)), posts_now]
		push_warning("MAMMOTH FLOOR: squads get no floor on the Mammoth: " + last_why)
		return null
	var mf := MammothFloor.new()
	mf.m = mm
	mf.data = d
	for gname in d.grids: mf._coarse(d.grids[gname])   # the coarse A* graphs now (~20 ms each), not on a soldier's first order
	mf.need_cm = 0 if control == "nowall" else int(d.hdr.need_cm)
	mf.comfort_cm = 0 if control == "nowall" else maxi(mf.need_cm, COMFORT_CM)
	live.append(mf)
	mm.tree_exiting.connect(mf.detach)
	mf.make_guard_markers()
	last_why = ""
	return mf


## GB3c (Claude1 01:24Z 8 Dec): the bake's guard posts (bake_floor.gd _guard_posts) as Marker3D children of the Mammoth, so they ride with
## the hull: GUARD_<space>_<k>, standing on the post's floor, -Z the way it faces (level); metas space, label, deck, kind, clearance_m; group
## GUARD_GROUP. DATA ONLY: nothing in the game reads them yet (a later job can hand them to the squad's guard planner, squad_v58.gd
## _plan_guard, in place of the desert's cover points on a deck). Gauge controls (never set in the game): guardflat puts them at y 0 (what the
## squad code does to a post off r7 today), guardback turns them round.
const GUARD_GROUP := "mammoth_guard_post_v68"

func make_guard_markers() -> int:
	for c in m.get_children():
		if (c as Node).is_in_group(GUARD_GROUP):
			m.remove_child(c)
			c.queue_free()
	var n := 0
	for q in data.hdr.get("guard_posts", []):
		var mk := Marker3D.new()
		mk.name = String(q.name)
		var f := Vector3(float(q.face[0]), 0.0, float(q.face[1]))
		if control == "guardback": f = -f
		var p := Vector3(float(q.p[0]), 0.0 if control == "guardflat" else float(q.p[1]), float(q.p[2]))
		mk.transform = Transform3D(Basis.looking_at(f, Vector3.UP), p)
		for k in ["space", "label", "deck", "kind"]: mk.set_meta(k, String(q[k]))
		mk.set_meta("clearance_m", float(q.clr_cm) / 100.0)
		mk.add_to_group(GUARD_GROUP)
		m.add_child(mk)
		n += 1
	return n


func detach() -> void:
	live.erase(self)
	for nid in _obst:
		var nav = instance_from_id(nid)
		if nav != null:
			for id in _obst[nid]: nav.remove_obstacle(id)
	_obst.clear()


## ---- where things are ---------------------------------------------------------------------------------------------

func xf() -> Transform3D:
	return m.global_transform


func grid_name() -> String:
	if not bool(m.want_ramps_down): return "travel"
	for nm in m.FOLD:
		if absf(float(m.value[nm]) - float(m.pose(nm, "down"))) > 1e-3: return "travel"
	return "down"


func grid() -> Grid:
	return data.grids[grid_name()]


func _turret_home() -> bool:
	return absf(wrapf(float(m.value.get("TURRET_MAIN", 0.0)), -PI, PI)) < 0.01


func _ok(g: Grid, n: int, need := -1) -> bool:
	return g.wd[n] >= (need_cm if need < 0 else need) and (g.tag[n] != T_TURRET or _turret_home())


func _cok(g: Grid, c: int) -> bool:
	return g.tag[g.crep[c]] != T_TURRET or _turret_home()


func lpos(g: Grid, n: int) -> Vector3:
	var ci := g.col[n]
	return Vector3(g.x0 + (ci % g.nx + 0.5) * g.cell, g.y[n], g.z0 + (ci / g.nx + 0.5) * g.cell)


## inside this Mammoth's map (Mammoth frame); `inset` > 0 asks for that far inside the outer ring
func inside_local(lp: Vector3, inset := 0.0) -> bool:
	var g: Grid = data.grids["down"]
	return lp.x >= g.x0 + inset and lp.z >= g.z0 + inset and lp.x < g.x0 + g.nx * g.cell - inset and lp.z < g.z0 + g.nz * g.cell - inset \
		and lp.y > -3.0 and lp.y < data.ymax + 3.0


static func at(wp: Vector3, inset := 0.0) -> MammothFloor:
	for f in live:
		var mf: MammothFloor = f
		if not is_instance_valid(mf.m) or not mf.m.is_inside_tree(): continue
		if mf.inside_local(mf.xf().affine_inverse() * wp, inset): return mf
	return null


## the floor at lp: in its column, the one nearest lp.y within dy a body can stand on; else (rings > 0) the nearest such floor round it
func resolve(g: Grid, lp: Vector3, dy: float, rings := 3, ground_only := false) -> int:
	var ix0 := int(floor((lp.x - g.x0) / g.cell))
	var iz0 := int(floor((lp.z - g.z0) / g.cell))
	var best := -1
	var bd := INF
	for r in rings + 1:
		for dz in range(-r, r + 1):
			for dx in range(-r, r + 1):
				if maxi(absi(dx), absi(dz)) != r: continue
				var ix := ix0 + dx
				var iz := iz0 + dz
				if ix < 0 or iz < 0 or ix >= g.nx or iz >= g.nz: continue
				var ci := iz * g.nx + ix
				for j in range(g.off[ci], g.off[ci + 1]):
					if ground_only and g.tag[j] != T_GROUND: continue
					var ddy := absf(g.y[j] - lp.y)
					if (not ground_only and ddy > dy) or not _ok(g, j): continue
					var q := lpos(g, j)
					var dd := Vector2(q.x - lp.x, q.z - lp.z).length() + ddy * 0.5
					if dd < bd - 1e-6:
						bd = dd
						best = j
		if best >= 0: return best
	return best


## a feet point on floor n: lp itself when it lies in n's column, else n's column centre
func _on(g: Grid, n: int, lp: Vector3) -> Vector3:
	var q := lpos(g, n)
	if absf(lp.x - q.x) <= g.cell * 0.5 and absf(lp.z - q.z) <= g.cell * 0.5: return Vector3(lp.x, q.y, lp.z)
	return q


func _nb(g: Grid, n: int, d: int) -> int:
	var l := g.nbl[n * 8 + d]
	if l >= OUT: return -1
	return g.off[g.col[n] + DX[d] + DZ[d] * g.nx] + l


## ---- planning ----------------------------------------------------------------------------------------------------

## coarse A* (the engine's AStar3D on the coarse pieces; a step costs the distance between the pieces' floors, the jump links included).
## to_gate: the goal is any gate not in `ban`, reached through one extra point at `target` (outside) joined from every gate, so the search
## minimises inside + straight line to the target. Returns the chain of coarse ids from cs to the goal (empty: none).
func _castar(g: Grid, cs: int, cg: int, target: Vector3, to_gate: bool, ban: Dictionary) -> PackedInt32Array:
	var a := _coarse(g)
	var chain := PackedInt32Array()
	if a.is_point_disabled(cs): return chain
	var goal := cg
	var nc := g.crep.size()
	if to_gate:
		goal = nc   # the outside target: one point joined one way from every gate (built with the graph), moved to the target each query
		a.set_point_position(goal, Vector3(target.x, 0.0, target.z))
		for c in ban: a.disconnect_points(int(c), goal, false)
	var ids := a.get_id_path(cs, goal)
	if to_gate:
		for c in ban: a.connect_points(int(c), goal, false)
	stats.coarse_expanded += ids.size()
	for k in ids.size():
		if to_gate and k == ids.size() - 1: break
		chain.append(int(ids[k]))
	return chain


func _coarse(g: Grid) -> AStar3D:
	if g.astar == null:
		var a := AStar3D.new()
		var nc := g.crep.size()
		a.reserve_space(nc + 1)
		# a piece with no roomy floor (all under COMFORT_CM: an aisle the body only just fits) costs 4x to cross: used only where needed
		for c in nc: a.add_point(c, lpos(g, g.crep[c]), 1.0 if g.wd[g.crep[c]] >= comfort_cm else 4.0)
		for c in nc:
			for k in range(g.coff[c], g.coff[c + 1]):
				var e := g.cadj[k]
				if e > c: a.connect_points(c, e, true)
		a.add_point(nc, Vector3.ZERO)
		for gn in g.gates: a.connect_points(g.cid[gn], nc, false)
		g.astar = a
		g.astar_turret = true
		g.astar_links = true
	var tur := _turret_home()
	if tur != g.astar_turret:
		g.lines.clear()
		g.fines.clear()
		for c in g.crep.size():
			if g.tag[g.crep[c]] == T_TURRET: g.astar.set_point_disabled(c, not tur)
		g.astar_turret = tur
	var lk := control != "nolink"
	if lk != g.astar_links:
		for L in g.links:
			if lk: g.astar.connect_points(int(L.ca), int(L.cb), true)
			else: g.astar.disconnect_points(int(L.ca), int(L.cb), true)
		g.astar_links = lk
	return g.astar


func _h(g: Grid, c: int, target: Vector3, plan: bool) -> int:
	var p := lpos(g, g.crep[c])
	return int(Vector2(p.x - target.x, p.z - target.z).length() * 100.0) if plan else int(p.distance_to(target) * 100.0)


## the fine path over a coarse chain, from floor ns to floor ne: [[Vector3 local, kind]] with kind "" or "jump" (a link's far end)
func _fine(g: Grid, chain: PackedInt32Array, ns: int, ne: int) -> Array:
	var segs := [[ns]]
	var jumps := []
	for k in range(1, chain.size()):
		var c0 := chain[k - 1]
		var c1 := chain[k]
		var la = g.link_at.get(Vector2i(c0, c1))
		if la != null:
			var L: Dictionary = g.links[int(la[0])]
			var from: int = L.na if int(la[1]) == 0 else L.nb
			var to: int = L.nb if int(la[1]) == 0 else L.na
			(segs[-1] as Array).append(from)
			jumps.append([L.a if int(la[1]) == 0 else L.b, L.b if int(la[1]) == 0 else L.a])
			segs.append([to])
		else:
			(segs[-1] as Array).append(ne if k == chain.size() - 1 else g.crep[c1])
	if (segs[-1] as Array)[-1] != ne: (segs[-1] as Array).append(ne)
	var allow := {}   # the chain's pieces and their neighbours: room to go round a tight middle of a piece (a rail end on a landing)
	for c in chain:
		allow[c] = true
		for k in range(g.coff[c], g.coff[c + 1]): allow[g.cadj[k]] = true
	var out := []
	for si in segs.size():
		var nodes := _pull(g, segs[si], allow)
		if nodes.is_empty(): return []
		# not pulled again: where the fine search put floor by floor points (round a rail end, through a door) the brain (next point at
		# 0.7 m) follows the curve; a pulled corner there sends it straight at the rail
		for k in nodes.size():
			var p := lpos(g, nodes[k])
			if si > 0 and k == 0:
				out.append([jumps[si - 1][1], "jump"])        # the link's far end, exact
			elif si < segs.size() - 1 and k == nodes.size() - 1:
				out.append([jumps[si][0], "link"])            # the link's near end, exact
			else:
				out.append([p, ""])
	return out


func _pull(g: Grid, anchors: Array, allow := {}) -> Array:
	var out := [anchors[0]]
	var i := 0
	var last := anchors.size() - 1
	while i < last:
		var moved := false
		for need in [comfort_cm, need_cm]:
			var tried := {}
			# roomy lines as long as they go; a tight line (the body's own radius) only to the next anchor
			for s in (PULL if need == comfort_cm else [1]):
				var j: int = mini(i + int(s), last)
				if j <= i or tried.has(j): continue
				tried[j] = true
				if _line_nodes(g, anchors[i], anchors[j], need):
					out.append(anchors[j])
					i = j
					moved = true
					break
			if moved or need == need_cm: break
		if not moved:
			var sub := _astar_fine(g, anchors[i], anchors[i + 1], allow)
			if sub.is_empty(): return []
			for k in range(1, sub.size()): out.append(sub[k])
			i += 1
	return out


func _line_nodes(g: Grid, a: int, b: int, need := -1) -> bool:
	var key := (a * 262144 + b) * 4 + (0 if need < 0 else (1 if need == need_cm else (2 if need == comfort_cm else 3)))
	if key % 4 != 3:
		var hit = g.lines.get(key)
		if hit != null: return hit
	var pa := lpos(g, a)
	var pb := lpos(g, b)
	var ok := _trace(g, a, Vector2(pa.x, pa.z), Vector2(pb.x, pb.z), need) == b
	if key % 4 != 3:
		if g.lines.size() > 200000: g.lines.clear()
		g.lines[key] = ok
	return ok


## walk the floors from floor n0 (at local plan point pa) straight to plan point pb, column by column, over joined floors a body can stand
## on. The floor at pb, -1 if refused, -2 if the line leaves the map over the outer ring (onto the desert)
func _trace(g: Grid, n0: int, pa: Vector2, pb: Vector2, need := -1) -> int:
	stats.lines += 1
	var fx := (pa.x - g.x0) / g.cell
	var fz := (pa.y - g.z0) / g.cell
	var tx := (pb.x - g.x0) / g.cell
	var tz := (pb.y - g.z0) / g.cell
	var ix := g.col[n0] % g.nx
	var iz := g.col[n0] / g.nx
	var ex := int(floor(tx))
	var ez := int(floor(tz))
	var ddx := tx - fx
	var ddz := tz - fz
	var sx := 1 if ddx > 0 else -1
	var sz := 1 if ddz > 0 else -1
	var tmx := INF
	var tmz := INF
	var tdx := INF
	var tdz := INF
	if absf(ddx) > 1e-9:
		tdx = 1.0 / absf(ddx)
		tmx = ((ix + 1) - fx if sx > 0 else fx - ix) * tdx
	if absf(ddz) > 1e-9:
		tdz = 1.0 / absf(ddz)
		tmz = ((iz + 1) - fz if sz > 0 else fz - iz) * tdz
	var n := n0
	var guard := 0
	# a line through a column corner (within 1/1000 of a column: float32 feet a few metres out are not exact) takes the diagonal join,
	# so a body going centre to centre between diagonal floors is not refused by a wall column it only touches at the corner
	var tie := 1e-3 / maxf(Vector2(ddx, ddz).length(), 1e-9)
	while (ix != ex or iz != ez) and guard < 4096:
		guard += 1
		var d := -1
		if absf(tmx - tmz) < tie:
			if tmx > 1.0: break
			d = (4 if sz > 0 else 7) if sx > 0 else (5 if sz > 0 else 6)
			ix += sx
			iz += sz
			tmx += tdx
			tmz += tdz
		elif tmx < tmz:
			if tmx > 1.0: break
			d = 0 if sx > 0 else 2
			ix += sx
			tmx += tdx
		else:
			if tmz > 1.0: break
			d = 1 if sz > 0 else 3
			iz += sz
			tmz += tdz
		var l := g.nbl[n * 8 + d]
		if l == OUT: return -2
		if l == NO: return -1
		n = g.off[g.col[n] + DX[d] + DZ[d] * g.nx] + l
		if not _ok(g, n, need): return -1
	if ix != ex or iz != ez: return -1
	return n


## A* on floors, only inside the coarse pieces of the chain (the pull's fallback when two neighbours see no straight line); a floor under
## COMFORT_CM costs extra, so it keeps off the walls where the pieces leave room
func _astar_fine(g: Grid, a: int, b: int, allow := {}) -> Array:
	var key := a * 262144 + b
	var hit = g.fines.get(key)
	if hit != null: return hit   # a sub-path found before between the same two floors is still a walkable one
	var sub := _astar_fine_run(g, a, b, allow)
	if g.fines.size() > 20000: g.fines.clear()
	g.fines[key] = sub
	return sub


func _astar_fine_run(g: Grid, a: int, b: int, allow: Dictionary) -> Array:
	stats.fine_astar += 1
	var ca := g.cid[a]
	var cb := g.cid[b]
	var inside := allow.size() > 0
	var gs := {a: 0}
	var came := {}
	var heap := []
	var pb := lpos(g, b)
	_hpush(heap, [int(lpos(g, a).distance_to(pb) * 100.0), a])
	while not heap.is_empty():
		var top: Array = _hpop(heap)
		var u: int = top[1]
		if u == b:
			var path := [b]
			while came.has(path[-1]): path.append(came[path[-1]])
			path.reverse()
			return path
		var gu: int = gs[u]
		if int(top[0]) != gu + int(lpos(g, u).distance_to(pb) * 100.0): continue
		for d in 8:
			var v := _nb(g, u, d)
			if v < 0 or not _ok(g, v) or (g.cid[v] != ca and g.cid[v] != cb and not (inside and allow.has(g.cid[v]))): continue
			var ng := gu + (25 if d < 4 else 35) + (60 if g.wd[v] < comfort_cm else 0)   # keeps off the walls where it can
			if ng < int(gs.get(v, 0x3fffffff)):
				gs[v] = ng
				came[v] = u
				_hpush(heap, [ng + int(lpos(g, v).distance_to(pb) * 100.0), v])
	return []


## from local la to local lb on this map: [[local point, kind]] (the first is la's floor), [] when none
func plan_local(la: Vector3, lb: Vector3) -> Array:
	var g := grid()
	var na := resolve(g, la, 0.6)
	var nb := resolve(g, lb, 0.6)
	if na < 0 or nb < 0 or g.cid[na] < 0 or g.cid[nb] < 0: return []
	var L: PackedInt32Array = g.comp[1 if control == "nolink" else 0]
	if L[g.cid[na]] != L[g.cid[nb]]: return []
	var chain := _castar(g, g.cid[na], g.cid[nb], lpos(g, nb), false, {})
	if chain.is_empty(): return []
	return _fine(g, chain, na, nb)


## from inside to the best gate toward `toward` (local, outside): [path, gate floor]; tries `tries` gates when `ok_gate` says no
func plan_to_gate(la: Vector3, toward: Vector3, ban: Dictionary) -> Array:
	var g := grid()
	var na := resolve(g, la, 0.6)
	if na < 0 or g.cid[na] < 0: return []
	var li := 1 if control == "nolink" else 0
	if not (g.gate_comp[li] as Dictionary).has((g.comp[li] as PackedInt32Array)[g.cid[na]]): return []
	var chain := _castar(g, g.cid[na], -1, toward, true, ban)
	if chain.is_empty(): return []
	var gate: int = g.gate_of[chain[-1]]
	var path := _fine(g, chain, na, gate)
	return [] if path.is_empty() else [path, gate, chain[-1]]


func _world(pts: Array, skip_first: bool) -> PackedVector3Array:
	var X := xf()
	var out := PackedVector3Array()
	for k in pts.size():
		if skip_first and k == 0: continue
		out.append(X * (pts[k][0] as Vector3))
	return out


static func _reversed(pts: Array) -> Array:
	# a path walked the other way: link ends swap their kinds
	var out := []
	for k in range(pts.size() - 1, -1, -1):
		var kind: String = pts[k][1]
		out.append([pts[k][0], "link" if kind == "jump" else ("jump" if kind == "link" else "")])
	return out


## ---- the hooks (APPLY.md): each returns null when the point is not on a Mammoth, and the caller goes on as today -------------

## nav_desert.gd find_path_cls, soldier class: the path from a to b when either end is on a Mammoth (empty = refused)
static func path_or_null(nav, a: Vector3, b: Vector3):
	if _inner or live.is_empty(): return null
	var fa := at(a)
	var fb := at(b)
	if fa == null and fb == null: return null
	var t0 := Time.get_ticks_usec()
	stats.queries += 1
	for f in [fa, fb]:
		if f != null: (f as MammothFloor).ensure_obstacles(nav)
	var out := PackedVector3Array()
	if fa != null and fa == fb:
		var X := fa.xf().affine_inverse()
		out = fa._world(fa.plan_local(X * a, X * b), true)
	elif fb != null and fa == null:
		out = fb._sand_to(nav, a, b)
	elif fa != null and fb == null:
		out = fa._to_sand(nav, a, b)
	else:
		var leg1 := fa._to_sand(nav, a, fb.xf() * fb.lpos(fb.grid(), fb.grid().gates[0]))
		if not leg1.is_empty():
			out = leg1
			out.append_array(fb._sand_to(nav, leg1[-1], b))
	if not out.is_empty() and control != "nowidth" and ((fa != null and fa.planned_only) or (fb != null and fb.planned_only)):
		var rw := _wide_at(a)   # CS1 ADD8b: a corner sheet's plan must fit the body that asks, or it is not given (the desert walk, as before)
		if rw > 0.0:
			for f in [fa, fb]:
				if f != null and not (f as MammothFloor).fits_path(out, rw):
					stats["too_wide"] = int(stats.get("too_wide", 0)) + 1
					out = PackedVector3Array()
					break
	if out.is_empty():
		stats.refused += 1
		if (fa != null and fa.planned_only) or (fb != null and fb.planned_only):
			_remember(a, PackedVector3Array())   # CS1 ADD8: whoever asked from here drops any old plan of ours
			stats["fallback"] = int(stats.get("fallback", 0)) + 1
			return null   # a corner sheet that cannot join the two ends: the desert walk, as before the sheet
	else: _remember(a, out)
	var us := Time.get_ticks_usec() - t0
	stats.us_total += us
	stats.us_max = maxi(int(stats.us_max), us)
	return out


## CS1 ADD8b: the radius of a wide body standing within 0.6 m of p in the last 30 physics frames (0 = none: a plan body)
static func _wide_at(p: Vector3) -> float:
	if _wide.is_empty(): return 0.0
	var fr := Engine.get_physics_frames()
	if _wide.size() > 256:
		for k in _wide.keys():
			if fr - int(_wide[k][1]) > 30: _wide.erase(k)
	var r := 0.0
	var c := Vector2i(floori(p.x), floori(p.z))
	for dz in range(-1, 2):
		for dx in range(-1, 2):
			var e = _wide.get(c + Vector2i(dx, dz))
			if e != null and fr - int(e[1]) <= 30 and Vector2((e[2] as Vector3).x - p.x, (e[2] as Vector3).z - p.z).length() <= 0.6:
				r = maxf(r, float(e[0]))   # two bodies on one spot: the wider decides (a Marine there may lose the deck; nobody jams)
	return r


## CS1 ADD8b: every point of a world path (every 0.125 m) that lies on this sheet's raised floors has room for a body of radius rw
## (the same room test the walker uses: _room >= radius - body_slack). The sand round the corner is the desert's: not checked here.
func fits_path(path: PackedVector3Array, rw: float) -> bool:
	var g := grid()
	var X := xf().affine_inverse()
	for i in range(1, path.size()):
		var a: Vector3 = X * path[i - 1]
		var b: Vector3 = X * path[i]
		var n := maxi(1, int(ceil(a.distance_to(b) / 0.125)))
		for k in n + 1:
			var q := a.lerp(b, float(k) / float(n))
			var r := resolve(g, q, 0.6, 1)
			if r < 0 or g.tag[r] == T_GROUND: continue
			if _room(g, r, q) < rw - body_slack: return false
	return true


static func _pkey(p: Vector3) -> Vector3i:
	return Vector3i(roundi(p.x * 100.0), roundi(p.y * 100.0), roundi(p.z * 100.0))


static func _remember(a: Vector3, path: PackedVector3Array) -> void:
	var fr := Engine.get_physics_frames()
	if _recent.size() > 64:
		for k in _recent.keys():
			if fr - int(_recent[k][1]) > 3: _recent.erase(k)
	var k := _pkey(a)
	var e = _recent.get(k)
	if e != null and fr - int(e[1]) <= 3 and e[0] != path:
		_recent[k] = [null, fr]   # two soldiers on the same spot asked for different ways: whose is whose is not known, neither gets one
		return
	_recent[k] = [path, fr]


## the plan a soldier standing at p was just given (the brain's own waypoints), else null
static func _plan_at(p: Vector3):
	if _recent.is_empty(): return null
	var e = _recent.get(_pkey(p))
	if e == null or e[0] == null or Engine.get_physics_frames() - int(e[1]) > 3: return null
	return e[0]


func _ground_leg(nav, a: Vector3, b: Vector3) -> PackedVector3Array:
	_inner = true
	var p: PackedVector3Array = nav.find_path(a, b)
	_inner = false
	return p


func _sand_to(nav, a: Vector3, b: Vector3) -> PackedVector3Array:
	var X := xf()
	var Xi := X.affine_inverse()
	var ban := {}
	for t in 3:
		var r := plan_to_gate(Xi * b, Xi * a, ban)
		if r.is_empty(): return PackedVector3Array()
		var gate_w: Vector3 = X * lpos(grid(), int(r[1]))
		var leg := _ground_leg(nav, a, gate_w) if Vector2(a.x - gate_w.x, a.z - gate_w.z).length() > 0.3 else PackedVector3Array()
		if leg.is_empty() and Vector2(a.x - gate_w.x, a.z - gate_w.z).length() > 0.3:
			ban[int(r[2])] = true
			continue
		var out := leg
		if out.is_empty() or out[-1].distance_to(gate_w) > 0.05: out.append(gate_w)
		out.append_array(_world(_reversed(r[0]), true))
		return out
	return PackedVector3Array()


func _to_sand(nav, a: Vector3, b: Vector3) -> PackedVector3Array:
	var X := xf()
	var Xi := X.affine_inverse()
	var ban := {}
	for t in 3:
		var r := plan_to_gate(Xi * a, Xi * b, ban)
		if r.is_empty(): return PackedVector3Array()
		var gate_w: Vector3 = X * lpos(grid(), int(r[1]))
		var leg := _ground_leg(nav, gate_w, b)
		if leg.is_empty() and Vector2(b.x - gate_w.x, b.z - gate_w.z).length() > 0.3:
			ban[int(r[2])] = true
			continue
		var out := _world(r[0], true)
		out.append_array(leg)
		return out
	return PackedVector3Array()


## nav_desert.gd is_free_pos: on a Mammoth, is there a floor a body can stand on at p (its column, within 0.6 m of p.y)
static func free_or_null(_nav, p: Vector3):
	if live.is_empty(): return null
	var f := at(p)
	if f == null: return null
	var g := f.grid()
	var n := f.resolve(g, f.xf().affine_inverse() * p, 0.6, 0)
	if f.planned_only and (n < 0 or g.tag[n] == T_GROUND): return null   # CS1 ADD8 corner sheet: the sand is the desert grid's
	return n >= 0


## nav_desert.gd nearest_free_cls (soldier) and reach_from_v60: on a Mammoth, the nearest floor a body can stand on
static func nearest_or_null(_nav, p: Vector3):
	if live.is_empty(): return null
	var f := at(p)
	if f == null: return null
	var g := f.grid()
	var n := f.resolve(g, f.xf().affine_inverse() * p, 1.0, 8)
	if f.planned_only and (n < 0 or g.tag[n] == T_GROUND): return null   # CS1 ADD8 corner sheet: the sand is the desert grid's
	return null if n < 0 else f.xf() * f.lpos(g, n)


## nav_desert.gd floor_at: on a Mammoth, the height of the floor nearest p.y in p's column (the squad code asks it for a follow slot or a
## guard post at the leader's height; the desert's own answer is the sand under the hull)
static func floor_or_null(_nav, p: Vector3):
	if _inner or live.is_empty(): return null
	var f := at(p)
	if f == null: return null
	var g := f.grid()
	var n := f.resolve(g, f.xf().affine_inverse() * p, 1000.0, 2)
	return null if n < 0 or g.tag[n] == T_GROUND else (f.xf() * f.lpos(g, n)).y   # on the sand the desert's terrain answers


## the squad code's "keep this place's height" test (squad_v58.gd, commit.gd, mind.gd): true on a Mammoth's map
static func keeps_height(p: Vector3) -> bool:
	return not live.is_empty() and at(p) != null


## the desert's soldier grid closes round the hull (its outer pieces that come within 1.9 m of the sand, both bay door poses), so desert
## paths that only pass by go round it. Again when the hull has moved.
func ensure_obstacles(nav) -> void:
	if nav == null or not nav.has_method("add_obstacle"): return
	var nid: int = nav.get_instance_id()
	var X := xf()
	if _obst.has(nid) and _obst_xf.is_equal_approx(X): return
	if _obst.has(nid):
		for id in _obst[nid]: nav.remove_obstacle(id)
	var ids := []
	for k in data.blockers.size():
		var pv := PackedVector2Array()
		for q in (data.blockers[k] as PackedVector2Array):
			var w: Vector3 = X * Vector3(q.x, 0.0, q.y)
			pv.append(Vector2(w.x, w.z))
		var id := "mammoth_%d_%d" % [m.get_instance_id(), k]
		nav.add_obstacle(id, pv, 0.0)
		ids.append(id)
	_obst[nid] = ids
	_obst_xf = X


## deswalk.gd enter / after_slide: a soldier that starts (or lands) on a Mammoth's floor walks its map. True = taken (caller sets map mode)
static func enter(s, st, nav, _map_mode: int) -> bool:
	if live.is_empty(): return false
	var wp: Vector3 = s.global_position
	var f := at(wp)
	if f == null: return false
	var g := f.grid()
	var n := f.resolve(g, f.xf().affine_inverse() * wp, 0.6, 2)
	if n < 0: return false
	f.ensure_obstacles(nav)
	f._take(s, g, n)
	f._place(s, st, s.get_meta("mm_floor_v68"), nav)
	return true


## nav_desert.gd line_free_cls (soldier): the brain's "straight walk the grid sees free" (brain.gd, over the path budget) must not walk a
## line the desert grid sees under a deck: on a Mammoth only a line over joined floors is free (same Mammoth), else not
static func line_or_null(_nav, a: Vector3, b: Vector3):
	if live.is_empty(): return null
	var fa := at(a)
	var fb := at(b)
	if fa == null and fb == null: return null
	if fa != fb: return false
	var g := fa.grid()
	var Xi := fa.xf().affine_inverse()
	var la := Xi * a
	var lb := Xi * b
	var na := fa.resolve(g, la, 0.6, 1)
	if fa.planned_only:   # CS1 ADD8 corner sheet: a line with a sand end is the desert grid's
		var nb0 := fa.resolve(g, lb, 0.6, 1)
		if na < 0 or nb0 < 0 or g.tag[na] == T_GROUND or g.tag[nb0] == T_GROUND: return null
	if na < 0: return false
	var nb := fa._trace(g, na, Vector2(la.x, la.z), Vector2(lb.x, lb.z), fa.comfort_cm)
	return nb >= 0 and absf(g.y[nb] - lb.y) <= 0.6


## deswalk.gd snap_spawn: a spawn on a Mammoth goes on its nearest floor a body can stand on (not the sand under the deck)
static func snap_or_null(_nav, pos: Vector3):
	return nearest_or_null(_nav, pos)


## deswalk.gd after_slide: a capsule body (thrown, falling) that has settled on a Mammoth's floor for 15 ticks walks its map again.
## True = handled here (on a Mammoth): the caller returns.
static func after_slide(s, st, nav, dt: float, map_mode: int) -> bool:
	if live.is_empty(): return false
	var wp: Vector3 = s.global_position
	var f := at(wp)
	if f == null: return false
	var g := f.grid()
	var n := f.resolve(g, f.xf().affine_inverse() * wp, 0.3, 0)
	if n < 0 or g.tag[n] == T_GROUND: return false   # in the air, or on the sand round and under it: the desert's own rejoin
	if not s.is_on_floor() or absf(s.velocity.y) >= 0.5:
		st.settle = 0
		return true
	st.settle += int(round(dt * 60.0))
	if st.settle >= 15 and enter(s, st, nav, map_mode):
		st.mode = map_mode
		st.settle = 0
	return true


## deswalk.gd step: true = moved here this tick (the caller returns); false = the desert walk moves him as today
static func walk(s, st, nav, dt: float, scale: float) -> bool:
	if live.is_empty(): return false
	var dfw = s.get("def") if s is Object else null   # CS1 ADD8b: a wide body says where it stands (see _wide)
	if dfw is Dictionary and float((dfw as Dictionary).get("radius_m", 0.0)) > PLAN_R_M:
		var wpw: Vector3 = s.global_position
		_wide[Vector2i(floori(wpw.x), floori(wpw.z))] = [float(dfw.radius_m), Engine.get_physics_frames(), wpw]
	var pl = _plan_at(s.global_position)
	if pl != null: s.set_meta(PLAN_META, [pl, 0])
	if s.has_meta(PLAN_META): _track(s)   # every tick, on the sand too: the brain moves on along it wherever he is
	var ms = s.get_meta("mm_floor_v68") if s.has_meta("mm_floor_v68") else null
	if ms == null or ms.f == null or not (ms.f as MammothFloor).m.is_inside_tree():
		var wp: Vector3 = s.global_position
		var f := at(wp, TAKE_IN_M)
		if f == null: return false
		if f.planned_only and not s.has_meta(PLAN_META): return false   # CS1 ADD8: a corner sheet takes only bodies it planned for
		var g := f.grid()
		var lp := f.xf().affine_inverse() * wp
		var n := f.resolve(g, lp, 0.6, 2)   # the floor at his height (off the desert walk: the sand)
		if n < 0: n = f.resolve(g, Vector3(lp.x, 0.0, lp.z), 0.6, 2, true)
		if n < 0: return false
		f.ensure_obstacles(nav)
		f._take(s, g, n)
		stats.taken += 1
		ms = s.get_meta("mm_floor_v68")
	elif (ms.f as MammothFloor).planned_only and ms.mode == 0 and not s.has_meta(PLAN_META) and ms.node >= 0 and (ms.f as MammothFloor).grid().tag[ms.node] == T_GROUND:
		(ms.f as MammothFloor)._release(s)   # CS1 ADD8: on the sand with no plan from this sheet: the desert walk has him
		return false
	return (ms.f as MammothFloor)._step(s, st, ms, nav, dt, scale)


func _take(s, g: Grid, n: int) -> void:
	var ms := MS.new()
	ms.f = self
	var df = s.get("def") if s is Object else null
	if df is Dictionary and (df as Dictionary).has("radius_m"): ms.rb = float(df.radius_m)
	ms.gname = g.name
	ms.node = n
	ms.p = _on(g, n, xf().affine_inverse() * (s.global_position as Vector3))
	s.set_meta("mm_floor_v68", ms)


func _release(s) -> void:
	s.remove_meta("mm_floor_v68")
	stats.released += 1


func _place(s, st, ms: MS, nav) -> Vector3:
	var g := grid()
	var w := xf() * ms.p
	if ms.mode == 0 and ms.node >= 0 and g.tag[ms.node] == T_GROUND and nav != null and nav.has_method("floor_at"):
		_inner = true
		w.y = nav.floor_at(w)   # the sand is the game's terrain, not the bake's flat plane
		_inner = false
	s.global_position = w
	ms.last_world = w
	if st != null:
		st.p = w
		st.last_world = w
	return w


func _step(s, st, ms: MS, nav, dt: float, scale: float) -> bool:
	stats.steps += 1
	var X := xf()
	var Xi := X.affine_inverse()
	var g := grid()
	var dts := dt * scale
	var w0: Vector3 = s.global_position
	if ms.gname != g.name:   # the bay doors moved: the same spot on the other map
		stats.regrid += 1
		var n := resolve(g, ms.p, 0.6, 4)
		if n < 0:
			_release(s)
			return false
		ms.gname = g.name
		ms.node = n
		ms.p = _on(g, n, ms.p)
	if ms.mode == 0 and ms.last_world != Vector3.INF and not w0.is_equal_approx(ms.last_world):
		stats.pushed += 1   # someone else moved him (a spacing push, a cover pop): find his floor again, or keep the old one
		var lp := Xi * w0
		if not inside_local(lp):   # put somewhere else altogether (a respawn): not ours any more
			_release(s)
			return false
		var n := resolve(g, lp, 0.6, 1)
		if n >= 0:
			ms.node = n
			ms.p = _on(g, n, lp)
	var p0 := ms.p
	if ms.mode == 2:
		ms.jt += dts
		var p := _arc_at(ms.ja, ms.jb, minf(ms.jt, ms.jT))
		if ms.jt >= ms.jT:
			ms.mode = 0
			var nl := resolve(g, ms.jb, 0.4, 0)
			ms.node = nl if nl >= 0 else ms.jnode
			p = _on(g, ms.node, ms.jb)
			ms.jumps += 1
		ms.p = p
		_place(s, st, ms, nav)
		_vel(s, X, ms.p - p0, dts)
		if st != null: st.blocked_by = ""
		return true
	if ms.mode == 1:
		var to := Vector3(ms.ja.x - ms.p.x, 0.0, ms.ja.z - ms.p.z)
		var sp := maxf(Vector2(s.velocity.x, s.velocity.z).length(), 2.0) * dts
		var arrived := to.length() <= sp + 1e-4
		if not arrived and _try(g, ms, to.normalized() * sp) < 0:
			if to.length() > 0.5: ms.mode = 0   # cannot get onto the end from here: walk on as asked
			else: arrived = true                # near enough: the jump starts where he stands
		if arrived and ms.mode == 1:
			if to.length() <= sp + 1e-4: ms.p = Vector3(ms.ja.x, ms.p.y, ms.ja.z)
			ms.ja = ms.p
			ms.mode = 2
			ms.jt = 0.0
			ms.jT = _arc_t(ms.ja, ms.jb)
			stats.jumps += 1
		_place(s, st, ms, nav)
		_vel(s, X, ms.p - p0, dts)
		return true
	var lv: Vector3 = Xi.basis * Vector3(s.velocity.x, 0.0, s.velocity.z)
	lv.y = 0.0
	# a jump link: near its end, heading across it -> onto the end, then the arc
	if control != "nojump" and lv.length() > 0.5:
		for L in g.links:
			for k in 2:
				var from: Vector3 = L.a if k == 0 else L.b
				var to: Vector3 = L.b if k == 0 else L.a
				if absf(ms.p.y - from.y) > link_dy: continue
				var off2 := Vector2(ms.p.x - from.x, ms.p.z - from.z)
				if off2.length() > JUMP_NEAR_M: continue
				var across := Vector2(to.x - from.x, to.z - from.z).normalized()
				if Vector2(lv.x, lv.z).normalized().dot(across) < 0.7 or off2.dot(across) > 0.3: continue
				ms.mode = 1
				ms.ja = Vector3(from.x, ms.p.y, from.z)
				ms.jb = to
				ms.jnode = int(L.nb) if k == 0 else int(L.na)
				return _step(s, st, ms, nav, dt, scale)
	var aim := _corner(s, X, Xi)   # the plan point the brain last passed (local), or INF without a plan
	var d := lv * dts
	var nsub := maxi(1, int(ceil(d.length() / SUB_M)))
	var dd := d / float(nsub)
	var blocked := ""
	var want := Vector2(lv.x, lv.z).normalized() if lv.length() > 1e-4 else Vector2.ZERO
	if not ms.route.is_empty() and want.dot(ms.rdir) < 0.5: ms.route = PackedInt32Array()
	for i in nsub:
		if not dbg.is_empty(): dbg.append(["sub", i, ms.p, ms.node, ms.route.size(), ms.ri])
		if not ms.route.is_empty():
			if _follow(g, ms, dd.length()):
				if not dbg.is_empty(): dbg.append(["follow", ms.p])
				continue
			if not dbg.is_empty(): dbg.append(["follow-fail", ms.p, ms.route, ms.ri])
			ms.route = PackedInt32Array()
		var r := _try(g, ms, dd)
		if not dbg.is_empty(): dbg.append(["try", r, ms.p])
		if r == -2:
			# off the outer ring: the desert walk has him from here (this tick's move too)
			_place(s, st, ms, nav)
			_release(s)
			return false
		if r >= 0: continue
		# refused: slide along the wall. The step turned 30, 60, 90 deg either way (the side that ends nearer this tick's goal first),
		# then the larger axis, then the other (deswalk's slide). Narrow stairs and door gaps are one floor wide for a 0.35 m body.
		var ta := Vector3(aim.x - ms.p.x, 0.0, aim.z - ms.p.z) if aim != Vector3.INF else Vector3.ZERO
		if ta.length() > 0.05 and _try(g, ms, ta.normalized() * minf(dd.length(), ta.length())) >= 0:
			# straight back toward the plan's line (traced free when planned): one cheap step, no search
			if not dbg.is_empty(): dbg.append(["to plan direct", ms.p, aim])
			stats.corners_direct += 1
		elif aim != Vector3.INF and _steer(g, ms, dd, aim) and _follow(g, ms, dd.length()):
			if not dbg.is_empty(): dbg.append(["to plan", ms.p, aim, ms.route, ms.ri])
			stats.corners += 1
		elif _steer(g, ms, dd) and _follow(g, ms, dd.length()):
			if not dbg.is_empty(): dbg.append(["steer", ms.p, ms.route, ms.ri])
			stats.steers += 1
		elif _slide(g, ms, dd, p0 + d):
			stats.slides += 1
		else:
			blocked = "wall"
			stats.blocked += 1
			break
	_place(s, st, ms, nav)
	_vel(s, X, ms.p - p0, dts)
	if st != null:
		st.blocked_by = blocked
		st.blocked_n = (int(st.blocked_n) + 1) if blocked != "" else 0
	return true


## round a corner by the floor itself: the floors within STEER_N steps (fine, a body fits) are searched breadth first, the one furthest along
## the asked direction is the aim, and the body steps toward the first floor on the way there. A door frame between him and his next
## waypoint (the brain moves on 0.7 m before each one) is walked round instead of slid along.
const STEER_N := 160
const STEER_FAR_M := 1.5   ## a plain steer stops at the first floor (fewest steps) this far along the asked direction
const DIAG_SIDES := [[0, 1], [2, 1], [2, 3], [0, 3]]   # NE, NW, SW, SE -> its two sides (E N, W N, W S, E S)


## the brain's waypoint index replayed on his plan (the same rule: the next point once within 0.7 m, the last within 0.3 m), and from it the
## point to go back to when his own line is refused: on the plan's line into that waypoint (traced free when planned), 0.6 m ahead of
## where he is level with it; in the Mammoth frame. INF without a plan
static func _track(s) -> void:
	var e: Array = s.get_meta(PLAN_META)
	var pl: PackedVector3Array = e[0]
	var k: int = e[1]
	var w: Vector3 = s.global_position
	while k < pl.size():
		var q := pl[k]
		if Vector2(q.x - w.x, q.z - w.z).length() >= (0.3 if k == pl.size() - 1 else 0.7): break
		k += 1
	if k >= pl.size(): s.remove_meta(PLAN_META)
	else: e[1] = k


func _corner(s, _X: Transform3D, Xi: Transform3D) -> Vector3:
	if not s.has_meta(PLAN_META): return Vector3.INF
	var e: Array = s.get_meta(PLAN_META)
	var pl: PackedVector3Array = e[0]
	var k: int = e[1]
	var w: Vector3 = s.global_position
	if k < 1 or k >= pl.size(): return Vector3.INF
	var a := pl[k - 1]
	var b := pl[k]
	var ab := Vector2(b.x - a.x, b.z - a.z)
	var L := ab.length()
	if L < 1e-4: return Xi * b
	var t := clampf(Vector2(w.x - a.x, w.z - a.z).dot(ab) / L + 0.6, 0.0, L)
	return Xi * a.lerp(b, t / L)


func _steer(g: Grid, ms: MS, dd: Vector3, aim := Vector3.INF) -> bool:
	var len := Vector2(dd.x, dd.z).length()
	if len < 1e-5: return false
	var dir := Vector2(dd.x, dd.z) / len
	var need := _need_body(ms)
	var p2 := Vector2(ms.p.x, ms.p.z)
	var par := {ms.node: -1}
	var q := [ms.node]
	var qi := 0
	var best := -1
	var bp := 0.25
	var to_aim := aim != Vector3.INF   # back to the corner the brain cut: the floor nearest it (nearer than his own)
	if to_aim:
		var c0 := lpos(g, ms.node)
		bp = -(Vector2(c0.x - aim.x, c0.z - aim.z).length() + 0.5 * absf(c0.y - aim.y)) + 0.05
	var done := false
	while qi < q.size() and q.size() < STEER_N and not done:
		var u: int = q[qi]
		qi += 1
		for d in 8:
			var v := _nb(g, u, d)
			if v < 0 or par.has(v) or not _ok(g, v, need): continue
			if d >= 4:   # a diagonal only past two open sides: the body's room at the corner is the blend of all four
				var o1 := _nb(g, u, DIAG_SIDES[d - 4][0])
				var o2 := _nb(g, u, DIAG_SIDES[d - 4][1])
				if o1 < 0 or o2 < 0 or not _ok(g, o1, need) or not _ok(g, o2, need): continue
			par[v] = u
			q.append(v)
			var c := lpos(g, v)
			var pr := (Vector2(c.x, c.z) - p2).dot(dir)
			if to_aim: pr = -(Vector2(c.x - aim.x, c.z - aim.z).length() + 0.5 * absf(c.y - aim.y))
			if pr > bp + 1e-6:
				bp = pr
				best = v
				if (to_aim and bp > -0.2) or (not to_aim and bp >= STEER_FAR_M):   # near enough the corner, or far enough past the wall: stop
					done = true
					break
	if best < 0: return false
	var rt := PackedInt32Array()
	var k := best
	while k != -1:
		rt.append(k)
		k = par[k]
	rt.reverse()   # his own floor first: back to its middle, then centre to centre
	ms.route = rt
	ms.ri = 0
	ms.rdir = dir
	return true


## one sub-step along the route: toward the next floor's centre (several centres if the step reaches past one)
func _follow(g: Grid, ms: MS, len: float) -> bool:
	var left := len
	var moved := false
	while left > 1e-5 and ms.ri < ms.route.size():
		var c := lpos(g, ms.route[ms.ri])
		var to := Vector2(c.x - ms.p.x, c.z - ms.p.z)
		var dl := to.length()
		if dl <= 1e-5:
			ms.ri += 1
			continue
		var st: Vector2 = to / dl * minf(left, dl)
		if _try(g, ms, Vector3(st.x, 0.0, st.y)) < 0: return moved
		moved = true
		left -= st.length()
		if dl <= left + st.length() + 1e-6 and st.length() >= dl - 1e-6: ms.ri += 1
	if ms.ri >= ms.route.size(): ms.route = PackedInt32Array()
	return moved or len <= 1e-5


const SLIDE_ANG := [0.5235988, 1.0471976, 1.5707963]


func _slide(g: Grid, ms: MS, dd: Vector3, goal: Vector3) -> bool:
	for ang in SLIDE_ANG:
		var best := Vector3.INF
		var bd := INF
		for sgn in [1.0, -1.0]:
			var v: Vector3 = dd.rotated(Vector3.UP, float(ang) * sgn) * maxf(cos(float(ang)), 0.5)
			var q := ms.p + v
			if not _fits(g, ms, q): continue
			var dg := Vector2(q.x - goal.x, q.z - goal.z).length()
			if dg < bd - 1e-6:
				bd = dg
				best = v
		if best != Vector3.INF:
			return _try(g, ms, best) >= 0
	var a := Vector3(dd.x, 0, 0) if absf(dd.x) >= absf(dd.z) else Vector3(0, 0, dd.z)
	var b := Vector3(0, 0, dd.z) if absf(dd.x) >= absf(dd.z) else Vector3(dd.x, 0, 0)
	if a.length_squared() > 1e-10 and _try(g, ms, a) >= 0: return true
	return b.length_squared() > 1e-10 and _try(g, ms, b) >= 0


## the body fits at q: every floor crossed has clearance >= its radius, and at q itself clearance - distance from the floor's centre >= it
func _fits(g: Grid, ms: MS, q: Vector3) -> bool:
	var r := _trace(g, ms.node, Vector2(ms.p.x, ms.p.z), Vector2(q.x, q.z), _need_body(ms))
	return r >= 0 and _room(g, r, q) >= ms.rb - body_slack


## how much room a body has at q on floor n: the clearance of the four floor centres round q (n's own and its joined neighbours on the
## same deck; a side that leads nowhere counts 0), blended by distance (bilinear). Clearance is the distance to the nearest wall, so the blend
## is exact beside a straight wall and close near corners; the gauge checks it against the walk collision itself.
func _room(g: Grid, n: int, q: Vector3) -> float:
	if control == "nowall": return 9.0
	var fx := (q.x - g.x0) / g.cell - 0.5
	var fz := (q.z - g.z0) / g.cell - 0.5
	var i0 := int(floor(fx))
	var j0 := int(floor(fz))
	var tx := fx - i0
	var tz := fz - j0
	var ix := g.col[n] % g.nx
	var iz := g.col[n] / g.nx
	var c := [0.0, 0.0, 0.0, 0.0]
	for k in 4:
		var dx: int = i0 + (k & 1) - ix
		var dz: int = j0 + (k >> 1) - iz
		var m2 := n
		if dx != 0 or dz != 0:
			if absi(dx) > 1 or absi(dz) > 1: return 0.0
			m2 = _nb(g, n, DIR_OF[(dz + 1) * 3 + dx + 1])
		c[k] = 0.0 if m2 < 0 else g.wd[m2] / 100.0
	return lerpf(lerpf(c[0], c[1], tx), lerpf(c[2], c[3], tx), tz)


## direction index for a step (dx, dz) in -1..1, as [(dz + 1) * 3 + dx + 1]: E 0, N 1, W 2, S 3, NE 4, NW 5, SW 6, SE 7
const DIR_OF := [6, 3, 7, 2, -1, 0, 5, 1, 4]


func _need_body(ms: MS) -> int:
	if control == "nowall": return 0
	return int(ceil(ms.rb * 100.0)) if body_slack == 0.0 else int(ceil((ms.rb - body_slack) * 100.0 - 0.001))   # Mammoth: as GB3c


func _try(g: Grid, ms: MS, dd: Vector3, room := true) -> int:
	var q := ms.p + dd
	var r := _trace(g, ms.node, Vector2(ms.p.x, ms.p.z), Vector2(q.x, q.z), _need_body(ms))
	if r >= 0 and room and _room(g, r, q) < ms.rb - body_slack: r = -1
	if r >= 0:
		ms.node = r
		ms.p = Vector3(q.x, g.y[r], q.z)
	return r


func _vel(s, X: Transform3D, moved_local: Vector3, dts: float) -> void:
	if dts <= 0.0: return
	var mw: Vector3 = X.basis * moved_local
	var v: Vector3 = s.velocity
	v.x = mw.x / dts
	v.z = mw.z / dts
	v.y = 0.0
	s.velocity = v


## the game's jump as a scripted arc (MammothGreybox.jump_arc / arc_at, copied: no preload cycle)
static func _arc_t(a: Vector3, b: Vector3) -> float:
	var disc := JUMP_V * JUMP_V - 2.0 * JUMP_G * (b.y - a.y)
	return (JUMP_V + sqrt(maxf(disc, 0.0))) / JUMP_G


static func _arc_at(a: Vector3, b: Vector3, t: float) -> Vector3:
	var T := _arc_t(a, b)
	var p := a.lerp(b, clampf(t / T, 0.0, 1.0))
	p.y = a.y + JUMP_V * t - 0.5 * JUMP_G * t * t
	return p


## ---- a small binary heap of [key, id] (ties by id: the same query gives the same answer) ------------------------------

static func _hpush(h: Array, e: Array) -> void:
	h.append(e)
	var i := h.size() - 1
	while i > 0:
		var p := (i - 1) / 2
		if _lt(h[i], h[p]):
			var t = h[i]
			h[i] = h[p]
			h[p] = t
			i = p
		else:
			break


static func _hpop(h: Array) -> Array:
	var top: Array = h[0]
	var last: Array = h.pop_back()
	if not h.is_empty():
		h[0] = last
		var i := 0
		while true:
			var l := i * 2 + 1
			var r := l + 1
			var s := i
			if l < h.size() and _lt(h[l], h[s]): s = l
			if r < h.size() and _lt(h[r], h[s]): s = r
			if s == i: break
			var t = h[i]
			h[i] = h[s]
			h[s] = t
			i = s
	return top


static func _lt(a: Array, b: Array) -> bool:
	return int(a[0]) < int(b[0]) or (int(a[0]) == int(b[0]) and int(a[1]) < int(b[1]))
