extends SceneTree
## SHELLOPEN ADD3 craftw1 perf row (Claude2, 9 Dec 2026; the Drawbridge row perf_shottri_d77.gd for a craftw1 craft, arg craft=longsword). Test code
## only. Fiction: a video game. Claude1 08:44Z: the perf row includes a MOVING craft (its clips running) under heavy fire; report us/round and
## shape-transform updates per tick.
## 3 stand-ins (d77_fakecraft.gd with the craft's actor id: its hitbox parts + the drawn model) at x -100, 0, +100 (the Longsword is 75 m across), parked
## pose (every clip at its end: ramp down, bay doors open); the first one MOVES the whole run: a driver node (physics priority 0) runs a 3 s open -> shut
## -> open cycle of every clip (one AnimationPlayer per clip, as the probe) and the craft itself turns 0.2 rad/s and slides 8 m back and forth. Each craft
## gets its shot body as the game's craftw1 set-up does (shellopen.gd ensure() -> shottri.gd ensure(); switch shottri_<craft>_v68). Phase 1 (ticks
## 120-719): no rounds: the tick's wall time (headless --fixed-fps 60). Phase 2 (ticks 840-1439): + 300 rounds a tick (one ray each: mask 1|2|4|32 |
## VehFix.shot_mask(), exclude list through shottri.exclusions()) from a ring of shooters 50-90 m out at random points on the 3 crafts (same seed every
## run). Printed: tick mean / p95 (both phases), us a round, hits on a craft, shape transforms set per moving tick (mean, max), follow us a tick. Run with
## the switch on and off; cloud numbers are indicative, the PC row is the official one.
const ST := preload("res://fps/v68/shottri/shottri.gd")
const CFG := {"longsword": {"col": "res://assets/v66/craftw1/longsword-collision.json", "scn": "res://assets/v66/craftw1/longsword_fps.tscn",
	"clips": ["RAMP_OPEN", "BAY_OPEN"], "half": Vector3(30.0, 6.0, 30.0), "mid_y": 6.5},
	"lich": {"col": "res://assets/v66/craftw1/lich-collision.json", "scn": "res://assets/v66/craftw1/lich_fps.tscn",   # ADD3 Lich (52 m across, 103 m long)
	"clips": ["MODE_TO_FLIGHT", "BOARD_EXTEND", "LIFT_DOWN"], "half": Vector3(22.0, 10.0, 48.0), "mid_y": 18.0}}
var crafts: Array = []


class Driver extends Node:
	var craft: Node3D
	var aps := {}
	var t := 0.0
	var x0 := Vector3.ZERO

	func setup(c: Node3D, clips: Array) -> void:
		craft = c
		x0 = c.global_position
		for clip in clips:
			var src: AnimationPlayer = null
			for x in c.model.find_children("*", "AnimationPlayer", true, false):
				if (x as AnimationPlayer).has_animation(String(clip)) and not String(x.name).begins_with("P_"):
					src = x
			var ap := AnimationPlayer.new()
			ap.name = "P_" + String(clip)
			src.get_parent().add_child(ap)
			ap.root_node = ap.get_path_to(src.get_node(src.root_node))
			var lib := AnimationLibrary.new()   # this clip's moving tracks only (the importer's 1-key tracks hold the other clip's nodes at rest)
			var an := src.get_animation(String(clip)).duplicate() as Animation
			for k in range(an.get_track_count() - 1, -1, -1):
				if an.track_get_key_count(k) <= 1:
					an.remove_track(k)
			lib.add_animation(StringName(clip), an)
			ap.add_animation_library("", lib)
			ap.deterministic = false
			aps[clip] = [ap, an.length]

	func pose(b: float) -> void:
		for clip in aps:
			var ap: AnimationPlayer = aps[clip][0]
			if ap.current_animation != String(clip):
				ap.play(String(clip))
			ap.pause()
			ap.seek(b * float(aps[clip][1]), true)

	func _physics_process(dt: float) -> void:
		if craft == null:
			return
		t += dt
		pose(absf(1.0 - fmod(t, 3.0) / 1.5))   # 1 -> 0 -> 1 over 3 s
		craft.global_transform = Transform3D(Basis(Vector3.UP, 0.2 * t), x0 + Vector3(sin(t * 0.5) * 8.0, 0, 0))


func _initialize() -> void:
	create_timer(600.0).timeout.connect(func(): print("PERFW1: FAIL watchdog"); quit(3))
	_run.call_deferred()


func _run() -> void:
	var cid := "longsword"
	for x in OS.get_cmdline_user_args():
		if x.begins_with("craft="):
			cid = x.substr(6)
	var cfg: Dictionary = CFG[cid]
	var w := Node3D.new()
	root.add_child(w)
	for x in [0.0, -100.0, 100.0]:
		var c = load("res://tests/v68/shottri/d77_fakecraft.gd").new()
		c.actor_id = cid
		w.add_child(c)
		c.global_transform = Transform3D(Basis.IDENTITY, Vector3(x, 0, 0))
		c.setup(String(cfg.col), String(cfg.scn))
		crafts.append(c)
	for c in crafts:
		var d := Driver.new()
		c.add_child(d)
		d.setup(c, cfg.clips)
		d.pose(1.0)
		if c != crafts[0]:
			d.craft = null   # parked: posed once, still
	for k in 2:
		await physics_frame
	for c in crafts:
		load("res://fps/v68/shellopen/shellopen.gd").ensure(c)   # as craftw1 aboard.gd setup()
	for k in 4:
		await physics_frame
	var VF = load("res://fps/v58/vehfix_v58.gd")
	var mask: int = 1 | 2 | 4 | 32 | int(VF.shot_mask())
	var rng := RandomNumberGenerator.new()
	rng.seed = 6812
	var hv: Vector3 = cfg.half
	var ss: PhysicsDirectSpaceState3D = (crafts[0] as Node3D).get_world_3d().direct_space_state
	var tick1: Array = []
	var tick2: Array = []
	var ray_us := 0
	var ex_us := 0
	var rays := 0
	var hits := 0
	var m0 := int(ST.stats.moved)
	var mt0 := int(ST.stats.moved_ticks)
	var mmax0 := int(ST.stats.moved_max)
	var fu0 := int(ST.stats.get("follow_us", 0))
	var t_last := Time.get_ticks_usec()
	for k in 1440:
		if k >= 720:
			for r in 300:
				var c: Node3D = crafts[r % 3]
				var b := rng.randf() * TAU
				var o: Vector3 = c.global_position + Vector3(cos(b), 0.0, sin(b)) * rng.randf_range(50.0, 90.0) + Vector3(0, rng.randf_range(1.0, 25.0), 0)
				var tg: Vector3 = c.global_transform * Vector3(rng.randf_range(-hv.x, hv.x), float(cfg.mid_y) + rng.randf_range(-hv.y, hv.y), rng.randf_range(-hv.z, hv.z))
				var t0 := Time.get_ticks_usec()
				var ex: Array = ST.exclusions([])
				var t1 := Time.get_ticks_usec()
				var h := ss.intersect_ray(PhysicsRayQueryParameters3D.create(o, o + (tg - o).normalized() * 250.0, mask, ex))
				if k >= 840:
					ex_us += t1 - t0
					ray_us += Time.get_ticks_usec() - t1
					rays += 1
					if not h.is_empty() and h.collider in crafts:
						hits += 1
		await physics_frame
		var now := Time.get_ticks_usec()
		if k >= 120 and k < 720:
			tick1.append(float(now - t_last))
		elif k >= 840:
			tick2.append(float(now - t_last))
		t_last = now
	var moved := int(ST.stats.moved) - m0
	var mt := int(ST.stats.moved_ticks) - mt0
	var built := (crafts[0] as Object).has_meta(ST.META) and crafts[0].get_meta(ST.META) is Dictionary
	print("PERFW1 %s %s: tick %s (no rounds), %s (300 rounds a tick); rounds: ray %.2f us + exclude list %.2f us = %.2f us a round (%d rounds, %d on a craft); 1 moving + 2 parked; shot body %s; shape transforms set: %d in %d ticks (%.1f a moving tick, max %d); follow %.1f us a moving tick" % [
		cid, "shottri on" if built else "shottri off", _ms(tick1), _ms(tick2), float(ray_us) / maxf(1.0, rays), float(ex_us) / maxf(1.0, rays), float(ray_us + ex_us) / maxf(1.0, rays), rays, hits,
		("%d shapes, %d triangles, %d hulls each" % [int(ST.stats.shapes), int(ST.stats.tris_up), int(ST.stats.hulls)]) if built else "none", moved, mt, float(moved) / maxf(1.0, mt), maxi(int(ST.stats.moved_max), mmax0), float(int(ST.stats.get("follow_us", 0)) - fu0) / maxf(1.0, mt)])
	quit(0)


func _ms(a: Array) -> String:
	a.sort()
	var m := 0.0
	for v in a:
		m += v
	m /= maxf(1.0, a.size())
	return "%.0f us mean, %.0f us p95" % [m, float(a[int(a.size() * 0.95)]) if a.size() > 0 else 0.0]
