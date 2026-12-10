extends RefCounted
## V68 BEETLEFIX (Costa 10 Dec 2026 12:09Z + 12:12Z, playing V68): the Titan Beetle
##  1. no damage through walls: a bolt or beam's splash only reaches a body (player, soldier) with no world geometry (layer 1: Anvil walls, buildings, rock,
##     ground) between the impact point and that body's chest; the survival Beetle holds fire at the player while a wall stands between its gun and him
##     (it used to fire on distance alone, aiming at his exact spot through the wall, and the splash came through)
##  2. its hits go through the player's shield first (FeelBus.player_hit, the same door every soldier round uses; before, vitals.damage hit health directly)
##  3. top gun bolts x0.5 again (on top of beetleslow's x0.25), damage x1.4 (beetleslow's 0.5 -> 0.7 of V68)
##  4. the focus beam is a really slow laser: its line sweeps toward the target at beam_sweep_rps (no snap-bend onto the aim), its front runs out x0.25
##     slower (240 -> 60 m/s), and it lasts x1.7 longer (3.5 -> 6 s) so the slow front still gets somewhere
## Switch beetlefix_v68 (env REACH_BEETLEFIX_V68=on|off wins). OFF: on() false, nothing changes.
## Gauge controls (env REACH_BEETLEFIX_CONTROL, never set in play): noshield, nosplashlos, nosweep, nosight (each turns that one part back to V68).
## Fiction: a video game.

const PATH := "res://data/v68/beetlefix.json"
const FeelBus := preload("res://fps/v64/feel/feel_bus.gd")
const WORLD := 1

static var _on := -1
static var _doc: Dictionary = {}
static var _cache: Dictionary = {}
static var _ctl := "?"
static var stats := {"shield_calls": 0, "shield_in": 0.0, "shield_out": 0.0, "splash_blocked": 0, "splash_clear": 0, "sight_held": 0, "sight_clear": 0, "sweep_ticks": 0}


static func on() -> bool:
	if _on < 0:
		var env := OS.get_environment("REACH_BEETLEFIX_V68").strip_edges().to_lower()
		if env in ["on", "1", "true"]:
			_on = 1
		elif env in ["off", "0", "false"]:
			_on = 0
		else:
			_on = 1 if bool((doc().get("flags", {}) as Dictionary).get("beetlefix_v68", false)) else 0
	return _on == 1


static func control() -> String:
	if _ctl == "?":
		_ctl = OS.get_environment("REACH_BEETLEFIX_CONTROL").strip_edges().to_lower()
	return _ctl


static func reset() -> void:
	_on = -1
	_ctl = "?"
	_cache.clear()


static func doc() -> Dictionary:
	if _doc.is_empty():
		var f := FileAccess.open(PATH, FileAccess.READ)
		var d = JSON.parse_string(f.get_as_text()) if f != null else null
		_doc = d if d is Dictionary else {"flags": {}, "values": {}}
	return _doc


static func v(key: String, dflt):
	return (doc().get("values", {}) as Dictionary).get(key, dflt)


## beetleguns.val(key) row (after beetleslow), scaled again (cached: val is read every tick).
static func scaled(key: String, row: Dictionary) -> Dictionary:
	if not on():
		return row
	if _cache.has(key):
		return _cache[key]
	var out := row.duplicate(true)
	var sc = v(key, {})
	if sc is Dictionary:
		for k in sc:
			if out.has(k):
				out[k] = float(out[k]) * float(sc[k])
	_cache[key] = out
	return out


## Player damage from the Beetle: the shield takes it first (FeelBus.player_hit returns what is left; all of it when the feel director is not live).
static func shield(g, veh, amount: float) -> float:
	if not on() or control() == "noshield" or not bool(v("shield", true)) or amount <= 0.0:
		return amount
	var dir = g.get("soldiers") if g != null else null
	var left := float(FeelBus.player_hit(dir, veh, amount, true))
	stats.shield_calls = int(stats.shield_calls) + 1
	stats.shield_in = float(stats.shield_in) + amount
	stats.shield_out = float(stats.shield_out) + left
	return left


## Splash: true when nothing solid (layer 1) stands between the impact point and the body's chest. The ray starts a hair toward the body so a hit on the
## floor beside him does not count the floor itself; a hit on a wall's face starts inside that wall and meets its back face (walls are solid both sides).
static func clear(veh, at: Vector3, chest: Vector3) -> bool:
	if not on() or control() == "nosplashlos" or not bool(v("splash_los", true)):
		return true
	var to := chest - at
	if to.length() < 0.3:
		return true
	var a := at + to.normalized() * float(v("splash_los_step_m", 0.1))
	var q := PhysicsRayQueryParameters3D.create(a, chest, WORLD, [(veh as CollisionObject3D).get_rid()])
	var h: Dictionary = (veh as Node3D).get_world_3d().direct_space_state.intersect_ray(q)
	if h.is_empty():
		stats.splash_clear = int(stats.splash_clear) + 1
		return true
	stats.splash_blocked = int(stats.splash_blocked) + 1
	return false


## The survival Beetle's fire order when its target is the player: only with a clear line from its gun to him (else it holds fire and keeps walking).
static func sees(veh, aim: Vector3, on_player: bool) -> bool:
	if not on() or not on_player or control() == "nosight" or not bool(v("fire_needs_sight", true)):
		return true
	var o: Vector3 = (veh as Node3D).global_position + Vector3(0, 8, 0)
	var mz = veh.get("muzzle_nodes")
	if mz is Array and not (mz as Array).is_empty() and is_instance_valid(mz[0]):
		o = (mz[0] as Node3D).global_position
	var q := PhysicsRayQueryParameters3D.create(o, aim, WORLD, [(veh as CollisionObject3D).get_rid()])
	var h: Dictionary = (veh as Node3D).get_world_3d().direct_space_state.intersect_ray(q)
	if h.is_empty() or o.distance_to(h.position) >= o.distance_to(aim) - float(v("sight_slack_m", 0.75)):   # nothing solid short of him (a wall 1 m in front of him blocks)
		stats.sight_clear = int(stats.sight_clear) + 1
		return true
	stats.sight_held = int(stats.sight_held) + 1
	return false


## The focus beam's line: from the bore at the first beam tick, then turned toward `want` at no more than beam_sweep_rps (no snap onto the aim).
static func beam_dir(s: Dictionary, want: Vector3, bore: Vector3, dt: float) -> Vector3:
	if not on() or control() == "nosweep":
		return want
	if float(s.get("on_s", 0.0)) <= 0.0 or not s.has("bf_dir"):
		s.bf_dir = bore
	var cur: Vector3 = s.bf_dir
	var ang := cur.angle_to(want)
	var mx := float(v("beam_sweep_rps", 0.05)) * dt
	if ang > mx and ang > 0.00001:
		cur = cur.slerp(want, mx / ang).normalized()
	else:
		cur = want
	s.bf_dir = cur
	stats.sweep_ticks = int(stats.sweep_ticks) + 1
	return cur
