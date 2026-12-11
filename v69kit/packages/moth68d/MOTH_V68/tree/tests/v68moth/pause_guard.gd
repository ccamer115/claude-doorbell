## MOTH_V68c pause guard (Claude1 9 Dec 2026). Test code only, no game change. Fiction: a video game.
## PC run 9 Dec (MOTH_V68b): every desert row ran with the game paused: demo.gd pauses itself on NOTIFICATION_APPLICATION_FOCUS_OUT
## (unattended windowed runs lose the focus) and the desert row loads behind the Esc menu. One unpause at the start was not enough:
## taps did nothing, W gave 0 m/s, drop40 did not fall, and a craft put back on its pad never settled (so the next seat was refused).
## This guard checks every frame and, when the game is paused or the Esc menu is open, closes it the way engdmg2 driver v2.2 does:
## the menu's own close_menu() then demo.set_paused(false) (tests/v66common/unpause_v66.gd close_menus). No Esc key taps.
## Every resume is counted; the first 5 and every 100th are printed with the window focus, so a run says how often it happened.
extends RefCounted

const UNPAUSE := "res://tests/v66common/unpause_v66.gd"
var game = null
var tag := "GUARD"
var n := 0


func install(tree: SceneTree, g, t: String) -> void:
	game = g
	tag = t
	tree.process_frame.connect(_tick)
	tree.physics_frame.connect(_tick)


func _tick() -> void:
	if game == null or not is_instance_valid(game):
		return
	var paused := game.get("paused") != null and bool(game.get("paused"))
	var esc := false
	if ResourceLoader.exists(UNPAUSE):
		esc = bool(load(UNPAUSE).esc_open())
	if not paused and not esc:
		return
	n += 1
	if n <= 5 or n % 100 == 0:
		print("%s pause guard: game paused %s, Esc menu open %s, window focused %s: resumed with close_menu() / set_paused(false), no Esc key (resume %d)" % [tag, paused, esc, DisplayServer.window_is_focused(), n])
	if ResourceLoader.exists(UNPAUSE):
		load(UNPAUSE).close_menus(game)
	elif game.has_method("set_paused"):
		game.set_paused(false)
