## V61 VEH-FIX (unstick_v61, HUNT-A1 card B2; data/v61/veh.json, env REACH_UNSTICK_V61=off). Everything here is fiction (a video game).
## The hunter's body froze on r7 at two spots with W held: velocity pushing, position identical for 28 s, a jump moved it 0.00 m. Probe (tools/fix_veh/probe_frozen.gd, logs/probe_frozen.txt): at the first
## spot the body's capsule overlaps the hangar's collision by about 3 cm (a solid block's corner: free to the +x and +z sides, solid to -x and -z), and a real W in three of four headings moves 0.00 m (the
## fourth, away from the block, moves freely). Godot's move_and_slide does not always recover from a capsule resting inside a concave surface: the body is pinned. (The exit from the Warthog was not the
## cause: the freeze is 60 m from where the body leaves the vehicle, and Recovery.exit_pose already tests the body's shape before placing it.)
## Fix, for the player whatever put him there: when the keys push (input held) and the body has not moved for STUCK_FRAMES, and its capsule overlaps something, he is set down on the nearest free spot
## (a ring search 0.05-0.6 m, 16 headings), velocity cleared. A body that merely leans on a wall (no overlap) is never touched, so walls stay walls.
## V68 UNSTICKDEPTH (unstickdepth_v68, data/v61/veh.json, env REACH_UNSTICKDEPTH_V68=off; Claude2 EDGECAPS_V68 95d, Claude1 review 6234244703):
## Godot leaves a capsule that pushes into a wall or a low edge overlapping it by under 5 mm, so the margin-0 test above read "leaning on a wall" as
## "inside it" and set the player down 5 cm (cloud lab: a standing player walking straight into a plain wall; on a 30-38 deg slope, any wall; at the
## #95 rear bay those 5 cm hops carried standing players in under the low hull). With the switch on, "inside" means overlapping by more than
## TOUCH (5 mm): the test uses the capsule shrunk by TOUCH (radius - TOUCH, height - 2 TOUCH). HUNT-A1's pinned body (about 3 cm inside the
## hangar block, deeper than TOUCH) is still caught. The ring search for a free spot is unchanged. Sensor: touch_skips = pinned-looking stops that were only touches.
extends RefCounted

const L := preload("res://fps/v61/veh/loader.gd")
const STUCK_FRAMES := 20
const TOUCH := 0.005   ## V68 UNSTICKDEPTH: an overlap at most this deep is a touch, not "inside"

## gauge control only: behave as the switch off
static var control_off := false
static var nudges := 0                 ## sensor: how many times a body was set down clear
static var last_nudge := Vector3.ZERO  ## sensor: the last move (metres)
static var touch_skips := 0            ## sensor (V68 UNSTICKDEPTH): stops that overlapped only by a touch (<= TOUCH), left alone
static var depth_control_off := false  ## gauge control only (V68 UNSTICKDEPTH): behave as unstickdepth_v68 off (V61's margin-0 test)


static func on() -> bool:
	return L.flag("unstick_v61") and not control_off


## V68 UNSTICKDEPTH: a touch (overlap <= TOUCH) is not "inside". Off = V61 as it was (margin-0 test with the full capsule).
static func depth_on() -> bool:
	return L.flag("unstickdepth_v68") and not depth_control_off


## Called by the infantry controller after move_and_slide: `moved` is the horizontal metres this tick, `wanted` the metres the keys asked for.
static func tick(body: CharacterBody3D, input_len: float, moved: float, wanted: float) -> void:
	if not on() or not body.active:
		return
	var n: int = int(body.get_meta("unstick_n_v61", 0))
	if input_len > 0.1 and wanted > 0.0 and moved < wanted * 0.25 and body.is_on_floor():
		n += 1
	else:
		n = 0
	body.set_meta("unstick_n_v61", n)
	if n < STUCK_FRAMES:
		return
	body.set_meta("unstick_n_v61", 0)
	var space := body.get_world_3d().direct_space_state
	var cap: CollisionShape3D = body.capsule
	var here := Transform3D(cap.global_transform.basis, cap.global_position)
	if _free(space, body, cap.shape, here):
		return   # leaning on a wall, not inside one: a wall stays a wall
	if depth_on() and cap.shape is CapsuleShape3D:   # V68 UNSTICKDEPTH: only a touch (<= TOUCH deep) is leaning, not inside
		var core := CapsuleShape3D.new()
		core.radius = maxf(0.01, (cap.shape as CapsuleShape3D).radius - TOUCH)
		core.height = maxf(core.radius * 2.0, (cap.shape as CapsuleShape3D).height - 2.0 * TOUCH)
		if _free(space, body, core, here):
			touch_skips += 1
			return
	var now := Time.get_ticks_msec()
	var again: bool = now - int(body.get_meta("unstick_t_v61", -100000)) < 1500   # pushed back into the same spot within 1.5 s: step out further this time
	body.set_meta("unstick_t_v61", now)
	for r in ([0.2, 0.3, 0.4, 0.5, 0.6] if again else [0.05, 0.1, 0.15, 0.2, 0.3, 0.4, 0.5, 0.6]):
		for k in 16:
			var a := float(k) * TAU / 16.0
			var off := Vector3(cos(a), 0.0, sin(a)) * float(r)
			if _free(space, body, cap.shape, Transform3D(here.basis, here.origin + off)):
				body.global_position += off
				body.velocity = Vector3.ZERO
				nudges += 1
				last_nudge = off
				return


static func _free(space: PhysicsDirectSpaceState3D, body: CollisionObject3D, shape: Shape3D, pose: Transform3D) -> bool:
	var q := PhysicsShapeQueryParameters3D.new()
	q.shape = shape
	q.transform = pose
	q.collision_mask = body.collision_mask
	q.exclude = [body.get_rid()]
	q.margin = 0.0
	return space.intersect_shape(q, 1).is_empty()
