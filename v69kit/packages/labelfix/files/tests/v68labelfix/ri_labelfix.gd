extends SceneTree
## LABELFIX in-game gauge (#118): real desert game, map opened with M through the real input path, three lost enemy groups put into the map's own contact
## memory right at the player (so their LAST SEEN labels would sit on YOU), then the real overlay draw is read back from LabelFix.last.
## PASS = the plan was drawn (has YOU, 3 labels) and 0 boxes overlap. OFF arm = FAIL (no plan drawn, old offsets overlap). LABELFIX_CONTROL=nomove = red. Fiction: a video game.
const RI := preload("res://tools/realinput/ri.gd")
const DW := preload("res://tests/v67surv/dropin_wait.gd")
const LF := preload("res://fps/v68/labelfix/labelfix.gd")
var game

func _initialize():
	root.size = Vector2i(1600, 900)
	game = (load("res://fps/scenes/main.tscn") as PackedScene).instantiate()
	DW.quiet(game)
	root.add_child(game)
	_run.call_deferred()


func _run():
	LF.control = OS.get_environment("LABELFIX_CONTROL")
	var EscL = load("res://fps/v59/escmenu/loader.gd")
	var wm := 0
	while not EscL.menu_open() and wm < 1800:
		await RI.frames(self, 10)
		wm += 10
	var taps := 0
	while EscL.menu_open() and taps < 4:
		await RI.tap(self, KEY_ESCAPE, 4)
		await RI.frames(self, 30)
		taps += 1
	if bool(game.get("paused")):
		load("res://tests/v66common/unpause_v66.gd").unpause(game)
	print("LABELFIX start: menu %d frames, %d taps; %s" % [wm, taps, await DW.clear(self, game)])
	await RI.frames(self, 120)
	await RI.tap(self, KEY_M, 4)
	await RI.frames(self, 30)
	var TM = load("res://fps/v66/desert/tacmap.gd")
	var t3 = TM.active.tm3d if TM.active != null else null
	if t3 == null or not bool(t3.is_open):
		print("LABELFIX-INGAME FAIL (3D map not open: t3 %s)" % str(t3))
		quit()
		return
	var p: Vector3 = game.player.global_position
	var c = t3.contacts
	for i in 3:
		c.groups["lfx_%d" % i] = {"vis": false, "seen_t": float(t3.clock) - 2.0, "lx": p.x + float(i) * 2.0, "lz": p.z, "ping_t": -1e9, "n_vis": 0}
	LF.last = null
	await RI.frames(self, 20)
	var drawn = LF.last
	var ok := drawn != null and bool(drawn.has_you) and (drawn.ls as Array).size() == 3
	var n := LF.overlaps(drawn) if drawn != null else -1
	if drawn == null:   # OFF: measure the old fixed offsets at the same spots (what the screen shows)
		var font := ThemeDB.fallback_font
		var me: Vector2 = t3._to_screen(Vector3(p.x, t3._ground_h(p.x, p.z) * t3.vex, p.z))
		var old := {"you": LF.box(font, "YOU", me + Vector2(0, 26), 11), "ls": [], "dia": [], "has_you": true}
		for i in 3:
			var q: Vector2 = t3._to_screen(Vector3(p.x + float(i) * 2.0, t3._ground_h(p.x + float(i) * 2.0, p.z) * t3.vex, p.z))
			old.ls.append(LF.box(font, "LAST SEEN", q + Vector2(0, 22), 9))
		n = LF.overlaps(old)
		print("LABELFIX old offsets: %d overlaps (YOU %s, first LAST SEEN %s)" % [n, str(old.you), str(old.ls[0])])
	else:
		print("LABELFIX plan: YOU %s  LAST SEEN %s  diamonds %d" % [str(drawn.you), str(drawn.ls), (drawn.dia as Array).size()])
	ok = ok and n == 0
	print("LABELFIX-INGAME %s (plan drawn %s, overlaps %d, control %s)" % ["PASS" if ok else "FAIL", str(drawn != null), n, LF.control if LF.control != "" else "none"])
	quit()
