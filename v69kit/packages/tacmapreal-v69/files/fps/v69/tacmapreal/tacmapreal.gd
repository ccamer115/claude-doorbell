extends Node
## V69 TACMAPREAL (tacmapreal_v69, default OFF; Costa 10 Dec 2026 11:57Z): the 3D tactical map takes its picture from the real map.
##   GROUND  map_setup(t3): the world terrain's own textures (2 m height codes, the 4 m splat) are bound into the map's terrain shader. Same
##           texture objects the world draws with: nothing is loaded, copied or baked. The shader shades relief per pixel from the 2 m heights and
##           paints gravel roads/ramps/the strip, glassed ground and rock from the splat, fading back to the old 16 m relief when zoomed far out.
##   BUILT   a child node of the map copies the world's drawn pieces (Anvil, Rim bridges + spires, cities, walls, crash site, big rocks) onto the
##           map a few at a time after the opening menu's warm-up (harvest_budget_us per frame). Each copy shares the world's mesh / multimesh
##           (no new geometry), with a flat map material. On every map open the copies follow their source (moved, hidden, destroyed).
## Data data/v69/tacmapreal.json (the one reader); env REACH_TACMAPREAL_V69=on|off wins. Red controls: REACH_TACMAPREAL_CONTROL=nobind|noharvest|noroads.
## OLDMODEL put-back: force_v66() / reset(). Every hook is a pass-through while OFF. Fiction: a video game.

const PATH := "res://data/v69/tacmapreal.json"
const Terrain := preload("res://sim/v66/desert/terrain.gd")

static var _d: Dictionary = {}
static var _flags: Dictionary = {}
static var _forced := -1
static var stats := {"bound": false, "bind_us": 0, "harvest_done": false, "harvest_frames": 0, "harvest_us": 0, "harvest_max_us": 0,
	"visited": 0, "copies": 0, "built": 0, "rocks": 0, "mm_copies": 0, "skipped_small": 0, "skipped_lod": 0, "skipped_words": 0, "hidden": {}, "skipped_moving": 0, "groups": {}}

var t3 = null                      # the 3D map (fps/v66/desert/tacmap3d.gd)
var root3d: Node3D = null          # holds the copies inside the map's own world; scale y = the map's height exaggeration
var mats := {}                     # "built" / "rock" -> StandardMaterial3D
var pairs: Array = []              # [source GeometryInstance3D, copy GeometryInstance3D]
var stack: Array = []
var wait := 0
var started := false


# ---- switch + data ------------------------------------------------------------------------------------------------------------------------------------

static func data() -> Dictionary:
	if _d.is_empty():
		var f := FileAccess.open(PATH, FileAccess.READ)
		if f != null:
			var j = JSON.parse_string(f.get_as_text())
			if j is Dictionary:
				_d = j
	return _d


static func flag(name: String) -> bool:
	if not _flags.has(name):
		var e := OS.get_environment("REACH_" + name.to_upper()).strip_edges().to_lower()
		if e == "on" or e == "1" or e == "true":
			_flags[name] = true
		elif e == "off" or e == "0" or e == "false":
			_flags[name] = false
		else:
			_flags[name] = bool((data().get("flags", {}) as Dictionary).get(name, false))
	return bool(_flags[name])


static func on() -> bool:
	return _forced != 0 and flag("tacmapreal_v69")


static func value(k: String, dflt = null):
	return (data().get("values", {}) as Dictionary).get(k, dflt)


static func control() -> String:
	return OS.get_environment("REACH_TACMAPREAL_CONTROL").strip_edges().to_lower()


static func force_v66() -> void:
	_forced = 0


static func reset() -> void:
	_forced = -1
	_flags = {}
	_d = {}


static func colour(style: String, k: String) -> Color:
	var c: Dictionary = (value("colours", {}) as Dictionary).get(style, {})
	return Color(String(c.get(k, "#ffffff")))


# ---- hooks (called from fps/v66/desert/tacmap3d.gd) -------------------------------------------------------------------------------------------------------

## after the terrain material is made: bind the world terrain's textures, add the harvest node. OFF: nothing.
static func map_setup(map) -> void:
	if not on():
		return
	var t0 := Time.get_ticks_usec()
	var tv = _terrain_view(map.game)
	if tv != null and control() != "nobind":
		var wm: ShaderMaterial = tv.get("mat")
		if wm != null and wm.get_shader_parameter("hmap") != null and wm.get_shader_parameter("splat0") != null:
			var tm: ShaderMaterial = map.tmat
			tm.set_shader_parameter("real_hmap", wm.get_shader_parameter("hmap"))
			tm.set_shader_parameter("real_splat0", wm.get_shader_parameter("splat0"))
			tm.set_shader_parameter("real_splat1", wm.get_shader_parameter("splat1"))
			tm.set_shader_parameter("real_n", float(Terrain.n))
			tm.set_shader_parameter("real_step", Terrain.step)
			tm.set_shader_parameter("real_half", Terrain.half)
			var sp = wm.get_shader_parameter("splat_n")
			tm.set_shader_parameter("real_splat_n", float(sp) if sp != null else 3001.0)
			var ss = wm.get_shader_parameter("splat_step")
			tm.set_shader_parameter("real_splat_step", float(ss) if ss != null else 4.0)
			tm.set_shader_parameter("real_detail", Vector2(float(value("detail_full_m_px", 3.0)), float(value("detail_gone_m_px", 10.0))))
			tm.set_shader_parameter("real_road", Vector4(float(value("road_min", 0.35)), 0.0 if control() == "noroads" else float(value("road_strength", 0.85)),
				float(value("glass_strength", 0.35)), float(value("rock_strength", 0.25))))
			tm.set_shader_parameter("real_pad_m", float(value("pad_m", 30.0)))
			tm.set_shader_parameter("real_pad_fade", float(value("pad_fade", 0.75)))
			tm.set_shader_parameter("real_on", true)
			stats.bound = true
	var node = load("res://fps/v69/tacmapreal/tacmapreal.gd").new()
	node.name = "TacMapRealV69"
	node.t3 = map
	map.add_child(node)
	node._make_root()
	restyle(map)
	stats.bind_us = Time.get_ticks_usec() - t0


## the map's style / height exaggeration changed: colours + copy scale follow. OFF: nothing.
static func restyle(map) -> void:
	if not on():
		return
	var st := "A" if String(map.style) == "A" else "C"
	map.tmat.set_shader_parameter("real_cols", PackedVector3Array([_v3(colour(st, "road")), _v3(colour(st, "glass")), _v3(colour(st, "rock"))]))
	var node = map.get_node_or_null("TacMapRealV69")
	if node != null:
		node._restyle(st, float(map.vex))


## the map opened: every copy follows its source (moved, hidden, destroyed). OFF: nothing.
static func opened(map) -> void:
	if not on():
		return
	var node = map.get_node_or_null("TacMapRealV69")
	if node != null:
		node._follow()


static func _v3(c: Color) -> Vector3:
	return Vector3(c.r, c.g, c.b)


static func _terrain_view(game: Node):
	if game == null:
		return null
	var dg := game.get_node_or_null("DesertGame")
	if dg == null:
		return null
	for c in dg.get_children():
		var s = c.get_script()
		if s != null and String(s.resource_path).get_file() == "terrain_view.gd":
			return c
	return null


# ---- the built world on the map ---------------------------------------------------------------------------------------------------------------------------

func _make_root() -> void:
	root3d = Node3D.new()
	root3d.name = "RealWorldV69"
	t3.sv.add_child(root3d)
	for k in ["built", "rock"]:
		var m := StandardMaterial3D.new()
		m.shading_mode = BaseMaterial3D.SHADING_MODE_PER_VERTEX
		m.cull_mode = BaseMaterial3D.CULL_DISABLED
		m.roughness = 1.0
		if k == "rock" and float(value("rock_alpha", 1.0)) < 0.999:
			m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			m.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
		mats[k] = m
	_restyle("A" if String(t3.style) == "A" else "C", float(t3.vex))


func _restyle(st: String, vex: float) -> void:
	(mats["built"] as StandardMaterial3D).albedo_color = colour(st, "built")
	(mats["rock"] as StandardMaterial3D).albedo_color = Color(colour(st, "boulder"), float(value("rock_alpha", 1.0)))
	if root3d != null:
		root3d.scale = Vector3(1.0, vex, 1.0)


func _process(_dt: float) -> void:
	if stats.harvest_done or control() == "noharvest" or t3 == null:
		return
	if int(t3.warm_left) > 0 or t3.game == null or t3.game.get("player") == null:
		return
	if not started:
		wait += 1
		if wait < int(value("harvest_start_frames", 30)):
			return
		var dg: Node = t3.game.get_node_or_null("DesertGame")
		if dg == null:
			stats.harvest_done = true
			return
		started = true
		var skip_n: Array = value("skip_names", [])
		var skip_s: Array = value("skip_scripts", [])
		for c in dg.get_children():
			var s = c.get_script()
			if skip_n.has(String(c.name)) or (s != null and skip_s.has(String(s.resource_path).get_file())):
				continue
			stack.append([c, String(c.name)])
	var t0 := Time.get_ticks_usec()
	var budget := int(value("harvest_budget_us", 1500))
	var cap := int(value("max_copies", 2500))
	while not stack.is_empty() and Time.get_ticks_usec() - t0 < budget:
		var it: Array = stack.pop_back()
		var n: Node = it[0]
		if not is_instance_valid(n):
			continue
		stats.visited += 1
		if n is PhysicsBody3D and not (n is StaticBody3D):
			stats.skipped_moving += 1
			continue
		if n is GeometryInstance3D and pairs.size() < cap and not _skip_word(String(n.name)):
			_take(n as GeometryInstance3D, String(it[1]))
		for c in n.get_children():
			stack.append([c, it[1]])
	var dt := Time.get_ticks_usec() - t0
	stats.harvest_frames += 1
	stats.harvest_us += dt
	stats.harvest_max_us = maxi(int(stats.harvest_max_us), dt)
	if stack.is_empty():
		stats.harvest_done = true
		stats.copies = pairs.size()
		if not bool(t3.is_open):   # draw the map once offscreen: the copies' material is compiled now, not on the first M
			t3.sv.render_target_update_mode = SubViewport.UPDATE_ONCE


func _skip_word(nm: String) -> bool:
	var s := nm.to_lower()
	for w in value("skip_words", []):
		if s.contains(String(w)):
			stats.skipped_words += 1
			return true
	return false


func _is_rock(top: String, mesh_name: String) -> bool:
	var s := (top + " " + mesh_name).to_lower()
	for w in value("rock_words", []):
		if s.contains(String(w)):
			return true
	return false


func _take(g: GeometryInstance3D, top: String) -> void:
	if g.visibility_range_begin > 0.0:   # a far LOD of something whose near LOD is copied (the Gash bridges carry LOD0/1/2 as 3 nodes)
		stats.skipped_lod += 1
		return
	var copy: GeometryInstance3D = null
	var box := AABB()
	var mname := ""
	if g is MultiMeshInstance3D:
		var mmi := g as MultiMeshInstance3D
		if mmi.multimesh == null or mmi.multimesh.mesh == null or mmi.multimesh.instance_count == 0:
			return
		box = mmi.multimesh.mesh.get_aabb()
		mname = String(mmi.multimesh.mesh.resource_name)
		var sc := 1.0
		if mmi.multimesh.transform_format == MultiMesh.TRANSFORM_3D:
			sc = mmi.multimesh.get_instance_transform(0).basis.get_scale().x
		box = AABB(box.position * sc, box.size * sc)
	elif g is MeshInstance3D:
		var mi := g as MeshInstance3D
		if mi.mesh == null or mi.skin != null or mi.skeleton != NodePath("") and mi.get_node_or_null(mi.skeleton) is Skeleton3D:
			return
		box = mi.mesh.get_aabb()
		mname = String(mi.mesh.resource_name)
		var s3 := mi.global_transform.basis.get_scale()
		box = AABB(box.position * s3, box.size * s3)
	else:
		return
	var rock := _is_rock(top, mname)
	var foot := maxf(box.size.x, box.size.z)
	if foot < float(value("min_rock_m" if rock else "min_built_m", 3.0)):
		stats.skipped_small += 1
		return
	if g is MultiMeshInstance3D:
		var c := MultiMeshInstance3D.new()
		c.multimesh = (g as MultiMeshInstance3D).multimesh
		copy = c
		stats.mm_copies += 1
	else:
		var c := MeshInstance3D.new()
		c.mesh = (g as MeshInstance3D).mesh
		copy = c
	copy.material_override = mats["rock" if rock else "built"]
	copy.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	copy.transform = g.global_transform
	copy.visible = g.is_visible_in_tree()
	if not copy.visible:
		var hd: Dictionary = stats.hidden
		var hk := top if not top.begins_with("@") else top.get_slice("@", 1)
		hd[hk] = int(hd.get(hk, 0)) + 1
	root3d.add_child(copy)
	pairs.append([g, copy])
	stats["rocks" if rock else "built"] += 1
	var grp: Dictionary = stats.groups
	var gk := top if not top.begins_with("@") else top.get_slice("@", 1)
	grp[gk] = int(grp.get(gk, 0)) + 1


func _follow() -> void:
	for p in pairs:
		var src = p[0]
		var c: GeometryInstance3D = p[1]
		if not is_instance_valid(src) or not (src as Node3D).is_inside_tree():
			c.visible = false
			continue
		c.visible = (src as Node3D).is_visible_in_tree()
		if c.visible:
			c.transform = (src as Node3D).global_transform
