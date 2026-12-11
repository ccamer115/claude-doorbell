## V68 FIRESND (10 Dec 2026). Costa, about his 10th report: "in the Bull, the tank or the Scorpion, when I shoot far away it's really quiet; when I shoot close I get
## the tank noise. Not the explosion, the sound when the shell leaves the barrel." And: "that specific sound is always played no matter the shot; the explosion depends
## on where it hits." The ONE reader of data/v68/firesnd.json. Switch firesnd_v68: env REACH_FIRESND_V68=on|off beats the file (file default ON).
## Why the earlier fixes did not hold (vehreport_v66 27 Nov, tankreport_v66 J-100 29 Nov, tankvol_v67 #112 5 Dec): each one tuned a DISTANCE law. The barrel report was
## still an AudioStreamPlayer3D at the muzzle, heard from the camera, and the package's fire cue still took a camera-distance gain. The vehicle camera's distance to the
## barrel changes with where you aim (look down at a near target: the chase camera rides high and back; look up at the horizon: it drops in behind the turret), so the
## same report came out at different levels depending on the aim, and the impact cue (louder and sooner for a near shot) was heard as "the tank noise".
## ON, for the vehicle the player sits in (any seat that fires: driver, gunner, or the AI crew of the player's own vehicle):
##   report()     the main cannon's report plays NON-positional at own_db: the same level for every shot, wherever the camera is or the shell goes.
##   cue_gain()   the effect package's fire cue at own_cue_gain (full), never a distance gain.
##   package_fire() THE MAIN CAUSE (found by the gauge 10 Dec): the effect package draws a shell only when the game's physics ray finds where it lands; the desert
##                has ground collision only near watched bodies (#114), so EVERY far shot "lands nowhere", the package declines it and its fire cue (the big
##                barrel boom, fire.wav) never plays: a far shot got only the thin -6 dB 3D report. ON: when the package declines your own shot, its fire cue still plays.
##   impact_own() the impact cue is heard from where the shell lands (the J-100 landing law), not pinned to the shooter (tankvol_v67's own-shot rule is skipped).
## Off: the tree as V68 was cut, exactly. Other vehicles' cannons are unchanged. Fiction: a video game.
## V68 FARSHELL (10 Dec 2026, follow-up; switch farshell_v68, file default OFF, env REACH_FARSHELL_V68=on|off beats it). Costa's rule: the barrel sound always plays the
## same; the explosion sound and effect depend on where the shell hits. Still open after firesnd: the Wraith family (cov packages) lost their own boom on far shots, and
## every far shell still drew V64's older explosion, because the package's landing prediction (host.predict_arc) used only the physics ray, and the desert has ground
## collision only near watched bodies (#114). ON:
##   predict()      the package's landing prediction also tests the desert ground (s4fix.shell_ground, the same sampler the sim shell bursts on: bullrange_v67), so a
##                  far shell is drawn by its package: the barrel boom, flight and newer explosion, for every vehicle (yours and the AI's). Near shots: unchanged.
##   cov_fire_gain() your own Wraith/Revenant's package fire cue at own_cue_gain, never the host's camera-distance gain (tank packages already get cue_gain()).
##   package_fire()  the last fallback (a shell that lands nowhere at all) also plays a cov package's fire cues for your own vehicle.
extends RefCounted

const PATH := "res://data/v68/firesnd.json"
static var _d = null
static var _on := -1
static var _far := -1
static var stats := {"own_2d": 0, "cue_full": 0, "impact_by_land": 0, "pkg_fire": 0, "far_ground": 0, "cov_full": 0}


static func _read() -> Dictionary:
	if _d == null:
		var t := FileAccess.get_file_as_string(PATH)
		var v = JSON.parse_string(t) if t != "" else null
		_d = v if v is Dictionary else {}
	return _d


static func on() -> bool:
	if _on < 0:
		var env := OS.get_environment("REACH_FIRESND_V68").strip_edges().to_lower()
		if env in ["on", "1", "true"]:
			_on = 1
		elif env in ["off", "0", "false"]:
			_on = 0
		else:
			_on = 1 if bool((_read().get("flags", {}) as Dictionary).get("firesnd_v68", true)) else 0
	return _on == 1


static func far_on() -> bool:
	if _far < 0:
		var env := OS.get_environment("REACH_FARSHELL_V68").strip_edges().to_lower()
		if env in ["on", "1", "true"]:
			_far = 1
		elif env in ["off", "0", "false"]:
			_far = 0
		else:
			_far = 1 if bool((_read().get("flags", {}) as Dictionary).get("farshell_v68", false)) else 0
	return _far == 1


## Gauges only.
static func reset() -> void:
	_on = -1
	_far = -1
	_d = null
	stats = {"own_2d": 0, "cue_full": 0, "impact_by_land": 0, "pkg_fire": 0, "far_ground": 0, "cov_full": 0}


## V68 FARSHELL: glue.vehicle_shell's landing prediction. Off: exactly host.predict_arc on the vehicle's physics ray. On: the same arc, and each step also tests the
## desert ground (physics first, so a near hit is the same hit), so a shell landing past the streamed ground collision is found and the package draws it.
static func predict(veh: Node, a: Vector3, v: Vector3, g: float, life: float) -> Dictionary:
	var H = load("res://fps/v65/vfx2/host.gd")
	var ray := Callable(veh, "_ray")
	if not far_on():
		return H.predict_arc(ray, a, v, g, life)
	var S = load("res://fps/v67/s4fix/s4fix.gd")
	var T = load("res://sim/v66/desert/terrain.gd")
	var by_ground := [false]
	var ray2 := func(p: Vector3, q: Vector3) -> Dictionary:
		var h: Dictionary = ray.call(p, q)
		if not h.is_empty():
			return h
		var gp: Vector3 = S.shell_ground(p, q)
		if gp == Vector3.INF:
			return {}
		by_ground[0] = true
		return {"position": gp, "normal": T.normal_at(gp.x, gp.z), "collider": null}
	var pr: Dictionary = H.predict_arc(ray2, a, v, g, life)
	if pr.hit and by_ground[0]:
		stats["far_ground"] += 1
		pr["by_ground"] = true
	return pr


## V68 FARSHELL: the gain for a cov package's fire cue (glue -> host.cov_shot -> _cues). -1 = the host's own camera-distance gain (off, or not your vehicle).
static func cov_fire_gain(veh: Node) -> float:
	if not far_on() or not own(veh):
		return -1.0
	stats["cov_full"] += 1
	return value("own_cue_gain", 1.0)


static func value(k: String, d: float) -> float:
	return float(_read().get(k, d))


## True when `veh` is the vehicle the player sits in (any seat).
static func own(veh: Node) -> bool:
	if veh == null or not is_instance_valid(veh):
		return false
	var g = veh.get("game")
	if g == null or g.get("possession") == null:
		return false
	return g.possession.get("seat") == veh


## vehicle_v58._play_shot, the main gun of a shell vehicle: play the report non-positional on the vehicle's own small pool. True = played (the caller skips its 3D voice).
static func report(veh: Node, st: AudioStream, pitch: float) -> bool:
	if not on() or st == null or not own(veh):
		return false
	var rc = veh.get("rounds_cfg")
	if not (rc is Dictionary) or (rc as Dictionary).is_empty():
		return false
	var pool: Array = veh.get_meta("firesnd_pool") if veh.has_meta("firesnd_pool") else []
	var p: AudioStreamPlayer = null
	for q in pool:
		if is_instance_valid(q) and not (q as AudioStreamPlayer).playing:
			p = q
			break
	if p == null:
		if pool.size() >= 6:
			p = pool[0]
			pool.remove_at(0)
			pool.append(p)
		else:
			p = AudioStreamPlayer.new()
			p.name = "FireSndV68_%d" % pool.size()
			p.bus = "Effects" if AudioServer.get_bus_index("Effects") >= 0 else "Master"
			veh.add_child(p)
			pool.append(p)
	veh.set_meta("firesnd_pool", pool)
	p.stream = st
	p.pitch_scale = pitch
	p.volume_db = value("own_db", 0.0)
	p.play()
	stats["own_2d"] += 1
	return true


## host.tank_shot: the gain for the package's fire cue (and the fallback for its later cues). `old` = the host's distance gain.
static func cue_gain(veh: Node, old: float) -> float:
	if not on() or not own(veh):
		return old
	stats["cue_full"] += 1
	return value("own_cue_gain", 1.0)


## host._tr_impact_gain: true = skip tankvol_v67's "own shot's impact pinned to the shooter" rule, so the impact is heard from where it lands.
static func impact_by_land() -> bool:
	if not on():
		return false
	stats["impact_by_land"] += 1
	return true


## vehicle_v58._launch_shell, the branch where the effect package declined the shot (no landing found: every far shot in the desert): your own vehicle still gets the
## package's fire cue (its barrel boom), non-positional at the package's own fire gain, exactly as a near shot plays it. Tank-API packages (Scorpion, Grizzly, ...).
static func package_fire(veh: Node) -> bool:
	if not on() or not own(veh):
		return false
	var H = load("res://fps/v65/vfx2/host.gd")
	var id: String = H.vehicle_effect(String(veh.get("actor_id")))
	if id != "" and H.api_of(id) == "cov" and far_on():   # V68 FARSHELL: a Wraith/Revenant shell that lands nowhere at all still gets its package's barrel boom
		var host = H.host(veh)
		if host.has_meta("wfxdes_silent") or host._cov_fx(id) == null:
			return false
		var n: int = host._cues(id, "fire", (veh as Node3D).global_position, value("own_cue_gain", 1.0))
		if n > 0:
			stats["pkg_fire"] += 1
		return n > 0
	if id == "" or H.api_of(id) != "tank":
		return false
	var st = load("res://wfx01/%s/audio/fire.tres" % id) if ResourceLoader.exists("res://wfx01/%s/audio/fire.tres" % id) else null
	if st == null:
		return false
	var gain := 1.0
	var cfg = load("res://wfx01/%s/recoil.tres" % id) if ResourceLoader.exists("res://wfx01/%s/recoil.tres" % id) else null
	if cfg != null and cfg.get("gains") is Dictionary and (cfg.gains as Dictionary).has("fire"):
		gain = float(cfg.gains["fire"]) * float(cfg.get("master") if cfg.get("master") != null else 1.0)
	var p := AudioStreamPlayer.new()
	p.name = "FireSndPkgV68"
	p.bus = "Effects" if AudioServer.get_bus_index("Effects") >= 0 else "Master"
	p.stream = st
	p.volume_db = linear_to_db(maxf(gain * value("own_cue_gain", 1.0), 0.0001))
	veh.add_child(p)
	p.finished.connect(p.queue_free)
	p.play()
	stats["pkg_fire"] += 1
	return true


## V68 FIRETIME (firetime_v68, file default OFF, env REACH_FIRETIME_V68=on|off beats it). Costa 10 Dec (V68_2): "the tank shot is a little delayed; the sound from
## when it exits the barrel should match when it actually exits". Gauged (tests/v68firetime, cloud + PC 10 Dec): the barrel sounds start on the shell's own physics
## tick; the rest is Windows/Godot's audio pipeline (~10 ms driver + the mix cycle), which no game code shortens. The one lever in the game: the tank packages'
## boom has a quiet lead-in (fire.tres punches 11.1 ms in, far.tres 18.5 ms in). ON: your own tank's package fire cue starts at fire_lead_ms (seconds returned).
static var _ft := -1
static func fire_lead_s(veh: Node, id: String, role: String) -> float:
	if _ft < 0:
		var env := OS.get_environment("REACH_FIRETIME_V68").strip_edges().to_lower()
		if env in ["on", "1", "true"]:
			_ft = 1
		elif env in ["off", "0", "false"]:
			_ft = 0
		else:
			_ft = 1 if bool((_read().get("flags", {}) as Dictionary).get("firetime_v68", false)) else 0
	if _ft != 1 or not (role in ["fire", "far"]) or not own(veh):
		return 0.0
	var t: Dictionary = (_read().get("fire_lead_ms", {}) as Dictionary).get(id, {})
	var ms := float(t.get(role, 0.0))
	if ms > 0.0:
		stats["lead_trim"] = int(stats.get("lead_trim", 0)) + 1
	return ms / 1000.0
