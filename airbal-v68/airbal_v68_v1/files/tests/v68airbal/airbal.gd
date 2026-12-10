extends SceneTree
## AIRBAL gauge (airbal_v68, 10 Dec 2026). Fiction: a video game. Test code only. No map: light stand-in craft (a CharacterBody3D with kind
## "DROPSHIP" and an actor_id, off the tree) through the game's own static functions (fps/v66/crash/airdmg.gd, fps/v66/enginedmg/engines.gd,
## fps/v68/airbal/airbal.gd). Each check runs once with the switch ON (REACH_AIRBAL_V68=on) and once OFF (=off), set here; the six MAD craft each:
##   HULL     the pool's max hp = the airbal table ON, = data/v66/crash.json's row OFF; the disabled line is its class share of that max
##   PANEL    one 50 "heavy" hit with zone "engine_l" on a full-health craft with engine pools: state "ok" ON, "disabled" OFF
##   BUMP     a "collision" hit of max*0.5 takes 0.5*collision_x*max ON, 0.5*max OFF
##   BLOWUP   the v58 crash threshold: 160 ON, data/v58/craft.json's 120 OFF
##   CRASHTICK the game's own dropship controller (instanced off the tree, no setup, its ground ray stubbed) gets v58_crash_tick at a 140 m/s closing speed: ON it is
##            hull damage (0 blow-ups, state "ok", hull took collision_x of the 100/120 slope share); OFF it blows up (1 blow-up, state "down")
##   ENGHP    every engine's hp and max after attach: the table ON, the ENGDMG / auto row OFF
##   DEFAULT  with REACH_AIRBAL_V68 unset the shipped data flag rules: OFF, and a Drawbridge pool keeps crash.json's 1400
##   HOOKS    the 8 tagged lines are in the three patched files (a text check)
##   godot --headless --path <tree> -s res://tests/v68airbal/airbal.gd
## Reds (each must end AIRBAL RESULT FAIL): REACH_AIRBAL_CONTROL=nohull (HULL, ENGHP, CRASHTICK numbers), =nopanel (PANEL), =nobump (BUMP, BLOWUP, CRASHTICK).
## Fixture: airdmg_v66, enginedmg_v66 and flightdmg_v67 forced on (they are on in the V68 data). A craft whose ENGDMG / auto row has no engines here
## (no thrust sockets in this tree for it) gets a two-engine fixture row (x = -3 / +3, hp 220 like the auto row) and its lines say "fixture".
## Each check runs in its own frame: a script error ends that check as FAIL (error) and the gauge still reaches quit().

const MAD := ["sabre", "falcon", "hawk", "longsword", "pelican", "vulture"]
const HULL := {"sabre": 800.0, "falcon": 1000.0, "hawk": 1100.0, "longsword": 2000.0, "pelican": 2400.0, "vulture": 3600.0}
const ENGHP := {"sabre": 400.0, "falcon": 400.0, "hawk": 400.0, "longsword": 500.0, "pelican": 500.0, "vulture": 600.0}
const BUMP := {"sabre": 0.75, "falcon": 0.75, "hawk": 0.75, "longsword": 0.6, "pelican": 0.6, "vulture": 0.45}
const HOOK_FILES := ["res://fps/v66/crash/airdmg.gd", "res://fps/actors/dropship/controller.gd", "res://fps/v66/enginedmg/engines.gd"]
const HOOK_COUNT := [5, 2, 1]


class Craft extends CharacterBody3D:
	var kind := "DROPSHIP"
	var actor_id := "pelican"
	var sit_drop := 0.0


## The game's dropship controller, off the tree: only its ground probe (support_count, a physics ray) is stubbed, since stop() calls it after a blow-up.
class Ctl extends "res://fps/actors/dropship/controller.gd":
	func support_count() -> int:
		return 0


var AirDmg: Script
var Eng: Script
var EL: Script
var V58: Script
var AB: Script
var checks: Array = []
var i := 0
var pending := ""
var passed := 0
var total := 0
var frames := 0
var fixture: Dictionary = {}
var made: Array = []


func _initialize() -> void:
	OS.set_environment("REACH_AIRDMG_V66", "on")
	OS.set_environment("REACH_ENGINEDMG_V66", "on")
	OS.set_environment("REACH_FLIGHTDMG_V67", "on")
	print("AIRBAL setup: control '%s'" % OS.get_environment("REACH_AIRBAL_CONTROL"))
	AirDmg = load("res://fps/v66/crash/airdmg.gd")
	Eng = load("res://fps/v66/enginedmg/engines.gd")
	EL = load("res://fps/v66/enginedmg/loader.gd")
	V58 = load("res://fps/v58/loader.gd")
	AB = load("res://fps/v68/airbal/airbal.gd")
	for id in MAD:
		checks.append(["hull_" + id, _hull.bind(id)])
		checks.append(["panel_" + id, _panel.bind(id)])
		checks.append(["bump_" + id, _bump.bind(id)])
		checks.append(["blowup_" + id, _blowup.bind(id)])
		checks.append(["enghp_" + id, _enghp.bind(id)])
		checks.append(["crashtick_" + id, _crashtick.bind(id)])
	checks.append(["hooks", _hooks])
	checks.append(["default_off", _default_off])


func _process(_dt: float) -> bool:
	frames += 1
	if pending != "":   # the last check never came back (script error)
		_line(pending, false, "script error (see above)")
		pending = ""
	if i >= checks.size() or frames > 2000:
		if frames > 2000:
			_line("watchdog", false, "ran %d frames" % frames)
		for c in made:
			if is_instance_valid(c):
				c.free()
		made.clear()
		print("AIRBAL RESULT %s %d/%d" % ["PASS" if passed == total and total > 0 else "FAIL", passed, total])
		quit(0 if passed == total and total > 0 else 1)
		return true
	var ck: Array = checks[i]
	i += 1
	pending = String(ck[0])
	var r = (ck[1] as Callable).call()
	if r is Array and (r as Array).size() == 2:
		_line(pending, bool(r[0]), String(r[1]))
	else:
		_line(pending, false, "no result")
	pending = ""
	return false


func _line(name: String, ok: bool, nums: String) -> void:
	total += 1
	if ok:
		passed += 1
	print("AIRBAL %s %s %s" % [name, "PASS" if ok else "FAIL", nums])


func _sw(on: bool) -> void:
	OS.set_environment("REACH_AIRBAL_V68", "on" if on else "off")


## A fresh stand-in craft with ENGDMG engine pools (attach); a fixture engine row where the tree gives it none.
func _craft(id: String) -> Craft:
	var c := Craft.new()
	c.actor_id = id
	c.name = "AirbalGauge_" + id
	made.append(c)
	var r: Dictionary = Eng.row(c)
	if r.is_empty() or (r.get("engines", []) as Array).is_empty() or fixture.has(id):
		fixture[id] = true
		EL.override["craft." + id] = {"engines": [
			{"id": "fx_l", "label": "FIX L", "side": "left", "pos": [-3.0, 1.0, 2.0], "box": [2.0, 2.0, 3.0], "hp": 220.0, "share": 0.5},
			{"id": "fx_r", "label": "FIX R", "side": "right", "pos": [3.0, 1.0, 2.0], "box": [2.0, 2.0, 3.0], "hp": 220.0, "share": 0.5}],
			"engine_hull_x": 0.5, "splash_engine_m": 3.0, "hover": {}, "flight": {}}
	Eng.attach(c)
	return c


func _fx(id: String) -> String:
	return " (fixture engine row)" if fixture.has(id) else ""


func _hull(id: String) -> Array:
	var old := float(load("res://fps/v66/crash/loader.gd").craft_row(id).get("hp", 800))
	_sw(true)
	var a := _craft(id)
	var on_max := float(AirDmg.st(a).max)
	var on_line := float(AirDmg.disable_line(a))
	_sw(false)
	var b := _craft(id)
	var off_max := float(AirDmg.st(b).max)
	var frac := float(load("res://fps/v66/crash/loader.gd").class_row(id).get("disable_frac", 0.2))
	var ok := is_equal_approx(on_max, float(HULL[id])) and is_equal_approx(off_max, old) and is_equal_approx(on_line, frac * on_max)
	return [ok, "on %.0f (want %.0f) off %.0f (want %.0f) disabled line on %.0f" % [on_max, float(HULL[id]), off_max, old, on_line]]


func _panel(id: String) -> Array:
	_sw(true)
	var a := _craft(id)
	var has_a: bool = Eng.has(a) and not (Eng.st(a).engines as Array).is_empty()
	var take_a := float(AirDmg.damage(null, a, 50.0, "heavy", {"team": "cov", "label": "gauge"}, "engine_l", Vector3.INF))
	var st_a := String(AirDmg.st(a).state)
	var eng_a := ""
	if has_a:
		for e in Eng.st(a).engines:
			if float(e.hp) < float(e.max):
				eng_a += "%s %.0f/%.0f " % [String(e.id), float(e.hp), float(e.max)]
	_sw(false)
	var b := _craft(id)
	var take_b := float(AirDmg.damage(null, b, 50.0, "heavy", {"team": "cov", "label": "gauge"}, "engine_l", Vector3.INF))
	var st_b := String(AirDmg.st(b).state)
	var ok := has_a and st_a == "ok" and st_b == "disabled"
	return [ok, "on %s (hull took %.1f; engine %s) off %s (hull took %.1f)%s" % [st_a, take_a, eng_a.strip_edges() if eng_a != "" else "none hurt", st_b, take_b, _fx(id)]]


func _bump(id: String) -> Array:
	_sw(true)
	var a := _craft(id)
	var ma := float(AirDmg.st(a).max)
	var ta := float(AirDmg.damage(null, a, ma * 0.5, "collision", {"label": "Collision"}))
	_sw(false)
	var b := _craft(id)
	var mb := float(AirDmg.st(b).max)
	var tb := float(AirDmg.damage(null, b, mb * 0.5, "collision", {"label": "Collision"}))
	var want_a := 0.5 * float(BUMP[id]) * ma
	var ok := is_equal_approx(ta, want_a) and is_equal_approx(tb, 0.5 * mb)
	return [ok, "on took %.1f of %.0f (want %.1f, x %.2f) off took %.1f of %.0f (want %.1f)" % [ta, ma, want_a, float(BUMP[id]), tb, mb, 0.5 * mb]]


func _blowup(id: String) -> Array:
	var base := float(V58.value("craft", "blowup_above_mps", 120.0))
	_sw(true)
	var on_v := float(AB.blowup_above(id, base))
	_sw(false)
	var off_v := float(AB.blowup_above(id, base))
	var ok := is_equal_approx(on_v, 160.0) and is_equal_approx(off_v, 120.0) and is_equal_approx(base, 120.0)
	return [ok, "on %.0f (want 160) off %.0f (want 120; data %.0f)" % [on_v, off_v, base]]


func _enghp(id: String) -> Array:
	_sw(false)
	var b := _craft(id)
	var old := -1.0
	var off_s := ""
	for e in Eng.st(b).engines:
		off_s += "%.0f/%.0f " % [float(e.hp), float(e.max)]
		old = float(e.max)
	var want_off := float((Eng.row(b).engines as Array)[0].get("hp", 250.0))
	_sw(true)
	var a := _craft(id)
	var ok := not (Eng.st(a).engines as Array).is_empty() and is_equal_approx(old, want_off)
	var on_s := ""
	for e in Eng.st(a).engines:
		on_s += "%.0f/%.0f " % [float(e.hp), float(e.max)]
		ok = ok and is_equal_approx(float(e.hp), float(ENGHP[id])) and is_equal_approx(float(e.max), float(ENGHP[id]))
	for e in Eng.st(b).engines:
		ok = ok and is_equal_approx(float(e.max), want_off)
	return [ok, "%d engines on %s(want %.0f) off %s(want %.0f)%s" % [(Eng.st(a).engines as Array).size(), on_s, float(ENGHP[id]), off_s, want_off, _fx(id)]]


func _hooks() -> Array:
	var ok := true
	var got: Array = []
	for k in HOOK_FILES.size():
		var n := FileAccess.get_file_as_string(HOOK_FILES[k]).count("# V68 AIRBAL (airbal_v68)")
		got.append("%s %d/%d" % [String(HOOK_FILES[k]).get_file(), n, HOOK_COUNT[k]])
		ok = ok and n == HOOK_COUNT[k]
	return [ok, ", ".join(got)]


func _default_off() -> Array:
	OS.unset_environment("REACH_AIRBAL_V68")
	var on_v: bool = AB.on()
	var c := _craft("pelican")
	var m := float(AirDmg.st(c).max)
	var old := float(load("res://fps/v66/crash/loader.gd").craft_row("pelican").get("hp", 800))
	return [not on_v and is_equal_approx(m, old), "env unset: on() %s, pelican pool %.0f (want false, %.0f)" % [str(on_v), m, old]]


func _tick_once(id: String) -> Array:
	var c := Ctl.new()
	c.actor_id = id
	c.name = "AirbalGaugeCtl_" + id
	made.append(c)
	var m := float(AirDmg.st(c).max)
	c.v58_crash_tick(0.016, 140.0, 1, 0.0)
	return [int(c.blowups), String(AirDmg.st(c).state), m - float(AirDmg.st(c).hp), m]


func _crashtick(id: String) -> Array:
	_sw(true)
	var a := _tick_once(id)
	_sw(false)
	var b := _tick_once(id)
	var want := float(a[3]) * (140.0 - 40.0) / (160.0 - 40.0) * float(BUMP[id])
	var ok := int(a[0]) == 0 and String(a[1]) == "ok" and is_equal_approx(float(a[2]), want) and int(b[0]) == 1 and String(b[1]) == "down"
	return [ok, "140 m/s: on blowups %d state %s took %.1f of %.0f (want %.1f) off blowups %d state %s" % [int(a[0]), a[1], float(a[2]), float(a[3]), want, int(b[0]), b[1]]]
