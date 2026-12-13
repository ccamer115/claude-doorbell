extends SceneTree
## BOOSTFIGHTER real-path probe (CRV17C LAPTOP_DIFF, cloud). Fiction: a video game. Test code only.
## --actor=banshee: Space 5 s, Space + W (--wfr ticks) to build speed in HOVER, Z, W, W + Shift.
## Unlike boostprobe.gd (warped 80 m up, set into FLIGHT), this flies the real way with real keys only:
##   --actor=banshee : Space held 5 s (the takeoff, ends in HOVER), tap Z (FLIGHT), W 4 s, then W + Shift 4 s.
##   --actor=longsword : W held (the takeoff roll), mouse pulled up at rotation, W 12 s, then W + Shift 4 s.
## Every 15 ticks: the gates of flight_plane.gd:132 and the boost_active the tick ended with.
## Laptop fixes (L0 21:33Z): out of the start Pelican first (exit_vehicle), the player put at the craft's board_anchor, awaiting_release cleared after
## boarding, and the game unpaused whenever focus loss paused it (each tick).
const G := preload("res://tests/golden/golden_lib.gd")
const RI := preload("res://tools/realinput/ri.gd")
var game: Node3D
var craft
var tick := 0
var on_n := 0
var sh_n := 0

func _initialize() -> void:
	for k in ["REACH_DESERTGAME_V66", "REACH_AIRDMG_V66", "REACH_ENGINEDMG_V66", "REACH_FLIGHTDMG_V67", "REACH_CRAFTW1_ROSTER_V66", "REACH_CRAFTW1_V66", "REACH_CRAFTW1_ZONES_V66", "REACH_CRAFTW1_WALK_V66"]:
		if OS.get_environment(k) == "": OS.set_environment(k, "on")
	OS.set_environment("REACH_DESERT_SOLDIERS", "4")
	for k in ["REACH_SURVIVAL_V67", "REACH_SURVCLEAR_V67", "REACH_DROPIN_V67", "REACH_BASEDROP_V67", "REACH_FLYIN_V69", "REACH_S4GSTART_V67"]:
		OS.set_environment(k, "off")
	G.watchdog(self, "realpath", 400.0)
	root.size = Vector2i(1280, 720)
	game = (load("res://fps/scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(game)
	_run.call_deferred()

func _line(ph: String) -> void:
	var c = craft
	var dm = c.get("dropmode_v65")
	var rt = c.get_meta("rt69") if c.has_meta("rt69") else {}
	var bo = c.get_meta("bo69") if c.has_meta("bo69") else {}
	var cmd: Dictionary = game.call("_controlled_cmd") if game.has_method("_controlled_cmd") else {}
	print("RP %s t=%d %s pm=%s dm=%s fs=%s occ=%s thr=%.2f en=%s chg=%.2f rdy=%s brake=%s crawl=%s boostkey=%s cmdboost=%s ACT=%s crash=%s y=%.0f spd=%.0f rt_roll=%s bo_phase=%s msg='%s'" % [String(c.actor_id), tick, ph,
		str(c.plane_mode()), str(dm.get("mode")) if dm != null else "-", str(c.flight_state), str(c.occupied), float(c.throttle), str((c.tuning as Dictionary).get("boostEnabled", "?")),
		float(c.boost_charge), str(c.boost_ready), str(Input.is_action_pressed("brake")), str(c.get("crash_state")), str(Input.is_action_pressed("boost")), str(cmd.get("boost", "?")),
		str(c.boost_active), str(c.get("crash_state")), c.global_position.y, float(c.get("plane_speed")), str((rt as Dictionary).get("roll", "-")), str((bo as Dictionary).get("phase", "-")), String(c.get("flight_message")).left(50)])

func _unpause() -> void:   # laptop: the game pauses on focus loss (demo.gd:585); a windowed rig run is never focused
	if bool(game.get("paused")):
		game.set_paused(false)
		load("res://tests/v66common/unpause_v66.gd").close_menus(game)
		print("RP REPAUSE t=%d" % tick)

func _frames(n: int, ph: String) -> void:
	for i in n:
		_unpause()
		await physics_frame
		tick += 1
		if ph == "shift":
			sh_n += 1
			if bool(craft.boost_active): on_n += 1
		if tick % 15 == 0:
			_line(ph)

func _run() -> void:
	await RI.frames(self, 60)
	await RI.tap(self, KEY_ESCAPE, 4)
	await RI.frames(self, 120)
	var want := G.arg("--actor", "banshee")
	var all: Array = []
	if game.get("dropship") != null: all.append(game.dropship)
	for a in (game.get("aircraft") if game.get("aircraft") != null else []):
		if a != null and is_instance_valid(a) and not all.has(a): all.append(a)
	for a in all:
		if String(a.get("actor_id")) == want:
			craft = a
	if craft != null and game.possession.seat != null and game.possession.seat != craft:   # laptop: the desert start seats the player in the start Pelican
		var s0 = game.possession.seat
		print("RP out of the start seat %s: %s" % [str(s0.get("actor_id")), str(game.possession.exit_vehicle())])
		await RI.frames(self, 10)
	if craft != null:
		game.player.global_position = (craft as Node3D).to_global(craft.board_anchor)   # at the craft's own door (the enter reach)
		if game.player.get("velocity") is Vector3:
			game.player.velocity = Vector3.ZERO
		await RI.frames(self, 3)
	if craft == null or not bool(game.possession.enter(craft, false)):
		print("RP FAIL no seat in %s" % want)
		quit(1)
		return
	await RI.frames(self, 20)
	game.set("awaiting_release", false)   # laptop: the seat-entry key latch empties cmd while a key is held after boarding (no key is held here)
	_unpause()
	_line("seated")
	if want == "banshee" or want == "space_banshee":
		RI.key(KEY_SPACE, true)
		await _frames(int(G.arg("--sp", "300")), "space")
		RI.key(KEY_W, true)   # Space held: nose down, build speed past the stall in HOVER
		await _frames(int(G.arg("--wfr", "150")), "spacew")
		RI.key(KEY_W, false)
		RI.key(KEY_SPACE, false)
		await RI.tap(self, KEY_Z, 4)
		tick += 4
		await _frames(30, "afterZ")
		RI.key(KEY_W, true)
		await _frames(int(G.arg("--wz", "240")), "w")
	else:
		RI.key(KEY_W, true)
		var pulled := false
		for i in 1200:
			await _frames(1, "roll")
			if not pulled and float(craft.get("plane_speed")) > float(G.arg("--rot", "70")):
				pulled = true
				RI.look_over(self, Vector2(0, -260), 40)
			if pulled and craft.global_position.y > 60.0:
				break
		await _frames(120, "w")
	RI.key(KEY_SHIFT, true)
	await _frames(240, "shift")
	RI.release_all([KEY_SPACE, KEY_W, KEY_SHIFT])
	print("RP RESULT %s boost_active on %d of %d Shift ticks" % [want, on_n, sh_n])
	quit(0)
