extends SceneTree
## Stand-in lab for closein.gd + underfire.gd (NOT the real brain): a brain stub that walks straight at its move goal (4.5 m/s run),
## a turret target 80 m away, a plasma rifle range 40. Lines CI-LAB-<arm>.
const UF := preload("res://fps/v68/underfire/underfire.gd")
const CI := preload("res://fps/v68/underfire/closein.gd")
class W:
	extends RefCounted
	func range_m() -> float: return 40.0
class Tgt:
	extends RefCounted
	var alive := true
	var id := -1100
	var global_position := Vector3.ZERO
class Nav:
	extends RefCounted
	func nearest_free(p): return p
class Dir:
	extends RefCounted
	var clock := 0.0
	var nav = Nav.new()
	var t = Tgt.new()
	func target_by_id(i): return t if i == -1100 else null
class S:
	extends Node3D
	var alive := true
	var id := 7
	var squad := "sq1"
	var weapon = W.new()
	var brain
class B:
	extends RefCounted
	var s
	var d
	var beliefs := {}
	var state := "IDLE"
	var moving := false
	var move_reason := ""
	var legs: Array = []
	var target_id := -1000
	var target_since := 0.0
	var time_on_target := 0.0
	var target_los := false
	var last_target_los_t := -99.0
	var engaged_until := 0.0
	var alert_dir := Vector3.ZERO
	var alert_until := 0.0
	var ai := {"belief": {"stale_s": 12.0}, "hit": {"face_s": 0.6}}
	var cover_ok := false
	var states: Array = []
	func learn(eid, pos, vel, t, src, los := false):
		beliefs[eid] = {"pos": pos, "vel": vel, "t_seen": t, "src": src, "los": los}
	func on_near_miss(_a): pass
	func _pick_cover(_r, _n) -> bool:
		if cover_ok:
			_set_state("MOVE_COVER")
		return cover_ok
	func _set_state(x):
		state = x
		states.append(x)
	func _stop_move():
		moving = false
		legs.clear()
	func _move_to(dest, _m, reason, _c, _v = Vector3.INF):
		moving = true
		move_reason = reason
		legs = [dest]
	func think(now):
		_think2(now)
	func _think2(now):   # the stand-in brain: if closein takes the think, nothing else; else its own open fight runs at its target if that is the turret
		if CI.decide(self, now):
			return
		if target_id == -1100 and not moving:
			_move_to(Vector3(30, 0, 0), "run", "advance", false)
	func act(dt):
		if moving and not legs.is_empty():
			var to: Vector3 = (legs[0] as Vector3) - s.global_position
			to.y = 0
			if to.length() < 0.2:
				moving = false
			else:
				s.global_position += to.normalized() * minf(4.5 * dt, to.length())
		var tp: Vector3 = d.t.global_position
		if s.global_position.distance_to(tp) <= 90.0 and beliefs.has(-1100):
			beliefs[-1100].los = true   # sight 90 m
class MindStub:
	extends RefCounted
	var sb := {}
	var c := {"area_m": 12.0}
func run_hold() -> void:   # ADD9i: an explicit HOLD at the spawn, no cover anywhere: must stay within 12 m (+1) for 20 s
	var M = load("res://fps/v59/squadmind/mind.gd")
	var ms := MindStub.new()
	ms.sb = {"sq1": {"order": {"kind": "HOLD", "at": Vector3(80, 0, 0)}}}
	M.inst = ms
	var d := Dir.new()
	var s := S.new()
	root.add_child(s)
	s.global_position = Vector3(80, 0, 0)
	var b := B.new()
	b.s = s
	b.d = d
	s.brain = b
	UF.shot_at(d, s, -1100, Vector3(0, 2.4, 0), "near")
	var far := 0.0
	var t := 0.0
	while t < 20.0:
		t += 1.0 / 60.0
		d.clock = t
		UF.tick(t)
		if int(t * 60.0) % 6 == 0: b.think(t)
		b.act(1.0 / 60.0)
		far = maxf(far, s.global_position.distance_to(Vector3(80, 0, 0)))
	print("CI-LAB-hold80: %s (closein %s; farthest from the hold point %.1f m, radius 12; state %s; stats %s)" % ["PASS" if far <= 13.0 else "FAIL", str(CI.on()), far, b.state, JSON.stringify(CI.stats)])
	M.inst = null
	s.queue_free()
func run(arm: String, cover: bool, start := 80.0, win := 20.0) -> void:
	var d := Dir.new()
	var s := S.new()
	root.add_child(s)
	s.global_position = Vector3(start, 0, 0)
	var b := B.new()
	b.s = s
	b.d = d
	b.cover_ok = cover
	s.brain = b
	UF.shot_at(d, s, -1100, Vector3(0, 2.4, 0), "near")
	var t_in := -1.0
	var t := 0.0
	while t < win:
		t += 1.0 / 60.0
		d.clock = t
		UF.tick(t)   # ADD9h: the shot_at belief decays at decay_s (10 s)
		if int(t * 60.0) % 6 == 0: b.think(t)
		b.act(1.0 / 60.0)
		if t_in < 0.0 and s.global_position.distance_to(Vector3.ZERO) <= 40.0 and b.target_id == -1100 and b.target_los: t_in = t
	var ok: bool = (t_in >= 0.0 and t_in <= win - 5.0) or b.state in ["MOVE_COVER", "COVER"]
	print("CI-LAB-%s: %s (closein %s; in range with the turret as a seen target after %.1f s, end %.1f m, state %s, states %s, target %d; stats %s)" % [arm, "PASS" if ok else "FAIL", str(CI.on()), t_in, s.global_position.length(), b.state, str(b.states), b.target_id, JSON.stringify(CI.stats)])
	s.queue_free()
func _initialize():
	_go.call_deferred()
func _go():
	await process_frame
	run("closein", false)
	run("cover", true)
	run("far150", false, 150.0, 45.0)
	run_hold()
	quit()
