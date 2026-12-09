"""ADD6 (EDGECAPS_V68 FULL ADDENDUM 6, Claude2 9 Dec 2026): patch the ADD5 probe_e2_68.gd (c38288ee, CRLF) with the E2HOLD monitor.
Fiction: a video game. Test code only. Usage: python -I patch_probe6.py <add5 probe> <out probe>
Every edit is an exact, single-occurrence text replacement on the LF text; the output is written CRLF like the input."""
import hashlib
import sys

src, dst = sys.argv[1], sys.argv[2]
raw = open(src, 'rb').read()
assert hashlib.sha256(raw).hexdigest().startswith('c38288ee'), 'not the ADD5 probe'
t = raw.decode('utf-8').replace('\r\n', '\n')


def rep(old, new, count=1):
    global t
    n = t.count(old)
    assert n == count, (n, old[:80])
    t = t.replace(old, new)


# ---- header ---------------------------------------------------------------------------------------------------------------------------------------
rep('## Lines: E2EDGE68 CRAFT ..., E2EDGE68 WALK ..., E2EDGE68 ROUTE ..., E2EDGE68 ROUTES ..., E2EDGE68 LOCK ..., E2EDGE68 SWEEP ..., E2EDGE68 JAMB34C ..., E2EDGE68 REFUSE ..., E2EDGE68: <verdict>',
    '''## E2HOLD (ADD6, Claude1 reviews 6252417135 + 6252419325: the PC's live-survival rows 34c/34d locked 1-3 walks that the same row with
##   survival off (34s) and every bare row walk freely; the E2 caps were ruled ON, the hold is its own V68 item, "live-survival walk hold").
##   A hold monitor (HoldMon below, one Node, runs after the game every physics tick; it reads, never writes) logs: every walk's start
##   (E2HOLD W <n> <phase> t <s since the CRAFT line> surv <survival clock> hp <health> deaths <n>), every stretch of ticks with a game hold
##   (the death camera node C1DeathCam (deathcam_v66: the body stands while it runs, 7 s), the game or the tree paused, the player inactive,
##   not on foot, a menu that stands the body (desert map, shop, requisition, squad, the Esc menu), the probe's move command cleared under it),
##   every hit and death of the player (health, last_damage), every survival blast (surv.gd's blast signal; distance to the body), and the
##   craft being moved or turned (a shove). Every LOCKED / ROUTE stop line gets a tag: the walk number, its time, and the holds seen during it.
##   Default on in desert mode (holdlog=on|off). E2HOLD lines: W, STRETCH, HURT, DEATH, BLAST, CRAFT, LOCKS, and the E2HOLD summary.
##   34p proof row (Claude1 6252419325): data/v68/edgecaps/vulture_v68.json moved aside by the row (aside_row.ps1): E2 caps off, the rest on;
##   WALK and the verdict FAIL as the switch-off red; read the tags: a hold that stops walks with the E2 caps gone is not the caps.
##   RED --redhold (desert): on the open bay floor, 8 directions; the player killed once through game.vitals.damage; 8 directions again
##   while the death camera runs; again after it. The monitor must name the hold (deathcam) on the dead walks; the row ends FAIL.
## Lines: E2EDGE68 CRAFT ..., E2EDGE68 WALK ..., E2EDGE68 ROUTE ..., E2EDGE68 ROUTES ..., E2EDGE68 LOCK ..., E2EDGE68 SWEEP ..., E2EDGE68 JAMB34C ..., E2EDGE68 REFUSE ..., E2HOLD ..., E2EDGE68: <verdict>''')

# ---- state ----------------------------------------------------------------------------------------------------------------------------------------
rep('var ab\nvar pl\n',
    'var ab\nvar pl\nvar hm = null          ## ADD6 E2HOLD: the hold monitor (HoldMon); null = off\nvar walk_no := 0       ## ADD6: walks started (_put)\nvar phase := "SETUP"   ## ADD6: ROUTES / LOCK / SWEEP / JAMB34C / RED\n')

# ---- _put: a walk starts ------------------------------------------------------------------------------------------------------------------------
rep('''	ab.set_aboard(pl, ab.inside(pl.global_position))   # the real aboard rule, before the first tick (else the shell shoves the body out)
	await _f(6)''',
    '''	ab.set_aboard(pl, ab.inside(pl.global_position))   # the real aboard rule, before the first tick (else the shell shoves the body out)
	walk_no += 1
	if hm != null:
		hm.new_walk(walk_no, phase)
	await _f(6)''')

# ---- _hold: W held -------------------------------------------------------------------------------------------------------------------------------
rep('''func _hold(dir_w: Vector3, n: int, crouch: bool) -> Vector3:
	for k in n:
		_head(dir_w)
		game.test_command = {"move": Vector2(0, -1), "lower": crouch}
		await physics_frame
	game.test_command = {"lower": crouch}
	return pl.global_position''',
    '''func _hold(dir_w: Vector3, n: int, crouch: bool) -> Vector3:
	if hm != null: hm.held = true
	for k in n:
		_head(dir_w)
		game.test_command = {"move": Vector2(0, -1), "lower": crouch}
		await physics_frame
	game.test_command = {"lower": crouch}
	if hm != null: hm.held = false
	return pl.global_position''')

# ---- _route: W held between waypoints -------------------------------------------------------------------------------------------------------------
rep('''		var got := false
		for k in lim:''', '''		var got := false
		if hm != null: hm.held = true
		for k in lim:''')
rep('''			if still > 30: break
		game.test_command = {"lower": crouch}''', '''			if still > 30: break
		game.test_command = {"lower": crouch}
		if hm != null: hm.held = false''')

# ---- _run: monitor start, phases, tags, 34p, --redhold, summary ---------------------------------------------------------------------------------
rep('''	pl = game.player
	game.qa_mode = true
''', '''	pl = game.player
	game.qa_mode = true
	var holdlog := mode == "desert"
	for a3 in OS.get_cmdline_user_args():
		if String(a3).begins_with("holdlog="):
			holdlog = String(a3).substr(8) == "on"
	if holdlog:
		hm = HoldMon.new()
		hm.setup(self, game, pl, craft)
		root.add_child(hm)
''')
rep('''	print("E2EDGE68 WALK: %d walk pieces''', '''	if not FileAccess.file_exists(FIX):
		print("E2HOLD 34p: %s is absent: the E2 caps are off (the proof row), edgecaps_v68 %s for the other craft; WALK and the verdict fail as the switch-off red, read the E2HOLD tags" % [FIX, "on" if on else "off"])
	print("E2EDGE68 WALK: %d walk pieces''')
rep('''		print("E2EDGE68 RED --redjamb: took %s off the walk body (expect JAMB34C CORNER > 0 -> FAIL)" % str(gone))
''', '''		print("E2EDGE68 RED --redjamb: took %s off the walk body (expect JAMB34C CORNER > 0 -> FAIL)" % str(gone))
	if "--redhold" in OS.get_cmdline_user_args():   # ADD6 red: a forced death; the monitor must name the hold
		await _redhold(on)
		return
''')
rep('''	# ROUTES
	var R := _routes()''', '''	# ROUTES
	phase = "ROUTES"
	var R := _routes()''')
rep('''(%d of 8 directions dead)" % ["crouched" if crouch else "standing", o.name, o.reached, o.legs, str((o.end as Vector3).snapped(Vector3.ONE * 0.01)), o.dead])''',
    '''(%d of 8 directions dead)%s" % ["crouched" if crouch else "standing", o.name, o.reached, o.legs, str((o.end as Vector3).snapped(Vector3.ONE * 0.01)), o.dead, _ht(int(o.dead))])''')
rep('''	# LOCK
	var walks := 0''', '''	# LOCK
	phase = "LOCK"
	var walks := 0''')
rep('''		if d >= 6: (locked if _in_zone(_l(e)) else lk_out).append("replay %s %.1f deg %s -> stop %s, %d of 8 dead" % [str(w[0]), float(w[1]), "crouched" if crouch else "standing", str(_l(e).snapped(Vector3.ONE * 0.01)), d])''',
    '''		if d >= 6: (locked if _in_zone(_l(e)) else lk_out).append("replay %s %.1f deg %s -> stop %s, %d of 8 dead%s" % [str(w[0]), float(w[1]), "crouched" if crouch else "standing", str(_l(e).snapped(Vector3.ONE * 0.01)), d, _ht(d)])''')
rep('''			if d >= 6: (locked if _in_zone(_l(e)) else lk_out).append("walk-in from %.0f deg %s -> stop %s, %d of 8 dead" % [k8 * 45.0, "crouched" if crouch else "standing", str(_l(e).snapped(Vector3.ONE * 0.01)), d])''',
    '''			if d >= 6: (locked if _in_zone(_l(e)) else lk_out).append("walk-in from %.0f deg %s -> stop %s, %d of 8 dead%s" % [k8 * 45.0, "crouched" if crouch else "standing", str(_l(e).snapped(Vector3.ONE * 0.01)), d, _ht(d)])''')
rep('''	# SWEEP (e2b)
	var sw_mode''', '''	# SWEEP (e2b)
	phase = "SWEEP"
	var sw_mode''')
rep('''							var ln := "sweep %s %.1f deg %s -> stop %s, %d of 8 dead" % [str(st), hd, "crouched" if crouch else "standing", str(le.snapped(Vector3.ONE * 0.01)), d]''',
    '''							var ln := "sweep %s %.1f deg %s -> stop %s, %d of 8 dead%s" % [str(st), hd, "crouched" if crouch else "standing", str(le.snapped(Vector3.ONE * 0.01)), d, _ht(d)]''')
rep('''						var ln2 := "sweep e2c %s %.1f deg %s -> stop %s, %d of 8 dead" % [str(jb[0]), float(hd2), "crouched" if crouch else "standing", str(le2.snapped(Vector3.ONE * 0.01)), d2]''',
    '''						var ln2 := "sweep e2c %s %.1f deg %s -> stop %s, %d of 8 dead%s" % [str(jb[0]), float(hd2), "crouched" if crouch else "standing", str(le2.snapped(Vector3.ONE * 0.01)), d2, _ht(d2)]''')
rep('''	# JAMB34C (ADD5)
	var jb: Dictionary''', '''	# JAMB34C (ADD5)
	phase = "JAMB34C"
	var jb: Dictionary''')
rep('''	var refuse_s := "skipped (switch off)"
	if on:''', '''	var refuse_s := "skipped (switch off)"
	if on and not (F is Dictionary):
		refuse_s = "skipped (%s absent: the 34p proof row)" % FIX
	elif on:''')
rep('''	var sd: int = U.nudges - n0
	var pass_all''', '''	var sd: int = U.nudges - n0
	if hm != null:
		hm.summary()
	var pass_all''')

rep('''"ok" if refuse_ok and on else ("-" if not on else "FAIL"), sd,''',
    '''("skipped (no file)" if on and not (F is Dictionary) else ("ok" if refuse_ok and on else ("-" if not on else "FAIL"))), sd,''')

# ---- JAMB34C tags ---------------------------------------------------------------------------------------------------------------------------------
rep('''				print("E2EDGE68 JAMB34C LOCKED pose %s %s, %d of 8 dead" % [str(pz), "crouched" if crouch else "standing", dp])''',
    '''				print("E2EDGE68 JAMB34C LOCKED pose %s %s, %d of 8 dead%s" % [str(pz), "crouched" if crouch else "standing", dp, _ht(dp)])''')
rep('''		(o.lines as Array).append("LOCKED %s -> stop %s, %d of 8 dead" % [what, str(le.snapped(Vector3.ONE * 0.01)), d])''',
    '''		(o.lines as Array).append("LOCKED %s -> stop %s, %d of 8 dead%s" % [what, str(le.snapped(Vector3.ONE * 0.01)), d, _ht(d)])''')

# ---- new functions + the monitor class (appended) ------------------------------------------------------------------------------------------------
t = t.rstrip('\n') + '\n' + open(sys.argv[0].replace('patch_probe6.py', 'holdmon6.gd.txt'), encoding='utf-8').read().rstrip('\n') + '\n'

open(dst, 'wb').write(t.replace('\n', '\r\n').encode('utf-8'))
print(dst, hashlib.sha256(open(dst, 'rb').read()).hexdigest())
