## Lance (AIR-01) integration, playtest #82 "Lance: no visible guns/tracers" (Claude2 on Fable 5.2, 1 Dec 2026). Fiction: a video game.
## Read in the master (1412): the Lance (actor id "sabre") had no gun of its own. combat.gd tick() sent its LMB to fire_aircraft, which
## fires the Seraph's repeating plasma bolt from ONE point 6 m ahead of the nose, every 0.3 s.
##   lanceguns_v66   the Lance fires twin cannons: muzzle_mps (1,000 m/s) plus the craft's own speed along the shot, rps_per_gun (15)
##                   from each gun, the two guns alternating, every tracer_every-th (4th) round of a gun drawn as a tracer: a core_d_m
##                   (6 cm) white-hot core inside a glow_d_m (15 cm) glow, 8 to 12 m long. Drawn by the shared 3D round renderer
##                   (fps/v66/gunlook/rounds.gd, three draw calls for every gun in the game, no node per round): a solid teardrop
##                   volume, round from behind the shooter, a streak from the side and from above. Never a flat card or a disc.
## The rounds leave each muzzle toward the HUD pip's own aim point (the bore line's hit, or its convergence at converge_m), so they
## land on the one reticle (#74/#81). A round is a ray at the trigger that lands after its flight time (the craft-gun rule of J-97).
## Flight is not touched: nothing here reads or writes the craft's speed, thrust or controls (it reads its velocity).
## In space the old gun stays (combat.gd's projectile path is the one that damages capital ships).
extends RefCounted

const L := preload("res://fps/v66/lance/loader.gd")
const Rounds := preload("res://fps/v66/gunlook/rounds.gd")
const SHELL_K := 3.4   ## the renderer's glow-to-core ratio at a unit direction (rounds.gd FX_SHADER k_shell)
const MASK := 1 | 4 | 8 | 32   ## world, craft, vehicles, soldier hit boxes (J-97 craftguns.ray)

static var stats := {"rounds": 0, "tracers": 0, "flashes": 0, "landed": 0, "soldier_hits": 0, "vehicle_hits": 0, "target_hits": 0, "impacts": 0, "sounds": 0}
static var last := {}   ## the last round fired (gauge): {speed, dir, from, gun, tracer, length, core_d, glow_d}


static func on() -> bool:
	return L.flag("lanceguns_v66")


static func cfg() -> Dictionary:
	var g := L.section("guns").duplicate()
	var ctl := L.control()
	if ctl == "slowbig":   # the review clip's BEFORE shot: both of Astra's close-up settings
		g["core_d_m"] = 0.14
		g["glow_d_m"] = 0.225
		g["streak_min_m"] = 2.32
		g["streak_max_m"] = 2.32
		ctl = "slow"
	match ctl:
		"slow":       # gauge control: Astra's close-up test values (43 m/s, 3 rounds a second, every round seen)
			g["muzzle_mps"] = 43.0
			g["rps_per_gun"] = 3.0
			g["tracer_every"] = 1
		"big":        # gauge control: Astra's close-up test round (22.5 cm across, 2.3 m long)
			g["core_d_m"] = 0.14
			g["glow_d_m"] = 0.225
			g["streak_min_m"] = 2.32
			g["streak_max_m"] = 2.32
		"alltracer":  # gauge control: every round drawn
			g["tracer_every"] = 1
		"nocraftvel":  # gauge control: the craft's own speed is not added
			g["_nocraftvel"] = true
	return g


## combat.gd tick(): this seat's LMB is ours.
static func handles(craft) -> bool:
	if not on() or craft == null or not is_instance_valid(craft):
		return false
	if String(craft.get("actor_id")) != String(L.value("guns", "actor_id", "sabre")):
		return false
	return not bool(craft.get("in_space"))


static func _st(craft) -> Dictionary:
	if not craft.has_meta("lanceguns_v66"):
		craft.set_meta("lanceguns_v66", {"acc": 0.999, "n": 0, "muzzles": _find_muzzles(craft), "live": [], "snd": 0.0})
	return craft.get_meta("lanceguns_v66")


## The model's gun sockets (names starting with one of muzzle_prefixes), left first. [] = the two local points of the data are used.
static func _find_muzzles(craft) -> Array:
	var out: Array = []
	var m = craft.get("model")
	if not (m is Node3D):
		return out
	var prefixes: Array = L.value("guns", "muzzle_prefixes", ["MUZZLE"])
	var stack: Array = [m]
	while not stack.is_empty():
		var n: Node = stack.pop_back()
		if n is Node3D:
			var nm := String(n.name).to_upper()
			for p in prefixes:
				if nm.begins_with(String(p).to_upper()):
					out.append(n)
					break
		for ch in n.get_children():
			stack.append(ch)
	out.sort_custom(func(a, b): return (craft as Node3D).to_local((a as Node3D).global_position).x < (craft as Node3D).to_local((b as Node3D).global_position).x)
	return out


## Where gun i's round leaves (world).
static func muzzle_point(craft, s: Dictionary, i: int) -> Vector3:
	var mz: Array = s.muzzles
	if not mz.is_empty():
		var n = mz[i % mz.size()]
		if is_instance_valid(n):
			return (n as Node3D).global_position
	var t: Dictionary = craft.get("tuning") if craft.get("tuning") is Dictionary else {}
	var ml: Array = L.value("guns", "muzzle_local", [1.9, 0.38, 0.4])
	var sx := -1.0 if (i % 2) == 0 else 1.0
	return (craft as Node3D).to_global(Vector3(sx * float(ml[0]), float(t.get("height", 4.0)) * float(ml[1]), -float(t.get("length", 12.0)) * 0.5 - float(ml[2])))


## The point the pip marks: the bore line's hit, or its convergence (fps/v58/aim_v58.gd _update_muzzle_and_aim, the same line).
static func aim_point(combat, craft, g: Dictionary) -> Vector3:
	var pose: Transform3D = combat.aircraft_muzzle(craft)
	var o := pose.origin
	var fwd := -pose.basis.z.normalized()
	var hit := _ray(craft, o, o + fwd * float(g.get("range_m", 1800.0)))
	if not hit.is_empty() and o.distance_to(hit.position) > 30.0:
		return hit.position
	return o + fwd * float(g.get("converge_m", 700.0))


static func _ray(craft, a: Vector3, b: Vector3) -> Dictionary:
	var ex: Array[RID] = [craft.get_rid()]
	return (craft as Node3D).get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(a, b, MASK, ex))


static func tick(combat, craft, dt: float, cmd: Dictionary) -> void:
	var s := _st(craft)
	_runner(craft)
	s.snd = maxf(0.0, float(s.snd) - dt)
	if not bool(cmd.get("fire", false)):
		s.acc = maxf(float(s.acc), 0.999)   # the first round leaves on the tick the trigger is pulled
		s.acc = minf(float(s.acc), 0.999)
		return
	var g := cfg()
	g["_dt"] = dt
	var rate := maxf(0.5, float(g.get("rps_per_gun", 15.0))) * 2.0   # the two guns alternate
	s.acc = float(s.acc) + dt * rate
	var n := int(floor(float(s.acc)))
	if n <= 0:
		return
	if L.control() == "noguns":   # gauge control: the branch is taken but no round leaves
		s.acc = float(s.acc) - float(n)
		return
	var aim := aim_point(combat, craft, g)
	for i in n:
		var age := (float(s.acc) - float(i + 1)) / rate   # how long ago this round left, inside this tick
		_round(combat, craft, s, g, aim, clampf(age, 0.0, dt))
	s.acc = float(s.acc) - float(n)


static func _round(combat, craft, s: Dictionary, g: Dictionary, aim: Vector3, age: float) -> void:
	var k := int(s.n)
	s.n = k + 1
	var gun := k % 2
	var shot := k / 2   # this gun's round number
	var every := maxi(1, int(g.get("tracer_every", 4)))
	var tracer := (shot + gun * (every / 2)) % every == 0   # the two guns' tracers interleave
	var at := muzzle_point(craft, s, gun)
	var dir := (aim - at).normalized()
	var spread := deg_to_rad(float(g.get("spread_deg", 0.0)))
	if spread > 0.0:
		var h1 := fposmod(sin(float(k) * 12.9898) * 43758.5453, 1.0)
		var h2 := fposmod(sin(float(k) * 78.233) * 12345.678, 1.0)
		var up := Vector3.RIGHT if absf(dir.y) > 0.95 else Vector3.UP
		var sx := dir.cross(up).normalized()
		var sy := sx.cross(dir)
		var r := spread * sqrt(h1)
		dir = (dir + (sx * cos(TAU * h2) + sy * sin(TAU * h2)) * tan(r)).normalized()
	var vel: Vector3 = craft.get("velocity") if craft.get("velocity") is Vector3 else Vector3.ZERO
	var along := 0.0 if bool(g.get("_nocraftvel", false)) else maxf(0.0, vel.dot(dir))
	var speed := float(g.get("muzzle_mps", 1000.0)) + along   # the round keeps the craft's speed along the shot; it stays on the aim line
	var rng := float(g.get("range_m", 1800.0))
	var hit := _ray(craft, at, at + dir * rng)
	var end: Vector3 = hit.get("position", at + dir * rng)
	var dist := at.distance_to(end)
	(s.live as Array).append({"t": age, "T": maxf(dist / speed, 0.01), "hit": hit, "to": end, "dir": dir, "k": k})
	stats.rounds = int(stats.rounds) + 1
	var core_d := float(g.get("core_d_m", 0.06))
	var glow_d := float(g.get("glow_d_m", 0.15))
	var length := clampf(speed * float(g.get("streak_s", 0.01)), float(g.get("streak_min_m", 8.0)), float(g.get("streak_max_m", 12.0)))
	last = {"speed": speed, "dir": dir, "from": at, "gun": gun, "tracer": tracer, "length": length, "core_d": core_d, "glow_d": glow_d, "dist": dist}
	if (craft as Node3D).is_inside_tree():
		var R = Rounds.of(craft)
		var born: float = R.clock - age
		if tracer and dist > 0.5:
			var col: Color = Rounds._col(g.get("glow", [1.0, 0.62, 0.2]), float(g.get("gain", 0.95)))
			# the direction's length carries the glow-to-core ratio to the shader (1 = the renderer's 3.4)
			R._fx_put(R._fx_next(), at, dir * (glow_d / maxf(core_d, 0.001) / SHELL_K), speed, dist, core_d * 0.5, length, 0, col, born)
			R.fx_until = maxf(R.fx_until, R.clock + (dist + length) / speed + 0.1)
			R.stats.tracers += 1
			stats.tracers = int(stats.tracers) + 1
		_flash(R, g, at, dir, tracer, vel.length())
	var hz := float(g.get("sound_hz", 12.0))
	if float(s.snd) <= 0.0 and hz > 0.0 and combat != null and combat.has_method("play_sound"):
		combat.play_sound(String(g.get("sound", "shot")))   # an existing game sound; the rate is capped (30 rounds a second would be a buzz)
		s.snd = 1.0 / hz
		stats.sounds = int(stats.sounds) + 1


## The muzzle flash, in proportion to a small fast gun: every round a short tongue of fire (one instance); a tracer round adds the
## two side jets and the shared lamp. Astra's test flash was sized for a 22 cm round at 3 rounds a second.
static func _flash(R, g: Dictionary, at: Vector3, dir: Vector3, full: bool, craft_mps: float) -> void:
	# a flash stays where it was lit, and the craft does not: at speed it lives one drawn frame, or it would hang in the air behind the gun
	var life := minf(float(g.get("flash_s", 0.04)), maxf(0.5 / maxf(craft_mps, 0.01), float(g.get("_dt", 1.0 / 60.0)) * 1.2))
	var born: float = R.clock
	var cls := {"flash_radius_m": float(g.get("flash_radius_m", 0.11)), "flash_length_m": float(g.get("flash_length_m", 0.6)), "flash_s": life,
		"flash": g.get("flash", [1.0, 0.68, 0.26]), "lamp_energy": float(g.get("lamp_energy", 1.4))}
	if full:
		R.flash(cls, at, dir, 1.0, true)
	else:
		R._fx_put(R._fx_next(), at, dir, float(cls.flash_s), 0.0, float(cls.flash_radius_m) * 0.8, float(cls.flash_length_m) * 0.8, 1, Rounds._col(cls.flash, 0.9), born)
		R.fx_until = maxf(R.fx_until, R.clock + float(cls.flash_s) + 0.05)
		R.stats.flashes += 1
	stats.flashes = int(stats.flashes) + 1


static func _runner(craft) -> Node:
	var rn: Node = craft.get_node_or_null("LanceGunsRunnerV66")
	if rn == null:
		rn = Runner.new()
		rn.name = "LanceGunsRunnerV66"
		rn.craft = craft
		craft.add_child(rn)
	return rn


## The rounds in flight land when their time is up (after the seat is left too).
class Runner extends Node:
	var craft
	func _process(dt: float) -> void:
		if craft == null or not craft.has_meta("lanceguns_v66"):
			return
		var s: Dictionary = craft.get_meta("lanceguns_v66")
		var live: Array = s.live
		if live.is_empty():
			return
		var G = load("res://fps/v66/lance/guns.gd")
		for i in range(live.size() - 1, -1, -1):
			var r: Dictionary = live[i]
			r.t = float(r.t) + dt
			if float(r.t) >= float(r.T):
				live.remove_at(i)
				G._land(craft, r)


## One round arrives (J-97's landing rule with this gun's damage): a target counts a hit, a soldier takes soldier_damage, a vehicle or
## craft vehicle_damage. The impact is small and cheap: a few sparks and a dust ball from the shared renderer, on every impact_every-th
## round (30 rounds a second at full size would be a wall of dust).
static func _land(craft, r: Dictionary) -> void:
	var hit: Dictionary = r.hit
	if hit.is_empty():
		return
	stats.landed = int(stats.landed) + 1
	var g := L.section("guns")
	var col = hit.get("collider")
	if col != null and not is_instance_valid(col):
		return
	var game = (craft as Node).get_parent() if is_instance_valid(craft) else null
	var at: Vector3 = r.to
	var normal: Vector3 = hit.get("normal", Vector3.UP)
	var surface := "sand"
	if col != null:
		surface = String(col.get_meta("surface", "metal" if (col is CollisionObject3D and ((col as CollisionObject3D).collision_layer & (4 | 8)) != 0) else "sand"))
		if col.has_method("hit"):
			col.hit()
			stats.target_hits = int(stats.target_hits) + 1
		elif col.has_meta("m02_soldier"):
			if game != null and load("res://fps/v66/l2feel/loader.gd").hurt_soldier(game, col, at, float(g.get("soldier_damage", 14.0)), "craft_lance"):
				stats.soldier_hits = int(stats.soldier_hits) + 1
		elif game != null and load("res://fps/v58/vehdmg_v58.gd").player_round(game, col, float(g.get("vehicle_damage", 7.0)), "Lance cannons", int(hit.get("shape", -1))):
			stats.vehicle_hits = int(stats.vehicle_hits) + 1
	if int(r.k) % maxi(1, int(g.get("impact_every", 2))) != 0 or not is_instance_valid(craft) or not (craft as Node3D).is_inside_tree():
		return
	var R = Rounds.of(craft)
	var back: Vector3 = (normal * 0.8 - (r.dir as Vector3) * 0.2).normalized()
	var sparks := int(g.get("impact_sparks", 3)) if surface != "sand" else 1
	for j in sparks:
		var a := float(int(r.k) * 7 + j * 3) * 2.399
		var side := back.cross(Vector3.UP if absf(back.y) < 0.95 else Vector3.RIGHT).normalized().rotated(back, a)
		R.spark(at + normal * 0.03, (back + side * 0.7).normalized(), 7.0 + 3.0 * float(j), 0.28, Color(1.0, 0.7, 0.3, 0.95), 0.01, 0.3)
	var d := float(g.get("impact_dust_m", 0.22))
	var dust := Color(0.78, 0.66, 0.48, 0.55) if surface == "sand" else Color(0.42, 0.4, 0.38, 0.4)
	R.puff(at + normal * 0.1, back * 2.6, d, d * 3.2, 0.7, 0.3, dust)
	stats.impacts = int(stats.impacts) + 1
