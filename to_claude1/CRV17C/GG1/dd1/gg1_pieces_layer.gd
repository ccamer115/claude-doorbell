## CRV17C GG1 entry for DD1 pieces (REFILL 18): lays the ground patches through the game's own fps/v70/pieces/pieces.gd lay_ground(). Gauges only. Fiction: a video game.
## Harness switch: REACH_RINGSHAPE_V70=on (the harness's "layer on") or GG1_CONTROL=ignore_switch -> pieces on + ground on; otherwise the real switches
## (pieces_v70 OFF in data) decide, so check 1 sees the shipped default.
extends RefCounted

const Pieces := preload("res://fps/v70/pieces/pieces.gd")


static func apply() -> int:
	if OS.get_environment("REACH_RINGSHAPE_V70").to_lower() == "on" or OS.get_environment("GG1_CONTROL") == "ignore_switch":
		Pieces.override = 1
		OS.set_environment("REACH_PIECES_V70_GROUND", "on")
	return Pieces.lay_ground()
