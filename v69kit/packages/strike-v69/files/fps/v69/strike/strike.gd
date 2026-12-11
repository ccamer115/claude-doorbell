extends RefCounted
## V69 STRIKE (strike_v69, Costa 10 Dec 2026): player-called strikes with a designator on key 3 (card 11:50Z). A missile salvo from the start and an
## orbital lance gated by the Orbital Uplink. Data: data/v69/strike.json (every number a first guess). Fiction: a video game.
## This file = the switch, the data, the pure rules (hold, refusals, impact points, damage falloff) and the four hook doors the patcher adds:
##   fps/systems/demo.gd   attach(self) after the arms install; gun_cmd(self, cmd) just before rifle.tick (the designator, when raised, takes fire/aim)
##   fps/v58/req/cfg.gd    catalogue(): rows() (the Orbital Uplink row)
##   fps/v58/req/req.gd    request(): is_uplink(row) -> request_uplink(...)
## The live part is node.gd (one Node "StrikeV69" on the game): input, hold, HUD, the host's strike manager, delivery, the Uplink.
## OFF = every door returns at once: no node, no slot 3, no row, cmd untouched.
## Red controls (gauges only), env REACH_STRIKE_CONTROL: nohold (lock at once), nodrift (aim drift ignored), free (no credits spent),
## nocool (no cooldown), nogate (lance without the Uplink), noff (strikes spare the UNSC side and the player), immune (vehicles untouched),
## nonoise (no noise event), unitred (unit rules broken), leak (the switch off still makes the node).

const DATA := "res://data/v69/strike.json"

static var _data = null
static var _flag := -1
static var _ctl = null
static var override: Dictionary = {}   ## gauges only: values and "control"


static func data() -> Dictionary:
	if _data == null:
		var d = JSON.parse_string(FileAccess.get_file_as_string(DATA)) if FileAccess.file_exists(DATA) else null
		_data = d if d is Dictionary else {}
	return _data


static func values() -> Dictionary:
	return data().get("values", {}) as Dictionary


static func val(k: String, d = 0.0):
	if override.has(k):
		return override[k]
	return values().get(k, d)


static func on() -> bool:
	if override.has("strike_v69"):
		return bool(override["strike_v69"])
	if _flag < 0:
		var env := OS.get_environment("REACH_STRIKE_V69").strip_edges().to_lower()
		_flag = (1 if env == "on" else 0) if env in ["on", "off"] else (1 if bool((data().get("flags", {}) as Dictionary).get("strike_v69", false)) else 0)
	return _flag == 1


## OLDMODEL put-back: off whatever the file and env say; reset() reads them again.
static func force_off() -> void:
	_flag = 0


static func reset() -> void:
	_data = null
	_flag = -1
	_ctl = null


static func ctl(name: String) -> bool:
	if override.has("control"):
		return String(override["control"]) == name
	if _ctl == null:
		_ctl = OS.get_environment("REACH_STRIKE_CONTROL").strip_edges().to_lower()
	return String(_ctl) == name


static func order() -> Array:
	return val("order", ["missile", "lance"]) as Array


static func type_row(kind: String) -> Dictionary:
	return (val("types", {}) as Dictionary).get(kind, {}) as Dictionary


static func tnum(kind: String, k: String, d: float) -> float:
	if override.has(kind + "." + k):
		return float(override[kind + "." + k])
	return float(type_row(kind).get(k, d))


static func uplink_row() -> Dictionary:
	return val("uplink", {}) as Dictionary


# ---- pure rules (unit-gauged) ----------------------------------------------------------------------------------------------------------------------------

static func new_hold() -> Dictionary:
	return {"on": false, "t": 0.0, "anchor": Vector3.ZERO, "start_clock": 0.0}


## One frame of the hold. Returns "" (nothing), "start", "reset:released", "reset:sight", "reset:drift" or "lock".
## holding = left mouse down with the designator raised; aim_ok = the aim point exists and is in range; p = the aim point.
static func hold_step(h: Dictionary, dt: float, holding: bool, aim_ok: bool, p: Vector3, clock := 0.0) -> String:
	var hold_s := float(val("hold_s", 3.0))
	var drift := float(val("drift_m", 4.0))
	if ctl("unitred"):
		hold_s = 0.0
	if not holding:
		if bool(h.on):
			h.on = false
			h.t = 0.0
			return "reset:released"
		return ""
	if not aim_ok:
		if bool(h.on):
			h.on = false
			h.t = 0.0
			return "reset:sight"
		return ""
	if bool(h.on) and not ctl("nodrift") and (p.distance_to(h.anchor as Vector3) > drift):
		h.on = false
		h.t = 0.0
		return "reset:drift"
	var started := ""
	if not bool(h.on):
		h.on = true
		h.t = 0.0
		h.anchor = p
		h.start_clock = clock
		started = "start"
	h.t = float(h.t) + dt
	if ctl("nohold") or float(h.t) >= hold_s:
		h.on = false
		return "lock"
	return started


## Why a strike is refused now ("" = allowed). credits < 0 = no ledger (free).
static func refusal(kind: String, credits: int, cool_left: float, uplink_up: bool, dist_m: float) -> String:
	var r := type_row(kind)
	if r.is_empty():
		return "No such strike: " + kind
	if dist_m > float(val("range_m", 1500.0)):
		return "Out of range (%.0f m, max %.0f m)" % [dist_m, float(val("range_m", 1500.0))]
	if bool(r.get("needs_uplink", false)) and not uplink_up and not ctl("nogate"):
		return "%s offline: no Orbital Uplink" % String(r.get("label", kind))
	if cool_left > 0.0 and not ctl("nocool"):
		return "%s cooling down (%d s)" % [String(r.get("label", kind)), int(ceil(cool_left))]
	var cost := int(r.get("cost", 0))
	if credits >= 0 and credits < cost and not ctl("free"):
		return "Not enough credits (%d needed, you have %d)" % [cost, credits]
	return ""


## The impact points of one strike: count points over spread_m around `at` (golden-angle, no ring, no grid), on the ground later.
static func impact_points(kind: String, at: Vector3, seed_i: int) -> Array:
	var n := maxi(1, int(tnum(kind, "count", 1.0)))
	var spread := tnum(kind, "spread_m", 0.0) * 0.5
	var out: Array = []
	if n == 1 or spread <= 0.0:
		out.append(at)
		return out
	var a0 := float(seed_i % 97) * 0.61
	for i in n:
		var f := sqrt((float(i) + 0.5) / float(n))
		var a := a0 + float(i) * 2.399963
		var rr := spread * f * (0.85 + 0.3 * fposmod(sin(float(i * 37 + seed_i) * 12.9898) * 43758.5453, 1.0))
		out.append(at + Vector3(cos(a) * rr, 0.0, sin(a) * rr))
	return out


## Damage at distance d from one impact of this kind (before the per-class multipliers): kill_damage inside kill_m, then damage falling to 0 at radius_m.
static func damage_at(kind: String, d: float) -> float:
	var R := tnum(kind, "radius_m", 10.0)
	var K := tnum(kind, "kill_m", 0.0)
	if d > R:
		return 0.0
	if K > 0.0 and d <= K:
		return tnum(kind, "kill_damage", 0.0)
	var span := maxf(R - K, 0.01)
	return tnum(kind, "damage", 0.0) * (1.0 - (d - K) / span)


## Who must hear DANGER CLOSE: inside the damage radius (plus danger_pad_m).
static func danger(kind: String, centre: Vector3, p: Vector3) -> bool:
	var R := tnum(kind, "radius_m", 10.0) + tnum(kind, "spread_m", 0.0) * 0.5 + float(val("danger_pad_m", 0.0))
	return Vector2(p.x - centre.x, p.z - centre.z).length() <= R


static func ring_radius(kind: String) -> float:
	return tnum(kind, "radius_m", 10.0) + tnum(kind, "spread_m", 0.0) * 0.5


# ---- hook doors ------------------------------------------------------------------------------------------------------------------------------------------

## demo.gd, after the arms install. OFF = nothing made.
static func attach(game: Node) -> Node:
	if not on() and not ctl("leak"):
		return null
	var n = game.get_node_or_null("StrikeV69")
	if n == null:
		n = load("res://fps/v69/strike/node.gd").new()
		n.name = "StrikeV69"
		game.add_child(n)
		n.setup(game)
	return n


static func node_of(game: Node) -> Node:
	if game == null or not on():
		return null
	return game.get_node_or_null("StrikeV69")


## demo.gd, just before rifle.tick: while the designator is raised the gun never sees fire / aim / reload (the designator reads them). OFF: cmd as it came.
static func gun_cmd(game: Node, cmd: Dictionary) -> Dictionary:
	if not on():
		return cmd
	var n := node_of(game)
	if n == null:
		return cmd
	return n.take_cmd(cmd)


## cfg.gd catalogue(): the Orbital Uplink's requisition row. OFF: [].
static func rows() -> Array:
	if not on():
		return []
	var u := uplink_row()
	if u.is_empty():
		return []
	var pic := String(u.get("picture", ""))
	if not ResourceLoader.exists(pic):
		pic = String(u.get("picture_fallback", ""))
	return [{"id": "orbital_uplink", "group": String(u.get("group", "unsc_ground")), "name": String(u.get("name", "Orbital Uplink")), "picture": pic,
		"price": int(u.get("price", 1500)), "pad_class": "", "spawn": {"factory": "res://fps/v69/strike/uplink_factory.gd", "kind": "strike_uplink"}}]


static func is_uplink(row: Dictionary) -> bool:
	return on() and String((row.get("spawn", {}) as Dictionary).get("kind", "")) == "strike_uplink"


## req.gd request(): the Uplink row never needs a pad; the node places the dish on its fixed spot.
static func request_uplink(req: Node, seat: String, row: Dictionary) -> Dictionary:
	var n := node_of(req.game)
	if n == null:
		return req._no(seat, String(row.id), "Strikes are off")
	return n.buy_uplink(req, seat, row)
