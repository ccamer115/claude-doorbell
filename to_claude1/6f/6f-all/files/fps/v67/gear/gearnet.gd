## V67 GEARDMG over the network (geardmg_v67 + net_v67; Claude1, 2 Dec 2026). The host owns the wheel and tread state; the joiner only shows it.
##   host -> joiners  T_GEAR (60, reliable, control channel): every listed vehicle's broken-zone mask. Sent at once when a zone breaks or a repair clears one,
##                    and again every resend_s (2 s) so a joiner that loaded late (or its vehicles spawned late) catches up. A few bytes per vehicle.
##   joiner -> host   T_GEAR_HIT (61, reliable): the joiner's round on a listed vehicle (which vehicle, the hit point in the vehicle's own frame, raw damage). The host checks it
##                    (the joiner's body within claim_reach_m of the point, at most claim_rate per second, raw capped) and applies it through
##                    vehdmg_v58.player_round, so it wears the host's hull and zones like the host's own round; the new mask comes back on T_GEAR.
## The joiner never wears a zone itself (gear.gd hit/blast forward or return on a joiner), so both screens show the host's state.
## Vehicles are named by row id + their order among that row's vehicles (both machines spawn the same rows in the same order).
## Attached by fps/v67/net/boot.gd attach() (one line). Off (either switch) = nothing attached, nothing sent.
## Fiction: a video game.
extends Node

const T_GEAR := 60
const T_GEAR_HIT := 61
const Gear := preload("res://fps/v67/gear/gear.gd")
const L := preload("res://fps/v67/net/loader.gd")
const SafeBuf := preload("res://fps/v67/net/safe_buf.gd")

## gauge controls only (tests/v67gear/gear_pair.gd); never set in the game
static var control_nosend := false      ## the host never sends T_GEAR
static var control_noclaim := false     ## the joiner never forwards its rounds
static var control_localwear := false   ## the joiner wears zones on its own copy (the pre-net behaviour)

static var node: Node = null            ## the one GearNet in the game (null with net or gear off)

var game: Node = null
var session: Node = null
var dirty := true
var last_send_ms := -100000
var pending: Array = []                 ## joiner: the last table from the host, kept until its vehicles exist
var claims: Dictionary = {}             ## host: peer -> [ms of recent claims]
var sent_n := 0
var rx_n := 0
var claims_ok := 0
var claims_refused := 0


static func attach(g: Node, s: Node) -> void:
	if not Gear.on() or not L.on() or g == null or s == null:
		return
	var n = load("res://fps/v67/gear/gearnet.gd").new()
	n.name = "GearNetV67"
	n.game = g
	n.session = s
	g.add_child(n)
	s.packet.connect(n._on_packet)
	node = n
	g.tree_exiting.connect(func(): node = null)


static func is_joiner() -> bool:
	return node != null and is_instance_valid(node) and L.is_client() and not control_localwear


## gear.gd on the host: a zone broke or a repair cleared it
static func note_change() -> void:
	if node != null and is_instance_valid(node) and L.is_host():
		node.dirty = true


## gear.gd hit() on a joiner: the round goes to the host instead of wearing the local copy
static func claim(v, at: Vector3, raw: float, cls: String) -> void:
	if node == null or not is_instance_valid(node) or control_noclaim or not at.is_finite():
		return
	var key: Array = node._key_of(v)
	if key.is_empty():
		return
	var b := StreamPeerBuffer.new()
	b.put_u8(T_GEAR_HIT)
	b.put_utf8_string(String(key[0]))
	b.put_u8(int(key[1]))
	var lp: Vector3 = (v as Node3D).to_local(at)   # the point on the vehicle, not in the world: the two copies are not synced in v0 and can sit apart
	for c in [lp.x, lp.y, lp.z, raw]:
		b.put_float(float(c))
	b.put_utf8_string(cls)
	node.session.send(1, b.data_array, 0, true)


func _listed() -> Array:
	var out := []
	var src: Array = []
	if game.get("vehicles") != null:
		src += game.vehicles
	for v in src:
		if v != null and is_instance_valid(v) and Gear.kind(v) != "":
			out.append(v)
	return out


func _key_of(v) -> Array:
	var rid := Gear.rid(v)
	var n := 0
	for o in _listed():
		if o == v:
			return [rid, n]
		if Gear.rid(o) == rid:
			n += 1
	return []


func _find(rid: String, ord: int):
	var n := 0
	for o in _listed():
		if Gear.rid(o) == rid:
			if n == ord:
				return o
			n += 1
	return null


func _physics_process(_dt: float) -> void:
	if session == null or not is_instance_valid(session) or not session.connected:
		return
	if L.is_host():
		var now := Time.get_ticks_msec()
		if session.roster.size() >= 2 and (dirty or now - last_send_ms > int(Gear.val("net", {}).get("resend_s", 2.0) * 1000.0)):
			_send_table()
			dirty = false
			last_send_ms = now
	elif not pending.is_empty():
		_apply(pending)


func _send_table() -> void:
	if control_nosend:
		return
	var vs := _listed()
	var b := StreamPeerBuffer.new()
	b.put_u8(T_GEAR)
	b.put_u8(mini(vs.size(), 255))
	var counts := {}
	for i in mini(vs.size(), 255):
		var v = vs[i]
		var rid := Gear.rid(v)
		b.put_utf8_string(rid)
		b.put_u8(int(counts.get(rid, 0)))
		counts[rid] = int(counts.get(rid, 0)) + 1
		b.put_u8(Gear.mask(v))
	session.send(0, b.data_array, 0, true)
	sent_n += 1


func _apply(rows: Array) -> void:
	var left := []
	for r in rows:
		var v = _find(String(r[0]), int(r[1]))
		if v == null:
			left.append(r)
			continue
		Gear.apply_mask(game, v, int(r[2]))
	pending = left


func _on_packet(from: int, t: int, b: StreamPeerBuffer) -> void:
	if t != T_GEAR and t != T_GEAR_HIT:
		return
	b.seek(1)
	var r = SafeBuf.new(b)
	if t == T_GEAR and L.is_client():
		var n: int = r.count_u8(6, 255)   # each row: string length u32 + ordinal u8 + mask u8 = at least 6 bytes
		var rows := []
		for i in n:
			var rid: String = r.utf8(256)
			var ord: int = r.u8()
			var mask: int = r.u8()
			if not r.ok:
				return
			rows.append([rid, ord, mask])
		if not r.ok:
			return
		rx_n += 1
		_apply(rows)
	elif t == T_GEAR_HIT and L.is_host():
		var rid: String = r.utf8(256)
		var ord: int = r.u8()
		var lp: Vector3 = r.v3_f32()
		var raw: float = r.f32()
		var cls: String = r.utf8(64)
		if not r.ok or not lp.is_finite() or not is_finite(raw):
			return
		var v = _find(rid, ord)
		var why := "no such vehicle" if v == null else "" if lp.length() < 12.0 else "point off the vehicle"
		var at: Vector3 = (v as Node3D).to_global(lp) if why == "" else Vector3.ZERO
		if why == "":
			why = _check(from, at, raw)
		if why != "":
			claims_refused += 1
			print("GEARNET refused a claim from %d: %s" % [from, why])
			return
		claims_ok += 1
		load("res://fps/v58/vehdmg_v58.gd").player_round(game, v, minf(raw, float(Gear.val("net", {}).get("claim_raw_max", 200.0))), "Rifle" if cls == "small" else "Hit", -1, at, preload("res://fps/combat/damage.gd").joiner_id(from))   # Step 6f-3 (RG5-10): the joiner's id
		if OS.get_environment("GEARNET_DEBUG") == "1":
			print("GEARNET claim %s#%d at local %s zone '%s' mask %d" % [rid, ord, str((v as Node3D).to_local(at)), Gear.zone_at(v, at), Gear.mask(v)])


func _check(from: int, at: Vector3, raw: float) -> String:
	if not at.is_finite() or raw <= 0.0:
		return "bad numbers"
	var now := Time.get_ticks_msec()
	var q: Array = claims.get(from, [])
	while not q.is_empty() and now - int(q[0]) > 1000:
		q.pop_front()
	if q.size() >= int(Gear.val("net", {}).get("claim_rate", 20)):
		return "too many claims"
	q.append(now)
	claims[from] = q
	var w = load("res://fps/v67/net/boot.gd").world
	var body = null
	if w != null and w.get("remotes") != null and (w.remotes as Dictionary).has(from):
		body = w.remotes[from].get("body")
	if body == null or not is_instance_valid(body):
		return "no body for that joiner"
	if (body as Node3D).global_position.distance_to(at) > float(Gear.val("net", {}).get("claim_reach_m", 600.0)):
		return "too far"
	return ""
