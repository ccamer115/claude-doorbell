extends "res://tests/v68/edgecaps/probe_anvil68_full.gd"
## ADD4 cloud only: the PC row 28 state. The Trebuchet E2's 3 expected refusals are already in edgecaps.gd's game-wide list when the Anvil probe
## checks CAPS (in the game they come from the Vulture's walk floor; the cloud Anvil stub has no Vulture). Fiction: a video game.
func _initialize() -> void:
	var E = load("res://fps/v68/edgecaps/edgecaps.gd")
	E.refused.append_array(["vulture_v68:ceiling_pit_cap_0", "vulture_v68:ceiling_pit_cap_L_0", "vulture_v68:e2_seat_nook_fill"])
	super._initialize()
