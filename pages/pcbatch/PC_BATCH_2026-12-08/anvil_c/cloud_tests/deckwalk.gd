extends SceneTree
## EDGECAPS_V68 ANVIL_b: can the player step onto every firing step (deck top 0.38 m) from the ground without jumping, through each rail gap and
## at each railless end, and step back down? The Anvil's collision as the game builds it (anvil_world.gd + the real edgecaps.gd); the player's own
## tick (ptick.gd = controller.gd: no step-up, snap 0.5, 45 deg), standing 1.9 m 4.5 m/s and crouched 1.15 m 2.4 m/s. Fiction (a video game).
## For each firing step place and each walk-up in the list file (walkup.x, the piece frame):
##   UP   start on the ground at (x, 0, -2.5), hold W toward (x, 0.38, -0.60) for 3 s; ok = feet within 0.08 m of the deck top and over the deck
##   DOWN start on the deck at (x, 0.38, -0.60), hold W toward (x, 0, -2.5); ok = feet within 0.08 m of the ground at the start
##   ALONG on the ground at z -1.55 from x0-1.2 to x1+1.2 and back (along=0 skips); ok = got past the far end along the line (a box-sided ramp is a face there);
##   a stopped body is probed in 8 directions for 0.5 s each: LOCKED = 6+ of 8 moved under 5 cm
##   godot --headless --fixed-fps 60 --path . --script res://tests/v68/edgecaps/deckwalk.gd -- list=<caps json with the walk-ups> [caps=<key>, with REACH_EDGECAPS_V68=on] [merged=1]
const AW = preload("res://tests/v68/edgecaps/anvil_world.gd")
const PT = preload("res://tests/v68/edgecaps/ptick.gd")
const FS := "unsc_firing_step_R4.glb"

func _initialize() -> void:
	_run.call_deferred()

func _walk(from: Vector3, to: Vector3, h: float, spd: float, proj := false) -> Vector3:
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
	var d := Vector3(to.x - from.x, 0, to.z - from.z).normalized()
	for k in 180:
		PT.tick(b, d * spd, cs)
		await physics_frame
		if proj:   # ALONG: stop once past the target along the walk line (a sideways drift does not keep it walking)
			if Vector2(b.global_position.x - from.x, b.global_position.z - from.z).dot(Vector2(d.x, d.z)) >= Vector2(to.x - from.x, to.z - from.z).length(): break
		elif Vector2(b.global_position.x - to.x, b.global_position.z - to.z).length() < 0.2: break
	var end := b.global_position
	b.queue_free()
	await physics_frame
	return end

## A start is fair only when the whole capsule is clear there (whyblock's _clear): at a ring corner the outer ALONG start can sit under the
## next walkway's deck (0.65 m), and a body started inside a solid is not a walk.
func _clear(p: Vector3, h: float) -> bool:
	var q := PhysicsShapeQueryParameters3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.35
	cap.height = h
	q.shape = cap
	q.collision_mask = 1 | 4 | 512
	q.margin = 0.0
	q.transform = Transform3D(Basis.IDENTITY, p + Vector3(0, h / 2.0 + 0.02, 0))
	return root.get_world_3d().direct_space_state.intersect_shape(q, 1).is_empty()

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
	var W := []
	for c in JSON.parse_string(FileAccess.get_file_as_string(String(a.list))).caps:
		if c.has("walkup"): W.append(c)
	var places: Array = w.places.get(FS, [])
	var n := 0
	var up_ok := 0
	var dn_ok := 0
	var bad := {}
	for pi in places.size():
		var p: Transform3D = places[pi]
		for c in W:
			var x := float(c.walkup.x)
			var g0: Vector3 = p * Vector3(x, 0, -2.5)
			var dk: Vector3 = p * Vector3(x, 0.38, -0.60)
			for hs in [[1.9, 4.5], [1.15, 2.4]]:
				n += 1
				var e1: Vector3 = await _walk(g0, dk, hs[0], hs[1])
				var loc1: Vector3 = p.affine_inverse() * e1
				var up := absf(loc1.y - 0.38) < 0.08 and loc1.z > -1.10
				var e2: Vector3 = await _walk(dk, g0, hs[0], hs[1])
				var loc2: Vector3 = p.affine_inverse() * e2
				var dn := absf(loc2.y) < 0.08 and loc2.z < -1.6
				if up: up_ok += 1
				if dn: dn_ok += 1
				if not (up and dn):
					var k := "%s h%.2f" % [String(c.name), hs[0]]
					bad[k] = int(bad.get(k, 0)) + 1
	# ALONG: walk on the ground past each walk-up, parallel to the deck face (feet 0.075 m off it), both ways, standing and crouched.
	# A walk-up with upright sides is a 0.1-0.38 m face across this path (no step-up); hipped sides must let the body ride over.
	var na := 0
	var al_ok := 0
	var abad := {}
	var along_locked := 0
	var along_unclear := 0
	if a.get("along", "1") == "1":
		for pi in places.size():
			var p: Transform3D = places[pi]
			for c in W:
				var x0 := float(c.walkup.x) - float(c.walkup.w) / 2.0 - 1.2
				var x1 := float(c.walkup.x) + float(c.walkup.w) / 2.0 + 1.2
				for hs in [[1.9, 4.5], [1.15, 2.4]]:
					for dirn in [[x0, x1], [x1, x0]]:
						if not _clear(p * Vector3(dirn[0], 0, -1.55), hs[0]):
							along_unclear += 1
							continue
						na += 1
						var e: Vector3 = await _walk(p * Vector3(dirn[0], 0, -1.55), p * Vector3(dirn[1], 0, -1.55), hs[0], hs[1], true)
						var le: Vector3 = p.affine_inverse() * e
						var ok: bool = (le.x - float(dirn[1])) * signf(float(dirn[1]) - float(dirn[0])) > -0.2 and absf(le.y) < 0.6
						var dd := -1
						if not ok:
							dd = await _dead8(e, hs[0], hs[1])
							if dd >= 6: along_locked += 1
						if a.has("alongdbg"): print("ALONGRUN %d|%s|%.2f|%.1f|%d|%.2f %.2f %.2f|%d" % [pi, String(c.name), hs[0], dirn[1], int(ok), le.x, le.y, le.z, dd])
						if ok: al_ok += 1
						else:
							var k := "%s h%.2f" % [String(c.name), hs[0]]
							abad[k] = int(abad.get(k, 0)) + 1
		print("DECKALONG %s caps %d: %d runs past the walk-ups on the ground (feet 0.075 m off the deck face), reached %d of %d; misses %s; stopped bodies LOCKED (6+ of 8 directions dead) %d; starts skipped (capsule not clear there) %d" % ["merged" if st.merged else "boxes", st.caps, na, al_ok, na, JSON.stringify(abad), along_locked, along_unclear])
	print("DECKWALK %s caps %d: %d firing steps x %d walk-ups x 2 heights = %d; UP %d of %d, DOWN %d of %d; misses by walk-up %s; %s" % ["merged" if st.merged else "boxes", st.caps, places.size(), W.size(), n, up_ok, n, dn_ok, n, JSON.stringify(bad), PT.report("deckwalk").split("\n")[0]])
	quit(0)
