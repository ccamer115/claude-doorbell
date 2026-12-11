extends "res://tests/v68beetleslow/probe_beetleslow.gd"
## V68 BEETLEFIX gauge (beetlefix_v68). Same boot as the BEETLEGUN/BEETLESLOW probes (the desert's parked Titan Beetle, stand-in AI crew); run with --gate=player
## (the base probe's health clamp is off for that gate; this file replaces its body). The crew's target is the PLAYER on foot, --dist (default 120 m) ahead.
## Player damage is read per frame (health drop, then health put back to 100) so nothing dies.
##   W (20 s): a 12 x 12 m, 0.6 m thick wall (one ConcavePolygonShape3D, backface on, layer 1: the Anvil wall chunks' build) 1.5 m in front of him. Lines:
##     BF-WALL      player damage behind the wall = 0 (V68: the splash came through) and the Beetle's sight check says "held" (survival fire gate)
##   O (20 s): wall gone, he stands in the open. Lines:
##     BF-OPEN      he takes damage (the guns still work) and the sight check says "clear"
##     BF-SHIELD    every Beetle hit went through the shield door (calls 1+); when the feel director is live the shield took some of it
##   S (24 s): he strafes at 6 m/s (triangle +-24 m). Lines:
##     BF-SWEEP     the beam's line never turns faster than 0.055 rad/s (beam_sweep_rps 0.05; V68: snaps inside 0.2 rad of the aim), strafing damage <= 60
##     BF-BOLT      main bolt fire-to-contact min >= 3.4 s at ~120 m (30 m/s: 4 s; beetleslow alone 60 m/s: 2 s)
## Reds: REACH_BEETLEFIX_V68=off (WALL, SHIELD, SWEEP, BOLT FAIL), REACH_BEETLEFIX_CONTROL=nosplashlos (WALL FAIL), noshield (SHIELD FAIL), nosweep (SWEEP FAIL), nosight (WALL FAIL: the sight check says clear).
## Test code only. Fiction: a video game.

const Fix := preload("res://fps/v68/beetlefix/beetlefix.gd")
const FeelBus := preload("res://fps/v64/feel/feel_bus.gd")


func _gate_player() -> void:
	if dist_m == 220.0:
		dist_m = 120.0
	print("BF setup: beetlefix %s beetleslow %s (env '%s', control '%s'), feel director live %s" % [Fix.on(), Slow.on(), OS.get_environment("REACH_BEETLEFIX_V68"), Fix.control(), FeelBus.live()])
	var beetle := _beetle()
	if beetle == null:
		_check("BF-SETUP", false, "no parked scarab")
		return
	var pl: Node3D = game.player
	var fwd := -beetle.global_basis.z
	fwd.y = 0.0
	fwd = fwd.normalized()
	var right := fwd.cross(Vector3.UP)
	var base := beetle.global_position + fwd * dist_m
	base.y = Terrain.height_at(base.x, base.z) + 1.0
	var crew = load("res://tests/v67s4_beetlegun/crew_stub.gd").new()
	crew.name = "BFCrewStub"
	crew.target = pl
	game.add_child(crew)
	beetle.set("crew_v58", crew)
	beetle.set("occupied", true)
	beetle.set("was_occ", true)
	beetle.set("role", "driver")
	# the wall: a box's 12 faces in one concave shape (as anvil_layout's merged chunks)
	var wc := base - fwd * 1.5 + Vector3(0, 4.0, 0)
	var hx := right * 6.0
	var hy := Vector3(0, 8.0, 0)
	var hz := fwd * 0.3
	var c := []
	for sx in [-1, 1]:
		for sy in [-1, 1]:
			for sz in [-1, 1]:
				c.append(wc + hx * sx + hy * sy + hz * sz)
	var quads := [[0, 1, 3, 2], [4, 6, 7, 5], [0, 4, 5, 1], [2, 3, 7, 6], [0, 2, 6, 4], [1, 5, 7, 3]]
	var faces := PackedVector3Array()
	for q in quads:
		faces.append_array([c[q[0]], c[q[1]], c[q[2]], c[q[0]], c[q[2]], c[q[3]]])
	var sh := ConcavePolygonShape3D.new()
	sh.backface_collision = true
	sh.set_faces(faces)
	var wall := StaticBody3D.new()
	wall.name = "BFWall"
	wall.collision_layer = 1
	wall.collision_mask = 0
	var cs := CollisionShape3D.new()
	cs.shape = sh
	wall.add_child(cs)
	game.add_child(wall)
	pl.global_position = base
	pl.velocity = Vector3.ZERO
	var st_: Dictionary = BG.stats
	var dmg := {"W": 0.0, "O": 0.0, "S": 0.0}
	var sight := {"W": [0, 0], "O": [0, 0]}
	var sweep_max := 0.0
	var prev_dir := Vector3.ZERO
	var nW := 20 * 60
	var nO := 20 * 60
	var nS := 24 * 60
	var fi0 := int(Fix.stats.shield_calls)
	for i in nW + nO + nS:
		var ph := "W" if i < nW else ("O" if i < nW + nO else "S")
		if i == nW:
			wall.queue_free()
		var p := base
		if ph == "S":
			var tb := float(i - nW - nO) / 60.0
			var tri := fmod(tb * 6.0, 96.0)
			p = base + right * (tri - 24.0 if tri < 48.0 else 72.0 - tri)
			p.y = Terrain.height_at(p.x, p.z) + 1.0
		pl.global_position = p
		pl.velocity = Vector3.ZERO
		game.vitals.health = 100.0
		await physics_frame
		var h := float(game.vitals.health)
		if h < 100.0:
			dmg[ph] = float(dmg[ph]) + (100.0 - h)
		if ph != "S" and i % 30 == 0 and i > 60:
			var see := bool(Fix.sees(beetle, p + Vector3(0, 1.2, 0), true)) if Fix.on() else true
			sight[ph][0 if see else 1] = int(sight[ph][0 if see else 1]) + 1
		var s: Dictionary = BG.st(beetle)
		if ph == "S" and not s.is_empty() and String(s.bstate) == "beam" and float(s.on_s) > 0.05:
			var d: Vector3 = ((s.end as Vector3) - ((s.muzzle as Node3D).global_position if s.muzzle != null else (s.barrel as Node3D).global_position)).normalized()
			if prev_dir != Vector3.ZERO:
				sweep_max = maxf(sweep_max, prev_dir.angle_to(d) * 60.0)
			prev_dir = d
		else:
			prev_dir = Vector3.ZERO
		if i % 300 == 0:
			print("BF t %.0f %s: dmg %s main %d/%d sec %d/%d beam %d/%d; fix %s" % [float(i) / 60.0, ph, str(dmg), int(st_.main_shots), int(st_.main_hits), int(st_.sec_shots), int(st_.sec_hits), int(st_.beam_fires), int(st_.beam_hits), str(Fix.stats)])
	var on := Fix.on()
	_check("BF-WALL", float(dmg.W) == 0.0 and (not on or (int(sight.W[1]) > 0 and int(sight.W[0]) == 0)), "damage behind the wall %.1f (bar 0); sight checks clear/held %d/%d" % [float(dmg.W), int(sight.W[0]), int(sight.W[1])])
	_check("BF-OPEN", float(dmg.O) > 0.0 and int(sight.O[1]) == 0, "damage in the open %.1f (must be 1+); sight checks clear/held %d/%d" % [float(dmg.O), int(sight.O[0]), int(sight.O[1])])
	var calls := int(Fix.stats.shield_calls) - fi0
	_check("BF-SHIELD", calls > 0 and (not FeelBus.live() or float(Fix.stats.shield_out) < float(Fix.stats.shield_in)), "shield door calls %d, in %.1f, after the shield %.1f (director live %s)" % [calls, float(Fix.stats.shield_in), float(Fix.stats.shield_out), FeelBus.live()])
	_check("BF-SWEEP", sweep_max > 0.0 and sweep_max <= 0.055 and float(dmg.S) <= 60.0, "beam line max turn %.3f rad/s (bar 0.055), damage while strafing %.1f (bar 60)" % [sweep_max, float(dmg.S)])
	var mf := float(Slow.stats.main_flight_min) if int(Slow.stats.main_contacts) > 0 else -1.0
	_check("BF-BOLT", mf >= 3.4, "main bolt fire-to-contact min %.2f s over %d contacts (bar 3.4 at %.0f m)" % [mf, int(Slow.stats.main_contacts), dist_m])


func _finish() -> void:
	print("BF table:")
	for ln in lines:
		print("  " + ln)
	print("BF-STATS %s" % str(BG.stats))
	print("BF-FIX %s" % str(Fix.stats))
	var red := not Fix.on() or OS.get_environment("REACH_BEETLEFIX_CONTROL") != ""
	print("BF-GAUGE: %s (%d)%s" % ["PASS" if fails == 0 else "FAIL", fails, (" RED OK" if fails > 0 else " RED MISSED") if red else ""])
	quit(0 if fails == 0 else 1)
