## FLOORWALK experiment (S-2026-11-25-FW; design Experiments/r7perf_2026-11-25/DESIGN_FLOORWALK.md with Costa's answers of 25 Nov).
## Soldiers on a ship's floor map are PLACED by the map, never slid by physics (Q1 = B: the map everywhere; the physics capsule only when thrown by a
## blast, hit by a vehicle, falling or off the map). Written once on FLOOR-A's floor class (fps/v61/floor/nav_r7.gd; the Kerel's floor extends it),
## so every ship with a floor map gets it (Rule 10). Everything here is fiction (a video game).
##
## Field (one per floor nav, built on first use): per sheet, an extended rect (one cell all round) with the floor height of each 1 m cell (the
## bake's free cells plus, with floorbake_v66, the eroded ring next to walls and drops) and a fine wall-distance grid (k samples a cell) read
## bilinearly: a body of radius r stands where wall_d >= r (Q2 = A). floorbake_v66 off (or no fields file): wall_d derived from the bake's own
## clearance (the free floor only, as today's soldiers stand: 99.9 % of rows, STEP0 3).
## Per soldier (soldier.fw_v66): the sheet, the local position, the mode (MAP / CAPSULE), dwell counters in director ticks (never frames or wall time).
## Determinism: only stored floats and director tick counts decide a move; no physics query decides a floor-walk move.
extends RefCounted

const FW := preload("res://fps/v66/floorwalk/loader.gd")
const DesWalk := preload("res://fps/v66/desert/deswalk.gd")   # DESERTMAP (deswalk_v66): the same floor walk on the desert height map

const MAP := 0
const CAPSULE := 1
const META := "fw_field_v66"

## counters (gauges read them; never drive behaviour)
static var stats := {"map_steps": 0, "capsule_steps": 0, "to_capsule": 0, "to_map": 0, "slides": 0, "blocked": 0, "seam_switch": 0, "resolve": 0,
	"fell_dead": 0, "lost_snap": 0, "spawn_snap": 0, "spawn_snap_m": 0.0, "veh_push": 0, "veh_throw": 0, "despawned": 0}
## gauge controls (never set in the game): REACH_FW_CONTROL=nowall (the wall test off) | cellheight (no height interpolation) | slide_anyway (map
## soldiers also call move_and_slide) | noworld (the ship transform is not applied) | nosnap (spawn snap returns the raw point) | nodeath (no fall death)
static var control := OS.get_environment("REACH_FW_CONTROL").to_lower()
static var _on := -1
static var debug_ship: Node3D = null       ## FWSHIP gauge only: a stand-in ship node whose transform carries the floor


static func on() -> bool:
	if _on < 0:
		_on = 1 if DesWalk.on() else 0 # DESERTMAP: the desert's ground walk uses this module's soldier state
	return _on == 1


class Sheet:
	var id := 0
	var x0 := 0.0          ## extended rect origin (world, bake frame)
	var z0 := 0.0
	var w := 0
	var h := 0
	var ax := 0            ## the nav atlas origin of the sheet's own (unextended) rect
	var az := 0
	var hts := PackedFloat32Array()
	var wd := PackedByteArray()
	var fh := PackedFloat32Array()  ## fields schema /2: the true floor surface per fine sample (NaN = not standable); empty = cell heights only
	var nbs := PackedInt32Array()   ## sheets joined to this one by seams (where a body may step across)


class Field:
	var nav = null
	var sheets: Array = []
	var k := 1
	var wd_scale := 0.05   ## metres per wd unit
	var fallback := true   ## true: wall_d from the bake's clearance (need = 0.5 m, the free floor only)
	var ymin := 0.0
	var ship: Node3D = null
	var xf0 := Transform3D.IDENTITY
	var ok := false
	var src := ""


class St:
	var mode := MAP
	var si := -1
	var p := Vector3.ZERO           ## local (bake frame) position
	var last_world := Vector3.INF   ## the world position this module last wrote (anyone else moving the body is seen)
	var radius := 0.3
	var settle := 0                 ## director ticks the capsule body has met the rejoin rule
	var lost := 0                   ## director ticks off every map (capsule)
	var blocked_by := ""            ## "" | "wall" | "edge" | "vehicle" | "stamp"
	var blocked_n := 0              ## consecutive blocked steps
	var push := Vector3.ZERO        ## the wall's outward direction at the last block (for unwedge)
	var step_tick := -1             ## soldierclock30: the director tick of the soldier's last step
	var div_v66 := 0                ## DESERTMAP (desfar_v66): the ticks his last step covered (0 = clock_div)
	var prev_pos := Vector3.ZERO
	var cur_pos := Vector3.ZERO
	var prev_yaw := 0.0
	var cur_yaw := 0.0
	var mode_log: Array = []        ## [tick, mode] changes (path plots mark them; gauges count them)


## ---- the field ------------------------------------------------------------------------------------------------------

static func field(nav) -> Field:
	if nav == null or not (nav is RefCounted) or nav.get("sheets") == null or nav.get("heights") == null or not bool(nav.get("built")):
		return null
	if nav.has_meta(META):
		return nav.get_meta(META)
	var f := Field.new()
	f.nav = nav
	_build(f)
	nav.set_meta(META, f)
	return f


static func _build(f: Field) -> void:
	var nav = f.nav
	var ns: Array = nav.sheets
	var data := {}
	f.fallback = data.is_empty()
	f.k = 1 if f.fallback else int(round(1.0 / float(data.fine)))
	f.ymin = INF
	var by_id := {}
	if not f.fallback:
		for i in (data.sheets as Array).size():
			by_id[int(data.sheets[i].id)] = i
	for si in ns.size():
		var s: Dictionary = ns[si]
		var sh := Sheet.new()
		sh.id = int(s.id)
		sh.ax = int(s.ax)
		sh.az = int(s.az)
		sh.x0 = float(s.x0) - 1.0
		sh.z0 = float(s.z0) - 1.0
		sh.w = int(s.w) + 2
		sh.h = int(s.h) + 2
		f.ymin = minf(f.ymin, float(s.y_min))
		var hts := PackedFloat32Array()
		hts.resize(sh.w * sh.h)
		hts.fill(NAN)
		var di: int = int(by_id.get(sh.id, -1))
		if di >= 0:
			hts = data.ring[di]                      # ring heights over the extended rect (NaN elsewhere)
			sh.wd = data.wd[di]
			sh.fh = data.fh[di]
		else:
			sh.wd = PackedByteArray()
			sh.wd.resize(sh.w * sh.h)
			sh.wd.fill(0)
		var aw: int = int(nav.w)
		for lz in int(s.h):
			for lx in int(s.w):
				var ai: int = (sh.az + lz) * aw + sh.ax + lx
				var y: float = nav.heights[ai]
				if not is_nan(y):
					hts[(lz + 1) * sh.w + lx + 1] = y
					if di < 0:
						sh.wd[(lz + 1) * sh.w + lx + 1] = mini(255, int(nav.clear[ai]) * 20)   # clearance cells x 1 m, in 0.05 m units
		sh.hts = hts
		f.sheets.append(sh)
	# seam neighbours (sheet pairs the bake joined)
	var nbs := {}
	for pr in nav.seams:
		var a: int = nav.sheet_cell[int(pr[0])]
		var b: int = nav.sheet_cell[int(pr[1])]
		if a >= 0 and b >= 0 and a != b:
			nbs[Vector2i(a, b)] = true
			nbs[Vector2i(b, a)] = true
	for key in nbs:
		var sh: Sheet = f.sheets[key.x]
		if not sh.nbs.has(key.y):
			sh.nbs.append(key.y)
	f.ok = true


## the v66 fields file (tools/v66fw/bake_fields.py): a JSON header line, then per sheet ring (float32) and wd (uint8); {} when absent or stale
static func _read_fields(path: String) -> Dictionary:
	if path == "" or not FileAccess.file_exists(path):
		push_warning("FLOORWALK: no fields file %s (floorbake_v66 falls back to the bake's clearance)" % path)
		return {}
	var fa := FileAccess.open(path, FileAccess.READ)
	var hdr = JSON.parse_string(fa.get_line())
	if not (hdr is Dictionary):
		return {}
	var ring: Array = []
	var wd: Array = []
	var fh: Array = []
	var kk := int(round(1.0 / float(hdr.fine)))
	var v2 := String(hdr.get("schema", "")).ends_with("/2")
	for s in hdr.sheets:
		var n := int(s.w) * int(s.h)
		ring.append(fa.get_buffer(n * 4).to_float32_array())
		wd.append(fa.get_buffer(n * kk * kk))
		fh.append(fa.get_buffer(n * kk * kk * 4).to_float32_array() if v2 else PackedFloat32Array())
	return {"fine": float(hdr.fine), "sheets": hdr.sheets, "ring": ring, "wd": wd, "fh": fh, "floor_sha": String(hdr.get("floor_sha", ""))}


static func _find_ship(nav) -> Node3D:
	if debug_ship != null:
		return debug_ship
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null:
		return null
	var names := PackedStringArray(["R7Ship"])
	if nav.get("ship_names") != null:
		names = nav.ship_names
	for nm in names:
		var n := tree.root.find_child(String(nm), true, false)
		if n is Node3D:
			return n
	return null


## world <-> the bake frame (identity skip: every ship today is static, so positions stay V65's floats)
static func _l2w(f: Field) -> Transform3D:
	if f.ship == null or control == "noworld":
		return Transform3D.IDENTITY
	var g := f.ship.global_transform
	if g.is_equal_approx(f.xf0):
		return Transform3D.IDENTITY
	return g * f.xf0.affine_inverse()


static func moving(f: Field) -> bool:
	return f != null and f.ship != null and not f.ship.global_transform.is_equal_approx(f.xf0)


## ---- reads on one sheet -------------------------------------------------------------------------------------------

## the 1 m cell height on sheet si under (x, z): NAN when the sheet has no floor there (outside, a wall, a gutter, a runtime-blocked cell)
static func cell_h(f: Field, si: int, x: float, z: float) -> float:
	var sh: Sheet = f.sheets[si]
	var cx := int(floor(x - sh.x0))
	var cz := int(floor(z - sh.z0))
	if cx < 0 or cz < 0 or cx >= sh.w or cz >= sh.h:
		return NAN
	var y := sh.hts[cz * sh.w + cx]
	if is_nan(y):
		return NAN
	# runtime blocks (a parked vehicle's stamp, a shut door, a re-probe) on the sheet's own rect; the bake's own blocked ring is floor with the fields
	var lx := cx - 1
	var lz := cz - 1
	var nav = f.nav
	if lx >= 0 and lz >= 0 and lx < sh.w - 2 and lz < sh.h - 2:
		var ai: int = (sh.az + lz) * int(nav.w) + sh.ax + lx
		if nav.solid[ai] == 1 and (f.fallback or nav.base_solid[ai] == 0):
			return NAN
	elif f.fallback:
		return NAN
	return y


## the floor height at (x, z) on sheet si: bilinear over the cell centres of the same sheet (a ramp rises smoothly); a neighbour with no floor or
## more than 0.6 m off counts as the own cell's height
static func height(f: Field, si: int, x: float, z: float, y0: float) -> float:
	if control == "cellheight":
		return y0
	var sh: Sheet = f.sheets[si]
	if not sh.fh.is_empty():
		return _fine_h(f, sh, x, z, y0)
	var u := x - sh.x0 - 0.5
	var v := z - sh.z0 - 0.5
	var iu := int(floor(u))
	var iv := int(floor(v))
	var fu := u - iu
	var fv := v - iv
	var hs := [y0, y0, y0, y0]
	var k := 0
	for dz in 2:
		for dx in 2:
			var cx := iu + dx
			var cz := iv + dz
			if cx >= 0 and cz >= 0 and cx < sh.w and cz < sh.h:
				var y := sh.hts[cz * sh.w + cx]
				if not is_nan(y) and absf(y - y0) <= 0.6:
					hs[k] = y
			k += 1
	return lerpf(lerpf(hs[0], hs[1], fu), lerpf(hs[2], hs[3], fu), fv)


## the true floor surface (fields schema /2), bilinear over the fine samples; a sample with no floor (a wall, a step edge) counts as the nearest
## valid one of the four, else the cell height
static func _fine_h(f: Field, sh: Sheet, x: float, z: float, y0: float) -> float:
	var kk := f.k
	var W := sh.w * kk
	var H := sh.h * kk
	var u := (x - sh.x0) * kk - 0.5
	var v := (z - sh.z0) * kk - 0.5
	var iu := int(floor(u))
	var iv := int(floor(v))
	var fu := u - iu
	var fv := v - iv
	var vs := [_fh_at(sh, W, H, iu, iv), _fh_at(sh, W, H, iu + 1, iv), _fh_at(sh, W, H, iu, iv + 1), _fh_at(sh, W, H, iu + 1, iv + 1)]
	var ws := [(1.0 - fu) * (1.0 - fv), fu * (1.0 - fv), (1.0 - fu) * fv, fu * fv]
	# bilinear over the samples that have floor, weights renormalised (continuous as a sample drops out; the old substitution jumped by up to
	# 0.23 m beside blocked samples: FWFLOOR in the wall-push arm); a sample more than 0.6 m off the heaviest valid one is another level
	var im := -1
	var wm := -1.0
	for i in 4:
		if not is_nan(vs[i]) and ws[i] > wm:
			wm = ws[i]
			im = i
	if im < 0:
		return y0
	var ref: float = vs[im]
	var acc := 0.0
	var sw := 0.0
	for i in 4:
		if not is_nan(vs[i]) and absf(float(vs[i]) - ref) <= 0.6:
			acc += float(ws[i]) * float(vs[i])
			sw += float(ws[i])
	return acc / sw if sw > 1e-9 else ref


static func _fh_at(sh: Sheet, W: int, H: int, x: int, z: int) -> float:
	if x < 0 or z < 0 or x >= W or z >= H:
		return NAN
	return sh.fh[z * W + x]


## wall distance (metres) at (x, z) on sheet si, bilinear over the fine samples
static func wall_d(f: Field, si: int, x: float, z: float) -> float:
	var sh: Sheet = f.sheets[si]
	var kk := f.k
	var W := sh.w * kk
	var H := sh.h * kk
	var u := (x - sh.x0) * kk - 0.5
	var v := (z - sh.z0) * kk - 0.5
	var iu := int(floor(u))
	var iv := int(floor(v))
	var fu := u - iu
	var fv := v - iv
	var a := _wd_at(sh, W, H, iu, iv)
	var b := _wd_at(sh, W, H, iu + 1, iv)
	var c := _wd_at(sh, W, H, iu, iv + 1)
	var d := _wd_at(sh, W, H, iu + 1, iv + 1)
	return lerpf(lerpf(a, b, fu), lerpf(c, d, fu), fv) * f.wd_scale


static func _wd_at(sh: Sheet, W: int, H: int, x: int, z: int) -> float:
	if x < 0 or z < 0 or x >= W or z >= H:
		return 0.0
	return float(sh.wd[z * W + x])


## the wall distance's gradient (points away from walls), from the bilinear samples one fine step apart
static func wall_g(f: Field, si: int, x: float, z: float) -> Vector2:
	var e := 0.5 / float(f.k)
	var gx := wall_d(f, si, x + e, z) - wall_d(f, si, x - e, z)
	var gz := wall_d(f, si, x, z + e) - wall_d(f, si, x, z - e)
	var g := Vector2(gx, gz)
	return g.normalized() if g.length() > 1e-5 else Vector2.ZERO


static func need(f: Field, st: St) -> float:
	if control == "lenient":   # FWWALL's red control: the wall test 0.35 m too lenient (bodies may stand 0.25 m into a wall)
		return (0.5 if f.fallback else st.radius + FW.num("wall_margin_m", 0.1)) - 0.35
	return 0.5 if f.fallback else st.radius + FW.num("wall_margin_m", 0.1)


## FREEZEFIX C: does nav atlas cell c hold any fine sample a body of need nd can stand on (its sheet's field)
static func cell_standable(f: Field, nav, c: Vector2i, nd: float) -> bool:
	var si: int = nav.sheet_cell[c.y * int(nav.w) + c.x]
	if si < 0:
		return false
	var sh: Sheet = f.sheets[si]
	var cx0 := float(c.x - sh.ax + 1) + sh.x0
	var cz0 := float(c.y - sh.az + 1) + sh.z0
	var n := 4
	for iz in n:
		for ix in n:
			if standable(f, si, cx0 + (ix + 0.5) / n, cz0 + (iz + 0.5) / n, nd):
				return true
	return false


static func standable(f: Field, si: int, x: float, z: float, nd: float) -> bool:
	if control == "shift":   # FWWALL's red control: the map read 0.8 m off in x from the collision (a frame error)
		x += 0.8
	if is_nan(cell_h(f, si, x, z)):
		return false
	if control == "nowall":
		return true
	return wall_d(f, si, x, z) >= nd


## the sheet under a world point: the sheet with standable floor there nearest the point's height (within `dy`); -1 none. O(sheets): spawns,
## re-entry and repairs only, never per tick.
static func resolve(f: Field, lp: Vector3, dy: float, nd: float, only: PackedInt32Array = PackedInt32Array()) -> int:
	stats.resolve += 1
	var best := -1
	var bd := INF
	var n: int = f.sheets.size() if only.is_empty() else only.size()
	for j in n:
		var si: int = j if only.is_empty() else only[j]
		var y := cell_h(f, si, lp.x, lp.z)
		if is_nan(y):
			continue
		var dd := absf(height(f, si, lp.x, lp.z, y) - lp.y)
		if dd <= dy and dd < bd and (nd <= 0.0 or standable(f, si, lp.x, lp.z, nd)):
			bd = dd
			best = si
	return best


## ---- the soldier --------------------------------------------------------------------------------------------------

static func state(s) -> St:
	var st = s.fw_v66
	if st == null:
		st = St.new()
		st.radius = float(s.def.radius_m) if s.def is Dictionary and (s.def as Dictionary).has("radius_m") else 0.3
		st.mode = CAPSULE
		st.cur_pos = s.global_position
		st.prev_pos = s.global_position
		st.cur_yaw = s.rotation.y
		st.prev_yaw = s.rotation.y
		s.fw_v66 = st
		if DesWalk.is_desert(_nav(s)):   # DESERTMAP: on the desert the height map is the floor
			DesWalk.enter(s, st, _nav(s), MAP)
			return st
		return st
	return st


static func _nav(s):
	var d = s.director
	return d.nav if d != null else null


static func _w2l(f: Field, wp: Vector3) -> Vector3:
	var x := _l2w(f)
	return wp if x == Transform3D.IDENTITY else x.affine_inverse() * wp


static func _enter_map(s, st: St, f: Field, si: int, lp: Vector3) -> void:
	var sh: Sheet = f.sheets[si]
	var y0 := cell_h(f, si, lp.x, lp.z)
	st.si = si
	st.p = Vector3(lp.x, height(f, si, lp.x, lp.z, y0), lp.z)
	if st.mode != MAP:
		stats.to_map += 1
		st.mode_log.append([_tick(s), MAP])
	st.mode = MAP
	st.settle = 0
	st.lost = 0
	var x := _l2w(f)
	s.global_position = st.p if x == Transform3D.IDENTITY else x * st.p
	st.last_world = s.global_position
	s.velocity.y = 0.0


static func to_capsule(s, why: String) -> void:
	var st := state(s)
	if st.mode == CAPSULE:
		return
	st.mode = CAPSULE
	st.settle = 0
	st.lost = 0
	st.blocked_by = why
	stats.to_capsule += 1
	st.mode_log.append([_tick(s), CAPSULE])


static func _tick(s) -> int:
	var d = s.director
	return int(d.tick_count) if d != null else 0


## a blast or a vehicle throws the soldier: the physics capsule takes him (the hook: no blast throw exists in V65; vehicles call it)
static func throw(s, impulse: Vector3) -> void:
	to_capsule(s, "thrown")
	s.velocity += impulse


## motion._sim_step's legs (motion.gd:361-370) in map mode. True = handled (the caller skips gravity and move_and_slide); false = capsule mode.
static func step(s, dt: float, scale: float) -> bool:
	var st := state(s)
	if st.mode != MAP:
		return false
	if DesWalk.is_desert(_nav(s)):   # DESERTMAP
		return DesWalk.step(s, st, _nav(s), dt, scale)
	var f := field(_nav(s))
	if f == null:
		to_capsule(s, "nomap")
		return false
	if control == "slide_anyway":
		return false
	stats.map_steps += 1
	var x := _l2w(f)
	# someone else moved the body (a cover pop, a spacing push, an unseat, a spawn fix): find the cell again
	if not s.global_position.is_equal_approx(st.last_world) or false:
		var lp: Vector3 = s.global_position if x == Transform3D.IDENTITY else x.affine_inverse() * s.global_position
		var only := PackedInt32Array([st.si])
		only.append_array((f.sheets[st.si] as Sheet).nbs)
		var si := resolve(f, lp, FW.num("snap_off_m", 0.3), 0.0, only)
		if si < 0:
			si = resolve(f, lp, FW.num("snap_off_m", 0.3), 0.0)
		if si < 0:
			to_capsule(s, "offmap")
			return false
		st.si = si
		st.p = Vector3(lp.x, height(f, si, lp.x, lp.z, cell_h(f, si, lp.x, lp.z)), lp.z)
	var nd := need(f, st)
	var d := Vector3(s.velocity.x, 0.0, s.velocity.z) * dt * scale
	var p0 := st.p
	var sub := FW.num("substep_m", 0.4)
	var nsteps := maxi(1, int(ceil(d.length() / sub)))
	var dd := d / float(nsteps)
	st.blocked_by = ""
	for i in nsteps:
		if not _move(f, st, dd, nd):
			break
	var moved := st.p - p0
	st.blocked_n = st.blocked_n + 1 if st.blocked_by != "" else 0
	var tw: Vector3 = st.p if x == Transform3D.IDENTITY else x * st.p
	s.global_position = tw
	st.last_world = tw
	var dts := dt * scale
	if dts > 0.0:
		s.velocity.x = moved.x / dts
		s.velocity.z = moved.z / dts
		# FREEZEFIX B: a refused step keeps 90 % of the speed it asked for (motion's speed ramp starts from s.velocity: a zeroed velocity left him
		# 2.7 mm a tick, too short to clear a 2-3 cm stamp corner); against a true wall it settles at a slow push, never a dead stop
		if st.blocked_by != "" and not control.contains("zerospeed"):
			var keep := Vector2(d.x, d.z) / dts * 0.9
			if keep.length() > Vector2(s.velocity.x, s.velocity.z).length():
				s.velocity.x = keep.x
				s.velocity.z = keep.y
	s.velocity.y = 0.0
	return true


## one sub-step: straight, else slide along the wall (the wall-distance gradient), else across a seam to a joined sheet, else stay
static func _move(f: Field, st: St, d: Vector3, nd: float) -> bool:
	if d.length_squared() < 1e-12:
		return true
	var q := st.p + d
	var si := st.si
	var y0 := cell_h(f, si, q.x + (0.8 if control == "shift" else 0.0), q.z)
	var on_cell := not is_nan(y0)
	if on_cell and _ok(f, si, q, nd, st):
		_put(f, st, si, q, y0)
		return true
	# off this sheet's floor (a seam): a joined sheet with standable floor at q, within a step of our height
	var sh: Sheet = f.sheets[si]
	if not sh.nbs.is_empty():
		var lp := Vector3(q.x, st.p.y, q.z)
		var s2 := resolve(f, lp, 0.65, 0.0, sh.nbs)
		if s2 >= 0 and _ok(f, s2, q, nd, st):
			stats.seam_switch += 1
			_put(f, st, s2, q, cell_h(f, s2, q.x, q.z))
			return true
	# a wall (or the edge): slide along it
	var g := wall_g(f, si, q.x, q.z)
	if g == Vector2.ZERO:
		g = wall_g(f, si, st.p.x, st.p.z)
	var d2 := Vector2(d.x, d.z)
	var into := d2.dot(g)
	st.blocked_by = "wall" if on_cell else "edge"
	st.push = Vector3(g.x, 0.0, g.y)
	if into < 0.0 and g != Vector2.ZERO:
		var ds := d2 - g * into
		var q2 := st.p + Vector3(ds.x, 0.0, ds.y)
		var y2 := cell_h(f, si, q2.x, q2.z)
		if not is_nan(y2) and _ok(f, si, q2, nd, st):
			stats.slides += 1
			_put(f, st, si, q2, y2)
			return false
		var q2p := _project(f, si, q2, nd, st)   # DAISFIX
		if q2p != Vector3.INF:
			stats["slides_projected"] = int(stats.get("slides_projected", 0)) + 1
			_put(f, st, si, q2p, cell_h(f, si, q2p.x, q2p.z))
			return false
	# FREEZEFIX B (25 Nov, CAUSE_FREEZE): slide along the blocked cell's own edge (an x-only or z-only move): a parked vehicle's stamp is not in the
	# wall field, so the gradient above can point straight into it (Marine 20 held 20-48 s at a Revenant's stamp corner)
	if not control.contains("noaxis"):
		var axs := [Vector2(d.x, 0.0), Vector2(0.0, d.z)]
		if absf(d.z) > absf(d.x):
			axs = [axs[1], axs[0]]
		for a in axs:
			if (a as Vector2).length_squared() < 1e-10:
				continue
			var q3 := st.p + Vector3(a.x, 0.0, a.y)
			var y3 := cell_h(f, si, q3.x, q3.z)
			if not is_nan(y3) and _ok(f, si, q3, nd, st):
				stats["axis_slides"] = int(stats.get("axis_slides", 0)) + 1
				_put(f, st, si, q3, y3)
				return false
			var q3p := _project(f, si, q3, nd, st)   # DAISFIX
			if q3p != Vector3.INF:
				stats["slides_projected"] = int(stats.get("slides_projected", 0)) + 1
				_put(f, st, si, q3p, cell_h(f, si, q3p.x, q3p.z))
				return false
	# STRIPFIX 2b: refused by a stamp's reach: slide along the stamped cell's edge (the normal from its nearest point), keeping the radius
	if not control.contains("nostampr"):
		var sn := _stamp_n(f, si, q.x, q.z)
		if sn != Vector2.ZERO:
			var d2s := Vector2(d.x, d.z)
			var intos := d2s.dot(sn)
			if intos < 0.0:
				var dss := d2s - sn * intos
				var q4 := st.p + Vector3(dss.x, 0.0, dss.y)
				var y4 := cell_h(f, si, q4.x, q4.z)
				if not is_nan(y4) and _ok(f, si, q4, nd, st):
					stats["stamp_slides"] = int(stats.get("stamp_slides", 0)) + 1
					st.blocked_by = "stamp"
					_put(f, st, si, q4, y4)
					return false
	stats.blocked += 1
	return false


## STRIPFIX 2b: unit normal pointing away from the nearest runtime-stamped cell within reach (ZERO if none within 1 m)
static func _stamp_n(f: Field, si: int, x: float, z: float) -> Vector2:
	var sh: Sheet = f.sheets[si]
	var nav = f.nav
	var cx := int(floor(x - sh.x0)) - 1
	var cz := int(floor(z - sh.z0)) - 1
	var best := 1.0
	var nrm := Vector2.ZERO
	var aw := int(nav.w)
	for dz in range(-1, 2):
		for dx in range(-1, 2):
			var lx := cx + dx
			var lz := cz + dz
			if lx < 0 or lz < 0 or lx >= sh.w - 2 or lz >= sh.h - 2:
				continue
			var ai: int = (sh.az + lz) * aw + sh.ax + lx
			if nav.solid[ai] == 1 and nav.base_solid[ai] == 0:
				var x0 := sh.x0 + 1.0 + lx
				var z0 := sh.z0 + 1.0 + lz
				var px := clampf(x, x0, x0 + 1.0)
				var pz := clampf(z, z0, z0 + 1.0)
				var v := Vector2(x - px, z - pz)
				if v.length() < best and v.length() > 1e-6:
					best = v.length()
					nrm = v / v.length()
	return nrm


## standable, or (a body already inside the wall's reach: spawned there, a stamp appeared) not deeper into it
static func _ok(f: Field, si: int, q: Vector3, nd: float, st: St) -> bool:
	if control == "nowall":
		return true
	# STRIPFIX 2 (CAUSE_STRIP card 3): the body's radius, not only its centre, stays out of a runtime-stamped cell (a stamp is whole 1 m cells)
	if not control.contains("nostampr") and not _hull_ok(f, st.p, q, st.radius, si == st.si):
		return false
	if control == "shift":   # FWWALL's red control (see standable)
		return standable(f, si, q.x, q.z, nd)
	var wq := wall_d(f, si, q.x, q.z)
	if wq >= nd:
		return true
	return si == st.si and wq > 0.0 and wq >= wall_d(f, si, st.p.x, st.p.z) + 1e-4


## DAISFIX (CAUSE_DAIS 3): a slide or axis target that lands short of the need line (the tangent step cuts inside the curved line: 0.3-1.5 mm
## measured) is moved out along the wall-distance gradient onto the line, then checked against the SAME need. Returns the target or INF.
static func _project(f: Field, si: int, q: Vector3, nd: float, st: St) -> Vector3:
	if control.contains("noproject"):
		return Vector3.INF
	var qq := q
	for i in 3:
		var y := cell_h(f, si, qq.x, qq.z)
		if is_nan(y):
			return Vector3.INF
		var wq := wall_d(f, si, qq.x, qq.z)
		if wq >= nd:
			return qq if _ok(f, si, qq, nd, st) else Vector3.INF
		if nd - wq > 0.01:      # only a hair short is projected (a real wall stays a wall)
			return Vector3.INF
		var g := wall_g(f, si, qq.x, qq.z)
		if g == Vector2.ZERO:
			return Vector3.INF
		qq += Vector3(g.x, 0.0, g.y) * (nd - wq + 0.0005)
	return Vector3.INF


static func _put(f: Field, st: St, si: int, q: Vector3, y0: float) -> void:
	# STRIPFIX 1 (CAUSE_STRIP card 2): where this sheet does not own the point (a ring sample, not one of its planner cells) and a joined sheet owns it
	# and is standable there, the body moves to that sheet: heights come from the owner (sheet 1 held 0.30 m where the true slope was 0.17 m)
	if not control.contains("noowner") and not _owns(f, si, q.x, q.z):
		var sh: Sheet = f.sheets[si]
		var yo := height(f, si, q.x, q.z, y0)
		for nb in sh.nbs:
			if _owns(f, nb, q.x, q.z) and standable(f, nb, q.x, q.z, need(f, st) if not f.fallback else 0.0) 					and absf(height(f, nb, q.x, q.z, cell_h(f, nb, q.x, q.z)) - yo) <= 0.3:   # the same floor here (never the deck 68 m up)
				stats["owner_switch"] = int(stats.get("owner_switch", 0)) + 1
				si = nb
				y0 = cell_h(f, si, q.x, q.z)
				break
	st.si = si
	st.p = Vector3(q.x, height(f, si, q.x, q.z, y0), q.z)


## STRIPFIX 1: is (x, z) one of sheet si's own planner cells (a free cell of the floor bake)
static func _owns(f: Field, si: int, x: float, z: float) -> bool:
	var sh: Sheet = f.sheets[si]
	var lx := int(floor(x - sh.x0)) - 1
	var lz := int(floor(z - sh.z0)) - 1
	if lx < 0 or lz < 0 or lx >= sh.w - 2 or lz >= sh.h - 2:
		return false
	var nav = f.nav
	return not is_nan(float(nav.heights[(sh.az + lz) * int(nav.w) + sh.ax + lx]))


## STRIPFIX 2 (final): the parked bodies' own plan hulls (every body the floor stamps, at the pose it rests in; rebuilt when the stamp changes). A
## body of radius r never comes nearer a hull it is within r of (moving along or away is fine); the 1 m stamp cells stay the planner's.
static var _hulls: Array = []          ## [{hull: PackedVector2Array, lo: Vector2, hi: Vector2, ylo: float, yhi: float}]
static var _hulls_key := -1
static var _hulls_nav = null

static func _hull_list(f: Field) -> Array:
	var nav = f.nav
	if nav.get("_cells_v66") == null:
		return []
	var key: int = int(nav.stamp_runs) * 1000 + int(nav.get("rest_restamps_v66") if nav.get("rest_restamps_v66") != null else 0)
	if key == _hulls_key and _hulls_nav == nav:
		return _hulls
	_hulls_key = key
	_hulls_nav = nav
	_hulls = []
	for b in (nav._cells_v66 as Dictionary).keys():
		if not is_instance_valid(b) or not (b is Node3D) or not (b as Node).is_inside_tree():
			continue
		for ch in (b as Node).find_children("*", "CollisionShape3D", true, false):   # one hull per part (a body's parts together are not convex)
			var cs := ch as CollisionShape3D
			if cs == null or cs.disabled or (cs.get_parent() is CollisionObject3D and cs.get_parent() != b):
				continue
			var pts := PackedVector3Array()
			if cs.shape is ConvexPolygonShape3D:
				pts = (cs.shape as ConvexPolygonShape3D).points
			elif cs.shape is BoxShape3D:
				var hb: Vector3 = (cs.shape as BoxShape3D).size * 0.5
				for sx in [-1.0, 1.0]:
					for sy in [-1.0, 1.0]:
						for sz in [-1.0, 1.0]:
							pts.append(Vector3(sx * hb.x, sy * hb.y, sz * hb.z))
			else:
				continue
			var xf: Transform3D = cs.global_transform
			var flat := PackedVector2Array()
			var ylo := INF
			var yhi := -INF
			for pt in pts:
				var w: Vector3 = xf * pt
				flat.append(Vector2(w.x, w.z))
				ylo = minf(ylo, w.y)
				yhi = maxf(yhi, w.y)
			if flat.size() < 3:
				continue
			var hull := Geometry2D.convex_hull(flat)
			if hull.size() >= 2 and hull[0].is_equal_approx(hull[hull.size() - 1]):
				hull.remove_at(hull.size() - 1)
			if hull.size() < 3:
				continue
			var lo := Vector2(INF, INF)
			var hi := Vector2(-INF, -INF)
			for v in hull:
				lo = lo.min(v)
				hi = hi.max(v)
			_hulls.append({"hull": hull, "lo": lo, "hi": hi, "ylo": ylo, "yhi": yhi})
	return _hulls


static func _hull_dist(h: Dictionary, x: float, z: float) -> float:
	var p2 := Vector2(x, z)
	var hull: PackedVector2Array = h.hull
	if Geometry2D.is_point_in_polygon(p2, hull):
		return 0.0
	var best := INF
	var m := hull.size()
	for i in m:
		best = minf(best, p2.distance_to(Geometry2D.get_closest_point_to_segment(p2, hull[i], hull[(i + 1) % m])))
	return best


static func _hull_ok(f: Field, p: Vector3, q: Vector3, r: float, same: bool) -> bool:
	for h in _hull_list(f):
		if q.x < (h.lo as Vector2).x - r or q.x > (h.hi as Vector2).x + r or q.z < (h.lo as Vector2).y - r or q.z > (h.hi as Vector2).y + r:
			continue
		if float(h.yhi) < q.y + 0.2 or float(h.ylo) > q.y + 1.8:
			continue
		var dq := _hull_dist(h, q.x, q.z)
		if dq < r:
			if not same:
				return false
			if dq < _hull_dist(h, p.x, p.z) - 1e-4:
				return false
	return true


## STRIPFIX 2 (first try, replaced by _hull_ok: the 1 m cells blocked at corners, holding Marine 17 at a parked vehicle): may a body of radius r step p -> q beside the stamps: for every runtime-stamped cell (stamp or shut door) within r of q, q must not
## be closer to it than p was (a body never comes nearer a stamped cell it is within reach of; moving along or away is fine)
static func _stamp_ok(f: Field, si: int, p: Vector3, q: Vector3, r: float, same: bool) -> bool:
	var sh: Sheet = f.sheets[si]
	var nav = f.nav
	var cx := int(floor(q.x - sh.x0)) - 1
	var cz := int(floor(q.z - sh.z0)) - 1
	var aw := int(nav.w)
	for dz in range(-1, 2):
		for dx in range(-1, 2):
			var lx := cx + dx
			var lz := cz + dz
			if lx < 0 or lz < 0 or lx >= sh.w - 2 or lz >= sh.h - 2:
				continue
			var ai: int = (sh.az + lz) * aw + sh.ax + lx
			if nav.solid[ai] == 1 and nav.base_solid[ai] == 0:
				var x0 := sh.x0 + 1.0 + lx
				var z0 := sh.z0 + 1.0 + lz
				var dq := Vector2(q.x - clampf(q.x, x0, x0 + 1.0), q.z - clampf(q.z, z0, z0 + 1.0)).length()
				if dq < r:
					if not same:
						return false
					var dp := Vector2(p.x - clampf(p.x, x0, x0 + 1.0), p.z - clampf(p.z, z0, z0 + 1.0)).length()
					if dq < dp - 1e-4:
						return false
	return true


## STRIPFIX 2: distance from (x, z) to the nearest runtime-stamped cell (stamp or shut door: solid now, free in the bake) among the 5 x 5 round it
static func _stamp_d(f: Field, si: int, x: float, z: float) -> float:
	var sh: Sheet = f.sheets[si]
	var nav = f.nav
	var cx := int(floor(x - sh.x0)) - 1
	var cz := int(floor(z - sh.z0)) - 1
	var best := 99.0
	var aw := int(nav.w)
	for dz in range(-2, 3):
		for dx in range(-2, 3):
			var lx := cx + dx
			var lz := cz + dz
			if lx < 0 or lz < 0 or lx >= sh.w - 2 or lz >= sh.h - 2:
				continue
			var ai: int = (sh.az + lz) * aw + sh.ax + lx
			if nav.solid[ai] == 1 and nav.base_solid[ai] == 0:
				var x0 := sh.x0 + 1.0 + lx
				var z0 := sh.z0 + 1.0 + lz
				var ddx := maxf(0.0, maxf(x0 - x, x - (x0 + 1.0)))
				var ddz := maxf(0.0, maxf(z0 - z, z - (z0 + 1.0)))
				best = minf(best, sqrt(ddx * ddx + ddz * ddz))
	return best


## after the capsule's move_and_slide (capsule mode): back to the map when settled on it; the fall into space kills (Costa 25 Nov: "like in halo
## when you fall off the map"), and the body is despawned early; a body lost off every map but not falling is put on the nearest free cell
static func after_slide(s, dt: float) -> void:
	var st := state(s)
	if st.mode != CAPSULE:
		return
	stats.capsule_steps += 1
	if DesWalk.is_desert(_nav(s)):   # DESERTMAP
		DesWalk.after_slide(s, st, _nav(s), dt, MAP)
		return
	return


static func fall_kill(s) -> void:
	if not s.alive:
		return
	stats.fell_dead += 1
	preload("res://fps/combat/damage.gd").fall_kill(s)   # Step 6f: hp 0 + die(-1), through the one damage call
	if s.director != null:
		s.director.stats["fell_dead_v66"] = int(s.director.stats.get("fell_dead_v66", 0)) + 1
	# clean up: the body is reaped after fall_despawn_s instead of 14 s (the director reaps at death_t > 14)
	s.death_t = 14.0 - FW.num("fall_despawn_s", 1.5)
	stats.despawned += 1


## ---- spawn snap (spawnsnap_v66): every soldier spawn on standable floor of its ship's map, away from drop edges -----------------------------

static func snap_spawn(nav, pos: Vector3) -> Vector3:
	if control == "nosnap":
		return pos
	if DesWalk.is_desert(nav):   # DESERTMAP: an open cell clear of cliff edges
		return DesWalk.snap_spawn(nav, pos)
	var f := field(nav)
	if f == null:
		return pos
	var lp := _w2l(f, pos)
	var edge := int(FW.num("spawn_edge_clear_cells", 2))
	var R := int(FW.num("spawn_edge_search_cells", 12))
	var aw: int = int(nav.w)
	var dy_max := 2.0       # a spawn stays on a floor near its own height (never the deck 68 m above a hollow wall pier)
	# already on good floor: unchanged (V65's floats)
	for si in nav.sheets.size():
		var j: int = nav._cell_in_sheet(si, lp)
		if j >= 0 and nav.solid[j] == 0 and int(nav.clear[j]) >= edge and absf(float(nav.heights[j]) - lp.y) <= FW.num("snap_off_m", 0.3) + 0.2:
			return pos
	var best := -1
	var bd := INF
	for want in [edge, 1]:
		for si in nav.sheets.size():
			var s: Dictionary = nav.sheets[si]
			if lp.y < float(s.y_min) - dy_max or lp.y > float(s.y_max) + dy_max:
				continue
			var lx0 := int(floor(lp.x - float(s.x0)))
			var lz0 := int(floor(lp.z - float(s.z0)))
			if lx0 < -R or lz0 < -R or lx0 >= int(s.w) + R or lz0 >= int(s.h) + R:
				continue
			for lz in range(maxi(0, lz0 - R), mini(int(s.h), lz0 + R + 1)):
				for lx in range(maxi(0, lx0 - R), mini(int(s.w), lx0 + R + 1)):
					var ni: int = (int(s.az) + lz) * aw + int(s.ax) + lx
					if nav.solid[ni] == 1 or int(nav.clear[ni]) < want:
						continue
					var hy: float = nav.heights[ni]
					var dyy := absf(hy - lp.y)
					if dyy > dy_max:
						continue
					var cx := float(s.x0) + lx + 0.5 - lp.x
					var cz := float(s.z0) + lz + 0.5 - lp.z
					var dd := cx * cx + cz * cz + 16.0 * dyy * dyy
					if dd < bd:
						bd = dd
						best = ni
		if best >= 0:
			break
	var q: Vector3 = nav.pos_of(Vector2i(best % aw, best / aw)) if best >= 0 else pos
	stats.spawn_snap += 1
	stats.spawn_snap_m = float(stats.spawn_snap_m) + Vector2(q.x - lp.x, q.z - lp.z).length()
	if best < 0:
		return pos
	stats["spawn_snap_dy_max"] = maxf(float(stats.get("spawn_snap_dy_max", 0.0)), absf(q.y - lp.y))
	var x := _l2w(f)
	return q if x == Transform3D.IDENTITY else x * q


## ---- the 30 Hz soldier clock and the hit boxes between two steps (soldierclock30_v66, hitlerp_v66) ---------------------------------------

static func clock30() -> bool:
	return FW.flag("soldierclock30_v66")


## does soldier s step on director tick t (half of them each tick, by id parity)
static func steps_on(s, t: int) -> bool:
	if control == "clock_all":
		return (t & 1) == 0
	return ((int(s.id) + t) & 1) == 0


## after a soldier's 30 Hz step: remember the last two sim poses (by director tick)
static func note_step(s, t: int) -> void:
	var st = s.fw_v66
	if st == null:
		if on():
			st = state(s)
		else:
			st = St.new()
			st.mode = CAPSULE
			s.fw_v66 = st
	st.prev_pos = st.cur_pos
	st.prev_yaw = st.cur_yaw
	if st.step_tick < 0:
		st.prev_pos = s.global_position
		st.prev_yaw = s.rotation.y
	st.cur_pos = s.global_position
	st.cur_yaw = s.rotation.y
	st.step_tick = t


## Q6 = B: the rig's top placed between the soldier's last two sim poses, the fraction from the director's tick count ONLY (never the render
## fraction or the drawn pose): at the step tick the boxes sit at the previous pose (where the drawn body starts its glide), one tick later halfway
static func place_hits(s, t: int) -> void:
	var rig = s.hitrig_v63
	if rig == null or rig.root == null:
		return
	var st = s.fw_v66
	if st == null or st.step_tick < 0:
		return
	var div := int(FW.num("clock_div", 2))
	if st.div_v66 > 0:
		div = st.div_v66   # DESERTMAP (desfar_v66): a far soldier's step covered more ticks
	var fr := clampf(float(t - st.step_tick) / float(div), 0.0, 1.0)
	var at: Vector3 = st.prev_pos.lerp(st.cur_pos, fr)
	var yaw := lerp_angle(st.prev_yaw, st.cur_yaw, fr)
	var inv: Basis = (s.global_transform.basis as Basis).inverse()
	var off: Vector3 = inv * (at - s.global_position)
	var rest := Transform3D(Basis(Vector3.UP, PI) * Basis.from_scale((s.model as Node3D).scale), Vector3.ZERO)
	(rig.root as Node3D).transform = Transform3D(Basis(Vector3.UP, wrapf(yaw - s.rotation.y, -PI, PI)), off) * rest


## ---- moving vehicles (vehfoot_v66) -----------------------------------------------------------------------------------------------------

## a moving vehicle's footprint pushes map soldiers out (to the nearest hull edge, onto standable floor); faster than veh_throw_mps toward him
## throws him into the capsule. hulls: [{"hull": PackedVector2Array (world plan), "ylo", "yhi", "vel": Vector3}]
static func vehicle_push(d: Node, hulls: Array) -> void:
	if hulls.is_empty():
		return
	var f := field(d.nav)
	if f == null:
		return
	var pad := FW.num("veh_pad_m", 0.05)
	var vthrow := FW.num("veh_throw_mps", 4.0)
	for s in d.soldiers:
		if not s.alive or s.fw_v66 == null or (s as Node).has_meta("crew_ride_v58"):   # a rider sits in the vehicle (CrewV58.riding)
			continue
		var st: St = s.fw_v66
		if st.mode != MAP:
			continue
		var p2 := Vector2(s.global_position.x, s.global_position.z)
		for hv in hulls:
			if s.global_position.y < float(hv.ylo) - 0.5 or s.global_position.y > float(hv.yhi):
				continue
			var hull: PackedVector2Array = hv.hull
			var r: float = st.radius + pad
			var inside := Geometry2D.is_point_in_polygon(p2, hull)
			var best := Vector2.INF
			var bdd := INF
			var m := hull.size()
			for i in m:
				var a: Vector2 = hull[i]
				var b: Vector2 = hull[(i + 1) % m]
				var cpt := Geometry2D.get_closest_point_to_segment(p2, a, b)
				var dd := cpt.distance_to(p2)
				if dd < bdd:
					bdd = dd
					best = cpt
			if not inside and bdd >= r:
				continue
			var vel: Vector3 = hv.vel
			var outn := (p2 - best).normalized() if not inside else (best - p2).normalized()
			if outn == Vector2.ZERO:
				outn = Vector2(vel.x, vel.z).normalized()
			if Vector2(vel.x, vel.z).length() > vthrow:   # hit by a fast vehicle: thrown (the capsule takes him)
				stats.veh_throw += 1
				st.blocked_by = "vehicle"
				throw(s, Vector3(vel.x, 2.5, vel.z))
				break
			var tgt := best + outn * r
			var lp := _w2l(f, Vector3(tgt.x, s.global_position.y, tgt.y))
			var si := st.si
			var y0 := cell_h(f, si, lp.x, lp.z)
			if is_nan(y0) or not standable(f, si, lp.x, lp.z, need(f, st) * 0.5):
				si = resolve(f, lp, 0.65, 0.0)
			if si < 0:
				stats.veh_throw += 1
				throw(s, Vector3(vel.x, 1.5, vel.z))
				break
			stats.veh_push += 1
			st.blocked_by = "vehicle"
			_enter_map(s, st, f, si, lp)
			p2 = Vector2(s.global_position.x, s.global_position.z)


## ---- ship-local drawing (shipframe_v66): the drawn snapshots in the ship's frame on a moving ship ----------------------------------------

static func draw_local(s) -> Transform3D:
	return Transform3D.IDENTITY


## ---- cover against the wall (Q2 = A) ----------------------------------------------------------------------------------------------------
## The tactical points sit on free cells (the bake's eroded ring keeps them ~1 m off the cover). With the fields file, a cover point taken by a map
## soldier is moved toward the cover it hides behind until the body stands wall_margin_m off it (radius + margin from the wall face): along the
## wall distance's downhill direction, only when that direction is a sector the point's own cover table calls blocked (tactics _make_point "c":
## the cover is there), at most 1.2 m, onto standable floor. The point (and its reservation, its id) is unchanged; only where the body stands.
static func settle_cover(s, q: Dictionary) -> void:
	if not on() or q.is_empty() or not q.has("idx") or not q.has("pos"):
		return
	var d = s.director
	if d == null or d.tactics == null:
		return
	var f := field(d.nav)
	if f == null or f.fallback:
		return
	var st := state(s)
	var pts: Array = d.tactics.points
	var idx := int(q.idx)
	if idx < 0 or idx >= pts.size():
		return
	var c: PackedByteArray = (pts[idx] as Dictionary).get("c", PackedByteArray())
	var p0: Vector3 = q.pos
	var lp := _w2l(f, p0)
	var si := resolve(f, lp, 0.6, 0.0)
	if si < 0:
		return
	var g := wall_g(f, si, lp.x, lp.z)
	if g == Vector2.ZERO:
		return
	var dir := -g
	var ok := false
	var n := c.size()
	for k in n:
		if c[k] == 1:
			var a := float(k) * TAU / float(n)
			if Vector2(cos(a), sin(a)).dot(dir) >= 0.7:
				ok = true
				break
	if not ok:
		return
	var nd := need(f, st)
	var go := minf(wall_d(f, si, lp.x, lp.z) - nd - 0.02, 1.2)
	if go < 0.05:
		return
	var best := Vector3.INF
	var k2 := 0
	while go >= 0.05 and k2 < 6:
		var qq := lp + Vector3(dir.x, 0.0, dir.y) * go
		var y0 := cell_h(f, si, qq.x, qq.z)
		if not is_nan(y0) and wall_d(f, si, qq.x, qq.z) >= nd:
			best = Vector3(qq.x, height(f, si, qq.x, qq.z, y0), qq.z)
			break
		go *= 0.6
		k2 += 1
	if best == Vector3.INF:
		return
	var x := _l2w(f)
	var wb: Vector3 = best if x == Transform3D.IDENTITY else x * best
	if q.get("peek_pos") is Vector3 and (q.peek_pos as Vector3).is_equal_approx(p0):
		q["peek_pos"] = wb
	q["pos"] = wb
	stats["cover_settled"] = int(stats.get("cover_settled", 0)) + 1
	stats["cover_settle_m"] = float(stats.get("cover_settle_m", 0.0)) + Vector2(wb.x - p0.x, wb.z - p0.z).length()
