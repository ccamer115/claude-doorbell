## V68 FIRESND gauge (10 Dec 2026, Costa's ~10th report): "in the Bull, the tank or the Scorpion, a far shot is really quiet, a near shot gets the tank noise; not the
## explosion, the sound when the shell leaves the barrel". Fiction: a video game.
##   godot --headless --path . --script res://tests/v68firesnd/probe_firesnd.gd
## What it does, per shell-gun vehicle in the played desert (PLAY.bat's switches via the runner's --base-env): seats the PLAYER for real (possession.enter), then pulls
## the vehicle's own _fire() (what the left mouse button reaches) four times: a NEAR shell (barrel down) and a FAR shell (barrel up), each with the listener (the current
## camera) 8 m and 40 m from the barrel for that pull (the chase camera's distance to the barrel moves with where you aim). It records every voice that starts.
## Headless Godot mixes nothing, so each voice's level is what the engine would mix at the listener:
##   AudioStreamPlayer3D: volume_db + attenuation(d, unit_size, model), capped at max_db, silent past max_distance (Godot's own law); AudioStreamPlayer: volume_db.
## FIRE = voices started by the trigger pull itself (the barrel); IMPACT = voices started after it (printed for the record).
## Checks per vehicle (NAME: PASS|FAIL):
##   FS-<id>-LEVEL   the fire sound's summed level varies by at most FS_TOL_DB (1.5 dB) over near/far shells and camera 8/40 m   (the bug: it moved with the aim)
##   FS-<id>-SAME    the same sound files play at the trigger for every pull (V68: a far shell the package declines loses the package's barrel boom)
##   FS-<id>-AT      every positional fire voice is within 4 m of the muzzle (never at the shell or the impact)
##   FS-<id>-LOUD    the quietest fire sound at least FS_LOUD_DB (-9 dB)
##   FS-<id>-FIRED / LANDED   setup witnesses: every pull made a fire sound; the far shell lands at least 3x as far out as the near one
## Final line FSPROBE: PASS|FAIL (n bad). Arm: REACH_FIRESND_V68=on. Red: REACH_FIRESND_V68=off (= V68 as played) must FAIL on LEVEL.
extends SceneTree

const RI := preload("res://tools/realinput/ri.gd")
const UNPAUSE := "res://tests/v66common/unpause_v66.gd"
const LOADSCREEN := "res://client/v60/loadscreen/loadscreen.gd"
const Terrain := preload("res://sim/v66/desert/terrain.gd")

var game
var fails := 0
var seen := {}   # player instance id -> [playing, stream, pos]


func _initialize() -> void:
	root.size = Vector2i(1600, 900)
	print("FSPROBE switch REACH_FIRESND_V68='%s' vehicles %s" % [OS.get_environment("REACH_FIRESND_V68"), _env("FS_VEH", "all")])
	game = (load("res://fps/scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(game)
	create_timer(float(_env("FS_WATCHDOG_S", "560"))).timeout.connect(func():
		print("FSPROBE: FAIL WATCHDOG")
		quit(3))
	_run.call_deferred()


func _env(k: String, d: String) -> String:
	var v := OS.get_environment(k).strip_edges()
	return v if v != "" else d


func _check(name: String, ok: bool, msg: String) -> void:
	print("%s: %s (%s)" % [name, "PASS" if ok else "FAIL", msg])
	if not ok:
		fails += 1


func _wait_ready() -> void:
	var calm := 0
	var f := 0
	var LS = load(LOADSCREEN) if ResourceLoader.exists(LOADSCREEN) else null
	var W = load("res://fps/v66/wfxwarm/warm.gd") if ResourceLoader.exists("res://fps/v66/wfxwarm/warm.gd") else null
	while f < 15000:
		var a := Time.get_ticks_usec()
		await process_frame
		f += 1
		var ms := float(Time.get_ticks_usec() - a) / 1000.0
		var ls_done: bool = LS == null or not LS.active()
		var dl = root.find_child("DesLoadV66", true, false)
		var dl_done: bool = dl == null or not (dl as Node).is_processing()
		var dw = root.find_child("DesWarm", true, false)
		var dw_done: bool = dw == null or bool(dw.get("done"))
		var wfx_done: bool = W == null or not W.on() or bool(W.done)
		calm = calm + 1 if (ms < 60.0 and ls_done and dl_done and dw_done and wfx_done) else 0
		if f > 300 and calm >= 60:
			break
	print("FSPROBE ready after %d frames" % f)


func _unpause() -> void:
	if ResourceLoader.exists(UNPAUSE):
		load(UNPAUSE).unpause(game)
	else:
		game.set_paused(false)


# ---- the voices ----------------------------------------------------------------------------------------------------------------------------------------

func _players() -> Array:
	var out: Array = []
	for n in root.find_children("*", "AudioStreamPlayer3D", true, false):
		out.append(n)
	for n in root.find_children("*", "AudioStreamPlayer", true, false):
		out.append(n)
	return out


func _snap() -> void:
	seen.clear()
	for p in _players():
		seen[p.get_instance_id()] = [bool(p.playing), p.stream, float(p.get_playback_position())]


## voices that started since the last snapshot (new node playing, or a pooled voice re-stamped with a stream / restarted)
func _started() -> Array:
	var out: Array = []
	for p in _players():
		if not bool(p.playing):
			continue
		var k: int = p.get_instance_id()
		var was = seen.get(k)
		var fresh: bool = was == null or not bool(was[0]) or was[1] != p.stream   # a voice already playing the same stream is a loop wrap (an engine), not a start (PC run 10 Dec: the Grizzly's engine counted as a fire voice)
		if fresh:
			out.append(p)
	return out


func _listener() -> Vector3:
	var cam := root.get_viewport().get_camera_3d()
	return cam.global_position if cam != null else Vector3.ZERO


func _heard_db(p: Node, lis: Vector3) -> float:
	if p is AudioStreamPlayer3D:
		var q := p as AudioStreamPlayer3D
		var d := lis.distance_to(q.global_position)
		if q.max_distance > 0.0 and d > q.max_distance:
			return -80.0
		var r := d / maxf(q.unit_size, 0.001)
		var att := 0.0
		match q.attenuation_model:
			AudioStreamPlayer3D.ATTENUATION_INVERSE_DISTANCE:
				att = linear_to_db(1.0 / (r + 0.00001))
			AudioStreamPlayer3D.ATTENUATION_INVERSE_SQUARE_DISTANCE:
				att = linear_to_db(1.0 / (r * r + 0.00001))
			AudioStreamPlayer3D.ATTENUATION_LOGARITHMIC:
				att = -20.0 * log(r + 0.00001) / log(10.0)
			_:
				att = 0.0
		return minf(att + q.volume_db, q.max_db)
	return float(p.get("volume_db"))


func _sum_db(dbs: Array) -> float:
	var pw := 0.0
	for x in dbs:
		pw += pow(10.0, float(x) / 10.0)
	return 10.0 * log(maxf(pw, 1e-9)) / log(10.0)


func _desc(p: Node, lis: Vector3, muzzle: Vector3) -> Dictionary:
	var pos3 := p is AudioStreamPlayer3D
	var at: Vector3 = (p as Node3D).global_position if pos3 else Vector3.INF
	return {"kind": "3D" if pos3 else "2D", "file": String(p.stream.resource_path).get_file() if p.stream != null else "?", "db": _heard_db(p, lis),
		"vol": float(p.get("volume_db")), "from_muzzle": at.distance_to(muzzle) if pos3 else 0.0, "from_lis": at.distance_to(lis) if pos3 else 0.0,
		"unit": float(p.get("unit_size")) if pos3 else 0.0, "maxd": float(p.get("max_distance")) if pos3 else 0.0, "path": str(p.get_path()).right(60)}


# ---- one shot --------------------------------------------------------------------------------------------------------------------------------------------

func _shot(v: Node, pitch: float, cam_d: float) -> Dictionary:
	# the same _fire() the left mouse button reaches (vehicle tick: cmd.fire -> _fire -> _launch_shell), with the barrel set to `pitch` (rad; low = a near landing,
	# up = a far one) and the listener (the current camera) put cam_d metres behind and above the muzzle for that trigger pull (the chase camera's distance to the barrel
	# changes with where you aim: measured with the real mouse in the Wraith, 21.5 m looking down vs 12.3 m looking up)
	await RI.frames(self, 2)
	var pmin := float((v.guns as Dictionary).get("pitch_min", -0.1))
	var pmax := float((v.guns as Dictionary).get("pitch_max", 0.6))
	v.turret_pitch = clampf(pitch, pmin - 0.2, pmax)
	v.want_pitch = v.turret_pitch
	if v.barrel_node != null:
		(v.barrel_node as Node3D).rotation.x = -float(v.turret_pitch)
	var mn: Node3D = v.muzzle_nodes[int(v.muzzle_i) % (v.muzzle_nodes as Array).size()]
	var mxf := mn.global_transform
	var bore := mxf.basis.z.normalized()
	var cam := root.get_viewport().get_camera_3d()
	var back := -Vector3(bore.x, 0.0, bore.z).normalized()
	if cam != null:
		cam.global_position = mxf.origin + (back * 0.9 + Vector3.UP * 0.44).normalized() * cam_d
	var lis := _listener()
	_snap()
	v.aim_point = mxf.origin + bore * 400.0
	var shells0: int = (v.shells as Array).size()
	v._fire()
	var fire: Array = []
	for q in _started():
		if q.stream == null or float(q.get("volume_db")) <= -59.0:
			continue
		fire.append(_desc(q, lis, mxf.origin))
	_snap()
	var impact: Array = []
	var land := Vector3.INF
	var seen_none_far := (v.shells as Array).size() <= shells0   # the shell already landed inside the trigger frame (a very near shot): it lands at ~0 m
	var t := 0.0
	while t < 4.0:
		await process_frame
		t += 1.0 / 60.0
		if (v.shells as Array).size() > shells0:
			land = (v.shells as Array).back().pos
		for q in _started():
			if q.stream == null or float(q.get("volume_db")) <= -59.0:
				continue
			var dd := _desc(q, _listener(), mxf.origin)
			dd["t"] = t
			impact.append(dd)
		_snap()
	var fdb: Array = []
	var far_from_muzzle := 0.0
	for f in fire:
		fdb.append(f.db)
		far_from_muzzle = maxf(far_from_muzzle, float(f.from_muzzle))
	return {"fired": not fire.is_empty(), "fire": fire, "impact": impact, "fire_db": _sum_db(fdb) if not fdb.is_empty() else -80.0, "lis_to_muzzle": lis.distance_to(mxf.origin),
		"aim_d": float(v.turret_pitch), "land_d": mxf.origin.distance_to(land) if land != Vector3.INF else (0.0 if fire.size() > 0 and seen_none_far else 9999.0), "max_from_muzzle": far_from_muzzle}


func _print_shot(tag: String, r: Dictionary) -> void:
	print("  %s: FIRE %.1f dB (listener %.1f m from muzzle, barrel %.2f rad, shell lands %.0f m)" % [tag, r.fire_db, r.lis_to_muzzle, r.aim_d, r.land_d])
	for f in r.fire:
		print("    fire   %s %-28s heard %6.1f dB vol %5.1f  %5.1f m from muzzle  %5.1f m from listener unit %.0f max %.0f  %s" % [f.kind, f.file, f.db, f.vol, f.from_muzzle, f.from_lis, f.unit, f.maxd, f.path])
	for f in r.impact:
		print("    impact %s %-28s heard %6.1f dB vol %5.1f  t %.2f s  %6.1f m from muzzle" % [f.kind, f.file, f.db, f.vol, float(f.get("t", 0.0)), f.from_muzzle])


func _shell_vehicles() -> Array:
	var pool: Array = []
	if game.get("veh58") != null:
		pool += game.veh58
	pool += game.vehicles
	var out: Array = []
	var want := _env("FS_VEH", "all").to_lower()
	var ids: Array = []
	for v in pool:
		if v == null or not is_instance_valid(v) or v.get("rounds_cfg") == null:
			continue
		var aid := String(v.get("actor_id")).to_lower()
		if (v.rounds_cfg as Dictionary).is_empty() or (v.get("muzzle_nodes") as Array).is_empty():
			continue
		ids.append(aid)
		if want == "all" or aid.contains(want) or want.split(",").has(aid):
			var dup := false
			for o in out:
				if String(o.actor_id).to_lower() == aid:
					dup = true
			if not dup:
				out.append(v)
	print("FSPROBE shell-gun vehicles in the world: %s; testing %d" % [str(ids), out.size()])
	return out


func _run() -> void:
	await _wait_ready()
	_unpause()
	await RI.frames(self, 120)
	var vs := _shell_vehicles()
	if vs.is_empty():
		_check("FS-SETUP", false, "no shell-gun vehicle found")
	for v in vs:
		var aid := String(v.actor_id)
		if game.possession.seat != null:
			game.possession.exit_vehicle()
			await RI.frames(self, 60)
		game.player.global_position = (v as Node3D).to_global(v.board_anchor) + Vector3.UP * 0.5
		await RI.frames(self, 30)
		var ok: bool = game.possession.enter(v, false)
		await RI.frames(self, 90)
		_unpause()
		print("FSPROBE %s: seated %s (seat %s, mode %s) %s" % [aid, ok, str(game.possession.seat == v), str(game.possession.mode), str(game.possession.get("message"))])
		if game.possession.seat != v:
			_check("FS-%s-SEATED" % aid, false, "player not seated")
			continue
		await _shot(v, 0.0, 10.0)   # warm-up (not judged): the first pull after boarding
		var tol := float(_env("FS_TOL_DB", "1.5"))
		var loud := float(_env("FS_LOUD_DB", "-9"))
		var cams := [float(_env("FS_CAM_NEAR_M", "8")), float(_env("FS_CAM_FAR_M", "40"))]
		var shots := {}
		for tag in ["NEAR", "FAR"]:
			for cd in cams:
				var r := await _shot(v, -0.35 if tag == "NEAR" else 0.04, cd)
				shots["%s@%.0fm" % [tag, cd]] = r
				_print_shot("%s shell, camera %.0f m" % [tag, cd], r)
		var lo := 999.0
		var hi := -999.0
		var at := 0.0
		var line := ""
		var all_fired := true
		var files := {}
		for k in shots:
			var r: Dictionary = shots[k]
			var fs: Array = []
			for f in r.fire:
				fs.append(String(f.file))
			fs.sort()
			files[",".join(fs)] = true
			all_fired = all_fired and bool(r.fired)
			lo = minf(lo, float(r.fire_db))
			hi = maxf(hi, float(r.fire_db))
			at = maxf(at, float(r.max_from_muzzle))
			line += "%s %.1f dB  " % [k, r.fire_db]
		var nl: float = minf(float(shots["NEAR@%.0fm" % cams[0]].land_d), float(shots["NEAR@%.0fm" % cams[1]].land_d))
		var fl: float = maxf(float(shots["FAR@%.0fm" % cams[0]].land_d), float(shots["FAR@%.0fm" % cams[1]].land_d))
		_check("FS-%s-FIRED" % aid, all_fired, "every trigger pull started a fire sound")
		_check("FS-%s-LANDED" % aid, fl > 3.0 * maxf(nl, 1.0), "setup witness: near shell lands %.0f m out, far %.0f m (9999 = past the 4 s window)" % [nl, fl])
		_check("FS-%s-LEVEL" % aid, hi - lo <= tol, "fire sound spread %.1f dB over near/far shells and camera 8/40 m (tol %.1f): %s" % [hi - lo, tol, line])
		_check("FS-%s-SAME" % aid, files.size() == 1, "the same fire sounds play for every pull: %s" % str(files.keys()))
		_check("FS-%s-AT" % aid, at <= 4.0, "farthest positional fire voice from the muzzle %.1f m" % at)
		_check("FS-%s-LOUD" % aid, lo >= loud, "quietest fire sound %.1f dB (bar %.1f dB)" % [lo, loud])
	print("FSPROBE: %s (%d bad)" % ["PASS" if fails == 0 else "FAIL", fails])
	quit(0 if fails == 0 else 1)
