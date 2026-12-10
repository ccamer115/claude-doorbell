## V69 MOTHP3: the wrapper's own finish pass. The glTF import drops the light clear coat of the locked finish ("family satin, blue glow"), so it is set
## here on the model's one material (data/v69/mothp3.json finish). Draw only. Fiction: a video game.
extends Node3D

var dressed := 0


func _ready() -> void:
	dress()


func dress() -> int:
	if dressed > 0:
		return dressed
	var fin: Dictionary = load("res://fps/v69/mothp3/mothp3.gd").value("finish", {})
	for n in find_children("*", "MeshInstance3D", true, false):
		var mi := n as MeshInstance3D
		if mi.mesh == null:
			continue
		for si in mi.mesh.get_surface_count():
			var m := mi.mesh.surface_get_material(si) as BaseMaterial3D
			if m == null:
				continue
			var d := m.duplicate() as BaseMaterial3D
			d.clearcoat_enabled = true
			d.clearcoat = float(fin.get("clearcoat", 0.3))
			d.clearcoat_roughness = float(fin.get("clearcoat_roughness", 0.3))
			mi.set_surface_override_material(si, d)
			dressed += 1
	return dressed
