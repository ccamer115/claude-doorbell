extends SceneTree
## V69 STRIKE unit gauge (strike_v69): the pure rules, no level. Fiction: a video game. Logic only.
##   godot --headless --path . --script res://tests/v69strike/unit.gd -- [--control=<red>]
## One line: "STRIKE-UNIT: PASS|FAIL <checks>". Checks: UNIT-HOLD, UNIT-DRIFT, UNIT-SIGHT, UNIT-REFUSE, UNIT-DAMAGE, UNIT-POINTS, UNIT-OFF, UNIT-DATA.
## Red: --control=unitred (the hold locks at once: UNIT-HOLD fails), --control=nodrift (UNIT-DRIFT fails), --control=nogate / nocool / free (UNIT-REFUSE fails),
## --control=leak (UNIT-OFF fails).

const Strike := preload("res://fps/v69/strike/strike.gd")
var bad: Array = []
var ran: Array = []


func _ok(tag: String, cond: bool, msg: String) -> void:
	if not ran.has(tag):
		ran.append(tag)
	print("[%s] %s %s" % ["PASS" if cond else "FAIL", tag, msg])
	if not cond and not bad.has(tag):
		bad.append(tag)


func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		if String(a).begins_with("--control="):
			Strike.override["control"] = String(a).trim_prefix("--control=")
	Strike.override["strike_v69"] = true
	var dt := 1.0 / 60.0
	var P := Vector3(100, 0, 50)
	# HOLD: 2.9 s never locks, 3 s does, a release starts it over
	var h := Strike.new_hold()
	var got := ""
	for i in int(2.9 * 60.0):
		var r := Strike.hold_step(h, dt, true, true, P)
		if r == "lock":
			got = "lock at frame %d" % i
	_ok("UNIT-HOLD", got == "", "2.9 s held: %s" % (got if got != "" else "no lock"))
	var r2 := Strike.hold_step(h, dt, false, true, P)
	_ok("UNIT-HOLD", r2 == "reset:released" and not bool(h.on), "release -> %s" % r2)
	h = Strike.new_hold()
	var lock_f := -1
	for i in 240:
		if Strike.hold_step(h, dt, true, true, P) == "lock":
			lock_f = i
			break
	_ok("UNIT-HOLD", lock_f >= 179 and lock_f <= 181, "held from cold: lock at frame %d (want 180 = 3.0 s)" % lock_f)
	# DRIFT: 3 m off the anchor keeps it, 5 m starts it over
	h = Strike.new_hold()
	var lk := false
	var reset := ""
	for i in 200:
		var p := P + (Vector3(3.0, 0, 0) if i > 60 else Vector3.ZERO)
		var r := Strike.hold_step(h, dt, true, true, p)
		lk = lk or r == "lock"
	_ok("UNIT-DRIFT", lk, "3 m drift: lock %s" % lk)
	h = Strike.new_hold()
	lk = false
	for i in 200:
		var p := P + (Vector3(5.0, 0, 0) if i > 120 else Vector3.ZERO)
		var r := Strike.hold_step(h, dt, true, true, p)
		if r.begins_with("reset"):
			reset = r
		if r == "lock":
			lk = true
	_ok("UNIT-DRIFT", reset == "reset:drift" and not lk, "5 m drift at 2 s: %s, lock inside 3.3 s %s" % [reset, lk])
	# SIGHT: losing the aim point starts it over
	h = Strike.new_hold()
	reset = ""
	for i in 100:
		var r := Strike.hold_step(h, dt, true, i != 90, P)
		if r.begins_with("reset"):
			reset = r
	_ok("UNIT-SIGHT", reset == "reset:sight", "aim lost for a frame: %s" % reset)
	# REFUSE
	var ok_m := Strike.refusal("missile", 10000, 0.0, false, 300.0)
	var poor := Strike.refusal("missile", 400, 0.0, false, 300.0)
	var cool := Strike.refusal("missile", 10000, 20.0, false, 300.0)
	var gate := Strike.refusal("lance", 10000, 0.0, false, 300.0)
	var lance := Strike.refusal("lance", 10000, 0.0, true, 300.0)
	var far := Strike.refusal("missile", 10000, 0.0, true, 1600.0)
	_ok("UNIT-REFUSE", ok_m == "" and lance == "", "allowed: missile '%s', lance with Uplink '%s'" % [ok_m, lance])
	_ok("UNIT-REFUSE", poor.begins_with("Not enough"), "400 cr: '%s'" % poor)
	_ok("UNIT-REFUSE", cool.contains("cooling"), "cooldown 20 s: '%s'" % cool)
	_ok("UNIT-REFUSE", gate.contains("offline"), "lance, no Uplink: '%s'" % gate)
	_ok("UNIT-REFUSE", far.begins_with("Out of range"), "1,600 m: '%s'" % far)
	# DAMAGE
	var l0 := Strike.damage_at("lance", 10.0)
	var l40 := Strike.damage_at("lance", 40.0)
	var l65 := Strike.damage_at("lance", 65.0)
	var l91 := Strike.damage_at("lance", 91.0)
	var m0 := Strike.damage_at("missile", 0.0)
	var m13 := Strike.damage_at("missile", 13.0)
	_ok("UNIT-DAMAGE", l0 >= 5000.0 and l40 >= 5000.0 and l65 > 0.0 and l65 < 400.0 and l91 == 0.0 and m0 == 260.0 and m13 == 0.0,
		"lance 10 m %.0f, 40 m %.0f, 65 m %.0f, 91 m %.0f; missile 0 m %.0f, 13 m %.0f" % [l0, l40, l65, l91, m0, m13])
	# POINTS: 6 missiles inside the 30 m spread, not on one circle
	var pts := Strike.impact_points("missile", P, 7)
	var ds: Array = []
	for p in pts:
		ds.append(snappedf(Vector2((p as Vector3).x - P.x, (p as Vector3).z - P.z).length(), 0.1))
	var inside := true
	for d in ds:
		inside = inside and float(d) <= 15.0 * 1.15
	_ok("UNIT-POINTS", pts.size() == 6 and inside and float(ds.max()) - float(ds.min()) > 4.0, "distances %s" % str(ds))
	# OFF: no node, no row, cmd as it came
	Strike.override["strike_v69"] = false
	var g := Node3D.new()
	root.add_child(g)
	var n = Strike.attach(g)
	var cmd := {"fire": true, "aim": true}
	var c2 := Strike.gun_cmd(g, cmd)
	_ok("UNIT-OFF", n == null and Strike.rows().is_empty() and c2 == cmd and not Strike.is_uplink({"spawn": {"kind": "strike_uplink"}}),
		"off: node %s, rows %d, cmd same %s" % [str(n), Strike.rows().size(), c2 == cmd])
	Strike.override["strike_v69"] = true
	# DATA: both types present, numbers as the plan file
	var m := Strike.type_row("missile")
	var L := Strike.type_row("lance")
	_ok("UNIT-DATA", int(m.get("cost", 0)) == 500 and float(m.get("cooldown_s", 0)) == 60.0 and float(m.get("delay_s", 0)) == 5.0 and int(L.get("cost", 0)) == 2000
		and float(L.get("cooldown_s", 0)) == 240.0 and float(L.get("delay_s", 0)) == 12.0 and float(L.get("kill_m", 0)) == 40.0 and bool(L.get("needs_uplink", false))
		and not bool(m.get("needs_uplink", true)) and float(Strike.val("hold_s", 0)) == 3.0 and String(Strike.val("key", "")) == "3"
		and not bool((Strike.data().get("flags", {}) as Dictionary).get("strike_v69", true)), "rows %s / %s" % [str(m.get("label")), str(L.get("label"))])
	for tag in ["UNIT-HOLD", "UNIT-DRIFT", "UNIT-SIGHT", "UNIT-REFUSE", "UNIT-DAMAGE", "UNIT-POINTS", "UNIT-OFF", "UNIT-DATA"]:
		if not ran.has(tag):
			bad.append(tag + "(never ran)")
	print("STRIKE-UNIT: %s" % ("PASS" if bad.is_empty() else "FAIL " + ",".join(bad)))
	quit(0 if bad.is_empty() else 1)
