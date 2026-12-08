## V66 lane CRAFTW1 (S-2026-11-26): THE one reader of data/v66/craftw1/craft.json and of the craft packages' collision files. Everything here is fiction (a video game).
## The seven approved Wave 1 craft (Fable rebuild; Costa 26 Nov 2026), bound from Official Sprites through the tree mirror assets/official/<Faction>/craft/wave1_fable_2026-11-26/.
## They run in the EXISTING craft controller (fps/actors/dropship/controller.gd) as tuning rows, the way the Banshees joined in V59: no second craft path (Rule 10).
## Switches (REACH_<NAME>=on|off beats the file):
##   craftw1_v66         the Seraph and the Longsword wear the package model and hitboxes. OFF = V65 exactly (no row touched, no file of this lane loaded).
##   craftw1_roster_v66  + Gigas, Falcon, Hawk, Vulture, Lich on the test range (OFF in the file: the hangar parking is on hold, G-V65-41).
##   craftw1_zones_v66   a shot that lands on a package craft reports the hit zone of the piece it hit (data only: no damage rule yet, gap row).
##   craftw1_walk_v66    people aboard a walk-in craft (Longsword, Vulture, Lich) stand on its walk floor; the outer shell still stops everyone outside and every shot.
extends RefCounted

const PATH := "res://data/v66/craftw1/craft.json"
const WALK_LAYER := 512   # r7's walk-only layer (fps/v61/r7/r7_scene.gd WALK_ONLY_LAYER): bodies stand on it, sight and shot rays pass it
const MERGE_KEYS := ["id", "displayName", "model", "collisionData", "seat", "boardAnchor", "exitCandidates", "length", "width", "height", "cameraLength", "cameraHeight", "cameraMinimum"]
static var _doc: Dictionary = {}
static var _loaded := false
static var _cache: Dictionary = {}
static var _col: Dictionary = {}
static var last_hit: Dictionary = {}          # {craft, id, zone, frame, position}: the last shot that landed on a package craft
static var control_zone_shift := false        # gauge control only (CRAFTW1-ZONE shift): every piece reports its neighbour's zone
static var control_no_exception := false      # gauge control only (CRAFTW1-WALK shell): people aboard still collide with the shell
static var control_no_seat_wall := false      # gauge control only (CRAFTW1-TERM thinwall): a walk-in's walls do not block its seats
static var control_board_any := false         # gauge control only (CRAFTW1-TROOPWALK flyboard): Marines are seated whatever the craft is doing


static func _read() -> Dictionary:
	if not _loaded:
		_loaded = true
		var f := FileAccess.open(PATH, FileAccess.READ)
		if f != null:
			var d = JSON.parse_string(f.get_as_text())
			if d is Dictionary:
				_doc = d
	return _doc


static func flag(name: String) -> bool:
	if _cache.has(name):
		return bool(_cache[name])
	var v: bool
	var env := OS.get_environment("REACH_" + name.to_upper()).to_lower()
	if env == "off":
		v = false
	elif env == "on":
		v = true
	else:
		v = bool((_read().get("flags", {}) as Dictionary).get(name, false))
	_cache[name] = v
	return v


static func on() -> bool:
	return flag("craftw1_v66")


const DESERT_TERRAIN := "res://sim/v66/desert/terrain.gd"

## The desert map is the world of this game session (the desert lane's switch, REACH_DESERTGAME_V66=on) and its height sampler is in the tree.
static func desert_game() -> bool:
	return OS.get_environment("REACH_DESERTGAME_V66").to_lower() == "on" and ResourceLoader.exists(DESERT_TERRAIN)


static func roster_on() -> bool:
	return on() and flag("craftw1_roster_v66")


## Gauge controls only: forget the cache so a gauge can flip a switch between arms.
static func reset() -> void:
	_cache.clear()
	_loaded = false
	_doc = {}
	_col.clear()
	last_hit = {}
	control_zone_shift = false
	control_no_exception = false
	control_board_any = false
	control_no_seat_wall = false


static func craft_rows() -> Dictionary:
	return _read().get("craft", {}) as Dictionary


## The craft the game never had: [] unless the roster switch is on.
static func new_ids() -> Array:
	if not roster_on():
		return []
	return (_read().get("new", []) as Array).duplicate()


## This id is flying a Wave 1 package right now.
static func is_pkg(id: String) -> bool:
	if not on() or not craft_rows().has(id):
		return false
	return (_read().get("existing", []) as Array).has(id) or roster_on()


static func row(id: String) -> Dictionary:
	return craft_rows().get(id, {}) as Dictionary


static func hover(id: String) -> bool:
	return is_pkg(id) and bool(row(id).get("hover", false))


static func walkin(id: String) -> bool:
	return is_pkg(id) and bool(row(id).get("walkin", false)) and flag("craftw1_walk_v66")


## The ids that fly as fighters or bombers (the pilot's seat and gun branch): the new non-hover craft.
static func plane_ids() -> Array:
	var out: Array = []
	for id in new_ids():
		if not bool(row(id).get("hover", false)):
			out.append(id)
	return out


## demo.gd: lay the package rows into the tuning table. Existing craft keep their own handling and stand; a new craft borrows the handling of the nearest craft the game
## already flies (numbers_from, unratified) and stands on the test range (data 'range'). The same dictionary, returned; untouched when OFF.
static func add_rows(tuning: Dictionary) -> Dictionary:
	if not on():
		return tuning
	var rng: Dictionary = _read().get("range", {})
	for id in craft_rows():
		if not is_pkg(id):
			continue
		var r: Dictionary = row(id)
		var isnew: bool = not tuning.has(id)
		var base: Dictionary = (tuning.get(id if not isnew else String(r.get("numbers_from", "dropship")), {}) as Dictionary).duplicate(true)
		if base.is_empty():
			continue
		for k in MERGE_KEYS:
			if r.has(k):
				base[k] = r[k]
		base["craftw1_v66"] = true
		if isnew:
			var st: Dictionary = rng.get(id, {})
			base["spawn"] = st.get("spawn", [0.0, 0.06, 0.0])
			base["yaw"] = float(st.get("yaw", 0.0))
			var ds: Dictionary = (_read().get("desert", {}) as Dictionary).get(id, {})
			if desert_game() and not ds.is_empty():   # the desert played inside the game host: the craft's desert stand, on the ground there
				var terr = load(DESERT_TERRAIN)
				terr.load_map()   # the sampler loads once; the game's own call later is then a no-op
				var st_v67: Vector3 = load("res://fps/v67/desertrim/rimpark.gd").stand(String(id), float(ds.x), float(ds.z), deg_to_rad(float(ds.get("yaw_deg", 0.0))))   # V67S4e RIMPARK (desertrim_v67 on): a Rim stand (the Gigas off V67S3's beyond_gash pad); off: the data stand
				base["spawn"] = [st_v67.x, float(terr.height_at(st_v67.x, st_v67.y)) + 0.06, st_v67.y]
				base["yaw"] = st_v67.z
				base["desert_stand_v66"] = true
			base["borrowed_from_v66"] = String(r.get("numbers_from", ""))
		tuning[id] = base
	return tuning


static func collision(id: String) -> Dictionary:
	if not _col.has(id):
		var d = JSON.parse_string(FileAccess.get_file_as_string(load("res://fps/v66/ffx02/bind.gd").collision_path(id, String(row(id).get("collisionData", "")))))   # FFX02 (ffx02_trebuchet_t1_v66): the T1 collision
		_col[id] = d if d is Dictionary else {}
	return _col[id]


static func marker(id: String, name: String) -> Variant:
	var m: Dictionary = collision(id).get("markers", {})
	if not m.has(name):
		return null
	var a: Array = m[name]
	return Vector3(float(a[0]), float(a[1]), float(a[2]))


## controller.gd setup_imported: each hitbox piece carries its zone (the package's DMGZONE tag). parts[i] is piece i (the gear boxes come after).
static func tag_parts(craft, col: Dictionary) -> void:
	if not is_pkg(String(craft.actor_id)):
		return
	var zones: Array = col.get("zones", [])
	for i in mini(zones.size(), craft.parts.size()):
		(craft.parts[i] as Node).set_meta("dmgzone_v66", String(zones[(i + 1) % zones.size()] if control_zone_shift else zones[i]))
	craft.set_meta("craftw1_v66", true)


## The zone of the piece a ray or shape query hit ("" = not a package craft, or a gear box).
static func zone_of(collider, shape_index: int) -> String:
	if not (collider is CollisionObject3D) or not (collider as Object).has_meta("craftw1_v66") or shape_index < 0:
		return ""
	var co := collider as CollisionObject3D
	var node = co.shape_owner_get_owner(co.shape_find_owner(shape_index))
	return String((node as Node).get_meta("dmgzone_v66", "")) if node is Node else ""


## combat.gd impact(): note which zone a shot landed on. Data only: no damage rule is applied (the zones are ready for one; gap row).
static func note_hit(hit: Dictionary) -> String:
	if not on() or not flag("craftw1_zones_v66") or hit.is_empty():
		return ""
	var z := zone_of(hit.get("collider"), int(hit.get("shape", -1)))
	if z == "":
		return ""
	var c = hit.collider
	last_hit = {"craft": c, "id": String(c.actor_id), "zone": z, "frame": Engine.get_physics_frames(), "position": hit.get("position", Vector3.ZERO), "local": (c as Node3D).to_local(hit.get("position", Vector3.ZERO))}
	var tally: Dictionary = c.get_meta("zone_hits_v66", {})
	tally[z] = int(tally.get(z, 0)) + 1
	c.set_meta("zone_hits_v66", tally)
	return z


static func zone_line(z: String) -> String:
	return "HIT · %s · %s" % [String(last_hit.get("id", "")).to_upper(), z.replace("_", " ")]


## effects.gd: the engine trail sockets of a package craft (craft metres), from its FX_THRUST_ markers; the stern centre when the package names none.
static func sockets(id: String) -> Array:
	var out: Array = []
	var m: Dictionary = collision(id).get("markers", {})
	for k in m:
		if String(k).begins_with("FX_THRUST"):
			out.append(m[k])
	if out.is_empty():
		var d: Array = collision(id).get("dimensions", [0, 4, 10])
		out.append([0.0, float(d[1]) * 0.5, float(d[2]) * 0.45])
	return out


static func hud_title(id: String) -> String:
	return String(row(id).get("role", "craft")).to_upper()


## controller.gd setup(): the walk floor, the ramp and the aboard watch of a package craft (null for anything else).
static func attach(craft) -> Node:
	if not is_pkg(String(craft.actor_id)):
		return null
	var n: Node = load("res://fps/v66/craftw1/aboard.gd").new()
	n.name = "CraftW1"
	craft.add_child(n)
	n.setup(craft)
	return n


## demo.gd: where a review start stands for this craft: at the foot of the ramp of a walk-in, else V65's spot beside the boarding point.
static func review_start(craft, fallback: Vector3) -> Vector3:
	if walkin(String(craft.actor_id)):
		var g = marker(String(craft.actor_id), "ACCESS_GROUND")
		if g != null:
			return craft.to_global((g as Vector3) + Vector3(0, 0, 2.5))
	return fallback


## possession.gd exit_vehicle(): a walk-in craft's pilot stands up beside his seat, on the walk floor (the shell is no floor: it is solid). null = use V65's exit.
static func exit_pose(player: CharacterBody3D, seat) -> Variant:
	if seat == null or seat.get("actor_id") == null or not walkin(String(seat.get("actor_id"))) or seat.get_node_or_null("CraftW1") == null:   # DESERTMAP fold: the rover has no actor_id
		return null
	var a = seat.get_node("CraftW1")
	if a.walk_body == null:
		return null
	var space := player.get_world_3d().direct_space_state
	for local in seat.exit_candidates:
		var g: Vector3 = seat.to_global(local)
		var q := PhysicsRayQueryParameters3D.create(g + Vector3.UP * 1.0, g - Vector3.UP * 1.5, WALK_LAYER, [player.get_rid()])
		var hit := space.intersect_ray(q)
		if hit.is_empty() or hit.collider != a.walk_body or hit.normal.y < 0.75:
			continue
		a.set_aboard(player, true)
		return hit.position + Vector3.UP * 0.045
	return null


## The desert map (fps/v66/desert): with the roster switch on, the five new craft stand at Firebase Anvil and beyond the Gash (data 'desert': x, z, yaw; north is -z).
## The desert's world node builds each one through its own spawn_craft (the one craft controller, the same tuning row), and each parked craft is given to the walk
## grids as an obstacle so soldiers and vehicles path round it. Returns the craft. [] off the desert or with the switch off.
static func desert_spawn(host, nav = null) -> Array:
	var out: Array = []
	if not roster_on() or host == null or not (host as Object).has_method("spawn_craft"):
		return out
	var tuning = JSON.parse_string(FileAccess.get_file_as_string("res://fps/data/tuning.json"))
	if not (tuning is Dictionary):
		return out
	tuning = add_rows(tuning)
	var stands: Dictionary = _read().get("desert", {})
	for id in new_ids():
		var st: Dictionary = stands.get(id, {})
		if st.is_empty() or not (tuning as Dictionary).has(id):
			continue
		var yaw := deg_to_rad(float(st.get("yaw_deg", 0.0)))
		var c = host.spawn_craft(id, tuning[id], Vector3(float(st.x), 0.0, float(st.z)), yaw)
		if c == null:
			continue
		c.set_meta("desert_stand_v66", true)
		out.append(c)
		if nav != null and (nav as Object).has_method("add_obstacle"):
			var k := 0
			var polys: Array = ground_polys(c)
			var has_ramp: bool = (row(String(id)).get("ramp_rect", []) as Array).size() == 4
			for poly in polys:
				# legs and pads keep 0.6 m off; the ramp plate (the last one) only 0.2 m, so the ground right at its toe stays walkable
				nav.add_obstacle("craftw1_%s_%d" % [String(id), k], poly, 0.2 if (has_ramp and k == polys.size() - 1) else 0.6)
				k += 1
	return out


## The parked craft's footprint on the ground: its width by its length, turned to its heading (map x, z).
static func footprint(craft) -> PackedVector2Array:
	var r: Dictionary = row(String(craft.actor_id))
	var hw := float(r.get("width", 10.0)) * 0.5
	var hl := float(r.get("length", 10.0)) * 0.5
	var out := PackedVector2Array()
	for k in [Vector3(-hw, 0, -hl), Vector3(hw, 0, -hl), Vector3(hw, 0, hl), Vector3(-hw, 0, hl)]:
		var w: Vector3 = (craft as Node3D).to_global(k)
		out.append(Vector2(w.x, w.z))
	return out


## squad_v58.gd and seatdoor/door.gd, where they read data/v58/squad.json passenger_seats for a craft id: a package craft's own troop and crew seats
## (craftw1_seats_v66), in the same row shape, so Marines board it through the one seat door like the Pelican's. `rows` comes back untouched otherwise.
static func passenger_rows(id: String, rows: Array) -> Array:
	if id == "pelican":
		return load("res://fps/v66/vehsweep/pelican.gd").passenger_rows(rows)   # V66 VEHSWEEP (vehsweep_pelican_v66): the D77 Pelican's ten troop seats; the old rows when off
	if not is_pkg(id) or not flag("craftw1_seats_v66"):
		return rows
	var mine: Array = row(id).get("troop_seats", [])
	mine = load("res://fps/v66/bfflight/seats.gd").troop_rows(id, mine)   # V66 BFFLIGHT (bfseats_v66, #36): the Falcon's 2 door-gunner and 2 passenger seats
	return mine if not mine.is_empty() else rows


## What a parked craft blocks at ground level, for the walk grids: one rectangle (map x, z) per hitbox piece that comes within `low_m` of the ground
## (legs, pads, skids, a low chin or belly). A tall craft on legs (the Vulture) leaves the ground under its hull free, so troops can walk to its ramp;
## a craft that floats (Gigas, Lich) blocks nothing. A craft whose hull sits on the ground (Falcon, Hawk) blocks its hull.
static func ground_polys(craft, low_m := 1.0) -> Array:
	var out: Array = []
	var col: Dictionary = collision(String(craft.actor_id))
	for pts in col.get("parts", []):
		var lo := Vector3(INF, INF, INF)
		var hi := Vector3(-INF, -INF, -INF)
		for q in pts:
			var v := Vector3(float(q[0]), float(q[1]), float(q[2]))
			lo = lo.min(v)
			hi = hi.max(v)
		if lo.y >= low_m:
			continue
		var poly := PackedVector2Array()
		for kxz in [Vector2(lo.x, lo.z), Vector2(hi.x, lo.z), Vector2(hi.x, hi.z), Vector2(lo.x, hi.z)]:
			var w: Vector3 = (craft as Node3D).to_global(Vector3(kxz.x, 0.0, kxz.y))
			poly.append(Vector2(w.x, w.z))
		out.append(poly)
	# the lowered ramp of a walk-in: a soldier on the ground cannot walk under or through the plate (it is a thing, from the ground up), so its
	# outline blocks the walk grid too; he comes round to its toe (checker 2 and the tightened TROOPWALK, 27 Nov: Marines from the nose walked under it)
	var rr: Array = row(String(craft.actor_id)).get("ramp_rect", [])
	if rr.size() == 4:
		var rp := PackedVector2Array()
		for kxz in [Vector2(float(rr[0]), float(rr[2])), Vector2(float(rr[1]), float(rr[2])), Vector2(float(rr[1]), float(rr[3])), Vector2(float(rr[0]), float(rr[3]))]:
			var w2: Vector3 = (craft as Node3D).to_global(Vector3(kxz.x, 0.0, kxz.y))
			rp.append(Vector2(w2.x, w2.y if false else w2.z))
		out.append(rp)
	return out


## crew_v58.gd, the boarding step, when a Marine has reached his boarding point: may he be seated NOW? A package craft with the seats switch on takes
## troops only while it is parked (its ramp is down only then: Costa, "the bay to get in only comes down when you're landed"); he waits at the ramp
## otherwise. True for everything else (V65's behaviour).
static func can_board(v) -> bool:
	if control_board_any or v == null or not is_instance_valid(v) or v.get("actor_id") == null:
		return true
	if not is_pkg(String(v.actor_id)) or not flag("craftw1_seats_v66"):
		return true
	return String(v.get("flight_state")) == "parked"


## use_list.gd in_reach(), the ONE "which seat is in reach" question: a walk-in package craft's own walk walls and floors stand between a body and its
## boarding point (the pilot's seat is in the cockpit; from the cabin there is a bulkhead in the way). A ray on the walk layer from the body's chest to
## the boarding point at chest height; anything of that craft's walk floor in between = not in reach; and further than the walk-in seat reach = not in
## reach. False for everything else (V65's behaviour).
static func seat_blocked(host, origin: Vector3) -> bool:
	if control_no_seat_wall or host == null or not is_instance_valid(host) or host.get("actor_id") == null:
		return false
	if not walkin(String(host.actor_id)):
		return false
	var a = (host as Node).get_node_or_null("CraftW1")
	if a == null or a.walk_body == null or host.get("board_anchor") == null:
		return false
	load("res://fps/v66/seatnear/pilotreach.gd").snap(host, a)   # J-123 r3 (w1pilotsnap_v66): no walk floor within reach of the pilot's point = it moves onto the floor (nothing when off)
	# and the seat of a walk-in is taken from beside it: the game's 4.2 m boarding reach is for a door on the outside of a hull; inside a craft it would
	# reach from the cabin through the cockpit doorway (values.walkin_seat_reach_m, a GUESS: 2.5 m)
	if origin.distance_to((host as Node3D).to_global(host.board_anchor)) > float((_read().get("values", {}) as Dictionary).get("walkin_seat_reach_m", 2.5)):
		return true
	var to: Vector3 = (host as Node3D).to_global(host.board_anchor) + (host as Node3D).global_basis.y.normalized() * 1.1
	var from: Vector3 = origin + (host as Node3D).global_basis.y.normalized() * 1.1
	var hit: Dictionary = (host as Node3D).get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(from, to, WALK_LAYER))
	return not hit.is_empty() and hit.collider == a.walk_body
