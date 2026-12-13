## RG5-7 (Step 6f-2, RB-G5): a LAN joiner who is SEATED when the host's word on his hit points arrives must still lose them.
## Before 6f-2 world._own_hp called vitals.damage, which refuses while possession.mode != "ON_FOOT": the drop was lost for good (my_hp moved on).
## One process (the hangar demo as tests/v67net_core's hangar row, no network): the joiner's NetWorldV67 script, fed the host's numbers by hand.
##   arm A seated: mode ROVER, host hp 100 -> 60  => health 100 -> 60      arm B on foot (control): 100 -> 70 => health -> 70 (unchanged rule)
## Red: on main before 6f-2 arm A stays at 100. Fiction: a video game. Test code only.
##   godot --headless --fixed-fps 60 --path . --script res://tests/v69dmg/rg5_07_seated_ownhp.gd
extends SceneTree

var demo: Node3D


func _initialize() -> void:
	create_timer(180.0).timeout.connect(func(): print("RG5-7 FAIL: watchdog"); quit(2))
	demo = load("res://fps/systems/demo.gd").new()
	demo.name = "R23"
	demo.force_qa = true
	root.add_child(demo)
	_run.call_deferred()


func _arm(seated: bool, host_hp: float) -> float:
	var w = load("res://fps/v67/net/world.gd").new()
	w.game = demo
	w.role = "join"
	w.my_hp = 100.0
	demo.vitals.heal()
	demo.paused = false
	demo.possession.mode = "ROVER" if seated else "ON_FOOT"
	w._own_hp(host_hp)
	var h := float(demo.vitals.health)
	demo.possession.mode = "ON_FOOT"
	w.free()
	return h


func _run() -> void:
	for i in 30:
		await physics_frame
	var a := _arm(true, 60.0)
	var b := _arm(false, 70.0)
	var ok: bool = is_equal_approx(a, 60.0) and is_equal_approx(b, 70.0)
	print("RG5-7 %s: seated joiner, host hp 100 -> 60: health %.1f (want 60); on-foot control 100 -> 70: health %.1f (want 70)" % ["PASS" if ok else "FAIL", a, b])
	quit(0 if ok else 1)
