## V65 lane VFX2 (S-2026-11-25-V65): the calls the vehicle code (fps/v58/vehicle_v58.gd) and the craft gun code (fps/systems/combat.gd) make into the effect host.
## Everything here is fiction (a video game). Each function returns "handled" so the caller skips V64's own muzzle / bolt / impact / sound for that shot (the shot is drawn
## and heard once). Off, or a package missing, or a shot the host refuses: it returns false / empty and V64's effect plays exactly as before.
## Views (Rule 10): every body in every view that fires the vehicle's gun (driver, gunner, the NPC seat) goes through the same vehicle _fire / _launch_shell, and every craft
## gun through combat.fire_aircraft: first person and the commander's 3D view alike. No input, key, menu or save of its own.
extends RefCounted

const Host := preload("res://fps/v65/vfx2/host.gd")
const L := preload("res://fps/v65/vfx2/loader.gd")
const FireSndV68 := preload("res://fps/v68/firesnd/firesnd.gd")   # V68 FARSHELL (farshell_v68): far shells land in the package too
const BoltSpeed := preload("res://fps/v65/vfx2/boltspeed.gd")   # J-20261128-80: bolt velocity = vehicle velocity + muzzle speed


static func _row(table: String, id: String) -> Dictionary:
	return (L.value(table, {}) as Dictionary).get(id, {})


# ---- vehicles -------------------------------------------------------------------------------------------------------------------------------------

## A hitscan vehicle gun (the Ghost's twin bolts). end / h = where the game's ray ended and what it hit ({} = nothing). True = the package draws it.
static func vehicle_gun(veh: Node3D, xf: Transform3D, fwd: Vector3, end: Vector3, h: Dictionary) -> bool:
	var id := Host.vehicle_effect(String(veh.actor_id))
	if id == "" or Host.api_of(id) != "cov":
		return false
	var host := Host.host(veh)
	var o := xf.origin
	var mps := float(_row("vehicles", String(veh.actor_id)).get("bolt_mps", 700.0))
	if veh.has_method("vg66_bolt_mps") and float(veh.vg66_bolt_mps()) > 0.0:   # VULGHOST (ghostfix_v66): the Ghost's slower, visible bolt
		mps = float(veh.vg66_bolt_mps())
	if BoltSpeed.on() and not (veh.has_method("vg66_bolt_mps") and float(veh.vg66_bolt_mps()) > 0.0):   # J-80: muzzle speed + the vehicle's own speed along the shot (VULGHOST's Ghost bolt wins when it is on)
		mps = BoltSpeed.speed_along(end - o, BoltSpeed.body_velocity(veh))
	var flight := o.distance_to(end) / maxf(mps, 1.0)
	var hit := not h.is_empty()
	var n: Vector3 = h.normal if hit else Vector3.UP
	var hd: Dictionary = host.cov_shot(id, o, fwd, end, n, flight, hit, n.y > 0.7, true)
	return not hd.is_empty()


## A shell the game has just launched (the Scorpion's, the Wraith's). dir / speed = its launch; the host draws the package's muzzle, flight and impact from the arc the
## game steps (a prediction), and the real landing moves the package's contact (land()). Returns the handle ({} = V64 draws it).
static func vehicle_shell(veh: Node3D, xf: Transform3D, dir: Vector3, speed: float, bore: int) -> Dictionary:
	var id := Host.vehicle_effect(String(veh.actor_id))
	var cl_id: String = load("res://fps/v66/cobralock/lock.gd").effect_id(veh)   # V66 COBRALOCK: the mobile twins / the lockdown railgun package
	if cl_id != "" and Host.package_scene(cl_id) != "":
		id = cl_id
	if id == "":
		return {}
	var cfg: Dictionary = veh.rounds_cfg
	var pr: Dictionary = FireSndV68.predict(veh, xf.origin, dir * speed, float(cfg.get("gravity", 9.8)), float(cfg.get("life", 9.0)))   # V68 FARSHELL: off = Host.predict_arc on veh._ray exactly; on = it also finds the desert ground past the streamed collision
	if not pr.hit and Host.api_of(id) == "u3" and cl_id != "":   # V66 COBRALOCK: a round that lands nowhere inside its life (a shot at the horizon) is still drawn, to where it ends
		pr["normal"] = Vector3.UP
	elif not pr.hit:
		return {}   # a shell that lands nowhere: V64's own effect (the package always lands)
	var host := Host.host(veh)
	if Host.api_of(id) == "u3":   # V66 COBRALOCK (the WFXDES lane's u3 carrier): bore = the package's socket; armour = the round meets a vehicle (the package's metal contact, R4)
		var armour := false
		if pr.hit:
			var hh: Dictionary = veh._ray(xf.origin, (pr.pos as Vector3) + dir.normalized() * 0.6)
			armour = not hh.is_empty() and load("res://fps/v58/vehdmg_v58.gd").is_vehicle(hh.get("collider"))
		return host.u3_shot(veh, id, xf, dir, pr.pos, pr.normal, float(pr.t), bore, armour)
	if Host.api_of(id) == "tank":
		var row := _row("vehicles", String(veh.actor_id))
		var susp: Array = []
		for i in range(1, 5):
			var n := veh.astra.find_child("SUSPENSION_%d" % i, true, false) as Node3D
			susp.append(n.global_position if n != null else veh.astra.global_position)
		var bn: Node3D = veh.barrel_node
		return host.tank_shot(veh, id, row.get("muzzles", ["MUZZLE"]), bore, veh.astra.global_transform, bn.global_position if bn != null else xf.origin, susp, xf, dir, pr.pos, pr.normal, float(pr.t))
	return host.cov_shot(id, load("res://fps/v66/c1/wraithfx.gd").muzzle_origin(veh, xf.origin, dir), dir, pr.pos, pr.normal, float(pr.t), true, (pr.normal as Vector3).y > 0.7, false, FireSndV68.cov_fire_gain(veh))   # V68 FARSHELL: your own Wraith/Revenant boom at full gain (off: -1 = the host's own gain)   # CLAUDE1 #62 (wraithfx_v66): the flash card clear of the barrel


## The scorch. Decal nodes (the packages' own) do not draw under gl_compatibility (Godot's Compatibility renderer has no Decal), so the ground / skin mark is V64's depth-projected
## decal (fps/v64/wfx/impact3d.gd: 12 s on the ground, 20 s on a vehicle's skin, slow smooth fade, capped): the same call effects.gd impact() makes. Costa 24 Nov: "slow decal fade".
static func scorch(game_fx: Node3D, at: Vector3, normal: Vector3, plasma: bool, k := 1.0) -> void:
	if game_fx == null or L.control() == "nodecal":
		return
	var W = load("res://fps/v64/wfx/impact3d.gd")
	if W.on():
		W._add_decal(game_fx, W._st(game_fx), at, normal, plasma, k)


static func land(veh: Node, hd: Dictionary, at: Vector3, normal: Vector3) -> void:
	if not hd.is_empty():
		Host.host(veh).land(hd, at, normal, normal.y > 0.7)
		scorch(veh.game.fx if veh.get("game") != null else null, at, normal, String(veh.actor_id) == "wraith")


static func cancel(veh: Node, hd: Dictionary) -> void:
	if not hd.is_empty():
		Host.host(veh).cancel(hd)


# ---- craft (Banshee, Seraph) ------------------------------------------------------------------------------------------------------------------------

## The sockets of a craft gun in world space, along its own forward (-Z): [{"origin": Vector3}]. The Banshee: DERIVED from the BANFX offsets in the model's own frame
## (data: craft.banshee.sockets_local_m; bow +Z); the Seraph: the pod Muzzle origins the caller already has (pods).
static func craft_sockets(craft: Node3D, row_id: String, pods: Array, standin: String = "") -> Array:
	var out: Array = []
	if row_id == "seraph":
		if L.control() == "inhull":
			return [craft.global_position, craft.global_position]
		for pp in pods:
			out.append((pp as Transform3D).origin)
		return out
	var row: Dictionary = _row("craft", row_id)
	var locals: Array = row.get("sockets_local_m", [])
	if standin != "":
		locals = (_row("standin", standin) as Dictionary).get("sockets_local_m", [])
	var fwd: Vector3 = -craft.global_basis.z.normalized()
	if L.control() == "inhull":   # gauge control: the socket planted at the hull's centre (inside the hull)
		return [craft.global_position]
	var model: Node3D = craft.get("model") as Node3D
	var hull := _hull(craft)   # {"nose": metres ahead of the craft's origin, "yc": the hull's centre height}, measured from the visible meshes in the craft's own frame
	var inset := float(row.get("bow_inset_m", 0.886))
	for l in locals:
		var v := Vector3(float(l[0]), float(l[1]), float(l[2]))
		var w: Vector3
		if standin == "" and not hull.is_empty():
			# DERIVED: the BANFX emitters sit 0.886 m behind the review hull's nose tip (2.54 - 1.654) and 0.142 m below its centre line; the game's hull is measured, not assumed
			w = craft.global_transform * Vector3(v.x, float(hull.yc) + v.y, -(float(hull.nose) - inset))
		else:
			w = craft.global_transform * Vector3(v.x, v.y, -v.z)
		out.append(w)
	return out


## The hull's nose and centre height in the craft's own frame (forward = -Z), from its visible meshes' bounds, measured once.
static func _hull(craft: Node3D) -> Dictionary:
	if craft.has_meta("vfx2_hull"):
		return craft.get_meta("vfx2_hull")
	var model: Node3D = craft.get("model") as Node3D
	if model == null:
		return {}
	var nose := -INF
	var ymin := INF
	var ymax := -INF
	var inv := craft.global_transform.affine_inverse()
	var stack: Array = [model]
	while not stack.is_empty():
		var n: Node = stack.pop_back()
		for c in n.get_children():
			stack.append(c)
		if n is MeshInstance3D and (n as MeshInstance3D).mesh != null and (n as Node3D).is_visible_in_tree():
			var bb: AABB = (inv * (n as Node3D).global_transform) * (n as MeshInstance3D).get_aabb()
			nose = maxf(nose, -bb.position.z)
			ymin = minf(ymin, bb.position.y)
			ymax = maxf(ymax, bb.end.y)
	var r: Dictionary = {} if nose == -INF else {"nose": nose, "yc": (ymin + ymax) * 0.5}
	craft.set_meta("vfx2_hull", r)
	return r


## Start the cosmetic shots for one trigger pull of a craft main gun. pose = the sim projectile's launch (its -Z the way it flies); pods = the Seraph's pod muzzle poses.
## Returns the handles (one per socket); empty = V64 draws it. The caller carries them on the projectile and calls craft_land / craft_cancel.
static func craft_shots(craft: Node3D, ray: Callable, pose: Transform3D, pods: Array) -> Array:
	var aid := String(craft.actor_id)
	var row_id := "seraph" if aid == "seraph" else ("banshee" if (aid == "banshee" or aid == "space_banshee") else "")
	if row_id == "":
		return []
	var id := Host.craft_effect(row_id)
	if id == "":
		return []
	if row_id == "seraph" and pods.is_empty():
		return []
	var dir: Vector3 = -pose.basis.z.normalized()
	var socks := craft_sockets(craft, row_id, pods)
	if socks.is_empty():
		return []
	var host := Host.host(craft)
	var speed := float(_row("craft", row_id).get("bolt_mps", 1800.0))
	if BoltSpeed.on():   # J-80: the craft's velocity + the muzzle speed along the bore (the same vector combat.gd gives the sim bolt)
		var bv := BoltSpeed.velocity(dir, BoltSpeed.body_velocity(craft))
		speed = bv.length()
		dir = bv / speed
	var out: Array = []
	for o in socks:
		var pr := Host.predict_line(ray, o, dir, minf(speed * 3.0, 4000.0))
		var hd: Dictionary = host.cov_shot(id, o, dir, pr.pos, pr.normal, float(pr.dist) / maxf(speed, 1.0), pr.hit, (pr.normal as Vector3).y > 0.7)
		if not hd.is_empty():
			out.append(hd)
	return out


static func craft_land(combat: Node, handles: Array, at: Vector3, normal: Vector3) -> void:
	var host := Host.host(combat)
	for hd in handles:
		host.land(hd, at, normal, normal.y > 0.7)
	if not handles.is_empty():
		scorch(combat.game.fx, at, normal, true, float(load("res://fps/v64/wfx/impact3d.gd").craft_scale()))


static func craft_cancel(craft: Node, handles: Array) -> void:
	var host := Host.host(craft)
	for hd in handles:
		host.cancel(hd)
