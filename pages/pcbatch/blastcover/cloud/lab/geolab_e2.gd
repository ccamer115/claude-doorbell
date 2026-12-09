extends SceneTree
var game
func _initialize() -> void:
	for kv in [["REACH_CRAFTW1_V66", "on"], ["REACH_CRAFTW1_ROSTER_V66", "on"], ["REACH_CRAFTW1_WALK_V66", "on"], ["REACH_VULFIX_V66", "off"], ["REACH_VULENGINES_V66", "off"]]:
		if OS.get_environment(kv[0]) == "":
			OS.set_environment(kv[0], kv[1])
	game = load("res://tests/v68/edgecaps/e2_bare_game.gd").new()
	root.add_child(game)
	_run.call_deferred()
func ray(a: Vector3, b: Vector3, mask: int) -> String:
	var q := PhysicsRayQueryParameters3D.create(a, b, mask)
	var h: Dictionary = game.get_world_3d().direct_space_state.intersect_ray(q)
	if h.is_empty():
		return "none"
	return "%s %s n%s" % [str((h.position as Vector3).snapped(Vector3.ONE * 0.01)), (h.collider as Node).name, str((h.normal as Vector3).snapped(Vector3.ONE * 0.01))]
func _run() -> void:
	for k in 4:
		await physics_frame
	for z in [-2.5, -1.3, 0.0, 1.0, 1.5, 2.5]:
		var line := "z %.1f:" % z
		for y in [2.0, 2.6, 3.2, 3.8, 4.4, 5.0, 5.6]:
			var o := Vector3(0, y, z)
			var h: Dictionary = game.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(o, o + Vector3(6, 0, 0), 512))
			line += " y%.1f:%s" % [y, ("%.2f" % (h.position as Vector3).x) if not h.is_empty() else "-"]
		print(line)
	var o2 := Vector3(0, 4.35, -1.3)
	for t in [Vector3(2.6, 3.2, 1.5), Vector3(2.6, 3.7, 1.5), Vector3(2.6, 4.2, 1.5), Vector3(2.0, 3.2, 2.5), Vector3(3.5, 3.2, 3.5)]:
		print("doorway ray to %s: %s" % [str(t), ray(o2, t, 512)])
	quit()
