extends RefCounted
## V68 AIRBAL (airbal_v68, 10 Dec 2026; fiction: a video game). See data/v68/airbal.json. Ships OFF; env REACH_AIRBAL_V68=on|off beats the file's flag.
## Air balance first pass for the MAD craft (numbers are first-pass guesses for Costa to tune). Every function is a pass-through while the switch is OFF
## or the craft has no row. Hooks (one line each, tagged `# V68 AIRBAL (airbal_v68)`):
##   fps/v66/crash/airdmg.gd        st(): hp0 = hull_hp(aid, hp0) | _damage(): take *= bump_x(aid, cls) | zone = panel_zone(c, zone, at_local) before the
##                                  ENGDMG on_hit call | engine = engine and not panel_spared(c) (the V66 "engine panel disables" rule)
##   fps/actors/dropship/controller.gd  v58_crash_tick(): above = blowup_above(actor_id, above)
##   fps/v66/enginedmg/engines.gd   attach(): engine_hp(actor_id, engines) after the engine list is built (enginedmg.json rows and flightdmg auto rows alike)
## Red: REACH_AIRBAL_CONTROL=nohull (hull_hp and engine_hp ignored) | nopanel (the V66 panel rule back) | nobump (collision_x and blowup_above_mps ignored).
## Nothing is cached per craft here: the env is read on every call (as hovertrim.gd does), so a pool made lazily after the env is set reads the switch then.
const DATA := "res://data/v68/airbal.json"
const ENGINES := "res://fps/v66/enginedmg/engines.gd"   # load()ed at a hit, not preloaded: engines.gd preloads airdmg.gd, which preloads this file
static var _data = null
static var stats := {"hull": 0, "engine": 0, "bump": 0, "blowup": 0, "panel": 0, "panel_plain": 0}


static func _doc() -> Dictionary:
	if _data == null:
		_data = {}
		if FileAccess.file_exists(DATA):
			var d = JSON.parse_string(FileAccess.get_file_as_string(DATA))
			if d is Dictionary:
				_data = d
	return _data as Dictionary


static func on() -> bool:
	var e := OS.get_environment("REACH_AIRBAL_V68").to_lower()
	if e == "on":
		return true
	if e == "off":
		return false
	return bool((_doc().get("flags", {}) as Dictionary).get("airbal_v68", false))


static func control() -> String:
	return OS.get_environment("REACH_AIRBAL_CONTROL").to_lower()


static func value(key: String, d: Variant = null) -> Variant:
	return (_doc().get("values", {}) as Dictionary).get(key, d)


## The craft's row ({} = untouched).
static func row(actor_id: String) -> Dictionary:
	return (_doc().get("craft", {}) as Dictionary).get(actor_id, {}) as Dictionary


## airdmg.gd st(): the hull pool's starting hit points (the disabled line follows: it is a share of the pool's max).
static func hull_hp(actor_id: String, hp0: float) -> float:
	if not on() or control() == "nohull":
		return hp0
	var r := row(actor_id)
	if not r.has("hull_hp"):
		return hp0
	stats.hull = int(stats.hull) + 1
	return float(r.hull_hp)


## engines.gd attach(): every engine of this craft gets engine_hp (hp and max).
static func engine_hp(actor_id: String, engines: Array) -> void:
	if not on() or control() == "nohull":
		return
	var r := row(actor_id)
	if not r.has("engine_hp"):
		return
	for e in engines:
		e.hp = float(r.engine_hp)
		e.max = float(r.engine_hp)
	stats.engine = int(stats.engine) + 1


## airdmg.gd _damage(): the extra factor on a hit of class cls (only "collision" has one; 1.0 otherwise).
static func bump_x(actor_id: String, cls: String) -> float:
	if cls != "collision" or not on() or control() == "nobump":
		return 1.0
	var r := row(actor_id)
	if not r.has("collision_x"):
		return 1.0
	stats.bump = int(stats.bump) + 1
	return float(r.collision_x)


## controller.gd v58_crash_tick(): the closing speed over which a craft blows up (and the top of the damage slope).
static func blowup_above(actor_id: String, above: float) -> float:
	if not on() or control() == "nobump" or row(actor_id).is_empty():
		return above
	return float(value("blowup_above_mps", above))


## True when the V66 "an engine_* / fan_* panel hit disables an ok craft" rule is off for this craft: switch on, engine_panel_disable false,
## and the craft has ENGDMG engine pools (enginedmg on and attached). A craft with no pools keeps the V66 rule.
static func panel_spared(c) -> bool:
	if not on() or control() == "nopanel" or bool(value("engine_panel_disable", true)):
		return false
	var E = load(ENGINES)
	return E.on() and E.has(c) and not (E.st(c).get("engines", []) as Array).is_empty()


static func _is_panel(zone: String) -> bool:
	return zone.begins_with("engine") or zone.begins_with("fan")


## airdmg.gd _damage(), before the ENGDMG on_hit call: an engine panel hit on a spared craft becomes a hit on the nearest engine on that side
## ("eng66:<id>", so on_hit takes it off that engine and engine_hull_x of it off the hull, as a hit on the engine's own box). Any other zone, and a
## panel hit with no engine to give it to, comes back unchanged (and the guard line makes the latter a plain hull hit).
static func panel_zone(c, zone: String, at_local: Vector3) -> String:
	if not _is_panel(zone) or not panel_spared(c):
		return zone
	if String(load("res://fps/v66/crash/airdmg.gd").st(c).state) != "ok":   # an already-disabled craft keeps the V66 engine_out tear-off for a panel hit
		return zone
	var id := pick_engine(load(ENGINES).st(c).engines, zone, at_local)
	if id == "":
		stats.panel_plain = int(stats.panel_plain) + 1
		return zone
	stats.panel = int(stats.panel) + 1
	return "eng66:" + id


## The engine a panel hit goes to. Side from the zone's suffix (_l: engines with x < 0, _r: x > 0; none: every engine). Nearest to at_local when it is
## finite, else the first engine on that side in the row's order. "" when there is none (no suffix and no position, or no engine on that side).
static func pick_engine(engines: Array, zone: String, at_local: Vector3) -> String:
	var sgn := -1.0 if zone.ends_with("_l") else (1.0 if zone.ends_with("_r") else 0.0)
	var pool: Array = []
	for e in engines:
		var x := (e.pos as Vector3).x
		if sgn == 0.0 or x * sgn > 0.0:
			pool.append(e)
	if pool.is_empty():
		return ""
	if not at_local.is_finite():
		return String(pool[0].id) if sgn != 0.0 else ""
	var best := ""
	var bd := INF
	for e in pool:
		var d := (e.pos as Vector3).distance_squared_to(at_local)
		if d < bd:
			bd = d
			best = String(e.id)
	return best
