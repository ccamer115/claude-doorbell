## V68 ENGGLOW (engglow_sockets_v68, Claude2 7 Dec 2026; Claude1 03:59Z): engine glows on the model's own nozzle nodes. Fiction: a video game.
## Cause (measured on the Trebuchet E2, 7 Dec): the glows sat at rest-pose points on the craft BODY, while the MODEL leans (vehsweep tilt), is drawn
## interpolated and turns its pivots, so in flight the drawn nozzle and its glow were 0.3-2.7 m apart on every craft (T1 2.67 m, old Vulture 1.4-1.65 m).
## socket(): the model's FX_THRUST* node nearest a glow's rest point (craft metres, parked); flow(): the glow's rest direction in that node's own frame,
## so the glow keeps pointing the way it did at rest and then turns with the node. The registry (register / glows) is bookkeeping for the gauge, kept
## whether the switch is on or off (it changes nothing drawn).
extends RefCounted

const DATA := "res://data/v68/engglow.json"
static var _d = null
static var _flag = null
static var glows: Array = []   ## [{craft, node, flow (node-local), system}] every engine glow built this session (the gauge's list)


static func data() -> Dictionary:
	if _d == null:
		var d = JSON.parse_string(FileAccess.get_file_as_string(DATA)) if FileAccess.file_exists(DATA) else null
		_d = d if d is Dictionary else {}
	return _d


static func on() -> bool:
	if _flag == null:
		var env := OS.get_environment("REACH_ENGGLOW_SOCKETS_V68").to_lower()
		_flag = true if env == "on" else false if env == "off" else bool((data().get("flags", {}) as Dictionary).get("engglow_sockets_v68", false))
	return bool(_flag)


## OLDMODEL put-back
static func force_v66() -> void:
	_flag = false


static func reset() -> void:
	_flag = null
	_d = null


## The model's FX_THRUST* node nearest rest (craft metres), within values.match_m; null when the model has none there. Call while the craft is parked.
static func socket(craft, rest: Vector3) -> Node3D:
	var m = craft.get("model") if craft != null else null
	if not (m is Node3D) or not is_instance_valid(m):
		return null
	var best: Node3D = null
	var bd := float((data().get("values", {}) as Dictionary).get("match_m", 0.75))
	for n in (m as Node).find_children("FX_THRUST*", "Node3D", true, false):
		var d: float = (craft as Node3D).to_local((n as Node3D).global_position).distance_to(rest)
		if d <= bd:
			bd = d
			best = n
	return best


## A glow's rest flow direction (world, now) expressed in the socket's own frame: it then turns with the socket.
static func flow(sock: Node3D, world_dir: Vector3) -> Vector3:
	return (sock.global_basis.orthonormalized().inverse() * world_dir).normalized()


## ENGSOCK_3CRAFT (7 Dec): true for a craft whose FX_THRUST nodes carry the exhaust as their own +Z (values.socket_z_craft, the Falcon); its glow then
## points along the node's +Z instead of keeping its aft-at-rest direction (its rest pose is hover, nacelles down).
static func socket_z(craft) -> bool:
	return craft != null and ((data().get("values", {}) as Dictionary).get("socket_z_craft", []) as Array).has(String(craft.get("actor_id")))


## A basis whose +Z is dir (world), for a glow drawn along +Z.
static func basis_z(dir: Vector3) -> Basis:
	var z := dir.normalized()
	var up := Vector3.UP if absf(z.dot(Vector3.UP)) < 0.97 else Vector3.RIGHT
	var x := up.cross(z).normalized()
	return Basis(x, z.cross(x).normalized(), z)


static func register(craft, node: Node3D, flow_local: Vector3, system: String) -> void:
	for i in range(glows.size() - 1, -1, -1):
		if not is_instance_valid(glows[i].node):
			glows.remove_at(i)
	glows.append({"craft": craft, "node": node, "flow": flow_local, "system": system})
