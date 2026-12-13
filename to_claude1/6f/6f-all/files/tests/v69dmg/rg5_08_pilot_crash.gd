## RG5-8 (Step 6f-4, RB-G5): a joiner-flown craft's crash must reach the host, and a craft has ONE hull pool.
##   arm A (joiner): REACH_NET_V67=join, the craft is the joiner's own (vehnet.own): a collision on it is worn here AND sent to the host
##          (an OP_AIRHIT packet). Before 6f-4 SurvNet.claim_air skipped the own craft: no packet, the host's copy stayed whole.
##   arm B (host): the same packet from the craft's pilot (vehnet.drive[i].peer) is applied to the host's copy (before: "unknown class").
##   arm C (one pool): repeated 45 m/s scrapes with the collision share cut (AIRBAL-style, AirDmg takes 1/4): the old controller blew the craft
##          up from its own hull_hp (100) while AirDmg's hull was still mostly whole; now hull_hp only mirrors AirDmg and no blow-up comes first.
## One process, stand-ins for the session (records packets), the vehicle table and the world. Fiction: a video game. Test code only.
##   godot --headless --fixed-fps 60 --path . --script res://tests/v69dmg/rg5_08_pilot_crash.gd
extends SceneTree

const Air := preload("res://fps/v66/crash/airdmg.gd")
var sent: Array = []


class SessStub:
	extends Node
	var log: Array
	func send(_to: int, data: PackedByteArray, _ch: int, _rel: bool) -> void:
		log.append(data)


func _initialize() -> void:
	OS.set_environment("REACH_VEHNET_V67", "on")    # the LAN bats' values (tools/buildloop/bats_lan/SURVIVAL_JOIN.bat)
	OS.set_environment("REACH_SURVNET_V68", "on")
	create_timer(120.0).timeout.connect(func(): print("RG5-8 FAIL: watchdog"); quit(2))
	_run.call_deferred()


func _craft(parent: Node) -> CharacterBody3D:
	var c: CharacterBody3D = load("res://fps/actors/dropship/controller.gd").new()
	c.name = "RG5Craft"
	parent.add_child(c)
	return c


func _game(nm: String) -> Node3D:
	var sc := GDScript.new()
	sc.source_code = "extends Node3D\nvar vehicles: Array = []\nvar aircraft: Array = []\n"
	sc.reload()
	var g := Node3D.new()
	g.set_script(sc)
	g.name = nm
	root.add_child(g)
	return g


func _run() -> void:
	var game := _game("RG5Game")
	await physics_frame
	var SN = load("res://fps/v68/survnet/survnet.gd")
	var VN = load("res://fps/v67/vehnet/vehnet.gd")
	if not Air.on():
		print("RG5-8 FAIL: airdmg_v66 is off in data (the arms need it)")
		quit(1)
		return
	# ---- arm A: joiner, own craft
	OS.set_environment("REACH_NET_V67", "join")
	var c: CharacterBody3D = _craft(game)
	game.vehicles = [c]
	var vn = VN.new()
	vn.game = game
	vn.list = [c]
	vn.own = 0
	VN.node = vn
	var sn = SN.new()
	sn.game = game
	var ss := SessStub.new()
	ss.log = sent
	sn.session = ss
	sn.keys = ["RG5Craft"]   # stand-in: the host's table already arrived (one row), so the joiner keeps the list as set
	sn._last_n = 1
	SN.node = sn
	var hp0 := float(Air.st(c).hp)
	Air.damage(game, c, 100.0, "collision", {"label": "Collision"})
	var hp_a := float(Air.st(c).hp)
	var ok_a: bool = sent.size() == 1 and hp_a < hp0
	var on_a: bool = SN.on()
	# ---- arm B: host applies the pilot's packet to its own copy
	OS.set_environment("REACH_NET_V67", "host")
	var game2 := _game("RG5Host")
	var c2: CharacterBody3D = _craft(game2)
	game2.vehicles = [c2]
	sn.game = game2
	var vn2 = VN.new()
	vn2.game = game2
	vn2.list = [c2]
	vn2.drive = {0: {"peer": 7}}
	VN.node = vn2
	var body := Node3D.new()
	game2.add_child(body)
	var w = load("res://fps/v67/net/world.gd").new()
	w.remotes[7] = {"name": "J", "net_id": 3, "body": body, "hp": 100.0, "hit_t": []}
	load("res://fps/v67/net/boot.gd").world = w
	var ok_b := false
	var hp_b0 := float(Air.st(c2).hp)
	if sent.size() >= 1:
		var b := StreamPeerBuffer.new()
		b.data_array = sent[0]
		b.seek(2)   # T_SURV, OP_AIRHIT
		sn._host_airhit(7, b)
		ok_b = float(Air.st(c2).hp) < hp_b0
	var hp_b := float(Air.st(c2).hp)
	# ---- arm C: one pool (solo)
	OS.set_environment("REACH_NET_V67", "off")
	VN.node = null
	SN.node = null
	load("res://fps/v67/net/boot.gd").world = null
	var c3: CharacterBody3D = _craft(game)
	var max3 := float(Air.st(c3).max)
	var blew := -1
	for i in 40:
		c3.crash_cd = 0.0
		var hp_before := float(Air.st(c3).hp)
		c3.v58_crash_tick(0.016, 45.0, 1, 0.0)
		Air.st(c3).hp = hp_before - (hp_before - float(Air.st(c3).hp)) * 0.25 if Air.state(c3) == "ok" else Air.st(c3).hp   # AirDmg takes 1/4 of its share (a collision bump < 1)
		if int(c3.blowups) > 0:
			blew = i
			break
		if Air.state(c3) != "ok":
			break
	var frac3 := float(Air.st(c3).hp) / maxf(1.0, max3)
	var ok_c: bool = blew < 0 or frac3 <= 0.2
	var ok: bool = ok_a and ok_b and ok_c
	print("RG5-8 %s: A joiner own-craft collision: packets %d, local hull %.0f -> %.0f (survnet on %s); B host applies the pilot's claim: %.0f -> %.0f; C one pool: blow-up at scrape %d with AirDmg hull at %.0f %%" % ["PASS" if ok else "FAIL", sent.size(), hp0, hp_a, str(on_a), hp_b0, hp_b, blew, frac3 * 100.0])
	quit(0 if ok else 1)
