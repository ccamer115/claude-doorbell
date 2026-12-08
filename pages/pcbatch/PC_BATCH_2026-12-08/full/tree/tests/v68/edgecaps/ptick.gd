extends RefCounted
## EDGECAPS_V68 95d: the player's tick, shared by walk95.gd, fan95.gd and reach95.gd, with the UNSTICK gauge. Fiction (a video game).
## Tick = fps/actors/infantry/controller.gd (EDGECAPS_IN_5): x/z toward the wish at ground accel 48 (air 9), velocity.y 0 on a floor
## (jump 7 m/s) else gravity 18, one move_and_slide, then fps/v61/veh/unstick.gd as the controller calls it (line 146): pushed and moving
## under a quarter of the wish on a floor for 20 frames AND the capsule overlapping something (margin 0) = set down on the nearest free spot.
## Gauge (Claude1 review 6234244703): caps must never make the game's unstick fire.
##   nudges = unstick_v61 set-downs (the game's own code, run exactly as the controller runs it)
##   pinch  = ticks pushed, stalled and overlapping: unstick's trigger counted on every tick (no 20-frame wait, so stricter)
## A body is counted only once it has been clear (no overlap deeper than 5 mm) at least once: a test that sets a standing capsule down where it
## cannot stand (walk95's start under the tail chunk) starts it inside the hull, which no player can do; those set-downs are reported apart (start_*).
## Both must be 0 with the caps on. WALK95_NUDGE_LOG=1 prints each one in hull frame (HX).

static var nudges := 0
static var pinch := 0
static var HX := Transform3D.IDENTITY
## PT_REAL=1: call the REAL fps/v61/veh/unstick.gd (as the controller does, line 146) instead of the mirror below; its flags come from
## data/v61/veh.json (cloud test copy) and env REACH_UNSTICK_V61 / REACH_UNSTICKDEPTH_V68. Bodies must be PT.new_body() (capsule, active).
static var real := OS.get_environment("PT_REAL") == "1"
static var U = load("res://fps/v61/veh/unstick.gd") if OS.get_environment("PT_REAL") == "1" else null
static var start_nudges := 0
static var start_pinch := 0
static var where := {}   ## "x,y,z" hull frame (5 cm) -> count, set-downs and pinches
## measurement arm only (PT_UNSTICK_DEPTH=<m>): unstick's overlap test with the capsule shrunk by that depth (radius - d, height - 2d), so a body
## that only TOUCHES within the solver's margin is not "inside" anything; a real overlap (HUNT-A1's 3 cm) still is. Not game code.
static var depth := float(OS.get_environment("PT_UNSTICK_DEPTH")) if OS.get_environment("PT_UNSTICK_DEPTH") != "" else (0.005 if OS.get_environment("PT_REAL") == "1" and bool(load("res://fps/v61/veh/unstick.gd").depth_on()) else 0.0)   # PT_REAL: the pinch gauge uses the real switch's TOUCH


static func new_body() -> CharacterBody3D:
	var b := CharacterBody3D.new()
	b.set_script(load("res://tests/v68/edgecaps/ptbody.gd"))
	return b


static func tick(b: CharacterBody3D, wish: Vector3, cs: CollisionShape3D, unst := true, jump := false) -> void:
	var dt := 1.0 / 60.0
	var acc := 48.0 if b.is_on_floor() else 9.0
	b.velocity.x = move_toward(b.velocity.x, wish.x, acc * dt)
	b.velocity.z = move_toward(b.velocity.z, wish.z, acc * dt)
	if b.is_on_floor(): b.velocity.y = 7.0 if jump else 0.0
	else: b.velocity.y -= 18.0 * dt
	var before := b.global_position
	b.move_and_slide()
	var moved := Vector2(b.global_position.x - before.x, b.global_position.z - before.z).length()
	var stalled := wish.length() > 0.0 and moved < wish.length() * dt * 0.25 and b.is_on_floor()
	if OS.get_environment("PT_DEBUG") == "1" and Engine.get_physics_frames() % 10 == 0: print("PTDBG moved %.4f floor %s stalled %s pos %s" % [moved, str(b.is_on_floor()), str(stalled), str(b.global_position)])
	var space := b.get_world_3d().direct_space_state
	var here := Transform3D(cs.global_transform.basis, cs.global_position)
	var trig: Shape3D = cs.shape
	if depth > 0.0:
		var sc := CapsuleShape3D.new()
		sc.radius = (cs.shape as CapsuleShape3D).radius - depth
		sc.height = (cs.shape as CapsuleShape3D).height - 2.0 * depth
		trig = sc
	var counted: bool = bool(b.get_meta("pt_clear", false))
	if not counted:
		var s5 := CapsuleShape3D.new()
		s5.radius = (cs.shape as CapsuleShape3D).radius - 0.005
		s5.height = (cs.shape as CapsuleShape3D).height - 0.01
		if _free(space, b, s5, here):
			b.set_meta("pt_clear", true)
	if stalled and not _free(space, b, trig, here):
		if counted:
			pinch += 1
			_mark(b, "PINCH")
		else: start_pinch += 1
	if not unst: return
	if real:
		b.set("capsule", cs)
		var before_n: int = int(U.nudges)
		U.tick(b, 1.0 if wish.length() > 0.0 else 0.0, moved, wish.length() * dt)
		if int(U.nudges) > before_n:
			if counted:
				nudges += 1
				_mark(b, "NUDGE")
			else: start_nudges += 1
		return
	var n: int = int(b.get_meta("un", 0))
	n = n + 1 if stalled else 0
	b.set_meta("un", n)
	if n < 20: return
	b.set_meta("un", 0)
	if _free(space, b, trig, here): return
	for r in [0.05, 0.1, 0.15, 0.2, 0.3, 0.4, 0.5, 0.6]:
		for k in 16:
			var an := float(k) * TAU / 16.0
			var off := Vector3(cos(an), 0.0, sin(an)) * float(r)
			if _free(space, b, cs.shape, Transform3D(here.basis, here.origin + off)):
				b.global_position += off
				b.velocity = Vector3.ZERO
				if counted:
					nudges += 1
					_mark(b, "NUDGE")
				else: start_nudges += 1
				return


static func _mark(b: Node3D, kind: String) -> void:
	var p: Vector3 = (HX.affine_inverse() * b.global_position).snapped(Vector3.ONE * 0.05)
	var k := "%s %+.2f,%+.2f,%+.2f" % [kind, p.x, p.y, p.z]
	where[k] = int(where.get(k, 0)) + 1
	if OS.get_environment("WALK95_NUDGE_LOG") == "1": print(kind, " at hull ", str(p))


static func _free(space: PhysicsDirectSpaceState3D, b: CollisionObject3D, sh: Shape3D, pose: Transform3D) -> bool:
	var q := PhysicsShapeQueryParameters3D.new()
	q.shape = sh
	q.transform = pose
	q.collision_mask = b.collision_mask
	var ex: Array[RID] = [b.get_rid()]
	if b is PhysicsBody3D:   # E2: a body aboard a walk-in craft has a collision exception with the craft's shell (craftw1 aboard.gd); the GAUGE skips it too
		for o in (b as PhysicsBody3D).get_collision_exceptions(): ex.append((o as CollisionObject3D).get_rid())
	q.exclude = ex
	q.margin = 0.0
	return space.intersect_shape(q, 1).is_empty()


static func report(tag: String) -> String:
	var top := where.keys()
	top.sort_custom(func(x, y): return int(where[x]) > int(where[y]))
	var s := "UNSTICK %s: set-downs %d, pinch ticks %d %s (test starts inside the hull, not counted: set-downs %d, pinch %d)" % [tag, nudges, pinch, "PASS" if nudges == 0 and pinch == 0 else "FAIL", start_nudges, start_pinch]
	for i in mini(top.size(), 12):
		s += "\n  %4d %s" % [int(where[top[i]]), top[i]]
	return s
