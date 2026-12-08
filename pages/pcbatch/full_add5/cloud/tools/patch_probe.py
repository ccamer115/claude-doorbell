"""ADD5: patch FULL's probe_e2_68.gd (be40ef36, CRLF) -> JAMB34C check. python3 -I patch_probe.py <in> <out>"""
import sys
src = open(sys.argv[1], newline='').read()
assert '\r\n' in src
s = src.replace('\r\n', '\n')
def rep(a, b, n=1):
    global s
    assert s.count(a) == n, (a[:80], s.count(a))
    s = s.replace(a, b)

# 1. header
rep("""## PASS (switch on): WALK 108, ROUTES 23 of 23 both heights, LOCK 0, SWEEP 0 (in the 4 verdict zones), REFUSE ok, set-downs 0.
""", """##   JAMB34C (ADD5, Claude1 review 6250802676: the PC's desert row 34c, real game, switch on, locked a crouched body 8 of 8 dead at
##           (-0.37, 5.2, -11.95) after the cockpit aimed walk from (0, 5.2, -12.6) at 120 deg). That spot is the corner of the -x cockpit-side
##           door jamb cylinder and the deck shelf's thin inner edge (a 5 cm plate at 5.97-6.02 m: a crouched body's shoulder line, where its
##           top sphere starts). The cloud's walk stops in the same corner (1 cm off) but steps out of it (0-2 of 8 dead at 48 craft headings),
##           so the gate the cloud can measure is the corner itself. ADD5's vulture_v68.json rounds both deck shelves' inner edges with true
##           cylinders (e2_deck_shelf_edge, r 0.04 like the jamb caps, so the shelf edge meets the jamb cylinders with no step) and a body can
##           no longer rest there. Walks (all crouched): the PC's walk replayed (8-direction probe in full); the lock pose itself (and its +x
##           mirror), crouched and standing, when a body fits there; a sweep round it in 7.5 deg steps (90..150 deg from the PC's start and
##           3 more starts round it; the +x jamb mirrored); walk-ins to the pose from 1 m in 8 directions. LOCKED (6+ of 8 dead) and CORNER
##           (a walk that ends within 3 cm, flat, of the lock pose or its mirror, on the cockpit floor) both fail the row. lite (desert): the
##           first 2 starts of the sweep.
## PASS (switch on): WALK 110, ROUTES 23 of 23 both heights, LOCK 0, SWEEP 0 (in the 4 verdict zones), JAMB34C LOCKED 0 CORNER 0, REFUSE ok, set-downs 0.
""")
rep("""## Lines: E2EDGE68 CRAFT ..., E2EDGE68 WALK ..., E2EDGE68 ROUTE ..., E2EDGE68 ROUTES ..., E2EDGE68 LOCK ..., E2EDGE68 SWEEP ..., E2EDGE68 REFUSE ..., E2EDGE68: <verdict>""",
"""## ADD5 reds: user arg --redjamb (switch on) takes the 2 deck shelf edge cylinders off the walk body after the WALK line, which is FULL's file at that
## corner: JAMB34C CORNER > 0 -> FAIL (cloud, 25 of 85 walks at heading 0); the PC's 34c on FULL's file: LOCKED 1. FULL's file itself gives the same.
## Lines: E2EDGE68 CRAFT ..., E2EDGE68 WALK ..., E2EDGE68 ROUTE ..., E2EDGE68 ROUTES ..., E2EDGE68 LOCK ..., E2EDGE68 SWEEP ..., E2EDGE68 JAMB34C ..., E2EDGE68 REFUSE ..., E2EDGE68: <verdict>""")
# 1b. red arg (after the WALK line, before ROUTES)
rep("""	# ROUTES
	var R := _routes()""", """	if "--redjamb" in OS.get_cmdline_user_args():   # ADD5 red: the deck shelf edge cylinders taken off the walk body (= FULL's file at the jamb corner)
		var gone := []
		for c in ab.walk_body.get_children():
			if String(c.name).begins_with("EdgeCapV68_e2_deck_shelf_edge"):
				gone.append(String(c.name))
				ab.walk_body.remove_child(c)
				c.free()
		print("E2EDGE68 RED --redjamb: took %s off the walk body (expect JAMB34C CORNER > 0 -> FAIL)" % str(gone))
	# ROUTES
	var R := _routes()""")
# 2. constants
rep("""const LOCK_POSE := Vector3(1.05, 4.46, -10.67)
""", """const LOCK_POSE := Vector3(1.05, 4.46, -10.67)
const P34C_START := Vector3(0.0, 5.2, -12.6)   ## ADD5: the PC 34c walk (crouched, 120 deg) and where it locked (8 of 8 dead)
const P34C_HD := 120.0
const P34C_POSE := Vector3(-0.368, 5.2, -11.945)
const P34C_NEAR := 0.03   ## CORNER: a stop this close (flat) to the pose or its mirror, on the cockpit floor
""")
# 3. call before REFUSE
rep("""	# REFUSE
	var refuse_ok := true""", """	# JAMB34C (ADD5)
	var jb: Dictionary = await _jamb34c(sw_mode)
	# REFUSE
	var refuse_ok := true""")
# 4. verdict
rep("""and locked.is_empty() and sw_locked.is_empty() and refuse_ok and sd == 0""", """and locked.is_empty() and sw_locked.is_empty() and bool(jb.ok) and refuse_ok and sd == 0""")
rep("""SWEEP %d of %d walks (outside the verdict zones: LOCK %d, SWEEP %d), REFUSE %s""", """SWEEP %d of %d walks (outside the verdict zones: LOCK %d, SWEEP %d), JAMB34C LOCKED %d CORNER %d of %d walks, REFUSE %s""")
rep("""		locked.size(), walks, sw_locked.size(), sw_walks, lk_out.size(), sw_out.size(), "ok" if""", """		locked.size(), walks, sw_locked.size(), sw_walks, lk_out.size(), sw_out.size(), int(jb.locked), int(jb.corner), int(jb.walks), "ok" if""")
# 5. the function, appended
s = s.rstrip('\n') + '\n' + '''

## ADD5 JAMB34C (see the header): returns {ok, locked, corner, walks}; prints a line per LOCKED / CORNER walk and the summary line.
func _jamb34c(sw_mode: String) -> Dictionary:
	var o := {"ok": true, "locked": 0, "corner": 0, "walks": 0, "hist": {}, "lines": []}
	if sw_mode == "off":
		print("E2EDGE68 JAMB34C: skipped (sweep=off)")
		return o
	# the PC's walk, 8-direction probe in full
	await _put(_floor_w(P34C_START), true)
	var a0 := deg_to_rad(P34C_HD)
	var e0: Vector3 = await _hold(craft.global_basis * Vector3(cos(a0), 0, sin(a0)), 90, true)
	var d0 := await _dead8(e0, true)
	_j_note(o, "replay %s %.1f deg crouched" % [str(P34C_START), P34C_HD], e0, d0)
	var rep_s := "replay %s %.1f deg crouched -> stop %s, %d of 8 dead" % [str(P34C_START), P34C_HD, str(_l(e0).snapped(Vector3.ONE * 0.01)), d0]
	# the pose itself and its mirror, when a body fits there (with the shelf edge cylinders a crouched body does not: they fill the corner)
	var pose_s := []
	for side in [1.0, -1.0]:
		var pz := Vector3(P34C_POSE.x * side, P34C_POSE.y, P34C_POSE.z)
		for crouch in [true, false]:
			var fw := _floor_w(pz)
			if absf(_l(fw).y - pz.y) > 0.1 or not _clear(fw, crouch):
				pose_s.append("%s %s: no room (not tested)" % ["-x" if side > 0.0 else "+x", "crouched" if crouch else "standing"])
				continue
			var dp := await _dead8(fw, crouch)
			o.walks = int(o.walks) + 1
			o.hist[dp] = int(o.hist.get(dp, 0)) + 1
			pose_s.append("%s %s: %d of 8 dead" % ["-x" if side > 0.0 else "+x", "crouched" if crouch else "standing", dp])
			if dp >= 6:
				o.locked = int(o.locked) + 1
				print("E2EDGE68 JAMB34C LOCKED pose %s %s, %d of 8 dead" % [str(pz), "crouched" if crouch else "standing", dp])
	# the crouched sweep round it, 7.5 deg steps; the +x jamb mirrored (x -> -x, heading -> 180 - heading)
	var starts := [P34C_START, Vector3(0.0, 5.2, -12.9), Vector3(0.2, 5.2, -12.45), Vector3(-0.1, 5.2, -12.3)]
	if sw_mode != "full":
		starts = starts.slice(0, 2)
	var n_sw := 0
	for side in [1.0, -1.0]:
		for st0 in starts:
			var st := Vector3(st0.x * side, st0.y, st0.z)
			var fw2 := _floor_w(st)
			if absf(_l(fw2).y - st.y) > 0.3 or not _clear(fw2, true):
				print("E2EDGE68 JAMB34C sweep start %s crouched: not clear (skipped)" % str(st))
				continue
			for k in 9:
				var hd := 90.0 + 7.5 * k
				if side < 0.0:
					hd = 180.0 - hd
				await _put(fw2, true)
				var an := deg_to_rad(hd)
				var e: Vector3 = await _hold(craft.global_basis * Vector3(cos(an), 0, sin(an)), 90, true)
				var d := await _dead8_fast(e, true)
				n_sw += 1
				_j_note(o, "sweep %s %.1f deg crouched" % [str(st), hd], e, d)
	# walk-ins to the pose (and its mirror) from 1 m in 8 directions, crouched, 2.5 s
	var n_in := 0
	for side in [1.0, -1.0]:
		var pz2 := Vector3(P34C_POSE.x * side, P34C_POSE.y, P34C_POSE.z)
		for k8 in 8:
			var dir := Vector3(cos(deg_to_rad(k8 * 45.0)), 0, sin(deg_to_rad(k8 * 45.0)))
			var fw3 := _floor_w(pz2 + dir * 1.0)
			if absf(_l(fw3).y - pz2.y) > 0.3 or not _clear(fw3, true):
				continue
			await _put(fw3, true)
			var e3: Vector3 = await _hold(craft.global_basis * (-dir), 150, true)
			var d3 := await _dead8_fast(e3, true)
			n_in += 1
			_j_note(o, "walk-in to %s from %.0f deg crouched" % [str(pz2), k8 * 45.0], e3, d3)
	o.ok = int(o.locked) == 0 and int(o.corner) == 0
	for ln in o.lines:
		print("E2EDGE68 JAMB34C " + String(ln))
	print("E2EDGE68 JAMB34C: %s; pose %s; sweep %d walks crouched (90..150 deg in 7.5 deg steps, %d starts, the +x jamb mirrored), walk-ins %d; LOCKED %d, CORNER %d (stops within %.0f cm of %s or its mirror); dead-count histogram %s -> %s" % [
		rep_s, ", ".join(pose_s), n_sw, starts.size(), n_in, int(o.locked), int(o.corner), P34C_NEAR * 100.0, str(P34C_POSE), JSON.stringify(o.hist), "PASS" if bool(o.ok) else "FAIL"])
	return o


func _j_note(o: Dictionary, what: String, e: Vector3, d: int) -> void:
	o.walks = int(o.walks) + 1
	o.hist[d] = int(o.hist.get(d, 0)) + 1
	var le := _l(e)
	var cn := absf(le.y - P34C_POSE.y) < 0.1 and Vector2(absf(le.x) - absf(P34C_POSE.x), le.z - P34C_POSE.z).length() < P34C_NEAR
	if d >= 6:
		o.locked = int(o.locked) + 1
		(o.lines as Array).append("LOCKED %s -> stop %s, %d of 8 dead" % [what, str(le.snapped(Vector3.ONE * 0.01)), d])
	if cn:
		o.corner = int(o.corner) + 1
		(o.lines as Array).append("CORNER %s -> stop %s, %d of 8 dead (the jamb / deck shelf corner)" % [what, str(le.snapped(Vector3.ONE * 0.001)), d])
'''
open(sys.argv[2], 'w', newline='').write(s.replace('\n', '\r\n'))
print("ok")
