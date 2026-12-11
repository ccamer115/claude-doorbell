## V67 VEHNET: vehicles over the network (vehnet_v67 + net_v67; Claude1, 2 Dec 2026; on J-125 netcore v2, proto 3 while on).
## Who decides what:
##   * The HOST simulates every vehicle nobody on a joiner drives (its own, AI crews', parked ones) and sends their state; a joiner draws them
##     ~interp_ms behind on its own copies (kinematic: they never run physics there).
##   * A JOINER drives its own vehicle on its own machine (prediction: the car answers its keys at once) and sends that state every tick; the host
##     checks it (top speed, jump) and moves its copy there (kinematic). A state the host refuses is answered with a correction the joiner snaps to.
##   * SEATS go through the host: the joiner's local boarding is sent as a claim; the host says yes (seat free, not a wreck, its body close enough)
##     or no (the joiner is put out, with the reason). While seated, the host's copy of the joiner's body rides in the seat, hidden.
## Messages (type ids from 28 up, Claude 2 2 Dec; reliable = control channel 0, unreliable = snapshot channel 1):
##   28 VMAP      h->c reliable    the vehicle table (row ids in order); every other message names a vehicle by its index in it
##   29 VSNAP     h->c unreliable  snap_hz: host ms + every vehicle that moved (or every keepalive_s): index, flags, position, rotation, velocity
##   30 VSEAT     c->h reliable    a seat claim: request id, index, enter/exit, role; an exit carries where the joiner's body stood up
##   31 VSEAT_ACK h->c reliable    request id, yes/no, reason (no = the joiner is put out of that seat)
##   32 VDRIVE    c->h unreliable  every tick while the joiner drives: index, seq, position, rotation, velocity, spin
##   36 VVIEW     c->h unreliable  view_hz: where the joiner draws an occupied vehicle (the gauge's FOLLOW check; a few bytes)
##   35 VHIT      c->h reliable    the joiner's round on a vehicle: index, raw damage, label, the hit point in the vehicle's own frame (wheel/tread zones)
##   33 VBOOM     c->h reliable    the joiner's shell or burst: kind (1 shell on one vehicle, 2 burst), where, radius, damage, class, the vehicles it touched/skips
##   34 VHULL     h->c reliable    hull_hz on change + every hull_full_s: index, hit points, max, wreck (the joiner's copies show the host's hull and wrecks)
##   VHIT and VBOOM follow HIT 27's pattern: the host re-checks (rate per joiner, the joiner's body within reach, damage and radius capped) and runs the
##   game's own vehdmg door with them, so the hull, the wheel and tread zones and a wreck happen once, on the host. A joiner never wears a hull itself.
##   A vehicle wrecked with a joiner in it: the host frees the seat, puts the joiner's body out and hurts it like the host's own seated player
##   (wreck_seated_dmg; the joiner dies and comes back as on foot); the joiner's copy turns to a wreck (the explosion drawn, no damage there).
## Off (either switch) = nothing attached, nothing sent, proto 2. Fiction: a video game.
extends Node

const T_VMAP := 28
const T_VSNAP := 29
const T_VSEAT := 30
const T_VSEAT_ACK := 31
const T_VDRIVE := 32
const T_VBOOM := 33
const T_VHULL := 34
const T_VHIT := 35
const T_VVIEW := 36
const DATA := "res://data/v67/vehnet.json"
const L := preload("res://fps/v67/net/loader.gd")
const F_OCC := 1
const F_REMOTE := 2
const F_WRECK := 4
const F_CORR := 8

## gauge controls only (tests/v67vehnet/veh_pair.gd, veh_boom.gd); never set in the game:
##   nosnap | noseatcheck | nodrive | noseat (slice 1); nohit | noboom | localdmg | nohull | nokick (slice 2)
static var control := ""
static var applying := false          ## joiner: the host's hull/wreck being applied (the vehdmg hooks let the game's own calls through)
static var node: Node = null
static var _data = null
static var _flag = null

var game: Node = null
var session: Node = null
var list: Array = []                  ## the vehicle table (both machines build it the same way)
var tick_n := 0
# host
var mapped: Dictionary = {}           ## peer -> true once VMAP went
var sent_last: Dictionary = {}        ## "peer|index" -> [pos, quat, ms]
var seats: Dictionary = {}            ## index -> {peer, role}
var drive: Dictionary = {}            ## index -> {peer, pos, rot, vel, spin, rx_ms, seq, last_ok_pos, last_ok_ms}
var corr_due: Dictionary = {}         ## "peer|index" -> true: the next VSNAP to that peer carries a correction for its own vehicle
var drive_refused := 0
var hist: Dictionary = {}             ## index -> [[host ms, pos]] (VVIEW check)
var view_err: Array = []
# joiner
var map_ok := false
var map_note := "no table yet"
var buf: Dictionary = {}              ## index -> [[host ms, pos, quat, vel]]
var own := -1                         ## the index of the vehicle this joiner drives (-1 none)
var my_seat := -1                     ## the index of the vehicle this joiner sits in
var my_role := ""
var req_id := 0
var seat_acked := 0                   ## 0 waiting, 1 yes, -1 no
var own_corrections := 0
var drive_seq := 0
var _view_t := 0.0
var _left_ms := -100000               ## when this joiner last stood up (the body's reconcile waits a moment)
# slice 2: host
var hull_sent: Dictionary = {}        ## index -> [hp, wreck] last sent
var hull_full_ms := -100000
var _hull_t := 0.0
var claim_q: Dictionary = {}          ## "peer|kind" -> [ms of recent claims]
var hits_ok := 0
var booms_ok := 0
var claims_refused := 0
var kicks := 0
# slice 2: joiner
var hits_out := 0
var booms_out := 0
var hull_rx := 0
var wrecks_seen := 0
var kicked := 0


static func data() -> Dictionary:
	if _data == null:
		var d = JSON.parse_string(FileAccess.get_file_as_string(DATA)) if FileAccess.file_exists(DATA) else null
		_data = d if d is Dictionary else {}
	return _data


static func on() -> bool:
	if _flag == null:
		var env := OS.get_environment("REACH_VEHNET_V67").strip_edges().to_lower()
		_flag = (env == "on") if env in ["on", "off"] else bool((data().get("flags", {}) as Dictionary).get("vehnet_v67", false))
	return bool(_flag)


static func val(k: String, d = null):
	return (data().get("values", {}) as Dictionary).get(k, d)


## session.gd: the protocol this build speaks (3 while vehnet is on: a proto-2 build would draw vehicles that never move)
static func proto(base: int) -> int:
	return load("res://fps/v68/survnet/survnet.gd").proto(3) if on() and L.on() else base   # V68 SURVNET: proto 4 while survnet_v68 is on


static func attach(g: Node, s: Node) -> void:
	if not on() or not L.on() or g == null or s == null:
		return
	var n = load("res://fps/v67/vehnet/vehnet.gd").new()
	n.name = "VehNetV67"
	n.game = g
	n.session = s
	n.process_mode = Node.PROCESS_MODE_ALWAYS
	g.add_child(n)
	s.packet.connect(n._on_packet)
	node = n
	g.tree_exiting.connect(func(): node = null)
	load("res://fps/v68/survnet/survnet.gd").attach(g, s)   # V68 SURVNET: the survival run over the network (off: nothing attached)
	print("VEHNET on: %s (snap %d Hz, interp %d ms, proto %d)" % [L.mode(), int(val("snap_hz", 20)), int(val("interp_ms", 100)), proto(2)])


## world.gd _reconcile (one line): the joiner's body is not pulled about while it sits in a vehicle, nor just after it stood up
static func skip_reconcile() -> bool:
	if node == null or not is_instance_valid(node) or not L.is_client():
		return false
	return node.my_seat >= 0 or Time.get_ticks_msec() - int(node._left_ms) < int(val("reconcile_wait_ms", 600))


func now_ms() -> int:
	return Time.get_ticks_msec()


func _world():
	return load("res://fps/v67/net/boot.gd").world


func _build_list() -> Array:
	var out := []
	if game.get("vehicles") != null:
		for v in game.vehicles:
			if v != null and is_instance_valid(v):
				out.append(v)
	if game.get("veh58") != null:
		for v in game.veh58:
			if v != null and is_instance_valid(v):
				out.append(v)
	return out


func _rid(v) -> String:
	var r = v.get("row")
	if r is Dictionary and (r as Dictionary).has("id"):
		return String(r.id)
	return String(v.get("actor_id")) if v.get("actor_id") != null else String(v.name)


func _ensure_list() -> void:
	if load("res://fps/v68/survnet/survnet.gd").ensure(self):   # V68 SURVNET: the host's rows keep their numbers; the joiner's list follows the host's keys
		return
	var n := 0
	if game.get("vehicles") != null:
		n += (game.vehicles as Array).size()
	if game.get("veh58") != null:
		n += (game.veh58 as Array).size()
	if n != list.size():
		list = _build_list()


func index_of(v) -> int:
	_ensure_list()
	return list.find(v)


## host: is this vehicle's seat a joiner's?
func remote_seated(v) -> bool:
	var i := index_of(v)
	return i >= 0 and seats.has(i)


static func _q16(q: Quaternion) -> Array:
	q = q.normalized()
	return [clampi(int(roundf(q.x * 32767.0)), -32767, 32767), clampi(int(roundf(q.y * 32767.0)), -32767, 32767), clampi(int(roundf(q.z * 32767.0)), -32767, 32767), clampi(int(roundf(q.w * 32767.0)), -32767, 32767)]


static func _put_state(b: StreamPeerBuffer, pos: Vector3, q: Quaternion, vel: Vector3) -> void:
	b.put_float(pos.x)
	b.put_float(pos.y)
	b.put_float(pos.z)
	for c in _q16(q):
		b.put_16(int(c))
	for c in [vel.x, vel.y, vel.z]:
		b.put_16(clampi(int(roundf(float(c) * 100.0)), -32767, 32767))


static func _get_state(b: StreamPeerBuffer) -> Array:
	var pos := Vector3(b.get_float(), b.get_float(), b.get_float())
	var q := Quaternion(b.get_16() / 32767.0, b.get_16() / 32767.0, b.get_16() / 32767.0, b.get_16() / 32767.0).normalized()
	var vel := Vector3(b.get_16(), b.get_16(), b.get_16()) * 0.01
	return [pos, q, vel]


func _kinematic(v, k: bool) -> void:
	if not (v is RigidBody3D):
		return
	if k:
		(v as RigidBody3D).freeze_mode = RigidBody3D.FREEZE_MODE_KINEMATIC
		(v as RigidBody3D).freeze = true
	else:
		(v as RigidBody3D).freeze = false


func _physics_process(dt: float) -> void:
	if session == null or not is_instance_valid(session) or not session.connected:
		return
	tick_n += 1
	_ensure_list()
	if L.is_host():
		_host_tick(dt)
	else:
		_join_tick(dt)


# =================================================================================================================================================
# HOST
# =================================================================================================================================================

func _host_tick(_dt: float) -> void:
	var w = _world()
	if w == null:
		return
	for pid in w.remotes:
		if not mapped.has(pid):
			mapped[pid] = true
			var b := StreamPeerBuffer.new()
			b.put_u8(T_VMAP)
			b.put_u16(list.size())
			for v in list:
				b.put_utf8_string(load("res://fps/v68/survnet/survnet.gd").vkey(self, v))   # V68 SURVNET: keyed rows (off: the row id, as before)
			session.send(int(pid), b.data_array, 0, true)
	# joiner-driven vehicles: the joiner's newest state (a little ahead by its speed, at most extrap_ms)
	for i in drive.keys():
		var d: Dictionary = drive[i]
		if i >= list.size() or not is_instance_valid(list[i]):
			continue
		var v: Node3D = list[i]
		var age: float = clampf(float(now_ms() - int(d.rx_ms)) / 1000.0, 0.0, float(val("extrap_ms", 200)) / 1000.0)
		v.global_transform = Transform3D(Basis(d.rot as Quaternion), (d.pos as Vector3) + (d.vel as Vector3) * age)
		v.set("linear_velocity", d.vel)
	# joiners' bodies ride in their seats (hidden; the world ticked them already this tick)
	for i in seats:
		var st: Dictionary = seats[i]
		var r = w.remotes.get(int(st.peer))
		if r == null or i >= list.size():
			continue
		var body: Node3D = r.body
		var v2 = list[i]
		var anchor = v2.get("seat_anchor")
		if is_instance_valid(body):
			body.global_position = (anchor as Node3D).global_position if anchor != null else (v2 as Node3D).global_position + Vector3.UP
			body.visible = false
		var px = w.proxy_dir.by_id.get(int(r.net_id)) if w.proxy_dir != null else null
		if px != null and is_instance_valid(px):
			px.visible = false
	# history for VVIEW
	for i in list.size():
		var v3 = list[i]
		if not is_instance_valid(v3):
			continue
		if not hist.has(i):
			hist[i] = []
		(hist[i] as Array).append([now_ms(), (v3 as Node3D).global_position])
		while (hist[i] as Array).size() > 400:
			(hist[i] as Array).pop_front()
	_host_hull(_dt)
	# snapshots
	var every := maxi(1, int(round(float(Engine.physics_ticks_per_second) / float(val("snap_hz", 20)))))
	if tick_n % every == 0 and control != "nosnap":
		for pid in w.remotes:
			_send_snap(int(pid))


func _send_snap(pid: int) -> void:
	var rows := []
	var keep := int(float(val("keepalive_s", 1.0)) * 1000.0)
	for i in list.size():
		var v = list[i]
		if not is_instance_valid(v):
			continue
		var key := "%d|%d" % [pid, i]
		var corr := corr_due.has(key)
		if drive.has(i) and int(drive[i].peer) == pid and not corr:
			continue            # the joiner's own vehicle: it is the one who knows where it is
		var pos: Vector3 = (v as Node3D).global_position
		var q: Quaternion = (v as Node3D).global_basis.get_rotation_quaternion()
		var hb: int = load("res://fps/v68/survnet/survnet.gd").flag_bits(v)   # V68 SURVNET: the hidden bit (0 when off)
		var last = sent_last.get(key)
		if last != null and not corr and now_ms() - int(last[2]) < keep and pos.distance_to(last[0]) < 0.01 and q.angle_to(last[1]) < 0.002 and int(last[3]) == hb:
			continue
		sent_last[key] = [pos, q, now_ms(), hb]
		var flags := (F_OCC if v.get("occupied") == true else 0) | (F_REMOTE if seats.has(i) else 0) | (F_WRECK if v.get("vd_wreck") == true else 0) | (F_CORR if corr else 0) | hb
		rows.append([i, flags, pos, q, load("res://fps/v68/survnet/survnet.gd").vel_of(self, i, v)])   # V68 SURVNET: a posed craft's velocity from its track (off: linear_velocity or zero, as before)
		corr_due.erase(key)
	if rows.is_empty():
		return
	var b := StreamPeerBuffer.new()
	b.put_u8(T_VSNAP)
	b.put_u32(now_ms())
	b.put_u8(mini(rows.size(), 255))
	for k in mini(rows.size(), 255):
		var r: Array = rows[k]
		b.put_u16(int(r[0]))
		b.put_u8(int(r[1]))
		_put_state(b, r[2], r[3], r[4])
	session.send(pid, b.data_array, 1, false)


func _host_seat(from: int, b: StreamPeerBuffer) -> void:
	if control == "noseat":
		return
	var rq := b.get_u32()
	var i := b.get_u16()
	var op := b.get_u8()
	var role := b.get_utf8_string()
	var at := Vector3(b.get_float(), b.get_float(), b.get_float())
	if load("res://fps/v68/survnet/survnet.gd").host_seat(self, from, b, rq, i, op, at):   # V68 SURVNET: a gun-chair claim (kind byte 1)
		return
	var w = _world()
	var r = w.remotes.get(from) if w != null else null
	var v = list[i] if i < list.size() else null
	if op == 0:
		if seats.has(i) and int(seats[i].peer) == from:
			_release(i, at, r)
		return
	var why := ""
	if v == null or not is_instance_valid(v):
		why = "no such vehicle"
	elif r == null or not is_instance_valid(r.body):
		why = "no body for you"
	elif control != "noseatcheck":
		if load("res://fps/v58/vehdmg_v58.gd").wrecked(v):
			why = "wreck"
		elif seats.has(i) or bool(v.get("occupied")):
			why = "seat taken"
		elif (r.body as Node3D).global_position.distance_to((v as Node3D).global_position) > float(val("seat_reach_m", 12.0)) + (v.get("linear_velocity") as Vector3).length() * 0.5:
			why = "too far from the vehicle"
	var ok := why == ""
	if ok:
		seats[i] = {"peer": from, "role": role}
		v.set("occupied", true)
		if role == "driver":
			drive[i] = {"peer": from, "pos": (v as Node3D).global_position, "rot": (v as Node3D).global_basis.get_rotation_quaternion(), "vel": Vector3.ZERO, "spin": Vector3.ZERO, "rx_ms": now_ms(), "seq": 0, "last_ok_pos": (v as Node3D).global_position, "last_ok_ms": now_ms()}
			_kinematic(v, true)
	print("VEHNET host: %s's seat claim on %s (%s): %s" % [String(r.name) if r != null else "?", _rid(v) if v != null else "?", role, "yes" if ok else "no (%s)" % why])
	var a := StreamPeerBuffer.new()
	a.put_u8(T_VSEAT_ACK)
	a.put_u32(rq)
	a.put_u8(1 if ok else 0)
	a.put_utf8_string(why)
	session.send(from, a.data_array, 0, true)


func _release(i: int, at: Vector3, r) -> void:
	var v = list[i]
	var d = drive.get(i)
	seats.erase(i)
	drive.erase(i)
	if is_instance_valid(v):
		v.set("occupied", false)
		_kinematic(v, false)
		if d != null:
			v.set("linear_velocity", d.vel)
			v.set("angular_velocity", d.spin)
	if r != null and is_instance_valid(r.body):
		var body: Node3D = r.body
		var p: Vector3 = at
		if not at.is_finite() or (is_instance_valid(v) and at.distance_to((v as Node3D).global_position) > float(val("exit_reach_m", 15.0))):
			p = (v as Node3D).to_global(v.get("board_anchor")) if is_instance_valid(v) and v.get("board_anchor") != null else body.global_position
		body.global_position = p
		body.set("velocity", Vector3.ZERO)
		body.visible = true
		var w = _world()
		var px = w.proxy_dir.by_id.get(int(r.net_id)) if w != null and w.proxy_dir != null else null
		if px != null and is_instance_valid(px):
			px.visible = true
	print("VEHNET host: seat on %s freed" % (_rid(v) if is_instance_valid(v) else "?"))


func _host_drive(from: int, b: StreamPeerBuffer) -> void:
	var i := b.get_u16()
	var seq := b.get_u32()
	var stt := _get_state(b)
	var spin := Vector3(b.get_16(), b.get_16(), b.get_16()) * 0.001
	if not (stt[0] as Vector3).is_finite() or not (stt[1] as Quaternion).is_finite() or not (stt[1] as Quaternion).is_normalized():
		return
	if control == "nodrive" or not drive.has(i) or int(drive[i].peer) != from or seq <= int(drive[i].seq):
		return
	var d: Dictionary = drive[i]
	var v = list[i]
	var dt_s: float = maxf(0.001, float(now_ms() - int(d.last_ok_ms)) / 1000.0)
	var top: float = 30.0
	var tu = v.get("tuning")
	if tu is Dictionary and (tu as Dictionary).has("maximum"):
		top = float(tu.maximum)
	var vmax: float = top * float(val("max_speed_x", 1.5)) + 5.0
	var jump: float = (stt[0] as Vector3).distance_to(d.last_ok_pos)
	if (stt[2] as Vector3).length() > vmax or jump > vmax * dt_s + float(val("jump_slack_m", 2.5)):
		drive_refused += 1
		corr_due["%d|%d" % [from, i]] = true      # the next snapshot puts the joiner's vehicle back where the host last agreed
		print("VEHNET host: refused a drive state on %s (speed %.1f, jump %.1f m in %.2f s)" % [_rid(v), (stt[2] as Vector3).length(), jump, dt_s])
		return
	d.seq = seq
	d.pos = stt[0]
	d.rot = stt[1]
	d.vel = stt[2]
	d.spin = spin
	d.rx_ms = now_ms()
	d.last_ok_pos = stt[0]
	d.last_ok_ms = now_ms()


func _host_view(b: StreamPeerBuffer) -> void:
	var n := b.get_u8()
	for k in n:
		var t := float(b.get_u32())
		var i := b.get_u16()
		var p := Vector3(b.get_float(), b.get_float(), b.get_float())
		var h: Array = hist.get(i, [])
		for j in range(1, h.size()):
			if float(h[j][0]) >= t:
				var a: Array = h[j - 1]
				var c: Array = h[j]
				var f: float = clampf((t - float(a[0])) / maxf(1.0, float(c[0]) - float(a[0])), 0.0, 1.0)
				var hp: Vector3 = (a[1] as Vector3).lerp(c[1], f)
				view_err.append(hp.distance_to(p))
				break


func view_reset() -> void:
	view_err.clear()


func view_stats() -> Array:
	if view_err.is_empty():
		return [-1.0, -1.0, 0]
	var s := view_err.duplicate()
	s.sort()
	return [float(s[int(s.size() * 0.5)]), float(s[clampi(int(ceil(s.size() * 0.95)) - 1, 0, s.size() - 1)]), s.size()]


# =================================================================================================================================================
# JOINER
# =================================================================================================================================================

func _join_tick(dt: float) -> void:
	var w = _world()
	if w == null:
		return
	var pos = game.get("possession")
	var seat = pos.get("seat") if pos != null else null
	var seated_now: bool = seat != null and String(pos.mode) != "ON_FOOT"
	var si := index_of(seat) if seated_now else -1
	# local boarding / standing up -> a seat claim
	if si != my_seat:
		if my_seat >= 0:
			_send_seat(my_seat, 0, "", game.player.global_position)
			_left_ms = now_ms()
			if own >= 0 and own < list.size():
				_kinematic(list[own], true)
			own = -1
		my_seat = si
		if si >= 0:
			var v = list[si]
			my_role = String(v.get("role")) if v.get("role") != null else "driver"
			if my_role == "":
				my_role = "driver"
			seat_acked = 0
			_send_seat(si, 1, my_role, Vector3.INF)
			print("VEHNET join: I boarded %s as %s" % [_rid(v), my_role])
	# the seat's role settles a tick after boarding (vehicle_v58 sets it in its own tick): the driver's seat makes it mine to drive
	if my_seat >= 0 and own != my_seat and my_seat < list.size() and String(list[my_seat].get("role")) == "driver" and list[my_seat].get("occupied") == true:
		my_role = "driver"
		own = my_seat
		_kinematic(list[own], false)
		buf.erase(own)
	# my own vehicle: its state to the host, every tick
	if own >= 0 and own < list.size() and seat_acked >= 0:
		var v2: Node3D = list[own]
		drive_seq += 1
		var b := StreamPeerBuffer.new()
		b.put_u8(T_VDRIVE)
		b.put_u16(own)
		b.put_u32(drive_seq)
		_put_state(b, v2.global_position, v2.global_basis.get_rotation_quaternion(), v2.get("linear_velocity"))
		var sp: Vector3 = v2.get("angular_velocity")
		for c in [sp.x, sp.y, sp.z]:
			b.put_16(clampi(int(roundf(float(c) * 1000.0)), -32767, 32767))
		session.send(1, b.data_array, 1, false)
	# everyone else's vehicles: drawn interp_ms behind the host
	if w.clock_off == INF:
		return
	var t: float = w.host_ms_now() - float(val("interp_ms", 100))
	for i in buf:
		if i == own or i >= list.size() or not is_instance_valid(list[i]):
			continue
		var h: Array = buf[i]
		if h.is_empty():
			continue
		var v3: Node3D = list[i]
		_kinematic(v3, true)
		var a: Array = h[0]
		var c: Array = h[0]
		for j in h.size():
			if float(h[j][0]) <= t:
				a = h[j]
				c = h[j]
			else:
				c = h[j]
				break
		var p: Vector3
		var q: Quaternion
		if a == c:
			var ahead: float = clampf((t - float(a[0])) / 1000.0, 0.0, float(val("extrap_ms", 200)) / 1000.0)
			p = (a[1] as Vector3) + (a[3] as Vector3) * ahead
			q = a[2]
		else:
			var f: float = clampf((t - float(a[0])) / maxf(1.0, float(c[0]) - float(a[0])), 0.0, 1.0)
			p = (a[1] as Vector3).lerp(c[1], f)
			q = (a[2] as Quaternion).slerp(c[2], f)
		v3.global_transform = Transform3D(Basis(q), p)
		v3.set("linear_velocity", (a[3] as Vector3).lerp(c[3], 0.5))
	# VVIEW: where I draw the occupied ones
	_view_t += dt
	if _view_t >= 1.0 / float(val("view_hz", 10)):
		_view_t = 0.0
		var rows := []
		for i in buf:
			if i != own and i < list.size() and is_instance_valid(list[i]) and bool(list[i].get("occupied")):
				rows.append([i, (list[i] as Node3D).global_position])
		if not rows.is_empty():
			var vb := StreamPeerBuffer.new()
			vb.put_u8(T_VVIEW)
			vb.put_u8(mini(rows.size(), 16))
			for k in mini(rows.size(), 16):
				vb.put_u32(int(t))
				vb.put_u16(int(rows[k][0]))
				var pp: Vector3 = rows[k][1]
				vb.put_float(pp.x)
				vb.put_float(pp.y)
				vb.put_float(pp.z)
			session.send(1, vb.data_array, 1, false)


func _send_seat(i: int, op: int, role: String, at: Vector3) -> void:
	req_id += 1
	var b := StreamPeerBuffer.new()
	b.put_u8(T_VSEAT)
	b.put_u32(req_id)
	b.put_u16(i)
	b.put_u8(op)
	b.put_utf8_string(role)
	var p: Vector3 = at if at.is_finite() else Vector3.ZERO
	b.put_float(p.x)
	b.put_float(p.y)
	b.put_float(p.z)
	session.send(1, b.data_array, 0, true)


func _join_snap(b: StreamPeerBuffer) -> void:
	var hm := float(b.get_u32())
	var n := b.get_u8()
	for k in n:
		var i := b.get_u16()
		var flags := b.get_u8()
		var stt := _get_state(b)
		if i >= list.size() or not is_instance_valid(list[i]) or not (stt[0] as Vector3).is_finite() or not (stt[1] as Quaternion).is_normalized():
			continue
		var v = list[i]
		load("res://fps/v68/survnet/survnet.gd").apply_flags(self, i, v, flags)   # V68 SURVNET: the host's hidden bit on my copy
		if flags & F_CORR:
			if i == own:
				own_corrections += 1
				(v as Node3D).global_transform = Transform3D(Basis(stt[1] as Quaternion), stt[0])
				v.set("linear_velocity", stt[2])
				print("VEHNET join: the host put my %s back (%s)" % [_rid(v), str((stt[0] as Vector3).snapped(Vector3.ONE * 0.01))])
			continue
		if i == own:
			continue
		if i != my_seat:
			v.set("occupied", flags & F_OCC != 0)
		if not buf.has(i):
			buf[i] = []
		var h: Array = buf[i]
		if not h.is_empty() and float(h.back()[0]) >= hm:
			continue
		h.append([hm, stt[0], stt[1], stt[2]])
		while h.size() > 40:
			h.pop_front()


func _join_ack(b: StreamPeerBuffer) -> void:
	var rq := b.get_u32()
	var ok := b.get_u8() == 1
	var why := b.get_utf8_string()
	if load("res://fps/v68/survnet/survnet.gd").join_ack(self, rq, ok, why):   # V68 SURVNET: my gun-chair claim's answer
		return
	if rq != req_id:
		return
	seat_acked = 1 if ok else -1
	if ok:
		return
	print("VEHNET join: the host said no to my seat (%s)" % why)
	var pos = game.get("possession")
	if pos == null or pos.get("seat") == null:
		return
	_force_out(pos.seat, "Seat refused by the host: %s" % why)


## joiner: out of the vehicle now (the host said no, or it is a wreck); the host has freed the seat already
func _force_out(v, msg: String) -> void:
	var pos = game.get("possession")
	var i := index_of(v)
	own = -1
	if i >= 0 and not load("res://fps/v58/vehdmg_v58.gd").wrecked(v):
		_kinematic(v, true)
	if pos != null and pos.get("seat") == v and not pos.exit_vehicle():
		# out anyway (a moving vehicle, or a wreck, refuses the normal door): stand at its boarding point
		v.set("occupied", false)
		pos.seat = null
		pos.mode = "ON_FOOT"
		game.player.position = (v as Node3D).to_global(v.get("board_anchor")) if v.get("board_anchor") != null else (v as Node3D).global_position + Vector3.UP * 2.0
		game.player.set_active(true)
		game.player.eye.make_current()
	if pos != null:
		pos.message = msg
	my_seat = -1
	_left_ms = now_ms()


func _join_map(b: StreamPeerBuffer) -> void:
	var n := b.get_u16()
	var theirs := []
	for k in n:
		theirs.append(b.get_utf8_string())
	if load("res://fps/v68/survnet/survnet.gd").join_map(self, theirs):   # V68 SURVNET: the keyed table
		return
	_ensure_list()
	var mine := list.map(func(v): return _rid(v))
	map_ok = theirs == mine
	map_note = "%d vehicles" % n if map_ok else "host %d %s vs mine %d %s" % [n, str(theirs.slice(0, 6)), mine.size(), str(mine.slice(0, 6))]
	print("VEHNET join: vehicle table %s" % ("matches (%s)" % map_note if map_ok else "DIFFERS: " + map_note))


func _on_packet(from: int, t: int, b: StreamPeerBuffer) -> void:
	if t < T_VMAP or t > T_VVIEW:   # 28..36
		return
	b.seek(1)
	if L.is_host():
		match t:
			T_VSEAT:
				_host_seat(from, b)
			T_VDRIVE:
				_host_drive(from, b)
			T_VVIEW:
				_host_view(b)
			T_VHIT:
				_host_hit(from, b)
			T_VBOOM:
				_host_boom(from, b)
	else:
		match t:
			T_VMAP:
				_join_map(b)
			T_VSNAP:
				if map_ok:
					_join_snap(b)
			T_VSEAT_ACK:
				_join_ack(b)
			T_VHULL:
				_join_hull(b)



# =================================================================================================================================================
# SLICE 2: the joiner's rounds and explosives as claims; the host's hull, wrecks and the seated joiner's kick
# =================================================================================================================================================

static func _joiner_live() -> bool:
	return node != null and is_instance_valid(node) and L.is_client() and not applying and control != "localdmg"


## vehdmg_v58.damage (one line): on a joiner, a listed vehicle's hull is the host's (every way in that is not a claim below is the host's own sim too)
static func drop_damage(v) -> bool:
	return _joiner_live() and node.index_of(v) >= 0


## vehdmg_v58.player_round (one line): the joiner's round on a listed vehicle goes to the host (true = it was a vehicle: the spark still draws)
static func claim_round(_game, col, raw: float, label: String, at: Vector3) -> bool:
	if not _joiner_live():
		return false
	var i: int = node.index_of(col)
	if i < 0:
		return false
	if control == "nohit":
		return true
	var b := StreamPeerBuffer.new()
	b.put_u8(T_VHIT)
	b.put_u16(i)
	b.put_float(raw)
	b.put_utf8_string(label.left(24))
	var has_at := at.is_finite()
	b.put_u8(1 if has_at else 0)
	var lp: Vector3 = (col as Node3D).to_local(at) if has_at else Vector3.ZERO   # on the vehicle, not in the world (the copies sit ~interp_ms apart)
	for c in [lp.x, lp.y, lp.z]:
		b.put_float(float(c))
	node.session.send(1, b.data_array, 0, true)
	node.hits_out += 1
	return true


## vehdmg_v58.shell_hit (one line): the joiner's shell on one vehicle
static func claim_shell(_game, v, at: Vector3, radius: float, dmg: float, direct: bool, src: Dictionary) -> bool:
	if not _joiner_live():
		return false
	var i: int = node.index_of(v)
	if i < 0:
		return false
	node._send_boom(1, at, radius, dmg, "heavy", i if direct else -1, -1, 0.0, src, i)
	return true


## vehdmg_v58.splash (one line): the joiner's burst (grenade, its vehicle's shell): every vehicle in it is the host's to hurt
static func claim_splash(_game, at: Vector3, radius: float, dmg: float, cls: String, src: Dictionary, direct, edge: float, skip) -> bool:
	if not _joiner_live():
		return false
	node._send_boom(2, at, radius, dmg, cls, node.index_of(direct) if direct != null else -1, node.index_of(skip) if skip != null else -1, edge, src, -1)
	return true


func _send_boom(kind: int, at: Vector3, radius: float, dmg: float, cls: String, direct_i: int, skip_i: int, edge: float, src: Dictionary, one_i: int) -> void:
	if control == "noboom" or not at.is_finite():
		return
	var b := StreamPeerBuffer.new()
	b.put_u8(T_VBOOM)
	b.put_u8(kind)
	b.put_16(one_i)
	b.put_16(direct_i)
	b.put_16(skip_i)
	for c in [at.x, at.y, at.z, radius, dmg, edge]:
		b.put_float(float(c))
	b.put_utf8_string(cls.left(16))
	b.put_utf8_string(String(src.get("label", "Hit")).left(24))
	session.send(1, b.data_array, 0, true)
	booms_out += 1


# ---- host ----

func _claim_ok(from: int, kind: String, at: Vector3, rate: int) -> String:
	if not at.is_finite():
		return "bad numbers"
	var key := "%d|%s" % [from, kind]
	var now := now_ms()
	var q: Array = claim_q.get(key, [])
	while not q.is_empty() and now - int(q[0]) > 1000:
		q.pop_front()
	if q.size() >= rate:
		return "too many claims"
	q.append(now)
	claim_q[key] = q
	var w = _world()
	var r = w.remotes.get(from) if w != null else null
	if r == null or not is_instance_valid(r.get("body")):
		return "no body for that joiner"
	if (r.body as Node3D).global_position.distance_to(at) > float(val("claim_reach_m", 600.0)):
		return "too far"
	return ""


func _src_of(from: int, label: String) -> Dictionary:
	var w = _world()
	var r = w.remotes.get(from) if w != null else null
	var nid: int = int(r.net_id) if r != null else 0
	return {"team": "unsc", "id": -2000 - nid, "label": label}


func _host_hit(from: int, b: StreamPeerBuffer) -> void:
	var i := b.get_u16()
	var raw := b.get_float()
	var label := b.get_utf8_string()
	var has_at := b.get_u8() == 1
	var lp := Vector3(b.get_float(), b.get_float(), b.get_float())
	var v = list[i] if i < list.size() else null
	var why := ""
	if v == null or not is_instance_valid(v):
		why = "no such vehicle"
	elif not is_finite(raw) or raw <= 0.0 or not lp.is_finite():
		why = "bad numbers"
	elif has_at and lp.length() > 12.0:
		why = "point off the vehicle"
	var at: Vector3 = (v as Node3D).to_global(lp) if why == "" and has_at else Vector3.INF
	if why == "":
		why = _claim_ok(from, "hit", (v as Node3D).global_position, int(val("hit_rate", 30)))
	if why != "":
		claims_refused += 1
		print("VEHNET host: refused a round claim from %d: %s" % [from, why])
		return
	hits_ok += 1
	load("res://fps/v58/vehdmg_v58.gd").player_round(game, v, minf(raw, float(val("claim_raw_max", 200.0))), label, -1, at)


func _host_boom(from: int, b: StreamPeerBuffer) -> void:
	var kind := b.get_u8()
	var one_i := b.get_16()
	var direct_i := b.get_16()
	var skip_i := b.get_16()
	var at := Vector3(b.get_float(), b.get_float(), b.get_float())
	var radius := b.get_float()
	var dmg := b.get_float()
	var edge := b.get_float()
	var cls := b.get_utf8_string()
	var label := b.get_utf8_string()
	var why := ""
	if not is_finite(radius) or not is_finite(dmg) or not is_finite(edge) or radius <= 0.0 or dmg <= 0.0:
		why = "bad numbers"
	elif not cls in ["heavy", "blast", "small", "missile", "plasma"]:
		why = "unknown class"
	if why == "":
		why = _claim_ok(from, "boom", at, int(val("boom_rate", 8)))
	var VD = load("res://fps/v58/vehdmg_v58.gd")
	var one = list[one_i] if one_i >= 0 and one_i < list.size() else null
	if why == "" and kind == 1 and (one == null or not is_instance_valid(one)):
		why = "no such vehicle"
	if why != "":
		claims_refused += 1
		print("VEHNET host: refused a blast claim from %d: %s" % [from, why])
		return
	radius = minf(radius, float(val("boom_radius_max", 15.0)))
	dmg = minf(dmg, float(val("boom_dmg_max", 600.0)))
	edge = clampf(edge, 0.0, 1.0)
	booms_ok += 1
	var src := _src_of(from, label)
	if kind == 1:
		VD.shell_hit(game, one, at, radius, dmg, direct_i >= 0, src)
	else:
		var direct = list[direct_i] if direct_i >= 0 and direct_i < list.size() else null
		var skip = list[skip_i] if skip_i >= 0 and skip_i < list.size() else null
		VD.splash(game, at, radius, dmg, cls, src, direct, edge, skip)


## host: VHULL on change (hull_hz) and in full every hull_full_s; a wreck with a joiner in it frees the seat and hurts the joiner
func _host_hull(dt: float) -> void:
	var w = _world()
	var VD = load("res://fps/v58/vehdmg_v58.gd")
	for i in seats.keys():
		if i < list.size() and is_instance_valid(list[i]) and VD.wrecked(list[i]) and control != "nokick":
			var st: Dictionary = seats[i]
			var r = w.remotes.get(int(st.peer)) if w != null else null
			_release(i, Vector3.INF, r)
			kicks += 1
			if r != null:
				print("VEHNET host: %s's %s was wrecked with them in it: out, hurt %.0f" % [String(r.name), _rid(list[i]), float(val("wreck_seated_dmg", 10000.0))])
				w.on_proxy_hit(int(r.net_id), float(val("wreck_seated_dmg", 10000.0)), -1)
	_hull_t += dt
	if _hull_t < 1.0 / float(val("hull_hz", 10)) or control == "nohull":
		return
	_hull_t = 0.0
	if w == null or w.remotes.is_empty():
		return
	var full: bool = now_ms() - hull_full_ms > int(float(val("hull_full_s", 2.0)) * 1000.0)
	var rows := []
	for i in list.size():
		var v = list[i]
		if not is_instance_valid(v) or not v.has_meta("vd_v58"):
			continue
		var s: Dictionary = VD.st(v)
		var now_s := [float(s.hp), bool(s.wreck)]
		var last = hull_sent.get(i)
		if full or last == null or absf(float(last[0]) - float(now_s[0])) > 0.25 or bool(last[1]) != bool(now_s[1]):
			rows.append([i, float(s.hp), float(s.max), bool(s.wreck)])
			hull_sent[i] = now_s
	if full:
		hull_full_ms = now_ms()
	if rows.is_empty():
		return
	var b := StreamPeerBuffer.new()
	b.put_u8(T_VHULL)
	b.put_u8(mini(rows.size(), 255))
	for k in mini(rows.size(), 255):
		var r2: Array = rows[k]
		b.put_u16(int(r2[0]))
		b.put_float(float(r2[1]))
		b.put_float(float(r2[2]))
		b.put_u8(1 if bool(r2[3]) else 0)
	session.send(0, b.data_array, 0, true)


# ---- joiner ----

func _join_hull(b: StreamPeerBuffer) -> void:
	var VD = load("res://fps/v58/vehdmg_v58.gd")
	var n := b.get_u8()
	hull_rx += 1
	for k in n:
		var i := b.get_u16()
		var hp := b.get_float()
		var mx := b.get_float()
		var wreck := b.get_u8() == 1
		if i >= list.size() or not is_instance_valid(list[i]) or not is_finite(hp) or not is_finite(mx):
			continue
		var v = list[i]
		applying = true
		if wreck and not VD.wrecked(v):
			_join_wreck(v)
		elif not wreck and VD.wrecked(v):
			VD.repair(game, v)
			_kinematic(v, i != own)
		var s: Dictionary = VD.st(v)
		s.max = mx
		s.hp = clampf(hp, 0.0, mx)
		if s.hp < s.max:
			VD.mgr(game)   # smoke and fire follow the hull, as on the host
		applying = false


## joiner: the host's wreck on my copy: out of it if I sat there, the explosion drawn (no damage here: the host's blast is the one that counts), the wreck
func _join_wreck(v) -> void:
	var VD = load("res://fps/v58/vehdmg_v58.gd")
	var i := index_of(v)
	if i >= 0 and i == my_seat:
		kicked += 1
		_force_out(v, "%s destroyed" % String(v.get("display_name")))
		# the seated player dies with the vehicle (as the host's own does); the host's copy of my body dies the same death (world.on_proxy_hit),
		# so both stand at the start. Done here, not through my hit points: a death from full health never shows in them (the host's hp is back to full)
		var w = _world()
		if game.get("vitals") != null and float(game.vitals.health) > 0.0:
			game.vitals.damage(float(val("wreck_seated_dmg", 10000.0)), "Vehicle destroyed")
			if w != null:
				w.deaths_seen += 1
	var s: Dictionary = VD.st(v)
	s.exploded = true
	s.hp = 0.0
	s.wreck = true
	s.wreck_age = 0.0
	v.set("vd_wreck", true)
	var ex: Dictionary = VD.row(v).get("explosion", {"radius": 6.0})
	var at: Vector3 = VD._centre(v as Node3D)
	s.boom_at = at
	VD.mgr(game)
	if not VD.control_no_explosion:
		VD._visual(game, v as Node3D, at, float(ex.get("radius", 6.0)))
	v.set("occupied", false)
	VD._make_wreck(game, v as Node3D)
	if load("res://fps/v66/crash/loader.gd").flag("wreck_v66"):
		load("res://fps/v66/crash/mgr.gd").get_for(game, v).vehicle_wreck(v)
	wrecks_seen += 1
	print("VEHNET join: %s is a wreck (the host's)" % _rid(v))
