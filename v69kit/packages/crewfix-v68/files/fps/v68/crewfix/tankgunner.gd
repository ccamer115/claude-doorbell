## V68 CREWFIX tankgunner_v68: the tank's machine gun belongs to the gunner seat, not the driver. Fiction: a video game.
## Before: the Bull package's SEAT_GUNNER was "via": "pending" (the V65 loader built only "row" seats; bfseats_v66 builds pending seats for the Shadow
## only), and vehicle_v58's gun tick gave the coax MG (TURRET_SECONDARY) to the driver on RMB. No Marine could sit at the gun, and none fired it.
## On (packages in gunner_mg_packages, and only when the vehicle has its secondary gun):
##   - the Bull's gunner seat is built (build_pending_gunner); the squad's seat list puts it right after the driver, so the first follower takes it;
##   - the driver keeps the main gun (LMB) and no longer fires the MG;
##   - a player in the gunner seat fires the MG (LMB or RMB) and not the main gun;
##   - an AI Marine in the gunner seat works the MG from crew_v58's gun tick: his brain's target (sight through riderfire_v68), the MG turret slewed at
##     its own yaw rate, hitscan rounds through director._resolve_hit as HIS shots (his kills are his, as the Warthog's AI gunner's).
extends RefCounted

const L := preload("res://fps/v68/crewfix/loader.gd")
const RiderFire := preload("res://fps/v68/crewfix/riderfire.gd")
const VehFix := preload("res://fps/v58/vehfix_v58.gd")

static var stats := {"ai_ticks": 0, "ai_aimed": 0, "ai_shots": 0, "ai_hits": 0, "driver_mg_refused": 0, "gunner_mg": 0}


static func on() -> bool:
	return L.flag("tankgunner_v68") and L.control() != "drivermg"


static func _pkg(v) -> String:
	var row = v.get("row")
	if row is Dictionary:
		var p := String((row as Dictionary).get("pkg_v65", ""))
		if p != "":
			return p
	return String(v.get("actor_id")) if v.get("actor_id") != null else ""


## The V65 vehicle loader's seat loop (OR'd with bfseats_v66's answer).
static func build_seat(pkg_id: String, s: Dictionary) -> bool:
	if not L.flag("tankgunner_v68"):
		return false
	return String(s.get("id", "")) == "gunner" and String(s.get("role", "")) == "gunner" and (L.value("build_pending_gunner", []) as Array).has(pkg_id)


## This vehicle's MG is the gunner seat's.
static func handles(v) -> bool:
	if not on() or v == null or v.get("sec_turret") == null or (v.get("sec_muzzles") as Array).is_empty():
		return false
	return (L.value("gunner_mg_packages", []) as Array).has(_pkg(v))


## vehicle_v58's gun tick: may the seat the player holds fire the main gun? (the gunner seat may not)
static func main_ok(v) -> bool:
	return not (handles(v) and String(v.get("role")) == "gunner")


## vehicle_v58's gun tick: the MG trigger. Off: RMB (cmd.aim) as before.
static func sec_wants(v, cmd: Dictionary) -> bool:
	if not handles(v):
		return bool(cmd.get("aim", false))
	if String(v.get("role")) == "gunner":
		var w: bool = bool(cmd.get("fire", false)) or bool(cmd.get("aim", false))
		if w:
			stats.gunner_mg = int(stats.gunner_mg) + 1
		return w
	if bool(cmd.get("aim", false)):
		stats.driver_mg_refused = int(stats.driver_mg_refused) + 1
	return false


## vehicle_v58._slew_sec: true = an AI gunner works the MG turret this moment (the driver's aim must not swing it).
static func owns_sec(v) -> bool:
	if not handles(v) or not (v as Object).has_meta("crewfix_gunner_ms"):
		return false
	return Time.get_ticks_msec() - int((v as Object).get_meta("crewfix_gunner_ms")) < 500


## crew_v58._gun, first line: the AI gunner's MG (the driver's main-gun logic after it is unchanged).
static func ai_gun(m, c: Dictionary, dt: float) -> void:
	var v = c.get("veh")
	if v == null or not is_instance_valid(v) or not handles(v):
		return
	var gunner = (c.seats as Dictionary).get("gunner")
	if gunner == null or not is_instance_valid(gunner) or not bool(gunner.alive):
		return
	(v as Object).set_meta("crewfix_gunner_ms", Time.get_ticks_msec())
	stats.ai_ticks = int(stats.ai_ticks) + 1
	c["mg_cd_v68"] = maxf(0.0, float(c.get("mg_cd_v68", 0.0)) - dt)
	var b = gunner.brain
	if b == null or int(b.target_id) == -1 or not bool(b.target_los):
		return
	var d = m.d
	var tgt = d.target_by_id(int(b.target_id))
	if tgt == null or not d.is_target_alive(tgt):
		return
	var aim_at: Vector3 = tgt.chest_pos()
	var st: Node3D = v.sec_turret
	var lp: Vector3 = st.get_parent().global_transform.affine_inverse() * aim_at
	var want_yaw: float = atan2(lp.x - st.position.x, lp.z - st.position.z)
	var yr: float = float((v.sec as Dictionary).get("yaw_rate", 2.0))
	v.sec_yaw = float(v.sec_yaw) + clampf(wrapf(want_yaw - float(v.sec_yaw), -PI, PI), -yr * dt, yr * dt)
	st.rotation.y = float(v.sec_yaw)
	stats.ai_aimed = int(stats.ai_aimed) + 1
	if float(c.mg_cd_v68) > 0.0:
		return
	var g: Dictionary = L.value("ai_mg", {})
	var mn: Node3D = v.sec_muzzles[int(v.muzzle2_i) % (v.sec_muzzles as Array).size()]
	var from: Vector3 = mn.global_position
	var bore: Vector3 = mn.global_transform.basis.z.normalized()   # Astra's +Z is the bore (as _fire2)
	var want: Vector3 = (aim_at - from).normalized()
	var fb := Vector3(bore.x, 0.0, bore.z)
	var fw := Vector3(want.x, 0.0, want.z)
	if fb.length() < 0.01 or fw.length() < 0.01 or rad_to_deg(fb.normalized().angle_to(fw.normalized())) > float(g.get("cone_deg", 8.0)):
		return   # the gun is not on him yet (the pitch converges as the player's coax does: sec.cone)
	if absf(rad_to_deg(asin(clampf(want.y, -1.0, 1.0)))) > 40.0 or from.distance_to(aim_at) > float(g.get("range_m", 120.0)):
		return
	c["mg_cd_v68"] = 1.0 / maxf(0.05, float((v.sec as Dictionary).get("rate", 8.0)))
	v.muzzle2_i = int(v.muzzle2_i) + 1
	_shoot(m, c, v, gunner, g, from, want)


static func _shoot(m, c: Dictionary, v, gunner, g: Dictionary, from: Vector3, want: Vector3) -> void:
	var d = m.d
	var spread := deg_to_rad(float(g.get("spread_deg", 1.4)))
	var up := Vector3.UP if absf(want.y) < 0.95 else Vector3.RIGHT
	var right: Vector3 = want.cross(up).normalized()
	var u: Vector3 = right.cross(want).normalized()
	var dir: Vector3 = (want + right * tan(gunner.rng.randfn(0.0, spread)) + u * tan(gunner.rng.randfn(0.0, spread * 0.7))).normalized()
	var ex: Array[RID] = []
	ex.append_array(RiderFire._own(v))
	for s2 in (c.seats as Dictionary).values():
		if s2 != null and is_instance_valid(s2):
			for hb in s2.hitboxes:
				ex.append((hb as CollisionObject3D).get_rid())
	var game = d.get("game")
	if game != null and game.get("player") != null:
		ex.append(game.player.get_rid())
	var rng_m: float = float(g.get("range_m", 120.0)) * 1.3
	var hit: Dictionary = d.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(from, from + dir * rng_m, d.MASK_SHOT | VehFix.shot_mask(), ex))
	var end: Vector3 = from + dir * rng_m if hit.is_empty() else hit.position
	d.stats.shots += 1
	d.shot_seq += 1
	var sid: int = d.shot_seq
	d.shot_events.append([d.clock, from, String(c.team), gunner.id])
	if d.shot_events.size() > 80:
		d.shot_events.pop_front()
	d.emit(gunner.id, "shot", {"muzzle": from, "aim": end, "target": -1, "friend_in_line": false, "gun": String(g.get("gun", "tank_coax")), "shot": sid, "vehicle": c.vid})
	stats.ai_shots = int(stats.ai_shots) + 1
	if not load("res://fps/v66/gunlook/gunlook.gd").bolt(v, from, end, "coax"):   # the player's coax round look (tracers_v66), else the box beam
		v._bolt(from, end, String((v.sec as Dictionary).get("color", "fff2b0")))
	v._play_shot(from, String((v.sec as Dictionary).get("sound", "")))
	v.sound_plays = int(v.sound_plays) - 1   # _play_shot counts main-gun plays (as _fire2)
	v.sound2 = int(v.sound2) + 1
	if hit.is_empty():
		return
	var col: Object = hit.collider
	if col != null and col.has_meta("m02_soldier"):
		stats.ai_hits = int(stats.ai_hits) + 1
	d._resolve_hit(gunner, hit, float(g.get("damage", 12.0)), String(g.get("gun", "tank_coax")), false, sid)
