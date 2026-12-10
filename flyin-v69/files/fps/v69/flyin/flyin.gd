## V69 FLYIN (flyin_v69): the survival run opens with the PLAYER flying the Drawbridge in to Firebase Anvil (Costa 10 Dec 02:18Z: "confirmed on the
## fly it yourself drop in"; 6 Dec: dropships fly real flight). It replaces the V67 drop-in cutscene's scripted shot (dropin_v67) when ON.
##
## What happens (every number is a guess in data/v69/flyin.json, for Costa to rule on):
##   1 The opening menu closes. The player is already in the pilot seat of the real Drawbridge (actor "pelican", the one parked on Anvil's air pad),
##     out over the desert (start_dist_m from the pad on approach_bearing_deg, start_agl_m up), nose on Anvil, at start_mps, in FLIGHT mode.
##     From here it is the game's own flight: its own controller, its own keys, stall flight / boost / crash rules as switched. No assists, no rails.
##   2 A pad marker (pad_marker) shows where Anvil is and how far. A short hint line says the keys.
##   3 When the craft comes within drop_trigger_m of the pad (or drop_latest_s passes), Firebase Anvil drops out of the sky in front of the player
##     (the V67 base drop, basedrop_v67, its own pieces and timings). Within finish_by_m everything is forced home so the pad has collision to land on.
##   4 The player lands anywhere (Space, the game's own landing) and presses E: the run clock starts (holding() goes false).
##   CRASH (crash_mode): "wreck" = the player stands up beside the wreck and the run starts there; "base" = the player is put at the base spawn;
##     "retry" = the fly-in starts again from the top (at most retry_max times, then "wreck").
##   CAP: after cap_s the run clock starts anyway (the player keeps flying; nothing is moved).
##   start_mode "pad": the player starts seated on the pad (later runs, Costa's Q2 option); the clock starts at E out, or at cap_s.
## Six players: the host flies. A joiner plays no fly-in of its own (fps/v67/net) and waits at the base spawn until the host's fly-in is done
## (net world.gd reads this node as "DropInV67": state, spawn_at, _spawn_point()). Riders in the bay need network seats: not built.
## OFF: nothing here runs; dropin_v67 / basedrop_v67 play as before. Fiction: a video game.
extends Node

const FL := preload("res://fps/v69/flyin/loader.gd")
const DL := preload("res://fps/v67/dropin/loader.gd")
const BaseDrop := preload("res://fps/v67/dropin/basedrop.gd")
const Terrain := preload("res://sim/v66/desert/terrain.gd")

var game: Node = null
var host: Node = null
var state := "wait"              ## wait | play | done   (the names net world.gd and the probes read on "DropInV67")
var phase := ""                  ## fly | crashed | out | cap | fallback
var t := 0.0
var craft: Node3D = null
var home := Transform3D.IDENTITY
var start_xf := Transform3D.IDENTITY
var player_start := Vector3.ZERO
var spawn_at := Vector3.ZERO     ## the base spawn (net joiners go here)
var spawn_how := ""
var drop: BaseDrop = null
var drop_on := false
var drop_started := false
var drop_t := -1.0
var crash_t := -1.0
var retries := 0
var outcome := ""                ## landed | crash-wreck | crash-base | crash-dead | cap | pad-out | no-craft | no-seat
var overlay: CanvasLayer = null
var marker: Label = null
var hint: Label = null
var fade: ColorRect = null
var control_given_t := -1.0
## gauge / perf sensors
var seated_at_start := false
var start_speed := 0.0
var start_dist := 0.0
var start_agl := 0.0
var box_top := INF               ## the top of the state guard's flight box (game.exterior.bounds); a craft above it is stopped by the guard
var min_pad_m := 1e9
var flown_m := 0.0
var last_pos := Vector3.ZERO
var paused_ticks := 0
var tick_us_sum := 0
var tick_us_max := 0
var arm_us := -1                ## the base drop's collect + arm (second tick)
var begin_us := 0               ## the first tick's cost (the seat, the move, collecting and arming the base drop): on the fade-in's black frame
var ticks := 0
var gone_ticks := 0
var log_lines: PackedStringArray = []


static func on() -> bool:
	return FL.flag("flyin_v69")


## Called from dropin.gd start() (one hook there): the node is named "DropInV67" so net world.gd and the survival / crashobj holding() checks keep working.
static func start(g: Node, desert_node: Node) -> Node:
	if not on() or g == null:
		return null
	var n = load("res://fps/v69/flyin/flyin.gd").new()
	n.name = "DropInV67"
	n.game = g
	n.host = desert_node
	g.set_meta("dropin_v67_state", "wait")
	g.set_meta("flyin_v69", true)
	g.get_tree().root.add_child.call_deferred(n)
	return n


func _ready() -> void:
	process_physics_priority = -100


func _say(s: String) -> void:
	log_lines.append(s)
	print("FLYIN " + s)


func _physics_process(dt: float) -> void:
	if game == null or not is_instance_valid(game) or host == null or not is_instance_valid(host):
		queue_free()
		return
	if state == "done":
		if drop != null and not drop.finished and not (bool(game.get("paused")) or get_tree().paused):
			drop.prewarm(get_viewport().get_camera_3d())
			drop.tick(dt)   # the base keeps dropping after the hand-over (a crash far out): no forced restore all at once
			return
		gone_ticks += 1
		if gone_ticks > 1800:
			queue_free()   # 30 s after the hand-over (gauges read it)
		return
	if bool(game.get("paused")) or get_tree().paused:
		if state == "play":
			paused_ticks += 1
		return   # the opening menu / Esc menu holds the world: the fly-in clock waits too
	var us0 := Time.get_ticks_usec()
	if state == "wait":
		_begin()
		begin_us = Time.get_ticks_usec() - us0
		if state != "play":
			return
		return   # the first tick only starts it (the fade is black)
	t += dt
	_tick(dt)
	var us := Time.get_ticks_usec() - us0
	tick_us_sum += us
	tick_us_max = maxi(tick_us_max, us)
	ticks += 1


# ---- start -----------------------------------------------------------------------------------------------------------------------------------------------

func _begin() -> void:
	state = "play"
	phase = "fly"
	game.set_meta("dropin_v67_state", "play")
	player_start = (game.player as Node3D).global_position
	spawn_at = _spawn_point()
	craft = _find_craft()
	if craft == null:
		_say("no free Drawbridge (actor %s) at the base: the run starts at the base spawn" % String(FL.value("craft_actor", "pelican")))
		_finish("no-craft", true)
		return
	_bring_out()   # survclear_v67 put every parked craft away (hidden, no collision, not processed) at a pool slot: back on, and onto the pad
	home = craft.global_transform
	drop_on = DL.flag("basedrop_v67") and FL.value("base_drop", true) == true   # collected and armed on the next tick (the first tick is the seat and the move; both on the black fade)
	if not _seat_and_launch():
		_finish("no-seat", true)
		return
	_build_overlay()
	_say("start: %s, %s, %.0f m from the pad, %.0f m up (world %.0f m, box top %.0f m), %.0f m/s, base drop %s" % [String(craft.name), String(FL.value("start_mode", "air")),
		start_dist, start_agl, craft.global_position.y, box_top, start_speed, "to arm" if drop_on else "off"])


## The seat first, on the pad (the game's own seat entry, the mechanics E calls), then the craft goes to its start in the air.
func _seat_and_launch() -> bool:
	var pos = game.get("possession")
	if pos == null:
		return false
	if FL.control() == "noseat":
		return true   # RED CONTROL: nobody in the seat (the craft is not moved either)
	if pos.seat != null and pos.seat != craft:
		pos.exit_vehicle()
	if pos.seat != craft:
		_place_body(craft.to_global(craft.board_anchor), 0.0)   # the body at the door: the seat entry asks for a body near it
		if not bool(pos.enter(craft, false)):
			# A craft parked at load is not ticked by the desert's idle rule, so its supports are stale (support_count 0) and the seat entry reads it as
			# "not landed". The fly-in owns this one seat: it takes it with the seat entry's own mechanics (fps/systems/possession.gd enter()).
			_say("seat entry refused ('%s', supports %d): taking the pilot seat directly" % [String(pos.message), int(craft.support_count()) if craft.has_method("support_count") else -1])
			if bool(craft.get("occupied")) or pos.mode != "ON_FOOT":
				return false
			pos.seat = craft
			craft.occupied = true
			pos.mode = craft.kind
			game.player.set_active(false)
			game.player.global_transform = craft.seat_anchor.global_transform
			game.cancel_inputs()
			game.select_controlled_camera()
			pos.message = "Seat secured"
	seated_at_start = pos.seat == craft and String(pos.mode) == "DROPSHIP"
	craft.set_meta("desert_still_v66", 0)   # the idle rule must tick it from the first frame
	craft.set("paused", false)
	if String(FL.value("start_mode", "air")) == "pad":
		start_dist = 0.0
		start_agl = 0.0
		start_speed = 0.0
		last_pos = craft.global_position
		return true
	if FL.control() == "nofly":
		return true   # RED CONTROL: seated, but the craft never leaves its pad
	var b := deg_to_rad(float(FL.value("approach_bearing_deg", 225.0)))
	var out := Vector3(sin(b), 0, -cos(b))   # bearing clockwise from north (-z): 225 = south-west
	var d := float(FL.value("start_dist_m", 3600.0))
	var Edge = load("res://fps/v66/vehsweep/edge.gd")   # v1.2: never start past the battle line (10 s later the Super MAC hunt starts): pulled in to edge_margin_m inside it
	var margin := float(FL.value("edge_margin_m", 300.0))
	while d > 500.0 and float(Edge.beyond(home.origin + out * d)) > -margin:
		d -= 50.0
	var p := home.origin + out * d
	var g := _ground(p.x, p.z, home.origin.y)
	var top := g
	for k in range(1, 9):   # the start keeps start_agl_m over the highest ground on the first 800 m of the way in
		var q := p - out * (100.0 * k)
		top = maxf(top, _ground(q.x, q.z, g))
	p.y = maxf(top, home.origin.y) + float(FL.value("start_agl_m", 300.0))
	box_top = _box_top()
	var ceil_m := float(FL.value("ceiling_m", 0.0))
	if ceil_m > box_top and game.get("exterior") != null:   # raise the state guard's flight box (desert_game_node: y -800 .. 7,200 m) to the asked ceiling
		var bb: AABB = game.exterior.bounds
		game.exterior.bounds = AABB(bb.position, Vector3(bb.size.x, ceil_m - bb.position.y, bb.size.z))
		_say("flight box top raised %.0f -> %.0f m" % [box_top, ceil_m])
		box_top = ceil_m
	if String(FL.value("start_alt_mode", "top")) == "top" and box_top < INF:   # Costa 10 Dec 11:44Z: "spawn all the way up ... coming from orbit"
		p.y = maxf(p.y, box_top - float(FL.value("start_top_margin_m", 200.0)))
	var yaw := atan2(out.x, out.z)   # nose (-z) toward the pad: -basis.z = -out
	var pitch := deg_to_rad(float(FL.value("start_pitch_deg", -3.0)))
	var basis := Basis.from_euler(Vector3(pitch, yaw, 0.0))
	start_xf = Transform3D(basis, p)
	var dm = craft.get("dropmode_v65")
	if dm != null and dm.has_method("set_mode"):
		dm.set_mode(craft, "flight", "fly-in")
	craft.global_transform = start_xf
	start_speed = float(FL.value("start_mps", 115.0))
	craft.set("velocity", -basis.z * start_speed)
	craft.set("landed", false)
	craft.set("flight_state", "flight")
	craft.set("plane_speed", start_speed)
	var t_max := maxf(1.0, float((craft.get("tuning") as Dictionary).get("maximum", 225.0))) if craft.get("tuning") is Dictionary else 225.0
	craft.set("throttle", clampf(float(FL.value("start_throttle", 0.0)) if float(FL.value("start_throttle", 0.0)) > 0.0 else start_speed / t_max, 0.0, 1.0))
	craft.reset_physics_interpolation()
	if game.get("possession") != null and game.possession.seat == craft:
		(game.player as Node3D).global_transform = craft.get("seat_anchor").global_transform
		(game.player as Node3D).reset_physics_interpolation()
	start_dist = Vector2(p.x - home.origin.x, p.z - home.origin.z).length()
	start_agl = p.y - _ground(p.x, p.z, p.y)
	last_pos = p
	return true


# ---- every tick ------------------------------------------------------------------------------------------------------------------------------------------

func _tick(dt: float) -> void:
	var pos = game.get("possession")
	var alive := craft != null and is_instance_valid(craft)
	if alive:
		if bool(craft.get("occupied")):
			craft.set_meta("desert_still_v66", 0)
		flown_m += last_pos.distance_to(craft.global_position) if last_pos.distance_to(craft.global_position) < 500.0 else 0.0
		last_pos = craft.global_position
		min_pad_m = minf(min_pad_m, Vector2(craft.global_position.x - home.origin.x, craft.global_position.z - home.origin.z).length())
	if drop_on and drop == null and arm_us < 0:
		var a0 := Time.get_ticks_usec()
		drop = BaseDrop.new()
		if drop.collect(game, host) == 0:
			drop = null
		else:
			drop.arm()   # every building waits up in the sky, hidden, until the craft comes in range
		arm_us = Time.get_ticks_usec() - a0
		_say("base drop armed: %d pieces in %d us" % [drop.pieces.size() if drop != null else 0, arm_us])
		return
	# the base drop: in range (or late), then forced home before the pad is needed
	if drop != null:
		var near := min_pad_m
		if not drop_started and (near <= float(FL.value("drop_trigger_m", 1600.0)) or t >= float(FL.value("drop_latest_s", 45.0))):
			drop_started = true
			drop_t = t
			_say("base drop at %.1f s, %.0f m from the pad" % [t, near])
		if drop_started and not drop.finished:
			var cam := get_viewport().get_camera_3d()
			drop.prewarm(cam)
			drop.tick(dt)
			if near <= float(FL.value("finish_by_m", 350.0)) and not drop.finished:
				drop.finish_now()
				_say("base drop forced home at %.0f m (the pad must have collision to land on)" % near)
	_marker()
	_hint_fade()
	if FL.control() == "nohand":
		return   # RED CONTROL: the clock is never handed over
	# a crash: the wreck, the base or a retry
	if phase == "fly" and (_crashed() or _player_dead()):
		phase = "crashed"
		crash_t = t
		_say("crash at %.1f s (%s), %.0f m from the pad" % [t, _crash_why(), min_pad_m])
	if phase == "crashed":
		if FL.control() == "nocrash":
			return   # RED CONTROL: a crash is seen but never handed over
		if _player_dead():
			_finish("crash-dead", false)   # the game's own death / respawn takes it from here
			return
		if t - crash_t >= float(FL.value("crash_settle_s", 2.5)):
			_after_crash()
			return
	# the player got out (landed, or bailed out): the run starts (a crash or a death is caught above first)
	var seated: bool = pos != null and alive and pos.seat == craft
	if phase == "fly" and not seated and pos != null and String(pos.mode) == "ON_FOOT" and (seated_at_start or FL.control() == "noseat"):
		if FL.control() != "noseat" or t > 0.5:
			_finish("pad-out" if String(FL.value("start_mode", "air")) == "pad" else "landed", false)
			return
	if t >= float(FL.value("cap_s", 240.0)):
		_finish("cap", false)


func _crashed() -> bool:
	if craft == null or not is_instance_valid(craft):
		return true
	var AD = load("res://fps/v66/crash/airdmg.gd")
	if AD.down(craft) or (AD.disabled(craft) and float(craft.global_position.y - _ground(craft.global_position.x, craft.global_position.z, 0.0)) < 6.0 and (craft.get("velocity") as Vector3).length() < 3.0):
		return true
	if load("res://fps/v58/vehdmg_v58.gd").wrecked(craft):
		return true
	if load("res://fps/v66/vehsweep/exit.gd").locked(craft) and (craft.get("velocity") as Vector3).length() < 3.0:
		return true   # a crash-landing locks the seat (vehsweep): nothing gets the player out, so the fly-in does
	if craft.has_meta("cr66") and String((craft.get_meta("cr66") as Dictionary).get("state", "ok")) in ["down", "gone"]:
		return true
	return false


func _crash_why() -> String:
	if craft == null or not is_instance_valid(craft):
		return "craft gone"
	return "airdmg %s, crash_state '%s'" % [String(load("res://fps/v66/crash/airdmg.gd").state(craft)), String(craft.get("crash_state"))]


func _player_dead() -> bool:
	if load("res://fps/v66/c1/deathcam.gd").running(game):
		return true
	var v = game.get("vitals")
	return v != null and float(v.health) <= 0.0


func _after_crash() -> void:
	var mode := String(FL.value("crash_mode", "wreck"))
	if mode == "retry" and retries < int(FL.value("retry_max", 2)) and craft != null and is_instance_valid(craft) and not load("res://fps/v58/vehdmg_v58.gd").wrecked(craft):
		retries += 1
		_say("retry %d" % retries)
		_force_on_foot(spawn_at)
		var cr = craft
		cr.global_transform = home
		if cr.has_meta("cr66"):
			cr.remove_meta("cr66")   # a fresh hull for the retry (the airdmg state is made again on first damage)
		cr.set("crash_state", "")
		cr.set("velocity", Vector3.ZERO)
		phase = "fly"
		crash_t = -1.0
		_seat_and_launch()
		return
	if mode == "base":
		_force_on_foot(spawn_at)
		_finish("crash-base", false)
		return
	_force_on_foot(_beside_wreck())
	_finish("crash-wreck", false)


## A clear spot on the ground beside the wreck (upwind of nothing: just the side with the lowest ground under it, wreck_side_m out).
func _beside_wreck() -> Vector3:
	var c := craft.global_position if craft != null and is_instance_valid(craft) else last_pos
	var side := float(FL.value("wreck_side_m", 9.0))
	var best := Vector3.ZERO
	var best_y := INF
	for k in 8:
		var a := TAU * float(k) / 8.0
		var q := c + Vector3(cos(a), 0, sin(a)) * side
		var gy := _ground(q.x, q.z, c.y)
		if gy < best_y:
			best_y = gy
			best = Vector3(q.x, gy, q.z)
	var space := (game.player as Node3D).get_world_3d().direct_space_state
	var rq := PhysicsRayQueryParameters3D.create(best + Vector3.UP * 30.0, best - Vector3.UP * 5.0, 1)
	var hit := space.intersect_ray(rq)
	if not hit.is_empty():
		best = hit.position
	return best + Vector3.UP * 0.2


## The game's own E-out first; when the crash lock refuses it (vehsweep: a crash-landing locks the seat), the seat is let go the way possession does it.
func _force_on_foot(at: Vector3) -> void:
	var pos = game.get("possession")
	if pos == null:
		return
	if pos.seat != null and String(pos.mode) != "ON_FOOT":
		var s = pos.seat
		if not bool(pos.exit_vehicle()):
			if is_instance_valid(s):
				s.occupied = false
			pos.seat = null
			pos.mode = "ON_FOOT"
			if game.player.has_method("set_active"):
				game.player.set_active(true)
	_place_body(at, (game.player as Node3D).rotation.y)
	var p = game.get("player")
	if p != null and p.get("eye") is Camera3D:
		(p.eye as Camera3D).make_current()
	if game.has_method("cancel_inputs"):
		game.cancel_inputs()


## The old cutscene's skip, kept for every probe that clears the drop-in with finish(true) (tests/v67surv/dropin_wait.gd): the player stands at the
## base spawn, the Drawbridge goes back to its pad parked and empty, the base is home.
func finish(skip: bool) -> void:
	if state == "done":
		return
	if state == "wait":
		player_start = (game.player as Node3D).global_position
		spawn_at = _spawn_point()
	if skip:
		_force_on_foot(spawn_at)
		if craft != null and is_instance_valid(craft):
			craft.global_transform = home
			craft.set("velocity", Vector3.ZERO)
			if craft.has_method("stop"):
				craft.stop()
			craft.set("landed", true)
			craft.set("flight_state", "parked")
			craft.set_meta("desert_still_v66", 75)
			craft.reset_physics_interpolation()
	_finish("skipped" if skip else "finished", false)


# ---- hand over -------------------------------------------------------------------------------------------------------------------------------------------

func _finish(why: String, fallback: bool) -> void:
	if state == "done":
		return
	outcome = why
	if drop != null and not drop.finished:
		if fallback or why == "skipped":
			drop.finish_now()
		elif not drop_started:
			drop_started = true
			drop_t = t   # it plays now, while the player walks in
	if fallback:
		phase = "fallback"
		var pos = game.get("possession")
		if pos == null or pos.seat == null:
			_place_body(spawn_at, deg_to_rad(float(load("res://fps/v67/s4g/s4g.gd").spawn_yaw_deg(float(DL.value("spawn_yaw_deg", 180.0))))))
	if overlay != null and is_instance_valid(overlay):
		overlay.queue_free()
	control_given_t = t
	state = "done"
	game.set_meta("dropin_v67_state", "done")
	_say("done at %.2f s: %s; flown %.0f m, closest to the pad %.0f m, base drop %s, retries %d, first tick %d us, then mean %.0f us, max %d us over %d ticks" % [t, why, flown_m,
		min_pad_m, ("done" if drop.finished else "running") if drop != null else "off", retries, begin_us, float(tick_us_sum) / maxf(1.0, float(ticks)), tick_us_max, ticks])


# ---- helpers ---------------------------------------------------------------------------------------------------------------------------------------------

func _find_craft() -> Node3D:
	var want := String(FL.value("craft_actor", "pelican"))
	var best: Node3D = null
	var best_d := INF
	var base_c := _base_centre()
	var seen: PackedStringArray = []
	for c in game.get("aircraft") if game.get("aircraft") != null else []:
		if c == null or not is_instance_valid(c):
			continue
		seen.append("%s/%s occ %s vis %s %.0f m" % [String(c.name), String(c.get("actor_id")), str(c.get("occupied")), str((c as Node3D).visible), (c as Node3D).global_position.distance_to(base_c)])
		if String(c.get("actor_id")) != want:
			continue
		if c.has_meta("cr66") and String((c.get_meta("cr66") as Dictionary).get("state", "ok")) != "ok":
			continue
		if bool(c.get("occupied")):
			continue   # crewed (a survival pool craft parked out of play is occupied)
		var d := (c as Node3D).global_position.distance_to(base_c)
		if d < best_d:
			best_d = d
			best = c
	if best == null:
		_say("craft candidates: " + "; ".join(seen))
	return best


## With survival on, survclear_v67 (fps/v67/survpad) has put this craft away: hidden, collision layers 0, PROCESS_MODE_DISABLED (its body and its
## craft-proxy stand-in out of the physics space), parked at a pool slot (2400, 2700) on uneven ground. Found by the crash lane 10 Dec: flown like that
## it was invisible and touched nothing. survpad.restore() puts it back; then it stands on its home pad (values.home_pad, an Anvil air pad from the
## s4g / survpad pad list) with the desert's own _put, lifted onto the pad's floor (the Air Pad deck) when that is higher than the sand.
func _bring_out() -> void:
	if not craft.has_meta("survclear_v67"):
		return
	load("res://fps/v67/survpad/survpad.gd").restore(craft)
	var want := String(FL.value("home_pad", "A-1"))
	var pad: Dictionary = {}
	var lists: Array = []
	var S4 = load("res://fps/v67/s4g/s4g.gd")
	var SP = load("res://fps/v67/survpad/survpad.gd")
	if S4.pads_on():
		lists.append(S4.value("pads", []))
	lists.append(SP.value("pads", []))
	for lst in lists:
		for pd in lst:
			if pad.is_empty() and pd is Dictionary and String(pd.get("id", "")) == want:
				pad = pd
	var at := Vector3(73.0, 0.0, -78.0)
	var yaw := 0.0
	if not pad.is_empty():
		at = Vector3(float(pad.pos[0]), 0.0, float(pad.pos[1]))
		yaw = deg_to_rad(float(pad.get("yaw_deg", 0.0)))
	if host != null and host.has_method("_put"):
		host._put(craft, at, yaw)
	else:
		craft.global_transform = Transform3D(Basis(Vector3.UP, yaw), Vector3(at.x, _ground(at.x, at.z, 0.0) + 2.0, at.z))
	var floor_y = SP.pad_y(pad) if not pad.is_empty() else null
	var sand := _ground(at.x, at.z, craft.global_position.y)
	if floor_y != null and float(floor_y) > sand + 0.05:
		craft.global_position.y += float(floor_y) - sand
	craft.reset_physics_interpolation()
	_say("brought out of the survival pool (survclear) onto pad %s at %s" % [want if not pad.is_empty() else "(default spot)", str(craft.global_position.round())])


func _box_top() -> float:
	var ex = game.get("exterior")
	if ex == null or not (ex.get("bounds") is AABB):
		return INF
	var b: AABB = ex.bounds
	return b.position.y + b.size.y


func _base_centre() -> Vector3:
	var fbc := host.find_child(String(DL.value("spawn_building", "B_firebase_command")), true, false) if host != null else null
	if fbc is Node3D:
		return (fbc as Node3D).global_position
	return Vector3(0, _ground(0, 0, player_start.y), 0)


func _ground(x: float, z: float, fallback: float) -> float:
	if Terrain.n > 0:
		return Terrain.height_at(x, z)
	return fallback


func _place_body(at: Vector3, yaw: float) -> void:
	var p = game.get("player")
	if p == null:
		return
	(p as Node3D).global_position = at
	(p as Node3D).rotation = Vector3(0, yaw, 0)
	if p.get("velocity") != null:
		p.velocity = Vector3.ZERO
	if p.get("last_safe") != null:
		p.last_safe = at
	if p.has_method("sync_camera"):
		p.sync_camera()
	(p as Node3D).reset_physics_interpolation()


## the base spawn: the S4g courtyard when that switch is on, else where the game put the body (net world.gd calls this too)
func _spawn_point() -> Vector3:
	var s4g_at = load("res://fps/v67/s4g/s4g.gd").spawn_point()
	if s4g_at != null:
		spawn_how = "courtyard (s4gspawn_v67)"
		return s4g_at
	spawn_how = "game start"
	return player_start if player_start != Vector3.ZERO else (game.player as Node3D).global_position


# ---- the pad marker and the hint -------------------------------------------------------------------------------------------------------------------------

func _build_overlay() -> void:
	overlay = CanvasLayer.new()
	overlay.name = "FlyInOverlayV69"
	overlay.layer = 55
	add_child(overlay)
	var col := Color(0.91, 0.82, 0.6, 0.92)
	if FL.value("pad_marker", true) == true:
		marker = Label.new()
		marker.add_theme_color_override("font_color", col)
		marker.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.7))
		marker.add_theme_constant_override("outline_size", 4)
		marker.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		marker.size = Vector2(220, 40)
		marker.mouse_filter = Control.MOUSE_FILTER_IGNORE
		overlay.add_child(marker)
	hint = Label.new()
	hint.text = String(FL.value("hint_text", "Fly to Firebase Anvil  ·  Shift boost  ·  Space to land  ·  E to get out"))
	hint.anchor_left = 0.0
	hint.anchor_right = 1.0
	hint.anchor_top = 0.8
	hint.anchor_bottom = 0.8
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.add_theme_color_override("font_color", col)
	hint.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.7))
	hint.add_theme_constant_override("outline_size", 4)
	hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	overlay.add_child(hint)
	fade = ColorRect.new()
	fade.color = Color(0, 0, 0, 1)
	fade.anchor_right = 1.0
	fade.anchor_bottom = 1.0
	fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	overlay.add_child(fade)


func _marker() -> void:
	if marker == null:
		return
	var cam := get_viewport().get_camera_3d()
	var at := home.origin + Vector3.UP * 4.0
	if cam == null or cam.is_position_behind(at):
		marker.visible = false
		return
	var d := Vector2(at.x - cam.global_position.x, at.z - cam.global_position.z).length()
	if d < float(FL.value("marker_hide_m", 120.0)):
		marker.visible = false
		return
	marker.visible = true
	marker.text = "▼\nANVIL PAD  %s" % ("%.1f km" % (d / 1000.0) if d >= 1000.0 else "%d m" % int(d))
	marker.position = cam.unproject_position(at) - Vector2(marker.size.x * 0.5, marker.size.y)


func _hint_fade() -> void:
	if fade != null:
		var fs := float(FL.value("fade_in_s", 0.6))
		fade.color.a = clampf(1.0 - t / maxf(0.01, fs), 0.0, 1.0)
		if fade.color.a <= 0.0:
			fade.visible = false
	if hint != null:
		var hs := float(FL.value("hint_s", 8.0))
		hint.modulate.a = clampf((hs - t) / 1.0, 0.0, 1.0)
		hint.visible = t < hs
