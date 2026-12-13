## J1 (CRV17C) helper: the real session.gd with send() recorded instead of put on ENet and a fixed clock. Fiction: a video game.
extends "res://fps/v67/net/session.gd"

var sent: Array = []      ## [to, channel, reliable, bytes]
var clock := 1000


func send(to: int, bytes: PackedByteArray, channel: int, reliable: bool) -> bool:
	sent.append([to, channel, reliable, bytes])
	return true


func now_ms() -> int:
	return clock
