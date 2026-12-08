## V68 TRBSCREENS gauge (Claude2 L0, 7 Dec 2026; weapons and ramp arms: TRB_E2_SCREENS_c, Claude2 cloud thread, 8 Dec 2026). Fiction: a video game. Headless, a few seconds:
##   godot --headless --path . -s tests/v68trbscreens/check_trbscreens.gd [-- --red=off|stale|noweapons|noramp]   (env REACH_FFX02_TREBUCHET_E2_V66=off = the switch-off red)
## A stand-in craft (the controller's own field names: actor_id, model, hull_hp; its VehSweepClips gear channel; enginedmg's "eng66" meta, hulldmg's "hull66" meta,
## the gun code's "vulguns_v66" meta and the ramp watch's "CraftW1" child, as those modules write them) carries the REAL E2 model (the swap row's scene).
## fps/v68/trbscreens/trbscreens.gd attach() binds the real driver; the gauge then scripts the game's state through its steps and reads back what the driver handed
## the shader (driver.sent), two frames after each change:
##   hull = hull_hp / data/v58 craft.hull_hp; display ENG L (sys.z, the pilot's left) = the game's ENGINE_R row; ENG R (sys.w) = ENGINE_L; gear (mov.w);
##   the magazine and heat slots (rockets, rockets_max, gun_ammo, gun_ammo_max, gun_heat) stay empty (-1) in every step: the Vulture has none of them;
##   salvo (ready in, reload time, missiles fired, bays open) and fired (rounds fired, RATE bar) are never "not known" once the gun code handles the craft: no dashes.
## Arm A: enginedmg (share-weighted hp/max per side), before the gun code has ticked (ready, nothing fired) and with no ramp watch (ramp not given).
## Arm B: hulldmg only (engines_out -> 0/1).
## Arm W: the weapons. W1 the gun code's first state; W2 the bay hatches opening; W3 a salvo away (2 missiles, the reload clock full); W4 the clock part run;
##        W5 1.5 s of gun fire at the gun's own rate, stepped at 60 a second (rounds counted, RATE bar up, the salvo back to ready); W6 1.5 s of silence (RATE bar down).
## Arm R: the ramp. R1 the watch there, ramp shut; R2 opening, the RAMP_OPEN clip part run (the value is the clip's own position); R3 open; R4 shutting (the clip
##        running backwards); R5 shut; R6 a watch whose model has no ramp clip (not given).
## PASS needs every read-back within 0.001 (the RATE bar within its gate).
## Reds (each must FAIL): --red=off (attach binds nothing), --red=stale (the feed stops after its first frame), --red=noweapons (the weapons feed left out),
## --red=noramp (the ramp feed left out), the E2 switch off by env (no driver).
extends SceneTree

const TS := preload("res://fps/v68/trbscreens/trbscreens.gd")
const L := preload("res://fps/v66/ffx02/loader.gd")
const TOL := 0.001
const DT := 1.0 / 60.0

var fails: Array = []
var lines: Array = []
var W := {}                 # the weapons state the displays must have been handed
var ramp_want := -1.0       # ... and the ramp (-1 = not given)


func _init() -> void:
	call_deferred("run")


func _stub(src: String) -> Object:
	var g := GDScript.new()
	g.source_code = src
	g.reload()
	return g.new()


func run() -> void:
	var red := ""
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--red="):
			red = a.substr(6)
	if OS.get_environment("REACH_FFX02_TREBUCHET_E2_V66") == "":
		OS.set_environment("REACH_FFX02_TREBUCHET_E2_V66", "on")
	if OS.get_environment("REACH_VULGUNS_V66") == "":
		OS.set_environment("REACH_VULGUNS_V66", "on")
	OS.set_environment("REACH_HULLDMG_V66", "off")
	L.reset()
	load("res://fps/v66/crash/loader.gd").reset()
	TS.control_off = red == "off"
	TS.control_stale = red == "stale"
	TS.control_noweapons = red == "noweapons"
	TS.control_noramp = red == "noramp"
	var sw := "E2 switch " + ("on" if L.e2() else "off")
	var hmax := float(load("res://fps/v58/loader.gd").value("craft", "hull_hp", 100.0))
	var VG := load("res://fps/v66/vulghost/vulguns.gd")

	var c: Node3D = _stub("extends Node3D\nvar actor_id := \"vulture\"\nvar model: Node3D = null\nvar hull_hp := 100.0\nvar landed := true\n")
	root.add_child(c)
	var mrow := L.model("vulture")
	var mpath := String(mrow.get("model", "res://assets/v66/ffx02/trebuchet_e2/trebuchet_e2_fps.tscn"))
	var mscene := load(mpath) as PackedScene
	if mscene == null:
		fails.append("the E2 swap scene did not load: %s" % mpath)
		_end(sw, red, 0.0, 0.0)
		return
	var m := mscene.instantiate() as Node3D
	c.add_child(m)
	c.model = m
	var clips: Node = _stub("extends Node\nvar chans: Array = [{\"kind\": \"mode\", \"v\": 0.0}, {\"kind\": \"gear\", \"b\": 1.0, \"v\": 1.0}]\n")
	clips.name = "VehSweepClips"
	c.add_child(clips)
	var xl := c.to_local((m.find_child("ENGINE_L", true, false) as Node3D).global_position).x
	var xr := c.to_local((m.find_child("ENGINE_R", true, false) as Node3D).global_position).x
	var engs := [
		{"id": "l1", "pos": Vector3(xl, 3, 1), "hp": 250.0, "max": 250.0, "share": 0.25, "out": false},
		{"id": "l2", "pos": Vector3(xl, 3, -4), "hp": 250.0, "max": 250.0, "share": 0.25, "out": false},
		{"id": "r1", "pos": Vector3(xr, 3, 1), "hp": 250.0, "max": 250.0, "share": 0.25, "out": false},
		{"id": "r2", "pos": Vector3(xr, 3, -4), "hp": 250.0, "max": 250.0, "share": 0.25, "out": false}]
	c.set_meta("eng66", {"engines": engs})
	var guns := bool(VG.handles(c))
	sw += " | guns " + ("on" if guns else "off")
	if not guns:
		fails.append("vulguns_v66 does not handle the stand-in craft, so the game gives no weapon state (turn vulguns_v66 on for this gauge)")
	var reload := float(VG.v("missile_cd_s"))
	var rate := float(VG.v("cannon_rate"))

	var feed = TS.attach(c)
	var drv: Node = c.get_node_or_null("TrbScreens")
	if feed == null or drv == null:
		var why: String = TS.why(c)
		fails.append("no driver bound (%s, red %s; why: %s)" % [sw, red if red != "" else "none", why if why != "" else "driver bind() refused the model"])
		_end(sw, red, xl, xr)
		return
	# before the gun code has ticked the craft: the state _st() would make, and no bays word yet
	W = {"salvo_ready_in": 0.0, "salvo_reload_s": reload, "missiles_fired": 0.0, "bays_open": -1.0, "rounds_fired": 0.0, "rate_bar": [0.0, 0.0]}
	# Arm A, enginedmg: [hull_hp, l1 hp, l2 hp, r1 hp, r2 hp, r2 out, gear] -> expected ENGINE_L (game row), ENGINE_R, hull, gear
	var steps := [
		[100.0, 250.0, 250.0, 250.0, 250.0, false, 1.0],
		[62.0, 87.5, 87.5, 225.0, 225.0, false, 0.4],
		[24.0, 0.0, 50.0, 45.0, 0.0, true, 0.0]]
	for i in steps.size():
		var st: Array = steps[i]
		c.hull_hp = st[0]
		engs[0].hp = st[1]; engs[1].hp = st[2]; engs[2].hp = st[3]; engs[3].hp = st[4]; engs[3].out = st[5]
		engs[0].out = float(st[1]) <= 0.0
		(clips.chans[1] as Dictionary)["b"] = st[6]
		await process_frame
		await process_frame
		var el := (_k(engs[0]) * 0.25 + _k(engs[1]) * 0.25) / 0.5
		var er := (_k(engs[2]) * 0.25 + _k(engs[3]) * 0.25) / 0.5
		_check("A%d" % (i + 1), drv, float(st[0]) / hmax, el, er, float(st[6]))
	# Arm B, hulldmg only: the left row shot out
	c.remove_meta("eng66")
	OS.set_environment("REACH_HULLDMG_V66", "on")
	load("res://fps/v66/crash/loader.gd").reset()
	c.set_meta("hull66", {"engines_out": {"left": "detach"}})
	c.hull_hp = 51.0
	await process_frame
	await process_frame
	_check("B1", drv, 51.0 / hmax, 0.0, 1.0, 0.0)

	# Arm W, the weapons: the gun code's own meta, as vulguns.gd _st() and _bays() write it (read only by the feed)
	var g := {"cd": 0.0, "mcd": 0.0, "side": 0, "yaw": 0.0, "pitch": 0.0, "rounds": 0, "missiles": 0, "hull_hits": 0, "flashes": [], "live": [],
		"bay_i": 0, "hatch_s": 1.0, "hatch_k": 0.0, "hatch_idle": 99.0, "launches": []}
	c.set_meta("vulguns_v66", g)
	await process_frame
	await process_frame
	W["bays_open"] = 0.0
	_check("W1", drv, 51.0 / hmax, 0.0, 1.0, 0.0)
	g.hatch_k = 0.6                                   # aiming: the hatches part open
	await process_frame
	await process_frame
	W["bays_open"] = 0.6
	_check("W2", drv, 51.0 / hmax, 0.0, 1.0, 0.0)
	g.hatch_k = 1.0; g.mcd = reload; g.missiles = 2   # a salvo away
	await process_frame
	await process_frame
	W["bays_open"] = 1.0; W["salvo_ready_in"] = reload; W["missiles_fired"] = 2.0
	_check("W3", drv, 51.0 / hmax, 0.0, 1.0, 0.0)
	g.mcd = 1.25
	await process_frame
	await process_frame
	W["salvo_ready_in"] = 1.25
	_check("W4", drv, 51.0 / hmax, 0.0, 1.0, 0.0)
	# the gun: 1.5 s at its own rate, then 1.5 s of silence, stepped at 60 a second through the feed's and the driver's own _process (no wall clock in the RATE bar)
	feed.set_process(false); drv.set_process(false)
	var t := 0.0
	for i in 90:
		t += DT
		g.rounds = int(floor(t * rate + 1e-6))
		g.mcd = maxf(0.0, float(g.mcd) - DT)
		feed._process(DT); drv._process(DT)
	W["salvo_ready_in"] = 0.0; W["rounds_fired"] = float(int(floor(1.5 * rate + 1e-6))); W["rate_bar"] = [0.90, 1.0]
	_check("W5", drv, 51.0 / hmax, 0.0, 1.0, 0.0)
	for i in 90:
		feed._process(DT); drv._process(DT)
	W["rate_bar"] = [0.0, 0.02]
	_check("W6", drv, 51.0 / hmax, 0.0, 1.0, 0.0)
	feed.set_process(true); drv.set_process(true)

	# Arm R, the ramp: the craft's ramp watch (fps/v66/craftw1/aboard.gd: anim, ramp_clip, ramp_open) on the model's own RAMP_OPEN clip
	var ap: AnimationPlayer = null
	for a in m.find_children("*", "AnimationPlayer", true, false):
		if (a as AnimationPlayer).has_animation("RAMP_OPEN"):
			ap = a
			break
	if ap == null:
		fails.append("the E2 model has no RAMP_OPEN clip: the ramp arm cannot run")
		_end(sw, red, xl, xr)
		return
	var rlen := ap.get_animation("RAMP_OPEN").length
	var w1: Node = _stub("extends Node\nvar anim: AnimationPlayer = null\nvar ramp_clip := \"\"\nvar ramp_open := false\n")
	w1.name = "CraftW1"
	w1.anim = ap
	w1.ramp_clip = "RAMP_OPEN"
	c.add_child(w1)
	await process_frame
	await process_frame
	ramp_want = 0.0
	_check("R1", drv, 51.0 / hmax, 0.0, 1.0, 0.0)
	w1.ramp_open = true                               # opening, as aboard.gd does it: anim.play(ramp_clip)
	ap.play("RAMP_OPEN"); ap.seek(0.4 * rlen, true)
	await process_frame
	await process_frame
	ramp_want = ap.current_animation_position / rlen
	_travel("R2", ramp_want, 0.38, 0.60)
	_check("R2", drv, 51.0 / hmax, 0.0, 1.0, 0.0)
	ap.stop(true)                                     # the clip has run out: open
	await process_frame
	await process_frame
	ramp_want = 1.0
	_check("R3", drv, 51.0 / hmax, 0.0, 1.0, 0.0)
	w1.ramp_open = false                              # shutting: anim.play_backwards(ramp_clip)
	ap.play_backwards("RAMP_OPEN"); ap.seek(0.7 * rlen, true)
	await process_frame
	await process_frame
	ramp_want = ap.current_animation_position / rlen
	_travel("R4", ramp_want, 0.50, 0.72)
	_check("R4", drv, 51.0 / hmax, 0.0, 1.0, 0.0)
	ap.stop(true)
	await process_frame
	await process_frame
	ramp_want = 0.0
	_check("R5", drv, 51.0 / hmax, 0.0, 1.0, 0.0)
	w1.ramp_clip = ""                                 # a watch whose model carries no ramp clip: nothing to show
	await process_frame
	await process_frame
	ramp_want = -1.0
	_check("R6", drv, 51.0 / hmax, 0.0, 1.0, 0.0)
	_end(sw, red, xl, xr)


func _k(e: Dictionary) -> float:
	return 0.0 if bool(e.out) else clampf(float(e.hp) / float(e.max), 0.0, 1.0)


## the clip must really be part run when the travelling steps are read (a clip that had run out would read 0 or 1 and prove nothing)
func _travel(tag: String, v: float, lo: float, hi: float) -> void:
	if v < lo or v > hi:
		fails.append("%s: the ramp clip stands at %.3f, wanted %.2f to %.2f" % [tag, v, lo, hi])


func _check(tag: String, drv: Node, hull: float, eng_l_row: float, eng_r_row: float, gear: float) -> void:
	var s: Dictionary = drv.get("sent")
	var sys: Vector4 = s.get("sys", Vector4(-9, -9, -9, -9))
	var mov: Vector4 = s.get("mov", Vector4(-9, -9, -9, -9))
	var wpn: Vector4 = s.get("wpn", Vector4(-9, -9, -9, -9))
	var tur: Vector4 = s.get("tur", Vector4(-9, -9, -9, -9))
	var sal: Vector4 = s.get("salvo", Vector4(-9, -9, -9, -9))
	var fir: Vector4 = s.get("fired", Vector4(-9, -9, -9, -9))
	var want := {"hull": hull, "ENG L (seat) = ENGINE_R": eng_r_row, "ENG R (seat) = ENGINE_L": eng_l_row, "gear": gear,
		"rockets": -1.0, "rockets_max": -1.0, "gun_ammo": -1.0, "gun_ammo_max": -1.0, "gun_heat": -1.0, "ramp": ramp_want,
		"salvo_ready_in": W["salvo_ready_in"], "salvo_reload_s": W["salvo_reload_s"], "missiles_fired": W["missiles_fired"], "bays_open": W["bays_open"],
		"rounds_fired": W["rounds_fired"]}
	var got := {"hull": sys.y, "ENG L (seat) = ENGINE_R": sys.z, "ENG R (seat) = ENGINE_L": sys.w, "gear": mov.w,
		"rockets": wpn.x, "rockets_max": wpn.y, "gun_ammo": wpn.z, "gun_ammo_max": wpn.w, "gun_heat": sys.x, "ramp": tur.w,
		"salvo_ready_in": sal.x, "salvo_reload_s": sal.y, "missiles_fired": sal.z, "bays_open": sal.w, "rounds_fired": fir.x}
	var bad := []
	for k in want:
		if absf(float(got[k]) - float(want[k])) > TOL:
			bad.append("%s %.3f want %.3f" % [k, got[k], want[k]])
	var rb: Array = W["rate_bar"]
	if fir.y < float(rb[0]) - TOL or fir.y > float(rb[1]) + TOL:
		bad.append("RATE bar %.3f want %.2f to %.2f" % [fir.y, rb[0], rb[1]])
	if sal.x < 0.0 or sal.y <= 0.0 or sal.z < 0.0 or fir.x < 0.0 or fir.y < 0.0:
		bad.append("a weapon value is 'not known' (the display would show dashes)")
	lines.append("%s hull %.3f engL(seat) %.3f engR(seat) %.3f gear %.2f | salvo in %.2f of %.1f s, missiles %d, bays %.2f | rounds %d, rate %.2f | ramp %.2f%s" % [
		tag, sys.y, sys.z, sys.w, mov.w, sal.x, sal.y, int(sal.z), sal.w, int(fir.x), fir.y, tur.w, (" BAD " + ", ".join(bad)) if not bad.is_empty() else ""])
	if not bad.is_empty():
		fails.append("%s: %s" % [tag, ", ".join(bad)])


func _end(sw: String, red: String, xl: float, xr: float) -> void:
	for l in lines:
		print("TRBSCREENS ", l)
	print("TRBSCREENS: %s | %s | red %s | ENGINE_L node x %.2f, ENGINE_R node x %.2f (craft space) | bound %d%s" % [
		"PASS" if fails.is_empty() else "FAIL (%d)" % fails.size(), sw, red if red != "" else "none", xl, xr, TS.bound,
		(" | first: " + "; ".join(fails.slice(0, 3))) if not fails.is_empty() else ""])
	quit(0 if fails.is_empty() else 1)
