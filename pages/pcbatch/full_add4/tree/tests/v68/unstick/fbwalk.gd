extends SceneTree
## V68 UNSTICKDEPTH game-wide count (Claude2 EDGECAPS_V68 95d; Claude1 review 6234405703 condition 2). Fiction: a video game. Test code only. WINDOWED.
## A normal 2-minute walk round Firebase Anvil in the played desert row (env of the TESTS menu row v66_desert_play_medium, then the run's env):
## the real player (Infantry controller, its own capsule and unstick hook) walks with W from the Anvil's player start to each of the 10 buildings
## in turn (by bearing round the Firebase), steering at the building, and when it meets a wall it keeps pushing for 2 s (players lean on walls),
## then goes on to the next building (each leg at most 12 s). Every 3rd leg is crouched. 120 s in all.
## Counts fps/v61/veh/unstick.gd's own sensors over the walk: set-downs (nudges) and, with unstickdepth_v68 on, touch_skips (stops that were only
## touches and were left alone), with where each set-down happened.
## Row ON: unstickdepth_v68 on. Row OFF (the red): REACH_UNSTICKDEPTH_V68=off (V61's test). Expected: ON set-downs far lower than OFF (ideally 0).
## The Anvil stands in the desert row only with REACH_ANVIL_SURVONLY=off, REACH_ANVIL_LAYOUT_V66=on, REACH_ANVILCOLL_V66=on (the .bat sets them).
## 08d: this default walk is RETIRED for rows 20/21 (Claude1 review 6237926849 item C): its legs (at most 12 s, about 54 m) never reach the
## buildings (48-205 m from the player start), so it makes no head-on leans and both arms read the same. A leg that ends because the
## 120 s walk ran out now says "walk time up" (it used to say "timeout", which read like a blocked route). Rows 20e/21e use --route=lean.
## --route=rear95 (#95 rows): instead, 10 STANDING walks into the Pelican wreck's rear bay (hull frame x -2.25..+0.5, from hull z -19 along +z,
## 9 s in, 6 s back out; the #95 switches and REACH_EDGECAPS_V68=on from the .bat): the in-game twin of the cloud WALK95 gauge.
## --route=lip95 (08d rows 01e/02e, the decisive #95 caps check): 23 CROUCHED walks across the capped bay lip (hull x -1.60..-0.50, 5 cm apart,
## from hull z -19 along +z). A walk that stops at hull z -9.5..-7.5 stopped AT THE BAY LIP (the drawn lip a crouched body could not cross
## before the caps). Each walk that gets in (hull z >= -5) walks back out crouched; a walk-out that stops short is side-stepped (A, then D,
## 0.5 s each): it is a lock only if neither side step moves the player 0.3 m. LIP95: PASS = 0 lip stops, 0 locks, 0 set-downs, >= 15 of 23 in,
## and every walk that got in left the bay again (back past hull z -9.5).
## 08e (Claude1 review 6238907681 on the PC's 01e): the 08d counter never counted lip stops (the PC printed 2 lines AT THE BAY LIP and a
## PASS with "0 stopped at the bay lip"); lip stops are now counted and side-stepped (lock or not), and the walk-out reports "left the bay"
## (past hull z -9.5, the bay's lip at about -8.6) apart from "out to hull z -14" (straight back to the open sand).
## --route=lean (08d rows 20e/21e, the decisive unstickdepth_v68 check): wall spots round Firebase Anvil found by rays (6 m grid, 312 m square
## round the Anvil, floor by a down ray, then the first upright static face within 3 m at 1.0 m over the floor, standing room 0.9 m out);
## 90 of them, evenly picked, every 3rd crouched. At each the player faces the wall from 0.9 m out, stands still 0.2 s, then holds W 2.0 s.
## 08f (95e, Claude1 12:29Z 8 Dec): every stop on the lip95 route is labelled by what the player touches when it stops: "on the drawn
## hull (by design)" when it touches the wreck's own hull or boom (hull/Body, boom_*: the tail face, the mouth's underside, the overhang),
## else "on the floor" (the ramp, the bay floor, sand). The verdict counts both apart; a lip stop is a FAIL whatever it touches.
## LEAN: PASS = 0 set-downs while leaning and touch_skips > 0 (unstickdepth_v68 on). The red (off) is V61's test: set-downs > 0 = FAIL.
## ADD3 (Claude1 review 6246801228, rows 16k/17k): --route=rear95k = the 10 rear95 lines above, then 190 standing PRESSES into the bay's
## front bulkhead from inside the bay (hull z 7.8 and 7.4, x -1.8..0.0 every 0.1 m, headings 0, +-10, +-20 deg, 2.0 s of W each, after 0.2 s
## standing still). The bay floor and bulkhead are the hull's own, so the presses do not depend on the sand (Rim on/off); a red that bit on
## tree 1 (4 set-downs) went blind on tree 2 (0/0, 10 of 10 lines in = tree 1's Rim-OFF result). Each stall (10 still frames) is classed by
## the test's own margin-0 shape queries: "touch" = the capsule overlaps but its 5 mm core does not (what V61 sets down and V68 skips),
## "deeper" = the core overlaps too (both set down), "free". Cloud replay on tree 1's Rim-ON dump (95d and 95e caps): on 0 of 190 set down
## (touch_skips ~430), off 43-45 of 190, deeper 0. Lines: UNSTICKWALK RIM ... (the env and the sand behind the tail, hull y; tree 1 Rim ON
## 0.90), UNSTICKWALK press z ..., UNSTICKWALK: PASS|FAIL|VOID ... PASS = on, 0 set-downs, touch_skips > 0; the red (off) prints FAIL with
## set-downs > 0; VOID = unstick_v61 off, REACH_DESERTRIM_V67 not on, or a blind arm (on with touch_skips 0, off with 0 set-downs).
## ADD4 (Claude1 review 6247090316): rear95k then presses under the bay mouth's lip, standing, 18 presses (hull x -0.375/-0.25/-0.125 from
## z -11.8 and -12.0, headings 0 +-5, 2.0 s of W). There the room under the drawn hull (about 1.86 m over the ramp lip) is less than a standing
## body (1.9 m): Godot wedges the head into the hull, measured in the cloud up to 31 mm, and V68 set a body down when the overlap crossed
## 5 mm (5.01 mm at unstick's own check). That is a real "inside", not a touch misread, so the zone is RESCUE EXPECTED: set-downs there are
## allowed in the green, each printed with how deep the capsule was at the check (its pose minus unstick's last move). A set-down there at
## 5 mm or less is a touch misread and FAILS the green. The verdict's own set-downs (lines + bulkhead) must still be 0 in the green.
##   godot --path <tree> --script res://tests/v68/unstick/fbwalk.gd [-- --route=rear95|rear95k|lip95|lean]   (windowed 1280x720)
## Lines: UNSTICKWALK leg ..., UNSTICKWALK setdown at ..., UNSTICKWALK: set-downs N, touch_skips M, legs L, walked D m (unstickdepth_v68 on|off)
## LIP95 line ..., LIP95: PASS|FAIL ...; LEAN setdown at ..., LEAN: PASS|FAIL|VOID ...
const U := preload("res://fps/v61/veh/unstick.gd")
const LEG_S := 12.0
const PUSH_S := 2.0
const TOTAL_S := 120.0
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
	create_timer(900.0).timeout.connect(func(): print("UNSTICKWALK: FAIL watchdog"); quit(3))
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
		await process_frame


func _run() -> void:
	var LS = load("res://client/v60/loadscreen/loadscreen.gd") if ResourceLoader.exists("res://client/v60/loadscreen/loadscreen.gd") else null
	await _f(20)
	var wt := 0.0
	while LS != null and LS.active() and wt < 180.0:
		await create_timer(0.5, true, false, true).timeout
		wt += 0.5
	load("res://tests/v66common/unpause_v66.gd").unpause(game)
	await _f(120)
	if "--route=rear95" in OS.get_cmdline_user_args():
		await _rear95()
		return
	if "--route=rear95k" in OS.get_cmdline_user_args():   # ADD3 rows 16k/17k
		await _rear95(true)
		return
	if "--route=lip95" in OS.get_cmdline_user_args():
		await _lip95()
		return
	if "--route=lean" in OS.get_cmdline_user_args():
		await _lean()
		return
	var anvil := root.find_child("AnvilLayoutV66", true, false)
	if anvil == null:
		print("UNSTICKWALK: VOID no Firebase Anvil in this run (check REACH_ANVIL_SURVONLY=off, REACH_ANVIL_LAYOUT_V66=on)")
		quit(1)
		return
	var T = load("res://sim/v66/desert/terrain.gd")
	var Ld = load("res://sim/v66/desert/loader.gd")
	var cfg: Dictionary = Ld.json("anvil_layout.json")
	var fb: Dictionary = T.pois().get("firebase_anvil", {"x": 0.0, "z": 0.0})
	var org := Vector3(float(fb["x"]), 0.0, float(fb["z"]))
	var st = load("res://fps/v66/desert/anvil_layout.gd").start_xz()
	var s2: Vector2 = st if st is Vector2 else Vector2(0.0, 60.0)
	var targets: Array = []
	for b in cfg.get("buildings", []):
		var p: Dictionary = b["pos"]
		targets.append({"id": String(b["id"]), "p": org + Vector3(float(p["x"]), 0.0, float(p["z"]))})
	targets.sort_custom(func(a, c): return atan2(a.p.z - org.z, a.p.x - org.x) < atan2(c.p.z - org.z, c.p.x - org.x))
	var pl = game.player
	var p0 := Vector3(org.x + s2.x, 0.0, org.z + s2.y)
	p0.y = float(T.height_at(p0.x, p0.z)) + 0.5
	pl.global_position = p0
	pl.velocity = Vector3.ZERO
	await _f(90)
	var n0: int = U.nudges
	var s0: int = U.touch_skips
	var seen: int = U.nudges
	var walked := 0.0
	var t := 0.0
	var leg := 0
	game.qa_mode = true
	var prev: Vector3 = pl.global_position
	while t < TOTAL_S and not targets.is_empty():
		var tg: Dictionary = targets[leg % targets.size()]
		var crouch := leg % 3 == 2
		var lt := 0.0
		var pushed := 0.0
		var best := INF
		var stall := 0.0
		var why := "leg time up (%.0f s)" % LEG_S
		while lt < LEG_S and t < TOTAL_S:
			var to: Vector3 = tg.p - pl.global_position
			to.y = 0.0
			pl.rotation.y = atan2(-to.x, -to.z)
			game.test_command = {"move": Vector2(0, -1), "lower": crouch}
			await physics_frame
			var dt := 1.0 / float(Engine.physics_ticks_per_second)
			lt += dt
			t += dt
			var now: Vector3 = pl.global_position
			walked += Vector2(now.x - prev.x, now.z - prev.z).length()
			prev = now
			if U.nudges > seen:
				seen = U.nudges
				print("UNSTICKWALK setdown at %s by %s (leg %d %s)" % [str(now.snapped(Vector3.ONE * 0.01)), str(U.last_nudge.snapped(Vector3.ONE * 0.01)), leg, tg.id])
			var d := to.length()
			if d < best - 0.5:
				best = d
				stall = 0.0
			else:
				stall += dt
			if stall > 1.0:   # met something: keep pushing (leaning on it) for PUSH_S, then the next leg
				pushed += dt
				if pushed >= PUSH_S:
					why = "pushed %.1f s at %.1f m from %s" % [PUSH_S, d, tg.id]
					break
		if t >= TOTAL_S and why.begins_with("leg time up"):
			why = "walk time up (the %.0f s walk ended mid-leg)" % TOTAL_S
		print("UNSTICKWALK leg %d %s %s: %s" % [leg, tg.id, "crouched" if crouch else "standing", why])
		leg += 1
	game.test_command = {}
	game.qa_mode = false
	var on: bool = bool(U.depth_on())
	print("UNSTICKWALK: set-downs %d, touch_skips %d, legs %d, walked %.0f m in %.0f s (unstick_v61 %s, unstickdepth_v68 %s)" % [U.nudges - n0, U.touch_skips - s0, leg, walked, t, str(U.on()), "on" if on else "off"])
	quit(0)


## #95: standing walks into the rear bay and back, counting the game's set-downs (the in-game twin of the cloud WALK95 gauge)
func _rear95(presses := false) -> void:   # ADD3: presses = rear95k
	var site: Node3D = root.find_child("PelicanCrashSiteV66", true, false) as Node3D
	var hn: Node3D = site.get_node_or_null("hull") as Node3D if site != null else null
	if hn == null:
		print("UNSTICKWALK: VOID no Pelican crash site hull (check the #95 switches)")
		quit(1)
		return
	var T = load("res://sim/v66/desert/terrain.gd")
	var hx := hn.global_transform
	var pl = game.player
	var mid: Vector3 = hx * Vector3(0, 0, -14.0)
	pl.global_position = Vector3(mid.x, float(T.height_at(mid.x, mid.z)) + 1.0, mid.z)   # ground collision is built round watched bodies
	await _f(120)
	var n0: int = U.nudges
	var s0: int = U.touch_skips
	var seen: int = U.nudges
	var inn := 0
	var lines := 0
	game.qa_mode = true
	for x0 in [-2.25, -1.75, -1.25, -0.75, -0.5, -0.25, 0.0, 0.25, 0.5, -1.0]:
		lines += 1
		var st: Vector3 = hx * Vector3(x0, 0, -19.0)
		st.y = float(T.height_at(st.x, st.z)) + 0.4
		var wd: Vector3 = hx.basis * Vector3(0, 0, 1)
		wd.y = 0.0
		wd = wd.normalized()
		pl.global_position = st
		pl.velocity = Vector3.ZERO
		var deep := -19.0
		for leg in [1.0, -1.0]:
			var d: Vector3 = wd * leg
			for k in (540 if leg > 0 else 360):
				pl.rotation.y = atan2(-d.x, -d.z)
				game.test_command = {"move": Vector2(0, -1), "lower": false}
				await physics_frame
				deep = maxf(deep, (hx.affine_inverse() * pl.global_position).z) if leg > 0 else deep
				if U.nudges > seen:
					seen = U.nudges
					print("UNSTICKWALK setdown at hull %s by %s (line x %+.2f, %s)" % [str((hx.affine_inverse() * pl.global_position).snapped(Vector3.ONE * 0.01)), str(U.last_nudge.snapped(Vector3.ONE * 0.01)), x0, "in" if leg > 0 else "out"])
		if deep >= -5.0:
			inn += 1
		print("UNSTICKWALK rear95 line x %+.2f standing: deepest hull z %.2f %s" % [x0, deep, "IN" if deep >= -5.0 else "blocked"])
	if presses:
		await _press95k(hx, n0, s0, inn, lines)
		return
	game.test_command = {}
	game.qa_mode = false
	print("UNSTICKWALK: set-downs %d, touch_skips %d, rear95 standing lines in %d of %d (unstick_v61 %s, unstickdepth_v68 %s, edgecaps %s)" % [U.nudges - n0, U.touch_skips - s0, inn, lines, str(U.on()), "on" if U.depth_on() else "off", OS.get_environment("REACH_EDGECAPS_V68")])
	quit(0)


## ADD3: the capsule's state at a stall: 0 touch (overlaps at margin 0, its 5 mm core does not), 1 deeper (the core overlaps), 2 free
func _stall_class(pl) -> int:
	var cap: CollisionShape3D = pl.capsule
	var here := Transform3D(cap.global_transform.basis, cap.global_position)
	var space: PhysicsDirectSpaceState3D = (pl as Node3D).get_world_3d().direct_space_state
	var res := []
	for shrink in [0.0, U.TOUCH]:
		var sh := CapsuleShape3D.new()
		sh.radius = (cap.shape as CapsuleShape3D).radius - shrink
		sh.height = (cap.shape as CapsuleShape3D).height - 2.0 * shrink
		var q := PhysicsShapeQueryParameters3D.new()
		q.shape = sh
		q.transform = here
		q.collision_mask = (pl as CollisionObject3D).collision_mask
		q.exclude = [(pl as CollisionObject3D).get_rid()]
		q.margin = 0.0
		res.append(not space.intersect_shape(q, 1).is_empty())
	return 1 if res[1] else (0 if res[0] else 2)


## ADD4: how deep the player's capsule is inside anything (the deepest uniform shrink that still overlaps, 0.02 mm steps, at most 0.30 m),
## with the capsule moved back by `back` (the pose unstick checked = the pose now minus its last set-down move)
func _depth_at(pl, back: Vector3) -> float:
	var cap: CollisionShape3D = pl.capsule
	var here := Transform3D(cap.global_transform.basis, cap.global_position - back)
	var space: PhysicsDirectSpaceState3D = (pl as Node3D).get_world_3d().direct_space_state
	var lo := 0.0
	var hi := 0.30
	for i in 15:
		var s: float = 0.0 if i == 0 else (lo + hi) * 0.5
		var sh := CapsuleShape3D.new()
		sh.radius = (cap.shape as CapsuleShape3D).radius - s
		sh.height = (cap.shape as CapsuleShape3D).height - 2.0 * s
		var q := PhysicsShapeQueryParameters3D.new()
		q.shape = sh
		q.transform = here
		q.collision_mask = (pl as CollisionObject3D).collision_mask
		q.exclude = [(pl as CollisionObject3D).get_rid()]
		q.margin = 0.0
		var hit := not space.intersect_shape(q, 1).is_empty()
		if i == 0:
			if not hit:
				return 0.0
			continue
		if hit:
			lo = s
		else:
			hi = s
	return lo


## ADD3 rows 16k/17k: standing presses into the bay's front bulkhead (see the header), then the verdict
func _press95k(hx: Transform3D, n0: int, s0: int, inn: int, lines: int) -> void:
	var pl = game.player
	var hi := hx.affine_inverse()
	var T = load("res://sim/v66/desert/terrain.gd")
	var rim := OS.get_environment("REACH_DESERTRIM_V67")
	var sw: Vector3 = hx * Vector3(0, 0, -16.8)
	var sand: float = (hi * Vector3(sw.x, float(T.height_at(sw.x, sw.z)), sw.z)).y
	print("UNSTICKWALK RIM: REACH_DESERTRIM_V67=%s, sand behind the tail (hull x 0, z -16.8) at hull y %.2f (tree 1, Rim on: 0.90)%s" % [rim if rim != "" else "(unset)", sand, "" if absf(sand - 0.90) <= 0.05 else " DIFFERS: is the Rim built in this tree?"])
	var space: PhysicsDirectSpaceState3D = (pl as Node3D).get_world_3d().direct_space_state
	var line_sd: int = U.nudges - n0
	var seen: int = U.nudges
	var pn := 0
	var pb := 0
	var notclear := 0
	var cls := [0, 0, 0]
	for z0 in [7.8, 7.4]:
		var zn := 0
		var zb := 0
		for i in 19:
			var x0 := -1.8 + 0.1 * i
			for dg in [0.0, -10.0, 10.0, -20.0, 20.0]:
				var top: Vector3 = hx * Vector3(x0, 2.0, z0)   # inside the bay, under its roof: the first floor down is the bay floor
				var hit := space.intersect_ray(PhysicsRayQueryParameters3D.create(top, top - Vector3(0, 8.0, 0), (pl as CollisionObject3D).collision_mask, [(pl as CollisionObject3D).get_rid()]))
				if hit.is_empty():
					notclear += 1
					continue
				pl.global_position = (hit.position as Vector3) + Vector3(0, 0.05, 0)
				pl.velocity = Vector3.ZERO
				if _stall_class(pl) != 2:
					notclear += 1   # the standing capsule does not fit here: skipped
					continue
				var d: Vector3 = hx.basis * Vector3(sin(deg_to_rad(dg)), 0, cos(deg_to_rad(dg)))
				d.y = 0.0
				d = d.normalized()
				for k in 12:
					pl.rotation.y = atan2(-d.x, -d.z)
					game.test_command = {"move": Vector2.ZERO, "lower": false}
					await physics_frame
				var nb: int = U.nudges
				var still := 0
				var lastp: Vector3 = pl.global_position
				for k in 120:
					pl.rotation.y = atan2(-d.x, -d.z)
					game.test_command = {"move": Vector2(0, -1), "lower": false}
					await physics_frame
					if U.nudges > seen:
						seen = U.nudges
						print("UNSTICKWALK setdown at hull %s by %s (press x %+.1f z %.1f deg %+.0f)" % [str((hi * pl.global_position).snapped(Vector3.ONE * 0.01)), str(U.last_nudge.snapped(Vector3.ONE * 0.01)), x0, z0, dg])
					if pl.global_position.distance_to(lastp) < 0.002:
						still += 1
						if still == 10:
							cls[_stall_class(pl)] += 1
					else:
						still = 0
					lastp = pl.global_position
				pn += 1
				zn += 1
				if U.nudges > nb:
					pb += 1
					zb += 1
		print("UNSTICKWALK press z %.1f: %d of %d presses set down (standing, hull x -1.8..0.0, headings 0 +-10 +-20)" % [z0, zb, zn])
	var m0: int = U.nudges   # ADD4: the bay mouth's lip, RESCUE EXPECTED (see the header)
	var m_n := 0
	var m_skip := 0
	var m_bad := 0
	var m_wedge := 0.0
	var m_resc := []
	for z0 in [-11.8, -12.0]:
		for x0 in [-0.375, -0.25, -0.125]:
			for dg in [0.0, -5.0, 5.0]:
				var top: Vector3 = hx * Vector3(x0, 2.0, z0)   # under the hull's overhang: the first floor down is the sand / walk shell
				var hit := space.intersect_ray(PhysicsRayQueryParameters3D.create(top, top - Vector3(0, 8.0, 0), (pl as CollisionObject3D).collision_mask, [(pl as CollisionObject3D).get_rid()]))
				if hit.is_empty():
					m_skip += 1
					continue
				pl.global_position = (hit.position as Vector3) + Vector3(0, 0.05, 0)
				pl.velocity = Vector3.ZERO
				if _stall_class(pl) != 2:
					m_skip += 1
					continue
				var d: Vector3 = hx.basis * Vector3(sin(deg_to_rad(dg)), 0, cos(deg_to_rad(dg)))
				d.y = 0.0
				d = d.normalized()
				for k in 12:
					pl.rotation.y = atan2(-d.x, -d.z)
					game.test_command = {"move": Vector2.ZERO, "lower": false}
					await physics_frame
				for k in 120:
					pl.rotation.y = atan2(-d.x, -d.z)
					game.test_command = {"move": Vector2(0, -1), "lower": false}
					await physics_frame
					if U.nudges > seen:
						seen = U.nudges
						var dd := _depth_at(pl, U.last_nudge)
						if dd > U.TOUCH:
							m_resc.append("%.1f" % (dd * 1000.0))
						else:
							m_bad += 1
						print("UNSTICKWALK %s at hull %s by %s (mouth press x %+.3f z %.1f deg %+.0f): %.2f mm inside at unstick's check" % ["rescue" if dd > U.TOUCH else "TOUCH SET-DOWN", str((hi * pl.global_position).snapped(Vector3.ONE * 0.01)), str(U.last_nudge.snapped(Vector3.ONE * 0.01)), x0, z0, dg, dd * 1000.0])
					else:
						m_wedge = maxf(m_wedge, _depth_at(pl, Vector3.ZERO))
				m_n += 1
	var m_sd: int = U.nudges - m0
	print("UNSTICKWALK mouth (rescue expected): %d presses under the bay mouth's lip (hull x -0.375..-0.125 from z -11.8/-12.0, %d skipped), deepest wedge %.1f mm, set-downs %d (rescues inside by %s mm), touch set-downs (5 mm or less inside) %d" % [m_n, m_skip, m_wedge * 1000.0, m_sd, ", ".join(PackedStringArray(m_resc)) if not m_resc.is_empty() else "-", m_bad])
	game.test_command = {}
	game.qa_mode = false
	var sd: int = U.nudges - n0
	var ts: int = U.touch_skips - s0
	var sd_main: int = sd - m_sd   # ADD4: the verdict's set-downs = lines + bulkhead presses (the mouth zone is reported apart)
	var v := "FAIL"
	if not U.on():
		v = "VOID (unstick_v61 off)"
	elif rim != "on":
		v = "VOID (not the demo ground: set REACH_DESERTRIM_V67=on)"
	elif U.depth_on():
		v = "FAIL" if (sd_main > 0 or m_bad > 0) else ("PASS" if ts > 0 else "VOID (blind: nothing touched, touch_skips 0)")
	elif sd_main == 0:
		v = "VOID (blind red: nothing set down)"
	print("UNSTICKWALK: %s set-downs %d (lines %d, presses %d; mouth rescues apart: %d, touch set-downs there %d), touch_skips %d, presses %d of %d set down (%d skipped), press stalls touch %d deeper %d free %d, rear95 standing lines in %d of %d (unstick_v61 %s, unstickdepth_v68 %s, edgecaps %s, desertrim %s)" % [v, sd_main, line_sd, sd_main - line_sd, m_sd, m_bad, ts, pb, pn, notclear, cls[0], cls[1], cls[2], inn, lines, str(U.on()), "on" if U.depth_on() else "off", OS.get_environment("REACH_EDGECAPS_V68"), rim if rim != "" else "(unset)"])
	quit(0)


func _hull() -> Node3D:
	var site: Node3D = root.find_child("PelicanCrashSiteV66", true, false) as Node3D
	return site.get_node_or_null("hull") as Node3D if site != null else null


## side-steps a player that stopped (A, then D, 0.5 s each): the longer level move in metres (a lock moves under 0.3 m both ways)
func _sidestep(crouch: bool) -> float:
	var pl = game.player
	var best := 0.0
	for mv in [Vector2(-1, 0), Vector2(1, 0)]:
		var p0: Vector3 = pl.global_position
		for k in 30:
			game.test_command = {"move": mv, "lower": crouch}
			await physics_frame
		best = maxf(best, Vector2(pl.global_position.x - p0.x, pl.global_position.z - p0.z).length())
	return best


## 08f: what the player touches while it stands still (its moves' slide collisions, gathered over the whole still streak; acc is reset
## when it moves): "hull" when one of them is the wreck's own hull or boom (drawn geometry, by design), else "floor"
func _touch_acc(acc: Dictionary, still: int) -> void:
	if still == 0:
		acc["hull"] = false
		acc["names"] = []
		return
	var pl = game.player
	if not (pl is CharacterBody3D):
		return
	for i in (pl as CharacterBody3D).get_slide_collision_count():
		var c = (pl as CharacterBody3D).get_slide_collision(i).get_collider()
		if c is Node:
			var path := String((c as Node).get_path())
			if path.contains("/hull/") or path.contains("/boom_"):
				acc["hull"] = true
			var nm := (String((c as Node).get_parent().name) + "/" + String((c as Node).name)) if (c as Node).get_parent() != null else String((c as Node).name)
			if not (acc["names"] as Array).has(nm):
				(acc["names"] as Array).append(nm)


func _touch_kind(acc: Dictionary) -> Array:
	var names: Array = acc.get("names", [])
	return ["hull" if bool(acc.get("hull", false)) else "floor", ", ".join(PackedStringArray(names)) if not names.is_empty() else "nothing"]


## 08d #95: crouched walks across the capped bay lip, 5 cm apart; counts walks stopped AT the lip, locks and set-downs
func _lip95() -> void:
	var hn := _hull()
	if hn == null:
		print("LIP95: VOID no Pelican crash site hull (check the #95 switches)")
		quit(1)
		return
	var T = load("res://sim/v66/desert/terrain.gd")
	var hx := hn.global_transform
	var hi := hx.affine_inverse()
	var pl = game.player
	var mid: Vector3 = hx * Vector3(0, 0, -14.0)
	pl.global_position = Vector3(mid.x, float(T.height_at(mid.x, mid.z)) + 1.0, mid.z)
	await _f(120)
	var n0: int = U.nudges
	var seen: int = U.nudges
	var wd: Vector3 = hx.basis * Vector3(0, 0, 1)
	wd.y = 0.0
	wd = wd.normalized()
	var lines := 0
	var inn := 0
	var outn := 0
	var lips := 0
	var locks := 0
	var left := 0
	var on_hull := 0
	var on_floor := 0
	game.qa_mode = true
	for i in 23:
		var x0 := -1.60 + 0.05 * i
		lines += 1
		var st: Vector3 = hx * Vector3(x0, 0, -19.0)
		st.y = float(T.height_at(st.x, st.z)) + 0.4
		pl.global_position = st
		pl.velocity = Vector3.ZERO
		for k in 20:   # crouch first, on open sand
			pl.rotation.y = atan2(-wd.x, -wd.z)
			game.test_command = {"move": Vector2.ZERO, "lower": true}
			await physics_frame
		var deep := -19.0
		var acc_in := {"hull": false, "names": []}
		var acc_out := {"hull": false, "names": []}
		var still := 0
		var lastp: Vector3 = pl.global_position
		for k in 540:
			pl.rotation.y = atan2(-wd.x, -wd.z)
			game.test_command = {"move": Vector2(0, -1), "lower": true}
			await physics_frame
			deep = maxf(deep, (hi * pl.global_position).z)
			still = still + 1 if pl.global_position.distance_to(lastp) < 0.002 else 0
			lastp = pl.global_position
			_touch_acc(acc_in, still)
			if U.nudges > seen:
				seen = U.nudges
				print("LIP95 setdown at hull %s by %s (line x %+.2f, in)" % [str((hi * pl.global_position).snapped(Vector3.ONE * 0.01)), str(U.last_nudge.snapped(Vector3.ONE * 0.01)), x0])
			if deep >= -5.0 or still >= 90:
				break
		var ok := deep >= -5.0
		var lip := (not ok) and deep > -9.5 and deep < -7.5
		var stop: Vector3 = (hi * pl.global_position).snapped(Vector3.ONE * 0.01)
		var outs := ""
		if ok:
			inn += 1
			var back := deep
			still = 0
			acc_out = {"hull": false, "names": []}
			for k in 600:
				pl.rotation.y = atan2(wd.x, wd.z)
				game.test_command = {"move": Vector2(0, -1), "lower": true}
				await physics_frame
				back = minf(back, (hi * pl.global_position).z)
				still = still + 1 if pl.global_position.distance_to(lastp) < 0.002 else 0
				lastp = pl.global_position
				_touch_acc(acc_out, still)
				if U.nudges > seen:
					seen = U.nudges
					print("LIP95 setdown at hull %s by %s (line x %+.2f, out)" % [str((hi * pl.global_position).snapped(Vector3.ONE * 0.01)), str(U.last_nudge.snapped(Vector3.ONE * 0.01)), x0])
				if back <= -14.0 or still >= 90:
					break
			if back <= -9.5:
				left += 1
			if back <= -14.0:
				outn += 1
				outs = "out OK"
			else:
				var at: Vector3 = (hi * pl.global_position).snapped(Vector3.ONE * 0.01)
				var tout: Array = _touch_kind(acc_out)
				var mv: float = await _sidestep(true)
				if mv < 0.3:
					locks += 1
				if tout[0] == "hull":
					on_hull += 1
				else:
					on_floor += 1
				outs = "walk-out stopped at hull %s (%s), touching %s -> %s, side step moved %.2f m -> %s" % [str(at), "left the bay" if back <= -9.5 else "STILL IN THE BAY", tout[1], "on the drawn hull (by design)" if tout[0] == "hull" else "on the floor", mv, "LOCKED" if mv < 0.3 else "not a lock (blocked straight back only)"]
		else:
			var tin: Array = _touch_kind(acc_in)
			if lip:
				lips += 1
			elif tin[0] == "hull":
				on_hull += 1
			else:
				on_floor += 1
			var mv: float = await _sidestep(true)
			if mv < 0.3:
				locks += 1
			outs = "touching %s -> %s, side step moved %.2f m -> %s" % [tin[1], "on the drawn hull (by design)" if tin[0] == "hull" else "on the floor", mv, "LOCKED" if mv < 0.3 else "not a lock"]
		print("LIP95 line x %+.2f crouched: deepest hull z %.2f %s, stop hull %s%s" % [x0, deep, "IN" if ok else ("AT THE BAY LIP" if lip else "blocked"), str(stop), (" | " + outs) if outs != "" else ""])
	game.test_command = {}
	game.qa_mode = false
	var sd: int = U.nudges - n0
	var pass_ := lips == 0 and locks == 0 and sd == 0 and inn >= 15 and left == inn
	print("LIP95: %s %d of %d crouched lines in, %d stopped at the bay lip, %d locked, %d of %d in left the bay again (%d straight out to hull z -14), set-downs %d; other stops (in or out, not at the lip): %d on the drawn hull (by design), %d on the floor (edgecaps %s, unstickdepth_v68 %s)" % ["PASS" if pass_ else "FAIL", inn, lines, lips, locks, left, inn, outn, sd, on_hull, on_floor, OS.get_environment("REACH_EDGECAPS_V68"), "on" if U.depth_on() else "off"])
	quit(0)


## 08d Anvil: head-on leans on walls found by rays round the Firebase (the case unstickdepth_v68 is about)
func _lean() -> void:
	var anvil := root.find_child("AnvilLayoutV66", true, false)
	if anvil == null:
		print("LEAN: VOID no Firebase Anvil in this run (check REACH_ANVIL_SURVONLY=off, REACH_ANVIL_LAYOUT_V66=on)")
		quit(1)
		return
	var T = load("res://sim/v66/desert/terrain.gd")
	var fb: Dictionary = T.pois().get("firebase_anvil", {"x": 0.0, "z": 0.0})
	var org := Vector3(float(fb["x"]), 0.0, float(fb["z"]))
	var pl = game.player
	var mask: int = int(pl.collision_mask) if "collision_mask" in pl else (1 | 4 | 512)
	var space: PhysicsDirectSpaceState3D = (pl as Node3D).get_world_3d().direct_space_state
	var g := 6.0
	var half := 156.0
	var stand := CapsuleShape3D.new()
	stand.radius = 0.35
	stand.height = 1.9
	game.qa_mode = true
	var spots: Array = []
	for q in [Vector2(-1, -1), Vector2(1, -1), Vector2(-1, 1), Vector2(1, 1)]:   # one quadrant at a time: ground is built round the player
		var c := org + Vector3(q.x * half / 2.0, 0.0, q.y * half / 2.0)
		pl.global_position = Vector3(c.x, float(T.height_at(c.x, c.z)) + 80.0, c.z)
		pl.velocity = Vector3.ZERO
		await _f(4)
		await physics_frame
		var ix := 0
		while ix * g <= 2.0 * half:
			var rx := -half + ix * g
			var iz := 0
			while iz * g <= 2.0 * half:
				var rz := -half + iz * g
				iz += 1
				if (rx < 0.0) != (q.x < 0.0) or (rz < 0.0) != (q.y < 0.0):
					continue
				var x := org.x + rx
				var z := org.z + rz
				var h0 := float(T.height_at(x, z))
				var r := space.intersect_ray(PhysicsRayQueryParameters3D.create(Vector3(x, h0 + 150.0, z), Vector3(x, h0 - 30.0, z), mask))
				if r.is_empty() or (r.normal as Vector3).y <= 0.7:
					continue
				var f: Vector3 = r.position
				for d8 in 8:
					var an := deg_to_rad(d8 * 45.0 + 22.5 * float(ix % 2))
					var dir := Vector3(cos(an), 0, sin(an))
					var hr := space.intersect_ray(PhysicsRayQueryParameters3D.create(f + Vector3(0, 1.0, 0), f + Vector3(0, 1.0, 0) + dir * 3.0, mask))
					if hr.is_empty() or absf((hr.normal as Vector3).y) >= 0.3 or not (hr.collider is StaticBody3D):
						continue
					var n: Vector3 = hr.normal
					n.y = 0.0
					n = n.normalized()
					var stp: Vector3 = (hr.position as Vector3) + n * 0.9
					var fr := space.intersect_ray(PhysicsRayQueryParameters3D.create(stp + Vector3(0, 0.5, 0), stp - Vector3(0, 2.0, 0), mask))
					if fr.is_empty() or (fr.normal as Vector3).y < 0.7:
						continue
					var qp := PhysicsShapeQueryParameters3D.new()
					qp.shape = stand
					qp.collision_mask = mask
					qp.transform = Transform3D(Basis.IDENTITY, (fr.position as Vector3) + Vector3(0, 1.0, 0))
					if not space.intersect_shape(qp, 1).is_empty():
						continue
					spots.append({"p": fr.position, "d": -n, "w": hr.position, "by": String((hr.collider as Node).name)})
					break
			ix += 1
	var m := mini(90, spots.size())
	if m < 60:
		print("LEAN: VOID only %d wall spots found round the Anvil (need 60)" % spots.size())
		game.qa_mode = false
		quit(1)
		return
	var n0: int = U.nudges
	var s0: int = U.touch_skips
	var seen: int = U.nudges
	var settle := 0
	var lean_sd := 0
	var hit := []
	for i in m:
		var s: Dictionary = spots[int(floor(float(i) * spots.size() / m))]
		var crouch := i % 3 == 2
		var d: Vector3 = s.d
		pl.global_position = (s.p as Vector3) + Vector3(0, 0.05, 0)
		pl.velocity = Vector3.ZERO
		for k in 12:
			pl.rotation.y = atan2(-d.x, -d.z)
			game.test_command = {"move": Vector2.ZERO, "lower": crouch}
			await physics_frame
		if U.nudges > seen:
			settle += U.nudges - seen
			seen = U.nudges
		for k in 120:
			pl.rotation.y = atan2(-d.x, -d.z)
			game.test_command = {"move": Vector2(0, -1), "lower": crouch}
			await physics_frame
			if U.nudges > seen:
				lean_sd += U.nudges - seen
				seen = U.nudges
				hit.append(i)
				print("LEAN setdown at %s by %s (lean %d %s, wall %s at %s)" % [str(pl.global_position.snapped(Vector3.ONE * 0.01)), str(U.last_nudge.snapped(Vector3.ONE * 0.01)), i, "crouched" if crouch else "standing", s.by, str((s.w as Vector3).snapped(Vector3.ONE * 0.1))])
	game.test_command = {}
	game.qa_mode = false
	var ts: int = U.touch_skips - s0
	var on: bool = bool(U.depth_on())
	var pass_ := lean_sd == 0 and ts > 0
	print("LEAN: %s %d leans of 2.0 s head-on (%d wall spots found, every 3rd crouched), set-downs while leaning %d (on %d walls), touch_skips %d, set-downs while standing still %d (unstick_v61 %s, unstickdepth_v68 %s, edgecaps %s)" % ["PASS" if pass_ else "FAIL", m, spots.size(), lean_sd, hit.size(), ts, settle, str(U.on()), "on" if on else "off", OS.get_environment("REACH_EDGECAPS_V68")])
	quit(0)
