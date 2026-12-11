## UNSTICKEXC (E2WEDGE thread, 10 Dec 2026). Fiction: a video game. Test code only, bare (headless, any machine, under a minute).
## A player aboard the parked E2 stand-in (tests/v68/edgecaps/e2_bare_game.gd: the REAL aboard.gd gives him the collision exception with the craft's
## solid outer shell, layer 4) stands on the walk floor where the PC's e2s1 set-downs were (craft frame). fps/v61/veh/unstick.gd's own overlap test
## (_free) is asked about that pose. The body touches nothing it really collides with there (checked with the exceptions skipped), but it is inside
## the shell. unstickexc_v68 on: _free says clear at every pose (PASS). Off (the red, REACH_UNSTICKEXC_V68=off): _free says "inside" -> FAIL.
## Lines: UNSTICKEXC68 POSE ..., UNSTICKEXC68: PASS|FAIL ...; exit 0 / 1.
##   REACH_CRAFTW1_V66=on REACH_CRAFTW1_ROSTER_V66=on REACH_CRAFTW1_WALK_V66=on REACH_EDGECAPS_V68=on REACH_UNSTICKEXC_V68=on|off \
##   godot --headless --path <tree> --script res://tests/v68/edgecaps/unstickexc_68.gd
extends SceneTree
const U := preload("res://fps/v61/veh/unstick.gd")
const POSES := [Vector3(0.55, 5.2, -11.25), Vector3(-0.55, 5.2, -11.25), Vector3(0.0, 4.0, -6.5)]


func _initialize() -> void:
	var game = load("res://tests/v68/edgecaps/e2_bare_game.gd").new()
	root.add_child(game)
	for i in 5: await physics_frame
	var pl: CharacterBody3D = game.player
	var craft: Node3D = game.craft
	var cs: CollisionShape3D = game.cs
	var space := pl.get_world_3d().direct_space_state
	pl.global_position = craft.to_global(Vector3(0.0, 4.05, -6.5))   # walk-in warm-up: aboard.gd needs a few frames on the floor
	for i in 30: await physics_frame
	var bad := 0
	var n := 0
	for low in [true, false]:
		var h := 1.15 if low else 1.9
		(cs.shape as CapsuleShape3D).height = h
		cs.position.y = h / 2.0
		for p in POSES:
			var r := space.intersect_ray(PhysicsRayQueryParameters3D.create(craft.to_global(p + Vector3.UP * 0.8), craft.to_global(p + Vector3.DOWN * 1.0), 512))
			if r.is_empty():
				continue
			pl.global_position = r.position + Vector3.UP * 0.01
			for i in 12: await physics_frame   # aboard.gd sets the exception
			var aboard: bool = pl.get_collision_exceptions().has(craft)
			var here := Transform3D(cs.global_transform.basis, cs.global_position)
			var clear_real := true   # against what the body really collides with
			var q := PhysicsShapeQueryParameters3D.new()
			var sc := CapsuleShape3D.new()
			sc.radius = (cs.shape as CapsuleShape3D).radius - 0.005
			sc.height = h - 0.01
			q.shape = sc
			q.transform = here
			q.collision_mask = pl.collision_mask
			var ex: Array[RID] = [pl.get_rid()]
			for o in pl.get_collision_exceptions(): ex.append((o as CollisionObject3D).get_rid())
			q.exclude = ex
			clear_real = space.intersect_shape(q, 1).is_empty()
			var free: bool = U._free(space, pl, sc, here)
			n += 1
			if not free or not aboard or not clear_real: bad += 1   # a pose not aboard or really blocked is a bad gate, not a pass
			print("UNSTICKEXC68 POSE %s %s: aboard %s, clear of what it collides with %s, unstick _free %s" % [str(p), "crouched" if low else "standing", str(aboard), str(clear_real), str(free)])
	var ok := bad == 0 and n > 0
	print("UNSTICKEXC68: %s (unstickexc_v68 %s) %d of %d poses read 'inside' by unstick" % ["PASS" if ok else "FAIL", "on" if U.exc_on() else "off", bad, n])
	quit(0 if ok else 1)
