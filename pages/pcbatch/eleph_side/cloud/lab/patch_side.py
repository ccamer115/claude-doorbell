# SIDE ADDENDUM: probe_eleph_68.riser.gd (4b2a506e) -> probe_eleph_68.side.gd: ROUTES legs over the platform's side steps and bow step
import sys
src, dst = sys.argv[1], sys.argv[2]
s = open(src, newline='').read()
crlf = '\r\n' in s
s = s.replace('\r\n', '\n')
def rep(old, new, n=1):
    global s
    assert s.count(old) == n, (old[:60], s.count(old))
    s = s.replace(old, new)
rep('''	R.append(["round the hull on the sand", [Vector3(-10.3, 0, -17.0), Vector3(-10.3, 0, 15.5), Vector3(10.3, 0, 15.5), Vector3(10.3, 0, -17.0), Vector3(-10.3, 0, -17.0)]])
''', '''	R.append(["round the hull on the sand", [Vector3(-10.3, 0, -17.0), Vector3(-10.3, 0, 15.5), Vector3(10.3, 0, 15.5), Vector3(10.3, 0, -17.0), Vector3(-10.3, 0, -17.0)]])
	# SIDE ADDENDUM (Claude1 02:44Z 9 Dec: "measure first"): legs over the platform's other 0.11 m steps, each its own route (routes 15-30):
	# both sides (x +-4.465, z -1.765..9.115, the 1.73 m floor strips beside them) and the bow-end face (z 9.115, the 0.8 m strip in front of it)
	for side in [-1.0, 1.0]:
		for z in [0.5, 4.0, 7.5]:
			R.append(["side step x %+.2f: strip -> up onto the platform at z %.1f" % [4.465 * side, z], [Vector3(5.3 * side, 1.48, z), Vector3(3.6 * side, 1.59, z), Vector3(2.0 * side, 1.59, z)]])
		R.append(["side step x %+.2f: platform -> down onto the strip at z 2.0" % (4.465 * side), [Vector3(3.6 * side, 1.59, 2.0), Vector3(5.3 * side, 1.48, 2.0)]])
		R.append(["side step x %+.2f: rear corner, strip -> up onto the platform on the diagonal" % (4.465 * side), [Vector3(5.3 * side, 1.48, -2.6), Vector3(3.6 * side, 1.59, -0.9), Vector3(2.0 * side, 1.59, 0.7)]])
		R.append(["side step x %+.2f: bow corner, bow strip -> up onto the platform on the diagonal" % (4.465 * side), [Vector3(4.9 * side, 1.48, 9.7), Vector3(3.6 * side, 1.59, 8.4), Vector3(2.0 * side, 1.59, 6.8)]])
	for x in [-3.0, 0.0, 3.0]:
		R.append(["bow step z 9.12: bow strip -> up onto the platform at x %+.1f" % x, [Vector3(x, 1.48, 9.6), Vector3(x, 1.59, 7.9), Vector3(x, 1.59, 6.0)]])
	R.append(["bow step z 9.12: platform -> down onto the bow strip at x +0.0", [Vector3(0, 1.59, 7.9), Vector3(0, 1.48, 9.6)]])
''')
rep('''			print("ELEDGE68 ROUTES h %.2f: %d of %d routes walked end to end" % [h, nok, R.size()])
''', '''			var sn := 0
			var sa := 0
			var sstop := []
			for r in R:   # SIDE ADDENDUM: the side / bow step legs
				if String(r.name).begins_with("side step") or String(r.name).begins_with("bow step"):
					sn += 1
					if r.ok:
						sa += 1
					else:
						sstop.append("%s at %s" % [r.name, str((r.end as Vector3).snapped(Vector3.ONE * 0.01))])
			side_line.append("%s %d of %d" % ["standing" if h > 1.5 else "crouched", sa, sn])
			print("ELEDGE68 SIDESTEP h %.2f: %d of %d legs over the side / bow steps arrived%s" % [h, sa, sn, ("; stopped: %s" % "; ".join(PackedStringArray(sstop))) if not sstop.is_empty() else ""])
			print("ELEDGE68 ROUTES h %.2f: %d of %d routes walked end to end" % [h, nok, R.size()])
''')
rep('''	var riser_line := []
''', '''	var riser_line := []
	var side_line := []
''')
rep('''mode bare, RISER ADDENDUM) HOOK %s''', '''mode bare, SIDE ADDENDUM) HOOK %s''')
rep('''RISER %s, unstick set-downs %d''', '''RISER %s, SIDESTEPS %s, unstick set-downs %d''')
rep('''("ok (%s)" if riser_ok else "FAIL (%s)") % (", ".join(PackedStringArray(riser_line)) if not riser_line.is_empty() else "not run"), sd,''',
    '''("ok (%s)" if riser_ok else "FAIL (%s)") % (", ".join(PackedStringArray(riser_line)) if not riser_line.is_empty() else "not run"), ", ".join(PackedStringArray(side_line)) if not side_line.is_empty() else "not run", sd,''')

rep("""func _route(name: String, wps: Array, h: float) -> Dictionary:
""", """func _rawcz(pts: PackedVector3Array) -> float:   # SIDE ADDENDUM: a cap's centre z in the file's frame (its own points)
	var lo := INF
	var hi := -INF
	for p in pts:
		lo = minf(lo, p.z)
		hi = maxf(hi, p.z)
	return (lo + hi) / 2.0


func _route(name: String, wps: Array, h: float) -> Dictionary:
""")
# redwedge: only the rear riser wedge (the bow wedge has the same size): its centre z < 0
rep("""				if absf(wbb.size.x - 8.93) < 0.002 and absf(wbb.size.y - 0.115) < 0.002 and absf(wbb.size.z - 0.35) < 0.002:
""", """				if absf(wbb.size.x - 8.93) < 0.002 and absf(wbb.size.y - 0.115) < 0.002 and absf(wbb.size.z - 0.35) < 0.002 and _rawcz(wpts) < 0.0:   # SIDE: the rear one only (the bow wedge has its size)
""")
rep("""		print("ELEDGE68 REDWEDGE: the riser wedge taken off the walk body after the build: %d shape(s) (the red: route 14 must stop again)" % gone)
""", """		print("ELEDGE68 REDWEDGE: the riser wedge taken off the walk body after the build: %d shape(s) (the red: route 14 must stop again)" % gone)
	# SIDE red (redside=1): the 7 PlatformStepWedges shapes (2 sides, bow end, 4 corners) taken off the walk body right after the build
	if String(a.get("redside", "0")) == "1" and wb != null:
		var gone2 := 0
		for c in wb.get_children():
			if c is CollisionShape3D and (c as CollisionShape3D).shape is ConvexPolygonShape3D:
				var spts: PackedVector3Array = ((c as CollisionShape3D).shape as ConvexPolygonShape3D).points
				var sbb := AABB(spts[0], Vector3.ZERO)
				for p in spts:
					sbb = sbb.expand(p)
				var fz := _rawcz(spts)   # the file's frame (the shape's own points; the node's transform turns them)
				sbb = (c as CollisionShape3D).transform * sbb
				if absf(sbb.size.y - 0.115) > 0.002 or absf(sbb.position.y - 1.475) > 0.002:
					continue
				var is_side := absf(sbb.size.x - 0.35) < 0.002 and absf(sbb.size.z - 10.88) < 0.002
				var is_bow := absf(sbb.size.x - 8.93) < 0.002 and absf(sbb.size.z - 0.35) < 0.002 and fz > 0.0
				var is_corner := absf(sbb.size.x - 0.35) < 0.002 and absf(sbb.size.z - 0.35) < 0.002
				if is_side or is_bow or is_corner:
					wb.remove_child(c)
					c.free()
					gone2 += 1
		print("ELEDGE68 REDSIDE: the side / bow / corner wedges taken off the walk body after the build: %d shape(s) (the red: the side and bow legs must stop again)" % gone2)
""")
rep("""			side_line.append("%s %d of %d" % ["standing" if h > 1.5 else "crouched", sa, sn])
""", """			var sspots := [Vector3(-4.73, 1.48, 0.5), Vector3(-4.73, 1.48, 4.0), Vector3(-4.73, 1.48, 7.5), Vector3(4.73, 1.48, 0.5), Vector3(4.73, 1.48, 4.0), Vector3(4.73, 1.48, 7.5),
				Vector3(-3.0, 1.48, 9.37), Vector3(0.0, 1.48, 9.37), Vector3(3.0, 1.48, 9.37)]   # the legs' old stops (cloud, wedges off)
			var shs := []
			for q in sspots:
				shs.append(h)
			var sdead: Array = await _dead8_many(sspots, shs)
			var sdn := 0
			for dd in sdead:
				sdn += int(dd)
			if sa != sn or sn != 16 or sdn != 0:
				side_ok = false
			side_line.append("%s %d of %d, %d of %d dead at the old stops" % ["standing" if h > 1.5 else "crouched", sa, sn, sdn, sdead.size() * 8])
""")
rep("""			print("ELEDGE68 SIDESTEP h %.2f: %d of %d legs over the side / bow steps arrived%s" % [h, sa, sn, ("; stopped: %s" % "; ".join(PackedStringArray(sstop))) if not sstop.is_empty() else ""])
""", """			print("ELEDGE68 SIDESTEP h %.2f: %d of %d legs over the side / bow steps arrived, bodies at the 9 old stops: %s directions dead%s -> %s" % [h, sa, sn, str(sdead), ("; stopped: %s" % "; ".join(PackedStringArray(sstop))) if not sstop.is_empty() else "", "ok" if sa == sn and sdn == 0 else "FAIL"])
""")
rep("""	var side_line := []
""", """	var side_line := []
	var side_ok := true
""")
rep("""	if riser_line.is_empty():
		riser_ok = false
""", """	if riser_line.is_empty():
		riser_ok = false
	if side_line.is_empty():
		side_ok = false
""")
rep("""and riser_ok and sd == 0""", """and riser_ok and side_ok and sd == 0""")
rep("""RISER %s, SIDESTEPS %s, unstick""", """RISER %s, SIDESTEPS %s %s, unstick""")
rep("""", ".join(PackedStringArray(side_line)) if not side_line.is_empty() else "not run", sd,""", """"ok" if side_ok else "FAIL", ("(%s)" % ", ".join(PackedStringArray(side_line))) if not side_line.is_empty() else "(not run)", sd,""")
rep("""##   UNSTICK fps/v61/veh/unstick.gd set-downs""", """##   SIDESTEPS (SIDE ADDENDUM, Claude1 02:44Z 9 Dec) routes 15-30: legs over the platform's other 0.11 m steps (both sides x +-4.465 at z 0.5 / 4.0 /
##           7.5 up, one down, the rear and bow corners on the diagonal; the bow-end face z 9.115 at x -3 / 0 / +3 up, one down). Every leg must arrive
##           and bodies at the 9 old stops (wedges off) must have 0 of 8 directions dead, standing and crouched. Wedges: PlatformStepWedges
##           (vehicles_v68.json, walk-only, 7 shapes). Red: redside=1 (those 7 shapes taken off after the build) -> the side and bow legs stop again
##   UNSTICK fps/v61/veh/unstick.gd set-downs""")

if crlf: s = s.replace('\n', '\r\n')
open(dst, 'w', newline='').write(s)
print('ok', crlf)
