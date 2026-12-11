## J-20261128-102 (Claude2, 29 Nov 2026): playtest #66 "ramming felt okay but looks fake: the soldiers just die in place" (Costa; via Claude1 29 Nov 22:29Z).
## Switch ramfeel_v66: env REACH_RAMFEEL_V66=on|off beats data/v66/ramfeel.json; default OFF = the tree before J-102, exactly.
## Read from the master: fps/v66/c1/ramkill.gd (ramkill_v66, on in the played desert rows) kills an enemy struck by a heavy hull at kill_mps or more with
## take_damage(100000) and leaves the body where it stood (soldier.gd die() + _tick_dead: a 0.55 s topple in place, the knees folding); slower, it moves him to the
## nearer side of the footprint in ONE frame. The soldiers are procedural placeholder bodies: there are no death clips to play (data/merge021/motion.json has none).
## This module, called from ramkill.gd: a kill THROWS the body along the hull's travel (a scripted arc, a ground ray, a slide; the topple still plays),
## a shove CARRIES the soldier out of the path over shove_s, along the travel. Kinematic only: no physics bodies (runtime physics waits for 200 NPCs clean).
## Fiction: a video game.
extends RefCounted

const PATH := "res://data/v66/ramfeel.json"
static var _d = null
static var _on := -1
static var moving: Array = []   ## [{s, kind "throw"|"shove", t, ...}]
static var _frame := -1
static var _ticker: Node = null
static var stats := {"throws": 0, "shoves": 0, "landed": 0, "max_live": 0}


static func _read() -> Dictionary:
	if _d == null:
		var t := FileAccess.get_file_as_string(PATH)
		var v = JSON.parse_string(t) if t != "" else null
		_d = v if v is Dictionary else {}
	return _d


static func on() -> bool:
	if _on < 0:
		var env := OS.get_environment("REACH_RAMFEEL_V66").strip_edges().to_lower()
		if env in ["on", "1", "true"]:
			_on = 1
		elif env in ["off", "0", "false"]:
			_on = 0
		else:
			_on = 1 if bool((_read().get("flags", {}) as Dictionary).get("ramfeel_v66", false)) else 0
	return _on == 1


## Gauges only.
static func reset() -> void:
	_on = -1
	moving.clear()
	stats = {"throws": 0, "shoves": 0, "landed": 0, "max_live": 0}


static func num(key: String, d: float) -> float:
	return float((_read().get("values", {}) as Dictionary).get(key, d))


## Gauge red controls (REACH_RAMFEEL_CONTROL): "nothrow" (a kill leaves the body in place, as before), "teleport" (a shove is placed in one frame, as before).
static func control() -> String:
	return OS.get_environment("REACH_RAMFEEL_CONTROL").strip_edges().to_lower()


static func _ensure_ticker(v: Node) -> void:
	if _ticker != null and is_instance_valid(_ticker) and _ticker.is_inside_tree():
		return
	var host: Node = v.get("game") if v.get("game") != null else v.get_tree().root
	_ticker = (load("res://fps/v66/ramfeel/ticker.gd") as GDScript).new()
	_ticker.name = "RamFeelV66"
	host.add_child(_ticker)


static func _drop(s: Node) -> void:
	for i in range(moving.size() - 1, -1, -1):
		if moving[i].s == s:
			moving.remove_at(i)


## ramkill.gd, right after the killing take_damage(). vel = the hull's velocity; centre = the hull's footprint centre (world).
static func throw(v: Node3D, s: Node3D, vel: Vector3, centre: Vector3) -> void:
	if control() == "nothrow":
		return
	var flat := Vector3(vel.x, 0.0, vel.z)
	var speed := flat.length()
	if speed < 0.01:
		return
	var fwd := flat / speed
	var rel := s.global_position - centre
	var side := Vector3(-fwd.z, 0.0, fwd.x)
	var sgn := 1.0 if side.dot(rel) >= 0.0 else -1.0
	var hs := clampf(speed * num("throw_k", 0.75), num("throw_min_mps", 3.0), num("throw_max_mps", 14.0))
	var hv := (fwd + side * sgn * num("side_k", 0.25)).normalized() * hs
	var up := minf(num("up_mps", 2.2) + num("up_per_mps", 0.15) * speed, num("up_max_mps", 5.0))
	_drop(s)
	moving.append({"s": s, "kind": "throw", "t": 0.0, "vel": Vector3(hv.x, up, hv.z), "air": true, "roll": sgn * num("roll_rad_s", 4.0), "ex": [v.get_rid()] if v is CollisionObject3D else []})
	stats.throws = int(stats.throws) + 1
	stats.max_live = maxi(int(stats.max_live), moving.size())
	_ensure_ticker(v)


## ramkill.gd, in place of setting the soldier at `exit` (ramkill's side exit, world, on the soldier's height). vel = the hull's velocity.
## true = handled (the caller does not move him).
static func shove(v: Node3D, s: Node3D, exit: Vector3, vel: Vector3, centre: Vector3) -> bool:
	if control() == "teleport":
		return false
	var flat := Vector3(vel.x, 0.0, vel.z)
	var speed := flat.length()
	var fwd := flat / speed if speed > 0.01 else Vector3.ZERO
	var push := clampf(speed * num("shove_k", 0.3), num("shove_min_m", 0.4), num("shove_max_m", 1.6))
	var to := Vector3(exit.x, s.global_position.y, exit.z) + fwd * push
	_drop(s)
	moving.append({"s": s, "kind": "shove", "t": 0.0, "from": s.global_position, "to": to})
	if s.get("motion") != null and s.motion != null and s.motion.has_method("on_hit"):
		s.motion.on_hit(centre)   # the flinch a hit from the hull's side plays (merge021 motion)
	stats.shoves = int(stats.shoves) + 1
	stats.max_live = maxi(int(stats.max_live), moving.size())
	_ensure_ticker(v)
	return true


## The ticker, once per physics frame.
static func tick(dt: float) -> void:
	var f := Engine.get_physics_frames()
	if f == _frame or moving.is_empty():
		return
	_frame = f
	for i in range(moving.size() - 1, -1, -1):
		var m: Dictionary = moving[i]
		var s = m.s
		if s == null or not is_instance_valid(s) or not s.is_inside_tree():
			moving.remove_at(i)
			continue
		m.t = float(m.t) + dt
		if String(m.kind) == "shove":
			var u := clampf(float(m.t) / maxf(num("shove_s", 0.3), 0.01), 0.0, 1.0)
			var e := 1.0 - (1.0 - u) * (1.0 - u)   # eased out: fast off the hull, settling
			var p: Vector3 = (m.from as Vector3).lerp(m.to, e)
			(s as Node3D).global_position = Vector3(p.x, (s as Node3D).global_position.y, p.z)   # the height stays the soldier's own (his legs keep the ground)
			if u >= 1.0:
				moving.remove_at(i)
			continue
		# a throw
		var body := s as Node3D
		var vel: Vector3 = m.vel
		if bool(m.air):
			vel.y -= num("gravity", 9.8) * dt
			var p0 := body.global_position
			var p1 := p0 + vel * dt
			var gy = _ground(body, p1, m.ex)
			if gy != null and p1.y <= float(gy) and vel.y <= 0.0:
				p1.y = float(gy)
				vel.y = 0.0
				m.air = false
				stats.landed = int(stats.landed) + 1
			body.global_position = p1
			body.rotation.z += float(m.roll) * dt
		else:
			var hv := Vector3(vel.x, 0.0, vel.z)
			var sp := maxf(0.0, hv.length() - num("slide_decel", 10.0) * dt)
			hv = hv.normalized() * sp if sp > 0.0 else Vector3.ZERO
			vel = Vector3(hv.x, 0.0, hv.z)
			var p := body.global_position + vel * dt
			var gy = _ground(body, p, m.ex)
			if gy != null:
				p.y = float(gy)
			body.global_position = p
		m.vel = vel
		if (not bool(m.air) and vel.length_squared() < 0.0001) or float(m.t) > num("max_s", 3.0):
			moving.remove_at(i)


## The ground height under `at` (a ray on layer 1, the world), or null.
static func _ground(body: Node3D, at: Vector3, ex: Array):
	var space := body.get_world_3d().direct_space_state
	var q := PhysicsRayQueryParameters3D.create(at + Vector3.UP * 2.0, at + Vector3.DOWN * 8.0, 1, ex)
	var hit := space.intersect_ray(q)
	return null if hit.is_empty() else float((hit.position as Vector3).y)
