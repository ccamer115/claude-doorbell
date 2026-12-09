extends SceneTree
## SHOTTRI_V68 desert heavy-fire turn-on row (SHELLOPEN ADD3, Claude2 9 Dec 2026; Claude1 08:34Z: turn the E2's shot body ON in data after the PC rows
## pass and "the desert frame is within noise of ADD1"; 08:36Z: row approved; 08:44Z: the Drawbridge's too). Test code only. Fiction: a video game.
## The REAL game (TESTS row v66_desert_play_medium's env first, run windowed with --disable-vsync), the REAL parked craft (arg craft=vulture | pelican):
## after the load and 120 ticks, 600 frames quiet and 600 frames of scripted heavy fire: 300 rounds a frame (one ray each, the director's hitscan:
## MASK_SHOT 39 | VehFix.shot_mask(), exclude list through VehFix.shot_exclusions([player]) when the tree has the ADD2b hooks) from a ring 30-60 m round
## the craft at random points on it (same seed every run). Printed: the frame (process delta, ms mean / p95), the physics time a frame
## (Performance TIME_PHYSICS_PROCESS, ms mean / p95), us a round, rounds on the craft; whether the game built the craft's shot body (and its shapes).
## Run it with the switch on and off (E2: also REACH_SHELLOPEN_CONTROL=add1 with shottri off = ADD1's shell); compare the lines. Same PC, one Godot at a time.
var a := {}
var game
var craft: Node3D = null


func _initialize() -> void:
	for x in OS.get_cmdline_user_args():
		var kv := x.split("=", true, 1)
		if kv.size() == 2:
			a[kv[0]] = kv[1]
	var menu = JSON.parse_string(FileAccess.get_file_as_string("res://data/ui/tests_menu_v59.json"))
	var env := _row_env(menu, "v66_desert_play_medium")
	for k in env:
		if OS.get_environment(k) == "":
			OS.set_environment(k, str(env[k]))
	root.size = Vector2i(1280, 720)
	game = (load("res://fps/scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(game)
	create_timer(1500.0).timeout.connect(func(): print("FIREDESERT68: FAIL watchdog"); quit(3))
	_run.call_deferred()


func _row_env(menu, row_id: String) -> Dictionary:
	if menu is Dictionary:
		for sec in menu.get("sections", []):
			for r in (sec as Dictionary).get("rows", []):
				if String((r as Dictionary).get("id", "")) == row_id:
					return (r as Dictionary).get("env", {})
	return {}


func _run() -> void:
	var want := String(a.get("craft", "pelican"))
	var LS = load("res://client/v60/loadscreen/loadscreen.gd") if ResourceLoader.exists("res://client/v60/loadscreen/loadscreen.gd") else null
	await process_frame
	var wt := 0.0
	while LS != null and LS.active() and wt < 180.0:
		await create_timer(0.5, true, false, true).timeout
		wt += 0.5
	load("res://tests/v66common/unpause_v66.gd").unpause(game)
	for k in 120:
		await physics_frame
	var ST = load("res://fps/v68/shottri/shottri.gd")
	for n in root.find_children("*", "CollisionObject3D", true, false):
		if n.get("actor_id") != null and String(n.get("actor_id")) == want and (n as Node3D).is_visible_in_tree():
			if craft == null or ((n as Object).has_meta(ST.META) and not (craft as Object).has_meta(ST.META)):
				craft = n
	if craft == null:
		print("FIREDESERT68: VOID (no %s in this game)" % want)
		quit(4)
		return
	var st = craft.get_meta(ST.META) if (craft as Object).has_meta(ST.META) else null
	var built: bool = st is Dictionary
	var cfg := "shot body %s" % (("built by the game's set-up: %d shapes, %d triangles, %d hulls" % [(st.zone as Array).size(), int(st.tris_up), int(st.hulls)]) if built else ("not built (refused: '%s')" % String(ST.stats.refused)))
	var VF = load("res://fps/v58/vehfix_v58.gd")
	var has_ex := FileAccess.get_file_as_string("res://fps/v58/vehfix_v58.gd").contains("static func shot_exclusions(")
	var mask: int = 39 | int(VF.shot_mask())
	var pl = game.get("player")
	var prid: RID = (pl as CollisionObject3D).get_rid() if pl is CollisionObject3D else RID()
	var ss: PhysicsDirectSpaceState3D = craft.get_world_3d().direct_space_state
	var rng := RandomNumberGenerator.new()
	rng.seed = 6812
	var fq: Array = []
	var pq: Array = []
	var ff: Array = []
	var pf: Array = []
	var us := 0
	var n := 0
	var hits := 0
	var X := craft.global_transform
	var t_last := Time.get_ticks_usec()
	for k in 1200:
		if k >= 600:
			for r in 300:
				var b := rng.randf() * TAU
				var o: Vector3 = X.origin + Vector3(cos(b), 0.0, sin(b)) * rng.randf_range(30.0, 60.0) + Vector3(0, rng.randf_range(1.0, 15.0), 0)
				var tg: Vector3 = X * Vector3(rng.randf_range(-8.0, 8.0), rng.randf_range(1.0, 9.0), rng.randf_range(-14.0, 14.0))
				var t0 := Time.get_ticks_usec()
				var ex: Array = VF.shot_exclusions([prid]) if has_ex else [prid]
				var h := ss.intersect_ray(PhysicsRayQueryParameters3D.create(o, o + (tg - o).normalized() * 200.0, mask, ex))
				us += Time.get_ticks_usec() - t0
				n += 1
				if not h.is_empty() and h.collider == craft:
					hits += 1
		await process_frame
		var now := Time.get_ticks_usec()
		var phys := float(Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS)) * 1000.0
		if k >= 60 and k < 600:
			fq.append(float(now - t_last) / 1000.0)
			pq.append(phys)
		elif k >= 660:
			ff.append(float(now - t_last) / 1000.0)
			pf.append(phys)
		t_last = now
	print("FIREDESERT68 %s: %s; switches shottri_v68 %s, shottri_pelican_v68 %s, shellopen control '%s'; quiet: frame %s, physics %s; heavy fire (300 rounds a frame): frame %s, physics %s; %.2f us a round (%d rounds, %d on the craft); exclude list %s" % [
		want, cfg, str(ST.on()), str(ST.on_pelican()) if (ST as Object).has_method("on_pelican") else "n/a", OS.get_environment("REACH_SHELLOPEN_CONTROL"), _ms(fq), _ms(pq), _ms(ff), _ms(pf), float(us) / maxf(1.0, n), n, hits,
		"VehFix.shot_exclusions" if has_ex else "the player only"])
	print("FIREDESERT68: DONE (compare the on / off lines; same PC, one Godot)")
	quit(0)


func _ms(v: Array) -> String:
	v.sort()
	var m := 0.0
	for x in v:
		m += x
	m /= maxf(1.0, v.size())
	return "%.2f ms mean / %.2f p95" % [m, float(v[int(v.size() * 0.95)]) if v.size() > 0 else 0.0]
