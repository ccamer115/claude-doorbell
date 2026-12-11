extends Node3D
const Recovery = preload("res://fps/systems/recovery.gd")
const Target = preload("res://fps/weapons/target.gd")
const Sights = preload("res://fps/weapons/sights_v58.gd")   # V58 WORLD
const V58BF = preload("res://fps/v58/loader.gd")   # V58 BODYFIX (hitmark_all_v58)
const SimEyeV64 = preload("res://fps/v64/detfix/simeye.gd")   # V64 DETFIX (simeye_v64): the shot leaves from the tick eye and the rest muzzle
var game: Node
var ammo := 30
var reserve := 180
var reload_left := 0.0
var cooldown := 0.0
var recoil := 0.0
var hits := 0
var shots := 0
var targets: Array[AnimatableBody3D] = []
var muzzle: Node3D
var flash: MeshInstance3D
var flash_left := 0.0
var effects: Array[Dictionary] = []
var viewmodel: Node3D
var last_hit := {}
var aiming := false
var aim_blend := 0.0
var muzzle_light: OmniLight3D
var feedback: Node3D
var look_sway := Vector2.ZERO
var visual_kick := 0.0
var reload_stage := 0
var magazine: Node3D
var magazine_home := Vector3.ZERO
var shot_event := 0
## V58 ARMS (lane ARMS, switches in data/v58/arms.json): the rifle node also carries the player's current gun. arms == null (or gun_mode false) = V57_2 exactly.
const ArmsGeom = preload("res://fps/v58/arms_geom.gd")
const VehFix := preload("res://fps/v58/vehfix_v58.gd")   # V58 VEHFIX: the shot-only layer of the hangar hulls
const VehDmg := preload("res://fps/v58/vehdmg_v58.gd")   # V58 VEHDMG: a round on a vehicle wears its hit points
const V58GF := preload("res://fps/v58/fixguns_v58.gd")   # V58 FIXGUNS: the switches
const V58CrewGF := preload("res://fps/v58/crew_v58.gd")   # V58 FIXGUNS (player_hull_v58): the closed-vehicle rule
const HitFeedV59 := preload("res://fps/v59/feela/hitfeed.gd")   # V59 FEELA HITFEED (the hit counter counts only a hit that did damage)
const FeelBusF1 := preload("res://fps/v64/feel/feel_bus.gd")   # V64 FEEL1
const RelClassR := preload("res://fps/v64/feel/reload_class.gd")   # V64 FEEL1 RELOADCLASS
const Heat2H := preload("res://fps/v64/vitals/heat.gd")   # V64 FEEL2H: heat guns and the quick-cool (heatcool_v64)
const GunsG := preload("res://fps/v64/guns/loader.gd")   # V64 GUNS
const AdsV58G := preload("res://fps/v58/ads_v58.gd")   # V64 GUNS
const GunAnimG := preload("res://fps/v64/guns/gun_anim.gd")   # V64 GUNS
var gun_node_g: Node3D = null   # V64 GUNS: the held final gun (its reload / fire animations)
var burst_left := 0   # V64 GUNS (brburst_v64): rounds still to come in this pull
var burst_follow := false   # V64 GUNS: the round being fired is a burst follow-up (no second fire sound)
var arms: Node = null                 ## the ARMS module (fps/v58/arms_v58.gd), attached after the actors are built
var gun_mode := false                 ## true once an Astra gun is the viewmodel (player_ar_astra_v58)
var wid := "assault_rifle"
var mag_max := 30
var cd_s := 0.115
var dmg := -1.0                       ## < 0: the director's player_rifle_vs_soldier.damage (V57_2)
var pellets := 1
var spread_deg := 0.0
var reload_total := 1.6
var hip_pos := Vector3(0.28,-0.29,-0.65)
var ads_pos: Vector3 = Sights.ADS_POS
var gun_holder: Node3D = null
var controller: Node3D = null
var controller_rest := Vector3.ZERO
var timeline: Array = []              ## Astra's keys for the controller (empty = no timeline, the old dip only)
var commit_s := -1.0
var reload_committed := false
var reload_events: Array = []         ## [{t, id, done}] sounds on the timeline's beats
var swap_left := 0.0                  ## > 0 while the gun is being swapped (the viewmodel dips and cannot fire)
var swap_dip := 0.0
var legacy_hidden: Array = []
var pellet_rng := RandomNumberGenerator.new()
var ads: Node = null                  # V58 ASTRAFPS: the ADS / lens / vent module (fps/v58/ads_v58.gd), attached by the ARMS node; null = wave-2 behaviour
var fpsfx: Node = null               # V58 ASTRAFPS: Astra's muzzle / tracer / impact carriers (fps/v58/fpsfx_v58.gd), bound to this gun's real shots; null = the old effects
var kick_scale := 1.0                 # V58 ASTRAFPS: a scoped gun kicks less so the lens never reaches the camera's near plane
## V58 SMP2 (weapon_sm_v58): the gun's state in the house shape, shared with the soldier's gun (fps/weapons/weapon_sm.gd). The timers above (cooldown, reload_left,
## swap_left, arms.throw_left) still decide WHEN; sm_state names WHERE the gun is and is written only by WSM.go() through wgo(). The state itself decides one thing:
## throw_gate_v58 (a throw blocks the shot and the reload). `aiming` and `swap_dip` are written only by set_aiming() / set_swap_dip() below.
const WSM = preload("res://fps/weapons/weapon_sm.gd")
var sm_state: StringName = &"ready"
var sm_state_t := 0.0
var sm_on := false
var sm_clock := 0.0                   ## sim seconds this rifle has been ticked: the machine's t (never the wall clock)

func add_look(yaw: float,pitch: float) -> void:
	look_sway += Vector2(yaw,pitch)*0.35
	look_sway = look_sway.limit_length(0.04)

func render_frame(dt: float) -> void:
	if not visible:
		return
	var strength: float = game.player.motion_strength
	look_sway *= exp(-14*dt)
	visual_kick = lerpf(visual_kick,recoil,1-exp(-70*dt))
	var local_move: Vector3 = game.player.basis.inverse()*game.player.velocity
	var walk: float = game.player.render_stride
	var bob_amount := minf(Vector2(local_move.x,local_move.z).length()/4.5,1.5) if game.player.is_on_floor() else 0.0
	viewmodel.position = Vector3(-look_sway.x-local_move.x*0.0015,sin(walk)*0.005*bob_amount-swap_dip,visual_kick*kick_scale)*strength   # V58 ARMS: swap_dip is 0 unless a swap is running
	viewmodel.rotation = Vector3(visual_kick*0.8*kick_scale+look_sway.y,-look_sway.x,local_move.x*-0.004)*strength
	if reload_left>0:
		var phase := reload_total-reload_left
		viewmodel.rotation.z -= sin(phase/reload_total*PI)*0.16
		viewmodel.position.y -= sin(phase/reload_total*PI)*0.07
		if controller!=null and not timeline.is_empty() and arms != null and arms.reloads_on():
			controller.position = controller_rest+ArmsGeom.sample(timeline,phase)   # V58 ARMS: Astra's reload timeline drives her controller node
		elif magazine!=null:
			magazine.position = magazine_home+Vector3(0,-sin(clampf((phase-0.15)/1.15,0,1)*PI)*0.19,0)
	elif controller!=null:
		controller.position = controller_rest
	elif magazine!=null:
		magazine.position = magazine_home

func setup(g: Node) -> void:
	game = g
	sm_on = WSM.on()   # V58 SMP2
	position = Vector3(0.28,-0.29,-0.65)
	viewmodel = load("res://fps/assets/models/rifle.glb").instantiate()
	add_child(viewmodel)
	feedback = load("res://fps/weapons/feedback.gd").new()
	game.add_child(feedback)
	feedback.setup(game)
	magazine = viewmodel.find_child("Magazine",true,false)
	if magazine!=null:
		magazine_home = magazine.position
	# Replace the solid study sight with an open rear notch and a narrow front post.
	var old_sight := viewmodel.find_child("TopSight",true,false)
	if old_sight is Node3D:
		old_sight.visible = false
	var front: Dictionary = Sights.front_post()   # V58 WORLD (sights_low_v58): the front post's top is below the aim point
	for p in [Vector3(-0.025,0.1925,0.08),Vector3(0.025,0.1925,0.08),front["pos"]]:
		var sight := MeshInstance3D.new()
		var shape := BoxMesh.new()
		shape.size = (front["size"] as Vector3) if p.z<0 else Vector3(0.008,0.075,0.018)
		sight.mesh = shape
		sight.material_override = game.world.material(Color("33464e"))
		viewmodel.add_child(sight)
		sight.position = p
	for side in [-1,1]:
		var sleeve := MeshInstance3D.new()
		var box := BoxMesh.new()
		box.size = Vector3(0.11,0.13,0.36)
		sleeve.mesh = box
		sleeve.position = Vector3(side*0.1,-0.16,0.12)
		sleeve.material_override = game.world.material(Color("293d38"))
		viewmodel.add_child(sleeve)
	muzzle = Node3D.new()
	muzzle.position = Vector3(0,0.02,-0.58)
	viewmodel.add_child(muzzle)
	flash = MeshInstance3D.new()
	var m := QuadMesh.new()
	m.size = Vector2(0.18,0.25)
	flash.mesh = m
	var flash_mat := StandardMaterial3D.new()
	flash_mat.albedo_texture = load("res://fps/assets/fx/rts/pd_muzzle.png")
	flash_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	flash_mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	flash_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	flash_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	flash.material_override = flash_mat
	muzzle.add_child(flash)
	flash.visible = false
	muzzle_light = OmniLight3D.new()
	muzzle_light.omni_range = 4
	muzzle_light.light_color = Color("ffd19a")
	muzzle_light.light_energy = 0
	muzzle.add_child(muzzle_light)
	for i in range(0 if load("res://fps/v59/onebuilder/loader.gd").r7_on() else 3):   # V61 SHIP-A (sof_r7_v61): the old map's three target plates are not built on r7 (CHK-SHIP-A C3)
		var target := Target.new()
		game.add_child(target)
		target.setup(game.world,Vector3(-98+i*8,1.85,-78),i==2)
		targets.append(target)

func cancel() -> void:
	reload_left = 0
	burst_left = 0   # V64 GUNS
	if gun_node_g != null:
		GunAnimG.rest(gun_node_g)   # V64 GUNS
	if ads != null:
		ads.vent_end()   # V58 ASTRAFPS
	recoil = 0
	visual_kick = 0
	look_sway = Vector2.ZERO
	if viewmodel!=null:
		viewmodel.transform = Transform3D.IDENTITY
	if magazine!=null:
		magazine.position = magazine_home
	if controller!=null:
		controller.position = controller_rest
	swap_left = 0.0
	set_swap_dip(0.0)
	set_aiming(false)
	if sm_on and sm_state != &"ready" and sm_state != &"firing":   # V58 SMP2 (not every tick: tick() cancels each frame while off foot)
		if _throw_running():
			# V58 SMP2 review fix 1: a pause, the shop, a death or a possession change cancels the hands but NOT the throw (arms keeps throw_left, as the base
			# does), so the gun stays `throwing` until arms' release or its off-foot abort ends it; a swap cut short by the cancel goes back to the throw.
			if sm_state == &"swapping":
				wgo(&"settle_throw", "cancel: the throw still runs")
		else:
			wgo(&"settle_hot" if cooldown > 0.0 else &"cancel", "cancel")
	flash_left = 0
	if muzzle_light!=null:
		muzzle_light.light_energy = 0
	if flash != null:
		flash.visible = false

func reload() -> bool:
	if Heat2H.on_reload(self):   # V64 FEEL2H: while a heat gun vents, R is the quick-cool try, never a normal reload
		return false
	if reload_left>0 or ammo==mag_max or reserve<=0 or game.paused or game.possession.mode!="ON_FOOT" or swap_left>0:
		return false
	if sm_on and WSM.blocks_reload(sm_state):   # V58 SMP2 (throw_gate_v58): no reload begins inside a throw (the gate's home is weapon_sm.gd)
		wgo(&"reload", "the throw blocks the reload")
		return false
	reload_left = reload_total
	reload_stage = 0
	reload_committed = false
	burst_left = 0   # V64 GUNS
	if gun_node_g != null:
		GunAnimG.play(gun_node_g, "reload", reload_total)   # V64 GUNS
	if ads != null and gun_mode:
		ads.vent_start()   # V58 ASTRAFPS: the plasma pistol's reload is venting only
	if sm_on:
		if sm_state == &"firing" and cooldown <= 0.0:
			wgo(&"cooled")
		wgo(&"reload_vent" if (ads != null and gun_mode and ads.vent_active) else &"reload")   # V58 SMP2
	for e in reload_events:
		e["done"] = false
	# CLICK BAN (Costa, 24 Nov 2026): no sound when R is pressed (it was the reload "mouse click" placeholder)
	return true

func resolve_shot(origin: Vector3, direction: Vector3, muzzle_position: Vector3) -> Dictionary:
	var space := get_world_3d().direct_space_state
	var exclusions: Array[RID] = [game.player.get_rid()]
	var aim := Recovery.ray(space,origin,origin+direction*400,1|4|8|32|VehFix.shot_mask(),exclusions)   # 32: MERGE-02 S1 soldiers' hitboxes
	var end: Vector3 = aim.get("position",origin+direction*400)
	# The muzzle must be able to reach the camera's aim point through the world.
	var hit := Recovery.ray(space,muzzle_position,end+direction*0.04,1|4|8|32|VehFix.shot_mask(),exclusions)
	if game.get("soldiers") != null and game.soldiers != null and game.soldiers.has_method("player_shot"):
		game.soldiers.player_shot(muzzle_position,hit.get("position",end),hit,String(game.name) != "KerelGame")   # V58 FIXGUNS (player_noise_v58, C1-02): heard, and it suppresses, as a soldier's shot does (the Kerel board's own KerelArms appends the shot event there: no second one)
	return hit

func fire() -> bool:
	if gun_mode:
		return _fire_v58()
	if sm_on and WSM.blocks_fire(sm_state):   # V58 SMP2 (throw_gate_v58): a throw blocks the shot (the gate's home is weapon_sm.gd)
		wgo(&"fire", "the throw blocks the shot")
		return false
	if game.paused or game.possession.mode!="ON_FOOT" or cooldown>0 or reload_left>0 or ammo<=0:
		return false
	ammo -= 1
	shots += 1
	cooldown = 0.115
	_fired_sm()   # V58 SMP2
	recoil = minf(0.09,recoil+(0.035 if aiming else 0.055))
	shot_event += 1
	flash_left = 0.045
	if game.fx!=null:game.fx.muzzle(muzzle.global_transform,"rifle",muzzle)
	flash.visible = true
	muzzle_light.light_energy = 1.4
	var camera: Camera3D = game.player.eye
	var eye_v64: Vector3 = SimEyeV64.origin(self,camera)   # V64 DETFIX (off = camera.global_position)
	last_hit = resolve_shot(eye_v64,FeelBusF1.spread(-camera.global_basis.z,shots),SimEyeV64.muzzle(self,camera,eye_v64))   # V64 FEEL1 bloom spread + V64 DETFIX sim eye (fold)
	if game.combat != null:
		game.combat.shot_fired.emit(eye_v64,-camera.global_basis.z,"rifle")   # MERGE-02 lane A (N3)   # V64 DETFIX (off = camera.global_position)
	if not last_hit.is_empty():
		if last_hit.collider.has_method("hit"):
			last_hit.collider.hit()
			hits += 1
		elif last_hit.collider.has_meta("m02_soldier") and game.soldiers != null:   # MERGE-02 S1: a soldier's body part
			var _hv: Object = last_hit.collider.get_meta("m02_soldier")   # V57_2 HANGAR B2: the hit marker, the part the player's own ray struck (read before the hit can kill it)
			var _mark: bool = _hv != null and _hv.get("team") == "cov" and bool(_hv.get("alive"))
			var _hc0: int = HitFeedV59.snap(_hv)   # V59 FEELA HITFEED
			game.soldiers.player_hit(last_hit.collider,last_hit.position)
			if _mark:
				game.get_tree().call_group("hitmark_v572","show_hit",String(last_hit.collider.get_meta("part","")))
			hits += HitFeedV59.counted(_hv,_hc0)   # V59 FEELA HITFEED: 1 as before with the switch off; with it on only a hit that did damage (not a friendly, not a hull round)
		elif VehDmg.player_round(game,last_hit.collider,VehDmg.gun_raw("player_rifle_default"),"Rifle",int(last_hit.get("shape",-1)),last_hit.position):   # V58 VEHDMG   # V67 GEARDMG: + the hit point
			hits += 1 if HitFeedV59.count_hull_round() else 0   # V59 FEELA HITFEED: a round on a vehicle's hull is no hit on an enemy
		var surface: String = "target" if last_hit.collider.has_method("hit") else last_hit.collider.get_meta("surface","metal")
		feedback.impact(last_hit.position,last_hit.normal,surface)
	feedback.tracer(muzzle.global_position,last_hit.get("position",muzzle.global_position-camera.global_basis.z*80))
	if game.audio != null:
		game.audio.play_effect("rifle")
	return true

func spawn_impact(p: Vector3, n: Vector3, target: bool) -> void:
	feedback.impact(p,n,"target" if target else "metal")

func tick(dt: float, cmd: Dictionary, active: bool) -> void:
	sm_clock += dt   # V58 SMP2
	Heat2H.tick(self, dt, cmd, active)   # V64 FEEL2H: heat cooling, the vent, the fire press as the quick-cool try
	visible = active
	set_aiming(active and cmd.get("aim",false) and reload_left<=0)
	aim_blend = move_toward(aim_blend,1.0 if aiming else 0.0,dt*7)
	position = hip_pos.lerp(ads_pos,aim_blend)
	if ads != null and ads.get("view") != null and ads.view.handles():   # V58 ADS: the gun's own ADS field from data/v58/ads.json (scope zoom / gentle iron zoom)
		game.player.eye.fov = ads.view.fov_at(aim_blend)
	else:
		game.player.eye.fov = lerpf(75,52,aim_blend)
	muzzle_light.light_energy = 1.4 if flash_left>0 and active else 0.0
	for target in targets:
		target.tick(dt)
	cooldown = maxf(0,cooldown-dt)
	if burst_left > 0:   # V64 GUNS: the rest of the burst, no trigger needed
		if active and cooldown <= 0.0:
			burst_follow = true
			if not fire():
				burst_left = 0
			burst_follow = false
		elif not active:
			burst_left = 0
	if sm_on and sm_state == &"firing" and cooldown <= 0.0:
		wgo(&"cooled")   # V58 SMP2
	flash_left = maxf(0,flash_left-dt)
	flash.visible = flash_left>0 and active and not (fpsfx != null and fpsfx.hid_flash)   # V58 ASTRAFPS
	recoil = move_toward(recoil,0,dt*0.40)
	feedback.tick(dt)
	if not active:
		cancel()
		return
	if swap_left>0:
		swap_left = maxf(0.0,swap_left-dt)
		if arms != null:
			arms.swap_step(swap_left)
		if swap_left <= 0.0 and sm_on and sm_state == &"swapping":   # V58 SMP2: the swap ended; back to ready (or firing, or a throw still running)
			wgo(_rest_event(&"swap_done", true), "swap over")
	elif gun_mode and reload_left>0:
		_reload_tick_v58(dt)
	elif reload_left>0:
		reload_left = maxf(0,reload_left-dt)
		var phase := 1.6-reload_left
		if reload_stage==0 and phase>0.16:
			reload_stage = 1
			game.audio.play_effect("mech_slide",-14.0,wid)   # V64 FEEL1 RELOADCLASS: the class rip
		elif reload_stage==1 and phase>0.94:
			reload_stage = 2
			game.audio.play_effect("reload_mag",-14.0,wid)   # V64 FEEL1 RELOADCLASS. CLICK BAN: the slot (silent until a rip fills it)
		elif reload_stage==2 and phase>1.39:
			reload_stage = 3
			game.audio.play_effect("reload_seat",-14.0,wid)   # V64 FEEL1 RELOADCLASS. CLICK BAN: the slot (silent until a rip fills it)
		if reload_left==0:
			var amount := mini(mag_max-ammo,reserve)
			ammo += amount
			reserve -= amount
			_reload_over()   # V58 SMP2
	elif cmd.get("fire",false):
		fire()

func reset_targets() -> void:
	for target in targets:
		target.reset()
	hits = 0
	if arms != null:
		arms.reset_loadout()
	else:
		ammo = 30
		reserve = 180
	cancel()


## ---- V58 ARMS ---------------------------------------------------------------------------------------------------------------------------------------------

## Put `spec` (a weapon row of data/v58/arms.json values.weapons plus its timeline keys) in the player's hands. The Astra gun is held turned half a turn about Y
## (it is modelled +Z forward), at a hip position and an ADS position computed from its own geometry: in ADS nothing centred on the barrel's line rises above
## Sights.CLEARANCE_M below the aim point (R-P572-46).
func equip_v58(id: String, spec: Dictionary, keys: Array, gun_scene: PackedScene) -> void:
	if not gun_mode:
		gun_mode = true
		for c in viewmodel.get_children():
			if c != muzzle and c is Node3D and (c as Node3D).visible:
				(c as Node3D).visible = false
				legacy_hidden.append(c)
		magazine = null
	if gun_holder != null:
		gun_holder.queue_free()
		gun_holder = null
	wid = id
	mag_max = int(spec["mag"])
	cd_s = float(spec["cooldown_s"])
	dmg = float(spec["damage"])
	pellets = int(spec.get("pellets", 1))
	spread_deg = float(spec.get("spread_deg", 0.0))
	timeline = keys
	controller = null
	controller_rest = Vector3.ZERO
	gun_holder = Node3D.new()
	gun_holder.name = "ArmsGunV58"
	gun_holder.rotation.y = PI
	viewmodel.add_child(gun_holder)
	var gun: Node3D = gun_scene.instantiate()
	gun_holder.add_child(gun)
	var ctrl_name: String = String(spec.get("controller", ""))
	if ctrl_name != "":
		controller = gun.find_child(ctrl_name,true,false)
		if controller != null:
			controller_rest = controller.position
	var prof := ArmsGeom.profile(gun)
	var eye_z: float = float(prof["rear_z"])-0.08
	var aim_y: float = float(prof["top_c"])+(Sights.CLEARANCE_M if Sights.on() else -0.005)
	ads_pos = Vector3(0.0,-aim_y,eye_z)
	hip_pos = Vector3(0.24,-(float(prof["top_c"])+0.11),eye_z-0.12)
	var hp = spec.get("hip",null)
	if hp is Array and (hp as Array).size()==3:
		hip_pos = Vector3(float(hp[0]),float(hp[1]),float(hp[2]))
	var gm: Node3D = gun.find_child("Muzzle",true,false)
	if gm != null:
		var mp: Vector3 = gm.position
		muzzle.position = Vector3(-mp.x,mp.y,-mp.z)   # the holder is turned half a turn about Y
	for side in [-1,1]:
		var sleeve := MeshInstance3D.new()
		var box := BoxMesh.new()
		box.size = Vector3(0.09,0.10,0.30)
		sleeve.mesh = box
		sleeve.position = Vector3(0.0,-0.17,-0.12) if side<0 else Vector3(-0.07,-0.10,float(prof["front_z"])*0.55)
		sleeve.material_override = game.world.material(Color("293d38"))
		gun_holder.add_child(sleeve)
	reload_total = float(keys[keys.size()-1]["t_s"]) if not keys.is_empty() else 1.6
	commit_s = ArmsGeom.commit_time(keys) if not keys.is_empty() else reload_total
	reload_events = []
	if not keys.is_empty():
		reload_events = [{"t":ArmsGeom.first_move_time(keys),"id":"mech_slide","done":false},{"t":maxf(commit_s-0.12,0.0),"id":"reload_mag","done":false},{"t":commit_s,"id":"reload_seat","done":false}]   # CLICK BAN: the slots
	reload_left = 0.0
	reload_committed = false
	kick_scale = 1.0
	if ads != null:
		ads.fit(gun_holder,gun,id)   # V58 ASTRAFPS: Astra's SightEye line, the lens on a scoped gun, the vent puffs; may replace ads_pos and the reload time
		if ads.vent_fx.size()>0 and keys.is_empty():
			reload_total = ads.vent_reload_s()
			commit_s = reload_total
	gun_node_g = gun if GunsG.on() else null   # V64 GUNS
	burst_left = 0
	if GunsG.on():   # V64 GUNS: reload length = the old timeline's (spec.reload_s), the vent time for the plasma pistol, else what equip chose; the gun's own animation is stretched to it
		if spec.has("reload_s"):
			reload_total = float(spec["reload_s"])
		elif id == "plasma_pistol" and ads != null and AdsV58G.vent_on():
			reload_total = AdsV58G.vent_reload_s()
		commit_s = reload_total
	if reload_events.is_empty() and RelClassR.on():   # V64 FEEL1 RELOADCLASS: a gun with no timeline (the plasma pistol's vent, the sidearm, the needle gun) still fires the three beats, so its class rip plays
		var vent_gun: bool = ads != null and ads.vent_fx.size()>0
		reload_events = [{"t":0.1 if vent_gun else 0.16,"id":"mech_slide","done":false},{"t":reload_total*0.59,"id":"reload_mag","done":false},{"t":maxf(reload_total-0.4,0.0),"id":"reload_seat","done":false}]
	if not reload_events.is_empty() and RelClassR.on():   # V64 FEEL1 RELOADCLASS: a gun with reload_align_end (the shotgun) starts its rip so it ends with the reload
		reload_events[0]["t"] = RelClassR.slide_t(wid, float(reload_events[0]["t"]), reload_total)


func _reload_tick_v58(dt: float) -> void:
	reload_left = maxf(0.0,reload_left-dt)
	var phase := reload_total-reload_left
	if ads != null and ads.vent_active:
		ads.vent_step(phase,reload_total)   # V58 ASTRAFPS
		if reload_left<=0.0:
			ads.vent_end()
	for e in reload_events:
		if not e["done"] and phase>=float(e["t"]) and game.audio != null:
			e["done"] = true
			game.audio.play_effect(String(e["id"]),-14.0,wid)   # V64 FEEL1 RELOADCLASS
	var commit_at: float = commit_s if (not timeline.is_empty() and arms != null and arms.reloads_on()) else reload_total
	if not reload_committed and phase>=commit_at-1.0e-6:
		reload_committed = true
		var amount := mini(mag_max-ammo,reserve)
		ammo += amount
		reserve -= amount
		if sm_on and (sm_state == &"reloading" or sm_state == &"venting"):
			wgo(&"commit", "the magazine seats")   # V58 SMP2
	if reload_left <= 0.0:
		_reload_over()   # V58 SMP2


func _soldier_hit_v58(collider: Object, at: Vector3) -> void:
	var victim: Node = collider.get_meta("m02_soldier")
	if victim == null or not victim.alive or victim.team == "unsc":
		return
	if dmg < 0.0:
		game.soldiers.player_hit(collider,at)
		return
	if V58GF.hull_on() and V58CrewGF.enclosed_hit(game.soldiers,victim,(dmg if dmg >= 0.0 else VehDmg.gun_raw("player_rifle_default")),game.soldiers.player_proxy):   # V58 FIXGUNS (player_hull_v58, C2-01): a crewman in a closed vehicle: the round wears the hull, as an NPC round does
		if HitFeedV59.count_hull_round():   # V59 FEELA HITFEED: a round the hull took is no hit on the soldier
			game.soldiers.stats.hits += 1
		return
	victim.take_damage(dmg,String(collider.get_meta("part")),game.player.global_position,-1000,"player_"+wid)
	game.soldiers.stats.hits += 1


func _fire_v58() -> bool:
	if sm_on and WSM.blocks_fire(sm_state):   # V58 SMP2 (throw_gate_v58): a throw blocks the shot (the gate's home is weapon_sm.gd)
		wgo(&"fire", "the throw blocks the shot")
		return false
	if game.paused or game.possession.mode!="ON_FOOT" or cooldown>0 or reload_left>0 or ammo<=0 or swap_left>0:
		return false
	if Heat2H.blocks(self):   # V64 FEEL2H: an overheated heat gun is locked for its vent
		return false
	ammo -= 1
	shots += 1
	cooldown = cd_s
	Heat2H.on_shot(self)   # V64 FEEL2H: the shot's heat (may overheat)
	if GunsG.burst_applies(wid):   # V64 GUNS (brburst_v64): Halo's 3-round burst: 15 rounds/s inside, 0.28 s recovery after (data/v64/guns/guns.json)
		var _bu: Dictionary = GunsG.value("burst", {})
		burst_left = (int(_bu.get("rounds", 3)) - 1) if not burst_follow else burst_left - 1
		cooldown = float(_bu.get("round_interval_s", 0.0667)) if burst_left > 0 else float(_bu.get("recovery_s", 0.28))
	else:
		burst_left = 0
	_fired_sm()   # V58 SMP2
	if gun_node_g != null:
		GunAnimG.play(gun_node_g, "fire")   # V64 GUNS
	recoil = minf(0.09,recoil+(0.035 if aiming else 0.055))
	shot_event += 1
	flash_left = 0.045
	if game.fx!=null:game.fx.muzzle(muzzle.global_transform,"rifle",muzzle)
	flash.visible = true
	muzzle_light.light_energy = 1.4
	if fpsfx != null:
		fpsfx.muzzle(wid,muzzle)   # V58 ASTRAFPS: the gun's muzzle carrier from this real shot
		var _b8c = load("res://fps/v58/b8rest_v58.gd").get_for(game)   # V58 ASTRA2 (b8_casing_v58): Astra's casing from this real shot (rifle, sidearm, shotgun)
		if _b8c != null:
			_b8c.casing(wid,muzzle,game.player.velocity if game.get("player") != null else Vector3.ZERO)
	var camera: Camera3D = game.player.eye
	var base: Vector3 = FeelBusF1.spread(-camera.global_basis.z,shots)   # V64 FEEL1: bloom spread (the same ray when off)
	var eye_v64: Vector3 = SimEyeV64.origin(self,camera)   # V64 DETFIX (off = camera.global_position)
	var muz_v64: Vector3 = SimEyeV64.muzzle(self,camera,eye_v64)   # V64 DETFIX (off = the drawn muzzle)
	var _mark_part_v58 := ""   # V58 BODYFIX (hitmark_all_v58): one marker per pull, red when any pellet struck a head (a shotgun's last pellet used to overwrite it)
	for i in range(maxi(pellets,1)):
		var dir := base
		if pellets>1 and spread_deg>0.0:
			pellet_rng.seed = shots*7919+i*104729
			var ang := pellet_rng.randf()*TAU
			var off := deg_to_rad(spread_deg)*sqrt(pellet_rng.randf())
			dir = (base+camera.global_basis.x*cos(ang)*off+camera.global_basis.y*sin(ang)*off).normalized()
		var h := resolve_shot(eye_v64,dir,muz_v64)   # V64 DETFIX
		if i==0:
			last_hit = h
		if not h.is_empty():
			if h.collider.has_method("hit"):
				h.collider.hit()
				hits += 1
			elif h.collider.has_meta("m02_soldier") and game.soldiers != null:
				var _hv: Object = h.collider.get_meta("m02_soldier")
				var _mark: bool = _hv != null and _hv.get("team") == "cov" and bool(_hv.get("alive"))
				var _hc0: int = HitFeedV59.snap(_hv)   # V59 FEELA HITFEED
				_soldier_hit_v58(h.collider,h.position)
				if _mark:
					if V58BF.flag("hitmark_all_v58"):
						var _pp := String(h.collider.get_meta("part",""))
						if _mark_part_v58 != "head":
							_mark_part_v58 = _pp
					else:
						game.get_tree().call_group("hitmark_v572","show_hit",String(h.collider.get_meta("part","")))
				hits += HitFeedV59.counted(_hv,_hc0)   # V59 FEELA HITFEED
			elif VehDmg.player_round(game,h.collider,(dmg if dmg >= 0.0 else VehDmg.gun_raw("player_rifle_default")),"Rifle",int(h.get("shape",-1)),h.position):   # V58 VEHDMG   # V67 GEARDMG: + the hit point
				hits += 1 if HitFeedV59.count_hull_round() else 0   # V59 FEELA HITFEED
			var surface: String = "target" if h.collider.has_method("hit") else h.collider.get_meta("surface","metal")
			feedback.astra_next = fpsfx != null and fpsfx.ready_for_use()   # V60 SHOTS (hitfx_v60): the carrier below is this hit's effect
			feedback.impact(h.position,h.normal,surface)
			if fpsfx != null:
				fpsfx.impact(h.position,h.normal,h.collider,wid)   # V58 ASTRAFPS: the contact carrier (and decal) for what the ray really hit
		var _tr_end: Vector3 = h.get("position",muzzle.global_position+dir*80)
		if fpsfx == null or not fpsfx.tracer(muzzle.global_position,_tr_end):
			feedback.tracer(muzzle.global_position,_tr_end)   # V58 ASTRAFPS: Astra's tracer when it binds, else the box
	if _mark_part_v58 != "":
		game.get_tree().call_group("hitmark_v572","show_hit",_mark_part_v58)
	if game.combat != null:
		game.combat.shot_fired.emit(eye_v64,base,"rifle")   # V64 DETFIX
	if arms != null:
		if not burst_follow:   # V64 GUNS: one fire sound per burst
			arms.play_shot(wid,muzzle.global_position)
	elif game.audio != null:
		game.audio.play_effect("rifle")
	return true


## ---- V58 SMP2: the weapon machine's doors (the same events the soldier's gun takes; the table is fps/weapons/weapon_sm.gd) ---------------------------------------

## Send the machine an event. Returns false when the table has no such row (a refusal line is logged); true with the switch off (nothing is asked of it).
func wgo(event: StringName, why: String = "") -> bool:
	if not sm_on:
		return true
	return WSM.go(self, event, sm_clock, why)


## The resting event after a state ends: `cold` (ready), firing while the cooldown still runs, or a throw that is still running.
func _rest_event(cold: StringName, may_throw: bool = false) -> StringName:
	if may_throw and arms != null and WSM.throw_gate() and float(arms.throw_left) > 0.0:
		return &"settle_throw"
	return &"settle_hot" if cooldown > 0.0 else cold


func _reload_over() -> void:
	if sm_on and WSM.is_reload(sm_state):
		wgo(_rest_event(&"reload_done"), "reload over")


func _fired_sm() -> void:
	if sm_on:
		if sm_state == &"firing":
			wgo(&"cooled")   # a caller that fires without ticking first
		wgo(&"fire")


## The only writer of `aiming` (one writer, house shape 4). The player's input (cmd.aim), a swap and a throw all go through here.
func set_aiming(v: bool) -> void:
	aiming = v


## The only writer of `swap_dip` (the viewmodel dips while a swap or a throw runs).
func set_swap_dip(v: float) -> void:
	swap_dip = v


## A swap begins (arms.select / give_weapon). The reload timers are left exactly as the base leaves them: select() zeroes them itself; a pickup (give_weapon) does
## not, and equip_v58() zeroes them at the half-way change (decision 9 reverted by the Opus continuation: a refactor fixes no unruled quirk, G3; question A).
func begin_swap(secs: float) -> void:
	if sm_on:
		WSM.start_timed(self, &"swap", _rest_event(&"swap_done", true), secs, sm_clock, "swap")   # a zero swap time settles at once (review fix 5)
	swap_left = secs


## A throw begins (arms.throw_start): with throw_gate_v58 a throw cancels a reload (ammo as it stands, R starts it again) and blocks the shot until it is over.
## Returns false when the machine refuses it. With the gate off the machine does not see the throw at all (V58 before this lane).
## `secs` is the release time arms is about to set (data arms.throw.release_s): a zero time settles the gun at once (review fix 5).
func begin_throw(secs: float) -> bool:
	if not (sm_on and WSM.throw_gate()):
		return true
	if WSM.is_reload(sm_state):
		reload_left = 0.0
		reload_committed = false
		if controller != null:
			controller.position = controller_rest
		if ads != null:
			ads.vent_end()
	if sm_state == &"firing" and cooldown <= 0.0:
		wgo(&"cooled")
	return WSM.start_timed(self, &"throw", &"settle_hot" if cooldown > 0.0 else &"throw_done", secs, sm_clock, "G")


## Is a throw still running in arms (under the gate)? cancel() leaves `throwing` alone while it is (review fix 1).
func _throw_running() -> bool:
	return arms != null and WSM.throw_gate() and float(arms.throw_left) > 0.0


## The throw's release or its abort (arms): back to ready, or firing while the cooldown runs. A swap that took over from the throw has already moved the state.
func end_throw() -> void:
	if sm_on and sm_state == &"throwing":
		wgo(&"settle_hot" if cooldown > 0.0 else &"throw_done", "thrown")


## The old scattered fields as the dictionary WSM.from_legacy() reads (the gauge's lockstep arm compares it with sm_state every frame).
func legacy_fields() -> Dictionary:
	return {"reload_left": reload_left, "committed": reload_committed, "vent": ads != null and ads.vent_active, "swap_left": swap_left,
		"throw_left": (float(arms.throw_left) if (arms != null and WSM.throw_gate()) else 0.0), "cooldown": cooldown}


## What the HUD says where it used to say RELOADING (G8).
func hud_note() -> String:
	if sm_on:
		return WSM.name_of(sm_state)
	return "RELOADING" if reload_left > 0 else ""
