## V68 AMALAIR (amalair_v68; cloud thread for Costa, 7-8 Dec 2026). Ruling 4 Dec: "Amalgam units, infantry included, shoot at aircraft in range."
## The one reader of data/v68/amalair.json. Env REACH_AMALAIR_V68=on|off wins over the file. OFF = the tree before exactly (every hook returns its
## input at once). Fiction: a video game.
##
## Causes found (code read of the V68 fold tree x_v68fold2_2026-12-07, 7 Dec; numbers from data/merge02/soldiers.json):
##   A  The player in a craft or turret seat is nobody's target in the build Costa plays: aggro_air_v66 (J-96) makes him a target, but its flag is
##      OFF in data/v66/aggro.json and V67S4h's PLAY.bat does not set REACH_AGGRO_AIR_V66 (it sets AGGRO and AGGRO_SQUAD only). PlayerProxy.alive is
##      false while he flies, so no soldier ever perceives, picks or shoots him.
##   B  Even with A on, a soldier sees 90 m at most (ai.sight.max_m) and only inside a flat view cone (70 deg past 30 m) round his walking heading,
##      so a craft overhead or off to the side is never seen unless it hits him first (aggro_v66, 400 m).
##   C  The aim lead is flat (vel.x, vel.z only) and the player proxy's velocity is the parked body's (the CharacterBody does not move while seated:
##      ~zero), so a bolt is aimed where the craft was. A craft at 20-80 m/s is never hit by a 50-95 m/s plasma bolt.
##   D  Only soldiers, LAN joiners' bodies and the player are in director.enemies_of: an NPC-flown MAD craft (a Marine pilot, a crew manager's craft)
##      is never a target.
##   E  A soldier with an out-of-range target runs toward its belief (brain._decide "advance"/"regain"): with a craft as target he would chase it
##      across the map and leave his squad's march (S4h's squads-reach-the-base fix).
## Fix (all behind amalair_v68):
##   1  aggro.gd air_on() is true while this switch is on (one path for "the player in a craft is alive", never a second copy).
##   2  Sky sight: an aircraft (the player's seat, or an NPC MAD craft) is seen with no view cone out to the soldier's AIR RANGE, through one or two
##      sight rays that pass the craft's own hull (the same rule as aggro_air_v66 / foefire_v58). Rays come out of d.ray_budget and count in
##      d.stats.los_rays like every other sight check (AIBUDGET reads them).
##   3  Air range = min(gun range_m x air_range_mult, bolt speed x bolt life x reach_frac): a bolt that cannot get there is never fired.
##   4  Aim: full 3D lead (vertical too) from the belief's velocity, at lead_frac of a perfect lead (Costa's 3 Dec turret rule: "turrets track
##      smoothly, no snapping, 0.5x accuracy"), and the gun swings at air_track_dps (smooth, never a snap). The species aim error is unchanged.
##   5  NPC MAD craft join enemies_of("cov") as small proxies (AirProxy below), re-scanned every scan_s from game.aircraft (never per soldier).
##      A craft counts when airdmg's team_of says "unsc" (a Marine crew or the player) and it is visible and not down. The player's own seat is
##      left to the player proxy (one target, never two).
##   6  No chase: a soldier whose target is an aircraft holds and shoots; he never runs toward it (the advance and regain moves are skipped).
##      v2 (10 Dec): also the advancing squad's own hop (brain._open_fight), the squad's enemy centre (squad.gd) and the V59 squad mind's
##      knowledge (mind._know), which all walked the squad after the craft (PC gauge 9 Dec, cloud rerun 10 Dec).
##   7  Pick: an aircraft inside air range scores air_pick_bonus_m as if that much nearer (the base picker only; V63's ladder scorer untouched).
## Views (Rule 10): the first-person world only (the soldiers live there); nothing under sim/ reads it. LAN: the host decides, joiners mirror (a
## joiner's own craft is not a proxy yet: gap row in APPLY.md).
## RED CONTROLS (env REACH_AMALAIR_CONTROL): nosight (sky sight always false), nolead (aim at the belief point, no lead), chase (the no-chase rule
## off). Gauge-only seam: test_team (instance id -> team) stands in for a crew manager; never set in the game.
extends RefCounted

const DATA := "res://data/v68/amalair.json"
const AIR_BASE := 300000              ## proxy ids: AIR_BASE + n (soldiers < 100000 net base; the player -1000)
const AirDmg := preload("res://fps/v66/crash/airdmg.gd")
const FoeFire := preload("res://fps/v58/foefire_v58.gd")
const Aggro := preload("res://fps/v66/aggro/aggro.gd")

static var _d = null
static var _flag = null
static var _ctl = null
static var _proxies: Dictionary = {}  ## craft instance id -> AirProxy (kept for the run: ids stay stable)
static var _by_id: Dictionary = {}    ## proxy id -> AirProxy
static var _live: Array = []          ## this scan's live proxies
static var _scan_t := -INF
static var _next := 0
static var test_team: Dictionary = {} ## GAUGE ONLY: craft instance id -> team (stands in for a crew manager)
static var stats := {"scans": 0, "proxies": 0, "sky_checks": 0, "sky_seen": 0, "sky_out_of_range": 0, "rays": 0, "aims": 0, "held": 0, "picks": 0, "scan_us": 0}


class AirProxy:
	extends RefCounted
	const AirDmgP := preload("res://fps/v66/crash/airdmg.gd")
	const FoeFireP := preload("res://fps/v58/foefire_v58.gd")
	var craft: Node3D
	var game: Node
	var team := "unsc"
	var id := 0
	var is_air := true
	var crouch := 0.0
	var shots_taken := 0
	var alive: bool:
		get:
			return is_instance_valid(craft) and craft.is_inside_tree() and craft.visible and not AirDmgP.down(craft)
	var global_position: Vector3:
		get:
			return craft.global_position if is_instance_valid(craft) else Vector3.ZERO
	var velocity: Vector3:
		get:
			return _vel_of(craft)
	func chest_pos() -> Vector3:
		return FoeFireP.centre(craft as PhysicsBody3D)
	func head_pos() -> Vector3:
		return FoeFireP.top(craft as PhysicsBody3D)
	func eye_pos() -> Vector3:
		return FoeFireP.top(craft as PhysicsBody3D)
	static func _vel_of(c) -> Vector3:
		if not is_instance_valid(c):
			return Vector3.ZERO
		var v = c.get("velocity")
		if v is Vector3:
			return v
		v = c.get("linear_velocity")
		return v if v is Vector3 else Vector3.ZERO


static func data() -> Dictionary:
	if _d == null:
		var d = JSON.parse_string(FileAccess.get_file_as_string(DATA)) if FileAccess.file_exists(DATA) else null
		_d = d if d is Dictionary else {}
	return _d


static func on() -> bool:
	if _flag == null:
		var env := OS.get_environment("REACH_AMALAIR_V68").to_lower()
		_flag = true if env == "on" else false if env == "off" else bool((data().get("flags", {}) as Dictionary).get("amalair_v68", false))
	return bool(_flag)


static func val(k: String, dv: Variant) -> Variant:
	return (data().get("values", {}) as Dictionary).get(k, dv)


static func control() -> String:
	if _ctl == null:
		_ctl = OS.get_environment("REACH_AMALAIR_CONTROL").to_lower()
	return String(_ctl)


## ---- who is an aircraft -------------------------------------------------------------------------------------------------------------------------

## The craft behind a target: an AirProxy's craft, or the player's craft / turret seat (aggro.air_seat; on while this switch is on). null = not air.
static func craft_of(d, e):
	if e == null:
		return null
	if e.get("is_air") != null:
		return e.craft if is_instance_valid(e.craft) else null
	if e.get("is_player") != null and d != null:
		var st = Aggro.air_seat(d.game)
		return st if AirDmg.is_craft(st) else null   # a craft only: a turret seat stays aggro_air_v66's (normal sight)
	return null


static func is_air(d, e) -> bool:
	return on() and craft_of(d, e) != null


## director.PlayerProxy.velocity: the seat's velocity while the player flies (the parked body reads ~zero). null = not air (the old line decides).
static func player_air_vel(game):
	if not on():
		return null
	var v = Aggro.air_seat(game)
	if v == null:
		return null
	return AirProxy._vel_of(v)


## ---- the soldier's gun against air -------------------------------------------------------------------------------------------------------------

## How far this gun reaches up at a craft: the range x air_range_mult, never past where its bolt dies.
static func air_range(gun) -> float:
	var r: float = float(gun.range_m()) * float(val("air_range_mult", 2.5))
	if gun.kind() == "bolt":
		var spd: float = float(gun.def.get("speed_mps", 0.0))
		var life: float = float(gun.def.get("lifetime_s", 2.0))
		if spd > 0.0:
			r = minf(r, spd * life * float(val("reach_frac", 0.9)))
	return r


## brain._fire_control's range gate: the air range for a craft, else the gun's own (unchanged).
static func range_of(b, tgt, base_m: float) -> float:
	if not is_air(b.d, tgt):
		return base_m
	return air_range(b.s.weapon)


## brain._can_see, first line: -1 = not mine (the old code decides); 0 / 1 = not seen / seen.
static func can_see(b, e) -> int:
	if not is_air(b.d, e):
		return -1
	stats.sky_checks += 1
	if control() == "nosight":
		return 0
	var d = b.d
	var eye: Vector3 = b.s.eye_pos()
	var pt: Vector3 = e.chest_pos()
	if eye.distance_to(pt) > air_range(b.s.weapon):
		stats.sky_out_of_range += 1
		return 0
	if d.ray_budget <= 0:
		return 1 if bool(b.beliefs.get(e.id, {}).get("los", false)) else 0
	d.ray_budget -= 2
	var c = craft_of(d, e)
	var sp: PhysicsDirectSpaceState3D = d.get_world_3d().direct_space_state
	for p in [pt, e.head_pos()]:
		d.stats.los_rays += 1
		stats.rays += 1
		var hit: Dictionary = sp.intersect_ray(PhysicsRayQueryParameters3D.create(eye, p, d.MASK_LOS))
		if hit.is_empty() or hit.collider == c:
			stats.sky_seen += 1
			return 1
	return 0


## brain aim: for a craft, the belief point led in 3D at lead_frac (0.5x: Costa's turret rule); else `aim` unchanged.
static func aim(b, aim_in: Vector3, bp: Vector3, vel: Vector3, age: float, tgt) -> Vector3:
	if not is_air(b.d, tgt):
		return aim_in
	stats.aims += 1
	var p: Vector3 = bp + vel * age
	if control() == "nolead":
		return bp
	if b.s.weapon.kind() == "bolt":
		var spd: float = maxf(1.0, float(b.s.weapon.def.get("speed_mps", 50.0)))
		var t: float = p.distance_to(b.s.muzzle_pos()) / spd
		p += vel * t * float(val("lead_frac", 0.5))
	return p


## brain aim: the gun swings at air_track_dps at a craft (smooth, no snap); else the soldier's own rate.
static func track_dps(b, tgt, base_dps: float) -> float:
	if not is_air(b.d, tgt):
		return base_dps
	return float(val("air_track_dps", 90.0))


## brain._decide: true = hold (no advance, no regain run) because the target is a craft.
static func holds(b) -> bool:
	if not on() or control() == "chase" or b.target_id == -1:
		return false
	var t = b.d.target_by_id(b.target_id)
	if t != null and is_air(b.d, t):
		stats.held += 1
		return true
	return false


## v2 (10 Dec): squad.gd enemy centre and the V59 squad mind's shared knowledge (mind._know): true = skip this belief (a craft). The squad's leapfrog walks to enemy_centre when it has no goal of its own,
## and brain._open_fight's advancing hop walks to the target; both took the 9 Dec PC gauge's fixture squad 27.5 m after the craft. Off / chase: false.
static func skip_centre(d, eid: int) -> bool:
	if not on() or control() == "chase":
		return false
	var t = d.target_by_id(eid)
	return t != null and is_air(d, t)


## brain._choose_target (base picker): a craft inside air range scores as if air_pick_bonus_m nearer.
static func pick_bonus(b, eid: int, bel: Dictionary) -> float:
	if not on():
		return 0.0
	var t = b.d.target_by_id(eid)
	if t == null or not is_air(b.d, t):
		return 0.0
	if (bel.pos as Vector3).distance_to(b.s.global_position) > air_range(b.s.weapon):
		return 0.0
	stats.picks += 1
	return float(val("air_pick_bonus_m", 30.0))


## ---- NPC MAD craft as targets ------------------------------------------------------------------------------------------------------------------

static func _team(game, c) -> String:
	var k: int = c.get_instance_id()
	if test_team.has(k):
		return String(test_team[k])
	return AirDmg.team_of(game, c)


## director._enemies_of_build: the live NPC MAD craft for the Amalgam ([] off, or for any other team).
static func enemies(d, team: String) -> Array:
	if not on() or team != "cov" or d == null or d.game == null:
		return []
	var now: float = float(d.clock)
	if now - _scan_t >= float(val("scan_s", 0.5)) or now < _scan_t:
		_scan(d)
		_scan_t = now
	var out: Array = []
	for p in _live:
		if p.alive:
			out.append(p)
	return out


static func _scan(d) -> void:
	var t0 := Time.get_ticks_usec()
	stats.scans += 1
	_live = []
	var game = d.game
	var list = game.get("aircraft")
	if list == null:
		return
	var mine = Aggro.air_seat(game)
	var seat = game.possession.seat if game.get("possession") != null else null
	for c in list:
		if not is_instance_valid(c) or c == mine or c == seat or not AirDmg.is_craft(c):
			continue
		if not (c as Node3D).visible or AirDmg.down(c) or _team(game, c) != "unsc":
			continue
		var k: int = c.get_instance_id()
		var p = _proxies.get(k)
		if p == null:
			p = AirProxy.new()
			p.craft = c
			p.game = game
			p.id = AIR_BASE + _next
			_next += 1
			_proxies[k] = p
			_by_id[p.id] = p
			stats.proxies += 1
		_live.append(p)
	stats.scan_us += Time.get_ticks_usec() - t0


## director.target_by_id for an id at or above AIR_BASE.
static func proxy(tid: int):
	return _by_id.get(tid)


## OLDMODEL put-back / gauge
static func force_v66() -> void:
	_flag = false


static func reset() -> void:
	_flag = null
	_d = null
	_ctl = null
	_proxies.clear()
	_by_id.clear()
	_live = []
	_scan_t = -INF
	_next = 0
	test_team.clear()
	for k in stats.keys():
		stats[k] = 0
