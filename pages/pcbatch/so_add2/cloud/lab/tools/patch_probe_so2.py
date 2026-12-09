# SHELLOPEN ADD2 probe = ADD1 probe 5e76ee80 + region arms, set-up build, TODAY baseline (Claude2, 9 Dec 2026). Fiction: a video game.
import sys, hashlib
src, dst = sys.argv[1], sys.argv[2]
raw = open(src, 'rb').read(); assert hashlib.sha256(raw).hexdigest().startswith('5e76ee80'), 'not the ADD1 probe'
s = raw.decode().replace('\r\n', '\n')
def rep(a, b, n=1):
    global s
    assert s.count(a) == n, (a[:60], s.count(a)); s = s.replace(a, b)
rep("## Args (after --):", """## ADD2 (Claude1 04:12Z + 05:04Z 9 Dec): the pod trim is on in BOTH ramp states and the rest of the open air is cut (pods, strips, gear wells, part 8 under
##   the shut ramp, part 7 under the hinge and the cockpit stair). SETUP = the state is built when the craft is set up (aboard.gd's second hook line),
##   before the probe's first ramp call. REGIONS = lines through open air the ADD1 shell still filled (tests/v68/shellopen/so_regions_68.json, from the
##   drawn model: each line's 'air' = the stretches where it is more than 10 cm from every drawn face); per region and ramp state: AIR STOPS = the
##   craft's shell stops a line inside such a stretch (5 mm margins), THROUGH = a line with a drawn hit gets more than 12 cm past it; gate: AIR STOPS 0
##   and NEW THROUGH 0 (through now, not through with TODAY's shell); the file's gate per region: zero (UP, UPPLATE, HINGEPLATE), fewer (fewer AIR
##   STOPS than TODAY, same run), report (STAIR, STRIP, EYE: printed only; the whole-shell re-cut is a separate job). TODAY = every original part on, every piece off (the shell before shellopen),
##   measured in the same run (test code flips the flags, then shellopen.s own _flags() puts them back). PODS must now reach the player in both ramp
##   states; NEW HOLES also counts 'b' lines that reach the player OPEN or UP but not TODAY. UP vs TODAY (mouth/bay rows the same) is printed.
##   Reds (lab only, REACH_SHELLOPEN_CONTROL): nopods / add1pods (pod, strip, gear regions), noup (UP, UPPLATE), oldstair (STAIR), oldhinge (HINGE).
## Args (after --):""")
rep('const PLATE := "res://tests/v68/shellopen/so_plate_68.json"   ## ADD1\n', 'const PLATE := "res://tests/v68/shellopen/so_plate_68.json"   ## ADD1\nconst REGIONS := "res://tests/v68/shellopen/so_regions_68.json"   ## ADD2\nconst HOOK_LINE2 := "load(\\"res://fps/v68/shellopen/shellopen.gd\\").ensure(c)"   ## ADD2\n')
# hook check: both lines
rep("""	if n == 1 and i >= 0 and t.substr(i + 19).strip_edges(true, false).begins_with(HOOK_LINE):
		return "present"
""", """	if n == 1 and i >= 0 and t.substr(i + 19).strip_edges(true, false).begins_with(HOOK_LINE):
		var n2 := t.count(HOOK_LINE2)   # ADD2: the set-up line, right under the vulengines ensure(c) line
		var j := t.find("vulengines.gd\\").ensure(c)")
		var k := t.find("\\n", j)
		if n2 == 1 and j >= 0 and k >= 0 and t.substr(k + 1).strip_edges(true, false).begins_with(HOOK_LINE2):
			return "present"
		return "absent (ADD2 set-up line)" if n2 == 0 else "BAD (ADD2 set-up line not right under the vulengines ensure(c) line)"
""")
# new functions before _l3
rep("func _l3(w: Vector3) -> Vector3:", '''## ADD2 TODAY: every original part on and every shellopen piece off (on = true), or shellopen's own flags back (on = false)
func _today(on: bool) -> void:
	var st = (craft as Object).get_meta(SO.META, null)
	if not (st is Dictionary):
		return
	if on:
		for c in st.pieces + st.up + st.always:
			if is_instance_valid(c):
				(c as CollisionShape3D).set_deferred("disabled", true)
		for c in st.orig + st.orig_up + st.orig_always:
			if is_instance_valid(c):
				(c as CollisionShape3D).set_deferred("disabled", false)
	else:
		SO._flags(st, bool(st.open))
	await physics_frame
	await physics_frame


## ADD2 REGIONS: each line once (lines of the regions listed for this ramp state; "today" = all): {"reg": {region: counts}, "thr": {line index: true}}
func _regions(RG, state: String) -> Dictionary:
	var out := {"reg": {}, "thr": {}, "us": 0, "rays": 0}
	if not (RG is Dictionary):
		return out
	var ss: PhysicsDirectSpaceState3D = game.get_world_3d().direct_space_state
	game.player.global_position = X * Vector3(30.0, 0.0, -40.0)
	await physics_frame
	await physics_frame
	var shells: Array = SO._shells(craft)
	for li in (RG.lines as Array).size():
		var L: Dictionary = RG.lines[li]
		var reg := String(L.region)
		if state != "today" and not (state in (RG.states.get(reg, []) as Array)):
			continue
		if not out.reg.has(reg):
			out.reg[reg] = {"n": 0, "air": 0, "through": 0, "new_through": 0, "worst": 0.0, "by": {}, "first": ""}
		var r: Dictionary = out.reg[reg]
		var o: Vector3 = X * Vector3(float(L["from"][0]), float(L["from"][1]), float(L["from"][2]))
		var d: Vector3 = X.basis * Vector3(float(L["dir"][0]), float(L["dir"][1]), float(L["dir"][2]))
		var iv: Array = L.air
		var t_end: float = (float(L.t_hit) + 0.5) if L.t_hit != null else ((float(iv[iv.size() - 1][1]) + 0.5) if iv.size() > 0 else 1.0)
		var ex: Array[RID] = [game.player.get_rid()]
		var th := INF
		var nm := "nothing"
		for k in 8:   # the craft's shell only: anything else in the way (ground, walk floor) is passed
			var t_us := Time.get_ticks_usec()
			var h := _ray(ss, o, o + d * t_end, mask_shot, ex)
			out.us = int(out.us) + Time.get_ticks_usec() - t_us
			out.rays = int(out.rays) + 1
			if h.is_empty():
				break
			if h.collider == craft and int(h.get("shape", -1)) >= 0:
				th = o.distance_to(h.position as Vector3)
				var co := h.collider as CollisionObject3D
				var ow = co.shape_owner_get_owner(co.shape_find_owner(int(h.shape)))
				var on := String((ow as Node).name) if ow is Node else "?"
				nm = ("_".join(on.split("_").slice(1, 3))) if on.begins_with("ShellOpenV68_") else ("part %d" % shells.find(ow))
				break
			if not (h.collider is CollisionObject3D):
				break
			ex.append((h.collider as CollisionObject3D).get_rid())
		r.n += 1
		for seg in iv:
			if th > float(seg[0]) + 0.005 and th < float(seg[1]) - 0.005:
				r.air += 1
				r.worst = maxf(float(r.worst), float(seg[1]) - th)
				r.by[nm] = int(r.by.get(nm, 0)) + 1
				if String(r.first) == "":
					r.first = "from %s dir %s: stopped by %s at %.2f m, in open air until %.2f m" % [str(L["from"]), str(L["dir"]), nm, th, float(seg[1])]
				break
		if L.t_hit != null and th > float(L.t_hit) + 0.12:
			r.through += 1
			out.thr[li] = true
	return out


func _l3(w: Vector3) -> Vector3:''')
# run: set-up build check before the first ramp call, TODAY measure, regions per state
rep("""	SO.ramp(craft, false, null)   # desert: the game's hook has opened it; SHUT first (nothing happens when it is shut already or the switch is off)
	await physics_frame
	await physics_frame
	var S := await _measure(T, do_bolt, do_out)
""", """	var setup_built: bool = (craft as Object).get_meta(SO.META, null) is Dictionary   # ADD2: built at set-up (aboard.gd's second hook line)
	var RG = JSON.parse_string(FileAccess.get_file_as_string(REGIONS)) if FileAccess.file_exists(REGIONS) else null   # ADD2
	SO.ramp(craft, false, null)   # desert: the game's hook has opened it; SHUT first (nothing happens when it is shut already or the switch is off)
	await physics_frame
	await physics_frame
	var S := await _measure(T, do_bolt, do_out)
	var st0 = (craft as Object).get_meta(SO.META, null)
	var TD := S
	var rg_td := {"reg": {}, "thr": {}, "us": 0, "rays": 0}
	if st0 is Dictionary:   # ADD2 TODAY: the shell before shellopen, same run
		await _today(true)
		TD = await _measure(T, do_bolt, do_out)
		rg_td = await _regions(RG, "today")
		await _today(false)
	else:   # nothing built (switch off, refused): the shell IS today's
		rg_td = await _regions(RG, "today")
	var rg_s: Dictionary = await _regions(RG, "up")
""")
for a in ['for want in ((SD.get("shut", []) as Array) + (SD.get("replace", []) as Array)) if SD is Dictionary else []:']:
    rep(a, 'for want in ((SD.get("shut", []) as Array) + (SD.get("replace", []) as Array) + (SD.get("always", []) as Array) + (SD.get("replace_up", []) as Array)) if SD is Dictionary else []:')
rep("""	var built: String = ("%d pieces for %d parts off, open %s" % [(st.pieces as Array).size(), (st.orig as Array).size(), str(SO.is_open(craft))]) if st is Dictionary else ("none (refused: '%s')" % String(SO.stats.refused))""",
"""	var built: String = ("%d pieces for %d parts off, open %s; ADD2: %d always pieces for %d parts, %d ramp-up pieces for %d parts; at set-up %s" % [(st.pieces as Array).size(), (st.orig as Array).size(), str(SO.is_open(craft)), (st.always as Array).size(), (st.orig_always as Array).size(), (st.up as Array).size(), (st.orig_up as Array).size(), str(setup_built)]) if st is Dictionary else ("none (refused: '%s')" % String(SO.stats.refused))""")
rep("""	var pods_o: Array = await _pods(do_bolt)
	var pl_dn: Dictionary = await _plate(PT.down if PT is Dictionary else [])
""", """	var pods_o: Array = await _pods(do_bolt)
	var pl_dn: Dictionary = await _plate(PT.down if PT is Dictionary else [])
	var rg_o: Dictionary = await _regions(RG, "open")   # ADD2
""")
rep("""	var pl_up: Dictionary = await _plate(PT.up if PT is Dictionary else [])
""", """	var pl_up: Dictionary = await _plate(PT.up if PT is Dictionary else [])
	var rg_u: Dictionary = await _regions(RG, "up")   # ADD2 (after the ramp went down and back up)
""")
rep("""	var verdict_ok := on and hook == "present" and st is Dictionary and (st.pieces as Array).size() > 0
""", """	var verdict_ok := on and hook == "present" and st is Dictionary and (st.pieces as Array).size() > 0 and setup_built
""")
rep("""	for gun in (["rifle", "plasma"] if do_bolt else ["rifle"]):
		holes += _new_holes(T, S, O, gun)
""", """	for gun in (["rifle", "plasma"] if do_bolt else ["rifle"]):
		holes += _new_holes(T, S, O, gun)
		for hl in _new_holes(T, TD, O, gun) + _new_holes(T, TD, U, gun):   # ADD2: against TODAY too, ramp down and up
			if not (hl in holes):
				holes.append(hl)
""")
# UP vs TODAY report + regions verdict, before the TIMING line print
rep("""	print("SHELLOPEN68 TIMING: %s" % timing)
""", """	print("SHELLOPEN68 TIMING: %s" % timing)
	var td_same := 0   # ADD2 REPORT: the ramp-up shell against TODAY's on the mouth/bay lines (the side-pod lines may now reach the player)
	var td_tot := 0
	var td_diff := []
	var td_kind := {}
	for gun in ["rifle", "plasma"]:
		for kind in ["rear", "solid"]:
			for pi in (T.poses as Array).size():
				td_tot += 1
				if TD[gun][kind][pi] == U[gun][kind][pi]:
					td_same += 1
				else:
					for k in String(U[gun][kind][pi]).length():
						if String(U[gun][kind][pi])[k] != String(TD[gun][kind][pi])[k]:
							td_diff.append("%s %s pose %d #%d %s->%s (truth %s)" % [gun, kind, pi, k, String(TD[gun][kind][pi])[k], String(U[gun][kind][pi])[k], String(T.lines[kind][pi])[k]])
							var key := ("opened" if String(U[gun][kind][pi])[k] == "1" else ("closed" if String(TD[gun][kind][pi])[k] == "1" else "other")) + " " + ("b" if String(T.lines[kind][pi])[k] == "b" else "c/e")
							td_kind[key] = int(td_kind.get(key, 0)) + 1
	print("SHELLOPEN68 UP vs TODAY (report): %d of %d pose rows the same; differing lines %d %s (opened = now reaches the player; b = drawn hull in the way); first: %s" % [td_same, td_tot, td_diff.size(), JSON.stringify(td_kind), ", ".join(PackedStringArray(td_diff.slice(0, 6)))])
	var reg_txt := []
	var reg_bad := 0
	if RG is Dictionary:
		for reg in (RG.states as Dictionary).keys():
			for stn in RG.states[reg]:
				var R: Dictionary = (rg_o if stn == "open" else rg_u).reg.get(reg, {"n": 0, "air": 0, "through": 0, "worst": 0.0, "by": {}, "first": ""})
				var RT: Dictionary = rg_td.reg.get(reg, {"n": 0, "air": 0, "through": 0})
				var nt := 0
				for li in (rg_o if stn == "open" else rg_u).thr:
					if String(RG.lines[li].region) == reg and not rg_td.thr.has(li):
						nt += 1
				var gt := String((RG.gate as Dictionary).get(reg, "zero"))
				var ok: bool = gt == "report" or (int(R.n) > 0 and nt == 0 and (int(R.air) == 0 if gt == "zero" else int(R.air) < int(RT.air)))
				if not ok:
					reg_bad += 1
				print("SHELLOPEN68 REGION %s %s: %s (gate %s); %d lines, AIR STOPS %d (today %d; up to %.2f m of open air left; by %s), THROUGH %d (today %d), NEW THROUGH %d%s" % [reg, stn.to_upper(), ("ok" if ok else "FAIL") if gt != "report" else "report", gt, int(R.n), int(R.air), int(RT.air), float(R.worst), JSON.stringify(R.by), int(R.through), int(RT.through), nt, ("; first: " + String(R.first)) if String(R.first) != "" else ""])
				reg_txt.append("%s %s %d/%d (today %d)%s" % [reg, stn, int(R.air), int(R.n), int(RT.air), "" if ok else " FAIL"])
		var rs_same := 0   # the ramp-up regions before the ramp went down and after it came back: the same
		for reg in rg_s.reg:
			if rg_u.reg.has(reg) and int(rg_s.reg[reg].air) == int(rg_u.reg[reg].air) and int(rg_s.reg[reg].through) == int(rg_u.reg[reg].through):
				rs_same += 1
		if rs_same != (rg_s.reg as Dictionary).size():
			reg_bad += 1
		print("SHELLOPEN68 REGIONS: %d region x state rows, %d FAIL; ramp-up rows the same before and after the ramp went down: %d of %d; ray cost (REPORT, the region lines): today %.1f us, ramp down %.1f us, ramp up %.1f us per ray" % [reg_txt.size(), reg_bad, rs_same, (rg_s.reg as Dictionary).size(), float(rg_td.us) / maxf(1.0, float(rg_td.rays)), float(rg_o.us) / maxf(1.0, float(rg_o.rays)), float(rg_u.us) / maxf(1.0, float(rg_u.rays))])
	else:
		reg_bad = 1
		print("SHELLOPEN68 REGIONS: FAIL (no %s)" % REGIONS)
	if reg_bad > 0:
		verdict_ok = false
""")
rep("""	var pods_ok: bool = int(pods_o[0]) == int(pods_o[1]) and int(pods_o[1]) > 0
""", """	var pods_ok: bool = int(pods_o[0]) == int(pods_o[1]) and int(pods_o[1]) > 0 and int(pods_u[0]) == int(pods_u[1])   # ADD2: both ramp states
""")
rep("""PODS %d/%d, PLATE DOWN through %d of %d, PLATE UP through %d of %d, NEW HOLES %d, RAMP UP = SHUT %d of %d pose rows, OTHER SHELL (outside the opening, finding) %d; %.0f s" % [
		"PASS" if verdict_ok else "FAIL", "on" if on else "off", mode, a.get("yaw", "0"), hook, built, refuse.split(":")[0], timing.split(":")[0], ", ".join(PackedStringArray(parts)), int(pods_o[0]), int(pods_o[1]), int(pl_dn.through), int(pl_dn.n), int(pl_up.through), int(pl_up.n), holes.size(), same, total, other, (Time.get_ticks_msec() - t0) / 1000.0])""",
"""PODS %d/%d (up %d/%d), PLATE DOWN through %d of %d, PLATE UP through %d of %d, REGIONS FAIL %d (air stops: %s), NEW HOLES %d, RAMP UP = SHUT %d of %d pose rows, OTHER SHELL (outside the opening, finding) %d; %.0f s" % [
		"PASS" if verdict_ok else "FAIL", "on" if on else "off", mode, a.get("yaw", "0"), hook, built, refuse.split(":")[0], timing.split(":")[0], ", ".join(PackedStringArray(parts)), int(pods_o[0]), int(pods_o[1]), int(pods_u[0]), int(pods_u[1]), int(pl_dn.through), int(pl_dn.n), int(pl_up.through), int(pl_up.n), reg_bad, ", ".join(PackedStringArray(reg_txt)), holes.size(), same, total, other, (Time.get_ticks_msec() - t0) / 1000.0])""")
open(dst, 'wb').write(s.replace('\n', '\r\n').encode())
print('patched', len(s.splitlines()), 'lines')
