extends "res://tests/v68/ri_flight/ri_flight.gd"
## V69 ROLLTAKEOFF in-game rows (rolltakeoff_v69): the real Sabre / Bombard (actor ids sabre / longsword) on the desert's own terrain, a real pilot seat,
## real keys and mouse motion (RI.key / RI.tap / RI.look = Input.parse_input_event). Fiction: a video game.
## Extends tests/v68/ri_flight/ri_flight.gd (boarding, pitch gain, mouse servo, sensing helpers are the driver's own). The craft's state is never set;
## the ONE setup move is the game's own parking call (DesertGame._put, the call that parks every craft at load) to lay the craft on the flattest strip.
##   godot --headless --fixed-fps 60 --audio-driver Dummy --path . --script res://tests/v69rolltakeoff/ri_rolltakeoff.gd -- --row=<row> --craft=sabre|bombard [--control=<red>] [--len=700] [--watchdog=<sim s>]
## Rows (env REACH_STALLFLIGHT_V69=on REACH_ROLLTAKEOFF_V69=on; the row sets them itself):
##   rt_takeoff  RT-NOHOP, RT-ROLLS, RT-GROUND-UNDER-STALL, RT-LIFTOFF, RT-CLIMB     red: --control=nolift (RT-LIFTOFF must FAIL)
##   rt_handsoff RT-NO-ROTATE (W only, 25 s; the rest is informational)               red: --control=autorotate (must FAIL)
##   rt_abort    RT-STOPS (W to 50 m/s, then S + Q: parked, roll false, speed 0, can_exit)
##   rt_land     wheel landing on the gravel strip (REACH_RIDGEFIX_V68=on, REACH_ROLLLAND_V69=on; red --control=landoff = ROLLLAND off): RT-LAND-CAPTURE, RT-LAND-NO-DAMAGE,
##               RT-LAND-STOPS, RT-LAND-ON-STRIP, RT-INSIDE-MAP. Boards parked at the strip start, then ONE placement (the only non-input move: 1,200 m out, 60 m up, flying in
##               at 1.35 x stall, seeded the way rolltakeoff._to_flight seeds), then a real-input pilot (mouse pitch, W/S lever, S brake).
## Options: --strip=cx,cz,compass_heading_deg,len  every row uses that strip instead of searching. The numbers are the ridgefix package's own: (cx, cz) = the strip CENTRE,
##          heading 0 = north (-z), clockwise (202.5 = travel toward +z / -x), the same convention as ridgefix.py. The row's own convention (0 = +x, 90 = +z) is
##          row_heading = compass - 90; the start is centre - dir x len/2 and the craft rolls start -> end (printed as STRIP USED).
##          --ridgefix  sets REACH_RIDGEFIX_V68=on (also on whenever --strip is given and for rt_land).
## Every row first runs find_strip(): the flattest straight strip within 3 km of Firebase Anvil (16 headings, 250 m grid, 10 m samples) and prints it.
## One final line  RI-ROLLTAKEOFF-<ROW>[<craft>]: PASS | FAIL <failed checks> | SKIP <why>

var rtk_craft_arg := "sabre"
var rtk_strip_len := 700.0
var rtk_checks: Array = []          # [name, ok, detail]
var rtk_strip: Dictionary = {}
var rtk_strips: Dictionary = {}
var rtk_s_start := Vector3.ZERO     # strip start (map x, ground y, z)
var rtk_s_dir := Vector3.FORWARD    # unit, horizontal
var rtk_t_frames := 0
var rtk_pitch0_deg := 0.0
var rtk_rt_roll_ticks := 0
var rtk_cand_all: Array = []        # every scored strip of the wanted length, flattest first (find_strip)
var rtk_strip_arg := ""             # --strip=cx,cz,compass_heading,len
var rtk_ridgefix := false
var rtk_stop_done := false
var rtk_pit_i := 0.0                # rt_land pilot: the pitch loop's integral (rad of stick demand) against the air's nose-down pull
var rtk_gain := 0.0                 # rt_land: mouse gain in flight, measured with a 10 px move (the driver's 30 px one hits the stick limit 0.8 and reads half)
var rtk_tag := ""                   # prefix of the check names of a baseline (no-Shift) pass: "BASE-"
var rtk_shift := false              # rt_boost_*: Shift held from W down to lift-off
var rtk_bo: Dictionary = {}         # boost measurements of the last takeoff pass
var rtk_basedir := "user://rtk_boost"   # portable (the PC too); --basedir=<folder> overrides.   # where rt_takeoff on a --strip writes rtk_base_<craft>.txt (the no-Shift figure for the fallback of RT-BOOST-SHORTER)
var rtk_approach := "end"          # rt_land: "end" = land from the strip END side (the ground behind the gravel strip START rises 40 m in 300 m), "start" = the straight-in along the strip from before its start


func _requirements(r: String) -> Dictionary:
	if r in ["rt_boost_takeoff", "rt_boost_noshift", "rt_moth_dash"]:
		return {"files": ["res://fps/scenes/main.tscn", "res://tools/realinput/ri.gd", "res://fps/v69/stallflight/stallflight.gd", "res://fps/v69/rolltakeoff/rolltakeoff.gd", "res://fps/v69/boost/boost.gd",
			"res://data/v69/boost.json", "res://tests/v66common/unpause_v66.gd", "res://sim/v66/desert/terrain.gd"],
			"hooks": [["res://fps/actors/dropship/controller.gd", "RollV69"], ["res://fps/actors/dropship/controller.gd", "BoostV69"]]}
	if r in ["rt_takeoff", "rt_handsoff", "rt_abort", "rt_land"]:
		return {"files": ["res://fps/scenes/main.tscn", "res://tools/realinput/ri.gd", "res://fps/v69/stallflight/stallflight.gd", "res://fps/v69/rolltakeoff/rolltakeoff.gd",
			"res://data/v69/rolltakeoff.json", "res://tests/v66common/unpause_v66.gd", "res://sim/v66/desert/terrain.gd"],
			"hooks": [["res://fps/actors/dropship/controller.gd", "RollV69"]]}
	return super._requirements(r)


func _initialize() -> void:
	wd_s = 420.0
	for a in OS.get_cmdline_user_args():
		var s := String(a)
		if s.begins_with("--craft="): rtk_craft_arg = s.substr(8).to_lower()
		elif s.begins_with("--len="): rtk_strip_len = float(s.substr(6))
		elif s.begins_with("--strip="): rtk_strip_arg = s.substr(8)
		elif s == "--ridgefix": rtk_ridgefix = true
		elif s.begins_with("--approach="): rtk_approach = s.substr(11)
		elif s.begins_with("--basedir="): rtk_basedir = s.substr(10)
		elif s.begins_with("--moth="): rtk_moth_how = s.substr(7)
	if rtk_strip_arg != "":
		var spa := rtk_strip_arg.split(",")
		if spa.size() == 4:
			rtk_strip_len = float(spa[3])
		rtk_ridgefix = true
	super._initialize()


func _env() -> void:
	super._env()
	OS.set_environment("REACH_GSCRAPE_V68", "off")
	OS.set_environment("REACH_GSCRAPE_CONTROL", "")
	OS.set_environment("REACH_SURVIVAL_V67", "off")   # the driver's own --bat rule: survival 'puts away' every parked craft (process disabled, hidden, 2.4 km out), which a flight row cannot use
	OS.set_environment("REACH_STALLFLIGHT_V69", "on")
	OS.set_environment("REACH_ROLLTAKEOFF_V69", "on")
	OS.set_environment("REACH_ROLLLAND_V69", "on" if row == "rt_land" and control != "landoff" else "off")
	OS.set_environment("REACH_RIDGEFIX_V68", "on" if (rtk_ridgefix or row == "rt_land") else "off")
	OS.set_environment("REACH_DESERTRIM_V67", "on")
	OS.set_environment("REACH_FREEFALL_V68", "on")   # stall flight goes ON only together with the V68 free fall (stallflight v1.4c finding)
	if row in ["rt_boost_takeoff", "rt_boost_noshift", "rt_moth_dash"]:
		OS.set_environment("REACH_BOOST_V69", "off" if control == "boostoff" else "on")   # the boost switch (red: --control=boostoff)
		OS.set_environment("REACH_BOOST_CONTROL", control if control in ["nopush", "autoburn", "freeburn", "noheight"] else "")
	OS.set_environment("REACH_ROLLTAKEOFF_CONTROL", control if control in ["nolift", "autorotate", "noground", "nogrip", "nobrake", "hop", "earlyrotate"] else "")


func rtk_actor_id() -> String:
	if rtk_craft_arg in ["moth", "banshee"]:
		return "banshee"
	return "longsword" if rtk_craft_arg in ["bombard", "longsword"] else "sabre"


func rtk_chk(name_in: String, ok: bool, detail: String) -> void:
	var name := rtk_tag + name_in
	rtk_checks.append([name, ok, detail])
	print("%s %s %s" % ["[PASS]" if ok else "[FAIL]", name, detail])


func _finish(verdict: String, text: String) -> void:
	if done:
		return
	done = true
	if game != null:
		RI.release_all(held + [KEY_W, KEY_S, KEY_Q, KEY_SPACE, KEY_E, KEY_SHIFT])
	var failed: Array = []
	for c in rtk_checks:
		if not bool(c[1]):
			failed.append(String(c[0]))
	var v := verdict
	var detail := text
	if verdict == "FAIL" and text.begins_with("watchdog"):
		detail = "TIMEOUT " + text
		failed.append("TIMEOUT")
	if verdict == "PASS" and not failed.is_empty():
		v = "FAIL"
	if v == "FAIL":
		detail = " ".join(failed) + ((" | " + detail) if detail != "" else "")
	elif v == "PASS" and detail == "":
		detail = "%d checks" % rtk_checks.size()
	if not notes.is_empty():
		detail += " | notes: " + "; ".join(notes)
	print("RI-ROLLTAKEOFF-%s[%s]: %s %s%s" % [row.to_upper(), rtk_craft_arg, v, detail, (" control=" + control) if control != "" else ""])
	quit(0 if v != "FAIL" else 1)


# ---- sensing -------------------------------------------------------------------------------------------------------------------------------------------
func rtk_rt() -> Dictionary:
	return craft.get_meta("rt69") if craft != null and (craft as Object).has_meta("rt69") else {}


func rtk_sfm() -> Dictionary:
	return craft.get_meta("sf69") if craft != null and (craft as Object).has_meta("sf69") else {}


func rtk_fstate() -> String:
	return String(craft.get("flight_state"))


func rtk_rolling() -> bool:
	return bool(rtk_rt().get("roll", false))


func rtk_gspeed() -> float:
	var r := rtk_rt()
	if bool(r.get("roll", false)) and r.has("v"):
		return (r.v as Vector3).length()
	return (craft.velocity as Vector3).length()


func rtk_along() -> float:
	var p: Vector3 = craft.global_position - rtk_s_start
	return p.x * rtk_s_dir.x + p.z * rtk_s_dir.z


func rtk_secs() -> float:
	return rtk_t_frames / 60.0


func rtk_tick() -> void:
	await physics_frame
	rtk_t_frames += 1
	poll()


# ---- find_strip ----------------------------------------------------------------------------------------------------------------------------------------
## The flattest straight strip within 3 km of Firebase Anvil (Terrain.height_at(x, z)): 16 headings from each point of a 250 m grid, a start every
## grid point, heights every 10 m along the strip, cross slope over +-15 m every 50 m. Score = max deviation from the best-fit line (m) + 20 x the
## steepest cross slope (tan). Strips closer than 300 m to the firebase centre are skipped (the base's walls). Returns {len: {...}} for 500, 700, 1000
## and strip_len, each with x, z, heading_deg (direction of travel, 0 = +x, 90 = +z), bump, slope_deg, cross_deg, score.
func rtk_find_strip(want_len: float) -> Dictionary:
	var t0 := Time.get_ticks_msec()
	var fb: Dictionary = Terrain.pois()["firebase_anvil"]
	var cx := float(fb["x"])
	var cz := float(fb["z"])
	var lens: Array = [500, 700, 1000]
	if not lens.has(int(want_len)):
		lens.append(int(want_len))
	var max_l := 0
	for l in lens:
		max_l = maxi(max_l, int(l))
	var n_s := max_l / 10 + 1
	var n_c := max_l / 50 + 1
	var best: Dictionary = {}
	var count := 0
	rtk_cand_all.clear()
	var hs := PackedFloat64Array()
	hs.resize(n_s)
	var cr := PackedFloat64Array()
	cr.resize(n_c)
	for gx in range(-12, 13):
		for gz in range(-12, 13):
			var x0 := cx + gx * 250.0
			var z0 := cz + gz * 250.0
			if Vector2(x0 - cx, z0 - cz).length() > 3000.0:
				continue
			for hi in 16:
				var a := float(hi) * TAU / 16.0
				var dx := cos(a)
				var dz := sin(a)
				for i in n_s:
					hs[i] = Terrain.height_at(x0 + dx * 10.0 * i, z0 + dz * 10.0 * i)
				for k in n_c:
					var px := x0 + dx * 50.0 * k
					var pz := z0 + dz * 50.0 * k
					cr[k] = absf(Terrain.height_at(px - dz * 15.0, pz + dx * 15.0) - Terrain.height_at(px + dz * 15.0, pz - dx * 15.0)) / 30.0
				for l in lens:
					var L := int(l)
					# distance from the firebase centre to the segment
					var ex := dx * L
					var ez := dz * L
					var tt := clampf(((cx - x0) * ex + (cz - z0) * ez) / float(L * L), 0.0, 1.0)
					if Vector2(x0 + ex * tt - cx, z0 + ez * tt - cz).length() < 300.0:
						continue
					var n := L / 10 + 1
					var st := 0.0
					var sh := 0.0
					var stt := 0.0
					var sth := 0.0
					for i in n:
						var t := 10.0 * i
						st += t
						sh += hs[i]
						stt += t * t
						sth += t * hs[i]
					var den := n * stt - st * st
					var slope := (n * sth - st * sh) / den
					var icpt := (sh - slope * st) / n
					var bump := 0.0
					for i in n:
						bump = maxf(bump, absf(hs[i] - (icpt + slope * 10.0 * i)))
					var mc := 0.0
					for k in L / 50 + 1:
						mc = maxf(mc, cr[k])
					var score := bump + 20.0 * mc
					count += 1
					if L == int(want_len):
						rtk_cand_all.append({"len": L, "x": x0, "z": z0, "y": hs[0], "dx": dx, "dz": dz, "heading_deg": rad_to_deg(a), "bump": bump, "slope_deg": rad_to_deg(atan(absf(slope))),
							"slope_signed_deg": rad_to_deg(atan(slope)), "cross_deg": rad_to_deg(atan(mc)), "score": score})
					if not best.has(L) or score < float(best[L].score):
						best[L] = {"len": L, "x": x0, "z": z0, "y": hs[0], "dx": dx, "dz": dz, "heading_deg": rad_to_deg(a), "bump": bump, "slope_deg": rad_to_deg(atan(absf(slope))),
							"slope_signed_deg": rad_to_deg(atan(slope)), "cross_deg": rad_to_deg(atan(mc)), "score": score}
	for l in lens:
		var b: Dictionary = best.get(int(l), {})
		if b.is_empty():
			print("STRIP[%d]: none found" % int(l))
			continue
		print("STRIP[%d]: start (%.0f, %.0f) ground %.1f m, heading %.1f deg (travel dir %.3f, %.3f), max bump %.2f m, mean slope %.2f deg (signed %+.2f, + = rising), worst cross slope %.2f deg, score %.2f" % [
			int(l), b.x, b.z, b.y, b.heading_deg, b.dx, b.dz, b.bump, b.slope_deg, b.slope_signed_deg, b.cross_deg, b.score])
	rtk_cand_all.sort_custom(func(a, b): return float(a.score) < float(b.score))
	print("STRIP search: %d strip/length pairs scored in %.1f s, firebase centre (%.0f, %.0f)" % [count, (Time.get_ticks_msec() - t0) / 1000.0, cx, cz])
	return best


## Solid things standing on a strip the height map cannot see (rocks, ruins, walls): rays 0.8 m and 2.6 m over the ground, every 25 m, on 7 lines 5 m apart
## (centre line +-15 m), against the world layers (1 | 2 | 4). Returns [{d, name, y}] (empty = clear).
func rtk_scan_strip(c: Dictionary, len_m: float) -> Array:
	var out: Array = []
	var sp := (craft as Node3D).get_world_3d().direct_space_state
	var dx := float(c.dx)
	var dz := float(c.dz)
	var dn := get_first_node_in_group("desert_map_v66")   # the desert's rocks are boxes built only within 300 m of the player (_rock_bodies): the list is the truth, the physics world is not
	if dn != null and dn.get("rock_list") != null:
		for r in dn.get("rock_list"):
			var rx: float = float(r["x"]) - float(c.x)
			var rz: float = float(r["z"]) - float(c.z)
			var along_r: float = rx * dx + rz * dz
			var side_r: float = -rx * dz + rz * dx
			var dm: Array = r["dim"]
			var rad: float = 0.5 * Vector2(float(dm[0]), float(dm[2])).length() * 0.85
			if along_r > -15.0 and along_r < len_m + 15.0 and absf(side_r) < 16.0 + rad and float(dm[1]) > 0.5:
				out.append({"d": along_r, "off": side_r, "name": "rock dim %s" % str(dm), "y": float(r["y"]), "ny": 0.0})
	for off: float in [-15.0, -10.0, -5.0, 0.0, 5.0, 10.0, 15.0]:
		var d := 0.0
		while d < len_m:
			var ax: float = float(c.x) + dx * d - dz * off
			var az: float = float(c.z) + dz * d + dx * off
			var bx: float = ax + dx * 25.0
			var bz: float = az + dz * 25.0
			var h: Dictionary = {}
			for up: float in [0.8, 2.6]:
				var q := PhysicsRayQueryParameters3D.create(Vector3(ax, Terrain.height_at(ax, az) + up, az), Vector3(bx, Terrain.height_at(bx, bz) + up, bz), 1 | 2 | 4, [craft.get_rid()])
				h = sp.intersect_ray(q)
				if not h.is_empty():
					break
			if not h.is_empty():
				out.append({"d": d + (Vector3(ax, 0, az) - Vector3(h.position.x, 0, h.position.z)).length(), "off": off, "name": str((h.collider as Node).name) + " " + str((h.collider as Node).get_class()), "y": h.position.y, "ny": h.normal.y})
			d += 25.0
	return out


# ---- setup ---------------------------------------------------------------------------------------------------------------------------------------------
func _run() -> void:
	_where = "settle"
	AirDmg = load("res://fps/v66/crash/airdmg.gd")
	Terrain = load("res://sim/v66/desert/terrain.gd")
	await RI.frames(self, 60)
	var up: Dictionary = load("res://tests/v66common/unpause_v66.gd").unpause(game)   # the pause guard: close the Esc menu, then set_paused(false); no Esc key
	_log("unpause: " + str(up))
	await RI.frames(self, 120)
	_where = "drop-in"
	if has_method("_dropin_gate"):   # ri_flight v2.15 and later: the driver's own drop-in gate (the cutscene drops every held key for about 29 s)
		await call("_dropin_gate")
	else:
		var DropIn = load("res://fps/v67/dropin/dropin.gd")
		var wf := 0
		while DropIn.holding(game) and wf < 7200:   # wait the cutscene out (a Space would skip it; the driver's rows wait / skip too)
			await physics_frame
			wf += 1
		if DropIn.holding(game):
			_log("drop-in still playing after %d s: skipping it with one Space" % (wf / 60))
			await RI.tap(self, KEY_SPACE, 4)
			await RI.frames(self, 60)
		_log("drop-in over after %.1f s (state %s)" % [wf / 60.0, str(game.get_meta("dropin_v67_state", "none"))])
	await RI.frames(self, 90)
	_where = "find craft"
	craft = null
	for a in game.get("aircraft"):
		if a != null and is_instance_valid(a) and String(a.get("actor_id")) == rtk_actor_id():
			craft = a
			break
	var ids: Array = []
	for a in game.get("aircraft"):
		ids.append(String(a.get("actor_id")))
	_log("aircraft in the desert game: %s" % str(ids))
	if craft == null:
		_finish("SKIP", "no '%s' in game.aircraft (have %s)" % [rtk_actor_id(), str(ids)])
		return
	if row == "rt_moth_dash":
		await rtk_row_moth()
		return
	_where = "find_strip"
	if rtk_strip_arg == "" and row == "rt_land":
		rtk_strip_arg = "250,-750,202.5,900"
		rtk_strip_len = 900.0
	if rtk_strip_arg != "":
		rtk_strip = rtk_strip_from_arg(rtk_strip_arg)
	else:
		rtk_strips = rtk_find_strip(rtk_strip_len)
		rtk_strip = rtk_strips.get(int(rtk_strip_len), {})
	if rtk_strip.is_empty():
		_finish("FAIL", "find_strip found no %d m strip" % int(rtk_strip_len))
		return
	var ci := 0
	var rejected: Array = []
	if rtk_strip_arg != "":
		var hits0 := rtk_scan_strip(rtk_strip, rtk_strip_len + 60.0)
		if not hits0.is_empty():
			notes.append("%d solid hits on the given strip, first %s" % [hits0.size(), str(hits0[0])])
		print("STRIP SCAN: %d solid objects on the given strip (rays 0.8 / 2.6 m up, 7 lines, +-15 m)%s" % [hits0.size(), (" first " + str(hits0[0])) if not hits0.is_empty() else ""])
	for cnd in ([] if rtk_strip_arg != "" else rtk_cand_all.slice(0, 80)):   # the flattest strip with nothing standing on it
		var hits := rtk_scan_strip(cnd, rtk_strip_len + 60.0)
		if hits.is_empty():
			rtk_strip = cnd
			break
		rejected.append("(%.0f, %.0f) h%.0f score %.2f: %s" % [cnd.x, cnd.z, cnd.heading_deg, cnd.score, str(hits[0])])
		ci += 1
	if ci > 0:
		_log("strip obstacles: %d flatter strips rejected for solid objects on them, e.g. %s" % [ci, " || ".join(rejected.slice(0, 4))])
		notes.append("%d flatter %d m strips rejected: solid object on the strip (rock / wall the height map cannot see)" % [ci, int(rtk_strip_len)])
	print("STRIP USED[%d]: start (%.0f, %.0f) ground %.1f m, heading %.1f deg, bump %.2f m, mean slope %.2f deg (signed %+.2f), cross %.2f deg, score %.2f, ray-clear of objects (1.5 m up, +-15 m) after %d rejected" % [int(rtk_strip_len), rtk_strip.x, rtk_strip.z, rtk_strip.y, rtk_strip.heading_deg, rtk_strip.bump, rtk_strip.slope_deg, rtk_strip.slope_signed_deg, rtk_strip.cross_deg, rtk_strip.score, ci])
	rtk_s_start = Vector3(float(rtk_strip.x), float(rtk_strip.y), float(rtk_strip.z))
	rtk_s_dir = Vector3(float(rtk_strip.dx), 0.0, float(rtk_strip.dz)).normalized()
	_where = "place"
	var dn := get_first_node_in_group("desert_map_v66")
	var yaw := atan2(-rtk_s_dir.x, -rtk_s_dir.z)   # basis.-z = the nose = the strip direction
	var parked_at := (craft as Node3D).global_position
	if dn != null and dn.has_method("_put"):
		var inset := 40.0 if rtk_strip_arg != "" else 0.0   # v1.7: a named strip: park 40 m in from its end so the tail wheels stand on the strip too (the Bombard hung its rear pair off end A of the 1,100 m strip)
		dn.call("_put", craft, Vector3(rtk_s_start.x + rtk_s_dir.x * inset, 0.0, rtk_s_start.z + rtk_s_dir.z * inset), yaw)   # the game's own parking call (what _park uses at load)
		notes.append("craft laid on the strip with DesertGame._put (the game's own parking call), from %s" % str(parked_at.round()))
	else:
		notes.append("no DesertGame._put: craft NOT moved, flown from where the game parks it %s" % str(parked_at.round()))
		rtk_s_start = parked_at
		rtk_s_dir = -(craft as Node3D).global_basis.z
		rtk_s_dir.y = 0.0
		rtk_s_dir = rtk_s_dir.normalized()
	_place_body(craft.to_global(craft.board_anchor))   # setup: the body at the door so the craft is not 'far' (the desert does not tick far empty craft)
	craft.set_meta("desert_still_v66", 0)   # setup: the game's idle rule (demo._desert_idle_v66) stops ticking an empty craft that has stood still 90 ticks; it must tick again at its new place (supports, landed) before boarding
	craft.set_meta("desert_settle_v66", 0)
	var ok_ground := false
	for i in 20:
		await RI.frames(self, 30)
		var sp := (craft as Node3D).get_world_3d().direct_space_state
		var p: Vector3 = craft.global_position
		var hit := sp.intersect_ray(PhysicsRayQueryParameters3D.create(p + Vector3.UP * 5.0, p + Vector3.DOWN * 30.0, 1 | 4, [craft.get_rid()]))
		if i % 3 == 0:
			_log("settle %d: ray hit %s, supports %d, landed %s, far %s, still %s, craft y %.2f, player %s" % [i, str(not hit.is_empty()), int(craft.support_count()), str(craft.landed), str(craft.get_meta("desert_far_v66", "-")), str(craft.get_meta("desert_still_v66", "-")), p.y, str(game.player.global_position.round())])
		if not hit.is_empty() and rtk_fstate() == "flight" and bool(craft.landed) and int(craft.support_count()) == 4 and not bool(craft.occupied) and not rtk_stop_done:
			rtk_stop_done = true   # setup (gravel strip, cloud 10 Dec): the new ground's collision came up a tick after the teleport, the empty craft ticked with no contact and went 'flight' while standing on four supports: the controller's own stop() parks it
			notes.append("craft.stop() (the controller's own parking call) after the teleport: flight_state was 'flight' on four supports before the terrain collision was ready")
			craft.call("stop")
		if not hit.is_empty() and bool(craft.can_exit()):   # an empty craft that has stood still is not ticked by the game (its supports stay stale until someone is seated): ground under it is all that is asked here
			ok_ground = true
			break
	_log("craft placed: pos %s yaw %.1f deg, flight_state %s landed %s supports %d, terrain collision under it %s, ground y %.2f" % [str((craft as Node3D).global_position.snapped(Vector3.ONE * 0.1)), rad_to_deg(yaw), rtk_fstate(), str(craft.landed), int(craft.support_count()), str(ok_ground), Terrain.height_at(rtk_s_start.x, rtk_s_start.z)])
	if not ok_ground:
		_finish("FAIL", "BLOCKED: the craft on the strip never stood on its four supports (flight_state %s, supports %d, pos %s, ground %.1f): no terrain collision or craft not ticked there" % [rtk_fstate(), int(craft.support_count()), str((craft as Node3D).global_position.round()), Terrain.height_at(rtk_s_start.x, rtk_s_start.z)])
		return
	_where = "board"
	if not await _board():
		_finish("FAIL", "BLOCKED: boarding failed: seat %s mode %s message '%s'" % [str(game.possession.seat), str(game.possession.mode), str(game.possession.message)])
		return
	await RI.frames(self, 90)
	if rtk_fstate() != "parked" or int(craft.support_count()) != 4:
		_finish("FAIL", "BLOCKED: seated on the strip but not standing on four supports: flight_state %s, supports %d, landed %s, up.dot %.3f, pos %s" % [rtk_fstate(), int(craft.support_count()), str(craft.landed), (craft.global_basis.y as Vector3).dot(Vector3.UP), str((craft as Node3D).global_position.round())])
		return
	rtk_log_line("seated")
	_log("seated (%s): flight_state %s, rt69 %s" % [board_tier, rtk_fstate(), str(rtk_rt())])
	await RI.frames(self, 60)
	rtk_pitch0_deg = rad_to_deg(pitch_rad())
	_log("parked nose %+.2f deg, ground pitch along the strip %+.2f deg" % [rtk_pitch0_deg, float(rtk_strip.slope_signed_deg)])
	match row:
		"rt_takeoff", "rt_boost_noshift": await rtk_row_takeoff()
		"rt_boost_takeoff": await rtk_row_boost()
		"rt_handsoff": await rtk_row_handsoff()
		"rt_abort": await rtk_row_abort()
		"rt_land": await rtk_row_land()


func rtk_hold_key(k: int, on: bool) -> void:
	RI.key(k, on)
	if on:
		if not held.has(k): held.append(k)
	else:
		held.erase(k)


func rtk_log_line(tag: String) -> void:
	var r := rtk_rt()
	_log("%s t %.1f d %.0f m spd %.1f (fly %.1f vs %.1f) h %.2f rot %.1f deg thr %.2f load %.2f nose %+.1f aoa %+.1f state %s layer %d mask %d msg '%s'" % [tag, rtk_secs(), rtk_along(), rtk_gspeed(), float(r.get("fly", 0.0)), float(r.get("vs", 0.0)), float(r.get("h", 0.0)),
		rad_to_deg(float(r.get("rot", 0.0))), float(r.get("thr", 0.0)), float(r.get("load", 0.0)), rad_to_deg(pitch_rad()), float(rtk_sfm().get("aoa", r.get("aoa", 0.0))), rtk_fstate(), int(craft.collision_layer), int(craft.collision_mask), str(craft.get("flight_message"))])


# ---- rt_takeoff ----------------------------------------------------------------------------------------------------------------------------------------
func rtk_row_takeoff() -> void:
	rtk_shift = false
	var res := await rtk_takeoff_run(false)
	if row in ["rt_takeoff", "rt_boost_noshift"] and rtk_strip_arg != "" and control == "" and bool(res.get("ok", false)):
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(rtk_basedir) if rtk_basedir.begins_with("user://") else rtk_basedir)
		var bf := FileAccess.open("%s/rtk_base_%s.txt" % [rtk_basedir, rtk_craft_arg], FileAccess.WRITE)   # the no-Shift figure, for rt_boost_takeoff's fallback
		if bf != null:
			bf.store_string("%.1f %.2f %.1f\n" % [float(res.d), float(res.t), float(res.spd)])
			bf.close()
	if row == "rt_boost_noshift":
		var BO = load("res://fps/v69/boost/boost.gd")
		var b := rtk_bo
		rtk_chk("RT-BOOST-NEVER", bool(res.get("ok", false)) and float(b.burn_s) == 0.0 and int(b.push_ticks) == 0 and float(b.min_bar) > 0.999 and String(b.word) == "" and BO.on(),
			"boost switch on (%s), Shift never pressed: boost_active true for %.2f s on the roll, boost module push ticks on the roll %d, lowest bar %.3f (end %.3f), HUD boost word seen '%s', largest module push %.2f g" % [str(BO.on()), float(b.burn_s), int(b.push_ticks), float(b.min_bar), float(b.bar_end), String(b.word), float(b.g_max)])
	_finish("PASS", "")


## One takeoff pass from where the craft stands parked at the strip start: W (and Shift when `shift`) down, the pilot's pull at 1.05 x flying speed, lift-off, 3 s of climb.
## Returns {lift, ok (a genuine handover), d, t, spd}; the checks are in rtk_checks (names prefixed with rtk_tag); rtk_bo holds the boost measurements of this pass.
func rtk_takeoff_run(shift: bool) -> Dictionary:
	var BO = load("res://fps/v69/boost/boost.gd") if ResourceLoader.exists("res://fps/v69/boost/boost.gd") else null
	var bo_push0 := int(BO.stats.roll) if BO != null else 0
	var bo_ticks := 0          # roll ticks with the controller's boost_active true
	var bo_word := ""          # the HUD word seen (flight_message starting with the label)
	var bo_min_bar := 1.0
	var bo_rot_pre := 0.0      # largest |rt69.rot| before the pilot's pull began
	var pull_seen := false
	var bo_g_max := 0.0
	var bo_first_t := -1.0
	var bo_msgs: Array = []    # the HUD flight line during the burn, one sample a second
	var res := {"lift": false, "ok": false, "d": 0.0, "t": 0.0, "spd": 0.0}
	_where = "nohop"
	var y0 := (craft as Node3D).global_position.y
	await RI.tap(self, KEY_SPACE, 4)
	await RI.frames(self, 120)
	var y1 := (craft as Node3D).global_position.y
	rtk_chk("RT-NOHOP", rtk_fstate() == "parked" and absf(y1 - y0) < 0.2 and not rtk_rolling(), "after Space and 2 s: flight_state %s, height change %+.3f m, roll %s, msg '%s'" % [rtk_fstate(), y1 - y0, str(rtk_rolling()), str(craft.get("flight_message"))])
	_where = "roll"
	var start_pos: Vector3 = (craft as Node3D).global_position
	var RT = load("res://fps/v69/rolltakeoff/rolltakeoff.gd")
	var st0: Dictionary = (RT.stats as Dictionary).duplicate()
	rtk_t_frames = 0
	rtk_hold_key(KEY_W, true)
	if shift:
		rtk_hold_key(KEY_SHIFT, true)   # the same way as W: a real key event; input_router maps the action "boost" to KEY_SHIFT
	var spd_at: Array = []
	var roll_seen := false
	var rolls_checked := false
	var h_max := 0.0
	var under_n := 0
	var under_bad := 0
	var bad_first := ""
	var bad_worst := 0.0
	var pulling := false
	var pull_t := -1.0
	var pull_d := 0.0
	var lift := false
	var reason := ""
	var lo_spd := 0.0
	var fly := 0.0
	var vs := 0.0
	var lift_y := 0.0
	var lift_spd := 0.0
	var lift_t := 0.0
	var lift_d := 0.0
	var lift_pos := Vector3.ZERO
	var rolls_detail := ""
	var rolls_ok := false
	var moved := false
	var gain_done := false
	var ring: Array = []
	var fwd_logged := false
	while rtk_t_frames < 6000:
		await rtk_tick()
		var r := rtk_rt()
		var spd := rtk_gspeed()
		if bool(r.get("roll", false)) and rtk_fstate() == "parked":
			if bool(craft.boost_active):
				bo_ticks += 1
				if bo_first_t < 0.0: bo_first_t = rtk_secs()
			bo_min_bar = minf(bo_min_bar, float(craft.boost_charge))
			var fm := String(craft.get("flight_message"))
			if bool(craft.boost_active) and bo_ticks % 60 == 1:
				bo_msgs.append(fm.substr(0, 60))
			if bo_word == "" and BO != null and fm.contains(" · ") and (fm.begins_with("AFTERBURNER") or fm.begins_with("LONG BURN") or fm.begins_with("DASH") or fm.begins_with("BOOST")):
				bo_word = fm
			if craft.has_meta("bo69"):
				bo_g_max = maxf(bo_g_max, float((craft.get_meta("bo69") as Dictionary).get("g", 0.0)))
			if not pull_seen:
				bo_rot_pre = maxf(bo_rot_pre, absf(float(r.get("rot", 0.0))))
		if bool(r.get("roll", false)):
			roll_seen = true
			rtk_rt_roll_ticks += 1
			fly = float(r.get("fly", fly))
			vs = float(r.get("vs", vs))
			h_max = maxf(h_max, float(r.get("h", 0.0)))
			if spd > 1.0: moved = true
			if spd < vs and rtk_fstate() == "parked":
				under_n += 1
				if float(r.get("h", 0.0)) > 0.05:
					under_bad += 1
					bad_worst = maxf(bad_worst, float(r.get("h", 0.0)))
					if bad_first == "":
						bad_first = "first at t %.2f s, %.0f m along, speed %.1f m/s (vs %.1f), h %.2f m" % [rtk_secs(), rtk_along(), spd, vs, float(r.get("h", 0.0))]
		ring.append("t %.3f fs %s rt.v %s h %.2f rot %.1f load %.2f aoa %+.1f y %.2f vel %s" % [rtk_secs(), rtk_fstate(), str(((r.v as Vector3).snapped(Vector3.ONE * 0.1)) if r.has("v") else "-"), float(r.get("h", 0.0)), rad_to_deg(float(r.get("rot", 0.0))), float(r.get("load", 0.0)), float(r.get("aoa", 0.0)), (craft as Node3D).global_position.y, str((craft.velocity as Vector3).snapped(Vector3.ONE * 0.1))])
		if ring.size() > 8:
			ring.pop_front()
		if bool(r.get("roll", false)) and spd > 5.0 and not fwd_logged:   # the module's own forward rays (blocked()): what is in front of the nose, by name
			var hw := 1.0
			var front := 1.0
			var top := 0.0
			for gp in craft.gear:
				hw = maxf(hw, absf((gp as Vector3).x))
				front = maxf(front, -(gp as Vector3).z)
				top = maxf(top, (gp as Vector3).y)
			var spc := (craft as Node3D).get_world_3d().direct_space_state
			var dirv: Vector3 = r.v / spd
			for xo in [-hw - 1.0, 0.0, hw + 1.0]:
				var a0: Vector3 = (craft as Node3D).global_position + (craft as Node3D).global_basis * Vector3(xo, top + 1.2, 0.0)
				var hh := spc.intersect_ray(PhysicsRayQueryParameters3D.create(a0, a0 + dirv * (front + 2.0 + spd / 60.0), 1 | 2 | 4, [craft.get_rid()]))
				if not hh.is_empty() and float(hh.normal.y) < 0.7:
					fwd_logged = true
					var dn3 := get_first_node_in_group("desert_map_v66")
					var tinfo := "not a terrain tile"
					if dn3 != null and dn3.get("collide") != null:
						for tk in dn3.collide.tiles.keys():
							if dn3.collide.tiles[tk] == hh.collider:
								tinfo = "TERRAIN TILE %s at origin %s" % [str(tk), str((hh.collider as Node3D).global_position.round())]
					var hc := hh.collider as Node
					_log("forward-ray collider: %s; parent %s; groups %s; meta %s" % [tinfo, str(hc.get_parent().name), str(hc.get_groups()), str(hc.get_meta_list())])
					_log("FORWARD RAY HIT at t %.2f s, %.0f m along, %.1f m/s: x %.1f collider %s (%s) layer %d at %s, dist %.1f m, normal %s, craft ground y %.2f, hit y %.2f" % [rtk_secs(), rtk_along(), spd, xo, str((hh.collider as Node).name), (hh.collider as Node).get_class(), int((hh.collider as CollisionObject3D).collision_layer), str((hh.position as Vector3).round()), a0.distance_to(hh.position), str((hh.normal as Vector3).snapped(Vector3.ONE * 0.01)), Terrain.height_at(a0.x, a0.z), float(hh.position.y)])
					break
		if rtk_t_frames % 60 == 0 and rtk_t_frames <= 180:
			spd_at.append(spd)
		if rtk_t_frames % 120 == 0:
			rtk_log_line("roll")
		if not gain_done and spd > 8.0 and spd < 30.0 and rtk_rolling():
			gain_done = true   # the stick gain cannot be measured parked (the parked tick eats the demand): measure it rolling, then send the same pull back
			gain = 0.0
			await calibrate_pitch()
			RI.look(Vector2(0, 30.0))
		if rtk_t_frames == 180 and not rolls_checked:
			rolls_checked = true
			rolls_ok = roll_seen and spd_at.size() == 3 and float(spd_at[2]) > float(spd_at[1]) and float(spd_at[1]) > float(spd_at[0]) and rtk_fstate() == "parked"
			rolls_detail = "3 s after W: roll %s, speed at 1/2/3 s %s m/s, flight_state %s, lever %.2f" % [str(roll_seen), str(spd_at.map(func(v): return snappedf(float(v), 0.1))), rtk_fstate(), float(craft.throttle)]
			rtk_chk("RT-ROLLS", rolls_ok, rolls_detail)
		if rtk_fstate() == "flight":
			lift = true
			if shift:
				rtk_hold_key(KEY_SHIFT, false)   # held until lift-off
			lift_pos = (craft as Node3D).global_position
			lift_y = lift_pos.y
			lift_spd = (craft.velocity as Vector3).length()
			lift_t = rtk_secs()
			lift_d = rtk_along()
			for ln in ring:
				_log("pre-handover " + String(ln))
			var dn2 := get_first_node_in_group("desert_map_v66")
			var cp: Vector3 = lift_pos
			var sp2 := (craft as Node3D).get_world_3d().direct_space_state
			var gh := sp2.intersect_ray(PhysicsRayQueryParameters3D.create(cp + Vector3.UP * 3.0, cp + Vector3.DOWN * 12.0, 1 | 4, [craft.get_rid()]))
			var tl := ""
			if dn2 != null and dn2.get("collide") != null:
				var cl = dn2.get("collide")
				tl = "tile %s built %s, tiles %s" % [str(cl.tile_of(cp.x, cp.z)), str(cl.tiles.has(cl.tile_of(cp.x, cp.z))), str(cl.tiles.keys())]
			_log("handover ground probe at %s: ray down hit %s (y %s), terrain height %.2f, %s, RollV69 stats %s" % [str(cp.round()), str(not gh.is_empty()), str(snappedf(float(gh.position.y), 0.01)) if not gh.is_empty() else "-", Terrain.height_at(cp.x, cp.z), tl, str(load("res://fps/v69/rolltakeoff/rolltakeoff.gd").stats)])
			break
		if rtk_fstate() not in ["parked", "flight"] or String(craft.get("crash_state")) != "" or cstate() != "ok":
			reason = "left the roll: flight_state %s, crash_state '%s', state %s" % [rtk_fstate(), str(craft.get("crash_state")), cstate()]
			break
		if moved and not rtk_rolling() and spd < 0.4:
			reason = "rolled to a stop (lever %.2f) at %.0f m, h %.2f" % [float(craft.throttle), rtk_along(), float(r.get("h", 0.0))]
			break
		if rtk_along() > rtk_strip_len + 2500.0:
			reason = "ran %.0f m (strip %.0f m + 2.5 km) without lifting off, speed %.1f, fly %.1f" % [rtk_along(), rtk_strip_len, spd, fly]
			break
		# the pilot's pull: nose to about 11 deg (the tail strikes at 14) once at 1.05 x flying speed; let it down again if the speed bleeds under 0.95 x
		if fly > 0.0:
			if not pulling and spd >= 1.05 * fly:
				pulling = true
				pull_seen = true
				pull_t = rtk_secs()
				pull_d = rtk_along()
				_log("pull starts at t %.1f s, %.0f m along, %.1f m/s (fly %.1f)" % [pull_t, pull_d, spd, fly])
			elif pulling and spd < 0.95 * fly:
				pulling = false
				_log("pull released at t %.1f s: speed %.1f under 0.95 x fly %.1f" % [rtk_secs(), spd, fly])
			servo(rtk_pitch0_deg + 11.0 if pulling else rtk_pitch0_deg)
		lo_spd = spd
	var wall := rtk_secs()
	if shift:
		rtk_hold_key(KEY_SHIFT, false)
	rtk_bo = {"burn_s": bo_ticks / 60.0, "push_ticks": (int(BO.stats.roll) - bo_push0) if BO != null else 0, "word": bo_word, "bar_end": float(craft.boost_charge), "min_bar": bo_min_bar, "rot_pre": bo_rot_pre, "g_max": bo_g_max, "first_t": bo_first_t, "msgs": bo_msgs, "active_now": bool(craft.boost_active)}
	var st1: Dictionary = RT.stats
	var by_handover: bool = int(st1.handover) > int(st0.handover) and int(st1.obstacle) == int(st0.obstacle) and int(st1.hard) == int(st0.hard)
	var how := "module stats since W: handover %d, obstacle %d, hard %d" % [int(st1.handover) - int(st0.handover), int(st1.obstacle) - int(st0.obstacle), int(st1.hard) - int(st0.hard)]
	var under_fly := lift and lift_spd < fly
	var vs_end := vs
	rtk_chk("RT-GROUND-UNDER-STALL", roll_seen and under_bad == 0, "%d ticks under stall speed %.1f m/s (rt69.vs), %d with h > 0.05 m, worst h %.2f m %s; largest h during the whole roll %.2f m" % [under_n, vs_end, under_bad, bad_worst, bad_first, h_max])
	rtk_chk("RT-LIFTOFF", lift and by_handover, ("reached flight (%s): run %.0f m (%.0f m past the strip start line, strip %.0f m), %.1f s, speed at lift-off %.1f m/s, rt69.fly %.1f, rt69.vs %.1f, largest h in the roll %.2f m, flight began under flying speed (thrown by terrain) %s, pull began at %.1f s / %.0f m" % [
		how, lift_d, lift_d, rtk_strip_len, lift_t, lift_spd, fly, vs_end, h_max, str(under_fly), pull_t, pull_d]) if lift else ("never reached flight in %.1f s: %s (%s); furthest %.0f m, last speed %.1f, fly %.1f vs %.1f, largest h %.2f m, pull started %s" % [wall, reason if reason != "" else "sim limit", how, rtk_along(), lo_spd, fly, vs_end, h_max, str(pull_t >= 0.0)]))
	_log("TAKEOFF SUMMARY: run %.0f m, %.1f s, lift-off %.1f m/s, fly %.1f, vs %.1f, max h in roll %.2f, under fly %s, strip %.0f m" % [lift_d, lift_t, lift_spd, fly, vs_end, h_max, str(under_fly), rtk_strip_len])
	if not lift or not by_handover:
		rtk_chk("RT-CLIMB", false, "no genuine lift-off (%s), nothing to climb" % how)
		res.lift = lift
		return res
	_where = "climb"
	var px = craft.get("cp66_proxy")
	_log("handover probe: proxy %s in tree %s, craft in tree %s, proxy space valid %s, craft space valid %s, craft layer %d mask %d, desrise %s craftproxy %s" % [str(px), str(px != null and is_instance_valid(px) and (px as Node).is_inside_tree()), str((craft as Node).is_inside_tree()),
		str(px != null and is_instance_valid(px) and PhysicsServer3D.body_get_space((px as CollisionObject3D).get_rid()).is_valid()), str(PhysicsServer3D.body_get_space((craft as CollisionObject3D).get_rid()).is_valid()), int(craft.collision_layer), int(craft.collision_mask), str(craft.has_meta("desrise_v66")), str(craft.has_meta("craftproxy_v66"))])
	var aoa_max := 0.0
	var stalled := false
	var n := 0
	for f in 180:
		var a := float(rtk_sfm().get("aoa", 0.0))
		var nose := rad_to_deg(pitch_rad())
		servo(clampf(nose + (8.0 - a) * 0.6, nose - 3.0, nose + 3.0))   # hold about 8 deg angle of attack (the mouse, real events)
		await rtk_tick()
		if f == 3:
			_log("sf69 stats after handover: %s" % str(load("res://fps/v69/stallflight/stallflight.gd").stats))
		if f < 12:
			_log("hv f %d vel %s y %.2f agl %.2f nose %+.1f aoa %+.1f crash '%s' state %s msg '%s'" % [f, str((craft.velocity as Vector3).snapped(Vector3.ONE * 0.1)), (craft as Node3D).global_position.y, agl(), rad_to_deg(pitch_rad()), float(rtk_sfm().get("aoa", 0.0)), str(craft.get("crash_state")), cstate(), str(craft.get("flight_message"))])
		aoa_max = maxf(aoa_max, float(rtk_sfm().get("aoa", 0.0)))
		if bool(rtk_sfm().get("stalled", false)): stalled = true
		if f % 60 == 0:
			rtk_log_line("climb")
		if String(craft.get("crash_state")) != "" or cstate() != "ok":
			break
		n += 1
	var gain_y := (craft as Node3D).global_position.y - lift_y
	rtk_chk("RT-CLIMB", gain_y > 3.0 and String(craft.get("crash_state")) == "" and not stalled and cstate() == "ok" and rtk_fstate() == "flight", "3 s after lift-off: %+.1f m over the lift-off point (needs > 3), crash_state '%s', state %s, stalled %s, flight_state %s, speed %.1f m/s, AoA now %+.1f (max %+.1f), sf69 present %s" % [gain_y, str(craft.get("crash_state")), cstate(), str(stalled), rtk_fstate(), (craft.velocity as Vector3).length(), float(rtk_sfm().get("aoa", 0.0)), aoa_max, str(not rtk_sfm().is_empty())])
	var rtk_far: float = maxf(absf(craft.global_position.x), absf(craft.global_position.z))
	rtk_chk("RT-INSIDE-MAP", rtk_far < 5800.0, "the row ended %.0f m from the map centre on its far axis (edge check at 5,800 m)" % rtk_far)
	rtk_hold_key(KEY_W, false)
	res.lift = true
	res.ok = true
	res.d = lift_d
	res.t = lift_t
	res.spd = lift_spd
	return res


# ---- rt_boost_takeoff ----------------------------------------------------------------------------------------------------------------------------------
## The no-Shift figure. A same-process baseline (take off, re-park at the strip start with DesertGame._put + the controller's stop(), take off again) was tried on 10 Dec
## and is NOT reliable: the craft re-parked from flight kept its stall-flight / roll state and flew off (67 km/s, 6.7 km away, no supports). So the figure is read from the file the
## rt_boost_noshift row of the same craft on the same strip writes (same env, same code path, no Shift): run that row first, in the same batch.
func rtk_row_boost() -> void:
	var BO = load("res://fps/v69/boost/boost.gd")
	var want_cut := 0.04 if rtk_actor_id() == "longsword" else 0.08
	var spec: Dictionary = BO.spec(rtk_actor_id())
	var word := String(spec.get("label", ""))
	var how := "baseline = the no-Shift figure of the rt_boost_noshift row of this craft on this strip, same batch (file)"
	var base := {"ok": false}
	var path := "%s/rtk_base_%s.txt" % [rtk_basedir, rtk_craft_arg]
	var bf := FileAccess.open(path, FileAccess.READ) if FileAccess.file_exists(path) else null
	if bf != null:
		var parts := bf.get_as_text().strip_edges().split(" ")
		base = {"ok": true, "lift": true, "d": float(parts[0]), "t": float(parts[1]), "spd": float(parts[2])}
		how += " " + path
	else:
		how = "NO BASELINE FILE " + path + " (run rt_boost_noshift for this craft first)"
	_log("BOOST baseline: " + how + ": run %.0f m, %.1f s, lift-off %.1f m/s" % [float(base.get("d", 0.0)), float(base.get("t", 0.0)), float(base.get("spd", 0.0))])
	rtk_shift = true
	var res := await rtk_takeoff_run(true)
	var b := rtk_bo
	var base_d := float(base.get("d", 0.0))
	var cut := 1.0 - float(res.get("d", 0.0)) / maxf(1.0, base_d)
	rtk_chk("RT-BOOST-BURNED", bool(res.get("lift", false)) and float(b.burn_s) >= 1.0 and int(b.push_ticks) >= 30 and BO.on(),
		"Shift held W-down to lift-off: the controller's boost_active true %.2f s on the roll (first at %.2f s), module push applied on %d roll ticks (largest push %.2f g, table %.1f g), bar %.2f at the end of the roll (lowest %.2f), HUD word seen '%s' (expected '%s'); the roll's HUD line during the burn, 1 s samples: %s" % [float(b.burn_s), float(b.first_t), int(b.push_ticks), float(b.g_max), float(spec.get("add_g", 0.0)), float(b.bar_end), float(b.min_bar), String(b.word), word, str(b.msgs)])
	rtk_chk("RT-BOOST-WORD", String(b.word).begins_with(word + " · ") and String(b.word).contains("flying speed"),
		"v1.7: the roll's HUD line during the burn reads '%s' (wants the boost word '%s' first and the flying speed still on it)" % [String(b.word), word])
	rtk_chk("RT-BOOST-SHORTER", bool(res.get("ok", false)) and bool(base.get("ok", false)) and cut >= want_cut,
		"run to lift-off with Shift %.0f m / %.1f s (lift-off %.1f m/s) vs without %.0f m / %.1f s (lift-off %.1f m/s): %.1f %% shorter, %.1f s quicker (needs %.0f %%); %s" % [float(res.get("d", 0.0)), float(res.get("t", 0.0)), float(res.get("spd", 0.0)), base_d, float(base.get("t", 0.0)), float(base.get("spd", 0.0)), cut * 100.0, float(base.get("t", 0.0)) - float(res.get("t", 0.0)), want_cut * 100.0, how])
	rtk_chk("RT-BOOST-NO-ASSIST", bool(res.get("lift", false)) and float(b.rot_pre) < 1e-3,
		"largest rt69.rot before the pilot's pull began %.5f rad (%.3f deg) with the boost burning (module nose assist would show here)" % [float(b.rot_pre), rad_to_deg(float(b.rot_pre))])
	_finish("PASS", "")


# ---- rt_moth_dash --------------------------------------------------------------------------------------------------------------------------------------
var rtk_far_max := 0.0
var rtk_moth_how := "w"   # --moth=driver|w|wshift

func rtk_skip(why: String) -> void:
	print("RI-ROLLTAKEOFF-%s[%s]: SKIP %s%s" % [row.to_upper(), rtk_craft_arg, why, (" control=" + control) if control != "" else ""])
	done = true
	if game != null:
		RI.release_all(held + [KEY_W, KEY_S, KEY_Q, KEY_SPACE, KEY_E, KEY_SHIFT, KEY_Z])
	quit(0)


func rtk_moth_state() -> String:
	var dm = craft.get("dropmode_v65")
	return "flight_state %s, crash_state '%s', state %s, dropmode %s, plane_mode %s, landed %s, supports %d, occupied %s, AGL %.0f, speed %.1f, pos %s, msg '%s'" % [rtk_fstate(), str(craft.get("crash_state")), cstate(), str(dm.mode) if dm != null else "-", str(craft.plane_mode()) if craft.has_method("plane_mode") else "-", str(craft.landed), int(craft.support_count()), str(craft.occupied), agl(), speed(), str((craft as Node3D).global_position.round()), str(craft.get("flight_message"))]


## One physics frame of level flight the pilot's way (the driver's servo on the mouse, W held), with the far-edge bookkeeping.
func rtk_moth_tick(hold_agl: float) -> void:
	servo(alt_pitch(hold_agl))
	await rtk_tick()
	rtk_far_max = maxf(rtk_far_max, maxf(absf(craft.global_position.x), absf(craft.global_position.z)))


## Yaw (mouse, real events; the sign is learned) in HOVER until the nose is within 15 deg of the nearest map corner: 8 km of room.
func rtk_face_corner(hold_agl: float = -1.0) -> void:
	_where = "face corner"
	var sgn := 1.0
	var f := 0
	var a0 := INF
	var ang := 0.0
	for burst in 900:
		var p: Vector3 = craft.global_position
		var h: Vector3 = -(craft.global_basis.z as Vector3)
		h.y = 0.0
		h = h.normalized()
		var best := Vector3.ZERO
		var best_d := -2.0
		for c in [Vector3(1, 0, 1), Vector3(1, 0, -1), Vector3(-1, 0, 1), Vector3(-1, 0, -1)]:
			var to: Vector3 = Vector3(c.x * 6000.0 - p.x, 0.0, c.z * 6000.0 - p.z).normalized()
			if to.dot(h) > best_d:
				best_d = to.dot(h)
				best = to
		ang = h.signed_angle_to(best, Vector3.UP)
		if absf(ang) < deg_to_rad(8.0):
			break
		if burst % 40 == 0:
			if absf(ang) > a0 + deg_to_rad(2.0):
				sgn = -sgn
			a0 = absf(ang)
		RI.look(Vector2(sgn * signf(ang) * -minf(20.0, maxf(4.0, absf(rad_to_deg(ang)) * 0.5)), 0.0))
		if hold_agl > 0.0:
			servo(alt_pitch(hold_agl))
		await rtk_tick()
		f += 1
		if cstate() != "ok":
			break
	for k in 90:
		if hold_agl > 0.0:
			servo(alt_pitch(hold_agl))
		await rtk_tick()
	_log("face corner: %d frames, heading off the corner %+.0f deg, at %s" % [f, rad_to_deg(ang), str((craft as Node3D).global_position.round())])


func rtk_row_moth() -> void:
	_where = "moth seat"
	Eng = load("res://fps/v66/enginedmg/engines.gd")   # the driver's _hull_note needs it (null here it is a Nil.has script error on every hull drop, as in rt_land)
	var dm0 = craft.get("dropmode_v65")
	_log("MOTH found: actor %s, name %s, pos %s, %s; tuning maximum %s boostMaximum %s boostDuration %s boostRecharge %s boostEnabled %s" % [rtk_actor_id(), String(craft.name), str((craft as Node3D).global_position.round()), rtk_moth_state(), str(craft.tuning.get("maximum")), str(craft.tuning.get("boostMaximum")), str(craft.tuning.get("boostDuration")), str(craft.tuning.get("boostRecharge")), str(craft.tuning.get("boostEnabled"))])
	if dm0 == null:
		notes.append("the Moth has no dropmode_v65 state: treated as already in forward flight when it flies")
	start_pos = (craft as Node3D).global_position
	_place_body(craft.to_global(craft.board_anchor))   # setup: the body at the door (the driver's own step)
	craft.set_meta("desert_still_v66", 0)
	craft.set_meta("desert_settle_v66", 0)
	var ok_g := false
	for i in 20:   # as the strip rows: wait until the terrain collision is under it, and park it with the controller's own stop() if it ticked 'flight' on four supports before that
		await RI.frames(self, 30)
		var spm := (craft as Node3D).get_world_3d().direct_space_state
		var pm: Vector3 = craft.global_position
		var hm := spm.intersect_ray(PhysicsRayQueryParameters3D.create(pm + Vector3.UP * 5.0, pm + Vector3.DOWN * 30.0, 1 | 4, [craft.get_rid()]))
		if not hm.is_empty() and rtk_fstate() == "flight" and bool(craft.landed) and int(craft.support_count()) == 4 and not bool(craft.occupied):
			notes.append("Moth: craft.stop() before boarding (flight_state was 'flight' on four supports)")
			craft.call("stop")
		if not hm.is_empty() and bool(craft.can_exit()):
			ok_g = true
			break
	_log("moth before boarding: ground ok %s, heading %.0f deg (compass), %s" % [str(ok_g), fposmod(rad_to_deg(atan2(-(craft.global_basis.z as Vector3).x, (craft.global_basis.z as Vector3).z)), 360.0), rtk_moth_state()])
	if not await _board():
		rtk_skip("the Moth could not be seated: possession.enter(craft) refused / E at the door failed (seat %s mode %s message '%s'); state left: %s" % [str(game.possession.seat), str(game.possession.mode), str(game.possession.message), rtk_moth_state()])
		return
	await RI.frames(self, 60)
	if rtk_fstate() == "flight" and bool(craft.landed) and int(craft.support_count()) == 4:
		craft.call("stop")   # the controller's own parking call, as on the strip rows
		notes.append("Moth: craft.stop() after boarding (flight_state was 'flight' on four supports)")
		await RI.frames(self, 30)
	_log("moth seated: " + rtk_moth_state())
	_where = "moth lift"
	if rtk_moth_how == "driver":   # the driver's own lift-off (Space, hands off): the Moth has no HOVER mode in this tree and falls back onto the ground (cloud 10 Dec)
		if not await _lift_off():
			rtk_skip("seated, but Space never lifted the Moth (driver _lift_off: 6 tries x 3 s, W not held); state left: %s" % rtk_moth_state())
			return
	else:   # a pilot's start: Space (take off), W at once, optionally Shift (STALLFLIGHT's kick to 80 % of stall speed) until the burn ends
		rtk_hold_key(KEY_W, true)
		if rtk_moth_how == "wshift":
			rtk_hold_key(KEY_SHIFT, true)
		await RI.tap(self, KEY_SPACE, 4)
		for f in 90:
			await rtk_tick()
			if f % 30 == 0:
				_log("moth start t %.1f: %s" % [f / 60.0, rtk_moth_state()])
	_log("moth off the ground: " + rtk_moth_state())
	if dm0 != null:
		if not await _rise(150.0):
			rtk_skip("the Moth left the ground but did not climb to 150 m AGL; state left: %s" % rtk_moth_state())
			return
		await rtk_face_corner()
	_where = "moth to flight"
	var top := float(craft.tuning.get("maximum", 100.0))
	var flying := false
	for attempt in 3:
		if await to_flight(maxf(40.0, 0.6 * top), 150.0):
			flying = true
			break
		_log("moth to_flight try %d failed: %s" % [attempt, rtk_moth_state()])
		if cstate() != "ok":
			break
	var dmx = craft.get("dropmode_v65")
	if not flying or (dmx != null and String(dmx.mode) != "flight"):
		rtk_skip("the Moth did not reach forward flight by real input (Z, W, mouse level) after 3 tries; state left: %s" % rtk_moth_state())
		return
	rtk_hold_key(KEY_SHIFT, false)
	await rtk_face_corner(150.0)
	var vs := float(rtk_sfm().get("vs", 0.0))
	_log("moth in FLIGHT: vs %.1f m/s, top %.1f (boost top %.1f): %s" % [vs, float(craft.tuning.get("maximum", 0.0)), float(craft.tuning.get("boostMaximum", 0.0)), rtk_moth_state()])
	_where = "moth level"
	rtk_t_frames = 0
	for f in 360:   # 6 s of level flight: speed, height and the stall gauge settle (and it must be above its stall speed before the windows)
		await rtk_moth_tick(150.0)
		if cstate() != "ok":
			break
	var guard := 0
	while (speed() < 1.15 * maxf(vs, 1.0) or absf(agl() - 150.0) > 30.0) and guard < 1200 and cstate() == "ok":
		await rtk_moth_tick(150.0)
		guard += 1
	vs = float(rtk_sfm().get("vs", vs))
	if cstate() != "ok" or speed() < 1.05 * maxf(vs, 1.0):
		rtk_skip("the Moth flew but could not be held in level flight above its stall speed (speed %.1f, vs %.1f); state left: %s" % [speed(), vs, rtk_moth_state()])
		return
	var BO = load("res://fps/v69/boost/boost.gd")
	var spec: Dictionary = BO.spec("banshee")
	# window 1: no Shift, 2.5 s, same lever (W held)
	_where = "moth base window"
	var v0 := speed()
	for f in 150:
		await rtk_moth_tick(150.0)
	var v1 := speed()
	var gain_base := v1 - v0
	var base_active := bool(craft.boost_active)
	_log("moth WINDOW no Shift: %.1f -> %.1f m/s over 2.5 s (gain %+.1f), %s" % [v0, v1, gain_base, rtk_moth_state()])
	# let the speed settle, bar full
	for f in 240:
		await rtk_moth_tick(150.0)
		if f > 60 and float(craft.boost_charge) > 0.999 and bool(craft.boost_ready):
			break
	# window 2: Shift down 2.5 s (real key)
	_where = "moth dash"
	var push0 := int(BO.stats.flight)
	var v2 := speed()
	var ticks := 0
	var word := ""
	var last_active_t := -1.0
	var bar_end := 1.0
	var bar_hist: Array = []
	var shift_t0 := rtk_secs()
	rtk_hold_key(KEY_SHIFT, true)
	for f in 150:
		await rtk_moth_tick(150.0)
		if bool(craft.boost_active):
			ticks += 1
			last_active_t = rtk_secs() - shift_t0
		var fm := String(craft.get("flight_message"))
		if word == "" and fm.begins_with("DASH"):
			word = fm
		bar_end = float(craft.boost_charge)
		if f % 30 == 0:
			bar_hist.append("%.1fs:%s/%.2f" % [(rtk_secs() - shift_t0), str(bool(craft.boost_active)), bar_end])
	var v3 := speed()
	var gain_dash := v3 - v2
	var active_end := bool(craft.boost_active)
	rtk_hold_key(KEY_SHIFT, false)
	var pushes := int(BO.stats.flight) - push0
	_log("moth WINDOW Shift: %.1f -> %.1f m/s over 2.5 s (gain %+.1f); boost_active ticks %d (%.2f s), last active at %.2f s, bar %s, %s" % [v2, v3, gain_dash, ticks, ticks / 60.0, last_active_t, str(bar_hist), rtk_moth_state()])
	rtk_chk("RT-DASH-BURNED", ticks >= 60 and ticks <= 140 and bar_end < 0.5, "Shift held 2.5 s: boost_active true %.2f s (table %.1f s), last active at %.2f s of the 2.5 s, still active at the end %s, bar at the end %.2f, HUD word '%s', module push ticks %d" % [ticks / 60.0, float(spec.get("duration_s", 0.0)), last_active_t, str(active_end), bar_end, word, pushes])
	rtk_chk("RT-DASH-BURNED-STOPS", ticks > 0 and not active_end and last_active_t < 2.2 and pushes > 0 and word != "", "burn ended by itself (not by the key): last active %.2f s < 2.2, push ticks %d, HUD word '%s' (expected 'DASH')" % [last_active_t, pushes, word])
	rtk_chk("RT-DASH-FASTER", ticks > 0 and not base_active and (gain_dash - gain_base) >= 10.0 and gain_dash >= 1.5 * maxf(gain_base, 0.0) + 5.0, "speed gain over 2.5 s: with Shift %+.1f m/s (%.1f -> %.1f), without %+.1f m/s (%.1f -> %.1f), difference %+.1f (needs >= 10 and >= 1.5 x base + 5); lever W held in both" % [gain_dash, v2, v3, gain_base, v0, v1, gain_dash - gain_base])
	# refill: 6 s after the key came up
	_where = "moth refill"
	for f in 360:
		await rtk_moth_tick(150.0)
	rtk_chk("RT-DASH-REFILL", float(craft.boost_charge) > 0.99 and bool(craft.boost_ready) and not bool(craft.boost_active), "6 s after Shift came up: bar %.2f, ready %s, active %s (refill %.0f s)" % [float(craft.boost_charge), str(craft.boost_ready), str(craft.boost_active), float(spec.get("recharge_s", 0.0))])
	rtk_chk("RT-INSIDE-MAP", rtk_far_max < 5800.0 and cstate() == "ok", "farthest point from the map centre on either axis %.0f m (edge check 5,800 m); state %s" % [rtk_far_max, cstate()])
	rtk_hold_key(KEY_W, false)
	_finish("PASS", "")


# ---- rt_handsoff ---------------------------------------------------------------------------------------------------------------------------------------
func rtk_row_handsoff() -> void:
	_where = "handsoff"
	rtk_t_frames = 0
	rtk_hold_key(KEY_W, true)
	var rot_max := 0.0
	var h_max := 0.0
	var ended := ""
	var spd_max := 0.0
	var moved := false
	var yaw0 := rad_to_deg((craft as Node3D).global_rotation.y)
	while rtk_t_frames < 1500:
		await rtk_tick()
		var r := rtk_rt()
		if bool(r.get("roll", false)):
			rtk_rt_roll_ticks += 1
			rot_max = maxf(rot_max, absf(float(r.get("rot", 0.0))))
			h_max = maxf(h_max, float(r.get("h", 0.0)))
			moved = moved or rtk_gspeed() > 1.0
		spd_max = maxf(spd_max, rtk_gspeed())
		if rtk_t_frames % 180 == 0:
			rtk_log_line("handsoff")
		if rtk_fstate() != "parked":
			ended = "flight_state became %s" % rtk_fstate()
			break
		if String(craft.get("crash_state")) != "" or cstate() != "ok":
			ended = "crash_state '%s' state %s" % [str(craft.get("crash_state")), cstate()]
			break
		if rtk_along() > rtk_strip_len:
			ended = "left the strip end (%.0f m)" % rtk_along()
			break
	if ended == "":
		ended = "25 s"
	rtk_chk("RT-NO-ROTATE", rtk_rt_roll_ticks > 60 and rot_max < 1e-4, "%d rolling ticks, rt69.rot stayed 0 (max %.4f rad = %.3f deg), top speed %.1f m/s" % [rtk_rt_roll_ticks, rot_max, rad_to_deg(rot_max), spd_max])
	print("INFO hands-off end: %s after %.1f s, %.0f m along (strip %.0f m), speed %.1f m/s, stayed on wheels %s (flight_state %s), largest h %.2f m, nose %+.1f deg, heading drift %+.1f deg, crash_state '%s', state %s, rt69.fly %.1f" % [
		ended, rtk_secs(), rtk_along(), rtk_strip_len, rtk_gspeed(), str(rtk_fstate() == "parked"), rtk_fstate(), h_max, rad_to_deg(pitch_rad()), rad_to_deg((craft as Node3D).global_rotation.y) - yaw0, str(craft.get("crash_state")), cstate(), float(rtk_rt().get("fly", 0.0))])
	rtk_hold_key(KEY_W, false)
	_finish("PASS", "")


# ---- rt_abort ------------------------------------------------------------------------------------------------------------------------------------------
func rtk_row_abort() -> void:
	_where = "abort roll"
	rtk_t_frames = 0
	rtk_hold_key(KEY_W, true)
	var reached := false
	var v_peak := 0.0
	while rtk_t_frames < 6000:
		await rtk_tick()
		v_peak = maxf(v_peak, rtk_gspeed())
		if rtk_t_frames % 180 == 0:
			rtk_log_line("accelerate")
		if rtk_gspeed() >= 50.0:
			reached = true
			break
		if rtk_fstate() != "parked" or String(craft.get("crash_state")) != "":
			break
	var d_abort := rtk_along()
	var t_abort := rtk_secs()
	var v_abort := rtk_gspeed()
	_log("abort at t %.1f s, %.0f m along, %.1f m/s (reached 50: %s, flight_state %s)" % [t_abort, d_abort, v_abort, str(reached), rtk_fstate()])
	if not reached:
		rtk_chk("RT-STOPS", false, "never got to 50 m/s: peak %.1f m/s in %.1f s, flight_state %s, crash_state '%s' (the abort could not be tried)" % [v_peak, t_abort, rtk_fstate(), str(craft.get("crash_state"))])
		_finish("PASS", "")
		return
	_where = "abort brake"
	rtk_hold_key(KEY_W, false)
	rtk_hold_key(KEY_S, true)
	rtk_hold_key(KEY_Q, true)
	var f := 0
	var stopped := false
	while f < 3600:
		await rtk_tick()
		f += 1
		if f % 180 == 0:
			rtk_log_line("braking")
		if rtk_gspeed() < 0.05 and not rtk_rolling():
			stopped = true
			break
		if rtk_fstate() != "parked" or String(craft.get("crash_state")) != "":
			break
		if rtk_along() > rtk_strip_len + 250.0:
			_log("abort: still %.1f m/s at %.0f m along (strip %.0f m + 250): giving up" % [rtk_gspeed(), rtk_along(), rtk_strip_len])
			break
	rtk_hold_key(KEY_S, false)
	rtk_hold_key(KEY_Q, false)
	await RI.frames(self, 120)
	var sp := rtk_gspeed()
	var v_real := (craft.velocity as Vector3).length()
	var ce: bool = craft.can_exit()
	var why := ""
	if not ce:
		why = "can_exit() false: plane_mode %s flight_state %s landed %s speed %.2f supports %d up.dot %.4f (needs > 0.995)" % [str(craft.plane_mode()), rtk_fstate(), str(craft.landed), v_real, int(craft.support_count()), (craft.global_basis.y as Vector3).dot(Vector3.UP)]
	rtk_chk("RT-STOPS", rtk_fstate() == "parked" and not rtk_rolling() and v_real < 0.05 and ce, "after S+Q from %.1f m/s (%.0f m, %.1f s to stop; %.0f m along at rest): flight_state %s, rt69.roll %s, speed %.3f, can_exit %s%s, lever %.2f, crash_state '%s'" % [v_abort, rtk_along() - d_abort, f / 60.0, rtk_along(), rtk_fstate(), str(rtk_rolling()), v_real, str(ce), (" | " + why) if why != "" else "", float(craft.throttle), str(craft.get("crash_state"))])
	_finish("PASS", "")


# ---- --strip=cx,cz,compass_heading,len -----------------------------------------------------------------------------------------------------------------
## The given strip (the ridgefix package's convention: centre, heading 0 = -z clockwise). Flatness is measured with Terrain.height_at: 10 m samples on the centre line
## and on lines 10 / 20 / 28 m either side; bump = the largest height deviation from the centre-line mean over all of them.
func rtk_strip_from_arg(a: String) -> Dictionary:
	var p := a.split(",")
	var cx := float(p[0])
	var cz := float(p[1])
	var hd := float(p[2])
	var L := float(p[3])
	var dx := sin(deg_to_rad(hd))
	var dz := -cos(deg_to_rad(hd))
	var x0 := cx - dx * L / 2.0
	var z0 := cz - dz * L / 2.0
	var n := int(L / 10.0) + 1
	var hs := PackedFloat64Array()
	var mean := 0.0
	for i in n:
		var h := float(Terrain.height_at(x0 + dx * 10.0 * i, z0 + dz * 10.0 * i))
		hs.append(h)
		mean += h
	mean /= n
	var bump_c := 0.0
	var bump_all := 0.0
	var hmin := 1e9
	var hmax := -1e9
	for i in n:
		bump_c = maxf(bump_c, absf(hs[i] - mean))
		hmin = minf(hmin, hs[i])
		hmax = maxf(hmax, hs[i])
		for off: float in [-28.0, -20.0, -10.0, 10.0, 20.0, 28.0]:
			var h2 := float(Terrain.height_at(x0 + dx * 10.0 * i - dz * off, z0 + dz * 10.0 * i + dx * off))
			bump_all = maxf(bump_all, absf(h2 - mean))
	bump_all = maxf(bump_all, bump_c)
	var slope := rad_to_deg(atan((hs[n - 1] - hs[0]) / (10.0 * (n - 1))))
	var row_hd := hd - 90.0
	print("STRIP ARG: centre (%.1f, %.1f), compass heading %.1f deg, length %.0f m -> start (%.1f, %.1f) end (%.1f, %.1f), travel dir (%.4f, %.4f) = row-convention heading %.1f deg (0 = +x, 90 = +z); ground at start %.2f, end %.2f" % [cx, cz, hd, L, x0, z0, x0 + dx * L, z0 + dz * L, dx, dz, fposmod(row_hd, 360.0), hs[0], hs[n - 1]])
	print("STRIP FLAT: centre-line mean %.2f m, min %.2f max %.2f; max bump on the centre line %.3f m; max bump over centre + lines at +-10/20/28 m %.3f m; end-to-end slope %+.3f deg" % [mean, hmin, hmax, bump_c, bump_all, slope])
	return {"len": int(L), "x": x0, "z": z0, "y": hs[0], "dx": dx, "dz": dz, "heading_deg": fposmod(row_hd, 360.0), "bump": bump_all, "slope_deg": absf(slope), "slope_signed_deg": slope, "cross_deg": 0.0, "score": bump_all}


# ---- rt_land -------------------------------------------------------------------------------------------------------------------------------------------
func rtk_row_land() -> void:
	_where = "land ride"
	Eng = load("res://fps/v66/enginedmg/engines.gd")   # the driver's _hull_note needs it (it is null in these rows: a Nil.has script error on every hull drop)
	var RT = load("res://fps/v69/rolltakeoff/rolltakeoff.gd")
	var SF = load("res://fps/v69/stallflight/stallflight.gd")
	var rt0 := rtk_rt()
	_log("parked, rt69 keys %s" % str(rt0.keys()))
	if not rt0.has("ride"):
		rtk_chk("RT-LAND-CAPTURE", false, "rt69 has no 'ride' while parked and seated (keys %s): the touchdown needs it, cannot go on" % str(rt0.keys()))
		_finish("PASS", "")
		return
	var ride := float(rt0.ride)
	var vs_tab := 85.0 if rtk_actor_id() == "longsword" else 92.0
	var vs := float(rt0.get("vs", 0.0))
	if vs < 40.0:
		vs = vs_tab
		notes.append("stall speed from the notes table (%.0f), rt69.vs not set while parked" % vs_tab)
	var v_in := 1.35 * vs
	var st0: Dictionary = (RT.stats as Dictionary).duplicate()
	var hp0 := float(AirDmg.st(craft).get("hp", 0.0))
	var cs0 := cstate()
	_log("LAND start: rt69.ride %.3f m (present while parked: true), stall speed used %.1f m/s, approach speed %.1f, hull hp %.1f, state %s, RollV69 stats %s" % [ride, vs, v_in, hp0, cs0, str(st0)])
	# --- the one placement: on the strip's line, 1,200 m before its start, 60 m up, nose along the strip, 1.35 x stall, seeded as rolltakeoff._to_flight seeds
	_where = "land place"
	var g0 := float(Terrain.height_at(rtk_s_start.x, rtk_s_start.z))
	if rtk_approach == "end":   # land the other way: the landing frame starts at the strip's far end and runs back toward where the craft was parked
		var ex := rtk_s_start.x + rtk_s_dir.x * rtk_strip_len
		var ez := rtk_s_start.z + rtk_s_dir.z * rtk_strip_len
		g0 = float(Terrain.height_at(ex, ez))   # v1.7: the far end's own height (the 1,100 m strip falls 13.4 m end to end)
		rtk_s_start = Vector3(ex, g0, ez)
		rtk_s_dir = -rtk_s_dir
		_log("landing frame: from the strip END (%.0f, %.0f) back along %s (approach 'end'); ground behind the start rises (see APPROACH profile)" % [rtk_s_start.x, rtk_s_start.z, str(rtk_s_dir.snapped(Vector3.ONE * 0.001))])
	var dir := rtk_s_dir
	var g1 := float(Terrain.height_at(rtk_s_start.x + dir.x * rtk_strip_len, rtk_s_start.z + dir.z * rtk_strip_len))   # v1.7: the other end's height (graded strip)
	var pos := Vector3(rtk_s_start.x - dir.x * 1200.0, g0 + 60.0, rtk_s_start.z - dir.z * 1200.0)
	var tmax := -1e9
	var clr_min := 1e9
	var prof := ""
	for k in range(0, 31):
		prof += "%d:%.0f " % [100 * k, float(Terrain.height_at(rtk_s_start.x - dir.x * 100.0 * k, rtk_s_start.z - dir.z * 100.0 * k))]
	_log("APPROACH ground height (m) every 100 m back from the landing start (strip %.1f): %s" % [g0, prof])
	for k in 25:
		var d := 50.0 * k
		var th := float(Terrain.height_at(pos.x + dir.x * d, pos.z + dir.z * d))
		tmax = maxf(tmax, th)
		clr_min = minf(clr_min, (pos.y - 60.0 * d / 1200.0) - th)
	_log("approach terrain: highest ground along the 1,200 m approach %.1f m (strip %.1f), straight-line clearance to the 60 m -> 0 m glide line at least %.1f m" % [tmax, g0, clr_min])
	var yaw := atan2(-dir.x, -dir.z)
	(craft as Node3D).global_transform = Transform3D(Basis(Vector3.UP, yaw), pos)
	var vel: Vector3 = dir * v_in
	craft.velocity = vel
	craft.plane_speed = v_in
	craft.landed = false
	craft.throttle = 0.3
	craft.flight_state = "flight"
	craft.flight_message = "FLIGHT · W/S throttle · A/D roll"
	var f: Dictionary = SF.st(craft)
	f.clear()
	f.v = vel
	f.pos = pos - vel / 60.0
	f.dt = 1.0 / 60.0
	f.frame = Engine.get_physics_frames()
	f.thr = 0.3
	f.swing = false
	f.wp = 0.0
	f.wy = 0.0
	f.tr = false
	f.tr_t = 0.0
	f.tr_k = 0.0
	f.bo = false
	var s69: Dictionary = RT.st(craft)
	s69.roll = false
	s69.air_t = 0.0
	_log("placed: %s yaw %.1f deg vel %s thr 0.3 flight_state %s (the only non-input move of the row)" % [str(pos.round()), rad_to_deg(yaw), str(vel.snapped(Vector3.ONE * 0.1)), rtk_fstate()])
	# --- real-input pilot
	_where = "land calibrate"
	rtk_t_frames = 0
	gain = 0.0
	var p0g := float(craft.pitch_pending)
	RI.look(Vector2(0, -4.0))   # a 4 px nudge (0.2 rad of demand at the real gain) read after 2 frames and taken straight back
	await _run_frame()
	await _run_frame()
	rtk_gain = absf(float(craft.pitch_pending) - p0g) / 4.0
	RI.look(Vector2(0, 4.0))
	await RI.frames(self, 20)
	gain = rtk_gain
	if rtk_gain < 1e-4:
		rtk_gain = 0.05
		gain = 0.05
		notes.append("mouse gain not measurable in flight, 0.05 rad/px (the rolling measurement) used")
	_log("mouse gain in flight (4 px nudge): %.4f rad/px (the driver's 30 px reading saturates the 0.8 rad stick limit and reads half)" % rtk_gain)
	rtk_pit_i = 0.0
	var trim := 9.5
	var captured := false
	var cap_t := 0.0
	var cap_info := ""
	var cap_along := 0.0
	var cap_spd := 0.0
	var cap_sink := 0.0
	var cap_nose := 0.0
	var cap_aoa := 0.0
	var cap_h := 0.0
	var cap_cross := 0.0
	var prev_sink := 0.0
	var prev_nose := 0.0
	var prev_aoa := 0.0
	var prev_h := 0.0
	var prev_spd := 0.0
	var sink_below8_max := 0.0
	var aoa_max := 0.0
	var crash_seen := ""
	var far_max := 0.0
	var end_reason := ""
	var post_f := 0
	var dmg_state := false
	var flare := false
	var in_flight_f := 0
	var stop_along := 0.0
	var stopped := false
	var roll_f := 0
	var hp_min := hp0
	var trace: Array = []
	var ring_l: Array = []
	_where = "land fly"
	while rtk_t_frames < 6000:
		await rtk_tick()
		var fs := rtk_fstate()
		var hp_now := float(AirDmg.st(craft).get("hp", 0.0))
		hp_min = minf(hp_min, hp_now)
		far_max = maxf(far_max, maxf(absf(craft.global_position.x), absf(craft.global_position.z)))
		var cr := String(craft.get("crash_state"))
		if cr != "" and crash_seen == "":
			crash_seen = "crash_state '%s' at t %.2f s, %.0f m along, agl %.2f, speed %.1f, flight_state %s, state %s, msg '%s'" % [cr, rtk_secs(), rtk_along(), agl(), (craft.velocity as Vector3).length(), fs, cstate(), str(craft.get("flight_message"))]
			_log("CRASH " + crash_seen)
		if cstate() != "ok":
			dmg_state = true
		var along := rtk_along()
		var rel: Vector3 = craft.global_position - rtk_s_start
		var cross := -rel.x * dir.z + rel.z * dir.x   # metres off the strip's centre line (sign only for the log)
		if fs == "flight":
			in_flight_f += 1
			var sfv: Dictionary = rtk_sfm()
			var v3: Vector3 = sfv.v if sfv.has("v") else (craft.velocity as Vector3)
			var vh := Vector2(v3.x, v3.z).length()
			var sink := -v3.y
			var spd := v3.length()
			var hw := (craft as Node3D).global_position.y - lerpf(g0, g1, clampf(along / maxf(1.0, rtk_strip_len), 0.0, 1.0)) - 0.1   # height over the strip's own line (level before its start, then its grade): about the wheel height
			var aoa := float(sfv.get("aoa", 0.0))
			var nose := rad_to_deg(pitch_rad())
			aoa_max = maxf(aoa_max, absf(aoa))
			if hw < 8.0:
				sink_below8_max = maxf(sink_below8_max, sink)
			var gamma := rad_to_deg(atan2(v3.y, maxf(vh, 1.0)))
			if hw < 6.0 and cr == "":   # the module's own catch test, every tick near the ground: wheel height h, wheels with ground (pts), sink, nose, bank
				var gr = RT.ground(craft, (craft as Node3D).global_transform, ride)
				var hmod: float = (craft as Node3D).global_position.y - float(gr.floor_y)
				var nrm: Vector3 = RT.ground_normal(gr.pts) if (gr.pts as Array).size() >= 3 else Vector3.UP
				var bb: Basis = (craft as Node3D).global_basis.orthonormalized()
				var hd := ""   # the module's own wheel rays again, by collider: height of each hit over Terrain.height_at there
				var spc := (craft as Node3D).get_world_3d().direct_space_state
				var exc: Array = RT.call("_ex", craft)
				for gp in craft.gear:
					var ga: Vector3 = (craft as Node3D).global_transform * (gp as Vector3)
					var gh := spc.intersect_ray(PhysicsRayQueryParameters3D.create(ga + Vector3.UP * 3.0, ga + Vector3.DOWN * 12.0, 1 | 4, exc))
					if gh.is_empty():
						hd += " none"
					else:
						hd += " %s/%d:%+.2f" % [str((gh.collider as Node).name).left(14), int((gh.collider as CollisionObject3D).collision_layer), float(gh.position.y) - float(Terrain.height_at(gh.position.x, gh.position.z))]
				ring_l.append("t %.3f along %.1f hw %.2f agl %.2f | module h %.2f (catch 0.60) wheel pts %d | sink %.2f (max 5) nose %+.1f (-3..16) bank %+.1f (+-10) spd %.1f vy_sf %+.2f crash '%s' hits%s" % [rtk_secs(), along, hw, agl(), hmod, (gr.pts as Array).size(), -v3.dot(nrm), rad_to_deg(asin(clampf((-bb.z).dot(nrm), -1.0, 1.0))), rad_to_deg(asin(clampf(bb.x.dot(nrm), -1.0, 1.0))), spd, v3.y, cr, hd])
				if ring_l.size() > 45:
					ring_l.pop_front()
			# glide path to a gate 8 m over the strip 150 m before its start (about 2.9 deg, sink about 6.3 m/s: the 60 m / 1,200 m slot is steeper than 3 to 4 m/s),
			# then the flare law: sink wanted = 0.2 x wheel height + 0.7 (2.3 at 8 m), never under 1.8 m/s so it does not float down the strip
			var dg := -along - 150.0
			var glide := vh * maxf(hw - 8.0, 0.0) / dg if dg > 50.0 else 0.0
			var sink_w := clampf(maxf(glide, maxf(0.2 * hw + 0.7, 1.8)), 1.8, 6.5)
			if hw < 14.0 and not flare:
				flare = true
				_log("FLARE (low) at t %.2f s, wheel height %.1f m, sink %.2f, speed %.1f, along %.0f m, nose %+.1f aoa %+.1f" % [rtk_secs(), hw, sink, spd, along, nose, aoa])
			var gam_w := rad_to_deg(atan2(-sink_w, maxf(vh, 1.0)))
			trim = clampf(trim + (gam_w - gamma) * 0.02, 3.0, 11.0)   # slow trim: the angle of attack that holds the wanted path at this speed
			var aoa_cmd := clampf(trim + (gam_w - gamma) * 2.5, 1.0, 11.5)   # outer loop on the path angle, never asks for more than 11.5 deg of angle of attack (limit 12)
			rtk_pitch_to(gamma + aoa_cmd)   # inner: the nose that gives that angle of attack on the present path (mouse motion)
			# the lever: hold 1.33 x stall (W/S to a lever position that follows the speed error), idle (S) under 5 m (at idle from 8 m the lift bled away and the sink came back to 4 m/s; kept past 3 m the craft floated 900 m)
			var want_v := 1.33 * vs
			if hw > 5.0:
				var lev_w := clampf(0.55 + 0.05 * (want_v - spd), 0.0, 1.0)
				var lev := float(craft.throttle)
				rtk_hold_key(KEY_W, lev < lev_w - 0.03)
				rtk_hold_key(KEY_S, lev > lev_w + 0.03)
			else:
				rtk_hold_key(KEY_W, false)
				rtk_hold_key(KEY_S, true)
			if rtk_t_frames % 30 == 0 and cr == "":
				var ln := "LANDTRACE t %.1f along %.0f cross %+.1f hw %.1f spd %.1f sink %.2f (want %.2f) nose %+.1f aoa %+.1f gamma %+.2f trim %.2f lever %.2f | tgt nose %+.1f pend %+.3f pv %+.3f gain %.4f" % [rtk_secs(), along, cross, hw, spd, sink, sink_w, nose, aoa, gamma, trim, float(craft.throttle), gamma + aoa_cmd, float(craft.pitch_pending), float(craft.pitch_velocity), gain]
				trace.append(ln)
				_log(ln)
			prev_sink = sink
			prev_nose = nose
			prev_aoa = aoa
			prev_h = hw
			prev_spd = spd
		if not captured and int(RT.stats.touchdown) > int(st0.touchdown) and fs == "parked" and rtk_rolling() and float(rtk_rt().get("h", 9.0)) <= 0.05:   # the wheels are really down (the module takes over up to 2.5 m above the ground; until they touch the pilot holds what he has)
			captured = true
			cap_t = rtk_secs()
			cap_along = along
			cap_spd = rtk_gspeed()
			cap_sink = prev_sink
			cap_nose = rad_to_deg(pitch_rad())
			cap_aoa = prev_aoa
			cap_h = prev_h
			cap_cross = cross
			cap_info = "t %.2f s, %.0f m along the strip (cross %+.1f m), ground speed %.1f m/s (last flight tick %.1f), sink %.2f m/s, nose %+.1f deg (last flight tick %+.1f, aoa %+.1f), wheel height one tick before %.2f m, flight_state %s, rt69.roll %s, crash_state '%s'" % [cap_t, cap_along, cap_cross, cap_spd, prev_spd, cap_sink, cap_nose, prev_nose, prev_aoa, prev_h, fs, str(rtk_rolling()), cr]
			_log("TOUCHDOWN " + cap_info)
			rtk_hold_key(KEY_W, false)
			rtk_hold_key(KEY_S, true)   # the brake
			rtk_pit_i = 0.0
		if captured:
			roll_f += 1
			if rtk_rolling() and roll_f < 1500:
				rtk_pitch_to(rtk_pitch0_deg)   # the pilot's stick forward: nose wheel down onto the strip (the nose-high touchdown attitude otherwise stays, with the weight off the wheels and the brake weak)
			if roll_f % 60 == 0:
				rtk_log_line("rollout")
			if rtk_fstate() == "parked" and not rtk_rolling() and rtk_gspeed() < 0.05 and (craft.velocity as Vector3).length() < 0.05:
				stop_along = along
				stopped = true
				end_reason = "stopped"
				break
			if rtk_fstate() != "parked" and rtk_fstate() != "":
				end_reason = "left the ground roll: flight_state %s" % rtk_fstate()
				break
			if along > rtk_strip_len + 300.0:
				stop_along = along
				end_reason = "ran %.0f m along without stopping (speed %.1f)" % [along, rtk_gspeed()]
				break
			if roll_f > 5400:
				stop_along = along
				end_reason = "90 s of roll-out without stopping (speed %.1f, %.0f m along)" % [rtk_gspeed(), along]
				break
		else:
			if (fs != "flight" or cr != "") and not captured:
				post_f += 1
				if post_f > 300:   # 5 s after it left flight without a capture
					end_reason = "no capture: flight_state %s, 5 s after leaving flight" % fs
					break
			if agl() < -2.0 or along > rtk_strip_len + 1500.0:
				end_reason = "no capture: agl %.1f, %.0f m along" % [agl(), along]
				break
	rtk_hold_key(KEY_W, false)
	rtk_hold_key(KEY_S, false)
	if end_reason == "":
		end_reason = "sim limit (100 s)"
	await RI.frames(self, 60)
	var v_real := (craft.velocity as Vector3).length()
	var ce: bool = craft.can_exit()
	var st1: Dictionary = RT.stats
	var td_n := int(st1.touchdown) - int(st0.touchdown)
	var cr_end := String(craft.get("crash_state"))
	var hp1 := float(AirDmg.st(craft).get("hp", 0.0))
	# the last 6 s of the approach, every half second (the trace above holds the whole approach)
	_log("LAND MODULE-TEST RING (last %d ticks before the end, the module's own catch test):" % ring_l.size())
	for ln in ring_l:
		_log("  " + String(ln))
	_log("LAND TRACE (last 6 s of flight before the end):")
	for ln in trace.slice(maxi(0, trace.size() - 12)):
		_log("  " + String(ln))
	rtk_chk("RT-LAND-CAPTURE", captured and td_n == 1 and in_flight_f > 0 and cr_end == "" and rtk_fstate() == "parked", "touchdown stats +%d; %s; flight seen %d ticks before it; aoa max %.1f deg (limit 12); highest sink under 8 m wheel height %.2f m/s; ended: %s" % [td_n, cap_info if captured else ("NOT captured: " + (crash_seen if crash_seen != "" else "no crash_state") + "; flight_state " + rtk_fstate() + ", speed " + str(snappedf(v_real, 0.1)) + ", crash_state '" + cr_end + "', cstate " + cstate()), in_flight_f, aoa_max, sink_below8_max, end_reason])
	rtk_chk("RT-LAND-NO-DAMAGE", crash_seen == "" and cr_end == "" and not dmg_state and cstate() == "ok" and absf(hp1 - hp0) < 0.01 and hp_min >= hp0 - 0.01, "crash_state '' throughout %s, driver state ok throughout %s (now %s), hull hp %.1f -> %.1f (lowest %.1f)" % [str(crash_seen == ""), str(not dmg_state), cstate(), hp0, hp1, hp_min])
	rtk_chk("RT-LAND-STOPS", captured and stopped and rtk_fstate() == "parked" and not rtk_rolling() and v_real < 0.05 and ce, "after the brake: %s; flight_state %s, rt69.roll %s, speed %.3f, can_exit %s; roll-out %.0f m (%.1f s), stopped %.0f m along the %.0f m strip (touchdown at %.0f m)" % [end_reason, rtk_fstate(), str(rtk_rolling()), v_real, str(ce), stop_along - cap_along, (rtk_secs() - cap_t) if captured else 0.0, stop_along, rtk_strip_len, cap_along])
	rtk_chk("RT-LAND-ON-STRIP", captured and stopped and cap_along >= 0.0 and stop_along < rtk_strip_len, "touchdown %.0f m past the strip start, stopped at %.0f m of %.0f m (%.0f m to spare), cross-track at touchdown %+.1f m (strip half-width 30)" % [cap_along, stop_along, rtk_strip_len, rtk_strip_len - stop_along, cap_cross])
	rtk_chk("RT-INSIDE-MAP", far_max < 5800.0, "largest max(|x|,|z|) in the row %.0f m (edge check at 5,800 m)" % far_max)
	print("LAND SUMMARY[%s]: touchdown speed %.1f m/s, sink %.2f m/s, nose %+.1f deg, %.0f m past the start; roll-out %.0f m; stopped at %.0f m of %.0f m; captured %s; red-info: end '%s', crash '%s', speed %.1f" % [rtk_craft_arg, cap_spd, cap_sink, cap_nose, cap_along, stop_along - cap_along, stop_along, rtk_strip_len, str(captured), end_reason, crash_seen, v_real])
	_finish("PASS", "")


## One mouse event per physics frame: nose to target_deg. The stick demand (pitch_pending, rad) is set to 0.8 x error + an integral that learns the air's own nose-down pull
## (the driver's servo asks only for the error itself and so sags under that pull at speed).
func rtk_pitch_to(target_deg: float) -> void:
	var err := deg_to_rad(target_deg) - pitch_rad()
	rtk_pit_i = clampf(rtk_pit_i + 1.0 * err / 60.0, -0.25, 0.25)
	var want_pend := clampf(0.8 * err + rtk_pit_i, -0.5, 0.5)
	var px := clampf(-(want_pend - float(craft.pitch_pending)) * 0.6 / maxf(rtk_gain, 1e-5), -40.0, 40.0)
	if absf(px) > 0.2:
		RI.look(Vector2(0, px))
