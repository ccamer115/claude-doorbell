## CRV17C J1 OFF-IDENTICAL: the net bytes the host and joiner put on the wire for a fixed script of events, without ENet or a game scene.
## Real session.gd (HELLO build, HELLO -> WELCOME/roster/chat on the host) and real world.gd _host_snapshot (delta snapshots for 2 joiners at
## different acks over 30 ticks), send() recorded. Prints every message's type/length and one sha256 over all of them. Fiction: a video game.
## Run the same file on two trees with the same env: equal SNAPBYTES sha = equal bytes. Red: REACH_NET_CONTROL=nodelta must change the sha.
extends SceneTree

const RS := preload("res://tests/v70offident/rec_session.gd")
const RW := preload("res://tests/v70offident/rec_world.gd")
const C := preload("res://fps/v67/net/codec.gd")


func _rec(i: int, t: int) -> PackedInt32Array:
	var p := Vector3(10.0 * i + 0.25 * t, 1.5 + 0.01 * i, -3.0 * i + 0.5 * t * (i % 3))
	var v := Vector3(0.25 * (i % 4), 0.0, -0.5 * (i % 2))
	return C.make(p, 0.05 * i + 0.01 * t, 0.02 * (i % 5), v, 100.0 - (t * i) % 37, float(i % 2) * 50.0, C.F_ALIVE | (C.F_CROUCH if (i + t) % 7 == 0 else 0))


func _initialize() -> void:
	var lines: PackedStringArray = []
	var ctx := HashingContext.new()
	ctx.start(HashingContext.HASH_SHA256)
	# joiner HELLO
	var sj = RS.new()
	sj.role = "join"
	sj.my_name = "Friend"
	sj.peer = ENetMultiplayerPeer.new()   # never connected: get_peer() is null, so no ENet tuning; HELLO is built and recorded
	root.add_child(sj)
	sj._on_peer_connected(1)
	# host: HELLO from two machines with the same name, then a chat line
	var sh = RS.new()
	sh.role = "host"
	sh.host_name = "Host"
	root.add_child(sh)
	for pid in [7, 9]:
		var b := StreamPeerBuffer.new()
		b.data_array = (sj.sent[0][3] as PackedByteArray)
		b.seek(1)
		sh._dispatch(pid, int((sj.sent[0][3] as PackedByteArray)[0]), b)
	# world snapshots: 40 things, a few appear / vanish over 30 ticks
	var w = RW.new()
	w.role = "host"
	w.session = sh
	for t in 30:
		var d := {}
		for i in 40:
			if (i == 33 and t > 12) or (i == 37 and t < 6):
				continue
			d[100 + i] = _rec(i, t if i % 3 != 0 else 0)
		d[1] = _rec(99, t)
		d[2] = _rec(98, t)
		w.fixed.append(d)
	w.remotes = {7: {"net_id": 2, "acked": 0, "last_seq": 0}, 9: {"net_id": 3, "acked": 0, "last_seq": 0}}
	var n0: int = sh.sent.size()
	for t in 30:
		w.tick_n = t
		w.clock = 5000 + 50 * t
		w._host_snapshot()
		w.remotes[7].acked = w.snap_seq - 1 if t % 5 != 4 else w.snap_seq - 3   # joiner 7 acks the last but one (sometimes older)
		w.remotes[9].acked = 0 if t < 3 else w.snap_seq - 2
		w.remotes[7].last_seq = t * 2
		w.remotes[9].last_seq = t * 3
	for src in [["join", sj.sent], ["host", sh.sent]]:
		for m in src[1]:
			var by: PackedByteArray = m[3]
			ctx.update(by)
			lines.append("%s to=%d ch=%d rel=%s type=%d len=%d sha=%s" % [src[0], m[0], m[1], str(m[2]), by[0] if by.size() > 0 else -1, by.size(), by.hex_encode().sha256_text().substr(0, 12)])
	var out := OS.get_environment("SNAPBYTES_OUT")
	if out != "":
		var f := FileAccess.open(out, FileAccess.WRITE)
		f.store_string("\n".join(lines) + "\n")
		f.close()
	print("SNAPBYTES msgs=%d snaps=%d sha=%s" % [lines.size(), sh.sent.size() - n0, ctx.finish().hex_encode()])
	quit(0)
