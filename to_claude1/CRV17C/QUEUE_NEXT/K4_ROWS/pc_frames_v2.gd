## V70 FLYINFOG PC frame/memory row (C22, v2 K4_ROWS 15 Dec): the real game's survival fly-in, WINDOWED, every frame's wall time and draw calls,
## static memory. Arms by env REACH_FLYINFOG_V70.   godot --path . --script res://tests/v70flyinfog/pc_frames.gd -- --row=high
## v2 (FLYINALT moved the start from 7,000 m world to 4,105 m over the ground; the v1 row then failed its own "box top" check, and on the PC both arms
## hit the same draw max because the 30 s window never left the top band, where the ON tile rule adds no chunks):
##   1. waits for the load screen to lift (its screen's "lifted"; the DesLoadV66 node itself stays) and the craft to fly (> 1 m per tick for 30
##      ticks), cap 300 s wall (env FLYINFOG_LIFT_WAIT_S): v1 started its 30 s window right after the unpause, so on the PC it timed mostly the
##      load screen (in the cloud the screen lifted 125 s in, at the very end of v1's window);
##   2. flies the whole descent hands off with the nose held where the start left it (the FLYINALT entry rule), from the start down to 600 m over the
##      ground (cap 90 s), so the low bands, where ON swaps tiles to chunks out to tile_near_m and OFF only under 2,500 m, are in the row;
##   3. prints one FLYINFOG-BAND line per height band (over-ground metres) and the overall FLYINFOG-FRAMES line (same format as v1). Each band also
##      counts the GROUND draws (terrain_view tiles + chunks shown + the ring): the part this switch changes, so the arms differ there even when the
##      whole-scene draw count is ruled by the base, soldiers and effects (v1 on the PC: 3,654 both arms).
## Prints  FLYINFOG-BAND arm=<a> band=<lo>-<hi> frames N p50 A p95 B ms; draws p50 C max D; ground p50 E max F
##         FLYINFOG-FRAMES arm=<on|off> frames N mean M p50 A p95 B p99 C worst D ms; draws p50 E max F; static_mb G; objects H
##         RI-FLYIN-HIGH: PASS|FAIL ...   (PASS = reached 600 m over the ground with no position jumps and no crash)
## Fiction: a video game.
extends "res://tests/v69flyin/ri_flyin.gd"

const BANDS := [[3000.0, 99999.0], [2000.0, 3000.0], [1000.0, 2000.0], [600.0, 1000.0]]
var _ms: Array = []
var _dr: Array = []
var _bms: Array = [[], [], [], []]
var _bdr: Array = [[], [], [], []]
var _bgr: Array = [[], [], [], []]   ## ground draws: terrain_view tiles + chunks shown (+ the ring): the part of the frame this switch changes
var _tv = null
var _t0 := 0
var _mem_peak := 0.0
var _rec := false
var _unpauses := 0


## a windowed game that loses focus opens its Esc menu and pauses the tree (seen in the cloud right after the unpause): a hands-off row unpauses it
func _keep_unpaused() -> void:
	if bool(game.get("paused")) or paused:
		load(UNPAUSE).unpause(game)
		_unpauses += 1


func _band(a: float) -> int:
	for i in BANDS.size():
		if a >= float(BANDS[i][0]) and a < float(BANDS[i][1]):
			return i
	return -1


func _find_tv(n: Node):
	var sc = n.get_script()
	if sc != null and String((sc as Script).resource_path).ends_with("fps/v66/desert/terrain_view.gd"):
		return n
	for c in n.get_children():
		var r = _find_tv(c)
		if r != null:
			return r
	return null


func _ground() -> int:
	if _tv == null or not is_instance_valid(_tv):
		_tv = _find_tv(root)
		if _tv == null:
			return -1
	var g := 0
	for t in _tv.get("tiles"):
		g += 1 if (t as Node3D).is_visible_in_tree() else 0
	for c in _tv.get("chunks"):
		g += 1 if (c as Node3D).is_visible_in_tree() else 0
	var ring = _tv.get("ring")
	if ring != null and is_instance_valid(ring) and (ring as Node3D).is_visible_in_tree():
		g += 1
	return g


func _process(_delta: float) -> bool:
	var now := Time.get_ticks_usec()
	if _t0 > 0 and _rec and craft != null and is_instance_valid(craft):
		var ms := float(now - _t0) / 1000.0
		var dr := int(RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME))
		_ms.append(ms)
		_dr.append(dr)
		var b := _band(agl())
		if b >= 0:
			_bms[b].append(ms)
			_bdr[b].append(dr)
			_bgr[b].append(_ground())
		_mem_peak = maxf(_mem_peak, float(Performance.get_monitor(Performance.MEMORY_STATIC)) / 1048576.0)
	_t0 = now
	return false


## the load screen node stays in the tree after it lifts: read its screen's "lifted" (as world.gd _loaded_here does)
func _lifted() -> bool:
	var dl = root.find_child("DesLoadV66", true, false)
	if dl == null:
		return true
	var sc = dl.get("screen")
	return sc == null or not is_instance_valid(sc) or bool(sc.get("lifted"))


func _row_high() -> void:
	_where = "high-wait"
	var t0 := Time.get_ticks_msec()
	var cap_ms := int(OS.get_environment("FLYINFOG_LIFT_WAIT_S")) * 1000 if OS.get_environment("FLYINFOG_LIFT_WAIT_S") != "" else 300000
	var moving := 0
	var prev: Vector3 = craft.global_position
	while Time.get_ticks_msec() - t0 < cap_ms and moving < 30:
		_keep_unpaused()
		await physics_frame
		if not is_instance_valid(craft):
			break
		var p: Vector3 = craft.global_position
		moving = moving + 1 if _lifted() and p.distance_to(prev) > 1.0 else 0
		prev = p
	var w := float(Time.get_ticks_msec() - t0) / 1000.0
	if moving < 30:
		_finish("FAIL", "the craft never flew after the load screen (%.0f s waited, load screen %s)" % [w, "lifted" if _lifted() else "up"])
		return
	_where = "high"
	var a0 := agl()
	var b: Basis = craft.global_basis
	var jumps := 0
	var k := 0
	prev = craft.global_position
	_rec = true
	while k < 60 * 90 and is_instance_valid(craft) and seated() and agl() > 600.0 and String(craft.crash_state) == "":
		craft.global_basis = b   # hands off: the nose stays where the start left it (FLYINALT entry rule)
		_keep_unpaused()
		await physics_frame
		k += 1
		var p: Vector3 = craft.global_position
		if p.distance_to(prev) > 20.0:
			jumps += 1
		prev = p
	_rec = false
	var crashed := not is_instance_valid(craft) or String(craft.crash_state) != ""
	var a1 := agl() if is_instance_valid(craft) else -1.0
	var fails: PackedStringArray = []
	if crashed: fails.append("crashed")
	if a1 > 600.0: fails.append("still %.0f m up after %.0f s" % [a1, k / 60.0])
	if jumps > 0: fails.append("%d position jumps" % jumps)
	if not crashed and not seated(): fails.append("not seated")
	_finish("PASS" if fails.is_empty() else "FAIL", "waited %.1f s (wall) for the load screen + flight; from %.0f m to %.0f m over the ground in %.1f s, jumps %d, unpauses %d" % [w, a0, a1, k / 60.0, jumps, _unpauses] + ("" if fails.is_empty() else " | " + "; ".join(fails)))


func _q(arr: Array, q: float) -> float:
	if arr.is_empty():
		return 0.0
	var a := arr.duplicate()
	a.sort()
	return float(a[clampi(int(q * float(a.size() - 1)), 0, a.size() - 1)])


func _finish(verdict: String, text: String) -> void:
	if not done:
		var arm := "on" if load("res://fps/v70/flyinfog/flyinfog.gd").on() else "off"
		for i in BANDS.size():
			print("FLYINFOG-BAND arm=%s band=%d-%d frames %d p50 %.2f p95 %.2f ms; draws p50 %d max %d; ground p50 %d max %d" % [arm, int(BANDS[i][0]), mini(int(BANDS[i][1]), 9999), _bms[i].size(),
				_q(_bms[i], 0.5), _q(_bms[i], 0.95), int(_q(_bdr[i], 0.5)), int(_q(_bdr[i], 1.0)), int(_q(_bgr[i], 0.5)), int(_q(_bgr[i], 1.0))])
		var n := _ms.size()
		var mean := 0.0
		for v in _ms:
			mean += float(v)
		mean /= float(maxi(1, n))
		print("FLYINFOG-FRAMES arm=%s frames %d mean %.2f p50 %.2f p95 %.2f p99 %.2f worst %.2f ms; draws p50 %d max %d; static_mb %.0f; objects %d" % [
			arm, n, mean, _q(_ms, 0.5), _q(_ms, 0.95), _q(_ms, 0.99), _q(_ms, 1.0), int(_q(_dr, 0.5)), int(_q(_dr, 1.0)), _mem_peak, int(Performance.get_monitor(Performance.OBJECT_COUNT))])
	super._finish(verdict, text)
