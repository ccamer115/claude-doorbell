## L8 review (CRV17C L8, 6f x M3): RG5-7 again, on M3 LIFECOUNT's death path. With the host's death counter (lives >= 0), world._own_hp kills the
## joiner's game when the counter moves. M3 wrote that kill as game.vitals.damage(100000), which refuses while possession.mode != "ON_FOOT" (the bug
## 6f-2 fixed on the other two paths): a joiner killed in a vehicle stayed alive on his own screen. Fix: the same Damage.apply(player "any") as 6f-2.
##   arm A seated: mode ROVER, lives 0 -> 1                    => health 0 (dead)
##   arm B on foot (control): lives 0 -> 1                     => health 0
##   arm C seated, legit hit, no death: hp 100 -> 55, lives 0  => health 55 (6f-2 path, unchanged)
## Red: before the fix arm A stays at 100. Fiction: a video game. Test code only.
##   godot --headless --fixed-fps 60 --path . --script res://tests/v69dmg/rg5_07b_seated_lifecount.gd
extends SceneTree

var demo: Node3D


func _initialize() -> void:
	create_timer(180.0).timeout.connect(func(): print("RG5-7b FAIL: watchdog"); quit(2))
	demo = load("res://fps/systems/demo.gd").new()
	demo.name = "R23"
	demo.force_qa = true
	root.add_child(demo)
	_run.call_deferred()


func _arm(seated: bool, host_hp: float, lives_from: int, lives_to: int) -> float:
	var w = load("res://fps/v67/net/world.gd").new()
	w.game = demo
	w.role = "join"
	w.my_hp = 100.0
	w.my_lives = lives_from
	demo.vitals.heal()
	demo.paused = false
	demo.possession.mode = "ROVER" if seated else "ON_FOOT"
	w._own_hp(host_hp, lives_to)
	var h := float(demo.vitals.health)
	demo.possession.mode = "ON_FOOT"
	w.free()
	return h


## one arm per process (a death starts the death camera, which holds the next arm): -- A | B | C ; no arg = run all three as child processes
func _run() -> void:
	var args := OS.get_cmdline_user_args()
	if args.is_empty():
		var out := {}
		for arm in ["A", "B", "C"]:
			var o: Array = []
			OS.execute(OS.get_executable_path(), ["--headless", "--fixed-fps", "60", "--path", ProjectSettings.globalize_path("res://"), "--script", "res://tests/v69dmg/rg5_07b_seated_lifecount.gd", "--", arm], o, true)
			var h := -1.0
			for line in "\n".join(o).split("\n"):
				if line.begins_with("RG5-7b ARM %s " % arm):
					h = float(line.get_slice(" ", 3))
			out[arm] = h
		var ok: bool = out.A == 0.0 and out.B == 0.0 and is_equal_approx(out.C, 55.0)
		print("RG5-7b %s: seated joiner killed host-side (lives 0 -> 1): health %.1f (want 0); on-foot control: %.1f (want 0); seated legit hit 100 -> 55, no death: %.1f (want 55)" % ["PASS" if ok else "FAIL", out.A, out.B, out.C])
		quit(0 if ok else 1)
		return
	for i in 30:
		await physics_frame
	var arm: String = args[0]
	var h := 0.0
	match arm:
		"A":
			h = _arm(true, 100.0, 0, 1)
		"B":
			h = _arm(false, 100.0, 0, 1)
		_:
			h = _arm(true, 55.0, 0, 0)
	print("RG5-7b ARM %s %.1f" % [arm, h])
	quit(0)
