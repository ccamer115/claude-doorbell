## fps_21 scripted-strike check for n18 (storm lightning stutter). RB-G11_REPORT.md section 3. Test code only, no game change. Fiction: a video game.
## UNTESTED (13 Dec 2026): never parsed or run by Godot. The smoke test was stopped during the tree import because Costa was playing on the PC.
## Put this file in <tree>\tests\v67surv\ (it extends probe_surv.gd there). FPS21_HOWTO.txt has the command lines.
##   godot [engine args] --path <tree> --script res://tests/v67surv/fps21_strike.gd -- [--win=1600x900] [--control=hitch] [--far-brg=R] [--near-brg=R]
## Sequence: boot survival, wait for the load screen and the warm-ups, skip the drop-in, stand at the Anvil start [29, 78] looking across Firebase Command and
## the Vehicle Depot, 60 settle frames, then: +0.0 s storm on (depth 0.85, gust 0.5), +1.0 s far strike 140 m, +3.0 s near strike 70 m, +5.0 s summary.
## over_100ms counts the frames that END after the far strike call. Red control: --control=hitch sleeps 150 ms at the near strike and must print FAIL.
## The frame split (SplitMark + frame_pre_draw / post_draw, DIAGSPLIT / DIAGLONG lines) is copied from baseline\surv_peak8.gd.
extends "res://tests/v67surv/probe_surv.gd"

## The play row (PLAY.bat of Test Builds\LAN_READY_2026-12-12_0629), carried here so every PC and both arms run the same switches.
## Left out: REACH_EXPORTED_V58 (exported builds only). REACH_FLYIN_V69 is forced off (as PLAY_NOFLYIN) so the body starts on the ground.
## A switch already set in the shell wins (it is listed in the FPS21 env line).
const ROW_ON := "DESFPS_V66 SURVIVAL_V67 AGGRO_SQUAD_V66 AGGRO_V66 AIBUDGET_RAYS_V66 BFBOARD_V66 BFCAM_V66 BFCAMLAG_V66 BFDOORPILOT_V66 BFDOORSEAT_V66 BFGROUND_V66 BFHATCH_V66 BFHELI_V66 BFHELIHOLD_V66 BFHELIPROXY_V66 BFJET_V66 BFMAPZOOM_V66 BFNOQ_V66 BFSEATS_V66 BFSPEED_V66 BFWALKIN_V66 BFWALKINPILOT_V66 CHOPPERGRIP_V66 CITYMERGE_V66 CITYSMALL_V66 COBRALOCK_V66 COVLIGHT_V66 CPFOLLOW_V66 CPPSOLDIER_V66 CPWARM_V66 CRAFTGROUND_V66 CRAFTGUNS_V66 CRAFTPROXY_V66 CRAFTW1_ROSTER_V66 CRAFTW1_SEATS_V66 CRAFTW1_V66 CRAFTW1_WALK_V66 CRAFTW1_ZONES_V66 CRASHCONTACT_V66 CRASHROCKWARM_V66 CRASHSITE_V66 CRASHWARM_V66 DEATHCAM_V66 DEATHCLIPS_V66 DESDRAW_V66 DESERTGAME_V66 DESFAR_V66 DESFARHIT_V66 DESLIGHT_V66 DESLOAD_V66 DESMERGE_V66 DESMERGEFIX_V66 DESQUIET_V66 DESRISE_V66 DESSCALE_V66 DESSPLIT2_V66 DESUNCAP_V66 DESWARM_V66 DOORGUN_V66 EDGERESET_V66 ELEPHANTAA_V66 ELEPHANTARMS_V66 ELEPHANTDECK_V66 ELEPHANTDEPLOY_V66 ELEPHANTSOLID_V66 ELEPHANTSPAWN_V66 ENTRYZONE_V66 EXITHOLD_V66 EXITLATCH_V66 FARGROUND_V66 FLIGHTMAP_YAWMOUSE_V66 GHOSTFIX_V66 GROUNDSTAMP_V66 GUNCACHE_V66 HEALTHPOP_V66 HIGHBORN7_V66 HITLERP_V66 HOVERPROXY_V66 JETSTALL_V66 LANCE_AIR01_V66 LANCEGUNS_V66 LANDPROXY_V66 LEANACC_V66 LEGREST_V66 LIVEMERGE_V66 LSSTRIP_V66 MANUALINTERP_V66 MAPTELEPORT_V66 MOVMERGE_V66 NAMES_V1 OOBMISSILE_V66 PARKSETTLE_V66 PELCRAB_V66 PELICAN77_V66 PELSITE_V66 PELSITE_WALK56_V66 PRELOAD_V66 RADARRIDERS_V66 RAMFEEL_V66 RAMGATE_V66 RAMKILL_V66 RECOILSUSP_V66 ROCKCELL_V66 SABREENTRY_V66 SETTLE_V66 SHELLKILL_V66 SKINSOLDIER_V66 SNDGUARD_V66 SOLDIERCLOCK30_V66 SPARTANJUMP_V66 SPBPAINT_V66 TACMAP3D_V66 TACORDERS_V66 TACWASD_V66 TANKREPORT_V66 TILEFAST_V66 TRACKSND_V66 TWINSALVO_V66 VEHFLAT_V66 VEHSWEEP_CLIPS_V66 VEHSWEEP_EDGE_V66 VEHSWEEP_EXIT_V66 VEHSWEEP_FLIGHT_V66 VEHSWEEP_PELICAN_V66 VEHSWEEP_SPEED_V66 VEHSWEEP_SUSP_V66 VEHSWEEP_TILT_V66 VEHSWEEP_TORCH_V66 VEHSWEEP_TRAIL_V66 VEHSWEEP_ZOOM_V66 VGWARM_V66 VTOLMOMENTUM_V66 VULENGINES_V66 VULFIX_V66 VULGUNS_V66 WALKERFEET_V66 WALLMERGE_V66 WARMSWEEP_V66 WFXSHARE_V66 WFXWARM_V66 WHEELCAMBER_V66 WRAITHFX_V66 WRAITHSHOT_V66 DROPIN_V67 BASEDROP_V67 BEETLEGUNS_V67 SURVDROP_V67 MOVENOISE_V67 FLIGHTCTL_V67 BOMBARDLAG2_V67 DESERTRIM_V67 TANKCAM_V67 BOMBARDLAG_V67 SURVCLEAR_V67 SURVPAD_V67 SURVCREDITS_V67 BOMBERRUNS_V67 TACPOI_V67 TANKVOL_V67 BULLRANGE_V67 HOVERDROP_V67 GEARFAST_V67 TACMODELS_V67 ONERETICLE_V67 DOORTURN_V67 SPLASHUP_V67 ZKEEP2_V67 S4GPADS_V67 S4GSTART_V67 S4GAIRSINK_V67 S4GSKIP_V67 S4GSPAWN_V67 S4GPLATE_V67 S4GRIM_V67 S4GSTAIRS_V67 ENGFX_V68 PELMODEFX_V66 SNDPICK_V67 S4GSQUADS_V67 PLASMAFLIP_V67 REQINSIDE_V68 NOSEFWD_V68 HEXGRID_V69 BEETLESLOW_V68 RIDGEFIX_V68 CRUSHCOVER_V68 PARKHOLD_V68 ABOARDCRUSH_V68 AMALAIR_V68 TANKFOLLOW_V68 FARSHELL_V68 BASERESPAWN_V68 UNSTICKEXC_V68 FFX02_CHILDFOLLOW_V68 FFX02_SHEARPOSE_V68 FFX02_CRUMPLEDARK_V68 STALLFLIGHT_V69 FREEFALL_V68 ROLLTAKEOFF_V69 ROLLLAND_V69 DSGROUND_V68 HOVERTRIM_V68 TILTSAFE_V68 ELEVUP_V68 KILLCREDIT_V68 RIDERFIRE_V68 TANKGUNNER_V68 ROCKFIT_V68 SHIPCOLL_V68 BEETLEFIX_V68 FIRETIME_V68 VEHSMOKE_V68 VEHSMOKE_MORE_V68 WRECKREST_V68 AIRBAL_V68 BLASTWALL_V68 DBSLIDE_V68 HOVERWEIGHT_V69 BAYEXIT_V69 BOOST_V69 LABELFIX_V68 SPREADPAIRS_V68 HEARNATIVE_V68 BANSHEE_NOHANDOVER_V68 JETSTALL_NODOUBLE_V68 JETSTALL_ONEGEE_V68 JETSTALL_CRAFTSTALL_V68 MOTHP3_V69"
const ROW_OFF := "HUDCENTRE_V66 BFINTERP_V66 ELEPHANTDROP_V66 INTERPVIS_V66 S4GTURRETS_V67 BASEGUN_V67 TACMAPREAL_V69 STRIKE_V69 SIGHTNATIVE_V68 SOLDIERTIER_V68 FLYIN_V69"
const ROW_VAL := "DESERT_SOLDIERS=medium DESLIGHT_SHADOW_SPLITS=2 MOVENOISE_STRENGTH=1.5 DESLIGHT_SHADOW_M=200 DESLIGHT_CONTRAST=1.05 DESLIGHT_SATURATION=1.2 DESLIGHT_SUN_COLOR=ffd59c DESLIGHT_SHADOW_NORMAL_BIAS=3 DESLIGHT_SHADOW_SPLIT_1=0.15 DESLIGHT_SHADOW_PX=4096"

const AT := Vector2(29.0, 78.0)          ## data/v66/desert/desert.json anvil_player_start
const DEPOT := Vector2(-83.0, 104.0)     ## data/v67/s4g.json, the depot console

var far_brg := INF
var near_brg := INF
var control_arg := ""
var win := ""
var st: Node = null

var _meas_on := false
var _t_en := 0
var _t_far := 0
var _t_near := 0
var _over := 0
var _pre_over := 0
var _worst := 0.0
var _worst_draw := 0.0
var _frames := 0
var _seen := {"light_far": false, "light_near": false, "bolt": false}
var _paused_seen := false


func _initialize() -> void:
	var preset: Array = []
	for name in ROW_ON.split(" ", false):
		_row(name, "on", preset)
	for name in ROW_OFF.split(" ", false):
		_row(name, "off", preset)
	for kv in ROW_VAL.split(" ", false):
		_row(kv.get_slice("=", 0), kv.get_slice("=", 1), preset)
	print("FPS21 env: play row set; %d switches were already set in the shell%s" % [preset.size(), ": " + " ".join(preset) if not preset.is_empty() else ""])
	OS.set_environment("REACH_SURVIVAL_START_S", "0")   # the run clock at 0: wave 1 is at 2:00, the storm run at about 10:00
	if OS.get_environment("DIAG_MS") == "":
		OS.set_environment("DIAG_MS", "100")
	for a in OS.get_cmdline_user_args():
		var s := String(a)
		if s.begins_with("--control="):
			control_arg = s.substr(10)
		elif s.begins_with("--win="):
			win = s.substr(6)
		elif s.begins_with("--far-brg="):
			far_brg = float(s.substr(10))
		elif s.begins_with("--near-brg="):
			near_brg = float(s.substr(11))
	super._initialize()   # boots fps/scenes/main.tscn and defers _run(); it also forces a 1600x900 window, undone here
	if win == "":
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	else:
		var wh := win.split("x")
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
		DisplayServer.window_set_size(Vector2i(int(wh[0]), int(wh[1])))
		root.size = Vector2i(int(wh[0]), int(wh[1]))


func _row(name: String, v: String, preset: Array) -> void:
	var k := "REACH_" + name
	if OS.get_environment(k) == "":
		OS.set_environment(k, v)
	elif OS.get_environment(k) != v:
		preset.append("%s=%s" % [k, OS.get_environment(k)])


func _abort(why: String) -> void:
	print("FPS21-STRIKE strikes_fired=0 verdict=INVALID (%s)" % why)
	quit(1)


func _run() -> void:
	var LS = load("res://client/v60/loadscreen/loadscreen.gd")
	var W = load("res://fps/v66/wfxwarm/warm.gd")
	for i in 20:
		await process_frame
	var w0 := Time.get_ticks_msec()
	while (LS.active() or (W.on() and not bool(W.done))) and Time.get_ticks_msec() - w0 < 420000:
		await create_timer(0.5, true, false, true).timeout
	if LS.active() or (W.on() and not bool(W.done)):
		_abort("load screen or warm-up still going after 420 s")
		return
	print("FPS21 load done after %.1f s (wfxwarm on %s done %s)" % [(Time.get_ticks_msec() - w0) / 1000.0, str(W.on()), str(W.done)])
	load("res://tests/v66common/unpause_v66.gd").unpause(game)
	print("SURVPROBE start: ", await DropInWait.clear(self, game))
	surv = Surv.get_for(game)
	if surv == null:
		_abort("no survival node")
		return
	await _on_foot()
	var found: Array = []
	for n in root.find_children("*", "Node3D", true, false):
		var sc = n.get_script()
		if sc != null and String(sc.resource_path).ends_with("desert/storm/storm_view.gd"):
			found.append(n)
	if found.size() != 1:
		_abort("storm_view nodes found: %d, want 1" % found.size())
		return
	st = found[0]
	# stand at the start, look along the bisector of Command and the Depot
	var F: Vector3 = Surv.xz(Surv.val("firebase", [0, 0]))
	var to_f := (Vector2(F.x, F.z) - AT).normalized()
	var to_d := (DEPOT - AT).normalized()
	var look := (to_f + to_d).normalized()
	var pos := Vector3(AT.x, 0.0, AT.y)
	pos.y = Surv.ground(pos) + 0.2
	game.player.global_position = pos
	if game.player.get("last_safe") != null:
		game.player.last_safe = pos
	game.player.velocity = Vector3.ZERO
	game.player.rotation = Vector3(0.0, atan2(-look.x, -look.y), 0.0)
	if game.player.get("eye") != null:
		game.player.eye.rotation = Vector3.ZERO
	game.player.reset_physics_interpolation()
	for i in 60:
		await process_frame
	var cam := root.get_camera_3d()
	if cam == null:
		_abort("no camera")
		return
	var cp := cam.global_position
	var fwd := -cam.global_basis.z
	var view_brg := atan2(fwd.z, fwd.x)   # the bearing convention of st._strike: (cos, sin) on x, z
	if far_brg == INF:
		far_brg = view_brg - 0.35
	if near_brg == INF:
		near_brg = view_brg + 0.2
	var near_at := cp + Vector3(cos(near_brg), 0.0, sin(near_brg)) * 70.0 + Vector3(0, 20, 0)
	var near_in_view := cam.is_position_in_frustum(near_at)
	var off_start := Vector2(cp.x - AT.x, cp.z - AT.y).length()
	var arm := "B(04 applied)" if "strike_near" in st else "A(plain)"
	var pose := "arm %s; mode %s; camera (%.1f, %.1f, %.1f), %.1f m from the start, %.1f m above ground, forward (%.2f, %.2f, %.2f), run clock %.1f s; storm quality %s calm %s; far brg %.2f near brg %.2f (near in view %s)" % [
		arm, String(game.possession.mode), cp.x, cp.y, cp.z, off_start, cp.y - Surv.ground(cp), fwd.x, fwd.y, fwd.z, float(surv.clock), String(st.quality), str(st.calm), far_brg, near_brg, str(near_in_view)]
	print("FPS21 pose: ", pose)

	var comp0 := _pipes()
	var fired0 := int(st.strikes_fired)
	st.next_strike = st.schedule.size()   # no scheduled strikes: only the two scripted ones
	st.active = true
	st.forced_depth = 0.85
	st.forced_gust = 0.5
	st.depth = 0.85
	st.gust = 0.5
	st.apply()
	_t_en = Time.get_ticks_usec()
	_meas_on = true
	while true:
		await process_frame
		var now := Time.get_ticks_usec()
		if bool(game.get("paused")):
			_paused_seen = true
		if _t_far == 0 and now - _t_en >= 1000000:
			_t_far = now
			st._strike(cam.global_position, 140.0, far_brg, false, 1)
		elif _t_far != 0 and _t_near == 0 and now - _t_en >= 3000000:
			_t_near = now
			st._strike(cam.global_position, 70.0, near_brg, true, 2)
			if control_arg == "hitch":
				OS.delay_msec(150)
		if _t_near != 0 and now - _t_en >= 5000000 and now - _t_near >= 2000000:
			break
	_meas_on = false

	var fired := int(st.strikes_fired) - fired0
	var comp1 := _pipes()
	var moved := Vector2(cam.global_position.x - AT.x, cam.global_position.z - AT.y).length()
	var bad: Array = []
	if fired != 2: bad.append("strikes_fired %d" % fired)
	if String(game.possession.mode) != "ON_FOOT": bad.append("not on foot")
	if moved > 5.0: bad.append("camera %.1f m from the start" % moved)
	if not near_in_view: bad.append("near strike out of view")
	if not bool(_seen.light_near): bad.append("near flash light never on")
	if not bool(_seen.bolt): bad.append("bolt never drawn")
	if _paused_seen: bad.append("game paused during the window")
	var verdict := "INVALID" if not bad.is_empty() else ("PASS" if _over == 0 else "FAIL")
	var sz := DisplayServer.window_get_size()
	print("FPS21-STRIKE strikes_fired=%d over_100ms=%d worst_ms=%.1f worst_draw_ms=%.1f pipe_compiles_delta=%d pipe_total=%d frames=%d pre_strike_over_100ms=%d light_far=%s light_near=%s bolt_seen=%s arm=%s win=%dx%d scale3d=%.3f gpu='%s' control='%s' verdict=%s%s" % [
		fired, _over, _worst, _worst_draw, comp1 - comp0, comp1, _frames, _pre_over, str(_seen.light_far), str(_seen.light_near), str(_seen.bolt), arm, sz.x, sz.y,
		root.scaling_3d_scale, RenderingServer.get_video_adapter_name(), control_arg, verdict, "" if bad.is_empty() else " (" + "; ".join(bad) + ")"])
	quit(0)


func _pipes() -> int:
	var sum := 0.0
	for k in ["PIPELINE_COMPILATIONS_CANVAS", "PIPELINE_COMPILATIONS_MESH", "PIPELINE_COMPILATIONS_SURFACE", "PIPELINE_COMPILATIONS_DRAW", "PIPELINE_COMPILATIONS_SPECIALIZATION"]:
		sum += maxf(0.0, _dg_mon(k))
	return int(sum)


# ---- the frame split, from surv_peak8.gd (gated on the strike window instead of the survival clock) ----

var _dg_added: Array = []
var _dg_hooked := false
var _dg_last := -1
var _dg_nodes := 0
var _dg_pc := {}

func _dg_mon(nm: String) -> float:
	var id = Performance.get(nm)
	return float(Performance.get_monitor(id)) if id != null else -1.0

func _dg_trace() -> void:
	if not _dg_hooked:
		_dg_hooked = true
		node_added.connect(func(nd): if _dg_added.size() < 600: _dg_added.append(nd))
		_dg_nodes = int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT))
	var now := Time.get_ticks_usec()
	var ms := (now - _dg_last) / 1000.0 if _dg_last >= 0 else 0.0
	_dg_last = now
	var pcn := ["PIPELINE_COMPILATIONS_CANVAS", "PIPELINE_COMPILATIONS_MESH", "PIPELINE_COMPILATIONS_SURFACE", "PIPELINE_COMPILATIONS_DRAW", "PIPELINE_COMPILATIONS_SPECIALIZATION"]
	var pc := {}
	for k in pcn:
		pc[k] = _dg_mon(k)
	var nodes := int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT))
	var thr := float(OS.get_environment("DIAG_MS"))
	if ms > thr and _meas_on:
		var cnt := {}
		for nd in _dg_added:
			if is_instance_valid(nd):
				var key := "%s<%s" % [nd.get_class(), String(nd.get_parent().name) if nd.get_parent() != null else "-"]
				cnt[key] = int(cnt.get(key, 0)) + 1
		var top: Array = []
		for key in cnt:
			top.append([int(cnt[key]), key])
		top.sort_custom(func(a, b): return a[0] > b[0])
		var tops := ""
		for e in top.slice(0, 12):
			tops += " %s=%d" % [e[1], e[0]]
		var dpc := ""
		for k in pcn:
			dpc += " %s=%+d" % [k.replace("PIPELINE_COMPILATIONS_", ""), int(pc[k] - float(_dg_pc.get(k, pc[k])))]
		print("DIAGLONG %.1f ms at +%.2f s proc %.1f phys %.1f nodes %+d pipelines:%s added %d %s" % [ms, (now - _t_en) / 1000000.0, Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0, Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS) * 1000.0, nodes - _dg_nodes, dpc, _dg_added.size(), tops])
	_dg_pc = pc
	_dg_nodes = nodes
	_dg_added.clear()

const SP_SRC := "extends Node\nvar tag := \"a\"\nvar box: Dictionary\nfunc _process(_d):\n\tbox[tag] = Time.get_ticks_usec()\nfunc _physics_process(_d):\n\tif tag == \"a\":\n\t\tif not box.has(\"pa\"): box[\"pa\"] = Time.get_ticks_usec()\n\t\tbox[\"ns\"] = int(box.get(\"ns\", 0)) + 1\n\telse:\n\t\tbox[\"pb\"] = Time.get_ticks_usec()\n"
var _sp := {}
var _sp_hooked := false
var _sp_post := -1
var _sp_rm: Array = []

func _sp_hook() -> void:
	_sp_hooked = true
	var s := GDScript.new()
	s.source_code = SP_SRC
	s.reload()
	for t in ["a", "b"]:
		var n := Node.new()
		n.set_script(s)
		n.set("tag", t)
		n.set("box", _sp)
		n.name = "SplitMark_" + t
		n.process_mode = Node.PROCESS_MODE_ALWAYS
		n.process_priority = -2147483647 if t == "a" else 2147483647
		n.process_physics_priority = -2147483647 if t == "a" else 2147483647
		root.add_child(n)
	RenderingServer.frame_pre_draw.connect(func(): _sp["pre"] = Time.get_ticks_usec())
	RenderingServer.frame_post_draw.connect(_sp_on_post)
	node_removed.connect(func(nd): if _sp_rm.size() < 600: _sp_rm.append("%s<%s" % [nd.get_class(), String(nd.get_parent().name) if nd.get_parent() != null else "-"]))

func _sp_d(k0: String, k1: String) -> float:
	return (int(_sp[k1]) - int(_sp[k0])) / 1000.0 if _sp.has(k0) and _sp.has(k1) else -1.0

func _sp_on_post() -> void:
	var now := Time.get_ticks_usec()
	_sp["post"] = now
	var tot := (now - _sp_post) / 1000.0 if _sp_post >= 0 else 0.0
	var thr := float(OS.get_environment("DIAG_MS"))
	if _meas_on:
		if st != null:   # what was drawn this frame (tells the arms apart: with 04 the far strike keeps the light off)
			if _t_far != 0 and _t_near == 0 and st.light.visible:
				_seen.light_far = true
			if _t_near != 0:
				if st.light.visible:
					_seen.light_near = true
				if st.bolt.visible:
					_seen.bolt = true
		if _t_far != 0:
			_frames += 1
			_worst = maxf(_worst, tot)
			_worst_draw = maxf(_worst_draw, _sp_d("pre", "post"))
			if tot > 100.0:
				_over += 1
		elif tot > 100.0:
			_pre_over += 1
	if tot > thr and _meas_on:
		var cnt := {}
		for k in _sp_rm:
			cnt[k] = int(cnt.get(k, 0)) + 1
		var top: Array = []
		for k in cnt:
			top.append([int(cnt[k]), k])
		top.sort_custom(func(x, y): return x[0] > y[0])
		var tops := ""
		for e in top.slice(0, 10):
			tops += " %s=%d" % [e[1], e[0]]
		var gap := (int(_sp["pa"]) - _sp_post) / 1000.0 if _sp.has("pa") and _sp_post >= 0 else -1.0
		print("DIAGSPLIT %.1f ms at +%.2f s | before physics %.1f | physics %.1f (%d steps) | physics->wrapper %.1f | wrapper %.1f | nodes _process %.1f | tail (deferred/delete/nav/sync) %.1f | draw %.1f | removed %d%s" % [tot, (now - _t_en) / 1000000.0, gap, _sp_d("pa", "pb"), int(_sp.get("ns", 0)), _sp_d("pb", "w"), _sp_d("w", "a"), _sp_d("a", "b"), _sp_d("b", "pre"), _sp_d("pre", "post"), _sp_rm.size(), tops])
	_sp_post = now
	_sp.clear()
	_sp_rm.clear()

func _process(_delta: float) -> bool:
	if not _sp_hooked:
		_sp_hook()
	_sp["w"] = Time.get_ticks_usec()
	_dg_trace()
	return false
