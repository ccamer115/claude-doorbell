extends "res://tests/v68/edgecaps/e2_bare_game.gd"
## BLASTCOVER_V68 probe, bare mode (Claude2, 9 Dec 2026). Test code only. Fiction: a video game.
## The E2 bare stand-in game (parked Vulture stand-in: the E2 collision file's hull parts on layer 4 + the REAL walk floor from the REAL craftw1 loader and
## aboard.gd, edgecaps_v68 as the row sets it) plus what the four splash paths read on a game: paused, possession (mode, message), the REAL vitals
## (fps/systems/vitals.gd), no soldiers, no fx, no vehicles. The player stands still where the probe puts it (no walking: no controller tick).
class Poss:
	extends RefCounted
	var mode := "ON_FOOT"
	var message := ""
var paused := false
var possession := Poss.new()
var vitals
var fx = null
var soldiers = null
var aircraft := []


func _ready() -> void:
	super._ready()
	vitals = load("res://fps/systems/vitals.gd").new()
	vitals.game = self
	vitals.health = 1000.0


func _physics_process(_d: float) -> void:
	pass


func cancel_inputs() -> void:
	pass
