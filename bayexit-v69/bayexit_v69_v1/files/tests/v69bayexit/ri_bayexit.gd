## V69 BAYEXIT gauge (bayexit_v69). Real V68 desert, survival + fly-in (flyin_v69) on, real keys. Fiction: a video game.
## Rows:
##   full    SETUP (the one placed step): the fly-in Drawbridge set down on its pad in flight_state "flight", as a real landing leaves it (stop() parks only on
##           4 gear rays; the pad reads 3). Then a real 1.3 s E. Wants: (A) on foot standing in the bay on the walk floor; (B) the squad made at the hand-over
##           stands in the bay; (C) within 15 s all four are down the ramp, on the ground behind the toe, aboard no more; (D) the player walks out with a real S
##           (7 s) to the ground behind the toe; (E) the four seated in the troop seats, the player in the pilot seat, a real E: each Marine is set down in the
##           bay and all four walk out behind the toe within 15 s.
##   parked  as full (A to C) with the craft set "parked" (the old gauge's setup).
## Reds (must FAIL): --control=off (switch off = V68's exit), noplayer, nospawn, nocrew, nowalk (REACH_BAYEXIT_CONTROL).
extends SceneTree

const RI := preload("res://tools/realinput/ri.gd")
const UNPAUSE := "res://tests/v66common/unpause_v66.gd"
const BX := preload("res://fps/v69/bayexit/bayexit.gd")
const WI := preload("res://fps/v66/bfflight/walkin.gd")
const SQ := preload("res://fps/v58/squad_v58.gd")

var row := "full"
var control := ""
var game = null
var fly = null
var craft = null
var n = null
var b: Dictionary = {}
var done := false
var fails: PackedStringArray = []
var notes: PackedStringArray = []
var _where := "boot"


func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		var s := String(a)
		if s.begins_with("--row="): row = s.substr(6).to_lower()
		elif s.begins_with("--control="): control = s.substr(10).to_lower()
	OS.set_environment("REACH_FLYIN_V69", "on")
	OS.set_environment("REACH_BAYEXIT_V69", "off" if control == "off" else "on")
	if control != "" and control != "off":
		OS.set_environment("REACH_BAYEXIT_CONTROL", control)
	root.size = Vector2i(1280, 720)
	game = (load("res://fps/scenes/main.tscn") as PackedScene).instantiate()
	if game.get("force_qa") != null:
		game.set("force_qa", true)
	root.add_child(game)
	create_timer(900.0).timeout.connect(func(): _finish("watchdog at '%s'" % _where))
	_run.call_deferred()


func _finish(extra := "") -> void:
	if done:
		return
	done = true
	RI.release_all([KEY_W, KEY_S, KEY_E])
	if extra != "":
		fails.append(extra)
	var verdict := "PASS" if fails.is_empty() else "FAIL"
	print("RI-BAYEXIT-%s: %s %s%s%s" % [row.to_upper(), verdict, " | ".join(notes), ("" if fails.is_empty() else " || FAILS: " + "; ".join(fails)), (" control=" + control) if control != "" else ""])
	print("RI-BAYEXIT stats: %s" % str(BX.stats))
	quit(0 if verdict == "PASS" else 1)


func _l(p: Vector3) -> Vector3:
	return (craft as Node3D).to_local(p)


func _fmt(p: Vector3) -> String:
	var l := _l(p)
	return "(%.1f, %.2f, %.1f)" % [l.x, l.y, l.z]


## standing on the bay's walk floor
func _in_bay(p: Vector3) -> bool:
	var l := _l(p)
	return n.inside(p) and absf(l.y - float(b.floor_y)) < 0.35 and l.z < float(b.z1) + 0.2


## on the ground behind the ramp's toe (off the craft)
func _out_back(p: Vector3) -> bool:
	var l := _l(p)
	return l.z > float(b.toe_z) + 0.8 and l.y < float(b.ground_y) + 0.6 and not n.inside(p)


func _members() -> Array:
	var sq = SQ.of(game)
	return sq.live() if sq != null else []


func _run() -> void:
	_where = "load"
	await RI.frames(self, 60)
	var w := 0
	while w < 3600 and (not game.has_meta("dropin_v67_state") or String(game.get_meta("dropin_v67_state")) == "wait"):
		if bool(game.get("paused")):
			load(UNPAUSE).unpause(game)
		await physics_frame
		w += 1
	await RI.frames(self, 30)
	fly = root.get_node_or_null("DropInV67")
	if fly == null or fly.get("craft") == null:
		_finish("no fly-in craft")
		return
	craft = fly.craft
	n = WI.node_of(craft)
	if n == null:
		_finish("no walk-in bay on the Drawbridge")
		return
	b = n.bay
	await RI.seconds(self, 2.0)
	_where = "touchdown"
	craft.global_transform = fly.home
	craft.velocity = Vector3.ZERO
	craft.plane_speed = 0.0
	craft.throttle = 0.0
	var dm = craft.get("dropmode_v65")
	if dm != null:
		dm.set_mode(craft, "hover", "gauge setup")
	craft.flight_state = "parked" if row == "parked" else "flight"
	craft.reset_physics_interpolation()
	await RI.seconds(self, 3.0)
	notes.append("before E: state %s supports %d" % [String(craft.flight_state), int(craft.support_count())])
	# (A) the player
	_where = "exit"
	await RI.hold(self, KEY_E, 80)
	await RI.frames(self, 20)
	var pl: Vector3 = game.player.global_position
	var on_foot := String(game.possession.mode) == "ON_FOOT"
	notes.append("A player %s on foot %s" % [_fmt(pl), str(on_foot)])
	if not on_foot: fails.append("A not on foot ('%s')" % String(game.possession.message))
	elif not _in_bay(pl): fails.append("A player not standing in the bay %s" % _fmt(pl))
	# (B) the squad made at the hand-over
	await RI.frames(self, 20)
	var ms: Array = _members()
	var inb := 0
	for s in ms:
		if _in_bay((s as Node3D).global_position) or BX.walking(s): inb += 1
	notes.append("B squad %d, %d in the bay" % [ms.size(), inb])
	if ms.size() < 4: fails.append("B squad %d" % ms.size())
	elif inb < ms.size(): fails.append("B %d of %d in the bay at spawn" % [inb, ms.size()])
	# (C) they walk out the back
	_where = "walk out"
	var out_t := await _all_out(ms, 15.0)
	notes.append("C out in %.1f s" % out_t if out_t >= 0.0 else "C not out: " + _where_all(ms))
	if out_t < 0.0: fails.append("C squad not all down the ramp in 15 s: " + _where_all(ms))
	notes.append("ramp down %s" % str(n.ramp_down))
	if row == "parked" or not fails.is_empty():
		_finish()
		return
	# (D) the player walks out with a real S (he faces the nose; aft is behind him)
	_where = "player walk"
	# the gauge runs the game in QA mode, where the on-foot body reads game.test_command, not the keyboard: "move" back (aft) for 7 s, as S would
	var qa: bool = bool(game.get("qa_mode"))
	if qa:
		game.test_command = {"move": Vector2(0.0, 1.0)}
	else:
		RI.key(KEY_S, true)
	await RI.seconds(self, 7.0)
	if qa:
		game.test_command = {}
	else:
		RI.key(KEY_S, false)
	await RI.frames(self, 30)
	pl = game.player.global_position
	notes.append("D player %s" % _fmt(pl))
	if not _out_back(pl): fails.append("D player did not walk out the back %s" % _fmt(pl))
	# (E) Marines in the troop seats, the player in the pilot seat, a real E
	_where = "crew"
	await _seat_all(ms)
	var riding := 0
	for s in ms:
		if load("res://fps/v58/crew_v58.gd").riding(s): riding += 1
	notes.append("E seated %d, pilot %s" % [riding, str(game.possession.seat == craft)])
	if riding < 4 or game.possession.seat != craft:
		fails.append("E setup: seated %d, pilot %s" % [riding, str(game.possession.seat == craft)])
		_finish()
		return
	var cb0 := int(BX.stats.crew_bay)
	await RI.hold(self, KEY_E, 80)
	var out2 := await _all_out(ms, 18.0)
	notes.append("E set down in the bay %d, out in %.1f s" % [int(BX.stats.crew_bay) - cb0, out2])
	if int(BX.stats.crew_bay) - cb0 < 4: fails.append("E %d of 4 set down in the bay" % (int(BX.stats.crew_bay) - cb0))
	if out2 < 0.0: fails.append("E crew not all out the back: " + _where_all(ms))
	_finish()


func _where_all(ms: Array) -> String:
	var parts: PackedStringArray = []
	for v in last_out.values():
		parts.append("ended %s%s" % [String(v[1]), "" if bool(v[0]) else " NOT OUT"])
	for s in ms:
		parts.append("%s%s" % [_fmt((s as Node3D).global_position), " walking" if BX.walking(s) else ""])
	return ", ".join(parts)


## seconds until every member has finished his walk standing on the ground behind the toe (read on the tick his walk ends: after that his brain
## has him again, and the squad's follow takes him back toward the player); -1 = not within cap_s or one ended somewhere else
var last_out: Dictionary = {}
func _all_out(ms: Array, cap_s: float) -> float:
	var t := 0.0
	var seen: Dictionary = {}
	last_out = {}
	while t < cap_s:
		await physics_frame
		t += 1.0 / 60.0
		for s in ms:
			if not is_instance_valid(s):
				continue
			var k: int = (s as Object).get_instance_id()
			var busy: bool = BX.walking(s) or load("res://fps/v58/crew_v58.gd").riding(s)
			if busy:
				seen[k] = true
			elif seen.has(k) and not last_out.has(k):
				last_out[k] = [_out_back((s as Node3D).global_position), _fmt((s as Node3D).global_position)]
		if last_out.size() == ms.size():
			for v in last_out.values():
				if not bool(v[0]):
					return -1.0
			return t
	return -1.0


## SETUP: the four into the D77's troop seats (the crew manager's own seat mechanics) and the player into the pilot seat (the fly-in's own direct take).
func _seat_all(ms: Array) -> void:
	var dir = (ms[0] as Node).get("director")
	var cm = load("res://fps/v58/crew_v58.gd").of(dir)
	var rows: Array = load("res://fps/v66/craftw1/loader.gd").passenger_rows(String(craft.actor_id), (SQ.val("passenger_seats", {}) as Dictionary).get(String(craft.actor_id), []))
	var pos = game.possession
	pos.seat = craft
	craft.occupied = true
	pos.mode = craft.kind
	game.player.set_active(false)
	game.player.global_transform = craft.seat_anchor.global_transform
	game.cancel_inputs()
	game.select_controlled_camera()
	var c = cm._crew_of(craft)
	if c == null:
		c = cm._new_crew(craft, load("res://fps/v59/seatdoor/door.gd").seat_id(craft), load("res://fps/v59/seatdoor/door.gd").body_team(ms[0]), [])
		c["squad"] = true
		c["door_v59"] = true
	for i in mini(ms.size(), rows.size()):
		var role := String(rows[i].role)
		cm._board(c, ms[i], role, cm.seat_info(craft, role))
	await RI.seconds(self, 1.5)
