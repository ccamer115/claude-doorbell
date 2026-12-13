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

const SafeBuf := preload("res://fps/v67/net/safe_buf.gd")

const T_VMAP := 28
const T_VSNAP := 29
const T_VSEAT := 30
const T_VSEAT_ACK := 31
const T_VDRIVE := 32
const T_VBOOM := 33
const T_VHULL := 34
const T_VHIT := 35
const T_VVIEW := 36
const T_VFIRE := 44                   ## LAN15: h->c and c->h, unreliable ch 1: one vehicle gun shot, drawn only (index, kind 1 shell / 2 bolt, origin, shell velocity or bolt end, hit)
const DS_META := "bfdoorseat_v66"     ## LAN15: a door-gun / passenger seat on a craft (fps/v66/bfflight/doorseat.gd): a rider, never the craft's driver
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
var riders: Dictionary = {}           ## LAN15: "index|peer" -> {i, peer, role}: joiners in a craft's door / passenger seats (the host or another joiner may fly it)
var _fire_seq := 0
var _seen_fire := {}   # immediate sender -> bounded window, host assigns its own sequence on relay
var shell_draws := {}  # index -> accepted shell visuals, not global attempts
var fires_out := 0                    ## LAN15 gauges: VFIRE sent / drawn here
var fires_drawn := 0
var drive: Dictionary = {}            ## index -> {peer, pos, rot, vel, spin, rx_ms, seq, last_ok_pos, last_ok_ms, corr_until_ms}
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
var pilot_flags := {}   # last host occupancy while a local rider is using possession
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


## 26 bytes: pos 3 x f32, rotation 4 x i16, velocity 3 x i16 (cm/s). r is a SafeBuf; a short read leaves r.ok false (callers check it).
static func _get_state(r) -> Array:
	var pos: Vector3 = r.v3_f32()
	var q := Quaternion(r.i16() / 32767.0, r.i16() / 32767.0, r.i16() / 32767.0, r.i16() / 32767.0).normalized()
	var vel := Vector3(r.i16(), r.i16(), r.i16()) * 0.01
	return [pos, q, vel]


## RB-G6: true when vehnet places this body (the host's copy of a joiner-driven vehicle, a joiner's copy of one someone else drives): demo.gd skips the craft's own tick
static func holds_body(v) -> bool:
	if node == null or not is_instance_valid(node) or v == null:
		return false
	var i: int = node.index_of(v)
	if i < 0:
		return false
	return node.drive.has(i) if L.is_host() else (node.own != i and node.buf.has(i))


static func _motion(v) -> Vector3:
	return load("res://fps/v65/vfx2/boltspeed.gd").body_velocity(v)


static func _set_motion(v, vel: Vector3) -> void:
	if v is CharacterBody3D:
		v.velocity = vel
	elif v is RigidBody3D:
		v.linear_velocity = vel


func _crew_busy(pid: int) -> bool:
	for st in seats.values():
		if int(st.peer) == pid:
			return true
	for rd in riders.values():
		if int(rd.peer) == pid:
			return true
	return false


func _real_row(v, role: String) -> bool:
	var door = load("res://fps/v66/bfflight/doorseat.gd")
	if not door.applies(v):
		# lan_15d: a ground vehicle's own passenger seats (the Bull's tread pads, a Warthog's benches: role troop_*) are real rider rows too
		if v != null and v.get("seats") is Array:
			for st in v.seats:
				if st is Dictionary and str(st.get("role", "")) == role:
					return true
		return false
	for row in door.rows(v):
		if str(row.get("role", "")) == role:
			return true
	return false


func _blocked_craft(v) -> bool:
	var air = load("res://fps/v66/crash/airdmg.gd")
	return air.is_craft(v) and (not v.visible or air.state(v) != "ok" or str(v.flight_state) != "parked")


func _kinematic(v, k: bool) -> void:
	if not (v is RigidBody3D):
		return
	if v is VehicleBody3D:   # lan_15f: a FROZEN VehicleBody3D (the Warthog) has inverse mass 0, its wheel solver divides by it: NaN wheel transforms, ~100k renderer is_finite errors a run on the joiner. Never freeze it: no gravity while drawn from snapshots (the rover's own _integrate_forces zeroes velocity while unoccupied)
		(v as RigidBody3D).freeze = false
		(v as RigidBody3D).custom_integrator = k
		if k:
			(v as RigidBody3D).linear_velocity = Vector3.ZERO
			(v as RigidBody3D).angular_velocity = Vector3.ZERO
		return
	if k:
		(v as RigidBody3D).freeze_mode = RigidBody3D.FREEZE_MODE_KINEMATIC
		(v as RigidBody3D).freeze = true
	else:
		(v as RigidBody3D).freeze = false


var _visuals := {}


func _step_visuals(dt: float) -> void:
	for id in _visuals.keys():
		var v = _visuals[id]
		if not is_instance_valid(v) or v.net_visuals.is_empty():
			_visuals.erase(id)
		elif not v.paused:
			v._step_rounds(dt, v.net_visuals)


func _physics_process(dt: float) -> void:
	_step_visuals(dt)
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

## Same reliable stream and claim number as the grant. A newer seat ignores this revocation.
func _revoke(st: Dictionary, why: String) -> void:
	if why == "" or not session.connected:
		return
	var a := StreamPeerBuffer.new()
	a.put_u8(T_VSEAT_ACK)
	a.put_u32(int(st.rq))
	a.put_u8(0)
	a.put_utf8_string(why)
	session.send(int(st.peer), a.data_array, 0, true)


func release_peer(pid: int, r, why: String) -> void:
	if why == "":
		_seen_fire.erase(pid)
	var at: Vector3 = r.body.global_position if r != null and is_instance_valid(r.body) else Vector3.ZERO
	for k in riders.keys():
		if int(riders[k].peer) == pid:
			_revoke(riders[k], why)
			_unride(k, at, r)
	for i in seats.keys():
		if int(seats[i].peer) == pid:
			_revoke(seats[i], why)
			_release(i, at, r)


static func craft_out(c) -> void:
	if is_instance_valid(node) and L.is_host():
		node._craft_out(c)


func _craft_out(c) -> void:
	var i := list.find(c)
	var w = _world()
	if i < 0 or w == null:
		return
	for rd in riders.values() + seats.values():
		var pid := int(rd.peer)
		if int(rd.get("i", -1)) == i or (seats.has(i) and int(seats[i].peer) == pid):
			release_peer(pid, w.remotes.get(pid), "craft out of service")


func _prune_seats(w) -> void:
	for i in seats.keys():
		var pid := int(seats[i].peer)
		var r = w.remotes.get(pid)
		if r == null or not is_instance_valid(r.body) or i >= list.size() or not is_instance_valid(list[i]):
			release_peer(pid, r, "seat gone")
	for k in riders.keys():
		var rd: Dictionary = riders[k]
		var r = w.remotes.get(int(rd.peer))
		var v = list[int(rd.i)] if int(rd.i) < list.size() else null
		if r == null or not is_instance_valid(r.body) or not is_instance_valid(v) or not v.visible or v.get("vd_wreck") == true:
			release_peer(int(rd.peer), r, "ride ended")


func _host_tick(_dt: float) -> void:
	var w = _world()
	if w == null:
		return
	for pid in w.remotes:
		if not mapped.has(pid):
			mapped[pid] = true
			load("res://fps/v69/lanveh/lanveh.gd").before_vmap(self, int(pid))   # LANVEH (Step 5.3): every live pad vehicle first, so the joiner has a copy under each key
			var b := StreamPeerBuffer.new()
			b.put_u8(T_VMAP)
			b.put_u16(list.size())
			for v in list:
				b.put_utf8_string(load("res://fps/v68/survnet/survnet.gd").vkey(self, v))   # V68 SURVNET: keyed rows (off: the row id, as before)
			session.send(int(pid), b.data_array, 0, true)
	_prune_seats(w)
	# joiner-driven vehicles: the joiner's newest state (a little ahead by its speed, at most extrap_ms)
	for i in drive.keys():
		var d: Dictionary = drive[i]
		if i >= list.size() or not is_instance_valid(list[i]):
			continue
		var v: Node3D = list[i]
		if load("res://fps/v66/crash/airdmg.gd").state(v) != "ok":
			continue   # host crash motion until the crash manager releases the crew
		var age: float = clampf(float(now_ms() - int(d.rx_ms)) / 1000.0, 0.0, float(val("extrap_ms", 200)) / 1000.0)
		v.global_transform = Transform3D(Basis(d.rot as Quaternion), (d.pos as Vector3) + (d.vel as Vector3) * age)
		_set_motion(v, d.vel)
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
	# LAN15: riders' bodies ride too (hidden), wherever the craft goes; a rider whose joiner left is dropped
	for k in riders.keys():
		var rd: Dictionary = riders[k]
		var rr = w.remotes.get(int(rd.peer))
		if rr == null or int(rd.i) >= list.size() or not is_instance_valid(list[int(rd.i)]):
			riders.erase(k)
			continue
		if is_instance_valid(rr.body):
			(rr.body as Node3D).global_position = (list[int(rd.i)] as Node3D).global_position + Vector3.UP
			(rr.body as Node3D).visible = false
		var rpx = w.proxy_dir.by_id.get(int(rr.net_id)) if w.proxy_dir != null else null
		if rpx != null and is_instance_valid(rpx):
			rpx.visible = false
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
		if corr and drive.has(i) and int(drive[i].peer) == pid:
			# the joiner snaps to exactly this pose: judge its next states from here, and give the correction a full flight time to land
			drive[i].pos = pos
			drive[i].vel = Vector3.ZERO
			drive[i].spin = Vector3.ZERO
			drive[i].rx_ms = now_ms()
			drive[i].last_ok_pos = pos
			drive[i].last_ok_ms = now_ms()
			drive[i].corr_until_ms = now_ms() + _corr_window_ms(pid)
		var flags := (F_OCC if v.get("occupied") == true and (seats.has(i) or not _local_rider(v)) else 0) | (F_REMOTE if seats.has(i) else 0) | (F_WRECK if v.get("vd_wreck") == true else 0) | (F_CORR if corr else 0) | hb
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


## lan_11b (G-PAD red, 13 Dec): a pad vehicle this joiner just bought is seated by the buy itself (the host's own buy seats its player the same way,
## wherever he stands), so its first seat claim skips the reach check: lanveh_v69 meta buyer = this peer, empty, and within buy_seat_s of being made.
func _fresh_buy_of(v, from: int) -> bool:
	if v == null or not is_instance_valid(v) or not (v as Object).has_meta("lanveh_v69"):
		return false
	var m = v.get_meta("lanveh_v69")
	if not (m is Dictionary) or int(m.get("buyer", 0)) != from:
		return false
	var made := int(m.get("made_ms", -1))
	return made < 0 or Time.get_ticks_msec() - made < int(float(val("buy_seat_s", 30.0)) * 1000.0)


func _host_seat(from: int, b: StreamPeerBuffer) -> void:
	if control == "noseat":
		return
	var r0 = SafeBuf.new(b)
	var rq: int = r0.u32()
	var i: int = r0.u16()
	var op: int = r0.u8()
	var role: String = r0.utf8(64)
	var at: Vector3 = r0.v3_f32()
	if not r0.ok or not at.is_finite():
		return
	if load("res://fps/v68/survnet/survnet.gd").host_seat(self, from, b, rq, i, op, at):   # V68 SURVNET: a gun-chair claim (kind byte 1)
		return
	var w = _world()
	var r = w.remotes.get(from) if w != null else null
	var v = list[i] if i < list.size() else null
	if op == 0:
		if riders.has("%d|%d" % [i, from]):
			_unride("%d|%d" % [i, from], at, r)
			return
		if seats.has(i) and int(seats[i].peer) == from:
			_release(i, at, r)
		return
	if role.begins_with("troop_"):   # LAN15: a door gun / passenger seat: a rider; the craft stays whoever's to fly (never "seat taken" for the pilot's seat)
		_host_ride(from, rq, i, role, v, r)
		return
	var why := ""
	if v == null or not is_instance_valid(v):
		why = "no such vehicle"
	elif r == null or not is_instance_valid(r.body):
		why = "no body for you"
	elif _crew_busy(from):
		why = "already seated"
	elif _blocked_craft(v):
		why = "craft unavailable"
	elif control != "noseatcheck":
		if load("res://fps/v58/vehdmg_v58.gd").wrecked(v):
			why = "wreck"
		elif seats.has(i) or (bool(v.get("occupied")) and not _local_rider(v)):
			why = "seat taken"
		elif (r.body as Node3D).global_position.distance_to((v as Node3D).global_position) > float(val("seat_reach_m", 12.0)) + _motion(v).length() * 0.5 and not _fresh_buy_of(v, from):
			why = "too far from the vehicle"
	var ok := why == ""
	if ok:
		seats[i] = {"peer": from, "role": role, "rq": rq}
		if r != null and is_instance_valid(r.body) and r.body.has_method("set_active"):
			r.body.set_active(false)   # RB-G6: the hidden seated body stops its own gravity / move_and_slide inside the hull
		v.set("occupied", true)
		if role == "driver":
			var p0: Vector3 = (v as Node3D).global_position
			drive[i] = {"peer": from, "pos": p0, "rot": (v as Node3D).global_basis.get_rotation_quaternion(), "vel": Vector3.ZERO, "spin": Vector3.ZERO, "rx_ms": now_ms(), "seq": 0, "last_ok_pos": p0, "last_ok_ms": now_ms(), "corr_until_ms": 0}
			_kinematic(v, true)
	print("VEHNET host: %s's seat claim on %s (%s): %s" % [String(r.name) if r != null else "?", _rid(v) if v != null else "?", role, "yes" if ok else "no (%s)" % why])
	var a := StreamPeerBuffer.new()
	a.put_u8(T_VSEAT_ACK)
	a.put_u32(rq)
	a.put_u8(1 if ok else 0)
	a.put_utf8_string(why)
	session.send(from, a.data_array, 0, true)


## LAN15: a joiner takes a craft's door / passenger seat. Free unless another rider holds that same seat; the craft's driver (host or joiner) is untouched.
func _host_ride(from: int, rq: int, i: int, role: String, v, r) -> void:
	var why := ""
	if v == null or not is_instance_valid(v):
		why = "no such vehicle"
	elif r == null or not is_instance_valid(r.body):
		why = "no body for you"
	elif _crew_busy(from):
		why = "already seated"
	elif not _real_row(v, role) or _blocked_craft(v):
		why = "no available door row"
	elif load("res://fps/v66/bfflight/doorseat.gd")._taken(game, v, role):
		why = "seat taken"
	elif load("res://fps/v58/vehdmg_v58.gd").wrecked(v):
		why = "wreck"
	elif (r.body as Node3D).global_position.distance_to((v as Node3D).global_position) > float(val("seat_reach_m", 12.0)) + _motion(v).length() * 0.5:
		why = "too far from the vehicle"
	else:
		for k in riders:
			if int(riders[k].i) == i and String(riders[k].role) == role and int(riders[k].peer) != from:
				why = "seat taken"
	if why == "":
		riders["%d|%d" % [i, from]] = {"i": i, "peer": from, "role": role, "rq": rq}
		if r != null and is_instance_valid(r.body) and r.body.has_method("set_active"):
			r.body.set_active(false)   # RB-G6
	print("VEHNET host: %s's rider claim on %s (%s): %s" % [String(r.name) if r != null else "?", _rid(v) if v != null and is_instance_valid(v) else "?", role, "yes" if why == "" else "no (%s)" % why])
	var a := StreamPeerBuffer.new()
	a.put_u8(T_VSEAT_ACK)
	a.put_u32(rq)
	a.put_u8(1 if why == "" else 0)
	a.put_utf8_string(why)
	session.send(from, a.data_array, 0, true)


## LAN15: a rider stands up: its body where the joiner stood up (inside exit_reach_m of the craft), else at the craft's door; shown again.
func _unride(key: String, at: Vector3, r) -> void:
	var i := int(riders[key].i)
	riders.erase(key)
	var v = list[i] if i < list.size() else null
	if r != null and is_instance_valid(r.body):
		var body: Node3D = r.body
		var p: Vector3 = at
		if is_instance_valid(v) and (not at.is_finite() or at.distance_to((v as Node3D).global_position) > float(val("exit_reach_m", 15.0))):
			p = (v as Node3D).to_global(v.get("board_anchor")) if v.get("board_anchor") != null else (v as Node3D).global_position + Vector3(0, 0.5, 3.0)
		body.global_position = p
		body.set("velocity", Vector3.ZERO)
		body.visible = true
		if body.has_method("set_active"):
			body.set_active(true)   # RB-G6
		var w = _world()
		var px = w.proxy_dir.by_id.get(int(r.net_id)) if w != null and w.proxy_dir != null else null
		if px != null and is_instance_valid(px):
			px.visible = true
	print("VEHNET host: rider seat on %s freed" % (_rid(v) if v != null and is_instance_valid(v) else "?"))


func _local_rider(v) -> bool:
	return game.get("possession") != null and game.possession.seat == v and v.has_meta(DS_META)


func _release(i: int, at: Vector3, r) -> void:
	var v = list[i] if i < list.size() else null
	var d = drive.get(i)
	seats.erase(i)
	drive.erase(i)
	if is_instance_valid(v):
		v.set("occupied", _local_rider(v))
		_kinematic(v, false)
		if d != null and load("res://fps/v66/crash/airdmg.gd").state(v) == "ok":
			_set_motion(v, d.vel)
			if v is RigidBody3D:
				v.angular_velocity = d.spin
	if r != null and is_instance_valid(r.body):
		var body: Node3D = r.body
		var p: Vector3 = at
		if not at.is_finite() or (is_instance_valid(v) and at.distance_to((v as Node3D).global_position) > float(val("exit_reach_m", 15.0))):
			p = (v as Node3D).to_global(v.get("board_anchor")) if is_instance_valid(v) and v.get("board_anchor") != null else body.global_position
		body.global_position = p
		body.set("velocity", Vector3.ZERO)
		body.visible = true
		if body.has_method("set_active"):
			body.set_active(true)   # RB-G6
		var w = _world()
		var px = w.proxy_dir.by_id.get(int(r.net_id)) if w != null and w.proxy_dir != null else null
		if px != null and is_instance_valid(px):
			px.visible = true
	print("VEHNET host: seat on %s freed" % (_rid(v) if is_instance_valid(v) else "?"))


## How long a sent correction may still be in flight (the joiner's pre-snap states keep arriving): 1.5 round trips + 75 ms, 120..400 ms.
func _corr_window_ms(pid: int) -> int:
	var rtt := 40.0
	if session != null and session.has_method("rtt_ms"):
		rtt = maxf(0.0, float(session.rtt_ms(pid)))
	return clampi(int(rtt * 1.5) + 75, 120, 400)


func _host_drive(from: int, b: StreamPeerBuffer) -> void:
	var r = SafeBuf.new(b)
	var i: int = r.u16()
	var seq: int = r.u32()
	var stt := _get_state(r)
	var spin := Vector3(r.i16(), r.i16(), r.i16()) * 0.001
	if not r.ok:
		return
	if not (stt[0] as Vector3).is_finite() or not (stt[1] as Quaternion).is_finite() or not (stt[1] as Quaternion).is_normalized():
		return
	if control == "nodrive" or not drive.has(i) or int(drive[i].peer) != from or seq <= int(drive[i].seq):
		return
	if i >= list.size() or not is_instance_valid(list[i]):
		return
	if load("res://fps/v66/crash/airdmg.gd").state(list[i]) != "ok":
		return
	var d: Dictionary = drive[i]
	var v = list[i]
	var now := now_ms()
	var dt_s: float = clampf(float(now - int(d.last_ok_ms)) / 1000.0, 0.001, 1.0)
	var top: float = 30.0
	var tu = v.get("tuning")
	if tu is Dictionary and (tu as Dictionary).has("maximum"):
		top = float(tu.maximum)
	# The drive packet carries no flight mode. The host can still have hover tuning.
	if v is CharacterBody3D and v.get("actor_id") in ["falcon", "hawk"]:
		var dm = v.get("dropmode_v65")
		if dm != null and dm.get("flight_t") is Dictionary:
			var flight: Dictionary = dm.get("flight_t")
			if flight.get("_bf66", false):
				top = maxf(top, float(flight.get("maximum", top)))
	var vmax: float = top * float(val("max_speed_x", 1.5)) + 5.0
	var jump: float = (stt[0] as Vector3).distance_to(d.last_ok_pos)
	if (stt[2] as Vector3).length() > vmax or jump > vmax * dt_s + float(val("jump_slack_m", 2.5)):
		# refused. Consume the seq (an older in-flight state must not be judged again) and re-anchor on where the host's copy really is, which is
		# where the correction will put the joiner: no extrapolation away from it, and the next state is judged from there, not from a stale pose.
		d.seq = seq
		var auth: Vector3 = (v as Node3D).global_position
		d.pos = auth
		d.vel = Vector3.ZERO
		d.spin = Vector3.ZERO
		d.rx_ms = now
		d.last_ok_pos = auth
		d.last_ok_ms = now
		if now >= int(d.get("corr_until_ms", 0)):
			drive_refused += 1
			corr_due["%d|%d" % [from, i]] = true      # ONE correction; the next snapshot puts the joiner's vehicle back where the host last agreed
			d.corr_until_ms = now + _corr_window_ms(from)
			print("VEHNET host: refused a drive state on %s (speed %.1f, jump %.1f m in %.2f s)" % [_rid(v), (stt[2] as Vector3).length(), jump, dt_s])
		return   # else: a pre-correction state still in flight, absorbed (no second correction queued)
	d.seq = seq
	d.pos = stt[0]
	d.rot = stt[1]
	d.vel = stt[2]
	d.spin = spin
	d.rx_ms = now
	d.last_ok_pos = stt[0]
	d.last_ok_ms = now
	d.corr_until_ms = 0


func _host_view(b: StreamPeerBuffer) -> void:
	var r = SafeBuf.new(b)
	var n: int = r.count_u8(18, 255)   # u32 + u16 + 3 x f32 = 18 bytes a row
	if not r.ok:
		return
	for k in n:
		var t := float(r.u32())
		var i: int = r.u16()
		var p: Vector3 = r.v3_f32()
		if not r.ok:
			return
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
	var seated_now: bool = pos != null and str(pos.mode) != "ON_FOOT" and (is_instance_valid(seat) or (my_seat >= 0 and my_role.begins_with("troop_") and str(pos.mode) == "DROPSHIP"))
	var si := index_of(seat) if seated_now and is_instance_valid(seat) else -1
	if my_seat >= 0 and si < 0 and my_role.begins_with("troop_") and seated_now and str(pos.mode) == "DROPSHIP":
		_send_seat(my_seat, 0, "", game.player.global_position)
		if is_instance_valid(seat):
			_force_out(seat, "Ride no longer mapped")
		else:
			pos.seat = null
			pos.release()
			own = -1
			my_seat = -1
		return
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
			if (v as Object).has_meta(DS_META):   # LAN15: a craft's door gun / passenger seat (doorseat.take sets it before the seat call): a rider, not the pilot
				my_role = String(v.get_meta(DS_META))
			seat_acked = 0
			_send_seat(si, 1, my_role, Vector3.INF)
			print("VEHNET join: I boarded %s as %s" % [_rid(v), my_role])
	# the seat's role settles a tick after boarding (vehicle_v58 sets it in its own tick): the driver's seat makes it mine to drive
	var seat_role = list[my_seat].get("role") if my_seat >= 0 and my_seat < list.size() else null   # LAN15b: a craft (dropship controller) has no seat role: String(null) here threw a SCRIPT ERROR every tick (7,790 on the laptop, 12 Dec) and stopped this whole tick: no drive states sent, no other vehicle drawn
	if my_seat >= 0 and own != my_seat and my_seat < list.size() and (seat_role == null or (str(seat_role) == "driver" and list[my_seat].get("occupied") == true)) and not my_role.begins_with("troop_") and not (list[my_seat] as Object).has_meta(DS_META):   # LAN15: a rider never takes the craft; a craft's pilot owns it at once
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
		_put_state(b, v2.global_position, v2.global_basis.get_rotation_quaternion(), _motion(v2))
		var sp: Vector3 = (v2 as RigidBody3D).angular_velocity if v2 is RigidBody3D else Vector3.ZERO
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
		_set_motion(v3, (a[3] as Vector3).lerp(c[3], 0.5))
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
	var pos = game.get("possession") if is_instance_valid(game) else null   # Astra RB-A23
	var r = SafeBuf.new(b)
	var hm := float(r.u32())
	var n: int = r.count_u8(29, 255)   # u16 + flags u8 + 26-byte state = 29 bytes a row
	if not r.ok:
		return
	for k in n:
		var i: int = r.u16()
		var flags: int = r.u8()
		var stt := _get_state(r)
		if not r.ok:
			return   # a torn row: nothing of it is applied (rows before it already were, each whole)
		if i >= list.size() or not is_instance_valid(list[i]) or not (stt[0] as Vector3).is_finite() or not (stt[1] as Quaternion).is_normalized():
			continue
		var v = list[i]
		if i != own or (flags & F_CORR) != 0:   # RB-G6: never hide the vehicle I drive from a stale pre-board packet
			load("res://fps/v68/survnet/survnet.gd").apply_flags(self, i, v, flags)   # V68 SURVNET: the host's hidden bit on my copy
		if flags & F_CORR:
			if i == own:
				own_corrections += 1
				(v as Node3D).global_transform = Transform3D(Basis(stt[1] as Quaternion), stt[0])
				_set_motion(v, stt[2])
				print("VEHNET join: the host put my %s back (%s)" % [_rid(v), str((stt[0] as Vector3).snapped(Vector3.ONE * 0.01))])
			continue
		if i == own:
			continue
		pilot_flags[i] = flags & F_OCC != 0
		# Astra RB-A23: possession.enter can come before the next _join_tick; a parked snapshot in that gap must not clear the new seat's occupied (it stopped the joiner's input / never made the vehicle his)
		if i != my_seat and (pos == null or pos.get("seat") != v or str(pos.get("mode")) == "ON_FOOT"):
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
	var r = SafeBuf.new(b)
	var rq: int = r.u32()
	var ok: bool = r.u8() == 1
	var why: String = r.utf8(128)
	if not r.ok:
		return
	if load("res://fps/v68/survnet/survnet.gd").join_ack(self, rq, ok, why):   # V68 SURVNET: my gun-chair claim's answer
		return
	if rq != req_id:
		return
	seat_acked = 1 if ok else -1
	if ok:
		return
	print("VEHNET join: the host said no to my seat (%s)" % why)
	var pos = game.get("possession")
	if pos == null or not is_instance_valid(pos.get("seat")) or list.find(pos.seat) != my_seat:
		return
	_force_out(pos.seat, "Seat refused by the host: %s" % why)


## joiner: out of the vehicle now (the host said no, or it is a wreck); the host has freed the seat already
func _force_out(v, msg: String) -> void:
	var pos = game.get("possession")
	var i := index_of(v)
	own = -1
	if i >= 0 and not load("res://fps/v58/vehdmg_v58.gd").wrecked(v):
		_kinematic(v, true)
	if pos != null and pos.get("seat") == v and v.has_meta(DS_META):
		if not pos.exit_vehicle():
			pos.release()
	elif pos != null and pos.get("seat") == v and not pos.exit_vehicle():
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
	var r = SafeBuf.new(b)
	var n: int = r.count_u16(4)   # each key is at least its 4-byte length (cap: SafeBuf.MAX_COUNT)
	var theirs := []
	for k in n:
		theirs.append(r.utf8(256))
	if not r.ok:
		return
	if load("res://fps/v68/survnet/survnet.gd").join_map(self, theirs):   # V68 SURVNET: the keyed table
		return
	_ensure_list()
	var mine := list.map(func(v): return _rid(v))
	map_ok = theirs == mine
	map_note = "%d vehicles" % n if map_ok else "host %d %s vs mine %d %s" % [n, str(theirs.slice(0, 6)), mine.size(), str(mine.slice(0, 6))]
	print("VEHNET join: vehicle table %s" % ("matches (%s)" % map_note if map_ok else "DIFFERS: " + map_note))


func _on_packet(from: int, t: int, b: StreamPeerBuffer) -> void:
	if (t < T_VMAP or t > T_VVIEW) and t != T_VFIRE:   # 28..36, + LAN15's 44
		return
	if t == T_VFIRE:
		b.seek(1)
		_on_fire(from, b)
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



## LAN15: a vehicle gun shot, to be drawn on the other machines (no damage there: the shooter's own machine already ran the hit).
## Host: its own vehicles' shots go to every joiner. Joiner: its own driven vehicle's shots go to the host, which draws them and relays them to the others.
## kind 1 = shell (a = origin, b = velocity), kind 2 = bolt (a = origin, b = end, hit = it struck something there).
static func note_fire(v, kind: int, a: Vector3, b: Vector3, hit: bool) -> void:
	if node == null or not is_instance_valid(node) or node.session == null or not a.is_finite() or not b.is_finite():
		return
	var i: int = node.index_of(v)
	if i < 0:
		return
	var local_gunner: bool = (v as Object).has_meta(DS_META) and String(v.get_meta(DS_META)).begins_with("troop_gunner")   # RB-G6: a door gun on this machine
	if L.is_host():
		if node.drive.has(i) and not local_gunner:
			return   # a joiner drives it: its shots come from that joiner (relayed below)
		node._send_fire(0, i, kind, a, b, hit, -1)
	elif node.own == i or (node.my_seat == i and node.my_role.begins_with("troop_gunner")):
		node._send_fire(1, i, kind, a, b, hit, -1)


func _send_fire(to: int, i: int, kind: int, a: Vector3, b: Vector3, hit: bool, skip_peer: int) -> void:
	var w = _world()
	var pk := StreamPeerBuffer.new()
	_fire_seq += 1
	pk.put_u8(T_VFIRE)
	pk.put_u16(i)
	pk.put_u8(kind | (128 if hit else 0))
	for c in [a.x, a.y, a.z, b.x, b.y, b.z]:
		pk.put_float(float(c))
	pk.put_u32(_fire_seq)
	if to == 0 and L.is_host():
		if w == null:
			return
		for pid in w.remotes:
			if int(pid) != skip_peer and session.send(int(pid), pk.data_array, 1, false):
				fires_out += 1
	elif session.send(to, pk.data_array, 1, false):
		fires_out += 1


func _new_fire(pid: int, seq: int) -> bool:
	var seen: Dictionary = _seen_fire.get(pid, {"top": 0, "ids": {}})
	if seq > 0 and seq < int(seen.top) - 1024:   # lan_15d (C2 review A4): the sender started over (a host restart): a fresh window, not 1,000s of shots dropped
		seen = {"top": 0, "ids": {}}
	if seq <= 0 or seq <= int(seen.top) - 64 or seen.ids.has(seq):
		return false
	seen.top = maxi(seq, int(seen.top))
	seen.ids[seq] = true
	for old in seen.ids.keys():
		if int(old) <= int(seen.top) - 64:
			seen.ids.erase(old)
	_seen_fire[pid] = seen
	return true


func _on_fire(from: int, b: StreamPeerBuffer) -> void:
	var r = SafeBuf.new(b)
	var i: int = r.u16()
	var k: int = r.u8()
	var a: Vector3 = r.v3_f32()
	var e: Vector3 = r.v3_f32()
	var seq: int = r.u32()
	if not r.ok or r.avail() != 0 or not a.is_finite() or not e.is_finite() or i >= list.size() or not is_instance_valid(list[i]):
		return
	var kind := k & 127
	if L.is_host():
		var rk := "%d|%d" % [i, from]
		var gun_rider: bool = riders.has(rk) and String(riders[rk].role).begins_with("troop_gunner")   # RB-G6: a joiner's door gun speaks for its own shots
		if not (drive.has(i) and int(drive[i].peer) == from) and not gun_rider:
			return
	elif from != 1 or (i == own and kind <= 2):
		return   # a craft's door-gun riders' shots still draw on its pilot's screen (kinds 3-7)
	var v = list[i]
	if kind == 1:
		if not v.has_method("net_ghost_shell") or v.rounds_cfg.is_empty() or e.length() < 0.1:
			return
	elif kind == 2:
		if not v.has_method("net_ghost_bolt") or a.distance_to(e) < 0.1:
			return
	elif kind < 3 or kind > 7 or a.distance_to(e) < 0.1:
		return
	if not _new_fire(from, seq):
		return
	if L.is_host():
		_send_fire(0, i, kind, a, e, k & 128 != 0, from)
	var flag := (k & 128) != 0
	if kind == 1:
		_visuals[v.get_instance_id()] = v
		v.net_ghost_shell(a, e)
		shell_draws[i] = int(shell_draws.get(i, 0)) + 1
	elif kind == 2:
		v.net_ghost_bolt(a, e, flag)
	elif kind == 3:   # RB-G6 craft guns (drawn only): nose / door / chin guns
		load("res://fps/v66/l2feel/craftguns.gd").net_ghost(v, a, e, flag)
	elif kind == 4 or kind == 5:   # missiles / chin autocannon
		load("res://fps/v66/vulghost/vulguns.gd").net_ghost(v, a, e, kind == 4, flag)
	elif kind == 6:   # Sabre / Lance cannons
		load("res://fps/v66/lance/guns.gd").net_ghost(v, a, e, flag)
	elif kind == 7:   # combat.gd aircraft bolts
		if game == null or game.get("combat") == null or not game.combat.has_method("net_ghost_aircraft_bolt"):
			return
		game.combat.net_ghost_aircraft_bolt(v, a, e, flag)
	fires_drawn += 1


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
	if (r.body as Node3D).global_position.distance_to(at) > float(preload("res://fps/combat/damage.gd").seat_caps(from, float(val("claim_reach_m", 600.0)), 0.0).reach_m):   # Step 6f-7b (RG5-9): a Cobra seat reaches its railgun's range
		return "too far"
	return ""


func _src_of(from: int, label: String) -> Dictionary:
	var w = _world()
	var r = w.remotes.get(from) if w != null else null
	var nid: int = int(r.net_id) if r != null else 0
	return {"team": "unsc", "id": -2000 - nid, "label": label}


func _host_hit(from: int, b: StreamPeerBuffer) -> void:
	var r = SafeBuf.new(b)
	var i: int = r.u16()
	var raw: float = r.f32()
	var label: String = r.utf8(64)
	var has_at: bool = r.u8() == 1
	var lp: Vector3 = r.v3_f32()
	if not r.ok:
		return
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
	load("res://fps/v58/vehdmg_v58.gd").player_round(game, v, minf(raw, float(val("claim_raw_max", 200.0))), label, -1, at, int(_src_of(from, label).id))   # Step 6f-3 (RG5-10): the joiner's id, not the host player's -1000


func _host_boom(from: int, b: StreamPeerBuffer) -> void:
	var r = SafeBuf.new(b)
	var kind: int = r.u8()
	var one_i: int = r.i16()
	var direct_i: int = r.i16()
	var skip_i: int = r.i16()
	var at: Vector3 = r.v3_f32()
	var radius: float = r.f32()
	var dmg: float = r.f32()
	var edge: float = r.f32()
	var cls: String = r.utf8(64)
	var label: String = r.utf8(64)
	if not r.ok:
		return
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
	var r = SafeBuf.new(b)
	var n: int = r.count_u8(11, 255)   # u16 + 2 x f32 + u8 = 11 bytes a row
	if not r.ok:
		return
	hull_rx += 1
	for k in n:
		var i: int = r.u16()
		var hp: float = r.f32()
		var mx: float = r.f32()
		var wreck: bool = r.u8() == 1
		if not r.ok:
			return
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
		_force_out(v, "%s destroyed" % str(v.get("display_name") if v.get("display_name") != null else v.name))   # LAN15b: a craft has no display_name
		# the seated player dies with the vehicle (as the host's own does); the host's copy of my body dies the same death (world.on_proxy_hit),
		# so both stand at the start. Done here, not through my hit points: a death from full health never shows in them (the host's hp is back to full)
		var w = _world()
		if game.get("vitals") != null and float(game.vitals.health) > 0.0:
			preload("res://fps/combat/damage.gd").player_hit(game, float(val("wreck_seated_dmg", 10000.0)), "Vehicle destroyed", "foot", "blast")   # Step 6f-2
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
