extends SceneTree
## V68 UNSTICKDEPTH rescue check (Claude2 EDGECAPS_V68 95d; Claude1 review 6234405703 condition 1). Fiction: a video game. Test code only.
## unstickdepth_v68 lets fps/v61/veh/unstick.gd treat an overlap of at most TOUCH (5 mm) as leaning on a wall. The real rescue must still work:
##  R7   HUNT-A1's two frozen spots on r7 (tools/fix_veh/probe_frozen.gd: A 715.65,0.0009,-37.99 and B 697.24,0.0001,42.39): the player set there,
##       its overlap depth measured, then a real W (key event) for 1.5 s from 4 headings. A spot is PINNED when it starts more than TOUCH deep and,
##       with unstick off, stays put in 3+ headings.
##  DEEP a vehicle put onto the player (the scenario's Warthog, frozen): SIDE = its side 15 cm into the capsule; LID = its underside 1.6 m over the
##       player's feet (30 cm into the capsule's top), its edge 10 cm past the capsule's axis.
## Every case runs three arms in this one run, by the script's own gauge controls: none (unstick off: control_off), v61 (unstickdepth off:
## depth_control_off, the V61 test), v68 (as the data says). FREED = moved >= 0.3 m and ends no deeper than TOUCH.
## Verdict: PASS = at least one R7 spot is PINNED, and every PINNED spot is freed in 3+ headings by v68 with set-downs > 0; and for DEEP, v68 frees
## at least as many headings as v61 in each case (no case the old unstick rescued is lost). VOID = no R7 spot pinned (the r7 hangar changed since
## V61: the replay proves nothing). Red: REACH_UNSTICK_V61=off (nothing is ever set down: every PINNED spot stays, FAIL).
##   godot --headless --fixed-fps 60 --path <tree> --script res://tests/v68/unstick/rescue_r7.gd -- --scenario=merge02_reach
## Lines: UNSTICKRESCUE R7 ..., UNSTICKRESCUE DEEP ..., UNSTICKRESCUE: PASS|FAIL|VOID (...)
const RI := preload("res://tools/realinput/ri.gd")
const B := preload("res://tools/realinput/v58_craft_boot.gd")
const U := preload("res://fps/v61/veh/unstick.gd")
const SPOTS := {"A": Vector3(715.6498, 0.0009, -37.994), "B": Vector3(697.24, 0.0001, 42.39)}
## v2 (PC review 6236849366 item 5, Claude2 8 Dec) set the player 25 mm into the floor: the PC still read 0.003 / 0.000 m, because the body's own
## move_and_slide pushes a capsule out of a flat floor within the 3 settle frames before the depth is read (a floor is not a pin).
## v3 (08d item D, Claude2 8 Dec): HUNT-A1's real pin was the capsule about 3 cm inside a solid block's CORNER (free to +x/+z, solid to -x/-z;
## fps/v61/veh/unstick.gd header), which move_and_slide does not always recover from. Each spot is now pushed sideways into the solid beside it:
## 8 headings x 5 mm steps up to 8 cm, depth measured at once (no physics frame), the heading that reaches PUSH_TO (25 mm; Claude1: at least
## 20 mm) in the fewest steps is used. Lines: UNSTICKRESCUE R7 <k> place ..., and a frame-by-frame depth (frame 0 before any physics tick, then
## after each settle frame) for the first heading of each arm. The PINNED rule, the arms, DEEP and the verdict are unchanged: a spot the body
## still frees itself from with unstick off stays "not pinned" (VOID), honestly.
const PUSH_TO := 0.025
var demo = null


func _initialize() -> void:
	create_timer(900.0).timeout.connect(func(): print("UNSTICKRESCUE: FAIL watchdog"); quit(2))
	_run.call_deferred()


## how deep the player's capsule is inside something: the smallest inset (m) at which a shrunk copy is clear (0 = clear now)
func _depth(pl) -> float:
	var space = pl.get_world_3d().direct_space_state
	var cap := pl.capsule.shape as CapsuleShape3D
	for d in [0.0, 0.0025, 0.005, 0.01, 0.02, 0.03, 0.05, 0.08, 0.12, 0.2]:
		var s := CapsuleShape3D.new()
		s.radius = maxf(0.01, cap.radius - d)
		s.height = maxf(s.radius * 2.0, cap.height - 2.0 * d)
		var q := PhysicsShapeQueryParameters3D.new()
		q.shape = s
		q.transform = pl.capsule.global_transform
		q.collision_mask = pl.collision_mask
		q.exclude = [pl.get_rid()]
		q.margin = 0.0
		if space.intersect_shape(q, 1).is_empty():
			return d
	return 0.3


## v3: from the recorded spot, step sideways into the solid beside it until the capsule is PUSH_TO deep (measured at once, no physics frame).
func _place(p0: Vector3, k: String) -> Vector3:
	var pl = demo.player
	pl.velocity = Vector3.ZERO
	pl.global_position = p0
	var d_rec := _depth(pl)
	var best := p0
	var best_off := 99.0
	var best_d := d_rec
	var best_h := -1
	for h in 8:
		var dir := Vector3(cos(h * PI / 4.0), 0.0, sin(h * PI / 4.0))
		for st in range(1, 17):
			var off := st * 0.005
			pl.global_position = p0 + dir * off
			var d := _depth(pl)
			if d >= PUSH_TO:
				if off < best_off:
					best_off = off
					best = p0 + dir * off
					best_d = d
					best_h = h * 45
				break
	pl.global_position = p0
	if best_h < 0:
		print("UNSTICKRESCUE R7 %s place: recorded spot %.3f m deep; no heading reaches %.3f m within 8 cm: the recorded spot is used" % [k, d_rec, PUSH_TO])
		return p0
	print("UNSTICKRESCUE R7 %s place: recorded spot %.3f m deep; pushed %.3f m toward heading %d deg (x+ = 0, z+ = 90): %.3f m deep at %s" % [k, d_rec, best_off, best_h, best_d, str(best.snapped(Vector3.ONE * 0.001))])
	return best


func _arm(mode: String) -> void:
	U.control_off = mode == "none"
	U.depth_control_off = mode == "v61"


## one case in one arm: from p (and the rover pose rv, if any), a real W for 90 frames from each of 4 headings
func _case(p: Vector3, mode: String, rover, rv) -> Dictionary:
	_arm(mode)
	var pl = demo.player
	var n0: int = U.nudges
	var s0: int = U.touch_skips
	var freed := 0
	var d0 := -1.0
	for yaw in [0.0, PI * 0.5, PI, PI * 1.5]:
		if rover != null:
			rover.global_transform = rv
		pl.global_position = p
		pl.velocity = Vector3.ZERO
		pl.rotation.y = yaw
		pl.set_meta("unstick_n_v61", 0)
		pl.set_meta("unstick_t_v61", -100000)
		if d0 < 0.0:   # v3: frame-by-frame depth while the body settles (frame 0 = before any physics tick)
			var dd: Array = ["%.3f" % _depth(pl)]
			for i in 3:
				await RI.frames(self, 1)
				dd.append("%.3f" % _depth(pl))
			print("UNSTICKRESCUE   %s arm: depth by frame %s m, moved %.3f m while settling" % [mode, " -> ".join(dd), (pl.global_position - p).length()])
			d0 = _depth(pl)
		else:
			await RI.frames(self, 3)
		var a: Vector3 = pl.global_position
		RI.key(KEY_W, true)
		await RI.frames(self, 90)
		RI.key(KEY_W, false)
		await RI.frames(self, 3)
		var mv := Vector2(pl.global_position.x - a.x, pl.global_position.z - a.z).length()
		if mv >= 0.3 and _depth(pl) <= U.TOUCH:
			freed += 1
	_arm("v68")
	return {"depth0": d0, "freed": freed, "setdowns": U.nudges - n0, "touch_skips": U.touch_skips - s0}


func _aabb(body: Node3D) -> AABB:
	var out := AABB()
	var first := true
	for c in body.find_children("*", "CollisionShape3D", true, false):
		var cs := c as CollisionShape3D
		if cs.shape == null or cs.disabled:
			continue
		var rel: Transform3D = body.global_transform.affine_inverse() * cs.global_transform
		var bb: AABB = rel * cs.shape.get_debug_mesh().get_aabb()
		out = bb if first else out.merge(bb)
		first = false
	return out


func _run() -> void:
	var w: Dictionary = await B.drop_in(self, root)
	if w.is_empty():
		print("UNSTICKRESCUE: FAIL setup (no drop-in)")
		quit(1)
		return
	demo = w["demo"]
	await RI.frames(self, 60)
	print("UNSTICKRESCUE switches: unstick_v61 %s, unstickdepth_v68 %s (TOUCH %.3f m)" % [str(U.on()), str(U.depth_on()), U.TOUCH])
	var pinned := 0
	var rescued := 0
	for k in SPOTS:
		var at: Vector3 = _place(SPOTS[k], str(k))
		var r := {}
		for mode in ["none", "v61", "v68"]:
			r[mode] = await _case(at, mode, null, null)
		var is_pin: bool = float(r["none"]["depth0"]) > U.TOUCH and int(r["none"]["freed"]) <= 1
		var ok: bool = is_pin and int(r["v68"]["freed"]) >= 3 and int(r["v68"]["setdowns"]) > 0
		if is_pin:
			pinned += 1
		if ok:
			rescued += 1
		print("UNSTICKRESCUE R7 %s: start depth %.3f m, %s | none freed %d/4 | v61 freed %d/4 set-downs %d | v68 freed %d/4 set-downs %d touch_skips %d -> %s" % [k, float(r["none"]["depth0"]), "PINNED" if is_pin else "not pinned",
				int(r["none"]["freed"]), int(r["v61"]["freed"]), int(r["v61"]["setdowns"]), int(r["v68"]["freed"]), int(r["v68"]["setdowns"]), int(r["v68"]["touch_skips"]), ("RESCUED" if ok else "NOT RESCUED") if is_pin else "void"])
	# DEEP: the Warthog put onto the player, frozen
	var deep_ok := true
	var rover = demo.rover if "rover" in demo else null
	if rover == null or not (rover is Node3D):
		print("UNSTICKRESCUE DEEP: no rover in this scenario (skipped)")
	else:
		var keep: Transform3D = rover.global_transform
		if rover is RigidBody3D:
			(rover as RigidBody3D).freeze_mode = RigidBody3D.FREEZE_MODE_STATIC
			(rover as RigidBody3D).freeze = true
		rover.set_physics_process(false)
		var bb := _aabb(rover)
		var p: Vector3 = SPOTS["A"] + Vector3(-40.0, 0.0, 0.0)   # open ground near spot A (clear checked below)
		var hit: Dictionary = demo.player.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(p + Vector3(0, 5, 0), p - Vector3(0, 5, 0), demo.player.collision_mask, [demo.player.get_rid()]))
		if not hit.is_empty():
			p = hit.position
		var r0: float = (demo.player.capsule.shape as CapsuleShape3D).radius
		var basis := Basis.IDENTITY
		for cname in ["SIDE", "LID"]:
			var rv: Transform3D
			if cname == "SIDE":   # its -x side 15 cm into the capsule, standing on the ground
				rv = Transform3D(basis, Vector3(p.x + r0 - 0.15 - bb.position.x, p.y + 0.02 - bb.position.y, p.z - bb.get_center().z))
			else:                 # its underside 1.6 m over the feet, its -x edge 10 cm past the capsule's axis
				rv = Transform3D(basis, Vector3(p.x - 0.10 - bb.position.x, p.y + 1.6 - bb.position.y, p.z - bb.get_center().z))
			var r := {}
			for mode in ["none", "v61", "v68"]:
				r[mode] = await _case(p, mode, rover, rv)
			var same: bool = int(r["v68"]["freed"]) >= int(r["v61"]["freed"])
			deep_ok = deep_ok and same
			print("UNSTICKRESCUE DEEP %s: start depth %.3f m | none freed %d/4 | v61 freed %d/4 set-downs %d | v68 freed %d/4 set-downs %d touch_skips %d -> %s" % [cname, float(r["none"]["depth0"]),
					int(r["none"]["freed"]), int(r["v61"]["freed"]), int(r["v61"]["setdowns"]), int(r["v68"]["freed"]), int(r["v68"]["setdowns"]), int(r["v68"]["touch_skips"]), "OK (v68 >= v61)" if same else "LOST (v68 frees fewer than v61)"])
		rover.global_transform = keep
	var verdict := "VOID" if pinned == 0 else ("PASS" if rescued == pinned and deep_ok else "FAIL")
	print("UNSTICKRESCUE: %s (r7 pinned %d, rescued by v68 %d; deep %s; unstick_v61 %s, unstickdepth_v68 %s)" % [verdict, pinned, rescued, "ok" if deep_ok else "LOST", str(U.on()), str(L_flag())])
	quit(0)


func L_flag() -> bool:
	return bool(load("res://fps/v61/veh/loader.gd").flag("unstickdepth_v68"))
