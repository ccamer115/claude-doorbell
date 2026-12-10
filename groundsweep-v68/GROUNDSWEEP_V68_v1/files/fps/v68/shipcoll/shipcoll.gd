## V68 SHIPCOLL (switch shipcoll_v68, data/v68/shipcoll/). Costa 10 Dec (V68_2): invisible walls / "climbing an invisible rock" on the desert.
## Cause (GROUNDSWEEP + SHIPLEFT probes, 10 Dec): desert_game_node._hide_ship() hides the Spirit's hangar and lowers it Demo.DOWN (6,000 m), but 42 of
## its 169 bodies, the r7 door leaves (AnimatableBody3D, layer 257, LIGHTDOOR), never told the physics server: their collision stayed where the hangar
## was, laid over the desert round Anvil and east of it. 7 of them stand on the sand as thin 4-8 m walls (x 461 and x 1114-1219, z -49..49),
## 33 hang 5-135 m up (flyers hit them), 2 are under the sand.
## On: right after _hide_ship and every 2 s after (desert_game_node's rock tick), every collision body under the hidden hangar, its exterior and
## the presentation node gets its physics transform set to where its node is (lowered with the ship). Nothing is deleted or switched off, so the
## ship's own systems (nav stamps, door links) still read them. Off = as before. Env REACH_SHIPCOLL_V68=on|off wins. Fiction: a video game.
extends RefCounted

const PATH := "res://data/v68/shipcoll/shipcoll.json"
static var _on := -1
static var stats := {"moved": 0, "checked": 0, "passes": 0, "off": 0}
static var _bodies: Array = []


static func on() -> bool:
	if _on < 0:
		var env := OS.get_environment("REACH_SHIPCOLL_V68").strip_edges().to_lower()
		if env in ["on", "1", "true"]:
			_on = 1
		elif env in ["off", "0", "false"]:
			_on = 0
		else:
			var f := FileAccess.open(PATH, FileAccess.READ)
			var d = JSON.parse_string(f.get_as_text()) if f != null else null
			_on = 1 if d is Dictionary and bool(((d as Dictionary).get("flags", {}) as Dictionary).get("shipcoll_v68", false)) else 0
	return _on == 1


## The hidden roots: the same nodes _hide_ship lowers.
static func _roots(game: Node) -> Array:
	var out: Array = []
	for n in [game.get("world"), game.get("exterior")]:
		if n is Node3D:
			out.append(n)
	for c in game.get_children():
		if c.get_script() != null and String(c.get_script().resource_path).ends_with("presentation.gd"):
			out.append(c)
	return out


## Every collision body under the hidden roots whose physics transform is not its node's gets its node's. Returns how many were moved.
static func sync(game: Node) -> int:
	if not on() or game == null:
		return 0
	stats.passes += 1
	if _bodies.is_empty() or stats.passes % 15 == 0:   # re-list every 30 s (doors can be rebuilt)
		_bodies.clear()
		for rt in _roots(game):
			for co in (rt as Node).find_children("*", "CollisionObject3D", true, false):
				if not (co is Area3D):
					_bodies.append(co)
	var moved := 0
	for co in _bodies:
		if not is_instance_valid(co) or not (co as Node).is_inside_tree():
			continue
		var o := co as CollisionObject3D
		var rid := o.get_rid()
		var sx: Transform3D = PhysicsServer3D.body_get_state(rid, PhysicsServer3D.BODY_STATE_TRANSFORM)
		stats.checked += 1
		if sx.origin.distance_to(o.global_position) > 1.0 or not sx.basis.is_equal_approx(o.global_transform.basis):
			var tries := int(o.get_meta("shipcoll_v68_tries", 0)) + 1
			o.set_meta("shipcoll_v68_tries", tries)
			if tries >= 3:
				# still where the ship was after two moves (a kinematic door leaf the server never re-places): take it off every layer while
				# the ship is hidden; the node keeps its shapes, nothing is freed
				if o.collision_layer != 0 or o.collision_mask != 0:
					o.set_meta("shipcoll_v68_layers", Vector2i(o.collision_layer, o.collision_mask))
					o.collision_layer = 0
					o.collision_mask = 0
					stats.off += 1
					print("SHIPCOLL: %s would not move down; collision off while the ship is hidden" % str(o.get_path()))
				continue
			# a kinematic body (the r7 door leaves are AnimatableBody3D) only takes a new transform on its next step: make it static for the
			# write (applied at once), then give it its mode back
			var mode := PhysicsServer3D.body_get_mode(rid)
			PhysicsServer3D.body_set_mode(rid, PhysicsServer3D.BODY_MODE_STATIC)
			PhysicsServer3D.body_set_state(rid, PhysicsServer3D.BODY_STATE_TRANSFORM, o.global_transform)
			PhysicsServer3D.body_set_mode(rid, mode)
			moved += 1
	stats.moved += moved
	if moved > 0:
		print("SHIPCOLL: %d hangar bodies moved down with the hidden ship (pass %d)" % [moved, int(stats.passes)])
	return moved
