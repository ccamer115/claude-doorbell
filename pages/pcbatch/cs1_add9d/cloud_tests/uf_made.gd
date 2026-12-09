extends SceneTree
const UF := preload("res://fps/v68/underfire/underfire.gd")
class B:
	extends RefCounted
	var beliefs := {}
	var alert_dir := Vector3.ZERO
	var alert_until := 0.0
	var target_id := -1
	var ai := {"belief": {"stale_s": 12.0}, "hit": {"face_s": 0.6}}
	func learn(eid, pos, vel, t, src, los := false):
		beliefs[eid] = {"pos": pos, "vel": vel, "t_seen": t, "src": src, "los": los}
	func on_near_miss(_a): pass
class S:
	extends Node3D
	var alive := true
	var brain = B.new()
	var id := 7
class D:
	extends RefCounted
	var clock := 5.0
func _initialize():
	var s := S.new()
	root.add_child(s)
	UF.shot_at(D.new(), s, -1100, Vector3(1, 2, 3), "near")
	var m: Dictionary = UF.made.get(7, {})
	print("UFMADE on=%s control='%s' made=%s t_seen=%s" % [str(UF.on()), UF.control(), JSON.stringify(m), str(s.brain.beliefs.get(-1100, {}).get("t_seen", "none"))])
	quit()
