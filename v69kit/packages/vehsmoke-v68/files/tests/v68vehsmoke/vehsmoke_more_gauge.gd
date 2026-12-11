## V68 VEHSMOKE v7 gauge for the sub-switch vehsmoke_more_v68 (Amalgam ground rows, aircraft at their engine sockets, option rows, the Amalgam look). Fiction: a video game.
## Headless, desert row, REACH_SURVIVAL_V67=off, about a minute. VSM_MODE = off (the sub-switch off must be v5.1 exactly) | on. Red: VSM_MODE=on VS_CONTROL=nomore (the sub-switch ignored).
## off: VSM-OFF-SAME every vehicle's fire point and vents come from the v5.1 place table alone (worked out here, not by the module); VSM-OFF-LOOK no look, no craft points.
## on:  VSM-PLACES 10+ place_more ground rows sit inside their own box; VSM-MAD-KEPT every other row is still its v5.1 row; VSM-LOOK an Amalgam tank smokes and burns violet; VSM-LOOK-MOVES its fire moves (several birth spots, like the MAD fire);
##      VSM-BULL-GREY the Bull beside it does not; VSM-CRAFT-<id> a disabled Drawbridge / Dragonfly drops, and its crashed hull smokes and burns at its engine sockets; VSM-CRAFT-LOOK the Dragonfly's is violet;
##      VSM-OPTION the Antelope's front-cowl option moves its fire to the nose only when picked.
extends SceneTree
const VS_PATH := "res://fps/v68/vehsmoke/vehsmoke.gd"
var demo
var fails := 0
var mode := "on"
var VS = null
var VD = null
var cam: Camera3D

func _initialize() -> void:
	mode = OS.get_environment("VSM_MODE") if OS.get_environment("VSM_MODE") != "" else "on"
	OS.set_environment("REACH_VEHSMOKE_V68", "on")
	OS.set_environment("REACH_VEHSMOKE_MORE_V68", "on" if mode == "on" else "off")
	var doc = JSON.parse_string(FileAccess.get_file_as_string("res://data/ui/tests_menu_v59.json"))
	for r in load("res://tests/v67net/net_row.gd")._rows(doc):
		if String(r.get("id", "")) == "v66_desert_play_medium":
			for k in (r.get("env", {}) as Dictionary):
				if OS.get_environment(String(k)) == "":
					OS.set_environment(String(k), String(r.env[k]))
	demo = (load("res://fps/scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(demo)
	create_timer(420.0).timeout.connect(func(): _end("watchdog"))
	_run.call_deferred()

func _gate(name: String, ok: bool, detail: String) -> void:
	print("%s %s  %s" % [name, "PASS" if ok else "FAIL", detail])
	if not ok:
		fails += 1

func _end(why: String) -> void:
	print("VSM ended by %s, mode %s control '%s'" % [why, mode, OS.get_environment("VS_CONTROL")])
	print("VEHSMOKE_MORE %s (%d failed)" % ["PASS" if fails == 0 and why == "done" else "FAIL", fails])
	quit(0 if fails == 0 and why == "done" else 1)

func _loaded() -> bool:
	var dl = root.find_child("DesLoadV66", true, false)
	if dl == null:
		return bool(demo.get("desert_v66"))
	var sc = dl.get("screen")
	return sc == null or not is_instance_valid(sc) or bool(sc.get("lifted"))

func _frames(n: int) -> void:
	for i in n:
		if bool(demo.get("paused")) or paused:   # the desert row can pause itself again (its menu); smoke only ticks unpaused
			load("res://tests/v66common/unpause_v66.gd").unpause(demo)
			demo.set_paused(false)
		await physics_frame
		cam.make_current()

func _veh(id: String):
	for c in demo.veh58:
		if String(c.row.get("id", "")) == id:
			return c
	return null

func _craft(id: String):
	for c in demo.aircraft:
		if String(c.get("actor_id")) == id and c.visible:
			return c
	return null

func _look_at(n: Node3D) -> void:
	cam.global_position = VD._centre(n) + Vector3(18.0, 12.0, 18.0)
	cam.look_at(VD._centre(n))
	cam.make_current()

## The v5.1 answer for a row, from the place table alone: [fire points], [vents], in the vehicle's own frame.
func _v51(rid: String, half: float, c_local: Vector3) -> Array:
	var pl: Dictionary = VS.cfg("place", {})
	var rp: Dictionary = pl.get(rid, pl.get("_default", {}))
	var f: Array = []
	var fs = rp.get("fires", [])
	if fs is Array and not (fs as Array).is_empty():
		for o in fs:
			f.append(c_local + Vector3(half * float(o.get("side", 0.0)), half * float(o.get("up", 0.0)), half * float(o.get("back", 0.3))))
	else:
		var o: Dictionary = rp.get("fire", {})
		f.append(c_local + Vector3(half * float(o.get("side", 0.0)), half * float(o.get("up", 0.0)), half * float(o.get("back", 0.3))))
	var vv: Array = []
	for o in (rp.get("vents", []) as Array):
		vv.append(c_local + Vector3(half * float(o.get("side", 0.0)), half * float(o.get("up", 0.0)), half * float(o.get("back", 0.3))))
	return [f, vv]

func _near_any(p: Vector3, pts: Array, tol: float) -> bool:
	for q in pts:
		if p.distance_to(q) <= tol:
			return true
	return false

func _run() -> void:
	var t0 := Time.get_ticks_msec()
	while not _loaded() and Time.get_ticks_msec() - t0 < 200000:
		await process_frame
	load("res://tests/v66common/unpause_v66.gd").unpause(demo)
	demo.set_paused(false)
	cam = Camera3D.new()
	root.add_child(cam)
	cam.far = 4000.0
	await _frames(60)
	VD = load("res://fps/v58/vehdmg_v58.gd")
	var FF = load("res://fps/v58/foefire_v58.gd")
	var AD = load("res://fps/v66/crash/airdmg.gd")
	VS = load(VS_PATH)
	VS.control = OS.get_environment("VS_CONTROL")
	VD.mgr(demo)
	var m = VS.mgr(demo)
	var on: bool = mode == "on"
	print("VSM more() %s" % str(VS.more()))
	# ---- places ----
	var pm: Dictionary = VS.cfg("place_more", {})
	var seen := {}
	var same := 0
	var diff: Array = []
	var more_ok := 0
	var more_bad: Array = []
	var dig := ""
	for c in demo.veh58:
		var rid := String(c.row.get("id", ""))
		if seen.has(rid):
			continue
		seen[rid] = true
		var hh: float = FF.half_size(c)
		var ctr: Vector3 = VD._centre(c)
		var fire_l: Vector3 = c.to_local(VS.place(c, hh, ctr, Vector3.ZERO, false))
		var vents_l: Array = []
		for p in VS.vents(c, hh, ctr):
			vents_l.append(c.to_local(p))
		dig += "%s:%s:%d;" % [rid, str(vents_l[0].snappedf(0.01)), vents_l.size()]
		var ex: Array = _v51(rid, hh, c.to_local(ctr))
		var is51: bool = _near_any(fire_l, ex[0], 0.02) and vents_l.size() == (ex[1] as Array).size()
		for i in mini(vents_l.size(), (ex[1] as Array).size()):
			if (vents_l[i] as Vector3).distance_to(ex[1][i]) > 0.02:
				is51 = false
		if on and pm.has(rid):
			var bx: AABB = FF._local_box(c).grow(0.6)
			var ok_row: bool = vents_l.size() >= 2 and bx.has_point(fire_l) and not is51
			for p in vents_l:
				if not bx.has_point(p):
					ok_row = false
			if ok_row:
				more_ok += 1
			else:
				more_bad.append(rid)
		elif is51:
			same += 1
		else:
			diff.append(rid)
	print("VSM places digest %d (%d rows)" % [dig.hash(), seen.size()])
	if on:
		_gate("VSM-PLACES", more_ok >= 10 and more_bad.is_empty(), "%d place_more ground rows have their fire and 2+ vents inside their own box, none on its v5.1 row; bad: %s" % [more_ok, str(more_bad)])
		if VS.option("gungoose_r5") != "":   # Costa picked the Antelope's front cowl (10 Dec 20:44Z): that one row is meant to move
			diff.erase("gungoose_r5")
		_gate("VSM-MAD-KEPT", same >= 13 and diff.is_empty(), "%d other rows still on their v5.1 row; changed (besides the picked Antelope option): %s" % [same, str(diff)])
	else:
		_gate("VSM-OFF-SAME", same == seen.size() and diff.is_empty(), "%d of %d rows on their v5.1 row; changed: %s" % [same, seen.size(), str(diff)])
	# ---- the look: an Amalgam tank and the Bull at 18% ----
	var wr = _veh("wraith")
	var bull = _veh("scorpion")
	if wr == null or bull == null:
		_end("no_vehicles")
		return
	for v in [wr, bull]:
		_look_at(v)
		var s: Dictionary = VD.st(v)
		s.hp = float(s.max) * 0.18
		await _frames(200)
		var kk := int(v.get_instance_id())
		var n := 0
		var violet := 0
		for pf in m.puffs:
			if int(pf.key) == kk:
				n += 1
				if float((pf.c0 as Color).b) > float((pf.c0 as Color).r) * 1.2:
					violet += 1
		var fv := 0
		var seats_seen := {}
		for fl in m.flames:
			if fl.has("c1") and float((fl.c1 as Color).b) > 0.6:
				fv += 1
				seats_seen[(fl.at0 as Vector3).snappedf(0.05)] = true
		if v == wr:
			if on:
				_gate("VSM-LOOK", n >= 5 and violet == n and fv >= 1 and int(VS.counters.look_puffs) > 0 and int(VS.counters.look_flames) > 0, "Bombardier at 18%%: %d puffs, %d violet, %d violet flames live" % [n, violet, fv])
				_gate("VSM-LOOK-MOVES", seats_seen.size() >= 3, "its violet flames are born at %d different spots (a moving fire, not a point)" % seats_seen.size())
			else:
				_gate("VSM-OFF-LOOK", n >= 5 and violet == 0 and fv == 0 and int(VS.counters.look_puffs) == 0 and int(VS.counters.look_flames) == 0, "Bombardier at 18%%: %d puffs, %d violet, %d violet flames (off: none)" % [n, violet, fv])
			s.hp = float(s.max)
			await _frames(260)
		else:
			_gate("VSM-BULL-GREY", n >= 5 and violet == 0, "Bull at 18%%: %d puffs, %d violet" % [n, violet])
			s.hp = float(s.max)
	# ---- aircraft: a parked Drawbridge, then a Dragonfly, disabled: each drops and becomes a crashed hull that smokes and burns ----
	var CM = load("res://fps/v66/crash/mgr.gd").get_for(demo)
	for cid in ["pelican", "seraph", "lich"]:
		var c = _craft(cid)
		if c == null:
			_gate("VSM-CRAFT-%s" % cid, false, "craft not on the map")
			continue
		_look_at(c)
		var inv: Transform3D = (c as Node3D).global_transform.affine_inverse()
		var locals: Array = []
		for sn in (c as Node).find_children("FX_THRUST*", "Node3D", true, false):
			locals.append(inv * (sn as Node3D).global_position)
		AD.disable(demo, c, "hull", {})
		var e = null
		for i in 900:
			await _frames(1)
			for w in CM.wrecks:
				if String(w.craft_id) == String(c.name) and float(w.age) > 3.0:
					e = w
			if e != null:
				break
		if e == null:
			_gate("VSM-CRAFT-%s" % cid, false, "no crashed hull after 15 s (state %s)" % String(AD.state(c)))
			continue
		cam.global_position = (e.centre as Vector3) + Vector3(18.0, 12.0, 18.0)
		cam.look_at(e.centre)
		var cp0: int = int(VS.counters.craft_pts)
		await _frames(150)
		var socks: Array = []
		for lp in locals:
			socks.append((e.node as Node3D).global_transform * (lp as Vector3))
		var tol: float = (12.0 + float(e.half) * 0.8) if on else 3.0   # on: points are dropped onto the hull, up to 8 m ahead of the nozzle, and tongues wander; off: tight, the old fire sits at the centre
		var young := 0
		var at_sock := 0
		var violet := 0
		var fl_sock := 0
		var fl_near := 0
		for pf in m.puffs:
			if (pf.p as Vector3).distance_to(e.centre) < float(e.half) * 2.0 + 20.0:
				if float((pf.c0 as Color).b) > float((pf.c0 as Color).r) * 1.2:
					violet += 1
				if float(pf.left) > float(pf.life) - 0.2:
					young += 1
					if _near_any(pf.p, socks, tol):   # the points are dropped onto the hull, up to 8 m ahead of the open nozzle end
						at_sock += 1
		for fl in m.flames:
			if (fl.at0 as Vector3).distance_to(e.centre) < float(e.half) * 2.0 + 20.0:
				fl_near += 1
				if _near_any(fl.at0, socks, tol):   # moving fires: tongues wander over a patch (up to about 2.6 m on a big hull) around the socket
					fl_sock += 1
		var used: int = int(VS.counters.craft_pts) - cp0
		print("VSM craft %s hull '%s' age %.1f row '%s' sockets %d" % [cid, String(e.kind), float(e.age), String(e.get("vs_row", "")), socks.size()])
		if on:
			var wp: Dictionary = VS.craft_points(demo, e, e.centre, float(e.half))
			var sp := (e.node as Node3D).get_world_3d().direct_space_state
			var on_hull := 0
			for p in (wp.fires as Array):
				var q := PhysicsRayQueryParameters3D.create((p as Vector3) + Vector3.UP * 0.5, (p as Vector3) + Vector3.DOWN * 1.2)
				var hit: Dictionary = sp.intersect_ray(q)
				if not hit.is_empty() and hit.collider == e.node:
					on_hull += 1
			_gate("VSM-ONHULL-%s" % cid, (wp.fires as Array).size() >= 1 and on_hull == (wp.fires as Array).size(), "%d of %d fire points sit on the hull (none floating)" % [on_hull, (wp.fires as Array).size()])
			_gate("VSM-CRAFT-%s" % cid, used > 0 and young >= 1 and at_sock == young and fl_near >= 1 and fl_sock == fl_near and socks.size() >= 1 and String(e.get("vs_row", "")) == cid,
				"crashed hull: %d of %d new puffs and %d of %d flames at its %d engine sockets (socket feeds %d)" % [at_sock, young, fl_sock, fl_near, socks.size(), used])
			if cid == "seraph":
				_gate("VSM-CRAFT-LOOK", violet >= 3, "Dragonfly hull vents violet: %d puffs" % violet)
			elif cid == "pelican":
				_gate("VSM-CRAFT-MAD-GREY", violet == 0, "Drawbridge hull smoke is not violet: %d" % violet)
		else:
			_gate("VSM-OFF-CRAFT-%s" % cid, used == 0 and young >= 1 and violet == 0 and (fl_near == 0 or fl_sock < fl_near), "crashed hull: %d new puffs, %d of %d flames at a socket, socket feeds %d, violet %d (v5.1: the centre)" % [young, fl_sock, fl_near, used, violet])
	# ---- the Antelope option ----
	var gg = _veh("gungoose_r5")
	if gg != null:
		var hg: float = FF.half_size(gg)
		var picked: String = VS.option("gungoose_r5")   # Costa 10 Dec 20:44Z: "Like the jackrabbit for antelope" = front cowl is the default in data
		VS._opts["gungoose_r5"] = ""
		var z0: float = gg.to_local(VS.place(gg, hg, VD._centre(gg), Vector3.ZERO, false)).z
		VS._opts["gungoose_r5"] = "front"
		var z1: float = gg.to_local(VS.place(gg, hg, VD._centre(gg), Vector3.ZERO, false)).z
		if on:
			_gate("VSM-OPTION-DEFAULT", picked == "front", "the data picks the Antelope front cowl: '%s'" % picked)
			_gate("VSM-OPTION", z0 > -0.2 * hg and z1 < -0.35 * hg, "Antelope fire %.2f m from the middle as approved, %.2f m (front cowl) with the option picked" % [z0, z1])
		else:
			_gate("VSM-OFF-OPTION", absf(z0 - z1) < 0.001, "option picked with the sub-switch off changes nothing (%.2f, %.2f)" % [z0, z1])
	print("VSM counters %s" % str(VS.counters))
	_end("done")
