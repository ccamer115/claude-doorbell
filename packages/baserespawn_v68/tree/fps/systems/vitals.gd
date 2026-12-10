extends RefCounted
const PointsV58 := preload("res://fps/points/points.gd")   # V58 POINTS
var game: Node
var health := 100.0
var last_damage := ""
var hurt_left := 0.0
var deaths := 0
func damage(amount: float, reason: String) -> bool:
	if game.paused or game.possession.mode!="ON_FOOT" or amount<=0 or health<=0:
		return false
	amount = PointsV58.damage_through(amount)   # V58 POINTS: armour and overshield (fps/points/points.gd)
	health = maxf(0,health-amount)
	last_damage = reason
	hurt_left = 0.55
	game.possession.message = "%s · %d health" % [reason,ceili(health)]
	if health<=0:
		deaths += 1
		PointsV58.on_player_death(game)   # V58 POINTS: purchases are lost, unspent points stay
		game.cancel_inputs()
		if load("res://fps/v66/c1/deathcam.gd").begin(game, _recover_c1):   # CLAUDE1 #48 (deathcam_v66): the same respawn, after the death camera
			return true
		_recover_c1()
	return true
func _recover_c1() -> void:
	var died_at: Vector3 = game.player.global_position   # J-90 ELEPHANTDEPLOY: where he died (the nearest deployed Elephant is his spawn)
	game.reset_player("demo")
	heal()
	game.possession.message = "Medical recovery · returned to hangar"
	var ele_br68 := false   # V68 BASERESPAWN: did the Elephant respawn move him
	if load("res://fps/v66/elephantdeploy/deploy.gd").respawn_player(game, died_at):   # J-90 ELEPHANTDEPLOY (elephantspawn_v66; off: false, the firebase respawn stands)
		game.possession.message = "Respawned at the deployed Elephant"
		ele_br68 = true
	load("res://fps/v68/baserespawn/baserespawn.gd").apply(game, died_at, ele_br68)   # V68 BASERESPAWN (baserespawn_v68; off: nothing): always the base start, never the death spot
func heal() -> void:
	health = 100
	hurt_left = 0
	last_damage = ""
func tick(dt: float) -> void:
	hurt_left = maxf(0,hurt_left-dt)
