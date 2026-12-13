## V70 RINGSHAPE gauge (ringshape_v70, CRV17C RINGSHAPE). Fiction: a video game.
##   REACH_RINGSHAPE_V70=on  godot --headless --path . --script res://tests/v70ringshape/ringshape_gauge.gd   -> PASS, exit 0
##   REACH_RINGSHAPE_V70=off (the red; also the data default)                                                   -> FAIL, exit 1
##   REACH_RINGSHAPE_V70=on REACH_RINGSHAPE_GAUGE_RED=nofit (red for RS-4: the rows lose "rv", as on a tree without this diff) -> FAIL, exit 1
## On the live desert heights (Rim on), through the props list the game reads (sim/v66/desert/loader.gd json("props.json")):
##  RS-1 every ringshape piece is in the list, today's rows unchanged in count
##  RS-2 no copy-paste: every piece has its own (mesh, size, height, tilt, turn); no same-mesh pair within 60 m whose size and height
##       differ by < 3 % and whose turn differs by < 5 deg
##  RS-3 nothing floats: the bottom of every ground piece (dy 0 in the data; the list keeps the data order) is at or under the ground at its centre and 4 footprint corners
##  RS-4 collision = drawn, for every piece, through the same calls desert_game_node makes (rockvary.gd xform / body_xform / fit_shape):
##       drawn basis = body basis x scale(h, y, h), same origin; the near box after fit_shape = drawn dim x (0.85, 1, 0.85);
##       the drawn size (mesh size x scale) = the "dim" the walk grids and gauges use
extends SceneTree

const BASE := {"dfb_rock_cliff_ramp_R1": [35.0, 11.84, 14.01], "dfb_rock_cliff_flute_R1": [30.0, 11.5, 14.22], "dfb_rock_cliff_brow_R1": [25.0, 11.91, 13.27],
	"dfb_rock_outcrop_stair_R1": [20.0, 7.0, 9.0], "dfb_rock_outcrop_saddle_R1": [15.0, 5.5, 8.0], "dfb_rock_outcrop_keel_R1": [10.0, 3.8, 5.0]}

func _initialize() -> void:
	var L = load("res://sim/v66/desert/loader.gd")
	var RS = load("res://fps/v70/ringshape/ringshape.gd")
	var RV = load("res://fps/v70/rockvary/rockvary.gd")
	var T = load("res://sim/v66/desert/terrain.gd")
	var red_nofit := OS.get_environment("REACH_RINGSHAPE_GAUGE_RED") == "nofit"
	var src = JSON.parse_string(FileAccess.get_file_as_string("res://data/v70/ringshape/pieces.json"))
	var want: int = (src["pieces"] as Array).size()
	var raw = JSON.parse_string(FileAccess.get_file_as_string(load("res://sim/v67/desertrim/rim.gd").path("res://data/v66/desert/", "props.json")))
	var base_n: int = (raw["props"] as Array).size()
	var rows: Array = L.json("props.json").get("props", [])
	var tor_n: int = load("res://fps/v70/ringtor/ringtor.gd").pieces().size()
	var mine: Array = []
	for r in rows:
		if (r as Dictionary).has("rv"):
			mine.append(r)
	var fails: PackedStringArray = []
	# RS-1
	print("RINGSHAPE RS-1 pieces in the props list: %d (data %d), other rows %d (today %d + tors %d)" % [mine.size(), want, rows.size() - mine.size(), base_n, tor_n])
	if mine.size() != want:
		fails.append("RS-1: %d pieces in the props list, want %d" % [mine.size(), want])
	if rows.size() - mine.size() != base_n + tor_n:
		fails.append("RS-1: other rows changed")
	# RS-2
	var looks := {}
	var twins := 0
	var grid := {}
	for r in mine:
		var rv: Dictionary = r["rv"]
		looks["%s|%.2f|%.2f|%.1f|%.2f" % [r["mesh"], rv["h"], rv["y"], rv["tilt_deg"], r["yaw"]]] = true
		var g := Vector2i(floori(float(r["x"]) / 60.0), floori(float(r["z"]) / 60.0))
		for dx in [-1, 0, 1]:
			for dz in [-1, 0, 1]:
				for o in grid.get(g + Vector2i(dx, dz), []):
					var orv: Dictionary = o["rv"]
					if o["mesh"] == r["mesh"] and Vector2(float(o["x"]) - float(r["x"]), float(o["z"]) - float(r["z"])).length() < 60.0 \
							and absf(float(orv["h"]) - float(rv["h"])) < 0.03 * float(rv["h"]) and absf(float(orv["y"]) - float(rv["y"])) < 0.03 * float(rv["y"]) \
							and absf(angle_difference(float(o["yaw"]), float(r["yaw"]))) < deg_to_rad(5.0):
						twins += 1
		if not grid.has(g):
			grid[g] = []
		grid[g].append(r)
	print("RINGSHAPE RS-2 distinct looks %d of %d pieces, copy-paste twins within 60 m: %d" % [looks.size(), mine.size(), twins])
	if mine.is_empty() or looks.size() != mine.size() or twins > 0:
		fails.append("RS-2: %d looks for %d pieces, %d twins" % [looks.size(), mine.size(), twins])
	# RS-3
	T.load_map()
	var floating := 0
	for i in mine.size():
		var r: Dictionary = mine[i]
		if i < (src["pieces"] as Array).size() and float(src["pieces"][i].get("dy", 0.0)) > 0.0:
			continue   # a stacked tier (dy > 0) sits on the pieces under it, not on the sand
		var bottom := float(r["y"])
		var gmin := INF
		for s in RS._footprint(r):
			gmin = minf(gmin, float(T.height_at(s.x, s.y)))
		if bottom > gmin + 0.01:
			floating += 1
	print("RINGSHAPE RS-3 ground pieces floating: %d" % floating)
	if floating > 0:
		fails.append("RS-3: %d pieces float" % floating)
	# RS-4
	var bad := 0
	var worst := 0.0
	for r0 in mine:
		var r: Dictionary = (r0 as Dictionary).duplicate()
		var rv: Dictionary = r["rv"]
		var dim: Array = r["dim"]
		var b0: Array = BASE[r["mesh"]]
		var s := Vector3(float(rv["h"]), float(rv["y"]), float(rv["h"]))
		var drawn_dim := Vector3(float(b0[0]) * s.x, float(b0[1]) * s.y, float(b0[2]) * s.z)
		var e := (drawn_dim - Vector3(float(dim[0]), float(dim[1]), float(dim[2]))).abs()
		if red_nofit:
			r.erase("rv")
		var xf: Transform3D = RV.xform(r, Vector3.ZERO)
		var bf: Transform3D = RV.body_xform(r)
		var want_b := bf.basis * Basis.from_scale(s)
		var db := (xf.basis.x - want_b.x).length() + (xf.basis.y - want_b.y).length() + (xf.basis.z - want_b.z).length() + (xf.origin - bf.origin).length()
		var cs := CollisionShape3D.new()
		var bx := BoxShape3D.new()
		bx.size = Vector3(float(dim[0]) * 0.85, float(dim[1]), float(dim[2]) * 0.85)
		cs.shape = bx
		cs.position = Vector3(0, float(dim[1]) * 0.5, 0)
		RV.fit_shape(r, cs)
		var drawn_scale := Vector3(xf.basis.x.length(), xf.basis.y.length(), xf.basis.z.length())
		var dbox := ((cs.shape as BoxShape3D).size - Vector3(drawn_dim.x * 0.85, drawn_dim.y, drawn_dim.z * 0.85)).abs()
		var dscale := (drawn_scale - s).abs()
		var err := maxf(maxf(db, maxf(e.x, maxf(e.y, e.z)) * 0.1), maxf(maxf(dbox.x, maxf(dbox.y, dbox.z)), maxf(dscale.x, maxf(dscale.y, dscale.z)) * 10.0))
		worst = maxf(worst, err)
		if db > 0.001 or maxf(e.x, maxf(e.y, e.z)) > 0.01 or maxf(dbox.x, maxf(dbox.y, dbox.z)) > 0.01 or maxf(dscale.x, maxf(dscale.y, dscale.z)) > 0.001:
			bad += 1
		cs.free()
	print("RINGSHAPE RS-4 collision = drawn: %d of %d pieces mismatched (worst %.3f)%s" % [bad, mine.size(), worst, " [RED nofit]" if red_nofit else ""])
	if mine.is_empty() or bad > 0:
		fails.append("RS-4: %d pieces collision != drawn" % bad)
	for f in fails:
		print("RINGSHAPE FAIL " + f)
	print("RINGSHAPE RESULT %s" % ("PASS" if fails.is_empty() else "FAIL"))
	quit(0 if fails.is_empty() else 1)
