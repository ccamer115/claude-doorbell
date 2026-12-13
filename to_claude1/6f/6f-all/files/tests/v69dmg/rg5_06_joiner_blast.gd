## RG5-6 (Step 6f-6): a LAN host's bursts must reach the joiners' bodies. Before 6f-6 every burst site hurt NPC soldiers and the host's own
## player only: a joiner standing in a Dragonfly bomb (no SURV BOMBS mirror) or a vehicle's blast lost nothing (remotes[pid].hp stayed 100).
## After: Damage.splash puts the site's own player formula on the host's proxy of each joiner's body (world.on_proxy_hit -> his hp record ->
## the joiner's own game through _own_hp, RG5-7's path).
## One process, hangar demo, no network: a host NetWorldV67 with one joiner (peer 7, net id 3) whose proxy stands 1 m from each burst.
##   A  Surv._burst (Dragonfly bomb, 12 m, 60: not a kill, so hp shows the drop)                 -> joiner hp drops
##   B  VehDmg._blast (a stand-in rover's death blast)           -> joiner hp drops
##   C  control: the same bomb 25 m away                         -> no drop
##   D  control: the joiner sits in a VehNet seat (his vehicle takes the burst) -> no drop
## Red: main before 6f-6 gives no drop in A and B. Fiction: a video game. Test code only.
##   godot --headless --fixed-fps 60 --path . --script res://tests/v69dmg/rg5_06_joiner_blast.gd
extends SceneTree

const B := preload("res://fps/v67/net/boot.gd")
var demo: Node3D


func _initialize() -> void:
	OS.set_environment("REACH_NET_V67", "host")
	OS.set_environment("REACH_SURVNET_V68", "off")
	create_timer(180.0).timeout.connect(func(): print("RG5-6 FAIL: watchdog"); quit(2))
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
	var P: Vector3 = demo.player.global_position
	var w = load("res://fps/v67/net/world.gd").new()
	w.game = demo
	w.role = "host"
	var pd: Node = _stub("extends Node3D\nvar by_id := {}\n", Node3D.new())
	demo.add_child(pd)
	w.proxy_dir = pd
	var px: Node3D = _stub("extends Node3D\nvar team := \"unsc\"\nvar alive := true\nvar id := -2003\n", Node3D.new())
	pd.add_child(px)
	pd.by_id[3] = px
	px.global_position = P + Vector3(0, 0, 4)
	w.remotes[7] = {"name": "J", "net_id": 3, "body": px, "hp": 100.0, "hit_t": []}
	B.world = w
	var chest: Vector3 = px.global_position + Vector3(0, 1, 0)
	# A Dragonfly bomb
	var sv = load("res://fps/v67/survival/surv.gd").new()
	sv.game = demo
	sv._burst(chest + Vector3(1, 0, 0), 12.0, 60.0, {"id": -3100}, false)
	var hA := float(w.remotes[7].hp)
	w.remotes[7].hp = 100.0
	# B a vehicle's death blast
	var v := VehicleBody3D.new()
	_stub("extends VehicleBody3D\nvar kind := \"ROVER\"\nvar actor_id := \"warthog\"\n", v)
	demo.add_child(v)
	v.global_position = P + Vector3(0, 0, 14)
	v.freeze = true
	load("res://fps/v58/vehdmg_v58.gd")._blast(demo, null, v, chest + Vector3(1, 0, 0), 9.0, 60.0, {"id": -1}, true)
	var hB0 := float(w.remotes[7].hp)
	w.remotes[7].hp = 100.0
	load("res://fps/v58/vehdmg_v58.gd")._blast(demo, null, v, chest + Vector3(1, 0, 0), 9.0, 60.0, {"id": -1}, false)
	var hB := float(w.remotes[7].hp)
	w.remotes[7].hp = 100.0
	# C far
	sv._burst(chest + Vector3(25, 0, 0), 12.0, 60.0, {"id": -3100}, false)
	var hC := float(w.remotes[7].hp)
	w.remotes[7].hp = 100.0
	# D seated
	var VN = load("res://fps/v67/vehnet/vehnet.gd")
	var vn = VN.new()
	vn.seats[0] = {"peer": 7, "role": "driver", "rq": 0}
	VN.node = vn
	sv._burst(chest + Vector3(1, 0, 0), 12.0, 60.0, {"id": -3100}, false)
	var hD := float(w.remotes[7].hp)
	VN.node = null
	var ok := hA < 100.0 and hB < 100.0 and is_equal_approx(hB0, 100.0) and is_equal_approx(hC, 100.0) and is_equal_approx(hD, 100.0)
	print("RG5-6 %s: joiner hp after A bomb 1 m %.1f, B vehicle blast 1 m %.1f (skip_player arm %.1f), C bomb 25 m %.1f (control), D seated %.1f (control); want A,B < 100, rest 100" % ["PASS" if ok else "FAIL", hA, hB, hB0, hC, hD])
	B.world = null
	quit(0 if ok else 1)
