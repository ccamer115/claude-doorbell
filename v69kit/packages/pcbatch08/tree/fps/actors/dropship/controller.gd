extends CharacterBody3D
const Recovery = preload("res://fps/systems/recovery.gd")
const FCTL67 := preload("res://fps/v67/flightctl/flightctl.gd")   # V67 FLIGHTCTL (bombardlag_v67, cached)
const V58 := preload("res://fps/v58/loader.gd")   # V58 CRAFT: nostuck_v58, exit_always_v58, sabre_title_v58 and the crash numbers (data/v58/craft.json)
const LookV60 := preload("res://fps/v60/look/loader.gd")   # V60 LOOK (banshee_nolegs_v60): the Banshees have no landing legs
const Look2 := preload("res://fps/v61/look2/loader.gd")   # V61 LOOK2 (bansheesit_v61): a Banshee sits on the floor, hovers up when boarded
const CraftAnimV58 := preload("res://fps/v58/craft_anim_v58.gd")   # V58 ANIMVEH: landing gear and canopy animation (a node child; null when both switches are off)
const SliceFlight = preload("res://sim/merge021/slice_flight_v571.gd")   # V57_1 C1 (minspeed_v571, turntrade_v571): the floor and the turn trade; both off = V57
const AirDmgV66 := preload("res://fps/v66/crash/airdmg.gd")   # V66 CRASH (airdmg_v66): the craft hit-point pool, disabled state
const CrashDSV66 := preload("res://fps/v66/crash/deadstick.gd")   # V66 CRASH (crashctl_v66): a disabled craft flies dead stick
const EngV66 := preload("res://fps/v66/enginedmg/engines.gd")   # V66 ENGDMG (enginedmg_v66): engine and cockpit hitboxes, per-engine thrust, the repair
const BFFlightV66 := preload("res://fps/v66/bfflight/flight.gd")   # V66 BFFLIGHT (lane 3, J-20261128-92): Battlefield flight controls and the 29 Nov speeds
var tuning: Dictionary
var craft_anim: Node   # V58 ANIMVEH
var sit_drop := 0.0   # V61 LOOK2 (bansheesit_v61): how far the model, hull and seat are lowered so the belly rests on the floor (0 = V60)
var boarded_prev := false   # V61 LOOK2: the pilot was in the seat last tick (the edge that lifts a parked Banshee)
var hover_auto := false   # V61 LOOK2: the takeoff in progress is the boarding hover (a Space press during it is swallowed: it must not turn the hover into a landing)
var gear_parts: Array = []   # V58 ANIMVEH: [pad, strut, point, strut height] for every landing leg add_landing_supports builds
var kind := "DROPSHIP"
var display_name := "Dropship / pilot"
var occupied := false
var inspection_frozen := false
var paused := true
var landed := true
var board_anchor := Vector3(-5.7,0,7)
var exit_candidates := [Vector3(-5.7,0,7),Vector3(5.7,0,7),Vector3(-5.7,0,9.5),Vector3(5.7,0,9.5)]
var parts: Array[CollisionShape3D] = []
var gear := [Vector3(-3.2,0.2,6.5),Vector3(3.2,0.2,6.5),Vector3(-1.7,0.2,-8),Vector3(1.7,0.2,-8)]
var model: Node3D
var spawn_pose: Transform3D
var yaw_pending := 0.0
var pitch_pending := 0.0
var look_yaw := 0.0
var look_pitch := 0.0
var yaw_velocity := 0.0
var pitch_velocity := 0.0
var contact_count := 0
var load_value := 0.0
var impact := 0.0
var rotation_blocked := false
var seat_anchor: Marker3D
var actor_id := "pelican"
var boost_active := false
var boost_charge := 1.0
var boost_ready := true
var gear_tops: Array[float] = []
var in_space := false
var flight_state := "parked"
var flight_message := "Space · take off"
var throttle := 0.0
var plane_speed := 0.0
var roll_velocity := 0.0
var space_was_held := false
var was_plane_mode := false
var takeoff_height := 0.0
var landing_throttle := 0.0
var landing_reason := ""
# V58 CRAFT (nostuck_v58, G4): hit rule, crawl, hull
var hull_hp := 100.0
var crash_state := ""   # "" or "crawl": after any hit a craft can always crawl free at low thrust, roll and steer
var crash_free_t := 0.0
var crash_cd := 0.0
var stuck_t := 0.0
var real_speed := 0.0   # how fast the hull really moved last tick (m/s): a blocked hull keeps a stale velocity (the compound-hull comment in tick_hover), so stuck tests read this
var crash_closing := 0.0   # the closing speed of the last hit (m/s)
var crashes := 0
var blowups := 0
var crew_v58 = null   # V58 SQUAD (squad_seats_v58): the crew manager while squad Marines ride its passenger seats (fps/v58/crew_v58.gd; null = nobody but the pilot)
var drift_v58 := false   # V58 VEHCREW (exit_drift_v58): the pilot left it at speed in the hangar (fps/v58/seat_v58.gd drift_tick)
var dropmode_v65 = null   # V65 DROPMODE (dropmode_v65): the HOVER / FLIGHT mode state (fps/v65/dropmode/dropmode.gd); null = V64
var bf66: Dictionary = {}   # V66 BFFLIGHT (lane 3): the Battlefield scheme's per-craft state (fps/v66/bfflight/flight.gd; {} until a hook runs)
var bay_scale := 1.0   # V57_1 C1 (minspeed_v571): 0.2 when the host knows this craft is inside a hangar's landing region (the fighter floor drops to 0.2 x, never above 10 m/s); 1.0 elsewhere

func add_part(p: Vector3, size: Vector3) -> void:
	var c := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = size
	c.shape = box
	c.position = p
	add_child(c)
	parts.append(c)

func setup(t: Dictionary) -> void:
	t = load("res://fps/v66/ffx02/bind.gd").row_over(t)   # FFX02 (ffx02_drawbridge_r4b_v66 / ffx02_trebuchet_t1_v66): the swapped model row; same row when off
	tuning = t
	actor_id = t.get("id","pelican")
	display_name = t.get("displayName","Pelican / pilot")
	display_name = Look2.prompt_name(actor_id,display_name)   # V61 LOOK2 (bansheesit_v61): no "(candidate)" in the prompt
	board_anchor = Vector3(t.boardAnchor[0],t.boardAnchor[1],t.boardAnchor[2])
	load("res://fps/v66/c1/sabreentry.gd").apply(self)   # CLAUDE1 #39 (sabreentry_v66)
	exit_candidates.clear()
	for p in t.exitCandidates:
		exit_candidates.append(Vector3(p[0],p[1],p[2]))
	seat_anchor = Marker3D.new()
	seat_anchor.name = "PilotSeat"
	seat_anchor.position = Vector3(t.seat[0],t.seat[1],t.seat[2])
	add_child(seat_anchor)
	collision_layer = 4
	# Infantry already collides with vehicles. The same possessed capsule must
	# never push the aircraft during an atomic seat/exit transform transaction.
	collision_mask = 1|4|512   # V61 SHIP-A: + 512, r7's walk-only fills (step ramps, slot plates)
	motion_mode = CharacterBody3D.MOTION_MODE_FLOATING
	if t.has("collisionData"):
		setup_imported(t)
	else:
		setup_pelican_collision()
	model = load(t.get("model","res://fps/assets/models/dropship.glb")).instantiate()
	load("res://fps/v59/banshee/loader.gd").paint_fill(model, t)   # spbpaint_v66: an unpainted candidate model gets its labelled stand-in paint (off = as Astra made it)
	load("res://fps/v65/lod/meshlod.gd").apply(model, "dropship_ctl")   # V65 LOD (meshlod_v65): the one visibility-range helper
	add_child(model)
	if sit_drop>0.0:   # V61 LOOK2 (bansheesit_v61): the model and the seat go down with the hull (the hull points went down in setup_imported)
		model.position.y -= sit_drop
		seat_anchor.position.y -= sit_drop
	if t.has("collisionData"):
		add_landing_supports()
	position = Vector3(t.spawn[0],t.spawn[1],t.spawn[2])
	rotation.y = t.yaw
	spawn_pose = transform
	look_yaw = rotation.y
	look_pitch = rotation.x
	reset_physics_interpolation()
	if (CraftAnimV58.gear_on() or CraftAnimV58.canopy_on()) and not load("res://fps/v66/craftw1/loader.gd").is_pkg(actor_id) and not bool(tuning.get("pelican77_v66", false)) and not bool(tuning.get("lance_air01_v66", false)):   # V58 ANIMVEH   # V66 CRAFTW1: a package craft has its own gear and canopy in the model (Rule 15: nothing stuck on)
		craft_anim = CraftAnimV58.new()
		add_child(craft_anim)
		craft_anim.setup(self)
	dropmode_v65 = load("res://fps/v65/dropmode/dropmode.gd").attach(self)   # V65 DROPMODE: null with the switch off or for a fighter
	load("res://fps/v66/craftw1/loader.gd").attach(self)   # V66 CRAFTW1 (craftw1_v66): the walk floor, ramp and aboard watch of a package craft; nothing otherwise
	EngV66.attach(self)   # V66 ENGDMG (enginedmg_v66): the engine and cockpit boxes and their state; nothing with the switch off or no engine row
	load("res://fps/v66/bfflight/walkin.gd").attach(self)   # V66 BFFLIGHT (bfwalkin_v66, #37): the D77 Pelican's troop bay walk floor, ramp and aboard watch (the Vulture's rule); nothing otherwise
	load("res://fps/v66/bfflight/doorseat.gd").register()   # V66 BFFLIGHT (bfdoorseat_v66, G-36-PLAYER-DOORSEAT): E at a Falcon troop door offers its door gun / passenger seat; nothing when off
	load("res://fps/v66/vehsweep/clips.gd").attach(self)   # V66 VEHSWEEP (vehsweep_clips_v66): the package clips nothing played (rotors, nacelles, the Lich ramp and lift, canopies)
	load("res://fps/v66/lance/bind.gd").attach(self)   # V66 LANCE (lance_air01_v66): hit zones, the entry tread, the gear / canopy / control-surface clips; nothing otherwise
	load("res://fps/v66/ffx02/bind.gd").attach(self)   # FFX02: the approved engine FX on their FX_THRUST sockets under their pivots; nothing when off
	load("res://fps/v68/trbscreens/trbscreens.gd").attach(self)   # V68 TRBSCREENS (rides the Trebuchet E2 switch set): the E2 cockpit displays, fed from the game; nothing when off
	BFFlightV66.apply_speeds(self)   # V66 BFFLIGHT (bfspeed_v66, #16): the 29 Nov air table, after DROPMODE (it writes FLIGHT's profile too); vehsweep_speed overlays the rows at load, before setup, so this wins

func setup_pelican_collision() -> void:
	add_part(Vector3(0,3.85,-1.4),Vector3(6.9,5.0,26.0))
	add_part(Vector3(0,3.7,-13.1),Vector3(4.1,2.8,5.4))
	add_part(Vector3(0,3.85,0.5),Vector3(26.0,2.2,10.0))
	for side in [-1,1]:
		add_part(Vector3(side*9.5,4.45,0.1),Vector3(3.3,3.7,9.0))
		add_part(Vector3(side*4.35,5.3,11),Vector3(2.3,3.8,9.7))
	for p in gear:
		add_part(p,Vector3(1.3,0.4,2))

func setup_imported(t: Dictionary) -> void:
	var collision: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(t.collisionData))
	gear.clear()
	for point in collision.gear:
		gear.append(Vector3(point[0],point[1],point[2]))
	for top in collision.get("gearTops",[1.3,1.3,1.3,1.3]):
		gear_tops.append(float(top))
	sit_drop = Look2.sit_drop_m(actor_id,collision)   # V61 LOOK2 (bansheesit_v61): 0 unless a Banshee with the switch on
	for points in collision.parts:
		var shape := ConvexPolygonShape3D.new()
		var vertices := PackedVector3Array()
		for point in points:
			vertices.append(Vector3(point[0],point[1]-sit_drop,point[2]))
		shape.points = vertices
		var c := CollisionShape3D.new()
		c.shape = shape
		add_child(c)
		parts.append(c)
	load("res://fps/v66/craftw1/loader.gd").tag_parts(self,collision)   # V66 CRAFTW1 (craftw1_v66): each hitbox piece carries its hit zone; nothing when OFF
	for p in gear:
		add_part(p,Vector3(1.3,0.4,2))

func add_landing_supports() -> void:
	if LookV60.no_legs(actor_id) or load("res://fps/v66/craftw1/loader.gd").is_pkg(actor_id) or bool(tuning.get("pelican77_v66", false)) or bool(tuning.get("lance_air01_v66", false)):   # V66 CRASH (pelican77_v66): the D77 Pelican has its own legs in the model   # V66 CRAFTW1: a package craft has its own legs in the model   # V60 LOOK (banshee_nolegs_v60, R-V60-6): no pad and strut boxes, no strut collision; the four invisible support points stay (gear), so it parks and flies as before
		return
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color("5c686d")
	mat.metallic = 0.45
	for i in range(gear.size()):
		var p: Vector3 = gear[i]
		var pad := MeshInstance3D.new()
		var box := BoxMesh.new()
		box.size = Vector3(1.3,0.3,2)
		pad.mesh = box
		pad.material_override = mat
		add_child(pad)
		pad.position = p
		var strut := MeshInstance3D.new()
		var post := BoxMesh.new()
		var height := maxf(0.6,gear_tops[i]-0.2)
		post.size = Vector3(0.22,height,0.28)
		strut.mesh = post
		strut.material_override = mat
		add_child(strut)
		strut.position = p+Vector3.UP*height/2
		add_part(strut.position,post.size)
		gear_parts.append([pad,strut,p,height])   # V58 ANIMVEH

func stop() -> void:
	boost_active = false
	throttle = 0
	plane_speed = 0
	roll_velocity = 0
	space_was_held = false
	crash_state = ""   # V58 CRAFT
	stuck_t = 0.0
	flight_state = "parked" if support_count()==4 else "flight"
	flight_message = "Space · take off" if flight_state=="parked" else "Throttle stopped · W to accelerate"
	velocity = Vector3.ZERO
	yaw_pending = 0
	pitch_pending = 0
	load_value = 0
	yaw_velocity = 0
	pitch_velocity = 0
	look_yaw = rotation.y
	look_pitch = rotation.x
	boost_active = false

func set_paused(value: bool) -> void:
	paused = value
	if value:
		boost_active = false
	yaw_pending = 0
	pitch_pending = 0
	if value:
		space_was_held = false

func support_count() -> int:
	var result := 0
	var space := get_world_3d().direct_space_state
	for p in gear:
		var a := to_global(p)
		var hit := Recovery.ray(space,a+Vector3.UP*0.15,a-Vector3.UP*load("res://fps/v66/bfflight/land.gd").reach(self),1|4,load("res://fps/v66/pelmode/pelmode.gd").gear_ex(self))   # V66 PELMODE (gearself_v66, #91 pkg_4): own bodies are not ground   # V66 BFFLIGHT (bfland_terrain_v66): the gear ray reaches the lowest foot's ground (0.48 off)
		if not hit.is_empty() and hit.normal.y>0.9:
			result += 1
	return result

func can_exit() -> bool:
	return (not plane_mode() or flight_state=="parked") and landed and velocity.length()<0.6 and support_count()==4 and global_basis.y.dot(Vector3.UP)>0.995

# V58 CRAFT (exit_always_v58, R-P572-1): a craft that is stopped (or crawling) can always be climbed out of. can_exit() stays the strict rule for BOARDING.
func can_bail() -> bool:
	if not occupied or flight_state=="takeoff" or flight_state=="landing":
		return false
	if AirDmgV66.disabled(self):   # V66 CRASH (Costa Q5 A): no ejection; from an open craft anyone may jump out under 4 m and 8 m/s
		var s66: Dictionary = AirDmgV66.st(self)
		return bool(AirDmgV66.row(self).get("open",false)) and float(s66.get("ds_agl",INF))<4.0 and velocity.length()<8.0
	return minf(velocity.length(),real_speed)<float(V58.value("craft","bail_speed_mps",1.5))

# What to do, in words, when E cannot take the pilot out (the HUD prompt and the refusal both say it).
func exit_instruction() -> String:
	if flight_state=="landing":
		return "Landing in progress · E when the craft touches down"
	if landing_reason!="" and flight_state=="flight":
		return "Landing refused (%s) · fly clear and press Space again, or stop and press E"%landing_reason
	if flight_state in ["flight","takeoff"]:
		return "In flight · Space to land, or brake to a stop, then E"
	if load("res://fps/v66/bfflight/loader.gd").flag("bfnoq_v66"):   # V66 BFFLIGHT (#8): there is no Q brake any more
		return "Stop first · ease off with S, then hold E"
	return "Stop first · Q to brake, then E"

func hud_title() -> String:
	if not V58.flag("sabre_title_v58"):
		return kind
	if load("res://fps/v66/craftw1/loader.gd").new_ids().has(actor_id):   # V66 CRAFTW1: the role from the package row
		return load("res://fps/v66/craftw1/loader.gd").hud_title(actor_id)
	if actor_id=="longsword":
		return "BOMBER"
	if actor_id in ["seraph","sabre"] or load("res://fps/v59/banshee/loader.gd").is_banshee(actor_id):   # V59 BANSHEE1
		return "FIGHTER"
	return kind

# A hull that overlaps something (a landing refused as obstructed, a hit that left it inside a wall) is pushed back out along the contact normals so the crawl can move it.
func v58_depenetrate() -> void:
	if BL2V67.depenetrate(self):   # V67 BOMBARDLAG2 (bombardlag2_v67): the stand-in boxes are pushed out, not the full hull motion test (32-49 ms a tick in CRAWL)
		return
	var params := PhysicsTestMotionParameters3D.new()
	params.from = global_transform
	params.motion = Vector3.ZERO
	params.margin = 0.04
	params.recovery_as_collision = true
	params.max_collisions = 6
	var res := PhysicsTestMotionResult3D.new()
	if PhysicsServer3D.body_test_motion(get_rid(),params,res):
		var push := Vector3.ZERO
		for i in range(res.get_collision_count()):
			push += res.get_collision_normal(i)*(res.get_collision_depth(i)+0.03)
		if push.is_finite() and push.length()>0.001:
			global_position += push.limit_length(0.6)

func blow_up(closing: float) -> void:
	blowups += 1
	if AirDmgV66.on():   # V66 CRASH (airdmg_v66): a fatal collision destroys the craft (people aboard, the blast, a wreck) instead of the hangar teleport
		AirDmgV66.destroy(get_parent(), self, "collision", {"label": "Collision at %.0f m/s" % closing})
		return
	hull_hp = float(V58.value("craft","hull_hp",100.0))
	crash_state = ""
	stuck_t = 0.0
	var g := get_parent()
	if g != null and g.get("fx") != null:
		g.fx.impact(global_position,Vector3.UP,true)
		g.fx.impact(global_position+global_basis.z*3.0,Vector3.UP,true)
	if g != null and g.get("possession") != null and occupied and g.possession.seat==self:
		if not g.reset_player("demo"):
			g.possession.release()
		g.possession.message = "Craft destroyed (hit at %.0f m/s) · returned to hangar"%closing
	elif g != null and g.get("possession") != null:
		g.possession.message = "Craft destroyed (hit at %.0f m/s)"%closing
	if g != null and g.get("player") != null:
		if not safe_reset(g.player):
			stop()
	else:
		stop()

# G4: a hit under crawl_below_mps closing speed leaves the craft crawling (up to crawl_frac of top speed); over blowup_above_mps it blows up; in between it takes hull damage.
func v58_crash_tick(dt: float, closing: float, touching: int, wanted: float) -> void:
	crash_cd = maxf(0.0,crash_cd-dt)
	var scrape := float(V58.value("craft","scrape_min_mps",3.0))
	var below := float(V58.value("craft","crawl_below_mps",40.0))
	var above := float(V58.value("craft","blowup_above_mps",120.0))
	var hp_max := float(V58.value("craft","hull_hp",100.0))
	if closing>=scrape and crash_cd<=0.0:
		crash_cd = 0.5
		crashes += 1
		crash_closing = closing
		if closing>=above:
			blow_up(closing)
			return
		if closing>=below:
			hull_hp -= hp_max*(closing-below)/maxf(above-below,0.001)
			if AirDmgV66.on():   # V66 CRASH (airdmg_v66): the same share of the one hull pool (a hard hit can disable the craft)
				AirDmgV66.damage(get_parent(), self, float(AirDmgV66.st(self).max)*(closing-below)/maxf(above-below,0.001), "collision", {"label": "Collision"})
				if not AirDmgV66.state(self) in ["ok"]:
					return
			if hull_hp<=0.0:
				blow_up(closing)
				return
		crash_state = "crawl"
		crash_free_t = 0.0
		flight_message = "HIT at %.0f m/s · hull %.0f%% · CRAWL: W/S slow ahead/astern · A/D roll · Z/C yaw · E to climb out when stopped"%[closing,hull_hp/hp_max*100.0]
	# stuck without a hit: the hull cannot turn, or the throttle is up and the craft does not move
	if occupied and flight_state=="flight" and crash_state=="" and (rotation_blocked or (wanted>2.0 and real_speed<0.5)):
		stuck_t += dt
		if stuck_t>=float(V58.value("craft","stuck_s",0.5)):
			crash_state = "crawl"
			crash_free_t = 0.0
			flight_message = "STUCK · CRAWL: W/S slow ahead/astern · A/D roll · Z/C yaw · E to climb out when stopped"
	elif crash_state=="":
		stuck_t = 0.0
	if crash_state=="crawl":
		if touching>0 or rotation_blocked:
			crash_free_t = 0.0
		else:
			crash_free_t += dt
			if crash_free_t>=float(V58.value("craft","free_s",1.2)) and pose_clear(global_transform):
				crash_state = ""
				stuck_t = 0.0
				throttle = maxf(throttle,0.4)
				flight_message = "CLEAR · FLIGHT · W/S throttle · A/D roll"

func pose_clear(pose: Transform3D, mask: int = 1|2|4, exclusions: Array[RID] = []) -> bool:
	if cp66_flying() or vg66_hp_air():   # V66 CRAFTPROXY (craftproxy_v66): in flight, open air needs no test and near the ground 4 boxes stand in for the 30 pieces   # VULGHOST (hoverproxy_v66): and in HOVER off the ground
		return cp66_pose_clear(pose, mask, exclusions)
	var space := get_world_3d().direct_space_state
	exclusions.append(get_rid())
	for c in parts:
		var shape: Shape3D = c.shape
		if c.shape is BoxShape3D and c.position.y<0.4:
			# Permit supported deck contact while checking the remainder of each foot.
			shape = c.shape.duplicate()
			shape.size.y -= 0.12
		if not Recovery.clear_shape(space,shape,pose*c.transform,mask,exclusions):
			return false
	return true

func request_yaw(amount: float) -> void:
	if load("res://fps/v66/bfflight/doorseat.gd").look(self,amount,0.0):   # V66 BFFLIGHT (bfdoorcam_v66, v11): in a troop seat the mouse turns the gunner's view, not the craft
		return
	if not AirDmgV66.disabled(self) and BFFlightV66.mouse(self,amount,0.0):   # V66 BFFLIGHT (#6): the mouse's sideways count is roll, never yaw (a disabled craft keeps its dead-stick input)
		return
	if plane_mode() or AirDmgV66.disabled(self):   # V66 CRASH: a disabled craft takes the mouse as stick input in every mode
		yaw_pending = clampf(yaw_pending+amount,-0.8,0.8)
		return
	look_yaw += clampf(amount,-0.25,0.25)
	var lead_j97: float = load("res://fps/v66/l2feel/pelcrab.gd").max_lead(self,1.05)   # J-97 #33 (pelcrab_v66): the view may lead the hull 10 deg, not 60 (it flew crabbed)
	look_yaw = rotation.y+clampf(angle_difference(rotation.y,look_yaw),-lead_j97,lead_j97)

func request_pitch(amount: float) -> void:
	if load("res://fps/v66/bfflight/doorseat.gd").look(self,0.0,amount):   # V66 BFFLIGHT (bfdoorcam_v66, v11): in a troop seat the mouse turns the gunner's view, not the craft
		return
	if not AirDmgV66.disabled(self) and BFFlightV66.mouse(self,0.0,amount):   # V66 BFFLIGHT (#6): pitch demand in every mode, no look bearing, no cap
		return
	if plane_mode() or AirDmgV66.disabled(self):   # V66 CRASH
		pitch_pending = clampf(pitch_pending+amount,-0.8,0.8)
		return
	look_pitch = clampf(look_pitch+clampf(amount,-0.25,0.25),-0.65,0.65)

func pitch_safe(angle: float) -> bool:
	var target_pitch := clampf(rotation.x+angle,-deg_to_rad(float(tuning.pitchLimit)),deg_to_rad(float(tuning.pitchLimit)))
	if absf(target_pitch)>absf(rotation.x)+0.00001 and support_count()>0:
		# Do not lever the hull off its gear through contact-recovery impulses.
		rotation_blocked = true
		return false
	var delta := target_pitch-rotation.x
	var steps := maxi(1,ceili(absf(delta)/deg_to_rad(0.5)))
	for i in range(steps):
		var pose := global_transform
		pose.basis = pose.basis*Basis(Vector3.RIGHT,delta/steps)
		if not pose_clear(pose) and not "--no-pitch-guard" in OS.get_cmdline_user_args():
			rotation_blocked = true
			return false
		global_transform = pose
	return true

func rotate_safe(angle: float) -> bool:
	rotation_blocked = false
	var steps := maxi(1,ceili(absf(angle)/deg_to_rad(0.75)))
	for i in range(steps):
		var pose := global_transform
		pose.basis = Basis(Vector3.UP,angle/steps)*pose.basis
		if not pose_clear(pose) and not "--no-yaw-guard" in OS.get_cmdline_user_args():
			rotation_blocked = true
			return false
		global_transform = pose
	return true

func tick(dt: float, cmd: Dictionary) -> void:
	if paused or inspection_frozen:
		return
	if load("res://fps/v66/bfflight/doorpilot.gd").active(self):   # V66 BFFLIGHT (bfdoorpilot_v66): the orbit pilot flies the craft (the door gunner commands it)
		return
	cmd = load("res://fps/v66/bfflight/doorseat.gd").cmd(self,cmd)   # V66 BFFLIGHT (bfdoorseat_v66): a player in a troop seat sends no flight keys (the cmd as it was otherwise)
	if CrashDSV66.tick(self,dt,cmd):   # V66 CRASH (crashctl_v66): DISABLED: dead stick, the jam, the flare, the touchdown (false = not disabled: V65 below)
		return
	if load("res://fps/v66/vehsweep/exit.gd").fall_tick(self,dt):   # V66 VEHSWEEP (vehsweep_exit_v66, Costa 28 Nov): the pilot jumped: the empty craft keeps its speed and falls at 9.8 m/s2
		return
	if load("res://fps/v66/l2feel/settle.gd").tick(self,dt):   # J-97 #32 (settle_v66): an empty craft powers down, falls at 9.8 m/s2 and settles on its gear at the ground's angle (it hung in the air)
		return
	load("res://fps/v66/vehsweep/edge.gd").tick(self,dt)   # V66 VEHSWEEP (vehsweep_edge_v66): the box edge turns the craft round (no stop, no pause)
	if AirDmgV66.down(self):   # V66 CRASH: crashed and sliding / waiting for the wreck: nothing flies
		return
	if dropmode_v65 != null:
		cmd = dropmode_v65.pre_tick(self,dt,cmd)   # V65 DROPMODE: the toggle key, the zone rule, levelling into HOVER, the tilt; a dropship yaws with the mouse only (Z/C yaw removed, Costa 25 Nov)
	cmd = EngV66.pre(self,dt,cmd)   # V66 ENGDMG: the repair key, the engines' thrust, the authority they leave (put back in post)
	cmd = BFFlightV66.pre(self,dt,cmd)   # V66 BFFLIGHT (bfjet_v66, #6): plane mode: A/D yaw, mouse roll and pitch
	if plane_mode():
		if not was_plane_mode:
			plane_speed = maxf(0,velocity.dot(-global_basis.z))
			plane_speed = load("res://fps/v67/s4fix/s4fix.gd").zkeep2_enter(self, velocity, load("res://fps/v67/s4fix/s4fix.gd").zkeep_speed(velocity, plane_speed))   # V68 ZKEEP2 (#103, zkeep2_v67, Claude1 21:07Z): FLIGHT starts with the real velocity (speed and direction of travel)   # V68 ZKEEP (#103, zkeep_v67): HOVER -> FLIGHT keeps the hover's whole speed (off: only the part along the nose)
			throttle = clampf(plane_speed/float(tuning.maximum),0,1)
			flight_state = "parked" if support_count()==4 else "flight"
		was_plane_mode = true
		if AirDmgV66.tail_hit(self):   # V66 CRASH (Costa Q9 A; re-check: keys and mouse alike): a tail hit halves every turn while the craft still flies
			var q0_66 := global_basis.orthonormalized().get_rotation_quaternion()
			tick_plane(dt,cmd)
			var q1_66 := global_basis.orthonormalized().get_rotation_quaternion()
			var half_66 := Transform3D(Basis(q0_66.slerp(q1_66,float(AirDmgV66.L.sub("zones","tail_turn_x",0.5)))),global_position)
			if pose_clear(half_66):
				global_transform = half_66
			EngV66.post(self,dt)   # V66 ENGDMG
			return
		tick_plane(dt,cmd)
		EngV66.post(self,dt)   # V66 ENGDMG: what the lost thrust does to the hull, the way down, fire and smoke
		return
	if was_plane_mode:
		# Restore the original weighted hover target on re-entry to the bay.
		look_yaw = rotation.y
		look_pitch = rotation.x
		yaw_velocity = 0
		pitch_velocity = 0
		roll_velocity = 0
		throttle = 0
		plane_speed = 0
		space_was_held = bool(cmd.get("rise",false))
	was_plane_mode = false
	if BFFlightV66.heli_on(self):   # V66 BFFLIGHT (bfheli_v66, #6): the seated pilot of a hover aircraft in HOVER flies the Battlefield helicopter
		BFFlightV66.heli_tick(self,dt,cmd)
		EngV66.post(self,dt)   # V66 ENGDMG (L0, Claude1 1 Dec): post on the heli path too (inert with enginedmg_v66 off)
		return
	tick_hover(dt,cmd)
	EngV66.post(self,dt)   # V66 ENGDMG: what the lost thrust does to the hull, the way down, fire and smoke

func tick_hover(dt: float, cmd: Dictionary) -> void:
	contact_count = support_count()
	var move: Vector2 = cmd.get("move",Vector2.ZERO)
	var pilot := occupied
	var braking: bool = cmd.get("brake",false)
	var boost_held: bool = cmd.get("boost",false)
	boost_active = pilot and not braking and bool(tuning.get("boostEnabled",true)) and boost_held and move.y< -0.1 and boost_charge>0 and boost_ready
	if boost_active:
		boost_charge = maxf(0,boost_charge-dt/float(tuning.get("boostDuration",4)))
		if boost_charge<=0:
			boost_ready = false
	else:
		boost_charge = minf(1,boost_charge+dt/float(tuning.get("boostRecharge",5)))
		if not boost_held and boost_charge>0.35:
			boost_ready = true
	var vertical := float(cmd.get("rise",false))-float(cmd.get("lower",false)) if pilot else 0.0
	if pilot:
		look_yaw -= float(cmd.get("yaw",0))*float(tuning.yawRate)*dt
		look_pitch = clampf(look_pitch+float(cmd.get("pitch",0))*0.7*dt,-0.65,0.65)
		if braking or (vertical<0 and position.y<10 and not in_space):
			look_pitch = 0
		elif vg66_on() and vertical<0 and not in_space and vg66_agl()<12.0:   # VULGHOST (vulfix_v66): 'low' is height above the ground under the craft, not world y (the desert's ground is 40-90 m up: the Vulture never levelled to land and settled ~30 deg nose-down on its front gear, Costa 28 Nov)
			look_pitch = 0
		var yaw_error := angle_difference(rotation.y,look_yaw)
		var wanted_yaw := clampf(yaw_error*float(load("res://fps/v66/l2feel/pelcrab.gd").gain(self,1.6)),-float(tuning.yawRate),float(tuning.yawRate))   # J-97 #33 (pelcrab_v66): the hull follows the view faster
		yaw_velocity = move_toward(yaw_velocity,wanted_yaw,float(tuning.angularAcceleration)*dt)
		if not rotate_safe(yaw_velocity*dt):
			yaw_velocity = 0
		var wanted_pitch := clampf((look_pitch-rotation.x)*1.8,-float(tuning.pitchRate),float(tuning.pitchRate))
		pitch_velocity = move_toward(pitch_velocity,wanted_pitch,float(tuning.angularAcceleration)*dt)
		if not pitch_safe(pitch_velocity*dt):
			pitch_velocity = 0
	yaw_pending = 0
	pitch_pending = 0
	# Full local flight vector: nose pitch gives W/S a genuine vertical component.
	var maximum: float = float(tuning.get("hoverBoostMaximum",20)) if boost_active else float(tuning.get("hoverMaximum",12))
	var desired := basis*Vector3(move.x*float(tuning.strafeMaximum),0,move.y*maximum) if pilot else Vector3.ZERO
	desired.y += vertical*float(tuning.vertical)
	if dropmode_v65 != null:
		desired = dropmode_v65.hover_desired(self,desired,move,boost_held,dt)   # V65 DROPMODE: pitch-to-move and the dodge
	var accel: float = float(tuning.get("hoverAcceleration",3)) if move.length()>0.1 else float(tuning.get("hoverDeceleration",3))
	if boost_active:
		accel = float(tuning.get("hoverBoostAcceleration",6))
	# Slow lateral thrust and deceleration give the heavy aircraft momentum.
	var lateral_accel: float = tuning.strafeAcceleration
	if braking:
		desired = Vector3.ZERO
		accel = float(tuning.get("hoverBrakeAcceleration",8))
		lateral_accel = accel
	elif dropmode_v65 != null:
		lateral_accel = dropmode_v65.hover_lateral(self,lateral_accel)   # V65 DROPMODE: the dodge's (or the flare's) lateral push
	var local_velocity := basis.inverse()*velocity
	var local_desired := basis.inverse()*desired
	local_velocity.x = move_toward(local_velocity.x,local_desired.x,lateral_accel*dt)
	local_velocity.z = move_toward(local_velocity.z,local_desired.z,accel*dt)
	local_velocity.y = move_toward(local_velocity.y,local_desired.y,float(tuning.verticalAcceleration)*dt)
	velocity = basis*local_velocity
	if not pilot and contact_count<4 and not in_space:
		velocity.y -= 12*dt
	var old_velocity := velocity
	if vg66_hp_air() and contact_count>=3 and velocity.length_squared()<0.0025 and desired.length_squared()<0.0025:
		cp66_src = null   # VULGHOST (hoverproxy_v66): resting on its gear with nothing asked: no slide at all (measured probe_vulfly: seated and parked, the 30-piece hull's slide against the height map put 3.4 physics ticks in each drawn frame, 18 fps)
	elif vg66_hp_air():
		cp66_make()
		cp66_proxy.collision_mask = 1|4   # in HOVER the stand-in also meets vehicles and other craft (the hull's own mask minus the walk-only fills)
		cp66_move(dt)
		cp66_proxy.collision_mask = 1   # VULGHOST (hoverproxy_v66): open air moves outright, near the ground the 4-box stand-in slides (the 30-piece hull's query near the height map cost 9 ms a tick at 2 m, measured probe_vullow)
	else:
		cp66_src = self
		move_and_slide()
	real_speed = velocity.length()   # V58 CRAFT: hover craft: the velocity is the truth (can_bail reads min(velocity, real_speed))
	# Compound convex contacts may block motion without clearing the stored
	# velocity. Remove only inward components at real contact normals.
	for i in range(vg66_ncol()):
		var normal := vg66_col(i).get_normal()
		var inward := velocity.dot(normal)
		if normal.is_finite() and normal.length_squared()>0.9 and inward<0:
			velocity -= normal*inward
	# A compound convex hull can retain a downward slide velocity at a supported
	# gear contact. Resolve only confirmed four-foot contact, never a hover-height ray.
	if velocity.y<0 and global_basis.y.dot(Vector3.UP)>0.995:
		var touching := 0
		for p in gear:
			var a := to_global(p)
			var hit := Recovery.ray(get_world_3d().direct_space_state,a,a-Vector3.UP*0.25,1|4,[get_rid()])
			if not hit.is_empty() and hit.normal.y>0.9 and absf(a.y-hit.position.y-0.2)<0.035:
				touching += 1
		if touching==4:
			velocity.y = 0
	impact = old_velocity.distance_to(velocity)
	landed = support_count()==4 and absf(velocity.y)<0.35 and Vector2(velocity.x,velocity.z).length()<0.6
	var thrust_demand := clampf((desired-old_velocity).length()/8,0,1)
	var angular_load := clampf((absf(yaw_velocity)+absf(pitch_velocity))/0.55,0,1)
	load_value = 0.10 if (landed and not load("res://fps/v67/s4fix/s4fix.gd").lift_held(vertical)) else clampf(0.32+thrust_demand*0.45+angular_load*0.18+absf(vertical)*0.12+(0.25 if boost_active else 0),0,1)   # V67S4e ENGINEHOLD (#109, enginehold_v67): lift held on the ground spools the engines steadily (off: V67S4c)
	# The model follows the physical hull. Every pitch/yaw step uses its compound envelope.
	model.rotation = Vector3.ZERO

func plane_mode() -> bool:
	if dropmode_v65 != null:
		return dropmode_v65.plane(self)   # V65 DROPMODE: HOVER runs tick_hover, FLIGHT runs tick_plane
	if load("res://fps/v66/craftw1/loader.gd").hover(actor_id):   # V66 CRAFTW1: a hover craft (Falcon, Hawk, Vulture, Lich) flies the Pelican's hover in air
		return in_space
	return actor_id!="pelican" or in_space

# Rotate the physical compound hull, including landing gear and struts. Local
# axes permit loops and inverted flight without Euler discontinuities.
func rotate_local_safe(axis: Vector3, angle: float) -> bool:
	if not is_finite(angle) or not axis.is_finite():
		return false
	if absf(angle)<0.000001:
		return true
	if axis.length_squared()<0.000000000001:
		return false
	var unit_axis := axis.normalized()
	var steps := maxi(1,ceili(absf(angle)/deg_to_rad(0.25)))
	for i in range(steps):
		var pose := global_transform
		pose.basis = (pose.basis*Basis(unit_axis,angle/steps)).orthonormalized()
		if not pose_clear(pose) and not (crash_state=="crawl" and not pose_clear(global_transform)):   # V58 CRAFT (nostuck_v58): a craft already overlapping something may still turn (it can roll and steer free)
			rotation_blocked = true
			return false
		global_transform = pose
	return true

func level_plane(dt: float) -> void:
	var forward := -global_basis.z
	var horizontal := Vector3(forward.x,0,forward.z)
	if horizontal.length_squared()<0.001:
		horizontal = Vector3(-global_basis.y.x,0,-global_basis.y.z)
	if horizontal.length_squared()<0.001:
		horizontal = Vector3.FORWARD
	var target_basis := Basis.looking_at(horizontal.normalized(),Vector3.UP)
	var current := global_basis.orthonormalized().get_rotation_quaternion().normalized()
	var target_q := target_basis.get_rotation_quaternion().normalized()
	var delta := (current.inverse()*target_q).normalized()
	var axis_vector := Vector3(delta.x,delta.y,delta.z)
	if delta.w<0:
		axis_vector = -axis_vector
	var axis_length := axis_vector.length()
	if axis_length<0.0000001:
		return
	# atan2 remains stable close to level. Extracting a tiny slerp delta's axis
	# via sqrt(1-w*w) amplified float error and produced a nonunit Basis axis.
	var angle := 2*atan2(axis_length,absf(delta.w))
	rotate_local_safe(axis_vector/axis_length,minf(angle,float(tuning.get("levelRate",0.8))*dt))

# Four separate world-support rays, followed by the complete landed hull query.
# No target is returned over empty space or a deck edge; a refused landing keeps
# the existing throttle and speed instead of parking the aircraft in space.
func landing_solution(max_distance := 60.0) -> Dictionary:
	landing_reason = ""
	var forward := -global_basis.z
	var horizontal := Vector3(forward.x,0,forward.z)
	if horizontal.length_squared()<0.01:
		landing_reason = "Level the aircraft first"
		return {}
	var flat := Basis.looking_at(horizontal.normalized(),Vector3.UP)
	var floor_y := 0.0
	var first := true
	for p in gear:
		var a: Vector3 = global_position+flat*p
		var hit := Recovery.ray(get_world_3d().direct_space_state,a+Vector3.UP,a-Vector3.UP*max_distance,1,[get_rid()])
		if hit.is_empty() or hit.normal.y<load("res://fps/v66/bfflight/land.gd").min_normal(self):   # V66 BFFLIGHT (bfland_terrain_v66): the desert's ground (0.98 off)
			landing_reason = "All four landing feet need level deck"
			return {}
		var root_y: float = hit.position.y-p.y+0.26
		if not first and absf(root_y-floor_y)>load("res://fps/v66/bfflight/land.gd").spread(self):   # V66 BFFLIGHT (bfland_terrain_v66): feet up to spread_m apart on the desert (0.15 off)
			landing_reason = "Landing feet span different deck heights"
			return {}
		floor_y = root_y if first else maxf(floor_y,root_y)
		first = false
	var pose := Transform3D(flat,Vector3(global_position.x,floor_y,global_position.z))
	if not load("res://fps/v66/bfflight/land.gd").hull_clear(self,pose):   # V66 BFFLIGHT (bfland_terrain_v66, bfland_hull): the real hull pieces, as the landing moves them (the craftproxy stand-in boxes reach the gear's lowest point everywhere)
		landing_reason = "Full landed hull is obstructed"
		return {}
	return {"pose":pose}

const FlyFeelV65 := preload("res://fps/v65/flyfeel/flyfeel.gd")   # V65 FLYFEEL (flyfeel_v65): handling profiles; the hooks below are one line each
var ff: Dictionary = {}   # V65 FLYFEEL: the profile's per-craft state ({} while V64's code flies)

func tick_plane(dt: float, cmd: Dictionary) -> void:
	if load("res://fps/v58/seat_v58.gd").drift_tick(self, dt):   # V58 VEHCREW (exit_drift_v58): left at speed in the hangar: it drifts on, slows, levels and settles
		return
	contact_count = support_count()
	rotation_blocked = false
	var move: Vector2 = cmd.get("move",Vector2.ZERO)
	var braking: bool = occupied and cmd.get("brake",false)
	var crawling: bool = crash_state=="crawl" and V58.flag("nostuck_v58")   # V58 CRAFT
	if crash_state=="crawl" and not crawling:
		crash_state = ""
	var held: bool = occupied and (bool(cmd.get("rise",false)) or bool(cmd.get("jump",false)))
	var space_edge: bool = held and not space_was_held
	space_was_held = held
	# V61 LOOK2 (bansheesit_v61, Q5): a Banshee that sat on the floor hovers up a little when the pilot gets in, then flies (the takeoff rise, a short climb).
	var hover_m := Look2.hover_up_m(actor_id)
	if hover_m>0.0 and occupied and not boarded_prev and flight_state=="parked" and contact_count==4:
		flight_state = "takeoff"
		takeoff_height = global_position.y+hover_m
		throttle = 0.0   # it hovers up and then flies at the floor speed: the pilot gives the throttle (W), the craft does not shoot off by itself
		hover_auto = true
		flight_message = "HOVER · lifting off the floor"
	boarded_prev = occupied
	if hover_auto and flight_state!="takeoff":
		hover_auto = false
	if hover_auto and space_edge and not Look2.no_swallow:
		space_edge = false
	if not global_transform.is_finite() or not velocity.is_finite() or not is_finite(plane_speed) or not is_finite(throttle):
		# The global state guard repairs the pose before the next simulation step.
		stop()
		return
	if flight_state=="parked" and contact_count<4:
		flight_state = "flight"
	if space_edge:
		if flight_state=="parked":
			flight_state = "takeoff"
			takeoff_height = global_position.y+float(tuning.get("takeoffClearance",4))
			throttle = maxf(throttle,0.35)
			flight_message = "TAKEOFF · clearing landing gear"
		elif flight_state in ["flight","takeoff"]:
			if landing_solution().is_empty():
				flight_message = "No landing support · "+landing_reason+(" · fly clear and press Space again, or stop and press E" if V58.flag("exit_always_v58") else "")
			else:
				flight_state = "landing"
				landing_throttle = throttle
				flight_message = "LANDING · braking and levelling"
		elif flight_state=="landing":
			flight_state = "flight"
			throttle = landing_throttle
			flight_message = "Landing cancelled · flight controls restored"
	if occupied and flight_state in ["flight","takeoff"]:
		throttle = clampf(throttle-move.y*float(tuning.get("throttleRate",0.55))*dt,0,1)
	var landing := {}
	if flight_state=="landing":
		landing = landing_solution()
		if landing.is_empty():
			flight_state = "flight"
			throttle = maxf(0.25,landing_throttle)
			flight_message = "Landing support lost · flight restored"
	var ff_on: bool = FlyFeelV65.gate(self,cmd,braking,crawling) if FlyFeelV65.FFL.enabled() else false   # V65 FLYFEEL: the key, then the gate (false = V64)
	if flight_state=="parked":
		throttle = 0
		plane_speed = 0
		velocity = Vector3.ZERO
		landed = contact_count==4
		boost_active = false
		load_value = 0.1
		yaw_pending = 0
		pitch_pending = 0
		return
	if braking or flight_state=="landing":
		yaw_pending = 0
		pitch_pending = 0
		level_plane(dt)
		yaw_velocity = move_toward(yaw_velocity,0,float(tuning.angularAcceleration)*dt)
		pitch_velocity = move_toward(pitch_velocity,0,float(tuning.angularAcceleration)*dt)
		roll_velocity = move_toward(roll_velocity,0,float(tuning.angularAcceleration)*dt)
	elif ff_on:   # V65 FLYFEEL
		FlyFeelV65.turn(self,dt,cmd,move)   # V65 FLYFEEL: the role-profile turn
	elif occupied and flight_state=="flight":
		var yaw_rate := float(tuning.yawRate)
		var pitch_rate := float(tuning.pitchRate)
		var roll_rate := float(tuning.get("rollRate",1.2))
		var angular_accel := float(tuning.angularAcceleration)
		var rx_v58: float = SliceFlight.radius_x()   # V58 CRAFT (turn2x_v58, R-P572-28): the turn radius 2x = yaw and pitch rates halved
		yaw_rate /= rx_v58
		pitch_rate /= rx_v58
		var turn_x := SliceFlight.player_turn_x(plane_speed,float(tuning.maximum),actor_id,true)   # V57_1 C1 (turntrade_v571): back off the throttle and the turn rate rises (1.0 with the switch off)
		yaw_rate *= turn_x
		pitch_rate *= turn_x
		angular_accel *= turn_x
		var wanted_yaw := clampf(yaw_pending*2.5-float(cmd.get("yaw",0))*yaw_rate,-yaw_rate,yaw_rate)
		var wanted_pitch := clampf(pitch_pending*2.5+float(cmd.get("pitch",0))*pitch_rate,-pitch_rate,pitch_rate)
		var wanted_roll := -move.x*roll_rate
		yaw_velocity = move_toward(yaw_velocity,wanted_yaw,angular_accel*dt)
		pitch_velocity = move_toward(pitch_velocity,wanted_pitch,angular_accel*dt)
		roll_velocity = move_toward(roll_velocity,wanted_roll,angular_accel*dt)
		if not rotate_local_safe(Vector3.UP,yaw_velocity*dt):yaw_velocity=0
		if not rotate_local_safe(Vector3.RIGHT,pitch_velocity*dt):pitch_velocity=0
		if not rotate_local_safe(Vector3.BACK,roll_velocity*dt):roll_velocity=0
		# Mouse angle demand is consumed by actual angular displacement, so a
		# long mouse movement turns farther without an invisible camera bearing.
		yaw_pending = move_toward(yaw_pending,0,absf(yaw_velocity)*dt)
		pitch_pending = move_toward(pitch_pending,0,absf(pitch_velocity)*dt)
	look_yaw = rotation.y
	look_pitch = rotation.x
	var boost_held: bool = occupied and cmd.get("boost",false)
	boost_active = occupied and flight_state=="flight" and not braking and not crawling and throttle>0.1 and bool(tuning.get("boostEnabled",true)) and boost_held and boost_charge>0 and boost_ready
	if boost_active:
		boost_charge = maxf(0,boost_charge-dt/float(tuning.get("boostDuration",4)))
		if boost_charge<=0:boost_ready=false
	else:
		boost_charge = minf(1,boost_charge+dt/float(tuning.get("boostRecharge",5)))
		if not boost_held and boost_charge>0.35:boost_ready=true
	var maximum := float(tuning.boostMaximum) if boost_active else float(tuning.maximum)
	var desired_speed := throttle*maximum if occupied else 0.0
	var accel := float(tuning.boostAcceleration) if boost_active else float(tuning.acceleration)
	if desired_speed<plane_speed:accel=float(tuning.deceleration)
	if occupied and flight_state=="flight":
		desired_speed = maxf(desired_speed,load("res://fps/v66/bfflight/jetstall.gd").floor_of(self,SliceFlight.player_floor(float(tuning.maximum),actor_id,bay_scale)))   # V57_1 C1 (minspeed_v571): nothing that flies parks (0.0 floor with the switch off)   # V66 BFFLIGHT (jetstall_v66): no floor for a jet
	if ff_on:   # V65 FLYFEEL: the profile's boost bar and speed numbers replace the block above
		var ff_sp: Vector2 = FlyFeelV65.speed(self,dt,boost_held); desired_speed = ff_sp.x; accel = ff_sp.y   # V65 FLYFEEL
		desired_speed = BFFlightV66.ff_desired(self,desired_speed)   # V66 BFFLIGHT (bfspeed_v66, #16): a FLYFEEL craft asks its profile's top; scale it to the 29 Nov table
	if braking or flight_state=="landing":
		desired_speed = load("res://fps/v66/bfflight/jetstall.gd").floor_of(self,SliceFlight.player_floor(float(tuning.maximum),actor_id,bay_scale)) if (braking and flight_state=="flight") else 0.0   # V57_1 C1: braking in flight slows to the floor, landing to zero   # V66 BFFLIGHT (jetstall_v66): no floor for a jet
		accel = float(tuning.brakeAcceleration)
	var wanted_speed := desired_speed   # V58 CRAFT: what the throttle asks, for the stuck test
	if crawling and occupied and flight_state=="flight":
		# V58 CRAFT (nostuck_v58): no floor, no throttle ladder: W is slow ahead, S slow astern, nothing is dead stop; Q stops
		desired_speed = 0.0 if braking else clampf(-move.y,-1.0,1.0)*float(V58.value("craft","crawl_frac",0.15))*float(tuning.maximum)
		accel = float(tuning.brakeAcceleration)
	if flight_state=="takeoff":
		desired_speed = 0
		velocity = Vector3.UP*minf(float(tuning.get("takeoffRise",3)),maxf(0,(takeoff_height-global_position.y)*2))
		if global_position.y>=takeoff_height-0.12:
			flight_state = "flight"
			flight_message = "FLIGHT · W/S throttle · A/D roll"
			load("res://fps/v68/nohandover/nohandover.gd").after_takeoff(self)   # V68 NOHANDOVER (banshee_nohandover_v68 / jets_nohandover_v68): a pilot's jet stays in HOVER until Z (no automatic hand-over)
	else:
		accel = BFFlightV66.shape_accel(self,accel,desired_speed,dt)   # V66 BFFLIGHT (bfspeed_v66, #18): thrust minus drag and a jerk limit: no jolt to max
		plane_speed = move_toward(plane_speed,desired_speed,accel*dt)
		# Arcade translation follows the physical nose each step. Collision can
		# remove speed; it never introduces conserved sideways momentum.
		velocity = -global_basis.z*plane_speed
		load("res://fps/v67/s4fix/s4fix.gd").zkeep2_travel(self,dt)   # V68 ZKEEP2 (zkeep2_v67): just out of HOVER the craft keeps its travel; the wings' lift bends the path onto the nose
		if ff_on:FlyFeelV65.travel(self,dt)   # V65 FLYFEEL: boost-turn bleed; the hull moves along its travel (the nose when the slide is off)
		if flight_state=="flight": load("res://fps/v66/bfflight/jetstall.gd").tick(self,dt)   # V66 BFFLIGHT (jetstall_v66): below stall speed the wings stop carrying it: it sinks, the nose drops, a dive buys speed back
		if flight_state=="landing" and plane_speed<0.3 and global_basis.y.dot(Vector3.UP)>0.995:
			var landing_pose: Transform3D = landing.pose
			var gap := global_position.y-landing_pose.origin.y
			velocity = Vector3.DOWN*minf(float(tuning.get("landingRate",3)),maxf(0,gap*2))
			if craft_anim != null and craft_anim.get("legs") != null and not (craft_anim.legs as Array).is_empty() and float(craft_anim.g) < 0.995 and gap > 0.5:
				velocity = Vector3.ZERO   # V58 FIXMISC: hold the supported descent until the legs are fully down (they stroke for gear_move_s); never touch down on stowed legs
			flight_message = "LANDING · supported descent"
	var old_velocity := velocity
	if crawling and occupied and flight_state=="flight" and not pose_clear(global_transform):
		v58_depenetrate()   # V58 CRAFT (nostuck_v58)
	var pos_before_v58 := global_position
	cp66_src = self   # V66 CRAFTPROXY: the hull's own contacts unless the proxy path below moves it
	if flight_state=="takeoff" and has_meta("desrise_v66"):   # V66 DESRISE (desert only, desrise_v66): the takeoff rise is straight up; one ray straight up looks for a roof (a hit stops it), ground the hull starts in is left behind instead of pushed out every tick (crash lane 27 Nov: 1,575 of 1,597 ms of the dip was move_and_slide here)
		var step66 := velocity*dt
		var roof66 := get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(global_position+Vector3.UP*0.5,global_position+Vector3.UP*(8.0+step66.y),1|4,[get_rid()]))   # measured 28 Nov: one test_move of the 30-piece hull against the desert height map costs 22 ms while it is near the ground; a ray costs nothing
		if not roof66.is_empty():
			velocity = Vector3.ZERO
		else:
			global_position += step66
	elif cp66_flying() or vg66_land_proxy():   # VULGHOST (landproxy_v66): + the FLIGHT-mode landing descent above land_proxy_agl_m   # V66 CRAFTPROXY (craftproxy_v66): rays above the clearance, the 4-box proxy near the ground (28 Nov: the 30-piece hull's query near the desert height map cost 22 ms a tick)
		cp66_move(dt)
	else:
		move_and_slide()
	real_speed = global_position.distance_to(pos_before_v58)/maxf(dt,0.0001)
	var closing_v58 := 0.0
	var cols66: CharacterBody3D = cp66_src if cp66_src != null else self   # V66 CRAFTPROXY: the contacts of whichever body moved this tick (none when it flew in open air)
	for i in range(cp66_count()):
		var normal := cols66.get_slide_collision(i).get_normal()
		var inward := velocity.dot(normal)
		if normal.is_finite() and normal.length_squared()>0.9:
			closing_v58 = maxf(closing_v58,-old_velocity.dot(normal))
		if normal.is_finite() and normal.length_squared()>0.9 and inward<0:velocity-=normal*inward
	if flight_state!="takeoff" and flight_state!="landing":
		plane_speed = maxf(0,velocity.dot(-global_basis.z)) if not crawling else velocity.dot(-global_basis.z)   # V58 CRAFT: a crawl may go astern
		plane_speed = load("res://fps/v67/s4fix/s4fix.gd").zkeep2_after(self, plane_speed)   # V68 ZKEEP2 (zkeep2_v67): while the path still bends onto the nose, the speed is the speed along the path
		plane_speed = load("res://fps/v66/bfflight/jetstall.gd").airspeed_after(self, plane_speed)   # V68 JETSTALL NODOUBLE (jetstall_nodouble_v68): the stall sink is not read back as airspeed   # (old comment) V68 ZKEEP2 (zkeep2_v67): while the path still bends onto the nose, the speed is the speed along the path
	if ff_on:FlyFeelV65.after_move(self)   # V65 FLYFEEL: speed along the travel
	if V58.flag("nostuck_v58") and occupied and flight_state=="flight":
		v58_crash_tick(dt,closing_v58,cp66_count(),wanted_speed)   # V66 CRAFTPROXY: the proxy's contact count when it moved
		if not occupied:
			return   # blown up
	impact = old_velocity.distance_to(velocity)
	contact_count = support_count()
	landed = contact_count==4 and velocity.length()<0.6 and global_basis.y.dot(Vector3.UP)>0.995
	if flight_state=="landing" and landed and absf(global_position.y-landing.pose.origin.y)<0.035:
		global_position.y = landing.pose.origin.y
		flight_state = "parked"
		flight_message = "PARKED · E exit · Space take off"
		velocity = Vector3.ZERO
		plane_speed = 0
		throttle = 0
	load_value = 0.1 if landed else clampf(0.3+throttle*0.4+(0.25 if boost_active else 0)+absf(roll_velocity)*0.1,0,1)
	model.rotation = Vector3.ZERO

func safe_reset(player: CharacterBody3D) -> bool:
	var exclusions: Array[RID] = []
	if not player.active:
		exclusions.append(player.get_rid())
	if not pose_clear(spawn_pose,1|2|4,exclusions):
		return false
	for p in gear:
		var a: Vector3 = spawn_pose*p
		var hit := Recovery.ray(get_world_3d().direct_space_state,a+Vector3.UP*0.15,a-Vector3.UP*0.48,1|4,[get_rid()])
		if hit.is_empty() or hit.normal.y<0.9:
			return false
	transform = spawn_pose
	reset_physics_interpolation()
	if AirDmgV66.on() and has_meta("cr66"):   # V66 CRASH (fresh-check card 1): a recovery that succeeded brings the craft back whole (state, hidden hull, pad timer)
		var m66 = load("res://fps/v66/crash/mgr.gd").get_for(get_parent(),self)
		if m66 != null:
			m66.forget(self)
		AirDmgV66.repair(self)
	stop()
	landed = true
	flight_state = "parked"
	flight_message = "PARKED · E exit · Space take off"
	was_plane_mode = plane_mode()
	boost_charge = 1
	boost_ready = true
	model.rotation = Vector3.ZERO
	return true


# ---- V66 CRAFTPROXY (craftproxy_v66, crash lane 28 Nov; for the desert lane) ---------------------------------------------------------------------------------------
# The desert lane measured the 30-piece hull's shape query near the desert height map at 22 ms a tick (move_and_slide, test_move and the safe turn alike).
# In flight: when rays down and along the travel (and the desert's own terrain height) find nothing within the hull's half size plus the step and a margin,
# the craft moves and turns outright; near something, a hidden 4-box proxy (nose, body, two wings, from the hull's collision box) does the moving and the
# turn tests instead of the 30 pieces. The 30 pieces stay for everything else (hits, zones, boarding, the landed checks). Switch: the node meta
# craftproxy_v66 (the desert node sets it, like desrise_v66), env REACH_CRAFTPROXY_V66=on|off overrides. Off = the file as it was.
var cp66_proxy: CharacterBody3D = null
var cp66_src: CharacterBody3D = null   ## the body whose slide contacts count this tick (null: none, it flew in open air)
var cp66_box := AABB()

func cp66_on() -> bool:
	var env := OS.get_environment("REACH_CRAFTPROXY_V66").to_lower()
	if env == "off":
		return false
	return env == "on" or has_meta("craftproxy_v66")

var cp66_follow := -1
## cpfollow_v66 (29 Nov, desert perf): the stand-in parked where it was last used (or where the load warm made it) costs one ~80-130 ms motion
## test on its second slide after it jumps to the flying craft (measured: only that body is slow in that tick; a fresh body, the craft's own test and
## a shape cast at the same spot cost 0.0 ms). Moving it with the craft every open-air tick removes the jump. REACH_CPFOLLOW_V66=on|off.
func cp66_follow_on() -> bool:
	if cp66_follow < 0:
		cp66_follow = 1 if OS.get_environment("REACH_CPFOLLOW_V66").to_lower() == "on" else 0
	return cp66_follow == 1

func cp66_flying() -> bool:
	return cp66_on() and flight_state == "flight" and not landed and not in_space

func cp66_count() -> int:
	return cp66_src.get_slide_collision_count() if cp66_src != null and is_instance_valid(cp66_src) else 0

func cp66_hull_box() -> AABB:
	if cp66_box.size == Vector3.ZERO:
		var first := true
		for c in parts:
			if c == null or c.shape == null:
				continue
			var ab: AABB = load("res://fps/v67/cphull/cphull.gd").aabb(c.shape)   # V67 CPHULL (cphull_v67): the box from the shape's own parameters, no debug mesh (headless crash 1 in 3 loads; off: get_debug_mesh as before)
			ab = c.transform * ab
			if first:
				cp66_box = ab
				first = false
			else:
				cp66_box = cp66_box.merge(ab)
	return cp66_box

## Open air this step: nothing within reach below or ahead (rays), and the desert's own ground (no collider far from the player) not within reach either.
func cp66_clear(step: float, xf: Transform3D = global_transform) -> bool:
	if FCTL67.lag_on():   # V67 BOMBARDLAG (bombardlag_v67): the hull box's own lowest face, not its bounding sphere (the Bombard slid its stand-in below 54 m)
		return FCTL67.open_air(self, step, xf)
	var r: float = 0.5 * cp66_hull_box().size.length()
	var reach: float = r + step + 3.0
	var space := get_world_3d().direct_space_state
	var from := xf * cp66_hull_box().get_center()
	if not space.intersect_ray(PhysicsRayQueryParameters3D.create(from, from + Vector3.DOWN * reach, 1, [get_rid()])).is_empty():   # the world layer only (the proxy's mask)
		return false
	if velocity.length_squared() > 0.01 and not space.intersect_ray(PhysicsRayQueryParameters3D.create(from, from + velocity.normalized() * reach, 1, [get_rid()])).is_empty():
		return false
	var g := get_parent()
	if g != null and g.get("desert_v66") == true and from.y - float(load("res://sim/v66/desert/terrain.gd").height_at(from.x, from.z)) < reach:
		return false
	return true

func cp66_make() -> void:
	if cp66_proxy != null and is_instance_valid(cp66_proxy):
		return
	var b := cp66_hull_box()
	var p := CharacterBody3D.new()
	p.name = "CraftProxyV66"
	p.collision_layer = 0
	p.collision_mask = 1   # the world only (ground, rocks, buildings): never the craft's own parts, its riders or other craft (first try climbed its own seat)
	p.top_level = true
	p.motion_mode = motion_mode
	p.floor_max_angle = floor_max_angle
	var sz := b.size
	var c := b.get_center()
	# nose (front quarter, 60 % wide, 70 % tall), body (40 % wide, full height, middle 70 %), two wings (outer 30 % each side, low 40 %, middle half)
	var boxes := [
		[Vector3(sz.x * 0.6, sz.y * 0.7, sz.z * 0.25), c + Vector3(0, 0, -sz.z * 0.375)],
		[Vector3(sz.x * 0.4, sz.y, sz.z * 0.7), c],
		[Vector3(sz.x * 0.3, sz.y * 0.4, sz.z * 0.5), c + Vector3(-sz.x * 0.35, -sz.y * 0.2, 0)],
		[Vector3(sz.x * 0.3, sz.y * 0.4, sz.z * 0.5), c + Vector3(sz.x * 0.35, -sz.y * 0.2, 0)]]
	for bx in boxes:
		var cs := CollisionShape3D.new()
		var sh := BoxShape3D.new()
		sh.size = bx[0]
		cs.shape = sh
		cs.position = bx[1]
		p.add_child(cs)
	add_child(p)
	p.add_collision_exception_with(self)
	add_collision_exception_with(p)
	for o in find_children("*", "CollisionObject3D", true, false):
		if o != p:
			p.add_collision_exception_with(o)
	cp66_proxy = p

func cp66_move(dt: float) -> void:
	var step := velocity * dt
	if cp66_clear(step.length()):
		if OS.get_environment("CP66_DUMP") == "1" and Engine.get_physics_frames() % 10 == 0:
			print("  cp66 open air %s step %s" % [str(global_position.snapped(Vector3.ONE * 0.1)), str(step.snapped(Vector3.ONE * 0.01))])
		global_position += step
		if cp66_follow_on() and cp66_proxy != null and is_instance_valid(cp66_proxy):   # V66 CPFOLLOW: the stand-in rides along in open air, so it never jumps from where it last was
			cp66_proxy.global_transform = global_transform
		cp66_src = null
		return
	if BL2V67.move(self, step):   # V67 BOMBARDLAG2 (bombardlag2_v67): a big hull in FLIGHT: the same 4 boxes asked directly, a small ball slid at the contact (the body motion test of 75 m boxes on the height map cost 19-47 ms a tick)
		return
	cp66_make()
	var p := cp66_proxy
	p.global_transform = global_transform
	p.velocity = velocity
	var b4 := global_position
	var st66 := Time.get_ticks_usec()
	p.move_and_slide()
	if OS.get_environment("CP66_STALL") != "":   # measurement only: a slow stand-in slide, the tiles it touched and how many ticks ago each was built
		var ms66 := (Time.get_ticks_usec() - st66) / 1000.0
		if OS.get_environment("CP66_STALL") == "all":
			print("CP66SLIDE frame %d %.2f ms at %s v %s cols %d" % [Engine.get_physics_frames(), ms66, str(global_position.snapped(Vector3.ONE)), str(velocity.snapped(Vector3.ONE)), p.get_slide_collision_count()])
		if ms66 > 8.0:
			var hits66: Array = []
			for i in p.get_slide_collision_count():
				var co = p.get_slide_collision(i).get_collider()
				if co is Node:
					hits66.append("%s(age %s)" % [(co as Node).name, str(Engine.get_physics_frames() - int((co as Node).get_meta("born_frame", -1))) if (co as Node).has_meta("born_frame") else "?"])
			var q66 := PhysicsShapeQueryParameters3D.new()
			var bx66 := BoxShape3D.new()
			bx66.size = Vector3(80, 80, 80)
			q66.shape = bx66
			q66.transform = Transform3D(Basis(), global_position)
			q66.collision_mask = p.collision_mask
			for hh in get_world_3d().direct_space_state.intersect_shape(q66, 32):
				var hc = hh.get("collider")
				if hc is Node:
					hits66.append("near:%s<%s>" % [(hc as Node).get_path(), (hc as Node).get_class()])
			print("CP66STALL mask %d layer %d" % [p.collision_mask, p.collision_layer])
			var under66 = load("res://fps/v66/desert/terrain_collide.gd").tile_of(global_position.x, global_position.z)
			print("CP66STALL frame %d %s %.1f ms at %s v %.0f tile %s first %s contacts %s" % [Engine.get_physics_frames(), name, ms66, str(global_position.snapped(Vector3.ONE)), velocity.length(), str(under66), str(not has_meta("cp66_slid")), str(hits66)])
		set_meta("cp66_slid", true)
	if OS.get_environment("CP66_DUMP") == "1" and Engine.get_physics_frames() % 10 == 0:
		print("  cp66 proxy move %s -> %s v %s cols %d box %s" % [str(b4.snapped(Vector3.ONE * 0.1)), str(p.global_position.snapped(Vector3.ONE * 0.1)), str(p.velocity.snapped(Vector3.ONE * 0.1)), p.get_slide_collision_count(), str(cp66_box)])
	global_position = p.global_position
	velocity = p.velocity
	cp66_src = p

func cp66_pose_clear(pose: Transform3D, mask: int, exclusions: Array[RID]) -> bool:
	if cp66_clear(0.0, pose):
		return true
	cp66_make()
	var space := get_world_3d().direct_space_state
	var ex := exclusions.duplicate()
	ex.append(get_rid())
	ex.append(cp66_proxy.get_rid())
	for cs in cp66_proxy.get_children():
		if cs is CollisionShape3D and not Recovery.clear_shape(space, (cs as CollisionShape3D).shape, pose * (cs as CollisionShape3D).transform, mask, ex):
			return false
	return true

# ---- VULGHOST (vulfix_v66 / hoverproxy_v66, S-2026-11-28; Costa's desert playtest) ------------------------------------------------------------------------
# vulfix_v66: a hover craft levels to land by its height above the ground (not world y) and settles level on its gear with no pilot. hoverproxy_v66: the
# hover tick moves and turns with the craftproxy stand-in near the ground. Switches data/v66/vulghost/vulghost.json, env REACH_<SWITCH>=on|off. Off = as it was.
const VG66 := preload("res://fps/v66/vulghost/loader.gd")
const BL2V67 := preload("res://fps/v67/bombardlag2/bombardlag2.gd")   # V67 BOMBARDLAG2 (bombardlag2_v67): loaded once, not per tick
var vg66_cache := -1

func vg66_on() -> bool:
	if vg66_cache < 0:
		vg66_cache = 1 if VG66.flag("vulfix_v66") else 0
	return vg66_cache == 1

## Height of the hull's lowest gear point above the ground straight under the craft (one ray, 40 m; 99 = nothing within reach).
func vg66_agl() -> float:
	var low := 0.0
	for p in gear:
		low = minf(low, (p as Vector3).y)
	var from := global_position + Vector3.UP * 0.5
	var hit := get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(from, from + Vector3.DOWN * 40.0, 1 | 4, [get_rid()]))
	if hit.is_empty():
		return 99.0
	return maxf(0.0, (global_position.y + low) - (hit.position as Vector3).y)

var vg66_hp_cache := -1
## hoverproxy_v66: the hover tick (any height, not in space) moves with the craftproxy stand-in; resting on its gear with nothing asked it does not slide at all.
func vg66_hp_air() -> bool:
	if vg66_hp_cache < 0:
		vg66_hp_cache = 1 if VG66.flag("hoverproxy_v66") else 0
	return vg66_hp_cache == 1 and not plane_mode() and not in_space and get_parent() != null and get_parent().get("desert_v66") == true   # the desert only (the hangar's tight bays keep the 30-piece hull)

## landproxy_v66 (J-104 queue, L0's vulghost gate 23:21Z: a Vulture in FLIGHT mode with Space held sank to 5.4 m at 6 fps, 8 ticks a frame): in FLIGHT, Space is
## the landing key, and the supported landing descent (and, measured J-107 on L0's exact repro, the FLIGHT takeoff rise: 7-8 ticks a frame at 1.8-3.8 m AGL, src=hull) moved the full hull against the height map (craftproxy covers only flight_state "flight"). The
## descent above land_proxy_agl_m moves with the same 4-box stand-in; the last metre to the gear is the hull's own (the touchdown reads its contacts).
## Desert only, as hoverproxy. Off = as it was.
var vg66_lp_cache := -1
func vg66_land_proxy() -> bool:
	if vg66_lp_cache < 0:
		vg66_lp_cache = 1 if VG66.flag("landproxy_v66") else 0
	if vg66_lp_cache != 1 or not (flight_state in ["landing", "takeoff"]) or landed or in_space or not cp66_on():
		return false
	if get_parent() == null or get_parent().get("desert_v66") != true:
		return false
	if flight_state == "takeoff":
		return true   # rising off the gear: nothing to touch down on (measured: the hull's first metre of the rise alone gave 7 ticks a frame)
	return vg66_agl() > float(((VG66._read().get("values", {}) as Dictionary).get("land_proxy_agl_m", 1.0)))

func vg66_ncol() -> int:
	if cp66_src == self:
		return get_slide_collision_count()
	return cp66_count()

func vg66_col(i: int) -> KinematicCollision3D:
	return get_slide_collision(i) if cp66_src == self else cp66_src.get_slide_collision(i)
