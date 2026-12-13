## RG5-10b (Step 6f-5, RB-G5 RG5-10 second half): the Orbital Uplink (StrikeUplinkV69, 1,500 hp) must reach LAN joiners: built where the
## host's stands, its hit points the host's, wrecked when the host's is; a joiner's own copy never takes damage of its own.
## Before 6f-5 the Uplink had no net hooks: the joiner never saw it hurt or wrecked.
## One process: a host game and a joiner game (stand-in nodes) each with the real StrikeV69 node; the host's SurvNet script makes the packets,
## the joiner's reads them (no socket: a session stand-in keeps what was sent). Fiction: a video game. Test code only.
##   godot --headless --fixed-fps 60 --path . --script res://tests/v69dmg/rg5_10b_uplink_sync.gd
extends SceneTree

const Strike := preload("res://fps/v69/strike/strike.gd")
const SafeBuf := preload("res://fps/v67/net/safe_buf.gd")
var sent: Array = []


class SessStub:
	extends Node
	var log: Array
	func send(_to: int, data: PackedByteArray, _ch: int, _rel: bool) -> void:
		log.append(data)


func _initialize() -> void:
	OS.set_environment("REACH_STRIKE_V69", "on")
	OS.set_environment("REACH_SURVNET_V68", "on")
	OS.set_environment("REACH_VEHNET_V67", "on")
	OS.set_environment("REACH_SURVIVAL_V67", "on")
	create_timer(120.0).timeout.connect(func(): print("RG5-10b FAIL: watchdog"); quit(2))
	_run.call_deferred()


func _game(nm: String) -> Node3D:
	var g := Node3D.new()
	g.name = nm
	root.add_child(g)
	Strike.attach(g)
	return g


## through the joiner's real packet door (_on_packet as a joiner with SURV mirror on), so an op number that another op already uses shows here
func _deliver(sj) -> void:
	OS.set_environment("REACH_NET_V67", "join")
	for d in sent:
		var b := StreamPeerBuffer.new()
		b.data_array = d
		sj._on_packet(1, 37, b)
	sent.clear()
	OS.set_environment("REACH_NET_V67", "off")


func _run() -> void:
	var hg := _game("HostGame")
	var jg := _game("JoinGame")
	await physics_frame
	var hs = Strike.node_of(hg)
	var js = Strike.node_of(jg)
	var SN = load("res://fps/v68/survnet/survnet.gd")
	var sh = SN.new()
	sh.game = hg
	var ss := SessStub.new()
	ss.log = sent
	sh.session = ss
	var w = load("res://fps/v67/net/world.gd").new()
	w.remotes[7] = {"name": "J", "net_id": 3}
	load("res://fps/v67/net/boot.gd").world = w   # the host's one joiner (peer 7)
	var sj = SN.new()
	sj.game = jg
	if hs == null or js == null:
		print("RG5-10b FAIL: no StrikeV69 node (strike_v69 off?)")
		quit(1)
		return
	if not sh.has_method("_host_uplink"):
		print("RG5-10b FAIL: the host has no Uplink sync (no SURV UPLINK op): joiner uplink stays %s" % ("absent" if js.uplink == null else "%.0f" % js.uplink_hp))
		quit(1)
		return
	hs.make_uplink()
	hs.uplink_damage(400.0, "test")
	sh._host_uplink(0.016)
	_deliver(sj)
	var a_hp: float = js.uplink_hp
	var a_pos_ok: bool = js.uplink != null and (js.uplink as Node3D).global_position.distance_to((hs.uplink as Node3D).global_position) < 0.01
	# the joiner's own copy takes nothing of its own
	OS.set_environment("REACH_NET_V67", "join")
	js.uplink_damage(300.0, "joiner local")
	var b_hp: float = js.uplink_hp
	OS.set_environment("REACH_NET_V67", "off")
	hs.uplink_damage(5000.0, "test kill")
	sh._host_uplink(0.016)
	_deliver(sj)
	var c_hp: float = js.uplink_hp
	var ok: bool = is_equal_approx(a_hp, 1100.0) and a_pos_ok and is_equal_approx(b_hp, 1100.0) and c_hp <= 0.0 and int(js.stats.uplink_lost) == 1
	print("RG5-10b %s: host hurt 1500 -> 1100: joiner copy %.0f at the host's spot %s; joiner's own hit ignored: %.0f; host wrecked: joiner %.0f, lost %d" % ["PASS" if ok else "FAIL", a_hp, str(a_pos_ok), b_hp, c_hp, int(js.stats.uplink_lost)])
	quit(0 if ok else 1)
