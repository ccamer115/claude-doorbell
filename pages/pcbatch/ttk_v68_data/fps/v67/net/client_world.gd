## NET_V67 (J-125): THE JOINER'S SOLDIERS. With net_v67=join, demo.gd takes this node where it would build the soldiers' director: the joiner runs no
## soldier AI and spawns nobody (the host's sim is the only one). Every soldier and the other players are PROXIES: the game's own soldier body
## (fps/merge02/soldier.gd, net_proxy = true: no brain, no shots) put where the host's snapshots say, drawn by its own motion layer a little behind.
## The same idea as MERGE-02_1's seat (client/merge021/net_soldiers_seat.gd), on the V67 wire. Fiction: a video game.
## NET_V67 CORE (Claude1, 2 Dec, item 1): it answers EVERYTHING the game asks a director for (CONTRACT: read off every `soldiers.x` / `director.x`
##   the game code makes outside the director's own files), not only what the walk needed. Reads come from the proxies; anything that would change
##   the world is a counted no-op (the host's sim is the only one). The player's own shots and hits come here as they do on the host's director
##   (fps/weapons/rifle.gd: player_shot, player_hit, take_damage -> emit "hit"): on the joiner each hit becomes a HIT claim (27) that the host
##   re-checks and applies (world.gd). The proxy is invulnerable here, so its hit points only ever change from the host's snapshots.
##   On the HOST the same script holds the host's proxies of the joiners' bodies (NetProxiesV67, host_side): a round the AI lands on one is that
##   joiner's damage (world.on_proxy_hit).
extends Node3D

const Soldier := preload("res://fps/merge02/soldier.gd")
const Cfg := preload("res://fps/merge02/cfg.gd")
const MAKE_PER_FRAME := 3
## What game code asks a director (audit of 4a44dd4, fps/ and sim/, outside fps/merge02 and fps/v67/net). The gauge checks the list against this
## script; J-125's stand-in (the stubdir red) misses most of it.
const CONTRACT := ["clock", "seed_used", "soldiers", "by_id", "squads", "nav", "enabled", "stats", "next_id", "shot_events", "player_proxy",
	"include_player", "tactics", "deployed", "ensure_nav", "spawn", "emit", "on_death", "player_hit", "player_shot", "los", "enemies_of", "allies_of",
	"target_by_id", "is_target_alive", "fire_shot", "step"]

var game: Node = null
var clock := 0.0
var seed_used := 1
var soldiers: Array = []
var by_id: Dictionary = {}          ## net id -> soldier node
var squads: Dictionary = {}
var nav = null
var enabled := true
var player_hits_seen := 0
var stats: Dictionary = {"hits": 0, "head_hits": 0, "shots": 0, "kills": 0, "spawned": 0, "los_rays": 0, "player_hits_taken": 0, "net_noop": 0}
var next_id := 0
var shot_events: Array = []          ## [clock, origin, team, shooter net id]: the host's shots as they arrive (SHOT 26)
var player_proxy: RefCounted = null
var include_player := true
var tactics = null
var deployed: Dictionary = {}
var host_side := false               ## true: the host's NetProxiesV67 (its proxies of the joiners' bodies)
var _queue: Array = []               ## net ids waiting to be made (a few a frame)
var info: Dictionary = {}            ## net id -> spawn info {kind, ty, gun, team, squad, name}
var last: Dictionary = {}            ## net id -> the newest state dict for apply_net_state
var _shot: Dictionary = {}           ## the player's last round (player_shot): {origin, end, t}


class LocalPlayer:
	## the joiner's own body as a director target (rifle.gd reads soldiers.player_proxy)
	extends RefCounted
	var game: Node
	var team := "unsc"
	var id := -1000
	var is_player := true
	var crouch := 0.0
	var alive: bool:
		get:
			return game != null and game.get("player") != null and game.vitals.health > 0.0
	var global_position: Vector3:
		get:
			return game.player.global_position
	var velocity: Vector3:
		get:
			return game.player.velocity


func setup(g: Node) -> void:
	game = g
	name = "NetClientSoldiersV67"
	player_proxy = LocalPlayer.new()
	player_proxy.game = g


func ensure_nav() -> void:
	pass


func step(_dt: float) -> void:
	pass


func spawn(_type_id: String, _gun_id: String, _pos: Vector3, _yaw: float, _squad_id: String = "", _as_leader := false) -> Node:
	stats.net_noop += 1
	return null          # the joiner makes nobody: the host's soldiers arrive as proxies


func fire_shot(_shooter: Node, _origin: Vector3, _dir: Vector3, _spec: Dictionary) -> void:
	stats.net_noop += 1      # proxies never fire (net_proxy); the host's shots arrive as SHOT messages


func emit(id: int, type: String, extra: Dictionary = {}) -> void:
	if type != "hit":
		return
	var w = _world()
	var vid := int(extra.get("victim", -1))
	if host_side and vid <= -2000:
		vid = -2000 - vid      # the host's proxy of a joiner carries id -2000 - net id (world._target_proxy)
	if w == null or not by_id.has(vid):
		return
	if host_side:
		w.on_proxy_hit(vid, float(extra.get("dmg", 0.0)), id)      # an NPC round on a joiner's body (the host's proxy of it)
	elif id == -1000:
		# the player's gun dealt damage to a proxy (rifle.gd _soldier_hit_v58 -> victim.take_damage): the host decides. The raw round goes (take_damage
		# multiplies by the part again on the host).
		var part := String(extra.get("part", "torso"))
		var mult: float = float((Cfg.doc().hit_multipliers as Dictionary).get(part, 1.0))
		w.send_hit(vid, part, float(extra.get("dmg", 0.0)) / maxf(mult, 0.01), String(extra.get("gun", "")), _shot)


func on_death(_victim: Node, _killer_id: int) -> void:
	pass


## rifle.gd's legacy path (no damage number): the soldiers' own number for a player round, sent as a claim
func player_hit(collider: Object, at: Vector3) -> void:
	player_hits_seen += 1
	var victim: Node = collider.get_meta("m02_soldier") if collider != null and collider.has_meta("m02_soldier") else null
	if victim == null or not bool(victim.get("alive")) or String(victim.get("team")) == "unsc":
		return
	var w = _world()
	if w != null and not host_side:
		var shot := _shot if not _shot.is_empty() else {"origin": game.player.global_position + Vector3.UP * 1.6, "end": at}
		w.send_hit(int(victim.get("id")), String(collider.get_meta("part", "torso")), float(Cfg.doc().player_rifle_vs_soldier.damage), "player_rifle", shot)
	stats.hits += 1


## rifle.gd: every round the player fires (before its hit): kept so the claim carries where it came from and where it went
func player_shot(origin: Vector3, end: Vector3, _hit: Dictionary, _with_event: bool = true) -> void:
	_shot = {"origin": origin, "end": end, "t": Time.get_ticks_msec()}
	stats.shots += 1


func los(a: Vector3, b: Vector3, _exclude: Array = []) -> bool:
	stats.los_rays += 1
	var q := PhysicsRayQueryParameters3D.create(a, b, 1 | 4)
	return get_world_3d().direct_space_state.intersect_ray(q).is_empty()


func enemies_of(team: String) -> Array:
	var out: Array = []
	for s in soldiers:
		if is_instance_valid(s) and bool(s.alive) and String(s.team) != team:
			out.append(s)
	return out


func allies_of(s: Node) -> Array:
	var out: Array = []
	for o in soldiers:
		if is_instance_valid(o) and o != s and bool(o.alive) and String(o.team) == String(s.get("team")):
			out.append(o)
	return out


func target_by_id(tid: int):
	if tid == -1000:
		return player_proxy
	return by_id.get(tid)


func is_target_alive(t) -> bool:
	return t != null and (t.alive if t.get("alive") != null else false)


func _world():
	var w = load("res://fps/v67/net/boot.gd").world
	return w if w != null and is_instance_valid(w) else null


func _physics_process(dt: float) -> void:
	clock += dt
	for s in soldiers:
		if is_instance_valid(s):
			s.tick(dt)
	if not _bolts.is_empty():
		_bolts_tick(dt)


func _process(_dt: float) -> void:
	var made := 0
	while not _queue.is_empty() and made < MAKE_PER_FRAME:
		var nid: int = _queue.pop_front()
		if _make(nid):
			made += 1


## world.gd: a spawn message (reliable) named a thing
func note_spawn(nid: int, i: Dictionary) -> void:
	info[nid] = i
	if not by_id.has(nid) and last.has(nid) and not _queue.has(nid):
		_queue.append(nid)


## world.gd: the newest state of a thing (from a snapshot)
func note_state(nid: int, st: Dictionary) -> void:
	last[nid] = st
	var s = by_id.get(nid)
	if s != null and is_instance_valid(s):
		s.apply_net_state(st)
	elif info.has(nid) and not _queue.has(nid):
		_queue.append(nid)


func note_despawn(nid: int) -> void:
	info.erase(nid)
	last.erase(nid)
	_queue.erase(nid)
	var s = by_id.get(nid)
	by_id.erase(nid)
	if s != null and is_instance_valid(s):
		soldiers.erase(s)
		s.queue_free()


## made now, not a few a frame (the host's proxy of a joiner's body is a target from its first tick)
func make_now(nid: int) -> Node:
	_queue.erase(nid)
	_make(nid)
	return by_id.get(nid)


func _make(nid: int) -> bool:
	if by_id.has(nid) or not info.has(nid) or not last.has(nid):
		return false
	var i: Dictionary = info[nid]
	var st: Dictionary = last[nid]
	var s: Node = Soldier.new()
	s.net_proxy = true
	add_child(s)
	var ok: bool = s.setup(self, nid, String(i.get("ty", "unsc_marine")), String(i.get("gun", "assault_rifle")), st["p"], float(st.get("y", 0.0)))
	if not ok:
		s.queue_free()
		return false
	s.invulnerable = true      # NET_V67 CORE: hit points change only from the host
	if String(i.get("squad", "")) != "":
		s.set("squad", String(i.squad))
	if s.get("model") != null:
		(s.model as Node3D).physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF     # the motion layer places it every drawn frame (as the MERGE-02_1 seat)
	if int(i.get("kind", 1)) == 0:
		_label(s, String(i.get("name", "")))
	soldiers.append(s)
	by_id[nid] = s
	s.apply_net_state(st)
	return true


## the other player's name over the head
static func _label(s: Node3D, text: String) -> void:
	var l := Label3D.new()
	l.text = text
	l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	l.position = Vector3(0, 2.2, 0)
	l.font_size = 48
	l.pixel_size = 0.004
	l.no_depth_test = false
	s.add_child(l)


## The drawn place of a proxy (what the player sees): its model's, else its own
func drawn_pos(nid: int) -> Variant:
	var s = by_id.get(nid)
	if s == null or not is_instance_valid(s):
		return null
	var m = s.get("model")
	if m != null and is_instance_valid(m) and m.is_inside_tree():
		return (m as Node3D).global_position
	return (s as Node3D).global_position


## How far behind the newest snapshot this proxy is drawn (ms): the soldier motion layer's own rule (fps/merge021/motion.gd _proxy_sample: max(0.06 s,
## 1.25 x the snapshot gap)); the data's interp_ms when the body has no motion layer
func drawn_delay_ms(nid: int) -> float:
	var s = by_id.get(nid)
	if s == null or not is_instance_valid(s):
		return float(load("res://fps/v67/net/loader.gd").value("interp_ms", 100))
	var m = s.get("motion")
	var holder = m if m != null else s
	var sdt = holder.get("_snap_dt")
	if sdt == null:
		return float(load("res://fps/v67/net/loader.gd").value("interp_ms", 100))
	var off = holder.get("_clock_off")      # the motion layer also draws behind by the smallest arrival lag it has seen (its own clock filter)
	if off == null:
		off = holder.get("_off")
	return maxf(0.0, maxf(0.06, float(sdt) * 1.25) + (float(off) if off != null else 0.0)) * 1000.0


# ---- SHOT (26): the host's shots, drawn once here ------------------------------------------------------------------------------------------------
# The proxies only raise the gun from the trigger flag (pose); they never draw a round, so a SHOT is the only tracer or bolt drawn: no double draw.

var shots_drawn := 0
var _bolts: Array = []      ## {node, vel, life}


## kind 0 hitscan (a tracer origin -> v = end), 1 / 2 a bolt (origin, v = velocity, life); age_s = how old it already is when it arrives
func draw_shot(kind: int, origin: Vector3, v: Vector3, life_s: float, age_s: float, shooter_nid: int, team: String) -> void:
	shots_drawn += 1
	shot_events.append([clock, origin, team, shooter_nid])
	if shot_events.size() > 80:
		shot_events.pop_front()
	if DisplayServer.get_name() == "headless":
		return      # nothing to see (the gauge counts them)
	if kind == 0:
		_tracer(origin, v)
		return
	var rest := life_s - age_s
	if rest <= 0.0:
		return
	var n := MeshInstance3D.new()
	n.mesh = _bolt_mesh(kind, team)      # one mesh + material per kind and side, made once (no new material, no new shader, per shot)
	add_child(n)
	n.global_position = origin + v * age_s
	_bolts.append({"node": n, "vel": v, "life": rest})


var _shot_mats: Dictionary = {}
var _bolt_meshes: Dictionary = {}


func _shot_mat(team: String) -> StandardMaterial3D:
	if not _shot_mats.has(team):
		var mat := StandardMaterial3D.new()
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mat.albedo_color = Color(0.55, 0.8, 1.0) if team == "cov" else Color(1.0, 0.82, 0.5)
		_shot_mats[team] = mat
	return _shot_mats[team]


func _bolt_mesh(kind: int, team: String) -> SphereMesh:
	var k := "%d|%s" % [kind, team]
	if not _bolt_meshes.has(k):
		var sm := SphereMesh.new()
		sm.radius = 0.09 if kind == 1 else 0.16
		sm.height = sm.radius * 2.0
		sm.radial_segments = 8
		sm.rings = 4
		sm.material = _shot_mat(team)
		_bolt_meshes[k] = sm
	return _bolt_meshes[k]


func _tracer(a: Vector3, b: Vector3) -> void:
	var im := ImmediateMesh.new()
	im.surface_begin(Mesh.PRIMITIVE_LINES, _shot_mat("unsc"))
	im.surface_add_vertex(a)
	im.surface_add_vertex(b)
	im.surface_end()
	var n := MeshInstance3D.new()
	n.mesh = im
	add_child(n)
	get_tree().create_timer(0.06).timeout.connect(n.queue_free)


func _bolts_tick(dt: float) -> void:
	for i in range(_bolts.size() - 1, -1, -1):
		var b: Dictionary = _bolts[i]
		b.life = float(b.life) - dt
		if float(b.life) <= 0.0 or not is_instance_valid(b.node):
			if is_instance_valid(b.node):
				(b.node as Node).queue_free()
			_bolts.remove_at(i)
			continue
		(b.node as Node3D).global_position += (b.vel as Vector3) * dt
