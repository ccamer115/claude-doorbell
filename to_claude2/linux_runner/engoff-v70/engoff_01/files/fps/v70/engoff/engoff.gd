## V70 ENGOFF (engoff_v70, Costa 13 Dec 2026 14:40Z): "in hover mode, I want there to be a way where the engines shut off if you hold control once you hit
## the ground ... it's weird when I'm touching the ground and the engines are still blasting ... once I hit the ground and I hold control for 3 seconds, like a
## little circular loading thing, similar to how E works when you're getting out of a vehicle, that'll turn the engines off." Restart key = Space (his correction).
## Everything here is fiction (a video game).
##
## With the switch on, for the seated pilot of a hover craft in HOVER (fps/vehicles/flight_hover.gd flies(c)):
##   - resting on the ground (>= min_gear gear rays, slower than rest_mps), Ctrl held (and Space not) fills a ring for hold_s; let go early = nothing happens;
##   - ring full = ENGINES OFF: no lift and no thrust at all; the hull sits on its gear under gravity (the same rest-on-gear, slide and foot settle the hover
##     tick uses with the lever at zero); throttle, boost, load and turn rates are 0, so the rotors (clips.gd), the engine plumes (ffx02 bind, vulengines,
##     lance engines) and the engine voices (audio.gd, faded over sound_down_s) wind down;
##   - Space = engines back on; the hover tick takes over again and its rotor lift spools up from the gear exactly as on a fresh boarding (nothing scripted).
## No assist: nothing levels, lifts or holds the craft for the pilot. Off with the craft in the air is impossible (the ring only fills on the ground).
## Leaving HOVER (Z), leaving the seat, a crash, or not being ticked for a few frames = the engine-off state is dropped (a re-boarded craft starts as it always did).
## Switch off: tick() returns false at once and off() is always false = G16 exactly.
extends RefCounted

const PATH := "res://data/v70/engoff.json"
const RingScript := preload("res://fps/v70/engoff/engoff_ring.gd")
const META := "engoff_v70"
const META_SND := "engoff_v70_snd"

static var _d: Dictionary = {}
static var _loaded := false
static var _env := "?"
static var override: Dictionary = {}     ## tests: flag / values by key
static var ring: Node = null
static var stats := {"holds": 0, "cancelled": 0, "shutdowns": 0, "restarts": 0, "off_ticks": 0, "dropped": 0}


static func _load() -> void:
	if _loaded:
		return
	_loaded = true
	var f := FileAccess.open(PATH, FileAccess.READ)
	if f == null:
		return
	var d = JSON.parse_string(f.get_as_text())
	if d is Dictionary:
		_d = d


static func on() -> bool:
	if override.has("engoff_v70"):
		return bool(override["engoff_v70"])
	if _env == "?":
		_env = OS.get_environment("REACH_ENGOFF_V70").to_lower()   # read once: off() runs every frame for every craft's FX and sound
	var env := _env
	if env == "on" or env == "1" or env == "true":
		return true
	if env == "off" or env == "0" or env == "false":
		return false
	_load()
	return bool((_d.get("flags", {}) as Dictionary).get("engoff_v70", false))


static func value(key: String, fallback):
	if override.has(key):
		return override[key]
	_load()
	return (_d.get("values", {}) as Dictionary).get(key, fallback)


static func _st(c) -> Dictionary:
	var frame := Engine.get_physics_frames()
	var s: Dictionary = c.get_meta(META) if (c as Object).has_meta(META) else {}
	if s.is_empty() or frame - int(s.get("frame", -100)) > 5:
		if bool(s.get("off", false)):
			stats.dropped = int(stats.dropped) + 1
		s = {"off": false, "hold_t": -1.0, "frame": frame}
		(c as Object).set_meta(META, s)
	s.frame = frame
	return s


## The engines of this craft are shut off by its pilot (FX, rotor and sound readers call this every frame; cheap).
static func off(c) -> bool:
	if c == null or not (c is Object) or not (c as Object).has_meta(META) or not on():
		return false
	if not bool(c.get("occupied")):
		return false
	var s: Dictionary = c.get_meta(META)
	return bool(s.get("off", false)) and Engine.get_physics_frames() - int(s.get("frame", -100)) <= 5


## The seated pilot is holding Ctrl on the ground: 0..1 (-1 = no hold). Tests and the HUD read it.
static func progress(c) -> float:
	if c == null or not (c as Object).has_meta(META):
		return -1.0
	var s: Dictionary = c.get_meta(META)
	if float(s.get("hold_t", -1.0)) < 0.0:
		return -1.0
	return clampf(float(s.hold_t) / maxf(float(value("hold_s", 3.0)), 0.001), 0.0, 1.0)


static func grounded(c) -> bool:
	return int(c.contact_count) >= int(value("min_gear", 3)) and (c.velocity as Vector3).length() < float(value("rest_mps", 1.5))


## fps/vehicles/flight_model.gd, in place of FlightHover.step for the seated HOVER pilot. true = this tick was the engine-off tick (the hover step must not run).
static func tick(c, dt: float, cmd: Dictionary, hover) -> bool:
	if not on():
		return false
	var s := _st(c)
	var rise := bool(cmd.get("rise", false))
	var lower := bool(cmd.get("lower", false))
	if bool(s.off):
		if rise:   # Space: engines back on; the hover tick runs from this tick and spools its lift up from the gear
			s.off = false
			s.hold_t = -1.0
			stats.restarts = int(stats.restarts) + 1
			c.flight_message = "Space · take off"
			_show(c, -1.0, "")
			return false
		_off_tick(c, dt, hover)
		stats.off_ticks = int(stats.off_ticks) + 1
		_show(c, -1.0, String(value("off_text", "ENGINES OFF · SPACE to restart")))
		return true
	if lower and not rise and grounded(c):
		if float(s.hold_t) < 0.0:
			s.hold_t = 0.0
			stats.holds = int(stats.holds) + 1
		s.hold_t = float(s.hold_t) + dt
		var need := maxf(float(value("hold_s", 3.0)), 0.0)
		if float(s.hold_t) >= need:
			s.off = true
			s.hold_t = -1.0
			stats.shutdowns = int(stats.shutdowns) + 1
			c.flight_message = String(value("off_text", "ENGINES OFF · SPACE to restart"))
			_off_tick(c, dt, hover)
			_show(c, -1.0, String(value("off_text", "ENGINES OFF · SPACE to restart")))
			return true
		_show(c, clampf(float(s.hold_t) / maxf(need, 0.001), 0.0, 1.0), String(value("hold_text", "HOLD · engines off")))
		return false
	if float(s.hold_t) >= 0.0:
		s.hold_t = -1.0
		stats.cancelled = int(stats.cancelled) + 1
	_show(c, -1.0, "")
	return false


## Engines off: nothing pushes. Gravity only; the hover tick's own end (rest on the gear, the slide, contacts, landed, camera) with the lever at zero.
static func _off_tick(c, dt: float, hover) -> void:
	var s: Dictionary = load("res://fps/v66/bfflight/flight.gd").st(c)
	c.contact_count = c.support_count()
	s.col = 0.0
	s.roll_pending = 0.0
	c.throttle = 0.0
	c.boost_active = false
	c.yaw_velocity = 0.0
	c.pitch_velocity = 0.0
	c.roll_velocity = 0.0
	c.yaw_pending = 0.0
	c.pitch_pending = 0.0
	var v: Vector3 = c.velocity
	v.y -= float(value("g", 9.8)) * dt
	var on_gear: bool = int(c.contact_count) >= 3
	on_gear = load("res://fps/v68/dbslide/dbslide.gd").ground(c, s, dt, on_gear)   # a foot on the ground and no lift: the hull settles onto its feet
	hover._move(c, s, v, on_gear, 0.0, dt)
	c.load_value = 0.0


## audio.gd: the engine voices' gain for this craft, 1 = as before, 0 = silent. Fades down over sound_down_s once off, back up over sound_up_s.
static func sound_gain(c, dt: float) -> float:
	if not on() or c == null or not (c is Object):
		return 1.0
	var g := float(c.get_meta(META_SND)) if (c as Object).has_meta(META_SND) else 1.0
	if off(c):
		g = move_toward(g, 0.0, dt / maxf(0.05, float(value("sound_down_s", 2.5))))
	else:
		if g >= 1.0:
			return 1.0
		g = move_toward(g, 1.0, dt / maxf(0.05, float(value("sound_up_s", 0.8))))
	(c as Object).set_meta(META_SND, g)
	return g


static func _show(c, p: float, note: String) -> void:
	if p < 0.0 and note == "" and (ring == null or not is_instance_valid(ring)):
		return
	if ring == null or not is_instance_valid(ring):
		ring = RingScript.make(c)
		if ring == null:
			return
	ring.set_state(p, note)


static func reset() -> void:
	override = {}
	_env = "?"
	for k in stats:
		stats[k] = 0
	if ring != null and is_instance_valid(ring):
		ring.get_parent().queue_free()
	ring = null
