## V68 FIRETIME gauge (Costa 10 Dec: "the tank shot is a little delayed; the sound from when it exits the barrel should match when it actually exits"). Fiction: a video game.
## Seats the player in each shell-gun vehicle, calls the gun's own _fire() on a physics tick, and logs per frame: the trigger, the shell launch (shots_fired),
## the package's muzzle flash showing, the barrel's recoil, and every voice that starts (file, what it is, and the file's own attack: ms to its first loud sample).
extends SceneTree

const RI := preload("res://tools/realinput/ri.gd")
const UNPAUSE := "res://tests/v66common/unpause_v66.gd"
var game
var seen := {}
var cap: AudioEffectCapture = null
var fails := 0
var leads := {}   # vehicle id -> [playback position s of its package fire voices at launch]

func _env(k: String, d: String) -> String:
	var v := OS.get_environment(k).strip_edges()
	return v if v != "" else d

func _initialize() -> void:
	root.size = Vector2i(1600, 900)
	print("FTPROBE audio: driver %s mix %d Hz output_latency %.1f ms (setting %s ms)" % [AudioServer.get_driver_name() if AudioServer.has_method("get_driver_name") else "?", AudioServer.get_mix_rate(), AudioServer.get_output_latency() * 1000.0, str(ProjectSettings.get_setting("audio/driver/output_latency", "?"))])
	cap = AudioEffectCapture.new()
	cap.buffer_length = 2.0
	AudioServer.add_bus_effect(0, cap)
	game = (load("res://fps/scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(game)
	create_timer(float(_env("FT_WATCHDOG_S", "400"))).timeout.connect(func(): print("FTPROBE: FAIL WATCHDOG"); quit(3))
	_run.call_deferred()

func _players() -> Array:
	return root.find_children("*", "AudioStreamPlayer3D", true, false) + root.find_children("*", "AudioStreamPlayer", true, false)

func _snap() -> void:
	seen.clear()
	for p in _players():
		seen[p.get_instance_id()] = [bool(p.playing), p.stream]

func _started() -> Array:
	var out: Array = []
	for p in _players():
		if bool(p.playing):
			var w = seen.get(p.get_instance_id())
			if w == null or not bool(w[0]) or w[1] != p.stream:
				out.append(p)
	return out

## ms from the start of the file to its first sample within 20 dB of its peak (16-bit PCM only), -1 unknown
func _attack_ms(st: AudioStream) -> float:
	if not (st is AudioStreamWAV):
		return -1.0
	var w := st as AudioStreamWAV
	if w.format != AudioStreamWAV.FORMAT_16_BITS:
		return -1.0
	var d := w.data
	var ch := 2 if w.stereo else 1
	var n := d.size() / 2
	var pk := 0
	for i in range(0, n, 1):
		pk = maxi(pk, absi(d.decode_s16(i * 2)))
	var th := pk / 10
	for i in range(0, n, 1):
		if absi(d.decode_s16(i * 2)) >= th:
			return float(i / ch) * 1000.0 / float(w.mix_rate)
	return -1.0

func _flash_visible() -> bool:
	var h = root.get_viewport().get_node_or_null("Vfx2Host")
	if h == null:
		return false
	for n in h.find_children("*", "MeshInstance3D", true, false):
		if (n as Node3D).is_visible_in_tree() and String(n.name).to_lower().contains("flash"):
			return true
	return false

func _run() -> void:
	var f := 0
	while f < 1500:
		await process_frame
		f += 1
	if ResourceLoader.exists(UNPAUSE):
		load(UNPAUSE).unpause(game)
	await RI.frames(self, 120)
	var want := _env("FT_VEH", "grizzly,scorpion").split(",")
	var pool: Array = []
	if game.get("veh58") != null:
		pool += game.veh58
	pool += game.vehicles
	for id in want:
		var v = null
		for c in pool:
			if c != null and is_instance_valid(c) and str(c.get("actor_id")) == id:
				v = c
		if v == null:
			print("FTPROBE %s: not in the world" % id)
			continue
		if game.possession.seat != null:
			game.possession.exit_vehicle()
			await RI.frames(self, 60)
		game.player.global_position = (v as Node3D).to_global(v.board_anchor) + Vector3.UP * 0.5
		await RI.frames(self, 30)
		game.possession.enter(v, false)
		await RI.frames(self, 120)
		if ResourceLoader.exists(UNPAUSE):
			load(UNPAUSE).unpause(game)
		print("FTPROBE %s seated %s" % [id, str(game.possession.seat == v)])
		for shot in 3:
			await RI.frames(self, 150)
			_snap()
			var s0 := int(v.shots_fired)
			var t0 := Time.get_ticks_usec()
			var pf0 := Engine.get_physics_frames()
			var rf0 := Engine.get_process_frames()
			cap.clear_buffer()
			var heard: Array = []   # [ms since click when the chunk was read, peak dBFS of the chunk, frames]
			var log: Array = []
			var launch_us := -1
			var fired := false
			var flash := false
			await physics_frame
			t0 = Time.get_ticks_usec()
			v._fire()   # the gun's own fire (what LMB reaches once the barrel is ready); the click-to-fire gate is gameplay, not the sound path
			for k in 100:
				if k > 0:
					await process_frame
				var tag := "+%5.1f ms rf %d pf %d" % [float(Time.get_ticks_usec() - t0) / 1000.0, Engine.get_process_frames() - rf0, Engine.get_physics_frames() - pf0]
				if not fired and int(v.shots_fired) > s0:
					fired = true
					launch_us = Time.get_ticks_usec()
					log.append("%s LAUNCH shots_fired %d (time to next mix %.1f ms)" % [tag, v.shots_fired, AudioServer.get_time_to_next_mix() * 1000.0])
				if not flash and _flash_visible():
					flash = true
					log.append("%s FLASH visible" % tag)
				for p in _started():
					if p.stream != null:
						log.append("%s VOICE %s %s vol %.1f attack %.1f ms starts at %.1f ms (%s)" % [tag, p.get_class(), String(p.stream.resource_path).get_file(), float(p.volume_db), _attack_ms(p.stream), float(p.get_playback_position()) * 1000.0, str(p.get_path()).right(48)])
						if k == 0 and str(p.get_path()).contains("Vfx2Host") and String(p.stream.resource_path).get_file() in ["fire.tres", "far.tres"]:
							if not leads.has(id):
								leads[id] = []
							(leads[id] as Array).append(float(p.get_playback_position()))
				_snap()
				var nf := cap.get_frames_available()
				if nf > 0:
					var buf := cap.get_buffer(nf)
					var pk := 0.0
					var first_loud := -1
					for i in buf.size():
						var a := maxf(absf(buf[i].x), absf(buf[i].y))
						pk = maxf(pk, a)
						if first_loud < 0 and a > 0.1:
							first_loud = i
					var since := (float(Time.get_ticks_usec() - launch_us) / 1000.0) if launch_us >= 0 else -1.0
					heard.append("%s mixed %d frames peak %.1f dBFS first>-20dB at sample %d (read %.1f ms after launch)" % [tag, nf, linear_to_db(maxf(pk, 1e-6)), first_loud, since])
					if launch_us >= 0 and first_loud >= 0 and not log.any(func(x): return String(x).contains("HEARD")):
						log.append("%s HEARD first loud sample in the master mix: chunk read %.1f ms after launch, sample %d of %d; + driver output latency %.1f ms" % [tag, since, first_loud, nf, AudioServer.get_output_latency() * 1000.0])
			print("FTPROBE %s shot %d:" % [id, shot])
			if _env("FT_MIXLOG", "0") == "1":
				for l in heard.slice(0, 16):
					print("   MIX " + l)
			for l in log:
				print("   " + l)
	if _env("FT_GATE", "0") == "1":   # V68 FIRETIME gate: your own tank's package boom starts past its lead-in (arm REACH_FIRETIME_V68=on; red =off)
		for id in want:
			var arr: Array = leads.get(id, [])
			var lo := 9.0
			for x in arr:
				lo = minf(lo, float(x))
			var ok: bool = not arr.is_empty() and lo >= float(_env("FT_LEAD_MIN_MS", "9")) / 1000.0
			print("FT-%s-LEAD: %s (package fire voices %d, earliest start %.1f ms, bar %s ms)" % [id, "PASS" if ok else "FAIL", arr.size(), (lo if not arr.is_empty() else -1.0) * 1000.0, _env("FT_LEAD_MIN_MS", "9")])
			if not ok:
				fails += 1
		print("FTPROBE: %s (%d bad)" % ["PASS" if fails == 0 else "FAIL", fails])
		quit(0 if fails == 0 else 1)
		return
	print("FTPROBE: DONE")
	quit(0)
