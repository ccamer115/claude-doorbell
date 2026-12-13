## V68 SURVNET (survnet_v68; Claude1, 5 Dec 2026): the survival run over the network, on net_v67 + vehnet_v67. Fiction: a video game.
## Cause (read in code, S4e): the joiner ran no survival, so the host's ~20 pooled craft (Cicadas, Dragonflies, Titan Beetles) were missing from its
## vehicle table; vehnet accepts snapshots only when the two tables match, so no vehicle synced; the base guns, bombs, clock and end screen were host only.
## What this does (switch survnet_v68, data/v68/survnet.json, env REACH_SURVNET_V68 wins; needs net_v67 + vehnet_v67; proto 4 while on):
##   MIRROR   a joiner whose own survival_v67 is on runs the run as a mirror: surv.gd builds the same pools, layout, guns and HUD, but its director is off
##            (no clock of its own, no launches, no rounds, no damage). Its clock, Firebase Command's health, the loss and the end screen's lines are the host's.
##   TABLE    the host's vehicle table keeps its rows (a vehicle that goes away leaves a hole, a new one is appended) and goes out keyed (node name | row id),
##            again whenever it grows; the joiner builds its list from those keys, so every vehicle message names the same vehicle on both machines.
##   HIDDEN   a pooled / put-away vehicle's hidden state rides VSNAP's flags byte (16); the joiner hides / shows its copy the pilot's own way.
##   GUNS     the base-gun chairs are seats through vehnet's VSEAT (one more byte: kind 1 = a gun chair, the host decides); the barrels turn on every machine;
##            every shot is drawn everywhere (tracers only), and a joiner's round that bursts or hits is a CLAIM the host re-checks (seat, rate, range, the
##            craft's own track in vehnet's history) and pays out of its own numbers, so damage happens once, on the host.
##   AIRHIT   a joiner's round on a craft (AirDmg) is a claim too (the copy never wears a hull of its own).
##   BOMBS    every Dragonfly bomb is sent once (start, velocity); the joiner draws the arc and the burst, and its own player on foot takes the burst
##            (the host's burst hurts only the host's player: Rule 21). WARN: the run's on-screen warnings.
## One message type: 37 SURV, first byte a sub-op (below). Gauge controls (REACH_SURVNET_CONTROL, never set in play):
##   nomirror (the joiner's director runs) | nokeys (the table goes out positional) | nohidden | noseatcheck | nostate | noclaim | nobombs | noairhit
##   | localbomb (Step 6f-7c red: the old two pools: the joiner's own game takes a bomb, the host's copy of him does not)
##   | nomine (a GUNS packet may turn the joiner's own chair off between sitting and the seat tick: the 5 Dec AA-chair bug)
##   | noturrets (the host sends no AUTOGUNS / AUTOSHOT: the joiner's automatic turrets stand still and draw nothing; tests/v69lan/turret_sync.gd must FAIL)
## TURRETS (rebuild Step 5.8, 12 Dec): Firebase Command's own guns (S4gAutoTurrets: roof battery, East / West AA pods) and the CTR-01 wall-corner turrets
##   (FortTurretsV68) already stand still on a joiner's mirror (their own _physics_process returns on live() and mirror()); the host sends their aim
##   (AUTOGUNS, gun_hz) and every shot it sees (AUTOSHOT: each turret's own shots counter, read every physics frame, no hook in the turret code); the joiner
##   turns its copies, puts a wrecked wall turret into its wreck model and draws the shots through the turret node's own rounds and tracers (drawn only).
extends Node

const T_SURV := 37
const OP_STATE := 1     ## h->c unreliable state_hz: clock, Command hp, hp max, lost, started, endless
const OP_END := 2       ## h->c reliable: the loss's reason and the end screen's lines (late joiners get it too)
const OP_WARN := 3      ## h->c reliable: a warning's text
const OP_BOMB := 4      ## h->c reliable: one bomb: start, velocity
const OP_GUNS := 5      ## h->c unreliable gun_hz: per gun yaw, pitch, who sits (0 nobody, 1 the host's player, 2 a joiner + peer id)
const OP_AIM := 6       ## c->h unreliable gun_hz while seated: slot, yaw, pitch
const OP_SHOT := 7      ## c->h reliable: the joiner's shot (slot, origin, velocity); h->c reliable: any shot, drawn only (slot, origin, velocity)
const OP_CLAIM := 8     ## c->h reliable: a joiner's base-gun round ended: slot, what (1 flak, 2 hit, 3 burst), craft index or -1, where, zone, piece point
const OP_AIRHIT := 9    ## c->h reliable: a joiner's round on a craft: index, raw, class, zone, piece point
const OP_AUTOGUNS := 10 ## h->c unreliable gun_hz: host tick u32; n_auto u8 x (yaw i16, pitch i16); n_fort u8 x (yaw i16, pitch i16, hp u16, state u8 0 intact / 1 wreck); angles rad * 10000
const FortWeap := preload("res://fps/v69/fortweap/fortweap.gd")   # V69 FORTWEAP: the fortress guns' weapon on the wire (flags bits 2-3)
const OP_STRIKE := 14   ## c->h reliable: a joiner's strike call: kind utf8, where 3 f32 (Step 6f-7b, RG5-4); the host runs it
const OP_UPLINK := 13   ## h->c reliable on change (and every uplink_resend_s): up u8 (0 none, 1 standing or wrecked), hp f32, where 3 f32 (Step 6f-5, RG5-10b; 12 is LANVEH OP_REQSPAWN)
const OP_AUTOSHOT := 11 ## h->c reliable, one per physics frame with shots: n u8 x (src u8 0 auto / 1 fort, slot u8, flags u8 1 aa / 2 fort air cfg, origin 3 f32, velocity 3 f32): drawn only
const TUR_Q := 10000.0  ## AUTOGUNS angle steps per radian (i16: +-3.2767 rad covers a wrapped angle; 0.006 deg a step)
const TUR_MAX := 32     ## turrets per list on the wire (the game has 3 + 2)
const AUTO_NODE := "S4gAutoTurrets"
const FORT_NODE := "FortTurretsV68"
const FT_PATH := "res://fps/v68/fortturret/loader.gd"
const F_HIDDEN := 16
const DATA := "res://data/v68/survnet.json"
const L := preload("res://fps/v67/net/loader.gd")
const SafeBuf := preload("res://fps/v67/net/safe_buf.gd")
const SURV := "res://fps/v67/survival/surv.gd"
const VN := "res://fps/v67/vehnet/vehnet.gd"

static var node: Node = null
static var _data = null
static var _flag = null
static var _ctl := "?"

var game: Node = null
var session: Node = null
var tick_n := 0
var stats := {"vmap_sent": 0, "vmap_rx": 0, "keys_missing": 0, "hidden_applied": 0, "shown_applied": 0, "state_rx": 0, "end_rx": 0, "warn_rx": 0,
	"bombs_tx": 0, "bombs_rx": 0, "bomb_hurt": 0.0, "shots_tx": 0, "shots_rx": 0, "claims_tx": 0, "claims_ok": 0, "claims_refused": 0,
	"airhit_tx": 0, "airhit_ok": 0, "airhit_refused": 0, "seat_yes": 0, "seat_no": 0, "director_ticks": 0, "last_refusal": ""}
# host
var _last_n := -1
var gun_seat: Dictionary = {}       ## slot -> joiner peer id
var gun_aim: Dictionary = {}        ## slot -> [yaw, pitch] (a joiner's aim)
var shot_q: Dictionary = {}         ## "peer|kind" -> [ms]
var end_sent: Dictionary = {}       ## peer -> true
var host_lines := PackedStringArray()
var end_reason := ""
var _state_t := 0.0
var _gun_t := 0.0
# joiner
var keys: Array = []                ## the host's keys, by index
var my_slot := -1                   ## the base gun this joiner sits in (-1 none)
var gun_rq := 0
var gun_acked := 0
var state_seen_ms := -1
var bombs: Array = []               ## [{p, v}] the host's bombs, drawn here
var _bomb_n := 0
var _warned_mismatch := false
var _t0_ms := 0
# automatic turrets (both machines)
var tur_fired := 0                  ## host: every turret shot seen (the turrets' own shots counters)
var tur_shots_tx := 0               ## host: shots sent in AUTOSHOT
var tur_drawn := 0                  ## joiner: AUTOSHOT shots drawn
var tur_kind := {}                  ## joiner: drawn rounds by FORTWEAP weapon (TUR-WEAPONS)
var tur_tx := {"tick": -1, "yaw": []}   ## host: the last AUTOGUNS sent (host tick, yaw deg per turret, unquantized)
var tur_rx_tick := -1               ## joiner: the newest AUTOGUNS host tick applied
var tur_hist: Dictionary = {}       ## joiner: host tick -> [yaw deg per turret] read back from my copies after applying
var _tur_hist_order: Array = []
var _tur_seen: Array = []           ## host: shots counter per turret (auto list then fort list) last frame
var _tur_t := 0.0
var _tur_log_t := 0.0
var _tur_warned := false
var _host_keys: Array = []        ## RB-G6: the vehicle table's keys last sent (a lanveh rename keeps the row count)
var _tur_bad_since_ms := -1
var tur_last_rx_ms := -1
var tur_matching_ticks := 0
var _tur_stale_reported := false


static func data() -> Dictionary:
	if _data == null:
		var d = JSON.parse_string(FileAccess.get_file_as_string(DATA)) if FileAccess.file_exists(DATA) else null
		_data = d if d is Dictionary else {}
	return _data


static func val(k: String, d = null):
	return (data().get("values", {}) as Dictionary).get(k, d)


static func flag() -> bool:
	if _flag == null:
		var env := OS.get_environment("REACH_SURVNET_V68").strip_edges().to_lower()
		_flag = (env == "on") if env in ["on", "off"] else bool((data().get("flags", {}) as Dictionary).get("survnet_v68", false))
	return bool(_flag)


## OLDMODEL put-back: force_v66 = off (V67S4e); reset = read the file and env again.
static func force_v66() -> void:
	_flag = false


static func reset() -> void:
	_flag = null
	_ctl = "?"
	_data = null


static func ctl(name: String) -> bool:
	return control().split(",").has(name)


static func control() -> String:
	if _ctl == "?":
		_ctl = OS.get_environment("REACH_SURVNET_CONTROL").strip_edges().to_lower()
	return _ctl


## on = this switch, net and vehnet all on
static func on() -> bool:
	return flag() and L.on() and load(VN).on()


## vehnet.proto: 4 while on (a proto-3 build would read the table positionally and the gun seat byte as garbage)
static func proto(p: int) -> int:
	return 4 if flag() else p


## the joiner's survival is a mirror (its own survival_v67 must be on too: a joiner can't know the host's mode before it connects)
static func mirror() -> bool:
	return on() and L.is_client() and load(SURV).on() and not ctl("nomirror")


static func live() -> bool:
	return node != null and is_instance_valid(node)


## vehnet.attach (one line)
static func attach(g: Node, s: Node) -> void:
	if not on() or g == null or s == null:
		return
	var n = load("res://fps/v68/survnet/survnet.gd").new()
	n.name = "SurvNetV68"
	n.game = g
	n.session = s
	n.process_mode = Node.PROCESS_MODE_ALWAYS
	n._t0_ms = Time.get_ticks_msec()
	g.add_child(n)
	s.packet.connect(n._on_packet)
	node = n
	g.tree_exiting.connect(func(): node = null)
	print("SURVNET on: %s (mirror %s, proto %d, control '%s')" % [L.mode(), str(mirror()), proto(3), control()])


func _vn():
	return load(VN).node


func _world():
	return load("res://fps/v67/net/boot.gd").world


func _surv():
	return load(SURV).get_for(game)


func _guns():
	var sv = _surv()
	return sv.get_node_or_null("SurvBaseGuns") if sv != null else null


func _end():
	var sv = _surv()
	return sv.get_node_or_null("SurvEnd") if sv != null else null


func now_ms() -> int:
	return Time.get_ticks_msec()


func _send(to: int, b: StreamPeerBuffer, reliable: bool) -> void:
	session.send(to, b.data_array, 0 if reliable else 1, reliable)


func _to_all(b: StreamPeerBuffer, reliable: bool, skip := -1) -> void:
	var w = _world()
	if w == null:
		return
	for pid in w.remotes:
		if int(pid) != skip:
			_send(int(pid), b, reliable)


func _buf(op: int) -> StreamPeerBuffer:
	var b := StreamPeerBuffer.new()
	b.put_u8(T_SURV)
	b.put_u8(op)
	return b


static func _put_v3(b: StreamPeerBuffer, p: Vector3) -> void:
	b.put_float(p.x)
	b.put_float(p.y)
	b.put_float(p.z)


## Size-checked: r is a SafeBuf (a short read leaves r.ok false and returns ZERO).
static func _get_v3(r) -> Vector3:
	return r.v3_f32()


# =================================================================================================================================================
# THE TABLE (vehnet hooks)
# =================================================================================================================================================

## a row's key: its node name, unless the engine named it (then its row id and its place among the rows of that id); "" for a hole
static func key_of(vn, v) -> String:
	if v == null or not is_instance_valid(v):
		return ""
	if ctl("nokeys"):
		return vn._rid(v)
	var nm := String((v as Node).name)
	if not nm.begins_with("@"):
		return nm + "|" + vn._rid(v)
	var rid: String = vn._rid(v)
	var k := 0
	for o in vn._build_list():
		if o == v:
			break
		if vn._rid(o) == rid:
			k += 1
	return "%s#%d" % [rid, k]


## vehnet VMAP send (one line): the key that goes out for a row
static func vkey(vn, v) -> String:
	if not on():
		return vn._rid(v)
	return key_of(vn, v)


## vehnet._ensure_list (first line): true = handled here
static func ensure(vn) -> bool:
	if not live() or not on():
		return false
	return node._ensure(vn)


func _ensure(vn) -> bool:
	var n := 0
	if game.get("vehicles") != null:
		n += (game.vehicles as Array).size()
	if L.is_host():
		if n == _last_n and (Engine.get_physics_frames() % 60) != 0:
			return true
		_last_n = n
		var cur: Array = vn._build_list()
		var changed := false
		if ctl("nokeys"):
			changed = cur != vn.list
			vn.list = cur
		else:
			for i in (vn.list as Array).size():
				var v = vn.list[i]
				if v != null and (not is_instance_valid(v) or not cur.has(v)):
					vn.list[i] = null       # a hole: the rows after it keep their numbers
					changed = true
			for v in cur:
				if not (vn.list as Array).has(v):
					vn.list.append(v)
					changed = true
			var cur_keys: Array = []   # RB-G6: a pad buy that reuses a parked craft is renamed REQ_<item>_<n> without changing the count: send the table again
			for v2 in vn.list:
				cur_keys.append(key_of(vn, v2))
			if cur_keys != _host_keys:
				_host_keys = cur_keys
				changed = true
		if changed and not vn.mapped.is_empty():
			vn.mapped.clear()               # the table goes out again to every joiner (vehnet's own VMAP send, next tick)
			print("SURVNET host: the vehicle table changed (%d rows): sent again" % vn.list.size())
		return true
	# joiner: the list follows the host's keys
	if keys.is_empty():
		if not (vn.list as Array).is_empty():
			vn.list = []
		return true
	if n != _last_n:
		_last_n = n
		_rebuild(vn)
	return true


func _local_rows(vn) -> Dictionary:
	var out := {}
	var cand: Array = vn._build_list()
	if game.get("aircraft") != null:
		for c in game.aircraft:
			if c != null and is_instance_valid(c) and not cand.has(c):
				cand.append(c)
	var sv = _surv()
	if sv != null:
		for p in sv.ships + sv.bombers:
			if p.c != null and is_instance_valid(p.c) and not cand.has(p.c):
				cand.append(p.c)
		for e in sv.beetles:
			if e.v != null and is_instance_valid(e.v) and not cand.has(e.v):
				cand.append(e.v)
	for v in cand:
		var k := key_of(vn, v)
		if k != "" and not out.has(k):
			out[k] = v
	return out


func _rebuild(vn) -> void:
	var rows := _local_rows(vn)
	var lst := []
	var miss := 0
	for k in keys:
		var v = rows.get(String(k)) if String(k) != "" else null
		if String(k) != "" and v == null:
			miss += 1
		lst.append(v)
	vn.list = lst
	stats.keys_missing = miss


## vehnet._join_map (after the keys are read): true = handled here
static func join_map(vn, theirs: Array) -> bool:
	if not live() or not on():
		return false
	var n = node
	n.keys = theirs.duplicate()
	n._last_n = -1
	n._rebuild(vn)
	n.stats.vmap_rx = int(n.stats.vmap_rx) + 1
	vn.map_ok = true
	var miss := []
	for i in theirs.size():
		if String(theirs[i]) != "" and vn.list[i] == null:
			miss.append(String(theirs[i]))
	vn.map_note = "%d rows, %d not here%s" % [theirs.size(), miss.size(), (" " + str(miss.slice(0, 6))) if not miss.is_empty() else ""]
	print("SURVNET join: vehicle table (keyed) %s" % vn.map_note)
	return true


## vehnet._send_snap (one line): the hidden bit of a row (0 when off)
static func flag_bits(v) -> int:
	if not on() or ctl("nohidden") or not (v is Node3D):
		return 0
	return F_HIDDEN if not (v as Node3D).visible else 0


## vehnet._send_snap (one line): the velocity sent with a row. Off: linear_velocity or zero (as before). On: a body without linear_velocity (a posed
## craft: the survival pilots set its transform) gets its velocity from vehnet's own track of the last ticks, so the joiner extrapolates it right.
static func vel_of(vn, i: int, v) -> Vector3:
	var lv = v.get("linear_velocity")
	if lv is Vector3:
		return lv
	if not on():
		return Vector3.ZERO
	var h: Array = vn.hist.get(i, [])
	if h.size() < 3:
		return Vector3.ZERO
	var a: Array = h[h.size() - 3]
	var b: Array = h[h.size() - 1]
	var dt := (float(b[0]) - float(a[0])) / 1000.0
	return ((b[1] as Vector3) - (a[1] as Vector3)) / dt if dt > 0.001 else Vector3.ZERO


## vehnet._join_snap (one line): the host's hidden bit on my copy
static func apply_flags(vn, i: int, v, flags: int) -> void:
	if not live() or not on() or not (v is Node3D):
		return
	var hide: bool = flags & F_HIDDEN != 0
	if hide == (not (v as Node3D).visible):
		return
	node._set_hidden(v, hide)


func _set_hidden(v: Node3D, hide: bool) -> void:
	var sv = _surv()
	if sv != null:
		for p in sv.ships:
			if p.c == v:
				if hide:
					p._hide()
				else:
					p._show()
				_count(hide)
				return
		for p in sv.bombers:
			if p.c == v:
				if hide:
					p._hide()
				else:
					v.visible = true
					v.inspection_frozen = true
					(v as CollisionObject3D).collision_layer = 4
					(v as CollisionObject3D).collision_mask = 0
				_count(hide)
				return
		for e in sv.beetles:
			if e.v == v:
				if hide:
					e._hide()
				else:
					v.visible = true
					(v as CollisionObject3D).collision_layer = int(e._layers[0])
					(v as CollisionObject3D).collision_mask = int(e._layers[1])
				_count(hide)
				return
	if not hide and v.has_meta("survclear_v67"):
		load("res://fps/v67/survpad/survpad.gd").restore(v)   # a craft the host's pad bought back
		_count(hide)
		return
	v.visible = not hide
	if v is CollisionObject3D:
		if hide:
			if not v.has_meta("survnet_layers"):
				v.set_meta("survnet_layers", [(v as CollisionObject3D).collision_layer, (v as CollisionObject3D).collision_mask])
			(v as CollisionObject3D).collision_layer = 0
			(v as CollisionObject3D).collision_mask = 0
		elif v.has_meta("survnet_layers"):
			var l: Array = v.get_meta("survnet_layers")
			(v as CollisionObject3D).collision_layer = int(l[0])
			(v as CollisionObject3D).collision_mask = int(l[1])
	_count(hide)


func _count(hide: bool) -> void:
	if hide:
		stats.hidden_applied = int(stats.hidden_applied) + 1
	else:
		stats.shown_applied = int(stats.shown_applied) + 1


# =================================================================================================================================================
# THE MIRROR (surv.gd / survend.gd / baseguns.gd hooks)
# =================================================================================================================================================

## surv._physics_process (first line): true = a mirror: the director does not run here; the host's bombs are drawn
static func mirror_tick(sv, dt: float) -> bool:
	if not mirror():
		if live() and L.is_client():
			node.stats.director_ticks = int(node.stats.director_ticks) + 1
		return false
	if live():
		node._bomb_tick(sv, dt)
	if sv._warn_ui != null and sv._warn_left > 0.0:
		sv._warn_left -= dt
		if sv._warn_left <= 0.0:
			sv._warn_ui.visible = false
	return true


## survend.lines (first line): the host's lines on a mirror (null = the local lines)
static func end_lines(_sv):
	if not live() or not mirror() or node.host_lines.is_empty():
		return null
	return node.host_lines


## baseguns._air_list (first line): on a mirror the pilots never fly, so the air list is every craft shown
static func air_list(bg) -> bool:
	if not mirror():
		return false
	bg._air.clear()
	var r: Dictionary = bg.surv.sec("basegun").get("air_r_m", {})
	for p in bg.surv.ships:
		if p.c != null and (p.c as Node3D).visible:
			bg._air.append([p.c, float(r.get("spirit", 12.0))])
	for b in bg.surv.bombers:
		if b.c != null and (b.c as Node3D).visible:
			bg._air.append([b.c, float(r.get("dragonfly", 6.0))])
	return true


## baseguns._fire (after the round is made, one line): the host's shot goes out to be drawn; a joiner's goes to the host and its end will be a claim
static func on_fire(bg, t: Dictionary, r: Dictionary) -> void:
	if not live() or not on():
		return
	var slot := int(t.get("slot", 0))
	var b: StreamPeerBuffer = node._buf(OP_SHOT)
	b.put_u8(slot)
	_put_v3(b, r.p)
	_put_v3(b, r.v)
	if L.is_host():
		node._to_all(b, true)
	elif mirror():
		r["claim"] = true
		node._send(1, b, true)
	node.stats.shots_tx = int(node.stats.shots_tx) + 1


## baseguns._flak (first line): true = handled here (a drawn-only round: the burst only; a joiner's own round: the burst and a claim)
static func flak_end(bg, r: Dictionary, craft, at: Vector3) -> bool:
	if not live() or not on() or not (r.has("vis") or r.has("claim")):
		return false
	if r.has("fw") and not r.has("claim"):   # V69 FORTWEAP: a drawn weapon round: its own burst, no damage
		FortWeap.draw_end(bg, r, at, -(r.v as Vector3).normalized())
		return true
	if bg.game.get("fx") != null and bg.game.fx != null:
		bg.game.fx.impact(at, -(r.v as Vector3).normalized(), false, true, 0.8)
	if r.has("claim"):
		node._claim(1, craft, at, "", Vector3.INF, String(r.kind))
	return true


## baseguns._hit (first line): as flak_end, for a round that hit something or the ground
static func hit_end(bg, r: Dictionary, h: Dictionary) -> bool:
	if not live() or not on() or not (r.has("vis") or r.has("claim")):
		return false
	if r.has("fw") and not r.has("claim"):   # V69 FORTWEAP: a drawn weapon round: its own burst, no damage
		FortWeap.draw_end(bg, r, h.position, h.get("normal", Vector3.UP))
		return true
	var kind := String(r.kind)
	var at: Vector3 = h.position
	if bg.game.get("fx") != null and bg.game.fx != null:
		if kind == "aa":
			bg.game.fx.impact(at, h.normal, false, true)
		else:
			bg.game.fx.impact(at, h.normal, false, false, float((r.cfg as Dictionary).get("fx_scale", 1.6)))
	if r.has("claim"):
		var col = h.get("collider")
		var AirDmg = load("res://fps/v66/crash/airdmg.gd")
		if AirDmg.is_craft(col):
			node._claim(2, col, at, AirDmg.zone_of(col, int(h.get("shape", -1))), AirDmg.piece_local(col, int(h.get("shape", -1))), kind)
		elif kind == "heavy":
			node._claim(3, null, at, "", Vector3.INF, kind)
	return true


func _claim(what: int, craft, at: Vector3, zone: String, at_local: Vector3, kind: String) -> void:
	var vn = _vn()
	var b := _buf(OP_CLAIM)
	b.put_u8(my_slot if my_slot >= 0 else (0 if kind == "aa" else 1))
	b.put_u8(what)
	b.put_16(vn.index_of(craft) if vn != null and craft != null else -1)
	_put_v3(b, at)
	b.put_utf8_string(zone.left(24))
	b.put_u8(1 if at_local.is_finite() else 0)
	_put_v3(b, at_local if at_local.is_finite() else Vector3.ZERO)
	_send(1, b, true)
	stats.claims_tx = int(stats.claims_tx) + 1


## AirDmg.damage (first line): a joiner's round on a listed craft goes to the host (true = dropped here). Not the craft this joiner drives.
## Step 6f-7b (RG5-4): StrikeNode.request on a joiner (one line): the call goes to the host, which runs the strike (its damage, his credit).
static func strike_req(k: String, at: Vector3) -> void:
	if not live() or not on() or not L.is_client():
		return
	var b: StreamPeerBuffer = node._buf(OP_STRIKE)
	b.put_utf8_string(k.left(24))
	_put_v3(b, at)
	node._send(1, b, true)
	node.stats.strike_tx = int(node.stats.get("strike_tx", 0)) + 1


static func claim_air(game, c, raw: float, cls: String, src: Dictionary, zone: String, at_local: Vector3) -> bool:
	if not live() or not on() or not L.is_client():
		return false
	var vn = node._vn()
	if vn == null or vn.applying:
		return false
	var i: int = vn.index_of(c)
	if i < 0:
		return false
	var mine: bool = i == int(vn.own)   # Step 6f-4 (RG5-8): the craft this joiner flies: its own collisions are worn here (the pilot's craft) AND told to the host
	if mine and cls != "collision":
		return false
	if ctl("noairhit"):
		return true
	var b: StreamPeerBuffer = node._buf(OP_AIRHIT)
	b.put_u16(i)
	b.put_float(raw)
	b.put_utf8_string(cls.left(16))
	b.put_utf8_string(zone.left(24))
	b.put_u8(1 if at_local.is_finite() else 0)
	_put_v3(b, at_local if at_local.is_finite() else Vector3.ZERO)
	b.put_utf8_string(String(src.get("label", "Hit")).left(24))
	node._send(1, b, true)
	node.stats.airhit_tx = int(node.stats.airhit_tx) + 1
	return not mine


## surv.drop_bomb (one line): the host's bomb, sent once
static func on_bomb(_sv, p: Vector3, v: Vector3) -> void:
	if not live() or not on() or not L.is_host() or ctl("nobombs"):
		return
	var b: StreamPeerBuffer = node._buf(OP_BOMB)
	_put_v3(b, p)
	_put_v3(b, v)
	node._to_all(b, true)
	node.stats.bombs_tx = int(node.stats.bombs_tx) + 1


## surv.warn (one line): the host's warning, sent
static func on_warn(_sv, text: String) -> void:
	if not live() or not on() or not L.is_host():
		return
	var b: StreamPeerBuffer = node._buf(OP_WARN)
	b.put_utf8_string(text.left(120))
	node._to_all(b, true)


func _bomb_tick(sv, dt: float) -> void:
	var bm: Dictionary = sv.sec("endless").get("bombers", {})
	var R := float(bm.get("bomb_radius_m", 14.0))
	var D := float(bm.get("bomb_damage", 220.0))
	var every := maxi(1, int(bm.get("full_fx_every", 2)))
	for i in range(bombs.size() - 1, -1, -1):
		var b: Dictionary = bombs[i]
		b.v = (b.v as Vector3) + Vector3(0, -9.8 * dt, 0)
		b.p = (b.p as Vector3) + (b.v as Vector3) * dt
		var p: Vector3 = b.p
		var gy: float = sv.ground(p)
		if p.y <= gy:
			bombs.remove_at(i)
			_bomb_n += 1
			_burst(Vector3(p.x, gy + 0.5, p.z), R, D, _bomb_n % every == 0)
	if sv.bomb_mm == null:
		return
	var mm: MultiMesh = sv.bomb_mm.multimesh
	var n := mini(bombs.size(), mm.instance_count)
	for i in n:
		var b: Dictionary = bombs[i]
		var dir: Vector3 = (b.v as Vector3).normalized()
		var bas := Basis.IDENTITY
		if absf(dir.dot(Vector3.UP)) < 0.999:
			bas = Basis(Quaternion(Vector3.UP, dir))
		mm.set_instance_transform(i, Transform3D(bas, b.p))
	mm.visible_instance_count = n


## the burst on the joiner: drawn only. Step 6f-7c: the joiner's player takes it from the host (Damage.splash on the host's copy of his body -> his hp
## record -> _own_hp), one pool; before, his own game took it here and the host's copy never knew (two pools). Red localbomb: the old way.
func _burst(at: Vector3, R: float, D: float, full_fx: bool) -> void:
	if game.get("fx") != null and game.fx != null:
		if full_fx:
			load("res://fps/v58/vehdmg_v58.gd")._visual(game, null, at, R)
		else:
			game.fx.impact(at, Vector3.UP, false, false)
	var pl = game.get("player")
	if ctl("localbomb") and pl != null and game.get("possession") != null and String(game.possession.mode) == "ON_FOOT" and game.get("vitals") != null and float(game.vitals.health) > 0.0:
		var dp: float = ((pl as Node3D).global_position + Vector3(0, 1, 0)).distance_to(at)
		if dp <= R:
			var d := D * (1.0 - dp / R) * preload("res://fps/v68/blastwall/blastwall.gd").frac(game, at, (pl as Node3D).global_position + Vector3(0, 1, 0))   # V68 BLASTWALL (blastwall_v68): no splash through a wall (off: x1.0)
			preload("res://fps/v68/blastwall/blastwall.gd").player(game, d, "Dragonfly bomb", at)   # V68 BLASTWALL (blastwall_v68): shield first (off: vitals.damage)
			stats.bomb_hurt = float(stats.bomb_hurt) + d


# =================================================================================================================================================
# GUN SEATS (vehnet VSEAT hooks)
# =================================================================================================================================================

## vehnet._host_seat (after the claim is read): a gun-chair claim (kind byte 1) is handled here (true)
static func host_seat(vn, from: int, b: StreamPeerBuffer, rq: int, i: int, op: int, _at: Vector3) -> bool:
	if not live() or not on():
		return false
	var rk = SafeBuf.new(b)
	var kind: int = rk.u8()
	if not rk.ok or kind != 1:
		return false
	node._host_gun_seat(vn, from, rq, i, op)
	return true


func _station(slot: int):
	var c = game.get("combat")
	if c == null or not is_instance_valid(c) or c.get("stations") == null or slot < 0 or slot >= (c.stations as Array).size():
		return null
	return c.stations[slot]


func _host_seated_slot() -> int:
	var pos = game.get("possession")
	if pos == null or String(pos.get("mode")) != "TURRET" or pos.get("seat") == null:
		return -1
	var c = game.get("combat")
	return (c.stations as Array).find(pos.seat) if c != null else -1


func _host_gun_seat(vn, from: int, rq: int, slot: int, op: int) -> void:
	var st = _station(slot)
	if op == 0:
		if int(gun_seat.get(slot, -1)) == from:
			gun_seat.erase(slot)
			gun_aim.erase(slot)
			if st != null:
				st.occupied = false
			print("SURVNET host: gun chair %d freed" % slot)
		return
	var w = _world()
	var r = w.remotes.get(from) if w != null else null
	var bg = _guns()
	var why := ""
	if st == null or bg == null or slot >= (bg.guns as Array).size():
		why = "no such gun"
	elif r == null or not is_instance_valid(r.get("body")):
		why = "no body for you"
	elif not ctl("noseatcheck"):
		if gun_seat.has(slot) and int(gun_seat[slot]) != from:
			why = "gun taken"
		elif _host_seated_slot() == slot or (bool(st.occupied) and not gun_seat.has(slot)):
			why = "gun taken"
		elif (r.body as Node3D).global_position.distance_to((st as Node3D).to_global(st.board_anchor)) > float(val("gun_seat_reach_m", 6.0)):
			why = "too far from the chair"
	var ok := why == ""
	if ok:
		gun_seat[slot] = from
		st.occupied = true
		stats.seat_yes = int(stats.seat_yes) + 1
	else:
		stats.seat_no = int(stats.seat_no) + 1
	print("SURVNET host: %s's claim on gun chair %d: %s" % [String(r.name) if r != null else "?", slot, "yes" if ok else "no (%s)" % why])
	var a := StreamPeerBuffer.new()
	a.put_u8(vn.T_VSEAT_ACK)
	a.put_u32(rq)
	a.put_u8(1 if ok else 0)
	a.put_utf8_string(why)
	session.send(from, a.data_array, 0, true)


## vehnet._join_ack (after it is read): my gun-chair claim's answer is handled here (true)
static func join_ack(_vn, rq: int, ok: bool, why: String) -> bool:
	if not live() or not on() or rq != int(node.gun_rq) or node.gun_rq == 0:
		return false
	node.gun_acked = 1 if ok else -1
	if ok:
		return true
	print("SURVNET join: the host said no to my gun chair (%s)" % why)
	var pos = node.game.get("possession")
	if pos != null and String(pos.get("mode")) == "TURRET":
		if not pos.exit_vehicle():
			var st = pos.seat
			if st != null:
				st.occupied = false
			pos.seat = null
			pos.mode = "ON_FOOT"
			node.game.player.set_active(true)
			node.game.player.eye.make_current()
		pos.message = "Gun refused by the host: %s" % why
	node.my_slot = -1
	return true


func _join_seat_tick() -> void:
	var pos = game.get("possession")
	var c = game.get("combat")
	var slot := -1
	if pos != null and c != null and String(pos.get("mode")) == "TURRET" and pos.get("seat") != null and c.get("stations") != null:
		slot = (c.stations as Array).find(pos.seat)
		var bg = _guns()
		if bg == null or slot >= (bg.guns as Array).size():
			slot = -1
	if slot == my_slot:
		return
	var vn = _vn()
	if vn == null:
		return
	if my_slot >= 0:
		_send_seat(vn, my_slot, 0)
	my_slot = slot
	if slot >= 0:
		gun_acked = 0
		_send_seat(vn, slot, 1)
		print("SURVNET join: I sat in gun chair %d" % slot)


func _send_seat(vn, slot: int, op: int) -> void:
	vn.req_id += 1
	if op == 1:
		gun_rq = vn.req_id
	var b := StreamPeerBuffer.new()
	b.put_u8(vn.T_VSEAT)
	b.put_u32(vn.req_id)
	b.put_u16(slot)
	b.put_u8(op)
	b.put_utf8_string("gunner")
	_put_v3(b, Vector3.ZERO)
	b.put_u8(1)        # kind 1: a gun chair
	session.send(1, b.data_array, 0, true)


# =================================================================================================================================================
# THE TICK
# =================================================================================================================================================

func _physics_process(dt: float) -> void:
	if session == null or not is_instance_valid(session) or not session.connected:
		return
	tick_n += 1
	if L.is_host():
		_host_tick(dt)
	else:
		_join_tick(dt)
	if not L.is_host() and tur_last_rx_ms >= 0 and not _tur_stale_reported and Time.get_ticks_msec() - tur_last_rx_ms >= 5000:
		_tur_stale_reported = true
		print("SURVNET join: AUTOGUNS stale for 5 s or more, current counts unknown")
	if _tur_present(dt):      # Step 5.8: nothing at all runs (no lookups, no log) until a turret node exists; checked once a second
		if L.is_host():
			_tur_host(dt)
		else:
			_tur_join(dt)
		_tur_log(dt)


func _host_tick(dt: float) -> void:
	var w = _world()
	if w == null or w.remotes.is_empty():
		return
	_host_uplink(dt)   # Step 6f-5 (RG5-10b)
	for slot in gun_seat.keys():   # a joiner who left frees its chair
		if not w.remotes.has(int(gun_seat[slot])):
			var st = _station(int(slot))
			if st != null:
				st.occupied = false
			gun_seat.erase(slot)
			gun_aim.erase(slot)
	var sv = _surv()
	if sv == null:
		return
	var bg = _guns()
	for slot in gun_aim:   # a joiner's aim turns the host's barrel
		if bg != null and int(slot) < (bg.guns as Array).size():
			var g: Dictionary = bg.guns[int(slot)]
			(g.yaw as Node3D).rotation.y = float(gun_aim[slot][0])
			(g.pitch as Node3D).rotation.x = float(gun_aim[slot][1])
	_state_t += dt
	if _state_t >= 1.0 / float(val("state_hz", 2)) and not ctl("nostate"):
		_state_t = 0.0
		var en = _end()
		var b := _buf(OP_STATE)
		b.put_float(float(sv.clock))
		b.put_float(float(en.hp) if en != null else -1.0)
		b.put_float(float(en.hp_max) if en != null else -1.0)
		b.put_u8((1 if sv.lost else 0) | (2 if sv.started else 0) | (4 if sv.endless_on else 0))
		_to_all(b, false)
	if sv.lost and not ctl("nostate"):
		if host_lines.is_empty():
			var en2 = _end()
			host_lines = en2.lines() if en2 != null else PackedStringArray(["FIREBASE COMMAND HAS FALLEN"])
			end_reason = String(sv.lost_reason)
		for pid in w.remotes:
			if not end_sent.has(pid):
				end_sent[pid] = true
				var eb := _buf(OP_END)
				eb.put_utf8_string(end_reason)
				eb.put_float(float(sv.clock))
				eb.put_u8(mini(host_lines.size(), 32))
				for k in mini(host_lines.size(), 32):
					eb.put_utf8_string(String(host_lines[k]).left(160))
				_send(int(pid), eb, true)
	_gun_t += dt
	if bg != null and _gun_t >= 1.0 / float(val("gun_hz", 10)):
		_gun_t = 0.0
		var hs := _host_seated_slot()
		var gb := _buf(OP_GUNS)
		gb.put_u8((bg.guns as Array).size())
		for slot in (bg.guns as Array).size():
			var g2: Dictionary = bg.guns[slot]
			gb.put_float((g2.yaw as Node3D).rotation.y)
			gb.put_float((g2.pitch as Node3D).rotation.x)
			if gun_seat.has(slot):
				gb.put_u8(2)
				gb.put_u32(int(gun_seat[slot]))
			else:
				gb.put_u8(1 if hs == slot else 0)
				gb.put_u32(0)
		_to_all(gb, false)


func _join_tick(dt: float) -> void:
	if not mirror():
		return
	_join_seat_tick()
	var bg = _guns()
	if my_slot >= 0 and bg != null and gun_acked >= 0 and my_slot < (bg.guns as Array).size():
		_gun_t += dt
		if _gun_t >= 1.0 / float(val("gun_hz", 10)):
			_gun_t = 0.0
			var g: Dictionary = bg.guns[my_slot]
			var b := _buf(OP_AIM)
			b.put_u8(my_slot)
			b.put_float((g.yaw as Node3D).rotation.y)
			b.put_float((g.pitch as Node3D).rotation.x)
			_send(1, b, false)
	if state_seen_ms < 0 and not _warned_mismatch and now_ms() - _t0_ms > int(float(val("mismatch_warn_s", 20.0)) * 1000.0) and session.is_started:
		_warned_mismatch = true
		print("SURVNET join: MISMATCH: my survival is a mirror but the host sends no survival state (is the host running SURVIVAL_HOST with survnet on?)")


# =================================================================================================================================================
# PACKETS
# =================================================================================================================================================

func _on_packet(from: int, t: int, b: StreamPeerBuffer) -> void:
	if t != T_SURV:
		return
	b.seek(1)
	var r = SafeBuf.new(b)
	var op: int = r.u8()
	if not r.ok:
		return
	if L.is_host():
		match op:
			OP_AIM:
				var slot: int = r.u8()
				var y: float = r.f32()
				var p: float = r.f32()
				if not r.ok:
					return
				if int(gun_seat.get(slot, -1)) == from and is_finite(y) and is_finite(p):
					gun_aim[slot] = [y, clampf(p, -0.4, 1.25)]
			OP_SHOT:
				_host_shot(from, b)
			OP_CLAIM:
				_host_claim(from, b)
			OP_AIRHIT:
				_host_airhit(from, b)
			OP_STRIKE:
				_host_strike(from, b)
		return
	if op == 12:   # LANVEH (Step 5.3) OP_REQSPAWN h->c reliable: a pad vehicle the host made (name, item, transform, buyer): the joiner makes its copy
		load("res://fps/v69/lanveh/lanveh.gd").join_spawn(self, r)
		return
	if not mirror():
		return
	match op:
		OP_STATE:
			_join_state(b)
		OP_END:
			_join_end(b)
		OP_WARN:
			stats.warn_rx = int(stats.warn_rx) + 1
			var sv = _surv()
			var msg: String = r.utf8()
			if sv != null and r.ok:
				sv.warn(msg)
		OP_BOMB:
			var p0 := _get_v3(r)
			var v0 := _get_v3(r)
			if r.ok and p0.is_finite() and v0.is_finite() and bombs.size() < 256:
				bombs.append({"p": p0, "v": v0})
				stats.bombs_rx = int(stats.bombs_rx) + 1
		OP_GUNS:
			_join_guns(b)
		OP_SHOT:
			_join_shot(b)
		OP_AUTOGUNS:
			_join_autoguns(b)
		OP_UPLINK:
			_join_uplink(r)
		OP_AUTOSHOT:
			_join_autoshot(b)


func _join_state(b: StreamPeerBuffer) -> void:
	var r = SafeBuf.new(b)
	var clock: float = r.f32()
	var hp: float = r.f32()
	var hp_max: float = r.f32()
	var fl: int = r.u8()
	if not r.ok:
		return
	var sv = _surv()
	if sv == null or not is_finite(clock):
		return
	state_seen_ms = now_ms()
	stats.state_rx = int(stats.state_rx) + 1
	sv.clock = clock
	sv.started = fl & 2 != 0
	sv.endless_on = fl & 4 != 0
	var en = _end()
	if en != null and hp_max > 0.0 and is_finite(hp):
		en.hp_max = hp_max
		en.hp = clampf(hp, 0.0, hp_max)
		en._hud_text()


func _join_end(b: StreamPeerBuffer) -> void:
	var r = SafeBuf.new(b)
	var reason: String = r.utf8()
	var clock: float = r.f32()
	var n: int = r.count_u8(4, 32)   # the host sends at most 32 lines; each is at least its 4-byte length
	var out := PackedStringArray()
	for k in n:
		out.append(r.utf8())
	if not r.ok:
		return   # a torn end screen changes nothing (a reliable resend or the late-join copy brings the whole one)
	end_reason = reason
	host_lines = out
	stats.end_rx = int(stats.end_rx) + 1
	var sv = _surv()
	if sv == null or sv.lost:
		return
	sv.lost = true
	sv.lost_reason = end_reason
	if is_finite(clock):
		sv.clock = clock
	var at: float = sv.t_of(sv.sec("endless").get("at", "20:00"))
	print("SURVNET join: the host's run is lost (%s): end screen" % end_reason)
	sv.run_lost.emit(end_reason, sv.clock, maxf(0.0, sv.clock - at))


func _join_guns(b: StreamPeerBuffer) -> void:
	var bg = _guns()
	var r = SafeBuf.new(b)
	var n: int = r.count_u8(13, 255)   # yaw f32 + pitch f32 + who u8 + peer u32 = 13 bytes a gun
	if not r.ok:
		return
	for slot in n:
		var y: float = r.f32()
		var p: float = r.f32()
		var who: int = r.u8()
		var peer: int = r.u32()
		if not r.ok:
			return
		if bg == null or slot >= (bg.guns as Array).size():
			continue
		var st = _station(slot)
		var mine := slot == my_slot or (who == 2 and int(peer) == int(session.my_id))
		if not mine and not ctl("nomine") and st != null and String(game.possession.get("mode")) == "TURRET" and game.possession.get("seat") == st:
			mine = true   # GUNMINE (5 Dec, the 2-of-9 joiner AA chair that fired nothing): my_slot is set only on _join_seat_tick's next tick; a GUNS packet saying nobody (who 0) that lands between sitting and that tick turned my own chair's occupied off for good, and combat.gd fires only from an occupied seat
		if not mine:
			var g: Dictionary = bg.guns[slot]
			(g.yaw as Node3D).rotation.y = y
			(g.pitch as Node3D).rotation.x = p
			if st != null:
				st.occupied = who != 0


func _join_shot(b: StreamPeerBuffer) -> void:
	var r = SafeBuf.new(b)
	var slot: int = r.u8()
	var o := _get_v3(r)
	var v := _get_v3(r)
	if not r.ok:
		return
	var bg = _guns()
	if bg == null or slot >= (bg.guns as Array).size() or not o.is_finite() or not v.is_finite():
		return
	_vis_round(bg, slot, o, v)
	stats.shots_rx = int(stats.shots_rx) + 1


## a shot drawn only (its tracer, its burst; nothing it touches is hurt here)
func _vis_round(bg, slot: int, o: Vector3, v: Vector3) -> void:
	var g: Dictionary = bg.guns[slot]
	var c: Dictionary = g.cfg
	var speed := maxf(1.0, v.length())
	bg.rounds.append({"p": o, "v": v, "left": float(c.get("range_m", 2500.0)) / speed, "kind": String(g.basegun_v67), "cfg": c, "vis": true})
	if bg.rounds.size() > 160:
		bg.rounds.pop_front()
	if game.get("fx") != null and game.fx != null:
		game.fx.muzzle(Transform3D(bg._look(v.normalized()), o), "pd")


# ---- host: claims --------------------------------------------------------------------------------------------------------------------------------

func _rate(from: int, kind: String, per_s: float) -> bool:
	var key := "%d|%s" % [from, kind]
	var q: Array = shot_q.get(key, [])
	var now := now_ms()
	while not q.is_empty() and now - int(q[0]) > 1000:
		q.pop_front()
	if float(q.size()) >= per_s:
		return false
	q.append(now)
	shot_q[key] = q
	return true


func _refuse(what: String, from: int, why: String) -> void:
	stats.claims_refused = int(stats.claims_refused) + 1
	stats.last_refusal = "%s: %s" % [what, why]
	print("SURVNET host: refused a %s from %d: %s" % [what, from, why])


func _host_shot(from: int, b: StreamPeerBuffer) -> void:
	var r0 = SafeBuf.new(b)
	var slot: int = r0.u8()
	var o := _get_v3(r0)
	var v := _get_v3(r0)
	if not r0.ok:
		return
	var bg = _guns()
	var why := ""
	if bg == null or slot >= (bg.guns as Array).size():
		why = "no such gun"
	elif not o.is_finite() or not v.is_finite():
		why = "bad numbers"
	elif not ctl("noseatcheck") and int(gun_seat.get(slot, -1)) != from:
		why = "not your gun"
	if why == "":
		var g: Dictionary = bg.guns[slot]
		var c: Dictionary = g.cfg
		if o.distance_to((g.muzzle as Node3D).global_position) > float(val("shot_muzzle_slack_m", 15.0)):
			why = "not at the muzzle"
		elif v.length() > float(c.get("speed_mps", 900.0)) * 1.1:
			why = "too fast"
		elif not _rate(from, "shot%d" % slot, float(c.get("rate_hz", 4.0)) * float(val("shot_rate_slack", 1.5)) + 2.0):
			why = "too many shots"
	if why != "":
		_refuse("shot", from, why)
		return
	_vis_round(bg, slot, o, v)
	stats.shots_rx = int(stats.shots_rx) + 1
	var g2: Dictionary = bg.guns[slot]
	bg.stats["shots_" + String(g2.basegun_v67)] = int(bg.stats["shots_" + String(g2.basegun_v67)]) + 1
	var fb := _buf(OP_SHOT)   # the other joiners draw it too
	fb.put_u8(slot)
	_put_v3(fb, o)
	_put_v3(fb, v)
	_to_all(fb, true, from)


## where the craft (vehnet row i) was over the last claim_hist_ms: the nearest it came to p (INF: no record)
func _hist_dist(i: int, p: Vector3) -> float:
	var vn = _vn()
	if vn == null:
		return INF
	var h: Array = vn.hist.get(i, [])
	var since := now_ms() - int(val("claim_hist_ms", 1500))
	var best := INF
	for k in range(h.size() - 1, -1, -1):
		if int(h[k][0]) < since:
			break
		best = minf(best, (h[k][1] as Vector3).distance_to(p))
	return best


func _host_claim(from: int, b: StreamPeerBuffer) -> void:
	var r0 = SafeBuf.new(b)
	var slot: int = r0.u8()
	var what: int = r0.u8()
	var ci: int = r0.i16()
	var at := _get_v3(r0)
	var zone: String = r0.utf8(64)
	var has_l: bool = r0.u8() == 1
	var lp := _get_v3(r0)
	if not r0.ok:
		return
	var bg = _guns()
	var vn = _vn()
	var why := ""
	var craft = null
	if ctl("noclaim"):
		return
	if bg == null or vn == null or slot >= (bg.guns as Array).size():
		why = "no such gun"
	elif not at.is_finite() or not lp.is_finite() or not what in [1, 2, 3]:
		why = "bad numbers"
	elif not ctl("noseatcheck") and int(gun_seat.get(slot, -1)) != from:
		why = "not your gun"
	var g: Dictionary = bg.guns[slot] if why == "" else {}
	var c: Dictionary = g.get("cfg", {})
	var kind := String(g.get("basegun_v67", ""))
	if why == "":
		if what == 1 and kind != "aa":
			why = "flak from a heavy gun"
		elif at.distance_to((g.muzzle as Node3D).global_position) > float(c.get("range_m", 2500.0)) + float(val("claim_range_slack_m", 150.0)):
			why = "out of range"
		elif not _rate(from, "claim%d" % slot, float(c.get("rate_hz", 4.0)) * float(val("shot_rate_slack", 1.5)) + 2.0):
			why = "too many claims"
	if why == "" and what in [1, 2]:
		craft = vn.list[ci] if ci >= 0 and ci < (vn.list as Array).size() else null
		var AirDmg = load("res://fps/v66/crash/airdmg.gd")
		if craft == null or not is_instance_valid(craft) or not AirDmg.is_craft(craft) or not (craft as Node3D).visible:
			why = "no such craft"
		else:
			var reach: float
			if what == 1:
				var r: Dictionary = bg.surv.sec("basegun").get("air_r_m", {})
				var ar := float(r.get("dragonfly", 6.0)) if String((craft as Node).name).begins_with("SurvDragonfly") else float(r.get("spirit", 12.0))
				reach = ar + float(c.get("flak_r_m", 6.0)) + float(val("claim_slack_m", 12.0))
			else:
				reach = float(val("claim_hull_m", 45.0))
			var d := _hist_dist(ci, at)
			if d > reach:
				why = "the craft was not there (%.0f m > %.0f m)" % [d, reach]
	if why != "":
		_refuse("gun claim", from, why)
		return
	stats.claims_ok = int(stats.claims_ok) + 1
	if what == 1:
		bg.stats.flak_aa = int(bg.stats.flak_aa) + 1
		bg._air_damage(craft, float(c.get("damage", 45.0)), "aa")
	elif what == 2:
		if kind == "aa":
			bg.stats.hits_aa = int(bg.stats.hits_aa) + 1
			bg._air_damage(craft, float(c.get("damage", 45.0)), "aa", zone, lp if has_l else Vector3.INF)
		else:
			bg.stats.hits_heavy = int(bg.stats.hits_heavy) + 1
			bg._air_damage(craft, float(c.get("damage", 180.0)), "heavy", zone, lp if has_l else Vector3.INF)
			bg._explode(at, float(c.get("splash_r_m", 7.0)), float(c.get("damage", 180.0)))
	else:
		bg.stats.hits_heavy = int(bg.stats.hits_heavy) + 1
		bg._explode(at, float(c.get("splash_r_m", 7.0)), float(c.get("damage", 180.0)))
	if game.get("fx") != null and game.fx != null:   # the host's own player sees the burst where the joiner's round burst
		game.fx.impact(at, Vector3.UP, false, kind == "aa", 0.8 if what == 1 else float(c.get("fx_scale", 1.6)))


## host: a joiner's strike call (OP_STRIKE): the host's StrikeV69 node runs it, credited to him (-2000 - net id)
func _host_strike(from: int, b: StreamPeerBuffer) -> void:
	var r0 = SafeBuf.new(b)
	var k: String = r0.utf8(64)
	var at := _get_v3(r0)
	if not r0.ok:
		return
	var sn = load("res://fps/v69/strike/strike.gd").node_of(game)
	var why: String = "no strike node" if sn == null else sn.net_strike(from, k, at, preload("res://fps/combat/damage.gd").joiner_id(from))
	if why == "":
		stats.strike_ok = int(stats.get("strike_ok", 0)) + 1
	else:
		stats.strike_refused = int(stats.get("strike_refused", 0)) + 1
	print("SURVNET host: strike %s from %d at %s: %s" % [k, from, str(at.round()), "in the air" if why == "" else "refused: " + why])


func _host_airhit(from: int, b: StreamPeerBuffer) -> void:
	var r0 = SafeBuf.new(b)
	var i: int = r0.u16()
	var raw: float = r0.f32()
	var cls: String = r0.utf8(64)
	var zone: String = r0.utf8(64)
	var has_l: bool = r0.u8() == 1
	var lp := _get_v3(r0)
	var label: String = r0.utf8(64)
	if not r0.ok:
		return
	var vn = _vn()
	var AirDmg = load("res://fps/v66/crash/airdmg.gd")
	var craft = vn.list[i] if vn != null and i < (vn.list as Array).size() else null
	var why := ""
	var w = _world()
	var r = w.remotes.get(from) if w != null else null
	if craft == null or not is_instance_valid(craft) or not AirDmg.is_craft(craft):
		why = "no such craft"
	elif not is_finite(raw) or raw <= 0.0 or not lp.is_finite():
		why = "bad numbers"
	elif not cls in ["small", "medium", "heavy", "blast", "missile", "plasma", "collision"]:
		why = "unknown class"
	elif cls == "collision" and int((vn.drive.get(i, {}) as Dictionary).get("peer", -1)) != from:   # Step 6f-4 (RG5-8): only the craft's own pilot reports its collisions
		why = "not his craft"
	elif r == null or not is_instance_valid(r.get("body")):
		why = "no body for that joiner"
	elif (r.body as Node3D).global_position.distance_to((craft as Node3D).global_position) > float(preload("res://fps/combat/damage.gd").seat_caps(from, float(val("airhit_reach_m", 600.0)), 0.0).reach_m) + _speed(craft) * 0.5:   # Step 6f-7b (RG5-9)
		why = "too far"
	elif not _rate(from, "airhit", float(val("airhit_rate", 30))):
		why = "too many claims"
	if why != "":
		stats.airhit_refused = int(stats.airhit_refused) + 1
		_refuse("craft hit", from, why)
		return
	stats.airhit_ok = int(stats.airhit_ok) + 1
	var nid: int = int(r.net_id)
	if cls == "collision":   # Step 6f-4 (RG5-8): the joiner pilot's own crash, as the host's own pilot's (no team: a collision has no shooter), not clipped
		AirDmg.damage(game, craft, raw, cls, {"label": label}, zone, lp if has_l else Vector3.INF)
		return
	AirDmg.damage(game, craft, minf(raw, float(preload("res://fps/combat/damage.gd").seat_caps(from, 0.0, float(val("airhit_raw_max", 200.0))).raw_max)), cls,   # Step 6f-7b (RG5-9): a Cobra seat's railgun keeps its 450
 {"team": "unsc", "id": -2000 - nid, "label": label}, zone, lp if has_l else Vector3.INF)


func _speed(c) -> float:
	var v = c.get("velocity")
	if v is Vector3:
		return (v as Vector3).length()
	v = c.get("linear_velocity")
	return (v as Vector3).length() if v is Vector3 else 0.0


func summary() -> Dictionary:
	var s := stats.duplicate()
	s["gun_seat"] = gun_seat.duplicate()
	s["my_slot"] = my_slot
	s["keys"] = keys.size()
	s["bombs_in_air"] = bombs.size()
	s["turrets"] = {"fired": tur_fired, "sent": tur_shots_tx, "drawn": tur_drawn, "rx_tick": tur_rx_tick}
	return s


# =================================================================================================================================================
# AUTOMATIC TURRETS (rebuild Step 5.8): Firebase Command's own guns (S4gAutoTurrets.tur) and the CTR-01 wall-corner turrets (FortTurretsV68.turrets)
# =================================================================================================================================================
# Found by node name under the survival node; none (turret lane not merged, survival off, layout off) = nothing sent, nothing drawn, no error.
# A joiner's copies already stand still (their own _physics_process returns on survnet live() + mirror(); fort take() wears no hp there); this drives
# their yaw / pitch nodes, the wreck model and the drawn rounds (the turret node's own _tick_rounds / _draw_tracers, rounds marked vis).

var _tur_here := false
var _tur_check_t := 1.0


func _tur_present(dt: float) -> bool:
	_tur_check_t += dt
	if _tur_check_t >= 1.0:
		_tur_check_t = 0.0
		_tur_here = _tur_node(AUTO_NODE) != null or _tur_node(FORT_NODE) != null
	return _tur_here


func _tur_node(nm: String):
	var sv = _surv()
	var n = sv.get_node_or_null(nm) if sv != null else null
	return n if n != null and is_instance_valid(n) else null


static func _tur_list(n, prop: String) -> Array:
	if n == null:
		return []
	var a = n.get(prop)
	return a if a is Array else []


func _ft():
	return load(FT_PATH) if ResourceLoader.exists(FT_PATH) else null


static func _q(a: float) -> int:
	return clampi(int(roundf(wrapf(a, -PI, PI) * TUR_Q)), -32767, 32767)


## yaw (rad, wrapped) of every turret: the auto list (its yaw node), then the fort list (its own yaw)
func _tur_yaws() -> Array:
	var out: Array = []
	for t in _tur_list(_tur_node(AUTO_NODE), "tur"):
		var y = t.get("yaw")
		out.append(wrapf((y as Node3D).rotation.y, -PI, PI) if y is Node3D and is_instance_valid(y) else 0.0)
	for t in _tur_list(_tur_node(FORT_NODE), "turrets"):
		out.append(wrapf(float(t.get("yaw", 0.0)), -PI, PI))
	return out


func _tur_wrecks() -> int:
	var k := 0
	for t in _tur_list(_tur_node(FORT_NODE), "turrets"):
		if String(t.get("state", "")) == "wreck":
			k += 1
	return k


static func _deg_list(rad: Array, step := 1.0) -> Array:
	var out: Array = []
	for a in rad:
		out.append(snappedf(rad_to_deg(float(a)), step))
	return out


## the gauge's read-out (tests/v69lan/turret_sync.gd): host = the last AUTOGUNS sent (its tick, its yaws) and the shots fired; joiner = my copies now
func tur_sample() -> Dictionary:
	var host := L.is_host()
	var yaws: Array = tur_tx.yaw if host and int(tur_tx.tick) >= 0 else _deg_list(_tur_yaws(), 0.01)
	return {"n": _tur_yaws().size(), "tick": int(tur_tx.tick) if host else tur_rx_tick, "yaw": yaws, "shots": tur_fired if host else tur_drawn,
		"sent": tur_shots_tx, "wrecks": _tur_wrecks()}


## joiner: my copies' yaws (deg) right after the AUTOGUNS of host tick t was applied; [] if that packet never came (lost or too old)
func tur_yaw_at(t: int) -> Array:
	return tur_hist.get(t, [])


func _tur_log(dt: float) -> void:
	_tur_log_t += dt
	if _tur_log_t < 5.0:
		return
	_tur_log_t = 0.0
	if _surv() == null or (not L.is_host() and not mirror()):
		return
	var y := _tur_yaws()
	print("SURVNET turrets: n=%d yaw=%s shots=%d wrecks=%d (%s, tick %d)" % [y.size(), str(_deg_list(y)), tur_fired if L.is_host() else tur_drawn, _tur_wrecks(),
		"host fired, sent %d" % tur_shots_tx if L.is_host() else "joiner drawn, host tick %d" % tur_rx_tick, tick_n])
	var fws: Dictionary = FortWeap.stats
	print("SURVNET TUR-WEAPONS %s shell=%d missile=%d mg=%d" % (["host launched", int(fws.shell_launch), int(fws.missile_launch), int(fws.mg_launch)] if L.is_host() else ["joiner drawn", int(tur_kind.get("shell", 0)), int(tur_kind.get("missile", 0)), int(tur_kind.get("mg", 0))]))


# ---- host --------------------------------------------------------------------------------------------------------------------------------------------

func _tur_host(dt: float) -> void:
	var na = _tur_node(AUTO_NODE)
	var nf = _tur_node(FORT_NODE)
	var al := _tur_list(na, "tur")
	var fl := _tur_list(nf, "turrets")
	if al.is_empty() and fl.is_empty():
		return
	var w = _world()
	var send: bool = w != null and not w.remotes.is_empty() and not ctl("noturrets")   # RED CONTROL noturrets: nothing goes out
	# shots: each turret's own counter (autoturret.gd / fortturret.gd _fire_auto: t.shots += 1); a rise since last frame is a shot to draw
	if _tur_seen.size() != al.size() + fl.size():
		_tur_seen.resize(al.size() + fl.size())   # new rows start at 0: a turret is bound with shots 0
		for k in _tur_seen.size():
			if _tur_seen[k] == null:
				_tur_seen[k] = 0
	var shots: Array = []
	var FT = null
	for k in _tur_seen.size():
		var fort := k >= al.size()
		var t: Dictionary = fl[k - al.size()] if fort else al[k]
		var now := int(t.get("shots", 0))
		var d := now - int(_tur_seen[k])
		_tur_seen[k] = now
		if d <= 0:
			continue
		tur_fired += d
		if not send:
			continue
		if fort and FT == null:
			FT = _ft()
		for j in mini(d, 4):   # more than one in a frame (never at the game's rates) is drawn up to 4
			var e := _tur_shot_auto(t, j) if not fort else _tur_shot_fort(t, FT)
			if not e.is_empty():
				e["src"] = 1 if fort else 0
				e["slot"] = k - al.size() if fort else k
				shots.append(e)
	if send and not shots.is_empty():
		var n := mini(shots.size(), 64)
		var sb := _buf(OP_AUTOSHOT)
		sb.put_u8(n)
		for i in n:
			var e: Dictionary = shots[i]
			sb.put_u8(int(e.src))
			sb.put_u8(int(e.slot))
			sb.put_u8(int(e.flags))
			_put_v3(sb, e.o)
			_put_v3(sb, e.v)
		_to_all(sb, true)   # reliable, as the base guns' drawn shots (OP_SHOT h->c): the shot count must match
		tur_shots_tx += n
	_tur_t += dt
	if not send or _tur_t < 1.0 / float(val("gun_hz", 10)):
		return
	_tur_t = 0.0
	var gb := _buf(OP_AUTOGUNS)
	gb.put_u32(tick_n)
	var yaws: Array = []
	var nal := mini(al.size(), TUR_MAX)
	gb.put_u8(nal)
	for i in nal:
		var t: Dictionary = al[i]
		var yn = t.get("yaw")
		var pn = t.get("pitch")
		var y := (yn as Node3D).rotation.y if yn is Node3D and is_instance_valid(yn) else 0.0
		gb.put_16(_q(y))
		gb.put_16(_q((pn as Node3D).rotation.x if pn is Node3D and is_instance_valid(pn) else 0.0))
		yaws.append(rad_to_deg(wrapf(y, -PI, PI)))
	var nfl := mini(fl.size(), TUR_MAX)
	gb.put_u8(nfl)
	for i in nfl:
		var t: Dictionary = fl[i]
		var y := float(t.get("yaw", 0.0))
		gb.put_16(_q(y))
		gb.put_16(_q(float(t.get("pitch", 0.0))))
		gb.put_u16(clampi(int(roundf(float(t.get("hp", 0.0)))), 0, 65535))
		gb.put_u8(1 if String(t.get("state", "")) == "wreck" else 0)
		yaws.append(rad_to_deg(wrapf(y, -PI, PI)))
	_to_all(gb, false)
	tur_tx = {"tick": tick_n, "yaw": yaws}


## the j-th most recent shot of a Firebase Command gun, rebuilt from its barrel as autoturret.gd _fire_auto makes it (no spread: drawn only)
func _tur_shot_auto(t: Dictionary, j: int) -> Dictionary:
	var ml = t.get("muzzles")
	var pn = t.get("pitch")
	if not (ml is Array) or (ml as Array).is_empty() or not (pn is Node3D) or not is_instance_valid(pn):
		return {}
	var mi := posmod(int(t.get("muz_idx", 0)) - 1 - j, (ml as Array).size())   # _fire_auto moves muz_idx on after each shot
	var muzzle = ml[mi]
	if not (muzzle is Node3D) or not is_instance_valid(muzzle):
		return {}
	var c: Dictionary = t.get("cfg", {})
	var fwd := ((pn as Node3D).global_basis.z * float(t.get("fwd_sign", 1.0))).normalized()
	var kind := String(c.get("round", "heavy"))
	return {"o": (muzzle as Node3D).global_position + fwd * 0.5, "v": fwd * float(c.get("speed_mps", 600.0)), "flags": (1 if kind == "aa" else 0) | (FortWeap.bits(kind) << 2)}


## a wall-corner turret's shot, rebuilt as fortturret.gd _fire_auto / _barrel_dir make it (no spread: drawn only)
func _tur_shot_fort(t: Dictionary, FT) -> Dictionary:
	var root = t.get("root")
	var muzzle = t.get("muzzle")
	if not (root is Node3D) or not is_instance_valid(root) or not (muzzle is Node3D) or not is_instance_valid(muzzle):
		return {}
	var air := String(t.get("tkind", "")) == "air"
	var c: Dictionary = FortWeap.corner(FT.val("air" if air else "ground", {})) if FT != null else {}   # V69 FORTWEAP
	var yaw := float(t.get("yaw", 0.0))
	var pitch := float(t.get("pitch", 0.0))
	var cp := cos(pitch)
	var fwd := ((root as Node3D).global_basis * Vector3(sin(yaw) * cp, sin(pitch), cos(yaw) * cp)).normalized()
	var kind := String(c.get("kind", "heavy"))
	return {"o": (muzzle as Node3D).global_position + fwd * 0.6, "v": fwd * float(c.get("speed_mps", 900.0)), "flags": (1 if kind == "aa" else 0) | (2 if air else 0) | (FortWeap.bits(kind) << 2)}


# ---- joiner ------------------------------------------------------------------------------------------------------------------------------------------

## the drawn rounds fly on my copies (their own _physics_process returns on a mirror, so their rounds and tracers are ticked here)
func _tur_join(dt: float) -> void:
	if not mirror():
		return
	var sv = _surv()
	if sv == null or sv.paused():
		return
	for nm in [AUTO_NODE, FORT_NODE]:
		var n = _tur_node(nm)
		if n == null or n.get("mm") == null or not (n.get("rounds") is Array):
			continue
		if not (n.rounds as Array).is_empty():
			n._air_list()   # survnet.air_list on a mirror: every craft shown, so a drawn flak round bursts by its craft
			n._tick_rounds(dt)
		n._draw_tracers()


func _join_autoguns(b: StreamPeerBuffer) -> void:
	var r = SafeBuf.new(b)
	var tick: int = r.u32()
	var na: int = r.count_u8(4, TUR_MAX)   # yaw i16 + pitch i16
	var av: Array = []
	for i in na:
		av.append(Vector2(float(r.i16()) / TUR_Q, float(r.i16()) / TUR_Q))
	var nf: int = r.count_u8(7, TUR_MAX)   # yaw i16 + pitch i16 + hp u16 + state u8
	var fv: Array = []
	for i in nf:
		fv.append([float(r.i16()) / TUR_Q, float(r.i16()) / TUR_Q, float(r.u16()), r.u8()])
	if not r.ok:
		return   # torn: the next one (gun_hz) brings it all
	if tick <= tur_rx_tick:
		return   # an older packet late (unreliable): never turn back
	tur_rx_tick = tick
	var al := _tur_list(_tur_node(AUTO_NODE), "tur")
	var nfn = _tur_node(FORT_NODE)
	var fl := _tur_list(nfn, "turrets")
	# This is a count diagnostic. A missing stream is a separate condition.
	var received_ms := Time.get_ticks_msec()
	if tur_last_rx_ms >= 0 and received_ms - tur_last_rx_ms >= 5000:
		if not _tur_stale_reported:
			print("SURVNET join: AUTOGUNS gap of at least 5 s, intermediate counts unknown")
		tur_matching_ticks = 0
	_tur_stale_reported = false
	tur_last_rx_ms = received_ms
	if al.size() != na or fl.size() != nf:
		tur_matching_ticks = 0
		if _tur_bad_since_ms < 0:
			_tur_bad_since_ms = received_ms
		if not _tur_warned and received_ms - _tur_bad_since_ms >= 5000:
			_tur_warned = true
			print("SURVNET join: MISMATCH first seen %d ms ago, host %d + %d, local %d + %d" % [received_ms - _tur_bad_since_ms, na, nf, al.size(), fl.size()])
	else:
		tur_matching_ticks += 1
		if _tur_bad_since_ms >= 0:
			print("SURVNET join: automatic turret counts match the host now (%d + %d)" % [na, nf])
		_tur_bad_since_ms = -1
		_tur_warned = false
	for i in mini(na, al.size()):
		var t: Dictionary = al[i]
		var yn = t.get("yaw")
		var pn = t.get("pitch")
		if yn is Node3D and is_instance_valid(yn):
			(yn as Node3D).rotation.y = (av[i] as Vector2).x
		if pn is Node3D and is_instance_valid(pn):
			(pn as Node3D).rotation.x = (av[i] as Vector2).y
	for i in mini(nf, fl.size()):
		var t: Dictionary = fl[i]
		var e: Array = fv[i]
		t.hp = e[2]
		if int(e[3]) == 1 and String(t.get("state", "")) != "wreck" and nfn.has_method("_to_state"):
			nfn._to_state(t, "wreck")   # the turret's own wreck change: model, hulls, the wreck burst, the say line
		if String(t.get("state", "")) == "wreck":
			continue
		t.yaw = e[0]
		t.pitch = e[1]
		if nfn.has_method("_pose"):
			nfn._pose(t)   # head + far LOD head, the turret's own pose rule
	var ys := _deg_list(_tur_yaws(), 0.01)
	tur_hist[tick] = ys
	_tur_hist_order.append(tick)
	while _tur_hist_order.size() > 300:   # 30 s at gun_hz 10
		tur_hist.erase(_tur_hist_order.pop_front())


func _join_autoshot(b: StreamPeerBuffer) -> void:
	var r = SafeBuf.new(b)
	var n: int = r.count_u8(27, 64)   # src u8 + slot u8 + flags u8 + origin 12 + velocity 12
	var rows: Array = []
	for i in n:
		rows.append([r.u8(), r.u8(), r.u8(), _get_v3(r), _get_v3(r)])
	if not r.ok:
		return
	var na = _tur_node(AUTO_NODE)
	var nf = _tur_node(FORT_NODE)
	var FT = null
	for e in rows:
		var fort := int(e[0]) == 1
		var nd = nf if fort else na
		var slot := int(e[1])
		var o: Vector3 = e[3]
		var v: Vector3 = e[4]
		if nd == null or int(e[0]) > 1 or not o.is_finite() or not v.is_finite() or v.length() < 1.0 or not (nd.get("rounds") is Array):
			continue
		var lst := _tur_list(nd, "turrets" if fort else "tur")
		if slot >= lst.size():
			continue
		var t: Dictionary = lst[slot]
		var c: Dictionary = {}
		if fort:
			if FT == null:
				FT = _ft()
			c = FT.val("air" if int(e[2]) & 2 != 0 else "ground", {}) if FT != null else {}
		else:
			c = t.get("cfg", {})
		var kind := "aa" if int(e[2]) & 1 != 0 else "heavy"
		var rd := {"p": o, "v": v, "left": float(c.get("range_m", 1500.0 if fort else 900.0)) / v.length(), "kind": kind, "cfg": c, "vis": true}
		if not fort and t.has("exclude_rids"):   # RB-G8/G14: a joiner's drawn fortress round never meets its own building (YAW_MAIN low shots hit COL_LOOKOUT_CEILING)
			rd["exclude"] = t.exclude_rids
		var fwk := FortWeap.kind_of_bits((int(e[2]) >> 2) & 3)   # V69 FORTWEAP: the host's weapon (shell / missile / mg), drawn only
		if fwk != "":
			rd.kind = fwk
			rd["fw"] = fwk
			tur_kind[fwk] = int(tur_kind.get(fwk, 0)) + 1
			rd.cfg = FortWeap.weapon_cfg(c, fwk)
			if fwk == "shell" or fwk == "missile":   # drawn shells fly until they land, missiles until their fuel is out (as on the host)
				rd.left = float(rd.cfg.get("life_s" if fwk == "shell" else "fuel_s", rd.left))
		if fort:
			rd["ft"] = slot
			rd["o"] = o
		nd.rounds.append(rd)
		if (nd.rounds as Array).size() > 160:
			nd.rounds.pop_front()
		if game.get("fx") != null and game.fx != null:
			game.fx.muzzle(Transform3D(nd._look(v.normalized()), o), FortWeap.muzzle_kind(String(rd.kind)))   # V69 FORTWEAP
			var pn = t.get("pitch_n" if fort else "pitch")
			if pn is Node3D and is_instance_valid(pn) and game.fx.has_method("recoil_turret"):
				game.fx.recoil_turret(pn)
		tur_drawn += 1


## ---- Step 6f-5 (RG5-10b): the Orbital Uplink over LAN ------------------------------------------------------------------------------------------
## Host: the dish's state (none / standing hp / wrecked) goes to every joiner on change and every uplink_resend_s (late joiners). Joiner: the
## strike node's net_uplink builds / updates / wrecks its copy. Before 6f-5 the Uplink had no net hooks at all.
var _uplink_key := ""
var _uplink_t := 0.0


func _host_uplink(dt: float) -> void:
	var sn = load("res://fps/v69/strike/strike.gd").node_of(game)
	if sn == null:
		return
	var up: bool = sn.uplink != null and is_instance_valid(sn.uplink)
	var hp: float = float(sn.uplink_hp) if up else 0.0
	var at: Vector3 = (sn.uplink as Node3D).global_position if up else Vector3.ZERO
	var key := "%d|%d|%d|%d" % [1 if up else 0, int(ceil(hp)), int(at.x * 10.0), int(at.z * 10.0)]
	_uplink_t += dt
	if key == _uplink_key and _uplink_t < float(val("uplink_resend_s", 5.0)):
		return
	_uplink_key = key
	_uplink_t = 0.0
	var b := _buf(OP_UPLINK)
	b.put_u8(1 if up else 0)
	b.put_float(hp)
	_put_v3(b, at)
	_to_all(b, true)
	stats["uplink_tx"] = int(stats.get("uplink_tx", 0)) + 1


func _join_uplink(r) -> void:
	var up: bool = r.u8() == 1
	var hp: float = r.f32()
	var at := _get_v3(r)
	if not r.ok or not is_finite(hp) or not at.is_finite():
		return
	stats["uplink_rx"] = int(stats.get("uplink_rx", 0)) + 1
	var sn = load("res://fps/v69/strike/strike.gd").node_of(game)
	if sn != null:
		sn.net_uplink(up, hp, at)
