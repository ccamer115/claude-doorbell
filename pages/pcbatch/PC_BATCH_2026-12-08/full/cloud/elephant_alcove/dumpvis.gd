extends SceneTree
## EDGECAPS_V68: dump the Elephant's DRAWN mesh triangles in a box (model frame) for the ramp-side alcove check. Fiction: a video game.
## godot --headless --script dumpvis.gd -- glb=<path> out=<json> box=x0,x1,y0,y1,z0,z1
func _initialize() -> void:
	var a := {}
	for s in OS.get_cmdline_user_args():
		var kv := s.split("=", true, 1)
		if kv.size() == 2: a[kv[0]] = kv[1]
	var doc := GLTFDocument.new()
	var st := GLTFState.new()
	var err := doc.append_from_file(String(a["glb"]), st)
	if err != OK:
		print("ERR ", err); quit(); return
	var sc: Node = doc.generate_scene(st)
	root.add_child(sc)
	var b := String(a["box"]).split_floats(",")
	var out := []
	var bb := AABB()
	var first := true
	var cls := {}
	for nn in sc.find_children("*", "", true, false): cls[nn.get_class()] = int(cls.get(nn.get_class(), 0)) + 1
	print("VIS classes ", cls)
	for ap in sc.find_children("*", "AnimationPlayer", true, false): print("VIS anims ", (ap as AnimationPlayer).get_animation_list())
	for mi in sc.find_children("*", "ImporterMeshInstance3D", true, false):
		var im = mi.get("mesh")
		if im == null: continue
		var m: ArrayMesh = (im as ImporterMesh).get_mesh()
		var xf := Transform3D()
		var c: Node = mi
		while c != null and c is Node3D:
			xf = (c as Node3D).transform * xf
			c = c.get_parent()
		for si in m.get_surface_count():
			var arr := m.surface_get_arrays(si)
			var vs: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
			var ix = arr[Mesh.ARRAY_INDEX]
			var n := (ix as PackedInt32Array).size() if ix != null else vs.size()
			var t := 0
			while t + 2 < n:
				var p := []
				var inb := false
				for k in 3:
					var vi: int = (ix as PackedInt32Array)[t + k] if ix != null else t + k
					var w: Vector3 = xf * vs[vi]
					if first: bb = AABB(w, Vector3.ZERO); first = false
					else: bb = bb.expand(w)
					p.append([snappedf(w.x, 0.0001), snappedf(w.y, 0.0001), snappedf(w.z, 0.0001)])
					if absf(w.x) >= b[0] and absf(w.x) <= b[1] and w.y >= b[2] and w.y <= b[3] and w.z >= b[4] and w.z <= b[5]: inb = true
				if inb: out.append({"n": String(mi.name), "t": p})
				t += 3
	print("VIS bbox ", bb, " tris in box ", out.size())
	var f := FileAccess.open(String(a["out"]), FileAccess.WRITE)
	f.store_string(JSON.stringify(out))
	f.close()
	quit()
