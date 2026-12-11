## V58 lane REQ1: a requisitioned Warthog. Everything here is fiction (a video game).
## The Warthog IS R23's rover (fps/actors/rover/controller.gd) with ANIMVEH's seats, chaingun and wheel (fps/v58/hog_v58.gd): this class adds nothing to how it drives or fights.
## It only answers the few questions game.veh58's readers ask of a vehicle (demo.gd's prompt and E, the HUD, audio pause, the minimap), because a second Warthog cannot join
## game.vehicles: that list is index-matched with audio.gd's engine voices and state_guard.gd treats every entry but game.rover as a craft. So it lives in game.veh58 like Astra's
## vehicles, and carries its own two engine loops (the same rover_idle / rover_load sounds and the same mix audio.gd gives game.rover).
extends "res://fps/actors/rover/controller.gd"

var actor_id := "rover"        ## fps/v58/vehdmg_v58.gd reads the Warthog's hit-point row by this id
var drivable := true
var guns := {}                 ## the HUD's "a vehicle gun at the cross" test: the Warthog's gun is the gunner seat's (hog), not the driver's
var role := "driver"
var game: Node3D
var engine_idle: AudioStreamPlayer3D
var engine_load: AudioStreamPlayer3D
var _spool := 0.0


func setup_req(g: Node3D, t: Dictionary) -> void:
	game = g
	setup(t)
	name = "ReqWarthog"
	if DisplayServer.get_name() != "headless":
		engine_idle = _loop("rover_idle")
		engine_load = _loop("rover_load")


func _loop(id: String) -> AudioStreamPlayer3D:
	var p := AudioStreamPlayer3D.new()
	var stream: AudioStreamWAV = (load("res://fps/assets/audio/" + id + ".wav") as AudioStreamWAV).duplicate()
	stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
	stream.loop_begin = 0
	stream.loop_end = int(stream.get_length() * stream.mix_rate)
	p.stream = stream
	p.bus = "Effects"
	p.unit_size = 9
	p.max_distance = 140
	p.volume_db = -60
	add_child(p)
	p.play()
	return p


func refresh_candidate() -> void:
	if hog != null:
		hog.refresh_candidate()


func prompt_text() -> String:
	if hog != null:
		return hog.prompt_text()
	return "E · Board " + display_name


func seat_role(_id: String) -> String:
	return String(hog.role) if hog != null else "driver"


func plate_title() -> String:
	return "WARTHOG"


func pause_voices(value: bool) -> void:
	for p in [engine_idle, engine_load]:
		if p != null:
			(p as AudioStreamPlayer3D).stream_paused = value


func tick(dt: float, cmd: Dictionary) -> void:
	super.tick(dt, cmd)
	role = String(hog.role) if hog != null and occupied else "driver"
	if engine_idle != null:
		var speed: float = linear_velocity.length()
		_spool = lerpf(_spool, load_value, 1 - exp(-dt * (3.5 if load_value > _spool else 2.0)))
		engine_idle.pitch_scale = lerpf(engine_idle.pitch_scale, 0.85 + minf(speed, 30) * 0.012, 1 - exp(-dt * 4))
		engine_load.pitch_scale = lerpf(engine_load.pitch_scale, 0.8 + _spool * 0.5 + minf(speed, 30) * 0.013, 1 - exp(-dt * 4))
		engine_idle.volume_db = -24 + _spool * 10
		engine_load.volume_db = -32 + _spool * 21


## The HUD's seat line (fps/ui/hud.gd reads it from the seat): the same words the HUD prints for game.rover, read from this Warthog.
func hud_line() -> String:
	var h = hog
	if h != null and String(h.role) == "gunner":
		return "WARTHOG · GUNNER · chaingun %s · Mouse aim (the gun follows the cross) · Hold LMB fire (spin-up) · HEAT %d%%%s · E leave" % ["READY" if h.spin >= 0.65 else "SPINNING" if h.spin > 0.05 else "idle", int(h.heat * 100), "  OVERHEAT" if h.overheated else ""]
	if h != null and String(h.role) == "passenger":
		return "WARTHOG · PASSENGER · Mouse look · E leave (the driver's seat is free: leave, then board it)"
	return "%.1f km/h  ·  %s\nW/S throttle / brake / reverse · A/D steer · Space handbrake · E exit" % [linear_velocity.length() * 3.6, ("DRIFT %+.0f°" % drift_angle) if absf(drift_angle) > 8 and linear_velocity.length() > 8 else "BRAKING" if brake > 3 else "DRIVE"]
