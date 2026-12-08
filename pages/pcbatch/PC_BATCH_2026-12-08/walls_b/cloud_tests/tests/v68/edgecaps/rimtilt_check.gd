extends SceneTree
## EDGECAPS_V68 walls: the game's own edge pose (walline.gd _build_edge: RimParkV67.wall_tilt on Terrain.height_at) for the 4 edges of the dumped wall set,
## to check tools/walls_rim.py's re-pose. Rim forced by rim.gd override (gauge use). Arg: rim=on|off (off = the red: the base rule). Fiction: a video game.
const Terrain := preload("res://sim/v66/desert/terrain.gd")
const RimPark := preload("res://fps/v67/desertrim/rimpark.gd")
const Rim := preload("res://sim/v67/desertrim/rim.gd")
func _initialize() -> void:
	var on := true
	for a in OS.get_cmdline_user_args():
		if a == "rim=off": on = false
	Rim.override["desertrim_v67"] = on
	Terrain.load_map()
	var p := Vector2(-284.0, 304.0)
	var verts := [p]
	for d in [0.0, 60.0, 0.0, 300.0]:
		p = p + Vector2(cos(deg_to_rad(d)), sin(deg_to_rad(d))) * 18.0
		verts.append(p)
	for i in 4:
		var a: Vector2 = verts[i]
		var b: Vector2 = verts[i + 1]
		var mid := (a + b) * 0.5
		var deg := rad_to_deg((b - a).angle())
		var tw: Array = RimPark.wall_tilt(Basis(Vector3.UP, -deg_to_rad(deg)), a, b, Terrain.height_at(a.x, a.y), Terrain.height_at(b.x, b.y), Terrain.height_at(mid.x, mid.y))
		var bs: Basis = tw[0]
		print("RIMTILT rim=%s Edge%d y %.4f basis x %s y %s z %s" % ["on" if on else "off", i, float(tw[1]), str(bs.x), str(bs.y), str(bs.z)])
	quit()
