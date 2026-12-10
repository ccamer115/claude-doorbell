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


func _requirements(r: String) -> Dictionary:
	if r in ["rt_takeoff", "rt_handsoff", "rt_abort"]:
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
	super._initialize()


func _env() -> void:
	super._env()
	OS.set_environment("REACH_GSCRAPE_V68", "off")
	OS.set_environment("REACH_GSCRAPE_CONTROL", "")
	OS.set_environment("REACH_SURVIVAL_V67", "off")   # the driver's own --bat rule: survival 'puts away' every parked craft (process disabled, hidden, 2.4 km out), which a flight row cannot use
	OS.set_environment("REACH_STALLFLIGHT_V69", "on")
	OS.set_environment("REACH_ROLLTAKEOFF_V69", "on")
	OS.set_environment("REACH_ROLLLAND_V69", "off")
	OS.set_environment("REACH_FREEFALL_V68", "on")   # stall flight goes ON only together with the V68 free fall (stallflight v1.4c finding)
	OS.set_environment("REACH_ROLLTAKEOFF_CONTROL", control if control in ["nolift", "autorotate", "noground", "nogrip", "nobrake", "hop", "earlyrotate"] else "")


func rtk_actor_id() -> String:
	return "longsword" if rtk_craft_arg in ["bombard", "longsword"] else "sabre"


func rtk_chk(name: String, ok: bool, detail: String) -> void:
	rtk_checks.append([name, ok, detail])
	print("%s %s %s" % ["[PASS]" if ok else "[FAIL]", name, detail])


func _finish(verdict: String, text: String) -> void:
	if done:
		return
	done = true
	if game != null:
		RI.release_all(held + [KEY_W, KEY_S, KEY_Q, KEY_SPACE, KEY_E])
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
	_where = "find_strip"
	rtk_strips = rtk_find_strip(rtk_strip_len)
	rtk_strip = rtk_strips.get(int(rtk_strip_len), {})
	if rtk_strip.is_empty():
		_finish("FAIL", "find_strip found no %d m strip" % int(rtk_strip_len))
		return
	var ci := 0
	var rejected: Array = []
	for cnd in rtk_cand_all.slice(0, 80):   # the flattest strip with nothing standing on it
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
		dn.call("_put", craft, Vector3(rtk_s_start.x, 0.0, rtk_s_start.z), yaw)   # the game's own parking call (what _park uses at load)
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
		"rt_takeoff": await rtk_row_takeoff()
		"rt_handsoff": await rtk_row_handsoff()
		"rt_abort": await rtk_row_abort()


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
				pull_t = rtk_secs()
				pull_d = rtk_along()
				_log("pull starts at t %.1f s, %.0f m along, %.1f m/s (fly %.1f)" % [pull_t, pull_d, spd, fly])
			elif pulling and spd < 0.95 * fly:
				pulling = false
				_log("pull released at t %.1f s: speed %.1f under 0.95 x fly %.1f" % [rtk_secs(), spd, fly])
			servo(rtk_pitch0_deg + 11.0 if pulling else rtk_pitch0_deg)
		lo_spd = spd
	var wall := rtk_secs()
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
		_finish("PASS", "")
		return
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
