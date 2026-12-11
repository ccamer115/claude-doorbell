## J-126 S2 SURVIVAL endless wave (survival_v67): one Titan Beetle (the game's 'scarab' leg-walker row, as the vehicle rows build it) and its driver.
## The driver is the vehicle's crew_v58 door (fps/v58/vehicle_v58.gd tick: drive_cmd / aim_point_for), not a soldier: the walker rig walks it on its own
## legs from the driver's keys, its own guns fire at the aim point. No new walking code (Rule 5: the walker's own gait); no physics (the rig holds the body).
## The Beetle spawns spawn_r_m out on the Spire side, walks at the firebase (or the player when he is within 600 m), stops at standoff_m and fires inside
## fire_r_m. Team: Amalgam ('cov', VEHDMG's crew rule: Amalgam rounds and bombs do not hurt it). Killed: VEHDMG's explode and wreck (the crash lane's fade).
## Fiction: a video game.
extends Node   # a Node: the vehicle's crew_v58 slot is typed Node (fps/actors/rover/controller.gd)

const VehDmg := preload("res://fps/v58/vehdmg_v58.gd")

const Terrain := preload("res://sim/v66/desert/terrain.gd")
const MoveNoise := preload("res://fps/v67/movenoise/movenoise.gd")   # V67S4b NOISE (movenoise_v67)

var surv: Node = null
var v = null                      ## the walker (VehicleBody3D, vtype leg_walker)
var idx := 0
var cfg: Dictionary = {}
var state := "pool"
var aim := Vector3.ZERO
var crew := {"team": "cov", "seats": {"driver": null}}
var counted := false
var _layers := [1, 1]


static func make(sv: Node, i: int, bt: Dictionary):
	var VehCls = load("res://fps/v58/vehicle_v58.gd")
	var row: Dictionary = {}
	for r in VehCls.rows():
		if r is Dictionary and String(r.get("id", "")) == String(bt.get("row", "scarab")):
			row = (r as Dictionary).duplicate(true)
			break
	if row.is_empty():
		return null
	var p = load("res://fps/v67/survival/beetle_drive.gd").new()
	p.name = "SurvBeetleDrive%d" % i
	sv.add_child(p)
	p._build(sv, i, bt, row, VehCls)
	return p


func _build(sv: Node, i: int, bt: Dictionary, row: Dictionary, VehCls) -> void:
	surv = sv
	idx = i
	cfg = bt
	v = VehCls.new()
	v.name = "SurvTitanBeetle%d" % i
	sv.game.add_child(v)
	v.game = sv.game
	v.setup(row)
	_layers = [int(v.collision_layer), int(v.collision_mask)]
	_tune_walk()
	_hide()


## #121 SPEED (Claude1 03:26Z: find where 9.8 m/s comes from; target ~4-5 m/s, heavy; a survival data value). Found: not a survival or leftover multiplier.
## The rig's walker cfg is V66 BFFLIGHT's (bfground_v66, #17, fps/v66/bfflight/flight.gd walker_cfg): every walker scaled from the package's 2.4 m/s
## to 35 km/h = 9.72 m/s (accel and reverse by the same k, stride grown and cadence quickened so the feet stay planted). For the survival Beetle only,
## the same scaling is redone from the package numbers to walk_mps (endless.beetles), then its accel and yaw rate are set heavy (accel_mps2, yaw_rate).
## The player's own walkers keep 35 km/h. Red: REACH_SURVIVAL_CONTROL=beetlefast (the 9.72 m/s cfg kept).
func _tune_walk() -> void:
	var r = load("res://fps/v65/walker/walker.gd").rig(v)
	if r == null:
		return
	var had: float = float((r.cfg as Dictionary).get("max_speed", 0.0))
	var want := float(cfg.get("walk_mps", 0.0))
	if want <= 0.0 or surv.control() == "beetlefast":
		surv.say("SURVIVAL BEETLE %d speed: rig max_speed %.2f m/s (kept; bfground_v66 k %s)" % [idx, had, str((r.cfg as Dictionary).get("_bf66_k", "-"))])
		return
	var pid := String(v.row.get("pkg_v65", v.actor_id))
	var base: Dictionary = ((load("res://fps/v65/vehicles/loader.gd").package(pid).get("drive", {}) as Dictionary).get("walker", {}) as Dictionary)
	var old := maxf(0.1, float(base.get("max_speed", 2.0)))
	var k := want / old
	var c2: Dictionary = (r.cfg as Dictionary).duplicate()
	c2["max_speed"] = want
	for key in ["reverse_speed", "accel", "decel"]:
		if base.has(key):
			c2[key] = float(base[key]) * k
	var stride_x := minf(sqrt(k), float(load("res://fps/v66/bfflight/loader.gd").section("ground").get("walker_stride_cap", 1.0)))
	c2["cycle_s"] = float(base.get("cycle_s", 1.2)) * stride_x / k
	c2["accel"] = float(cfg.get("accel_mps2", c2.get("accel", 0.6)))
	c2["decel"] = float(cfg.get("accel_mps2", c2.get("decel", 0.6)))
	c2["yaw_rate"] = float(cfg.get("yaw_rate", base.get("yaw_rate", 0.18)))
	c2["_surv_walk_k"] = k
	r.cfg = c2
	surv.say("SURVIVAL BEETLE %d speed: rig max_speed %.2f m/s came from bfground_v66 (35 km/h for every walker, k %s on the package's %.1f); survival sets %.2f m/s, accel %.2f, yaw %.2f rad/s, cycle %.2f s" % [idx, had, str((r.cfg as Dictionary).get("_bf66_k", "-")), old, want, float(c2.accel), float(c2.yaw_rate), float(c2.cycle_s)])


func is_free() -> bool:
	return state == "pool" or (state == "dead" and not v.visible)


func busy() -> bool:
	return state == "walk"


func _hide() -> void:
	v.visible = false
	v.collision_layer = 0
	v.collision_mask = 0
	v.freeze_mode = RigidBody3D.FREEZE_MODE_KINEMATIC
	v.freeze = true
	var S: Vector3 = surv.xz(surv.val("spire", [4240, 4240]))
	var p := S + Vector3(-350.0 - 80.0 * float(idx), 0, -350.0)
	p.y = _g(p) + 0.5
	v.global_position = p
	state = "pool"
	v.occupied = surv.pool_occupied()   # V67S3 POOLIDLE


func launch() -> void:
	if state == "dead":
		VehDmg.repair(surv.game, v)
	var S: Vector3 = surv.xz(surv.val("spire", [4240, 4240]))
	var F: Vector3 = surv.xz(surv.val("firebase", [0, 0]))
	var base := atan2(S.z - F.z, S.x - F.x)
	var spread := deg_to_rad(float(cfg.get("spawn_spread_deg", 50.0)))
	var a := base + (spread if idx % 2 == 0 else -spread) * (0.5 + 0.5 * fposmod(float(idx) * 0.618, 1.0))
	var p := F + Vector3(cos(a), 0, sin(a)) * float(cfg.get("spawn_r_m", 900.0))
	p.y = _g(p) + 0.5
	var to := F - p
	v.global_transform = Transform3D(Basis(Vector3.UP, atan2(-to.x, -to.z)), p)
	v.visible = true
	v.collision_layer = int(_layers[0])
	v.collision_mask = int(_layers[1])
	v.crew_v58 = self
	v.occupied = true
	v.set("was_occ", true)
	v.set("role", "driver")
	if not surv.game.veh58.has(v):
		surv.game.veh58.append(v)
	if surv.control() != "beetlepaused":   # #121 WAKE (proven 5 Dec: launch left v.paused = true; the walker is built paused like every V58 vehicle and was not in game.veh58 when the game unpaused, so tick() returned before drive_cmd). Red: REACH_SURVIVAL_CONTROL=beetlepaused
		v.set_paused(bool(surv.game.get("paused")))
	counted = false
	state = "walk"
	surv.say("SURVIVAL %s LAUNCH Titan Beetle %d at %s" % [surv.mmss(surv.clock), idx, str(p.round())])


func tick_drive(_dt: float) -> void:
	if state != "walk":
		return
	if VehDmg.wrecked(v):
		state = "dead"
		if not counted:
			counted = true
			surv.stats.beetles_killed = int(surv.stats.beetles_killed) + 1
			surv.say("SURVIVAL %s Titan Beetle %d DESTROYED at %s" % [surv.mmss(surv.clock), idx, str((v as Node3D).global_position.round())])
		v.crew_v58 = null


var _on_player := false   ## #121: the target is the player (else the firebase)
var _trace_t := 0.0

## #121: the player is on foot or in a ground vehicle (not in a craft)
func _ground_player() -> bool:
	var pos = surv.game.get("possession")
	var seat = pos.get("seat") if pos != null else null
	if seat == null:
		return true
	var air = surv.game.get("aircraft")
	return not (air is Array and (air as Array).has(seat))

func _target() -> Vector3:
	var F: Vector3 = surv.xz(surv.val("firebase", [0, 0]))
	var tp := F
	var pl = surv.game.get("player")
	if pl != null:
		var pp: Vector3 = (pl as Node3D).global_position
		_on_player = false
		if OS.get_environment("REACH_BEETLEWALK_V67") != "on":   # #121 off: the old rule (the player within 600 m, flying or not)
			if pp.distance_to((v as Node3D).global_position) < 600.0:
				tp = pp
				_on_player = true
		elif pp.distance_to((v as Node3D).global_position) < 300.0 and _ground_player():   # #121: only a player on foot or in a ground vehicle, within ~300 m
			tp = pp
			_on_player = true
	tp.y = _g(tp)
	return tp


# ---- the crew_v58 door (fps/v58/vehicle_v58.gd, seat_v58.gd, crew_v58.gd statics, vehdmg_v58.team_of) ------------------------------------------------------

func drive_cmd(_veh: Node, _cmd: Dictionary) -> Dictionary:
	var me: Vector3 = (v as Node3D).global_position
	var tp := _target()
	aim = tp + Vector3(0, 1.2, 0)
	var to := Vector3(tp.x - me.x, 0, tp.z - me.z)
	var dist := to.length()
	var fwd: Vector3 = -(v as Node3D).global_basis.z
	fwd.y = 0.0
	fwd = fwd.normalized()
	var err := fwd.signed_angle_to(to.normalized(), Vector3.UP) if dist > 1.0 else 0.0   # + = the target is to the left (counter-clockwise from above)
	var mx := -clampf(err * float(cfg.get("turn_gain", 2.0)), -1.0, 1.0)
	var old_rule := OS.get_environment("REACH_BEETLEWALK_V67") != "on"   # #121 walk-while-turning: OFF unless REACH_BEETLEWALK_V67=on (Claude1 02:28Z: unproven, off in V67S4); off = the V67S3 rule (throttle only when |err| < 1.2 rad, else pivot)
	var my := 0.0
	if old_rule:
		my = -1.0 if dist > float(cfg.get("standoff_m", 160.0)) and absf(err) < 1.2 else 0.0
	else:   # #121 (Claude1 02:01Z): walk while turning: throttle cos(err) up to 2.0 rad, pivot only beyond; the standoff only at the firebase (a player target is closed on)
		var stand := float(cfg.get("standoff_m", 160.0)) if not _on_player else 6.0
		my = -maxf(0.0, cos(err)) if dist > stand and absf(err) < 2.0 else 0.0
	if MoveNoise.on():   # V67S4b NOISE (movenoise_v67; hand-merged after #121's walk rules, Claude2 L0): the Beetle wanders off the line and back, and its stride comes and goes (the fire gate and the aim stay as they were); the rig's max_speed (_tune_walk, walk_mps) still caps the walk
		var mn_v67 := MoveNoise.beetle(idx, float(surv.clock), dist - float(cfg.get("standoff_m", 160.0)))
		mx = -clampf((err + mn_v67.x) * float(cfg.get("turn_gain", 2.0)), -1.0, 1.0)
		var err2 := err + mn_v67.x   # movenoise v2 (Claude1 06:47Z), hand-merged over #121: the walk gate reads the error to the heading it wants (the raw gate stopped it mid-weave at strength 2)
		if old_rule:
			my = -1.0 if dist > float(cfg.get("standoff_m", 160.0)) and absf(err2) < 1.2 else 0.0
		else:
			var stand2 := float(cfg.get("standoff_m", 160.0)) if not _on_player else 6.0
			my = -maxf(0.0, cos(err2)) if dist > stand2 and absf(err2) < 2.0 else 0.0
		my *= mn_v67.y
	_trace_t += 1.0 / maxf(1.0, float(Engine.physics_ticks_per_second))
	if _trace_t >= 5.0:   # #121 trace: one line per Beetle every 5 s
		_trace_t = 0.0
		surv.say("SURVIVAL BEETLE %d pos %s target %s (%s) dist %.0f err %.2f throttle %.2f speed %.1f rule %s" % [idx, str(me.round()), str(tp.round()), "player" if _on_player else "firebase", dist, err, -my, (v as Node3D).get("linear_velocity").length() if (v as Node3D).get("linear_velocity") != null else -1.0, "old" if old_rule else "walkturn"])
	return {"move": Vector2(mx, my), "fire": dist <= float(cfg.get("fire_r_m", 450.0))}


func aim_point_for(_veh: Node) -> Vector3:
	return aim


func _crew_of(_veh: Node):
	return crew


func ai_drives(_veh: Node) -> bool:
	return true


func ai_aboard(_veh: Node) -> bool:
	return true


func player_drives(_veh: Node) -> bool:
	return false


func _pick_seat(_veh: Node) -> String:
	return "driver"


func _swap_out(_veh: Node, _role: String) -> bool:
	return false   # the player cannot take an Amalgam Titan Beetle's seat


func _yield(_veh: Node) -> void:
	pass


func _g(p: Vector3) -> float:
	return Terrain.height_at(p.x, p.z)
