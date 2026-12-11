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
	var CM = load("res://fps/v66/crash/mgr.gd").get_for(demo)
	var T = load("res://sim/v66/desert/terrain.gd")
	var ids: Array = []
	for c in demo.aircraft:
		if c.visible and not ids.has(String(c.get("actor_id"))):
			ids.append(String(c.get("actor_id")))
	print("PROBE ids %s" % str(ids))
	for cid in ids:
		var c = _craft(cid)
		if c == null:
			continue
		_look_at(c)
		await _frames(5)
		var bx: AABB = CM._local_box(c)
		var gy: float = float(T.height_at(c.global_position.x, c.global_position.z))
		var v0: Array = _vis(c)
		print("PROBE %s before: y %.2f ground %.2f box size %s centre %s gapbox %.2f gappieces %.2f vis_low %.2f vis_high %.2f parts %d sit_drop %s state %s" % [cid, c.global_position.y, gy, str(bx.size), str(bx.get_center()), CM._ground_gap_box(c), CM._ground_gap(c), v0[0] - gy, v0[1] - gy, (c.get("parts") as Array).size(), str(c.get("sit_drop")), str(AD.state(c))])
		var lows: Array = []
		var k := 0
		for part in c.get("parts"):
			var cs := part as CollisionShape3D
			k += 1
			if cs == null or cs.shape == null:
				continue
			var lo := INF
			var hi := -INF
			for p in CM._shape_points(cs.shape):
				lo = minf(lo, (cs.transform * p).y)
				hi = maxf(hi, (cs.transform * p).y)
			lows.append([snappedf(lo, 0.1), snappedf(hi, 0.1), k, cs.shape.get_class()])
		lows.sort()
		print("PROBE %s lowest pieces [low, high, n, shape] %s  fstate %s landed %s plane_speed %s vel %s" % [cid, str(lows.slice(0, 6)), str(c.get("flight_state")), str(c.get("landed")), str(c.get("plane_speed")), str(c.velocity)])
		var mlo: Array = []
		for mi in c.find_children("*", "MeshInstance3D", true, false):
			if (mi as MeshInstance3D).mesh == null:
				continue
			var ab: AABB = (mi as MeshInstance3D).mesh.get_aabb()
			var l2 := INF
			for i in 8:
				l2 = minf(l2, ((mi as MeshInstance3D).global_transform * ab.get_endpoint(i)).y)
			mlo.append([snappedf(l2 - gy, 0.1), String(mi.name), (mi as MeshInstance3D).is_visible_in_tree(), snappedf(ab.size.length(), 0.1)])
		mlo.sort()
		print("PROBE %s lowest meshes [low, name, visible, size] %s" % [cid, str(mlo.slice(0, 8))])
		AD.disable(demo, c, "hull", {})
		var e = null
		var ly := -1e9
		var n_log: int = CM.log_rows.size()
		for i in 900:
			await _frames(1)
			if i == 0:
				print("PROBE t %d y %.2f vel %s state %s vis %s crash_state %s touch %s" % [i, c.global_position.y, str(c.velocity), str(AD.state(c)), str(c.visible), str(c.get("crash_state")), str(AD.st(c).get("ds_grounded"))])
				ly = c.global_position.y
			while n_log < CM.log_rows.size():
				print("PROBE log %s" % str(CM.log_rows[n_log]))
				n_log += 1
			for w in CM.wrecks:
				if String(w.craft_id) == String(c.name) and float(w.age) > 3.0:
					e = w
			if e != null:
				break
		if e == null:
			print("PROBE %s no wreck; state %s y %.2f" % [cid, str(AD.state(c)), c.global_position.y])
			continue
		var w: Node3D = e.node
		var v1: Array = _vis(w)
		var s: Dictionary = AD.st(c)
		print("PROBE %s wreck: kind %s y %.2f gapbox %.2f gappieces %.2f vis_low %.2f vis_high %.2f falling %s roll %s baked %s touch %s" % [cid, String(e.kind), w.global_position.y, CM._ground_gap_box(w), CM._ground_gap(w), v1[0] - gy, v1[1] - gy, str(e.falling), str(e.get("roll", false)), str(e.get("baked", false)), str(s.get("touch", {}))])
	quit(0)

func _vis(n: Node) -> Array:
	var lo := INF
	var hi := -INF
	for mi in n.find_children("*", "MeshInstance3D", true, false):
		if not (mi as MeshInstance3D).is_visible_in_tree() or (mi as MeshInstance3D).mesh == null:
			continue
		var ab: AABB = (mi as MeshInstance3D).mesh.get_aabb()
		for i in 8:
			var y: float = ((mi as MeshInstance3D).global_transform * ab.get_endpoint(i)).y
			lo = minf(lo, y)
			hi = maxf(hi, y)
	return [lo, hi]
