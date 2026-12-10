## V68 BULLTRACK treadroll_v68: the Bull's tread bands and road wheels roll with each pod's ground speed. Fiction: a video game.
## Cause: veh_treads_v58 moves TreadShoe* nodes; the R5 Bull (Scorpion_R5.glb) has none, so vd_pods stayed empty and nothing moved. R5 carries its own
## drive rig instead (Astra's "Track drive" clip): TREAD_n meshes with blend shapes "Tread travel 1-4" (target k = the band moved (k+1) x step; bottom run
## rearward, top run forward) and WHEEL_n_m nodes (v2: the Rhino, Grizzly and Wolverine R5 name theirs TRACK_*) under the same SUSPENSION_n pod that turn about their own X.
extends RefCounted

const L := preload("res://fps/v68/bulltrack/loader.gd")
const META := "treadroll_v68"
static var ticks := 0   ## gauge counter


static func build(veh: Node) -> void:
	if not L.flag("treadroll_v68") or veh.get("astra") == null:
		return
	var pods: Array = []
	var stack: Array = [veh.astra]
	while not stack.is_empty():
		var c: Node = stack.pop_back()
		for k in c.get_children():
			stack.append(k)
		if c is MeshInstance3D and (String(c.name).begins_with("TREAD") or String(c.name).begins_with("TRACK")) and (c as MeshInstance3D).mesh != null and (c as MeshInstance3D).mesh.get_blend_shape_count() >= 4:
			var pod: Node = c.get_parent()
			var wheels: Array = []
			for w in pod.get_children():
				if w is Node3D and String(w.name).begins_with("WHEEL"):
					var r: float = float(L.value("wheel_radius_m", 0.0))
					if r <= 0.0:
						r = _radius(w as Node3D)
					wheels.append({"node": w, "basis": (w as Node3D).basis, "r": maxf(r, 0.1)})
			pods.append({"tread": c, "wheels": wheels, "s": 0.0, "v": 0.0})
	if not pods.is_empty():
		veh.set_meta(META, pods)


static func _radius(w: Node3D) -> float:
	var best := 0.0
	for m in [w] + w.find_children("*", "MeshInstance3D", true, false):
		if m is MeshInstance3D and (m as MeshInstance3D).mesh != null:
			best = maxf(best, (m as MeshInstance3D).mesh.get_aabb().size.y * 0.5)
	return best if best > 0.0 else 0.42


static func tick(veh: Node, dt: float) -> void:
	if not veh.has_meta(META):
		return
	ticks += 1
	# v3 (Costa 10 Dec 11:56Z, V68_2: "I'm paused right now and the tank treads are still moving"): the game's pause stops the physics server (merged world) but not
	# this render-side tick, and linear_velocity keeps its last value, so the bands kept rolling. Paused: hold still. Red control "nopause" = the old behaviour.
	if L.control() != "nopause" and (bool(veh.get("paused")) or veh.get_tree().paused):
		return
	var frozen: bool = L.control() == "frozen"
	var step: float = float((L.value("tread_step_by_actor", {}) as Dictionary).get(String(veh.row.get("id", "")), L.value("tread_step_m", 0.0687)))
	var pitch: float = step * 5.0
	var fwd: Vector3 = -(veh as Node3D).global_basis.z   # the body's nose is -Z
	var lv: Vector3 = veh.linear_velocity
	var av: Vector3 = veh.angular_velocity
	var o: Vector3 = (veh as Node3D).global_position
	for pod in veh.get_meta(META):
		var tr: MeshInstance3D = pod.tread
		if not is_instance_valid(tr):
			continue
		var v: float = (lv + av.cross(tr.global_position - o)).dot(fwd)
		pod.v = v
		if frozen:
			continue
		pod.s = float(pod.s) + v * dt
		# band: blend between neighbouring travel targets; the fifth step runs from 4 x step to one pitch (= the rest pose) as a small negative on target 1
		var x: float = fposmod(float(pod.s), pitch) / step
		var i: int = mini(int(floor(x)), 4)
		var f: float = x - float(i)
		var w := [0.0, 0.0, 0.0, 0.0]
		if i == 0:
			w[0] = f
		elif i < 4:
			w[i - 1] = 1.0 - f
			w[i] = f
		else:
			w[0] = -(1.0 - f)
		for k in 4:
			tr.set_blend_shape_value(k, w[k])
		for wh in pod.wheels:
			var n: Node3D = wh.node
			if is_instance_valid(n):
				n.basis = (wh.basis as Basis) * Basis(Vector3.RIGHT, -float(pod.s) / float(wh.r))


## gauge sensor: [{s, v, w: [4 weights], wheel_angle}] per pod
static func probe(veh: Node) -> Array:
	var out: Array = []
	if not veh.has_meta(META):
		return out
	for pod in veh.get_meta(META):
		var tr: MeshInstance3D = pod.tread
		var ws: Array = []
		for k in 4:
			ws.append(tr.get_blend_shape_value(k))
		var ang := 0.0
		if not (pod.wheels as Array).is_empty():
			var wh = pod.wheels[0]
			var rel: Basis = (wh.basis as Basis).inverse() * (wh.node as Node3D).basis
			ang = rel.get_euler().x
		out.append({"s": pod.s, "v": pod.v, "w": ws, "wheel_angle": ang, "wheels": (pod.wheels as Array).size()})
	return out
