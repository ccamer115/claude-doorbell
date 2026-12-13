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
const StallV69 := preload("res://fps/v69/stallflight/stallflight.gd")   # V69 STALLFLIGHT (stallflight_v69): flight on gravity, lift, drag and thrust; a stall speed (off: the hook does nothing)
const BoostV69 := preload("res://fps/v69/boost/boost.gd")   # V69 BOOST (boost_v69): the Shift boost is real extra push in FLIGHT mode, a kind and length per craft (off: the hook does nothing)
const RollV69 := preload("res://fps/v69/rolltakeoff/rolltakeoff.gd")   # V69 ROLLTAKEOFF (rolltakeoff_v69): wheeled fixed-wing craft roll on their wheels until the wings lift them; no Space hop (off: the hook does nothing)
const EngV66 := preload("res://fps/v66/enginedmg/engines.gd")   # V66 ENGDMG (enginedmg_v66): engine and cockpit hitboxes, per-engine thrust, the repair
const BFFlightV66 := preload("res://fps/v66/bfflight/flight.gd")   # V66 BFFLIGHT (lane 3, J-20261128-92): Battlefield flight controls and the 29 Nov speeds
const AirbalV68 := preload("res://fps/v68/airbal/airbal.gd")   # V68 AIRBAL (airbal_v68): blowup_above_mps in v58_crash_tick (loaded once, not per tick)
const FlightModel := preload("res://fps/vehicles/flight_model.gd")   # S3 FLIGHT (rebuild Step 6d): hover, flight and crash ticks
const FlightPlane := preload("res://fps/vehicles/flight_plane.gd")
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
var hover_hit_cd := 0.0   # GROUNDHIT (13 Dec 2026): seconds until the next HOVER contact can cost hull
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
	BansheeLdrV59.paint_fill(model, t)   # spbpaint_v66: an unpainted candidate model gets its labelled stand-in paint (off = as Astra made it)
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
	if not CraftW1.is_pkg(actor_id) and not bool(tuning.get("pelican77_v66", false)) and not bool(tuning.get("lance_air01_v66", false)): # V58 ANIMVEH   # V66 CRAFTW1: a package craft has its own gear and canopy in the model (Rule 15: nothing stuck on)
		craft_anim = CraftAnimV58.new()
		add_child(craft_anim)
		craft_anim.setup(self)
	dropmode_v65 = load("res://fps/v65/dropmode/dropmode.gd").attach(self)   # V65 DROPMODE: null with the switch off or for a fighter
	CraftW1.attach(self)   # V66 CRAFTW1 (craftw1_v66): the walk floor, ramp and aboard watch of a package craft; nothing otherwise
	EngV66.attach(self)   # V66 ENGDMG (enginedmg_v66): the engine and cockpit boxes and their state; nothing with the switch off or no engine row
	load("res://fps/v66/bfflight/walkin.gd").attach(self)   # V66 BFFLIGHT (bfwalkin_v66, #37): the D77 Pelican's troop bay walk floor, ramp and aboard watch (the Vulture's rule); nothing otherwise
	BFDoorSeatV66.register()   # V66 BFFLIGHT (bfdoorseat_v66, G-36-PLAYER-DOORSEAT): E at a Falcon troop door offers its door gun / passenger seat; nothing when off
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
	CraftW1.tag_parts(self,collision)   # V66 CRAFTW1 (craftw1_v66): each hitbox piece carries its hit zone; nothing when OFF
	for p in gear:
		add_part(p,Vector3(1.3,0.4,2))

func add_landing_supports() -> void:
	if LookV60.no_legs(actor_id) or CraftW1.is_pkg(actor_id) or bool(tuning.get("pelican77_v66", false)) or bool(tuning.get("lance_air01_v66", false)):   # V66 CRASH (pelican77_v66): the D77 Pelican has its own legs in the model   # V66 CRAFTW1: a package craft has its own legs in the model   # V60 LOOK (banshee_nolegs_v60, R-V60-6): no pad and strut boxes, no strut collision; the four invisible support points stay (gear), so it parks and flies as before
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
		var hit := Recovery.ray(space,a+Vector3.UP*0.15,a-Vector3.UP*BFLandV66.reach(self),1|4,PelModeV66.gear_ex(self))   # V66 PELMODE (gearself_v66, #91 pkg_4): own bodies are not ground   # V66 BFFLIGHT (bfland_terrain_v66): the gear ray reaches the lowest foot's ground (0.48 off)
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
		if dropmode_v65 != null:
			return "In FLIGHT mode · press " + String(dropmode_v65.L.key_label()) + " for HOVER to land, then E"
		return "In flight · Space to land, or brake to a stop, then E"
	if BFLoaderV66.flag("bfnoq_v66"):   # V66 BFFLIGHT (#8): there is no Q brake any more
		return "Stop first · ease off with S, then hold E"
	return "Stop first · Q to brake, then E"

func hud_title() -> String:
	if CraftW1.new_ids().has(actor_id):   # V66 CRAFTW1: the role from the package row
		return CraftW1.hud_title(actor_id)
	if actor_id=="longsword":
		return "BOMBER"
	if actor_id in ["seraph","sabre"] or BansheeLdrV59.is_banshee(actor_id):   # V59 BANSHEE1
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

# GROUNDHIT (13 Dec 2026, Costa after Check A: "I hit the ground going like 25 meters per second ... nothing happened. There was no damage. I was in hover mode"):
# HOVER had no impact damage at all. A contact closing faster than impact_from_mps costs hull: 0 at impact_from_mps, impact_hard_share of the hull at
# impact_hard_mps, all of it at impact_kill_mps (data/v58/craft.json hover_impact_*; the from / hard speeds are the Crash Lab's belly and hard touchdown sinks).
# The damage goes through the one hull pool (AirDmg: the craft's collision_x applies, a big enough hit disables or destroys it = the crash system).
func v69_hover_hit(dt: float, closing: float) -> void:
	hover_hit_cd = maxf(0.0,hover_hit_cd-dt)
	if closing<=0.0 or hover_hit_cd>0.0 or not AirDmgV66.on():
		return
	var from := float(V58.value("craft","hover_impact_from_mps",0.0))
	if from<=0.0 or closing<from:
		return
	var hard := maxf(from+0.1,float(V58.value("craft","hover_impact_hard_mps",25.0)))
	var kill := maxf(hard+0.1,float(V58.value("craft","hover_impact_kill_mps",40.0)))
	var hs := clampf(float(V58.value("craft","hover_impact_hard_share",0.5)),0.0,1.0)
	var share := hs*(closing-from)/(hard-from) if closing<hard else lerpf(hs,1.0,clampf((closing-hard)/(kill-hard),0.0,1.0))
	hover_hit_cd = 0.5
	crashes += 1
	crash_closing = closing
	AirDmgV66.damage(get_parent(), self, float(AirDmgV66.st(self).max)*share, "collision", {"label": "Hard landing at %.0f m/s" % closing})
	if AirDmgV66.state(self) in ["ok"]:
		flight_message = "HARD LANDING at %.0f m/s · hull %.0f%%"%[closing,float(AirDmgV66.st(self).hp)/maxf(1.0,float(AirDmgV66.st(self).max))*100.0]

# G4: a hit under crawl_below_mps closing speed leaves the craft crawling (up to crawl_frac of top speed); over blowup_above_mps it blows up; in between it takes hull damage.
func v58_crash_tick(dt: float, closing: float, touching: int, wanted: float) -> void:
	crash_cd = maxf(0.0,crash_cd-dt)
	var scrape := float(V58.value("craft","scrape_min_mps",3.0))
	var below := float(V58.value("craft","crawl_below_mps",40.0))
	var above := float(V58.value("craft","blowup_above_mps",120.0))
	above = AirbalV68.blowup_above(actor_id, above)   # V68 AIRBAL (airbal_v68): 160 for a craft with a row (blow-up and the damage slope; OFF: 120 as before)
	var hp_max := float(V58.value("craft","hull_hp",100.0))
	if closing>=scrape and crash_cd<=0.0:
		crash_cd = 0.5
		crashes += 1
		crash_closing = closing
		if closing>=above:
			blow_up(closing)
			return
		var soft_from := float(V58.value("craft","damage_from_mps",below))   # GROUNDHIT (13 Dec 2026, Costa: nothing is immune): a hit between damage_from_mps and crawl_below_mps costs up to soft_share of the hull (it cost nothing)
		var soft := float(V58.value("craft","soft_share",0.0))*clampf((closing-soft_from)/maxf(below-soft_from,0.001),0.0,1.0) if soft_from<below else 0.0
		if soft>0.0 and AirDmgV66.on():
			AirDmgV66.damage(get_parent(), self, float(AirDmgV66.st(self).max)*soft, "collision", {"label": "Collision"})
			if not AirDmgV66.state(self) in ["ok"]:
				return
		elif soft>0.0:
			hull_hp -= hp_max*soft
		if closing>=below:
			hull_hp -= hp_max*(closing-below)/maxf(above-below,0.001)
			if AirDmgV66.on():   # V66 CRASH (airdmg_v66): the same share of the one hull pool (a hard hit can disable the craft)
				AirDmgV66.damage(get_parent(), self, float(AirDmgV66.st(self).max)*(closing-below)/maxf(above-below,0.001), "collision", {"label": "Collision"})
				if not AirDmgV66.state(self) in ["ok"]:
					return
			if hull_hp<=0.0:
				blow_up(closing)
				return
		if float(V58.value("craft","crawl_on_hit",1.0))<0.5:   # GROUNDHIT (13 Dec 2026, Costa: "this automatic backing up feature that I really don't like ... we got to get rid of that"): a hit is a hit, the craft keeps flying on what speed the contact left it; no CRAWL, no push-out, no free throttle
			flight_message = "HIT at %.0f m/s · hull %.0f%%"%[closing,float(AirDmgV66.st(self).hp)/maxf(1.0,float(AirDmgV66.st(self).max))*100.0 if AirDmgV66.on() else hull_hp/hp_max*100.0]
			return
		crash_state = "crawl"
		crash_free_t = 0.0
		flight_message = "HIT at %.0f m/s · hull %.0f%% · CRAWL: W/S slow ahead/astern · A/D roll · Z/C yaw · E to climb out when stopped"%[closing,hull_hp/hp_max*100.0]
	# stuck without a hit: the hull cannot turn, or the throttle is up and the craft does not move
	if occupied and flight_state=="flight" and crash_state=="" and (rotation_blocked or (wanted>2.0 and real_speed<0.5)) and (dropmode_v65==null or float(V58.value("craft","stuck_crawl_hover",1.0))>0.5):   # GROUNDHIT (13 Dec 2026): a craft with a HOVER mode is never put in the CRAWL (its way out of a wedge is HOVER)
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
	if BFDoorSeatV66.look(self,amount,0.0):   # V66 BFFLIGHT (bfdoorcam_v66, v11): in a troop seat the mouse turns the gunner's view, not the craft
		return
	if not AirDmgV66.disabled(self) and BFFlightV66.mouse(self,amount,0.0):   # V66 BFFLIGHT (#6): the mouse's sideways count is roll, never yaw (a disabled craft keeps its dead-stick input)
		return
	if plane_mode() or AirDmgV66.disabled(self):   # V66 CRASH: a disabled craft takes the mouse as stick input in every mode
		yaw_pending = clampf(yaw_pending+amount,-0.8,0.8)
		return
	look_yaw += clampf(amount,-0.25,0.25)
	var lead_j97: float = PelCrabV66.max_lead(self,1.05)   # J-97 #33 (pelcrab_v66): the view may lead the hull 10 deg, not 60 (it flew crabbed)
	look_yaw = rotation.y+clampf(angle_difference(rotation.y,look_yaw),-lead_j97,lead_j97)

func request_pitch(amount: float) -> void:
	if BFDoorSeatV66.look(self,0.0,amount):   # V66 BFFLIGHT (bfdoorcam_v66, v11): in a troop seat the mouse turns the gunner's view, not the craft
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
	FlightModel.tick(self, dt, cmd)   # S3 FLIGHT (rebuild Step 6d): the one flight tick, fps/vehicles/flight_model.gd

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
		var wanted_yaw := clampf(yaw_error*float(PelCrabV66.gain(self,1.6)),-float(tuning.yawRate),float(tuning.yawRate))   # J-97 #33 (pelcrab_v66): the hull follows the view faster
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
	load_value = 0.10 if (landed and not S4FixV67.lift_held(vertical)) else clampf(0.32+thrust_demand*0.45+angular_load*0.18+absf(vertical)*0.12+(0.25 if boost_active else 0),0,1)   # V67S4e ENGINEHOLD (#109, enginehold_v67): lift held on the ground spools the engines steadily (off: V67S4c)
	# The model follows the physical hull. Every pitch/yaw step uses its compound envelope.
	model.rotation = Vector3.ZERO

func plane_mode() -> bool:
	if dropmode_v65 != null:
		return dropmode_v65.plane(self)   # V65 DROPMODE: HOVER runs tick_hover, FLIGHT runs tick_plane
	if CraftW1.hover(actor_id):   # V66 CRAFTW1: a hover craft (Falcon, Hawk, Vulture, Lich) flies the Pelican's hover in air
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
	if steps>1 and steps<=60 and cp66_flying() and CrvF6.on("crv17c_f6_sweepfast") and FCTL67.lag_on() and cp66_clear(0.0,global_transform):   # CRV17C F6 (crv17c_f6_sweepfast): a turn of <= 15 deg in open air whose start and end are open: every 0.25 deg pose between is open too (the open-air test keeps a 4 m margin round the hull box; a 15 deg turn bows a 20 m hull at most 0.17 m off its ends), so the same poses and answer with 2 tests, not N (off: test each step). CRV17C M5 (K7 F6 note 1): only with bombardlag_v67 ON; off, cp66_clear is the old two rays, whose clear ends say nothing about the poses between, so every step is tested. Needs bombardlag margin_m >= ~2.5 m (a 15 deg turn moves a 16 m-radius hull point <= 2.1 m)
		var end_pose := global_transform
		for i in range(steps):
			end_pose.basis = (end_pose.basis*Basis(unit_axis,angle/steps)).orthonormalized()
		if cp66_clear(0.0,end_pose):
			sweep_fast_n += 1
			global_transform = end_pose
			return true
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
		if hit.is_empty() or hit.normal.y<BFLandV66.min_normal(self):   # V66 BFFLIGHT (bfland_terrain_v66): the desert's ground (0.98 off)
			landing_reason = "All four landing feet need level deck"
			return {}
		var root_y: float = hit.position.y-p.y+0.26
		if not first and absf(root_y-floor_y)>BFLandV66.spread(self):   # V66 BFFLIGHT (bfland_terrain_v66): feet up to spread_m apart on the desert (0.15 off)
			landing_reason = "Landing feet span different deck heights"
			return {}
		floor_y = root_y if first else maxf(floor_y,root_y)
		first = false
	var pose := Transform3D(flat,Vector3(global_position.x,floor_y,global_position.z))
	if not BFLandV66.hull_clear(self,pose):   # V66 BFFLIGHT (bfland_terrain_v66, bfland_hull): the real hull pieces, as the landing moves them (the craftproxy stand-in boxes reach the gear's lowest point everywhere)
		landing_reason = "Full landed hull is obstructed"
		return {}
	return {"pose":pose}

const FlyFeelV65 := preload("res://fps/v65/flyfeel/flyfeel.gd")   # V65 FLYFEEL (flyfeel_v65): handling profiles; the hooks below are one line each
var ff: Dictionary = {}   # V65 FLYFEEL: the profile's per-craft state ({} while V64's code flies)

func tick_plane(dt: float, cmd: Dictionary) -> void:
	FlightPlane.step(self, dt, cmd)   # S3 FLIGHT: plane mode lives in fps/vehicles/flight_plane.gd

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
	return true   # Step 6d (12 Dec 2026): flight switches folded, no env, no data flag (craftproxy_v66)

## cpfollow_v66 (29 Nov, desert perf): the stand-in parked where it was last used (or where the load warm made it) costs one ~80-130 ms motion
## test on its second slide after it jumps to the flying craft (measured: only that body is slow in that tick; a fresh body, the craft's own test and
## a shape cast at the same spot cost 0.0 ms). Moving it with the craft every open-air tick removes the jump. REACH_CPFOLLOW_V66=on|off.
func cp66_follow_on() -> bool:
	return true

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
			var ab: AABB = CpHullV67.aabb(c.shape)   # V67 CPHULL (cphull_v67): the box from the shape's own parameters, no debug mesh (headless crash 1 in 3 loads; off: get_debug_mesh as before)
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
	DBSlideV68.pick(self)   # V68 DBSLIDE (dbslide_v68): HOVER near the ground slides a stand-in shaped like the real hull (raised belly and wings, real feet)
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
			var under66 = DesertCollide.tile_of(global_position.x, global_position.z)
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
const DBSlideV68 := preload("res://fps/v68/dbslide/dbslide.gd")   # V68 DBSLIDE (dbslide_v68)
const CraftW1 := preload("res://fps/v66/craftw1/loader.gd")
const CrvF6 := preload("res://fps/v70/crv/crv.gd")   # CRV17C F6
var sweep_fast_n := 0   ## CRV17C F6 gauge sensor: turns taken by the open-air shortcut
const BFLoaderV66 := preload("res://fps/v66/bfflight/loader.gd")
const BFLandV66 := preload("res://fps/v66/bfflight/land.gd")
const BFDoorSeatV66 := preload("res://fps/v66/bfflight/doorseat.gd")
const BFDoorPilotV66 := preload("res://fps/v66/bfflight/doorpilot.gd")
const BFJetStallV66 := preload("res://fps/v66/bfflight/jetstall.gd")
const PelModeV66 := preload("res://fps/v66/pelmode/pelmode.gd")
const PelCrabV66 := preload("res://fps/v66/l2feel/pelcrab.gd")
const SettleV66 := preload("res://fps/v66/l2feel/settle.gd")
const VehExitV66 := preload("res://fps/v66/vehsweep/exit.gd")
const VehEdgeV66 := preload("res://fps/v66/vehsweep/edge.gd")
const S4FixV67 := preload("res://fps/v67/s4fix/s4fix.gd")
const NoHandoverV68 := preload("res://fps/v68/nohandover/nohandover.gd")
const SeatV58 := preload("res://fps/v58/seat_v58.gd")
const BansheeLdrV59 := preload("res://fps/v59/banshee/loader.gd")
const CpHullV67 := preload("res://fps/v67/cphull/cphull.gd")
const DesertCollide := preload("res://fps/v66/desert/terrain_collide.gd")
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
