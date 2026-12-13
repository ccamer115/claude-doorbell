extends SceneTree
## BB1 hover audit probe (CRV17C BB1, cloud, Costa 19:48Z hover ruling). Fiction: a video game. Test code only.
## --actor=list : print every craft in the desert game with its hover facts (no seat).
## --actor=<id> : seat the pilot, lift the craft 80 m, put it in HOVER (dropmode set_mode, the Z key's own call) where it has one, then
##   phase A: Space + W held 10 s (lift + nose down: the hover top speed), phase B: + Shift 5 s (boost in hover). Prints max flat speed per phase,
##   ticks the hover tick flew, which hover model (heavy hoverweight / light), and boost_active ticks.
const G := preload("res://tests/golden/golden_lib.gd")
const RI := preload("res://tools/realinput/ri.gd")
var game: Node3D

func _initialize() -> void:
	for k in ["REACH_DESERTGAME_V66", "REACH_AIRDMG_V66", "REACH_ENGINEDMG_V66", "REACH_FLIGHTDMG_V67", "REACH_CRAFTW1_ROSTER_V66", "REACH_CRAFTW1_V66", "REACH_CRAFTW1_ZONES_V66", "REACH_CRAFTW1_WALK_V66"]:
		if OS.get_environment(k) == "": OS.set_environment(k, "on")
	OS.set_environment("REACH_DESERT_SOLDIERS", "4")
	for k in ["REACH_SURVIVAL_V67", "REACH_SURVCLEAR_V67", "REACH_DROPIN_V67", "REACH_BASEDROP_V67", "REACH_FLYIN_V69", "REACH_S4GSTART_V67"]:
		OS.set_environment(k, "off")
	G.watchdog(self, "hover_audit", 300.0)
	root.size = Vector2i(1280, 720)
	game = (load("res://fps/scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(game)
	_run.call_deferred()

func _facts(c) -> String:
	var BF = load("res://fps/v66/bfflight/flight.gd")
	var L = load("res://fps/v66/bfflight/loader.gd")
	var HW = load("res://fps/v69/hoverweight/hoverweight.gd")
	var CW = load("res://fps/v66/craftw1/loader.gd")
	var dm = c.get("dropmode_v65")
	var id := String(c.get("actor_id"))
	return "id=%s class=%s dropmode=%s nh=%s mode=%s hover_list=%s cw1_hover=%s hover_craft=%s hw_row=%s plane_mode=%s top=%s hover_t_max=%s hover_t_boost=%s" % [id, str(c.get_script().resource_path.get_file()),
		str(dm != null), str(dm.get("nh_v68")) if dm != null else "-", str(dm.get("mode")) if dm != null else "-", str(L.is_hover_aircraft(id)), str(CW.hover(id)),
		str(BF._hover_craft(c)), str(HW.has_method("row") and not (HW.row(id) as Dictionary).is_empty()) if HW.has_method("row") else "?", str(c.plane_mode()) if c.has_method("plane_mode") else "-",
		str((c.tuning as Dictionary).get("maximum", "?")), str((dm.hover_t as Dictionary).get("maximum", "?")) if dm != null else "-", str((dm.hover_t as Dictionary).get("boostMaximum", "?")) if dm != null else "-"]

func _run() -> void:
	await RI.frames(self, 60)
	await RI.tap(self, KEY_ESCAPE, 4)
	await RI.frames(self, 120)
	var want := G.arg("--actor", "list")
	var all: Array = []
	if game.get("dropship") != null: all.append(game.dropship)
	for a in (game.get("aircraft") if game.get("aircraft") != null else []):
		if a != null and is_instance_valid(a) and not all.has(a): all.append(a)
	if want == "list":
		for a in all:
			print("BB1 CRAFT " + _facts(a))
		quit(0)
		return
	var craft = null
	for a in all:
		if String(a.get("actor_id")) == want:
			craft = a
			break
	if craft == null or not bool(game.possession.enter(craft, false)):
		print("BB1 %s RESULT no seat msg=%s can_exit=%s occ=%s" % [want, str(game.possession.get("message")), str(craft.can_exit()) if craft != null else "-", str(craft.get("occupied")) if craft != null else "-"])
		quit(1)
		return
	await RI.frames(self, 20)
	var dm = craft.get("dropmode_v65")
	var xf: Transform3D = craft.global_transform
	xf.origin += Vector3.UP * 80.0
	craft.global_transform = xf
	craft.set("velocity", Vector3.ZERO)
	craft.set("landed", false)
	craft.set("flight_state", "flight")
	craft.reset_physics_interpolation()
	if dm != null:
		dm.set_mode(craft, "hover", "bb1")
	await RI.frames(self, 10)
	print("BB1 %s after-hover " % want + _facts(craft))
	var FH = load("res://fps/vehicles/flight_hover.gd")
	var HW = load("res://fps/v69/hoverweight/hoverweight.gd")
	var res := {}
	for ph in ["A", "B"]:
		RI.key(KEY_SPACE, true)
		RI.key(KEY_W, true)
		if ph == "B":
			RI.key(KEY_SHIFT, true)
		var n := 600 if ph == "A" else 300
		var vmax := 0.0
		var hov := 0
		var heavy := 0
		var bst := 0
		for i in n:
			await physics_frame
			var v: Vector3 = craft.velocity if craft.get("velocity") is Vector3 else Vector3.ZERO
			vmax = maxf(vmax, Vector2(v.x, v.z).length())
			if FH.flies(craft): hov += 1
			if HW.active(craft): heavy += 1
			if bool(craft.get("boost_active")): bst += 1
		res[ph] = [vmax, hov, heavy, bst, n]
		print("BB1 %s phase %s ticks %d hover_ticks %d heavy_ticks %d boost_ticks %d max_flat_mps %.1f y %.0f plane_mode %s" % [want, ph, n, hov, heavy, bst, vmax, craft.global_position.y, str(craft.plane_mode())])
	RI.release_all([KEY_SPACE, KEY_W, KEY_SHIFT])
	print("BB1 %s RESULT hoverA %d/%d heavy %d capA %.1f boostB %d/%d capB %.1f" % [want, res.A[1], res.A[4], res.A[2], res.A[0], res.B[3], res.B[4], res.B[0]])
	quit(0)
