## ENGSOCK model row (Claude2 7 Dec 2026, laptop test only). Costa 22:12Z 7 Dec on the engine marker review: "Using old banshee model tho, make sure
## the new one is used". For each craft pinned in data/v68/engsock_models.json this row reads what the game DRAWS, not what a data file says:
##   M1 scene    the scene the drawn model was built from is the pinned one
##   M2 file     the model file behind that scene is the pinned one (an old file name fails as OLD MODEL FILE)
##   M3 sha256   that file on disk is the pinned file (source run; a packed build has no model files, M5 carries the row there)
##   M4 import   the engine's imported copy was made from that very file (source run; a stale import draws the old model from a new file)
##   M5 drawn    triangle count and size of the meshes the model file brought (an old model drawn under any name fails as OLD MODEL DRAWN)
##   M6 markers  the pinned FX_THRUST markers are in the drawn model: name, place (craft metres, parked) and +Z (exhaust direction)
##   M7 glows    every engine glow of the craft has a marker within engglow's match_m, and the number of glows is the pinned one
## PENDING-MODEL (Claude1 22:46Z 7 Dec): a craft with NO model pinned yet (the Banshee, until Costa picks its new model) is not a gate fail. Its row
## says PENDING-MODEL, lists what is drawn as NOTE lines (OLD MODEL ...) and still fails on a broken fold (M4 stale import, M7 glows without a
## marker). Once a model is pinned the row is a hard gate: an old model then FAILS by file name, sha256 and drawn shape, also when the old model
## itself was pinned as "new" (its identities are built in below, so deleting the pins' old list does not help).
## Run: FRIENDPROBE_SCRIPT=res://tests/engsock/modelrow.gd (friendprobe hook) on a desert row. ENGMODEL_ONLY=<id,id> limits the craft.
## ENGMODEL_PINS=<res path> judges against another pins file (the red: tests/engsock/red_old_pinned.json pins the old Banshee as "new" and must FAIL).
## ENGMODEL_MEASURE=<full path to a json> also writes what was read off each craft, for tools/engsock/make_pins.py (how a new model gets pinned).
## Prints "ENGMODEL ..." lines and one "ENGMODEL VERDICT PASS|FAIL fails [..] pending [..]" line (pending craft do not make it FAIL). judge() is static so the cloud check runs the same code. Fiction: a video game.
extends Node

const PINS := "res://data/v68/engsock_models.json"
const EG_PATH := "res://fps/v68/engglow/engglow.gd"
const POS_TOL_M := 0.05
const DIR_TOL_DEG := 2.0
const SIZE_TOL_M := 0.02
## Old models that must never pass as the current one, whatever the pins say (measured 7 Dec 2026).
const OLD_BUILTIN := {
	"banshee": [{
		"name": "N12 banshee_R2_art (Astra candidate, 13 Nov 2026), with or without the ENGSOCK round-1 markers",
		"glb_names": ["banshee_R2_art.glb"],
		"sha256": ["511235e7312244a0015d154e74611f2e311fc707d30bcebc01aeb54c9be1c4e9", "b12c0e94c7432b034e4e43fd15a489537eb77f8d60a3ff2343b4dbc3763f9be8", "b929dcae68e1448d498f82a65d45cc532579500aad50ba3c0867ef62a3c766be"],
		"tris": 31660,
		"size_m": [5.66, 2.283, 5.074],
	}],
}


func L(s: String) -> void:
	print("ENGMODEL " + s)


static func pins_path() -> String:
	var env := OS.get_environment("ENGMODEL_PINS")
	return env if env != "" else PINS


static func pins() -> Dictionary:
	var p := pins_path()
	var d = JSON.parse_string(FileAccess.get_file_as_string(p)) if FileAccess.file_exists(p) else null
	return d if d is Dictionary else {}


## The node the drawn model was instanced from a scene file at: the model itself, or the first node below it that came from a scene file.
static func scene_root(model: Node) -> Node:
	var q: Array = [model]
	while not q.is_empty():
		var n: Node = q.pop_front()
		if String(n.scene_file_path) != "":
			return n
		for c in n.get_children():
			q.append(c)
	return null


## The model files (.glb / .gltf) a scene is built from; the scene itself when it is one.
static func model_files(scene: String) -> Array:
	var out: Array = []
	var low := scene.to_lower()
	if low.ends_with(".glb") or low.ends_with(".gltf"):
		return [scene]
	for dep in ResourceLoader.get_dependencies(scene):
		var p := String(dep)
		if p.contains("::"):
			var fallback := p.get_slice("::", 2)
			var uid := p.get_slice("::", 0)
			p = fallback
			if p == "" and uid.begins_with("uid://") and ResourceUID.has_id(ResourceUID.text_to_id(uid)):
				p = ResourceUID.get_id_path(ResourceUID.text_to_id(uid))
		var pl := p.to_lower()
		if (pl.ends_with(".glb") or pl.ends_with(".gltf")) and not out.has(p):
			out.append(p)
	return out


## Was the engine's imported copy made from the file now on disk? "fresh", "STALE" or "na" (no import record: a packed build).
static func import_state(file: String) -> String:
	var cf := ConfigFile.new()
	if not FileAccess.file_exists(file + ".import") or cf.load(file + ".import") != OK:
		return "na"
	var dest := String(cf.get_value("remap", "path", ""))
	var md5_path := dest.get_basename() + ".md5"
	if dest == "" or not FileAccess.file_exists(md5_path):
		return "na"
	var rec := ConfigFile.new()
	if rec.parse(FileAccess.get_file_as_string(md5_path)) != OK:
		return "na"
	return "fresh" if String(rec.get_value("", "source_md5", "")) == FileAccess.get_md5(file) else "STALE"


## What the model file brought and is drawn: triangles and size of the scene's own meshes, in the scene root's frame. A node added while the game runs
## (a glow, a decal, a merged copy) has no owner and is skipped with everything below it.
static func drawn(root: Node3D) -> Dictionary:
	var tris := 0
	var count := 0
	var lo := Vector3(INF, INF, INF)
	var hi := Vector3(-INF, -INF, -INF)
	var inv := root.global_transform.affine_inverse()
	for n in root.find_children("*", "MeshInstance3D", true, true):
		var mi := n as MeshInstance3D
		if mi.mesh == null:
			continue
		count += 1
		for si in mi.mesh.get_surface_count():
			var il := 0
			if mi.mesh is ArrayMesh:
				il = (mi.mesh as ArrayMesh).surface_get_array_index_len(si)
				if il == 0:
					il = (mi.mesh as ArrayMesh).surface_get_array_len(si)
			else:
				var arr := mi.mesh.surface_get_arrays(si)
				il = (arr[Mesh.ARRAY_INDEX] as PackedInt32Array).size() if arr[Mesh.ARRAY_INDEX] != null else (arr[Mesh.ARRAY_VERTEX] as PackedVector3Array).size()
			tris += il / 3
		var ab := mi.mesh.get_aabb()
		var t := inv * mi.global_transform
		for i in 8:
			var p: Vector3 = t * ab.get_endpoint(i)
			lo = lo.min(p)
			hi = hi.max(p)
	var size := (hi - lo) if count > 0 else Vector3.ZERO
	return {"meshes": count, "tris": tris, "size_m": [snappedf(size.x, 0.001), snappedf(size.y, 0.001), snappedf(size.z, 0.001)]}


static func _v(a) -> Vector3:
	return Vector3(float(a[0]), float(a[1]), float(a[2]))


static func _same_shape(d: Dictionary, ref: Dictionary) -> bool:
	if not ref.has("tris") or not ref.has("size_m") or int(ref.tris) <= 0 or int(d.tris) != int(ref.tris):
		return false
	for i in 3:
		if absf(float(d.size_m[i]) - float(ref.size_m[i])) > SIZE_TOL_M:
			return false
	return true


## The markers in the drawn model, by name: place in craft metres and +Z in the craft's frame (the craft parked).
static func markers(craft: Node3D, model: Node) -> Dictionary:
	var out := {}
	for n in model.find_children("FX_THRUST*", "Node3D", true, false):   # the game's own call (engglow.gd, gauge.gd)
		var s := n as Node3D
		var z: Vector3 = (craft.global_basis.orthonormalized().inverse() * s.global_basis.orthonormalized().z).normalized()
		out[String(s.name)] = {"pos": craft.to_local(s.global_position), "z": z, "parent": String(s.get_parent().name)}
	return out


## What the row reads off one craft, in the shape tools/engsock/make_pins.py takes (ENGMODEL_MEASURE=<file> writes it for every pinned craft).
static func measure(craft: Node3D, glow_count: int) -> Dictionary:
	var model = craft.get("model")
	var root := scene_root(model) if model is Node else null
	var scene := String(root.scene_file_path) if root != null else ""
	var files := model_files(scene) if scene != "" else []
	var first := String(files[0]) if not files.is_empty() else ""
	var mk := {}
	if model is Node:
		var have := markers(craft, model)
		for k in have:
			var p: Vector3 = have[k].pos
			var z: Vector3 = have[k].z
			mk[k] = {"pos": [snappedf(p.x, 0.0001), snappedf(p.y, 0.0001), snappedf(p.z, 0.0001)], "z": [snappedf(z.x, 0.0001), snappedf(z.y, 0.0001), snappedf(z.z, 0.0001)], "parent": have[k].parent}
	return {"scene": scene, "files": files, "sha256": FileAccess.get_sha256(first) if first != "" and FileAccess.file_exists(first) else "",
		"import": import_state(first) if first != "" else "na", "drawn": drawn(root as Node3D) if root is Node3D else {}, "sockets": mk, "glows": glow_count}


## One craft against its pin. glow_nodes: the craft's engine glow nodes (Node3D), craft parked.
## Returns {id, verdict PASS | FAIL | PENDING-MODEL, fail: [..], notes: [..], facts: {..}}.
static func judge(craft: Node3D, id: String, pin: Dictionary, glow_nodes: Array, match_m: float) -> Dictionary:
	var fail: Array = []
	var facts := {}
	var model = craft.get("model")
	if not (model is Node3D) or not is_instance_valid(model):
		return {"id": id, "verdict": "FAIL", "fail": ["no drawn model"], "notes": [], "facts": facts}
	var olds: Array = (pin.get("old", []) as Array).duplicate()
	olds.append_array(OLD_BUILTIN.get(id, []))
	var pinned := String(pin.get("glb", "")) != ""
	var notes: Array = []
	var old_sink: Array = fail if pinned else notes   # an old model is a FAIL once a model is pinned, a NOTE while the craft is pending
	if not pinned:
		notes.append("M0 no current model is pinned for this craft yet (%s)" % String(pin.get("status", "waiting for the new model")))
	# M1 scene
	var root := scene_root(model)
	var scene := String(root.scene_file_path) if root != null else ""
	facts["scene"] = scene
	if pinned and scene != String(pin.get("scene", "")):
		fail.append("M1 scene is %s, pinned %s" % [scene if scene != "" else "(none)", String(pin.get("scene", ""))])
	# M2 model file
	var files := model_files(scene) if scene != "" else []
	facts["files"] = files
	var want_file := String(pin.get("glb", ""))
	var old_file := ""
	for f in files:
		for o in olds:
			if (o.get("glb_names", []) as Array).has(String(f).get_file()):
				old_file = "%s (%s)" % [String(f).get_file(), String(o.get("name", "old"))]
	if old_file != "":
		old_sink.append("M2 OLD MODEL FILE " + old_file)
	elif pinned and not files.has(want_file):
		fail.append("M2 model file is %s, pinned %s" % [str(files), want_file])
	# M3 sha256 and M4 import (source run only)
	var on_disk := want_file if files.has(want_file) else (String(files[0]) if not files.is_empty() else "")
	if on_disk != "" and FileAccess.file_exists(on_disk) and not on_disk.begins_with("res://.godot"):
		var sha := FileAccess.get_sha256(on_disk)
		facts["sha256"] = sha
		var old_sha := ""
		for o in olds:
			if (o.get("sha256", []) as Array).has(sha):
				old_sha = String(o.get("name", "old"))
		if old_sha != "":
			old_sink.append("M3 OLD MODEL FILE by sha256 %s (%s)" % [sha.left(12), old_sha])
		elif pinned and sha != String(pin.get("sha256", "")):
			fail.append("M3 sha256 %s, pinned %s" % [sha.left(12), String(pin.get("sha256", "")).left(12)])
		var imp := import_state(on_disk)
		facts["import"] = imp
		if imp == "STALE":
			fail.append("M4 STALE IMPORT: the imported copy was not made from the file on disk (reimport)")
	else:
		facts["sha256"] = "na (no model file on disk: packed build)"
		facts["import"] = "na"
	# M5 drawn geometry
	var d := drawn(root as Node3D) if root is Node3D else {"meshes": 0, "tris": 0, "size_m": [0.0, 0.0, 0.0]}
	facts["drawn"] = d
	var old_drawn := ""
	for o in olds:
		if _same_shape(d, o):
			old_drawn = String(o.get("name", "old"))
	if old_drawn != "":
		old_sink.append("M5 OLD MODEL DRAWN: %d triangles, size %s = %s" % [int(d.tris), str(d.size_m), old_drawn])
	elif pinned and not _same_shape(d, pin):
		fail.append("M5 drawn %d triangles size %s, pinned %d size %s" % [int(d.tris), str(d.size_m), int(pin.get("tris", -1)), str(pin.get("size_m", []))])
	# M6 markers
	var have := markers(craft, model)
	var mk := {}
	for k in have:
		var p: Vector3 = have[k].pos
		mk[k] = "(%.3f,%.3f,%.3f)" % [p.x, p.y, p.z]
	facts["markers"] = mk
	var want: Dictionary = pin.get("sockets", {})
	for k in want:
		if not have.has(k):
			fail.append("M6 marker %s missing" % k)
			continue
		var dp: float = (have[k].pos as Vector3).distance_to(_v(want[k].pos))
		var da: float = rad_to_deg((have[k].z as Vector3).angle_to(_v(want[k].z).normalized()))
		if dp > POS_TOL_M:
			fail.append("M6 marker %s is %.3f m from its pinned place" % [k, dp])
		if da > DIR_TOL_DEG:
			fail.append("M6 marker %s points %.1f deg off its pinned +Z" % [k, da])
	for k in have:
		if pinned and not want.has(k):
			fail.append("M6 extra marker %s" % k)
	# M7 glows
	var bound := 0
	var worst := 0.0
	for gn in glow_nodes:
		if not is_instance_valid(gn):
			continue
		var best := -1.0
		for k in have:
			var dd: float = craft.to_local((gn as Node3D).global_position).distance_to(have[k].pos)
			if best < 0.0 or dd < best:
				best = dd
		if best >= 0.0 and best <= match_m:
			bound += 1
			worst = maxf(worst, best)
	facts["glows"] = "%d of %d bound (worst %.3f m)" % [bound, glow_nodes.size(), worst]
	if glow_nodes.size() != int(pin.get("glows", -1)):
		fail.append("M7 %d engine glows, pinned %d" % [glow_nodes.size(), int(pin.get("glows", -1))])
	if bound != glow_nodes.size():
		fail.append("M7 %d of %d glows have no marker within %.2f m" % [glow_nodes.size() - bound, glow_nodes.size(), match_m])
	return {"id": id, "verdict": "FAIL" if not fail.is_empty() else ("PASS" if pinned else "PENDING-MODEL"), "fail": fail, "notes": notes, "facts": facts}


func run(game) -> bool:
	var doc := pins()
	var craft_pins: Dictionary = doc.get("craft", {})
	var EG = load(EG_PATH) if ResourceLoader.exists(EG_PATH) else null
	var match_m := float((EG.data().get("values", {}) as Dictionary).get("match_m", 0.75)) if EG != null else 0.75
	L("pins %s: %d craft; engglow_sockets_v68 %s" % [pins_path(), craft_pins.size(), str(EG.on()) if EG != null else "absent"])
	if craft_pins.is_empty():
		L("VERDICT FAIL no pins (%s missing or empty)" % pins_path())
		return false
	var only := OS.get_environment("ENGMODEL_ONLY")
	var crafts: Array = []
	for k in ["aircraft", "vehicles", "veh58"]:
		for c in (game.get(k) if game.get(k) != null else []):
			if c != null and is_instance_valid(c) and c.get("model") != null and not crafts.has(c):
				crafts.append(c)
	var fails: Array = []
	var pending: Array = []
	var rows: Array = []
	var measured := {}
	for id in craft_pins:
		if only != "" and not only.split(",").has(String(id)):
			continue
		var c = null
		for x in crafts:
			if String(x.get("actor_id")) == String(id) and (c == null or (x.visible and not c.visible)):
				c = x
		if c == null:
			rows.append({"id": id, "verdict": "FAIL", "fail": ["craft not in this map"], "notes": [], "facts": {}})
			fails.append(id)
			continue
		var glow_nodes: Array = []
		if EG != null:
			for e in EG.glows:
				if e.craft == c and is_instance_valid(e.node):
					glow_nodes.append(e.node)
		var r := judge(c as Node3D, String(id), craft_pins[id], glow_nodes, match_m)
		measured[String(id)] = measure(c as Node3D, glow_nodes.size())
		rows.append(r)
		if r.verdict == "FAIL":
			fails.append(id)
		elif r.verdict == "PENDING-MODEL":
			pending.append(id)
	for r in rows:
		L("ROW %s %s %s" % [String(r.id), String(r.verdict), JSON.stringify(r.facts)])
		for f in r.fail:
			L("  FAIL %s: %s" % [String(r.id), String(f)])
		for n in r.notes:
			L("  NOTE %s: %s" % [String(r.id), String(n)])
	var mout := OS.get_environment("ENGMODEL_MEASURE")
	if mout != "":
		var f := FileAccess.open(mout, FileAccess.WRITE)
		if f == null:
			L("could not write ENGMODEL_MEASURE file %s (use a full path to a folder that exists)" % mout)
		else:
			f.store_string(JSON.stringify({"measure": measured}, " "))
			f.close()
			L("measured facts written to " + mout)
	L("VERDICT %s fails %s pending %s (%d craft judged; a pending craft has no model pinned yet and is not a gate fail)" % ["PASS" if fails.is_empty() else "FAIL", str(fails), str(pending), rows.size()])
	return fails.is_empty()
