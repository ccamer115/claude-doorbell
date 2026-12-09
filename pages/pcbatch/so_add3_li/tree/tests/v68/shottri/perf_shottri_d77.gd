extends SceneTree
## SHELLOPEN ADD3 Drawbridge perf row (ADD3 Lich update: the driver's players hold only their own clip's moving tracks, so the wings move) (Claude2, 9 Dec 2026; Claude1 08:44Z: "the perf row includes a MOVING Drawbridge (ramp + gear + mode blend
## running) under heavy fire; report us/round and shape-transform updates per tick"). Test code only. Fiction: a video game.
## 3 D77 stand-ins (d77_fakecraft.gd: the 40-part hitbox + the drawn model) at x -40, 0, +40, parked pose (hover, gear down, ramp down); the first one
## MOVES the whole run: a driver node (as vehsweep clips.gd, physics priority 0) runs a 3 s PARKED -> FLIGHT -> PARKED cycle (mode, gear and ramp
## blends) and the craft itself turns 0.2 rad/s and slides 4 m/s back and forth. Each craft gets its shot body from shottri.gd attach() (switch
## shottri_pelican_v68). Phase 1 (ticks 120-719): no rounds: the tick's wall time (headless --fixed-fps 60: ticks run back to back = the physics step +
## the driver + the shot body's follow). Phase 2 (ticks 840-1439): + 300 rounds a tick (one ray each: MASK_SHOT 39 | VehFix.shot_mask(), exclude list
## through shottri.exclusions()) from a ring of shooters 30-60 m out at random points on the 3 crafts (same seed every run). Printed: tick mean / p95
## (both phases), us a round (ray + exclude list), hits on a craft, shape transforms set per tick (mean over moving ticks, max). Run with the switch
## on and off; cloud numbers are indicative, the PC row is the official one.
const ST := preload("res://fps/v68/shottri/shottri.gd")
const COL := "res://assets/v66/crash/pelican77-collision.json"
const SCN := "res://assets/v66/crash/pelican77_fps.tscn"
var crafts: Array = []


class Driver extends Node:
	var craft: Node3D
	var aps := {}
	var ramp: Node3D
	var ramp_base := Basis.IDENTITY
	var t := 0.0
	var x0 := Vector3.ZERO

	func setup(c: Node3D) -> void:
		craft = c
		x0 = c.global_position
		var src: AnimationPlayer = null
		for a in c.model.find_children("*", "AnimationPlayer", true, false):
			if (a as AnimationPlayer).has_animation("MODE_TO_FLIGHT"):
				src = a
		for clip in ["MODE_TO_FLIGHT", "GEAR_DEPLOY"]:
			var ap := AnimationPlayer.new()
			src.get_parent().add_child(ap)
			ap.root_node = ap.get_path_to(src.get_node(src.root_node))
			var lib := AnimationLibrary.new()   # ADD3 Lich fix: this clip's moving tracks only (the importer's 1-key tracks of the other clip held the
			var an := src.get_animation(clip).duplicate() as Animation   # wings and engines at rest with the full library)
			for t in range(an.get_track_count() - 1, -1, -1):
				if an.track_get_key_count(t) <= 1:
					an.remove_track(t)
			lib.add_animation(StringName(clip), an)
			ap.add_animation_library("", lib)
			ap.deterministic = false
			aps[clip] = [ap, an.length]
		ramp = c.model.find_child("RAMP_REAR", true, false) as Node3D
		ramp_base = ramp.basis

	func pose(mode_b: float, gear_b: float, ramp_b: float) -> void:
		for k in [["MODE_TO_FLIGHT", mode_b], ["GEAR_DEPLOY", gear_b]]:
			var ap: AnimationPlayer = aps[k[0]][0]
			if ap.current_animation != String(k[0]):
				ap.play(String(k[0]))
			ap.pause()
			ap.seek(float(k[1]) * float(aps[k[0]][1]), true)
		ramp.basis = ramp_base * Basis(Vector3.RIGHT, deg_to_rad(-68.2858) * ramp_b)

	func _physics_process(dt: float) -> void:
		if craft == null:
			return
		t += dt
		var b := absf(1.0 - fmod(t, 3.0) / 1.5)   # 1 -> 0 -> 1 over 3 s
		pose(1.0 - b, b, b)
		craft.global_transform = Transform3D(Basis(Vector3.UP, 0.2 * t), x0 + Vector3(sin(t * 0.5) * 8.0, 0, 0))


func _initialize() -> void:
	create_timer(600.0).timeout.connect(func(): print("PERFD77: FAIL watchdog"); quit(3))
	_run.call_deferred()


func _run() -> void:
	var w := Node3D.new()
	root.add_child(w)
	for x in [0.0, -40.0, 40.0]:
		var c = load("res://tests/v68/shottri/d77_fakecraft.gd").new()
		w.add_child(c)
		c.global_transform = Transform3D(Basis.IDENTITY, Vector3(x, 0, 0))
		c.setup(COL, SCN)
		crafts.append(c)
	var drivers: Array = []
	for c in crafts:
		var d := Driver.new()
		c.add_child(d)
		d.setup(c)
		d.pose(0.0, 1.0, 1.0)
		if c != crafts[0]:
			d.craft = null   # parked: posed once, still
		drivers.append(d)
	for k in 2:
		await physics_frame
	for c in crafts:
		ST.attach(c)
	for k in 4:
		await physics_frame
	var VF = load("res://fps/v58/vehfix_v58.gd")
	var mask: int = 1 | 2 | 4 | 32 | int(VF.shot_mask())
	var rng := RandomNumberGenerator.new()
	rng.seed = 6812
	var ss: PhysicsDirectSpaceState3D = (crafts[0] as Node3D).get_world_3d().direct_space_state
	var tick1: Array = []
	var tick2: Array = []
	var ray_us := 0
	var ex_us := 0
	var rays := 0
	var hits := 0
	var m0 := int(ST.stats.moved)
	var mt0 := int(ST.stats.moved_ticks)
	var t_last := Time.get_ticks_usec()
	for k in 1440:
		if k >= 720:
			for r in 300:
				var c: Node3D = crafts[r % 3]
				var b := rng.randf() * TAU
				var o: Vector3 = c.global_position + Vector3(cos(b), 0.0, sin(b)) * rng.randf_range(30.0, 60.0) + Vector3(0, rng.randf_range(1.0, 15.0), 0)
				var tg: Vector3 = c.global_transform * Vector3(rng.randf_range(-8.0, 8.0), rng.randf_range(1.0, 9.0), rng.randf_range(-14.0, 14.0))
				var t0 := Time.get_ticks_usec()
				var ex: Array = ST.exclusions([])
				var t1 := Time.get_ticks_usec()
				var h := ss.intersect_ray(PhysicsRayQueryParameters3D.create(o, o + (tg - o).normalized() * 200.0, mask, ex))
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
	print("PERFD77 %s: tick %s (no rounds), %s (300 rounds a tick); rounds: ray %.2f us + exclude list %.2f us = %.2f us a round (%d rounds, %d on a craft); 1 moving + 2 parked D77s; shot body %s; shape transforms set: %d in %d ticks (%.1f a moving tick, max %d; the follow loop %.1f us a moving tick)" % [
		"shottri on" if built else "shottri off", _ms(tick1), _ms(tick2), float(ray_us) / maxf(1.0, rays), float(ex_us) / maxf(1.0, rays), float(ray_us + ex_us) / maxf(1.0, rays), rays, hits,
		("%d shapes, %d triangles, %d hulls each" % [int(ST.stats.shapes), int(ST.stats.tris_up), int(ST.stats.hulls)]) if built else "none", moved, mt, float(moved) / maxf(1.0, mt), int(ST.stats.moved_max), float(ST.stats.get("follow_us", 0)) / maxf(1.0, mt)])
	quit(0)


func _ms(a: Array) -> String:
	a.sort()
	var m := 0.0
	for v in a:
		m += v
	m /= maxf(1.0, a.size())
	return "%.0f us mean, %.0f us p95" % [m, float(a[int(a.size() * 0.95)]) if a.size() > 0 else 0.0]
