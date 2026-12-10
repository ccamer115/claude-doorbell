## V68 BULLTRACK gauge (treadroll_v68 + slopehug_v68). Fiction: a video game.
## Boots the real desert row (v66_desert_play_medium), boards the Bull (row scorpion) as driver, real W key.
## Rows:
##   BT-FLAT   on flat sand at rest: worst pod's tread-to-ground gap (baseline, judged <= 0.45 m in every mode)
##   BT-REST   parked on a 10-17 deg dune slope facing uphill: worst pod gap minus flat baseline <= 0.30 m (old springs: the low end hangs)
##   BT-DRIVE  W up that slope for 5 s: mean worst-pod gap minus baseline <= 0.35 m, and it moved >= 8 m
##   BT-TREAD  driving: every pod's band travel ~ distance (0.6-1.4), its blend weights and its first road wheel changed
##   BT-STEP   flat sand, a 0.9 m x 1 m block across the way: the Bull rides over it (still climbs steps)
## BT_MODE on (default) | off. Reds: off, REACH_BULLTRACK_CONTROL=frozen (BT-TREAD fails), =level (BT-REST/BT-DRIVE fail).
extends SceneTree
const RI := preload("res://tools/realinput/ri.gd")
const Terrain := preload("res://sim/v66/desert/terrain.gd")
const TR_PATH := "res://fps/v68/bulltrack/treadroll.gd"
var demo
var fails := 0
var mode := "on"
var actor := "scorpion"   ## BT_ACTOR (v2): scorpion (Bull) | rhino | grizzly | wolverine

func _initialize() -> void:
	mode = OS.get_environment("BT_MODE") if OS.get_environment("BT_MODE") != "" else "on"
	actor = OS.get_environment("BT_ACTOR") if OS.get_environment("BT_ACTOR") != "" else "scorpion"
	OS.set_environment("REACH_TREADROLL_V68", "off" if mode == "off" else "on")
	OS.set_environment("REACH_SLOPEHUG_V68", "off" if mode == "off" else "on")
	var doc = JSON.parse_string(FileAccess.get_file_as_string("res://data/ui/tests_menu_v59.json"))
	for r in load("res://tests/v67net/net_row.gd")._rows(doc):
		if String(r.get("id", "")) == "v66_desert_play_medium":
			for k in (r.get("env", {}) as Dictionary):
				if OS.get_environment(String(k)) == "":
					OS.set_environment(String(k), String(r.env[k]))
	root.size = Vector2i(1280, 720)
	demo = (load("res://fps/scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(demo)
	create_timer(float(OS.get_environment("BT_WATCHDOG_S")) if OS.get_environment("BT_WATCHDOG_S") != "" else 420.0).timeout.connect(func(): _end("watchdog"))
	_run.call_deferred()

func _gate(name: String, ok: bool, detail: String) -> void:
	print("%s %s  %s" % [name, "PASS" if ok else "FAIL", detail])
	if not ok:
		fails += 1

func _end(why: String) -> void:
	print("BT ended by %s, mode %s control '%s'" % [why, mode, OS.get_environment("REACH_BULLTRACK_CONTROL")])
	print("BULLTRACK %s (%d failed)" % ["PASS" if fails == 0 and why == "done" else "FAIL", fails])
	quit(0 if fails == 0 and why == "done" else 1)

func _loaded() -> bool:
	var dl = root.find_child("DesLoadV66", true, false)
	if dl == null:
		return bool(demo.get("desert_v66"))
	var sc = dl.get("screen")
	return sc == null or not is_instance_valid(sc) or bool(sc.get("lifted"))

func _unpause() -> void:
	load("res://tests/v66common/unpause_v66.gd").unpause(demo)
	demo.set_paused(false)

func _frames(n: int) -> void:
	for i in n:
		await physics_frame

func _put(v, xf: Transform3D) -> void:
	v.global_transform = xf
	v.linear_velocity = Vector3.ZERO
	v.angular_velocity = Vector3.ZERO
	v.reset_physics_interpolation()

func _board(v) -> void:
	v.set_paused(false)
	var ds: Array = v.seats.filter(func(x): return String(x.id) == "driver" or String(x.get("role", "")) == "driver")   # v2: the Rhino's driver seat is "operator"
	var drv = ds[0]
	demo.player.global_position = v.to_global((drv.boards[0] if not (drv.boards as Array).is_empty() else drv.seat))
	await _frames(3)
	v.refresh_candidate()
	v.candidate = String(drv.id)
	demo.possession.enter(v, false)
	await _frames(30)
	if demo.paused or paused:
		_unpause()
	await _frames(10)

func _diag(v, tag: String) -> void:
	print("BT diag %s: occupied %s role %s freeze %s sleeping %s far %s proxy %s layer %d mask %d pos %s vel %s paused %s/%s process %s phys %s" % [tag, str(v.get("occupied")), str(v.get("role")), str(v.freeze), str(v.sleeping), str(v.get_meta("desert_far_v66", false)), str(v.get_meta("hoverproxy_v66", "-")), v.collision_layer, v.collision_mask, str(v.global_position), str(v.linear_velocity), str(demo.paused), str(paused), str(v.can_process()), str(v.is_physics_processing())])
	var PV = load("res://fps/v59/escmenu/pointer.gd")
	print("BT diag %s: seat==v %s mode %s esc owners %s W pressed %s actions fwd %s" % [tag, str(demo.possession.seat == v), str(demo.possession.mode), str(PV.owners), str(Input.is_key_pressed(KEY_W)), str(Input.is_action_pressed("move_forward") if InputMap.has_action("move_forward") else "-")])
	print("BT diag %s: load %s grounded %s insp %s mass %s gscale %s lockrot %s axis_lock %s %s" % [tag, str(v.get("load_value")), str(v.get("hover_grounded")), str(v.get("inspection_frozen")), str(v.mass), str(v.gravity_scale), str(v.lock_rotation), str(v.axis_lock_linear_x), str(v.axis_lock_linear_z)])

## real W key; in qa_mode the game reads demo.test_command instead of the keys, so W goes there too
var SlopeHugDbg := func(v): return rad_to_deg(v.global_basis.y.angle_to(Terrain.normal_at(v.global_position.x, v.global_position.z)))

func _w(on: bool) -> void:
	RI.key(KEY_W, on)
	print("BT W %s: forward action %s, strength %.2f" % [str(on), str(Input.is_action_pressed("forward")), Input.get_action_strength("forward")])
	# headless: the forward action does not see the injected key here (gear_core ran on the PC window); the game's own qa command path carries W
	demo.qa_mode = on
	demo.test_command = {"move": Vector2(0.0, -1.0)} if on else {}

func _treads(v) -> Array:
	var out: Array = []
	for pat in ["TREAD*", "TRACK*"]:
		for c in v.astra.find_children(pat, "MeshInstance3D", true, false):
			if (c as MeshInstance3D).mesh != null and (c as MeshInstance3D).mesh.get_blend_shape_count() >= 4:
				out.append(c)
	return out

## worst pod: each TREAD's two bottom corners (front, rear) rayed straight down to the ground; a pod's gap is its lower corner; worst = the highest pod
func _gap(v) -> float:
	var space = v.get_world_3d().direct_space_state
	var worst := -INF
	for tr in _treads(v):
		var bb: AABB = (tr as MeshInstance3D).mesh.get_aabb()
		var podg := INF
		for z in [bb.position.z + 0.3, bb.end.z - 0.3]:
			var p: Vector3 = (tr as Node3D).global_transform * Vector3(bb.get_center().x, bb.position.y, z)
			var q := PhysicsRayQueryParameters3D.create(p + Vector3.UP * 0.6, p + Vector3.DOWN * 8.0, 1, [v.get_rid()])
			var h: Dictionary = space.intersect_ray(q)
			var g: float = (p.y - (h.position as Vector3).y) if not h.is_empty() else 8.0
			podg = minf(podg, g)
		worst = maxf(worst, podg)
	return worst

func _xf_at(x: float, z: float, uphill: Vector3, lift: float) -> Transform3D:
	var y: float = -INF
	for dx in [-5.0, 0.0, 5.0]:
		for dz in [-5.0, 0.0, 5.0]:
			y = maxf(y, Terrain.height_at(x + dx, z + dz))
	var b := Basis.looking_at(uphill, Vector3.UP)   # nose = -Z = uphill
	return Transform3D(b, Vector3(x, y + lift, z))

var _skip: Array = []
var _bull = null

func _find_slope(origin: Vector3) -> Dictionary:
	for rad in range(40, 900, 16):
		for k in 24:
			var a: float = TAU * float(k) / 24.0
			var x: float = origin.x + cos(a) * rad
			var z: float = origin.z + sin(a) * rad
			if not Terrain.inside(x, z):
				continue
			var s: float = Terrain.slope_deg(x, z)
			if s < 10.0 or s > 17.0:
				continue
			var far_ok := true
			for sk in _skip:
				if Vector2(x, z).distance_to(sk) < 60.0:
					far_ok = false
			if not far_ok:
				continue
			var n: Vector3 = Terrain.normal_at(x, z)
			var up := Vector3(-n.x, 0.0, -n.z).normalized()
			var ok := true
			for t in [-7.0, -3.5, 3.5, 7.0, 14.0, 21.0, 28.0]:
				var px: float = x + up.x * t
				var pz: float = z + up.z * t
				var st: float = Terrain.slope_deg(px, pz)
				if st < 8.0 or st > 19.0 or Terrain.stamp_delta(px, pz) != 0.0:
					ok = false
					break
			if ok:
				return {"x": x, "z": z, "up": up, "deg": s}
	return {}

## nothing but height-map tiles along the 45 m uphill corridor (a rock or prop there is a step, judged by BT-STEP, not a slope)
func _clear_path(x: float, z: float, up: Vector3) -> bool:
	var space = demo.get_world_3d().direct_space_state
	var mid := Vector3(x + up.x * 14.0, Terrain.height_at(x + up.x * 14.0, z + up.z * 14.0) + 3.0, z + up.z * 14.0)
	var q := PhysicsShapeQueryParameters3D.new()
	var bx := BoxShape3D.new()
	bx.size = Vector3(12.0, 30.0, 50.0)
	q.shape = bx
	q.transform = Transform3D(Basis.looking_at(up, Vector3.UP), mid)
	q.collision_mask = 1 | 4
	for h in space.intersect_shape(q, 64):
		var c = h.get("collider")
		if c != null and not String(c.name).begins_with("DesTile") and not c.is_in_group("bt_self") and c != _bull and not (_bull != null and _bull.is_ancestor_of(c)) and c != demo.player:
			var shp = (c as CollisionObject3D).shape_owner_get_shape(0, 0) if (c as CollisionObject3D).get_shape_owners().size() > 0 else null
			print("BT corridor body %s path %s parent %s script %s layer %d at %s shape %s size %s" % [str(c.name), str(c.get_path()), str(c.get_parent().name), str(c.get_script().resource_path if c.get_script() else "-"), c.collision_layer, str(c.global_position), str(shp.get_class() if shp else "-"), str(shp.get("size") if shp else "-")])
			return false
	return true

func _probe_sum(TR, v) -> Array:
	return TR.probe(v) if TR != null else []

func _run() -> void:
	var t0 := Time.get_ticks_msec()
	while not _loaded() and Time.get_ticks_msec() - t0 < 200000:
		await process_frame
	_unpause()
	await _frames(60)
	Terrain.load_map()
	var TR = load(TR_PATH) if ResourceLoader.exists(TR_PATH) else null
	var v = null
	for c in demo.veh58:
		if String(c.row.get("id", "")) == actor:
			v = c
	if v == null:
		var ids := []
		for c in demo.veh58:
			ids.append(String(c.row.get("id", "")))
		print("BT no %s row; rows: %s" % [actor, str(ids)])
		_end("no_bull")
		return
	print("BT %s %s vtype %s ride %.2f climb_h %.2f pts %d treads %d mode %s" % [actor, str(v.name), str(v.vtype), float(v.ride), float(v._vd_climb_h), (v.hover_pts as Array).size(), _treads(v).size(), mode])
	var home: Transform3D = v.global_transform
	_bull = v
	await _board(v)
	_diag(v, "boarded")
	# ---- flat baseline (the spawn spot) ----
	_put(v, home)
	await _frames(150)
	var flat := 0.0
	for i in 30:
		await physics_frame
		flat += _gap(v) / 30.0
	_gate("BT-FLAT", flat <= 0.45, "flat rest worst-pod gap %.3f m" % flat)
	# ---- slope ----
	var pr0: Array = []
	var pr1: Array = []
	var dist := 0.0
	for site in 4:
		var sp: Dictionary = {}
		var sxf: Transform3D
		for attempt in 6:
			sp = _find_slope(home.origin)
			if sp.is_empty():
				break
			sxf = _xf_at(float(sp.x), float(sp.z), sp.up, 1.0)
			_put(v, sxf)
			await _frames(20)
			_put(v, sxf)   # terrain collision follows watched bodies: second put after the collider moved in
			await _frames(40)
			if _clear_path(float(sp.x), float(sp.z), sp.up):
				break
			print("BT slope at (%.0f, %.0f) has a prop in the corridor: next" % [float(sp.x), float(sp.z)])
			_skip.append(Vector2(float(sp.x), float(sp.z)))
			sp = {}
		if sp.is_empty():
			_gate("BT-REST", false, "no clear 10-17 deg slope found within 900 m")
			_end("done")
			return
		print("BT slope at (%.0f, %.0f) %.1f deg, uphill %s" % [float(sp.x), float(sp.z), float(sp.deg), str(sp.up)])
		_put(v, sxf)
		await _frames(180)
		var rest := 0.0
		for i in 30:
			await physics_frame
			rest += _gap(v) / 30.0
		var tilt: float = rad_to_deg(v.global_basis.y.angle_to(Terrain.normal_at(v.global_position.x, v.global_position.z)))
		var g_rest := [rest - flat <= 0.30, "slope %.1f deg rest worst-pod gap %.3f m (flat %.3f, +%.3f); hull vs ground %.1f deg, lift %.2f" % [float(sp.deg), rest, flat, rest - flat, tilt, float(v.vd_climb_lift)]]
		_diag(v, "slope")
		if OS.get_environment("BT_DBG") != "":
			load("res://fps/v68/bulltrack/slopehug.gd").dbg = true
		var p0: Vector3 = v.global_position
		pr0 = _probe_sum(TR, v)
		var dgap := 0.0
		var dn := 0
		var dmax := 0.0
		var dstep := 0
		v.sleeping = false
		_w(true)
		for i in 300:
			await physics_frame
			if i == 30:
				_diag(v, "W 30")
			if i % 20 == 0:
				var SH = load("res://fps/v68/bulltrack/slopehug.gd")
				print("BT drive f%d gap %.2f lift %.2f steps %d calls %d slope %.1f v %.1f up %s" % [i, _gap(v), float(v.vd_climb_lift), SH.steps, SH.calls, Terrain.slope_deg(v.global_position.x, v.global_position.z), v.linear_velocity.length(), str(SlopeHugDbg.call(v))])
			if i >= 60:
				var g: float = _gap(v)
				if float(v.vd_climb_lift) <= 0.0:   # judged only while the springs found no step (the desert's prop boxes stand on some slopes: climbing those is BT-STEP's job)
					dgap += g
					dn += 1
					dmax = maxf(dmax, g)
				else:
					dstep += 1
		_diag(v, "after W")
		# v3 BT-PAUSE: pause at speed (the game's own Esc pause): the bands and wheels must hold still
		var pp0: Array = _probe_sum(TR, v)
		demo.set_paused(true)
		for k in 60:
			await process_frame
		var pp1: Array = _probe_sum(TR, v)
		var pv: float = v.linear_velocity.length()
		_unpause()
		var pmove := 0.0
		for k in mini(pp0.size(), pp1.size()):
			pmove = maxf(pmove, absf(float(pp1[k].s) - float(pp0[k].s)))
		if TR != null and not pp0.is_empty():
			_gate("BT-PAUSE", pmove < 0.01, "paused 60 frames at %.1f m/s held velocity (game.paused %s, tree.paused %s during): band moved %.3f m" % [pv, str(demo.paused), "-", pmove])
		_w(false)
		dist = Vector3(v.global_position.x - p0.x, 0.0, v.global_position.z - p0.z).length()
		pr1 = _probe_sum(TR, v)
		dgap /= maxf(1.0, float(dn))
		var g_drive := [dn >= 60 and dgap - flat <= 0.35 and dist >= 8.0, "uphill 5 s: %.1f m, %d judged frames (%d frames climbing a step), mean worst-pod gap %.3f m (+%.3f over flat), max %.3f, climbed %.1f m" % [dist, dn, dstep, dgap, dgap - flat, dmax, v.global_position.y - p0.y]]
		if dstep > 40 and site < 3 and mode == "on" and OS.get_environment("REACH_BULLTRACK_CONTROL") == "":
			print("BT site (%.0f, %.0f): %d frames on a prop box, next site" % [float(sp.x), float(sp.z), dstep])
			_skip.append(Vector2(float(sp.x), float(sp.z)))
			continue
		_gate("BT-REST", g_rest[0], g_rest[1])
		_gate("BT-DRIVE", g_drive[0], g_drive[1])
		break
	var tread_ok: bool = pr1.size() >= 2 and pr0.size() == pr1.size()
	var tl := []
	for k in pr1.size():
		var ds: float = float(pr1[k].s) - float(pr0[k].s)
		var ratio: float = ds / maxf(dist, 0.01)
		var wch: bool = str(pr1[k].w) != str(pr0[k].w)
		var ach: bool = absf(angle_difference(float(pr1[k].wheel_angle), float(pr0[k].wheel_angle))) > 0.01 or absf(ds) > 2.0 * PI * 0.5
		tl.append("pod%d s %+.1f ratio %.2f w %s wheels %d" % [k, ds, ratio, str(pr1[k].w), int(pr1[k].wheels)])
		if ratio < 0.6 or ratio > 1.4 or not wch or not ach or int(pr1[k].wheels) < 3:
			tread_ok = false
	_gate("BT-TREAD", tread_ok, "pods %d: %s" % [pr1.size(), "; ".join(tl)])
	# ---- step on flat sand ----
	_put(v, home)
	await _frames(120)
	var fwd: Vector3 = -home.basis.z
	fwd.y = 0.0
	fwd = fwd.normalized()
	var at: Vector3 = home.origin + fwd * 10.0
	var gy: float = Terrain.height_at(at.x, at.z)
	var blk := StaticBody3D.new()
	blk.collision_layer = 1
	var cs := CollisionShape3D.new()
	var bx := BoxShape3D.new()
	bx.size = Vector3(9.0, 0.9, 1.0)
	cs.shape = bx
	blk.add_child(cs)
	demo.add_child(blk)
	blk.global_transform = Transform3D(Basis.looking_at(fwd, Vector3.UP), Vector3(at.x, gy + 0.45 - 0.05, at.z))
	await _frames(5)
	var s0: Vector3 = v.global_position
	v.sleeping = false
	_w(true)
	await _frames(600)
	_w(false)
	var past: float = (v.global_position - s0).dot(fwd)
	var need: float = 10.5 + float(v.foot_aabb.size.z) * 0.5 + 1.0   # v2: the tail clear of the block (the 60 t Rhino is slow)
	if OS.get_environment("BT_STEP_INFO") != "":   # v2: the Rhino stops at this block with the switches off too (cloud 10 Dec: 14.9 m both ways): a known limit, printed not judged
		print("BT-STEP INFO  0.9 m block at 10 m: went %.1f m along in 10 s (tail past it at %.1f), not judged for %s" % [past, need, actor])
	else:
		_gate("BT-STEP", past >= need, "0.9 m block at 10 m: went %.1f m along in 10 s (need %.1f: tail past it)" % [past, need])
	blk.queue_free()
	_end("done")
