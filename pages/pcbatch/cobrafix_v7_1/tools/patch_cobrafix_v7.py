#!/usr/bin/env python3
"""COBRAFIX v7.1 (Claude1, 10 Dec 2026), on top of COBRAFIX v5 + v6: tests/cobralock/probe_cobra.gd
v7.1 = v7 re-anchored so it applies to the PC's v5 probe (sha a0031324c9c2 + v6) as well as the plain fold2 probe. It no longer replaces the
board block; it leaves v4/v5's lines (board_anchor, the BFB/SETL seat gate) where they are and:
 1. BOARD (required): `v.seats[0].boards[0]` -> `_driver_board()` (the seat whose role is driver). Right before `var ul0` (the E press), the
    body is walked to the driver's door: the board point, then 0.5 m steps out from the hull to 3 m, until the use-list top names "(driver)";
    bp is set to that point. No spot = COBRA-BOARD FAIL at once (no gunner-seat run). PC v6: 5.26 m off, "(gunner)" on top.
 2. AIM (optional, all-or-nothing): measure which way mouse +y turns the seat camera before the step search; a give-up prints pitch/aim/target.
 3. NOBACK (optional): a beam never found (INF) or a rail that never launched is a FAIL, not "PASS inf m".
Optional parts that find no anchor are SKIPPED with a WARN line; the file is written only if part 1 applies.
Usage: python patch_cobrafix_v7.py <source dir> [--check]. Idempotent. Apply v6 first. Fiction: a video game.
"""
import sys, re, pathlib
src = pathlib.Path(sys.argv[1]); check = "--check" in sys.argv
p = src / "tests/cobralock/probe_cobra.gd"
s = p.read_text(encoding="utf-8")
nl = "\r\n" if "\r\n" in s else "\n"
s = s.replace("\r\n", "\n")
if "COBRAFIX v7" in s:
    print("COBRAFIX-V7: already applied"); sys.exit(0)
if "COBRAFIX v6" not in s:
    print("COBRAFIX-V7: FAIL apply patch_cobrafix_v6.py first"); sys.exit(2)

def once(pat, text):
    m = list(re.finditer(pat, text, re.M))
    return m[0] if len(m) == 1 else None

# 1 BOARD (required)
m_seat = once(r"v\.seats\[0\]\.boards\[0\]", s)
m_ul0 = once(r"^(\t+)var ul0\b.*$", s)
m_ul = once(r"^\t+var UL\b", s)
if not (m_seat and m_ul0 and m_ul) or m_ul.start() > m_ul0.start():
    print("COBRAFIX-V7: FAIL board anchors (seats[0].boards[0] %s, var UL %s, var ul0 %s)" % (bool(m_seat), bool(m_ul), bool(m_ul0))); sys.exit(2)
ind = m_ul0.group(1)
walk = (ind + "var bp7: Vector3 = await _to_driver_door(UL)   # COBRAFIX v7: stand where the use-list's top line is the driver's seat\n"
        + ind + "if bp7 == Vector3.INF:\n" + ind + "\tquit(1)\n" + ind + "\treturn\n"
        + ind + "bp = bp7\n")
out = s[:m_ul0.start()] + walk + s[m_ul0.start():]
out = out.replace("v.seats[0].boards[0]", "_driver_board()   # COBRAFIX v7: the driver's seat, not seats[0]", 1) if False else re.sub(r"v\.seats\[0\]\.boards\[0\]", "_driver_board()", out, count=1)
if not re.search(r"^\t+var bp\b", out, re.M):
    print("COBRAFIX-V7: FAIL no 'var bp' in the board block"); sys.exit(2)
done = ["board"]

# 2 AIM (optional)
a1 = "\tvar step := 4.0\n\tvar last := 0\n\tfor i in 90:\n"
a2 = "\t\tRI.look(Vector2(0.0, step * sgn))\n"
a3 = '\tprint("COBRA seat aim gave up at %.0f m (wanted %.0f)" % ['
if out.count(a1) == 1 and out.count(a2) == 1 and out.count(a3) == 1:
    out = out.replace(a1, '''\tvar step := 4.0
\tvar last := 0
\tvar pc0: float = root.get_viewport().get_camera_3d().global_rotation.x   # COBRAFIX v7: which way does mouse +y turn this seat's camera?
\tRI.look(Vector2(0.0, 4.0))
\tawait RI.frames(self, 3)
\tvar pc1: float = root.get_viewport().get_camera_3d().global_rotation.x
\tRI.look(Vector2(0.0, -4.0))
\tawait RI.frames(self, 3)
\tvar inv := -1 if pc1 > pc0 + 0.0005 else 1   # +1: mouse +y looks down (the old way, also kept at a pitch limit); -1: it looks up
\tprint("COBRA seat aim (COBRAFIX v7) mouse +y turns the camera %+.4f rad: %s" % [pc1 - pc0, "down" if inv == 1 else "UP (inverted)"])
\tfor i in 90:
''')
    out = out.replace(a2, "\t\tRI.look(Vector2(0.0, step * sgn * inv))   # COBRAFIX v7: * inv\n")
    out = out.replace(a3, '\tprint("COBRA seat aim (COBRAFIX v7) camera pitch %.2f rad, aim_point %s, target %s" % [root.get_viewport().get_camera_3d().global_rotation.x, str(v.aim_point.round()), str(target.round())])\n' + a3)
    done.append("aim")
else:
    print("COBRAFIX-V7: WARN aim anchors not found (%d %d %d): aim part SKIPPED" % (out.count(a1), out.count(a2), out.count(a3)))

# 3 NOBACK (optional)
n1 = '_check("COBRA-NOBACK", back > -0.01, '
if out.count(n1) == 1 and re.search(r"^\t+var launched\b", out, re.M):
    out = out.replace(n1, '_check("COBRA-NOBACK", launched and back != INF and back > -0.01, "COBRAFIX v7: launched %s, beam %s; " % [str(launched), "found" if back != INF else "NOT FOUND"] + ')
    done.append("noback")
else:
    print("COBRAFIX-V7: WARN NOBACK anchor not found: NOBACK part SKIPPED")

helper = '''

## COBRAFIX v7: the driver seat's first board point (body metres); seats[0] can be the gunner's.
func _driver_board() -> Vector3:
	for s in v.seats:
		if String(s.role) == "driver":
			return s.boards[0]
	return v.seats[0].boards[0]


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
    print("COBRAFIX-V7: check OK (%s)" % ", ".join(done)); sys.exit(0)
out = out.rstrip("\n") + helper
p.write_text(out.replace("\n", nl), encoding="utf-8")
print("COBRAFIX-V7: applied (%s)" % ", ".join(done))
