## MERGE-02 S1: one NPC soldier (R-T17-17/18, R-T17-23 hitboxes). A CharacterBody3D that never collides with other soldiers
## (layer 16 / mask world+vehicles only; keeping apart is the director's spacing rule), with a placeholder body (ph_*.glb,
## R-T17-24) and separate hitboxes per part (layer 32; rays find them, the movement capsule is not hittable).
## The brain (brain.gd) only says where to go, where to look, and whether the trigger is down; this node moves, aims, shoots
## and takes damage. Soldiers register with MergeNet when it exists (two seats: the host runs them, clients mirror them).
## Everything here is fiction (a video game).
extends CharacterBody3D

const CrowdV66 := preload("res://fps/v66/crowd/crowd.gd")   # CROWD (crowdanim_v66)
const BrainsV66 := preload("res://fps/v66/brains/brains.gd")   # BRAINTHREADS (hitlod_v66)
const LodV58 := preload("res://fps/v58/lod_v58.gd")   # V58 PERF
const V58Det := preload("res://fps/v58/loader.gd")   # V58 DETERM: sim_muzzle_v58
const DetV63 := preload("res://fps/v63/determ/loader.gd")   # V63 DETERM: hitbox_sim_v63, simmuzzle_v63
const HitRigV63 := preload("res://fps/v63/determ/hitrig.gd")   # V63 DETERM: hitbox_sim_v63
const Cfg := preload("res://fps/merge02/cfg.gd")
const Loader := preload("res://fps/merge02/ph_loader.gd")
const KitV572 := preload("res://fps/merge02/kit_v572/loader.gd")     # V57_2 SOLDIERS
## V57_2 SOLDIERS: the joints a kit body adds (SOLDIER_RIG_SPEC.md section 2). A body without them (the placeholders, the Covenant boxes for now) has none of these in `parts`
## and every user of them checks for null.
const KIT_PARTS := ["ForearmL", "ForearmR", "HandL", "HandR", "ShinL", "ShinR", "FootL", "FootR"]
const Weapon := preload("res://fps/merge02/weapon.gd")
const Brain := preload("res://fps/merge02/brain.gd")
const BayExitV69 := preload("res://fps/v69/bayexit/bayexit.gd")   # V69 BAYEXIT (bayexit_v69)
const Motion := preload("res://fps/merge021/motion.gd")      # MERGE-02_1 S2 (motion_m021)
const SkinSoldierV66 := preload("res://fps/v66/skinsoldier/skinsoldier.gd")   # J-122 FOLD
const SkinFoldV66 := preload("res://fps/v66/skinfold/skinfold.gd")   # J-122 FOLD
const DeathClipsV66 := preload("res://fps/v66/deathclips/deathclips.gd")   # J-66 DEATHCLIPS (deathclips_v66, #66): baked death clips; off = as before
const CrewV58 := preload("res://fps/v58/crew_v58.gd")      # V58 VEHCREW (crew_ai_v58): a soldier riding a vehicle seat
const HitFeedV59 := preload("res://fps/v59/feela/hitfeed.gd")   # V59 FEELA HITFEED (hitmarkers_v59, hitsound_v59)
const FeelBusF1 := preload("res://fps/v64/feel/feel_bus.gd")   # V64 FEEL1
const PerfCostV61 := preload("res://fps/v61/perf/soldier_cost.gd")   # V61 PERF (perf_v61)
const SMPerfV59 := preload("res://fps/v59/squadmind/perf.gd")   # V59 L3 (squadmind_v59): the proof's far-soldier half-rate motion
const ScoreV64 := preload("res://fps/v64/score/score.gd")   # V64 FEEL2S (score_v64): a player's damage, clamped to what it took, for the assist rule
const SMProfV59 := preload("res://fps/v59/squadmind/prof.gd")   # V59 L3: measurement only (FRAME40/FRAME60); off = the plain call below

const FloorWalkV66 := preload("res://fps/v66/floorwalk/floorwalk.gd")   # FLOORWALK (soldierclock30_v66)
const LAYER_BODY := 16
const LAYER_HIT := 32
const HitBox := preload("res://fps/soldier_draw/hit_box.gd")   # rebuild 6a
const SoldierHits := preload("res://fps/soldier_draw/soldier_hits.gd")   # rebuild 6a
const HitFillV70 := preload("res://fps/v70/hitfill/hitfill.gd")   # V70 HITFILL (hitfill_v70)
const WORLD_MASK := 1 | 4

var id := 0
var team := "unsc"
var type_id := ""
var def: Dictionary = {}
var director: Node
var squad: String = ""
var brain: RefCounted
var weapon: RefCounted
var rng := RandomNumberGenerator.new()
var role := "soldier"            ## "soldier" | "leader" | "dummy" (scripted target for the gauges)
var silent := false              ## a gauge shooter whose shots make no sound (shot_events)
var invulnerable := false        ## gauge dummies: hits are logged, hp never drops
var script_vel := Vector3.ZERO   ## a dummy's scripted velocity
var speed_cmd := 0.0
var last_flinch_t := -99.0
var flinch_t := 0.0
var burst_origin_deg := 0.0
var burst_t0 := 0.0
var burst_len := 1.0
var burst_side := 1.0
var friend_in_line_now := false
var target_id_now := -1
var gesture := ""
var gesture_t := 0.0
var net_proxy := false           ## a client's mirror of a host soldier: no brain, no shooting (CLIENTREADONLY)
var hit_count := 0                ## MERGE-02_1 S2: hits taken (a seat's mirror turns a change into a flinch)
var last_hit_dir := Vector3.ZERO  ## the way the last shot travelled (flat, unit)
var net_brain_state := ""          ## a seat mirror's copy of the host brain's state label
var motion: RefCounted = null    ## MERGE-02_1 S2: the motion layer (null = MERGE-02 exactly; motion_m021 off)
var hitrig_v63: RefCounted = null   # V63 DETERM (hitbox_sim_v63): the hit boxes' sim-posed rig (null = the boxes ride the drawn pose)

var max_hp := 100.0
var hp := 100.0
var max_shield := 0.0
var shield := 0.0
var shield_idle := 0.0
var alive := true
var death_t := 0.0
var spawn_t := 0.0

var model: Node3D
var parts: Dictionary = {}
var hips_home := 0.0
var hitboxes: Array = []
var gun_node: Node3D
var muzzle: Node3D
var capsule: CollisionShape3D

## what the brain sets each tick
var move_goal := Vector3.ZERO     ## desired horizontal velocity (m/s, world)
var look_dir := Vector3.ZERO      ## where the body faces (world, horizontal); zero = along the move
var aim_target := Vector3.ZERO    ## world point the gun tracks
var aim_valid := false
var trigger := false
var charge_wanted := false
var crouch_goal := 0.0
var aim_error_deg := 1.5          ## the brain's current aim error (growing with distance, motion, hurt)
var aim_speed_dps := 200.0

## state
var crouch := 0.0
var crouch_lin := 0.0              ## MERGE-02_1 S2: the linear parameter whose smoothstep is `crouch` when motion_m021 is on
var aim_dir := Vector3.FORWARD    ## the gun's current pointing (world); tracks aim_target at aim_speed_dps
var stride := 0.0
var speed_now := 0.0
var hurt_flash := 0.0
var recent_hits: Array = []       ## [time, from_pos] of damage taken, for suppression/reactions
var kills := 0
var shots_taken := 0
var damage_dealt := 0.0
var last_attacker := -1
var raise := 0.0                  ## 0..1 weapon raised
var turn_dps := 400.0


func setup(dir: Node, new_id: int, type_name: String, gun_id: String, pos: Vector3, yaw: float, dummy := false) -> bool:
	director = dir
	id = new_id
	type_id = type_name
	var doc: Dictionary = Cfg.doc()
	def = doc.types[type_name]
	team = String(def.team)
	name = "Soldier_%s_%03d" % [team, id]
	rng.seed = hash("%d|%d" % [int(dir.seed_used), id])
	if Motion.enabled() and OS.get_environment("REACH_S2_SEEDMIX") != "off":
		# MERGE-02_1 S2: String.hash of consecutive ids is nearly consecutive, so neighbouring soldiers drew near-identical random streams (group reactions clumped);
		# mix the bits (lowbias32) before seeding
		var x: int = int(rng.seed) & 0xFFFFFFFF
		x = ((x ^ (x >> 16)) * 0x7feb352d) & 0xFFFFFFFF
		x = ((x ^ (x >> 15)) * 0x846ca68b) & 0xFFFFFFFF
		x = x ^ (x >> 16)
		rng.seed = x
	max_hp = float(def.hp)
	hp = max_hp
	max_shield = float(def.get("shield", 0.0))
	shield = max_shield
	turn_dps = float(def.turn_dps)
	collision_layer = LAYER_BODY
	collision_mask = WORLD_MASK | 512   # V61 SHIP-A: + 512, r7's walk-only fills (step ramps, slot plates: the body stands on them; WORLD_MASK's sight and shot rays still pass them)
	floor_snap_length = 0.4
	floor_max_angle = deg_to_rad(50.0)
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_INHERIT
	var cap := CapsuleShape3D.new()
	cap.radius = float(def.radius_m)
	cap.height = float(def.height_m)
	capsule = CollisionShape3D.new()
	capsule.shape = cap
	capsule.position.y = float(def.height_m) / 2.0
	add_child(capsule)
	var fold66: Node3D = SkinFoldV66.model(self, type_name, dummy)   # J-122 FOLD: the look's rigid r7 file in a "Model" wrapper (skinsoldier_v66 or highborn7_v66 on), null = as today
	model = Loader.instance(String(def.glb)) if fold66 == null else fold66   # J-122 FOLD
	if model == null:
		push_warning("S1: placeholder body %s missing" % def.glb)
		return false
	add_child(model)
	for pn in ["Hips", "Torso", "Head", "ArmL", "ArmR", "LegL", "LegR", "Hand"]:
		parts[pn] = Loader.find(model, pn)
	for kn in KIT_PARTS:                                  # V57_2 SOLDIERS: only the nodes the model really has
		var kp := Loader.find(model, kn)
		if kp != null:
			parts[kn] = kp
	hips_home = (parts["Hips"] as Node3D).position.y
	var gdef: Dictionary = doc.guns[gun_id]
	weapon = Weapon.new()
	weapon.setup(gun_id, gdef)
	gun_node = Loader.instance(String(gdef.glb))
	if gun_node != null:
		gun_node.rotation = Vector3.ZERO     # the gun's own glTF front is +Z like the body's: no wrapper turn here
		(parts["Hand"] as Node3D).add_child(gun_node)
		muzzle = Loader.find(gun_node, "Muzzle")
	_build_hitboxes()
	SoldierHits.register(self)   # rebuild 6a
	if Motion.enabled():
		motion = Motion.new()
		motion.setup(self)
		# the motion layer places the drawn body itself every frame: engine physics interpolation on top of it steps the model in pairs of frames (CV 0.36 on a seat)
		physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
		model.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	set_process(motion != null)
	SkinFoldV66.attach(self)   # J-122 FOLD: one skinned body, part meshes cleared, bone copy, one-surface gun (does nothing unless skinsoldier_v66 chose the model; a unit type only when its loaded parts are the table's)
	if motion != null and not net_proxy and DetV63.flag("hitbox_sim_v63"):   # V63 DETERM
		hitrig_v63 = HitRigV63.new()   # V63 DETERM
		hitrig_v63.setup(self)   # V63 DETERM
	position = pos
	rotation.y = yaw
	aim_dir = -global_transform.basis.z if is_inside_tree() else Vector3(-sin(yaw), 0.0, -cos(yaw))
	look_dir = aim_dir
	spawn_t = 0.0
	if not net_proxy and not dummy:
		brain = Brain.new()
		brain.setup(self)
	_register_net()
	return true


func _build_hitboxes() -> void:
	# sizes from the placeholder spec (tools/merge02/make_ph_assets.py BODIES), read back off the model's own meshes, so a swapped
	# model gets hitboxes from its own bounds (the swap contract): each part's box = its mesh AABB in the part's frame.
	var hit_parts: Array = ["Head", "Torso", "ArmL", "ArmR", "LegL", "LegR"]
	for kn in ["ForearmL", "ForearmR", "ShinL", "ShinR"]:      # V57_2 SOLDIERS: a body with elbows and knees gets forearm and shin boxes too (arm / leg)
		if parts.has(kn):
			hit_parts.append(kn)
	var fill: Dictionary = HitFillV70.extra(type_id)   # V70 HITFILL: extra boxes {part: rule} for this type (empty when off)
	var fill_nodes := {}   # V70 HITFILL
	var built := {}   # V70 HITFILL: part -> [node, box] made so far (extra boxes are trimmed against these)
	for fn in fill:   # V70 HITFILL: the model's own node of that name (not added to parts: other code compares parts with its tables)
		var fnode = parts.get(fn) if parts.has(fn) else Loader.find(model, String(fn))   # V70 HITFILL
		if fnode is Node3D and not hit_parts.has(fn):   # V70 HITFILL
			hit_parts.append(fn)   # V70 HITFILL
			fill_nodes[fn] = fnode   # V70 HITFILL
	for pn in hit_parts:
		var node: Node3D = fill_nodes.get(pn) if fill_nodes.has(pn) else parts[pn]   # V70 HITFILL (was parts[pn])
		var mesh := _first_mesh(node)
		if mesh == null:
			continue
		var box: AABB = mesh.mesh.get_aabb()
		# the mesh node may be offset from the part node (a part is a node with its own mesh in the glTF): express in the part frame
		var to_part: Transform3D = node.global_transform.affine_inverse() * mesh.global_transform
		box = to_part * box
		if fill_nodes.has(pn):   # V70 HITFILL: an extra box never covers a standard one
			box = HitFillV70.clip(box, node, fill[pn], built)   # V70 HITFILL
			if box.size == Vector3.ZERO:   # V70 HITFILL
				continue   # V70 HITFILL
		built[pn] = [node, box]   # V70 HITFILL
		var kind := "head" if pn == "Head" else "torso" if pn == "Torso" else "arm" if (pn.begins_with("Arm") or pn.begins_with("Forearm")) else "leg"
		if fill_nodes.has(pn):   # V70 HITFILL: the data names the kind of an extra box
			kind = HitFillV70.kind(fill[pn])   # V70 HITFILL
		var body := HitBox.new()   # rebuild 6a: a plain node, tested by soldier_hits.gd (no physics body)
		body.name = "Hit_" + pn
		body.collision_layer = LAYER_HIT
		body.set_meta("m02_soldier", self)
		body.set_meta("part", kind)
		body.set_meta("surface", "body")
		body.half = box.size * 0.5
		body.fill = fill_nodes.has(pn)   # V70 HITFILL
		node.add_child(body)
		body.position = box.get_center()
		if SoldierHits.shadow:   # test only: the old physics box rides the new one (REACH_HITS_SHADOW=1)
			var sb := AnimatableBody3D.new()
			sb.name = "Shadow_" + pn
			sb.sync_to_physics = false
			sb.collision_layer = LAYER_HIT
			sb.collision_mask = 0
			var sh := BoxShape3D.new()
			sh.size = box.size
			var sc := CollisionShape3D.new()
			sc.shape = sh
			sb.add_child(sc)
			body.add_child(sb)
			body.set_meta("shadow_body", sb)
			SoldierHits.shadow_of[body.get_rid().get_id()] = sb.get_rid()
		hitboxes.append(body)


func _first_mesh(node: Node) -> MeshInstance3D:
	if node is MeshInstance3D:
		return node
	for c in node.get_children():
		if c is MeshInstance3D:
			return c
	return null


func _register_net() -> void:
	if director != null and director.has_method("net_register"):
		director.net_register(self)


## ---- eyes and aim ------------------------------------------------------------------------------------------------

func eye_pos() -> Vector3:
	var e: float = lerpf(float(def.eye_m), float(def.crouch_eye_m), crouch)
	return global_position + Vector3(0.0, e, 0.0)


func chest_pos() -> Vector3:
	return global_position + Vector3(0.0, lerpf(float(def.height_m) * 0.68, float(def.height_m) * 0.45, crouch), 0.0)


func head_pos() -> Vector3:
	return eye_pos()


func forward() -> Vector3:
	return -global_transform.basis.z


func muzzle_pos() -> Vector3:
	if _sim_muzzle_on_v58():      # V58 DETERM (sim_muzzle_v58): the sim aims and fires from a point it computes, never from the drawn gun
		return _sim_muzzle_v58()
	return muzzle_drawn_pos()


## the drawn gun's muzzle (posed once per RENDERED frame by motion.render with the wall-clock frame time): the muzzle flash, and the sim's muzzle with sim_muzzle_v58 off
func muzzle_drawn_pos() -> Vector3:
	if model != null and (model as Node3D).top_level and not (model as Node3D).visible:   # CROWD (crowd_unhook_v66): the crowd unhooked the hidden model; its gun sits where it was unhooked
		return _sim_muzzle_v58() if muzzle != null else eye_pos() + forward() * 0.5   # (with no muzzle node the sim muzzle would ask this function again)
	if muzzle != null and muzzle.is_inside_tree():
		return muzzle.global_position
	return eye_pos() + forward() * 0.5


## V58 DETERM (sim_muzzle_v58, data/v58/determ.json): the drawn gun is posed per rendered frame, so a sim that aims from it (aim_dir, the shot origin, the friend-in-line
## test) depends on how many frames were drawn between ticks and on the interpolation fraction: two runs of one seed differed from tick 218 without --fixed-fps
## (docs/notes/v58/determ/HANDBACK.md). This point is the eye plus the gun's offset in the frame (body right, up, aim), from the sim state only (position, yaw, crouch, aim_dir).
## The offsets per body and gun were measured off the drawn pose while aiming (values.muzzle_offsets, "<type>/<gun>": [right, up, along] m).
static var _sim_muzzle_flag_v58 := -1
var _mz_off_v58 := Vector3.INF

static func _sim_muzzle_on_v58() -> bool:
	if _sim_muzzle_flag_v58 < 0:
		_sim_muzzle_flag_v58 = 0
		if OS.get_environment("REACH_SIM_MUZZLE_V58") == "": # V63 DETERM (simmuzzle_v63): V58's sim muzzle on by default; REACH_SIM_MUZZLE_V58 still wins
			_sim_muzzle_flag_v58 = 1   # V63 DETERM
	return _sim_muzzle_flag_v58 == 1


## gauges that flip REACH_SIM_MUZZLE_V58 between arms in one process call this after V58Det.reset()
static func reset_sim_muzzle_v58() -> void:
	_sim_muzzle_flag_v58 = -1


func _sim_muzzle_v58() -> Vector3:
	if muzzle == null:
		return muzzle_drawn_pos()      # no muzzle node on this gun: the drawn path already uses the sim fallback (eye + forward 0.5 m)
	if _mz_off_v58 == Vector3.INF:
		var tab = V58Det.value("determ", "muzzle_offsets", {})
		var key := "%s/%s" % [type_id, weapon.id if weapon != null else ""]
		var o = tab.get(key, null) if tab is Dictionary else null
		if not (o is Array and (o as Array).size() == 3):
			o = [float(V58Det.value("determ", "muzzle_right_m", 0.0)), float(V58Det.value("determ", "muzzle_up_m", 0.0)), float(V58Det.value("determ", "muzzle_along_m", 0.6))]
		_mz_off_v58 = Vector3(float(o[0]), float(o[1]), float(o[2]))
	var right: Vector3 = global_transform.basis.x
	return eye_pos() + right * _mz_off_v58.x + Vector3.UP * _mz_off_v58.y + aim_dir * _mz_off_v58.z


## ---- damage ------------------------------------------------------------------------------------------------------

func take_damage(amount: float, part: String, from_pos: Vector3, shooter_id: int, gun: String = "", shot_id: int = -1) -> float:
	if not alive or amount <= 0.0:
		return 0.0
	var _f1_sh0 := shield   # V64 FEEL1: the shield before this hit (ShotResult tells a shield pop)
	var mult: float = float((Cfg.doc().hit_multipliers as Dictionary).get(part, 1.0))
	var dmg: float = amount * mult
	var dealt := dmg
	shots_taken += 1
	last_attacker = shooter_id
	recent_hits.append([director.clock if director != null else 0.0, from_pos])
	if recent_hits.size() > 12:
		recent_hits.pop_front()
	shield_idle = 0.0
	var pool_v64: float = shield + hp   # V64 FEEL2S
	if shield > 0.0:
		var absorbed := minf(shield, dmg)
		shield -= absorbed
		dmg -= absorbed
	if not invulnerable:
		hp -= dmg
	if not FeelBusF1.shield_owns_flash(_f1_sh0):   # V64 FEEL1 (FMX01BIND): with the FMX-01 art on, a hit the shield takes shows the shield art, not the red body flash (visual only)
		hurt_flash = 0.12
	hit_count += 1
	var hd := global_position - from_pos
	hd.y = 0.0
	last_hit_dir = hd.normalized() if hd.length() > 0.01 else Vector3.ZERO
	if motion != null:
		motion.on_hit(from_pos)
	if director != null:
		director.emit(shooter_id, "hit", {"victim": id, "part": part, "shot": shot_id, "dmg": dealt, "gun": gun})
	if brain != null:
		brain.on_damaged(from_pos, shooter_id, dealt, part)     # the killing hit is reacted to (logged) too
	HitFeedV59.on_damage(self, shooter_id, gun, part, hp <= 0.0)   # V59 FEELA HITFEED: the player's hit marker and hit sound (only for a hit that did damage to an enemy)
	ScoreV64.on_damage(self, shooter_id, pool_v64)   # V64 FEEL2S (score_v64)
	FeelBusF1.on_damage(self, shooter_id, gun, part, _f1_sh0, hp <= 0.0)   # V64 FEEL1: the one ShotResult door (hit, shield hit/pop, flesh, headshot, kill)
	if hp <= 0.0:
		hp = 0.0
		DeathClipsV66.note_hit(self, gun, amount, from_pos)   # J-66 DEATHCLIPS: what killed him (a ram noted this frame wins)
		die(shooter_id)
	return dealt


func die(killer_id: int) -> void:
	if not alive:
		return
	if brain != null:
		brain._release_cover("death")
	alive = false
	if motion != null:
		motion._clear_offset()
	death_t = 0.0
	trigger = false
	collision_layer = 0
	collision_mask = 0
	capsule.disabled = true
	for hb in hitboxes:
		hb.collision_layer = 0
		if hb.has_meta("shadow_body"):
			(hb.get_meta("shadow_body") as CollisionObject3D).collision_layer = 0
	if DeathClipsV66.on():   # J-66 DEATHCLIPS: pick the clip from the hit, capture the live pose, read the ground (4 rays, none per frame)
		DeathClipsV66.start(self)
	if director != null:
		director.on_death(self, killer_id)


## ---- the tick ----------------------------------------------------------------------------------------------------

var lod_acc := 0.0       # V58 PERF: frame time not yet given to the pose (fps/v58/lod_v58.gd)
var fw_v66 = null        # FLOORWALK: the floor-walk state (fps/v66/floorwalk/floorwalk.gd St); null = never asked
var _cap_h := -1.0

func tick(dt: float) -> void:
	if not alive:
		_tick_dead(dt)
		return
	spawn_t += dt
	if net_proxy:
		if motion == null:
			_animate(dt)
		return
	if max_shield > 0.0 and shield < max_shield:
		shield_idle += dt
		if shield_idle >= float(def.get("shield_recharge_delay", 4.0)):
			shield = minf(max_shield, shield + float(def.get("shield_recharge_per_s", 40.0)) * dt)
	if brain != null:
		if SMProfV59.on:   # V59 L3: measurement only
			var _bt0_v59 := Time.get_ticks_usec()
			brain.update(dt)
			SMProfV59.brain_us += Time.get_ticks_usec() - _bt0_v59
			SMProfV59.brain_n += 1
		else:
			brain.update(dt)
	else:
		move_goal = script_vel
		speed_cmd = script_vel.length()
	if BayExitV69.n_active > 0:   # V69 BAYEXIT (bayexit_v69): walking out of a bay: the walk gives the move this tick (0 walking = nothing)
		BayExitV69.steer(self, dt)
	flinch_t = maxf(0.0, flinch_t - dt)
	gesture_t = maxf(0.0, gesture_t - dt)
	# (a hit's flinch is the torso fold and the wider aim error; it does not slow the legs: AI-11 wants run speed under fire)
	# crouch
	if motion != null:
		crouch_lin = move_toward(crouch_lin, crouch_goal, dt / 0.34)      # MERGE-02_1 S2: stand/crouch is an eased 0.34 s blend (R2 MO-4: 0.25-0.5 s, eased)
		crouch = crouch_lin * crouch_lin * (3.0 - 2.0 * crouch_lin)
	else:
		crouch = move_toward(crouch, crouch_goal, dt * 4.0)
	var ch: float = lerpf(float(def.height_m), float(def.height_m) * 0.64, crouch)
	if ch != _cap_h or not LodV58.cost_on():   # V58 PERF (soldier_cost_v58): the physics server is told only when the height changed (the same value written every tick cost a shape update each)
		_cap_h = ch
		(capsule.shape as CapsuleShape3D).height = ch
		capsule.position.y = ch / 2.0
	if CrewV58.riding(self):      # V58 VEHCREW: riding a vehicle seat: on the seat, no legs
		CrewV58.ride_tick(self, dt)
	elif motion != null:      # V58 VEHCREW: was if
		var hm_v59: int = SMPerfV59.motion_mode(self)   # V59 L3 (squadmind_v59 half_motion): 0 = as today
		if hm_v59 == 0:
			hm_v59 = PerfCostV61.motion_mode(self)   # V61 PERF (perf_v61): the same half-rate legs for far, unseen soldiers in the ordinary wave (0 with the switch off)
		var c30_v66 := FloorWalkV66.clock30()   # FLOORWALK (soldierclock30_v66): the 30 Hz clock already halves the legs; the half-rate modes are not stacked on it
		if c30_v66:
			hm_v59 = 0
		if hm_v59 != 1:
			motion.span_v61 = (2 if c30_v66 else 1) if hm_v59 == 0 else hm_v59      # V61 GAITFIX: the drawn state glides over the ticks this step covers (FLOORWALK: 2 at 30 Hz)
		elif motion.span_v61 == 1:
			motion.span_v61 = 2      # V61 GAITFIX: a skipped tick on the half-rate legs: the drawn state holds at the end of the last step, never back at its start
		if hm_v59 == 0:
			motion.sim_step(dt)
		elif hm_v59 == 2:
			Motion.slide_scale_v59 = 2.0
			motion.sim_step(dt * 2.0)
			Motion.slide_scale_v59 = 1.0
		elif hm_v59 == 4:   # V61 PERF (perf_v61): a soldier pinned against a vehicle steps every fourth tick (fps/v61/perf/soldier_cost.gd)
			Motion.slide_scale_v59 = 4.0
			motion.sim_step(dt * 4.0)
			Motion.slide_scale_v59 = 1.0
		pass      # MERGE-02_1 S2: eased turn, jerk-limited speed, arrival and corner caps, then move_and_slide
	else:
		# body heading
		var want: Vector3 = look_dir
		if want.length_squared() < 0.0001 and move_goal.length_squared() > 0.01:
			want = move_goal
		if want.length_squared() > 0.0001:
			var target_yaw := atan2(-want.x, -want.z)
			rotation.y = rotate_toward(rotation.y, target_yaw, deg_to_rad(turn_dps) * dt)
		# horizontal velocity
		var accel := 60.0
		var v2 := Vector2(velocity.x, velocity.z).move_toward(Vector2(move_goal.x, move_goal.z), accel * dt)
		velocity.x = v2.x
		velocity.z = v2.y
		velocity.y = velocity.y - 18.0 * dt if not is_on_floor() else -0.5
		move_and_slide()
	speed_now = Vector2(velocity.x, velocity.z).length()
	stride += speed_now * dt / 0.85
	# aim: the gun tracks the aim point at a limited speed (tracking lag), then the weapon fires along it with spread
	if aim_valid:
		var want_dir: Vector3 = (aim_target - muzzle_pos()).normalized()
		var ang: float = aim_dir.angle_to(want_dir)
		var step: float = deg_to_rad(aim_speed_dps) * dt
		if ang <= step or ang < 0.0001:
			aim_dir = want_dir
		else:
			aim_dir = aim_dir.slerp(want_dir, step / ang)
	else:
		aim_dir = forward()
	raise = move_toward(raise, 1.0 if aim_valid or trigger else 0.55, dt * 3.0)
	if FloorWalkV66.clock30():   # FLOORWALK (soldierclock30_v66): the gun keeps V65's 60 Hz cadence (two half steps; it fires at most one round a call and its timers round to the step)
		weapon.tick(dt * 0.5)
		_fire_tick(dt * 0.5)
		weapon.tick(dt * 0.5)
		_fire_tick(dt * 0.5)
	else:
		weapon.tick(dt)
		_fire_tick(dt)
	if motion == null and not CrewV58.riding(self):      # V58 VEHCREW: + not riding (the seated pose stays)
		_animate(dt)
	else:
		_tint(hurt_flash > 0.0)      # the pose is built per rendered frame (motion.render); only the hit tint stays here
	if hitrig_v63 != null and not CrewV58.riding(self) and BrainsV66.pose_due(director, self): # V63 DETERM (hitbox_sim_v63): the hit boxes posed from the sim state, once per tick; BRAINTHREADS hitlod_v66: far from every enemy, less often
		hitrig_v63.pose()   # V63 DETERM
	hurt_flash = maxf(0.0, hurt_flash - dt)


## MERGE-02_1 S2: every RENDERED frame the drawn state is interpolated and the pose built (never stepped at the physics or AI rate).
func _process(delta: float) -> void:
	if CrewV58.riding(self):      # V58 VEHCREW: drawn on the vehicle's drawn seat, posed seated
		if director != null and director.get_node_or_null("CrowdV66") != null:
			director.get_node("CrowdV66").let_go(self)   # RV-4: a far soldier the crowd hid gets his own model back before he is drawn on the seat
		CrewV58.ride_render(self)
		if hitrig_v63 != null:   # V63 DETERM: a rider's boxes keep the drawn seated pose
			hitrig_v63.copy_drawn()   # V63 DETERM
		return
	if not alive and DeathClipsV66.on():
		if director != null and director.get_node_or_null("CrowdV66") != null:
			director.get_node("CrowdV66").let_go(self)   # RV-4: the death clip plays on his own model, so the crowd must give it back first
		if DeathClipsV66.render(self, delta):   # J-66 DEATHCLIPS: the dying body plays its clip on the drawn frame
			return
	if motion != null and not Motion.external_render and director != null and CrowdV66.of(director).take(self): # CROWD crowdanim_v66: drawn in the far crowd
		return
	if motion != null and not Motion.external_render:
		if LodV58.skip(self, delta):   # V58 PERF (soldier_cost_v58): a far soldier builds its pose every 2nd or 4th frame, the missed time added to the next delta
			return
		if lod_acc > 0.0:
			delta = lod_acc
			lod_acc = 0.0
		motion.render(delta, Engine.get_physics_interpolation_fraction())


## CONTRACT 02_1 section 5: the drawn motion state the gauges read (empty with motion_m021 off).
func motion_debug() -> Dictionary:
	if motion != null:
		return motion.debug()
	return {"body_yaw": rotation.y, "speed": speed_now, "crouch": crouch, "stance": stance_name()}


func _fire_tick(dt: float) -> void:
	if friend_in_line_now and brain != null and not Brain.control_ignore_friends:
		weapon.cancel_burst()      # a friend stepped into the line: a burst in progress stops
	var shots: Array = weapon.pull(trigger and aim_valid, dt, charge_wanted)
	if shots.is_empty():
		return
	var moving := speed_now > 0.6
	var origin: Vector3 = muzzle_pos()
	for spec in shots:
		var d: Vector3 = _shot_dir()
		spec["friend_in_line"] = friend_in_line_now
		spec["target"] = target_id_now
		spec["aim"] = aim_target
		director.fire_shot(self, origin, d, spec)


## R1 AI-5: the burst starts aimed off to one side and walks back onto the target; the rest is a Gaussian error cone.
func begin_burst(length: float) -> void:
	burst_t0 = director.clock
	burst_len = maxf(0.1, length)
	burst_side = 1.0 if rng.randf() < 0.5 else -1.0


func _shot_dir() -> Vector3:
	var axis: Vector3 = aim_dir
	var up := Vector3.UP if absf(axis.y) < 0.95 else Vector3.RIGHT
	var right: Vector3 = axis.cross(up).normalized()
	var u: Vector3 = right.cross(axis).normalized()
	var frac: float = clampf(1.0 - (director.clock - burst_t0) / burst_len, 0.0, 1.0)
	var off: float = deg_to_rad(burst_origin_deg) * frac * burst_side
	var wspread: float = weapon.spread_deg(speed_now > 0.6) * 0.5
	var sigma: float = deg_to_rad(sqrt(aim_error_deg * aim_error_deg + wspread * wspread))
	var ex: float = rng.randfn(0.0, sigma) + off
	var ey: float = rng.randfn(0.0, sigma * 0.6)
	return (axis + right * tan(ex) + u * tan(ey)).normalized()


## uniform sample inside a cone of half-angle `half` around `axis`, from this soldier's own RNG
func _cone(axis: Vector3, half: float) -> Vector3:
	var a: float = rng.randf() * TAU
	var r: float = sqrt(rng.randf()) * tan(half)
	var up := Vector3.UP if absf(axis.y) < 0.95 else Vector3.RIGHT
	var right: Vector3 = axis.cross(up).normalized()
	var u: Vector3 = right.cross(axis).normalized()
	return (axis + right * cos(a) * r + u * sin(a) * r).normalized()


func stance_name() -> String:
	if crouch > 0.5:
		return "crouch"
	if speed_now > float(def.run) + 0.8:
		return "sprint"
	return "stand"


func gesture_start(kind: String) -> void:
	gesture = kind
	gesture_t = 0.7 if kind != "flee" else 1.5


func flinch(dur: float) -> void:
	last_flinch_t = director.clock if director != null else 0.0
	flinch_t = dur


func _animate(dt: float) -> void:
	var swing: float = sin(stride * PI) * clampf(speed_now / 4.0, 0.0, 1.0) * 0.75
	var legl: Node3D = parts["LegL"]
	var legr: Node3D = parts["LegR"]
	var hips: Node3D = parts["Hips"]
	var torso: Node3D = parts["Torso"]
	legl.rotation.x = swing
	legr.rotation.x = -swing
	# crouch lowers the hips only; the legs sink under the (opaque) floor, so no scaled physics bodies
	hips.position.y = hips_home * (1.0 - 0.36 * crouch)
	# torso pitch follows the gun's pitch
	var pitch := asin(clampf(aim_dir.y, -1.0, 1.0))
	torso.rotation.x = -clampf(pitch, -0.9, 0.9) * 0.6 + 0.0
	# arms hold the gun forward (right arm = trigger arm), lowered when not aiming
	var lift: float = -deg_to_rad(lerpf(20.0, 78.0, raise))
	(parts["ArmR"] as Node3D).rotation = Vector3(lift - clampf(pitch, -0.9, 0.9) * 0.4, 0.0, 0.0)
	(parts["ArmL"] as Node3D).rotation = Vector3(lift - clampf(pitch, -0.9, 0.9) * 0.4 - 0.05, -0.28 * raise, 0.0)
	if gun_node != null:
		gun_node.rotation = Vector3(-(parts["ArmR"] as Node3D).rotation.x - torso.rotation.x * 0.0, 0.0, 0.0)
	# gestures on the placeholder: a bark raises the off arm (a flee bark raises both); a hit flinch folds the torso
	if gesture_t > 0.0:
		var up_arm: float = -2.4 * minf(1.0, gesture_t * 4.0)
		(parts["ArmL"] as Node3D).rotation = Vector3(up_arm, 0.0, 0.3)
		if gesture == "flee":
			(parts["ArmR"] as Node3D).rotation = Vector3(up_arm, 0.0, -0.3)
	if flinch_t > 0.0:
		torso.rotation.x += 0.35 * minf(1.0, flinch_t * 6.0)
	if parts.has("ShinL"):      # V57_2 SOLDIERS: a kit body bends knees and elbows even without the motion layer (the old stride: the rear leg folds)
		(parts["ShinL"] as Node3D).rotation.x = clampf(-legl.rotation.x, 0.0, 1.0) * 0.9
		(parts["ShinR"] as Node3D).rotation.x = clampf(-legr.rotation.x, 0.0, 1.0) * 0.9
		(parts["ForearmR"] as Node3D).rotation.x = -lerpf(0.2, 0.9, raise)
		(parts["ForearmL"] as Node3D).rotation.x = -lerpf(0.2, 0.6, raise)
		if gun_node != null:
			gun_node.rotation = Vector3(-(parts["ArmR"] as Node3D).rotation.x - (parts["ForearmR"] as Node3D).rotation.x, 0.0, 0.0)
	_tint(hurt_flash > 0.0)


var _tinted := false
var _flash_mat: StandardMaterial3D


func _tint(on: bool) -> void:
	if on == _tinted:
		return
	_tinted = on
	if SkinSoldierV66.tint(self, on):   # J-122 FOLD: the hit flash is the shader's hurt value (no overlay)
		return   # J-122 FOLD
	if _flash_mat == null:
		_flash_mat = StandardMaterial3D.new()
		_flash_mat.albedo_color = Color(1.0, 0.35, 0.3)
		_flash_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	var tint_parts: Array = ["Head", "Torso", "ArmL", "ArmR", "LegL", "LegR"]
	for kn in ["ForearmL", "ForearmR", "ShinL", "ShinR", "HandL", "HandR", "FootL", "FootR"]:      # V57_2 SOLDIERS
		if parts.has(kn):
			tint_parts.append(kn)
	for pn in tint_parts:
		var mi := _first_mesh(parts[pn])
		if mi != null:
			mi.material_overlay = _flash_mat if on else null


func _tick_dead(dt: float) -> void:
	death_t += dt
	if DeathClipsV66.on() and DeathClipsV66.tick_dead(self, dt):   # J-66 DEATHCLIPS: a clip owns the body (no topple in place)
		_tint(false)
		return
	var t := clampf(death_t / 0.55, 0.0, 1.0)
	rotation.x = -PI / 2.0 * t
	if parts.has("ShinL"):      # V57_2 SOLDIERS: the dead go down with knees and elbows folding (eased with the fall); the limbs stay where they ended
		var fold := smoothstep(0.0, 1.0, t)
		(parts["ShinL"] as Node3D).rotation.x = KitV572.rig("death_knee") * fold
		(parts["ShinR"] as Node3D).rotation.x = KitV572.rig("death_knee") * 0.5 * fold
		(parts["ForearmL"] as Node3D).rotation.x = -KitV572.rig("death_elbow") * fold
		(parts["ForearmR"] as Node3D).rotation.x = -KitV572.rig("death_elbow") * 0.6 * fold
	_tint(false)


## ---- two seats ---------------------------------------------------------------------------------------------------

func net_state() -> Dictionary:
	var s := {"p": global_position, "y": rotation.y, "hp": hp, "sh": shield, "cr": crouch, "al": alive, "ty": type_id, "tm": team,
		"gun": weapon.id if weapon != null else "", "ad": aim_dir, "st": stride, "sp": speed_now}
	if motion != null:
		# MERGE-02_1 S2: what a seat's mirror needs to draw the full motion (eased turn, gait, lean, flinch) from the snapshots alone; all small
		var lk := 999.0 if Vector2(look_dir.x, look_dir.z).length() < 0.05 else snappedf(atan2(-look_dir.x, -look_dir.z), 0.01)
		s["lk"] = lk                                                    # where the soldier means to look (yaw), 999 = none
		s["rs"] = snappedf(raise, 0.01)                                 # weapon raised 0..1
		s["tr"] = 1 if (trigger and aim_valid) else 0                   # shooting
		s["av"] = 1 if aim_valid else 0
		s["v"] = [snappedf(velocity.x, 0.01), snappedf(velocity.z, 0.01)]
		s["bs"] = String(brain.state) if brain != null else ""          # the brain state label
		s["fh"] = [hit_count, snappedf(last_hit_dir.x, 0.01), snappedf(last_hit_dir.z, 0.01)]   # a flinch event: counter + direction the shot travelled
	return s


func apply_net_state(s: Dictionary) -> void:
	global_position = s.get("p", global_position)
	rotation.y = float(s.get("y", rotation.y))
	if motion != null:
		motion.net_snapshot(Motion.now_s(), global_position, rotation.y, float(s.get("ts", -1.0)))      # "ts" = the host's own tick time when the sender stamps it
	hp = float(s.get("hp", hp))
	shield = float(s.get("sh", shield))
	crouch = float(s.get("cr", crouch))
	aim_dir = s.get("ad", aim_dir)
	stride = float(s.get("st", stride))
	speed_now = float(s.get("sp", speed_now))
	if motion != null and s.has("lk"):
		var lk := float(s.lk)
		look_dir = Vector3.ZERO if lk > 100.0 else Vector3(-sin(lk), 0.0, -cos(lk))
		raise = float(s.get("rs", raise))
		aim_valid = int(s.get("av", 0)) == 1
		trigger = int(s.get("tr", 0)) == 1
		var vv: Array = s.get("v", [0.0, 0.0])
		velocity = Vector3(float(vv[0]), 0.0, float(vv[1]))
		net_brain_state = String(s.get("bs", ""))
		var fh: Array = s.get("fh", [hit_count, 0.0, 0.0])
		if int(fh[0]) != hit_count:
			hit_count = int(fh[0])
			motion.on_hit(global_position - Vector3(float(fh[1]), 0.0, float(fh[2])) * 5.0)
	if alive and not bool(s.get("al", true)):
		die(-1)
