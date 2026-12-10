#!/usr/bin/env python3
"""COBRAFIX v7 (Claude1, 10 Dec 2026), on top of v6: tests/cobralock/probe_cobra.gd
1. BOARD: the probe walks to the DRIVER seat's board point (seat picked by role, not seats[0]) and only presses E once the use-list top names
   "(driver)" and the body stands within reach. It tries the board point, then spots stepped outward from the hull (0.5 m steps to 3 m), so a body
   pushed off the hull's collision (BADGER_R10 on the PC: 5.26 m off, gunner on top) is put where the driver's door wins. Each try prints a COBRA board try line.
   If no spot gives "(driver)", COBRA-BOARD FAILs at once naming the best spot (no gunner-seat run that turns every later row red).
2. NOBACK: a beam that was never found (INF) is a FAIL ("no beam found"), not a PASS; it also needs the rail to have launched.
3. Aim: the search measured which way mouse +y turns the seat camera (it looks UP in the Cobra seat; the old loop drove the cross into the
   sky against the pitch limit). A give-up prints the camera pitch, aim point and target.
Usage: python patch_cobrafix_v7.py <source dir> [--check]. Idempotent. Apply v6 first. Fiction: a video game.
"""
import sys, pathlib
src = pathlib.Path(sys.argv[1]); check = "--check" in sys.argv
p = src / "tests/cobralock/probe_cobra.gd"
s = p.read_text(encoding="utf-8")
if "COBRAFIX v7" in s:
    print("COBRAFIX-V7: already applied"); sys.exit(0)
if "COBRAFIX v6" not in s:
    print("COBRAFIX-V7: FAIL apply patch_cobrafix_v6.py first"); sys.exit(2)
edits = []
# 1 BOARD
edits.append(('''	var ba = v.seats[0].boards[0]
	var bp: Vector3 = v.to_global(ba)
	game.player.global_position = Vector3(bp.x, Terrain.height_at(bp.x, bp.z) + 1.0, bp.z)
	game.player.velocity = Vector3.ZERO
	game.player.reset_physics_interpolation()
	await RI.frames(self, 20)
	var UL = load("res://fps/v59/seatdoor/use_list.gd")
''', '''	var UL = load("res://fps/v59/seatdoor/use_list.gd")
	var bp := await _to_driver_door(UL)   # COBRAFIX v7: stand where the use-list's top line is the driver's seat
	if bp == Vector3.INF:
		quit(1)
		return
'''))
# 2 NOBACK
edits.append(('''	_check("COBRA-NOBACK", back > -0.01, ''', '''	_check("COBRA-NOBACK", launched and back != INF and back > -0.01, "COBRAFIX v7: launched %s, beam %s; " % [str(launched), "found" if back != INF else "NOT FOUND"] + '''))
# 3 aim: the old loop assumed mouse +y looks down. In the Cobra's seat it looks UP (cloud: camera pitch pinned at +0.29 rad, cross in the sky,
#   aim_point y 215-471, gave up at 561 m for 220 and 1423 m for 800; the PC's 582 m for 220 is the same). Measure the camera's response once, then step the right way.
edits.append(('''	var step := 4.0
	var last := 0
	for i in 90:
''', '''	var step := 4.0
	var last := 0
	var pc0: float = root.get_viewport().get_camera_3d().global_rotation.x   # COBRAFIX v7: which way does mouse +y turn this seat's camera?
	RI.look(Vector2(0.0, 4.0))
	await RI.frames(self, 3)
	var pc1: float = root.get_viewport().get_camera_3d().global_rotation.x
	RI.look(Vector2(0.0, -4.0))
	await RI.frames(self, 3)
	var inv := -1 if pc1 > pc0 + 0.0005 else 1   # (no response at a pitch limit = keep the old way) +1: mouse +y looks down (the old assumption); -1: it looks up
	print("COBRA seat aim (COBRAFIX v7) mouse +y turns the camera %+.4f rad: %s" % [pc1 - pc0, "down" if inv == 1 else "UP (inverted)"])
	for i in 90:
'''))
edits.append(('''		RI.look(Vector2(0.0, step * sgn))
''', '''		RI.look(Vector2(0.0, step * sgn * inv))   # COBRAFIX v7: * inv
'''))
edits.append(('''	print("COBRA seat aim gave up at %.0f m (wanted %.0f)" % [''', '''	print("COBRA seat aim (COBRAFIX v7) camera pitch %.2f rad, aim_point %s, target %s" % [root.get_viewport().get_camera_3d().global_rotation.x, str(v.aim_point.round()), str(target.round())])
	print("COBRA seat aim gave up at %.0f m (wanted %.0f)" % ['''))
for old, new in edits:
    if s.count(old) != 1:
        print("COBRAFIX-V7: FAIL anchor not found once (%d): %s" % (s.count(old), old.strip().splitlines()[0][:80])); sys.exit(2)
helper = '''

## COBRAFIX v7: put the body at the DRIVER seat's board point, or stepped out from the hull, until the use-list's top line boards the driver.
## Returns the board point used, or Vector3.INF after a COBRA-BOARD FAIL.
func _to_driver_door(UL) -> Vector3:
	var ds = null
	for s in v.seats:
		if String(s.role) == "driver":
			ds = s
			break
	if ds == null:
		_check("COBRA-BOARD", false, "COBRAFIX v7: no driver seat in %s" % str(v.seats.map(func(s): return s.role)))
		return Vector3.INF
	var best := ""
	for b in ds.boards:
		var bp: Vector3 = v.to_global(b)
		var out: Vector3 = bp - v.global_position
		out.y = 0.0
		out = out.normalized() if out.length() > 0.01 else Vector3.RIGHT
		for k in 7:
			var at: Vector3 = bp + out * (0.5 * k)
			game.player.global_position = Vector3(at.x, Terrain.height_at(at.x, at.z) + 1.0, at.z)
			game.player.velocity = Vector3.ZERO
			game.player.reset_physics_interpolation()
			await RI.frames(self, 20)
			var top = UL.top(game, true)
			var txt := String(top.get("prompt", str(top))) if top is Dictionary else str(top)
			var d: float = game.player.global_position.distance_to(bp)
			print("COBRA board try %d: out %.1f m, body %.2f m from the driver point, top '%s'" % [k, 0.5 * k, d, txt.left(80)])
			if txt.contains("(driver)"):
				return bp
			if best == "":
				best = "out %.1f m: %.2f m off, top '%s'" % [0.5 * k, d, txt.left(60)]
	_check("COBRA-BOARD", false, "COBRAFIX v7: no spot by the driver's door gives a driver top line (first try %s)" % best)
	return Vector3.INF
'''
if check:
    print("COBRAFIX-V7: check OK (all anchors found)"); sys.exit(0)
for old, new in edits:
    s = s.replace(old, new)
p.write_text(s.rstrip("\n") + helper, encoding="utf-8")
print("COBRAFIX-V7: applied")
