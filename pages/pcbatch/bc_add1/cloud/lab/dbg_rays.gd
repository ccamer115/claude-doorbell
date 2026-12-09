extends SceneTree
## ADD1 lab debug: for one arm, every ray of blocked() and what it meets (all hits, layers 4|512).
const BC := preload("res://fps/v68/blastcover/blastcover.gd")
var game
func _initialize() -> void:
	game = load("res://tests/v68/blastcover/bc_game.gd").new()
	root.add_child(game)
	current_scene = game
	_run.call_deferred()

func _hits(space, a: Vector3, b: Vector3) -> String:
	var out := []
	var skip: Array[RID] = [game.player.get_rid()]
	for k in 12:
		var q := PhysicsRayQueryParameters3D.create(a, b, 4 | 512, skip)
		var h: Dictionary = space.intersect_ray(q)
		if h.is_empty(): break
		var co = h.collider
		var nm := "%s(l%d,s%d)" % [(co as Node).name, (co as CollisionObject3D).collision_layer, int(h.shape)]
		var sh = (co as CollisionObject3D).shape_owner_get_owner((co as CollisionObject3D).shape_find_owner(int(h.shape)))
		nm += ":" + str((sh as Node).name) + (" hull" if BC.hull_of(co) != null else "")
		out.append("%s@%s" % [nm, str((h.position as Vector3).snapped(Vector3.ONE * 0.01))])
		skip.append(h.rid)
	return ", ".join(PackedStringArray(out))

func _run() -> void:
	for i in 20: await physics_frame
	var args := OS.get_cmdline_user_args()
	var feet := str_to_var(args[0]) as Vector3
	var at := str_to_var(args[1]) as Vector3
	var SO = load("res://fps/v68/shellopen/shellopen.gd")
	if SO.on():
		SO.ramp(game.craft, true, null)
	game.player.global_position = feet
	for i in 3: await physics_frame
	var space: PhysicsDirectSpaceState3D = game.player.get_world_3d().direct_space_state
	var b := BC.blocked(game, at, game.player, "dbg")
	print("DBG blocked %s last %s" % [str(b), str(BC.last)])
	var pts := BC.samples(game.player, at)
	var ups := [at, at + Vector3(0, 1, 0)]
	for j in 2:
		for i in pts.size():
			print("DBG ray p%d->b%d fwd: %s" % [i, j, _hits(space, pts[i], ups[j])])
			print("DBG ray p%d->b%d rev: %s" % [i, j, _hits(space, ups[j], pts[i])])
	quit(0)
