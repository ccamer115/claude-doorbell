## J-20261128-97 FX: a rocket ripple salvo for any vehicle bound to a "salvo" profile (salvo_v66). Fiction: a video game.
## Our own design (Costa 29 Nov 22:28Z: "a rocket salvo of our own design"); nothing here comes from another game or package.
## Hold LMB: the loaded tubes fire one after another, interval_s apart, alternating outward from the two sides of the launcher;
## let go and the ripple stops (a tap is one or two rockets, a hold is the whole load). Each rocket aims at the point under the cross
## at ITS launch, so sweeping the cross walks the salvo across the ground. Empty tubes reload one by one after a short wait.
## A rocket is a real projectile on a scripted path (no physics body): it leaves along its tube, lofts, weaves a little and comes down
## on its point, speeding up as its motor burns. It explodes on whatever it meets on the way (one ray per rocket per tick), with a
## splash that hurts soldiers, vehicles and targets (the tank shell's rules, the gun's own damage). Body, motor flame, smoke trail,
## launch back-blast and blast are all drawn by the shared renderer (no node per rocket).
## Vehicle side used: actor_id, game, astra, muzzle_nodes, sec_muzzles, aim_point, _ray(a, b), _play_shot(at, sound), shots_fired, display_name.
extends RefCounted

const L := preload("res://fps/v66/gunlook/loader.gd")
const Rounds := preload("res://fps/v66/gunlook/rounds.gd")

static var stats := {"launched": 0, "blasts": 0, "midair": 0, "victims": 0}
static var last_flight_s := 0.0     ## sensor: the last rocket's flight time
static var last_miss_m := 0.0       ## sensor: how far the last rocket landed from its aim point
static var last_interval_s := 0.0   ## sensor: the gap between the last two launches


static func profile(v) -> Dictionary:
	if not L.flag("salvo_v66") or v == null:
		return {}
	return L.bound("salvo", String(v.get("actor_id")))


static func _st(v, p: Dictionary) -> Dictionary:
	if not v.has_meta("gunlook_salvo"):
		var rng := RandomNumberGenerator.new()
		rng.seed = 9720
		var mz: Array = []
		var m: Node = v.get("astra")
		if m != null:
			for nm in p.get("muzzles", []):
				var n := m.find_child(String(nm), true, false)
				if n is Node3D:
					mz.append(n)
		if mz.is_empty() and v.get("sec_muzzles") is Array and not (v.sec_muzzles as Array).is_empty():
			mz = (v.sec_muzzles as Array).duplicate()
		if mz.is_empty() and v.get("muzzle_nodes") is Array:
			mz = (v.muzzle_nodes as Array).duplicate()
		# ripple order: outermost left, outermost right, then inward (by the tubes' sideways place on the launcher)
		var ref: Node3D = m if m is Node3D else (v as Node3D)
		var inv: Transform3D = ref.global_transform.affine_inverse()
		mz.sort_custom(func(a, b): return (inv * (a as Node3D).global_position).x < (inv * (b as Node3D).global_position).x)
		var order: Array = []
		var lo := 0
		var hi := mz.size() - 1
		while lo <= hi:
			order.append(mz[lo])
			if hi != lo:
				order.append(mz[hi])
			lo += 1
			hi -= 1
		var tubes := int(p.get("tubes", 12))
		v.set_meta("gunlook_salvo", {"loaded": tubes, "cd": 0.0, "idle": 0.0, "reload": 0.0, "next": 0, "order": order, "rockets": [], "rng": rng,
			"trig": false, "trig_frame": -1, "since": 99.0})
	return v.get_meta("gunlook_salvo")


## vehicle tick, the armed seat's block. True = this launcher owns LMB.
static func fire_tick(v, cmd: Dictionary) -> bool:
	var p := profile(v)
	if p.is_empty():
		return false
	var s := _st(v, p)
	s.trig = bool(cmd.get("fire", false))
	s.trig_frame = Engine.get_physics_frames()
	return true


## vehicle tick, every tick: the ripple, the reload, the rockets in flight.
static func step(v, dt: float) -> void:
	if not v.has_meta("gunlook_salvo"):
		return
	var p := L.bound("salvo", String(v.get("actor_id")))
	if p.is_empty():
		return
	var s: Dictionary = v.get_meta("gunlook_salvo")
	var trig: bool = bool(s.trig) and int(s.trig_frame) == Engine.get_physics_frames()
	var tubes := int(p.get("tubes", 12))
	s.cd = maxf(0.0, float(s.cd) - dt)
	s.since = float(s.since) + dt
	if trig and int(s.loaded) > 0 and float(s.cd) <= 0.0005 and not (s.order as Array).is_empty():   # (float dust would cost a whole tick)
		s.cd = float(p.get("interval_s", 0.11))
		if L.control() == "single":   # red control: one rocket per trigger pull and a long wait (the look before)
			s.cd = 1.2
		last_interval_s = float(s.since)
		s.since = 0.0
		s.idle = 0.0
		s.reload = 0.0
		_launch(v, s, p)
	else:
		s.idle = float(s.idle) + dt
	if int(s.loaded) < tubes and float(s.idle) >= float(p.get("reload_wait_s", 1.6)):
		s.reload = float(s.reload) + dt
		if float(s.reload) >= float(p.get("reload_each_s", 0.3)):
			s.reload = 0.0
			s.loaded = int(s.loaded) + 1
	var rk: Array = s.rockets
	for i in range(rk.size() - 1, -1, -1):
		if _fly(v, s, p, rk[i], dt):
			rk.remove_at(i)


## How many tubes are loaded (the HUD line, the gauge).
static func loaded(v) -> int:
	return int(v.get_meta("gunlook_salvo").loaded) if v.has_meta("gunlook_salvo") else -1


static func _launch(v, s: Dictionary, p: Dictionary) -> void:
	var order: Array = s.order
	var mn = order[int(s.next) % order.size()]
	s.next = int(s.next) + 1
	if not is_instance_valid(mn):
		return
	s.loaded = int(s.loaded) - 1
	var rng: RandomNumberGenerator = s.rng
	var xf: Transform3D = (mn as Node3D).global_transform
	var tube: Vector3 = xf.basis.z.normalized()
	var p0: Vector3 = xf.origin
	var reach := float(p.get("range_m", 700.0))
	var aim: Vector3 = v.get("aim_point") if v.get("aim_point") is Vector3 else Vector3.ZERO
	if aim == Vector3.ZERO:
		aim = p0 + tube * reach
	if p0.distance_to(aim) > reach:
		aim = p0 + (aim - p0).normalized() * reach
	var D := p0.distance_to(aim)
	var cep := float(p.get("cep_m", 4.0)) * D / 300.0
	var ra := rng.randf() * TAU
	var rr := sqrt(rng.randf()) * cep
	var p2: Vector3 = aim + Vector3(cos(ra) * rr, 0.0, sin(ra) * rr)
	# the control point: straight out of the tube for a third of the way, lifted by the loft
	var p1: Vector3 = p0 + tube * minf(D * 0.38, 70.0) + Vector3.UP * (float(p.get("loft", 0.07)) * D)
	var path := (p0.distance_to(p1) + p1.distance_to(p2) + D) * 0.5
	var T := maxf(path / maxf(float(p.get("speed_mps", 150.0)), 1.0), 0.15)
	var R = Rounds.of(v)
	var r := {"p0": p0, "p1": p1, "p2": p2, "T": T, "t": 0.0, "pos": p0, "fwd": tube, "slot": R.rocket_new(), "flame": R.held_new(), "trail": 0.0,
		"ph": rng.randf() * TAU, "weave": float(p.get("weave_m", 1.1)) * clampf(D / 200.0, 0.25, 1.0), "aim": aim, "free": false, "vel": tube * 30.0}
	(s.rockets as Array).append(r)
	# the launch: a bloom at the tube, a back-blast of smoke out of its rear, the shared lamp
	var mot := Rounds._col(p.get("motor", [1.0, 0.62, 0.22]), 0.95)
	var smoke := Rounds._col(p.get("smoke", [0.86, 0.85, 0.82]), 0.5)
	R.bulb(p0 + tube * 0.2, -tube, 0.42, 1.8, 0.16, mot)
	R.flash({"flash": p.get("motor", [1.0, 0.62, 0.22]), "flash_radius_m": 0.3, "flash_length_m": 1.2, "flash_s": 0.09, "lamp_energy": 2.6}, p0, tube)
	for i in 2:
		R.puff(p0 - tube * (0.7 + 0.6 * float(i)), -tube * (6.0 + 4.0 * float(i)) + Vector3(rng.randf() - 0.5, 0.3 + rng.randf() * 0.5, rng.randf() - 0.5) * 1.4, 0.22, 0.75 + 0.35 * float(i), 1.0 + 0.35 * float(i), 0.4, Color(smoke.r, smoke.g, smoke.b, 0.34))
	if v.has_method("_play_shot") and String(p.get("sound", "")) != "":
		v._play_shot(p0, String(p.get("sound", "")))
	if v.get("shots_fired") != null:
		v.shots_fired = int(v.shots_fired) + 1
	stats.launched = int(stats.launched) + 1


static func _bez(r: Dictionary, u: float) -> Vector3:
	var a: Vector3 = (r.p0 as Vector3).lerp(r.p1, u)
	var b: Vector3 = (r.p1 as Vector3).lerp(r.p2, u)
	return a.lerp(b, u)


## One rocket, one tick. True = it is gone.
static func _fly(v, s: Dictionary, p: Dictionary, r: Dictionary, dt: float) -> bool:
	var R = Rounds.of(v)
	r.t = float(r.t) + dt
	var prev: Vector3 = r.pos
	var pos: Vector3
	if not bool(r.free):
		var x := clampf(float(r.t) / float(r.T), 0.0, 1.0)
		var u := pow(x, float(p.get("boost", 1.35)))   # the motor burns: slow off the rail, fast at the end
		pos = _bez(r, u)
		# the weave: a slow corkscrew that is zero at the tube and at the target
		var tan_v: Vector3 = (_bez(r, minf(u + 0.01, 1.0)) - _bez(r, maxf(u - 0.01, 0.0))).normalized()
		var up := Vector3.RIGHT if absf(tan_v.y) > 0.95 else Vector3.UP
		var sx := tan_v.cross(up).normalized()
		var sy := sx.cross(tan_v).normalized()
		var env := sin(PI * u) * (1.0 - u)
		pos += (sx * cos(float(r.ph) + u * 11.0) + sy * sin(float(r.ph) + u * 11.0)) * float(r.weave) * env * 1.6
		if x >= 1.0:
			r.free = true   # past its point with nothing met: it flies on along its last heading and falls
			r.vel = (pos - prev) / maxf(dt, 0.0001)
	else:
		r.vel = (r.vel as Vector3) + Vector3.DOWN * 9.8 * dt
		pos = prev + (r.vel as Vector3) * dt
	var step_v: Vector3 = pos - prev
	if step_v.length() > 0.0005:
		r.fwd = step_v.normalized()
	var fwd: Vector3 = r.fwd
	# met something on the way?
	var hit: Dictionary = v._ray(prev, pos) if float(r.t) > 0.06 else {}
	if not hit.is_empty():
		last_flight_s = float(r.t)
		last_miss_m = (hit.position as Vector3).distance_to(r.aim)
		if float(r.t) < float(r.T) * 0.85:
			stats.midair = int(stats.midair) + 1
		_blast(v, p, hit.position, hit.get("normal", Vector3.UP), hit.get("collider"))
		R.rocket_free_slot(int(r.slot))
		R.held_free_slot(int(r.flame))
		return true
	if float(r.t) > float(r.T) + 4.0 or pos.y < -200.0:
		R.rocket_free_slot(int(r.slot))
		R.held_free_slot(int(r.flame))
		return true
	r.pos = pos
	var length := float(p.get("length_m", 1.5))
	R.rocket_pose(int(r.slot), pos, fwd, length, float(r.ph) + float(r.t) * 3.0, Rounds._col(p.get("body", [0.36, 0.4, 0.34]), 0.25))
	R.held_pose(int(r.flame), pos - fwd * length * 0.5, -fwd, 0.13 * length, 1.25 * length, Rounds._col(p.get("motor", [1.0, 0.62, 0.22]), 0.95))
	r.trail = float(r.trail) + dt
	var gap := maxf(0.012, float(p.get("trail_dt_s", 0.035)))
	if float(r.trail) >= gap:
		r.trail = 0.0
		var sm := Rounds._col(p.get("smoke", [0.86, 0.85, 0.82]), 0.42)
		R.puff(pos - fwd * length * 0.9, -fwd * 3.0, 0.13 * length, 0.4 * length, 1.9, 0.25, sm)
	return false


## The blast: drawn here, heard and scorched by the game's own impact effect, and felt by everything inside the radius.
static func _blast(v, p: Dictionary, at: Vector3, normal: Vector3, direct) -> void:
	stats.blasts = int(stats.blasts) + 1
	var R = Rounds.of(v)
	var n: Vector3 = normal.normalized() if normal.length_squared() > 0.0001 else Vector3.UP
	var radius := float(p.get("radius", 6.0))
	var k := radius / 6.0
	var mot := Rounds._col(p.get("motor", [1.0, 0.62, 0.22]), 1.0)
	R.bulb(at + n * 0.2, n, 1.0 * k, 3.6 * k, 0.2, mot)
	var up := Vector3.RIGHT if absf(n.y) > 0.95 else Vector3.UP
	var sx := n.cross(up).normalized()
	var sy := sx.cross(n).normalized()
	for i in 3:   # the fireball: three hot puffs that go dark fast
		var a := TAU * float(i) / 3.0 + at.x
		R.puff(at + n * 0.5, (sx * cos(a) + sy * sin(a)) * 2.5 + n * 4.0, 0.6 * k, 2.0 * k, 0.38, 1.5, Color(1.0, 0.68, 0.3, 0.9))
	for i in 7:   # dust and smoke thrown out along the ground and up
		var a2 := TAU * float(i) / 7.0 + at.z
		var out := (sx * cos(a2) + sy * sin(a2))
		R.puff(at + n * 0.3 + out * 0.6 * k, out * (5.0 + 2.0 * float(i % 3)) * k + n * (2.0 + float(i % 2) * 3.0), 0.5 * k, 2.4 * k, 2.0 + 0.25 * float(i % 4), 0.5, Color(0.92, 0.85, 0.72, 0.56) if i % 2 == 0 else Color(0.66, 0.6, 0.54, 0.58))
	for i in 8:
		var a3 := TAU * float(i) / 8.0
		R.spark(at + n * 0.2, ((sx * cos(a3) + sy * sin(a3)) * 0.8 + n).normalized(), 9.0 + 2.0 * float(i % 4), 0.5 + 0.08 * float(i % 3), Color(1.0, 0.7, 0.3, 1.0), 0.02, 0.5)
	var game = v.get("game")
	if game == null:
		return
	if bool(p.get("game_impact", true)) and game.get("fx") != null:
		game.fx.impact(at, n, false, false)
	if game.get("rifle") != null and game.rifle.get("feedback") != null:
		game.rifle.feedback.impact(at, n, "metal")
	# the splash: every distinct victim in the sphere (the tank shell's rule; the damage is this launcher's)
	var VehDmg = load("res://fps/v58/vehdmg_v58.gd")
	var L2 = load("res://fps/v66/l2feel/loader.gd")
	var q := PhysicsShapeQueryParameters3D.new()
	var ball := SphereShape3D.new()
	ball.radius = radius
	q.shape = ball
	q.transform = Transform3D(Basis.IDENTITY, at)
	q.collision_mask = 1 | 4 | 8 | 32
	q.collide_with_areas = false
	var seen := {}
	for res in (v as Node3D).get_world_3d().direct_space_state.intersect_shape(q, 64):
		var c = res.collider
		if c == null or c == v:
			continue
		var key: int = (c.get_meta("m02_soldier").get_instance_id() if c.has_meta("m02_soldier") else c.get_instance_id())
		if seen.has(key):
			continue
		seen[key] = true
		var d: float = (c as Node3D).global_position.distance_to(at)
		var fall := lerpf(1.0, float(p.get("edge", 0.2)), clampf(d / radius, 0.0, 1.0))
		if VehDmg.is_vehicle(c):
			VehDmg.shell_hit(game, c, at, radius, float(p.get("damage", 160.0)), c == direct, {"team": String(L.section("interop").get("player_team", "")), "id": -1000, "label": String(v.get("display_name"))})
		elif c.has_method("hit"):
			for i in (3 if d <= radius * 0.45 else 1):
				c.hit()
		elif c.has_meta("m02_soldier"):
			if not L2.hurt_soldier(game, c, at, float(p.get("soldier_damage", 200.0)) * (1.0 if c == direct else fall), "salvo"):
				continue
		else:
			continue
		stats.victims = int(stats.victims) + 1
