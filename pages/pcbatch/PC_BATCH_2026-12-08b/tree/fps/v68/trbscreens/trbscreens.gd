## V68 TRBSCREENS (Claude2 L0, 7 Dec 2026; TRB_E2_SCREENS_b APPLY steps 2, 3 and 6; coordinator 23:37Z). Fiction: a video game.
## TRB_E2_SCREENS_c (Claude2 cloud thread, 8 Dec 2026; Claude1's default ruling, review 6231586552, 23:42Z 7 Dec, until Costa picks): the weapons and the ramp
## are fed too. Needs the TRB_E2_SCREENS_c screens folder (the _b driver takes the new keys but shows nothing for them).
## Binds the Trebuchet E2's live cockpit displays (assets/v66/ffx02/trebuchet_e2/screens/cockpit_screens.gd) to the flown Vulture and feeds them from
## the game's own state every frame. No switch of its own (Claude1's ruling): it rides the E2 switch set. ffx02_trebuchet_e2_v66 off (or the model swap
## row off) = the old craft and no driver, the cockpit as before.
##
## What the game gives (read from the game's own code, laptop fold copy 7 Dec):
##   hull      controller.gd hull_hp / data/v58/craft.json craft.hull_hp (the value blow_up() and the repair reset it to), 0..1
##   ENGINE_L  the game's engine row "left" (data/v66/ffx02/ffx02.json hull.vulture.engines.left: nodes ENGINE_L, DRUM_L; model -X = the pilot's RIGHT)
##   ENGINE_R  the game's engine row "right" (nodes ENGINE_R, DRUM_R; model +X = the pilot's LEFT). Handed over under these game names: the driver swaps them to
##             seat sides (ENG L on the display = ENGINE_R). Source, best first:
##               1. enginedmg_v66 (fps/v66/enginedmg/engines.gd meta "eng66"): each engine's hp / max, share-weighted, each engine put on the side of the E2's
##                  ENGINE_L / ENGINE_R node it sits nearer to (craft space), so the row names, not a guessed axis, decide the side
##               2. hulldmg_v66 (fps/v66/crash/hulldmg.gd meta "hull66" engines_out): 0 when that side is shot out, else 1
##               3. neither switch on: not given (the display shows dashes; it never invents a number)
##   gear      the vehsweep clip's own gear blend (fps/v66/vehsweep/clips.gd VehSweepClips, channel "gear", b: 0 stowed .. 1 down); not given without it
##   weapons   fps/v66/vulghost/vulguns.gd, the craft's meta "vulguns_v66", READ ONLY (the gun code and the game's numbers are not touched). The Vulture's
##             launcher and gun have NO magazine and NO heat, so none is given and the displays show none (no invented numbers, no dashes):
##               salvo_ready_in  mcd, the seconds to the next missile salvo (0 = reloaded)      salvo_reload_s  missile_cd_s (3.5 s)
##               missiles_fired  missiles, launched this sortie (2 a salvo)                      bays_open       hatch_k, the bay hatches 0 shut .. 1 open (E2 bays only)
##               rounds_fired    rounds, chin gun rounds fired this sortie                       gun_rate        cannon_rate (7 a second); the driver measures its RATE bar against it
##             A salvo leaves when salvo_ready_in is 0 AND the bays are open (vulguns.gd tick): the display shows READY from the reload alone and the bays beside it.
##             Before the gun code has ticked the craft once there is no meta: the state given is the one _st() would make (ready, nothing fired, no bays word).
##             vulguns_v66 off: nothing given (the weapons display says NO DATA).
##   ramp      fps/v66/craftw1/aboard.gd, the craft's child "CraftW1": while its RAMP_OPEN clip runs, how far the clip is (0 shut .. 1 open; it runs backwards to
##             shut), otherwise its ramp_open. Not given (no ramp word on the displays, gear only) for a craft with no such watch or a model with no ramp clip.
##   NOT GIVEN, by design: rockets, rockets_max, gun_ammo, gun_ammo_max, gun_heat. The displays keep those slots for a craft that gets a real magazine or heat.
##   read by the driver from the model: pitch, bank, heading, speed, climb, height, hover/flight, the chin gun's direction.
extends Node

const L := preload("res://fps/v66/ffx02/loader.gd")
const DRIVER := "res://assets/v66/ffx02/trebuchet_e2/screens/cockpit_screens.gd"

static var control_off := false     ## gauge red only: attach binds nothing (the bind left out)
static var control_stale := false   ## gauge red only: the feed stops after its first frame (stale values)
static var control_noweapons := false   ## gauge red only: the weapons feed left out
static var control_noramp := false      ## gauge red only: the ramp feed left out
static var bound := 0

var craft: Node3D = null
var drv: Node = null
var fed := 0


## controller.gd setup(), after the FFX02 attach: the displays on the E2 model, fed from the game. null when the E2 switch set is off or the model has no screens
## (the middle and far files carry none).
static func attach(c) -> Node:
	if control_off or c == null or String(c.get("actor_id")) != "vulture" or not L.e2() or L.model("vulture").is_empty():
		return null
	var m = c.get("model")
	if not (m is Node3D) or (m as Node3D).find_child("COCKPIT_SCREENS", true, false) == null or not ResourceLoader.exists(DRIVER):
		return null
	var feed = (load("res://fps/v68/trbscreens/trbscreens.gd") as GDScript).new()
	feed.name = "TrbScreensFeed"
	feed.craft = c
	(c as Node).add_child(feed)                       # the feed processes before the driver (tree order): set_state, then the driver pushes the same frame
	var d: Node = (load(DRIVER) as GDScript).new()
	d.name = "TrbScreens"
	(c as Node).add_child(d)
	if not d.bind(m):
		d.queue_free(); feed.queue_free()
		return null
	feed.drv = d
	feed.push_state()
	(c as Object).set_meta("trbscreens_v68", feed)
	bound += 1
	return feed


## Diagnostics only (PC review 6236849366): why attach() would return null, "" when every precondition holds (then only d.bind() can fail).
static func why(c) -> String:
	if control_off: return "red off"
	if c == null: return "no craft"
	if str(c.get("actor_id")) != "vulture": return "actor %s is not vulture" % str(c.get("actor_id"))
	if not L.e2(): return "ffx02_trebuchet_e2_v66 off (data flag false, env REACH_FFX02_TREBUCHET_E2_V66=%s)" % OS.get_environment("REACH_FFX02_TREBUCHET_E2_V66")
	if L.model("vulture").is_empty(): return "no E2 model row for vulture (data/v66/ffx02/ffx02.json)"
	var m = c.get("model")
	if not (m is Node3D): return "craft has no model node"
	if (m as Node3D).find_child("COCKPIT_SCREENS", true, false) == null: return "the E2 model %s has no COCKPIT_SCREENS node (old E2 model files on this tree?)" % str((m as Node).scene_file_path)
	if not ResourceLoader.exists(DRIVER): return "driver missing: %s" % DRIVER
	return ""


func _process(_dt: float) -> void:
	if drv == null or not is_instance_valid(drv) or craft == null or not is_instance_valid(craft):
		return
	if control_stale and fed > 0:
		return
	push_state()


func push_state() -> void:
	drv.set_state(state(craft))
	fed += 1


const KEYS := ["hull", "ENGINE_L", "ENGINE_R", "gear", "ramp", "salvo_ready_in", "salvo_reload_s", "missiles_fired", "bays_open", "rounds_fired", "gun_rate"]

## The values the model cannot know, from the game's own state (header). Every key this feed owns is in the answer: null = "not known" now (dashes, or no
## word). The driver's set_state() merges, so a key that was only left out would keep its last value on the display (a ramp watch that goes away, a switch turned off).
static func state(c) -> Dictionary:
	var s := {}
	for k in KEYS:
		s[k] = null
	var hmax := float(load("res://fps/v58/loader.gd").value("craft", "hull_hp", 100.0))
	if c.get("hull_hp") != null and hmax > 0.0:
		s["hull"] = clampf(float(c.hull_hp) / hmax, 0.0, 1.0)
	var eng := engines(c)
	for k in eng:
		s[k] = eng[k]
	var g := gear(c)
	if g >= 0.0:
		s["gear"] = g
	var w := weapons(c)
	for k in w:
		s[k] = w[k]
	var r := ramp(c)
	if r >= 0.0:
		s["ramp"] = r
	return s


## The Vulture's weapon state (header), read from the gun code's own meta without making or changing it. {} when vulguns_v66 does not handle this craft.
static func weapons(c) -> Dictionary:
	if control_noweapons:
		return {}
	var VG := load("res://fps/v66/vulghost/vulguns.gd")
	if not VG.handles(c):
		return {}
	var s: Dictionary = (c as Object).get_meta("vulguns_v66") if (c as Object).has_meta("vulguns_v66") else {}
	var out := {"salvo_ready_in": maxf(float(s.get("mcd", 0.0)), 0.0), "salvo_reload_s": float(VG.v("missile_cd_s")), "missiles_fired": int(s.get("missiles", 0)),
		"rounds_fired": int(s.get("rounds", 0)), "gun_rate": float(VG.v("cannon_rate"))}
	if s.has("hatch_k"):
		out["bays_open"] = clampf(float(s.hatch_k), 0.0, 1.0)
	return out


## The ramp, 0 shut .. 1 open (header), -1 when this craft has no ramp watch or its model no ramp clip.
static func ramp(c) -> float:
	if control_noramp:
		return -1.0
	var w := (c as Node).get_node_or_null("CraftW1")
	if w == null:
		return -1.0
	var ap = w.get("anim")
	var clip := String(w.get("ramp_clip")) if w.get("ramp_clip") != null else ""
	if ap == null or not is_instance_valid(ap) or not (ap is AnimationPlayer) or clip == "":
		return -1.0
	var p := ap as AnimationPlayer
	if p.current_animation == clip and p.current_animation_length > 0.0:   # travelling: the clip's own position (play_backwards counts down)
		return clampf(p.current_animation_position / p.current_animation_length, 0.0, 1.0)
	return 1.0 if bool(w.get("ramp_open")) else 0.0


## {"ENGINE_L": 0..1, "ENGINE_R": 0..1} under the game's row names, or {} when no engine damage switch is on.
static func engines(c) -> Dictionary:
	var E := load("res://fps/v66/enginedmg/engines.gd")
	if E.has(c):
		var m = c.get("model")
		var nl: Node3D = (m as Node3D).find_child("ENGINE_L", true, false) as Node3D if m is Node3D else null
		var nr: Node3D = (m as Node3D).find_child("ENGINE_R", true, false) as Node3D if m is Node3D else null
		var xl := (c as Node3D).to_local(nl.global_position).x if nl != null else -1.0
		var xr := (c as Node3D).to_local(nr.global_position).x if nr != null else 1.0
		var acc := {"ENGINE_L": [0.0, 0.0], "ENGINE_R": [0.0, 0.0]}
		for e in (E.st(c).engines as Array):
			var x := (e.pos as Vector3).x
			var row := "ENGINE_L" if absf(x - xl) <= absf(x - xr) else "ENGINE_R"
			var sh := float(e.get("share", 0.25))
			var k := 0.0 if bool(e.get("out", false)) else clampf(float(e.hp) / maxf(float(e.max), 0.001), 0.0, 1.0)
			acc[row][0] += sh * k
			acc[row][1] += sh
		var out := {}
		for row in acc:
			if float(acc[row][1]) > 0.0:
				out[row] = float(acc[row][0]) / float(acc[row][1])
		return out
	var H := load("res://fps/v66/crash/hulldmg.gd")
	if H.on():
		var gone: Dictionary = ((c as Object).get_meta("hull66") as Dictionary).get("engines_out", {}) if (c as Object).has_meta("hull66") else {}
		return {"ENGINE_L": 0.0 if gone.has("left") else 1.0, "ENGINE_R": 0.0 if gone.has("right") else 1.0}
	return {}


## The gear clip's blend (0 stowed .. 1 down), -1 when no gear clip runs on this craft.
static func gear(c) -> float:
	var n := (c as Node).get_node_or_null("VehSweepClips")
	if n == null:
		return -1.0
	for ch in (n.get("chans") as Array):
		if String(ch.get("kind", "")) == "gear":
			return clampf(float(ch.get("b", ch.get("v", 0.0))), 0.0, 1.0)
	return -1.0
