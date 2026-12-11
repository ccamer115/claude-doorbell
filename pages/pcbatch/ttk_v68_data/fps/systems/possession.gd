extends RefCounted
const Recovery = preload("res://fps/systems/recovery.gd")
const V58 := preload("res://fps/v58/loader.gd")   # V58 CRAFT: exit_always_v58
const KeymapV572 := preload("res://fps/v572/keymap.gd")   # V57_2 INPUT (keymap_v572): the dev camera key and the hints
const SeatV58 := preload("res://fps/v58/seat_v58.gd")   # V58 VEHCREW: exit_moving_v58 / exit_drift_v58 (leave a moving vehicle; a craft at speed in the hangar)
const CrewV58 := preload("res://fps/v58/crew_v58.gd")   # V58 VEHCREW: crew_ai_v58 (Marines in a vehicle give you the seat)
const VehDmgP := preload("res://fps/v58/vehdmg_v58.gd")   # V58 VEHDMG: a wreck cannot be entered
const VehSweepExit := preload("res://fps/v66/vehsweep/exit.gd")   # V66 VEHSWEEP (vehsweep_exit_v66): E out of any craft at any time, locked while crash-landing
const BFBoardV66 := preload("res://fps/v66/bfflight/board.gd")   # V66 BFFLIGHT (bfboard_v66, lane 3 #13): board moving land vehicles
const SeatDoor := preload("res://fps/v59/seatdoor/door.gd")   # V59 SEATDOOR (seatdoor_v59): the one seat door; enter / exit_vehicle / release below are its mechanics for the player's body
var game: Node3D
var mode := "ON_FOOT"
var prior := "ON_FOOT"
var seat: PhysicsBody3D
var message := ""

func _blocked_v58(vehicle: PhysicsBody3D, enforce_reach: bool) -> String:   # V58 VEHEXIT: the boarding checks as a question (nothing moves)
	if not enforce_reach:
		return ""
	var door: Vector3 = vehicle.to_global(vehicle.board_anchor)
	if game.player.global_position.distance_to(door)>BFBoardV66.reach(vehicle):   # V66 BFFLIGHT (bfboard_v66, #13): the reach grows with the vehicle's speed (was 4.2)
		return "Approach the marked boarding point"
	var hit := Recovery.ray(game.get_world_3d().direct_space_state,game.player.eye.global_position,door+Vector3.UP,1|4,[game.player.get_rid(),vehicle.get_rid()])
	if not hit.is_empty():
		return "Boarding point is obstructed"
	return ""

func enter(vehicle: PhysicsBody3D, enforce_reach := true) -> bool:
	if SeatDoor.on() and not SeatDoor.inside(game.player):   # V59 SEATDOOR: every caller goes through the door (the rule, the tally); it calls back here for the mechanics
		return bool(SeatDoor.enter(game, game.player, vehicle, "", {"enforce_reach": enforce_reach}).ok)   # V59 SEATDOOR
	if VehDmgP.wrecked(vehicle):   # V58 VEHDMG
		message = "Wreck · cannot be entered"
		return false
	var mixed_v58 := false   # V58 VEHEXIT (seat_swap_one_v58): you take ONE seat of a crewed vehicle; the rest of the crew stays and keeps working
	var role_v58 := ""
	if mode == "ON_FOOT" and vehicle.occupied and CrewV58.crewed(vehicle) and SeatV58.swap_on():
		role_v58 = CrewV58.swap_pick(vehicle)
		if SeatV58.control_check_after:   # gauge control: the old order, the crewman leaves before the checks
			CrewV58.swap_out(vehicle, role_v58)
		var why := _blocked_v58(vehicle, enforce_reach)   # check first, then swap: a refusal leaves the crew as it was
		if why != "":
			message = why
			return false
		if V58.flag("refuse_keep_crew_v58") and CrewV58.swap_would_empty(vehicle, role_v58) and vehicle.has_method("can_exit_at_rest_v58") and not vehicle.can_exit_at_rest_v58():   # V58 FIXSEAT (C4-09): a one-man crew would be put out by the full yield and THEN the player refused (tipped over, carried, no ground under a wheel): refuse first, the Marine stays
			message = "Seat unavailable; stop / land first"
			return false
		mixed_v58 = CrewV58.swap_out(vehicle, role_v58) if not SeatV58.control_check_after else vehicle.get("crew_v58") != null
	elif mode == "ON_FOOT" and vehicle.occupied and CrewV58.crewed(vehicle):   # V58 VEHCREW: a crewed vehicle: the AI crew gets out and gives you the seat (Halo-style)
		CrewV58.yield_to_player(vehicle)
	if mode != "ON_FOOT" or (vehicle.occupied and not mixed_v58) or (not mixed_v58 and not BFBoardV66.may_board(vehicle) and not load("res://fps/v66/l2feel/settle.gd").resting(vehicle)):   # V58 VEHEXIT: + the mixed seat   # J-97 #32 (settle_v66): a craft resting on its gear at the ground's angle may be boarded   # V66 BFFLIGHT (bfboard_v66, #13): may_board = can_exit(), or a land vehicle rolling under board_max_kmh
		message = BFBoardV66.refusal(vehicle, "Seat unavailable; stop / land first")   # V66 BFFLIGHT (bfboard_v66): says when it is the speed
		return false
	if enforce_reach and role_v58 == "":   # V58 VEHEXIT: the swap path has asked already
		var door: Vector3 = vehicle.to_global(vehicle.board_anchor)
		if game.player.global_position.distance_to(door)>BFBoardV66.reach(vehicle):   # V66 BFFLIGHT (bfboard_v66, #13): the reach grows with the vehicle's speed (was 4.2)
			message = "Approach the marked boarding point"
			return false
		var hit := Recovery.ray(game.get_world_3d().direct_space_state,game.player.eye.global_position,door+Vector3.UP,1|4,[game.player.get_rid(),vehicle.get_rid()])
		if not hit.is_empty():
			message = "Boarding point is obstructed"
			return false
	seat = vehicle
	seat.occupied = true
	if mixed_v58:
		SeatV58.set_player_role(vehicle, role_v58)   # V58 VEHEXIT: the seat you took; the AI crew keep theirs
	mode = vehicle.kind
	game.player.set_active(false)
	game.player.global_transform = seat.seat_anchor.global_transform
	game.cancel_inputs()
	game.select_controlled_camera()
	message = "Seat secured · E to exit when stopped / landed"
	load("res://fps/v58/squad_v58.gd").on_player_seated(game, vehicle)   # V58 SQUAD (squad_board_v58): a squad on Follow boards the free seats through the crew seat door
	return true

func exit_vehicle() -> bool:
	if seat == null or mode == "DEV":
		return false
	if SeatDoor.on() and not SeatDoor.inside(game.player):   # V59 SEATDOOR
		return bool(SeatDoor.exit(game, game.player, "use").ok)   # V59 SEATDOOR
	if VehSweepExit.locked(seat):   # V66 VEHSWEEP (vehsweep_exit_v66, Costa 28 Nov): crash-landing = a full lock, nothing gets you out
		VehSweepExit.stats["locked_refusals"] = int(VehSweepExit.stats["locked_refusals"]) + 1
		message = VehSweepExit.lock_text()
		return false
	var always: bool = V58.flag("exit_always_v58") and seat.has_method("can_bail")   # V58 CRAFT (R-P572-1): a stopped craft always lets you out, or says exactly what to do
	var bail: bool = always and not seat.can_exit() and seat.can_bail() and not VehSweepExit.airborne(seat)   # V66 VEHSWEEP: a craft hanging in the air is left as a moving one (you fall, it falls)
	var moving_v58: bool = not seat.can_exit() and not bail and SeatV58.exit_moving(seat)   # V58 VEHCREW: E out of a moving land vehicle, or a craft at speed in the hangar
	if not seat.can_exit() and not bail and not moving_v58:   # V58 VEHCREW: + not moving_v58
		message = seat.exit_instruction() if always else "Stop and land before exiting"   # V58 CRAFT
		return false
	var p = SeatV58.exit_pose(game.player,seat) if moving_v58 else Recovery.exit_pose(game.player,seat,seat.exit_candidates)   # V58 VEHCREW
	var p_v66 = null if moving_v58 else load("res://fps/v66/craftw1/loader.gd").exit_pose(game.player,seat)   # V66 CRAFTW1 (craftw1_walk_v66): a walk-in craft's pilot stands up beside his seat, on the walk floor; null for anything else
	if p_v66 == null and not moving_v58:
		p_v66 = load("res://fps/v66/bfflight/walkin.gd").exit_pose(game.player,seat)   # V66 BFFLIGHT (bfwalkin_v66, #37): the parked walk-in Pelican's pilot stands up at the front of the troop bay; null otherwise
	if p_v66 != null:
		p = p_v66
	if p == null and always and not moving_v58:   # V58 CRAFT: a ring of spots round the hull before giving up   # V58 VEHCREW: + not moving_v58
		p = Recovery.exit_pose(game.player,seat,Recovery.ring_candidates())
		if p == null and bail:
			p = SeatV58.bail_drop_pose(game.player,seat)   # a craft stopped above the deck: step down onto it   # V58 FIXSEAT (bail_settle_v58): outside the hull footprint, so the craft can land where it is (OFF = the old ring drop)
	if p == null:
		message = "Exit blocked: no clear floor beside the craft · crawl clear (W/S slow, Z/C turn) toward open deck and press E again, or F5 recovers the craft" if always else "Exit blocked · clear a door or use recovery"   # V58 CRAFT
		return false
	if bail:
		seat.stop()   # V58 CRAFT: leave a parked/hovering craft, not a flying one
		SeatV58.settle_after_bail(seat)   # V58 FIXSEAT (bail_settle_v58, C4-01): a plane-mode craft left above the deck drifts down and lands itself, so it can be boarded again
	if moving_v58:
		SeatV58.start_after_exit(seat)   # V58 VEHCREW: not stopped: the land vehicle coasts on a light brake, the craft drifts on and settles
	var yaw: float = seat.rotation.y
	var carry_v58: Vector3 = SeatV58.exit_carry(seat) if moving_v58 else Vector3.ZERO   # V58 VEHEXIT: a share of the craft's velocity (R-V58-C-11)
	if SeatV58.ai_aboard(seat):   # V58 VEHEXIT (seat_swap_one_v58): crew still sit in the vehicle: it stays occupied and their seats are theirs
		SeatV58.reset_player_role(seat)
	else:
		seat.occupied = false
	load("res://fps/v58/squad_v58.gd").on_player_left(game, seat)   # V58 SQUAD (squad_board_v58): the followers aboard get out after him, one at a time
	seat = null
	mode = "ON_FOOT"
	game.player.position = p
	if V58.flag("upright_exit_v58"):   # V58 BODYFIX (play note 4): the seat anchor's whole basis was copied to the body on boarding (a rolled landing = a tilted body); leaving sets yaw only
		game.player.basis = Basis(Vector3.UP, yaw)
		game.player.eye.rotation = Vector3.ZERO
		game.player.velocity = Vector3.ZERO
	else:
		game.player.rotation.y = yaw
	game.player.eye.rotation.x = 0
	game.player.set_active(true)
	if carry_v58 != Vector3.ZERO:
		SeatV58.leave_air(game.player,carry_v58)   # V58 VEHEXIT: set_active zeroes velocity; the body leaves with some of the craft's speed and falls
	game.player.eye.make_current()
	game.cancel_inputs()
	message = "On foot"
	return true

func toggle_dev() -> void:
	if mode == "DEV":
		if seat != null:
			mode = prior
			seat.inspection_frozen = false
			game.select_controlled_camera()
		else:
			var p = Recovery.supported_pose(game.player,game.dev.position)
			if p == null:
				p = Recovery.supported_pose(game.player,game.player.last_safe)
			if p == null:
				game.reset_player("demo")
				return
			game.player.position = p
			game.player.rotation.y = game.dev.rotation.y
			game.player.eye.rotation.x = clampf(game.dev.rotation.x,-1.35,1.35)
			game.player.set_active(true)
			game.player.eye.make_current()
			mode = "ON_FOOT"
	else:
		prior = mode
		game.dev.global_transform = game.get_viewport().get_camera_3d().global_transform
		if seat != null:
			seat.inspection_frozen = true
			seat.stop()
		game.player.set_active(false)
		mode = "DEV"
		game.dev.camera.make_current()
	game.cancel_inputs()
	message = "DEV inspection · "+KeymapV572.dev_label()+" restores previous owner" if mode == "DEV" else "Control restored safely"

func release() -> void:
	if seat != null and SeatDoor.on() and not SeatDoor.inside(game.player):   # V59 SEATDOOR: a death or a reset out of a seat is an exit through the door too (never refused); with no seat the rest runs as before
		if bool(SeatDoor.exit(game, game.player, "release").ok):   # V59 SEATDOOR
			return   # V59 SEATDOOR (not ok = the seat no longer exists: the lines below set the body free, as before)
	if seat != null:
		load("res://fps/v58/squad_v58.gd").on_player_left(game, seat)   # V58 SQUAD: a death or a reset is a leaving too
		seat.inspection_frozen = false
		if V58.flag("release_crew_v58") and SeatV58.ai_aboard(seat):   # V58 FIXSEAT (release_crew_v58, C3-01 / C4-02): a death or a reset is a leaving like exit_vehicle's: crew still aboard keep the vehicle, the player's seat goes back to theirs
			SeatV58.reset_player_role(seat)
		else:
			seat.occupied = false
			seat.stop()
	seat = null
	mode = "ON_FOOT"
	if V58.flag("upright_exit_v58"):   # V58 BODYFIX (play note 4): released out of a craft (destroyed, reset): upright too
		game.player.basis = Basis(Vector3.UP, game.player.rotation.y)
		game.player.eye.rotation = Vector3(0.0, 0.0, 0.0)
	game.player.set_active(true)
	game.player.eye.make_current()
	game.cancel_inputs()

func validate() -> bool:
	return (game.player.active == (mode == "ON_FOOT")) and ((seat == null) == (mode == "ON_FOOT" or (mode == "DEV" and prior == "ON_FOOT")))
