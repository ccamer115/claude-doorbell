## RG5-4 / RG5-9 (Step 6f-7b). RG5-4: a LAN joiner's orbital strike must hurt on the host. Before 6f-7b the joiner's own game ran the strike: its
## soldiers are proxies (no hit points of their own; the claims are refused as rifle rounds) and its vehicles drop damage (VehNet), so the strike
## did nothing. After: the joiner's StrikeNode.request sends SURV STRIKE; the host's StrikeV69 runs the same strike, credited to him (-2003).
## RG5-9: a joiner in the SP42 Cobra's seat fires its siege railgun (450, 1,500 m): the host must accept its claims past 600 m and keep its 450 on a craft.
## One process, hangar demo. Joiner half: a stand-in game with the real StrikeV69 node and SurvNet (session stand-in keeps what is sent).
## Host half: the demo's StrikeV69 node and a SurvNet reading the caught packets through its real _on_packet; a Grunt and a stand-in rover at the spot.
##   A  host grunt hurt by the joiner's missile strike, credited -2003; rover hull worn, credited -2003
##   B  Damage.seat_caps(peer in a Cobra seat) = reach 1650 m, raw 450; VehNet claim at 900 m accepted;  control: no seat -> "too far"
## Red: main before 6f-7b. Fiction: a video game. Test code only.
##   godot --headless --fixed-fps 60 --path . --script res://tests/v69dmg/rg5_0409_strike_cobra.gd
extends SceneTree

const Strike := preload("res://fps/v69/strike/strike.gd")
const B := preload("res://fps/v67/net/boot.gd")
var sent: Array = []
var demo: Node3D


class SessStub:
	extends Node
	var log: Array
	func send(_to: int, data: PackedByteArray, _ch: int, _rel: bool) -> void:
		log.append(data)


func _initialize() -> void:
	for kv in [["REACH_STRIKE_V69", "on"], ["REACH_SURVNET_V68", "on"], ["REACH_VEHNET_V67", "on"], ["REACH_NET_V67", "off"]]:
		OS.set_environment(kv[0], kv[1])
	create_timer(240.0).timeout.connect(func(): print("RG5-49 FAIL: watchdog"); quit(2))
	load("res://fps/merge02/director.gd").autospawn = false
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


func _run() -> void:
	for i in 30:
		await physics_frame
	var SN = load("res://fps/v68/survnet/survnet.gd")
	var VN = load("res://fps/v67/vehnet/vehnet.gd")
	var VD = load("res://fps/v58/vehdmg_v58.gd")
	var hs = Strike.attach(demo)
	var fl := StaticBody3D.new()   # the cloud has no hangar art (no floor): a flat floor, as the net_core hangar row
	var cs := CollisionShape3D.new()
	var bx := BoxShape3D.new()
	bx.size = Vector3(3000, 1, 3000)
	cs.shape = bx
	fl.add_child(cs)
	fl.position = Vector3(0, -0.5, 0)
	root.add_child(fl)
	var g = demo.soldiers.spawn("cov_grunt", "plasma_pistol", Vector3(140, 0.05, 60), 0.0, "", false)
	await physics_frame
	var at: Vector3 = (g as Node3D).global_position
	var rover := VehicleBody3D.new()
	_stub("extends VehicleBody3D\nvar kind := \"ROVER\"\nvar actor_id := \"warthog\"\n", rover)
	demo.add_child(rover)
	rover.global_position = at + Vector3(5, 0.5, 0)
	rover.freeze = true
	demo.vehicles.append(rover)   # in the game's vehicle list (VehDmg.all_vehicles)
	demo._ground_dirty = true
	var hp0: float = float(g.hp) + float(g.shield)
	# ---- joiner half ----
	var jg := Node3D.new()
	jg.name = "JoinGame"
	root.add_child(jg)
	var js = Strike.attach(jg)
	await physics_frame
	var sj = SN.new()
	sj.game = jg
	var ss := SessStub.new()
	ss.log = sent
	sj.session = ss
	SN.node = sj
	OS.set_environment("REACH_NET_V67", "join")
	load("res://fps/points/points.gd").ledger.award("gauge", "test", 5000)
	var rq: Dictionary = js.request("gauge", "missile", at)
	OS.set_environment("REACH_NET_V67", "off")
	jg.queue_free()
	# ---- host half ----
	OS.set_environment("REACH_NET_V67", "host")
	var w = load("res://fps/v67/net/world.gd").new()
	w.game = demo
	w.role = "host"
	var body := Node3D.new()
	demo.add_child(body)
	body.global_position = at + Vector3(0, 0, 60)
	w.remotes[7] = {"name": "J", "net_id": 3, "body": body, "hp": 100.0, "hit_t": []}
	B.world = w
	var sh = SN.new()
	sh.game = demo
	SN.node = sh
	for d in sent:
		var b := StreamPeerBuffer.new()
		b.data_array = d
		sh._on_packet(7, 37, b)
	var t0 := Time.get_ticks_msec()
	load("res://tests/v66common/unpause_v66.gd").unpause(demo)   # the hangar demo opens paused (Esc menu)
	var nf := 0
	while nf < 1500 and (int(hs.stats.impacts) < 1 or hs.pending.size() > 0 or hs.missiles.size() > 0):
		await physics_frame
		nf += 1
		if bool(demo.get("paused")):
			demo.set_paused(false)   # headless: the demo pauses itself again (focus); the strike's clock stops while paused
	for i in 30:
		await physics_frame
	var hp1: float = float(g.hp) + float(g.shield) if is_instance_valid(g) else -1.0
	var g_by: int = int(g.last_attacker) if is_instance_valid(g) else -999
	var v_by: int = int((VD.st(rover).get("last_src", {}) as Dictionary).get("id", -999))
	var a_ok: bool = hp1 < hp0 and g_by == -2003 and v_by == -2003
	# ---- B: Cobra seat caps ----
	var b_ok := false
	var b_line := "no Damage.seat_caps"
	var DF = load("res://fps/combat/damage.gd")
	var vn = VN.new()
	vn.game = demo
	var cobra := Node3D.new()
	_stub("extends Node3D\nvar actor_id := \"cobra\"\n", cobra)
	demo.add_child(cobra)
	vn.list = [cobra]
	VN.node = vn
	var far := body.global_position + Vector3(900, 0, 0)
	var no_seat: String = vn._claim_ok(7, "boom", far, 8)
	vn.claim_q.clear()
	vn.seats[0] = {"peer": 7, "role": "driver", "rq": 0}
	var seat: String = vn._claim_ok(7, "boom", far, 8)
	if "seat_caps" in str(DF.get_script_method_list()):
		var caps: Dictionary = DF.seat_caps(7, 600.0, 200.0)
		b_ok = is_equal_approx(float(caps.reach_m), 1650.0) and is_equal_approx(float(caps.raw_max), 450.0) and seat == "" and no_seat == "too far"
		b_line = "caps %s" % str(caps)
	b_line += ", claim at 900 m seated '%s', unseated '%s'" % [seat, no_seat]
	VN.node = null
	SN.node = null
	B.world = null
	var ok := a_ok and b_ok
	print("RG5-49 %s: A request %s, packets %d, host strikes %d impacts %d; grunt %.0f -> %.0f by %d, rover hit by %d (want -2003); B %s" % ["PASS" if ok else "FAIL", str(rq), sent.size(), int(hs.stats.get("net_strikes", 0)), int(hs.stats.impacts), hp0, hp1, g_by, v_by, b_line])
	quit(0 if ok else 1)
