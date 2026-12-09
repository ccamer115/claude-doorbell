import sys
src, out = sys.argv[1], sys.argv[2]
s = open(src).read()
def rep(a, b, n=1):
    global s
    assert s.count(a) >= 1, a[:80]
    s = s.replace(a, b, n)
rep('''## BLASTCOVER_V68 probe (Claude2, 9 Dec 2026). Fiction: a video game. Test code only.''','''## BLASTCOVER_V68 probe (Claude2, 9 Dec 2026). Fiction: a video game. Test code only.
## ADD1 (Claude1 04:32Z GO): a walk-only piece (layer 512: WalkFloorV66, walk walls, caps) is never a hull; the E2's shell counts only in shellopen_v68's
## drawn form (rows set REACH_SHELLOPEN_V68=on; in bare mode the probe cuts the stand-in's shell open itself with shellopen.ramp(), as the parked
## craft's ramp is down and its walk list has the ramp down; the desert craft's own aboard.gd hook does it in the game). New:
##   - every BLOCKED arm must be blocked by drawn hull: a blocking ray that met a walk-only piece fails the arm (WALK-ONLY HULL n in the verdict);
##   - pit_front's blast moved out of the nose's solid (it sat 2.3 m inside part 9) to (0, 6.0, -19.6);
##   - under_bay_l/_r, under_pit: the two PC 34e_bc bombs' shape (a bomb on the ground 6-8 m to the side, 3.6-4.7 m under the deck);
##   - red REACH_BLASTCOVER_CONTROL=walkfloor (the pre-ADD1 rule): the under arms are blocked by WalkFloorV66 -> FAIL;
##   - REPLAY34E lines (report only): the two PC 34e_bc bombs asked again (desert: same world points; bare: same craft-frame points).''')
rep('''		["pit_front", Vector3(0, 5.2, -12.6), Vector3(0, 6.0, -16.4), "blocked", "cockpit, blast outside the nose"],''','''		["pit_front", Vector3(0, 5.2, -12.6), Vector3(0, 6.0, -19.6), "blocked", "cockpit, blast outside the nose (ADD1: was (0, 6.0, -16.4), inside the nose's solid)"],''')
rep('''		["near_miss", Vector3(0, 0.0, 14.0),''','''		["under_bay_l", Vector3(0, 4.0, -7.0), Vector3(6.5, 0.45, -7.0), "blocked", "bay, bomb on the ground 6.5 m to the left, 3.6 m under the deck (PC 34e_bc bomb 1's shape, 8.4 m out there; 6.5 m keeps it in the probe's 8 m radius)"],
		["under_bay_r", Vector3(0, 4.0, -7.0), Vector3(-6.5, 0.45, -7.0), "blocked", "bay, bomb on the ground 6.5 m to the right, 3.6 m under the deck"],
		["under_pit", Vector3(0, 5.2, -12.6), Vector3(5.0, 0.47, -12.6), "blocked", "cockpit, bomb on the ground 5 m to the side, 4.7 m under the floor (PC bomb 2's shape, 6.15 m out there)"],
		["near_miss", Vector3(0, 0.0, 14.0),''')
rep('''		["doorway_wall", Vector3(0, 3.4, -1.3), Vector3(2.6, 3.7, 1.5), "blocked", "doorway, blast behind side wall: blocked by drawn wall (the ramp's side wall, walk wall x 1.6, y 3.8-5.6; SHELLOPEN addendum: a pass line, was INFO)"],''','''		["doorway_wall", Vector3(0, 3.4, -1.3), Vector3(2.6, 3.7, 1.5), "hurt", "doorway, blast behind the side wall at the ramp's edge (ADD1: the drawn side wall starts 0.4 m over the ramp top here, y 3.84; the capsule's low point at y 3.75 sees the blast under it. Geometry decides (Claude1 01:59Z): hurt. Before ADD1 the walk-only wall counted)"],''')
rep('''		var hull_seen := ""
		var hull_parts := []''','''		var hull_seen := ""
		var hull_parts := []
		var walk_hits := 0''')
rep('''			if asked and bool(BC.last.get("blocked", false)) and (BC.last.get("hull", []) as Array).size() > 0:
				hull_seen = str((BC.last.hull as Array)[0])''','''			if asked and bool(BC.last.get("blocked", false)) and (BC.last.get("hull", []) as Array).size() > 0:
				hull_seen = str((BC.last.hull as Array)[0])
				for hn in (BC.last.hull as Array):
					if str(hn).contains("WalkFloorV66"):
						walk_hits += 1
						hull_seen = str(hn)''')
rep('''			if String(arm[3]) == "blocked":
				ok = now <= 0.0''','''			if String(arm[3]) == "blocked":
				ok = now <= 0.0 and walk_hits == 0   # ADD1: blocked by drawn hull only''')
rep('''		if String(arm[3]) == "blocked":
			n_blk += 1''','''		n_walk += walk_hits
		if String(arm[3]) == "blocked":
			n_blk += 1''')
rep('''	var asked0 := int(BC.stats.asked)''','''	var asked0 := int(BC.stats.asked)
	var n_walk := 0''')
rep('''	var pass_ok: bool = on and int(hk[0]) == 4 and n_blk_ok == n_blk and n_hurt_ok == n_hurt and n_blk > 0 and n_hurt > 0''','''	var pass_ok: bool = on and int(hk[0]) == 4 and n_blk_ok == n_blk and n_hurt_ok == n_hurt and n_blk > 0 and n_hurt > 0 and n_walk == 0''')
rep('''HOOKS %d/4, CLOSED HULL blocked %d/%d, OPENINGS + NEAR MISS hurt as before %d/%d%s; %.1f s" % [
		"PASS" if pass_ok else "FAIL", "on" if on else "off", mode, (", control " + ctl) if ctl != "" else "", int(hk[0]), n_blk_ok, n_blk, n_hurt_ok, n_hurt,''','''HOOKS %d/4, CLOSED HULL blocked %d/%d, OPENINGS + NEAR MISS hurt as before %d/%d, WALK-ONLY HULL %d (bar 0)%s; %.1f s" % [
		"PASS" if pass_ok else "FAIL", "on" if on else "off", mode, (", control " + ctl) if ctl != "" else "", int(hk[0]), n_blk_ok, n_blk, n_hurt_ok, n_hurt, n_walk,''')
rep('''	_setup_paths()
	var gr: float = float(FF._pdef().get("radius_m", 5.0))''','''	_setup_paths()
	var so_txt := "shellopen_v68 not in this tree"
	if ResourceLoader.exists("res://fps/v68/shellopen/shellopen.gd"):   # ADD1: the E2 shell counts as hull only in shellopen_v68's drawn form
		var SO = load("res://fps/v68/shellopen/shellopen.gd")
		if mode != "desert" and SO.on():
			SO.ramp(craft, true, null)   # bare: the stand-in's walk list has the ramp down, so the shell is cut as the parked craft's would be
			for k in 3:
				await physics_frame   # shellopen switches the shapes deferred: let the physics server take them before the arms
		so_txt = "shellopen_v68 %s, state %s, shell cut open %s" % ["on" if SO.on() else "off", "built" if (craft as Object).get_meta("shellopen_v68", null) is Dictionary else "none", str(SO.is_open(craft))]
	print("BLASTCOVER68 SHELL %s" % so_txt)
	var gr: float = float(FF._pdef().get("radius_m", 5.0))''')

# ADD1: the two PC 34e_bc bombs (Claude1 04:29Z) asked again (REPLAY34E, report only, not in the verdict)
rep('''const R := 8.0''','''## ADD1 REPLAY34E: the two Dragonfly bombs that PC row 34e_bc logged as BLOCKED by vulture/WalkFloorV66 (Claude1 04:29Z), [bomb, body] in world
## metres, and the parked Vulture's place in that desert game (34d log: E2EDGE68 CRAFT vulture at (120.0, 45.71, -55.0), yaw 270.0). Desert: asked at the
## same world points (the craft must be parked there again: the line prints where it is now). Bare: the same points in the craft's frame, on the stand-in.
const REPLAY34E := [[Vector3(122.51, 46.15, -63.41), Vector3(130.93, 49.71, -57.74)], [Vector3(135.77, 46.15, -59.68), Vector3(131.28, 50.88, -55.47)]]
const PC34_ORIGIN := Vector3(120.0, 45.71, -55.0)
const PC34_YAW := 270.0
const R := 8.0''')
rep('''	var pass_ok: bool = on and int(hk[0]) == 4''','''	var pc_xf := Transform3D(Basis(Vector3.UP, deg_to_rad(PC34_YAW)), PC34_ORIGIN)
	var pl3: Node3D = game.player
	for rp in REPLAY34E:
		var bomb_w: Vector3 = rp[0]
		var body_w: Vector3 = rp[1]
		if mode != "desert":
			bomb_w = xf * (pc_xf.affine_inverse() * bomb_w)
			body_w = xf * (pc_xf.affine_inverse() * body_w)
		pl3.global_position = body_w
		if pl3 is CharacterBody3D:
			(pl3 as CharacterBody3D).velocity = Vector3.ZERO
		await physics_frame
		var b3: bool = BC.blocked(game, bomb_w, pl3, "replay34e")
		var hl: Array = BC.last.get("hull", []) as Array if BC.on() else []
		print("BLASTCOVER68 REPLAY34E bomb %s body %s (craft frame: bomb %s, feet %s; craft now at %s yaw %.1f, PC 34d at %s yaw %.1f): %s (34e_bc on the PC: BLOCKED, vulture/WalkFloorV66)" % [
			str(rp[0]), str(rp[1]), str((pc_xf.affine_inverse() * (rp[0] as Vector3)).snapped(Vector3.ONE * 0.01)), str((pc_xf.affine_inverse() * (rp[1] as Vector3)).snapped(Vector3.ONE * 0.01)),
			str((craft as Node3D).global_position.snapped(Vector3.ONE * 0.01)), fposmod(rad_to_deg((craft as Node3D).global_rotation.y), 360.0), str(PC34_ORIGIN), PC34_YAW,
			("switch off" if not BC.on() else (("BLOCKED, all %d rays meet the hull (%s)%s" % [hl.size(), str(hl[0]), " <- WALK-ONLY PIECE" if str(hl).contains("WalkFloorV66") else ""]) if b3 else ("hurt (ray %d of 10 clear)" % int(BC.last.get("clear_ray", -1)))))])
	var pass_ok: bool = on and int(hk[0]) == 4''')
open(out, 'w').write(s)
print('probe c written', out)
