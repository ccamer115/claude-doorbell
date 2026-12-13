## DESERTMAP (desertgame_v66): the node demo_desert.gd adds to the game: the desert ground, tiles, light, parking, Covenant squads. Fiction.
extends Node3D

const Terrain := preload("res://sim/v66/desert/terrain.gd")
const RimParkV67 := preload("res://fps/v67/desertrim/rimpark.gd")   # V67S4e RIMPARK
const SurvPadV67 := preload("res://fps/v67/survpad/survpad.gd")   # V67S4e SURVCLEAR / SURVPAD (Costa 14:06Z)
const View := preload("res://fps/v66/desert/terrain_view.gd")
const Collide := preload("res://fps/v66/desert/terrain_collide.gd")
const Demo := preload("res://fps/v66/desert/demo_desert.gd")
const Loader := preload("res://sim/v66/desert/loader.gd")
const RockVaryV70 := preload("res://fps/v70/rockvary/rockvary.gd")   # V70 ROCKVARY (rockvary_v70, CRV17C M7)
const SpawnHitchV66 := preload("res://fps/v66/spawnhitch/spawnhitch.gd")   # SPAWNHITCH (spawnstagger_v66, unpausecap_v66): waves made one soldier at a time; the unpause catch-up capped
const DrawBudget := preload("res://fps/v66/desert/drawbudget.gd")
const LiveMerge := preload("res://fps/v66/drawmerge/livemerge.gd")   # J-95 livemerge_v66: a flown, driven or moving vehicle drawn as merged rigid groups
const DrawMerge := preload("res://fps/v66/desert/drawmerge.gd")   # desmerge_v66: rigid groups drawn as one mesh per material   # desdraw_v66: draw distances, shadow range, soldier cards
const DgTickV66 := preload("res://fps/v66/desert/dgtick.gd")   # DGTICK_V66 (J-127): far parked craft looked at every 6th tick
const WalkerMerge := preload("res://fps/v66/desert/walkermerge.gd")   # walkerfeet_v66 (experiment v66_walkerfeet)

var game: Node
var view: Node3D
var collide: Node3D
var cap := 48
var wave_t := 20.0
var waves := 0
var parked := 0
var gash_pts: Array = []
var gash_fog_y: Array = []


func setup(g: Node) -> void:
	game = g
	load("res://fps/v70/fps3drec/fps3drec.gd").attach(self, g)   # FPS3DREC_V70 (fps3drec_v70, CRV17 item 14): the flight recorder reads this game (tick, build, seed, wave, events); off: returns null
	if load("res://fps/v67/crashobj/crashobj.gd").on():   # V67 CRASHOBJ v2: the J-32 furrow moves with the crash site, before the ground is drawn or collided
		load("res://fps/v67/crashobj/crashobj.gd").prepare()
	var setting := OS.get_environment("REACH_DESERT_SOLDIERS").to_lower()
	cap = int(Demo.CAPS.get(setting, 48))
	if setting.is_valid_int():   # a number = that many soldiers (stress runs; the rows use the named settings)
		cap = clampi(int(setting), 4, 400)
	_hide_ship()
	load("res://fps/v69/loadledger/ledger.gd").mark("d: hide ship + light")
	_light()
	if Loader.flag("desstorm_v66"):   # DESSTORM (x_sandstorm_2026-11-28): the sandstorm, idle until the debug key F9 (fps/v66/desert/storm/storm_view.gd)
		add_child(load("res://fps/v66/desert/storm/storm_view.gd").new())
	view = View.new()
	add_child(view)
	collide = Collide.new()
	add_child(collide)
	load("res://fps/v69/loadledger/ledger.gd").mark("d: terrain view + collide")
	var shg_v66 = SpawnHitchV66.guard(game)   # SPAWNHITCH (unpausecap_v66): the unpause watcher (off: null)
	if shg_v66 != null:
		add_child(shg_v66)
	collide.watch(game.player)
	for v in game.vehicles:
		if v != null:
			collide.watch(v)
	if OS.get_environment("REACH_DESERT_ARM") == "noveh":   # profiling arm only
		for v in game.ground_vehicles().duplicate():
			game.remove_vehicle(v)
			v.queue_free()
	if OS.get_environment("REACH_DESERT_ARM") == "nocraft":   # profiling arm only
		for c in game.aircraft.duplicate():
			game.aircraft.erase(c)
			game.remove_vehicle(c)
			c.queue_free()
	_park()
	load("res://fps/v69/loadledger/ledger.gd").mark("d: park fleet")
	load("res://fps/v66/beetlefit/beetlefit.gd").attach(self, game)   # BEETLEFIT J-117 (beetlefit_v66): the Titan Beetle's collision fitted to its mesh (off: returns at once)
	load("res://fps/v66/gravlift/gravlift.gd").attach(self, game)   # GRAVLIFT #41 (gravlift_v66): a static lift column at the parked Scarab (off: returns at once)
	load("res://fps/v66/c1/edgereset.gd").attach(game)   # CLAUDE1 #47 (edgereset_v66): the battlefield warning on foot and in any vehicle, from the start
	for v in game.ground_vehicles():   # parked from the start (fps/systems/demo.gd's idle rule counts 90 still ticks): a ground vehicle is a rigid body, so if it is still falling or rolling its speed wakes it at once
		if v != null and String(v.get("vtype")) != "leg_walker":   # a walker stands itself on its legs in its own update (preset, the Locust and Scarab hung 1.2 m up: Costa's laptop playtest 27 Nov)
			v.set_meta("desert_still_v66", 90)
			load("res://fps/v66/c1/parksettle.gd").wake(v)   # CLAUDE1 #31 (parksettle_v66)
	for v in game.vehicles:   # a craft moves only in its own update, so it gets 15 ticks to settle first (from 0, all 35 vehicles and craft ran full updates for 90 ticks: a ~5 s freeze after the opening menu, 27 Nov)
		if v != null and v != game.rover and not game.is_ground_vehicle(v):
			v.set_meta("desert_still_v66", 75)
	_place_player()
	load("res://fps/v69/loadledger/ledger.gd").mark("d: place player")
	if game.get("soldiers") != null:
		game.soldiers.ensure_nav()   # the desert grids before the game's deferred first spawns
		load("res://fps/v69/loadledger/ledger.gd").mark("d: soldiers ensure_nav")
	collide.refresh()
	load("res://fps/v69/loadledger/ledger.gd").mark("d: collide.refresh")
	_gash_fog()
	load("res://fps/v69/loadledger/ledger.gd").mark("d: gash fog")
	if OS.get_environment("REACH_DESERT_ARM") != "norocks":   # REACH_DESERT_ARM: a profiling arm (norocks | nocity | nowaves), never set in play
		_rocks()
	load("res://fps/v69/loadledger/ledger.gd").mark("d: rocks")
	var cities = load("res://fps/v66/desert/cities.gd") if ResourceLoader.exists("res://fps/v66/desert/cities.gd") and OS.get_environment("REACH_DESERT_ARM") != "nocity" else null
	if cities != null:
		var pj: Dictionary = Loader.json("cover_plan.json")
		if not pj.is_empty():
			var all: Array = []
			for c in pj["layers"]["glass_city"]:
				all.append_array(c["buildings"])
			var holder := Node3D.new()
			holder.name = "Cities"
			add_child(holder)
			var cr: Dictionary = cities.build(holder, all)
			cr.erase("doors")
			cr.erase("kit_tris_by_piece")
			print("DESERTGAME cities ", cr)
			_occluders(all)
			_oases_and_wrecks(pj["layers"])
	load("res://fps/v69/loadledger/ledger.gd").mark("d: cities + occluders + oases")
	load("res://fps/v68/perf68/perf68_node.gd").attach.call_deferred(self, game)   # V68 B2/B3 shadowcut_v68 + visrange_v68 (off: nothing made)
	load("res://fps/v67/desertrim/rim_build.gd").attach(self)   # V67S4b DESERTRIM (desertrim_v67): the Rim's Gash bridges and neck spires (off: returns at once)
	load("res://fps/v69/loadledger/ledger.gd").mark("d: rim")
	print("DESERTGAME: on (parked %d, soldier cap %d)" % [parked, cap])
	if Loader.flag("desscale_v66"):   # desscale_v66: the 3D picture is drawn at most render_width_px wide and stretched to the window (the HUD stays sharp); the sun's shadow map halves.
		_apply_scale()   # Costa's laptop (2560x1600, 32 fps with 631 draw calls, 27 Nov): the window filled 2.8x the pixels the tower is timed at
		get_viewport().size_changed.connect(_apply_scale)
		RenderingServer.directional_shadow_atlas_set_size(int(Loader.value("shadow_map_px", 2048)), true)
	if Loader.flag("destick30_v66"):   # destick30_v66 EXPERIMENT (Costa 27 Nov, "Let's do it": the Empire at War idea): the world steps 30 times a second, not 60, and the engine draws each moving thing between its last two steps (physics interpolation). Judged on numbers only; default off.
		Engine.physics_ticks_per_second = 30
		Engine.max_physics_steps_per_frame = 4
		get_tree().physics_interpolation = true
		print("DESTICK30: on (30 ticks, interpolated)")
	elif load("res://fps/v66/bfflight/loader.gd").flag("bfinterp_v66"):   # V66 BFFLIGHT (bfinterp_v66, #4 Sabre jitter, CANDIDATE: cause modelled, not yet measured in game): 60 ticks, drawn between the last two (the 30-tick row's own path)
		get_tree().physics_interpolation = true
		print("BFINTERP: on (60 ticks, interpolated)")
	if DrawBudget.on():   # desdraw_v66: the hangar's requisition pads and terminals have no place on the desert (88 draw calls at some spots, city-merge lane 27 Nov)
		var rq = game.get("req_v58")
		if rq != null and is_instance_valid(rq):
			for rc in (rq as Node).get_children():
				if rc is Node3D and not (SurvPadV67.pad_on() and rc.name == "ReqPads"):   # V67S4e SURVPAD: the Anvil pads' outlines stay
					(rc as Node3D).visible = false
	if DrawBudget.on() and game.get("ui") != null and game.ui.get("minimap") != null:   # desdraw_v66: the full desert map on M
		var tm = load("res://fps/v66/desert/tacmap.gd").new()
		game.ui.minimap.get_parent().add_child(tm)
		tm.setup(game)
	load("res://fps/v69/loadledger/ledger.gd").mark("d: scale/tick/tacmap")
	var VehLot = load("res://fps/v66/desert/vehlot.gd")
	if VehLot.on() and Loader.flag("desmerge_v66"):   # vehlot_v66 (x_citymerge): parked vehicles one mesh per material per lot cell (fps/v66/desert/vehlot.gd)
		var lotn: Node3D = VehLot.new()
		lotn.name = "VehLot"
		lotn.game = game
		add_child(lotn)
	var VehCard = load("res://fps/v66/desert/vehcard.gd")
	if VehCard.on() and Loader.flag("desmerge_v66"):   # vehcard_v66 (x_citymerge): far parked vehicles as flat cards, all in one draw (fps/v66/desert/vehcard.gd)
		var cardn: Node3D = VehCard.new()
		cardn.name = "VehCard"
		cardn.game = game
		add_child(cardn)
	var VehParts = load("res://fps/v66/desert/vehparts.gd")
	if VehParts.on() and Loader.flag("desmerge_v66"):   # vehparts_v66 (x_citymerge): the moving parts desmerge leaves out, each piece's material nodes baked into one (fps/v66/desert/vehparts.gd)
		var partn: Node3D = VehParts.new()
		partn.name = "VehParts"
		partn.game = game
		add_child(partn)
	load("res://fps/v69/loadledger/ledger.gd").mark("d: vehlot/card/parts")
	var PelSite = load("res://fps/v66/desert/pelsite.gd")
	if PelSite.on():   # pelsite_v66: the Pelican crash site in its trench (J-06/J-13/J-32), built before the warm-up so its materials are warmed
		var ps: Node3D = PelSite.new()
		add_child(ps)
		ps.setup()
	load("res://fps/v69/loadledger/ledger.gd").mark("d: pelican site")
	var AnvilV66 = load("res://fps/v66/desert/anvil_layout.gd")   # #119 ANVIL (anvil_layout_v66 + anvilcoll_v66, J-22/J-34R; Claude2 5 Dec): Firebase Anvil's 10 buildings + R4 rings + the art's own collision
	if AnvilV66.on():
		var alv: Node3D = AnvilV66.new()
		add_child(alv)
		alv.setup(game)
	load("res://fps/v69/loadledger/ledger.gd").mark("d: anvil layout")
	load("res://fps/v69/hexgrid/hexgrid.gd").attach(self, game)   # V69 HEXGRID (hexgrid_v69): build hexes on the ground round you while the requisition menu is open (off: nothing made)
	var WallLine = load("res://fps/v66/desert/walline.gd")
	if WallLine.on():   # elephantdrop_v66: the Wall Kit line across Anvil's south side, the wide gate and the Elephant's wall drop (built before the warm-up so its materials are warmed too)
		var wl: Node3D = WallLine.new()
		add_child(wl)
		wl.setup(game)
	load("res://fps/v69/loadledger/ledger.gd").mark("d: hexgrid + wall line")
	if Loader.flag("crashrockwarm_v66"):   # crashrockwarm_v66 (crash lane 29 Nov: the first crash's flung-rock loads cost ~75 ms once a session): the three DFB-01 rocks
		var trw := Time.get_ticks_usec()   # are loaded here on the main thread and kept referenced (threaded loading gave RID errors in rifle.gd)
		for rn in ["dfb_rock_boulder_sail_R1", "dfb_rock_boulder_table_R1", "dfb_rock_boulder_cleat_R1"]:
			var rp := "res://assets/candidates/astra/dfb01_r1/%s.glb" % rn
			if ResourceLoader.exists(rp):
				crash_rocks.append(load(rp))
		print("CRASHROCKWARM: %d rocks held in %.1f ms" % [crash_rocks.size(), (Time.get_ticks_usec() - trw) / 1000.0])
	if Loader.flag("cpwarm_v66") or Loader.flag("crashwarm_v66"):   # (crashwarm_v66 rides the same deferred call) cpwarm_v66 (vehicle sweep lane 29 Nov: the first slide of a craft's 4-box ground stand-in cost ~100 ms in flight, a one-time contact set-up): made and slid once now, during the load
		_cp_warm.call_deferred()
	load("res://fps/v69/loadledger/ledger.gd").mark("d: crash rocks")
	load("res://fps/v67/survival/surv.gd").attach(self, game)   # J-126 SURVIVAL (survival_v67): the run clock, the wave table, the Spirit dropships, the endless heavy wave; built before the load screen and the warm-up (off: returns at once)
	load("res://fps/v69/loadledger/ledger.gd").mark("d: survival attach")
	var DesLoad = load("res://fps/v66/desert/desload.gd")
	if DesLoad.on():   # desload_v66: the game's one load screen covers the desert until its warm-ups and the parked fleet's bakes are done
		var dl: Node = DesLoad.new()
		add_child(dl)
		dl.setup(game, self)
	else:   # V67 FIRSTSHOT (firstshot_v67): no load screen (the headless dedicated server, or desload off): the first-shot warm runs on its own (off: returns at once)
		load("res://fps/v67/firstshot/firstshot.gd").serve(game)
	if Loader.flag("desuncap_v66"):   # desuncap_v66 (Costa 28 Nov: "I don't know if you're capping it at 60 ... don't add a cap for now"): no vsync, no frame cap on the desert
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
		Engine.max_fps = 0
	load("res://fps/v69/loadledger/ledger.gd").mark("d: load screen up")
	var Warm = load("res://fps/v66/desert/deswarm.gd")
	if Warm.on():   # deswarm_v66: every material drawn once while the opening menu is up (no first-sight shader builds in play)
		var warm: Node3D = Warm.new()
		warm.name = "DesWarm"
		add_child(warm)
		var roots: Array = [self, game.get("soldiers"), game.get("player"), game.get("fx")]
		roots.append_array(game.vehicles)
		warm.setup(game, roots)
	load("res://fps/v69/loadledger/ledger.gd").mark("d: deswarm setup")
	var DropInV67 = load("res://fps/v67/dropin/dropin.gd")
	if DropInV67.on():   # V67 DROPIN (dropin_v67 C1 cutscene, basedrop_v67 C2 base drop; data/v67/dropin.json): waits for the opening menu, then plays; last, so the base, the parked fleet and the warm-up are all in place
		DropInV67.start(game, self)
	var CrashObjV67 = load("res://fps/v67/crashobj/crashobj.gd")
	if CrashObjV67.on():   # V67 CRASHOBJ (crashobj_v67 C8; data/v67/crashobj.json): moves the crash site ~2 km toward the Spire, marker at 9:00, hold E to recover
		CrashObjV67.start(game, self)


## the plan's two big oases and the opening battle's wrecks, as stand-in shapes with real collision (no art yet: gap G-DES-ART)
func _oases_and_wrecks(layers: Dictionary) -> void:
	var water := StandardMaterial3D.new()
	water.albedo_color = Color(0.25, 0.52, 0.58)
	water.roughness = 0.1
	var trunk := StandardMaterial3D.new()
	trunk.albedo_color = Color(0.42, 0.33, 0.22)
	var leaf := StandardMaterial3D.new()
	leaf.albedo_color = Color(0.31, 0.45, 0.22)
	var hull_u := StandardMaterial3D.new()
	hull_u.albedo_color = Color(0.40, 0.43, 0.46)
	var hull_c := StandardMaterial3D.new()
	hull_c.albedo_color = Color(0.33, 0.24, 0.44)
	hull_c.metallic = 0.5
	for o in layers.get("oasis", []):
		var y := Terrain.height_at(float(o["x"]), float(o["z"]))
		var pond := MeshInstance3D.new()
		var cm := CylinderMesh.new()
		cm.top_radius = float(o["pond_r"])
		cm.bottom_radius = float(o["pond_r"])
		cm.height = 0.4
		pond.mesh = cm
		pond.material_override = water
		pond.position = Vector3(float(o["x"]), y + 0.15, float(o["z"]))
		add_child(pond)
		for pl in o["palms"]:
			var px := float(pl["x"]); var pz := float(pl["z"]); var ph := float(pl["h"])
			var py := Terrain.height_at(px, pz)
			var b := StaticBody3D.new()
			b.collision_layer = 1
			add_child(b)
			b.position = Vector3(px, py, pz)
			var t := MeshInstance3D.new()
			var tm := CylinderMesh.new()
			tm.top_radius = 0.18; tm.bottom_radius = 0.3; tm.height = ph
			t.mesh = tm; t.material_override = trunk; t.position = Vector3(0, ph * 0.5, 0)
			b.add_child(t)
			var c := MeshInstance3D.new()
			var cn := SphereMesh.new()
			cn.radius = 3.2; cn.height = 2.0
			c.mesh = cn; c.material_override = leaf; c.position = Vector3(0, ph, 0)
			b.add_child(c)
			var cs := CollisionShape3D.new()
			var cy := CylinderShape3D.new()
			cy.radius = 0.35; cy.height = ph
			cs.shape = cy; cs.position = Vector3(0, ph * 0.5, 0)
			b.add_child(cs)
			for gi in [t, c]:
				(gi as GeometryInstance3D).visibility_range_end = 2500.0
	for hk in layers.get("hulk", []):
		var cov := String(hk["name"]).contains("Covenant") or String(hk["name"]).contains("Phantom") or String(hk["name"]).contains("Wraith")
		var x := float(hk["x"]); var z := float(hk["z"])
		var L := float(hk["len"]); var H := float(hk["h"]); var W := float(hk["w"])
		var b2 := StaticBody3D.new()
		b2.collision_layer = 1
		add_child(b2)
		b2.position = Vector3(x, Terrain.height_at(x, z) + H * 0.3, z)
		b2.rotation = Vector3(0, float(hk["yaw"]), 0.12 if cov else 0.06)
		var m := MeshInstance3D.new()
		if cov:
			var sm := SphereMesh.new()
			sm.radius = 0.5; sm.height = 1.0
			m.mesh = sm
		else:
			m.mesh = BoxMesh.new()
		m.scale = Vector3(L, H, W)
		m.material_override = hull_c if cov else hull_u
		m.visibility_range_end = 6000.0
		b2.add_child(m)
		var cs2 := CollisionShape3D.new()
		var bx := BoxShape3D.new()
		bx.size = Vector3(L * (0.8 if cov else 1.0), H * 0.85, W * (0.8 if cov else 1.0))
		cs2.shape = bx
		b2.add_child(cs2)


## occlusion culling for the cities (the desert only: the viewport's switch is set here, the project setting is untouched): a box a little
## inside each standing building, so whole streets behind it are not drawn
func _occluders(buildings: Array) -> void:
	get_viewport().use_occlusion_culling = true
	var n := 0
	for b in buildings:
		if String(b.get("state", "")) == "collapsed" or int(b.get("standing", 0)) < 2:
			continue
		var h := float(b["standing"]) * 3.5
		var oc := OccluderInstance3D.new()
		var bo := BoxOccluder3D.new()
		bo.size = Vector3(float(b["w"]) * 0.85, h * 0.85, float(b["d"]) * 0.85)
		oc.occluder = bo
		add_child(oc)
		oc.global_position = Vector3(float(b["x"]), Terrain.height_at(float(b["x"]), float(b["z"])) + h * 0.45, float(b["z"]))
		oc.rotation.y = float(b["yaw"])
		n += 1
	print("DESERTGAME occluders ", n)


## the Spirit's hangar, its lamps and its exterior: hidden and lowered out of the way (the game's systems keep reading them)
func _hide_ship() -> void:
	for n in [game.world, game.exterior]:
		if n is Node3D:
			(n as Node3D).visible = false
			(n as Node3D).position.y -= Demo.DOWN
	for c in game.get_children():
		if c.get_script() != null and String(c.get_script().resource_path).ends_with("presentation.gd"):
			(c as Node3D).visible = false
			(c as Node3D).position.y -= Demo.DOWN
	if game.exterior != null and game.exterior.get("bounds") != null:
		game.exterior.bounds = AABB(Vector3(-8200, -800, -8200), Vector3(16400, 8000, 16400))   # the state guard's box: the whole desert and its sky
	load("res://fps/v68/shipcoll/shipcoll.gd").sync(game)   # V68 SHIPCOLL (shipcoll_v68): the hangar's door bodies go down with it (off: nothing)
	load("res://fps/v70/crv/hangarstrip13.gd").strip(game)   # CRV17B item 13 (crv13_hangarstrip): the hidden hangar lets go of its meshes/materials (off: nothing)


func _light() -> void:
	for we in game.find_children("*", "WorldEnvironment", true, false):
		(we as WorldEnvironment).environment = null
		(we as Node).queue_free()
	for dl in game.find_children("*", "DirectionalLight3D", true, false):
		(dl as Light3D).visible = false
	var env := WorldEnvironment.new()
	var e := Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = Color(0.74, 0.66, 0.54)
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color(0.75, 0.70, 0.62)
	e.ambient_light_energy = 0.32
	e.fog_enabled = true
	e.fog_light_color = Color(0.78, 0.68, 0.55)
	e.fog_density = 0.00018
	e.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	e.tonemap_white = 1.6
	if load("res://sim/v66/desert/loader.gd").flag("covlight_v66"):
		_sky_reflections(e)
	env.environment = e
	add_child(env)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-38, 140, 0)
	sun.light_energy = 0.85
	sun.light_color = Color(1.0, 0.93, 0.82)
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 600.0
	if DrawBudget.on():
		DrawBudget.sun(sun)   # desdraw_v66
	add_child(sun)
	var DesLight = load("res://fps/v66/desert/deslight.gd")
	if DesLight.on() or Loader.flag("desquiet_v66"):   # deslight_v66 (Costa 29 Nov): stop the r7 light manager pinning this sun at 0.12, the outdoor rig; desquiet_v66: the hidden ship's systems sleep and its hangar hum stops (fps/v66/desert/deslight.gd)
		var dl: Node = DesLight.new()
		add_child(dl)
		dl.setup(game, e, sun)


## covlight_v66 (Costa's laptop playtest 28 Nov: every Covenant vehicle draws nearly black). Cause: the Covenant paints are dark, glossy metal
## (base colour 0.01-0.14 linear, metallic 0.5-0.85, no textures: about a tenth of the UNSC paints' diffuse light) and the desert gave metal
## nothing to reflect (plain colour background, no sky, no probe), so all that was left was a dim diffuse term. This gives the metal a desert
## sky to reflect (dusty blue overhead, haze at the horizon, sand below) without changing the background, the ambient light or any art.
## The sky never moves: its reflection map is built once.
static func _sky_reflections(e: Environment) -> void:
	var sm := ProceduralSkyMaterial.new()
	sm.sky_top_color = Color(0.42, 0.55, 0.72)
	sm.sky_horizon_color = Color(0.80, 0.72, 0.60)
	sm.ground_horizon_color = Color(0.74, 0.66, 0.54)
	sm.ground_bottom_color = Color(0.56, 0.46, 0.34)
	sm.sun_angle_max = 30.0
	var sky := Sky.new()
	sky.sky_material = sm
	sky.radiance_size = Sky.RADIANCE_SIZE_128
	sky.process_mode = Sky.PROCESS_MODE_QUALITY
	e.sky = sky
	e.reflected_light_source = Environment.REFLECTION_SOURCE_SKY


## every vehicle in a motor-pool row south of the core, every craft on an air pad to the east (the craft lane's Wave 1 stands at x 70-120 stay clear)
func _park() -> void:
	var AnvilV66P = load("res://fps/v66/desert/anvil_layout.gd")
	var clear_v67: bool = AnvilV66P.on() and load("res://fps/v67/survival/surv.gd").on()   # #119 ANVIL + SURVIVAL (Costa OK'd a fresh start, Claude1 5 Dec 01:37Z): the parked vehicle rows are cleared (put away: hidden, no collision, not processed); craft stay
	if clear_v67:
		_clear_rows_v67()
	SurvPadV67.bind(self)
	SurvPadV67.clear(self, game)   # V67S4e SURVCLEAR (survclear_v67, Costa 14:06Z): every parked craft row put away at the survival start; off: 0, the craft stay
	var k := 0
	var big := 0
	for v in ([] if clear_v67 else [game.rover] + game.ground_vehicles()):   # #119: none with the rows cleared
		if v == null:
			continue
		var id := String(v.get("actor_id")) if v.get("actor_id") != null else ""
		if id.contains("scarab") or id.contains("locust") or id.contains("elephant"):
			_put(v, Vector3(-160.0 + float(big) * 70.0, 0, 260.0), PI)   # the walkers and the Elephant: their own row south of the motor pool, open sand ahead (+z)
			big += 1
			continue
		var x: float = -120.0 + float(k % 9) * 18.0 + AnvilV66P.park_shift().x   # #119 ANVIL: the motor pool block moves off the layout (values anvil_park_shift; 0 with the switch off)
		var z: float = 150.0 - float(k / 9) * 26.0 + AnvilV66P.park_shift().y
		_put(v, Vector3(x, 0, z), PI)   # yaw PI: the nose points +z (traced with real keys); rows step back toward the core so each row has open sand ahead
		k += 1
	k += big
	var a := 0
	for c in game.aircraft:
		if c == null or c.has_meta("survclear_v67"):   # V67S4e SURVCLEAR: a put-away craft stays away
			continue
		var tr = c.get("tuning")
		if tr is Dictionary and bool((tr as Dictionary).get("desert_stand_v66", false)):
			continue   # the craft lane's Wave 1 stands (Falcon, Hawk, Vulture at the pad; Gigas and Lich beyond the Gash)
		var x2 := 175.0 + float(a % 3) * 90.0   # 90 m apart: the Longsword is 64 x 75 m
		x2 = RimParkV67.air_x(a % 3, x2)   # V67S4e RIMPARK (desertrim_v67 on): the third column (x 355) stood on Rim slopes 4-8 m above the pad (Seraph / Space Banshee hulls in the ground, no gear support); it moves to the flat west pad. Off: unchanged
		var z2 := -60.0 - float(a / 3) * 90.0
		_put(c, Vector3(x2, 0, z2), PI * 0.5)
		a += 1
	parked = k + a

## #119 ANVIL + SURVIVAL: the motor pool's vehicles and walkers put away for the survival run (the base starts empty; craft stay on their pads/stands).
## Each one: parked far south-east under the sand line's reach, hidden, collision off, not processed. The put-back is anvil_layout_v66 off (force_v66) or survival_v67 off.
func _clear_rows_v67() -> void:
	var n := 0
	for v in [game.rover] + game.ground_vehicles():
		if v == null or not is_instance_valid(v):
			continue
		_put(v, Vector3(2400.0 + float(n % 10) * 30.0, 0, 2400.0 + float(n / 10) * 30.0), PI)
		(v as Node3D).visible = false
		if v is CollisionObject3D:
			(v as CollisionObject3D).collision_layer = 0
			(v as CollisionObject3D).collision_mask = 0
		v.process_mode = Node.PROCESS_MODE_DISABLED
		v.set_meta("rows_cleared_v67", true)
		n += 1
	print("ANVIL119: survival start, %d parked vehicles put away (rows cleared)" % n)


func _put(v: Node3D, at: Vector3, yaw: float) -> void:
	var gy := Terrain.height_at(at.x, at.z)
	var lift := 1.2 if v is VehicleBody3D else 0.6
	var gear = v.get("gear")
	if gear is Array and not (gear as Array).is_empty():   # a craft stands on its gear: its lowest gear point 5 cm over the ground (at 0.6 m the Longsword's gear rays, 0.48 m long, found no ground: no supports, never 'parked', boarding refused; crash lane 27 Nov)
		var lo := INF
		for gp in gear:
			lo = minf(lo, (gp as Vector3).y)
		lift = -lo + 0.05
		if Loader.flag("desrise_v66"):   # desrise_v66 (crash lane 27 Nov: the Longsword's takeoff dip is move_and_slide paying to push 30 hull pieces out of the ground): stand on the HIGHEST ground under the gear, gear points 0.30 m up (the gear rays reach 0.48 m below)
			var b := Basis(Vector3.UP, yaw)
			for gp in gear:
				var w: Vector3 = b * (gp as Vector3)
				gy = maxf(gy, Terrain.height_at(at.x + w.x, at.z + w.z))
			lift = -lo + 0.30
	gy = RimParkV67.ground(v, at.x, at.z, yaw, gy)   # V67S4e RIMPARK (desertrim_v67 on): the highest floor under the whole footprint (Seraph / Space Banshee hulls sat inside the Rim ground at x 355); off: gy unchanged
	var xf := Transform3D(Basis(Vector3.UP, yaw), Vector3(at.x, gy + lift, at.z))
	v.global_transform = xf
	if v.get("spawn_pose") != null:
		v.spawn_pose = xf
	if gear is Array and Loader.flag("desrise_v66"):
		v.set_meta("desrise_v66", true)   # the controller's takeoff rise goes straight up (one test_move, no slide)
	if gear is Array:   # Step 6d (12 Dec 2026): flight switches folded, no env, no data flag (craftproxy_v66)
		v.set_meta("craftproxy_v66", true)   # craftproxy_v66 (crash lane 28 Nov): in flight, rays above a clearance and a 4-box stand-in near the ground (the 30-piece hull cost 22 ms a tick near the height map)
	if v is RigidBody3D:
		(v as RigidBody3D).linear_velocity = Vector3.ZERO
		(v as RigidBody3D).angular_velocity = Vector3.ZERO
	if v.get("velocity") != null and not (v is RigidBody3D):
		v.set("velocity", Vector3.ZERO)
	v.reset_physics_interpolation()


func _place_player() -> void:
	var p := Demo.player_start()
	game.review_starts["demo"] = {"position": [p.x, p.y, p.z], "yaw": 0.0}
	game.player.global_position = p
	if game.player.get("last_safe") != null:
		game.player.last_safe = p
	game.player.velocity = Vector3.ZERO
	game.player.reset_physics_interpolation()


## Astra DFB-01 rocks from props.json (candidates): one MultiMesh per piece for the picture, box bodies only within 300 m of the player
## (re-chosen every 2 s), so 900 rocks cost a handful of draw calls
var rock_bodies: Dictionary = {}
var rock_grid: Dictionary = {}   ## 100 m buckets of rock_list indices (only the near buckets are looked at)
var rock_list: Array = []
var rock_t := 0.0
var _fps_t := 0.0
var _fps_label: Label = null
var _fix_i := 0   ## desmergefix_v66: the vehicle checked this tick


func _rocks() -> void:
	var pj: Dictionary = Loader.json("props.json")
	if pj.is_empty():
		return
	var by_mesh := {}
	for p in pj["props"]:
		if p["nav"] and String(p["mesh"]) != "":
			rock_list.append(p)
			var gk := Vector2i(int(floor(float(p["x"]) / 100.0)), int(floor(float(p["z"]) / 100.0)))
			if not rock_grid.has(gk):
				rock_grid[gk] = []
			rock_grid[gk].append(rock_list.size() - 1)
			if not by_mesh.has(p["mesh"]):
				by_mesh[p["mesh"]] = []
			by_mesh[p["mesh"]].append(p)
	for mesh_name in by_mesh:
		var path := "res://assets/candidates/astra/dfb01_r1/%s.glb" % mesh_name
		if not ResourceLoader.exists(path):
			continue
		var inst: Node = (load(path) as PackedScene).instantiate()
		var mis := inst.find_children("*", "MeshInstance3D", true, false)
		if mis.is_empty():
			inst.free()
			continue
		var src := mis[0] as MeshInstance3D
		if Loader.flag("rockcell_v66"):   # rockcell_v66 (x_citymerge): this rock kind in map cells with a draw range (_rock_cells)
			_rock_cells(src, by_mesh[mesh_name])
			inst.free()
			continue
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = src.mesh
		var rows: Array = by_mesh[mesh_name]
		mm.instance_count = rows.size()
		for i in rows.size():
			var r: Dictionary = rows[i]
			if RockVaryV70.on() or r.has("rv"):   # V70 RINGSHAPE: rv pieces too. V70 ROCKVARY (rockvary_v70, CRV17C M7): per-rock size, shape, tilt and sink; off: the line below as before
				mm.set_instance_transform(i, RockVaryV70.xform(r, Vector3.ZERO) * src.transform)
				continue
			mm.set_instance_transform(i, Transform3D(Basis(Vector3.UP, float(r["yaw"])), Vector3(float(r["x"]), float(r["y"]), float(r["z"]))) * src.transform)
		var mmi := MultiMeshInstance3D.new()
		mmi.multimesh = mm
		mmi.material_override = src.get_active_material(0)
		add_child(mmi)
		inst.free()


## rockcell_v66 (x_citymerge): one rock kind split into square cells (value rockcell_m), one MultiMesh per cell positioned at the
## cell's centre (instances cell-local), so the frustum and the draw range cull whole cells. Kinds whose longest side is under
## rock_small_m (the boulders) get a draw range of rock_small_end_m; the big outcrops and cliffs keep no range. Off: one
## MultiMesh per kind over the whole 12 km map, never culled.
func _rock_cells(src: MeshInstance3D, rows: Array) -> void:
	var cell := float(Loader.value("rockcell_m", 512.0))
	if OS.get_environment("CITYM_ROCKCELL") != "":   # measurement arm only (tests/v66desert/cityperf_arms.sh): the cell size swept
		cell = float(OS.get_environment("CITYM_ROCKCELL"))
	var ab := src.mesh.get_aabb()
	var small := maxf(ab.size.x, maxf(ab.size.y, ab.size.z)) < float(Loader.value("rock_small_m", 8.0))
	var cells := {}
	for r in rows:
		var k := Vector2i(floori(float(r["x"]) / cell), floori(float(r["z"]) / cell))
		if not cells.has(k):
			cells[k] = []
		cells[k].append(r)
	var keys := cells.keys()
	keys.sort()
	for k in keys:
		var org := Vector3((k.x + 0.5) * cell, 0.0, (k.y + 0.5) * cell)
		var list: Array = cells[k]
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = src.mesh
		mm.instance_count = list.size()
		for i in list.size():
			var r: Dictionary = list[i]
			if RockVaryV70.on() or r.has("rv"):   # V70 RINGSHAPE: rv pieces too. V70 ROCKVARY (rockvary_v70, CRV17C M7): same cell, the rock's own size, shape, tilt and sink; off: as before
				mm.set_instance_transform(i, RockVaryV70.xform(r, org) * src.transform)
				continue
			mm.set_instance_transform(i, Transform3D(Basis(Vector3.UP, float(r["yaw"])), Vector3(float(r["x"]), float(r["y"]), float(r["z"])) - org) * src.transform)
		var mmi := MultiMeshInstance3D.new()
		mmi.name = "RockCell_%s_%d_%d" % [String(src.mesh.resource_name).left(12), k.x, k.y]
		mmi.multimesh = mm
		mmi.material_override = src.get_active_material(0)
		mmi.position = org
		if small:
			mmi.visibility_range_end = float(Loader.value("rock_small_end_m", 900.0))
			mmi.visibility_range_end_margin = 50.0
		add_child(mmi)


func _rock_bodies() -> void:
	var p: Vector3 = game.player.global_position
	var want := {}
	var g0 := Vector2i(int(floor(p.x / 100.0)), int(floor(p.z / 100.0)))
	for gx in range(g0.x - 3, g0.x + 4):
		for gz in range(g0.y - 3, g0.y + 4):
			for i in rock_grid.get(Vector2i(gx, gz), []):
				var r: Dictionary = rock_list[i]
				if Vector2(float(r["x"]) - p.x, float(r["z"]) - p.z).length() < 300.0:
					want[i] = true
	for i in want:
		if not rock_bodies.has(i):
			var r: Dictionary = rock_list[i]
			var b := StaticBody3D.new()
			b.collision_layer = 1
			add_child(b)
			b.position = Vector3(float(r["x"]), float(r["y"]), float(r["z"]))
			b.rotation.y = float(r["yaw"])
			var rv70 := RockVaryV70.on() or r.has("rv")   # V70 RINGSHAPE: rv pieces too. V70 ROCKVARY (rockvary_v70, CRV17C M7): the body takes the drawn rock's yaw + tilt + sink, the shape its size
			if rv70:
				b.transform = RockVaryV70.body_xform(r)
			var rf68 = load("res://fps/v68/rockfit/rockfit.gd").shape_node(String(r["mesh"]))   # V68 ROCKFIT (rockfit_v68): the drawn rock's top, not one tall box (off: null)
			if rf68 != null:
				if rv70:
					RockVaryV70.fit_shape(r, rf68)
				b.add_child(rf68)
				rock_bodies[i] = b
				continue
			var cs := CollisionShape3D.new()
			var bx := BoxShape3D.new()
			var dm: Array = r["dim"]
			bx.size = Vector3(float(dm[0]) * 0.85, float(dm[1]), float(dm[2]) * 0.85)
			cs.shape = bx
			cs.position = Vector3(0, float(dm[1]) * 0.5, 0)
			if rv70:
				RockVaryV70.fit_shape(r, cs)
			b.add_child(cs)
			rock_bodies[i] = b
	for i in rock_bodies.keys():
		if not want.has(i):
			(rock_bodies[i] as Node).queue_free()
			rock_bodies.erase(i)


## the Gash: fog from halfway down; a body that falls under it is back at the firebase (no death screen yet)
func _gash_fog() -> void:
	var dm = load("res://fps/v66/desert/desert_map.gd")
	var tmp = dm.new()
	tmp.set("enabled", false)
	tmp._gash_fog()
	gash_pts = tmp.gash_pts
	gash_fog_y = tmp.gash_fog_y
	for c in tmp.get_children():
		tmp.remove_child(c)
		add_child(c)
	tmp.free()


func _physics_process(dt: float) -> void:
	if game == null:
		return
	load("res://fps/v66/drawmerge/manualinterp.gd").attach(game)   # J-110 L4 (manualinterp_v66): once; nothing with the switch off
	rock_t -= dt
	if rock_t <= 0.0:
		rock_t = 2.0
		_rock_bodies()
		load("res://fps/v68/shipcoll/shipcoll.gd").sync(game)   # V68 SHIPCOLL (shipcoll_v68): re-check every 2 s (off: nothing)
		var pp: Vector3 = game.player.global_position
		var far_m := float(Loader.value("far_vehicle_m", 1500.0))
		for fv in game.vehicles:   # far, empty craft and vehicles are not ticked (demo.gd's idle rule reads this)
			if fv != null and is_instance_valid(fv):
				fv.set_meta("desert_far_v66", Vector2(fv.global_position.x - pp.x, fv.global_position.z - pp.z).length() > far_m)
		if DrawBudget.on():   # desdraw_v66: every vehicle and craft once, every soldier's card (new arrivals, the dead)
			for v in game.vehicles:
				DrawBudget.vehicle(v)
			var d = game.get("soldiers")
			if d != null:
				for sd in d.soldiers:
					DrawBudget.soldier(sd)
		if Loader.flag("desmerge_v66"):   # desmerge_v66: shadows near only (every 2 s); the weapons lying on the ground drawn as one mesh each
			var d2 = game.get("soldiers")
			if d2 != null:
				for sd2 in d2.soldiers:
					if is_instance_valid(sd2):
						DrawMerge.soldier_shadow(sd2, get_viewport().get_camera_3d(), float(Loader.value("draw_soldier_shadow_m", 70.0)))
			for c in game.get_children():
				if String(c.name).begins_with("DropV58_") and c is Node3D and not c.has_meta("desmerge_gun_v66"):
					DrawMerge.gun(c)
					break   # one a pass: each is a bake
	if Loader.flag("desmerge_v66"):   # desmerge_v66: the bakes are spread out (one vehicle and two soldiers a tick): all at once froze the first seconds of play for ~7 s (friend-build probe, 27 Nov)
		var bakes_v := 1
		var bakes_s := 2
		var d4 = game.get("soldiers")
		if d4 != null:
			for sd4 in d4.soldiers:
				if bakes_s <= 0:
					break
				if not is_instance_valid(sd4) or sd4.has_meta("desflat_done_v66"):
					continue
				bakes_s -= 1
				sd4.set_meta("desflat_done_v66", true)
				if sd4.get("parts") != null and (sd4.parts as Dictionary).has("HandR"):   # his gun as one mesh
					DrawMerge.gun(sd4.parts["HandR"])
				for pm in sd4.find_children("*", "MeshInstance3D", true, false):   # each body part's colour surfaces as one (the parts still move on their own)
					if not pm.has_meta("desmerge_v66") and not pm.has_meta("desmerge_begin_v66") and not pm.has_meta("desdraw_card_v66"):
						DrawMerge.flat_part(pm)
		if DrawMerge.fix_on():   # desmergefix_v66: one merged vehicle a tick is checked for parts that moved since its bake (settled wheels, turrets, walker legs)
			var fl: Array = game.vehicles
			if not fl.is_empty():
				_fix_i = (_fix_i + 1) % fl.size()
				var fv = fl[_fix_i]
				if fv != null and is_instance_valid(fv) and not DgTickV66.skip_fix(fv, self) and DrawMerge.drifted(fv):   # DGTICK_V66 (J-127): a far craft's part walk on its due ticks only
					DrawMerge.rebake_later(fv)
		var lm_on := LiveMerge.on()   # J-95 livemerge_v66 (off = as it was)
		var lm_bakes := int(LiveMerge.L.value("bakes_per_tick", 1))
		var lm_seat = game.possession.seat if game.get("possession") != null else null
		for v in game.vehicles:   # a parked, empty vehicle or craft (the idle rule's count in fps/systems/demo.gd) is drawn as one merged mesh
			if v == null or not is_instance_valid(v):
				continue
			if WalkerMerge.hold(v, DrawMerge):   # walkerfeet_v66: a leg walker is baked only from a settled pose (switch off: never holds)
				if lm_on:
					LiveMerge.hide(v)
				continue
			if not DrawMerge.baked(v):   # baked ahead, one a tick, while nobody is in it (also during the opening menu)
				if bakes_v > 0 and not bool(v.get("occupied")) and v != game.possession.seat:
					bakes_v -= 1
					DrawMerge.prebake(v, float(Loader.value("draw_hull_end_m", 1500.0)))
				if lm_on:   # J-95: flown or driven (the parked merge never bakes an occupied vehicle): its rigid groups merged
					lm_bakes = LiveMerge.tick(v, lm_bakes, v == lm_seat, dt)
				continue
			if int(v.get_meta("desert_still_v66", 0)) >= 90:
				if DgTickV66.skip(v, self, game):   # DGTICK_V66 (J-127): a far parked craft with its bake shown is looked at every 6th tick
					continue
				if lm_on:   # J-95: the parked merge takes over (the parts go back first, so the two never hide the same part)
					LiveMerge.hide(v)
				DrawMerge.vehicle_merged(v, float(Loader.value("draw_hull_end_m", 1500.0)))
				DrawMerge.vehicle_shadow(v, get_viewport().get_camera_3d(), float(Loader.value("draw_parked_shadow_m", 90.0)))
			else:
				DrawMerge.vehicle_parts(v)
				if lm_on:   # J-95: moving and empty: merged rigid groups (after vehicle_parts put the parts back)
					lm_bakes = LiveMerge.tick(v, lm_bakes, v == lm_seat, dt)
	for v in game.vehicles:
		if v != null and not collide.watched.has(v):
			collide.watch(v)
	_check_lost()
	_waves(dt)
	if SpawnHitchV66.stagger_on():   # SPAWNHITCH: the queued wave soldiers, one at a time
		SpawnHitchV66.tick()
	if Loader.flag("desfps_v66"):   # desfps_v66: a small readout in the top-left corner (frame rate, draw calls, soldiers), twice a second
		_fps_t -= dt
		if _fps_t <= 0.0:
			_fps_t = 0.5
			if _fps_label == null:
				var cl := CanvasLayer.new()
				cl.layer = 120
				add_child(cl)
				_fps_label = Label.new()
				_fps_label.position = Vector2(12, 8)
				_fps_label.add_theme_font_size_override("font_size", 16)
				_fps_label.add_theme_color_override("font_color", Color(1, 1, 0.6))
				_fps_label.add_theme_color_override("font_outline_color", Color(0, 0, 0))
				_fps_label.add_theme_constant_override("outline_size", 4)
				cl.add_child(_fps_label)
			var d3 = game.get("soldiers")
			var alive := 0
			if d3 != null:
				for s3 in d3.soldiers:
					if is_instance_valid(s3) and s3.alive: alive += 1
			_fps_label.text = "%d fps   %d draw calls   %d soldiers" % [int(Engine.get_frames_per_second()), int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)), alive]


func _check_lost() -> void:
	var p: Vector3 = game.player.global_position
	var best := INF
	var fy := INF
	for i in gash_pts.size():
		var d := (gash_pts[i] as Vector2).distance_squared_to(Vector2(p.x, p.z))
		if d < best:
			best = d
			fy = gash_fog_y[i]
	if best < 2500.0 and p.y < fy - 1.5 and game.possession.mode == "ON_FOOT":
		_place_player()


## the Covenant: a squad of six walks in from 900-1,500 m every 45 s while the living soldiers stay under the setting's cap
func _waves(dt: float) -> void:
	if OS.get_environment("REACH_DESERT_ARM") == "nowaves":
		return
	if load("res://fps/v67/survival/surv.gd").on():   # J-126 SURVIVAL (survival_v67): the run's own waves replace the 45 s squads
		return
	var d = game.get("soldiers")
	if d == null or d.nav == null or d.nav.get("desert_v66") != true:
		return
	wave_t -= dt
	if wave_t > 0.0:
		return
	wave_t = 3.0 if OS.get_environment("REACH_DESERT_FILL") == "1" else 45.0   # FILL: the timing runs reach the soldier cap fast
	var alive := 0
	for s in d.soldiers:
		if is_instance_valid(s) and s.alive:
			alive += 1
	if alive + 6 > cap:
		return
	var ang := float(waves) * 2.399
	var r := 900.0 + float(waves % 4) * 200.0
	var at := Vector3(cos(ang) * r, 0, sin(ang) * r)
	var sid := "cov_wave_%d" % waves
	waves += 1
	for k in 6:
		var t: String = ["cov_elite", "cov_grunt", "cov_jackal", "cov_grunt", "cov_jackal", "cov_grunt"][k]
		var p := at + Vector3((k % 3) * 3.0, 0, (k / 3) * 3.0)
		if SpawnHitchV66.stagger_on():   # SPAWNHITCH (spawnstagger_v66): one soldier every stagger_ticks ticks, the leader first (off: all six now, as before)
			SpawnHitchV66.queue_soldier(d, t, "carbine" if t == "cov_jackal" else "plasma_rifle", p, 0.0, sid, k == 0, Vector3.ZERO)
		else:
			d.spawn(t, "carbine" if t == "cov_jackal" else "plasma_rifle", p, 0.0, sid, k == 0)
	if d.squads.has(sid):
		d.squads[sid].goal = Vector3(0, 0, 0)
	print("DESERTGAME wave %d from %s (%d alive)" % [waves, str(at.round()), alive + 6])


## desscale_v66: 3D at most render_width_px wide (bilinear up to the window); 1.0 on a window that is already that small
func _apply_scale() -> void:
	var vp := get_viewport()
	var w := float(vp.get_visible_rect().size.x)
	var win := float(DisplayServer.window_get_size().x)
	var target := float(Loader.value("render_width_px", 1600.0))
	var sc := clampf(target / maxf(1.0, maxf(w, win)), 0.5, 1.0)
	vp.scaling_3d_mode = Viewport.SCALING_3D_MODE_BILINEAR
	vp.scaling_3d_scale = sc
	print("DESSCALE window %d px, 3D at %.2f (%d px wide)" % [int(maxf(w, win)), sc, int(maxf(w, win) * sc)])


## cpwarm_v66: every craft that uses the craftproxy stand-in gets it made and slid once against the ground now, while the game loads (the first slide's
## one-time cost, ~100 ms measured by the vehicle sweep lane, is paid here instead of in flight). The craft itself does not move.
var cp_warm_ms := -1.0
var crash_rocks: Array = []   ## crashrockwarm_v66: the flung rocks' scenes, held for the session
func _cp_warm() -> void:
	await get_tree().physics_frame
	await get_tree().physics_frame
	var t0 := Time.get_ticks_usec()
	var n := 0
	var skipped: Array = []
	for c in (game.vehicles if Loader.flag("cpwarm_v66") else []):
		if c == null or not is_instance_valid(c) or not c.has_method("cp66_make") or not c.cp66_on():
			continue
		c.cp66_make()
		var p: CharacterBody3D = c.cp66_proxy
		if p == null:
			continue
		if not p.is_inside_tree() or not PhysicsServer3D.body_get_space(p.get_rid()).is_valid():   # V68 LANFIX (Claude2 7 Dec): a craft held out of the physics space (pooled / disabled) has no space yet: its slide was 11 get_space() errors at every load; warmed by its first real slide
			if OS.get_environment("REACH_CPWARM_SPACECHECK") != "off":   # gauge control only (the red): off = slide it anyway (the errors)
				skipped.append("%s(%s, tree %s, mode %d)" % [String(c.name), String(c.get("actor_id")), str(c.is_inside_tree()), int(c.process_mode)])
				continue
		p.global_transform = c.global_transform
		p.velocity = Vector3(0, -2.0, 0)
		p.move_and_slide()
		p.velocity = Vector3.ZERO
		p.global_transform = c.global_transform
		n += 1
	cp_warm_ms = (Time.get_ticks_usec() - t0) / 1000.0
	if Loader.flag("crashwarm_v66"):   # crashwarm_v66 (crash lane 29 Nov): the crash manager's caches filled under the load screen (first AirDmg.disable 310 -> 0.1 ms)
		print("CRASHWARM: crash manager warmed in %.1f ms" % float(load("res://fps/v66/crash/mgr.gd").warm(game)))
	print("CPWARM: %d craft stand-ins made and slid once in %.1f ms; %d held out of the physics space, not slid %s" % [n, cp_warm_ms, skipped.size(), str(skipped)])

