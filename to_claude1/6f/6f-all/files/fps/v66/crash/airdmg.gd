## V66 lane CRASH (S-2026-11-27-CRASH), switch airdmg_v66: aircraft join VEHDMG's one hit-point pool. Everything here is fiction (a video game).
## Costa 26 Nov: "you should be able to receive a certain amount of damage where it doesn't instantly destroy the vehicle but basically disables it,
## causing it to crash." Picks (claude.ai/artifact/Ed5doLrtjgNnZmYqGdsYFz): Disabled at 10 % hull left for small craft, 20 % for the rest; one big hit
## can skip straight to destroyed; hit zones (an engine shot out disables at once on that side).
## Before this (V65) no round, shell or grenade hurt an aircraft: only collisions (fps/actors/dropship/controller.gd v58_crash_tick), and a destroyed craft was
## teleported back to the hangar. Every VEHDMG entry point (damage, splash, shell_hit, player_round, soldier_round) forwards a craft here (one hook line each in
## fps/v58/vehdmg_v58.gd), so the player's rifle, a soldier's round, a tank shell, a grenade and another vehicle's explosion all wear the same craft hull.
## States: "ok" -> "disabled" (dead stick, fps/v66/crash/deadstick.gd) -> "down" (touched down or destroyed: crashed hull / wreck, fps/v66/crash/mgr.gd)
## -> "gone" (sunk; the craft itself waits on its pad for the replacement time). The same rule for the player, a Marine pilot and an enemy pilot.
## Views (Rule 10): the first-person game (pilot, passenger, on foot); the craft exist only there. Nothing under sim/ reads this.
extends RefCounted

const L := preload("res://fps/v66/crash/loader.gd")
const AirbalV68 := preload("res://fps/v68/airbal/airbal.gd")   # V68 AIRBAL (airbal_v68): hull hp, collision share, engine panels (data/v68/airbal.json; OFF = pass-through)

## gauge controls only (tests/v66/crash/test_crash.gd); never set in the game
static var control_no_disable := false     ## the disabled line is ignored: a craft flies on to zero and blows (the V65-like path)
static var control_no_zones := false       ## zone tags are ignored (an engine hit is plain hull damage)


static func on() -> bool:
	return L.flag("airdmg_v66")


static func is_craft(o) -> bool:
	return o != null and is_instance_valid(o) and o is CharacterBody3D and o.get("kind") != null and String(o.get("kind")) == "DROPSHIP"


static func aid(c) -> String:
	return String(c.get("actor_id")) if c.get("actor_id") != null else "pelican"


static func row(c) -> Dictionary:
	return L.craft_row(aid(c))


static func size_class(c) -> String:
	return String(row(c).get("class", "medium"))


static func st(c) -> Dictionary:
	if not c.has_meta("cr66"):
		var hp0 := float(row(c).get("hp", 800))
		hp0 = AirbalV68.hull_hp(aid(c), hp0)   # V68 AIRBAL (airbal_v68): the MAD hull table (OFF or no row: unchanged); the disabled line is a share of this max
		c.set_meta("cr66", {"hp": hp0, "max": hp0, "state": "ok", "jam": "", "hits": 0, "taken": 0.0, "by_team": {}, "last_src": {}, "zone_hits": {},
			"tail_hit": false, "fuse": 0.0, "t_disabled": 0.0, "disabled_n": 0, "destroyed_n": 0, "why": ""})
	return c.get_meta("cr66")


static func state(c) -> String:
	if not is_craft(c) or not c.has_meta("cr66"):
		return "ok"
	return String(st(c).state)


static func disabled(c) -> bool:
	return on() and is_craft(c) and c.has_meta("cr66") and String(st(c).state) == "disabled"


static func down(c) -> bool:
	return on() and is_craft(c) and c.has_meta("cr66") and String(st(c).state) in ["down", "gone"]


static func disable_line(c) -> float:
	return float(L.class_row(aid(c)).get("disable_frac", 0.2)) * float(st(c).max)


## Who the craft fights for: unsc while the player flies it, else "" (anyone may hit an empty craft). A crew manager's team wins where one rides it.
static func team_of(game, c) -> String:
	if game != null and game.get("possession") != null and game.possession.seat == c and String(game.possession.mode) == "DROPSHIP":
		return "unsc"
	var cm = c.get("crew_v58")
	if cm != null and cm.has_method("_crew_of"):
		var cr = cm._crew_of(c)
		if cr != null and cr.get("team") != null:
			return String(cr.team)
	return ""


static func _seated_player(game, c) -> bool:
	return game != null and game.get("possession") != null and game.possession.seat == c and String(game.possession.mode) == "DROPSHIP"


## The zone a hit struck: the collision part's meta "dmgzone" (COLLISION_DMGZONE_<ZONE>_n of the simple hitbox sets) when the craft carries zone tags, else "".
static func zone_of(c, shape_idx: int) -> String:
	if control_no_zones or shape_idx < 0:
		return ""
	var owner_id: int = c.shape_find_owner(shape_idx) if c.has_method("shape_find_owner") else -1
	if owner_id < 0:
		return ""
	var n = c.shape_owner_get_owner(owner_id)
	for key in ["dmgzone_v66", "dmgzone"]:   # V66 CRAFTW1 tags each hitbox piece with dmgzone_v66 (assets/v66/craftw1/<id>-collision.json zones[i]); "" = hull
		if n != null and (n as Object).has_meta(key):
			return String((n as Object).get_meta(key)).to_lower()
	return ""


## The hit piece's centre in the craft's frame (INF when unknown): where on the hull a round landed.
static func piece_local(c, shape_idx: int) -> Vector3:
	if shape_idx < 0 or not c.has_method("shape_find_owner"):
		return Vector3.INF
	var owner_id: int = c.shape_find_owner(shape_idx)
	if owner_id < 0:
		return Vector3.INF
	var n = c.shape_owner_get_owner(owner_id)
	if not (n is CollisionShape3D):
		return Vector3.INF
	var cs := n as CollisionShape3D
	if cs.shape is ConvexPolygonShape3D and (cs.shape as ConvexPolygonShape3D).points.size() > 0:
		var sum := Vector3.ZERO
		for p in (cs.shape as ConvexPolygonShape3D).points:
			sum += p
		return cs.transform * (sum / float((cs.shape as ConvexPolygonShape3D).points.size()))
	return cs.position


## The tail was hit while the craft was still flying intact: half turn (Costa Q9 A).
static func tail_hit(c) -> bool:
	return on() and is_craft(c) and c.has_meta("cr66") and bool(st(c).get("tail_hit", false)) and String(st(c).state) == "ok"


# ---- damage ----------------------------------------------------------------------------------------------------------------------------------------------------

## One hit on a craft. raw = the weapon's damage; cls = "small" | "heavy" | "blast"; src = {team, id, label}; zone = "" or a dmgzone name.
## Returns the hit points taken. A craft that holds the shooter's own team takes nothing (VEHDMG's rule).
static var prof_us := 0   ## probe only: time inside damage() (the desert lane's frame-rate hunt)
static var prof_n := 0

static func damage(game, c, raw: float, cls: String, src: Dictionary, zone := "", at_local := Vector3.INF) -> float:
	var t0 := Time.get_ticks_usec()
	var r := float(preload("res://fps/combat/damage.gd").apply(game, c, raw, cls, src, {"pool": "craft", "zone": zone, "at_local": at_local}))   # Step 6f-4: the one damage call (its craft adapter is _damage below)
	prof_us += Time.get_ticks_usec() - t0
	prof_n += 1
	return r


static func _damage(game, c, raw: float, cls: String, src: Dictionary, zone := "", at_local := Vector3.INF) -> float:
	if load("res://fps/v68/survnet/survnet.gd").claim_air(game, c, raw, cls, src, zone, at_local):   # V68 SURVNET: a joiner's round on a listed craft is the host's to pay (a claim)
		return 0.0
	if not on() or not is_craft(c) or raw <= 0.0:
		return 0.0
	var s: Dictionary = st(c)
	if String(s.state) in ["down", "gone"]:
		return 0.0
	if game != null:
		c.set_meta("cr66_game", game)
	var ct := team_of(game, c)
	var steam := String(src.get("team", ""))
	if ct != "" and steam != "" and ct == steam:
		return 0.0
	var r: Dictionary = row(c)
	var take: float = raw * float(r.get(cls, 1.0))
	take *= AirbalV68.bump_x(aid(c), cls)   # V68 AIRBAL (airbal_v68): a "collision" hit takes collision_x of it (OFF, other classes or no row: x 1.0)
	zone = AirbalV68.panel_zone(c, zone, at_local)   # V68 AIRBAL (airbal_v68): an engine_*/fan_* panel on a craft with engine pools hits the nearest engine on that side ("eng66:<id>"; OFF: unchanged)
	take = load("res://fps/v66/enginedmg/engines.gd").on_hit(game, c, take, zone, at_local, src)   # V66 ENGDMG (enginedmg_v66): an engine or cockpit box takes the hit; returns the hull's share
	var prev: float = float(s.hp)
	s.hp = prev - take
	s.taken = float(s.taken) + take
	s.hits = int(s.hits) + 1
	s.last_src = src
	s.by_team[steam] = float(s.by_team.get(steam, 0.0)) + take
	if zone != "":
		s.zone_hits[zone] = int(s.zone_hits.get(zone, 0)) + 1
	var seated := _seated_player(game, c)
	if zone == "cockpit" and seated and steam != "unsc":
		var FoeFire = load("res://fps/v58/foefire_v58.gd")
		preload("res://fps/combat/damage.gd").player_hit(game, take * float(L.sub("zones", "cockpit_bleed", 0.25)), String(src.get("label", "Hit")) + " · cockpit", "seated", cls)   # Step 6f-2
	if zone == "tail":
		s.tail_hit = true
	if (zone.begins_with("engine") or zone.begins_with("fan")) and String(s.state) == "disabled":
		load("res://fps/v66/crash/hulldmg.gd").engine_out(c, "left" if zone.ends_with("_l") else ("right" if zone.ends_with("_r") else String(s.jam)), game)   # V66 CRASH: an engine shot on a craft already disabled
	load("res://fps/v66/crash/hulldmg.gd").on_hit(c, take, zone, at_local)   # V66 CRASH (hulldmg_v66): the area the hit landed in crumples
	var maxhp: float = float(s.max)
	if String(s.state) == "ok":
		if prev - take < -float(L.value("overkill_frac", 0.15)) * maxhp or (control_no_disable and float(s.hp) <= 0.0):
			s.hp = 0.0
			destroy(game, c, "overkill", src)
			return take
		var engine := zone.begins_with("engine") or zone.begins_with("fan")
		engine = engine and not AirbalV68.panel_spared(c)   # V68 AIRBAL (airbal_v68): no instant disable from an engine panel on a craft with engine pools (OFF or no pools: the V66 rule)
		if not control_no_disable and (float(s.hp) <= disable_line(c) or engine):
			s.hp = maxf(float(s.hp), 0.0)
			disable(game, c, zone, src)
			return take
	elif String(s.state) == "disabled" and float(s.hp) <= 0.0:
		s.hp = 0.0
		destroy(game, c, "shot_down", src)
		return take
	s.hp = maxf(float(s.hp), 0.0)
	if seated:
		game.possession.message = "%s · hull %d%%" % [String(src.get("label", "Hit")), ceili(100.0 * float(s.hp) / maxf(1.0, maxhp))]
	return take


## Disabled: the engines are out. Dead stick from here (deadstick.gd). The jam side comes from the engine zone hit, else a fixed pick from the craft and hit count.
static func disable(game, c, zone: String, src: Dictionary) -> void:
	var s: Dictionary = st(c)
	if String(s.state) != "ok":
		return
	s.state = "disabled"
	s.disabled_n = int(s.disabled_n) + 1
	s.t_disabled = 0.0
	s.fuse = 0.0
	var side := ""
	if zone.ends_with("_l"):
		side = "left"
	elif zone.ends_with("_r"):
		side = "right"
	else:
		side = "left" if (absi(hash(String(c.name) + ":" + str(int(s.hits)))) % 2) == 0 else "right"
	s.jam = side
	s.why = zone if zone != "" else "hull"
	if zone.begins_with("engine") or zone.begins_with("fan"):
		load("res://fps/v66/crash/hulldmg.gd").engine_out(c, side, game)   # V66 CRASH (hulldmg_v66): the shot-out engine detaches or crumples
	c.set("boost_active", false)
	c.set("crash_state", "")
	c.set("flight_message", "DISABLED · %s side jammed · no throttle · it will not climb · pull up in the last %d m to flare" % [side.to_upper(), int(L.class_row(aid(c)).get("flare_agl_m", 30.0))])
	if game != null and game.get("possession") != null and game.possession.seat == c:
		game.possession.message = "%s · DISABLED · bring it down" % String(src.get("label", "Hit"))
	if game != null:
		game.set_meta("cr66_disabled", int(game.get_meta("cr66_disabled", 0)) + 1)
	var M = load("res://fps/v66/crash/mgr.gd")
	M.get_for(game, c)


## Destroyed: in the air (overkill, shot down while disabled) or a fatal touchdown. Everyone aboard dies; the blast hurts what is near; big craft leave a burnt wreck.
static func destroy(game, c, why: String, src: Dictionary = {}) -> void:
	var s: Dictionary = st(c)
	if String(s.state) in ["down", "gone"]:
		return
	s.state = "down"
	s.destroyed_n = int(s.destroyed_n) + 1
	s.why = why
	if game != null:
		game.set_meta("cr66_destroyed", int(game.get_meta("cr66_destroyed", 0)) + 1)
	var M = load("res://fps/v66/crash/mgr.gd")
	var m = M.get_for(game, c)
	if m != null:
		m.on_destroyed(c, why, src)
	elif c.has_method("stop"):
		c.stop()


## A scenario reset (F5 recovery, the pad replacement): the craft comes back whole.
static func repair(c) -> void:
	if c != null and is_instance_valid(c) and c.has_meta("cr66"):
		c.remove_meta("cr66")
