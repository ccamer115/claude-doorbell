extends Node3D
const PointerV59 := preload("res://fps/v59/escmenu/pointer.gd")   # V59 ESCMENU (escmenu_v59): the one place the pointer mode is written
const World = preload("res://fps/world/ship_builder.gd")
const Infantry = preload("res://fps/actors/infantry/controller.gd")
const Inputs = preload("res://fps/systems/input_router.gd")
const Possession = preload("res://fps/systems/possession.gd")
const Dev = preload("res://fps/systems/dev_flight.gd")
const Director = preload("res://fps/systems/camera_director.gd")
const HUD = preload("res://fps/ui/hud.gd")
const Recovery = preload("res://fps/systems/recovery.gd")
const MC = preload("res://fps/bridge/merged_cfg.gd")
const SeatV58 := preload("res://fps/v58/seat_v58.gd")   # V58 VEHEXIT
const CrewV58 := preload("res://fps/v58/crew_v58.gd")   # V58 VEHEXIT
const V58FixMenu := preload("res://fps/v58/loader.gd")   # V58 FIXMENU (esc_shop_v58)
const SquadV58 := preload("res://fps/v58/squad_v58.gd")   # V58 SQUAD
const SeatDoor := preload("res://fps/v59/seatdoor/door.gd")   # V59 SEATDOOR (seatdoor_v59)
const UseList := preload("res://fps/v59/seatdoor/use_list.gd")   # V59 SEATDOOR: the one E list (prompt and action)
const TickCountV66 := preload("res://fps/v66/elephantaa/tickcount.gd")   # J-90 r4b TICKCOUNT
const BFFlightV66 := preload("res://fps/v66/bfflight/flight.gd")   # V66 BFFLIGHT (lane 3, J-20261128-92): Battlefield flight, free look, aircraft invert
const ExitHoldV66 := preload("res://fps/v66/bfflight/exithold.gd")   # V66 BFFLIGHT (exithold_v66): hold E 1 s to leave a seat
const ExitLatchV66 := preload("res://fps/v66/bfflight/latch.gd")   # V66 BFFLIGHT (exitlatch_v66): held keys do not carry over out of a seat
const FlipV59 := preload("res://fps/v59/feelb1/flip.gd")   # V59 FEELB1 (flipeject_v59, R-P58-FLIP): a flipped ground vehicle throws everyone out; E flips it back
var world: Node3D
var desert_v66 := false   ## DESERTMAP (desertgame_v66): set by fps/v66/desert/demo_desert.gd; false = V65 exactly
var exterior: Node3D
var combat: Node3D
var fx: Node3D
var player: CharacterBody3D
var dev: Node3D
var director: Node3D
var possession: RefCounted
var ui: CanvasLayer
var rover: PhysicsBody3D
var dropship: PhysicsBody3D
var aircraft: Array[PhysicsBody3D] = []
var vehicles: Array[PhysicsBody3D] = []
## THE ONE VEHICLE LIST (rebuild Step 6d, S3): the rover, every craft, every ground vehicle and every pad-bought one, in spawn order.
## Add and remove only through add_vehicle() / remove_vehicle(). Readers that handle only some kinds filter: ground_vehicles() (not the
## hangar rover, not a craft: the old second list) or is_ground_vehicle(v).
var _ground_cache: Array = []
var _ground_dirty := true
## READ-ONLY view kept for old test scripts (game code calls ground_vehicles()). Writing to it changes nothing.
var veh58: Array:
	get:
		return ground_vehicles()
var vehicle_tuning: RefCounted
var rifle: Node3D
var audio: Node
var vitals: RefCounted
var ship_systems: Node3D
var aim_v58: Node        ## V58 AIM (fps/v58/aim_v58.gd): null when every aim switch is off
var points_v58: Node     ## V58 POINTS (fps/points/points.gd): the shooter's points and shop, null when points_v58 is off
var req_v58: Node        ## V58 REQ1 (fps/v58/req/req.gd): the requisition terminal, its pads and menu; null when req_terminal_v58 is off
var soldiers: Node3D     ## MERGE-02 S1 (soldiers_m02): the NPC soldiers' director, null when the switch is off
var paused := true
var qa_mode := false
var sensitivity := 0.002
var invert := false
var invert_air_v66 := false   # V66 BFFLIGHT (bfinvert_v66, playtest #7): "Invert pitch (aircraft)": pulling the mouse back lifts the nose (saved per player)
var motion_setting := 1
var fx_quality := 1
var volumes := {"Master":0.8,"Effects":0.65,"Ambience":0.45}
var tuning: Dictionary
var review_starts := {}
var test_command := {}
const FRAME_TIMES_CAP := 1024   ## crash fixes 1.3: the last 1,024 frame times (a ring), not one entry per frame forever
var frame_times: Array[float] = []
var _frame_times_idx := 0
var frames_seen := 0
var reset_count := 0
var awaiting_release := true
var state_guard: RefCounted
var pause_transitions := 0
var closing := false
var merged := false      ## MERGE-01 M4: set by the bridge before add_child: no tree pause, no quit, no window title
var force_qa := false    ## MERGE-01 M4: scripted runs keep the pointer visible and uncaptured

func _ready() -> void:
	load("res://fps/v69/loadledger/ledger.gd").mark("demo._ready start")
	load("res://fps/systems/quit_clear.gd").hook()   # crash fixes 1.1b: static Callables emptied at quit, before scripts unload (0xC0000005)
	merged = merged or MC.merged
	if not merged:
		DisplayServer.window_set_title("Project Reach | Spirit of Fire FPS R23 | Combined Arms")
	qa_mode = "--qa" in OS.get_cmdline_user_args() or "--traversal" in OS.get_cmdline_user_args() or "--capture" in OS.get_cmdline_user_args() or "--profile" in OS.get_cmdline_user_args() or "--features" in OS.get_cmdline_user_args() or "--pause-repro" in OS.get_cmdline_user_args() or "--handling" in OS.get_cmdline_user_args()
	process_mode = Node.PROCESS_MODE_ALWAYS
	if not merged:
		get_tree().auto_accept_quit = false
	qa_mode = qa_mode or "--feel" in OS.get_cmdline_user_args() or "--roster" in OS.get_cmdline_user_args() or "--exterior" in OS.get_cmdline_user_args()
	qa_mode = qa_mode or "--boarding" in OS.get_cmdline_user_args() or "--combat" in OS.get_cmdline_user_args() or "--flight-r22" in OS.get_cmdline_user_args() or "--fx" in OS.get_cmdline_user_args()
	qa_mode = qa_mode or force_qa
	Inputs.install()
	tuning = JSON.parse_string(FileAccess.get_file_as_string("res://fps/data/tuning.json"))
	tuning = load("res://fps/merge02/hangar_v572.gd").apply_parking(tuning)   # V57_2 HANGAR: craft parked in their INT-01 sections (hangar_layout_v572)
	tuning = load("res://fps/v59/banshee/loader.gd").add_rows(tuning)   # V59 BANSHEE1 (banshee_v59): the two Banshee candidates join the table; untouched when OFF
	tuning = load("res://fps/merge02/hangar_v572.gd").apply_doc_stands(tuning)   # V59 MAPA (mapspirit_v59): the Banshees' stands are rows of the scene document; untouched when OFF
	tuning = load("res://fps/v66/craftw1/loader.gd").add_rows(tuning)   # V66 CRAFTW1 (craftw1_v66): the Wave 1 packages over the Seraph and Longsword rows, + five rows with the roster switch; untouched when OFF
	tuning = load("res://fps/v66/crash/pelican77.gd").apply(tuning)   # V66 CRASH (pelican77_v66): the approved D77 Pelican over the dropship row; untouched when OFF
	tuning = load("res://fps/v66/lance/bind.gd").apply(tuning)   # V66 LANCE (lance_air01_v66): the approved AIR-01 Round 3 Lance over the "sabre" row; untouched when OFF
	tuning = load("res://fps/v66/vehsweep/speed.gd").overlay_tuning(tuning)   # V66 VEHSWEEP (vehsweep_speed_v66): the 26 Nov flight-range speeds (Costa 28 Nov); untouched when OFF
	tuning = load("res://fps/v61/r7/layout_r7.gd").apply_tuning(tuning)   # V61 SHIP-A (sof_r7_v61): every craft on its r7 stand row (the last word); untouched when OFF
	vehicle_tuning = load("res://fps/systems/vehicle_tuning.gd").new()
	vehicle_tuning.setup(self)
	load("res://fps/v69/loadledger/ledger.gd").mark("tuning tables")
	load_settings()
	world = World.new()
	add_child(world)
	load("res://fps/v69/loadledger/ledger.gd").mark("world (ship interior)")
	player = Infantry.new()
	add_child(player)
	player.setup(tuning.infantry)
	dev = Dev.new()
	add_child(dev)
	director = Director.new()
	add_child(director)
	possession = Possession.new()
	possession.game = self
	review_starts["demo"] = {"position":[-115.3,0.05,-29],"yaw":-1.93}
	review_starts["dropship"] = {"position":[-135.8,0.05,7],"yaw":-PI/2}
	review_starts["targets"] = {"position":[-90,0.05,-50],"yaw":0.0}
	for s in world.data.spawns:
		review_starts[s.id] = s
	build_actors()
	load("res://fps/v69/loadledger/ledger.gd").mark("build_actors (player craft, fleet, rifle, audio, hangar props)")
	exterior = load("res://fps/world/exterior.gd").new()
	add_child(exterior)
	exterior.setup(self)
	load("res://fps/v69/loadledger/ledger.gd").mark("exterior (space)")
	combat = load("res://fps/systems/combat.gd").new()
	add_child(combat)
	combat.setup(self)
	fx = load("res://fps/systems/effects.gd").new()
	add_child(fx)
	fx.setup(self)
	load("res://fps/v69/loadledger/ledger.gd").mark("combat + effects")
	review_starts["gunnery"] = {"position":[-137,0.05,-41.5],"yaw":0.6}
	load("res://fps/v61/r7/layout_r7.gd").apply_starts(review_starts)   # V61 SHIP-A (sof_r7_v61): the F8 drop ("demo") and the other starts from the r7 document's spawn rows; untouched when OFF
	vitals = load("res://fps/systems/vitals.gd").new()
	vitals.game = self
	ship_systems = load("res://fps/systems/ship_systems.gd").new()
	add_child(ship_systems)
	ship_systems.setup(self)
	# Lamps are registered by presentation after the consoles exist.
	for lamp in get_tree().get_nodes_in_group("flight_lamps"):
		ship_systems.flight_lamps.append(lamp)
	ship_systems.refresh()
	load("res://fps/v69/loadledger/ledger.gd").mark("ship_systems")
	ui = HUD.new()
	add_child(ui)
	ui.setup(self)
	load("res://fps/v69/loadledger/ledger.gd").mark("hud")
	state_guard = load("res://fps/systems/state_guard.gd").new()
	state_guard.game = self
	if load("res://fps/v58/aim_v58.gd").any_on():   # V58 AIM: the aim point, leads, lock, seat zoom and the cockpit view (data/v58/aim.json); all off = V57_2
		aim_v58 = load("res://fps/v58/aim_v58.gd").new()
		add_child(aim_v58)
		aim_v58.setup(self)
	# MERGE-02 S1 (soldiers_m02): NPC soldiers in the hangar. OFF (REACH_SOLDIERS_M02=off) = MERGE-01's scene exactly.
	if load("res://fps/merge02/cfg.gd").enabled():
		soldiers = load("res://client/merge021/net_soldiers_seat.gd").make_world()   # MERGE-02_1 N2: a seat window of a net game draws the host's soldiers (null elsewhere)
		if soldiers == null:   # NET_V67
			soldiers = load("res://fps/v67/net/boot.gd").client_world(self)   # NET_V67: a joiner draws the host's soldiers (no local AI); null on host / off
		if soldiers == null:
			soldiers = load("res://fps/merge02/director.gd").new()
		add_child(soldiers)
		soldiers.setup(self)
	load("res://fps/v69/loadledger/ledger.gd").mark("soldiers director")
	points_v58 = load("res://fps/points/points.gd").new()
	add_child(points_v58)
	points_v58.setup(self)
	if load("res://fps/v58/req/req.gd").on_in(self):   # V58 REQ1 (req_terminal_v58): the requisition terminal beside its pads, from this scene's hangar row (data/v58/req.json values.hangars, R-V58-E-14); off = no console, no key, no pads
		req_v58 = load("res://fps/v58/req/req.gd").new()
		add_child(req_v58)
		req_v58.setup(self)
	load("res://fps/v64/score/node.gd").attach(self)   # V64 FEEL2S (score_v64, spot_v64): the score and spot node; both off = nothing made
	load("res://fps/v69/loadledger/ledger.gd").mark("points + req")
	if not load("res://fps/v59/onebuilder/loader.gd").r7_on(): # V58 ANIMVEH (hangar_doors_v58): sliding doors in the hangar's 6 m doorways   # V61 SHIP-A: the old map's doorways only (r7's doors are LIGHTDOOR's; CHK-SHIP-A C3)
		load("res://fps/v58/hangar_doors_v58.gd").attach(self)
	apply_settings()
	reset_player("demo")
	set_paused(true)
	_register_v59()   # V59 ESCMENU (escmenu_v59): the body's settings rows, the pointer's base mode, the Esc menu's hook
	load("res://fps/v69/loadledger/ledger.gd").mark("doors + settings + reset_player")
	load("res://fps/v66/desert/demo_desert.gd").apply(self)   # DESERTMAP (desertgame_v66): the desert instead of the hangar; nothing with the switch off
	load("res://fps/v69/loadledger/ledger.gd").mark("DESERT apply (whole desert_game_node.setup)")
	load("res://fps/v66/craftw1/range_start.gd").start.call_deferred(self)   # V66 CRAFTW1: the TESTS rows 'Wave 1 craft' only (env REACH_CRAFTW1_START_V66); nothing without it
	load("res://fps/v65/flyfeel/open_start.gd").start.call_deferred(self)   # V65 FLYFEEL: the TESTS row 'Flight feel: open space' only (env REACH_FLYFEEL_OPEN_V65); nothing without it
	load("res://fps/v67/navpre/navpre.gd").build(self)   # NAVPRE_V67: nav + tactics built in the load, before the session opens; nothing unless REACH_NAVPRE_V67=on
	load("res://fps/v69/loadledger/ledger.gd").mark("navpre")
	load("res://fps/v67/net/boot.gd").attach(self)   # NET_V67: the session, lobby and world sync; nothing with REACH_NET_V67 off
	load("res://fps/v69/loadledger/ledger.gd").mark("net + demo._ready end")
	if merged:
		pass
	elif "--fx" in OS.get_cmdline_user_args():
		load("res://fps/tests/effects.gd").run.call_deferred(self)
	elif "--flight-r22" in OS.get_cmdline_user_args():
		load("res://fps/tests/flight_r22.gd").run.call_deferred(self)
	elif "--combat" in OS.get_cmdline_user_args():
		load("res://fps/tests/combat.gd").run.call_deferred(self)
	elif "--boarding" in OS.get_cmdline_user_args():
		load("res://fps/tests/bomber_boarding.gd").run.call_deferred(self)
	elif "--exterior" in OS.get_cmdline_user_args():
		load("res://fps/tests/exterior.gd").run.call_deferred(self)
	elif "--roster" in OS.get_cmdline_user_args():
		load("res://fps/tests/roster.gd").run.call_deferred(self)
	elif "--feel" in OS.get_cmdline_user_args():
		load("res://fps/tests/feel.gd").run.call_deferred(self)
	elif "--handling" in OS.get_cmdline_user_args():
		load("res://fps/tests/handling.gd").run.call_deferred(self)
	elif "--pause-repro" in OS.get_cmdline_user_args():
		load("res://fps/tests/pause_repro.gd").run.call_deferred(self)
	elif "--features" in OS.get_cmdline_user_args():
		load("res://fps/tests/flight_deck.gd").run.call_deferred(self)
	elif "--qa" in OS.get_cmdline_user_args():
		load("res://fps/tests/integration.gd").run.call_deferred(self)
	elif "--traversal" in OS.get_cmdline_user_args():
		load("res://fps/tests/traversal.gd").run.call_deferred(self)
	elif "--capture" in OS.get_cmdline_user_args():
		load("res://fps/tests/capture.gd").run.call_deferred(self)
	elif "--profile" in OS.get_cmdline_user_args():
		load("res://fps/tests/performance.gd").run.call_deferred(self)

func build_actors() -> void:
	rover = load("res://fps/actors/rover/controller.gd").new()
	add_child(rover)
	rover.setup(tuning.rover)
	dropship = load("res://fps/actors/dropship/controller.gd").new()
	add_child(dropship)
	dropship.setup(tuning.dropship)
	var pelican_start: Vector3 = dropship.to_global(dropship.board_anchor)+Vector3(0,0,1.4)
	review_starts["dropship"] = {"position":[pelican_start.x,0.05,pelican_start.z],"yaw":0.0}
	aircraft.append(dropship)
	add_vehicle(rover)
	add_vehicle(dropship)
	for id in load("res://fps/merge02/sabre_m02.gd").roster():   # MERGE-02 K1: + the Sabre while sabre_m02 is on (off = longsword, seraph)
		var craft: PhysicsBody3D = load("res://fps/actors/dropship/controller.gd").new()
		craft.name = id
		add_child(craft)
		craft.setup(tuning[id])
		if id == "seraph" and not load("res://fps/v66/craftw1/loader.gd").is_pkg(id):   # V66 CRAFTW1: the package Seraph carries its own guns (Rule 15: no V58 pods stuck on)
			load("res://fps/v58/seraph_pods_v58.gd").install(craft)   # V58 ARMS (seraph_pods_v58): two gun pods on the Seraph
		aircraft.append(craft)
		add_vehicle(craft)
		var start: Vector3 = load("res://fps/v66/craftw1/loader.gd").review_start(craft,craft.to_global(craft.board_anchor)+Vector3(0,0,1.4))   # V66 CRAFTW1: a walk-in starts at the foot of its ramp
		review_starts[id] = {"position":[start.x,0.05,start.z],"yaw":-2.01 if id=="longsword" else 0.0,"pitch":0.35 if id=="longsword" else 0.0}
		if load("res://fps/v66/craftw1/loader.gd").new_ids().has(id) or load("res://fps/v66/craftw1/loader.gd").walkin(id):   # V66 CRAFTW1: a range craft's or a walk-in's start keeps its own floor height, facing the craft
			review_starts[id] = {"position":[start.x,start.y,start.z],"yaw":0.0}
	var veh_cls_v58 = load("res://fps/v58/vehicle_v58.gd")   # V58 VEHICLES (vehicles_v58 and one switch per vehicle, data/v58/vehicles.json): Mongoose, Ghost, Scorpion, Wraith
	for row_v58 in veh_cls_v58.rows():
		var vv58: VehicleBody3D = veh_cls_v58.new()
		add_child(vv58)
		vv58.game = self
		vv58.setup(row_v58)
		add_vehicle(vv58)
	if not ground_vehicles().is_empty() and veh_cls_v58.v2("veh2_tuner_v58"):   # V58 VEH2: F6 gets a row for each
		vehicle_tuning.add_ground(ground_vehicles())
		if ui != null and ui.tuner != null:
			ui.tuner.sync_ids()
	var carry_v58: Node = load("res://fps/v58/carry_v58.gd").new()
	add_child(carry_v58)
	carry_v58.setup(self)
	rifle = load("res://fps/weapons/rifle.gd").new()
	player.eye.add_child(rifle)
	rifle.setup(self)
	audio = load("res://fps/systems/audio.gd").new()
	add_child(audio)
	audio.setup(self)
	var presentation: Node3D = load("res://fps/world/presentation.gd").new()
	add_child(presentation)
	presentation.setup(self)
	if load("res://fps/v58/arms_v58.gd").any_on():   # V58 ARMS: grenades, Astra's reloads, pickup and swap, loadout slots, the AR candidate
		var arms_v58: Node = load("res://fps/v58/arms_v58.gd").new()
		add_child(arms_v58)
		arms_v58.setup(self)
	load("res://fps/v69/strike/strike.gd").attach(self)   # V69 STRIKE (strike_v69): the designator on key 3, the strike manager, the Uplink; nothing with the switch off

func cancel_inputs() -> void:
	Inputs.clear()
	awaiting_release = true
	if player!=null:
		player.jump_requested = false
		player.jump_buffer = 0
	test_command = {}
	if rifle != null:
		rifle.cancel()
	if combat != null:
		combat.cancel()

func set_paused(value: bool) -> void:
	if load("res://fps/v67/net/boot.gd").soft_pause(self, value):   # NET_V67: a started net game never stops the world; this body stands and its keys are held
		return   # NET_V67
	if paused!=value:
		pause_transitions += 1
	paused = value
	# Keep UI/input alive, stop the physics server as a whole. Never toggle VehicleBody.freeze.
	if merged:
		PhysicsServer3D.set_active(not value)   # MERGE-01: the strategy game keeps running; only this world's physics pauses
	else:
		get_tree().paused = value
	if ui != null:
		if not value:
			ui.tuning_open = false
		ui.panel.visible = value and not PointerV59.L.on()   # V59 ESCMENU: the body's pause panel never shows
	# Scripted QA/review never captures or recentres Costa's pointer.
	PointerV59.set_mode(Input.MOUSE_MODE_VISIBLE if value or qa_mode else Input.MOUSE_MODE_CAPTURED, "demo")
	cancel_inputs()
	if audio != null:
		audio.pause_audio(value)
	if combat != null:
		combat.set_paused(value)
	for v in vehicles:
		if v != null:
			v.set_paused(value)

## THE ONE VEHICLE LIST (rebuild Step 6d): register a vehicle or craft (once).
func add_vehicle(v) -> void:
	if v == null or vehicles.has(v):
		return
	vehicles.append(v)
	_ground_dirty = true


func remove_vehicle(v) -> void:
	vehicles.erase(v)
	_ground_dirty = true


## A ground vehicle: anything in the list that is not the hangar rover and not a craft (the V58 vehicles, pad-bought ones, walkers).
func is_ground_vehicle(v) -> bool:
	return v != null and v != rover and String(v.get("kind")) != "DROPSHIP"


## The ground vehicles, in spawn order (cached; rebuilt after add/remove).
func ground_vehicles() -> Array:
	if _ground_dirty:
		_ground_cache = vehicles.filter(func(v): return is_ground_vehicle(v))
		_ground_dirty = false
	return _ground_cache

func reset_player(id: String) -> bool:
	if not review_starts.has(id):
		return false
	var s: Dictionary = review_starts[id]
	var requested := Vector3(s.position[0],s.position[1],s.position[2])
	var p = Recovery.supported_pose(player,requested)
	if p == null:
		possession.message = "Review start obstructed; position retained"
		return false
	player.position = p
	player.reset_physics_interpolation()
	player.last_safe = p
	player.rotation.y = s.yaw
	player.eye.rotation.x = s.get("pitch",0.0)
	possession.release()
	world.reset_lift(p.y < -1)
	return true

func reset_vehicle(v: PhysicsBody3D) -> bool:
	if v == null:
		return false
	if load("res://fps/v58/vehdmg_v58.gd").wrecked(v):   # V58 VEHDMG: a wreck is not recovered
		possession.message = "Wreck · cannot be recovered"
		return false
	var ok: bool = v.safe_reset(player)
	if ok:
		load("res://fps/v58/vehdmg_v58.gd").repair(self, v)   # V58 VEHDMG: recovered to its pad with a full hull
		cancel_inputs()
		if possession.seat==v and possession.mode!="DEV":
			select_controlled_camera()
	possession.message = "Vehicle recovered; seat retained" if ok else "Recovery pad occupied / blocked"
	return ok

func reset_targets() -> void:
	if rifle != null:
		rifle.reset_targets()

func go_to_bomber_access() -> bool:
	if load("res://fps/v66/craftw1/loader.gd").is_pkg("longsword"):   # V66 CRAFTW1: the package Longsword is walked into: its start is the foot of the ramp
		return reset_player("longsword")
	var bomber: PhysicsBody3D = aircraft[1]
	if not bomber.can_exit():
		possession.message = "Land and stop the bomber before using pilot access"
		return false
	var p = Recovery.supported_pose(player,bomber.to_global(bomber.board_anchor))
	if p==null:
		possession.message = "Bomber access blocked; position retained"
		return false
	possession.release()
	player.position = p
	player.last_safe = p
	var view: Vector3 = bomber.to_global(Vector3(-4.4563,6,-25))-(p+Vector3.UP*float(tuning.infantry.eye))
	player.rotation.y = atan2(-view.x,-view.z)
	player.eye.rotation = Vector3(atan2(view.y,Vector2(view.x,view.z).length()),0,0)
	player.reset_physics_interpolation()
	possession.message = "C709 PILOT ACCESS · E TO BOARD"
	return true

func select_controlled_camera() -> void:
	if possession.seat==null:
		player.eye.make_current()
	elif possession.seat.kind=="TURRET":
		combat.select_station(possession.seat)
	else:
		director.select_vehicle(possession.seat)

func interaction_prompt() -> String:
	if load("res://fps/v66/c1/deathcam.gd").running(self):   # CLAUDE1 #48: no E prompt over the death camera
		return ""
	if SeatDoor.on():   # V59 SEATDOOR: the prompt is the first entry of the one E list (what E will do)
		return UseList.prompt(self)   # V59 SEATDOOR
	if possession.mode=="TURRET":
		return "E · Leave remote gunnery chair"
	if possession.mode in ["ROVER","DROPSHIP"]:
		if load("res://fps/v66/vehsweep/exit.gd").locked(possession.seat):   # V66 VEHSWEEP: crash-landing = locked in
			return load("res://fps/v66/vehsweep/exit.gd").lock_text()
		if possession.seat.has_method("can_bail"): # V58 CRAFT (R-P572-1): say exactly what to do
			return "E · Exit" if (possession.seat.can_exit() or possession.seat.can_bail() or load("res://fps/v58/seat_v58.gd").exit_moving(possession.seat)) else possession.seat.exit_instruction()   # V58 VEHCREW: + exit_moving
		return "E · Exit" if possession.seat.can_exit() else "Stop / land to exit"
	if possession.mode != "ON_FOOT":
		return ""
	var squad_prompt_v58: String = SquadV58.prompt(self)   # V58 SQUAD (squad_v58): looking at the squad leader within reach
	if squad_prompt_v58 != "":   # V58 SQUAD
		return squad_prompt_v58   # V58 SQUAD
	var gun_prompt: String = combat.interaction_prompt()
	if not gun_prompt.is_empty():
		return gun_prompt
	var console: Dictionary = ship_systems.nearby()
	if not console.is_empty():
		return "E · "+console.text
	for v in vehicles:
		if v == null:
			continue
		if is_ground_vehicle(v):   # a ground vehicle: its nearest seat's boarding point is current after refresh_candidate()
			if v.drivable:
				v.refresh_candidate()
				if player.position.distance_to(v.to_global(v.board_anchor)) < 4.2:
					return v.prompt_text()
			continue
		if player.position.distance_to(v.to_global(v.board_anchor)) < 4.2:
			if v==rover and rover.hog!=null:   # V58 ANIMVEH: which Warthog seat E would take
				return rover.hog.prompt_text()
			return "E · Board "+v.display_name
	if Vector2(player.position.x-world.data.lift.center[0],player.position.z-world.data.lift.center[1]).length()<12:
		return "E · Call / ride reactor lift"
	return ""

func interact() -> bool:
	if paused:
		return false
	if SeatDoor.on():   # V59 SEATDOOR: E does the first entry of the one E list; every seat entry and exit goes through the door
		return UseList.press(self)   # V59 SEATDOOR
	if possession.seat != null and possession.mode != "DEV":
		return possession.exit_vehicle()
	if possession.mode != "ON_FOOT":
		return false
	if SquadV58.try_open(self):   # V58 SQUAD (squad_v58): E on the squad leader opens Guard here / Follow me
		return true   # V58 SQUAD
	for v in vehicles:
		if v == null:
			continue
		if is_ground_vehicle(v):   # a ground vehicle: the nearest seat's boarding point is current after refresh_candidate()
			if not v.drivable:
				continue
			v.refresh_candidate()
		if v.occupied and v.get("crew_v58") != null: # V58 VEHEXIT: a crewed vehicle's boarding point is the nearest seat's
			CrewV58.swap_pick(v)
		if player.position.distance_to(v.to_global(v.board_anchor))<4.2:
			return possession.enter(v)
	var station: StaticBody3D = combat.nearby_station()
	if station!=null:
		return possession.enter(station)
	if ship_systems.use():
		return true
	return world.operate_lift(player)

func _input(event: InputEvent) -> void:
	# Review windows never capture the pointer; incidental native motion must
	# not alter scripted aircraft or gunnery aim when a window gains focus.
	if qa_mode and (event is InputEventMouseMotion or event is InputEventMouseButton):
		return
	apply_input(event)

func inject_qa_input(event: InputEvent) -> void:
	if qa_mode:
		apply_input(event)

func apply_input(event: InputEvent) -> void:
	if load("res://fps/v67/net/boot.gd").eats(self, event):   # NET_V67: the lobby / chat line has the keyboard
		return   # NET_V67
	if player == null:
		return
	if load("res://fps/v66/c1/deathcam.gd").eats(self, event):   # CLAUDE1 #48: no looking, firing or E while the death camera runs
		return
	if desert_v66 and load("res://fps/v66/desert/tacmap.gd").is_open() and load("res://fps/v66/desert/tacmap.gd").active.takes(event):
		get_viewport().set_input_as_handled()
		return   # DESERTMAP: the full map holds look, keys and clicks while it is open (M / Esc close it)
	if req_v58 != null and req_v58.takes(event):
		return   # V58 REQ1: the terminal's key opens it; while it is open it takes Esc (R-T20-5), its key, look and keys (clicks go on to its buttons)
	if points_v58 != null and points_v58.shop_open and event.is_action_pressed("pause") and event is InputEventKey and not event.echo:
		points_v58.close_shop()   # V58 FIXMENU (esc_shop_v58, C9-03, R-T20-5): Esc with the field shop open closes the shop and does nothing else (no pause)
		get_viewport().set_input_as_handled()
		return
	if points_v58 != null and points_v58.shop_open and (event is InputEventMouseMotion or (event is InputEventKey and not event.is_action_pressed("pause"))):
		return   # V58 POINTS: the shop holds look and keys (the pause key still works)
	if SquadV58.menu_eats(self, event):   # V58 SQUAD (squad_v58, R-T20-5): the squad menu open: Esc closes it and nothing else; look and keys are held
		return   # V58 SQUAD
	if event is InputEventKey and "--native-log" in OS.get_cmdline_user_args():
		print("NATIVE_INPUT ",event.as_text()," physical=",event.physical_keycode," logical=",event.keycode," paused=",paused)
	if event.is_action_pressed("pause"):
		if PointerV59.L.on() and not merged and event is InputEventKey and event.keycode == KEY_ESCAPE:   # V59 ESCMENU: R23 on its own opens the one Esc menu (the merged game's body goes through drop_m04)
			if not event.echo:
				_esc_v59()
			get_viewport().set_input_as_handled()
			return
		if not (event is InputEventKey and event.echo):
			set_paused(not paused)
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("fullscreen"):
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED if DisplayServer.window_get_mode()==DisplayServer.WINDOW_MODE_FULLSCREEN else DisplayServer.WINDOW_MODE_FULLSCREEN)
	elif event.is_action_pressed("tuning"):
		if not (event is InputEventKey and event.echo):
			if paused and ui.tuning_open:
				set_paused(false)
			else:
				set_paused(true)
				ui.open_tuning()
	elif not paused:
		if event.is_action_pressed("rise") and possession.mode=="ON_FOOT":
			player.jump_requested = true
		elif event.is_action_pressed("use"):
			if not (event is InputEventKey and event.echo) and not ExitHoldV66.press(self):   # V66 BFFLIGHT (exithold_v66, #9): seated, E starts the 1 s hold (ExitHoldV66.tick runs the exit); on foot it is the tap it was
				interact()
		elif event.is_action_pressed("map"):
			if desert_v66 and load("res://fps/v66/desert/tacmap.gd").active != null:   # DESERTMAP (desdraw_v66): M opens the desert's full map (fps/v66/desert/tacmap.gd); the deck map stays the hangar's
				load("res://fps/v66/desert/tacmap.gd").active.open_map(true)
			else:
				ui.minimap.expanded = not ui.minimap.expanded
		elif InputMap.has_action("spot_v64") and event.is_action_pressed("spot_v64"):   # V64 FEEL2S (spot_v64): the spot key, on foot and in every seat
			load("res://fps/v64/spot/spot.gd").try_spot(self)   # V64 FEEL2S
			get_viewport().set_input_as_handled()   # V64 FEEL2S
		elif event.is_action_pressed("dev"):
			possession.toggle_dev()
		elif event.is_action_pressed("recover"):
			if possession.seat != null:
				reset_vehicle(possession.seat)
			else:
				reset_player("demo")
		elif event.is_action_pressed("reload"):
			if possession.mode=="ON_FOOT" and rifle!=null:
				rifle.reload()
			elif possession.mode in ["TURRET","DROPSHIP"]:
				combat.reload()
		elif event is InputEventMouseButton and possession.mode=="DEV" and event.pressed:
			if event.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
				dev.speed = clampf(dev.speed*(1.25 if event.button_index==MOUSE_BUTTON_WHEEL_UP else 0.8),5,250)
		elif event is InputEventMouseMotion:
			var adsk: float = 0.55
			if possession.mode=="ON_FOOT" and rifle.aiming and rifle.ads != null and rifle.ads.get("view") != null and rifle.ads.view.sens_scale() > 0.0:   # V58 ADS (ads_sens_v58): the ADS turn rate follows the zoom
				adsk = rifle.ads.view.sens_scale()
			var dx: float = -event.relative.x*sensitivity*(adsk if possession.mode=="ON_FOOT" and rifle.aiming else 1.0)
			var dy: float = -event.relative.y*sensitivity*(-1 if invert else 1)*(adsk if possession.mode=="ON_FOOT" and rifle.aiming else 1.0)
			match possession.mode:
				"TURRET":
					combat.request_look(event.relative)
				"ON_FOOT":
					player.rotation.y += dx
					player.eye.rotation.x = clampf(player.eye.rotation.x+dy,-1.35,1.35)
					rifle.add_look(dx,dy)
				"DEV":
					dev.rotation.y += dx
					dev.rotation.x = clampf(dev.rotation.x+dy,-1.5,1.5)
				"ROVER":
					load("res://fps/v67/hudc2/hudc2.gd").mouse_moved(director,dx,dy)   # V67 HUDC2 (hudcentre_v66): the player's first mouse move hands the camera back (off: nothing)
					director.orbit += dx
					director.pitch = clampf(director.pitch+dy,-0.65,load("res://fps/v68/elevup/elevup.gd").cam_top(director,0.3))   # V68 ELEVUP: a MAD tank's look-up cap follows its gun (off: 0.3)
				"DROPSHIP":
					if BFFlightV66.free_look(self,dx,dy):   # V66 BFFLIGHT (#6): held Alt swings the camera, the craft flies on
						return
					dy = BFFlightV66.air_dy(self,event.relative.y,dy)   # V66 BFFLIGHT (bfinvert_v66, #7): the aircraft-only invert (off = the look invert, as V65)
					possession.seat.request_yaw(dx)
					possession.seat.request_pitch(dy)

func _notification(what: int) -> void:
	if what==NOTIFICATION_WM_CLOSE_REQUEST and not closing and not merged:
		close_demo.call_deferred()
	if what==NOTIFICATION_APPLICATION_FOCUS_OUT and player != null and not qa_mode:
		set_paused(true)

func close_demo() -> void:
	if closing:
		return
	closing = true
	set_paused(true)
	load("res://fps/v67/net/boot.gd").shutdown()   # crash fixes 1.1: ENet first (no packet during teardown), then join the brain workers
	load("res://fps/v66/brains/brains.gd").shutdown()
	if combat!=null:
		combat.shutdown()
	if fx!=null:
		fx.shutdown()
	if audio!=null:
		audio.shutdown()
	for i in range(4):
		await get_tree().process_frame
	get_tree().quit()

func _physics_process(dt: float) -> void:
	if state_guard!=null:
		state_guard.check()
	if player == null or paused:
		return
	var cmd := test_command if qa_mode else Inputs.command(false)
	cmd = ExitLatchV66.filter(self,cmd)   # V66 BFFLIGHT (exitlatch_v66, #10): keys held when you left the seat do nothing on foot until let go
	if desert_v66 and load("res://fps/v66/desert/tacmap.gd").is_open():
		cmd = {}   # DESERTMAP: the body holds still while the full map is open (the world runs on)
	if not qa_mode and awaiting_release:
		var held := Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) or Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT)
		for key in [KEY_W,KEY_A,KEY_S,KEY_D,KEY_SPACE,KEY_CTRL,KEY_SHIFT,KEY_Q,KEY_Z,KEY_C]:
			held = held or Input.is_key_pressed(key) or Input.is_physical_key_pressed(key)
		awaiting_release = held
		cmd = {}
	if points_v58 != null and points_v58.shop_open:
		cmd = {}   # V58 POINTS: a click in the shop is not a shot
	if req_v58 != null and req_v58.is_open():
		cmd = {}   # V58 REQ1: a click on the requisition panel is not a shot, the body stands still
	if SquadV58.menu_open(self):   # V58 SQUAD: a click on the squad menu is not a shot; the body stands while it is open (the world runs on)
		cmd = {}   # V58 SQUAD
	if PointerV59.L.on() and PointerV59.owners.has("esc_menu") and not PointerV59.control_walk:   # V59 ESCMENU: the one Esc menu is open, the world runs on and the body stands (the keys are polled, the menu's eating them does not stop the body)
		cmd = {}
	if desert_v66 and load("res://fps/v66/desert/tacmap.gd").is_open():   # CMDLOOP_V67: under the map the body keeps its pose (no auto-crouch), after every gate
		cmd = load("res://fps/v67/cmdloop/cmdloop.gd").map_cmd(self)   # CMDLOOP_V67: {} when off (= V66: the map already emptied it)
	load("res://fps/v66/c1/deathcam.gd").note(self)
	var dying_c1: bool = load("res://fps/v66/c1/deathcam.gd").running(self)   # CLAUDE1 #48: the dead body stands still, the world runs on
	if dying_c1:
		cmd = {}
	cmd = load("res://fps/v67/net/boot.gd").cmd(self, cmd)   # NET_V67: held while typing; a joiner sends it to the host, numbered
	world.tick(dt)
	vitals.tick(dt)
	ship_systems.tick(dt)
	combat.tick(dt,cmd)
	match possession.mode:
		"ON_FOOT" when not dying_c1 and not load("res://fps/v67/net/boot.gd").holds_own_body(self):   # NETFIX (net_v67 joiner only): no tick before the host placed the body
			player.tick(dt,cmd)
			if player.landing_speed>11:
				preload("res://fps/combat/damage.gd").player_hit(self, (player.landing_speed-11)*5, "Hard landing", "foot", "fall")   # Step 6f-2
		"DEV": dev.tick(dt,cmd)
	for v in vehicles:
		if v != null:
			if desert_v66 and _desert_idle_v66(v):
				continue   # DESERTMAP (desertgame_v66): an empty craft or vehicle that has sat still for 1.5 s is not ticked (profiled: an idle Longsword cost 13 ms a tick on the desert's ground, the parked ground rows 7 ms)
			if v.kind=="DROPSHIP" and load("res://fps/v67/vehnet/vehnet.gd").holds_body(v):
				continue   # RB-G6 LAN: vehnet places a remotely piloted craft; its own flight tick must not fight the drive states / snapshots
			if v.kind=="DROPSHIP":
				v.in_space = exterior.is_space(v.global_position)
			elif v != rover:
				TickCountV66.count(v)   # J-90 r4b TICKCOUNT (gauge: off unless REACH_TICKCOUNT_V66=on)
			v.tick(dt,cmd if possession.seat==v and possession.mode!="DEV" else {})
	FlipV59.tick(self,dt)   # V59 FEELB1 (flipeject_v59, R-P58-FLIP): a ground vehicle at rest on its side or roof ejects everyone through the one door; a no-op with the switch off
	if possession.seat != null:
		player.global_transform = possession.seat.seat_anchor.global_transform
	cmd = load("res://fps/v69/strike/strike.gd").gun_cmd(self, cmd)   # V69 STRIKE (strike_v69): while the designator is raised it reads fire/aim and the gun gets neither (off: cmd as it came)
	if rifle != null:
		rifle.tick(dt,cmd if possession.mode=="ON_FOOT" else {},possession.mode=="ON_FOOT" and not dying_c1)
	if audio != null:
		audio.tick(dt)
	if possession.mode=="ON_FOOT" and player.position.y < world.data.lift.bottom-40:
		reset_count += 1
		reset_player("demo")
	fx.tick(dt)
	assert(possession.validate(),"Control ownership invariant")

func _process(dt: float) -> void:
	if ui == null:
		return
	if state_guard!=null:
		state_guard.check()
	if not paused:
		if possession.mode=="ON_FOOT":
			player.render_frame(dt)
		rifle.render_frame(dt)
		fx.render_frame()
		if possession.mode!="TURRET":
			director.tick(dt)
	if not paused:
		ExitHoldV66.tick(self,dt)   # V66 BFFLIGHT (exithold_v66, #9): the hold and its ring
		BFFlightV66.frame(self,dt)   # V66 BFFLIGHT (#6): Alt let go: the camera eases back behind the craft
	ui.update()
	if not paused:
		frames_seen += 1
		if frames_seen>120:
			if frame_times.size() < FRAME_TIMES_CAP:
				frame_times.append(dt*1000)
			else:
				frame_times[_frame_times_idx] = dt*1000
				_frame_times_idx = (_frame_times_idx + 1) % FRAME_TIMES_CAP

func apply_settings() -> void:
	motion_setting = clampi(int(motion_setting), 0, 2)   # crash fixes 1.2: a bad value in the file indexed past the 3-entry table
	if player != null:
		player.motion_strength = [0.0,0.35,1.0][motion_setting]
	if fx!=null:fx.quality=fx_quality

func set_volume(bus: String, value: float) -> void:
	volumes[bus] = value
	var index := AudioServer.get_bus_index(bus)
	if index>=0:
		AudioServer.set_bus_volume_db(index,linear_to_db(maxf(0.0001,value)))
	save_settings()

func load_settings() -> void:
	var c := ConfigFile.new()
	if c.load(preload("res://fps/v59/screens/loader.gd").user_path("fps_settings.cfg"))==OK:
		sensitivity = c.get_value("controls","sensitivity",sensitivity)
		invert = c.get_value("controls","invert",invert)
		invert_air_v66 = c.get_value("controls","invert_air_v66",invert_air_v66)   # V66 BFFLIGHT
		load("res://fps/v66/heli2/heli2.gd").load_from(c)   # V66 HELI2 (#87): the old-scheme option
		load("res://fps/v66/yawmouse/yawmouse.gd").load_from(c)   # V66 YAWMOUSE (#80): load
		motion_setting = clampi(int(c.get_value("controls","motion",motion_setting)), 0, 2)   # crash fixes 1.2: clamped; the heli2 line above was loaded twice
		fx_quality = c.get_value("effects","detail",fx_quality)
		var v_in = c.get_value("audio","volumes",volumes)
		if v_in is Dictionary:
			volumes = v_in

func save_settings() -> void:
	var c := ConfigFile.new()
	c.set_value("controls","sensitivity",sensitivity)
	c.set_value("controls","invert",invert)
	if load("res://fps/v66/bfflight/loader.gd").flag("bfinvert_v66"):   # V66 BFFLIGHT: the key is written only with the switch on (off = V65's file)
		c.set_value("controls","invert_air_v66",invert_air_v66)
	load("res://fps/v66/heli2/heli2.gd").save_into(c)   # V66 HELI2 (#87)
	load("res://fps/v66/yawmouse/yawmouse.gd").save_into(c)   # V66 YAWMOUSE (#80): save
	c.set_value("controls","motion",clampi(int(motion_setting), 0, 2))   # crash fixes 1.2 (the heli2 line above was saved twice)
	c.set_value("effects","detail",fx_quality)
	c.set_value("audio","volumes",volumes)
	load("res://fps/systems/safe_cfg.gd").save(c, preload("res://fps/v59/screens/loader.gd").user_path("fps_settings.cfg"))   # crash fixes 1.2: tmp + rename


# V59 ESCMENU BEGIN (escmenu_v59): R23 has no menu of its own any more (its pause panel never shows). It tells the one Esc menu what it needs.
var _provider_v59: Callable = Callable()


func _register_v59() -> void:
	if not PointerV59.L.on():
		return
	load("res://fps/v59/escmenu/body_settings.gd").demo = self   # the Settings page's look / motion rows act on this body
	_provider_v59 = func() -> int: return Input.MOUSE_MODE_VISIBLE if (paused or qa_mode) else Input.MOUSE_MODE_CAPTURED   # where the pointer goes when no menu owns it
	PointerV59.base_provider = _provider_v59
	load("res://client/hud/esc_menu.gd").body_hook_v59 = Callable(self, "_esc_hook_v59")
	tree_exiting.connect(_unregister_v59)
	if not merged and not qa_mode:
		_esc_v59.call_deferred()   # on its own R23 starts paused: the menu's RESUME is what "Resume / enter demo" was


func _unregister_v59() -> void:
	var bs = load("res://fps/v59/escmenu/body_settings.gd")
	if bs.demo == self:
		bs.demo = null
	if PointerV59.base_provider == _provider_v59:
		PointerV59.base_provider = Callable()
	var em = load("res://client/hud/esc_menu.gd")
	if em.body_hook_v59.get_object() == self:
		em.body_hook_v59 = Callable()
	load("res://fps/v66/quitclear/loader.gd").release_host(self)   # V66 QUITCRASH (quitclear_v66): the menu's host holds this body's lambdas; they must go with the body (else the 0xC0000005 at quit)


func _esc_hook_v59(opening: bool) -> void:
	if opening:
		cancel_inputs()   # the menu eats the key-ups: nothing stays held (a walk, a fire, a throttle)


func _esc_v59() -> void:
	if not is_inside_tree():
		return
	load("res://client/hud/esc_menu.gd").request_v59(self, {"node": self, "name": "R23 body", "pause_keys": false,
		"pause_get": func() -> bool: return false, "pause_set": func(v: bool) -> void: set_paused(v), "route": func() -> void: close_demo()})
# V59 ESCMENU END


## DESERTMAP (desertgame_v66): true once an empty craft or vehicle (no player, no crew) has been ticked still for 90 ticks in a row (it has landed and settled); anyone seated, or any motion, starts the count again
func _desert_idle_v66(v) -> bool:
	if load("res://fps/v66/elephantdeploy/deploy.gd").owns(v) and load("res://fps/v66/elephantdeploy/deploy.gd").state(v) != "stowed":   # J-90 r4 ELEPHANTAA: a deployed Elephant keeps ticking (deploy state, spawns, AA seat)
		return false   # J-90 r4 ELEPHANTAA
	if v.has_meta("cr66") and String((v.get_meta("cr66") as Dictionary).get("state", "ok")) == "disabled":   # V66 CRASH: a disabled craft is always ticked (it glides down and touches down even when empty and parked)
		v.set_meta("desert_still_v66", 0)
		return false
	if v == rover or v == possession.seat or bool(v.get("occupied")) or v.get("crew_v58") != null:
		v.set_meta("desert_still_v66", 0)
		return false
	if v.has_meta("desert_far_v66") and bool(v.get_meta("desert_far_v66")):   # DESERTMAP: an empty craft or vehicle more than 1.5 km from the player is not ticked at all (fps/v66/desert/desert_game_node.gd sets it every 2 s; measured: the Lich at the fly-in site cost 45 ms a tick and one 1.4 s tick right after play started)
		return true
	var vel = v.get("linear_velocity") if v is RigidBody3D else v.get("velocity")
	if vel != null and (vel as Vector3).length() >= 0.05:
		v.set_meta("desert_still_v66", 0)   # bumped, hit or rolling: it is ticked again until it settles
		return false
	if v.has_method("support_count") and not bool(v.get("landed")) and int(v.get_meta("desert_settle_v66", 0)) < 600 and not load("res://fps/v66/craftw1/loader.gd").hover(String(v.get("actor_id"))):   # (a hover craft never lands on gear: not held)   # a craft is ticked until it has landed on its gear (its landed / supports / parked state are worked out in its own update: skipped from the start, the Longsword stayed 'flight' with no supports and refused boarding, crash lane 27 Nov); one that never lands (a hover craft) stops being held after 10 s
		v.set_meta("desert_settle_v66", int(v.get_meta("desert_settle_v66", 0)) + 1)
		v.set_meta("desert_still_v66", 0)
		return false
	var n: int = int(v.get_meta("desert_still_v66", 0))
	if n >= 90:
		return true
	v.set_meta("desert_still_v66", n + 1)
	return false
