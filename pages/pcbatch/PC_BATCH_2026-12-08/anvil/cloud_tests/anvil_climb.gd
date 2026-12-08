extends SceneTree
## EDGECAPS_V68 Anvil: can the player walk up and down each stair flight of the Anvil's art collision (anvil_flights.py)? The player's own tick
## (ptick.gd = controller.gd: no step-up, snap 0.5, 45 deg), standing 1.9 m 4.5 m/s and crouched 1.15 m 2.4 m/s, flat ground y 0.
## UP: start 0.9 m before the first tread, hold W toward the top for the flight's length / speed + 3 s; reached = feet within 0.15 m of the top.
## DOWN: start on the top tread, hold W toward the bottom; reached = feet within 0.15 m of the floor the UP walk started on. Fiction (a video game).
##   godot --headless --fixed-fps 60 --path . --script res://tests/v68/edgecaps/anvil_climb.gd -- flights=<json> [merged=1] [caps=<key>, with REACH_EDGECAPS_V68=on] [only=<flight>] [jump=1]
const AW = preload("res://tests/v68/edgecaps/anvil_world.gd")
const PT = preload("res://tests/v68/edgecaps/ptick.gd")
var rq := PhysicsRayQueryParameters3D.new()
func _initialize() -> void:
	_run.call_deferred()

func _floor(p: Vector3) -> float:
	rq.from = p + Vector3(0, 1.0, 0)
	rq.to = p + Vector3(0, -3.0, 0)
	rq.collision_mask = 1
	var r := root.get_world_3d().direct_space_state.intersect_ray(rq)
	return INF if r.is_empty() else float((r.position as Vector3).y)

func _walk(from: Vector3, to: Vector3, h: float, spd: float, goal_y: float, jump: bool) -> Dictionary:
	var b := PT.new_body()
	b.collision_layer = 2
	b.collision_mask = 1 | 4 | 512
	b.floor_snap_length = 0.5
	b.floor_constant_speed = true
	b.platform_on_leave = CharacterBody3D.PLATFORM_ON_LEAVE_DO_NOTHING
	var cs := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.35
	cap.height = h
	cs.shape = cap
	cs.position.y = h / 2.0
	b.add_child(cs)
	root.add_child(b)
	var fy := _floor(from)
	b.global_position = Vector3(from.x, (from.y if fy == INF else fy) + 0.02, from.z)
	for k in 6:
		PT.tick(b, Vector3.ZERO, cs)
		await physics_frame
	var y_start := b.global_position.y
	var d := Vector3(to.x - from.x, 0, to.z - from.z)
	var L := d.length()
	d = d.normalized()
	var T := int((L / spd + 3.0) * 60.0)
	var maxy := b.global_position.y
	var miny := b.global_position.y
	var stall := 0
	var jumps := 0
	var last := b.global_position
	for k in T:
		var j := false
		if jump and b.is_on_floor() and stall > 20:
			j = true; jumps += 1; stall = 0
		PT.tick(b, d * spd, cs, true, j)
		await physics_frame
		var mv := Vector2(b.global_position.x - last.x, b.global_position.z - last.z).length()
		stall = stall + 1 if mv < spd / 60.0 * 0.25 else 0
		last = b.global_position
		maxy = maxf(maxy, b.global_position.y)
		miny = minf(miny, b.global_position.y)
		if Vector2(b.global_position.x - to.x, b.global_position.z - to.z).length() < 0.3: break
	var along := (b.global_position - from).dot(d)
	var out := {"start_y": snappedf(y_start, 0.01), "end_y": snappedf(b.global_position.y, 0.01), "max_y": snappedf(maxy, 0.01), "min_y": snappedf(miny, 0.01), "along": snappedf(along, 0.01), "len": snappedf(L, 0.01),
		"reached": absf(b.global_position.y - goal_y) < 0.15 and along > L - 1.2, "jumps": jumps}
	b.queue_free()
	await physics_frame
	return out

func _run() -> void:
	var a := {}
	for s in OS.get_cmdline_user_args():
		var kv := String(s).split("=", true, 1)
		a[kv[0]] = kv[1] if kv.size() > 1 else "1"
	var L = JSON.parse_string(FileAccess.get_file_as_string("res://data/v66/desert/anvil_layout.json"))
	var C = JSON.parse_string(FileAccess.get_file_as_string("res://data/v66/desert/anvil_collision_art.json"))
	var w = AW.new()
	var st: Dictionary = w.build(root, L, C, a.get("merged", "0") == "1", String(a.get("caps", "")))
	for i in 3: await physics_frame
	var F = JSON.parse_string(FileAccess.get_file_as_string(String(a.flights)))
	var n_up := 0
	var ok_up := 0
	var n_dn := 0
	var ok_dn := 0
	for f in F.flights:
		if a.has("only") and String(f.flight) != String(a.only): continue
		if float(f.low_y) < -0.01: continue   # the basement flight is under the desert ground
		var bot := Vector3(f.bottom[0], f.bottom[1], f.bottom[2])
		var top := Vector3(f.top[0], f.top[1], f.top[2])
		for hs in [[1.9, 4.5], [1.15, 2.4]]:
			var up: Dictionary = await _walk(bot, top, hs[0], hs[1], float(f.top_y), a.get("jump", "0") == "1")
			var dn: Dictionary = await _walk(top, bot, hs[0], hs[1], float(up.start_y), a.get("jump", "0") == "1")   # down to the floor the up walk started on
			n_up += 1; n_dn += 1
			if up.reached: ok_up += 1
			if dn.reached: ok_dn += 1
			print("CLIMB %s %s h%.2f rise %.3f run %.3f: UP %s (end y %.2f of %.2f, max %.2f, %.1f of %.1f m, jumps %d) DOWN %s (end y %.2f of %.2f)" % [f.building, f.flight, hs[0], f.rise, f.run,
				"ok" if up.reached else "STOP", up.end_y, f.top_y, up.max_y, up.along, up.len, up.jumps, "ok" if dn.reached else "STOP", dn.end_y, up.start_y])
	print("ANVIL CLIMB %s caps %d: up %d of %d, down %d of %d; %s" % ["merged" if st.merged else "boxes", st.caps, ok_up, n_up, ok_dn, n_dn, PT.report("anvil_climb").split("\n")[0]])
	quit(0)
