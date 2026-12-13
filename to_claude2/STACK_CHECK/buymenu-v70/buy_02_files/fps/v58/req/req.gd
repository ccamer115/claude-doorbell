## V58 lane REQ1 (S-2026-11-06-V58, wave 16; addendum E, R-V58-E-1..9, Stage 1): the vehicle requisition terminal in the Spirit of Fire hangar. Everything here is fiction (a video game).
## One Node, a child of the hangar (fps/systems/demo.gd, name "ReqV58"), made when req_terminal_v58 is on (fps/v58/req/cfg.gd). It holds:
##   * THE SPAWN DOOR  request(seat, item_id) -> {ok, reason, vehicle, pad}: the one function every requisition goes through, for any body seat by name ("local" = this process's
##     player body, "npc:<soldier id>" = an NPC soldier). It finds the nearest free pad of the item's class (a real overlap test against bodies, wrecks, soldiers, craft and the
##     player, plus every vehicle's footprint), spawns through the row's factory and seats the asker through the seat door that seat already uses (the player: possession.enter, the
##     call E makes; an NPC: the crew manager's _board, the call a Marine crew makes on arrival). No second seat path, no direct seat write. Refusals carry a readable reason.
##   * THE MENU'S STATE MACHINE  closed -> browsing -> confirming -> spawning -> closed (and the named moves back: no, esc, refused, died, seated, paused, key, close). One writer
##     (_go); every move is named in MOVES; a move that is not there is refused and logged. The world keeps running while it is open.
##   * the terminals (Astra's unsc_terminal, a candidate) and the pads (floor marks), snapshot() / restore() of what was requisitioned.
## Views (Rule 10): the body (the Spirit hangar) only; nothing under sim/ reads it.
extends Node
const SoldierHits := preload("res://fps/soldier_draw/soldier_hits.gd")   # rebuild 6a: queries on the hit layer (32) test soldier boxes here

const Cfg := preload("res://fps/v58/req/cfg.gd")
const OneLoader := preload("res://fps/v59/onebuilder/loader.gd")   # V59 ONEBUILDER (A5): the pads and terminals of the Spirit hangar come from its scene document
const PointsV58 := preload("res://fps/points/points.gd")
const CrewV58 := preload("res://fps/v58/crew_v58.gd")
const VehDmg := preload("res://fps/v58/vehdmg_v58.gd")
const SeatDoor := preload("res://fps/v59/seatdoor/door.gd")   # V59 SEATDOOR (seatdoor_v59)
const AstraProps := preload("res://fps/v58/astra_props_v58.gd")
const ReqPanel := preload("res://fps/v58/req/panel.gd")
const FB := preload("res://fps/v59/feelb2/feelb2.gd")   # V59 FEELB2 (termmarines_v59, getin_v59, reqclose_v59, spawnface_v59, lrv_v59)
const PointerV59 := preload("res://fps/v59/escmenu/pointer.gd")   # V59 fold (boss 2): the one "UI owns the pointer" call (its preload; my 11:49 edit lacked it)

const STATES := ["closed", "browsing", "confirming", "spawning"]
## from -> {to: [the named reasons that may move it]}
const MOVES := {
	"closed": {"browsing": ["console", "key"]},
	"browsing": {"confirming": ["card"], "closed": ["esc", "key", "close", "died", "seated", "paused", "switch", "enemies", "getin"]},   # V59 FEELB2: + enemies (reqclose_v59), getin (getin_v59)
	"confirming": {"browsing": ["no", "esc"], "spawning": ["yes"], "closed": ["key", "died", "seated", "paused", "switch", "enemies"]},   # V59 FEELB2: + enemies
	"spawning": {"closed": ["spawned"], "browsing": ["refused"]},
}

## Gauge controls only (never set in the game).
static var control_no_guard := false      ## REQONE: Yes acts whatever the state (every click queues a spawn)
static var control_no_overlap := false    ## REQPAD: the pad test is skipped (the first pad of the class is taken, blocked or not)
static var control_npc_refused := false   ## REQNPC: the door refuses every NPC seat
static var control_rogue := false         ## REQSTATE: opening writes the state straight to "confirming" (an unnamed move, past the one writer)
static var control_no_died_exit := false  ## REQWAVE: the "died" exit is not taken (the menu stays open over a dead body)
static var control_hide_picture := ""     ## REQPICS: this row's picture is treated as missing
static var control_no_grey := false       ## REQHANGAR: a card of a class this hangar has no pad for is not greyed (it can be confirmed)

var game: Node3D
var hangar: Dictionary = {}                ## this scene's row of values.hangars
var state := "closed"
var moves_log: Array = []                 ## [[msec, from, to, why]] every move made
var refused_moves: Array = []             ## [[msec, from, to, why]] every move asked for that MOVES does not name
var selected := ""                        ## the item the confirm box is about
var pending: Array = []                   ## [[seat, item]] Yes pressed: spawned on the next physics frame
var spawned: Array = []                   ## every requisitioned vehicle still in the world (wrecks included)
var requests: Array = []                  ## [{seat, item, ok, reason, pad, ms}] every request the door answered
var last_reason := ""
var panel: Control = null
var consoles: Array = []                  ## [{id, node, pos}]
var pad_nodes: Array = []
var _prev_mouse := Input.MOUSE_MODE_CAPTURED
var mouse_wanted := -1                    ## the pointer mode this node last asked for (a headless window ignores Input.mouse_mode; the gauges read this too)
var _deaths_at_open := 0
var _hostile_known: Array = []             ## V59 FEELB2 (reqclose_v59): the ids of the hostile soldiers alive when the menu opened (a new one = a wave landed)
var closed_for_enemies := 0                ## V59 FEELB2: how many times the menu closed because enemies arrived (the gauge reads it)
var _threaded: Array = []                 ## paths requested from the background loader
var _warm: Dictionary = {}                ## V58 LEAD (D-V58-LEAD-W15-28): path -> the resource, loaded plainly when the hangar is built (see warm())
var _bg_v59: Node = null                  ## V59 L2 (instantdrop_v59): the lane's background loader (fps/v59/instantdrop/bgload.gd), made by warm()
var stats := {"opened": 0, "spawned": 0, "refused": 0, "spawn_ms_max": 0.0}


static func on() -> bool:
	return true


## R-V58-E-14: the terminal is made in any scene that has an enabled hangar row (values.hangars), with that row's terminals and pads.
static func on_in(host: Node) -> bool:
	return not Cfg.hangar_for(host).is_empty()


static func of(g) -> Node:
	if g == null or not is_instance_valid(g):
		return null
	return g.get_node_or_null("ReqV58")


func setup(g: Node3D) -> void:
	game = g
	name = "ReqV58"
	process_mode = Node.PROCESS_MODE_ALWAYS
	hangar = Cfg.hangar_for(g)
	if OneLoader.on() and String(hangar.get("id", "")) == "spirit_hangar" and not OneLoader.layout_rows("spirit_hangar", "pads", "req_pad").is_empty():   # V59 ONEBUILDER (A5): the Spirit hangar's pads and terminals are rows of the scene document (the one read)
		hangar = hangar.duplicate(true)
		hangar["pads"] = OneLoader.layout_rows("spirit_hangar", "pads", "req_pad")
		hangar["consoles"] = OneLoader.layout_rows("spirit_hangar", "pads", "req_console")
	if FB.spawnface_on():   # V59 FEELB2 (spawnface_v59, R-P58-Q2-2): each pad's vehicle faces square to the nearest wall, the way closest to the exit, computed from the scene document's walls and mouths
		hangar = FB.face_pads(hangar)
	hangar = load("res://fps/v67/survpad/survpad.gd").hangar(hangar)   # V67S4e SURVPAD (survpad_v67, survival only): the Anvil pads on the floor, no terminal (R opens the menu); off: unchanged
	Cfg.current = hangar
	_build_consoles()
	_build_pads()
	warm()
	if game.ui != null:
		panel = ReqPanel.new()
		panel.req = self
		panel.visible = false
		game.ui.add_child(panel)


# ---- the catalogue ----------------------------------------------------------------------------------------------------------------------------------------

static func factory_of(row: Dictionary) -> GDScript:
	if FB.lrv_on() and String(row.get("id", "")) == "warthog":   # V59 FEELB2 (lrv_v59, R-P58-Q3): the standing Warthog is Astra's M12 LRV, a marked candidate
		var lrv: GDScript = load("res://fps/v59/feelb2/factory_lrv.gd")
		if lrv.available({}):
			return lrv
	var f := String((row.get("spawn", {}) as Dictionary).get("factory", ""))
	if f == "" or not ResourceLoader.exists(f):
		return null
	return load(f) as GDScript


## The rows on the menu: a factory that can make it now (the vehicle's own switch on) and its picture file present. A row without its picture is NOT listed (no stand-in, ever).
static func listed() -> Array:
	var out: Array = []
	for r in Cfg.catalogue():
		var row: Dictionary = r
		var f := factory_of(row)
		if f == null or (f.has_method("available") and not f.available(row.get("spawn", {}))):   # V58 LEAD (D-V58-LEAD-W15-28): `available` is optional in the factory contract, as `size` and `resources` are; a row from a factory without it (REQVAR) is gated by its own flag
			continue
		if not ResourceLoader.exists(String(row.get("picture", ""))) or String(row.get("id", "")) == control_hide_picture:
			continue
		out.append(row)
	return out


static func listed_row(id: String) -> Dictionary:
	for r in listed():
		if String(r.id) == id:
			return r
	return {}


## Pictures and models into the background loader now, so the first open and the first spawn read them from memory.
func warm() -> void:
	for r in Cfg.catalogue():
		var row: Dictionary = r
		var paths: Array = [String(row.get("picture", ""))]
		var f := factory_of(row)
		if f != null and f.has_method("resources"):
			paths.append_array(f.resources(row.get("spawn", {})))
		for p in paths:
			# V58 LEAD (D-V58-LEAD-W15-28): a plain load here, at the hangar's build, not a background request. On the merged tree the background requests
			# crashed Godot (exit 0xC0000005) in 8 of 24 crew runs once REQVAR's rows were in the catalogue; with a plain load, 0 of 24. The build is a
			# loading moment already and is outside REQLAG's window, so the first open and the first spawn still read from memory.
			# V59 L2 (instantdrop_v59): the cause of that crash is known (a headless run's renderer breaks when two threads make render resources at once) and the lane's
			# loader keeps the rule that avoids it: a headless run loads plainly at once (the line below, in effect); with a window one request is in flight at a time,
			# every one tracked, fetched, and none left in flight when this node leaves the tree. So the hangar's build no longer waits for these files (0.5 to 0.9 s).
			if p != "" and load("res://fps/v59/instantdrop/loader.gd").on():
				if _bg_v59 == null:
					_bg_v59 = load("res://fps/v59/instantdrop/bgload.gd").new()
					_bg_v59.name = "BgLoadV59"
					add_child(_bg_v59)
				_bg_v59.ask(p)
				continue
			if p != "" and ResourceLoader.exists(p) and not _warm.has(p):
				_warm[p] = load(p)


## A picture texture: from the background loader if it was asked for, else a plain load.
func picture(path: String) -> Texture2D:
	if _warm.has(path):   # V58 LEAD (D-V58-LEAD-W15-28)
		return _warm[path] as Texture2D
	if _bg_v59 != null and _bg_v59.knows(path):   # V59 L2: from the lane's loader (it waits for a load still in flight)
		return _bg_v59.take(path) as Texture2D
	if _threaded.has(path):
		_threaded.erase(path)
		return ResourceLoader.load_threaded_get(path) as Texture2D
	return load(path) as Texture2D if ResourceLoader.exists(path) else null


# ---- the state machine (one writer) --------------------------------------------------------------------------------------------------------------------

func _go(to: String, why: String) -> bool:
	var allowed: Array = (MOVES.get(state, {}) as Dictionary).get(to, [])
	if not allowed.has(why):
		refused_moves.append([Time.get_ticks_msec(), state, to, why])
		return false
	moves_log.append([Time.get_ticks_msec(), state, to, why])
	state = to
	_apply()
	return true


## What each state shows and holds.
func _apply() -> void:
	match state:
		"closed":
			if panel != null:
				panel.hide_all()
			_recapture()
		"browsing":
			if panel != null:
				panel.show_menu(last_reason)
		"confirming":
			if panel != null:
				panel.show_confirm(selected)
		"spawning":
			if panel != null:
				panel.show_spawning(selected)


func is_open() -> bool:
	return state != "closed"


func _release_pointer() -> void:
	_prev_mouse = Input.mouse_mode
	mouse_wanted = Input.MOUSE_MODE_VISIBLE
	if PointerV59.L.on():   # V59 fold (boss 2, ESCMENU x FEELB2): the one "UI owns the pointer" call
		PointerV59.ui_open("req")
	else:
		PointerV59.set_mode(Input.MOUSE_MODE_VISIBLE, "req")


func _recapture() -> void:
	if game == null:
		return
	mouse_wanted = Input.MOUSE_MODE_VISIBLE if (game.paused or game.qa_mode) else Input.MOUSE_MODE_CAPTURED
	if PointerV59.L.on() and PointerV59.owners.has("req"):   # V59 fold (boss 2): the last menu out puts the pointer where the scene wants it
		PointerV59.ui_close("req")
	else:
		PointerV59.set_mode(mouse_wanted, "req")


## Why the menu cannot open for the local body now ("" = it can).
func open_refusal() -> String:
	if game == null or game.paused:
		return "paused"
	if game.possession.mode != "ON_FOOT":
		return "You are already seated · get out first (E)"
	if (load("res://fps/merge021/soldiers_net.gd") as GDScript).seat_on():
		return "Requisition runs on the host · not from a seat window yet"
	if FB.reqclose_on() and FB.near(game) != "":   # V59 FEELB2 (reqclose_v59): with a hostile in range the menu would close at once: say so instead
		return "enemies in the hangar"
	return ""


## Open from the terminal (E) or the shortcut key.
func open_from(src: String) -> bool:
	if state != "closed":
		return false
	var why := open_refusal()
	if why != "":
		if why != "paused":
			game.possession.message = "Requisition: " + why
		return false
	if control_rogue:
		state = "confirming"      # the planted defect: a write past the one writer (REQSTATE must see it)
		return true
	last_reason = ""
	_deaths_at_open = int(game.vitals.deaths) if game.vitals != null else 0
	_hostile_known = FB.hostile_ids(game) if FB.reqclose_on() else []   # V59 FEELB2 (reqclose_v59)
	_release_pointer()
	game.cancel_inputs()
	stats.opened = int(stats.opened) + 1
	return _go("browsing", src)


## Greyed: this hangar has no pad of the card's class (R-V58-E-14). "" = it can be picked.
func card_refusal(id: String) -> String:
	var row := listed_row(id)
	if row.is_empty():
		return "not on the menu"
	if FB.is_marines(row):   # V59 FEELB2 (termmarines_v59): infantry needs no pad
		return ""
	if not Cfg.class_here(String(row.get("pad_class", ""))) and not control_no_grey:
		return String(Cfg.val("no_pad_text", "No pad big enough here"))
	return ""


func pick(id: String) -> void:
	if listed_row(id).is_empty():
		return
	if card_refusal(id) != "":
		last_reason = card_refusal(id)
		if panel != null and state == "browsing":
			panel.show_menu(last_reason)
		return
	if state == "browsing":
		selected = id
		_go("confirming", "card")


func answer_no() -> void:
	_go("browsing", "no")


func answer_yes() -> void:
	if control_no_guard:
		pending.append([PointsV58.local_seat, selected])
		return
	if state == "confirming" and _go("spawning", "yes"):
		pending.append([PointsV58.local_seat, selected])


func close_button() -> void:
	_go("closed", "close")


## Esc (R-T20-5): the innermost thing first. True when it was taken.
func esc() -> bool:
	match state:
		"confirming":
			return _go("browsing", "esc")
		"browsing":
			return _go("closed", "esc")
		"spawning":
			return true
	return false


## demo.gd apply_input asks this first. True = the event is the terminal's (the game does nothing else with it).
func takes(event: InputEvent) -> bool:
	var k := event as InputEventKey
	if state == "closed":
		if k != null and k.pressed and not k.echo and InputMap.has_action("requisition") and event.is_action_pressed("requisition"):
			open_from("key")
			return true
		return false
	if k != null:
		if k.pressed and not k.echo and k.keycode == KEY_ESCAPE or (k.pressed and not k.echo and k.physical_keycode == KEY_ESCAPE):
			esc()
			game.get_viewport().set_input_as_handled()
			return true
		if k.pressed and not k.echo and InputMap.has_action("requisition") and event.is_action_pressed("requisition"):
			if state in ["browsing", "confirming"]:
				_go("closed", "key")
			return true
		if event.is_action_pressed("pause"):
			return false      # P still pauses the one clock (the menu then closes: "paused")
		return true           # every other key is held while the menu is open
	if event is InputEventMouseMotion:
		return true           # no look while the pointer is out (the GUI still sees the motion)
	return false              # mouse buttons go on to the panel's buttons (demo.gd suppresses the shot)


# ---- the per-frame exits ----------------------------------------------------------------------------------------------------------------------------

func _process(_dt: float) -> void:
	if game == null or state == "closed":
		return
	if game.vitals != null and int(game.vitals.deaths) != _deaths_at_open and not control_no_died_exit:
		_go("closed", "died")
	elif FB.reqclose_on() and state != "spawning" and not FB.control_skip_close and _close_for_enemies():   # V59 FEELB2 (reqclose_v59)
		pass
	elif game.possession.mode != "ON_FOOT" and state != "spawning":
		_go("closed", "seated")
	elif game.paused and state != "spawning":
		_go("closed", "paused")


## V59 FEELB2 (reqclose_v59): enemies arrived (a hostile that was not there when the menu opened, or one within enemy_range_m): the menu closes by the one writer and _apply() hands the pointer
## back through today's _recapture() (V59 FEELB2 POINTER: no new pointer call). The Esc menu is not touched: it never closes on its own.
func _close_for_enemies() -> bool:
	var why := FB.arrival(game, _hostile_known)
	if why == "":
		return false
	game.possession.message = "Requisition closed: " + why
	if _go("closed", "enemies"):
		closed_for_enemies += 1
		return true
	return false


## V59 FEELB2 (getin_v59): the GET IN button of the menu: the squad boards this vehicle through the seat door, and the menu closes.
func get_in_v59(v: Node) -> void:
	if state != "browsing" or not FB.getin_on():
		return
	var r: Dictionary = FB.get_in(self, v)
	if bool(r.ok):
		game.possession.message = "%d Marines are getting in" % int(r.boarded)
		_go("closed", "getin")
	else:
		last_reason = String(r.why)
		if panel != null:
			panel.show_menu(last_reason)


func _physics_process(_dt: float) -> void:
	if pending.is_empty() or game == null:
		return
	var todo := pending.duplicate()
	pending.clear()
	for p in todo:
		var r := request(String(p[0]), String(p[1]))
		if bool(r.get("net_wait", false)):   # LANVEH: asked the host; the menu stays on "spawning" until net_answer
			continue
		if String(p[0]) == PointsV58.local_seat and state == "spawning":   # the menu answers its own seat's Yes only
			if bool(r.ok):
				_go("closed", "spawned")
			else:
				last_reason = String(r.reason)
				_go("browsing", "refused")


## LANVEH (Step 5.3): the host's answer to this joiner's buy ("" = delivered: the copy arrives through survnet and its player boards it there)
func net_answer(p: Dictionary, why: String) -> void:
	if why == "":
		stats.spawned = int(stats.spawned) + 1
		requests.append({"seat": String(p.seat), "item": String(p.item), "ok": true, "reason": "made by the host", "pad": "", "ms": Time.get_ticks_msec()})
		if state == "spawning":
			_go("closed", "spawned")
	else:
		stats.refused = int(stats.refused) + 1
		requests.append({"seat": String(p.seat), "item": String(p.item), "ok": false, "reason": why, "pad": "", "ms": Time.get_ticks_msec()})
		last_reason = why
		if game != null:
			game.possession.message = "Requisition: " + why
		if state == "spawning":
			_go("browsing", "refused")


# ---- THE SPAWN DOOR ----------------------------------------------------------------------------------------------------------------------------------

func _no(seat: String, item: String, why: String) -> Dictionary:
	stats.refused = int(stats.refused) + 1
	requests.append({"seat": seat, "item": item, "ok": false, "reason": why, "pad": "", "ms": Time.get_ticks_msec()})
	if seat == PointsV58.local_seat and game != null:
		game.possession.message = "Requisition: " + why
	return {"ok": false, "reason": why, "vehicle": null, "pad": ""}


## Who is asking: {kind, node, pos, seated, team} or {} when there is no such seat.
func _asker(seat: String) -> Dictionary:
	if seat.begins_with("net:"):   # LANVEH (Step 5.3): a joiner's buy, run on the host for that joiner's body
		return load("res://fps/v69/lanveh/lanveh.gd").asker(game, seat)
	if seat == PointsV58.local_seat:
		return {"kind": "player", "node": game.player, "pos": game.player.global_position, "seated": game.possession.mode != "ON_FOOT", "team": "unsc"}
	if seat.begins_with("npc:") and game.soldiers != null:
		var s = game.soldiers.by_id.get(int(seat.trim_prefix("npc:")))
		if s == null or not is_instance_valid(s) or not s.alive:
			return {}
		return {"kind": "npc", "node": s, "pos": (s as Node3D).global_position, "seated": CrewV58.riding(s) or s.has_meta("crew_job_v58"), "team": String(s.team)}
	return {}


func request(seat: String, item_id: String) -> Dictionary:
	var t0 := Time.get_ticks_usec()
	var row := listed_row(item_id)
	if row.is_empty():
		return _no(seat, item_id, "Not on the menu: " + item_id)
	if seat.begins_with("net:") and (FB.is_marines(row) or load("res://fps/v69/strike/strike.gd").is_uplink(row)):
		return _no(seat, item_id, "not a pad vehicle")
	if FB.is_marines(row):   # V59 FEELB2 (termmarines_v59): a Marine fire team joins the player's squad (no pad, no vehicle)
		return FB.request_marines(self, seat, row)
	if load("res://fps/v69/strike/strike.gd").is_uplink(row):   # V69 STRIKE (strike_v69): the Orbital Uplink needs no pad (a fixed spot); off: never true
		return load("res://fps/v69/strike/strike.gd").request_uplink(self, seat, row)
	if load("res://fps/v70/buy/walkin.gd").is_walkin(row):   # BUYMENU V70: the grey Bastion is a walk-in structure (no seat, no driver's door): its own door; never true for other rows
		return load("res://fps/v70/buy/walkin.gd").request_walkin(self, seat, row)
	if control_npc_refused and seat.begins_with("npc:"):
		return _no(seat, item_id, "NPC seats may not requisition")
	var a := _asker(seat)
	if a.is_empty():
		return _no(seat, item_id, "No such seat: " + seat)
	if bool(a.seated):
		return _no(seat, item_id, "You are already seated")
	var price := int(row.get("price", 0))
	if not Cfg.unlimited() and a.kind != "net" and PointsV58.ledger.points(seat) < price:   # LANVEH: a joiner's machine reserves local points before sending
		return _no(seat, item_id, "Not enough points (%s costs %d, you have %d)" % [String(row.name), price, PointsV58.ledger.points(seat)])
	var net_mode = load("res://fps/v67/net/loader.gd")
	if net_mode.on() and (not load("res://fps/v68/survnet/survnet.gd").live() or load("res://fps/v67/net/boot.gd").world == null):
		return _no(seat, item_id, "LAN vehicle sync unavailable")
	var lan_buy: Dictionary = load("res://fps/v69/lanveh/lanveh.gd").joiner_buy(self, seat, item_id, price)   # LANVEH (Step 5.3): on a joiner the host makes it (answer: net_answer)
	if not lan_buy.is_empty():
		return lan_buy
	var f := factory_of(row)
	var need: Vector3 = f.size(row.spawn) if f.has_method("size") else Vector3.ZERO
	if not Cfg.class_here(String(row.pad_class)):
		return _no(seat, item_id, String(Cfg.val("no_pad_text", "No pad big enough here")))
	var found := find_pad(String(row.pad_class), need, a.pos, a.node)
	if found.pad.is_empty():
		return _no(seat, item_id, "No free pad: " + String(found.blocker))
	var pad: Dictionary = found.pad
	var v: PhysicsBody3D = f.make(game, row.spawn, pad_pose(pad))
	if v == null:
		var s4g = load("res://fps/v67/s4g/s4g.gd")   # V67S4g (s4gpads_v67): the factory's own reason; off: as before
		var why_s4g := String(s4g.why) if s4g.pads_on() and String(s4g.why) != "" else ""
		s4g.why = ""
		return _no(seat, item_id, why_s4g if why_s4g != "" else "%s could not be made" % String(row.name))
	load("res://fps/v67/s4g/s4g.gd").place(v, pad_pose(pad))   # V67S4g (s4gpads_v67): a vehicle_v58 body stands on the desert floor (its setup put it on the hangar floor, y 0: under the sand); off: nothing
	load("res://fps/v67/survpad/survpad.gd").after_spawn(v)   # V67S4e SURVPAD: the sink red only
	if not Cfg.unlimited() and a.kind != "net":
		PointsV58.ledger.spend(seat, "requisition " + item_id, price)
	v.set_meta("req_v58", {"item": item_id, "pad": String(pad.id), "seat": seat})
	spawned.append(v)
	load("res://fps/v69/lanveh/lanveh.gd").after_spawn(game, v, item_id, seat)   # LANVEH (Step 5.3): host: a fixed name, then out to every joiner (nothing off LAN)
	var seated := false
	if a.kind == "player":
		# teleported to the driver's door, then the seat door E uses: the vehicle's own "nearest seat" rule then names the driver's seat (G4: "teleported into the driver seat")
		var door := driver_door(v)
		game.player.global_position = door
		game.player.reset_physics_interpolation()
		seated = game.possession.enter(v, false)
		if not seated:
			load("res://fps/v67/s4g/s4g.gd").retry_seat(self, v)   # V67S4g (s4gpads_v67): a craft still settling on its gear ("stop / land first") is boarded again a moment later; off: nothing
	elif a.kind == "net":
		seated = true   # LANVEH: the buyer's own machine seats its player (its seat claim comes through vehnet)
	else:
		seated = _seat_npc(a.node, v)
	stats.spawned = int(stats.spawned) + 1
	var ms := float(Time.get_ticks_usec() - t0) / 1000.0
	stats.spawn_ms_max = maxf(float(stats.spawn_ms_max), ms)
	var why := "" if seated else ("Spawned on %s, but the seat was refused: %s" % [String(pad.id), String(game.possession.message)])
	if not seated and a.kind == "player" and load("res://fps/v67/s4g/s4g.gd").pads_on():   # V67S4g: the retry boards it
		why = "Delivered to pad %s · you board it as it settles" % String(pad.id)
	requests.append({"seat": seat, "item": item_id, "ok": seated, "reason": why, "pad": String(pad.id), "ms": Time.get_ticks_msec(), "spawn_ms": ms})
	return {"ok": seated, "reason": why, "vehicle": v, "pad": String(pad.id)}


## The world point of the vehicle's driver's boarding door (the Warthog's from ANIMVEH's seat table, Astra's vehicles from their own SEAT nodes).
static func driver_door(v: Node) -> Vector3:
	var h = v.get("hog")
	if h != null and h.has_method("anchor_world"):
		return h.anchor_world("driver")
	var seats = v.get("seats")
	if seats is Array:
		for st in seats:
			if String(st.role) == "driver" and not (st.boards as Array).is_empty():
				return (v as Node3D).to_global(st.boards[0])
	return (v as Node3D).to_global(v.board_anchor)


## An NPC is seated the way a Marine crew is (the crew manager's own door: a crew record, the job, _board).
func _seat_npc(s: Node, v: Node) -> bool:
	var m = CrewV58.of(game.soldiers)
	if m == null:
		return false
	var vid := String(v.get("actor_id")) if v.get("actor_id") != null else "rover"
	var c: Dictionary = m._new_crew(v, vid, String(s.team), ["driver"])
	m.active = true
	m._assign(c, s, "driver")
	var si: Dictionary = m.seat_info(v, "driver")
	if si.is_empty():
		return false
	m._board(c, s, "driver", si)
	return CrewV58.riding(s)


# ---- pads ----------------------------------------------------------------------------------------------------------------------------------------------

static func pad_pose(pad: Dictionary) -> Transform3D:
	var p: Array = pad.pos
	return Transform3D(Basis(Vector3.UP, deg_to_rad(float(pad.get("yaw_deg", 0.0)))), Vector3(float(p[0]), load("res://fps/v67/survpad/survpad.gd").pad_y(pad), float(p[1])))   # V67S4e SURVPAD: y = the floor under the pad (off: 0.0)


## The nearest free pad of `cls` to `from`: {pad, blocker}. blocker = what stands on the nearest pad when none is free.
func find_pad(cls: String, need: Vector3, from: Vector3, asker: Node) -> Dictionary:
	var pads: Array = []
	for p in Cfg.pads():
		if String(p.get("class", "")) == cls:
			pads.append(p)
	if pads.is_empty():
		return {"pad": {}, "blocker": "this hangar has no %s pad" % cls}
	pads.sort_custom(func(a, b): return from.distance_to(_pad_xyz(a)) < from.distance_to(_pad_xyz(b)))
	var first_blocker := ""
	var taken := 0
	for p in pads:
		if control_no_overlap:
			return {"pad": p, "blocker": ""}
		var b := blocker(p, need, asker)
		if b == "":
			return {"pad": p, "blocker": ""}
		taken += 1
		if first_blocker == "":
			first_blocker = "%s on pad %s" % [b, String(p.id)]
	return {"pad": {}, "blocker": first_blocker + ("" if taken <= 1 else " (all %d %s pads are taken)" % [taken, cls])}


static func _pad_xyz(p: Dictionary) -> Vector3:
	return Vector3(float(p.pos[0]), 0.0, float(p.pos[1]))


## What is on the pad ("" = free): a physics overlap of the vehicle's box (the pad's own size when bigger) lifted off the floor, against everything solid, and a footprint test
## against every vehicle in the hangar (a vehicle made this frame is not in the physics broadphase yet).
func blocker(pad: Dictionary, need: Vector3, asker: Node) -> String:
	var sz: Array = pad.size
	var margin := float(Cfg.val("pad_clear_margin_m", 0.4))
	var along := maxf(float(sz[0]), need.z + margin * 2.0)
	var across := maxf(float(sz[1]), need.x + margin * 2.0)
	var h := maxf(need.y, 2.0)
	var pose := pad_pose(pad)
	# footprint test: every vehicle's centre against the pad rectangle grown by its own half size
	var inv := pose.affine_inverse()
	for v in _all_vehicles():
		var lp: Vector3 = inv * (v as Node3D).global_position
		var r := _half_size(v)
		if absf(lp.x) < across * 0.5 + r and absf(lp.z) < along * 0.5 + r:
			return _name_of(v)
	var space := game.get_world_3d().direct_space_state
	var box := BoxShape3D.new()
	box.size = Vector3(across, h, along)
	var q := PhysicsShapeQueryParameters3D.new()
	q.shape = box
	q.transform = pose.translated(Vector3.UP * (h * 0.5 + float(Cfg.val("spawn_clear_lift_m", 0.15))))
	q.collision_mask = 1 | 2 | 4 | 16 | 32
	q.margin = 0.0
	if asker != null and asker is CollisionObject3D and asker != game.player:
		q.exclude = [(asker as CollisionObject3D).get_rid()]
	for hit in SoldierHits.shape(space, q, 8):
		var col = hit.get("collider")
		if col == null:
			continue
		return _name_of(col)
	return ""


func _all_vehicles() -> Array:
	var out: Array = []
	for v in game.vehicles:
		if v != null and is_instance_valid(v):
			out.append(v)
	return out


static func _half_size(v) -> float:
	var row = v.get("row")
	if row is Dictionary and (row as Dictionary).has("width"):
		return 0.5 * minf(float(row.width), float(row.length))
	var t = v.get("tuning")
	if t is Dictionary and (t as Dictionary).has("width"):
		return 0.5 * minf(float(t.width), float(t.get("length", t.width)))
	return 1.75


## A name a person can read for whatever stands on a pad.
func _name_of(o) -> String:
	if o == game.player:
		return "you"
	var n: Node = o as Node
	while n != null and n != game:
		if n.has_meta("m02_soldier"):
			var s = n.get_meta("m02_soldier")
			return ("a " + String(s.get("role")).split("_")[-1].capitalize()) if s is Object and s.get("role") != null else "a soldier"
		if n.get("display_name") != null and (n is VehicleBody3D or n is CharacterBody3D or n is RigidBody3D):
			return "the %s%s" % [String(n.display_name).replace(" / pilot", "").replace(" / driver", ""), " wreck" if VehDmg.wrecked(n) else ""]
		if n.get_script() != null and n.get("team") != null and n.get("role") != null:
			return "a " + String(n.role).split("_")[-1].capitalize()
		n = n.get_parent()
	return "a %s" % String((o as Node).name) if o is Node else "something"


# ---- the terminals and the pad marks ------------------------------------------------------------------------------------------------------------------

func _build_consoles() -> void:
	for c in Cfg.consoles():
		var p: Array = c.pos
		var pos := Vector3(float(p[0]), 0.0, float(p[1]))
		pos.y = load("res://fps/v67/s4g/s4g.gd").console_y(pos)   # V67S4g (s4gpads_v67): on the desert floor; off: 0.0
		var ri68 = load("res://fps/v68/reqinside/reqinside.gd").floor_y(game, c)   # V68 REQINSIDE (reqinside_v68): an inside terminal stands on the building floor; off: null
		if ri68 != null:
			pos.y = float(ri68)
		var holder := Node3D.new()
		holder.name = "ReqTerminal_" + String(c.id)
		holder.position = pos
		holder.rotation.y = deg_to_rad(float(c.get("yaw_deg", 0.0)))
		add_child(holder)
		var art := String(c.get("art", hangar.get("terminal_art", "unsc_terminal")))
		var vis: Node3D = AstraProps.visual(art)
		if vis != null:
			holder.add_child(vis)
		var body: StaticBody3D = AstraProps.make_body(art)
		holder.add_child(body)
		var label := Label3D.new()
		label.text = "REQUISITION\nE · open   %s · from anywhere in the hangar" % Cfg.key_label()
		var rl68 = load("res://fps/v68/reqinside/reqinside.gd").label_text(true, Cfg.key_label()) # V68 REQINSIDE (reqinside_v68): says where the vehicle comes out; off: null
		if rl68 != null:
			label.text = String(rl68)
		label.font_size = 36
		label.pixel_size = 0.008
		label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		label.modulate = Color(String(Cfg.val("pad_line_color", "8fd3e0")))
		label.outline_size = 8
		label.position = Vector3(0, 2.4, 0)
		holder.add_child(label)
		load("res://fps/v68/reqinside/reqinside.gd").dress(holder, c)   # V68 REQINSIDE (reqinside_v68): a light over the terminal and a sign over the door; off: nothing
		consoles.append({"id": String(c.id), "node": holder, "pos": pos})
		if game.ship_systems != null and game.ship_systems.has_method("add_prop_console"):
			var ex: Array[RID] = [body.get_rid()]
			game.ship_systems.add_prop_console("req", "Requisition", pos, float(Cfg.val("console_reach_m", 2.8)), ex)


func _build_pads() -> void:
	var col := Color(String(Cfg.val("pad_line_color", "8fd3e0")))
	var root := Node3D.new()
	root.name = "ReqPads"
	add_child(root)
	pad_nodes.append(root)
	var titles: Dictionary = Cfg.pad_classes()
	for p in Cfg.pads():
		var pose := pad_pose(p)
		var sz: Array = p.size
		var a := float(sz[0]) * 0.5
		var c := float(sz[1]) * 0.5
		var y := 0.07
		var pts: Array = []
		for q in [Vector3(-c, y, -a), Vector3(c, y, -a), Vector3(c, y, a), Vector3(-c, y, a), Vector3(-c, y, -a)]:
			pts.append(pose * q)
		game.world.lines(pts, col, root)
		# the nose mark: a chevron at the front edge (the pad's -Z in its own frame is where the vehicle's nose points)
		game.world.lines([pose * Vector3(-c * 0.4, y, -a + 1.2), pose * Vector3(0, y, -a + 0.3), pose * Vector3(c * 0.4, y, -a + 1.2)], col, root)
		var lab := Label3D.new()
		lab.text = "%s  %s" % [String(p.id), String((titles.get(String(p["class"]), {}) as Dictionary).get("title", String(p["class"]).to_upper()))]
		lab.font_size = 64
		lab.pixel_size = 0.01
		lab.modulate = col
		lab.outline_size = 0
		lab.position = pose * Vector3(0, y + 0.01, a - 0.9)
		lab.rotation = Vector3(-PI / 2, pose.basis.get_euler().y, 0)
		root.add_child(lab)


# ---- snapshot and restore (the slice has no save: this is the requisition's part of one) --------------------------------------------------------------

static var control_drop_field := ""        ## REQSNAP control: this field is left out of the snapshot

func snapshot() -> Dictionary:
	var out := {"version": 1, "vehicles": []}
	for v in spawned:
		if v == null or not is_instance_valid(v):
			continue
		var meta: Dictionary = v.get_meta("req_v58", {})
		var xf: Transform3D = (v as Node3D).global_transform
		var e := {"item": String(meta.get("item", "")), "pad": String(meta.get("pad", "")), "origin": [xf.origin.x, xf.origin.y, xf.origin.z],
			"yaw": xf.basis.get_euler().y, "wreck": VehDmg.wrecked(v), "hp": VehDmg.hp(v)}
		if control_drop_field != "":
			e.erase(control_drop_field)
		(out.vehicles as Array).append(e)
	return out


## Every requisitioned vehicle goes (a body in one is set on foot first).
func clear() -> void:
	for v in spawned:
		if v == null or not is_instance_valid(v):
			continue
		if SeatDoor.on():   # V59 SEATDOOR (the requisition clear, TWO_WAYS 2.6): everybody out through the one seat door; the lines below then find nobody
			SeatDoor.eject_all(game, v, "cleared")   # V59 SEATDOOR
		if game.possession.seat == v:
			game.possession.release()
		var cm = v.get("crew_v58")
		if cm == null and game.soldiers != null:
			cm = CrewV58.of(game.soldiers)
		if cm != null:
			if cm._crew_of(v) != null:
				cm._yield(v)          # a crew aboard gets out first (the crew manager's own door): nobody rides a vehicle that is freed
			for c in (cm.crews as Array).duplicate():
				if c.veh == v:
					cm.crews.erase(c)
			cm.touched.erase(v)
		if game.soldiers != null:
			for s in game.soldiers.soldiers:
				if s != null and is_instance_valid(s) and s.has_meta("crew_job_v58") and s.get_meta("crew_job_v58").get("veh") == v:
					s.remove_meta("crew_job_v58")      # a soldier still walking to it gives the job up
		game.remove_vehicle(v)
		(v as Node).queue_free()
	spawned.clear()


func restore(d: Dictionary) -> int:
	clear()
	var n := 0
	for e in d.get("vehicles", []):
		var row := listed_row(String(e.get("item", "")))
		if row.is_empty():
			continue
		var o: Array = e.get("origin", [0, 0, 0])
		var pose := Transform3D(Basis(Vector3.UP, float(e.get("yaw", 0.0))), Vector3(float(o[0]), 0.0, float(o[2])))
		var v: PhysicsBody3D = factory_of(row).make(game, row.spawn, pose)
		if v == null:
			continue
		(v as Node3D).global_position = Vector3(float(o[0]), float(o[1]), float(o[2]))
		if v.get("spawn_pose") != null:
			var sp: Transform3D = (v as Node3D).global_transform
			v.set("spawn_pose", sp)
		v.set_meta("req_v58", {"item": String(e.get("item", "")), "pad": String(e.get("pad", "")), "seat": "restored"})
		spawned.append(v)
		if e.has("hp"):
			VehDmg.st(v).hp = float(e.hp)
		if bool(e.get("wreck", false)):
			v.set("vd_wreck", true)
			VehDmg.st(v).wreck = true
			VehDmg._make_wreck(game, v)
		n += 1
	return n
