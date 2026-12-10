## V58 lane VEHICLES (wave 5, S-2026-11-06-V58): Astra's N07-B9 vehicles in the body game. Everything here is fiction (a video game).
## ONE class, one data row per vehicle (data/v58/vehicles.json, read through fps/v58/loader.gd): it extends the Warthog's rover controller (fps/actors/rover/controller.gd), so the
## drive (engine, brake, steering, drift grip), the exit rules (can_exit, can_bail, exit_instruction), safe_reset, the state hold when nobody sits and the camera/possession mode "ROVER"
## are the rover's own. What a row adds:
##   type "wheeled"  VehicleWheel3D at each WHEEL_n node, the package's STEER_n / SUSPENSION_n / WHEEL_n nodes animated from the physics wheels (steer, swing-arm, spin)  (Mongoose)
##   type "hover"    ride-height springs at the package's HOVER_n nodes (+ two side points), thrust, yaw rate, levelling, side-slip damping; fixed paired guns at MUZZLE nodes  (Ghost)
##   type "hover" also carries the Scorpion and the Wraith: ride springs at their SUSPENSION_n / HOVER_n nodes (a tank is a hover with a low ride, hard side grip and slow turns), the main gun a
##                   TURRET (yaw) / BARREL (pitch) / MUZZLE rig that slews to the point under the cross; the driver fires it with the left mouse button
##   type "static"   a placed vehicle: its compound collider on the floor, not boardable (any row can be set to it)
## Astra's metres: +Z nose. The rover's nose is -Z, so the model is turned PI about Y and every node position goes through that turn. Seats, colliders, wheels and muzzles all come
## from the package's own nodes (the swap contract): swapping the GLBs swaps the vehicle. Astra candidates, not approved (R-P572-50).
## The vehicles are NOT in game.vehicles (that list is the six craft and the Warthog, read by audio, the state guard, doors and PARKED58); they live in game.veh58.
extends "res://fps/actors/rover/controller.gd"

const V58 := preload("res://fps/v58/loader.gd")
const VehFix := preload("res://fps/v58/vehfix_v58.gd")   # V58 VEHFIX: the shot-only layer of the hangar hulls
const LookV60 := preload("res://fps/v60/look/loader.gd")   # V60 LOOK (rider_v60): the passenger's body
const VehDmg := preload("res://fps/v58/vehdmg_v58.gd")   # V58 VEHDMG: vehicle hit points, damage and wrecks
const TankTilt := preload("res://fps/v581/tanktilt.gd")   # V58_1 TANKTILT: the sign of the throttle lean, behind tanktilt_v581
const InsideBoard := preload("res://fps/v66/elephantfix/insideboard.gd")   # ELEPHANTFIX (insideboard_v66): seats boarded from inside the hull
const TreadSeatV61 := preload("res://fps/v61/veh/treadseat.gd")   # V61 VEH (treadseat_v61, P60-6): the Scorpion's tread passenger seats, from the package's SEAT_PASSENGER_n nodes
const ClimbV61 := preload("res://fps/v61/veh/climb.gd")   # V61 VEH (climb_v61, P60-11): the climb reach is a share of the hull's height, the springs see the whole footprint
const ShellV61 := preload("res://fps/v61/veh/shell.gd")   # V61 VEH (shellspeed_v61, wraithaoe_v61; P60-8, P60-9): the Scorpion's faster shell, the Wraith's bigger one
const RevV61 := preload("res://fps/v61/veh/reverse.gd")   # V61 VEH (reversesteer_v61, P60-10): a reversing tank steers like a car
const WfxVoices := preload("res://fps/v64/wfx/voices.gd")   # V64 WFX (sndtail_v64)
const WfxRecoil := preload("res://fps/v64/wfx/recoil.gd")   # V64 WFX (vrecoil_v64): the drawn jolt of a recoiling gun
const WfxImpact := preload("res://fps/v64/wfx/impact3d.gd")   # V64 WFX (impact3d_v64): the shell blast in 3D
const VG66 := preload("res://fps/v66/vulghost/loader.gd")   # VULGHOST (ghostfix_v66): the Ghost's arc, fire rate and boost
const CobraLockV66 := preload("res://fps/v66/cobralock/lock.gd")   # V66 COBRALOCK (cobralock_v66): LOCKDOWN mode (Z), the twin-barrel pair, the lockdown railgun
const ElephantDeployV66 := preload("res://fps/v66/elephantdeploy/deploy.gd")   # J-90 ELEPHANTDEPLOY (elephantdeploy_v66): DEPLOY (Z), immobile, the mini-firebase spawn point
const GunLookJ97 := preload("res://fps/v66/gunlook/gunlook.gd")   # J-97 FX (rotary_v66, salvo_v66, tracers_v66): bound rotary guns, rocket salvos, 3D tracers
const BeetleGunsV67 := preload("res://fps/v67/beetleguns/beetleguns.gd")   # V67S4b BEETLEGUN (beetleguns_v67, #123): the Titan Beetle's three guns
const LightBolt := preload("res://fps/v65/vfx2/lightbolt.gd")   # J-20261128-80: the light craft's bolts as real projectiles (lightbolt_j80, OFF); the fire-rate scale (firerate_r2, OFF)
const FireSndV68 := preload("res://fps/v68/firesnd/firesnd.gd")   # V68 FIRESND (firesnd_v68): your own cannon's report, the same every shot
const Vfx2Glue := preload("res://fps/v65/vfx2/glue.gd")   # V65 VFX2 (vfx2_v65): the approved WFX-01 Phase 2 Stage 2 packages draw the shot

var row: Dictionary = {}
var actor_id := ""
var vtype := "wheeled"
var drivable := true
var game: Node3D
var astra: Node3D
var seats: Array = []                  # [{id, role, seat: Vector3, boards: [Vector3]}] in body metres
var role := "driver"
var candidate := "driver"
var wheel_rows: Array = []             # [{vw, wheel, steer, susp, arm, spin, base_y}]
var hover_pts: Array = []              # body-space points
var muzzle_nodes: Array = []
var guns: Dictionary = {}
var fire_cd := 0.0
var shots_fired := 0
var hits := 0
var sound_plays := 0
var muzzle_i := 0
var aim_point := Vector3.ZERO
var bolts: Array = []
var voices: Array[AudioStreamPlayer3D] = []
var voice_i := 0
var engine_idle: AudioStreamPlayer3D
var engine_load: AudioStreamPlayer3D
var ground_off := 0.0                  # body-origin height above the ground when parked (negative of it is the board point's y)
var ride := 0.0
var settle := 0
var was_occ := false
var hover_grounded := 0
var turret_node: Node3D
var barrel_node: Node3D
var turret_yaw := 0.0
var turret_pitch := 0.0
var rng := RandomNumberGenerator.new()
# V58 VEH2 (vehicles round 2; data/v58/veh2.json): the arcing rounds, the coax gun, the pause list
var shells: Array = []                 # [{pos, vel, node, age, path: PackedVector3Array}]
var blasts: Array = []                 # [{node, left, total}]
var last_blast := Vector3.ZERO
var last_blast_radius := 0.0
var last_shell_path: Array = []
var last_shell_v0 := Vector3.ZERO
var last_shell_flight := 0.0
var shells_fired := 0
var shell_blasts := 0
var imp_us: Dictionary = {}            ## V58 VEHFIX sensor: the last impact's cost by part, microseconds
var splash_victims := 0
var rounds_cfg: Dictionary = {}
var sec: Dictionary = {}
var sec_turret: Node3D
var sec_muzzles: Array = []
var sec_yaw := 0.0
var sec_cd := 0.0
var shots2 := 0
var hits2 := 0
var sound2 := 0
var muzzle2_i := 0
var want_pitch := 0.0                  # the elevation the barrel is slewing to (rounds mode)
var rev_sense_v61 := 1.0               # V61 VEH (reversesteer_v61): +1 forward steering, -1 reverse steering (a car's), eased through zero
## Gauge control only (VEHPAUSE): the pause list is skipped, as before VEH2.
static var control_skip_pause := false


static func on() -> bool:
	return V58.flag("vehicles_v58")


## The rows whose own switch is on (REACH_<ID>_V58=off removes one).
static func rows() -> Array:
	var out: Array = []
	if not on():
		return out
	for r in V58.value("vehicles", "vehicles", []):
		if V58.flag(String(r.flag)):
			out.append(r)
	out = load("res://fps/v65/vehicles/loader.gd").apply_rows(out)   # V65 VEH0 (veh0_v65): a live vehicle package replaces / joins a row; OFF unchanged
	return load("res://fps/v61/r7/layout_r7.gd").veh_rows(out)   # V61 SHIP-A (sof_r7_v61): each vehicle on its r7 stand row; the same rows when OFF


## V58 VEH2: a round-2 switch (the master and the item).
static func v2(item: String) -> bool:
	return V58.flag("veh2_v58") and V58.flag(item)


static func floor_y() -> float:
	return float(V58.value("vehicles", "floor_y", 0.06))


# ---- build ----------------------------------------------------------------------------------------------------------------------------------------------

## A node's transform in `stop`'s local frame (stop's own transform excluded).
static func chain(n: Node, stop: Node) -> Transform3D:
	var xf := Transform3D.IDENTITY
	var c: Node = n
	while c != null and c != stop:
		if c is Node3D:
			xf = (c as Node3D).transform * xf
		c = c.get_parent()
	return xf


## V65 VEH0: the id this vehicle's data tables are read by: a package row's tables_from_v65, else actor_id (always actor_id when veh0_v65 is off).
func _tid() -> String:
	return String(row.get("tables_from_v65", actor_id))


func _body_xf(n: Node3D) -> Transform3D:
	return astra.transform * chain(n, astra)


func setup(t: Dictionary) -> void:
	row = t
	add_to_group("nav_stamp_v58")   # V58 FIXFPS (vehicle_grid_v58): the walking grid stamps this vehicle at its parking spot (fps/merge02/nav.gd)
	actor_id = String(t.id)
	vtype = String(t.type)
	drivable = bool(t.get("drivable", true))
	name = "V58_" + actor_id
	display_name = String(t.display)
	kind = "ROVER"
	rng.seed = 5812
	# tuning.id stays "rover": the F6 tuner and the aim lane look the profile up by it (the tuner shows the Warthog's profile; D-V58-VEHICLES-3)
	tuning = {"id": "rover", "maximum": float(t.maximum), "reverse": float(t.reverse), "acceleration": float(t.acceleration), "steering": float(t.steering),
		"rearDriftGrip": float(t.get("rearDriftGrip", 1.3)), "cameraLength": float(t.cameraLength), "cameraHeight": float(t.cameraHeight)}
	BFFlightV66.ground_speeds(self)   # V66 BFFLIGHT (bfground_v66, #17): Costa's 18:49Z km/h table (Warthog 120 ... Elephant 35)
	mass = float(t.mass)
	collision_layer = 4
	collision_mask = 1 | 4 | 512   # V61 SHIP-A: + 512, r7's walk-only fills (step ramps, slot plates)
	continuous_cd = true
	max_contacts_reported = 12
	contact_monitor = true
	linear_damp = 0.15
	angular_damp = 2.5 if vtype == "hover" else 1.0
	center_of_mass_mode = RigidBody3D.CENTER_OF_MASS_MODE_CUSTOM
	center_of_mass = Vector3(0, float(t.get("com_y", 0.5)), 0)
	ride = float(t.get("ride", 0.0)) if vtype == "hover" else 0.0
	ride = load("res://fps/v66/choppergrip/choppergrip.gd").setup(self, ride)   # V66 CHOPPERGRIP (#78): the Dung Beetle on its drum wheels, the drums roll
	ground_off = ride   # refined in _build_hover: the ride points' target height above the floor, less their own height in the body frame
	model = Node3D.new()
	model.name = "Model"
	add_child(model)
	astra = (load(String(t.glb)) as PackedScene).instantiate()
	astra.rotation.y = PI
	model.add_child(astra)
	load("res://fps/v65/lod/meshlod.gd").apply(model, "vehicle_v58")   # V65 LOD (meshlod_v65): the one visibility-range helper
	seat_anchor = Marker3D.new()
	seat_anchor.name = "DriverSeat"
	add_child(seat_anchor)
	if vtype == "hover":
		_build_hover()
	_build_seats()
	_build_colliders()
	if vtype == "wheeled":
		_build_wheels()
	if vtype == "leg_walker":   # V65 VEH0: WALKER's door: its legs, pivots and ride height
		load("res://fps/v65/walker/walker.gd").setup(self)
	_build_guns()
	var y0: float = floor_y() + (ground_off if vtype == "hover" else 0.0) + (0.02 if vtype == "wheeled" else 0.0)
	position = Vector3(float(t.spawn[0]), y0, float(t.spawn[1]))
	rotation.y = float(t.get("yaw", 0.0))
	spawn_pose = transform
	reset_physics_interpolation()
	last_finite_pose = transform
	_build_voices()
	_vd_setup()   # V58 VEHDRIVE: the camera row, the tread shoes, the climb height


func _build_seats() -> void:
	var half_w: float = float(row.width) * 0.5
	for s in row.seats:
		var nd := astra.find_child(String(s.node), true, false) as Node3D
		if nd == null:
			continue
		var p: Vector3 = _body_xf(nd).origin
		var sides: Array = [-1.0, 1.0] if float(s.side) == 0.0 else [float(s.side)]
		var boards: Array = []
		for sd in sides:
			boards.append(Vector3(float(sd) * (half_w + 1.1), -ground_off + 0.05, p.z))
		if s.get("board_v65") is Array:   # V65 VEHC: a package names this seat's boarding point (body frame x, z) where two flank doors would be 1 m apart
			boards = [Vector3(float(s.board_v65[0]), -ground_off + 0.05, float(s.board_v65[1]))]
		var st: Dictionary = {"id": String(s.id), "role": String(s.role), "seat": p, "boards": boards}
		if InsideBoard.on() and s.has("board_node_v66"):   # ELEPHANTFIX (insideboard_v66): boarded from inside the hull (walk up the ramp, the stairs, into the cab), never from the sand
			var bn := astra.find_child(String(s.board_node_v66), true, false) as Node3D
			if bn != null:
				st["boards"] = [_body_xf(bn).origin]
				st["inside_v66"] = true
				var nn := astra.find_child(String(s.get("npc_board_node_v66", "")), true, false) as Node3D if s.has("npc_board_node_v66") else null
				st["npc_board_v66"] = _body_xf(nn).origin if nn != null else st.boards[0]
		seats.append(st)
	if not seats.is_empty():
		seats.append_array(TreadSeatV61.extra(self, half_w, ground_off))   # V61 VEH (treadseat_v61)
		TreadSeatV61.nose_door(self, seats, float(row.length) * 0.5, ground_off)   # V61 VEH (treadseat_v61): the driver's door is at the nose
	if seats.is_empty():
		drivable = false
		board_anchor = Vector3(0, -500, 0)
		exit_candidates = []
		return
	exit_candidates = []
	for sd in [-1.0, 1.0]:
		for dz in [0.0, 1.4, -1.4]:
			exit_candidates.append(Vector3(sd * (half_w + 1.0), -ground_off + 0.05, float(seats[0].seat.z) + dz))
	if InsideBoard.on():   # ELEPHANTFIX (insideboard_v66): an inside seat is left where it was taken (beside it, on the deck); can_exit() puts the current seat's spot first
		var inner: Array = []
		for st2 in seats:
			if bool(st2.get("inside_v66", false)):
				inner.append(st2.boards[0])
		if not inner.is_empty():
			exit_candidates = inner
	board_anchor = seats[0].boards[0] if drivable else Vector3(0, -500, 0)
	seat_anchor.position = seats[0].seat
	load("res://fps/v66/bfflight/hatch.gd").register()   # V66 BFFLIGHT (bfhatch_v66, #14): "E · Climb onto the <tank>" joins the one E list (by id: added once)


func _build_colliders() -> void:
	if row.has("collider_boxes_v65"):   # V65 VEH0: a package's fill_derived boxes (no COLLISION_ glb yet); only package rows carry the key
		load("res://fps/v65/vehicles/colliders.gd").build(self)
		if vtype == "wheeled" and V58.flag("veh_skirt_v58"):
			_build_skirt()
		return
	var cs := (load(String(row.collision)) as PackedScene).instantiate()
	var n := 0
	var stack: Array = [cs]
	while not stack.is_empty():
		var c: Node = stack.pop_back()
		for k in c.get_children():
			stack.append(k)
		if c is MeshInstance3D and String(c.name).begins_with("COLLISION_") and (c as MeshInstance3D).mesh != null:
			var mxf: Transform3D = astra.transform * chain(c, cs)
			var maabb: AABB = mxf * ((c as MeshInstance3D).mesh as Mesh).get_aabb()   # V58 FIXLATE (veh_skirt_v58): the footprint, tyres included
			foot_aabb = maabb if foot_aabb.size == Vector3.ZERO else foot_aabb.merge(maabb)
			if vtype == "wheeled" and String(c.name).contains("Tyre"):
				continue   # the physics wheels carry the tyres
			if _skip_collider(String(c.name)):
				continue   # V58 REQVAR (skip_colliders on the row): a package whose tyre pieces are not named Tyre (the Gungoose COLLISION_Wheel_*)
			chassis_bottom = minf(chassis_bottom, maabb.position.y)
			var cshape := CollisionShape3D.new()
			cshape.shape = ((c as MeshInstance3D).mesh as Mesh).create_convex_shape(true, false)
			cshape.transform = mxf
			cshape.name = "Col" + str(n)
			add_child(cshape)
			n += 1
	cs.free()
	if row.has("pkg_v65"):
		load("res://fps/v66/elephantfix/toewedge.gd").build(self)   # ELEPHANTFIX (toewedge_v66): a walk-only wedge at a lowered ramp's toe (no step-up for the walking body)
		load("res://fps/v68/edgecaps/edgecaps.gd").vehicle_caps(self)   # EDGECAPS_V68 (edgecaps_v68): walk-only caps at the Elephant's tracks and ramp (data/v68/edgecaps/vehicles_v68.json)
		load("res://fps/v66/c1/elephantsolid.gd").build(self)   # CLAUDE1 #40 (elephantsolid_v66)
	if vtype == "wheeled" and V58.flag("veh_skirt_v58"):
		_build_skirt()


## V58 FIXLATE (veh_skirt_v58, data/v58/fixlate.json; REACH_VEH_SKIRT_V58=off): the tyres have no collider (the physics wheels are rays), so between and under
## them the lowest chassis piece leaves a gap the walker's capsule slid into: in VEHPLATE the body walked into the Mongoose's flank, slipped under its side and
## was pinned there for good (no direction moved it; docs/notes/v58/fixlate/HANDBACK.md). A box over the whole footprint (tyres included), from below the
## floor up to just above the lowest chassis piece, on a layer only the walking body collides with (SKIRT_LAYER; fps/actors/infantry/controller.gd adds it to
## the body's mask with the same switch). Nothing else sees it: not the floor, not the vehicle itself, not other vehicles, soldiers, shots or sight rays.
const SKIRT_LAYER := 64
var foot_aabb := AABB()
var chassis_bottom := INF
var skirt: StaticBody3D = null


## V58 REQVAR: a row may name collider pieces (a substring each) the physics wheels replace; the Mongoose tyres are skipped by the name Tyre alone.
func _skip_collider(piece: String) -> bool:
	if vtype != "wheeled":
		return false
	for s in row.get("skip_colliders", []):
		if piece.contains(String(s)):
			return true
	return false


func _build_skirt() -> void:
	if foot_aabb.size == Vector3.ZERO or chassis_bottom == INF:
		return
	skirt = StaticBody3D.new()
	skirt.name = "SkirtV58"
	skirt.collision_layer = SKIRT_LAYER
	skirt.collision_mask = 0
	var top: float = chassis_bottom + 0.15
	var bottom: float = foot_aabb.position.y - 0.5
	var box := BoxShape3D.new()
	box.size = Vector3(foot_aabb.size.x, top - bottom, foot_aabb.size.z)
	var col := CollisionShape3D.new()
	col.shape = box
	col.position = Vector3(foot_aabb.position.x + foot_aabb.size.x * 0.5, (top + bottom) * 0.5, foot_aabb.position.z + foot_aabb.size.z * 0.5)
	skirt.add_child(col)
	add_child(skirt)


func _build_wheels() -> void:
	load("res://fps/v66/vehsweep/susp.gd").apply(row)   # V66 VEHSWEEP (vehsweep_susp_v66): spring travel and damping by the vehicle's own weight and class
	for wn in row.wheels:
		var node := astra.find_child(String(wn), true, false) as Node3D
		if node == null:
			continue
		var hub: Vector3 = _body_xf(node).origin
		var vw := VehicleWheel3D.new()
		vw.name = String(wn) + "Physics"
		vw.position = hub + Vector3(0, float(row.rest), 0)
		vw.wheel_radius = float((row.get("wheel_radii", {}) as Dictionary).get(String(wn), row.wheel_radius))   # V58 REQVAR: a package whose front and rear tyres differ names each radius
		vw.wheel_rest_length = float(row.rest)
		vw.suspension_travel = float(row.travel)
		vw.suspension_stiffness = float(row.stiffness)
		vw.damping_compression = float(row.damp_c)
		vw.damping_relaxation = float(row.damp_r)
		vw.suspension_max_force = float(row.max_force)
		vw.wheel_friction_slip = float(row.friction)
		vw.wheel_roll_influence = 0.08
		vw.use_as_traction = true
		vw.use_as_steering = String(wn) in row.steer_wheels
		add_child(vw)
		wheels.append(vw)
		var steer_n: Node3D = null
		var susp_n: Node3D = null
		var a: Node = node.get_parent()
		while a != null and a != astra:
			if String(a.name).begins_with("STEER_"):
				steer_n = a as Node3D
			elif String(a.name).begins_with("SUSPENSION_"):
				susp_n = a as Node3D
			a = a.get_parent()
		var arm := 0.4
		if susp_n != null:
			var hub_a: Vector3 = chain(node, astra).origin
			var sp_a: Vector3 = chain(susp_n, astra).origin
			arm = hub_a.x - sp_a.x
			if absf(arm) < 0.1:
				arm = 0.4 * (1.0 if hub_a.x >= 0.0 else -1.0)
		wheel_rows.append({"vw": vw, "wheel": node, "steer": steer_n, "susp": susp_n, "arm": arm, "spin": 0.0, "base_y": vw.position.y,
			"steer_self": steer_n == null and bool(row.get("steer_on_wheel", false)) and String(wn) in row.steer_wheels})   # V58 REQVAR: no STEER_n parent in the package (the Gungoose): the front wheel node itself yaws


func _build_hover() -> void:
	for hn in row.hover_nodes:
		var node := astra.find_child(String(hn), true, false) as Node3D
		if node != null:
			hover_pts.append(_body_xf(node).origin)
	for hp in load("res://fps/v65/vehicles/loader.gd").hover_points(row):   # V65 VEHC: a package with no HOVER_ nodes names its spring points (model frame)
		hover_pts.append(astra.transform * hp)
	var ref_y := 0.04
	if not hover_pts.is_empty():
		ref_y = 0.0
		for p in hover_pts:
			ref_y += (p as Vector3).y
		ref_y /= float(hover_pts.size())
	ground_off = ride - ref_y   # the body origin's height above the floor when the springs hold the ride points `ride` up
	var side: float = float(row.get("hover_side", 1.0))
	if side > 0.0:
		var mid_z := 0.0
		for p in hover_pts:
			mid_z += (p as Vector3).z
		mid_z /= maxf(1.0, float(hover_pts.size()))
		hover_pts.append(Vector3(side, ref_y, mid_z))
		hover_pts.append(Vector3(-side, ref_y, mid_z))


func _build_guns() -> void:
	guns = row.get("guns", {})
	if guns.is_empty():
		return
	for mn in guns.get("muzzles", []):
		var nd := astra.find_child(String(mn), true, false) as Node3D
		if nd != null:
			muzzle_nodes.append(nd)
	if String(guns.get("kind", "fixed")) == "turret":
		turret_node = astra.find_child(String(guns.turret), true, false) as Node3D
		barrel_node = astra.find_child(String(guns.barrel), true, false) as Node3D
	if turret_node != null and v2("veh2_rounds_v58"):   # V58 VEH2: arcing rounds with splash
		rounds_cfg = (V58.value("veh2", "rounds", {}) as Dictionary).get(_tid(), {})   # V65 VEH0: _tid() = actor_id unless a package names tables_from
		if row.has("rounds_v65"):   # V65 VEHU: the package's own shell numbers (its own id has no data/v58/veh2.json row)
			rounds_cfg = row.rounds_v65
		rounds_cfg = ShellV61.apply(_tid(), rounds_cfg)   # V61 VEH (shellspeed_v61, wraithaoe_v61)
		if rounds_cfg.has("pitch_max"):
			guns = guns.duplicate()
			guns["pitch_max"] = float(rounds_cfg.pitch_max)
	if turret_node != null and v2("veh2_secondary_v58"):   # V58 VEH2: the coax gun on TURRET_SECONDARY
		sec = (V58.value("veh2", "secondary", {}) as Dictionary).get(_tid(), {})   # V65 VEH0
		if row.has("secondary_v65"):   # V65 VEHU: the package's own coax / pod gun
			sec = row.secondary_v65
		if not sec.is_empty():
			sec_turret = astra.find_child(String(sec.turret), true, false) as Node3D
			for mn in sec.get("muzzles", []):
				var nd := astra.find_child(String(mn), true, false) as Node3D
				if nd != null:
					sec_muzzles.append(nd)
			if sec_turret == null or sec_muzzles.is_empty():
				sec = {}
				sec_turret = null
	BeetleGunsV67.setup(self)   # V67S4b BEETLEGUN (beetleguns_v67): the Titan Beetle's own guns (no lob), secondary and focus cannon (off: returns at once)


func _build_voices() -> void:
	if DisplayServer.get_name() == "headless" and not (v2("veh2_engine_pause_v58") and not guns.is_empty()):   # V58 VEH2: the gauge reads the voices headless
		return
	if not guns.is_empty():
		for i in (6 if not sec.is_empty() else 4):
			var p := AudioStreamPlayer3D.new()
			p.bus = "Effects"
			p.unit_size = 10
			p.max_distance = 220
			add_child(p)
			voices.append(p)


## The library's own engine loops (the rover's for wheels, the thruster's for hover); started by the game's audio node once it exists.
func _ensure_engine_audio() -> void:
	if engine_idle != null or (DisplayServer.get_name() == "headless" and not v2("veh2_engine_pause_v58")) or game == null or game.audio == null or not drivable:
		return
	var pre: String = load("res://fps/v66/tracksnd/tracksnd.gd").prefix(self, "thruster_" if vtype == "hover" else "rover_")   # V66 TRACKSND (#73): a tracked tank plays the ground engine loops
	engine_idle = game.audio.loop_voice(self, pre + "idle", 9)
	engine_load = game.audio.loop_voice(self, pre + "load", 9)


# ---- seats ----------------------------------------------------------------------------------------------------------------------------------------------

## While nobody sits: the seat whose boarding point is nearest the player becomes the boarding point and the seat anchor (E, the prompt and the reach test all read them).
func refresh_candidate() -> void:
	load("res://fps/v66/bfflight/hatch.gd").prepare(self)   # V66 BFFLIGHT (bfhatch_v66, #14): once: a tank's driver and gunner seats are boarded at the hatch on top
	if not drivable or occupied or game == null or game.player == null:
		return
	var best_d := 1e9
	for s in seats:
		for b in s.boards:
			var d: float = game.player.global_position.distance_to(to_global(b)) + TreadSeatV61.pick_bias(self, s)   # V61 VEH (treadseat_v61): the driver's door wins a contested spot
			if d < best_d:
				best_d = d
				candidate = s.id
				board_anchor = b
				seat_anchor.position = s.seat
	load("res://fps/v66/entryzone/entryzone.gd").pick(self)   # V66 ENTRYZONE (#75, entryzone_v66): inside the hull's zone the boarding point is where the player stands


func seat_role(id: String) -> String:
	for s in seats:
		if s.id == id:
			return s.role
	return "driver"


func prompt_text() -> String:
	refresh_candidate()
	return "E · Board %s (%s)" % [display_name, candidate]


func can_exit() -> bool:
	refresh_candidate()
	InsideBoard.order_exits(self)   # ELEPHANTFIX (insideboard_v66): the spot beside the seat this body sits in comes first
	return super.can_exit()


## V58 VEH2 (veh2_plate_v58): what the HUD plate's header says in this seat (the Warthog's plate says ROVER; these say what you sit in).
func plate_title() -> String:
	return display_name.to_upper() if v2("veh2_plate_v58") else "ROVER"


## V58 VEH2 (veh2_engine_pause_v58): audio.pause_audio calls this, so the engine loops and the gun voices are on its list.
func pause_voices(value: bool) -> void:
	if control_skip_pause or not v2("veh2_engine_pause_v58"):
		return
	for p in [engine_idle, engine_load] + voices:
		if p != null:
			(p as AudioStreamPlayer3D).stream_paused = value


func hud_line() -> String:
	var kmh := linear_velocity.length() * 3.6
	if _gunner_v65():   # V65 VEHU
		return "%s · GUNNER · Mouse aims the guns · LMB fire · RMB the second gun · E leave" % display_name.to_upper()
	if role != "driver":
		return "%s · %s · Mouse look · E leave (the driver's seat is free: leave, then board it)" % [display_name.to_upper(), role.to_upper()]
	var s := "%s · %.1f km/h · W/S throttle / brake / reverse · A/D steer · Space brake · E exit" % [display_name.to_upper(), kmh]
	if turret_node != null:
		s += "\nMouse aims the main gun (it follows the cross) · LMB fire (reload %.1f s) · rounds %d" % [maxf(fire_cd, 0.0), shots_fired]
		if CobraLockV66.owns(self):   # V66 COBRALOCK: the mode key on the one key line
			s += CobraLockV66.hud_words(self)
		if not sec.is_empty():
			s += "\nRMB the coaxial gun (it follows the cross) · rounds %d" % shots2   # V58 VEH2
		s += BeetleGunsV67.hud_note(self)   # V67S4b BEETLEGUN: the Titan Beetle's second gun and focus key ("" off)
	elif not guns.is_empty():
		s += "\nLMB fire the guns (fixed, paired; they converge on the cross) · rounds %d" % shots_fired
	if ElephantDeployV66.owns(self) and role == "driver":   # J-90 ELEPHANTDEPLOY: the mode key on the key line
		s += ElephantDeployV66.hud_words(self)
	if vg66_ghost():   # VULGHOST (ghostfix_v66)
		s += "\nShift + W boost · %s %d %%" % ["BOOSTING" if vg66_boosting else ("ready" if vg66_boost_ready else "recharging"), int(round(vg66_boost * 100.0))]
	return s


# ---- the tick (called from demo._physics_process while the world runs) ----------------------------------------------------------------------------

func tick(dt: float, cmd: Dictionary) -> void:
	if paused:
		return
	if not drivable:
		_hold_static()
		return
	if vtype == "hover":   # V58 VEHCREW: the wheeled path runs these in the rover's tick
		SeatV58.figure_tick(self)   # V58 VEHCREW (seat_figure_v58)
		SeatV58.coast_tick(self, dt)   # V58 VEHCREW (exit_moving_v58)
	if crew_v58 != null:
		cmd = crew_v58.drive_cmd(self, cmd)   # V58 VEHCREW (crew_ai_v58): the AI driver's keys
	load("res://fps/v66/c1/ramkill.gd").step(self, dt)   # CLAUDE1 #26 (ramkill_v66)
	if CobraLockV66.owns(self):   # V66 COBRALOCK: the mode key, the brace clip, the pair's second barrel, the rail's charge; held drive while braced
		cmd = CobraLockV66.tick(self, dt, cmd)
	if ElephantDeployV66.owns(self):   # J-90 ELEPHANTDEPLOY: the mode key, the deploy transition, the spawn point; held drive while not stowed (off: owns() false)
		cmd = ElephantDeployV66.tick(self, dt, cmd)
	if occupied and not was_occ:
		role = seat_role(candidate)
	if not occupied:
		role = "driver"
	was_occ = occupied
	if not occupied:
		refresh_candidate()
	_guard()
	if settle < 45:
		settle += 1
		if settle == 45:
			for w in wheel_rows:
				w.base_y = (w.vw as Node3D).position.y
	fire_cd = maxf(0.0, fire_cd - dt)
	if not vg66_pending.is_empty():   # VULGHOST (ghostfix_v66): bolts in flight land their hits on arrival
		for i in range(vg66_pending.size() - 1, -1, -1):
			vg66_pending[i].t = float(vg66_pending[i].t) - dt
			if float(vg66_pending[i].t) <= 0.0:
				var f: Callable = vg66_pending[i].f
				vg66_pending.remove_at(i)
				f.call()
	if vtype == "leg_walker":   # V65 VEH0: WALKER's door (only package rows are leg_walker, and they spawn only once fps/v65/walker/walker.gd says ready_for_rows())
		load("res://fps/v65/walker/walker.gd").tick(self, dt, cmd)
	elif vtype == "hover":
		_hover_tick(dt, cmd)
	elif occupied and role != "driver" and not SeatV58.ai_drives(self):   # V58 VEHEXIT: an AI driver keeps it moving under a player passenger
		engine_force = 0
		brake = 180
		load_value = 0
		previous_velocity = linear_velocity
		if LookV60.passenger_figure():   # V60 LOOK (rider_v60, P59-16): a passenger's body is drawn too (this branch skips the rover tick that draws it)
			SeatV58.figure_tick(self)
	else:
		super.tick(dt, cmd)
	if CobraLockV66.owns(self):   # V66 COBRALOCK: a braced vehicle does not roll
		CobraLockV66.hold(self)
	if ElephantDeployV66.owns(self):   # J-90 ELEPHANTDEPLOY: a deployed Elephant does not roll
		ElephantDeployV66.hold(self)
	sec_cd = maxf(0.0, sec_cd - dt)
	if occupied and ((role == "driver" and load("res://fps/v66/bfflight/seats.gd").driver_fires(self)) or _gunner_v65()) and not guns.is_empty() and not inspection_frozen:   # V66 BFFLIGHT (bfseats_v66, #38): the Shadow's driver only drives; its gunner works the turret
		if crew_v58 != null and role == "driver" and not SeatV58.player_drives(self):   # V58 VEHEXIT: the player in the driver's seat aims his own gun
			aim_point = crew_v58.aim_point_for(self)   # V58 VEHCREW (crew_ai_v58): the AI crew aims, not the player's camera
		else:
			_aim()
		if turret_node != null:
			_slew_turret(dt)
		if sec_turret != null:
			_slew_sec(dt)
		var gunlook_j97: bool = GunLookJ97.fire_tick(self, cmd)   # J-97 FX (rotary_v66, salvo_v66): a bound rotary gun or salvo launcher owns LMB; false with the switches off or no profile bound
		if bool(cmd.get("fire", false)) and fire_cd <= 0.0 and _round_ready() and not vg66_held() and not gunlook_j97:
			fire_cd = 1.0 / (float(guns.rate) * LightBolt.rate_scale(String(actor_id)))   # J-80 (firerate_r2, OFF): 1.0 unless data/v65/vfx2/vfx2.json lists this vehicle
			load("res://fps/v66/c1/twinsalvo.gd").arm(self)   # CLAUDE1 #21 (twinsalvo_v66)
			if not (CobraLockV66.owns(self) and CobraLockV66.fire(self)):   # V66 COBRALOCK: both barrels as a pair (mobile) / the railgun's charge (locked)
				_fire()
		if sec_turret != null and bool(cmd.get("aim", false)) and sec_cd <= 0.0:   # V58 VEH2: RMB works the coax gun
			sec_cd = 1.0 / float(sec.rate)
			_fire2()
	load("res://fps/v66/c1/twinsalvo.gd").step(self, dt)   # CLAUDE1 #21: the second barrel
	_step_shells(dt)
	BeetleGunsV67.tick(self, dt, cmd)   # V67S4b BEETLEGUN: the Titan Beetle's secondary, focus pivot and beam (off: returns at once)
	GunLookJ97.step(self, dt)   # J-97 FX: spin-down, rounds and rockets in flight, reloads (a no-op for a vehicle that never fired a bound gun)


## V65 VEHU (veh_u_v65): the gunner's seat of a package vehicle aims and fires its guns (the driver's seat still does too: one set of guns, no second code).
func _gunner_v65() -> bool:
	return role == "gunner" and row.has("pkg_v65")


func _hold_static() -> void:
	engine_force = 0
	brake = 180


## Out of the world or non-finite: back to the spawn (the rover's own reset path inside _integrate_forces does the rest).
func _guard() -> void:
	if not global_transform.is_finite() or position.y < spawn_pose.origin.y - 45.0:
		pending_pose = spawn_pose
		reset_pending = true
		invalid_recoveries += 1


func safe_reset(player: CharacterBody3D) -> bool:
	if vd_wreck:   # V58 VEHDMG: a wreck stays where it is
		return false
	var space := get_world_3d().direct_space_state
	var excluded: Array[RID] = [get_rid()]
	if not player.active:
		excluded.append(player.get_rid())
	var box := BoxShape3D.new()
	box.size = Vector3(float(row.width), float(row.height) + 1.0, float(row.length))
	var pose := spawn_pose
	pose.origin += Vector3.UP * (float(row.height) * 0.5 + 0.5)
	if not preload("res://fps/systems/recovery.gd").clear_shape(space, box, pose, 1 | 2 | 4, excluded):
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


# ---- hover ----------------------------------------------------------------------------------------------------------------------------------------------

func _hover_tick(dt: float, cmd: Dictionary) -> void:
	var driven: bool = occupied and role == "driver" and not inspection_frozen
	var move: Vector2 = cmd.get("move", Vector2.ZERO) if driven else Vector2.ZERO
	var throttle: float = BFFlightV66.slew(self,-move.y,dt)   # V66 BFFLIGHT (bfground_v66, #18)
	var kp := float(row.kp)
	var kd := float(row.kd)
	var g: float = float(ProjectSettings.get_setting("physics/3d/default_gravity", 9.8))
	var space := get_world_3d().direct_space_state
	var n: int = hover_pts.size()
	hover_grounded = 0
	if _vd_climb_h > 0.0:   # V58 VEHDRIVE (veh_climb_v58): the same springs, each point held to the highest ground within climb reach (and to a step ahead)
		_vd_springs(space, g, kp, kd, throttle if driven else 0.0)
	for p in (hover_pts if _vd_climb_h <= 0.0 else []):
		var from: Vector3 = to_global(p)
		var q := PhysicsRayQueryParameters3D.create(from, from + Vector3.DOWN * (ride * 2.4), 1, [get_rid()])
		var h := space.intersect_ray(q)
		if h.is_empty():
			continue
		hover_grounded += 1
		var d: float = from.distance_to(h.position)
		var r: Vector3 = from - global_position
		var vpt: Vector3 = linear_velocity + angular_velocity.cross(r)
		var f: float = maxf(0.0, g + kp * (ride - d) - kd * vpt.y) * mass / float(n)
		apply_force(Vector3.UP * f, r)
	var fwd: Vector3 = -global_basis.z
	fwd.y = 0.0
	fwd = fwd.normalized()
	var side: Vector3 = global_basis.x
	side.y = 0.0
	side = side.normalized()
	var vh := Vector3(linear_velocity.x, 0.0, linear_velocity.z)
	var vf: float = vh.dot(fwd)
	var limit: float = float(tuning.maximum) if throttle >= 0.0 else float(tuning.reverse)
	var accel_k := 1.0
	if vg66_ghost():   # VULGHOST (ghostfix_v66): Shift with W is a real boost: a higher top speed and a hard shove, on a charge that drains and refills (Costa 28 Nov: "there's no boost")
		vg66_boosting = driven and bool(cmd.get("boost", false)) and throttle > 0.1 and vg66_boost_ready and vg66_boost > 0.0
		if vg66_boosting:
			vg66_boost = maxf(0.0, vg66_boost - dt / VG66.ghost("boost_s", 3.0))
			if vg66_boost <= 0.0:
				vg66_boost_ready = false
			limit *= VG66.ghost("boost_top_x", 1.7)
			accel_k = VG66.ghost("boost_accel_x", 2.4)
		else:
			vg66_boost = minf(1.0, vg66_boost + dt / VG66.ghost("boost_recharge_s", 4.5))
			if not bool(cmd.get("boost", false)) and vg66_boost >= VG66.ghost("boost_ready_at", 0.3):
				vg66_boost_ready = true
	var thrust := 0.0
	if hover_grounded >= 2 and absf(throttle) > 0.05 and (throttle * vf < limit):
		thrust = throttle * mass * float(tuning.acceleration) * accel_k * GearV67.drive_frac(self)   # V67 GEARDMG: a broken tread gives no drive (off: 1.0)
	apply_central_force(fwd * thrust)
	var drag: float = float(tuning.acceleration) / maxf(1.0, float(tuning.maximum))
	if vg66_boosting:
		drag = float(tuning.acceleration) * accel_k / maxf(1.0, limit)   # (the drag balances the boosted thrust at the boosted top speed)
	apply_central_force(-vh * mass * drag)
	if hover_grounded >= 2:
		apply_central_force(-side * vh.dot(side) * mass * float(row.lateral))
		if cmd.get("rise", false) and driven:
			apply_central_force(-vh * mass * 3.0)
	reversing = throttle < 0.0
	load_value = absf(throttle) if driven else 0.0
	# yaw: a commanded rate (A is left = positive about +Y); levelling: the tilt away from level is pulled out of the angular velocity
	var want_w: float = -move.x * float(row.yaw_rate) * lerpf(0.55, 1.0, clampf(absf(vf) / 8.0, 0.0, 1.0))
	if RevV61.on_for(_tid()) and not SeatV58.ai_drives(self):   # V65 VEH0: _tid()   # V61 VEH (reversesteer_v61, P60-10): rolling back, A swings the nose right (a car's wheel)
		rev_sense_v61 = move_toward(rev_sense_v61, RevV61.target(vf, throttle), dt * RevV61.SENSE_RATE)
		want_w *= rev_sense_v61
	else:
		rev_sense_v61 = 1.0
	if load("res://fps/v65/vehu/vehu.gd").tankturn_on():   # V65 VEHU (tankturn_v65): the engine's angular_damp eats 36 % of the asked yaw (TURNDIAG): ask more so the delivered rate equals the asked one
		want_w *= load("res://fps/v65/vehu/vehu.gd").yaw_comp(angular_damp, dt)
	want_w += GearV67.yaw_pull(self, vf, float(tuning.maximum))   # V67 GEARDMG: a dragging tread pulls toward its side (off: 0.0)
	var w := angular_velocity
	var tilt: Vector3 = global_basis.y.cross(Vector3.UP)
	var wxz := Vector3(w.x, 0.0, w.z) + tilt * (float(row.level) * dt)
	wxz *= exp(-4.0 * dt)
	var wy: float = lerpf(w.y, want_w, 1.0 - exp(-5.0 * dt))
	angular_velocity = wxz + Vector3.UP * wy
	steering = move_toward(steering, -move.x * float(tuning.steering), dt * 2.5)
	drift_angle = rad_to_deg(atan2(linear_velocity.dot(basis.x), maxf(0.5, absf(vf))))
	impact = maxf(0.0, linear_velocity.distance_to(previous_velocity) - 1.0)
	previous_velocity = linear_velocity
	contact_count = hover_grounded
	model.rotation.z = lerpf(model.rotation.z, clampf(-angular_velocity.y * 0.12, -0.22, 0.22), 1.0 - exp(-dt * 6.0))
	var lean_j97: float = thrust / maxf(mass * float(tuning.acceleration), 1.0) * 0.06
	if load("res://fps/v66/l2feel/leanacc.gd").on():   # J-97 #29 (leanacc_v66): the lean follows the measured forward acceleration, not the held throttle (level at a steady speed)
		lean_j97 = load("res://fps/v66/l2feel/leanacc.gd").target(self, vf, float(tuning.acceleration), thrust / maxf(mass * float(tuning.acceleration), 1.0), dt)
	model.rotation.x = lerpf(model.rotation.x, clampf(TankTilt.lean_sign(_tid()) * lean_j97, -0.06, 0.06) + (TankTilt.lean_sign(_tid()) * VG66.ghost("boost_lean_rad", 0.09) if vg66_boosting else 0.0), 1.0 - exp(-dt * 6.0))
	GearV67.hover_step(self, dt, kp)   # V67 GEARDMG: a broken tread drags at its pod (off: returns at once)


# ---- guns -----------------------------------------------------------------------------------------------------------------------------------------------

func _ray(a: Vector3, b: Vector3) -> Dictionary:
	var q := PhysicsRayQueryParameters3D.create(a, b, 1 | 4 | 8 | 32 | VehFix.shot_mask(), [get_rid()])   # V58 VEHFIX
	var h := get_world_3d().direct_space_state.intersect_ray(q)
	if h.is_empty() and CobraLockV66.owns(self) and load("res://fps/v66/cobralock/ground.gd").on():   # V66 COBRALOCK (cobraground_v66): past the 128 m collider tiles a long shot meets the sampler's ground
		return load("res://fps/v66/cobralock/ground.gd").ray(a, b)
	return h


## The main gun's rig follows the point under the cross, slew-limited: the turret yaws about its local +Y, the barrel pitches about its local +X (negative raises the +Z bore).
func _slew_turret(dt: float) -> void:
	if turret_node == null or barrel_node == null or aim_point == Vector3.ZERO:
		return
	var lp: Vector3 = turret_node.get_parent().global_transform.affine_inverse() * aim_point
	var want_yaw: float = atan2(lp.x - turret_node.position.x, lp.z - turret_node.position.z)
	var yr: float = float(guns.get("yaw_rate", 1.2))
	turret_yaw += clampf(wrapf(want_yaw - turret_yaw, -PI, PI), -yr * dt, yr * dt)
	turret_node.rotation.y = turret_yaw
	var lb: Vector3 = turret_node.global_transform.affine_inverse() * aim_point
	var rel: Vector3 = lb - barrel_node.position
	var want_p: float = atan2(rel.y, Vector2(rel.x, rel.z).length())
	if not rounds_cfg.is_empty() and not V58.flag("veh_aim_v58"):   # V58 VEH2: a gun that lobs raises its barrel to the elevation the shell needs, not to the line of sight (V58 VEHDRIVE: off with veh_aim_v58, the barrel follows the cross)
		want_p = float(_solve(barrel_node.global_position, aim_point).elev)
	want_p = clampf(want_p, BeetleGunsV67.pitch_min(self, float(load("res://fps/v66/l2feel/shellkill.gd").pitch_min(_tid(), float(guns.get("pitch_min", -0.1))))), float(guns.get("pitch_max", 0.6)))   # J-97 #23 (shellkill_v66): more gun depression
	want_pitch = want_p
	var pr: float = float(guns.get("pitch_rate", 0.8))
	turret_pitch += clampf(want_p - turret_pitch, -pr * dt, pr * dt)
	barrel_node.rotation.x = -turret_pitch


func _aim() -> void:
	var cam: Camera3D = get_viewport().get_camera_3d()
	if cam == null:
		return
	var from: Vector3 = cam.global_position
	var far: Vector3 = from + (-cam.global_basis.z).rotated(Vector3.UP, control_tilt) * float(guns.range)   # V58 VEHDRIVE: control_tilt is a gauge control only (0 in play)
	var own: bool = load("res://fps/v66/hudc/hudc.gd").own_ray()
	var hit := {} if own else _ray(from, far)   # V67 BORECACHE: one ray, not two, when the own ray answers
	if own:   # V66 HUDC (hudcentre_v66, #74 pkg_7): the centre ray skips the vehicle's own parts and the seated player
		hit = load("res://fps/v66/hudc/hudc.gd").aim_ray(self, from, far, 1 | 4 | 8 | 32 | VehFix.shot_mask())
	aim_point = hit.get("position", far)
	if hit.is_empty() and not rounds_cfg.is_empty():   # V67S4e #114 (bullrange_v67): past the streamed ground collision the cross finds the desert ground out to aim_m (off: INF, unchanged)
		var gp: Vector3 = load("res://fps/v67/s4fix/s4fix.gd").aim_ground(from, (-cam.global_basis.z).rotated(Vector3.UP, control_tilt))
		if gp != Vector3.INF:
			aim_point = gp


func _fire() -> void:
	if BeetleGunsV67.fire_main(self):   # V67S4b BEETLEGUN: the Titan Beetle's plasma bolt (off: false)
		return
	if muzzle_nodes.is_empty():
		return
	var mn: Node3D = muzzle_nodes[muzzle_i % muzzle_nodes.size()]
	muzzle_i += 1
	var xf: Transform3D = mn.global_transform
	if WfxRecoil.on():   # V64 WFX (vrecoil_v64): the drawn jolt (meshes only; the markers, this xf and the sim are untouched); every body in the seat comes through here
		WfxRecoil.kick(self)
	if not rounds_cfg.is_empty():   # V58 VEH2: a shell on an arc (no hitscan)
		_launch_shell(xf)
		return
	var fwd: Vector3 = xf.basis.z.normalized()   # Astra's +Z is the bore; the model's turn makes it the vehicle's -Z
	var to: Vector3 = (aim_point - xf.origin).normalized()
	if aim_point != Vector3.ZERO and vg66_ghost():
		fwd = vg66_aim(xf.basis, to)   # VULGHOST (ghostfix_v66): toward the cross inside a narrow left/right and up arc (down stays open: the chase camera looks ~25 deg down at the ground ahead); outside it the bolt leaves at the arc's edge nearest the cross, never straight out of the nose off screen (Costa 28 Nov: the sound played but no shot came out)
	elif aim_point != Vector3.ZERO and fwd.dot(to) > cos(float(guns.cone)):
		fwd = to   # the guns are fixed, but the bolts converge on the cross inside a narrow cone, as a pilot expects
	if LightBolt.takes(self) and not vg66_ghost():   # J-80 (lightbolt_j80, OFF): the light craft's bolt is a real projectile (about 100 m/s); it hits when it arrives (_j80_bolt_hit). VULGHOST's Ghost wins when it is on.
		shots_fired += 1
		_vd_note(xf.origin, fwd)   # V58 VEHDRIVE sensor
		LightBolt.fire(self, xf.origin, fwd, minf(float(guns.range), LightBolt.reach_m()), Callable(self, "_ray"), Callable(self, "_j80_bolt_hit"))
		return
	var end: Vector3 = xf.origin + fwd * float(guns.range)
	var h := _ray(xf.origin, end)
	shots_fired += 1
	_vd_note(xf.origin, fwd)   # V58 VEHDRIVE sensor
	var fb = game.rifle.feedback if game != null and game.rifle != null else null
	if not h.is_empty():
		hits += 1
		end = h.position
		var col = h.collider
		var land := func() -> void:
			if col != null and not is_instance_valid(col):
				return
			if col != null and col.has_method("hit"):
				col.hit()
			elif col != null and col.has_meta("m02_soldier") and game.soldiers != null:
				game.soldiers.player_hit(col, h.position)
			elif VehDmg.player_round(game, col, float(guns.get("dmg_raw", VehDmg.gun_raw(String(guns.get("dmg_key", "ghost_bolts"))))), String(display_name)):   # V58 VEHDMG: a hit on another vehicle wears its hit points   # V58 REQVAR: dmg_key names the gun row (the Ghost default)
				pass
			if fb != null:
				fb.impact(h.position, h.normal, "target" if (col != null and col.has_method("hit")) else str(col.get_meta("surface", "metal")) if col != null else "metal")
		if vg66_ghost() and VG66.ghost("bolt_mps", 0.0) > 0.0:   # VULGHOST (ghostfix_v66): the bolt is seen to fly, so its hit lands when it arrives (Costa 28 Nov: "the ghost shots shoot way too fast")
			vg66_pending.append({"t": xf.origin.distance_to(end) / VG66.ghost("bolt_mps", 150.0), "f": land})
		else:
			land.call()
	if Vfx2Glue.vehicle_gun(self, xf, fwd, end, h):   # V65 VFX2 (vfx2_v65): the package draws the muzzle, the bolt, its impact and the sound, once
		return
	if not GunLookJ97.bolt(self, xf.origin, end, "bolt"):   # J-97 FX (tracers_v66): a bound vehicle's round is a 3D tracer with its own flash; else the box beam as before
		_bolt(xf.origin, end)
		if game != null and game.fx != null:
			game.fx.muzzle(xf, "rifle", mn)
	_play_shot(xf.origin)


## J-20261128-80: a light-craft bolt (a real projectile: fps/v65/vfx2/lightbolt.gd) has arrived at h (the shot ray's own result).
## The same hit code the ray gun ran at the trigger pull, run now, where the bolt is.
func _j80_bolt_hit(h: Dictionary) -> void:
	hits += 1
	var fb = game.rifle.feedback if game != null and game.rifle != null else null
	var col = h.collider
	if col != null and col.has_method("hit"):
		col.hit()
	elif col != null and col.has_meta("m02_soldier") and game.soldiers != null:
		game.soldiers.player_hit(col, h.position)
	elif VehDmg.player_round(game, col, float(guns.get("dmg_raw", VehDmg.gun_raw(String(guns.get("dmg_key", "ghost_bolts"))))), String(display_name)):
		pass
	if fb != null:
		fb.impact(h.position, h.normal, "target" if (col != null and col.has_method("hit")) else str(col.get_meta("surface", "metal")) if col != null else "metal")


func _bolt(a: Vector3, b: Vector3, color_hex := "") -> void:
	if bolts.size() >= 24:
		var old: Dictionary = bolts.pop_front()
		(old.node as Node).queue_free()
	var span: float = a.distance_to(b)
	if span < 0.2:
		return
	var col := Color(color_hex if color_hex != "" else String(guns.get("color", "7fdcff")))
	if game != null and game.get("fx") != null and game.fx.has_method("tracer_j50") and game.fx.tracer_j50(a, a + (b - a).normalized() * minf(span, 60.0), col, 0.1, 0.07):   # J-20261128-50: the box bolt as one streak in the shared batch (REACH_UNFLAT_J50=off = the box)
		return
	var m := StandardMaterial3D.new()
	m.albedo_color = col
	m.emission_enabled = true
	m.emission = col
	m.emission_energy_multiplier = 3.0
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	var box := BoxMesh.new()
	box.size = Vector3(0.14, 0.14, minf(span, 60.0))
	var mi := MeshInstance3D.new()
	mi.mesh = box
	mi.material_override = m
	mi.top_level = true
	add_child(mi)
	var dir: Vector3 = (b - a).normalized()
	var up := Vector3.RIGHT if absf(dir.dot(Vector3.UP)) > 0.98 else Vector3.UP
	mi.global_transform = Transform3D(Basis.looking_at(dir, up), a + dir * minf(span, 60.0) * 0.5)
	bolts.append({"node": mi, "left": 0.1})


func _play_shot(where: Vector3, sound := "") -> void:
	sound_plays += 1
	if voices.is_empty():
		return
	var st = load(sound if sound != "" else String(guns.get("sound", "")))
	if st == null:
		return
	if sound == "" and FireSndV68.report(self, st, 0.96 + float(voice_i % 4) * 0.025):   # V68 FIRESND (firesnd_v68): the player's own shell gun: non-positional, one level for every shot (off: false)
		voice_i += 1
		return
	var v: AudioStreamPlayer3D = WfxVoices.pick(voices, voice_i, WfxVoices.make.bind(self, true, 10.0, 220.0))   # V64 WFX (sndtail_v64; off = the ring: the coax cut the cannon's report)
	voice_i += 1
	v.global_position = where
	v.stream = st
	v.pitch_scale = 0.96 + float(voice_i % 4) * 0.025
	v.volume_db = -6.0
	v.play()
	WfxVoices.started(v, st)   # V64 WFX


# ---- render side: the package's own nodes follow the physics ---------------------------------------------------------------------------------------------

func _process(dt: float) -> void:
	if astra == null:
		return
	_impact_warm_tick()   # V58 VEHFIX (impact_warm_v58)
	_vd_treads(dt)   # V58 VEHDRIVE (veh_treads_v58)
	if CobraLockV66.owns(self):   # V66 COBRALOCK: the railgun's charge follows the real siege muzzle
		CobraLockV66.frame(self)
	load("res://fps/v66/wfxwarm/warm.gd").tick(self)   # V66 WFXWARM (wfxwarm_v66): every bound WFX-01 shot drawn once, silently, before play (the first-shot hitch)
	load("res://fps/v66/c1/wraithfx.gd").tick(self)   # CLAUDE1 #62 (wraithfx_v66)
	if WfxRecoil.on():   # V64 WFX (vrecoil_v64)
		WfxRecoil.tick(self, dt)
	_blast_tick(dt)
	for i in range(bolts.size() - 1, -1, -1):
		bolts[i].left -= dt
		if bolts[i].left <= 0.0:
			(bolts[i].node as Node).queue_free()
			bolts.remove_at(i)
	if wheel_rows.is_empty():
		pass
	else:
		var fwd_speed: float = linear_velocity.dot(-global_basis.z)
		for w in wheel_rows:
			var d: float = clampf((w.vw as Node3D).position.y - float(w.base_y), -0.12, 0.12)
			var th: float = d / float(w.arm)
			w.spin = wrapf(float(w.spin) + fwd_speed / float(row.wheel_radius) * dt, -TAU * 8.0, TAU * 8.0)
			var spin_b := Basis(Vector3.RIGHT, float(w.spin))
			var lean: Basis = load("res://fps/v66/c1/wheelcamber.gd").lean(w.susp != null, th)   # CLAUDE1 #30 (wheelcamber_v66)
			if w.susp != null:
				(w.susp as Node3D).basis = Basis(Vector3.BACK, th)
			if w.steer != null:
				(w.steer as Node3D).basis = lean * Basis(Vector3.UP, steering)
				(w.wheel as Node3D).basis = spin_b
			elif bool(w.get("steer_self", false)):   # V58 REQVAR
				(w.wheel as Node3D).basis = lean * Basis(Vector3.UP, steering) * spin_b
			else:
				(w.wheel as Node3D).basis = lean * spin_b
	if engine_idle == null:
		_ensure_engine_audio()
	elif engine_load != null:
		var sp: float = linear_velocity.length()
		var on_v: bool = occupied
		engine_idle.volume_db = lerpf(engine_idle.volume_db, -26.0 + load_value * 8.0 if on_v else -60.0, 1.0 - exp(-dt * 4.0))
		engine_load.volume_db = lerpf(engine_load.volume_db, -34.0 + load_value * 20.0 if on_v else -60.0, 1.0 - exp(-dt * 4.0))
		engine_idle.pitch_scale = 0.85 + minf(sp, 30.0) * 0.012
		engine_load.pitch_scale = 0.8 + load_value * 0.4 + minf(sp, 30.0) * 0.013


## A gauge reads a wheel node's rise over a drive.
func wheel_y(i: int) -> float:
	return (wheel_rows[i].vw as Node3D).position.y


# ---- V58 VEH2: arcing rounds with splash, the coax gun ---------------------------------------------------------------------------------------------------
# Presentation and hit points only: a shell is a drawn sphere on a ballistic path (gravity, a muzzle speed from data/v58/veh2.json); when it meets something it blows: a drawn flash and
# a sphere query that gives every soldier and every target within `radius` of the blast the same hit the rifle gives (three in the inner part, one in the rest). Nothing here reads or writes sim/.

## The launch for a target point: {elev: the barrel's elevation (rad above the horizon), speed: the muzzle speed}. A gun with lob_min > 0 (the Wraith's mortar) fires at no less than that elevation
## and sets its speed to land on the point; a flat gun (lob_min 0) fires at its full speed on the low arc. Out of range: 45 degrees at full speed.
func _solve(origin: Vector3, target: Vector3) -> Dictionary:
	var vmax := float(rounds_cfg.get("speed", 100.0))
	var g := float(rounds_cfg.get("gravity", 9.8))
	var tmin := float(rounds_cfg.get("lob_min", 0.0))
	var d := target - origin
	var dx := Vector2(d.x, d.z).length()
	var dy := d.y
	var th := 0.7854
	if dx > 0.5:
		var v2s := vmax * vmax
		var disc := v2s * v2s - g * (g * dx * dx + 2.0 * dy * v2s)
		if disc >= 0.0:
			th = atan((v2s - sqrt(disc)) / (g * dx))
	th = maxf(th, tmin)
	var v := vmax
	if tmin > 0.0 and dx > 0.5:
		var den := 2.0 * cos(th) * cos(th) * (dx * tan(th) - dy)
		if den > 0.001:
			v = minf(vmax, sqrt(g * dx * dx / den))
	return {"elev": th, "speed": v}


## The gun fires when the barrel has come up to the elevation the shell needs (so a lob is aimed, not thrown), or when it is at its stop.
func _round_ready() -> bool:
	if rounds_cfg.is_empty():
		return true
	return absf(turret_pitch - want_pitch) < float(rounds_cfg.get("ready_tol", 0.1))


func _launch_shell(xf: Transform3D) -> void:
	var bore: Vector3 = xf.basis.z.normalized()
	var sol: Dictionary = _solve(xf.origin, aim_point)
	var hz := Vector3(bore.x, 0.0, bore.z)
	var elev := atan2(bore.y, hz.length())
	var speed := float(sol.speed)
	var dir: Vector3 = bore
	if absf(elev - float(sol.elev)) > 0.35:
		speed = float(rounds_cfg.get("speed", 100.0))   # barrel nowhere near the solution (at its stop): the shell leaves along the bore at full speed
	if V58.flag("veh_aim_v58"):   # V58 VEHDRIVE (play note 10): no arc assist; the shell leaves at the gun's own speed toward the point under the cross (inside the gun's cone of the bore), the player judges the drop
		speed = float(rounds_cfg.get("speed", 100.0))
		dir = _vd_dir(xf.origin, bore)
	_vd_note(xf.origin, dir)   # V58 VEHDRIVE sensor
	shells_fired += 1
	shots_fired += 1
	var m := StandardMaterial3D.new()
	var col := Color(String(rounds_cfg.get("color", "ffc25a")))
	m.albedo_color = col
	m.emission_enabled = true
	m.emission = col
	m.emission_energy_multiplier = 4.0
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	var sp := SphereMesh.new()
	var sz := float(rounds_cfg.get("size", 0.35))
	sp.radius = sz
	sp.height = sz * 2.0
	var mi := MeshInstance3D.new()
	mi.mesh = sp
	mi.material_override = m
	mi.top_level = true
	add_child(mi)
	mi.global_position = xf.origin
	shells.append({"pos": xf.origin, "vel": dir * speed, "node": mi, "age": 0.0, "path": [xf.origin], "v0": dir * speed})
	var _vf: Dictionary = Vfx2Glue.vehicle_shell(self, xf, dir, speed, (muzzle_i - 1) % maxi(muzzle_nodes.size(), 1))   # V65 VFX2 (vfx2_v65): the package draws the muzzle, flight, impact and sound
	if _vf.is_empty():
		load("res://fps/v66/c1/wraithshot.gd").dress(self, mi)   # CLAUDE1 #24: the package declined the shot: the ball gets the same core
	if not _vf.is_empty():
		shells.back()["vfx2"] = _vf
		mi.visible = false   # the package's own flight replaces the glowing ball (the sim shell still steps)
		load("res://fps/v66/c1/wraithshot.gd").dress(self, mi)   # CLAUDE1 #24 (wraithshot_v66)
		if load("res://fps/v66/seatprompt/seatprompt.gd").flag("vehreport_v66"):   # V66 VEHREPORT: the cannon's report at the barrel, full volume (the package's sound reads as the impact's; Costa 27 Nov)
			_play_shot(xf.origin)
		return
	if game != null and game.fx != null:
		game.fx.muzzle(xf, "rifle", null)
	FireSndV68.package_fire(self)   # V68 FIRESND (firesnd_v68): the package declined the shot (no landing found: every far desert shot), its barrel boom still plays for your own vehicle (off: false)
	_play_shot(xf.origin)


func _step_shells(dt: float) -> void:
	if shells.is_empty():
		return
	var g := float(rounds_cfg.get("gravity", 9.8))
	var life := float(rounds_cfg.get("life", 9.0))
	for i in range(shells.size() - 1, -1, -1):
		var sh: Dictionary = shells[i]
		var a: Vector3 = sh.pos
		sh.vel = (sh.vel as Vector3) + Vector3.DOWN * g * dt
		var b: Vector3 = a + (sh.vel as Vector3) * dt
		sh.age = float(sh.age) + dt
		var h := _ray(a, b)
		if not h.is_empty():
			(sh.path as Array).append(h.position)
			if V58.flag("veh_aim_v58"):   # V58 VEHDRIVE sensor (last_shell_flight, read only by VEHROUND): the flight time at the hit, not at the end of the step it hit in
				sh.age = float(sh.age) - dt + dt * clampf(a.distance_to(h.position) / maxf(a.distance_to(b), 0.000001), 0.0, 1.0)
			_detonate(sh, h.position, h.normal, h.collider)
			shells.remove_at(i)
			continue
		var gh: Vector3 = load("res://fps/v67/s4fix/s4fix.gd").shell_ground(a, b)   # V67S4e #114 (bullrange_v67): a shell landing past the streamed ground collision (only near watched bodies) bursts on the desert ground (off: INF)
		if gh != Vector3.INF:
			(sh.path as Array).append(gh)
			_detonate(sh, gh, Vector3.UP, null)
			shells.remove_at(i)
			continue
		if b.y < -60.0 or float(sh.age) > life:
			Vfx2Glue.cancel(self, sh.get("vfx2", {}))   # V65 VFX2
			(sh.node as Node).queue_free()
			shells.remove_at(i)
			continue
		sh.pos = b
		(sh.node as Node3D).global_position = b
		if int(float(sh.age) * 10.0) > (sh.path as Array).size() - 1:
			(sh.path as Array).append(b)


func _detonate(sh: Dictionary, at: Vector3, normal: Vector3, collider: Object) -> void:
	last_shell_path = sh.path
	last_shell_v0 = sh.v0
	last_shell_flight = float(sh.age)
	last_blast = at
	var radius := float(rounds_cfg.get("radius", 6.0))
	radius = float(load("res://fps/v66/l2feel/shellkill.gd").radius(_tid(), radius))   # J-97 #23 (shellkill_v66): the bigger splash
	last_blast_radius = radius
	hits += 1
	shell_blasts += 1
	(sh.node as Node).queue_free()
	var _t0 := Time.get_ticks_usec()   # V58 VEHFIX: sensors, the microseconds each part of an impact took (read by tests/v58/test_vehfix.gd)
	var fb = game.rifle.feedback if game != null and game.rifle != null else null
	if fb != null:
		fb.impact(at, normal, "target" if (collider != null and collider.has_method("hit")) else str(collider.get_meta("surface", "metal")) if collider != null else "metal")
	var _t1 := Time.get_ticks_usec()
	if game != null and game.fx != null and (sh.get("vfx2", {}) as Dictionary).is_empty():   # V65 VFX2: the package's impact replaces V64's
		game.fx.impact(at, normal, _tid() == "wraith", false)   # V65 VEH0: _tid()
	var _t2 := Time.get_ticks_usec()
	var _vf: Dictionary = sh.get("vfx2", {})   # V65 VFX2 (vfx2_v65): the package draws the impact; its contact moves to where the shell truly landed
	Vfx2Glue.land(self, _vf, at, normal)
	# the splash: every distinct victim in the sphere
	var space := get_world_3d().direct_space_state
	var q := PhysicsShapeQueryParameters3D.new()
	var ball := SphereShape3D.new()
	ball.radius = radius
	q.shape = ball
	q.transform = Transform3D(Basis.IDENTITY, at)
	q.collision_mask = 1 | 4 | 8 | 32
	q.collide_with_areas = false
	var seen := {}
	var inner := radius * float(rounds_cfg.get("inner", 0.45))
	for r in space.intersect_shape(q, 64):
		var col = r.collider
		if col == null or col == self:
			continue
		var key: int = (col.get_meta("m02_soldier").get_instance_id() if col.has_meta("m02_soldier") else col.get_instance_id())
		if seen.has(key):
			continue
		seen[key] = true
		var near: bool = (col as Node3D).global_position.distance_to(at) <= inner
		if VehDmg.is_vehicle(col):   # V58 VEHDMG: a vehicle in the burst takes the shell's damage (all of it when the shell struck it, falling off to nothing at the edge otherwise)
			var sp: Dictionary = VehDmg.shell_spec(_tid())   # V65 VEH0: _tid()
			if rounds_cfg.has("vd_damage"):   # V66 COBRALOCK: the lockdown railgun's own hit points
				sp = {"damage": float(rounds_cfg.vd_damage), "radius": radius}
			VehDmg.shell_hit(game, col, at, radius, float(sp.damage), col == collider, {"team": "unsc", "id": -1000, "label": String(display_name)})
			splash_victims += 1
			continue
		if col.has_method("hit"):
			for k in (3 if near else 1):
				col.hit()
			splash_victims += 1
		elif col.has_meta("m02_soldier") and game != null and game.soldiers != null:
			if load("res://fps/v66/l2feel/shellkill.gd").soldier(game, _tid(), col, at, radius, inner, collider != null and collider.has_meta("m02_soldier") and collider.get_meta("m02_soldier") == col.get_meta("m02_soldier")):   # J-97 #23 (shellkill_v66): the shell's own damage (a direct hit kills), not 1-3 rifle rounds of 12
				splash_victims += 1
				continue
			for k in (3 if near else 1):
				game.soldiers.player_hit(col, at)
			splash_victims += 1
	if collider != null and collider.has_meta("m02_soldier") and game != null and game.soldiers != null and not seen.has(collider.get_meta("m02_soldier").get_instance_id()):   # J-97 r2 (shellkill_v66): the soldier the shell struck dies even when the burst query missed his boxes (off: soldier() returns false, nothing happens)
		if load("res://fps/v66/l2feel/shellkill.gd").soldier(game, _tid(), collider, at, radius, inner, true):
			splash_victims += 1
	var _t3 := Time.get_ticks_usec()
	if _vf.is_empty():   # V65 VFX2: the package's impact replaces the blast ball
		_blast_visual(at, radius)
	imp_us = {"feedback": _t1 - _t0, "fx": _t2 - _t1, "splash": _t3 - _t2, "blast": Time.get_ticks_usec() - _t3}


func _blast_visual(at: Vector3, radius: float) -> void:
	var m := StandardMaterial3D.new()
	var col := Color(String(rounds_cfg.get("color", "ffc25a")))
	m.albedo_color = Color(col.r, col.g, col.b, 0.5)
	m.emission_enabled = true
	m.emission = col
	m.emission_energy_multiplier = 3.0
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	if not load("res://fps/v66/wfxshare/share.gd").blast_hard():   # V66 WFXSHARE part 3 (wfxshare_v66): a soft (proximity-faded) blast stalled ~340 ms on every impact
		WfxImpact.soften(m, radius)   # V64 WFX (impact3d_v64): the blast ball is soft where it meets the ground or a hull
	var sp := SphereMesh.new()
	sp.radius = 1.0
	sp.height = 2.0
	var mi := MeshInstance3D.new()
	mi.mesh = sp
	mi.material_override = m
	mi.top_level = true
	add_child(mi)
	mi.global_position = at
	mi.scale = Vector3.ONE * 0.2
	blasts.append({"node": mi, "left": float(rounds_cfg.get("blast_s", 0.5)), "total": float(rounds_cfg.get("blast_s", 0.5)), "radius": radius})


func _blast_tick(dt: float) -> void:
	for i in range(blasts.size() - 1, -1, -1):
		var b: Dictionary = blasts[i]
		b.left = float(b.left) - dt
		if float(b.left) <= 0.0:
			(b.node as Node).queue_free()
			blasts.remove_at(i)
			continue
		var k: float = 1.0 - float(b.left) / float(b.total)
		(b.node as Node3D).scale = Vector3.ONE * (float(b.radius) * (0.25 + 0.75 * sqrt(k)))
		var mat := (b.node as MeshInstance3D).material_override as StandardMaterial3D
		mat.albedo_color.a = 0.5 * (1.0 - k)


## The coax gun's rig yaws to the point under the cross (no pitch: its bore sits on the turret).
func _slew_sec(dt: float) -> void:
	if aim_point == Vector3.ZERO:
		return
	var lp: Vector3 = sec_turret.get_parent().global_transform.affine_inverse() * aim_point
	var want_yaw: float = atan2(lp.x - sec_turret.position.x, lp.z - sec_turret.position.z)
	var yr: float = float(sec.get("yaw_rate", 2.0))
	sec_yaw += clampf(wrapf(want_yaw - sec_yaw, -PI, PI), -yr * dt, yr * dt)
	sec_turret.rotation.y = sec_yaw


func _fire2() -> void:
	var mn: Node3D = sec_muzzles[muzzle2_i % sec_muzzles.size()]
	muzzle2_i += 1
	var xf: Transform3D = mn.global_transform
	var fwd: Vector3 = xf.basis.z.normalized()
	var to: Vector3 = (aim_point - xf.origin).normalized()
	if aim_point != Vector3.ZERO and fwd.dot(to) > cos(float(sec.cone)):
		fwd = to
	var end: Vector3 = xf.origin + fwd * float(sec.range)
	var h := _ray(xf.origin, end)
	shots2 += 1
	var fb = game.rifle.feedback if game != null and game.rifle != null else null
	if not h.is_empty():
		hits2 += 1
		end = h.position
		var col = h.collider
		if col != null and col.has_method("hit"):
			col.hit()
		elif col != null and col.has_meta("m02_soldier") and game.soldiers != null:
			game.soldiers.player_hit(col, h.position)
		elif VehDmg.player_round(game, col, VehDmg.gun_raw("tank_coax"), String(display_name)):   # V58 VEHDMG
			pass
		if fb != null:
			fb.impact(h.position, h.normal, "target" if (col != null and col.has_method("hit")) else str(col.get_meta("surface", "metal")) if col != null else "metal")
	if not GunLookJ97.bolt(self, xf.origin, end, "coax"):   # J-97 FX (tracers_v66): the coaxial gun's round as a 3D tracer; else the box beam as before
		_bolt(xf.origin, end, String(sec.get("color", "fff2b0")))
		if game != null and game.fx != null:
			game.fx.muzzle(xf, "rifle", mn)
	sound2 += 1
	_play_shot(xf.origin, String(sec.get("sound", "")))
	sound_plays -= 1   # _play_shot counts the main gun's plays; the coax gun's are sound2


## Minimap icons for the four (veh2_minimap_v58): [{pos: Vector2 (x, z), color, text}].
static func map_icons(g: Node) -> Array:
	var out: Array = []
	if not v2("veh2_minimap_v58"):
		return out
	var cols: Dictionary = V58.value("veh2", "minimap", {})
	for v in g.veh58:
		out.append({"pos": Vector2(v.global_position.x, v.global_position.z), "color": Color(String(cols.get(v.actor_id, "9fc4d0"))), "text": String(v.display_name).to_upper()})
	return out


# ---- V58 VEHFIX (play note 2; data/v58/vehfix.json, switch impact_warm_v58, env REACH_IMPACT_WARM_V58=off): the stutter on every tank shell impact -----------------------------------
# Measured in a window (tests/v58/probe_impact.gd, docs/notes/v58/vehfix/HANDBACK.md): the blast sphere cost 230-340 ms on EVERY impact, the first impact of the run 670-860 ms more.
# Cause 1: the Compatibility renderer builds a StandardMaterial3D's shader when the first material with that feature key is drawn, and DESTROYS it when the last material with that key is freed.
# A blast (or a shell, or a bolt) is the only material of its kind and lives half a second: so every shot built the shader again, on the main thread, in the frame the sphere first drew.
# Fix: two anchor materials (the blast's key: alpha + emission + unshaded; the shell's and the bolt's key: emission + unshaded), static, never freed, drawn once so the shaders exist.
# Cause 2: the first fx.impact of a run loads and builds Astra's hangar contact carrier and the scorch (670 ms). Fix: the same warm-up draws a contact (the PD one and the plasma one)
# under the floor, in front of the camera (drawn, hidden by the deck), 12 frames after the first vehicle exists. Nothing is drawn where a player can see it.
static var _anchor_blast: StandardMaterial3D = null
static var _anchor_shell: StandardMaterial3D = null
static var _warm_stage := 0
static var _warm_frames := 0
static var _warm_nodes: Array = []
static var warm_log: Array = []         ## gauge sensor: what the warm-up did, frame by frame
static var control_cold := false        ## gauge control only: the anchors are dropped again at once (the old behaviour)


static func warm_on() -> bool:
	return V58.flag("impact_warm_v58") and not control_cold


static func _anchor(alpha: bool) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(1, 1, 1, 0.5 if alpha else 1.0)
	m.emission_enabled = true
	m.emission = Color(1, 1, 1)
	m.emission_energy_multiplier = 1.0
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	if alpha:
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	return m


func _impact_warm_tick() -> void:
	if _warm_stage >= 2 or not warm_on() or game == null:
		return
	if _warm_stage == 0:
		_warm_frames += 1
		if _warm_frames < 12 or game.fx == null:
			return
		_anchor_blast = _anchor(true)
		_anchor_shell = _anchor(false)
		# An offscreen stage of its own (a SubViewport with its own world and camera): every shader program is shared by all viewports of the one GL context, so what is drawn here is built
		# for the game's viewport too, and the player sees none of it (no flash in the hangar).
		var sv := SubViewport.new()
		sv.size = Vector2i(64, 64)
		sv.own_world_3d = true
		sv.transparent_bg = true
		sv.render_target_update_mode = SubViewport.UPDATE_ALWAYS
		add_child(sv)
		var cam := Camera3D.new()
		cam.position = Vector3(0.0, 0.0, 4.0)
		sv.add_child(cam)
		cam.current = true
		var t0 := Time.get_ticks_usec()
		for a in [_anchor_blast, _anchor_shell]:
			var sp := SphereMesh.new()
			sp.radius = 0.5
			sp.height = 1.0
			sp.radial_segments = 8
			sp.rings = 4
			var mi := MeshInstance3D.new()
			mi.mesh = sp
			mi.material_override = a
			sv.add_child(mi)
		var b8 = load("res://fps/v58/b8rest_v58.gd").get_for(game)   # Astra's hangar contact carriers (b8_hangar_v58), made the way hangar_contact makes them
		if b8 != null and b8.binder != null:
			for kind in ["pd", "plasma"]:
				var id := String(((b8._cfg().get("hangar", {}) as Dictionary)).get(kind, ""))
				var m = b8._make(id, 1)
				if m != null:
					sv.add_child(m)
					b8.binder.sample(m, 0.0)
		var spr := Sprite3D.new()   # the scorch mark the impact leaves
		spr.texture = game.fx.textures.smoke
		spr.pixel_size = 0.5 / 512.0
		spr.modulate = Color(0.25, 0.22, 0.22, 0.55)
		sv.add_child(spr)
		warm_log.append("stage built %d us" % (Time.get_ticks_usec() - t0))
		_warm_nodes.append(sv)
		_warm_stage = 1
		_warm_frames = 0
		return
	_warm_frames += 1
	if _warm_frames >= 6:   # drawn for a few frames, then the stage goes; the anchors stay
		for n in _warm_nodes:
			if is_instance_valid(n):
				(n as Node).queue_free()
		_warm_nodes.clear()
		_warm_stage = 2
		warm_log.append("done")


# ---- V58 VEHDRIVE (wave 13; Costa's play notes 10, 11, 13; data/v58/vehdrive.json, env REACH_<NAME>=off) -------------------------------------------------
# veh_aim_v58     the tank guns fire toward the point under the cross, no arc assist (the hunks in _slew_turret and _launch_shell call _vd_dir)
# veh_treads_v58  the Scorpion's tread shoes (Astra's TreadShoe nodes in each track pod) roll with that side's ground speed: the band on the ground stands still, the top band runs at twice the speed
# veh_climb_v58   a tank's ride springs hold every point to the highest ground within climb reach and to a step seen ahead, so it rides up a step instead of stopping dead
# veh_cam_v58     the Scorpion's driver camera sits higher and looks further down (camera_director.gd reads camera_pitch_v58 after the angled view is set)
static var control_tilt := 0.0           ## gauge control only (VEHAIM tilt): the cross's ray is turned this many radians about +Y
static var control_tread_freeze := false ## gauge control only (VEHTREAD frozen): the shoes stay where they are
var vd_last := {}                        ## sensor: the last round's {from, dir, aim, cam, frame}
var vd_pods: Array = []                  ## [{node: the pod (SUSPENSION_n), mid: the shoes' centre in its frame, s: metres rolled, v: ground speed, rows: [{dir, zlo, span, shoes: [{node, base_z, cz}]}]}]
var vd_climb_lift := 0.0                 ## sensor: how far the springs are holding the tank above its lowest ground (m)
var vd_ahead := -INF                     ## sensor: the step top seen ahead (world y), -INF when none
var _vd_climb_h := 0.0
var _vd_climb_v61 := false             ## V61 VEH (climb_v61): the footprint slab sets the springs' top
var _vd_cam_pitch = null


func _vd_setup() -> void:
	if V58.flag("veh_cam_v58"):
		var c: Dictionary = (V58.value("vehdrive", "camera", {}) as Dictionary).get(_tid(), {})   # V65 VEH0: _tid() in this function
		if not c.is_empty():
			tuning["cameraHeight"] = float(c.get("height", tuning.cameraHeight))
			tuning["cameraLength"] = float(c.get("length", tuning.cameraLength))
			_vd_cam_pitch = deg_to_rad(float(c.get("pitch_deg", -12.0)))
	if V58.flag("veh_aim_v58") and not guns.is_empty() and (V58.value("vehdrive", "cone", {}) as Dictionary).has(_tid()):
		guns = guns.duplicate()   # the row's own dictionary is the loader's cache: never written
		guns["cone"] = float((V58.value("vehdrive", "cone", {}) as Dictionary)[_tid()])   # the Ghost's fixed guns converge on the cross within this angle of the nose (the angled view opens 20 deg off it)
	if V58.flag("veh_climb_v58") and vtype == "hover":
		_vd_climb_h = float((V58.value("vehdrive", "climb", {}) as Dictionary).get(_tid(), 0.0))
	if vtype == "hover" and ClimbV61.on_for(_tid()):   # V61 VEH (climb_v61, P60-11)
		_vd_climb_h = ClimbV61.reach(_tid(), row)
		_vd_climb_v61 = true
	elif vtype == "hover" and load("res://fps/v68/aaridge/ride.gd").climb_share(String(actor_id)) > 0.0:   # V68 AARIDGE ride-in: the Millipede climbs as the Wraith does (its 0.48 m ride left the 13 m hull's nose digging into a 12 deg slope: MILLFINE5) (off: 0)
		_vd_climb_h = load("res://fps/v68/aaridge/ride.gd").climb_share(String(actor_id)) * float(row.get("height", 0.0))
		_vd_climb_v61 = true
	if V58.flag("veh_treads_v58"):
		_vd_build_treads()


## The camera director's default pitch for this vehicle (null: keep the director's own).
func camera_pitch_v58():
	return _vd_cam_pitch


## The direction a round leaves in: toward the point under the cross when that is inside the gun's cone of the bore, else along the bore.
func _vd_dir(origin: Vector3, bore: Vector3) -> Vector3:
	if aim_point == Vector3.ZERO:
		return bore
	var to: Vector3 = (aim_point - origin).normalized()
	return to if bore.dot(to) > cos(float(guns.get("cone", 0.12))) else bore


func _vd_note(origin: Vector3, dir: Vector3) -> void:
	var cam: Camera3D = get_viewport().get_camera_3d()
	vd_last = {"from": origin, "dir": dir.normalized(), "aim": aim_point, "cam": cam.global_position if cam != null else Vector3.ZERO, "frame": Engine.get_physics_frames()}


# -- treads: derived from the package (the shoes' own mesh boxes give the rows, the pitch and the span; nothing typed) --

func _vd_build_treads() -> void:
	var by_pod := {}
	var stack: Array = [astra]
	while not stack.is_empty():
		var c: Node = stack.pop_back()
		for k in c.get_children():
			stack.append(k)
		if c is MeshInstance3D and String(c.name).begins_with("TreadShoe") and (c as MeshInstance3D).mesh != null:
			var pod: Node = c.get_parent()
			if not by_pod.has(pod):
				by_pod[pod] = []
			var ctr: Vector3 = (c as Node3D).transform * ((c as MeshInstance3D).mesh.get_aabb().get_center())
			(by_pod[pod] as Array).append({"node": c, "base_z": (c as Node3D).position.z, "cz": ctr.z, "cy": ctr.y})
	for pod in by_pod:
		var shoes: Array = by_pod[pod]
		var ylo := INF
		var yhi := -INF
		for s in shoes:
			ylo = minf(ylo, float(s.cy))
			yhi = maxf(yhi, float(s.cy))
		var rows: Array = []
		for top in [false, true]:
			var row: Array = []
			for s in shoes:
				if (float(s.cy) > (ylo + yhi) * 0.5) == top:
					row.append(s)
			if row.size() < 2:
				continue
			row.sort_custom(func(a, b): return float(a.cz) < float(b.cz))
			var gaps: Array = []
			for i in range(1, row.size()):
				gaps.append(float(row[i].cz) - float(row[i - 1].cz))
			gaps.sort()
			var pitch: float = float(gaps[gaps.size() / 2])
			# Astra's +Z is the nose: rolling forward, the band on the ground moves to -Z against the hull, the top band to +Z
			rows.append({"dir": 1.0 if top else -1.0, "zlo": float(row[0].cz) - pitch * 0.5, "span": pitch * float(row.size()), "pitch": pitch, "shoes": row})
		var mid := Vector3.ZERO
		for s in shoes:
			mid += (s.node as Node3D).transform * ((s.node as MeshInstance3D).mesh.get_aabb().get_center())
		mid /= float(shoes.size())   # the band's own centre in the pod's frame: a turn's speed is taken where the shoes run, not at the pod's pivot
		if not rows.is_empty():
			vd_pods.append({"node": pod, "mid": mid, "s": 0.0, "v": 0.0, "rows": rows})


func _vd_treads(dt: float) -> void:
	if vd_pods.is_empty():
		return
	var fwd: Vector3 = -global_basis.z
	for pod in vd_pods:
		var pt: Vector3 = (pod.node as Node3D).global_transform * Vector3(pod.mid)
		var v: float = (linear_velocity + angular_velocity.cross(pt - global_position)).dot(fwd)
		pod.v = v
		if control_tread_freeze:
			continue
		pod.s = float(pod.s) + v * dt
		for row in pod.rows:
			for sh in row.shoes:
				var nz: float = float(row.zlo) + fposmod(float(sh.cz) - float(row.zlo) + float(row.dir) * float(pod.s), float(row.span))
				(sh.node as Node3D).position.z = float(sh.base_z) + (nz - float(sh.cz))


# -- climb --

## The hover springs with a common top: every point is held `ride` above the highest ground under the tank (or a step seen ahead in the direction of travel),
## as long as that is within climb reach of the lowest ground under it. On flat ground the top is the ground itself and this is the plain spring.
func _vd_springs(space: PhysicsDirectSpaceState3D, g: float, kp: float, kd: float, throttle: float) -> void:
	var hits: Array = []
	var lo := INF
	var hi := -INF
	for p in hover_pts:
		var from: Vector3 = to_global(p)
		var q := PhysicsRayQueryParameters3D.create(from, from + Vector3.DOWN * (ride * 2.4 + _vd_climb_h), 1, [get_rid()])
		var h := space.intersect_ray(q)
		if h.is_empty():
			continue
		hits.append({"from": from, "y": float(h.position.y)})
		lo = minf(lo, float(h.position.y))
		hi = maxf(hi, float(h.position.y))
	hover_grounded = hits.size()
	if hits.is_empty():
		vd_climb_lift = 0.0
		return
	var top: float = minf(hi, lo + _vd_climb_h)
	vd_ahead = _vd_ahead(space, throttle, lo)
	if vd_ahead > -INF:
		top = maxf(top, minf(vd_ahead, lo + _vd_climb_h) + float(V58.value("vehdrive", "climb_clear", 0.12)))
	if _vd_climb_v61:   # V61 VEH (climb_v61, P60-11): the highest thing under the whole footprint (and a little ahead) within reach
		var vfn: float = linear_velocity.dot(-global_basis.z)
		var sg := 0.0
		if absf(throttle) > 0.05:
			sg = signf(throttle)
		elif absf(vfn) > 0.5:
			sg = signf(vfn)
		var under: float = ClimbV61.top_under(self, space, lo, _vd_climb_h, sg, (float(V58.value("vehdrive", "climb_look", 0.6)) + absf(vfn) * float(V58.value("vehdrive", "climb_look_s", 0.45))) if sg != 0.0 else 0.0)
		if under > -INF:
			top = maxf(top, under + ClimbV61.clear())
	vd_climb_lift = top - lo
	var n: int = hover_pts.size()
	for e in hits:
		var from: Vector3 = e.from
		var d: float = from.y - float(e.y)
		var want: float = ride + (top - float(e.y))
		var r: Vector3 = from - global_position
		var vpt: Vector3 = linear_velocity + angular_velocity.cross(r)
		var f: float = maxf(0.0, g + kp * (want - d) - kd * vpt.y) * mass / float(n)
		apply_force(Vector3.UP * f, r)


## A climbable step ahead of the tracks in the direction of travel: the highest top found by downward probes just past the footprint's front (or rear) edge,
## higher than the ground under the tank and no higher than climb reach. A taller wall is not seen (the probe starts inside it, and a ray does not hit from inside).
func _vd_ahead(space: PhysicsDirectSpaceState3D, throttle: float, lo: float) -> float:
	if foot_aabb.size == Vector3.ZERO:
		return -INF
	var vf: float = linear_velocity.dot(-global_basis.z)
	var sgn := 0.0
	if absf(throttle) > 0.05:
		sgn = signf(throttle)
	elif absf(vf) > 0.5:
		sgn = signf(vf)
	if sgn == 0.0:
		return -INF
	var look: float = float(V58.value("vehdrive", "climb_look", 0.6)) + absf(vf) * float(V58.value("vehdrive", "climb_look_s", 0.45))
	var z: float = foot_aabb.position.z - look if sgn > 0.0 else foot_aabb.end.z + look
	var bottom: float = foot_aabb.position.y
	var best := -INF
	for fx in [-0.3, 0.3]:
		var x: float = foot_aabb.position.x + foot_aabb.size.x * (0.5 + fx)
		var from: Vector3 = to_global(Vector3(x, bottom + _vd_climb_h + 0.05, z))
		from.y = maxf(from.y, lo + _vd_climb_h + 0.05)
		var q := PhysicsRayQueryParameters3D.create(from, from + Vector3.DOWN * (_vd_climb_h + 0.7), 1, [get_rid()])
		var h := space.intersect_ray(q)
		if h.is_empty():
			continue
		var y: float = float(h.position.y)
		if y > lo + 0.05 and y <= lo + _vd_climb_h:
			best = maxf(best, y)
	return best


# ---- VULGHOST (ghostfix_v66, S-2026-11-28; Costa's desert playtest) ------------------------------------------------------------------------------------
# The Ghost (any hover vehicle row whose id begins 'ghost'): a narrower convergence arc, rounds clamped to its edge, a measured fire rate, a real boost (Shift).
var vg66_g := -1
var vg66_boost := 1.0          ## charge 0..1
var vg66_boost_ready := true
var vg66_boosting := false     ## sensor: the boost is pushing this tick
var vg66_fov0 := -1.0

func vg66_ghost() -> bool:
	if vg66_g < 0:
		vg66_g = 1 if (String(_tid()).begins_with("ghost") and VG66.flag("ghostfix_v66")) else 0
		if vg66_g == 1 and VG66.ghost("rate", 0.0) > 0.0 and not guns.is_empty():   # the fire-rate knob (0 = the row's own 3.2 rounds/s): Costa's answer on "too fast" is a number here
			guns = guns.duplicate()
			guns["rate"] = VG66.ghost("rate", 0.0)
	return vg66_g == 1

## The direction toward the cross, clamped to the Ghost's arc in the gun's own frame (+Z the bore): left/right within yaw_deg, up within up_deg, down within down_deg.
func vg66_aim(gun: Basis, to: Vector3) -> Vector3:
	var g := gun.orthonormalized()
	var l := g.inverse() * to
	var yaw := atan2(l.x, l.z)
	var pitch := atan2(l.y, Vector2(l.x, l.z).length())
	var cy := clampf(yaw, -deg_to_rad(VG66.ghost("yaw_deg", 9.0)), deg_to_rad(VG66.ghost("yaw_deg", 9.0)))
	var cp := clampf(pitch, -deg_to_rad(VG66.ghost("down_deg", 35.0)), deg_to_rad(VG66.ghost("up_deg", 10.0)))
	vg66_clamped = not (is_equal_approx(cy, yaw) and is_equal_approx(cp, pitch))
	var d := Vector3(sin(cy) * cos(cp), sin(cp), cos(cy) * cos(cp))
	return (g * d).normalized()

var vg66_clamped := false   ## sensor: the last round was clamped to the arc's edge
var vg66_holds := 0          ## sensor: ticks the guns held because the view was too far off the nose

## The Ghost's guns hold (no round, no sound) while the player looks more than view_deg off the nose, left or right: a round clamped to the arc would fly
## off screen there (Costa 28 Nov: sound but no shot). The player's own driver seat only (an AI crew aims its own way).
func vg66_held() -> bool:
	if not vg66_ghost() or not occupied or role != "driver" or SeatV58.ai_drives(self):
		return false
	var cam: Camera3D = get_viewport().get_camera_3d()
	if cam == null:
		return false
	var cf := -cam.global_basis.z
	var nose := -global_basis.z
	cf.y = 0.0
	nose.y = 0.0
	if cf.length_squared() < 0.0001 or nose.length_squared() < 0.0001:
		return false
	var off := rad_to_deg(cf.normalized().angle_to(nose.normalized()))
	if off > VG66.ghost("view_deg", 75.0):
		vg66_holds += 1
		return true
	return false
var vg66_pending: Array = []   ## [{t: seconds to arrival, f: the hit}] bolts in flight
## The Ghost's cosmetic bolt speed for the package (glue.vehicle_gun reads it; 0 = the package row's own bolt_mps).
func vg66_bolt_mps() -> float:
	return VG66.ghost("bolt_mps", 0.0) if vg66_ghost() else 0.0

## The bore turned toward the cross by at most `cone` (radians): the nearest direction inside the arc.
static func vg66_clamp(bore: Vector3, to: Vector3, cone: float) -> Vector3:
	var ang := bore.angle_to(to)
	if ang <= cone or ang < 0.0001:
		return to
	var axis := bore.cross(to)
	if axis.length_squared() < 1e-8:
		return bore
	return bore.rotated(axis.normalized(), cone).normalized()
