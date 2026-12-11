## J-20261128-90 ELEPHANTDEPLOY (elephantdeploy_v66, elephantspawn_v66): the Elephant's deploy / lockdown state and its mini-firebase spawn point. Code side only.
## Rulings: R-T26-46 (TALK_RULINGS 27 Nov line 107) "Deployed Elephant: a spawn point only when deployed (the arms come out and it becomes a mini firebase).
## Spawning is blocked while Covenant are on board, and gone when it's destroyed." M6 (DEMO must-haves line 41) "deployed Elephant spawn". R6_NOTES line 3
## (Costa 27 Nov) "big enough to spawn in light vehicles like mongeese and warthogs and cobras and infantry squads when deployed thats it".
##   STOWED     drives as before
##   DEPLOYING  deploy_s: the drive is held, the model's deploy clip (if it has one) plays forward
##   DEPLOYED   immobile (brakes on, no engine); with elephantspawn_v66 a spawn point (player respawn, UNSC squads, light vehicles), shown on the full map
##   STOWING    undeploy_s: the clip plays back; the drive is held until STOWED
##   DESTROYED  a wreck: no spawning, no map mark, the key does nothing
## The key is the ONE vehicle mode action (dropmode_v65, Z), as for the Cobra's LOCK DOWN (Rule 10: one key in every seat view). Player driver only
## (an AI driver never deploys: no order for it yet). State lives on the vehicle (meta "elephantdeploy_v66"). Fiction: a video game.
extends RefCounted

const L := preload("res://fps/v66/elephantdeploy/loader.gd")
const VehDmg := preload("res://fps/v58/vehdmg_v58.gd")
const ArmsV66 := preload("res://fps/v66/elephantdeploy/arms.gd")   # J-90 r2 ELEPHANTARMS (elephantarms_v66): the stabiliser feet, collision only
const ACTION := "dropmode_v65"
const LIB := "elephantdeploy_v66"
const META := "elephantdeploy_v66"

static var stats := {"toggles": 0, "refusals": 0, "squads": 0, "soldiers": 0, "vehicles": 0, "blocked_cov": 0, "blocked_pad": 0, "respawns": 0, "missing_rows": ""}


static func st(v: Node) -> Dictionary:
	if v.has_meta(META):
		return v.get_meta(META)
	var s := {}
	var cfg: Dictionary = L.vehicle(str(v.get("actor_id")) if v.get("actor_id") != null else "")
	if not cfg.is_empty():
		s = {"cfg": cfg, "state": "stowed", "pos": 0.0, "note": "", "note_t": 9.0, "ap": null, "t_squad": 0.0, "t_veh": 0.0, "squads": [], "vehs": [], "n": 0, "veh_i": 0}
		var astra = v.get("astra")
		if astra is Node3D:
			var ap := (astra as Node3D).find_child("AnimationPlayer", true, false) as AnimationPlayer
			var clip := String(cfg.get("clip", ""))
			if ap != null and clip != "" and ap.has_animation(clip):
				var an := (ap.get_animation(clip) as Animation).duplicate(true) as Animation
				an.loop_mode = Animation.LOOP_NONE
				var lib := AnimationLibrary.new()
				lib.add_animation("deploy", an)
				if ap.has_animation_library(LIB):
					ap.remove_animation_library(LIB)
				ap.add_animation_library(LIB, lib)
				s["ap"] = ap
				s["clip_len"] = an.length
	v.set_meta(META, s)
	return s


static func owns(v: Node) -> bool:
	return L.on() and v != null and not st(v).is_empty()


static func state(v: Node) -> String:
	if not owns(v):
		return ""
	return String(st(v).state)


static func _player_driver(v: Node) -> bool:
	var g = v.get("game")
	if g == null or g.get("possession") == null:
		return false
	return g.possession.seat == v and str(v.get("role")) == "driver" and bool(v.get("occupied"))


static func key_label() -> String:
	if InputMap.has_action(ACTION):
		for ev in InputMap.action_get_events(ACTION):
			if ev is InputEventKey:
				var k := (ev as InputEventKey).keycode if (ev as InputEventKey).keycode != KEY_NONE else (ev as InputEventKey).physical_keycode
				if k != KEY_NONE:
					return OS.get_keycode_string(k)
	return "Z"


## 0 = stowed pose, 1 = deployed pose: the clip (when the model has one) follows it.
static func _pose(s: Dictionary, u: float) -> void:
	s["pos"] = clampf(u, 0.0, 1.0)
	var ap = s.get("ap")
	if ap != null and is_instance_valid(ap):
		var full := LIB + "/deploy"
		if (ap as AnimationPlayer).assigned_animation != full:
			(ap as AnimationPlayer).play(full)
			(ap as AnimationPlayer).pause()
		(ap as AnimationPlayer).seek(float(s.pos) * float(s.get("clip_len", 1.0)), true)


## Why the Elephant may not deploy now ("" = it may). The limits are stated in data/v66/elephantdeploy.json.
static func refuse_reason(v: Node) -> String:
	var s := st(v)
	if s.is_empty():
		return "not a deploying vehicle"
	if VehDmg.wrecked(v):
		return "Wrecked"
	if L.control() == "nolimits":
		return ""
	var cfg: Dictionary = s.cfg
	var sp: float = (v.get("linear_velocity") as Vector3).length() if v.get("linear_velocity") is Vector3 else 0.0
	if sp > float(cfg.get("max_speed_ms", 1.0)):
		return "Stop to deploy (%.1f km/h, limit %.1f)" % [sp * 3.6, float(cfg.get("max_speed_ms", 1.0)) * 3.6]
	var up: Vector3 = (v as Node3D).global_basis.y.normalized()
	var slope: float = rad_to_deg(acos(clampf(up.dot(Vector3.UP), -1.0, 1.0)))
	if slope > float(cfg.get("max_slope_deg", 10.0)):
		return "Too steep to deploy (%.0f deg, limit %.0f)" % [slope, float(cfg.get("max_slope_deg", 10.0))]
	return ""


## The key's action (also the probe's door: the same call the key makes). true = a transition started.
static func toggle(v: Node) -> bool:
	if not owns(v):
		return false
	var s := st(v)
	match String(s.state):
		"stowed":
			var why := refuse_reason(v)
			if why != "":
				s["note"] = why
				s["note_t"] = 0.0
				stats.refusals = int(stats.refusals) + 1
				return false
			s["state"] = "deploying"
			stats.toggles = int(stats.toggles) + 1
			return true
		"deployed":
			s["state"] = "stowing"
			stats.toggles = int(stats.toggles) + 1
			return true
	return false   # mid-transition or destroyed: the transition runs to its end first


## Called at the top of the vehicle's tick. Returns the drive command (held while not STOWED).
static func tick(v: Node, dt: float, cmd: Dictionary) -> Dictionary:
	var s := st(v)
	if s.is_empty():
		return cmd
	var cfg: Dictionary = s.cfg
	s["note_t"] = float(s.note_t) + dt
	if String(s.state) != "destroyed" and VehDmg.wrecked(v):
		s["state"] = "destroyed"
	if _player_driver(v) and InputMap.has_action(ACTION) and Input.is_action_just_pressed(ACTION):
		toggle(v)
	match String(s.state):
		"deploying":
			_pose(s, float(s.pos) + dt / maxf(0.1, float(cfg.get("deploy_s", 5.0))))
			if float(s.pos) >= 1.0:
				s["state"] = "deployed"
				s["t_squad"] = float(cfg.get("first_spawn_s", 8.0))
				s["t_veh"] = float(cfg.get("first_spawn_s", 8.0)) + 4.0
		"stowing":
			_pose(s, float(s.pos) - dt / maxf(0.1, float(cfg.get("undeploy_s", 5.0))))
			if float(s.pos) <= 0.0:
				s["state"] = "stowed"
		"deployed":
			if L.spawn_on():
				_spawn_tick(v, s, dt)
	if L.spawn_on() and L.control() == "spawnstowed" and String(s.state) == "stowed":
		_spawn_tick(v, s, dt)   # RED CONTROL: spawning while stowed (ED-NOSPAWN must FAIL)
	load("res://fps/v66/elephantaa/seat.gd").sync(v, String(s.state))   # J-90 r4 ELEPHANTAA: the AA seat while DEPLOYED (off: returns at once)
	ArmsV66.sync(v, String(s.state))   # J-90 r2 ELEPHANTARMS: feet stand while DEPLOYED, go when STOWING starts or it is wrecked (off: returns at once)
	if String(s.state) != "stowed" and L.control() != "nohold":
		cmd = cmd.duplicate()
		cmd["move"] = Vector2.ZERO   # the same held command as cobralock's braced Cobra
		cmd["rise"] = true
	return cmd


## After the vehicle's own drive step: a deployed (or deploying) Elephant does not roll.
static func hold(v: Node) -> void:
	var s := st(v)
	if s.is_empty() or String(s.state) == "stowed" or L.control() == "nohold":
		return
	v.set("engine_force", 0.0)
	v.set("brake", 400.0)
	if String(s.state) != "destroyed" and v is RigidBody3D:
		var lv: Vector3 = (v as RigidBody3D).linear_velocity
		(v as RigidBody3D).linear_velocity = Vector3(lv.x * 0.5, lv.y, lv.z * 0.5)   # planted: no creep on the brakes (gravity still acts)


## ---- the spawn point ------------------------------------------------------------------------------------------------------------------------------

## Living Covenant soldiers inside the hull box (vehicle frame).
static func cov_aboard(v: Node) -> int:
	var s := st(v)
	var g = v.get("game")
	if s.is_empty() or g == null or g.get("soldiers") == null:
		return 0
	var bx: Dictionary = (s.cfg as Dictionary).get("aboard_box", {})
	var c: Array = bx.get("centre", [0.0, 6.2, 0.0])
	var z: Array = bx.get("size", [14.3, 12.4, 28.3])
	var box := AABB(Vector3(float(c[0]), float(c[1]), float(c[2])) - Vector3(float(z[0]), float(z[1]), float(z[2])) * 0.5, Vector3(float(z[0]), float(z[1]), float(z[2])))
	var n := 0
	for sd in g.soldiers.soldiers:
		if not is_instance_valid(sd) or not bool(sd.alive) or String(sd.team) != "cov":
			continue
		if box.has_point((v as Node3D).to_local((sd as Node3D).global_position + Vector3(0.0, 0.9, 0.0))):
			n += 1
	return n


## Why this Elephant is not a spawn point now ("" = it is).
static func spawn_block(v: Node) -> String:
	if not L.spawn_on() or not owns(v):
		return "off"
	var s := st(v)
	if VehDmg.wrecked(v) or String(s.state) == "destroyed":
		return "destroyed"
	if String(s.state) != "deployed" and L.control() != "spawnstowed":
		return "not deployed"
	if L.control() != "nocovcheck" and cov_aboard(v) > 0:
		return "Covenant aboard"
	return ""


## Every Elephant that is a spawn point now (the full map and the respawn read this).
static func spawn_points(game) -> Array:
	var out: Array = []
	if not L.spawn_on() or game == null:
		return out
	for v in game.get("veh58") if game.get("veh58") != null else []:
		if v != null and is_instance_valid(v) and owns(v) and spawn_block(v) == "":
			out.append(v)
	return out


## A pad's world transform: a model empty (SPAWN_PAD_SQUAD / SPAWN_PAD_VEHICLE) if the model has one, else the json spot; facing out of the ramp.
static func pad_xf(v: Node, which: String) -> Transform3D:
	var s := st(v)
	var cfg: Dictionary = s.cfg
	var vn := v as Node3D
	var p: Vector3
	var astra = v.get("astra")
	var node: Node3D = (astra as Node3D).find_child("SPAWN_PAD_" + which.to_upper(), true, false) as Node3D if astra is Node3D else null
	if node != null:
		p = node.global_position
	else:
		var a: Array = cfg.get(which + "_pad", [0.0, 0.0, -20.0])
		p = vn.to_global(Vector3(float(a[0]), float(a[1]), float(a[2])))
	var od: Array = cfg.get("out_dir", [0.0, 0.0, -1.0])
	var dir: Vector3 = vn.global_basis * Vector3(float(od[0]), float(od[1]), float(od[2]))
	dir.y = 0.0
	dir = dir.normalized() if dir.length() > 0.01 else Vector3.FORWARD
	var ground := _ground(vn, p)
	return Transform3D(Basis.looking_at(dir, Vector3.UP), Vector3(p.x, ground, p.z))


static func _ground(v: Node3D, p: Vector3) -> float:
	var q := PhysicsRayQueryParameters3D.create(p + Vector3(0.0, 30.0, 0.0), p + Vector3(0.0, -60.0, 0.0), 1)
	q.exclude = [(v as CollisionObject3D).get_rid()] if v is CollisionObject3D else []
	var h: Dictionary = v.get_world_3d().direct_space_state.intersect_ray(q)
	return float((h.position as Vector3).y) if not h.is_empty() else p.y


## Nothing (vehicle, player, soldier box) within pad_clear_m of the pad.
static func _pad_clear(v: Node, at: Vector3) -> bool:
	var s := st(v)
	var q := PhysicsShapeQueryParameters3D.new()
	var ball := SphereShape3D.new()
	ball.radius = float((s.cfg as Dictionary).get("pad_clear_m", 4.0))
	q.shape = ball
	q.transform = Transform3D(Basis.IDENTITY, at + Vector3(0.0, ball.radius + 0.3, 0.0))
	q.collision_mask = 2 | 4 | 32
	q.exclude = [(v as CollisionObject3D).get_rid()] if v is CollisionObject3D else []
	return (v as Node3D).get_world_3d().direct_space_state.intersect_shape(q, 1).is_empty()


static func _alive_squads(s: Dictionary) -> int:
	var n := 0
	for grp in s.squads:
		for sd in grp:
			if is_instance_valid(sd) and bool(sd.alive):
				n += 1
				break
	return n


static func _idle_vehicles(s: Dictionary) -> int:
	var n := 0
	for sv in s.vehs:
		if is_instance_valid(sv) and not VehDmg.wrecked(sv):
			n += 1
	return n


static func _spawn_tick(v: Node, s: Dictionary, dt: float) -> void:
	var cfg: Dictionary = s.cfg
	s["t_squad"] = float(s.t_squad) - dt
	s["t_veh"] = float(s.t_veh) - dt
	if float(s.t_squad) <= 0.0:
		s["t_squad"] = float(cfg.get("squad_every_s", 60.0))
		var why := spawn_block(v)
		if why == "Covenant aboard":
			stats.blocked_cov = int(stats.blocked_cov) + 1
		elif why == "" and _alive_squads(s) < int(cfg.get("cap_squads", 3)):
			spawn_squad(v)
	if float(s.t_veh) <= 0.0:
		s["t_veh"] = float(cfg.get("vehicle_every_s", 90.0))
		var why2 := spawn_block(v)
		if why2 == "Covenant aboard":
			stats.blocked_cov = int(stats.blocked_cov) + 1
		elif why2 == "" and _idle_vehicles(s) < int(cfg.get("cap_vehicles", 2)):
			spawn_vehicle(v)


## One UNSC squad at the squad pad, headed out of the ramp. Returns the soldiers (empty = none; the reason is in stats).
static func spawn_squad(v: Node) -> Array:
	var out: Array = []
	var s := st(v)
	var g = v.get("game")
	if s.is_empty() or g == null or g.get("soldiers") == null:
		return out
	var d = g.soldiers
	var cfg: Dictionary = s.cfg
	var xf := pad_xf(v, "squad")
	s["n"] = int(s.n) + 1
	var sid := "eldep_%d_%d" % [int(v.get_instance_id()) % 100000, int(s.n)]
	var guns: Array = cfg.get("squad_guns", ["assault_rifle"])
	var side: Vector3 = xf.basis.x
	var yaw: float = xf.basis.get_euler().y
	for k in guns.size():
		var p: Vector3 = xf.origin + side * (float(k) - float(guns.size() - 1) * 0.5) * 1.6 + Vector3(0.0, 0.05, 0.0)
		var sd = d.spawn(String(cfg.get("squad_type", "unsc_marine")), String(guns[k]), p, yaw, sid, k == 0)
		if sd != null:
			out.append(sd)
	if not out.is_empty():
		if d.squads.has(sid):
			d.squads[sid].goal = xf.origin - xf.basis.z * 40.0
		s.squads.append(out)
		stats.squads = int(stats.squads) + 1
		stats.soldiers = int(stats.soldiers) + out.size()
	return out


## The next light vehicle of the list on the vehicle pad, if the pad is clear. Returns it (null = none).
static func spawn_vehicle(v: Node):
	var s := st(v)
	var g = v.get("game")
	if s.is_empty() or g == null:
		return null
	var cfg: Dictionary = s.cfg
	var xf := pad_xf(v, "vehicle")
	if not _pad_clear(v, xf.origin):
		stats.blocked_pad = int(stats.blocked_pad) + 1
		return null
	var F = load("res://fps/v58/req/factory_veh.gd")
	var lst: Array = cfg.get("vehicle_list", [])
	for tries in lst.size():
		var id := String(lst[int(s.veh_i) % lst.size()])
		s["veh_i"] = int(s.veh_i) + 1
		if not F.available({"vehicle": id}):
			if not String(stats.missing_rows).contains(id):
				stats.missing_rows = String(stats.missing_rows) + id + " "
			continue
		var nv = F.make(g, {"vehicle": id}, xf)
		if nv == null:
			continue
		var p: Vector3 = nv.global_position
		nv.global_position = Vector3(xf.origin.x, xf.origin.y + maxf(0.6, p.y - xf.origin.y), xf.origin.z)
		if nv is RigidBody3D:
			(nv as RigidBody3D).linear_velocity = Vector3.ZERO
		nv.reset_physics_interpolation()
		s.vehs.append(nv)
		stats.vehicles = int(stats.vehicles) + 1
		return nv
	return null


## The death doors (vitals._recover_c1, foefire _player_up_c1), after the usual reset: put the player at the spawn point nearest to where he died.
## true = moved here (the caller words the message). Off, firebase rule, or no spawn point: false, the firebase respawn stands.
static func respawn_player(game, died_at: Vector3) -> bool:
	var pts := spawn_points(game)
	if pts.is_empty():
		return false
	var best = null
	var bd := INF
	for v in pts:
		if String((st(v).cfg as Dictionary).get("respawn", "elephant_nearest")) != "elephant_nearest":
			continue
		var dd: float = (v as Node3D).global_position.distance_squared_to(died_at)
		if dd < bd:
			bd = dd
			best = v
	if best == null or game.get("player") == null:
		return false
	var xf := pad_xf(best, "squad")
	var p: Vector3 = xf.origin + xf.basis.x * 3.5 + Vector3(0.0, 1.0, 0.0)
	game.player.global_position = p
	if game.player.get("velocity") != null:
		game.player.velocity = Vector3.ZERO
	if game.player.get("last_safe") != null:
		game.player.last_safe = p
	game.player.rotation.y = xf.basis.get_euler().y
	game.player.reset_physics_interpolation()
	stats.respawns = int(stats.respawns) + 1
	return true


## ---- words ----------------------------------------------------------------------------------------------------------------------------------------

## The big line at the bottom middle while seated in the driver's seat ("" = none).
static func prompt(v: Node) -> String:
	if not owns(v) or not _player_driver(v):
		return ""
	var s := st(v)
	var cfg: Dictionary = s.cfg
	if float(s.note_t) < 2.5 and String(s.note) != "":
		return String(s.note)
	var k := "[b][color=#ffc93a][ %s ][/color][/b]" % key_label()
	match String(s.state):
		"stowed":
			return "Press %s to DEPLOY (mini firebase)" % k
		"deploying":
			return "DEPLOYING %.1f s" % ((1.0 - float(s.pos)) * float(cfg.get("deploy_s", 5.0)))
		"deployed":
			var b := spawn_block(v)
			var tail := "" if not L.spawn_on() else ("  ·  spawn point" if b == "" else "  ·  spawn blocked: " + b)
			return "DEPLOYED%s  ·  %s to pack up and drive" % [tail, k]
		"stowing":
			return "PACKING UP %.1f s" % (float(s.pos) * float(cfg.get("undeploy_s", 5.0)))
	return ""


## The key line's words.
static func hud_words(v: Node) -> String:
	if not owns(v):
		return ""
	var s := st(v)
	match String(s.state):
		"stowed":
			return " · %s DEPLOY" % key_label()
		"deployed":
			return " · DEPLOYED · %s pack up" % key_label()
		"destroyed":
			return ""
	return " · %s" % String(s.state).to_upper()


## The full map's label for a vehicle ("" = none).
static func map_label(v: Node) -> String:
	if not owns(v):
		return ""
	var s := st(v)
	if String(s.state) == "deployed":
		return "DEPLOYED · SPAWN" if spawn_block(v) == "" else "DEPLOYED · BLOCKED"
	return ""
