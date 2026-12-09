extends SceneTree
func _initialize() -> void:
	for p in ["res://fps/systems/vitals.gd", "res://fps/v58/vehdmg_v58.gd", "res://fps/v58/crew_v58.gd", "res://fps/v58/foefire_v58.gd", "res://fps/v67/survival/surv.gd"]:
		var s = load(p)
		print("LOADCHECK %s -> %s" % [p, "ok" if s != null and s.can_instantiate() else "FAIL"])
	quit()
