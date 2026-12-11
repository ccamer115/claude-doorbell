extends SceneTree
## V69 HEXGRID logic gauges (hexgrid_v69). No game: the module, the real desert height map and the real (patched) tacmap terrain shader.
## Run: godot --headless --path . --script res://tests/v69hexgrid/hexgrid.gd     (env REACH_HEXGRID_V69=on for the arms)
## One line per check, "HEXGRID-<ID> PASS|FAIL ...", then "HEXGRID-ALL PASS|FAIL n/m".
##   G1 GRID     hex centres match anvil_layout.json's reserved hexes (axial -> x,z) within 0.05 m; axial_of(centre) round-trips 400 hexes; every corner 18 m out.
##   G2 MAPGATE  map_alpha: 0 at the open distance (3,200 m) and at map_gone_m; 1 at 600 m and at the 60 m zoom floor; never rises as the camera backs off.   red: CONTROL=always / nomap
##   G3 SHADER   the patched tacmap3d terrain shader has hex_a / hex_org / hex_r, and map_setup/map_tick write them (hex_a 0 at 3,200 m, > 0 at 600 m).  red: CONTROL=nomap
##   G4 GROUND   with the requisition stub closed nothing shows; opened, the ground mesh shows within 0.4 s, holds 127 hexes, every vertex within 0.05 m of
##               ground + lift, 4 reserved hexes inside 6 rings of Anvil's centre are amber; closed again it hides within 0.4 s.                   red: CONTROL=nobuild
##   G5 OFF      with REACH_HEXGRID_V69=off: attach makes no node, map_setup/map_tick leave the shader at hex_a 0. (Always run in-process via force_v66.)
## Fiction: a video game.
const HG := preload("res://fps/v69/hexgrid/hexgrid.gd")
const Terrain := preload("res://sim/v66/desert/terrain.gd")

var results := []


class ReqStub extends Node:
	var open := false
	func is_open() -> bool:
		return open


class T3Stub extends RefCounted:
	var tmat: ShaderMaterial
	var cam_c := {"d": 3200.0}


func _check(id: String, ok: bool, note: String) -> void:
	results.append(ok)
	print("HEXGRID-%s %s %s" % [id, "PASS" if ok else "FAIL", note])


func _initialize():
	_run.call_deferred()


func _run():
	print("HEXGRID start: switch %s control '%s' map loaded %s" % [str(HG.on()), HG.control(), str(Terrain.load_map())])
	# G1 GRID
	var lay = JSON.parse_string(FileAccess.get_file_as_string("res://data/v66/desert/anvil_layout.json"))
	var worst := 0.0
	for rh in lay.get("reserved_hexes", []):
		var c := HG.centre(Vector2i(int(rh.axial[0]), int(rh.axial[1]))) - HG.origin()
		worst = maxf(worst, c.distance_to(Vector2(float(rh.x), float(rh.z))))
	var rt_bad := 0
	var corner_bad := 0.0
	var rng := RandomNumberGenerator.new()
	rng.seed = 69
	for i in 400:
		var h := Vector2i(rng.randi_range(-200, 200), rng.randi_range(-200, 200))
		var c := HG.centre(h)
		var j := Vector2.from_angle(rng.randf() * TAU) * rng.randf_range(0.0, 15.0)   # inside the 15.59 m inner circle
		if HG.axial_of(c.x + j.x, c.y + j.y) != h:
			rt_bad += 1
		for k in 6:
			corner_bad = maxf(corner_bad, absf(HG.corner(c, k).distance_to(c) - 18.0))
	_check("G1", worst < 0.05 and rt_bad == 0 and corner_bad < 0.01, "reserved worst %.3f m, round-trip misses %d/400, corner err %.4f m" % [worst, rt_bad, corner_bad])
	# G2 MAPGATE
	var a3200 := HG.map_alpha(3200.0)
	var agone := HG.map_alpha(float(HG.value("map_gone_m", 1800.0)))
	var a600 := HG.map_alpha(600.0)
	var a60 := HG.map_alpha(60.0)
	var mono := true
	var prev := 2.0
	for dm in range(60, 4000, 20):
		var al := HG.map_alpha(float(dm))
		if al > prev + 1e-6:
			mono = false
		prev = al
	_check("G2", a3200 == 0.0 and agone == 0.0 and a600 == 1.0 and a60 == 1.0 and mono, "alpha @3200 %.2f @gone %.2f @600 %.2f @60 %.2f non-rising %s" % [a3200, agone, a600, a60, str(mono)])
	# G3 SHADER
	var sh := load("res://fps/v66/desert/tacmap3d_terrain.gdshader") as Shader
	var names := []
	for u in sh.get_shader_uniform_list():
		names.append(String(u.name))
	var t3 := T3Stub.new()
	t3.tmat = ShaderMaterial.new()
	t3.tmat.shader = sh
	HG.map_setup(t3)
	t3.cam_c.d = 3200.0
	HG.map_tick(t3)
	var s_far = t3.tmat.get_shader_parameter("hex_a")
	t3.cam_c.d = 600.0
	HG.map_tick(t3)
	var s_near = t3.tmat.get_shader_parameter("hex_a")
	var has_all: bool = "hex_a" in names and "hex_org" in names and "hex_r" in names
	_check("G3", has_all and s_far != null and float(s_far) == 0.0 and s_near != null and float(s_near) > 0.0,
		"uniforms %s, hex_a @3200 %s @600 %s, org %s" % [str(has_all), str(s_far), str(s_near), str(t3.tmat.get_shader_parameter("hex_org"))])
	# G4 GROUND
	var host := Node3D.new()
	root.add_child(host)
	var gs := GameHolder.new()
	gs.name = "GameStub"
	root.add_child(gs)
	var req := ReqStub.new()
	req.name = "ReqV58"
	gs.add_child(req)
	var pl := Node3D.new()
	gs.add_child(pl)
	gs.player = pl
	var o := HG.origin()
	pl.global_position = Vector3(o.x + 3.0, Terrain.height_at(o.x, o.y), o.y - 2.0)
	var node = HG.attach(host, gs)
	var g4 := "no node"
	var g4_ok := false
	if node != null:
		await _frames(30)
		var shown_closed: bool = node.mi.visible
		req.open = true
		var t0 := Time.get_ticks_msec()
		var waited := 0.0
		while not (node.mi.visible and node.a >= 1.0) and waited < 2.0:
			await process_frame
			waited = (Time.get_ticks_msec() - t0) / 1000.0
		var t_on := waited
		var lift := float(HG.value("build_lift_m", 0.25))
		var vbad := 0.0
		var amber := 0
		var nverts := 0
		if node.mi.mesh != null:
			var arr: Array = node.mi.mesh.surface_get_arrays(0)
			var vs: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
			var cs: PackedColorArray = arr[Mesh.ARRAY_COLOR]
			nverts = vs.size()
			for i in vs.size():
				vbad = maxf(vbad, absf(vs[i].y - (Terrain.height_at(vs[i].x, vs[i].z) + lift)))
			for i in range(0, cs.size(), 6):
				if cs[i].g < 0.8:
					amber += 1
		var hexes := int(HG.stats.ground_hexes)
		req.open = false
		t0 = Time.get_ticks_msec()
		waited = 0.0
		while node.mi.visible and waited < 2.0:
			await process_frame
			waited = (Time.get_ticks_msec() - t0) / 1000.0
		var t_off := waited
		g4_ok = not shown_closed and t_on < 0.4 and hexes == 127 and vbad < 0.05 and amber > 0 and t_off < 0.4 and nverts > 0
		g4 = "hidden while closed %s, shown+full in %.2f s, hexes %d, verts %d, height err %.3f m, amber quads %d, hidden again in %.2f s" % [str(not shown_closed), t_on, hexes, nverts, vbad, amber, t_off]
	elif not HG.on():
		g4 = "switch off: no node (as wanted only in G5)"
	_check("G4", g4_ok, g4)
	# G5 OFF (in-process put-back)
	HG.force_v66()
	var n_off = HG.attach(host, gs)
	var t5 := T3Stub.new()
	t5.tmat = ShaderMaterial.new()
	t5.tmat.shader = sh
	HG.map_setup(t5)
	t5.cam_c.d = 300.0
	HG.map_tick(t5)
	var off_a = t5.tmat.get_shader_parameter("hex_a")
	_check("G5", n_off == null and (off_a == null or float(off_a) == 0.0), "attach -> %s, hex_a %s" % [str(n_off), str(off_a)])
	HG.reset()
	var npass := results.count(true)
	print("HEXGRID-ALL %s %d/%d" % ["PASS" if npass == results.size() else "FAIL", npass, results.size()])
	quit(0)


class GameHolder extends Node3D:
	var player: Node3D = null


func _frames(n: int) -> void:
	for i in n:
		await process_frame
