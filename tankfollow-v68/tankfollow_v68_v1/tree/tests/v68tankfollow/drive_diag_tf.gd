## TANKFOLLOW_V68 diag copy of tests/v68ridgefix/drive_up_rf.gd (needs ridgefix_v68 applied): every 5 s one DIAG line per Scorpion (path, waypoint, order, cmd), TFSTATS at the end. Same gauges as drive_up_rf. Fiction: a video game.
## RIDGEFIX_V68 copy: drives the NEW Spire-side roads (features.rim.ridgefix_v68.roads). Red = REACH_RIDGEFIX_V68=off (no road: RIMRP-TOP FAIL).
## V67S4b DESERTRIM drive-up gauge (lane RIM; ported from x_desert_rim tests/v66desert/rim_drives.gd mode ramps, 28-29 Nov). Fiction: a video game.
##   ProjectReach.exe --main-pack rim.pck --headless --fixed-fps 60 --script res://tests/v67s4_rim/drive_up.gd -- [--secs=420] [--rows=warthog_lrv,scorpion]
## On each of the 3 ledge roads at once (features.rim.plateaus[].ramp_path from data/v67/desertrim/desert_map.json), a Warthog (warthog_lrv) and a
## Scorpion 40 m behind start 30 m out past the road's foot and are ordered up the road to the plateau centre by the game's own AI drivers
## (crew_v58: a UNSC Marine in the driver's seat, CrewV58.go_to waypoints along ramp_path, the vehicles' own movers and the loaded walk grids).
##   RIMRP-REACH  every vehicle ends within 40 m of its plateau centre
##   RIMRP-TOP    ... and on the top: its height at the end >= 150 m (the floor is ~45 m; V67S3's ground there is 37-66 m)
##   RIMRP-GROUND every 0.5 s each vehicle is within 4 m of the ground under it and upright (basis.y.y >= 0.5)
## Red control: REACH_DESERTRIM_V67=off (V67S3's ground: no road, no top): RIMRP-TOP must FAIL.
## Path log (Rule 11): lanes/RIM/logs/drive_up_<on|off>.jsonl, one line per vehicle per second {t, id, x, z, y, floor}.
extends SceneTree

const Host := preload("res://fps/v66/desert/desert_host.gd")
const Dir := preload("res://fps/merge02/director.gd")
const Cfg := preload("res://fps/merge02/cfg.gd")
const Terrain := preload("res://sim/v66/desert/terrain.gd")
const Rim := preload("res://sim/v67/desertrim/rim.gd")
const CrewV58 := preload("res://fps/v58/crew_v58.gd")
const Build := preload("res://fps/v67/desertrim/rim_build.gd")

var secs := 420.0
var rows: Array = ["warthog_lrv", "scorpion"]
var host: Node3D
var d: Node3D


func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		var s := String(a)
		if s.begins_with("--secs="): secs = float(s.substr(7))
		elif s.begins_with("--rows="): rows = Array(s.substr(7).split(","))
	for k in ["REACH_DESNAV_V66", "REACH_DESWALK_V66", "REACH_VEH_U_V65"]:
		if OS.get_environment(k) == "":
			OS.set_environment(k, "on")
	Cfg.override_doc = {"seed": 1}
	Dir.autospawn = false
	create_timer(maxf(900.0, secs * 3.0)).timeout.connect(func():
		print("RIMRP-REACH: FAIL (WATCHDOG)")
		quit(3))
	_run.call_deferred()


func _run() -> void:
	var f0 := FileAccess.open("res://data/v68/ridgefix/desert_map.json", FileAccess.READ)
	var rim: Dictionary = (JSON.parse_string(f0.get_as_text()) as Dictionary)["features"]["rim"]
	print("RIMDRIVE desertrim_v67 = %s" % str(Rim.on()))
	host = Host.new()
	root.add_child(host)
	d = Dir.new()
	host.add_child(d)
	d.setup(host)
	for i in 3:
		await physics_frame
	d.ensure_nav()
	Build.attach(host)   # the one builder (nothing when off)
	var m = CrewV58.of(d)
	if m == null:
		print("RIMRP-REACH: FAIL (no crew manager)")
		quit(1)
		return
	var movers := []   # [id, node, goals, top]
	var cen := {}
	for q in rim["plateaus"]:
		cen[q["id"]] = q
	var plist: Array = []
	for rd in (rim.get("ridgefix_v68", {}) as Dictionary).get("roads", []):
		var pid := String(rd["id"]).split("_")[1]
		plist.append({"id": String(rd["id"]), "ramp_path": rd["road_path"], "x": cen[pid]["x"], "z": cen[pid]["z"]})
	print("RFDRIVE roads %d ridgefix_v68 = %s" % [plist.size(), str(Rim.ridgefix_on())])
	for p in plist:
		var rp: Array = p["ramp_path"]
		var n_ := rp.size()
		var foot := Vector3(float(rp[n_ - 1][0]), 0, float(rp[n_ - 1][1]))
		var prev := Vector3(float(rp[n_ - 3][0]), 0, float(rp[n_ - 3][1]))
		var out_dir := (foot - prev).normalized()
		var goals: Array = []
		var k := n_ - 4
		while k > 0:
			goals.append(Vector3(float(rp[k][0]), 0, float(rp[k][1])))
			k -= 4
		goals.append(Vector3(float(rp[0][0]), 0, float(rp[0][1])))
		# RIDGEFIX: the goal is the road head on the ridge top (the P2 head sits on the ridge's east lobe, not P2's own disc)
		for j in rows.size():
			var at := foot + out_dir * (30.0 + 40.0 * float(j))
			at = d.nav.nearest_free_cls(at, "wraith")
			var v = host.spawn_vehicle(String(rows[j]), at, atan2(-out_dir.x, -out_dir.z))
			if v == null:
				print("RIMDRIVE: no %s row (vehicle not available)" % rows[j])
				continue
			movers.append(["%s_%s" % [rows[j], p["id"]], v, goals])
	m.active = true
	var made := 0
	for mv in movers:
		var v: Node3D = mv[1]
		var c = m._new_crew(v, String(mv[0]), "unsc", ["driver"])
		var si: Dictionary = m.seat_info(v, "driver")
		if si.is_empty():
			print("RIMDRIVE: %s has no driver seat" % mv[0])
			continue
		var bp: Vector3 = v.to_global(si.board)
		var out: Vector3 = bp - v.global_position
		out.y = 0.0
		out = out.normalized() if out.length() > 0.1 else Vector3.RIGHT
		var pos: Vector3 = d.nav.nearest_free(bp + out * 3.0)
		var sd: Node = d.spawn("unsc_marine", "assault_rifle", Vector3(pos.x, Terrain.height_at(pos.x, pos.z) + 0.05, pos.z), atan2(out.x, out.z), "crew_" + String(mv[0]), true)
		if sd == null:
			continue
		sd.brain.post = Vector3(pos.x, 0.0, pos.z)
		m._assign(c, sd, "driver")
		made += 1
	print("RIMDRIVE movers %d, crews made %d" % [movers.size(), made])
	var logp := "user://rf_drive_up_%s.jsonl" % ("on" if Rim.on() else "off")
	var f := FileAccess.open(logp, FileAccess.WRITE)
	var ordered := {}
	var vg_n := 0
	var vg_bad := 0
	var vg_worst := 0.0
	for i in int(secs * 60.0):
		await physics_frame
		for mv in movers:
			if ordered.has(mv[0]):
				continue
			var v: Node3D = mv[1]
			if is_instance_valid(v) and CrewV58.crewed(v) and v.get("crew_v58") != null:
				ordered[mv[0]] = CrewV58.go_to(v, mv[2])
		if i % 30 == 29:
			for mv in movers:
				var n: Node3D = mv[1]
				if not is_instance_valid(n):
					continue
				var p := n.global_position
				var fl := Terrain.floor_at(p.x, p.z, p.y)
				vg_n += 1
				vg_worst = maxf(vg_worst, absf(p.y - fl))
				if absf(p.y - fl) > 4.0 or n.global_transform.basis.y.y < 0.5:
					vg_bad += 1
				if i % 60 == 59 and f != null:
					f.store_line(JSON.stringify({"t": snappedf(i / 60.0, 0.01), "id": mv[0], "x": snappedf(p.x, 0.01), "z": snappedf(p.z, 0.01), "y": snappedf(p.y, 0.01), "floor": snappedf(fl, 0.01)}))
		if i % 300 == 150:
			for c in m.crews:
				if not String(c.vid).begins_with("scorpion"):
					continue
				var vv: Node3D = c.veh
				var pp: PackedVector3Array = c.path
				var od: Array = c.get("orders", [])
				var o0 = od[0] if not od.is_empty() else Vector3.INF
				var wp = pp[mini(int(c.path_i), pp.size() - 1)] if not pp.is_empty() else Vector3.INF
				var fw: Vector3 = -vv.global_basis.z
				print("DIAG t %.0f %s pos (%.1f,%.1f,%.1f) yaw %.2f spd %.1f | path %d at %d wp %s dwp %.1f | goal %s dgoal %.1f | orders left %d done %d o0 %s do0 %.1f | rev %s cmd %s reason %s" % [i / 60.0, c.vid, vv.global_position.x, vv.global_position.y, vv.global_position.z, atan2(fw.x, fw.z), (vv as RigidBody3D).linear_velocity.length(), pp.size(), int(c.path_i), str(wp), Vector2(wp.x - vv.global_position.x, wp.z - vv.global_position.z).length() if wp != Vector3.INF else -1.0, str(c.goal), Vector2((c.goal as Vector3).x - vv.global_position.x, (c.goal as Vector3).z - vv.global_position.z).length() if c.goal != Vector3.INF else -1.0, od.size(), int(c.get("orders_done", 0)), str(o0), Vector2(o0.x - vv.global_position.x, o0.z - vv.global_position.z).length() if o0 != Vector3.INF else -1.0, str(d.clock < float(c.rev_until)), str(c.cmd), d.nav.last_reason])
		if i % 3600 == 1800:
			for c in m.crews:
				print("  t %.0f %s: path %d at %d, speed %.1f, y %.1f" % [i / 60.0, c.vid, (c.path as PackedVector3Array).size(), int(c.path_i), (c.veh as RigidBody3D).linear_velocity.length() if c.veh is RigidBody3D else -1.0, (c.veh as Node3D).global_position.y])
	if f != null:
		f.close()
	var far_bad := 0
	var low_bad := 0
	for mv in movers:
		var n: Node3D = mv[1]
		var g: Vector3 = (mv[2] as Array).back()
		var dist := 1e9
		var y := -1e9
		if is_instance_valid(n):
			dist = Vector2(n.global_position.x - g.x, n.global_position.z - g.z).length()
			y = n.global_position.y
		print("  %s: %.1f m from the road head on the top, at height %.1f m" % [mv[0], dist, y])
		if dist > 40.0:
			far_bad += 1
		if y < 150.0:
			low_bad += 1
	var want := plist.size() * rows.size()
	print("RIMRP-REACH: %s (%d of %d vehicles not within 40 m of their plateau centre; want %d movers)" % ["PASS" if far_bad == 0 and movers.size() >= want else "FAIL", far_bad, movers.size(), want])
	print("RIMRP-TOP: %s (%d of %d vehicles end below 150 m)" % ["PASS" if low_bad == 0 and movers.size() >= want else "FAIL", low_bad, movers.size()])
	print("RIMRP-GROUND: %s (%d of %d samples off the ground by > 4 m or tipped, worst %.2f m)" % ["PASS" if vg_bad == 0 and vg_n > 0 else "FAIL", vg_bad, vg_n, vg_worst])
	print("TFSTATS %s" % str(load("res://fps/v68/tankfollow/tankfollow.gd").stats))
	quit(0)
