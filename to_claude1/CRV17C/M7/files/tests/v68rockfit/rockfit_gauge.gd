## V68 ROCKFIT gauge (rockfit_v68). Fiction: a video game.
## Boots the real desert row, picks RF_PER rocks of every kind (props.json order, gentle ground), lets the game build their collision bodies
## (the player's body is moved next to them), and lays the DRAWN rock (the same mesh and transform the MultiMesh draws, as a triangle body on a
## spare layer) beside it. Straight-down rays every 0.25 m over each rock's footprint (+1 m) compare:
##   collision top  = first hit on layer 1 (the ground tiles + the rock's body)
##   drawn top      = max(sand from the sampler, drawn rock)
## Rows:
##   RF-SHELF  collision standing > 0.3 m above anything drawn. Boulders + outcrops (what wheels and tracks meet): <= 0.10 m2 per rock and no spot
##             over 1.0 m (old box: 2.6-117 m2 per rock, 1.2-6.4 m). Cliffs: <= 0.2 % of the drawn rock's area (old box: about 25 %; what is left
##             is thin flute crevices a height field bridges)
##   RF-MISS   drawn rock > 0.5 m above the collision: <= 25 % of the drawn rock's area above the sand (the rock is still solid)
##   RF-BUILT  every tested rock got its fitted shape (rockfit stats), none fell back to the box
## RF_MODE on (default) | off. Reds: off, REACH_ROCKFIT_CONTROL=box (RF-SHELF must FAIL).
extends SceneTree
const Terrain := preload("res://sim/v66/desert/terrain.gd")
var demo
var dg = null
var fails := 0
var mode := "on"
const DRAWN_LAYER := 1 << 19

func _initialize() -> void:
	mode = OS.get_environment("RF_MODE") if OS.get_environment("RF_MODE") != "" else "on"
	if OS.get_environment("REACH_ROCKFIT_V68") == "":
		OS.set_environment("REACH_ROCKFIT_V68", "off" if mode == "off" else "on")
	var doc = JSON.parse_string(FileAccess.get_file_as_string("res://data/ui/tests_menu_v59.json"))
	for r in load("res://tests/v67net/net_row.gd")._rows(doc):
		if String(r.get("id", "")) == "v66_desert_play_medium":
			for k in (r.get("env", {}) as Dictionary):
				if OS.get_environment(String(k)) == "":
					OS.set_environment(String(k), String(r.env[k]))
	root.size = Vector2i(1280, 720)
	demo = (load("res://fps/scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(demo)
	create_timer(600.0).timeout.connect(func(): _end("watchdog"))
	_run.call_deferred()

func _gate(name: String, ok: bool, detail: String) -> void:
	print("%s %s  %s" % [name, "PASS" if ok else "FAIL", detail])
	if not ok:
		fails += 1

func _end(why: String) -> void:
	print("RF ended by %s, mode %s control '%s' switch %s" % [why, mode, OS.get_environment("REACH_ROCKFIT_CONTROL"), OS.get_environment("REACH_ROCKFIT_V68")])
	print("ROCKFIT %s (%d failed)" % ["PASS" if fails == 0 and why == "done" else "FAIL", fails])
	quit(0 if fails == 0 and why == "done" else 1)

func _loaded() -> bool:
	var dl = root.find_child("DesLoadV66", true, false)
	if dl == null:
		return bool(demo.get("desert_v66"))
	var sc = dl.get("screen")
	return sc == null or not is_instance_valid(sc) or bool(sc.get("lifted"))

func _frames(n: int) -> void:
	for i in n:
		await physics_frame

func _find_dg(n: Node):
	var s = n.get_script()
	if s != null and String(s.resource_path).ends_with("desert_game_node.gd"):
		return n
	for c in n.get_children():
		var r = _find_dg(c)
		if r != null:
			return r
	return null

var _src_cache := {}
func _src(mesh_name: String) -> MeshInstance3D:
	if _src_cache.has(mesh_name):
		return _src_cache[mesh_name]
	var path := "res://assets/candidates/astra/dfb01_r1/%s.glb" % mesh_name
	var inst: Node = (load(path) as PackedScene).instantiate()
	var mi := inst.find_children("*", "MeshInstance3D", true, false)[0] as MeshInstance3D
	_src_cache[mesh_name] = mi
	return mi

func _run() -> void:
	var t0 := Time.get_ticks_msec()
	while not _loaded() and Time.get_ticks_msec() - t0 < 240000:
		await process_frame
	load("res://tests/v66common/unpause_v66.gd").unpause(demo)
	demo.set_paused(false)
	await _frames(60)
	Terrain.load_map()
	dg = _find_dg(root)
	if dg == null:
		_gate("RF-SETUP", false, "no desert node")
		_end("done")
		return
	var RF = load("res://fps/v68/rockfit/rockfit.gd") if ResourceLoader.exists("res://fps/v68/rockfit/rockfit.gd") else null
	print("RF switch on() = %s" % (str(RF.on()) if RF != null else "no module"))
	var per := int(OS.get_environment("RF_PER")) if OS.get_environment("RF_PER") != "" else 4
	# pick rocks: per kind, the first `per` (props order) on ground under 8 deg with no other rock within 12 m of its centre
	var rl: Array = dg.rock_list
	var by_kind := {}
	for i in rl.size():
		var r: Dictionary = rl[i]
		var mn := String(r["mesh"])
		if (by_kind.get(mn, []) as Array).size() >= per:
			continue
		var x := float(r["x"]); var z := float(r["z"])
		if Terrain.slope_deg(x, z) > 8.0:
			continue
		var lonely := true
		var gk := Vector2i(int(floor(x / 100.0)), int(floor(z / 100.0)))
		for gx in range(gk.x - 1, gk.x + 2):
			for gz in range(gk.y - 1, gk.y + 2):
				for j in dg.rock_grid.get(Vector2i(gx, gz), []):
					if j != i and Vector2(float(rl[j]["x"]) - x, float(rl[j]["z"]) - z).length() < 12.0 + 0.5 * float((r["dim"] as Array)[0]):
						lonely = false
		if not lonely:
			continue
		if not by_kind.has(mn):
			by_kind[mn] = []
		by_kind[mn].append(i)
	var pl: Node3D = demo.player
	var tot_shelf := 0.0
	var low_shelf := 0.0
	var low_n := 0
	var low_worst := 0.0
	var cliff_shelf := 0.0
	var cliff_drawn := 0.0
	var worst_shelf := 0.0
	var worst_at := ""
	var n_rocks := 0
	var miss_a := 0.0
	var drawn_a := 0.0
	var kinds := by_kind.keys()
	kinds.sort()
	var fitted0: int = int(RF.stats.fitted) if RF != null else 0
	for mn in kinds:
		var k_shelf := 0.0
		var k_worst := 0.0
		var k_miss := 0.0
		var k_drawn := 0.0
		for i in by_kind[mn]:
			var r: Dictionary = rl[i]
			var x := float(r["x"]); var z := float(r["z"])
			pl.global_position = Vector3(x + 40.0, Terrain.height_at(x + 40.0, z) + 60.0, z)
			dg.collide.refresh()
			dg._rock_bodies()
			await _frames(3)
			var src := _src(mn)
			var xf := Transform3D(Basis(Vector3.UP, float(r["yaw"])), Vector3(x, float(r["y"]), z)) * src.transform
			if load("res://fps/v70/rockvary/rockvary.gd").on():   # V70 ROCKVARY (CRV17C M7): lay the rock as the game draws it (its own size, shape, tilt, sink)
				xf = load("res://fps/v70/rockvary/rockvary.gd").xform(r, Vector3.ZERO) * src.transform
			var ref := StaticBody3D.new()
			ref.collision_layer = DRAWN_LAYER
			ref.collision_mask = 0
			var cs := CollisionShape3D.new()
			var cp := ConcavePolygonShape3D.new()
			cp.set_faces(src.mesh.get_faces())
			cp.backface_collision = true
			cs.shape = cp
			ref.add_child(cs)
			root.add_child(ref)
			ref.global_transform = xf
			await _frames(2)
			var space := pl.get_world_3d().direct_space_state
			var dm: Array = r["dim"]
			var ext := 0.5 * maxf(float(dm[0]), float(dm[2])) + 1.0
			var shelf_a := 0.0
			var cell := 0.25
			var q := PhysicsRayQueryParameters3D.new()
			q.collide_with_areas = false
			q.exclude = [pl.get_rid()]
			var u := -ext
			while u <= ext:
				var v := -ext
				while v <= ext:
					var px := x + u
					var pz := z + v
					var g := Terrain.height_at(px, pz)
					var top := float(r["y"]) + float(dm[1]) + 3.0
					q.from = Vector3(px, top, pz)
					q.to = Vector3(px, g - 2.0, pz)
					q.collision_mask = 1
					var hc := space.intersect_ray(q)
					q.collision_mask = DRAWN_LAYER
					var hd := space.intersect_ray(q)
					var cy: float = (hc.position as Vector3).y if not hc.is_empty() else g
					var rock_y: float = (hd.position as Vector3).y if not hd.is_empty() else -INF
					var seen := maxf(g, rock_y)
					var sh := cy - seen
					if sh > 0.3:
						shelf_a += cell * cell
					if sh > k_worst:
						k_worst = sh
						if sh > worst_shelf:
							worst_shelf = sh
							worst_at = "%s #%d (%.1f, %.1f)" % [mn, i, px, pz]
					if rock_y > g + 0.05:
						k_drawn += cell * cell
						if rock_y - maxf(cy, g) > 0.5:
							k_miss += cell * cell
					v += cell
				u += cell
			ref.queue_free()
			k_shelf += shelf_a
			n_rocks += 1
		print("RF kind %-28s rocks %d  shelf>0.3 m: %.2f m2/rock, worst %.2f m | drawn above sand %.1f m2, drawn rock with no collision >0.5 m: %.1f m2 (%.0f%%)" % [mn, (by_kind[mn] as Array).size(), k_shelf / maxf(1.0, float((by_kind[mn] as Array).size())), k_worst, k_drawn, k_miss, 100.0 * k_miss / maxf(0.01, k_drawn)])
		tot_shelf += k_shelf
		if mn.contains("cliff"):
			cliff_shelf += k_shelf
			cliff_drawn += k_drawn
		else:
			low_shelf += k_shelf
			low_n += (by_kind[mn] as Array).size()
			low_worst = maxf(low_worst, k_worst)
		miss_a += k_miss
		drawn_a += k_drawn
	var per_low := low_shelf / maxf(1.0, float(low_n))
	var cliff_pct := 100.0 * cliff_shelf / maxf(0.01, cliff_drawn)
	_gate("RF-SHELF", per_low <= 0.10 and low_worst <= 1.0 and cliff_pct <= 0.2, "%d rocks of %d kinds. Boulders+outcrops: invisible collision > 0.3 m %.2f m2 per rock, worst %.2f m. Cliffs: %.2f %% of drawn area. Worst anywhere %.2f m at %s" % [n_rocks, kinds.size(), per_low, low_worst, cliff_pct, worst_shelf, worst_at])
	_gate("RF-MISS", miss_a <= 0.25 * drawn_a, "drawn rock above the collision by > 0.5 m: %.1f of %.1f m2 (%.0f%%)" % [miss_a, drawn_a, 100.0 * miss_a / maxf(0.01, drawn_a)])
	var fitted: int = (int(RF.stats.fitted) - fitted0) if RF != null else 0
	_gate("RF-BUILT", RF != null and RF.on() and fitted >= n_rocks and int(RF.stats.box) == 0, "fitted shapes built %d for %d rocks, box fallbacks %s" % [fitted, n_rocks, str(RF.stats.box) if RF != null else "-"])
	_end("done")
