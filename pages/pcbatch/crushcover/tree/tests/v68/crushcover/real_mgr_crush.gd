extends SceneTree
## CRUSHCOVER_V68: the REAL fps/v66/crash/mgr.gd _crush (with the hook line) on the lab E2 (built from its collision file as aboard.gd does): the 34e
## walk 324 / 340 positions (E2 shell in shellopen_v68's drawn form, ramp down: the REAL shellopen.gd + data must be in the tree) with a crashing craft box over them, switch on and off; plus the open-ramp case. Counts the player's crush deaths
## (game.vitals.damage "Crushed by a falling craft"). Fiction: a video game.
const MGR := "res://fps/v66/crash/mgr.gd"
var e2: StaticBody3D

class Vitals extends RefCounted:
	var deaths: Array = []
	func damage(amount: float, why: String) -> void:
		deaths.append([amount, why])

class Poss extends RefCounted:
	var mode := "ON_FOOT"
	var seat = null

class GameStub extends Node3D:
	var player = null
	var possession = Poss.new()
	var vitals = Vitals.new()

func _initialize() -> void:
	_run.call_deferred()

func _convex(pts: Array) -> ConvexPolygonShape3D:
	var pv := PackedVector3Array()
	for p in pts: pv.append(Vector3(p[0], p[1], p[2]))
	var s := ConvexPolygonShape3D.new()
	s.points = pv
	return s

func _build_e2(parent: Node, json: String) -> void:
	var d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(json))
	e2 = StaticBody3D.new()
	e2.set_script(load("res://tests/v68/crushcover/e2_stand.gd"))
	e2.name = "Vulture"
	e2.collision_layer = 4
	parent.add_child(e2)
	for p in d.parts:
		var cs := CollisionShape3D.new()
		cs.shape = _convex(p)
		e2.add_child(cs)
	var w := StaticBody3D.new()
	w.name = "WalkFloorV66"
	w.collision_layer = 512
	e2.add_child(w)
	for p in d.walk:
		var cs := CollisionShape3D.new()
		cs.shape = _convex(p)
		w.add_child(cs)
	OS.set_environment("REACH_SHELLOPEN_V68", "on")
	load("res://fps/v68/shellopen/shellopen.gd").ramp(e2, true)   # as aboard.gd's shellopen hook: ramp down, shell cut to the drawn opening

func _run() -> void:
	var json: String = OS.get_environment("CRUSH_E2_JSON") if OS.get_environment("CRUSH_E2_JSON") != "" else "res://assets/v66/ffx02/trebuchet_e2/trebuchet_e2-collision.json"
	var g := GameStub.new()
	root.add_child(g)
	_build_e2(g, json)
	var pl := CharacterBody3D.new()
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
	var craft := StaticBody3D.new()
	craft.name = "CrashingCraft"
	craft.collision_layer = 4
	var cc := CollisionShape3D.new()
	var cb := BoxShape3D.new()
	cc.shape = cb
	craft.add_child(cc)
	g.add_child(craft)
	var m = load(MGR).new()
	m.game = g
	var arms := [["walk324", Vector3(-1.1, 4.0, -9.94), Vector3(0, 8.5, -9), Vector3(16, 9, 18), false], ["walk340", Vector3(-0.32, 5.2, -11.93), Vector3(0, 8.5, -9), Vector3(16, 9, 18), false],
		["open ramp mouth (craft low behind)", Vector3(0.0, 1.2, 5.0), Vector3(0, 2.0, 16), Vector3(16, 6, 30), true]]
	var fails := 0
	for a in arms:
		pl.global_position = a[1]
		cb.size = a[3]
		craft.global_position = a[2]
		craft.remove_meta("cr66_box") if craft.has_meta("cr66_box") else null
		for k in 3:
			await physics_frame
		var res := {}
		for sw in ["on", "off"]:
			OS.set_environment("REACH_CRUSHCOVER_V68", sw)
			g.vitals.deaths.clear()
			m._crush(craft)
			res[sw] = g.vitals.deaths.size()
		var want_on: int = 1 if a[4] else 0
		var ok: bool = res.on == want_on and res.off == 1
		if not ok: fails += 1
		print("CRUSHCOVER-REALMGR %s: %s (player crush deaths: switch on %d (want %d), switch off %d (want 1, as today))" % [a[0], "PASS" if ok else "FAIL", res.on, want_on, res.off])
	print("CRUSHCOVER-REALMGR: %s (%d of %d failed)" % ["PASS" if fails == 0 else "FAIL", fails, arms.size()])
	quit(0 if fails == 0 else 1)
