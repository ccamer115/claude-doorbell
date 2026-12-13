extends "res://tests/v68/mammoth/probe_floor.gd"
## GB3b review clip, at normal speed: four Marines on the Mammoth's floor map (the probe's own squad walk, with a capsule drawn on each).
##   godot --path . --rendering-driver opengl3 --resolution 1280x720 --fixed-fps 30 --write-movie <sec>.avi --script res://tests/v68/mammoth/clip_floor.gd -- dir=<asset dir> sec=before|now|inside
## before: the walker without the jump (the probe's red "nojump"): they stop at the step face. now: they jump onto the step, climb and walk
## into the squad lock. inside: one Marine from the sand to the bridge, the camera over his shoulder (pulled in before walls).

var cam: Camera3D
var t_title: Label
var t_text: Label
var follow: Node3D = null


func _initialize() -> void:
	_clip.call_deferred()


func _ui() -> void:
	var font: Font = null
	if FileAccess.file_exists("/usr/share/fonts/opentype/inter/Inter-Bold.otf"):
		var ff := FontFile.new()
		ff.data = FileAccess.get_file_as_bytes("/usr/share/fonts/opentype/inter/Inter-Bold.otf")
		font = ff
	var layer := CanvasLayer.new()
	root.add_child(layer)
	var bar := ColorRect.new()
	bar.color = Color(0.06, 0.06, 0.06, 0.72)
	bar.position = Vector2(0, 596)
	bar.size = Vector2(1280, 124)
	layer.add_child(bar)
	t_title = Label.new()
	t_title.position = Vector2(28, 604)
	t_title.add_theme_font_size_override("font_size", 30)
	t_title.add_theme_color_override("font_color", Color(0.98, 0.70, 0.08))
	t_text = Label.new()
	t_text.position = Vector2(28, 644)
	t_text.size = Vector2(1224, 70)
	t_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	t_text.add_theme_font_size_override("font_size", 25)
	t_text.add_theme_color_override("font_color", Color(0.94, 0.94, 0.94))
	for l in [t_title, t_text]:
		if font != null: l.add_theme_font_override("font", font)
		layer.add_child(l)


## a capsule on every Marine the probe spawns (it makes bare bodies); the shoulder camera follows the first in sec=inside
func _dress() -> void:
	for c in root.get_children():
		if c is CharacterBody3D and String(c.name).begins_with("Marine") and not c.has_node("Look"):
			var mi := MeshInstance3D.new()
			mi.name = "Look"
			var cm := CapsuleMesh.new()
			cm.radius = 0.3
			cm.height = 1.8
			var mat := StandardMaterial3D.new()
			mat.albedo_color = Color(0.30, 0.42, 0.22)
			cm.material = mat
			mi.mesh = cm
			mi.position = Vector3(0, 0.9, 0)
			c.add_child(mi)
			if follow == null: follow = c
	if follow != null and is_instance_valid(follow) and String(a_sec) == "inside":
		var v := Vector3(follow.velocity.x, 0, follow.velocity.z)
		if v.length() > 0.5: _fdir = _fdir.lerp(v.normalized(), 0.08).normalized()
		var head := follow.global_position + Vector3(0, 1.75, 0)
		var eye := head + Vector3(0, 0.35, 0) - _fdir * 1.8
		var rq := PhysicsRayQueryParameters3D.create(head, eye, 4 | 512)   # pulled in before a wall, never through it
		var hit := (follow as Node3D).get_world_3d().direct_space_state.intersect_ray(rq)
		if not hit.is_empty(): eye = head + (Vector3(hit.position) - head) * 0.8
		cam.global_position = cam.global_position.lerp(eye, 0.3) if cam.global_position.distance_to(eye) < 4.0 else eye
		cam.look_at(head + _fdir * 2.5 - Vector3(0, 0.3, 0), Vector3.UP)


var a_sec := ""
var _fdir := Vector3(0, 0, 1)


func _clip() -> void:
	var a := W.args()
	a_sec = String(a.get("sec", "now"))
	dir = String(a.get("dir", MG.DIR))
	if not dir.ends_with("/"): dir += "/"
	W.ground(root, 800.0)
	W.light(root, 0.55)
	var cap := CapsuleShape3D.new()
	cap.radius = 0.3
	cap.height = 1.55
	capq.shape = cap
	capq.collision_mask = 4 | 512
	for r in DEPTH_R:
		var c2 := CapsuleShape3D.new()
		c2.radius = r
		c2.height = 1.55
		var q2 := PhysicsShapeQueryParameters3D.new()
		q2.shape = c2
		q2.collision_mask = 4 | 512
		capd.append(q2)
	rayq.collision_mask = 1 | 4 | 512
	nav = SandNav.new()
	_spawn(Transform3D.IDENTITY, dir)
	cam = Camera3D.new()
	cam.far = 1500.0
	cam.fov = 60.0
	root.add_child(cam)
	cam.current = true
	_ui()
	process_frame.connect(_dress)
	var X := Transform3D.IDENTITY
	match a_sec:
		"before":
			MF.control = "nojump"
			_ramps(false)
			cam.global_position = Vector3(-36.0, 6.0, -27.0)
			cam.fov = 34.0
			cam.look_at(Vector3(-19.5, 2.2, -8.8), Vector3.UP)
			t_title.text = "Before: no jump on the floor map (red control)"
			t_text.text = "Four Marines head for the squad lock from the sand. Without the jump they walk to the 1.0 m step and stop at its face."
			await _squad(_starts(-1.0, X), _slots("lock_S", X), 9.0, "clip before")
		"now":
			_ramps(false)
			cam.global_position = Vector3(-36.0, 6.0, -27.0)
			cam.fov = 34.0
			cam.look_at(Vector3(-19.5, 2.2, -8.8), Vector3.UP)
			t_title.text = "Now: the Mammoth floor map (GB3b)"
			t_text.text = "The same four Marines jump onto the side step (the game's jump as a scripted arc), climb the stair and walk into the squad lock."
			await _squad(_starts(-1.0, X), _slots("lock_S", X), 11.0, "clip now")
		"inside":
			_ramps(true)
			cam.global_position = Vector3(-46.0, 3.0, -14.0)
			cam.fov = 75.0
			t_title.text = "Now: one Marine from the sand to the bridge"
			t_text.text = "The whole walk at normal speed (28 s): up the side step, through the lock, up the core stairs past decks A to C, onto the bridge."
			await _squad([_starts(-1.0, X)[0]], [_slots("D_bridge", X, 1)[0]], float(a.get("t", 46.0)), "clip inside")
	for i in 50: await process_frame   # hold the last picture
	quit(0)
