extends SceneTree
## stills of the greybox: godot --path . --script res://tests/v68/mammoth/shots.gd -- out=<dir> views=<json file>
## each view: {name, eye, at, fov, [pose: travel|down|fold_mid], [lift], [turret], [show: vis|walk|outer], [box: [w,h,l,x,y,z,yaw]], [amb], [lamp], [lights: on|off|nocull]}
## GB2: poses are set directly (no motion), so the same views render the round it replaces (dir=<old asset dir>) for now-vs-new pairs.
## A view with "measure": true also prints its mean brightness (the lights on/off check).
const W = preload("res://tests/v68/mammoth/gb_world.gd")
const CAT := {"floor": Color(0.36, 0.52, 0.72), "wall": Color(0.78, 0.70, 0.55), "shell": Color(0.62, 0.62, 0.64), "ceil": Color(0.45, 0.45, 0.5), "stair": Color(0.95, 0.55, 0.15), "rail": Color(0.95, 0.82, 0.2),
	"furn": Color(0.55, 0.40, 0.30), "gun": Color(0.30, 0.32, 0.36), "gear": Color(0.32, 0.30, 0.28), "outer": Color(0.30, 0.62, 0.86)}
func _initialize() -> void:
	_run.call_deferred()
func _col_scene(m, file: String, prefix: String) -> Node3D:
	var holder := Node3D.new()
	var sc: Node = W.MG._glb(String(W.args().get("dir", W.MG.DIR)) + file)
	var L := []
	W.MG._meshes(sc, L)
	var mats := {}
	for mi in L:
		var nm := String(mi.name)
		var cat := nm.get_slice("__", 1) if prefix == "WALK_" else "outer"
		if not mats.has(cat):
			var sm := StandardMaterial3D.new()
			sm.albedo_color = CAT.get(cat, Color(0.6, 0.6, 0.6))
			sm.roughness = 0.9
			mats[cat] = sm
		var k := MeshInstance3D.new()
		k.mesh = mi.mesh
		k.material_override = mats[cat]
		k.set_meta("body", m.piece_body(nm))
		holder.add_child(k)
	sc.free()
	return holder
## put every moving part in a named pose at once (works on this round's model and the one it replaces)
func _pose(m, p: String) -> void:
	m.set_physics_process(false)
	m.set_process(false)
	for nm in m.value.keys():
		var P: Dictionary = m.meta.bodies[nm].poses
		var want := ""
		if nm.begins_with("RAMP_") or nm.begins_with("SQUAD_STAIR"):
			if p == "travel": want = "travel" if P.has("travel") else "stowed"
			elif p == "fold_mid":
				want = "level" if P.has("level") else "down"
				if String(nm).ends_with("_C"): want = "travel"
			else: want = "down"
		if want != "" and P.has(want): m.value[nm] = float(P[want])
		if p == "fold_mid" and String(nm).ends_with("_B") and P.has("travel"): m.value[nm] = float(P["travel"]) * 0.5
	m._place()

func _run() -> void:
	var a := W.args()
	W.ground(root); W.light(root, 0.5)
	var env: Environment = null
	var sun: DirectionalLight3D = null
	for c in root.get_children():
		if c is WorldEnvironment: env = c.environment
		if c is DirectionalLight3D: sun = c
	var m = W.mammoth(root)
	if m == null:
		print("SHOTS: no Mammoth"); quit(1); return
	var walk := _col_scene(m, "Mammoth_GB_WALK.glb", "WALK_")
	var outer := _col_scene(m, "Mammoth_GB_COLLISION.glb", "COLLISION_")
	root.add_child(walk); root.add_child(outer)
	var cam := Camera3D.new()
	cam.far = 900.0
	root.add_child(cam)
	cam.current = true
	var lamp := OmniLight3D.new()
	lamp.omni_range = 16.0
	lamp.light_energy = 0.0
	cam.add_child(lamp)
	var box := MeshInstance3D.new()
	var bm := BoxMesh.new()
	box.mesh = bm
	var bmat := StandardMaterial3D.new()
	bmat.albedo_color = Color(0.2, 0.75, 1.0, 0.45)
	bmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	box.material_override = bmat
	root.add_child(box)
	var views = JSON.parse_string(FileAccess.open(a["views"], FileAccess.READ).get_as_text())
	for v in views:
		_pose(m, String(v.get("pose", "down")))
		var lm := String(v.get("lights", "on"))
		for l in m.lights:
			if not (l as Light3D).has_meta("mask"): (l as Light3D).set_meta("mask", (l as Light3D).light_cull_mask)
			(l as Light3D).light_cull_mask = 0 if lm == "nocull" else int((l as Light3D).get_meta("mask"))
		m.light_on = lm != "off"
		var show := String(v.get("show", "vis"))
		for b in m.bodies.values():
			for c in (b as Node).get_children():
				if c is MeshInstance3D: c.visible = show == "vis"
		for holder in [walk, outer]:
			holder.visible = (holder == walk and show == "walk") or (holder == outer and show == "outer")
			if holder.visible:
				for k in holder.get_children(): (k as Node3D).global_transform = (m.bodies[k.get_meta("body")] as Node3D).global_transform
		box.visible = v.has("box")
		if v.has("box"):
			var bx: Array = v.box
			bm.size = Vector3(bx[0], bx[1], bx[2])
			box.transform = Transform3D(Basis(Vector3.UP, deg_to_rad(float(bx[6]))), Vector3(bx[3], float(bx[4]) + float(bx[1]) / 2.0, bx[5]))
		env.ambient_light_energy = float(v.get("amb", 0.5))
		sun.light_energy = float(v.get("sun", 1.15))
		lamp.light_energy = float(v.get("lamp", 0.0))
		cam.near = float(v.get("near", 0.1))
		cam.fov = float(v.get("fov", 50))
		cam.global_position = Vector3(v.eye[0], v.eye[1], v.eye[2])
		cam.look_at(Vector3(v.at[0], v.at[1], v.at[2]), Vector3.UP)
		var lit: int = m.pick_lights(cam.global_position, true) if not m.lights.is_empty() else 0      # GB3: instant (a still is not a walk; no 0.3 s fade)
		for i in 4: await process_frame
		await RenderingServer.frame_post_draw
		var img := root.get_texture().get_image()
		img.save_png(String(a["out"]).path_join(String(v.name) + ".png"))
		if v.get("measure", false):
			var sm := 0.0
			var n := 0
			for y in range(0, img.get_height(), 4):
				for x in range(0, img.get_width(), 4):
					var c := img.get_pixel(x, y)
					sm += 0.2126 * c.r + 0.7152 * c.g + 0.0722 * c.b
					n += 1
			print("MEASURE ", v.name, " mean ", snappedf(sm / n, 0.0001), " lights_on ", lit)
		print("DRAWS ", v.name, " ", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME), " objects ", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_OBJECTS_IN_FRAME))
		print("SHOT ", v.name)
	quit(0)
