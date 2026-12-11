## CLAUDE1 playtest lane batch 2 (S-2026-11-29-C1), switch ramkill_v66: playtest #26, driving into infantry kills them or throws them aside. Everything here is fiction (a video game).
## Switch: env REACH_RAMKILL_V66=on|off, else data/v66/c1/ramkill.json "on", default OFF.
extends RefCounted

static var _on := -1
static var _doc: Dictionary = {}


static func cfg() -> Dictionary:
	if _doc.is_empty():
		var f := FileAccess.open("res://data/v66/c1/ramkill.json", FileAccess.READ)
		var d = JSON.parse_string(f.get_as_text()) if f != null else null
		_doc = d if d is Dictionary else {"on": false}
	return _doc


static func on() -> bool:
	if _on < 0:
		var env := OS.get_environment("REACH_RAMKILL_V66").to_lower()
		_on = 1 if (env == "on" or (env != "off" and bool(cfg().get("on", false)))) else 0
	return _on == 1

const VehFoot := preload("res://fps/v66/floorwalk/vehfoot.gd")
const SeatDoor := preload("res://fps/v59/seatdoor/door.gd")
const RamGateV66 := preload("res://fps/v66/ramgate/ramgate.gd")   # RAMGATE (ramgate_v66): ram damage by momentum vs armour class; off = the mass cut as before
const DeathClipsV66 := preload("res://fps/v66/deathclips/deathclips.gd")   # J-66 DEATHCLIPS (deathclips_v66, #66): baked death clips; off = as before
const RamFeelV66 := preload("res://fps/v66/ramfeel/ramfeel.gd")   # J-102 RAMFEEL (ramfeel_v66, #66): the rammed are thrown or carried along the hull's travel (off: as before)
static var stats := {"kills": 0, "hurts": 0, "pushes": 0}


static func _box(v) -> AABB:
	if v.has_meta("c1_ram_box"):
		return v.get_meta("c1_ram_box")
	var pts: PackedVector3Array = VehFoot._corners(v)
	if pts.is_empty():
		return AABB()
	var b := AABB(pts[0], Vector3.ZERO)
	for p in pts:
		b = b.expand(p)
	v.set_meta("c1_ram_box", b)
	return b


static func _team(v) -> String:
	var g = v.get("game")
	if g != null and g.get("possession") != null and g.possession.seat == v and g.get("player") != null:
		var t := SeatDoor.body_team(g.player)
		return t if t != "" else "unsc"
	var cm = v.get("crew_v58")
	if cm != null and cm.has_method("_crew_of"):
		var cr = cm._crew_of(v)
		if cr != null and cr.get("team") != null:
			return String(cr.team)
	return ""


## vehicle_v58 tick (the vehicles the game steps: driven or moving)
static func step(v, dt: float) -> void:
	if not on() or (v.mass < float(cfg().get("min_mass", 1500.0)) and not RamGateV66.on()):   # RAMGATE: with the gate on, light hulls ram by momentum
		return
	var vel: Vector3 = v.linear_velocity
	var speed := Vector2(vel.x, vel.z).length()
	if speed < float(cfg().get("hit_mps", 2.0)):
		return
	if RamGateV66.on() and float(v.mass) * speed < RamGateV66.num("shove_p", 3000.0):
		return   # RAMGATE: under the shove momentum nothing happens
	var g = v.get("game")
	var sd = g.get("soldiers") if g != null else null
	if sd == null or not is_instance_valid(sd):
		return
	var team := _team(v)
	if team == "":
		return   # nobody at the wheel (a coasting empty hull only shoves, through the physics)
	var box := _box(v)
	if box.size == Vector3.ZERO:
		return
	var reach := float(cfg().get("reach_m", 0.35))
	var far := box.size.length() * 0.5 + 3.0
	var inv: Transform3D = v.global_transform.affine_inverse()
	var centre: Vector3 = v.global_transform * box.get_center()
	var driver_id := -1000 if (g.possession != null and g.possession.seat == v) else -1
	var now: int = Engine.get_physics_frames()
	for s in sd.soldiers:
		if not is_instance_valid(s) or not s.alive or s.global_position.distance_squared_to(centre) > far * far:
			continue
		if SeatDoor.seat_of(g, s).get("host") != null:
			continue   # riders (this vehicle's or another's)
		var l: Vector3 = inv * (s.global_position as Vector3)
		var dx0 := l.x - (box.position.x - reach)
		var dx1 := (box.end.x + reach) - l.x
		var dz0 := l.z - (box.position.z - reach)
		var dz1 := (box.end.z + reach) - l.z
		if dx0 < 0.0 or dx1 < 0.0 or dz0 < 0.0 or dz1 < 0.0 or l.y < box.position.y - 4.5 or l.y > box.position.y + 1.6:
			continue   # outside the footprint, or standing on the hull's decks (below: a level hull rides metres over a falling slope)
		if now - int(s.get_meta("c1_rammed", -10000)) < int(float(cfg().get("again_s", 0.8)) * 60.0):
			continue
		var rel: Vector3 = (s.global_position as Vector3) - centre
		if Vector2(vel.x, vel.z).dot(Vector2(rel.x, rel.z)) <= 0.0:
			continue   # he is behind the way it moves
		s.set_meta("c1_rammed", now)
		var enemy := String(s.team) != team
		var kill: bool = (String(RamGateV66.for_soldier(v, s, speed, enemy, cfg()).act) == "kill") if RamGateV66.on() else (enemy and v.mass >= float(cfg().get("heavy_mass", 2500.0)) and speed >= float(cfg().get("kill_mps", 5.0)))   # RAMGATE: killed only if the momentum damage beats what he has left
		if kill:
			DeathClipsV66.note_ram(s, vel, v)   # J-66 DEATHCLIPS: the hull's speed and travel pick the clip
			s.take_damage(100000.0, "torso", centre, driver_id, "ram")
			stats.kills += 1
			if RamFeelV66.on() and not DeathClipsV66.on():   # J-102 RAMFEEL: the body leaves (J-66 DEATHCLIPS: off while a clip carries the body) along the hull's travel (a scripted arc), not where it stood
				RamFeelV66.throw(v, s, vel, centre)
			continue
		# out of the way: through the nearer side of the footprint
		var m := minf(dx0, dx1)
		var out := l
		if m <= minf(dz0, dz1):
			out.x = box.position.x - reach - 0.4 if dx0 < dx1 else box.end.x + reach + 0.4
		else:
			out.z = box.position.z - reach - 0.4 if dz0 < dz1 else box.end.z + reach + 0.4
		var w: Vector3 = v.global_transform * out
		if not (RamFeelV66.on() and RamFeelV66.shove(v, s, w, vel, centre)):   # J-102 RAMFEEL: carried out over 0.3 s, along the travel (off: one frame)
			s.global_position = Vector3(w.x, s.global_position.y, w.z)
		stats.pushes += 1
		if enemy:
			DeathClipsV66.note_ram(s, vel, v)   # J-66 DEATHCLIPS: a hurt that kills (a fast light hull) plays a ram clip too
			s.take_damage((RamGateV66.hurt_amount(v, s, speed, cfg()) if RamGateV66.on() else float(cfg().get("hurt_per_mps", 12.0)) * speed), "torso", centre, driver_id, "ram")
			stats.hurts += 1
	DeathClipsV66.sweep_rams(v, vel, dt, sd.soldiers, team, box, reach, driver_id, g)   # J-66 DEATHCLIPS: the footprint swept over the tick (a fast hull cannot step over a soldier); off with the switch
