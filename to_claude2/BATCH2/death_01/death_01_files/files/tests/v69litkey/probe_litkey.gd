## LITKEY flash gauge (13 Dec 2026, ship-death hitch lane). Test code only, no game switch. Fiction: a video game.
## Question it answers: the first time a blast-sized omni light lands on a view, does the frame stall (materials building their "lit" shader program)?
##   windowed:  godot --path . --resolution 1600x900 --script res://tests/v69litkey/probe_litkey.gd -- flash
##              three camera sites; at each: settle, 20 quiet frames (median), FLASH 1 = a 121.5 m omni light for 3 frames (judged), then FLASH 2 at the
##              same spot (control: everything it lights was already lit once, so it must be clean in every tree).
##              RED (rc 1) = any FLASH 1 frame more than LK_BAR_MS (default 50) over the site's quiet median.
##   headless:  godot --headless --path . --script res://tests/v69litkey/probe_litkey.gd -- held
##              only for the optional hold light (death_01 step C): GREEN when the light is in the desert, visible, zero energy, covering the map.
## rc 2 = INVALID (no desert, watchdog, bad args). Cloud (Mesa llvmpipe): frame times there mean nothing; count shader builds with MESA_GLSL=dump
## (13 Dec, main 3369a934: 0 programs built in all six flashes, so a blast light alone was not the cause of the death hitch at these views).
extends SceneTree

const Wait := preload("res://tests/v67surv/dropin_wait.gd")
const Ter := preload("res://sim/v66/desert/terrain.gd")
const HOLD_NAME := "LitKeyHold"
const SITES := [   # [look-at x, look-at z, camera offset]
	[0.0, 0.0, Vector3(120, 70, 180)],         # Firebase Anvil from the south-east
	[-15.0, 125.0, Vector3(-150, 55, -110)],   # the base guns and the pads from the north-west
	[302.0, 264.0, Vector3(85, 78, 125)],      # RB-A19's crash site
]
var mode := ""
var game
var cam: Camera3D
var prev := 0
var gaps: Array = []
var done := false
var bar_us := 50000


func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	mode = args[0] if args.size() == 1 else ""
	if mode not in ["flash", "held"] or (mode == "flash" and DisplayServer.get_name() == "headless"):
		_end(2, "INVALID need <flash (windowed) | held>")
		return
	if OS.get_environment("LK_BAR_MS") != "":
		bar_us = int(float(OS.get_environment("LK_BAR_MS")) * 1000.0)
	seed(190012)
	var doc = JSON.parse_string(FileAccess.get_file_as_string("res://data/ui/tests_menu_v59.json"))
	var found := false
	for r in load("res://tests/v67net/net_row.gd")._rows(doc):
		if String(r.get("id", "")) == "v66_desert_play_medium":
			found = true
			for k in r.env:
				OS.set_environment(String(k), String(r.env[k]))
	if not found:
		_end(2, "INVALID medium row missing")
		return
	root.size = Vector2i(1600, 900)
	game = (load("res://fps/scenes/main.tscn") as PackedScene).instantiate()
	Wait.quiet(game)
	root.add_child(game)
	create_timer(float(OS.get_environment("LK_WATCHDOG_S")) if OS.get_environment("LK_WATCHDOG_S") != "" else 600.0, true, false, true).timeout.connect(_end.bind(2, "INVALID watchdog"))
	_run.call_deferred()


func _end(rc: int, line: String) -> void:
	if done:
		return
	done = true
	print("LK RESULT ", line)
	quit(rc)


func _hold() -> OmniLight3D:
	var k: Node = game.find_child(HOLD_NAME, true, false)
	return k as OmniLight3D if k is OmniLight3D else null


func _held() -> bool:
	var k := _hold()
	return k != null and k.is_visible_in_tree() and k.light_energy == 0.0 and k.omni_range >= 20000.0 and not k.shadow_enabled


func _post() -> void:
	var now := Time.get_ticks_usec()
	if prev > 0:
		gaps.append(now - prev)
	prev = now


func _frames(n: int) -> Array:
	gaps = []
	prev = 0
	while gaps.size() < n:
		await process_frame
	return gaps.slice(0, n)


func _run() -> void:
	for i in 20:
		await process_frame
	while load("res://client/v60/loadscreen/loadscreen.gd").active():
		await process_frame
	load("res://tests/v66common/unpause_v66.gd").unpause(game)
	print("LK drop ", await Wait.clear(self, game))
	if not game.desert_v66:
		_end(2, "INVALID not the desert")
		return
	if mode == "flash":
		while not load("res://fps/v66/wfxwarm/warm.gd").done or game.has_node("VulghostLateRound"):
			await process_frame
	for i in 120:
		await process_frame
	var held := _held()
	print("LK START mode=", mode, " held=", held, " bar_us=", bar_us)
	if mode == "held":
		_end(0 if held else 1, ("GREEN" if held else "RED") + " held=" + str(held))
		return
	# quiet stage, like RB-A19: stop the command, camera and wave drivers; keep every visual node and the renderer live
	game.set_physics_process(false)
	game.set_process(false)
	var sv = load("res://fps/v67/survival/surv.gd").get_for(game)
	if sv != null:
		sv.set_physics_process(false)
	cam = Camera3D.new()
	root.add_child(cam)
	cam.far = 3500.0
	cam.make_current()
	RenderingServer.frame_post_draw.connect(_post)
	var worst := 0
	var worst2 := 0
	for si in SITES.size():
		var s: Array = SITES[si]
		var at := Vector3(s[0], Ter.height_at(s[0], s[1]) + 2.0, s[1])
		cam.global_position = at + (s[2] as Vector3)
		cam.look_at(at, Vector3.UP)
		await _frames(30)   # settle: whatever is new in this view draws for the first time here (not judged)
		var base: Array = await _frames(20)
		base.sort()
		var med: int = base[10]
		for k in [1, 2]:
			var lamp := OmniLight3D.new()
			lamp.shadow_enabled = false
			lamp.omni_range = 121.5   # CFX-01 crash blast light (pelican tier)
			lamp.light_energy = 6.0
			lamp.light_color = Color(1.0, 0.6, 0.28)
			game.add_child(lamp)
			lamp.global_position = at + Vector3.UP * 8.0
			print("LK FLASH site=", si, " n=", k, " begin")
			var fl: Array = await _frames(3)
			lamp.queue_free()
			var mx: int = fl.max()
			var ex: int = maxi(0, mx - med)
			if k == 1:
				worst = maxi(worst, ex)
			else:
				worst2 = maxi(worst2, ex)
			print("LK FLASH site=", si, " n=", k, " end median_us=", med, " frames_us=", fl, " excess_us=", ex)
			await _frames(10)
	var red := worst > bar_us
	_end(1 if red else 0, "%s held=%s worst_first_flash_excess_us=%d worst_second_flash_excess_us=%d bar_us=%d" % ["RED" if red else "GREEN", str(held), worst, worst2, bar_us])
