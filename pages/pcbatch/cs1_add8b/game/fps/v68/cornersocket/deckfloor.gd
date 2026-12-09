extends RefCounted
## CS1 ADD8 (Costa's go via Claude1 review 6252681704, 01:39Z 9 Dec): a floor sheet for the game's squads on an occupied corner's collar deck, behind
## cornersocket_v68 (data key deck_floor). Fiction: a video game.
##
## Why: map soldiers (fps/v66/desert/deswalk.gd) walk at the TERRAIN height with no physics, so the desert grid can let a squad path across the collar
## (Q3-A) but never puts it ON the deck. The Mammoth greybox solved the same thing (MAMMOTH GB3b/GB3c): a fine floor map that lies OVER the desert nav
## through 10 marked hook lines in nav_desert.gd / deswalk.gd (MammothFloor, fps/v68/mammoth/mammoth_floor.gd). This file reuses that walker as it is:
## each occupied corner with a collar gets its own floor map in MammothFloor.live, so the same hook lines serve both. No new hook line.
##
## Bake (at run time, the physics frame after the turret and its collar are placed: the walls, the decks and the collar differ per corner): a square
## of deck_floor_half_m round the corner in plan, columns every 0.25 m, the same rules as tests/v68/mammoth/bake_floor.gd:
##  - every standable floor in a column (cast down again and again; a hit facing up, slope <= 46 deg, a 0.1 m post 0.25-1.85 m above it free);
##  - the ground is the game's terrain (sim/v66/desert/terrain.gd height_at): a hit within 0.06 m of it is tagged GROUND (the walker puts a body on the
##    sand there at the terrain's own height), and where no collider is hit at the terrain a ground floor is made if its post is free;
##  - next-door floors joined within 0.3 m height when a thin plate between them is free; diagonals when both ways round are; clearance cylinders;
##    1 m coarse blocks; gates = ground floors on the outer ring;
##  - jump links (new here; the Mammoth's came from its meta): a sand floor and a deck floor 0.3-0.8 m higher (never deck to deck or higher up), 0.35-1.0 m apart in plan, both with room for a
##    body, the arc's plate free; one link per pair of coarse pieces, the shortest. That is the step up from the sand onto the firing step (0.385 m)
##    and onto the walkway (0.755 m) where the kit has no rail; the collar ramp joins the two decks by itself.
## Only static bodies count (soldiers and vehicles standing there at bake time are not floors or walls); the terrain's own body is left out of the
## post, plate and cylinder tests (a slope is not a wall).
## Off: deck_floor false, or REACH_CORNERSOCKET_CONTROL=nodeckfloor (red), or no collar on the corner (no wall kit: PC V67S4g layouts), or
## mammoth_floor.gd missing (MAMMOTH GB3b not folded: stats.deckfloor_why says so). Red nodecklink: baked with no jump links.

const MF_PATH := "res://fps/v68/mammoth/mammoth_floor.gd"
const CELL := 0.25
const MAX_DY := 0.3
const NEED_CM := 30
const COMFORT_CM := 35
const BLOCK := 4
const MASK := 1 | 4 | 512
const OCC_LO := 0.25
const OCC_HI := 1.85
const CLR_LO := 0.3
const CLR_R := [5, 10, 15, 20, 25, 30, 35, 40, 45, 50, 60, 70, 80, 100, 130, 160, 200, 250]
const GROUND_EPS := 0.06
const GROUND_ABOVE_M := 0.3   ## a body hit this far over the terrain anywhere in the sheet is kit, not terrain: it stays in the clearance tests
const LINK_R_M := [5.2, 6.2]   ## link ends this far from the corner in plan (GUESS: past the collar r 3.6 and the deck spots squads are sent to, ~4.5 m)
const LINK_GAP_M := 3.0
const LINK_MAX := 4
const BODY_SLACK_M := 0.05   ## MEASURED need: the deck mouth (kit wall tip vs deck rail end) is 0.60-0.70 m (free r 0.30-0.35 by the walk collision), a one-floor diagonal on the 0.25 m grid whose bilinear room blends to ~0.27
const LINK_INSIDE_DEG := 50.0   ## a link's sand end within this of the bisector toward an inside hex centre (the inside wedge is +-60 deg; GUESS margin 10)
const LINK_FROM_DY := 0.15   ## a soldier starts a step's jump only with his feet within this of the end's height (the firing step is 0.385 m)
var stats_old_mf := false
const LINK_DY := [0.3, 0.8]
const LINK_D := [0.35, 1.0]
const NO := 255
const OUT := 254
const DX := [1, 0, -1, 0, 1, -1, -1, 1]
const DZ := [0, 1, 0, -1, 1, 1, -1, -1]
const T_HULL := 0
const T_GROUND := 1


## the node MammothFloor reads as its "Mammoth": its frame, and fixed answers for the Mammoth-only parts (no bay doors, no turret floors, no posts)
class Host:
	extends Node3D
	var want_ramps_down := false
	var FOLD: Array = []
	var value: Dictionary = {}
	var counts: Dictionary = {"posts": 0}
	func pose(_nm, _p) -> float:
		return 0.0


static func mf_script():
	if not ResourceLoader.exists(MF_PATH): return null
	return load(MF_PATH)


var space: PhysicsDirectSpaceState3D
var org := Vector3.ZERO
var nx := 0
var nz := 0
var x0 := 0.0
var z0 := 0.0
var y_top := 6.0
var ray := PhysicsRayQueryParameters3D.new()
var occ := PhysicsShapeQueryParameters3D.new()
var plate_x := PhysicsShapeQueryParameters3D.new()
var plate_z := PhysicsShapeQueryParameters3D.new()
var _cyl := {}
var exclude: Array[RID] = []
var rays := 0
var shapes := 0
var terrain: Callable
## CS1 ADD8b (Claude1 03:59Z: no stutter at placement): the bake runs in slices of at most slice_us of work, one slice per physics frame (0 = in one go,
## the ADD8 way, control deckbakeonce). tree must be set for slicing.
var slice_us := 0
var tree: SceneTree = null
var slices := 0
var slice_max_us := 0
var _t0 := 0


var slice_max_at := ""


var last_slice_us := 0
func _pace(at := "") -> void:
	if slice_us <= 0 or tree == null: return
	var dt := Time.get_ticks_usec() - _t0
	if dt < slice_us: return
	if dt > slice_max_us: slice_max_at = at
	last_slice_us = dt   # CS1 ADD8b: the gauge tags each frame with the work it did
	slice_max_us = maxi(slice_max_us, dt)
	slices += 1
	await tree.physics_frame
	_t0 = Time.get_ticks_usec()


## bake the floor round world point `o` (the corner on the ground): half-size `half` m, floors up to `top` m over o. Returns the grids' fields.
func bake(sp: PhysicsDirectSpaceState3D, o: Vector3, half: float, top: float, ground_h: Callable, links := true, inside_dirs: Array = []) -> Dictionary:
	_inside_dirs = inside_dirs
	space = sp
	org = o
	terrain = ground_h
	x0 = -half
	z0 = -half
	nx = int(ceil(2.0 * half / CELL))
	nz = nx
	y_top = top
	ray.collision_mask = MASK
	ray.hit_from_inside = false
	var bx := BoxShape3D.new()
	bx.size = Vector3(0.1, OCC_HI - OCC_LO, 0.1)
	occ.shape = bx
	occ.collision_mask = MASK
	var px := BoxShape3D.new()
	px.size = Vector3(CELL, OCC_HI - OCC_LO, 0.04)
	plate_x.shape = px
	plate_x.collision_mask = MASK
	var pz := BoxShape3D.new()
	pz.size = Vector3(0.04, OCC_HI - OCC_LO, CELL)
	plate_z.shape = pz
	plate_z.collision_mask = MASK
	_t0 = Time.get_ticks_usec()
	var gd: Dictionary = await _grid(links)
	if Time.get_ticks_usec() - _t0 > slice_max_us: slice_max_at = "end"
	slice_max_us = maxi(slice_max_us, Time.get_ticks_usec() - _t0)
	return gd


var _inside_dirs: Array = []


static func _control() -> String:
	return OS.get_environment("REACH_CORNERSOCKET_CONTROL").strip_edges().to_lower()


static func _inside(p: Vector2, dirs: Array) -> bool:
	if dirs.is_empty(): return true
	for d in dirs:
		if absf(rad_to_deg(p.angle_to(d))) <= LINK_INSIDE_DEG: return true
	return false


func _th(x: float, z: float) -> float:   # the terrain under local (x, z), local height
	return float(terrain.call(org.x + x, org.z + z)) - org.y


## a shape query that touches a static body other than the terrain
func _hits(q: PhysicsShapeQueryParameters3D) -> bool:
	q.exclude = exclude
	shapes += 1
	for h in space.intersect_shape(q, 8):
		if h.collider is StaticBody3D or h.collider is CSGShape3D: return true
	return false


func _free_post(x: float, y: float, z: float) -> bool:
	occ.transform = Transform3D(Basis.IDENTITY, org + Vector3(x, y + (OCC_LO + OCC_HI) * 0.5, z))
	return not _hits(occ)


func _cyl_free(c: Vector3, r_cm: int) -> bool:
	if not _cyl.has(r_cm):
		var q := PhysicsShapeQueryParameters3D.new()
		var cy := CylinderShape3D.new()
		cy.radius = r_cm / 100.0
		cy.height = OCC_HI - CLR_LO
		q.shape = cy
		q.collision_mask = MASK
		_cyl[r_cm] = q
	var qq: PhysicsShapeQueryParameters3D = _cyl[r_cm]
	qq.transform = Transform3D(Basis.IDENTITY, org + c)
	return not _hits(qq)


func _plate_free(xa: float, za: float, d: int, y: float) -> bool:
	var q: PhysicsShapeQueryParameters3D = plate_x if d == 0 else plate_z
	var c := Vector3(xa + CELL * 0.5, y + (OCC_LO + OCC_HI) * 0.5, za) if d == 0 else Vector3(xa, y + (OCC_LO + OCC_HI) * 0.5, za + CELL * 0.5)
	q.transform = Transform3D(Basis.IDENTITY, org + c)
	return not _hits(q)


## the jump's corridor: a thin plate from a to b (plan), from 0.25 m over the higher end to 1.85 m over it
func _arc_free(a: Vector3, b: Vector3) -> bool:
	var hi := maxf(a.y, b.y)
	var d := Vector2(b.x - a.x, b.z - a.z)
	var L := d.length()
	if L < 1e-3: return true
	var q := PhysicsShapeQueryParameters3D.new()
	var sh := BoxShape3D.new()
	sh.size = Vector3(L, OCC_HI - OCC_LO, 0.04)
	q.shape = sh
	q.collision_mask = MASK
	var ax := Vector3(d.x / L, 0, d.y / L)
	var bas := Basis(ax, Vector3.UP, ax.cross(Vector3.UP))
	q.transform = Transform3D(bas, org + Vector3((a.x + b.x) * 0.5, hi + (OCC_LO + OCC_HI) * 0.5, (a.z + b.z) * 0.5))
	return not _hits(q)


func _grid(want_links: bool) -> Dictionary:
	var ncol := nx * nz
	var off := PackedInt32Array()
	off.resize(ncol + 1)
	var ys := PackedFloat32Array()
	var tags := PackedByteArray()
	var ex := {}
	var above := {}
	# 1. floors per column, low to high; the terrain's bodies are found here and left out of the shape tests below
	var cols: Array = []
	cols.resize(ncol)
	for iz in nz:
		for ix in nx:
			await _pace("L224")
			var x := x0 + (ix + 0.5) * CELL
			var z := z0 + (iz + 0.5) * CELL
			var th := _th(x, z)
			var y := y_top
			var hits := []
			for k in 32:
				ray.from = org + Vector3(x, y, z)
				ray.to = org + Vector3(x, th - 0.4, z)
				rays += 1
				var r := space.intersect_ray(ray)
				if r.is_empty(): break
				var hp: Vector3 = (r.position as Vector3) - org
				var ground := absf(hp.y - th) <= GROUND_EPS
				if r.collider is CollisionObject3D:
					var rid := (r.collider as CollisionObject3D).get_rid()
					if ground: ex[rid] = ex.get(rid, true)
					elif hp.y - th > GROUND_ABOVE_M: above[rid] = true   # a kit body that also touches the sand (sills, walk-ups) is no terrain
				if r.collider is StaticBody3D or r.collider is CSGShape3D or ground:
					hits.append([hp.y, (r.normal as Vector3).y, ground])
				if ground: break
				y = hp.y - 0.02
				if y < th - 0.3: break
			cols[iz * nx + ix] = [x, z, th, hits]
	exclude.clear()
	for rid in ex:
		if not above.has(rid): exclude.append(rid)
	for ci in ncol:
		await _pace("L252")
		off[ci] = ys.size()
		var c: Array = cols[ci]
		var found := []
		var ground_seen := false
		for h in c[3]:
			var under: bool = not found.is_empty() and float(found[-1][0]) - float(h[0]) < OCC_HI
			if bool(h[2]): ground_seen = true
			if float(h[1]) >= 0.69 and not under and _free_post(c[0], h[0], c[1]):
				found.append([float(c[2]) if bool(h[2]) else float(h[0]), T_GROUND if bool(h[2]) else T_HULL])
		if not ground_seen:   # no collider at the terrain here (or it lies under a floor): the sand is still a floor where a body fits
			var under: bool = not found.is_empty() and float(found[-1][0]) - float(c[2]) < OCC_HI
			if not under and _free_post(c[0], c[2], c[1]): found.append([float(c[2]), T_GROUND])
		found.reverse()
		for fd in found:
			ys.append(float(fd[0]))
			tags.append(int(fd[1]))
	off[ncol] = ys.size()
	var n := ys.size()
	var col := PackedInt32Array()
	col.resize(n)
	for ci in ncol:
		await _pace("L274")
		for i in range(off[ci], off[ci + 1]): col[i] = ci
	# 2. orthogonal joins
	var nbl := PackedByteArray()
	nbl.resize(n * 8)
	nbl.fill(NO)
	for i in n:
		await _pace("L281")
		var ci := col[i]
		var ix := ci % nx
		var iz := ci / nx
		var x := x0 + (ix + 0.5) * CELL
		var z := z0 + (iz + 0.5) * CELL
		for d in [0, 1]:
			var jx: int = ix + DX[d]
			var jz: int = iz + DZ[d]
			if jx >= nx or jz >= nz:
				if tags[i] == T_GROUND: nbl[i * 8 + d] = OUT
				continue
			var cj := jz * nx + jx
			var best := -1
			var bd := MAX_DY + 1e-4
			for j in range(off[cj], off[cj + 1]):
				var dy := absf(ys[j] - ys[i])
				if dy <= bd:
					bd = dy
					best = j
			if best < 0: continue
			if not _plate_free(x, z, d, maxf(ys[i], ys[best])): continue
			nbl[i * 8 + d] = best - off[cj]
			nbl[best * 8 + d + 2] = i - off[ci]
		if tags[i] == T_GROUND:
			if ix == 0: nbl[i * 8 + 2] = OUT
			if iz == 0: nbl[i * 8 + 3] = OUT
	# 3. diagonals
	for i in n:
		await _pace("L310")
		for d in range(4, 8):
			var a := _nb(nbl, off, col, i, 0 if DX[d] > 0 else 2)
			var b := _nb(nbl, off, col, i, 1 if DZ[d] > 0 else 3)
			if a < 0 or b < 0: continue
			var ab := _nb(nbl, off, col, a, 1 if DZ[d] > 0 else 3)
			var ba := _nb(nbl, off, col, b, 0 if DX[d] > 0 else 2)
			if ab >= 0 and ab == ba: nbl[i * 8 + d] = ab - off[col[ab]]
	# 4. clearance (cm)
	var wd := PackedByteArray()
	wd.resize(n)
	for i in n:
		await _pace("L322")
		var ci := col[i]
		var c := Vector3(x0 + (ci % nx + 0.5) * CELL, ys[i] + (CLR_LO + OCC_HI) * 0.5, z0 + (ci / nx + 0.5) * CELL)
		var lo := -1
		var hi := CLR_R.size()
		while hi - lo > 1:
			var mid := (lo + hi) / 2
			if _cyl_free(c, CLR_R[mid]): lo = mid
			else: hi = mid
		wd[i] = 0 if lo < 0 else CLR_R[lo]
	# 5. coarse nodes: per 1 m block, the connected pieces of floors a 0.3 m body stands on
	var cid := PackedInt32Array()
	cid.resize(n)
	cid.fill(-1)
	var crep := PackedInt32Array()
	var bnx := int(ceil(float(nx) / BLOCK))
	for i in n:
		await _pace("L339")
		if cid[i] >= 0 or wd[i] < NEED_CM: continue
		var c := crep.size()
		var blk := _blk(col[i], bnx)
		var stack := [i]
		cid[i] = c
		var members := []
		while not stack.is_empty():
			var u: int = stack.pop_back()
			members.append(u)
			for d in 8:
				var v := _nb(nbl, off, col, u, d)
				if v < 0 or cid[v] >= 0 or wd[v] < NEED_CM or _blk(col[v], bnx) != blk: continue
				cid[v] = c
				stack.append(v)
		var roomy := members.filter(func(u): return wd[u] >= COMFORT_CM)
		if roomy.is_empty(): roomy = members
		var mid := Vector3.ZERO
		for u in roomy: mid += _pos(ys, col, u)
		mid /= float(roomy.size())
		roomy.sort()
		var best: int = roomy[0]
		var bd := INF
		for u in roomy:
			var dd2 := _pos(ys, col, u).distance_squared_to(mid)
			if dd2 < bd - 1e-9:
				bd = dd2
				best = u
		crep.append(best)
	var nc := crep.size()
	var adj := []
	adj.resize(nc)
	for c in nc: adj[c] = {}
	for i in n:
		await _pace("L373")
		var a := cid[i]
		if a < 0: continue
		for d in 8:
			var j := _nb(nbl, off, col, i, d)
			if j < 0: continue
			var b := cid[j]
			if b < 0 or b == a: continue
			if not adj[a].has(b): adj[a][b] = int(round(_pos(ys, col, crep[a]).distance_to(_pos(ys, col, crep[b])) * 100.0))
	# 6. jump links: lower floor i, higher floor j, 0.3-0.8 m up, 0.35-1.0 m apart in plan, both roomy; per coarse pair the shortest whose arc is free
	var links := []
	var cand := {}   ## Vector2i(ci_lo, ci_hi) -> [[dist, i, j], ...]
	if want_links:
		var rr := int(ceil(LINK_D[1] / CELL))
		for j in n:
			await _pace("links")
			if cid[j] < 0 or wd[j] < COMFORT_CM or tags[j] == T_GROUND: continue   # the high end is on a deck (as below), checked once here
			var cj := col[j]
			var jx := cj % nx
			var jz := cj / nx
			for dz in range(-rr, rr + 1):
				for dx in range(-rr, rr + 1):
					var ix := jx + dx
					var iz := jz + dz
					if ix < 0 or iz < 0 or ix >= nx or iz >= nz: continue
					var dpl := Vector2(dx, dz).length() * CELL
					if dpl < LINK_D[0] or dpl > LINK_D[1]: continue
					var ci2 := iz * nx + ix
					for i in range(off[ci2], off[ci2 + 1]):
						var dy := ys[j] - ys[i]
						if tags[i] != T_GROUND or tags[j] == T_GROUND: continue   # only the sand up onto a deck: no climbing from a deck onto a parapet, a wall top or the turret
						if dy <= LINK_DY[0] or dy > LINK_DY[1] or cid[i] < 0 or wd[i] < COMFORT_CM or cid[i] == cid[j]: continue
						if adj[cid[i]].has(cid[j]): continue   # already joined by walking
						var key := Vector2i(cid[i], cid[j])
						if not cand.has(key): cand[key] = []
						cand[key].append([dpl, i, j])
		# few links, away from the collar: the walker (MammothFloor _step) starts a link's jump whenever a body near one of its ends heads across it,
		# so a link next to where squads walk along a deck fires off their plan. Only ends LINK_R_M from the corner (past the collar and the deck
		# spots), at least LINK_GAP_M apart, at most LINK_MAX: one or two per wall side.
		var keys := cand.keys()
		keys.sort()
		var picked_at: Array = []
		for key in keys:
			if links.size() >= LINK_MAX: break
			var lst: Array = cand[key]
			lst.sort_custom(func(p, q): return p[0] < q[0] or (p[0] == q[0] and (p[1] < q[1] or (p[1] == q[1] and p[2] < q[2]))))
			for e in lst:
				await _pace("L419")
				var pa := _pos(ys, col, int(e[1]))
				var pb := _pos(ys, col, int(e[2]))
				var ra := Vector2(pa.x, pa.z).length()
				var rb := Vector2(pb.x, pb.z).length()
				if minf(ra, rb) < LINK_R_M[0] or maxf(ra, rb) > LINK_R_M[1]: continue
				if not _inside(Vector2(pa.x, pa.z), _inside_dirs): continue   # the sand end inside the base: a cut corner must not let squads in from outside
				var near := false
				for q in picked_at:
					if Vector2(pb.x - q.x, pb.z - q.z).length() < LINK_GAP_M: near = true
				if near: continue
				if not _arc_free(pa, pb): continue
				picked_at.append(pb)
				var ca := cid[int(e[1])]
				var cb := cid[int(e[2])]
				var cost := int(round(pa.distance_to(pb) * 100.0)) + 200
				adj[ca][cb] = cost
				adj[cb][ca] = cost
				links.append({"name": "STEP_%d" % links.size(), "a": [pa.x, pa.y, pa.z], "b": [pb.x, pb.y, pb.z], "na": int(e[1]), "nb": int(e[2]), "ca": ca, "cb": cb, "cost": cost})
				break
	var coff := PackedInt32Array()
	var cadj := PackedInt32Array()
	var cw := PackedInt32Array()
	for c in nc:
		coff.append(cadj.size())
		var ks: Array = adj[c].keys()
		ks.sort()
		for k in ks:
			cadj.append(int(k))
			cw.append(int(adj[c][k]))
	coff.append(cadj.size())
	# 7. gates: ground floors on the outer ring, one per coarse node
	var gates := PackedInt32Array()
	var seen := {}
	for i in n:
		await _pace("L454")
		if tags[i] != T_GROUND or cid[i] < 0 or seen.has(cid[i]): continue
		for d in 4:
			if nbl[i * 8 + d] == OUT:
				seen[cid[i]] = true
				gates.append(i)
				break
	var nground := 0
	for i in n: if tags[i] == T_GROUND: nground += 1
	return {"off": off, "y": ys, "tag": tags, "nbl": nbl, "wd": wd, "col": col, "cid": cid, "crep": crep, "coff": coff, "cadj": cadj, "cw": cw,
		"gates": gates, "links": links, "floors": n, "ground": nground, "coarse": nc}


func _blk(ci: int, bnx: int) -> int: return (ci / nx / BLOCK) * bnx + (ci % nx) / BLOCK

func _pos(ys: PackedFloat32Array, col: PackedInt32Array, i: int) -> Vector3:
	var ci := col[i]
	return Vector3(x0 + (ci % nx + 0.5) * CELL, ys[i], z0 + (ci / nx + 0.5) * CELL)

func _nb(nbl: PackedByteArray, off: PackedInt32Array, col: PackedInt32Array, i: int, d: int) -> int:
	var l := nbl[i * 8 + d]
	if l >= OUT: return -1
	return off[col[i] + DX[d] + DZ[d] * nx] + l


## the baked fields as MammothFloor's Data (one map: no bay doors, so "down" and "travel" are the same) on a Host at o, put live in MammothFloor.
## Returns [host, floor] or [null, why].
func attach(parent: Node, o: Vector3, gd: Dictionary, nm: String) -> Array:
	var MFs = mf_script()
	if MFs == null: return [null, "no " + MF_PATH + " (MAMMOTH GB3b/GB3c not folded): squads get no floor on the collar"]
	var g = MFs.Grid.new()
	g.name = "travel"
	g.nx = nx
	g.nz = nz
	g.x0 = x0
	g.z0 = z0
	g.cell = CELL
	for k in ["off", "y", "tag", "nbl", "wd", "col", "cid", "crep", "coff", "cadj", "cw", "gates"]: g.set(k, gd[k])
	for i in g.gates.size(): g.gate_of[g.cid[g.gates[i]]] = g.gates[i]
	for li in (gd.links as Array).size():
		var L: Dictionary = gd.links[li]
		var Lk := {"name": String(L.name), "a": Vector3(L.a[0], L.a[1], L.a[2]), "b": Vector3(L.b[0], L.b[1], L.b[2]), "na": int(L.na), "nb": int(L.nb),
			"ca": int(L.ca), "cb": int(L.cb), "cost": int(L.cost)}
		g.links.append(Lk)
		g.link_at[Vector2i(Lk.ca, Lk.cb)] = [li, 0]
		g.link_at[Vector2i(Lk.cb, Lk.ca)] = [li, 1]
	var d = MFs.Data.new()
	d.dir = "cornersocket:" + nm
	d.hdr = {"need_cm": NEED_CM, "rail_posts": 0, "guard_posts": [], "cell": CELL}
	for v in g.y: d.ymax = maxf(d.ymax, v)
	for nl in 2: MFs._label(g, nl)
	d.grids["travel"] = g
	d.grids["down"] = g
	var host := Host.new()
	host.name = nm
	parent.add_child(host)
	host.global_transform = Transform3D(Basis.IDENTITY, o)
	var mf = MFs.new()
	mf.m = host
	mf.data = d
	mf._coarse(g)
	mf.need_cm = NEED_CM
	mf.comfort_cm = COMFORT_CM
	if "planned_only" in mf: mf.planned_only = true   # CS1 ADD8 mammoth_floor.gd: wall-crossing asks keep the desert walk (the desert grid has no Anvil walls)
	if "body_slack" in mf: mf.body_slack = 0.0 if _control() == "nodeckslack" else BODY_SLACK_M   # CS1 ADD8 mammoth_floor.gd; an older copy keeps 0 (the deck mouths then refuse a 0.30 m body)
	if "link_dy" in mf: mf.link_dy = LINK_FROM_DY   # mammoth_floor.gd from CS1 ADD8 on; an older copy keeps 0.4 (steps lower than that misfire: stats say so)
	else: stats_old_mf = true
	MFs.live.append(mf)
	host.tree_exiting.connect(mf.detach)
	return [host, mf]
