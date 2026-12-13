## Step 6f-7c (Claude1 15:32Z ruling): a Dragonfly bomb on a LAN joiner is ONE health pool, the host's. With SURV BOMBS on, before 6f-7c the joiner's
## own game took the bomb (survnet._burst -> his vitals) and the host's copy of him (remotes[pid].hp) never knew: two pools that drift apart.
## After: the host's burst (Surv._burst -> Damage.splash) lowers his hp record (sent to him: _own_hp); his own copy of the burst only draws.
## One process, hangar demo. Host: a NetWorldV67 with one joiner proxy 1 m from the bomb, a live SurvNet node (SURV BOMBS on).
## Joiner: SurvNet._burst on the same spot over the demo's own player (REACH_NET_V67=join).
##   want: host hp record drops, joiner's local health unchanged        red: REACH_SURVNET_CONTROL=localbomb (the old way) -> the reverse
## The pair gate NET-SURV-BOMB (tests/v68_survnet/surv_pair.gd) checks the same on two machines (my health fall == the host's word's fall).
## Fiction: a video game. Test code only.
##   godot --headless --fixed-fps 60 --path . --script res://tests/v69dmg/rg5_06c_bomb_one_pool.gd
extends SceneTree

const B := preload("res://fps/v67/net/boot.gd")
var demo: Node3D


func _initialize() -> void:
	for kv in [["REACH_NET_V67", "off"], ["REACH_SURVNET_V68", "on"], ["REACH_VEHNET_V67", "on"]]:
		OS.set_environment(kv[0], kv[1])
	create_timer(180.0).timeout.connect(func(): print("RG5-6c FAIL: watchdog"); quit(2))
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
	load("res://tests/v66common/unpause_v66.gd").unpause(demo)
	var SN = load("res://fps/v68/survnet/survnet.gd")
	var P: Vector3 = demo.player.global_position
	var at: Vector3 = P + Vector3(1, 1, 0)
	# ---- host ----
	OS.set_environment("REACH_NET_V67", "host")
	var w = load("res://fps/v67/net/world.gd").new()
	w.game = demo
	w.role = "host"
	var pd: Node = _stub("extends Node3D\nvar by_id := {}\n", Node3D.new())
	demo.add_child(pd)
	w.proxy_dir = pd
	var px: Node3D = _stub("extends Node3D\nvar team := \"unsc\"\nvar alive := true\nvar id := -2003\n", Node3D.new())
	pd.add_child(px)
	pd.by_id[3] = px
	px.global_position = P
	w.remotes[7] = {"name": "J", "net_id": 3, "body": px, "hp": 100.0, "hit_t": []}
	B.world = w
	var sh = SN.new()
	sh.game = demo
	SN.node = sh
	var sv = load("res://fps/v67/survival/surv.gd").new()
	sv.game = demo
	sv._burst(at, 12.0, 60.0, {"id": -3100}, false)
	var host_hp := float(w.remotes[7].hp)
	B.world = null
	# ---- joiner ----
	OS.set_environment("REACH_NET_V67", "join")
	var sj = SN.new()
	sj.game = demo
	SN.node = sj
	if demo.get("paused") == true:
		demo.set_paused(false)
	var h0 := float(demo.vitals.health)
	sj._burst(at, 12.0, 60.0, false)
	var h1 := float(demo.vitals.health)
	OS.set_environment("REACH_NET_V67", "off")
	SN.node = null
	var ok: bool = host_hp < 100.0 and is_equal_approx(h0, h1)
	print("RG5-6c %s: control '%s': host's hp record of the joiner 100 -> %.1f; joiner's own health %.1f -> %.1f (want: host falls, joiner's own copy takes nothing: one pool)" % ["PASS" if ok else "FAIL", OS.get_environment("REACH_SURVNET_CONTROL"), host_hp, h0, h1])
	quit(0 if ok else 1)
