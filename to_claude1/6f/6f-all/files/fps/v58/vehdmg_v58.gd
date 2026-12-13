## V58 lane VEHDMG (wave 14, S-2026-11-06-V58; Costa R-V58-C-12, 9 Nov 2026: "please get this to work with vehicle damage and explosions etc").
## Everything here is fiction (a video game): hit points, smoke, fire and an explosion on a model.
## Before this, a crewed vehicle could not be hurt by the player's guns (VEHCREW kept the Wraith parked because of it): VEHCREW had a hull pool in each crew's record
## (enemy soldiers' rounds only) and FOEFIRE had one on the vehicle the player sat in (the Covenant's rounds and grenades only). This is the ONE pool.
##   vehdmg_v58        every land vehicle (the Warthog 'rover', Mongoose, Ghost, Scorpion, Wraith) has hit points (data/v58/vehdmg.json). Damage comes through damage():
##                     the player's rifle, the Warthog's chaingun, the Ghost's bolts, the tanks' coax guns, tank shells and mortar bombs (direct and splash), the player's grenades,
##                     soldiers' rounds (director._resolve_hit), AI vehicle guns and their splash (crew_v58), the Covenant's plasma grenades (foefire_v58), and other vehicles' explosions.
##                     No friendly fire: nothing hurts a vehicle that holds its own team (the player's seat counts as unsc; a crew's vehicle is its crew's team). At zero: explode().
##   vehdmg_smoke_v58  smoke under half the hit points, fire under a quarter (effects.gd stamps: no new shader, no new material), a wreck burns then smoulders.
##   vehdmg_ai_v58     the Covenant may take the Wraith; Grunts and Elites throw plasma grenades at a Marine-crewed vehicle they see (foefire_v58 grenade_try).
## explode(): Astra's frag blast carrier (through arms_v58) and her sound, a burst of smoke, a blast that hurts and throws every body inside its radius (soldiers alive or dead,
## the player on foot) and shakes the other vehicles in it (damage: a chain); the crew is killed (the tanks) or thrown out (open vehicles); a player in the seat dies like on foot
## (medical recovery); the vehicle becomes a WRECK: the approved model with its own materials darkened (never a new shape), tilted a few degrees, sunk to the floor, smoking,
## frozen where it stands, not drivable and not enterable, its seat gone. Off (REACH_VEHDMG_V58=off) = the CP6 tree exactly.
## Views (Rule 10): the body/FPS hangar only (the vehicles exist only there); nothing under sim/ reads this.
extends Node

const V58 := preload("res://fps/v58/loader.gd")
const SeatDoor := preload("res://fps/v59/seatdoor/door.gd")
const GearV67 := preload("res://fps/v67/gear/gear.gd")   # V67 GEARDMG (geardmg_v67): wheel and tread zones beside the hull pool (off: every call returns at once)   # V59 SEATDOOR (seatdoor_v59): a wreck puts everyone out through the one seat door   # V59 SEATDOOR (seatdoor_v59): a wreck puts everyone out through the one seat door
const VehNetV67 := preload("res://fps/v67/vehnet/vehnet.gd")   # V67 VEHNET: on a joiner, the hull is the host's (rounds and blasts go there as claims)
const AirDmgV66 := preload("res://fps/v66/crash/airdmg.gd")   # V66 CRASH (airdmg_v66): aircraft join this one pool; every entry point below forwards a craft (one line each)

## gauge controls only (tests/v58/test_vehdmg.gd); never set in the game
static var control_no_explosion := false      ## at zero the vehicle becomes a wreck but nothing blows (no blast, no throw)
static var control_no_crew_death := false     ## at zero the crew is left sitting in the wreck, unhurt


static func on() -> bool:
	return true


static func cfg(key: String, dflt = null):
	return V58.value("vehdmg", key, dflt)


static func fx_cfg(key: String, dflt = 0.0):
	return (cfg("fx", {}) as Dictionary).get(key, dflt)


static func boom_cfg(key: String, dflt = 0.0):
	return (cfg("boom", {}) as Dictionary).get(key, dflt)


## The Covenant crew rows VEHCREW's own list does not have (the Wraith).
static func cov_extra() -> Array:
	return (cfg("ai", {}) as Dictionary).get("cov_extra", [])


# ---- which vehicle, its row, its state -----------------------------------------------------------------------------------------------------------------------

## A land vehicle: the Warthog or one of Astra's four (not a craft).
static func is_vehicle(o) -> bool:
	return o != null and is_instance_valid(o) and o is VehicleBody3D and o.get("kind") != null and String(o.get("kind")) == "ROVER"


static func vid(v) -> String:
	return String(v.get("actor_id")) if v.get("actor_id") != null and String(v.get("actor_id")) != "" else "rover"


static func row(v) -> Dictionary:
	var tbl: Dictionary = cfg("vehicles", {})
	var r65 = v.get("row") if v != null else null   # V65 VEH0: a vehicle package row: its own damage row, else the row of the vehicle it takes its tables from
	if r65 is Dictionary and (r65 as Dictionary).has("tables_from_v65"):
		if (r65 as Dictionary).has("vehdmg_v65"):
			return r65.vehdmg_v65
		if not tbl.has(vid(v)) and tbl.has(String(r65.tables_from_v65)):
			return tbl[String(r65.tables_from_v65)]
	if not tbl.has(vid(v)): # V58 REQVAR: the Warthog variants and the Gungoose (data/v58/reqvar.json values.vehdmg), the rows this file's own table does not have
		var rv: Dictionary = V58.value("reqvar", "vehdmg", {})
		if rv.has(vid(v)):
			return rv[vid(v)]
	return tbl.get(vid(v), tbl.get("_default", {"hp": 400, "small": 0.5, "heavy": 1.0, "blast": 1.0, "bleed": 0.3, "explosion": {"radius": 6.0, "damage": 100.0}, "crew": "thrown", "wreck_roll_deg": 6.0}))


static func st(v) -> Dictionary:
	if not v.has_meta("vd_v58"):
		var hp0 := float(row(v).get("hp", 400))
		v.set_meta("vd_v58", {"hp": hp0, "max": hp0, "taken": 0.0, "hits": 0, "wreck": false, "smoke_t": 0.0, "fire_t": 0.0, "smoke_n": 0, "fire_n": 0, "age": 0.0,
			"wreck_age": 0.0, "by_team": {}, "exploded": false, "saved": {}, "last_src": {}, "boom_at": Vector3.ZERO, "boom_bodies": 0, "boom_hurt": 0, "boom_thrown": 0})
	return v.get_meta("vd_v58")


static func hp(v) -> float:
	return float(st(v).hp)


static func max_hp(v) -> float:
	return float(row(v).get("hp", 400))


static func wrecked(v) -> bool:
	return v != null and is_instance_valid(v) and v.get("vd_wreck") == true


## Every land vehicle in the game.
static func all_vehicles(game) -> Array:
	var out: Array = []
	if game == null:
		return out
	var r = game.get("rover")
	if r != null and is_instance_valid(r):
		out.append(r)
	var vs = game.ground_vehicles() if game.has_method("ground_vehicles") else null   # THE vehicle list's ground vehicles (rebuild Step 6d)
	if vs != null:
		for v in vs:
			if v != null and is_instance_valid(v):
				out.append(v)
	return out


static func _crew_mgr(game):
	var CrewV58 = load("res://fps/v58/crew_v58.gd")
	return CrewV58.of(game.soldiers) if game != null and game.get("soldiers") != null else null


## The team a vehicle fights for: unsc while the player sits in it, its crew's team while crewed, "" empty (hurt by anyone).
static func team_of(game, v) -> String:
	if game != null and game.get("possession") != null and game.possession.seat == v and game.possession.mode == "ROVER":
		return "unsc"
	var cm = v.get("crew_v58")
	if cm != null:
		var c = cm._crew_of(v)
		if c != null:
			return String(c.team)
	return ""


static func _centre(v) -> Vector3:
	return load("res://fps/v58/foefire_v58.gd").centre(v)


static func _half(v) -> float:
	return load("res://fps/v58/foefire_v58.gd").half_size(v)


# ---- damage ----------------------------------------------------------------------------------------------------------------------------------------------------

## One hit. raw = the weapon's damage; cls = "small" | "heavy" | "blast" (the vehicle's row says how much of it the hull takes). src = {team, id, label}.
## Returns the hit points taken. A vehicle that holds the shooter's own team takes nothing.
## Step 6f-3: the old callers' door; the hit goes through the one damage call (fps/combat/damage.gd), which routes a fortress turret, a craft or a
## land vehicle (below, _apply_vehicle_6f) exactly as this function's first lines did.
static func damage(game, v, raw: float, cls: String, src: Dictionary) -> float:
	return preload("res://fps/combat/damage.gd").apply(game, v, raw, cls, src, {"pool": "vehicle"})


## Step 6f-3: the land-vehicle adapter of Damage.apply (only fps/combat/damage.gd calls it). The old damage() body after its routing lines, unchanged.
static func _apply_vehicle_6f(game, v, raw: float, cls: String, src: Dictionary) -> float:
	if not is_vehicle(v) or raw <= 0.0:
		return 0.0
	var s: Dictionary = st(v)
	if bool(s.wreck):
		return 0.0
	var vt := team_of(game, v)
	var steam := String(src.get("team", ""))
	if vt != "" and steam != "" and vt == steam:
		return 0.0
	var r: Dictionary = row(v)
	var take: float = raw * float(r.get(cls, 1.0))
	s.hp = maxf(0.0, float(s.hp) - take)
	s.taken = float(s.taken) + take
	s.hits = int(s.hits) + 1
	s.last_src = src
	s.by_team[steam] = float(s.by_team.get(steam, 0.0)) + take
	mgr(game)     # the manager (smoke, fire, thrown bodies) exists from the first hit
	v.set_meta("foefire_taken", float(v.get_meta("foefire_taken", 0.0)) + take)     # FOEFIRE's sensor (FOEVEH reads it)
	var seated: bool = game != null and game.get("possession") != null and game.possession.seat == v and game.possession.mode == "ROVER"
	if seated and steam == "cov":
		var FoeFire = load("res://fps/v58/foefire_v58.gd")
		var bleed: float = raw * float(r.get("bleed", 0.0))
		if bleed > 0.0 and FoeFire.on():
			preload("res://fps/combat/damage.gd").player_hit(game, bleed, String(src.get("label", "Hit")), "seated", cls)   # Step 6f-2
	if float(s.hp) <= 0.0:
		explode(game, v, src)
	elif seated and game.possession.mode == "ROVER":
		game.possession.message = "%s · hull %d%%" % [String(src.get("label", "Hit")), ceili(100.0 * float(s.hp) / maxf(1.0, float(s.max)))]
	return take


## A burst at `at`: every vehicle inside `radius` (the distance counted to the vehicle's nearest part, roughly) takes `dmg` falling to `edge` x dmg at the edge.
## `direct` (a vehicle the burst touched) takes the full damage. Returns {vehicle: hit points taken}.
static func splash(game, at: Vector3, radius: float, dmg: float, cls: String, src: Dictionary, direct = null, edge := 0.0, skip = null) -> Dictionary:
	var out := {}
	if VehNetV67.claim_splash(game, at, radius, dmg, cls, src, direct, edge, skip):   # V67 VEHNET: the joiner's burst goes to the host (VBOOM)
		return out
	if game != null and is_instance_valid(game) and (game as Object).has_meta("fortturret_v68_node"): load("res://fps/v68/fortturret/fortturret.gd").splash_all(game, at, radius, dmg, cls, src, direct, edge)   # Step 4.2b: the fortress turrets in the burst
	for v in all_vehicles(game):
		if v == skip or bool(st(v).wreck):
			continue
		var d := 0.0
		if v != direct:
			d = maxf(0.0, _centre(v).distance_to(at) - _half(v))
		if d > radius:
			continue
		out[v] = damage(game, v, dmg * lerpf(1.0, edge, clampf(d / maxf(radius, 0.01), 0.0, 1.0)), cls, src)
		if float(out[v]) > 0.0:
			GearV67.blast(game, v, at, radius, dmg, cls)   # V67 GEARDMG
	if AirDmgV66.on() and game != null and game.get("aircraft") != null:   # V66 CRASH (airdmg_v66): the craft in the burst too
		for c in game.aircraft:
			if c == skip or not AirDmgV66.is_craft(c) or AirDmgV66.down(c) or not (c as Node3D).visible:
				continue
			var dc := 0.0 if c == direct else maxf(0.0, _centre(c).distance_to(at) - _half(c))
			if dc <= radius:
				out[c] = AirDmgV66.damage(game, c, dmg * lerpf(1.0, edge, clampf(dc / maxf(radius, 0.01), 0.0, 1.0)), cls, src, "", (c as Node3D).global_transform.affine_inverse() * at)
	return out


## One vehicle in a shell's burst: all the damage when the shell struck it, else falling to nothing at `radius` (counted from the vehicle's nearest part, roughly).
static func shell_hit(game, v, at: Vector3, radius: float, dmg: float, direct: bool, src: Dictionary) -> float:
	if AirDmgV66.on() and AirDmgV66.is_craft(v):   # V66 CRASH (airdmg_v66)
		var dc := 0.0 if direct else maxf(0.0, _centre(v).distance_to(at) - _half(v))
		return 0.0 if dc > radius else AirDmgV66.damage(game, v, dmg * (1.0 - dc / maxf(radius, 0.01)), "heavy", src)
	if not is_vehicle(v) or bool(st(v).wreck):
		return 0.0
	if VehNetV67.claim_shell(game, v, at, radius, dmg, direct, src):   # V67 VEHNET: the joiner's shell goes to the host (VBOOM)
		return 0.0
	var d := 0.0 if direct else maxf(0.0, _centre(v).distance_to(at) - _half(v))
	if d > radius:
		return 0.0
	var take67 := damage(game, v, dmg * (1.0 - d / maxf(radius, 0.01)), "heavy", src)
	if take67 > 0.0:
		GearV67.blast(game, v, at, radius, dmg, "heavy")   # V67 GEARDMG
	return take67


## foefire_v58.grenade_try: the vehicle a Marine-crewed target rides, when it is an enemy of the thrower (vehdmg_ai_v58), else null.
static func crewed_target_vehicle(b, tgt):
	if tgt == null:
		return null
	var Crew = load("res://fps/v58/crew_v58.gd")
	if not Crew.riding(tgt):
		return null
	var veh = Crew.ride_of(tgt).get("veh")
	if not is_vehicle(veh) or bool(st(veh).wreck) or String(tgt.team) == String(b.s.team):
		return null
	return veh


## The hooks' one-liners.
static func player_round(game, col: Object, raw: float, label: String, shape_v66: int = -1, at_v67 := Vector3.INF, src_id := -1000) -> bool:   # Step 6f-3: + src_id (a LAN joiner's claim: -2000 - net id; else this machine's player)   # V67 GEARDMG: + the hit point (wheel/tread zones)
	col = load("res://fps/v66/elephantaa/seat.gd").host_of(col)   # J-90 r4 ELEPHANTAA: a round on the AA seat counts on its Elephant (damage zone ROOF)
	if AirDmgV66.on() and AirDmgV66.is_craft(col):   # V66 CRASH (airdmg_v66): the player's round on a craft (shape_v66: the hit piece, for its zone)
		AirDmgV66.damage(game, col as Node, raw, "small", {"team": "unsc", "id": src_id, "label": label}, AirDmgV66.zone_of(col, shape_v66), AirDmgV66.piece_local(col, shape_v66))
		return true
	if not is_vehicle(col):
		return false
	if VehNetV67.claim_round(game, col, raw, label, at_v67):   # V67 VEHNET: the joiner's round goes to the host (VHIT)
		return true
	if damage(game, col as Node, raw, "small", {"team": "unsc", "id": src_id, "label": label}) > 0.0:
		GearV67.hit(game, col, at_v67, raw, "small")   # V67 GEARDMG
	return true


static func gun_raw(key: String) -> float:
	var g: Dictionary = cfg("guns", {})
	if not g.has(key): # V58 REQVAR: the variants' guns (values.guns in data/v58/reqvar.json)
		g = V58.value("reqvar", "guns", {})
	return float(g.get(key, 10.0))


static func shell_spec(actor_id: String) -> Dictionary:
	var rows: Dictionary = (cfg("guns", {}) as Dictionary).get("shell", {})
	return preload("res://fps/v66/splashup/splashup.gd").spec(actor_id, rows.get(actor_id, {"damage": 150.0, "radius": 6.0}), rows)   # J-101 SPLASHUP (splashup_v66, #65): the shell's vehicle damage a little more (off: the row as is)


## director._resolve_hit: a soldier's (or an AI crew's) round met `col`. True = it was a land vehicle (the spark still draws).
static func soldier_round(dir, col: Object, dmg: float, shooter, plasma: bool, shape_v66: int = -1, at_v67 := Vector3.INF) -> bool:   # V67 GEARDMG: + the hit point
	col = load("res://fps/v66/elephantaa/seat.gd").host_of(col)   # J-90 r4 ELEPHANTAA: a round on the AA seat counts on its Elephant (damage zone ROOF)
	if col != null and is_instance_valid(col) and col.has_meta("fortturret_v68"):   # Step 4.2b: a soldier's round on a fortress turret
		load("res://fps/v68/fortturret/fortturret.gd").damage_body(dir.game, col, dmg, "small", {"team": String(shooter.team), "id": int(shooter.id), "label": "Plasma" if plasma else "Rifle fire"})
		return true
	if AirDmgV66.on() and AirDmgV66.is_craft(col):   # V66 CRASH (airdmg_v66): a soldier's round on a craft
		var take66 := AirDmgV66.damage(dir.game, col as Node, dmg, "small", {"team": String(shooter.team), "id": int(shooter.id), "label": "Plasma" if plasma else "Rifle fire"}, AirDmgV66.zone_of(col, shape_v66), AirDmgV66.piece_local(col, shape_v66))
		if take66 > 0.0:
			dir.stats["cr66_hits"] = int(dir.stats.get("cr66_hits", 0)) + 1
		return true
	if not is_vehicle(col):
		return false
	var game = dir.game
	var take := damage(game, col as Node, dmg, "small", {"team": String(shooter.team), "id": int(shooter.id), "label": "Plasma" if plasma else "Rifle fire"})
	if take > 0.0:
		GearV67.hit(game, col, at_v67, dmg, "small")   # V67 GEARDMG
		dir.stats["vd_hits_v58"] = int(dir.stats.get("vd_hits_v58", 0)) + 1
		if game != null and game.get("possession") != null and game.possession.seat == col and String(shooter.team) == "cov":
			dir.stats["veh_hits_v58"] = int(dir.stats.get("veh_hits_v58", 0)) + 1
	return true


# ---- the manager (smoke, fire, thrown bodies) -------------------------------------------------------------------------------------------------------------

var game = null
var thrown: Array = []          ## [{n: Node3D, v: Vector3, t: float, player: bool}]
var thrown_total := 0


static func mgr(g: Node):
	if g == null or not is_instance_valid(g):
		return null
	var m = g.get_node_or_null("VehDmgV58")
	if m == null:
		m = load("res://fps/v58/vehdmg_v58.gd").new()
		m.name = "VehDmgV58"
		m.game = g
		g.add_child(m)
	return m


func _physics_process(dt: float) -> void:
	if game == null or not is_instance_valid(game) or bool(game.get("paused")):
		return
	_step_thrown(dt)
	for v in all_vehicles(game):
		if not v.has_meta("vd_v58"):
			continue
		_fx_tick(v, dt)


## Smoke under smoke_below of the hit points, fire under fire_below; a wreck burns wreck_fire_s then only smoulders.
func _fx_tick(v, dt: float) -> void:
	if game.get("fx") == null:
		return
	var s: Dictionary = st(v)
	s.age = float(s.age) + dt
	var frac: float = float(s.hp) / maxf(1.0, float(s.max))
	var is_wreck: bool = bool(s.wreck)
	var smoking: bool = frac <= float(fx_cfg("smoke_below", 0.5)) or is_wreck
	if not smoking:
		return
	var burning: bool = frac <= load("res://fps/v68/vehsmoke/vehsmoke.gd").fire_below(float(fx_cfg("fire_below", 0.25))) and (not is_wreck or float(s.wreck_age) < float(fx_cfg("wreck_fire_s", 30.0)))   # V68 VEHSMOKE (vehsmoke_v68): fire under 20% (off: 0.25)
	if is_wreck:
		s.wreck_age = float(s.get("wreck_age", 0.0)) + dt
	var every: float = float(fx_cfg("smoke_every_s", 0.14))
	if is_wreck and float(s.wreck_age) > float(fx_cfg("wreck_slow_after_s", 60.0)) and not burning:
		every = float(fx_cfg("wreck_slow_every_s", 0.5))
	s.smoke_t = float(s.smoke_t) - dt
	var half := _half(v)
	var base: Vector3 = _centre(v)
	var nose: Vector3 = -v.global_basis.z
	var eng: Vector3 = base + Vector3.UP * (half * 0.25) + nose * (half * 0.35)
	eng = load("res://fps/v68/vehsmoke/vehsmoke.gd").place(v, half, base, eng, is_wreck)   # V68 VEHSMOKE (vehsmoke_v68): smoke and fire come off the rear deck (off / wreck: eng as it was)
	if float(s.smoke_t) <= 0.0:
		s.smoke_t = every
		var size: float = float(fx_cfg("smoke_size_per_half", 0.9)) * half * (1.0 if burning or is_wreck else 0.6)
		var dark: float = 0.18 if (burning or is_wreck) else 0.32
		if not load("res://fps/v68/vehsmoke/vehsmoke.gd").ground(game, v, (2 if burning else 3) if is_wreck else (1 if burning else 0), every, half, base):   # V68 VEHSMOKE (vehsmoke_v68): drawn puffs off the rear deck (off: the V58 stamp)
			game.fx.stamp("smoke", eng, size, 2.6, Color(dark, dark, dark + 0.02, 0.5), Vector3(nose.x * 0.5, 2.4, nose.z * 0.5), 2.2, float(int(s.smoke_n)))
		s.smoke_n = int(s.smoke_n) + 1
	if burning:
		s.fire_t = float(s.fire_t) - dt
		if float(s.fire_t) <= 0.0:
			s.fire_t = float(fx_cfg("fire_every_s", 0.09))
			var k: int = int(s.fire_n)
			var jit := Vector3(sin(float(k) * 2.4), 0.0, cos(float(k) * 1.7)) * (half * 0.18)
			if not load("res://fps/v68/vehsmoke/vehsmoke.gd").fire(game, int(v.get_instance_id()), eng, half, 2 if is_wreck else 1, float(s.fire_t), (v as RigidBody3D).linear_velocity if v is RigidBody3D else Vector3.ZERO):   # V68 VEHSMOKE (vehsmoke_v68): a small drawn fire (off: the V58 stamp)
				game.fx.stamp("pd_muzzle", eng + jit, 1.3, 0.4, Color(1.0, 0.55 + 0.2 * sin(float(k)), 0.15, 0.9), Vector3(0.0, 3.2, 0.0), 0.5, float(k))
			s.fire_n = k + 1


func _step_thrown(dt: float) -> void:
	for i in range(thrown.size() - 1, -1, -1):
		var e: Dictionary = thrown[i]
		var n = e.n
		if n == null or not is_instance_valid(n):
			thrown.remove_at(i)
			continue
		e.t = float(e.t) - dt
		var vel: Vector3 = e.v
		vel.y -= 18.0 * dt
		var p: Vector3 = (n as Node3D).global_position
		if bool(e.player):
			var pl := n as CharacterBody3D
			if bool(pl.get("active")):
				pl.move_and_collide(vel * dt)
			var onfloor: bool = pl.is_on_floor()
			if onfloor and vel.y < 0.0:
				vel.y = 0.0
				vel.x *= exp(-6.0 * dt)
				vel.z *= exp(-6.0 * dt)
		else:
			var space: PhysicsDirectSpaceState3D = (n as Node3D).get_world_3d().direct_space_state
			var np: Vector3 = p + vel * dt
			var wq := PhysicsRayQueryParameters3D.create(p + Vector3(0, 0.7, 0), Vector3(np.x, p.y + 0.7, np.z), 1)
			if not space.intersect_ray(wq).is_empty():
				np.x = p.x
				np.z = p.z
				vel.x = 0.0
				vel.z = 0.0
			var fq := PhysicsRayQueryParameters3D.create(Vector3(np.x, p.y + 1.2, np.z), Vector3(np.x, p.y - 4.0, np.z), 1)
			var fh: Dictionary = space.intersect_ray(fq)
			if not fh.is_empty() and np.y <= float(fh.position.y) + 0.03 and vel.y <= 0.0:
				np.y = float(fh.position.y) + 0.02
				vel.y = 0.0
				vel.x *= exp(-5.0 * dt)
				vel.z *= exp(-5.0 * dt)
			(n as Node3D).global_position = np
		e.v = vel
		if float(e.t) <= 0.0 or (Vector2(vel.x, vel.z).length() < 0.3 and absf(vel.y) < 0.1 and float(e.t) < float(boom_cfg("throw_s", 1.1)) - 0.25):
			thrown.remove_at(i)


func _throw(n: Node3D, vel: Vector3, is_player := false) -> void:
	thrown.append({"n": n, "v": vel, "t": float(boom_cfg("throw_s", 1.1)), "player": is_player})
	thrown_total += 1


# ---- the explosion ---------------------------------------------------------------------------------------------------------------------------------------------

## The vehicle's hit points are gone. Idempotent.
static func explode(game, v, src: Dictionary) -> void:
	var s: Dictionary = st(v)
	if bool(s.exploded):
		return
	s.exploded = true
	s.hp = 0.0
	s.wreck = true
	s.wreck_age = 0.0
	v.vd_wreck = true            # rover/controller.gd: can_exit() refuses, tick() stops; set first so a chain reaction cannot come back to this one
	var r: Dictionary = row(v)
	var ex: Dictionary = r.get("explosion", {"radius": 6.0, "damage": 100.0})
	var at: Vector3 = _centre(v as Node3D)
	var R := float(ex.get("radius", 6.0))
	var D := float(ex.get("damage", 100.0))
	s.boom_at = at
	var m = mgr(game)
	game.set_meta("vd_explosions", int(game.get_meta("vd_explosions", 0)) + 1)
	game.set_meta("foefire_knockouts", int(game.get_meta("foefire_knockouts", 0)) + 1)     # FOEFIRE's sensor
	if not control_no_explosion:
		_visual(game, v as Node3D, at, R)
	# 1. the crew gets out of its seats (they are then on the floor beside the wreck, inside the blast like anyone)
	var crew_dead: Array = []
	var cm = _crew_mgr(game)
	var player_gone := false
	var door_v59: bool = SeatDoor.on() and not control_no_crew_death   # V59 SEATDOOR
	if door_v59:   # V59 SEATDOOR (the wreck route, TWO_WAYS 2.5): every body, player and crew, out through the door's eject_all (never refused); then the fates, as before
		var c_v59 = cm._crew_of(v) if cm != null else null   # V59 SEATDOOR
		var fate_v59 := String(r.get("crew", "thrown"))   # V59 SEATDOOR
		var player_in_v59: bool = game.get("possession") != null and game.possession.seat == v and game.possession.mode == "ROVER"   # V59 SEATDOOR
		for e_v59 in SeatDoor.eject_all(game, v, "blast"):   # V59 SEATDOOR
			var sd_v59 = e_v59.body   # V59 SEATDOOR
			if bool(e_v59.player) or sd_v59 == null or not is_instance_valid(sd_v59) or not sd_v59.alive:   # V59 SEATDOOR
				continue   # V59 SEATDOOR
			if fate_v59 == "killed":   # V59 SEATDOOR
				crew_dead.append(sd_v59)   # V59 SEATDOOR
			elif m != null and not control_no_explosion:   # V59 SEATDOOR
				sd_v59.set_meta("vd_crew_thrown", true)   # V59 SEATDOOR
		if c_v59 != null:   # V59 SEATDOOR
			c_v59.wreck = true   # V59 SEATDOOR
			cm.stats.wrecked = int(cm.stats.wrecked) + 1   # V59 SEATDOOR
			cm.d.emit(-1, "control", {"event": "crew_wreck", "vehicle": c_v59.vid})   # V59 SEATDOOR
		if player_in_v59:   # V59 SEATDOOR: the player who sat in it dies like on foot (medical recovery), as before
			preload("res://fps/combat/damage.gd").player_hit(game, 0.0, "Vehicle destroyed · medical recovery · returned to hangar", "kill", "blast")   # V59 SEATDOOR; Step 6f-2: health 0 + _player_down
			player_gone = true   # V59 SEATDOOR
	elif cm != null and not control_no_crew_death:   # V59 SEATDOOR: was `if`
		var c = cm._crew_of(v)
		if c != null:
			var fate := String(r.get("crew", "thrown"))
			for role in (c.seats as Dictionary).keys():
				var sd: Node = (c.seats as Dictionary)[role]
				cm._unseat(c, String(role), "blast")
				if sd != null and is_instance_valid(sd) and sd.alive and not control_no_crew_death:
					if fate == "killed":
						crew_dead.append(sd)
					elif m != null and not control_no_explosion:
						sd.set_meta("vd_crew_thrown", true)
			c.wreck = true
			cm.stats.wrecked = int(cm.stats.wrecked) + 1
			cm._release_vehicle(c, false)
			cm.crews.erase(c)
			cm.d.emit(-1, "control", {"event": "crew_wreck", "vehicle": c.vid})
	# 2. the player in the seat dies like on foot (medical recovery)
	if not door_v59 and game.get("possession") != null and game.possession.seat == v and game.possession.mode == "ROVER":   # V59 SEATDOOR: + not door_v59 (player_gone is declared above)
		preload("res://fps/combat/damage.gd").player_hit(game, 0.0, "Vehicle destroyed · medical recovery · returned to hangar", "kill", "blast")   # Step 6f-2: health 0 + _player_down
		player_gone = true
	v.occupied = false
	# 3. the blast: bodies inside the radius are hurt and thrown, other vehicles take it too
	if not control_no_explosion:
		_blast(game, m, v, at, R, D, src, player_gone)
	for sd in crew_dead:
		if is_instance_valid(sd) and sd.alive:
			sd.take_damage(10000.0, "torso", at, int(src.get("id", -1)), "vehicle_blast")
	# 4. the wreck
	_make_wreck(game, v as Node3D)
	if load("res://fps/v66/crash/loader.gd").flag("wreck_v66"):   # V66 CRASH (Costa 27 Nov): a ground-vehicle wreck fades away after its time, like a craft's
		load("res://fps/v66/crash/mgr.gd").get_for(game, v).vehicle_wreck(v)
	if game.get("possession") != null and not player_gone and game.possession.mode == "ON_FOOT":
		game.possession.message = "%s destroyed" % String(v.get("display_name"))


static func _visual(game, v, at: Vector3, R: float) -> void:
	var arms: Node = null
	if game.is_inside_tree():
		for n in game.get_tree().get_nodes_in_group("arms_v58"):
			if is_instance_valid(n) and n.get("game") == game:
				arms = n
				break
	if arms != null:
		var fd: Dictionary = (V58.value("arms", "grenades", {}) as Dictionary).get("frag", {})
		arms._boom(at, Color(String(fd.get("colour", "ffc078"))), maxf(4.0, R * 0.9), "frag")
		if fd.has("sound"):
			arms._boom_sound(String(fd["sound"]), at)
	if game.get("fx") != null:
		game.fx.impact(at, Vector3.UP, false, false)
		var n: int = int(boom_cfg("smoke_puffs", 14))
		for i in n:
			var a := float(i) * 2.399963
			var out := Vector3(cos(a), 0.0, sin(a))
			game.fx.stamp("smoke", at + out * (R * 0.15), R * 0.55, 2.6 + 0.04 * float(i), Color(0.16, 0.16, 0.18, 0.55), out * (R * 0.35) + Vector3.UP * (2.0 + 0.3 * float(i % 4)), 2.0, a)
		game.fx.flash_light(at + Vector3.UP, Color("ffb866"), R * 4.0, 5.0, 0.35)


## Bodies inside R: damage falling off to nothing at the edge, thrown away from the centre. Other vehicles: the blast class.
static func _blast(game, m, v, at: Vector3, R: float, D: float, src: Dictionary, skip_player: bool) -> void:
	var s: Dictionary = st(v)
	var shooter_id := int(src.get("id", -1))
	var throw_mps := float(boom_cfg("throw_mps", 11.0))
	var up_mps := float(boom_cfg("throw_up_mps", 5.5))
	var hurt := 0
	var tossed := 0
	var bodies := 0
	var tq_soldiers := Time.get_ticks_usec()
	if game.get("soldiers") != null:
		for sd in game.soldiers.soldiers:
			if not is_instance_valid(sd):
				continue
			var cp: Vector3 = sd.chest_pos() if sd.alive else (sd as Node3D).global_position + Vector3(0, 0.5, 0)
			var d := cp.distance_to(at)
			if d > R:
				continue
			if load("res://fps/v58/crew_v58.gd").riding(sd):
				continue
			bodies += 1
			var fall: float = (1.0 - d / R) * preload("res://fps/v68/blastwall/blastwall.gd").frac(game, at, cp, [v])   # V68 BLASTWALL (blastwall_v68): a wall between: blocked_frac, no throw (off: x1.0)
			if fall <= 0.0:
				continue
			if sd.alive:
				sd.take_damage(D * fall, "torso", at, shooter_id, "vehicle_blast")
				hurt += 1
			if m != null and (sd as Node3D).is_inside_tree():
				var flat := Vector3(cp.x - at.x, 0.0, cp.z - at.z)
				flat = flat.normalized() if flat.length() > 0.05 else Vector3(cos(float(sd.id)), 0.0, sin(float(sd.id)))
				var extra := float(boom_cfg("crew_thrown_extra_up_mps", 2.0)) if sd.has_meta("vd_crew_thrown") else 0.0
				m._throw(sd, flat * (throw_mps * fall + 2.0) + Vector3.UP * (up_mps * fall + 1.5 + extra))
				tossed += 1
	if OS.get_environment("REACH_CRASHPROF") == "on": print("CRASHPROF blast step soldiers %.1f ms" % ((Time.get_ticks_usec() - tq_soldiers) / 1000.0))
	var pl = game.get("player")
	if not skip_player and pl != null and game.get("possession") != null and game.possession.mode == "ON_FOOT" and game.vitals.health > 0.0:
		var pc: Vector3 = (pl as Node3D).global_position + Vector3(0, 1.0, 0)
		var dp := pc.distance_to(at)
		var bwp: float = preload("res://fps/v68/blastwall/blastwall.gd").frac(game, at, pc, [v]) if dp <= R else 0.0   # V68 BLASTWALL (blastwall_v68): a wall between: blocked_frac, no throw (off: 1.0)
		if dp <= R and bwp > 0.0:
			var fallp: float = (1.0 - dp / R) * bwp
			bodies += 1
			var flatp := Vector3(pc.x - at.x, 0.0, pc.z - at.z)
			flatp = flatp.normalized() if flatp.length() > 0.05 else Vector3.BACK
			if m != null:
				m._throw(pl as Node3D, flatp * (throw_mps * fallp + 1.0) + Vector3.UP * (up_mps * fallp + 1.0), true)
				tossed += 1
			preload("res://fps/v68/blastwall/blastwall.gd").player(game, D * fallp, "Vehicle explosion", at)   # V68 BLASTWALL (blastwall_v68): shield first
			hurt += 1
	if not skip_player:
		hurt += preload("res://fps/combat/damage.gd").splash(game, at, R, func(dj: float, cj: Vector3) -> float: return D * (1.0 - dj / R) * float(preload("res://fps/v68/blastwall/blastwall.gd").frac(game, at, cj, [v])), shooter_id, "", false)   # Step 6f-6 (RG5-6): LAN joiners' bodies too (no throw: his own game moves him)
	# the other vehicles in the radius take the blast (a chain); a player sitting in one of them is hurt through its hull
	var tq_splash := Time.get_ticks_usec()
	splash(game, at, R, D, "blast", {"team": "", "id": shooter_id, "label": "Vehicle explosion"}, null, 0.0, v)
	if OS.get_environment("REACH_CRASHPROF") == "on": print("CRASHPROF blast step splash %.1f ms" % ((Time.get_ticks_usec() - tq_splash) / 1000.0))
	s.boom_bodies = bodies
	s.boom_hurt = hurt
	s.boom_thrown = tossed


# ---- the wreck -------------------------------------------------------------------------------------------------------------------------------------------------

static func _make_wreck(game, v) -> void:
	var s: Dictionary = st(v)
	var saved: Dictionary = {"drivable": v.get("drivable"), "board_anchor": v.get("board_anchor"), "exit_candidates": (v.get("exit_candidates") as Array).duplicate() if v.get("exit_candidates") != null else [],
		"seats": (v.get("seats") as Array).duplicate() if v.get("seats") != null else null, "inspection_frozen": v.get("inspection_frozen"), "pos": v.global_position,
		"model_rot": (v.get("model") as Node3D).rotation if v.get("model") != null else Vector3.ZERO, "mats": []}
	s.saved = saved
	v.set("crew_v58", null)
	v.set("occupied", false)
	v.set("coast_v58", false)
	v.set("drivable", false)
	v.set("board_anchor", Vector3(0, -500, 0))
	v.set("exit_candidates", [])
	if v.get("seats") != null:
		v.set("seats", [])
	v.set("inspection_frozen", true)
	v.set("engine_force", 0.0)
	v.set("brake", 180.0)
	if v.linear_velocity != Vector3.ZERO:
		v.set("linear_velocity", Vector3.ZERO)
	if v.has_method("pause_voices"):
		v.pause_voices(true)
	load("res://fps/v58/seat_v58.gd").figure_tick(v)      # the seated figure goes (the tick that would hide it no longer runs)
	_darken(v, saved)
	var mdl = v.get("model")
	if mdl != null:
		var roll := deg_to_rad(float(row(v).get("wreck_roll_deg", 6.0))) * (1.0 if (hash(String(v.name)) % 2) == 0 else -1.0)
		(mdl as Node3D).rotation.z = roll
	# a hover vehicle hangs where it was: let it down onto the deck
	if String(v.get("vtype") if v.get("vtype") != null else "") == "hover":
		var space: PhysicsDirectSpaceState3D = v.get_world_3d().direct_space_state
		var q := PhysicsRayQueryParameters3D.create(v.global_position + Vector3.UP * 0.5, v.global_position + Vector3.DOWN * 6.0, 1, [v.get_rid()])
		var h: Dictionary = space.intersect_ray(q)
		if not h.is_empty():
			var gap: float = float(v.global_position.y) - float(h.position.y)
			var ride: float = float(v.get("ground_off")) if v.get("ground_off") != null else 0.0
			var target: float = float(h.position.y) + ride * float(boom_cfg("sink_frac", 0.5)) + 0.02
			if gap > target - float(h.position.y):
				v.global_position.y = target
				v.reset_physics_interpolation()
	if game.get("fx") != null:
		pass


## The approved model's own materials, each copied and its colour scaled down (the shader key is the same, so no shader is built); the first time only.
static func _darken(v, saved: Dictionary) -> void:
	var k := float(boom_cfg("wreck_darken", 0.12))
	var cache := {}
	var mats: Array = saved.mats
	for mi in v.find_children("*", "MeshInstance3D", true, false):
		var m := mi as MeshInstance3D
		if m.mesh == null or not m.visible:
			continue
		for i in m.mesh.get_surface_count():
			var prev: Material = m.get_surface_override_material(i)
			var src_mat: Material = prev if prev != null else m.mesh.surface_get_material(i)
			if src_mat == null:
				continue
			var key: int = src_mat.get_instance_id()
			var dup: Material = cache.get(key)
			if dup == null:
				dup = src_mat.duplicate() as Material
				if dup is BaseMaterial3D:
					var b := dup as BaseMaterial3D
					b.albedo_color = Color(b.albedo_color.r * k, b.albedo_color.g * k, b.albedo_color.b * k, b.albedo_color.a)
					if b.emission_enabled:
						b.emission_energy_multiplier = b.emission_energy_multiplier * k
				cache[key] = dup
			m.set_surface_override_material(i, dup)
			mats.append([m, i, prev])


## Back to a working vehicle (a scenario reset; F5 recovery of a damaged one). Wrecks come back whole.
static func repair(game, v) -> void:
	if v != null and is_instance_valid(v) and v.has_meta("cr66_vhid"):   # V66 CRASH: a faded wreck comes back with its repair
		var lay66: Array = v.get_meta("cr66_vhid")
		v.collision_layer = int(lay66[0])
		v.collision_mask = int(lay66[1])
		v.visible = true
		v.remove_meta("cr66_vhid")
	GearV67.clear(v)   # V67 GEARDMG: the wheels and treads come back with the repair
	if v == null or not is_instance_valid(v) or not v.has_meta("vd_v58"):
		return
	var s: Dictionary = st(v)
	if bool(s.wreck):
		var saved: Dictionary = s.saved
		for e in saved.get("mats", []):
			if is_instance_valid(e[0]):
				(e[0] as MeshInstance3D).set_surface_override_material(int(e[1]), e[2])
		if not saved.is_empty():
			v.set("drivable", saved.drivable)
			v.set("board_anchor", saved.board_anchor)
			v.set("exit_candidates", saved.exit_candidates)
			if saved.seats != null:
				v.set("seats", saved.seats)
			v.set("inspection_frozen", saved.inspection_frozen)
			if v.get("model") != null:
				(v.get("model") as Node3D).rotation = saved.model_rot
		v.set("vd_wreck", false)
		if v.has_method("pause_voices"):
			v.pause_voices(false)
	var hp0 := max_hp(v)
	s.hp = hp0
	s.max = hp0
	s.wreck = false
	s.exploded = false
	s.saved = {}
	s.taken = 0.0
	s.hits = 0
	s.wreck_age = 0.0
	v.set_meta("foefire_hull", hp0)
	v.set_meta("foefire_taken", 0.0)


static func repair_all(game) -> void:
	for v in all_vehicles(game):
		repair(game, v)
