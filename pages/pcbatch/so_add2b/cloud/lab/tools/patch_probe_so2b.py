# SHELLOPEN ADD2b probe = ADD2 probe 5b3ffe28 + the shot hull rows (Claude2, 9 Dec 2026). Fiction: a video game.
import sys, hashlib
src, dst = sys.argv[1], sys.argv[2]
raw = open(src, 'rb').read(); assert hashlib.sha256(raw).hexdigest().startswith('5b3ffe28'), 'not the ADD2 probe'
s = raw.decode().replace('\r\n', '\n')
def rep(a, b, n=1):
    global s
    assert s.count(a) == n, (a[:70], s.count(a)); s = s.replace(a, b)
rep("## Args (after --):", """## ADD2b (Claude1 07:17Z + 07:38Z 9 Dec): SHOT collision split from MOVE collision. The craft carries a shot-only body (fps/v68/shottri: the drawn hull as
##   triangles, both faces, + convex hulls for the gear pieces and fan rotors; layer 128, mask 0) and every shot query skips the convex shell
##   (VehFix.shot_exclusions(ex)); this probe's rays do the same (_ray). With the shot body built (tri=1, the default: expected) every region is gated
##   ZERO, cabin eye lines included (AIR STOPS 0 and THROUGH 0, less the lines tests/v68/shellopen/so_shottri_68.json lists: a drawn first hit on the
##   ramp-top ghost quads, the intended doorway), mouth/bay drawn-clear lines are stopped by NO part (opening or other), NEW HOLES 0 against TODAY.
##   New rows: SHOTTRI (built: shapes, hulls, triangles per pose; convex shapes on per ramp state), ZONES (outside rounds: the zone airdmg.zone_of gives
##   with the shot body vs TODAY's shell where both hits are within 0.5 m: the same on at least 98%; a zone is per triangle, so a round on a triangle that
##   crosses a part edge can get the neighbour's zone; differences are listed; a hit inside parts of both zones counts as the same), MOVING (the craft moved 0.5 m a tick: the shot body's lag in ticks
##   vs the craft's own convex body: <= 1 and the same), OWNGUN (a query that skips the craft skips its shot body too: its own guns), SHOTPATHS (code
##   audit: every line under res://fps, client, sim that ORs VehFix.shot_mask() into a query also passes VehFix.shot_exclusions(), or goes through
##   hudc.gd aim_ray, which does; + the VehFix definition and the 3 zone hooks). TODAY = also the shot body out (shottri.gd set_live, lab/test only).
##   Reds: REACH_SHOTTRI_V68=off (not built), REACH_SHOTTRI_CONTROL=noback (back faces off: rounds fired inside go out) / noexclude (shots still meet
##   the convex shell) / zoneshift (each shape gets the next shape's zone: ZONES), one hook removed (SHOTPATHS n-1 of n), every hook out (tools/hook_shottri_v68.py --remove).
## Args (after --):""")
rep('const HOOK_LINE2 := "load(\\"res://fps/v68/shellopen/shellopen.gd\\").ensure(c)"   ## ADD2\n',
    'const HOOK_LINE2 := "load(\\"res://fps/v68/shellopen/shellopen.gd\\").ensure(c)"   ## ADD2\n'
    'const TRI_PATH := "res://fps/v68/shottri/shottri.gd"   ## ADD2b\nconst TRI_SKIP := "res://tests/v68/shellopen/so_shottri_68.json"   ## ADD2b\n'
    'const VEHFIX := "res://fps/v58/vehfix_v58.gd"   ## ADD2b\n')
rep("var aboard = null   # the craft's CraftW1 node (aboard.gd)\n", """var aboard = null   # the craft's CraftW1 node (aboard.gd)
var VF = null   # ADD2b: VehFix (shot_exclusions)
var vf_ex := false
var TRI = null
var tri_dummy := {}   # shape index -> a stand-in Node named ShotTri_<shape name> (the shot body's shapes have no owner node)
var shells_c: Array = []
""")
rep("""	mask_shot = ms | vf
""", """	mask_shot = ms | vf
	VF = load(VEHFIX)   # ADD2b: the probe's rays skip what the game's shot queries skip
	vf_ex = FileAccess.get_file_as_string(VEHFIX).contains("static func shot_exclusions(")
""")
rep("""func _ray(ss: PhysicsDirectSpaceState3D, p0: Vector3, p1: Vector3, mask: int, ex: Array[RID] = []) -> Dictionary:
	return ss.intersect_ray(PhysicsRayQueryParameters3D.create(p0, p1, mask, ex))
""", """func _ray(ss: PhysicsDirectSpaceState3D, p0: Vector3, p1: Vector3, mask: int, ex: Array[RID] = []) -> Dictionary:
	var e: Array[RID] = []
	e.assign(VF.shot_exclusions(ex) if vf_ex and (mask & 128) != 0 else ex)   # ADD2b: as every shot query of the game
	return ss.intersect_ray(PhysicsRayQueryParameters3D.create(p0, p1, mask, e))


## ADD2b: the owner of a shape the craft was hit on; a shot-body shape (index >= shottri BASE) gets a stand-in Node "ShotTri_<shape name>" (meta part)
func _own(co: CollisionObject3D, idx: int):
	if TRI != null and idx >= int(TRI.BASE) and co == craft and (craft as Object).has_meta(TRI.META):
		if not tri_dummy.has(idx):
			var st: Dictionary = craft.get_meta(TRI.META)
			var nm := String(st.names[idx - int(TRI.BASE)])
			var n := Node.new()
			n.name = "ShotTri_" + nm
			n.set_meta("part", 4 if nm.begins_with("ramp") else (int(nm.substr(5)) if nm.begins_with("part_") else -1))
			tri_dummy[idx] = n
		return tri_dummy[idx]
	return co.shape_owner_get_owner(co.shape_find_owner(idx))
""")
rep("""		var co := h.collider as CollisionObject3D
		var ow = co.shape_owner_get_owner(co.shape_find_owner(int(h.shape)))
		if ow in opening or (ow is Node and String((ow as Node).name).begins_with("ShellOpenV68_")):
			return "o"
		return "x"
""", """		var co := h.collider as CollisionObject3D
		var ow = _own(co, int(h.shape))
		if ow in opening or (ow is Node and String((ow as Node).name).begins_with("ShellOpenV68_")):
			return "o"
		if ow is Node and (ow as Node).has_meta("part") and int(ow.get_meta("part")) >= 0 and int(ow.get_meta("part")) < shells_c.size() and shells_c[int(ow.get_meta("part"))] in opening:
			return "o"   # ADD2b: a shot-body shape of a part the opening swaps
		return "x"
""")
rep("""							var ow = co.shape_owner_get_owner(co.shape_find_owner(int(h.shape)))
							var idx: int = SO._shells(craft).find(ow)
""", """							var ow = _own(co, int(h.shape))
							var idx: int = SO._shells(craft).find(ow)
""")
rep("""				var ow = co.shape_owner_get_owner(co.shape_find_owner(int(h.shape)))
				var on := String((ow as Node).name) if ow is Node else "?"
				if on.begins_with("ShellOpenV68_"):
					nm = on
				else:
					nm = "part %d" % shells.find(ow)
				var is_plate := on.begins_with("ShellOpenV68_add_ramp_plate")
""", """				var ow = _own(co, int(h.shape))
				var on := String((ow as Node).name) if ow is Node else "?"
				if on.begins_with("ShellOpenV68_") or on.begins_with("ShotTri_"):
					nm = on
				else:
					nm = "part %d" % shells.find(ow)
				var is_plate := on.begins_with("ShellOpenV68_add_ramp_plate") or on == "ShotTri_ramp_down"   # ADD2b: the lowered ramp's shot shape
""")
# TODAY: the shot body out too
rep("""func _today(on: bool) -> void:
	var st = (craft as Object).get_meta(SO.META, null)
	if not (st is Dictionary):
		return
""", """func _today(on: bool) -> void:
	if TRI != null:
		TRI.set_live(craft, not on)   # ADD2b: TODAY = no shot body, shots meet the convex shell (lab/test only)
	var st = (craft as Object).get_meta(SO.META, null)
	if not (st is Dictionary):
		await physics_frame
		await physics_frame
		return
""")
# regions: skip list, naming
rep("""func _regions(RG, state: String) -> Dictionary:
	var out := {"reg": {}, "thr": {}, "us": 0, "rays": 0}
""", """func _regions(RG, state: String, skip: Array = []) -> Dictionary:
	var out := {"reg": {}, "thr": {}, "us": 0, "rays": 0}
""")
rep("""			out.reg[reg] = {"n": 0, "air": 0, "through": 0, "new_through": 0, "worst": 0.0, "by": {}, "first": ""}""",
    """			out.reg[reg] = {"n": 0, "air": 0, "through": 0, "new_through": 0, "worst": 0.0, "by": {}, "first": "", "skip": 0, "first_thr": ""}""")
rep("""				var ow = co.shape_owner_get_owner(co.shape_find_owner(int(h.shape)))
				var on := String((ow as Node).name) if ow is Node else "?"
				nm = ("_".join(on.split("_").slice(1, 3))) if on.begins_with("ShellOpenV68_") else ("part %d" % shells.find(ow))
""", """				var ow = _own(co, int(h.shape))
				var on := String((ow as Node).name) if ow is Node else "?"
				nm = ("_".join(on.split("_").slice(1, 3))) if on.begins_with("ShellOpenV68_") else (("tri " + on.substr(8)) if on.begins_with("ShotTri_") else ("part %d" % shells.find(ow)))
""")
rep("""		if L.t_hit != null and th > float(L.t_hit) + 0.12:
			r.through += 1
			out.thr[li] = true
""", """		if L.t_hit != null and th > float(L.t_hit) + 0.12:
			if li in skip:   # ADD2b: the drawn first hit is a ramp-top ghost quad (the intended doorway; so_shottri_68.json)
				r.skip += 1
				continue
			r.through += 1
			out.thr[li] = true
			if String(r.first_thr) == "":
				r.first_thr = "from %s dir %s: drawn hit at %.2f m, %s" % [str(L["from"]), str(L["dir"]), float(L.t_hit), ("got to %.2f m (%s)" % [th, nm]) if th < INF else "nothing on the craft"]
""")
# new functions before _l3
rep("""func _l3(w: Vector3) -> Vector3:""", """## ADD2b ZONES: outside rounds from a ring of shooters (35 m, 24 bearings, 3 m and 10 m up) at every original part's centre: per line the zone
## airdmg.zone_of names and the hit point ("" = not the craft)
func _zones() -> Array:
	var ss: PhysicsDirectSpaceState3D = game.get_world_3d().direct_space_state
	game.player.global_position = X * Vector3(30.0, 0.0, -40.0)
	await physics_frame
	await physics_frame
	var AD = load("res://fps/v66/crash/airdmg.gd")
	var out := []
	for sh in shells_c.slice(0, 31):
		var c := Vector3.ZERO
		var pts: PackedVector3Array = ((sh as CollisionShape3D).shape as ConvexPolygonShape3D).points if (sh as CollisionShape3D).shape is ConvexPolygonShape3D else PackedVector3Array()
		for p in pts:
			c += p
		c = (sh as Node3D).position + c / maxf(1.0, pts.size())
		for k in 24:
			for hy in [3.0, 10.0]:
				var a := Vector3(35.0 * sin(TAU * k / 24.0), hy, -5.0 + 35.0 * cos(TAU * k / 24.0))
				var o: Vector3 = X * a
				var e: Vector3 = o + (X * c - o).normalized() * 80.0
				var h := _ray(ss, o, e, mask_shot, [game.player.get_rid()] as Array[RID])
				if h.is_empty() or h.collider != craft:
					out.append(["", Vector3.INF])
				else:
					var ow = _own(craft as CollisionObject3D, int(h.shape))
					out.append([String(AD.zone_of(craft, int(h.shape))), h.position as Vector3, String((ow as Node).name) if ow is Node else "?", a, c])
	return out


## ADD2b MOVING: the craft moved 0.5 m a tick along +x for 40 ticks (a script move, as the bare stand-in); after each tick a ray along +x at the craft's side
## (craft frame y 4, z -5) meets the convex shell (mask 4, nothing skipped) and the shot body (mask 128); lag = how many ticks behind the craft's
## transform each body's hit is (from the hit offset at rest)
func _moving() -> Dictionary:
	var ss: PhysicsDirectSpaceState3D = game.get_world_3d().direct_space_state
	var c3 := craft as Node3D
	var T0 := c3.global_transform
	var r := {"n": 0, "conv": [], "tri": [], "max_conv": 0.0, "max_tri": 0.0, "diff": 0.0, "rest_conv": INF, "rest_tri": INF}
	var off := func(mask: int) -> float:
		var o: Vector3 = c3.global_transform * Vector3(-40.0, 4.0, -5.0)
		var h := ss.intersect_ray(PhysicsRayQueryParameters3D.create(o, o + c3.global_transform.basis.x * 80.0, mask, [game.player.get_rid()] as Array[RID]))
		return INF if h.is_empty() else (c3.global_transform.affine_inverse() * (h.position as Vector3)).x
	await physics_frame
	await physics_frame
	r.rest_conv = off.call(4)
	r.rest_tri = off.call(128)
	for k in 40:
		c3.global_position += c3.global_transform.basis.x * 0.5
		await physics_frame
		var lc: float = (float(r.rest_conv) - float(off.call(4))) / 0.5 if float(r.rest_conv) < INF else INF
		var lt: float = (float(r.rest_tri) - float(off.call(128))) / 0.5 if float(r.rest_tri) < INF else INF
		(r.conv as Array).append(snappedf(lc, 0.01))
		(r.tri as Array).append(snappedf(lt, 0.01))
		r.max_conv = maxf(float(r.max_conv), absf(lc))
		r.max_tri = maxf(float(r.max_tri), absf(lt))
		r.diff = maxf(float(r.diff), absf(lt - lc))
		r.n += 1
	c3.global_transform = T0
	await physics_frame
	await physics_frame
	return r


## ADD2b OWNGUN: rays from inside the cabin out through its walls (8 bearings, eye height) with the craft itself skipped (its own gun) must meet nothing
## of the craft; with nothing skipped (a soldier aboard) they must meet the shot body
func _owngun() -> Array:
	var ss: PhysicsDirectSpaceState3D = game.get_world_3d().direct_space_state
	game.player.global_position = X * Vector3(30.0, 0.0, -40.0)
	await physics_frame
	await physics_frame
	var skip_ok := 0
	var wall_ok := 0
	var n := 0
	for k in 8:
		var o: Vector3 = X * Vector3(0.0, 4.6, -6.5)
		var d: Vector3 = X.basis * Vector3(sin(TAU * k / 8.0), 0.15, cos(TAU * k / 8.0)).normalized()
		var h1 := _ray(ss, o, o + d * 40.0, mask_shot, [(craft as CollisionObject3D).get_rid(), game.player.get_rid()] as Array[RID])
		var h2 := _ray(ss, o, o + d * 40.0, mask_shot, [game.player.get_rid()] as Array[RID])
		n += 1
		if h1.is_empty() or h1.collider != craft:
			skip_ok += 1
		if not h2.is_empty() and h2.collider == craft and int(h2.get("shape", -1)) >= (int(TRI.BASE) if TRI != null else 1 << 30):
			wall_ok += 1
	return [skip_ok, wall_ok, n]


## ADD2b SHOTPATHS: every code line under res://fps, res://client, res://sim that ORs VehFix.shot_mask() into a query must pass VehFix.shot_exclusions()
## (or go through hudc.gd aim_ray, hooked); the VehFix definition and the zone hooks (airdmg zone_of + piece_local, craftw1 loader zone_of) present
func _shotpaths() -> Dictionary:
	var r := {"sites": 0, "ok": 0, "miss": [], "def": false, "zones": 0, "hudc": false}
	var hud := FileAccess.get_file_as_string("res://fps/v66/hudc/hudc.gd")
	r.hudc = hud.contains("shot_exclusions(ex) if (mask & 128) != 0 else ex")
	var vft := FileAccess.get_file_as_string(VEHFIX).replace("\\r\\n", "\\n")
	r.def = vft.contains("static func shot_exclusions(ex = []) -> Array:\\n\\tif _shottri == null:\\n\\t\\t_shottri = load(\\"res://fps/v68/shottri/shottri.gd\\")\\n\\treturn _shottri.exclusions(ex)")
	var ad := FileAccess.get_file_as_string("res://fps/v66/crash/airdmg.gd")
	r.zones = ad.count("shottri.gd\\").zone_of(c, shape_idx)") + ad.count("shottri.gd\\").piece_local(c, shape_idx)") + FileAccess.get_file_as_string("res://fps/v66/craftw1/loader.gd").count("shottri.gd\\").zone_name(collider, shape_index)")
	var stack := ["res://fps", "res://client", "res://sim"]
	while stack.size() > 0:
		var dpath: String = stack.pop_back()
		var da := DirAccess.open(dpath)
		if da == null:
			continue
		for sub in da.get_directories():
			stack.append(dpath + "/" + sub)
		for f in da.get_files():
			var fp := dpath + "/" + f
			if not f.ends_with(".gd") or fp == VEHFIX or fp.begins_with("res://fps/v68/shottri/"):
				continue
			var t := FileAccess.get_file_as_string(fp)
			if not t.contains("shot_mask()"):
				continue
			var ln := 0
			for line in t.split("\\n"):
				ln += 1
				var code := line.strip_edges()
				if not code.contains("shot_mask()") or code.begins_with("#"):
					continue
				if code.find("#") >= 0 and code.find("#") < code.find("shot_mask()"):
					continue   # in a comment
				r.sites += 1
				if code.contains("VehFix.shot_exclusions(") or code.contains("vehfix_v58.gd\\").shot_exclusions(") or (code.contains("hudc.gd\\").aim_ray(") and bool(r.hudc)):   # not director.gd's own _shot_exclusions(
					r.ok += 1
				else:
					(r.miss as Array).append("%s:%d" % [fp.trim_prefix("res://"), ln])
	return r


func _l3(w: Vector3) -> Vector3:""")
# _run
rep("""	X = (craft as Node3D).global_transform
	_masks()
""", """	X = (craft as Node3D).global_transform
	_masks()
	TRI = load(TRI_PATH) if ResourceLoader.exists(TRI_PATH) else null   # ADD2b
	var want_tri := String(a.get("tri", "1")) == "1"
	var SK = JSON.parse_string(FileAccess.get_file_as_string(TRI_SKIP)) if FileAccess.file_exists(TRI_SKIP) else null
	var sk_o: Array = []   # line indices (JSON numbers are floats: as ints, for 'in')
	var sk_u: Array = []
	for v in (SK.regions.open if SK is Dictionary else []):
		sk_o.append(int(v))
	for v in (SK.regions.up if SK is Dictionary else []):
		sk_u.append(int(v))
""")
rep("""	var shells: Array = SO._shells(craft)
	for want in""", """	var shells: Array = SO._shells(craft)
	shells_c = shells
	var tagged := "game"
	if TRI != null and (craft as Object).has_meta(TRI.META) and shells.size() > 0 and not (shells[0] as Object).has_meta("dmgzone_v66"):   # ADD2b (ZONES; the shot body built): the bare stand-in's parts carry no zone; tag them as loader.gd tag_parts does
		var colz = JSON.parse_string(FileAccess.get_file_as_string("res://assets/v66/ffx02/trebuchet_e2/trebuchet_e2-collision.json"))
		var zl: Array = colz.get("zones", []) if colz is Dictionary else []
		for i in mini(zl.size(), shells.size()):
			(shells[i] as Object).set_meta("dmgzone_v66", String(zl[i]))
		tagged = "probe (the bare stand-in has none; as loader.gd tag_parts)"
	var tri_built: bool = TRI != null and (craft as Object).has_meta(TRI.META) and craft.get_meta(TRI.META) is Dictionary   # ADD2b: built at set-up
	for want in""")
rep("""	var S := await _measure(T, do_bolt, do_out)
	var st0 = (craft as Object).get_meta(SO.META, null)
	var TD := S
	var rg_td := {"reg": {}, "thr": {}, "us": 0, "rays": 0}
	if st0 is Dictionary:   # ADD2 TODAY: the shell before shellopen, same run
		await _today(true)
		TD = await _measure(T, do_bolt, do_out)
		rg_td = await _regions(RG, "today")
		await _today(false)
""", """	var S := await _measure(T, do_bolt, do_out)
	var st0 = (craft as Object).get_meta(SO.META, null)
	var TD := S
	var rg_td := {"reg": {}, "thr": {}, "us": 0, "rays": 0}
	var zt: Array = []
	if tri_built:
		zt = await _zones()   # ADD2b: zones with the shot body (ramp up)
	var zc: Array = []
	if st0 is Dictionary:   # ADD2 TODAY: the shell before shellopen, same run
		await _today(true)
		TD = await _measure(T, do_bolt, do_out)
		rg_td = await _regions(RG, "today")
		if tri_built:
			zc = await _zones()   # ADD2b: TODAY's zones (the convex shell)
		await _today(false)
""")
rep("""	var rg_s: Dictionary = await _regions(RG, "up")
""", """	var rg_s: Dictionary = await _regions(RG, "up", sk_u)
""")
rep("""	print("SHELLOPEN68 BUILT: %s (switch %s)" % [built, "on" if on else "off"])
""", """	print("SHELLOPEN68 BUILT: %s (switch %s)" % [built, "on" if on else "off"])
	var conv_dn := _conv_on()   # ADD2b: the craft's convex shapes on, ramp down
""")
rep("""	var rg_o: Dictionary = await _regions(RG, "open")   # ADD2
""", """	var rg_o: Dictionary = await _regions(RG, "open", sk_o)   # ADD2
""")
rep("""	var rg_u: Dictionary = await _regions(RG, "up")   # ADD2 (after the ramp went down and back up)
""", """	var rg_u: Dictionary = await _regions(RG, "up", sk_u)   # ADD2 (after the ramp went down and back up)
	var conv_up := _conv_on()   # ADD2b
""")
rep("""			if int(co.o) > 0:
				verdict_ok = false
""", """			if int(co.o) > 0 or (want_tri and int(co.x) > 0):   # ADD2b: the shot body = the drawn hull: NO part may stop a drawn-clear line
				verdict_ok = false
""")
rep("""				var gt := String((RG.gate as Dictionary).get(reg, "zero"))
				var ok: bool = gt == "report" or (int(R.n) > 0 and nt == 0 and (int(R.air) == 0 if gt == "zero" else int(R.air) < int(RT.air)))
				if not ok:
					reg_bad += 1
				print("SHELLOPEN68 REGION %s %s: %s (gate %s); %d lines, AIR STOPS %d (today %d; up to %.2f m of open air left; by %s), THROUGH %d (today %d), NEW THROUGH %d%s" % [reg, stn.to_upper(), ("ok" if ok else "FAIL") if gt != "report" else "report", gt, int(R.n), int(R.air), int(RT.air), float(R.worst), JSON.stringify(R.by), int(R.through), int(RT.through), nt, ("; first: " + String(R.first)) if String(R.first) != "" else ""])""",
"""				var gt := "zero, through 0" if want_tri else String((RG.gate as Dictionary).get(reg, "zero"))   # ADD2b: every region, cabin eye lines included
				var ok: bool = gt == "report" or (int(R.n) > 0 and nt == 0 and (int(R.air) == 0 if gt.begins_with("zero") else int(R.air) < int(RT.air)) and (int(R.through) == 0 or not want_tri))
				if not ok:
					reg_bad += 1
				print("SHELLOPEN68 REGION %s %s: %s (gate %s); %d lines, AIR STOPS %d (today %d; up to %.2f m of open air left; by %s), THROUGH %d (today %d), NEW THROUGH %d, past a ghost quad (not gated) %d%s%s" % [reg, stn.to_upper(), ("ok" if ok else "FAIL") if gt != "report" else "report", gt, int(R.n), int(R.air), int(RT.air), float(R.worst), JSON.stringify(R.by), int(R.through), int(RT.through), nt, int(R.get("skip", 0)), ("; first: " + String(R.first)) if String(R.first) != "" else "", ("; first through: " + String(R.first_thr)) if String(R.get("first_thr", "")) != "" else ""])""")
rep("""	var pods_ok: bool =""", """	# ADD2b rows
	var tri_txt := "not built"
	if tri_built:
		var tst: Dictionary = craft.get_meta(TRI.META)
		tri_txt = "%d shapes (%d convex hulls: gear pieces, fan rotor discs), %d triangles ramp up, %d ramp down; convex shapes on: ramp down %d, ramp up %d; + 1 shot body" % [(tst.names as Array).size(), int(tst.hulls), int(tst.tris_up), int(tst.tris_down), conv_dn, conv_up]
	elif TRI != null:
		tri_txt = "not built (switch %s, refused '%s')" % ["on" if TRI.on() else "off", String(TRI.stats.refused)]
	print("SHELLOPEN68 SHOTTRI: %s (expected: %s)" % [tri_txt, "built" if want_tri else "n/a"])
	if want_tri and not tri_built:
		verdict_ok = false
	var zn := {"close": 0, "same": 0, "tie": 0, "far": 0, "tri_only": 0, "today_only": 0, "none": 0, "diff": {}, "tie_by": {}, "far_by": {}, "list": []}
	for i in mini(zt.size(), zc.size()):
		var ht: bool = (zt[i][1] as Vector3) != Vector3.INF
		var hc: bool = (zc[i][1] as Vector3) != Vector3.INF
		if ht and hc:
			var dd: float = (zt[i][1] as Vector3).distance_to(zc[i][1] as Vector3)
			var zc0 := String(zc[i][0]) if String(zc[i][0]) != "" else "hull"   # airdmg: "" = hull (today's gear boxes; the shot body's gear hulls)
			var zt0 := String(zt[i][0]) if String(zt[i][0]) != "" else "hull"
			var key := "%s>%s" % [zc0, zt0]
			if dd <= 0.5:
				zn.close += 1
				if zt0 == zc0:
					zn.same += 1
				elif _inzone(zt[i][1] as Vector3, zt0) and _inzone(zt[i][1] as Vector3, zc0):
					zn.tie += 1   # the drawn hit lies inside (or within 3 cm of) original parts of BOTH zones: today's zone there depends on the way in
					zn.tie_by[key] = int(zn.tie_by.get(key, 0)) + 1
				else:
					zn.diff[key] = int(zn.diff.get(key, 0)) + 1
					(zn.list as Array).append("from %s at %s: today %s (%s) at %s, shot body %s (%s) at %s" % [str(zt[i][3]), str((zt[i][4] as Vector3).snapped(Vector3.ONE * 0.01)), zc0, String(zc[i][2]), str(_l3(zc[i][1] as Vector3)), zt0, String(zt[i][2]), str(_l3(zt[i][1] as Vector3))])
			else:
				zn.far += 1
				if zt0 != zc0:
					zn.far_by[key] = int(zn.far_by.get(key, 0)) + 1
		elif ht:
			zn.tri_only += 1
		elif hc:
			zn.today_only += 1
		else:
			zn.none += 1
	var zones_ok: bool = not want_tri or (int(zn.close) > 0 and float(int(zn.same) + int(zn.tie)) >= 0.98 * float(zn.close))   # gate: at least 98% (zones are per triangle; the rest sit on zone edges)
	print("SHELLOPEN68 ZONES: %s (gate: the same zone on at least 98%% of the rounds where both hit within 0.5 m; part zones tagged by the %s); %d outside rounds (24 bearings x 2 heights x 31 part centres, ramp up): both hit the craft within 0.5 m %d: same zone %d, overlap %d (the drawn hit inside original parts of both zones, today's zone there depends on the way in: %s), DIFFER %d %s; today's shell met it over 0.5 m away %d (zone differs on %d: %s); only the shot body %d, only today's shell %d, neither %d" % [
		("ok" if zones_ok else "FAIL") if want_tri else "n/a", tagged, zt.size(), int(zn.close), int(zn.same), int(zn.tie), JSON.stringify(zn.tie_by), int(zn.close) - int(zn.same) - int(zn.tie), JSON.stringify(zn.diff), int(zn.far), (zn.far_by as Dictionary).values().reduce(func(x, y): return x + y, 0), JSON.stringify(zn.far_by), int(zn.tri_only), int(zn.today_only), int(zn.none)])
	for zl in (zn.list as Array).slice(0, 16):
		print("SHELLOPEN68 ZONE DIFF %s" % zl)
	if not zones_ok:
		verdict_ok = false
	var mv: Dictionary = {}
	if tri_built and mode != "desert":   # desert: the real parked craft is not moved by the probe (the bare row measures it)
		mv = await _moving()
	var moving_ok: bool = not want_tri or mode == "desert" or (int(mv.get("n", 0)) > 0 and float(mv.max_tri) <= 1.01 and float(mv.diff) <= 0.01)
	print("SHELLOPEN68 MOVING: %s; %d ticks at 0.5 m a tick (30 m/s, a script move): the shot body's hit lags the craft's transform by up to %.2f ticks, the convex shell's by %.2f, largest difference %.2f ticks (at rest: convex x %.2f, shot body x %.2f, craft frame); per tick shot body %s" % [
		(("ok" if moving_ok else "FAIL") if mode != "desert" else "n/a (desert: the bare row moves the stand-in)") if want_tri else "n/a", int(mv.get("n", 0)), float(mv.get("max_tri", 0.0)), float(mv.get("max_conv", 0.0)), float(mv.get("diff", 0.0)), float(mv.get("rest_conv", 0.0)), float(mv.get("rest_tri", 0.0)), str((mv.get("tri", []) as Array).slice(0, 6))])
	if not moving_ok:
		verdict_ok = false
	var og: Array = [0, 0, 0]
	if tri_built:
		og = await _owngun()
	var own_ok: bool = not want_tri or (int(og[2]) > 0 and int(og[0]) == int(og[2]) and int(og[1]) == int(og[2]))
	print("SHELLOPEN68 OWNGUN: %s; rounds from inside the cabin, 8 bearings: with the craft skipped (its own gun) %d of %d meet nothing of the craft; with nothing skipped (a soldier aboard) %d of %d meet the shot body (the cabin wall)" % [("ok" if own_ok else "FAIL") if want_tri else "n/a", int(og[0]), int(og[2]), int(og[1]), int(og[2])])
	if not own_ok:
		verdict_ok = false
	var sp := _shotpaths()
	var sp_ok: bool = not want_tri or (int(sp.sites) >= 15 and int(sp.ok) == int(sp.sites) and bool(sp.def) and int(sp.zones) == 3 and bool(sp.hudc))
	print("SHELLOPEN68 SHOTPATHS: %s; %d of %d shot queries that OR VehFix.shot_mask() pass VehFix.shot_exclusions() (hudc aim_ray hooked %s), VehFix.shot_exclusions defined %s, zone hooks %d of 3; missing: %s" % [("ok" if sp_ok else "FAIL") if want_tri else "report", int(sp.ok), int(sp.sites), str(sp.hudc), str(sp.def), int(sp.zones), ", ".join(PackedStringArray(sp.miss)) if (sp.miss as Array).size() > 0 else "none"])
	if not sp_ok:
		verdict_ok = false
	var pods_ok: bool =""")
rep("""	print("SHELLOPEN68: %s (shellopen_v68 %s, mode %s, craft yaw %s) HOOK %s, BUILT %s, REFUSE %s, TIMING %s, %s, PODS %d/%d (up %d/%d), PLATE DOWN through %d of %d, PLATE UP through %d of %d, REGIONS FAIL %d (air stops: %s), NEW HOLES %d, RAMP UP = SHUT %d of %d pose rows, OTHER SHELL (outside the opening, finding) %d; %.0f s" % [
		"PASS" if verdict_ok else "FAIL", "on" if on else "off", mode, a.get("yaw", "0"), hook, built, refuse.split(":")[0], timing.split(":")[0], ", ".join(PackedStringArray(parts)), int(pods_o[0]), int(pods_o[1]), int(pods_u[0]), int(pods_u[1]), int(pl_dn.through), int(pl_dn.n), int(pl_up.through), int(pl_up.n), reg_bad, ", ".join(PackedStringArray(reg_txt)), holes.size(), same, total, other, (Time.get_ticks_msec() - t0) / 1000.0])
	quit(0)""", """	print("SHELLOPEN68: %s (shellopen_v68 %s, shottri_v68 %s, mode %s, craft yaw %s) HOOK %s, BUILT %s, SHOTTRI %s, REFUSE %s, TIMING %s, %s, PODS %d/%d (up %d/%d), PLATE DOWN through %d of %d, PLATE UP through %d of %d, REGIONS FAIL %d (air stops: %s), NEW HOLES %d, RAMP UP = SHUT %d of %d pose rows, OTHER SHELL %d, ZONES %d/%d, MOVING lag %.2f (convex %.2f), OWNGUN %d+%d/%d, SHOTPATHS %d/%d; %.0f s" % [
		"PASS" if verdict_ok else "FAIL", "on" if on else "off", ("on" if TRI.on() else "off") if TRI != null else "absent", mode, a.get("yaw", "0"), hook, built, "built" if tri_built else "not built", refuse.split(":")[0], timing.split(":")[0], ", ".join(PackedStringArray(parts)), int(pods_o[0]), int(pods_o[1]), int(pods_u[0]), int(pods_u[1]), int(pl_dn.through), int(pl_dn.n), int(pl_up.through), int(pl_up.n), reg_bad, ", ".join(PackedStringArray(reg_txt)), holes.size(), same, total, other, int(zn.same), int(zn.close), float(mv.get("max_tri", 0.0)), float(mv.get("max_conv", 0.0)), int(og[0]), int(og[1]), 2 * int(og[2]), int(sp.ok), int(sp.sites), (Time.get_ticks_msec() - t0) / 1000.0])
	for k in tri_dummy:
		(tri_dummy[k] as Node).free()
	quit(0)""")
rep("""func _l3(w: Vector3) -> Vector3:""", """## ADD2b ZONES: is the world point p inside (or within 3 cm of) an original convex part of this zone (so_shottri_68.json planes, from the collision file)
var _pz = null
func _inzone(p: Vector3, zone: String) -> bool:
	if _pz == null:
		_pz = JSON.parse_string(FileAccess.get_file_as_string(TRI_SKIP)) if FileAccess.file_exists(TRI_SKIP) else {}
	if not (_pz is Dictionary) or not _pz.has("planes"):
		return false
	var lp: Vector3 = X.affine_inverse() * p
	for i in (_pz.planes as Array).size():
		if String(_pz.zones[i]) != zone:
			continue
		var sd := -INF
		for e in _pz.planes[i]:
			sd = maxf(sd, float(e[0]) * lp.x + float(e[1]) * lp.y + float(e[2]) * lp.z + float(e[3]))
		if sd <= 0.03:
			return true
	return false


## ADD2b: the craft's convex shapes that are on (not disabled)
func _conv_on() -> int:
	var n := 0
	for c in (craft as Node).find_children("*", "CollisionShape3D", false, false):
		if not (c as CollisionShape3D).disabled:
			n += 1
	return n


func _l3(w: Vector3) -> Vector3:""")
rep("## SHELLOPEN_V68 probe (Claude2, 9 Dec 2026). Test code only. Fiction: a video game.", "## SHELLOPEN_V68 probe (Claude2, 9 Dec 2026; ADD2b shot hull rows). Test code only. Fiction: a video game.")
out = s.replace('\n', '\r\n').encode()
open(dst, 'wb').write(out); print(dst, hashlib.sha256(out).hexdigest()[:8], len(s.split('\n')), 'lines')
