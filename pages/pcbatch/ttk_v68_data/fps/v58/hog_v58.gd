## V58 lane ANIMVEH: the Warthog's extras. Everything here is fiction (a video game).
## A Node3D child of the rover (fps/actors/rover/controller.gd). It adds, each behind its own switch (data/v58/animveh.json, env REACH_<NAME>=off):
##   hog_turret_v58  a three-barrel chaingun on the rear deck (our own model, built in code), fired from the gunner seat (G11, R-P572-52)
##   hog_seats_v58   a gunner seat (rear deck) and a passenger seat (right); E boards the NEAREST of the three seats; the driver seat is the old one
##   hog_wheels_v58  a steering wheel in the cab that turns with the steering, and coil-over shocks that stretch with each wheel's suspension
## Seat design: the Warthog stays ONE vehicle ("ROVER" mode). `role` says which seat the player holds; board_anchor / seat_anchor follow the seat nearest the
## player while nobody sits, so possession.gd, demo.gd's prompt and the reach test need no change. The gunner and the passenger leave the rover parked.
extends Node3D

const V58 := preload("res://fps/v58/loader.gd")
const VehFix := preload("res://fps/v58/vehfix_v58.gd")   # V58 VEHFIX: the shot-only layer of the hangar hulls
const SeatV58 := preload("res://fps/v58/seat_v58.gd")   # V58 VEHEXIT: ai_drives
const VehDmg := preload("res://fps/v58/vehdmg_v58.gd")   # V58 VEHDMG: a round on a vehicle wears its hit points
const WfxVoices := preload("res://fps/v64/wfx/voices.gd")   # V64 WFX (sndtail_v64)
const WfxImpact := preload("res://fps/v64/wfx/impact3d.gd")   # V64 WFX (impact3d_v64)
## V58 REQVAR: a Warthog VARIANT (the rover controller with variant_v58 set, fps/v58/reqvar/warthog_var_v58.gd) uses this same node. It does not build the code chaingun, steering wheel or
## shocks: it ADOPTS what Astra's model carries (TURRET yaw / BARREL pitch / MUZZLE, STEERING_WHEEL / STEERING_SPIN, SEAT_* nodes), so the seats, the slew, the crew's aim and the
## exit are the same code the Warthog's are. Its gun is the variant's own weapon row (data/v58/reqvar.json): a Gauss round (one heavy hitscan) or a rocket (a ray, then a burst).
const SEATS := {
	"driver": {"board": Vector3(-2.6, -0.8, 0.0), "seat": Vector3(-0.65, 1.1, 0.35), "label": "driver"},
	"passenger": {"board": Vector3(2.6, -0.8, 0.0), "seat": Vector3(0.65, 1.1, 0.35), "label": "passenger"},
	"gunner": {"board": Vector3(0.0, -0.8, 4.4), "seat": Vector3(0.0, 1.55, 2.75), "label": "gunner"},
}
const PIVOT := Vector3(0.0, 2.35, 2.05)     # the gun's yaw axis (rover-local; nose is -Z)
const PITCH_MIN := -0.17
const PITCH_MAX := 1.05
const YAW_RATE := 4.0                      # rad/s the turret slews to the camera's aim point
const PITCH_RATE := 2.4
const SPIN_MAX := 38.0                     # rad/s of the barrel cluster
const FIRE_RATE := 11.0                    # rounds per second once spun up
const SPIN_READY := 0.65                   # fraction of SPIN_MAX before the first round leaves
const RANGE := 600.0

var rover: VehicleBody3D
var game: Node3D
var role := "driver"                       # the seat held now (set when the player sits)
var candidate := "driver"                  # the seat nearest the player while nobody sits
var turret: Node3D                         # yaw node
var pitch_node: Node3D
var barrels: Node3D                        # spins about the bore
var muzzle: Node3D   # V58 REQVAR: a Marker3D in the code-built gun, the model's own MUZZLE node (a Node3D) in a variant
var wheel_node: Node3D                     # the steering wheel in the cab
var shocks: Array = []                     # [{mesh, wheel}]
var turret_yaw := 0.0                      # rad, rover-local, 0 = straight ahead (-Z), positive = left
var turret_pitch := 0.0
var spin := 0.0                            # 0..1
var heat := 0.0
var overheated := false
var fire_cd := 0.0
var shots_fired := 0
var hits := 0
var kick := 0.0
var sound_plays := 0
var wheel_angle := 0.0
var aim_point := Vector3.ZERO
var voices: Array[AudioStreamPlayer3D] = []
var voice_i := 0
var _was_occupied := false
var rng := RandomNumberGenerator.new()
var variant: Dictionary = {}                # V58 REQVAR: the variant's row ({} = the standing Warthog)
var seat_table: Dictionary = SEATS          # V58 REQVAR: role -> {board, seat, label} (a variant reads its own from the model's SEAT_* nodes; the Warthog's is the const)
var gun_pivot: Vector3 = PIVOT              # V58 REQVAR: the turret's yaw axis in the rover's frame (the model's TURRET node)
var weapon: Dictionary = {}                 # V58 REQVAR: the variant's weapon row
var blasts_v58: Array = []                  # V58 REQVAR: [{node, left, total, radius}] the rocket bursts being drawn
var bursts := 0                             # V58 REQVAR: sensor: rocket bursts so far
var splash_victims := 0                     # V58 REQVAR: sensor: bodies a burst hurt
var last_burst := Vector3.ZERO              # V58 REQVAR: sensor: where the last burst was
var last_hit := ""                          # V58 REQVAR: sensor: what the last round met


static func turret_on() -> bool:
	return V58.flag("hog_turret_v58")


static func seats_on() -> bool:
	return V58.flag("hog_seats_v58")


static func wheels_on() -> bool:
	return V58.flag("hog_wheels_v58")


func setup(r: VehicleBody3D, g: Node3D) -> void:
	rover = r
	game = g
	name = "HogV58"
	rng.seed = 5811
	var vr = r.get("variant_v58")   # V58 REQVAR
	if vr is Dictionary and not (vr as Dictionary).is_empty():
		variant = vr
		_adopt_variant()
		_build_voices()
		return
	if turret_on():
		_build_turret()
	if wheels_on():
		_build_wheel_and_shocks()
	if seats_on():
		rover.display_name = "Warthog"
	_build_voices()


func anchor_world(which: String) -> Vector3:
	return rover.to_global(seat_table[which].board)   # V58 REQVAR: seat_table is SEATS for the Warthog


## V58 REQVAR: a transform's position in the model's frame (the model sits at the rover's origin; its wheel pivots are reparented out, the other nodes stay).
func _model_pos(n: Node3D) -> Vector3:
	var p := Vector3.ZERO
	var xf := Transform3D.IDENTITY
	var c: Node = n
	while c != null and c != rover.model:
		if c is Node3D:
			xf = (c as Node3D).transform * xf
		c = c.get_parent()
	p = xf.origin
	return p


## V58 REQVAR: bind the variant's model parts. Nothing is typed here that the package carries: the seats, the gun's pivot and bore, the wheel. A missing part is a named failure
## (variant_error), never a fake: the factory refuses the variant.
var variant_error := ""


func _adopt_variant() -> void:
	var m: Node3D = rover.model
	var w: Dictionary = variant.get("weapon", {})
	weapon = w
	if not w.is_empty():
		turret = m.find_child(String(w.get("turret", "TURRET")), true, false) as Node3D
		pitch_node = turret.find_child(String(w.get("barrel", "BARREL")), true, false) as Node3D if turret != null else null
		muzzle = pitch_node.find_child(String(w.get("muzzle", "MUZZLE")), true, false) as Node3D if pitch_node != null else null
		if turret == null or pitch_node == null or muzzle == null:
			variant_error = "the model has no TURRET / BARREL / MUZZLE chain"
		else:
			gun_pivot = _model_pos(turret)
	wheel_node = m.find_child("STEERING_WHEEL", true, false) as Node3D
	if wheel_node == null:   # the importer may suffix or rename the empty: take the first node whose name starts with it
		for ch in m.find_children("STEERING_WHEEL*", "Node3D", true, false):
			wheel_node = ch as Node3D
			break
	if wheel_node == null:
		var sp0 := m.find_child("STEERING_SPIN*", true, false) as Node3D
		if sp0 != null:
			wheel_node = sp0.get_parent() as Node3D
	var table := {}
	for role in (variant.get("seats", []) as Array):
		var node_name := String((variant.get("seat_nodes", {}) as Dictionary).get(role, "SEAT_" + String(role).to_upper()))
		var nd := m.find_child(node_name, true, false) as Node3D
		if nd == null:
			variant_error = "the model has no %s" % node_name
			continue
		var p: Vector3 = _model_pos(nd)
		var side := -1.0 if p.x < -0.05 else (1.0 if p.x > 0.05 else 0.0)
		var board: Vector3 = Vector3(side * float(variant.get("board_x", 2.6)), -0.8, p.z) if side != 0.0 else Vector3(0.0, -0.8, p.z + float(variant.get("board_behind", 1.65)))
		table[String(role)] = {"board": board, "seat": p, "label": String(role).replace("_", " ")}
	seat_table = table
	rover.display_name = String(variant.get("display", "Warthog"))


# ---- the model (our own geometry; no game mesh) ---------------------------------------------------------------------------------------------------------

func _mat(c: Color, metal := 0.5, rough := 0.55) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.metallic = metal
	m.roughness = rough
	return m


func _cyl(parent: Node3D, pos: Vector3, radius: float, length: float, mat: Material, along_z := false) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = radius
	cm.bottom_radius = radius
	cm.height = length
	cm.radial_segments = 14
	mi.mesh = cm
	mi.material_override = mat
	mi.position = pos
	if along_z:
		mi.rotation.x = PI * 0.5
	parent.add_child(mi)
	return mi


func _box(parent: Node3D, pos: Vector3, size: Vector3, mat: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = size
	mi.mesh = bm
	mi.material_override = mat
	mi.position = pos
	parent.add_child(mi)
	return mi


func _build_turret() -> void:
	var olive := _mat(Color("5d6a4a"), 0.35, 0.7)
	var steel := _mat(Color("2f3438"), 0.85, 0.35)
	var dark := _mat(Color("1b1f22"), 0.6, 0.5)
	var brass := _mat(Color("a98c3c"), 0.9, 0.3)
	var base := Node3D.new()
	base.name = "TurretPedestal"
	rover.add_child(base)
	base.position = Vector3(PIVOT.x, 1.5, PIVOT.z)
	_cyl(base, Vector3(0, 0.05, 0), 0.34, 0.1, olive)                    # the mounting plate on the rear deck
	_cyl(base, Vector3(0, 0.45, 0), 0.1, 0.8, steel)                     # the post, up to the bearing
	_cyl(base, Vector3(0, 0.84, 0), 0.2, 0.08, dark)                     # the turret ring
	turret = Node3D.new()
	turret.name = "TurretYaw"
	rover.add_child(turret)
	turret.position = PIVOT
	_box(turret, Vector3(0, -0.12, 0.0), Vector3(0.5, 0.1, 0.55), olive)   # the yoke's cradle
	_box(turret, Vector3(-0.2, 0.0, 0.0), Vector3(0.06, 0.3, 0.5), olive)  # the yoke's cheeks
	_box(turret, Vector3(0.2, 0.0, 0.0), Vector3(0.06, 0.3, 0.5), olive)
	pitch_node = Node3D.new()
	pitch_node.name = "TurretPitch"
	turret.add_child(pitch_node)
	_box(pitch_node, Vector3(0, 0, -0.1), Vector3(0.3, 0.26, 0.55), steel)  # the receiver
	_box(pitch_node, Vector3(0.28, -0.04, 0.05), Vector3(0.26, 0.22, 0.34), olive)   # the ammo box, side-fed
	_box(pitch_node, Vector3(0.28, -0.04, 0.05), Vector3(0.28, 0.04, 0.18), brass)   # the belt
	_cyl(pitch_node, Vector3(0, 0, -0.55), 0.16, 0.34, dark, true)         # the barrel housing (the drive)
	barrels = Node3D.new()
	barrels.name = "Barrels"
	pitch_node.add_child(barrels)
	barrels.position = Vector3(0, 0, -0.72)
	for i in 3:                                                           # three barrels, 120 degrees apart
		var a := float(i) * TAU / 3.0
		_cyl(barrels, Vector3(cos(a) * 0.075, sin(a) * 0.075, -0.55), 0.034, 1.1, steel, true)
	_cyl(barrels, Vector3(0, 0, -0.35), 0.11, 0.05, dark, true)            # the clamp rings
	_cyl(barrels, Vector3(0, 0, -1.0), 0.11, 0.05, dark, true)
	muzzle = Marker3D.new()
	muzzle.name = "Muzzle"
	pitch_node.add_child(muzzle)
	muzzle.position = Vector3(0, 0, -1.85)
	# the gunner's shield: a plate behind the receiver, turning with the gun, with a vision slit
	_box(turret, Vector3(0, 0.12, 0.42), Vector3(0.9, 0.5, 0.05), olive)
	_box(turret, Vector3(0, 0.2, 0.455), Vector3(0.5, 0.06, 0.02), dark)
	# handles
	_cyl(turret, Vector3(-0.18, 0.1, 0.3), 0.025, 0.22, steel).rotation.z = PI * 0.5
	_cyl(turret, Vector3(0.18, 0.1, 0.3), 0.025, 0.22, steel).rotation.z = PI * 0.5


func _build_wheel_and_shocks() -> void:
	var rubber := _mat(Color("15181a"), 0.1, 0.8)
	var steel := _mat(Color("8a9199"), 0.9, 0.3)
	wheel_node = Node3D.new()
	wheel_node.name = "SteeringWheel"
	rover.add_child(wheel_node)
	wheel_node.position = Vector3(-0.65, 1.52, -0.18)
	wheel_node.rotation.x = -0.9                                          # the column leans toward the driver
	var col := _cyl(wheel_node, Vector3(0, 0, -0.1), 0.02, 0.3, steel, true)
	col.name = "Column"
	var rim := MeshInstance3D.new()
	var tm := TorusMesh.new()
	tm.inner_radius = 0.13
	tm.outer_radius = 0.17
	tm.rings = 18
	tm.ring_segments = 8
	rim.mesh = tm
	rim.material_override = rubber
	rim.rotation.x = PI * 0.5                                             # the disc faces the driver (along the column)
	wheel_node.add_child(rim)
	var rim_hold := Node3D.new()                                          # the spokes live on the rim's own node so they turn with the wheel
	rim_hold.name = "Spin"
	wheel_node.add_child(rim_hold)
	rim.reparent(rim_hold, false)
	for i in 3:
		var s := _box(rim_hold, Vector3.ZERO, Vector3(0.28, 0.025, 0.025), steel)
		s.rotation.z = float(i) * PI / 3.0
	# coil-over shocks: one per wheel, from a point on the body to the wheel hub; stretched each frame
	var spring := _mat(Color("c4572b"), 0.4, 0.5)
	for w in rover.wheels:
		var mi := MeshInstance3D.new()
		var cm := CylinderMesh.new()
		cm.top_radius = 0.045
		cm.bottom_radius = 0.045
		cm.height = 1.0
		cm.radial_segments = 8
		mi.mesh = cm
		mi.material_override = spring
		rover.add_child(mi)
		shocks.append({"mesh": mi, "wheel": w, "top": Vector3(signf(w.position.x) * 0.95, 1.05, w.position.z)})


func _build_voices() -> void:
	if DisplayServer.get_name() == "headless":
		return
	for i in 5:
		var p := AudioStreamPlayer3D.new()
		p.bus = "Effects"
		p.unit_size = 10
		p.max_distance = 220
		add_child(p)
		voices.append(p)


# ---- seats ----------------------------------------------------------------------------------------------------------------------------------------------

## While nobody sits: the seat nearest the player becomes the boarding point and the seat anchor (so E, the prompt and the reach test all see it).
func refresh_candidate() -> void:
	if not (seats_on() or not variant.is_empty()) or rover.occupied or game == null or game.player == null:   # V58 REQVAR: a variant always has its seats
		return
	var best := "driver"
	var bd := 1e9
	for k in seat_table:
		var d: float = game.player.global_position.distance_to(anchor_world(k))
		if d < bd:
			bd = d
			best = k
	candidate = best
	rover.board_anchor = seat_table[best].board
	rover.seat_anchor.position = seat_table[best].seat


func seat_text() -> String:
	return String(seat_table[role].label)


func prompt_text() -> String:
	if not variant.is_empty():   # V58 REQVAR
		return "E · Board %s (%s)" % [rover.display_name, String(seat_table[candidate].label)]
	return "E · Board Warthog (%s)" % String(SEATS[candidate].label) if seats_on() else "E · Board " + rover.display_name


# ---- the tick (called from the rover's tick, only while the world runs) -----------------------------------------------------------------------------

func parked() -> bool:
	return rover.occupied and role != "driver" and not SeatV58.ai_drives(rover)   # V58 VEHEXIT: an AI driver keeps it moving under a player gunner


func tick(dt: float, cmd: Dictionary) -> void:
	var occ: bool = rover.occupied
	if occ and not _was_occupied:
		role = candidate if (seats_on() or not variant.is_empty()) else "driver"   # V58 REQVAR
	if not occ:
		role = "driver"
	_was_occupied = occ
	if not occ:
		refresh_candidate()
	_tick_wheel(dt)
	_tick_turret(dt, cmd)


func _tick_wheel(dt: float) -> void:
	if wheel_node == null:
		return
	wheel_angle = lerpf(wheel_angle, rover.steering * 4.0, 1.0 - exp(-12.0 * dt))   # D steers right (steering < 0): the rim turns clockwise as the driver sees it = a negative turn about the +Z that points at him
	var spin_n := wheel_node.get_node_or_null("Spin")
	if spin_n == null:
		spin_n = wheel_node.find_child("STEERING_SPIN*", true, false)   # V58 REQVAR: Astra's own steering wheel (STEERING_WHEEL / STEERING_SPIN), turned about the same local Z
	if spin_n != null:
		(spin_n as Node3D).rotation.z = wheel_angle


func _tick_turret(dt: float, cmd: Dictionary) -> void:
	if turret == null:
		return
	var gunner: bool = rover.occupied and role == "gunner"
	fire_cd = maxf(0.0, fire_cd - dt)
	kick = move_toward(kick, 0.0, dt * 0.9)
	var want_fire: bool = gunner and bool(cmd.get("fire", false)) and not overheated
	if not variant.is_empty():   # V58 REQVAR: a Gauss gun and a rocket pod have no barrel cluster to spin up: ready the moment the trigger is down
		spin = 1.0 if want_fire else 0.0
	else:
		spin = move_toward(spin, 1.0 if want_fire else 0.0, dt * (2.2 if want_fire else 0.9))
	if barrels != null:
		barrels.rotate_z(-spin * SPIN_MAX * dt)
	if gunner:
		_slew(dt)
	heat = maxf(0.0, heat - dt * (0.18 if not want_fire else 0.0))
	if overheated and heat < 0.45:
		overheated = false
	if want_fire and spin >= SPIN_READY and fire_cd <= 0.0:
		fire_cd = 1.0 / (float(weapon.get("rate", FIRE_RATE)) if not variant.is_empty() else FIRE_RATE)
		_fire()
	turret.rotation.y = turret_yaw
	pitch_node.rotation.x = turret_pitch
	pitch_node.position.z = kick * 0.07


## The turret follows the point the camera's centre line meets (the crosshair), slew-limited.
func _slew(dt: float) -> void:
	var cam: Camera3D = get_viewport().get_camera_3d()
	if cam == null:
		return
	var from: Vector3 = cam.global_position
	var dir: Vector3 = -cam.global_basis.z
	var far: Vector3 = from + dir * RANGE
	var hit := _ray(from, far)
	aim_point = hit.get("position", far)
	var local: Vector3 = rover.to_local(aim_point) - gun_pivot   # V58 REQVAR: the PIVOT const for the Warthog, the model's TURRET for a variant
	var want_yaw: float = atan2(-local.x, -local.z)
	var want_pitch: float = clampf(atan2(local.y, Vector2(local.x, local.z).length()), PITCH_MIN, PITCH_MAX)
	turret_yaw = turret_yaw + clampf(wrapf(want_yaw - turret_yaw, -PI, PI), -YAW_RATE * dt, YAW_RATE * dt)
	turret_pitch = turret_pitch + clampf(want_pitch - turret_pitch, -PITCH_RATE * dt, PITCH_RATE * dt)


func _ray(a: Vector3, b: Vector3) -> Dictionary:
	var q := PhysicsRayQueryParameters3D.create(a, b, 1 | 4 | 8 | 32 | VehFix.shot_mask(), [rover.get_rid()])   # V58 VEHFIX
	return get_world_3d().direct_space_state.intersect_ray(q)


func _fire() -> void:
	if not variant.is_empty():   # V58 REQVAR: the variant's own gun
		_fire_variant()
		return
	var xf: Transform3D = muzzle.global_transform
	var fwd: Vector3 = -xf.basis.z.normalized()
	# a small cone of spread; the round is a ray (a chaingun's rounds are fast)
	var side: Vector3 = xf.basis.x.normalized()
	var up: Vector3 = xf.basis.y.normalized()
	var spread: float = 0.012 + 0.02 * heat
	fwd = (fwd + side * rng.randf_range(-spread, spread) + up * rng.randf_range(-spread, spread)).normalized()
	var end: Vector3 = xf.origin + fwd * RANGE
	var h := _ray(xf.origin, end)
	shots_fired += 1
	kick = 1.0
	heat += 0.011
	if heat >= 1.0:
		overheated = true
	var fb = game.rifle.feedback if game.rifle != null else null
	if not h.is_empty():
		hits += 1
		end = h.position
		var col = h.collider
		if col != null and col.has_method("hit"):
			col.hit()
		elif col != null and col.has_meta("m02_soldier") and game.soldiers != null:
			game.soldiers.player_hit(col, h.position)
		elif VehDmg.player_round(game, col, VehDmg.gun_raw("rover_chaingun"), "Warthog"):   # V58 VEHDMG
			pass
		if fb != null:
			fb.impact(h.position, h.normal, "target" if (col != null and col.has_method("hit")) else str(col.get_meta("surface", "metal")) if col != null else "metal")
	if fb != null and shots_fired % 2 == 0:
		fb.tracer(xf.origin, end)
	if game.fx != null:
		game.fx.muzzle(xf, "rifle", muzzle)
	_play_shot(xf.origin)


## V58 REQVAR: a Gauss round (kind "gauss": one heavy hitscan round, `soldier_hits` rifle hits on a soldier it meets, `vehicle_raw` on a vehicle) or a rocket (kind "rocket": a ray to
## the first thing met, then a burst there: every body inside `radius` is hurt, falling off to nothing at the edge). Every number is data (G-REQVAR-n guesses).
func _fire_variant() -> void:
	var xf: Transform3D = muzzle.global_transform
	var fwd: Vector3 = -xf.basis.z.normalized()
	var side: Vector3 = xf.basis.x.normalized()
	var up: Vector3 = xf.basis.y.normalized()
	var spread: float = float(weapon.get("spread", 0.004))
	fwd = (fwd + side * rng.randf_range(-spread, spread) + up * rng.randf_range(-spread, spread)).normalized()
	var rng_m: float = float(weapon.get("range", RANGE))
	var end: Vector3 = xf.origin + fwd * rng_m
	var h := _ray(xf.origin, end)
	shots_fired += 1
	kick = 1.0
	last_hit = str(h.collider) if not h.is_empty() else "nothing"
	var fb = game.rifle.feedback if game.rifle != null else null
	var kind := String(weapon.get("kind", "gauss"))
	if not h.is_empty():
		hits += 1
		end = h.position
		var col = h.collider
		if kind == "rocket":
			_burst(h.position, h.normal, col)
		else:
			if col != null and col.has_method("hit"):
				col.hit()
			elif col != null and col.has_meta("m02_soldier") and game.soldiers != null:
				for k in int(weapon.get("soldier_hits", 1)):
					game.soldiers.player_hit(col, h.position)
			elif VehDmg.player_round(game, col, float(weapon.get("vehicle_raw", 60.0)), String(rover.display_name)):
				pass
			if fb != null:
				fb.impact(h.position, h.normal, "target" if (col != null and col.has_method("hit")) else str(col.get_meta("surface", "metal")) if col != null else "metal")
	if game.soldiers != null and game.soldiers.has_method("player_shot"):
		game.soldiers.player_shot(xf.origin, end, h)   # V58 FIXGUNS (player_noise_v58): the soldiers hear it, as for the chaingun's path
	if fb != null:
		fb.tracer(xf.origin, end)
	if game.fx != null:
		game.fx.muzzle(xf, "rifle", muzzle)
	_play_shot(xf.origin)


## V58 REQVAR: the rocket's burst (and its drawn flash).
func _burst(at: Vector3, normal: Vector3, direct: Object) -> void:
	bursts += 1
	last_burst = at
	var radius: float = float(weapon.get("radius", 5.0))
	var dmg: float = float(weapon.get("damage", 120.0))
	var fb = game.rifle.feedback if game.rifle != null else null
	if fb != null:
		fb.impact(at, normal, "target" if (direct != null and direct.has_method("hit")) else str(direct.get_meta("surface", "metal")) if direct != null else "metal")
	if game.fx != null:
		game.fx.impact(at, normal, false, true)
	var q := PhysicsShapeQueryParameters3D.new()
	var ball := SphereShape3D.new()
	ball.radius = radius
	q.shape = ball
	q.transform = Transform3D(Basis.IDENTITY, at)
	q.collision_mask = 1 | 4 | 8 | 32
	q.collide_with_areas = false
	var seen := {}
	var inner: float = radius * float(weapon.get("inner", 0.45))
	for r in get_world_3d().direct_space_state.intersect_shape(q, 64):
		var col = r.collider
		if col == null or col == rover:
			continue
		var key: int = (col.get_meta("m02_soldier").get_instance_id() if col.has_meta("m02_soldier") else col.get_instance_id())
		if seen.has(key):
			continue
		seen[key] = true
		var near: bool = (col as Node3D).global_position.distance_to(at) <= inner
		if VehDmg.is_vehicle(col):
			VehDmg.shell_hit(game, col, at, radius, dmg, col == direct, {"team": "unsc", "id": -1000, "label": String(rover.display_name)})
			splash_victims += 1
		elif col.has_method("hit"):
			for k in (3 if near else 1):
				col.hit()
			splash_victims += 1
		elif col.has_meta("m02_soldier") and game.soldiers != null:
			for k in (int(weapon.get("soldier_hits", 3)) if near else 1):
				game.soldiers.player_hit(col, at)
			splash_victims += 1
	_blast_visual(at, radius)


func _blast_visual(at: Vector3, radius: float) -> void:
	var m := StandardMaterial3D.new()
	var col := Color(String(weapon.get("color", "ffb35a")))
	m.albedo_color = Color(col.r, col.g, col.b, 0.5)
	m.emission_enabled = true
	m.emission = col
	m.emission_energy_multiplier = 3.0
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	WfxImpact.soften(m, radius)   # V64 WFX (impact3d_v64): soft where it meets the ground or a hull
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
	var life := float(weapon.get("blast_s", 0.45))
	blasts_v58.append({"node": mi, "left": life, "total": life, "radius": radius})


func _blast_tick(dt: float) -> void:
	for i in range(blasts_v58.size() - 1, -1, -1):
		var b: Dictionary = blasts_v58[i]
		b.left = float(b.left) - dt
		if float(b.left) <= 0.0:
			(b.node as Node).queue_free()
			blasts_v58.remove_at(i)
			continue
		var k: float = 1.0 - float(b.left) / float(b.total)
		(b.node as Node3D).scale = Vector3.ONE * (float(b.radius) * (0.25 + 0.75 * sqrt(k)))
		var mat := (b.node as MeshInstance3D).material_override as StandardMaterial3D
		mat.albedo_color.a = 0.5 * (1.0 - k)


func _play_shot(where: Vector3) -> void:
	sound_plays += 1
	if voices.is_empty():
		return
	var path := String(weapon.get("sound", V58.value("animveh", "chaingun_sound", "res://assets/audio/snd04/snd04_unsc_autocannon_C.wav"))) if not variant.is_empty() else String(V58.value("animveh", "chaingun_sound", "res://assets/audio/snd04/snd04_unsc_autocannon_C.wav"))
	var st = load(path)
	if st == null:
		return
	var v: AudioStreamPlayer3D = WfxVoices.pick(voices, voice_i, WfxVoices.make.bind(self, true, 10.0, 220.0))   # V64 WFX (sndtail_v64; off = the ring)
	voice_i += 1
	v.global_position = where
	v.stream = st
	v.pitch_scale = 0.95 + float(voice_i % 4) * 0.03
	v.volume_db = -7.0
	v.play()
	WfxVoices.started(v, st)   # V64 WFX


# ---- the suspension (render side) -----------------------------------------------------------------------------------------------------------------------

func _process(_dt: float) -> void:
	_blast_tick(_dt)   # V58 REQVAR
	for s in shocks:
		var w: Node3D = s.wheel
		var top: Vector3 = s.top
		var bottom: Vector3 = Vector3(w.position.x * 0.93, w.position.y + 0.12, w.position.z)
		var mi: MeshInstance3D = s.mesh
		var d: Vector3 = bottom - top
		var len: float = d.length()
		if len < 0.05:
			continue
		(mi.mesh as CylinderMesh).height = len
		var y := d / len
		var x := y.cross(Vector3.FORWARD if absf(y.dot(Vector3.FORWARD)) < 0.95 else Vector3.RIGHT).normalized()
		var z := x.cross(y).normalized()
		mi.transform = Transform3D(Basis(x, y, z), (top + bottom) * 0.5)


## The wheel node's height in the rover's frame (the physics moves it with the suspension): a gauge reads its range over a drive.
func wheel_y(i: int) -> float:
	return (rover.wheels[i] as VehicleWheel3D).position.y
