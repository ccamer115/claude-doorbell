extends SceneTree
## GB3b: the Mammoth's floor map for the game's squads (Mammoth_GB_FLOOR.bin), baked from the greybox's own walk collision.
## Frame: the Mammoth node's local frame (+X port, +Y up, +Z nose, ground y = 0), the same as mammoth_greybox_meta.json.
##
## Columns every CELL m in plan over the hull plus MARGIN m all round. In each column every standable floor is found by casting down again and
## again (a hit facing up, slope up to 46 deg) and kept when a 0.1 m post from 0.25 m to 1.85 m above it touches nothing (headroom for a 1.9 m
## body; low sills under 0.25 m do not block). The sand round the hull is a floor too (tag GROUND): the game puts its own terrain height there.
## Two floors in next-door columns are joined when they differ by at most MAX_DY and a thin plate between the two column centres, from 0.25 m
## to 1.85 m above the higher one, touches nothing (walls, rails and door frames thinner than a cell are found that way). Diagonals are joined
## when both ways round are joined. Clearance per floor: the widest upright cylinder (0.3 m to 1.85 m up) round its centre that touches
## nothing; a body of radius r may stand anywhere in the column where clearance - distance from the centre >= r.
## Coarse layer for the planner: 1 m blocks; one coarse node per connected piece of a block's floors a body of radius NEED can stand on.
## Jump links: meta.links kind "jump" (ground to the side step), both ways. Gates: ground floors on the outer ring (where the desert's walk
## hands a soldier over). Two maps: bay doors down (ramps to the sand) and up (travel). The lift car is not in it and its gates stand shut:
## squads use the stairs. Floors on the turret are tagged: the walker treats them as closed while the turret is turned.
##   godot --headless --fixed-fps 60 --path . --script res://tests/v68/mammoth/bake_floor.gd -- dir=<asset dir> [out=<file>] [red=nolink]
const W = preload("res://tests/v68/mammoth/gb_world.gd")
const MG = preload("res://fps/v68/mammoth/mammoth_greybox.gd")
const MF = preload("res://fps/v68/mammoth/mammoth_floor.gd")
const CELL := 0.25
const MAX_DY := 0.3
const MARGIN := 4.0
const NEED_CM := 30   # the marines are 0.3 m: plan over every floor a 30 cm cylinder fits (the med bay aisle is 0.85 m)
const COMFORT_CM := 35   # see MammothFloor.COMFORT_CM
const BLOCK := 4
const MASK := 1 | 4 | 512
const OCC_LO := 0.25
const OCC_HI := 1.85
const CLR_LO := 0.3    # clearance from 0.3 m over the floor (the body capsule's foot): low seats and benches (0.4 m) count
const CLR_R := [5, 10, 15, 20, 25, 30, 35, 40, 45, 50, 60, 70, 80, 100, 130, 160, 200, 250]
const NO := 255
const OUT := 254
# E, N, W, S, NE, NW, SW, SE (x = +port, z = +nose)
const DX := [1, 0, -1, 0, 1, -1, -1, 1]
const DZ := [0, 1, 0, -1, 1, 1, -1, -1]

var m
var space: PhysicsDirectSpaceState3D
var ray := PhysicsRayQueryParameters3D.new()
var occ := PhysicsShapeQueryParameters3D.new()
var plate_x := PhysicsShapeQueryParameters3D.new()
var plate_z := PhysicsShapeQueryParameters3D.new()
var nx := 0
var nz := 0
var x0 := 0.0
var z0 := 0.0
var y_top := 40.0
var rays := 0
var shapes := 0

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var a := W.args()
	var dir := String(a.get("dir", MG.DIR))
	if not dir.ends_with("/"): dir += "/"
	var out := String(a.get("out", dir + MF.FILE))
	var red := String(a.get("red", ""))
	var t0 := Time.get_ticks_msec()
	W.ground(root, 800.0)
	m = W.mammoth(root, Transform3D.IDENTITY, dir)
	if m == null:
		push_error("FLOOR BAKE: no Mammoth in " + dir)
		quit(2)
		return
	m.set_detail("walk")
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
	var hdr := {"schema": MF.SCHEMA, "job": "MAMMOTH_GB3c", "cell": CELL, "max_dy": MAX_DY, "need_cm": NEED_CM, "block": BLOCK, "clr_cyl": [CLR_LO, OCC_HI],
		"occ": [OCC_LO, OCC_HI], "red": red, "stamp": MF.stamp_of(dir), "frame": "Mammoth local: +X port, +Y up, +Z nose, ground y=0",
		"grids": {}, "baked_utc": Time.get_datetime_string_from_system(true),
		"rail_posts": int(m.counts.get("posts", 0))}   # GB3c: baked with the loader's rail-end posts (their count); attach refuses a mismatch
	var blobs := []
	m.ramps_down(true)
	m.snap()
	_bounds()
	hdr.x0 = x0
	hdr.z0 = z0
	hdr.nx = nx
	hdr.nz = nz
	hdr.blockers = _blockers()
	for gname in ["down", "travel"]:
		m.ramps_down(gname == "down")
		m.snap()
		m.set_detail("walk")
		# the lift is not a squad route (no lift link): the car (it moves) is left out and its three drop gates stand shut, so no floor
		# leads to a shaft lip
		for nm in ["GATE_BAY", "GATE_GANTRY", "GATE_DECKA"]:
			m.value[nm] = float(m.meta.bodies[nm].poses["shut"])
			m.goal[nm] = m.value[nm]
		m.snap()
		for c in (m.bodies["LIFT_CAR"] as Node).get_children():
			if c is CollisionShape3D: (c as CollisionShape3D).disabled = true
		for i in 3: await physics_frame
		space = (m as Node3D).get_world_3d().direct_space_state
		var tg := Time.get_ticks_msec()
		var g := _grid(red)
		g.ms = Time.get_ticks_msec() - tg
		var meta_g := {"nodes": g.y.size(), "coarse": g.crep.size(), "links": g.links, "gates": g.gates.size(), "tags": g.tagn, "ms": g.ms,
			"blobs": {}}
		for k in ["off", "y", "tag", "nbl", "wd", "col", "cid", "crep", "coff", "cadj", "cw", "gates"]:
			var v = g[k]
			var bytes: PackedByteArray = v if v is PackedByteArray else (v.to_byte_array())
			meta_g.blobs[k] = [blobs.size(), bytes.size(), "u8" if v is PackedByteArray else ("f32" if v is PackedFloat32Array else "i32")]
			blobs.append(bytes)
		hdr.grids[gname] = meta_g
		if gname == "down": hdr.guard_posts = _guard_posts(g)   # GB3c: guard posts (data only), from the parked map (bay doors down)
		print("FLOOR BAKE %s: %d floors (%s), %d coarse, %d gates, links %s, %d ms" % [gname, g.y.size(), JSON.stringify(g.tagn), g.crep.size(), g.gates.size(), JSON.stringify(g.links), g.ms])
	print("FLOOR BAKE guard posts: %d in %d spaces" % [(hdr.guard_posts as Array).size(), (hdr.guard_posts as Array).map(func(q): return q.space).reduce(func(acc, s): return acc if acc.has(s) else acc + [s], []).size()])
	hdr.rays = rays
	hdr.shape_queries = shapes
	hdr.bake_s = (Time.get_ticks_msec() - t0) / 1000.0
	var f := FileAccess.open_compressed(out, FileAccess.WRITE, FileAccess.COMPRESSION_ZSTD)
	if f == null:
		push_error("FLOOR BAKE: cannot write " + out)
		quit(3)
		return
	var hb := JSON.stringify(hdr).to_utf8_buffer()
	f.store_buffer(MF.MAGIC.to_ascii_buffer())
	f.store_32(hb.size())
	f.store_buffer(hb)
	for b in blobs:
		f.store_32((b as PackedByteArray).size())
		f.store_buffer(b)
	f.close()
	var sz := FileAccess.get_file_as_bytes(out).size()
	print("FLOOR BAKE DONE: %s (%d bytes), %d x %d columns, %.1f s, %d rays, %d shape queries" % [out, sz, nx, nz, hdr.bake_s, rays, shapes])
	quit(0)

## GB3c (Claude1 01:24Z 8 Dec): guard posts on the decks, as DATA ONLY (no AI reads them yet; the loader turns them into Marker3D nodes
## GUARD_<space>_<k>). Spaces of kind room, lobby, gantry, bay and deck (not passages, stair cores or the turret, which turns). A space's
## floors: hull floors (not ramp, sand or turret) inside its outline within 0.35 m of its level; rooms are matched first, the decks that walk
## all round take the floors left. A post stands on a floor inside the outline less 0.3 m that a squad reaches from the sand (jump links
## included), with room for a body with 5 cm to spare (clearance >= COMFORT_CM), at least GUARD_WAY_M in plan from every way in or out
## (doors, stairs, ramps, ladders, the lift, the jump; within 1.2 m of height), and with a wall within GUARD_WALL_CM where the space has such
## floors (back to a wall, out of the walkway). One post per GUARD_AREA_M2 of the space's floor, 1 to 4, at least GUARD_GAP_M apart: the
## first nearest the middle of the space's floors, the next ones farthest from those taken (ties by floor index: the same bake gives the same
## posts). Facing (plan): into the room, toward the middle of its floors; on a deck that walks all round, out from the superstructure (away
## from the deck's centre line); turned to the nearest of 16 directions with nothing within 2 m at eye height (_face).
const GUARD_KINDS := ["room", "lobby", "gantry", "bay", "deck"]
const GUARD_SKIP := ["turret_main"]
const GUARD_WAY_M := 1.5
const GUARD_GAP_M := 3.0
const GUARD_WALL_CM := 75
const GUARD_AREA_M2 := 40.0

func _guard_posts(g: Dictionary) -> Array:
	var ys: PackedFloat32Array = g.y
	var off: PackedInt32Array = g.off
	var col: PackedInt32Array = g.col
	var wd: PackedByteArray = g.wd
	var tags: PackedByteArray = g.tag
	var cid: PackedInt32Array = g.cid
	var coff: PackedInt32Array = g.coff
	var cadj: PackedInt32Array = g.cadj
	# coarse pieces a squad reaches from the sand
	var reach := {}
	var st := []
	for n in (g.gates as PackedInt32Array):
		if not reach.has(cid[n]):
			reach[cid[n]] = true
			st.append(cid[n])
	while not st.is_empty():
		var c: int = st.pop_back()
		for e in range(coff[c], coff[c + 1]):
			if not reach.has(cadj[e]):
				reach[cadj[e]] = true
				st.append(cadj[e])
	var ways := []
	for Lk in m.meta.links:
		ways.append(m._v(Lk.a))
		ways.append(m._v(Lk.b))
	for D in m.meta.doors: ways.append(m._v(D.a))
	for F in m.meta.flights:
		ways.append(m._v(F.foot))
		ways.append(m._v(F.head))
	var names: Array = m.meta.spaces.keys()
	names.sort()
	var order: Array = names.filter(func(k): return String(m.meta.spaces[k].kind) != "deck") + names.filter(func(k): return String(m.meta.spaces[k].kind) == "deck")
	var owner := {}
	var out := []
	for k in order:
		var S: Dictionary = m.meta.spaces[k]
		var poly := PackedVector2Array()
		for q in S.poly: poly.append(Vector2(float(q[0]), float(q[1])))
		var inner: Array = Geometry2D.offset_polygon(poly, -0.3)
		var lo := Vector2(INF, INF)
		var hi := -lo
		for q in poly:
			lo = lo.min(q)
			hi = hi.max(q)
		var mine := []
		for iz in range(maxi(0, int(floor((lo.y - z0) / CELL))), mini(nz, int(ceil((hi.y - z0) / CELL)) + 1)):
			for ix in range(maxi(0, int(floor((lo.x - x0) / CELL))), mini(nx, int(ceil((hi.x - x0) / CELL)) + 1)):
				var ci := iz * nx + ix
				if not Geometry2D.is_point_in_polygon(Vector2(x0 + (ix + 0.5) * CELL, z0 + (iz + 0.5) * CELL), poly): continue
				for i in range(off[ci], off[ci + 1]):
					if owner.has(i) or tags[i] != MF.T_HULL or absf(ys[i] - float(S.y)) > 0.35: continue
					owner[i] = k
					mine.append(i)
		if not GUARD_KINDS.has(String(S.kind)) or GUARD_SKIP.has(k): continue
		var stand := mine.filter(func(i): return wd[i] >= NEED_CM)
		if stand.is_empty(): continue
		var mid := Vector3.ZERO
		for i in stand: mid += _pos(ys, col, i)
		mid /= float(stand.size())
		var cand := []
		for i in stand:
			if wd[i] < COMFORT_CM or not reach.has(cid[i]): continue
			var p := _pos(ys, col, i)
			var inside := false
			for ip in inner:
				if Geometry2D.is_point_in_polygon(Vector2(p.x, p.z), ip): inside = true
			if not inside: continue
			var near_way := false
			for w in ways:
				if absf((w as Vector3).y - p.y) <= 1.2 and Vector2(w.x - p.x, w.z - p.z).length() < GUARD_WAY_M:
					near_way = true
					break
			if not near_way: cand.append(i)
		var walled := cand.filter(func(i): return wd[i] <= GUARD_WALL_CM)
		if not walled.is_empty(): cand = walled
		if cand.is_empty():
			print("FLOOR BAKE guard: %s has no post (no floor fits the rules)" % k)
			continue
		cand.sort()
		var want := clampi(int(round(stand.size() * CELL * CELL / GUARD_AREA_M2)), 1, 4)
		var picked := []
		var first: int = cand[0]
		var bd := INF
		for i in cand:
			var dd := _pos(ys, col, i).distance_squared_to(mid)
			if dd < bd - 1e-9:
				bd = dd
				first = i
		picked.append(first)
		while picked.size() < want:
			var best := -1
			var bm := 0.0
			for i in cand:
				var dmin := INF
				for j in picked: dmin = minf(dmin, _pos(ys, col, i).distance_to(_pos(ys, col, j)))
				if dmin >= GUARD_GAP_M and dmin > bm + 1e-6:
					bm = dmin
					best = i
			if best < 0: break
			picked.append(best)
		# facing: a deck faces out from its centre line (the long axis of its outline), a room faces its floors' middle
		var cx := (lo.x + hi.x) * 0.5
		var hw := (hi.x - lo.x) * 0.5
		var za := minf(lo.y + hw, (lo.y + hi.y) * 0.5)
		var zb := maxf(hi.y - hw, (lo.y + hi.y) * 0.5)
		for j in picked.size():
			var p := _pos(ys, col, picked[j])
			var f := Vector2.ZERO
			if String(S.kind) == "deck":
				f = Vector2(p.x - cx, p.z - clampf(p.z, za, zb))
			else:
				f = Vector2(mid.x - p.x, mid.z - p.z)
			if f.length() < 0.05: f = Vector2(0.0, 1.0)
			f = _face(p, f.normalized())
			out.append({"name": "GUARD_%s_%d" % [k, j], "space": k, "label": String(S.label), "deck": String(S.deck), "kind": String(S.kind),
				"p": [snappedf(p.x, 0.001), snappedf(p.y, 0.001), snappedf(p.z, 0.001)], "face": [snappedf(f.x, 0.001), snappedf(f.y, 0.001)],
				"clr_cm": int(wd[picked[j]]), "floor": int(picked[j])})
	return out

## a guard's facing: of 16 level directions, the one nearest the wanted one with nothing within GUARD_LOOK_M ahead at eye height (a bunk, a
## machine or a canopy in the way turns him); none free: the one that sees furthest
const GUARD_EYE_M := 1.75
const GUARD_LOOK_M := 2.0
func _face(p: Vector3, want: Vector2) -> Vector2:
	var best := want
	var bdot := -INF
	var far := want
	var fd := -1.0
	for k in 16:
		var a := k * TAU / 16.0
		var dv := Vector2(cos(a), sin(a))
		ray.from = p + Vector3(0, GUARD_EYE_M, 0)
		ray.to = ray.from + Vector3(dv.x, 0, dv.y) * 8.0
		rays += 1
		var r := space.intersect_ray(ray)
		var dist := 8.0 if r.is_empty() else ray.from.distance_to(r.position)
		if dist > fd + 1e-6:
			fd = dist
			far = dv
		if dist >= GUARD_LOOK_M and dv.dot(want) > bdot + 1e-6:
			bdot = dv.dot(want)
			best = dv
	return best if bdot > -INF else far

## the hull, its parts in both poses and the jump links' ground ends, plus MARGIN
func _bounds() -> void:
	var lo := Vector3(INF, INF, INF)
	var hi := -lo
	for arr in [m._walk, m._outer]:
		for cs in arr:
			var sh := (cs as CollisionShape3D).shape as ConvexPolygonShape3D
			if sh == null: continue
			var xf: Transform3D = (cs as CollisionShape3D).global_transform
			for p in sh.points:
				var q: Vector3 = xf * p
				lo = lo.min(q)
				hi = hi.max(q)
	for Lk in m.meta.links:
		if String(Lk.kind) == "jump":
			lo = lo.min(m._v(Lk.a))
			hi = hi.max(m._v(Lk.a))
	# both bay door poses: the ramps reach furthest when down (this is called in the "down" pose)
	x0 = floor((lo.x - MARGIN) / CELL) * CELL
	z0 = floor((lo.z - MARGIN) / CELL) * CELL
	nx = int(ceil((hi.x + MARGIN - x0) / CELL))
	nz = int(ceil((hi.z + MARGIN - z0) / CELL))
	y_top = hi.y + 1.0

## what closes the desert's walk round the hull: every outer piece that comes down within 1.9 m of the sand, as a plan outline (both poses
## of the bay doors are added by the caller of each grid; here the outer set in the pose it is in)
func _blockers() -> Array:
	var out := []
	for st in ["down", "travel"]:
		m.ramps_down(st == "down")
		m.snap()
		for cs in m._outer:
			var sh := (cs as CollisionShape3D).shape as ConvexPolygonShape3D
			if sh == null: continue
			var xf: Transform3D = (cs as CollisionShape3D).global_transform
			var ymin := INF
			var pts := PackedVector2Array()
			for p in sh.points:
				var q: Vector3 = xf * p
				ymin = minf(ymin, q.y)
				pts.append(Vector2(q.x, q.z))
			if ymin > 1.9: continue
			var hull := Geometry2D.convex_hull(pts)
			var flat := []
			for p in hull:
				flat.append_array([snappedf(p.x, 0.001), snappedf(p.y, 0.001)])
			if not out.has(flat): out.append(flat)
	m.ramps_down(true)
	m.snap()
	return out

func _tag_of(col: Object) -> int:
	if col == null: return 0
	var nm := String((col as Node).name)
	if nm == "Ground": return MF.T_GROUND
	if nm.begins_with("RAMP_"): return MF.T_RAMP
	if nm.begins_with("TURRET"): return MF.T_TURRET
	return MF.T_HULL

func _free_post(x: float, y: float, z: float) -> bool:
	occ.transform = Transform3D(Basis.IDENTITY, Vector3(x, y + (OCC_LO + OCC_HI) * 0.5, z))
	shapes += 1
	return space.intersect_shape(occ, 1).is_empty()

var _cyl := {}
func _cyl_free(c: Vector3, r_cm: int) -> bool:
	if not _cyl.has(r_cm):
		var q := PhysicsShapeQueryParameters3D.new()
		var cy := CylinderShape3D.new()
		cy.radius = r_cm / 100.0
		cy.height = OCC_HI - CLR_LO
		q.shape = cy
		q.collision_mask = 4 | 512
		_cyl[r_cm] = q
	var qq: PhysicsShapeQueryParameters3D = _cyl[r_cm]
	qq.transform = Transform3D(Basis.IDENTITY, c)
	shapes += 1
	return space.intersect_shape(qq, 1).is_empty()

func _plate_free(xa: float, za: float, d: int, y: float) -> bool:
	var q: PhysicsShapeQueryParameters3D = plate_x if d == 0 else plate_z
	var c := Vector3(xa + CELL * 0.5, y + (OCC_LO + OCC_HI) * 0.5, za) if d == 0 else Vector3(xa, y + (OCC_LO + OCC_HI) * 0.5, za + CELL * 0.5)
	q.transform = Transform3D(Basis.IDENTITY, c)
	shapes += 1
	return space.intersect_shape(q, 1).is_empty()

func _grid(red: String) -> Dictionary:
	var ncol := nx * nz
	var off := PackedInt32Array()
	off.resize(ncol + 1)
	var ys := PackedFloat32Array()
	var tags := PackedByteArray()
	# 1. floors per column, low to high
	for iz in nz:
		for ix in nx:
			var ci := iz * nx + ix
			off[ci] = ys.size()
			var x := x0 + (ix + 0.5) * CELL
			var z := z0 + (iz + 0.5) * CELL
			var y := y_top
			var found := []
			for k in 32:
				ray.from = Vector3(x, y, z)
				ray.to = Vector3(x, -0.5, z)
				rays += 1
				var r := space.intersect_ray(ray)
				if r.is_empty(): break
				var hp: Vector3 = r.position
				# a floor under another one kept floor with less than a body's height between them is the inside of a plate, not a floor
				var under: bool = not found.is_empty() and float(found[-1][0]) - hp.y < OCC_HI
				if (r.normal as Vector3).y >= 0.69 and not under and _free_post(x, hp.y, z):
					found.append([hp.y, _tag_of(r.collider)])
				y = hp.y - 0.02
				if y < -0.4: break
			found.reverse()
			for fd in found:
				ys.append(float(fd[0]))
				tags.append(int(fd[1]))
	off[ncol] = ys.size()
	var n := ys.size()
	var col := PackedInt32Array()
	col.resize(n)
	for ci in ncol:
		for i in range(off[ci], off[ci + 1]): col[i] = ci
	# 2. orthogonal joins (E and N tested, W and S mirrored)
	var nbl := PackedByteArray()
	nbl.resize(n * 8)
	nbl.fill(NO)
	for i in n:
		var ci := col[i]
		var ix := ci % nx
		var iz := ci / nx
		var x := x0 + (ix + 0.5) * CELL
		var z := z0 + (iz + 0.5) * CELL
		for d in [0, 1]:
			var jx: int = ix + DX[d]
			var jz: int = iz + DZ[d]
			if jx >= nx or jz >= nz:
				if tags[i] == MF.T_GROUND: nbl[i * 8 + d] = OUT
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
		# the outer ring on the west and south sides
		if tags[i] == MF.T_GROUND:
			if ix == 0: nbl[i * 8 + 2] = OUT
			if iz == 0: nbl[i * 8 + 3] = OUT
	# 3. diagonals: both ways round must be joined and meet the same floor
	for i in n:
		for d in range(4, 8):
			var a := _orth(nbl, off, col, i, _dx_d(DX[d]))
			var b := _orth(nbl, off, col, i, _dz_d(DZ[d]))
			if a < 0 or b < 0: continue
			var ab := _orth(nbl, off, col, a, _dz_d(DZ[d]))
			var ba := _orth(nbl, off, col, b, _dx_d(DX[d]))
			if ab >= 0 and ab == ba:
				nbl[i * 8 + d] = ab - off[col[ab]]
	# 4. clearance (cm): the widest upright cylinder from 0.45 m to 1.85 m above the floor, centred on the column, that touches nothing
	# (0.45 m: a stair rising under the cylinder's edge is not a wall). A body of radius r stands at a point p of the column when
	# clearance - |p - centre| >= r (the clearance only shrinks by the distance moved). Floor edges with nothing beyond (a drop) are no wall.
	var wd := PackedByteArray()
	wd.resize(n)
	for i in n:
		var ci := col[i]
		var c := Vector3(x0 + (ci % nx + 0.5) * CELL, ys[i] + (CLR_LO + OCC_HI) * 0.5, z0 + (ci / nx + 0.5) * CELL)
		var lo := -1
		var hi := CLR_R.size()
		while hi - lo > 1:
			var mid := (lo + hi) / 2
			if _cyl_free(c, CLR_R[mid]): lo = mid
			else: hi = mid
		wd[i] = 0 if lo < 0 else CLR_R[lo]
	# 5. coarse nodes: per 1 m block, the connected pieces of floors with wd >= NEED (8-way, inside the block)
	var cid := PackedInt32Array()
	cid.resize(n)
	cid.fill(-1)
	var crep := PackedInt32Array()
	var csum := []
	var bnx := int(ceil(float(nx) / BLOCK))
	for i in n:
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
		# the member nearest the piece's middle stands for it; the middle of its roomy floors (>= COMFORT_CM) where it has any, so the
		# planned lines start and end away from the walls
		var roomy := members.filter(func(u): return wd[u] >= COMFORT_CM)
		if roomy.is_empty(): roomy = members
		var mid := Vector3.ZERO
		for u in roomy: mid += _pos(ys, col, u)
		mid /= float(roomy.size())
		var best: int = roomy[0]
		var bd := INF
		roomy.sort()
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
		var a := cid[i]
		if a < 0: continue
		for d in 8:
			var j := _nb(nbl, off, col, i, d)
			if j < 0: continue
			var b := cid[j]
			if b < 0 or b == a: continue
			if not adj[a].has(b):
				adj[a][b] = int(round(_pos(ys, col, crep[a]).distance_to(_pos(ys, col, crep[b])) * 100.0))
	# 6. jump links (both ways)
	var links := []
	if red != "nolink":
		for Lk in m.meta.links:
			if String(Lk.kind) != "jump": continue
			var pa: Vector3 = m._v(Lk.a)
			var pb: Vector3 = m._v(Lk.b)
			var na := _find(ys, off, wd, pa)
			var nb := _find(ys, off, wd, pb)
			if na < 0 or nb < 0 or cid[na] < 0 or cid[nb] < 0:
				push_warning("FLOOR BAKE: link %s has no floor at an end (%d, %d)" % [Lk.name, na, nb])
				continue
			var cost := int(round(pa.distance_to(pb) * 100.0)) + 200
			adj[cid[na]][cid[nb]] = cost
			adj[cid[nb]][cid[na]] = cost
			links.append({"name": String(Lk.name), "a": [pa.x, pa.y, pa.z], "b": [pb.x, pb.y, pb.z], "na": na, "nb": nb, "ca": cid[na], "cb": cid[nb], "cost": cost})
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
	# 7. gates: ground floors on the outer ring a body can stand on, one per coarse node
	var gates := PackedInt32Array()
	var seen := {}
	for i in n:
		if tags[i] != MF.T_GROUND or cid[i] < 0 or seen.has(cid[i]): continue
		var outer := false
		for d in 4:
			if nbl[i * 8 + d] == OUT: outer = true
		if outer:
			seen[cid[i]] = true
			gates.append(i)
	var tagn := {}
	for i in n: tagn[str(tags[i])] = int(tagn.get(str(tags[i]), 0)) + 1
	return {"off": off, "y": ys, "tag": tags, "nbl": nbl, "wd": wd, "col": col, "cid": cid, "crep": crep, "coff": coff, "cadj": cadj, "cw": cw,
		"gates": gates, "links": links, "tagn": tagn, "ms": 0}

func _dx_d(dx: int) -> int: return 0 if dx > 0 else 2
func _dz_d(dz: int) -> int: return 1 if dz > 0 else 3
func _blk(ci: int, bnx: int) -> int: return (ci / nx / BLOCK) * bnx + (ci % nx) / BLOCK

func _pos(ys: PackedFloat32Array, col: PackedInt32Array, i: int) -> Vector3:
	var ci := col[i]
	return Vector3(x0 + (ci % nx + 0.5) * CELL, ys[i], z0 + (ci / nx + 0.5) * CELL)

func _orth(nbl: PackedByteArray, off: PackedInt32Array, col: PackedInt32Array, i: int, d: int) -> int:
	var l := nbl[i * 8 + d]
	if l >= OUT: return -1
	return off[col[i] + DX[d] + DZ[d] * nx] + l

func _nb(nbl: PackedByteArray, off: PackedInt32Array, col: PackedInt32Array, i: int, d: int) -> int:
	var l := nbl[i * 8 + d]
	if l >= OUT: return -1
	return off[col[i] + DX[d] + DZ[d] * nx] + l

## the floor at p (its column, the floor within 0.35 m of p.y); if a body cannot stand there, the nearest one within 0.75 m that it can
func _find(ys: PackedFloat32Array, off: PackedInt32Array, wd: PackedByteArray, p: Vector3) -> int:
	var best := -1
	var bd := INF
	var ix0 := int(floor((p.x - x0) / CELL))
	var iz0 := int(floor((p.z - z0) / CELL))
	for dz in range(-3, 4):
		for dx in range(-3, 4):
			var ix := ix0 + dx
			var iz := iz0 + dz
			if ix < 0 or iz < 0 or ix >= nx or iz >= nz: continue
			var ci := iz * nx + ix
			for j in range(off[ci], off[ci + 1]):
				if absf(ys[j] - p.y) > 0.35 or wd[j] < NEED_CM: continue
				var q := Vector3(x0 + (ix + 0.5) * CELL, ys[j], z0 + (iz + 0.5) * CELL)
				var dd := Vector2(q.x - p.x, q.z - p.z).length()
				if dd < bd - 1e-6:
					bd = dd
					best = j
	return best

func _push(h: Array, e: Array) -> void:
	h.append(e)
	var i := h.size() - 1
	while i > 0:
		var p := (i - 1) / 2
		if _lt(h[i], h[p]):
			var t = h[i]; h[i] = h[p]; h[p] = t
			i = p
		else: break

func _pop(h: Array) -> Array:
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
			var t = h[i]; h[i] = h[s]; h[s] = t
			i = s
	return top

func _lt(a: Array, b: Array) -> bool:
	return a[0] < b[0] or (a[0] == b[0] and a[1] < b[1])
