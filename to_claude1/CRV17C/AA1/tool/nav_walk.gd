## AA1 nav_check walker (CRV17C AA1). Fiction: a video game.
## Runs the game's own desert pathfinder (fps/v66/desert/nav_desert.gd, find_path_cls) on a baked nav folder (env NAV_DIR: nav_<class>.bin
## from tools/desert/bake_nav.py) and walks every planned path cell by cell on that class's grid.
##   NAV_DIR=<dir> NAV_OUT=<file.json> godot --headless --path . --script res://tests/v70navcheck/nav_walk.gd
## Movers (bearing 0 = north = -z, clockwise; 16 bearings each):
##   foot (soldier grid), light vehicle (ghost grid), tank (wraith grid), Locust (locust grid), Beetle walker (scarab grid): ring edge r 2,000 m -> Anvil pad edge r 300 m
##   survival infantry (soldier): dropship landing ring r 350 m -> pad edge r 300 m.
##   survival Titan Beetle: it does NOT use the walk grids (fps/v67/survival/beetle_drive.gd steers straight at its target), so it is a straight line
##   from its spawn r 475 m to its standoff r 160 m, checked on the soldier grid: "blocked" = the line crosses a closed cell (a rock footprint or a
##   slope over 38 deg) it would walk into; the count is the obstacles crossed.
## Per walker: spawn closed (no open cell within 24 cells), refused (unreachable / no route), stuck (the planned path crosses a closed cell of its own
## class when walked at half-cell steps), path length / straight line. goal_snapped (info only): the goal cell was closed, so the game's planner
## ended at the nearest open cell of the same component, more than 2 cells away (the game does the same, nav_desert._nearest_open, 8 cells).
extends SceneTree

const NavDesert := preload("res://fps/v66/desert/nav_desert.gd")

class NavDir extends "res://fps/v66/desert/nav_desert.gd":
	var dir := ""
	func _read(name: String) -> CNav:
		var b := FileAccess.get_file_as_bytes(dir.path_join("nav_%s.bin" % name))
		if b.size() < 16 or b.slice(0, 7).get_string_from_ascii() != "DESNAV1":
			return null
		var hl := b.decode_u32(8)
		var hdr = JSON.parse_string(b.slice(12, 12 + hl).get_string_from_utf8())
		var c := CNav.new()
		c.name = name
		c.n = int(hdr["n"]); c.cell = float(hdr["cell"]); c.half = float(hdr["half"]); c.S = int(hdr["sector_cells"]); c.ns = int(hdr["sectors"])
		var nn := c.n * c.n
		var o := 12 + hl
		c.lab = b.slice(o, o + nn * 2); o += nn * 2
		c.cost = b.slice(o, o + nn); o += nn
		var nodes := int(hdr["nodes"]); var edges := int(hdr["edges"])
		c.nodes = b.slice(o, o + nodes * 4).to_int32_array(); o += nodes * 4
		c.nsec = b.slice(o, o + nodes * 4).to_int32_array(); o += nodes * 4
		c.offs = b.slice(o, o + (nodes + 1) * 4).to_int32_array(); o += (nodes + 1) * 4
		c.dst = b.slice(o, o + edges * 4).to_int32_array(); o += edges * 4
		c.wts = b.slice(o, o + edges * 4).to_int32_array()
		var tmp: Dictionary = {}
		for i in c.nodes.size():
			var sc: int = c.nsec[i]
			if not tmp.has(sc):
				tmp[sc] = []
			(tmp[sc] as Array).append(i)
		for sc in tmp:
			c.sec_nodes[sc] = PackedInt32Array(tmp[sc])
		return c

const MOVERS := [
	["foot", "soldier", 2000.0, 300.0],
	["light_vehicle", "ghost", 2000.0, 300.0],
	["tank", "wraith", 2000.0, 300.0],
	["locust", "locust", 2000.0, 300.0],
	["beetle_walker", "scarab", 2000.0, 300.0],
	["surv_infantry", "soldier", 350.0, 300.0],
]

func _p(b_deg: float, r: float) -> Vector3:
	var a := deg_to_rad(b_deg)
	return Vector3(r * sin(a), 0.0, -r * cos(a))

func _init() -> void:
	var nav := NavDir.new()
	nav.dir = OS.get_environment("NAV_DIR")
	var out_path := OS.get_environment("NAV_OUT")
	if not nav.build_all():
		print("NAVWALK: FAIL could not read the nav folder ", nav.dir)
		quit(2)
		return
	var rows := []
	var summ := {}
	var sc = nav.cls["soldier"]
	var sb := {"walkers": 16, "blocked": 0, "obstacles": 0}
	for k in 16:
		var a := _p(22.5 * k, 475.0); var g := _p(22.5 * k, 160.0)
		var runs := 0; var inrun := false; var first := Vector3.INF
		for t in range(316):
			var q := a.lerp(g, t / 315.0)
			var closed := not NavDesert.is_open(sc, NavDesert.cidx(sc, q.x, q.z))
			if closed and not inrun:
				runs += 1
				if first == Vector3.INF:
					first = q
			inrun = closed
		if runs > 0:
			sb.blocked += 1; sb.obstacles += runs
		rows.append({"mover": "surv_titan_beetle_straight", "class": "soldier", "bearing": 22.5 * k, "result": "blocked" if runs > 0 else "ok", "obstacles": runs,
			"first_hit": [snappedf(first.x, 0.1), snappedf(first.z, 0.1)] if runs > 0 else null, "len_m": 315.0})
	summ["surv_titan_beetle_straight"] = sb
	print("NAVWALK surv_titan_beetle_straight (no planner) walkers 16  blocked %d  obstacles crossed %d" % [sb.blocked, sb.obstacles])
	for mv in MOVERS:
		var who: String = mv[0]; var cn: String = mv[1]
		var c = nav.cls[cn]
		var s := {"walkers": 0, "spawn_closed": 0, "refused": 0, "stuck": 0, "goal_snapped": 0, "ratio": [], "len_m": 0.0}
		for k in 16:
			var b := 22.5 * k
			var goal_r: float = mv[3]
			if who == "beetle_walker" and OS.get_environment("NAV_BEETLE_GOAL_R") != "":   # diagnosis only: move the Beetle's goal off the pad edge
				goal_r = float(OS.get_environment("NAV_BEETLE_GOAL_R"))
			var a := _p(b, mv[2]); var g := _p(b, goal_r)
			s.walkers += 1
			var row := {"mover": who, "class": cn, "bearing": b}
			var ia: int = NavDesert._nearest_open(c, NavDesert.cidx(c, a.x, a.z), 24, -1)
			if ia < 0:
				s.spawn_closed += 1; row["result"] = "spawn_closed"; rows.append(row); continue
			var a2 := NavDesert.cpos(c, ia)
			var path := nav.find_path_cls(a2, g, cn)
			if path.is_empty():
				s.refused += 1; row["result"] = "refused: " + nav.last_reason; rows.append(row); continue
			var pts := PackedVector3Array([a2]); pts.append_array(path)
			var L := 0.0; var bad := 0; var first_bad := Vector3.INF
			for i in range(1, pts.size()):
				var p0 := pts[i - 1]; var p1 := pts[i]
				var d := Vector2(p1.x - p0.x, p1.z - p0.z).length(); L += d
				var n := maxi(1, int(ceil(d / (c.cell * 0.5))))
				for t in range(n + 1):
					var q := p0.lerp(p1, float(t) / n)
					if not NavDesert.is_open(c, NavDesert.cidx(c, q.x, q.z)):
						bad += 1
						if first_bad == Vector3.INF:
							first_bad = q
			var end := pts[pts.size() - 1]
			var miss := Vector2(end.x - g.x, end.z - g.z).length()
			var straight := Vector2(g.x - a2.x, g.z - a2.z).length()
			var stuck: bool = bad > 0
			if miss > c.cell * 2.0 + 0.01:
				s.goal_snapped += 1
			if stuck:
				s.stuck += 1
			s.ratio.append(L / maxf(straight, 1.0)); s.len_m += L
			row.merge({"result": "stuck" if stuck else "ok", "len_m": snappedf(L, 0.1), "straight_m": snappedf(straight, 0.1), "ratio": snappedf(L / maxf(straight, 1.0), 0.001),
				"closed_samples": bad, "first_closed": [snappedf(first_bad.x, 0.1), snappedf(first_bad.z, 0.1)] if bad > 0 else null, "end_miss_m": snappedf(miss, 0.1), "waypoints": path.size()})
			rows.append(row)
		var r: Array = s["ratio"]
		r.sort()
		s["ratio_median"] = snappedf(r[r.size() / 2], 0.001) if r.size() > 0 else -1.0
		s["ratio_max"] = snappedf(r[r.size() - 1], 0.001) if r.size() > 0 else -1.0
		s["len_m"] = snappedf(s.len_m, 0.1)
		s.erase("ratio")
		summ[who] = s
		print("NAVWALK %-18s %-7s walkers %d  spawn_closed %d  refused %d  stuck %d  goal_snapped %d  path/straight median %.3f max %.3f" % [who, cn, s.walkers, s.spawn_closed, s.refused, s.stuck, s.goal_snapped, s.ratio_median, s.ratio_max])
	var bad_total := 0
	for k in summ:
		bad_total += int(summ[k].get("spawn_closed", 0)) + int(summ[k].get("refused", 0)) + int(summ[k].get("stuck", 0)) + int(summ[k].get("blocked", 0))
	print("NAVWALK RESULT %s: %d of %d walkers unreachable or stuck" % ["PASS" if bad_total == 0 else "FAIL", bad_total, 16 * (MOVERS.size() + 1)])
	if out_path != "":
		var f := FileAccess.open(out_path, FileAccess.WRITE)
		f.store_string(JSON.stringify({"summary": summ, "walkers": rows, "stats": nav.stats}, " "))
	quit(0 if bad_total == 0 else 1)
