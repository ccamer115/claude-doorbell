# gpt-6.3-astra | Reasoning: high
## MERGE-02 S1: the soldiers' director. Lives in R23's scene (res://fps/systems/demo.gd adds it when soldiers_m02 is on), owns every
## soldier, the walking grid, the shots in flight and the spacing rule, and ticks them in one fixed order every physics frame so a
## run with the same seed makes the same AI choices (the soldiers' own RNG; no Godot globals).
## The host refs hits: nothing here runs on a client (two seats: clients mirror `net_state()`).
## Everything here is fiction (a video game).
extends Node3D
const SoldierHits := preload("res://fps/soldier_draw/soldier_hits.gd")   # rebuild 6a: queries on the hit layer (32) test soldier boxes here

const Brains := preload("res://fps/v66/brains/brains.gd")   # BRAINTHREADS
const PostsR7V61 := preload("res://fps/v61/r7/posts_r7.gd")   # V61 SHIP-A stand-in (sof_r7_v61)
const B8Rest := preload("res://fps/v58/b8rest_v58.gd")      # V58 ASTRA2: Astra's N07-B8 NPC muzzle / tracer / bolt / contact carriers (b8_npc_v58)
const Cfg := preload("res://fps/merge02/cfg.gd")
const Soldier := preload("res://fps/merge02/soldier.gd")
const Nav := preload("res://fps/merge02/nav.gd")
const HangarCover := preload("res://fps/merge02/hangar_cover.gd")
const HangarV572 := preload("res://fps/merge02/hangar_v572.gd")   # V57_2 HANGAR
const DetV63W := preload("res://fps/v63/determ/loader.gd")   # V63 FIX (warmghost_v63): the warm-up dummies are drawn only
const Troops := preload("res://client/merge02/troops.gd")
const Tactics := preload("res://fps/merge02/tactics.gd")
const Squad := preload("res://fps/merge02/squad.gd")
const Telemetry := preload("res://fps/merge02/telemetry.gd")
const PointsV58 := preload("res://fps/points/points.gd")   # V58 POINTS
const ScoreV64 := preload("res://fps/v64/score/score.gd")   # V64 FEEL2S (score_v64): kill, assist and spot-assist points
const V58 := preload("res://fps/v58/loader.gd")      # V58 SOLDIERS: cover_v58 (near misses suppress)
const FoeFireD := preload("res://fps/v58/foefire_v58.gd")      # V58 FOEFIRE: hits on a player's vehicle, the soldiers' grenades
const CrewV58 := preload("res://fps/v58/crew_v58.gd")   # V58 VEHCREW (crew_ai_v58): crews in the hangar's vehicles
const VehDmg := preload("res://fps/v58/vehdmg_v58.gd")   # V58 VEHDMG (vehdmg_v58): one hit-point pool for every land vehicle
const AmalAirD := preload("res://fps/v68/amalair/amalair.gd")   # V68 AMALAIR (amalair_v68): the Amalgam shoot at aircraft (off: every call returns its input)
const ObjV58 := preload("res://fps/v58/objective_v58.gd")   # V58 MAPSPIRIT: the Spirit hangar's hold point and trench
const NPC60 := preload("res://fps/v58/npc60_v58.gd")   # V58 NPC60: the hangar fight's size (npc60_v58) and the dev slider
const PerfHooksV61 := preload("res://fps/v61/perf/hooks.gd")
const PerfCostV61 := preload("res://fps/v61/perf/soldier_cost.gd")   # V61 PERF (perf_v61): the step cap   # V61 PERF: the recorder's measurement hooks (off in the game)
const FloorWalkV66 := preload("res://fps/v66/floorwalk/floorwalk.gd")
const Cpp := preload("res://fps/v66/cpp/cpp.gd")   # SOLDIERSTORE
const DesFarV66 := preload("res://fps/v66/desert/desfar.gd")   # DESERTMAP (desfar_v66)   # FLOORWALK (spawnsnap_v66, soldierclock30_v66, hitlerp_v66, vehfoot_v66)
const FWLoaderV66 := preload("res://fps/v66/floorwalk/loader.gd")   # FLOORWALK
const VehFootV66 := preload("res://fps/v66/floorwalk/vehfoot.gd")   # FLOORWALK (vehfoot_v66)
const NPC60P := preload("res://fps/v58/npc60_perf_v58.gd")   # V58 NPC60 (npc60_perf_v58): exact savings in the soldiers' step
const GunsFix := preload("res://fps/v58/fixguns_v58.gd")   # V58 FIXGUNS: the switches of the player's round (hull, noise), the regrid zones
const HitFeedV59 := preload("res://fps/v59/feela/hitfeed.gd")   # V59 FEELA HITFEED
const FeelBusF1 := preload("res://fps/v64/feel/feel_bus.gd")   # V64 FEEL1
const SquadMindSetupV59 := preload("res://fps/v59/squadmind/setup.gd")   # V59 L3 (squadmind_v59): the soldiers' proof
const SquadMindUnwedgeV59 := preload("res://fps/v59/squadmind/unwedge.gd")   # V59 L3 (unwedge_all_v59)
const SquadMindV59 := preload("res://fps/v59/squadmind/mind.gd")   # V59 L3 (squadmind_v59)
const MapbObjV59 := preload("res://fps/v59/mapb/objectives.gd")   # V59 MAPB (objectives_v59): the ship's real objectives
const MapbRungV59 := preload("res://fps/v59/mapb/rung.gd")   # V59 MAPB (rungpreset_v59): the rung as a preset

const MASK_SHOT := 1 | 2 | 4 | 32       ## world, the player's body, vehicles, soldiers' hitboxes
const MASK_LOS := 1 | 4                  ## what blocks sight: the world and parked hulls

class PlayerProxy:
	extends RefCounted
	var game: Node
	var team := "unsc"
	var id := -1000
	var is_player := true
	var shots_taken := 0
	const SimEyeP := preload("res://fps/v64/detfix/simeye.gd")      # V64 DETFIX (simeye_v64): the soldiers see the player's tick eye, not the drawn camera
	const FoeFireP := preload("res://fps/v58/foefire_v58.gd")      # V58 FOEFIRE (foe_vehicle_v58): a player seated in a land vehicle is a target; he is where the vehicle is
	const AggroP := preload("res://fps/v66/aggro/aggro.gd")      # J-96 AGGRO (aggro_air_v66): a player in a craft or turret seat is a target too
	var alive: bool:
		get:
			if AggroP.air_alive(game):      # J-96 AGGRO (aggro_air_v66; off: false at once, the lines below decide as before)
				return true
			if FoeFireP.on():      # V58 FOEFIRE
				return FoeFireP.proxy_alive(game)
			return game != null and game.player != null and game.vitals.health > 0.0 and game.possession.mode == "ON_FOOT"
	var global_position: Vector3:
		get:
			var v = FoeFireP.seated_target(game)      # V58 FOEFIRE
			if v != null:
				return v.global_position
			return game.player.global_position
	var velocity: Vector3:
		get:
			var v = FoeFireP.seated_target(game)      # V58 FOEFIRE
			if v != null:
				return v.linear_velocity
			var av68 = AmalAirD.player_air_vel(game)   # V68 AMALAIR (amalair_v68): the craft's velocity while he flies (null off)
			if av68 != null:
				return av68
			return game.player.velocity
	var crouch := 0.0
	func eye_pos() -> Vector3:
		var v = FoeFireP.seated_target(game)      # V58 FOEFIRE
		if v != null:
			return FoeFireP.top(v)
		return SimEyeP.eye(game.player)   # V64 DETFIX (simeye_v64; off = game.player.eye.global_position)
	func chest_pos() -> Vector3:
		var v = FoeFireP.seated_target(game)      # V58 FOEFIRE: the vehicle's middle (the aim point, the grenade's)
		if v != null:
			return FoeFireP.centre(v)
		return game.player.global_position + Vector3(0.0, 1.2, 0.0)
	func head_pos() -> Vector3:
		var v = FoeFireP.seated_target(game)      # V58 FOEFIRE
		if v != null:
			return FoeFireP.top(v)
		return SimEyeP.eye(game.player)   # V64 DETFIX (simeye_v64; off = game.player.eye.global_position)

var game: Node3D
var enabled := false
var include_player := true         ## the harness turns this off so a run is AI against AI
static var autospawn := true       ## the 12 friendly marines appear with the scene (the harness turns this off)
var clock := 0.0
var soldiers: Array = []
var by_id: Dictionary = {}
var next_id := 1
var rng := RandomNumberGenerator.new()
var nav: RefCounted
var bolts: Array = []
var tracers: Array = []
var shot_events: Array = []        ## [time, pos, team, shooter_id]: what soldiers can hear
var kills: Array = []              ## [time, killer_id, victim_id, victim_team, gun]
var player_proxy: RefCounted
var squads: Dictionary = {}
var spawn_queue: Array = []
var deployed: Dictionary = {}
var tactics: RefCounted
var had_hulls := false
var regrid_zones_v58: Array = []   ## V58 FIXGUNS (regrid_hulls_v58): [{pos, r}] of the dev hulls reset() freed, until regrid() has re-probed them
var dev_hulls: Array = []
var recast_queue: Array = []
var tel: RefCounted
var ray_budget := 64
var shot_seq := 0
var tick_count := 0
var seed_used := 0
var stats := {"shots": 0, "hits": 0, "head_hits": 0, "bolts": 0, "kills": 0, "net_registered": 0, "net_noop": 0, "deploy_calls": 0, "deploy_dupes": 0, "spawned": 0, "los_rays": 0, "cover_queries": 0, "nav_ms": 0.0, "player_hits_taken": 0}
## Gauge controls only (tests/merge02/test_ai.gd); never set in the game.
static var control_no_spacing := false
const Spread := preload("res://fps/merge02/spread_v571.gd")
const VehFix := preload("res://fps/v58/vehfix_v58.gd")   # V58 VEHFIX: the shot-only layer of the hangar hulls
const NetBootV67 := preload("res://fps/v67/net/boot.gd")
const RiderFireV68 := preload("res://fps/v68/crewfix/riderfire.gd")
const SqArriveV67 := preload("res://fps/v67/sqarrive/sqarrive.gd")
const DesWalkV66 := preload("res://fps/v66/desert/deswalk.gd")
const SkinFoldV66 := preload("res://fps/v66/skinfold/skinfold.gd")
var spread: RefCounted = Spread.new()      ## V57_1 C2: the bunch watcher (orders, never pushes); idle when the switch is off
var push_events := 0                       ## V57_1 C2 (NOPUSH): position writes between soldiers (the old spacing push), counted always
static var control_no_dupe_guard := false
## spacing measurement (gauges): the closest pair of living soldiers after the relax pass, each tick
var measure_spacing := false
var min_pair_m := 1e9
var spacing_violations := 0
var close_pairs_pre := 0
## logging for the proof tools
var log_on := false
var _net_class: Script = null
const SOLDIER_NET_BASE := 100000    ## MERGE-02 INT: soldiers register with MergeNet as SOLDIER_NET_BASE + their id (the dummy and other FPS entities keep the low ids)
const DamageF6 := preload("res://fps/combat/damage.gd")   # Step 6f: the one damage call
## Gauge control only (tests/merge02/test_int_soldier_net.gd): the pre-INT string id, which MergeNet.register cannot take.
static var control_string_id := false
## MERGE-02_1 N2 (soldiers_net_m021): the host hangar (fps/merge021/host_hangar.gd) sets this; a soldier then registers with MergeNet through it (-> the packed record). Invalid = MERGE-02's registration.
static var net_wrap: Callable = Callable()
## MERGE-02_1 N2: called for every shot a soldier fires: hook(shooter, origin, end_or_velocity, kind, life) with kind 0 = hitscan (end point), 1 = plasma bolt, 2 = heavy plasma bolt
## (velocity, life). The host hangar logs them for the seats' tracers (fps/merge021/shot_log.gd). Invalid = nothing (MERGE-02 exactly).
static var net_shot_hook: Callable = Callable()
## Gauge control only (tests/merge02/test_int_troops.gd): a landing queues no re-probe of the grid round the Spirit.
static var control_no_recast := false
var _net_checked := false
var _tracer_mat: StandardMaterial3D
var _bolt_mat: Dictionary = {}
var tracer_root: Node3D


func setup(g: Node3D, add_hangar_cover := true) -> void:
	game = g
	name = "MergeSoldiers"
	var doc: Dictionary = Cfg.doc()
	seed_used = int(doc.get("seed", 1))
	rng.seed = seed_used
	player_proxy = PlayerProxy.new()
	player_proxy.game = g
	tracer_root = Node3D.new()
	tracer_root.name = "Tracers"
	add_child(tracer_root)
	_tracer_mat = StandardMaterial3D.new()
	_tracer_mat.albedo_color = Color(1.0, 0.85, 0.55)
	_tracer_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_tracer_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	stats.cover_props = HangarCover.build(g, self) if add_hangar_cover else 0
	stats["trench_pieces_v58"] = ObjV58.build_trench(g, self)   # V58 MAPSPIRIT (mapspirit_layout_v58): the trench, Spirit hangar only
	tel = Telemetry.new()
	tel.on = false
	enabled = true
	NPC60.claim(self)   # V58 NPC60 (npc60_v58): the game's hangar fight takes its size (meta npc60_total); every other director keeps today's numbers
	if NPC60.total_of(self) > 0:
		PerfCostV61.cap_on()   # V61 PERF (perf_v61): the game's hangar fight caps the catch-up ticks while it is in the tree (nothing with the switch off)
	Troops.attach(self)
	if autospawn:
		if not SquadMindSetupV59.claim(self):   # V59 L3 (squadmind_v59): the proof builds its own two sides in the Spirit's hangar; off = today
			spawn_friendlies.call_deferred()
			if ObjV58.is_spirit(g):
				SquadMindV59.attach_main(self)   # V60 SQUAD (squadmind_main_v60): the squad brain ADOPTS the ordinary wave's squads as they are made (off: nothing)
	CrewV58.attach(self)   # V58 VEHCREW (crew_ai_v58): the crew manager; with autospawn (the game) it also spawns the vehicles' crews


func ensure_nav() -> void:
	if nav != null and nav.built:
		return
	nav = load("res://fps/v61/floor/nav_factory.gd").make(self, Nav)   # V61 FLOOR (floor_r7_v61): the one place nav is made; off or no r7 = Nav.new() exactly
	nav.build(get_world_3d().direct_space_state, Cfg.doc().nav)
	stats.nav_ms = nav.build_ms
	tactics = Tactics.new()
	if not load("res://fps/v67/navbake/navbake.gd").fill(self, tactics):   # NAVBAKE_V67: the points from a bake when its key matches; nothing unless REACH_NAVBAKE_V67 is on
		tactics.build(get_world_3d().direct_space_state, nav)   # NAVBAKE_V67: the original line (built when there is no matching bake)
		load("res://fps/v67/navbake/navbake.gd").save(self, tactics)   # NAVBAKE_V67: writes the bake when there was none (user://navbake)
	stats.tactics_ms = tactics.build_ms
	stats.tactical_points = tactics.points.size()


## A landed Spirit is cover now (R1 AI-7): re-probe the grid and re-cast the points within 15 m of it.
func on_spirit_landed(centre: Vector3) -> int:
	ensure_nav()
	nav.rebuild_region(get_world_3d().direct_space_state, Cfg.doc().nav, centre, 18.0)
	return tactics.recast_near(get_world_3d().direct_space_state, centre, 15.0)


func emit(id: int, type: String, extra: Dictionary = {}) -> void:
	if tel != null and tel.on:
		tel.event(tick_count, id, type, extra)


## Back to an empty hangar floor for the next gauge scenario (the walking grid and the tactical points stay).
func reset(seed_value: int) -> void:
	CrewV58.reset(self)   # V58 VEHCREW: crews out, the vehicles they moved back on their spawns
	for s in soldiers:
		s.queue_free()
	for b in bolts:
		(b.node as Node).queue_free()
	for t in tracers:
		(t.node as Node).queue_free()
	soldiers.clear()
	by_id.clear()
	squads.clear()
	bolts.clear()
	tracers.clear()
	spawn_queue.clear()
	deployed.clear()
	shot_events.clear()
	kills.clear()
	for h in dev_hulls:
		regrid_zones_v58.append(GunsFix.zone_of(h as Node3D))
		(h as Node).queue_free()
	dev_hulls.clear()
	recast_queue.clear()
	if tactics != null:
		tactics.reserved.clear()
	next_id = 1
	clock = 0.0
	tick_count = 0
	shot_seq = 0
	seed_used = seed_value
	min_pair_m = 1e9
	spacing_violations = 0
	close_pairs_pre = 0
	tel.rows.clear()
	for k in ["shots", "hits", "head_hits", "bolts", "kills", "spawned", "los_rays", "deploy_calls", "deploy_dupes", "player_hits_taken"]:
		stats[k] = 0
	for mk in ["hold_v58", "hold_goal_v58", "hold_lane_v58"]:   # V58 MAPSPIRIT: the hold point's count starts again
		if has_meta(mk):
			remove_meta(mk)
	MapbObjV59.reset(self)   # V59 MAPB (objectives_v59): the objectives are whole again for the next scenario


## After a reset the freed dev hulls are gone: put the grid and the tactical points back as they were without them.
func regrid() -> void:
	if nav != null and nav.built and had_hulls:
		for z in regrid_zones_v58:
			nav.rebuild_region(get_world_3d().direct_space_state, Cfg.doc().nav, z.pos, float(z.r))
		regrid_zones_v58.clear()
		tactics.build(get_world_3d().direct_space_state, nav)
		had_hulls = false
	regrid_zones_v58.clear()   # V58 FIXGUNS: whatever the grid did or did not need, the zones are spent


## ---- spawning ----------------------------------------------------------------------------------------------------

func spawn(type_id: String, gun_id: String, pos: Vector3, yaw: float, squad_id: String = "", as_leader := false) -> Node:
	var asked_v61 := pos
	pos = PostsR7V61.place(pos, get_world_3d())
	if nav != null and nav.get("desert_v66") == true:   # DESERTMAP: spawns typed for a flat floor (y 0.05) stand on the desert's ground, off cliffs and rocks
		pos = DesWalkV66.snap_spawn(nav, pos)
	load("res://fps/v69/idclash/idclash.gd").free_id(self)   # IDCLASH_V69: never an id still in by_id (off: next_id as it is)
	var s := Soldier.new()
	add_child(s)
	SkinFoldV66.spawn_hint(squad_id, as_leader)   # J-122 RANK: the rank mix reads the squad and the leader flag as the model is chosen in setup (two writes; nothing else)
	var ok: bool = s.setup(self, next_id, type_id, gun_id, pos, yaw)
	if not ok:
		s.queue_free()
		return null
	next_id += 1
	s.squad = squad_id
	if pos != asked_v61:   # V61 SHIP-A: the caller's brain.post (set to the asked place right after this call) follows the soldier, one frame later
		PostsR7V61.fix_post.call_deferred(s, asked_v61, pos)
	soldiers.append(s)
	by_id[s.id] = s
	stats.spawned += 1
	if squad_id != "":
		if not squads.has(squad_id):
			var sq: RefCounted = Squad.new()
			sq.setup(self, squad_id, s.team)
			squads[squad_id] = sq
		var sqd: RefCounted = squads[squad_id]
		sqd.members.append(s.id)
		sqd.initial = sqd.members.size()
		if as_leader or sqd.leader_id == -1:
			if as_leader:
				sqd.leader_id = s.id
				s.role = "leader"
		s.brain.squad = sqd
	return s


## A scripted target for the gauges: no brain, hp never drops, moves by `script_vel`. Hits on it are still logged.
func spawn_dummy(team: String, type_id: String, pos: Vector3, yaw: float, crouched := false) -> Node:
	var gun_id := String((Cfg.doc().types[type_id].guns as Array)[0])
	load("res://fps/v69/idclash/idclash.gd").free_id(self)   # IDCLASH_V69: never an id still in by_id (off: next_id as it is)
	var s := Soldier.new()
	add_child(s)
	var ok: bool = s.setup(self, next_id, type_id, gun_id, pos, yaw, true)
	if not ok:
		s.queue_free()
		return null
	next_id += 1
	s.team = team            # a dummy plays either side whatever its body says
	s.role = "dummy"
	s.invulnerable = true
	s.crouch_goal = 1.0 if crouched else 0.0
	soldiers.append(s)
	by_id[s.id] = s
	return s


## 12 friendly UNSC soldiers at their posts, two squads of six, a sergeant leads each (R-T17-17, G9, R1 AI-13)
func spawn_friendlies() -> Array:
	if MapbRungV59.L.rung_on():   # V59 MAPB (rungpreset_v59): the rung's preset puts the UNSC squads (else today's alpha and bravo below)
		return MapbRungV59.spawn(self)
	var doc: Dictionary = Cfg.doc()
	var fp: Dictionary = doc.friendly_posts
	var made: Array = []
	var loadout: Array = doc.loadouts.unsc_marine
	var k := 0
	for sq in fp.squads:
		var p: Array = HangarV572.marine_post(String(sq.id), sq.post)   # V57_2 HANGAR: posts beside the gunner chairs (hangar_layout_v572)
		var yaw := deg_to_rad(float(sq.facing_deg))
		var first := true
		for off in sq.offsets:
			if NPC60.marine_cap(self) >= 0 and k >= NPC60.marine_cap(self):   # V58 NPC60: a small fight has fewer Marines than alpha and bravo
				break
			var pos := Vector3(float(p[0]) + float(off[0]), 0.05, float(p[1]) + float(off[1]))
			var s: Node = spawn(String(sq.type), String(loadout[k % loadout.size()]), pos, yaw, String(sq.id), first)
			if s != null:
				s.brain.post = pos
				s.brain.post_facing = Vector3(-sin(yaw), 0.0, -cos(yaw))
				made.append(s)
			first = false
			k += 1
	made.append_array(NPC60.extra_marines(self))   # V58 NPC60: the Marines past alpha and bravo (none when the lane is idle)
	return made


## Dev path (no lane D needed): a "landed Spirit" at a dev slot opens its clamshells through the real hand-off.
func dev_land_spirit(slot: int, spirit_uid = "dev_spirit") -> void:
	var slots: Dictionary = HangarV572.dev_slots(Cfg.doc().dev_spirit_slots)   # V57_2 HANGAR: the dev Spirits land on the landing slots (hangar_layout_v572)
	var sl: Dictionary = slots[str(slot)]
	var base := Vector3(float(sl.pos[0]), float(sl.pos[1]), float(sl.pos[2]))
	var exits: Array = []
	# the landed hull is an invisible box here (lane D draws the real R10): cover and an obstacle, re-gridded a frame later
	var hm: Dictionary = slots.hull_m
	var body := StaticBody3D.new()
	body.name = "DevSpirit_%s_%d" % [str(spirit_uid), slot]
	body.collision_layer = 1
	body.collision_mask = 0
	var shape := BoxShape3D.new()
	shape.size = Vector3(float(hm.length), float(hm.height), float(hm.width))
	var cs := CollisionShape3D.new()
	cs.shape = shape
	body.add_child(cs)
	add_child(body)
	body.position = base + Vector3(0.0, float(hm.height) * 0.5, 0.0)
	dev_hulls.append(body)
	recast_queue.append({"t": clock + 0.1, "pos": base})
	for off in slots.exit_offsets:
		var o := Vector3(float(off[0]), 0.0, float(off[1]))
		# a trooper steps out facing toward the hangar floor (+Z)
		exits.append(Transform3D(Basis.looking_at(Vector3(0.0, 0.0, 1.0), Vector3.UP), base + o))
	Troops.deploy(spirit_uid, slot, exits)


func deploy_covenant(spirit_uid, slot: int, exits: Array) -> int:
	stats.deploy_calls += 1
	var key := "%s|%d" % [str(spirit_uid), slot]
	if deployed.has(key) and not control_no_dupe_guard:
		stats.deploy_dupes += 1
		return 0
	deployed[key] = true
	# MERGE-02 INT (seam 1): a landed Spirit is cover from now on (R1 AI-7): re-probe the grid round it, once per Spirit, at the mean of the exits.
	# Queued like the dev path's own entry (a recast already queued within 1 m is not doubled).
	if not exits.is_empty() and not control_no_recast:
		var csum := Vector3.ZERO
		for ex0 in exits:
			csum += (ex0 as Transform3D).origin if ex0 is Transform3D else (ex0 as Vector3)
		var centre: Vector3 = csum / float(exits.size())
		var queued := false
		for rq in recast_queue:
			if (rq.pos as Vector3).distance_to(centre) < 1.0:
				queued = true
		if not queued:
			recast_queue.append({"t": clock + 0.1, "pos": centre})
	var doc: Dictionary = Cfg.doc()
	var per: Dictionary = doc.covenant_per_spirit
	var roster: Array = []
	for i in int(per.elites):
		roster.append("cov_elite")
	for i in int(per.grunts):
		roster.append("cov_grunt")
	for i in int(per.get("jackals", 0)):
		roster.append("cov_jackal")
	roster = MapbRungV59.roster(roster)   # V59 MAPB (rungpreset_v59): the rung's boarders per Spirit (else unchanged)
	roster = NPC60.cov_roster(self, roster, slot)   # V58 NPC60: this Spirit's share of the fight's size (today's roster when the lane is idle)
	var squad_id := "cov_%s_%d" % [str(spirit_uid), slot]
	var count := 0
	var seen := {}
	# the goal: the middle of the living UNSC (or the hangar's middle)
	var goal := Vector3(-130.0, 0.0, -10.0)
	var n := 0
	var sum := Vector3.ZERO
	for o in soldiers:
		if o.alive and o.team == "unsc":
			sum += o.global_position
			n += 1
	if n > 0:
		goal = sum / float(n)
	goal = ObjV58.cov_goal(self, goal, squad_id)   # V58 MAPSPIRIT (hold_point_v58): the squad attacks the hold point (Spirit hangar only; else unchanged)
	goal = MapbObjV59.cov_goal(self, goal, squad_id)   # V59 MAPB (objectives_v59): the squad goes for a live objective instead (else unchanged)
	for i in roster.size():
		var tid: String = roster[i]
		var lo: Array = doc.loadouts[tid]
		var k: int = int(seen.get(tid, 0))
		seen[tid] = k + 1
		var ex = exits[i % maxi(1, exits.size())] if not exits.is_empty() else Transform3D(Basis.IDENTITY, Vector3(-120, 0, -110))
		var pos: Vector3 = ex.origin if ex is Transform3D else (ex as Vector3)
		var yaw := 0.0
		if ex is Transform3D:
			yaw = atan2(-(ex as Transform3D).basis.z.x, -(ex as Transform3D).basis.z.z)
		var y_v61 := (pos.y + 0.05) if PostsR7V61.OneLoader.r7_on() else 0.05   # V61 SHIP-A (sof_r7_v61): the boarders step out at the Spirit's own deck (r7's gate throat is 119 m up); 0.05 when OFF (V60)
		spawn_queue.append({"t": clock + 0.45 * i, "type": tid, "gun": String(lo[k % lo.size()]), "pos": Vector3(pos.x, y_v61, pos.z), "yaw": yaw, "squad": squad_id, "leader": i == 0, "goal": goal})
		count += 1
	NPC60.note_deploy(self, spirit_uid, slot, exits, squad_id, goal, count)   # V58 NPC60: remembered so the slider can top this Spirit up
	return count



## ---- queries the brains use ---------------------------------------------------------------------------------------

func enemies_of(team: String) -> Array:
	var ck := "%s|%d|%d|%d" % [team, tick_count, int(stats.get("kills", 0)), int(stats.get("spawned", 0))]
	if _enemy_cache_key.get(team, "") == ck:
		return _enemy_cache[team]
	var lst: Array = _enemies_of_build(team)
	_enemy_cache[team] = lst
	_enemy_cache_key[team] = ck
	return lst


var _enemy_cache: Dictionary = {}
var _enemy_cache_key: Dictionary = {}


func _enemies_of_build(team: String) -> Array:
	var out: Array = []
	for s in soldiers:
		if s.alive and s.team != team:
			out.append(s)
	out.append_array(NetBootV67.net_enemies(team))   # NET_V67: the host's proxies of the joiners' bodies are targets too ([] off)
	out.append_array(AmalAirD.enemies(self, team))   # V68 AMALAIR (amalair_v68): NPC-flown MAD craft are Amalgam targets ([] off)
	out.append_array(load("res://fps/v68/fortturret/fortturret.gd").ai_targets(game, team))   # Step 4.2b: the fortress turrets are the Amalgam's targets ([] for unsc or none built)
	if team == "cov" and include_player and player_proxy.alive:
		out.append(player_proxy)
	return out


func allies_of(s: Node) -> Array:
	var out: Array = []
	for o in soldiers:
		if o != s and o.alive and o.team == s.team:
			out.append(o)
	return out


func los(a: Vector3, b: Vector3, exclude: Array = []) -> bool:
	stats.los_rays += 1
	var q := PhysicsRayQueryParameters3D.create(a, b, MASK_LOS)
	return get_world_3d().direct_space_state.intersect_ray(q).is_empty()


func is_target_alive(t) -> bool:
	return t != null and (t.alive if t.get("alive") != null else false)


func target_by_id(tid: int):
	if tid >= AmalAirD.AIR_BASE:   # V68 AMALAIR (amalair_v68): an NPC MAD craft's proxy (none are made while off)
		return AmalAirD.proxy(tid)
	if tid <= -2000:   # NET_V67: a joiner's body (its proxy's id is -2000 - net id)
		return NetBootV67.net_target(tid)   # NET_V67
	if tid <= -1100 and tid > -1200:   # Step 4.2b: a fortress turret (id -1100 - index)
		return load("res://fps/v68/fortturret/fortturret.gd").ai_target(game, tid)
	if tid == -1000:
		return player_proxy
	return by_id.get(tid)


## Best cover against `threat` for soldier s, within `max_dist` of s. Returns {} or {cell, pos, hide_pos, peek_pos, stand_peek}.
## ---- shots -------------------------------------------------------------------------------------------------------

func _shot_exclusions(shooter: Node) -> Array[RID]:
	var ex: Array[RID] = []
	for hb in shooter.hitboxes:
		ex.append(hb.get_rid())
	if shooter.team == "unsc" and game.player != null:
		ex.append(game.player.get_rid())
	RiderFireV68.shot_exclusions(shooter, ex)   # V68 CREWFIX (riderfire_v68): a rider's round leaves the vehicle he rides (off: nothing added)
	return ex


func fire_shot(shooter: Node, origin: Vector3, dir: Vector3, spec: Dictionary) -> void:
	stats.shots += 1
	shot_seq += 1
	var sid := shot_seq
	if not shooter.silent:
		shot_events.append([clock, origin, shooter.team, shooter.id])
	emit(shooter.id, "shot", {"muzzle": origin, "aim": spec.get("aim", origin + dir * 10.0), "target": spec.get("target", -1), "friend_in_line": bool(spec.get("friend_in_line", false)), "gun": String(spec.gun), "shot": sid})
	if shot_events.size() > 80:
		shot_events.pop_front()
	if game != null and game.get("audio") != null and not shooter.silent:
		game.audio.play_gun(String(spec.gun), origin, FeelBusF1.gun_db(self, shooter, origin, dir, -6.0))   # V64 FEEL1 (threat mix; -6 = play_gun's default). V58 WORLD (fps_sounds_v58): the gun's library sound at the muzzle
	var rng_range: float = shooter.weapon.range_m() * 1.6
	if String(spec.kind) == "hitscan":
		var q := PhysicsRayQueryParameters3D.create(origin, origin + dir * rng_range, MASK_SHOT | VehFix.shot_mask(), _shot_exclusions(shooter))   # V58 VEHFIX
		var hit: Dictionary = SoldierHits.ray(get_world_3d().direct_space_state, q)
		var end: Vector3 = origin + dir * rng_range if hit.is_empty() else hit.position
		if net_shot_hook.is_valid():
			net_shot_hook.call(shooter, origin, end, 0, 0.0)
		var b8 = B8Rest.get_for(game)      # V58 ASTRA2 (b8_npc_v58): Astra's tracer and muzzle carrier when they bind, else the box tracer and the flash quad
		if b8 == null or not b8.npc_tracer(origin, end):
			_tracer(origin, end, Color(1.0, 0.82, 0.5))
		_flash(shooter, false, String(spec.gun), origin, dir)
		_near_miss(shooter, origin, end, 0.25, hit)
		if not hit.is_empty():
			_resolve_hit(shooter, hit, float(spec.damage), String(spec.gun), false, sid)
	else:
		stats.bolts += 1
		if net_shot_hook.is_valid():
			net_shot_hook.call(shooter, origin, dir * float(spec.speed), 2 if bool(spec.heavy) else 1, float(spec.life))
		_flash(shooter, true, String(spec.gun), origin, dir)
		var col := Color(String(spec.colour))
		bolts.append({"pos": origin, "vel": dir * float(spec.speed), "damage": float(spec.damage), "life": float(spec.life), "shooter": shooter, "gun": String(spec.gun), "heavy": bool(spec.heavy), "colour": col, "shot": sid, "node": _bolt_node(col, bool(spec.heavy), String(spec.gun))})


## V58 SOLDIERS S2: an enemy of the shooter that the shot passes within 1.5 m of (and did not hit) is suppressed: this is what flushes a soldier out of cover.
func _near_miss(shooter: Node, a: Vector3, b: Vector3, amount: float, hit: Dictionary) -> void:
	FeelBusF1.enemy_path(self, shooter, a, b, hit)   # V64 FEEL1: near-miss whoosh past the player (reads only)
	if not is_instance_valid(shooter):
		return
	if NPC60P.near_miss(self, shooter, a, b, amount, hit):   # V58 NPC60 (npc60_perf_v58): the same answer from a 4 m grid instead of every soldier
		return
	var victim: Node = null
	if not hit.is_empty() and hit.collider != null and (hit.collider as Object).has_meta("m02_soldier"):
		victim = (hit.collider as Object).get_meta("m02_soldier")
	var ab: Vector3 = b - a
	var len2: float = maxf(ab.length_squared(), 0.0001)
	for o in soldiers:
		if o == shooter or o == victim or not o.alive or o.team == shooter.team or o.brain == null:
			continue
		var c: Vector3 = o.global_position + Vector3(0.0, 1.0, 0.0)
		var t: float = clampf((c - a).dot(ab) / len2, 0.0, 1.0)
		if (a + ab * t).distance_squared_to(c) < 2.25:
			o.brain.on_near_miss(amount)


func _flash(shooter: Node, plasma: bool, gun: String = "", dir_origin: Vector3 = Vector3.ZERO, dir: Vector3 = Vector3.ZERO) -> void:
	if game.fx == null:
		return
	var p: Vector3 = shooter.muzzle_drawn_pos() if shooter.has_method("muzzle_drawn_pos") else shooter.muzzle_pos()      # V58 DETERM: the flash on the drawn gun (the sim's muzzle may be a few cm away)
	var b8 = B8Rest.get_for(game) if gun != "" else null      # V58 ASTRA2 (b8_npc_v58): her muzzle carrier replaces the flash quad; the light stays
	var carrier: bool = b8 != null and b8.npc_muzzle(shooter.id, gun, dir_origin, dir, plasma)
	if plasma:
		if not carrier:
			game.fx.stamp("plasma_muzzle", p, 0.5, 0.07, Color(0.6, 0.8, 1.0, 0.85))
		game.fx.flash_light(p, Color("9acbff"), 4.0, 0.6, 0.07)
	else:
		if not carrier:
			game.fx.stamp("pd_muzzle", p, 0.7, 0.05, Color(1.0, 0.85, 0.6, 0.8))
		if stats.shots % 3 == 0:
			game.fx.flash_light(p, Color("ffb866"), 4.0, 0.7, 0.05)


func _resolve_hit(shooter: Node, hit: Dictionary, damage: float, gun: String, plasma: bool, sid: int = -1) -> void:
	var col: Object = hit.collider
	if col != null and col.has_meta("m02_soldier"):
		var victim: Node = col.get_meta("m02_soldier")
		if not victim.alive:
			return
		if CrewV58.enclosed_hit(self, victim, damage, shooter):   # V58 VEHCREW: a crewman inside a closed vehicle (the tanks): the round wears the hull pool, not him
			return
		# friendly fire is ON (R1 AI-10 counts friendly hits): the round hits whoever is in the way
		var part := String(col.get_meta("part"))
		var dealt: float = victim.take_damage(damage, part, shooter.global_position, shooter.id, gun, sid)
		shooter.damage_dealt += dealt
		stats.hits += 1
		if part == "head":
			stats.head_hits += 1
		return
	if col == game.player:
		if shooter.team == "cov":
			damage = FeelBusF1.player_hit(self, shooter, damage, plasma)   # V64 FEEL1: the player's shield (feelshield_v64) takes it first; the damage indicator
		if shooter.team == "cov" and DamageF6.player_hit(game, damage, "Plasma" if plasma else "Rifle fire", "foot", "plasma" if plasma else "bullet"):   # Step 6f-2
			stats.player_hits_taken += 1
		return
	if col != null and VehDmg.soldier_round(self, col, damage, shooter, plasma, int(hit.get("shape", -1)), hit.get("position", Vector3.INF)):   # V67 GEARDMG: + the hit point   # V66 CRASH: + the hit piece (craft zones)   # V58 VEHDMG (vehdmg_v58): a round on any land vehicle wears its hit points (the spark below still draws); replaces the two pools below while on
		pass
	elif col != null and CrewV58.hull_hit(self, col, damage, shooter):   # V58 VEHCREW: an enemy round on a crewed vehicle's hull wears its hull pool (the spark below still draws)
		stats["crew_hull_hits_v58"] = int(stats.get("crew_hull_hits_v58", 0)) + 1
	elif col != null and shooter.team == "cov" and FoeFireD.vehicle_hit(game, col, damage, false, "Plasma" if plasma else "Rifle fire"):      # V58 FOEFIRE: a hit on the vehicle the player sits in wears its hull (the spark below still draws)
		stats["veh_hits_v58"] = int(stats.get("veh_hits_v58", 0)) + 1
	if game.fx != null:
		game.fx.impact(hit.position, hit.normal, plasma, true)
		var b8 = B8Rest.get_for(game)      # V58 ASTRA2 (b8_npc_v58): Astra's contact carrier where an NPC shot really hit the world (the source sparks, smoke, light and scorch stay)
		if b8 != null:
			b8.npc_impact(hit.position, hit.normal, plasma)


func _tracer(a: Vector3, b: Vector3, colour: Color) -> void:
	if game != null and game.get("fx") != null and game.fx.has_method("tracer_j50") and game.fx.tracer_j50(a, a + (b - a).normalized() * minf(a.distance_to(b), 90.0), _tracer_mat.albedo_color, 0.045, 0.012):   # J-20261128-50: the box tracer as one streak (same warm colour as the box; REACH_UNFLAT_J50=off = the box)
		return
	var node := MeshInstance3D.new()
	var box := BoxMesh.new()
	var length := minf(a.distance_to(b), 90.0)
	box.size = Vector3(0.012, 0.012, maxf(length, 0.1))
	node.mesh = box
	node.material_override = _tracer_mat
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	tracer_root.add_child(node)
	var d := (b - a).normalized()
	node.global_position = a + d * length * 0.5
	var up := Vector3.RIGHT if absf(d.dot(Vector3.UP)) > 0.98 else Vector3.UP
	node.global_basis = Basis.looking_at(d, up)
	tracers.append({"node": node, "left": 0.045})
	while tracers.size() > 64:
		(tracers.pop_front().node as Node).queue_free()


func _bolt_node(colour: Color, heavy: bool, gun: String = "") -> Node3D:
	var b8 = B8Rest.get_for(game) if gun != "" else null      # V58 ASTRA2 (b8_npc_v58): Astra's bolt carrier on the real projectile; the sphere stays when it does not bind
	if b8 != null:
		var carrier: Node3D = b8.bolt_node(gun, heavy)
		if carrier != null:
			tracer_root.add_child(carrier)
			return carrier
	var node := MeshInstance3D.new()
	var m := SphereMesh.new()
	m.radius = 0.16 if heavy else 0.07
	m.height = m.radius * 2.0
	node.mesh = m
	var mat := StandardMaterial3D.new()
	mat.albedo_color = colour
	mat.emission_enabled = true
	mat.emission = colour
	mat.emission_energy_multiplier = 3.0
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	node.material_override = mat
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	tracer_root.add_child(node)
	return node


func _update_bolts(dt: float) -> void:
	for i in range(bolts.size() - 1, -1, -1):
		var b: Dictionary = bolts[i]
		var a: Vector3 = b.pos
		var e: Vector3 = a + (b.vel as Vector3) * dt
		if not is_instance_valid(b.shooter) and SqArriveV67.bolt_orphan(self, bolts, i, dt):   # SQARRIVE_V67: a freed shooter (off: false)
			continue   # SQARRIVE_V67
		var shooter: Node = b.shooter
		var ex: Array[RID] = _shot_exclusions(shooter) if is_instance_valid(shooter) else ([] as Array[RID])
		var q := PhysicsRayQueryParameters3D.create(a, e, MASK_SHOT | VehFix.shot_mask(), ex)   # V58 VEHFIX
		var hit: Dictionary = SoldierHits.ray(get_world_3d().direct_space_state, q)
		b.life -= dt
		_near_miss(shooter, a, hit.position if not hit.is_empty() else e, 0.12, hit)
		if not hit.is_empty():
			_resolve_hit(shooter, hit, float(b.damage), String(b.gun), true, int(b.get("shot", -1)))
			if game.fx != null:
				game.fx.stamp("plasma_muzzle", hit.position, 0.9 if b.heavy else 0.5, 0.12, Color(0.6, 0.8, 1.0, 0.8))
			(b.node as Node).queue_free()
			bolts.remove_at(i)
		elif b.life <= 0.0:
			(b.node as Node).queue_free()
			bolts.remove_at(i)
		else:
			b.pos = e
			(b.node as Node3D).global_position = e
			if game.fx != null:
				game.fx.stamp("plasma_muzzle", e, 0.55 if b.heavy else 0.28, 0.05, Color(0.6, 0.8, 1.0, 0.7))


## the player's own rifle (fps/weapons/rifle.gd) found a soldier's body part
func player_hit(collider: Object, _at: Vector3) -> void:
	var victim: Node = collider.get_meta("m02_soldier")
	if victim == null or not victim.alive or victim.team == "unsc":
		return     # no friendly fire on the marines
	if victim.team == "cov": # V58 BODYFIX (play note 5): every gun that damages through here (the vehicle guns, the legacy rifle) draws the hit marker; read before the hit can kill
		game.get_tree().call_group("hitmark_v572", "show_hit", String(collider.get_meta("part", "")))
	if CrewV58.enclosed_hit(self, victim, VehDmg.gun_raw("player_rifle_default"), player_proxy): # V58 FIXGUNS (player_hull_v58, C2-01): a crewman inside a closed vehicle: the round wears the hull pool, as an NPC round does
		if HitFeedV59.count_hull_round():   # V59 FEELA HITFEED: a round the hull took is no hit on the soldier (H3-6's 150 counted hits)
			stats.hits += 1
		return
	var dmg: float = float(Cfg.doc().player_rifle_vs_soldier.damage)
	victim.take_damage(dmg, String(collider.get_meta("part")), game.player.global_position, -1000, "player_rifle")
	stats.hits += 1


## V58 FIXGUNS (player_noise_v58, C1-02): the player fired from `origin` and the round went to `end` (hit = the ray's result, {} when only the sound is wanted).
## The soldiers HEAR it (shot_events, the list the brains read) and the ones it passes near are suppressed (_near_miss's answer: brain.on_near_miss), as for a soldier's shot.
func player_shot(origin: Vector3, end: Vector3, hit: Dictionary, with_event: bool = true) -> void:
	FeelBusF1.on_player_shot(self, origin, end, hit)   # V64 FEEL1: miss / near-miss ShotResult
	var last = shot_events.back() if not shot_events.is_empty() else null
	if with_event and (last == null or not (is_equal_approx(float(last[0]), clock) and int(last[3]) == -1000 and last[2] == "unsc")):   # one event per clock tick (a shotgun's pellets, the Kerel's own append)
		shot_events.append([clock, origin, "unsc", -1000])
		if shot_events.size() > 80:
			shot_events.pop_front()
	var victim: Node = null
	if not hit.is_empty() and hit.collider != null and (hit.collider as Object).has_meta("m02_soldier"):
		victim = (hit.collider as Object).get_meta("m02_soldier")
	var ab: Vector3 = end - origin
	var len2: float = maxf(ab.length_squared(), 0.0001)
	for o in soldiers:
		if o == victim or not o.alive or o.team == "unsc" or o.brain == null:
			continue
		var c: Vector3 = o.global_position + Vector3(0.0, 1.0, 0.0)
		var t: float = clampf((c - origin).dot(ab) / len2, 0.0, 1.0)
		if (origin + ab * t).distance_squared_to(c) < 2.25:
			o.brain.on_near_miss(0.25)


## ---- death, spacing, the tick -------------------------------------------------------------------------------------

func on_death(victim: Node, killer_id: int) -> void:
	stats.kills += 1
	FeelBusF1.on_death(self, victim, killer_id)   # V64 FEEL1: the kill feed
	PointsV58.on_soldier_death(self, victim, killer_id)   # V58 POINTS: the earn hook (fps/points/points.gd)
	ScoreV64.on_death(self, victim, killer_id)   # V64 FEEL2S (score_v64)
	kills.append([clock, killer_id, victim.id, victim.team, ""])
	if tactics != null:
		tactics.release(victim.id)
		if victim.brain != null and float(victim.brain.wedge_block_until_v58) > 0.0:   # V58 FIXLATE (cover_wedge_v58): a point it was holding out of the queries is freed with it
			tactics.release(victim.brain.WEDGE_BLOCK_SID - victim.id)
	emit(victim.id, "death", {"killer": killer_id, "team": victim.team, "squad": String(victim.squad), "role": victim.role})
	var k = by_id.get(killer_id)
	if k != null:
		k.kills += 1
	var sq = squads.get(String(victim.squad))
	if sq != null:
		sq.on_member_death(self, victim)


func _relax_spacing() -> void:
	var min_d: float = float(Cfg.doc().spacing.min_m)
	var live: Array = []
	for s in soldiers:
		if s.alive:
			live.append(s)
	if measure_spacing:
		for i in range(live.size()):
			for j in range(i + 1, live.size()):
				if (live[i].global_position as Vector3).distance_squared_to(live[j].global_position) < min_d * min_d:
					close_pairs_pre += 1
	if not control_no_spacing and Spread.pushes_on():      # V57_1 C2: with soldier_spread_v571 on there is no push at all
		_relax_pairs(live, min_d)
	if measure_spacing:
		var worst := 1e9
		for i in range(live.size()):
			for j in range(i + 1, live.size()):
				worst = minf(worst, Vector2(live[i].global_position.x - live[j].global_position.x, live[i].global_position.z - live[j].global_position.z).length())
		min_pair_m = minf(min_pair_m, worst)
		if worst < min_d - 0.05:
			spacing_violations += 1


func _relax_pairs(live: Array, min_d: float) -> void:
	var host: Array = []
	for s in live:
		if not s.net_proxy:      # a client's mirrors are placed by the host's state, never nudged here
			host.append(s)
	live = host
	for it in 2:
		for i in range(live.size()):
			var a: Node = live[i]
			for j in range(i + 1, live.size()):
				var b: Node = live[j]
				var dx: float = b.global_position.x - a.global_position.x
				var dz: float = b.global_position.z - a.global_position.z
				var d2: float = dx * dx + dz * dz
				if d2 >= min_d * min_d:
					continue
				var d: float = sqrt(d2)
				var push: float = (min_d - d) * 0.5 + 0.002
				var nx := 1.0
				var nz := 0.0
				if d > 0.0001:
					nx = dx / d
					nz = dz / d
				else:
					var ang: float = float((a.id * 7 + b.id * 13) % 360) * PI / 180.0
					nx = cos(ang)
					nz = sin(ang)
				var pa: Vector3 = a.global_position - Vector3(nx, 0.0, nz) * push
				var pb: Vector3 = b.global_position + Vector3(nx, 0.0, nz) * push
				var fa: bool = nav == null or nav.is_free_pos(pa)
				var fb: bool = nav == null or nav.is_free_pos(pb)
				if fa or fb:
					push_events += 1
				if fa and fb:
					a.global_position = pa
					b.global_position = pb
				elif fa:
					a.global_position = a.global_position - Vector3(nx, 0.0, nz) * push * 2.0
				elif fb:
					b.global_position = b.global_position + Vector3(nx, 0.0, nz) * push * 2.0


func _physics_process(dt: float) -> void:
	if not enabled or game == null or game.paused:
		return
	if _warm_v572 >= 0:
		_warm_step_v572()
	var t0 := Time.get_ticks_usec()
	step(dt)
	var du := Time.get_ticks_usec() - t0      # MERGE-02_1 N2: what the director's own step cost (the host hangar prints it: how much of the physics frame is the soldiers)
	stats["step_us_sum"] = int(stats.get("step_us_sum", 0)) + du
	stats["step_us_max"] = maxi(int(stats.get("step_us_max", 0)), du)
	stats["step_n"] = int(stats.get("step_n", 0)) + 1


## V57_2 HANGAR B3 (soldierwarm_v572): the first time each soldier type is drawn (and the first hit tint), the renderer builds shaders and uploads its meshes: 250-700 ms stalls in the
## middle of the first firefight (measured: three of them in the first minute; with the fx batch warm-up (effects.gd, fxwarm_v572) and this, none over 100 ms). So one dummy of every
## type is drawn three metres in front of the camera (full size: a tiny one is not drawn), tinted for a few frames, then removed, shortly after the hangar's walking grid is ready. Real windows only (headless
## runs and the host process draw nothing, so they skip it and their soldier ids are unchanged).
var _warm_v572 := 0                         ## physics frames since the grid was ready; -1 = done or off
var _warm_nodes_v572: Array = []

func _warm_step_v572() -> void:
	if not HangarV572.on("soldierwarm_v572") or DisplayServer.get_name() == "headless" or net_wrap.is_valid():
		_warm_v572 = -1
		return
	if game.get("player") == null or nav == null:
		return                               # not ready yet: wait
	_warm_v572 += 1
	if _warm_v572 == 30:
		var eye: Camera3D = game.player.eye
		var ghost: bool = true # V63 FIX
		var k := 0
		for tid in (Cfg.doc().types as Dictionary).keys():
			var pos: Vector3 = eye.global_position - eye.global_basis.z * 3.0 + eye.global_basis.x * (float(k) * 0.9 - 1.8)
			pos.y = game.player.global_position.y
			var sd: Node = _warm_ghost_v63("cov" if String(tid).begins_with("cov") else "unsc", String(tid), pos, -(100000 + k)) if ghost else spawn_dummy("cov" if String(tid).begins_with("cov") else "unsc", String(tid), pos, 0.0)   # V63 FIX (warmghost_v63)
			if sd != null:
				_warm_nodes_v572.append(sd)
			k += 1
		stats["warm_v572"] = _warm_nodes_v572.size()
	elif _warm_v572 == 34:
		for sd in _warm_nodes_v572:
			sd._tint(true)
	elif _warm_v572 == 38:
		for sd in _warm_nodes_v572:
			sd._tint(false)
	elif _warm_v572 == 42:
		for sd in _warm_nodes_v572:
			soldiers.erase(sd)
			by_id.erase(sd.id)
			sd.queue_free()
		_warm_nodes_v572.clear()
		_warm_v572 = -1


## V63 FIX (warmghost_v63, S-2026-11-24-V63): a warm-up dummy that only the renderer sees. Never in soldiers / by_id (no brain sees it, shares a belief of it,
## targets it or hears it), takes no soldier id (next_id is unchanged, so every later soldier's id and random stream match a headless run), has no collision
## (no sight, shot, body or player ray meets it) and does no processing (its drawn rest pose and tint are all the renderer needs). Off = spawn_dummy (V57_2):
## a real dummy soldier for 12 physics frames, which windowed play's brains saw at ~0.48 s (CHK-DETERM card 1: headless and windowed split there).
func _warm_ghost_v63(team: String, type_id: String, pos: Vector3, gid: int) -> Node:
	var gun_id := String((Cfg.doc().types[type_id].guns as Array)[0])
	var s := Soldier.new()
	add_child(s)
	var ok: bool = s.setup(self, gid, type_id, gun_id, pos, 0.0, true)
	if not ok:
		s.queue_free()
		return null
	s.team = team
	s.role = "dummy"
	s.invulnerable = true
	s.process_mode = Node.PROCESS_MODE_DISABLED
	_unhit_v63(s)
	return s


func _unhit_v63(n: Node) -> void:
	if n is CollisionObject3D:
		(n as CollisionObject3D).collision_layer = 0
		(n as CollisionObject3D).collision_mask = 0
	for c in n.get_children():
		_unhit_v63(c)


## One fixed step. The harness calls this directly too.
func step(dt: float) -> void:
	clock += dt
	tick_count += 1
	ray_budget = 64
	if nav == null:
		ensure_nav()
	# deferred Covenant arrivals (clamshell release, one at a time)
	for i in range(spawn_queue.size() - 1, -1, -1):
		var q: Dictionary = spawn_queue[i]
		if clock >= float(q.t):
			spawn_queue.remove_at(i)
			var s: Node = spawn(String(q.type), String(q.gun), q.pos, float(q.yaw), String(q.squad), bool(q.get("leader", false)))
			if s != null:
				s.brain.on_deploy()
				var sq: RefCounted = squads[String(q.squad)]
				if sq.goal == Vector3.INF:
					sq.goal = q.get("goal", Vector3.INF)
	for i in range(recast_queue.size() - 1, -1, -1):
		if clock >= float(recast_queue[i].t):
			var rc: Dictionary = recast_queue[i]
			recast_queue.remove_at(i)
			on_spirit_landed(rc.pos)
			had_hulls = true
	if Cpp.store_on():   # SOLDIERSTORE (soldierstore_v66): new soldiers get a slot, the dead are marked
		Cpp.store_sync(self)
	Brains.on_tick(self, tick_count)
	var ph0 := Time.get_ticks_usec()    # MERGE-02_1 N2: phase timers (stats t_*_us), read by the host hangar's summary
	var c30_v66 := FloorWalkV66.clock30()   # FLOORWALK (soldierclock30_v66): squads and squad minds step on even director ticks with a doubled step
	var even_v66 := (tick_count & 1) == 0
	if not c30_v66 or even_v66:
		for sq in squads.values():
			sq.tick(self, dt * 2.0 if c30_v66 else dt)
	var phm := Time.get_ticks_usec() if PerfHooksV61.on else 0   # V61 PERF: measurement only (the recorder's hooks; off in the game)
	if not c30_v66 or even_v66:
		SquadMindV59.step(self, dt * 2.0 if c30_v66 else dt)   # V59 L3 (squadmind_v59): the commanders and the squad brains (nothing when the switch is off)
	var ph1 := Time.get_ticks_usec()
	if c30_v66:   # FLOORWALK (soldierclock30_v66, Q3 = A): half the soldiers each tick (id parity), each with a 1/30 s step; hit boxes per Q6 every tick
		var hl_v66 := FWLoaderV66.flag("hitlerp_v66")
		for s in soldiers:      # fixed order = spawn order
			var k_v66 := DesFarV66.steps(self, s, tick_count)   # DESERTMAP (desfar_v66): far soldiers step less often on the desert; otherwise steps_on exactly (2 or 0)
			if k_v66 > 0:
				s.tick(dt * float(k_v66))
				FloorWalkV66.note_step(s, tick_count)
				if s.fw_v66 != null:
					s.fw_v66.div_v66 = k_v66 if k_v66 != 2 else 0   # 0 = the clock's own divisor (exactly as before)
			if hl_v66 and s.alive and (k_v66 > 0 or not DesFarV66.far(s)):   # DESERTMAP (desfar_v66): a far soldier's hit boxes move on his own steps only; otherwise every tick (Q6 = B)
				FloorWalkV66.place_hits(s, tick_count)
		CrewV58.step(self, dt)   # V58 VEHCREW: the vehicles stay at 60 Hz
	elif PerfHooksV61.on:   # V61 PERF: measurement only: the same calls in the same order, each soldier's tick timed
		PerfHooksV61.add("squads", phm - ph0)
		PerfHooksV61.add("mind", ph1 - phm)
		for s in soldiers:
			var ts := Time.get_ticks_usec()
			s.tick(dt)
			PerfHooksV61.soldier(s, Time.get_ticks_usec() - ts)
		var tc := Time.get_ticks_usec()
		CrewV58.step(self, dt)
		PerfHooksV61.add("soldiers", tc - ph1)
		PerfHooksV61.add("crew", Time.get_ticks_usec() - tc)
	else:
		for s in soldiers:      # fixed order = spawn order
			s.tick(dt)
		CrewV58.step(self, dt)   # V58 VEHCREW (crew_ai_v58): boarding, driving, the vehicle guns
	var ph2 := Time.get_ticks_usec()
	if Cpp.store_on():   # SOLDIERSTORE: bodies from the nodes, then close the tick (dirty masks into the 32-tick ring)
		Cpp.store_end_tick(self, tick_count)
	if nav != null and nav.get("desert_v66") == true:   # DESERTMAP: obstacles' sectors re-link a few a tick (add_obstacle / remove_obstacle)
		nav.tick_relink(2)
	if not c30_v66 or even_v66:   # FLOORWALK: spacing at the soldiers' rate
		_relax_spacing()
		if Spread.enabled() and SquadMindV59.of(self) == null:   # V59 L3: the squad mind places its own soldiers (no mind = today)
			spread.tick(self, dt * 2.0 if c30_v66 else dt)
	var ph3 := Time.get_ticks_usec()
	_update_bolts(dt)
	FoeFireD.step(self, dt)      # V58 FOEFIRE (foe_grenade_v58): the soldiers' plasma grenades in flight (nothing to do until one is thrown)
	var ph4 := Time.get_ticks_usec()
	stats["t_squads_us"] = int(stats.get("t_squads_us", 0)) + ph1 - ph0
	stats["t_soldiers_us"] = int(stats.get("t_soldiers_us", 0)) + ph2 - ph1
	stats["t_relax_us"] = int(stats.get("t_relax_us", 0)) + ph3 - ph2
	stats["t_bolts_us"] = int(stats.get("t_bolts_us", 0)) + ph4 - ph3
	for i in range(tracers.size() - 1, -1, -1):
		tracers[i].left -= dt
		if tracers[i].left <= 0.0:
			(tracers[i].node as Node).queue_free()
			tracers.remove_at(i)
	# reap the dead after a while
	for i in range(soldiers.size() - 1, -1, -1):
		var s: Node = soldiers[i]
		if not s.alive and s.death_t > 14.0:
			soldiers.remove_at(i)
			by_id.erase(s.id)
			s.queue_free()
	while shot_events.size() > 0 and clock - float(shot_events[0][0]) > 4.0:
		shot_events.pop_front()
	if tel.on and tick_count % 6 == 0:
		for s in soldiers:
			if s.alive:
				tel.state_row(tick_count, s)
	ObjV58.tick(self, dt)   # V58 MAPSPIRIT (hold_point_v58): who is on the hold point (counted; nothing else reads it in the fight)
	MapbObjV59.tick(self, dt)   # V59 MAPB (objectives_v59): the boarders on the objectives
	SquadMindUnwedgeV59.step(self)   # V59 L3 (unwedge_all_v59): once a fight, the ground round the parked twins is re-probed (H3-4)
	NPC60.tick(self, dt)   # V58 NPC60: the slider changed the size -> top the fight up (nothing when the lane is idle or the size is unchanged)


func _exit_tree() -> void:
	Troops.detach(self)
	PerfCostV61.cap_off()   # V61 PERF: the engine's catch-up value back (nothing when it was never capped)


func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE:   # crash fixes 1.1: freed for good (scene reset): stop this director's brain workers, drop its store
		load("res://fps/v66/brains/brains.gd").release(self)
		load("res://fps/v66/cpp/cpp.gd").release(self)


## MERGE-02 INT (V1 finding 2): the scene is taken out of the tree on F8 out and put back on re-entry; the hand-off must find the director again
## (calls made meanwhile wait in MergeTroops.pending and run on attach). Not before setup() (enabled is false until then).
static var control_no_reattach := false   ## gauge control only (test_int_troops.gd)


func _enter_tree() -> void:
	if enabled and not control_no_reattach:
		Troops.attach(self)
	if enabled and NPC60.total_of(self) > 0:
		PerfCostV61.cap_on()   # V61 PERF (perf_v61): back in the body after F8 out


## ---- two seats ----------------------------------------------------------------------------------------------------

func net_register(s: Node) -> void:
	if not _net_checked:
		_net_checked = true
		for c in ProjectSettings.get_global_class_list():
			if String(c.get("class", "")) == "MergeNet":
				_net_class = load(String(c.path))
	if _net_class != null:
		# MERGE-02 INT (seam 5): MergeNet.register(id: int, ...) -- the id is an int in the FPS entities' own range (ship uids are a different table)
		var nid: Variant = ("soldier:%d" % s.id) if control_string_id else (SOLDIER_NET_BASE + int(s.id))
		var reg_obj: Object = s
		if net_wrap.is_valid() and not control_string_id:
			reg_obj = net_wrap.call(s)
		_net_class.callv("register", [nid, "soldier", reg_obj])
		stats.net_registered += 1
	else:
		stats.net_noop += 1       # no MergeNet in this tree (lane E builds it): the registration is a counted no-op
