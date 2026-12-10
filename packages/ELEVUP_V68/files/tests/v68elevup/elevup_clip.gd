## V68 ELEVUP clip probe (fiction: a video game). For each MAD tank model: does the barrel (its node and children) cut into the rest of the model
## (turret, hull) at the new top elevation more than it already does at rest / at the old top? Physics shapes only, no rendering.
## Each barrel mesh = its convex hull; every other mesh = a two-sided trimesh. Per pitch: contacts and the deepest pair per other mesh.
## Prints  CLIP <actor> <barrel mesh> vs <mesh>: rest d0 / old d1 / new d2  and  ELEVUP-CLIP <actor> CLEAR|NEWCONTACT (new adds > tol_m over max(rest, old)); a report, not a gate.
## Env ELEVUP_CLIP_ADD_DEG (default 22), ELEVUP_CLIP_TOL (0.05 m), ELEVUP_CLIP_ROWS (comma list), ELEVUP_CLIP_SWEEP=1 prints the first pitch (0.5 deg steps) where new contact appears.
extends SceneTree
var ROWS := ["scorpion", "rhino", "grizzly", "wolverine", "cobra", "elephant"]
var fails := 0

func _initialize() -> void:
	_run.call_deferred()

func _row(actor: String) -> Dictionary:
	return JSON.parse_string(FileAccess.get_file_as_string("res://data/v65/vehicles/%s.json" % actor))

func _depths(space, barrel_meshes: Array, owners: Dictionary) -> Dictionary:
	var out := {}
	for bm in barrel_meshes:
		var shp: Shape3D = (bm as MeshInstance3D).mesh.create_convex_shape(true, false)
		var q := PhysicsShapeQueryParameters3D.new()
		q.shape = shp
		q.transform = (bm as Node3D).global_transform
		q.collision_mask = 0xFFFFFFFF
		q.margin = 0.0
		var pts: Array = space.collide_shape(q, 512)
		var i := 0
		while i + 1 < pts.size():
			var a: Vector3 = pts[i]
			var b: Vector3 = pts[i + 1]
			var d: float = a.distance_to(b)
			i += 2
		# which mesh: one query per layer bit (each other mesh sits on bit i % 32); the deepest pair per mesh name
		for bit in 32:
			q.collision_mask = 1 << bit
			var pb: Array = space.collide_shape(q, 512)
			if pb.is_empty():
				continue
			var j := 0
			var dm := 0.0
			while j + 1 < pb.size():
				dm = maxf(dm, (pb[j] as Vector3).distance_to(pb[j + 1]))
				j += 2
			var key := "%s vs %s" % [bm.name, String(owners.get(bit, "bit%d" % bit))]
			out[key] = maxf(float(out.get(key, 0.0)), dm)
	return out

## ELEVUP_MODEL=actor=res://path.glb (e.g. the Badger R9) swaps one row's model for the check
func _model(actor: String, path: String) -> String:
	var o := OS.get_environment("ELEVUP_MODEL")
	if o.begins_with(actor + "="):
		return o.substr(actor.length() + 1)
	return path

func _run() -> void:
	var add := deg_to_rad(float(OS.get_environment("ELEVUP_CLIP_ADD_DEG")) if OS.get_environment("ELEVUP_CLIP_ADD_DEG") != "" else 22.0)
	var tol := float(OS.get_environment("ELEVUP_CLIP_TOL")) if OS.get_environment("ELEVUP_CLIP_TOL") != "" else 0.05
	if OS.get_environment("ELEVUP_CLIP_ROWS") != "":
		ROWS = Array(OS.get_environment("ELEVUP_CLIP_ROWS").split(","))
	for actor in ROWS:
		var r := _row(actor)
		var g: Dictionary = (r.weapons as Array)[0]
		var scn = (load(_model(actor, String(r.model.path))) as PackedScene).instantiate()
		var holder := Node3D.new()
		root.add_child(holder)
		holder.add_child(scn)
		var turret: Node3D = scn.find_child(String(g.turret), true, false)
		var barrel: Node3D = scn.find_child(String(g.barrel), true, false)
		if barrel == null or turret == null:
			print("ELEVUP-CLIP %s SKIP no %s/%s" % [actor, g.turret, g.barrel])
			holder.queue_free()
			continue
		var bms: Array = []
		if barrel is MeshInstance3D:
			bms.append(barrel)
		bms.append_array(barrel.find_children("*", "MeshInstance3D", true, false))
		var owners := {}
		for m in scn.find_children("*", "MeshInstance3D", true, false):
			if m in bms or (m as MeshInstance3D).mesh == null:
				continue
			if (m as Node3D).get_parent() == barrel or barrel.is_ancestor_of(m):
				continue
			var sb := StaticBody3D.new()
			var cs := CollisionShape3D.new()
			var tri := (m as MeshInstance3D).mesh.create_trimesh_shape() as ConcavePolygonShape3D
			if tri == null:
				continue
			tri.backface_collision = true
			cs.shape = tri
			sb.add_child(cs)
			holder.add_child(sb)
			sb.global_transform = (m as Node3D).global_transform
			var bit := owners.size() % 32
			sb.collision_layer = 1 << bit
			owners[bit] = (String(owners[bit]) + "+" if owners.has(bit) else "") + String(m.name)
		await physics_frame
		await physics_frame
		var space = holder.get_world_3d().direct_space_state
		var old := float(g.pitch_max)
		var res := {}
		for tag in ["rest", "old", "new"]:
			var p: float = 0.0 if tag == "rest" else old if tag == "old" else old + add
			barrel.rotation.x = -p
			res[tag] = _depths(space, bms, owners)
		var bad := 0
		var keys := {}
		for t in res:
			for k in res[t]:
				keys[k] = true
		for k in keys:
			var d0 := float(res.rest.get(k, 0.0))
			var d1 := float(res.old.get(k, 0.0))
			var d2 := float(res.new.get(k, 0.0))
			var grew: bool = d2 > maxf(d0, d1) + tol
			if grew:
				bad += 1
			print("CLIP %s %s: rest %.3f / old %.3f / new %.3f m%s" % [actor, k, d0, d1, d2, "  <-- NEW" if grew else ""])
		if OS.get_environment("ELEVUP_CLIP_SWEEP") == "1":
			var first := -1.0
			var base_keys := {}
			for k in res.old:
				base_keys[k] = maxf(float(res.rest.get(k, 0.0)), float(res.old[k]))
			var p := old
			while p <= old + add + 0.0001:
				barrel.rotation.x = -p
				var dd := _depths(space, bms, owners)
				for k in dd:
					if float(dd[k]) > float(base_keys.get(k, 0.0)) + tol:
						first = p
						break
				if first >= 0.0:
					break
				p += deg_to_rad(0.5)
			print("CLIPSWEEP %s first new contact at %s (old top %.1f deg, new top %.1f deg)" % [actor, ("%.1f deg" % rad_to_deg(first)) if first >= 0.0 else "none", rad_to_deg(old), rad_to_deg(old + add)])
		print("ELEVUP-CLIP %s %s barrel %s (%d meshes) old top %.1f deg new top %.1f deg, %d new contact pairs" % [actor, "CLEAR" if bad == 0 else "NEWCONTACT", barrel.name, bms.size(), rad_to_deg(old), rad_to_deg(old + add), bad])
		if bad > 0:
			fails += 1
		holder.queue_free()
		await process_frame
	print("ELEVUP-CLIP REPORT %d of %d models touch more at the new top (judge with the side views: hidden inside the turret, or poking out)" % [fails, ROWS.size()])
	quit(0)
