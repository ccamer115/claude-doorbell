extends "res://tests/v68/edgecaps/e2_bare_game.gd"
## ADD6 LAB ONLY (cloud; never shipped to the tree): the bare game + stand-ins for the three game parts the E2HOLD monitor reads, written from the
## master code (fps/systems/vitals.gd, fps/v66/c1/deathcam.gd, demo.gd _physics_process, fps/v67/survival/surv.gd). Fiction: a video game.
##   vitals    health / deaths / last_damage, damage(amount, reason): at 0 -> deaths + 1 and the death camera (a node "C1DeathCam" for 7 s),
##             then the respawn (the body put 30 m off on the ground, health 100), as vitals.damage -> deathcam.begin -> _recover_c1
##   the body  while C1DeathCam is there the tick gets cmd = {} (demo.gd: "dying_c1: the dead body stands still, the world runs on")
##   survival  a node with the signals run_lost and blast and a clock (s); LAB_KILL_AT=<s> kills the player at that game time (once),
##             LAB_BLAST_AT=<s> emits one blast 3 m from the body
class LabVitals extends RefCounted:
	var game
	var health := 100.0
	var deaths := 0
	var last_damage := ""
	func damage(amount: float, reason: String) -> bool:
		if amount <= 0.0 or health <= 0.0:
			return false
		health = maxf(0.0, health - amount)
		last_damage = reason
		if health <= 0.0:
			deaths += 1
			var cam := Node.new()
			cam.name = "C1DeathCam"
			game.add_child(cam)
			game.get_tree().create_timer(7.0, true, true).timeout.connect(func():
				cam.queue_free()
				game.player.global_position = game.craft_at + Vector3(0, 0.1, 30)
				health = 100.0
				last_damage = "")
		return true

class LabSurv extends Node:
	signal run_lost(reason: String, survived: float, past: float)
	signal blast(at: Vector3, radius: float, damage: float, label: String)
	var clock := 0.0
	var lost := false
	func _physics_process(dt: float) -> void:
		clock += dt

var vitals
var surv
var kill_at := -1.0
var blast_at := -1.0


func _ready() -> void:
	super()
	vitals = LabVitals.new()
	vitals.game = self
	surv = LabSurv.new()
	surv.name = "SurvLab"
	add_child(surv)
	kill_at = float(OS.get_environment("LAB_KILL_AT")) if OS.get_environment("LAB_KILL_AT") != "" else -1.0
	blast_at = float(OS.get_environment("LAB_BLAST_AT")) if OS.get_environment("LAB_BLAST_AT") != "" else -1.0


func _physics_process(d: float) -> void:
	if kill_at >= 0.0 and surv.clock >= kill_at:
		kill_at = -1.0
		print("LAB kill at clock %.2f" % surv.clock)
		vitals.damage(1000.0, "LAB beetle shot")
	if blast_at >= 0.0 and surv.clock >= blast_at:
		blast_at = -1.0
		surv.blast.emit(player.global_position + Vector3(3, 0, 0), 8.0, 50.0, "LAB bomb")
	if get_node_or_null("C1DeathCam") != null:
		var keep: Dictionary = test_command
		test_command = {}
		super(d)
		test_command = keep
	else:
		super(d)
