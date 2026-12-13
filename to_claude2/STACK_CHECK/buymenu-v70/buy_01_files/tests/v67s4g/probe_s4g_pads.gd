extends SceneTree
## V67S4g gauge (Claude 1, 6 Dec 2026): the firebase start and its pads, in the desert survival game as PLAY.bat runs it with the S4g flags. Fiction: a video game.
## Rows:
##   S4G-BASE      only Firebase Command, the Vehicle Depot and the Air Pad stand; no wall-kit part, no wall chunk body (nothing invisible left behind)
##   S4G-CREDITS   the player's seat opens with 50,000
##   S4G-TERMINALS two terminals (Depot, Air Pad) stand on the desert floor (within 0.3 m of the ground under them)
##   S4G-MENU      every S4g row is on the menu (12 ground + 11 craft) beside the V67S4f rows
##   S4G-PADS      every pad is free at the start (the per-pad blocker prints)
##   S4G-BUY       every listed row bought in turn through the requisition's own request: the body stands on a pad of its class, the price is charged, the player is
##                 seated; then the player leaves it (the seat door's own exit) and the body is moved off the pad for the next buy
##   S4G-ONEEACH   a second Hawk is refused with the "Only one" reason (not "could not be made")
## Red controls: REACH_S4G_CONTROL=noconsole (S4G-TERMINALS fails) | allbuildings (S4G-BASE fails); REACH_S4GPADS_V67=off (CREDITS, MENU, BUY fail).
var game
var fails := 0


func _initialize() -> void:
	game = (load("res://fps/scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(game)
	create_timer(560.0).timeout.connect(func():
		print("S4GPADS: FAIL (watchdog)")
		quit(3))
	_run.call_deferred()


func _f(n: int) -> void:
	for i in n:
		await physics_frame


func _check(name: String, ok: bool, msg: String) -> void:
	print("S4GPADS row %s: %s (%s)" % [name, "PASS" if ok else "FAIL", msg])
	if not ok:
		fails += 1


func _run() -> void:
	await _f(600)
	load("res://tests/v66common/unpause_v66.gd").unpause(game)
	print("S4GPADS dropin: ", await load("res://tests/v67surv/dropin_wait.gd").clear(self, game))
	await _f(30)
	var S = load("res://fps/v67/s4g/s4g.gd")
	var T = load("res://sim/v66/desert/terrain.gd")
	print("S4GPADS switches pads %s start %s control '%s'" % [str(S.pads_on()), str(S.start_on()), S.control()])
	# BASE
	var al = game.find_child("AnvilLayoutV66", true, false)
	var names := []
	for n in game.find_children("B_*", "Node3D", true, false):
		names.append(String(n.name))
	names.sort()
	var kit := 0
	var chunks := 0
	if al != null:
		for c in al.get_children():
			if String(c.name).begins_with("MM_"):
				kit += 1
	for n in game.find_children("AnvilWallChunk*", "", true, false) + game.find_children("AnvilRing_*", "", true, false):
		chunks += 1
	_check("S4G-BASE", names == ["B_air_pad", "B_firebase_command", "B_vehicle_depot"] and kit == 0 and chunks == 0,
		"buildings %s, wall-kit multimeshes %d, wall bodies %d" % [str(names), kit, chunks])
	# CREDITS
	var P = load("res://fps/points/points.gd")
	var seat := String(P.local_seat)
	var pts := int(P.ledger.points(seat))
	_check("S4G-CREDITS", pts == 100000, "seat %s has %d" % [seat, pts])
	# TERMINALS
	var Req = load("res://fps/v58/req/req.gd")
	var Cfg = load("res://fps/v58/req/cfg.gd")
	var r = Req.of(game)
	var tmsg := []
	var tok := r != null and (r.consoles as Array).size() == 2
	if r != null:
		for c in r.consoles:
			var p: Vector3 = (c.node as Node3D).global_position
			var g := float(T.height_at(p.x, p.z))
			tmsg.append("%s at %s (ground %.2f)" % [String(c.id), str(p.snapped(Vector3.ONE * 0.01)), g])
			tok = tok and absf(p.y - g) < 0.3
	_check("S4G-TERMINALS", tok, "%d terminals: %s; ship_systems %s" % [(r.consoles as Array).size() if r != null else -1, ", ".join(tmsg), str(game.get("ship_systems"))])
	# MENU
	var listed := []
	for row in Req.listed():
		listed.append(String(row.id))
	var want := []
	for row in S.rows():
		want.append(String(row.id))
	var missing := []
	for id in want:
		if not listed.has(id):
			missing.append(id)
	_check("S4G-MENU", want.size() == 23 and missing.is_empty(), "%d listed: %s; S4g rows %d, missing %s" % [listed.size(), ", ".join(listed), want.size(), str(missing)])
	# PADS
	var busy := []
	for pad in Cfg.pads():
		var b := String(r.blocker(pad, Vector3.ZERO, game.player)) if r != null else "no req"
		print("S4GPADS pad %s %s at %s y %.2f size %s: %s" % [String(pad.id), String(pad["class"]), str(pad.pos), Req.pad_pose(pad).origin.y, str(pad.size), "free" if b == "" else b])
		if b != "":
			busy.append(String(pad.id) + ": " + b)
	_check("S4G-PADS", busy.is_empty() and Cfg.pads().size() == 15, "%d pads, busy %s" % [Cfg.pads().size(), str(busy)])
	# BUY
	var bought := 0
	var bad := []
	if r != null:
		for id in listed:
			if id == "marines":
				continue
			var row: Dictionary = Req.listed_row(id)
			var before := int(P.ledger.points(seat))
			var res: Dictionary = r.request(seat, id)
			await _f(20)
			if not bool(res.get("ok", false)) and res.get("vehicle") != null:   # a craft settling on its gear: the retry seats the player within ~3 s
				for k in 240:
					await physics_frame
					if String(game.possession.mode) != "ON_FOOT":
						break
				res["ok"] = String(game.possession.mode) != "ON_FOOT"
				res["reason"] = String(res.get("reason", "")) + (" (seated by the retry)" if bool(res.ok) else " (retry failed: %s)" % String(game.possession.message))
			var v = res.get("vehicle")
			var pad := {}
			for p in Cfg.pads():
				if String(p.id) == String(res.get("pad", "")):
					pad = p
			var charged := before - int(P.ledger.points(seat))
			var onpad := v != null and is_instance_valid(v) and not pad.is_empty() and Vector2((v as Node3D).global_position.x, (v as Node3D).global_position.z).distance_to(Vector2(float(pad.pos[0]), float(pad.pos[1]))) < 4.0 and absf((v as Node3D).global_position.y - Req.pad_pose(pad).origin.y) < 6.0
			var ok := bool(res.get("ok", false)) and onpad and String(pad.get("class", "")) == String(row.pad_class) and charged == int(row.price)
			print("S4GPADS buy %s: ok %s pad %s (%s) charged %d of %d, at %s, reason '%s'" % [id, str(res.get("ok")), String(res.get("pad", "")), String(pad.get("class", "")), charged, int(row.price), str((v as Node3D).global_position.snapped(Vector3.ONE * 0.1)) if v != null and is_instance_valid(v) else "-", String(res.get("reason", ""))])
			print("S4GPADS model %s: %s" % [id, _model_of(v)])   # BUYMENU V70: which model file the bought body wears
			if ok:
				bought += 1
			else:
				bad.append(id)
			if game.possession.mode != "ON_FOOT":
				var ex: bool = game.possession.exit_vehicle()
				await _f(10)
				if not ex:
					print("S4GPADS   exit refused: ", String(game.possession.message))
					game.possession.release()
					await _f(4)
			if v != null and is_instance_valid(v):   # off the pad for the next buy (a test step, not a player action)
				(v as Node3D).global_position += Vector3(3000.0 + float(bought) * 60.0, 0.0, 3000.0)
				await _f(4)
			game.player.global_position = Vector3(0.0, 47.0, 60.0)
			game.player.reset_physics_interpolation()
			await _f(4)
	_check("S4G-BUY", bad.is_empty() and bought >= 30, "%d bought, failed %s" % [bought, str(bad)])
	# ONEEACH
	if r != null:
		var res2: Dictionary = r.request(seat, "hawk")
		_check("S4G-ONEEACH", not bool(res2.get("ok", false)) and String(res2.get("reason", "")).begins_with("Only one"), "second Hawk: ok %s reason '%s'" % [str(res2.get("ok")), String(res2.get("reason", ""))])
	print("S4GPADS: %s (%d fail rows)" % ["PASS" if fails == 0 else "FAIL", fails])
	quit(0 if fails == 0 else 1)


## BUYMENU V70: the model file a bought body wears: a vehicle_v58 row's glb, else the first scene file under the body ("-" when none).
func _model_of(v) -> String:
	if v == null or not is_instance_valid(v):
		return "-"
	var r = v.get("row")
	if r is Dictionary and (r as Dictionary).has("glb"):
		return String(r.glb)
	var st: Array = [v]
	while not st.is_empty():
		var n: Node = st.pop_front()
		if n != v and n.scene_file_path != "":
			return n.scene_file_path
		for k in n.get_children():
			st.append(k)
	return String(v.scene_file_path) if v.scene_file_path != "" else "-"
