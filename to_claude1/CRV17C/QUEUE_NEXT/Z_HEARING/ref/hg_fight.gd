## Z_HEARING gauge fight (heargrid_v70; the R4 / S4 200-soldier des_skirmish fight). Fiction: a video game.
## Seeded fight, n soldiers, headless --fixed-fps 60. Every tick of the window: each soldier's position, yaw, velocity, alive, health and its brain's
## belief count + alert time go into one SHA-256 (the fight digest). Prints HearGrid stats (queries, candidates, shadow misses) and feet() us/tick.
##   godot --headless --fixed-fps 60 --path . --script res://tests/v70heargrid/hg_fight.gd -- --n=200 --warm=5 --secs=20 [--shadow]
## run.sh runs it with heargrid on and off and compares the digests (HEAR-SAME).
extends SceneTree

const Host := preload("res://fps/v66/desert/desert_host.gd")
const Dir := preload("res://fps/merge02/director.gd")
const Terrain := preload("res://sim/v66/desert/terrain.gd")
const HG := preload("res://fps/v70/heargrid/heargrid.gd")

var n := 200
var secs := 60.0
var warm := 10.0
var close_m := 140.0
var far_q := 2
var prof := false
var d: Node3D


func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		var s := String(a)
		if s.begins_with("--n="): n = int(s.substr(4))
		elif s.begins_with("--secs="): secs = float(s.substr(7))
		elif s.begins_with("--warm="): warm = float(s.substr(7))
		elif s.begins_with("--close="): close_m = float(s.substr(8))
		elif s == "--prof": prof = true
		elif s == "--shadow": HG.shadow = true
	seed(2)
	create_timer(3000.0).timeout.connect(func(): print("HGFIGHT FAIL watchdog"); quit(3))
	_run.call_deferred()


func _p(pois: Dictionary, k: String) -> Vector3:
	var v = pois.get(k, Vector3.ZERO)
	if v is Vector3:
		return v
	if v is Dictionary:   # pois rows can be {x, z} dictionaries
		return Vector3(float(v.get("x", 0.0)), float(v.get("y", 0.0)), float(v.get("z", 0.0)))
	return Vector3(float(v[0]), float(v[1]) if v.size() > 2 else 0.0, float(v[v.size() - 1]))


func _timers() -> Dictionary:
	var o := {}
	for k in ["t_squads_us", "t_soldiers_us", "t_relax_us", "t_bolts_us", "step_us_sum"]:
		o[k] = float((d.stats as Dictionary).get(k, 0))
	return o


func _run() -> void:
	var host := Host.new()
	root.add_child(host)
	d = Dir.new()
	host.add_child(d)
	d.setup(host)
	for i in 3:
		await physics_frame
	d.ensure_nav()
	var pois: Dictionary = Terrain.pois()
	var fb := _p(pois, "firebase_anvil")
	var ki := fb + Vector3(close_m, 0, 0)
	var squads := maxi(2, int(ceil(n / 6.0)))
	var made := 0
	for q in squads:
		var unsc := q % 2 == 0
		var start := fb if unsc else ki
		var goal := ki if unsc else fb
		if q >= squads - far_q:
			start = _p(pois, "pelican_wreck") + Vector3(0, 0, 30.0 * float(q % 2))
			goal = _p(pois, "relic_alpha")
		var off := Vector3(float(floori(q / 2.0)) * 18.0 - 30.0, 0, (12.0 if unsc else -12.0))
		var sid := ("u%d" if unsc else "c%d") % q
		for k in 6:
			if made >= n:
				break
			var t: String = "unsc_marine" if unsc else (["cov_elite", "cov_grunt", "cov_jackal", "cov_grunt", "cov_jackal", "cov_grunt"][k])
			var gun: String = "assault_rifle" if unsc else ("plasma_rifle" if t != "cov_jackal" else "carbine")
			var p: Vector3 = start + off + Vector3((k % 3) * 2.5, 0, floori(k / 3.0) * 2.5)
			p.y = Terrain.height_at(p.x, p.z) + 0.05
			var s = d.spawn(t, gun, p, 0.0, sid, k == 0)
			if s != null:
				made += 1
				if unsc:
					s.brain.post = goal + off + Vector3((k % 3) * 2.5, 0, floori(k / 3.0) * 2.5)
		if d.squads.has(sid):
			d.squads[sid].goal = goal + off
	for i in int(warm * 60.0):
		await physics_frame
	var t0 := _timers()
	var alive0 := _alive()
	var w0 := Time.get_ticks_usec()
	var dbg := EngineDebugger.is_active()
	if dbg:
		EngineDebugger.profiler_enable("servers", true, [400, false])
	var ticks := int(secs * 60.0)
	var hc := HashingContext.new()
	hc.start(HashingContext.HASH_SHA256)
	HG.prof = true
	HG.stats["loop_us"] = 0
	var hs0: Dictionary = HG.stats.duplicate()
	for i in ticks:
		await physics_frame
		var row := PackedFloat64Array()
		for s in d.soldiers:
			if not is_instance_valid(s):
				continue
			var p: Vector3 = s.global_position
			var v: Vector3 = s.velocity
			var br = s.get("brain")
			row.append_array([p.x, p.y, p.z, s.rotation.y, v.x, v.y, v.z, 1.0 if s.alive else 0.0, float(s.hp), float((br.beliefs as Dictionary).size()) if br != null else -1.0, float(br.alert_until) if br != null else -1.0])
		hc.update(row.to_byte_array())
	var digest := hc.finish().hex_encode()
	HG.prof = false
	if dbg:
		EngineDebugger.profiler_enable("servers", false)
	var wall_ms := float(Time.get_ticks_usec() - w0) / 1000.0
	var t1 := _timers()
	var parts := PackedStringArray()
	for k in t1:
		parts.append("%s=%.3f" % [String(k).trim_prefix("t_").trim_suffix("_us"), (t1[k] - t0[k]) / 1000.0 / ticks])
	print("SCOUT n=%d spawned=%d alive=%d->%d ticks=%d wall_ms_per_tick=%.3f debugger=%s kills=%d shots=%d" % [n, made, alive0, _alive(), ticks, wall_ms / ticks, dbg, int(d.stats.kills), int(d.stats.shots)])
	print("SCOUT director ms/tick " + " ".join(parts))
	var hs := {}
	for k in HG.stats:
		if k != "miss_why":
			hs[k] = int(HG.stats[k]) - int(hs0[k])
	print("HGFIGHT digest=%s heargrid=%s queries=%d cand_per_query=%.1f always=%d builds=%d shadow_miss=%d feet_ms_per_tick=%.3f" % [digest, str(HG.on()), hs.queries,
		float(hs.cand) / maxf(1.0, float(hs.queries)), hs.always, hs.builds, hs.shadow_miss, float(hs.us) / 1000.0 / ticks])
	print("HGFIGHT loop_ms_per_tick=%.3f build_ms_per_tick=%.3f miss_why=%s" % [float(hs.loop_us) / 1000.0 / ticks, float(hs.build_us) / 1000.0 / ticks, str(HG.stats.miss_why)])
	print("HGFIGHT done")
	quit(0)


func _alive() -> int:
	var c := 0
	for s in d.soldiers:
		if is_instance_valid(s) and bool(s.alive):
			c += 1
	return c
