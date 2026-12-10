extends SceneTree
## EDGECAPS_V68 Trebuchet E2 probe (Claude2, 8 Dec 2026). Fiction: a video game. Test code only.
## The E2's walk floor (fps/v66/craftw1/aboard.gd, the craft's collision json "walk": 71 convex pieces on the walk-only layer 512) has two faults:
##   DOOR  the cockpit door's cap plates (ceiling_pit_cap_0 / _L_0) are each ONE convex wrap of a plate with the door's notch, so the wrap fills the
##         door's top corners: a standing player (1.9 m) cannot get through the door into the cockpit; crouched (1.15 m) can.
##   LOCK  beside the cockpit stair wedge (+x side), the console's sharp corners (t1_28, t1_29) stop a standing player dead (cloud: 8 of 8 dead).
##   EDGE  walking along the wedge's side on the bay floor, a standing player stopped dead where the wedge's sharp top side edge is 0.35 m up
##         (the capsule's sphere centre): (-1.05, 4.0, -9.8), 1 of 24 craft headings, switch on or off (cloud bare mode).
## edgecaps_v68 (data/v68/edgecaps/vulture_v68.json through edgecaps.gd walk_fix + walk_caps, two hook lines in aboard.gd setup()): each cap plate
## is replaced by a header over the door + the plate beside the door (both in the plate's plane); the 0.55 m slot between the wedge and the console
## (narrower than the 0.70 m body) is filled up to the wedge's slope beside the console; true cylinders r 0.04 m round the wedge's top side edges,
## the console's 2 corners and the door jamb's 4 inner edges. All on the walk body (walk-only layer 512).
## Modes (user arg mode=bare|desert, default bare):
##   bare    headless, any machine, under a minute (yaw=<deg>: the stand-in turned and moved, as a parked craft stands in the desert): a flat ground, a parked Vulture stand-in (tests/v68/edgecaps/e2_fakecraft.gd: the file's hull
##           parts on layer 4) with the REAL walk floor (fps/v66/craftw1/loader.gd attach() -> the REAL aboard.gd setup() with the hook), the E2
##           collision file put in the loader's cache (no binding switch needed), and a player running the controller's tick
##           (tests/v68/edgecaps/ptick.gd) + the REAL unstick (PT_REAL=1). The probe sets the craftw1 switches on and vulfix/vulengines off.
##   desert  windowed desert row (the TESTS menu row v66_desert_play_medium env first), the REAL player through game.test_command, the REAL Vulture
##           (VOID if its collision file is not the E2's: the row needs the V68 fold's E2 binding switch on).
## Checks (all positions in the craft's frame: front -Z, ramp +Z; the waypoints of the E2 collision markers):
##   WALK    shapes in the craft's WalkFloorV66 body: 108 with the switch on (e2c: 71 - 2 + 39 = the 4 door plates, 7 fill pieces, 28 cylinders), 71 off;
##           edgecaps walk_changed 41 / 0;
##           refused none
##   ROUTES  23 routes standing and crouched (ground -> ramp -> bay -> cockpit door -> pilot seat front and back, the cockpit aisle, both ramp edges,
##           both bay sides, the 16 troop seats); ok = within 0.3 m flat and 0.3 m height of each waypoint in time. DOOR = the in and out routes.
##   LOCK    the cloud's locking walks beside the stair wedge replayed (start, heading, 1.5 s; standing and crouched), and walk-ins from 1.2 m in 8
##           directions to the lock pose (2.5 s); each stop is probed in 8 directions for 0.5 s: dead = moved under 5 cm, LOCKED = 6 or more dead.
##   REFUSE  (switch on) walk_fix + walk_caps on a copy of the file with one cap plate moved 1 cm and the console piece t1_28 taken out: that plate
##           and every entry that needs t1_28 are refused by name, the other plate is still replaced and the other entries still added (a rebuilt
##           collision file never takes stale pieces)
##   UNSTICK fps/v61/veh/unstick.gd set-downs during all of it: 0
##   SWEEP   (e2b, Claude1 review 6238479681: the PC desert row 34 caught a standing lock at (1.25, 4.0, -10.5) on the 292.5 deg replay; the cloud's
##           24 craft headings had missed it) walks into the wedge / console / slot-fill corner from starts round the wedge's front, both sides,
##           in 7.5 deg heading steps (+x side 247.5..337.5 deg, 292.5 included; -x side mirrored 202.5..292.5), 1.5 s, standing and crouched.
##           Every stop is probed as LOCK does, stopping early once 3 directions move (it can no longer reach 6 dead). sweep=full (bare
##           default): 15 starts a side; sweep=lite (desert default): 3 starts a side (the PC's start (0.3, 4.0, -8.9) first).
##           The walks run 6.7 m, past the wedge: a lock in the wedge zone (|x| <= 1.6 m, z -11.6..-8.0 m: the stairs, the slot fill, the
##           console corners by the stairs, the door's bay side) fails the row; a lock outside it (the bay corners past the console, the
##           cockpit) is printed as a finding ("SWEEP outside the wedge zone") and counted on the verdict line, not in the verdict.
##           LOCK's walks use the same zone (some of its replays run on through the door into the cockpit).
##           e2c (Claude1 11:45Z: the e2b findings fixed before the demo): three more verdict zones, "gap" (the 0.65-0.70 m pocket between the
##           console's +x side and the +x wall, now filled), "slab" (the -x bulkhead under the cockpit floor slab's open corner, now capped),
##           "cockpit" (past the door: the aisle and the seats, now capped), and aimed walks into each: from (2.0, 4.0, -10.2) and (1.9, 4.0, -9.6)
##           at 270..345 deg (gap), mirrored (slab), and from the cockpit aisle (0, 5.2, -11.9) and (0, 5.2, -12.6) every 15 deg (cockpit);
##           lite (desert): the first start of each. The SWEEP line counts locks per zone. The cockpit fixes: true cylinders (r 0.02) on the
##           side seats' inner corners and the pilot seat back's 2 corners, and fills in the 7-13 cm recesses beside each side seat's cushion
##           front (cloud: without them a standing body stopped dead in the +x recess). Fills in the corridors beside the pilot seat and rods on
##           the side dash plates' edges were tried and dropped: no lock without them at 48 headings.
##           e2c also caps the ramp top's two upright corners (x +-1.6, z -2.9, where the ramp's side walls meet the bay's benches): with the other
##           e2c caps in, the ROUTE "ramp edge x +1.15 up and down" stopped 8 of 8 dead at (1.23, 4.0, -2.88) at 2 of 48 headings (cloud).
##   JAMB34C (ADD5, Claude1 review 6250802676: the PC's desert row 34c, real game, switch on, locked a crouched body 8 of 8 dead at
##           (-0.37, 5.2, -11.95) after the cockpit aimed walk from (0, 5.2, -12.6) at 120 deg). That spot is the corner of the -x cockpit-side
##           door jamb cylinder and the deck shelf's thin inner edge (a 5 cm plate at 5.97-6.02 m: a crouched body's shoulder line, where its
##           top sphere starts). The cloud's walk stops in the same corner (1 cm off) but steps out of it (0-2 of 8 dead at 48 craft headings),
##           so the gate the cloud can measure is the corner itself. ADD5's vulture_v68.json rounds both deck shelves' inner edges with true
##           cylinders (e2_deck_shelf_edge, r 0.04 like the jamb caps, so the shelf edge meets the jamb cylinders with no step) and a body can
##           no longer rest there. Walks (all crouched): the PC's walk replayed (8-direction probe in full); the lock pose itself (and its +x
##           mirror), crouched and standing, when a body fits there; a sweep round it in 7.5 deg steps (90..150 deg from the PC's start and
##           3 more starts round it; the +x jamb mirrored); walk-ins to the pose from 1 m in 8 directions. LOCKED (6+ of 8 dead) and CORNER
##           (a walk that ends within 3 cm, flat, of the lock pose or its mirror, on the cockpit floor) both fail the row. lite (desert): the
##           first 2 starts of the sweep.
## PASS (switch on): WALK 110, ROUTES 23 of 23 both heights, LOCK 0, SWEEP 0 (in the 4 verdict zones), JAMB34C LOCKED 0 CORNER 0, REFUSE ok, set-downs 0.
## RED (switch off): WALK 71 -> FAIL (e2c: the SWEEP line's gap / slab / cockpit counts are each zone's own red); ROUTES standing 20 of 23 (the 2 door routes + the aisle; measured in the cloud at 24 headings), LOCK > 0
## (measured in the cloud bare mode at every heading tried; guessed for the desert: contact order in the full game may differ).
##   godot --headless --fixed-fps 60 --path <tree> --script res://tests/v68/edgecaps/probe_e2_68.gd -- mode=bare      (PT_REAL=1 set by the .bat)
##   godot --path <tree> --script res://tests/v68/edgecaps/probe_e2_68.gd -- mode=desert                             (windowed 1280x720)
## ADD5 reds: user arg --redjamb (switch on) takes the 2 deck shelf edge cylinders off the walk body after the WALK line, which is FULL's file at that
## corner: JAMB34C CORNER > 0 -> FAIL (cloud, 25 of 85 walks at heading 0); the PC's 34c on FULL's file: LOCKED 1. FULL's file itself gives the same.
## E2HOLD (ADD6, Claude1 reviews 6252417135 + 6252419325: the PC's live-survival rows 34c/34d locked 1-3 walks that the same row with
##   survival off (34s) and every bare row walk freely; the E2 caps were ruled ON, the hold is its own V68 item, "live-survival walk hold").
##   A hold monitor (HoldMon below, one Node, runs after the game every physics tick; it reads, never writes) logs: every walk's start
##   (E2HOLD W <n> <phase> t <s since the CRAFT line> surv <survival clock> hp <health> deaths <n>), every stretch of ticks with a game hold
##   (the death camera node C1DeathCam (deathcam_v66: the body stands while it runs, 7 s), the game or the tree paused, the player inactive,
##   not on foot, a menu that stands the body (desert map, shop, requisition, squad, the Esc menu), the probe's move command cleared under it),
##   every hit and death of the player (health, last_damage), every survival blast (surv.gd's blast signal; distance to the body), and the
##   craft being moved or turned (a shove). Every LOCKED / ROUTE stop line gets a tag: the walk number, its time, and the holds seen during it.
##   Default on in desert mode (holdlog=on|off). E2HOLD lines: W, STRETCH, HURT, DEATH, BLAST, CRAFT, LOCKS, and the E2HOLD summary.
##   34p proof row (Claude1 6252419325): data/v68/edgecaps/vulture_v68.json moved aside by the row (aside_row.ps1): E2 caps off, the rest on;
##   WALK and the verdict FAIL as the switch-off red; read the tags: a hold that stops walks with the E2 caps gone is not the caps.
##   RED --redhold (desert): on the open bay floor, 8 directions; the player killed once through game.vitals.damage; 8 directions again
##   while the death camera runs; again after it. The monitor must name the hold (deathcam) on the dead walks; the row ends FAIL.
## DEATH GATE (ADD7, Claude1 03:18Z 9 Dec: the PC's 34e on FULL_ADD6 locked 3 walks, all while the death camera ran: walk 309 SWEEP
##   'Dragonfly bomb', 324 / 339 JAMB34C 'Crushed by a falling craft'; E2 caps stay ON). Walks sampled while the player is dead or in the death
##   camera do not count. A small node (DeathGate, after the game every physics tick, reads only) marks the current walk when the player's
##   deaths go up, the death camera node C1DeathCam is there, or health is 0. Every gauged walk (ROUTES, LOCK, SWEEP, JAMB34C: put, W held,
##   the 8-direction gauge at the stop) runs under the gate: before it starts the probe waits while the player is dead (pause), then 0.5 s;
##   a marked walk is not counted ("E2EDGE68 DEATHGATE walk <n> ...: paused") and is walked again after the respawn with the same walk number
##   (resume); after 4 marked tries it is VOID (not counted; the verdict says VOID, never PASS). With no death the walks run tick for tick as
##   ADD6 (same walk numbers, same results). The --redhold red (ADD6) measures during the camera on purpose and is not gated.
##   killat=<n>,<n>,... forces one death (game.vitals.damage) at the start of those walks (first try only): the PC's three, killat=309,324,339.
##   RED --redcount: the gate marks but does not pause (ADD6 counting, "counted through"); with killat=309,324,339 the row must FAIL with
##   LOCKED on exactly walks 309, 324 and 339.
## E2WEDGE (Claude1, 9 Dec ~21:45Z): with e2wedge_v68 on, WALK counts the add-on file data/v68/edgecaps/vulture_e2wedge_v68.json (+2 pieces: v2 the
##   jamb chamfer and the ledge cover), REFUSE expects its t1_28-anchored entry refused too, and a line `E2EDGE68 E2WEDGE: ...` says whether both pieces are in.
## Lines: E2EDGE68 CRAFT ..., E2EDGE68 WALK ..., E2EDGE68 ROUTE ..., E2EDGE68 ROUTES ..., E2EDGE68 LOCK ..., E2EDGE68 SWEEP ..., E2EDGE68 JAMB34C ..., E2EDGE68 REFUSE ..., E2EDGE68 DEATHGATE ..., E2HOLD ..., E2EDGE68: <verdict>
const U := preload("res://fps/v61/veh/unstick.gd")
const EC := preload("res://fps/v68/edgecaps/edgecaps.gd")
const L := preload("res://fps/v66/craftw1/loader.gd")
const FIX := "res://data/v68/edgecaps/vulture_v68.json"
const FIXW := "res://data/v68/edgecaps/vulture_e2wedge_v68.json"   ## E2WEDGE add-on (e2wedge_v68)
const WEDGE_N := 5   ## E2WEDGE v4: shapes the add-on must put in the walk body when e2wedge_v68 is on (chamfer, ledge cover, fairing, fairing edge cylinder, chamfer tip cylinder), whatever the file says
const LIFT := 0.08
const REACH_M := 0.3   ## a waypoint is reached within this (flat); the seat waypoints sit 5 cm past where a crouched body stops at the seat front
const LOCK_POSE := Vector3(1.05, 4.46, -10.67)
const P34C_START := Vector3(0.0, 5.2, -12.6)   ## ADD5: the PC 34c walk (crouched, 120 deg) and where it locked (8 of 8 dead)
const P34C_HD := 120.0
const P34C_POSE := Vector3(-0.368, 5.2, -11.945)
const P34C_NEAR := 0.03   ## CORNER: a stop this close (flat) to the pose or its mirror, on the cockpit floor
## the cloud fan walks (craft frame start on the floor, heading in degrees: direction (cos, 0, sin)) whose stop locked with the switch off
const LOCK_WALKS := [   # [floor point, heading deg, crouched]: cloud fan walks that ended LOCKED (lab_e2_ground = switch off, and the fix variants tried)
	[Vector3(-0.5, 4.0, -6.9), 292.5, false], [Vector3(-0.5, 4.0, -7.3), 292.5, false], [Vector3(-0.1, 4.0, -8.1), 292.5, false],
	[Vector3(0.3, 4.0, -8.9), 292.5, false], [Vector3(0.3, 4.08, -9.3), 292.5, false],
	[Vector3(-0.9, 4.0, -8.9), 315.0, true], [Vector3(-0.1, 4.0, -8.1), 292.5, true], [Vector3(0.3, 4.08, -9.3), 292.5, true], [Vector3(-0.6, 4.0, -9.1), 315.0, true],
	[Vector3(0.2, 4.4, -9.9), 315.0, true], [Vector3(-0.5, 4.51, -10.1), -22.5, true], [Vector3(0.3, 4.0, -8.9), 292.5, true], [Vector3(-0.6, 4.83, -10.7), 0.0, true],
	[Vector3(-0.2, 4.83, -10.7), 0.0, true], [Vector3(0.6, 4.83, -10.7), 0.0, true], [Vector3(-0.1, 4.0, -8.5), 292.5, true],
	[Vector3(0.7, 4.34, -9.7), 270.0, true], [Vector3(0.7, 4.0, -8.9), 270.0, true], [Vector3(0.6, 4.4, -9.9), 225.0, false]]   # + walks that locked on fix variants tried (door jamb head-on, the doorway)
var game
var mode := "bare"
var craft
var ab
var pl
var hm = null          ## ADD6 E2HOLD: the hold monitor (HoldMon); null = off
var put_frame := 0     ## E2HOLD_FIX1: the physics frame of the last _put (sdwatch_68.gd)
var sdw = null         ## E2HOLD_FIX1: the set-down watch
var walk_no := 0       ## ADD6: walks started (_put)
var phase := "SETUP"   ## ADD6: ROUTES / LOCK / SWEEP / JAMB34C / RED
var dg_on := true       ## ADD7 death gate on; --redcount = off (ADD6 counting: a walk during the death camera counts)
var dg_spoil := false   ## ADD7: set by DeathGate when the current walk saw a death, the death camera or health 0
var dg_why := ""        ## ADD7: what the gate saw first in the current walk
var dg_try := 0         ## ADD7: 0 = the first try of a walk, 1.. = again after the respawn
var dg_n := {"paused": 0, "void": 0, "counted": 0, "kills": 0, "wait_ticks": 0}
var dg_gate = null      ## ADD7: the DeathGate node
var kill_at := []       ## ADD7 killat=: walks that start with one forced death (first try only)
const DG_TRIES := 4
const DG_WAIT_S := 30.0


func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		if String(a).begins_with("mode="):
			mode = String(a).substr(5)
	if mode == "desert":
		var menu = JSON.parse_string(FileAccess.get_file_as_string("res://data/ui/tests_menu_v59.json"))
		var env := _row_env(menu, "v66_desert_play_medium")
		for k in env:
			if OS.get_environment(k) == "":
				OS.set_environment(k, str(env[k]))
		root.size = Vector2i(1280, 720)
		game = (load("res://fps/scenes/main.tscn") as PackedScene).instantiate()
	else:
		for kv in [["REACH_CRAFTW1_V66", "on"], ["REACH_CRAFTW1_ROSTER_V66", "on"], ["REACH_CRAFTW1_WALK_V66", "on"], ["REACH_VULFIX_V66", "off"], ["REACH_VULENGINES_V66", "off"]]:
			if OS.get_environment(kv[0]) == "":
				OS.set_environment(kv[0], kv[1])
		game = load("res://tests/v68/edgecaps/e2_bare_game.gd").new()
		for a in OS.get_cmdline_user_args():   # bare mode: yaw=<deg> turns the stand-in (and its ground) about +Y at (40, 3, -20); the default is unturned at the origin
			if String(a).begins_with("yaw="):
				game.craft_yaw_deg = float(String(a).substr(4))
				game.craft_at = Vector3(40.0, 3.0, -20.0)
	root.add_child(game)
	create_timer(7200.0).timeout.connect(func(): print("E2EDGE68: FAIL watchdog"); quit(3))   # game time (e2b: the sweep adds about 45 min of game time in bare mode, under a minute of wall time)
	_run.call_deferred()


func _row_env(o, id: String) -> Dictionary:
	if o is Dictionary:
		if String(o.get("id", "")) == id:
			return o.get("env", {})
		for x in o.values():
			var r := _row_env(x, id)
			if not r.is_empty():
				return r
	elif o is Array:
		for x in o:
			var r := _row_env(x, id)
			if not r.is_empty():
				return r
	return {}


func _f(n: int) -> void:
	for i in n:
		await physics_frame


func _g(local: Vector3) -> Vector3:
	return craft.to_global(local)


func _l(world: Vector3) -> Vector3:
	return craft.to_local(world)


## the floor under a craft-frame point (the first floor below `local` + 1 m, normal up), world; the aboard exception is honoured by excluding the shell
func _floor_w(local: Vector3) -> Vector3:
	var at := _g(local)
	var q := PhysicsRayQueryParameters3D.create(at + craft.global_basis.y * 1.0, at - craft.global_basis.y * 2.0, 1 | 512)
	q.exclude = [craft.get_rid()]
	var r := root.get_world_3d().direct_space_state.intersect_ray(q)
	return at if r.is_empty() else (r.position as Vector3)


func _put(world: Vector3, crouch: bool) -> void:
	game.test_command = {"lower": crouch}
	pl.global_position = world + craft.global_basis.y * LIFT
	put_frame = Engine.get_physics_frames()   # E2HOLD_FIX1
	pl.velocity = Vector3.ZERO
	ab.set_aboard(pl, ab.inside(pl.global_position))   # the real aboard rule, before the first tick (else the shell shoves the body out)
	walk_no += 1
	if hm != null:
		hm.new_walk(walk_no, phase if dg_try == 0 else "%s again (try %d)" % [phase, dg_try + 1])
	if dg_try == 0 and kill_at.has(walk_no):
		await _dg_kill(walk_no)
	await _f(6)


func _head(dir_w: Vector3) -> void:
	pl.rotation.y = atan2(-dir_w.x, -dir_w.z)


## hold W in a fixed world direction for n ticks; returns the end position
func _hold(dir_w: Vector3, n: int, crouch: bool) -> Vector3:
	if hm != null: hm.held = true
	for k in n:
		_head(dir_w)
		game.test_command = {"move": Vector2(0, -1), "lower": crouch}
		await physics_frame
	game.test_command = {"lower": crouch}
	if hm != null: hm.held = false
	return pl.global_position


## from a stop (world), walk 0.5 s in each of 8 directions (craft frame); dead = moved under 5 cm
func _dead8(stop: Vector3, crouch: bool) -> int:
	var dead := 0
	for k8 in 8:
		var an := deg_to_rad(k8 * 45.0)
		game.test_command = {"lower": crouch}
		pl.global_position = stop
		pl.velocity = Vector3.ZERO
		ab.set_aboard(pl, ab.inside(pl.global_position))
		await physics_frame
		var e: Vector3 = await _hold(craft.global_basis * Vector3(cos(an), 0, sin(an)), 30, crouch)
		if e.distance_to(stop) < 0.05:
			dead += 1
	return dead


## ADD7 DEATH GATE: one walk under the gate: put at start_w, W held for ticks in dir_w, the 8-direction gauge at the stop (fast = _dead8_fast);
## ticks 0 = the gauge at start_w only (no put, as JAMB34C's pose). near_m >= 0: no gauge when the stop is farther than near_m from near (craft
## frame; LOCK walk-ins) -> [stop, -1]. Paused while the player is dead; a walk the gate marked is walked again (same walk number) after the
## respawn; DG_TRIES marked tries -> [stop, -2] (VOID, not counted). Returns [stop (world), dead count].
func _walk(start_w: Vector3, dir_w: Vector3, ticks: int, crouch: bool, fast: bool, near := Vector3.INF, near_m := -1.0) -> Array:
	var w0 := walk_no
	var r := [start_w, -2]
	var counted := false
	for k in DG_TRIES:
		dg_try = k
		await _dg_wait()
		walk_no = w0
		dg_spoil = false
		dg_why = ""
		var e := start_w
		if ticks > 0:
			await _put(start_w, crouch)
			e = await _hold(dir_w, ticks, crouch)
		var d := -1
		if near_m < 0.0 or _l(e).distance_to(near) <= near_m:
			if fast:
				d = await _dead8_fast(e, crouch)
			else:
				d = await _dead8(e, crouch)
		r = [e, d]
		if not _dg_marked(d):
			counted = true
			break
	dg_try = 0
	if not counted:
		r = [r[0], -2]
		_dg_void()
	return r


## ADD7: a route (several legs) under the gate, as _walk; a VOID route has "void": true
func _route_g(name: String, wps: Array, crouch: bool) -> Dictionary:
	var w0 := walk_no
	var o := {}
	var counted := false
	for k in DG_TRIES:
		dg_try = k
		await _dg_wait()
		walk_no = w0
		dg_spoil = false
		dg_why = ""
		o = await _route(name, wps, crouch)
		if not _dg_marked(-1 if bool(o.ok) else int(o.dead)):
			counted = true
			break
	dg_try = 0
	if not counted:
		o["void"] = true
		_dg_void()
	return o


## ADD7: did the gate mark this try? With the gate on, a marked try is not counted (printed, walked again); with --redcount it counts.
func _dg_marked(d: int) -> bool:
	if not dg_spoil:
		return false
	if not dg_on:
		dg_n.counted = int(dg_n.counted) + 1
		print("E2EDGE68 DEATHGATE (red --redcount) walk %d %s: %s during the walk, counted through (%d of 8 dead)" % [walk_no, phase, dg_why, d])
		return false
	dg_n.paused = int(dg_n.paused) + 1
	print("E2EDGE68 DEATHGATE walk %d %s (try %d): paused, %s during the walk; %d of 8 dead not counted; walked again after the respawn" % [walk_no, phase, dg_try + 1, dg_why, d])
	return true


func _dg_void() -> void:
	dg_n.void = int(dg_n.void) + 1
	print("E2EDGE68 DEATHGATE walk %d %s: VOID, the gate marked all %d tries (%s); not counted" % [walk_no, phase, DG_TRIES, dg_why])


## ADD7 pause: wait while the player is dead or the death camera runs (up to DG_WAIT_S), then 0.5 s
func _dg_wait() -> void:
	if not dg_on or dg_gate == null or dg_gate.dead_now() == "":
		return
	var k := 0
	while dg_gate.dead_now() != "" and k < int(DG_WAIT_S * 60.0):
		await physics_frame
		k += 1
	await _f(30)
	dg_n.wait_ticks = int(dg_n.wait_ticks) + k + 30


## ADD7 killat: one forced death at the start of walk k (as ADD6 --redhold: game.vitals.damage until deaths goes up, at most 10 calls)
func _dg_kill(k: int) -> void:
	var vit = game.get("vitals")
	if vit == null or not (vit is Object) or not vit.has_method("damage") or vit.get("deaths") == null:
		print("E2EDGE68 DEATHGATE killat walk %d: this game has no vitals.damage / deaths: no forced death" % k)
		return
	var dn0 := int(vit.get("deaths"))
	var tries := 0
	while int(vit.get("deaths")) == dn0 and tries < 10:
		vit.damage(1000.0, "E2DEATHGATE killat walk %d" % k)
		tries += 1
		await physics_frame
	dg_n.kills = int(dg_n.kills) + 1
	print("E2EDGE68 DEATHGATE killat: forced death at the start of walk %d %s (deaths %d -> %d after %d calls; the death camera %s)" % [k, phase, dn0, int(vit.get("deaths")), tries, "running" if game.get_node_or_null("C1DeathCam") != null else "not running"])


## the verdict zones, craft frame: "wedge" (e2b: the stairs, the slot fill, the console corners by the stairs, the door's bay side) and the three
## e2c zones (Claude1 11:45Z: fixed before the demo): "gap" (the pocket between the console's +x side and the +x wall), "slab" (the -x bulkhead
## under the cockpit floor slab's open corner), "cockpit" (past the door: the aisle and the seats). LOCK and SWEEP stops in none of them are
## findings, printed and counted, not in the verdict.
func _zone(le: Vector3) -> String:
	if absf(le.x) <= 1.6 and le.z >= -11.6 and le.z <= -8.0:
		return "wedge"
	if le.x > 1.6 and le.x <= 3.2 and le.z >= -11.6 and le.z <= -9.9 and le.y < 4.6:
		return "gap"
	if le.x < -1.6 and le.x >= -3.2 and le.z >= -11.6 and le.z <= -9.9 and le.y < 4.6:
		return "slab"
	if le.z < -11.6 and le.y > 4.9 and absf(le.x) <= 2.4:
		return "cockpit"
	return ""


func _in_zone(le: Vector3) -> bool:
	return _zone(le) != ""


## as _dead8, but stops as soon as 3 directions have moved (6 dead can no longer be reached); returns the dead count so far (3 = not a lock)
func _dead8_fast(stop: Vector3, crouch: bool) -> int:
	var dead := 0
	var moved := 0
	for k8 in 8:
		var an := deg_to_rad(k8 * 45.0)
		game.test_command = {"lower": crouch}
		pl.global_position = stop
		pl.velocity = Vector3.ZERO
		ab.set_aboard(pl, ab.inside(pl.global_position))
		await physics_frame
		var e: Vector3 = await _hold(craft.global_basis * Vector3(cos(an), 0, sin(an)), 30, crouch)
		if e.distance_to(stop) < 0.05:
			dead += 1
		else:
			moved += 1
			if moved >= 3:
				return mini(dead, 5)
	return dead


func _route(name: String, wps: Array, crouch: bool) -> Dictionary:
	var spd := 2.4 if crouch else 4.5
	await _put(_floor_w(wps[0]), crouch)
	var ok := true
	var reached := 0
	var stop := Vector3.INF
	for i in range(1, wps.size()):
		var to: Vector3 = wps[i]
		var lim := int((Vector2(to.x - _l(pl.global_position).x, to.z - _l(pl.global_position).z).length() / spd * 2.0 + 2.0) * 60.0)
		var last: Vector3 = pl.global_position
		var still := 0
		var got := false
		if hm != null: hm.held = true
		for k in lim:
			var p := _l(pl.global_position)
			var d := Vector3(to.x - p.x, 0, to.z - p.z)
			if d.length() < REACH_M:
				got = true
				break
			_head(craft.global_basis * d.normalized())
			game.test_command = {"move": Vector2(0, -1), "lower": crouch}
			await physics_frame
			if pl.global_position.distance_to(last) < 0.002: still += 1
			else: still = 0
			last = pl.global_position
			if still > 30: break
		game.test_command = {"lower": crouch}
		if hm != null: hm.held = false
		# the height check: craft-frame y of the waypoint; a ground waypoint (y < 0.1) is checked against the ground under it (desert terrain)
		var want_y: float = to.y if to.y >= 0.1 else _l(_floor_w(to)).y
		if not got or absf(_l(pl.global_position).y - want_y) > 0.3:
			ok = false
			stop = pl.global_position
			break
		reached += 1
	var dead := 0
	if not ok:
		dead = await _dead8(stop, crouch)
	return {"name": name, "ok": ok, "reached": reached, "legs": wps.size() - 1, "end": _l(stop) if not ok else _l(pl.global_position), "dead": dead}


func _routes() -> Array:
	var G := Vector3(0, 0, 11.0)
	var TOE := Vector3(0, 0.2, 8.6)
	var RTOP := Vector3(0, 4.0, -3.2)
	var CAB := Vector3(0, 4.0, -6.5)
	var WEDGE := Vector3(0, 4.0, -8.6)
	var DOOR := Vector3(0, 5.2, -11.8)
	var PIL := Vector3(0, 5.2, -12.95)
	var R := []
	R.append(["in: ground -> ramp -> bay -> cockpit door -> pilot seat front", [G, TOE, RTOP, CAB, WEDGE, DOOR, PIL]])
	R.append(["out: pilot seat front -> door -> bay -> ramp -> ground", [PIL, DOOR, WEDGE, CAB, RTOP, TOE, G]])
	R.append(["cockpit aisle: door -> between the side seats -> centre seat front -> door", [Vector3(0, 5.2, -11.5), Vector3(0, 5.2, -13.15), Vector3(0, 5.2, -11.5)]])
	for side in [-1.0, 1.0]:
		R.append(["ramp edge x %+.2f up and down" % (1.15 * side), [Vector3(1.15 * side, 0, 11.0), Vector3(1.15 * side, 0.2, 8.6), Vector3(1.15 * side, 4.0, -3.1), Vector3(1.15 * side, 0.2, 8.6), Vector3(1.15 * side, 0, 11.0)]])
		R.append(["bay x %+.1f end to end (beside the benches)" % (1.95 * side), [Vector3(0, 4.0, -4.0), Vector3(1.95 * side, 4.0, -4.0), Vector3(1.95 * side, 4.0, -10.45), Vector3(1.0 * side, 4.0, -10.45), Vector3(1.0 * side, 4.0, -4.0), Vector3(0, 4.0, -4.0)]])
	for z in [-3.55, -4.43, -5.31, -6.19, -7.07, -7.95, -8.83, -9.71]:
		for side in [-1.0, 1.0]:
			var x0: float = 0.0 if float(z) > -9.0 else 0.95 * float(side)   # the cockpit wedge (x +-0.7) starts at z -9.14
			R.append(["seat x %+.2f z %.2f" % [1.95 * side, z], [Vector3(x0, 4.0, z), Vector3(1.95 * side, 4.0, z), Vector3(x0, 4.0, z)]])
	return R


func _run() -> void:
	if mode == "desert":
		var LS = load("res://client/v60/loadscreen/loadscreen.gd") if ResourceLoader.exists("res://client/v60/loadscreen/loadscreen.gd") else null
		await process_frame
		var wt := 0.0
		while LS != null and LS.active() and wt < 180.0:
			await create_timer(0.5, true, false, true).timeout
			wt += 0.5
		load("res://tests/v66common/unpause_v66.gd").unpause(game)
		await _f(120)
	else:
		await _f(10)
	for n in root.find_children("CraftW1", "", true, false):
		if n.get("craft") != null and String(n.craft.actor_id) == "vulture":
			ab = n
	if ab == null or ab.walk_body == null:
		print("E2EDGE68: VOID no Vulture with a walk floor in this run (mode %s; needs REACH_CRAFTW1_V66, _ROSTER_V66, _WALK_V66 on%s)" % [mode, "" if mode == "bare" else " and the Vulture in the desert"])
		quit(1)
		return
	craft = ab.craft
	print("E2EDGE68 CRAFT: %s at %s, yaw %.1f deg (bare yaw=<this> replays the desert heading)" % [String(craft.name), str(craft.global_position.snapped(Vector3.ONE * 0.01)), fposmod(rad_to_deg(craft.global_rotation.y), 360.0)])
	var col: Dictionary = L.collision("vulture")
	var names: Array = col.get("walk_names", [])
	if not (names.has("ceiling_pit_cap_0") and names.has("t1_29")):
		print("E2EDGE68: VOID the Vulture's collision file is not the Trebuchet E2's (%d walk pieces, no ceiling_pit_cap_0): bind the E2 (V68 fold switch) for this row" % (col.get("walk", []) as Array).size())
		quit(1)
		return
	var on := EC.on()
	pl = game.player
	game.qa_mode = true
	var holdlog := mode == "desert"
	for a3 in OS.get_cmdline_user_args():
		if String(a3).begins_with("holdlog="):
			holdlog = String(a3).substr(8) == "on"
	if holdlog:
		hm = HoldMon.new()
		hm.setup(self, game, pl, craft)
		root.add_child(hm)
	for a4 in OS.get_cmdline_user_args():   # ADD7
		if String(a4) == "--redcount":
			dg_on = false
		elif String(a4).begins_with("killat="):
			for s4 in String(a4).substr(7).split(",", false):
				kill_at.append(int(s4))
	dg_gate = DeathGate.new()
	dg_gate.setup(self, game)
	root.add_child(dg_gate)
	print("E2EDGE68 DEATHGATE: %s; vitals %s, the death camera node C1DeathCam; killat %s" % [
		"on (a walk the player died in, or walked in the death camera, is paused and walked again after the respawn)" if dg_on else "RED --redcount (marks, keeps counting through the death camera as ADD6)",
		"found" if dg_gate.vit != null else "none (bare: nothing to gate)", str(kill_at)])
	var n0: int = U.nudges
	sdw = load("res://tests/v68/edgecaps/sdwatch_68.gd").new()   # E2HOLD_FIX1
	sdw.setup(self, pl, craft)
	root.add_child(sdw)
	var t0 := Time.get_ticks_msec()
	# WALK
	var have := 0
	for c in ab.walk_body.get_children():
		if c is CollisionShape3D: have += 1
	var file_n := (col.get("walk", []) as Array).size()
	var F = JSON.parse_string(FileAccess.get_file_as_string(FIX))
	var n_rep := 0
	var n_new := 0
	var add_names := []
	if F is Dictionary:
		for r in F.get("walk_replace", []):
			n_rep += 1
			n_new += (r["pieces"] as Array).size()
		for r in F.get("walk_add", []):
			n_new += (r["pieces"] as Array).size()
			add_names.append(String(r["name"]))
		for r in F.get("walk_caps", []):
			n_new += (r["caps"] as Array).size()
			add_names.append(String(r["name"]))
	var wedge_on: bool = on and EC.flag("e2wedge_v68")   # E2WEDGE: the console skirt add-on (e2wedge_v68)
	var FW = JSON.parse_string(FileAccess.get_file_as_string(FIXW)) if FileAccess.file_exists(FIXW) else null
	var n_wedge := 0
	if wedge_on and FW is Dictionary:
		for r in FW.get("walk_add", []):
			n_wedge += (r["pieces"] as Array).size()
			add_names.append(String(r["name"]))
		for r in FW.get("walk_caps", []):
			n_wedge += (r["caps"] as Array).size()
			add_names.append(String(r["name"]))
	n_new += n_wedge
	var fixed_n := file_n - n_rep + n_new
	var wedge_have := 0
	for c in ab.walk_body.get_children():
		if c is CollisionShape3D and c.shape is ConvexPolygonShape3D:
			var bb := AABB((c.shape as ConvexPolygonShape3D).points[0], Vector3.ZERO)
			for v in (c.shape as ConvexPolygonShape3D).points: bb = bb.expand(v)
			if absf(bb.position.x - 0.70) < 0.002 and absf(bb.end.x - 1.25) < 0.002 and absf(bb.end.z - (-10.92)) < 0.002 and absf(bb.end.y - 6.5) < 0.002 and absf(bb.position.z - (-11.6)) < 0.002: wedge_have += 1   # v2: the jamb chamfer
			elif absf(bb.position.x - (-2.34)) < 0.002 and absf(bb.end.x - (-0.70)) < 0.002 and absf(bb.end.y - 5.6) < 0.002: wedge_have += 1   # v2: the ledge cover
			elif absf(bb.position.x - 0.70) < 0.002 and absf(bb.end.x - 1.25) < 0.002 and absf(bb.position.z - (-10.92)) < 0.002 and absf(bb.end.z - (-10.35)) < 0.002: wedge_have += 1   # v3: the edge fairing
		elif c is CollisionShape3D and String(c.name).begins_with("EdgeCapV68_e2wedge_"): wedge_have += 1   # v3: the fairing edge cylinder
	print("E2EDGE68 E2WEDGE: e2wedge_v68 %s (file %s), add-on shapes %d in the file, %d found in WalkFloorV66, %d required (jamb chamfer + ledge cover + edge fairing + 2 cylinders)" % ["on" if wedge_on else "off", "present" if FW is Dictionary else "absent", n_wedge, wedge_have, WEDGE_N if wedge_on else 0])
	var walk_ok: bool = on and n_rep > 0 and have == fixed_n and EC.walk_changed == n_rep + n_new and EC.refused.is_empty()
	if not FileAccess.file_exists(FIX):
		print("E2HOLD 34p: %s is absent: the E2 caps are off (the proof row), edgecaps_v68 %s for the other craft; WALK and the verdict fail as the switch-off red, read the E2HOLD tags" % [FIX, "on" if on else "off"])
	print("E2EDGE68 WALK: %d walk pieces in WalkFloorV66 (file %d; with the fix %d: %d replaced by %d pieces + %s), edgecaps walk_changed %d, refused %s, edgecaps_v68 %s -> %s" % [
		have, file_n, fixed_n, n_rep, n_new, str(add_names), EC.walk_changed, str(EC.refused), "on" if on else "off", "PASS" if walk_ok else "FAIL"])
	if "--redjamb" in OS.get_cmdline_user_args():   # ADD5 red: the deck shelf edge cylinders taken off the walk body (= FULL's file at the jamb corner)
		var gone := []
		for c in ab.walk_body.get_children():
			if String(c.name).begins_with("EdgeCapV68_e2_deck_shelf_edge"):
				gone.append(String(c.name))
				ab.walk_body.remove_child(c)
				c.free()
		print("E2EDGE68 RED --redjamb: took %s off the walk body (expect JAMB34C CORNER > 0 -> FAIL)" % str(gone))
	for a5 in OS.get_cmdline_user_args():   # E2HOLD_FIX1: e2blast=park|hover: the PC trigger row for parkhold_v68 / aboardcrush_v68
		if String(a5).begins_with("e2blast="):
			await _e2blast(String(a5).substr(8))
			return
	if "--redhold" in OS.get_cmdline_user_args():   # ADD6 red: a forced death; the monitor must name the hold
		await _redhold(on)
		return
	# ROUTES
	phase = "ROUTES"
	var R := _routes()
	var res := {}
	var door := {}
	for crouch in [false, true]:
		var n_ok := 0
		for r in R:
			var o: Dictionary = await _route_g(r[0], r[1], crouch)
			if o.get("void", false): print("E2EDGE68 ROUTE %s %s: VOID (death gate)" % ["crouched" if crouch else "standing", o.name])
			elif o.ok: n_ok += 1
			else: print("E2EDGE68 ROUTE %s %s: stopped after %d of %d legs at %s (%d of 8 directions dead)%s" % ["crouched" if crouch else "standing", o.name, o.reached, o.legs, str((o.end as Vector3).snapped(Vector3.ONE * 0.01)), o.dead, _ht(int(o.dead))])
			if String(r[0]).begins_with("in:") or String(r[0]).begins_with("out:"):
				door[crouch] = int(door.get(crouch, 0)) + (1 if o.ok else 0)
		res[crouch] = n_ok
		print("E2EDGE68 ROUTES %s: %d of %d walked end to end" % ["crouched" if crouch else "standing", n_ok, R.size()])
	# LOCK
	phase = "LOCK"
	var walks := 0
	var locked := []
	var lk_out := []   # LOCK walks that end outside the wedge zone (in the cockpit past the door): findings, as SWEEP's
	for w in LOCK_WALKS:
		var crouch: bool = bool(w[2])
		var an := deg_to_rad(float(w[1]))
		var wr: Array = await _walk(_floor_w(w[0]), craft.global_basis * Vector3(cos(an), 0, sin(an)), 90, crouch, false)
		var e: Vector3 = wr[0]
		var d: int = wr[1]
		walks += 1
		if d >= 6: (locked if _in_zone(_l(e)) else lk_out).append("replay %s %.1f deg %s -> stop %s, %d of 8 dead%s" % [str(w[0]), float(w[1]), "crouched" if crouch else "standing", str(_l(e).snapped(Vector3.ONE * 0.01)), d, _ht(d)])
	for crouch in [false, true]:
		for k8 in 8:
			var an := deg_to_rad(k8 * 45.0)
			var from := LOCK_POSE + Vector3(cos(an), 0, sin(an)) * 1.2
			var fw := _floor_w(Vector3(from.x, LOCK_POSE.y + 0.8, from.z))
			if absf(_l(fw).y - LOCK_POSE.y) > 1.0 or not _clear(fw, crouch):
				continue
			var dir := LOCK_POSE - from
			dir.y = 0.0
			var wr: Array = await _walk(fw, craft.global_basis * dir.normalized(), 150, crouch, false, LOCK_POSE, 0.4)
			var e: Vector3 = wr[0]
			walks += 1
			if int(wr[1]) < 0:
				continue
			var d: int = wr[1]
			if d >= 6: (locked if _in_zone(_l(e)) else lk_out).append("walk-in from %.0f deg %s -> stop %s, %d of 8 dead%s" % [k8 * 45.0, "crouched" if crouch else "standing", str(_l(e).snapped(Vector3.ONE * 0.01)), d, _ht(d)])
	for s in locked:
		print("E2EDGE68 LOCK " + s)
	for s in lk_out:
		print("E2EDGE68 LOCK outside the verdict zones (finding, not in the verdict): " + s)
	print("E2EDGE68 LOCK: %d walks beside the cockpit stair wedge, %d LOCKED in the verdict zones, %d outside them (findings)" % [walks, locked.size(), lk_out.size()])
	# SWEEP (e2b)
	phase = "SWEEP"
	var sw_mode := "lite" if mode == "desert" else "full"
	for a2 in OS.get_cmdline_user_args():
		if String(a2).begins_with("sweep="):
			sw_mode = String(a2).substr(6)
	var sw_starts := [Vector3(0.3, 4.0, -8.9), Vector3(0.7, 4.0, -9.3), Vector3(-0.1, 4.0, -8.5)]
	if sw_mode == "full":
		sw_starts = []
		for zz in [-8.9, -8.5, -9.3]:
			for xx in [0.3, 0.7, -0.1, 1.1, 1.5]:
				sw_starts.append(Vector3(xx, 4.0, zz))
	# e2c: aimed walks into the three e2c zones (from the bay floor beside the console / the -x bulkhead, and from the cockpit aisle at every
	# 15 deg); full: 2 starts each, lite (desert): the first start of each
	var e2c_jobs := []   # [start (craft frame), [headings]]
	var hg: Array = []
	for k in 11: hg.append(270.0 + 7.5 * k)
	var hs: Array = []
	for hd0 in hg: hs.append(fposmod(180.0 - float(hd0), 360.0))
	var hc: Array = []
	for k in 24: hc.append(15.0 * k)
	for st2 in ([Vector3(2.0, 4.0, -10.2), Vector3(1.9, 4.0, -9.6)] if sw_mode == "full" else [Vector3(2.0, 4.0, -10.2)]):
		e2c_jobs.append([st2, hg])
		e2c_jobs.append([Vector3(-st2.x, st2.y, st2.z), hs])
	for st3 in ([Vector3(0.0, 5.2, -11.9), Vector3(0.0, 5.2, -12.6)] if sw_mode == "full" else [Vector3(0.0, 5.2, -12.6)]):
		e2c_jobs.append([st3, hc])
	var sw_walks := 0
	var zone_n := {"wedge": 0, "gap": 0, "slab": 0, "cockpit": 0}
	var sw_locked := []   # in the verdict zones
	var sw_out := []      # outside it (the bay corners past the console, the cockpit): printed as findings, not in the verdict
	var sw_hist := {}
	if sw_mode != "off":
		for crouch in [false, true]:
			for side in [1.0, -1.0]:
				for st0 in sw_starts:
					var st := Vector3(st0.x * side, st0.y, st0.z)
					var fw := _floor_w(st)
					if absf(_l(fw).y - 4.0) > 0.3 or not _clear(fw, crouch):
						continue
					for k in 13:
						var hd := 247.5 + 7.5 * k
						if side < 0.0:
							hd = 180.0 - hd + 360.0
						var an := deg_to_rad(hd)
						var wr: Array = await _walk(fw, craft.global_basis * Vector3(cos(an), 0, sin(an)), 90, crouch, true)
						var e: Vector3 = wr[0]
						var d: int = wr[1]
						if d == -2:
							continue
						sw_walks += 1
						sw_hist[d] = int(sw_hist.get(d, 0)) + 1
						if d >= 6:
							var le: Vector3 = _l(e)
							var ln := "sweep %s %.1f deg %s -> stop %s, %d of 8 dead%s" % [str(st), hd, "crouched" if crouch else "standing", str(le.snapped(Vector3.ONE * 0.01)), d, _ht(d)]
							if _in_zone(le):
								sw_locked.append(ln)
								zone_n[_zone(le)] += 1
							else:
								sw_out.append(ln)
			for jb in e2c_jobs:
				var fw2 := _floor_w(jb[0])
				if absf(_l(fw2).y - float(jb[0].y)) > 0.3 or not _clear(fw2, crouch):
					print("E2EDGE68 SWEEP e2c start %s %s: not clear (skipped)" % [str(jb[0]), "crouched" if crouch else "standing"])
					continue
				for hd2 in jb[1]:
					var an2 := deg_to_rad(float(hd2))
					var wr2: Array = await _walk(fw2, craft.global_basis * Vector3(cos(an2), 0, sin(an2)), 90, crouch, true)
					var e2: Vector3 = wr2[0]
					var d2: int = wr2[1]
					if d2 == -2:
						continue
					sw_walks += 1
					sw_hist[d2] = int(sw_hist.get(d2, 0)) + 1
					if d2 >= 6:
						var le2: Vector3 = _l(e2)
						var ln2 := "sweep e2c %s %.1f deg %s -> stop %s, %d of 8 dead%s" % [str(jb[0]), float(hd2), "crouched" if crouch else "standing", str(le2.snapped(Vector3.ONE * 0.01)), d2, _ht(d2)]
						if _in_zone(le2):
							sw_locked.append(ln2)
							zone_n[_zone(le2)] += 1
						else:
							sw_out.append(ln2)
	for s2 in sw_locked:
		print("E2EDGE68 SWEEP " + s2)
	for s2 in sw_out:
		print("E2EDGE68 SWEEP outside the verdict zones (finding, not in the verdict): " + s2)
	print("E2EDGE68 SWEEP (%s): %d walks (round the wedge in 7.5 deg steps + the e2c aimed walks), %d LOCKED in the verdict zones (wedge %d, gap %d, slab %d, cockpit %d), %d LOCKED outside them (findings); dead-count histogram %s (3 = moved 3 ways, stopped early)" % [sw_mode, sw_walks, sw_locked.size(), zone_n.wedge, zone_n.gap, zone_n.slab, zone_n.cockpit, sw_out.size(), JSON.stringify(sw_hist)])
	# JAMB34C (ADD5)
	phase = "JAMB34C"
	var jb: Dictionary = await _jamb34c(sw_mode)
	# REFUSE
	var refuse_ok := true
	var refuse_s := "skipped (switch off)"
	if on and not (F is Dictionary):
		refuse_s = "skipped (%s absent: the 34p proof row)" % FIX
	elif on:
		var c2: Dictionary = col.duplicate(true)
		var w2: Array = c2["walk"]
		var n2: Array = c2["walk_names"]
		var ic := n2.find("ceiling_pit_cap_0")
		for p in w2[ic]:
			p[0] = float(p[0]) + 0.01
		var it := n2.find("t1_28")
		w2.remove_at(it)
		n2.remove_at(it)
		var r0: int = EC.refused.size()
		var c0: int = EC.walk_changed
		var out: Dictionary = EC.walk_fix("vulture_v68", c2)
		var tmp := StaticBody3D.new()
		var ncap: int = EC.walk_caps(tmp, "vulture_v68", out)
		var capn := []
		for c in tmp.get_children():
			capn.append(String(c.name))
		tmp.free()
		EC.added -= ncap
		var got: Array = EC.refused.slice(r0)
		var outn: Array = out.get("walk_names", [])
		var want_ref := ["vulture_v68:ceiling_pit_cap_0"]
		var want_add := []
		for r in F.get("walk_add", []) + F.get("walk_caps", []):
			var needs28 := false
			for bx in r.get("needs", []):
				if EC._box_is(col["walk"][(col["walk_names"] as Array).find("t1_28")], bx): needs28 = true
			if needs28: want_ref.append("vulture_v68:" + String(r["name"]))
			else: want_add.append(String(r["name"]) + "_0")
		if wedge_on and FW is Dictionary:   # E2WEDGE: the add-on's entries follow the same anchor rule
			for r in FW.get("walk_add", []) + FW.get("walk_caps", []):
				var needs28w := false
				for bx in r.get("needs", []):
					if EC._box_is(col["walk"][(col["walk_names"] as Array).find("t1_28")], bx): needs28w = true
				if needs28w: want_ref.append("vulture_e2wedge_v68:" + String(r["name"]))
				else: want_add.append(String(r["name"]) + "_0")
		var adds_ok := true
		for nm in want_add:
			if not outn.has(nm) and not capn.has("EdgeCapV68_" + nm): adds_ok = false
		want_ref.sort()
		got.sort()
		refuse_ok = got == want_ref and outn.has("ceiling_pit_cap_0") and not outn.has("ceiling_pit_cap_L_0") and outn.has("ceiling_pit_cap_L_0_edgecap1") and adds_ok and want_ref.size() >= 2
		refuse_s = "refused %s (expected %s); the other plate replaced: %s; still added: %s -> %s" % [str(got), str(want_ref), str(outn.has("ceiling_pit_cap_L_0_edgecap1")), str(want_add), "PASS" if refuse_ok else "FAIL"]
		EC.refused.resize(r0)
		EC.walk_changed = c0
	print("E2EDGE68 REFUSE: " + refuse_s)
	var sd_all: int = U.nudges - n0
	var sd_all_gate := "sdgate=all" in OS.get_cmdline_user_args()   # E2HOLD_FIX1: sdgate=all = the old clause (every set-down in the game)
	var sd: int = sd_all if sd_all_gate else int(sdw.in_zone)   # E2HOLD_FIX1: the verdict counts the player's set-downs in the verdict zones (as LOCK and SWEEP do)
	print("E2EDGE68 SETDOWNS: %d in the game: %s; the verdict counts %s -> %d" % [sd_all, sdw.summary(), "all (sdgate=all)" if sd_all_gate else "the player's in the verdict zones", sd])
	if hm != null:
		hm.summary()
	var wedge_ok: bool = (not wedge_on) or (wedge_have == WEDGE_N and n_wedge == WEDGE_N)   # E2WEDGE: switch on = both add-on pieces in the walk body
	var pass_all: bool = on and wedge_ok and walk_ok and res[false] == R.size() and res[true] == R.size() and locked.is_empty() and sw_locked.is_empty() and bool(jb.ok) and refuse_ok and sd == 0
	var dg_void: bool = int(dg_n.void) > 0
	print("E2EDGE68 DEATHGATE: %s; %d walks paused (the player died or the death camera ran) and walked again after the respawn, %d VOID, %d counted through the death camera (red only); forced deaths %d (killat %s); waited %.1f s for respawns" % [
		"on" if dg_on else "RED --redcount", int(dg_n.paused), int(dg_n.void), int(dg_n.counted), int(dg_n.kills), str(kill_at), int(dg_n.wait_ticks) / 60.0])
	print("E2EDGE68: %s (edgecaps_v68 %s, mode %s) WALK %d/%d, ROUTES standing %d of %d crouched %d of %d (DOOR in+out standing %d of 2, crouched %d of 2), LOCK %d of %d walks, SWEEP %d of %d walks (outside the verdict zones: LOCK %d, SWEEP %d), JAMB34C LOCKED %d CORNER %d of %d walks, REFUSE %s, unstick set-downs %d; %.0f s" % [
		("VOID" if dg_void else "PASS") if pass_all else "FAIL", "on" if on else "off", mode, have, fixed_n, res[false], R.size(), res[true], R.size(), int(door.get(false, 0)), int(door.get(true, 0)),
		locked.size(), walks, sw_locked.size(), sw_walks, lk_out.size(), sw_out.size(), int(jb.locked), int(jb.corner), int(jb.walks), ("skipped (no file)" if on and not (F is Dictionary) else ("ok" if refuse_ok and on else ("-" if not on else "FAIL"))), sd, (Time.get_ticks_msec() - t0) / 1000.0])
	quit(0 if pass_all and not dg_void else 1)


## E2HOLD_FIX1 (Claude1 edges lane, 9 Dec 2026): e2blast=park|hover (desert). The 34e rows never disabled the E2 the player walks in, so
## parkhold_v68 was proven on other craft (hawk, longsword, D77: off = the disabled hull slid 20 m and its wreck rolled 200 m, 143 crush
## lines; on = moved 0) and aboardcrush_v68 never ran. This puts the player at the 42k death spot inside the E2 (aboard by the real rule),
## then a Dragonfly-class blast takes the E2's hull just under the disable line (fps/v66/crash/airdmg.gd, as E2HOLD's lab). park: the E2
## as parked. hover: the E2 lifted 2 m and set flying first (not parked: it falls and touches down). 5 s watched; counts the player's
## "Crushed by a falling craft" hits. PASS = 0. Expect: park PASS with parkhold on; hover PASS with aboardcrush on; reds = each switch off.
func _e2blast(kind: String) -> void:
	phase = "E2BLAST"
	var AD = load("res://fps/v66/crash/airdmg.gd")
	var vit = game.get("vitals")
	if vit == null or vit.get("deaths") == null or not (AD as Object).has_method("damage"):
		print("E2EDGE68: VOID e2blast: no vitals or airdmg in this game (mode %s; the row needs the desert game)" % mode)
		quit(1)
		return
	if kind == "hover":
		craft.global_position += craft.global_basis.y * 2.0
		craft.set("flight_state", "flying")
		craft.set("landed", false)
	await _put(_g(Vector3(0.16, 5.2, -12.91)), false)
	for k in 10:
		await physics_frame
	var aboard_now: bool = ab.get("aboard") is Dictionary and (ab.aboard as Dictionary).has(pl.get_instance_id())
	var p0: Vector3 = craft.global_position
	var hp_prev := float(vit.get("health"))
	var dn_prev := int(vit.get("deaths"))
	var mx := float(AD.st(craft).max)
	AD.damage(game, craft, mx * 0.81 / 0.8, "blast", {"team": "cov", "id": -1, "label": "Dragonfly bomb"})
	var st0 := String(AD.st(craft).state)
	var dis0: bool = AD.disabled(craft)
	var crushed := 0
	var other: Array = []
	var moved_max := 0.0
	for k in 300:
		await physics_frame
		if is_instance_valid(craft):
			moved_max = maxf(moved_max, craft.global_position.distance_to(p0))
		var hp := float(vit.get("health"))
		var dn := int(vit.get("deaths"))
		if hp < hp_prev - 0.01 or dn > dn_prev:
			var why := str(vit.get("last_damage"))
			if why.contains("Crushed"):
				crushed += 1
			elif other.size() < 8:
				other.append(why)
		hp_prev = hp
		dn_prev = dn
	var ok := crushed == 0 and dis0   # the blast must disable the E2 (else the row proves nothing)
	print("E2EDGE68 E2BLAST %s: %s; player aboard %s at the 42k spot; E2 state after the blast '%s' (disabled %s); crushed %d; other hits %s; E2 moved up to %.3f m; parkhold %s, aboardcrush %s" % [
		kind, "PASS" if ok else "FAIL", str(aboard_now), st0, str(dis0), crushed, str(other), moved_max, OS.get_environment("REACH_PARKHOLD_V68"), OS.get_environment("REACH_ABOARDCRUSH_V68")])
	quit(0 if ok else 1)


func _clear(w: Vector3, crouch: bool) -> bool:
	var q := PhysicsShapeQueryParameters3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.35
	cap.height = 1.15 if crouch else 1.9
	q.shape = cap
	q.collision_mask = 1 | 512
	q.margin = 0.0
	q.transform = Transform3D(craft.global_basis, w + craft.global_basis.y * (cap.height / 2.0 + LIFT))
	q.exclude = [pl.get_rid(), craft.get_rid()]
	return root.get_world_3d().direct_space_state.intersect_shape(q, 1).is_empty()


## ADD5 JAMB34C (see the header): returns {ok, locked, corner, walks}; prints a line per LOCKED / CORNER walk and the summary line.
func _jamb34c(sw_mode: String) -> Dictionary:
	var o := {"ok": true, "locked": 0, "corner": 0, "walks": 0, "hist": {}, "lines": []}
	if sw_mode == "off":
		print("E2EDGE68 JAMB34C: skipped (sweep=off)")
		return o
	# the PC's walk, 8-direction probe in full
	var a0 := deg_to_rad(P34C_HD)
	var wr0: Array = await _walk(_floor_w(P34C_START), craft.global_basis * Vector3(cos(a0), 0, sin(a0)), 90, true, false)
	var e0: Vector3 = wr0[0]
	var d0: int = wr0[1]
	_j_note(o, "replay %s %.1f deg crouched" % [str(P34C_START), P34C_HD], e0, d0)
	var rep_s := "replay %s %.1f deg crouched -> stop %s, %d of 8 dead" % [str(P34C_START), P34C_HD, str(_l(e0).snapped(Vector3.ONE * 0.01)), d0]
	# the pose itself and its mirror, when a body fits there (with the shelf edge cylinders a crouched body does not: they fill the corner)
	var pose_s := []
	for side in [1.0, -1.0]:
		var pz := Vector3(P34C_POSE.x * side, P34C_POSE.y, P34C_POSE.z)
		for crouch in [true, false]:
			var fw := _floor_w(pz)
			if absf(_l(fw).y - pz.y) > 0.1 or not _clear(fw, crouch):
				pose_s.append("%s %s: no room (not tested)" % ["-x" if side > 0.0 else "+x", "crouched" if crouch else "standing"])
				continue
			var wrp: Array = await _walk(fw, Vector3.ZERO, 0, crouch, false)
			var dp: int = wrp[1]
			if dp == -2:
				pose_s.append("%s %s: VOID (death gate)" % ["-x" if side > 0.0 else "+x", "crouched" if crouch else "standing"])
				continue
			o.walks = int(o.walks) + 1
			o.hist[dp] = int(o.hist.get(dp, 0)) + 1
			pose_s.append("%s %s: %d of 8 dead" % ["-x" if side > 0.0 else "+x", "crouched" if crouch else "standing", dp])
			if dp >= 6:
				o.locked = int(o.locked) + 1
				print("E2EDGE68 JAMB34C LOCKED pose %s %s, %d of 8 dead%s" % [str(pz), "crouched" if crouch else "standing", dp, _ht(dp)])
	# the crouched sweep round it, 7.5 deg steps; the +x jamb mirrored (x -> -x, heading -> 180 - heading)
	var starts := [P34C_START, Vector3(0.0, 5.2, -12.9), Vector3(0.2, 5.2, -12.45), Vector3(-0.1, 5.2, -12.3)]
	if sw_mode != "full":
		starts = starts.slice(0, 2)
	var n_sw := 0
	for side in [1.0, -1.0]:
		for st0 in starts:
			var st := Vector3(st0.x * side, st0.y, st0.z)
			var fw2 := _floor_w(st)
			if absf(_l(fw2).y - st.y) > 0.3 or not _clear(fw2, true):
				print("E2EDGE68 JAMB34C sweep start %s crouched: not clear (skipped)" % str(st))
				continue
			for k in 9:
				var hd := 90.0 + 7.5 * k
				if side < 0.0:
					hd = 180.0 - hd
				var an := deg_to_rad(hd)
				var wr: Array = await _walk(fw2, craft.global_basis * Vector3(cos(an), 0, sin(an)), 90, true, true)
				var e: Vector3 = wr[0]
				var d: int = wr[1]
				n_sw += 1
				_j_note(o, "sweep %s %.1f deg crouched" % [str(st), hd], e, d)
	# walk-ins to the pose (and its mirror) from 1 m in 8 directions, crouched, 2.5 s
	var n_in := 0
	for side in [1.0, -1.0]:
		var pz2 := Vector3(P34C_POSE.x * side, P34C_POSE.y, P34C_POSE.z)
		for k8 in 8:
			var dir := Vector3(cos(deg_to_rad(k8 * 45.0)), 0, sin(deg_to_rad(k8 * 45.0)))
			var fw3 := _floor_w(pz2 + dir * 1.0)
			if absf(_l(fw3).y - pz2.y) > 0.3 or not _clear(fw3, true):
				continue
			var wr3: Array = await _walk(fw3, craft.global_basis * (-dir), 150, true, true)
			var e3: Vector3 = wr3[0]
			var d3: int = wr3[1]
			n_in += 1
			_j_note(o, "walk-in to %s from %.0f deg crouched" % [str(pz2), k8 * 45.0], e3, d3)
	o.ok = int(o.locked) == 0 and int(o.corner) == 0
	for ln in o.lines:
		print("E2EDGE68 JAMB34C " + String(ln))
	print("E2EDGE68 JAMB34C: %s; pose %s; sweep %d walks crouched (90..150 deg in 7.5 deg steps, %d starts, the +x jamb mirrored), walk-ins %d; LOCKED %d, CORNER %d (stops within %.0f cm of %s or its mirror); dead-count histogram %s -> %s" % [
		rep_s, ", ".join(pose_s), n_sw, starts.size(), n_in, int(o.locked), int(o.corner), P34C_NEAR * 100.0, str(P34C_POSE), JSON.stringify(o.hist), "PASS" if bool(o.ok) else "FAIL"])
	return o


func _j_note(o: Dictionary, what: String, e: Vector3, d: int) -> void:
	if d == -2:   # ADD7: VOID (death gate), not counted
		return
	o.walks = int(o.walks) + 1
	o.hist[d] = int(o.hist.get(d, 0)) + 1
	var le := _l(e)
	var cn := absf(le.y - P34C_POSE.y) < 0.1 and Vector2(absf(le.x) - absf(P34C_POSE.x), le.z - P34C_POSE.z).length() < P34C_NEAR
	if d >= 6:
		o.locked = int(o.locked) + 1
		(o.lines as Array).append("LOCKED %s -> stop %s, %d of 8 dead%s" % [what, str(le.snapped(Vector3.ONE * 0.01)), d, _ht(d)])
	if cn:
		o.corner = int(o.corner) + 1
		(o.lines as Array).append("CORNER %s -> stop %s, %d of 8 dead (the jamb / deck shelf corner)" % [what, str(le.snapped(Vector3.ONE * 0.001)), d])


## ADD6: the tag on a stop line (the walk, its time, the holds seen during it); counts LOCKED walks (6+ dead) for the E2HOLD LOCKS line
func _ht(d: int) -> String:
	if hm == null:
		return ""
	return hm.tag(d >= 6)


## ADD6 RED --redhold (see the header): the open bay floor, 8 directions; one forced death; 8 directions while the death camera runs; after it
func _redhold(on: bool) -> void:
	phase = "RED"
	var vit = game.get("vitals")
	if vit == null or not (vit is Object) or not vit.has_method("damage") or vit.get("deaths") == null:
		print("E2EDGE68: VOID --redhold: this game has no vitals.damage / deaths (mode %s; the red needs the desert game)" % mode)
		quit(1)
		return
	var spot := _floor_w(Vector3(0.0, 4.0, -6.5))   # the bay floor between the benches (CAB): open, no edge within 1 m
	await _put(spot, false)
	var d_before := await _dead8(spot, false)
	var t_before := _ht(d_before)
	walk_no += 1
	if hm != null:
		hm.new_walk(walk_no, "RED forced death")
	var dn0 := int(vit.get("deaths"))
	var tries := 0
	while int(vit.get("deaths")) == dn0 and tries < 10:
		vit.damage(1000.0, "E2HOLD red: forced death")
		tries += 1
		await physics_frame
	var dn1 := int(vit.get("deaths"))
	var cam_on: bool = game.get_node_or_null("C1DeathCam") != null
	var d_hold := await _dead8(spot, false)
	var t_hold := _ht(d_hold)
	var k := 0
	while game.get_node_or_null("C1DeathCam") != null and k < 900:
		await physics_frame
		k += 1
	await _f(30)
	await _put(spot, false)
	var d_after := await _dead8(spot, false)
	var t_after := _ht(d_after)
	var named: bool = d_hold >= 6 and t_hold.contains("deathcam")
	print("E2HOLD RED --redhold: before: %d of 8 dead%s" % [d_before, t_before])
	print("E2HOLD RED --redhold: forced death %s (deaths %d -> %d after %d calls; the death camera %s) -> %d of 8 dead%s" % ["yes" if dn1 > dn0 else "NO", dn0, dn1, tries, "running" if cam_on else "not running", d_hold, t_hold])
	print("E2HOLD RED --redhold: after the camera (it ran %.1f s more): %d of 8 dead%s" % [k / 60.0, d_after, t_after])
	if hm != null:
		hm.summary()
	print("E2EDGE68: FAIL (red --redhold, edgecaps_v68 %s, mode %s): before %d, during the death camera %d, after it %d of 8 dead; the monitor names the hold: %s" % ["on" if on else "off", mode, d_before, d_hold, d_after, "yes" if named else "NO"])
	quit(1)


## ADD6 E2HOLD monitor (see the header): one Node under the root, run after the game every physics tick (process_physics_priority 100000).
## It reads the game and prints; it changes nothing in the game.
class HoldMon extends Node:
	const HOLDS := ["deathcam", "paused", "inactive", "notfoot", "menu:map", "menu:shop", "menu:req", "menu:squad", "menu:esc", "cleared"]
	var P              ## the probe (SceneTree)
	var game
	var pl
	var craft
	var held := false  ## the probe holds W this tick (set by _hold and _route)
	var vit = null
	var surv = null
	var tac = null
	var squad = null
	var pointer = null
	var dcs = null
	var t0 := 0        ## wall clock at the start, ms
	var f0 := 0        ## physics frame at the start
	var hp_prev := -1.0
	var dn_prev := -1
	var has_lp := false
	var prev_lp := Vector3.ZERO
	var prev_xf := Transform3D.IDENTITY
	var has_xf := false
	var w := {}        ## the current walk
	var st := {}       ## the current game-hold stretch ({} = none)
	var n := {"walks": 0, "stretches": 0, "st_lines": 0, "hurt": 0, "hurt_lines": 0, "deaths": 0, "blasts": 0, "blasts_near": 0, "blast_lines": 0, "moved": 0, "moved_lines": 0, "frozen_hold": 0, "frozen_plain": 0, "cleared": 0, "locks": 0, "locks_hold": 0}
	var by_cause := {}
	var lock_causes := {}
	var moved_max := 0.0
	var turn_max := 0.0

	func setup(p, g, body, c) -> void:
		P = p
		game = g
		pl = body
		craft = c
		name = "E2HoldMonV68"
		process_physics_priority = 100000
		t0 = Time.get_ticks_msec()
		f0 = Engine.get_physics_frames()
		vit = game.get("vitals")
		if vit != null and vit.get("health") != null and vit.get("deaths") != null:
			hp_prev = float(vit.get("health"))
			dn_prev = int(vit.get("deaths"))
		else:
			vit = null
		for c2 in ProjectSettings.get_global_class_list():
			var cn := String(c2.get("class", ""))
			if cn == "SquadV58":
				squad = load(String(c2["path"]))
			elif cn == "PointerV59":
				pointer = load(String(c2["path"]))
		if ResourceLoader.exists("res://fps/v66/desert/tacmap.gd"):
			tac = load("res://fps/v66/desert/tacmap.gd")
		if ResourceLoader.exists("res://fps/v66/c1/deathcam.gd"):
			dcs = load("res://fps/v66/c1/deathcam.gd")
		for nd in P.root.find_children("*", "", true, false):
			if nd.has_signal("run_lost") and nd.has_signal("blast"):
				surv = nd
				break
		if surv != null:
			surv.connect("blast", _on_blast)
		print("E2HOLD MONITOR: on (after the game every physics tick, reads only); vitals %s, survival %s, death camera %s, squad menu %s, Esc menu pointer %s, desert map %s" % [
			"hp %s deaths %s" % [_hp(), _dn()] if vit != null else "none", "found (clock %s)" % _sv() if surv != null else "none",
			("on" if dcs.on() else "off") if dcs != null else "none", "yes" if squad != null else "none", "yes" if pointer != null else "none", "yes" if tac != null else "none"])

	func _ts() -> float:   ## game time (physics ticks) since the monitor started, s
		return (Engine.get_physics_frames() - f0) / float(Engine.physics_ticks_per_second)

	func _sv() -> String:
		if surv == null or surv.get("clock") == null:
			return "-"
		var c := float(surv.get("clock"))
		return "%d:%04.1f%s" % [int(c) / 60, fmod(c, 60.0), " lost" if surv.get("lost") == true else ""]

	func _hp() -> String:
		return "-" if vit == null else "%.1f" % float(vit.get("health"))

	func _dn() -> String:
		return "-" if vit == null else str(int(vit.get("deaths")))

	func _at() -> String:
		return str(craft.to_local(pl.global_position).snapped(Vector3.ONE * 0.01))

	func new_walk(k: int, ph: String) -> void:
		n.walks = int(n.walks) + 1
		w = {"n": k, "ph": ph, "t": _ts(), "sv": _sv(), "flags": {}, "deaths": 0, "hurt": 0, "dmg": "", "blasts": 0, "moved": 0.0, "held": 0, "frozen": 0}
		print("E2HOLD W %d %s t %.2f wall %.1f surv %s hp %s deaths %s" % [k, ph, float(w.t), (Time.get_ticks_msec() - t0) / 1000.0, String(w.sv), _hp(), _dn()])

	func _flags() -> Array:
		var f := []
		if game.get_node_or_null("C1DeathCam") != null: f.append("deathcam")
		if game.get("paused") == true or P.paused: f.append("paused")
		if pl.get("active") == false: f.append("inactive")
		var ps = game.get("possession")
		if ps != null and ps.get("mode") != null and String(ps.get("mode")) != "ON_FOOT": f.append("notfoot")
		if tac != null and game.get("desert_v66") == true and tac.is_open(): f.append("menu:map")
		var pts = game.get("points_v58")
		if pts != null and is_instance_valid(pts) and pts.get("shop_open") == true: f.append("menu:shop")
		var rq = game.get("req_v58")
		if rq != null and is_instance_valid(rq) and rq.has_method("is_open") and rq.is_open() == true: f.append("menu:req")
		if squad != null and squad.menu_open(game) == true: f.append("menu:squad")
		if pointer != null:
			var ow = pointer.get("owners")
			if (ow is Dictionary or ow is Array) and ow.has("esc_menu") and pointer.get("control_walk") != true: f.append("menu:esc")
		if held:
			var tc = game.get("test_command")
			if not (tc is Dictionary and (tc as Dictionary).has("move")): f.append("cleared")
		return f

	func _physics_process(_dt: float) -> void:
		if pl == null or not is_instance_valid(pl) or craft == null or not is_instance_valid(craft):
			return
		var f := _flags()
		var dd := 0            ## deaths this tick
		var hurt_now := false  ## a hit this tick
		if vit != null:
			var hp := float(vit.get("health"))
			var dn := int(vit.get("deaths"))
			if dn > dn_prev:
				dd = dn - dn_prev
				n.deaths = int(n.deaths) + dn - dn_prev
				if not w.is_empty():
					w.deaths = int(w.deaths) + dn - dn_prev
					w.dmg = str(vit.get("last_damage"))
				print("E2HOLD DEATH t %.2f surv %s deaths %d -> %d, last damage '%s', the death camera %s, walk %d %s, body at %s (craft frame)" % [_ts(), _sv(), dn_prev, dn, str(vit.get("last_damage")), "running" if game.get_node_or_null("C1DeathCam") != null else "not running", int(w.get("n", 0)), String(w.get("ph", "")), _at()])
			elif hp < hp_prev - 0.01:
				hurt_now = true
				n.hurt = int(n.hurt) + 1
				if not w.is_empty():
					w.hurt = int(w.hurt) + 1
					w.dmg = str(vit.get("last_damage"))
				if int(n.hurt_lines) < 200:
					n.hurt_lines = int(n.hurt_lines) + 1
					print("E2HOLD HURT t %.2f surv %s hp %.1f -> %.1f '%s', walk %d %s, body at %s (craft frame)" % [_ts(), _sv(), hp_prev, hp, str(vit.get("last_damage")), int(w.get("n", 0)), String(w.get("ph", "")), _at()])
			hp_prev = hp
			dn_prev = dn
		var xf: Transform3D = craft.global_transform
		if has_xf:
			var dp := xf.origin.distance_to(prev_xf.origin)
			var da := rad_to_deg((prev_xf.basis.get_rotation_quaternion().inverse() * xf.basis.get_rotation_quaternion()).get_angle())
			if dp > 0.001 or da > 0.05:
				n.moved = int(n.moved) + 1
				moved_max = maxf(moved_max, dp)
				turn_max = maxf(turn_max, da)
				if not w.is_empty(): w.moved = maxf(float(w.moved), dp)
				if not st.is_empty(): st.moved = maxf(float(st.moved), dp)
				if int(n.moved_lines) < 30:
					n.moved_lines = int(n.moved_lines) + 1
					print("E2HOLD CRAFT moved t %.2f surv %s by %.4f m / %.3f deg in one tick, walk %d %s" % [_ts(), _sv(), dp, da, int(w.get("n", 0)), String(w.get("ph", ""))])
		prev_xf = xf
		has_xf = true
		var lp: Vector3 = craft.to_local(pl.global_position)
		var frozen := held and has_lp and Vector2(lp.x - prev_lp.x, lp.z - prev_lp.z).length() < 0.0005
		prev_lp = lp
		has_lp = true
		var hold := []
		for x in f:
			if HOLDS.has(x): hold.append(x)
		if not w.is_empty():
			for x in f:
				w.flags[x] = int(w.flags.get(x, 0)) + 1
			if held: w.held = int(w.held) + 1
			if frozen: w.frozen = int(w.frozen) + 1
		if frozen:
			if hold.is_empty(): n.frozen_plain = int(n.frozen_plain) + 1
			else: n.frozen_hold = int(n.frozen_hold) + 1
		if hold.has("cleared"): n.cleared = int(n.cleared) + 1
		if not hold.is_empty():
			if st.is_empty():
				n.stretches = int(n.stretches) + 1
				st = {"k": int(n.stretches), "t0": _ts(), "sv0": _sv(), "walk": int(w.get("n", 0)), "ph": String(w.get("ph", "")), "ticks": 0, "held": 0, "frozen": 0, "flags": {}, "deaths": 0, "hurt": 0, "blasts": 0, "moved": 0.0, "at": str(lp.snapped(Vector3.ONE * 0.01)), "hp0": _hp()}
			st.ticks = int(st.ticks) + 1
			if held: st.held = int(st.held) + 1
			if frozen: st.frozen = int(st.frozen) + 1
			for x in hold:
				st.flags[x] = int(st.flags.get(x, 0)) + 1
		elif not st.is_empty():
			_close()
		if not st.is_empty():   # a death or hit this tick belongs to the stretch it opened or runs in
			st.deaths = int(st.deaths) + dd
			if hurt_now: st.hurt = int(st.hurt) + 1

	func _close() -> void:
		for x in st.flags:
			by_cause[x] = int(by_cause.get(x, 0)) + 1
		if int(n.st_lines) < 300:
			n.st_lines = int(n.st_lines) + 1
			print("E2HOLD STRETCH %d: walk %d %s, t %.2f-%.2f s (%d ticks; W held %d, frozen %d), surv %s -> %s; holds %s; deaths %d, hits %d, blasts near %d, craft moved max %.4f m; hp %s -> %s; body at %s (craft frame) at the start" % [
				int(st.k), int(st.walk), String(st.ph), float(st.t0), _ts(), int(st.ticks), int(st.held), int(st.frozen), String(st.sv0), _sv(), JSON.stringify(st.flags), int(st.deaths), int(st.hurt), int(st.blasts), float(st.moved), String(st.hp0), _hp(), String(st.at)])
		st = {}

	func _on_blast(at, R, D, label) -> void:
		n.blasts = int(n.blasts) + 1
		if pl == null or not is_instance_valid(pl):
			return
		var d: float = (at as Vector3).distance_to(pl.global_position)
		if d <= 40.0:
			n.blasts_near = int(n.blasts_near) + 1
			if not w.is_empty(): w.blasts = int(w.blasts) + 1
			if not st.is_empty(): st.blasts = int(st.blasts) + 1
			if int(n.blast_lines) < 100:
				n.blast_lines = int(n.blast_lines) + 1
				print("E2HOLD BLAST t %.2f surv %s '%s' %.1f m from the body (radius %.1f, damage %.0f), walk %d %s, body at %s (craft frame)" % [_ts(), _sv(), str(label), d, float(R), float(D), int(w.get("n", 0)), String(w.get("ph", "")), _at()])

	func tag(locked: bool) -> String:
		if w.is_empty():
			return ""
		var hs := []
		for x in HOLDS:
			if int(w.flags.get(x, 0)) > 0:
				hs.append("%s %d ticks" % [x, int(w.flags[x])])
		var ev := []
		if int(w.deaths) > 0: ev.append("deaths +%d" % int(w.deaths))
		if int(w.hurt) > 0: ev.append("hits %d" % int(w.hurt))
		if String(w.dmg) != "": ev.append("last damage '%s'" % String(w.dmg))
		if int(w.blasts) > 0: ev.append("blasts near %d" % int(w.blasts))
		if float(w.moved) > 0.0: ev.append("craft moved %.4f m" % float(w.moved))
		if locked:
			n.locks = int(n.locks) + 1
			if not hs.is_empty():
				n.locks_hold = int(n.locks_hold) + 1
				for x in HOLDS:
					if int(w.flags.get(x, 0)) > 0:
						lock_causes[x] = int(lock_causes.get(x, 0)) + 1
		return " [E2HOLD walk %d %s t %.2f s surv %s; W held %d ticks, frozen %d; game hold: %s%s]" % [int(w.n), String(w.ph), float(w.t), String(w.sv), int(w.held), int(w.frozen), "none" if hs.is_empty() else ", ".join(hs), "" if ev.is_empty() else "; " + ", ".join(ev)]

	func summary() -> void:
		if not st.is_empty():
			_close()
		var dstats = dcs.get("stats") if dcs != null else null
		print("E2HOLD: %d walks in %.0f s of game time (%.0f s wall); %d game-hold stretches %s (%d printed); W-held ticks frozen during a game hold %d, frozen with none (the walks' own stops at walls) %d; move command cleared under the probe %d ticks; deaths %d (death camera stats %s), hits %d, survival blasts %d (within 40 m of the body %d), craft moved on %d ticks (max %.4f m, %.3f deg in one tick)" % [
			int(n.walks), _ts(), (Time.get_ticks_msec() - t0) / 1000.0, int(n.stretches), JSON.stringify(by_cause), int(n.st_lines), int(n.frozen_hold), int(n.frozen_plain), int(n.cleared), int(n.deaths), JSON.stringify(dstats) if dstats != null else "-", int(n.hurt), int(n.blasts), int(n.blasts_near), int(n.moved), moved_max, turn_max])
		print("E2HOLD LOCKS: %d LOCKED walks (6+ of 8 dead), %d of them during a game hold %s, %d with none (a cap or geometry lock)" % [int(n.locks), int(n.locks_hold), JSON.stringify(lock_causes), int(n.locks) - int(n.locks_hold)])


## ADD7 DEATH GATE node: after the game every physics tick (process_physics_priority 100001); reads only. Marks the probe's current walk when
## the player's deaths go up, the death camera node C1DeathCam is there, or health is 0.
class DeathGate extends Node:
	var P
	var game
	var vit = null
	var dn_prev := -1

	func setup(p, g) -> void:
		P = p
		game = g
		name = "E2DeathGateV68"
		process_physics_priority = 100001
		var v = game.get("vitals")
		if v != null and (v is Object) and v.get("deaths") != null and v.get("health") != null:
			vit = v
			dn_prev = int(v.get("deaths"))

	func dead_now() -> String:
		if game.get_node_or_null("C1DeathCam") != null:
			return "the death camera"
		if vit != null and float(vit.get("health")) <= 0.0:
			return "health 0"
		return ""

	func _physics_process(_dt: float) -> void:
		var why := dead_now()
		if vit != null:
			var dn := int(vit.get("deaths"))
			if dn != dn_prev:
				why = "a death (deaths %d -> %d, last damage '%s')" % [dn_prev, dn, str(vit.get("last_damage"))]
				dn_prev = dn
				if P.dg_spoil and not String(P.dg_why).begins_with("a death"):
					P.dg_why = why
		if why != "" and not P.dg_spoil:
			P.dg_spoil = true
			P.dg_why = why
