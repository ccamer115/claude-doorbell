extends SceneTree
## EDGECAPS_V68 95d lab: a standing (or crouched) player capsule walks up a floor of slope `deg` into a low overhang whose sharp lower edge stands
## e metres above the floor at the edge. Which e block the capsule CLEANLY (stalled with no overlap: the game's unstick_v61 never fires) and
## which pinch it (stalled AND overlapping)? Floor and overhang are trimeshes (as the cap and the drawn hull are). Fiction (a video game).
##   godot --headless --fixed-fps 60 --path . --script res://tests/v68/edgecaps/pinchlab.gd -- [h=1.9] [v=4.5] [degs=0,20,30,38] [e0=1.2] [e1=2.1] [de=0.05]
##       [yaw=0,45] [under=flat|parallel] [ovh=1.0] [kind=trimesh|convex]
## under=flat: the overhang's underside is level (the floor keeps rising under it); parallel: the underside follows the floor (a low tunnel).
const PT = preload("res://tests/v68/edgecaps/ptick.gd")

func _initialize() -> void:
	_run.call_deferred()

func _args() -> Dictionary:
	var d := {}
	for a in OS.get_cmdline_user_args():
		var kv := String(a).split("=", true, 1)
		d[kv[0]] = kv[1] if kv.size() > 1 else "1"
	return d

func _quad(f: PackedVector3Array, a: Vector3, b: Vector3, c: Vector3, d: Vector3) -> void:
	for v in [a, b, c, a, c, d]: f.append(v)

var KIND := "trimesh"
func _body(root: Node, faces: PackedVector3Array) -> StaticBody3D:
	var sb := StaticBody3D.new()
	sb.collision_layer = 1
	var sh: Shape3D
	if KIND == "convex":   # the same solid as one convex hull (a floor quad gets a 0.3 m slab under it)
		var pts := PackedVector3Array()
		for q in faces:
			pts.append(q)
		if faces.size() == 6:
			for q in faces: pts.append(q - Vector3(0, 0.3, 0))
		var cv := ConvexPolygonShape3D.new()
		cv.points = pts
		sh = cv
	else:
		var cc := ConcavePolygonShape3D.new()
		cc.set_faces(faces)
		cc.backface_collision = true
		sh = cc
	var ow := sb.create_shape_owner(sb)
	sb.shape_owner_add_shape(ow, sh)
	root.add_child(sb)
	return sb

func _run() -> void:
	var a := _args()
	var h := float(a.get("h", "1.9"))
	var v := float(a.get("v", "4.5"))
	var under := String(a.get("under", "flat"))
	KIND = String(a.get("kind", "trimesh"))
	var ovh := float(a.get("ovh", "1.0"))
	var degs: Array = []
	for t in String(a.get("degs", "0,20,30,38")).split(","): degs.append(float(t))
	var yaws: Array = []
	for t in String(a.get("yaw", "0,45")).split(","): yaws.append(float(t))
	var rows := []
	for deg in degs:
		var line := "LAB %s h %.2f %-8s deg %2d:" % [KIND, h, under, int(deg)]
		for yaw in yaws:
			var e := float(a.get("e0", "1.2"))
			while e <= float(a.get("e1", "2.1")) + 1e-6:
				var tn := tan(deg_to_rad(float(deg)))
				var fl := PackedVector3Array()   # floor y = tn * z, x -6..6, z -6..6
				_quad(fl, Vector3(-6, -6 * tn, -6), Vector3(6, -6 * tn, -6), Vector3(6, 6 * tn, 6), Vector3(-6, 6 * tn, 6))
				var oc := PackedVector3Array()   # the overhang: x -6..6, z 0..ovh, underside e above the floor at z 0, top 3 m higher
				var y0 := e
				var y1 := e if under == "flat" else e + tn * ovh
				var top := e + 3.0
				_quad(oc, Vector3(-6, y0, 0), Vector3(6, y0, 0), Vector3(6, top, 0), Vector3(-6, top, 0))          # near face (upright)
				_quad(oc, Vector3(-6, y0, 0), Vector3(-6, y1, ovh), Vector3(6, y1, ovh), Vector3(6, y0, 0))        # underside
				_quad(oc, Vector3(-6, y1, ovh), Vector3(-6, top, ovh), Vector3(6, top, ovh), Vector3(6, y1, ovh))  # far face
				_quad(oc, Vector3(-6, top, 0), Vector3(6, top, 0), Vector3(6, top, ovh), Vector3(-6, top, ovh))    # top
				var f1 := _body(root, fl)
				var f2 := _body(root, oc)
				var b := PT.new_body()
				b.collision_layer = 0
				b.collision_mask = 1
				b.floor_snap_length = 0.5
				b.floor_constant_speed = true
				b.platform_on_leave = CharacterBody3D.PLATFORM_ON_LEAVE_DO_NOTHING
				b.floor_max_angle = deg_to_rad(45.0)
				b.safe_margin = 0.001
				var cs := CollisionShape3D.new()
				var cap := CapsuleShape3D.new()
				cap.radius = 0.35
				cap.height = h
				cs.shape = cap
				cs.position.y = h / 2.0
				b.add_child(cs)
				root.add_child(b)
				var yr := deg_to_rad(float(yaw))
				var wd := Vector3(sin(yr), 0, cos(yr))
				var st := -wd * 1.6
				b.global_position = Vector3(st.x, tn * st.z + 0.02, st.z)
				await physics_frame
				PT.nudges = 0
				PT.pinch = 0
				for k in 150:
					PT.tick(b, wd * v, cs, true)
					await physics_frame
				var endz := b.global_position.z
				var nrm := ""
				for i in b.get_slide_collision_count():
					var n := b.get_slide_collision(i).get_normal()
					if n.y < 0.7: nrm = "%.2f" % n.y
				var res := "pass" if endz > ovh + 0.36 else ("CLEAN" if PT.pinch == 0 and PT.nudges == 0 else "PINCH%d/%d" % [PT.pinch, PT.nudges])
				rows.append({"h": h, "deg": deg, "yaw": yaw, "e": snappedf(e, 0.001), "under": under, "end_z": snappedf(endz, 0.01), "pinch": PT.pinch, "nudges": PT.nudges, "res": res, "wall_ny": nrm})
				line += " y%d e%.2f=%s" % [int(yaw), e, res]
				b.free(); f1.free(); f2.free()
				e += float(a.get("de", "0.05"))
		print(line)
	if a.has("out"):
		var fo := FileAccess.open(String(a.out), FileAccess.WRITE)
		fo.store_string(JSON.stringify(rows))
	quit()
