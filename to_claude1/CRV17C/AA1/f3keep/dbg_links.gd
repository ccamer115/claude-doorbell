extends SceneTree
func _init() -> void:
	var NW = load("res://tests/v70navcheck/nav_walk.gd")
	var nav = NW.NavDir.new()
	nav.dir = OS.get_environment("NAV_DIR")
	nav.build_all()
	var c = nav.cls["scarab"]
	var ND = load("res://fps/v66/desert/nav_desert.gd")
	var a := Vector3(0, 0, -2000); var g := Vector3(0, 0, -300)
	var ia: int = ND._nearest_open(c, ND.cidx(c, a.x, a.z), 24, -1)
	var la: int = ND.label(c, ia)
	var ib: int = ND._nearest_open(c, ND.cidx(c, g.x, g.z), 8, la)
	var sa = ND._sec(c, ia); var sb = ND._sec(c, ib)
	var sl: Dictionary = nav._sector_links(c, ia, sa); var gl: Dictionary = nav._sector_links(c, ib, sb)
	print("DBG ia ", ia, " lab ", la, " sec ", sa, " links ", sl.size(), " | ib ", ib, " lab ", ND.label(c, ib), " sec ", sb, " links ", gl.size())
	var path = nav._graph_path(c, ia, ib)
	print("DBG graph path len ", path.size(), " expanded ", nav.stats.nodes_expanded)
	quit()
