## Soldier hit box (rebuild Step 6a, S2 soldier drawing and hits). Fiction: a video game; "hits" are hit points in a simulation.
## A plain Node3D, not a physics body: same name (Hit_<part>), same place and size as the old layer-32 AnimatableBody3D box, same metas
## (m02_soldier, part, surface). Shots find it through soldier_hits.gd, which casts the world first and then tests these boxes.
## get_rid() hands out a stable id so shooters can still put a soldier's own boxes in a ray's exclude list (it is not a physics object).
extends Node3D

var half := Vector3(0.1, 0.1, 0.1)   ## half the box size, in this node's own frame (the box is centred on the node)
var collision_layer := 32             ## 0 = not hittable (a dead soldier's boxes); same meaning as the old body's layer
var fill := false                     ## V70 HITFILL: an extra box (hitfill_v70); a shot takes it only when it finds no standard box
var _rid := RID()


func get_rid() -> RID:
	if not _rid.is_valid():
		_rid = rid_from_int64(rid_allocate_id())
	return _rid
