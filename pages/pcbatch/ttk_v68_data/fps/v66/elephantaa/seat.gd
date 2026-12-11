## J-20261128-90 r4 ELEPHANTAA seat (route B, Claude1 30 Nov 19:15Z): the AA missile pod's own small seat body on the deployed Elephant's roof.
##   - Placed when the Elephant reaches DEPLOYED (deploy.gd tick -> sync), at the roof mount (model empty AA_MOUNT wins over data/v66/elephantaa.json).
##     A StaticBody3D: it never moves (a deployed Elephant does not move), it is a collision exception of the Elephant (no push between the two).
##   - When STOWING starts (or it is wrecked): whoever sits in it is put out onto the roof (Claude1 condition 1), then it is freed.
##     The player leaves through the seat door like any seat (exit spots on the roof); if that is refused, he is released and set on the first roof spot.
##   - Hits on it count on the Elephant (condition 2): it carries meta dmgzone_host = the Elephant, dmgzone = "ROOF"; vehdmg_v58's two round doors map it
##     (host_of, one hook line each). So it is never a separate free target.
##   - The player boards it with E (the one E list, prio 23; seatdoor_v59). Seated: his own first-person view at the pod, mouse look, LMB = the trigger,
##     the message line shows the pod's state (pod.hud()). The pod (pod.gd) locks only flying enemies and fires guided salvos.
##   - Missile look (condition 3): the VEHSWEEP missile body (fps/v66/vehsweep/missiles.gd _body(): a real 3D body, an exhaust cone and a smoke trail of
##     camera-facing puffs, readable from behind), the game's own impact effect on a burst. No new art, no sound.
##   - A Trooper in the seat: step 3 (the crew manager's seat data for a non-vehicle host); see the job README.
## Red controls (REACH_ELEPHANTAA_CONTROL): noseat (never placed), noeject (freed with the gunner still in it: EAA-EJECT must FAIL), nozone (hits on the
## seat are not passed to the Elephant: EAA-ZONE must FAIL); pod.gd's anyteam / noair / noguide apply too. Fiction: a video game.
extends StaticBody3D

const Pod := preload("res://fps/v66/elephantaa/pod.gd")
const META := "elephantaa_v66_seat"

static var stats := {"placed": 0, "freed": 0, "boarded": 0, "ejected": 0, "eject_forced": 0, "zone_hits": 0, "fx_missing": 0}

var kind := "AAPOD"
var display_name := "AA missile pod"
var actor_id := "elephant_aa"
var occupied := false
var crew_v58 = null
var inspection_frozen := false
var board_anchor := Vector3(0, 0, 1.8)
var exit_candidates: Array = []
var seat_anchor: Marker3D
var tuning := {"cameraLength": 0.1, "cameraHeight": 1.5}
var game: Node = null
var host: Node3D = null
var pod
var cam: Camera3D
var yaw := 0.0
var pitch := 0.35
var _fx: Node3D = null
var _vis: Array = []         ## [missile dict, node]


static func _seatcfg() -> Dictionary:
	return Pod.doc().get("seat", {})


static func _v3(a, d: Vector3) -> Vector3:
	return Vector3(float(a[0]), float(a[1]), float(a[2])) if a is Array and (a as Array).size() >= 3 else d


## deploy.gd tick, every tick, after the state step (one hook line, tools/patch_elephantaa_v66.py).
static func sync(v: Node, state: String) -> void:
	if not Pod.on():
		return
	var want: bool = state == "deployed" and Pod.control() != "noseat"
	var have = of(v)
	if want and have == null:
		_place(v)
	elif have != null and not want:
		remove(v)


static func of(v: Node):
	if v == null or not v.has_meta(META):
		return null
	var s = v.get_meta(META)
	return s if s != null and is_instance_valid(s) else null


## vehdmg_v58 player_round / soldier_round (hook line): a round that met the AA seat counts on its Elephant.
static func host_of(col: Object) -> Object:
	if col != null and is_instance_valid(col) and col.has_meta("dmgzone_host") and Pod.control() != "nozone":
		var h = col.get_meta("dmgzone_host")
		if h != null and is_instance_valid(h):
			stats.zone_hits += 1
			return h
	return col


static func _place(v: Node) -> void:
	var vn := v as Node3D
	var g = v.get("game")
	if vn.get_parent() == null or g == null:
		return
	var s = load("res://fps/v66/elephantaa/seat.gd").new()
	s.game = g
	s.host = vn
	vn.get_parent().add_child(s)
	var astra = v.get("astra")
	var empty: Node3D = (astra as Node3D).find_child("AA_MOUNT", true, false) as Node3D if astra is Node3D else null
	var at: Vector3 = empty.global_position if empty != null else vn.to_global(_v3(Pod.doc().get("mount"), Vector3(0, 9.5, 3)))
	s.global_transform = Transform3D(vn.global_basis.orthonormalized(), at)
	s._build()
	v.set_meta(META, s)
	stats.placed += 1


static func remove(v: Node) -> void:
	var s = of(v)
	if s != null:
		if Pod.control() != "noeject":
			s.eject_all()
		s._clear_fx()
		s.queue_free()
		stats.freed += 1
	if v.has_meta(META):
		v.remove_meta(META)


func _build() -> void:
	var c := _seatcfg()
	name = "ElephantAA"
	collision_layer = int(host.get("collision_layer")) if host is CollisionObject3D else 4
	collision_mask = 0
	set_meta("dmgzone_host", host)
	set_meta("dmgzone", "ROOF")
	if host is PhysicsBody3D:
		(host as PhysicsBody3D).add_collision_exception_with(self)
	var cs := CollisionShape3D.new()
	var bx := BoxShape3D.new()
	bx.size = _v3(c.get("box"), Vector3(2.2, 1.6, 2.2))
	cs.shape = bx
	cs.position = Vector3(0, bx.size.y * 0.5, 0)
	add_child(cs)
	board_anchor = _v3(c.get("board_anchor"), board_anchor)
	exit_candidates = []
	for e in c.get("exit_candidates", [[2.6, 0.2, 0.0]]):
		exit_candidates.append(_v3(e, Vector3(2.6, 0.2, 0)))
	seat_anchor = Marker3D.new()
	seat_anchor.name = "AASeat"
	seat_anchor.position = _v3(c.get("seat_anchor"), Vector3(0, 0.9, 0))
	add_child(seat_anchor)
	cam = Camera3D.new()
	cam.name = "AAEye"
	cam.position = _v3(c.get("eye"), Vector3(0, 1.5, 0))
	cam.far = 4000.0
	add_child(cam)
	pod = Pod.new("unsc")
	pod.exclude = [get_rid()] + ([(host as CollisionObject3D).get_rid()] if host is CollisionObject3D else [])
	pod.on_hit = Callable(self, "_on_hit")
	var ms = load("res://fps/v66/vehsweep/missiles.gd") if ResourceLoader.exists("res://fps/v66/vehsweep/missiles.gd") else null
	if ms != null:
		_fx = ms.new()
		_fx.name = "AAMissileFx"
		get_parent().add_child(_fx)
	else:
		stats.fx_missing += 1
	var UseList = load("res://fps/v59/seatdoor/use_list.gd")
	UseList.add(func(gm): return load("res://fps/v66/elephantaa/seat.gd").use_entries(gm), "elephantaa_v66")


## The E list entry (prio 23, after the vehicles and the gunnery chairs): man the nearest AA pod in reach.
static func use_entries(gm) -> Array:
	if gm == null or gm.get("possession") == null or String(gm.possession.mode) != "ON_FOOT" or gm.get("player") == null:
		return []
	var reach := float(_seatcfg().get("board_reach_m", 3.0))
	for v in gm.get("veh58") if gm.get("veh58") != null else []:
		var s = of(v)
		if s == null or s.occupied:
			continue
		if (gm.player.global_position as Vector3).distance_to(s.to_global(s.board_anchor)) < reach:
			return [{"id": "elephantaa", "prio": 23, "kind": "tap", "prompt": "E · Man the AA missile pod", "act": func(): return s.board_player()}]
	return []


func board_player() -> bool:
	var Door = load("res://fps/v59/seatdoor/door.gd")
	var ok: bool
	if Door.on() and not Door.inside(game.player):
		ok = bool(Door.enter(game, game.player, self).ok)
	else:
		ok = bool(game.possession.enter(self, false))
	if ok:
		stats.boarded += 1
		yaw = 0.0
		pitch = 0.35
		cam.make_current()
	return ok


## Condition 1: everyone out onto the roof. The player leaves through the seat door like any seat; refused (no clear spot) = released and set on a roof spot.
func eject_all() -> void:
	if game == null or game.get("possession") == null or game.possession.seat != self:
		occupied = false
		return
	var Door = load("res://fps/v59/seatdoor/door.gd")
	var ok: bool = bool(Door.exit(game, game.player, "eject").ok) if Door.on() else bool(game.possession.exit_vehicle())
	if not ok:
		game.possession.release()
		var spot := to_global(exit_candidates[0] if not exit_candidates.is_empty() else Vector3(2.6, 0.2, 0))
		var q := PhysicsRayQueryParameters3D.create(spot + Vector3.UP * 3.0, spot + Vector3.DOWN * 6.0, 1 | 4)
		q.exclude = [get_rid(), game.player.get_rid()]
		var h := get_world_3d().direct_space_state.intersect_ray(q)
		game.player.global_position = (h.position as Vector3) + Vector3.UP * 0.05 if not h.is_empty() else spot
		game.player.velocity = Vector3.ZERO
		stats.eject_forced += 1
	occupied = false
	stats.ejected += 1


func can_exit() -> bool:
	return true


func stop() -> void:
	pass


func safe_reset(_player) -> bool:
	return true


func set_paused(_value: bool) -> void:
	pass


func _unhandled_input(event: InputEvent) -> void:
	if game == null or game.possession.seat != self or not (event is InputEventMouseMotion):
		return
	var sens: float = float(game.get("sensitivity")) if game.get("sensitivity") != null else 0.002
	yaw -= (event as InputEventMouseMotion).relative.x * sens
	pitch = clampf(pitch - (event as InputEventMouseMotion).relative.y * sens * (-1.0 if bool(game.get("invert")) else 1.0), -0.1, 1.45)


## The gunner's aim (world direction): yaw about the Elephant's up from its forward, pitch up from level.
func aim_dir() -> Vector3:
	var b := global_basis.orthonormalized() * Basis(Vector3.UP, yaw) * Basis(Vector3.RIGHT, pitch)
	return -b.z


func _physics_process(dt: float) -> void:
	if game == null or pod == null or bool(game.get("paused")):
		return
	var seated: bool = game.possession.seat == self
	var trig := false
	if seated:
		var cmd: Dictionary = game.test_command if bool(game.get("qa_mode")) else load("res://fps/systems/input_router.gd").command(false)
		trig = bool(cmd.get("fire", false))
		if cmd.has("aa_aim"):   # gauge only: a probe aims by a world direction
			var a: Vector3 = (cmd.aa_aim as Vector3).normalized()
			var la: Vector3 = global_basis.orthonormalized().inverse() * a
			yaw = atan2(-la.x, -la.z)
			pitch = asin(clampf(la.y, -1.0, 1.0))
		if cam != null:
			cam.global_transform = Transform3D(Basis.looking_at(aim_dir(), Vector3.UP), cam.global_position)
			if not cam.current:
				cam.make_current()
		game.possession.message = pod.hud()
	var cands: Array = []
	for v in game.get("vehicles") if game.get("vehicles") != null else []:
		if v != null and is_instance_valid(v):
			cands.append(v)
	for n in get_tree().get_nodes_in_group("aa_target"):
		cands.append(n)
	var origin := cam.global_position if cam != null else global_position
	pod.tick(dt, origin, aim_dir(), trig, cands, get_world_3d().direct_space_state)
	_sync_fx()


func _on_hit(tgt: Node3D, dmg: float) -> void:
	var A = load("res://fps/v66/crash/airdmg.gd") if ResourceLoader.exists("res://fps/v66/crash/airdmg.gd") else null
	if A != null and A.on() and A.is_craft(tgt):
		A.damage(game, tgt, dmg, "missile", {"team": "unsc", "id": -1000 if occupied else -2101, "label": "AA missile"})
	elif tgt.has_method("aa_damage"):
		tgt.aa_damage(dmg)
	else:
		tgt.set_meta("aa_hits", int(tgt.get_meta("aa_hits", 0)) + 1)


## The missiles' look: one VEHSWEEP missile body per live pod missile; a gone missile bursts with the game's impact effect.
func _sync_fx() -> void:
	if _fx == null:
		return
	var live: Array = []
	for m in pod.missiles:
		if not m.has("vis"):
			var n: Node3D = _fx.call("_body")
			_fx.add_child(n)
			m["vis"] = n
		var node: Node3D = m.vis
		if is_instance_valid(node):
			node.global_position = m.p
			var dv: Vector3 = (m.v as Vector3).normalized()
			if dv.length_squared() > 0.5:
				node.look_at(node.global_position + dv, Vector3.UP if absf(dv.y) < 0.98 else Vector3.FORWARD)
		live.append(node)
	var keep: Array = []
	for node in _vis:
		if live.has(node):
			keep.append(node)
		elif is_instance_valid(node):
			if game.get("fx") != null:
				game.fx.impact((node as Node3D).global_position, Vector3.UP, false, false, 0.8)
			(node as Node3D).queue_free()
	for node in live:
		if not keep.has(node):
			keep.append(node)
	_vis = keep


func _clear_fx() -> void:
	for node in _vis:
		if is_instance_valid(node):
			(node as Node3D).queue_free()
	_vis.clear()
	if _fx != null and is_instance_valid(_fx):
		_fx.queue_free()
