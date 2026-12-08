extends SceneTree
## EDGECAPS_V68 #95: the laptop probe's crouched walks into the Pelican wreck's rear bay (tests/v68wreck/probe_rear95.gd part 3), replayed on
## the cloud rebuild of the site's collision (site95.gd dump) with a CharacterBody3D crouched capsule. Lines along hull +z from hull z -13
## (on the walk shell; the laptop's start at -19 is on the desert heightmap, not here) for 9 s; IN = deepest hull z >= -5. From IN, the
## crouched walk back out (OUT = hull z <= -12). Many lines 5 cm apart across the bay mouth, so a stop that depends on millimetres shows.
## Stop reason: the contacts of the last ticks (a level contact = a wall; none = stopped with only the floor touching = the lock).
##   godot --headless --fixed-fps 60 --path . --script res://tests/v68/edgecaps/walk95.gd -- dump=<json> [caps=<json>] [out=<json>]
##       [x0=-2.5] [x1=-0.75] [dx=0.05] [h=1.15] [r=0.35] [v=2.4] [snap=0.5] [max_deg=45] [margin=0.001] [unstick=1]
## Defaults are the player's (fps/actors/infantry/controller.gd + fps/data/tuning.json, EDGECAPS_IN_5): crouch 1.15 m at 2.4 m/s, snap 0.5,
## constant floor speed, velocity.y 0 on a floor, gravity 18, ground accel 48; unstick=1 runs unstick_v61's set-down (overlap only).
const EW = preload("res://tests/v68/edgecaps/edge_world.gd")
const PT = preload("res://tests/v68/edgecaps/ptick.gd")   # 95d: the shared player tick + UNSTICK gauge
var bodies := {}

func _initialize() -> void:
	_run.call_deferred()

func _args() -> Dictionary:
	var d := {}
	for a in OS.get_cmdline_user_args():
		var kv := String(a).split("=", true, 1)
		d[kv[0]] = kv[1] if kv.size() > 1 else "1"
	return d

## what holds a stuck body: its last contacts (normal y, body) and the lock's mark (GB3c: level test moves stopped dead by a contact facing up)
func _diag(b: CharacterBody3D) -> String:
	var walls := {}
	for i in b.get_slide_collision_count():
		var sc := b.get_slide_collision(i)
		walls["%.2f %s/%d at %s" % [sc.get_normal().y, str((sc.get_collider() as Node).name) if sc.get_collider() is Node else "?", sc.get_collider_shape_index(), str((sc.get_position() - b.global_position).snapped(Vector3.ONE * 0.01))]] = true
	var blocked := 0
	var why := {}
	for dd in 8:
		var an := deg_to_rad(dd * 45.0)
		var kc := KinematicCollision3D.new()
		if b.test_move(b.global_transform, Vector3(cos(an), 0, sin(an)) * 0.05, kc, 0.001, true, 4) and kc.get_travel().length() < 0.001:
			if kc.get_normal().y > 0.7: blocked += 1
			why["%.2f %s" % [kc.get_normal().y, str((kc.get_collider() as Node).name) if kc.get_collider() is Node else "?"]] = true
	return "contacts %s, dead moves %s, lock mark %d of 8" % [JSON.stringify(walls.keys()), JSON.stringify(why.keys()), blocked]


var nudges := 0
var HX := Transform3D.IDENTITY
## one player tick (controller.gd tick): x/z toward the wish at ground accel 48 (air 9), y 0 on a floor else gravity 18, one move_and_slide,
## then unstick_v61 (20 pushed frames under a quarter of the wish while on a floor AND the capsule overlaps: set down on the nearest free spot)
func _tick(b: CharacterBody3D, wish: Vector3, cs: CollisionShape3D, unst: bool, jump := false) -> void:
	PT.tick(b, wish, cs, unst, jump)
	nudges = PT.nudges

func _free(space: PhysicsDirectSpaceState3D, b: CollisionObject3D, sh: Shape3D, pose: Transform3D) -> bool:
	var q := PhysicsShapeQueryParameters3D.new()
	q.shape = sh
	q.transform = pose
	q.collision_mask = b.collision_mask
	q.exclude = [b.get_rid()]
	q.margin = 0.0
	return space.intersect_shape(q, 1).is_empty()

func _run() -> void:
	var a := _args()
	var D = JSON.parse_string(FileAccess.get_file_as_string(String(a.dump)))
	var H = JSON.parse_string(FileAccess.get_file_as_string(String(a.get("hull", String(a.dump) + ".hull.json"))))
	var hx: Transform3D = EW._xf(H.hull_xf)
	HX = hx
	PT.HX = hx
	var mask := 1 | 4 | 64 | 512
	EW.build(root, D, mask, bodies)
	var ncap := 0
	if a.has("caps"): ncap = EW.caps(JSON.parse_string(FileAccess.get_file_as_string(String(a.caps))), D, bodies)
	if a.has("loader"):   # the game loader itself (fps/v68/edgecaps/edgecaps.gd) on bodies named as the game names them
		for rec in D.shapes:
			var parts := String(rec.node).split("/", false)
			var sb: Node = bodies.get(str(rec.body_rid), null)
			if sb != null and parts[parts.size() - 1] != "Body": sb.name = parts[parts.size() - 1]
		OS.set_environment("REACH_EDGECAPS_V68", String(a.get("switch", "on")))
		ncap = load("res://fps/v68/edgecaps/edgecaps.gd").apply(root, String(a.loader))
	for i in 3: await physics_frame
	var space := root.get_world_3d().direct_space_state
	var h := float(a.get("h", "1.15"))
	var r := float(a.get("r", "0.35"))
	var v := float(a.get("v", "2.4"))
	var unst: bool = String(a.get("unstick", "1")) == "1"
	var wd: Vector3 = hx.basis * Vector3(0, 0, 1)
	wd.y = 0.0
	wd = wd.normalized()
	var lines := []
	if a.has("xs"):
		for t in String(a.xs).split(","): lines.append(float(t))
	var x := float(a.get("x0", "-2.5")) if not a.has("xs") else 99.0
	while x <= float(a.get("x1", "-0.75")) + 1e-6:
		lines.append(x)
		x += float(a.get("dx", "0.05"))
	var out := {"lines": [], "in": 0, "out_ok": 0, "caps": ncap, "h": h, "v": v}
	for x0 in lines:
		var st: Vector3 = hx * Vector3(x0, 1.2, -13.0)   # under the tail chunk, over the sand
		var rq := PhysicsRayQueryParameters3D.create(st, st - Vector3(0, 6, 0), mask)
		var hit := space.intersect_ray(rq)
		if hit.is_empty(): continue
		var b := PT.new_body()
		b.collision_layer = 0
		b.collision_mask = mask
		b.floor_snap_length = float(a.get("snap", "0.5"))
		b.floor_constant_speed = true
		b.platform_on_leave = CharacterBody3D.PLATFORM_ON_LEAVE_DO_NOTHING
		b.floor_max_angle = deg_to_rad(float(a.get("max_deg", "45")))
		b.safe_margin = float(a.get("margin", "0.001"))
		var cs := CollisionShape3D.new()
		var cap := CapsuleShape3D.new()
		cap.radius = r
		cap.height = h
		cs.shape = cap
		cs.position.y = h / 2.0
		b.add_child(cs)
		root.add_child(b)
		b.global_position = (hit.position as Vector3) + Vector3(0, 0.05, 0)
		var deep := -13.0
		var why := ""
		var stuck_t := 0
		var lastp := b.global_position
		for k in 540:
			_tick(b, wd * v, cs, unst)
			await physics_frame
			var hz: Vector3 = hx.affine_inverse() * b.global_position
			if a.has("trace") and k % 15 == 0: print("TRACE x %+.2f t %.2f hull %s floor %s" % [x0, k / 60.0, str(hz.snapped(Vector3.ONE * 0.01)), str(b.is_on_floor())])
			if hz.z > deep + 0.01:
				deep = hz.z
				stuck_t = 0
			else: stuck_t += 1
			if stuck_t >= 60:   # no 1 cm gain along the line for 1 s
				why = "stuck at hull %s, %s" % [str(hz.snapped(Vector3.ONE * 0.01)), _diag(b)]
				break
			if hz.z >= 1.5: break
		var inn := deep >= -5.0
		var rec := {"x0": snappedf(x0, 0.001), "deep": snappedf(deep, 0.01), "in": inn, "why": why}
		if inn:
			out.in += 1
			var outz := 99.0
			var why2 := ""
			stuck_t = 0
			for k in 600:
				_tick(b, -wd * v, cs, unst)
				await physics_frame
				var hz2: Vector3 = hx.affine_inverse() * b.global_position
				if hz2.z < outz - 0.01:
					outz = hz2.z
					stuck_t = 0
				else: stuck_t += 1
				if stuck_t >= 60:
					why2 = "stuck at hull %s, %s" % [str(hz2.snapped(Vector3.ONE * 0.01)), _diag(b)]
					break
				if outz <= -12.0: break
			rec.out = outz <= -12.0
			rec.outz = snappedf(outz, 0.01)
			rec.why_out = why2
			if rec.out: out.out_ok += 1
			else:   # as the laptop probe: then standing with jump held
				(cs.shape as CapsuleShape3D).height = 1.9
				cs.position.y = 0.95
				stuck_t = 0
				var oz := outz
				for k in 600:
					_tick(b, -wd * 4.5, cs, unst, true)
					await physics_frame
					var hz3: Vector3 = hx.affine_inverse() * b.global_position
					if hz3.z < oz - 0.01:
						oz = hz3.z
						stuck_t = 0
					else: stuck_t += 1
					if stuck_t >= 120 or oz <= -12.0: break
				rec.out_jump = oz <= -12.0
				if rec.out_jump: out.out_jump = int(out.get("out_jump", 0)) + 1
		out.lines.append(rec)
		print("WALK95 x %+.2f: deepest %.2f %s %s%s" % [x0, deep, "IN" if inn else "BLOCKED", why, (" | out: %s %s" % ["OUT" if rec.out else ("TRAPPED crouched, jump %s:" % ["OUT" if rec.out_jump else "TRAPPED"]), rec.why_out]) if inn else ""])
		b.free()
	out.nudges = nudges
	out.pinch = PT.pinch
	print(PT.report("walk95 h %.2f" % h))
	print("WALK95: %d of %d lines IN, %d of those back OUT at once, %d more by jumping, %d trapped (caps %d, h %.2f, v %.1f, unstick nudges %d)" % [out.in, out.lines.size(), out.out_ok, int(out.get("out_jump", 0)), out.in - out.out_ok - int(out.get("out_jump", 0)), ncap, h, v, nudges])
	if a.has("out"):
		var f := FileAccess.open(String(a.out), FileAccess.WRITE)
		f.store_string(JSON.stringify(out))
		f.close()
	quit(0)
