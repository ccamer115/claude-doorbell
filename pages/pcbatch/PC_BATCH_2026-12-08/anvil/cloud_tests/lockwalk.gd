extends SceneTree
## EDGECAPS_V68: confirm edge_sweep.gd lock marks by walking. Fiction (a video game). For each marked spot: a body settles there (10 ticks, no
## wish), then 8 bodies from that pose each walk one level direction (every 45 deg) for 0.5 s with the player's tick (accel 48, velocity.y 0
## on a floor, gravity 18, snap 0.5, 45 deg, margin 0.001, NO unstick), crouched 2.4 m/s at h 1.15, walking 4.5 m/s at h 1.9. A direction is
## dead when the body moves under 5 cm. CONFIRMED lock = 6 or more dead directions (GB3c: only straight back moves) AND headroom (a body whose head
## is pressed under a ceiling is a pose no walk reaches: the overhang stops it first; counted apart as dead_no_headroom). Else it walks away.
##   godot --headless --fixed-fps 60 --path . --script res://tests/v68/edgecaps/lockwalk.gd -- dump=<json> sweep=<json> out=<json> [caps=<json>] [mask=581]
const EW = preload("res://tests/v68/edgecaps/edge_world.gd")
var bodies := {}

func _initialize() -> void:
	_run.call_deferred()

func _body(at: Vector3, h: float, mask: int) -> CharacterBody3D:
	var b := CharacterBody3D.new()
	b.collision_layer = 0
	b.collision_mask = mask
	b.floor_snap_length = 0.5
	b.floor_constant_speed = true
	b.floor_max_angle = deg_to_rad(45.0)
	b.safe_margin = 0.001
	b.platform_on_leave = CharacterBody3D.PLATFORM_ON_LEAVE_DO_NOTHING
	var cs := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.35
	cap.height = h
	cs.shape = cap
	cs.position.y = h / 2.0
	b.add_child(cs)
	root.add_child(b)
	b.global_position = at
	return b

func _tick(b: CharacterBody3D, wish: Vector3) -> void:
	var dt := 1.0 / 60.0
	var acc := 48.0 if b.is_on_floor() else 9.0
	b.velocity.x = move_toward(b.velocity.x, wish.x, acc * dt)
	b.velocity.z = move_toward(b.velocity.z, wish.z, acc * dt)
	if b.is_on_floor(): b.velocity.y = 0.0
	else: b.velocity.y -= 18.0 * dt
	b.move_and_slide()

func _run() -> void:
	var a := {}
	for s in OS.get_cmdline_user_args():
		var kv := String(s).split("=", true, 1)
		a[kv[0]] = kv[1] if kv.size() > 1 else "1"
	var mask := int(a.get("mask", "581"))
	var D = JSON.parse_string(FileAccess.get_file_as_string(String(a.dump)))
	EW.build(root, D, mask, bodies)
	if a.has("caps"): EW.caps(JSON.parse_string(FileAccess.get_file_as_string(String(a.caps))), D, bodies)
	var S = JSON.parse_string(FileAccess.get_file_as_string(String(a.sweep)))
	for i in 3: await physics_frame
	var L: Array = S.locks
	var B := int(a.get("batch", "200"))
	var res := []
	var conf := 0
	var i0 := 0
	while i0 < L.size():
		var batch: Array = L.slice(i0, i0 + B)
		i0 += B
		var seeds := []
		var head := []
		var space := root.get_world_3d().direct_space_state
		for l in batch:
			var at := Vector3(l.at[0], l.at[1], l.at[2])
			seeds.append(_body(at, float(l.h), mask))
			# headroom: a capsule 2 cm thinner and 8 cm taller, its foot lifted 3 cm, touches nothing (else the head is pressed under a ceiling:
			# a pose a walking body never reaches standing, the overhang stops it first)
			var q := PhysicsShapeQueryParameters3D.new()
			var cq := CapsuleShape3D.new()
			cq.radius = 0.33
			cq.height = float(l.h) + 0.08 - 0.04
			q.shape = cq
			q.collision_mask = mask
			q.transform = Transform3D(Basis.IDENTITY, at + Vector3(0, 0.03 + cq.height / 2.0, 0))
			head.append(space.intersect_shape(q, 1).is_empty())
		for k in 10:
			for b in seeds: _tick(b, Vector3.ZERO)
			await physics_frame
		var W := []
		for j in batch.size():
			var sb: CharacterBody3D = seeds[j]
			var h := float(batch[j].h)
			var v := 2.4 if h < 1.5 else 4.5
			for d in 8:
				var an := deg_to_rad(d * 45.0)
				var b := _body(sb.global_position, h, mask)
				W.append({"b": b, "j": j, "wish": Vector3(cos(an), 0, sin(an)) * v, "p0": sb.global_position})
			sb.free()
		for k in 30:
			for w in W: _tick(w.b, w.wish)
			await physics_frame
		var dead := []
		dead.resize(batch.size())
		dead.fill(0)
		var moved := []
		moved.resize(batch.size())
		for j in batch.size(): moved[j] = []
		for w in W:
			var b: CharacterBody3D = w.b
			var dv: Vector3 = b.global_position - (w.p0 as Vector3)
			var m := Vector2(dv.x, dv.z).length()
			if m < 0.05: dead[w.j] += 1
			moved[w.j].append(snappedf(m, 0.01))
			b.free()
		for j in batch.size():
			var r: Dictionary = batch[j].duplicate()
			r.dead_dirs = dead[j]
			r.moved = moved[j]
			r.headroom = head[j]
			r.confirmed = dead[j] >= 6 and head[j]
			r.dead_no_headroom = dead[j] >= 6 and not head[j]
			if r.confirmed: conf += 1
			res.append(r)
		await physics_frame
	var per := {}
	for r in res:
		if r.confirmed: per[r.node] = int(per.get(r.node, 0)) + 1
	var nh := 0
	for r in res:
		if r.dead_no_headroom: nh += 1
	print("LOCKWALK %s: %d marked spots, %d confirmed by walking (6+ of 8 directions dead, head clear), %d dead but head under a ceiling, %d walk away; confirmed by node %s" % [String(S.get("tag", "")), L.size(), conf, nh, L.size() - conf - nh, JSON.stringify(per)])
	if a.has("out"):
		var f := FileAccess.open(String(a.out), FileAccess.WRITE)
		f.store_string(JSON.stringify({"tag": S.get("tag", ""), "marked": L.size(), "confirmed": conf, "by_node": per, "spots": res}))
		f.close()
	quit(0)
