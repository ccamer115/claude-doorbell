## V68 ENGDMG v2 (switch engdmg2_v68, data/v68/engdmg2.json): engine damage version 2, on top of ENGDMG (enginedmg_v66) and F1 (flightdmg_v67).
## The one reader of data/v68/engdmg2.json. Env REACH_ENGDMG2_V68=on|off wins; override[name] (gauges only) wins over both. OFF = the tree before exactly.
## Fiction: a video game.
##   RECOVER  Costa 9 Dec 11:54Z: a repair that finishes while the craft is going down gives the pilot control back; physics decides whether it recovers.
##            down_tick() runs the repair key and timer while the craft is Disabled by its engines (controller.gd tick, one line before the dead stick).
##            When an engine comes back before touchdown and the hull is above its disable line, the craft is "ok" again on the engines it has. Nothing
##            pulls it up or levels it (flight-no-assists): the hull keeps the pose and speed the fall gave it.
##   IMMUNE   Standing rule "nothing is immune to damage": a dead pod no longer soaks rounds (the hull takes them all); the engine under repair still takes
##            hits and comes back with what is left (none left = the repair fails).
## Red controls (env REACH_ENGDMG2_CONTROL or override "control"): norecover (the repair key does nothing while going down), immune (the old soak rules).
extends RefCounted

const PATH := "res://data/v68/engdmg2.json"
const AirDmg := preload("res://fps/v66/crash/airdmg.gd")
static var _d: Dictionary = {}
static var _loaded := false
static var override: Dictionary = {}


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


static func flag(name: String) -> bool:
	if override.has(name):
		return bool(override[name])
	var env := OS.get_environment("REACH_" + name.to_upper()).to_lower()
	if env in ["on", "1", "true"]:
		return true
	if env in ["off", "0", "false"]:
		return false
	_load()
	return bool((_d.get("flags", {}) as Dictionary).get(name, false))


static func value(key: String, fallback = null):
	if override.has(key):
		return override[key]
	_load()
	return (_d.get("values", {}) as Dictionary).get(key, fallback)


static func control() -> String:
	if override.has("control"):
		return String(override["control"])
	return OS.get_environment("REACH_ENGDMG2_CONTROL").to_lower()


## The switch (ENGDMG itself checks its own switch before calling in here).
static func on() -> bool:
	return flag("engdmg2_v68")


static func recover_on() -> bool:
	return on() and bool(value("recover", true)) and control() != "norecover"


static func immune_fix_on() -> bool:
	return on() and not bool(value("immune", false)) and control() != "immune"


## The zone _go_down hands AirDmg.disable: "engine_<l|r>" lets V66 HULLDMG tear that engine off. A craft that may still come back keeps its pod
## ("eng2_<l|r>" keeps the jammed side and skips the tear-off).
static func down_zone(left: bool) -> String:
	if recover_on():
		return "eng2_l" if left else "eng2_r"
	return "engine_l" if left else "engine_r"


## ENGDMG's start_repair: may a repair start in this AirDmg state?
static func repair_allowed(c, s: Dictionary) -> bool:
	var st := AirDmg.state(c)
	if st == "ok":
		return true
	return st == "disabled" and recover_on() and bool(s.get("down_by_eng", false))


## controller.gd tick, one line before the dead stick: while the craft is Disabled by its engines, the repair key and the repair timer still run
## (and the engines' burn-and-fade). The tick the repair finishes, the craft is flying again if it can be. Eng = fps/v66/enginedmg/engines.gd.
static func down_tick(Eng, c, dt: float, cmd: Dictionary) -> void:
	if not recover_on() or not Eng.on() or not Eng.has(c):
		return
	if AirDmg.state(c) != "disabled":
		return
	var s: Dictionary = Eng.st(c)
	if not bool(s.get("down_by_eng", false)):
		return
	s.e2_ticks = int(s.get("e2_ticks", 0)) + 1   # diagnostic count of repair ticks while going down (the real-input driver logs it)
	s.t = float(s.t) + dt
	s.rep_cd = maxf(0.0, float(s.rep_cd) - dt)
	s.e2_cd_ticked = true   # pre() runs this same tick if the craft comes back: the recharge is not counted twice
	var game = Eng._game(c)
	var pressed := bool(cmd.get("repair", false))
	var act: String = Eng.repair_action_name()
	if not pressed and bool(c.get("occupied")) and InputMap.has_action(act):
		pressed = Input.is_action_pressed(act) and not bool(s.rep_was)
		s.rep_was = Input.is_action_pressed(act)
	if pressed:
		Eng.start_repair(game, c)
	Eng.fade_all(c, s, dt)
	if float(s.rep_t) > 0.0:
		s.rep_t = maxf(0.0, float(s.rep_t) - dt)
		if float(s.rep_t) <= 0.0:
			Eng._finish_repair(game, c, s)
			try_recover(Eng, game, c, s)


## An engine came back mid-fall: flying again if any engine runs, the craft has not touched down and the hull is above its disable line.
static func try_recover(Eng, game, c, s: Dictionary) -> bool:
	if AirDmg.state(c) != "disabled" or not bool(s.get("down_by_eng", false)):
		return false
	var alive := 0
	for e in s.engines:
		if not bool(e.out):
			alive += 1
	var a: Dictionary = AirDmg.st(c)
	if alive == 0 or float(a.hp) <= AirDmg.disable_line(c) or _on_ground(c) or not (a.get("touch", {}) as Dictionary).is_empty():   # PC 9 Dec: ds_grounded is wrongly true for a HOVER craft in the air (dsground_v68 below); ask the ground itself
		Eng._say(game, c, "ENGINE BACK · too late, it will not fly")
		Eng._event(s, "recover_refused")
		return false
	a.state = "ok"
	a.jam = ""
	for k in a.keys():
		if String(k).begins_with("ds_"):
			a.erase(k)   # the dead stick's fall state: a later Disable starts its own fall from what the craft is doing then
	c.set("pitch_velocity", 0.0)
	a.recovered_n = int(a.get("recovered_n", 0)) + 1
	s.down_by_eng = false
	s.why_down = ""
	s.under_t = 0.0
	s.recovered = int(s.get("recovered", 0)) + 1
	# the hull keeps the pose the fall gave it: the engines model starts again from the roll it really has (so a craft still rolled past the
	# upset line goes straight back down, and one that is not flies from there); nothing levels it
	var bz: Basis = (c as Node3D).global_basis
	var roll := atan2(float(bz.x.y), float(bz.y.y))   # the whole circle: a craft that came back upside down reads 120-180 deg, not its sine
	s.up_r = roll; s.applied_r = roll; s.w_r = 0.0
	s.up_p = 0.0; s.applied_p = 0.0; s.w_p = 0.0; s.lean_r = 0.0; s.lean_p = 0.0
	if c.has_method("plane_mode") and c.plane_mode():
		c.plane_speed = maxf(0.0, (c.velocity as Vector3).dot(-(c as Node3D).global_basis.z))   # FLIGHT takes over from the speed it really has
	c.set("flight_message", "ENGINE BACK · you have the stick · %d engine%s running" % [alive, "" if alive == 1 else "s"])
	Eng._event(s, "recovered")
	Eng._say(game, c, "ENGINE BACK · you have the stick")
	return true


## ENGDMG's on_hit, an engine-zone round. Returns the hull's share of take, or -1 to leave ENGDMG's rule as it is.
## dead pod: the hull takes it all; the engine under repair: the hit is counted against the repair.
static func engine_round(s: Dictionary, e: Dictionary, idx: int, take: float, hull_x: float) -> float:
	if not immune_fix_on() or not bool(e.out):
		return -1.0
	if int(s.get("rep_target", -1)) == idx and float(s.rep_t) > 0.0:
		e.rep_hurt = float(e.get("rep_hurt", 0.0)) + take
		return take * hull_x
	return take


## V68 DSGROUND (switch dsground_v68 in data/v68/engdmg2.json, its own flag, independent of engdmg2_v68). PC 9 Dec (driver diagnostics): the V66 dead stick
## marks a craft "disabled while parked" (ds_grounded) from flight_state == "parked", but HOVER mode never moves flight_state off "parked" (only the FLIGHT
## tick does), so a craft Disabled while hovering at 455 m was "grounded": at touchdown the crash manager blows it up where it stands (mgr.gd on_touchdown,
## the grounded branch) instead of judging the landing (belly / hard / fatal), and a repair could not give the stick back. ON: grounded = really on its gear
## (all four supports, or landed and still). OFF: the V66 rule exactly. Red: REACH_ENGDMG2_CONTROL=oldground.
static func grounded_at_disable(c) -> bool:
	var old := String(c.get("flight_state")) == "parked" or (bool(c.get("landed")) and (c.velocity as Vector3).length() < 1.0)
	if not flag("dsground_v68") or control() == "oldground":
		return old
	return _on_ground(c)


static func _on_ground(c) -> bool:
	var sup: int = int(c.support_count()) if c.has_method("support_count") else 0
	return sup >= 4 or (bool(c.get("landed")) and (c.velocity as Vector3).length() < 1.0)
