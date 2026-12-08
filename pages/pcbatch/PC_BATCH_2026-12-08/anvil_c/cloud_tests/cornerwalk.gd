extends SceneTree
## EDGECAPS_V68 ANVIL_c: can the player walk from a firing step's deck (0.38 m) up onto the walkway it meets at a ring corner (deck 0.76 m),
## along that walkway, and back down? The Anvil's collision as the game builds it (anvil_world.gd + the real edgecaps.gd); the player's own tick
## (ptick.gd = controller.gd: no step-up, snap 0.5, 45 deg), standing 1.9 m 4.5 m/s and crouched 1.15 m 2.4 m/s. Fiction (a video game).
## For each firing-step end that has a corner walk-up in the list file (its "only" places; all=1: every end of every firing step):
##   LANDING  a ray down (mask 1, the art only) at (+-8.75, 1.6, -0.9) of the firing step's frame must hit the walkway landing at 0.76 m
##   UP    start on the deck at (+-6.6, 0.38, -0.75), walk to the corner (+-8.75, 0.76, -1.05), then 4.25 m along the walkway it meets to its deck
##         centre line; ok = feet within 0.08 m of the walkway deck top and within 0.5 m of that point
##         (route: deck -> corner -> walkway centre line at x +-6.4, past the outer rail end at 5.62 -> x +-4.5)
##   DOWN  back the same way; ok = feet within 0.08 m of the firing-step deck top and within 0.5 m of the start
##   GRAZE the straight line from x +-4.5 to the corner, which cuts past the outer rail end; a stop there is steering, a LOCK is a bug
##   a body that stops short is probed in 8 directions for 0.5 s each (LOCKED = 6+ moved under 5 cm)
##   godot --headless --fixed-fps 60 --path . --script res://tests/v68/edgecaps/cornerwalk.gd -- list=<caps json> [caps=<key>, with REACH_EDGECAPS_V68=on] [merged=1] [all=1]
const AW = preload("res://tests/v68/edgecaps/anvil_world.gd")
const PT = preload("res://tests/v68/edgecaps/ptick.gd")
const FS := "unsc_firing_step_R4.glb"
const WW := "unsc_walkway_R4.glb"

func _initialize() -> void:
	_run.call_deferred()

## From a stop position, 8 fresh bodies walk 0.5 s each along the 8 compass directions; dead = moved under 5 cm (whyblock's LOCK = 6+ dead).
func _dead8(at: Vector3, h: float, spd: float) -> int:
	var dead := 0
	for k8 in 8:
		var an := deg_to_rad(k8 * 45.0)
		var b := PT.new_body()
		b.collision_layer = 2
		b.collision_mask = 1 | 4 | 512
		b.floor_snap_length = 0.5
		b.floor_constant_speed = true
		b.platform_on_leave = CharacterBody3D.PLATFORM_ON_LEAVE_DO_NOTHING
		var cs := CollisionShape3D.new()
		var cap := CapsuleShape3D.new()
		cap.radius = 0.35
		cap.height = h
		cs.shape = cap
		cs.position.y = h / 2.0
		b.add_child(cs)
		root.add_child(b)
		b.global_position = at
		for k in 30:
			PT.tick(b, Vector3(cos(an), 0, sin(an)) * spd, cs)
			await physics_frame
		if b.global_position.distance_to(at) < 0.05: dead += 1
		b.queue_free()
		await physics_frame
	return dead

func _ray_y(at: Vector3) -> float:
	var q := PhysicsRayQueryParameters3D.create(at, at + Vector3(0, -3.0, 0), 1)
	var r := root.get_world_3d().direct_space_state.intersect_ray(q)
	return -99.0 if r.is_empty() else float((r.position as Vector3).y)

func _run() -> void:
	var a := {}
	for s in OS.get_cmdline_user_args():
		var kv := String(s).split("=", true, 1)
		a[kv[0]] = kv[1] if kv.size() > 1 else "1"
	var L = JSON.parse_string(FileAccess.get_file_as_string("res://data/v66/desert/anvil_layout.json"))
	var C = JSON.parse_string(FileAccess.get_file_as_string("res://data/v66/desert/anvil_collision_art.json"))
	var w = AW.new()
	var st: Dictionary = w.build(root, L, C, a.get("merged", "0") == "1", String(a.get("caps", "")))
	for i in 3: await physics_frame
	var F: Array = w.places.get(FS, [])
	var Wp: Array = w.places.get(WW, [])
	var ends := []   # [place index, sx]
	for c in JSON.parse_string(FileAccess.get_file_as_string(String(a.list))).caps:
		if not c.has("corner"): continue
		var sx := int(c.corner.end)
		var idx: Array = range(F.size()) if a.has("all") else c.only
		for i in idx:
			if a.has("place") and int(a.place) != int(i): continue
			ends.append([int(i), sx])
	var n := 0
	var land_ok := 0
	var up_ok := 0
	var dn_ok := 0
	var bad := []
	var locked := 0
	var graze_ok := 0
	var graze_locked := 0
	for e in ends:
		var P: Transform3D = F[e[0]]
		var sx: float = float(e[1])
		var ly := _ray_y(P * Vector3(sx * 8.75, 1.6, -0.9))
		var land := absf((P.affine_inverse() * Vector3(0, ly, 0)).y - 0.0) >= 0.0 and absf(ly - (P * Vector3(0, 0.76, 0)).y) < 0.03
		if land: land_ok += 1
		# the walkway this corner meets: the walkway end (+-8.75, -0.9) nearest the corner point
		var cp: Vector3 = P * Vector3(sx * 8.75, 0.72, -0.9)
		var best := 1e9
		var Q := Transform3D.IDENTITY
		var qs := 1.0
		for q in Wp:
			for t in [1.0, -1.0]:
				var d := ((q as Transform3D) * Vector3(t * 8.75, 0.72, -0.9)).distance_to(cp)
				if d < best:
					best = d
					Q = q
					qs = t
		var f0: Vector3 = P * Vector3(sx * 6.6, 0.38, -0.75)
		var c1: Vector3 = P * Vector3(sx * 8.75, 0.76, -1.05)
		var w1: Vector3 = Q * Vector3(qs * 4.5, 0.76, -0.69)
		var w2: Vector3 = Q * Vector3(qs * 6.4, 0.76, -0.69)   # on the walkway centre line past the outer rail end (x 5.62): a player walks the walkway, then turns
		for hs in [[1.9, 4.5], [1.15, 2.4]]:
			n += 1
			var e1: Vector3 = await _walk2(f0, [c1, w2, w1], hs[0], hs[1])
			var lw := Q.affine_inverse() * e1
			var up := absf(lw.y - 0.76) < 0.08 and Vector2(e1.x - w1.x, e1.z - w1.z).length() < 0.5
			var e2: Vector3 = await _walk2(w1, [w2, c1, f0], hs[0], hs[1])
			var lf := P.affine_inverse() * e2
			var dn := absf(lf.y - 0.38) < 0.08 and Vector2(e2.x - f0.x, e2.z - f0.z).length() < 0.5
			# GRAZE: the straight line w1 -> c1 cuts past the outer rail end; a stop there is steering, a LOCK is a bug
			var e3: Vector3 = await _walk2(w1, [c1, f0], hs[0], hs[1])
			var lg := P.affine_inverse() * e3
			var gz := absf(lg.y - 0.38) < 0.08 and Vector2(e3.x - f0.x, e3.z - f0.z).length() < 0.5
			if gz: graze_ok += 1
			else:
				var dg: int = await _dead8(e3, hs[0], hs[1])
				if dg >= 6: graze_locked += 1
				bad.append("GRAZE stop F%d %+d h%.2f dead dirs %d (F local %.2f %.2f %.2f)" % [e[0], int(sx), hs[0], dg, lg.x, lg.y, lg.z])
			if a.has("dbg"): print("CWDBG F%d %+d h%.2f f0 %s c1 %s w2 %s w1 %s up_end %s down_end %s" % [e[0], int(sx), hs[0], f0, c1, w2, w1, e1, e2])
			if up: up_ok += 1
			if dn: dn_ok += 1
			if not (up and dn) or not land:
				var dd1: int = -1 if up else await _dead8(e1, hs[0], hs[1])
				var dd2: int = -1 if dn else await _dead8(e2, hs[0], hs[1])
				if dd1 >= 6 or dd2 >= 6: locked += 1
				bad.append("dead dirs at the stop: up %d, down %d; " % [dd1, dd2] + "F%d %+d h%.2f land %s (%.2f) up %s (W local %.2f %.2f %.2f) down %s (F local %.2f %.2f %.2f)" % [e[0], int(sx), hs[0], str(land), ly - P.origin.y, str(up), lw.x, lw.y, lw.z, str(dn), lf.x, lf.y, lf.z])
	for b in bad: print("CORNERMISS ", b)
	for l in PT.report("cornerwalk").split("\n").slice(1): print("PINCHAT", l)
	print("CORNERWALK %s caps %d: %d corner ends x 2 heights = %d; walkway landing past the corner %d of %d; UP onto the walkway %d of %d, DOWN to the firing step %d of %d; stopped bodies LOCKED %d; GRAZE (straight line past the outer rail end) %d of %d, LOCKED %d; %s" % ["merged" if st.merged else "boxes", st.caps, ends.size(), n, land_ok, ends.size(), up_ok, n, dn_ok, n, locked, graze_ok, n, graze_locked, PT.report("cornerwalk").split("\n")[0]])
	quit(0)

## walk through the waypoints in turn (each leg: hold W toward it until within 0.2 m or 4 s)
func _walk2(from: Vector3, wps: Array, h: float, spd: float) -> Vector3:
	var p := from
	var b := PT.new_body()
	b.collision_layer = 2
	b.collision_mask = 1 | 4 | 512
	b.floor_snap_length = 0.5
	b.floor_constant_speed = true
	b.platform_on_leave = CharacterBody3D.PLATFORM_ON_LEAVE_DO_NOTHING
	var cs := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.35
	cap.height = h
	cs.shape = cap
	cs.position.y = h / 2.0
	b.add_child(cs)
	root.add_child(b)
	b.global_position = from + Vector3(0, 0.02, 0)
	for k in 6:
		PT.tick(b, Vector3.ZERO, cs)
		await physics_frame
	for to in wps:
		for k in 240:
			var d := Vector3(to.x - b.global_position.x, 0, to.z - b.global_position.z)
			if d.length() < 0.2: break
			PT.tick(b, d.normalized() * spd, cs)
			await physics_frame
	var end := b.global_position
	b.queue_free()
	await physics_frame
	return end
