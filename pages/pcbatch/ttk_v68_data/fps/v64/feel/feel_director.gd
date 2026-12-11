## FEELMIX: the FeelDirector autoload (S-2026-11-24-FEELMIX, an experiment). Everything here is fiction (a video game: hits are numbers, guns are a ray and sprites).
## It turns the game's own hit resolution into ONE ShotResult event (miss, near_miss, shield_hit, shield_pop, flesh_hit, headshot, kill) and routes it by the active
## FeelProfile to the HUD (fps/feelmix/feel_hud.gd), the VFX on the soldier's body, the HitFeedback audio bus and the camera.
## V64 FEEL1: ONE mode (the spec: no F5/F6/F7 split). The A/B toggle (action feel_hud_ab in the one input map, fps/systems/input_router.gd; the Settings
## row "HUD style") swaps between the "unified" style and "stage2" (today's Stage 2 HUD as feelmix bound it) live; a small label top-left names it.
## OFF (feelmix_lab false): _ready frees this node and FeelBus.d stays null, so every door in the game code is a no-op.
## Reads the game; writes only: the player's shield (feelmix_shield) and the bloom spread of the player's own shots. Camera shake / bob use the camera's h/v offset
## (a projection shift: the aim ray reads the camera's transform, which is untouched).
extends Node

const L := preload("res://fps/v64/feel/loader.gd")
const Bus := preload("res://fps/v64/feel/feel_bus.gd")
const HudScript := preload("res://fps/v64/feel/feel_hud.gd")
const Art := preload("res://fps/v64/feel/art_fmx01.gd")   # FMX01BIND: Astra's FMX-01 Stage 2 art (feelmix_art; off = the placeholder vectors)
## FMX01BIND: with the art off, the body VFX use the placeholder textures they used before (the profile fields now hold manifest ids)
const Vit2H := preload("res://fps/v64/vitals/vitals.gd")   # V64 FEEL2H: the player's shield numbers, health regen, alarm (vitals_v64)
const LEGACY := {"shield_flare_texture": "res://fps/assets/fx/rts/plasma_muzzle.png", "shield_pop_texture": "res://fps/assets/fx/rts/pd_muzzle.png", "bone_hit_texture": "res://fps/assets/fx/rts/pd_muzzle.png"}

signal shot_result(r: Dictionary)

var profiles := {}                 ## id -> FeelProfile
var order := ["unified", "spartan", "trooper", "odst"]   # V64 FEEL1: unified is the new one mode; the three feelmix mixes are what "stage2" can point at
var style := "unified"   ## V64 FEEL1: the A/B toggle's style (loader.styles())
var prof: Resource = null
var game: Node = null
var rifle: Node = null
var camera: Camera3D = null
var layer: CanvasLayer = null
var hud: Control = null
var bus_idx := -1

## player shield (feelmix_shield)
var p_shield := 0.0
var p_shield_max := 0.0
var p_shield_idle := 99.0
var p_recharging := false
var shield_down_t := -99.0

## bloom (always on)
var bloom := 0.0                   ## extra degrees now
var last_shots := 0
var _rng := RandomNumberGenerator.new()

## camera
var shake_amp := 0.0
var shake_t := 0.0
var sway_t := 0.0

## feed + medals
var kills_player: Array = []       ## clock times of the player's kills (multi-kill window)
var stats := {"results": {}, "fired": 0, "swaps": 0, "near_miss_whoosh": 0, "player_hits": 0, "shield_absorbed": 0.0}
var log_rows: Array = []           ## measurement: [frame, usec, kind]
var t := 0.0
var _whoosh_last := {}
var _next_bus := ""
var _next_far := ""
var _far_n := 0
var _psh_n := 0
var _players: Array = []
var _cur := 0
var _streams := {}
var measure := OS.get_environment("REACH_FEELMIX_MEASURE") != ""
var frame_ms: Dictionary = {}      ## profile id -> PackedFloat32Array of frame times
var last_result_frame := -1
var last_fire_frame := -1
var null_arm := OS.get_environment("REACH_FEELMIX_NULL") != ""   ## frame-time baseline only: the director counts but draws, plays and shakes nothing
var audio_us := 0
var audio_calls := 0
var last_result := {}   ## V64 FEEL1: the last ShotResult (kind, head, frame)
var _leak_n := 0 if OS.get_environment("REACH_FEEL1_CONTROL") == "npcleak" else -1   ## V64 FEEL1: FEELPASSIVE red control only


func _ready() -> void:
	if not L.on():
		queue_free()
		return
	Bus.d = self
	process_mode = Node.PROCESS_MODE_ALWAYS
	var pt: Dictionary = L.value("profiles", {})
	for id in order:
		var p = load(String(pt.get(id, ""))) if ResourceLoader.exists(String(pt.get(id, ""))) else null
		if p != null:
			profiles[id] = p
	style = L.saved_style()   # V64 FEEL1: the A/B toggle (env, then fps_settings.cfg, then the data default)
	var start := L.style_profile(style)
	if not profiles.has(start):
		style = String(L.value("default_style", "unified"))
		start = L.style_profile(style)
	prof = profiles.get(start)
	_make_bus()
	for i in 8:
		var a := AudioStreamPlayer.new()
		a.bus = "HitFeedback"
		add_child(a)
		_players.append(a)
	var sh: Dictionary = Vit2H.shield(L.value("player_shield", {}))   # V64 FEEL2H: Halo 3's shield numbers (vitals_v64); FEEL-1's guess when off
	if L.flag("feelshield_v64"):
		p_shield_max = float(sh.get("max", 70.0))
		p_shield = p_shield_max
	layer = CanvasLayer.new()
	layer.layer = 30
	layer.name = "FeelMixLayer"
	add_child(layer)
	hud = (load("res://fps/v64/feel/feel_hud_art.gd") if Art.on() else HudScript).new()   # FMX01BIND
	hud.dir = self
	layer.add_child(hud)
	if null_arm:
		hud.visible = false
		hud.set_process(false)
	_rng.seed = 24112026
	get_tree().node_added.connect(_on_node_added)   # V64 FEEL1: a v64_score node (FEEL-2S) may come and go with each level
	if OS.get_environment("REACH_FEELMIX_AUTOPLAY") != "":   # lab recordings: the real-input autoplay (tests/feelmix/autoplay.gd)
		var ap: Node = load("res://fps/v64/feel/dev_autoplay.gd").new()
		ap.dir = self
		ap.name = "FeelAutoplay"
		add_child(ap)
	print("FEEL1: on, style %s, profile %s, shield %s, range %s, art %s" % [style, prof_id(), str(L.flag("feelshield_v64")), str(L.flag("feelrange_v64")), str(Art.on())])


## V64 FEEL1 phase B: the score contract (FEEL-2S): any node in group v64_score with signal score_event(ev); ev = {kind, points, seat, victim (instance id)}
var _score_nodes := {}
func _on_node_added(n: Node) -> void:
	if n.has_signal("score_event"):
		_hook_score.call_deferred(n)   # its group is set in its setup, after it enters the tree


func _hook_score(n: Node) -> void:
	if not is_instance_valid(n) or not n.is_in_group("v64_score") or _score_nodes.has(n.get_instance_id()):
		return
	_score_nodes[n.get_instance_id()] = true
	n.connect("score_event", _on_score_event)
	print("FEEL1: kill feed listens to %s" % str(n.name))


func _on_score_event(ev: Dictionary) -> void:
	stats["score_events"] = int(stats.get("score_events", 0)) + 1
	if hud != null and prof != null and bool(prof.get("feed_points")):
		hud.feed_points(int(ev.get("victim_id", ev.get("victim", 0))), String(ev.get("kind", "kill")), int(ev.get("points", 0)))   # V64 fold (CHK-INTEGRATION B2): FEEL-2S sends the instance id in victim_id, the name in victim


func prof_id() -> String:
	return String(prof.get("id")) if prof != null else "?"


func _make_bus() -> void:
	for name in ["HitFeedback", "GunToward", "GunAway"]:
		if AudioServer.get_bus_index(name) < 0:
			AudioServer.add_bus()
			AudioServer.set_bus_name(AudioServer.bus_count - 1, name)
			AudioServer.set_bus_send(AudioServer.bus_count - 1, "Master")
	var away := AudioServer.get_bus_index("GunAway")
	if AudioServer.get_bus_effect_count(away) == 0:
		var lp := AudioEffectLowPassFilter.new()
		lp.cutoff_hz = 1400.0
		AudioServer.add_bus_effect(away, lp)
		AudioServer.set_bus_volume_db(away, -4.0)
	var tw := AudioServer.get_bus_index("GunToward")
	AudioServer.set_bus_volume_db(tw, 2.0)
	bus_idx = AudioServer.get_bus_index("HitFeedback")
	var vol := OS.get_environment("REACH_FEELMIX_HITVOL")
	if vol != "":
		AudioServer.set_bus_volume_db(bus_idx, linear_to_db(clampf(float(vol), 0.0, 1.0)))


## ---------------------------------------------------------------- attach / swap
func attach(g: Node, r: Node) -> void:
	game = g
	rifle = r
	last_shots = int(r.get("shots")) if r != null else 0
	var pl = g.get("player") if g != null else null
	if pl != null and pl.get("eye") != null:
		camera = pl.eye
	print("FEELMIX: attached to %s" % (str(g.name) if g != null else "?"))
	if OS.get_environment("REACH_FEELMIX_PLASMA") != "" and r != null:   # FMX01BIND check only (scratch): the player is handed a plasma gun on the range (6A VENT check)
		get_tree().create_timer(0.4).timeout.connect(_give_plasma.bind(OS.get_environment("REACH_FEELMIX_PLASMA")))


## V64 FEEL1: the A/B toggle (the feel_hud_ab key and the Settings row both land here; the choice is saved in fps_settings.cfg [feel] hud_style)
func set_style(st: String, save := true) -> void:
	if not (st in L.styles()):
		return
	style = st
	if save:
		L.save_style(st)
	set_profile(L.style_profile(st))
	print("FEEL1: style %s (profile %s) at %.2f s" % [st, prof_id(), t])


func toggle_style() -> String:
	var ss: Array = L.styles()
	var i := ss.find(style)
	set_style(String(ss[(i + 1) % ss.size()]))
	return style


func set_profile(id: String) -> void:
	if not profiles.has(id) or id == prof_id():
		return
	prof = profiles[id]
	stats.swaps = int(stats.swaps) + 1
	hud.on_swap()
	print("FEELMIX: profile %s at %.2f s" % [id, t])


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if InputMap.has_action("feel_hud_ab") and event.is_action_pressed("feel_hud_ab"):   # V64 FEEL1: the A/B toggle (one key in the one input map)
			toggle_style()
			get_viewport().set_input_as_handled()


## ---------------------------------------------------------------- the frame
func _process(dt: float) -> void:
	t += dt
	if OS.get_environment("REACH_FEELMIX_SECS") != "" and t > float(OS.get_environment("REACH_FEELMIX_SECS")) + 25.0:   # lab watchdog: a recording never runs on
		print("FEELMIX: watchdog quit")
		get_tree().quit(3)
	if measure and prof != null:
		if not frame_ms.has(prof_id()):
			frame_ms[prof_id()] = PackedFloat32Array()
		var fa: PackedFloat32Array = frame_ms[prof_id()]   # packed arrays are values: append, then put back
		fa.append(dt * 1000.0)
		frame_ms[prof_id()] = fa
	if camera != null and not is_instance_valid(camera):
		camera = null
	if rifle != null and not is_instance_valid(rifle):
		rifle = null
	if game != null and not is_instance_valid(game):   # V64 FEEL1: the level was left
		game = null
	if layer != null:
		layer.visible = game != null and camera != null and not null_arm   # V64 FEEL1: the feel HUD shows only on a body (never in the menu or the commander's views; the autoload is always there)
	_tick_camera(dt)
	_tick_cards(dt)   # FMX01BIND


## V64 FEEL1: bloom and the player's shield step on the physics tick (fixed 60 Hz), not the drawn frame: the bloom feeds the player's shot ray and the
## shield the damage he takes, so a frame-rate-dependent step would split same-seed fights (V63's FPS determinism cause was drawn-frame state).
func _physics_process(dt: float) -> void:
	if get_tree().paused:   # the sim does not step while paused, so neither do the shield and the bloom
		return
	if _leak_n >= 0:   # FEELPASSIVE's red control only (REACH_FEEL1_CONTROL=npcleak): a planted write into the fight, which the gauge must catch
		_leak_n += 1
		if _leak_n == 600 and game != null and game.get("soldiers") != null and game.soldiers.soldiers.size() > 0:
			(game.soldiers.soldiers[0] as Node3D).global_position.x += 0.02
	_poll_fire(dt)
	_tick_shield(dt)
	Vit2H.tick(self, dt)   # V64 FEEL2H: 2-segment health regen and the repeating depleted alarm (vitals_v64)


func _poll_fire(dt: float) -> void:
	var bl := _bloom_spec()
	bloom = maxf(0.0, bloom - float(bl.get("recover_deg_s", 6.0)) * dt)
	if rifle == null:
		return
	var n := int(rifle.get("shots"))
	if n > last_shots:
		for i in n - last_shots:
			bloom = minf(float(bl.get("max_deg", 2.6)), bloom + float(bl.get("per_shot_deg", 0.35)))
			stats.fired = int(stats.fired) + 1
			kick(0.25)
		last_fire_frame = Engine.get_process_frames()
		last_shots = n
	elif n < last_shots:
		last_shots = n


func _bloom_spec() -> Dictionary:
	var b: Dictionary = L.value("bloom", {})
	var wid := String(rifle.get("wid")) if rifle != null and rifle.get("wid") != null else "assault_rifle"
	return b.get(wid, b.get("default", {}))


## the reticle's half-angle in degrees (base + bloom), ADS scaled
func reticle_deg() -> float:
	var bl := _bloom_spec()
	var base := float(bl.get("hip_base_deg", 0.25)) + bloom
	if rifle != null and bool(rifle.get("aiming")):
		base *= float(bl.get("ads_scale", 0.55))
	return base


func spread(dir: Vector3, shot_n: int) -> Vector3:
	if not L.flag("feelbloom_v64"):   # V64 FEEL1: the bloom spread is a fight rule (it moves the player's ray), so it has its own switch
		return dir
	if bloom <= 0.0001 and L.flag("firstshot_v64"):   # V64 FEEL1 phase B (lead's call, a guess): the first shot after the bloom has settled is exact (Halo-like); only spam clicking spreads
		return dir
	var half := deg_to_rad(reticle_deg())
	if OS.get_environment("REACH_FEELMIX_CONTROL_LEAK") != "" and prof_id() == "trooper":   # red control only: a feedback setting that leaks into the shot (SAMEFIGHT must go red)
		half += deg_to_rad(0.6)
	if half <= 0.0:
		return dir
	_rng.seed = 24112026 + shot_n * 7919   # deterministic per shot (same inputs, same spread, every mix)
	var r := half * sqrt(_rng.randf())
	var a := _rng.randf() * TAU
	var up := Vector3.UP if absf(dir.dot(Vector3.UP)) < 0.98 else Vector3.RIGHT
	var right := dir.cross(up).normalized()
	var up2 := right.cross(dir).normalized()
	return (dir + (right * cos(a) + up2 * sin(a)) * tan(r)).normalized()


func _tick_shield(dt: float) -> void:
	if p_shield_max <= 0.0:
		return
	p_shield_idle += dt
	var sh: Dictionary = Vit2H.shield(L.value("player_shield", {}))   # V64 FEEL2H: Halo 3's shield numbers (vitals_v64); FEEL-1's guess when off
	if p_shield < p_shield_max and p_shield_idle >= float(sh.get("recharge_delay_s", 4.0)):
		if not p_recharging:
			p_recharging = true
			play(String(prof.get("snd_shield_recharge")), -8.0)
		p_shield = minf(p_shield_max, p_shield + float(sh.get("recharge_per_s", 35.0)) * dt)
	elif p_shield >= p_shield_max:
		p_recharging = false


func kick(amount: float) -> void:
	if prof == null:
		return
	shake_amp = minf(1.0, shake_amp + amount * float(prof.get("shake")))


func _tick_camera(dt: float) -> void:
	if camera == null or null_arm:
		return
	shake_amp = move_toward(shake_amp, 0.0, dt * 3.0)
	shake_t += dt
	var pl = game.get("player") if game != null else null
	var speed := 0.0
	if pl != null and pl is CharacterBody3D:
		var v: Vector3 = (pl as CharacterBody3D).velocity
		speed = Vector2(v.x, v.z).length()
	sway_t += dt * (1.0 + speed * 1.6)
	var run := clampf(speed / 6.0, 0.0, 1.0)
	var sway_h := sin(sway_t * 1.0) * 0.010 * run      # running sway (always on): a gentle side-to-side
	var bob_v := absf(sin(sway_t * 1.0)) * 0.008 * run  # running bob (always on), on top of the body's own stride bob
	var sh_h := (sin(shake_t * 61.0) + sin(shake_t * 37.0) * 0.5) * 0.012 * shake_amp
	var sh_v := (cos(shake_t * 53.0) + cos(shake_t * 29.0) * 0.5) * 0.012 * shake_amp
	camera.h_offset = sway_h + sh_h
	camera.v_offset = bob_v + sh_v


## ---------------------------------------------------------------- ShotResult
func on_shot_result(victim: Node, part: String, sh0: float, killed: bool) -> void:
	var sh1 := float(victim.get("shield"))
	var kind := "flesh_hit"
	if killed:
		kind = "kill"
	elif sh0 > 0.0 and sh1 <= 0.0:
		kind = "shield_pop"
	elif sh0 > 0.0:
		kind = "shield_hit"
	elif part == "head":
		kind = "headshot"
	var r := {"kind": kind, "part": part, "victim": victim, "shield_before": sh0, "shield_after": sh1, "hp": float(victim.get("hp")),
		"max_hp": float(victim.get("max_hp")), "max_shield": float(victim.get("max_shield")), "head": part == "head", "pos": (victim as Node3D).global_position,
		"frame": Engine.get_process_frames(), "usec": Time.get_ticks_usec(), "t": t}
	_emit(r)


func on_player_shot(director: Node, origin: Vector3, end: Vector3, hit: Dictionary) -> void:
	if not hit.is_empty() and hit.collider != null and (hit.collider as Object).has_meta("m02_soldier"):
		var v: Object = (hit.collider as Object).get_meta("m02_soldier")
		if v != null and String(v.get("team")) == "cov":
			return   # a hit: take_damage gives the ShotResult
	var nm := float(L.value("near_miss_m", 1.5))
	var ab := end - origin
	var len2 := maxf(ab.length_squared(), 0.0001)
	var kind := "miss"
	for o in director.get("soldiers"):
		if not o.alive or String(o.team) != "cov":
			continue
		var c: Vector3 = (o as Node3D).global_position + Vector3(0, 1.0, 0)
		var k := clampf((c - origin).dot(ab) / len2, 0.0, 1.0)
		if (origin + ab * k).distance_squared_to(c) < nm * nm:
			kind = "near_miss"
			break
	_emit({"kind": kind, "frame": Engine.get_process_frames(), "usec": Time.get_ticks_usec(), "t": t, "pos": end})


func _emit(r: Dictionary) -> void:
	var k := String(r.kind)
	stats.results[k] = int((stats.results as Dictionary).get(k, 0)) + 1
	last_result_frame = int(r.frame)
	last_result = {"kind": k, "head": bool(r.get("head", false)), "frame": int(r.frame), "sb": float(r.get("shield_before", 0.0)), "sa": float(r.get("shield_after", 0.0))}   # V64 FEEL1: the gauges read the last ShotResult (Q1 A: a headshot and a flesh hit share yellow, so the head is checked here)
	if measure:
		log_rows.append([int(r.frame), int(r.usec), k])
	shot_result.emit(r)
	if prof == null or null_arm:
		return
	var FeelaL = load("res://fps/v59/feela/loader.gd")   # V64 FEEL1 phase B: the feel x and hit sounds keep V59's two switches (hitmarkers_v59, hitsound_v59), as the hit feed did
	var snd_on: bool = FeelaL.flag("hitsound_v59")
	var mark_on: bool = FeelaL.flag("hitmarkers_v59")
	if k == "kill":
		_on_player_kill(r)
	if not snd_on:
		k = "_silent_" + k
	match k:
		"shield_hit":
			play(String(prof.get("snd_shield_hit")), float(prof.get("hit_db")))
		"shield_pop":
			play(String(prof.get("snd_shield_pop")), float(prof.get("hit_db")) + float(prof.get("pop_db")))   # V64 FEEL1: pop_db (feelmix +2; the unified mode quieter, spec A15)
		"flesh_hit":
			play(String(prof.get("snd_flesh_hit")), float(prof.get("hit_db")) - 2.0)
		"headshot":
			play(String(prof.get("snd_headshot")), float(prof.get("hit_db")) + 1.0)
		"kill":
			if bool(r.get("head", false)) and String(prof.get("snd_headshot")) != "":
				play(String(prof.get("snd_headshot")), float(prof.get("hit_db")) + 1.0)
			play(String(prof.get("snd_kill")), float(prof.get("hit_db")) + float(prof.get("kill_db")))   # V64 FEEL1: kill_db (feelmix +1; the unified mode softer, spec C16)
	if k in ["shield_hit", "shield_pop", "flesh_hit", "headshot", "kill"]:
		_count_hit_sound(k, bool(r.get("head", false)))   # V64 FEEL1: what the gauges read (stats.hit_sounds)
	k = k.trim_prefix("_silent_")
	if k in ["shield_hit", "shield_pop", "flesh_hit", "headshot", "kill"]:
		if mark_on:
			hud.on_hit(r)
		_body_vfx(r)


## V64 FEEL1: the hit sounds this result plays (a path that is not ""), by kind; HITSOUND / VEHHIT read this under feel_v64 (the hit feed's own counter steps aside)
func _count_hit_sound(k: String, head: bool) -> void:
	var f := {"shield_hit": "snd_shield_hit", "shield_pop": "snd_shield_pop", "flesh_hit": "snd_flesh_hit", "headshot": "snd_headshot", "kill": "snd_kill"}
	var n := 1 if String(prof.get(f[k])) != "" else 0
	if k == "kill" and head and String(prof.get("snd_headshot")) != "":
		n += 1
	if n == 0:
		return
	var hs: Dictionary = stats.get("hit_sounds", {})
	hs[k] = int(hs.get(k, 0)) + n
	hs["total"] = int(hs.get("total", 0)) + n
	stats["hit_sounds"] = hs


func _on_player_kill(r: Dictionary) -> void:
	kills_player.append(t)
	while kills_player.size() > 0 and t - float(kills_player[0]) > 4.5:
		kills_player.pop_front()
	var n := kills_player.size()
	var medal := ""
	if n == 2:
		medal = "double_kill"
	elif n == 3:
		medal = "triple_kill"
	elif n >= 4:
		medal = "overkill"
	elif bool(r.get("head", false)):
		medal = "headshot"
	if medal != "" and bool(prof.get("medal")):
		hud.medal(medal)
		var ann := String(prof.get("announcer"))
		if ann == "kills" or (ann == "multi" and n >= 2):
			_announce(medal)


func _announce(medal: String) -> void:
	var dirp := String(prof.get("snd_medal_dir"))
	if dirp == "":
		return
	for ext in [".wav", ".ogg", ".mp3"]:
		if ResourceLoader.exists(dirp + "/" + medal + ext):
			play(dirp + "/" + medal + ext, -3.0)
			return


## ---------------------------------------------------------------- the player being hit
func on_player_hit(director: Node, shooter: Node, damage: float, plasma: bool) -> float:
	stats.player_hits = int(stats.player_hits) + 1
	Vit2H.on_hit(self)   # V64 FEEL2H: any hit restarts the 10 s health wait
	print("FEELMIX: player hit at %.2f s" % t)
	if L.flag("feelrange_v64"):   # range demo only (labelled in the summary): see data/feelmix range.incoming_x
		damage *= float((L.value("range", {}) as Dictionary).get("incoming_x", 1.0))
	var left := damage
	var shield_was := p_shield
	if p_shield_max > 0.0:
		p_shield_idle = 0.0
		p_recharging = false
		var ab := minf(p_shield, left)
		p_shield -= ab
		left -= ab
		stats.shield_absorbed = float(stats.shield_absorbed) + ab
		if shield_was > 0.0 and p_shield <= 0.0:
			shield_down_t = t
			stats["shield_downs"] = int(stats.get("shield_downs", 0)) + 1
			print("FEELMIX: player shield down at %.2f s" % t)
			play(String(prof.get("snd_shield_down")), -6.0)
	var psh: PackedStringArray = prof.get("snd_player_shield_hit")
	if psh.size() > 0:
		_psh_n += 1
		play(psh[_psh_n % psh.size()], -7.0)
	var from := (shooter as Node3D).global_position if shooter != null and is_instance_valid(shooter) else Vector3.ZERO
	hud.on_damaged(from, damage, p_shield <= 0.0)
	kick(0.6 + damage / 40.0)
	return left


func health() -> float:
	if game == null:
		return 100.0
	var v = Vit2H.vitals_of(game)   # V64 FEEL2H: the vitals the hits really wear (Kerel: the director's game); FEEL-1's read when off
	return float(v.get("health")) if v != null and v.get("health") != null else 100.0


## ---------------------------------------------------------------- enemy fire, audio
func on_enemy_path(director: Node, shooter: Node, a: Vector3, b: Vector3, hit: Dictionary) -> void:
	var _t0 := Time.get_ticks_usec()
	_enemy_path(director, shooter, a, b, hit)
	audio_us += Time.get_ticks_usec() - _t0
	audio_calls += 1


func _enemy_path(director: Node, shooter: Node, a: Vector3, b: Vector3, hit: Dictionary) -> void:
	if prof == null or not bool(prof.get("near_miss")) or camera == null or shooter == null or not is_instance_valid(shooter):
		return
	if String(shooter.get("team")) != "cov":
		return
	if not hit.is_empty() and game != null and hit.collider == game.get("player"):
		return
	var e := camera.global_position
	var ab := b - a
	var len2 := maxf(ab.length_squared(), 0.0001)
	var k := clampf((e - a).dot(ab) / len2, 0.0, 1.0)
	var near := a + ab * k
	if near.distance_to(e) > float(L.value("near_miss_m", 1.5)) or k <= 0.0 or k >= 1.0:
		return
	var sid := int(shooter.get("id"))
	if t - float(_whoosh_last.get(sid, -9.0)) < 0.25:
		return
	_whoosh_last[sid] = t
	stats.near_miss_whoosh = int(stats.near_miss_whoosh) + 1
	var arr: PackedStringArray = prof.get("snd_near_miss")
	if arr.size() > 0:
		play(arr[stats.near_miss_whoosh % arr.size()], -4.0)


func gun_db(director: Node, shooter: Node, origin: Vector3, dir: Vector3, level: float) -> float:
	var _t0 := Time.get_ticks_usec()
	var v := _gun_db(director, shooter, origin, dir, level)
	audio_us += Time.get_ticks_usec() - _t0
	audio_calls += 1
	return v


func _gun_db(director: Node, shooter: Node, origin: Vector3, dir: Vector3, level: float) -> float:
	_next_bus = ""
	if prof == null or camera == null or shooter == null:
		return level
	var e := camera.global_position
	var to_me := e - origin
	var dist := to_me.length()
	var along := to_me.dot(dir)
	var miss_by := (to_me - dir * along).length() if along > 0.0 else 999.0
	var aimed := String(shooter.get("team")) == "cov" and along > 0.0 and miss_by < 3.0
	var far: PackedStringArray = prof.get("snd_far_heavy")
	var far_ok := String(prof.get("far_heavy_rule")) != "listed" or (String(shooter.get("team")) == "unsc" and _gun_id(shooter) in (prof.get("far_heavy_guns") as PackedStringArray))   # V64 FEEL1: spec S15, only distant UNSC tank fire in the unified mode
	if far.size() > 0 and dist > float(prof.get("far_m")) and far_ok:   # distant heavy fire (mule_foot)
		_far_n += 1
		_next_far = far[_far_n % far.size()]
	if bool(prof.get("directional_gunfire")) and String(shooter.get("team")) == "cov":
		_next_bus = "GunToward" if aimed else "GunAway"
	if bool(prof.get("threat_mix")):
		if aimed:
			return level + 4.0
		if String(shooter.get("team")) == "unsc" or dist > 30.0:
			return level - 6.0
	return level


func _gun_id(shooter: Node) -> String:
	var w = shooter.get("weapon")
	return String(w.get("id")) if w != null and is_instance_valid(w) and w.get("id") != null else ""


func take_far() -> String:
	var f := _next_far
	_next_far = ""
	return f


func take_bus() -> String:
	var b := _next_bus
	_next_bus = ""
	return b


func sound_override(id: String) -> String:
	if prof == null:
		return ""
	if id == "rifle" and String(prof.get("snd_fire")) != "":
		return String(prof.get("snd_fire"))
	return ""


func on_death(director: Node, victim: Node, killer_id: int) -> void:
	var by = director.get("by_id")
	var killer = (by as Dictionary).get(killer_id) if by is Dictionary else null
	hud.feed(_name(killer, killer_id), _team(killer, killer_id), _name(victim, int(victim.get("id"))), String(victim.get("team")), victim.get_instance_id())   # V64 FEEL1: + the victim's instance id (score events name it)


func _name(s, sid: int) -> String:
	if sid == -1000:
		return "YOU"
	if s == null or not is_instance_valid(s):
		return "?"
	var ty := String(s.get("type_id")).replace("cov_", "").replace("unsc_", "")
	return "%s %d" % [ty.capitalize(), int(s.get("id"))]


func _team(s, sid: int) -> String:
	if sid == -1000:
		return "player"
	return String(s.get("team")) if s != null and is_instance_valid(s) else ""


func play(path: String, db: float) -> void:
	if path == "" or DisplayServer.get_name() == "headless":
		return
	if not _streams.has(path):
		_streams[path] = load(path) if ResourceLoader.exists(path) else null
	var s: AudioStream = _streams[path]
	if s == null:
		return
	if s is AudioStreamWAV and (s as AudioStreamWAV).loop_mode != AudioStreamWAV.LOOP_DISABLED:   # some rips are game loop files: play them once
		s = s.duplicate()
		(s as AudioStreamWAV).loop_mode = AudioStreamWAV.LOOP_DISABLED
		_streams[path] = s
	var p: AudioStreamPlayer = _players[_cur % _players.size()]
	_cur += 1
	p.stream = s
	p.volume_db = db
	p.play()


## ---------------------------------------------------------------- VFX on the body
var _tex := {}

func _texture(path: String) -> Texture2D:
	if path == "":
		return null
	if not _tex.has(path):
		_tex[path] = load(path) if ResourceLoader.exists(path) else null
	return _tex[path]


func _body_vfx(r: Dictionary) -> void:
	var v: Node = r.victim
	if v == null or not is_instance_valid(v) or prof == null:
		return
	if Art.on():   # FMX01BIND
		_body_vfx_art(r)
		return
	var k := String(r.kind)
	var chest: Vector3 = v.chest_pos() if v.has_method("chest_pos") else (v as Node3D).global_position + Vector3(0, 1.2, 0)
	if bool(prof.get("shield_flare")) and (k == "shield_hit" or k == "shield_pop"):
		var low := 1.0 - clampf(float(r.shield_after) / maxf(1.0, float(r.max_shield)), 0.0, 1.0)
		if k == "shield_hit":
			_sprite(v, chest - (v as Node3D).global_position, _texture(String(LEGACY["shield_flare_texture"])), Color(0.45, 0.75, 1.0, 0.35 + 0.5 * low), 1.4 + 0.4 * low, 0.14)
		else:
			_sprite(v, chest - (v as Node3D).global_position, _texture(String(LEGACY["shield_pop_texture"])), Color(0.6, 0.9, 1.0, 1.0), 2.4, 0.3)
			_sparks(chest, Color(0.6, 0.9, 1.0))
	if bool(prof.get("bone_hit_vfx")) and k in ["flesh_hit", "headshot", "kill"]:
		var hb := _hitbox(v, String(r.part))
		var size := 0.22 if bool(r.head) else 0.38   # the headshot spark is the smaller one (VALORANT)
		var col := Color(1.0, 0.75, 0.35, 1.0) if String(v.get("type_id")) == "cov_elite" else Color(0.55, 0.85, 1.0, 1.0)
		if hb != null:
			_sprite(hb, Vector3.ZERO, _texture(String(LEGACY["bone_hit_texture"])), col, size, 0.12)
		else:
			_sprite(v, chest - (v as Node3D).global_position, _texture(String(LEGACY["bone_hit_texture"])), col, size, 0.12)


func _hitbox(v: Node, part: String) -> Node3D:
	var hbs = v.get("hitboxes")
	if hbs is Array:
		for hb in hbs:
			if is_instance_valid(hb) and String((hb as Node).get_meta("part", "")) == part:
				return hb
	return null


func _sprite(parent: Node, local: Vector3, tex: Texture2D, col: Color, size: float, life: float) -> void:
	var s := Sprite3D.new()
	s.texture = tex
	if tex == null:
		return
	s.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	s.shaded = false
	s.no_depth_test = false
	s.transparent = true
	s.alpha_cut = SpriteBase3D.ALPHA_CUT_DISABLED
	s.modulate = col
	s.pixel_size = size / maxf(1.0, float(tex.get_width()))
	s.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(s)
	s.position = local
	var tw := s.create_tween()
	tw.tween_property(s, "modulate:a", 0.0, life)
	tw.parallel().tween_property(s, "pixel_size", s.pixel_size * 1.35, life)
	tw.tween_callback(s.queue_free)


func _sparks(at: Vector3, col: Color) -> void:
	var host = game if game != null and game is Node3D else get_tree().current_scene
	if host == null:
		return
	var p := CPUParticles3D.new()
	p.one_shot = true
	p.emitting = false
	p.amount = 18
	p.lifetime = 0.35
	p.explosiveness = 1.0
	p.direction = Vector3.UP
	p.spread = 180.0
	p.initial_velocity_min = 2.5
	p.initial_velocity_max = 5.0
	p.gravity = Vector3(0, -6, 0)
	p.scale_amount_min = 0.03
	p.scale_amount_max = 0.06
	var m := SphereMesh.new()
	m.radius = 0.5
	m.height = 1.0
	m.radial_segments = 6
	m.rings = 3
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = col
	mat.emission_enabled = true
	mat.emission = col
	m.material = mat
	p.mesh = m
	host.add_child(p)
	p.global_position = at
	p.emitting = true
	get_tree().create_timer(0.8).timeout.connect(p.queue_free)


## ---------------------------------------------------------------- measurement
func write_measure(path: String) -> void:
	var out := {"art": _art_report(), "audio_us": audio_us, "audio_calls": audio_calls, "radar_us_sum": hud.radar_us_sum if hud != null else 0, "radar_n": hud.radar_n if hud != null else 0, "radar_us_max": hud.radar_us_max if hud != null else 0, "soldiers": (game.get("soldiers").soldiers.size() if game != null and game.get("soldiers") != null else 0), "profile_frames": {}, "rows": log_rows, "stats": stats, "marker_frames": hud.marker_rows if hud != null else []}
	for id in frame_ms:
		var a: PackedFloat32Array = frame_ms[id]
		var s := Array(a)
		s.sort()
		var n := s.size()
		if n == 0:
			continue
		var sum := 0.0
		for x in s:
			sum += float(x)
		out.profile_frames[id] = {"n": n, "mean_ms": sum / n, "p50_ms": s[n / 2], "p95_ms": s[int(n * 0.95)], "p99_ms": s[int(n * 0.99)], "max_ms": s[n - 1]}
	var f := FileAccess.open(path, FileAccess.WRITE)
	if f != null:
		f.store_string(JSON.stringify(out, " "))

## ---------------------------------------------------------------- FMX01BIND: Astra's FMX-01 Stage 2 art on the body (scratch, feelmix_art on)
## Shield flare (A, C): the faction's 5-frame local flare (the STRUCK actor's faction), brighter as the shield drops (gain 0.40 -> 0.81, the manifest's numbers).
## Shield break (A, C, 5A): a rim on the soldier's own meshes from Astra's rim ramp (shield_rim.gdshader, an approximation of the package's silhouette SDF)
## plus the outward sparks atlas; no chest pop card (the binding retires it). The break is judged on its own (2A): a kill that also breaks the shield shows it.
## Contact (C): the faction's flesh / armour / head card on the hit bone's hitbox centre (the exact local impact point is not carried by the ShotResult).
var _cards: Array = []
var _rims: Array = []
var _rim_shader: Shader = null
var art_counts := {"flare": 0, "rim": 0, "sparks": 0, "contact": 0, "rim_meshes": 0}


func _fmt(field: String, fac: String, extra := {}) -> String:
	var s := String(prof.get(field)) if prof.get(field) != null else ""
	s = s.replace("{f}", fac)
	for kk in extra:
		s = s.replace("{" + String(kk) + "}", String(extra[kk]))
	return s


func _body_vfx_art(r: Dictionary) -> void:
	if OS.get_environment("REACH_FEELMIX_DIAG") == "novfx":   # FMX01BIND frame-time diagnosis only: no body VFX
		return
	var v: Node = r.victim
	var k := String(r.kind)
	var fac := "covenant" if String(v.get("team")) == "cov" else "unsc"
	var chest: Vector3 = v.chest_pos() if v.has_method("chest_pos") else (v as Node3D).global_position + Vector3(0, 1.2, 0)
	var local := chest - (v as Node3D).global_position
	var brk := float(r.get("shield_before", 0.0)) > 0.0 and float(r.get("shield_after", 0.0)) <= 0.0
	if bool(prof.get("shield_flare")):
		if k == "shield_hit":
			var fid := _fmt("shield_flare_texture", fac)
			var low := 1.0 - clampf(float(r.shield_after) / maxf(1.0, float(r.max_shield)), 0.0, 1.0)
			var gain := lerpf(float(Art.num(fid, "full_shield_gain", 0.4)), float(Art.num(fid, "low_shield_gain", 0.81)), low)
			if _card(v, local, fid, 1.2, Color(1, 1, 1, gain)):
				art_counts.flare += 1
		if brk:
			if _rim(v, _fmt("shield_rim_texture", fac)):
				art_counts.rim += 1
			if _card(v, local, _fmt("shield_sparks_texture", fac), 2.6, Color.WHITE):
				art_counts.sparks += 1
	if bool(prof.get("bone_hit_vfx")) and k in ["flesh_hit", "headshot", "kill"]:
		var m := "head" if bool(r.head) else ("armour" if String(v.get("type_id")) == "cov_elite" else "flesh")
		var cid := _fmt("bone_hit_texture", fac, {"m": m})
		var hb := _hitbox(v, String(r.part))
		var sz := float(Art.num(cid, "world_card_m", 0.36))
		var ok := _card(hb, Vector3.ZERO, cid, sz, Color.WHITE) if hb != null else _card(v, local, cid, sz, Color.WHITE)
		if ok:
			art_counts.contact += 1


## Cards share ONE material per (art id, frame) and fade per instance (GeometryInstance3D.transparency): a new material per card cost a ~100+ ms hitch
## per card in the measured frame times (FMX01BIND frame-time diagnosis: body VFX off = no spikes; rim off = spikes; cards off = no spikes).
var _card_mats := {}


func _card_mat(a: Dictionary, id: String, i: int) -> StandardMaterial3D:
	var key := "%s#%d" % [id, i]
	if _card_mats.has(key):
		return _card_mats[key]
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD if String(a.blend) == "add" else BaseMaterial3D.BLEND_MODE_MIX
	m.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	m.billboard_keep_scale = true
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.albedo_texture = a.tex
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR
	m.disable_receive_shadows = true
	var tex: Texture2D = a.tex
	var ts := Vector2(tex.get_width(), tex.get_height())
	var fr: Rect2 = a.frames[clampi(i, 0, (a.frames as Array).size() - 1)]
	m.uv1_scale = Vector3(fr.size.x / ts.x, fr.size.y / ts.y, 1.0)
	m.uv1_offset = Vector3(fr.position.x / ts.x, fr.position.y / ts.y, 0.0)
	_card_mats[key] = m
	return m


func _card(parent: Node, local: Vector3, id: String, size_m: float, mod: Color) -> bool:
	if parent == null or not is_instance_valid(parent) or id == "" or OS.get_environment("REACH_FEELMIX_DIAG") == "nocard":   # FMX01BIND diagnosis: no cards
		return false
	var a := Art.get_art(id)
	if a.is_empty():
		return false
	var fr0: Rect2 = a.frames[0]
	var mi := MeshInstance3D.new()
	mi.set_meta("fmx_card", true)
	var qm := QuadMesh.new()
	qm.size = Vector2(size_m, size_m * fr0.size.y / maxf(1.0, fr0.size.x))
	mi.mesh = qm
	mi.material_override = _card_mat(a, id, 0)
	mi.transparency = clampf(1.0 - mod.a, 0.0, 1.0)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if OS.get_environment("REACH_FEELMIX_DIAG") == "cardroot":   # diagnosis: a world-space card under the scene root
		var host: Node = game if game != null else get_tree().current_scene
		host.add_child(mi)
		mi.global_position = (parent as Node3D).global_position + local
	else:
		parent.add_child(mi)
		mi.position = local
	_cards.append({"mi": mi, "a": a, "id": id, "t": 0.0, "f": 0})
	return true


func _rim(v: Node, id: String) -> bool:
	if id == "" or OS.get_environment("REACH_FEELMIX_DIAG") == "norim":   # FMX01BIND diagnosis: no rim
		return false
	var a := Art.get_art(id)
	if a.is_empty():
		return false
	if _rim_shader == null:
		_rim_shader = load("res://fps/v64/feel/shield_rim.gdshader")
	var sm := ShaderMaterial.new()
	sm.shader = _rim_shader
	sm.set_meta("fmx_rim", true)
	sm.set_shader_parameter("ramp", a.tex)
	var meshes: Array = []
	for n in v.find_children("*", "MeshInstance3D", true, false):
		var mi := n as MeshInstance3D
		if mi == null or mi.has_meta("fmx_card") or not mi.is_visible_in_tree():
			continue
		var prev: Material = mi.material_overlay
		if prev != null and prev.has_meta("fmx_rim"):
			prev = null
		meshes.append([mi, prev])
		mi.material_overlay = sm
	art_counts.rim_meshes += meshes.size()
	var decay := float(Art.num(id, "rim_decay_ms", 172)) / 1000.0
	_rims.append({"mat": sm, "meshes": meshes, "t": 0.0, "hold": 0.1, "decay": decay})
	return not meshes.is_empty()


func _tick_cards(dt: float) -> void:
	for i in range(_cards.size() - 1, -1, -1):
		var c: Dictionary = _cards[i]
		c.t = float(c.t) + dt
		if not is_instance_valid(c.mi):
			_cards.remove_at(i)
			continue
		var fi := Art.frame_at(c.a, float(c.t))
		if fi < 0:
			(c.mi as Node).queue_free()
			_cards.remove_at(i)
			continue
		if fi != int(c.f):
			c.f = fi
			(c.mi as MeshInstance3D).material_override = _card_mat(c.a, String(c.id), fi)
	for i in range(_rims.size() - 1, -1, -1):
		var r: Dictionary = _rims[i]
		r.t = float(r.t) + dt
		var env := 1.0 if float(r.t) < float(r.hold) else clampf(1.0 - (float(r.t) - float(r.hold)) / float(r.decay), 0.0, 1.0)
		(r.mat as ShaderMaterial).set_shader_parameter("env", env)
		if env <= 0.0:
			for pair in r.meshes:
				if is_instance_valid(pair[0]) and (pair[0] as MeshInstance3D).material_overlay == r.mat:
					(pair[0] as MeshInstance3D).material_overlay = pair[1]
			_rims.remove_at(i)


## check only (scratch): REACH_FEELMIX_PLASMA=<gun id>[:<ammo>] hands the player that gun from data/v58/arms.json (the 6A VENT check needs a plasma gun)
func _give_plasma(spec: String) -> void:
	if rifle == null or not is_instance_valid(rifle):
		return
	var parts := spec.split(":")
	var id := parts[0]
	var V58L = load("res://fps/v58/loader.gd")   # V64 FEEL1: data/ through its loader (architecture R7)
	var w: Dictionary = (V58L.value("arms", "weapons", {}) as Dictionary).get(id, {})
	if w.is_empty():
		print("FEELMIX PLASMA: no weapon %s" % id)
		return
	var sc: PackedScene = load(String(w.glb))
	var keys: Array = []   # RELOADCLASS: the same keys the real equip gives (arms_v58 _equip_held): the gun's timeline, none for the vent-only plasma pistol
	var tfh := FileAccess.open(String(V58L.value("arms", "timelines", "")), FileAccess.READ)
	var tls = JSON.parse_string(tfh.get_as_text()) if tfh != null else null
	if tls is Dictionary and String(w.get("timeline", "")) != "" and (tls as Dictionary).has(String(w.timeline)) and id != "plasma_pistol":
		keys = ((tls as Dictionary)[String(w.timeline)]["keys"] as Array)
	rifle.equip_v58(id, w, keys, sc)
	rifle.ammo = int(parts[1]) if parts.size() > 1 else int(w.mag)
	rifle.reserve = int(w.reserve)
	last_shots = int(rifle.get("shots"))
	print("FEELMIX PLASMA: equipped %s, ammo %d of %d, vent window = its reload %.2f s" % [id, int(rifle.ammo), int(rifle.mag_max), float(rifle.reload_total)])


func _art_report() -> Dictionary:
	var out := {"on": Art.on(), "density": Art.density, "loaded": Art.loaded, "failed": Art.failed, "draws": Art.draws, "vfx": art_counts}
	var mk: Node = hud._game_marker() if hud != null else null
	if mk != null:
		var sp := String((mk.get_script() as Script).resource_path)
		var cfg: Dictionary = mk.get("_cfg") if mk.get("_cfg") != null else {}
		out["marker"] = {"script": sp, "sha256": FileAccess.get_sha256(sp), "size_px": cfg.get("size_px"), "gap_px": cfg.get("gap_px"), "alpha": cfg.get("alpha"),
			"fade_s": mk.call("fade_s"), "body": cfg.get("body"), "shown": mk.get("shown"), "is_texture": mk is TextureRect or mk is Sprite2D, "class": mk.get_class(),
			"nodes_in_group": get_tree().get_nodes_in_group("hitmark_v572").size()}
	return out
