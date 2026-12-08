# NULLSAFE extra hits in fps/ (laptop master, after NULLSAFE 1 + 2, 8 Dec 07:55Z). Listed only, nothing changed. Fiction: a video game.

KPoss (fps/v58/kerel_arms_v58.gd:44) has only `mode` (always ON_FOOT). A `.seat` read that is NOT short-circuited by a mode check errors on it.

## A. .seat reached with mode ON_FOOT or no mode check (would error on KPoss if that game reaches the line)
```
fps/actors/dropship/controller.gd:298:	if g != null and g.get("possession") != null and occupied and g.possession.seat==self:
fps/systems/combat.gd:284:	if paused or not links_ready or game.possession.mode!="TURRET" or game.possession.seat!=selected_station:
fps/systems/combat.gd:309:	var seat: Node = game.possession.seat
fps/systems/combat.gd:342:	var vseat66: Node = game.possession.seat
fps/systems/demo.gd:321:		if possession.seat==v and possession.mode!="DEV":
fps/systems/demo.gd:352:	if possession.seat==null:
fps/systems/demo.gd:354:	elif possession.seat.kind=="TURRET":
fps/systems/demo.gd:355:		combat.select_station(possession.seat)
fps/systems/demo.gd:357:		director.select_vehicle(possession.seat)
fps/systems/demo.gd:367:		if load("res://fps/v66/vehsweep/exit.gd").locked(possession.seat):   # V66 VEHSWEEP: crash-landing = locked in
fps/systems/demo.gd:369:		if load("res://fps/v58/loader.gd").flag("exit_always_v58") and possession.seat.has_method("can_bail"):   # V58 CRAFT (R-P572-1): say exactly what to do
fps/systems/demo.gd:370:			return "E · Exit" if (possession.seat.can_exit() or possession.seat.can_bail() or load("res://fps/v58/seat_v58.gd").exit_moving(possession.seat)) else possession.seat.exit_
fps/systems/demo.gd:371:		return "E · Exit" if possession.seat.can_exit() else "Stop / land to exit"
fps/systems/demo.gd:402:	if possession.seat != null and possession.mode != "DEV":
fps/systems/demo.gd:495:			if possession.seat != null:
fps/systems/demo.gd:496:				reset_vehicle(possession.seat)
fps/systems/demo.gd:531:					possession.seat.request_yaw(dx)
fps/systems/demo.gd:532:					possession.seat.request_pitch(dy)
fps/systems/demo.gd:599:			v.tick(dt,cmd if possession.seat==v and possession.mode!="DEV" else {})
fps/systems/demo.gd:604:		v.tick(dt,cmd if possession.seat==v and possession.mode!="DEV" else {})
fps/systems/demo.gd:606:	if possession.seat != null:
fps/systems/demo.gd:607:		player.global_transform = possession.seat.seat_anchor.global_transform
fps/systems/demo.gd:727:	if v == rover or v == possession.seat or bool(v.get("occupied")) or v.get("crew_v58") != null:
fps/systems/state_guard.gd:41:	if repaired and game.possession.seat!=null:
fps/systems/state_guard.gd:42:		game.player.global_transform = game.possession.seat.seat_anchor.global_transform
fps/systems/state_guard.gd:44:		game.player.global_transform = game.possession.seat.seat_anchor.global_transform if game.possession.seat!=null else Transform3D(Basis.IDENTITY,game.player.last_safe)
fps/systems/state_guard.gd:50:		if game.possession.seat!=null and game.possession.mode!="DEV":
fps/tests/bomber_boarding.gd:83:	checks.board_from_walked_pad = g.interact() and g.possession.seat==craft
fps/tests/bomber_boarding.gd:148:	checks.board_after_current_landed_shortcut = g.interact() and g.possession.seat==craft
fps/tests/bomber_boarding.gd:160:	checks.airborne_shortcut_refuses_safely = g.paused and g.possession.seat==craft and craft.occupied and craft.global_transform.is_equal_approx(airborne_pose)
fps/tests/bomber_boarding.gd:161:	checks.airborne_direct_api_refuses = not g.go_to_bomber_access() and g.possession.seat==craft
fps/tests/combat.gd:61:		checks[prefix+"_real_E_entry"] = g.interact() and g.possession.mode=="TURRET" and g.possession.seat==station
fps/tests/combat.gd:121:	checks.seraph_real_pad_board = g.interact() and g.possession.seat==seraph
fps/tests/combat.gd:122:	if g.possession.seat==seraph:
fps/tests/exterior.gd:54:		checks[id+"_real_pad_board"] = g.interact() and g.possession.seat==craft
fps/tests/exterior.gd:75:		checks[id+"_space_exit_refused"] = not g.possession.exit_vehicle() and g.possession.seat==craft
fps/tests/exterior.gd:95:	var craft: Node = g.possession.seat
fps/tests/exterior.gd:137:	checks.flight_boundary_recovers_to_parking = craft.position.distance_to(craft.spawn_pose.origin)<0.5 and craft.velocity.is_finite() and g.possession.seat==craft
fps/tests/exterior_review.gd:31:		var craft: Node = g.possession.seat
fps/tests/flight_r22.gd:110:		checks[id+"_real_pad_boarding"] = g.interact() and g.possession.seat==craft
fps/tests/flight_r22.gd:141:		checks[id+"_airborne_exit_refused"] = not g.possession.exit_vehicle() and g.possession.seat==craft
fps/tests/flight_r22.gd:212:		checks[id+"_dev_returns_plane_camera"] = g.possession.seat==craft and g.director.camera.current and g.possession.validate()
fps/tests/flight_r22.gd:251:		checks[id+"_f5_resets_pose_throttle_state_owner"] = craft.position.distance_to(craft.spawn_pose.origin)<0.01 and craft.flight_state=="parked" and craft.throttle==0 and cr
fps/tests/integration.gd:109:	checks["G2_resetOccupiedKeepsSeat"] = g.reset_vehicle(g.rover) and g.possession.seat==g.rover and g.rover.occupied
fps/tests/performance.gd:58:			max_vehicle_speed = maxf(max_vehicle_speed,g.possession.seat.velocity.length())
fps/tests/performance.gd:59:		if g.possession.seat!=null:
fps/tests/performance.gd:60:			var raw: Vector3 = g.possession.seat.global_position
fps/tests/performance.gd:61:			var visual: Vector3 = g.possession.seat.get_global_transform_interpolated().origin
fps/tests/performance.gd:154:			valid = g.possession.seat==craft and sections[-1].maxVehicleSpeed>float(craft.tuning.maximum)+4 and valid
fps/tests/performance.gd:159:		var exterior_craft: Node = g.possession.seat
fps/tests/roster.gd:109:		c[id+"_contextual_board"] = g.interact() and g.possession.seat==craft and g.director.target==craft
fps/tests/roster_review.gd:38:		var craft: PhysicsBody3D = g.possession.seat
fps/tests/stress.gd:213:	c["G5_aircraftOccupiedReset"] = g.reset_vehicle(g.dropship) and g.possession.seat==g.dropship and g.dropship.occupied
fps/ui/hud.gd:36:	var id: String = game.possession.seat.tuning.get("tuner_id",game.possession.seat.tuning.get("id","rover")) if game.possession.seat!=null and game.possession.seat.kind!="TURRET" else 
fps/ui/hud.gd:239:	if mode == "ROVER" and game.possession.seat != null and game.possession.seat.has_method("hud_line"):
fps/ui/hud.gd:240:		details = game.possession.seat.hud_line()   # V58 VEHICLES: Mongoose / Ghost read their own speed, seat and guns
fps/ui/hud.gd:249:		var craft: PhysicsBody3D = game.possession.seat
fps/ui/hud.gd:267:		details = "REMOTE GUNNERY · "+game.possession.seat.display_name+"\nMouse aim · Hold LMB fire · R reset hulls · E leave chair · "+KeymapV572.dev_label()+" inspect"+(" · Wheel 
fps/ui/hud.gd:285:	var title_v58: String = game.possession.seat.hud_title() if mode=="DROPSHIP" and game.possession.seat!=null and game.possession.seat.has_method("hud_title") else mode   # V58 CRAFT 
fps/ui/hud.gd:286:	if mode == "ROVER" and game.possession.seat != null and game.possession.seat.has_method("plate_title"):
fps/ui/hud.gd:287:		title_v58 = game.possession.seat.plate_title()   # V58 VEH2 (veh2_plate_v58): the plate names the vehicle you sit in (the Warthog's still says ROVER)
fps/ui/hud.gd:300:	var hog_seat_v58 = game.possession.seat.get("hog") if mode=="ROVER" and game.possession.seat!=null and game.req_v58!=null else game.rover.hog   # V58 REQ1: a requisitioned Warthog's
fps/ui/hud.gd:302:	var veh_gun_v58: bool = mode=="ROVER" and game.possession.seat!=null and game.possession.seat.has_method("hud_line") and not game.possession.seat.guns.is_empty() and game.possession
fps/ui/hud.gd:303:	var cross_logic_on: bool = not game.paused and (mode in ["ON_FOOT","TURRET"] or hog_gunner_v58 or veh_gun_v58 or (mode=="DROPSHIP" and game.possession.seat.actor_id in load("res://f
fps/ui/hud.gd:312:		var bore: Transform3D = game.combat.turrets[game.possession.seat.slot].muzzle.global_transform if mode=="TURRET" else game.combat.aircraft_muzzle(game.possession.seat)
fps/ui/hud.gd:314:		if mode=="DROPSHIP":exclude.append(game.possession.seat.get_rid())
fps/ui/minimap.gd:23:	if game.possession.seat!=null:
fps/ui/minimap.gd:24:		return game.possession.seat.global_position
fps/ui/minimap.gd:134:	var yaw: float = game.dev.rotation.y if game.possession.mode=="DEV" else game.combat.camera.global_rotation.y if game.possession.mode=="TURRET" and game.combat.camera!=null else
fps/ui/minimap.gd:278:	var yaw: float = game.dev.rotation.y if game.possession.mode=="DEV" else game.combat.camera.global_rotation.y if game.possession.mode=="TURRET" and game.combat.camera!=null else
fps/v58/aim_v58.gd:83:	var seat = game.possession.seat
fps/v58/aim_v58.gd:97:	var seat = game.possession.seat if game != null and game.possession != null else null
fps/v58/aim_v58.gd:275:	var v = game.possession.seat
fps/v58/aim_v58.gd:301:	var seat = game.possession.seat if game.possession != null else null
fps/v58/aim_v58.gd:372:	var seat = game.possession.seat
fps/v58/aim_v58.gd:379:	var seat = game.possession.seat
fps/v58/aim_v58.gd:406:	var seat = game.possession.seat
fps/v58/aim_v58.gd:496:	var seat = game.possession.seat
fps/v58/carry_v58.gd:66:	if game.possession.mode != "DROPSHIP" or game.possession.seat != pelican:
fps/v58/crew_v58.gd:548:	return SeatV58.swap_on() and g != null and g.get("possession") != null and g.possession.seat == v
fps/v58/foefire_v58.gd:52:		game.set_meta("foefire_last_seat", pos.seat)
fps/v58/foefire_v58.gd:53:	return pos.seat
fps/v58/foefire_v58.gd:167:	elif game.possession.mode == "ROVER" and game.possession.seat == v:
fps/v58/objective_hud_v58.gd:37:	elif game.possession.seat != null:
fps/v58/objective_hud_v58.gd:38:		yaw = game.possession.seat.rotation.y
fps/v58/req/req.gd:699:		if game.possession.seat == v:
fps/v58/seat_v58.gd:53:	if g != null and g.get("possession") != null and v.get("occupied") and g.possession.seat == v and g.possession.mode == "ROVER":
fps/v58/squad_v58.gd:834:	return g != null and g.player != null and g.possession.seat == null and Vector2(g.player.velocity.x, g.player.velocity.z).length() < 0.3
fps/v58/squad_v58.gd:848:	var body: Node3D = g.possession.seat if g.possession.seat != null else g.player
fps/v58/squad_v58.gd:876:	if g != null and g.possession.seat == null and Vector2(g.player.velocity.x, g.player.velocity.z).length() < 0.3:
fps/v58/squad_v58.gd:922:		var body: Node = g.possession.seat if g.possession.seat != null else g.player
fps/v58/vehdmg_v58.gd:127:	if game != null and game.get("possession") != null and game.possession.seat == v and game.possession.mode == "ROVER":
fps/v58/vehdmg_v58.gd:172:	var seated: bool = game != null and game.get("possession") != null and game.possession.seat == v and game.possession.mode == "ROVER"
fps/v58/vehdmg_v58.gd:287:		if game != null and game.get("possession") != null and game.possession.seat == col and String(shooter.team) == "cov":
fps/v58/vehdmg_v58.gd:437:		var player_in_v59: bool = game.get("possession") != null and game.possession.seat == v and game.possession.mode == "ROVER"   # V59 SEATDOOR
fps/v58/vehdmg_v58.gd:473:	if not door_v59 and game.get("possession") != null and game.possession.seat == v and game.possession.mode == "ROVER":   # V59 SEATDOOR: + not door_v59 (player_gone is declar
fps/v581/f8body/keep.gd:25:	if poss == null or String(poss.mode) != "ON_FOOT" or poss.seat != null:
fps/v59/seatdoor/door.gd:12:## Who sits where is never stored here: seat_of() and riders() read the world (possession.seat, the soldier's ride, the crew's seats).
fps/v59/seatdoor/door.gd:223:			var st = game.possession.seat
fps/v59/seatdoor/door.gd:488:	if game != null and is_instance_valid(game) and _full_possession(game) and game.possession.seat == host:
fps/v59/seatdoor/use_list.gd:195:		if load("res://fps/v66/vehsweep/exit.gd").locked(poss.seat):   # V66 VEHSWEEP: crash-landing = locked in
fps/v59/seatdoor/use_list.gd:198:		if load("res://fps/v58/loader.gd").flag("exit_always_v58") and poss.seat.has_method("can_bail"):
fps/v59/seatdoor/use_list.gd:199:			return "E · Exit" if (poss.seat.can_exit() or poss.seat.can_bail() or seat_s.exit_moving(poss.seat)) else poss.seat.exit_instruction()
fps/v59/seatdoor/use_list.gd:200:		return "E · Exit" if poss.seat.can_exit() else "Stop / land to exit"
fps/v59/seatdoor/use_list.gd:207:	if poss.seat != null and poss.mode != "DEV":
fps/v59/squadmind/track.gd:287:		var pp: Vector3 = (g.possession.seat as Node3D).global_position if seat and g.possession.seat is Node3D else (g.player as Node3D).global_position
fps/v60/shots/hullblock.gd:67:		var seat = demo.possession.seat
fps/v61/squad/commit.gd:45:	if g.possession.seat is Node3D:
fps/v61/squad/commit.gd:46:		return (g.possession.seat as Node3D).global_position
fps/v61/squad/commit.gd:52:	if g == null or not (g.possession.seat is RigidBody3D):
fps/v61/squad/commit.gd:54:	return (g.possession.seat as RigidBody3D).linear_velocity.length()
fps/v61/squad/commit.gd:110:	var left: bool = g != null and g.possession.seat != null and sq.mode == "follow" and not CrewV58.riding(s) and not s.has_meta("crew_job_v58") and b.state != "FLEE"
fps/v61/squad/playrec.gd:72:			var seat = g.possession.seat
fps/v64/spot/spot.gd:123:	if game.get("possession") != null and game.possession.seat != null and is_instance_valid(game.possession.seat):
fps/v64/spot/spot.gd:124:		ex.append((game.possession.seat as CollisionObject3D).get_rid())
fps/v65/lod/simlod.gd:55:			if pos != null and String(pos.mode) != "ON_FOOT" and pos.seat != null and is_instance_valid(pos.seat):
fps/v65/lod/simlod.gd:56:				p = (pos.seat as Node3D).global_position
fps/v66/aggro/aggro.gd:138:	if pos == null or pos.seat == null or not is_instance_valid(pos.seat):
fps/v66/aggro/aggro.gd:143:	return pos.seat
fps/v66/bfflight/cam.gd:193:		var s = g.possession.seat if g != null and g.get("possession") != null else null
fps/v66/bfflight/doorseat.gd:96:		if c != null and is_instance_valid(c) and (c as Object).has_meta(META) and poss.seat != c:
fps/v66/bfflight/exithold.gd:55:	return bool(m.exit_locked(game.possession.seat))   # the seat is the craft node (demo calls seat.request_pitch, seat.can_exit)
fps/v66/bfflight/flight.gd:378:	var s := st(game.possession.seat)
fps/v66/c1/deathcam.gd:31:	if on() and g.get("possession") != null and g.possession.seat != null:
fps/v66/c1/deathcam.gd:32:		_seat_id = (g.possession.seat as Object).get_instance_id()
fps/v66/c1/deathcam.gd:81:	var seat = game.possession.seat
fps/v66/c1/edgereset.gd:79:	var seat = game.possession.seat
fps/v66/c1/healthpop.gd:42:		var s = dir.game.possession.seat
fps/v66/c1/mapteleport.gd:32:	var seat = game.possession.seat
fps/v66/c1/radarriders.gd:31:	var mine = game.possession.seat if game.get("possession") != null else null
fps/v66/c1/ramkill.gd:46:	if g != null and g.get("possession") != null and g.possession.seat == v and g.get("player") != null:
fps/v66/c1/ramkill.gd:81:	var driver_id := -1000 if (g.possession != null and g.possession.seat == v) else -1
fps/v66/c1/wraithshot.gd:34:		if g62 != null and g62.get("possession") != null and g62.possession.seat == v:
fps/v66/c1/wraithshot.gd:50:	if g != null and g.get("possession") != null and g.possession.seat == v:   # your own shot: the chase camera looks along the bore and your own turret stood in front of it
fps/v66/cobralock/lock.gd:68:	return g.possession.seat == v and str(v.get("role")) == "driver" and bool(v.get("occupied"))
fps/v66/crash/airdmg.gd:68:	if game != null and game.get("possession") != null and game.possession.seat == c and String(game.possession.mode) == "DROPSHIP":
fps/v66/crash/airdmg.gd:79:	return game != null and game.get("possession") != null and game.possession.seat == c and String(game.possession.mode) == "DROPSHIP"
fps/v66/crash/airdmg.gd:213:	if game != null and game.get("possession") != null and game.possession.seat == c:
fps/v66/crash/mgr.gd:73:	return game != null and game.get("possession") != null and game.possession.seat == c
fps/v66/desert/desert_game_node.gd:651:		var lm_seat = game.possession.seat if game.get("possession") != null else null
fps/v66/desert/desert_game_node.gd:660:				if bakes_v > 0 and not bool(v.get("occupied")) and v != game.possession.seat:
fps/v66/desert/dgtick.gd:65:	if bool(v.get("occupied")) or (game != null and game.get("possession") != null and v == game.possession.seat):
fps/v66/desert/tacorders.gd:549:	var seat = g.possession.seat
fps/v66/drawmerge/manualinterp.gd:50:	var s = game.possession.seat if game != null and game.get("possession") != null else null
fps/v66/drawmerge/manualinterp.gd:70:	var now_seat = game.possession.seat if game != null and game.get("possession") != null else null
fps/v66/elephantaa/seat.gd:182:	if game == null or game.get("possession") == null or game.possession.seat != self:
fps/v66/elephantaa/seat.gd:217:	if game == null or game.possession.seat != self or not (event is InputEventMouseMotion):
fps/v66/elephantaa/seat.gd:233:	var seated: bool = game.possession.seat == self
fps/v66/elephantdeploy/deploy.gd:63:	return g.possession.seat == v and str(v.get("role")) == "driver" and bool(v.get("occupied"))
fps/v66/enginedmg/engines.gd:159:	if game != null and game.get("possession") != null and game.possession.seat == c:
fps/v66/seatprompt/seatprompt.gd:83:	elif not bool(game.get("paused")) and game.get("possession") != null and String(game.possession.mode) == "ROVER" and game.possession.seat != null and load("res://f
fps/v66/seatprompt/seatprompt.gd:84:		txt = load("res://fps/v66/cobralock/lock.gd").prompt(game.possession.seat)   # V66 COBRALOCK: the same line names a vehicle's mode key in its seat ("Press [ Z ] t
fps/v66/seatprompt/seatprompt.gd:85:	if txt == "" and not bool(game.get("paused")) and game.get("possession") != null and String(game.possession.mode) == "ROVER" and game.possession.seat != null and l
fps/v66/seatprompt/seatprompt.gd:86:		txt = load("res://fps/v66/elephantdeploy/deploy.gd").prompt(game.possession.seat)   # J-90 ELEPHANTDEPLOY: the same line names the deploy key in the Elephant's dr
fps/v66/vehsweep/edge.gd:59:	var mine: bool = g.get("possession") != null and g.possession.seat == c
fps/v66/vehsweep/edge.gd:102:	if c != null and is_instance_valid(c) and not (A.on() and A.down(c)) and g.possession.seat == c:
fps/v66/vehsweep/missiles.gd:175:				if game.possession.seat == c:
fps/v67/beetleguns/beetleguns.gd:241:	return g != null and g.get("possession") != null and g.possession.seat == v
fps/v67/gear/gear.gd:175:	var seated: bool = game != null and game.get("possession") != null and game.possession.seat == v
fps/v67/survdrop/survdrop.gd:778:		return (pos.seat as Node3D).global_position + Vector3(0.0, 1.0, 0.0)
fps/v67/survival/baseguns.gd:258:	if game.get("possession") != null and String(game.possession.mode) == "TURRET" and game.possession.seat != null and combat != null and combat.stations.has(game.posses
fps/v67/survival/baseguns.gd:555:		if game.get("possession") != null and game.possession.seat == st:
fps/v67/survival/bomberruns.gd:59:		var seat = p.surv.game.possession.seat if p.surv.game.get("possession") != null else null
fps/v67/survival/bomber_pilot.gd:121:		var seat = surv.game.possession.seat if surv.game.get("possession") != null else null
fps/v67/vehnet/vehnet.gd:625:	_force_out(pos.seat, "Seat refused by the host: %s" % why)
fps/v67/vehnet/vehnet.gd:638:		pos.seat = null
fps/v68/survnet/survnet.gd:647:	return (c.stations as Array).find(pos.seat) if c != null else -1
fps/v68/survnet/survnet.gd:702:			var st = pos.seat
fps/v68/survnet/survnet.gd:705:			pos.seat = null
fps/v68/survnet/survnet.gd:719:		slot = (c.stations as Array).find(pos.seat)
```

## B. d.nav / .d.nav != null or == null guards (same pattern as brain.gd:235; error only where d is a Dictionary/Object without nav)
```
fps/merge02/door_v58.gd:55:	return d.nav != null and d.nav.built and is_door_cell(d.nav, d.nav.cell_of(s.global_position))
fps/merge02/door_v58.gd:60:	if not on() or d.nav == null or not d.nav.built:
fps/v58/crew_v58.gd:387:			pos = d.nav.nearest_free(pos) if d.nav != null and d.nav.built else pos
fps/v58/crew_v58.gd:517:	if d.nav != null and d.nav.built:
fps/v58/crew_v58.gd:747:	if goal != Vector3.INF and d.nav != null and d.nav.built:
fps/v58/crew_v58.gd:754:			c.path = d.nav.find_path(v.global_position, goal) if d.nav != null and d.nav.built else PackedVector3Array([goal])
fps/v58/objective_v58.gd:327:	to = br.d.nav.nearest_free(to) if br.d.nav != null and br.d.nav.built else to
fps/v58/objective_v58.gd:334:		return br.d.nav.nearest_free(fb) if br.d.nav != null and br.d.nav.built else fb
fps/v58/squad_v58.gd:454:	if d.nav == null or not d.nav.built:
fps/v58/squad_v58.gd:472:		if d.nav != null and d.nav.built:
fps/v58/squad_v58.gd:792:		return d.nav.nearest_free(wait_pad) if d.nav != null and d.nav.built else wait_pad
fps/v58/squad_v58.gd:803:	if d.nav != null and d.nav.built:
fps/v58/squad_v58.gd:826:	if d.nav != null and d.nav.get("r7_floor") == true and load("res://fps/v61/squad/loader.gd").flag("squaddeck_v61"):   # V61 (CHK3, Boss 3; LOOK2's follow slot, applied by the
fps/v58/squad_v58.gd:1047:	if Vector2(tgt.x - p.x, tgt.z - p.z).length() < G60.num("route_share_m", 30.0) or d.nav == null or not d.nav.built:
fps/v58/squad_v58.gd:1151:		if d.nav != null and d.nav.built:
fps/v58/squad_v58.gd:1195:			if d.nav != null and d.nav.built and not d.nav.is_free_pos(c):
fps/v58/squad_v58.gd:1235:			if d.nav != null and d.nav.built and not d.nav.is_free_pos(c):
fps/v58/squad_v58.gd:1297:	var r7deck61: bool = d.nav != null and d.nav.get("r7_floor") == true and load("res://fps/v61/squad/loader.gd").flag("squaddeck_v61")   # V61 SQUAD (CHK3, Boss 3): r7's floor
fps/v58/squad_v58.gd:1362:			if d.nav != null and d.nav.built:
fps/v58/squad_v58.gd:1372:	var f: Vector3 = d.nav.nearest_free(guard_point) if d.nav != null and d.nav.built else guard_point
fps/v58/squad_v58.gd:1378:	if d.nav != null and d.nav.get("r7_floor") == true and load("res://fps/v61/squad/loader.gd").flag("squaddeck_v61"):
fps/v59/feelb1/squaddrop.gd:68:		if sq.d.nav != null and sq.d.nav.built:
fps/v59/feelb2/feelb2.gd:244:		if d.nav != null and d.nav.built:
fps/v59/npcdoors/planner.gd:228:	if nx == null and g != null and d.nav != null:
fps/v59/npcdoors/planner.gd:252:	if d.nav != null:
fps/v59/squadmind/mind.gd:743:			if d.nav != null and d.nav.get("r7_floor") == true and load("res://fps/v61/squad/loader.gd").flag("squaddeck_v61"):
fps/v59/squadmind/unwedge.gd:36:	if b != null and b.get("d") != null and b.d.nav != null and b.d.nav.get("desert_v66") == true:   # DESERTMAP: no cell marks on the baked desert grid
fps/v59/squadmind/unwedge.gd:41:	if control_no_mark or d.nav == null:
fps/v59/squadmind/unwedge.gd:109:	if d.nav == null or d.nav.is_free_pos(p):
fps/v59/squadmind/unwedge.gd:120:	if not on() or control_no_twin_regrid or d.has_meta("twin_regrid_v59") or d.nav == null or not d.nav.built:
fps/v59/squadmind/unwedge.gd:191:	if b != null and b.get("d") != null and b.d.nav != null and b.d.nav.get("desert_v66") == true:   # DESERTMAP: no cell marks on the baked desert grid
fps/v59/squadmind/unwedge.gd:204:	if kind != "map" or OS.get_environment("REACH_FW_CONTROL") == "nolearn" or d.nav == null:   # nolearn: FREEZEFIX C's red control
fps/v61/squad/commander.gd:129:				at2 = d.nav.nearest_free(near) if d.nav != null and d.nav.built else near
fps/v61/squad/commit.gd:77:	if b.d.nav != null and b.d.nav.get("r7_floor") == true and L.flag("squaddeck_v61"):
fps/v61/squad/commit.gd:84:	var anc: Vector3 = d.nav.nearest_free(at) if d.nav != null and d.nav.built else at
fps/v61/squad/commit.gd:140:		if b.d.nav != null and b.d.nav.built:
fps/v61/squad/commit.gd:381:	if b.d.nav != null and b.d.nav.built:
fps/v61/squad/commit.gd:596:	if b.d.nav != null and b.d.nav.built:
fps/v61/squad/move.gd:85:		if mind.d.nav != null and mind.d.nav.built:
fps/v63/ai/alarm_march.gd:124:	if d.nav != null and bool(d.nav.get("built")):
fps/v63/ai/alarm_march.gd:175:	return b.d.nav.nearest_free(g) if b.d.nav != null else g
fps/v63/ai/alarm_march.gd:276:		b.set_meta(HOME, {"g": b.d.nav.nearest_free(g) if b.d.nav != null else g, "until": float(b.d.clock) + float(v("alarm", "home_max_s", 600.0)),
fps/v66/desert/desert_game_node.gd:727:	if d == null or d.nav == null or d.nav.get("desert_v66") != true:
fps/v66/floorwalk/vehfoot.gd:90:				if d.nav != null and d.nav.has_method("restamp_rest_v66"):
```

## C. String(<x>.get(...)) on Variants: 846 hits; String(null) errors, str(null) gives "<null>". Per file:
```
     39 fps/v59/onebuilder/onebuilder.gd
     31 fps/v64/feel/feel_director.gd
     17 fps/v65/vehicles/loader.gd
     17 fps/v64/feel/feel_hud_art.gd
     16 fps/v58/crew_v58.gd
     14 fps/v59/seatdoor/door.gd
     13 fps/v64/feel/feel_hud.gd
     13 fps/v59/onesave/payload.gd
     12 fps/v67/hudimp/hudimp_draw.gd
     12 fps/v58/squad_v58.gd
     12 fps/v58/req/req.gd
     11 fps/v67/survival/ship_pilot.gd
     11 fps/v67/hudimp/hudimp.gd
     11 fps/v58/vehicle_v58.gd
     10 fps/v67/beetleguns/beetleguns.gd
     10 fps/v66/desert/tacmap3d.gd
     10 fps/v58/vehdmg_v58.gd
      9 fps/v67/survival/surv.gd
      9 fps/v66/enginedmg/engines.gd
      9 fps/v58/seat_v58.gd
      9 fps/builder/map.gd
      8 fps/v66/skinfold/skinfold.gd
      8 fps/v66/shadowgun/shadowgun.gd
      8 fps/v66/ffx02/bind.gd
      8 fps/v66/bfflight/doorseat.gd
      8 fps/v61/r7/closures.gd
      7 fps/v67/net/client_world.gd
      7 fps/v66/gunlook/rotary.gd
      7 fps/v66/crash/deadstick.gd
      7 fps/v66/beetlefit/beetlefit.gd
      7 fps/v61/lightdoor/door.gd
      7 fps/v59/seatdoor/use_list.gd
      7 fps/v58/hog_v58.gd
      6 fps/v68/survnet/survnet.gd
      6 fps/v66/skinsoldier/skinsoldier.gd
      6 fps/v66/skin/skin_look.gd
      6 fps/v66/desert/tacorders.gd
      6 fps/v66/crash/mgr.gd
      6 fps/v66/crash/airdmg.gd
      6 fps/v66/cobralock/lock.gd
      6 fps/v65/vfx2/host.gd
      6 fps/v65/vehu/vehu.gd
      5 fps/v67/vehnet/vehnet.gd
      5 fps/v67/flightctl/flightctl.gd
      5 fps/v66/hudc/hudc.gd
      5 fps/v66/gunlook/salvo.gd
      5 fps/v66/doorgun/doorgun.gd
      5 fps/v66/deathclips/deathclips.gd
      5 fps/v66/crash/hulldmg.gd
      5 fps/v66/craftw1/loader.gd
      5 fps/v66/bfflight/hatch.gd
      5 fps/v63/ai/alarm_map.gd
      5 fps/v62/kerel/kerel_r2.gd
      5 fps/v61/r7/r7_scene.gd
      5 fps/v60/places/places.gd
      5 fps/v59/squadmind/mind.gd
      5 fps/v58/kerel_v58.gd
      5 fps/v58/aim_v58.gd
      5 fps/points/points.gd
      4 fps/v68/pt66/pt66.gd
      4 fps/v67/net/world.gd
      4 fps/v67/flightdmg/flightdmg.gd
      4 fps/v66/vehsweep/clips.gd
      4 fps/v66/seatprompt/seatprompt.gd
      4 fps/v66/bfflight/doorpilot.gd
      4 fps/v66/bfflight/cam.gd
      4 fps/v65/hud2/draw.gd
      4 fps/v65/dropmode/tilt.gd
      4 fps/v64/wfx/recoil.gd
      4 fps/v61/r7/layout_r7.gd
      4 fps/v60/mapfix_a/loader.gd
      4 fps/v59/mapb/rung.gd
      4 fps/v59/mapb/objectives.gd
      4 fps/v59/feelb1/flip.gd
      4 fps/v59/banshee/loader.gd
      4 fps/v58/split_rig.gd
      4 fps/v58/night_overlay_v58.gd
      4 fps/v58/foefire_v58.gd
      4 fps/v58/ads_v58.gd
      4 fps/merge021/soldiers_net.gd
      3 fps/v67/survpad/factory_air.gd
      3 fps/v67/survival/survend.gd
      3 fps/v67/survival/baseguns.gd
      3 fps/v67/survdrop/survdrop.gd
      3 fps/v66/highborn7/highborn7.gd
      3 fps/v66/entryzone/entryzone.gd
      3 fps/v66/desert/tacmap.gd
      3 fps/v66/desert/desert_game_node.gd
      3 fps/v66/bfflight/seats.gd
      3 fps/v65/hud2/loader.gd
      3 fps/v65/flyfeel/loader.gd
      3 fps/v61/lightdoor/lightdoor.gd
      3 fps/v61/floor/zone_map.gd
      3 fps/v60/mapfix_b/loader.gd
      3 fps/v59/squadmind/track.gd
      3 fps/v59/feelb2/feelb2.gd
      3 fps/v58/req/cfg.gd
      3 fps/ui/aim_v58.gd
      3 fps/points/hud_chip.gd
      2 fps/v67/tankcam/tankcam.gd
      2 fps/v67/survival/bomberruns.gd
      2 fps/v67/survival/bomber_pilot.gd
      2 fps/v67/survival/beetle_drive.gd
      2 fps/v67/sqarrive/sqarrive.gd
      2 fps/v67/net/session.gd
      2 fps/v67/net/boot.gd
      2 fps/v67/dropin/dropin.gd
      2 fps/v67/crew76/crew76.gd
      2 fps/v66/vehsweep/torch.gd
      2 fps/v66/vehsweep/pelican.gd
      2 fps/v66/preload/warmsweep.gd
      2 fps/v66/names/names.gd
      2 fps/v66/lance/guns.gd
      2 fps/v66/l2feel/craftguns.gd
      2 fps/v66/gunlook/gunlook.gd
      2 fps/v66/floorwalk/floorwalk.gd
      2 fps/v66/ffx02/loader.gd
      2 fps/v66/ffx02/hull.gd
      2 fps/v66/elephantdeploy/deploy.gd
      2 fps/v66/desert/walline.gd
      2 fps/v66/c1/wraithfx.gd
      2 fps/v66/bfflight/walkin.gd
      2 fps/v66/bfflight/squad_pilot.gd
      2 fps/v66/bfflight/jetstall.gd
      2 fps/v66/beamlook/beamlook.gd
      2 fps/v65/vfx2/lightbolt.gd
      2 fps/v65/hud2/art_fmx02.gd
      2 fps/v65/flyfeel/flyfeel.gd
      2 fps/v64/vitals/vitals.gd
      2 fps/v64/vitals/heat.gd
      2 fps/v64/spot/spot.gd
      2 fps/v64/feel/feel_range.gd
      2 fps/v63/pathstep/step.gd
      2 fps/v62/kerel/loader.gd
      2 fps/v61/squad/commit.gd
      2 fps/v61/floor/nav_r7.gd
      2 fps/v59/screens/display.gd
      2 fps/v59/feelb2/rows.gd
      2 fps/v58/seraph_pods_v58.gd
      2 fps/v58/req/panel.gd
      2 fps/v58/level_menu_v58.gd
      2 fps/v58/b8rest_v58.gd
      2 fps/points/ledger.gd
      2 fps/merge02/weapon.gd
      2 fps/board/board_sim.gd
      1 fps/world/exterior.gd
      1 fps/weapons/rifle.gd
      1 fps/v67/survpad/survpad.gd
      1 fps/v67/stormrun/stormrun.gd
      1 fps/v67/gear/gear.gd
      1 fps/v67/firstshot/firstshot.gd
      1 fps/v67/desertrim/rim_build.gd
      1 fps/v67/crashobj/crashobj.gd
      1 fps/v66/vulghost/vulsettle.gd
      1 fps/v66/vulghost/vulmodel.gd
      1 fps/v66/vulghost/vulguns.gd
      1 fps/v66/vulghost/vulengines.gd
      1 fps/v66/vehsweep/tilt.gd
      1 fps/v66/vehsweep/susp.gd
      1 fps/v66/vehsweep/exit.gd
      1 fps/v66/tracksnd/tracksnd.gd
      1 fps/v66/splashup/splashup.gd
      1 fps/v66/seatnear/pilotreach.gd
      1 fps/v66/ramgate/ramgate.gd
      1 fps/v66/pelmode/pelmode.gd
      1 fps/v66/lance/model.gd
      1 fps/v66/lance/engines.gd
      1 fps/v66/lance/clips.gd
      1 fps/v66/lance/bind.gd
      1 fps/v66/l2feel/pelcrab.gd
      1 fps/v66/gunlook/recoilfeel.gd
      1 fps/v66/gunlook/loader.gd
      1 fps/v66/gravlift/gravlift.gd
      1 fps/v66/elephantfix/toewedge.gd
      1 fps/v66/elephantfix/insideboard.gd
      1 fps/v66/elephantaa/pod.gd
      1 fps/v66/desert/vehcard.gd
      1 fps/v66/desert/groundstep.gd
      1 fps/v66/desert/drawbudget.gd
      1 fps/v66/desert/desmap.gd
      1 fps/v66/desert/desert_map.gd
      1 fps/v66/desert/cities.gd
      1 fps/v66/crash/pelican77.gd
      1 fps/v66/choppergrip/choppergrip.gd
      1 fps/v66/c1/wraithshot.gd
      1 fps/v66/c1/twinsalvo.gd
      1 fps/v66/c1/elephantsolid.gd
      1 fps/v66/bfflight/walkin_node.gd
      1 fps/v66/bfflight/orbit_pilot.gd
      1 fps/v66/bfflight/mantle.gd
      1 fps/v66/bfflight/flight.gd
      1 fps/v66/bfflight/board.gd
      1 fps/v66/aggro/j96stamp.gd
      1 fps/v65/walker/rig.gd
      1 fps/v65/vehicles/colliders.gd
      1 fps/v64/vitals/vitals_draw.gd
      1 fps/v64/score/score.gd
      1 fps/v64/radar/radar.gd
      1 fps/v64/guns/scope_art.gd
      1 fps/v64/feel/feel_bus.gd
      1 fps/v64/feel/art_fmx01.gd
      1 fps/v63/ai/alarm_march.gd
      1 fps/v62/kerel_garrison/garrison.gd
      1 fps/v62/kerel_floor/zone_map_kerel.gd
      1 fps/v62/kerel/board_hook.gd
      1 fps/v61/squad/commander.gd
      1 fps/v61/r7/r7_rows.gd
      1 fps/v61/r7/r7.gd
      1 fps/v61/r7/bind_check.gd
      1 fps/v61/lightdoor/light_manager.gd
      1 fps/v60/places/teleport.gd
      1 fps/v60/mapfix_b/apply.gd
      1 fps/v59/seatdoor/kerel_game.gd
      1 fps/v59/onebuilder/loader.gd
      1 fps/v59/feelb2/factory_lrv.gd
      1 fps/v59/feela/hitfeed.gd
      1 fps/v58/squad/menu_v58.gd
      1 fps/v58/round2/bays_v58.gd
      1 fps/v58/reqvar/warthog_var_v58.gd
      1 fps/v58/reqvar/factory_v58.gd
      1 fps/v58/req/factory_veh.gd
      1 fps/v58/hangar_doors_v58.gd
      1 fps/v58/craft_anim_v58.gd
      1 fps/v58/arms_v58.gd
      1 fps/v58/aim_core.gd
      1 fps/systems/demo.gd
      1 fps/points/shop.gd
      1 fps/merge02/soldier.gd
      1 fps/merge02/director.gd
      1 fps/merge02/brain.gd
      1 fps/builder/lib.gd
      1 fps/builder/builder.gd
      1 fps/board/night3_v58.gd
      1 fps/board/board.gd
      1 fps/actors/rover/controller.gd
```

### C1. hudimp.gd's remaining String(...get/seat...) lines
```
94:		(h.get("marker_rows") as Array).append([int(h.get("_pending_mark")), Engine.get_process_frames(), String(h.get("_pending_kind"))])
189:	var mode := String(pos.mode) if pos != null else "ON_FOOT"
227:			st.points = {"points": int(ps.get("points", 0)), "key": String(ps.get("key", "B")), "shop": bool(ps.get("shop", false))}
240:		st.feed.append({"a": nm(String(row.get("a", ""))).to_upper(), "at": String(row.get("at", "")), "b": nm(String(row.get("b", ""))).to_upper(), "bt": String(row.get("bt", "")), "alpha": a * [1.0, 0
269:	var msg := String(pos.message) if pos != null else ""
271:	if arms != null and is_instance_valid(arms) and float(arms.get("message_left")) > 0.0 and String(arms.get("message")) != "":
272:		msg = String(arms.get("message"))
289:		st.prompt = nm(String(plate.get("prompt"))) if plate != null else (nm(String(ui.prompt.text)) if ui != null and ui.get("prompt") != null else "")
360:			st.radar.append({"kind": String(bl.kind), "p": Vector2(rel.dot(right2), rel.dot(fwd2)), "a": float(bl.get("a", 1.0)) if bl is Dictionary else 1.0})
373:	var wid := String(rifle.get("wid")) if rifle.get("wid") != null else "assault_rifle"
384:				var sn := String((arms.spec_of(String(slots[i]["id"])) as Dictionary).get("name", slots[i]["id"]))
390:			w.gsel = String(arms.get("gsel"))
395:	var vname := String(seat.get("display_name")) if seat.get("display_name") != null else String(seat.name)
412:			st.vweapon = {"name": "MAIN GUN" if seat.get("turret_node") != null else nm(String((seat.guns as Dictionary).get("name", "GUNS"))).to_upper(),
416:		v.klass = String(seat.hud_title()).to_upper() if seat.has_method("hud_title") else ""
425:		v.chip = "HOVER · VTOL" if seat.has_method("plane_mode") and not bool(seat.plane_mode()) else "FLIGHT · " + String(seat.get("flight_state")).to_upper()
429:			if String(plan.get("gun", "")) != "":
```

## NULLSAFE-2 (Claude1 review 6236118409, 07:50Z): fixed on the master and the fold copy
- fps/v581/f8body/keep.gd:25 `poss.seat` -> `poss.get("seat")`
- fps/v66/aggro/aggro.gd:138 `pos.seat` -> `pos.get("seat")` (both on the line; :143 `return pos.seat` is reached only when the seat exists)
- fps/v67/hudimp/hudimp.gd:269 `String(pos.message)` -> `str(pos.get("message"))`. Note: on a KPoss game this reads `<null>` (str(null)), so the toast shows `<NULL>` for 3 s instead of an error; `""` would need `str(m) if m != null else ""`.
So section A's keep.gd:25 and aggro.gd:138 are done; the rest of A-C is left alone (Claude1).

## D. Other copies of the 4 changed files under the laptop folder (outside fold_backups)
The fold tree (x_sync/scratch/v68fold_copy) holds one copy of each, the new bytes; it shares no hardlink with anything. Master (x_sync/source) = fold.
Old master inodes (link count now 3) are shared by x_sync/scratch/j50r2_copy, x_sync/scratch/wallred and x_sync/scratch_psq2/source: they keep the old bytes (not changed).
Everything else is a separate copy (link count 1). New = the NULLSAFE 1+2 bytes.

| path | sha16 | links | new? |
|---|---|---|---|
| c2_work/J-20261128-41/source/fps/merge02/brain.gd | 21ab17ee604fcc5e | 1 | old |
| c2_work/J-20261128-41/source/fps/v581/f8body/keep.gd | bff389109d24765d | 1 | old |
| c2_work/J-20261128-50/source/fps/merge02/brain.gd | 21ab17ee604fcc5e | 1 | old |
| c2_work/J-20261128-50/source/fps/v581/f8body/keep.gd | bff389109d24765d | 1 | old |
| c2_work/J-20261128-86/source/fps/merge02/brain.gd | 21ab17ee604fcc5e | 1 | old |
| c2_work/J-20261128-86/source/fps/v581/f8body/keep.gd | bff389109d24765d | 1 | old |
| source/fps/merge02/brain.gd | 21ab17ee604fcc5e | 1 | old |
| source/fps/v581/f8body/keep.gd | bff389109d24765d | 1 | old |
| x_sync/runs/S4E_SRC_stage/files/fps/merge02/brain.gd | 041d0b8b8558879b | 1 | old |
| x_sync/scratch/engglow_copy/fps/merge02/brain.gd | 041d0b8b8558879b | 1 | old |
| x_sync/scratch/engglow_copy/fps/v581/f8body/keep.gd | bff389109d24765d | 1 | old |
| x_sync/scratch/engglow_copy/fps/v66/aggro/aggro.gd | 142452993b2e9870 | 1 | old |
| x_sync/scratch/engglow_copy/fps/v67/hudimp/hudimp.gd | 50f6aebaef8d772a | 1 | old |
| x_sync/scratch/j101/pack/fps/merge02/brain.gd | 21ab17ee604fcc5e | 1 | old |
| x_sync/scratch/j50r2_copy/fps/merge02/brain.gd | 041d0b8b8558879b | 3 | old |
| x_sync/scratch/j50r2_copy/fps/v581/f8body/keep.gd | bff389109d24765d | 3 | old |
| x_sync/scratch/j50r2_copy/fps/v66/aggro/aggro.gd | 142452993b2e9870 | 3 | old |
| x_sync/scratch/j50r2_copy/fps/v67/hudimp/hudimp.gd | 50f6aebaef8d772a | 3 | old |
| x_sync/scratch/j80_copy/fps/merge02/brain.gd | 041d0b8b8558879b | 1 | old |
| x_sync/scratch/j80_copy/fps/v581/f8body/keep.gd | bff389109d24765d | 1 | old |
| x_sync/scratch/j80_copy/fps/v66/aggro/aggro.gd | 142452993b2e9870 | 1 | old |
| x_sync/scratch/j80_copy/fps/v67/hudimp/hudimp.gd | 50f6aebaef8d772a | 1 | old |
| x_sync/scratch/j80b_copy/fps/merge02/brain.gd | 041d0b8b8558879b | 1 | old |
| x_sync/scratch/j80b_copy/fps/v581/f8body/keep.gd | bff389109d24765d | 1 | old |
| x_sync/scratch/j80b_copy/fps/v66/aggro/aggro.gd | 142452993b2e9870 | 1 | old |
| x_sync/scratch/j80b_copy/fps/v67/hudimp/hudimp.gd | 50f6aebaef8d772a | 1 | old |
| x_sync/scratch/lan_copy/fps/merge02/brain.gd | 041d0b8b8558879b | 1 | old |
| x_sync/scratch/lan_copy/fps/v581/f8body/keep.gd | bff389109d24765d | 1 | old |
| x_sync/scratch/lan_copy/fps/v66/aggro/aggro.gd | 142452993b2e9870 | 1 | old |
| x_sync/scratch/lan_copy/fps/v67/hudimp/hudimp.gd | 50f6aebaef8d772a | 1 | old |
| x_sync/scratch/snap118/fps/merge02/brain.gd | 21ab17ee604fcc5e | 1 | old |
| x_sync/scratch/trb_e2_copy/fps/merge02/brain.gd | 041d0b8b8558879b | 1 | old |
| x_sync/scratch/trb_e2_copy/fps/v581/f8body/keep.gd | bff389109d24765d | 1 | old |
| x_sync/scratch/trb_e2_copy/fps/v66/aggro/aggro.gd | 142452993b2e9870 | 1 | old |
| x_sync/scratch/trb_e2_copy/fps/v67/hudimp/hudimp.gd | 50f6aebaef8d772a | 1 | old |
| x_sync/scratch/v68apply_test/fps/merge02/brain.gd | 041d0b8b8558879b | 1 | old |
| x_sync/scratch/v68apply_test/fps/v581/f8body/keep.gd | bff389109d24765d | 1 | old |
| x_sync/scratch/v68apply_test/fps/v66/aggro/aggro.gd | 142452993b2e9870 | 1 | old |
| x_sync/scratch/v68apply_test/fps/v67/hudimp/hudimp.gd | 50f6aebaef8d772a | 1 | old |
| x_sync/scratch/v68fold_copy/fps/merge02/brain.gd | 739ce7a04a5993e6 | 1 | NEW |
| x_sync/scratch/v68fold_copy/fps/v581/f8body/keep.gd | 5f7cf0766ada5910 | 1 | NEW |
| x_sync/scratch/v68fold_copy/fps/v66/aggro/aggro.gd | bf29783e26537b72 | 1 | NEW |
| x_sync/scratch/v68fold_copy/fps/v67/hudimp/hudimp.gd | be4670bc6c5db2eb | 1 | NEW |
| x_sync/scratch/v68ft_copy/fps/merge02/brain.gd | 041d0b8b8558879b | 1 | old |
| x_sync/scratch/v68ft_copy/fps/v581/f8body/keep.gd | bff389109d24765d | 1 | old |
| x_sync/scratch/v68ft_copy/fps/v66/aggro/aggro.gd | 142452993b2e9870 | 1 | old |
| x_sync/scratch/v68ft_copy/fps/v67/hudimp/hudimp.gd | 50f6aebaef8d772a | 1 | old |
| x_sync/scratch/wallred/fps/merge02/brain.gd | 041d0b8b8558879b | 3 | old |
| x_sync/scratch/wallred/fps/v581/f8body/keep.gd | bff389109d24765d | 3 | old |
| x_sync/scratch/wallred/fps/v66/aggro/aggro.gd | 142452993b2e9870 | 3 | old |
| x_sync/scratch/wallred/fps/v67/hudimp/hudimp.gd | 50f6aebaef8d772a | 3 | old |
| x_sync/scratch_psq2/source/fps/merge02/brain.gd | 041d0b8b8558879b | 3 | old |
| x_sync/scratch_psq2/source/fps/v581/f8body/keep.gd | bff389109d24765d | 3 | old |
| x_sync/scratch_psq2/source/fps/v66/aggro/aggro.gd | 142452993b2e9870 | 3 | old |
| x_sync/scratch_psq2/source/fps/v67/hudimp/hudimp.gd | 50f6aebaef8d772a | 3 | old |
| x_sync/source/fps/merge02/brain.gd | 739ce7a04a5993e6 | 1 | NEW |
| x_sync/source/fps/v581/f8body/keep.gd | 5f7cf0766ada5910 | 1 | NEW |
| x_sync/source/fps/v66/aggro/aggro.gd | bf29783e26537b72 | 1 | NEW |
| x_sync/source/fps/v67/hudimp/hudimp.gd | be4670bc6c5db2eb | 1 | NEW |
| x_sync/stage_hudimp/source/fps/v67/hudimp/hudimp.gd | 48192f6e9eff78ee | 1 | old |
| x_sync/stage_hudimp3/source/fps/v67/hudimp/hudimp.gd | 50f6aebaef8d772a | 1 | old |
| x_sync/stage_j96/fps/v66/aggro/aggro.gd | 142452993b2e9870 | 1 | old |
