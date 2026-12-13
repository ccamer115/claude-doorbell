## Model: Gemini 4 Carbon High
## Step 6f (S4 Combat & Damage Unification): Single 3D Damage & Splash Door.
## Fiction: a video game ("damage" is hit points in a simulation).
## Slice 1 (Sunday 9 am ET): Path 1 (NPC Soldiers) + Path 2 (Ground Vehicles), keeping hit_table, damage_table & soldier_trace byte-identical.
class_name Damage
extends RefCounted

const NetL := preload("res://fps/v67/net/loader.gd")
const NetBoot := preload("res://fps/v67/net/boot.gd")
const VehDmg := preload("res://fps/v58/vehdmg_v58.gd")
const VehNet := preload("res://fps/v67/vehnet/vehnet.gd")
const AirDmg := preload("res://fps/v66/crash/airdmg.gd")


## Canonical single-target damage entry point.
## src  = {"team": String, "id": int, "peer": int, "weapon": String, "label": String, "origin": Vector3, "shot_id": int}
## opts = {"zone": String, "shape": int, "at_world": Vector3, "at_local": Vector3, "use_cached_shot": bool, "from_host_net": bool}
## Returns hit points + shield dealt on solo/host; returns 0.0 on a LAN joiner after transmitting the claim (no local HP/shield mutation).
static func apply(game, target, raw: float, kind: String, src: Dictionary, opts: Dictionary = {}) -> float:
	if target == null or not is_instance_valid(target) or raw <= 0.0:
		return 0.0
	var is_joiner := NetL.is_client() and not bool(opts.get("from_host_net", false)) and not VehNet.applying
	# ---- Path 1: NPC Soldier (Soldier._apply_damage_6f) ----
	if target.has_method("_apply_damage_6f"):
		var part := String(opts.get("zone", "torso"))
		var sid := int(src.get("id", -1))
		var gun := String(src.get("weapon", src.get("label", "")))
		var from_pos: Vector3 = src.get("origin", (target as Node3D).global_position)
		var shot_id := int(src.get("shot_id", -1))
		if is_joiner or bool(target.get("net_proxy")):
			if is_joiner and sid == -1000 and bool(target.get("alive")) and String(target.get("team")) != "unsc":
				_claim_soldier_hit(game, target, part, raw, gun, from_pos, opts)
			return 0.0
		return float(target._apply_damage_6f(raw, part, from_pos, sid, gun, shot_id))
	# ---- Path 2: Ground Vehicle (plus delegated FortTurret / Aircraft hooks inside VehDmg) ----
	if target is Object and (target as Object).has_meta("fortturret_v68"):
		return load("res://fps/v68/fortturret/fortturret.gd").damage_body(game, target, raw, kind, src)
	if AirDmg.on() and AirDmg.is_craft(target):
		return AirDmg.damage(game, target, raw, kind, src, String(opts.get("zone", "")), opts.get("at_local", Vector3.INF))
	if VehDmg.is_vehicle(target):
		if is_joiner:
			if int(src.get("id", 0)) == -1000:
				var at_v: Vector3 = opts.get("at_world", Vector3.INF)
				VehNet.claim_round(game, target, raw, String(src.get("label", src.get("weapon", "Hit"))), at_v)
			return 0.0
		return VehDmg._apply_vehicle_6f(game, target, raw, kind, src)
	# ---- Paths 3..11 (Player Vitals/Shield, Buildings, Capitals): migrated in Slices 2..6 ----
	return 0.0


## Canonical area-of-effect burst entry point (Slice 5/6 unifies soldier, player, NetProxiesV67 joiners, vehicles, craft & buildings).
static func splash(game, at: Vector3, radius: float, raw: float, kind: String, src: Dictionary, opts: Dictionary = {}) -> Dictionary:
	if radius <= 0.0 or raw <= 0.0 or not at.is_finite():
		return {}
	return VehDmg.splash(game, at, radius, raw, kind, src, opts.get("direct", null), float(opts.get("edge", 0.0)), opts.get("skip", null))


## Joiner -> Host soldier hit claim with explicit per-call ray endpoints (prevents stale client_world._shot rejections).
static func _claim_soldier_hit(game, victim, part: String, raw: float, gun: String, origin: Vector3, opts: Dictionary) -> void:
	var w = NetBoot.world
	if w == null or not is_instance_valid(w):
		return
	var cw = game.get("soldiers") if game != null else null
	var at_end: Vector3 = opts.get("at_world", (victim as Node3D).global_position + Vector3(0.0, 0.9, 0.0))
	var shot := {"origin": origin, "end": at_end, "t": Time.get_ticks_msec()}
	if bool(opts.get("use_cached_shot", false)) and cw != null and cw.get("_shot") is Dictionary and not (cw._shot as Dictionary).is_empty():
		shot = cw._shot
	w.send_hit(int(victim.get("id")), part, raw, gun if gun != "" else "player_rifle", shot)
