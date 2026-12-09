extends SceneTree
## BLASTCOVER_V68 probe (Claude2, 9 Dec 2026). Fiction: a video game. Test code only.
## ADD1 (Claude1 04:32Z GO): a walk-only piece (layer 512: WalkFloorV66, walk walls, caps) is never a hull; the E2's shell counts only in shellopen_v68's
## drawn form (rows set REACH_SHELLOPEN_V68=on; in bare mode the probe cuts the stand-in's shell open itself with shellopen.ramp(), as the parked
## craft's ramp is down and its walk list has the ramp down; the desert craft's own aboard.gd hook does it in the game). New:
##   - every BLOCKED arm must be blocked by drawn hull: a blocking ray that met a walk-only piece fails the arm (WALK-ONLY HULL n in the verdict);
##   - pit_front's blast moved out of the nose's solid (it sat 2.3 m inside part 9) to (0, 6.0, -19.6);
##   - under_bay_l/_r, under_pit: the two PC 34e_bc bombs' shape (a bomb on the ground 6-8 m to the side, 3.6-4.7 m under the deck);
##   - red REACH_BLASTCOVER_CONTROL=walkfloor (the pre-ADD1 rule): the under arms are blocked by WalkFloorV66 -> FAIL;
##   - REPLAY34E lines (report only): the two PC 34e_bc bombs asked again (desert: same world points; bare: same craft-frame points).
## Costa's go via Claude1 review 6252681704; Rule 21 limits from 6252631685: the hull blocks splash only along paths THROUGH it, never blanket
## immunity, the hull still takes the damage; a door/ramp opening with the player in the doorway or in line with it MUST hurt; closed hull blocked;
## near miss outside hurt; red (switch off) hurt through the hull.
## Each arm puts the player (standing, capsule r 0.35 h 1.9) at a spot in the craft's frame (front -Z, ramp +Z), sets health to 1000, and fires ONE blast
## through each of the 4 REAL splash paths, which carry the hook lines (tools/v68/blastcover/hook_blastcover_v68.py):
##   bomb     fps/v67/survival/surv.gd _burst          (R 8 m, 60 damage, the probe's numbers)
##   shell    fps/v58/crew_v58.gd _splash              (an Amalgam crew; R 8 m, 60)
##   grenade  fps/v58/foefire_v58.gd _explode          (the game's own plasma grenade numbers, radius ~5 m)
##   vehicle  fps/v58/vehdmg_v58.gd _blast             (R 8 m, 60; no throw node in the probe)
## The damage is the REAL vitals' health drop. "before" = the same blast with REACH_BLASTCOVER_V68=off (the path as it was), the row's switch put back after.
## Arm passes: expect blocked = every in-range path 0 damage (before > 0); expect hurt = every in-range path the SAME damage as before (no partial share).
## Modes (user arg mode=bare|desert, default bare):
##   bare    headless, any machine, seconds: tests/v68/blastcover/bc_game.gd (the E2 bare stand-in: parked Vulture stand-in with the hull parts on layer 4 and
##           the REAL walk floor from the REAL craftw1 loader + aboard.gd), the REAL vitals, surv/crew nodes made here, a stand-in director (no soldiers).
##   desert  windowed desert row (TESTS menu row v66_desert_play_medium env first): the REAL game, player, vitals, survival node (needs REACH_SURVIVAL_V67=on),
##           crew node and director, and the REAL parked Vulture (VOID unless its walk floor is the E2's). Paths the game lacks are VOID. The arms run in one
##           frame (no physics between them). The craft's own hit points (airdmg_v66) are read round every blast (the hull still takes it: printed) and put back.
## yaw=<deg> (bare): the stand-in turned and moved to (40, 3, -20).
## Verdict: BLASTCOVER68: PASS needs the switch on, HOOKS 4/4, every blocked arm blocked, every hurt arm hurt as before. Reds: REACH_BLASTCOVER_V68=off
## (closed arms hurt -> FAIL); REACH_BLASTCOVER_CONTROL=shellhull (the walk-in craft's coarse outer shell counted as hull: the opening arms are blocked
## -> FAIL); hooks removed with the tool's --remove (HOOKS 0/4, closed arms hurt -> FAIL).
const BC := preload("res://fps/v68/blastcover/blastcover.gd")
const FF := preload("res://fps/v58/foefire_v58.gd")
const VD := preload("res://fps/v58/vehdmg_v58.gd")
const PATHS := ["bomb", "shell", "grenade", "vehicle"]
const HOOKS := [
	["res://fps/v67/survival/surv.gd", "\"Dragonfly bomb\")"],
	["res://fps/v58/crew_v58.gd", "\"Plasma mortar\" if plasma else \"Shell\")"],
	["res://fps/v58/foefire_v58.gd", "\"Plasma grenade\")"],
	["res://fps/v58/vehdmg_v58.gd", "\"Vehicle explosion\")"],
]
## ADD1 REPLAY34E: the two Dragonfly bombs that PC row 34e_bc logged as BLOCKED by vulture/WalkFloorV66 (Claude1 04:29Z), [bomb, body] in world
## metres, and the parked Vulture's place in that desert game (34d log: E2EDGE68 CRAFT vulture at (120.0, 45.71, -55.0), yaw 270.0). Desert: asked at the
## same world points (the craft must be parked there again: the line prints where it is now). Bare: the same points in the craft's frame, on the stand-in.
const REPLAY34E := [[Vector3(122.51, 46.15, -63.41), Vector3(130.93, 49.71, -57.74)], [Vector3(135.77, 46.15, -59.68), Vector3(131.28, 50.88, -55.47)]]
const PC34_ORIGIN := Vector3(120.0, 45.71, -55.0)
const PC34_YAW := 270.0
const R := 8.0
const D := 60.0
var mode := "bare"
var game
var craft
var dir
var shooter
var surv
var crew
var dummy_v: Node3D
var void_paths := {}
var hull_took := -1.0


func _initialize() -> void:
	var yaw := 0.0
	for a in OS.get_cmdline_user_args():
		if String(a).begins_with("mode="):
			mode = String(a).substr(5)
		if String(a).begins_with("yaw="):
			yaw = float(String(a).substr(4))
	if mode == "desert":
		var menu = JSON.parse_string(FileAccess.get_file_as_string("res://data/ui/tests_menu_v59.json"))
		var env := _row_env(menu, "v66_desert_play_medium")
		for k in env:
			if OS.get_environment(k) == "":
				OS.set_environment(k, str(env[k]))
		root.size = Vector2i(1280, 720)
		game = (load("res://fps/scenes/main.tscn") as PackedScene).instantiate()
	else:
		for kv in [["REACH_CRAFTW1_V66", "on"], ["REACH_CRAFTW1_ROSTER_V66", "on"], ["REACH_CRAFTW1_WALK_V66", "on"], ["REACH_VULFIX_V66", "off"], ["REACH_VULENGINES_V66", "off"]]:
			if OS.get_environment(kv[0]) == "":
				OS.set_environment(kv[0], kv[1])
		game = load("res://tests/v68/blastcover/bc_game.gd").new()
		if yaw != 0.0:
			game.craft_yaw_deg = yaw
			game.craft_at = Vector3(40.0, 3.0, -20.0)
	root.add_child(game)
	create_timer(900.0).timeout.connect(func(): print("BLASTCOVER68: FAIL watchdog"); quit(3))
	_run.call_deferred()


func _row_env(o, id: String) -> Dictionary:
	if o is Dictionary:
		if String(o.get("id", "")) == id:
			return o.get("env", {})
		for x in o.values():
			var r := _row_env(x, id)
			if not r.is_empty():
				return r
	elif o is Array:
		for x in o:
			var r := _row_env(x, id)
			if not r.is_empty():
				return r
	return {}


func _arms() -> Array:
	# [id, feet (craft frame), blast (craft frame), expect, what]
	return [
		["pit_side", Vector3(0, 5.2, -12.6), Vector3(3.5, 6.0, -12.6), "blocked", "cockpit, blast outside the side wall"],
		["pit_front", Vector3(0, 5.2, -12.6), Vector3(0, 6.0, -19.6), "blocked", "cockpit, blast outside the nose (ADD1: was (0, 6.0, -16.4), inside the nose's solid)"],
		["pit_below", Vector3(0, 5.2, -12.6), Vector3(0, 2.4, -12.6), "blocked", "cockpit, blast under the floor"],
		["bay_side", Vector3(0, 4.0, -7.0), Vector3(4.4, 5.0, -7.0), "blocked", "bay, blast outside the side wall"],
		["bay_roof", Vector3(0, 4.0, -7.0), Vector3(0, 8.6, -7.0), "blocked", "bay, blast above the roof"],
		["inline_near", Vector3(0, 4.0, -3.5), Vector3(0, 4.2, 1.0), "hurt", "bay rear, blast outside in line with the ramp opening"],
		["inline_far", Vector3(0, 4.0, -5.0), Vector3(0, 2.6, 2.0), "hurt", "mid bay, blast just over the ramp, in line with the opening"],
		["doorway_behind", Vector3(0, 3.4, -1.3), Vector3(0, 2.2, 3.0), "hurt", "in the doorway (ramp top), blast behind over the ramp"],
		["doorway_side", Vector3(0, 3.4, -1.3), Vector3(2.0, 3.2, 2.5), "hurt", "in the doorway, blast outside off to the side, seen through the opening"],
		["doorway_ground", Vector3(0, 3.4, -1.3), Vector3(2.6, 0.5, 1.5), "hurt", "in the doorway, bomb on the ground beside the ramp (below the ramp's edge)"],
		["doorway_inside", Vector3(0, 3.4, -1.3), Vector3(0, 4.6, -5.0), "hurt", "in the doorway, blast inside the bay"],
		["under_bay_l", Vector3(0, 4.0, -7.0), Vector3(6.5, 0.45, -7.0), "blocked", "bay, bomb on the ground 6.5 m to the left, 3.6 m under the deck (PC 34e_bc bomb 1's shape, 8.4 m out there; 6.5 m keeps it in the probe's 8 m radius)"],
		["under_bay_r", Vector3(0, 4.0, -7.0), Vector3(-6.5, 0.45, -7.0), "blocked", "bay, bomb on the ground 6.5 m to the right, 3.6 m under the deck"],
		["under_pit", Vector3(0, 5.2, -12.6), Vector3(5.0, 0.47, -12.6), "blocked", "cockpit, bomb on the ground 5 m to the side, 4.7 m under the floor (PC bomb 2's shape, 6.15 m out there)"],
		["near_miss", Vector3(0, 0.0, 14.0), Vector3(2.5, 0.5, 17.0), "hurt", "outside behind the craft, blast nearby in the open"],
		["doorway_wall", Vector3(0, 3.4, -1.3), Vector3(2.6, 3.7, 1.5), "hurt", "doorway, blast behind the side wall at the ramp's edge (ADD1: the drawn side wall starts 0.4 m over the ramp top here, y 3.84; the capsule's low point at y 3.75 sees the blast under it. Geometry decides (Claude1 01:59Z): hurt. Before ADD1 the walk-only wall counted)"],
	]


func _setup_paths() -> void:
	dummy_v = Node3D.new()
	dummy_v.name = "BlastcoverProbeBlastSource"
	game.add_child(dummy_v)
	if mode == "desert":
		dir = game.get("soldiers")
		surv = load("res://fps/v67/survival/surv.gd").get_for(game) if ResourceLoader.exists("res://fps/v67/survival/surv.gd") else null
		crew = load("res://fps/v58/crew_v58.gd").of(dir) if dir != null else null
		shooter = load("res://tests/v68/blastcover/bc_dir.gd").new()
		root.add_child(shooter)
		if surv == null:
			void_paths["bomb"] = "no survival node (REACH_SURVIVAL_V67=on?)"
		if crew == null:
			void_paths["shell"] = "no crew_v58 node on the director"
		if dir == null:
			void_paths["grenade"] = "no director"
	else:
		dir = load("res://tests/v68/blastcover/bc_dir.gd").new()
		dir.game = game
		root.add_child(dir)
		shooter = dir
		surv = load("res://fps/v67/survival/surv.gd").new()
		surv.game = game   # not in the tree: only _burst runs (no bomb ticks)
		crew = load("res://fps/v58/crew_v58.gd").new()
		crew.d = dir


func _fire(path: String, at: Vector3) -> void:
	match path:
		"bomb":
			surv._burst(at, R, D, {"id": -7}, false)
		"shell":
			crew._splash({"team": "cov", "veh": dummy_v}, shooter, {"radius": R, "damage": D, "gun": "probe"}, at, false, -7)
		"grenade":
			FF._explode(dir, {"pos": at, "stuck_to": null, "thrower": -7, "team": "cov", "squad": -1, "node": null})
		"vehicle":
			VD._blast(game, null, dummy_v, at, R, D, {"id": -7, "team": "cov", "label": "probe"}, false)


## one blast through one path; the player's health drop
func _dmg(path: String, feet_w: Vector3, at_w: Vector3) -> float:
	var pl: Node3D = game.player
	pl.global_position = feet_w
	if pl is CharacterBody3D:
		(pl as CharacterBody3D).velocity = Vector3.ZERO
	game.vitals.health = 1000.0
	var hp0 := _hull_hp()
	_fire(path, at_w)
	var d: float = 1000.0 - float(game.vitals.health)
	game.vitals.health = 1000.0
	var hp1 := _hull_hp()
	hull_took = (hp0 - hp1) if hp0 >= 0.0 and hp1 >= 0.0 else -1.0
	_hull_restore(hp0)   # desert: the craft's hit points back after every blast (about 100 blasts would wreck it)
	return d


func _find_craft():
	if mode != "desert":
		return game.craft
	for n in root.find_children("CraftW1", "", true, false):   # as the E2 probe: the craftw1 aboard node of the Vulture, with its walk floor
		if n.get("craft") != null and String(n.craft.actor_id) == "vulture" and n.get("walk_body") != null:
			return n.craft
	return null


## the craft's own hit points (the crash lane's airdmg_v66 meta), or -1 when it has none (the bare stand-in)
func _hull_hp() -> float:
	if craft == null or not (craft as Node).has_meta("cr66"):
		return -1.0
	return float(((craft as Node).get_meta("cr66") as Dictionary).get("hp", -1.0))


func _hull_restore(hp0: float) -> void:
	if hp0 >= 0.0 and (craft as Node).has_meta("cr66"):
		((craft as Node).get_meta("cr66") as Dictionary)["hp"] = hp0


func _hooks() -> Array:
	var n := 0
	var lines := []
	for h in HOOKS:
		var ok := false
		var where := "file missing"
		if FileAccess.file_exists(h[0]):
			var L := FileAccess.get_file_as_string(h[0]).split("\n")
			var at := -1
			var cnt := 0
			for i in L.size():
				if L[i].contains("vitals.damage(") and L[i].contains(h[1]):
					at = i
					cnt += 1
			where = "damage line found %d times" % cnt
			if cnt == 1:
				where = "absent"
				for i in range(at - 1, maxi(-1, at - 13), -1):
					if L[i].contains("blastcover.gd\").blocked("):
						ok = true
						where = "present (line %d)" % (i + 1)
						break
		if ok:
			n += 1
		lines.append("%s %s" % [String(h[0]).get_file(), where])
	return [n, lines]


func _run() -> void:
	var t0 := Time.get_ticks_msec()
	if mode == "desert":   # as the E2 probe's desert mode: wait out the load screen, unpause (and close the Esc menu), 120 frames
		var LS = load("res://client/v60/loadscreen/loadscreen.gd") if ResourceLoader.exists("res://client/v60/loadscreen/loadscreen.gd") else null
		await process_frame
		var wt := 0.0
		while LS != null and LS.active() and wt < 180.0:
			await create_timer(0.5, true, false, true).timeout
			wt += 0.5
		load("res://tests/v66common/unpause_v66.gd").unpause(game)
		for k in 120:
			await physics_frame
	for k in 4:
		await physics_frame
	var on := BC.on()
	var row_env := OS.get_environment("REACH_BLASTCOVER_V68")
	var ctl := OS.get_environment("REACH_BLASTCOVER_CONTROL")
	var hk := _hooks()
	print("BLASTCOVER68 HOOKS %d/4: %s" % [hk[0], ", ".join(PackedStringArray(hk[1]))])
	craft = _find_craft()
	if craft == null:
		print("BLASTCOVER68: VOID (no parked Vulture with the E2 walk floor in this game; mode %s)" % mode)
		quit(4)
		return
	if mode == "desert" and String(game.possession.mode) != "ON_FOOT":
		print("BLASTCOVER68: VOID (player not on foot: %s)" % String(game.possession.mode))
		quit(4)
		return
	_setup_paths()
	var so_txt := "shellopen_v68 not in this tree"
	if ResourceLoader.exists("res://fps/v68/shellopen/shellopen.gd"):   # ADD1: the E2 shell counts as hull only in shellopen_v68's drawn form
		var SO = load("res://fps/v68/shellopen/shellopen.gd")
		if mode != "desert" and SO.on():
			SO.ramp(craft, true, null)   # bare: the stand-in's walk list has the ramp down, so the shell is cut as the parked craft's would be
			for k in 3:
				await physics_frame   # shellopen switches the shapes deferred: let the physics server take them before the arms
		so_txt = "shellopen_v68 %s, state %s, shell cut open %s" % ["on" if SO.on() else "off", "built" if (craft as Object).get_meta("shellopen_v68", null) is Dictionary else "none", str(SO.is_open(craft))]
	print("BLASTCOVER68 SHELL %s" % so_txt)
	var gr: float = float(FF._pdef().get("radius_m", 5.0))
	print("BLASTCOVER68 SETUP mode %s, switch %s (env '%s', control '%s'), craft %s at %s yaw %.1f, paths bomb/shell/vehicle R %.1f D %.0f, grenade radius %.1f (game data)%s" % [
		mode, "on" if on else "off", row_env, ctl, (craft as Node).name, str((craft as Node3D).global_position.snapped(Vector3.ONE * 0.01)),
		rad_to_deg((craft as Node3D).global_rotation.y), R, D, gr, (", VOID paths: %s" % str(void_paths)) if not void_paths.is_empty() else ""])
	var xf: Transform3D = (craft as Node3D).global_transform
	var n_blk := 0
	var n_blk_ok := 0
	var n_hurt := 0
	var n_hurt_ok := 0
	var arm_fail := []
	var asked0 := int(BC.stats.asked)
	var n_walk := 0
	for arm in _arms():
		var feet: Vector3 = xf * (arm[1] as Vector3)
		var at: Vector3 = xf * (arm[2] as Vector3)
		var parts := []
		var arm_ok := true
		var inrange := 0
		var hull_seen := ""
		var hull_parts := []
		var walk_hits := 0
		for p in PATHS:
			if void_paths.has(p):
				parts.append("%s VOID" % p)
				continue
			OS.set_environment("REACH_BLASTCOVER_V68", "off")
			var before := _dmg(p, feet, at)
			if row_env == "":
				OS.unset_environment("REACH_BLASTCOVER_V68")
			else:
				OS.set_environment("REACH_BLASTCOVER_V68", row_env)
			var a0 := int(BC.stats.asked)
			var now := _dmg(p, feet, at)
			var asked := int(BC.stats.asked) > a0
			if hull_took >= 0.0:
				hull_parts.append("%s %.0f" % [p, hull_took])
			if asked and bool(BC.last.get("blocked", false)) and (BC.last.get("hull", []) as Array).size() > 0:
				hull_seen = str((BC.last.hull as Array)[0])
				for hn in (BC.last.hull as Array):
					if str(hn).contains("WalkFloorV66"):
						walk_hits += 1
						hull_seen = str(hn)
			if before <= 0.0:
				parts.append("%s n/a (out of range)" % p)
				continue
			inrange += 1
			var ok: bool
			if String(arm[3]) == "blocked":
				ok = now <= 0.0 and walk_hits == 0   # ADD1: blocked by drawn hull only
			elif String(arm[3]) == "info":
				ok = true
			else:
				ok = absf(now - before) < 0.001
			if not ok:
				arm_ok = false
			parts.append("%s %.1f (before %.1f%s)%s" % [p, now, before, ", asked" if asked else "", "" if ok else " <- FAIL"])
		if inrange == 0:
			arm_ok = false
		if String(arm[3]) == "info":
			print("BLASTCOVER68 INFO %-13s %s (%s; feet %s, blast %s)" % [arm[0], ", ".join(PackedStringArray(parts)), arm[4], str(arm[1]), str(arm[2])])
			continue
		n_walk += walk_hits
		if String(arm[3]) == "blocked":
			n_blk += 1
			n_blk_ok += 1 if arm_ok else 0
		else:
			n_hurt += 1
			n_hurt_ok += 1 if arm_ok else 0
		if not arm_ok:
			arm_fail.append(arm[0])
		print("BLASTCOVER68 ARM %-14s expect %-7s %s: %s -> %s%s%s (%s; feet %s, blast %s)" % [arm[0], arm[3], "BLOCKED" if String(arm[3]) == "blocked" else "HURT", ", ".join(PackedStringArray(parts)),
			"ok" if arm_ok else "FAIL", (" [hull: %s]" % hull_seen) if hull_seen != "" else "", (" [the craft's own hit points lost: %s]" % ", ".join(PackedStringArray(hull_parts))) if not hull_parts.is_empty() else "",
			arm[4], str(arm[1]), str(arm[2])])
	var pc_xf := Transform3D(Basis(Vector3.UP, deg_to_rad(PC34_YAW)), PC34_ORIGIN)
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
	var pass_ok: bool = on and int(hk[0]) == 4 and n_blk_ok == n_blk and n_hurt_ok == n_hurt and n_blk > 0 and n_hurt > 0 and n_walk == 0
	print("BLASTCOVER68 STATS questions %d (blocked %d, clear %d), rays %d, non-hull pieces passed %d, time in blocked() %.2f ms (%.1f us a question)" % [int(BC.stats.asked) - asked0, int(BC.stats.blocked), int(BC.stats.clear), int(BC.stats.rays), int(BC.stats.skips),
		int(BC.stats.get("us", 0)) / 1000.0, float(BC.stats.get("us", 0)) / maxf(1.0, float(int(BC.stats.asked) - asked0))])
	print("BLASTCOVER68: %s (blastcover_v68 %s, mode %s%s) HOOKS %d/4, CLOSED HULL blocked %d/%d, OPENINGS + NEAR MISS hurt as before %d/%d, WALK-ONLY HULL %d (bar 0)%s; %.1f s" % [
		"PASS" if pass_ok else "FAIL", "on" if on else "off", mode, (", control " + ctl) if ctl != "" else "", int(hk[0]), n_blk_ok, n_blk, n_hurt_ok, n_hurt, n_walk,
		(", failed arms: " + ", ".join(PackedStringArray(arm_fail))) if not arm_fail.is_empty() else "", (Time.get_ticks_msec() - t0) / 1000.0])
	quit(0 if pass_ok else 1)
