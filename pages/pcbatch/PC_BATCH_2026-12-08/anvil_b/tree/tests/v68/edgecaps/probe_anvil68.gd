extends SceneTree
## EDGECAPS_V68 Anvil probe, ANVIL_b (Claude2, 8 Dec 2026). Fiction: a video game. Test code only. WINDOWED desert row with the Firebase Anvil.
## The Anvil's art collision (anvilcoll_v66) builds each stair as one box per tread (Command 0.20 m risers, the reactor 0.14) and the player has
## no step-up (it climbs 0.10 m at most), so no flight can be walked up, nor the 0.38 m firing-step decks; and upright edges of the buildings and
## the gate guides stop a body dead (cloud sweep + walk-in). edgecaps_v68 adds data/v68/edgecaps/anvil_v68.json (37 caps, 287 shapes):
## 7 walk-only stair ramps and 5 walk-only walk-ups on every firing step (layer 512, shots pass), 21 rounded box corners (3 cm upright cylinders)
## and 4 gate-guide end posts (r = t/2*sqrt2 + 1 mm), on every copy. ANVIL_b REPLACES the ANVIL file: ANVIL's 32 walkway/firing-step rail end
## posts closed every 0.76 m rail gap to 0.645 m (under the 0.70 m body) and are gone.
## Checks, with the REAL player (Infantry controller via game.test_command; its own capsule, snap, unstick):
##   CAPS   the loader added every cap at every place (count of EdgeCapV68_* shapes under AnvilLayoutV66 = caps x places), none refused
##   STAIRS each ramp's flight at its first place: walk UP from 0.8 m before the foot to the top (standing, then crouched), then DOWN again;
##          up = feet within 0.2 m of the top tread
##   DECK   each firing-step walk-up at the first firing step: UP from the ground 2.5 m out to the deck (0.38 m), standing then crouched, and
##          DOWN again; ok = feet within 0.08 m of the deck top on the deck / of the ground. ALONG: on the ground past each rail-gap walk-up
##          (feet 0.075 m off the deck face) both ways, standing; ok = got past (a walk-up must not be a face across that path)
##   LOCKS  each cap that came from a cloud lock, at its piece's first place: the body starts 0.15 m out from the pose where the cloud walk found it
##          locked (feet in the piece's frame) and walks into the edge for 0.5 s; from the pose it reached, it walks 0.5 s in each of 8 directions;
##          dead = moved under 5 cm; LOCKED = 6 or more dead. RAILEND: the same walk into the 8 walkway rail-end poses whose posts ANVIL_b dropped
##          (no cap there now; the cloud walk-in found no lock there, caps on or off)
##   UNSTICK fps/v61/veh/unstick.gd set-downs during all of it (the 95d gauge): must be 0
## PASS (row ON, REACH_EDGECAPS_V68=on): CAPS all, STAIRS all up and down, DECK all up, down and along, LOCKS 0 (RAILEND included), set-downs 0.
## RED (row OFF, REACH_EDGECAPS_V68=off): CAPS 0 -> FAIL, STAIRS up 0 (measured in the cloud: 0 of 14), DECK up 0 (cloud: 0 of 250),
## LOCKS > 0 expected (guessed: the cloud walk-in found 8 on the box collision, 7 merged; contact order in the game may differ).
##   godot --path <tree> --script res://tests/v68/edgecaps/probe_anvil68.gd   (windowed 1280x720; the .bat sets the Anvil env)
## Lines: ANVIL68 CAPS ..., ANVIL68 STAIR ..., ANVIL68 DECK ..., ANVIL68 ALONG ..., ANVIL68 LOCK ..., ANVIL68: <verdict>
const U := preload("res://fps/v61/veh/unstick.gd")
const EC := preload("res://fps/v68/edgecaps/edgecaps.gd")
const CAPS := "res://data/v68/edgecaps/anvil_v68.json"
var game


func _initialize() -> void:
	var menu = JSON.parse_string(FileAccess.get_file_as_string("res://data/ui/tests_menu_v59.json"))
	var env := _row_env(menu, "v66_desert_play_medium")
	for k in env:
		if OS.get_environment(k) == "":
			OS.set_environment(k, str(env[k]))
	root.size = Vector2i(1280, 720)
	game = (load("res://fps/scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(game)
	create_timer(900.0).timeout.connect(func(): print("ANVIL68: FAIL watchdog"); quit(3))
	_run.call_deferred()


func _row_env(o, id: String) -> Dictionary:
	if o is Dictionary:
		if String(o.get("id", "")) == id:
			return o.get("env", {})
		for x in o.values():
			var r := _row_env(x, id)
			if not r.is_empty():
				return r
	elif o is Array:
		for x in o:
			var r := _row_env(x, id)
			if not r.is_empty():
				return r
	return {}


func _f(n: int) -> void:
	for i in n:
		await physics_frame


func _pts(a: Array) -> PackedVector3Array:
	var o := PackedVector3Array()
	for i in range(0, a.size(), 3):
		o.append(Vector3(float(a[i]), float(a[i + 1]), float(a[i + 2])))
	return o


## the transform of a place: a B_ node (building) or a kit piece's transform, in the world
func _place_xf(anvil: Node3D, p) -> Transform3D:
	if p is Node3D:
		return (p as Node3D).global_transform
	return anvil.global_transform * (p as Transform3D)


func _floor_y(at: Vector3) -> float:
	var q := PhysicsRayQueryParameters3D.create(at + Vector3(0, 1.0, 0), at + Vector3(0, -3.0, 0), 1 | 512)
	var r := root.get_world_3d().direct_space_state.intersect_ray(q)
	return at.y if r.is_empty() else float((r.position as Vector3).y)


func _put(pl, at: Vector3, crouch: bool) -> void:
	game.test_command = {"lower": crouch}
	pl.global_position = Vector3(at.x, _floor_y(at) + 0.03, at.z)
	pl.velocity = Vector3.ZERO
	await _f(12)


## hold W toward `to` for up to t s; returns the end position
func _walk(pl, to: Vector3, t: float, crouch: bool) -> Vector3:
	var n := int(t * Engine.physics_ticks_per_second)
	for k in n:
		var d: Vector3 = to - pl.global_position
		d.y = 0.0
		if d.length() < 0.25:
			break
		pl.rotation.y = atan2(-d.x, -d.z)
		game.test_command = {"move": Vector2(0, -1), "lower": crouch}
		await physics_frame
	game.test_command = {"lower": crouch}
	await _f(6)
	return pl.global_position


func _run() -> void:
	var LS = load("res://client/v60/loadscreen/loadscreen.gd") if ResourceLoader.exists("res://client/v60/loadscreen/loadscreen.gd") else null
	await process_frame
	var wt := 0.0
	while LS != null and LS.active() and wt < 180.0:
		await create_timer(0.5, true, false, true).timeout
		wt += 0.5
	load("res://tests/v66common/unpause_v66.gd").unpause(game)
	await _f(120)
	var anvil := root.find_child("AnvilLayoutV66", true, false) as Node3D
	if anvil == null:
		print("ANVIL68: VOID no Firebase Anvil in this run (check REACH_ANVIL_SURVONLY=off, REACH_ANVIL_LAYOUT_V66=on, REACH_ANVILCOLL_V66=on)")
		quit(1)
		return
	var D = JSON.parse_string(FileAccess.get_file_as_string(CAPS))
	var places: Dictionary = anvil.get("_ec68_places") if anvil.get("_ec68_places") is Dictionary else {}
	if places.is_empty():
		print("ANVIL68: FAIL setup: anvil_layout.gd has no _ec68_places (patch_anvil_edgecaps68.py --apply not run)")
		quit(2)
		return
	var on := EC.on()
	# CAPS
	var want := 0
	for c in D.caps:
		want += (places.get(String(c.piece), []) as Array).size()
	var have := 0
	for cs in anvil.find_children("EdgeCapV68_*", "CollisionShape3D", true, false):
		have += 1
	var caps_ok := have == want and EC.refused.is_empty()
	print("ANVIL68 CAPS: %d of %d cap shapes (%d caps in the file), refused %s, edgecaps_v68 %s, anvilcollmerge_v67 %s -> %s" % [have, want, D.caps.size(), str(EC.refused), "on" if on else "off",
		str(load("res://fps/v66/desert/anvil_layout.gd").merge_on()), "PASS" if caps_ok else "FAIL"])
	var pl = game.player
	game.qa_mode = true
	var n0: int = U.nudges
	# STAIRS
	var up_n := 0
	var up_ok := 0
	var dn_n := 0
	var dn_ok := 0
	for c in D.caps:
		if String(c.kind) != "convex" or not String(c.get("name", "")).begins_with("ramp "):
			continue
		var at: Array = places.get(String(c.piece), [])
		if at.is_empty():
			continue
		var X := _place_xf(anvil, at[0])
		var P := _pts(c.points)
		var lo := P[0]
		var hi := P[0]
		for v in P:
			if v.y < lo.y: lo = v
			if v.y > hi.y: hi = v
		# the ramp's foot and head lines: mid of the lowest / highest top points across the width
		var foot := Vector3.ZERO
		var head := Vector3.ZERO
		var nf := 0
		var nh := 0
		for i in range(0, P.size(), 2):   # points come in (top, bottom) pairs: foot-left, foot-right, head-left, head-right
			if i < 4: foot += P[i]; nf += 1
			else: head += P[i]; nh += 1
		foot /= nf
		head /= nh
		var dir := Vector3(head.x - foot.x, 0, head.z - foot.z).normalized()
		var a := X * (foot - dir * 0.8)
		var b := X * (head + dir * 0.3)
		var top_y := (X * head).y
		var L := Vector2(b.x - a.x, b.z - a.z).length()
		for crouch in [false, true]:
			await _put(pl, a, crouch)
			var y0: float = pl.global_position.y
			var e: Vector3 = await _walk(pl, b, L / 1.8 + 4.0, crouch)
			var up := absf(e.y - top_y) < 0.2
			up_n += 1
			if up: up_ok += 1
			var e2: Vector3 = await _walk(pl, a, L / 1.8 + 4.0, crouch) if up else e
			var dn := up and absf(e2.y - y0) < 0.2
			dn_n += 1
			if dn: dn_ok += 1
			print("ANVIL68 STAIR %s %s %s: UP %s (feet %.2f, top %.2f, start %.2f) DOWN %s (feet %.2f)" % [String(c.piece).get_basename(), String(c.name).trim_prefix("ramp "), "crouched" if crouch else "standing",
				"ok" if up else "STOP", e.y, top_y, y0, "ok" if dn else ("not tried" if not up else "STOP"), e2.y])
	# DECK: the firing-step walk-ups (piece frame: deck along x, open edge z -1.125, top 0.38)
	var dk_n := 0
	var dk_ok := 0
	var al_n := 0
	var al_ok := 0
	var fsp: Array = places.get("unsc_firing_step_R4.glb", [])
	for c in D.caps:
		if not c.has("walkup") or fsp.is_empty():
			continue
		var X := _place_xf(anvil, fsp[0])
		var Xi := X.affine_inverse()
		var x := float(c.walkup.x)
		var g0 := X * Vector3(x, 0, -2.5)
		var dk := X * Vector3(x, 0.38, -0.60)
		for crouch in [false, true]:
			await _put(pl, g0, crouch)
			var e: Vector3 = await _walk(pl, dk, 4.0, crouch)
			var l1 := Xi * e
			var up := absf(l1.y - 0.38) < 0.08 and l1.z > -1.10
			var e2: Vector3 = await _walk(pl, g0, 4.0, crouch)
			var l2 := Xi * e2
			var dn := absf(l2.y) < 0.08 and l2.z < -1.6
			dk_n += 1
			if up and dn: dk_ok += 1
			print("ANVIL68 DECK %s %s: UP %s (feet %.2f above the step's base, z %.2f) DOWN %s (feet %.2f, z %.2f)" % [String(c.name).trim_prefix("walkup "), "crouched" if crouch else "standing",
				"ok" if up else "STOP", l1.y, l1.z, "ok" if dn else "STOP", l2.y, l2.z])
		if not String(c.name).begins_with("walkup gap"):
			continue
		var xa := x - float(c.walkup.w) / 2.0 - 1.2
		var xb := x + float(c.walkup.w) / 2.0 + 1.2
		for dirn in [[xa, xb], [xb, xa]]:
			await _put(pl, X * Vector3(dirn[0], 0, -1.55), false)
			var e: Vector3 = await _walk(pl, X * Vector3(dirn[1], 0, -1.55), 4.0, false)
			var le := Xi * e
			var past: bool = (le.x - float(dirn[1])) * signf(float(dirn[1]) - float(dirn[0])) > -0.3 and absf(le.y) < 0.6
			al_n += 1
			if past: al_ok += 1
			print("ANVIL68 ALONG %s from x %.2f to %.2f: %s (feet x %.2f, y %.2f)" % [String(c.name).trim_prefix("walkup "), dirn[0], dirn[1], "past" if past else "STOP", le.x, le.y])
	# LOCKS
	var lk_n := 0
	var lk := 0
	var lockset: Array = []
	for c in D.caps:
		if String(c.kind) == "cylinder" and c.has("probe"):
			lockset.append(c)
	for c in D.get("railend_probes", []):
		lockset.append(c)
	for c in lockset:
		if c.probe.has("skip"):
			print("ANVIL68 LOCK %s %s: not re-tested (%s)" % [String(c.piece).get_basename(), String(c.name), String(c.probe.skip)])
			continue
		var at: Array = places.get(String(c.piece), [])
		if at.is_empty():
			continue
		var X := _place_xf(anvil, at[0])
		var feet := X * Vector3(c.probe.feet[0], c.probe.feet[1], c.probe.feet[2])
		var crouch := float(c.probe.h) < 1.5
		# reach the pose by walking: start 0.15 m further out from the edge, walk into it for 0.5 s (a cap may now fill the old pose)
		var xa: Array = c.xf
		var edge := X * Vector3(float(xa[9]), float(xa[10]), float(xa[11]))
		var u := Vector3(feet.x - edge.x, 0, feet.z - edge.z)
		u = u.normalized() if u.length() > 0.01 else Vector3(1, 0, 0)
		await _put(pl, feet + u * 0.15, crouch)
		var touch: Vector3 = await _walk(pl, Vector3(edge.x, feet.y, edge.z), 0.5, crouch)
		var dead := 0
		for k in 8:
			await _put(pl, touch, crouch)
			var s: Vector3 = pl.global_position
			var ang := k * TAU / 8.0
			var to := s + Vector3(cos(ang), 0, sin(ang)) * 3.0
			var e: Vector3 = await _walk(pl, to, 0.5, crouch)
			if Vector2(e.x - s.x, e.z - s.z).length() < 0.05:
				dead += 1
		lk_n += 1
		if dead >= 6: lk += 1
		print("ANVIL68 LOCK %s%s %s (%s): %d of 8 directions dead -> %s" % ["RAILEND (no cap) " if not c.has("kind") else "", String(c.piece).get_basename(), String(c.name).trim_prefix("edge "), "crouched" if crouch else "standing", dead, "LOCKED" if dead >= 6 else "walks away"])
	game.test_command = {}
	game.qa_mode = false
	var sd: int = U.nudges - n0
	var ok := caps_ok and up_ok == up_n and dn_ok == dn_n and dk_n > 0 and dk_ok == dk_n and al_ok == al_n and lk == 0 and sd == 0
	print("ANVIL68: %s (edgecaps_v68 %s) CAPS %d/%d, STAIRS up %d of %d down %d of %d, DECK up+down %d of %d, ALONG %d of %d, LOCKS %d of %d, unstick set-downs %d" % ["PASS" if ok else "FAIL", "on" if on else "off", have, want, up_ok, up_n, dn_ok, dn_n, dk_ok, dk_n, al_ok, al_n, lk, lk_n, sd])
	quit(0 if ok else 1)
