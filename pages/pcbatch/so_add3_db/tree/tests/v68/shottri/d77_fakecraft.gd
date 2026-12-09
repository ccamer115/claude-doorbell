extends CharacterBody3D
## SHELLOPEN ADD3 lab stand-in for the D77 Pelican (Claude2, 9 Dec 2026). Fiction: a video game. What shottri.gd reads of a dropship controller:
## actor_id "pelican", parts (the 40 convex hitbox pieces of assets/v66/crash/pelican77-collision.json as setup_imported builds them, layer 4,
## shape index = file order) and model (pelican77_fps.tscn, the D77 glb turned to the game frame). The probe poses the model itself (vehsweep's
## clip node does it in the game: MODE_TO_FLIGHT / GEAR_DEPLOY clips at a blend, RAMP_REAR turned about its own X).
var actor_id := "pelican"
var parts: Array[CollisionShape3D] = []
var model: Node3D = null
var zones: Array = []


func setup(col_path: String, scn: String) -> void:
	var d = JSON.parse_string(FileAccess.get_file_as_string(col_path))
	collision_layer = 4
	collision_mask = 0
	zones = d.zones
	for pts in d.parts:
		var v := PackedVector3Array()
		for q in pts:
			v.append(Vector3(float(q[0]), float(q[1]), float(q[2])))
		var sh := ConvexPolygonShape3D.new()
		sh.points = v
		var c := CollisionShape3D.new()
		c.shape = sh
		add_child(c)
		parts.append(c)
	model = (load(scn) as PackedScene).instantiate()
	add_child(model)
