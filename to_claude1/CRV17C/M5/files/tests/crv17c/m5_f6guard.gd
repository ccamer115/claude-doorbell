## CRV17C M5 gauge: the F6 open-air shortcut (controller.gd rotate_local_safe, crv17c_f6_sweepfast) runs only while bombardlag_v67 is ON.
## Same flight lab and 600 turns as tests/crv17c/f6_sweepfast.gd (300 m, 30 m, 6 m, 4 m from a wall), run twice: bombardlag ON and bombardlag OFF
## (REACH_BOMBARDLAG_V67, flightctl.gd reset between arms). Each turn: full sweep (F6 off) vs F6 on, from the same saved pose.
## PASS = both arms: 0 different answers, poses within 1e-5; bombardlag ON: shortcut used > 0; bombardlag OFF: shortcut used == 0.
## Red: the same gauge on the tree without the M5 guard -> bombardlag OFF arm uses the shortcut -> FAIL.
## Run: godot --headless --path . -s tests/crv17c/m5_f6guard.gd   Fiction: a video game.
extends SceneTree

const FCTL67 := preload("res://fps/v67/flightctl/flightctl.gd")
var game: Node3D


func _initialize() -> void:
	load("res://fps/v65/dropmode/loader.gd").override["bay_flight"] = true
	game = Node3D.new()
	game.set_script(load("res://tests/v68moth/flylab_game.gd"))
	game.craft_ids = ["banshee"]
	root.add_child(game)
	_go.call_deferred()


func _turn(c, xf: Transform3D, axis: Vector3, ang: float, mode: String) -> Array:
	OS.set_environment("REACH_CRV17C_F6_SWEEPFAST", mode)
	c.global_transform = xf
	var ok: bool = c.rotate_local_safe(axis, ang)
	return [ok, c.global_transform]


func _arm(c, lag: String) -> Array:
	OS.set_environment("REACH_BOMBARDLAG_V67", lag)
	FCTL67.reset()
	var rng := RandomNumberGenerator.new()
	rng.seed = 1213
	var diff_ok := 0
	var max_d := 0.0
	var f0: int = int(c.sweep_fast_n)
	for place in [Vector3(0, 300, 0), Vector3(0, 30, 0), Vector3(0, 6, 0), Vector3(4, 12, 0)]:
		for k in 150:
			var xf := Transform3D(Basis.from_euler(Vector3(rng.randf_range(-0.6, 0.6), rng.randf_range(-PI, PI), rng.randf_range(-0.8, 0.8))), place)
			c.flight_state = "flight"
			c.landed = false
			c.velocity = -xf.basis.z * rng.randf_range(20.0, 90.0)
			var axis: Vector3 = [Vector3.UP, Vector3.RIGHT, Vector3.BACK][k % 3]
			var ang := deg_to_rad(rng.randf_range(0.3, 12.0)) * (1.0 if rng.randf() < 0.5 else -1.0)
			var a := _turn(c, xf, axis, ang, "off")
			var b := _turn(c, xf, axis, ang, "on")
			var d := 0.0
			for col in 3:
				d = maxf(d, ((a[1] as Transform3D).basis[col] - (b[1] as Transform3D).basis[col]).length())
			d = maxf(d, ((a[1] as Transform3D).origin - (b[1] as Transform3D).origin).length())
			max_d = maxf(max_d, d)
			if a[0] != b[0]:
				diff_ok += 1
	var used: int = int(c.sweep_fast_n) - f0
	print("M5 bombardlag %s (lag_on %s): turns 600, different answers %d, max pose diff %.8f, shortcut used %d" % [lag, FCTL67.lag_on(), diff_ok, max_d, used])
	return [diff_ok, max_d, used]


func _go() -> void:
	for i in 30:
		await physics_frame
	var c = game.craft if game.get("craft") != null else game.aircraft[0]
	var wall := StaticBody3D.new()
	var cs := CollisionShape3D.new()
	var bx := BoxShape3D.new()
	bx.size = Vector3(2, 40, 40)
	cs.shape = bx
	wall.add_child(cs)
	root.add_child(wall)
	wall.global_position = Vector3(8, 20, 0)
	await physics_frame
	var on_r := _arm(c, "on")
	var off_r := _arm(c, "off")
	var ok_on: bool = on_r[0] == 0 and on_r[1] <= 1e-5 and on_r[2] > 0
	var ok_off: bool = off_r[0] == 0 and off_r[1] <= 1e-5 and off_r[2] == 0
	print("M5-LAGON %s  shortcut used %d (> 0), same answers" % ["PASS" if ok_on else "FAIL", on_r[2]])
	print("M5-LAGOFF %s  shortcut used %d (must be 0), same answers" % ["PASS" if ok_off else "FAIL", off_r[2]])
	print("M5_RESULT %s" % ("PASS" if ok_on and ok_off else "FAIL"))
	quit(0 if ok_on and ok_off else 1)
