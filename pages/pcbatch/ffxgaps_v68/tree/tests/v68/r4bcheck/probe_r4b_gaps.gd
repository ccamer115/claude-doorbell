## R4B_ON_CHECK add-on FFXGAPS (Claude1, 10 Dec 2026; Claude2's Cicada merge stills, review/CICMERGE/FFX02_RUNTIME_GAPS.md). Fiction: a video game.
## The FFX02 skinned merge under hull damage, measured from the DRAWN triangles (sample vertices through bone pose * bind pose), never calling follow(true).
##   godot [--headless] --path <tree> --script res://tests/v68/r4bcheck/probe_r4b_gaps.gd [-- --craft=pelican|vulture|falcon|all --red=nocascade|noshear|nodark --save=<dir>]
## Switches: the probe turns the merges, ffx02_hullparts_v66 and the three FFXGAPS switches ON in its own copy of the data; REACH_<NAME>=off in the
## environment still beats that (the switch-off reds). Per craft (default pelican = Drawbridge R4b):
##   BASE            undamaged: every part's drawn sample vertices are where its node puts them (<= 1 mm). Proves the ruler.
##   CLIP-POSE       every clip of the model (mode, gear, ramp ...) held at 0 / 25 / 50 / 100%: every part's drawn triangles within 1 cm of its node.
##                   (The drawn hull is where the nodes are in the moving poses: a shot-body row that fails there is not the skin.)
##   CHILD-FOLLOW    a part under ANOTHER part (natural ones where the model has them; else one part hung under another the same way, same rig):
##                   MOVE the parent (0.25 m + 17 deg): every part's drawn triangles within 1 cm of its node; HIDE the parent: the child's triangles
##                   collapse to a point; SHOW: back within 1 cm; CRUMPLE the parent (hulldmg's own squash): within 1 cm (with ffx02_shearpose_v68).
##   SQUASH-EXACT    a 400-point hit on every area: every part's drawn triangles within 1 cm of its squashed, skewed node.
##   CRUMPLE-DARKEN  every crumpled merged part has the row's darken factor in the craft's table, no other part has one, the overlay pass is on the
##                   skinned drawing; the wreck copy (apply_to_model) has the same; reset() clears it and the parts are back within 1 mm.
##   DARK-PIXELS     (needs a renderer; skipped headless) the crumpled craft drawn with and without the overlay: pixels get darker, none brighter.
##   LOOK (info)     (needs a renderer and the model's full, unmerged scene) the same hits on the full model and on the merge, same camera, 2 views:
##                   mean difference and % of pixels off by more than 8/255, next to the undamaged difference. Not a gate: the shapes match (see
##                   SQUASH-EXACT), what is left is the light on squashed faces (a skinned mesh turns its normals with the bone, the full model with
##                   the proper normal matrix), about 2-3/255. --save writes the pictures.
## Reds: --red=nocascade (or REACH_FFX02_CHILDFOLLOW_V68=off) -> CHILD-FOLLOW FAILS; --red=noshear (or REACH_FFX02_SHEARPOSE_V68=off) -> SQUASH-EXACT FAILS;
##       --red=nodark (or REACH_FFX02_CRUMPLEDARK_V68=off) -> CRUMPLE-DARKEN (and DARK-PIXELS with a renderer) FAIL.
extends SceneTree

const HD := preload("res://fps/v66/crash/hulldmg.gd")
const HL := preload("res://fps/v66/ffx02/hull.gd")
const L := preload("res://fps/v66/ffx02/loader.gd")
const SF := preload("res://fps/v66/ffx02/skin_follow.gd")
const FAKE := preload("res://tests/v66ffx02/fake_craft.gd")
const NAMES := {"pelican": "Drawbridge R4b", "vulture": "Trebuchet T1", "falcon": "Crossbow"}
const ON := ["ffx02_drawbridge_r4b_v66", "ffx02_drawbridge_merge_v66", "ffx02_trebuchet_t1_v66", "ffx02_trebuchet_merge_v66", "ffx02_crossbow_merge_v66",
	"ffx02_hullparts_v66", "ffx02_childfollow_v68", "ffx02_shearpose_v68", "ffx02_crumpledark_v68"]

var fails: Array = []
var n := 0
var red := ""
var save := ""
var windowed := false
var cam: Camera3D


func ok(tag: String, id: String, cond: bool, msg: String) -> void:
	n += 1
	print("FFXGAPS %s %s %s: %s" % [tag, "ok" if cond else "FAIL", id, msg])
	if not cond:
		fails.append("%s(%s)" % [tag, id])


func _init() -> void:
	var crafts := "pelican"
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--red="):
			red = a.substr(6)
		elif a.begins_with("--craft="):
			crafts = a.substr(8)
		elif a.begins_with("--save="):
			save = a.substr(7)
	OS.set_environment("REACH_HULLDMG_V66", "on")
	call_deferred("run", crafts)


func craft(id: String, scene: String, cname: String) -> Node3D:
	var c = FAKE.new()
	c.name = cname
	c.actor_id = id
	c.tuning = {"id": id, "model": scene, "ffx02_model_v66": true}
	c.model = (load(scene) as PackedScene).instantiate()
	c.model.name = "M"
	c.add_child(c.model)
	root.add_child(c)
	var bx := AABB()
	var first := true
	for gi in c.model.find_children("*", "MeshInstance3D", true, false):
		var mi := gi as MeshInstance3D
		if mi.mesh == null:
			continue
		var b: AABB = c.global_transform.affine_inverse() * mi.global_transform * mi.mesh.get_aabb()
		bx = b if first else bx.merge(b)
		first = false
	var cs := CollisionShape3D.new()
	var sh := BoxShape3D.new()
	sh.size = bx.size
	cs.shape = sh
	cs.position = bx.get_center()
	c.add_child(cs)
	return c


## up to 6 vertices of the skinned mesh per bone (mesh space)
func samples(drawn: MeshInstance3D) -> Dictionary:
	var out := {}
	for s in drawn.mesh.get_surface_count():
		var a := drawn.mesh.surface_get_arrays(s)
		var V: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
		var BI: PackedInt32Array = a[Mesh.ARRAY_BONES]
		var stride := BI.size() / maxi(1, V.size())
		var step := maxi(1, V.size() / 60000)
		for i in V.size():
			var b := BI[i * stride]
			var l: Array = out.get(b, [])
			if l.size() < 6 and (i % step == 0 or l.size() < 2):
				l.append(V[i])
				out[b] = l
	return out


## The ruler. Per part: drawn sample points (bone pose now * bind pose now) against the node's own (node transform * the bind pose as built), in the model
## frame. Returns {worst, worst_name, errs {j: err}, spread {j: size of the drawn samples}}.
func measure(c, sk: Skeleton3D, drawn: MeshInstance3D, smp: Dictionary, bind_built: Array) -> Dictionary:
	var model: Node3D = c.model
	var minv := model.global_transform.affine_inverse()
	var xs: Transform3D = minv * sk.global_transform
	var r0: int = (sk.get("rig_paths") as Array).size()
	var parts: Array = sk.get("parts")
	var out := {"worst": 0.0, "worst_name": "", "errs": {}, "spread": {}, "reach": 0.0}
	for j in parts.size():
		var pn := parts[j] as Node3D
		var b := r0 + j
		if pn == null or not smp.has(b):
			continue
		var gp: Transform3D = xs * sk.get_bone_global_pose(b) * drawn.skin.get_bind_pose(b)
		var tp: Transform3D = minv * pn.global_transform * (bind_built[b] as Transform3D)
		var e := 0.0
		var lo := Vector3.INF; var hi := -Vector3.INF
		for v in (smp[b] as Array):
			var p: Vector3 = gp * v
			e = maxf(e, p.distance_to(tp * v))
			lo = lo.min(p); hi = hi.max(p)
		out.errs[j] = e
		out.spread[j] = (hi - lo).length()
		out.reach = maxf(float(out.reach), (hi - lo).length())
		if e > float(out.worst):
			out.worst = e
			out.worst_name = String(pn.name)
	return out


func frames(k: int) -> void:
	for i in k:
		await process_frame


func shot() -> Image:
	await frames(4)
	await RenderingServer.frame_post_draw
	return root.get_texture().get_image()


func diff(a: Image, b: Image) -> Dictionary:
	var da := a.get_data(); var db := b.get_data()
	var sum := 0; var off := 0; var darker := 0; var brighter := 0
	var px := da.size() / 4 if a.get_format() == Image.FORMAT_RGBA8 else da.size() / 3
	var st := 4 if a.get_format() == Image.FORMAT_RGBA8 else 3
	for i in px:
		var d := 0; var sgn := 0
		for ch in 3:
			var x := int(db[i * st + ch]) - int(da[i * st + ch])
			d = maxi(d, absi(x)); sum += absi(x); sgn += x
		if d > 8:
			off += 1
			if sgn < 0:
				darker += 1
			else:
				brighter += 1
	return {"mean": float(sum) / float(maxi(1, px * 3)), "off_pct": 100.0 * float(off) / float(maxi(1, px)), "darker": darker, "brighter": brighter}


func views(bx: AABB) -> Array:
	var ctr := bx.get_center(); var r := bx.size.length() * 0.75
	return [["hero", ctr + Vector3(0.75, 0.45, -0.8).normalized() * r], ["under", ctr + Vector3(0.5, -0.75, -0.6).normalized() * r]]


func hit_all(c) -> Array:
	var hit: Array = []
	for a in HD.areas(c):
		var ab: AABB = a.box
		HD.on_hit(c, 400.0, "", ab.get_center())
		hit.append(String(a.id))
	return hit


func run(crafts: String) -> void:
	var d = JSON.parse_string(FileAccess.get_file_as_string(L.PATH))
	for k in d.flags:
		d.flags[k] = k in ON
	for k in ON:
		d.flags[k] = true
	L.reset(d)
	SF.control_no_cascade = red == "nocascade"
	SF.control_no_shear = red == "noshear"
	HL.control_no_dark = red == "nodark"
	windowed = DisplayServer.get_name() != "headless"
	print("FFXGAPS switches: childfollow %s, shearpose %s, crumpledark %s, hullparts %s, red %s, renderer %s" % [L.flag("ffx02_childfollow_v68"), L.flag("ffx02_shearpose_v68"), L.flag("ffx02_crumpledark_v68"), L.flag("ffx02_hullparts_v66"), red if red != "" else "none", "yes" if windowed else "no (headless)"])
	if windowed:
		cam = Camera3D.new(); root.add_child(cam); cam.current = true; cam.fov = 40.0
		var lt := DirectionalLight3D.new(); root.add_child(lt); lt.rotation_degrees = Vector3(-50, 30, 0)
		var lt2 := DirectionalLight3D.new(); root.add_child(lt2); lt2.rotation_degrees = Vector3(60, -140, 0); lt2.light_energy = 0.5
		var we := WorldEnvironment.new(); var en := Environment.new()
		en.background_mode = Environment.BG_COLOR; en.background_color = Color(0.69, 0.75, 0.85)
		en.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; en.ambient_light_color = Color.WHITE; en.ambient_light_energy = 0.55
		we.environment = en; root.add_child(we)
	for id in (["pelican", "vulture", "falcon"] if crafts == "all" else crafts.split(",")):
		await one(String(id))
	print("FFXGAPS: %s red=%s" % ["PASS (%d/%d)" % [n, n] if fails.is_empty() else "FAIL (%d: %s)" % [fails.size(), ", ".join(fails)], red if red != "" else "none"])
	quit(0 if fails.is_empty() else 1)


func one(id: String) -> void:
	var m := L.model(id)
	if m.is_empty() or not bool(m.get("merged", true)):
		ok("BASE", id, false, "no merged model row (switches off?)")
		return
	var tag := "%s (%s)" % [id, NAMES.get(id, id)]
	var c := craft(id, String(m.model), "GapProbe_" + id)
	await frames(2)
	var sks: Array = c.model.find_children("*", "Skeleton3D", true, false)
	var sk: Skeleton3D = sks[0] if not sks.is_empty() else null
	var drawn := c.model.find_child("FFX02_SKINNED", true, false) as MeshInstance3D
	if sk == null or drawn == null or drawn.skin == null:
		ok("BASE", id, false, "no skinned merge in the model")
		c.queue_free()
		return
	var r0: int = (sk.get("rig_paths") as Array).size()
	var parts: Array = sk.get("parts")
	var bind_built: Array = []
	for i in drawn.skin.get_bind_count():
		bind_built.append(drawn.skin.get_bind_pose(i))
	var smp := samples(drawn)
	var base := measure(c, sk, drawn, smp, bind_built)
	ok("BASE", id, float(base.worst) <= 0.001 and (base.errs as Dictionary).size() >= 3 and float(base.reach) > 0.05, "%s: %d parts measured (largest sample spread %.2f m), worst %.4f m (%s)" % [tag, (base.errs as Dictionary).size(), float(base.reach), float(base.worst), String(base.worst_name)])
	# ---- CLIP-POSE: the model's own clips (mode, gear, ...) at 0 / 25 / 50 / 100%: drawn against the nodes, as the game runs it (no follow(true))
	var built := {}
	for nd in c.model.find_children("*", "Node3D", true, false):
		built[nd] = (nd as Node3D).transform
	var clips := 0
	var cp_worst := 0.0
	var cp_at := ""
	var moved_parts := 0
	for apn in c.model.find_children("*", "AnimationPlayer", true, false):
		var ap := apn as AnimationPlayer
		for an in ap.get_animation_list():
			if String(an) == "RESET":
				continue
			clips += 1
			for f in [0.0, 0.25, 0.5, 1.0]:
				ap.play(an)
				ap.pause()
				ap.seek(f * ap.get_animation(an).length, true)
				await frames(2)
				var cm := measure(c, sk, drawn, smp, bind_built)
				if float(cm.worst) > cp_worst:
					cp_worst = float(cm.worst)
					cp_at = "%s at %d%% (%s)" % [an, int(f * 100.0), String(cm.worst_name)]
			ap.seek(0.0, true)
			ap.stop()
	await frames(2)
	if clips > 0:
		ok("CLIP-POSE", id, cp_worst <= 0.01, "%s: %d clips at 0/25/50/100%%: worst drawn-against-node error %.4f m %s (gate 0.01 m)" % [tag, clips, cp_worst, cp_at])
	for nd in built:   # back to the built pose for the checks below
		if not (nd as Node3D).transform.is_equal_approx(built[nd]):
			(nd as Node3D).transform = built[nd]
	await frames(2)
	# ---- CHILD-FOLLOW
	var idx := {}
	for j in parts.size():
		if parts[j] != null:
			idx[parts[j]] = j
	var pairs: Array = []   # [parent j, child j]
	for j in parts.size():
		var k: Node = (parts[j] as Node).get_parent() if parts[j] != null else null
		while k != null and k != c.model:
			if idx.has(k):
				pairs.append([idx[k], j])
			k = k.get_parent()
	var natural := pairs.size()
	var made := ""
	if pairs.is_empty():   # no part under a part in this model: hang one under another (same rig), as the Cicada's chin gun hangs under its belly
		var pr: PackedInt32Array = sk.get("part_rig")
		var by_rig := {}
		for j in parts.size():
			if parts[j] != null and smp.has(r0 + j) and (parts[j] as Node).get_child_count() == 0:
				if not by_rig.has(pr[j]):
					by_rig[pr[j]] = []
				(by_rig[pr[j]] as Array).append(j)
		for rg in by_rig:
			var l: Array = by_rig[rg]
			if l.size() >= 2 and (parts[l[0]] as Node).get_parent() == (parts[l[1]] as Node).get_parent():
				var pa := parts[l[0]] as Node3D; var ch := parts[l[1]] as Node3D
				var g := ch.global_transform
				ch.get_parent().remove_child(ch)
				pa.add_child(ch)
				ch.global_transform = g
				sk.call("_kids")
				pairs.append([l[0], l[1]])
				made = "%s hung under %s" % [ch.name, pa.name]
				break
		await frames(2)
	var cf_ok := not pairs.is_empty()
	var cf_msg: Array = []
	var tested := {}
	for pq in pairs:
		if tested.size() >= 6 or tested.has(pq[0]):
			continue
		tested[pq[0]] = true
		var pa := parts[pq[0]] as Node3D
		var rest := pa.transform
		var kids: Array = pairs.filter(func(x): return x[0] == pq[0]).map(func(x): return x[1])
		pa.transform = rest * Transform3D(Basis(Vector3(0.3, 1.0, 0.2).normalized(), 0.3), Vector3(0.2, 0.1, -0.15))
		await frames(2)
		var mv := measure(c, sk, drawn, smp, bind_built)
		var kid_err := 0.0
		for kj in kids:
			kid_err = maxf(kid_err, float((mv.errs as Dictionary).get(kj, 0.0)))
		pa.visible = false
		await frames(2)
		var hd := measure(c, sk, drawn, smp, bind_built)
		var kid_spread := 0.0
		for kj in kids:
			kid_spread = maxf(kid_spread, float((hd.spread as Dictionary).get(kj, 0.0)))
		pa.visible = true
		pa.transform = rest
		await frames(2)
		var bk := measure(c, sk, drawn, smp, bind_built)
		HD._squash(c, pa as MeshInstance3D, Vector3(0.3, -1.0, 0.4).normalized(), 0.28)
		await frames(2)
		var cr := measure(c, sk, drawn, smp, bind_built)
		var kid_cr := 0.0
		for kj in kids:
			kid_cr = maxf(kid_cr, float((cr.errs as Dictionary).get(kj, 0.0)))
		HD.reset(c)
		await frames(2)
		var good := kid_err <= 0.01 and float(mv.worst) <= 0.01 and kid_spread <= 0.01 and float(bk.worst) <= 0.01 and kid_cr <= 0.01
		cf_ok = cf_ok and good
		cf_msg.append("%s (%d under it): moved %.4f m, hidden spread %.4f m, shown %.4f m, crumpled %.4f m" % [pa.name, kids.size(), kid_err, kid_spread, float(bk.worst), kid_cr])
	ok("CHILD-FOLLOW", id, cf_ok, "%s: %d natural part-under-part pairs%s; worst child error per parent: %s (gate 0.01 m)" % [tag, natural, (", test pair: " + made) if made != "" else "", "; ".join(cf_msg) if not cf_msg.is_empty() else "NO PAIR"])
	var shots0 := {}
	if windowed:
		for v in views(HD.box_of(c)):
			cam.look_at_from_position(c.global_transform * (v[1] as Vector3), c.global_transform * HD.box_of(c).get_center())
			shots0[v[0]] = await shot()
	# ---- SQUASH-EXACT + CRUMPLE-DARKEN on the craft, every area hit
	var hit := hit_all(c)
	await frames(2)
	var sq := measure(c, sk, drawn, smp, bind_built)
	var s := HD.st(c)
	var squashed := 0
	var sheared := 0
	var kx := float(HD.hull_row(c).get("darken", 0.45))
	var dark_ok := 0; var dark_bad := 0; var stray := 0
	for j in parts.size():
		var pn := parts[j] as MeshInstance3D
		if pn == null:
			continue
		var f: float = HL.dark_of(pn)
		if (s.saved as Dictionary).has(str(pn.get_path())):
			squashed += 1
			var bs := pn.transform.basis
			if absf(bs.x.normalized().dot(bs.y.normalized())) > 0.001 or absf(bs.y.normalized().dot(bs.z.normalized())) > 0.001 or absf(bs.x.normalized().dot(bs.z.normalized())) > 0.001:
				sheared += 1
			if absf(f - kx) <= 0.01:
				dark_ok += 1
			else:
				dark_bad += 1
		elif f < 0.99:
			stray += 1
	ok("SQUASH-EXACT", id, squashed >= 3 and float(sq.worst) <= 0.01, "%s: hits on %s: %d parts squashed (%d with a skewed basis), worst drawn error %.4f m (%s), gate 0.01 m" % [tag, str(hit), squashed, sheared, float(sq.worst), String(sq.worst_name)])
	var tb: Dictionary = drawn.get_meta("ffx02_dark") if drawn.has_meta("ffx02_dark") else {}
	var over: bool = not tb.is_empty() and drawn.material_overlay == tb.get("mat")
	# the wreck copy
	var w := Node3D.new()
	root.add_child(w)
	var fresh := (load(String(m.model)) as PackedScene).instantiate() as Node3D
	w.add_child(fresh)
	fresh.visible = false
	await frames(2)
	HD.apply_to_model(c, fresh)
	await frames(2)
	var fd := fresh.find_child("FFX02_SKINNED", true, false) as MeshInstance3D
	var w_dark := 0
	var fsk: Skeleton3D = fresh.find_children("*", "Skeleton3D", true, false)[0]
	for pn in (fsk.get("parts") as Array):
		if pn != null and HL.dark_of(pn) < 0.99:
			w_dark += 1
	var w_over: bool = fd != null and fd.has_meta("ffx02_dark") and fd.material_overlay == (fd.get_meta("ffx02_dark") as Dictionary).get("mat")
	# pictures
	var pix := "no renderer"
	var pix_ok := true
	var shots := {}
	if windowed:
		var vs := views(HD.box_of(c))
		var worst_dark := 0; var worst_bright := 0
		for v in vs:
			cam.look_at_from_position(c.global_transform * (v[1] as Vector3), c.global_transform * HD.box_of(c).get_center())
			var with: Image = await shot()
			var keep := drawn.material_overlay
			drawn.material_overlay = null
			var without: Image = await shot()
			drawn.material_overlay = keep
			var dd := diff(without, with)
			worst_dark = maxi(worst_dark, int(dd.darker)) if v == vs[0] else mini(worst_dark, int(dd.darker))
			worst_bright = maxi(worst_bright, int(dd.brighter))
			shots[v[0]] = with
			if save != "":
				DirAccess.make_dir_recursive_absolute(save)
				with.save_png("%s/%s_%s_merged.png" % [save, id, v[0]])
		pix_ok = worst_dark >= 300 and worst_bright <= 20
		pix = "fewest darker pixels over the views %d (gate >= 300), brighter %d (gate <= 20)" % [worst_dark, worst_bright]
	# reset
	w.queue_free()
	HD.reset(c)
	await frames(2)
	var rs := measure(c, sk, drawn, smp, bind_built)
	var left := 0
	for pn in parts:
		if pn != null and HL.dark_of(pn) < 0.99:
			left += 1
	var bind_back := 0
	for i in drawn.skin.get_bind_count():
		if not drawn.skin.get_bind_pose(i).is_equal_approx(bind_built[i]):
			bind_back += 1
	ok("CRUMPLE-DARKEN", id, squashed >= 3 and dark_ok == squashed and dark_bad == 0 and stray == 0 and over and w_dark == squashed and w_over and left == 0 and drawn.material_overlay == null and float(rs.worst) <= 0.001 and bind_back == 0,
		"%s: %d crumpled parts, %d at factor %.2f, %d not, %d other parts darkened, overlay pass on the drawing %s; wreck copy %d darkened, overlay %s; after reset %d darkened, overlay %s, parts back within %.4f m, %d bind poses not restored" % [tag, squashed, dark_ok, kx, dark_bad, stray, over, w_dark, w_over, left, "off" if drawn.material_overlay == null else "STILL ON", float(rs.worst), bind_back])
	if windowed:
		ok("DARK-PIXELS", id, pix_ok, "%s: %s" % [tag, pix])
	var cbox := HD.box_of(c)
	var cx := c.global_transform
	c.queue_free()
	await frames(3)
	# ---- LOOK: the full (unmerged) model with the same hits, at the same node path
	if windowed and m.has("model_full"):
		var cfull := craft(id, String(m.model_full), "GapProbe_" + id)
		await frames(2)
		var base_mean := 0.0; var base_off := 0.0
		for v in views(cbox):
			cam.look_at_from_position(cx * (v[1] as Vector3), cx * cbox.get_center())
			var im0: Image = await shot()
			var d0 := diff(im0, shots0[v[0]])
			base_mean = maxf(base_mean, float(d0.mean)); base_off = maxf(base_off, float(d0.off_pct))
		hit_all(cfull)
		await frames(2)
		var worst_mean := 0.0; var worst_off := 0.0
		for v in views(cbox):
			cam.look_at_from_position(cx * (v[1] as Vector3), cx * cbox.get_center())
			var im: Image = await shot()
			var dd := diff(im, shots[v[0]])
			worst_mean = maxf(worst_mean, float(dd.mean)); worst_off = maxf(worst_off, float(dd.off_pct))
			if save != "":
				im.save_png("%s/%s_%s_full.png" % [save, id, v[0]])
		print("FFXGAPS LOOK info %s: %s: merged against the full model, same hits: worst view mean %.2f/255, %.2f%% of pixels off by > 8/255; undamaged the two differ by %.2f/255, %.2f%%" % [id, tag, worst_mean, worst_off, base_mean, base_off])
		cfull.queue_free()
		await frames(3)
