## RAMGATE package 2 (Claude2, 1 Dec 2026; Costa's ruling 01:38Z via Claude1): a ram is DAMAGE scaled by momentum against the target's
## armour class, not an instant kill. Behind ramgate_v66 (OFF). Fiction: a video game.
## Off: ramkill.gd's own rule, exactly (a hull under min_mass never rams; a kill needs heavy_mass and kill_mps; slower = hurt_per_mps x speed).
## On:  p = hull mass x ground speed.
##   speed < hit_mps or p < shove_p: nothing.   friend: shoved, never hurt.   speed < kill_mps (the 5 m/s floor): shoved, no damage.
##   else damage = at_ref[class] x (target's full pool, hp + shield) x p / ref_p, where ref_p = the Dung Beetle at top speed.
##   damage >= what the target has left: killed (with deathclips_v66 on, a clip by speed). Less: hurt by it and shoved (J-102 ramfeel carry + flinch).
## So at_ref is the share of a full pool one top-speed Dung Beetle ram takes: light 2.0 (dies from half that momentum), medium 1.3,
## heavy 0.75 (lives on 25%), armoured 0.5 (lives on 50%). A heavy hull at speed carries many times ref_p and still kills them all.
## Red (unit RG-RED, probe RG-IRONBACK): an Ironback must survive a top-speed Dung Beetle ram; the old rule (and the pkg_1 kill gate) kill it.
extends RefCounted

const PATH := "res://data/v66/ramgate.json"
static var _d = null
static var _on := -1
static var stats := {"kills": 0, "hurts": 0, "shoves": 0, "none": 0}


static func _read() -> Dictionary:
	if _d == null:
		var t := FileAccess.get_file_as_string(PATH)
		var v = JSON.parse_string(t) if t != "" else null
		_d = v if v is Dictionary else {}
	return _d


static func on() -> bool:
	if _on < 0:
		var env := OS.get_environment("REACH_RAMGATE_V66").strip_edges().to_lower()
		if env in ["on", "1", "true"]:
			_on = 1
		elif env in ["off", "0", "false"]:
			_on = 0
		else:
			_on = 1 if bool((_read().get("flags", {}) as Dictionary).get("ramgate_v66", false)) else 0
	return _on == 1


static func reset() -> void:
	_on = -1
	_ctl = "?"


static var _ctl := "?"
## Red controls for the gauges only (env REACH_RAMGATE_CONTROL): "instakill" = package 1's rule (any enemy at p >= 12,000 and the floor dies),
## "oldrule" = ramkill's own rule with the switch on. Unset in the game.
static func control() -> String:
	if _ctl == "?":
		_ctl = OS.get_environment("REACH_RAMGATE_CONTROL").strip_edges().to_lower()
	return _ctl


static func _vals() -> Dictionary:
	return _read().get("values", {}) as Dictionary


static func num(key: String, d: float) -> float:
	return float(_vals().get(key, d))


## the Dung Beetle at top speed (kg m/s)
static func ref_p() -> float:
	return maxf(1.0, num("ref_mass_kg", 1400.0) * num("ref_top_mps", 22.0))


static func at_ref(klass: String) -> float:
	var c: Dictionary = _vals().get("classes", {}) as Dictionary
	var dflt := {"light": 2.0, "medium": 1.3, "heavy": 0.75, "armoured": 0.5}
	return float(c.get(klass, dflt.get(klass, 1.0)))


## A soldier's armour class: meta ram_class if set, then its rank (Highborn) if it has one, then its type id (exact, then "prefix*"), then its full pool size.
static func class_of(s) -> String:
	if s.has_meta("ram_class"):
		return String(s.get_meta("ram_class"))   # set by content (or a probe's stand-in body)
	var rank := _rank(s)
	if rank != "":
		var rk: Dictionary = _vals().get("ranks", {}) as Dictionary
		if rk.has(rank):
			return String(rk[rank])
	var tid := String(s.get("type_id")) if s.get("type_id") != null else ""
	var ty: Dictionary = _vals().get("types", {}) as Dictionary
	if ty.has(tid):
		return String(ty[tid])
	var best := ""
	var best_len := -1
	for k in ty:
		var ks := String(k)
		if ks.ends_with("*") and tid.begins_with(ks.trim_suffix("*")) and ks.length() > best_len:
			best = String(ty[k])
			best_len = ks.length()
	if best != "":
		return best
	return class_by_pool(_pool_max(s))


static func class_by_pool(pool: float) -> String:
	var cuts: Array = _vals().get("pool_cuts", [150.0, 260.0, 500.0])
	if pool < float(cuts[0]):
		return "light"
	if pool < float(cuts[1]):
		return "medium"
	if pool < float(cuts[2]):
		return "heavy"
	return "armoured"


static func _rank(s) -> String:
	for key in ["rank", "j108_rank", "highborn_rank", "kit_rank"]:
		if s.has_meta(key):
			return String(s.get_meta(key)).to_lower()
		var p = s.get(key)
		if p != null and String(p) != "":
			return String(p).to_lower()
	return ""


static func _pool_max(s) -> float:
	return float(s.get("max_hp") if s.get("max_hp") != null else 100.0) + float(s.get("max_shield") if s.get("max_shield") != null else 0.0)


static func _pool_now(s) -> float:
	return float(s.get("hp") if s.get("hp") != null else 100.0) + float(s.get("shield") if s.get("shield") != null else 0.0)


## The pure rule (unit-tested). Returns {"act": "kill"|"shove"|"none", "dmg": pool damage}.
## rk = ramkill's json (hit_mps, kill_mps). With gate=false: ramkill's own rule (min_mass, heavy_mass, hurt_per_mps), for the red.
static func outcome(mass: float, speed: float, enemy: bool, klass: String, pool_max: float, pool_now: float, rk: Dictionary, gate: bool) -> Dictionary:
	if speed < float(rk.get("hit_mps", 2.0)):
		return {"act": "none", "dmg": 0.0}
	var kill_mps := float(rk.get("kill_mps", 5.0))
	if gate and control() == "oldrule":
		gate = false
	if gate and control() == "instakill":
		var pk := mass * speed
		if pk < num("shove_p", 3000.0):
			return {"act": "none", "dmg": 0.0}
		return {"act": "kill", "dmg": 100000.0} if enemy and pk >= 12000.0 and speed >= kill_mps else {"act": "shove", "dmg": 0.0}
	if not gate:
		if mass < float(rk.get("min_mass", 1500.0)):
			return {"act": "none", "dmg": 0.0}
		if enemy and mass >= float(rk.get("heavy_mass", 2500.0)) and speed >= kill_mps:
			return {"act": "kill", "dmg": 100000.0}
		var h := float(rk.get("hurt_per_mps", 12.0)) * speed if enemy else 0.0
		return {"act": "kill" if enemy and h >= pool_now else "shove", "dmg": h}
	var p := mass * speed
	if p < num("shove_p", 3000.0):
		return {"act": "none", "dmg": 0.0}
	if not enemy or speed < kill_mps:
		return {"act": "shove", "dmg": 0.0}
	var dmg := at_ref(klass) * pool_max * p / ref_p()
	if dmg >= pool_now:
		return {"act": "kill", "dmg": dmg}
	return {"act": "shove", "dmg": dmg}


## For ramkill / the swept check: the outcome for hull v at `speed` on soldier s.
static func for_soldier(v, s, speed: float, enemy: bool, rk: Dictionary) -> Dictionary:
	var o := outcome(float(v.mass), speed, enemy, class_of(s), _pool_max(s), _pool_now(s), rk, true)
	stats[("kills" if o.act == "kill" else ("hurts" if float(o.dmg) > 0.0 else ("shoves" if o.act == "shove" else "none")))] += 1
	return o


## The damage to pass to take_damage(…, "torso", …) for a surviving enemy (the torso multiplier undone, so the pool loses exactly o.dmg).
static func hurt_amount(v, s, speed: float, rk: Dictionary) -> float:
	var o := outcome(float(v.mass), speed, true, class_of(s), _pool_max(s), _pool_now(s), rk, true)
	var tm := 1.0
	var cfg = load("res://fps/merge02/cfg.gd") if ResourceLoader.exists("res://fps/merge02/cfg.gd") else null
	if cfg != null and cfg.has_method("doc"):
		var hm = (cfg.doc() as Dictionary).get("hit_multipliers", {})
		if hm is Dictionary:
			tm = maxf(0.01, float((hm as Dictionary).get("torso", 1.0)))
	return float(o.dmg) / tm


## pkg_1's call, kept for anything that used it: "kill" | "shove" | "none" for a light-class target with a 100 pool.
static func decide(mass: float, speed: float, enemy: bool, rk: Dictionary, gate: bool) -> String:
	return String(outcome(mass, speed, enemy, "light", 100.0, 100.0, rk, gate).act)
