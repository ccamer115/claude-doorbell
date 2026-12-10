extends RefCounted
## V69 BOOST (boost_v69, Costa 10 Dec 2026): the Shift boost back in FLIGHT mode for almost every craft, a different kind and length per craft
## (data/v69/boost.json). It rides on STALLFLIGHT (stallflight_v69): while the game's own boost burns (the controller's boost_active: Shift held, lever up,
## charge left), this module asks StallV69 for extra push along the nose through its craft meta "sf69_extra_g" (v1.4f), and on a fighter's takeoff roll
## (rolltakeoff_v69) it runs the same Shift rule itself and adds the push to the roll's thrust. Thrust only: no steering, no levelling, no hold; the
## stall speed is untouched. The burn length and recharge are the craft's own boostDuration / boostRecharge in its live tuning, which this module sets
## from the data file (the old numbers are kept in the tuning row under "_bo69" and put back when the switch is off).
## Hooks: controller.gd tick_plane `BoostV69.flight(self,dt,cmd)` just before StallV69.travel; rolltakeoff.gd _roll `BoostV69.roll(...)` after _air and
## `BoostV69.roll_done(c)` after its boost_active line. OFF = every hook returns at once.
## Red controls (gauges): nopush (the boost burns, no push), autoburn (the push with no key), noheight (no height fade), freeburn (the bar never drains).

const DATA := "res://data/v69/boost.json"
const SF := preload("res://fps/v69/stallflight/stallflight.gd")
const FF := preload("res://fps/v68/freefall/freefall.gd")

static var _data = null
static var _flags: Dictionary = {}
static var _ctl = null
static var override: Dictionary = {}   ## gauges only
static var stats := {"flight": 0, "roll": 0, "sync": 0}


static func data() -> Dictionary:
	if _data == null:
		var d = JSON.parse_string(FileAccess.get_file_as_string(DATA)) if FileAccess.file_exists(DATA) else null
		_data = d if d is Dictionary else {}
	return _data


static func val(k: String, d: float) -> float:
	if override.has(k):
		return float(override[k])
	return float((data().get("values", {}) as Dictionary).get(k, d))


static func flag(name: String) -> bool:
	if override.has(name):
		return bool(override[name])
	if not _flags.has(name):
		var env := OS.get_environment("REACH_" + name.to_upper()).strip_edges().to_lower()
		_flags[name] = (env == "on") if env in ["on", "off"] else bool((data().get("flags", {}) as Dictionary).get(name, false))
	return bool(_flags[name])


static func on() -> bool:
	return flag("boost_v69") and SF.on()


static func ctl(name: String) -> bool:
	if override.has("control"):
		return String(override["control"]) == name
	if _ctl == null:
		_ctl = OS.get_environment("REACH_BOOST_CONTROL").strip_edges().to_lower()
	return String(_ctl) == name


## OLDMODEL put-back: off whatever the file and env say; reset() reads them again.
static func force_off() -> void:
	_flags["boost_v69"] = false


static func reset() -> void:
	_data = null
	_flags.clear()
	_ctl = null


## The craft's boost row ({} = this craft has none). A gauge can lay numbers over it: override "<key>" (every craft).
static func spec(id: String) -> Dictionary:
	var rows: Dictionary = (data().get("values", {}) as Dictionary).get("craft", {})
	var r = rows.get(id, {})
	return r if r is Dictionary else {}


static func num(sp: Dictionary, k: String, d: float) -> float:
	if override.has(k):
		return float(override[k])
	return float(sp.get(k, d))


# ---- pure parts ------------------------------------------------------------------------------------------------------------------------------------------

## The extra push in g: add_g at a standstill, fading with speed squared to nothing at the boost top speed, times the height share.
static func push_g(add_g: float, spd: float, boost_top: float, height_k: float) -> float:
	var x := spd / maxf(1.0, boost_top)
	return maxf(0.0, add_g) * clampf(1.0 - x * x, 0.0, 1.0) * clampf(height_k, 0.0, 1.0)


## The share of the push left at height h: whole up to from_m, a straight line down to min_k at to_m (from_m <= 0 or to_m <= from_m = no fade).
static func height_share(h: float, from_m: float, to_m: float, min_k: float) -> float:
	if from_m <= 0.0 or to_m <= from_m:
		return 1.0
	return lerpf(1.0, clampf(min_k, 0.0, 1.0), clampf((h - from_m) / (to_m - from_m), 0.0, 1.0))


## The game's own Shift rule for one tick (the controller's lines, with this craft's burn and refill seconds). Returns [active, charge, ready].
static func burn(held: bool, can: bool, charge: float, ready: bool, dt: float, duration_s: float, recharge_s: float) -> Array:
	var active := held and can and charge > 0.0 and ready
	if active:
		charge = maxf(0.0, charge - dt / maxf(0.05, duration_s))
		if charge <= 0.0:
			ready = false
	else:
		charge = minf(1.0, charge + dt / maxf(0.05, recharge_s))
		if not held and charge > 0.35:
			ready = true
	return [active, charge, ready]


# ---- the hooks -------------------------------------------------------------------------------------------------------------------------------------------

static func st(c) -> Dictionary:
	if not (c as Object).has_meta("bo69"):
		(c as Object).set_meta("bo69", {})
	return (c as Object).get_meta("bo69")


## This craft's burn length, refill time (and boost top, bar) into its live tuning row; the row's own numbers are kept under "_bo69".
static func sync(c, sp: Dictionary) -> void:
	var t: Dictionary = c.tuning
	if not t.has("_bo69"):
		t["_bo69"] = {"boostDuration": t.get("boostDuration"), "boostRecharge": t.get("boostRecharge"), "boostMaximum": t.get("boostMaximum"), "boostEnabled": t.get("boostEnabled")}
		stats.sync = int(stats.sync) + 1
	var damaged: bool = (c as Object).has_meta("eng66") and (c as Object).get_meta("eng66") is Dictionary and ((c as Object).get_meta("eng66") as Dictionary).get("saved") is Dictionary
	t["boostDuration"] = maxf(0.05, num(sp, "duration_s", 4.0))
	t["boostRecharge"] = maxf(0.05, num(sp, "recharge_s", 5.0))
	if num(sp, "enable", 0.0) > 0.5:
		t["boostEnabled"] = true
	var tf := num(sp, "top_frac", -1.0)
	if tf >= 0.0 and not damaged:   # ENGDMG moves the tops inside its own tick: leave them to it while an engine is hurt
		t["boostMaximum"] = float(t.get("maximum", 60.0)) * (1.0 + tf)


## Put a tuning row back as it was (the switch went off in a running game: OLDMODEL).
static func unsync(c) -> void:
	var t: Dictionary = c.tuning
	if not t.has("_bo69"):
		return
	var o: Dictionary = t["_bo69"]
	for k in o:
		if o[k] == null:
			t.erase(k)
		else:
			t[k] = o[k]
	t.erase("_bo69")


static func _height_k(c, id: String) -> float:
	if ctl("noheight"):
		return 1.0
	var keep: String = SF._cid
	SF._cid = id
	var k := height_share((c as Node3D).global_position.y - SF.val("alt_zero_y", 0.0), SF.val("alt_fade_from_m", 0.0), SF.val("alt_fade_to_m", 0.0), val("alt_min_k", 0.0))
	SF._cid = keep
	return k


static func _idle(c) -> void:
	if (c as Object).has_meta("bo69"):
		var s: Dictionary = (c as Object).get_meta("bo69")
		if String(s.get("label", "")) != "" and String(c.flight_message).begins_with(String(s.label) + " ·"):
			c.flight_message = "FLIGHT · W/S throttle · A/D roll"
		(c as Object).remove_meta("bo69")


## FLIGHT: called in tick_plane after the controller worked out boost_active, just before StallV69.travel.
static func flight(c, dt: float, _cmd: Dictionary) -> void:
	if c == null:
		return
	if not on():
		if (c as Object).has_meta("bo69"):
			_idle(c)
			unsync(c)
		return
	var id := String(c.actor_id)
	var sp := spec(id)
	if sp.is_empty() or not SF.applies(c):
		_idle(c)
		return
	var s := st(c)
	sync(c, sp)
	if ctl("freeburn"):
		c.boost_charge = 1.0
		c.boost_ready = true
	var active: bool = bool(c.boost_active) or ctl("autoburn")
	var sf: Dictionary = (c as Object).get_meta("sf69", {})
	var vel: Vector3 = sf.get("v", c.velocity)
	var spd := vel.length()
	var vs := float(sf.get("vs", 0.0))
	var g := 0.0
	# a craft with a HOVER mode under its stall speed: only STALLFLIGHT's own kick to 80 % of stall speed (Costa 9 Dec), never this push
	var kick_only: bool = c.get("dropmode_v65") != null and spd < vs
	if active and not kick_only and not ctl("nopush"):
		g = push_g(num(sp, "add_g", 0.0), spd, float(SF._tops(c).z), _height_k(c, id))
	if g > 0.0:
		(c as Object).set_meta("sf69_extra_g", g)
		stats.flight = int(stats.flight) + 1
	s.g = g
	s.active = active
	s.phase = "flight"
	s.label = String(sp.get("label", "BOOST"))
	if g > 0.0:
		c.flight_message = "%s · %d m/s · %.1f s left" % [String(s.label), int(spd), float(c.boost_charge) * float(c.tuning.get("boostDuration", 4.0))]
	elif String(c.flight_message).begins_with(String(s.label) + " ·"):
		c.flight_message = "FLIGHT · W/S throttle · A/D roll"


## TAKEOFF ROLL: called in RollV69._roll right after _air laid the roll's thrust over the free-fall step (FF.override.thrust_g) and before the step.
## The controller's own boost lines do not run on the roll, so the Shift rule runs here. thr = the roll's spooled lever (the step multiplies thrust by it).
static func roll(c, dt: float, cmd: Dictionary, spd: float, braking: bool, thr: float) -> void:
	if c == null or not on():
		return
	var id := String(c.actor_id)
	var sp := spec(id)
	if sp.is_empty() or num(sp, "ground", 0.0) < 0.5:
		return
	var s := st(c)
	sync(c, sp)
	var t: Dictionary = c.tuning
	var held: bool = bool(c.occupied) and bool(cmd.get("boost", false))
	var can: bool = bool(c.occupied) and not braking and float(c.throttle) > 0.1 and bool(t.get("boostEnabled", true))
	var r := burn(held, can, 1.0 if ctl("freeburn") else float(c.boost_charge), bool(c.boost_ready) or ctl("freeburn"), dt, float(t.boostDuration), float(t.boostRecharge))
	c.boost_charge = r[1]
	c.boost_ready = r[2]
	var active: bool = bool(r[0]) or (ctl("autoburn") and bool(c.occupied))
	var g := 0.0
	if active and not ctl("nopush"):
		g = push_g(num(sp, "add_g", 0.0), spd, float(SF._tops(c).z), _height_k(c, id))
	if g > 0.0 and (FF.override as Dictionary).has("thrust_g"):
		(FF.override as Dictionary)["thrust_g"] = float(FF.override["thrust_g"]) + g / maxf(0.1, thr)   # whatever the lever says, as in the air
		stats.roll = int(stats.roll) + 1
	s.g = g
	s.active = active
	s.phase = "roll"
	s.label = String(sp.get("label", "BOOST"))


## After the roll tick set boost_active false: show the burn to the HUD's boost bar and the flight line.
static func roll_done(c) -> void:
	if c == null or not on() or not (c as Object).has_meta("bo69"):
		return
	var s: Dictionary = (c as Object).get_meta("bo69")
	if String(s.get("phase", "")) != "roll":
		return
	c.boost_active = bool(s.get("active", false))
	if float(s.get("g", 0.0)) > 0.0:
		c.flight_message = "%s · %d m/s · %.1f s left" % [String(s.label), int((c.velocity as Vector3).length()), float(c.boost_charge) * float(c.tuning.get("boostDuration", 4.0))]
