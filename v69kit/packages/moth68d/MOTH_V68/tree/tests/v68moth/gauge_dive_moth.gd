## MOTH_V68c: the 7 Dec master gauge tests/v68jetstall/gauge_dive.gd (JSDIVE), run unchanged except for two setup fixes (Claude1 9 Dec 2026).
## Test code only. Fiction: a video game.
## 1. Pause: the PC run (MOTH_V68b mo10/mo11) read "paused true/true" and +0.00 m/s in every window (demo.gd pauses on a lost window focus).
##    tests/v68moth/pause_guard.gd resumes the game every frame it finds it paused (close_menu() / set_paused(false), no Esc taps).
## 2. Moth: with banshee_nohandover_v68 on the Moth stays in HOVER after the takeoff (by design: only Z changes the mode), so jetstall did not
##    apply in the windows ("applies false"). Each window now puts a dropmode craft in FLIGHT first, as the player's Z would (setup, logged).
## Bars, pitches and numbers are the master's.
extends "res://tests/v68jetstall/gauge_dive.gd"

var guard = null
var dm_noted := {}


func _initialize() -> void:
	super._initialize()
	guard = load("res://tests/v68moth/pause_guard.gd").new()
	guard.install(self, game, "JSDIVE")


func _window(c, yaw: float, alt_p: Vector3, pitch_deg: float, v0: float) -> float:
	var dm = c.get("dropmode_v65")
	if dm != null and String(dm.get("mode")) != "flight":
		dm.set_mode(c, "flight", "")
		if not dm_noted.has(String(c.actor_id)):
			dm_noted[String(c.actor_id)] = true
			print("JSDIVE   setup: %s was in %s; put in FLIGHT (as Z would) so jetstall applies (setup, not judged): applies %s" % [String(c.actor_id), "HOVER", load("res://fps/v66/bfflight/jetstall.gd").applies(c)])
	return await super._window(c, yaw, alt_p, pitch_deg, v0)
