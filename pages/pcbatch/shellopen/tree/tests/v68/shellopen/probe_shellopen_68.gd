extends SceneTree
## SHELLOPEN_V68 probe (Claude2, 9 Dec 2026). Test code only. Fiction: a video game.
## Claude1 6252882643: "a walk-in shell stopping direct rounds in the ramp opening would be an INVISIBLE WALL ... direct rifle round and plasma round aimed at
## a player in the open ramp mouth must hit, plus a red with the current shell."
## Bare mode: tests/v68/edgecaps/e2_bare_game.gd (the E2 collision file's shell on a parked stand-in at the origin, the REAL craftw1 walk floor, a player
## capsule r 0.35 h 1.9 on layer 2). The player is set at each pose (feet) and held there; for every pose x shooter x aim height (feet + 1.6/1.25/0.9/0.5):
##   rifle  = the director's hitscan: ONE ray from the muzzle to range, mask MASK_SHOT (read from fps/merge02/director.gd) | VehFix.shot_mask();
##   plasma = the director's bolt: rays of speed / 60 s along the flight (plasma_rifle 55 m/s, life 2.2 s), the same mask, until something is met;
##   out    = the player's own rifle: from the eye (feet + 1.6) to boards behind and beside the craft, mask 1|4|8|32 | VehFix.shot_mask(), the player excluded.
## Truth (tests/v68/shellopen/so_truth_68.json, made from the drawn model, ramp and gear down): 'c' = the drawn E2 leaves the line clear (the intended
## open doorway: the two flat quads across the ramp top are left out, see NOTES), 'b' = drawn hull in the way.
## Each line is measured twice in one run: SHUT (the shell as it is today) and OPEN (after shellopen.ramp(craft, true): what aboard.gd's hook does when
## the ramp goes down), then once more after ramp(craft, false) (the ramp back up must give SHUT back exactly).
## PASS (switch on): HOOK present (aboard.gd), BUILT (pieces > 0, nothing refused), REFUSE ok (a stand-in with part 8 moved 1 cm is refused),
##   TIMING ok (bare: the change comes at the ramp clip's midpoint both ways, a newer call cancels a pending one),
##   MOUTH and BAY: no 'c' line (clear by 4 cm or more) is stopped by the ramp-opening shell, rifle, plasma and the player's own rounds out; NEW HOLES 0
##   ('b' lines that hit the player OPEN but not SHUT); RAMP UP = SHUT on every line. 'c' lines stopped by OTHER parts of the shell (outside the opening)
##   are printed as a finding (OTHER SHELL), not gated here. 'e' lines (clear by under 4 cm) are counted, not gated.
## Reds: REACH_SHELLOPEN_V68=off (OPEN = SHUT: the ramp-mouth lines stay blocked, FAIL); hook removed (HOOK absent, FAIL).
## Modes: mode=bare (default) or mode=desert (windowed; the REAL game, TESTS row v66_desert_play_medium env, E2 bound: the parked E2's ramp goes down
## and the game's own aboard.gd hook must open the shell before the probe measures; lines stopped by the terrain count as neither).
## Args (after --): out=0 skips the player's own rounds; bolt=0 skips plasma; yaw=45 at_x=12 at_z=-7 turns and moves the craft (every point goes through its transform).
const SO := preload("res://fps/v68/shellopen/shellopen.gd")
const TRUTH := "res://tests/v68/shellopen/so_truth_68.json"
const HOOK_LINE := "load(\"res://fps/v68/shellopen/shellopen.gd\").ramp(craft, want, anim)"
const PLASMA_MPS := 55.0
const PLASMA_LIFE := 2.2
var game
var a := {}
var mask_shot := 0
var mask_out := 0
var mask_note := ""
var X := Transform3D.IDENTITY   # the craft's transform: the truth file's points are in the craft's frame
var opening := []   # the shell parts shellopen swaps (data file part numbers): a line they stop is an 'o'


var mode := "bare"
var craft = null
var aboard = null   # the craft's CraftW1 node (aboard.gd)


func _initialize() -> void:
	for x in OS.get_cmdline_user_args():
		var kv := x.split("=", true, 1)
		if kv.size() == 2:
			a[kv[0]] = kv[1]
	mode = String(a.get("mode", "bare"))
	if mode == "desert":   # the REAL game: TESTS menu row v66_desert_play_medium's env first (as the E2 and blastcover probes)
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
		game = load("res://tests/v68/edgecaps/e2_bare_game.gd").new()
		game.craft_yaw_deg = float(a.get("yaw", "0"))   # yaw=45: the craft turned and moved; poses and shooters go through its transform
		game.craft_at = Vector3(float(a.get("at_x", "0")), 0.0, float(a.get("at_z", "0")))
	root.add_child(game)
	create_timer(1200.0).timeout.connect(func(): print("SHELLOPEN68: FAIL watchdog"); quit(3))
	_run.call_deferred()


func _row_env(menu, row_id: String) -> Dictionary:
	if menu is Dictionary:
		for sec in menu.get("sections", []):
			for r in (sec as Dictionary).get("rows", []):
				if String((r as Dictionary).get("id", "")) == row_id:
					return (r as Dictionary).get("env", {})
	return {}


func _masks() -> void:
	var vf: int = int(load("res://fps/v58/vehfix_v58.gd").shot_mask())
	var dtext := FileAccess.get_file_as_string("res://fps/merge02/director.gd")
	var rx := RegEx.create_from_string("const MASK_SHOT := ([0-9 |]+)")
	var m := rx.search(dtext)
	var ms := 1 | 2 | 4 | 32
	var note := "MASK_SHOT assumed 39 (director.gd not read)"
	if m != null:
		ms = 0
		for t in m.get_string(1).split("|"):
			ms |= int(t.strip_edges())
		note = "MASK_SHOT %d from director.gd" % ms
	mask_shot = ms | vf
	var rtext := FileAccess.get_file_as_string("res://fps/weapons/rifle.gd")
	mask_out = 1 | 4 | 8 | 32 | vf
	note += ", player rifle %s 1|4|8|32 in rifle.gd" % ("found" if rtext.contains("1|4|8|32|VehFix.shot_mask()") else "NOT found (assumed)")
	mask_note = note + ", VehFix.shot_mask() %d" % vf


func _hook() -> String:
	var t := FileAccess.get_file_as_string("res://fps/v66/craftw1/aboard.gd").replace("\r\n", "\n")
	var n := t.count(HOOK_LINE)
	if n == 0:
		return "absent"
	var i := t.find("\t\t\tramp_open = want\n")
	if n == 1 and i >= 0 and t.substr(i + 19).strip_edges(true, false).begins_with(HOOK_LINE):
		return "present"
	return "BAD (%d hook lines or not right after 'ramp_open = want')" % n


func _ray(ss: PhysicsDirectSpaceState3D, p0: Vector3, p1: Vector3, mask: int, ex: Array[RID] = []) -> Dictionary:
	return ss.intersect_ray(PhysicsRayQueryParameters3D.create(p0, p1, mask, ex))


## what a ray met: "1" the player, "o" the ramp-opening shell (a part the data file lists, or one of its cut pieces), "x" another part of the craft's shell,
## "0" anything else or nothing
func _what(h: Dictionary) -> String:
	if h.is_empty():
		return "0"
	if h.collider == game.player:
		return "1"
	if h.collider == craft and int(h.get("shape", -1)) >= 0:
		var co := h.collider as CollisionObject3D
		var ow = co.shape_owner_get_owner(co.shape_find_owner(int(h.shape)))
		if ow in opening or (ow is Node and String((ow as Node).name).begins_with("ShellOpenV68_")):
			return "o"
		return "x"
	return "0"


func _rifle(ss: PhysicsDirectSpaceState3D, sh: Vector3, tgt: Vector3) -> String:
	var dir := (tgt - sh).normalized()
	return _what(_ray(ss, sh, sh + dir * 200.0, mask_shot))


func _bolt(ss: PhysicsDirectSpaceState3D, sh: Vector3, tgt: Vector3) -> String:
	var vel := (tgt - sh).normalized() * PLASMA_MPS
	var pos := sh
	var life := PLASMA_LIFE
	var dt := 1.0 / 60.0
	while life > 0.0:
		var e := pos + vel * dt
		var h := _ray(ss, pos, e, mask_shot)
		life -= dt
		if not h.is_empty():
			return _what(h)
		pos = e
	return "0"


## the player's own round from the eye to a board point: "1" = it got there, else what stopped it
func _out(ss: PhysicsDirectSpaceState3D, eye: Vector3, tgt: Vector3) -> String:
	var h := _ray(ss, eye, tgt, mask_out, [game.player.get_rid()] as Array[RID])
	return "1" if h.is_empty() else _what(h)


## every line once: {"rear"|"solid": [pose][shooter*aims] "1"/"0" for rifle, and for plasma}, "out": [pose] string
func _measure(T: Dictionary, do_bolt: bool, do_out: bool) -> Dictionary:
	var ss: PhysicsDirectSpaceState3D = game.get_world_3d().direct_space_state
	var res := {"rifle": {}, "plasma": {}, "out": []}
	for kind in ["rear", "solid"]:
		res.rifle[kind] = []
		res.plasma[kind] = []
	for pi in (T.poses as Array).size():
		var p: Array = T.poses[pi]
		var fl := Vector3(float(p[1]), float(p[2]), float(p[3]))
		var feet := X * fl
		game.player.global_position = feet
		await physics_frame
		await physics_frame
		for kind in ["rear", "solid"]:
			var sr := ""
			var sb := ""
			for sh in T[kind]:
				var shv := X * Vector3(float(sh[0]), float(sh[1]), float(sh[2]))
				for ah in T.aims:
					var tgt := X * (fl + Vector3(0, float(ah), 0))
					sr += _rifle(ss, shv, tgt)
					sb += _bolt(ss, shv, tgt) if do_bolt else "-"
			res.rifle[kind].append(sr)
			res.plasma[kind].append(sb)
		var so := ""
		if do_out:
			for t in T.targets:
				so += _out(ss, X * (fl + Vector3(0, 1.6, 0)), X * Vector3(float(t[0]), float(t[1]), float(t[2])))
		res.out.append(so)
	return res


## counts of the result chars over the lines of one group whose truth is truth_ch
func _tally(T: Dictionary, R: Dictionary, gun: String, group: String, truth_ch: String) -> Dictionary:
	var c := {"n": 0, "1": 0, "o": 0, "x": 0, "0": 0}
	for kind in (["rear", "solid"] if gun != "out" else ["out"]):
		for pi in (T.poses as Array).size():
			if String(T.poses[pi][0]) != group:
				continue
			var tr: String = T.lines[kind][pi] if gun != "out" else T.out[pi]
			var rs: String = R[gun][kind][pi] if gun != "out" else R.out[pi]
			for k in tr.length():
				if tr[k] == truth_ch:
					c.n += 1
					var ch := rs[k] if rs.length() > k else "0"
					c[ch] = int(c.get(ch, 0)) + 1
	return c


## 'b' lines (drawn hull in the way) that hit the player OPEN but not SHUT: holes the cut made
func _new_holes(T: Dictionary, S: Dictionary, O: Dictionary, gun: String) -> Array:
	var out := []
	for kind in ["rear", "solid"]:
		for pi in (T.poses as Array).size():
			var tr: String = T.lines[kind][pi]
			for k in tr.length():
				if tr[k] == "b" and O[gun][kind][pi][k] == "1" and S[gun][kind][pi][k] != "1":
					var na: int = (T.aims as Array).size()
					out.append("%s pose %s shooter %s aim +%.2f" % [kind, str(T.poses[pi]), str(T[kind][k / na]), float(T.aims[k % na])])
	return out


## clear lines still missed OPEN, listed (the first few) with what stopped them
func _misses(T: Dictionary, O: Dictionary, gun: String, limit: int) -> Array:
	var ss: PhysicsDirectSpaceState3D = game.get_world_3d().direct_space_state
	var out := []
	for kind in ["rear", "solid"]:
		for pi in (T.poses as Array).size():
			var tr: String = T.lines[kind][pi]
			for k in tr.length():
				if tr[k] == "c" and O[gun][kind][pi][k] != "1" and out.size() < limit:
					var na: int = (T.aims as Array).size()
					var p: Array = T.poses[pi]
					var fl := Vector3(float(p[1]), float(p[2]), float(p[3]))
					var feet := X * fl
					var sh: Array = T[kind][k / na]
					var shv := X * Vector3(float(sh[0]), float(sh[1]), float(sh[2]))
					var tgt := X * (fl + Vector3(0, float(T.aims[k % na]), 0))
					game.player.global_position = feet
					await physics_frame
					await physics_frame
					var h := _ray(ss, shv, shv + (tgt - shv).normalized() * 200.0, mask_shot)
					var what := "nothing"
					if not h.is_empty():
						var col: Object = h.collider
						var shape_name := ""
						if col is CollisionObject3D and int(h.get("shape", -1)) >= 0:
							var co := col as CollisionObject3D
							var ow = co.shape_owner_get_owner(co.shape_find_owner(int(h.shape)))
							var idx: int = SO._shells(craft).find(ow)
							shape_name = (" part %d" % idx) if idx >= 0 else (" shape %s" % (ow as Node).name if ow is Node else "")
						what = "%s%s at %s" % [(col as Node).name if col is Node else "?", shape_name, str((h.position as Vector3).snapped(Vector3.ONE * 0.01))]
					out.append("%s %s pose %s from %s aim +%.2f: stopped by %s" % [gun, kind, str(p), str(sh), float(T.aims[k % na]), what])
	return out


## TIMING (bare): a stand-in AnimationPlayer with a 1.54 s "RAMP_OPEN" clip (the E2's, measured from the glb) passed as aboard.gd passes its own:
## the shell must change at the clip's midpoint both ways (still shut / open at 0.5 s, changed at 1.0 s), and a newer call must cancel a pending change
## (down, then up again 0.3 s later: still shut at 1.2 s).
func _timing() -> String:
	if not SO.on():
		return "n/a (switch off)"
	SO.ramp(craft, false, null)
	var ap := AnimationPlayer.new()
	var lib := AnimationLibrary.new()
	var an := Animation.new()
	an.length = 1.54
	lib.add_animation("RAMP_OPEN", an)
	ap.add_animation_library("", lib)
	(craft as Node).add_child(ap)
	var r := []
	SO.ramp(craft, true, ap)
	await create_timer(0.5, true, true).timeout
	r.append(SO.is_open(craft))   # false
	await create_timer(0.5, true, true).timeout
	r.append(SO.is_open(craft))   # true
	SO.ramp(craft, false, ap)
	await create_timer(0.5, true, true).timeout
	r.append(SO.is_open(craft))   # true
	await create_timer(0.5, true, true).timeout
	r.append(SO.is_open(craft))   # false
	SO.ramp(craft, true, ap)
	await create_timer(0.3, true, true).timeout
	SO.ramp(craft, false, ap)
	await create_timer(0.9, true, true).timeout
	r.append(SO.is_open(craft))   # false (the open was cancelled)
	ap.queue_free()
	var want := [false, true, true, false, false]
	return "%s: down: open at 0.5 s %s, at 1.0 s %s; up: open at 0.5 s %s, at 1.0 s %s; down then up after 0.3 s: open at 1.2 s %s (want %s)" % [
		"ok" if r == want else "FAIL", str(r[0]), str(r[1]), str(r[2]), str(r[3]), str(r[4]), str(want)]


func _refuse_check() -> String:
	var d = JSON.parse_string(FileAccess.get_file_as_string("res://assets/v66/ffx02/trebuchet_e2/trebuchet_e2-collision.json"))
	if not (d is Dictionary):
		return "no collision file"
	var parts: Array = (d.parts as Array).duplicate(true)
	for q in parts[8]:
		q[0] = float(q[0]) + 0.01
	d.parts = parts
	var fake = load("res://tests/v68/edgecaps/e2_fakecraft.gd").new()
	fake.name = "ShellOpenRefuseStandIn"
	root.add_child(fake)
	fake.global_position = Vector3(0, -200, 0)
	fake.build(d)
	SO.stats.refused = ""
	var st = SO.state(fake)
	var why: String = String(SO.stats.refused)
	fake.queue_free()
	return ("ok: %s" % why) if st == null and why.contains("part 8") else "FAIL (state %s, refused '%s')" % [str(st != null), why]


func _run() -> void:
	var t0 := Time.get_ticks_msec()
	var fired := "n/a (bare: no ramp clip; the probe calls the hook's function itself)"
	if mode == "desert":   # wait out the load screen, unpause (and close the Esc menu), 120 frames; then the parked E2's ramp must have gone down
		var LS = load("res://client/v60/loadscreen/loadscreen.gd") if ResourceLoader.exists("res://client/v60/loadscreen/loadscreen.gd") else null
		await process_frame
		var wt := 0.0
		while LS != null and LS.active() and wt < 180.0:
			await create_timer(0.5, true, false, true).timeout
			wt += 0.5
		load("res://tests/v66common/unpause_v66.gd").unpause(game)
		for k in 120:
			await physics_frame
		for n in root.find_children("CraftW1", "", true, false):   # the craftw1 aboard node of the Vulture (E2), with its walk floor
			if n.get("craft") != null and String(n.craft.actor_id) == "vulture" and n.get("walk_body") != null:
				aboard = n
				craft = n.craft
				break
		if craft == null:
			print("SHELLOPEN68: VOID (no parked Vulture with the E2 walk floor in this game)")
			quit(4)
			return
		var w := 0
		while w < 1200 and not (bool(aboard.get("ramp_open")) and (aboard.get("anim") == null or not (aboard.anim as AnimationPlayer).is_playing())):
			await physics_frame
			w += 1
		fired = "ramp_open %s after %d more ticks, the game's hook opened the shell: %s (opened %d); ramp clip %s, flight_state %s, gear contacts %s" % [str(aboard.get("ramp_open")), w, str(SO.is_open(craft)), int(SO.stats.opened),
			"none (this tree's Vulture has no ramp AnimationPlayer: the game never moves its ramp)" if aboard.get("anim") == null else String(aboard.get("ramp_clip")),
			String(craft.get("flight_state")), str(craft.call("support_count")) if craft.has_method("support_count") else "n/a"]
		if aboard.get("anim") == null:
			print("SHELLOPEN68 RAMP (mode desert): %s" % fired)
			print("SHELLOPEN68: VOID (mode desert: the parked Vulture has no ramp clip in this tree, so the game's ramp hook cannot run; the bare rows measure the cut)")
			quit(4)
			return
		game.player.set_physics_process(false)   # held at each pose
	else:
		craft = game.craft
		for k in 4:
			await physics_frame
		game.set_physics_process(false)   # the player is held at each pose (no gravity, no walking)
	print("SHELLOPEN68 RAMP (mode %s): %s" % [mode, fired])
	X = (craft as Node3D).global_transform
	_masks()
	var on := SO.on()
	var hook := _hook()
	var T: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(TRUTH))
	var SD = JSON.parse_string(FileAccess.get_file_as_string(SO.SHAPES))
	var shells: Array = SO._shells(craft)
	for want in ((SD.get("shut", []) as Array) + (SD.get("replace", []) as Array)) if SD is Dictionary else []:
		if int(want.part) < shells.size():
			opening.append(shells[int(want.part)])
	var do_bolt := String(a.get("bolt", "1")) == "1"
	var do_out := String(a.get("out", "1")) == "1"
	print("SHELLOPEN68 MASKS: %s; truth %d poses, %d rear + %d other shooters x %d aims, %d boards" % [mask_note, (T.poses as Array).size(), (T.rear as Array).size(), (T.solid as Array).size(), (T.aims as Array).size(), (T.targets as Array).size()])
	SO.ramp(craft, false, null)   # desert: the game's hook has opened it; SHUT first (nothing happens when it is shut already or the switch is off)
	await physics_frame
	await physics_frame
	var S := await _measure(T, do_bolt, do_out)
	SO.ramp(craft, true, null)
	await physics_frame
	await physics_frame
	var st = (craft as Object).get_meta(SO.META, null)
	var built: String = ("%d pieces for %d parts off, open %s" % [(st.pieces as Array).size(), (st.orig as Array).size(), str(SO.is_open(craft))]) if st is Dictionary else ("none (refused: '%s')" % String(SO.stats.refused))
	print("SHELLOPEN68 BUILT: %s (switch %s)" % [built, "on" if on else "off"])
	var O := await _measure(T, do_bolt, do_out)
	var miss := await _misses(T, O, "rifle", 12)   # (while OPEN)
	SO.ramp(craft, false, null)
	await physics_frame
	await physics_frame
	var U := await _measure(T, do_bolt, do_out)
	if mode == "desert" and aboard != null and bool(aboard.get("ramp_open")):
		SO.ramp(craft, true, null)   # the ramp is still down in the game: as the hook left it
		game.player.set_physics_process(true)
	var verdict_ok := on and hook == "present" and st is Dictionary and (st.pieces as Array).size() > 0
	if mode == "desert" and not fired.contains("opened the shell: true"):
		verdict_ok = false   # desert: the game's own aboard.gd hook must have opened it when the ramp went down
	var parts := []
	var other := 0
	for group in ["mouth", "bay"]:
		for gun in ((["rifle", "plasma"] if do_bolt else ["rifle"]) + (["out"] if do_out else [])):
			var cs := _tally(T, S, gun, group, "c")
			var co := _tally(T, O, gun, group, "c")
			var es := _tally(T, S, gun, group, "e")
			var eo := _tally(T, O, gun, group, "e")
			var what := "the player's own drawn-clear rounds that got out" if gun == "out" else "drawn-clear lines that hit the player"
			print("SHELLOPEN68 %s %s: %s: SHUT %d of %d (opening shell stopped %d, other shell %d), OPEN %d of %d (opening shell stopped %d, other shell %d); edge lines (clear by < 4 cm): SHUT %d of %d, OPEN %d of %d" % [
				group.to_upper(), gun, what, cs["1"], cs.n, cs.o, cs.x, co["1"], co.n, co.o, co.x, es["1"], es.n, eo["1"], eo.n])
			parts.append("%s %s %d/%d (opening %d, other %d; shut %d)" % [group.to_upper(), gun, co["1"], co.n, co.o, co.x, cs["1"]])
			other += int(co.x)
			if int(co.o) > 0:
				verdict_ok = false
		for gun in (["rifle", "plasma"] if do_bolt else ["rifle"]):
			var bs := _tally(T, S, gun, group, "b")
			var bo := _tally(T, O, gun, group, "b")
			print("SHELLOPEN68 %s %s: drawn-hull lines that hit the player: SHUT %d of %d, OPEN %d of %d" % [group.to_upper(), gun, bs["1"], bs.n, bo["1"], bo.n])
	var holes := []
	for gun in (["rifle", "plasma"] if do_bolt else ["rifle"]):
		holes += _new_holes(T, S, O, gun)
	for hl in holes.slice(0, 12):
		print("SHELLOPEN68 NEW HOLE %s" % hl)
	if holes.size() > 0:
		verdict_ok = false
	for ml in miss:
		print("SHELLOPEN68 MISS %s" % ml)
	var same := 0
	var total := 0
	for gun in ["rifle", "plasma"]:
		for kind in ["rear", "solid"]:
			for pi in (T.poses as Array).size():
				total += 1
				if S[gun][kind][pi] == U[gun][kind][pi]:
					same += 1
	for pi in (T.poses as Array).size():
		total += 1
		if S.out[pi] == U.out[pi]:
			same += 1
	if same != total:
		verdict_ok = false
	var refuse := _refuse_check()
	if not refuse.begins_with("ok"):
		verdict_ok = false
	var timing := "n/a (desert: the game's own clip)" if mode == "desert" else await _timing()
	if mode != "desert" and not timing.begins_with("ok"):
		verdict_ok = false
	print("SHELLOPEN68 TIMING: %s" % timing)
	print("SHELLOPEN68: %s (shellopen_v68 %s, mode %s, craft yaw %s) HOOK %s, BUILT %s, REFUSE %s, TIMING %s, %s, NEW HOLES %d, RAMP UP = SHUT %d of %d pose rows, OTHER SHELL (outside the opening, finding) %d; %.0f s" % [
		"PASS" if verdict_ok else "FAIL", "on" if on else "off", mode, a.get("yaw", "0"), hook, built, refuse.split(":")[0], timing.split(":")[0], ", ".join(PackedStringArray(parts)), holes.size(), same, total, other, (Time.get_ticks_msec() - t0) / 1000.0])
	quit(0)
