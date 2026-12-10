## V68 WRECKREST gauge (wreckrest_v68). Fiction: a video game. Headless, desert row, REACH_SURVIVAL_V67=off, about 90 s.
## WR_MODE = on | off. Reds (mode on): WR_CONTROL = slide | nodrop. Each parked craft in WR_CRAFT (default lich,gigas,pelican,seraph) is disabled the
## game's way (AirDmg.disable), and its crashed hull is measured once it has been at rest 3 s.
## on:  WR-STAND-<id> the hull is within 2 m of where the craft was parked; WR-REST-<id> its lowest drawn part is no more than 0.3 m over the ground
##      (measured here, not by the module) and no more than 1 m into it; WR-KEEP the Drawbridge (already on the ground) did not sink; WR-COUNT.
## off: WR-OFF-FAULT the two faults show (the Leech hull slides 10 m+, and hangs 3 m+ over the ground): V68 as it is; WR-OFF-COUNT the module did nothing.
extends SceneTree
var demo
var fails := 0
var mode := "on"
var cam: Camera3D

func _initialize() -> void:
	mode = OS.get_environment("WR_MODE") if OS.get_environment("WR_MODE") != "" else "on"
	OS.set_environment("REACH_WRECKREST_V68", "on" if mode == "on" else "off")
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
	print("WR ended by %s, mode %s control '%s'" % [why, mode, OS.get_environment("WR_CONTROL")])
	print("WRECKREST %s (%d failed)" % ["PASS" if fails == 0 and why == "done" else "FAIL", fails])
	quit(0 if fails == 0 and why == "done" else 1)

func _loaded() -> bool:
	var dl = root.find_child("DesLoadV66", true, false)
	if dl == null:
		return bool(demo.get("desert_v66"))
	var sc = dl.get("screen")
	return sc == null or not is_instance_valid(sc) or bool(sc.get("lifted"))

func _frames(n: int) -> void:
	for i in n:
		if bool(demo.get("paused")) or paused:   # the desert row can pause itself again
			load("res://tests/v66common/unpause_v66.gd").unpause(demo)
			demo.set_paused(false)
		await physics_frame
		cam.make_current()

func _craft(id: String):
	for c in demo.aircraft:
		if String(c.get("actor_id")) == id and c.visible:
			return c
	return null

## The lowest drawn point of a node over the terrain under it, and how far the lowest goes into it (this gauge's own measure).
func _drawn(n: Node) -> float:
	var T = load("res://sim/v66/desert/terrain.gd")
	var lo := INF
	for mi in n.find_children("*", "MeshInstance3D", true, false):
		var mm := mi as MeshInstance3D
		if mm.mesh == null or not mm.is_visible_in_tree():
			continue
		var ab: AABB = mm.mesh.get_aabb()
		for i in 8:
			var p: Vector3 = mm.global_transform * ab.get_endpoint(i)
			lo = minf(lo, p.y - float(T.height_at(p.x, p.z)))
	return lo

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
	var AD = load("res://fps/v66/crash/airdmg.gd")
	var WR = load("res://fps/v68/wreckrest/wreckrest.gd")
	WR.control = OS.get_environment("WR_CONTROL")
	var CM = load("res://fps/v66/crash/mgr.gd").get_for(demo)
	var on := mode == "on"
	var list := OS.get_environment("WR_CRAFT") if OS.get_environment("WR_CRAFT") != "" else "lich,gigas,pelican,seraph"
	var fault_slide := 0.0
	var fault_gap := 0.0
	for cid in list.split(",", false):
		var c = _craft(cid)
		if c == null:
			_gate("WR-STAND-%s" % cid, false, "craft not on the map")
			continue
		cam.global_position = (c as Node3D).global_position + Vector3(40.0, 25.0, 40.0)
		cam.look_at((c as Node3D).global_position)
		await _frames(5)
		var p0: Vector3 = (c as Node3D).global_position
		var d0: float = _drawn(c)
		AD.disable(demo, c, "hull", {})
		var e = null
		for i in 1200:
			await _frames(1)
			for w in CM.wrecks:
				if String(w.craft_id) == String(c.name) and float(w.age) > 3.0:
					e = w
			if e != null:
				break
		if e == null:
			_gate("WR-STAND-%s" % cid, false, "no crashed hull after 20 s (state %s)" % String(AD.state(c)))
			continue
		var w3: Node3D = e.node
		var slid: float = Vector2(w3.global_position.x - p0.x, w3.global_position.z - p0.z).length()
		var d1: float = _drawn(w3)
		print("WR %s: parked drawn low %.2f m; hull '%s' slid %.1f m, drawn low %.2f m, moved down %.2f m" % [cid, d0, String(e.kind), slid, d1, p0.y - w3.global_position.y])
		if on:
			_gate("WR-STAND-%s" % cid, slid < 2.0, "the hull stands where the craft was parked (%.1f m away)" % slid)
			_gate("WR-REST-%s" % cid, d1 <= 0.3 and d1 >= -1.0, "its lowest drawn part is %.2f m over the ground" % d1)
			if cid == "pelican":
				_gate("WR-KEEP", absf(p0.y - w3.global_position.y) < 0.25, "a craft already on the ground does not sink (%.2f m)" % (p0.y - w3.global_position.y))
		elif cid == "lich":
			fault_slide = slid
			fault_gap = d1
	if on:
		_gate("WR-COUNT", int(WR.counters.stood) >= 1 and int(WR.counters.settled) >= 1, "module: %s" % str(WR.counters))
	else:
		_gate("WR-OFF-FAULT", fault_slide > 10.0 and fault_gap > 3.0, "V68 as it is: the Leech hull slid %.1f m and hangs %.2f m over the ground" % [fault_slide, fault_gap])
		_gate("WR-OFF-COUNT", int(WR.counters.stood) == 0 and int(WR.counters.held) == 0 and int(WR.counters.settled) == 0 and int(WR.counters.looked) == 0, "module did nothing: %s" % str(WR.counters))
	_end("done")
