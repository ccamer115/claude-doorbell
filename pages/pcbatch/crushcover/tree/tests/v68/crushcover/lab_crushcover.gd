extends SceneTree
## CRUSHCOVER_V68 cloud lab (Claude2, 9 Dec 2026). Fiction: a video game. A parked Trebuchet E2 built from its own collision file (the 31 shell parts on
## layer 4 with a WalkFloorV66 child holding the 71 walk pieces on layer 512, ramp down, as fps/v66/craftw1/aboard.gd builds it), sand on layer 1,
## a player capsule (r 0.35, 1.9 m) and a crashing craft (a box body on layer 4) whose crush box (mgr.gd: local box + 0.3 m) holds the player's feet.
## Each arm asks crushcover.gd spared() exactly as the mgr.gd hook line does. 34e walks 324 / 340 are the PC's two deaths (E2 frame positions).
## Fix 05:02Z (Claude1): only drawn hull counts. The E2 stand-in carries actor_id "vulture" and the REAL shellopen.gd (+ADD1, copied in) cuts its shell
## to the drawn opening (ramp down) as aboard.gd's hook does; arm "ramp" says down/up/none (none = shellopen off: the walk-in shell is not counted).
## Reds: REACH_CRUSHCOVER_CONTROL=walk512 (the walk floor counted, the rejected first cut) must FAIL the ramp-foot arm; and the walk324 shield removed.
const CC := preload("res://fps/v68/crushcover/crushcover.gd")
const SO := preload("res://fps/v68/shellopen/shellopen.gd")
var e2: StaticBody3D

func _initialize() -> void:
	_run.call_deferred()

func _convex(pts: Array) -> ConvexPolygonShape3D:
	var pv := PackedVector3Array()
	for p in pts: pv.append(Vector3(p[0], p[1], p[2]))
	var s := ConvexPolygonShape3D.new()
	s.points = pv
	return s

func _build_e2(xf: Transform3D, ramp := "down") -> void:
	var d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(OS.get_environment("CRUSH_E2_JSON") if OS.get_environment("CRUSH_E2_JSON") != "" else "res://assets/v66/ffx02/trebuchet_e2/trebuchet_e2-collision.json"))
	e2 = StaticBody3D.new()
	e2.set_script(load("res://tests/v68/crushcover/e2_stand.gd"))
	e2.name = "Vulture"
	e2.collision_layer = 4
	root.add_child(e2)
	e2.global_transform = xf
	for p in d.parts:
		var cs := CollisionShape3D.new()
		cs.shape = _convex(p)
		e2.add_child(cs)
	var w := StaticBody3D.new()
	w.name = "WalkFloorV66"
	w.collision_layer = 512
	e2.add_child(w)
	for p in d.walk:
		var cs := CollisionShape3D.new()
		cs.shape = _convex(p)
		w.add_child(cs)
	OS.set_environment("REACH_SHELLOPEN_V68", "off" if ramp == "none" else "on")
	if ramp != "none":
		SO.ramp(e2, ramp == "down")

func _run() -> void:
	var ground := StaticBody3D.new()
	ground.collision_layer = 1
	var gs := CollisionShape3D.new()
	var bs := BoxShape3D.new()
	bs.size = Vector3(2000, 1, 2000)
	gs.shape = bs
	gs.position = Vector3(0, -0.5, 0)
	ground.add_child(gs)
	root.add_child(ground)
	var pl := CharacterBody3D.new()
	pl.name = "Player"
	pl.collision_layer = 2
	var pc := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.35
	cap.height = 1.9
	pc.shape = cap
	pc.position = Vector3(0, 0.95, 0)
	pl.add_child(pc)
	root.add_child(pl)
	var craft := StaticBody3D.new()
	craft.name = "CrashingCraft"
	craft.collision_layer = 4
	var cc := CollisionShape3D.new()
	var cb := BoxShape3D.new()
	cc.shape = cb
	craft.add_child(cc)
	root.add_child(craft)
	# [name, E2 transform, player (E2 frame), craft centre (E2 frame), craft size, expected with the switch on: spared?, E2 ramp: down|up|none (none = shellopen off)]
	var y45 := Transform3D(Basis(Vector3.UP, deg_to_rad(45.0)), Vector3(100, 0, 50))
	var arms := [
		["walk324 bay floor by the cockpit stair (PC death)", Transform3D.IDENTITY, Vector3(-1.1, 4.0, -9.94), Vector3(0, 8.5, -9), Vector3(16, 9, 18), true, "down"],
		["walk340 cockpit door (PC death)", Transform3D.IDENTITY, Vector3(-0.32, 5.2, -11.93), Vector3(0, 8.5, -9), Vector3(16, 9, 18), true, "down"],
		["mid bay under the roof", Transform3D.IDENTITY, Vector3(0.0, 4.0, -6.5), Vector3(0, 8.5, -6), Vector3(16, 9, 14), true, "down"],
		["walk324, E2 yawed 45 deg and moved", y45, Vector3(-1.1, 4.0, -9.94), Vector3(0, 8.5, -9), Vector3(16, 9, 18), true, "down"],
		["walk324, ramp up (whole closed shell)", Transform3D.IDENTITY, Vector3(-1.1, 4.0, -9.94), Vector3(0, 8.5, -9), Vector3(16, 9, 18), true, "up"],
		["on the ramp under the drawn tail, craft on the tail", Transform3D.IDENTITY, Vector3(0.0, 1.2, 5.0), Vector3(0, 6.0, 9), Vector3(16, 12, 12), true, "down"],
		["on the ramp, craft down low behind the ramp mouth", Transform3D.IDENTITY, Vector3(0.0, 1.2, 5.0), Vector3(0, 2.0, 16), Vector3(16, 6, 30), false, "down"],
		["bay at the ramp top, craft down low behind the open ramp", Transform3D.IDENTITY, Vector3(0.0, 4.0, -2.5), Vector3(0, 2.0, 14), Vector3(16, 6, 34), false, "down"],
		["sand behind the tail, under the craft", Transform3D.IDENTITY, Vector3(0.0, 0.0, 18.5), Vector3(0, 3.0, 18.5), Vector3(12, 8, 6), false, "down"],
		["sand beside the E2, under the craft", Transform3D.IDENTITY, Vector3(9.0, 0.0, 14.0), Vector3(9, 3.0, 14), Vector3(12, 8, 12), false, "down"],
		["walk324, shellopen off (uncut shell not counted: crushed as before)", Transform3D.IDENTITY, Vector3(-1.1, 4.0, -9.94), Vector3(0, 8.5, -9), Vector3(16, 9, 18), false, "none"],
		["sand under a walk-only plate (layer 512 alone, nothing drawn)", Transform3D.IDENTITY, Vector3(30.0, 0.0, 30.0), Vector3(30, 3.5, 30), Vector3(12, 8, 12), false, "down"],
	]
	# the walk-only plate: a layer-4 owner with NO shapes and a WalkFloorV66 child holding one 8 x 0.3 x 8 m slab 3 m over the sand at (30, 30)
	var prop := StaticBody3D.new()
	prop.name = "WalkOnlyProp"
	prop.collision_layer = 4
	root.add_child(prop)
	var pw := StaticBody3D.new()
	pw.name = "WalkFloorV66"
	pw.collision_layer = 512
	prop.add_child(pw)
	var ps := CollisionShape3D.new()
	var pb := BoxShape3D.new()
	pb.size = Vector3(8, 0.3, 8)
	ps.shape = pb
	ps.position = Vector3(30, 3.0, 30)
	pw.add_child(ps)
	var fails := 0
	var red512 := 0
	for a in arms:
		if e2 != null:
			e2.queue_free()
			await physics_frame
		_build_e2(a[1], a[6])
		var xf: Transform3D = a[1]
		pl.global_position = xf * (a[2] as Vector3)
		cb.size = a[4]
		craft.global_transform = Transform3D(xf.basis, xf * (a[3] as Vector3))
		for k in 3:
			await physics_frame
		var box := AABB(-(a[4] as Vector3) * 0.5, a[4]).grow(0.3)   # mgr.gd: the craft's local box + 0.3 m
		var inside := box.has_point(craft.global_transform.affine_inverse() * pl.global_position)
		var res := {}
		for sw in ["on", "off"]:
			OS.set_environment("REACH_CRUSHCOVER_V68", sw)
			res[sw] = CC.spared(null, craft, box, pl)
		var hull: Array = CC.last.get("hull", [])
		var lon: Dictionary = CC.last.duplicate()
		OS.set_environment("REACH_CRUSHCOVER_V68", "on")
		OS.set_environment("REACH_CRUSHCOVER_CONTROL", "walk512")
		var r512 := CC.spared(null, craft, box, pl)
		OS.set_environment("REACH_CRUSHCOVER_CONTROL", "")
		var want: bool = a[5]
		var ok: bool = inside and res.on == want and res.off == false
		if not ok: fails += 1
		if r512 != want: red512 += 1
		print("CRUSHCOVER-LAB %s: %s (feet in the crush box %s; switch on: %s, want %s; switch off: %s; red walk512: %s; rays %s)" % [a[0], "PASS" if ok else "FAIL", str(inside),
			"spared" if res.on else "crushed", "spared" if want else "crushed", "spared" if res.off else "crushed", ("spared" if r512 else "crushed") + ("" if r512 == want else " = FAIL"), JSON.stringify(hull.slice(0, 3))])
		if not ok: print("   switch on: ", lon)
	print("CRUSHCOVER-LAB red walk512 (walk floor 512 counted as hull, the rejected first cut): %d arm(s) fail (the lab %s)" % [red512, "FAILS as it must" if red512 > 0 else "did not bite"])
	if red512 == 0: fails += 1
	# red 2: with the switch on, the E2's drawn hull (its layer-4 shell) taken away -> the PC death at walk324 is crushed again
	OS.set_environment("REACH_CRUSHCOVER_V68", "on")
	e2.queue_free()
	await physics_frame
	_build_e2(Transform3D.IDENTITY, "down")
	e2.collision_layer = 0
	pl.global_position = Vector3(-1.1, 4.0, -9.94)
	cb.size = Vector3(16, 9, 18)
	craft.global_transform = Transform3D(Basis.IDENTITY, Vector3(0, 8.5, -9))
	for k in 3:
		await physics_frame
	var r := CC.spared(null, craft, AABB(-Vector3(16, 9, 18) * 0.5, Vector3(16, 9, 18)).grow(0.3), pl)
	print("CRUSHCOVER-LAB red (E2 drawn shell taken off, walk324): %s (the lab %s)" % ["crushed" if not r else "spared", "FAILS as it must" if not r else "did not bite"])
	if r: fails += 1
	print("CRUSHCOVER-LAB: %s (%d of %d arms + 2 reds failed); shellopen %s; stats %s" % ["PASS" if fails == 0 else "FAIL", fails, arms.size(), JSON.stringify(SO.stats), JSON.stringify(CC.stats)])
	quit(0 if fails == 0 else 1)
