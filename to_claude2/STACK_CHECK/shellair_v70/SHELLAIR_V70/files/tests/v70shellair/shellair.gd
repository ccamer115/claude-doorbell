## SHELLAIR (shellair_v70) headless gauge. Fiction: a video game. Run: godot --headless -s res://tests/v70shellair/shellair.gd
## Rows: gate (the burst loops' new test) off/on/red, Bull shell on each craft (direct hits to disable / destroy), AI tank splash x, red 'nox'.
## Prints SHELLAIR_ROW lines and SHELLAIR_RESULT PASS|FAIL. Control env REACH_SHELLAIR_CONTROL (red runs must FAIL).
extends SceneTree

const VehDmg := preload("res://fps/v58/vehdmg_v58.gd")
const AirDmg := preload("res://fps/v66/crash/airdmg.gd")
const SA := preload("res://fps/v70/shellair/shellair.gd")

var fails := []
var craft_src := "extends CharacterBody3D\nvar kind := \"DROPSHIP\"\nvar actor_id := \"vulture\"\n"


func _craft(aid: String) -> CharacterBody3D:
	var s := GDScript.new()
	s.source_code = craft_src
	s.reload()
	var c := CharacterBody3D.new()
	c.set_script(s)
	c.set("actor_id", aid)
	var cs := CollisionShape3D.new()
	var b := BoxShape3D.new()
	b.size = Vector3(12, 5, 18)
	cs.shape = b
	c.add_child(cs)
	root.add_child(c)
	return c


func _check(name: String, ok: bool, info: String) -> void:
	print("SHELLAIR_ROW %s %s %s" % [name, "OK" if ok else "FAIL", info])
	if not ok:
		fails.append(name)


## Bull shells (160, splashup off) straight onto the craft until it is down. Returns [hits to disable, hits to destroy, per-hit take].
func _shots(aid: String) -> Array:
	var c := _craft(aid)
	var src := {"team": "unsc", "id": -1000, "label": "Bull"}
	var dis := -1
	var take0 := 0.0
	for i in 40:
		var t: float = VehDmg.shell_hit(null, c, c.global_position, 12.5, 160.0, true, src)
		if i == 0:
			take0 = t
		var stt := String(AirDmg.st(c).state)
		if dis < 0 and stt != "ok":
			dis = i + 1
		if stt in ["down", "gone"]:
			c.queue_free()
			return [dis, i + 1, take0]
	c.queue_free()
	return [dis, -1, take0]


func _initialize() -> void:
	OS.set_environment("REACH_AIRBAL_V68", "on")
	var red := SA.control()
	print("SHELLAIR gauge: control '%s', airdmg %s, airbal on" % [red, str(AirDmg.on())])
	# 1 the gate
	var c := _craft("vulture")
	OS.set_environment("REACH_SHELLAIR_V70", "off")
	var g_off := SA.craft(c)
	OS.set_environment("REACH_SHELLAIR_V70", "")
	var g_on := SA.craft(c)
	_check("gate_off", not g_off, "off: craft in burst = %s (the old gate)" % str(g_off))
	_check("gate_on", g_on, "on (data flag): craft in burst = %s" % str(g_on))
	_check("gate_land_only", not SA.craft(Node3D.new()), "a non-craft is not paid here")
	c.queue_free()
	# 2 Bull shells on each craft, ON vs OFF
	var want := {"vulture": [4, 5], "pelican": [3, 4], "longsword": [3, 4], "falcon": [2, 2], "sabre": [1, 2], "hawk": [2, 2], "banshee": [1, 1], "lich": [4, 5], "phantom": [2, 3]}
	for aid in want:
		OS.set_environment("REACH_SHELLAIR_V70", "off")
		var off := _shots(aid)
		OS.set_environment("REACH_SHELLAIR_V70", "")
		var on := _shots(aid)
		var hp := float(AirDmg.L.craft_row(aid).get("hp", 800))
		_check("bull_" + aid, int(on[0]) == int(want[aid][0]) and int(on[1]) == int(want[aid][1]),
			"take/hit off %.0f on %.0f | direct hits to disable off %d on %d | to destroy off %d on %d" % [off[2], on[2], off[0], on[0], off[1], on[1]])
	# 3 AI tank splash (src.shell) vs a plain heavy splash
	var c2 := _craft("pelican")
	var a: Dictionary = VehDmg.splash(null, c2.global_position, 5.0, 160.0, "heavy", {"team": "cov", "id": 7, "label": "scorpion_cannon", "shell": true}, c2)
	var c3 := _craft("pelican")
	var b: Dictionary = VehDmg.splash(null, c3.global_position, 5.0, 160.0, "heavy", {"team": "cov", "id": 7, "label": "beam"}, c3)
	print("SHELLAIR splash: game null -> aircraft list empty; checked through SA.splash_x instead")
	_check("ai_shell_x", is_equal_approx(SA.splash_x(c2, {"shell": true}), 4.5) and is_equal_approx(SA.splash_x(c3, {}), 1.0), "AI shell x %.2f, other heavy x %.2f" % [SA.splash_x(c2, {"shell": true}), SA.splash_x(c3, {})])
	print("SHELLAIR_RESULT %s %s" % ["PASS" if fails.is_empty() else "FAIL", str(fails)])
	quit(0 if fails.is_empty() else 1)
