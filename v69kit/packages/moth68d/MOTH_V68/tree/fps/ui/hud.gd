extends CanvasLayer
const V58 := preload("res://fps/v58/loader.gd")   # V58 CRAFT: esc_seated_v58, sabre_title_v58
const KeymapV572 := preload("res://fps/v572/keymap.gd")   # V57_2 INPUT (keymap_v572): the dev camera key and the hints
var game: Node
var panel: PanelContainer
var hud: Label
var prompt: Label
var seat_prompt_v66 = null   ## V66 SEATPROMPT: the Halo-style seat line (null with seatprompt_v66 off)
var message: Label
var cross: Label
var minimap: Control
var health_bar: ProgressBar
var hurt_overlay: ColorRect
var starts: OptionButton
var status_v58: Label   # V58 CRAFT (esc_seated_v58, R-P572-2): what the last menu button did, in the menu itself (the HUD message is hidden while paused)
var tuning_open := false
var tuner: PanelContainer
const ThemeV58 := preload("res://fps/ui/hud_theme_v58.gd")   # V58 HUDKEYS (hud_theme_v58): the HUD in the game's own theme
const FpsV58 := preload("res://fps/v58/loader.gd")
const HelpKeysV58 := preload("res://fps/v58/helpkeys_v58.gd")   # V58 FIXOWED: the V58 rows of the help box
const MergedCfg := preload("res://fps/bridge/merged_cfg.gd")
const ScreensV581 := preload("res://fps/v581/screens/loader.gd")   # V58_1 SCREENS (screens_v581)
# V59 SCREENS BEGIN
const ScreensV59 := preload("res://fps/v59/screens/loader.gd")   # V59 SCREENS (screens_v59)
# V59 SCREENS END
const HelpV581 := preload("res://fps/v581/screens/help.gd")
const LevelMenuV58 := preload("res://fps/v58/level_menu_v58.gd")   # V58 ESCMENU
const StyleV58 := preload("res://client/hud/style.gd")
var plate = null                    # V58: the themed in-play HUD (a Control), null with hud_theme_v58 off
var themed := false
var title_label: Label
var subtitle_label: Label
func open_tuning() -> void:
	tuning_open = true
	panel.visible = false
	var id: String = game.possession.seat.tuning.get("tuner_id",game.possession.seat.tuning.get("id","rover")) if game.possession.seat!=null and game.possession.seat.kind!="TURRET" else tuner.selected_id
	tuner.select_id(id)
	tuner.visible = true
func label_text(parent: Node, text: String, size: int = 18) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size",size)
	parent.add_child(l)
	return l
func button(parent: Node, text: String, callback: Callable) -> void:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size.y = 32
	b.pressed.connect(callback)
	parent.add_child(b)
func setup(g: Node) -> void:
	game = g
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	themed = FpsV58.flag("hud_theme_v58")
	if themed:
		root.theme = ThemeV58.make_theme()   # V58 HUDKEYS: every Button, Label, slider and menu below inherits the game's tokens
	add_child(root)
	root.size = game.get_viewport().get_visible_rect().size
	game.get_viewport().size_changed.connect(func(): root.size = game.get_viewport().get_visible_rect().size)
	hurt_overlay = ColorRect.new()
	hurt_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	hurt_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hurt_overlay.color = Color(StyleV58.FPS_HIT_HEAD,0.0) if themed else Color(0.7,0.05,0.02,0)
	root.add_child(hurt_overlay)
	minimap = load("res://fps/ui/minimap.gd").new()
	minimap.game = game
	minimap.clip_contents = true
	root.add_child(minimap)
	if load("res://fps/v58/objective_v58.gd").hold_on():   # V58 MAPSPIRIT (hold_point_v58): the hold point's strip at the top centre (drawn only in the Spirit hangar)
		root.add_child(load("res://fps/v58/objective_hud_v58.gd").new(game))
	elif load("res://fps/v59/mapb/loader.gd").objectives_on():   # V59 MAPB (objectives_v59): no hold point; the same strip points at the nearest live objective (the node keeps the hold strip's name for the layout code beside it)
		root.add_child(load("res://fps/v59/mapb/hud.gd").new(game))
	load("res://fps/v58/night_overlay_v58.gd").attach(root)   # V58 SCRIPT: the night's beat and the admiral's written lines (only on the "The night, start to finish" Tests row)
	if load("res://fps/merge02/hangar_v572.gd").on("hitmark_v572"):   # V57_2 HANGAR B2: the hit marker at the crosshair
		root.add_child(load("res://fps/ui/hitmarker_v572.gd").new())
	health_bar = ProgressBar.new()
	health_bar.size = Vector2(240,18)
	health_bar.position = Vector2(27,root.size.y-150)
	health_bar.show_percentage = false
	health_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(health_bar)
	game.get_viewport().size_changed.connect(func():
		health_bar.position = Vector2(27,root.size.y-150)
		hud.position = Vector2(27,root.size.y-115)
		prompt.position = Vector2(root.size.x/2-260,root.size.y-165)
		cross.position = root.size/2-Vector2(7,16))
	var title := label_text(root,"SPIRIT OF FIRE   /   COMBINED OPERATIONS",23)
	title.position = Vector2(26,20)
	title_label = title
	if not themed:
		title.modulate = Color("e4d3a1")
	var subtitle := label_text(root,"PROJECT REACH   ·   R23 playable study   ·   Hangar / exterior / reactor",15)
	subtitle.position = Vector2(27,52)
	subtitle_label = subtitle
	panel = PanelContainer.new()
	panel.position = Vector2(26,90)
	panel.custom_minimum_size = Vector2(510,0)
	root.add_child(panel)
	var scroll := ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.custom_minimum_size = Vector2(510,minf(750,root.size.y-130))
	panel.add_child(scroll)
	game.get_viewport().size_changed.connect(func(): scroll.custom_minimum_size.y = minf(750,root.size.y-130))
	var margin := MarginContainer.new()
	for side in ["left","right","top","bottom"]:
		margin.add_theme_constant_override("margin_"+side,16)
	scroll.add_child(margin)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation",7)
	margin.add_child(box)
	label_text(box,"DECK OPERATIONS  /  PAUSED",22)
	if V58.flag("esc_seated_v58"):
		status_v58 = label_text(box,"",16)
		status_v58.modulate = StyleV58.V46_WARN if V58.flag("hud_theme_v58") else Color("ffe2a0")   # V58 lead (fold CRAFT x HUDKEYS): the theme's warn token, not a raw colour (HUDTHEME TH-TREE)
		status_v58.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		status_v58.custom_minimum_size.x = 470
	label_text(box,HelpKeysV58.body_text("Walk → drive → land → rifle → reactor\nWASD · Mouse · E use / board / exit · "+KeymapV572.dev_label()+" dev\nFoot: Shift sprint · Space jump · Ctrl crouch\nRover: W/S drive / reverse · Space brake\nPlane: Mouse pitch/yaw · W/S throttle · A/D roll\nSpace takeoff/land · Shift BOOST · Z/C yaw\nPelican: VTOL only in hangar · Space/Ctrl lift\nQ brake/level · F6 vehicle tuning\nGunnery chairs: E remote link · LMB fire · R reset\nBomber: hold LMB 2.5 s nuke · R rearm at home\nRifle: LMB fire · Hold RMB aim · R reload\nM map · F5 recover · F11 fullscreen · Esc / "+KeymapV572.pause_label()+" pause · F1-F4 speed"),16)   # V58 FIXOWED (help_keys_v58): the V58 keys under the V57_2 text
	button(box,"Resume / enter demo",func(): game.set_paused(false))
	button(box,"Vehicle tuning (F6)",func(): open_tuning())
	button(box,"Go to bomber pilot access",func():
		if game.go_to_bomber_access():
			game.set_paused(false))
	button(box,"Go to remote gunnery chairs",func():
		if game.reset_player("gunnery"):
			game.set_paused(false))
	starts = OptionButton.new()
	for id in game.review_starts:
		starts.add_item("C709 bomber / pilot access" if id=="longsword" else "Remote gunnery chairs" if id=="gunnery" else (load("res://fps/v66/names/names.gd").t(String(id).capitalize()) if load("res://fps/v66/names/names.gd").on() else id))   # MOTH_V68c (Claude1 9 Dec): the review-start list showed raw ids (banshee, space_banshee); with names on it shows the player name (Moth, Space Moth)
		starts.set_item_metadata(starts.item_count-1,id)
	box.add_child(starts)
	button(box,"Go to selected review start",func():
		var id: String = str(starts.get_item_metadata(starts.selected))
		var went: bool = game.go_to_bomber_access() if id=="longsword" else game.reset_player(id)
		if went and V58.flag("esc_seated_v58"):
			game.set_paused(false))   # V58 CRAFT: like the other Go to buttons, a start that worked closes the menu
	var row := HBoxContainer.new()
	box.add_child(row)
	button(row,"Reset rover",func(): game.reset_vehicle(game.rover))
	button(row,"Reset dropship",func(): game.reset_vehicle(game.dropship))
	button(row,"Reset targets",func():
		game.reset_targets()
		if V58.flag("esc_seated_v58"):
			game.possession.message = "Targets reset")   # V58 CRAFT: say so
	var sensitivity := HSlider.new()
	sensitivity.min_value = 0.0005
	sensitivity.max_value = 0.005
	sensitivity.step = 0.0001
	sensitivity.value = game.sensitivity
	label_text(box,"Mouse sensitivity",15)
	box.add_child(sensitivity)
	sensitivity.value_changed.connect(func(v: float): game.sensitivity = v; game.save_settings())
	var invert := CheckButton.new()
	invert.text = "Invert vertical look"
	invert.button_pressed = game.invert
	box.add_child(invert)
	invert.toggled.connect(func(v: bool): game.invert = v; game.save_settings())
	if load("res://fps/v66/bfflight/loader.gd").flag("bfinvert_v66"):   # V66 BFFLIGHT (bfinvert_v66, playtest #7): every aircraft, saved per player
		var invert_air := CheckButton.new()   # V66 BFFLIGHT
		invert_air.text = "Invert pitch (aircraft): pull back to climb"   # V66 BFFLIGHT
		invert_air.button_pressed = game.invert_air_v66   # V66 BFFLIGHT
		box.add_child(invert_air)   # V66 BFFLIGHT
		invert_air.toggled.connect(func(v: bool): game.invert_air_v66 = v; game.save_settings())   # V66 BFFLIGHT
	load("res://fps/v66/heli2/heli2.gd").option(box, game)   # V66 HELI2 (#87): "Old hover controls"
	load("res://fps/v66/yawmouse/yawmouse.gd").option(box, game)   # V66 YAWMOUSE (#80): option "Mouse X rolls (old jet controls)"
	load("res://fps/v66/heli2/heli2.gd").option(box, game)   # V66 HELI2 (#87): "Old hover controls"
	var motion := OptionButton.new()
	for text in ["Motion feedback: off","Motion feedback: reduced","Motion feedback: normal"]:
		motion.add_item(text)
	motion.select(game.motion_setting)
	box.add_child(motion)
	motion.item_selected.connect(func(i: int): game.motion_setting = i; game.apply_settings(); game.save_settings())
	var fx_detail := OptionButton.new()
	fx_detail.add_item("Effects detail: reduced")
	fx_detail.add_item("Effects detail: full")
	fx_detail.select(game.fx_quality)
	box.add_child(fx_detail)
	fx_detail.item_selected.connect(func(i: int): game.fx_quality=i;game.apply_settings();game.save_settings())
	for bus in ["Master","Effects","Ambience"]:
		label_text(box,bus+" volume",14)
		var volume := HSlider.new()
		volume.min_value = 0
		volume.max_value = 1
		volume.step = 0.05
		volume.value = game.volumes.get(bus,0.65)
		box.add_child(volume)
		volume.value_changed.connect(func(v: float): game.set_volume(bus,v))
	var guides := CheckButton.new()
	guides.text = "Route guides / scale grid"
	box.add_child(guides)
	guides.toggled.connect(func(v: bool): game.world.grid_root.visible=v; game.world.guide_root.visible=v)
	button(box,LevelMenuV58.body_quit_label(game),func(): LevelMenuV58.body_quit(game))   # V58 ESCMENU (esc_menu_levels_v58, R-V58-P-5): in the strategy game this exits to the main menu, never the desktop; off = "Quit"
	tuner = load("res://fps/ui/vehicle_tuner.gd").new()
	root.add_child(tuner)
	tuner.setup(game)
	tuner.visible = false
	load("res://fps/v64/feel/feel_bus.gd").attach(game, game.get("rifle"))   # V64 FEEL1: the feel system reads this game (no-op when off)
	hud = label_text(root,"",18)
	hud.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT)
	hud.position = Vector2(27,root.size.y-115)
	prompt = label_text(root,"",22)
	prompt.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	prompt.position = Vector2(root.size.x/2-260,root.size.y-165)
	if not themed:
		prompt.modulate = Color("ffe2a0")
	if load("res://fps/v66/seatprompt/seatprompt.gd").on():   # V66 SEATPROMPT (seatprompt_v66): "Press E to drive the Scorpion", bottom middle
		seat_prompt_v66 = load("res://fps/v66/seatprompt/seatprompt.gd").new()
		root.add_child(seat_prompt_v66)
		seat_prompt_v66.setup(game)
	if load("res://fps/v66/seatprompt/loader.gd").flag("playerbody_v66"):   # V66 PLAYERBODY: your legs and your shadow on foot (a Marine body standing in for the Spartan)
		var pb = load("res://fps/v66/seatprompt/playerbody.gd").new()
		game.add_child(pb)
		pb.setup(game)
	message = label_text(root,"",17)
	message.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)
	message.position = Vector2(root.size.x/2-260,80)
	cross = label_text(root,"+",23)
	cross.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	cross.position = root.size/2-Vector2(7,16)
	if themed:
		plate = ThemeV58.new()
		plate.name = "HudPlateV58"
		plate.clock_fn = Callable(self,"_world_clock") if FpsV58.flag("hud_clock_v58") else Callable()
		root.add_child(plate)
		root.move_child(plate,1)   # above the hurt flash, under the minimap, the tuner and the hit marker
func _world_clock() -> Dictionary:
	if MergedCfg.world_clock.is_valid():
		return MergedCfg.world_clock.call()
	return {"live":false}
func update() -> void:
	var mode: String = game.possession.mode
	hud.position.y = get_viewport().get_visible_rect().size.y-(145 if mode=="DROPSHIP" else 115)
	var details := "WASD move · Shift sprint · Space jump · Ctrl crouch · E use\nLMB fire · RMB aim · R reload · M map · "+KeymapV572.dev_label()+" dev · Esc settings · "+KeymapV572.pause_label()+" pause"
	if themed and KeymapV572.v58():
		details += " · F1-F4 speed"
	if InputMap.has_action("spot_v64"):   # V64 FEEL2S (spot_v64): the spot key on the one on-foot key line (Rule 8), its live binding
		details += " · %s spot" % HelpKeysV58.key_label("spot_v64")   # V64 FEEL2S
	if mode == "ROVER" and game.possession.seat != null and game.possession.seat.has_method("hud_line"):
		details = game.possession.seat.hud_line()   # V58 VEHICLES: Mongoose / Ghost read their own speed, seat and guns
	elif mode == "ROVER":
		details = "%.1f km/h  ·  %s\nW/S throttle / brake / reverse · A/D steer · Space handbrake · E exit" % [game.rover.linear_velocity.length()*3.6,("DRIFT %+.0f°"%game.rover.drift_angle) if absf(game.rover.drift_angle)>8 and game.rover.linear_velocity.length()>8 else "BRAKING" if game.rover.brake>3 else "DRIVE"]
		var hog_v58 = game.rover.hog   # V58 ANIMVEH: the Warthog's other seats
		if hog_v58 != null and hog_v58.role == "gunner":
			details = "WARTHOG · GUNNER · chaingun %s · Mouse aim (the gun follows the cross) · Hold LMB fire (spin-up) · HEAT %d%%%s · E leave" % ["READY" if hog_v58.spin>=0.65 else "SPINNING" if hog_v58.spin>0.05 else "idle",int(hog_v58.heat*100),"  OVERHEAT" if hog_v58.overheated else ""]
		elif hog_v58 != null and hog_v58.role == "passenger":
			details = "WARTHOG · PASSENGER · Mouse look · E leave (the driver's seat is free: leave, then board it)"
	elif mode == "DROPSHIP":
		var craft: PhysicsBody3D = game.possession.seat
		var boost: String = "BOOST %.0f%%"%(craft.boost_charge*100) if craft.boost_active else "CHARGE %.0f%%"%(craft.boost_charge*100) if craft.tuning.boostEnabled else "BOOST OFF"
		if not craft.boost_ready and craft.tuning.boostEnabled:
			boost = "RELEASE SHIFT / %.0f%%"%(craft.boost_charge*100) if craft.boost_charge>0.35 else "RECHARGING %.0f%%"%(craft.boost_charge*100)
		var control_hint: String = "W/S throttle · A/D roll · Mouse pitch/yaw · Z/C yaw · Space takeoff/land" if craft.plane_mode() else "VTOL · W/S nose · A/D strafe · Space/Ctrl vertical · Z/C yaw"
		if KeymapV572.v58():
			control_hint += " · V camera · MMB lock target"   # V58 HUDKEYS: the keys lane AIM binds (reserved here, G7 / G6)
		if craft.actor_id=="pelican" and load("res://fps/v58/carry_v58.gd").on():
			control_hint += " · X cargo hook"   # V58 ANIMVEH
		var ffl_v65 = load("res://fps/v65/flyfeel/loader.gd")   # V65 FLYFEEL: the handling A/B key on the key line (a craft with a profile only)
		if craft.plane_mode() and ffl_v65.enabled() and ffl_v65.name_for(String(craft.actor_id)) != "":control_hint += " · / handling: %s" % ("NEW" if ffl_v65.on() else "V64")   # V65 FLYFEEL
		if craft.get("dropmode_v65") != null:
			control_hint = craft.dropmode_v65.hint(control_hint)   # V65 DROPMODE: the mode word and the toggle key
		details = "%s · %.1f m/s · %s\n%s\n%s\nShift boost · Q brake/level · E exit landed · F6 tune" % [craft.display_name.replace(" / pilot",""),craft.velocity.length(),boost,game.exterior.route_status(craft.position),control_hint]
		if craft.plane_mode():
			details += "\nTHROTTLE %.0f%% · %s · %s"%[craft.throttle*100,craft.flight_state.to_upper(),craft.flight_message]
		details += load("res://fps/v66/enginedmg/engines.gd").hud_line(craft)   # V66 ENGDMG (enginedmg_v66): the engines, the cockpit armour, the repair; "" when off
	elif mode == "TURRET":
		details = "REMOTE GUNNERY · "+game.possession.seat.display_name+"\nMouse aim · Hold LMB fire · R reset hulls · E leave chair · "+KeymapV572.dev_label()+" inspect"+(" · Wheel zoom · MMB lock target" if KeymapV572.v58() else "")
	elif mode == "DEV":
		if load("res://fps/v60/fix1/loader.gd").on():     # V60 FIX1 (fix1_v60, chk-squad card 3): the % takes the speed alone (it bound to the last literal: "not all arguments converted", a SCRIPT ERROR every frame of F7 fly since V59)
			details = ("NOCLIP · %.0f m/s · Shift ×3 · Wheel speed\nWASD fly · Space/Ctrl vertical · " % game.dev.speed)+KeymapV572.dev_label()+" safe return · Esc named teleports"
		else:
			details = "NOCLIP · %.0f m/s · Shift ×3 · Wheel speed\nWASD fly · Space/Ctrl vertical · "+KeymapV572.dev_label()+" safe return · Esc named teleports" % game.dev.speed
	elif game.rifle != null:
		details += "\nRIFLE  %02d / %03d   %s   |   Targets %d" % [game.rifle.ammo,game.rifle.reserve,game.rifle.hud_note(),game.rifle.hits]   # V58 SMP2: RELOADING where it always said it, and the other named states of the weapon machine (SWAPPING, THROWING, VENTING)
	health_bar.value = game.vitals.health
	health_bar.visible = not game.paused and mode=="ON_FOOT"
	hurt_overlay.color.a = game.vitals.hurt_left*0.28 if not game.paused else 0.0
	if load("res://fps/v64/feel/feel_bus.gd").live():   # V64 FEEL1 phase B: the spec drops "the old red hurt flash" (this full-screen red on the player); the feel arc and edge glow show the hit
		hurt_overlay.color.a = 0.0
	if mode=="ON_FOOT":
		details += "   |   HEALTH %d"%ceili(game.vitals.health)
	var combat_status: String = game.combat.status_text()
	if not combat_status.is_empty():
		details += "\n"+combat_status
	var title_v58: String = game.possession.seat.hud_title() if mode=="DROPSHIP" and game.possession.seat!=null and game.possession.seat.has_method("hud_title") else mode   # V58 CRAFT (sabre_title_v58): FIGHTER / BOMBER, not DROPSHIP
	if mode == "ROVER" and game.possession.seat != null and game.possession.seat.has_method("plate_title"):
		title_v58 = game.possession.seat.plate_title()   # V58 VEH2 (veh2_plate_v58): the plate names the vehicle you sit in (the Warthog's still says ROVER)
	hud.text = ("PAUSED / " if game.paused else "")+title_v58+"\n"+details
	hud.position.y = get_viewport().get_visible_rect().size.y-hud.get_minimum_size().y-20
	prompt.position.y = hud.position.y-42 if mode in ["DROPSHIP","TURRET"] else get_viewport().get_visible_rect().size.y-165
	hud.visible = not game.paused
	panel.visible = game.paused and not tuning_open and not preload("res://fps/v59/escmenu/loader.gd").on()   # V59 ESCMENU: the body's pause panel never shows; the one Esc menu is the menu
	if status_v58 != null:   # V58 CRAFT (esc_seated_v58)
		status_v58.text = game.possession.message
		status_v58.visible = game.paused and game.possession.message!=""
	message.visible = not game.paused
	prompt.text = game.interaction_prompt() if not game.paused else ""
	message.text = game.possession.message
	cross.text = "·" if game.rifle.aiming else "+"
	var hog_seat_v58 = game.possession.seat.get("hog") if mode=="ROVER" and game.possession.seat!=null and game.req_v58!=null else game.rover.hog   # V58 REQ1: a requisitioned Warthog's own gunner seat (game.rover's otherwise)
	var hog_gunner_v58: bool = mode=="ROVER" and hog_seat_v58!=null and hog_seat_v58.role=="gunner"   # V58 ANIMVEH: the Warthog gunner has a cross
	var veh_gun_v58: bool = mode=="ROVER" and game.possession.seat!=null and game.possession.seat.has_method("hud_line") and not game.possession.seat.guns.is_empty() and game.possession.seat.role=="driver"   # V58 VEHICLES: the Ghost, Scorpion and Wraith aim at the cross
	var cross_logic_on: bool = not game.paused and (mode in ["ON_FOOT","TURRET"] or hog_gunner_v58 or veh_gun_v58 or (mode=="DROPSHIP" and game.possession.seat.actor_id in load("res://fps/merge02/sabre_m02.gd").fighter_ids()))
	cross.visible = cross_logic_on
	if cross.visible and mode in ["TURRET","DROPSHIP"] and game.aim_v58 != null and game.aim_v58.flag("aim_point_v58"):
		cross.visible = false   # V58 AIM: the aim point (fps/ui/aim_v58.gd) replaces the projected cross
	if cross.visible and mode == "ON_FOOT" and game.rifle.ads != null and game.rifle.ads.scoped() and game.rifle.aim_blend > 0.9:
		cross.visible = false   # V58 ASTRAFPS: through a scope the lens reticle is the only aim mark
	cross.position = get_viewport().get_visible_rect().size/2-Vector2(7,16)
	if cross.visible and mode in ["TURRET","DROPSHIP"] and game.combat.links_ready:
		# Third-person cameras sit above the bore: project the real firing line.
		var bore: Transform3D = game.combat.turrets[game.possession.seat.slot].muzzle.global_transform if mode=="TURRET" else game.combat.aircraft_muzzle(game.possession.seat)
		var exclude: Array[RID] = []
		if mode=="DROPSHIP":exclude.append(game.possession.seat.get_rid())
		var end: Vector3 = bore.origin-bore.basis.z.normalized()*8000
		var hit: Dictionary = game.combat.ray(bore.origin,end,exclude)
		if not hit.is_empty():end=hit.position
		var camera: Camera3D = game.get_viewport().get_camera_3d()
		cross.visible = not camera.is_position_behind(end)
		if cross.visible:cross.position = camera.unproject_position(end)-Vector2(7,16)
	if plate != null:
		_sync_plate(mode,details,title_v58)   # V58 lead (fold CRAFT x HUDKEYS): the themed plate shows the craft title (FIGHTER / BOMBER), not DROPSHIP
	load("res://fps/v67/hudimp/hudimp.gd").hide_old(self, details)   # V67 HUDIMP H3 (hud_impeccable_v67): the old HUD nodes faded out; the key text goes behind [H] CONTROLS
func _sync_plate(mode: String,details: String,title: String = "") -> void:
	# V58 HUDKEYS (hud_theme_v58): the themed plate shows what the old Labels computed; the old Labels stay as data and are hidden.
	var ls := PackedStringArray()
	for ln in (HelpV581.lines_of(details) if ScreensV581.on() else details.split("
")):   # V58_1 SCREENS: split on the "\n" the lines are joined with; the old raw break was a CR LF in this file and matched nothing
		var t: String = ln
		if t.begins_with("RIFLE"):
			continue
		if t.contains("   |   HEALTH"):
			t = t.get_slice("   |   HEALTH",0)
		if t.strip_edges() != "":
			ls.append(t)
	plate.compass_rect = Rect2()
	if ScreensV581.on():   # V58_1 SCREENS: the objective compass strip's rectangle (the toast keeps clear of it)
		var oh = plate.get_parent().get_node_or_null("HoldPointHudV58") if plate.get_parent() != null else null
		if oh != null and "last_rect" in oh:
			plate.compass_rect = oh.last_rect
	# V59 SCREENS BEGIN: the compass strip keeps clear of the identity plate, the clock and the points chip (rectangles the plate drew last frame)
	if ScreensV59.on():
		var oh9 = plate.get_parent().get_node_or_null("HoldPointHudV58") if plate.get_parent() != null else null
		if oh9 != null and "avoid_v59" in oh9:
			oh9.avoid_v59 = [plate.rects.get("identity", Rect2()), plate.rects.get("clock", Rect2()), plate.rects.get("points_chip", Rect2())]
			if minimap != null and minimap.visible:
				oh9.avoid_v59.append(minimap.get_global_rect())
	# V59 SCREENS END
	plate.help_keys = PackedStringArray()
	if ScreensV581.on() and mode in HelpV581.VEHICLE_MODES:   # V58_1 SCREENS: a vehicle's keys are a list inside its panel
		var sp: Dictionary = HelpV581.split(ls)
		ls = sp["status"]
		plate.help_keys = sp["keys"]
	plate.mode = title if title != "" else mode   # V58 lead: title_v58 (sabre_title_v58) on the themed plate
	plate.paused = game.paused
	plate.lines = ls
	plate.health = float(game.vitals.health) if mode=="ON_FOOT" else -1.0
	plate.ammo_text = ("%02d / %03d"%[game.rifle.ammo,game.rifle.reserve]) if (game.rifle != null and mode=="ON_FOOT") else ""
	plate.ammo_note = game.rifle.hud_note() if game.rifle != null else ""   # V58 SMP2: the weapon machine's named state (RELOADING as before; SWAPPING, THROWING, VENTING)
	plate.prompt = "" if (seat_prompt_v66 != null and seat_prompt_v66.owns_prompt()) else prompt.text   # V66 SEATPROMPT: a seat's line is shown once, bottom middle
	plate.message = message.text
	plate.cross_on = cross.visible
	plate.cross_pos = cross.position+Vector2(7,16)
	plate.cross_aim = game.rifle != null and game.rifle.aiming
	plate.tuning_open = tuning_open
	plate.points_state = load("res://fps/points/points.gd").hud_state() if game.points_v58 != null else {}   # V58 POINTS
	plate.reserve_right = (minimap.size.x + 32.0) if (minimap != null and minimap.visible) else 0.0
	plate.queue_redraw()
	hud.visible = false
	prompt.visible = false
	message.visible = false
	cross.visible = false
	health_bar.visible = false
	title_label.visible = false
	subtitle_label.visible = false
