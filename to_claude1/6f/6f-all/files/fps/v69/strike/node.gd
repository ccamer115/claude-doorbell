extends Node
## V69 STRIKE (strike_v69) live node, one per game ("StrikeV69", made by Strike.attach from demo.gd). Fiction: a video game.
## Designator (key 3): raise / lower, the small scope, the type wheel, the 3 s hold, the amber laser. Host strike manager: credits, team-shared
## cooldowns, the Uplink gate, the queue. Delivery: the missile salvo (real moving missiles with trails) and the orbital lance (streak from the top of
## the sky), each impact = CFX-01 gasoline blast (the shot-down Drawbridge standard) + damage to everything inside, friendly fire ON (rule 21).
## HUD: reticle text, hold ring, scope mask, ground ring for everyone, countdowns, team cooldown chips, DANGER CLOSE. AI: UNSC soldiers inside the ring
## run out of it; each impact is a noise event the soldiers hear. Network: host-authoritative door (request); joiners are not wired yet.

const Strike := preload("res://fps/v69/strike/strike.gd")
const PointsV58 := preload("res://fps/points/points.gd")
const VehDmg := preload("res://fps/v58/vehdmg_v58.gd")
const VehFix := preload("res://fps/v58/vehfix_v58.gd")
const Recovery := preload("res://fps/systems/recovery.gd")
const Terrain := preload("res://sim/v66/desert/terrain.gd")
const CFX := "res://fps/v67/survdrop/cfx01/blast.gd"
const AMBER := Color(1.0, 0.68, 0.18)

signal noise(at: Vector3, kind: String)   ## each impact: the loud event (survival waves / listening posts may listen later)

var game: Node = null
var clock := 0.0                 ## sim seconds while not paused
var raised := false
var kind_i := 0
var scoped := false
var hold: Dictionary = Strike.new_hold()
var in_fire := false
var in_aim := false
var _cmd_frame := -1
var aim_point := Vector3.ZERO
var aim_ok := false
var aim_override = null          ## gauges only: a Vector3 aim point instead of the camera ray (null = the real ray)
var cool_until: Dictionary = {}  ## kind -> clock when ready (team-shared)
var pending: Array = []          ## strikes on their way
var missiles: Array = []         ## {node, a, b, t0, t1, kind, src, wob}
var danger_close := false
var uplink: Node3D = null
var uplink_hp := 0.0
var _surv_hooked := false
var _next_id := 1
var last_msg := ""
var events: Array = []           ## gauges: [clock, what, detail]
var stats := {"raised": 0, "locks": 0, "refused": 0, "resets": 0, "fired": 0, "impacts": 0, "cancels": 0, "noise": 0, "ff_soldiers": 0, "ff_player": 0,
	"foe_soldiers": 0, "veh_hits": 0, "beetle_hits": 0, "uplink_bought": 0, "uplink_lost": 0, "fled": 0, "spent": 0}
var _hud: Control = null
var _laser: MeshInstance3D = null
var _laser_mat: StandardMaterial3D = null


func setup(g: Node) -> void:
	game = g
	process_physics_priority = 10
	var cl := CanvasLayer.new()
	cl.layer = 44
	add_child(cl)
	_hud = Control.new()
	_hud.set_anchors_preset(Control.PRESET_FULL_RECT)
	_hud.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hud.draw.connect(_hud_draw)
	cl.add_child(_hud)
	_laser_mat = _glow_mat(AMBER, 6.0)
	_laser = MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(0.025, 0.025, 1.0)
	_laser.mesh = bm
	_laser.material_override = _laser_mat
	_laser.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_laser.visible = false
	add_child(_laser)


func kind() -> String:
	var o := Strike.order()
	return String(o[kind_i % maxi(o.size(), 1)]) if not o.is_empty() else "missile"


func on_foot() -> bool:
	return game != null and game.get("possession") != null and String(game.possession.mode) == "ON_FOOT"


func say(t: String) -> void:
	last_msg = t
	events.append([clock, "say", t])
	print("STRIKE %.1f %s" % [clock, t])
	if game != null and game.get("possession") != null:
		game.possession.message = t


# ---- input -----------------------------------------------------------------------------------------------------------------------------------------------

func _key_code() -> int:
	var k := String(Strike.val("key", "3"))
	return OS.find_keycode_from_string(k) if k != "" else KEY_3


func _input(event: InputEvent) -> void:
	if game == null or (game.get("paused") == true) or not on_foot():
		return
	var kev := event as InputEventKey
	if kev != null and kev.pressed and not kev.echo:
		var code := kev.physical_keycode if kev.physical_keycode != KEY_NONE else kev.keycode
		if code == _key_code() or kev.keycode == _key_code():
			if not raised:
				raise()
			get_viewport().set_input_as_handled()
			return
		if raised and code in [KEY_1, KEY_2, KEY_X]:
			lower()   # the arms module still takes the key and picks the gun
			return
		if raised and code == KEY_T:
			cycle(1)
			get_viewport().set_input_as_handled()
			return
	if raised:
		var b := event as InputEventMouseButton
		if b != null and b.pressed and b.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]:
			cycle(1 if b.button_index == MOUSE_BUTTON_WHEEL_UP else -1)
			get_viewport().set_input_as_handled()


func raise() -> void:
	raised = true
	hold = Strike.new_hold()
	stats.raised = int(stats.raised) + 1
	events.append([clock, "raise", kind()])
	var r := Strike.type_row(kind())
	say("Designator: %s (%d cr)" % [String(r.get("label", kind())), int(r.get("cost", 0))])


func lower() -> void:
	if not raised:
		return
	raised = false
	scoped = false
	hold = Strike.new_hold()
	_laser.visible = false
	events.append([clock, "lower", ""])


func cycle(step: int) -> void:
	var n := maxi(Strike.order().size(), 1)
	kind_i = (kind_i + step + n) % n
	hold = Strike.new_hold()
	events.append([clock, "cycle", kind()])
	var r := Strike.type_row(kind())
	say("Designator: %s (%d cr)" % [String(r.get("label", kind())), int(r.get("cost", 0))])


## demo.gd (via Strike.gun_cmd), just before rifle.tick: the designator reads fire/aim; the gun gets neither while it is raised.
func take_cmd(cmd: Dictionary) -> Dictionary:
	_cmd_frame = Engine.get_physics_frames()
	in_fire = bool(cmd.get("fire", false))
	in_aim = bool(cmd.get("aim", false))
	if not raised or not on_foot() or Strike.ctl("gunfires"):
		return cmd
	var c := cmd.duplicate()
	c.erase("fire")
	c.erase("aim")
	c.erase("reload")
	return c


# ---- the frame -------------------------------------------------------------------------------------------------------------------------------------------

func _physics_process(dt: float) -> void:
	if game == null or (game.get("paused") == true):
		return
	clock += dt
	if not _surv_hooked:
		_hook_surv()
	if _cmd_frame != Engine.get_physics_frames():
		in_fire = false
		in_aim = false
	if raised and not on_foot():
		lower()
	if raised:
		scoped = in_aim
		_hide_gun()
		_aim()
		var r := Strike.hold_step(hold, dt, in_fire, aim_ok, aim_point, clock)
		if r.begins_with("reset"):
			stats.resets = int(stats.resets) + 1
			events.append([clock, r, ""])
		elif r == "start":
			events.append([clock, "start", str(aim_point)])
		elif r == "lock":
			_on_lock(hold.anchor as Vector3, float(hold.start_clock))
	_autofire()
	_tick_pending()
	_tick_missiles()
	danger_close = false
	var pl = game.get("player")
	if pl != null and on_foot():
		var pp: Vector3 = (pl as Node3D).global_position
		for s in pending:
			if Strike.danger(String(s.kind), s.at, pp):
				danger_close = true


func _process(_dt: float) -> void:
	if game == null:
		return
	if raised and on_foot():
		_hide_gun()
		var eye = game.player.get("eye") if game.get("player") != null else null
		if eye != null and scoped:
			(eye as Camera3D).fov = _fov_for_zoom(float(Strike.val("hip_fov", 75.0)), float(Strike.val("scope_zoom", 6.0)))
		_laser_update(eye)
	elif _laser != null:
		_laser.visible = false
	if _hud != null:
		_hud.queue_redraw()


## The gun is put away while the designator is up (rifle.tick shows it again once lowered). Run after rifle.tick (physics priority 10) and before drawing.
func _hide_gun() -> void:
	if Strike.ctl("gunfires"):
		return
	var rf = game.get("rifle")
	if rf != null and (rf as Node3D).visible:
		(rf as Node3D).visible = false


static func _fov_for_zoom(hip_deg: float, z: float) -> float:
	return rad_to_deg(2.0 * atan(tan(deg_to_rad(hip_deg) * 0.5) / maxf(z, 1.0)))


func _aim() -> void:
	if aim_override != null:
		aim_point = aim_override
		aim_ok = _player_pos().distance_to(aim_point) <= float(Strike.val("range_m", 1500.0))
		return
	aim_ok = false
	var pl = game.get("player")
	if pl == null or pl.get("eye") == null:
		return
	var eye: Camera3D = pl.eye
	var a := eye.global_position
	var dir := -eye.global_basis.z
	var rng := float(Strike.val("range_m", 1500.0))
	var ex: Array[RID] = []
	if pl is CollisionObject3D:
		ex.append((pl as CollisionObject3D).get_rid())
	var hit: Dictionary = Recovery.ray(eye.get_world_3d().direct_space_state, a, a + dir * rng, 1 | 4 | 8 | 32 | VehFix.shot_mask(), ex)
	if not hit.is_empty():
		aim_point = hit.position
		aim_ok = true
		return
	if (game.get("desert_v66") == true):   # no collider hit (far sand): march the desert height field
		var step := 4.0
		var d := step
		while d <= rng:
			var p := a + dir * d
			var gy := float(Terrain.floor_at(p.x, p.z))
			if p.y <= gy:
				aim_point = Vector3(p.x, gy, p.z)
				aim_ok = true
				return
			d += step


func _player_pos() -> Vector3:
	var pl = game.get("player") if game != null else null
	return (pl as Node3D).global_position if pl != null else Vector3.ZERO


func ground(p: Vector3) -> float:
	if (game.get("desert_v66") == true):
		return float(Terrain.floor_at(p.x, p.z))
	var w := (game as Node3D).get_world_3d() if game is Node3D else null
	if w != null:
		var hit: Dictionary = Recovery.ray(w.direct_space_state, p + Vector3.UP * 600.0, p - Vector3.UP * 600.0, 1)
		if not hit.is_empty():
			return float((hit.position as Vector3).y)
	return p.y


# ---- the host's strike manager ---------------------------------------------------------------------------------------------------------------------------

func uplink_up() -> bool:
	return uplink != null and is_instance_valid(uplink) and uplink_hp > 0.0


func cool_left(k: String) -> float:
	return maxf(0.0, float(cool_until.get(k, -1e9)) - clock)


func _on_lock(at: Vector3, hold_started: float) -> void:
	stats.locks = int(stats.locks) + 1
	events.append([clock, "lock", str(at)])
	# a lance can be called off: the designator held on its ring again, the hold begun inside the lance's first cancel_window_s
	for s in pending:
		if String(s.kind) == "lance" and String(s.seat) == PointsV58.seat_now() and hold_started - float(s.t_lock) <= float(Strike.val("cancel_window_s", 3.0)) \
				and Vector2(at.x - s.at.x, at.z - s.at.z).length() <= Strike.ring_radius("lance"):
			cancel(s)
			return
	request(PointsV58.seat_now(), kind(), at)


## The host's door: a seat asks for a strike of `k` on `at`. {ok, reason, id}.
func request(seat: String, k: String, at: Vector3) -> Dictionary:
	var credits: int = PointsV58.ledger.points(seat)
	var dist := _player_pos().distance_to(at) if seat == PointsV58.local_seat else 0.0
	var why := Strike.refusal(k, credits, cool_left(k), uplink_up(), dist)
	if why != "":
		stats.refused = int(stats.refused) + 1
		events.append([clock, "refused", why])
		say("Strike refused: " + why)
		return {"ok": false, "reason": why, "id": -1}
	var r := Strike.type_row(k)
	var cost := int(r.get("cost", 0))
	if credits >= 0 and not Strike.ctl("free"):
		PointsV58.ledger.spend(seat, "strike " + k, cost)
		stats.spent = int(stats.spent) + cost
	if not Strike.ctl("nocool"):
		cool_until[k] = clock + Strike.tnum(k, "cooldown_s", 60.0)
	var g := Vector3(at.x, ground(at), at.z)
	if preload("res://fps/combat/damage.gd").joiner():   # Step 6f-7b (RG5-4): a LAN joiner's strike: the host runs it (SURV STRIKE); this copy draws it only
		load("res://fps/v68/survnet/survnet.gd").strike_req(k, g)
	var id := _schedule(seat, k, g, cost, -1000)
	say("%s inbound, impact in %d s. DANGER CLOSE inside the ring." % [String(r.get("label", k)), int(Strike.tnum(k, "delay_s", 5.0))])
	return {"ok": true, "reason": "", "id": id}


## Step 6f-7b: a strike in the air (rings, salvo, impacts at their times). by = who it hurts for: -1000 this machine's player, -2000 - net id a joiner.
func _schedule(seat: String, k: String, g: Vector3, cost: int, by: int) -> int:
	var id := _next_id
	_next_id += 1
	var pts: Array = []
	for p in Strike.impact_points(k, g, id * 7919 + int(absf(g.x) * 3.0)):
		var q: Vector3 = p
		pts.append(Vector3(q.x, ground(q), q.z))
	var s := {"id": id, "kind": k, "at": g, "seat": seat, "t_lock": clock, "t_land": clock + Strike.tnum(k, "delay_s", 5.0), "pts": pts,
		"launched": [], "done": 0, "streak": null, "ring": _ring(g, Strike.ring_radius(k)), "cost": cost, "by": by}
	pending.append(s)
	stats.fired = int(stats.fired) + 1
	events.append([clock, "fired", "%s %d" % [k, id]])
	_flee(s)
	return id


## Step 6f-7b (RG5-4): the host runs a LAN joiner's strike (SURV STRIKE): his credits and cooldown were his own game's; the host checks the kind,
## its Uplink, and one strike of a kind per joiner per that kind's cooldown. "" = in the air; else why not.
var _net_cool: Dictionary = {}   ## "peer|kind" -> clock when that joiner may call that kind again
func net_strike(peer: int, k: String, at: Vector3, by: int) -> String:
	if Strike.type_row(k).is_empty() or Strike.is_uplink(Strike.type_row(k)):
		return "unknown strike"
	if not at.is_finite():
		return "bad numbers"
	if bool(Strike.type_row(k).get("needs_uplink", false)) and not uplink_up():
		return "no Uplink"
	var key := "%d|%s" % [peer, k]
	if clock < float(_net_cool.get(key, -INF)) - 0.5:
		return "cooldown"
	_net_cool[key] = clock + Strike.tnum(k, "cooldown_s", 60.0)
	_schedule("net%d" % peer, k, Vector3(at.x, ground(at), at.z), 0, by)
	stats.net_strikes = int(stats.get("net_strikes", 0)) + 1
	say("%s inbound (a teammate's call)." % String(Strike.type_row(k).get("label", k)))
	return ""


func cancel(s: Dictionary) -> void:
	var refund := int(float(s.cost) * float(Strike.val("cancel_refund", 0.5)))
	if refund > 0:
		PointsV58.ledger.award(String(s.seat), "strike cancelled", refund)
	_drop(s)
	pending.erase(s)
	stats.cancels = int(stats.cancels) + 1
	events.append([clock, "cancel", str(s.id)])
	say("%s called off (%d cr back)" % [String(Strike.type_row(String(s.kind)).get("label", s.kind)), refund])


func _drop(s: Dictionary) -> void:
	if s.get("ring") != null and is_instance_valid(s.ring):
		(s.ring as Node).queue_free()
	if s.get("streak") != null and is_instance_valid(s.streak):
		(s.streak as Node).queue_free()


## Marines and squad AI (the UNSC side) inside the ring run out of it during the countdown.
func _flee(s: Dictionary) -> void:
	var d = game.get("soldiers")
	if d == null:
		return
	var R := Strike.ring_radius(String(s.kind)) + float(Strike.val("flee_pad_m", 15.0))
	var c: Vector3 = s.at
	for sd in d.soldiers:
		if not is_instance_valid(sd) or not sd.alive or String(sd.team) != "unsc" or sd.get("brain") == null:
			continue
		var p: Vector3 = (sd as Node3D).global_position
		var flat := Vector3(p.x - c.x, 0.0, p.z - c.z)
		if flat.length() > R:
			continue
		flat = flat.normalized() if flat.length() > 0.1 else Vector3(cos(float(sd.id)), 0.0, sin(float(sd.id)))
		sd.brain.order_regroup(c + flat * R, float(Strike.val("flee_hold_s", 14.0)))
		stats.fled = int(stats.fled) + 1


func _tick_pending() -> void:
	for i in range(pending.size() - 1, -1, -1):
		var s: Dictionary = pending[i]
		var k := String(s.kind)
		if k == "lance":
			var st := Strike.tnum(k, "streak_s", 0.9)
			if s.streak == null and clock >= float(s.t_land) - st:
				s.streak = _streak(s.at)
			if s.streak != null and is_instance_valid(s.streak):
				var f := clampf(1.0 - (float(s.t_land) - clock) / maxf(st, 0.01), 0.0, 1.0)
				(s.streak as Node3D).global_position = (s.at as Vector3) + Vector3.UP * (Strike.tnum(k, "streak_from_m", 1600.0) * (1.0 - f) + 30.0)
			if clock >= float(s.t_land):
				_impact(k, s.at, s)
				_drop(s)
				pending.remove_at(i)
			continue
		var pts: Array = s.pts
		var stag := Strike.tnum(k, "stagger_s", 0.35)
		var fl := Strike.tnum(k, "flight_s", 2.6)
		for j in pts.size():
			var t_imp := float(s.t_land) + stag * float(j)
			if not (s.launched as Array).has(j) and clock >= t_imp - fl:
				(s.launched as Array).append(j)
				_launch(k, s, pts[j], t_imp, j)
		if int(s.done) >= pts.size():
			_drop(s)
			pending.remove_at(i)


## PC perf rows only, env REACH_STRIKE_AUTOFIRE="20:missile,40:lance" (never set in play): at each run second a strike of that kind lands on the
## middle of the living Amalgam soldiers (else 200 m ahead of the player); a lance row makes the Uplink first. Credits are given so the row never stalls.
var _auto = null
func _autofire() -> void:
	if _auto == null:
		_auto = []
		for part in OS.get_environment("REACH_STRIKE_AUTOFIRE").split(",", false):
			var kv := part.split(":")
			if kv.size() == 2:
				_auto.append([float(kv[0]), String(kv[1]).strip_edges()])
	if (_auto as Array).is_empty() or clock < float(_auto[0][0]):
		return
	var k := String(_auto[0][1])
	_auto.pop_front()
	if bool(Strike.type_row(k).get("needs_uplink", false)) and not uplink_up():
		make_uplink()
	var at := Vector3.ZERO
	var n := 0
	var d = game.get("soldiers")
	if d != null:
		for sd in d.soldiers:
			if is_instance_valid(sd) and sd.alive and String(sd.team) != "unsc":
				at += (sd as Node3D).global_position
				n += 1
	if n > 0:
		at /= float(n)
	else:
		var pl: Node3D = game.player
		at = pl.global_position - pl.global_basis.z * 200.0
	PointsV58.ledger.award("gauge", "strike autofire (gauge)", 5000)
	cool_until.erase(k)
	var r := request("gauge", k, at)   # a seat of its own: no range check, the player's credits untouched
	print("STRIKE AUTOFIRE %.1f %s at %s (%d Amalgam averaged): %s" % [clock, k, str(at.round()), n, str(r)])


# ---- delivery --------------------------------------------------------------------------------------------------------------------------------------------

func _launch(k: String, s: Dictionary, target: Vector3, t_imp: float, j: int) -> void:
	var c: Vector3 = target
	var home := Vector3.ZERO   # the firebase: the salvo comes in over friendly lines
	var back := Vector3(home.x - c.x, 0.0, home.z - c.z)
	back = back.normalized() if back.length() > 1.0 else Vector3.BACK
	var side := back.cross(Vector3.UP)
	var a := c + back * Strike.tnum(k, "launch_out_m", 700.0) + side * (float(j) - 2.5) * 18.0 + Vector3.UP * Strike.tnum(k, "launch_up_m", 320.0)
	var n := Node3D.new()
	var body := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 0.12
	cm.bottom_radius = 0.16
	cm.height = 2.2
	body.mesh = cm
	body.rotation.x = -PI * 0.5   # the cylinder lies along -Z: nose forward
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.55, 0.53, 0.48)
	body.material_override = mat
	n.add_child(body)
	var glow := MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = 0.28
	sm.height = 0.5
	glow.mesh = sm
	glow.position = Vector3(0, 0, 1.2)
	glow.material_override = _glow_mat(Color(1.0, 0.72, 0.35), 10.0)
	n.add_child(glow)
	(game as Node).add_child(n)
	n.global_position = a
	var fl := Strike.tnum(k, "flight_s", 2.6)
	missiles.append({"node": n, "a": a, "b": target, "t0": t_imp - fl, "t1": t_imp, "kind": k, "s": s, "wob": float(j) * 1.7 + float(s.id), "puff": 0.0})


func _tick_missiles() -> void:
	for i in range(missiles.size() - 1, -1, -1):
		var m: Dictionary = missiles[i]
		var n: Node3D = m.node
		var f := clampf((clock - float(m.t0)) / maxf(float(m.t1) - float(m.t0), 0.01), 0.0, 1.0)
		var a: Vector3 = m.a
		var b: Vector3 = m.b
		var arc := Vector3.UP * sin(f * PI) * 40.0 * (1.0 - f)   # a shallow dive, not a ruler line
		var wob := Strike.tnum(String(m.kind), "speed_wobble", 0.04) * a.distance_to(b) * (1.0 - f)
		var lat := Vector3(sin(float(m.wob) + f * 9.0), 0.0, cos(float(m.wob) * 1.3 + f * 7.0)) * wob * 0.15
		var p := a.lerp(b, f) + arc + lat
		if is_instance_valid(n):
			var prev := n.global_position
			if p.distance_to(prev) > 0.01:
				n.look_at_from_position(p, p + (p - prev), Vector3.UP if absf((p - prev).normalized().y) < 0.98 else Vector3.RIGHT)
			m.puff = float(m.puff) + get_physics_process_delta_time()
			if game.get("fx") != null and float(m.puff) >= 0.05:
				m.puff = 0.0
				game.fx.stamp("smoke", p, 1.6, 1.8, Color(0.75, 0.73, 0.70, 0.5), Vector3.UP * 0.6, 2.2, float(m.wob))
		if f >= 1.0:
			if is_instance_valid(n):
				n.queue_free()
			missiles.remove_at(i)
			_impact(String(m.kind), b, m.s)
			m.s.done = int(m.s.done) + 1


func _streak(at: Vector3) -> Node3D:
	var n := Node3D.new()
	var mi := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 1.6
	cm.bottom_radius = 0.7
	cm.height = 90.0
	mi.mesh = cm
	mi.position = Vector3(0, 45.0, 0)
	mi.material_override = _glow_mat(Color(0.85, 0.92, 1.0), 25.0)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	n.add_child(mi)
	var l := OmniLight3D.new()
	l.light_color = Color(0.85, 0.92, 1.0)
	l.omni_range = 220.0
	l.light_energy = 12.0
	n.add_child(l)
	(game as Node).add_child(n)
	n.global_position = at + Vector3.UP * 1600.0
	return n


func _impact(k: String, at: Vector3, s: Dictionary) -> void:
	stats.impacts = int(stats.impacts) + 1
	events.append([clock, "impact", "%s %s" % [k, str(at)]])
	_visual(k, at, int(s.get("id", 1)) * 31 + int(stats.impacts))
	var src := {"team": "unsc", "id": int(s.get("by", -1000)), "label": String(Strike.type_row(k).get("label", k)), "seat": String(s.get("seat", ""))}   # Step 6f-7b: a joiner's strike is credited to him
	_hurt(k, at, src)
	_noise(k, at)


func _visual(k: String, at: Vector3, seed_i: int) -> void:
	if DisplayServer.get_name() == "headless" and OS.get_environment("REACH_STRIKE_FX") != "on":
		return
	var b = load(CFX).spawn(game, at, String(Strike.type_row(k).get("fx", "vehicle")), seed_i % 100000 + 1, Vector3.UP)
	if b == null:
		VehDmg._visual(game, null, at, Strike.tnum(k, "radius_m", 12.0))
	if game.get("fx") != null and k == "lance":
		var n := int(Strike.tnum(k, "dust_puffs", 22.0))
		for i in n:
			var a := float(i) * 2.399963
			var out := Vector3(cos(a), 0.0, sin(a))
			game.fx.stamp("smoke", at + out * (6.0 + 1.5 * float(i % 5)) + Vector3.UP * (4.0 + 6.0 * float(i % 7)), 18.0 + float(i % 4) * 4.0, 7.0 + 0.1 * float(i),
				Color(0.62, 0.52, 0.40, 0.6), out * 9.0 + Vector3.UP * (10.0 + 2.0 * float(i % 6)), 2.6, a)
		game.fx.flash_light(at + Vector3.UP * 4.0, Color(0.9, 0.95, 1.0), 320.0, 18.0, 0.5)


## Everything inside the burst takes it: soldiers of both sides, the player on foot, vehicles and craft, the Uplink. Friendly fire ON (rule 21).
func _hurt(k: String, at: Vector3, src: Dictionary) -> void:
	if preload("res://fps/combat/damage.gd").joiner():
		return   # Step 6f-7b (RG5-4): on a LAN joiner a strike only draws: the host's own run of it hurts (his body too, Damage.splash)
	var R := Strike.tnum(k, "radius_m", 12.0)
	var spare_unsc := Strike.ctl("noff")
	var m = VehDmg.mgr(game)
	var thr := Strike.tnum(k, "throw_mps", 9.0)
	var thu := Strike.tnum(k, "throw_up_mps", 5.0)
	var d = game.get("soldiers")
	if d != null:
		for sd in d.soldiers:
			if not is_instance_valid(sd):
				continue
			if spare_unsc and String(sd.team) == "unsc":
				continue
			var cp: Vector3 = sd.chest_pos() if sd.alive else (sd as Node3D).global_position + Vector3(0, 0.5, 0)
			var dd := cp.distance_to(at)
			if dd > R:
				continue
			if load("res://fps/v58/crew_v58.gd").riding(sd):
				continue   # a rider's vehicle takes the burst
			var fall := 1.0 - dd / R
			if sd.alive:
				sd.take_damage(Strike.damage_at(k, dd), "torso", at, int(src.id), "strike_" + k)
				if String(sd.team) == "unsc":
					stats.ff_soldiers = int(stats.ff_soldiers) + 1
				else:
					stats.foe_soldiers = int(stats.foe_soldiers) + 1
			if m != null and m.has_method("_throw") and (sd as Node3D).is_inside_tree():
				var flat := Vector3(cp.x - at.x, 0.0, cp.z - at.z)
				flat = flat.normalized() if flat.length() > 0.05 else Vector3(cos(float(sd.id)), 0.0, sin(float(sd.id)))
				m._throw(sd, flat * (thr * fall + 2.0) + Vector3.UP * (thu * fall + 1.5))
	var pl = game.get("player")
	if not spare_unsc and pl != null and on_foot() and game.get("vitals") != null and float(game.vitals.health) > 0.0:
		var pc: Vector3 = (pl as Node3D).global_position + Vector3(0, 1.0, 0)
		var dp := pc.distance_to(at)
		if dp <= R:
			var fallp := 1.0 - dp / R
			if m != null and m.has_method("_throw"):
				var fp := Vector3(pc.x - at.x, 0.0, pc.z - at.z)
				fp = fp.normalized() if fp.length() > 0.05 else Vector3.BACK
				m._throw(pl as Node3D, fp * (thr * fallp + 1.0) + Vector3.UP * (thu * fallp + 1.0), true)
			preload("res://fps/combat/damage.gd").player_hit(game, Strike.damage_at(k, dp), "Own %s" % String(src.label).to_lower(), "foot", "blast")   # Step 6f-2
			stats.ff_player = int(stats.ff_player) + 1
	preload("res://fps/combat/damage.gd").splash(game, at, R, func(dj: float, _c: Vector3) -> float: return Strike.damage_at(k, dj), int(src.id), "unsc" if spare_unsc else "", false)   # Step 6f-6 (RG5-6): LAN joiners' bodies too
	if not Strike.ctl("immune"):
		_hurt_vehicles(k, at, src)
	if uplink_up():
		var du := uplink.global_position.distance_to(at)
		if du <= R + 3.0:
			uplink_damage(Strike.damage_at(k, maxf(0.0, du - 3.0)), String(src.label))


func _hurt_vehicles(k: String, at: Vector3, src: Dictionary) -> void:
	var R := Strike.tnum(k, "radius_m", 12.0)
	var cap_frac := Strike.tnum(k, "beetle_max_frac", 1.0)
	for v in VehDmg.all_vehicles(game):
		if not is_instance_valid(v) or bool(VehDmg.st(v).wreck):
			continue
		var dv := maxf(0.0, VehDmg._centre(v).distance_to(at) - VehDmg._half(v))
		if dv > R:
			continue
		var dmg := Strike.damage_at(k, dv)
		if is_beetle(v):
			dmg = minf(dmg, float(VehDmg.st(v).max) * cap_frac / maxf(float(VehDmg.row(v).get("blast", 1.0)), 0.05))
			stats.beetle_hits = int(stats.beetle_hits) + 1
		VehDmg.damage(game, v, dmg, "blast", src)
		stats.veh_hits = int(stats.veh_hits) + 1
	var AirDmg = load("res://fps/v66/crash/airdmg.gd")
	if AirDmg.on() and game.get("aircraft") != null:
		for c in game.aircraft:
			if c == null or not is_instance_valid(c) or not AirDmg.is_craft(c) or AirDmg.down(c) or not (c as Node3D).visible:
				continue
			var dc := maxf(0.0, VehDmg._centre(c).distance_to(at) - VehDmg._half(c))
			if dc <= R:
				AirDmg.damage(game, c, Strike.damage_at(k, dc), "blast", src, "", (c as Node3D).global_transform.affine_inverse() * at)
				stats.veh_hits = int(stats.veh_hits) + 1


static func is_beetle(v) -> bool:
	var id := String(v.get("actor_id")) if v.get("actor_id") != null else ""
	return id == "scarab" or v.has_meta("beetle_v67") or String(v.name).to_lower().contains("beetle")


## The soldiers hear it: shot events (the list the brains read) at the impact and on rings around it; the noise signal for later listeners.
func _noise(k: String, at: Vector3) -> void:
	if Strike.ctl("nonoise"):
		return
	stats.noise = int(stats.noise) + 1
	noise.emit(at, k)
	var d = game.get("soldiers")
	if d == null or d.get("shot_events") == null:
		return
	var rings: Array = Strike.val("noise_rings", [0.0, 30.0, 60.0]) as Array
	var np := maxi(1, int(Strike.val("noise_points", 6)))
	if k != "lance":
		rings = rings.slice(0, 2)
	for r in rings:
		var rr := float(r)
		var n := 1 if rr <= 0.0 else np
		for i in n:
			var a := float(i) * TAU / float(n) + rr * 0.1
			d.shot_events.append([d.clock, at + Vector3(cos(a) * rr, 1.0, sin(a) * rr), "unsc", -1000])
	while d.shot_events.size() > 80:
		d.shot_events.pop_front()


# ---- the Orbital Uplink ----------------------------------------------------------------------------------------------------------------------------------

func buy_uplink(req: Node, seat: String, row: Dictionary) -> Dictionary:
	var id := String(row.get("id", "orbital_uplink"))
	if uplink_up():
		return req._no(seat, id, "The Orbital Uplink already stands")
	var price := int(row.get("price", 0))
	var Cfg = load("res://fps/v58/req/cfg.gd")
	if not Cfg.unlimited() and PointsV58.ledger.points(seat) < price:
		return req._no(seat, id, "Not enough points (%s costs %d, you have %d)" % [String(row.get("name", id)), price, PointsV58.ledger.points(seat)])
	make_uplink()
	if not Cfg.unlimited():
		PointsV58.ledger.spend(seat, "requisition " + id, price)
	stats.uplink_bought = int(stats.uplink_bought) + 1
	say("Orbital Uplink online: the lance is available")
	if req.get("requests") != null:
		req.requests.append({"seat": seat, "item": id, "ok": true, "reason": "", "pad": "uplink", "ms": Time.get_ticks_msec()})
	return {"ok": true, "reason": "", "vehicle": null, "pad": "uplink"}


func make_uplink(at := Vector3.INF) -> void:   # Step 6f-5: + at (a LAN joiner builds the host's dish where the host says)
	if uplink != null and is_instance_valid(uplink):
		uplink.queue_free()
	var u := Strike.uplink_row()
	var xz: Array = u.get("xz", [-38.0, 34.0]) as Array
	var p := Vector3(float(xz[0]), 0.0, float(xz[1]))
	p.y = ground(p)
	if at.is_finite():
		p = at
	uplink = load("res://fps/v69/strike/uplink_factory.gd").build_dish()
	uplink.name = "StrikeUplinkV69"
	(game as Node).add_child(uplink)
	uplink.global_position = p
	uplink.add_to_group("strike_uplink_v69")
	uplink_hp = float(u.get("hp", 1500.0))
	events.append([clock, "uplink", str(p)])


## Step 6f-5: the old callers' door: the hit goes through the one damage call (a LAN joiner's copy takes none: the host's word comes on SURV UPLINK).
func uplink_damage(dmg: float, why: String) -> void:
	preload("res://fps/combat/damage.gd").apply(game, self, dmg, "blast", {"label": why}, {"pool": "uplink"})


## Step 6f-5: the Uplink adapter of Damage.apply (only fps/combat/damage.gd calls it). The old uplink_damage body, unchanged.
func _apply_uplink_6f(dmg: float, why: String) -> void:
	if not uplink_up() or dmg <= 0.0:
		return
	uplink_hp -= dmg
	events.append([clock, "uplink_hit", "%.0f %s" % [dmg, why]])
	if uplink_hp <= 0.0:
		uplink_hp = 0.0
		stats.uplink_lost = int(stats.uplink_lost) + 1
		say("Orbital Uplink destroyed: the lance is offline")
		if DisplayServer.get_name() != "headless":
			load(CFX).spawn(game, uplink.global_position + Vector3.UP * 2.0, "vehicle", 77, Vector3.UP)
		load("res://fps/v69/strike/uplink_factory.gd").wreck(uplink)   # the wreck stays


## Step 6f-5 (RG5-10b): a LAN joiner's copy of the host's Uplink (SURV UPLINK): built where the host's stands, its hit points the host's, wrecked
## when the host's is (no damage of its own: Damage.apply drops the joiner's).
func net_uplink(up: bool, hp: float, at: Vector3) -> void:
	if not up:
		if uplink != null and is_instance_valid(uplink):
			uplink.queue_free()
		uplink = null
		uplink_hp = 0.0
		return
	if uplink == null or not is_instance_valid(uplink) or uplink.global_position.distance_to(at) > 0.5:
		make_uplink(at)
	var was := uplink_hp
	uplink_hp = maxf(0.0, hp)
	if was > 0.0 and uplink_hp <= 0.0:
		stats.uplink_lost = int(stats.uplink_lost) + 1
		say("Orbital Uplink destroyed: the lance is offline")
		load("res://fps/v69/strike/uplink_factory.gd").wreck(uplink)


## Amalgam bombs (survival) hurt the Uplink too.
func _hook_surv() -> void:
	_surv_hooked = true
	if not ResourceLoader.exists("res://fps/v67/survival/surv.gd"):
		return
	var sv = load("res://fps/v67/survival/surv.gd").get_for(game)
	if sv != null and sv.has_signal("blast"):
		sv.blast.connect(func(at: Vector3, radius: float, damage: float, label: String):
			if uplink_up():
				var du := uplink.global_position.distance_to(at)
				if du <= radius + 3.0:
					uplink_damage(damage * (1.0 - clampf((du - 3.0) / maxf(radius, 0.01), 0.0, 1.0)), label))


# ---- look: laser, ground ring, HUD -----------------------------------------------------------------------------------------------------------------------

static func _glow_mat(c: Color, e: float) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_color = c
	m.emission_enabled = true
	m.emission = c
	m.emission_energy_multiplier = e
	return m


func _laser_update(eye) -> void:
	if _laser == null or eye == null or not bool(hold.on) or not aim_ok:
		if _laser != null:
			_laser.visible = false
		return
	var cam := eye as Camera3D
	var a := cam.global_position + cam.global_basis.x * 0.22 - cam.global_basis.y * 0.18 - cam.global_basis.z * 0.4
	var b := aim_point
	var L := a.distance_to(b)
	if L < 0.5:
		_laser.visible = false
		return
	_laser.visible = true
	var up := Vector3.UP if absf((b - a).normalized().y) < 0.98 else Vector3.RIGHT
	_laser.global_transform = Transform3D(Basis.looking_at(b - a, up).scaled(Vector3(1, 1, L)), a.lerp(b, 0.5))
	_laser_mat.albedo_color.a = 0.6 + 0.4 * float(hold.t) / maxf(float(Strike.val("hold_s", 3.0)), 0.01)


## The ground ring everyone sees: a dashed amber ribbon that follows the sand.
func _ring(c: Vector3, R: float) -> Node3D:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var n := 96
	var w := 0.9
	for i in n:
		if i % 3 == 2:
			continue   # dashes
		var a0 := TAU * float(i) / float(n)
		var a1 := TAU * float(i + 1) / float(n)
		var q: Array = []
		for a in [a0, a1]:
			var dirv := Vector3(cos(a), 0.0, sin(a))
			for rr in [R - w * 0.5, R + w * 0.5]:
				var p: Vector3 = c + dirv * rr
				p.y = ground(p) + 0.35 - c.y
				q.append(Vector3(p.x - c.x, p.y, p.z - c.z))
		st.add_vertex(q[0]); st.add_vertex(q[1]); st.add_vertex(q[2])
		st.add_vertex(q[2]); st.add_vertex(q[1]); st.add_vertex(q[3])
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	var mat := _glow_mat(AMBER, 3.0)
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	(game as Node).add_child(mi)
	mi.global_position = c
	return mi


## What the HUD shows now (gauges read it): reticle line, countdowns, chips, danger.
func hud_lines() -> Dictionary:
	var k := kind()
	var r := Strike.type_row(k)
	var sub := ""
	if bool(r.get("needs_uplink", false)) and not uplink_up():
		sub = "OFFLINE: no Orbital Uplink"
	elif cool_left(k) > 0.0:
		sub = "COOLING %d s" % int(ceil(cool_left(k)))
	else:
		sub = "%d cr · READY" % int(r.get("cost", 0))
	var counts: Array = []
	for s in pending:
		counts.append("%s  IMPACT %.1f s" % [String(Strike.type_row(String(s.kind)).get("label", s.kind)), maxf(0.0, float(s.t_land) - clock)])
	var chips: Array = []
	for kk in Strike.order():
		var rr := Strike.type_row(String(kk))
		var t := "READY"
		if bool(rr.get("needs_uplink", false)) and not uplink_up():
			t = "OFFLINE"
		elif cool_left(String(kk)) > 0.0:
			var c := int(ceil(cool_left(String(kk))))
			t = "%d:%02d" % [c / 60, c % 60]
		chips.append("%s %s" % [String(rr.get("label", kk)).split(" ")[0], t])
	return {"reticle": ("%s  %s" % [String(r.get("label", k)), sub]) if raised else "", "countdowns": counts, "chips": chips, "danger": danger_close,
		"hold": float(hold.t) / maxf(float(Strike.val("hold_s", 3.0)), 0.01) if bool(hold.on) else 0.0}


func _hud_draw() -> void:
	if _hud == null or game == null:
		return
	var h := hud_lines()
	var font := ThemeDB.fallback_font
	var sz := _hud.size
	var c := sz * 0.5
	if raised and on_foot():
		if scoped:
			var rad := minf(sz.x, sz.y) * 0.42
			_hud.draw_rect(Rect2(Vector2.ZERO, Vector2(c.x - rad, sz.y)), Color(0, 0, 0, 0.92))
			_hud.draw_rect(Rect2(Vector2(c.x + rad, 0), Vector2(sz.x - c.x - rad, sz.y)), Color(0, 0, 0, 0.92))
			_hud.draw_arc(c, rad, 0.0, TAU, 96, Color(0, 0, 0, 0.92), 40.0)
			_hud.draw_line(c - Vector2(rad, 0), c - Vector2(18, 0), Color(AMBER, 0.6), 1.5)
			_hud.draw_line(c + Vector2(18, 0), c + Vector2(rad, 0), Color(AMBER, 0.6), 1.5)
			_hud.draw_line(c + Vector2(0, 18), c + Vector2(0, rad), Color(AMBER, 0.6), 1.5)
		for q in 4:
			var a := float(q) * PI * 0.5 + PI * 0.25
			var d := Vector2(cos(a), sin(a))
			_hud.draw_line(c + d * 10.0, c + d * 22.0, AMBER, 2.0)
		if float(h.hold) > 0.0:
			_hud.draw_arc(c, 34.0, -PI * 0.5, -PI * 0.5 + TAU * float(h.hold), 64, AMBER, 4.0)
		_hud.draw_string(font, c + Vector2(-220, 64), String(h.reticle), HORIZONTAL_ALIGNMENT_CENTER, 440, 18, AMBER)
	var y := 120.0
	for line in h.countdowns:
		_hud.draw_string(font, Vector2(c.x - 260, y), String(line), HORIZONTAL_ALIGNMENT_CENTER, 520, 22, AMBER)
		y += 28.0
	if bool(h.danger):
		_hud.draw_string(font, Vector2(c.x - 300, c.y - 120), "DANGER CLOSE", HORIZONTAL_ALIGNMENT_CENTER, 600, 44, Color(1.0, 0.25, 0.2))
	if raised or not pending.is_empty() or _any_cool():
		var x := sz.x - 260.0
		var yy := sz.y - 190.0
		for chip in h.chips:
			_hud.draw_string(font, Vector2(x, yy), String(chip), HORIZONTAL_ALIGNMENT_LEFT, 240, 16, Color(AMBER, 0.9))
			yy += 20.0


func _any_cool() -> bool:
	for kk in Strike.order():
		if cool_left(String(kk)) > 0.0:
			return true
	return false
