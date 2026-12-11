## V66 lane CRASH (S-2026-11-27-CRASH), switch hulldmg_v66: where a craft is hurt shows on its hull. Everything here is fiction (a video game).
## Costa 27 Nov 02:16 UTC: "certain areas of the hull damage based on where it crashes. Maybe we have like 4 different areas that it could like crush in on ...
## and then maybe like especially the engines. You shoot it at an engine. We have an engine that could maybe fall off or just is like crumpled ... make it
## believable per ship."
## The framework (data: data/v66/crash.json values.hull; per craft 4 areas + its engines):
##   - an AREA is a box in the craft's own frame, given as fractions of the craft's collision box (derived at load: never typed coordinates);
##     each mesh part of the model belongs to the first area holding its centre. Hits (by the hit piece's place, a burst's centre) and the touchdown
##     (the area that meets the ground first: the one lowest along the surface normal) add "crush" to an area (0..1);
##   - CRUMPLE: the area's parts are squashed inward along the blow (up to crush_max of their size), skewed a little, darkened. A STAND-IN built from the
##     approved model's own parts (Rule 5 fill, labelled): the real look is Astra's pre-broken parts (brief owed). A model that is one mesh (Longsword,
##     Seraph) cannot crumple by area: it gets the smoke at the area only (gap row G-HULL-1);
##   - ENGINES: a shot-out engine (its dmgzone, or the side the jam picked) either DETACHES (its parts leave the hull as one rigid piece that tumbles and
##     settles; it blocks bullets and lies until the craft's wreck sinks) or CRUMPLES in place (squashed, burning), per craft;
##   - the wreck inherits all of it (same part names on the fresh model); the pad replacement comes back whole.
## Views (Rule 10): the first-person game. Nothing under sim/ reads this.
extends RefCounted

const L := preload("res://fps/v66/crash/loader.gd")

## gauge controls only; never set in the game
static var control_one_area := false     ## every hit and touchdown goes to the first area (the HULLAREA red control)
static var control_no_detach := false    ## engines never detach (the HULLENGINE red control)


static func on() -> bool:
	return L.flag("hulldmg_v66")


static func hull_row(c) -> Dictionary:
	var t: Dictionary = L.value("hull", {})
	var id := String(c.get("actor_id")) if c.get("actor_id") != null else "pelican"
	if not t.has(id) and id.contains("banshee"):
		id = "banshee"
	var r: Dictionary = (t.get(id, t.get("_default", {})) as Dictionary).duplicate()
	r = load("res://fps/v66/ffx02/hull.gd").hull_row(c, r)   # FFX02 (ffx02_hullparts_v66): the swapped models' engine rows
	for k in t.keys():   # the table's own numbers (crush_max, squash_x, ...) unless the craft's row has its own
		if not (t[k] is Dictionary) and not r.has(k):
			r[k] = t[k]
	return r


## The craft's box in its own frame (its collision pieces).
static func box_of(c) -> AABB:
	var M = load("res://fps/v66/crash/mgr.gd")
	var box := AABB()
	var first := true
	for part in M._pieces(c):
		var cs := part as CollisionShape3D
		if cs == null or cs.shape == null:
			continue
		for p in M._shape_points(cs.shape):
			var lp: Vector3 = cs.transform * p
			if first:
				box = AABB(lp, Vector3.ZERO)
				first = false
			else:
				box = box.expand(lp)
	return box


## Area boxes in the craft's frame: [{id, box}] from the row's fractions. f = [x0, x1, y0, y1, z0, z1] of the craft box (z0 = nose: -Z is forward).
static func areas(c) -> Array:   # cached per craft: its collision box and the area table do not change (the desert lane's frame-rate hunt, 28 Nov)
	var s := st(c)
	if s.has("areas_cache"):
		return s.areas_cache
	s.areas_cache = _areas(c)
	return s.areas_cache


static func _areas(c) -> Array:
	var b := box_of(c)
	var out: Array = []
	for a in (hull_row(c).get("areas", []) as Array):
		var f: Array = a.get("f", [0, 1, 0, 1, 0, 1])
		var lo := Vector3(lerpf(b.position.x, b.end.x, float(f[0])), lerpf(b.position.y, b.end.y, float(f[2])), lerpf(b.position.z, b.end.z, float(f[4])))
		var hi := Vector3(lerpf(b.position.x, b.end.x, float(f[1])), lerpf(b.position.y, b.end.y, float(f[3])), lerpf(b.position.z, b.end.z, float(f[5])))
		out.append({"id": String(a.get("id", "area")), "box": AABB(lo, hi - lo), "mirror_x": bool(a.get("mirror_x", false))})
	return out


static func area_at(c, local: Vector3) -> String:
	var ar := areas(c)
	if ar.is_empty():
		return ""
	if control_one_area:
		return String(ar[0].id)
	for a in ar:
		var bx: AABB = a.box
		if bx.has_point(local) or (bool(a.mirror_x) and bx.has_point(Vector3(-local.x, local.y, local.z))):
			return String(a.id)
	var best := ""
	var bd := INF
	for a in ar:
		var d := (a.box as AABB).get_center().distance_to(local)
		if d < bd:
			bd = d
			best = String(a.id)
	return best


static func st(c) -> Dictionary:
	if not c.has_meta("hull66"):
		c.set_meta("hull66", {"crush": {}, "dir": {}, "engines_out": {}, "detached": [], "saved": {}, "hidden": [], "hits": 0})
	return c.get_meta("hull66")


## Mesh parts of a model with their centres in the craft's frame: [{node, centre}].
static func parts(c, model: Node3D) -> Array:   # cached per model: each part's centre and area are taken once (it was a full tree walk per hit, and per part)
	if model == null:
		return []
	var s := st(c)
	var key := model.get_instance_id()
	var pc: Dictionary = s.get("parts_cache", {})
	if pc.has(key):
		return pc[key]
	var out := _parts(c, model)
	for e in out:
		e.area = area_at(c, e.centre)
	pc[key] = out
	s.parts_cache = pc
	return out


static func _parts(c, model: Node3D) -> Array:
	var out: Array = []
	if model == null:
		return out
	var inv: Transform3D = (c as Node3D).global_transform.affine_inverse()
	for mi in model.find_children("*", "MeshInstance3D", true, false):
		var m := mi as MeshInstance3D
		if load("res://fps/v66/ffx02/hull.gd").skip(m):   # FFX02 (ffx02_hullparts_v66): a merged part's mesh-less node is a part; the skinned drawing is not
			continue
		if m.has_meta("livemerge_v66"):   # J-95 livemerge_v66: a merged drawing of other parts, not a part (only exists with the switch on)
			continue
		var ab: AABB = load("res://fps/v66/ffx02/hull.gd").aabb(m)   # FFX02
		out.append({"node": m, "centre": inv * (m.global_transform * ab.get_center()), "size": ab.size})
	return out


# ---- events ------------------------------------------------------------------------------------------------------------------------------------------------

## A hit of `take` hull points at `local` (the craft's frame; INF when unknown: the craft's middle).
static func on_hit(c, take: float, zone: String, local: Vector3) -> void:
	if not on() or c == null or take <= 0.0:
		return
	var s := st(c)
	s.hits = int(s.hits) + 1
	var per: float = float(hull_row(c).get("crush_per_quarter_hull", 1.0))
	var maxhp: float = float(c.get_meta("cr66").max) if c.has_meta("cr66") else 800.0
	var amount := take / maxf(1.0, maxhp * 0.25) * per
	if not local.is_finite():   # where it landed is not known (a round with no hit piece): spread over the hull, a quarter to each area
		for a in areas(c):
			_add(c, String(a.id), amount * 0.25, Vector3.DOWN)
		return
	var area := area_at(c, local)
	if area == "":
		return
	_add(c, area, amount, (local - box_of(c).get_center()).normalized())


## Touchdown: the area lowest along the surface normal takes the blow (belly-in 0.35, hard 0.5-0.9, fatal 1.0 and every area 0.6).
static func on_touchdown(c, outcome: String, severity: float, n: Vector3) -> void:
	if not on():
		return
	var ar := areas(c)
	if ar.is_empty():
		return
	var xf: Transform3D = (c as Node3D).global_transform
	var low := ""
	var lowest := INF
	for a in ar:
		var h := (xf * (a.box as AABB).get_center()).dot(n)
		if h < lowest:
			lowest = h
			low = String(a.id)
	if control_one_area:
		low = String(ar[0].id)
	var amount := 0.35 if outcome in ["belly", "grounded"] else (lerpf(0.5, 0.9, severity) if outcome == "hard" else 1.0)
	if outcome == "grounded":
		amount = 0.0
	var dir_local: Vector3 = (xf.basis.inverse() * (-n)).normalized()
	if amount > 0.0:
		_add(c, low, amount, dir_local)
	if outcome == "fatal":
		for a in ar:
			_add(c, String(a.id), 0.6, dir_local)
	st(c).touch_area = low


static func on_destroyed(c) -> void:
	if not on():
		return
	for a in areas(c):
		_add(c, String(a.id), 0.6, Vector3.DOWN)


## An engine is shot out (engine/fan zone, or the disabled jam's side). Detach or crumple, per craft.
static func engine_out(c, side: String, game = null) -> void:
	if not on() or side == "":
		return
	var s := st(c)
	if s.engines_out.has(side):
		return
	var eng: Dictionary = (hull_row(c).get("engines", {}) as Dictionary).get(side, {})
	if eng.is_empty():
		return
	s.engines_out[side] = String(eng.get("fate", "crumple"))
	var nodes := engine_nodes(c, c.get("model"), side)
	if String(eng.get("fate", "crumple")) == "detach" and not control_no_detach and not nodes.is_empty():
		var piece := _detach(c, nodes, eng, side, game)
		if piece != null:
			s.detached.append(side)
	else:
		s.engines_out[side] = "crumple"
		for m in nodes:
			_squash(c, m, Vector3(1.0 if side == "right" else -1.0, -0.3, 0.0).normalized(), float(eng.get("crumple", 0.6)))


## The model's mesh parts of one engine: names from the row (prefixes), split by side on their centre's x when the row says side_by_x.
static func engine_nodes(c, model: Node3D, side: String) -> Array:   # cached per model and side
	if model == null:
		return []
	var s := st(c)
	var key := "%d:%s" % [model.get_instance_id(), side]
	var ec: Dictionary = s.get("eng_cache", {})
	if not ec.has(key):
		ec[key] = _engine_nodes(c, model, side)
		s.eng_cache = ec
	return ec[key]


static func _engine_nodes(c, model: Node3D, side: String) -> Array:
	var eng: Dictionary = (hull_row(c).get("engines", {}) as Dictionary).get(side, {})
	var out: Array = []
	if model == null or eng.is_empty():
		return out
	var prefixes: Array = eng.get("nodes", [])
	for e in parts(c, model):
		var m: MeshInstance3D = e.node
		var nm := String(m.name)
		var par := String(m.get_parent().name) if m.get_parent() != null else ""
		var hit := false
		for pfx in prefixes:
			if nm.begins_with(String(pfx)) or par.begins_with(String(pfx)):
				hit = true
				break
		if not hit:
			continue
		if bool(eng.get("side_by_x", false)):
			var x: float = (e.centre as Vector3).x
			if (side == "left" and x > 0.0) or (side == "right" and x < 0.0):
				continue
		out.append(m)
	return out


# ---- the look ----------------------------------------------------------------------------------------------------------------------------------------------------

static func _add(c, area: String, amount: float, dir_local: Vector3) -> void:
	var s := st(c)
	var cmax: float = float(hull_row(c).get("crush_max", 1.0))
	var before: float = float(s.crush.get(area, 0.0))
	var now := clampf(before + amount, 0.0, cmax)
	s.crush[area] = now
	if dir_local.is_finite() and dir_local.length() > 0.1:
		s.dir[area] = dir_local
	var shown: float = float((s.get("shown", {}) as Dictionary).get(area, 0.0))
	if now >= shown + 0.05 or (now >= cmax and shown < cmax):   # re-shape in visible steps only (a scrape hits every tick)
		var sh: Dictionary = s.get("shown", {})
		sh[area] = now
		s.shown = sh
		apply_area(c, c.get("model"), area)


## Squash every mesh part of `area` on `model` to the area's crush (idempotent: from the saved rest transform each time).
static var prof_us := 0   ## probe only: time spent re-shaping parts (the desert lane's frame-rate hunt)
static var prof_n := 0

static func apply_area(c, model: Node3D, area: String) -> void:
	if model == null:
		return
	var t0 := Time.get_ticks_usec()
	_apply_area(c, model, area)
	prof_us += Time.get_ticks_usec() - t0
	prof_n += 1


static func _apply_area(c, model: Node3D, area: String) -> void:
	var s := st(c)
	var crush: float = float(s.crush.get(area, 0.0))
	var dir: Vector3 = s.dir.get(area, Vector3.DOWN)
	var ps := parts(c, model)
	if ps.size() < int(hull_row(c).get("min_parts", 3)):
		return   # one-mesh model: no crumple by area (G-HULL-1)
	for e in ps:
		var m: MeshInstance3D = e.node
		if String(e.get("area", "")) != area:
			continue
		if _is_engine_out(c, m):
			continue
		_squash(c, m, dir, crush * float(hull_row(c).get("squash_x", 0.28)))


static func _is_engine_out(c, m: MeshInstance3D) -> bool:
	var s := st(c)
	for side in (s.engines_out as Dictionary).keys():
		if engine_nodes(c, c.get("model"), String(side)).has(m) and String(s.engines_out[side]) == "detach":
			return true
	return false


## Squash a part toward the blow by `k` of its size (about its own centre, pushed inward), with a small fixed skew; darkened once.
static func _squash(c, m: MeshInstance3D, dir_local: Vector3, k: float) -> void:
	var s := st(c)
	var key := str(m.get_path())
	if not s.saved.has(key):
		s.saved[key] = {"xf": m.transform, "mat": []}
		_darken(m, s.saved[key], float(hull_row(c).get("darken", 0.45)))
	var rest: Transform3D = s.saved[key].xf
	k = clampf(k, 0.0, 0.6)
	# the blow's direction in the part's parent frame (the craft frame rotated by the model's own transforms)
	var to_parent: Basis = (m.get_parent() as Node3D).global_basis.inverse() * (c as Node3D).global_basis if m.get_parent() is Node3D else Basis.IDENTITY
	var d: Vector3 = (to_parent * dir_local).normalized()
	if not d.is_finite() or d.length() < 0.5:
		d = Vector3.DOWN
	var sq := Basis(Vector3(1, 0, 0) - d * d.x * k, Vector3(0, 1, 0) - d * d.y * k, Vector3(0, 0, 1) - d * d.z * k)
	var skew := Basis(Vector3(d.z, 0.0, -d.x).normalized() if Vector2(d.x, d.z).length() > 0.1 else Vector3.RIGHT, k * 0.25 * (1.0 if (absi(hash(key)) % 2) == 0 else -1.0))
	var ab: AABB = load("res://fps/v66/ffx02/hull.gd").aabb(m)   # FFX02
	var centre: Vector3 = rest * ab.get_center()
	var b2: Basis = skew * sq * rest.basis
	var push: Vector3 = d * (ab.size.length() * 0.5 * k * 0.5)
	m.transform = Transform3D(b2, centre - b2 * ab.get_center() + push)


static func _darken(m: MeshInstance3D, saved: Dictionary, kx: float) -> void:
	if m.mesh == null:
		return
	for i in m.mesh.get_surface_count():
		var prev: Material = m.get_surface_override_material(i)
		var src: Material = prev if prev != null else m.mesh.surface_get_material(i)
		if not (src is BaseMaterial3D):
			continue
		var dup := (src as BaseMaterial3D).duplicate() as BaseMaterial3D
		dup.albedo_color = Color(dup.albedo_color.r * kx, dup.albedo_color.g * kx, dup.albedo_color.b * kx, dup.albedo_color.a)
		m.set_surface_override_material(i, dup)
		(saved.mat as Array).append([i, prev])


## The engine leaves the hull as one rigid piece (its parts copied under a RigidBody3D with a box from their bounds); the craft's own parts hide.
static func _detach(c, nodes: Array, eng: Dictionary, side: String, game) -> Node:
	var host: Node = game if game != null and is_instance_valid(game) else (c as Node).get_parent()
	if host == null:
		return null
	var body := StaticBody3D.new()   # no physics body (standing rule until 200 NPCs run cleanly): the manager moves it by script, a collider once it lands
	body.name = "EnginePieceV66_%s_%s" % [String(c.name), side]
	body.collision_layer = 0
	body.collision_mask = 0
	host.add_child(body)
	var box := AABB()
	var first := true
	var gxf: Transform3D = (nodes[0] as Node3D).global_transform
	body.global_transform = Transform3D(Basis.IDENTITY, gxf.origin)
	for m in nodes:
		var mm := m as MeshInstance3D
		var copy: MeshInstance3D = load("res://fps/v66/ffx02/hull.gd").copy(mm)   # FFX02 (ffx02_hullparts_v66): a merged part's piece is rebuilt from the skinned mesh
		body.add_child(copy)
		copy.global_transform = mm.global_transform
		var ab: AABB = load("res://fps/v66/ffx02/hull.gd").aabb(mm)   # FFX02
		for corner in 8:
			var p: Vector3 = body.global_transform.affine_inverse() * (mm.global_transform * ab.get_endpoint(corner))
			if first:
				box = AABB(p, Vector3.ZERO)
				first = false
			else:
				box = box.expand(p)
		mm.visible = false
		(st(c).hidden as Array).append(str(mm.get_path()))
	var cs := CollisionShape3D.new()
	var bs := BoxShape3D.new()
	bs.size = box.size.max(Vector3(0.3, 0.3, 0.3))
	cs.shape = bs
	cs.position = box.get_center()
	body.add_child(cs)
	var out_dir := (c as Node3D).global_basis.x * (1.0 if side == "right" else -1.0)
	var vel: Vector3 = (c.velocity as Vector3) + out_dir * float(eng.get("kick_mps", 4.0)) + Vector3.UP * 1.5
	var spin: Vector3 = (c as Node3D).global_basis.z * (2.0 if side == "right" else -2.0) + Vector3.UP * 0.7
	var M = load("res://fps/v66/crash/mgr.gd")
	var mg = M.get_for(host, c)
	if mg != null:
		mg.add_piece(body, c, vel, spin)
		if not mg.pieces.is_empty():
			mg.pieces.back().rest_h = maxf(0.3, box.size.y * 0.5)
	return body


## The wreck's fresh model gets the craft's damage (same part names): crumpled areas, crumpled engines, detached engines hidden.
static func apply_to_model(c, model: Node3D) -> void:
	if not on() or not c.has_meta("hull66") or model == null:
		return
	var s := st(c)
	var src_model: Node3D = c.get("model")
	if src_model == null:
		return
	var by_rel := {}
	for e in parts(c, model):
		by_rel[str(model.get_path_to(e.node))] = e.node
	for e in parts(c, src_model):
		var src: MeshInstance3D = e.node
		var rel := str(src_model.get_path_to(src))
		if not by_rel.has(rel):
			continue
		var dst: MeshInstance3D = by_rel[rel]
		dst.transform = src.transform
		dst.visible = src.visible
		for i in src.mesh.get_surface_count() if src.mesh != null else 0:
			var om := src.get_surface_override_material(i)
			if om != null:
				dst.set_surface_override_material(i, om)


## The craft comes back whole (pad replacement, recovery): parts back to rest, materials back, engines back.
static func reset(c) -> void:
	if c == null or not is_instance_valid(c) or not c.has_meta("hull66"):
		return
	var s := st(c)
	var model: Node3D = c.get("model")
	if model != null:
		for e in parts(c, model):
			var m: MeshInstance3D = e.node
			var key := str(m.get_path())
			if s.saved.has(key):
				m.transform = s.saved[key].xf
				for pr in s.saved[key].mat:
					m.set_surface_override_material(int(pr[0]), pr[1])
			if (s.hidden as Array).has(key):
				m.visible = true
	c.remove_meta("hull66")
