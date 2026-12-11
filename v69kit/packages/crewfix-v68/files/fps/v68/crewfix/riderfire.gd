## V68 CREWFIX riderfire_v68: Marines riding a vehicle see and shoot. Fiction: a video game.
## Measured in the cloud (V68 fold2, the player driving the Bull, four Marines on the tread pads, Grunts 5-13 m off on all sides): every rider's sight ray
## (brain._can_see -> director.los, MASK_LOS = world + hulls) hit the rider's OWN Bull 0.6-1.3 m from his eye, because the tread pads sit inside the hull's
## collision box. 3 of 4 never saw a target in 12 s (0 shots); the 4th got a clear line now and then (7 shots). The far sight cone (70 deg beyond 30 m)
## also followed the seat's facing; and brain._fire_control lets only states OPEN/IDLE/ADVANCE (and cover peeks) fire, so a rider (state CREW) fired only
## when closethreat_v63 let a close target through (a rider with a 9 m target, clear line and aim on him: 0 trigger pulls in 12 s). And a rider's own rounds (director._shot_exclusions) did not leave his vehicle out.
## On: a rider on a rifle seat may fire from state CREW; a rider's sight rays and rounds pass through the vehicle he rides (anything else still blocks). A tread-pad rider (role troop_tread_*) sees only
## within rider_arc_deg about his outward flank (the hull is between him and the far side); other riders all round. Range limit unchanged (sight.max_m).
extends RefCounted

const L := preload("res://fps/v68/crewfix/loader.gd")
const Crew := preload("res://fps/v58/crew_v58.gd")

static var stats := {"sees_calls": 0, "seen": 0, "arc_out": 0, "excluded_shots": 0}


static func on() -> bool:
	return L.flag("riderfire_v68")


## brain._can_see, first line. -1 = not mine (the old code runs); 0 = not seen; 1 = seen.
static func can_see(b, e) -> int:
	var s: Node = b.s
	if not on() or not Crew.riding(s):
		return -1
	var r: Dictionary = Crew.ride_of(s)
	var v = r.get("veh")
	if v == null or not is_instance_valid(v):
		return -1
	if L.control() == "ownhull":
		return -1   # red: the old sight (own hull in the way)
	stats.sees_calls = int(stats.sees_calls) + 1
	var d = b.d
	var eye: Vector3 = s.eye_pos()
	var to: Vector3 = e.chest_pos() - eye
	if to.length() > float(b.ai.sight.max_m):
		return 0
	if L.control() != "nocone" and String(r.get("role", "")).begins_with(String(L.value("tread_role_prefix", "troop_tread"))):
		var lx: float = (v as Node3D).to_local((s as Node3D).global_position).x
		var out: Vector3 = (v as Node3D).global_basis.x * (1.0 if lx >= 0.0 else -1.0)
		var flat := Vector3(to.x, 0.0, to.z)
		out.y = 0.0
		if flat.length() > 0.01 and out.length() > 0.01 and rad_to_deg(out.normalized().angle_to(flat.normalized())) > float(L.value("rider_arc_deg", 220.0)) * 0.5:
			stats.arc_out = int(stats.arc_out) + 1
			return 0
	elif L.control() == "nocone":
		var half: float = deg_to_rad(float(b.ai.sight.far_deg)) * 0.5
		var flat2 := Vector3(to.x, 0.0, to.z)
		if to.length() > float(b.ai.sight.allround_m) and flat2.length() > 0.01 and s.forward().angle_to(flat2.normalized()) > half:
			return 0
	if d.ray_budget <= 0:
		return 1 if bool(b.beliefs.get(e.id, {}).get("los", false)) else 0
	d.ray_budget -= 2
	var ex: Array[RID] = _own(v)
	var their = Crew.ride_of(e).get("veh") if Crew.riding(e) else null
	var sp: PhysicsDirectSpaceState3D = d.get_world_3d().direct_space_state
	for pt in [e.chest_pos(), e.head_pos()]:
		d.stats.los_rays += 1
		var h: Dictionary = sp.intersect_ray(PhysicsRayQueryParameters3D.create(eye, pt, d.MASK_LOS, ex))
		if h.is_empty() or (their != null and h.collider == their):
			stats.seen = int(stats.seen) + 1
			return 1
	return 0


## brain._fire_control: a rider on a rifle seat (crew_v58.rifle_seat: tread pads, benches, passenger) may fire from state CREW.
static func fire_ok(b) -> bool:
	if not on() or L.control() == "ownhull":
		return false
	var s: Node = b.s
	if not Crew.riding(s):
		return false
	return Crew.rifle_seat(String(Crew.ride_of(s).get("role", "")))


## The vehicle's own bodies: the hull and any physics body under it (turret colliders, wheels as bodies).
static func _own(v) -> Array[RID]:
	if (v as Object).has_meta("crewfix_rids_v68"):
		return (v as Object).get_meta("crewfix_rids_v68")
	var ex: Array[RID] = []
	if v is CollisionObject3D:
		ex.append((v as CollisionObject3D).get_rid())
	for c in (v as Node).find_children("*", "CollisionObject3D", true, false):
		ex.append((c as CollisionObject3D).get_rid())
	(v as Object).set_meta("crewfix_rids_v68", ex)   # built once per vehicle (its bodies don't change while it lives)
	return ex


## director._shot_exclusions: + the vehicle the shooter rides (his rounds leave it).
static func shot_exclusions(shooter: Node, ex: Array[RID]) -> void:
	if not on() or L.control() == "ownhull" or not Crew.riding(shooter):
		return
	var v = Crew.ride_of(shooter).get("veh")
	if v == null or not is_instance_valid(v):
		return
	ex.append_array(_own(v))
	stats.excluded_shots = int(stats.excluded_shots) + 1
