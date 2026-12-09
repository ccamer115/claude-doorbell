extends SceneTree
## lab only (E2WEDGE): drop a body near the console lip and push; count unstick set-downs and where
const U := preload("res://fps/v61/veh/unstick.gd")
var game
func _initialize() -> void:
	game = load("res://tests/v68/edgecaps/e2_bare_game.gd").new()
	root.add_child(game)
	for i in 10: await physics_frame
	var pl: CharacterBody3D = game.player
	var roll := float(OS.get_environment("LAB_ROLL")) if OS.get_environment("LAB_ROLL") != "" else 0.0
	var pitch := float(OS.get_environment("LAB_PITCH")) if OS.get_environment("LAB_PITCH") != "" else 0.0
	game.craft.global_transform = Transform3D(Basis.from_euler(Vector3(deg_to_rad(pitch), 0, deg_to_rad(roll))), Vector3(0, 0.5, 0))
	for i in 3: await physics_frame
	var C: Node3D = game.craft
	var tot := 0
	var hits := {}
	var starts := []
	var mode := OS.get_environment("LAB_SET")
	for sx in [0.3, 0.45, 0.6, 0.75, 0.9, 1.05]:
		for sz in [-9.6, -10.0, -10.4, -10.7]:
			for hd in [247.5, 270.0, 292.5, 315.0, 337.5, 0.0]:
				for low in [true, false]:
					starts.append([Vector3(sx, 6.2, sz), hd, low])
	for s in starts:
		var p: Vector3 = s[0]
		var hd: float = deg_to_rad(float(s[1]))
		var dir := Vector3(cos(hd), 0, sin(hd))
		var space := pl.get_world_3d().direct_space_state
		var pw := C.to_global(p)
		var rq := PhysicsRayQueryParameters3D.create(pw, pw + Vector3.DOWN * 3.0, 512)
		var r := space.intersect_ray(rq)
		if r.is_empty(): continue
		pl.global_position = r.position + Vector3.UP * 0.02
		pl.velocity = Vector3.ZERO
		var dw := C.global_basis * dir
		pl.rotation.y = atan2(-dw.x, -dw.z)
		game.test_command = {"move": Vector2(0, -1), "lower": s[2]}
		var n0 := U.nudges
		for t in 150:
			await physics_frame
			if U.nudges != n0:
				var pre: Vector3 = C.to_local(pl.global_position - U.last_nudge)
				var key := "%s low %s from %s hd %.1f" % [str(pre.snapped(Vector3.ONE*0.05)), str(s[2]), str(p.snapped(Vector3.ONE*0.01)), float(s[1])]
				hits[key] = int(hits.get(key, 0)) + 1
				n0 = U.nudges
				tot += 1
		game.test_command = {}
	print("PERCH roll %.1f pitch %.1f set %s:" % [roll, pitch, mode] + " %d set-downs over %d walks" % [tot, starts.size()])
	if false: print("PERCH set %s: %d set-downs over %d walks" % [mode, tot, starts.size()])
	var ks := hits.keys(); ks.sort()
	for k in ks.slice(0, 40): print("PERCH pre-pop ", k, " x", hits[k])
	quit()
