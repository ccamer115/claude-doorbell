# EDGECAPS_V68 ELEPHANT RISER addendum: probe_eleph_68.gd 77c4f462 -> strict ROUTES + the riser gate (Claude1 6252677284). Fiction: a video game.
import sys, hashlib
src, out = sys.argv[1:3]
raw = open(src, "rb").read()
assert hashlib.sha256(raw).hexdigest().startswith("77c4f462")
s = raw.decode("utf-8").replace("\r\n", "\n")
def rep(a, b, n=1):
    global s
    assert s.count(a) == n, (s.count(a), a[:80])
    s = s.replace(a, b)
rep('''##   ROUTES  (ground 0) standing and crouched: sand -> ramp -> bay and back, onto the bay platform, both stairs to the bow deck and back, both bay
##           sides, the lanes beside the platform, a graze along each track row's outer face (touching it) and a loop round the hull. A route that
##           stops and LOCKS fails the row; a route that stops on drawn geometry and can still move (the platform's 0.11 m riser: no step-up) is
##           printed as a finding''', '''##   ROUTES  (ground 0) standing and crouched: sand -> ramp -> bay and back, onto the bay platform, both stairs to the bow deck and back, both bay
##           sides, the lanes beside the platform, a graze along each track row's outer face (touching it) and a loop round the hull.
##           RISER ADDENDUM (9 Dec, Claude1 6252677284): ANY route that does not arrive fails the row (LOCKED = 6+ of 8 dead at its stop, STOPPED =
##           it can still move); before, only a lock failed it and the riser stop printed as a finding
##   RISER   (RISER ADDENDUM) the walk-only wedge PlatformRiserWedge (vehicles_v68.json) up the 0.11 m bay -> platform riser (the controller has no
##           step-up): route 14 ("platform: bay -> onto the platform") must arrive, standing and crouched, and a body set at the route's old stop
##           (0, 1.48, -2.02) must have 0 of 8 directions dead. Red: redwedge=1 (the wedge's shape taken off the walk body right after the
##           build; CAPS still counts it) -> route 14 stops, ROUTES and RISER fail''')
rep('''	var rl := 0
	var rstop := 0
	var rline := []''', '''	var rl := 0
	var rstop := 0
	var rline := []
	var riser_ok := true
	var riser_line := []''')
rep('''					print("ELEDGE68 ROUTE h %.2f %s: stopped after %d of %d legs at %s, %d of 8 dead%s" % [h, r.name, r.reached, r.legs, str((r.end as Vector3).snapped(Vector3.ONE * 0.01)), r.dead, " -> LOCKED" if r.dead >= 6 else " (can move: a finding, not in the verdict)"])''',
'''					print("ELEDGE68 ROUTE h %.2f %s: stopped after %d of %d legs at %s, %d of 8 dead%s" % [h, r.name, r.reached, r.legs, str((r.end as Vector3).snapped(Vector3.ONE * 0.01)), r.dead, " -> LOCKED (fails ROUTES)" if r.dead >= 6 else " -> STOPPED (fails ROUTES: every route must arrive)"])''')
rep('''			rline.append("%s %d of %d" % ["standing" if h > 1.5 else "crouched", nok, R.size()])''', '''			rline.append("%s %d of %d" % ["standing" if h > 1.5 else "crouched", nok, R.size()])
			for r in R:   # RISER: route 14 arrives, and a body at its old stop (the riser's foot) can move every way
				if String(r.name).contains("0.11 m riser"):
					var rd := -1
					if r.ok:
						rd = (await _dead8_many([Vector3(0, 1.48, -2.02)], [h]))[0]
					if not r.ok or rd != 0:
						riser_ok = false
					riser_line.append("%s %s%s" % ["standing" if h > 1.5 else "crouched", "arrived" if r.ok else "STOPPED", (", %d of 8 dead at the old stop" % rd) if rd >= 0 else ""])
					print("ELEDGE68 RISER h %.2f: route 14 %s%s -> %s" % [h, "arrived" if r.ok else "stopped at %s" % str((r.end as Vector3).snapped(Vector3.ONE * 0.01)),
						(", a body at its old stop (0, 1.48, -2.02): %d of 8 directions dead" % rd) if rd >= 0 else "", "ok" if r.ok and rd == 0 else "FAIL"])''')
rep('''	var pass_ok := on and hook_ok and caps_ok and refuse.begins_with("ok") and jamb_ok and posts_ok and walk_ok and rl == 0 and sd == 0 and ends_sd == 0 and rear_sd == 0''',
'''	if riser_line.is_empty():
		riser_ok = false
	var pass_ok := on and hook_ok and caps_ok and refuse.begins_with("ok") and jamb_ok and posts_ok and walk_ok and rl == 0 and rstop == 0 and riser_ok and sd == 0 and ends_sd == 0 and rear_sd == 0 and posts_sd == 0''')
rep('''	print("ELEDGE68: %s (edgecaps_v68 %s, mode bare, FULL ADDENDUM 1) HOOK %s, CAPS %d/%d + swapped %d/%d, REFUSE %s, JAMB %.3f / %.3f, POSTS %s, WALKIN LOCKED %s, ENDS LOCKED %s, REAR LOCKED %s, ROUTES %s (LOCKED %d, stopped on drawn geometry %d), unstick set-downs %d (+ track-end walk-ins %d, rear-corner walk-ins %d); %.0f s" % [
		"PASS" if pass_ok else "FAIL", "on" if on else "off", hook, nc, file_caps, nrep, file_rep, refuse.split(":")[0], jl[0], jl[1], "ok" if posts_ok else "FAIL (%s)" % ", ".join(PackedStringArray(pline)),
		", ".join(PackedStringArray(wl_line)), ", ".join(PackedStringArray(el_line)) if el_line.size() > 0 else "not run", ", ".join(PackedStringArray(rr_line)) if rr_line.size() > 0 else "not run",
		", ".join(PackedStringArray(rline)), rl, rstop, sd, ends_sd, rear_sd, (Time.get_ticks_msec() - t0) / 1000.0])''',
'''	print("ELEDGE68: %s (edgecaps_v68 %s, mode bare, RISER ADDENDUM) HOOK %s, CAPS %d/%d + swapped %d/%d, REFUSE %s, JAMB %.3f / %.3f, POSTS %s, WALKIN LOCKED %s, ENDS LOCKED %s, REAR LOCKED %s, ROUTES %s (LOCKED %d, STOPPED %d), RISER %s, unstick set-downs %d (+ track-end walk-ins %d, rear-corner walk-ins %d, pillar/post walk-ins %d); %.0f s" % [
		"PASS" if pass_ok else "FAIL", "on" if on else "off", hook, nc, file_caps, nrep, file_rep, refuse.split(":")[0], jl[0], jl[1], "ok" if posts_ok else "FAIL (%s)" % ", ".join(PackedStringArray(pline)),
		", ".join(PackedStringArray(wl_line)), ", ".join(PackedStringArray(el_line)) if el_line.size() > 0 else "not run", ", ".join(PackedStringArray(rr_line)) if rr_line.size() > 0 else "not run",
		", ".join(PackedStringArray(rline)), rl, rstop, ("ok (%s)" if riser_ok else "FAIL (%s)") % (", ".join(PackedStringArray(riser_line)) if not riser_line.is_empty() else "not run"), sd, ends_sd, rear_sd, posts_sd, (Time.get_ticks_msec() - t0) / 1000.0])''')
rep('''	# JAMB (ADD1): the aft jamb pieces' lowest points
	var jl := _jamb_low(v, cb0)''', '''	# RISER red (redwedge=1): the riser wedge's shape taken off the walk body right after the build (everything else as with the switch on)
	if String(a.get("redwedge", "0")) == "1" and wb != null:
		var gone := 0
		for c in wb.get_children():
			if c is CollisionShape3D and (c as CollisionShape3D).shape is ConvexPolygonShape3D:
				var wpts: PackedVector3Array = ((c as CollisionShape3D).shape as ConvexPolygonShape3D).points
				var wbb := AABB(wpts[0], Vector3.ZERO)
				for p in wpts:
					wbb = wbb.expand(p)
				wbb = (c as CollisionShape3D).transform * wbb
				if absf(wbb.size.x - 8.93) < 0.002 and absf(wbb.size.y - 0.115) < 0.002 and absf(wbb.size.z - 0.35) < 0.002:
					wb.remove_child(c)
					c.free()
					gone += 1
		print("ELEDGE68 REDWEDGE: the riser wedge taken off the walk body after the build: %d shape(s) (the red: route 14 must stop again)" % gone)
	# JAMB (ADD1): the aft jamb pieces' lowest points
	var jl := _jamb_low(v, cb0)''')
rep('''		var PO := await _posts(0.0)''', '''		var n3: int = PT.nudges + PT.start_nudges
		var PO := await _posts(0.0)
		posts_sd = PT.nudges + PT.start_nudges - n3   # RISER ADDENDUM: the POSTS walk-ins' own set-down count (the cloud saw 1 at the -x pillar's west face with ADD1's file too)
		var pk := []
		for k2 in PT.where:
			if String(k2).begins_with("NUDGE"):
				pk.append("%s x%d" % [k2, PT.where[k2]])
		if posts_sd > 0:
			print("ELEDGE68 POSTS set-downs %d (all set-downs so far: %s)" % [posts_sd, str(pk)])''')
rep('''	var posts_ok := true
	var pline := []''', '''	var posts_ok := true
	var posts_sd := 0
	var pline := []''')
rep('''	var sd: int = PT.nudges + PT.start_nudges - ends_sd - rear_sd''', '''	var sd: int = PT.nudges + PT.start_nudges - ends_sd - rear_sd - posts_sd''')
s = s.replace("\n", "\r\n")
open(out, "wb").write(s.encode("utf-8"))
print("wrote", out, hashlib.sha256(s.encode("utf-8")).hexdigest())
