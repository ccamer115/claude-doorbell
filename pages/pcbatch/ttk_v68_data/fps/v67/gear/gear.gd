## V67 GEARDMG (geardmg_v67; Claude1, 2 Dec 2026; Costa 2 Dec: "wheels can be shot out (drives differently); tracked vehicles have heavily armoured tread zones that break and drag").
## Astra (ST-10) makes the zones and the damaged art; this file is the live driving: which zone a round lands on, its hit points, what a broken one does to the drive.
## Data: data/v67/gear.json. Switch geardmg_v67 (env REACH_GEARDMG_V67=on|off); OFF = V66 exactly (every entry point returns before touching anything).
## Hooks (one line each): vehdmg_v58 player_round / soldier_round / shell_hit / splash / repair, rover controller tick (after the grip loop), vehicle_v58 _hover_tick (thrust, yaw, end).
## Fiction: a video game.
extends RefCounted

const DATA := "res://data/v67/gear.json"
const ZIDS := ["FL", "FR", "RL", "RR"]
const NAMES := {"FL": "Front-left", "FR": "Front-right", "RL": "Rear-left", "RR": "Rear-right"}

## gauge controls only (tests/v67gear/gear_core.gd); never set in the game
static var control_nozone := false     ## no round ever lands on a zone (hull only)
static var control_nodrive := false    ## zones break but the drive is untouched

static var _data = null
static var _net = null      ## gearnet.gd (loaded, not preloaded: it preloads this file)
static var _flag = null


static func data() -> Dictionary:
	if _data == null:
		var d = JSON.parse_string(FileAccess.get_file_as_string(DATA)) if FileAccess.file_exists(DATA) else null
		_data = d if d is Dictionary else {}
	return _data


static func on() -> bool:
	if _flag == null:
		var env := OS.get_environment("REACH_GEARDMG_V67").strip_edges().to_lower()
		_flag = (env == "on") if env in ["on", "off"] else bool((data().get("flags", {}) as Dictionary).get("geardmg_v67", false))
	return bool(_flag)


static func val(k: String, d = null):
	return (data().get("values", {}) as Dictionary).get(k, d)


static func kcfg(kind: String, k: String, d = 0.0):
	return (val(kind, {}) as Dictionary).get(k, d)


static func rid(v) -> String:
	var r = v.get("row")
	if r is Dictionary and (r as Dictionary).has("id"):
		return String(r.id)
	return String(v.get("actor_id")) if v.get("actor_id") != null else ""


static func kind(v) -> String:
	if v == null or not is_instance_valid(v):
		return ""
	return String(((val("rows", {}) as Dictionary).get(rid(v), {}) as Dictionary).get("kind", ""))


## The vehicle's zones, built on first use: {zid: {hp, max, broken, lp (local point), r (wheel radius) , w (the VehicleWheel3D)}}
static func state(v) -> Dictionary:
	if v.has_meta("gear_v67"):
		return v.get_meta("gear_v67")
	var s := {}
	var k := kind(v)
	if k == "wheel":
		var wheels: Array = v.get("wheels") if v.get("wheels") != null else []
		var any_steer := false
		for w in wheels:
			any_steer = any_steer or bool((w as VehicleWheel3D).use_as_steering)
		for w in wheels:
			var lp: Vector3 = (w as Node3D).position
			var front: bool = bool(w.use_as_steering) if any_steer else lp.z < 0.0
			var zid: String = ("F" if front else "R") + ("L" if lp.x < 0.0 else "R")
			if s.has(zid):
				continue
			s[zid] = {"hp": float(kcfg(k, "hp", 120.0)), "max": float(kcfg(k, "hp", 120.0)), "broken": false, "lp": lp, "r": float(w.wheel_radius), "w": w}
	elif k == "tread":
		for p in (v.get("hover_pts") if v.get("hover_pts") != null else []):
			var zid: String = ("F" if (p as Vector3).z < 0.0 else "R") + ("L" if (p as Vector3).x < 0.0 else "R")
			if not s.has(zid):
				s[zid] = {"hp": float(kcfg(k, "hp", 960.0)), "max": float(kcfg(k, "hp", 960.0)), "broken": false, "lp": p, "r": 0.0, "w": null}
	v.set_meta("gear_v67", s)
	return s


static func broken(v, zid: String) -> bool:
	if not on() or v == null or not is_instance_valid(v) or not v.has_meta("gear_v67"):
		return false
	return bool(((v.get_meta("gear_v67") as Dictionary).get(zid, {}) as Dictionary).get("broken", false))


static func broken_count(v) -> int:
	if not v.has_meta("gear_v67"):
		return 0
	var n := 0
	for z in (v.get_meta("gear_v67") as Dictionary).values():
		n += 1 if bool(z.broken) else 0
	return n


## The zone a round's hit point `at` (world) lands on, or "".
static func zone_at(v, at: Vector3) -> String:
	if control_nozone or not at.is_finite():
		return ""
	var k := kind(v)
	var s := state(v)
	var lp: Vector3 = (v as Node3D).to_local(at)
	var best := ""
	var bd := INF
	for zid in s:
		var z: Dictionary = s[zid]
		if k == "wheel":
			var d: float = lp.distance_to(z.lp)
			if d <= float(z.r) + float(kcfg(k, "hit_margin_m", 0.35)) and d < bd:
				best = zid
				bd = d
		elif k == "tread":
			if absf(lp.x) < float(kcfg(k, "side_min_m", 1.4)) or lp.y > (z.lp as Vector3).y + float(kcfg(k, "band_up_m", 0.7)) or signf(lp.x) != signf((z.lp as Vector3).x):
				continue
			var d2: float = Vector2(lp.x - z.lp.x, lp.z - z.lp.z).length()
			if d2 < bd:
				best = zid
				bd = d2
	return best


static func net():
	if _net == null:
		_net = load("res://fps/v67/gear/gearnet.gd")
	return _net


## A round (rifle, soldier, vehicle gun) that already wore the hull: its share on the zone under its hit point.
## On a net joiner the round goes to the host instead (gearnet.gd): the host's state comes back and is the only one shown.
static func hit(game, v, at: Vector3, raw: float, cls: String) -> void:
	if not on() or kind(v) == "" or raw <= 0.0:
		return
	if net().is_joiner():
		net().claim(v, at, raw, cls)
		return
	var zid := zone_at(v, at)
	if zid != "":
		_wear(game, v, zid, raw * float((kcfg(kind(v), "share", {}) as Dictionary).get(cls, 1.0)))


## A shell or a burst at `at`: every zone inside `radius` takes its share, falling to nothing at the edge (counted from the zone's own edge).
static func blast(game, v, at: Vector3, radius: float, dmg: float, cls: String) -> void:
	if not on() or kind(v) == "" or dmg <= 0.0 or control_nozone or not at.is_finite() or net().is_joiner():   # a joiner shows the host's state only
		return
	var k := kind(v)
	var share: float = float((kcfg(k, "share", {}) as Dictionary).get(cls, 1.0))
	var s := state(v)
	for zid in s:
		var z: Dictionary = s[zid]
		var size: float = float(z.r) if k == "wheel" else float(kcfg(k, "size_m", 0.8))
		var d: float = maxf(0.0, (v as Node3D).to_global(z.lp).distance_to(at) - size)
		if d <= radius:
			_wear(game, v, zid, dmg * (1.0 - d / maxf(radius, 0.01)) * share)


static func _wear(game, v, zid: String, take: float) -> void:
	var z: Dictionary = state(v)[zid]
	if bool(z.broken) or take <= 0.0:
		return
	z.hp = maxf(0.0, float(z.hp) - take)
	if float(z.hp) > 0.0:
		return
	_break(game, v, zid)
	net().note_change()


static func _break(game, v, zid: String) -> void:
	var z: Dictionary = state(v)[zid]
	z.hp = 0.0
	z.broken = true
	if kind(v) == "wheel" and not control_nodrive and z.w != null and is_instance_valid(z.w):
		(z.w as VehicleWheel3D).wheel_radius = maxf(float(kcfg("wheel", "rim_min_radius_m", 0.2)), float(z.r) - float(kcfg("wheel", "rim_drop_m", 0.24)))
	var seated: bool = game != null and game.get("possession") != null and game.possession.seat == v
	if seated:
		game.possession.message = "%s %s" % [NAMES.get(zid, zid), String(kcfg(kind(v), "label", "broken"))]


## The broken zones as bits (FL 1, FR 2, RL 4, RR 8): what the host sends.
static func mask(v) -> int:
	if not v.has_meta("gear_v67"):
		return 0
	var m := 0
	var s: Dictionary = v.get_meta("gear_v67")
	for i in ZIDS.size():
		if s.has(ZIDS[i]) and bool(s[ZIDS[i]].broken):
			m |= 1 << i
	return m


## A joiner: the host's mask, made true on this copy (a zone breaks the same way; a cleared mask is a repair).
static func apply_mask(game, v, m: int) -> void:
	if not on() or kind(v) == "" or m == mask(v):
		return
	if m == 0:
		clear(v)
		return
	var s := state(v)
	for i in ZIDS.size():
		var zid: String = ZIDS[i]
		if not s.has(zid):
			continue
		var want := (m >> i) & 1 == 1
		if want and not bool(s[zid].broken):
			_break(game, v, zid)
		elif not want and bool(s[zid].broken):
			s[zid].broken = false
			s[zid].hp = float(s[zid].max)
			if s[zid].w != null and is_instance_valid(s[zid].w):
				(s[zid].w as VehicleWheel3D).wheel_radius = float(s[zid].r)


## vehdmg_v58.repair: everything back.
static func clear(v) -> void:
	if v == null or not is_instance_valid(v) or not v.has_meta("gear_v67"):
		return
	if broken_count(v) > 0:
		net().note_change()
	for z in (v.get_meta("gear_v67") as Dictionary).values():
		if z.w != null and is_instance_valid(z.w):
			(z.w as VehicleWheel3D).wheel_radius = float(z.r)
	v.remove_meta("gear_v67")


# ---- driving ------------------------------------------------------------------------------------------------------------------------------------------------

## Rover controller tick, after it set every wheel's grip: a wheel on its rim grips little and scrapes (a drag force at its hub against that corner's ground speed).
static func wheel_step(v, _dt: float) -> void:
	if not on() or control_nodrive or not v.has_meta("gear_v67") or broken_count(v) == 0:
		return
	var s: Dictionary = v.get_meta("gear_v67")
	var g: float = float(ProjectSettings.get_setting("physics/3d/default_gravity", 9.8))
	var n: int = maxi(1, s.size())
	for zid in s:
		var z: Dictionary = s[zid]
		if not bool(z.broken) or z.w == null or not is_instance_valid(z.w):
			continue
		var w: VehicleWheel3D = z.w
		w.wheel_friction_slip = float(kcfg("wheel", "rim_slip", 0.5))
		if not w.is_in_contact():
			continue
		var r: Vector3 = (v as Node3D).to_global(z.lp) - v.global_position
		var vp: Vector3 = v.linear_velocity + v.angular_velocity.cross(r)
		vp.y = 0.0
		var sp := vp.length()
		if sp < 0.05:
			continue
		var f: float = float(kcfg("wheel", "rim_mu", 0.9)) * float(v.mass) * g / float(n) * clampf(sp / 1.0, 0.0, 1.0)
		v.apply_force(-vp / sp * f, r)


## _hover_tick: the share of drive the working treads still give.
static func drive_frac(v) -> float:
	if not on() or control_nodrive or kind(v) != "tread" or not v.has_meta("gear_v67"):
		return 1.0
	return maxf(0.0, 1.0 - float(kcfg("tread", "drive_loss", 0.25)) * broken_count(v))


## _hover_tick: the yaw a dragging tread adds to the asked rate (toward its own side, with the direction of travel; the driver steers against it).
static func yaw_pull(v, vf: float, top: float) -> float:
	if not on() or control_nodrive or kind(v) != "tread" or not v.has_meta("gear_v67"):
		return 0.0
	var w := 0.0
	var s: Dictionary = v.get_meta("gear_v67")
	for zid in s:
		if bool(s[zid].broken):
			w += (1.0 if (s[zid].lp as Vector3).x < 0.0 else -1.0) * float(kcfg("tread", "yaw_pull_rad_s", 0.16)) * clampf(vf / maxf(top, 1.0), -1.0, 1.0)
	return w


## End of _hover_tick: a broken tread drags at its pod (a force against the ground speed, at that corner: it also slows the whole hull).
## No corner sag here: _hover_tick's levelling overwrites the tilt each tick, so a down force only pressed the hull into the ground (tried: the Bull stalled at 0.7 m/s).
static func hover_step(v, _dt: float, _kp: float) -> void:
	if not on() or control_nodrive or kind(v) != "tread" or not v.has_meta("gear_v67") or broken_count(v) == 0:
		return
	var s: Dictionary = v.get_meta("gear_v67")
	var vh: Vector3 = Vector3(v.linear_velocity.x, 0.0, v.linear_velocity.z)
	for zid in s:
		if not bool(s[zid].broken):
			continue
		var r: Vector3 = (v as Node3D).to_global(s[zid].lp) - v.global_position
		v.apply_force(-vh * float(v.mass) * float(kcfg("tread", "drag_k", 0.12)), r)
