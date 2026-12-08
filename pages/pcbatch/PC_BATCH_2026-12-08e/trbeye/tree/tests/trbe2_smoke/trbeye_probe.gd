extends SceneTree
## TRBEYE V68 probe (Claude2 L0, 8 Dec 2026). Fiction: a video game. Test code only, headless, no scene.
## Calls aim_v58._eye_offset() on a stand-in Trebuchet (actor_id vulture, seat anchor at the E2 seat row y 5.45) in three arms, flipping the
## switches by env + loader.reset():
##   E2 on, trbeye_v68 on   -> eye y 5.45 + 0.45 + 0.45 = 6.35 (the approved camera point)
##   E2 on, trbeye_v68 off  -> 6.20 (as before the fix)
##   E2 off (T1)            -> 5.90 whatever trbeye_v68 says (T1 untouched)
##   godot --headless --path <tree> --script res://tests/trbe2_smoke/trbeye_probe.gd [-- --expect-on=6.35]
## Red: --expect-on=6.20 must FAIL.
## Lines: TRBEYE <arm> eye y ..., TRBEYE: PASS|FAIL
const F := preload("res://fps/v66/ffx02/loader.gd")
const SEAT_Y := 5.45


func _initialize() -> void:
	var expect_on := 6.35
	for a in OS.get_cmdline_user_args():
		if String(a).begins_with("--expect-on="):
			expect_on = float(String(a).get_slice("=", 1))
	var aim = load("res://fps/v58/aim_v58.gd").new()
	var src := GDScript.new()
	src.source_code = "extends Node3D\nvar actor_id := \"vulture\"\nvar kind := \"DROPSHIP\"\nvar seat_anchor: Node3D = null\n"
	src.reload()
	var v: Node3D = src.new()
	var seat := Node3D.new()
	seat.position = Vector3(0.0, SEAT_Y, 0.0)
	v.seat_anchor = seat
	var arms := [["e2_on_trbeye_on", "on", "on", expect_on], ["e2_on_trbeye_off", "on", "off", 6.20], ["t1_trbeye_on", "off", "on", 5.90], ["t1_trbeye_off", "off", "off", 5.90]]
	var ok := true
	for arm in arms:
		OS.set_environment("REACH_FFX02_TREBUCHET_E2_V66", arm[1])
		OS.set_environment("REACH_TRBEYE_V68", arm[2])
		F.reset()
		var off: Vector3 = aim._eye_offset(v)
		var good := absf(off.y - float(arm[3])) <= 0.005
		ok = ok and good
		print("TRBEYE %s: eye %s, y %.3f m (expect %.2f) %s" % [arm[0], str(off.snapped(Vector3.ONE * 0.001)), off.y, float(arm[3]), "ok" if good else "WRONG"])
	print("TRBEYE: %s" % ("PASS" if ok else "FAIL"))
	v.free()
	seat.free()
	aim.free()
	quit(0 if ok else 1)
