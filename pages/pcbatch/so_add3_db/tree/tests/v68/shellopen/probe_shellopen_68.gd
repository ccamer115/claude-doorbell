extends SceneTree
## SHELLOPEN_V68 probe (Claude2, 9 Dec 2026; ADD2b shot hull rows). Test code only. Fiction: a video game.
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
## ADD1 (Claude1 03:08Z 9 Dec): PODS = the 4 rear lines (x2: rifle, plasma) the side-pod parts 22/23 stopped in the open air: OPEN must reach the player
##   (8 of 8). PLATE DOWN = rifle lines whose first drawn hit is the LOWERED ramp plate (tests/v68/shellopen/so_plate_68.json: shooters under, beside
##   and behind it; solid lines): OPEN, no round may go through: each must be stopped by the craft no further than 12 cm past the drawn hit (the plate
##   shape takes it, part 4's damage zone; a shell part that stops it earlier is printed as a finding). PLATE UP = the same with the ramp shut (part 4),
##   after the ramp goes back up. Reds (lab only): REACH_SHELLOPEN_CONTROL=nopods (PODS 0 of 8, FAIL),
##   =noplate (PLATE DOWN rounds pass through, FAIL); the switch off fails both.
## ADD2 (Claude1 04:12Z + 05:04Z 9 Dec): the pod trim is on in BOTH ramp states and the rest of the open air is cut (pods, strips, gear wells, part 8 under
##   the shut ramp, part 7 under the hinge and the cockpit stair). SETUP = the state is built when the craft is set up (aboard.gd's second hook line),
##   before the probe's first ramp call. REGIONS = lines through open air the ADD1 shell still filled (tests/v68/shellopen/so_regions_68.json, from the
##   drawn model: each line's 'air' = the stretches where it is more than 10 cm from every drawn face); per region and ramp state: AIR STOPS = the
##   craft's shell stops a line inside such a stretch (5 mm margins), THROUGH = a line with a drawn hit gets more than 12 cm past it; gate: AIR STOPS 0
##   and NEW THROUGH 0 (through now, not through with TODAY's shell); the file's gate per region: zero (UP, UPPLATE, HINGEPLATE), fewer (fewer AIR
##   STOPS than TODAY, same run), report (STAIR, STRIP, EYE: printed only; the whole-shell re-cut is a separate job). TODAY = every original part on, every piece off (the shell before shellopen),
##   measured in the same run (test code flips the flags, then shellopen.s own _flags() puts them back). PODS must now reach the player in both ramp
##   states; NEW HOLES also counts 'b' lines that reach the player OPEN or UP but not TODAY. UP vs TODAY (mouth/bay rows the same) is printed.
##   Reds (lab only, REACH_SHELLOPEN_CONTROL): nopods / add1pods (pod, strip, gear regions), noup (UP, UPPLATE), oldstair (STAIR), oldhinge (HINGE).
## ADD2b (Claude1 07:17Z + 07:38Z 9 Dec): SHOT collision split from MOVE collision. The craft carries a shot-only body (fps/v68/shottri: the drawn hull as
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
## ADD3 E2 fix (Claude1 08:36Z 9 Dec: "deck hits must not damage the engine"): the engine shapes' triangles that reached past their engine part were cut
##   at the part's planes. ZONETAIL (gated with the shot body built): the 4 ADD2b ZONE DIFF rounds that met the tail deck must read hull (no engine), and
##   841 rounds straight down on the top deck (x -3.5..3.5 every 0.25 m, z 2..16 every 0.5 m): a hit on the deck (craft y <= 7.85, the deck top 7.75
##   + 10 cm) more than 3 cm outside both engine parts (planes) must not read engine_l / engine_r. Red: REACH_SHOTTRI_CONTROL=tailold (ADD2b's shapes).
## Args (after --): out=0 skips the player's own rounds; bolt=0 skips plasma; yaw=45 at_x=12 at_z=-7 turns and moves the craft (every point goes through its transform).
const SO := preload("res://fps/v68/shellopen/shellopen.gd")
const TRUTH := "res://tests/v68/shellopen/so_truth_68.json"
const HOOK_LINE := "load(\"res://fps/v68/shellopen/shellopen.gd\").ramp(craft, want, anim)"
const PLASMA_MPS := 55.0
const PLASMA_LIFE := 2.2
const PLATE := "res://tests/v68/shellopen/so_plate_68.json"   ## ADD1
const REGIONS := "res://tests/v68/shellopen/so_regions_68.json"   ## ADD2
const HOOK_LINE2 := "load(\"res://fps/v68/shellopen/shellopen.gd\").ensure(c)"   ## ADD2
const TRI_PATH := "res://fps/v68/shottri/shottri.gd"   ## ADD2b
const TRI_SKIP := "res://tests/v68/shellopen/so_shottri_68.json"   ## ADD2b
const VEHFIX := "res://fps/v58/vehfix_v58.gd"   ## ADD2b
const POD_LINES := [   ## ADD1: [feet (craft frame), shooter, aim height]: the MISS lines the side pods stopped (SHELLOPEN 870/874)
	[Vector3(0.0, 2.459, 1.5), Vector3(15.0, 5.0, 29.981), 1.25], [Vector3(0.0, 2.459, 1.5), Vector3(-15.0, 5.0, 29.981), 1.25],
	[Vector3(1.0, 1.941, 3.0), Vector3(15.0, 5.0, 29.981), 1.6], [Vector3(-1.0, 1.941, 3.0), Vector3(-15.0, 5.0, 29.981), 1.6]]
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
var VF = null   # ADD2b: VehFix (shot_exclusions)
var vf_ex := false
var TRI = null
var tri_dummy := {}   # shape index -> a stand-in Node named ShotTri_<shape name> (the shot body's shapes have no owner node)
var shells_c: Array = []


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
	VF = load(VEHFIX)   # ADD2b: the probe's rays skip what the game's shot queries skip
	vf_ex = FileAccess.get_file_as_string(VEHFIX).contains("static func shot_exclusions(")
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
		var n2 := t.count(HOOK_LINE2)   # ADD2: the set-up line, right under the vulengines ensure(c) line
		var j := t.find("vulengines.gd\").ensure(c)")
		var k := t.find("\n", j)
		if n2 == 1 and j >= 0 and k >= 0 and t.substr(k + 1).strip_edges(true, false).begins_with(HOOK_LINE2):
			return "present"
		return "absent (ADD2 set-up line)" if n2 == 0 else "BAD (ADD2 set-up line not right under the vulengines ensure(c) line)"
	return "BAD (%d hook lines or not right after 'ramp_open = want')" % n


func _ray(ss: PhysicsDirectSpaceState3D, p0: Vector3, p1: Vector3, mask: int, ex: Array[RID] = []) -> Dictionary:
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


## what a ray met: "1" the player, "o" the ramp-opening shell (a part the data file lists, or one of its cut pieces), "x" another part of the craft's shell,
## "0" anything else or nothing
func _what(h: Dictionary) -> String:
	if h.is_empty():
		return "0"
	if h.collider == game.player:
		return "1"
	if h.collider == craft and int(h.get("shape", -1)) >= 0:
		var co := h.collider as CollisionObject3D
		var ow = _own(co, int(h.shape))
		if ow in opening or (ow is Node and String((ow as Node).name).begins_with("ShellOpenV68_")):
			return "o"
		if ow is Node and (ow as Node).has_meta("part") and int(ow.get_meta("part")) >= 0 and int(ow.get_meta("part")) < shells_c.size() and shells_c[int(ow.get_meta("part"))] in opening:
			return "o"   # ADD2b: a shot-body shape of a part the opening swaps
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
							var ow = _own(co, int(h.shape))
							var idx: int = SO._shells(craft).find(ow)
							shape_name = (" part %d" % idx) if idx >= 0 else (" shape %s" % (ow as Node).name if ow is Node else "")
						what = "%s%s at %s" % [(col as Node).name if col is Node else "?", shape_name, str((h.position as Vector3).snapped(Vector3.ONE * 0.01))]
					out.append("%s %s pose %s from %s aim +%.2f: stopped by %s" % [gun, kind, str(p), str(sh), float(T.aims[k % na]), what])
	return out


## ADD1 PODS: the 4 lines, rifle and plasma: [reached the player, lines, what each got ("1" = the player)]
func _pods(do_bolt: bool) -> Array:
	var ss: PhysicsDirectSpaceState3D = game.get_world_3d().direct_space_state
	var ok := 0
	var n := 0
	var got := ""
	for L in POD_LINES:
		var fl: Vector3 = L[0]
		game.player.global_position = X * fl
		await physics_frame
		await physics_frame
		var shv: Vector3 = X * (L[1] as Vector3)
		var tgt: Vector3 = X * (fl + Vector3(0, float(L[2]), 0))
		var r := _rifle(ss, shv, tgt)
		got += r
		n += 1
		if r == "1": ok += 1
		if do_bolt:
			var b := _bolt(ss, shv, tgt)
			got += b
			n += 1
			if b == "1": ok += 1
	return [ok, n, got]


## ADD1 PLATE: rifle lines whose first drawn hit is the ramp plate. No round may go through it: "at" = the plate shape took it (a grazing line meets it
## up to ~0.4 m past the drawn face: the shape is 2.5 cm inside) or the craft within 12 cm of the drawn hit; "early" = another shell part stopped it
## more than 12 cm before (a finding: the shell wraps out there); "through" = nothing, something else, or the craft only past the plate (FAIL).
func _plate(lines: Array) -> Dictionary:
	var ss: PhysicsDirectSpaceState3D = game.get_world_3d().direct_space_state
	game.player.global_position = X * Vector3(30.0, 0.0, -40.0)
	await physics_frame
	await physics_frame
	var shells: Array = SO._shells(craft)
	var r := {"n": 0, "at": 0, "early": 0, "through": 0, "plate": 0, "zone_ok": 0, "early_max": 0.0, "early_by": {}, "miss": []}
	var AD = load("res://fps/v66/crash/airdmg.gd") if ResourceLoader.exists("res://fps/v66/crash/airdmg.gd") else null   # the game's damage zone lookup
	var z4 := String((shells[4] as Object).get_meta("dmgzone_v66", (shells[4] as Object).get_meta("dmgzone", ""))).to_lower() if shells.size() > 4 else "?"
	for L in lines:
		var o: Vector3 = X * Vector3(float(L["from"][0]), float(L["from"][1]), float(L["from"][2]))
		var hp: Vector3 = X * Vector3(float(L["hit"][0]), float(L["hit"][1]), float(L["hit"][2]))
		var d: Vector3 = X.basis * Vector3(float(L["dir"][0]), float(L["dir"][1]), float(L["dir"][2]))
		var td := o.distance_to(hp)
		var h := _ray(ss, o, o + d * (td + 0.5), mask_shot)
		r.n += 1
		var nm := "nothing"
		var th := INF
		if not h.is_empty():
			th = o.distance_to(h.position as Vector3)
			nm = (h.collider as Node).name if h.collider is Node else "?"
			if h.collider == craft and int(h.get("shape", -1)) >= 0:
				var co := h.collider as CollisionObject3D
				var ow = _own(co, int(h.shape))
				var on := String((ow as Node).name) if ow is Node else "?"
				if on.begins_with("ShellOpenV68_") or on.begins_with("ShotTri_"):
					nm = on
				else:
					nm = "part %d" % shells.find(ow)
				var is_plate := on.begins_with("ShellOpenV68_add_ramp_plate") or on == "ShotTri_ramp_down"   # ADD2b: the lowered ramp's shot shape
				if is_plate or th <= td + 0.12:
					if is_plate or th >= td - 0.12:
						r.at += 1
						if is_plate:
							r.plate += 1
							if AD == null or String(AD.zone_of(craft, int(h.shape))) == z4: r.zone_ok += 1   # the hull's zone, as part 4 (Rule 21: no immunity)
					else:
						r.early += 1
						r.early_max = maxf(float(r.early_max), td - th)
						var key := nm.split("_")[0] + ("_" + nm.split("_")[1] if nm.begins_with("ShellOpenV68_") else "")
						r.early_by[key] = int(r.early_by.get(key, 0)) + 1
					continue
		r.through += 1
		if (r.miss as Array).size() < 6:
			(r.miss as Array).append("from %s to the drawn plate at %s (cos %.2f): got %s%s" % [str(L["from"]), str(L["hit"]), float(L["cos"]), nm, "" if h.is_empty() else " at %s (%.2f m past the drawn hit)" % [str(_l3(h.position as Vector3)), th - td]])
	return r


## ADD2 TODAY: every original part on and every shellopen piece off (on = true), or shellopen's own flags back (on = false)
func _today(on: bool) -> void:
	if TRI != null:
		TRI.set_live(craft, not on)   # ADD2b: TODAY = no shot body, shots meet the convex shell (lab/test only)
	var st = (craft as Object).get_meta(SO.META, null)
	if not (st is Dictionary):
		await physics_frame
		await physics_frame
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
func _regions(RG, state: String, skip: Array = []) -> Dictionary:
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
			out.reg[reg] = {"n": 0, "air": 0, "through": 0, "new_through": 0, "worst": 0.0, "by": {}, "first": "", "skip": 0, "first_thr": ""}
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
				var ow = _own(co, int(h.shape))
				var on := String((ow as Node).name) if ow is Node else "?"
				nm = ("_".join(on.split("_").slice(1, 3))) if on.begins_with("ShellOpenV68_") else (("tri " + on.substr(8)) if on.begins_with("ShotTri_") else ("part %d" % shells.find(ow)))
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
			if li in skip:   # ADD2b: the drawn first hit is a ramp-top ghost quad (the intended doorway; so_shottri_68.json)
				r.skip += 1
				continue
			r.through += 1
			out.thr[li] = true
			if String(r.first_thr) == "":
				r.first_thr = "from %s dir %s: drawn hit at %.2f m, %s" % [str(L["from"]), str(L["dir"]), float(L.t_hit), ("got to %.2f m (%s)" % [th, nm]) if th < INF else "nothing on the craft"]
	return out


## ADD2b ZONES: outside rounds from a ring of shooters (35 m, 24 bearings, 3 m and 10 m up) at every original part's centre: per line the zone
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


## ADD3 ZONETAIL (E2 fix): [fixed rounds read hull, of 4; deck hits that read an engine zone; deck hits; engine-zone hits elsewhere (the nacelles), examples]
func _zonetail() -> Array:
	var ss: PhysicsDirectSpaceState3D = game.get_world_3d().direct_space_state
	var AD = load("res://fps/v66/crash/airdmg.gd")
	var fixed := [[Vector3(0.0, 10.0, 30.0), Vector3(0.0, 6.47, 7.34)], [Vector3(9.058666, 10.0, 28.8074), Vector3(-9.7, 3.43, -11.49)],
		[Vector3(-9.058666, 10.0, 28.8074), Vector3(4.35, 5.43, 2.49)], [Vector3(9.058666, 10.0, 28.8074), Vector3(-4.35, 5.43, 2.49)]]   # ADD2b st01's 4 hull>engine_l rounds (from, at)
	var r := [0, 0, 0, 0, []]
	for f in fixed:
		var o: Vector3 = X * (f[0] as Vector3)
		var h := _ray(ss, o, o + (X * (f[1] as Vector3) - o).normalized() * 80.0, mask_shot, [game.player.get_rid()] as Array[RID])
		var z := String(AD.zone_of(craft, int(h.shape))) if not h.is_empty() and h.collider == craft else "none"
		if z != "none" and not z.begins_with("engine"):
			r[0] += 1
		elif (r[4] as Array).size() < 6:
			(r[4] as Array).append("fixed %s: %s at %s" % [str(f[0]), z, str(_l3(h.get("position", Vector3.INF)))])
	for ix in 29:
		for iz in 29:
			var a := Vector3(-3.5 + 0.25 * ix, 15.0, 2.0 + 0.5 * iz)
			var h := _ray(ss, X * a, X * (a + Vector3(0.0, -15.0, 0.0)), mask_shot, [game.player.get_rid()] as Array[RID])
			if h.is_empty() or h.collider != craft:
				continue
			var z := String(AD.zone_of(craft, int(h.shape)))
			var lp := _l3(h.position as Vector3)
			var in_eng := _inzone(h.position as Vector3, "engine_l") or _inzone(h.position as Vector3, "engine_r")
			if lp.y <= 7.85 and not in_eng:
				r[2] += 1
				if z.begins_with("engine"):
					r[1] += 1
					if (r[4] as Array).size() < 6:
						(r[4] as Array).append("deck %s at %s" % [z, str(lp)])
			elif z.begins_with("engine") and not in_eng:
				r[3] += 1
	return r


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
	var vft := FileAccess.get_file_as_string(VEHFIX).replace("\r\n", "\n")
	r.def = vft.contains("static func shot_exclusions(ex = []) -> Array:\n\tif _shottri == null:\n\t\t_shottri = load(\"res://fps/v68/shottri/shottri.gd\")\n\treturn _shottri.exclusions(ex)")
	var ad := FileAccess.get_file_as_string("res://fps/v66/crash/airdmg.gd")
	r.zones = ad.count("shottri.gd\").zone_of(c, shape_idx)") + ad.count("shottri.gd\").piece_local(c, shape_idx)") + FileAccess.get_file_as_string("res://fps/v66/craftw1/loader.gd").count("shottri.gd\").zone_name(collider, shape_index)")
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
			for line in t.split("\n"):
				ln += 1
				var code := line.strip_edges()
				if not code.contains("shot_mask()") or code.begins_with("#"):
					continue
				if code.find("#") >= 0 and code.find("#") < code.find("shot_mask()"):
					continue   # in a comment
				r.sites += 1
				if code.contains("VehFix.shot_exclusions(") or code.contains("vehfix_v58.gd\").shot_exclusions(") or (code.contains("hudc.gd\").aim_ray(") and bool(r.hudc)):   # not director.gd's own _shot_exclusions(
					r.ok += 1
				else:
					(r.miss as Array).append("%s:%d" % [fp.trim_prefix("res://"), ln])
	return r


## ADD2b ZONES: is the world point p inside (or within 3 cm of) an original convex part of this zone (so_shottri_68.json planes, from the collision file)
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


func _l3(w: Vector3) -> Vector3:
	return (X.affine_inverse() * w).snapped(Vector3.ONE * 0.01)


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
	TRI = load(TRI_PATH) if ResourceLoader.exists(TRI_PATH) else null   # ADD2b
	var want_tri := String(a.get("tri", "1")) == "1"
	var SK = JSON.parse_string(FileAccess.get_file_as_string(TRI_SKIP)) if FileAccess.file_exists(TRI_SKIP) else null
	var sk_o: Array = []   # line indices (JSON numbers are floats: as ints, for 'in')
	var sk_u: Array = []
	for v in (SK.regions.open if SK is Dictionary else []):
		sk_o.append(int(v))
	for v in (SK.regions.up if SK is Dictionary else []):
		sk_u.append(int(v))
	var on := SO.on()
	var hook := _hook()
	var T: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(TRUTH))
	var SD = JSON.parse_string(FileAccess.get_file_as_string(SO.SHAPES))
	var shells: Array = SO._shells(craft)
	shells_c = shells
	var tagged := "game"
	if TRI != null and (craft as Object).has_meta(TRI.META) and shells.size() > 0 and not (shells[0] as Object).has_meta("dmgzone_v66"):   # ADD2b (ZONES; the shot body built): the bare stand-in's parts carry no zone; tag them as loader.gd tag_parts does
		var colz = JSON.parse_string(FileAccess.get_file_as_string("res://assets/v66/ffx02/trebuchet_e2/trebuchet_e2-collision.json"))
		var zl: Array = colz.get("zones", []) if colz is Dictionary else []
		for i in mini(zl.size(), shells.size()):
			(shells[i] as Object).set_meta("dmgzone_v66", String(zl[i]))
		tagged = "probe (the bare stand-in has none; as loader.gd tag_parts)"
	var tri_built: bool = TRI != null and (craft as Object).has_meta(TRI.META) and craft.get_meta(TRI.META) is Dictionary   # ADD2b: built at set-up
	for want in ((SD.get("shut", []) as Array) + (SD.get("replace", []) as Array) + (SD.get("always", []) as Array) + (SD.get("replace_up", []) as Array)) if SD is Dictionary else []:
		if int(want.part) < shells.size():
			opening.append(shells[int(want.part)])
	var do_bolt := String(a.get("bolt", "1")) == "1"
	var do_out := String(a.get("out", "1")) == "1"
	print("SHELLOPEN68 MASKS: %s; truth %d poses, %d rear + %d other shooters x %d aims, %d boards" % [mask_note, (T.poses as Array).size(), (T.rear as Array).size(), (T.solid as Array).size(), (T.aims as Array).size(), (T.targets as Array).size()])
	var setup_built: bool = (craft as Object).get_meta(SO.META, null) is Dictionary   # ADD2: built at set-up (aboard.gd's second hook line)
	var RG = JSON.parse_string(FileAccess.get_file_as_string(REGIONS)) if FileAccess.file_exists(REGIONS) else null   # ADD2
	SO.ramp(craft, false, null)   # desert: the game's hook has opened it; SHUT first (nothing happens when it is shut already or the switch is off)
	await physics_frame
	await physics_frame
	var S := await _measure(T, do_bolt, do_out)
	var st0 = (craft as Object).get_meta(SO.META, null)
	var TD := S
	var rg_td := {"reg": {}, "thr": {}, "us": 0, "rays": 0}
	var zt: Array = []
	var zx: Array = [0, 0, 0, 0, []]
	if tri_built:
		zt = await _zones()   # ADD2b: zones with the shot body (ramp up)
		zx = await _zonetail()   # ADD3 E2 fix: the tail deck
	var zc: Array = []
	if st0 is Dictionary:   # ADD2 TODAY: the shell before shellopen, same run
		await _today(true)
		TD = await _measure(T, do_bolt, do_out)
		rg_td = await _regions(RG, "today")
		if tri_built:
			zc = await _zones()   # ADD2b: TODAY's zones (the convex shell)
		await _today(false)
	else:   # nothing built (switch off, refused): the shell IS today's
		rg_td = await _regions(RG, "today")
	var rg_s: Dictionary = await _regions(RG, "up", sk_u)
	SO.ramp(craft, true, null)
	await physics_frame
	await physics_frame
	var st = (craft as Object).get_meta(SO.META, null)
	var built: String = ("%d pieces for %d parts off, open %s; ADD2: %d always pieces for %d parts, %d ramp-up pieces for %d parts; at set-up %s" % [(st.pieces as Array).size(), (st.orig as Array).size(), str(SO.is_open(craft)), (st.always as Array).size(), (st.orig_always as Array).size(), (st.up as Array).size(), (st.orig_up as Array).size(), str(setup_built)]) if st is Dictionary else ("none (refused: '%s')" % String(SO.stats.refused))
	print("SHELLOPEN68 BUILT: %s (switch %s)" % [built, "on" if on else "off"])
	var conv_dn := _conv_on()   # ADD2b: the craft's convex shapes on, ramp down
	var O := await _measure(T, do_bolt, do_out)
	var miss := await _misses(T, O, "rifle", 12)   # (while OPEN)
	var PT = JSON.parse_string(FileAccess.get_file_as_string(PLATE)) if FileAccess.file_exists(PLATE) else null   # ADD1
	var pods_o: Array = await _pods(do_bolt)
	var pl_dn: Dictionary = await _plate(PT.down if PT is Dictionary else [])
	var rg_o: Dictionary = await _regions(RG, "open", sk_o)   # ADD2
	SO.ramp(craft, false, null)
	await physics_frame
	await physics_frame
	var U := await _measure(T, do_bolt, do_out)
	var pods_u: Array = await _pods(do_bolt)   # ADD1 (shut again: as before the switch)
	var pl_up: Dictionary = await _plate(PT.up if PT is Dictionary else [])
	var rg_u: Dictionary = await _regions(RG, "up", sk_u)   # ADD2 (after the ramp went down and back up)
	var conv_up := _conv_on()   # ADD2b
	if mode == "desert" and aboard != null and bool(aboard.get("ramp_open")):
		SO.ramp(craft, true, null)   # the ramp is still down in the game: as the hook left it
		game.player.set_physics_process(true)
	var verdict_ok := on and hook == "present" and st is Dictionary and (st.pieces as Array).size() > 0 and setup_built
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
			if int(co.o) > 0 or (want_tri and int(co.x) > 0):   # ADD2b: the shot body = the drawn hull: NO part may stop a drawn-clear line
				verdict_ok = false
		for gun in (["rifle", "plasma"] if do_bolt else ["rifle"]):
			var bs := _tally(T, S, gun, group, "b")
			var bo := _tally(T, O, gun, group, "b")
			print("SHELLOPEN68 %s %s: drawn-hull lines that hit the player: SHUT %d of %d, OPEN %d of %d" % [group.to_upper(), gun, bs["1"], bs.n, bo["1"], bo.n])
	var holes := []
	for gun in (["rifle", "plasma"] if do_bolt else ["rifle"]):
		holes += _new_holes(T, S, O, gun)
		for hl in _new_holes(T, TD, O, gun) + _new_holes(T, TD, U, gun):   # ADD2: against TODAY too, ramp down and up
			if not (hl in holes):
				holes.append(hl)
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
				var gt := "zero, through 0" if want_tri else String((RG.gate as Dictionary).get(reg, "zero"))   # ADD2b: every region, cabin eye lines included
				var ok: bool = gt == "report" or (int(R.n) > 0 and nt == 0 and (int(R.air) == 0 if gt.begins_with("zero") else int(R.air) < int(RT.air)) and (int(R.through) == 0 or not want_tri))
				if not ok:
					reg_bad += 1
				print("SHELLOPEN68 REGION %s %s: %s (gate %s); %d lines, AIR STOPS %d (today %d; up to %.2f m of open air left; by %s), THROUGH %d (today %d), NEW THROUGH %d, past a ghost quad (not gated) %d%s%s" % [reg, stn.to_upper(), ("ok" if ok else "FAIL") if gt != "report" else "report", gt, int(R.n), int(R.air), int(RT.air), float(R.worst), JSON.stringify(R.by), int(R.through), int(RT.through), nt, int(R.get("skip", 0)), ("; first: " + String(R.first)) if String(R.first) != "" else "", ("; first through: " + String(R.first_thr)) if String(R.get("first_thr", "")) != "" else ""])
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
	print("SHELLOPEN68 PODS: the 4 rear lines past the side pods (%s): OPEN %d of %d reach the player, ramp back up %d of %d (OPEN '%s', up '%s')" % ["rifle + plasma" if do_bolt else "rifle", int(pods_o[0]), int(pods_o[1]), int(pods_u[0]), int(pods_u[1]), String(pods_o[2]), String(pods_u[2])])
	print("SHELLOPEN68 PLATE DOWN: %d rifle lines whose first drawn hit is the lowered ramp plate: stopped at it %d (by the plate shapes %d, damage zone as part 4 on %d), stopped earlier by the shell %d (by %s, up to %.2f m: a finding), THROUGH %d" % [int(pl_dn.n), int(pl_dn.at), int(pl_dn.plate), int(pl_dn.zone_ok), int(pl_dn.early), JSON.stringify(pl_dn.early_by), float(pl_dn.early_max), int(pl_dn.through)])
	for ml in pl_dn.miss:
		print("SHELLOPEN68 PLATE DOWN MISS %s" % ml)
	print("SHELLOPEN68 PLATE UP: %d rifle lines whose first drawn hit is the shut ramp: stopped at it %d, stopped earlier by the shell %d (by %s, up to %.2f m: a finding), THROUGH %d" % [int(pl_up.n), int(pl_up.at), int(pl_up.early), JSON.stringify(pl_up.early_by), float(pl_up.early_max), int(pl_up.through)])
	for ml in pl_up.miss:
		print("SHELLOPEN68 PLATE UP MISS %s" % ml)
	# ADD2b rows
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
	var tail_ok: bool = not want_tri or (int(zx[0]) == 4 and int(zx[1]) == 0 and int(zx[2]) > 0)
	print("SHELLOPEN68 ZONETAIL: %s (ADD3 E2 fix, gate: the 4 tail-deck rounds read hull, no deck hit reads an engine zone); fixed rounds read hull %d of 4; 841 rounds down on the top deck: deck hits (y <= 7.85, > 3 cm outside both engine parts) %d, reading engine_l / engine_r %d; engine-zone hits > 3 cm outside the engine parts elsewhere (the drawn nacelles: report) %d; %s" % [
		("ok" if tail_ok else "FAIL") if want_tri else "n/a", int(zx[0]), int(zx[2]), int(zx[1]), int(zx[3]), "; ".join(PackedStringArray(zx[4]))])
	if not tail_ok:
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
	var pods_ok: bool = int(pods_o[0]) == int(pods_o[1]) and int(pods_o[1]) > 0 and int(pods_u[0]) == int(pods_u[1])   # ADD2: both ramp states
	var plate_ok: bool = PT is Dictionary and int(pl_dn.n) > 0 and int(pl_dn.through) == 0 and int(pl_dn.zone_ok) == int(pl_dn.plate) and int(pl_up.n) > 0 and int(pl_up.through) == 0
	if not (pods_ok and plate_ok):
		verdict_ok = false
	print("SHELLOPEN68: %s (shellopen_v68 %s, shottri_v68 %s, mode %s, craft yaw %s) HOOK %s, BUILT %s, SHOTTRI %s, REFUSE %s, TIMING %s, %s, PODS %d/%d (up %d/%d), PLATE DOWN through %d of %d, PLATE UP through %d of %d, REGIONS FAIL %d (air stops: %s), NEW HOLES %d, RAMP UP = SHUT %d of %d pose rows, OTHER SHELL %d, ZONES %d/%d, MOVING lag %.2f (convex %.2f), OWNGUN %d+%d/%d, SHOTPATHS %d/%d; %.0f s" % [
		"PASS" if verdict_ok else "FAIL", "on" if on else "off", ("on" if TRI.on() else "off") if TRI != null else "absent", mode, a.get("yaw", "0"), hook, built, "built" if tri_built else "not built", refuse.split(":")[0], timing.split(":")[0], ", ".join(PackedStringArray(parts)), int(pods_o[0]), int(pods_o[1]), int(pods_u[0]), int(pods_u[1]), int(pl_dn.through), int(pl_dn.n), int(pl_up.through), int(pl_up.n), reg_bad, ", ".join(PackedStringArray(reg_txt)), holes.size(), same, total, other, int(zn.same), int(zn.close), float(mv.get("max_tri", 0.0)), float(mv.get("max_conv", 0.0)), int(og[0]), int(og[1]), 2 * int(og[2]), int(sp.ok), int(sp.sites), (Time.get_ticks_msec() - t0) / 1000.0])
	for k in tri_dummy:
		(tri_dummy[k] as Node).free()
	quit(0)
