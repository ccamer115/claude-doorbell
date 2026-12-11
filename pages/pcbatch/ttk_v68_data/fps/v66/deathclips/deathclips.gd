## J-66 DEATHCLIPS (Claude2, 1 Dec 2026): playtest #66, "ramming looks fake: the soldiers just die in place" (Costa via Claude1, 29 Nov 22:29Z; scope 1 Dec 00:25Z).
## A dying soldier plays a BAKED death clip, picked by the hit's direction (in the body's own frame) and speed, blended in from the live pose and settled into a
## corpse pose that lies on the ground. The clips are keyframes made offline (tools/v66/deathclips/bake_deathclips.py, a MuJoCo ragdoll of the r7 Highborn's own
## part hulls); the game only samples them (rule 4: no runtime physics). Ground and walls: 5 ray queries per death, all at its start; none per frame. Once the corpse
## has settled this module writes nothing more for that soldier.
## The clip writes the soldier's part nodes (Hips position + rotation, every joint's local rotation), the same nodes motion.gd and _tick_dead write today, so it
## fits the J-122 merged soldier as is: the pose tree keeps these nodes and PoseFromParts copies them into the bones.
## Switch deathclips_v66: env REACH_DEATHCLIPS_V66=on|off beats data/v66/deathclips/deathclips.json; default OFF = the game as before.
## Red controls (REACH_DEATHCLIPS_CONTROL): "static" = no clip (the old topple in place plays): DC-RAM10 and DC-PICK must FAIL;
## "perframe" = one ground ray every rendered frame of a clip: DC-NOPHYS must FAIL; "nowall" = no wall ray: U-WALL must FAIL;
## "pointcheck" = no swept ram check (ramkill's point-in-footprint test only): the TUNNEL red row must miss.
## Fiction: a video game.
extends RefCounted

const PATH := "res://data/v66/deathclips/deathclips.json"
const LAYER_WORLD := 1
const LAYER_VEHICLES := 4   # ramkill's own test for a vehicle body (collision_layer & 4)

static var _d = null
static var _on := -1
static var _clips := {}          ## file path -> parsed clip set
static var _st := {}             ## soldier instance id -> state Dictionary
static var stats := {"starts": 0, "ended": 0, "rays_start": 0, "rays_render": 0, "frames": 0, "usec": 0, "max_live": 0, "by_clip": {}, "skipped": 0, "walled": 0, "swept_kills": 0, "swept_hurts": 0, "swept_checks": 0}


static func _read() -> Dictionary:
	if _d == null:
		var t := FileAccess.get_file_as_string(PATH)
		var v = JSON.parse_string(t) if t != "" else null
		_d = v if v is Dictionary else {}
	return _d


static func on() -> bool:
	if _on < 0:
		var env := OS.get_environment("REACH_DEATHCLIPS_V66").strip_edges().to_lower()
		if env in ["on", "1", "true"]:
			_on = 1
		elif env in ["off", "0", "false"]:
			_on = 0
		else:
			_on = 1 if bool((_read().get("flags", {}) as Dictionary).get("deathclips_v66", false)) else 0
	return _on == 1


static func control() -> String:
	return OS.get_environment("REACH_DEATHCLIPS_CONTROL").strip_edges().to_lower()


static func val(key: String, d = null):
	return (_read().get("values", {}) as Dictionary).get(key, d)


static func num(key: String, d: float) -> float:
	return float(val(key, d))


## Gauges only.
static func reset() -> void:
	_on = -1
	_st.clear()
	stats = {"starts": 0, "ended": 0, "rays_start": 0, "rays_render": 0, "frames": 0, "usec": 0, "max_live": 0, "by_clip": {}, "skipped": 0, "walled": 0, "swept_kills": 0, "swept_hurts": 0, "swept_checks": 0}


static func live() -> int:
	var n := 0
	for k in _st:
		if not bool((_st[k] as Dictionary).get("done", false)):
			n += 1
	return n


static func state_of(s: Object) -> Dictionary:
	return _st.get(s.get_instance_id(), {})


## ---- the clip set (data/v66/deathclips/<rig>_clips.json) --------------------------------------------------------------------------

static func clip_set(path: String) -> Dictionary:
	if _clips.has(path):
		return _clips[path]
	var t := FileAccess.get_file_as_string(path)
	var v = JSON.parse_string(t) if t != "" else null
	if not (v is Dictionary):
		_clips[path] = {}
		return {}
	var doc: Dictionary = v
	var joints: Array = doc.get("joints", [])
	var mir := PackedInt32Array()          # joint index -> its mirror twin (L <-> R)
	for j in joints:
		var n := String(j)
		var tw := n
		if n.ends_with("L"):
			tw = n.substr(0, n.length() - 1) + "R"
		elif n.ends_with("R"):
			tw = n.substr(0, n.length() - 1) + "L"
		var ti := joints.find(tw)
		mir.append(ti if ti >= 0 else joints.find(n))
	var clips := {}
	for cid in (doc.get("clips", {}) as Dictionary):
		var c: Dictionary = doc.clips[cid]
		var root := PackedFloat32Array()
		for r in c.root:
			for x in r:
				root.append(float(x))
		var q := PackedFloat32Array()
		for r in c.q:
			for x in r:
				q.append(float(x))
		var p: Array = c.get("push", [0, 0, 1])
		clips[cid] = {"end_reach_m": float(c.get("end_reach_m", 1.4)), "id": cid, "band": String(c.get("band", "low")), "push": Vector3(float(p[0]), float(p[1]), float(p[2])), "ref_speed": float(c.get("ref_speed", 1.0)),
			"n": int(c.frames), "fps": float(doc.get("fps", 30)), "root": root, "q": q, "len_s": float(c.get("len_s", 0.0))}
	var rest: Dictionary = doc.get("rest", {})
	var hy := float((rest.get("Hips", [0, 1.4, 0]) as Array)[1])
	var out := {"joints": joints, "mirror": mir, "clips": clips, "hips_y": hy, "rest_hips": rest.get("Hips", [0, hy, 0])}
	_clips[path] = out
	return out


## The pose of clip `c` at time t (s): {"pos": hips displacement (x, z) + height (y), glTF frame; "hq": hips rotation; "q": [Quaternion] joints[1:]}.
## mirror = the clip reflected across the body's own x = 0 plane (a push to the other side).
static func sample(cs: Dictionary, c: Dictionary, t: float, mirror: bool) -> Dictionary:
	var n: int = c.n
	var f := clampf(t * float(c.fps), 0.0, float(n - 1))
	var i0 := int(floor(f))
	var i1 := mini(i0 + 1, n - 1)
	var a := f - float(i0)
	var R: PackedFloat32Array = c.root
	var Q: PackedFloat32Array = c.q
	var o0 := i0 * 7
	var o1 := i1 * 7
	var pos := Vector3(R[o0], R[o0 + 1], R[o0 + 2]).lerp(Vector3(R[o1], R[o1 + 1], R[o1 + 2]), a)
	var hq := Quaternion(R[o0 + 3], R[o0 + 4], R[o0 + 5], R[o0 + 6]).slerp(Quaternion(R[o1 + 3], R[o1 + 4], R[o1 + 5], R[o1 + 6]), a)
	var nj: int = (cs.joints as Array).size() - 1
	var qs: Array = []
	qs.resize(nj)
	for k in nj:
		var src := k
		if mirror:
			src = int((cs.mirror as PackedInt32Array)[k + 1]) - 1
		var b0 := (i0 * nj + src) * 4
		var b1 := (i1 * nj + src) * 4
		var q := Quaternion(Q[b0], Q[b0 + 1], Q[b0 + 2], Q[b0 + 3]).slerp(Quaternion(Q[b1], Q[b1 + 1], Q[b1 + 2], Q[b1 + 3]), a)
		if mirror:
			q = Quaternion(q.x, -q.y, -q.z, q.w)
		qs[k] = q
	if mirror:
		pos.x = -pos.x
		hq = Quaternion(hq.x, -hq.y, -hq.z, hq.w)
	return {"pos": pos, "hq": hq, "q": qs}


## The clip for a push `dir` (flat, in the body's glTF frame) in `band`: [clip, mirror, residual yaw (rad): the turn about +Y from the clip's push to dir, <= 45 deg].
static func pick(cs: Dictionary, dir: Vector3, band: String) -> Array:
	var best = null
	var best_m := false
	var best_dot := -2.0
	var d := Vector3(dir.x, 0.0, dir.z)
	d = d.normalized() if d.length() > 0.001 else Vector3(0.0, 0.0, -1.0)   # no direction known: falls backwards
	for cid in cs.clips:
		var c: Dictionary = cs.clips[cid]
		if String(c.band) != band:
			continue
		for m in [false, true]:
			var p: Vector3 = c.push
			if m:
				if absf(p.x) < 0.5:
					continue   # only the side clips have a mirror twin that differs
				p.x = -p.x
			var dt := p.dot(d)
			if dt > best_dot:
				best_dot = dt
				best = c
				best_m = m
	if best == null:
		return []
	var bp: Vector3 = best.push
	if best_m:
		bp.x = -bp.x
	var yaw := atan2(bp.z * d.x - bp.x * d.z, bp.x * d.x + bp.z * d.z)   # the turn about +Y that takes bp onto d
	return [best, best_m, yaw]


## ---- the hooks (marked "J-66 DEATHCLIPS" in soldier.gd and ramkill.gd) ----------------------------------------------------------------

## ramkill.gd, just before the killing take_damage(): the hull's ground velocity and the hull (its body is left out of the ground rays).
static func note_ram(s: Node3D, vel: Vector3, v: Node) -> void:
	if not on():
		return
	var flat := Vector3(vel.x, 0.0, vel.z)
	var ex: Array = [v.get_rid()] if v is CollisionObject3D else []
	s.set_meta("dc_hit", {"kind": "ram", "dir": flat.normalized() if flat.length() > 0.01 else Vector3.ZERO, "speed": flat.length(), "frame": Engine.get_physics_frames(), "ex": ex})


## soldier.gd take_damage, just before the killing die(): what killed him (a ram noted above this frame wins).
static func note_hit(s: Node3D, gun: String, _amount: float, from_pos: Vector3) -> void:
	if not on():
		return
	var prev: Dictionary = s.get_meta("dc_hit", {})
	if String(prev.get("kind", "")) == "ram" and int(prev.get("frame", -9)) >= Engine.get_physics_frames() - 1:
		return
	if gun == "ram":
		s.set_meta("dc_hit", {"kind": "ram", "dir": (s.global_position - from_pos) * Vector3(1, 0, 1), "speed": num("high_mps", 8.0), "frame": Engine.get_physics_frames(), "ex": []})
		var dd: Vector3 = (s.get_meta("dc_hit") as Dictionary).dir
		(s.get_meta("dc_hit") as Dictionary).dir = dd.normalized() if dd.length() > 0.01 else Vector3.ZERO
		return
	var blast := false
	for g in val("blast_guns", []):
		var gs := String(g)
		if gs == gun or (gs.ends_with("*") and gun.begins_with(gs.trim_suffix("*"))):
			blast = true
	var hd := s.global_position - from_pos
	hd.y = 0.0
	var dir := hd.normalized() if hd.length() > 0.01 else Vector3.ZERO
	s.set_meta("dc_hit", {"kind": "blast" if blast else "shot", "dir": dir, "speed": num("blast_mps", 11.0) if blast else 0.0, "frame": Engine.get_physics_frames(), "ex": []})


static func _types_ok(s: Node) -> bool:
	var types: Array = val("types", ["cov_elite"])
	return types.has("*") or types.has(String(s.get("type_id")))


static func _clip_file(s: Node) -> String:
	var files: Dictionary = val("clip_files", {})
	return String(files.get(String(s.get("type_id")), files.get("*", "res://data/v66/deathclips/highborn_clips.json")))


static func _find(model: Node, n: String) -> Node3D:
	var r := model.find_child(n, true, false)
	return r as Node3D


## soldier.gd die(): pick the clip, capture the live pose, read the ground (<= 4 rays). Returns false when no clip plays (the old topple then plays).
static func start(s: Node3D) -> bool:
	if not on() or control() == "static":
		return false
	if not _types_ok(s) or s.get("model") == null:
		stats.skipped = int(stats.skipped) + 1
		return false
	for k in _st.keys():   # forget freed soldiers
		if not is_instance_id_valid(k):
			_st.erase(k)
	var cs := clip_set(_clip_file(s))
	if cs.is_empty():
		stats.skipped = int(stats.skipped) + 1
		return false
	var model: Node3D = s.model
	var nodes: Array = []
	var found := 0
	for j in cs.joints:
		var nd := _find(model, String(j))
		nodes.append(nd)
		if nd != null:
			found += 1
	var hips: Node3D = nodes[0]
	if hips == null or hips.get_parent() == null:
		stats.skipped = int(stats.skipped) + 1
		return false
	var hit: Dictionary = s.get_meta("dc_hit", {})
	var dir_w: Vector3 = hit.get("dir", Vector3.ZERO)
	if dir_w == Vector3.ZERO and s.get("last_hit_dir") != null:
		dir_w = s.last_hit_dir
	var kind := String(hit.get("kind", "shot"))
	var speed := float(hit.get("speed", 0.0))
	if is_nan(speed) or is_inf(speed):
		speed = num("high_mps", 8.0) * 4.0
	var band := "high" if (kind == "blast" or (kind == "ram" and speed >= num("high_mps", 8.0))) else "low"
	var P: Node3D = hips.get_parent()
	var PB: Basis = P.global_transform.basis
	var dir_l: Vector3 = PB.inverse() * dir_w
	var pk := pick(cs, dir_l, band)
	if pk.is_empty():
		stats.skipped = int(stats.skipped) + 1
		return false
	var c: Dictionary = pk[0]
	# CLAMP (Costa 01:00Z, "faster than the fastest clip?"): any speed over the launch clip's own (12 m/s) plays the same launch, its path scaled at most
	# launch_k_max (1.35x, about 9.5 m); no extrapolation, never a fall clip or no clip.
	var k := 1.0
	if band == "high":
		k = clampf(maxf(speed, 0.1) / maxf(float(c.ref_speed), 0.1), num("launch_k_min", 0.55), num("launch_k_max", 1.35))
	elif kind == "ram":
		k = clampf(speed / maxf(num("low_ref_mps", 2.5), 0.1), 1.0, num("low_k_max", 2.5))
	# the live pose (what the clip blends in from)
	var live_q: Array = []
	for nd in nodes:
		live_q.append((nd as Node3D).quaternion if nd != null else Quaternion.IDENTITY)
	var rest := _rest_of(s, cs)
	var rest_q: Array = []
	for j in cs.joints:
		rest_q.append(((rest.get(String(j), Transform3D.IDENTITY) as Transform3D).basis.get_rotation_quaternion()))
	var hips_rest: Vector3 = (rest.get("Hips", Transform3D(Basis.IDENTITY, hips.position)) as Transform3D).origin
	var sc_h := hips_rest.y / maxf(float(cs.hips_y), 0.01)
	# ground: under the hips at the start and at the clip's end (2 rays), and 1 m along the parent frame's x and z from the end (2 rays) for the corpse's tilt.
	# P-frame y offsets from the start ground; the path between is linear. 5 ray queries per death, none per frame.
	var ex: Array = hit.get("ex", [])
	var cap := s as CollisionObject3D
	if cap != null:
		ex = ex + [cap.get_rid()]
	var n: int = c.n
	var tl: float = float(n - 1) / float(c.fps)
	var yaw: float = pk[2]
	var ksc := maxf(PB.get_scale().y, 0.001)
	var p0: Vector3 = _disp(sample(cs, c, 0.0, pk[1]).pos, yaw, k, hips_rest)
	var gy0 = _ray(s, P.global_transform * p0, ex)
	var gw0: float = float(gy0) if gy0 != null else (P.global_transform * p0).y - hips_rest.y * ksc
	# WALL: one ray along the throw's ground path at wall_ray_h_m over the start ground (world layer, the hull and the body left out). A wall or hull part on the
	# path shortens the throw so the hips stop wall_margin_m before it (k scales the path linearly). Control "nowall" skips it (red).
	var p1: Vector3 = _disp(sample(cs, c, tl, pk[1]).pos, yaw, k, hips_rest)
	var walled := false
	if control() != "nowall":
		var hh := num("wall_ray_h_m", 0.9)
		var wa: Vector3 = P.global_transform * p0
		var wb: Vector3 = P.global_transform * p1
		wa.y = gw0 + hh
		wb.y = gw0 + hh
		var flat_len := Vector2(wb.x - wa.x, wb.z - wa.z).length()
		var w := s.get_world_3d()
		if w != null and flat_len > 0.3:
			var mg := num("wall_margin_m", 0.25) + float(c.get("end_reach_m", 1.4)) * sc_h   # the corpse's own reach past its hips along the ground
			var far: Vector3 = wb + (wb - wa).normalized() * mg
			var q := PhysicsRayQueryParameters3D.create(wa, far, LAYER_WORLD | LAYER_VEHICLES, ex)   # walls and OTHER vehicles (the ramming hull is in ex)
			var hit_w := w.direct_space_state.intersect_ray(q)
			stats.rays_start = int(stats.rays_start) + 1
			if not hit_w.is_empty():
				var dh: float = Vector2((hit_w.position as Vector3).x - wa.x, (hit_w.position as Vector3).z - wa.z).length()
				var f := clampf((dh - mg) / flat_len, 0.0, 1.0)
				k *= f
				walled = true
				stats.walled = int(stats.get("walled", 0)) + 1
				p1 = _disp(sample(cs, c, tl, pk[1]).pos, yaw, k, hips_rest)
	var gy1 = _ray(s, P.global_transform * p1, ex)
	var gyx = _ray(s, P.global_transform * (p1 + Vector3(1.0, 0.0, 0.0)), ex)
	var gyz = _ray(s, P.global_transform * (p1 + Vector3(0.0, 0.0, 1.0)), ex)
	stats.rays_start = int(stats.rays_start) + 4   # gy0, gy1, gyx, gyz (the wall ray counts itself)
	var dy1: float = (float(gy1) - gw0) / ksc if gy1 != null else 0.0
	var g := {"t": [0.0, tl], "dy": [0.0, dy1]}
	var tilt := Quaternion.IDENTITY
	if gy1 != null and gyx != null and gyz != null:
		var up := Vector3(-(float(gyx) - float(gy1)) / ksc, 1.0, -(float(gyz) - float(gy1)) / ksc).normalized()   # the ground's normal in the P frame (P upright)
		var ang := minf(Vector3.UP.angle_to(up), deg_to_rad(num("max_tilt_deg", 30.0)))
		var ax := Vector3.UP.cross(up)
		if ax.length() > 0.001 and ang > 0.001:
			tilt = Quaternion(ax.normalized(), ang)
	var st := {"cs": cs, "c": c, "mirror": pk[1], "yaw": yaw, "k": k, "sc_h": sc_h, "nodes": nodes, "live_q": live_q, "live_hp": hips.position,
		"rest_q": rest_q, "hips_rest": hips_rest, "g": g, "tilt": tilt, "t": 0.0, "len": tl, "done": false, "kind": kind, "band": band, "speed": speed,
		"found": found, "start_w": hips.global_position, "ex": ex, "walled": walled}
	_st[s.get_instance_id()] = st
	stats.starts = int(stats.starts) + 1
	var bc: Dictionary = stats.by_clip
	var key := String(c.id) + ("_m" if bool(pk[1]) else "")
	bc[key] = int(bc.get(key, 0)) + 1
	stats.max_live = maxi(int(stats.max_live), live())
	s.set_meta("dc_clip", key)
	_apply(s, st, 0.0)
	return true


static var _rest := {}   ## scene path -> {joint name: Transform3D}: the rig's rest, read once from a fresh copy of the model's scene


## The rest local transforms of the clip's joints for this soldier's model: from a fresh copy of its scene when it has one (once per scene), else
## identity rotations (the r7 rig's rest) and the hips at the clip rig's x, z and the soldier's own hips_home height.
static func _rest_of(s: Node3D, cs: Dictionary) -> Dictionary:
	var model: Node = s.model
	var key := String(model.scene_file_path)
	if key != "" and _rest.has(key):
		return _rest[key]
	var out := {}
	if key != "" and ResourceLoader.exists(key):
		var ps = load(key)
		if ps is PackedScene:
			var inst: Node = (ps as PackedScene).instantiate()
			for j in cs.joints:
				var nd := inst.find_child(String(j), true, false) as Node3D
				if nd != null:
					out[String(j)] = nd.transform
			inst.free()
	if out.is_empty():
		var hy := float(s.get("hips_home")) if s.get("hips_home") != null else float(cs.hips_y)
		var hr: Array = (cs.get("rest_hips", [0.0, hy, 0.0]) as Array)
		for j in cs.joints:
			out[String(j)] = Transform3D.IDENTITY
		out["Hips"] = Transform3D(Basis.IDENTITY, Vector3(float(hr[0]), hy, float(hr[2])))
	if key != "":
		_rest[key] = out
	return out


## the hips position in the parent frame for a clip sample (displacement turned by the residual yaw and scaled by the speed; height scaled to this body)
static func _disp(pos: Vector3, yaw: float, k: float, hips_rest: Vector3) -> Vector3:
	var h := Vector2(pos.x, pos.z).rotated(-yaw) * k
	return Vector3(hips_rest.x + h.x, pos.y, hips_rest.z + h.y)


static func _ray(s: Node3D, at: Vector3, ex: Array):
	var w := s.get_world_3d()
	if w == null:
		return null
	var q := PhysicsRayQueryParameters3D.create(at + Vector3.UP * num("ray_up_m", 2.5), at + Vector3.DOWN * num("ray_down_m", 12.0), LAYER_WORLD, ex)
	var hit := w.direct_space_state.intersect_ray(q)
	return null if hit.is_empty() else float((hit.position as Vector3).y)


static func _ground_dy(st: Dictionary, t: float) -> float:
	var ts: Array = st.g.t
	var dy: Array = st.g.dy
	return lerpf(float(dy[0]), float(dy[1]), clampf(t / maxf(float(ts[1]), 0.001), 0.0, 1.0))


static func _apply(s: Node3D, st: Dictionary, t: float) -> void:
	var cs: Dictionary = st.cs
	var sm := sample(cs, st.c, t, st.mirror)
	var w_in := smoothstep(0.0, maxf(num("blend_in_s", 0.12), 0.001), t)
	var w_set := smoothstep(float(st.len) * num("tilt_from", 0.15), float(st.len) * num("tilt_to", 0.6), t)   # the corpse settles onto the ground's slope
	var nodes: Array = st.nodes
	var hips: Node3D = nodes[0]
	var hr: Vector3 = st.hips_rest
	var dl := _disp(sm.pos, st.yaw, st.k, hr)
	dl.y = dl.y * float(st.sc_h) + _ground_dy(st, t)
	# the body turns by the residual yaw over the first yaw_in_s (an impact twist), the path is turned all along; the corpse tilts onto the ground as it settles
	var yawq := Quaternion.IDENTITY.slerp(Quaternion(Vector3.UP, float(st.yaw)), smoothstep(0.0, maxf(num("yaw_in_s", 0.4), 0.001), t))
	var hq: Quaternion = Quaternion.IDENTITY.slerp(st.tilt as Quaternion, w_set) * yawq * (st.rest_q[0] as Quaternion) * (sm.hq as Quaternion)
	hq = (st.live_q[0] as Quaternion).slerp(hq, w_in)
	hips.quaternion = hq
	hips.position = (st.live_hp as Vector3).lerp(dl, w_in)
	var qs: Array = sm.q
	for i in qs.size():
		var nd = nodes[i + 1]
		if nd == null:
			continue
		var target: Quaternion = (st.rest_q[i + 1] as Quaternion) * (qs[i] as Quaternion)
		(nd as Node3D).quaternion = (st.live_q[i + 1] as Quaternion).slerp(target, w_in)


## soldier.gd _process (dead): plays the clip on the rendered frame. true = this module drew him (the caller returns); false = no clip, or settled.
static func render(s: Node3D, delta: float) -> bool:
	var st: Dictionary = _st.get(s.get_instance_id(), {})
	if st.is_empty() or bool(st.done):
		return false
	var t0 := Time.get_ticks_usec()
	var t: float = minf(float(st.t) + clampf(delta, 0.0, 0.1), float(st.len))
	st.t = t
	if control() == "perframe":   # RED: the per-frame ground ray the bake removed
		_ray(s, (st.nodes[0] as Node3D).global_position, st.ex)
		stats.rays_render = int(stats.rays_render) + 1
	_apply(s, st, t)
	if t >= float(st.len):
		st.done = true
		stats.ended = int(stats.ended) + 1
	stats.frames = int(stats.frames) + 1
	stats.usec = int(stats.usec) + (Time.get_ticks_usec() - t0)
	return true


## soldier.gd _tick_dead: true = a clip owns this body (the old topple is skipped). A soldier that is not processed (no motion layer) is drawn from here.
static func tick_dead(s: Node3D, dt: float) -> bool:
	var st: Dictionary = _st.get(s.get_instance_id(), {})
	if st.is_empty():
		return false
	if not s.is_processing() and not bool(st.done):
		render(s, dt)
	return true


## ---- SWEPT ram check (Costa 01:00Z via Claude1: "can a very fast ram miss?") ------------------------------------------------------------------
## ramkill.gd tests each soldier's POINT against the hull's footprint once per vehicle tick, and only in the footprint's front half. A hull that moves more
## than (front half + reach) in one tick can step over a soldier. This pass, called at the end of ramkill.step behind deathclips_v66, tests the footprint
## SWEPT back over the tick (straight line, the hull's own frame) and applies ramkill's own rule (same numbers, read from its json) to a soldier it crossed
## that the point test missed. Control "pointcheck" turns it off (red).

## true = local point l (the hull's frame, x/z only) was crossed by the hull's FRONT EDGE during this tick (the edge moved |back| along the travel) and is
## not a point ramkill's own test takes (in the footprint now, ahead of its centre). Along the travel t: front edge F now, so crossed = t in
## [F - |back| - reach, F + reach]; across it: inside the footprint's width + reach. A soldier walking behind a moving hull is never in that band.
static func swept_only(box: AABB, reach: float, back: Vector3, l: Vector3) -> bool:
	var d := Vector2(back.x, back.z).length()
	if d < 0.0001:
		return false
	var tv := Vector2(-back.x, -back.z) / d            # travel direction
	var nv := Vector2(-tv.y, tv.x)
	var tmin := INF
	var tmax := -INF
	var nmin := INF
	var nmax := -INF
	for cx in [box.position.x, box.end.x]:
		for cz in [box.position.z, box.end.z]:
			var p := Vector2(cx, cz)
			tmin = minf(tmin, p.dot(tv))
			tmax = maxf(tmax, p.dot(tv))
			nmin = minf(nmin, p.dot(nv))
			nmax = maxf(nmax, p.dot(nv))
	var lp := Vector2(l.x, l.z)
	var lt := lp.dot(tv)
	var ln := lp.dot(nv)
	if ln < nmin - reach or ln > nmax + reach:
		return false
	if lt < tmax - d - reach or lt > tmax + reach:
		return false
	var ct := (tmin + tmax) * 0.5
	var in_now := l.x >= box.position.x - reach and l.x <= box.end.x + reach and l.z >= box.position.z - reach and l.z <= box.end.z + reach
	return not (in_now and lt > ct)   # ramkill's own test takes those


static func sweep_rams(v, vel: Vector3, dt: float, soldiers: Array, team: String, box: AABB, reach: float, driver_id: int, g) -> void:
	if not on() or control() == "pointcheck":
		return
	var inv: Transform3D = v.global_transform.affine_inverse()
	var back: Vector3 = -(inv.basis * vel) * dt
	back.y = 0.0
	if back.length() < 0.05:
		return
	var RK = load("res://fps/v66/c1/ramkill.gd")
	var SD = load("res://fps/v59/seatdoor/door.gd")
	var cfg: Dictionary = RK.cfg()
	var speed := Vector2(vel.x, vel.z).length()
	var now: int = Engine.get_physics_frames()
	var centre: Vector3 = v.global_transform * box.get_center()
	var far := box.size.length() * 0.5 + 3.0 + back.length()
	stats.swept_checks = int(stats.swept_checks) + 1
	for s in soldiers:
		if not is_instance_valid(s) or not s.alive or s.global_position.distance_squared_to(centre) > far * far:
			continue
		if SD.seat_of(g, s).get("host") != null:
			continue
		var l: Vector3 = inv * (s.global_position as Vector3)
		if l.y < box.position.y - 4.5 or l.y > box.position.y + 1.6:
			continue
		if not swept_only(box, reach, back, l):
			continue
		if now - int(s.get_meta("c1_rammed", -10000)) < int(float(cfg.get("again_s", 0.8)) * 60.0):
			continue
		s.set_meta("c1_rammed", now)
		var enemy := String(s.team) != team
		if not enemy:
			continue
		note_ram(s, vel, v)
		var rg = load("res://fps/v66/ramgate/ramgate.gd") if ResourceLoader.exists("res://fps/v66/ramgate/ramgate.gd") else null   # RAMGATE
		var gated: bool = rg != null and rg.on()
		var dec: String = String(rg.for_soldier(v, s, speed, true, cfg).act) if gated else ""
		if gated and dec == "none":
			continue
		if (gated and dec == "kill") or (not gated and float(v.mass) >= float(cfg.get("heavy_mass", 2500.0)) and speed >= float(cfg.get("kill_mps", 5.0))):
			s.take_damage(100000.0, "torso", centre, driver_id, "ram")
			RK.stats.kills += 1
			stats.swept_kills = int(stats.swept_kills) + 1
		else:
			s.take_damage((rg.hurt_amount(v, s, speed, cfg) if gated else float(cfg.get("hurt_per_mps", 12.0)) * speed), "torso", centre, driver_id, "ram")
			RK.stats.hurts += 1
			stats.swept_hurts = int(stats.swept_hurts) + 1
