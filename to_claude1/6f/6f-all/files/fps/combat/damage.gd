## Step 6f (rebuild S4): THE DAMAGE CALL. Every hit point, shield point or hull point the 3D game takes goes through here.
## Fiction: a video game ("damage" is hit points in a simulation). Plan: RB-G5_REPORT.md section 5 (8 commits, 6f-1 .. 6f-8).
##
##   Damage.apply(game, target, raw, kind, src, opts) -> float     one target (a soldier today; players, vehicles, craft, turrets, buildings: 6f-2 .. 6f-5)
##   Damage.splash(...)                                             one burst (6f-6)
##
##   kind: "bullet" | "plasma" | "heavy" | "blast" | "missile" | "beam" | "ram" | "collision" | "crush" | "fall" | "burn"
##   src:  {"team": String, "id": int (shooter id: soldier id, -1000 this machine's player, -2000 - net id a LAN joiner), "weapon": String,
##          "label": String, "origin": Vector3 (where the hit came from), "shot_id": int}
##   opts: {"zone": String (soldier part: head/torso/arm/leg; craft zone), "at_world": Vector3, "from_host_net": bool, ...}
##
## Solo and LAN host: applied here, by the target's own adapter, with the inner arithmetic unchanged statement for statement (the goldens
## hit_table, damage_table and soldier_trace must not move by one milli-hp). LAN joiner: no local hit point changes (the host decides).
##
## Adapters this file owns (only they may write hp / shield): Soldier._apply_damage_6f (fps/merge02/soldier.gd); the player's Vitals.damage
## (on foot, fps/systems/vitals.gd) and FoeFire.hurt_seated / _player_down (seated, fps/v58/foefire_v58.gd); VehDmg._apply_vehicle_6f (land vehicles,
## + GearV67 wheel zones and CrewV58 wear inside it); AirDmg._damage (craft, + Engines); FortTurret.damage_body / take (fortress turrets); StrikeNode._apply_uplink_6f (the Orbital Uplink).
## Rule (6f-8, tools/rules/one_damage.py): no `.take_damage(` / `.hp -=` / `.shield -=` outside this file and its adapters.
class_name Damage
extends RefCounted

const NetL := preload("res://fps/v67/net/loader.gd")


## One target. Returns what the target took (hit points + shield) on solo / host; 0.0 when nothing was applied here.
static func apply(game, target, raw: float, kind: String, src: Dictionary, opts: Dictionary = {}) -> float:
	if String(opts.get("pool", "")) == "craft":   # 6f-4: AirDmg.damage's door: the craft adapter (AirDmg._damage: the SurvNet claim first, then the hull)
		return float(load("res://fps/v66/crash/airdmg.gd")._damage(game, target, raw, kind, src, String(opts.get("zone", "")), opts.get("at_local", Vector3.INF)))
	if String(opts.get("pool", "")) == "uplink":   # 6f-5: StrikeNode.uplink_damage's door; a LAN joiner's copy takes nothing (the host's word: SURV UPLINK)
		if joiner():
			return 0.0
		var u0 := float(target.uplink_hp)
		target._apply_uplink_6f(raw, String(src.get("label", "")))
		return u0 - float(target.uplink_hp)
	if String(opts.get("pool", "")) == "vehicle":   # 6f-3: VehDmg.damage's door (a fortress turret, a craft or a land vehicle; never a soldier or the player)
		return _vehicle(game, target, raw, kind, src, opts)
	if target == null or not is_instance_valid(target):
		return 0.0
	if target.has_method("_apply_damage_6f"):     # an NPC soldier (fps/merge02/soldier.gd), or a LAN proxy of one
		return _soldier(game, target, raw, kind, src, opts)
	if game != null and target == game.get("vitals"):   # this machine's player (6f-2): the target is game.vitals
		return _player(game, target, raw, kind, src, opts)
	return _vehicle(game, target, raw, kind, src, opts)


## The soldier adapter. The order and the arguments are those of the old Soldier.take_damage call, so the inner float math is unchanged.
static func _soldier(_game, s, raw: float, kind: String, src: Dictionary, opts: Dictionary) -> float:
	var part := String(opts.get("zone", "torso"))
	var from_pos: Vector3 = src.get("origin", (s as Node3D).global_position)
	if bool(s.get("net_proxy")) and joiner():   # 6f-7: a LAN joiner's hit on a proxy: the claim (client_world.emit) carries this hit's own origin, gun and kind
		door = {"origin": from_pos, "gun": String(src.get("weapon", "")), "kind": kind, "raw": raw}
		var got := float(s._apply_damage_6f(raw, part, from_pos, int(src.get("id", -1)), String(src.get("weapon", "")), int(src.get("shot_id", -1))))
		door = {}
		return got
	return float(s._apply_damage_6f(raw, part, from_pos, int(src.get("id", -1)), String(src.get("weapon", "")), int(src.get("shot_id", -1))))


## 6f-7: the hit being applied to a LAN joiner's proxy right now ({} otherwise): read by client_world.emit for the claim.
static var door := {}


## A soldier who fell off the world (FloorWalk.fall_kill): dead at once, no hit (no multiplier, no hit event), killer -1 (the world).
static func fall_kill(s) -> void:
	s.hp = 0.0
	s.die(-1)


## Old callers' door: Soldier.take_damage(amount, part, from_pos, shooter_id, gun, shot_id) as one Damage.apply.
static func soldier_hit(s, amount: float, part: String, from_pos: Vector3, shooter_id: int, gun: String = "", shot_id: int = -1, kind := "bullet") -> float:
	var game = null
	var d = s.get("director")
	if d != null and is_instance_valid(d):
		game = d.get("game")
	return apply(game, s, amount, kind, {"id": shooter_id, "weapon": gun, "origin": from_pos, "shot_id": shot_id}, {"zone": part})


## Is this machine a LAN joiner (its proxies' hit points change only from the host)?
static func joiner() -> bool:
	return NetL.is_client()


## ---- the player (6f-2) ----------------------------------------------------------------------------------------------------------------------
## Damage.apply(game, game.vitals, amount, kind, {"label": reason}, {"player": mode}). The player's shield is NOT taken here: the callers that
## had one keep their own (FeelBus via director / BlastWall.player / BeetleFix.shield), so each path's numbers stay as they were.
##   mode "foot"   (default) Vitals.damage: refused while seated, paused or dead (the old vitals.damage call)
##   mode "seated" FoeFire.hurt_seated: the open-seat rule (armour, then health; works while seated)
##   mode "any"    foot when on foot, else seated (6f-2 RG5-7: the host's word on a LAN joiner's hit points lands whether he walks or sits)
##   mode "kill"   health 0 and FoeFire._player_down(label) (a wrecked seat, a crushed craft): the old two statements
## Returns the health the player lost here; player_ok tells whether the hit was taken (Vitals.damage's old bool answer).
static var player_ok := false


static func _player(game, vt, raw: float, _kind: String, src: Dictionary, opts: Dictionary) -> float:
	var label := String(src.get("label", "Hit"))
	var mode := String(opts.get("player", "foot"))
	if mode == "any":
		var pm = game.get("possession")
		mode = "foot" if pm == null or String(pm.mode) == "ON_FOOT" else "seated"
	var h0 := float(vt.health)
	match mode:
		"seated":
			load("res://fps/v58/foefire_v58.gd").hurt_seated(game, raw, label)
			player_ok = float(vt.health) < h0
		"kill":
			vt.health = 0.0
			load("res://fps/v58/foefire_v58.gd")._player_down(game, label)
			player_ok = true
		_:
			player_ok = bool(vt.damage(raw, label))
	return h0 - float(vt.health)


## The player door with the old bool answer (Vitals.damage's): true when the hit was taken.
static func player_hit(game, amount: float, label: String, mode := "foot", kind := "bullet") -> bool:
	if game == null or game.get("vitals") == null:
		player_ok = false
		return false
	apply(game, game.vitals, amount, kind, {"label": label}, {"player": mode})
	return player_ok


## ---- vehicles (6f-3) ------------------------------------------------------------------------------------------------------------------------
## A fortress turret, a craft (AirDmg) or a land vehicle, in the order VehDmg.damage always tested them. The land vehicle's own arithmetic is
## VehDmg._apply_vehicle_6f (unchanged). A LAN joiner never wears a listed vehicle's hull itself (VehNet.drop_damage), as before.
static func _vehicle(game, v, raw: float, cls: String, src: Dictionary, _opts: Dictionary) -> float:
	if v != null and v is Object and is_instance_valid(v) and (v as Object).has_meta("fortturret_v68"):
		return load("res://fps/v68/fortturret/fortturret.gd").damage_body(game, v, raw, cls, src)   # Step 4.2b: a fortress turret's hit points
	var Air = load("res://fps/v66/crash/airdmg.gd")
	if Air.on() and Air.is_craft(v):   # V66 CRASH (airdmg_v66)
		return Air.damage(game, v, raw, cls, src)
	if load("res://fps/v67/vehnet/vehnet.gd").drop_damage(v):   # V67 VEHNET
		return 0.0
	return load("res://fps/v58/vehdmg_v58.gd")._apply_vehicle_6f(game, v, raw, cls, src)


## ---- LAN ids ---------------------------------------------------------------------------------------------------------------------------------
## The shooter id of a LAN joiner's claim on the host: -2000 - his net id (director.target_by_id resolves it to his body's proxy). 0 peer = unknown: -2000.
static func joiner_id(peer: int) -> int:
	var w = load("res://fps/v67/net/boot.gd").world
	var r = w.remotes.get(peer) if w != null and is_instance_valid(w) else null
	return -2000 - (int(r.net_id) if r != null else 0)


## ---- bursts (6f-6) --------------------------------------------------------------------------------------------------------------------------
## The LAN joiners' half of a burst. Each burst site keeps its own soldier loop and its own player branch (their numbers are the goldens'); on a
## LAN host this one call then hurts every joiner whose BODY is inside R: the host's proxy of it (NetProxiesV67), through world.on_proxy_hit
## (the joiner's hit points, sent in his player record: the same path an NPC round on him takes). A seated or riding joiner is skipped, as the
## host's own player is (his vehicle takes the burst through VehDmg.splash). Before 6f-6 no burst reached a joiner at all (RG5-6).
##   fall: Callable(dist_m, chest) -> raw damage there (the site's own player formula; chest = his proxy's chest point)
##   skip_team: "" (friendly fire on) or a team whose joiners the burst spares (Strike "noff")
##   wall: true = BlastWall.frac between the burst and his chest, as the site's player branch does
## Returns how many joiners were hurt. Solo, joiner, no world: 0 (nothing to do).
static var splash_joiner_hits := 0


static func splash(game, at: Vector3, R: float, fall: Callable, shooter_id: int, skip_team := "", wall := true, chest_up := 1.0) -> int:
	if not NetL.is_host():
		return 0
	var w = load("res://fps/v67/net/boot.gd").world
	if w == null or not is_instance_valid(w) or w.get("proxy_dir") == null or not is_instance_valid(w.proxy_dir):
		return 0
	var vn = load("res://fps/v67/vehnet/vehnet.gd").node
	var n := 0
	for pid in w.remotes.keys():
		var r: Dictionary = w.remotes[pid]
		if float(r.get("hp", 100.0)) <= 0.0:
			continue
		if is_instance_valid(vn) and _peer_seated(vn, int(pid)):
			continue
		var px = w.proxy_dir.by_id.get(int(r.net_id))
		if px == null or not is_instance_valid(px) or not (px as Node3D).is_inside_tree():
			continue
		if skip_team != "" and String(px.get("team")) == skip_team:
			continue
		var chest: Vector3 = (px as Node3D).global_position + Vector3(0.0, chest_up, 0.0)
		var dd := chest.distance_to(at)
		if dd > R:
			continue
		var f := 1.0
		if wall:
			f = float(preload("res://fps/v68/blastwall/blastwall.gd").frac(game, at, chest))
		var dmg := float(fall.call(dd, chest)) * f
		if dmg <= 0.0:
			continue
		w.on_proxy_hit(int(r.net_id), dmg, shooter_id)
		n += 1
		splash_joiner_hits += 1
	return n


static func _peer_seated(vn, pid: int) -> bool:
	for i in vn.seats.keys():
		if int(vn.seats[i].peer) == pid:
			return true
	for k in vn.riders.keys():
		if int(vn.riders[k].peer) == pid:
			return true
	return false


## ---- the LAN joiner's claim (6f-7) -------------------------------------------------------------------------------------------------------------
## What the host accepts from a joiner's HIT claim (net/world._hit_check), by the claim's gun. Before 6f-7 every claim was checked as a rifle round
## fired from the joiner's body (150 dmg, 400 m), so a grenade (burst point away from the body, frag 140 + stuck bonus), a ram (100000: a kill)
## and any hit after the rifle's last shot (stale origin) were refused.
##   kind "round": from the body; dmg <= hit_dmg_max; range <= hit_range_m (the old check)
##   kind "burst": from a burst point within reach_m of the body and radius_m + 1 of the target; dmg <= the grenade's damage + stuck bonus
##   kind "ram":   the joiner drives a listed vehicle whose host copy is within ram_m of the target and moving at >= RamKill hit_mps
static func claim_row(gun: String) -> Dictionary:
	if gun.begins_with("grenade_"):
		var g: Dictionary = (load("res://fps/v58/loader.gd").value("arms", "grenades", {}) as Dictionary).get(gun.trim_prefix("grenade_"), {})
		return {"kind": "burst", "dmg_max": float(g.get("damage", 140.0)) + float(g.get("stuck_bonus", 0.0)), "radius_m": float(g.get("radius_m", 7.0)), "reach_m": 60.0}
	if gun == "ram":
		return {"kind": "ram", "dmg_max": 100000.0, "ram_m": 8.0, "min_mps": float(load("res://fps/v66/c1/ramkill.gd").cfg().get("hit_mps", 2.0))}
	return {"kind": "round", "dmg_max": float(NetL.value("hit_dmg_max", 150.0)), "range_m": float(NetL.value("hit_range_m", 400.0))}


## Step 6f-7b (RG5-9): the host's caps on a joiner's vehicle-gun claims, from the gun of the vehicle he sits in. A seat whose vehicle has a lockdown gun
## (CobraLock: the SP42 Cobra's siege railgun, 450 hit points, 1,500 m) lifts the reach to that gun's range + 150 m and the raw cap to its damage; any
## other seat (or none) keeps the old caps (reach_d, raw_d). Before 6f-7b a joiner's railgun round was clipped to 200 on a craft and refused past 600 m.
static func seat_caps(peer: int, reach_d: float, raw_d: float) -> Dictionary:
	var out := {"reach_m": reach_d, "raw_max": raw_d}
	var vn = load("res://fps/v67/vehnet/vehnet.gd").node
	if not is_instance_valid(vn):
		return out
	var CL = load("res://fps/v66/cobralock/loader.gd")
	for i in vn.seats.keys():
		if int(vn.seats[i].peer) != peer or int(i) >= vn.list.size() or not is_instance_valid(vn.list[i]):
			continue
		var aid = vn.list[i].get("actor_id")
		if aid == null or not CL.on():
			continue
		var lock: Dictionary = (CL.vehicle(String(aid)) as Dictionary).get("lock", {})
		if not lock.is_empty():
			out.reach_m = maxf(reach_d, float(lock.get("range", 0.0)) + 150.0)
			out.raw_max = maxf(raw_d, float(lock.get("damage", 0.0)))
	return out
