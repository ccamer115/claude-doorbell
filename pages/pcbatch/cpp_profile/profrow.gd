## PROFROW (P07, Claude2 cloud, 1 Dec 2026): plays a TESTS row hands-off for the GDPROF profiler (tools/gdprof.py). Fiction: a video game. Test code only.
## Loads the row, waits for control, unpauses (the helper), then lets it play PROF_PLAY_S seconds and quits. Nothing else is touched.
##   python tools/gdprof.py --port 6007 --start-s 30 --secs 30 --out gdprof_G1.txt   (first; --start-s counts from the game connecting:
##                                                                                     set it past the load; PROFROW prints when control is in)
##   godot --path . --remote-debug tcp://127.0.0.1:6007 --script res://tests/v66prof/profrow.gd
## Env: PROF_ROW v66_desert_play_medium   PROF_ENV "K=v;K2=v" (over the row)   PROF_PLAY_S 150
## RED CONTROL PROF_CONTROL=burn: a node named ProfBurnControl burns 5 ms in every _process; the profiler's list must show
##   profrow.gd ... BurnControl._process at about 5 ms per frame near the top (else the profiler reads nothing real).
extends SceneTree

const UNPAUSE := "res://tests/v66common/unpause_v66.gd"
const LOADSCREEN := "res://client/v60/loadscreen/loadscreen.gd"

var game


class BurnControl:
	extends Node
	func _process(_dt: float) -> void:
		var t := Time.get_ticks_usec()
		while Time.get_ticks_usec() - t < 5000:
			pass


func _initialize() -> void:
	var menu = JSON.parse_string(FileAccess.get_file_as_string("res://data/ui/tests_menu_v59.json"))
	var row: Dictionary = _row(menu, _env("PROF_ROW", "v66_desert_play_medium"))
	if row.is_empty():
		print("PROFROW FAIL: no TESTS row")
		quit(1)
		return
	var env: Dictionary = row.get("env", {})
	for k in env:
		if OS.get_environment(k) == "":
			OS.set_environment(k, str(env[k]))
	for kv in _env("PROF_ENV", "").split(";", false):
		var p := kv.split("=", true, 1)
		if p.size() == 2:
			OS.set_environment(p[0].strip_edges(), p[1].strip_edges())
	print("PROFROW row %s + PROF_ENV '%s'; control '%s'" % [_env("PROF_ROW", "v66_desert_play_medium"), _env("PROF_ENV", ""), _env("PROF_CONTROL", "")])
	root.size = Vector2i(1600, 900)
	game = (load(String(row.get("scene", "res://fps/scenes/main.tscn"))) as PackedScene).instantiate()
	root.add_child(game)
	_run.call_deferred()


func _env(k: String, d: String) -> String:
	var v := OS.get_environment(k).strip_edges()
	return v if v != "" else d


func _row(o, id: String) -> Dictionary:
	if o is Dictionary:
		if String(o.get("id", "")) == id and o.has("env"):
			return o
		for v in o.values():
			var r: Dictionary = _row(v, id)
			if not r.is_empty():
				return r
	elif o is Array:
		for v in o:
			var r2: Dictionary = _row(v, id)
			if not r2.is_empty():
				return r2
	return {}


func _wait_ready() -> void:
	var calm := 0
	var f := 0
	var LS = load(LOADSCREEN) if ResourceLoader.exists(LOADSCREEN) else null
	var W = load("res://fps/v66/wfxwarm/warm.gd") if ResourceLoader.exists("res://fps/v66/wfxwarm/warm.gd") else null
	var t0 := Time.get_ticks_msec()
	while f < 15000:
		var a := Time.get_ticks_usec()
		await process_frame
		f += 1
		var ms := float(Time.get_ticks_usec() - a) / 1000.0
		var ls_done: bool = LS == null or not LS.active()
		var dl = root.find_child("DesLoadV66", true, false)
		var dl_done: bool = dl == null or not (dl as Node).is_processing()
		var dw = root.find_child("DesWarm", true, false)
		var dw_done: bool = dw == null or bool(dw.get("done"))
		var wfx_done: bool = W == null or not W.on() or bool(W.done)
		calm = calm + 1 if (ms < 40.0 and ls_done and dl_done and dw_done and wfx_done) else 0
		if f > 300 and calm >= 60:
			break
	print("PROFROW ready after %d frames, %.1f s" % [f, float(Time.get_ticks_msec() - t0) / 1000.0])




func _run() -> void:
	var t0 := Time.get_ticks_msec()
	await _wait_ready()
	if ResourceLoader.exists(UNPAUSE):
		load(UNPAUSE).unpause(game)
	if _env("PROF_CONTROL", "") == "burn":
		var b := BurnControl.new()
		b.name = "ProfBurnControl"
		game.add_child(b)
	var play := float(_env("PROF_PLAY_S", "150"))
	print("PROFROW control in at +%.0f s from start; playing %.0f s (set gdprof --start-s past this)" % [float(Time.get_ticks_msec() - t0) / 1000.0, play])
	var frames := 0
	var t1 := Time.get_ticks_msec()
	while float(Time.get_ticks_msec() - t1) / 1000.0 < play:
		await process_frame
		frames += 1
	print("PROFROW done: %d frames in %.0f s (%.1f fps), %d draws last frame" % [frames, play, frames / play, int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))])
	quit(0)
