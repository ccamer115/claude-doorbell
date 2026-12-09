extends SceneTree
## SHELLOPEN ADD2b perf row (Claude2, 9 Dec 2026; Claude1 07:17Z: "perf row: ray cost + physics frame with 3 parked E2s, before/after"). Test code only.
## Fiction: a video game. Bare mode: tests/v68/edgecaps/e2_bare_game.gd's parked E2 stand-in + 2 more beside it (x -40 and +40), each set up by the REAL
## craftw1 loader attach() (aboard.gd setup: shellopen's set-up line builds the shell and the shot body as in the game). Phase 1 (ticks 120-719): the player walks a
## 9 m circle round the first craft's ramp (move_and_slide on the shell): the physics frame. Phase 2 (ticks 840-1439): the same walk + 300 rounds a tick (the director's
## hitscan: one ray, MASK_SHOT 39 | VehFix.shot_mask(), exclude list through VehFix.shot_exclusions() when this tree has it) from a ring of shooters
## 30-60 m out at random points on the 3 crafts (same seed every run). Printed: the frame (wall time a tick, us, mean and p95: headless with
## --fixed-fps 60 the ticks run back to back, so this is the physics step + the walk + process), the rounds' cost per ray (us, timed around intersect_ray incl. the exclude list), hits on a craft, the craft's convex
## shapes on and its shot body. Ramp state: arg ramp=down (default) or up. The same run with REACH_SHELLOPEN_CONTROL=add1 (ADD1 shell), shottri off
## (ADD2 shell), shottri on (ADD2b), REACH_SHELLOPEN_V68=off (today): compare the lines; cloud numbers are indicative, the PC row is the official one.
const L := preload("res://fps/v66/craftw1/loader.gd")
const SO := preload("res://fps/v68/shellopen/shellopen.gd")
var game
var crafts := []
var a := {}


func _initialize() -> void:
	for x in OS.get_cmdline_user_args():
		var kv := x.split("=", true, 1)
		if kv.size() == 2:
			a[kv[0]] = kv[1]
	for kv in [["REACH_CRAFTW1_V66", "on"], ["REACH_CRAFTW1_ROSTER_V66", "on"], ["REACH_CRAFTW1_WALK_V66", "on"], ["REACH_VULFIX_V66", "off"], ["REACH_VULENGINES_V66", "off"]]:
		if OS.get_environment(kv[0]) == "":
			OS.set_environment(kv[0], kv[1])
	game = load("res://tests/v68/edgecaps/e2_bare_game.gd").new()
	root.add_child(game)
	create_timer(600.0).timeout.connect(func(): print("PERFSHOT68: FAIL watchdog"); quit(3))
	_run.call_deferred()


func _run() -> void:
	for k in 2:
		await physics_frame
	crafts = [game.craft]
	for x in [-40.0, 40.0]:
		var c = load("res://tests/v68/edgecaps/e2_fakecraft.gd").new()
		c.name = "VultureStandIn%d" % int(x)
		game.add_child(c)
		c.global_transform = Transform3D(Basis.IDENTITY, Vector3(x, 0, 0))
		c.build(L.collision("vulture"))
		L.attach(c)
		crafts.append(c)
	var down := String(a.get("ramp", "down")) != "up"
	for c in crafts:
		SO.ramp(c, down, null)
	for k in 4:
		await physics_frame
	var VF = load("res://fps/v58/vehfix_v58.gd")
	var has_ex := FileAccess.get_file_as_string("res://fps/v58/vehfix_v58.gd").contains("static func shot_exclusions(")
	var mask: int = 1 | 2 | 4 | 32 | int(VF.shot_mask())
	var rng := RandomNumberGenerator.new()
	rng.seed = 6812
	var ss: PhysicsDirectSpaceState3D = game.get_world_3d().direct_space_state
	var conv := 0
	for c in (crafts[0] as Node).find_children("*", "CollisionShape3D", false, false):
		if not (c as CollisionShape3D).disabled:
			conv += 1
	var tri = (crafts[0] as Object).get_meta("shottri_v68") if (crafts[0] as Object).has_meta("shottri_v68") else null
	var phys := []
	var wall := []
	var ray_us := 0
	var ex_us := 0
	var rays := 0
	var hits := 0
	var t_last := Time.get_ticks_usec()
	for k in 1440:   # ticks 0-719: the walk alone (physics frame); 720-1439: the walk + 300 rounds a tick (ray cost)
		var ang := k * 0.05
		game.player.rotation.y = -ang
		game.test_command = {"move": Vector2(0.0, -1.0)}
		if k >= 720:
			for r in 300:
				var c: Node3D = crafts[r % 3]
				var b := rng.randf() * TAU
				var o: Vector3 = c.global_position + Vector3(cos(b), 0.0, sin(b)) * rng.randf_range(30.0, 60.0) + Vector3(0, rng.randf_range(1.0, 15.0), 0)
				var tg: Vector3 = c.global_position + Vector3(rng.randf_range(-6.0, 6.0), rng.randf_range(1.0, 8.0), rng.randf_range(-16.0, 16.0))
				var t0 := Time.get_ticks_usec()
				var ex: Array[RID] = []
				if has_ex:
					ex.assign(VF.shot_exclusions([game.player.get_rid()]))
				else:
					ex = [game.player.get_rid()]
				var t1 := Time.get_ticks_usec()
				var h := ss.intersect_ray(PhysicsRayQueryParameters3D.create(o, o + (tg - o).normalized() * 200.0, mask, ex))
				if k >= 840:
					ex_us += t1 - t0
					ray_us += Time.get_ticks_usec() - t1
					rays += 1
					if not h.is_empty() and h.collider in crafts:
						hits += 1
		await physics_frame
		var now := Time.get_ticks_usec()
		if k >= 120 and k < 720:
			phys.append(float(now - t_last))   # the whole tick (headless, --fixed-fps 60: ticks run back to back; the physics step + the walk + process)
			wall.append(now - t_last)
		t_last = now
	phys.sort()
	var pm := 0.0
	for v in phys:
		pm += v
	pm /= maxf(1.0, phys.size())
	var wm := 0.0
	for v in wall:
		wm += v
	wm /= maxf(1.0, wall.size())
	var cfg := "today" if not SO.on() else ("add1" if OS.get_environment("REACH_SHELLOPEN_CONTROL").to_lower() == "add1" else ("add2b" if tri is Dictionary else "add2"))
	print("PERFSHOT68 %s ramp %s: frame %.0f us mean, %.0f us p95 (600 ticks, the walk alone, wall time a tick); rounds: ray %.2f us + exclude list %.2f us = %.2f us a round (%d rounds, %d on a craft); per craft: %d convex shapes on, shot body %s; 3 crafts, exclude list %s" % [
		cfg, "down" if down else "up", pm, float(phys[int(phys.size() * 0.95)]) if phys.size() > 0 else 0.0, float(ray_us) / maxf(1.0, rays), float(ex_us) / maxf(1.0, rays), float(ray_us + ex_us) / maxf(1.0, rays), rays, hits, conv,
		("%d shapes, %d triangles" % [(tri.names as Array).size(), int(tri.tris_down) if down else int(tri.tris_up)]) if tri is Dictionary else "none", "VehFix.shot_exclusions" if has_ex else "the player only"])
	quit(0)
