## J-126 C7 END STATE (survend_v67; Claude1 2 Dec 07:03Z: "the run is lost when Firebase Command falls. There's no win; the endless wave starts at
## 1200 s. The end screen shows time survived; spawn-wave stats are optional."). Claude2 cloud. Fiction: a video game.
## Read in code first: Firebase Command is not a game object yet (no desert data or code defines it; C2, Claude 1's base drop, puts it down). So this file
## keeps Firebase Command's health itself, at a point C2 can move:
##   where: the first node in group "firebase_command" (C2's building, when it exists), else values.command.xz (GUESS: the firebase centre (0, 0));
##   what hurts it (all scripted, Rule 4; numbers GUESSES in values.command):
##     every Amalgam bomb burst (surv.gd's blast signal) whose radius reaches the building (radius_m), scaled by bomb_mult;
##     every Amalgam soldier alive inside siege_r_m of it: troop_dps each (the troops that got to the base are shooting it);
##     every Titan Beetle walking inside beetle_r_m of it: beetle_dps each (its guns on the building);
##     anything else (C2's building, a future rule) through the static damage(game, amount, why).
##   At 0 the run is lost: surv.lose("Firebase Command destroyed"); the clock stops (surv.gd), no further launches, and the end screen shows:
##     time survived, the score (time past 20:00), dropships downed (and by the AA gun), Amalgam killed (by the base guns / on foot and squad),
##     crash site recovered yes/no (game meta crashobj_v67, written by C8 v67_crashobj; "no" until then).
## No win (Costa 1 Dec 23:27Z): nothing here ends the run except the loss. Claude's call on "the whole team dead with no respawn point": the respawn
## point IS Firebase Command (the player respawns at the firebase), so the team cannot be wiped while it stands; no second lose rule is added.
## A small HUD line shows Firebase Command's health and the time survived while the run goes on.
## Switch: survend_v67 in data/v67/survival_waves.json flags (env REACH_SURVEND_V67=on|off wins). OFF = no health, no end (surv.lose() still exists).
## Gauge env: REACH_SURVEND_HP (the building's health, for the gate). OLDMODEL put-back row: force_v66 / reset.
## RED CONTROL (REACH_SURVEND_CONTROL): nolose  the health stops at 1 and the run is never lost: SURV-LOSE must FAIL.
extends Node

const PATH := "res://data/v67/survival_waves.json"
const NODE_NAME := "SurvEnd"

static var _on := -1
static var _control := "?"

var surv: Node = null
var game: Node = null
var hp := 8000.0
var hp_max := 8000.0
var radius := 25.0
var at := Vector3.ZERO
var _t := 0.0
var _seen: Dictionary = {}      ## instance id -> soldier (Amalgam seen alive)
var hud: CanvasLayer = null
var hud_line: Label = null
var panel: Control = null
var shown := false
var stats := {"hp_bomb": 0.0, "hp_troops": 0.0, "hp_beetle": 0.0, "hp_other": 0.0, "kills_cov": 0, "lost_at": -1.0}


static func _doc() -> Dictionary:
	var f := FileAccess.open(PATH, FileAccess.READ)
	var d = JSON.parse_string(f.get_as_text()) if f != null else null
	return d if d is Dictionary else {}


static func on() -> bool:
	if _on < 0:
		var env := OS.get_environment("REACH_SURVEND_V67").strip_edges().to_lower()
		if env in ["on", "1", "true"]:
			_on = 1
		elif env in ["off", "0", "false"]:
			_on = 0
		else:
			_on = 1 if bool((_doc().get("flags", {}) as Dictionary).get("survend_v67", false)) else 0
	return _on == 1


## OLDMODEL put-back: force_v66 = the game before V67 (no Firebase Command health, no end screen); reset = read the file and env again.
static func force_v66() -> void:
	_on = 0


static func reset() -> void:
	_on = -1
	_control = "?"


static func control() -> String:
	if _control == "?":
		_control = OS.get_environment("REACH_SURVEND_CONTROL").strip_edges().to_lower()
	return _control


static func attach(sv: Node) -> Node:
	if not on() or sv == null:
		return null
	var n: Node = load("res://fps/v67/survival/survend.gd").new()
	n.name = NODE_NAME
	sv.add_child(n)
	n.setup(sv)
	return n


## C2 / anything else: hurt Firebase Command (no-op when the run or this switch is off)
static func damage(g: Node, amount: float, why: String) -> void:
	var sv = load("res://fps/v67/survival/surv.gd").get_for(g)
	if sv == null:
		return
	var n = sv.get_node_or_null(NODE_NAME)
	if n != null:
		n.hurt(amount, "other", why)


func cfg() -> Dictionary:
	return surv.sec("command")


func setup(sv: Node) -> void:
	surv = sv
	game = sv.game
	hp_max = float(cfg().get("hp", 8000.0))
	if OS.get_environment("REACH_SURVEND_HP") != "":
		hp_max = float(OS.get_environment("REACH_SURVEND_HP"))
	hp = hp_max
	radius = float(cfg().get("radius_m", 25.0))
	at = _where()
	surv.blast.connect(_on_blast)
	surv.run_lost.connect(_on_lost)
	_build_hud()
	surv.say("SURVIVAL END: on (Firebase Command %.0f hp at %s, r %.0f m, control '%s')" % [hp_max, str(at.round()), radius, control()])


func _where() -> Vector3:
	if game.is_inside_tree():
		var n = game.get_tree().get_first_node_in_group("firebase_command")
		if n is Node3D:
			return (n as Node3D).global_position
	var p: Vector3 = surv.xz(cfg().get("xz", surv.val("firebase", [0, 0])))
	p.y = surv.ground(p)
	return p


func _flat(p: Vector3) -> float:
	return Vector2(p.x - at.x, p.z - at.z).length()


func _on_blast(p: Vector3, R: float, D: float, label: String) -> void:
	var d := _flat(p) - radius
	if d <= R:
		hurt(D * float(cfg().get("bomb_mult", 1.0)) * (1.0 - clampf(d, 0.0, R) / maxf(R, 0.01)), "bomb", label)


func hurt(amount: float, kind: String, why := "") -> void:
	if surv.lost or amount <= 0.0:
		return
	var k := "hp_" + kind
	if stats.has(k):
		stats[k] = float(stats[k]) + amount
	hp -= amount
	if control() == "nolose":
		hp = maxf(hp, 1.0)
		return
	if hp <= 0.0:
		hp = 0.0
		stats.lost_at = surv.clock
		surv.say("SURVIVAL %s Firebase Command DESTROYED (last: %s %s)" % [surv.mmss(surv.clock), kind, why])
		surv.lose("Firebase Command destroyed")


func _physics_process(dt: float) -> void:
	if surv == null or surv.paused() or surv.lost:
		return
	if load("res://fps/v68/survnet/survnet.gd").mirror():   # V68 SURVNET: a joiner's mirror: the host's health (and loss) come over the network
		return
	_t -= dt
	if _t > 0.0:
		return
	var step := 0.5
	_t = step
	at = _where()
	var sr := float(cfg().get("siege_r_m", 60.0))
	var n := 0
	var d = game.get("soldiers")
	if d != null:
		for s in d.soldiers:
			if not is_instance_valid(s) or String(s.team) != "cov":
				continue
			if s.alive:
				_seen[(s as Object).get_instance_id()] = s
				if _flat((s as Node3D).global_position) <= sr + radius:
					n += 1
	for id in _seen.keys():
		var s = _seen[id]
		if not is_instance_valid(s) or not s.alive:
			_seen.erase(id)
			stats.kills_cov = int(stats.kills_cov) + 1
	if n > 0:
		hurt(float(n) * float(cfg().get("troop_dps", 3.0)) * step, "troops", "%d Amalgam at the building" % n)
	var br := float(cfg().get("beetle_r_m", 450.0))
	for e in surv.beetles:
		if e.busy() and e.v != null and _flat((e.v as Node3D).global_position) <= br + radius:
			hurt(float(cfg().get("beetle_dps", 35.0)) * step, "beetle", "Titan Beetle %d" % int(e.idx))
	_hud_text()


# ---- the HUD line and the end screen ---------------------------------------------------------------------------------------------------------------------

func _build_hud() -> void:
	if DisplayServer.get_name() == "headless" and OS.get_environment("REACH_SURVEND_UI") != "on":
		return
	hud = CanvasLayer.new()
	hud.name = "SurvEndHud"
	hud.layer = 40
	add_child(hud)
	hud_line = Label.new()
	hud_line.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	hud_line.position.y = 8.0
	hud_line.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hud_line.add_theme_font_size_override("font_size", 18)
	hud_line.add_theme_color_override("font_outline_color", Color.BLACK)
	hud_line.add_theme_constant_override("outline_size", 6)
	hud.add_child(hud_line)
	_hud_text()


func _hud_text() -> void:
	if hud_line == null:
		return
	var pct := 100.0 * hp / maxf(1.0, hp_max)
	hud_line.text = "FIREBASE COMMAND %d%%    SURVIVED %s" % [int(ceil(pct)), surv.mmss(surv.clock)]
	hud_line.modulate = Color("9fe5d6") if pct > 50.0 else (Color("ffd27a") if pct > 25.0 else Color("ff7a6a"))


## C8 (Claude 1's v67_crashobj, the crash-site objective at 9:00) writes its result to game meta crashobj_v67. Read as: a bool, or a Dictionary with
## "recovered" / "done" / "state" == "recovered" | "done" | "complete". Anything else (or no meta: C8 off) = no.
func crash_recovered() -> bool:
	var m = game.get_meta("crashobj_v67") if game.has_meta("crashobj_v67") else null
	if m is bool:
		return m
	if m is Dictionary:
		var d: Dictionary = m
		if bool(d.get("recovered", false)) or bool(d.get("done", false)):
			return true
		return String(d.get("state", "")).to_lower() in ["recovered", "done", "complete", "completed"]
	if m is String:
		return (m as String).to_lower() in ["recovered", "done", "complete", "completed", "yes"]
	return false


func lines() -> PackedStringArray:
	var host_v68 = load("res://fps/v68/survnet/survnet.gd").end_lines(surv)   # V68 SURVNET: a joiner's mirror shows the host's end screen
	if host_v68 != null:
		return host_v68
	var s: Dictionary = surv.summary()
	var bg = surv.get_node_or_null("SurvBaseGuns")
	var gun_kills := int(bg.stats.kills) if bg != null else 0
	gun_kills += load("res://fps/v68/fortturret/fortturret.gd").end_kills(surv)   # V68 FORTTURRET: the fortress turrets' kills are base-gun kills (0 off)
	var aa_downs := int(bg.stats.craft_downed) if bg != null else 0
	var killed := int(stats.kills_cov)
	var out := PackedStringArray()
	out.append("FIREBASE COMMAND HAS FALLEN")
	out.append("Time survived  %s    (%s)" % [surv.mmss(float(s.clock_s)), String(s.get("difficulty", "standard")).capitalize()])
	out.append("Kills  %d    Highest rank faced  %s" % [killed, String(s.get("rank_peak", "")) if String(s.get("rank_peak", "")) != "" else "-"])   # V67 talk: time survived, kills, highest rank faced
	out.append("Dropships downed  %d  (base AA gun %d)" % [int(s.ships_downed), aa_downs])
	out.append("Amalgam killed  %d  (base guns %d, on foot and squad %d)" % [killed, mini(gun_kills, killed), maxi(0, killed - gun_kills)])
	load("res://fps/v68/fortturret/fortturret.gd").end_line(surv, out)   # V68 FORTTURRET: each turret's own kills and craft (no line off)
	out.append("Bombers downed  %d    Titan Beetles killed  %d" % [int(s.bombers_downed), int(s.beetles_killed)])
	out.append("Crash site recovered  %s" % ("yes" if crash_recovered() else "no"))
	out.append("Esc · menu")
	return out


func _on_lost(reason: String, _survived: float, _past: float) -> void:
	if shown:
		return
	shown = true
	_hud_text()
	var L := lines()
	surv.say("SURVIVAL END SCREEN (%s): %s" % [reason, " | ".join(L)])
	if hud == null:
		return
	var box := PanelContainer.new()
	box.name = "SurvEndScreen"
	box.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.03, 0.05, 0.06, 0.86)
	sb.border_color = Color("9fe5d6")
	sb.set_border_width_all(2)
	sb.set_content_margin_all(28)
	box.add_theme_stylebox_override("panel", sb)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 10)
	box.add_child(col)
	for i in L.size():
		var l := Label.new()
		l.text = L[i]
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.add_theme_font_size_override("font_size", 34 if i == 0 else (26 if i <= 2 else 20))
		l.modulate = Color("ff8a6a") if i == 0 else (Color("ffe6a0") if i == 2 else Color("e8f4f2"))
		col.add_child(l)
	hud.add_child(box)
	box.reset_size()
	box.position = (box.get_viewport_rect().size - box.size) * 0.5 if box.get_viewport() != null else box.position
	panel = box
	if game.has_method("cancel_inputs"):
		game.cancel_inputs()


func summary() -> Dictionary:
	var s := stats.duplicate()
	s["hp"] = snappedf(hp, 0.1)
	s["hp_max"] = hp_max
	s["at"] = [snappedf(at.x, 0.1), snappedf(at.z, 0.1)]
	s["shown"] = shown
	return s
