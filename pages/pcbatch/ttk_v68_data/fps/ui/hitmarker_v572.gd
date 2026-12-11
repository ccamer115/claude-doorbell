## V57_2 lane HANGAR B2 (R-P571-19, hitmark_v572): a small, subtle, slightly see-through hit marker at the crosshair when the PLAYER's shot lands on an enemy soldier:
## white for a body shot, red for a headshot. ~60 % opacity, fading away in about 0.2 s (G2). Four short diagonal ticks round the centre of the screen.
## The part comes from the hitbox the player's own ray struck (the collider's "part" meta, the same result director.player_hit damages with and the seat's proxy
## carries): this node never decides head or body, it draws what fps/weapons/rifle.gd tells it through the group call `show_hit(part)`.
## Everything here is fiction (a video game).
extends Control

const Reader := preload("res://fps/merge02/hangar_v572.gd")
const GROUP := "hitmark_v572"
const Style := preload("res://client/hud/style.gd")
const FpsV58 := preload("res://fps/v58/loader.gd")
const HitFeedV59 := preload("res://fps/v59/feela/hitfeed.gd")   # V59 FEELA (hitmarkers_v59)
const FeelBusF1 := preload("res://fps/v64/feel/feel_bus.gd")   # V64 FEEL1
var _frame_v59 := -1

var kind := ""                 ## "" (nothing), "body" or "head": what is showing now
var age := 0.0
var shown := 0                 ## hits drawn so far (gauges)
var _cfg: Dictionary = {}
var feel_tint := Color(1, 1, 1, 0)   ## V64 FEEL1: the feel profile's tint over this same x (alpha 0 = none: the game's own colours)


func _ready() -> void:
	add_to_group(GROUP)
	_cfg = (Reader.doc().get("hitmark", {}) as Dictionary)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	set_process(false)


## Called through get_tree().call_group(GROUP, "show_hit", part) by the rifle: "head" is red, anything else white.
func show_hit(part: String) -> void:
	if FeelBusF1.owns_feedback():   # V64 FEEL1: the feel HUD shows the same x through show_feel
		return
	if HitFeedV59.markers_on():   # V59 FEELA (hitmarkers_v59): the old call sites mark before the damage is known (and mark a round the hull took); the marker is drawn by show_hit_v59, from Soldier.take_damage
		return
	kind = "head" if part == "head" else "body"
	age = 0.0
	shown += 1
	set_process(true)
	queue_redraw()


## V59 FEELA (hitmarkers_v59): the one door the marker is drawn through, called from fps/v59/feela/hitfeed.gd for a hit that did damage to an enemy: red for a head, white for the rest.
## One marker per pull: a shotgun's pellets arrive in the same physics frame, and a head among them keeps the marker red (V58 BODYFIX's rule, kept).
func show_hit_v59(part: String) -> void:
	var frame := Engine.get_physics_frames()
	if kind == "head" and frame == _frame_v59 and part != "head":
		return
	_frame_v59 = frame
	kind = "head" if part == "head" else "body"
	age = 0.0
	shown += 1
	set_process(true)
	queue_redraw()


## V64 FEEL1: the feel system shows THIS marker (same ink, size, gap, alpha, fade) on a player hit; `tint` multiplies the body ink (white = the game's x exactly).
func show_feel(tint: Color) -> void:
	kind = "body"
	feel_tint = Color(tint.r, tint.g, tint.b, 1.0)
	age = 0.0
	shown += 1
	set_process(true)
	queue_redraw()


func fade_s() -> float:
	return maxf(0.01, float(_cfg.get("fade_s", 0.2)))


## 0..alpha: the opacity now (0 when nothing shows).
func alpha_now() -> float:
	if kind == "":
		return 0.0
	return float(_cfg.get("alpha", 0.6)) * clampf(1.0 - age / fade_s(), 0.0, 1.0)


func color_now() -> Color:
	if feel_tint.a > 0.0 and kind == "body":   # V64 FEEL1: the game's own body ink (themed or not), tinted by the profile
		var base: Color = Style.FPS_HIT_BODY if FpsV58.flag("hud_theme_v58") else Color(1, 1, 1)
		if not FpsV58.flag("hud_theme_v58"):
			var cb: Array = _cfg.get("body", [1.0, 1.0, 1.0])
			base = Color(float(cb[0]), float(cb[1]), float(cb[2]))
		return Color(base.r * feel_tint.r, base.g * feel_tint.g, base.b * feel_tint.b, alpha_now())
	if FpsV58.flag("hud_theme_v58"):   # V58 HUDKEYS (R-P572-45): the same marker, restyled to the theme's inks (behaviour, timing and alpha unchanged)
		return Color(Style.FPS_HIT_HEAD if kind == "head" else Style.FPS_HIT_BODY, alpha_now())
	var c: Array = (_cfg.get("head", [1.0, 0.18, 0.15]) if kind == "head" else _cfg.get("body", [1.0, 1.0, 1.0]))
	return Color(float(c[0]), float(c[1]), float(c[2]), alpha_now())


func _process(dt: float) -> void:
	age += dt
	if age >= fade_s():
		kind = ""
		set_process(false)
	queue_redraw()


func _draw() -> void:
	if kind == "":
		return
	var c := size * 0.5
	var col := color_now()
	var sz := float(_cfg.get("size_px", 14.0))
	var gap := float(_cfg.get("gap_px", 4.0))
	for sx in [-1.0, 1.0]:
		for sy in [-1.0, 1.0]:
			var d := Vector2(sx, sy)
			draw_line(c + d * gap, c + d * (gap + sz * 0.5), col, 1.5, true)
