## V68 CRASHFIX gauge (dspark_v68). The real desert, the real craft, the game's own AirDmg.disable and flight. Fiction: a video game.
##   godot --headless --fixed-fps 60 --path . --script res://tests/v68crashfix/crashfix_gauge.gd -- --row=<park|parkhigh> [--control=<red>]
## Final line: CRASHFIX-<ROW>: PASS|FAIL <numbers>. Switches come from env (REACH_DSPARK_V68); the rows file sets them per arm.
## rows (run with REACH_SURVIVAL_V67=off so the Anvil craft stand on their pads)
##   park      the Bombard (longsword) parked on 4 supports, Disabled (engine_l, as stray fire does). Wants: the hull moves < 3 m in 10 s, it blew up where
##             it stood (touchdown "grounded"), no wreck roll faster than 4 m/s, nobody crushed.                         reds: off, control nostill+noparked
##   parkhigh  the same craft lifted 0.6 m first and read as a pool-parked craft reads (0 supports, landed false, flight_state "flight"). Same wants.
##             reds: off, noground
extends SceneTree

const UNPAUSE := "res://tests/v66common/unpause_v66.gd"
const AirDmg := preload("res://fps/v66/crash/airdmg.gd")
const CF := preload("res://fps/v68/crashfix/crashfix.gd")
var row := ""
var control := ""
var game = null
var done := false
var Terrain = null


func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		var s := String(a)
		if s.begins_with("--row="): row = s.substr(6)
		elif s.begins_with("--control="): control = s.substr(10)
	CF.control = control
	root.size = Vector2i(1280, 720)
	game = (load("res://fps/scenes/main.tscn") as PackedScene).instantiate()
	if game.get("force_qa") != null: game.set("force_qa", true)
	root.add_child(game)
	create_timer(600).timeout.connect(func(): _fin("FAIL", "watchdog"))
	_run.call_deferred()


func _fin(verdict: String, t: String) -> void:
	if done: return
	done = true
	print("crashfix stats %s last %s flags dspark=%s" % [str(CF.stats), str(CF.last), str(CF.flag("dspark_v68"))])
	print("CRASHFIX-%s: %s %s%s" % [row.to_upper(), verdict, t, (" control=" + control) if control != "" else ""])
	quit(0 if verdict != "FAIL" else 1)


func frames(n: int) -> void:
	for i in n:
		if bool(game.get("paused")): load(UNPAUSE).unpause(game)
		await physics_frame


func find(aid: String):
	for c in game.aircraft:
		if is_instance_valid(c) and String(c.get("actor_id")) == aid:
			return c
	return null


func mgr(c):
	return load("res://fps/v66/crash/mgr.gd").get_for(game, c)


func _run() -> void:
	Terrain = load("res://sim/v66/desert/terrain.gd")
	await frames(240)
	match row:
		"park": await _park(false)
		"parkhigh": await _park(true)
		_: _fin("FAIL", "unknown row")


func _park(lift: bool) -> void:
	var c = find("longsword")
	if c == null: _fin("FAIL", "no longsword"); return
	if lift:
		c.global_position.y += 0.6   # SETUP: as a craft parked over the collision tiles stands (gear rays miss)
		c.landed = false
		c.flight_state = "flight"   # as a pool-parked / pad craft reads at load (probe 10 Dec: fs flight, landed false, supports 0)
		c.reset_physics_interpolation()   # disabled in the same frame: its own tick does not run first (a pool / pad craft is not ticked)
	var sup0 := int(c.support_count())
	var p0: Vector3 = c.global_position
	var m = mgr(c)
	var crushed0: int = int(m.crushed) if m != null else 0
	AirDmg.disable(game, c, "engine_l", {"label": "gauge"})
	var vmax := 0.0
	var last_pos: Vector3 = p0
	for i in 600:
		await frames(1)
		if is_instance_valid(c) and c.visible:
			vmax = maxf(vmax, (c.velocity as Vector3).length())
			last_pos = c.global_position
	m = mgr(c)
	var outcome := "-"
	var roll := 0.0
	var slid := 0.0
	var wreck_at := last_pos
	if m != null:
		for r in m.log_rows:
			if String(r.get("craft", "")) != String(c.name): continue
			match String(r.get("ev", "")):
				"touchdown": outcome = String(r.get("outcome", "-"))
				"roll": roll = maxf(roll, float(r.get("speed", 0.0)))
				"hull_landed": slid = maxf(slid, float(r.get("slid_m", 0.0)))
		for w in game.get_children():
			if String(w.name).begins_with("WreckV66_%s" % String(c.name)):
				wreck_at = (w as Node3D).global_position
	var moved: float = Vector2(wreck_at.x - p0.x, wreck_at.z - p0.z).length()
	var crushed: int = (int(m.crushed) if m != null else 0) - crushed0
	var fails: PackedStringArray = []
	if moved >= 3.0: fails.append("moved %.1f m" % moved)
	if outcome != "grounded": fails.append("outcome %s" % outcome)
	if roll > 4.0: fails.append("wreck roll %.1f m/s" % roll)
	if crushed > 0: fails.append("crushed %d" % crushed)
	_fin("PASS" if fails.is_empty() else "FAIL", "supports %d, moved %.1f m, outcome %s, roll %.1f m/s, slid %.1f m, hull speed max %.1f, crushed %d%s" % [sup0, moved, outcome, roll, slid, vmax, crushed, "" if fails.is_empty() else " | " + "; ".join(fails)])
