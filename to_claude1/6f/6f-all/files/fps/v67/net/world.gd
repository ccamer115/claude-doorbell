## NET_V67 (J-125, B1 network v0): THE WORLD SYNC. Server-authoritative; NOT lockstep (the FPS world is not lockstep-safe).
## HOST: runs the only sim. Each joiner gets a walking body of the game's own kind (fps/actors/infantry/controller.gd) driven by that joiner's inputs,
##   one input per physics tick, as the host's own body is driven by its keys. 20 times a second the host captures every networked thing once
##   (players and soldiers: fixed net ids, never reused), and sends each joiner only what changed since the snapshot that joiner last acked
##   (fps/v67/net/codec.gd). Spawns and despawns are reliable messages. A joiner's squad order arrives on the reliable channel and goes through the
##   game's one order door (fps/v58/squad_v58.gd give()) on the next tick.
## JOINER: its own body is PREDICTED (the game ticks it from its own keys, as always) and RECONCILED against the host's state for the same input:
##   off by more than snap_err_m (0.5 m): put where the host says and the inputs since replayed; less: blended in. Everything else is a proxy drawn
##   about 100 ms behind (client_world.gd + the soldier's own motion layer).
## Measured here (the gates' numbers, printed as NETSTAT lines and at the end by net_row.gd): own-body prediction error, the drawn error of the other
##   player and squad as the host checks it (VIEW reports), order landing, wire bytes both ways, host capture+send time per snapshot.
## Controls (gauges only, REACH_NET_CONTROL): fullworld = every physics tick, everything (players, soldiers, every vehicle and craft) in full, no
##   baseline; nodelta = 20 Hz, no ack baseline (every snapshot in full).
## Fiction: a video game.
extends Node

const L := preload("res://fps/v67/net/loader.gd")
const C := preload("res://fps/v67/net/codec.gd")
const S := preload("res://fps/v67/net/session.gd")
const Infantry := preload("res://fps/actors/infantry/controller.gd")
const Soldier := preload("res://fps/merge02/soldier.gd")
const SafeBuf := preload("res://fps/v67/net/safe_buf.gd")   # rebuild Step 5.1: every receive path reads through the size-checked reader

const T_SNAP := 40
const T_INPUT := 41
const T_SPAWN := 20
const T_DESPAWN := 21
const T_ORDER := 22
const T_ORDER_ACK := 23
const T_VIEW := 24
const T_HELLO_WORLD := 25
const T_SHOT := 26          ## NET_V67 CORE (proto 2): h->c, reliable ch 2: one per host shot, sent once (S1 "projectiles sent once")
const T_HIT := 27           ## NET_V67 CORE (proto 2): c->h, reliable ch 0: the joiner's hit claim; the host re-checks it, rate-limited per joiner
const T_SHOTS := 38         ## Step 5 LAN shots: h->c, UNRELIABLE ch 1 (unsequenced): every NPC shot of one host tick in one packet (26 stays readable)
## (ids in use: session 1-8, world 20-27 + 38 + 40-41, vehnet 28-36, survnet 37, gearnet 60-61)

## T_SHOTS body: host tick u32 (the tick the shots were fired on), count u8 (1..255), then per shot (37 B, + 4 + name bytes when gun_id is 255):
## shot id u32, shooter net id u16, kind u8, origin 3 x i32 cm, v 3 x i32 (cm or cm/s), speed u16 dm/s, life u16 ms, team u8 (0 unsc, 1 cov),
## gun_id u8 (index into GUN_IDS; 255 = not in the table: the gun's name follows as a u32-length UTF-8 string, so nothing today's SHOT carried is lost).
const SHOT_REC_BYTES := 37
const SHOT_PKT_MAX_BYTES := 1200      ## a batch is cut before this (1 + 5 + 32 x 37 = 1190): one UDP datagram under the ENet MTU, no fragments
const SHOT_GUN_OTHER := 255
const SHOT_GUN_NAME_MAX := 64
## Canonical gun_id table: the keys of data/merge02/soldiers.json "guns" (the soldiers' weapon.id, what _gun_of returns), in file order.
## Append only (both ends of a match must agree; a name missing here still travels, as gun_id 255 + its name).
const GUN_IDS: Array[String] = ["assault_rifle", "battle_rifle", "shotgun", "plasma_rifle", "plasma_pistol", "carbine"]

## Joiners' spawn offsets in the host's local frame (x right, -z ahead): joiner #1 (net id 2) keeps the old exact +2.5 m right (the 2-player gauges
## depend on it), #2..#5 fan out so a 6-player game spawns nobody inside another; past the table they go on rings of 8 (7.5 m, 10 m, ...).
const JOIN_SPAWN_OFFSETS: Array[Vector3] = [Vector3(2.5, 0.0, 0.0), Vector3(-2.5, 0.0, 0.0), Vector3(5.0, 0.0, -1.5), Vector3(-5.0, 0.0, -1.5), Vector3(0.0, 0.0, -3.0)]

const B_SPRINT := 1
const B_JUMP := 2
const B_LOWER := 4
const B_FIRE := 8
const B_AIM := 16

const KIND_PLAYER := 0
const KIND_SOLDIER := 1
const KIND_VEHICLE := 2

var game: Node = null
var session: Node = null
var role := "off"
var tick_n := 0
var phys_hz := 60

# ---- host -------------------------------------------------------------------------------------------------------------------------------------------
var next_id := 100                    ## soldiers' and vehicles' net ids (players 1..99), never reused in a session
var next_player_id := 2
var ids: Dictionary = {}              ## instance id -> net id
var spawned: Dictionary = {}          ## net id -> spawn info (sent reliably to every joiner)
var remotes: Dictionary = {}          ## peer id -> {name, net_id, body, proxy, q: [], last_seq, cmd, yaw, pitch, acked, ready, views: []}
var snap_seq := 0
var hist: Dictionary = {}             ## seq -> {id: record}   (shared by every joiner)
var hist_ms: Dictionary = {}          ## seq -> host ms of the capture
var host_cost_ms: Array = []          ## per snapshot: capture + encode + send (all joiners)
var resent_same := 0                  ## things sent again unchanged since the joiner's ack (NET-DELTA; the nodelta red makes this large)
var things_sent := 0
var orders_q: Array = []
var view_err: Dictionary = {"player": [], "squad": []}   ## metres, horizontal, at the nominal interpolation delay
var view_err_best: Dictionary = {"player": [], "squad": []}   ## diagnostic only: each sample's best shift (too kind for a gate)
var view_by_shift: Dictionary = {}    ## "cat|shift ms" -> errors: the drawn path against the host's path with ONE display delay for the whole run
const DELAYS := [-80, -60, -40, -20, 0, 20, 40, 60, 80]   ## shifts (ms) around the delay the joiner says it draws at


## NET-WALK's number: p95 of (drawn - host) with the single shift that fits the whole run best (a constant display delay is by design, S1:
## "interpolated about 100 ms behind"; what is left is the error). Returns [p95 m, shift ms]; [-1, 0] without samples.
func view_p95(cat: String) -> Array:
	var best := [-1.0, 0]
	for k in DELAYS:
		var a: Array = view_by_shift.get("%s|%d" % [cat, k], [])
		if a.size() < 8:
			continue
		var p := pct(a, 0.95)
		if best[0] < 0.0 or p < float(best[0]):
			best = [p, k]
	return best
var proxy_dir: Node = null            ## the host's proxies of joiners' bodies stand here (no brain; their hit boxes take the AI's rounds: NET_V67 CORE)
# ---- NET_V67 CORE (Claude1, 2 Dec) ---------------------------------------------------------------------------------------------------------------
var shot_seq := 0                     ## host: SHOT ids (every NPC shot while a joiner is in)
var shots_sent: Array = []            ## host: the ids sent (NET-SHOT matches the joiner's by id)
var _shot_batch: Array = []           ## host: this tick's NPC shots (records), sent once per host physics tick as T_SHOTS (unreliable)
var _shot_batch_tick := 0             ## host: tick_n when the batch's first shot was fired (the header's tick: the age the joiner draws with)
var net_shot_packets_sent := 0        ## host: shot packets sent (one per broadcast: each goes to every joiner)
var net_shot_bytes_sent := 0          ## host: their bytes (type byte included; per broadcast, so the wire carries this x joiners)
var hits_in := {"applied": 0}         ## host: HIT claims by outcome (applied / refused: <reason>)
var hit_log: Array = []               ## host: [outcome, claim] (the gauge reads the planted claim's)
var held: Dictionary = {}             ## host: name -> {nid, body, hp, gen}: a dropped player's body, kept grace_s for a rejoin under the same name
var _held_gen := 0
var shots_rx: Dictionary = {}         ## joiner: SHOT ids drawn
var hits_out := 0                     ## joiner: HIT claims sent
var my_hp := -1.0                     ## joiner: the host's last word on my hit points (-1: none yet)
var deaths_seen := 0                   ## joiner: deaths the host reported (hp back to full)
var dmg_taken := 0.0                  ## joiner: damage the host's rounds did to me (applied to the game's own vitals)
var _srv_tick := 0                    ## joiner: the host tick of the newest snapshot, and when it came (to age a bolt)
var _srv_tick_at := 0
var host_hold := false                ## the soft pause (boot.soft_pause): this machine's body stands and its keys are held; the world runs on

# ---- joiner -----------------------------------------------------------------------------------------------------------------------------------------
var my_net_id := 0
var have_body := false
var c_hist: Dictionary = {}           ## seq -> {id: record}
var c_latest := 0
var c_acked := 0
var in_seq := 0
var pending: Dictionary = {}          ## input seq -> {cmd, yaw, pitch, pos}
var sent_inputs: Array = []           ## the last inputs (values.input_redundancy, 6: each packet carries them, so a few lost packets lose no key)
var clock_off := INF                  ## host ms - local ms
var host_ack_in := 0                  ## the newest of our inputs the host says it has run
var pred_err: Array = []
var snaps_in := 0
var snaps_dropped := 0
var corrections := {"snap": 0, "blend": 0}
var orders_out: Dictionary = {}       ## order id -> {press, sent, kind}
var order_land_ms: Array = []
var order_results: Array = []
var _order_id := 0
var _view_t := 0.0
var cw: Node = null                   ## client_world.gd (game.soldiers)
var _jump_latch := false


func setup(g: Node, s: Node) -> void:
	game = g
	session = s
	role = s.role
	name = "NetWorldV67"
	process_mode = Node.PROCESS_MODE_ALWAYS
	phys_hz = Engine.physics_ticks_per_second
	s.packet.connect(_on_packet)
	s.peer_left.connect(_on_peer_left)
	if role == "host":
		s.load_ready = _loaded_here
		s.started.connect(func(): _host_start_ms = now_ms())
		proxy_dir = Node3D.new()
		proxy_dir.name = "NetProxiesV67"
		proxy_dir.set_script(load("res://fps/v67/net/client_world.gd"))
		game.add_child(proxy_dir)
		proxy_dir.setup(game)
		proxy_dir.host_side = true
		_spawn_player(1, 1, session.my_name if session.my_name != "" else L.player_name(), null)   # RB-G7 lan_14b: setup runs before start_host sets my_name (the host's tag was blank on joiners)
		var d = game.get("soldiers")
		if d != null and d.get("net_shot_hook") != null:
			var prev: Callable = d.net_shot_hook
			d.net_shot_hook = func(shooter, origin, v, kind, life):
				if prev.is_valid():
					prev.call(shooter, origin, v, kind, life)
				_on_npc_shot(shooter, origin, v, kind, life)
	else:
		cw = game.get("soldiers")
		s.joined.connect(_welcome_world)
		if s.my_id != 0:
			_welcome_world()


var _host_start_ms := -1
var _pending_narrow := {}
var _body_pending := false
var _ready_sent := false


func _welcome_world() -> void:
	_client_relink()
	_ready_sent = false
	_body_pending = not session.send(1, S.buf(T_HELLO_WORLD).data_array, S.CH_CTRL, true)


func now_ms() -> int:
	return Time.get_ticks_msec()


static func pct(a: Array, p: float) -> float:
	if a.is_empty():
		return -1.0
	var b := a.duplicate()
	b.sort()
	return float(b[clampi(int(ceil(p * b.size())) - 1, 0, b.size() - 1)])


# =================================================================================================================================================
# the tick (after the game's own: this node is the game's child)
# =================================================================================================================================================

## demo._physics_process hands the body's command here (boot.cmd) before the body is ticked; the joiner sends it, numbered, with its look.
func note_cmd(cmd: Dictionary) -> void:
	if role != "join" or not have_body or game.player == null:
		return
	in_seq += 1
	var p: CharacterBody3D = game.player
	var jump: bool = bool(cmd.get("jump", false)) or bool(p.get("jump_requested"))
	var buttons := (B_SPRINT if cmd.get("sprint", false) else 0) | (B_JUMP if jump else 0) | (B_LOWER if cmd.get("lower", false) else 0) | (B_FIRE if cmd.get("fire", false) else 0) | (B_AIM if cmd.get("aim", false) else 0)
	var mv: Vector2 = cmd.get("move", Vector2.ZERO)
	var rec := {"seq": in_seq, "mx": clampi(int(roundf(mv.x * 127.0)), -127, 127), "my": clampi(int(roundf(mv.y * 127.0)), -127, 127), "b": buttons,
		"yaw": p.rotation.y, "pitch": p.eye.rotation.x}
	pending[in_seq] = {"cmd": _cmd_of(rec), "yaw": p.rotation.y, "pos": Vector3.INF}
	sent_inputs.append(rec)
	# every input the host has not yet said it ran (the snapshot's ack), at least input_redundancy, at most 32: a burst of lost packets loses no key
	while sent_inputs.size() > 32 or (sent_inputs.size() > int(L.value("input_redundancy", 6)) and int(sent_inputs[0].seq) <= host_ack_in):
		sent_inputs.pop_front()
	var b := S.buf(T_INPUT)
	b.put_u32(c_acked)
	b.put_u8(mini(sent_inputs.size(), 255))
	for r in sent_inputs:
		b.put_u32(int(r.seq))
		b.put_8(int(r.mx))
		b.put_8(int(r.my))
		b.put_u8(int(r.b))
		b.put_u16(int(roundf(fposmod(float(r.yaw), TAU) / TAU * 65535.0)))
		b.put_16(clampi(int(roundf(float(r.pitch) * 10000.0)), -32767, 32767))
	session.send(1, b.data_array, S.CH_SNAP, false)
	if OS.get_environment("NET_PRED_DUMP") == "1" and in_seq % 5 == 0:
		print("CSEND seq %d t %d frame %d" % [in_seq, now_ms(), Engine.get_physics_frames()])


static func _cmd_of(r: Dictionary) -> Dictionary:
	var bt := int(r.b)
	var mv := Vector2(float(r.mx) / 127.0, float(r.my) / 127.0)
	if mv.length() > 1.0:
		mv = mv.normalized()
	return {"move": mv, "sprint": bt & B_SPRINT != 0, "jump": bt & B_JUMP != 0, "rise": bt & B_JUMP != 0, "lower": bt & B_LOWER != 0, "fire": bt & B_FIRE != 0, "aim": bt & B_AIM != 0}


var _last_frame_ms := 0
var _inplay_t0 := 0     ## NET_V67 CORE (netstall_v67): when this joiner was first started + loaded
var stalls: Array = []                 ## [ms, gap ms] every frame longer than stall_log_ms (NETSTALL)


func _process(_dt: float) -> void:
	var t := now_ms()
	if _last_frame_ms > 0 and t - _last_frame_ms > int(L.value("stall_log_ms", 1000)):
		stalls.append([t, t - _last_frame_ms])
		print("NETSTALL %s: a %d ms frame (game started %s, %d remotes)" % [role, t - _last_frame_ms, str(session != null and session.is_started), remotes.size()])
	_last_frame_ms = t
	if role == "host" and not _pending_narrow.is_empty() and session != null and session.is_started and _host_start_ms >= 0:
		if t - _host_start_ms >= int(float(L.value("play_grace_s", 60.0)) * 1000.0):
			for pid in _pending_narrow.keys():
				if remotes.has(pid) and session.roster.has(pid):
					session.narrow(int(pid))
				if not session.wide.has(pid) or not remotes.has(pid):
					_pending_narrow.erase(pid)
	if role == "host" and session != null and session.start_queued and _loaded_here():
		session.start_game()
	if role == "join" and session != null and session.connected and session.my_id != 0 and _body_pending:
		_body_pending = not session.send(1, S.buf(T_HELLO_WORLD).data_array, S.CH_CTRL, true)
		if _body_pending:
			return
	# NET_V67 CORE (netstall_v67): the joiner, once in play (game started, its own load screen lifted), goes back to ENet's own timeout and
	# says so to the host with a second HELLO_WORLD, so the host does the same for it
	if role == "join" and session != null and session.connected and session.wide.has(1) and session.is_started and session.my_id != 0 and _loaded_here():
		# and play_grace_s more: the first seconds after START still build (the host's squad spawn froze 9 s on the laptop, NETWATCH 2 Dec)
		if _inplay_t0 == 0:
			_inplay_t0 = t
		if t - _inplay_t0 < int(float(L.value("play_grace_s", 60.0)) * 1000.0):
			return
		# Keep the link wide on local enqueue failure. Retry on the next process callback.
		if not _ready_sent:
			_ready_sent = session.send(1, S.buf(T_HELLO_WORLD).data_array, S.CH_CTRL, true)
		if _ready_sent:
			session.narrow(1)


## the desert's load screen has lifted (any other row: no load screen to wait for)
func _loaded_here() -> bool:
	var dl = game.find_child("DesLoadV66", true, false) if game != null else null
	if dl == null:
		dl = get_tree().root.find_child("DesLoadV66", true, false)
	if dl == null:
		# the desert with its load screen on but not built yet (it stays once built): still loading
		return not (bool(game.get("desert_v66")) and load("res://fps/v66/desert/desload.gd").on())
	var sc = dl.get("screen")
	return sc == null or not is_instance_valid(sc) or bool(sc.get("lifted"))


func _physics_process(dt: float) -> void:
	tick_n += 1
	if role == "host":
		_host_tick(dt)
	elif role == "join":
		_client_after_tick(dt)


# =================================================================================================================================================
# HOST
# =================================================================================================================================================

func _spawn_player(peer_id: int, nid: int, nm: String, body: Node) -> void:
	spawned[nid] = {"kind": KIND_PLAYER, "ty": String(L.value("player_type", "unsc_marine")), "gun": "assault_rifle", "team": "unsc", "squad": "", "name": nm, "peer": peer_id}
	_send_spawn(0, nid)


func _send_spawn(to: int, nid: int) -> void:
	var i: Dictionary = spawned[nid]
	if int(i.get("kind", 1)) == KIND_PLAYER and String(i.get("name", "")) == "":   # RB-G7: a player record still unnamed takes its roster name before it goes out
		var pid := int(i.get("peer", 0))
		var rnm := String(session.roster.get(pid, {}).get("name", session.my_name if pid == 1 else ""))
		i["name"] = rnm if rnm != "" else L.player_name()
	var b := S.buf(T_SPAWN)
	b.put_u16(nid)
	b.put_u8(int(i.kind))
	b.put_u32(int(i.get("peer", 0)))
	for k in ["ty", "gun", "team", "squad", "name"]:
		b.put_utf8_string(String(i.get(k, "")))
	session.send(to, b.data_array, S.CH_CTRL, true)


func _on_peer_left(pid: int) -> void:
	_pending_narrow.erase(pid)
	if role != "host" or not remotes.has(pid):
		return
	var r: Dictionary = remotes[pid]
	# T02: a dropped player's body stays grace_s (rejoin later: v0 makes a new body; the old one goes after the grace window)
	var nid := int(r.net_id)
	var body: Node = r.body
	var vn = load("res://fps/v67/vehnet/vehnet.gd").node
	if is_instance_valid(vn):
		vn.release_peer(pid, r, "")   # restore the body and proxy before the rejoin hold
	remotes.erase(pid)
	# NET_V67 CORE (item 3): the body is held by the player's name; a HELLO with that name inside grace_s takes it back (same net id, place, hp)
	_held_gen += 1
	var gen := _held_gen
	var nm := String(r.name)
	if L.control() != "newbody":
		held[nm] = {"nid": nid, "body": body, "hp": float(r.get("hp", 100.0)), "gen": gen, "frozen": bool(r.get("frozen", false))}   # rebuild (Astra): a body held during the opening drop stays frozen until a floor
	print("NETREJOIN host: %s dropped, body %d held %.0f s" % [nm, nid, float(L.value("grace_s", 30))])
	get_tree().create_timer(float(L.value("grace_s", 30))).timeout.connect(func():
		if held.has(nm) and int(held[nm].gen) != gen:
			return      # taken back and dropped again since: the newer hold has its own timer
		if L.control() != "newbody" and not held.has(nm):
			return      # taken back
		held.erase(nm)
		if is_instance_valid(body): body.queue_free()
		if is_instance_valid(proxy_dir): proxy_dir.note_despawn(nid)
		spawned.erase(nid)
		var b := S.buf(T_DESPAWN)
		b.put_u16(nid)
		session.send(0, b.data_array, S.CH_CTRL, true))


func _add_remote(pid: int) -> void:
	var nm := String(session.roster.get(pid, {}).get("name", "Player"))
	if held.has(nm) and is_instance_valid(held[nm].body):
		_rejoin(pid, nm)
		return
	var nid := next_player_id
	next_player_id += 1
	var body: CharacterBody3D = Infantry.new()
	body.name = "NetBody_%d" % nid
	game.add_child(body)
	body.setup(game.tuning.infantry)
	body.eye.current = false
	var off := _join_offset(nid, game.player.global_basis)      # Step 5: fanned out for up to 6 players (joiner #1: the old +2.5 m right, exactly)
	var at: Vector3 = game.player.global_position + off
	var dn := get_tree().root.get_node_or_null("DropInV67")
	if dn != null and load("res://fps/v67/dropin/dropin.gd").holding(game):   # NETFIX: the host's body sits at the drop-in hold pose in the air; the joiner goes where play starts
		var land: Vector3 = dn.spawn_at if String(dn.state) == "play" else dn._spawn_point()
		at = land + off
		print("NET host: %s joined during the host's drop-in (%s): body placed at the landing spot" % [nm, String(dn.state)])
	var q := PhysicsRayQueryParameters3D.create(at + Vector3.UP * 3.0, at - Vector3.UP * 20.0, body.collision_mask)   # NETFIX: one ray down onto whatever the body stands on (its own mask: terrain, building floors, walk fills)
	var hit := (game.player as Node3D).get_world_3d().direct_space_state.intersect_ray(q)
	if not hit.is_empty():
		at = hit.position
	body.global_position = at + Vector3.UP * 0.3
	body.rotation.y = game.player.rotation.y
	body.sync_camera()
	body.collision_layer = 0      # NET_V67 CORE: rounds go to the proxy's hit boxes below, not the walking body (layer 2 is the HOST player's in MASK_SHOT)
	remotes[pid] = {"name": nm, "net_id": nid, "body": body, "q": [], "last_seq": 0, "cmd": {}, "acked": 0, "ready": true, "views": [], "hp": 100.0, "hit_t": [], "frozen": true}   # NETFIX2: frozen until the host's drop-in is done and a floor ray hits under it
	_spawn_player(pid, nid, nm, body)
	for k in spawned:
		_send_spawn(pid, int(k))
	# the host sees the joiner as the game's own soldier body, drawn where the walking body is (no brain; the walking body collides)
	proxy_dir.note_spawn(nid, spawned[nid])
	proxy_dir.note_state(nid, {"p": body.global_position, "y": body.rotation.y})
	_target_proxy(nid)
	print("NET host: %s's body is net id %d at %s" % [nm, nid, str(at.snapped(Vector3.ONE * 0.01))])


## a joiner body's spawn offset from the host (world space). Player net ids are handed out once and never reused, so two bodies never share a slot.
static func _join_offset(nid: int, gb: Basis) -> Vector3:
	var k := maxi(0, nid - 2)
	if k == 0:
		return gb.x * 2.5      # the old expression, kept bit for bit (the 2-player gauges)
	var o: Vector3
	if k < JOIN_SPAWN_OFFSETS.size():
		o = JOIN_SPAWN_OFFSETS[k]
	else:
		var j := k - JOIN_SPAWN_OFFSETS.size()
		var a := float(j % 8) * TAU / 8.0 + PI / 8.0
		o = Vector3(cos(a), 0.0, sin(a)) * (7.5 + 2.5 * floorf(float(j) / 8.0))
	return gb.x * o.x + gb.z * o.z


## NET_V67 CORE (item 3): the same player back inside grace_s: the held body, net id and hit points are theirs again
func _rejoin(pid: int, nm: String) -> void:
	var h: Dictionary = held[nm]
	held.erase(nm)
	var nid := int(h.nid)
	var body: CharacterBody3D = h.body
	remotes[pid] = {"name": nm, "net_id": nid, "body": body, "q": [], "last_seq": 0, "cmd": {}, "acked": 0, "ready": true, "views": [], "hp": float(h.hp), "hit_t": [], "frozen": bool(h.get("frozen", false))}
	if bool(h.get("frozen", false)):
		print("NETREJOIN host: %s back during the drop: body %d stays frozen until a floor is under it" % [nm, nid])
	spawned[nid]["peer"] = pid
	for k in spawned:
		_send_spawn(pid, int(k))
	_send_spawn(0, nid)      # the others: the same net id, its new peer
	print("NETREJOIN host: %s back as peer %d: body %d at %s, hp %.0f" % [nm, pid, nid, str(body.global_position.snapped(Vector3.ONE * 0.01)), float(h.hp)])


## NET_V67 CORE (item 5): the host's proxy of a joiner's body is what the AI shoots at: made now, an id that no soldier has (-2000 - net id), and
## listed by the director's two lookups (patcher hooks: boot.net_enemies / boot.net_target)
func _target_proxy(nid: int) -> void:
	var px = proxy_dir.make_now(nid)
	if px != null:
		px.id = -2000 - nid
		px.team = String(spawned[nid].team)
		px.set_meta("net_player_v67", nid)


func target_proxies(team: String) -> Array:
	var out: Array = []
	if role != "host" or proxy_dir == null or L.control() == "nobody":
		return out
	for pid in remotes:
		var px = proxy_dir.by_id.get(int(remotes[pid].net_id))
		if px != null and is_instance_valid(px) and bool(px.alive) and String(px.team) != team and float(remotes[pid].get("hp", 100.0)) > 0.0:
			out.append(px)
	return out


func target_proxy(tid: int):
	if proxy_dir == null:
		return null
	return proxy_dir.by_id.get(-2000 - tid)


## an NPC round on a joiner's body (client_world.emit on the host's proxy): that joiner's hit points, sent in its player record (HP group)
func on_proxy_hit(nid: int, dmg: float, shooter_id: int) -> void:
	for pid in remotes:
		var r: Dictionary = remotes[pid]
		if int(r.net_id) != nid:
			continue
		r.hp = maxf(0.0, float(r.get("hp", 100.0)) - dmg)
		r["hits_taken"] = int(r.get("hits_taken", 0)) + 1
		if OS.get_environment("NET_CORE_LOG") == "1":
			print("NETTARGET host: %s hit by %d for %.1f, hp %.0f" % [String(r.name), shooter_id, dmg, float(r.hp)])
		if float(r.hp) <= 0.0:
			# the joiner's own game puts its body back at the start (vitals.damage -> reset_player("demo")); the host's copy goes to the same place
			var vn = load("res://fps/v67/vehnet/vehnet.gd").node
			if is_instance_valid(vn):
				vn.release_peer(int(pid), r, "player reset")
			r.hp = 100.0
			r["deaths"] = int(r.get("deaths", 0)) + 1
			# lan_17: the joiner's own game respawns it where BaseRespawn.target says (survival: Command's courtyard), not the old review start 79 m away;
			# the host's copy went to the old start, then snapped the joiner back there and refused its rifle claims "not from the body"
			var BR = load("res://fps/v68/baserespawn/baserespawn.gd")
			var t: Dictionary = BR.target(game) if BR.on() else {}
			var rs = game.get("review_starts")
			var to := Vector3.INF
			if not t.is_empty():
				to = t.pos
			elif rs is Dictionary and (rs as Dictionary).has("demo"):
				var sp: Array = rs["demo"].position
				to = Vector3(float(sp[0]), float(sp[1]), float(sp[2]))
			if to.is_finite():
				var p = load("res://fps/systems/recovery.gd").supported_pose(r.body, to)
				(r.body as Node3D).global_position = p if p is Vector3 else to
				(r.body as CharacterBody3D).velocity = Vector3.ZERO
				print("NETRESPAWN host: %s back at %s (%s)" % [String(r.name), str(((r.body as Node3D).global_position).snapped(Vector3.ONE * 0.1)), String(t.get("how", "game start"))])
		return


func _host_tick(dt: float) -> void:
	# joiners' bodies: one input a tick each (the host's own body was ticked by the game)
	var log_now := OS.get_environment("NET_PRED_DUMP") == "1" and tick_n % maxi(1, phys_hz) == 0
	for pid in remotes:
		var r: Dictionary = remotes[pid]
		var body: CharacterBody3D = r.body
		if not is_instance_valid(body):
			continue
		if log_now:   # NETFIX2: one line a second per joiner body
			print("NETBODY %d pos %s on_floor %s vel %s frozen %s" % [int(r.net_id), str(body.global_position.snapped(Vector3.ONE * 0.01)), str(body.is_on_floor()), str(body.velocity.snapped(Vector3.ONE * 0.01)), str(r.get("frozen", false))])
		if bool(r.get("frozen", false)):
			# NETFIX2: the base drop lifts Firebase Command's floor away until the drop-in finishes; a body ticked before that falls through the
			# world (J-125 run 3: km-scale error). Held still, inputs dropped, until the drop-in is done and a ray finds a floor under the body.
			body.velocity = Vector3.ZERO
			(r.q as Array).clear()
			if not load("res://fps/v67/dropin/dropin.gd").holding(game):
				var fq := PhysicsRayQueryParameters3D.create(body.global_position + Vector3.UP * 3.0, body.global_position - Vector3.UP * 20.0, body.collision_mask)
				var fh := body.get_world_3d().direct_space_state.intersect_ray(fq)
				if not fh.is_empty():
					body.global_position = (fh.position as Vector3) + Vector3.UP * 0.05
					body.reset_physics_interpolation()
					r.frozen = false
					print("NET host: body %d unfrozen on the floor at %s" % [int(r.net_id), str(body.global_position.snapped(Vector3.ONE * 0.01))])
			proxy_dir.note_state(int(r.net_id), {"p": body.global_position, "y": body.rotation.y, "v": [0.0, 0.0], "ts": Time.get_ticks_usec() / 1.0e6})
			continue
		# Each input the joiner sent is ONE tick of its body, run in order when it arrives (so the host's body for input n is where the joiner's
		# prediction put it for input n). A late packet: the body waits a tick and catches up next tick (at most 4 a tick; a backlog past
		# ~200 ms is cut to the newest, latency over backlog). Nothing is invented on a starved tick.
		var q: Array = r.q
		while q.size() > 12:
			var dropped: Dictionary = q.pop_front()
			if OS.get_environment("NET_PRED_DUMP") == "1":
				print("HDROP seq %d b %d" % [int(dropped.seq), int(dropped.b)])
		var ran := 0
		while not q.is_empty() and ran < 4:
			var inp: Dictionary = q.pop_front()
			r.last_seq = int(inp.seq)
			body.rotation.y = float(inp.yaw)
			body.eye.rotation.x = float(inp.pitch)
			body.tick(dt, _cmd_of(inp))
			ran += 1
			if OS.get_environment("NET_PRED_DUMP") == "1" and (int(inp.b) != 0 or not body.is_on_floor()):
				print("HSEQ %d b %d y %.3f floor %s" % [int(inp.seq), int(inp.b), body.global_position.y, str(body.is_on_floor())])
		r["starved"] = int(r.get("starved", 0)) + (1 if ran == 0 else 0)
		r["caught_up"] = int(r.get("caught_up", 0)) + (1 if ran > 1 else 0)
		var px = proxy_dir.by_id.get(int(r.net_id))
		if px != null and is_instance_valid(px):
			px.collision_layer = 0
			px.collision_mask = 0
		proxy_dir.note_state(int(r.net_id), {"p": body.global_position, "y": body.rotation.y, "v": [body.velocity.x, body.velocity.z], "ts": Time.get_ticks_usec() / 1.0e6})
	# orders that arrived since the last tick go through the one door now
	var t_apply := now_ms()
	while not orders_q.is_empty():
		var o: Dictionary = orders_q.pop_front()
		var res := _apply_order(o)
		var b := S.buf(T_ORDER_ACK)
		b.put_u32(int(o.id))
		b.put_u16(clampi(t_apply - int(o.rx), 0, 65535))
		b.put_utf8_string(res)
		session.send(int(o.peer), b.data_array, S.CH_CTRL, true)
	# Step 5: this tick's NPC shots, one packet (more only past SHOT_PKT_MAX_BYTES)
	if not _shot_batch.is_empty():
		_flush_npc_shots()
	# snapshots
	var every := maxi(1, int(round(float(phys_hz) / float(L.value("snap_hz", 20)))))
	if L.control() == "fullworld":
		every = 1
	if tick_n % every == 0 and not remotes.is_empty():
		_host_snapshot()


var order_log: Array = []      ## host: {squad, kind, t, pos0: {nid: Vector3}} (NET-SQUAD reads who moved after the order)


func squad_members(squad_id: String) -> Dictionary:
	var out := {}
	var d = game.get("soldiers")
	if d == null or d.get("soldiers") == null:
		return out
	for s in d.soldiers:
		if is_instance_valid(s) and String(s.get("squad")) == squad_id and bool(s.get("alive")):
			out[int(ids.get(s.get_instance_id(), 0))] = s
	return out


func _apply_order(o: Dictionary) -> String:
	if String(o.kind).find("#") > 0:   # LANVEH (Step 5.3): a joiner's pad buy or tac-map vehicle order
		var pid := int(o.peer)
		if not session.roster.has(pid) or not remotes.has(pid):
			return "player no longer in this game"
		# The control channel is ordered. Replay the last result only on this live connection.
		var remote: Dictionary = remotes[pid]
		var prev_id := int(remote.get("vehicle_order_id", -1))
		if int(o.id) == prev_id and String(o.kind) == String(remote.get("vehicle_kind", "")):
			return String(remote.vehicle_result)
		if int(o.id) <= prev_id:
			return "stale vehicle order"
		var lres: String = load("res://fps/v69/lanveh/lanveh.gd").apply(game, o)
		remote.vehicle_order_id = int(o.id)
		remote.vehicle_kind = String(o.kind)
		remote.vehicle_result = lres
		print("NETORDER host applied %s %s from %s: %s (held %d ms on the host)" % [String(o.kind), String(o.squad), String(o.who), lres if lres != "" else "taken", now_ms() - int(o.rx)])
		return lres
	var d = game.get("soldiers")
	var at: Vector3 = o.at
	var p0 := {}
	var mem := squad_members(String(o.squad))
	for nid in mem:
		p0[nid] = (mem[nid] as Node3D).global_position
	order_log.append({"squad": String(o.squad), "kind": String(o.kind), "t": now_ms(), "pos0": p0})
	var res: String = load("res://fps/v58/squad_v58.gd").give(d, String(o.squad), String(o.kind), at, "player", "net:%s" % String(o.who))
	print("NETORDER host applied %s %s at %s from %s: %s (held %d ms on the host)" % [String(o.kind), String(o.squad), str(at.round()), String(o.who), res if res != "" else "taken", now_ms() - int(o.rx)])
	return res


func _capture() -> Dictionary:
	var w := {}
	w[1] = _rec_player(game.player, float(game.vitals.health) if game.get("vitals") != null else 100.0)
	for pid in remotes:
		var r: Dictionary = remotes[pid]
		if is_instance_valid(r.body):
			w[int(r.net_id)] = _rec_player(r.body, float(r.get("hp", 100.0)))
	for nm in held:
		if is_instance_valid(held[nm].body):
			w[int(held[nm].nid)] = _rec_player(held[nm].body, float(held[nm].hp))      # a held body stays in the world (it stands where it was)
	var d = game.get("soldiers")
	if d != null and d.get("soldiers") != null:
		for s in d.soldiers:
			if not is_instance_valid(s) or not (s is Node3D):
				continue
			var iid: int = s.get_instance_id()
			var nid: int = ids.get(iid, 0)
			if nid == 0:
				nid = next_id
				next_id += 1
				ids[iid] = nid
				spawned[nid] = {"kind": KIND_SOLDIER, "ty": String(s.get("type_id")), "gun": _gun_of(s),
					"team": String(s.get("team")), "squad": String(s.get("squad")) if s.get("squad") != null else "", "name": ""}
				_send_spawn(0, nid)
			w[nid] = _rec_soldier(s)
	if L.control() == "fullworld":
		for v in game.vehicles:
			if v == null or not is_instance_valid(v):
				continue
			var vid: int = v.get_instance_id()
			var vn: int = ids.get(vid, 0)
			if vn == 0:
				vn = next_id
				next_id += 1
				ids[vid] = vn
			var lv: Vector3 = v.get("linear_velocity") if v.get("linear_velocity") != null else (v.get("velocity") if v.get("velocity") != null else Vector3.ZERO)
			w[vn] = C.make(v.global_position, v.global_rotation.y, v.global_rotation.x, lv, 0, 0, 1)
	# soldiers that are gone (reaped): a reliable despawn
	for nid in spawned.keys():
		if int(spawned[nid].kind) == KIND_SOLDIER and not w.has(nid):
			spawned.erase(nid)
			var b := S.buf(T_DESPAWN)
			b.put_u16(int(nid))
			session.send(0, b.data_array, S.CH_CTRL, true)
	return w


static func _gun_of(s: Node) -> String:
	var w = s.get("weapon")
	if w != null and w.get("id") != null and String(w.id) != "":
		return String(w.id)
	if s.get("gun_id") != null:
		return String(s.gun_id)
	return "assault_rifle"


func _rec_player(p: CharacterBody3D, hp := 100.0) -> PackedInt32Array:
	var f := C.F_ALIVE | (C.F_CROUCH if bool(p.get("crouched")) else 0) | (0 if p.is_on_floor() else C.F_AIRBORNE)
	var pitch: float = p.eye.rotation.x if p.get("eye") != null else 0.0
	return C.make(p.global_position, p.rotation.y, pitch, p.velocity, hp, 0, f)


func _rec_soldier(s: Node3D) -> PackedInt32Array:
	var f := (C.F_ALIVE if bool(s.get("alive")) else 0) | (C.F_CROUCH if float(s.get("crouch") if s.get("crouch") != null else 0.0) > 0.5 else 0) | (C.F_TRIGGER if bool(s.get("trigger")) else 0)
	var v: Vector3 = s.get("velocity") if s.get("velocity") != null else Vector3.ZERO
	return C.make(s.global_position, s.rotation.y, 0.0, v, float(s.get("hp") if s.get("hp") != null else 0.0), float(s.get("shield") if s.get("shield") != null else 0.0), f)


func _host_snapshot() -> void:
	var t0 := Time.get_ticks_usec()
	snap_seq += 1
	var cur := _capture()
	hist[snap_seq] = cur
	hist_ms[snap_seq] = now_ms()
	var keep := int(L.value("hist", 64))
	if hist.has(snap_seq - keep):
		hist.erase(snap_seq - keep)
		hist_ms.erase(snap_seq - keep)
	var nodelta := L.control() in ["nodelta", "fullworld"]
	var counts := []
	for pid in remotes:
		var r: Dictionary = remotes[pid]
		var base_seq := int(r.acked)
		if nodelta or not hist.has(base_seq):
			base_seq = 0
		var base: Dictionary = hist[base_seq] if base_seq != 0 else {}
		var b := S.buf(T_SNAP)
		b.put_u32(snap_seq)
		b.put_u32(base_seq)
		b.put_u32(tick_n)
		b.put_u32(hist_ms[snap_seq])
		b.put_u32(int(r.last_seq))
		b.put_u16(int(r.net_id))
		C.encode_world(base, cur, b, counts)
		# NET-DELTA: of the things sent, how many the joiner already had exactly as they are (its acked snapshot): "send only changes" says none
		var had: Dictionary = hist.get(int(r.acked), {})
		var same := 0
		if base_seq == 0 and not had.is_empty():
			for id in cur:
				if had.has(id) and had[id] == cur[id]:
					same += 1
		resent_same += same
		things_sent += int(counts[0])
		session.send(int(pid), b.data_array, S.CH_SNAP, false)
	host_cost_ms.append((Time.get_ticks_usec() - t0) / 1000.0)
	if host_cost_ms.size() > 4000:
		host_cost_ms.pop_front()


## the host's place of a thing at host time t_ms (between the two captures around it); null when out of the window
func _host_pos_at(nid: int, t_ms: float) -> Variant:
	var a := -1
	var bseq := -1
	for sq in hist_ms:
		if float(hist_ms[sq]) <= t_ms and (a < 0 or int(hist_ms[sq]) > int(hist_ms[a])):
			a = sq
		if float(hist_ms[sq]) >= t_ms and (bseq < 0 or int(hist_ms[sq]) < int(hist_ms[bseq])):
			bseq = sq
	if a < 0 or bseq < 0 or not hist[a].has(nid) or not hist[bseq].has(nid):
		return null
	var pa := C.pos(hist[a][nid])
	var pb := C.pos(hist[bseq][nid])
	var span := float(hist_ms[bseq]) - float(hist_ms[a])
	return pa if span <= 0.0 else pa.lerp(pb, (t_ms - float(hist_ms[a])) / span)


const _WORLD_TYPES := [T_SPAWN, T_DESPAWN, T_ORDER, T_ORDER_ACK, T_VIEW, T_HELLO_WORLD, T_SHOT, T_HIT, T_SHOTS, T_SNAP, T_INPUT]
const INPUT_REC_BYTES := 11           ## seq u32, mx i8, my i8, buttons u8, yaw u16, pitch i16
const VIEW_REC_BYTES := 21            ## nid u16, cat u8, host ms u32, delay u16, drawn 3 x i32 cm
const NET_STR_MAX := 256              ## names, squads, order kinds, reasons, hit parts: far longer than any the game makes
const DamageF6 := preload("res://fps/combat/damage.gd")   # Step 6f: the one damage call


## Step 5.1: every packet is read through SafeBuf (size-checked); a short or malformed one is dropped whole before it changes anything.
func _on_packet(from: int, t: int, b: StreamPeerBuffer) -> void:
	if not (t in _WORLD_TYPES):
		return
	b.seek(1)      # right after the type byte, whoever read the buffer before us
	var r = SafeBuf.new(b)
	if role == "host":
		match t:
			T_HELLO_WORLD:
				if not session.roster.has(from):
					return
				if not remotes.has(from):
					_add_remote(from)
				elif session.is_started and session.wide.has(from):
					_pending_narrow[from] = true
			T_INPUT:
				var rm = remotes.get(from)
				if rm == null:
					return
				var ack: int = r.u32()
				var n: int = r.count_u8(INPUT_REC_BYTES, 64)      # the joiner sends at most 32
				if not r.ok:
					return
				var recs: Array = []
				for i in n:
					recs.append({"seq": r.u32(), "mx": r.i8(), "my": r.i8(), "b": r.u8(), "yaw": float(r.u16()) / 65535.0 * TAU, "pitch": float(r.i16()) / 10000.0})
				if not r.ok:
					return
				if ack > int(rm.acked) and hist.has(ack):
					rm.acked = ack
				var last_q := int(rm.last_seq)
				if not (rm.q as Array).is_empty():
					last_q = int(rm.q.back().seq)
				for rec in recs:
					if OS.get_environment("NET_PRED_DUMP") == "1" and int(rec.b) & B_JUMP:
						print("HRX seq %d b %d last_q %d qlen %d" % [int(rec.seq), int(rec.b), last_q, (rm.q as Array).size()])
					if int(rec.seq) > last_q:
						if int(rec.seq) > last_q + 1:
							rm["lost_inputs"] = int(rm.get("lost_inputs", 0)) + int(rec.seq) - last_q - 1
							if OS.get_environment("NET_PRED_DUMP") == "1":
								print("HGAP %d..%d lost" % [last_q + 1, int(rec.seq) - 1])
						rm.q.append(rec)
						last_q = int(rec.seq)
			T_ORDER:
				var oid0: int = r.u32()
				var squad: String = r.utf8(NET_STR_MAX)
				var kind: String = r.utf8(NET_STR_MAX)
				var at: Vector3 = r.v3_f32()
				if not r.ok or not at.is_finite():
					return
				orders_q.append({"peer": from, "rx": now_ms(), "id": oid0, "squad": squad, "kind": kind, "at": at, "who": String(session.roster.get(from, {}).get("name", "?"))})
			T_HIT:
				_host_hit(from, r)
			T_VIEW:
				var n2: int = r.count_u8(VIEW_REC_BYTES, 64)      # the joiner sends at most 12
				if not r.ok:
					return
				var rows: Array = []
				for i in n2:
					var nid: int = r.u16()
					var cat := "player" if r.u8() == 0 else "squad"
					var host_t := float(r.u32())
					var delay := float(r.u16())      # how far behind the joiner says it draws (its motion layer's own delay)
					var drawn := Vector3(r.v3_i32()) * 0.01
					rows.append([nid, cat, host_t, delay, drawn])
				if not r.ok:
					return
				for row in rows:
					var nid: int = row[0]
					var cat: String = row[1]
					var host_t: float = row[2]
					var delay: float = row[3]
					var drawn: Vector3 = row[4]
					var at = _host_pos_at(nid, host_t - delay)
					if at != null:
						view_err[cat].append(Vector2(drawn.x - at.x, drawn.z - at.z).length())
					var best := INF
					for k in DELAYS:
						var at2 = _host_pos_at(nid, host_t - delay + float(k))
						if at2 != null:
							var e2 := Vector2(drawn.x - at2.x, drawn.z - at2.z).length()
							best = minf(best, e2)
							var key := "%s|%d" % [cat, k]
							if not view_by_shift.has(key):
								view_by_shift[key] = []
							view_by_shift[key].append(e2)
					if best < INF:
						view_err_best[cat].append(best)
		return
	# ---- joiner ----
	match t:
		T_SPAWN:
			var nid: int = r.u16()
			var i := {"kind": r.u8(), "peer": r.u32()}
			for k in ["ty", "gun", "team", "squad", "name"]:
				i[k] = r.utf8(NET_STR_MAX)
			if not r.ok:
				return
			spawned[nid] = i
			if int(i.peer) == session.my_id and int(i.kind) == KIND_PLAYER:
				my_net_id = nid
			elif cw != null and cw.has_method("note_spawn"):
				cw.note_spawn(nid, i)
		T_DESPAWN:
			var nid2: int = r.u16()
			if not r.ok:
				return
			spawned.erase(nid2)
			if cw != null and cw.has_method("note_despawn"):
				cw.note_despawn(nid2)
		T_SNAP:
			_client_snap(r)
		T_SHOT:
			_client_shot(r)
		T_SHOTS:
			_client_shots(r)
		T_ORDER_ACK:
			var oid: int = r.u32()
			var hold: int = r.u16()
			var res: String = r.utf8(NET_STR_MAX)
			if not r.ok:
				return
			if orders_out.has(oid):
				var o2: Dictionary = orders_out[oid]
				orders_out.erase(oid)
				var rx := now_ms()
				var rt := float(rx - int(o2.sent) - hold)
				var land := float(int(o2.sent) - int(o2.press)) + rt * 0.5 + float(hold)
				order_land_ms.append(land)
				order_results.append(res)
				load("res://fps/v69/lanveh/lanveh.gd").on_ack(game, String(o2.kind), res)   # LANVEH (Step 5.3): the answer to a pad buy
				if res != "" and game.get("possession") != null and L.control() != "noreason":
					game.possession.message = "Order refused: %s" % res      # NET_V67 CORE: the host's reason, on this screen
				print("NETORDER %s %s landed on the host after %.0f ms (press->send %d, wire %.0f, host held %d): %s" % [String(o2.kind), String(o2.squad), land, int(o2.sent) - int(o2.press), rt * 0.5, hold, res if res != "" else "taken"])


# =================================================================================================================================================
# JOINER
# =================================================================================================================================================

func host_ms_now() -> float:
	return float(now_ms()) + (clock_off if clock_off != INF else 0.0)


func _client_snap(r) -> void:
	var seq: int = r.u32()
	var base_seq: int = r.u32()
	var srv_tick: int = r.u32()
	var srv_ms: int = r.u32()
	var ack_in: int = r.u32()
	var own: int = r.u16()
	snaps_in += 1
	if not r.ok:
		snaps_dropped += 1      # Step 5.1: a header cut short: dropped (counted, like a late or baseless one)
		return
	if seq <= c_latest:
		snaps_dropped += 1
		return
	var base: Dictionary = {}
	if base_seq != 0:
		if not c_hist.has(base_seq):
			snaps_dropped += 1
			return
		base = c_hist[base_seq]
	var w := C.decode_world(base, r.b)      # codec reads the body through its own SafeBuf (a broken body comes back "__broken")
	if w.has("__broken"):
		snaps_dropped += 1
		return
	c_hist[seq] = w
	c_latest = seq
	c_acked = seq
	for k in c_hist.keys():
		if int(k) < seq - int(L.value("hist", 64)):
			c_hist.erase(k)
	# the host's clock: host ms at the capture + half the round trip = now
	var sample: float = float(srv_ms) + session.rtt_ms(1) * 0.5 - float(now_ms())
	# the least-delayed snapshot tells the truth (a late one only arrived late): follow the largest sample, let it sink 0.05 ms a snapshot (1 ms/s:
	# two clocks drift far less) so a one-off early reading cannot hold it; a jump over 250 ms (a host restart) re-anchors
	if clock_off == INF or absf(sample - clock_off) > 250.0 or sample > clock_off:
		clock_off = sample
	else:
		clock_off -= 0.05
	my_net_id = own
	_srv_tick = srv_tick
	_srv_tick_at = now_ms()
	var ts := (float(srv_ms) - clock_off) / 1000.0      # the capture time on THIS machine's clock (seconds): the motion layer draws behind it
	for nid in w:
		var rec: PackedInt32Array = w[nid]
		if int(nid) == own:
			_reconcile(rec, ack_in)
			_own_hp(float(rec[C.R_HP]))
			continue
		if cw != null and cw.has_method("note_state") and (base.get(nid, PackedInt32Array()) != rec or not cw.by_id.has(nid)):
			var v := C.vel(rec)
			var yaw := C.dq_yaw(rec[C.R_YAW])
			cw.note_state(int(nid), {"p": C.pos(rec), "y": yaw, "v": [v.x, v.z], "hp": float(rec[C.R_HP]), "sh": float(rec[C.R_SH]),
				"al": rec[C.R_FLG] & C.F_ALIVE != 0, "cr": 1.0 if rec[C.R_FLG] & C.F_CROUCH != 0 else 0.0, "ts": ts, "sp": Vector2(v.x, v.z).length(),
				"lk": yaw, "tr": 1 if rec[C.R_FLG] & C.F_TRIGGER != 0 else 0, "av": 1 if rec[C.R_FLG] & C.F_TRIGGER != 0 else 0, "rs": 1.0 if rec[C.R_FLG] & C.F_TRIGGER != 0 else 0.0})
				# (soldier.apply_net_state reads the walk velocity "v" and the gun pose only with "lk": the proxy walks and raises its gun as the host's does)


func _reconcile(r: PackedInt32Array, ack_in: int) -> void:
	host_ack_in = maxi(host_ack_in, ack_in)
	var p: CharacterBody3D = game.player
	if p == null:
		return
	var host_pos := C.pos(r)
	if not have_body:
		# the first snapshot: the host placed our body; stand there
		have_body = true
		p.global_position = host_pos
		p.velocity = Vector3.ZERO
		p.rotation.y = C.dq_yaw(r[C.R_YAW])
		p.reset_physics_interpolation()
		p.sync_camera()
		print("NET join: my body is net id %d at %s" % [my_net_id, str(host_pos.snapped(Vector3.ONE * 0.01))])
		return
	if load("res://fps/v67/vehnet/vehnet.gd").skip_reconcile():   # V67 VEHNET: seated (or just stood up), the vehicle carries the body
		return
	if ack_in == 0 or not pending.has(ack_in):
		return
	var pe: Dictionary = pending[ack_in]
	for k in pending.keys():
		if int(k) <= ack_in:
			pending.erase(k)
	if pe.pos == Vector3.INF:
		return
	var off: Vector3 = host_pos - (pe.pos as Vector3)
	var err := off.length()
	pred_err.append(err)
	if OS.get_environment("NET_PRED_DUMP") == "1":
		print("PREDDUMP seq %d err %.3f off %s pending %d" % [ack_in, err, str(off.snapped(Vector3.ONE * 0.001)), pending.size()])
	if err > float(L.value("snap_err_m", 0.5)):
		corrections.snap += 1
		# put where the host says (with its speed), then the inputs the host has not seen yet, replayed
		var keep_yaw := p.rotation.y
		p.global_position = host_pos
		p.velocity = C.vel(r)
		var dt := 1.0 / float(phys_hz)
		var seqs := pending.keys()
		seqs.sort()
		for sq in seqs:
			var e: Dictionary = pending[sq]
			p.rotation.y = float(e.yaw)
			p.tick(dt, e.cmd)
			e.pos = p.global_position
		p.rotation.y = keep_yaw
		p.reset_physics_interpolation()
		p.sync_camera()
	elif err > 0.01:
		corrections.blend += 1
		var k2 := float(L.value("blend", 0.2))
		var shift := off * k2
		p.global_position += shift
		for sq in pending:
			if pending[sq].pos != Vector3.INF:
				pending[sq].pos += shift


func _client_after_tick(dt: float) -> void:
	if have_body and game.player != null and pending.has(in_seq) and pending[in_seq].pos == Vector3.INF:
		pending[in_seq].pos = game.player.global_position      # where the game's own tick put the body for this input
		if OS.get_environment("NET_PRED_DUMP") == "1" and (not game.player.is_on_floor() or int(sent_inputs.back().b) != 0):
			print("CSEQ %d b %d y %.3f floor %s" % [in_seq, int(sent_inputs.back().b), game.player.global_position.y, str(game.player.is_on_floor())])
	while pending.size() > 240:
		var ks := pending.keys()
		ks.sort()
		pending.erase(ks[0])
	# VIEW reports: what this screen draws, for the host to check against its own history
	_view_t += dt
	if _view_t >= 1.0 / float(L.value("view_report_hz", 4)) and cw != null and clock_off != INF:
		_view_t = 0.0
		var rows: Array = []
		for nid in spawned:
			var i: Dictionary = spawned[nid]
			if int(nid) == my_net_id:
				continue
			var cat := -1
			if int(i.kind) == KIND_PLAYER:
				cat = 0
			elif String(i.squad) != "" and String(i.squad) == watch_squad:
				cat = 1
			if cat < 0:
				continue
			var dp = cw.drawn_pos(int(nid))
			if dp != null:
				rows.append([int(nid), cat, dp, cw.drawn_delay_ms(int(nid))])
		if not rows.is_empty():
			var b := S.buf(T_VIEW)
			b.put_u8(mini(rows.size(), 12))
			var hm := host_ms_now()
			for i2 in mini(rows.size(), 12):
				var row: Array = rows[i2]
				b.put_u16(row[0])
				b.put_u8(row[1])
				b.put_u32(int(hm))
				b.put_u16(clampi(int(float(row[3])), 0, 65535))
				var dp2: Vector3 = row[2]
				b.put_32(int(roundf(dp2.x * 100.0)))
				b.put_32(int(roundf(dp2.y * 100.0)))
				b.put_32(int(roundf(dp2.z * 100.0)))
			session.send(1, b.data_array, S.CH_SNAP, false)


var watch_squad := ""     ## the squad the joiner ordered (its soldiers' drawn places are reported too)


## fps/v58/squad_v58.gd give() on the joiner: the order goes to the host (the joiner's own sim runs no squads). press_ms: when the key or click came.
func send_order(squad_id: String, kind: String, at: Vector3, press_ms: int) -> bool:
	_order_id += 1
	watch_squad = squad_id
	var b := S.buf(T_ORDER)
	b.put_u32(_order_id)
	b.put_utf8_string(squad_id)
	b.put_utf8_string(kind)
	b.put_float(at.x)
	b.put_float(at.y)
	b.put_float(at.z)
	var t := now_ms()
	orders_out[_order_id] = {"press": press_ms if press_ms > 0 else t, "sent": t, "kind": kind, "squad": squad_id}
	if not session.send(1, b.data_array, S.CH_CTRL, true):
		orders_out.erase(_order_id)
		return false
	print("NETORDER tx %s %s at %s (order %d)" % [kind, squad_id, str(at.round()), _order_id])
	return true


# =================================================================================================================================================
# numbers
# =================================================================================================================================================

func stats_line() -> String:
	if role == "host":
		var vp := view_p95("player")
		var vs := view_p95("squad")
		return "NETSTAT host snaps %d, joiners %d, hostcost p95 %.2f ms max %.2f ms, view err player p95 %.3f m (one run shift %+d ms; at the stated delay %.3f; per-sample best %.3f), squad p95 %.3f m (shift %+d ms; stated %.3f), resent unchanged %d of %d things sent, wire out %d B in %d B" % [
			snap_seq, remotes.size(), pct(host_cost_ms, 0.95), pct(host_cost_ms, 1.0), float(vp[0]), int(vp[1]), pct(view_err.player, 0.95), pct(view_err_best.player, 0.95),
			float(vs[0]), int(vs[1]), pct(view_err.squad, 0.95), resent_same, things_sent, session.wire_out, session.wire_in]
	return "NETSTAT join snaps in %d dropped %d, pred err p95 %.3f m (n %d, snaps %d, blends %d), order land p95 %.0f ms (n %d), rtt %.0f ms, wire out %d B in %d B" % [
		snaps_in, snaps_dropped, pct(pred_err, 0.95), pred_err.size(), corrections.snap, corrections.blend, pct(order_land_ms, 0.95), order_land_ms.size(), session.rtt_ms(1), session.wire_out, session.wire_in]


# =================================================================================================================================================
# NET_V67 CORE (Claude1, 2 Dec): SHOT 26, HIT 27, the joiner's hit points, a rejoin, the soft pause
# =================================================================================================================================================

static func gun_to_id(gun: String) -> int:
	var i := GUN_IDS.find(gun)
	return i if i >= 0 else SHOT_GUN_OTHER


static func gun_from_id(gid: int) -> String:
	return GUN_IDS[gid] if gid >= 0 and gid < GUN_IDS.size() else ""


static func _cm(c: float) -> int:
	return clampi(int(roundf(c * 100.0)), -2147483647, 2147483647)


## host: the director's net_shot_hook (fps/merge02/director.gd fire_shot): every NPC shot, once, to every joiner. kind 0 hitscan (v = the end),
## 1 bolt / 2 heavy bolt (v = velocity, life s). Step 5: queued here and sent with the rest of this tick's shots as ONE unreliable T_SHOTS packet
## (_flush_npc_shots, from _host_tick), not one reliable packet a round. The record carries everything the old SHOT 26 did (its host tick is the
## batch header's). REACH_NET_CONTROL=relshot: the old way (one reliable SHOT 26 a round, ch 2), as the gauges' comparison.
func _on_npc_shot(shooter, origin: Vector3, v: Vector3, kind: int, life: float) -> void:
	if role != "host" or remotes.is_empty() or not session.is_started:
		return
	shot_seq += 1
	if L.control() == "dropshot":
		return
	var snid := 0
	var team_u8 := 0
	var gun := ""
	if shooter != null and is_instance_valid(shooter):
		snid = int(ids.get(shooter.get_instance_id(), 0))
		team_u8 = 1 if String(shooter.get("team")) == "cov" else 0
		gun = _gun_of(shooter)
	var spd := clampi(int(roundf(v.length() * 10.0)) if kind != 0 else 0, 0, 65535)
	var life_ms := clampi(int(roundf(life * 1000.0)), 0, 65535)
	if L.control() == "relshot":
		var b := S.buf(T_SHOT)
		b.put_u32(shot_seq)
		b.put_u32(tick_n)
		b.put_u16(snid)
		b.put_u8(kind)
		for c in [origin.x, origin.y, origin.z, v.x, v.y, v.z]:
			b.put_32(_cm(c))
		b.put_u16(spd)
		b.put_u16(life_ms)
		b.put_u8(team_u8)
		b.put_utf8_string(gun)
		session.send(0, b.data_array, S.CH_EVT, true)
		shots_sent.append(shot_seq)
		net_shot_packets_sent += 1
		net_shot_bytes_sent += b.data_array.size()
		return
	if _shot_batch.is_empty():
		_shot_batch_tick = tick_n
	_shot_batch.append([shot_seq, snid, kind, origin, v, spd, life_ms, team_u8, gun])


## host: this tick's shots, as few T_SHOTS packets as fit (one unless the batch passes SHOT_PKT_MAX_BYTES: about 32 rounds; never past 255 a packet)
func _flush_npc_shots() -> void:
	if _shot_batch.is_empty():
		return
	if role != "host" or remotes.is_empty() or session == null or not session.is_started:
		_shot_batch.clear()
		return
	var total := _shot_batch.size()
	var idx := 0
	while idx < total:
		var b := S.buf(T_SHOTS)
		b.put_u32(_shot_batch_tick)
		var cnt_pos := b.get_position()
		b.put_u8(0)
		var cnt := 0
		while idx < total and cnt < 255:
			var s: Array = _shot_batch[idx]
			var gun := String(s[8])
			var gid := gun_to_id(gun)
			var name_b := PackedByteArray()
			if gid == SHOT_GUN_OTHER:
				name_b = gun.to_utf8_buffer()
				if name_b.size() > SHOT_GUN_NAME_MAX:
					name_b = PackedByteArray()      # not a gun id this build knows: sent as "" (the joiner draws by kind and team, not by gun)
			var rec_bytes := SHOT_REC_BYTES + (4 + name_b.size() if gid == SHOT_GUN_OTHER else 0)
			if cnt > 0 and b.get_position() + rec_bytes > SHOT_PKT_MAX_BYTES:
				break
			var o: Vector3 = s[3]
			var v: Vector3 = s[4]
			b.put_u32(int(s[0]))
			b.put_u16(int(s[1]))
			b.put_u8(int(s[2]))
			b.put_32(_cm(o.x))
			b.put_32(_cm(o.y))
			b.put_32(_cm(o.z))
			b.put_32(_cm(v.x))
			b.put_32(_cm(v.y))
			b.put_32(_cm(v.z))
			b.put_u16(int(s[5]))
			b.put_u16(int(s[6]))
			b.put_u8(int(s[7]))
			b.put_u8(gid)
			if gid == SHOT_GUN_OTHER:
				b.put_u32(name_b.size())
				if not name_b.is_empty():
					b.put_data(name_b)
			shots_sent.append(int(s[0]))
			cnt += 1
			idx += 1
		var end := b.get_position()
		b.seek(cnt_pos)
		b.put_u8(cnt)
		b.seek(end)
		session.send(0, b.data_array, S.CH_SNAP, false)
		net_shot_packets_sent += 1
		net_shot_bytes_sent += b.data_array.size()
	_shot_batch.clear()


## joiner: a T_SHOTS batch. Every record is read and checked first; only a whole, well-formed packet draws anything (a short or bad one is dropped).
func _client_shots(r) -> void:
	var tk: int = r.u32()
	var cnt: int = r.count_u8(SHOT_REC_BYTES, 255)
	if not r.ok or cnt == 0:
		return
	var recs: Array = []
	for j in cnt:
		var rec := _read_shot_rec(r, tk, true)
		if not r.ok:
			return
		recs.append(rec)
	for rec in recs:
		_draw_shot_rec(rec)


## joiner: a single SHOT 26 (the old reliable one: a relshot host, or an older host build)
func _client_shot(r) -> void:
	var sid: int = r.u32()
	var tk: int = r.u32()
	var rec := _read_shot_rec(r, tk, false, sid)
	if r.ok:
		_draw_shot_rec(rec)


## one shot record off the wire. batched: T_SHOTS layout (id first, u8 gun id); else SHOT 26's tail (id and tick already read, gun as a string).
## Values out are exactly what the old _client_shot made. A bad kind marks the reader not ok (nothing a host sends).
func _read_shot_rec(r, tk: int, batched: bool, sid: int = 0) -> Dictionary:
	if batched:
		sid = r.u32()
	var snid: int = r.u16()
	var kind: int = r.u8()
	var o := Vector3(r.i32(), r.i32(), r.i32()) * 0.01
	var v := Vector3(r.i32(), r.i32(), r.i32()) * 0.01
	var speed := float(r.u16()) * 0.1
	var life := float(r.u16()) / 1000.0
	var team := "cov" if r.u8() == 1 else "unsc"
	var gun := ""
	if batched:
		var gid: int = r.u8()
		gun = r.utf8(SHOT_GUN_NAME_MAX) if gid == SHOT_GUN_OTHER else gun_from_id(gid)
	else:
		gun = r.utf8(SHOT_GUN_NAME_MAX)
	if kind > 2:
		r.ok = false
	return {"sid": sid, "tk": tk, "snid": snid, "kind": kind, "o": o, "v": v, "speed": speed, "life": life, "team": team, "gun": gun}


## joiner: draw it once, aged by how many host ticks old it is (the host tick now = the newest snapshot's + the local time since)
func _draw_shot_rec(rec: Dictionary) -> void:
	var sid := int(rec.sid)
	if shots_rx.has(sid):
		return      # never twice
	shots_rx[sid] = true
	var now_tick := float(_srv_tick) + float(now_ms() - _srv_tick_at) / 1000.0 * float(phys_hz)
	var age := clampf((now_tick - float(rec.tk)) / float(phys_hz), 0.0, 2.0) if _srv_tick > 0 else 0.0
	if cw != null and cw.has_method("draw_shot"):
		cw.draw_shot(int(rec.kind), rec.o, rec.v, float(rec.life), age, int(rec.snid), String(rec.team))


## joiner: a hit the player's gun made on a proxy (client_world.emit / player_hit): the claim. Body: claim seq u32, host ms u32 (the host time the
## player was looking at: now minus that proxy's draw delay), target net id u16, part, origin 3xi32 cm, end 3xi32 cm, damage u16 x10, gun.
func send_hit(target_nid: int, part: String, dmg: float, gun: String, shot: Dictionary) -> void:
	if role != "join" or clock_off == INF:
		return
	hits_out += 1
	var o: Vector3 = shot.get("origin", game.player.global_position + Vector3.UP * 1.6)
	var e: Vector3 = shot.get("end", o)
	var seen: float = host_ms_now() - (float(cw.drawn_delay_ms(target_nid)) if cw != null else 100.0)
	_put_hit(hits_out, int(seen), target_nid, part, o, e, dmg, gun)


func _put_hit(seq: int, host_ms: int, target_nid: int, part: String, o: Vector3, e: Vector3, dmg: float, gun: String) -> void:
	var b := S.buf(T_HIT)
	b.put_u32(seq)
	b.put_u32(host_ms)
	b.put_u16(target_nid)
	b.put_utf8_string(part)
	for c in [o.x, o.y, o.z, e.x, e.y, e.z]:
		b.put_32(int(roundf(c * 100.0)))
	b.put_u16(clampi(int(roundf(dmg * 10.0)), 0, 65535))
	b.put_utf8_string(gun)
	session.send(1, b.data_array, S.CH_CTRL, true)


## host: the claim re-checked against the host's own record (what the joiner could have seen), then applied as the director applies a player round
func _host_hit(from: int, sb) -> void:
	var r = remotes.get(from)
	if r == null:
		return
	var c := {"seq": sb.u32(), "ms": float(sb.u32()), "nid": sb.u16(), "part": sb.utf8(NET_STR_MAX),
		"o": Vector3(sb.v3_i32()) * 0.01, "e": Vector3(sb.v3_i32()) * 0.01,
		"dmg": float(sb.u16()) / 10.0, "gun": sb.utf8(NET_STR_MAX), "peer": from}
	if not sb.ok:
		return      # Step 5.1: a claim cut short is no claim (not counted, not rate-limited, not logged)
	var why := _hit_check(r, c)
	var victim = _soldier_by_nid(int(c.nid))
	if why == "" and victim != null:
		var part := String(c.part) if String(c.part) in ["head", "torso", "arm", "leg"] else "torso"
		victim.take_damage(minf(float(c.dmg), float(DamageF6.claim_row(String(c.gun)).dmg_max)), part, (r.body as Node3D).global_position, -2000 - int(r.net_id), "net_" + String(c.gun))   # Step 6f-3 (RG5-10): credit and aggro to the joiner who fired (-2000 - net id), not the host player (-1000)
		var d = game.get("soldiers")
		if d != null and d.get("stats") != null:
			d.stats.hits = int(d.stats.get("hits", 0)) + 1
		hits_in.applied = int(hits_in.applied) + 1
		why = "applied"
	else:
		hits_in[why] = int(hits_in.get(why, 0)) + 1
	hit_log.append([why, c])
	if hit_log.size() > 400:
		hit_log.pop_front()
	if OS.get_environment("NET_CORE_LOG") == "1" or why != "applied":
		print("NETHIT host %s: claim %d from %s on %d (%s, %.0f dmg)" % [why, int(c.seq), String(r.name), int(c.nid), String(c.part), float(c.dmg)])


func _soldier_by_nid(nid: int):
	var d = game.get("soldiers")
	if d == null or d.get("soldiers") == null:
		return null
	for s in d.soldiers:
		if is_instance_valid(s) and int(ids.get(s.get_instance_id(), 0)) == nid:
			return s
	return null


## "" = good; else the reason it is refused. The trusthit red skips every check but "is there such a soldier".
func _hit_check(r: Dictionary, c: Dictionary) -> String:
	var victim = _soldier_by_nid(int(c.nid))
	if victim == null:
		return "no such soldier"
	if L.control() == "trusthit":
		return ""
	if not bool(victim.alive):
		return "already dead"
	if String(victim.team) == String(spawned.get(int(r.net_id), {}).get("team", "unsc")):
		return "friendly"
	# rate: at most hit_rate_max claims a second (a shotgun's pellets fit)
	var now := now_ms()
	var ht: Array = r.hit_t
	while not ht.is_empty() and now - int(ht[0]) > 1000:
		ht.pop_front()
	if ht.size() >= int(L.value("hit_rate_max", 24)):
		return "rate"
	ht.append(now)
	var row: Dictionary = DamageF6.claim_row(String(c.gun))   # Step 6f-7: the claim's gun picks its checks (a rifle round, a grenade's burst, a ram)
	if float(c.dmg) > float(row.dmg_max):
		return "damage"
	var o: Vector3 = c.o
	var e: Vector3 = c.e
	if row.kind == "round" and o.distance_to(e) > float(row.range_m):
		return "range"
	if row.kind == "burst" and o.distance_to(e) > float(row.radius_m) + 1.0 + 1.2:   # + the chest's height over the burst
		return "range"
	# where the shooter and the target were at the host time the joiner saw (the host's own snapshot record; a little older than that window: too old)
	var t := float(c.ms)
	var me = _host_pos_at(int(r.net_id), t)
	var tg = _host_pos_at(int(c.nid), t)
	if me == null or tg == null:
		me = (r.body as Node3D).global_position
		tg = (victim as Node3D).global_position
		if absf(float(now_ms()) - t) > 1500.0:
			return "too old"
	var tol := float(L.value("hit_tol_m", 1.0))
	if row.kind == "burst":
		if o.distance_to(me) > float(row.reach_m):
			return "not from the body"   # Step 6f-7 (RG5-1): a grenade lands within a throw of him
		o += Vector3.UP * 0.3   # the burst's line of sight starts just above the ground it lies on (as the solo burst's los)
	elif row.kind == "ram":
		var why_ram := _ram_check(int(c.peer), tg, float(row.ram_m), float(row.min_mps))
		if why_ram != "":
			return why_ram
		return ""   # Step 6f-7 (RG5-3): the host's own copy of his vehicle was there and moving: the joiner's RamGate's kill stands
	elif Vector2(o.x - me.x, o.z - me.z).length() > tol + 1.0 or o.y < me.y - 0.5 or o.y > me.y + 2.6:
		return "not from the body"
	if Vector2(e.x - tg.x, e.z - tg.z).length() > tol or e.y < tg.y - 0.4 or e.y > tg.y + 2.4:
		return "target not there"
	# the world in between (not bodies: MASK_LOS = the world and parked hulls); a blocker within 0.4 m of the hit point is the hit's own surface
	var q := PhysicsRayQueryParameters3D.create(o, e, 1 | 4)
	var hit: Dictionary = game.get_world_3d().direct_space_state.intersect_ray(q)
	if not hit.is_empty() and (hit.position as Vector3).distance_to(e) > 0.4:
		return "through the world"
	return ""


## Step 6f-7 (RG5-3): a ram claim: the joiner drives a listed vehicle (VehNet seat, driver) whose host copy is within ram_m of the target and moving.
func _ram_check(pid: int, tg: Vector3, ram_m: float, min_mps: float) -> String:
	var vn = load("res://fps/v67/vehnet/vehnet.gd").node
	if not is_instance_valid(vn):
		return "no vehicle"
	for i in vn.seats.keys():
		if int(vn.seats[i].peer) != pid or String(vn.seats[i].get("role", "driver")) != "driver" or int(i) >= vn.list.size():
			continue
		var v = vn.list[i]
		if not is_instance_valid(v):
			continue
		var p: Vector3 = (v as Node3D).global_position
		if Vector2(p.x - tg.x, p.z - tg.z).length() > ram_m:
			return "ram: vehicle not there"
		var vel: Vector3 = (vn.drive[i].vel as Vector3) if vn.drive.has(i) else ((v as RigidBody3D).linear_velocity if v is RigidBody3D else Vector3.ZERO)
		if Vector2(vel.x, vel.z).length() < min_mps:
			return "ram: not moving"
		return ""
	return "ram: not driving"


## joiner: the host's word on my hit points: a drop is damage to the game's own vitals (its own death and return to the start, as for any hit)
func _own_hp(hp: float) -> void:
	if my_hp >= 0.0 and hp < my_hp - 0.01 and game.get("vitals") != null:
		var d := my_hp - hp
		dmg_taken += d
		DamageF6.apply(game, game.vitals, d, "bullet", {"label": "Enemy fire"}, {"player": "any", "from_host_net": true})   # Step 6f-2 (RG5-7): seated too
	elif my_hp >= 0.0 and my_hp < 99.9 and hp >= 99.9 and game.get("vitals") != null:
		# the host's copy of my body died (its hp is back to full, the body at the start): my own game dies the same death, so both stand at the start
		dmg_taken += my_hp
		deaths_seen += 1
		DamageF6.apply(game, game.vitals, my_hp + 1000.0, "bullet", {"label": "Enemy fire"}, {"player": "any", "from_host_net": true})   # Step 6f-2 (RG5-7): seated too
	my_hp = hp


## joiner: a (re)welcome: the link state starts over; the host keeps (and sends back) the body
func _client_relink() -> void:
	if role != "join":
		return
	have_body = false
	c_hist.clear()
	c_latest = 0
	c_acked = 0
	pending.clear()
	sent_inputs.clear()
	host_ack_in = 0
	clock_off = INF
	my_hp = -1.0
	_srv_tick = 0


## host: one line of the core numbers (the gauge reads them)
func core_line() -> String:
	if role == "host":
		var ref := []
		for k in hits_in:
			if k != "applied":
				ref.append("%s %d" % [k, int(hits_in[k])])
		return "NETCORE host shots sent %d (seq %d), hits applied %d, refused {%s}, held %d, shot packets %d (%d B, each to %d joiners)" % [shots_sent.size(), shot_seq, int(hits_in.applied), ", ".join(ref), held.size(), net_shot_packets_sent, net_shot_bytes_sent, remotes.size()]
	var made: int = int(cw.get("net_tracer_nodes_created")) if cw != null and cw.get("net_tracer_nodes_created") != null else 0
	return "NETCORE join shots drawn %d, hit claims %d, hp %.0f, damage taken %.0f, tracer/bolt nodes made %d" % [shots_rx.size(), hits_out, my_hp, dmg_taken, made]
