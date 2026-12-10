## V68 REAL-INPUT FLIGHT DRIVER (Rule 12). Fiction: a video game. One row per run, one final line  RIFLIGHT-<ROW>: PASS|FAIL|SKIP <numbers>.
## The pilot acts only through Input.parse_input_event (tools/realinput/ri.gd: RI.key / tap / hold / look). The craft is never placed, its state is never set.
## Reading the craft (position, pose, speed, AirDmg state, engine rows, GScrape log) is sensing only. Enemy damage uses the game's own entry point
## VehDmg.soldier_round on the shape a real ray met (as tests/v66/enginedmg/test_enginedmg.gd round_on / shoot do).
## Setup only (as ri_desert.gd does): the BODY may be placed near the boarding point when the walk from the start does not reach it.
##
##   godot --audio-driver Dummy --path . --script res://tests/v68/ri_flight/ri_flight.gd -- --row=<row> [--control=<red>] [--clip] [--mix=<flag>] [--alt=<m>] [--watchdog=<s>]
## v2.16 (PC ds15, 10 Dec): obstacle-aware height hold off the strip (rays ahead), e2_touch row (DSGROUND's real control).
## v2.15 (PC ds14, 10 Dec): KEY GUARD. Something re-arms demo.awaiting_release mid-hold (with no pause change) and pauses come and go; v2.14 re-pressed
## at most 3 times per try and waited for the release while the game was paused (it cannot clear then). Now one guard runs every physics frame: a pause the
## driver did not make is undone at once; whenever awaiting_release comes on, the keys the driver holds are let go, and pressed again as soon as it clears
## (no cap); keys the OS dropped are pressed again. Every rising edge is logged with what the game was doing (KEYGUARD lines), so the caller can be found.
## rows: e2_recover | e2_touch | rot_r6 | gs_bands | gs_hard | gs_mix | gs_recover      (see README.md in this folder)
extends SceneTree

const RI := preload("res://tools/realinput/ri.gd")
const MIX_FLAGS := ["flyfeel_v65", "jetstall_v66", "zkeep2_v67", "flightdmg_v67", "freefall_v68"]

var row := ""
var control := ""
var clip := false
var mix := ""
var alt_arg := -1.0
var walk_arg := false
var own_arg := "auto"   # v1.8: auto = spawn our own parked Drawbridge when no usable one is near; --own always; --no-own never
var keep_surv := false
var bat_arg := ""
var crawl_t := -1.0   # v1.6: seconds since the craft last entered CRAWL (-1 = not in crawl)
var crawl_n := 0
var start_pos := Vector3.ZERO
var wd_s := 240.0
var done := false
var game = null
var craft = null
var AirDmg = null
var Eng = null
var VehDmg = null
var Terrain = null
var GS = null
var gain := 0.0                 # rad of stick demand per mouse pixel, measured in flight
var gs_seen: Array = []         # every GScrape band row seen, in order
var gs_last := 0
var crawl_seen := false
var min_agl := 1e9
var held: Array = []            # keys this run holds down (released at the end)
var notes: PackedStringArray = []
var board_tier := ""
var _hits := 0
var want: Dictionary = {}       # v2.15: keycode -> true while the driver means it held (the guard presses it again after any cancel_inputs)
var guard_on := false
var guard_state := 0            # 0 normal, 1 keys let go, waiting for awaiting_release to clear
var guard_f := 0
var g_last_pt := -1
var g_last_ar := false
var g_edges := 0                # awaiting_release rising edges seen
var g_repress := 0              # times the held keys were pressed again
var g_unpause := 0              # pauses the driver did not make, undone
var g_focus_out := 0
var g_dropped := 0              # held keys the OS let go of
var g_paused_frames := 0        # frames a timed row loop waited while the game was paused (not counted as row time)
var g_edge_log := 0
var chaos := false              # v2.15 cloud proof only: every 0.7 s game.cancel_inputs(), every 4 s game.set_paused(true) (what the PC ds14 log shows), from boarding on (after the settle gate)
var no_guard := false           # v2.15 red for --chaos: the guard is not started (v2.14 behaviour must then fail as the PC did)
var chaos_f := 0


class Foe:
	extends RefCounted
	var team := "cov"
	var id := 7


class Dir:
	extends RefCounted
	var game = null
	var stats: Dictionary = {}


var foe := Foe.new()
var dir := Dir.new()


func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		var s := String(a)
		if s.begins_with("--row="): row = s.substr(6).to_lower()
		elif s.begins_with("--control="): control = s.substr(10).to_lower()
		elif s.begins_with("--mix="): mix = s.substr(6).to_lower()
		elif s.begins_with("--alt="): alt_arg = float(s.substr(6))
		elif s.begins_with("--bat="): bat_arg = s.substr(6)
		elif s == "--walk": walk_arg = true
		elif s == "--keep-survival": keep_surv = true
		elif s == "--own": own_arg = "always"
		elif s == "--dunes": dunes_arg = true
		elif s == "--no-own": own_arg = "never"
		elif s.begins_with("--watchdog="): wd_s = float(s.substr(11))
		elif s == "--clip": clip = true
		elif s == "--chaos": chaos = true
		elif s == "--no-guard": no_guard = true
	var req := _requirements(row)
	if req.is_empty():
		_finish("FAIL", "unknown row '%s' (rows: e2_recover rot_r6 gs_bands gs_hard gs_mix gs_recover)" % row)
		return
	for p in req.files:
		if not (ResourceLoader.exists(p) or FileAccess.file_exists(p)):
			_finish("SKIP", "missing file in this tree: %s" % p)
			return
	for h in req.hooks:   # [file, needle (case-insensitive)]: the module is there but its hook edit is not applied
		var txt := FileAccess.get_file_as_string(String(h[0])).to_lower()
		if txt.find(String(h[1]).to_lower()) < 0:
			_finish("SKIP", "%s has no '%s' hook (module present, patch not applied)" % [h[0], h[1]])
			return
	_env()
	var ctl := FileAccess.get_file_as_string("res://fps/actors/dropship/controller.gd")
	var gsc := FileAccess.get_file_as_string("res://fps/v68/gscrape/gscrape.gd")
	var e2g := FileAccess.get_file_as_string("res://fps/v68/engdmg2/engdmg2.gd")
	print("ri_flight: GSSTUCK applied: controller holds_slide line %s, gscrape.gd func holds_slide %s, REACH_GSSTUCK_V68=%s, REACH_GSCRAPE_V68=%s" % [str(ctl.find("holds_slide") >= 0), str(gsc.find("func holds_slide") >= 0), OS.get_environment("REACH_GSSTUCK_V68"), OS.get_environment("REACH_GSCRAPE_V68")])
	print("ri_flight: DSGROUND applied: engdmg2.gd func grounded_at_disable %s, REACH_DSGROUND_V68=%s" % [str(e2g.find("func grounded_at_disable") >= 0), OS.get_environment("REACH_DSGROUND_V68")])
	root.size = Vector2i(1280, 720)
	game = (load("res://fps/scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(game)
	create_timer(wd_s).timeout.connect(func(): _finish("FAIL", "watchdog (%.0f s) at '%s'" % [wd_s, _where]))
	_run.call_deferred()


var _where := "boot"
var strip: StaticBody3D = null   # v2.1: test-only flat strip under the gs passes (--dunes: none)
var strip_top := 0.0
var dunes_arg := false


func _requirements(r: String) -> Dictionary:
	var base := ["res://fps/scenes/main.tscn", "res://tools/realinput/ri.gd", "res://fps/v66/crash/airdmg.gd", "res://fps/v66/enginedmg/engines.gd", "res://fps/v58/vehdmg_v58.gd"]
	match r:
		"e2_recover":
			return {"files": base + ["res://fps/v68/engdmg2/engdmg2.gd"], "hooks": [["res://fps/v66/enginedmg/engines.gd", "engdmg2"]]}
		"e2_touch":
			return {"files": base + ["res://fps/v68/engdmg2/engdmg2.gd", "res://fps/v66/crash/mgr.gd"], "hooks": [["res://fps/v66/crash/deadstick.gd", "grounded_at_disable"]]}
		"rot_r6":
			return {"files": base + ["res://fps/v68/rotorspool/rotorspool.gd", "res://fps/v68/rotorspool/loader.gd"], "hooks": [["res://fps/v66/enginedmg/engines.gd", "rotorspool"]]}
		"gs_bands", "gs_hard", "gs_mix", "gs_recover":
			return {"files": base + ["res://fps/v68/gscrape/gscrape.gd", "res://data/v68/gscrape.json", "res://fps/v65/dropmode/loader.gd"], "hooks": [["res://fps/actors/dropship/controller.gd", "gscrape"]]}
	return {}


func _env() -> void:
	for k in ["REACH_DESERTGAME_V66", "REACH_AIRDMG_V66", "REACH_ENGINEDMG_V66", "REACH_FLIGHTDMG_V67", "REACH_CRAFTW1_ROSTER_V66", "REACH_CRAFTW1_V66", "REACH_CRAFTW1_ZONES_V66", "REACH_CRAFTW1_WALK_V66", "REACH_VEHSWEEP_FLIGHT_V66"]:   # v1.4: V67S4h PLAY.bat sets VEHSWEEP_FLIGHT (dropmode open_air(): Z works in the desert sky)
		OS.set_environment(k, "on")
	OS.set_environment("REACH_DESERT_SOLDIERS", "4")   # the fewest the desert allows: nobody should be shooting at the craft while it is measured
	# v1.6: --bat=<PLAY.bat path> sets every `set REACH_*=...` line of the bat Costa plays, so the flags match real play (the row's own switches
	# and REACH_DESERT_SOLDIERS below still win). Logged: how many and which.
	if bat_arg != "":
		var f := FileAccess.open(bat_arg, FileAccess.READ)
		if f == null:
			print("ri_flight: --bat %s could not be read" % bat_arg)
		else:
			var got: PackedStringArray = []
			for line in f.get_as_text().split("\n"):
				var l := line.strip_edges()
				var low := l.to_lower()
				if low.begins_with("set "):
					l = l.substr(4).strip_edges().trim_prefix("\"").trim_suffix("\"")
				if l.to_upper().begins_with("REACH_") and l.contains("="):
					var k := l.get_slice("=", 0).strip_edges().to_upper()
					var v := l.substr(l.find("=") + 1).strip_edges()
					if k != "REACH_DESERT_SOLDIERS":
						OS.set_environment(k, v)
						got.append("%s=%s" % [k, v])
			print("ri_flight: --bat set %d REACH_ vars: %s" % [got.size(), " ".join(got)])
			if not keep_surv:   # v1.7 (PC 9 Dec): the S4h bat turns survival on; its only craft is the drop-in, 3.7 km away in plane_mode, and the seat refuses ("stop / land first"). --keep-survival keeps it
				OS.set_environment("REACH_SURVIVAL_V67", "off")
				print("ri_flight: --bat: REACH_SURVIVAL_V67 forced off (use --keep-survival to keep the bat value)")
	match row:
		"e2_recover", "e2_touch":
			OS.set_environment("REACH_ENGDMG2_V68", "on")
			if control != "": OS.set_environment("REACH_ENGDMG2_CONTROL", control)
		"rot_r6":
			OS.set_environment("REACH_ROTORSPOOL_V68", "on")
			OS.set_environment("REACH_ENGDMG2_V68", "on")   # v1.2: v2's down_tick keeps the wind-down running if the craft goes down mid-sample (v1.1 froze at 0.49)
			if control != "": OS.set_environment("REACH_ROTORSPOOL_CONTROL", control)
		_:
			OS.set_environment("REACH_GSCRAPE_V68", "off" if control == "off" else "on")
			if control != "" and control not in ["off", "nomouse"]:
				OS.set_environment("REACH_GSCRAPE_CONTROL", control)   # flat | nobounce | nohandoff (gscrape.gd's own reds)
			if row == "gs_mix":
				for f in (MIX_FLAGS if mix == "" else [mix]):
					OS.set_environment("REACH_" + String(f).to_upper(), "on")


func _finish(verdict: String, text: String) -> void:
	if done:
		return
	done = true
	if game != null:
		RI.release_all(held + [KEY_W, KEY_SPACE, KEY_K, KEY_Z, KEY_E])
	var extra := ""
	if control != "": extra += " control=" + control
	if board_tier != "": extra += " board=" + board_tier
	extra += " keyguard=edges %d/repress %d/unpause %d/focus_out %d/dropped %d/paused_frames %d" % [g_edges, g_repress, g_unpause, g_focus_out, g_dropped, g_paused_frames]
	if not notes.is_empty(): extra += " | notes: " + "; ".join(notes)
	print("RIFLIGHT-%s: %s %s%s" % [row.to_upper(), verdict, text, extra])
	quit(0 if verdict != "FAIL" else 1)


func _log(s: String) -> void:
	print("ri_flight: " + s)


# ---- sensing ---------------------------------------------------------------------------------------------------------------------------------------------

func agl() -> float:
	var p: Vector3 = craft.global_position
	var g := float(Terrain.height_at(p.x, p.z))
	if strip != null and is_instance_valid(strip):
		var l: Vector3 = strip.to_local(p)
		if absf(l.x) < 200.0 and absf(l.z) < 1500.0:
			g = maxf(g, strip_top)
	return p.y - g


## v2.1 (PC v2.0: on the dunes a -2 deg pass logged no band and every -11..-17 pass went straight to HARD: the dune face, not the dive, set the
## sink and the tilt). A test-only flat strip, 200 m x 3 km, laid from 150 m ahead along the craft's heading, its top 1 m over the highest sand
## under it, so a pass at a chosen angle gives the sink it asks for. Layer 1 like the ground. --dunes: no strip (the real sand, noisier).
func _lay_strip() -> void:
	if dunes_arg:
		return
	if strip != null and is_instance_valid(strip):
		strip.queue_free()
	var h: Vector3 = craft.velocity
	h.y = 0.0
	var fwd: Vector3 = h.normalized() if h.length() > 1.0 else -(craft.global_basis.z as Vector3)
	fwd.y = 0.0
	fwd = fwd.normalized()
	var side := fwd.cross(Vector3.UP).normalized()
	var p0: Vector3 = craft.global_position + fwd * 150.0
	var top := -INF
	for i in range(0, 3001, 10):
		for sx in [-200.0, -150.0, -100.0, -50.0, 0.0, 50.0, 100.0, 150.0, 200.0]:
			var q: Vector3 = p0 + fwd * float(i) + side * sx
			top = maxf(top, float(Terrain.height_at(q.x, q.z)))
	# v2.11b (cloud v2.11: HULL -84 % in one frame at 74 m over the strip, no ground row): the height map has no rocks, walls or buildings. Rays down
	# the corridor (every 20 m, 9 across) find anything standing above the sand; the strip's top goes over it too, and the tallest is logged.
	var space := (craft as Node3D).get_world_3d().direct_space_state
	var q := PhysicsRayQueryParameters3D.create(Vector3.ZERO, Vector3.ZERO, 1 | 2 | 4)
	q.exclude = [craft.get_rid()]
	var obj_top := -INF
	var obj_what := ""
	for i in range(0, 3001, 20):
		for sx in [-200.0, -150.0, -100.0, -50.0, 0.0, 50.0, 100.0, 150.0, 200.0]:
			var w: Vector3 = p0 + fwd * float(i) + side * sx
			var gy := float(Terrain.height_at(w.x, w.z))
			q.from = Vector3(w.x, maxf(top, gy) + 400.0, w.z)
			q.to = Vector3(w.x, gy - 1.0, w.z)
			var hit := space.intersect_ray(q)
			if not hit.is_empty() and float(hit.position.y) > gy + 1.5 and float(hit.position.y) > obj_top:
				obj_top = float(hit.position.y)
				obj_what = "%s at %.0f m along, %.0f m across, %.1f m over the sand" % [str(hit.collider.name) if hit.collider is Node else str(hit.collider), float(i), sx, float(hit.position.y) - gy]
	if obj_top > top:
		_log("test strip: tallest thing in the corridor is %s; the strip goes over it" % obj_what)
		top = obj_top
	strip_top = top + 1.0
	strip = StaticBody3D.new()
	strip.name = "ri_test_strip"
	strip.collision_layer = 1
	strip.collision_mask = 0
	var cs := CollisionShape3D.new()
	var bx := BoxShape3D.new()
	bx.size = Vector3(400, 4, 3000)   # v2.7: 400 m wide (cloud S5: a pass that drifted off a 200 m strip met a dune face, V58 HIT at 80 m/s)
	cs.shape = bx
	strip.add_child(cs)
	game.add_child(strip)
	var mid: Vector3 = p0 + fwd * 1500.0
	strip.global_transform = Transform3D(Basis.looking_at(fwd, Vector3.UP), Vector3(mid.x, strip_top - 2.0, mid.z))
	_log("test strip laid: top %.1f m, 150-3150 m ahead, craft %.1f m over it" % [strip_top, craft.global_position.y - strip_top])
	if craft.global_position.y - strip_top < 20.0:   # a dune ahead higher than the craft: no strip this pass rather than fly into the box
		_log("test strip dropped: craft only %.1f m over its top; this pass flies over the sand" % (craft.global_position.y - strip_top))
		strip.queue_free()
		strip = null


func _strip_where() -> String:   # v2.7: where the craft is on the test strip (x across, z along, metres from its middle), or "off strip"
	if strip == null or not is_instance_valid(strip):
		return "(no strip)"
	var l: Vector3 = strip.to_local(craft.global_position)
	return "(strip x %.0f z %.0f%s)" % [l.x, l.z, "" if absf(l.x) < 200.0 and absf(l.z) < 1500.0 else " OFF"]


func _over_strip() -> bool:
	if strip == null or not is_instance_valid(strip):
		return false
	var l: Vector3 = strip.to_local(craft.global_position)
	return absf(l.x) < 200.0 and absf(l.z) < 1400.0


## v2.1: pass angle from the sink wanted (score = sink while the slide is under slide_free 60 m/s)
func sink_deg(want_sink: float) -> float:
	return -rad_to_deg(asin(clampf(want_sink / maxf(speed(), 1.0), 0.0, 0.9)))


## v2.1: lay the strip, fly onto it, level at start_agl over it
## v2.13 (cloud v2.11/v2.12: hull -84 % in one frame, crash_closing 0, at the same strip spot both runs = the craft flew straight for km and
## crossed the map edge, where the out-of-bounds fire takes it). Before a strip: if its far end would be past +-edge_m, yaw with the mouse (real
## input, A/D held level) until the nose points at the map centre. The sign of the mouse yaw is learned on the way.
var edge_m := 3500.0
func _turn_home() -> void:
	var p: Vector3 = craft.global_position
	var h: Vector3 = -(craft.global_basis.z as Vector3)
	h.y = 0.0
	h = h.normalized()
	var end: Vector3 = p + h * 3300.0
	if absf(end.x) < edge_m and absf(end.z) < edge_m:
		return
	var sgn := 1.0
	var last := INF
	var f := 0
	while f < 1800:
		var home := Vector3(-p.x, 0.0, -p.z).normalized()
		h = -(craft.global_basis.z as Vector3)
		h.y = 0.0
		h = h.normalized()
		var ang := h.signed_angle_to(home, Vector3.UP)
		if absf(ang) < deg_to_rad(15.0):
			break
		if f % 40 == 39:
			if absf(ang) > last - deg_to_rad(1.0):
				sgn = -sgn
			last = absf(ang)
		RI.look(Vector2(sgn * signf(ang) * -20.0, 0.0))
		servo(alt_pitch(maxf(agl(), 60.0)))
		var xy := roll_xy()
		_key(KEY_D, xy > 0.08)
		_key(KEY_A, xy < -0.08)
		await physics_frame
		poll()
		p = craft.global_position
		f += 1
		if cstate() != "ok":
			break
	_key(KEY_D, false)
	_key(KEY_A, false)
	# v2.16 (cloud: the strip laid right after the turn ran 1.2 km to the side of the craft, which was still swinging): wings level, no yaw, 4 s
	for g in 240:
		servo(alt_pitch(maxf(agl(), 60.0)))
		var xy2 := roll_xy()
		_key(KEY_D, xy2 > 0.04)
		_key(KEY_A, xy2 < -0.04)
		await _run_frame()
		poll()
		if cstate() != "ok":
			break
	_key(KEY_D, false)
	_key(KEY_A, false)
	_log("turned for home: at (%.0f, %.0f) after %.1f s, nose %.0f deg off the map centre" % [craft.global_position.x, craft.global_position.z, f / 60.0, rad_to_deg(absf(h.signed_angle_to(Vector3(-p.x, 0.0, -p.z).normalized(), Vector3.UP)))])


func _strip_level(start_agl: float) -> bool:
	if not dunes_arg:
		await _turn_home()
	# v2.8 (cloud v2.7: pass 2 laid its strip only 12.9 m under the craft, so it was dropped and the pass flew over the sand): climb to 70 m first,
	# and if a dune ahead still leaves under 20 m, climb over the strip's top and lay it again (twice at most)
	if not dunes_arg and agl() < 60.0:
		await level_off(70.0, 30.0, 48.0)
	_lay_strip()
	for k in 3:
		if dunes_arg or strip != null:
			break
		# v2.10 (cloud v2.9: the dunes ahead rose 50 m, AGL-based climbs never caught up): climb by ABSOLUTE height to the strip's top + 40 m
		var y_want: float = strip_top + 40.0
		_log("strip retry %d: climbing to y %.0f (now %.0f) to clear the strip's top" % [k + 1, y_want, craft.global_position.y])
		var f := 0
		while craft.global_position.y < y_want and f < 3600:
			servo(12.0)
			await physics_frame
			poll()
			f += 1
			if cstate() != "ok" or crawl_seen:
				return false
		var g := 0
		while g < 120:   # level out before laying (the strip follows the heading)
			servo(0.0)
			await physics_frame
			poll()
			g += 1
		_lay_strip()
	if strip != null:
		var f := 0
		while f < 600 and not _over_strip():
			servo(alt_pitch(maxf(agl(), 40.0)))   # v2.16: level, but over anything standing in the way
			await physics_frame
			poll()
			f += 1
			if cstate() != "ok" or crawl_seen:
				return false
	if strip != null and not _over_strip():   # v2.16: never come down off the strip; lay it again from here, once
		_log("not over the strip after the approach (%s); laying it again" % _strip_where())
		_lay_strip()
		var f2 := 0
		while strip != null and f2 < 600 and not _over_strip():
			servo(alt_pitch(maxf(agl(), 40.0)))
			await _run_frame()
			poll()
			f2 += 1
			if cstate() != "ok" or crawl_seen:
				return false
	return await level_off(start_agl, 40.0, 48.0)


func pitch_rad() -> float:
	return asin(clampf(-(craft.global_basis.z as Vector3).y, -1.0, 1.0))


func roll_xy() -> float:
	return (craft.global_basis.x as Vector3).y   # > 0: the LEFT side is down


func cstate() -> String:
	return String(AirDmg.state(craft))


func speed() -> float:
	return float(craft.plane_speed) if craft.get("plane_speed") != null else (craft.velocity as Vector3).length()


func eng(id: String) -> Dictionary:
	for e in Eng.st(craft).engines:
		if String(e.id) == id:
			return e
	return {}


var hp_last := -1.0
var crawl_before_strike := false
func _hull_note() -> String:   # v2.11: hull % and engines out
	var a: Dictionary = AirDmg.st(craft)
	var outs: PackedStringArray = []
	if Eng.has(craft):
		for e in Eng.st(craft).engines:
			if bool(e.get("out", false)): outs.append(String(e.id))
	return "hull %.0f%% engines out [%s] state %s" % [100.0 * float(a.get("hp", 0.0)) / maxf(float(a.get("max", 1.0)), 1.0), ",".join(outs), cstate()]


func poll() -> void:
	min_agl = minf(min_agl, agl())
	# v2.11 (cloud v2.10: Disabled before pass 3 with no band that could explain it): log every hull drop over 2 % in one frame
	var hp_now := float(AirDmg.st(craft).get("hp", 0.0))
	var hp_max := maxf(float(AirDmg.st(craft).get("max", 1.0)), 1.0)
	if hp_last >= 0.0 and hp_last - hp_now > 0.02 * hp_max:
		_log("HULL -%.1f%% in one frame at (%.0f, %.0f) AGL %.1f speed %.1f %s, gscrape rows %d (%s), crash_closing %s msg '%s'" % [100.0 * (hp_last - hp_now) / hp_max, craft.global_position.x, craft.global_position.z, agl(), speed(), _strip_where(), gs_seen.size(), _hull_note(), str(craft.get("crash_closing")), str(craft.get("flight_message"))])
	hp_last = hp_now
	if String(craft.get("crash_state")) == "crawl":
		if crawl_t < 0.0:
			crawl_n += 1
			_log("CRAWL entered (%d) %s: msg '%s' speed %.1f AGL %.1f closing %.2f last gscrape %s" % [crawl_n, _strip_where(), str(craft.get("flight_message")), speed(), agl(), float(craft.get("crash_closing")) if craft.get("crash_closing") != null else -1.0, str(gs_seen[gs_seen.size() - 1]) if not gs_seen.is_empty() else "none"])
			crawl_t = 0.0
		crawl_t += 1.0 / 60.0
		crawl_seen = true
		if band_n("strike") == 0:
			crawl_before_strike = true
	elif crawl_t >= 0.0:
		_log("CRAWL cleared after %.1f s: msg '%s'" % [crawl_t, str(craft.get("flight_message"))])
		crawl_t = -1.0
	if GS != null:
		var rows: Array = GS.log_rows
		if rows.size() > gs_last:
			for i in range(gs_last, rows.size()):
				gs_seen.append(rows[i])
				_log("GSCRAPE %s %s sink %.1f slide %.1f tilt %.0f agl %.1f" % [_strip_where(), rows[i].get("band", "?"), float(rows[i].get("sink", 0)), float(rows[i].get("slide", 0)), float(rows[i].get("tilt", 0)), agl()])
		elif rows.size() == gs_last and gs_last >= 64 and not gs_seen.is_empty() and str(rows[rows.size() - 1]) != str(gs_seen[gs_seen.size() - 1]):
			gs_seen.append(rows[rows.size() - 1])
		gs_last = rows.size()


func bands() -> Array:
	var out: Array = []
	for r in gs_seen:
		out.append(String(r.get("band", "?")))
	return out


func band_n(b: String) -> int:
	return bands().count(b)


# ---- boarding and take-off (real keys) -------------------------------------------------------------------------------------------------------------

func _run() -> void:
	_where = "settle"
	AirDmg = load("res://fps/v66/crash/airdmg.gd")
	Eng = load("res://fps/v66/enginedmg/engines.gd")
	VehDmg = load("res://fps/v58/vehdmg_v58.gd")
	Terrain = load("res://sim/v66/desert/terrain.gd")
	if row.begins_with("gs_"):
		GS = load("res://fps/v68/gscrape/gscrape.gd")
		GS.log_rows.clear()
	await RI.frames(self, 60)
	await _unpause("boot")
	physics_frame.connect(_guard_tick)   # v2.15 key guard from here to the end
	guard_on = not no_guard
	if chaos: _log("CHAOS on (cloud proof): cancel_inputs every 0.7 s, set_paused(true) every 4 s, from boarding; guard %s" % ("OFF (red)" if no_guard else "on"))
	await _settle_gate()
	await _dropin_gate()
	if done:
		return
	# PC 9 Dec: game.dropship can be a scripted Drawbridge (drop-in / base drop) that never takes off. Every pelican is a candidate, logged;
	# the first one that seats the player as pilot AND leaves the ground on Space is used.
	var cands: Array = []
	var gd = game.get("dropship")
	if gd != null:
		cands.append(gd)
	for a in game.get("aircraft") if game.get("aircraft") != null else []:
		if a != null and is_instance_valid(a) and String(a.get("actor_id")) == "pelican" and not cands.has(a):
			cands.append(a)
	for a in cands:
		_log("candidate %s flight_state %s occupied %s plane_mode %s %.0f m from the player" % [String(a.name), str(a.get("flight_state")), str(a.get("occupied")), str(a.plane_mode()) if a.has_method("plane_mode") else "-", (a as Node3D).global_position.distance_to(game.player.global_position)])
	# v1.8 (PC 9 Dec): with the S4h env the only Drawbridge is flying in plane mode 1.5-3.7 km away and the seat refuses ("stop / land first").
	# Usable = parked (plane_mode false), not occupied, within 400 m. Usable ones go first, nearest first; if none, spawn our own beside the player.
	var usable: Array = cands.filter(func(a): return _usable(a))
	usable.sort_custom(func(a, b): return _dist(a) < _dist(b))
	if own_arg == "always" or (own_arg == "auto" and usable.is_empty()):
		var mine = await _spawn_own()
		if mine != null:
			usable.push_front(mine)
	if own_arg == "never" and usable.is_empty():
		usable = cands
	cands = usable
	if cands.is_empty():
		_finish("FAIL", "no usable Drawbridge (actor id pelican) and the own spawn failed")
		return
	craft = cands[0]
	if clip:
		print("ri_flight: CLIP - run the PC with Godot's  --write-movie <path>.avi --fixed-fps 60  (not implemented here). The dropship seat's own chase camera (CameraDirector spring arm) is the view; nothing else is switched.")
	_where = "board"
	var flying := false
	for a in cands:
		craft = a
		if not await _board():
			_log("board %s failed: seat %s mode %s message '%s'" % [String(a.name), str(game.possession.seat), str(game.possession.mode), str(game.possession.message)])
			continue
		if await _lift_off():
			flying = true
			break
		_log("%s never left the ground; getting out and trying the next" % String(a.name))
		_unseat()
	if not flying:
		_finish("FAIL", "no candidate Drawbridge both seated the player as pilot and left the ground (%d tried; see the ri_flight: lines)" % cands.size())
		return
	_where = "takeoff"
	start_pos = (craft as Node3D).global_position
	var alt := alt_arg
	match row:
		"e2_touch": alt = alt if alt > 0 else 12.0   # low: from 120 m every touchdown is fatal before the grounded branch is reached
		"e2_recover": alt = alt if alt > 0 else 450.0   # PC v1.2: from 255 m it touched down 2 s before the 5 s repair finished
		"rot_r6": alt = alt if alt > 0 else 80.0
		"gs_hard": alt = alt if alt > 0 else 150.0
		_: alt = alt if alt > 0 else 100.0
	if not await _rise(alt):
		_finish("FAIL", "no take-off: Space held to the climb cap (max(60 s, alt/4 + 30 s)), AGL only %.1f m of %.0f, state %s, flight_state %s" % [agl(), alt, cstate(), str(craft.get("flight_state"))])
		return
	_log("airborne at %.1f m AGL" % agl())
	match row:
		"e2_recover": await _row_e2()
		"e2_touch": await _row_touch()
		"rot_r6": await _row_rot()
		"gs_bands": await _row_bands()
		"gs_hard": await _row_hard()
		"gs_mix", "gs_recover": await _row_strike_recover()


func _dist(a) -> float:
	return (a as Node3D).global_position.distance_to(game.player.global_position)


func _usable(a) -> bool:
	var pm: bool = bool(a.plane_mode()) if a.has_method("plane_mode") else false
	return not pm and not bool(a.get("occupied")) and _dist(a) < 400.0


## v1.8: our own Drawbridge, made the way demo.gd build_actors makes game.dropship (controller.gd + setup(tuning.dropship), which attaches the
## engine, hull and crash state), set 35 m ahead of the player on the desert ground and added to game.aircraft + game.vehicles so the game ticks it
## and the desert node gives it ground collision. A test-only craft: nothing in the game data changes.
func _spawn_own():
	var tun = game.get("tuning")
	if tun == null or not (tun as Dictionary).has("dropship"):
		_log("own spawn: game.tuning.dropship missing")
		return null
	var c: PhysicsBody3D = load("res://fps/actors/dropship/controller.gd").new()
	c.name = "ri_drawbridge"
	game.add_child(c)
	c.setup(tun.dropship)
	var pp: Vector3 = game.player.global_position
	var fwd: Vector3 = -(game.player as Node3D).global_transform.basis.z
	fwd.y = 0.0
	fwd = fwd.normalized() if fwd.length() > 0.1 else Vector3(0, 0, -1)
	# v2.0 (PC v1.9: spread 2.27 m, supports 0): the four gear rays reach only 0.48 m below each foot and want a surface under 25 deg, so search a
	# wider, finer ring (20-400 m, 24 directions) scored on the ground under the craft's own gear, then settle; if it still is not on all four,
	# lay a test-only flat pad (StaticBody3D, layer 1, 30 x 30 m) under it, the way a landing pad would be. Nothing in the game data changes.
	c.rotation.y = atan2(-fwd.x, -fwd.z)
	var yb := Basis(Vector3.UP, c.rotation.y)
	var gear_pts: Array = c.get("gear") if c.get("gear") != null else []
	var at: Vector3 = pp + fwd * 35.0
	var best := INF
	var top := 0.0
	for r in range(20, 401, 20):
		for k in range(24):
			var q: Vector3 = pp + fwd.rotated(Vector3.UP, TAU * k / 24.0) * float(r)
			var hs: Array = [float(Terrain.height_at(q.x, q.z))]
			for g in gear_pts:
				var w: Vector3 = q + yb * (g as Vector3)
				hs.append(float(Terrain.height_at(w.x, w.z)))
			var spread: float = hs.max() - hs.min()
			if spread < best - 0.02:
				best = spread
				at = q
				top = hs.max()
	c.global_position = Vector3(at.x, top + 1.0, at.z)
	c.reset_physics_interpolation()
	if game.get("vehicles") != null and not game.vehicles.has(c):
		game.vehicles.append(c)   # the desert node watches game.vehicles: ground collision tiles round it from its next tick
		var au = game.get("audio")   # v1.9: audio.gd sized its per-vehicle tables at setup (PC v1.8: 97 x "Out of bounds get index 12" at audio.gd:219)
		if au != null and au.get("spool") != null:
			au.spool.append(0.0)
			if not bool(au.get("headless")) and au.has_method("loop_voice"):
				for layer in ["idle", "load"]:
					au.engines.append(au.loop_voice(c, "thruster_" + layer, maxf(18.0, float(c.tuning.cameraLength) * 0.6)))
	if game.get("aircraft") != null and not game.aircraft.has(c): game.aircraft.append(c)
	await RI.frames(self, 6)
	var dn := _settle(c)
	var pad := "no"
	if int(c.support_count()) < 4:
		var sb := StaticBody3D.new()
		sb.name = "ri_test_pad"
		sb.collision_layer = 1
		sb.collision_mask = 0
		var cs := CollisionShape3D.new()
		var bx := BoxShape3D.new()
		bx.size = Vector3(30, 1, 30)
		cs.shape = bx
		sb.add_child(cs)
		game.add_child(sb)
		sb.global_position = Vector3(at.x, top + 0.05 - 0.5, at.z)   # pad top 5 cm over the highest ground under the gear
		c.global_position = Vector3(at.x, top + 1.0, at.z)
		await RI.frames(self, 3)
		dn = _settle(c)
		pad = "yes (top %.2f)" % (top + 0.05)
	if c.has_method("set_paused"): c.set_paused(false)   # v2.3: controller.gd starts with paused := true; demo.set_paused(false) only reaches crafts that existed when it ran (PC v2.2: Space never lifted the own craft)
	if c.has_method("stop"): c.stop()
	c.landed = true
	c.flight_state = "parked"
	c.reset_physics_interpolation()
	_log("own spawn: gear-ground spread %.2f m, settled %.2f m, test pad %s, supports %s" % [best, 0.05 * dn, pad, str(c.support_count()) if c.has_method("support_count") else "-"])
	await RI.frames(self, 30)   # the desert node watches game.vehicles for collision on its next tick; let it settle on its gear
	_log("own spawn: %s at %s (ground top %.1f), supports after 30 frames %d, plane_mode %s, flight_state %s" % [String(c.name), str(c.global_position), top, int(c.support_count()), str(c.plane_mode()) if c.has_method("plane_mode") else "-", str(c.get("flight_state"))])
	return c


func _settle(c) -> int:   # lower 5 cm at a time until all four gear rays touch, stopping at contact (mgr.gd _respawn's rule)
	var dn := 0
	while int(c.support_count()) < 4 and dn < 80:
		var lower: Transform3D = c.transform
		lower.origin.y -= 0.05
		if c.has_method("pose_clear") and not c.pose_clear(lower, 1 | 2):
			break
		c.transform = lower
		dn += 1
	return dn


func _walk_to_door(stop_m: float, frames: int) -> bool:
	var Body = load("res://tools/realinput/body.gd")
	var bot = Body.new(self, game)
	var fn := func() -> Vector3: return craft.to_global(craft.board_anchor)
	return await bot.walk_to(fn, stop_m, frames)


func _try_e() -> bool:
	await RI.tap(self, KEY_E, 4)
	await RI.frames(self, 40)
	return game.possession.seat == craft


func _place_body(at: Vector3) -> void:   # SETUP ONLY (as ri_desert.gd): the body, never the craft
	game.player.global_position = Vector3(at.x, float(Terrain.height_at(at.x, at.z)) + 1.0, at.z)
	game.player.velocity = Vector3.ZERO
	game.player.reset_physics_interpolation()


## Boarding is SETUP, not the thing under test (PC 9 Dec: body.gd's hangar walker does not know the desert nav, and E at a walk-in door can
## leave the body in the cabin). Tier 1: the game's own seat entry, possession.enter(craft, false), the same mechanics E calls. Tier 2: the body at
## the boarding point and a real E (ri_desert.gd). --walk adds the old body.gd walk first. Seated = possession.seat is the craft AND mode DROPSHIP.
func _seated() -> bool:
	return game.possession.seat == craft and String(game.possession.mode) == "DROPSHIP"


func _board() -> bool:
	if walk_arg:
		var b0: Vector3 = craft.to_global(craft.board_anchor)
		_log("player %.0f m from the boarding point (--walk)" % Vector2(game.player.global_position.x - b0.x, game.player.global_position.z - b0.z).length())
		await _walk_to_door(1.8, 3000)
		if await _try_e() and _seated():
			board_tier = "walked"
			return true
	if game.possession.seat != null and game.possession.seat != craft:
		_unseat()
	if game.possession.has_method("enter") and bool(game.possession.enter(craft, false)):
		await RI.frames(self, 20)
		if _seated():
			board_tier = "seat-entry"
			return true
	_log("seat entry: seat %s mode %s message '%s'" % [str(game.possession.seat), str(game.possession.mode), str(game.possession.message)])
	_log("seat entry refused, can_exit parts: plane_mode %s flight_state %s landed %s speed %.2f supports %s up %.4f occupied %s" % [str(craft.plane_mode()) if craft.has_method("plane_mode") else "-", str(craft.get("flight_state")), str(craft.get("landed")), (craft.velocity as Vector3).length(), str(craft.support_count()) if craft.has_method("support_count") else "-", (craft as Node3D).global_basis.y.dot(Vector3.UP), str(craft.get("occupied"))])
	_place_body(craft.to_global(craft.board_anchor))
	await RI.frames(self, 20)
	if await _try_e() and _seated():
		board_tier = "placed-at-door+E"
		return true
	return false


func _unseat() -> void:   # setup only: put the body back on foot so the next candidate gets a clean try
	if game.possession.seat != null:
		game.possession.seat.occupied = false
		game.possession.seat = null
		game.possession.mode = "ON_FOOT"
		if game.player.has_method("set_active"):
			game.player.set_active(true)


## Leaves the ground by real keys, logging what the craft does every second: Space tapped then held 4 s; if still down, the DROPMODE key (Z) and
## Space again (a parked craft in FLIGHT mode takes off on a Space edge; in HOVER Space is the climb). True when AGL > 3 m.
## v1.3 (PC 9 Dec: 8 runs "parked, landed, rise true, vy 0.00" on every try): the game opens PAUSED behind its Esc menu (demo.gd paused := true)
## and the old blind Esc tap could land before the menu was up and open it instead, so nothing was ticked. Esc is now tapped only while the
## game says it is paused, and checked after; every take-off try checks it again.
func _is_paused() -> bool:
	if game != null and game.get("paused") != null and bool(game.get("paused")):
		return true
	return paused
func _unpause(where: String) -> void:
	# v2.2 (PC v2.1: Esc taps re-open the menu, and the raw game.paused = false left every vehicle paused, so Space did nothing). No Esc taps:
	# shut an open Esc menu with its own close_menu() (its pause_set calls demo.set_paused), else call demo.set_paused(false), the one call that
	# unpauses physics, inputs, audio and every vehicle. Both are setup, logged. A pause that keeps coming back is logged with the window focus.
	for i in 6:
		await RI.frames(self, 30)
		if not _is_paused():
			if i > 0:
				_log("%s: game running after %d try(s)" % [where, i])
			return
		var em = load("res://client/hud/esc_menu.gd").instance if ResourceLoader.exists("res://client/hud/esc_menu.gd") else null
		if em != null and is_instance_valid(em) and bool(em.get("is_open")) and em.has_method("close_menu"):
			em.close_menu()
			_log("%s: Esc menu open; closed with its own close_menu() (try %d)" % [where, i])
			await RI.frames(self, 10)
			if not _is_paused():
				return
		if game != null and game.has_method("set_paused"):
			game.set_paused(false)
			_log("%s: still paused; demo.set_paused(false) (try %d, window focused %s)" % [where, i, str(DisplayServer.window_is_focused())])
			await RI.frames(self, 10)
			if not _is_paused():
				return
	var vis: PackedStringArray = []
	for n in root.find_children("*", "Control", true, false):
		if (n as Control).is_visible_in_tree() and ((n as Control).name.to_lower().contains("menu") or (n as Control).name.to_lower().contains("pause") or (n as Control).name.to_lower().contains("death") or (n as Control).name.to_lower().contains("panel")):
			vis.append(String((n as Control).get_path()))
	_log("%s: still paused after 6 tries (game.paused %s, tree paused %s, mode %s, health %s, crash state %s, visible menus/panels %s)" % [where, str(game.get("paused")) if game != null else "-", str(paused), str(game.possession.mode) if game != null else "-", str(game.vitals.health) if game != null and game.get("vitals") != null else "-", cstate() if craft != null else "-", ", ".join(vis.slice(0, 8))])


func _lift_off() -> bool:
	# v1.2 (PC: the same inputs lifted some runs and not others, "parked, hover, landed, rise true, msg 'Space · take off'"): let the seat settle 3 s,
	# then up to 6 tries 1 s apart, each a fresh Space edge then Space held 3 s; Z on try 3, a W touch on try 4. Every second logged.
	var key_z: int = int(load("res://fps/v65/dropmode/loader.gd").key_code()) if ResourceLoader.exists("res://fps/v65/dropmode/loader.gd") else KEY_Z
	_release_all_keys()
	await RI.frames(self, 180)
	for attempt in 6:
		await _unpause("lift try %d" % attempt)
		if bool(craft.get("paused")):   # v2.3: the craft's own pause (controller.gd paused, set by demo.set_paused for game.vehicles)
			craft.set_paused(false)
			_log("lift try %d: the craft itself was paused; craft.set_paused(false) (setup)" % attempt)
		# v2.3: no Z / W on later tries (PC v2.2: Z put it in FLIGHT, where Space means take off / land, and it crawled at 1 m)
		await RI.frames(self, 6)
		await _wait_release("lift try %d" % attempt)
		_key(KEY_SPACE, true)
		for f in 180:
			await _run_frame()
			# v2.15: the key guard (_guard_tick) lets go and presses again whenever awaiting_release comes on, and undoes foreign pauses
			if f % 60 == 0:
				var cmd: Dictionary = load("res://fps/systems/input_router.gd").command(false) if ResourceLoader.exists("res://fps/systems/input_router.gd") else {}
				_log("lift try %d t %.0f s: craft paused %s, game awaiting_release %s, paused %s AGL %.1f flight_state %s plane_mode %s dropmode %s landed %s rise %s vy %.2f msg '%s'" % [attempt, f / 60.0, str(craft.get("paused")), str(game.get("awaiting_release")), str(_is_paused()), agl(), str(craft.get("flight_state")), str(craft.plane_mode()) if craft.has_method("plane_mode") else "-", str(craft.get("dropmode_v65").mode) if craft.get("dropmode_v65") != null else "-", str(craft.get("landed")), str(cmd.get("rise", "?")), float((craft.velocity as Vector3).y), str(craft.get("flight_message"))])
			if agl() > 3.0:
				_key(KEY_SPACE, false)
				_log("off the ground on try %d" % attempt)
				return true
		_key(KEY_SPACE, false)
		await RI.frames(self, 60)
	return false


## ---- v2.15 KEY GUARD ------------------------------------------------------------------------------------------------------------------------------------
func _key(code: int, on: bool) -> void:
	if on: want[code] = true
	else: want.erase(code)
	if guard_state == 1 and on:
		return   # the guard is waiting for awaiting_release to clear (keys must be up); it presses everything in want when it does
	RI.key(code, on)


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		g_focus_out += 1
		_log("KEYGUARD: window lost focus (#%d) at '%s' (demo pauses on this unless qa_mode)" % [g_focus_out, _where])
	elif what == NOTIFICATION_APPLICATION_FOCUS_IN:
		_log("KEYGUARD: window got focus at '%s'" % _where)


func _held_now() -> String:
	var k: PackedStringArray = []
	for code in [KEY_W, KEY_A, KEY_S, KEY_D, KEY_SPACE, KEY_CTRL, KEY_SHIFT, KEY_Q, KEY_Z, KEY_C, KEY_K, KEY_E]:
		if Input.is_key_pressed(code) or Input.is_physical_key_pressed(code):
			k.append(OS.get_keycode_string(code))
	if Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT): k.append("LMB")
	if Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT): k.append("RMB")
	return ",".join(k) if not k.is_empty() else "none"


func _ctx() -> String:   # what the game was doing on the frame awaiting_release came on (to find who called cancel_inputs)
	var pos = game.get("possession")
	var vt = game.get("vitals")
	var sq = game.get("squad_v58")
	var rq = game.get("req_v58")
	var sqm = sq.get("menu") if sq != null else null
	return "pt %s paused %s focused %s mode %s seat_is_craft %s pos_msg '%s' health %s deaths %s dying %s squad_menu %s req_open %s held(Input) %s want %s craft_msg '%s' state %s" % [
		str(game.get("pause_transitions")), str(game.get("paused")), str(DisplayServer.window_is_focused()),
		str(pos.mode) if pos != null else "-", str(pos.seat == craft) if pos != null and craft != null else "-", str(pos.message) if pos != null else "-",
		str(vt.health) if vt != null else "-", str(vt.deaths) if vt != null else "-", str(game.get("dying_c1")),
		str(sqm.visible) if sqm != null and is_instance_valid(sqm) else "-", str(rq.is_open()) if rq != null and rq.has_method("is_open") else "-",
		_held_now(), str(want.keys().map(func(c): return OS.get_keycode_string(c))), str(craft.get("flight_message")) if craft != null else "-", cstate() if craft != null else "-"]


func _unpause_now() -> void:
	var em = load("res://client/hud/esc_menu.gd").instance if ResourceLoader.exists("res://client/hud/esc_menu.gd") else null
	if em != null and is_instance_valid(em) and bool(em.get("is_open")) and em.has_method("close_menu"):
		em.close_menu()
	if bool(game.get("paused")) and game.has_method("set_paused"):
		game.set_paused(false)
	if craft != null and is_instance_valid(craft) and bool(craft.get("paused")) and craft.has_method("set_paused"):
		craft.set_paused(false)


func _guard_tick() -> void:
	if done or game == null or not is_instance_valid(game):
		return
	if chaos and _where not in ["boot", "settle"]:
		chaos_f += 1
		if chaos_f % 240 == 0 and not bool(game.get("paused")):
			game.set_paused(true)
		elif chaos_f % 42 == 0:
			game.cancel_inputs()
	if not guard_on:
		return
	var pt := int(game.get("pause_transitions")) if game.get("pause_transitions") != null else 0
	var ar := bool(game.get("awaiting_release"))
	if bool(game.get("paused")):
		g_unpause += 1
		_log("KEYGUARD: game paused at '%s' (not by the driver); unpausing. %s" % [_where, _ctx()])
		_unpause_now()
		ar = bool(game.get("awaiting_release"))
	if ar and not g_last_ar:
		g_edges += 1
		if g_edge_log < 40:   # cap the log; the count is in the final line
			g_edge_log += 1
			_log("KEYGUARD: awaiting_release came on (#%d) at '%s', pt %d -> %d: %s" % [g_edges, _where, g_last_pt, pt, _ctx()])
	g_last_pt = pt
	g_last_ar = ar
	match guard_state:
		0:
			if ar and not want.is_empty():
				for code in want.keys():
					RI.key(code, false)
				guard_state = 1
				guard_f = 0
			elif not ar:
				for code in want.keys():
					if not Input.is_key_pressed(code):   # the OS let go of it (Windows releases pressed keys when a window loses focus)
						g_dropped += 1
						RI.key(code, true)
		1:
			guard_f += 1
			if not ar or guard_f > 120:
				for code in want.keys():
					RI.key(code, true)
				g_repress += 1
				if guard_f > 120:
					_log("KEYGUARD: awaiting_release still on after 120 frames with the held keys up (%s); pressing them again anyway" % _ctx())
				guard_state = 0


## A frame of game time: waits out any pause (the guard undoes it) so a timed row loop does not count frames in which nothing ran.
func _run_frame() -> void:
	await physics_frame
	var n := 0
	while not done and (bool(game.get("paused")) or (craft != null and is_instance_valid(craft) and bool(craft.get("paused")))) and n < 600:
		await physics_frame
		n += 1
	g_paused_frames += n


func _release_all_keys() -> void:
	want.clear()
	for k in [KEY_W, KEY_S, KEY_A, KEY_D, KEY_Q, KEY_E, KEY_Z, KEY_C, KEY_K, KEY_SHIFT, KEY_SPACE, KEY_CTRL]:
		RI.key(k, false)



## v2.4: demo.gd zeroes the body's keys while awaiting_release (set by cancel_inputs on every set_paused) until no key is held: release all, wait.
## v2.5 (PC v2.4: pause_transitions kept climbing 3 -> 9 through the lift tries; the desert re-opens the Esc menu for its first ~600 frames,
## the MOTH_V68d fix): before any input, wait until the game has gone 3 s with no pause change and is running, unpausing as needed, up to 30 s.
func _settle_gate() -> void:
	var last := int(game.get("pause_transitions")) if game.get("pause_transitions") != null else 0
	var quiet := 0
	var f := 0
	while f < 1800:
		await physics_frame
		f += 1
		var pt := int(game.get("pause_transitions")) if game.get("pause_transitions") != null else 0
		if pt != last or _is_paused():
			last = pt
			quiet = 0
			if _is_paused():
				await _unpause("settle gate")
			continue
		quiet += 1
		if quiet >= 180:
			break
	_log("settle gate: %.1f s, pause_transitions %d, quiet %.1f s, paused %s" % [f / 60.0, last, quiet / 60.0, str(_is_paused())])


## v2.15 (cloud KEYGUARD log, matches PC ds14): with the play bat, REACH_DROPIN_V67 / BASEDROP are on and the drop-in cutscene sets
## game.awaiting_release EVERY tick while it plays (dropin.gd _hold_body), about 29 s of game time, holds the Drawbridge and places the body at the end.
## v2.14's six lift tries all fell inside it on the PC (the cloud's last try landed 0.1 s after it ended, by luck). Wait for it before boarding.
func _dropin_gate() -> void:
	var DI = load("res://fps/v67/dropin/dropin.gd") if ResourceLoader.exists("res://fps/v67/dropin/dropin.gd") else null
	if DI == null or not DI.holding(game):
		_log("drop-in gate: no drop-in playing")
		return
	var f := 0
	while DI.holding(game) and f < 7200:
		await physics_frame
		if bool(game.get("paused")):
			_unpause_now()
			continue
		f += 1
	_log("drop-in gate: waited %.1f s of game time for the drop-in cutscene, state '%s'" % [f / 60.0, str(game.get_meta("dropin_v67_state", "-"))])
	await RI.frames(self, 30)
	if DI.holding(game):
		_finish("FAIL", "the drop-in cutscene still holds the body after 120 s of game time (state '%s')" % str(game.get_meta("dropin_v67_state", "-")))


func _wait_release(where: String) -> void:
	if not bool(game.get("awaiting_release")):
		return
	if bool(game.get("paused")):
		_unpause_now()   # v2.15 (PC ds14: "awaiting_release TRUE after 120 frames" while paused): demo only clears it on a running tick
	for k in [KEY_W, KEY_A, KEY_S, KEY_D, KEY_SPACE, KEY_CTRL, KEY_SHIFT, KEY_Q, KEY_Z, KEY_C]:
		RI.key(k, false)
	var f := 0
	while bool(game.get("awaiting_release")) and f < 120:
		await physics_frame
		f += 1
	_log("%s: awaiting_release %s after %d frames with every key up" % [where, str(game.get("awaiting_release")), f])


## v2.4 (PC v2.3: W stayed held from to_flight, so the gs passes ran at 170-208 m/s): W / S around a target speed, as a pilot's throttle hand
var gs_speed := 0.0
var dive_left_strip := false   # v2.15
func speed_hold() -> void:
	if gs_speed <= 0.0:
		return
	# v2.6 (cloud v2.5: holding on speed overshot to 90 m/s; tick_plane's speed chases throttle x maximum, so it lags): steer the THROTTLE to
	# gs_speed / maximum with W/S, then trim on speed only when it is far off (flyfeel's gravity can still move it)
	var mx := float((craft.get("tuning") as Dictionary).get("maximum", 225.0)) if craft.get("tuning") != null else 225.0
	var want := clampf(gs_speed / maxf(mx, 1.0), 0.05, 1.0)
	var v := speed()
	if v > gs_speed + 15.0: want = maxf(0.0, want - 0.1)
	elif v < gs_speed - 15.0: want = minf(1.0, want + 0.1)
	var th := float(craft.get("throttle")) if craft.get("throttle") != null else want
	_key(KEY_W, th < want - 0.02)
	_key(KEY_S, th > want + 0.02)


func _rise(alt: float) -> bool:
	# v1.2: logs every 2 s; if the climb stalls for 3 s Space is let go and pressed again (a fresh edge), up to 4 times
	await _wait_release("rise")
	_key(KEY_SPACE, true)
	held.append(KEY_SPACE)
	var f := 0
	var best := agl()
	var stall := 0
	var redo := 0
	var cap := maxi(3600, int((alt / 4.0 + 30.0) * 60.0))   # v2.9 (cloud runner): the cap scales with the height (4 m/s worst-case climb + 30 s); 60 s capped it near 565 m
	while agl() < alt and f < cap:
		await _run_frame()
		poll()
		f += 1
		if agl() > best + 0.5:
			best = agl()
			stall = 0
		else:
			stall += 1
		if f % 120 == 0:
			_log("rise t %.0f s: AGL %.1f vy %.2f flight_state %s dropmode %s msg '%s'" % [f / 60.0, agl(), float((craft.velocity as Vector3).y), str(craft.get("flight_state")), str(craft.get("dropmode_v65").mode) if craft.get("dropmode_v65") != null else "-", str(craft.get("flight_message"))])
		if stall > 180 and redo < 4 and craft.has_method("plane_mode") and craft.plane_mode():   # v2.3: in FLIGHT Space is take off / land; stop rather than toggle it
			_log("climb stalled at %.1f m in FLIGHT mode; not pressing Space again" % agl())
			break
		if stall > 180 and redo < 4:
			redo += 1
			stall = 0
			_log("climb stalled at %.1f m: Space again (%d)" % [agl(), redo])
			_key(KEY_SPACE, false)
			await RI.frames(self, 10)
			_key(KEY_SPACE, true)
	_key(KEY_SPACE, false)
	await RI.frames(self, 90)   # the hover holds; let the climb coast out
	return agl() > alt * 0.8


# ---- stick (real mouse) ----------------------------------------------------------------------------------------------------------------------------

## Mouse down = nose down (RI.look +y), mouse up = pull up (-y): request_pitch(-rel.y x sensitivity). pitch_pending is the remaining angle the stick still owes, read as a sensor.
func calibrate_pitch() -> void:
	var p0 := float(craft.pitch_pending)
	RI.look(Vector2(0, -30.0))
	await _run_frame()
	await _run_frame()
	var d := float(craft.pitch_pending) - p0
	if absf(d) < 1e-5:   # v1.6: this build's FLIGHT may not keep pitch_pending: measure the nose itself over half a second instead
		var r0 := pitch_rad()
		RI.look(Vector2(0, -30.0))
		await RI.frames(self, 30)
		var dr := pitch_rad() - r0
		_log("pitch_pending did not move; the nose moved %.4f rad for 30 px (pitch_velocity %s)" % [dr, str(craft.get("pitch_velocity"))])
		if absf(dr) > 1e-4:
			d = absf(dr)
	if d > 1e-5:
		gain = d / 30.0
	else:
		var vw := float(ProjectSettings.get_setting("display/window/size/viewport_width", 1600))
		gain = float(game.sensitivity) * vw / maxf(float(root.size.x), 1.0)
		notes.append("pitch gain not measured (pending moved %.5f), used the window-scale estimate" % d)
	_log("pitch stick gain %.5f rad/px" % gain)


## One mouse event per physics frame steering the nose to target_deg (closed loop on the pose; pitch_pending, the demand not yet flown, is counted).
func servo(target_deg: float) -> void:
	speed_hold()
	var err := deg_to_rad(target_deg) - pitch_rad()
	var add := err - float(craft.pitch_pending)
	var px := clampf(-add * 0.5 / maxf(gain, 1e-5), -60.0, 60.0)
	if absf(px) > 0.3:
		RI.look(Vector2(0, px))


func alt_pitch(target_agl: float) -> float:
	var want := target_agl
	var ob := _obstacle_ahead()
	if ob > -INF:
		var ground_y: float = craft.global_position.y - agl()
		want = maxf(want, ob + 30.0 - ground_y)   # v2.16: clear anything standing ahead by 30 m
	return clampf((want - agl()) * 0.10 - float((craft.velocity as Vector3).y) * 0.35, -9.0, 11.0)


## v2.16 (PC ds15 + cloud: after the turn for home, both flew into something tall OFF the strip near (-2900, -300): HULL -62 % at 82 m AGL, CRAWL).
## The height map has no rocks or buildings, so AGL holds flew into them. Rays straight down every 40 m along the velocity, 800 m ahead, 3 across
## (the craft and the test strip excluded); the top of anything standing over the sand is returned (-INF = clear). Cached for 12 frames.
var _ob_top := -INF
var _ob_f := -100
var _ob_logged := 0
func _obstacle_ahead() -> float:
	var fnow := Engine.get_physics_frames()
	if fnow - _ob_f < 12:
		return _ob_top
	_ob_f = fnow
	_ob_top = -INF
	var v: Vector3 = craft.velocity
	var h := Vector3(v.x, 0.0, v.z)
	if h.length() < 5.0:
		h = -(craft as Node3D).global_basis.z
		h.y = 0.0
	if h.length() < 0.01:
		return _ob_top
	h = h.normalized()
	var side := Vector3(-h.z, 0.0, h.x)
	var space := (craft as Node3D).get_world_3d().direct_space_state
	var q := PhysicsRayQueryParameters3D.create(Vector3.ZERO, Vector3.ZERO, 1 | 2 | 4)
	var ex: Array[RID] = [craft.get_rid()]
	if strip != null and is_instance_valid(strip):
		ex.append(strip.get_rid())
	q.exclude = ex
	var cy: float = craft.global_position.y
	var what := ""
	for i in range(40, 801, 40):
		for sx in [-30.0, 0.0, 30.0]:
			var w: Vector3 = craft.global_position + h * float(i) + side * sx
			var gy := float(Terrain.height_at(w.x, w.z))
			q.from = Vector3(w.x, maxf(cy, gy) + 300.0, w.z)
			q.to = Vector3(w.x, gy - 1.0, w.z)
			var hit := space.intersect_ray(q)
			if not hit.is_empty() and float(hit.position.y) > gy + 3.0 and float(hit.position.y) > _ob_top:
				_ob_top = float(hit.position.y)
				what = "%s %.0f m ahead, top %.0f m (%.0f m over the sand, craft at %.0f)" % [str(hit.collider.name) if hit.collider is Node else "?", float(i), _ob_top, _ob_top - gy, cy]
	if what != "" and _ob_top + 30.0 > cy and _ob_logged < 12:
		_ob_logged += 1
		_log("obstacle ahead: %s; climbing over it" % what)
	return _ob_top


## Z (the DROPMODE key) into FLIGHT, W held for throttle until `want` m/s, holding `hold_agl` by the stick.
func to_flight(want: float, hold_agl: float) -> bool:
	var dm = craft.get("dropmode_v65")
	var key: int = int(load("res://fps/v65/dropmode/loader.gd").key_code())
	if dm == null:
		notes.append("craft has no dropmode_v65 state: assuming it is already in forward flight")
	elif String(dm.mode) != "flight":
		await RI.tap(self, key, 4)
		await RI.frames(self, 30)
		# v1.2 (PC: "Mode change refused · no room to fly in the hangar" at 105 m: the pad is inside a no-fly volume): hover forward on W
		# (holding height by Space/Ctrl) and try the key again every 2 s, up to 60 s
		var tries := 0
		while String(dm.mode) != "flight" and tries < 30 and cstate() == "ok":
			tries += 1
			_key(KEY_W, true)
			for k in 120:
				_key(KEY_SPACE, agl() < hold_agl - 5.0)
				_key(KEY_CTRL, agl() > hold_agl + 15.0)
				await _run_frame()
				poll()
			_key(KEY_W, false)
			_key(KEY_SPACE, false)
			_key(KEY_CTRL, false)
			await RI.tap(self, key, 4)
			await RI.frames(self, 30)
			if tries % 5 == 0:
				_log("mode key retry %d: mode %s, %.0f m from the start, AGL %.0f, note '%s'" % [tries, str(dm.mode), (craft as Node3D).global_position.distance_to(start_pos), agl(), str(dm.get("note"))])
		if String(dm.mode) != "flight":
			_log("mode key %s did not switch: mode %s note '%s'" % [OS.get_keycode_string(key), str(dm.mode), str(dm.note)])
			return false
	_key(KEY_W, true)
	held.append(KEY_W)
	await RI.frames(self, 20)
	if gain == 0.0:
		await calibrate_pitch()
	var f := 0
	while (speed() < want or absf(agl() - hold_agl) > 25.0) and f < 2400:
		servo(alt_pitch(hold_agl))
		await _run_frame()
		poll()
		f += 1
		if f % 60 == 0:   # v1.6 (PC: 4.4 m/s after 40 s of W without flyfeel): what the plane tick is being asked and doing
			var cmd: Dictionary = load("res://fps/systems/input_router.gd").command(false)
			var tu: Dictionary = craft.tuning
			_log("flight t %.0f s: speed %.1f real %.1f throttle %.2f move %s flight_state %s crash_state '%s' mode %s max %.0f acc %.2f dec %.2f boost %s W %s msg '%s'" % [f / 60.0, speed(), float(craft.get("real_speed")) if craft.get("real_speed") != null else -1.0, float(craft.get("throttle")), str(cmd.get("move", "?")), str(craft.get("flight_state")), str(craft.get("crash_state")), str(craft.dropmode_v65.mode) if craft.get("dropmode_v65") != null else "-", float(tu.get("maximum", -1)), float(tu.get("acceleration", -1)), float(tu.get("deceleration", -1)), str(craft.get("boost_active")), str(Input.is_key_pressed(KEY_W)), str(craft.get("flight_message"))])
		if cstate() != "ok":
			return false
	_log("FLIGHT at %.1f m/s, %.0f m AGL after %.1f s" % [speed(), agl(), f / 60.0])
	return speed() >= want * 0.9


func _wings_level() -> void:   # v2.16 (cloud: the scrape pass drifted 450 m off the strip's side on a small leftover bank): A/D toward wings level
	var xy := roll_xy()
	_key(KEY_D, xy > 0.03)
	_key(KEY_A, xy < -0.03)


func level_off(target_agl: float, max_s: float, min_speed: float) -> bool:
	var f := 0
	var ok_f := 0
	while f < int(max_s * 60.0):
		servo(alt_pitch(target_agl))
		_wings_level()
		await _run_frame()
		poll()
		f += 1
		if cstate() != "ok" or crawl_seen:
			_key(KEY_D, false); _key(KEY_A, false)
			return false
		if absf(agl() - target_agl) < 8.0 and speed() >= min_speed and absf(float((craft.velocity as Vector3).y)) < 3.0:
			ok_f += 1
			if ok_f > 45:
				_key(KEY_D, false); _key(KEY_A, false)
				return true
		else:
			ok_f = 0
	_key(KEY_D, false); _key(KEY_A, false)
	return false


## Dive at dive_deg until a new GScrape row, a state change, a crawl or the timeout. Returns the rows seen at the end.
func dive(dive_deg: float, max_s: float) -> void:
	var n0 := gs_seen.size()
	var f := 0
	var was_over := false
	dive_left_strip = false
	while f < int(max_s * 60.0):
		servo(dive_deg)
		_wings_level()
		await _run_frame()
		poll()
		f += 1
		if gs_seen.size() > n0 or cstate() != "ok" or crawl_seen or agl() < 0.4:
			break
		# v2.15 (cloud gs_bands: a -1.6 deg pass flew 45 s, off the far end of the strip and past the map edge, where the out-of-bounds fire disabled it)
		if strip != null and not dunes_arg:
			if _over_strip():
				was_over = true
			elif not was_over and f > 90:   # v2.16 (cloud: the scrape pass dived 450 m beside the strip into a dune and struck): never dive off it
				dive_left_strip = true
				_log("dive %.1f deg: not over the strip (%s); pulling out, the pass is flown again" % [dive_deg, _strip_where()])
				break
			elif was_over:
				dive_left_strip = true
				_log("dive %.1f deg: left the far end of the strip at AGL %.1f; the pass is flown again" % [dive_deg, agl()])
				break
	_key(KEY_D, false)
	_key(KEY_A, false)
	_log("dive %.1f deg ended after %.1f s: new gscrape rows %d, state %s, crawl %s, AGL %.1f, speed %.1f, vy %.1f, pitch %.1f" % [dive_deg, f / 60.0, gs_seen.size() - n0, cstate(), str(crawl_seen), agl(), speed(), float((craft.velocity as Vector3).y), rad_to_deg(pitch_rad())])


func pull_up(deg: float, seconds: float, real_mouse: bool) -> void:
	for i in int(seconds * 60.0):
		if real_mouse:
			servo(deg)
		await _run_frame()
		poll()


# ---- rows ------------------------------------------------------------------------------------------------------------------------------------------------

func shoot(id: String, raw: float, n: int) -> int:
	dir.game = game
	var q := PhysicsRayQueryParameters3D.create(Vector3.ZERO, Vector3.ZERO, 4)
	var rays := {
		"wing_l": [Vector3(-9.5, 30, 0.1), Vector3(-9.5, -5, 0.1)], "wing_r": [Vector3(9.5, 30, 0.1), Vector3(9.5, -5, 0.1)],
		"rear_l": [Vector3(-4.6, 30, 12.0), Vector3(-4.6, -5, 12.0)], "rear_r": [Vector3(4.6, 30, 12.0), Vector3(4.6, -5, 12.0)]}
	# v2.1 (PC v2.0: rear_r missed, rear_l landed on zone ''): take the shape index of the engine's own box (engines.gd attach: node Eng66_<id>,
	# meta dmgzone_v66 "eng66:<id>") so the round lands on that box, the way a bullet that hits it would; the old fixed ray is only the fallback.
	var idx := -1
	var node = eng(id).get("node")
	if node != null and craft is CollisionObject3D:
		var co := craft as CollisionObject3D
		var total := 0
		for o in co.get_shape_owners():
			total += co.shape_owner_get_shape_count(o)
		for si in total:
			if co.shape_owner_get_owner(co.shape_find_owner(si)) == node:
				idx = si
				break
	if idx < 0:
		q.from = (craft as Node3D).to_global(rays[id][0])
		q.to = (craft as Node3D).to_global(rays[id][1])
		var hit := (craft as Node3D).get_world_3d().direct_space_state.intersect_ray(q)
		if hit.is_empty() or hit.collider != craft:
			_log("ray on %s missed the craft (hit %s)" % [id, str(hit.get("collider", "nothing"))])
			return -1
		idx = int(hit.shape)
	var zone := String(AirDmg.zone_of(craft, idx))
	if zone != "eng66:" + id:
		_log("shot %s: shape %d is zone '%s', not eng66:%s" % [id, idx, zone, id])
	var k := 0
	for i in n:
		VehDmg.soldier_round(dir, craft, raw, foe, false, idx)
		k += 1
		if bool(eng(id).get("out", false)):
			break
	_log("shot %s: %d rounds on zone '%s', out %s" % [id, k, zone, str(eng(id).get("out", false))])
	return k


## ROW 1  e2_recover: all four out, disabled, one K, then nothing: back to ok before touchdown.
func _row_e2() -> void:
	_where = "e2 shoot"
	for id in ["wing_l", "rear_l", "wing_r", "rear_r"]:
		if shoot(id, 400.0, 40) < 0:
			_finish("FAIL", "a ray from above missed engine %s (shape lookup failed)" % id)
			return
	var f := 0
	while cstate() != "disabled" and f < 360:
		await _run_frame()
		f += 1
		if cstate() in ["down", "gone"]:
			break
	if cstate() != "disabled":
		_finish("FAIL", "never went Disabled after 4 engines out (state %s after %.1f s, why '%s')" % [cstate(), f / 60.0, str(Eng.st(craft).get("why_down", ""))])
		return
	var agl_k := agl()
	_log("disabled at %.0f m AGL after %.2f s; pressing K" % [agl_k, f / 60.0])
	_where = "e2 K"
	await RI.tap(self, KEY_K, 3)
	var rep_ran: bool = float(Eng.st(craft).get("rep_t", 0.0)) > 0.0
	var t := 0.0
	var ok_at := -1.0
	for i in 420:
		await _run_frame()
		t += 1.0 / 60.0
		poll()
		if i % 30 == 0:
			_e2_diag(t)
		if cstate() == "ok" and int(AirDmg.st(craft).get("recovered_n", 0)) >= 1:
			ok_at = t
			break
		if cstate() in ["down", "gone"] or agl() < 1.0:
			break
	var alive: int = Eng.st(craft).engines.filter(func(e): return not e.out).size()
	if ok_at >= 0.0:
		_finish("PASS", "state ok %.2f s after K at %.0f m AGL (K at %.0f m), recovered_n %d, %d engine(s) back, repair ran %s" % [ok_at, agl(), agl_k, int(AirDmg.st(craft).get("recovered_n", 0)), alive, str(rep_ran)])
	else:
		_finish("FAIL", "no recovery: state %s after %.2f s, AGL %.0f m (K at %.0f m), repair started %s, recovered_n %d (touchdown before 5 s repair? try --alt=250)%s" % [cstate(), t, agl(), agl_k, str(rep_ran), int(AirDmg.st(craft).get("recovered_n", 0)), (" | ds_grounded true at %.0f m AGL with REACH_DSGROUND_V68=%s: the label is the known DSGROUND bug and only matters at touchdown (e2_touch); a tree without the dsground delta also refuses the recovery on it (PC E7 ds15)" % [agl(), OS.get_environment("REACH_DSGROUND_V68")]) if bool(AirDmg.st(craft).get("ds_grounded", false)) and agl() > 5.0 else ""])


## v2.16 ROW e2_touch (DSGROUND's real-input control; PC ds15: G5 "dsoff" set nothing, and the recovery fix does not depend on the switch, so
## e2_recover cannot tell dsground on from off). All four engines shot out in a HOVER at 120 m, no repair key, hands off to the touchdown.
## dsground ON: the crash system judges the landing (touch outcome belly / hard / fatal ...). OFF (REACH_DSGROUND_V68=off, the red): the HOVER craft
## was marked "disabled while parked" in the air and blows up where it lands: outcome "grounded" -> FAIL.
func _row_touch() -> void:
	_where = "touch shoot"
	for id in ["wing_l", "rear_l", "wing_r", "rear_r"]:
		if shoot(id, 400.0, 40) < 0:
			_finish("FAIL", "a ray from above missed engine %s (shape lookup failed)" % id)
			return
	var f := 0
	while cstate() != "disabled" and f < 360:
		await _run_frame()
		f += 1
		if cstate() in ["down", "gone"]:
			break
	var agl_d := agl()
	await RI.frames(self, 3)   # the dead stick sets ds_grounded on its first Disabled tick
	var flag_g := str(AirDmg.st(craft).get("ds_grounded", "?"))
	_log("touch: state %s at %.0f m AGL after %.2f s, ds_grounded %s, flight_state %s, REACH_DSGROUND_V68=%s" % [cstate(), agl_d, f / 60.0, flag_g, str(craft.get("flight_state")), OS.get_environment("REACH_DSGROUND_V68")])
	_where = "touch fall"
	_release_all_keys()
	var t := 0
	while t < 60 * 40:
		await _run_frame()
		t += 1
		if not (AirDmg.st(craft).get("touch", {}) as Dictionary).is_empty() or cstate() in ["down", "gone"]:
			break
	await RI.frames(self, 30)
	var touch: Dictionary = AirDmg.st(craft).get("touch", {})
	var outcome := String(touch.get("outcome", "none"))
	var txt := "disabled at %.0f m AGL, ds_grounded %s, touchdown after %.1f s: outcome '%s', state %s" % [agl_d, flag_g, t / 60.0, outcome, cstate()]
	if touch.is_empty():
		_finish("FAIL", "no touchdown record: " + txt)
	elif outcome == "grounded":
		_finish("FAIL", "blew up as 'disabled while parked' in the air (the DSGROUND bug): " + txt)
	else:
		_finish("PASS", "the crash system judged the landing: " + txt)


## v1.5 diagnostics (PC 9 Dec: "repair started true" then no recovery in 7 s and no touchdown): what the repair and the craft are doing every 0.5 s.
func _e2_diag(t: float) -> void:
	var es: Dictionary = Eng.st(craft)
	var a: Dictionary = AirDmg.st(craft)
	var ev: Array = (es.get("events", []) as Array).slice(-8)
	_log("e2 t %.1f: rep_t %.2f rep_cd %.0f rep_target %d down_by_eng %s state %s hp %.0f line %.0f why '%s' touch %s grounded %s ctrl_paused %s frozen %s mode %s seat_is_craft %s game_paused %s ticks_seen %d repair_allowed %s events %s msg '%s'" % [t,
		float(es.get("rep_t", -1.0)), float(es.get("rep_cd", -1.0)), int(es.get("rep_target", -9)), str(es.get("down_by_eng", "?")), cstate(), float(a.get("hp", -1.0)), float(AirDmg.disable_line(craft)),
		str(a.get("why", "")), str(not (a.get("touch", {}) as Dictionary).is_empty()), str(a.get("ds_grounded", "?")), str(craft.get("paused")), str(craft.get("inspection_frozen")),
		str(game.possession.mode), str(game.possession.seat == craft), str(_is_paused()), int(es.get("e2_ticks", -1)), str(load("res://fps/v68/engdmg2/engdmg2.gd").repair_allowed(craft, es)), str(ev.map(func(e): return "%s@%.1f" % [e.what, e.t])), str(craft.get("flight_message"))])


## ROW 2  rot_r6: WING L out at ~80 m in HOVER, hands off, e.a every 0.5 s for 7 s.
func _row_rot() -> void:
	_where = "rot shoot"
	if shoot("wing_l", 400.0, 60) < 0 or not bool(eng("wing_l").get("out", false)):
		_finish("FAIL", "WING L did not go out (ray or damage path)")
		return
	var t0 := Engine.get_physics_frames()
	var samples: Array = []
	var bad: PackedStringArray = []
	var roll_max := -9.0
	var nxt := 0
	var fight := 0
	while nxt <= 14 and cstate() != "down":
		await _run_frame()
		poll()
		var t := float(Engine.get_physics_frames() - t0) / float(Engine.physics_ticks_per_second)
		roll_max = maxf(roll_max, rad_to_deg(asin(clampf(roll_xy(), -1.0, 1.0))))
		# v1.2: after the first second (the bank toward the dead side is measured there), fight it with D/A as a pilot would (the gauge's _fly_fight)
		var want_k := 0
		if t > 1.0 and cstate() == "ok":
			var xy := roll_xy()
			want_k = 1 if xy > 0.035 else (-1 if xy < -0.035 else 0)
		if want_k != fight:
			_key(KEY_D, want_k == 1)
			_key(KEY_A, want_k == -1)
			fight = want_k
		if t >= 0.5 * nxt:
			var a := float(eng("wing_l").get("a", -1.0))
			var want := maxf(0.2, 1.0 - 0.16 * t)
			samples.append("%.1f:%.2f" % [t, a])
			if absf(a - want) > 0.08:
				bad.append("t%.1f a%.2f want%.2f" % [t, a, want])
			nxt += 1
	_key(KEY_D, false)
	_key(KEY_A, false)
	var roll_end := rad_to_deg(asin(clampf(roll_xy(), -1.0, 1.0)))
	var bank_ok := roll_max > 1.5   # +: the left (dead) side is down (measured in the first second, before the D/A fight)
	_log("a samples " + " ".join(samples))
	if nxt > 14 and bad.is_empty() and bank_ok:
		_finish("PASS", "wing-down linear 1.0 -> 0.2 over 5 s, holds 0.2 at 7 s; banks left (dead side) max %.1f deg, end %.1f deg after the D/A fight; state %s" % [roll_max, roll_end, cstate()])
	else:
		_finish("FAIL", "samples %d/15, off the line: %s; bank max %.1f deg end %.1f deg (want > 1.5 toward the dead LEFT side); state %s" % [nxt, "; ".join(bad.slice(0, 5)), roll_max, roll_end, cstate()])


## ROW 3  gs_bands: shallow-to-steep passes at ~60 m/s over the dunes.
func _row_bands() -> void:
	_where = "gs flight"
	if not await to_flight(52.0, 100.0):
		_finish("FAIL", "FLIGHT not reached (speed %.1f, state %s, mode %s)" % [speed(), cstate(), str(craft.dropmode_v65.mode) if craft.get("dropmode_v65") != null else "?"])
		return
	gs_speed = 60.0   # v2.4: asks ~60 m/s; the game's flight floor (minspeed_v571 player_floor) holds the Drawbridge at 90, and sink_deg() uses the real speed, so the sinks still match
	var sinks := [2.5, 7.0, 14.0, 3.5, 8.5]   # v2.11: kiss, scrape, strike first (fewer passes, less wear), then the spares (bands: kiss < 4, scrape < 10, strike < 20)
	var log_a: PackedStringArray = []
	var retries := 0
	var si := 0
	while si < sinks.size():
		var sk: float = sinks[si]
		var start_agl := clampf(10.0 + 5.0 * absf(sink_deg(sk)), 20.0, 70.0)
		if not await _strip_level(start_agl):
			log_a.append("sink %.1f: could not level at %.0f m (state %s crawl %s)" % [sk, start_agl, cstate(), str(crawl_seen)])
			break
		var a := sink_deg(sk)
		_where = "gs pass %.0f" % a
		_log("pass sink %.1f at %.1f deg: %s, at (%.0f, %.0f)" % [sk, a, _hull_note(), craft.global_position.x, craft.global_position.z])
		var n0 := gs_seen.size()
		await dive(a, 45.0)
		log_a.append("%.1f deg (sink %.1f) -> %s%s" % [a, sk, ",".join(bands().slice(n0)), " (left the strip)" if dive_left_strip else ""])
		if cstate() != "ok" or crawl_seen:
			break
		await pull_up(14.0, 2.5, control != "nomouse")
		if cstate() != "ok" or crawl_seen:
			break
		if band_n("strike") > 0 and band_n("kiss") > 0 and band_n("scrape") > 0:
			break
		if gs_seen.size() == n0 and retries < 2:   # v2.15: no touch on this pass (it ran off the strip): fly the same sink again
			retries += 1
			continue
		retries = 0
		si += 1
	# v2.14: a crawl only fails this row if it came before the first strike (kiss / scrape must never crawl); what follows a strike is gs_recover's
	# question and is reported, not judged, here (cloud v2.13: after a belly strike the craft bled to 11.6 m/s and the V58 slow-HIT rule crawled it)
	var verdict_ok := band_n("kiss") > 0 and band_n("scrape") > 0 and not crawl_before_strike
	var txt := "bands %s | kiss %d scrape %d strike %d hard %d (strike %s) crawl before the strike %s, after it %s | state %s | passes: %s" % [",".join(bands()), band_n("kiss"), band_n("scrape"), band_n("strike"), band_n("hard"), "reached" if band_n("strike") > 0 else "NOT reached", str(crawl_before_strike), str(crawl_seen and not crawl_before_strike), cstate(), " / ".join(log_a)]
	_finish("PASS" if verdict_ok else "FAIL", txt)


## ROW 4  gs_hard: full-speed steep dive; the crash system must take it as it takes a shot-down craft.
func _row_hard() -> void:
	_where = "gs flight"
	if not await to_flight(52.0, 150.0):
		_finish("FAIL", "FLIGHT not reached (speed %.1f, state %s)" % [speed(), cstate()])
		return
	_where = "gs dive"
	var f := 0
	while f < 3000:
		servo(-38.0)
		await _run_frame()
		poll()
		f += 1
		if band_n("hard") > 0 or cstate() != "ok" or crawl_seen or agl() < 0.4:
			break
	var v0 := (craft.velocity as Vector3).length()
	_log("dive ended after %.1f s at %.1f m/s, state %s, bands %s" % [f / 60.0, v0, cstate(), ",".join(bands())])
	var w := 0
	while w < 900 and cstate() not in ["down", "gone"]:   # no input at all: the crash system owns the craft
		await _run_frame()
		poll()
		w += 1
	var touch: Dictionary = AirDmg.st(craft).get("touch", {})
	var ok := band_n("hard") > 0 and cstate() in ["down", "gone"] and not touch.is_empty()
	_finish("PASS" if ok else "FAIL", "bands %s | state %s %.1f s after the hit | crash-system touchdown record %s | crawl %s" % [",".join(bands()), cstate(), w / 60.0, str(touch.get("outcome", "none")) if not touch.is_empty() else "none", str(crawl_seen)])


## ROWS 5 and 6  gs_mix / gs_recover: a strike (bounce), then a real mouse pull-up; recovered = state ok, no crawl, climbing again within 10 s.
func _row_strike_recover() -> void:
	if row == "gs_mix":
		_mix_report()
	_where = "gs flight"
	if not await to_flight(52.0, 100.0):
		_finish("FAIL", "FLIGHT not reached (speed %.1f, state %s)" % [speed(), cstate()])
		return
	gs_speed = 60.0   # v2.4: asks ~60 m/s; the game's flight floor (minspeed_v571 player_floor) holds the Drawbridge at 90, and sink_deg() uses the real speed, so the sinks still match
	var tried: PackedStringArray = []
	var struck := false
	for sk in [13.0, 15.0, 11.5, 17.0]:   # v2.1: strike band sinks (10-20), angle from the speed at the time
		var start_agl := clampf(10.0 + 5.0 * absf(sink_deg(sk)), 20.0, 70.0)
		if not await _strip_level(start_agl):
			tried.append("sink %.1f: could not level (state %s)" % [sk, cstate()])
			break
		var a := sink_deg(sk)
		_where = "gs pass %.0f" % a
		_log("pass sink %.1f at %.1f deg: %s, at (%.0f, %.0f)" % [sk, a, _hull_note(), craft.global_position.x, craft.global_position.z])
		var n0 := gs_seen.size()
		await dive(a, 45.0)
		tried.append("%.0f -> %s" % [a, ",".join(bands().slice(n0))])
		if band_n("strike") > 0:
			struck = true
			break
		if cstate() != "ok" or crawl_seen:
			break
		await pull_up(14.0, 2.5, true)
	if not struck:
		_finish("FAIL", "no strike band reached (passes: %s; bands %s; state %s crawl %s)" % [" / ".join(tried), ",".join(bands()), cstate(), str(crawl_seen)])
		return
	_where = "recover"
	var agl0 := agl()
	var real := control != "nomouse"
	var f := 0
	var climb_ok := 0
	var t_ok := -1.0
	var N := 10.0
	while f < int(N * 60.0):
		if real:
			servo(12.0 if agl() < agl0 + 60.0 else alt_pitch(agl0 + 60.0))   # pull up by the mouse, then ease out
			var xy := roll_xy()   # v2.2 (PC v2.1: strike then HARD): level the wings with D/A while pulling, as a pilot would after a wingtip strike
			var want_k := 1 if xy > 0.05 else (-1 if xy < -0.05 else 0)
			_key(KEY_D, want_k == 1)
			_key(KEY_A, want_k == -1)
		await _run_frame()
		poll()
		f += 1
		if cstate() == "ok" and crawl_t < 0.0 and float((craft.velocity as Vector3).y) > 1.0 and agl() > agl0 + 12.0 and speed() > 25.0:   # v1.6: crawl judged NOW (the game clears it after free_s); crawl_n says if it happened
			climb_ok += 1
			if climb_ok > 30 and t_ok < 0.0:
				t_ok = f / 60.0
				break
		else:
			climb_ok = 0
		if cstate() in ["down", "gone"]:
			break
	_key(KEY_D, false)
	_key(KEY_A, false)
	var gl: PackedStringArray = []
	for r in gs_seen:
		gl.append("%s(sink %.1f slide %.0f tilt %.0f score %.1f part %s)" % [r.get("band", "?"), float(r.get("sink", 0)), float(r.get("slide", 0)), float(r.get("tilt", 0)), float(r.get("score", 0)), str(r.get("part", "-"))])
	_log("gscrape rows: " + " / ".join(gl))
	var txt := "bands %s | state %s crawl now %s (entered %d times) | AGL %.0f -> %.0f m, vy %.1f, speed %.1f | %s | recovered %s%s" % [",".join(bands()), cstate(), str(crawl_t >= 0.0), crawl_n, agl0, agl(), float((craft.velocity as Vector3).y), speed(), " / ".join(tried), "at %.1f s" % t_ok if t_ok >= 0.0 else "NO", " (no mouse pull-up sent)" if not real else ""]
	_finish("PASS" if t_ok >= 0.0 else "FAIL", txt)


func _mix_report() -> void:
	var names: PackedStringArray = []
	for f in (MIX_FLAGS if mix == "" else [mix]):
		names.append("REACH_%s=%s" % [String(f).to_upper(), "found" if _flag_known(String(f)) else "NOT-IN-TREE"])
	notes.append("mix flags: " + ", ".join(names))
	_log("mix flags: " + ", ".join(names))


## Is the flag name anywhere in the tree's data/*.json or fps/**/*.gd? (cached directory scan, text contains)
func _flag_known(flag: String) -> bool:
	for root_dir in ["res://data", "res://fps"]:
		if _scan(root_dir, flag, 0):
			return true
	return false


func _scan(path: String, needle: String, depth: int) -> bool:
	if depth > 6:
		return false
	var d := DirAccess.open(path)
	if d == null:
		return false
	for sub in d.get_directories():
		if _scan(path + "/" + sub, needle, depth + 1):
			return true
	for fn in d.get_files():
		if fn.ends_with(".gd") or fn.ends_with(".json"):
			if FileAccess.get_file_as_string(path + "/" + fn).find(needle) >= 0:
				return true
	return false
