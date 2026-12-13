## RINGVAR_V70 collision check (CRV17C T1 F3): builds rock bodies exactly as desert_game_node._rock_bodies does (rockfit shape or box,
## then the RingVar scale + tilt), one unscaled copy and one ringvar copy per rewritten ring rock (sample), and casts rays straight down
## on a 5 x 5 grid over each. PASS when every scaled hit height matches s x the unscaled hit (tilt forced 0 for the ratio) within 2 cm + 1 %,
## so the collision is the drawing's size, not the old one. Red: REACH_RINGVAR_COLL_RED=1 skips the scale on the collision (old size).
extends SceneTree

var bodies := []
var frames := 0

func _body(p: Dictionary, at: Vector3, with_rv: bool) -> StaticBody3D:
	var RV = load("res://fps/v70/ringvar/ringvar.gd")
	var b := StaticBody3D.new()
	b.collision_layer = 1
	root.add_child(b)
	b.position = at
	b.rotation.y = float(p["yaw"])
	var rf68 = load("res://fps/v68/rockfit/rockfit.gd").shape_node(String(p["mesh"]))
	var rvb: Basis = RV.local_basis(p) if with_rv else Basis.IDENTITY
	if OS.get_environment("REACH_RINGVAR_COLL_RED") == "1":
		rvb = Basis.IDENTITY
	if rf68 != null:
		rf68.transform = Transform3D(rvb, Vector3.ZERO) * rf68.transform
		b.add_child(rf68)
		return b
	var cs := CollisionShape3D.new()
	var bx := BoxShape3D.new()
	var dm: Array = p["dim"]
	bx.size = Vector3(float(dm[0]) * 0.85, float(dm[1]), float(dm[2]) * 0.85)
	cs.shape = bx
	cs.position = Vector3(0, float(dm[1]) * 0.5, 0)
	b.add_child(cs)
	return b

func _init() -> void:
	var Loader = load("res://sim/v66/desert/loader.gd")
	var RV = load("res://fps/v70/ringvar/ringvar.gd")
	var props: Array = Loader.json("props.json").get("props", [])
	var orig := {}
	for p in props:
		if bool(p.get("nav", false)):
			orig[Vector2(float(p["x"]), float(p["z"]))] = p.duplicate(true)
	RV.apply(props)
	var seen := {}
	var k := 0
	for p in props:
		if not p.has("rv") or seen.get(p["mesh"], 0) >= 4:
			continue
		seen[p["mesh"]] = seen.get(p["mesh"], 0) + 1
		var q: Dictionary = p.duplicate(true)
		q["tilt"] = [0.0, 0.0]
		var o: Dictionary = orig[Vector2(float(p["x"]), float(p["z"]))].duplicate(true)
		o["mesh"] = p["mesh"]
		var bd: Array = RV.val("base_dim", {})[p["mesh"]]
		o["dim"] = bd
		var at0 := Vector3(k * 200.0, 0, 0)
		var at1 := Vector3(k * 200.0, 0, 100.0)
		_body(o, at0, false)
		_body(q, at1, true)
		bodies.append([q, at0, at1])
		k += 1
	print("RVCOLL rocks %d meshes %d rockfit %s" % [bodies.size(), seen.size(), str(load("res://fps/v68/rockfit/rockfit.gd").on())])

func _physics_process(_dt: float) -> bool:
	frames += 1
	if frames < 3:
		return false
	var sp := root.get_world_3d().direct_space_state
	var bad := 0
	var n := 0
	var worst := 0.0
	for e in bodies:
		var q: Dictionary = e[0]
		var s := float(q["s"])
		for i in 5:
			for j in 5:
				var u := (i - 2) / 2.0 * 0.4 * 4.0
				var v := (j - 2) / 2.0 * 0.4 * 4.0
				var h0 = _hit(sp, e[1] + Vector3(u / s, 0, v / s))
				var h1 = _hit(sp, e[2] + Vector3(u, 0, v))
				if h0 == null and h1 == null:
					continue
				n += 1
				var want: float = (h0 if h0 != null else 0.0) * s
				var got: float = h1 if h1 != null else 0.0
				var err := absf(got - want)
				worst = maxf(worst, err)
				if err > 0.02 + 0.01 * absf(want):
					bad += 1
					if bad <= 12:
						print("RVCOLL miss %s s %.3f uv %.1f %.1f h0 %s h1 %s" % [q["mesh"], s, u, v, str(h0), str(h1)])
	print("RVCOLL rays %d bad %d worst %.3f m" % [n, bad, worst])
	print("RVCOLL RESULT %s" % ("PASS" if bad == 0 and n > 0 else "FAIL"))
	quit(0 if bad == 0 and n > 0 else 1)
	return true

func _hit(sp: PhysicsDirectSpaceState3D, at: Vector3):
	var r := sp.intersect_ray(PhysicsRayQueryParameters3D.create(at + Vector3(0, 60, 0), at + Vector3(0, -60, 0)))
	return null if r.is_empty() else float(r.position.y)
