## TILTSAFE gauge (tiltsafe_v68, 10 Dec 2026; fiction: a video game). godot --headless --path <tree> --script res://tests/v68tiltsafe/gauge_tiltsafe.gd
## Pure arms on the real touchdown rule (deadstick.gd outcome) and the real upset hook. Verdict: TILTSAFE: PASS|FAIL.
extends SceneTree
const DS := preload("res://fps/v66/crash/deadstick.gd")
const TS := preload("res://fps/v68/tiltsafe/tiltsafe.gd")
var ok := true

func _row(name: String, env: String, sink: float, tilt: float, gfrac: float, want: String) -> void:
	OS.set_environment("REACH_TILTSAFE_V68", env)
	var o: Dictionary = DS.outcome(sink, tilt, gfrac)
	var good := String(o.outcome) == want
	ok = ok and good
	print("TILTSAFE %s (switch %s): sink %.0f m/s, tilt %.0f deg, ground %.2f -> %s (worst %s, severity %.2f), want %s: %s" % [name, env, sink, tilt, gfrac, o.outcome, o.worst, float(o.severity), want, "PASS" if good else "FAIL"])

func _initialize() -> void:
	var red := OS.get_environment("REACH_TILTSAFE_CONTROL") == "old"
	_row("slow nose-in, old rule", "off", 2.0, 80.0, 0.02, "fatal")
	_row("slow nose-in", "on", 2.0, 80.0, 0.02, "belly")
	_row("slow 50 deg bank", "on", 4.0, 50.0, 0.05, "belly")
	_row("hard sink, tilted", "on", 12.0, 80.0, 0.05, "hard")
	_row("gentle level", "on", 1.0, 5.0, 0.01, "belly")
	_row("fast sink", "on", 30.0, 80.0, 0.02, "fatal")
	_row("fast slide", "on", 2.0, 10.0, 0.9, "fatal")
	OS.set_environment("REACH_TILTSAFE_V68", "on")
	var up_on := TS.upset_disables()
	OS.set_environment("REACH_TILTSAFE_V68", "off")
	var up_off := TS.upset_disables()
	var g := (not up_on) and up_off
	ok = ok and g
	print("TILTSAFE upset hook: on -> disables %s, off -> disables %s: %s" % [up_on, up_off, "PASS" if g else "FAIL"])
	OS.set_environment("REACH_TILTSAFE_V68", "on")
	var h1 := TS.hurt({"sink": 2.0, "slide_mps": 3.0}, 0.1)
	var h2 := TS.hurt({"sink": 12.0, "slide_mps": 3.0}, 0.6)
	var s1 := TS.soft_any_tilt(2.5, 3.0)
	OS.set_environment("REACH_TILTSAFE_V68", "off")
	var h3 := TS.hurt({"sink": 2.0, "slide_mps": 3.0}, 0.1)
	var s2 := TS.soft_any_tilt(2.5, 3.0)
	var hg := is_zero_approx(h1) and is_equal_approx(h2, 0.6) and is_equal_approx(h3, 0.1) and s1 and not s2
	ok = ok and hg
	print("TILTSAFE hurt/soft: on 3.6 m/s -> %.2f, on 12.4 m/s -> %.2f, off 3.6 m/s -> %.2f; soft any tilt on %s off %s: %s" % [h1, h2, h3, s1, s2, "PASS" if hg else "FAIL"])
	OS.set_environment("REACH_TILTSAFE_V68", "on")
	var he: Array = TS.hold_entry(Node3D.new(), "E · Flip ")
	var hk := String(he[0].kind) == "hold" and String(he[0].prompt).begins_with("Hold E")
	ok = ok and hk
	print("TILTSAFE craft flip entry: kind %s, prompt '%s': %s" % [he[0].kind, he[0].prompt, "PASS" if hk else "FAIL"])
	var src := FileAccess.get_file_as_string("res://fps/v66/enginedmg/engines.gd")
	var w := src.contains("tiltsafe.gd\").upset_disables(") and FileAccess.get_file_as_string("res://fps/v66/crash/deadstick.gd").contains("tiltsafe.gd\").cap(") and FileAccess.get_file_as_string("res://fps/v59/feelb1/flip.gd").contains("craft_flip(host)") and FileAccess.get_file_as_string("res://fps/v59/feelb1/flip.gd").contains("hold_tick(game, dt)") and FileAccess.get_file_as_string("res://fps/v66/crash/mgr.gd").contains("tiltsafe.gd\").hurt(j, hurt)")
	ok = ok and w
	print("TILTSAFE hooks wired in engines.gd + deadstick.gd + mgr.gd + flip.gd: %s" % ("PASS" if w else "FAIL"))
	print("TILTSAFE: %s%s" % ["PASS" if ok else "FAIL", " (red control=old)" if red else ""])
	quit(0 if ok else 1)
