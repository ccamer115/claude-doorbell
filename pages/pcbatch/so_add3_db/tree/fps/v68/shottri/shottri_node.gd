extends Node3D
## SHOTTRI_V68 (SHELLOPEN ADD2b, Claude2, 9 Dec 2026): the child of a craft that carries its shot-only body (a physics-server body, no node of its
## own; fps/v68/shottri/shottri.gd). It puts the body in the craft's world, moves it on every transform change of the craft (flushed in the same tick
## as the craft's own body), takes it out while the craft is hidden (a downed craft: crash mgr hides it and clears its layer) and frees it with the
## craft. Fiction: a video game.
## ADD3 (the D77 Pelican): follow = the model's moving groups; every physics tick, AFTER every other node's tick (process_physics_priority 1000: the
## clip node and dropmode pose the model first), each group whose node (or a group above it) moved gets its shapes' transforms set again (the product
## of the local transforms from the craft's child down: exact, no drift as the craft flies). Nothing is set while nothing moves.
var body := RID()
var craft_rid := RID()
var shape_rids: Array[RID] = []
var live := true   # false: the lab's TODAY measure took the body out (shottri.gd set_live)
var follow: Array = []   # ADD3: [{node, chain (craft child .. node), shapes (body shape indices), last (node's local transform), up (group above or -1),
						 #  mid (the still nodes between that group, or the craft, and this node), top (the chain above mid, for a group with no group above)}]
var follow_sx := Transform3D.IDENTITY
var moved_last := 0      # shape transforms set in the last physics tick


func _init() -> void:
	name = "ShotTriV68"
	set_notify_transform(true)
	process_physics_priority = 1000


func _ready() -> void:
	set_physics_process(not follow.is_empty())   # the E2 (no moving groups) has no tick here


func _physics_process(_dt: float) -> void:
	if follow.is_empty() or not body.is_valid():
		return
	var n := follow.size()
	var dirty := PackedByteArray()
	dirty.resize(n)
	var any := false
	for i in n:
		var f: Dictionary = follow[i]
		var t: Transform3D = (f.node as Node3D).transform
		if t != f.last:
			f.last = t
			dirty[i] = 1
			any = true
	moved_last = 0
	if not any:
		return
	var t0 := Time.get_ticks_usec()
	var rel: Array = []   # each group's transform in the body frame, this tick (parents come first: shottri.gd orders groups so)
	rel.resize(n)
	for i in n:
		var f: Dictionary = follow[i]
		var u := int(f.up)
		var d := dirty[i] == 1 or (u >= 0 and dirty[u] == 1)
		if d:
			dirty[i] = 1   # its children follow it
			if u >= 0 and rel[u] == null:
				rel[u] = _base(follow[u].chain)
			var x: Transform3D = (rel[u] if u >= 0 else _base(f.top)) * (f.mid as Transform3D) * (f.node as Node3D).transform
			rel[i] = x
			for si in f.shapes:
				PhysicsServer3D.body_set_shape_transform(body, int(si), x)
			moved_last += (f.shapes as Array).size()
	var ST = load("res://fps/v68/shottri/shottri.gd")
	ST.stats.moved = int(ST.stats.moved) + moved_last
	ST.stats.moved_ticks = int(ST.stats.moved_ticks) + 1
	ST.stats.moved_max = maxi(int(ST.stats.moved_max), moved_last)
	ST.stats.follow_us = int(ST.stats.get("follow_us", 0)) + Time.get_ticks_usec() - t0


## the product of local transforms down a node chain, in the body frame
func _base(chain: Array) -> Transform3D:
	var x := follow_sx
	for c in chain:
		x = x * (c as Node3D).transform
	return x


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
