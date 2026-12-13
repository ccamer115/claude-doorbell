extends SceneTree
## PARTS probe for the Mammoth greybox: bay drive-through, flight pad, fixed side stairs, fold doors, turret, load and cost, the switch.\n## GB2: old=<the previous greybox's asset dir> adds red controls run on the design this round replaces.
## Each check has a red control inside this file (run and expected to fail), reported as RED lines.
##   godot --headless --fixed-fps 60 --path . --script res://tests/v68/mammoth/probe_parts.gd -- out=<json> [dir=<asset dir>]
const W = preload("res://tests/v68/mammoth/gb_world.gd")
const HALF_W := 17.69          # half the locked width over the gun tubs (35.4 m / 2, measured on the lock build: 17.69)
var m
var space: PhysicsDirectSpaceState3D
var res := {"bay": [], "pad": [], "stow": [], "cost": {}, "switch": [], "reds": []}
var fails := 0
var red_miss := 0

func _initialize() -> void:
	_run.call_deferred()

func _box_hit(size: Vector3, xf: Transform3D, mask := 4 | 512) -> Array:
	var q := PhysicsShapeQueryParameters3D.new()
	var bx := BoxShape3D.new()
	bx.size = size
	q.shape = bx
	q.transform = xf
	q.collision_mask = mask
	q.margin = 0.0
	var out := []
	for h in space.intersect_shape(q, 8):
		var sh = h.collider.shape_owner_get_owner(h.collider.shape_find_owner(h.shape))
		out.append(String(sh.name) if sh != null else String(h.collider.name))
	return out

func _floor_y(x: float, z: float, from_y: float) -> float:
	var q := PhysicsRayQueryParameters3D.create(Vector3(x, from_y, z), Vector3(x, -2.0, z), 1 | 4 | 512)
	var h := space.intersect_ray(q)
	return h.position.y if h.has("position") else -99.0

## drive a box (the vehicle's body from 0.8 m up: tracks and wheels follow the ramp, a rigid box cannot) from the sand astern, up the stern ramp, through the bay, down the bow ramp
func _drive(wd: float, ht: float, ln: float, belly := 0.8) -> Dictionary:
	var z := -52.0
	var worst := ""
	var n := 0
	while z <= 52.0:
		var ax := ln * 0.35
		var yf := _floor_y(0.0, z + ax, 9.0)
		var yr := _floor_y(0.0, z - ax, 9.0)
		var pitch := atan2(yf - yr, 2.0 * ax)
		var cy := (yf + yr) / 2.0 + belly + (ht - belly) / 2.0
		var bs := Basis(Vector3.RIGHT, -pitch)
		var hit := _box_hit(Vector3(wd, ht - belly, ln), Transform3D(bs, Vector3(0, cy, z)))
		if not hit.is_empty():
			return {"ok": false, "at_z": snappedf(z, 0.01), "hits": hit}
		z += 0.25
		n += 1
	return {"ok": true, "stations": n}

func _bay() -> void:
	var veh := [["Mongoose", 1.88, 1.55, 3.22], ["Warthog", 2.81, 3.06, 5.44], ["Wolverine", 4.47, 4.49, 8.10], ["Badger (ex-Cobra)", 5.57, 5.26, 9.24], ["Scorpion", 7.17, 4.74, 9.95],
		["Grizzly", 7.46, 5.65, 12.38], ["Rhino", 8.68, 5.04, 15.60], ["Elephant R6b", 14.27, 12.40, 27.88]]
	m.ramps_down(true); m.snap()
	await physics_frame
	await physics_frame
	for v in veh:
		var r := _drive(v[1], v[2], v[3])
		r["name"] = v[0]; r["size"] = [v[1], v[2], v[3]]
		if r.ok:
			var lo := float(v[1])
			var hi := 20.0
			for i in 9:
				var mid := (lo + hi) / 2.0
				if _drive(mid, v[2], v[3]).ok: lo = mid
				else: hi = mid
			r["max_width_m"] = snappedf(lo, 0.05)
			lo = float(v[2]); hi = 12.0
			for i in 9:
				var mid2 := (lo + hi) / 2.0
				if _drive(v[1], mid2, v[3]).ok: lo = mid2
				else: hi = mid2
			r["max_height_m"] = snappedf(lo, 0.05)
		(res["bay"] as Array).append(r)
		print("BAY ", v[0], " ", v[1], " x ", v[2], " x ", v[3], ": ", "drives through, room for %.2f m wide, %.2f m high" % [r.get("max_width_m", 0), r.get("max_height_m", 0)] if r.ok else "does NOT fit, first touch at z %.1f on %s" % [r.at_z, str(r.hits)])
	# the Scorpion must fit; the Elephant result is information (open question with Costa)
	for r in res["bay"]:
		if r.name != "Elephant R6b" and not r.ok: fails += 1
	# red control: ramps raised for travel, the same Scorpion drive must fail
	m.ramps_down(false); m.snap()
	await physics_frame
	await physics_frame
	var red := _drive(7.17, 4.74, 9.95)
	_red("bay drive with the ramps raised", not red.ok, "Scorpion stopped at z %s" % str(red.get("at_z", "?")))
	res["ramp_tip_travel_y"] = snappedf(_ramp_tip_y(), 0.01)
	m.ramps_down(true); m.snap()
	await physics_frame

func _ramp_tip_y() -> float:
	var lo := 1e9
	for c in (m.bodies["RAMP_STERN"] as Node).get_children():
		if c is CollisionShape3D and c.shape is ConvexPolygonShape3D:
			for p in _pts(c):
				lo = minf(lo, ((c as Node3D).global_transform * p).y)
	return lo

func _red(name: String, failed_as_wanted: bool, note: String) -> void:
	(res["reds"] as Array).append({"name": name, "seen_failing": failed_as_wanted, "note": note})
	print("RED ", name, ": ", "fails as it should" if failed_as_wanted else "DID NOT FAIL", " (", note, ")")
	if not failed_as_wanted: red_miss += 1

## lower a craft's bounding box onto the pad; where does it come to rest and how much room is round it
func _land(wd: float, ht: float, ln: float, centre: Vector3, yaw: float) -> Dictionary:
	var bs := Basis(Vector3.UP, yaw)
	var y := centre.y + 25.0
	var rest := -1.0
	var on := []
	while y > centre.y - 0.5:
		var hit := _box_hit(Vector3(wd, ht, ln), Transform3D(bs, Vector3(centre.x, y + ht / 2.0, centre.z)), 4 | 512)
		if not hit.is_empty():
			rest = y + 0.02
			on = hit
			break
		y -= 0.02
	var ok := rest >= 0.0 and rest - centre.y < 0.12
	var d := {"ok": ok, "rest_above_pad_m": snappedf(rest - centre.y, 0.01), "rests_on": on}
	if ok:
		# room: grow the box sideways at 0.3 m above the deck until it touches something
		var lo := 1.0
		var hi := 3.0
		for i in 8:
			var mid := (lo + hi) / 2.0
			if _box_hit(Vector3(wd * mid, ht, ln * mid), Transform3D(bs, Vector3(centre.x, centre.y + 0.3 + ht / 2.0, centre.z)), 4 | 512).is_empty(): lo = mid
			else: hi = mid
		d["grow_before_touch"] = snappedf(lo, 0.01)
	return d

func _pad() -> void:
	var pc := m.marker("PAD_CENTRE") as Vector3
	var r := float(m.meta.pad.radius)
	var craft := [["Crossbow (ex-Falcon)", 11.32, 3.99, 11.40], ["Ballista (ex-Hawk)", 9.88, 4.22, 16.40], ["Drawbridge (ex-Pelican)", 25.30, 10.72, 33.80], ["Trebuchet (ex-Vulture)", 20.25, 15.03, 35.10]]
	for c in craft:
		var best := {}
		for yaw in [0.0, PI / 2.0, PI]:
			var d := _land(c[1], c[2], c[3], pc, yaw)
			d["heading_deg"] = int(round(rad_to_deg(yaw)))
			if best.is_empty() or (d.ok and not best.ok) or (d.ok and best.ok and d.get("grow_before_touch", 0) > best.get("grow_before_touch", 0)): best = d
		best["name"] = c[0]; best["size"] = [c[1], c[2], c[3]]
		best["overhang_m"] = snappedf(maxf(0.0, Vector2(c[1], c[3]).length() / 2.0 - r), 0.1)
		(res["pad"] as Array).append(best)
		print("PAD ", c[0], " ", c[1], " x ", c[2], " x ", c[3], ": ", ("sets down on the pad deck (heading %d, box corners reach %.1f m past the pad edge, box can grow x%.2f before it touches anything)" % [best.heading_deg, best.overhang_m, best.grow_before_touch]) if best.ok else ("does NOT set down: comes to rest %.2f m above the deck on %s" % [best.rest_above_pad_m, str(best.rests_on)]))
	# the two small craft must be able to set down
	for d in res["pad"]:
		if (String(d.name).begins_with("Crossbow") or String(d.name).begins_with("Ballista")) and not d.ok: fails += 1
	# the pad must be there for craft in the far (outer) set too
	m.set_detail("outer")
	await physics_frame
	await physics_frame
	# asked on layer 4 ("Vehicles"), the layer the game's vehicles, craft checks and bodies read; nothing in the game reads 1024
	var q := PhysicsRayQueryParameters3D.create(pc + Vector3(0, 20, 0), pc - Vector3(0, 3, 0), 4)
	var h := space.intersect_ray(q)
	var oy: float = h.position.y if h.has("position") else -99.0
	res["pad_outer_set_y"] = snappedf(oy, 0.01)
	res["pad_y"] = snappedf(pc.y, 0.01)
	if absf(oy - pc.y) > 0.15: fails += 1
	print("PAD outer set, asked on the Vehicles layer: deck at ", snappedf(oy, 0.01), " m, walk set pad at ", snappedf(pc.y, 0.01), " m", "" if absf(oy - pc.y) <= 0.15 else "  FAIL")
	# and a level shot at the side of the hull, 8 m up, must stop on the outer shell
	var q2 := PhysicsRayQueryParameters3D.create(Vector3(-70, 8, 0), Vector3(0, 8, 0), 4)
	var h2 := space.intersect_ray(q2)
	var sx: float = h2.position.x if h2.has("position") else 99.0
	res["outer_side_hit_x"] = snappedf(sx, 0.01)
	if sx > -12.0: fails += 1
	print("PAD outer set, a level shot at the starboard side on the Vehicles layer: stops at x ", snappedf(sx, 0.01), "" if sx <= -12.0 else "  FAIL (passes through)")
	# red control: the outer pieces left on a layer the game does not read (as first built): the same shot passes through
	var keep := {}
	for nm in m.bodies.keys():
		keep[nm] = (m.bodies[nm] as CollisionObject3D).collision_layer
		(m.bodies[nm] as CollisionObject3D).collision_layer = keep[nm] & ~4
	await physics_frame
	var h3 := space.intersect_ray(q2)
	_red("outer set left off the Vehicles layer", not h3.has("position"), "the level shot " + ("passes through the hull" if not h3.has("position") else "still stops"))
	for nm in m.bodies.keys(): (m.bodies[nm] as CollisionObject3D).collision_layer = keep[nm]
	m.set_detail("walk")
	await physics_frame
	await physics_frame
	# red control: the same landing 8 m further forward, into the citadel's stern wall
	var red := _land(11.32, 3.99, 11.40, pc + Vector3(0, 0, 8.0), 0.0)
	_red("Crossbow lowered 8 m forward of the pad centre", not red.ok, "rests %.2f m above the deck on %s" % [red.rest_above_pad_m, str(red.rests_on).left(60)])

func _shapes(names: Array) -> Array:
	var out := []
	for nm in names:
		for c in (m.bodies[nm] as Node).get_children():
			if c is CollisionShape3D and not c.disabled: out.append(c)
	return out

## a shape's corner points: a convex piece's own, or (GB3c) a rail-end post's cylinder as an 8-sided prism
static func _pts(c: CollisionShape3D) -> PackedVector3Array:
	if c.shape is ConvexPolygonShape3D: return (c.shape as ConvexPolygonShape3D).points
	var out := PackedVector3Array()
	if c.shape is CylinderShape3D:
		var cy := c.shape as CylinderShape3D
		for i in 8:
			var a := i * TAU / 8.0
			for y in [-cy.height * 0.5, cy.height * 0.5]: out.append(Vector3(cos(a) * cy.radius, y, sin(a) * cy.radius))
	return out

func _reach(names: Array) -> Dictionary:
	## how far out and how low the parts reach, in the Mammoth's own frame
	var mx := 0.0
	var lo := 1e9
	var inv: Transform3D = m.global_transform.affine_inverse()
	for c in _shapes(names):
		for p in _pts(c):
			var q: Vector3 = inv * ((c as Node3D).global_transform * p)
			mx = maxf(mx, absf(q.x)); lo = minf(lo, q.y)
	return {"reach_m": mx, "low_m": lo}

func _clash(names: Array, skip: Array) -> Array:
	## which fixed pieces do these moving parts cut into (more than 2 cm)
	var ex := []
	for nm in skip: ex.append((m.bodies[nm] as CollisionObject3D).get_rid())
	var bad := {}
	for c in _shapes(names):
		var pts: PackedVector3Array = _pts(c)
		var cen := Vector3.ZERO
		for p in pts: cen += p
		cen /= pts.size()
		var small := PackedVector3Array()
		for p in pts:
			var d := p - cen
			small.append(cen + d * maxf(0.0, 1.0 - 0.02 / maxf(d.length(), 0.021)))
		var sh := ConvexPolygonShape3D.new()
		sh.points = small
		var q := PhysicsShapeQueryParameters3D.new()
		q.shape = sh
		q.transform = (c as Node3D).global_transform
		q.collision_mask = 4 | 512 | 1
		q.exclude = ex
		for h in space.intersect_shape(q, 6):
			var o = h.collider.shape_owner_get_owner(h.collider.shape_find_owner(h.shape))
			bad["%s into %s" % [String(c.name).trim_prefix("WALK_"), String(o.name).trim_prefix("WALK_") if o != null else String(h.collider.name)]] = true
	return bad.keys()

## the greybox this round replaces (old=<asset dir>), parked 500 m away with its own motion off: red controls run on the old design
func _old() -> Node3D:
	var a := W.args()
	if not a.has("old"): return null
	var o = W.MG.spawn(root, Transform3D(Basis.IDENTITY, Vector3(500, 0, 0)), String(a["old"]))
	if o != null:
		o.set_physics_process(false)
		o.set_process(false)
	return o

func _pts_of(mm: Node3D, names: Array, part := "") -> Array:
	## every collision point of these bodies (or of the HULL pieces whose name holds `part`), in that Mammoth's own frame
	var out := []
	var inv: Transform3D = mm.global_transform.affine_inverse()
	for nm in names:
		for c in (mm.bodies[nm] as Node).get_children():
			if c is CollisionShape3D and not c.disabled and (part == "" or String(c.name).find(part) >= 0):
				for p in _pts(c): out.append(inv * ((c as Node3D).global_transform * p))
	return out

func _fold_state() -> Dictionary:
	## per end: how far the outer plate stands proud of the hull face, how far B and C sit inside it, the lowest point of all three
	var d := {}
	var face := float(m.meta.fold.mouth.face_z)
	for e in [["RAMP_STERN", -1.0], ["RAMP_BOW", 1.0]]:
		var nm: String = e[0]
		var sg: float = e[1]
		var za := -1e9
		var zbc := -1e9
		var lo := 1e9
		for p in _pts_of(m, [nm]):
			za = maxf(za, p.z * sg); lo = minf(lo, p.y)
		for p in _pts_of(m, [nm + "_B", nm + "_C"]):
			zbc = maxf(zbc, p.z * sg); lo = minf(lo, p.y)
		d[nm] = {"proud_m": za - face, "bc_inside_m": face - zbc, "low_m": lo}
	return d

func _stow() -> void:
	var S: Array = res["stow"]
	# fixed side stairs (Costa 20:41Z 7 Dec: "they shouldn't be retractable"): inside the hull's own half width, clear of the sand
	var sp := _pts_of(m, ["HULL"], "side_stair")
	var mx := 0.0
	var lo := 1e9
	for q in sp:
		mx = maxf(mx, absf(q.x)); lo = minf(lo, q.y)
	S.append({"name": "side stairs (fixed, both sides): inside the hull's own half width", "ok": mx <= HALF_W and sp.size() > 0, "value_m": snappedf(mx, 0.01), "limit_m": HALF_W, "points": sp.size()})
	S.append({"name": "side stairs (fixed): lowest point above the sand (the jump step's underside)", "ok": lo > 0.5, "value_m": snappedf(lo, 0.01)})
	var o = _old()
	if o != null:
		var op: Array = _pts_of(o, ["SQUAD_STAIR_S", "SQUAD_STAIR_P"])
		var omx := 0.0
		for q in op: omx = maxf(omx, absf(q.x))
		_red("the same half-width check on the squad stairs this round replaces (left down)", omx > HALF_W, "reach %.2f m against %.2f m" % [omx, HALF_W])
	# fold doors: closed for travel
	m.ramps_down(false); m.snap()
	await physics_frame
	await physics_frame
	var fc := _fold_state()
	var cl := _clash(["RAMP_BOW", "RAMP_BOW_B", "RAMP_BOW_C", "RAMP_STERN", "RAMP_STERN_B", "RAMP_STERN_C"], ["RAMP_BOW", "RAMP_BOW_B", "RAMP_BOW_C", "RAMP_STERN", "RAMP_STERN_B", "RAMP_STERN_C"])
	for nm in fc.keys():
		var f: Dictionary = fc[nm]
		S.append({"name": "%s closed: outer plate flush with the hull face (no more than 2 cm proud)" % nm, "ok": f.proud_m <= 0.02 and f.proud_m >= -0.05, "value_m": snappedf(f.proud_m, 0.001)})
		S.append({"name": "%s closed: B and C folded behind the outer plate" % nm, "ok": f.bc_inside_m > 0.25, "value_m": snappedf(f.bc_inside_m, 0.01)})
		S.append({"name": "%s closed: lowest point above the sand" % nm, "ok": f.low_m > 3.0, "value_m": snappedf(f.low_m, 0.01)})
	S.append({"name": "fold doors closed: cut into nothing", "ok": cl.is_empty(), "hits": cl})
	if o != null:
		o.value["RAMP_STERN"] = o.pose("RAMP_STERN", "travel")
		o._place()
		var zmax := -1e9
		for q in _pts_of(o, ["RAMP_STERN"]): zmax = maxf(zmax, -q.z)
		_red("the same flush check on the one-piece ramp this round replaces (raised for travel)", zmax - float(m.meta.fold.mouth.face_z) > 0.02, "stands %.2f m proud of the stern face" % (zmax - float(m.meta.fold.mouth.face_z)))
		o.queue_free()
	# red control: A stopped 5 degrees short of closed
	m.set_physics_process(false)
	var keep: float = m.value["RAMP_STERN"]
	m.value["RAMP_STERN"] = keep - signf(keep) * deg_to_rad(5.0)
	m._place()
	var fr := _fold_state()
	_red("the flush check with the stern plate 5 degrees short of closed", fr["RAMP_STERN"].proud_m > 0.02, "%.2f m proud" % fr["RAMP_STERN"].proud_m)
	m.value["RAMP_STERN"] = keep
	m._place()
	m.set_physics_process(true)
	# open and close again, sampling every 5 frames: nothing cuts into the hull, nothing goes under the sand before the last tilt
	var fb := ["RAMP_BOW", "RAMP_BOW_B", "RAMP_BOW_C", "RAMP_STERN", "RAMP_STERN_B", "RAMP_STERN_C"]
	for down in [true, false]:
		m.ramps_down(down)
		var rm := {}
		var low_fold := 1e9          # while B and C move (A level)
		var low_swing := 1e9         # while A swings between closed and level
		var t := 0
		while not m.is_still() and t < 3000:
			await physics_frame
			t += 1
			if t % 5 == 0:
				for k in _clash(fb, fb):
					if not String(k).ends_with("Ground"): rm[k] = true
				for e in ["RAMP_STERN", "RAMP_BOW"]:
					var lvl: bool = m._at(e, "level")
					var between: bool = absf(m.value[e]) >= absf(m.pose(e, "level")) - 1e-4
					var y := 1e9
					for q in _pts_of(m, [e, e + "_B", e + "_C"]): y = minf(y, q.y)
					if lvl: low_fold = minf(low_fold, y)
					elif between: low_swing = minf(low_swing, y)
		var word := "opening" if down else "closing"
		S.append({"name": "fold doors %s: cut into nothing on the way" % word, "ok": rm.is_empty(), "hits": rm.keys(), "secs": snappedf(t / 60.0, 0.1)})
		S.append({"name": "fold doors %s: lowest point while B and C fold (A level)" % word, "ok": low_fold > 0.5, "value_m": snappedf(low_fold, 0.01)})
		S.append({"name": "fold doors %s: lowest point while A swings between closed and level" % word, "ok": low_swing > 0.5, "value_m": snappedf(low_swing, 0.01)})
	# at rest down: the toe lies on the sand (its wedge tip sits in it, as the lock's ramp toe did)
	m.ramps_down(true); m.snap()
	await physics_frame
	var rest := _fold_state()
	res["fold_down_low_m"] = snappedf(rest["RAMP_STERN"].low_m, 0.01)
	# red control: the plain order (A all the way down, then B, then C): C swings under B into the sand
	m.set_physics_process(false)
	m.value["RAMP_STERN"] = 0.0; m.value["RAMP_STERN_B"] = 0.0; m.value["RAMP_STERN_C"] = m.pose("RAMP_STERN_C", "travel")
	var worst := 1e9
	for i in 37:
		m.value["RAMP_STERN_C"] = m.pose("RAMP_STERN_C", "travel") * (1.0 - i / 36.0)
		m._place()
		for q in _pts_of(m, ["RAMP_STERN_C"]): worst = minf(worst, q.y)
	_red("the lowest-point check with C unfolding after A is down (no level stage)", worst <= 0.5, "C reaches %.2f m" % worst)
	m.set_physics_process(true)
	m.ramps_down(true); m.snap()
	await physics_frame
	# turret: traverse 30 degrees each way
	var base := _clash(["TURRET_MAIN"], ["TURRET_MAIN"])
	var tm := {}
	for deg in [30.0, -30.0, 0.0]:
		m.turret_aim(deg)
		var t := 0
		while not m.is_still() and t < 900:
			await physics_frame
			t += 1
			if t % 5 == 0:
				for k in _clash(["TURRET_MAIN"], ["TURRET_MAIN"]):
					if not base.has(k): tm[k] = true
	S.append({"name": "main turret 30 degrees each way: cuts into nothing new", "ok": tm.is_empty(), "hits": tm.keys(), "touching_at_rest": base})
	for s in S:
		if s.has("ok") and not s.ok: fails += 1
		print("STOW ", s.name, ": ", ("ok" if s.ok else "FAIL") if s.has("ok") else "", " ", s.get("value_m", ""), " ", str(s.get("hits", "")).left(200))
	m.ramps_down(true); m.snap()
	await physics_frame

func _frames_ms(n: int) -> float:
	var t0 := Time.get_ticks_usec()
	for i in n: await physics_frame
	return (Time.get_ticks_usec() - t0) / 1000.0 / n

func _cost() -> void:
	var C: Dictionary = res["cost"]
	C["shapes"] = m.counts
	var surf := 0
	var tri := 0
	var nodes := 0
	for b in m.bodies.values():
		for c in (b as Node).get_children():
			if c is MeshInstance3D:
				nodes += 1
				surf += (c as MeshInstance3D).mesh.get_surface_count()
	C["mesh_nodes"] = nodes
	C["draw_surfaces"] = surf
	C["tris"] = int(m.meta.tris)
	# twenty bodies pacing the gun deck and the bay
	var walkers := []
	for i in 20:
		var p := Vector3(-6.0 + (i % 5) * 3.0, 4.6, -20.0 + (i / 5) * 8.0)
		walkers.append(W.walker(root, p))
	var modes := ["walk", "outer", "walk"]
	for k in 3:
		m.set_detail(modes[k])
		for i in 20: await physics_frame
		var t0 := Time.get_ticks_usec()
		for f in 300:
			for i in walkers.size():
				var b: CharacterBody3D = walkers[i]
				var a := f * 0.02 + i
				b.velocity = Vector3(cos(a) * 2.0, (b.velocity.y - 9.8 / 60.0) if not b.is_on_floor() else -0.5, sin(a) * 2.0)
				b.move_and_slide()
			await physics_frame
		C["ms_per_frame_20_bodies_" + modes[k] + ("_again" if k == 2 else "")] = snappedf((Time.get_ticks_usec() - t0) / 1000.0 / 300.0, 0.001)
	for b in walkers: b.queue_free()
	m.set_detail("walk")
	C["note"] = "measured on a cloud CPU with no graphics card, not on the PC; the frame time includes the test loop itself"
	print("COST ", JSON.stringify(C))

func _switch() -> void:
	var S: Array = res["switch"]
	var MG = W.MG
	OS.set_environment(MG.ENV, "")
	var a = MG.spawn(root, Transform3D(Basis.IDENTITY, Vector3(500, 0, 0)), String(W.args().get("dir", MG.DIR)))
	S.append({"name": "data file as shipped, no override: nothing spawns", "ok": a == null})
	OS.set_environment(MG.ENV, "on")
	var b = MG.spawn(root, Transform3D(Basis.IDENTITY, Vector3(500, 0, 0)), String(W.args().get("dir", MG.DIR)))
	S.append({"name": "override on: the Mammoth spawns", "ok": b != null})
	_red("the OFF check, run with the override on", b != null, "spawn returned %s" % ("a Mammoth" if b != null else "nothing"))
	if b != null: b.queue_free()
	OS.set_environment(MG.ENV, "off")
	var c = MG.spawn(root, Transform3D(Basis.IDENTITY, Vector3(500, 0, 0)), String(W.args().get("dir", MG.DIR)))
	S.append({"name": "override off: nothing spawns", "ok": c == null})
	var flag = MG.cfg_read().get("flags", {}).get(MG.FLAG, null)
	S.append({"name": "the data file ships with the switch false", "ok": flag == false})
	OS.set_environment(MG.ENV, "on")
	for s in S:
		if not s.ok: fails += 1
		print("SWITCH ", s.name, ": ", "ok" if s.ok else "FAIL")

func _run() -> void:
	var a := W.args()
	W.ground(root)
	var t0 := Time.get_ticks_msec()
	m = W.mammoth(root)
	if m == null:
		print("PARTS: no Mammoth"); quit(2); return
	res["cost"]["spawn_ms"] = Time.get_ticks_msec() - t0
	for i in 3: await physics_frame
	space = root.get_world_3d().direct_space_state
	var only := String(a.get("only", ""))
	if only == "" or only == "bay": await _bay()
	if only == "" or only == "pad": await _pad()
	if only == "" or only == "stow": await _stow()
	if only == "" or only == "cost": await _cost()
	if only == "" or only == "switch": _switch()
	res["fails"] = fails
	res["reds_not_failing"] = red_miss
	print("PARTS ", "PASS" if fails == 0 and red_miss == 0 else "FAIL", ": ", fails, " fails, ", (res["reds"] as Array).size() - red_miss, " of ", (res["reds"] as Array).size(), " red controls fail as they should")
	if a.has("out"):
		var f := FileAccess.open(a["out"], FileAccess.WRITE)
		f.store_string(JSON.stringify(res, " "))
		f.close()
	quit(0 if fails == 0 and red_miss == 0 else 1)
