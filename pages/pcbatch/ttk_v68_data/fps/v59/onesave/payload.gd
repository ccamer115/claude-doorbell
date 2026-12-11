## V59 lane ONESAVE (S-2026-11-14-V59, W2b; Costa R-P58-B2: "One save for the whole game. The save file covers the on-foot game too: spawned vehicles,
## wrecks, the squad's mode, soldiers, seats, everything. Not a separate on-foot save."; R-P58-ONEGAME). Everything here is fiction (a video game).
##
## THE ON-FOOT SECTION OF THE ONE SAVE. The commander's save action (client/save/save_ui.gd `save`, galaxy_save_client.gd `save`) asks `section(view)` on
## the main thread before it posts the write; the section rides in the same file as the world (sim/save/save_file.gd puts it after the blob under
## `onfoot_v59`). A load (`save_ui.load_save`, `galaxy_save_client.apply_pending`) checks it BEFORE anything changes (`check`: a damaged section refuses
## the whole load), then `arm(view, section)` keeps it until the body exists: applied at once when the player is on foot in the hangar, else on the
## next F8 drop (`on_drop`, one marked line in client/view3d_m01/drop_m04.gd).
##
## What it carries (version 1): the body (place, facing, eye pitch, health, the two gun slots with their rounds, the gun in hand, grenades, the points
## ledger's seat: points, armour, overshield), every requisitioned vehicle and wreck (req.gd `snapshot`), every other vehicle and craft (place, hit
## points, wreck), the soldiers (type, gun, team, squad, place, facing, health, shield) and the director's next id and landed-Spirit marks, the player's
## squad (squad_v58 `snapshot`: mode, leader, guard point, members), and who sits where. Seats are put back ONLY through L1's door
## (fps/v59/seatdoor/door.gd `SeatDoor.enter`), never by writing a seat field (ONESEATSCAN).
## It reads squad and crew state through getters and existing snapshot calls; it writes the scene only on a load. No sim field is written here.

const OneSave := preload("res://fps/v59/onesave/loader.gd")
const SeatDoor := preload("res://fps/v59/seatdoor/door.gd")
const VehDmg := preload("res://fps/v58/vehdmg_v58.gd")
const SquadV58 := preload("res://fps/v58/squad_v58.gd")
const Points := preload("res://fps/points/points.gd")
const SaveFile := preload("res://sim/save/save_file.gd")
const KEY := SaveFile.SECTION_KEY_V59   ## the envelope member (sim/save/save_file.gd)

## The section waiting for the body (armed by a load, spent by `on_drop` / `apply_now`), or {}.
static var pending: Dictionary = {}
## What the last apply did (the gauges read it): {"ok", "why", "vehicles", "soldiers", "seats", "seats_refused", ...}.
static var last_apply: Dictionary = {}
static var applies: int = 0
## ONESAVE59's negative control (never set in the game): the writer leaves the on-foot section out of the save.
static var control_skip_writer: bool = false
## OLDSAVE59's negative control (never set in the game): a load does not check the on-foot section before it goes on.
static var control_no_check: bool = false


# ------------------------------------------------------------------ where the body is

## The view's drop controller (client/view3d_m01/drop_m04.gd), or null.
static func drop_of(view):
	if view == null or not is_instance_valid(view):
		return null
	var l3 = view.get("view3d_m01")
	if l3 == null or not is_instance_valid(l3):
		return null
	return l3.get_node_or_null("DropM04")


## The on-foot game (fps/systems/demo.gd) behind the view, or null when the player never dropped.
static func game_of(view):
	var drop = drop_of(view)
	if drop == null:
		return null
	var g = drop.get("demo")
	return g if g != null and is_instance_valid(g) else null


# ------------------------------------------------------------------ the section: encode, check

static func _v3(v: Vector3) -> Array:
	return [v.x, v.y, v.z]


static func _to_v3(a, d := Vector3.ZERO) -> Vector3:
	if a is Array and (a as Array).size() >= 3:
		return Vector3(float(a[0]), float(a[1]), float(a[2]))
	return d


## The section the save carries, or {} (switch off, the control, no body yet). Main thread only (it reads nodes).
static func section(view) -> Dictionary:
	if not OneSave.on() or control_skip_writer:
		return {}
	var game = game_of(view)
	if game == null:
		return {}
	var drop = drop_of(view)
	var state := collect(game)
	state["active"] = bool(drop.get("active")) if drop != null else false
	state["drops"] = int((drop.get("stats") as Dictionary).get("drops", 0)) if drop != null else 0
	return encode(state)


## var_to_bytes keeps every float exact (JSON text does not); the sha lets a load refuse a damaged section before anything changes.
static func encode(state: Dictionary) -> Dictionary:
	var b64 := Marshalls.raw_to_base64(var_to_bytes(state))
	return {"v": int(OneSave.value("version", 1)), "b64": b64, "sha": b64.sha256_text()}


## {"ok", "state", "why"}: "ok" true with an empty state when the save has no section (an older save: it loads as before).
static func decode(sec) -> Dictionary:
	if sec == null:
		return {"ok": true, "state": {}, "why": ""}
	if not (sec is Dictionary):
		return {"ok": false, "state": {}, "why": "the on-foot part of this save is damaged (not a section)"}
	var d: Dictionary = sec
	if int(d.get("v", -1)) != int(OneSave.value("version", 1)):
		return {"ok": false, "state": {}, "why": "the on-foot part of this save is version %s; this build reads %d" % [str(d.get("v", "?")), int(OneSave.value("version", 1))]}
	var b64 := String(d.get("b64", ""))
	if b64 == "" or b64.sha256_text() != String(d.get("sha", "")):
		return {"ok": false, "state": {}, "why": "the on-foot part of this save is damaged (its check sum does not match)"}
	var raw: PackedByteArray = Marshalls.base64_to_raw(b64)
	var st = bytes_to_var(raw) if raw.size() > 0 else null
	if not (st is Dictionary):
		return {"ok": false, "state": {}, "why": "the on-foot part of this save is damaged (it did not decode)"}
	return {"ok": true, "state": st, "why": ""}


## A load's first question, asked on the file's header before anything changes: "" = go on (no section, or a good one), else the refusal.
static func check(header: Dictionary) -> String:
	if not OneSave.on() or control_no_check:
		return ""
	var key := KEY
	if not header.has(key):
		return ""
	var r := decode(header[key])
	return "" if bool(r["ok"]) else "Load refused: %s. Nothing was changed." % String(r["why"])


# ------------------------------------------------------------------ collect (save)

## The game's lists of seat hosts, in the order the hangar builds them (node names are made up per build: "@VehicleBody3D@1342"; list places are not).
const HOST_LISTS := ["vehicles", "veh58", "aircraft", "seat_hosts_v59"]


static func _list_of(game, nm: String) -> Array:
	if nm == "stations":
		return game.combat.stations if game.get("combat") != null and game.combat != null and game.combat.get("stations") != null else []
	var l = game.get(nm)
	return l if l != null else []


## A seat host's key in the section: "req:<i>" for the i-th requisitioned vehicle (req.gd snapshot order), else "<list>:<i>" (its place in the game's own
## host list: vehicles, veh58, aircraft, stations, seat_hosts_v59). "" = a host in no list.
static func host_key(game, host, req_list: Array) -> String:
	for i in req_list.size():
		if req_list[i] == host:
			return "req:%d" % i
	for nm in HOST_LISTS + ["stations"]:
		var l: Array = _list_of(game, nm)
		for i in l.size():
			if l[i] == host:
				return "%s:%d" % [nm, i]
	return ""


static func _req_live(game) -> Array:
	var out: Array = []
	var req = game.get("req_v58")
	if req == null or not is_instance_valid(req):
		return out
	for v in req.spawned:
		if v != null and is_instance_valid(v):
			out.append(v)
	return out


static func collect(game) -> Dictionary:
	var out := {"version": int(OneSave.value("version", 1))}
	if load("res://fps/v59/onebuilder/loader.gd").r7_on():   # V61 SHIP-A (sof_r7_v61): the save says which map it was made on (no key when OFF: V60's payload exactly)
		out["map"] = "sof_r7"
	var player = game.get("player")
	var poss = game.get("possession")
	# the body
	var body := {}
	if player != null and is_instance_valid(player):
		body["pos"] = _v3(player.global_position)
		body["yaw"] = float(player.rotation.y)
		body["pitch"] = float(player.eye.rotation.x) if player.get("eye") != null else 0.0
	body["mode"] = String(poss.mode) if poss != null else "ON_FOOT"
	var vit = game.get("vitals")
	body["health"] = float(vit.health) if vit != null else 100.0
	var rifle = game.get("rifle")
	var arms = rifle.get("arms") if rifle != null else null
	if arms != null and is_instance_valid(arms):
		var slots: Array = (arms.slots as Array).duplicate(true)
		var held := int(arms.held)
		if not (slots[held] as Dictionary).is_empty():   # the gun in hand counts its rounds on the rifle (store_current's rule, read only)
			slots[held]["ammo"] = int(rifle.ammo)
			slots[held]["reserve"] = int(rifle.reserve)
		body["arms"] = {"slots": slots, "held": held, "grenades": (arms.grenades as Dictionary).duplicate(), "gsel": String(arms.gsel)}
	elif rifle != null:
		body["rifle"] = {"ammo": int(rifle.ammo), "reserve": int(rifle.reserve)}
	if Points.enabled():
		body["points"] = (Points.ledger.seat(Points.local_seat) as Dictionary).duplicate(true)
	out["body"] = body
	# vehicles: the requisitioned ones (with wrecks) by the requisition's own snapshot, every other host by its place
	var req = game.get("req_v58")
	var req_list := _req_live(game)
	out["req"] = req.snapshot() if req != null and is_instance_valid(req) else {}
	var fixed: Array = []
	for h in SeatDoor.hosts_of(game):
		if req_list.has(h) or not (h is PhysicsBody3D):
			continue
		if h is StaticBody3D:
			continue   # gunnery chairs are bolted to the floor: only who sits in them is carried
		var key := host_key(game, h, req_list)
		if key == "":
			continue
		var e := {"key": key, "xf": (h as Node3D).global_transform, "class": (h as Node).get_class(), "props": {}}
		if h is RigidBody3D:
			e["vel"] = (h as RigidBody3D).linear_velocity
			e["ang"] = (h as RigidBody3D).angular_velocity
		elif h is CharacterBody3D:
			e["vel"] = (h as CharacterBody3D).velocity
		for pn in (OneSave.value("host_props", []) as Array):   # a craft in the air: its flight state, so it flies on instead of dropping (data: host_props)
			if String(pn) in h:
				var pv = h.get(String(pn))
				if pv is bool or pv is int or pv is float or pv is String or pv is Vector3:
					e.props[String(pn)] = pv
		if VehDmg.on():
			e["hp"] = VehDmg.hp(h)
			e["wreck"] = VehDmg.wrecked(h)
		fixed.append(e)
	out["fixed"] = fixed
	# soldiers
	var dir = game.get("soldiers")
	if dir != null and is_instance_valid(dir):
		var sl: Array = []
		for s in dir.soldiers:
			if s == null or not is_instance_valid(s) or String(s.role) == "dummy":
				continue
			if not bool(s.alive):
				continue
			sl.append({"id": int(s.id), "type": String(s.type_id), "gun": String(s.weapon.id) if s.weapon != null else "", "team": String(s.team),
				"squad": String(s.squad), "role": String(s.role), "pos": _v3(s.global_position), "yaw": float(s.rotation.y),
				"hp": float(s.hp), "shield": float(s.shield)})
		out["soldiers"] = {"list": sl, "next_id": int(dir.next_id), "deployed": (dir.deployed as Dictionary).duplicate(true)}
		var sq = SquadV58.of(game)
		if sq != null and is_instance_valid(sq):
			out["squad"] = sq.snapshot()
	# who sits where (read from the world through the door)
	var seats: Array = []
	for h in SeatDoor.hosts_of(game):
		for r in SeatDoor.riders(game, h):
			var b = r.get("body")
			if b == null or not is_instance_valid(b):
				continue
			var who := "player" if SeatDoor.is_player(game, b) else ("soldier:%d" % int(b.get("id")) if b.get("id") != null else "")
			if who == "":
				continue
			seats.append({"who": who, "host": host_key(game, h, req_list), "role": String(r.get("role", ""))})
	out["seats"] = seats
	return out


# ------------------------------------------------------------------ load: arm, then apply when the body exists

## After a load put the world back: keep the section for the body. Applied now when the player stands in the hangar, else on the next F8.
## Returns the decoded state's size (0 = nothing armed). The caller has already passed `check`.
static func arm(view, header: Dictionary, owner = null) -> int:
	pending = {}
	if not OneSave.on():
		return 0
	var key := KEY
	if not header.has(key):
		return 0
	var r := decode(header[key])
	if not bool(r["ok"]):
		return 0
	pending = r["state"]
	# the section belongs to the game that loaded it: when that view (or, for a galaxy load, that app) goes, it goes too, so a later game's first F8
	# never takes a stale body (found by the gauge: a load with no F8, then a new game)
	var o = owner if owner != null else view
	if o is Node and is_instance_valid(o):
		(o as Node).tree_exiting.connect(func(): load("res://fps/v59/onesave/payload.gd").forget("owner left"), CONNECT_ONE_SHOT)
	var drop = drop_of(view)
	if drop != null and bool(drop.get("active")) and game_of(view) != null:
		apply_now.call_deferred(game_of(view))   # the player loaded on foot: the body is there now (after the view's restart settles)
	return pending.size()


static var forgotten: int = 0


static func forget(why: String) -> void:
	if not pending.is_empty():
		forgotten += 1
		print("ONESAVE FORGET the waiting on-foot section (%s)" % why)
	pending = {}


## client/view3d_m01/drop_m04.gd toggle(): the player dropped; a section waiting from a load goes into the body as soon as the hangar's own start is done
## (its Marines, crews and the squad are made over the first frames of a fresh hangar; the save's soldiers replace them, so they must exist first).
static func on_drop(drop) -> void:
	if pending.is_empty() or drop == null:
		return
	var g = drop.get("demo")
	if g == null or not is_instance_valid(g):
		return
	if ready_for(g):
		apply_now(g)
		return
	var w := Waiter.new()
	w.name = "OneSaveWaiterV59"
	w.game = g
	g.add_child(w)


## True when a fresh hangar has made what its start makes: the walking grid, the director's first second, the squad (when its switch is on).
static func ready_for(game) -> bool:
	var dir = game.get("soldiers")
	if dir != null and is_instance_valid(dir):
		if dir.get("nav") == null or not dir.nav.built or float(dir.clock) < READY_DIR_S:
			return false
	if load("res://fps/v58/loader.gd").flag("squad_spirit_v58"):
		var sq = SquadV58.of(game)
		if sq == null or not bool(sq.spawned):
			return false
	return true


const READY_DIR_S := 1.0        ## a guess: the director's clock seconds after which the start's deferred spawns are made (D-V59-ONESAVE-6)
const READY_MAX_FRAMES := 900   ## a guess: 15 s at 60 Hz; past it the section is applied anyway and the report says so


class Waiter:
	extends Node
	var game: Node
	var frames := 0

	func _physics_process(_dt: float) -> void:
		frames += 1
		if game == null or not is_instance_valid(game):
			queue_free()
			return
		var p = load("res://fps/v59/onesave/payload.gd")
		if p.pending.is_empty():
			queue_free()
			return
		var ok: bool = p.ready_for(game)
		if ok or frames >= p.READY_MAX_FRAMES:
			var r: Dictionary = p.apply_now(game)
			r["waited_frames"] = frames
			r["start_ready"] = ok
			queue_free()


static func apply_now(game) -> Dictionary:
	if pending.is_empty() or game == null or not is_instance_valid(game):
		return {}
	var st := pending
	pending = {}
	last_apply = apply(game, st)
	applies += 1
	print("ONESAVE APPLY %s" % str(last_apply))
	return last_apply


static func apply(game, st: Dictionary) -> Dictionary:
	var rep := {"ok": true, "why": "", "vehicles": 0, "fixed": 0, "soldiers_moved": 0, "soldiers_spawned": 0, "soldiers_removed": 0, "seats": 0, "seats_refused": [], "body": false}
	var poss = game.get("possession")
	var player = game.get("player")
	# 1. everybody out of every seat first, through the door (a load is a reset: reason "release" is never refused)
	if SeatDoor.on():
		for h in SeatDoor.hosts_of(game):
			if not SeatDoor.riders(game, h).is_empty():
				SeatDoor.eject_all(game, h, "release")
	# 2. the requisitioned vehicles and their wrecks (req.gd's own restore: clear, make, place, hit points, wreck)
	var req = game.get("req_v58")
	var req_list: Array = []
	var rq: Dictionary = st.get("req", {})
	if req != null and is_instance_valid(req) and not rq.is_empty():
		rep["vehicles"] = int(req.restore(rq))
		req_list = _req_live(game)
	# 4. soldiers: the saved ones stand where they stood; ones the save does not hold go; missing ones are made again under their own id
	var dir = game.get("soldiers")
	var ss: Dictionary = st.get("soldiers", {})
	if dir != null and is_instance_valid(dir) and not ss.is_empty():
		var want: Dictionary = {}
		for e in ss.get("list", []):
			want[int(e.id)] = e
		for s in (dir.soldiers as Array).duplicate():
			if s == null or not is_instance_valid(s) or String(s.role) == "dummy":
				continue
			if not want.has(int(s.id)) or not bool(s.alive):
				if want.has(int(s.id)) and not bool(s.alive):
					continue   # a corpse of a soldier the save holds alive: he is made again below under a new body
				_remove_soldier(dir, s)
				rep["soldiers_removed"] = int(rep["soldiers_removed"]) + 1
		var keep_next := int(dir.next_id)
		for id in want:
			var e: Dictionary = want[id]
			var s = dir.by_id.get(int(id), null)
			if s != null and is_instance_valid(s) and (not bool(s.alive) or String(s.type_id) != String(e.type) or String(s.squad) != String(e.squad)):
				_remove_soldier(dir, s)   # dead, or another body that got his number from the hangar's own start: he is made again
				s = null
			if s == null or not is_instance_valid(s):
				dir.next_id = int(id)
				s = dir.spawn(String(e.type), String(e.gun), _to_v3(e.pos), float(e.yaw), String(e.squad), String(e.role) == "leader")
				if s == null:
					continue
				rep["soldiers_spawned"] = int(rep["soldiers_spawned"]) + 1
			else:
				rep["soldiers_moved"] = int(rep["soldiers_moved"]) + 1
			s.global_position = _to_v3(e.pos)
			s.rotation.y = float(e.yaw)
			s.velocity = Vector3.ZERO
			s.hp = float(e.get("hp", s.hp))
			s.shield = float(e.get("shield", s.shield))
			if s.get("brain") != null and s.brain.get("post") != null and String(e.squad) != "":
				pass   # a squad Marine's post is the squad's to give (follow / guard); a post Marine keeps the post he was made with
		dir.next_id = maxi(maxi(keep_next, int(ss.get("next_id", 1))), int(dir.next_id))
		dir.deployed = (ss.get("deployed", {}) as Dictionary).duplicate(true)
	# 5. the player's squad: mode, leader, guard point, members (squad_v58's own restore)
	var sq = SquadV58.of(game)
	if sq != null and is_instance_valid(sq) and (st.get("squad", {}) as Dictionary).size() > 0:
		sq.restore(st.squad)
	# 6. the body: on foot first, then place, facing, health, guns, points
	var b: Dictionary = st.get("body", {})
	if player != null and is_instance_valid(player) and not b.is_empty():
		if poss != null and String(poss.mode) != "ON_FOOT" and SeatDoor.on():
			SeatDoor.exit(game, player, "release", {"force": true})
		player.global_position = _to_v3(b.get("pos"), player.global_position)
		player.rotation.y = float(b.get("yaw", player.rotation.y))
		if load("res://fps/v59/onebuilder/loader.gd").r7_on() != (String(st.get("map", "")) == "sof_r7"):   # V61 SHIP-A (sof_r7_v61): a save made on the other map (old <-> r7) puts the body at this map's drop, never inside metal, and says so; a V60 save (no map key) with r7 OFF is untouched
			var ds = (game.get("review_starts") as Dictionary).get("demo", null) if game.get("review_starts") is Dictionary else null
			if ds is Dictionary:
				player.global_position = Vector3(float(ds.position[0]), float(ds.position[1]), float(ds.position[2]))
				player.rotation.y = float(ds.get("yaw", 0.0))
			var pm = game.get("possession")
			if pm != null:
				pm.message = "This save was made on another hangar map: you are at the hangar's drop"
		if player.get("eye") != null:
			player.eye.rotation.x = float(b.get("pitch", player.eye.rotation.x))
		player.velocity = Vector3.ZERO
		var vit = game.get("vitals")
		if vit != null:
			vit.health = float(b.get("health", vit.health))
		var rifle = game.get("rifle")
		var arms = rifle.get("arms") if rifle != null else null
		var ab: Dictionary = b.get("arms", {})
		if arms != null and is_instance_valid(arms) and not ab.is_empty():
			arms.slots = (ab.get("slots", arms.slots) as Array).duplicate(true)
			arms.held = int(ab.get("held", 0))
			arms.grenades = (ab.get("grenades", arms.grenades) as Dictionary).duplicate()
			arms.gsel = String(ab.get("gsel", arms.gsel))
			arms._equip_held()
		elif rifle != null and b.has("rifle"):
			rifle.ammo = int(b.rifle.ammo)
			rifle.reserve = int(b.rifle.reserve)
		if Points.enabled() and b.has("points"):
			var seat: Dictionary = Points.ledger.seat(Points.local_seat)
			for k in (b.points as Dictionary):
				seat[k] = b.points[k]
		rep["body"] = true
	# 6b. a host a seat goes back into must take a body: a craft in the air or a vehicle still rolling is stopped, and recovered to its pad if it
	# still cannot be boarded (the door's own rule: "stop / land first"); step 8 then puts it back where it was, in the air, with its speed and flight state,
	# and the seated bodies go with it (they ride their seats).
	if SeatDoor.on():
		for e in st.get("seats", []):
			var sh = _host_from_key(game, String(e.get("host", "")), req_list)
			if sh == null or not is_instance_valid(sh) or not sh.has_method("can_exit") or bool(sh.can_exit()):
				continue
			if sh is RigidBody3D:
				(sh as RigidBody3D).linear_velocity = Vector3.ZERO
				(sh as RigidBody3D).angular_velocity = Vector3.ZERO
			elif sh is CharacterBody3D:
				(sh as CharacterBody3D).velocity = Vector3.ZERO
			if not bool(sh.can_exit()) and sh.has_method("safe_reset"):
				sh.safe_reset(player)
				rep["recovered_for_seat"] = int(rep.get("recovered_for_seat", 0)) + 1
	# 7. who sits where: ONLY through L1's door (SeatDoor.enter; never a seat field)
	if SeatDoor.on():
		for e in st.get("seats", []):
			var host = _host_from_key(game, String(e.get("host", "")), req_list)
			var who := String(e.get("who", ""))
			var body = null
			if who == "player":
				body = player
			elif who.begins_with("soldier:") and dir != null:
				body = dir.by_id.get(int(who.substr(8)), null)
			if host == null or body == null or not is_instance_valid(body):
				(rep["seats_refused"] as Array).append("%s -> %s: gone" % [who, String(e.get("host", ""))])
				continue
			var r: Dictionary = SeatDoor.enter(game, body, host, String(e.get("role", "")), {"enforce_reach": false})
			if bool(r.get("ok", false)):
				rep["seats"] = int(rep["seats"]) + 1
			else:
				(rep["seats_refused"] as Array).append("%s -> %s: %s" % [who, String(e.get("host", "")), String(r.get("why", ""))])
	elif not (st.get("seats", []) as Array).is_empty():
		rep["why"] = "seatdoor_v59 is off: seats are not put back (the bodies stand at their seats' places)"
	# 8. every other vehicle and craft: place, speed, flight state, hit points, wreck (after the seats: the riders go with their host)
	for e in st.get("fixed", []):
		var key := String(e.get("key", ""))
		if key.begins_with("req:"):
			continue
		var h = _host_from_key(game, key, req_list)
		if h == null or not (h is Node3D) or (h as Node).get_class() != String(e.get("class", (h as Node).get_class())):
			continue
		(h as Node3D).global_transform = e.get("xf", (h as Node3D).global_transform)
		if h is RigidBody3D:
			(h as RigidBody3D).linear_velocity = e.get("vel", Vector3.ZERO)
			(h as RigidBody3D).angular_velocity = e.get("ang", Vector3.ZERO)
		elif h is CharacterBody3D:
			(h as CharacterBody3D).velocity = e.get("vel", Vector3.ZERO)
		var props: Dictionary = e.get("props", {})
		for pn in props:
			if String(pn) in h and typeof(h.get(String(pn))) == typeof(props[pn]):
				h.set(String(pn), props[pn])
		if h.get("spawn_pose") != null:
			pass   # a vehicle's spawn pose is its parking spot, not where it stands now: left alone
		if VehDmg.on() and e.has("hp"):
			if not bool(e.get("wreck", false)) and VehDmg.wrecked(h):
				VehDmg.repair(game, h)   # whole in the save, a wreck now (a load in the same session): vehdmg's own repair puts the hull back
				rep["repaired"] = int(rep.get("repaired", 0)) + 1
			VehDmg.st(h).hp = float(e.hp)
			if bool(e.get("wreck", false)) and not VehDmg.wrecked(h):
				h.set("vd_wreck", true)
				VehDmg.st(h).wreck = true
				VehDmg._make_wreck(game, h)
		rep["fixed"] = int(rep["fixed"]) + 1
	return rep


static func _host_from_key(game, key: String, req_list: Array):
	if key.begins_with("req:"):
		var i := int(key.substr(4))
		return req_list[i] if i >= 0 and i < req_list.size() else null
	var c := key.find(":")
	if c <= 0:
		return null
	var l: Array = _list_of(game, key.substr(0, c))
	var j := int(key.substr(c + 1))
	return l[j] if j >= 0 and j < l.size() else null


## A soldier the loaded save does not hold leaves the scene (no kill: no points, no kill feed, no corpse).
static func _remove_soldier(dir, s) -> void:
	dir.soldiers.erase(s)
	dir.by_id.erase(int(s.id))
	for k in dir.squads:
		var sqd = dir.squads[k]
		if sqd != null and (sqd.members as Array).has(int(s.id)):
			sqd.members.erase(int(s.id))
	if SeatDoor.on() and not SeatDoor.seat_of(dir.game, s).is_empty():   # step 1 emptied every seat; a soldier still seated leaves by the door
		SeatDoor.npc_leave(dir.game, s, "release")
	s.queue_free()
