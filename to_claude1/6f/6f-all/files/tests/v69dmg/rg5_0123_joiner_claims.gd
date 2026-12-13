## RG5-1 / RG5-2 / RG5-3 (Step 6f-7): a LAN joiner's HIT claims for a grenade, a vehicle gun after a rifle shot, and a ram must reach the host
## with this hit's own origin and pass the host's check. Before 6f-7 every claim was checked as a rifle round from the joiner's body (150 dmg)
## and carried the rifle's LAST round as its origin, so: a frag's burst was refused "not from the body", a Warthog gun's hit after a rifle shot
## the other way was refused the same, and a ram (100000) was refused "damage".
## One process, hangar demo, no network. Joiner half (REACH_NET_V67=join): a director soldier made a proxy whose director is a NetClientSoldiersV67
## (as on a joiner); the claims it sends are caught by a stand-in world. Host half (REACH_NET_V67=host): each caught claim through NetWorldV67._hit_check
## against the same soldier (live positions; no snapshot history).
##   1 frag at the target's feet, thrower 12 m away           -> host ""        (control: the same burst, thrower 92 m away -> refused)
##   2 rifle shot north first, then a vehicle-gun hit south   -> host ""
##   3 ram (joiner drives VehNet seat 0, host copy 3 m off, 10 m/s) -> host ""  (control: the hull standing still -> refused)
## Red: main before 6f-7. Fiction: a video game. Test code only.
##   godot --headless --fixed-fps 60 --path . --script res://tests/v69dmg/rg5_0123_joiner_claims.gd
extends SceneTree

const B := preload("res://fps/v67/net/boot.gd")
var demo: Node3D
var caught: Array = []


func _initialize() -> void:
	OS.set_environment("REACH_NET_V67", "off")
	create_timer(180.0).timeout.connect(func(): print("RG5-123 FAIL: watchdog"); quit(2))
	var Dir = load("res://fps/merge02/director.gd")
	Dir.autospawn = false
	demo = load("res://fps/systems/demo.gd").new()
	demo.name = "R23"
	demo.force_qa = true
	root.add_child(demo)
	_run.call_deferred()


func _stub(src: String, base: Object) -> Object:
	var sc := GDScript.new()
	sc.source_code = src
	sc.reload()
	base.set_script(sc)
	return base


func _claim(nid: int, part: String, dmg: float, gun: String, shot: Dictionary) -> void:
	caught.append({"nid": nid, "part": part, "dmg": dmg, "gun": gun, "o": shot.get("origin"), "e": shot.get("end")})


func _run() -> void:
	for i in 30:
		await physics_frame
	var spot := Vector3(140.0, 0.05, 60.0)   # open sand (the golden's spot)
	var d = demo.soldiers
	var s = d.spawn("cov_elite", "plasma_rifle", spot, 0.0, "", false)
	await physics_frame
	var P: Vector3 = (s as Node3D).global_position + Vector3(0, 0, 12)   # the joiner stands 12 m south of him
	demo.player.global_position = P
	var real_dir = s.director
	# ---- joiner half ----
	OS.set_environment("REACH_NET_V67", "join")
	var cw = load("res://fps/v67/net/client_world.gd").new()
	demo.add_child(cw)
	cw.setup(demo)
	cw.name = "RG5ClientWorld"
	cw.by_id[55] = s
	s.id = 55
	s.net_proxy = true
	s.invulnerable = true
	var catcher: Node = _stub("extends Node\nvar sink: Callable\nfunc send_hit(a, b, c, dd, e):\n\tsink.call(a, b, c, dd, e)\n", Node.new())
	catcher.sink = _claim
	demo.add_child(catcher)
	B.world = catcher
	s.director = cw
	var chest: Vector3 = s.chest_pos()
	var feet: Vector3 = (s as Node3D).global_position + Vector3(0.6, 0.1, 0)
	s.take_damage(140.0, "torso", feet, -1000, "grenade_frag")   # 1 frag
	cw.player_shot(P + Vector3(0, 1.6, 0), P + Vector3(0, 1.6, 50), {})   # 2 the rifle north ...
	var col := Node3D.new()
	col.set_meta("m02_soldier", s)
	col.set_meta("part", "torso")
	cw.player_hit(col, chest)                                    # ... then a vehicle gun's hit on him (south)
	var hull := (s as Node3D).global_position + Vector3(3, 0.8, 0)
	s.take_damage(100000.0, "torso", hull, -1000, "ram")        # 3 ram
	s.director = real_dir
	s.net_proxy = false
	s.invulnerable = false
	B.world = null
	# ---- host half ----
	OS.set_environment("REACH_NET_V67", "host")
	var w = load("res://fps/v67/net/world.gd").new()
	w.game = demo
	w.role = "host"
	var body := Node3D.new()
	demo.add_child(body)
	body.global_position = P
	w.remotes[7] = {"name": "J", "net_id": 3, "body": body, "hp": 100.0, "hit_t": []}
	w.spawned[3] = {"team": "unsc"}
	w.ids[s.get_instance_id()] = 55
	var VN = load("res://fps/v67/vehnet/vehnet.gd")
	var vn = VN.new()
	var rover := Node3D.new()
	demo.add_child(rover)
	rover.global_position = hull
	vn.list = [rover]
	vn.seats[0] = {"peer": 7, "role": "driver", "rq": 0}
	vn.drive[0] = {"peer": 7, "vel": Vector3(10, 0, 0)}
	VN.node = vn
	var verdict: Array = []
	for c in caught:
		var cc := {"seq": 1, "ms": float(w.now_ms()), "nid": 55, "part": c.part, "o": c.o if c.o != null else Vector3.INF, "e": c.e if c.e != null else Vector3.INF, "dmg": minf(float(c.dmg), 6553.5), "gun": c.gun, "peer": 7}
		verdict.append([String(c.gun), w._hit_check(w.remotes[7], cc), c.o])
		w.remotes[7].hit_t = []
	# controls
	body.global_position = P + Vector3(0, 0, 80)   # the same frag, its thrower 92 m away
	var far := {"seq": 2, "ms": float(w.now_ms()), "nid": 55, "part": "torso", "o": caught[0].o, "e": caught[0].e, "dmg": 140.0, "gun": "grenade_frag", "peer": 7}
	var v_far: String = w._hit_check(w.remotes[7], far)
	body.global_position = P
	w.remotes[7].hit_t = []
	vn.drive[0].vel = Vector3.ZERO
	var still := {"seq": 3, "ms": float(w.now_ms()), "nid": 55, "part": "torso", "o": hull, "e": chest, "dmg": 6553.5, "gun": "ram", "peer": 7}
	var v_still: String = w._hit_check(w.remotes[7], still)
	VN.node = null
	var ok := verdict.size() == 3
	for v in verdict:
		ok = ok and String(v[1]) == ""
	ok = ok and v_far != "" and v_still != ""
	print("RG5-123 %s: claims %s; controls: frag thrower 92 m away -> '%s', ram standing still -> '%s' (want 3 claims all '' = accepted, controls refused)" % ["PASS" if ok else "FAIL", str(verdict), v_far, v_still])
	quit(0 if ok else 1)
