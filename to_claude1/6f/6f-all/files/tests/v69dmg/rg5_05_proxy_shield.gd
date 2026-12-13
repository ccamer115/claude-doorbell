## RG5-5 (Step 6f-1, RB-G5): a LAN proxy soldier's shield must not drop locally when it is hit (only the host's snapshot changes it).
## Before 6f-1 soldier.gd took `shield -= absorbed` BEFORE the `invulnerable` guard, so a joiner popped the host's soldiers' shields locally.
## One process, no network: a director's soldier made a proxy (net_proxy + invulnerable, as client_world._make does), hit for 50 on the torso.
##   PASS: shield and hp unchanged on the proxy, AND a control soldier (not a proxy) still loses shield (the hit really landed).
## Red: run on main before 6f-1 (the proxy's shield drops). Fiction: a video game. Test code only.
##   godot --headless --fixed-fps 60 --path . --script res://tests/v69dmg/rg5_05_proxy_shield.gd
extends SceneTree

const Host := preload("res://fps/v66/desert/desert_host.gd")
const Dir := preload("res://fps/merge02/director.gd")


func _initialize() -> void:
	Dir.autospawn = false
	create_timer(120.0).timeout.connect(func(): print("RG5-5 FAIL: watchdog"); quit(2))
	_run.call_deferred()


func _run() -> void:
	var host: Node3D = Host.new()
	root.add_child(host)
	var d = Dir.new()
	host.add_child(d)
	d.setup(host)
	for i in 3:
		await physics_frame
	d.enabled = false
	var spot := Vector3(140.0, 0.05, 60.0)
	var px = d.spawn("cov_elite", "plasma_rifle", spot, 0.0, "", false)
	var ctl = d.spawn("cov_elite", "plasma_rifle", spot + Vector3(4, 0, 0), 0.0, "", false)
	if px == null or ctl == null:
		print("RG5-5 FAIL: no soldier (spawn refused)")
		quit(1)
		return
	px.net_proxy = true
	px.invulnerable = true
	var sh0 := float(px.shield)
	var hp0 := float(px.hp)
	var csh0 := float(ctl.shield)
	px.take_damage(50.0, "torso", spot + Vector3(0, 1.5, 10.0), -1000, "test", -1)
	ctl.take_damage(50.0, "torso", spot + Vector3(0, 1.5, 10.0), -1000, "test", -1)
	var ok_px: bool = is_equal_approx(float(px.shield), sh0) and is_equal_approx(float(px.hp), hp0)
	var ok_ctl: bool = sh0 > 0.0 and float(ctl.shield) < csh0
	print("RG5-5 %s: proxy shield %.1f -> %.1f, hp %.1f -> %.1f; control shield %.1f -> %.1f" % ["PASS" if ok_px and ok_ctl else "FAIL", sh0, float(px.shield), hp0, float(px.hp), csh0, float(ctl.shield)])
	quit(0 if ok_px and ok_ctl else 1)
