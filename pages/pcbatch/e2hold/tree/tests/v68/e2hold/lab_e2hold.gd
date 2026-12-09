extends SceneTree
## E2HOLD_V68 lab (Claude2, 9 Dec 2026). Fiction: a video game. The REAL fps/v66/crash/deadstick.gd, mgr.gd and airdmg.gd (hooked by
## tools/hook_e2hold_v68.py) and the REAL craftw1 aboard.gd node, on a stand-in E2 (a DROPSHIP CharacterBody3D with the E2's own collision parts,
## actor_id "vulture": crash.json's row, hull 2200, top 220 m/s) and a player capsule. The deadstick tick is called each physics frame as the craft
## controller does once the craft is disabled.
##  E2HOLD-PARK (42k walk 366, 43k walk 363): the E2 parked at the PC's spot (120, 45.71, -55), yaw 270 (REPLAY34E), the player standing inside it at the
##    death spot (E2 frame); a blast takes the hull under the disable line. Pass: the E2 moves 0 m, the player is not crushed, and the game's own
##    parked branch ran (mgr log "grounded_blew"). Red: REACH_PARKHOLD_V68=off (today): the E2 moves and the player is crushed.
##  E2HOLD-ABOARD: the same E2 disabled while hovering 2 m up (not parked: it falls and touches down as today) with the player aboard. Pass: not crushed by
##    it. Red: REACH_ABOARDCRUSH_V68=off: crushed.
## The craft's own explosion still reaches the player (Rule 21); the rows count only "Crushed by a falling craft".
const DS := preload("res://fps/v66/crash/deadstick.gd")
const AD := preload("res://fps/v66/crash/airdmg.gd")
const EH := preload("res://fps/v68/e2hold/e2hold.gd")

class Vitals extends RefCounted:
	var deaths: Array = []
	var health := 100.0
	var max_health := 100.0
	func damage(amount: float, why: String) -> void:
		deaths.append([amount, why])

class Poss extends RefCounted:
	var mode := "ON_FOOT"
	var seat = null
	var message := ""

class GameStub extends Node3D:
	var player = null
	var possession = Poss.new()
	var vitals = Vitals.new()
	var aircraft: Array = []
	var paused := false

class Craft extends CharacterBody3D:
	var kind := "DROPSHIP"
	var actor_id := "vulture"
	var tuning := {"maximum": 220.0, "yawRate": 0.6, "pitchRate": 0.6, "rollRate": 1.2, "angularAcceleration": 2.0, "model": "res://none.glb"}
	var flight_state := "parked"
	var landed := true
	var boost_active := false
	var throttle := 0.0
	var in_space := false
	var occupied := false
	var pitch_pending := 0.0
	var yaw_pending := 0.0
	var pitch_velocity := 0.0
	var roll_velocity := 0.0
	var yaw_velocity := 0.0
	var look_yaw := 0.0
	var look_pitch := 0.0
	var real_speed := 0.0
	var plane_speed := 0.0
	var flight_message := ""
	var load_value := 0.0
	var crash_state := ""
	var sit_drop := 0.0
	var inspection_frozen := false
	var model: Node3D
	var parts: Array = []
	var board_anchor := Vector3.ZERO
	var exit_candidates: Array = []
	func rotate_local_safe(axis: Vector3, ang: float) -> bool:
		if absf(ang) < 0.000001: return true
		global_basis = (global_basis * Basis(axis, ang)).orthonormalized()
		return true
	func stop() -> void:
		velocity = Vector3.ZERO

func _initialize() -> void:
	_run.call_deferred()

func _convex(pts: Array) -> ConvexPolygonShape3D:
	var pv := PackedVector3Array()
	for p in pts: pv.append(Vector3(p[0], p[1], p[2]))
	var s := ConvexPolygonShape3D.new()
	s.points = pv
	return s

func _arm(g: GameStub, pl: CharacterBody3D, at_local: Vector3, hover: float) -> Dictionary:
	var d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(OS.get_environment("E2_JSON") if OS.get_environment("E2_JSON") != "" else "res://assets/v66/ffx02/trebuchet_e2/trebuchet_e2-collision.json"))
	var c := Craft.new()
	c.name = "Vulture"
	c.collision_layer = 4
	c.collision_mask = 1
	c.model = Node3D.new()
	c.add_child(c.model)
	for p in d.parts:
		var cs := CollisionShape3D.new()
		cs.shape = _convex(p)
		c.add_child(cs)
		c.parts.append(cs)
	g.add_child(c)
	c.global_transform = Transform3D(Basis(Vector3.UP, deg_to_rad(270.0)), Vector3(120.0, 45.71 + hover, -55.0))   # REPLAY34E parked spot
	if hover > 0.0:
		c.flight_state = "flying"
		c.landed = false
	g.aircraft = [c]
	var ab = load("res://fps/v66/craftw1/aboard.gd").new()
	ab.name = "CraftW1"
	ab.craft = c
	c.add_child(ab)
	pl.global_position = c.global_transform * at_local
	pl.add_collision_exception_with(c)
	c.add_collision_exception_with(pl)
	ab.aboard[pl.get_instance_id()] = true   # walking inside it (aboard.gd's own list)
	for k in 3: await physics_frame
	var p0 := c.global_position
	g.vitals.deaths.clear()
	var m = load("res://fps/v66/crash/mgr.gd").get_for(g, c)
	var rows0: int = m.log_rows.size()
	var hp: float = float(AD.st(c).max)
	AD.damage(g, c, hp * 0.81 / 0.8, "blast", {"team": "cov", "id": -1, "label": "Dragonfly bomb"})   # blast class x0.8 (crash.json): hull just under the 20 % disable line
	var st0 := String(AD.st(c).state)
	var moved_first := -1.0
	var ticks := 0
	for k in 120:
		if AD.disabled(c):
			DS.tick(c, 1.0 / 60.0, {})
			ticks += 1
		await physics_frame
		if moved_first < 0.0 and c.global_position.distance_to(p0) > 0.001:
			moved_first = c.global_position.distance_to(p0)
	var crushed := 0
	var why: Array = []
	for dd in g.vitals.deaths:
		why.append(String(dd[1]))
		if String(dd[1]) == "Crushed by a falling craft": crushed += 1
	var evs: Array = []
	for i in range(rows0, m.log_rows.size()): evs.append(String(m.log_rows[i].get("ev", "")) + ("/" + String(m.log_rows[i].get("outcome", "")) if m.log_rows[i].has("outcome") else ""))
	var out := {"state_after_hit": st0, "state_now": String(AD.st(c).state), "deadstick_ticks": ticks, "first_move_m": snappedf(moved_first, 0.0001),
		"craft_moved_m": snappedf(c.global_position.distance_to(p0), 0.0001), "crushed": crushed, "player_damage": why, "mgr_log": evs}
	c.queue_free()
	for k in 2: await physics_frame
	for w in g.get_children():
		if String(w.name).begins_with("WreckV66"): w.queue_free()
	m.queue_free()
	for k in 2: await physics_frame
	return out

func _run() -> void:
	var g := GameStub.new()
	g.name = "Game"
	root.add_child(g)
	var ground := StaticBody3D.new()
	ground.collision_layer = 1
	var gs := CollisionShape3D.new()
	var bs := BoxShape3D.new()
	bs.size = Vector3(2000, 2, 2000)
	gs.shape = bs
	gs.position = Vector3(0, 45.71 - 1.0, 0)
	ground.add_child(gs)
	g.add_child(ground)
	var pl := CharacterBody3D.new()
	pl.name = "Player"
	pl.collision_layer = 2
	var pc := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.35
	cap.height = 1.9
	pc.shape = cap
	pc.position = Vector3(0, 0.95, 0)
	pl.add_child(pc)
	g.add_child(pl)
	g.player = pl
	var row := OS.get_environment("E2HOLD_ROW")
	var fails := 0
	if row == "" or row == "park":
		for cs in [["42k walk 366", Vector3(0.16, 5.2, -12.91)], ["43k walk 363", Vector3(-0.29, 5.2, -12.7)]]:
			var r: Dictionary = await _arm(g, pl, cs[1], 0.0)
			var ok: bool = r.state_after_hit == "disabled" and float(r.craft_moved_m) < 0.001 and int(r.crushed) == 0 and (r.mgr_log as Array).has("grounded_blew")
			if not ok: fails += 1
			print("E2HOLD-PARK %s: %s (parkhold %s, aboardcrush %s; %s)" % [cs[0], "PASS" if ok else "FAIL", str(EH.flag("parkhold_v68")), str(EH.flag("aboardcrush_v68")), JSON.stringify(r)])
	if row == "" or row == "aboard":
		var r2: Dictionary = await _arm(g, pl, Vector3(0.16, 5.2, -12.91), 2.0)
		var ok2: bool = r2.state_after_hit == "disabled" and int(r2.crushed) == 0 and (r2.mgr_log as Array).size() > 0
		if not ok2: fails += 1
		print("E2HOLD-ABOARD 42k spot, E2 disabled hovering 2 m up (falls, touches down): %s (parkhold %s, aboardcrush %s; %s)" % ["PASS" if ok2 else "FAIL", str(EH.flag("parkhold_v68")), str(EH.flag("aboardcrush_v68")), JSON.stringify(r2)])
	print("E2HOLD-LAB: %s (%d failed); stats %s" % ["PASS" if fails == 0 else "FAIL", fails, JSON.stringify(EH.stats)])
	quit(0 if fails == 0 else 1)
