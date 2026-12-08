## MERGE-02 S1: a soldier's brain, built to R1's MUST set (AI-1..AI-15). A Halo 2-style prioritized list over a per-soldier KNOWLEDGE
## model: it decides from beliefs (position, time, source), never from the true position of an enemy. It sees through a cone that narrows
## with distance, with a line-of-sight ray; it hears shots and sprinting feet; sightings are shared with the squad after a short delay.
## Thinks at 10 Hz (staggered by id); steers every tick. Every choice is drawn from the soldier's own seeded RNG; every decision is logged
## through the telemetry (director.emit).
## States: IDLE ADVANCE MOVE_COVER COVER OPEN REGAIN_LOS SEARCH FALLBACK FLEE DISEMBARK.
## Everything here is fiction (a video game).
extends RefCounted
const FloorWalkV66 := preload("res://fps/v66/floorwalk/floorwalk.gd")   # FLOORWALK (cover against the wall)
const Ctc65 := preload("res://fps/v63/ai/contacts.gd")   # V65 R7WAVE (alarmone_v65): circle ids (contacts.gd CIRCLE_BASE) are skipped where beliefs are read as enemies

const Spread := preload("res://fps/merge02/spread_v571.gd")
const Cfg := preload("res://fps/merge02/cfg.gd")
const Controls := preload("res://sim/merge021/controls.gd")
const Motion := preload("res://fps/merge021/motion.gd")      # MERGE-02_1 S2 (AI-17 control no_strafe)
const V58 := preload("res://fps/v58/loader.gd")
const Cpp := preload("res://fps/v66/cpp/cpp.gd")   # CPPSOLDIER
const MoveNoise := preload("res://fps/v67/movenoise/movenoise.gd")   # V67S4b NOISE (movenoise_v67)
const Brains := preload("res://fps/v66/brains/brains.gd")   # BRAINTHREADS
const DoorV58 := preload("res://fps/merge02/door_v58.gd")      # V58 PATHS: one soldier at a time through a door
const MovePaceV67 := preload("res://fps/v67/survival/movepace.gd")   # #122 MOVEPACE
const SqV58 := preload("res://fps/merge02/squad_v58.gd")      # V58 PATHS: lanes, the flank route, path planning through a seeded point      # V58 SOLDIERS: cov_accuracy_v58, cover_v58 (data/v58/soldiers.json)
const UnwedgeV59 := preload("res://fps/v59/squadmind/unwedge.gd")   # V59 L3 (unwedge_all_v59, H3-4): any pinned move ends; the grid learns the obstacle
const SquadMindV59 := preload("res://fps/v59/squadmind/mind.gd")   # V59 L3 (squadmind_v59)
const G60 := preload("res://fps/v60/squad/loader.gd")   # V60 SQUAD (navguard_v60): the path budget
const LadderV63 := preload("res://fps/v63/ai/ladder.gd")   # V63 CONTRACT: the soldier-AI lanes' one plug (all flags off = unchanged)
const SimLodV65 := preload("res://fps/v65/lod/simlod.gd")   # V65 LOD (simlod_v65)
const AggroV66 := preload("res://fps/v66/aggro/aggro.gd")   # J-96 AGGRO (aggro_v66, #50/#55): all flags off = unchanged
var wait_v60 := 0                  ## V60 SQUAD (navguard_v60): ticks this soldier's route has waited for the path budget
var defer_v60: Dictionary = {}      ## V60 SQUAD (navguard_v60): a move taken over the tick's path budget, its route still to plan {dest, via, reason}

var s: Node
var d: Node
var ai: Dictionary = {}
var squad = null

var state := "IDLE"
var post := Vector3.INF
var post_facing := Vector3.ZERO
var think_t := 0.0
var last_think := 0.0

## knowledge
var beliefs: Dictionary = {}          ## enemy id -> {pos, vel, t_seen, src, los, t_first, t_los}
var target_id := -1
var target_los := false
var target_since := -99.0
var last_target_los_t := -99.0
var engaged_until := -99.0            ## a target was held in the last 2 s: new sightings are not a fresh surprise
var react_until := 0.0
var last_hit_by := -1
var last_hit_t := -99.0
var hit_times: Array = []
var hidden_hits: Array = []
var suppression := 0.0
var contact_announced := false
var lost_announced := false

## cover
var cover_pt := -1
var cover: Dictionary = {}
var cover_since := 0.0
var cover_score := 0.0
var peek_phase := "hide"
var peek_until := 0.0
var better_check_t := 0.0
var last_cover_release := {"idx": -1, "t": -99.0}
var prev_cover_idx := -1

## movement
var legs: Array = []
var cur_path := PackedVector3Array()
var path_i := 0
var leg_pause_until := 0.0
var move_mode := "run"
var move_reason := ""
var moving := false
var move_end_state := ""

## orders / flee
var order_goal := Vector3.INF
var order_pending := false
var flee_at := -1.0
var flee_until := -1.0
var cower_until := -1.0
var fallback_pt := -1
var disembark_until := 0.0

## fire control
var burst_until := 0.0
var gap_until := 0.0
var in_burst := false
var friend_blocked_since := -1.0
var strafe_t := 0.0
var strafe_dir := 1.0
var strafe_until := 0.0          ## MERGE-02_1 S2 (AI-17): a continuous strafe is a velocity command, not a chain of 2.5 m legs with stops
var strafe_vec := Vector3.ZERO
var strafe_boost_until := 0.0
var alert_until := -1.0
var alert_dir := Vector3.ZERO
var time_on_target := 0.0
var shot_ready := false
var was_reloading := false
var last_nocover_log := -99.0
var stand_ground := false
var move_id := 0
var spread_move_id := -1          ## V57_1 C2: the move that is a spread-out order (held until it ends or spread_until)
var spread_until := 0.0

## gauge controls (static: every brain reads them)
static var control_omniscient := false
static var control_deaf := false
static var control_zero_reaction := false
static var control_perfect_aim := false
static var control_random_target := false
static var control_no_revenge := false
static var control_no_hysteresis := false
static var control_ignore_friends := false
static var control_one_leg := false
static var control_no_hit_react := false
static var control_accuracy_x10 := false
static var control_spacing_off := false
static var control_no_cover_v58 := false      # V58 SOLDIERS gauge control (COVERUSE): cover finding off, every query comes back empty
static var control_no_flank_v58 := false      # V58 SOLDIERS gauge control (COVERUSE flank arm): the flanked / flushed leave rules off
var fb_open_done := -1.0                         # V58 PATHS: the squad fallback order this soldier has already answered with a plain retreat
var regroup_t := -99.0                         # V58 PATHS: when this soldier was last sent back to its squad
var flank_until := -1.0                       # V58 PATHS: out on a flank until this time (squads_v58)
var threat_first := Vector3.INF               # V58 SOLDIERS: the threat that exposes my cover goes first in the next query (flanked / flushed)
var cover_dir := Vector3.INF                    # V58 SOLDIERS: the bearing (flat) of the threat the current cover was taken against
var flush_since := -1.0                       # V58 SOLDIERS: since when sustained suppression has held me down in cover
var sentry_v58 := false                       # V58 FIXLATE (sentry_watch_v58): a defender holding a post (set by the boarding, fps/board/night3_v58.gd); with nothing to look at it sweeps its gaze
var wedge_pos_v58 := Vector3.INF              # V58 FIXLATE (cover_wedge_v58): where this MOVE_COVER run last made progress, and when
var wedge_t_v58 := 0.0
static var control_no_sweep_v58 := false      # V58 FIXLATE gauge control (FIXLATE-SENTRY): the sentry keeps its last heading (as before)
static var control_no_unwedge_v58 := false    # V58 FIXLATE gauge control (FIXLATE-WEDGE): a pinned cover run is never ended (as before)
const SENTRY_SWEEP_RAD := 1.75                # V58 FIXLATE: the sweep either side of the post's facing (100 deg; with the 150 deg near cone a sentry covers nearly all round)
const SENTRY_PERIOD_S := 8.0                  # V58 FIXLATE: one full look left and right
const WEDGE_S := 2.0                          # V58 FIXLATE: a cover run with no 0.25 m of progress for this long is pinned (longer than the 0.3-0.6 s leg pause)
const WEDGE_STEP_M := 0.25
const WEDGE_ARRIVE_M := 1.5                   # V58 FIXLATE: pinned this close to the cover point: take it from here; further: give it up and decide again
const WEDGE_BLOCK_S := 6.0                    # V58 FIXLATE: a point given up that way is held out of the cover queries this long
const WEDGE_BLOCK_SID := -100000              # V58 FIXLATE: the hold is a reservation under this id less the soldier's (no soldier has a negative id)
var wedge_block_until_v58 := 0.0
const CrewV58 := preload("res://fps/v58/crew_v58.gd")      # V58 VEHCREW (crew_ai_v58): soldiers who crew a vehicle (walk to the seat, ride it)
const FoeFire := preload("res://fps/v58/foefire_v58.gd")      # V58 FOEFIRE: a player in a vehicle is a target (foe_vehicle_v58), plasma grenades at it (foe_grenade_v58)
var gren_left := -1                           # V58 FOEFIRE (foe_grenade_v58): plasma grenades left (-1 = not handed out yet: data/v58/foefire.json grenade.carry)
var gren_next_t := -1.0                       # V58 FOEFIRE: the earliest next throw (-1 = this soldier has not yet seen a vehicle to throw at)
var gren_hold_until := -1.0                   # V58 FOEFIRE: mid-throw until this time (no gun fire)
var burst_charge_v58 := false                 # V58 FOEFIRE (charge_burst_v58): this burst is a charged plasma-pistol bolt (held until it leaves)
static var control_no_cover_look_v58 := false # V58 FOEFIRE gauge control (GRUNTPEEK): a soldier in cover holds its last heading once sight is lost (as before)


var seen_v66 := PackedInt32Array()   ## BRAINTHREADS squad brain: enemies seen at the last think (to the worker snapshot)
var squad_target_v66 := -1           ## BRAINTHREADS squad brain: the squad's target for me (from the worker), -1 = none

func setup(soldier: Node) -> void:
	s = soldier
	d = soldier.director
	ai = Cfg.doc().ai
	think_t = float(s.id % 10) * 0.01
	post = s.global_position
	post_facing = -s.global_transform.basis.z
	disembark_until = 0.0
	squad = d.squads.get(String(s.squad))


func on_deploy() -> void:
	state = "DISEMBARK"
	disembark_until = d.clock + 2.6
	post = Vector3.INF
	d.emit(s.id, "state_change", {"from": "NEW", "to": "DISEMBARK"})


func _set_state(to: String) -> void:
	if to == state:
		return
	d.emit(s.id, "state_change", {"from": state, "to": to})
	state = to


## ---- knowledge ----------------------------------------------------------------------------------------------------

func learn(eid: int, pos: Vector3, vel: Vector3, t: float, src: String, los := false) -> void:
	if not beliefs.has(eid):
		beliefs[eid] = {"pos": pos, "vel": vel, "t_seen": t, "src": src, "los": los, "t_first": t, "t_los": t if los else -99.0}
		return
	var b: Dictionary = beliefs[eid]
	if t >= float(b.t_seen) - 0.001:
		b.pos = pos
		b.vel = vel
		b.t_seen = t
		b.src = src
		if los:
			b.los = true
			b.t_los = t


func target_belief_pos() -> Vector3:
	if target_id != -1 and beliefs.has(target_id):
		return beliefs[target_id].pos
	return Vector3.ZERO


func _can_see(e) -> bool:
	var sc: Dictionary = ai.sight
	var eye: Vector3 = s.eye_pos()
	var to: Vector3 = e.chest_pos() - eye
	var dist := to.length()
	if dist > float(sc.max_m):
		return false
	if dist > float(sc.allround_m):
		var half: float = deg_to_rad(float(sc.near_deg if dist <= float(sc.near_m) else sc.mid_deg if dist <= float(sc.mid_m) else sc.far_deg)) * 0.5
		var flat := Vector3(to.x, 0.0, to.z)
		if flat.length() < 0.01:
			return true
		var fwd: Vector3 = s.forward()
		if fwd.angle_to(flat.normalized()) > half:
			return false
	if d.ray_budget <= 0:
		return bool(beliefs.get(e.id, {}).get("los", false))
	d.ray_budget -= 2
	if e.has_method("ft_sees"):   # V68 FORTTURRET: a fortress turret: its own hulls do not hide it
		return e.ft_sees(d, eye)   # V68 FORTTURRET
	if CrewV58.riding(e):      # V58 VEHCREW (crew_ai_v58): a soldier riding a vehicle is seen through that vehicle's own hull
		return CrewV58.sees_crew(d, eye, e)
	if e.get("is_player") != null and FoeFire.seated_target(d.game) != null:      # V58 FOEFIRE (foe_vehicle_v58): the vehicle he sits in is what they see; its own hull does not hide it
		return FoeFire.sees_seated(d, eye, e)
	if e.get("is_player") != null and AggroV66.air_seat(d.game) != null:      # J-96 AGGRO (aggro_air_v66): the craft or turret he sits in is what they see
		return AggroV66.sees_air(d, eye, e)
	return d.los(eye, e.chest_pos()) or d.los(eye, e.head_pos())


func _perceive(now: float) -> void:
	var enemies: Array = d.enemies_of(s.team)
	# nearest first, at most 8 checked (Halo tracks about 5)
	var near: Array = []
	var kern = d.nav.get("kern") if d.get("nav") != null else null   # CPPSOLDIER (cppsoldier_v66): the nearest 8 picked in C++ (exact: equal keys fall back here)
	var picked := false
	var bnear = Brains.nearest(d, s) if Brains.on() else null   # BRAINTHREADS (brainthreads_v66): the worker brain's answer (may be a few ticks old)
	if bnear != null:
		picked = true
		for e in bnear:
			near.append([0.0, e])
	if kern != null and not picked:
		var pos := PackedVector3Array()
		pos.resize(enemies.size())
		for i in enemies.size():
			pos[i] = enemies[i].global_position
		var idx: PackedInt32Array = kern.nearest_k(s.global_position, pos, 8)
		Cpp.stats.near_calls += 1
		if idx.size() == 0 or idx[0] != -1:
			picked = true
			for j in idx:
				near.append([0.0, enemies[j]])
		else:
			Cpp.stats.near_ties += 1
	if not picked:
		for e in enemies:
			near.append([(e.global_position as Vector3).distance_squared_to(s.global_position), e])
		near.sort_custom(func(a, b): return a[0] < b[0])
	if picked and Cpp.shadow and bnear == null:
		var g: Array = []
		for e in enemies:
			g.append([(e.global_position as Vector3).distance_squared_to(s.global_position), e])
		g.sort_custom(func(a, b): return a[0] < b[0])
		Cpp.stats.near_checks += 1
		for q in mini(8, g.size()):
			if q >= near.size() or g[q][1] != near[q][1]:
				Cpp.stats.near_diff += 1
				if Cpp.stats.first_diff == "":
					Cpp.stats.first_diff = "nearest: soldier %s rank %d" % [str(s.id), q]
				break
		if near.size() != mini(8, g.size()):
			Cpp.stats.near_diff += 1
	load("res://fps/v68/fortturret/fortturret.gd").near_add(d, s, near)   # V68 FORTTURRET: a fortress turret in sight range goes first in the list checked (the worker list has none; off: returns at once)
	var checked := 0
	var sq_on: bool = Brains.squad_on()   # BRAINTHREADS squad brain (squadbrain_v66): sightings go to the squad brain, not one dict per mate
	var seen_list := PackedInt32Array()
	for item in near:
		var e = item[1]
		if checked >= 8:
			break
		checked += 1
		var had_los: bool = bool(beliefs.get(e.id, {}).get("los", false))
		var vis: bool
		if control_omniscient:
			vis = true
		else:
			vis = _can_see(e)
		if vis:
			var vel: Vector3 = e.velocity if e.get("velocity") != null else Vector3.ZERO
			if not control_omniscient:
				learn(e.id, e.chest_pos(), vel, now, "seen", true)
			else:
				learn(e.id, e.chest_pos(), vel, now, "seen", true)
			if not had_los:
				var fresh: bool = now > engaged_until
				d.emit(s.id, "perceive", {"target": e.id, "dist": (e.global_position as Vector3).distance_to(s.global_position), "fresh": fresh})
				_on_new_sighting(e, now, fresh)
			if sq_on:
				seen_list.append(int(e.id))
			elif squad != null:
				squad.share(d, s.id, e.id, e.chest_pos(), vel, now)
		elif had_los:
			beliefs[e.id].los = false
			d.emit(s.id, "lose_los", {"target": e.id})
	if sq_on:   # the squad brain: what my mates saw at their last think, from the worker (a few ticks old at most)
		seen_v66 = seen_list
		var ans = Brains.squad_answer(d, s)
		if ans != null:
			for cid in (ans[0] as PackedInt32Array):
				var ce = Brains.node_of(d, cid)
				var ob: Dictionary = beliefs.get(cid, {})
				if ce != null and ce.alive and not bool(ob.get("los", false)) and now - float(ob.get("t_seen", -99.0)) > 0.25:   # only what I do not see and have not heard of in 0.25 s
					var cv: Vector3 = ce.velocity if ce.get("velocity") != null else Vector3.ZERO
					learn(int(cid), ce.chest_pos(), cv, now, "shared")
					Brains.stats.squad_learned += 1
			squad_target_v66 = int(ans[1])
	# hearing: gunfire within 40 m, sprinting feet within 6 m (the position is rough, +/- 3 m)
	if not control_deaf:
		var hr: Dictionary = ai.hearing
		for ev in d.shot_events:
			var et: float = ev[0]
			if et <= last_think or ev[2] == s.team:
				continue
			var pos: Vector3 = ev[1]
			if pos.distance_to(s.global_position) > float(hr.shot_m):
				continue
			if load("res://fps/v63/ai/hearing.gd").blocks(self, pos):      # V63 ALARM (hearing_v63): out of earshot by rooms (not a straight radius); off = false
				continue
			var noisy: Vector3 = pos + Vector3(s.rng.randf_range(-1.0, 1.0), 0.0, s.rng.randf_range(-1.0, 1.0)).normalized() * s.rng.randf_range(0.0, float(hr.noise_m))
			var seen_now: bool = bool(beliefs.get(ev[3], {}).get("los", false))
			if not seen_now:
				learn(int(ev[3]), noisy, Vector3.ZERO, now, "heard")
				alert_dir = noisy - s.global_position
				alert_dir.y = 0.0
				alert_until = now + 1.2
				d.emit(s.id, "heard", {"src_id": ev[3], "pos": noisy})
		for e in enemies:
			if e.global_position.distance_to(s.global_position) < float(hr.feet_m) and _speed_of_v58(e) > float(hr.feet_speed) and not bool(beliefs.get(e.id, {}).get("los", false)):
				learn(e.id, e.global_position, Vector3.ZERO, now, "heard")
				alert_dir = e.global_position - s.global_position
				alert_dir.y = 0.0
				alert_until = now + 1.0
				d.emit(s.id, "heard", {"src_id": e.id, "pos": e.global_position, "feet": true})
	AggroV66.perceive(self, now)      # J-96 AGGRO (aggro_v66): the one who hit me: position kept fresh, one long sight ray (off: returns at once)
	# forget the very old
	for eid in beliefs.keys():
		if now - float(beliefs[eid].t_seen) > float(ai.belief.forget_s):
			beliefs.erase(eid)
			if eid == target_id:
				target_id = -1


func _on_new_sighting(e, now: float, fresh: bool) -> void:
	# alert at once (turn toward it: the decide step sets look_dir); the first shot waits for a personal delay
	var to: Vector3 = e.global_position - s.global_position
	to.y = 0.0
	alert_dir = to
	alert_until = now + 1.0
	if fresh:
		var rc: Dictionary = ai.reaction
		var delay: float
		if to.length() <= float(rc.close_m):
			delay = s.rng.randf_range(float((rc.close_s as Array)[0]), float((rc.close_s as Array)[1]))
		else:
			delay = s.rng.randf_range(float((rc.first_shot_s as Array)[0]), float((rc.first_shot_s as Array)[1]))
		if squad != null and squad.control_sync_reaction:
			if squad.shared_reaction < 0.0 or now - float(squad.get_meta("sync_t", -99.0)) > 1.0:
				squad.shared_reaction = delay
				squad.set_meta("sync_t", now)
			delay = squad.shared_reaction
		if control_zero_reaction:
			delay = 0.0
		react_until = now + delay
		# announce first contact for the squad (a new contact: nobody in the squad has seen an enemy for 10 s)
		if squad != null:
			var new_contact: bool = now - squad.last_sighting_t > 10.0
			squad.last_sighting_t = now
			if new_contact:
				var who: int = squad.bark(d, s, "contact", {"target": e.id})
				if who != -1:
					d.emit(s.id, "state_change", {"from": state, "to": "CONTACT", "squad": squad.id})


## ---- the think (10 Hz) ----------------------------------------------------------------------------------------------

func update(dt: float) -> void:
	var now: float = d.clock
	if suppression > 0.0 and V58.flag("cover_v58"):      # V58 SOLDIERS S2: suppression fades (it never did: two hits left a soldier suppressed for good)
		suppression = maxf(0.0, suppression - 0.45 * dt)
	think_t -= dt
	if think_t <= 0.0:
		if d.ray_budget <= 0 and not (now - last_think > 0.5 and load("res://fps/v61/squad/loader.gd").flag("squadcommit_v61")):
			think_t = dt        # the ray budget is spent this tick: think on the next one (V61 SQUAD: unless he has waited 0.5 s: the soldiers last in the list starved for seconds and stood as statues that did not shoot; his sight checks then use what he last saw)
		else:
			think_t = 1.0 / float(ai.think_hz)
			_think(now)
			think_t = SimLodV65.think(self, think_t)   # V65 LOD (simlod_v65): a far vehicle's crew thinks less often
			if Brains.on():
				think_t = Brains.far_think(d, s, think_t)   # CPPSOLDIER farthink_v66: no enemy within farthink_m: think once a second
			last_think = now
	_act(dt, now)


func _think(now: float) -> void:
	_perceive(now)
	LadderV63.perceive(self, now)      # V63 CONTRACT
	_choose_target(now)
	_decide(now)


func _choose_target(now: float) -> void:
	if Brains.decide_on() and squad_target_v66 >= 0 and not _close_threat_v66(now):   # BRAINTHREADS squaddecide_v66: the squad brain's pick (V63's close-threat turn still wins)
		var stg = d.target_by_id(squad_target_v66)
		if stg != null and stg.alive and beliefs.has(squad_target_v66) and now - float(beliefs[squad_target_v66].t_seen) <= float(ai.belief.stale_s):
			if squad_target_v66 != target_id:
				var from_hit: bool = squad_target_v66 == last_hit_by and now - last_hit_t < 0.6
				target_id = squad_target_v66
				target_since = now
				time_on_target = 0.0
				Brains.stats.squad_assigned += 1
				if now <= engaged_until and from_hit and not control_zero_reaction:
					react_until = maxf(react_until, now + s.rng.randf_range(0.15, 0.3))
			target_los = bool(beliefs[target_id].los)
			if target_los:
				last_target_los_t = now
			engaged_until = now + 2.0
			return
	if LadderV63.choose_target(self, now):      # V63 CONTRACT (threattgt_v63 / closethreat_v63)
		return
	if Brains.squad_on() and squad_target_v66 >= 0 and beliefs.has(squad_target_v66):   # BRAINTHREADS squad brain: the squad's pick (about 2 shooters a target)
		var st = d.target_by_id(squad_target_v66)
		if st != null and st.alive and now - float(beliefs[squad_target_v66].t_seen) <= float(ai.belief.stale_s):
			if squad_target_v66 != target_id:
				target_id = squad_target_v66
				target_since = now
				time_on_target = 0.0
				Brains.stats.squad_assigned += 1
			target_los = bool(beliefs[target_id].los)
			if target_los:
				last_target_los_t = now
			engaged_until = now + 2.0
			return
	var tcfg: Dictionary = ai.target
	var cur = beliefs.get(target_id)
	var keep := false
	if cur != null:
		var tgt = d.target_by_id(target_id)
		var dead: bool = tgt == null or not tgt.alive
		var los_lost: bool = not bool(cur.los) and now - float(cur.t_los) > float(tcfg.los_lost_s)
		var hit_other: bool = last_hit_by != -1 and last_hit_by != target_id and now - last_hit_t < 0.5 and beliefs.has(last_hit_by) and not control_no_revenge
		keep = not dead and not los_lost and not hit_other and now - target_since < 1e9
		if keep and now - target_since < float(tcfg.keep_s):
			keep = true
		elif keep and bool(cur.los) and not control_random_target:
			keep = true      # a visible target is kept: no switching for a closer one
		if not keep and dead:
			target_id = -1
	if keep:
		target_los = bool(beliefs[target_id].los)
		if target_los:
			last_target_los_t = now
		return
	# pick: visible beats remembered, nearer is better, a big bonus for the one who shot me in the last 2 s
	var best := -1
	var best_score := -1e9
	var ids: Array = beliefs.keys()
	ids.sort()
	for eid in ids:
		var b: Dictionary = beliefs[eid]
		if now - float(b.t_seen) > float(ai.belief.stale_s):
			continue
		var tgt = d.target_by_id(eid)
		if tgt == null or not tgt.alive:
			continue
		var score: float = -(b.pos as Vector3).distance_to(s.global_position)
		if bool(b.los):
			score += float(tcfg.visible_bonus)
		if eid == last_hit_by and now - last_hit_t < float(tcfg.revenge_s) and not control_no_revenge:
			score += float(tcfg.revenge_bonus)
		if control_random_target:
			score = s.rng.randf()
		if score > best_score:
			best_score = score
			best = eid
	if best != target_id:
		var from_hit: bool = best == last_hit_by and now - last_hit_t < 0.6
		target_id = best
		target_since = now
		time_on_target = 0.0
		if best != -1 and now <= engaged_until and from_hit and not control_zero_reaction:
			react_until = maxf(react_until, now + s.rng.randf_range(0.15, 0.3))
	if target_id != -1:
		target_los = bool(beliefs[target_id].los)
		if target_los:
			last_target_los_t = now
		engaged_until = now + 2.0
	else:
		target_los = false


## BRAINTHREADS squaddecide_v66: V63's close-threat turn (closethreat_v63) still takes precedence over the squad's pick
func _close_threat_v66(now: float) -> bool:
	var L = load("res://fps/v63/ai/loader.gd")
	if not L.flag("closethreat_v63"):
		return false
	return int(load("res://fps/v63/ai/target.gd").close_threat(self, now)) != -1


func _threats() -> Array:
	var out: Array = []
	if threat_first != Vector3.INF:      # V58 SOLDIERS S2: flanked / flushed: the one who sees me first, so the next cover hides me from him
		out.append(threat_first)
	if target_id != -1 and beliefs.has(target_id):
		out.append(beliefs[target_id].pos)
	var now: float = d.clock
	for eid in beliefs:
		if Ctc65.is_circle(eid):
			continue   # V65 R7WAVE (alarmone_v65): a squad alarm / heard circle is a place, never an enemy
		if eid == target_id:
			continue
		if now - float(beliefs[eid].t_seen) < 5.0:
			out.append(beliefs[eid].pos)
	return out


func _has_target(now: float) -> bool:
	return target_id != -1 and beliefs.has(target_id) and now - float(beliefs[target_id].t_seen) < float(ai.belief.stale_s)


func _decide(now: float) -> void:
	if CrewV58.brain_decide(self, now):      # V58 VEHCREW (crew_ai_v58): walking to a vehicle seat, or riding one
		return
	_unwedge_v58(now)
	# 1. FLEE
	if flee_at >= 0.0 and now >= flee_at and s.type_id == "cov_grunt" and state != "FLEE" and cower_until < 0.0:
		_begin_flee(now)
	if state == "FLEE":
		_tick_flee(now)
		return
	if LadderV63.decide(self, now):      # V63 CONTRACT: retreat fire, close threat, memory, alarm / heard march (all off: false)
		return
	if SquadMindV59.decide(self, now):   # V59 L3 (squadmind_v59): the squad mind decides its soldiers (squads think, soldiers are the hands); off = returns false at once
		return
	# V57_1 C2: a spread-out order is kept until the move is done (the squad gave it, nothing else re-plans it away); flee above already took priority
	if spread_move_id == move_id and moving and now < spread_until:
		return
	# 2. DISEMBARK
	if state == "DISEMBARK":
		if now >= disembark_until:
			_set_state("IDLE")
		else:
			_move_to(s.global_position + (-s.global_transform.basis.z) * 3.0, "walk", "disembark", false)
			return
	# 3. SELF_PRESERVE: exposed and hit twice in 2 s -> cover
	var exposed: bool = state != "COVER" or peek_phase == "peek"
	if exposed and state != "MOVE_COVER" and hit_times.size() >= int(ai.hit.self_preserve_hits):
		var recent := 0
		for ht in hit_times:
			if now - float(ht) < float(ai.hit.self_preserve_s):
				recent += 1
		if recent >= int(ai.hit.self_preserve_hits) and _has_target(now):
			if _pick_cover("hit", now):
				hit_times.clear()
				return
			elif now - last_nocover_log > 0.5:
				last_nocover_log = now
				d.emit(s.id, "control", {"event": "no_cover", "reason": "hit"})
	# 4. squad FALLBACK
	if squad != null and squad.state == "FALLBACK" and state != "FALLBACK" and state != "FLEE":
		if SqV58.fallback_hold(d, squad, s, now):
			pass      # V58 PATHS: the second wave holds and fires while the first falls back
		elif _begin_fallback(now):
			return
	if state == "FALLBACK":
		_tick_cover(now, true)
		return
	# 5. a target
	if _has_target(now):
		lost_announced = false
		if state == "COVER":
			_tick_cover(now, false)
		elif state == "MOVE_COVER":
			if not moving:
				_arrive_cover(now)
		else:
			if order_pending and squad != null and squad.team == "cov" and squad.movers.has(s.id):
				_begin_order_move(now)
			elif not _pick_cover("threat", now):
				_set_state("OPEN")
				_open_fight(now)
		_regain_check(now)
		return
	# 6. no live target: orders, search, idle
	if state == "MOVE_COVER" and moving:
		return
	if state == "COVER" and not order_pending:
		_tick_cover(now, false)
		return
	if order_pending:
		_begin_order_move(now)
		return
	if state in ["SEARCH", "REGAIN_LOS"] and moving:
		return
	_lost_or_idle(now)


## V58 FIXLATE (cover_wedge_v58): a run to cover (or a side-peek step inside cover) that has made no 0.25 m of progress for 2 s is pinned (a Grunt pushing
## into a crate edge the walking grid calls free: NIGHT3-DEF's Kerel bridge, docs/notes/v58/fixlate/HANDBACK.md). In MOVE_COVER a soldier may not fire and
## _decide only arrives when the move ends; in COVER _tick_cover waits while a peek step moves; so a pinned run lasted for good. Pinned close to the point
## (1.5 m): the soldier takes the cover (or the peek) from where it stands; further: the cover is released and the next think decides again. A leg pause is
## not a pin (the clock restarts during it).
func _unwedge_v58(now: float) -> void:
	if wedge_block_until_v58 > 0.0 and now >= wedge_block_until_v58:
		d.tactics.release(WEDGE_BLOCK_SID - s.id)
		wedge_block_until_v58 = 0.0
	var peek_step: bool = state == "COVER" and move_reason == "peek"
	var any_v59: bool = not (state == "MOVE_COVER" or peek_step) and UnwedgeV59.counts(self)   # V59 L3 (unwedge_all_v59): an ADVANCE / OPEN / SEARCH / return leg counts too
	if not moving or not (state == "MOVE_COVER" or peek_step or any_v59) or now < leg_pause_until or control_no_unwedge_v58 or not V58.flag("cover_wedge_v58"):
		wedge_pos_v58 = Vector3.INF
		return
	var p: Vector3 = s.global_position
	if wedge_pos_v58 == Vector3.INF or p.distance_to(wedge_pos_v58) > WEDGE_STEP_M:
		wedge_pos_v58 = p
		wedge_t_v58 = now
		return
	if now - wedge_t_v58 < WEDGE_S:
		return
	wedge_pos_v58 = Vector3.INF
	var dest: Vector3 = legs[legs.size() - 1] if not legs.is_empty() else p
	var dc: float = Vector2(p.x - dest.x, p.z - dest.z).length()
	d.emit(s.id, "control", {"event": "wedged", "state": state, "dist": dc})
	if UnwedgeV59.on():   # V59 L3 (unwedge_all_v59): what it pressed into goes into the walking grid, so the next path goes round
		UnwedgeV59.learn(self, p, dest)
	_stop_move()
	if any_v59:   # V59 L3 (unwedge_all_v59): a pinned leg that was not a run to cover: stop, and the next think decides again
		if state != "COVER":
			_set_state("IDLE")
		var esc_v59: Vector3 = UnwedgeV59.escape_to(self, p)
		if esc_v59 != Vector3.INF:
			_move_to(esc_v59, "walk", "unstick", false)
		return
	if cover.is_empty():
		_set_state("IDLE")
		return
	var here := Vector3(p.x, (cover.pos as Vector3).y, p.z)
	if peek_step:
		# the step out (or back) stops where it is: that spot is the peek (or the hide) from now on
		if peek_phase == "peek":
			cover["peek_pos"] = here
		else:
			cover["pos"] = here
	elif dc <= WEDGE_ARRIVE_M:
		cover["pos"] = here
		if String(cover.get("peek_kind", "")) != "side":
			cover["peek_pos"] = here
		_arrive_cover(now)
	else:
		var bad: int = cover_pt
		_release_cover("wedged")
		cover = {}      # (_release_cover leaves a cover with no reserved point as it was)
		_set_state("IDLE")
		if bad != -1:      # the point it could not reach is held out of the next queries for WEDGE_BLOCK_S (or the next think picks it again and pins again)
			d.tactics.reserve(bad, WEDGE_BLOCK_SID - s.id)
			wedge_block_until_v58 = now + WEDGE_BLOCK_S


func _lost_or_idle(now: float) -> void:
	# a belief that went stale: search toward it; none: back to post (UNSC) or idle
	var stale_pos := Vector3.INF
	var stale_best := -1.0
	for eid in beliefs:
		if Ctc65.is_circle(eid):
			continue   # V65 R7WAVE (alarmone_v65): a squad alarm / heard circle is a place, never an enemy
		var b: Dictionary = beliefs[eid]
		if float(b.t_seen) > stale_best:
			stale_best = float(b.t_seen)
			stale_pos = b.pos
	if stale_pos != Vector3.INF and now - stale_best < 25.0 and state != "IDLE" and state != "SEARCH" and load("res://fps/v58/objective_v58.gd").may_search(self, stale_pos):   # V58 MAPSPIRIT (hold_point_v58): a Marine holding the point searches only within his leash
		_set_state("SEARCH")
		if squad != null:
			squad.bark(d, s, "lost")
		_release_cover("order")
		_move_to(d.nav.nearest_free(stale_pos + (s.global_position - stale_pos).normalized() * 6.0), "walk", "search", false)
		return
	if state == "SEARCH" and moving:
		return
	if state != "IDLE":
		_release_cover("order")
		_set_state("IDLE")
	if post != Vector3.INF and s.global_position.distance_to(post) > 1.5 and s.team == "unsc":
		_move_to(post, "walk", "return", false)


## ---- cover ------------------------------------------------------------------------------------------------------------

func _gun_prefer() -> Vector2:
	var g: Dictionary = s.weapon.def
	return Vector2(float(g.get("min_range_m", 5.0)), float(g.get("preferred_m", 20.0)))


func _fire_lines() -> Array:
	var out: Array = []
	for o in d.allies_of(s):
		if o.trigger and o.aim_valid:
			out.append([o.muzzle_pos(), o.aim_target])
	return out


func _pick_cover(reason: String, now: float) -> bool:
	if control_no_cover_v58:
		return false
	if not LadderV63.cover_ok(self, reason, now):      # V63 CONTRACT (coverhabit_v63 / contactmem_v63)
		return false
	var threats: Array = _threats()
	if threats.is_empty():
		return false
	d.ensure_nav()
	var cur_idx: int = cover_pt
	# an advancing Covenant squad hops from cover to cover toward the enemy (a squad order: the closing rule does not apply)
	var assault: bool = squad != null and squad.team == "cov" and squad.state == "ADVANCE" and reason == "threat"
	var cfg58: Dictionary = ai.cover
	if s.team == "cov" and V58.flag("cover_v58") and reason == "threat":      # V58 SOLDIERS S2 (R-P572-32): a Covenant soldier under fire hops to the nearest cover even if it is toward the enemy, and looks further for it
		assault = true
		cfg58 = (ai.cover as Dictionary).duplicate()
		cfg58["max_search_m"] = float(V58.value("soldiers", "cov_cover_search_m", 45.0))
	if s.team == "unsc" and V58.flag("cover_v58") and reason == "threat" and V58.value("soldiers", "unsc_cover_search_m", null) != null:      # V58 FIXSOLD: a Marine under fire looks as far for cover as a Covenant soldier does (the denser, Astra-piece cover field left 45 % of the Marines' under-fire samples in the open)
		cfg58 = (ai.cover as Dictionary).duplicate()
		cfg58["max_search_m"] = float(V58.value("soldiers", "unsc_cover_search_m"))
	var r60: float = SquadMindV59.cover_reach_v60(self)   # V60 SQUAD (squadmind_main_v60): a soldier of a squad the main wave's mind runs looks for his own cover near his squad (off: -1, unchanged)
	if r60 > 0.0 and float((cfg58 as Dictionary).get("max_search_m", 0.0)) > r60:
		cfg58 = (cfg58 as Dictionary).duplicate()
		cfg58["max_search_m"] = r60
	if assault:
		reason = "order"
	var anc58: Vector3 = load("res://fps/v58/objective_v58.gd").cover_anchor(self)   # V58 FIXSOLDIER (leash_cover_v58, C8-01): one anchor read for the clamp and the query
	if anc58 == Vector3.INF and load("res://fps/v61/squad/loader.gd").flag("squadmove_v61"):
		anc58 = load("res://fps/v61/squad/hints.gd").cover_anchor(self, threats, float(cfg58.get("max_search_m", 12.0)))      # V61 SQUAD (squadmove_v61): his own search, round the best cover hint near him (INF: where he stands)
	if anc58 == Vector3.INF:      # V63 CONTRACT (cohesion_v63): the cover search round the squad (INF: unchanged)
		anc58 = LadderV63.cover_centre(self, reason, now)
	if anc58 != Vector3.INF and load("res://fps/v58/objective_v58.gd").cover_bound(self):   # V58 FIXSOLDIER: a holding soldier's search disc round his post never reaches past his leash (the first query included)
		cfg58 = (cfg58 as Dictionary).duplicate()
		cfg58["max_search_m"] = load("res://fps/v58/objective_v58.gd").cover_search_m(self, anc58, float(cfg58.max_search_m))
	var v58_leave: bool = reason == "flanked" or reason == "flushed"      # V58 SOLDIERS S2
	var q: Dictionary = d.tactics.query_cover(d, s, threats, cfg58, _gun_prefer(), cur_idx, assault, _fire_lines(), anc58, reason == "hit" or v58_leave)   # V58 MAPSPIRIT (hold_point_v58): a Marine holding the point looks for cover round his post (else Vector3.INF as before)
	threat_first = Vector3.INF
	if not q.is_empty() and not load("res://fps/v58/objective_v58.gd").cover_ok(self, q.pos):   # V58 FIXSOLDIER (leash_cover_v58): a cover point past the leash is no cover for a holding soldier
		q = {}
	if q.is_empty() and load("res://fps/v58/objective_v58.gd").self_cover_retry(self):   # V58 FIXCP6 (hold_point_v58): nothing round the post covers him: look round where he stands, keep it inside the leash
		q = d.tactics.query_cover(d, s, threats, cfg58, _gun_prefer(), cur_idx, assault, _fire_lines(), Vector3.INF, reason == "hit" or v58_leave)   # V58 FIXCP6
		if not q.is_empty() and not load("res://fps/v58/objective_v58.gd").cover_in_leash(self, q.pos):   # V58 FIXCP6
			q = {}   # V58 FIXCP6
	if not q.is_empty() and load("res://fps/v61/squad/loader.gd").flag("squadmove_v61") and load("res://fps/v61/squad/hints.gd").in_door(q.pos):
		q = {}      # V61 SQUAD (squadmove_v61; CHK-LIGHTDOOR-A card 1): a door's jamb is no cover (he would hold the door open)
	if q.is_empty():
		return false
	if not LadderV63.cover_pick_ok(self, reason, q, cur_idx, now):      # V63 MEMORY (coverhabit_v63): the chosen point judged (uncovered turn, return, the mind's spot)
		return false
	if cur_idx != -1 and q.idx == cur_idx:
		return state == "COVER" or state == "MOVE_COVER"
	if cur_idx != -1 and state == "COVER" and not control_no_hysteresis and not v58_leave:
		if float(q.score) < cover_score * (1.0 + float(ai.cover.hysteresis)):
			return false
	if load("res://fps/v61/squad/loader.gd").flag("squadcommit_v61"):
		if cur_idx != -1 and not (reason in ["invalidated", "flanked", "flushed", "hit"]) and not load("res://fps/v62/sofpath/loader.gd").flag("sofpath_open_v62") and load("res://fps/v61/squad/commit.gd").refuse_turn(self, q.pos, "cover"):      # V62 SOF-PATH-FIX (sofpath_open_v62): a move to cover is never refused
			return false      # V61 SQUAD (CHK-SQUAD B1): from one cover to another behind him with nothing happening: he keeps the cover he has
		load("res://fps/v61/squad/commit.gd").note_move(self, q.pos)      # V61 SQUAD (squadcommit_v61): cover is always taken (getting to cover is never refused); the move is remembered for the turn gate
	_release_cover(reason if cur_idx != -1 else "")
	if cur_idx != -1 and reason in ["invalidated", "flanked", "flushed", "hit"]:
		s.set_meta("cause_v61", {"k": "cover_lost", "t": d.clock})      # V61 SQUAD (the recorder): he left his cover because it stopped hiding him; read only by track.gd
	if FloorWalkV66.on():   # FLOORWALK (floorwalk_v66 + floorbake_v66, Q2 = A): the body stands against the cover, not a cell off it
		FloorWalkV66.settle_cover(s, q)
	cover = q
	cover_pt = int(q.idx)
	cover_score = float(q.score)
	cover_dir = Vector3((threats[0] as Vector3).x - s.global_position.x, 0.0, (threats[0] as Vector3).z - s.global_position.z)      # V58 SOLDIERS S2
	d.tactics.reserve(cover_pt, s.id)
	d.emit(s.id, "cover_reserve", {"pt": cover_pt, "pos": q.pos, "reason": reason, "hide": q.hide, "score": q.score, "closing": q.closing})
	_set_state("MOVE_COVER")
	_move_to(q.pos, "sprint" if _under_fire(now) else "run", "cover", true)
	return true


func _under_fire(now: float) -> bool:
	return now - last_hit_t < 5.0 or suppression > 0.5


func _release_cover(reason: String) -> void:
	if cover_pt == -1:
		return
	d.emit(s.id, "cover_release", {"pt": cover_pt, "reason": reason if reason != "" else "order"})
	prev_cover_idx = cover_pt
	d.tactics.release(s.id)
	last_cover_release = {"idx": cover_pt, "t": d.clock}
	cover_pt = -1
	cover = {}


func _arrive_cover(now: float) -> void:
	if cover.is_empty():
		_set_state("IDLE")
		return
	_set_state("COVER")
	cover_since = now
	peek_phase = "hide"
	var hc: Array = ai.cover.hide_s
	peek_until = now + s.rng.randf_range(float(hc[0]), float(hc[1]))
	s.crouch_goal = 1.0 if cover.hide == "crouch" else 0.0


func _tick_cover(now: float, fallback: bool) -> void:
	if LadderV63.tick_cover(self, now, fallback):      # V63 CONTRACT (coverhabit_v63)
		return
	if cover.is_empty():
		if fallback and moving and state == "FALLBACK" and V58.flag("retreat_hold_v58"):   # V58 FIXSOLDIER (C1-01): the plain retreat (no cover to fall back to) keeps its state until the move ends
			return
		_set_state("IDLE")
		return
	if moving:
		return
	if state != "COVER" and state != "FALLBACK":
		return
	if Motion.enabled() and state == "COVER" and not fallback and now - cover_since < 0.45 and not _under_fire(now):
		return      # MERGE-02_1 S2 (MO-7): a soldier settles into its cover at least 0.45 s before it may leave it
	var cc: Dictionary = ai.cover
	var tgt_pos: Vector3 = target_belief_pos() if _has_target(now) else Vector3.INF
	# leave reasons (each is logged): invalidated, hit, better point, order, regain LOS
	if tgt_pos != Vector3.INF and peek_phase == "hide":
		var pose: Vector3 = (cover.pos as Vector3) + Vector3(0.0, 0.9 if cover.hide == "crouch" else 1.2, 0.0)
		if bool(beliefs[target_id].los) and d.los(tgt_pos + Vector3(0.0, 1.5, 0.0), pose):
			if _pick_cover("invalidated", now):
				return
	if V58.flag("cover_v58") and not fallback and not control_no_flank_v58 and state == "COVER":
		var fl: Vector3 = _flanker(now)
		if fl != Vector3.INF:      # V58 SOLDIERS S2 (R-P572-25/-32): another enemy sees past my cover (an angle round it): leave it for one that hides me from him too
			threat_first = fl
			if _pick_cover("flanked", now):
				flush_since = -1.0
				return
			threat_first = Vector3.INF
		if suppression >= 1.3:
			if flush_since < 0.0:
				flush_since = now
			elif now - flush_since > 1.2:
				flush_since = -1.0
				var tp: Vector3 = target_belief_pos() if _has_target(now) else Vector3.INF      # sustained fire has flushed me out: a point that hides me from the one shooting
				if tp != Vector3.INF:
					threat_first = tp
				if _pick_cover("flushed", now):
					return
				threat_first = Vector3.INF
		else:
			flush_since = -1.0
	var hh: int = 0
	for ht in hidden_hits:
		if now - float(ht) < 3.0:
			hh += 1
	if hh >= 2 and peek_phase == "hide" and not fallback:
		hidden_hits.clear()
		if _pick_cover("hit", now):
			return
	if order_pending and not fallback:
		_begin_order_move(now)
		return
	if tgt_pos != Vector3.INF and not fallback:
		if now - last_target_los_t > float(cc.unseen_regain_s) and now - cover_since > 4.0:
			if _regain_los(now):
				return
		if now >= better_check_t or control_no_hysteresis:
			better_check_t = now + 8.0      # unchanged from S1
			if _pick_cover("better_point", now):
				return
	# the hide / peek cycle
	if now >= peek_until:
		if peek_phase == "hide":
			peek_phase = "peek"
			var pk: Array = cc.peek_s
			peek_until = now + s.rng.randf_range(float(pk[0]), float(pk[1]))
			s.crouch_goal = 0.0
		else:
			peek_phase = "hide"
			var hd: Array = cc.hide_s
			peek_until = now + s.rng.randf_range(float(hd[0]), float(hd[1])) * (1.5 if (fallback or (squad != null and squad.casualties > 0 and squad.state == "FALLBACK")) else 1.0)
			if now - last_hit_t < 2.0 and hit_times.size() > 0:
				peek_until += s.rng.randf_range(float((cc.hit_extra_hide_s as Array)[0]), float((cc.hit_extra_hide_s as Array)[1]))
			s.crouch_goal = 1.0 if cover.hide == "crouch" else 0.0
	# side peek from tall cover: step out to the peek pose while peeking, back while hidden
	if cover.peek_kind == "side":
		var want: Vector3 = cover.peek_pos if peek_phase == "peek" else cover.pos
		if peek_phase == "peek" and load("res://fps/v61/squad/loader.gd").flag("squadcommit_v61"):
			var cp61: Vector3 = cover.pos
			want = cp61 + (want - cp61).limit_length(load("res://fps/v61/squad/loader.gd").num("peek_step_max_m", 1.2))      # V61 SQUAD (squadcommit_v61): a lean out past the edge, never a 2.5 m step out and back every few seconds
		if s.global_position.distance_to(want) > 0.3:
			_move_to(want, "walk", "peek", false)
	if state == "COVER" and fallback:
		pass


func _regain_check(now: float) -> void:
	pass


func _regain_los(now: float) -> bool:
	if not LadderV63.cover_ok(self, "regain_los", now):      # V63 MEMORY (contactmem_v63): hot holds, warm: one re-angler per squad
		return false
	var threats: Array = _threats()
	if threats.is_empty():
		return false
	var q: Dictionary = d.tactics.query_cover(d, s, threats, ai.cover, _gun_prefer(), cover_pt, false, _fire_lines())
	if q.is_empty() or q.idx == cover_pt:
		return false
	if not LadderV63.cover_pick_ok(self, "regain_los", q, cover_pt, now):      # V63 MEMORY (coverhabit_v63)
		return false
	if not load("res://fps/v58/objective_v58.gd").cover_ok(self, q.pos):   # V58 FIXSOLDIER (leash_cover_v58)
		return false
	_release_cover("regain_los")
	if FloorWalkV66.on():   # FLOORWALK (floorwalk_v66 + floorbake_v66, Q2 = A): the body stands against the cover, not a cell off it
		FloorWalkV66.settle_cover(s, q)
	cover = q
	cover_pt = int(q.idx)
	cover_score = float(q.score)
	d.tactics.reserve(cover_pt, s.id)
	d.emit(s.id, "cover_reserve", {"pt": cover_pt, "pos": q.pos, "reason": "regain_los", "hide": q.hide, "score": q.score, "closing": q.closing})
	_set_state("MOVE_COVER")
	_move_to(q.pos, "run", "cover", true)
	return true


func _open_fight(now: float) -> void:
	# no cover in reach. A Covenant soldier whose squad is advancing and who is not moving this wave holds and shoots (crouched at range);
	# face to face (inside 25 m) a soldier strafes at random and never stands still with line of sight (AI-17 baseline)
	s.crouch_goal = 0.0
	if _has_target(now) and squad != null and squad.team == "cov" and squad.state == "ADVANCE" and not moving:
		var dist0: float = target_belief_pos().distance_to(s.global_position)
		if dist0 > 25.0:
			# an advancing squad does not stand in the open: hop toward the enemy, to cover where there is some (a squad order)
			order_goal = target_belief_pos()
			_begin_order_move(now, load("res://fps/v65/rifix/rmfix.gd").on())      # V65 RMFIX (rmfix_v65): his own hop, judged by the turn gate and remembered
			if moving or not load("res://fps/v61/squad/loader.gd").flag("squadcommit_v61"):
				return
			# V61 SQUAD (squadcommit_v61): no hop (he stands on the line that would call him back): he fights from where he is, the rest of the open fight
			_set_state("OPEN")
	if stand_ground:
		return
	if _has_target(now) and target_los and target_belief_pos().distance_to(s.global_position) < 25.0:
		if Controls.on("no_strafe"):
			return
		if load("res://fps/v61/squad/loader.gd").flag("squadcommit_v61"):
			load("res://fps/v61/squad/commit.gd").open_hold(self, now)
			return      # V61 SQUAD (squadcommit_v61): no left-right strafe dance in the open (doctrine pattern 5: return fire from where you are, kneeling and rising: never a statue)
		strafe_t -= 0.1
		if strafe_t <= 0.0 or now >= strafe_until:
			strafe_t = s.rng.randf_range(0.4, 1.3)
			strafe_dir = -strafe_dir if s.rng.randf() < 0.8 else strafe_dir
			strafe_until = now + strafe_t + 0.15
			var to_t: Vector3 = target_belief_pos() - s.global_position
			to_t.y = 0.0
			var fwd: Vector3 = to_t.normalized()
			var side: Vector3 = fwd.cross(Vector3.UP).normalized() * strafe_dir
			# the odd step forward or back (R1 AI-17), and a 10-20 % chance at each change to dodge: a quicker hop with a visual roll
			var depth: float = 0.0
			var r1: float = s.rng.randf()
			if r1 < 0.15:
				depth = 0.55
			elif r1 < 0.3:
				depth = -0.55
			var spd: float = float(s.def.run) * 0.55      # 2.5 m/s: well under the 3.0 m/s walk/run line (separation and the ellipse move it by +-0.4), so a strafe never flickers between gaits (R2 MO-11)
			var dodge: bool = s.rng.randf() < 0.15
			if dodge:
				spd = float(s.def.run) * 0.55
				strafe_boost_until = now + 0.5
				if s.motion != null:
					s.motion.dodge_roll(strafe_dir)
			strafe_vec = (side + fwd * depth).normalized() * spd
			# keep to open floor: a blocked step flips the side
			if not d.nav.is_free_pos(s.global_position + strafe_vec.normalized() * 1.4):
				strafe_dir = -strafe_dir
				strafe_vec = (-side + fwd * depth).normalized() * spd
				if not d.nav.is_free_pos(s.global_position + strafe_vec.normalized() * 1.4):
					strafe_vec = Vector3.ZERO
	elif _has_target(now):
		_move_to(d.nav.nearest_free(target_belief_pos()), "run", "regain", false)
	# out of range: close the distance in legs
	if _has_target(now):
		var tp: Vector3 = target_belief_pos()
		var dist: float = tp.distance_to(s.global_position)
		var pref: float = float(s.weapon.def.get("preferred_m", 20.0))
		if dist > maxf(pref * 1.6, float(s.weapon.range_m()) * 0.9):
			var dir: Vector3 = tp - s.global_position
			dir.y = 0.0
			_move_to(d.nav.nearest_free(s.global_position + dir.normalized() * minf(12.0, dist - pref)), "run", "advance", false)
	if not moving and load("res://fps/v61/squad/loader.gd").flag("squadcommit_v61"):
		load("res://fps/v61/squad/commit.gd").open_hold(self, now)      # V61 SQUAD (squadcommit_v61): holding in the open (a refused or clamped goal), he kneels and rises: never a statue


## ---- orders, fallback, flee --------------------------------------------------------------------------------------------

## V57_1 C2 (R-T18-7): the squad's order to a bunched soldier: go to `dest` (a cover point when `q` is not empty), through the normal move.
func order_spread(dest: Vector3, q: Dictionary, hold_s: float) -> void:
	_release_cover("spread")
	if not q.is_empty():
		cover = q
		cover_pt = int(q.idx)
		cover_score = float(q.score)
		d.tactics.reserve(cover_pt, s.id)
		d.emit(s.id, "cover_reserve", {"pt": cover_pt, "pos": q.pos, "reason": "spread", "hide": q.hide, "score": q.score, "closing": q.closing})
		_set_state("MOVE_COVER")
		_move_to(q.pos, "run", "cover", true)
	else:
		_set_state("ADVANCE")
		_move_to(dest, "run", "spread", false)
	d.emit(s.id, "spread_order", {"dest": dest, "cover": not q.is_empty()})
	spread_move_id = move_id
	spread_until = d.clock + hold_s


## V58 PATHS (squads_v58): the flanker's route, a path through `mid` to `end`; the order is kept until the move is done or flank_hold_s (the way a spread-out order is)
func order_flank(end: Vector3, mid: Vector3) -> void:
	_release_cover("flank")
	_set_state("ADVANCE")
	_move_to(end, "run", "flank", false, mid)
	spread_move_id = move_id
	spread_until = d.clock + SqV58.num("flank_hold_s", 55.0)
	flank_until = d.clock + SqV58.num("flank_hold_s", 55.0)


## V58 PATHS (squads_v58): a straggler is sent back toward its squad: a real move order, kept for `hold_s` so nothing re-plans it away (never a push)
func order_regroup(dest: Vector3, hold_s: float) -> void:
	_release_cover("regroup")
	_set_state("ADVANCE")
	_move_to(dest, "sprint", "regroup", false)      # a straggler sprints to catch up
	spread_move_id = move_id
	spread_until = d.clock + hold_s
	regroup_t = d.clock


func order_advance(goal: Vector3) -> void:
	order_goal = goal
	order_pending = true


func _begin_order_move(now: float, own_hop_v65 := false) -> void:      # V65 RMFIX: own_hop_v65 = brain._open_fight's own hop (rmfix_v65 on)
	order_pending = false
	if order_goal == Vector3.INF:
		return
	var to: Vector3 = order_goal - s.global_position
	to.y = 0.0
	var step: float = minf(12.0, to.length())
	var p: Vector3 = d.nav.nearest_free(s.global_position + to.normalized() * step)
	if squad != null and squad.contact:
		# keep within about 5 m of a squadmate who is holding: leapfrog legs, not a run-away
		var best_mate := Vector3.INF
		var bd2 := 1e9
		for mid in squad.members:
			var m = d.by_id.get(mid)
			if m != null and m.alive and m != s and not squad.movers.has(mid):
				var dd2: float = (m.global_position as Vector3).distance_to(s.global_position)
				if dd2 < bd2:
					bd2 = dd2
					best_mate = m.global_position
		if best_mate != Vector3.INF:
			var off: Vector3 = p - best_mate
			off.y = 0.0
			if off.length() > 6.0:
				p = d.nav.nearest_free(best_mate + off.normalized() * 6.0)
	var threats: Array = _threats()
	if threats.is_empty():
		threats = [order_goal]
	d.ensure_nav()
	var cfg: Dictionary = (ai.cover as Dictionary).duplicate()
	cfg.max_search_m = 9.0
	if load("res://fps/v58/objective_v58.gd").cover_bound(self):   # V58 FIXSOLDIER (leash_cover_v58, C4-05): an order leg of a holding soldier ends inside his leash, and its cover with it (the Kerel alarm walked the core guard out by cover hops)
		p = load("res://fps/v58/objective_v58.gd").leash_dest(self, p, "advance", false)
		cfg.max_search_m = load("res://fps/v58/objective_v58.gd").cover_search_m(self, p, 9.0)
	var q: Dictionary = {}
	if float(cfg.max_search_m) > 0.5 and LadderV63.order_hop_cover(self):      # V63 FIX2 (sentrypace_v63): no cover query on a hop with no threat known
		q = d.tactics.query_cover(d, s, threats, cfg, _gun_prefer(), cover_pt, true, _fire_lines(), p)
	if not q.is_empty() and not load("res://fps/v58/objective_v58.gd").cover_ok(self, q.pos):   # V58 FIXSOLDIER
		q = {}
	if not q.is_empty() and own_hop_v65 and not load("res://fps/v65/rifix/rmfix.gd").own_pick_ok(self, q, now):      # V65 RMFIX: his own hop's cover, judged as his own pick
		return      # V65 RMFIX
	if not q.is_empty() and not own_hop_v65 and not LadderV63.cover_pick_ok(self, "squad_place", q, cover_pt, now):      # V63 MEMORY (coverhabit_v63): the squad's order hop, judged for a return  # V65 RMFIX: not on his own hop
		return
	if not q.is_empty():
		_release_cover("order")
		cover = q
		cover_pt = int(q.idx)
		cover_score = float(q.score)
		d.tactics.reserve(cover_pt, s.id)
		d.emit(s.id, "cover_reserve", {"pt": cover_pt, "pos": q.pos, "reason": "order", "hide": q.hide, "score": q.score, "closing": q.closing})
		if own_hop_v65:      # V65 RMFIX
			load("res://fps/v65/rifix/rmfix.gd").taken(self, q.pos)      # V65 RMFIX: the hop is remembered for the turn gate
		_set_state("MOVE_COVER")
		_move_to(q.pos, "run", "cover", true)
	else:
		_release_cover("order")
		_set_state("ADVANCE")
		_move_to(p, "run", "advance", false)


func _begin_fallback(now: float) -> bool:
	var ec: Vector3 = squad.enemy_centre
	if ec == Vector3.INF:
		return false
	var q: Dictionary = d.tactics.query_fallback(d, s, ec, 8.0, ai.cover)
	if not q.is_empty() and not load("res://fps/v58/objective_v58.gd").cover_ok(self, q.pos):   # V58 FIXSOLDIER (leash_cover_v58): fallback cover past the leash is no fallback for a holding soldier: the plain retreat below (clamped by leash_dest)
		q = {}
	if q.is_empty():
		if not SqV58.on() or fb_open_done == squad.fallback_t:
			return false
		# V58 PATHS: no cover to fall back to: a plain retreat, 12 m straight away from the enemy (once per fallback order), still in its wave
		fb_open_done = squad.fallback_t
		var away: Vector3 = s.global_position - ec
		away.y = 0.0
		_release_cover("order")
		cover = {}
		_set_state("FALLBACK")
		_move_to(d.nav.nearest_free(s.global_position + away.normalized() * 12.0), "sprint", "fallback", true)
		return true
	_release_cover("order")
	if FloorWalkV66.on():   # FLOORWALK (floorwalk_v66 + floorbake_v66, Q2 = A): the body stands against the cover, not a cell off it
		FloorWalkV66.settle_cover(s, q)
	cover = q
	cover_pt = int(q.idx)
	d.tactics.reserve(cover_pt, s.id)
	d.emit(s.id, "cover_reserve", {"pt": cover_pt, "pos": q.pos, "reason": "order", "hide": q.hide, "score": 0.0, "closing": 0.0})
	_set_state("FALLBACK")
	_move_to(q.pos, "sprint", "fallback", true)
	return true


func schedule_flee(t: float) -> void:
	flee_at = t


func _begin_flee(now: float) -> void:
	var fc: Dictionary = ai.flee
	_release_cover("flee")
	_set_state("FLEE")
	flee_until = now + s.rng.randf_range(float((fc.flee_s as Array)[0]), float((fc.flee_s as Array)[1]))
	d.emit(s.id, "flee", {"reason": "leader_down"})
	if squad != null:
		squad.bark(d, s, "flee")
	s.crouch_goal = 0.0
	s.gesture_start("flee")
	_flee_leg(now)


func _flee_leg(now: float) -> void:
	var from := Vector3.INF
	var bd := 1e9
	for e in d.enemies_of(s.team):
		var dd: float = (e.global_position as Vector3).distance_to(s.global_position)
		if dd < bd:
			bd = dd
			from = e.global_position
	if from == Vector3.INF:
		from = s.global_position - (-s.global_transform.basis.z)
	var away: Vector3 = s.global_position - from
	away.y = 0.0
	away = away.normalized()
	var spot: Vector3 = d.nav.nearest_free(s.global_position + away * 16.0)
	_move_to(spot, "sprint", "flee", false)


func _tick_flee(now: float) -> void:
	if now < flee_until:
		if not moving:
			_flee_leg(now)
		return
	# cower, then join the nearest living leader
	if cower_until < 0.0:
		cower_until = now + s.rng.randf_range(float((ai.flee.cower_s as Array)[0]), float((ai.flee.cower_s as Array)[1]))
		_stop_move()
		s.crouch_goal = 1.0
		return
	if now >= cower_until:
		s.crouch_goal = 0.0
		cower_until = -1.0
		flee_at = -1.0
		_set_state("IDLE")
		var lead = d.by_id.get(squad.leader_id) if squad != null else null
		if lead != null and lead.alive:
			post = lead.global_position
		else:
			post = Vector3.INF


## ---- movement: dashes in legs, pauses between legs ---------------------------------------------------------------------

func _stop_move() -> void:
	moving = false
	defer_v60 = {}   # V60 SQUAD (navguard_v60)
	legs.clear()
	cur_path = PackedVector3Array()
	path_i = 0


func _move_to(dest: Vector3, mode: String, reason: String, _is_cover: bool, via := Vector3.INF) -> void:
	if load("res://fps/v62/sofpath/loader.gd").flag("sofpath_turn_v62") and load("res://fps/v61/squad/commit.gd").leash_stand(self, dest, reason, _is_cover):
		return      # V62 SOF-PATH-FIX (sofpath_turn_v62; CAUSES item 5): at his leash, a move the leash would turn into a walk home: he fights where he stands
	dest = load("res://fps/v58/objective_v58.gd").leash_dest(self, dest, reason, _is_cover)   # V58 MAPSPIRIT (hold_point_v58): a Marine holding the point never walks off past his leash (else dest unchanged)
	if not _is_cover and load("res://fps/v61/squad/loader.gd").flag("squadcommit_v61"):
		dest = load("res://fps/v61/squad/commit.gd").clamp_in(self, dest, reason)      # V61 SQUAD (squadcommit_v61): his own fight's goal stays inside the line that would call him back
		if dest == Vector3.INF:
			return      # V61 SQUAD: on the line already: no zero-length hop
	if not _is_cover and load("res://fps/v61/squad/loader.gd").flag("squadcommit_v61") and load("res://fps/v61/squad/commit.gd").refuse_turn(self, dest, reason):
		return      # V61 SQUAD (squadcommit_v61): no turn round of his own fight without a cause (fps/v61/squad/commit.gd)
	if (mode == "run" or mode == "sprint") and load("res://fps/v61/squad/loader.gd").flag("squadcommit_v61"):
		s.crouch_goal = 0.0      # V61 SQUAD (CHK-SQUAD B2): the kneel-and-rise phase never carries into a run (followers sprinted fully crouched)
	if via != Vector3.INF and load("res://fps/v58/objective_v58.gd").cover_bound(self):   # V58 FIXSOLDIER (leash_cover_v58, C4-05): the swing point of a flank is a destination too (the core guard was sent 26 m past his leash round the enemy)
		via = load("res://fps/v58/objective_v58.gd").leash_dest(self, via, reason, false)
	if Spread.enabled() and not _is_cover and reason != "spread":      # V57_1 C2 round 2: no goal on a soldier (path side, no force)
		dest = Spread.clear_goal(d, s, dest)
	if moving and not legs.is_empty() and (legs[legs.size() - 1] as Vector3).distance_to(dest) < 1.0:
		move_mode = mode
		return
	d.ensure_nav()
	if G60.guard_on() and not d.nav.take_search_v60():
		# V60 SQUAD (navguard_v60): over this tick's path budget: the move is taken now (its reason, mode and goal), its route is planned on a later tick
		# (_act asks again each tick; meanwhile he walks straight at the goal while the grid sees a free line, else he waits a tick)
		move_mode = mode
		move_reason = reason
		move_id += 1
		legs.clear()
		legs.append(Vector3(dest.x, 0.0, dest.z))
		defer_v60 = {"dest": dest, "via": via, "reason": reason}
		cur_path = PackedVector3Array()
		path_i = 0
		moving = true
		leg_pause_until = 0.0
		if reason != "peek" and reason != "strafe" and reason != "disembark" and squad != null and s.rng.randf() < float(ai.bark.moving_p):
			squad.bark(d, s, "moving")
		return
	defer_v60 = {}
	var full: PackedVector3Array = d.nav.find_path(s.global_position, dest) if not (SqV58.path_on() and (reason in ["advance", "spread", "return", "search"] or via != Vector3.INF)) else SqV58.plan(d, s, s.global_position, dest, via)      # V58 PATHS: a long move bows through a seeded point; a flank goes through its own
	if d.nav.get("r7_floor") == true and via == Vector3.INF and load("res://fps/v61/squad/loader.gd").flag("squaddeck_v61") and _same_sheet_near_v61(dest):
		full = d.nav.find_path_local(s.global_position, dest)      # V61 SQUAD-FIX (A3 C1): a short move on one deck walks the deck's own A*, never the zone route's detour to a link point and back
	move_mode = mode
	move_reason = reason
	move_id += 1
	_cut_legs(full, dest)
	cur_path = PackedVector3Array()
	path_i = 0
	moving = true
	leg_pause_until = 0.0
	if reason != "peek" and reason != "strafe" and reason != "disembark" and squad != null and s.rng.randf() < float(ai.bark.moving_p):
		squad.bark(d, s, "moving")


## The path cut into legs of at most leg_max metres; every cut but the last is jittered sideways (V59's body of _move_to, moved here unchanged so the
## V60 deferred plan cuts the same legs).
func _cut_legs(full: PackedVector3Array, dest: Vector3) -> void:
	legs.clear()
	# cut the path into legs of at most leg_max metres; every cut but the last is jittered sideways
	var mv: Dictionary = ai.move
	var leg_max: float = float(mv.leg_max_m)
	if control_one_leg:
		leg_max = 1e9
	var acc := 0.0
	var prev: Vector3 = s.global_position
	for i in full.size():
		var p: Vector3 = full[i]
		var seg: float = prev.distance_to(p)
		while acc + seg > leg_max and seg > 0.01:
			var t: float = (leg_max - acc) / seg
			var cut: Vector3 = prev.lerp(p, t)
			var dir: Vector3 = (p - prev).normalized()
			var perp := Vector3(-dir.z, 0.0, dir.x)
			var jit: Vector3 = d.nav.nearest_free(cut + perp * s.rng.randf_range(-float(mv.jitter_m), float(mv.jitter_m)))
			if d.nav.get("r7_floor") == true and load("res://fps/v64/pathfix/loader.gd").legcut_on() and int(d.nav.sheet_at(jit)) != int(d.nav.sheet_at(cut)):
				jit = d.nav.nearest_free(cut)      # V64 PATHFIX (pathfix_legcut_v64): a jittered cut that lands on another floor sheet is a needless cross-sheet leg; the cut itself (the rng draw above is kept)
			legs.append(jit)
			prev = cut
			seg = prev.distance_to(p)
			acc = 0.0
		acc += seg
		prev = p
	legs.append(Vector3(dest.x, 0.0, dest.z) if full.is_empty() else full[full.size() - 1])


## V60 SQUAD (navguard_v60): the leg's route this tick, inside the path budget. A move taken over budget (defer_v60) is planned whole first (the same
## legs V59 cuts). Over budget again: false, and _act walks him straight at the leg's end while the grid sees a free line, else he waits this tick.
func _plan_leg_v60() -> bool:
	if not d.nav.take_search_v60() and wait_v60 < int(G60.num("budget_wait_max", 6.0)):
		wait_v60 += 1      # over budget: wait a tick; after budget_wait_max ticks he goes ahead anyway (nobody starves at the back of the spawn order)
		return false
	wait_v60 = 0
	if not defer_v60.is_empty():
		var dest: Vector3 = defer_v60.dest
		var via: Vector3 = defer_v60.via
		var reason: String = String(defer_v60.reason)
		defer_v60 = {}
		var full: PackedVector3Array = d.nav.find_path(s.global_position, dest) if not (SqV58.path_on() and (reason in ["advance", "spread", "return", "search"] or via != Vector3.INF)) else SqV58.plan(d, s, s.global_position, dest, via)
		_cut_legs(full, dest)
		if legs.size() > 1:
			return false      # the first leg's own route waits for the next tick's budget (one search per soldier per tick)
	cur_path = _leg_path_v61(legs[0])
	path_i = 0
	return true


func _act(dt: float, now: float) -> void:
	if CrewV58.brain_act(self, dt, now):      # V58 VEHCREW (crew_ai_v58): riding a seat (no legs; the driver and the gunner work the vehicle, not the rifle)
		return
	var rl: bool = s.weapon.is_reloading()
	if rl and not was_reloading and squad != null:
		squad.bark(d, s, "reload")
	was_reloading = rl
	s.aim_valid = false
	s.trigger = false
	s.charge_wanted = false
	var speed: float = 0.0
	var vel := Vector3.ZERO
	# movement
	if moving:
		if now < leg_pause_until and DoorV58.on() and DoorV58.in_door(d, s):
			leg_pause_until = 0.0      # V58 PATHS: nobody stops to breathe in a doorway
		if now < leg_pause_until:
			vel = Vector3.ZERO
		else:
			if cur_path.is_empty() and G60.guard_on():   # V60 SQUAD (navguard_v60): the route inside the path budget
				if not _plan_leg_v60():
					var lp: Vector3 = legs[0]
					if d.nav.line_free(s.global_position, lp):
						cur_path = PackedVector3Array([Vector3(lp.x, 0.0, lp.z)])   # a straight walk the grid sees free costs no search
						path_i = 0
			elif cur_path.is_empty():
				var tgt_leg: Vector3 = legs[0]
				cur_path = _leg_path_v61(tgt_leg)
				path_i = 0
			if cur_path.is_empty():
				pass      # V60 SQUAD: no route yet this tick (over the path budget, no straight line): he waits a tick, vel stays zero
			else:
				vel = _walk_v60(now)
	_act_rest_v60(dt, now, vel)


## V60 SQUAD: V59's walk of the current route (the body of _act's movement, moved unchanged so the guard can skip it for a tick with no route).
func _walk_v60(now: float) -> Vector3:
	var vel := Vector3.ZERO
	if (move_mode == "run" or move_mode == "sprint") and load("res://fps/v61/squad/loader.gd").flag("squadcommit_v61"):
		s.crouch_goal = 0.0      # V61 SQUAD (CHK-SQUAD B2): a running soldier runs standing (a kneel phase or a fidget set before the run never carries into it)
	if true:
		if true:
			var wp: Vector3 = cur_path[mini(path_i, cur_path.size() - 1)]
			var to := Vector3(wp.x - s.global_position.x, 0.0, wp.z - s.global_position.z)
			var dd := to.length()
			var last_in_path: bool = path_i >= cur_path.size() - 1
			if dd < (0.3 if last_in_path else 0.7):
				path_i += 1
				if path_i >= cur_path.size():
					# a leg ended
					legs.pop_front()
					cur_path = PackedVector3Array()
					path_i = 0
					if legs.is_empty():
						moving = false
						_on_move_done(now)
					else:
						leg_pause_until = now + float(ai.move.leg_pause_s)
			else:
				var base: float = float(s.def.sprint) if move_mode == "sprint" else float(s.def.run) if move_mode == "run" else float(s.def.crouch_speed) if move_mode == "crouch" else float(s.def.walk)
				if state == "FLEE":
					base = float(s.def.sprint)
				elif SqV58.on() and squad != null and not squad.contact and move_mode == "run" and not squad.strag_v58.has(s.id):
					base = minf(base, float(squad.pace_v58))      # V58 PATHS: before contact a squad travels at its slowest member's pace
				if MovePaceV67.on() and state != "FLEE" and squad != null and not squad.contact and (move_mode == "run" or move_mode == "walk") and move_reason != "cover" and move_reason != "peek":
					base = maxf(base, MovePaceV67.mps())      # #122 MOVEPACE (movepace_v67; Claude1 03:26Z: a FLOOR, not a cap): no contact, a move order runs at least 0.8x the player's run (3.6 m/s); a unit's own faster run stays
				vel = to / dd * base
				if MoveNoise.on():   # V67S4b NOISE (movenoise_v67): the path velocity wanders, weaves and changes pace (still toward the waypoint)
					vel = MoveNoise.soldier_vel(s.id, vel, now, dd, last_in_path, 1.0 if (state == "FLEE" or move_reason == "cover" or move_mode == "sprint") else float(s.def.sprint) / maxf(base, 0.01), not (move_mode == "run" and base >= float(s.def.run)))   # pace noise only below his top speed; sprints and cover dashes keep their speed   # S4e PACE: a runner at his own run gets the weave, not the pace swing (Claude2 ruling 13:09Z: runners keep a median >= 4.30 m/s at noise 1.5)
				if DoorV58.on() and move_reason != "cover" and state in ["ADVANCE", "IDLE", "SEARCH", "DISEMBARK"] and not _has_target(now):
					vel *= DoorV58.hold(d, s, cur_path, path_i, now)      # V58 PATHS: the next soldier waits his turn at the door (a creep, then a stop at its edge)
	return vel


## V60 SQUAD: the rest of V59's _act after the movement (moved unchanged).
func _act_rest_v60(dt: float, now: float, vel_in: Vector3) -> void:
	var vel := vel_in
	# MERGE-02_1 S2 (AI-17): a strafe in the open is a sideways velocity (facing the target); it does not stop between steps
	if not moving and now < strafe_until and not Controls.on("no_strafe"):
		vel = strafe_vec
	# separation (personal radius, and a soft squad spacing while moving); the hard rule is the director's
	var sep := Vector3.ZERO
	var pers: float = float(ai.spacing.personal_m)
	for o in (d.soldiers if Spread.pushes_on() else []):      # V57_1 C2: no separation force when soldiers spread by orders
		if o == s or not o.alive:
			continue
		var off: Vector3 = s.global_position - o.global_position
		off.y = 0.0
		var dl := off.length()
		var rad := pers
		if moving and o.squad == s.squad:
			rad = float(ai.spacing.squad_min_m) * 0.8
		if dl < rad and dl > 0.001:
			sep += off / dl * (rad - dl) / rad
	if not control_spacing_off:
		vel += sep * (2.0 if not (state == "MOVE_COVER" and _under_fire(now)) else 0.8)
	s.move_goal = vel
	s.speed_cmd = vel.length()
	_act_look_aim(dt, now)


func _on_move_done(now: float) -> void:
	if flank_until > now:
		flank_until = -1.0      # V58 PATHS: the flank route is walked
	if state == "MOVE_COVER":
		_arrive_cover(now)
	elif state == "SEARCH":
		state = "SEARCH"
	elif state == "ADVANCE":
		_set_state("IDLE")
	elif state == "FALLBACK":
		cover_since = now
		peek_phase = "hide"
		peek_until = now + s.rng.randf_range(2.0, 4.0)
		s.crouch_goal = 1.0
	elif state == "DISEMBARK":
		pass


## ---- facing, aiming, trigger ------------------------------------------------------------------------------------------------

func _act_look_aim(dt: float, now: float) -> void:
	var tgt = d.target_by_id(target_id) if target_id != -1 else null
	var has_t: bool = _has_target(now) and tgt != null and tgt.alive
	# facing
	var look := Vector3.ZERO
	if now < alert_until and alert_dir.length() > 0.1 and not (has_t and target_los):
		look = alert_dir
	elif has_t and (target_los or now - last_target_los_t < 1.5):
		look = target_belief_pos() - s.global_position
	elif has_t and (state == "COVER" or state == "FALLBACK") and s.team == "cov" and not control_no_cover_look_v58 and V58.flag("cover_look_v58"):
		# V58 FOEFIRE (cover_look_v58): in cover with a target it has lost sight of, a Covenant soldier faces where it BELIEVES the target is (its own belief, nothing
		# new), also while it steps out to a side peek. Before, with sight lost 1.5 s and no move, `look` stayed zero and the body held its last heading: after a
		# side step that was along the step, 90 deg off the threat, so the peek's sight cone (110 deg mid, 70 far) missed the target (docs/notes/v58/foefire/HANDBACK.md).
		look = target_belief_pos() - s.global_position
	elif s.move_goal.length() > 0.3:
		look = s.move_goal
	elif sentry_v58 and not control_no_sweep_v58 and state in ["IDLE", "COVER"] and post_facing != Vector3.ZERO and V58.flag("sentry_watch_v58"):
		# V58 FIXLATE (sentry_watch_v58): a defender holding a post, standing still with nothing seen for 1.5 s, looks round it (left and right of the post's
		# facing, or of the last place it believed an enemy was) instead of holding its last heading for good. What it may know is unchanged: it still sees
		# only through its cone and with a clear ray (_can_see); this only turns the head. Deterministic (the clock and the id, no draw).
		var base: Vector3 = post_facing
		if has_t:
			var to_b: Vector3 = target_belief_pos() - s.global_position
			to_b.y = 0.0
			if to_b.length() > 0.5:
				base = to_b.normalized()
		look = base.rotated(Vector3.UP, sin(now * TAU / SENTRY_PERIOD_S + float(s.id) * 1.7) * SENTRY_SWEEP_RAD)
	elif state == "IDLE" and post_facing != Vector3.ZERO:
		look = post_facing.rotated(Vector3.UP, sin(now * 0.5 + float(s.id)) * 0.35)
	var look63: Vector3 = LadderV63.look(self, now, look)      # V63 CONTRACT (closethreat_v63 / contactmem_v63; INF: unchanged)
	if look63 != Vector3.INF:
		look = look63
	look.y = 0.0
	s.look_dir = look
	if not has_t:
		time_on_target = 0.0
		in_burst = false
		return
	# aim point: the belief (the chest height), led a little for slow bolts; never the true position
	var b: Dictionary = beliefs[target_id]
	var age: float = clampf(now - float(b.t_seen), 0.0, 0.4)
	var bp: Vector3 = b.pos
	if control_perfect_aim and tgt != null:
		bp = tgt.chest_pos()
		age = 0.0
	var vel: Vector3 = b.vel
	var aim: Vector3 = bp + Vector3(vel.x, 0.0, vel.z) * age * (float(ai.aim.get("vel_lead_k", 1.0)) if Motion.enabled() else 1.0)      # MERGE-02_1 S2: a target that reverses over 0.9 s (not in one tick) is extrapolated too well by a full lead
	if s.weapon.kind() == "bolt":
		var dist: float = aim.distance_to(s.global_position)
		var lead: float = float(ai.aim.lead)
		aim += Vector3(vel.x, 0.0, vel.z) * (dist / float(s.weapon.def.speed_mps)) * lead
	s.aim_target = aim
	s.aim_valid = target_los or now - last_target_los_t < 0.3 or control_perfect_aim
	s.aim_speed_dps = float(ai.aim.track_dps)
	if target_los:
		time_on_target += dt
	# the aim error scalars (R1 AI-5)
	var akern = Cpp.aim_kern() if (Cpp.on() and not control_perfect_aim and not control_accuracy_x10) else null   # CPPSOLDIER (cppsoldier_v66): the same scalars in C++
	var a_in := PackedFloat64Array()
	if akern != null:
		var tv0: Vector3 = tgt.velocity if tgt.get("velocity") != null else Vector3.ZERO
		a_in = PackedFloat64Array([aim.distance_to(s.global_position), time_on_target, Vector2(tv0.x, tv0.z).length(), float(tgt.crouch if tgt.get("crouch") != null else 0.0), s.speed_now, now - s.last_flinch_t])
	if akern != null and not Cpp.shadow:
		var ar: PackedFloat64Array = akern.aim_sigma(a_in, Cpp.aim_cfg(self))
		s.aim_error_deg = ar[0]
		s.burst_origin_deg = ar[1]
		Cpp.stats.aim_calls += 1
	else:
		var am: Dictionary = ai.aim
		var dist2: float = aim.distance_to(s.global_position)
		var sigma: float = float(am.error_deg_at_20m) * (dist2 / 20.0) * float(am.difficulty)
		var steady: float = clampf((time_on_target - float(am.first_s)) / (float(am.ease_s) - float(am.first_s)), 0.0, 1.0)
		var tmult: float = lerpf(float(am.first_mult), 1.0, steady)
		sigma *= tmult
		if Motion.enabled():
			sigma *= float(am.get("error_scale_m021", 0.9))      # MERGE-02_1 S2: re-centres AI-5 (c) after the soldiers' random streams were mixed (see D-S2 notes)
		var tv: Vector3 = tgt.velocity if tgt.get("velocity") != null else Vector3.ZERO
		if Motion.enabled():
			# MERGE-02_1 S2: a target now reverses over ~0.9 s instead of one tick, so how hard it is to hit grows smoothly with its speed (not a switch at 3 m/s)
			sigma *= 1.0 + (float(am.get("target_fast_mult_m021", 3.0)) - 1.0) * clampf(Vector2(tv.x, tv.z).length() / float(am.target_fast_mps), 0.0, 1.0)
		elif Vector2(tv.x, tv.z).length() > float(am.target_fast_mps):
			sigma *= float(am.target_fast_mult)
		if float(tgt.crouch if tgt.get("crouch") != null else 0.0) > 0.5:
			sigma *= float(am.target_crouch_mult)
		if s.speed_now > 1.0:
			sigma *= float(am.shooter_moving_mult)
		if now - s.last_flinch_t < 0.6:
			sigma *= float(am.flinch_mult)
		var acc_origin := 1.0
		if s.team == "cov" and V58.flag("cov_accuracy_v58"):      # V58 SOLDIERS S1 (R-P572-22/-33, G9): per-species aim error, dangerous but beatable
			var am58: Dictionary = (V58.value("soldiers", "accuracy_mult", {}) as Dictionary).get(s.type_id, {})
			sigma *= float(am58.get("sigma", 1.0))
			acc_origin = float(am58.get("origin", 1.0))
		if control_perfect_aim:
			sigma = 0.0
		if control_accuracy_x10:
			sigma *= 0.1
		s.aim_error_deg = sigma
		# the burst starts off to one side and walks back; the longer the soldier has had this target, the smaller that first miss (AI-5)
		s.burst_origin_deg = 0.0 if control_perfect_aim else rad_to_deg(atan(float(am.burst_origin_m_at_20m) / 20.0)) * lerpf(1.0, 0.25, steady) * acc_origin
		if akern != null:   # CPPSOLDIER shadow: the C++ answer against the GDScript block above
			var ar2: PackedFloat64Array = akern.aim_sigma(a_in, Cpp.aim_cfg(self))
			Cpp.stats.aim_checks += 1
			if ar2[0] != s.aim_error_deg or ar2[1] != s.burst_origin_deg:
				Cpp.stats.aim_diff += 1
	# the trigger
	if FoeFire.grenade_try(self, tgt, now):      # V58 FOEFIRE (foe_grenade_v58): a plasma grenade at a player's vehicle (no gun fire while throwing); false at once for any other target
		return
	_fire_control(tgt, now)


func _fire_control(tgt, now: float) -> void:
	var gun = s.weapon
	var can: bool = false
	if state == "COVER" or state == "FALLBACK":
		can = peek_phase == "peek" and not moving or (cover.get("peek_kind", "") == "side" and peek_phase == "peek")
	elif state == "OPEN" or state == "IDLE" or state == "ADVANCE":
		can = true
	elif state == "MOVE_COVER" or state == "SEARCH":
		can = false
	if state == "COVER" and peek_phase == "peek" and cover.get("peek_kind", "") == "stand" and s.crouch > 0.3:
		can = false      # still standing up
	can = LadderV63.fire_ok(self, now, can, tgt)      # V63 CONTRACT (E2 holding element, retreat fire, NOBLIND; all off: unchanged)
	if not can:
		in_burst = false
		return
	if not (target_los or control_perfect_aim or LadderV63.suppress_ok(self, now)):      # V63 MEMORY (contactmem_v63): the squad's own hot spot may be suppressed
		in_burst = false
		return     # hold fire on a target that cannot be seen (C4 default)
	if now < react_until:
		return
	var dist: float = s.global_position.distance_to(tgt.global_position)
	if dist > gun.range_m():
		return
	# aimed: the gun points within a few degrees of the aim point
	var to_aim: Vector3 = (s.aim_target - s.muzzle_pos()).normalized()
	if s.aim_dir.angle_to(to_aim) > deg_to_rad(6.0):
		return
	# friendly line of fire: a 0.75 m capsule round the shot line
	var fil_w: int = Brains.friend_line(d, s) if Brains.on() else -1   # BRAINTHREADS: the worker brain's answer for the last aim line (-1 = none)
	var fil_now: bool = (fil_w == 1) if fil_w >= 0 else _friend_in_line(s.muzzle_pos(), s.aim_target)   # one answer for both uses below (the same pure call was made twice)
	if not control_ignore_friends:
		if fil_now:
			s.friend_in_line_now = true
			if friend_blocked_since < 0.0:
				friend_blocked_since = now
			if now - friend_blocked_since > 1.0 and not moving:
				var perp := Vector3(-(s.aim_target.z - s.global_position.z), 0.0, s.aim_target.x - s.global_position.x).normalized()
				var p: Vector3 = d.nav.nearest_free(s.global_position + perp * 2.0 * strafe_dir)
				_move_to(p, "walk", "sidestep", false)
			return
	s.friend_in_line_now = fil_now
	friend_blocked_since = -1.0
	# bursts: fire for a burst, then a gap
	if not in_burst:
		if now < gap_until:
			return
		in_burst = true
		var bs: Array = ai.aim.burst_s
		burst_until = now + s.rng.randf_range(float(bs[0]), float(bs[1]))
		burst_charge_v58 = false
		if gun.has_charge() and V58.flag("charge_burst_v58") and _in_charge_band(gun, dist):
			# V58 FOEFIRE (charge_burst_v58): a charged bolt only on a burst chosen for it and held until the bolt leaves (the charge lasts time_s; a 0.3-0.8 s
			# burst let it go and threw the charge away, so a Grunt's pistol never fired at 8-22 m). Only when the peek has room for it.
			var ct: float = float((gun.def.charge as Dictionary).time_s)
			var room: float = (peek_until - now) if (state == "COVER" or state == "FALLBACK") else 99.0
			if room > ct + 0.2 and s.rng.randf() < float(V58.value("foefire", "charge_p", 0.25)):
				burst_charge_v58 = true
				burst_until = now + ct + 0.15
		s.begin_burst(burst_until - now)
	if now >= burst_until:
		in_burst = false
		var gp: Array = ai.aim.gap_s
		gap_until = now + s.rng.randf_range(float(gp[0]), float(gp[1]))
		return
	s.trigger = true
	LadderV63.on_trigger(self, now)      # V63 CONTRACT (hearing_v63)
	s.target_id_now = target_id
	if gun.has_charge() and V58.flag("charge_burst_v58"):      # V58 FOEFIRE: charge only on a charge burst (see above); plain bolts otherwise
		s.charge_wanted = burst_charge_v58 and _in_charge_band(gun, dist)
	elif gun.has_charge() and dist > float((gun.def.charge as Dictionary).min_range_m) and dist < gun.range_m() * 0.8:
		s.charge_wanted = true


func _in_charge_band(gun, dist: float) -> bool:      # V58 FOEFIRE: the band the old rule charged in (unchanged)
	return dist > float((gun.def.charge as Dictionary).min_range_m) and dist < gun.range_m() * 0.8


func _friend_in_line(a: Vector3, b0: Vector3) -> bool:
	var bolt_speed: float = float(s.weapon.def.get("speed_mps", 0.0)) if s.weapon.kind() == "bolt" else 0.0
	var dir: Vector3 = b0 - a
	if dir.length_squared() < 0.01:
		return false
	var b: Vector3 = a + dir.normalized() * maxf(dir.length() * 1.3, dir.length() + 12.0)
	var ab: Vector3 = b - a
	var len2: float = ab.length_squared()
	for o in d.soldiers:
		if o == s or not o.alive or o.team != s.team:
			continue
		var p: Vector3 = o.chest_pos()
		if bolt_speed > 0.0:
			# a slow bolt arrives later: where will this friend be when it passes?
			var t0: float = clampf((p - a).dot(ab) / len2, 0.0, 1.0)
			var vv: Vector3 = o.velocity
			p += Vector3(vv.x, 0.0, vv.z) * ((a.distance_to(a + ab * t0)) / bolt_speed) * 1.3
		var t: float = clampf((p - a).dot(ab) / len2, 0.0, 1.0)
		if t >= 1.0 or t <= 0.0:
			continue
		if (a + ab * t).distance_to(p) < 0.9 + 0.05 * (a + ab * t).distance_to(a):
			return true
	if s.team == "unsc" and d.include_player and d.player_proxy.alive:
		var pp: Vector3 = d.player_proxy.chest_pos()
		var t2: float = clampf((pp - a).dot(ab) / len2, 0.0, 1.0)
		if t2 > 0.0 and t2 < 1.0 and (a + ab * t2).distance_to(pp) < 0.75:
			return true
	return false


## V58 SOLDIERS S2: a believed enemy, seen in the last second, whose line reaches my cover pose from more than 50 degrees off the side I took this cover against, or Vector3.INF
func _flanker(now: float) -> Vector3:
	if cover.is_empty():
		return Vector3.INF
	var pose: Vector3 = (cover.pos as Vector3) + Vector3(0.0, 0.9 if cover.hide == "crouch" else 1.2, 0.0)
	for eid in beliefs:
		var b: Dictionary = beliefs[eid]
		if not bool(b.los) or now - float(b.t_seen) > 1.0:
			continue
		var tp: Vector3 = b.pos
		if cover_dir != Vector3.INF and cover_dir.length() > 0.5:
			var a2: Vector3 = tp - s.global_position
			a2.y = 0.0
			if a2.length() > 0.5 and cover_dir.angle_to(a2) < deg_to_rad(50.0):
				continue      # the same side as the one I hid from: the ordinary cover rules (invalidated, hit) deal with him
		if d.los(tp + Vector3(0.0, 1.5, 0.0), pose):
			return tp
	return Vector3.INF


## V58 SOLDIERS S2: a shot that passed close (director.gd's near-miss test): suppression builds, and it is what flushes a soldier out of cover
func on_near_miss(amount: float) -> void:
	suppression = minf(2.0, suppression + amount)


## ---- being hit -----------------------------------------------------------------------------------------------------------

func on_damaged(from_pos: Vector3, shooter_id: int, _amount: float, part: String) -> void:
	var now: float = d.clock
	LadderV63.on_damaged(self, from_pos, shooter_id, _amount)      # V63 CONTRACT (contactmem_v63 / threattgt_v63)
	hit_times.append(now)
	if hit_times.size() > 8:
		hit_times.pop_front()
	last_hit_by = shooter_id
	last_hit_t = now
	AggroV66.on_damaged(self, from_pos, shooter_id, _amount)      # J-96 AGGRO (aggro_v66 / aggro_squad_v66): his true position, held aggro_s (off: returns at once)
	suppression = minf(2.0, suppression + 0.6)
	if state == "COVER" and peek_phase == "hide":
		hidden_hits.append(now)
		peek_until += s.rng.randf_range(float((ai.cover.hit_extra_hide_s as Array)[0]), float((ai.cover.hit_extra_hide_s as Array)[1]))
	if control_no_hit_react:
		return
	var fl: Array = ai.hit.flinch_s
	var dur: float = s.rng.randf_range(float(fl[0]), float(fl[1]))
	s.flinch(dur)
	# an unseen shooter: turn to face him and believe he is there
	var shooter = d.target_by_id(shooter_id)
	if shooter != null and not bool(beliefs.get(shooter_id, {}).get("los", false)):
		var to: Vector3 = from_pos - s.global_position
		to.y = 0.0
		alert_dir = to
		alert_until = now + float(ai.hit.face_s) + 0.6
		learn(shooter_id, from_pos + Vector3(0.0, 1.0, 0.0), Vector3.ZERO, now, "hit")
	d.emit(s.id, "hit_react", {"from": shooter_id, "flinch": dur, "part": part})
	if squad != null and s.rng.randf() < 0.2:
		squad.bark(d, s, "hit")


## V58 lead (brain_speed_v58): the player's proxy has no `speed_now` (a V57_2 SCRIPT ERROR about 30 times in 5 min that aborted this soldier's
## hearing pass); read its velocity instead. Off = V57_2's read (and its error).
func _speed_of_v58(e) -> float:
	if not load("res://fps/v58/loader.gd").flag("brain_speed_v58"):
		return float(e.speed_now)
	var sp = e.get("speed_now")
	if sp != null:
		return float(sp)
	var vel = e.get("velocity")
	if vel is Vector3:
		return Vector3(vel.x, 0.0, vel.z).length()
	return 0.0



## V61 SQUAD-FIX (A3 C1, 05:12): on r7's floor a move to a goal on the same sheet within 60 m: the zone route (zone graph first, then legs to the next
## link's mid point) sent soldiers 10-15 m east to a link and back west to a goal behind them, re-planned every few seconds (charlie's leader, no enemy).
func _same_sheet_near_v61(dest: Vector3) -> bool:
	var here: Vector3 = s.global_position
	if Vector2(dest.x - here.x, dest.z - here.z).length() > 60.0:
		return false
	return int(d.nav.sheet_at(here)) == int(d.nav.sheet_at(dest)) and int(d.nav.sheet_at(here)) >= 0



## The walking path of one leg: on r7's floor and the same deck within 60 m, the deck's own A* (squaddeck_v61); else the nav's own (zone route first).
func _leg_path_v61(to: Vector3) -> PackedVector3Array:
	if d.nav.get("r7_floor") == true and load("res://fps/v61/squad/loader.gd").flag("squaddeck_v61") and _same_sheet_near_v61(to):
		return d.nav.find_path_local(s.global_position, to)
	return d.nav.find_path(s.global_position, to)
