## V68 VEHSMOKE review pictures: every MAD ground vehicle under 20% (smoke + fire), one rear three-quarter picture each. Needs a window (Xvfb). Fiction: a video game.
## VS_SHEET_OUT=<folder>. VS_BAKE_ROWS = comma list (default: the MAD ground vehicles). tools/make_sheet.py tiles the pictures into one sheet.
extends SceneTree
const MAD := ["warthog_lrv", "warthog_gauss", "warthog_rocket", "warthog_troop", "mongoose_r5", "gungoose_r5", "scorpion", "grizzly", "rhino", "cobra", "wolverine", "elephant", "siltback"]
var demo

func _initialize() -> void:
	OS.set_environment("REACH_VEHSMOKE_V68", "on")
	if OS.get_environment("VS_SHEET_MORE") != "":   # v7: the sub-switch (Amalgam rows, aircraft, options). VS_SHEET_CRAFT=<actor ids>: also disable those parked craft and picture them.
		OS.set_environment("REACH_VEHSMOKE_MORE_V68", "on")   # VS_SHEET_OPT=<row=option,...>: a second picture of that row with the option picked. VS_SHEET_SETTLE=<frames> waited at each camera place.
	var doc = JSON.parse_string(FileAccess.get_file_as_string("res://data/ui/tests_menu_v59.json"))
	for r in load("res://tests/v67net/net_row.gd")._rows(doc):
		if String(r.get("id", "")) == "v66_desert_play_medium":
			for k in (r.get("env", {}) as Dictionary):
				if OS.get_environment(String(k)) == "":
					OS.set_environment(String(k), String(r.env[k]))
	root.size = Vector2i(1280, 720)
	demo = (load("res://fps/scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(demo)
	create_timer(2400.0).timeout.connect(func(): print("SHEET watchdog"); quit(1))
	_run.call_deferred()

func _loaded() -> bool:
	var dl = root.find_child("DesLoadV66", true, false)
	if dl == null:
		return bool(demo.get("desert_v66"))
	var sc = dl.get("screen")
	return sc == null or not is_instance_valid(sc) or bool(sc.get("lifted"))

func _run() -> void:
	while not _loaded():
		await process_frame
	load("res://tests/v66common/unpause_v66.gd").unpause(demo)
	demo.set_paused(false)
	for i in 60:
		await physics_frame
	var VD = load("res://fps/v58/vehdmg_v58.gd")
	var out := OS.get_environment("VS_SHEET_OUT")
	DirAccess.make_dir_recursive_absolute(out)
	var want: Array = MAD
	if OS.get_environment("VS_BAKE_ROWS") != "":
		want = Array(OS.get_environment("VS_BAKE_ROWS").split(","))
	var vs: Array = []
	var seen := {}
	var mid := Vector3.ZERO
	for v in demo.veh58:
		var id := String(v.row.get("id", ""))
		if want.has(id) and not seen.has(id):
			seen[id] = true
			vs.append(v)
			mid += v.global_position
	VD.mgr(demo)
	var cam := Camera3D.new()
	root.add_child(cam)
	cam.fov = 55.0
	cam.far = 4000.0
	cam.global_position = mid / maxf(1.0, float(vs.size())) + Vector3.UP * 25.0
	cam.make_current()
	for v in vs:
		var s: Dictionary = VD.st(v)
		s.hp = float(s.max) * 0.18
	var crafts: Array = []
	var AD = load("res://fps/v66/crash/airdmg.gd")
	if OS.get_environment("VS_SHEET_CRAFT") != "":
		var cw: Array = Array(OS.get_environment("VS_SHEET_CRAFT").split(","))
		for c in demo.aircraft:
			if cw.has(String(c.get("actor_id"))) and c.visible and not crafts.has(c):
				crafts.append(c)
	var settle := int(OS.get_environment("VS_SHEET_SETTLE")) if OS.get_environment("VS_SHEET_SETTLE") != "" else 0
	for i in 260:
		await physics_frame
		cam.make_current()
	for v in vs:
		var id := String(v.row.get("id", ""))
		var half: float = VD._half(v)
		var d: float = maxf(7.0, half * 2.3)
		for view in [["", 0.8], ["_front", -0.8]]:   # rear three-quarter, then front three-quarter (VS_SHEET_FRONT=1) for engines in the nose
			if String(view[0]) != "" and OS.get_environment("VS_SHEET_FRONT") == "":
				continue
			cam.global_position = VD._centre(v) + v.global_basis.z * d * float(view[1]) + v.global_basis.x * d * 0.6 + Vector3.UP * d * 0.45
			cam.look_at(VD._centre(v) + Vector3.UP * half * 0.25)
			cam.make_current()
			VD.st(v).hp = float(VD.st(v).max) * 0.18   # again at each picture: a long sheet run outlasts some vehicles' own recovery
			for i in settle:
				await physics_frame
			for i in 3:
				await process_frame
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_png("%s/%s%s.png" % [out, id, String(view[0])])
		print("SHEET saved %s" % id)
	var VS = load("res://fps/v68/vehsmoke/vehsmoke.gd")
	for kv in OS.get_environment("VS_SHEET_OPT").split(",", false):
		var a := kv.split("=")
		for v in vs:
			if a.size() == 2 and String(v.row.get("id", "")) == a[0]:
				VS.option(a[0])
				VS._opts[a[0]] = a[1]
				var half2: float = VD._half(v)
				var d2: float = maxf(7.0, half2 * 2.3)
				for view in [["", 0.8], ["_front", -0.8]]:
					cam.global_position = VD._centre(v) + v.global_basis.z * d2 * float(view[1]) + v.global_basis.x * d2 * 0.6 + Vector3.UP * d2 * 0.45
					cam.look_at(VD._centre(v) + Vector3.UP * half2 * 0.25)
					cam.make_current()
					for i in maxi(settle, 240):
						await physics_frame
					for i in 3:
						await process_frame
					await RenderingServer.frame_post_draw
					root.get_texture().get_image().save_png("%s/%s@%s%s.png" % [out, a[0], a[1], String(view[0])])
				print("SHEET saved %s option %s" % [a[0], a[1]])
	var CM = load("res://fps/v66/crash/mgr.gd").get_for(demo)
	for c in crafts:   # a disabled parked craft drops and becomes a crashed hull within a second; that hull lasts about a minute, so each craft is disabled just before its own picture
		var hc: float = VD._half(c)
		var wmid: Vector3 = VD._centre(c)
		var bas: Basis = c.global_basis
		cam.global_position = wmid + Vector3(hc, hc * 0.6, hc)
		cam.look_at(wmid)
		cam.make_current()
		AD.disable(demo, c, "hull", {})
		var found := false
		for i in 900:
			await physics_frame
			for w in CM.wrecks:
				if String(w.craft_id) == String(c.name) and w.node != null and is_instance_valid(w.node) and float(w.age) > 5.0:
					wmid = w.centre
					bas = (w.node as Node3D).global_basis
					found = true
			if found:
				break
		var dc: float = hc * 1.15 + 6.0
		var zb: Vector3 = Vector3(bas.z.x, 0.0, bas.z.z).normalized()
		var xb: Vector3 = Vector3.UP.cross(zb)
		cam.global_position = wmid + zb * dc * 0.85 + xb * dc * 0.55 + Vector3.UP * dc * 0.4
		cam.look_at(wmid + Vector3.UP * hc * 0.1)
		cam.make_current()
		for i in 150:
			await physics_frame
		for i in 3:
			await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("%s/craft_%s.png" % [out, String(c.get("actor_id"))])
		print("SHEET saved craft %s half %.1f state %s hull %s" % [String(c.get("actor_id")), hc, String(AD.state(c)), str(found)])
	print("SHEET done %d" % vs.size())
	quit(0)
