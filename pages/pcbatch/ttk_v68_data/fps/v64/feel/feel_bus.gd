## FEELMIX: the static doors the game code calls (one marked line per call site, "# FEELMIX"). Everything here is fiction (a video game).
## With feelmix_lab OFF every door returns at once and gives back exactly what it was handed (the off state is V62 + KSPAWN).
## The ONE ShotResult door is Soldier.take_damage (hit, shield hit, shield pop, flesh hit, headshot, kill: the game-side hit resolution, after the damage is known)
## plus director.player_shot (miss, near-miss: the player's round reached no enemy). HUD, VFX and audio read only the ShotResult the FeelDirector makes from these.
## Nothing here writes sim state except the two documented gameplay changes of the lab: the player's shield (feelmix_shield) and the bloom spread (always-on pick).
extends RefCounted

const L := preload("res://fps/v64/feel/loader.gd")

static var d: Node = null                    ## the FeelDirector autoload, set in its _ready when feelmix_lab is on
static var seat_shot := false


static func live() -> bool:
	return d != null and is_instance_valid(d)


## A scene with a body on foot hands its game in (R23 hud.gd setup, kerel_arms_v58 setup): the director reads camera, rifle and soldiers from it.
static func attach(game: Node, rifle: Node) -> void:
	if live():
		d.attach(game, rifle)


## Soldier.take_damage, after the damage is applied and the old hit feed has run. sh0 = the shield before this hit.
static func on_damage(victim: Node, shooter_id: int, gun: String, part: String, sh0: float, killed: bool) -> void:
	if not live():
		return
	if shooter_id != -1000 or not gun.begins_with("player_") or seat_shot or bool(load("res://fps/v59/feela/hitfeed.gd").seat_shot):   # V64 FEEL1: a seat's shot in the host window (merge021 host_shots sets the hit feed's flag) draws no feedback, as the hit feed
		return
	if victim == null or String(victim.get("team")) != "cov":
		return
	var FeelaL = load("res://fps/v59/feela/loader.gd")   # V64 FEEL1 phase B: both V59 hit-feed switches off = no hit feedback at all, as the hit feed (V58_1)
	if not (FeelaL.flag("hitmarkers_v59") or FeelaL.flag("hitsound_v59")):
		return
	d.on_shot_result(victim, part, sh0, killed)


## director.player_shot: the player's round went origin -> end; hit = the ray's dictionary.
static func on_player_shot(director: Node, origin: Vector3, end: Vector3, hit: Dictionary) -> void:
	if not live():
		return
	d.on_player_shot(director, origin, end, hit)


## director._resolve_hit, the player branch: an enemy round reached the player's body. Returns the damage left after the player's shield (all of it when off).
static func player_hit(director: Node, shooter: Node, damage: float, plasma: bool) -> float:
	if not live():
		return damage
	return d.on_player_hit(director, shooter, damage, plasma)


## director._near_miss (every shot segment, hitscan or bolt step): near-miss whooshes past the player.
static func enemy_path(director: Node, shooter: Node, a: Vector3, b: Vector3, hit: Dictionary) -> void:
	if live():
		d.on_enemy_path(director, shooter, a, b, hit)


## director.fire_shot, the level a soldier's gun is played at (threat mix). Sets the bus the next play_gun voice takes (directional gunfire, mix C).
static func gun_db(director: Node, shooter: Node, origin: Vector3, dir: Vector3, level: float) -> float:
	if not live():
		return level
	return d.gun_db(director, shooter, origin, dir, level)


## the audio pools ask whether the next gun voice is a far shot heard as distant heavy fire ("" = the gun's own file)
static func take_far() -> String:
	if not live():
		return ""
	return d.take_far()


## the audio pools ask which bus the next gun voice goes to ("" = their own)
static func take_bus() -> String:
	if not live():
		return ""
	return d.take_bus()


## director.on_death: the kill feed (every death the director records).
static func on_death(director: Node, victim: Node, killer_id: int) -> void:
	if live():
		d.on_death(director, victim, killer_id)


## rifle.gd fire / _fire_v58: the camera's direction with the bloom spread (always-on pick). Same direction when off.
static func spread(dir: Vector3, shot_n: int) -> Vector3:
	if not live():
		return dir
	return d.spread(dir, shot_n)


## hitfeed.gd on_damage: the old marker and the old kill/head sound step aside while the lab draws its own.
static func owns_feedback() -> bool:
	return live()


## fps/systems/audio.gd sound_source: a profile's file for a game sound id ("rifle": the same Halo rip in every mix), "" = the game's own.
static func sound_override(id: String) -> String:
	if not live():
		return ""
	return d.sound_override(id)


## FMX01BIND (scratch): true when the FMX-01 art is on, the mix shows enemy shields (A, C) and this hit landed on a shield: the soldier skips its red body flash
## (visual only: hurt_flash drives nothing but the tint). Flesh hits flash as before.
static func shield_owns_flash(sh0: float) -> bool:
	if OS.get_environment("REACH_FEELMIX_DIAG") == "flash":   # FMX01BIND diagnosis: keep the red flash
		return false
	if live():   # V64 FEEL1 phase B (spec S18; Costa 24 Nov "I thought that was banned?"): under feel_v64 the V58 red body flash is gone entirely, every hit, both HUD styles
		return true
	return d != null and sh0 > 0.0 and d.prof != null and bool(d.prof.get("shield_flare")) and preload("res://fps/v64/feel/art_fmx01.gd").on()


## V64 FEEL1 phase B: true while the feel kill feed shows each kill's points (the unified mode). FEEL-2S's stand-in score text reads this at the fold
## (fps/v64/spot/hud.gd: `and not FeelBus.feed_shows_points()`), so points never show twice.
static func feed_shows_points() -> bool:
	return live() and d.prof != null and bool(d.prof.get("feed_points"))
