## SIGHTNATIVE (9 Dec 2026, C++ lane): soldier sight checks in ONE native call per think instead of one GDScript _can_see (2 rays) per enemy,
## and the footstep-hearing scan's distance test in C++. Library res://bin/reach_sight.gdextension (class ReachSight, source in the package's native/).
## The one reader of data/v68/sightnative.json. Fiction: a video game.
##
## sightnative_v68 (OFF): brain._perceive's up-to-8 sight checks. Only PLAIN soldiers (soldier.gd bodies not riding a vehicle) go native; anything else
##   (the player or his seat, net proxies, NPC craft, fortress turrets, crew riding a vehicle) goes through brain._can_see exactly as before, at its own
##   place in the order, so every special rule inside _can_see (and its order, e.g. the 90 m range test before a turret exception) is untouched.
##   The ray budget (d.ray_budget, 2 a check) and d.stats.los_rays are spent and counted exactly as GDScript does; the rays use the same mask.
## hearnative_v68 (OFF): the feet loop iterates only the enemies C++ found within feet_m (+1 cm); the original test is kept, so it is exact.
## Exact = same answers. Flag on + library missing = one loud error, then the GDScript path (the probe goes red on native calls == 0).
## Env: REACH_SIGHTNATIVE_V68 / REACH_HEARNATIVE_V68 = on|off.  REACH_SIGHTNATIVE_SHADOW=1: the game runs the GDScript path and C++ runs beside it,
##   every answer compared (probe SIGHTNATIVE-SAME).  REACH_SIGHTNATIVE_COUNT=1: count the work (the before/after cost, values only).
##   REACH_SIGHTNATIVE_REPORT_S=N (v1.1): every N s of the director's clock print one cumulative SIGHTNATIVE-REPORT line, so ANY scene or probe
##   (e.g. a fortress-turret probe) reports the sight counters without the desert harness (tools/run_sight_turret.py reads the last line).
##   REACH_SIGHTNATIVE_CONTROL=cone (C++ cone 1.5x wide) | nohead (C++ skips the head ray) | hear_half (C++ hearing radius halved): planted failures.
extends RefCounted

const PATH := "res://data/v68/sightnative.json"
const CLASS_NAME := "ReachSight"
const MAX_CHECKS := 8

static var _cache: Dictionary = {}
static var _doc: Dictionary = {}
static var _loaded := false
static var _warned := false
static var _k = null
static var _kstate := 0           ## 0 not decided, 1 ready, 2 not available
static var _soldier_script = null
static var _crew = null
static var _mask := -1
static var shadow := OS.get_environment("REACH_SIGHTNATIVE_SHADOW") == "1"
static var report_s := float(OS.get_environment("REACH_SIGHTNATIVE_REPORT_S")) if OS.get_environment("REACH_SIGHTNATIVE_REPORT_S").is_valid_float() else 0.0
static var _next_report := report_s
static var counting := shadow or report_s > 0.0 or OS.get_environment("REACH_SIGHTNATIVE_COUNT") == "1"
static var control := OS.get_environment("REACH_SIGHTNATIVE_CONTROL").to_lower()
static var stats := {"perceives": 0, "cands": 0, "gd_calls": 0, "gd_nonsoldier": 0, "native_calls": 0, "native_rays": 0, "rays": 0, "query_objects": 0,
	"shadow_checks": 0, "shadow_cands": 0, "shadow_diff": 0, "shadow_budget_checks": 0, "shadow_budget_diff": 0, "first_diff": "",
	"hear_scans": 0, "hear_gd_iter": 0, "hear_native": 0, "hear_shadow_diff": 0}


static func flag(name: String) -> bool:
	if _cache.has(name):
		return bool(_cache[name])
	var env := OS.get_environment("REACH_" + name.to_upper()).to_lower()
	var v := false
	if env == "on":
		v = true
	elif env == "off":
		v = false
	else:
		if not _loaded:
			_loaded = true
			var f := FileAccess.open(PATH, FileAccess.READ)
			if f != null:
				var dd = JSON.parse_string(f.get_as_text())
				if dd is Dictionary:
					_doc = dd
		v = bool((_doc.get("flags", {}) as Dictionary).get(name, false))
	_cache[name] = v
	return v


static func kern():
	if _kstate == 0:
		_kstate = 2
		if flag("sightnative_v68") or flag("hearnative_v68") or shadow:
			if not ClassDB.class_exists(CLASS_NAME):
				if not _warned:
					_warned = true
					push_error("SIGHTNATIVE: switch on but the C++ library did not load (res://bin/reach_sight.gdextension); using GDScript")
					print("SIGHTNATIVE ERROR: library missing, GDScript path")
			else:
				_k = ClassDB.instantiate(CLASS_NAME)
				_k.set_control({"cone": 1, "nohead": 2, "hear_half": 3}.get(control, 0))
				_kstate = 1
	return _k if _kstate == 1 else null


## the native path is live (shadow runs the GDScript path for real)
static func sight_live() -> bool:
	return not shadow and flag("sightnative_v68") and kern() != null


static func _plain(e) -> bool:
	if _soldier_script == null:
		_soldier_script = load("res://fps/merge02/soldier.gd")
		_crew = load("res://fps/v58/crew_v58.gd")
	return e is Node and (e as Node).get_script() == _soldier_script and not _crew.riding(e)


static func _mask_los() -> int:
	if _mask < 0:
		_mask = int((load("res://fps/merge02/director.gd") as GDScript).get_script_constant_map().get("MASK_LOS", 5))
	return _mask


## ---- sight: brain._perceive calls begin() before its check loop, vis() in place of _can_see(e), end() after the loop -------------------------

static func begin(b, near: Array):
	if not (sight_live() or counting):
		return null
	var st := {"near": near, "res": PackedInt32Array(), "upto": 0, "gd": PackedInt32Array(), "budget0": int(b.d.ray_budget), "rays0": int(b.d.stats.los_rays), "dry": null, "dry_n": 0, "dry_all": false}
	st.res.resize(MAX_CHECKS)
	stats.perceives += 1
	stats.cands += mini(MAX_CHECKS, near.size())
	if shadow and kern() != null:
		var pre: Dictionary = _prefix(b, near, 0)
		st.dry_n = int(pre.n)
		st.dry_all = int(pre.n) == mini(MAX_CHECKS, near.size())
		if int(pre.n) > 0:
			st.dry = _see(b, pre, int(b.d.ray_budget))
	return st


static func vis(b, st: Dictionary, idx: int, e) -> bool:
	if not sight_live():
		stats.gd_calls += 1
		if not _plain(e):
			stats.gd_nonsoldier += 1
		var v: bool = b._can_see(e)
		if shadow:
			st.gd.append(1 if v else 0)
		return v
	if idx < int(st.upto):
		return st.res[idx] == 1
	if not _plain(e):   # the player, his seat, proxies, craft, turrets, riders: exactly as before, at their own place in the order
		st.upto = idx + 1
		stats.gd_calls += 1
		stats.gd_nonsoldier += 1
		return b._can_see(e)
	var pre: Dictionary = _prefix(b, st.near, idx)
	var r = _see(b, pre, int(b.d.ray_budget))
	if r == null:
		st.upto = idx + 1
		stats.gd_calls += 1
		return b._can_see(e)
	b.d.ray_budget = r[1]
	b.d.stats.los_rays += r[2]
	stats.native_calls += 1
	stats.native_rays += r[2]
	for j in int(r[0]):
		st.res[idx + j] = r[3 + j]
	st.upto = idx + int(r[0])
	return st.res[idx] == 1


static func end(b, st: Dictionary) -> void:
	var rays: int = int(b.d.stats.los_rays) - int(st.rays0)
	if report_s > 0.0 and float(b.d.clock) >= _next_report:
		_next_report += report_s
		print("SIGHTNATIVE-REPORT t=%.1f sight=%s nonsoldier=%d shadow_cands=%d shadow_diff=%d budget_checks=%d budget_diff=%d hear_diff=%d native_calls=%d gd_calls=%d rays=%d lib=%s first='%s'" % [
			float(b.d.clock), "shadow" if shadow else ("on" if sight_live() else "off"), int(stats.gd_nonsoldier), int(stats.shadow_cands), int(stats.shadow_diff),
			int(stats.shadow_budget_checks), int(stats.shadow_budget_diff), int(stats.hear_shadow_diff), int(stats.native_calls), int(stats.gd_calls), int(stats.rays),
			"loaded" if kern() != null else "missing", stats.first_diff])
	stats.rays += rays
	if not sight_live():
		stats.query_objects += rays          # GDScript: one PhysicsRayQueryParameters3D made per ray (the native kernel reuses one)
	if shadow and st.dry != null:
		var dry: PackedInt32Array = st.dry
		var gd: PackedInt32Array = st.gd
		stats.shadow_checks += 1
		for j in mini(int(st.dry_n), gd.size()):
			stats.shadow_cands += 1
			if dry[3 + j] != gd[j]:
				stats.shadow_diff += 1
				if stats.first_diff == "":
					stats.first_diff = "sight: soldier %s candidate %d C++ %d GDScript %d" % [str(b.s.id), j, dry[3 + j], gd[j]]
		if bool(st.dry_all) and gd.size() == int(st.dry_n):
			stats.shadow_budget_checks += 1
			if int(dry[1]) != int(b.d.ray_budget) or int(dry[2]) != rays:
				stats.shadow_budget_diff += 1
				if stats.first_diff == "":
					stats.first_diff = "budget: soldier %s C++ %d/%d rays GDScript %d/%d" % [str(b.s.id), dry[1], dry[2], b.d.ray_budget, rays]


## candidates from `from` up to the first non-plain one (at most MAX_CHECKS in all), gathered with the same functions _can_see uses
static func _prefix(b, near: Array, from: int) -> Dictionary:
	var chest := PackedVector3Array()
	var head := PackedVector3Array()
	var cached := PackedInt32Array()
	var stop := mini(MAX_CHECKS, near.size())
	for j in range(from, stop):
		var e = near[j][1]
		if not _plain(e):
			break
		chest.append(e.chest_pos())
		head.append(e.head_pos())
		cached.append(1 if bool(b.beliefs.get(e.id, {}).get("los", false)) else 0)
	return {"n": chest.size(), "chest": chest, "head": head, "cached": cached}


static func _see(b, pre: Dictionary, budget: int):
	var sc: Dictionary = b.ai.sight
	var cfg := PackedFloat64Array([float(sc.max_m), float(sc.allround_m), float(sc.near_m), float(sc.mid_m), float(sc.near_deg), float(sc.mid_deg), float(sc.far_deg)])
	var r: PackedInt32Array = _k.see(b.d.get_world_3d().direct_space_state, b.s.eye_pos(), b.s.forward(), cfg, pre.chest, pre.head, pre.cached, budget, _mask_los())
	if r.size() < 3 or r[0] < 0:
		return null
	return r


## ---- hearing: the feet loop iterates feet(b, enemies, feet_m) instead of enemies; its own test is unchanged -------------------------------

static func feet(b, enemies: Array, feet_m: float) -> Array:
	if counting:
		stats.hear_scans += 1
	var live: bool = not shadow and flag("hearnative_v68") and kern() != null
	if not live and not shadow:
		if counting:
			stats.hear_gd_iter += enemies.size()
		return enemies
	var k = kern()
	if k == null:
		stats.hear_gd_iter += enemies.size()
		return enemies
	var me: Vector3 = b.s.global_position
	var idx: PackedInt32Array = k.near_nodes(me, enemies, feet_m)
	var out: Array = []
	for i in idx:
		out.append(enemies[i])
	if shadow:   # the game keeps the full list; check that C++ kept every enemy the original distance test passes
		for e in enemies:
			if e.global_position.distance_to(me) < feet_m and not out.has(e):
				stats.hear_shadow_diff += 1
				if stats.first_diff == "":
					stats.first_diff = "hearing: soldier %s dropped enemy %s" % [str(b.s.id), str(e.id)]
		stats.hear_gd_iter += enemies.size()
		return enemies
	stats.hear_native += 1
	stats.hear_gd_iter += out.size()
	return out
