## V66 ANVIL LAYOUT (anvil_layout_v66, default OFF; Claude2 job J-20261128-22): J-20261128-11's Firebase Anvil layout
## (data/v66/desert/anvil_layout.json: 10 approved buildings and their R4 rings, 681 wall-kit parts) spawned at pois.firebase_anvil,
## hex (0,0) = Anvil (0,0) (confirmed by Claude1). The wall kit (walls, gates, sockets, posts/joints, turret bases, walkways, landings, nests)
## is drawn as ONE MultiMesh per kit part type and per mesh in that part's scene; the buildings stay normal scenes.
## J-34R (Claude2, 2 Dec 2026), rebuilt for V67 on the laptop master:
##  - anvilcoll_v66 (needs anvil_layout_v66): collision = the approved art's OWN *_collision.glb, one shape per art box (data/v66/desert/anvil_collision_art.json,
##    tools/build_anvil_coll_art.py). Nothing merged, nothing added: Costa's NO INVISIBLE WALLS rule; openings stay open (J-34's 20-box merge sealed Command's
##    spawn rooms). One StaticBody3D per building (AnvilBody, under its B_<id> node, so it moves with it) and one per wall ring (AnvilRing_<ring>), shapes as
##    shape owners (no CollisionShape3D nodes). Gates stand closed (leaf boxes on), as their picture does; no wall drop on these rings (elephantdrop_v66 keeps
##    its own line). REACH_ANVILCOLL_V66=off is the red control.
##  - with anvil_layout_v66 on, the motor pool's 27 slots move as one block (values anvil_park_shift) and the player start moves to anvil_player_start
##    (desert_game_node._park / demo_desert.player_start ask park_shift() / start_xz()). J-22 counted 12 slots inside buildings or on wall lines and the
##    start 3.5 m from a wall.
##  - J-34 draw cut kept: each building's shadow from one shadows-only mesh; sockets, landings and joints cast none (REACH_ANVIL_SHADOWPROXY=off: J-22 picture).
## REACH_ANVIL_LAYOUT_MODE=nodes (measurement red control only): every kit part as its own scene instead of the MultiMesh.
## Desert game host only. Everything here is fiction (a video game).
extends Node3D
const FBV := preload("res://fps/v70/fbvisual/finish.gd") # gpt-6.3-astra | Reasoning: high

const Terrain := preload("res://sim/v66/desert/terrain.gd")
const Loader := preload("res://sim/v66/desert/loader.gd")
## where each layout GLB (by file name) is looked for, first hit wins: the game's own Wall Kit R4 copy, then the laptop copy of the rest
const DIRS := ["res://assets/official/UNSC/fortifications/dfb01-wall-kit/v1/models/", "res://assets/c2/anvil_v66/kit/", "res://assets/c2/anvil_v66/buildings/"]
const TIP_PIVOT := 7.5     ## Wall Kit R4 Placement rule: a tip at a connected end scales X by 0.4 about x = +-7.5 (as walline.gd)
const TIP_SCALE := 0.4
const HEX_IN_R := 15.588   ## a 36 m flat-top hex's inner radius

const COLL_FILE := "anvil_collision_art.json"

var stats := {}
var coll: Dictionary = {}
var shapes_n := 0
var bodies_n := 0
var _shape_cache := {}          ## "glb#i" -> Shape3D (shared by every copy of a kit piece)
var _ec68_places := {}   # EDGECAPS_V68 anvil: piece GLB -> its places (buildings: the B_ node; kit: each piece's transform)
var ring_bodies := {}           ## ring id -> StaticBody3D
var wall_faces := {}            ## V67S4b ANVILCOLLMERGE: chunk cell -> PackedVector3Array of triangles (the wall boxes' own faces)
var merge_stats := {}

static var _forced := -1        ## OLDMODEL put-back: 0 = forced off (the game before J-22/J-34R)


static func on() -> bool:
	if _forced == 0:
		return false
	# V67S4b ANVILSURV (Claude1 04:24Z ruling 1: the V67S4 MENU walk regressed, median ~10.1 vs 5.31 ms, +335 DesertGame nodes, collision pairs 1,250 vs 1,072):
	# the Anvil layout and its collision stand only in the SURVIVAL run (survival_v67 on: PLAY.bat / SURVIVAL_HOST); the menu's desert rows are V67S3's again.
	# Red / measurement arm: REACH_ANVIL_SURVONLY=off (the V67S4 picture: the layout in every desert row). Known gap: SURVIVAL_JOIN.bat (survival off on the
	# joiner) builds no Anvil while the host does (LAN troop check only).
	if OS.get_environment("REACH_ANVIL_SURVONLY").strip_edges().to_lower() != "off" and not bool(load("res://fps/v67/survival/surv.gd").on()):
		return false
	return Loader.flag("anvil_layout_v66")


static func coll_on() -> bool:
	return on() and Loader.flag("anvilcoll_v66")


## V67S4b ANVILCOLLMERGE (anvilcollmerge_v67, Claude1 04:24Z ruling 2: the 8,074 layout boxes cost physics in survival): the wall kit's 6,853 art boxes go into
## one ConcavePolygonShape3D per CHUNK_M x CHUNK_M cell (the same boxes' own 12 faces each: the same surfaces, no box made bigger, NO INVISIBLE WALLS), so the
## broadphase holds a few dozen wall entries instead of 6,853 (GodotPhysics3D puts every shape of a body in it on its own). Buildings keep their boxes.
## Off = the ring bodies, one shape per art box (V67S4). Put-back row: force_v66 (the layout off) and this switch's own env REACH_ANVILCOLLMERGE_V67=off.
static func merge_on() -> bool:
	return coll_on() and Loader.flag("anvilcollmerge_v67")


## OLDMODEL put-back (every new flag gets a row): force_v66 = no Anvil layout, no layout collision, the old motor pool and start; reset = read the file again
static func force_v66() -> void:
	_forced = 0


static func reset() -> void:
	_forced = -1


## the motor pool's block shift (metres, x east / z south) while the layout stands: J-22 found 12 of the 27 old slots inside buildings or on wall lines
static func park_shift() -> Vector2:
	if not on() or OS.get_environment("REACH_ANVILCOLL_CONTROL") == "oldpark":   # oldpark: the gate's red control only
		return Vector2.ZERO
	var v = Loader.value("anvil_park_shift", [0.0, 0.0])
	return Vector2(float(v[0]), float(v[1])) if v is Array and (v as Array).size() == 2 else Vector2.ZERO


## the player start (x, z) while the layout stands, or null (the game's own (30, 90), 3.5 m from the Supply Depot's ring)
static func start_xz():
	if not on() or OS.get_environment("REACH_ANVILCOLL_CONTROL") == "oldpark":
		return null
	var v = Loader.value("anvil_player_start", null)
	return Vector2(float(v[0]), float(v[1])) if v is Array and (v as Array).size() == 2 else null


func setup(_game: Node) -> void:
	name = "AnvilLayoutV66"
	var t0 := Time.get_ticks_usec()
	var use_coll := coll_on()
	if use_coll:
		# red control only (tests/v66desert/anvil_coll_gate.gd --control=merged): J-34's 20-box-a-piece merge, which must fail the route check
		coll = Loader.json("anvil_collision_j34merge.json" if OS.get_environment("REACH_ANVILCOLL_CONTROL") == "merged" else COLL_FILE)
		coll = load("res://fps/v68/towercoll/towercoll.gd").overlay(coll)   # V68 TOWERCOLL (towercoll_v68): tower-top rows fitted to the art (off: as is)
		if coll.is_empty():
			push_warning("ANVIL: anvilcoll_v66 on but no " + COLL_FILE)
			use_coll = false
	var cfg: Dictionary = Loader.json("anvil_layout.json")
	if cfg.is_empty():
		push_warning("ANVIL: no anvil_layout.json")
		return
	var fb: Dictionary = Terrain.pois().get("firebase_anvil", {"x": 0.0, "z": 0.0})
	var org := Vector3(float(fb["x"]), 0.0, float(fb["z"]))
	position = org
	var mode := OS.get_environment("REACH_ANVIL_LAYOUT_MODE").to_lower()   # "" = merged (default) | mmraw | nodes (measurement arms only)
	if mode not in ["mmraw", "nodes"]:
		mode = "merged"
	var only := OS.get_environment("REACH_ANVIL_LAYOUT_ONLY").to_lower()    # measurement arm only: kit | buildings
	var gmin := INF
	var gmax := -INF
	# the buildings: normal scenes (merged: each building's still parts baked into one mesh per material, its animated parts left live)
	var nb := 0
	var b_live := 0
	var b_surf := 0
	for b in cfg["buildings"]:
		if only == "kit":
			break
		if not load("res://fps/v67/s4g/s4g.gd").keep_building(String(b["id"])):   # V67S4g (s4gstart_v67): only Firebase Command, the Vehicle Depot and the Air Pad; off: all ten
			continue
		var ps := _scene(String(b["source_glb"]))
		if ps == null:
			push_warning("ANVIL: missing " + String(b["source_glb"]))
			continue
		var p: Dictionary = b["pos"]
		var gy := Terrain.height_at(org.x + float(p["x"]), org.z + float(p["z"]))
		gmin = minf(gmin, gy); gmax = maxf(gmax, gy)
		gy -= load("res://fps/v67/s4g/s4g.gd").sink_m(String(b["id"]))   # V67S4g (s4gairsink_v67, S4F-8): the Air Pad deck at the floor; off: 0
		gy += load("res://fps/v67/s4g/s4g.gd").plate_lift_m()   # V67S4g (s4gplate_v67, S4F-3): every building a few cm over the flattened pad (its floor plate z-fought the terrain); off: 0
		var inst := ps.instantiate() as Node3D
		inst.name = "B_" + String(b["id"])
		FBV.family(inst)
		_drop_retired(inst)   # Step 4.4: the retired minigun nests' art goes with their 26 colliders
		add_child(inst)
		inst.transform = Transform3D(Basis(Vector3.UP, deg_to_rad(float(b["godot_rotation_y_deg"]))), Vector3(float(p["x"]), gy, float(p["z"])))
		_ec68_places[String(b["source_glb"]).get_file()] = _ec68_places.get(String(b["source_glb"]).get_file(), []) + [inst]   # EDGECAPS_V68 anvil
		nb += 1
		if use_coll:
			var bb := StaticBody3D.new()
			bb.name = "AnvilBody"
			bb.collision_layer = 1
			inst.add_child(bb)
			bodies_n += 1
			_add_shapes(bb, String(b["source_glb"]).get_file(), Transform3D.IDENTITY)
			var ramps: Array = load("res://fps/v67/s4g/s4g.gd").stair_ramps(coll.get("pieces", {}).get(String(b["source_glb"]).get_file(), []))   # V67S4g (s4gstairs_v67, S4F-15): walk-only ramps over the stair treads; off: []
			if not ramps.is_empty():
				var sb := StaticBody3D.new()
				sb.name = "AnvilStairRamps"
				sb.collision_layer = 512
				sb.collision_mask = 0
				inst.add_child(sb)
				for rp in ramps:
					var bx := BoxShape3D.new()
					bx.size = rp[1]
					var ow := sb.create_shape_owner(sb)
					sb.shape_owner_add_shape(ow, bx)
					sb.shape_owner_set_transform(ow, rp[0])
		var merged_b: Array = []
		if mode == "merged":
			var moving := _animated(inst)
			var groups_b := {}   # anchor node (the nearest animated ancestor, or the building root) -> its meshes
			for mi in inst.find_children("*", "MeshInstance3D", true, false):
				var m := mi as MeshInstance3D
				if m.mesh == null or not m.visible:
					continue
				if m.skin != null or (m.mesh is ArrayMesh and (m.mesh as ArrayMesh).get_blend_shape_count() > 0):
					b_live += 1   # skinned or blend-shape meshes (the roll-up shutters' Roll_* shapes) stay live: a bake drops both (J-34)
					b_surf += m.mesh.get_surface_count()
					merged_b.append(m)
					continue
				var anchor := _anchor(inst, m, moving)
				if not groups_b.has(anchor):
					groups_b[anchor] = []
				groups_b[anchor].append(m)
			for anchor in groups_b:
				var am := _bake(anchor, groups_b[anchor])
				for m in groups_b[anchor]:
					(m as MeshInstance3D).mesh = null   # the node stays (an animated child keeps its parent); only its draw goes
				var mmi := MeshInstance3D.new()
				mmi.name = "AnvilMerged"
				mmi.mesh = am
				(anchor as Node3D).add_child(mmi)   # under its animated node, so a door or the radar still moves its baked meshes
				b_surf += am.get_surface_count()
				if anchor != inst:
					b_live += 1
				merged_b.append(mmi)
			if OS.get_environment("REACH_ANVIL_SHADOWPROXY").to_lower() != "off":
				_shadow_proxy(inst, merged_b)
		else:
			for mi in inst.find_children("*", "MeshInstance3D", true, false):
				if (mi as MeshInstance3D).mesh != null:
					b_surf += (mi as MeshInstance3D).mesh.get_surface_count()
	# the wall kit: grouped by GLB
	var groups := {}
	for w in cfg["walls"]:
		var key := String(w["glb"]).get_file()
		if not groups.has(key):
			groups[key] = []
		groups[key].append(w)
	var mm_n := 0
	var mm_surf := 0
	var node_n := 0
	var parts := 0
	if only == "buildings" or not load("res://fps/v67/s4g/s4g.gd").walls_on():   # V67S4g (s4gstart_v67): no wall kit, its meshes and collision both (no invisible wall); off: as before
		groups.clear()
	for key in groups:
		var rows: Array = groups[key]
		var ps := _scene(key)
		if ps == null:
			push_warning("ANVIL: missing kit piece " + key)
			continue
		var xfs: Array = []
		for w in rows:
			var p: Dictionary = w["pos"]
			var gy := Terrain.height_at(org.x + float(p["x"]), org.z + float(p["z"]))
			gmin = minf(gmin, gy); gmax = maxf(gmax, gy)
			var bas := Basis(Vector3.UP, deg_to_rad(float(w["godot_rotation_y_deg"])))
			var hs := float(w.get("height_scale", 1.0))
			if hs != 1.0:
				bas = bas * Basis.from_scale(Vector3(1, hs, 1))
			xfs.append(Transform3D(bas, Vector3(float(p["x"]), gy, float(p["z"]))))
		parts += rows.size()
		_ec68_places[key] = xfs   # EDGECAPS_V68 anvil
		if use_coll:
			for i in rows.size():
				if merge_on():
					_add_faces(key, xfs[i])
				else:
					_add_shapes(_ring_body(String(rows[i]["ring"])), key, xfs[i])
		var conn: Dictionary = rows[0].get("connected_ends", {})   # every edge row in this layout has both ends connected (one shape per kind)
		var gate := String(rows[0]["kind"]).begins_with("gate")
		if mode == "nodes":
			for i in rows.size():
				var inst := ps.instantiate() as Node3D
				_tips(inst, conn, gate)
				add_child(inst)
				inst.transform = xfs[i]
				node_n += 1
			continue
		var src := ps.instantiate() as Node3D
		if gate:
			FBV.finish(src)
		_tips(src, conn, gate)
		if mode == "merged":   # the kind's meshes baked into one mesh per material (its local layout kept), then one MultiMesh
			var shown: Array = []
			for mi in src.find_children("*", "MeshInstance3D", true, false):
				if (mi as MeshInstance3D).mesh != null and _shown(src, mi):
					shown.append(mi)
			var km := _bake(src, shown)
			var kmm := MultiMesh.new()
			kmm.transform_format = MultiMesh.TRANSFORM_3D
			kmm.mesh = km
			kmm.instance_count = xfs.size()
			for i in xfs.size():
				kmm.set_instance_transform(i, xfs[i])
			var kmi := MultiMeshInstance3D.new()
			kmi.name = "MM_" + key.get_basename()
			kmi.multimesh = kmm
			if OS.get_environment("REACH_ANVIL_SHADOWPROXY").to_lower() != "off" and (key.begins_with("unsc_socket") or key.begins_with("unsc_landing") or key.begins_with("unsc_joint")):
				kmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF   # J-34 draw cut: sockets, landings and joints (under 1.2 m across, inside the wall's own shadow) cast none
			add_child(kmi)
			mm_n += 1
			mm_surf += km.get_surface_count()
			src.free()
			continue
		for mi in src.find_children("*", "MeshInstance3D", true, false):
			var m := mi as MeshInstance3D
			if m.mesh == null or not _shown(src, m):
				continue
			var rel := _rel(src, m)
			var mesh: Mesh = m.mesh
			var need := m.material_override != null
			for s in mesh.get_surface_count():
				if m.get_surface_override_material(s) != null:
					need = true
			if need and mesh is ArrayMesh:   # the scene's overrides baked into a copy of the mesh (a MultiMesh has one material set)
				mesh = (mesh as ArrayMesh).duplicate()
				for s in mesh.get_surface_count():
					(mesh as ArrayMesh).surface_set_material(s, m.get_active_material(s))
			var mm := MultiMesh.new()
			mm.transform_format = MultiMesh.TRANSFORM_3D
			mm.mesh = mesh
			mm.instance_count = xfs.size()
			for i in xfs.size():
				mm.set_instance_transform(i, (xfs[i] as Transform3D) * rel)
			var mmi := MultiMeshInstance3D.new()
			mmi.name = "MM_%s_%s" % [key.get_basename(), m.name]
			mmi.multimesh = mm
			mmi.cast_shadow = m.cast_shadow
			add_child(mmi)
			mm_n += 1
			mm_surf += mesh.get_surface_count()
		src.free()
	if use_coll and merge_on():
		_build_chunks()
	if use_coll:   # EDGECAPS_V68 anvil (edgecaps_v68: stair ramps on the walk-only layer 512 + rounded box edges)
		load("res://fps/v68/edgecaps/edgecaps.gd").apply(self, "anvil_v68", _ec68_places)   # EDGECAPS_V68 anvil
	# the reserved N/E/S/W big-gun hexes stay empty
	var intr := 0
	for rh in cfg.get("reserved_hexes", []):
		var c := Vector2(float(rh["x"]), float(rh["z"]))
		for w in cfg["walls"]:
			if Vector2(float(w["pos"]["x"]), float(w["pos"]["z"])).distance_to(c) < HEX_IN_R:
				intr += 1
		for b in cfg["buildings"]:
			for ca in b.get("cells_axial", []):
				if Array(ca) == Array(rh["axial"]):
					intr += 1
	stats = {"mode": mode, "only": only, "buildings": nb, "building_surfaces": b_surf, "building_live_meshes": b_live, "parts": parts, "kinds": groups.size(), "multimeshes": mm_n, "mm_surfaces": mm_surf,
			"part_nodes": node_n, "reserved_intrusions": intr, "ground_min": snappedf(gmin, 0.01), "ground_max": snappedf(gmax, 0.01),
			"layout_ground": float(cfg.get("ground_y_m", 0.0)), "ms": (Time.get_ticks_usec() - t0) / 1000,
			"coll": use_coll, "coll_bodies": bodies_n, "coll_shapes": shapes_n, "coll_merge": merge_stats, "park_shift": park_shift(), "start": start_xz()}
	print("ANVIL layout ", stats)


## the nodes any AnimationPlayer in the scene moves (their meshes stay live: doors, lifts, the radar, the Command tower)
## Step 4.1: Firebase Command's three gun mounts (fps/v67/s4g/autoturret.gd) turn in play, so their nodes stay live merge anchors like the animated ones:
## each gun's baked meshes ride its YAW/PITCH node. (PITCH_* and YAW_MAIN are also in the GLB's own animations; YAW_AA_E/W are not.)
const LIVE_GUN_NODES := ["YAW_MAIN", "PITCH_MAIN", "YAW_AA_E", "PITCH_AA_E", "YAW_AA_W", "PITCH_AA_W"]
## Step 4.4: the two captured minigun nests on Firebase Command (no gun code ever drove them; their 26 COL_MG_* boxes are gone from
## data/v66/desert/anvil_collision_art.json, so their art goes too: nothing left to see that bodies and rounds would pass through)
const RETIRED_NODES := ["MG_E_CAPTURED_B5", "MG_W_CAPTURED_B5"]


func _drop_retired(root: Node) -> void:
	for nm in RETIRED_NODES:
		var n := root.find_child(nm, true, false)
		if n != null:
			n.get_parent().remove_child(n)
			n.free()


func _animated(root: Node) -> Dictionary:
	var out := {}
	for nm in LIVE_GUN_NODES:
		var gn := root.find_child(nm, true, false)
		if gn != null:
			out[gn] = true
	for apn in root.find_children("*", "AnimationPlayer", true, false):
		var ap := apn as AnimationPlayer
		var base := ap.get_node_or_null(ap.root_node)
		if base == null:
			continue
		for an in ap.get_animation_list():
			var a := ap.get_animation(an)
			for t in a.get_track_count():
				var np := a.track_get_path(t)
				var n := base.get_node_or_null(NodePath(String(np).split(":")[0]))
				if n != null:
					out[n] = true
	return out


func _anchor(root: Node3D, n: Node, moving: Dictionary) -> Node3D:
	var c := n
	while c != null and c != root:
		if moving.has(c) and c is Node3D:
			return c as Node3D
		c = c.get_parent()
	return root


## meshes (each with its place under root) baked into one ArrayMesh, one surface per material
func _bake(root: Node3D, mis: Array) -> ArrayMesh:
	var by_mat := {}
	var order: Array = []
	for mi in mis:
		var m := mi as MeshInstance3D
		var rel := _rel(root, m)
		for s in m.mesh.get_surface_count():
			if m.mesh.surface_get_primitive_type(s) != Mesh.PRIMITIVE_TRIANGLES:
				continue
			var mat := m.get_active_material(s)
			if not by_mat.has(mat):
				by_mat[mat] = SurfaceTool.new()
				order.append(mat)
			(by_mat[mat] as SurfaceTool).append_from(m.mesh, s, rel)
	if OS.get_environment("REACH_ANVIL_LAYOUT_NOLOD") != "":   # measurement arm only: the bake without LODs (the first merged pass)
		var am := ArrayMesh.new()
		for mat in order:
			var st: SurfaceTool = by_mat[mat]
			st.set_material(mat)
			am = st.commit(am)
		return am
	var im := ImporterMesh.new()   # the bake keeps LODs, as the imported meshes had them (without, the merged pass drew 2.4x the triangles)
	for mat in order:
		im.add_surface(Mesh.PRIMITIVE_TRIANGLES, (by_mat[mat] as SurfaceTool).commit_to_arrays(), [], {}, mat)
	im.generate_lods(25.0, 60.0, [])
	return im.get_mesh()


func _scene(glb: String) -> PackedScene:
	var f := glb.get_file()
	for d in DIRS:
		if ResourceLoader.exists(d + f):
			return load(FBV.asset(d + f)) as PackedScene
	return null


## the Placement rule at connected ends: a wall's tip shortened (X 0.4 about x = +-7.5); a gate's tip hidden
func _tips(root: Node3D, conn: Dictionary, gate: bool) -> void:
	for side in ["W", "E"]:
		if not bool(conn.get(side, false)):
			continue
		var tip := root.find_child("TIP_" + side, true, false) as Node3D
		if tip == null:
			continue
		if gate:
			tip.visible = false
		else:
			var piv := TIP_PIVOT * (-1.0 if side == "W" else 1.0)
			tip.transform = Transform3D(Basis.from_scale(Vector3(TIP_SCALE, 1, 1)), Vector3(piv * (1.0 - TIP_SCALE), 0, 0)) * tip.transform


func _shown(root: Node, n: Node) -> bool:
	var c := n
	while c != null and c != root:
		if c is Node3D and not (c as Node3D).visible:
			return false
		c = c.get_parent()
	return true


func _rel(root: Node3D, n: Node3D) -> Transform3D:
	var xf := Transform3D.IDENTITY
	var c: Node = n
	while c != null and c != root:
		xf = (c as Node3D).transform * xf
		c = c.get_parent()
	return xf


# ---------------------------------------------------------------- J-34R: the art's own collision, one shape per art box

func _ring_body(ring: String) -> StaticBody3D:
	if not ring_bodies.has(ring):
		var rb := StaticBody3D.new()
		rb.name = "AnvilRing_" + ring
		rb.collision_layer = 1
		add_child(rb)
		ring_bodies[ring] = rb
		bodies_n += 1
	return ring_bodies[ring]


## every art box of one piece (anvil_collision_art.json) into body at xf (the piece's place in the body's frame)
func _add_shapes(body: StaticBody3D, glb: String, xf: Transform3D) -> void:
	var rows: Array = coll.get("pieces", {}).get(glb, [])
	if rows.is_empty():
		push_warning("ANVIL: no collision rows for " + glb)
		return
	for i in rows.size():
		var r: Dictionary = rows[i]
		var ck := glb + "#" + str(i)
		var sh: Shape3D = _shape_cache.get(ck, null)
		var local := Transform3D.IDENTITY
		if r.has("drop"):   # V68 TOWERCOLL: no art inside the old box
			continue
		if r.has("t"):   # V68 TOWERCOLL: the art's own triangles (static concave, both faces)
			if sh == null:
				var cp68 := ConcavePolygonShape3D.new()
				var fv68 := PackedVector3Array()
				var t68: Array = r["t"]
				for k68 in range(0, t68.size(), 3):
					fv68.append(Vector3(float(t68[k68]), float(t68[k68 + 1]), float(t68[k68 + 2])))
				cp68.set_faces(fv68)
				cp68.backface_collision = true
				sh = cp68
		elif r.has("p"):
			if sh == null:
				var pts := PackedVector3Array()
				var p: Array = r["p"]
				for k in range(0, p.size(), 3):
					pts.append(Vector3(float(p[k]), float(p[k + 1]), float(p[k + 2])))
				var cv := ConvexPolygonShape3D.new()
				cv.points = pts
				sh = cv
		else:
			var x: Array = r["x"]
			var c: Array = r["c"]
			local = Transform3D(Basis(Vector3(float(x[0]), float(x[1]), float(x[2])), Vector3(float(x[3]), float(x[4]), float(x[5])), Vector3(float(x[6]), float(x[7]), float(x[8]))),
					Vector3(float(c[0]), float(c[1]), float(c[2])))
			if sh == null:
				var bx := BoxShape3D.new()
				bx.size = Vector3(float(r["s"][0]), float(r["s"][1]), float(r["s"][2]))
				sh = bx
		_shape_cache[ck] = sh
		var ow := body.create_shape_owner(body)
		body.shape_owner_add_shape(ow, sh)
		body.shape_owner_set_transform(ow, xf * local)
		shapes_n += 1


## V67S4b ANVILCOLLMERGE: every art box of one wall piece as 12 triangles into its chunk (cell of the piece's origin, in the layout's frame)
func _add_faces(glb: String, xf: Transform3D) -> void:
	var rows: Array = coll.get("pieces", {}).get(glb, [])
	if rows.is_empty():
		push_warning("ANVIL: no collision rows for " + glb)
		return
	var ch := float(OS.get_environment("REACH_ANVILCOLLMERGE_CHUNK")) if OS.get_environment("REACH_ANVILCOLLMERGE_CHUNK") != "" else 40.0
	var cell := Vector2i(floori(xf.origin.x / ch), floori(xf.origin.z / ch))
	if not wall_faces.has(cell):
		wall_faces[cell] = PackedVector3Array()
	var f: PackedVector3Array = wall_faces[cell]
	for r in rows:
		if r.has("p"):   # no convex rows in the R4 wall kit today; kept exact on a ring body if one appears
			var body := _ring_body("convex")
			var cv := ConvexPolygonShape3D.new()
			var pts := PackedVector3Array()
			var p: Array = r["p"]
			for k in range(0, p.size(), 3):
				pts.append(Vector3(float(p[k]), float(p[k + 1]), float(p[k + 2])))
			cv.points = pts
			var ow := body.create_shape_owner(body)
			body.shape_owner_add_shape(ow, cv)
			body.shape_owner_set_transform(ow, xf)
			shapes_n += 1
			continue
		var x: Array = r["x"]
		var c: Array = r["c"]
		var t := xf * Transform3D(Basis(Vector3(float(x[0]), float(x[1]), float(x[2])), Vector3(float(x[3]), float(x[4]), float(x[5])), Vector3(float(x[6]), float(x[7]), float(x[8]))),
				Vector3(float(c[0]), float(c[1]), float(c[2])))
		var h := Vector3(float(r["s"][0]), float(r["s"][1]), float(r["s"][2])) * 0.5
		var v: Array = []
		for i in 8:
			v.append(t * Vector3(h.x * (1 if i & 1 else -1), h.y * (1 if i & 2 else -1), h.z * (1 if i & 4 else -1)))
		for q in [[0, 1, 3, 2], [4, 6, 7, 5], [0, 4, 5, 1], [2, 3, 7, 6], [0, 2, 6, 4], [1, 5, 7, 3]]:
			for j in [0, 1, 2, 0, 2, 3]:
				f.push_back(v[q[j]])
		shapes_n += 1
	wall_faces[cell] = f


func _build_chunks() -> void:
	var tris := 0
	for cell in wall_faces:
		var sh := ConcavePolygonShape3D.new()
		sh.backface_collision = true   # both sides solid: a body that starts inside a wall face is still stopped (as the box was)
		sh.set_faces(wall_faces[cell])
		var b := StaticBody3D.new()
		b.name = "AnvilWallChunk_%d_%d" % [cell.x, cell.y]
		b.collision_layer = 1
		add_child(b)
		var ow := b.create_shape_owner(b)
		b.shape_owner_add_shape(ow, sh)
		bodies_n += 1
		tris += (wall_faces[cell] as PackedVector3Array).size() / 3
	merge_stats = {"chunks": wall_faces.size(), "triangles": tris}
	wall_faces.clear()


## J-34 draw cut: a building's shadow comes from ONE shadows-only mesh (every merged part, one surface, LODs) instead of each part's surfaces in every
## shadow split; the parts stop casting. REACH_ANVIL_SHADOWPROXY=off: the J-22 picture (measurement arm).
func _shadow_proxy(inst: Node3D, mmis: Array) -> void:
	var st := SurfaceTool.new()
	var n := 0
	for mi in mmis:
		var m := mi as MeshInstance3D
		if m.mesh == null:
			continue
		var rel := _rel(inst, m)
		for si in m.mesh.get_surface_count():
			if m.mesh.surface_get_primitive_type(si) == Mesh.PRIMITIVE_TRIANGLES:
				st.append_from(m.mesh, si, rel)
				n += 1
	if n == 0:
		return
	var im := ImporterMesh.new()
	im.add_surface(Mesh.PRIMITIVE_TRIANGLES, st.commit_to_arrays())
	im.generate_lods(25.0, 60.0, [])
	var px := MeshInstance3D.new()
	px.name = "AnvilShadow"
	px.mesh = im.get_mesh()
	px.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
	inst.add_child(px)
	for mi in mmis:
		(mi as MeshInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
