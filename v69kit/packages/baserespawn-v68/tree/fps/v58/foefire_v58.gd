## V58 lane FOEFIRE (wave 12, S-2026-11-08-V58; Costa's play note 3): the Covenant fight a player who sits in a vehicle.
## Before this, the soldiers' player proxy (fps/merge02/director.gd PlayerProxy) was alive only ON_FOOT, so a player in the Scorpion was no one's
## target, nothing aimed at him, and a hit on a vehicle was a spark (no damage anywhere).
##   foe_vehicle_v58  a player seated in a land vehicle (possession mode ROVER: the Warthog and Astra's Mongoose, Ghost, Scorpion, Wraith) is the
##                    Covenant's target: they see the vehicle (their sight ray passes the hull it sits in, nothing else), aim at its middle, and their
##                    bolts wear its hull down (data/v58/foefire.json `vehicles`: hull, the share of a gun bolt the hull takes, the share an open seat
##                    passes to the player). An empty hull is knocked out: a blast (Astra's frag blast carrier through arms_v58 when it is there),
##                    the player killed (medical recovery, the same as on foot) and the vehicle recovered to its pad with a full hull.
##                    A parked empty vehicle is never a target: nothing here reads a vehicle unless the player sits in it.
##   foe_grenade_v58  Grunts and Elites throw plasma grenades (Astra's grenade model, stuck glow and blast; arms.json's plasma numbers) at a player's
##                    vehicle they can see, 6-24 m away (brain.gd calls grenade_try; the throw is an arc solved to where the soldier BELIEVES the
##                    vehicle is, with an aim error from the soldier's own seeded RNG). A soldier draws from its RNG only when its target is a
##                    seated player, so an AI-only fight's choices are unchanged.
## Views (Rule 10): the body (first-person) world only; nothing under sim/ reads it. Off (REACH_FOE_VEHICLE_V58=off / REACH_FOE_GRENADE_V58=off) =
## the W12 tree exactly. Everything here is fiction (a video game).
extends RefCounted

const V58 := preload("res://fps/v58/loader.gd")
const PointsV58 := preload("res://fps/points/points.gd")
const B8Rest := preload("res://fps/v58/b8rest_v58.gd")
const VehDmg := preload("res://fps/v58/vehdmg_v58.gd")   # V58 VEHDMG (vehdmg_v58): the one hit-point pool

const MASK_GREN := 1 | 4 | 32          ## the world, vehicles and parked hulls, soldiers' hitboxes

## gauge controls only (tests/v58/test_foefire.gd); never set in the game
static var control_old_target := false   ## the proxy is alive ON_FOOT only (the W12 rule): a seated player is nobody's target
static var control_last_seat := false    ## a planted defect: after the player leaves a vehicle the proxy stays on that vehicle (an empty vehicle stays a target)
static var control_no_grenade := false   ## no soldier ever throws


static func on() -> bool:
	return V58.flag("foe_vehicle_v58") and not control_old_target


static func grenades_on() -> bool:
	return on() and V58.flag("foe_grenade_v58") and not control_no_grenade


## The land vehicle the player sits in, or null (off, on foot, in a craft, in the DEV camera, dead).
static func seated_target(game) -> PhysicsBody3D:
	if game == null or not on():
		return null
	var pos = game.get("possession")
	if pos == null:
		return null
	if control_last_seat and pos.mode == "ON_FOOT":
		var last = game.get_meta("foefire_last_seat", null)
		return last if (last != null and is_instance_valid(last)) else null
	if pos.mode != "ROVER" or pos.seat == null or not is_instance_valid(pos.seat):
		return null
	if control_last_seat:
		game.set_meta("foefire_last_seat", pos.seat)
	return pos.seat


## PlayerProxy.alive with this switch: on foot as before, or seated in a land vehicle (health above zero either way).
static func proxy_alive(game) -> bool:
	if game == null or game.player == null or game.vitals.health <= 0.0:
		return false
	if game.possession.mode == "ON_FOOT" and not control_last_seat:
		return true
	return seated_target(game) != null


## The vehicle's middle (its colliders' bounds, cached on the vehicle) in world space.
static func centre(v: PhysicsBody3D) -> Vector3:
	return v.global_transform * _local_box(v).get_center()


static func top(v: PhysicsBody3D) -> Vector3:
	var b: AABB = _local_box(v)
	return v.global_transform * (b.get_center() + Vector3(0.0, b.size.y * 0.4, 0.0))


static func half_size(v: PhysicsBody3D) -> float:
	var b: AABB = _local_box(v)
	return 0.5 * Vector2(b.size.x, b.size.z).length()


static func _local_box(v: PhysicsBody3D) -> AABB:
	if v.has_meta("foefire_box"):
		return v.get_meta("foefire_box")
	var box := AABB()
	var first := true
	var stack: Array = [v]
	while not stack.is_empty():
		var n: Node = stack.pop_back()
		for k in n.get_children():
			stack.append(k)
		if n is CollisionShape3D and (n as CollisionShape3D).shape != null and not (n as CollisionShape3D).disabled:
			var cs := n as CollisionShape3D
			var xf: Transform3D = v.global_transform.affine_inverse() * cs.global_transform
			var sb: AABB = xf * cs.shape.get_debug_mesh().get_aabb()
			if first:
				box = sb
				first = false
			else:
				box = box.merge(sb)
	if first:
		box = AABB(Vector3(-1.0, 0.0, -1.5), Vector3(2.0, 1.6, 3.0))
	v.set_meta("foefire_box", box)
	return box


static func sight_exclude(game) -> Array[RID]:
	var v := seated_target(game)
	var ex: Array[RID] = []
	if v != null:
		ex.append(v.get_rid())
	return ex


## ---- the hull ---------------------------------------------------------------------------------------------------------------------------------------------

static func _row(v: PhysicsBody3D) -> Dictionary:
	var tbl: Dictionary = V58.value("foefire", "vehicles", {})
	var id: String = String(v.get("actor_id")) if v.get("actor_id") != null else ""
	if not tbl.has(id):
		id = "rover" if String(v.name).to_lower().contains("rover") or String(v.get_script().resource_path).contains("actors/rover") else "_default"
	return tbl.get(id, tbl.get("_default", {"hull": 400.0, "small_arms": 0.5, "bleed": 0.3}))


## A soldier's sight ray to a seated player: seen when the ray meets nothing, or meets the vehicle he sits in first (its hull is what they see).
static func sees_seated(d: Node, eye: Vector3, e) -> bool:
	var v := seated_target(d.game)
	if v == null:
		return false
	var sp: PhysicsDirectSpaceState3D = d.get_world_3d().direct_space_state
	for pt in [e.chest_pos(), e.head_pos()]:
		d.stats.los_rays += 1
		var hit: Dictionary = sp.intersect_ray(PhysicsRayQueryParameters3D.create(eye, pt, d.MASK_LOS))
		if hit.is_empty() or hit.collider == v:
			return true
	return false


static func hull(v: PhysicsBody3D) -> float:
	if VehDmg.on():   # V58 VEHDMG: the vehicle's one pool
		return VehDmg.hp(v)
	if not v.has_meta("foefire_hull"):
		v.set_meta("foefire_hull", float(_row(v).get("hull", 400.0)))
	return float(v.get_meta("foefire_hull"))


static func hull_max(v: PhysicsBody3D) -> float:
	if VehDmg.on():   # V58 VEHDMG
		return VehDmg.max_hp(v)
	return float(_row(v).get("hull", 400.0))


## A soldier's shot or a grenade reached `col`. If it is the vehicle the player sits in, wear its hull and pass the open seat's share to the player.
## Returns true when the hit was taken by a seated player's vehicle (the caller still draws its spark).
static func vehicle_hit(game, col: Object, damage: float, grenade: bool, reason: String) -> bool:
	var v := seated_target(game)
	if v == null or col == null or col != v:
		return false
	var row: Dictionary = _row(v)
	var take: float = damage * (1.0 if grenade else float(row.get("small_arms", 0.5)))
	var left: float = maxf(0.0, hull(v) - take)
	v.set_meta("foefire_hull", left)
	v.set_meta("foefire_taken", float(v.get_meta("foefire_taken", 0.0)) + take)
	var bleed: float = damage * float(row.get("bleed", 0.0))
	if bleed > 0.0:
		hurt_seated(game, bleed, reason)
	if left <= 0.0 and seated_target(game) == v:
		knock_out(game, v)
	elif game.possession.mode == "ROVER" and game.possession.seat == v:
		game.possession.message = "%s · hull %d%%" % [reason, ceili(100.0 * left / maxf(1.0, hull_max(v)))]
	return true


## vitals.damage refuses a seated player (it is for the body on foot); this is the same rule for a hit that reaches an open seat.
static func hurt_seated(game, amount: float, reason: String) -> void:
	var vt = game.vitals
	if game.paused or amount <= 0.0 or vt.health <= 0.0:
		return
	amount = PointsV58.damage_through(amount)
	vt.health = maxf(0.0, vt.health - amount)
	vt.last_damage = reason
	vt.hurt_left = 0.55
	game.possession.message = "%s · %d health" % [reason, ceili(vt.health)]
	if vt.health <= 0.0:
		_player_down(game, "Medical recovery · returned to hangar")


static func _player_down(game, msg: String) -> void:
	var vt = game.vitals
	vt.deaths += 1
	PointsV58.on_player_death(game)
	game.cancel_inputs()
	if load("res://fps/v66/c1/deathcam.gd").begin(game, _player_up_c1.bind(game, msg)):   # CLAUDE1 #48 (deathcam_v66): the same respawn, after the death camera
		return
	_player_up_c1(game, msg)


static func _player_up_c1(game, msg: String) -> void:
	var vt = game.vitals
	var died_at: Vector3 = game.player.global_position   # J-90 ELEPHANTDEPLOY: where he died
	if not game.reset_player("demo") and V58.flag("release_crew_v58"):      # releases the seat (possession.release) and puts the body at the hangar start
		game.possession.release()   # V58 FIXSEAT (C4-02): the hangar start was blocked and reset_player() released nothing: the player was healed and "returned" while still seated; the seat is released here (the crew rule is release()'s)
	vt.heal()
	game.possession.message = msg
	var ele_br68 := false   # V68 BASERESPAWN: did the Elephant respawn move him
	if load("res://fps/v66/elephantdeploy/deploy.gd").respawn_player(game, died_at):   # J-90 ELEPHANTDEPLOY (elephantspawn_v66; off: false, the firebase respawn stands)
		game.possession.message = "Respawned at the deployed Elephant"
		ele_br68 = true
	load("res://fps/v68/baserespawn/baserespawn.gd").apply(game, died_at, ele_br68)   # V68 BASERESPAWN (baserespawn_v68; off: nothing): always the base start, never the death spot


## The hull is empty: the vehicle is knocked out with the player in it.
static func knock_out(game, v: PhysicsBody3D) -> void:
	var at: Vector3 = centre(v)
	game.set_meta("foefire_knockouts", int(game.get_meta("foefire_knockouts", 0)) + 1)
	var arms: Node = _arms(game)
	if arms != null:
		var fd: Dictionary = (V58.value("arms", "grenades", {}) as Dictionary).get("frag", {})
		arms._boom(at, Color(String(fd.get("colour", "ffc078"))), maxf(4.0, half_size(v) * 1.6), "frag")
		if fd.has("sound"):
			arms._boom_sound(String(fd["sound"]), at)
	if game.fx != null:
		game.fx.impact(at, Vector3.UP, false, true)
	game.vitals.health = 0.0
	_player_down(game, "Vehicle destroyed · medical recovery · returned to hangar")
	v.set_meta("foefire_hull", hull_max(v))
	if game.has_method("reset_vehicle"):
		game.reset_vehicle(v)      # the wreck is recovered to its pad (a husk is the next wave's art)
	game.possession.message = "Vehicle destroyed · medical recovery · returned to hangar"


static func _arms(game) -> Node:
	if game == null or not game.is_inside_tree():
		return null
	for n in game.get_tree().get_nodes_in_group("arms_v58"):
		if is_instance_valid(n) and n.get("game") == game:
			return n
	return null


## ---- grenades (brain.gd asks; the director steps them) ----------------------------------------------------------------------------------------------------

static func _gcfg() -> Dictionary:
	return V58.value("foefire", "grenade", {})


static func _pdef() -> Dictionary:
	return (V58.value("arms", "grenades", {}) as Dictionary).get("plasma", {})


class State:
	extends RefCounted
	var flying: Array = []           ## {pos, vel, node, fuse, age, stuck, stuck_to, local, thrower, squad, team}
	var thrown := 0
	var blasts: Array = []           ## {pos, t, thrower, stuck_vehicle, vehicle_dmg}
	var squad_busy: Dictionary = {}  ## squad id -> grenades in the air


static func state(d: Node) -> State:
	if not d.has_meta("foefire_v58"):
		d.set_meta("foefire_v58", State.new())
	return d.get_meta("foefire_v58")


## Called by the brain just before its trigger decision. Returns true when this soldier throws (or is mid-throw) this tick: no gun fire then.
static func grenade_try(b, tgt, now: float) -> bool:
	if tgt == null or not grenades_on():
		return false
	var crewed_v = null   # V58 VEHDMG (vehdmg_ai_v58): a Marine-crewed vehicle is a grenade target too
	if tgt.get("is_player") != true:
		crewed_v = VehDmg.crewed_target_vehicle(b, tgt)
		if crewed_v == null:
			return false
	var s: Node = b.s
	var d: Node = b.d
	if now < b.gren_hold_until:
		return true      # the throw itself
	var v = seated_target(d.game) if crewed_v == null else crewed_v   # V58 VEHDMG
	if v == null:
		return false
	var g: Dictionary = _gcfg()
	if not (g.get("throwers", []) as Array).has(s.type_id):
		return false
	if b.gren_left < 0:
		b.gren_left = int(g.get("carry", 2))
	if b.gren_left <= 0 or not b.target_los or now < b.react_until:
		return false
	if not (b.state in ["OPEN", "IDLE", "ADVANCE"] or (b.state == "COVER" and b.peek_phase == "peek")):
		return false
	if b.gren_next_t < 0.0:      # the first sight of a vehicle: a short wait before the first throw (the soldier's own RNG: drawn only here)
		var fw: Array = g.get("first_wait_s", [1.0, 2.5])
		b.gren_next_t = now + s.rng.randf_range(float(fw[0]), float(fw[1]))
		return false
	if now < b.gren_next_t:
		return false
	var st: State = state(d)
	var sq: String = String(s.squad)
	if int(st.squad_busy.get(sq, 0)) > 0:
		return false
	var aim: Vector3 = b.target_belief_pos()
	var origin: Vector3 = s.eye_pos() + s.forward() * 0.3
	var dist: float = Vector2(aim.x - origin.x, aim.z - origin.z).length()
	if dist < float(g.get("min_m", 6.0)) or dist > float(g.get("max_m", 24.0)):
		return false
	# aim error (the soldier's RNG): sideways and along the throw, growing with the distance
	var sig: float = float(g.get("sigma_m_at_20m", 1.2)) * dist / 20.0
	var flat := Vector3(aim.x - origin.x, 0.0, aim.z - origin.z).normalized()
	var side := flat.cross(Vector3.UP)
	aim += side * s.rng.randfn(0.0, sig) + flat * s.rng.randfn(0.0, sig)
	var vel = solve_arc(origin, aim, float(g.get("speed_mps", 14.0)), float((V58.value("arms", "throw", {}) as Dictionary).get("gravity", 9.8)))
	var cd: Array = g.get("cooldown_s", [6.0, 10.0])
	b.gren_next_t = now + s.rng.randf_range(float(cd[0]), float(cd[1]))
	if vel == null:
		return false
	b.gren_left -= 1
	b.gren_hold_until = now + float(g.get("throw_s", 0.45))
	b.in_burst = false
	s.gesture_start("throw")
	_spawn(d, s, origin, vel)
	d.emit(s.id, "grenade", {"type": "plasma", "origin": origin, "aim": aim, "target": -1000, "dist": dist})
	return true


## The low arc from `a` to `b` at launch speed `v` (gravity `g`), or null when out of reach.
static func solve_arc(a: Vector3, b: Vector3, v: float, g: float):
	var dx := Vector2(b.x - a.x, b.z - a.z)
	var x: float = dx.length()
	var y: float = b.y - a.y
	if x < 0.1:
		return null
	var v2 := v * v
	var disc: float = v2 * v2 - g * (g * x * x + 2.0 * y * v2)
	if disc < 0.0:
		return null
	var th: float = atan((v2 - sqrt(disc)) / (g * x))
	var dir := Vector3(dx.x / x, 0.0, dx.y / x)
	return dir * (v * cos(th)) + Vector3.UP * (v * sin(th))


static func _spawn(d: Node, s: Node, origin: Vector3, vel: Vector3) -> void:
	var st: State = state(d)
	var pd: Dictionary = _pdef()
	var node: Node3D = null
	var glb: String = String(pd.get("glb", ""))
	if glb != "" and ResourceLoader.exists(glb):
		node = (load(glb) as PackedScene).instantiate()
		d.add_child(node)
		node.global_position = origin
	st.flying.append({"pos": origin, "vel": vel, "node": node, "fuse": float((V58.value("arms", "throw", {}) as Dictionary).get("max_flight_s", 4.0)), "age": 0.0,
		"stuck": false, "stuck_to": null, "local": Vector3.ZERO, "thrower": s.id, "squad": String(s.squad), "team": s.team, "ex": d._shot_exclusions(s)})
	st.thrown += 1
	st.squad_busy[String(s.squad)] = int(st.squad_busy.get(String(s.squad), 0)) + 1


## One fixed step of every NPC grenade (the director calls it after the bolts).
static func step(d: Node, dt: float) -> void:
	if not d.has_meta("foefire_v58"):
		return
	var st: State = state(d)
	if st.flying.is_empty():
		return
	var pd: Dictionary = _pdef()
	var grav: float = float((V58.value("arms", "throw", {}) as Dictionary).get("gravity", 9.8))
	var space: PhysicsDirectSpaceState3D = d.get_world_3d().direct_space_state
	for i in range(st.flying.size() - 1, -1, -1):
		var g: Dictionary = st.flying[i]
		g["age"] = float(g["age"]) + dt
		g["fuse"] = float(g["fuse"]) - dt
		if bool(g["stuck"]):
			var to = g["stuck_to"]
			if to != null and is_instance_valid(to) and (to as Node3D).is_inside_tree():
				g["pos"] = (to as Node3D).to_global(g["local"])
		else:
			var p: Vector3 = g["pos"]
			var vv: Vector3 = g["vel"]
			var nxt: Vector3 = p + vv * dt + Vector3(0.0, -grav, 0.0) * (0.5 * dt * dt)
			var q := PhysicsRayQueryParameters3D.create(p, nxt, MASK_GREN, g["ex"])
			var hit: Dictionary = space.intersect_ray(q)
			if hit.is_empty():
				g["pos"] = nxt
				g["vel"] = vv + Vector3(0.0, -grav, 0.0) * dt
			else:
				g["stuck"] = true
				g["fuse"] = float(pd.get("fuse_s", 1.4))
				g["pos"] = (hit.position as Vector3) + (hit.normal as Vector3) * 0.04
				g["vel"] = Vector3.ZERO
				var col = hit.collider
				var holder: Node3D = null
				if col is Object and (col as Object).has_meta("m02_soldier"):
					holder = (col as Object).get_meta("m02_soldier")
				elif col is Node3D:
					holder = col
				if holder != null:
					g["stuck_to"] = holder
					g["local"] = holder.to_local(g["pos"])
		var node = g["node"]
		if node != null and is_instance_valid(node):
			(node as Node3D).global_position = g["pos"]
			if bool(g["stuck"]):
				var b8 = B8Rest.get_for(d.game)
				if b8 != null:
					b8.stuck_glow(g, node, float(pd.get("fuse_s", 1.4)))
			else:
				(node as Node3D).rotate_x(dt * 9.0)
		if float(g["fuse"]) <= 0.0:
			_explode(d, g)
			st.flying.remove_at(i)
			st.squad_busy[String(g["squad"])] = maxi(0, int(st.squad_busy.get(String(g["squad"]), 1)) - 1)


static func _explode(d: Node, g: Dictionary) -> void:
	var st: State = state(d)
	var pd: Dictionary = _pdef()
	var pos: Vector3 = g["pos"]
	var radius: float = float(pd.get("radius_m", 5.0))
	var base: float = float(pd.get("damage", 110.0))
	var edge: float = float(pd.get("edge_frac", 0.25))
	var bonus: float = float(pd.get("stuck_bonus", 80.0))
	var game = d.game
	for s in d.soldiers:      # friendly fire is on (R1 AI-10): a grenade hurts whoever is near
		if not s.alive or s.role == "dummy":
			continue
		var dist: float = (s.chest_pos() as Vector3).distance_to(pos)
		if dist > radius:
			continue
		var amount: float = base * lerpf(1.0, edge, dist / radius)
		if not d.los(pos + Vector3.UP * 0.3, s.chest_pos()):
			amount *= 0.25
		if g["stuck_to"] == s:
			amount += bonus
		s.take_damage(amount, "torso", pos, int(g["thrower"]), "plasma_grenade")
	var vdmg := 0.0
	var stuck_v := false
	if game != null and game.player != null:
		var v := seated_target(game)
		if VehDmg.on():   # V58 VEHDMG: the burst hurts every land vehicle in it that is not the thrower's team (the player's, a Marine crew's, an empty one)
			var takes: Dictionary = VehDmg.splash(game, pos, radius, base, "blast", {"team": String(g["team"]), "id": int(g["thrower"]), "label": "Plasma grenade"}, g["stuck_to"], edge)
			if g["stuck_to"] != null and VehDmg.is_vehicle(g["stuck_to"]):
				VehDmg.damage(game, g["stuck_to"], bonus, "blast", {"team": String(g["team"]), "id": int(g["thrower"]), "label": "Plasma grenade"})
			if v != null:
				stuck_v = g["stuck_to"] == v
				vdmg = float(takes.get(v, 0.0))
		if v != null and not VehDmg.on():
			stuck_v = g["stuck_to"] == v
			var dv: float = 0.0 if stuck_v else maxf(0.0, centre(v).distance_to(pos) - half_size(v))
			if dv <= radius:
				vdmg = base * lerpf(1.0, edge, dv / radius) + (bonus if stuck_v else 0.0)
				vehicle_hit(game, v, vdmg, true, "Plasma grenade")
		elif game.possession.mode == "ON_FOOT" and game.vitals != null:
			var pf: Vector3 = game.player.global_position + Vector3(0.0, 0.9, 0.0)
			var dp: float = pf.distance_to(pos)
			if dp <= radius:
				game.vitals.damage(base * lerpf(1.0, edge, dp / radius), "Plasma grenade")
	st.blasts.append({"pos": pos, "t": d.clock, "thrower": g["thrower"], "stuck_vehicle": stuck_v, "vehicle_dmg": vdmg})
	d.emit(int(g["thrower"]), "grenade_blast", {"pos": pos, "stuck_vehicle": stuck_v, "vehicle_dmg": vdmg})
	var arms: Node = _arms(game)
	if arms != null:
		arms._boom(pos, Color(String(pd.get("colour", "7cc4ff"))), radius, "plasma")
		if pd.has("sound"):
			arms._boom_sound(String(pd["sound"]), pos)
	if game != null and game.fx != null:
		game.fx.impact(pos, Vector3.UP, true, true)
	var node = g["node"]
	if node != null and is_instance_valid(node):
		(node as Node).queue_free()
