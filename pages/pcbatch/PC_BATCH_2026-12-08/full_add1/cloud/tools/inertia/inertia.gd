extends SceneTree
## ADD1: the Elephant's inertia (auto from its 64 convex collider pieces; mass 90,000 kg, centre of mass custom (0, 1.2, 0) as vehicle_v58 sets it)
## with the aft jamb pieces as built and as clipped at 2.30. Lab body = the collision glb's pieces in the glTF frame (the vehicle turns them PI about y).
func _initialize() -> void:
	_run.call_deferred()

func _rb(clip: bool) -> RigidBody3D:
	var lab = JSON.parse_string(FileAccess.get_file_as_string("res://lab_model.json"))
	var g = JSON.parse_string(FileAccess.get_file_as_string("res://add1_geom.json"))
	var b := RigidBody3D.new()
	b.mass = 90000.0
	b.center_of_mass_mode = RigidBody3D.CENTER_OF_MASS_MODE_CUSTOM
	b.center_of_mass = Vector3(0, 1.2, 0)
	b.gravity_scale = 0.0
	var n := 0
	for i in (lab.shapes as Array).size():
		var s: Dictionary = lab.shapes[i]
		if String(s.get("type", "")) != "convex" or int(s.get("layer", 0)) != 4:
			continue
		var a: Array = s.points
		if clip and (i == 3 or i == 4):
			var q: Array = g["+x" if i == 3 else "-x"].points
			a = []
			for p in q:
				a.append_array(p)
		var pts := PackedVector3Array()
		for k in a.size() / 3:
			pts.append(Vector3(a[k * 3], a[k * 3 + 1], a[k * 3 + 2]))
		var cs := CollisionShape3D.new()
		var cv := ConvexPolygonShape3D.new()
		cv.points = pts
		cs.shape = cv
		b.add_child(cs)
		n += 1
	root.add_child(b)
	b.set_meta("n", n)
	return b

func _run() -> void:
	print("INERTIA engine %s" % ProjectSettings.get_setting("physics/3d/physics_engine"))
	var out := []
	for clip in [false, true]:
		var b := _rb(clip)
		for k in 3:
			await physics_frame
		var st := PhysicsServer3D.body_get_direct_state(b.get_rid())
		var ii: Basis = st.inverse_inertia_tensor if st else Basis()
		var inv: Vector3 = st.inverse_inertia if st else Vector3.ZERO
		var I := Vector3(1.0 / inv.x if inv.x != 0 else 0, 1.0 / inv.y if inv.y != 0 else 0, 1.0 / inv.z if inv.z != 0 else 0)
		print("INERTIA %s: pieces %d, principal inertia %s kg m2, centre of mass %s" % ["clipped" if clip else "as built", b.get_meta("n"), str(I), str(st.center_of_mass_local if st else Vector3.ZERO)])
		out.append(I)
		b.queue_free()
		await physics_frame
	var d: Vector3 = (out[1] - out[0])
	print("INERTIA change: %+.3f %% / %+.3f %% / %+.3f %% (x / y / z)" % [100.0 * d.x / out[0].x, 100.0 * d.y / out[0].y, 100.0 * d.z / out[0].z])
	quit()
