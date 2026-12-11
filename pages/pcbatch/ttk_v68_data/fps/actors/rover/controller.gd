# Single bounded VehicleBody3D trial; retained only if route/contact gauges pass.
extends VehicleBody3D
const Recovery = preload("res://fps/systems/recovery.gd")
const BFFlightV66 := preload("res://fps/v66/bfflight/flight.gd")   # V66 BFFLIGHT (lane 3, bfground_v66): the 29 Nov ground speeds and the throttle slew
const GearV67 := preload("res://fps/v67/gear/gear.gd")   # V67 GEARDMG (geardmg_v67): shot-out wheels (the wheeled path here) and broken treads (vehicle_v58 _hover_tick)
var bf66: Dictionary = {}   # V66 BFFLIGHT: the slewed throttle ({} until the hook runs)
const HogV58 := preload("res://fps/v58/hog_v58.gd")   # V58 ANIMVEH: the Warthog's turret, seats, steering wheel and shocks (fps/v58/hog_v58.gd); a node child, null when all three switches are off
var hog: Node3D   # V58 ANIMVEH
const SeatV58 := preload("res://fps/v58/seat_v58.gd")   # V58 VEHCREW: the seated figure, the coast after a moving exit
var coast_v58 := false   # V58 VEHCREW (exit_moving_v58): left at speed: it rolls on and stops by friction before the parked hold takes it again
var crew_v58: Node = null   # V58 VEHCREW (crew_ai_v58): the AI crew that drives it (fps/v58/crew_v58.gd); null = nobody or the player
var vd_wreck := false   # V58 VEHDMG (vehdmg_v58): destroyed: a frozen wreck, not drivable, not enterable (fps/v58/vehdmg_v58.gd)
var falling := false   # V58 ANIMVEH: dropped from a Pelican's hook: gravity acts until the wheels are down again (an empty Warthog is otherwise held still)
var falling_t := 0.0
var variant_v58: Dictionary = {}   # V58 REQVAR (fps/v58/reqvar/warthog_var_v58.gd): a Warthog variant's row (its GLB carries the gun, seats and wheel); {} = the standing Warthog, which never reads it
var carried := false   # V58 ANIMVEH: slung under a Pelican (fps/v58/carry_v58.gd); nobody can board it then
var tuning: Dictionary
var kind := "ROVER"
var display_name := "Rover / driver"
var occupied := false
var inspection_frozen := false
var paused := true
var board_anchor := Vector3(-2.6,-0.8,0)
var exit_candidates := [Vector3(-2.6,-0.75,0),Vector3(2.6,-0.75,0),Vector3(-2.6,-0.75,1.5),Vector3(2.6,-0.75,1.5)]
var wheels: Array[VehicleWheel3D] = []
var chassis: CollisionShape3D
var spawn_pose: Transform3D
var model: Node3D
var contact_count := 0
var impact := 0.0
var load_value := 0.0
var reversing := false
var contact_debug: Array = []
var drift_angle := 0.0
var rear_grip := 2.0
var drifting := false
var last_finite_pose := Transform3D.IDENTITY
var pending_pose := Transform3D.IDENTITY
var reset_pending := false
var invalid_recoveries := 0
var seat_anchor: Marker3D
var grip_demand := 0.0
var previous_velocity := Vector3.ZERO

func setup(t: Dictionary) -> void:
	tuning = t
	board_anchor = Vector3(t.boardAnchor[0],t.boardAnchor[1],t.boardAnchor[2])
	exit_candidates.clear()
	for p in t.exitCandidates:
		exit_candidates.append(Vector3(p[0],p[1],p[2]))
	seat_anchor = Marker3D.new()
	seat_anchor.name = "DriverSeat"
	seat_anchor.position = Vector3(t.seat[0],t.seat[1],t.seat[2])
	add_child(seat_anchor)
	mass = 1700
	collision_layer = 4
	# Infantry resolves against vehicle layer 4. The rover solver must not react to
	# the same capsule being re-enabled during an atomic seat/exit transaction.
	collision_mask = 1|4|512   # V61 SHIP-A: + 512, r7's walk-only fills (step ramps, slot plates)
	continuous_cd = true
	max_contacts_reported = 12
	contact_monitor = true
	linear_damp = 0.15
	angular_damp = 1.0
	center_of_mass_mode = RigidBody3D.CENTER_OF_MASS_MODE_CUSTOM
	center_of_mass = Vector3(0,-0.30,0)
	chassis = CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(3.5,1.2,6.0)
	chassis.shape = box
	chassis.position.y = 0.65
	add_child(chassis)
	var cage := CollisionShape3D.new()
	var cage_box := BoxShape3D.new()
	cage_box.size = Vector3(2.4,1.1,2.0)
	cage.shape = cage_box
	cage.position = Vector3(0,1.5,0.2)
	add_child(cage)
	model = load(String(variant_v58.get("glb","res://fps/assets/models/rover.glb"))).instantiate()   # V58 REQVAR: a variant's own complete model; the standing Warthog's path when variant_v58 is empty
	load("res://fps/v65/lod/meshlod.gd").apply(model, "rover")   # V65 LOD (meshlod_v65): the one visibility-range helper
	add_child(model)
	# The Godot VehicleBody convention is +Z. Our visual nose is -Z;
	# invert engine force and steering intentionally, without rotating the asset.
	for name_id in ["WheelFL","WheelFR","WheelRL","WheelRR"]:
		var wheel := VehicleWheel3D.new()
		wheel.name = name_id+"Physics"
		wheel.position = Vector3(-1.45 if "L" in name_id else 1.45,0.45,-1.85 if "F" in name_id else 1.85)
		wheel.wheel_radius = 0.7
		wheel.wheel_rest_length = 0.55
		wheel.suspension_travel = 0.35
		wheel.suspension_stiffness = 36
		wheel.damping_compression = 4.4
		wheel.damping_relaxation = 5.8
		wheel.suspension_max_force = 21000
		wheel.wheel_friction_slip = 2.0
		wheel.wheel_roll_influence = 0.08
		wheel.use_as_traction = true
		wheel.use_as_steering = "F" in name_id
		add_child(wheel)
		var pivot: Node3D = model.find_child(name_id,true,false)
		if pivot != null:
			pivot.reparent(wheel,false)
			pivot.position = Vector3.ZERO
		wheels.append(wheel)
	position = Vector3(t.spawn[0],t.spawn[1],t.spawn[2])
	rotation.y = t.yaw
	spawn_pose = transform
	reset_physics_interpolation()
	last_finite_pose = transform
	if not variant_v58.is_empty() or HogV58.turret_on() or HogV58.seats_on() or HogV58.wheels_on():   # V58 ANIMVEH   # V58 REQVAR: a variant always has its hog node (it adopts the model's own gun, wheel and seats)
		hog = HogV58.new()
		add_child(hog)
		hog.setup(self,get_parent())

func stop() -> void:
	linear_velocity = Vector3.ZERO
	angular_velocity = Vector3.ZERO
	engine_force = 0
	brake = 180
	load_value = 0
	steering = 0

func set_paused(value: bool) -> void:
	paused = value
	# SceneTree pause stops the physics server without changing this body mode.

# V58 CRAFT (exit_always_v58, R-P572-26): a stopped rover (even on its side) can always be climbed out of; can_exit() stays the strict rule for boarding.
func can_bail() -> bool:
	return occupied and linear_velocity.length()<1.5

func exit_instruction() -> String:
	return "Moving · hold Space to brake to a stop, then E"

func can_exit() -> bool:
	return can_exit_v58(true)

# V58 FIXSEAT (refuse_keep_crew_v58, C4-09): can_exit() split so the boarding check can ask "would it let a player in once it stood still" (everything but the speed) BEFORE a lone driver is put out of his seat.
func can_exit_at_rest_v58() -> bool:
	return can_exit_v58(false)

func can_exit_v58(check_speed: bool) -> bool:
	if vd_wreck:   # V58 VEHDMG: a wreck cannot be entered
		return false
	if hog != null:   # V58 ANIMVEH: the seat nearest the player becomes the boarding point (and the pilot's seat) before the reach test reads it
		hog.refresh_candidate()
	if carried:
		return false
	if (check_speed and linear_velocity.length()>0.6) or absf(rotation.x)>0.35 or absf(rotation.z)>0.35:
		return false
	var space := get_world_3d().direct_space_state
	for wheel in wheels:
		var a := to_global(Vector3(wheel.position.x,0.3,wheel.position.z))
		var hit := Recovery.ray(space,a,a-Vector3.UP*1.8,1|4,[get_rid()])
		if hit.is_empty() or hit.normal.y<0.7:
			return false
	return true

func _integrate_forces(state: PhysicsDirectBodyState3D) -> void:
	if reset_pending or not state.transform.is_finite() or not state.linear_velocity.is_finite() or not state.angular_velocity.is_finite():
		state.transform = pending_pose if reset_pending else last_finite_pose
		state.linear_velocity = Vector3.ZERO
		state.angular_velocity = Vector3.ZERO
		reset_pending = false
	if inspection_frozen or (not occupied and not falling and not coast_v58):   # V58 ANIMVEH: not while falling from the hook   # V58 VEHCREW: + not coasting
		# Hold parked suspension without switching the engine's body freeze mode.
		state.linear_velocity = Vector3.ZERO
		state.angular_velocity = Vector3.ZERO
	if state.transform.is_finite():
		last_finite_pose = state.transform
	contact_debug.clear()
	for i in range(state.get_contact_count()):
		contact_debug.append({"point":str(state.get_contact_collider_position(i)),"normal":str(state.get_contact_local_normal(i))})

func tick(dt: float, cmd: Dictionary) -> void:
	if paused or vd_wreck:   # V58 VEHDMG: + a wreck does nothing
		return
	SeatV58.figure_tick(self)   # V58 VEHCREW (seat_figure_v58)
	SeatV58.coast_tick(self, dt)   # V58 VEHCREW (exit_moving_v58)
	var player_cmd_v58 := cmd   # V58 VEHEXIT: the gunner's keys stay the player's while the AI drives
	if crew_v58 != null:
		cmd = crew_v58.drive_cmd(self, cmd)   # V58 VEHCREW (crew_ai_v58): the AI driver's keys
	if hog != null:   # V58 ANIMVEH
		hog.tick(dt,player_cmd_v58 if SeatV58.ai_drives(self) else cmd)   # V58 VEHEXIT: the AI drives and the player works the gun
	if falling:   # V58 ANIMVEH: the fall from the cargo hook ends when three wheels are down and it has nearly stopped
		falling_t += dt
		var down := 0
		for wl in wheels:
			if wl.is_in_contact():
				down += 1
		if falling_t>0.4 and down>=3 and linear_velocity.length()<1.0:
			falling = false
			falling_t = 0.0
	if inspection_frozen or not occupied or (hog != null and hog.parked()):   # V58 ANIMVEH: the gunner and the passenger leave the Warthog parked
		engine_force = 0
		brake = SeatV58.idle_brake(self)   # V58 VEHCREW: 180 parked; the light coast brake after a moving exit
		load_value = 0
		previous_velocity = linear_velocity
		return
	var move: Vector2 = cmd.get("move",Vector2.ZERO)
	var forward_speed := linear_velocity.dot(-basis.z)
	var throttle: float = BFFlightV66.slew(self,-move.y,dt)   # V66 BFFLIGHT (bfground_v66, #18): the throttle slews (no jolt to max); off = -move.y
	var opposing := throttle*forward_speed < -0.5
	brake = 60.0 if cmd.get("rise",false) else 45.0 if opposing else 2.0 if absf(throttle)<0.1 else 0.0
	var limit: float = tuning.maximum if throttle>=0 else tuning.reverse
	engine_force = -throttle*mass*float(tuning.acceleration)/4.0 if not opposing and absf(forward_speed)<limit and brake<40 else 0.0
	reversing = throttle<0 and not opposing
	load_value = absf(throttle) if brake<40 else 0
	var desired: float = -move.x*float(tuning.steering)*lerpf(1,0.38,clampf(absf(forward_speed)/30,0,1))
	steering = move_toward(steering,desired,dt*1.25)
	# Progressive breakaway rather than a high-speed grip switch.
	var speed_demand := smoothstep(10.0,20.0,linear_velocity.length())
	var steer_demand := smoothstep(0.24,0.95,absf(move.x))
	grip_demand = speed_demand*steer_demand
	var desired_grip: float = lerpf(2.0,float(tuning.rearDriftGrip),grip_demand)
	# Rebuild lateral support before a long arcade drift turns into a spin.
	if absf(drift_angle)>38:
		desired_grip = maxf(desired_grip,1.15)
	if cmd.get("rise",false) and absf(forward_speed)>8 and absf(move.x)>0.1:
		desired_grip = minf(desired_grip,0.65)
	rear_grip = move_toward(rear_grip,desired_grip,dt*2.5)
	drifting = rear_grip<1.2 and absf(drift_angle)>6
	for wheel in wheels:
		wheel.wheel_friction_slip = 2.0 if wheel.use_as_steering else rear_grip
	GearV67.wheel_step(self, dt)   # V67 GEARDMG (geardmg_v67): a shot-out wheel on its rim grips little and scrapes (off: returns at once)
	drift_angle = rad_to_deg(atan2(linear_velocity.dot(basis.x),maxf(0.5,absf(forward_speed))))
	var acceleration := (linear_velocity-previous_velocity)/maxf(dt,0.001)
	impact = maxf(0,linear_velocity.distance_to(previous_velocity)-1)
	previous_velocity = linear_velocity
	# Bounded chassis settle; wheels keep their actual suspension transforms.
	model.rotation.x = lerpf(model.rotation.x,clampf(acceleration.dot(-basis.z)*0.002,-0.03,0.025),1-exp(-dt*9))
	model.rotation.z = lerpf(model.rotation.z,clampf(-acceleration.dot(basis.x)*0.0015,-0.025,0.025),1-exp(-dt*9))
	contact_count = 0
	for wheel in wheels:
		if wheel.is_in_contact():
			contact_count += 1
	# Actual speed is limited with longitudinal drag above the configured envelope.
	if linear_velocity.length()>float(tuning.maximum)+0.5:
		apply_central_force(-linear_velocity.normalized()*mass*6)

func safe_reset(player: CharacterBody3D) -> bool:
	if vd_wreck:   # V58 VEHDMG: a wreck stays where it is
		return false
	var space := get_world_3d().direct_space_state
	var excluded: Array[RID] = [get_rid()]
	if not player.active:
		excluded.append(player.get_rid())
	var box := BoxShape3D.new()
	box.size = Vector3(3.5,2.8,6)
	var pose := spawn_pose
	pose.origin += Vector3.UP*1.0
	if not Recovery.clear_shape(space,box,pose,1|2|4,excluded):
		return false
	reset_pending = true
	pending_pose = spawn_pose
	transform = spawn_pose
	reset_physics_interpolation()
	stop()
	rear_grip = 2.0
	drifting = false
	drift_angle = 0
	grip_demand = 0
	previous_velocity = Vector3.ZERO
	model.rotation = Vector3.ZERO
	return true
