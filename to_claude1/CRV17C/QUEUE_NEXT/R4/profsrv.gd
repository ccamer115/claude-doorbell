## R4 C++ SCOUT debugger server: listens on --port (6077), takes one game connection (godot --remote-debug tcp://127.0.0.1:<port>), answers
## any break with "continue" (a script error must not stall the fight), keeps the script-function signatures and the profiler's accumulated
## table ("servers:profile_total"), and writes --out (TSV: self_ms, total_ms, calls, function) sorted by self time. Counts per-frame script ms.
##   godot --headless --script res://tests/v70cppscout/profsrv.gd -- --port=6077 --out=/tmp/prof.tsv
## Measuring only. Fiction: a video game.
extends SceneTree

var port := 6077
var out := "/tmp/prof.tsv"
var srv := TCPServer.new()
var peer: StreamPeerTCP = null
var buf := PackedByteArray()
var tid := 0
var sigs := {}
var total_got := false
var frames := 0
var script_s := 0.0
var frame_s := 0.0
var phys_s := 0.0
var proc_s := 0.0
var idle := 0
var wait_s := 120.0   ## --wait=S: no game connection after S seconds = FAIL (the red: run without --remote-debug)


func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		var s := String(a)
		if s.begins_with("--port="): port = int(s.substr(7))
		elif s.begins_with("--out="): out = s.substr(6)
		elif s.begins_with("--wait="): wait_s = float(s.substr(7))
	var e := srv.listen(port, "127.0.0.1")
	print("PROFSRV listen %d -> %s" % [port, error_string(e)])
	create_timer(wait_s).timeout.connect(func():
		if peer == null:
			print("PROFSRV FAIL no game connected in %.0f s" % wait_s)
			quit(1))
	create_timer(3600.0).timeout.connect(func(): print("PROFSRV FAIL watchdog"); quit(3))


func _process(_dt: float) -> bool:
	if peer == null:
		if srv.is_connection_available():
			peer = srv.take_connection()
			peer.set_no_delay(true)
			print("PROFSRV game connected")
		return false
	peer.poll()
	var st := peer.get_status()
	var avail := peer.get_available_bytes()
	if avail > 0:
		var r := peer.get_data(avail)
		buf.append_array(r[1])
		idle = 0
	elif st != StreamPeerTCP.STATUS_CONNECTED:
		idle += 1
		if idle > 30:
			_write()
			quit(0 if total_got else 1)
	while buf.size() >= 4:
		var sz := buf.decode_u32(0)
		if buf.size() < 4 + sz:
			break
		var msg = bytes_to_var(buf.slice(4, 4 + sz))
		buf = buf.slice(4 + sz)
		_on_msg(msg)
	return false


func _send(m: String, data: Array) -> void:
	var b := var_to_bytes([m, tid, data])
	var hdr := PackedByteArray()
	hdr.resize(4)
	hdr.encode_u32(0, b.size())
	peer.put_data(hdr + b)


func _on_msg(msg) -> void:
	if not (msg is Array) or (msg as Array).size() < 3:
		return
	var name := String(msg[0])
	tid = int(msg[1])
	var data: Array = msg[2]
	match name:
		"debug_enter":
			_send("continue", [])
		"servers:function_signature":
			sigs[int(data[1])] = String(data[0])
		"servers:profile_frame":
			_frame(data, false)
		"servers:profile_total":
			_frame(data, true)


## ServersProfilerFrame.serialize(): frame_number, frame_time, process_time, physics_time, physics_frame_time, script_time,
## servers.size(), per server (name, 2*nfuncs, name/time pairs), then 5*nfuncs, per function (sig_id, call_count, self, total, internal).
func _frame(a: Array, final: bool) -> void:
	var i := 0
	i += 1
	var ft := float(a[1]); var pt := float(a[2]); var ph := float(a[3])
	var sct := float(a[5])
	i = 6
	var ns := int(a[i]); i += 1
	for k in ns:
		i += 1
		var nf := int(a[i]); i += 1
		i += nf
	var nfun := int(a[i]) / 5; i += 1
	if not final:
		frames += 1
		frame_s += ft; proc_s += pt; phys_s += ph; script_s += sct
		return
	total_got = true
	var rows: Array = []
	for k in nfun:
		var sid := int(a[i]); var calls := int(a[i + 1]); var self_t := float(a[i + 2]); var tot := float(a[i + 3])
		i += 5
		rows.append([self_t, tot, calls, String(sigs.get(sid, "sig%d" % sid))])
	rows.sort_custom(func(x, y): return x[0] > y[0])
	var f := FileAccess.open(out, FileAccess.WRITE)
	f.store_line("# frames %d  frame_ms_avg %.3f  process_ms_avg %.3f  physics_ms_avg %.3f  script_ms_avg(top funcs self) %.3f" % [frames, 1000.0 * frame_s / maxi(frames, 1), 1000.0 * proc_s / maxi(frames, 1), 1000.0 * phys_s / maxi(frames, 1), 1000.0 * script_s / maxi(frames, 1)])
	f.store_line("self_ms\ttotal_ms\tcalls\tfunction")
	for r in rows:
		f.store_line("%.3f\t%.3f\t%d\t%s" % [1000.0 * float(r[0]), 1000.0 * float(r[1]), int(r[2]), r[3]])
	f.close()
	print("PROFSRV PASS total table %d functions, %d frames -> %s" % [rows.size(), frames, out])


func _write() -> void:
	if not total_got:
		print("PROFSRV FAIL no profile_total (frames %d, sigs %d)" % [frames, sigs.size()])
