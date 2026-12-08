p="probe_add1.gd"; s=open("probe_ship.gd").read()
def rep(a,b,count=1):
    global s
    assert s.count(a)==count,(a[:80],s.count(a)); s=s.replace(a,b)
rep("""## after toewedge_v66's line): one walk-only body EdgeCapV68Walk (layer 512, mask 0) under the vehicle, excepted from it, with 31 shapes: a skirt per
## track unit (its plan footprint below 1.55 m clipped to the outer 0.14 m, outer face on the unit's outermost plane, <= 6 mm proud, sand to 0.40 m),
## fills in the 0.47 m gaps between units of a run (narrower than the 0.70 m body), the bay strut's foot fill, true cylinders (the strut's edge and
## the -x hull wall's inner rear upright edge r 0.04; the hull side pieces' low rear inner edges r 0.02), and (v3) a block at each of the 8 open track
## ends filling the 0.26 m recess under the upper cover's overhang, a head-height bridge in each middle recess, and a panel 2.5 cm proud of each
## lowered ramp plate's side. Each entry needs its collider pieces (boxes, 5 mm) found exactly once, else it is refused.
""","""## after toewedge_v66's line): one walk-only body EdgeCapV68Walk (layer 512, mask 0) under the vehicle, excepted from it, with 47 shapes: a skirt per
## track unit (its plan footprint below 1.55 m clipped to the outer 0.14 m, outer face on the unit's outermost plane, <= 6 mm proud, sand to 0.40 m),
## fills in the 0.47 m gaps between units of a run (narrower than the 0.70 m body), the bay strut's foot fill, true cylinders (the strut's edge and
## the -x hull wall's inner rear upright edge r 0.04), and (v3) a block at each of the 8 open track ends filling the 0.26 m recess under the upper
## cover's overhang, a head-height bridge in each middle recess, and a panel 2.5 cm proud of each lowered ramp plate's side. Each entry needs its
## collider pieces (boxes, 5 mm) found exactly once, else it is refused.
## FULL ADDENDUM 1 (8 Dec, Claude1 15:28Z): the two aft jamb collider pieces (COLLISION_AftJamb*Combined) reached 1.66 m at their rear inner corner,
## 0.63 m below the drawn plate underside (2.30 m) behind the rear track ends: standing bodies were pushed head-first under them (set-downs) and locked
## at their low edge (that edge had the r 0.02 cylinders SideEdge4/3). The loader now swaps both pieces for copies clipped at y 2.30 ("replace";
## same node, the vehicle's own layer 4) and the SideEdge cylinders are gone. The drawn rear pillars (with their 3 cm back plates) and the posts, which
## have no collider in the model, get walk-only convex copies on the drawn faces; each pillar and plate goes down to the sand (the slot under the pillar's
## foot, 0.99 m, is lower than a crouched body) with true cylinders r 0.05 on the pillar's 4 bevelled upright edges and the plate's 2 square ends, and each post's collider starts at
## 1.30, 0.19 m below the drawn post (a standing head met the drawn 1.49 m edge at ride -0.15; a crouched body still passes under). The hull walls'
## outer rear upright edges, now reachable under the plate, get true cylinders r 0.04: 47 shapes + 2 pieces swapped.
""")
rep("""##   CAPS    on: EdgeCapV68Walk under the vehicle with every cap of the file (31), none refused, the toe wedge built (1); off: no EdgeCapV68Walk
""","""##   CAPS    on: EdgeCapV68Walk under the vehicle with every cap of the file (47), every "replace" of the file done (2), none refused, the toe wedge
##           built (1); off: no EdgeCapV68Walk
##   JAMB    (ADD1) the two aft jamb pieces (found by their boxes before the loader ran): lowest point 2.30 m (1 mm) on; off they stay at 1.66 / 1.67
##   POSTS   (ADD1, ground 0) standing bodies walk at each drawn rear pillar and post from 1.8 m in 16 directions (crouched too at the pillars; a
##           crouched body passes under a post, bottom 1.49 m); a body whose capsule axis gets within 0.40 m of the drawn shape (plan outline, bottom up) touched it, within
##           0.30 m went into it. PASS: each of the 4 touched at least once, none went in. Off: bodies walk into them
""")
rep("""##   ROUTES  (ground 0)""","""##   REAR    (ADD1) walk-ins (as WALKIN) at every spot a body fits on a 0.3 m grid round both rear corners (|x| 6.0..9.6, z -14.4..-11.4),
##           standing and crouched, at each ride height: under the clipped jambs, round the pillars and posts, behind the rear track ends
##   ROUTES  (ground 0)""")
rep("""##   UNSTICK fps/v61/veh/unstick.gd set-downs during all of it: 0
## PASS (switch on): HOOK present, CAPS 31 of 31, REFUSE ok, WALKIN and ENDS 0 LOCKED at each ground, ROUTES 0 LOCKED, set-downs 0 (outside ENDS).
""","""##   UNSTICK fps/v61/veh/unstick.gd set-downs during all of it: 0 (ADD1: the ENDS and REAR walk-ins count too; v3 printed ENDS set-downs as a finding)
## PASS (switch on): HOOK present, CAPS 47 of 47 + 2 swapped, REFUSE ok, JAMB 2.30, POSTS ok, WALKIN, ENDS and REAR 0 LOCKED at each ground,
## ROUTES 0 LOCKED, set-downs 0 (everywhere).
""")
rep("""const LIFT := 0.08
""","""const LIFT := 0.08
const JAMBS := [[[-8.628, 1.659, -12.956], [-6.603, 7.868, -3.331]], [[6.636, 1.668, -13.012], [8.66, 7.843, -3.367]]]   # ADD1: the aft jamb pieces, glTF frame
## ADD1 POSTS: the drawn rear pillars and posts: name, plan box x0 x1 z0 z1, bottom y, plan outline (x, z pairs) (model frame; M313_Elephant_R5d.glb:
## the pillar is a box with 5 cm chamfered upright edges; its 3 cm back plate, y 1.59..2.79, is left out)
const DRAWN := [["pillar -x", -6.85, -6.08, -13.50, -12.80, 0.99, [-6.80, -12.80, -6.13, -12.80, -6.08, -12.85, -6.08, -13.45, -6.13, -13.50, -6.80, -13.50, -6.85, -13.45, -6.85, -12.85]],
	["pillar +x", 6.08, 6.85, -13.50, -12.80, 0.99, [6.80, -12.80, 6.13, -12.80, 6.08, -12.85, 6.08, -13.45, 6.13, -13.50, 6.80, -13.50, 6.85, -13.45, 6.85, -12.85]],
	["post -x", -6.25, -6.16, -12.29, -12.11, 1.49, [-6.25, -12.29, -6.16, -12.29, -6.16, -12.11, -6.25, -12.11]],
	["post +x", 6.16, 6.25, -12.29, -12.11, 1.49, [6.16, -12.29, 6.25, -12.29, 6.25, -12.11, 6.16, -12.11]]]
""")
rep("""## a stand-in Elephant at `at`, turned PI""", open("probe_newfuncs.gd").read() + """## a stand-in Elephant at `at`, turned PI""")
rep("""	var file_caps := 0
	for e in entries:
		file_caps += (e.get("caps", []) as Array).size()
""","""	var file_caps := 0
	var file_rep := 0
	for e in entries:
		file_caps += (e.get("caps", []) as Array).size()
		if e.get("replace") is Dictionary:
			file_rep += 1
""")
rep("""	var r0 := EC.refused.size()
	var nt: int = TW.build(v)
	var nc: int = EC.vehicle_caps(v)
""","""	var r0 := EC.refused.size()
	var cb0 := _col_boxes(v)   # ADD1: the pieces as built (the jambs are found by these boxes)
	var rep0: int = EC.vehicle_replaced
	var nt: int = TW.build(v)
	var nc: int = EC.vehicle_caps(v)
	var nrep: int = EC.vehicle_replaced - rep0
""")
rep("""		caps_ok = nc == file_caps and file_caps > 0 and wb != null""","""		caps_ok = nc == file_caps and file_caps > 0 and nrep == file_rep and wb != null""")
rep("""edgecaps vehicle_caps added %d of the file's %d (EdgeCapV68Walk %s), refused %s,""","""edgecaps vehicle_caps added %d of the file's %d (EdgeCapV68Walk %s), swapped %d of the file's %d, refused %s,""")
rep("""		str(EC.refused.slice(r0)), "on" if on else "off", "PASS" if caps_ok""","""		nrep, file_rep, str(EC.refused.slice(r0)), "on" if on else "off", "PASS" if caps_ok""")
rep("""	# REFUSE (on): a 2nd stand-in""","""	# JAMB (ADD1): the aft jamb pieces' lowest points
	var jl := _jamb_low(v, cb0)
	var jamb_ok: bool = absf(float(jl[0]) - 2.30) <= 0.001 and absf(float(jl[1]) - 2.30) <= 0.001
	print("ELEDGE68 JAMB: aft jamb pieces' lowest point -x %.3f m, +x %.3f m (drawn plate underside 2.30) -> %s" % [jl[0], jl[1], "PASS" if jamb_ok else "FAIL"])
	# REFUSE (on): a 2nd stand-in""")
rep("""			el_total += (EW.locked as Array).size()
			el_line.append("%+.2f: %d" % [g, (EW.locked as Array).size()])
""","""			el_total += (EW.locked as Array).size()
			el_line.append("%+.2f: %d" % [g, (EW.locked as Array).size()])
""" + open("probe_rear.gd").read())
rep("""	var ends_sd := 0       # unstick set-downs during ENDS (printed as a finding)
""","""	var ends_sd := 0       # unstick set-downs during ENDS (ADD1: in the verdict)
	var rear_sd := 0       # ADD1: unstick set-downs during REAR
	var rl_total := 0      # ADD1: REAR locks
	var rr_line := []
""")
rep("""				("(a finding, not in the verdict; all set-downs so far: %s)" % str(nk)) if ens > 0 else ""])""","""				("(all set-downs so far: %s)" % str(nk)) if ens > 0 else ""])""")
rep("""	var rl := 0
	var rstop := 0
""", open("probe_posts.gd").read() + """	var rl := 0
	var rstop := 0
""")
rep("""	var sd: int = PT.nudges + PT.start_nudges - ends_sd
""","""	var sd: int = PT.nudges + PT.start_nudges - ends_sd - rear_sd
""")
rep("""	var walk_ok := wl_total == 0 and wl_line.size() > 0 and el_total == 0
	var pass_ok := on and hook_ok and caps_ok and refuse.begins_with("ok") and walk_ok and rl == 0 and sd == 0
""","""	var walk_ok := wl_total == 0 and wl_line.size() > 0 and el_total == 0 and rl_total == 0 and rr_line.size() > 0
	var pass_ok := on and hook_ok and caps_ok and refuse.begins_with("ok") and jamb_ok and posts_ok and walk_ok and rl == 0 and sd == 0 and ends_sd == 0 and rear_sd == 0
""")
rep("""	print("ELEDGE68: %s (edgecaps_v68 %s, mode bare) HOOK %s, CAPS %d/%d, REFUSE %s, WALKIN LOCKED %s, ENDS LOCKED %s, ROUTES %s (LOCKED %d, stopped on drawn geometry %d), unstick set-downs %d (track-end walk-ins: %d, a finding); %.0f s" % [
		"PASS" if pass_ok else "FAIL", "on" if on else "off", hook, nc, file_caps, refuse.split(":")[0], ", ".join(PackedStringArray(wl_line)),
		", ".join(PackedStringArray(el_line)) if el_line.size() > 0 else "not run", ", ".join(PackedStringArray(rline)), rl, rstop, sd, ends_sd, (Time.get_ticks_msec() - t0) / 1000.0])""","""	print("ELEDGE68: %s (edgecaps_v68 %s, mode bare, FULL ADDENDUM 1) HOOK %s, CAPS %d/%d + swapped %d/%d, REFUSE %s, JAMB %.3f / %.3f, POSTS %s, WALKIN LOCKED %s, ENDS LOCKED %s, REAR LOCKED %s, ROUTES %s (LOCKED %d, stopped on drawn geometry %d), unstick set-downs %d (+ track-end walk-ins %d, rear-corner walk-ins %d); %.0f s" % [
		"PASS" if pass_ok else "FAIL", "on" if on else "off", hook, nc, file_caps, nrep, file_rep, refuse.split(":")[0], jl[0], jl[1], "ok" if posts_ok else "FAIL (%s)" % ", ".join(PackedStringArray(pline)),
		", ".join(PackedStringArray(wl_line)), ", ".join(PackedStringArray(el_line)) if el_line.size() > 0 else "not run", ", ".join(PackedStringArray(rr_line)) if rr_line.size() > 0 else "not run",
		", ".join(PackedStringArray(rline)), rl, rstop, sd, ends_sd, rear_sd, (Time.get_ticks_msec() - t0) / 1000.0])""")
open(p,"w").write(s)
print("ok")
