## RINGVAR_V70 gauge helper (CRV17C T1 F3): loads props.json the way the game does (sim/v66/desert/loader.gd, Rim path), runs the real
## fps/v70/ringvar/ringvar.gd apply(), and writes the ring's rocks (P2's rule: nav + mesh, 300 < r <= 2000) to the json named by
## RINGVAR_DUMP. tests/v70ringvar/f3_metrics.py turns that into P2 part1/part2 copies for CRV17C/Q1/q1_check.py.
extends SceneTree

func _init() -> void:
	var Loader = load("res://sim/v66/desert/loader.gd")
	var RV = load("res://fps/v70/ringvar/ringvar.gd")
	var pj: Dictionary = Loader.json("props.json")
	var props: Array = pj.get("props", [])
	var n: int = RV.apply(props)
	var out := []
	for p in props:
		if not bool(p.get("nav", false)) or String(p.get("mesh", "")) == "":
			continue
		var r := Vector2(float(p["x"]), float(p["z"])).length()
		if r > 300.0 and r <= 2000.0:
			out.append({"x": p["x"], "z": p["z"], "y": p["y"], "mesh": p["mesh"], "dim": p["dim"], "s": p.get("s", 1.0), "tilt": p.get("tilt", [0.0, 0.0])})
	var path := OS.get_environment("RINGVAR_DUMP")
	var f := FileAccess.open(path, FileAccess.WRITE)
	f.store_string(JSON.stringify({"on": RV.on(), "changed": n, "props_total": props.size(), "ring": out}))
	f.close()
	print("RINGVAR on=%s changed=%d ring=%d props=%d" % [str(RV.on()), n, out.size(), props.size()])
	quit(0)
