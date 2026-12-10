#!/usr/bin/env python3
"""COBRAFIX v7.4 (Claude1, 10 Dec 2026), on top of COBRAFIX v5 + v6: tests/cobralock/probe_cobra.gd
v7.1 = v7 re-anchored so it applies to the PC's v5 probe (sha a0031324c9c2 + v6) as well as the plain fold2 probe. It no longer replaces the
board block; it leaves v4/v5's lines (board_anchor, the BFB/SETL seat gate) where they are and:
 1. BOARD (required): `v.seats[0].boards[0]` -> `_driver_board()` (the seat whose role is driver). Right before `var ul0` (the E press), the
    body is walked to the driver's door: the board point, then 0.5 m steps out from the hull to 3 m, until the use-list top names "(driver)";
    bp is set to that point. No spot = COBRA-BOARD FAIL at once (no gunner-seat run). PC v6: 5.26 m off, "(gunner)" on top.
 2. AIM (optional, all-or-nothing): measure which way mouse +y turns the seat camera before the step search; a give-up prints pitch/aim/target.
 4. RAIL target (optional, v7.2): the seat RAIL shot no longer aims at a fixed 800 m (behind a dune crest from the Cobra's spot: the cross fell on
    the near dune or the sky). It aims at the farthest sand the seat camera can see along the nose: 800 m down to 250 m in 20 m steps, a world-layer
    ray from the camera to the sand point (0.5 m up) that is clear or stops within 15 m of it. Prints COBRA rail target.
 5. RAIL line (v7.4): a heading also needs the railgun round's own line clear (mask 1|4|8|32, 3 rays): on the PC the v7.2 pick (540 m at +105 deg)
    sent the round into the next parked vehicle in the motor pool row (landed 17 m out, flight 0.01 s). Not a game bug: the shell ray leaves out its own hull.
 6. RAIL report (v7.4): a short landing prints what the round's first 40 m meets (collider, parent, layer, distance).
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
m_seat = once(r"^\t+var ba\b[^\n]*v\.seats\[0\]\.boards\[0\]", s)   # v7.3: v4's debug print also names seats[0].boards[0]
m_ul0 = once(r"^(\t+)var ul0\b.*$", s)
m_ul = once(r"^\t+var UL\b", s)
if not (m_seat and m_ul0 and m_ul) or m_ul.start() > m_ul0.start():
    print("COBRAFIX-V7: FAIL board anchors (seats[0].boards[0] %s, var UL %s, var ul0 %s)" % (bool(m_seat), bool(m_ul), bool(m_ul0))); sys.exit(2)
ind = m_ul0.group(1)
walk = (ind + "var bp7: Vector3 = await _to_driver_door(UL)   # COBRAFIX v7: stand where the use-list's top line is the driver's seat\n"
        + ind + "if bp7 == Vector3.INF:\n" + ind + "\tquit(1)\n" + ind + "\treturn\n"
        + ind + "bp = bp7\n")
out = s[:m_ul0.start()] + walk + s[m_ul0.start():]
out = out.replace("v.seats[0].boards[0]", "_driver_board()   # COBRAFIX v7: the driver's seat, not seats[0]", 1) if False else re.sub(r"^(\t+var ba\b[^\n]*)v\.seats\[0\]\.boards\[0\]", r"\1_driver_board()", out, count=1, flags=re.M)
if not re.search(r"^\t+var bp\b", out, re.M):
    print("COBRAFIX-V7: FAIL no 'var bp' in the board block"); sys.exit(2)
done = ["board"]

# 2 AIM (optional, v7.2): the whole _aim_seat body is replaced by a closed loop on where the cross actually lands (bearing AND distance), with
#   settle frames after each move. v6/v7 cloud logs: the old yaw loop (camera forward vs nose, 3 frames per move) left the cross 30-120 deg off the
#   line (aim_point x -375..713 for a target on x 6), so 'distance within 15%' passed or failed by luck, and the 800 m pitch search drove into the sky.
m_aim = re.search(r"^func _aim_seat\(dist: float\) -> void:\n(?:(?:\t.*|)\n)*?(?=\n*^(?:func |##|static func |var |const ))", out, re.M)
if m_aim:
    body = '''func _aim_seat(dist: float) -> void:   # COBRAFIX v7.2: closed loop on the cross (bearing + distance)
	if view != "seat":
		return
	var tgt_dir := Vector3(target.x - v.global_position.x, 0.0, target.z - v.global_position.z).normalized()
	var step := 4.0
	var last := 0
	var ok_n := 0
	var d := 0.0
	var ang := 0.0
	for i in 120:
		await RI.frames(self, 6)   # let the seat camera and the cross settle
		var ap: Vector3 = v.aim_point
		var flat := Vector3(ap.x - v.global_position.x, 0.0, ap.z - v.global_position.z)
		d = flat.length() if ap != Vector3.ZERO else 99999.0
		ang = flat.normalized().signed_angle_to(tgt_dir, Vector3.UP) if flat.length() > 1.0 else 0.0
		if absf(ang) > 0.03:   # bearing first (the old loop's sign: look x = -angle)
			RI.look(Vector2(clampf(-ang * 60.0, -40.0, 40.0), 0.0))
			ok_n = 0
			continue
		if absf(d - dist) < dist * 0.15:
			ok_n += 1
			if ok_n >= 2:
				print("COBRA seat aim %.0f m (wanted %.0f), %.3f rad off the line, after %d moves" % [d, dist, ang, i])
				return
			continue
		ok_n = 0
		var sgn := 1 if d > dist else -1   # mouse +y looks down (measured in v7: -0.06..-0.11 rad per 4 units)
		if last != 0 and sgn != last:
			step = maxf(step * 0.5, 0.25)
		last = sgn
		RI.look(Vector2(0.0, step * sgn))
	print("COBRA seat aim (COBRAFIX v7.2) camera pitch %.2f rad, aim_point %s, target %s, off the line %.3f rad" % [root.get_viewport().get_camera_3d().global_rotation.x, str(v.aim_point.round()), str(target.round()), ang])
	print("COBRA seat aim gave up at %.0f m (wanted %.0f)" % [d, dist])
'''
    out = out[:m_aim.start()] + body + out[m_aim.end():]
    done.append("aim")
else:
    print("COBRAFIX-V7: WARN _aim_seat not found: aim part SKIPPED")

# 3 NOBACK (optional)
n1 = '_check("COBRA-NOBACK", back > -0.01, '
if out.count(n1) == 1 and re.search(r"^\t+var launched\b", out, re.M):
    out = out.replace(n1, '_check("COBRA-NOBACK", launched and back != INF and back > -0.01, "COBRAFIX v7: launched %s, beam %s; " % [str(launched), "found" if back != INF else "NOT FOUND"] + ')
    done.append("noback")
else:
    print("COBRAFIX-V7: WARN NOBACK anchor not found: NOBACK part SKIPPED")

# 4 RAIL target (optional, v7.2)
r1 = "\t_set_target(800.0)\n\tawait _aim_seat(800.0)\n"
if out.count(r1) == 1:
    out = out.replace(r1, "\tvar rail_d: float = _far_sand(800.0, 420.0)   # COBRAFIX v7.2: the farthest sand the seat can see\n\t_set_target(rail_d)\n\tawait _aim_seat(rail_d)\n")
    done.append("railtarget")
else:
    print("COBRAFIX-V7: WARN RAIL target anchor not found (%d): rail target part SKIPPED" % out.count(r1))

# 6 RAIL short-landing report (optional, v7.4): name what the round hit when it lands short
l1 = "\tvar land: Vector3 = v.last_blast\n"
if out.count(l1) == 1:
    out = out.replace(l1, l1 + "\t_rail_hit_report(land)   # COBRAFIX v7.4\n")
    done.append("railreport")
else:
    print("COBRAFIX-V7: WARN RAIL report anchor not found: report part SKIPPED")

helper = '''

## COBRAFIX v7.2: RAIL needs the round to land > 400 m out, so the target must be sand the seat camera can SEE past 400 m (and inside guns.range).
## Parked at (6, 47, 150) the nose looks into a ridge ~145 m ahead (crest 45.6 m at z 290-300) and the ground past ~700 m has no collision, so
## 800 m along the nose can never be hit (the cross ray ends in the air: the 559-583 m give-ups). Search: headings from the nose outward (15 deg steps,
## both sides), and on each, distances from min(max_d, 0.9 x guns.range) down to min_d in 20 m steps; the first point where a world-layer ray from
## the camera hits the sand within 15 m of it wins. fwd turns to that heading (the turret traverses all round); the target distance is returned.
## None: the nose and min_d, with a line saying so (RAIL will FAIL on its own reach rule, which is the honest answer).
func _far_sand(max_d: float, min_d: float) -> float:
	var cam3: Camera3D = root.get_viewport().get_camera_3d()
	var space = v.get_world_3d().direct_space_state
	var rng: float = float((v.get("guns") as Dictionary).get("range", max_d)) if v.get("guns") is Dictionary else max_d
	var top := minf(max_d, floorf(rng * 0.9 / 20.0) * 20.0)
	var nose := fwd
	for hk in 25:
		var yaw: float = deg_to_rad(15.0) * float((hk + 1) / 2) * (1.0 if hk % 2 == 1 else -1.0)
		var dir: Vector3 = nose.rotated(Vector3.UP, yaw)
		var d := top
		while d >= min_d:
			var t: Vector3 = v.global_position + dir * d
			t.y = Terrain.height_at(t.x, t.z) + 0.5
			var q := PhysicsRayQueryParameters3D.create(cam3.global_position, t + (t - cam3.global_position).normalized() * 2.0 - Vector3.UP * 1.0, 1, [v.get_rid()])
			var h = space.intersect_ray(q)
			if not h.is_empty() and (h.position as Vector3).distance_to(t) < 15.0 and _gun_line_clear(dir, t, d):   # the camera sees the sand there, and (v7.4) the round's own line is clear
				fwd = dir
				print("COBRA rail target %.0f m at %+.0f deg from the nose (COBRAFIX v7.2: the farthest sand the seat sees; guns.range %.0f m)" % [d, rad_to_deg(yaw), rng])
				return d
			d -= 20.0
	print("COBRA rail target %.0f m on the nose (COBRAFIX v7.2: no heading shows sand from %.0f to %.0f m)" % [min_d, top, min_d])
	return min_d


## COBRAFIX v7.4: the railgun round's own line must be clear too. The shell ray (vehicle_v58._ray) hits the world, vehicles, targets and shot
## layers (1|4|8|32) and leaves out only its own body, so on the PC (v7.2: 540 m at +105 deg) the round left the siege muzzle and met the next
## parked vehicle in the motor pool row 18 m along (landed 17 m out, 0.01 s). Three rays (the bore height, 1.5 m either side) from the hull to
## the target on that mask; any hit short of the target by more than 15 m rejects the heading (and prints what blocked it, once per heading).
func _gun_line_clear(dir: Vector3, t: Vector3, d: float) -> bool:
	var space = v.get_world_3d().direct_space_state
	var sm = CL.st(v).get("siege") if CL.st(v) is Dictionary else null
	var h0: float = ((sm as Node3D).global_position.y - v.global_position.y) if sm != null and is_instance_valid(sm) else 2.4
	var side: Vector3 = dir.cross(Vector3.UP).normalized()
	for o in [0.0, -1.5, 1.5]:
		var a: Vector3 = v.global_position + Vector3.UP * h0 + side * o + dir * 3.0
		var b: Vector3 = t + side * o
		var q := PhysicsRayQueryParameters3D.create(a, b, 1 | 4 | 8 | 32, [v.get_rid()])
		var h = space.intersect_ray(q)
		if not h.is_empty() and (h.position as Vector3).distance_to(t) > 15.0:
			print("COBRA rail heading %+.0f deg, %.0f m: the round's line is blocked %.0f m out by %s" % [rad_to_deg(fwd.signed_angle_to(dir, Vector3.UP)), d, a.distance_to(h.position), str(h.get("collider"))])
			return false
	return true

## COBRAFIX v7.4: when the rail round lands under 400 m out, re-cast its first 40 m on the shell's own mask and name what is there (collider,
## its parent, layer, distance from the muzzle), so a short landing says whether it met the hull, a rider, a parked vehicle or the ground.
func _rail_hit_report(land: Vector3) -> void:
	var path = v.get("last_shell_path")
	var v0 = v.get("last_shell_v0")
	if not (path is Array) or (path as Array).is_empty() or not (v0 is Vector3):
		print("COBRA rail report: no shell path")
		return
	var a: Vector3 = (path as Array)[0]
	var reach: float = Vector2(land.x - v.global_position.x, land.z - v.global_position.z).length()
	var q := PhysicsRayQueryParameters3D.create(a, a + (v0 as Vector3).normalized() * 40.0, 1 | 4 | 8 | 32, [v.get_rid()])
	var h = v.get_world_3d().direct_space_state.intersect_ray(q)
	var what := "nothing in the first 40 m"
	if not h.is_empty():
		var c = h.get("collider")
		what = "%s (parent %s, layer %s) %.1f m from the muzzle" % [str(c), str((c as Node).get_parent().name) if c is Node and (c as Node).get_parent() != null else "-", str(c.get("collision_layer")) if c != null else "-", a.distance_to(h.position)]
	var riders := []
	for s in v.seats:
		riders.append("%s=%s" % [s.role, "player" if (s.role == "driver" and game.possession.seat == v) else "?"])
	print("COBRA rail report: landed %.0f m out at %s, muzzle %s, dir %s, first hit %s, crew %s" % [reach, str(land.round()), str(a.round()), str((v0 as Vector3).normalized()), what, str(v.get("crew_v58") != null)])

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
