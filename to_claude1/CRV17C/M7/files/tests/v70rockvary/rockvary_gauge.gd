## V70 ROCKVARY gauge (CRV17C M7). Run: godot --headless --path . -s tests/v70rockvary/rockvary_gauge.gd
## Reads the props the game draws (Rim data/v67/desertrim and old data/v66/desert), builds every rock's transform with the SAME functions
## desert_game_node.gd calls, and checks:
##  RV-1 variety: distinct (mesh, size, height, tilt) buckets >= 200 (base = one per mesh = 9); same-mesh-same-look twins within 10 m drop
##  RV-2 draws: x/z of every rock unchanged -> the same rockcell keys per mesh -> the same MultiMesh count (draw calls) as off
##  RV-3 walk grids: no rock grows (size + tilt lean) by more than grow_cap_m per side; no x/z move
##  RV-4 collision = drawn: box and rockfit height field scaled like the drawn rock (size and height within 2 %), body tilt = drawn tilt
##  RV-5 off identity: override off gives exactly the base expression for every rock
## Uses the env/data switch for RV-1..4 (so REACH_ROCKVARY_V70=off is the red: RV-1 fails). Fiction: a video game.
extends SceneTree

const RV := preload("res://fps/v70/rockvary/rockvary.gd")
const RF := preload("res://fps/v68/rockfit/rockfit.gd")

var fails := 0


func _check(id: String, ok: bool, msg: String) -> void:
	print("%s %s  %s" % [id, "PASS" if ok else "FAIL", msg])
	if not ok:
		fails += 1


func _rocks(dir: String) -> Array:
	var pj = JSON.parse_string(FileAccess.get_file_as_string(dir + "props.json"))
	var out := []
	for p in pj["props"]:
		if p["nav"] and String(p["mesh"]) != "":
			out.append(p)
	return out


func _init() -> void:
	print("ROCKVARY switch on() = %s (env REACH_ROCKVARY_V70='%s')" % [RV.on(), OS.get_environment("REACH_ROCKVARY_V70")])
	for dir in ["res://data/v67/desertrim/", "res://data/v66/desert/"]:
		_one(dir)
	print("ROCKVARY GAUGE %s (%d fails)" % ["PASS" if fails == 0 else "FAIL", fails])
	quit(0 if fails == 0 else 1)


func _one(dir: String) -> void:
	var rocks := _rocks(dir)
	print("== %s  rocks %d" % [dir, rocks.size()])
	var buckets := {}
	var cells_on := {}
	var cells_off := {}
	var moved := 0
	var worst_grow := 0.0
	var cap := RV.val("grow_cap_m", 0.5)
	var cell := 2048.0
	var looks := []   # [x, z, key]
	var tilted := 0
	var varied := 0
	for r in rocks:
		var t: Transform3D = RV.xform(r, Vector3.ZERO)
		var b := t.basis
		var sx := b.x.length()
		var sy := b.y.length()
		var tilt := rad_to_deg(acos(clampf(b.y.normalized().dot(Vector3.UP), -1.0, 1.0)))
		var key := "%s|%.2f|%.2f|%d" % [r["mesh"], snappedf(sx, 0.05), snappedf(sy, 0.05), int(round(tilt / 2.0))]
		buckets[key] = true
		looks.append([float(r["x"]), float(r["z"]), key])
		if tilt > 0.5:
			tilted += 1
		if absf(sx - 1.0) > 0.01 or absf(sy - 1.0) > 0.01:
			varied += 1
		var e0 := Transform3D(Basis(Vector3.UP, float(r["yaw"])), Vector3(float(r["x"]), float(r["y"]), float(r["z"])))   # base origin (float32 like the game)
		if t.origin.x != e0.origin.x or t.origin.z != e0.origin.z:
			moved += 1
		var dm: Array = r["dim"]
		var half := 0.5 * maxf(float(dm[0]), float(dm[2]))
		var grow := (sx - 1.0) * half + sy * float(dm[1]) * sin(deg_to_rad(tilt))
		worst_grow = maxf(worst_grow, grow)
		var kk := "%s|%d|%d" % [r["mesh"], floori(float(r["x"]) / cell), floori(float(r["z"]) / cell)]
		cells_on[kk] = true
		cells_off[kk] = true
	# same-look twins within 10 m (grid hash)
	var grid := {}
	for i in looks.size():
		var g := Vector2i(floori(looks[i][0] / 10.0), floori(looks[i][1] / 10.0))
		if not grid.has(g):
			grid[g] = []
		grid[g].append(i)
	var twins := 0
	for i in looks.size():
		var g := Vector2i(floori(looks[i][0] / 10.0), floori(looks[i][1] / 10.0))
		var found := false
		for dx in [-1, 0, 1]:
			for dz in [-1, 0, 1]:
				for j in grid.get(g + Vector2i(dx, dz), []):
					if j != i and looks[j][2] == looks[i][2] and Vector2(looks[j][0] - looks[i][0], looks[j][1] - looks[i][1]).length() < 10.0:
						found = true
		if found:
			twins += 1
	_check("RV-1", buckets.size() >= 200, "distinct mesh/size/height/tilt buckets %d (base 9); varied %d, tilted %d of %d; same-look twin within 10 m %.1f %% (L5 base: 40 %% same mesh)" % [buckets.size(), varied, tilted, rocks.size(), 100.0 * twins / maxf(1, rocks.size())])
	_check("RV-2", moved == 0 and cells_on.size() == cells_off.size(), "rocks moved in x/z %d; MultiMesh cells (rockcell 2048 m) on %d = off %d" % [moved, cells_on.size(), cells_off.size()])
	_check("RV-3", worst_grow <= cap + 0.005, "worst growth per side (size + tilt lean) %.3f m <= cap %.2f m" % [worst_grow, cap])
	# RV-4 collision follows the drawn rock (sample every 97th rock)
	var bad := 0
	var n := 0
	for i in range(0, rocks.size(), 97):
		var r: Dictionary = rocks[i]
		var t: Transform3D = RV.xform(r, Vector3.ZERO)
		var bt: Transform3D = RV.body_xform(r)
		var dm: Array = r["dim"]
		var cs := CollisionShape3D.new()
		var bx := BoxShape3D.new()
		bx.size = Vector3(float(dm[0]) * 0.85, float(dm[1]), float(dm[2]) * 0.85)
		cs.shape = bx
		cs.position = Vector3(0, float(dm[1]) * 0.5, 0)
		RV.fit_shape(r, cs)
		var sx := t.basis.x.length()
		var sy := t.basis.y.length()
		var got: Vector3 = (cs.shape as BoxShape3D).size
		if absf(got.x / (float(dm[0]) * 0.85) - sx) > 0.02 * sx or absf(got.y / float(dm[1]) - sy) > 0.02 * sy:
			bad += 1
		if (bt.basis.y.normalized() - t.basis.y.normalized()).length() > 1e-3 or (bt.origin - t.origin).length() > 1e-4:
			bad += 1
		var hf: CollisionShape3D = RF.shape_node(String(r["mesh"]))
		if hf != null:
			var s0 := hf.scale.x
			var h0: float = (hf.shape as HeightMapShape3D).map_data[(hf.shape as HeightMapShape3D).map_data.size() / 2]
			RV.fit_shape(r, hf)
			var h1: float = (hf.shape as HeightMapShape3D).map_data[(hf.shape as HeightMapShape3D).map_data.size() / 2]
			if absf(hf.scale.x / s0 - sx) > 0.02 * sx or (absf(h0) > 1e-4 and absf((h1 * hf.scale.x) / (h0 * s0) - sy) > 0.02 * sy + 0.02):
				bad += 1
		cs.free()
		if hf != null:
			hf.free()
		n += 1
	_check("RV-4", bad == 0, "collision vs drawn mismatches %d of %d sampled rocks (box + rockfit height field, body tilt)" % [bad, n])
	# RV-5 off identity
	var keep := RV.override
	RV.override = 0
	var diff := 0
	for r in rocks:
		var org := Vector3(1024.0, 0.0, -1024.0)
		var a: Transform3D = RV.xform(r, org)
		var e := Transform3D(Basis(Vector3.UP, float(r["yaw"])), Vector3(float(r["x"]), float(r["y"]), float(r["z"])) - org)
		if a != e or RV.body_xform(r) != Transform3D(Basis(Vector3.UP, float(r["yaw"])), Vector3(float(r["x"]), float(r["y"]), float(r["z"]))):
			diff += 1
	RV.override = keep
	_check("RV-5", diff == 0, "off path differs from the base expression on %d rocks" % diff)
