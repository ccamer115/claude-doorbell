## DESERTMAP Pelican crash site (pelsite_v66; Costa picked J-13 option a, 28 Nov 17:51Z). The wrecked Pelican (J-06 BELLYSKID, from the approved VDMG-02A
## Stage 2 wreck), its torn-off port pod, wing and boom (cut from the approved D77 Pelican) and the scar, fragments and hull drift, set into the furrow the
## J-32 stamp cut into the ground (gen_height pelican_scar). Placement: Official Sprites/UNSC/environment/dfb01-pelican-crash-site/v1/PELSITE_a_trench_layout.json
## at its world origin exactly (the POI centre now lies in the trench: never re-read the ground there). Three LODs by distance; collision from each piece's own
## COLLISION model as triangle surfaces (static). World geometry: the same in every view. Desert game host only. Everything here is fiction (a video game).
## #56 (J-20261128-120, switch pelsite_walk56_v66, env REACH_PELSITE_WALK56_V66=on|off, default OFF): the scar's own collision (berm faces up to
## ~1 m tall and steeper than the 45 deg floor limit) is replaced by one walk shell over the scar AND the hull's sand drift (which had no
## collision: you walked through the pile). Built offline (tools walkshell56.py): the top of terrain + scar + drift, lowered to 38 deg at most.
## v2: never more than 0.20 m under the drawn sand (0.25 m grid); where the drawn sand is steeper, the shell follows it and is too steep to walk.
## #95 (switch pelsite_wreck95_v66, env REACH_PELSITE_WRECK95_V66=on|off, default OFF): Costa 1 Dec, "no invisible walls": the wreck pieces
## (hull, pod, wing, boom) collide with their own DRAWN LOD0 surfaces (both faces) instead of the J-06/J-13 COLLISION boxes. The old hull
## collision filled the troop bay and stood up to 3.3 m off the drawn hull, so you could not crouch in; it also left ~490 m3 of the drawn hull
## with no collision at all. Openings stay open, so a crouched player (1.15 m) gets into the bay. The scar keeps its own (or the #56 shell).
extends Node3D

const Loader := preload("res://sim/v66/desert/loader.gd")
const BASE := "res://assets/official/UNSC/environment/dfb01-pelican-crash-site/v1/"
const LOD_END := [70.0, 220.0, 1600.0]   ## metres: LOD0 to 70 m, LOD1 to 220 m, LOD2 to 1.6 km, then nothing (UNRATIFIED)
const WALK56 := "res://data/v66/desert/pelsite_walk56.json"
const WRECK95 := ["hull", "pod_l", "wing_l", "boom_l"]   ## #95: these collide with their drawn LOD0 surfaces when the switch is on
const RAMP95 := "res://data/v66/desert/pelsite_ramp95.json"   ## #95 v2: walk-only step ramps up to the bay floor lips

var pieces := 0
var meshes := 0
var walk_tris := 0   ## #56: triangles in the walk shell (0 = switch off or no shell file)
var wreck_tris := 0  ## #95: triangles of drawn-surface collision on the wreck pieces (0 = switch off)
var ramp_tris := 0   ## #95 v2: triangles in the walk-only lip ramps (0 = switch off)
const REAR95_RAMP := "res://data/v68/pelsite_rear95_ramp.json"   ## #95 REAR: walk-only ramp up the sand lip at the rear bay mouth


static func on() -> bool:
	return Loader.flag("pelsite_v66")


static func walk56() -> bool:
	return Loader.flag("pelsite_walk56_v66")


static func wreck95() -> bool:
	return Loader.flag("pelsite_wreck95_v66")


## #95 REAR (Claude2 6 Dec, switch pelsite_rear95_v68, env REACH_PELSITE_REAR95_V68=on|off, default OFF). Costa 5 Dec 23:54Z: "I couldn't get into the
## rear bay ... an invisible wall, even if I crouched." Cause (measured, real crouched player): the hull drift's sand fills the troop bay to 1.7-2.0 m and
## ends at the bay mouth (hull z -8.25) in a thin overhanging lip; the #56 walk shell (a height field) turns that lip into a 0.6-1.1 m wall straight
## up from the sand trough, so every crouched walk in stopped at hull z -8.7 (1 of 5 lines got in, round the port side). On: a walk-only ramp
## (layer 512, data/v68/pelsite_rear95_ramp.json) up the lip, 28-30 deg, onto the bay's sand floor (headroom 2.4-2.7 m under the hull roof). Nothing drawn
## changes. Off = as before.
static func rear95() -> bool:
	return Loader.flag("pelsite_rear95_v68")


## #93/#94 (Claude2, 1 Dec; switch pelsitepaint_v66): the D77 paint step for the crash site. The pieces are cut from the D77, whose colour is in its vertex
## colours (COLOR_0, stored sRGB-encoded since #93); Godot's glTF import leaves 'vertex colour as albedo' off, so without this the wreck drew white and
## the debris white trim bands beside black char (Costa's 'checkerboard', #94). Only surfaces that carry vertex colours change; one copy per material.
static func paint() -> bool:
	return Loader.flag("pelsitepaint_v66")


static var _paint_cache := {}

static func _paint(sc: Node) -> void:
	for mi in sc.find_children("*", "MeshInstance3D", true, false):
		var m := mi as MeshInstance3D
		if m.mesh == null:
			continue
		for i in m.mesh.get_surface_count():
			if (m.mesh.surface_get_format(i) & Mesh.ARRAY_FORMAT_COLOR) == 0:
				continue
			var mat := m.get_active_material(i)
			if mat is BaseMaterial3D and not (mat as BaseMaterial3D).vertex_color_use_as_albedo:
				if not _paint_cache.has(mat):
					var c := (mat as BaseMaterial3D).duplicate() as BaseMaterial3D
					c.vertex_color_use_as_albedo = true
					_paint_cache[mat] = c
				m.set_surface_override_material(i, _paint_cache[mat])


func setup() -> void:
	name = "PelicanCrashSiteV66"
	var f := FileAccess.open(BASE + "PELSITE_a_trench_layout.json", FileAccess.READ)
	if f == null:
		push_warning("PELSITE: no layout")
		return
	var d: Dictionary = JSON.parse_string(f.get_as_text())
	var o: Array = d["world_origin_xyz"]
	position = Vector3(float(o[0]), float(o[1]), float(o[2]))
	for p in d["pieces"]:
		var n := Node3D.new()
		n.name = String(p["id"])
		add_child(n)
		var pos: Array = p["pos"]
		n.transform = Transform3D(Basis(Vector3.UP, deg_to_rad(float(p["yaw_deg"]))), Vector3(float(pos[0]), float(pos[1]), float(pos[2])))
		var lods: Array = p.get("lods", [])
		if lods.is_empty():
			var g := String(p["glb"])
			lods = [g, g.replace("_LOD0", "_LOD1"), g.replace("_LOD0", "_LOD2")]
		for i in 3:
			var path := BASE + "glb/" + String(lods[i]).get_file()
			if not ResourceLoader.exists(path):
				continue
			var sc := (load(path) as PackedScene).instantiate() as Node3D
			n.add_child(sc)
			if paint():   # #93/#94: the D77 paint (vertex colours) on the wreck, debris and fragments
				_paint(sc)
			for gi in sc.find_children("*", "GeometryInstance3D", true, false):
				(gi as GeometryInstance3D).visibility_range_begin = 0.0 if i == 0 else float(LOD_END[i - 1])
				(gi as GeometryInstance3D).visibility_range_end = float(LOD_END[i])
				meshes += 1
		if p.get("drift") != null:
			var dp := BASE + "glb/" + String(p["drift"]).get_file()
			if ResourceLoader.exists(dp):
				var ds := (load(dp) as PackedScene).instantiate() as Node3D
				n.add_child(ds)
				for gi in ds.find_children("*", "GeometryInstance3D", true, false):
					(gi as GeometryInstance3D).visibility_range_end = float(LOD_END[1])
					meshes += 1
		var cp := BASE + "glb/" + String(p["collision"]).get_file()
		if String(p["id"]) == "scar" and walk56():   # #56: the walk shell stands in for the scar's collision
			cp = ""
		var drawn := wreck95() and String(p["id"]) in WRECK95   # #95: collide with the drawn LOD0 surface, both faces
		if drawn:
			cp = BASE + "glb/" + String(lods[0]).get_file()
		if cp != "" and ResourceLoader.exists(cp):
			var col := (load(cp) as PackedScene).instantiate() as Node3D
			var body := StaticBody3D.new()
			body.name = "Body"
			n.add_child(body)
			for mi in col.find_children("*", "MeshInstance3D", true, false):
				var m := mi as MeshInstance3D
				if m.mesh == null:
					continue
				var cs := CollisionShape3D.new()
				cs.shape = m.mesh.create_trimesh_shape()
				if drawn and cs.shape is ConcavePolygonShape3D:
					(cs.shape as ConcavePolygonShape3D).backface_collision = true   # the bay's inside walls face inward
					wreck_tris += int((cs.shape as ConcavePolygonShape3D).get_faces().size() / 3.0)
				var xf := Transform3D.IDENTITY
				var c: Node = m
				while c != null and c != col:
					xf = (c as Node3D).transform * xf
					c = c.get_parent()
				cs.transform = xf
				body.add_child(cs)
			col.free()
		pieces += 1
	if walk56():
		_add_walk56()
	if wreck95():   # #95 v2: the bay floor's lip stands 0.3-0.5 m over the sand and the player has no step-up
		_add_ramp95()
	if rear95() and walk56():   # the lip is the walk shell's (no shell, no wall)
		_add_ramp95(REAR95_RAMP, "Rear95Ramp")
		load("res://fps/v68/edgecaps/edgecaps.gd").apply(self, "pelsite95")   # EDGECAPS_V68 (edgecaps_v68): the lip ramp's smoothed, lifted copy (data/v68/edgecaps/pelsite95.json)
	print("PELSITE: %d pieces, %d mesh instances, walk shell %d tris, wreck95 drawn collision %d tris, ramps %d tris, at %s" % [pieces, meshes, walk_tris, wreck_tris, ramp_tris, str(position)])
	if rear95():
		print("PELSITE rear95: lip ramp on (%s)" % REAR95_RAMP)


## #95 v2 (Claude2, 2 Dec): the bay floor's lip stands 0.3-0.5 m over the sand (the 1 Dec laptop run stopped every crouched walk-in there; the
## controller has no step-up and a crouched player can't jump). Walk-only ramps (layer 512, like r7's step ramps: bodies stand on them, shots
## pass) rise to each lip at <= 25 deg, built offline from the drawn hull and ground (tools/ramp95.py). Site frame, both faces.
func _add_ramp95(path: String = RAMP95, body_name: String = "Ramp95") -> void:
	var d = JSON.parse_string(FileAccess.get_file_as_string(path)) if FileAccess.file_exists(path) else null
	if not (d is Dictionary):
		push_warning("PELSITE ramp95: no ramps at " + path)
		return
	var v: Array = d["verts"]
	var ix: Array = d["tris"]
	var faces := PackedVector3Array()
	faces.resize(ix.size())
	for i in ix.size():
		var k := int(ix[i]) * 3
		faces[i] = Vector3(float(v[k]), float(v[k + 1]), float(v[k + 2]))
	var sh := ConcavePolygonShape3D.new()
	sh.backface_collision = true
	sh.set_faces(faces)
	var body := StaticBody3D.new()
	body.name = body_name
	body.collision_layer = 512
	body.collision_mask = 0
	add_child(body)
	var cs := CollisionShape3D.new()
	cs.shape = sh
	body.add_child(cs)
	ramp_tris += int(ix.size() / 3.0)


## #56: one static trimesh (site frame, as this node sits: no turn) from the offline shell. Both faces collide (a floor either way up).
func _add_walk56() -> void:
	var d = JSON.parse_string(FileAccess.get_file_as_string(WALK56)) if FileAccess.file_exists(WALK56) else null
	if not (d is Dictionary):
		push_warning("PELSITE walk56: no shell at " + WALK56)
		return
	var v: Array = d["verts"]
	var ix: Array = d["tris"]
	var faces := PackedVector3Array()
	faces.resize(ix.size())
	for i in ix.size():
		var k := int(ix[i]) * 3
		faces[i] = Vector3(float(v[k]), float(v[k + 1]), float(v[k + 2]))
	var sh := ConcavePolygonShape3D.new()
	sh.backface_collision = true
	sh.set_faces(faces)
	var body := StaticBody3D.new()
	body.name = "WalkShell56"
	add_child(body)
	var cs := CollisionShape3D.new()
	cs.shape = sh
	body.add_child(cs)
	walk_tris = int(ix.size() / 3.0)
