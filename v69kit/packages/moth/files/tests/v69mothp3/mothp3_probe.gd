## MOTHP3 probe (V69, 10 Dec 2026). Fiction: a video game. Headless, a few seconds; changes no file.
##   godot --headless --path <tree> --script res://tests/v69mothp3/mothp3_probe.gd -- --arm=on|off
## --arm=on  (REACH_MOTHP3_V69=on): the Moth row carries the new model and hitbox, and they fit each other (size, ground, sockets, engines, hitbox, seat).
## --arm=off (switch off or unset): the row is the old one exactly (model, hitbox, sockets, camera).
## Red: REACH_MOTHP3_CONTROL=oldbox with --arm=on keeps the old hitbox under the new model: BIND and HITBOX must FAIL.
## Verdict line: MOTHP3-ON: PASS|FAIL (...) / MOTHP3-OFF: PASS|FAIL (...).
extends SceneTree

const OLD_MODEL := "res://assets/v59/banshee/banshee_fps.tscn"
const OLD_COL := "res://assets/v59/banshee/banshee-collision.json"
var bad: Array = []


func ck(name: String, ok: bool, note: String) -> void:
	print("  [%s] %-10s %s" % ["PASS" if ok else "FAIL", name, note])
	if not ok:
		bad.append(name)


func rel(root: Node, n: Node) -> Transform3D:
	var t := Transform3D.IDENTITY
	var k: Node = n
	while k != null and k != root:
		if k is Node3D:
			t = (k as Node3D).transform * t
		k = k.get_parent()
	return t


func _initialize() -> void:
	var arm := "on"
	for a in OS.get_cmdline_user_args():
		if String(a).begins_with("--arm="):
			arm = String(a).trim_prefix("--arm=")
	var M = load("res://fps/v69/mothp3/mothp3.gd")
	var BL = load("res://fps/v59/banshee/loader.gd")
	var rows: Dictionary = BL.rows()
	var row: Dictionary = rows.get("banshee", {})
	print("MOTHP3 probe arm=%s switch=%s control='%s' banshee_v59=%s" % [arm, M.on(), M.control, BL.on()])
	if row.is_empty():
		print("MOTHP3-%s: FAIL (no banshee row: banshee_v59 off?)" % arm.to_upper())
		quit(1)
		return
	if arm == "off":
		ck("SWITCH", not M.on(), "mothp3_v69 reads %s" % M.on())
		ck("MODEL", String(row.model) == OLD_MODEL, String(row.model))
		ck("HITBOX", String(row.collisionData) == OLD_COL, String(row.collisionData))
		var s: Array = BL.sockets("banshee")
		ck("SOCKETS", s.size() == 2 and absf(float(s[0][0]) + 2.83) < 0.001 and absf(float(s[0][2]) - 1.86) < 0.001, str(s))
		ck("CAMERA", is_equal_approx(float(row.cameraLength), 9.0) and is_equal_approx(float(row.width), 5.66), "cameraLength %s width %s" % [row.cameraLength, row.width])
		ck("LAID", int(M.laid) == 0, "overlays laid %d" % int(M.laid))
		_end("OFF")
		return
	var ex: Dictionary = M.value("expect", {})
	var tol := float(ex.get("tolerance_m", 0.157))
	var want: Dictionary = (M.value("overlay", {}) as Dictionary).get("models", {}).get("banshee", {})
	ck("SWITCH", M.on(), "mothp3_v69 reads %s" % M.on())
	ck("BIND", String(row.model) == String(want.get("wrapper", "?")) and String(row.collisionData) == String(want.get("collision", "?")), "%s + %s" % [String(row.model).get_file(), String(row.collisionData).get_file()])
	var ps := load(String(row.model)) as PackedScene
	if ps == null:
		ck("LOAD", false, "wrapper does not load: " + String(row.model))
		_end("ON")
		return
	var inst := ps.instantiate() as Node3D
	var meshes := inst.find_children("*", "MeshInstance3D", true, false)
	var tris := 0
	var surfaces := 0
	var box := AABB()
	var first := true
	for n in meshes:
		var mi := n as MeshInstance3D
		surfaces += mi.mesh.get_surface_count()
		for si in mi.mesh.get_surface_count():
			tris += (mi.mesh.surface_get_arrays(si)[Mesh.ARRAY_INDEX] as PackedInt32Array).size() / 3
		var b: AABB = rel(inst, mi) * mi.get_aabb()
		box = b if first else box.merge(b)
		first = false
	var wt := int(ex.get("triangles", 0))
	ck("DRAWS", meshes.size() == 1 and surfaces == 1, "%d mesh, %d surface (want 1, 1)" % [meshes.size(), surfaces])
	ck("TRIS", absf(tris - wt) <= wt * 0.005, "%d triangles (want %d)" % [tris, wt])
	var sz: Array = ex.get("size_m", [0, 0, 0])
	ck("SIZE", absf(box.size.x - float(sz[0])) < 0.03 and absf(box.size.y - float(sz[1])) < 0.03 and absf(box.size.z - float(sz[2])) < 0.03, "%.3f x %.3f x %.3f m (want %s)" % [box.size.x, box.size.y, box.size.z, str(sz)])
	ck("GROUND", absf(box.position.y) < 0.01, "lowest point %.4f m over the craft origin (want 0)" % box.position.y)
	var missing: Array = []
	var pos := {}
	for nm in ex.get("sockets", []):
		var s := inst.find_child(String(nm), true, false) as Node3D
		if s == null:
			missing.append(nm)
		else:
			pos[String(nm)] = rel(inst, s).origin
	ck("SOCKETS", missing.is_empty() and not pos.is_empty(), "%d found, missing %s" % [pos.size(), str(missing)])
	ck("NOSE", pos.has("MUZZLE_CHIN") and (pos["MUZZLE_CHIN"] as Vector3).z < -2.0 and pos.has("FX_THRUST_L") and (pos["FX_THRUST_L"] as Vector3).z > 2.0 and (pos["FX_THRUST_L"] as Vector3).x < 0.0, "chin gun ahead (-Z), drives aft, left drive at -X")
	var es: Array = BL.sockets("banshee")
	var eok := es.size() == 2 and pos.has("FX_THRUST_L") and pos.has("FX_THRUST_R")
	if eok:
		for e in es:
			var p := Vector3(float(e[0]), float(e[1]), float(e[2]))
			eok = eok and minf(p.distance_to(pos["FX_THRUST_L"]), p.distance_to(pos["FX_THRUST_R"])) < 0.05
	ck("ENGINES", eok, "engine sockets %s on the model's FX_THRUST nodes" % str(es))
	var col = JSON.parse_string(FileAccess.get_file_as_string(String(row.collisionData)))
	var hb := AABB()
	var most := 0
	var np := 0
	if col is Dictionary:
		first = true
		for part in col.get("parts", []):
			np += 1
			most = maxi(most, (part as Array).size())
			for q in part:
				var v := Vector3(float(q[0]), float(q[1]), float(q[2]))
				hb = AABB(v, Vector3.ZERO) if first else hb.expand(v)
				first = false
	var gap := maxf(maxf(absf(hb.position.x - box.position.x), absf(hb.end.x - box.end.x)), maxf(absf(hb.position.y - box.position.y), absf(hb.end.z - box.end.z)))
	ck("HITBOX", np == int(ex.get("pieces", -1)) and most <= 40 and gap <= tol, "%d pieces (want %d), most points %d, sides / floor / tail within %.3f m of the drawn model (limit %.3f)" % [np, int(ex.get("pieces", -1)), most, gap, tol])
	var gok := col is Dictionary and (col.get("gear", []) as Array).size() == 4
	if gok:
		for g in col.gear:
			gok = gok and absf(float(g[0])) < box.end.x and float(g[2]) > box.position.z and float(g[2]) < box.end.z
	ck("GEAR", gok, "four support points under the drawn model")
	var seat := Vector3(float(row.seat[0]), float(row.seat[1]), float(row.seat[2]))
	var ba := Vector3(float(row.boardAnchor[0]), 1.0, float(row.boardAnchor[2]))
	var inside := false
	if col is Dictionary:
		for part in col.get("parts", []):
			var pb := AABB()
			first = true
			for q in part:
				var v2 := Vector3(float(q[0]), float(q[1]), float(q[2]))
				pb = AABB(v2, Vector3.ZERO) if first else pb.expand(v2)
				first = false
			inside = inside or pb.has_point(ba)
	ck("SEAT", box.has_point(seat) and absf(seat.x) < 0.01 and not inside, "seat %s inside the hull, boarding point %s clear of the hitbox" % [str(seat), str(row.boardAnchor)])
	var dressed := int(inst.call("dress")) if inst.has_method("dress") else 0
	var mat: BaseMaterial3D = null
	if meshes.size() > 0:
		mat = (meshes[0] as MeshInstance3D).get_surface_override_material(0) as BaseMaterial3D
	ck("FINISH", dressed == 1 and mat != null and mat.clearcoat_enabled and mat.normal_enabled and mat.emission_enabled and mat.albedo_texture != null, "one material: colour, normal and glow maps, clear coat %s" % (str(mat.clearcoat) if mat != null else "?"))
	inst.free()
	_end("ON")


func _end(arm: String) -> void:
	if bad.is_empty():
		print("MOTHP3-%s: PASS" % arm)
	else:
		print("MOTHP3-%s: FAIL (%s)" % [arm, ", ".join(PackedStringArray(bad))])
	quit(0 if bad.is_empty() else 1)
