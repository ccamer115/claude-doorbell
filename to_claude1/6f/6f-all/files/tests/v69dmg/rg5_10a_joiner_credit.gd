## RG5-10a (Step 6f-3, RB-G5 RG5-10 first half): a LAN joiner's accepted claims must be credited to that joiner (-2000 - net id), not to the
## host's own player (-1000). Before 6f-3 world._host_hit (soldier round) and VehNet._host_hit (vehicle round) both passed -1000, so the kill
## credit, the AI's aggro and the host's hit marker went to the host player.
## One process, hangar demo, no network: the host's NetWorldV67 and VehNetV67 scripts fed one claim each by hand from peer 7 (net id 3).
##   soldier: REACH_NET_CONTROL=trusthit (the gauge control that skips the geometry checks) -> victim.last_attacker == -2003
##   vehicle: a stand-in ROVER body in VehNet's table -> VehDmg.st(v).last_src.id == -2003
## Red: main before 6f-3 gives -1000 for both. Fiction: a video game. Test code only.
##   godot --headless --fixed-fps 60 --path . --script res://tests/v69dmg/rg5_10a_joiner_credit.gd
extends SceneTree

const B := preload("res://fps/v67/net/boot.gd")
const SafeBuf := preload("res://fps/v67/net/safe_buf.gd")
var demo: Node3D


func _initialize() -> void:
	OS.set_environment("REACH_NET_CONTROL", "trusthit")
	create_timer(180.0).timeout.connect(func(): print("RG5-10a FAIL: watchdog"); quit(2))
	demo = load("res://fps/systems/demo.gd").new()
	demo.name = "R23"
	demo.force_qa = true
	root.add_child(demo)
	_run.call_deferred()


func _rover() -> VehicleBody3D:
	var sc := GDScript.new()
	sc.source_code = "extends VehicleBody3D\nvar kind := \"ROVER\"\nvar actor_id := \"warthog\"\n"
	sc.reload()
	var v := VehicleBody3D.new()
	v.set_script(sc)
	v.name = "RG5StandIn"
	demo.add_child(v)
	v.global_position = demo.player.global_position + Vector3(6, 0, 0)
	v.freeze = true
	return v


func _run() -> void:
	for i in 30:
		await physics_frame
	var w = load("res://fps/v67/net/world.gd").new()
	w.game = demo
	w.role = "host"
	var body := Node3D.new()
	demo.add_child(body)
	body.global_position = demo.player.global_position + Vector3(2, 0, 0)
	w.remotes[7] = {"name": "J", "net_id": 3, "body": body, "hp": 100.0, "hit_t": []}
	B.world = w
	# soldier round
	var s_id := -999
	var d = demo.get("soldiers")
	var s = d.spawn("cov_grunt", "plasma_pistol", demo.player.global_position + Vector3(0, 0, -8), 0.0, "", false) if d != null else null
	if s != null:
		w.ids[s.get_instance_id()] = 55
		var b := StreamPeerBuffer.new()
		b.put_u32(1); b.put_u32(0); b.put_u16(55); b.put_utf8_string("torso")
		for c in [0, 0, 0, 0, 0, 0]:
			b.put_32(c)
		b.put_u16(100); b.put_utf8_string("assault_rifle")
		b.seek(0)
		w._host_hit(7, SafeBuf.new(b))
		s_id = int(s.last_attacker)
	# vehicle round
	var vn = load("res://fps/v67/vehnet/vehnet.gd").new()
	vn.game = demo
	var v := _rover()
	vn.list = [v]
	var vb := StreamPeerBuffer.new()
	vb.put_u16(0); vb.put_float(30.0); vb.put_utf8_string("Rifle"); vb.put_u8(0)
	vb.put_float(0.0); vb.put_float(0.0); vb.put_float(0.0)
	vb.seek(0)
	vn._host_hit(7, vb)
	var VD = load("res://fps/v58/vehdmg_v58.gd")
	var v_id := int((VD.st(v).get("last_src", {}) as Dictionary).get("id", -999))
	var ok: bool = s_id == -2003 and v_id == -2003
	print("RG5-10a %s: soldier claim credited to %d, vehicle claim credited to %d (want -2003 = -2000 - net id 3; -1000 is the host player)" % ["PASS" if ok else "FAIL", s_id, v_id])
	B.world = null
	quit(0 if ok else 1)
