## J-20261128-101 (Claude2, 29 Nov 2026): playtest #65 "tank-shell splash radius and damage a little bit more" (Costa; Claude1 proposed about +25%).
## Switch splashup_v66: env REACH_SPLASHUP_V66=on|off beats data/v66/splashup.json; default OFF = the tree before J-101, exactly.
## What it scales (read from the master, J-101 handback): the player's shell radius (veh2.json rounds: Scorpion 7 m, Wraith 9 m, V61's Wraith row 16 m), which is
## also the drawn blast ball's radius and VehDmg.shell_hit's falloff; the player's shell vehicle damage (vehdmg.json guns.shell: Scorpion 160, Wraith 150);
## the AI crew's splash gun (vehcrew.json: Scorpion 160 dmg / 5 m, Wraith 150 / 6 m, V61 radius 16 m), whose blast ball is sized by the same radius.
## The hooks: fps/v61/veh/shell.gd apply() and crew_gun(), fps/v58/vehdmg_v58.gd shell_spec(). Nothing is written into a loader's cached dictionary (copies only).
## Claude1's ruling (29 Nov 22:44Z): do not stack on J-97 #23. Costa's "a little more" was measured against 7 m (c1light, no shellkill); shellkill_v66's 10 m
## (about +43%) already covers it. So whenever shellkill_v66 is on, this switch does nothing (active() is false) and shellkill's radius wins; the drawn blast ball is
## sized by whichever radius _detonate ends with, so it stays matched either way.
## Fiction: a video game.
extends RefCounted

const PATH := "res://data/v66/splashup.json"
static var _d = null
static var _on := -1
static var _sk := -1
static var stats := {"rounds": 0, "crew": 0, "spec": 0}


static func _read() -> Dictionary:
	if _d == null:
		var t := FileAccess.get_file_as_string(PATH)
		var v = JSON.parse_string(t) if t != "" else null
		_d = v if v is Dictionary else {}
	return _d


static func on() -> bool:
	if _on < 0:
		var env := OS.get_environment("REACH_SPLASHUP_V66").strip_edges().to_lower()
		if env in ["on", "1", "true"]:
			_on = 1
		elif env in ["off", "0", "false"]:
			_on = 0
		else:
			_on = 1 if bool((_read().get("flags", {}) as Dictionary).get("splashup_v66", false)) else 0
	return _on == 1


## J-97 #23's switch, read through J-97's own loader when it is in the tree (it is not in the master yet: then false).
static func shellkill_on() -> bool:
	if _sk < 0:
		var lp := "res://fps/v66/l2feel/loader.gd"
		_sk = 1 if (ResourceLoader.exists(lp) and bool(load(lp).flag("shellkill_v66"))) else 0
	return _sk == 1


## The switch on AND shellkill_v66 off (Claude1 22:44Z: never stacked).
static func active() -> bool:
	return on() and not shellkill_on()


## Gauges only: forget the cached switch so a probe can flip it through the environment.
static func reset() -> void:
	_on = -1
	_sk = -1
	stats = {"rounds": 0, "crew": 0, "spec": 0}


static func value(key: String, d):
	return (_read().get("values", {}) as Dictionary).get(key, d)


## Gauge red controls (REACH_SPLASHUP_CONTROL): "noradius" (the radius is left as it was), "nodamage" (the damage is left as it was).
static func control() -> String:
	return OS.get_environment("REACH_SPLASHUP_CONTROL").strip_edges().to_lower()


static func listed(actor_id: String) -> bool:
	return (value("actors", []) as Array).has(actor_id)


static func radius_mul() -> float:
	return 1.0 if control() == "noradius" else float(value("radius_mul", 1.25))


static func damage_mul() -> float:
	return 1.0 if control() == "nodamage" else float(value("damage_mul", 1.25))


## The player's round row (vehicle_v58 rounds_cfg, after ShellV61). Returns cfg itself when off or not listed, else a copy with the radius scaled.
static func rounds(actor_id: String, cfg: Dictionary) -> Dictionary:
	if not active() or cfg.is_empty() or not listed(actor_id) or not cfg.has("radius"):
		return cfg
	var out: Dictionary = cfg.duplicate()
	out["radius"] = float(cfg.radius) * radius_mul()
	stats.rounds = int(stats.rounds) + 1
	return out


## The AI crew's gun row (crew_v58, after ShellV61.crew_gun). Only splash guns; a copy with radius and damage scaled.
static func crew(vid: String, gdef: Dictionary) -> Dictionary:
	if not active() or gdef.is_empty() or not listed(vid) or String(gdef.get("kind", "")) != "splash":
		return gdef
	var out: Dictionary = gdef.duplicate()
	out["radius"] = float(gdef.get("radius", 5.0)) * radius_mul()
	out["damage"] = float(gdef.get("damage", 100.0)) * damage_mul()
	stats.crew = int(stats.crew) + 1
	return out


## The row VehDmg.shell_spec found for actor_id (rows: the vehdmg.json guns.shell table). A copy with the damage scaled; the Grizzly takes the Scorpion's row
## when it has none of its own (#21 ruling: each Grizzly shell = one Scorpion shell).
static func spec(actor_id: String, sp: Dictionary, rows: Dictionary) -> Dictionary:
	if not active() or not listed(actor_id):
		return sp
	var src := sp
	if not rows.has(actor_id) and actor_id == "grizzly":
		src = rows.get(String(value("grizzly_from", "scorpion")), sp)
	var out: Dictionary = src.duplicate()
	out["damage"] = float(src.get("damage", 150.0)) * damage_mul()
	stats.spec = int(stats.spec) + 1
	return out
