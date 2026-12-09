## CS1 ADD5 check: ai_dir_stub.gd (the marked director lines) plus soldier lookup by id for the score pick
extends "res://tests/v68/fortturret/ai_dir_stub.gd"

func target_by_id(tid: int):
	var t = super.target_by_id(tid)
	if t != null:
		return t
	for s in soldiers:
		if int(s.id) == tid:
			return s
	return null
