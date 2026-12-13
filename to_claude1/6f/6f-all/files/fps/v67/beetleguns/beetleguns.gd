extends RefCounted
const SoldierHits := preload("res://fps/soldier_draw/soldier_hits.gd")   # rebuild 6a: queries on the hit layer (32) test soldier boxes here
## V67S4b BEETLEGUN (Claude1, 5 Dec 2026; tracker #123): the Titan Beetle's (row 'scarab') three guns, through the vehicle's own gun code (fps/v58/vehicle_v58.gd).
## Cause (S3): the row's effect_id strings are labels only (fps/v65/vehicles/loader.gd copies them; nothing reads them); the main gun lobbed the Wraith's mortar because
## tables_from 'wraith' gave it the Wraith's data/v58/veh2.json rounds row; the secondary ('via: pending') was never built; BARREL_FOCUS was never found.
## ON: setup() clears the lob, fire_main() replaces the main shot with a heavy plasma bolt, tick() works the secondary, the focus pivot and the beam.
## Hits: Amalgam fire hurts the other side (soldiers, the player on foot, vehicles and craft), the way the survival bombs do (surv._burst), team from VehDmg.team_of.
## Views (Rule 10): every body in the seat (the AI crew, the player driver in first person or the commander's 3D view) goes through the same vehicle tick.
## Switch beetleguns_v67 (data/v67/beetleguns.json; env REACH_BEETLEGUNS_V67=on|off wins). OFF: every call returns at once (V67S3 exactly). Fiction: a video game.
## Gauge controls (env REACH_BEETLEGUNS_CONTROL, never set in play): nopivot (the barrel never turns), nodmg (hits land no damage), nomask (the ray leaves out the player body),
## nowait (the main gun fires before its turret bears), noconverge (the beam keeps to the bore), nowatch (beam_node: no watchdog), oldlim (phase-1 focus yaw limit 0.35), phase1 (oldlim + noconverge + nolock: the checker's build), nolock (the beam does not lock onto the vehicle at the aim point).

const PATH := "res://data/v67/beetleguns.json"
const VehDmg := preload("res://fps/v58/vehdmg_v58.gd")
const Host := preload("res://fps/v65/vfx2/host.gd")
const BeamLook := preload("res://fps/v67/beetleguns/beam_node.gd")   # beamlook_v66 plus a feed watchdog (dark when the vehicle stops ticking)
const AirDmg := preload("res://fps/v66/crash/airdmg.gd")
const VehFix := preload("res://fps/v58/vehfix_v58.gd")
const Fix := preload("res://fps/v68/beetlefix/beetlefix.gd")   # V68 BEETLEFIX (beetlefix_v68): no damage through walls, shields first, slower top gun, slow sweeping beam (off: nothing)
const Slow := preload("res://fps/v68/beetleslow/beetleslow.gd")   # V68 BEETLESLOW (beetleslow_v68): slower, softer guns; real stepped bolts (off: nothing)
const MASK := 1 | 2 | 4 | 8 | 32   ## the vehicle gun's mask (world, vehicles, props, hitboxes) plus 2, the player's body (the director's MASK_SHOT has it: crew guns reach the player)
const META := "bg67"
const KEY := "dropmode_v65"

static var _on := -1
static var _doc: Dictionary = {}
static var _ctl := "?"
## gauge sensors (all Beetles): shots and hits per gun, damage dealt, beam seconds
static var stats := {"main_shots": 0, "main_hits": 0, "main_dmg": 0.0, "sec_shots": 0, "sec_hits": 0, "sec_dmg": 0.0, "beam_fires": 0, "beam_hits": 0, "beam_dmg": 0.0,
	"beam_on_s": 0.0, "beam_contact_s": 0.0, "last_beam_on_s": 0.0, "last_beam_contact_s": 0.0, "setups": 0, "main_held": 0, "main_max_off": 0.0}


static func on() -> bool:
	if _on < 0:
		var env := OS.get_environment("REACH_BEETLEGUNS_V67").strip_edges().to_lower()
		if env in ["on", "1", "true"]:
			_on = 1
		elif env in ["off", "0", "false"]:
			_on = 0
		else:
			_on = 1 if bool((doc().get("flags", {}) as Dictionary).get("beetleguns_v67", false)) else 0
	return _on == 1


## beamlock_v67 (default OFF, waits on Costa: it is an aim assist): the focus beam locks onto the enemy vehicle at the aim point and bends onto it (beam_cone).
## OFF: the beam runs along the true barrel line (the muzzle's forward; the pivot aims the barrel at the aim point) and stops on what it really meets.
## Env REACH_BEAMLOCK_V67=on|off wins.
static var _lock_on := -1
static func lock_on() -> bool:
	if _lock_on < 0:
		var env := OS.get_environment("REACH_BEAMLOCK_V67").strip_edges().to_lower()
		if env in ["on", "1", "true"]:
			_lock_on = 1
		elif env in ["off", "0", "false"]:
			_lock_on = 0
		else:
			_lock_on = 1 if bool((doc().get("flags", {}) as Dictionary).get("beamlock_v67", false)) else 0
	return _lock_on == 1


static func doc() -> Dictionary:
	if _doc.is_empty():
		var f := FileAccess.open(PATH, FileAccess.READ)
		var d = JSON.parse_string(f.get_as_text()) if f != null else null
		_doc = d if d is Dictionary else {"flags": {}, "values": {}}
	return _doc


static func val(key: String) -> Dictionary:
	var row := ((doc().get("values", {}) as Dictionary).get(key, {})) as Dictionary
	if Slow.on():   # V68 BEETLESLOW: bolt speed, beam front + sweep, damage scaled (data/v68/beetleslow.json)
		row = Slow.scaled(key, row)
	if Fix.on():   # V68 BEETLEFIX: scaled again on top (data/v68/beetlefix.json)
		return Fix.scaled(key, row)
	return row


static func control() -> String:
	if _ctl == "?":
		_ctl = OS.get_environment("REACH_BEETLEGUNS_CONTROL").strip_edges().to_lower()
	return _ctl


static func reset() -> void:
	_on = -1
	_lock_on = -1
	_ctl = "?"


## OLDMODEL put-back (Claude2 L0 fold, 5 Dec; re-added on v3): off = S3 (the inherited mortar lob, the old ray mask), the beam lock off
static func force_v66() -> void:
	_on = 0
	_lock_on = 0


static func owns(v) -> bool:
	return v != null and on() and (v as Object).has_meta(META)


static func st(v) -> Dictionary:
	return v.get_meta(META, {})


# ---- hooks -----------------------------------------------------------------------------------------------------------------------------------------------

## vehicle_v58._build_guns (end): a 'scarab' row takes its own guns (no lob), finds the secondary's and the focus cannon's nodes.
static func setup(v) -> void:
	if not on() or String(v.get("actor_id")) != String((doc().get("values", {}) as Dictionary).get("vehicle", "scarab")):
		return
	var astra: Node3D = v.get("astra")
	if astra == null or (v.get("guns") as Dictionary).is_empty():
		return
	var m := val("main")
	v.set("rounds_cfg", {})   # the plasma bolt is hitscan with a seen flight: no Wraith lob, no barrel-elevation wait (_round_ready)
	var g: Dictionary = ((v.get("row") as Dictionary).get("guns", {}) as Dictionary).duplicate()
	for k in ["rate", "range", "cone", "color", "sound"]:
		if m.has(k):
			g[k] = m[k]
	v.set("guns", g)
	var s := {"sec": [], "sec_i": 0, "sec_cd": 0.0, "barrel": null, "muzzle": null, "yaw": 0.0, "pitch": 0.0, "err": PI, "beam": null, "bstate": "idle", "bt": 0.0,
		"bcd": 0.0, "front": 0.0, "dmg_t": 0.0, "on_s": 0.0, "contact_s": 0.0, "end": Vector3.ZERO, "hit": false}
	for mn in val("secondary").get("muzzles", []):
		var nd := astra.find_child(String(mn), true, false) as Node3D
		if nd != null:
			(s.sec as Array).append(nd)
	var f := val("focus")
	s.barrel = astra.find_child(String(f.get("barrel", "BARREL_FOCUS")), true, false) as Node3D
	s.muzzle = astra.find_child(String(f.get("muzzle", "MUZZLE_FOCUS")), true, false) as Node3D
	if s.barrel != null and s.muzzle != null and not (s.muzzle as Node).is_ancestor_of(s.barrel) and not (s.barrel as Node).is_ancestor_of(s.muzzle):
		s.muzzle = null   # the muzzle must ride the barrel, or the beam would not follow the pivot
	v.set_meta(META, s)
	stats.setups = int(stats.setups) + 1


## vehicle_v58._fire (top): true = the Beetle's plasma bolt was fired here and the old shot is skipped.
static func fire_main(v) -> bool:
	if not owns(v):
		return false
	var mz: Array = v.get("muzzle_nodes")
	if mz.is_empty():
		return true
	var i := int(v.get("muzzle_i"))
	var mn: Node3D = mz[i % mz.size()]
	var m := val("main")
	var aim: Vector3 = v.get("aim_point")
	var off := 0.0
	if aim != Vector3.ZERO:
		off = mn.global_basis.z.normalized().angle_to(aim - mn.global_position)
	if off > float(m.get("cone", 0.12)) and control() != "nowait":   # the turret has not come round onto the aim yet: no shot, and the reload is not spent (fire_cd back to 0)
		v.set("fire_cd", 0.0)
		stats.main_held = int(stats.main_held) + 1
		return true
	stats.main_max_off = maxf(float(stats.main_max_off), off)
	v.set("muzzle_i", i + 1)
	v.set("shots_fired", int(v.get("shots_fired")) + 1)
	_bolt(v, mn, m, "main")
	return true


## vehicle_v58._slew_turret (pitch clamp): the AA turret's own depression (the Wraith table's -0.2 rad would keep it from ever bearing on anything under ~130 m).
static func pitch_min(v, old: float) -> float:
	if not owns(v):
		return old
	return minf(old, float(val("main").get("pitch_min", old)))


## vehicle_v58.tick (after the gun block): the secondary, the focus pivot and its beam.
static func tick(v, dt: float, cmd: Dictionary) -> void:
	if not owns(v):
		return
	var s := st(v)
	var fr := Engine.get_physics_frames()
	if fr - int(s.get("tf", fr)) > 6 and String(s.bstate) != "idle":   # the vehicle was not ticked for a while (wrecked, pooled): a beam in progress ends
		_beam_stop(s, val("focus"))
	s.tf = fr
	s.sec_cd = maxf(0.0, float(s.sec_cd) - dt)
	s.bcd = maxf(0.0, float(s.bcd) - dt)
	var seated: bool = bool(v.get("occupied")) and (String(v.get("role")) == "driver" or String(v.get("role")) == "gunner") and not bool(v.get("inspection_frozen"))
	if seated and VehDmg.wrecked(v):
		seated = false
	var player := _player_seated(v)
	var aim: Vector3 = v.get("aim_point")
	var ai_fire: bool = not player and bool(cmd.get("fire", false)) and aim != Vector3.ZERO
	# focus pivot: follows the aim point whenever someone sits at the guns; once the cannon fires it locks onto the enemy vehicle nearest the aim point
	# (inside lock_r_m) and the barrel and beam track that vehicle for the whole emission (the checker: a beam aimed at a vehicle hits it)
	var faim := aim
	if seated and s.barrel != null:
		var lk := _beam_lock(v, s, aim)
		if lk != Vector3.ZERO:
			faim = lk
	if seated and s.barrel != null and faim != Vector3.ZERO:
		_slew_focus(v, s, dt, faim)
	# secondary
	if seated and not (s.sec as Array).is_empty():
		var sc := val("secondary")
		var want: bool = bool(cmd.get("aim", false)) if player else (ai_fire and (aim - (v as Node3D).global_position).length() <= float(sc.get("range", 450.0)) + 40.0)
		if want and float(s.sec_cd) <= 0.0:
			s.sec_cd = 1.0 / maxf(float(sc.get("rate", 5.0)), 0.1)
			var arr: Array = s.sec
			var mn: Node3D = arr[int(s.sec_i) % arr.size()]
			s.sec_i = int(s.sec_i) + 1
			_bolt(v, mn, sc, "sec")
	# focus beam
	_beam_tick(v, s, dt, seated, player, ai_fire, faim)


## The focus cannon's lock: none while idle; from the fire (charge) to the end of the beam, the enemy vehicle (VehDmg.team_of differs, not wrecked) nearest
## the aim point within lock_r_m, re-picked if it is lost. Returns the point to track (the vehicle's origin + lock_up_m), or ZERO for no lock.
static func _beam_lock(v, s: Dictionary, aim: Vector3) -> Vector3:
	var f := val("focus")
	if not lock_on() or String(s.bstate) == "idle" or control() in ["nolock", "phase1"]:
		s.lock = null
		return Vector3.ZERO
	var lk = s.get("lock")
	if lk != null and (not is_instance_valid(lk) or VehDmg.wrecked(lk)):
		lk = null
	var g = v.get("game")
	if lk == null and aim != Vector3.ZERO and g != null:
		var me := String(VehDmg.team_of(g, v))
		var best := float(f.get("lock_r_m", 8.0))
		for o in VehDmg.all_vehicles(g):
			if o == v or not is_instance_valid(o) or not (o is Node3D) or VehDmg.wrecked(o):
				continue
			if String(VehDmg.team_of(g, o)) == me:
				continue
			var d := (o as Node3D).global_position.distance_to(aim)
			if d < best:
				best = d
				lk = o
	s.lock = lk
	if lk == null:
		return Vector3.ZERO
	return (lk as Node3D).global_position + (lk as Node3D).global_basis.y * float(f.get("lock_up_m", 1.2))


static func hud_note(v) -> String:
	if not owns(v):
		return ""
	var s := st(v)
	var b := String(s.bstate)
	var w := "ready" if b == "idle" and float(s.bcd) <= 0.0 else ("CHARGING" if b == "charge" else ("FIRING" if b == "beam" else "cooling %.0f s" % float(s.bcd)))
	return "\nRMB the plasma repeater · %s the focus beam (%s)" % [_key_label(), w]


# ---- guns ------------------------------------------------------------------------------------------------------------------------------------------------

static func _player_seated(v) -> bool:
	var g = v.get("game")
	return g != null and g.get("possession") != null and g.possession.seat == v


static func _key_label() -> String:
	if InputMap.has_action(KEY):
		for ev in InputMap.action_get_events(KEY):
			if ev is InputEventKey:
				var k := (ev as InputEventKey).keycode if (ev as InputEventKey).keycode != KEY_NONE else (ev as InputEventKey).physical_keycode
				if k != KEY_NONE:
					return OS.get_keycode_string(k)
	return "Z"


## One plasma bolt from a muzzle on the AA turret: along the bore, onto the cross inside the gun's cone; seen to fly (bolt_mps), its hit lands on arrival.
static func _bolt(v, mn: Node3D, gc: Dictionary, kind: String) -> void:
	if Slow.on() and Slow.control() != "nostep":   # V68 BEETLESLOW: a real bolt that flies the line and hits what is on it when it gets there
		_bolt_slow(v, mn, gc, kind)
		return
	var xf: Transform3D = mn.global_transform
	var o := xf.origin
	var fwd: Vector3 = xf.basis.z.normalized()   # Astra's +Z is the bore
	var aim: Vector3 = v.get("aim_point")
	if aim != Vector3.ZERO:
		var to := (aim - o).normalized()
		if fwd.dot(to) > cos(float(gc.get("cone", 0.12))):
			fwd = to
	var end := o + fwd * float(gc.get("range", 600.0))
	var h: Dictionary = _ray(v, o, end)
	var hit := not h.is_empty()
	var n := Vector3.UP
	if hit:
		end = h.position
		n = h.normal
	stats[kind + "_shots"] = int(stats[kind + "_shots"]) + 1
	var flight := o.distance_to(end) / maxf(float(gc.get("bolt_mps", 240.0)), 1.0)
	if hit:
		var col = h.collider
		var at: Vector3 = h.position
		var land := func() -> void:
			_impact(v, at, col, float(gc.get("dmg_vehicle", 0.0)), String(gc.get("cls", "small")), float(gc.get("dmg_soldier", 0.0)), float(gc.get("dmg_player", 0.0)), float(gc.get("splash_r_m", 0.0)), kind)
		(v.get("vg66_pending") as Array).append({"t": flight, "f": land})   # the vehicle's own in-flight list (VULGHOST): stepped in its tick
	var drawn := false
	var id := String(gc.get("effect", ""))
	if id != "" and Host.on() and Host.package_scene(id) != "":
		var hd: Dictionary = Host.host(v).cov_shot(id, o, fwd, end, n, flight, hit, n.y > 0.7, true)
		drawn = not hd.is_empty()
	if not drawn:
		v._bolt(o, end, String(gc.get("color", "b36bff")))
		var g = v.get("game")
		if g != null and g.get("fx") != null:
			g.fx.muzzle(xf, "rifle", mn)
	v._play_shot(o, String(gc.get("sound", "")))
	if kind != "main":
		v.set("sound_plays", int(v.get("sound_plays")) - 1)   # _play_shot counts the main gun's plays


## Damage where a bolt or the beam meets something: the struck body takes the direct share, and a splash (radius R) the rest, falling to nothing at its edge.
## Never the Beetle's own side (VehDmg.damage refuses a same-team vehicle; same-team soldiers and the player are skipped here). Returns the damage dealt.
static func _impact(v, at: Vector3, col, d_veh: float, cls: String, d_sol: float, d_pl: float, R: float, kind: String) -> float:
	if not is_instance_valid(v) or control() == "nodmg":
		return 0.0
	var g = v.get("game")
	if g == null:
		return 0.0
	var team := VehDmg.team_of(g, v)
	if team == "":
		team = "cov"
	var src := {"team": team, "id": -3200, "label": "Titan Beetle"}
	var dealt := 0.0
	var direct_veh = null
	if col != null and is_instance_valid(col):
		col = load("res://fps/v66/elephantaa/seat.gd").host_of(col)
		if VehDmg.is_vehicle(col) or (AirDmg.on() and AirDmg.is_craft(col)):
			direct_veh = col
			dealt += VehDmg.damage(g, col, d_veh, cls, src)
		elif col.has_meta("m02_soldier"):
			var so = col.get_meta("m02_soldier")
			if so != null and is_instance_valid(so) and bool(so.alive) and String(so.team) != team:
				dealt += float(so.take_damage(d_sol, "torso", at, -3200, "beetle_" + kind))
		elif col.has_method("hit"):
			col.hit()
			dealt += 1.0
		elif col == g.get("player") and team != "unsc" and _on_foot(g):
			preload("res://fps/combat/damage.gd").player_hit(g, Fix.shield(g, v, d_pl), "Titan Beetle", "foot", "beam")   # Step 6f-2   # V68 BEETLEFIX: the shield takes it first
			dealt += d_pl
	if R > 0.0:
		var d = g.get("soldiers")
		if d != null:
			for so in d.soldiers:
				if not is_instance_valid(so) or not so.alive or String(so.team) == team:
					continue
				if col != null and is_instance_valid(col) and col.has_meta("m02_soldier") and col.get_meta("m02_soldier") == so:
					continue
				var dd: float = (so as Node3D).global_position.distance_to(at)
				if dd <= R and Fix.clear(v, at, (so as Node3D).global_position + Vector3(0, 1.1, 0)):   # V68 BEETLEFIX: no splash through a wall
					dealt += float(so.take_damage(d_sol * (1.0 - dd / R), "torso", at, -3200, "beetle_" + kind))
		var pl = g.get("player")
		if pl != null and col != pl and team != "unsc" and _on_foot(g):
			var dp: float = ((pl as Node3D).global_position + Vector3(0, 1, 0)).distance_to(at)
			if dp <= R and Fix.clear(v, at, (pl as Node3D).global_position + Vector3(0, 1, 0)):   # V68 BEETLEFIX: no splash through a wall
				preload("res://fps/combat/damage.gd").player_hit(g, Fix.shield(g, v, d_pl * (1.0 - dp / R)), "Titan Beetle", "foot", "blast")   # Step 6f-2   # V68 BEETLEFIX: the shield takes it first
				dealt += d_pl * (1.0 - dp / R)
		if team != "unsc":
			preload("res://fps/combat/damage.gd").splash(g, at, R, func(dj: float, cj: Vector3) -> float: return d_pl * (1.0 - dj / R) if Fix.clear(v, at, cj) else 0.0, -3200, "", false)   # Step 6f-6 (RG5-6): LAN joiners' bodies too (no Beetle shield: that is the host player's)
		var sp: Dictionary = VehDmg.splash(g, at, R, d_veh * 0.5, cls, src, null, 0.0, direct_veh if direct_veh != null else v)   # the struck vehicle took its direct share already; the Beetle itself is its own team (refused)
		for k in sp:
			if k != direct_veh:
				dealt += float(sp[k])
	if dealt > 0.0:
		stats[kind + "_hits"] = int(stats[kind + "_hits"]) + 1
		stats[kind + "_dmg"] = float(stats[kind + "_dmg"]) + dealt
	return dealt


## The shot's ray: the vehicle's own gun mask plus the player's body (vehicle_v58._ray leaves layer 2 out, so a Beetle's bolt passed through a player on foot).
## Never the Beetle itself; never the player when the Beetle fights on his side (he may sit in it).
static func _ray(v, a: Vector3, b: Vector3) -> Dictionary:
	var ex: Array[RID] = [(v as CollisionObject3D).get_rid()]
	var g = v.get("game")
	if g != null and g.get("player") != null and (VehDmg.team_of(g, v) == "unsc" or _player_seated(v)):
		ex.append((g.player as CollisionObject3D).get_rid())
	var q := PhysicsRayQueryParameters3D.create(a, b, (MASK & ~2 if control() == "nomask" else MASK) | VehFix.shot_mask(), ex)   # control nomask: the vehicle gun's old mask (no player body)
	return SoldierHits.ray((v as Node3D).get_world_3d().direct_space_state, q)


static func _on_foot(g) -> bool:
	return g.get("possession") != null and String(g.possession.mode) == "ON_FOOT" and g.get("vitals") != null and float(g.vitals.health) > 0.0


# ---- the focus cannon --------------------------------------------------------------------------------------------------------------------------------------

## BARREL_FOCUS turns about its own origin (the back of the barrel, where it is set into the nose: mesh z -0.75 .. 5.91 m), yaw about the hull's up and pitch about
## its own cross axis, slew-limited, inside small limits so the barrel stays in its socket (Rule 15: no post, nothing hung off).
static func _slew_focus(v, s: Dictionary, dt: float, aim: Vector3) -> void:
	var f := val("focus")
	var b: Node3D = s.barrel
	var par := b.get_parent() as Node3D
	if par == null:
		return
	var lp: Vector3 = par.global_transform.affine_inverse() * aim
	var rel: Vector3 = lp - b.position
	var ylim := 0.35 if control() in ["oldlim", "phase1"] else float(f.get("yaw_lim", 0.6))   # red control oldlim: S4b phase-1 yaw limit (the checker's 60 m off-axis miss)
	var want_y := clampf(atan2(rel.x, rel.z), -ylim, ylim)
	var want_p := clampf(atan2(rel.y, Vector2(rel.x, rel.z).length()), float(f.get("pitch_min", -0.5)), float(f.get("pitch_max", 0.2)))
	s.want_y = want_y
	s.want_p = want_p
	if control() != "nopivot":
		var yr := float(f.get("yaw_rate", 0.6)) * dt
		var pr := float(f.get("pitch_rate", 0.5)) * dt
		s.yaw = float(s.yaw) + clampf(want_y - float(s.yaw), -yr, yr)
		s.pitch = float(s.pitch) + clampf(want_p - float(s.pitch), -pr, pr)
		b.rotation = Vector3(-float(s.pitch), float(s.yaw), 0.0)
	var o: Vector3 = (s.muzzle as Node3D).global_position if s.muzzle != null else b.global_position
	var to := aim - o
	s.err = b.global_basis.z.normalized().angle_to(to) if to.length() > 0.5 else 0.0


static func _beam_tick(v, s: Dictionary, dt: float, seated: bool, player: bool, ai_fire: bool, aim: Vector3) -> void:
	var f := val("focus")
	var bs := String(s.bstate)
	if s.barrel == null:
		return
	if not seated:
		if bs != "idle":
			_beam_stop(s, f)
		return
	if bs == "idle":
		if float(s.bcd) > 0.0:
			return
		var want := false
		if player:
			want = InputMap.has_action(KEY) and Input.is_action_just_pressed(KEY)
		else:
			want = ai_fire and (aim - (v as Node3D).global_position).length() <= float(f.get("range", 600.0)) and float(s.err) <= float(f.get("ai_fire_err", 0.2))
		if want:
			s.bstate = "charge"
			s.bt = 0.0
			stats.beam_fires = int(stats.beam_fires) + 1
			v._play_shot((s.barrel as Node3D).global_position, String(f.get("sound", "")))
			v.set("sound_plays", int(v.get("sound_plays")) - 1)
		return
	s.bt = float(s.bt) + dt
	if bs == "charge":
		if float(s.bt) >= float(f.get("charge_s", 0.9)):
			s.bstate = "beam"
			s.bt = 0.0
			s.front = 0.0
			s.dmg_t = 0.0
			s.on_s = 0.0
			s.contact_s = 0.0
		return
	# beam: emission lasts beam_s from the moment it fires (Costa: 3-4 s), the front runs out at front_mps and stops where it meets something; it bends onto the
	# aim point inside beam_cone of the bore (the barrel's pivot lags and is limited; the beam sweeps onto the target); damage every tick_s at the contact
	var dur := float(f.get("beam_s", 3.5))
	var bt := float(s.bt)
	if bt >= dur:
		_beam_stop(s, f)
		return
	var bn: Node3D = (s.muzzle as Node3D) if s.muzzle != null else (s.barrel as Node3D)
	var o: Vector3 = bn.global_position
	var dir: Vector3 = (s.barrel as Node3D).global_basis.z.normalized()
	if lock_on() and aim != Vector3.ZERO and not (control() in ["noconverge", "phase1"]):   # the bend belongs to the lock (beamlock_v67); off: the true barrel line
		var to := (aim - o).normalized()
		var ang := dir.angle_to(to)
		var cone := float(f.get("beam_cone", 0.2))
		if ang <= cone:
			dir = to
		elif ang > 0.0001:
			dir = dir.slerp(to, cone / ang).normalized()
	dir = Fix.beam_dir(s, dir, (s.barrel as Node3D).global_basis.z.normalized(), dt)   # V68 BEETLEFIX: the beam's line sweeps at beam_sweep_rps (off: as bent above)
	var rng := float(f.get("range", 600.0))
	s.front = minf(float(s.front) + float(f.get("front_mps", 75.0)) * dt, rng)
	var end: Vector3 = o + dir * float(s.front)
	var h: Dictionary = _ray(v, o, end)
	s.hit = not h.is_empty()
	s.hitcol = str(h.collider.name) if s.hit and h.collider is Node else ""
	if s.hit:
		end = h.position
		s.front = o.distance_to(end)
		s.contact_s = float(s.contact_s) + dt
		stats.beam_contact_s = float(stats.beam_contact_s) + dt
	s.end = end
	s.on_s = float(s.on_s) + dt
	stats.beam_on_s = float(stats.beam_on_s) + dt
	var left := dur - bt
	var k := clampf(bt / maxf(float(f.get("ramp_s", 0.15)), 0.01), 0.0, 1.0) * clampf(left / maxf(float(f.get("fade_s", 0.3)), 0.01), 0.0, 1.0)
	var beam = _beam_node(v, s, f)
	if beam != null:
		beam.feed()
		beam.set_endpoints(o, end)
		beam.set_power(k)
	if s.hit:
		s.dmg_t = float(s.dmg_t) + dt
		var tk := float(f.get("tick_s", 0.2))
		if float(s.dmg_t) >= tk:
			var n := floorf(float(s.dmg_t) / tk)
			s.dmg_t = float(s.dmg_t) - n * tk
			var w := n * tk
			_impact(v, end, h.collider, float(f.get("dps_vehicle", 260.0)) * w, String(f.get("cls", "heavy")), float(f.get("dps_soldier", 220.0)) * w, float(f.get("dps_player", 60.0)) * w, float(f.get("splash_r_m", 3.0)), "beam")


static func _beam_stop(s: Dictionary, f: Dictionary) -> void:
	if String(s.bstate) == "beam":
		stats.last_beam_on_s = float(s.on_s)
		stats.last_beam_contact_s = float(s.contact_s)
	s.bstate = "idle"
	s.bt = 0.0
	s.front = 0.0
	s.bcd = float(f.get("cooldown_s", 9.0))
	if s.beam != null and is_instance_valid(s.beam):
		s.beam.set_power(0.0)


## One beam node per Beetle, made the first time it fires (beamlook_v66's shader: one box, one draw call), top level so the walker's sway never moves it.
static func _beam_node(v, s: Dictionary, f: Dictionary):
	if s.beam != null and is_instance_valid(s.beam):
		return s.beam
	if DisplayServer.get_name() == "headless":
		return null
	var lk: Dictionary = f.get("look", {})
	var d := {"walkers": {"scarab": {"core_m": float(lk.get("core_m", 1.64))}}, "looks": {"white_gold": lk}}
	var b = BeamLook.new()
	b.name = "BeetleFocusBeam"
	b.top_level = true
	v.add_child(b)
	if not b.setup(d, "scarab", "white_gold"):
		b.queue_free()
		return null
	s.beam = b
	return b


# ---- V68 BEETLESLOW: stepped bolts --------------------------------------------------------------------------------------------------------------------------

## The bolt leaves along the bore (onto the cross inside the cone, as _bolt) and flies at bolt_mps; every step_s it rays the stretch it covered (the vehicle's own
## in-flight list, vg66_pending) and lands on the first thing there. A body that has moved off the line is missed; one that steps into it is hit.
static func _bolt_slow(v, mn: Node3D, gc: Dictionary, kind: String) -> void:
	var xf: Transform3D = mn.global_transform
	var o := xf.origin
	var fwd: Vector3 = xf.basis.z.normalized()
	var aim: Vector3 = v.get("aim_point")
	if aim != Vector3.ZERO:
		var to := (aim - o).normalized()
		if fwd.dot(to) > cos(float(gc.get("cone", 0.12))):
			fwd = to
	var rng := float(gc.get("range", 600.0))
	var mps := maxf(float(gc.get("bolt_mps", 240.0)), 1.0)
	stats[kind + "_shots"] = int(stats[kind + "_shots"]) + 1
	var hd: Dictionary = {}
	var id := String(gc.get("effect", ""))
	if id != "" and Host.on() and Host.package_scene(id) != "":
		hd = Host.host(v).cov_shot(id, o, fwd, o + fwd * rng, Vector3.UP, rng / mps, false, false, false)   # drawn to full range; land() pulls it in at the real hit
	var b := {"o": o, "fwd": fwd, "d": 0.0, "t": 0.0, "rng": rng, "mps": mps, "gc": gc, "kind": kind, "hd": hd, "drawn": not hd.is_empty()}
	if not bool(b.drawn):
		var g = v.get("game")
		if g != null and g.get("fx") != null:
			g.fx.muzzle(xf, "rifle", mn)
	v._play_shot(o, String(gc.get("sound", "")))
	if kind != "main":
		v.set("sound_plays", int(v.get("sound_plays")) - 1)
	_slow_queue(v, b)


static func _slow_queue(v, b: Dictionary) -> void:
	var step := Slow.step_s()
	(v.get("vg66_pending") as Array).append({"t": step, "f": func() -> void: _slow_step(v, b, step)})


static func _slow_step(v, b: Dictionary, step: float) -> void:
	if not is_instance_valid(v):
		return
	var d0 := float(b.d)
	var d1 := minf(d0 + float(b.mps) * step, float(b.rng))
	b.d = d1
	b.t = float(b.t) + step
	var fwd: Vector3 = b.fwd
	var a: Vector3 = (b.o as Vector3) + fwd * d0
	var e: Vector3 = (b.o as Vector3) + fwd * d1
	Slow.stats.steps = int(Slow.stats.steps) + 1
	var h: Dictionary = _ray(v, a, e)
	if not bool(b.drawn):
		v._bolt(a, e, String((b.gc as Dictionary).get("color", "b36bff")))   # no package: a short streak per step, so the bolt is seen to travel
	if not h.is_empty():
		var gc: Dictionary = b.gc
		var hd: Dictionary = b.hd
		var flight := float(b.t) - step * (1.0 - clampf(a.distance_to(h.position) / maxf(d1 - d0, 0.001), 0.0, 1.0))
		if not hd.is_empty():
			Host.host(v).land(hd, h.position, h.normal, (h.normal as Vector3).y > 0.7)
		Slow.note_contact(String(b.kind), flight)
		_impact(v, h.position, h.collider, float(gc.get("dmg_vehicle", 0.0)), String(gc.get("cls", "small")), float(gc.get("dmg_soldier", 0.0)), float(gc.get("dmg_player", 0.0)), float(gc.get("splash_r_m", 0.0)), String(b.kind))
		return
	if d1 >= float(b.rng):
		Slow.stats.expired = int(Slow.stats.expired) + 1
		return
	_slow_queue(v, b)
