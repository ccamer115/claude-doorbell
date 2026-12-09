extends Node3D
## SHOTTRI_V68 (SHELLOPEN ADD2b, Claude2, 9 Dec 2026): the child of a craft that carries its shot-only body (a physics-server body, no node of its
## own; fps/v68/shottri/shottri.gd). It puts the body in the craft's world, moves it on every transform change of the craft (flushed in the same tick
## as the craft's own body), takes it out while the craft is hidden (a downed craft: crash mgr hides it and clears its layer) and frees it with the
## craft. Fiction: a video game.
var body := RID()
var craft_rid := RID()
var shape_rids: Array[RID] = []
var live := true   # false: the lab's TODAY measure took the body out (shottri.gd set_live)


func _init() -> void:
	name = "ShotTriV68"
	set_notify_transform(true)


func _in_space() -> bool:
	return live and is_inside_tree() and is_visible_in_tree()


func sync() -> void:
	if not body.is_valid():
		return
	PhysicsServer3D.body_set_space(body, get_world_3d().space if _in_space() else RID())
	if _in_space():
		PhysicsServer3D.body_set_state(body, PhysicsServer3D.BODY_STATE_TRANSFORM, global_transform.orthonormalized())


func _notification(what: int) -> void:
	if what == NOTIFICATION_ENTER_WORLD or what == NOTIFICATION_VISIBILITY_CHANGED:
		sync()
	elif what == NOTIFICATION_EXIT_WORLD:
		if body.is_valid():
			PhysicsServer3D.body_set_space(body, RID())
	elif what == NOTIFICATION_TRANSFORM_CHANGED:
		if body.is_valid() and _in_space():
			PhysicsServer3D.body_set_state(body, PhysicsServer3D.BODY_STATE_TRANSFORM, global_transform.orthonormalized())
	elif what == NOTIFICATION_PREDELETE:
		load("res://fps/v68/shottri/shottri.gd").forget(craft_rid)
		if body.is_valid():
			PhysicsServer3D.free_rid(body)
		for s in shape_rids:
			PhysicsServer3D.free_rid(s)
		body = RID()
		shape_rids.clear()
