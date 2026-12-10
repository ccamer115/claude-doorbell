## V68 GROUNDSWEEP: what of the hidden Spirit hangar still collides up in the desert (the ship is lowered Demo.DOWN, its bodies should follow).
## Prints every CollisionObject3D under the world / exterior / presentation nodes whose PHYSICS transform is not where its node is, with its
## world box from the physics side. SHIPLEFT n = how many still stand on the map. Fiction: a video game.
extends SceneTree
const Terrain := preload("res://sim/v66/desert/terrain.gd")
var demo

func _initialize() -> void:
	var doc = JSON.parse_string(FileAccess.get_file_as_string("res://data/ui/tests_menu_v59.json"))
	for r in load("res://tests/v67net/net_row.gd")._rows(doc):
		if String(r.get("id", "")) == "v66_desert_play_medium":
			for k in (r.get("env", {}) as Dictionary):
				if OS.get_environment(String(k)) == "":
					OS.set_environment(String(k), String(r.env[k]))
	root.size = Vector2i(1280, 720)
	demo = (load("res://fps/scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(demo)
	_run.call_deferred()

func _loaded() -> bool:
	var dl = root.find_child("DesLoadV66", true, false)
	if dl == null:
		return bool(demo.get("desert_v66"))
	var sc = dl.get("screen")
	return sc == null or not is_instance_valid(sc) or bool(sc.get("lifted"))

func _run() -> void:
	var t0 := Time.get_ticks_msec()
	while not _loaded() and Time.get_ticks_msec() - t0 < 240000:
		await process_frame
	load("res://tests/v66common/unpause_v66.gd").unpause(demo)
	demo.set_paused(false)
	for i in int(OS.get_environment("SL_WAIT")) if OS.get_environment("SL_WAIT") != "" else 120:
		await physics_frame
	Terrain.load_map()
	var left := 0
	var seen := 0
	var roots: Array = [demo.world, demo.exterior]
	for c in demo.get_children():
		if c.get_script() != null and String(c.get_script().resource_path).ends_with("presentation.gd"):
			roots.append(c)
	for rt in roots:
		if rt == null:
			continue
		for co in (rt as Node).find_children("*", "CollisionObject3D", true, false):
			var o := co as CollisionObject3D
			seen += 1
			var rid := o.get_rid()
			var sx: Transform3D = PhysicsServer3D.body_get_state(rid, PhysicsServer3D.BODY_STATE_TRANSFORM) if not (o is Area3D) else PhysicsServer3D.area_get_transform(rid)
			if sx.origin.distance_to(o.global_position) < 1.0:
				continue
			var bb := AABB()
			var first := true
			for i in PhysicsServer3D.body_get_shape_count(rid) if not (o is Area3D) else 0:
				var sh: RID = PhysicsServer3D.body_get_shape(rid, i)
				var st: Transform3D = PhysicsServer3D.body_get_shape_transform(rid, i)
				var dat = PhysicsServer3D.shape_get_data(sh)
				var half := Vector3.ONE
				if dat is Vector3:
					half = dat
				var box := AABB(-half, half * 2.0)
				var wb: AABB = (sx * st) * box
				bb = wb if first else bb.merge(wb)
				first = false
			var g := Terrain.height_at(bb.get_center().x, bb.get_center().z)
			left += 1
			print("SHIPLEFT %s %s layer %d node_y %.0f phys %s box %s..%s ground %.1f bottom %+.1f top %+.1f" % [o.get_class(), str(o.get_path()).replace("/root/SpiritOfFireFPS/", ""), o.collision_layer, o.global_position.y, str(sx.origin.snapped(Vector3.ONE * 0.1)), str(bb.position.snapped(Vector3.ONE * 0.1)), str(bb.end.snapped(Vector3.ONE * 0.1)), g, bb.position.y - g, bb.end.y - g])
	print("SHIPLEFT done: %d of %d ship bodies still where the ship was (not lowered with it)" % [left, seen])
	print("SHIPLEFT %s" % ("PASS" if left == 0 else "FAIL"))
	quit(0)
