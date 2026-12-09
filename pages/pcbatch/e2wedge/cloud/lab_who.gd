extends SceneTree
## lab only: what does a capsule overlap at the PC set-down poses
var game
func _initialize() -> void:
	game = load("res://tests/v68/edgecaps/e2_bare_game.gd").new()
	root.add_child(game)
	for i in 10: await physics_frame
	var craft = game.craft
	for ch in craft.find_children("*", "CollisionObject3D", true, false): print("BODY ", ch.get_path(), " L", ch.collision_layer, " n", ch.get_child_count())
	print("WB ", craft.find_children("*", "", true, false).size())
	var space: PhysicsDirectSpaceState3D = game.player.get_world_3d().direct_space_state
	var poses := [Vector3(1.243,5.170,-10.644),Vector3(1.061,5.010,-10.647),Vector3(1.244,5.150,-10.768),Vector3(-0.874,5.170,-10.964),Vector3(1.154,5.150,-10.788),Vector3(1.071,4.990,-10.617),Vector3(-0.257,5.180,-10.614),Vector3(-0.156,5.190,-10.778),Vector3(1.147,5.100,-10.665)]
	for h in [1.15]:
		for r in [0.35]:
			for p in poses:
				var cap := CapsuleShape3D.new(); cap.radius = r; cap.height = h
				var q := PhysicsShapeQueryParameters3D.new()
				q.shape = cap
				q.transform = Transform3D(craft.global_basis, craft.to_global(p) + craft.global_basis.y * (h / 2.0))
				q.collision_mask = 1 | 4 | 512
				q.exclude = [game.player.get_rid(), craft.get_rid()]
				var hits := space.intersect_shape(q, 16)
				var names := []
				for hh in hits:
					var co = hh.collider
					var sid: int = hh.shape
					var owner_id = co.shape_find_owner(sid) if co is CollisionObject3D else -1
					var on = co.shape_owner_get_owner(owner_id) if owner_id >= 0 else null
					var sh = co.shape_owner_get_shape(owner_id, 0) if owner_id >= 0 else null
					var ab := ""
					if sh is ConvexPolygonShape3D:
						var mn := Vector3(1e9,1e9,1e9); var mx := -mn
						for v in (sh as ConvexPolygonShape3D).points:
							mn = mn.min(v); mx = mx.max(v)
						ab = "%s..%s" % [str(mn.snapped(Vector3.ONE*0.01)), str(mx.snapped(Vector3.ONE*0.01))]
					else:
						ab = str(sh)
					names.append("%s/%s L%d %s" % [co.name, String(on.name) if on != null else "?", co.collision_layer, ab])
				print("WHO h %.2f r %.2f at %s: %s" % [h, r, str(p), str(names)])
	quit()
