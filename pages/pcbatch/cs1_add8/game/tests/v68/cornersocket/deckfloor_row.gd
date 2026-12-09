extends RefCounted
## CS-DECKFLOOR row for probe_cs.gd (CS1 ADD8, Costa 01:39Z 9 Dec: squads onto the CS-1 collar decks, Mammoth floor-bake approach).
## Loaded by probe_cs.gd only when fps/v68/mammoth/mammoth_floor.gd is in the tree (GB3b/GB3c folded); same legs as the cloud stand-in.
## Per fortress corner (firebase_command v0, v16): the deck sheet exists (floors, step links, bake time), then 4 map soldiers walk
##   ground (10 m inside the corner) -> deck A (firing step) -> deck B (walkway) -> ground.
## A leg passes: 4/4 arrive (0.4 m in plan, 0.15 m in height), feet never more than 0.15 m off the surface under them, never more than 5 cm into the
## kit or collar collision (capsule r 0.24 = body 0.30 - the sheet's 0.05 brush allowance - 1 cm), and the way down takes the step link (jumps >= 1).
## The walker step is deswalk.gd's with its MAMMOTH FLOOR hook line (the real walker for map soldiers); bodies are bare CharacterBody3D (no physics move).
## Reds: REACH_CORNERSOCKET_CONTROL=nodeckfloor (no sheet), =nodecklink (no step link: the way down walks the walk-ups, jumps 0),
##   =nodeckslack (no 5 cm brush allowance: the deck mouths refuse a 0.30 m body) must each FAIL.

const MF_PATH := "res://fps/v68/mammoth/mammoth_floor.gd"
var MF = null
var tree: SceneTree
var host: Node


class WalkSt extends RefCounted:
	var settle := 0
	var lost := 0
	var mode := 0
	var p := Vector3.ZERO
	var last_world := Vector3.INF
	var blocked_by := ""
	var blocked_n := 0


## deswalk.gd's map-soldier step (no physics: 0.4 m sub-steps on the desert grid), with the GB3b hook line first
func _desstep(s, st: WalkSt, nv, dt: float) -> void:
	if MF.walk(s, st, nv, dt, 1.0): return   # MAMMOTH FLOOR (mammoth_greybox_v68): on a floor map its walker moves him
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


func _leg(nav, starts: Array, goals: Array, t_max: float) -> Array:
	var sp := tree.root.get_world_3d().direct_space_state
	var capq := PhysicsShapeQueryParameters3D.new()
	var cap := CapsuleShape3D.new()
	cap.height = 1.55
	capq.shape = cap
	capq.collision_mask = 1 | 4 | 512
	var rq := PhysicsRayQueryParameters3D.new()
	var bodies := []
	for i in starts.size():
		var b := CharacterBody3D.new()
		host.add_child(b)
		b.global_position = starts[i]
		var st := WalkSt.new()
		st.p = starts[i]
		st.last_world = starts[i]
		var path: PackedVector3Array = nav.find_path_cls(starts[i], goals[i], "soldier")
		bodies.append({"b": b, "st": st, "path": path, "pi": 0, "done": path.is_empty(), "refused": path.is_empty(), "t": 0.0, "fe": 0.0, "ov": 0, "ovd": 0, "ovd_at": "", "jumps": 0})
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
			_desstep(b, e.st, nav, 1.0 / 60.0)
			var ms = b.get_meta("mm_floor_v68") if b.has_meta("mm_floor_v68") else null
			if ms != null: e.jumps = int(ms.jumps)
			if ms != null and int(ms.mode) == 2: continue
			var gp: Vector3 = b.global_position
			rq.from = gp + Vector3(0, 0.6, 0)
			rq.to = gp - Vector3(0, 0.6, 0)
			var h := sp.intersect_ray(rq)
			e.fe = maxf(e.fe, absf(float(h.position.y) - gp.y) if not h.is_empty() else 9.0)
			capq.transform = Transform3D(Basis.IDENTITY, gp + Vector3(0, 1.075, 0))
			cap.radius = 0.24
			if not sp.intersect_shape(capq, 1).is_empty():
				e.ovd += 1
				if e.ovd_at == "": e.ovd_at = str(gp.snapped(Vector3(0.01, 0.01, 0.01)))
			cap.radius = 0.29
			if not sp.intersect_shape(capq, 1).is_empty(): e.ov += 1
		if not alive: break
		await tree.physics_frame
		t += 1.0 / 60.0
	var out := []
	for i in bodies.size():
		var e: Dictionary = bodies[i]
		var gp: Vector3 = (e.b as Node3D).global_position
		var g: Vector3 = goals[i]
		out.append({"ok": e.done and not e.refused and Vector2(gp.x - g.x, gp.z - g.z).length() <= 0.4 and absf(gp.y - g.y) <= 0.15, "refused": e.refused,
			"t": snappedf(e.t if e.done else t, 0.01), "plan": snappedf(Vector2(gp.x - g.x, gp.z - g.z).length(), 0.01), "dy": snappedf(gp.y - g.y, 0.001),
			"fe": snappedf(e.fe, 0.001), "ov": e.ov, "ovd": e.ovd, "ovd_at": e.ovd_at, "jumps": e.jumps, "end": gp.snapped(Vector3(0.01, 0.01, 0.01))})
		(e.b as Node).queue_free()
	await tree.physics_frame
	return out


## the nearest sheet floor to p with room for a 0.35 m body, within 0.2 m of p's height (a spot over the parapet or the gap is no goal)
func _snap_goal(sk: Dictionary, p: Vector3) -> Vector3:
	for f in MF.live:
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


## [ok, body] for probe_cs.gd's _line("CS-DECKFLOOR", ...)
func run(t: SceneTree, game: Node, cs, CSL, nav_in = null) -> Array:
	tree = t
	host = game
	if not ResourceLoader.exists(MF_PATH):
		return [false, "no %s: MAMMOTH GB3b/GB3c not folded (the sheet rides on MammothFloor); control '%s'" % [MF_PATH, CSL.control()]]
	MF = load(MF_PATH)
	var d = game.get("soldiers")
	var nav = nav_in if nav_in != null else (d.get("nav") if d != null else null)
	if nav == null or not (nav as Object).has_method("find_path_cls"):
		return [false, "no desert nav on game.soldiers"]
	for i in 4:
		await tree.physics_frame
	var tops: Dictionary = CSL.val("deck_top_m", {})
	var rows: Array = []
	var ok := true
	var org: Vector3 = cs.layout.position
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
		g0.y = nav.floor_at(g0)
		var side := inw.cross(Vector3.UP)
		var info: Dictionary = sk.deckfloor_info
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
			legs[0][2].append(_snap_goal(sk, A + dA * (o * 0.6)))
			legs[1][2].append(_snap_goal(sk, B + dB * (o * 0.6)))
			legs[2][2].append(g0 + side * o)
		var ends: Array = []
		for L in 3:
			var starts: Array = legs[L][1] if L == 0 else ends
			var res: Array = await _leg(nav, starts, legs[L][2], 40.0)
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
	return [ok, "%s; control '%s'; floor stats %s" % ["; ".join(rows), CSL.control(), JSON.stringify(MF.stats)]]
