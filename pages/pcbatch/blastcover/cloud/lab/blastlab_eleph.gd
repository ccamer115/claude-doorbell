extends "res://tests/v68/edgecaps/probe_eleph_68.gd"
## BLASTCOVER lab (cloud only): the Elephant stand-in (layer 4 hull, no walk floor) + blastcover.blocked() for a few poses. Model frame (rear = -z).
const BCL := preload("res://fps/v68/blastcover/blastcover.gd")
func _ray(ss, a: Vector3, b: Vector3) -> String:
	var r: Dictionary = ss.intersect_ray(PhysicsRayQueryParameters3D.create(a, b, 4 | 512))
	return ("%s %s" % [str((r.position as Vector3).snapped(Vector3.ONE * 0.01)), (r.collider as Node).name]) if not r.is_empty() else "-"
func _run() -> void:
	ground = StaticBody3D.new()
	var gcs := CollisionShape3D.new()
	var gb := BoxShape3D.new()
	gb.size = Vector3(120, 2, 120)
	gcs.shape = gb
	gcs.position.y = -1.0
	ground.add_child(gcs)
	root.add_child(ground)
	var sv := _standin(Vector3.ZERO)
	var v: StaticBody3D = sv[0]
	TW.build(v)
	EC.vehicle_caps(v)
	await physics_frame
	await physics_frame
	var ss := root.get_world_3d().direct_space_state
	for z in [-9.0, -6.0, -3.0, 0.0, 3.0, 6.0]:
		var o := Vector3(0, 2.6, z)
		print("SCAN z %.1f: +x %s | -x %s | up %s | down %s" % [z, _ray(ss, o, o + Vector3(12, 0, 0)), _ray(ss, o, o + Vector3(-12, 0, 0)), _ray(ss, o, o + Vector3(0, 12, 0)), _ray(ss, o, o + Vector3(0, -12, 0))])
	print("SCAN rear from (0,2.6,0): %s | front: %s" % [_ray(ss, Vector3(0, 2.6, 0), Vector3(0, 2.6, -25)), _ray(ss, Vector3(0, 2.6, 0), Vector3(0, 2.6, 25))])
	var pl := CharacterBody3D.new()
	pl.collision_layer = 2
	var cs := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.35
	cap.height = 1.9
	cs.shape = cap
	cs.position.y = 0.95
	pl.add_child(cs)
	root.add_child(pl)
	OS.set_environment("REACH_BLASTCOVER_V68", "on")
	for arm in [["bay mid, blast outside +x side", Vector3(0, 1.6, 0.0), Vector3(6.5, 1.0, 0.0)], ["bay mid, blast outside -x side", Vector3(0, 1.6, 0.0), Vector3(-6.5, 1.0, 0.0)],
			["bay mid, blast overhead", Vector3(0, 1.6, 0.0), Vector3(0, 7.0, 0.0)], ["bay mid, blast behind the rear", Vector3(0, 1.6, 0.0), Vector3(0, 1.0, -14.0)],
			["bay mid, blast ahead of the front", Vector3(0, 1.6, 0.0), Vector3(0, 1.0, 14.0)], ["outside +x, blast beyond -x side", Vector3(7.5, 0.0, 0.0), Vector3(-7.5, 0.5, 0.0)],
			["outside, near miss", Vector3(9.0, 0.0, 0.0), Vector3(11.0, 0.5, 2.0)]]:
		pl.global_position = arm[1]
		await physics_frame
		var b := BCL.blocked(null, arm[2], pl, "lab")
		print("ELEPH ARM %-36s feet %s blast %s -> %s %s" % [arm[0], str(arm[1]), str(arm[2]), "BLOCKED" if b else "hurt", str(BCL.last.get("hull", []).slice(0, 2)) if b else "(ray %d clear)" % int(BCL.last.get("clear_ray", -1))])
	quit(0)
