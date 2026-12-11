## V68 NOSEFWD (nosefwd_v68; 10 Dec 2026, Costa playing V68 survival: "most of these dropships are flying backwards, for the Amalgam side").
## Standing rule: nose-forward. Fiction: a video game.
## CAUSE (read in the code): the survival pilot (fps/v67/survival/ship_pilot.gd _build) turns the Cicada's model 180 degrees ONCE, when the pool craft is
## made (c.model.rotation.y += turn: the glTF bow is +Z, the craft flies toward -Z). The dropship controller (fps/actors/dropship/controller.gd) sets
## model.rotation = Vector3.ZERO at the end of every tick_hover / tick_plane and in safe_reset. The survival pilot keeps the craft frozen
## (inspection_frozen) while it flies it, so a fresh craft keeps its turn; but once a Cicada is shot down, _let_go unfreezes it for the crash lane and the
## crash lane's pad replacement (crash/mgr.gd _respawn) unfreezes it again, the controller ticks, and the turn is wiped. The pool has 4 craft and every
## one is shot down early, so from about the second wave on every relaunched Cicada flies tail first. Its hit boxes were baked with the turn, so they
## still face the right way: only the drawn model was backwards.
## FIX (switch on): the turn is remembered when the craft is made and put back on the model on every pose the pilot draws (launch and every flying tick).
## Off = V68 exactly (remember() still notes the turn; keep() does nothing).
extends RefCounted

const PATH := "res://data/v68/nosefwd.json"
const META := "nosefwd_v68_turn"

static var _flag = null
## Tests only: "" = none; "flip" = keep() puts the model the wrong way round (the gauge must FAIL).
static var control := ""


static func on() -> bool:
	if _flag == null:
		var env := OS.get_environment("REACH_NOSEFWD_V68").strip_edges().to_lower()
		if env == "on" or env == "off":
			_flag = env == "on"
		else:
			var f := FileAccess.open(PATH, FileAccess.READ)
			var d = JSON.parse_string(f.get_as_text()) if f != null else null
			_flag = d is Dictionary and bool(((d as Dictionary).get("flags", {}) as Dictionary).get("nosefwd_v68", false))
		var ctl := OS.get_environment("REACH_NOSEFWD_CONTROL").strip_edges().to_lower()
		if ctl != "":
			control = ctl
	return bool(_flag)


## _build: note the model's yaw right after the pilot's bow turn.
static func remember(p) -> void:
	if p == null or p.c == null or p.c.model == null:
		return
	(p.c as Node).set_meta(META, float(p.c.model.rotation.y))


## _pose: put the bow turn back if anything wiped it (the controller's tick / safe_reset set model.rotation to zero).
static func keep(p) -> void:
	if not on() or p == null or p.c == null or p.c.model == null or not (p.c as Node).has_meta(META):
		return
	var want := float((p.c as Node).get_meta(META))
	if control == "flip":
		want += PI
	var m: Node3D = p.c.model
	if absf(angle_difference(m.rotation.y, want)) > 0.0001 or absf(m.rotation.x) > 0.0001 or absf(m.rotation.z) > 0.0001:
		m.rotation = Vector3(0.0, want, 0.0)
